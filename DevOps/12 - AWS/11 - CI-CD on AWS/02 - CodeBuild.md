# CodeBuild

*AWS › CI/CD on AWS*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-codebuild

Saanvi joined an edtech company in Hyderabad as its second DevOps engineer. Thirty developers pushed code to one Jenkins server, a single c5.xlarge EC2 instance that someone had set up three years earlier. Between 6 PM and 9 PM, when everyone tried to merge before logging off, builds queued for up to 40 minutes. The machine cost about ₹11,000 a month and sat idle all night and all weekend.

Then came the release before a big exam season. At 7:40 PM the Jenkins disk hit 100% because old Docker images had piled up for months. Every build failed with *no space left on device*. Saanvi spent an hour cleaning images while 14 pull requests waited, and the release slipped to the next morning. The plugins were also two years out of date, and nobody dared update them. Saanvi's lead asked one question: why are we running a build server at all?

![Map of this topic. A black header node reads CodeBuild and points to a dashed box with six parts in two columns. Builds without a server, a fresh container every run. Projects and environments, images and compute types. The buildspec file, phases, reports and artifacts. Docker, cache and secrets, with ECR, S3 and Parameter Store. Running a build, start, watch and read logs. Interview questions, what they really ask.](../images/aws-codebuild/1796033824308-443436853.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What CodeBuild Actually Is

> 💡 **In one line**
> 
> AWS CodeBuild is a fully managed build service that starts a fresh container for every build, runs the commands in your buildspec file, saves the artifacts and logs, and charges only for the minutes the build runs.

You do not manage a build server, agents or plugins. You create a **build project**, which says where the source is, which container image to use, how much CPU and memory to give it, and which IAM role it runs as. Each build of that project gets its own clean environment, so 20 builds at 7 PM run side by side instead of waiting in one queue.

CodeBuild sits in the build stage of an AWS pipeline. In the last topic the code landed in CodeCommit. Here it gets tested and packaged, and in the next topic CodeDeploy rolls it out.

---

## 2. How One Build Runs

![Life of one CodeBuild build, top to bottom. A trigger, which can be a push, a pipeline or the start-build command. Provision, a fresh container from the chosen image, in yellow. Download source from CodeCommit, GitHub or S3. Run the buildspec phases install, pre_build, build and post_build, in yellow. Two arrows lead to artifacts, a zip uploaded to S3, and to logs and reports in CloudWatch and test results. Both lead to a black box: the container is thrown away and you pay only build minutes.](../images/aws-codebuild/1796033825375-760967975.png)

*Every build starts clean and ends with nothing left running.*

Because the container is thrown away, nothing leaks between builds. No stale `node_modules`, no disk filling with old images. The flip side is that every build starts cold, which is why caching matters, as you will see in section 6.

---

## 3. The buildspec File

The `buildspec.yml` file sits in the root of your repository and tells CodeBuild what to run. This is the one Saanvi wrote for the quiz service, a Node.js API shipped as a Docker image to Amazon ECR.

```yaml
version: 0.2

env:
  variables:
    NODE_ENV: test
  parameter-store:
    SENTRY_DSN: /quiz-api/prod/sentry-dsn
  secrets-manager:
    NPM_TOKEN: quiz-api/npm:token

phases:
  install:
    runtime-versions:
      nodejs: 20
    commands:
      - npm ci
  pre_build:
    commands:
      - IMAGE_TAG=$(echo "$CODEBUILD_RESOLVED_SOURCE_VERSION" | cut -c 1-7)
      - aws ecr get-login-password --region "$AWS_DEFAULT_REGION" | docker login --username AWS --password-stdin "$ECR_REGISTRY"
  build:
    commands:
      - npx jest --ci --reporters=default --reporters=jest-junit
      - docker build -t "$ECR_REGISTRY/quiz-api:$IMAGE_TAG" .
      - docker push "$ECR_REGISTRY/quiz-api:$IMAGE_TAG"
  post_build:
    commands:
      - printf '[{"name":"quiz-api","imageUri":"%s"}]' "$ECR_REGISTRY/quiz-api:$IMAGE_TAG" > imagedefinitions.json

reports:
  jest-tests:
    files:
      - junit.xml
    file-format: JUNITXML

artifacts:
  files:
    - imagedefinitions.json

cache:
  paths:
    - /root/.npm/**/*
```

*buildspec.yml for a Node.js 20 service that runs tests, builds a Docker image and pushes it to ECR.*

- **version: 0.2:** the current buildspec version. In 0.2 all commands run in the same shell, so `IMAGE_TAG` set in pre_build is still there in build.
- **env:** plain variables, plus values pulled at build start from SSM Parameter Store and Secrets Manager. The secret never sits in Git.
- **phases:** `install` picks the runtime, `pre_build` logs in, `build` does the real work, `post_build` writes the file the deploy stage needs.
- **reports:** turns the JUnit XML from Jest into a test report you can open in the console, with each failing test listed.
- **artifacts:** the files CodeBuild uploads when the build ends. Here it is only `imagedefinitions.json`.
- **cache:** folders saved to S3 after a build and restored before the next one.

> **Note**
> 
> `post_build` runs even when `build` fails. If you push images or send a release email there, check `$CODEBUILD_BUILD_SUCCEEDING` first, or keep risky steps inside `build` as this file does.

---

## 4. Creating and Running a Project

Create the project with the AWS CLI. `privilegedMode=true` is needed because the build runs Docker. The outputs below are from the AWS CLI v2 in ap-south-1; your IDs will differ.

```bash
aws codebuild create-project \
  --name quiz-api-build \
  --source type=CODECOMMIT,location=https://git-codecommit.ap-south-1.amazonaws.com/v1/repos/quiz-api \
  --source-version refs/heads/main \
  --artifacts type=S3,location=quiz-build-artifacts-ap-south-1,packaging=ZIP,name=quiz-api.zip \
  --environment "type=LINUX_CONTAINER,image=aws/codebuild/standard:7.0,computeType=BUILD_GENERAL1_MEDIUM,privilegedMode=true,environmentVariables=[{name=ECR_REGISTRY,value=123456789012.dkr.ecr.ap-south-1.amazonaws.com}]" \
  --cache type=S3,location=quiz-build-cache-ap-south-1/quiz-api \
  --service-role arn:aws:iam::123456789012:role/QuizCodeBuildRole \
  --query "project.arn" \
  --output text
```

*One build project for the quiz service, using the Ubuntu based standard:7.0 image on medium compute.*

```plaintext
arn:aws:codebuild:ap-south-1:123456789012:project/quiz-api-build
```

```bash
aws codebuild start-build \
  --project-name quiz-api-build \
  --query "build.[id,buildStatus]" \
  --output text

aws codebuild batch-get-builds \
  --ids quiz-api-build:5f2c1a7e-3b9d-4e61-9a0c-7d84b2e1f3a6 \
  --query "builds[0].phases[].[phaseType,phaseStatus,durationInSeconds]" \
  --output text
```

*Start a build, then list each phase with its status and duration in seconds.*

```plaintext
quiz-api-build:5f2c1a7e-3b9d-4e61-9a0c-7d84b2e1f3a6	IN_PROGRESS
SUBMITTED	SUCCEEDED	0
QUEUED	SUCCEEDED	1
PROVISIONING	SUCCEEDED	14
DOWNLOAD_SOURCE	SUCCEEDED	3
INSTALL	SUCCEEDED	21
PRE_BUILD	SUCCEEDED	4
BUILD	SUCCEEDED	198
POST_BUILD	SUCCEEDED	1
UPLOAD_ARTIFACTS	SUCCEEDED	2
FINALIZING	SUCCEEDED	2
COMPLETED	None	None
```

The whole build took about four minutes, and most of it was the BUILD phase running tests and Docker. When something fails, the phase list tells you exactly where. Logs go to CloudWatch Logs in the group `/aws/codebuild/quiz-api-build` by default, and you can stream them live.

```bash
aws logs tail /aws/codebuild/quiz-api-build --follow --format short
```

```plaintext
[Container] 2026/11/28 14:02:31.208542 Entering phase INSTALL
[Container] 2026/11/28 14:02:31.240117 Running command npm ci
added 812 packages in 17s
[Container] 2026/11/28 14:02:52.913406 Phase complete: INSTALL State: SUCCEEDED
[Container] 2026/11/28 14:02:56.771893 Entering phase BUILD
[Container] 2026/11/28 14:02:56.802310 Running command npx jest --ci --reporters=default --reporters=jest-junit
Tests:       426 passed, 426 total
```

---

## 5. Choosing the Build Environment

A project needs an image and a compute type. AWS managed images come with common runtimes preinstalled, and `runtime-versions` in the buildspec picks one.

| Choice | What you get | Good for |
|---|---|---|
| BUILD_GENERAL1_SMALL | 2 vCPUs, 3 GB memory | Small apps, linting, free tier practice |
| BUILD_GENERAL1_MEDIUM | 4 vCPUs, 7 GB memory | Most web services with tests and Docker |
| BUILD_GENERAL1_LARGE | 8 vCPUs, 15 GB memory | Large Java or monorepo builds |
| aws/codebuild/standard:7.0 | Ubuntu 22.04 image with Node, Python, Java, Go and more | Default choice for Linux builds |
| Lambda compute | Starts in seconds, up to 15 minutes, no Docker builds | Quick tests and small packaging jobs |
| Your own image from ECR | Any toolchain you need | Special compilers or pinned tools |

Bigger compute costs more per minute but often finishes faster, so the bill can stay about the same. Measure one build on each size before deciding. For steady heavy use, CodeBuild also offers reserved capacity fleets that stay warm, which removes the provisioning wait.

---

## 6. Docker, Cache, Secrets and Permissions

![Docker build path inside CodeBuild in two rows. Top row: log in to ECR with get-login-password, then run tests with a JUnit report saved, then docker build with the image tagged by commit ID, in yellow. Bottom row: docker push, the image lands in ECR, in yellow, then imagedefinitions.json saved as the build artifact, then a black box for the deploy stage where ECS picks the image.](../images/aws-codebuild/1796033826135-232457701.png)

*The image goes to ECR. Only a small JSON file travels to the next stage.*

- **Docker builds:** need `privilegedMode` on the project. A project uses either an S3 cache or a local cache. The local mode `LOCAL_DOCKER_LAYER_CACHE` reuses image layers, but only when builds run close together on the same host.
- **S3 cache:** survives between any two builds. Saanvi cached `/root/.npm`, and the install phase dropped from about 70 seconds to 21.
- **Secrets:** come from Parameter Store or Secrets Manager through the `env` section. CodeBuild masks them in logs.
- **Service role:** the IAM role the build runs as. It needs CloudWatch Logs write, S3 access for artifacts and cache, ECR push rights, and read access to the exact parameters and secrets it uses. Nothing more.
- **VPC access:** if tests need a private RDS database, attach the project to your VPC subnets and a security group. The subnets then need a NAT gateway or VPC endpoints to reach the internet and AWS APIs.

---

## 7. Saanvi's Move Off Jenkins

Saanvi moved all 9 services over two weeks, one service at a time, keeping Jenkins running until the last one was done.

1. **Write the buildspec:** copy the shell steps from each Jenkins job into the four phases.
2. **Create the role:** one least privilege service role per service, scoped to its own ECR repository and secrets.
3. **Create the project:** medium compute, `standard:7.0`, privileged mode for Docker.
4. **Run both side by side:** for three days, compare test counts and image digests between Jenkins and CodeBuild.
5. **Add cache and reports:** npm cache in S3, JUnit reports so failed tests show in the console.
6. **Switch the pipeline:** point the CodePipeline build stage at the project, then switch the Jenkins job off.

At the next exam season release, 22 builds ran at the same time at 7 PM and the longest one took 6 minutes. Nothing queued. The monthly CodeBuild bill came to about ₹6,500, and there was no disk to fill and no plugin to patch.

> 💡 **What changed**
> 
> The build steps were almost the same shell commands as before. What changed was the place they ran: a fresh container per build instead of one shared machine, so builds stopped fighting over CPU, disk and leftover state.

---

## 8. Common Myths

**✅ Pros**

- Reality: CodeBuild works on its own, from CodePipeline, or from GitHub and GitLab webhooks.
- Reality: a clean container per build means fewer works on my machine surprises, not more.
- Reality: with S3 and local caching, repeat builds are often faster than on a busy shared server.
- Reality: any language works, because you choose the image and the commands.

**❌ Cons**

- Myth: CodeBuild only works inside CodePipeline with CodeCommit.
- Myth: throwing away the container every time makes builds unreliable.
- Myth: managed builds are always slower than your own server.
- Myth: CodeBuild supports only Java and Node.js projects.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting privilegedMode for Docker | Cannot connect to the Docker daemon | Enable privileged mode on the project |
| Putting secrets in buildspec variables | Keys end up in Git history and logs | Use parameter-store or secrets-manager in env |
| Pushing images in post_build blindly | A broken build still publishes an image | Push inside build or check CODEBUILD_BUILD_SUCCEEDING |
| Giving the role AdministratorAccess | A bad dependency can touch the whole account | Scope the role to exact buckets, repos and secrets |
| No cache at all | Every build downloads hundreds of MB again | Cache package folders in S3 |

---

## 10. Interview Questions on This Topic

CodeBuild questions usually come wrapped inside a question about designing a CI pipeline on AWS.

| Question | What a strong answer includes |
|---|---|
| What is a buildspec? | YAML in the repo with env, phases, reports, artifacts and cache |
| How do you build Docker images in CodeBuild? | Privileged mode, ECR login, tag with commit ID, push, imagedefinitions.json |
| How do you handle secrets? | Parameter Store or Secrets Manager in env, least privilege role, masked logs |
| How do you speed up builds? | S3 or local cache, right sized compute, reserved capacity for steady load |
| CodeBuild vs Jenkins? | No server or plugins, per minute billing, isolation; trade off is less plugin flexibility |

#### A weak answer and a strong one

> CodeBuild is AWS's CI tool. You give it code and it builds it.

> CodeBuild runs each build in a fresh container defined by a project, with steps in buildspec.yml. We moved 9 services off a single Jenkins box, used Parameter Store for secrets, an S3 cache for npm, and pushed images to ECR with the commit ID as the tag. Evening queues of 40 minutes went to zero because builds run in parallel, and we pay only for build minutes.

The strong answer explains the mechanism, names concrete settings and ends with a measurable result.

---

## 11. Try This Today

The CodeBuild free tier gives 100 build minutes a month on small compute, enough for many practice builds.

- **Repo:** create a small Node.js or Python project with one test and push it to CodeCommit or GitHub.
- **Buildspec:** add a `buildspec.yml` with install and build phases that run the tests.
- **Project:** create a project in the console with `standard:7.0` and BUILD_GENERAL1_SMALL.
- **Run:** start a build, open the phase details, then break a test on purpose and see which phase fails.
- **Report:** add a JUnit reporter and a `reports` section, then open the test report in the console.
- **Clean up:** delete the project and the artifacts bucket when you are done.

---

## 12. Key Takeaways

- CodeBuild runs every build in a fresh container and bills only for build minutes.
- buildspec.yml holds env, phases, reports, artifacts and cache, and lives in the repository.
- Docker builds need privileged mode, an ECR login and a commit based image tag.
- Secrets come from Parameter Store or Secrets Manager, and the service role should be tightly scoped.
- post_build runs even after a failed build, so guard anything that publishes.
- Next up is **CodeDeploy**, which takes the artifact CodeBuild produced and rolls it out to EC2, ECS or Lambda with health checks and automatic rollback.
