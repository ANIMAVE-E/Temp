# Variables

*CI/CD › GitLab CI (Concept)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-variables

Tejas ran DevOps for a logistics startup in Hyderabad with 14 microservices on AWS. One Monday morning the finance team forwarded an AWS billing alert: the monthly bill, usually around ₹1.2 lakh, had crossed ₹4.6 lakh in three days. Someone was running large GPU instances in two regions the company had never used.

It took Tejas two hours to find the cause. Eight months earlier, a developer had pasted an AWS access key and secret straight into `.gitlab-ci.yml` to get a deploy job working. Later, an intern mirrored the repository to a public GitHub account as a portfolio project. Bots scanning public code found the key within hours. While cleaning up, Tejas found a second surprise: the staging tests had been hitting the production API for weeks, because a project setting called `API_URL` quietly overrode the staging value written in the YAML.

Both problems came from the same topic. Nobody on the team really knew how GitLab CI/CD variables work, where secrets belong, or which value wins when one name is set in two places.

![Map of this topic. A black header node labelled Variables points to six parts. What variables are, settings and secrets. Which value wins, the precedence order. Variables in YAML, global, job and manual. Passing between jobs, dotenv reports. Settings variables, protected, masked and scoped. And interview questions, what they really ask.](../images/ci-cd-variables/1796023296740-867730696.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What GitLab CI/CD Variables Are

> 💡 **In one line**
> 
> A GitLab CI/CD variable is a named value that GitLab injects into a job as an environment variable, so scripts can read settings and secrets without writing them into the code.

Inside a job, a variable is just an environment variable. Your script reads it as `$APP_NAME` in bash, exactly like any other. What makes GitLab variables useful is *where* you can define them and the controls around them.

| Where it is defined | Who can see the value | Typical use |
|---|---|---|
| Predefined by GitLab | Every job, automatically | Commit SHA, branch name, registry address |
| Global variables in .gitlab-ci.yml | Anyone who can read the repository | Region, app name, tool versions |
| Job variables in .gitlab-ci.yml | Anyone who can read the repository | A setting only one job needs |
| Project settings | Maintainers of the project | Deploy keys, API tokens, environment URLs |
| Group settings | Owners of the group | Values shared by many projects, like a registry login |
| Instance settings (self managed) | GitLab administrators | Company wide proxy or mirror settings |
| Pipeline variables | Whoever starts the pipeline | A one off value for a manual or scheduled run |

The rule of thumb is simple. Anything safe to show in a code review goes in the YAML. Anything secret, or anything that differs per environment, goes in settings.

---

## 2. Defining Variables in .gitlab-ci.yml

Variables at the top of the file apply to every job. Variables inside a job apply only to that job and override a global variable with the same name.

```yaml
variables:
  APP_NAME: shipment-api
  AWS_DEFAULT_REGION: ap-south-1
  DEPLOY_ENV:
    value: "staging"
    options:
      - "staging"
      - "production"
    description: "Environment to deploy when you run the pipeline by hand"

build-image:
  stage: build
  image: docker:27
  services:
    - docker:27-dind
  variables:
    DOCKER_TLS_CERTDIR: "/certs"
    IMAGE_TAG: $CI_REGISTRY_IMAGE:$CI_COMMIT_SHORT_SHA
  script:
    - echo "$CI_REGISTRY_PASSWORD" | docker login -u "$CI_REGISTRY_USER" --password-stdin "$CI_REGISTRY"
    - docker build -t "$IMAGE_TAG" .
    - docker push "$IMAGE_TAG"
```

*Global variables, a job variable built from predefined ones, and a dropdown for manual runs.*

- **APP_NAME and AWS_DEFAULT_REGION:** plain, non secret settings every job can read. The AWS CLI picks up `AWS_DEFAULT_REGION` on its own.
- **DEPLOY_ENV with options:** when someone clicks **Build > Pipelines > New pipeline**, GitLab shows a dropdown with staging and production, prefilled with staging, and the description as help text.
- **IMAGE_TAG:** a job variable built from two predefined variables. GitLab expands `$CI_REGISTRY_IMAGE` and `$CI_COMMIT_SHORT_SHA` before the script runs.
- **docker login with --password-stdin:** the registry password goes in through stdin so it never appears in the process list or the log.

> **Note**
> 
> To write a literal dollar sign in a YAML variable value, use `$$`. A single `$` is treated as the start of a variable reference.

---

## 3. Predefined Variables You Will Use Constantly

GitLab sets well over a hundred variables in every job. A handful cover most real pipelines.

| Variable | Example value | Used for |
|---|---|---|
| CI_COMMIT_SHA / CI_COMMIT_SHORT_SHA | 7c41e9ab (short form) | Image tags, release names |
| CI_COMMIT_REF_NAME | main or feature/eta-fix | Logs and messages |
| CI_COMMIT_REF_SLUG | feature-eta-fix | Safe names for URLs, namespaces, cache keys |
| CI_DEFAULT_BRANCH | main | Rules that allow deploys only from the default branch |
| CI_PIPELINE_SOURCE | push, merge_request_event, schedule, web | Rules that change behaviour per trigger |
| CI_REGISTRY_IMAGE | registry.gitlab.com/group/project | Where to push container images |
| CI_JOB_TOKEN | a short lived token | Calling the GitLab API or registry as this job |
| CI_PROJECT_DIR | /builds/group/project | Absolute paths inside the job |

```yaml
show-context:
  stage: test
  image: alpine:3.20
  script:
    - echo "Project $CI_PROJECT_PATH on branch $CI_COMMIT_REF_NAME"
    - echo "Commit $CI_COMMIT_SHORT_SHA from a $CI_PIPELINE_SOURCE pipeline"
    - echo "Image will be $CI_REGISTRY_IMAGE:$CI_COMMIT_SHORT_SHA"
```

On GitLab.com the job log looks like this. The log prints each command as written, then the expanded output underneath; your paths and SHA will differ.

```plaintext
$ echo "Project $CI_PROJECT_PATH on branch $CI_COMMIT_REF_NAME"
Project rapidship/shipment-api on branch main
$ echo "Commit $CI_COMMIT_SHORT_SHA from a $CI_PIPELINE_SOURCE pipeline"
Commit 7c41e9ab from a push pipeline
$ echo "Image will be $CI_REGISTRY_IMAGE:$CI_COMMIT_SHORT_SHA"
Image will be registry.gitlab.com/rapidship/shipment-api:7c41e9ab
```

---

## 4. Settings Variables: Protected, Masked, Scoped

Secrets go under **Settings > CI/CD > Variables** in the project or group. Each variable there has a few switches, and each switch exists for a real attack or accident.

| Option | What it does | Why it matters |
|---|---|---|
| Protected | Only pipelines on protected branches and tags get the value | A feature branch cannot read the production key |
| Masked | The value is replaced with [MASKED] in job logs | An accidental echo does not leak it |
| Masked and hidden | Masked, and the value cannot be viewed again in the UI | Even maintainers cannot copy it back out |
| Environment scope | Value applies only to jobs deploying to that environment | Same name, different value for staging and production |
| Type: File | GitLab writes the value to a temp file and the variable holds its path | Tools that want a file, like a kubeconfig |
| Expand variable reference | When off, a $ in the value is kept literally | Passwords that contain a dollar sign |

A masked value has to meet a few rules: at least 8 characters, a single line, no spaces, and only a limited set of characters. If GitLab refuses to mask a value, it is usually because of one of these.

Here is what an accidental `echo` of a masked variable looks like in the log.

```plaintext
$ echo "Using token $DEPLOY_TOKEN"
Using token [MASKED]
```

You can also set variables from the terminal with the GitLab CLI. Piping the value in keeps it out of your shell history.

```bash
cat ./secrets/aws_secret.txt | glab variable set AWS_SECRET_ACCESS_KEY --scope production --protected --masked
glab variable set API_URL --value "https://api.staging.example.com" --scope staging
```

*--scope sets the environment scope. Run these from inside the project's Git folder after glab auth login.*

Environment scope only applies to jobs that declare an `environment`. This deploy job gets the production values only when `DEPLOY_ENV` is production.

```yaml
deploy:
  stage: deploy
  image:
    name: amazon/aws-cli:2.22.0
    entrypoint: [""]
  environment:
    name: $DEPLOY_ENV
  script:
    - aws sts get-caller-identity --query Account --output text
    - aws ecs update-service --cluster "$ECS_CLUSTER" --service shipment-api --force-new-deployment --query service.status --output text
  rules:
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH
```

*The aws-cli image sets aws as its entrypoint, so it is cleared here to let GitLab run the script with a shell.*

```plaintext
$ aws sts get-caller-identity --query Account --output text
491285736104
$ aws ecs update-service --cluster "$ECS_CLUSTER" --service shipment-api --force-new-deployment --query service.status --output text
ACTIVE
```

---

## 5. Which Value Wins: Precedence

This is the part that caught Tejas's staging tests. When the same name is defined in several places, GitLab uses a fixed order. Settings variables beat YAML variables, which surprises most people.

![Precedence from highest at the top to lowest at the bottom. A black header says highest wins, checked from top to bottom. First, pipeline variables from a manual run, trigger, schedule or API call, in yellow. Then settings variables, project then group then instance, also in yellow. Then dotenv report variables from earlier jobs. Then YAML variables, job level then global. At the bottom in grey, predefined variables such as CI_COMMIT_SHA.](../images/ci-cd-variables/1796023297518-856385927.png)

*A higher level always overrides a lower one with the same name.*

So when a project variable `API_URL` pointed at production with the default `*` scope, it silently beat the `API_URL` that the test job set in YAML. The fix was to scope the project variable to the `production` environment only, so the test job, which has no environment, fell back to the YAML value.

Within groups, the closest subgroup wins over its parent. Security policy variables, on tiers that have them, sit above everything listed here.

---

## 6. Passing a Value From One Job to Another

Each job runs in a fresh environment, so an `export` in one job does not reach the next. To pass a value forward, write it to a dotenv file and publish it as a report artifact.

```yaml
build-image:
  stage: build
  script:
    - echo "IMAGE_TAG=$CI_REGISTRY_IMAGE:$CI_COMMIT_SHORT_SHA" >> build.env
  artifacts:
    reports:
      dotenv: build.env

deploy-staging:
  stage: deploy
  needs:
    - job: build-image
      artifacts: true
  script:
    - echo "Deploying $IMAGE_TAG"
```

![Flow from top to bottom. The build-image job writes IMAGE_TAG to build.env. artifacts reports dotenv makes GitLab store the file, highlighted in yellow. The deploy job lists build-image under needs with artifacts true. The deploy-staging job, the black outcome node, sees IMAGE_TAG as a normal variable.](../images/ci-cd-variables/1796023298227-868473274.png)

*A dotenv report turns lines in a file into variables for later jobs.*

```plaintext
$ echo "Deploying $IMAGE_TAG"
Deploying registry.gitlab.com/rapidship/shipment-api:7c41e9ab
```

---

## 7. How Tejas Fixed It

1. **Deactivated the leaked key** in IAM first. Deleting it from the YAML does nothing, because it stays in Git history and in every clone.
2. **Terminated the GPU instances** and opened a case with AWS support about the unauthorised usage.
3. **Removed all secrets from .gitlab-ci.yml** and moved them to project variables, set to masked and hidden, protected, and scoped to production.
4. **Scoped API_URL** separately for staging and production, so test jobs fell back to the YAML value.
5. **Protected the main branch** so only reviewed merges could ever receive production variables.
6. **Added secret detection** to the pipeline with GitLab's Secret Detection template to catch the next pasted key.

> 💡 **The bigger lesson**
> 
> A secret in a repository is leaked the moment it is committed, not the moment someone notices. Masking protects logs, protection protects branches, and scoping protects environments. You want all three, and long term, short lived credentials through OIDC with id_tokens are better than any stored key.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Secrets in .gitlab-ci.yml | Every clone and fork has the secret forever | Use masked, protected settings variables |
| Production keys not protected | Any branch pipeline can read and misuse them | Tick Protected and protect main |
| Expecting YAML to override settings | A settings value silently wins | Learn the precedence order and scope values |
| export in one job, read in the next | The variable is empty in the next job | Use a dotenv report artifact |
| Turning on CI_DEBUG_TRACE in production | The log can expose every variable value | Use it only on test projects, then turn it off |
| Value with $ in it | Part of the password disappears | Turn off Expand variable reference |

---

## 9. Common Myths

**✅ Pros**

- Reality: masking only hides values in logs; anyone who can change the pipeline can still send them elsewhere.
- Reality: variables in project settings override the same name in the YAML.
- Reality: deleting a secret in a new commit leaves it in history, so it must be rotated.
- Reality: environment scoped variables apply only to jobs that declare that environment.

**❌ Cons**

- Myth: a masked variable is completely safe from any job.
- Myth: the value in .gitlab-ci.yml always wins because it is closest to the job.
- Myth: removing a leaked key from the file fixes the leak.
- Myth: scoping a variable to production applies it to every job on main.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Where do you store secrets in GitLab CI? | Settings variables, masked and hidden, protected, environment scoped, or an external secrets manager |
| Protected versus masked? | Protected limits which branches get it; masked hides it in logs |
| Which value wins if a name is set twice? | Pipeline, then settings, then dotenv, then job YAML, then global YAML, then predefined |
| How do you pass a value between jobs? | artifacts:reports:dotenv plus needs with artifacts |
| How do you tag images uniquely? | CI_COMMIT_SHORT_SHA or CI_COMMIT_SHA with CI_REGISTRY_IMAGE |
| A key was committed. What now? | Revoke and rotate first, check usage, then move it to a protected masked variable |

#### A weak answer and a strong one

> We put secrets in GitLab variables and mark them masked so nobody can see them.

> Non secret settings live in the YAML. Secrets go in project or group variables, masked and hidden, protected so only protected branches get them, and scoped per environment. I know settings beat YAML in precedence, so I scope production values carefully. For AWS I prefer OIDC with id_tokens over stored keys. After a key once leaked from our YAML, we rotated it first and added secret detection.

The strong answer separates masking from protection, shows the candidate knows the precedence trap, and talks about a real incident response.

---

## 11. Try This Today

About 30 minutes on a free GitLab.com project.

1. Add the `show-context` job from section 3 and read the expanded values in the job log.
2. Create a project variable `DEMO_TOKEN` with a random 20 character value, masked, and `echo` it in a job. Confirm the log shows `[MASKED]`.
3. Set `GREETING: hello-from-yaml` in the YAML and a project variable `GREETING` with a different value. See which one the job prints.
4. Add the `DEPLOY_ENV` dropdown and start a pipeline from **Build > Pipelines > New pipeline**.
5. Pass a value between two jobs with a dotenv report.

Tejas ran the same drill with the whole team the week after the incident. Three months later the AWS bill was back to ₹1.2 lakh, staging tests hit staging, and the secret detection job had already blocked two pasted tokens before they reached main.

---

## 12. Key Takeaways

- Inside a job, a GitLab variable is just an environment variable.
- Plain settings go in the YAML; secrets go in settings variables that are masked, protected and scoped.
- Settings variables override YAML variables, and pipeline variables override both.
- Use dotenv report artifacts to pass values from one job to another.
- A committed secret must be revoked and rotated; deleting it from the file is not enough.
- Next up is **Cache**, which shows how to reuse downloaded dependencies between pipelines so jobs spend minutes building, not downloading.
