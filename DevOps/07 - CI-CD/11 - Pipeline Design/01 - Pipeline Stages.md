# Pipeline Stages

*CI/CD › Pipeline Design*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-pipeline-stages

Rishi was the first DevOps hire at a food delivery startup in Hyderabad that handled about 60,000 orders a day. The whole CI/CD setup was one Jenkins job that ran a 400 line `deploy.sh`. It installed packages, built the Docker image, ran the tests, pushed the image and deployed, all in one go. Every run took 38 minutes, and developers had learned to push and go for chai.

Two things hurt the most. A missing semicolon caught by the linter only showed up at minute 31, because lint ran after the build and the tests. Then one Thursday a test failure got lost in the noise: the script had no `set -e`, so it carried on and deployed a broken order service. For 20 minutes about 4,000 orders failed at checkout. The manager asked Rishi a fair question: why can the pipeline not stop on its own when something is wrong? The answer was **stages**.

![Map of this topic. A black header node called Pipeline Stages points to six parts. What a stage is, an ordered group of jobs. Stages in real tools, GitLab, GitHub and Jenkins. The classic stages, build, test and deploy. Rishi's pipeline fix, from 38 minutes to 14. How stages run, in order, fail and stop. Interview questions, what they really ask.](../images/ci-cd-pipeline-stages/1796024764522-190545602.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Pipeline Stage Is

> 💡 **In one line**
> 
> A pipeline stage is a named, ordered phase of a CI/CD pipeline, such as build, test or deploy, that groups related jobs and must succeed before the next phase is allowed to start.

Think of a stage as a checkpoint. All the jobs inside one stage usually run at the same time, in parallel. The pipeline waits until every job in that stage finishes. If all of them pass, the next stage begins. If any job fails, the pipeline stops and the later stages never run.

That simple rule gives you three things Rishi's script did not have: **order**, so cheap checks run first; **gates**, so broken code never reaches deploy; and **visibility**, so anyone can see exactly which phase failed instead of scrolling through 400 lines of log.

---

## 2. The Classic Stages

Names change between teams, but most pipelines follow the same flow. Here is a typical set for a web service, with rough timings from a medium sized Node.js or Java project.

| Stage | What happens | Typical tools | Rough time |
|---|---|---|---|
| Source | Pipeline triggers on a push or pull request and checks out the commit | Git, webhooks | Seconds |
| Check | Lint, formatting, unit tests, fast static checks | ESLint, Prettier, JUnit, pytest | 1 to 4 minutes |
| Build | Compile code and build the artifact or image once | Maven, npm, docker build | 2 to 6 minutes |
| Test | Integration tests, security and dependency scans | Testcontainers, Trivy, Snyk | 3 to 10 minutes |
| Deploy to staging | Release the same artifact to a staging environment | Helm, kubectl, Argo CD | 1 to 3 minutes |
| Approval | Manual sign off or automatic checks pass | Environment protection rules | Minutes to hours |
| Deploy to production | Release to users, often gradually | Helm, Argo Rollouts, CodeDeploy | 1 to 10 minutes |

The order is not random. Each stage is slower and more expensive than the one before it, so failing early saves time and money.

---

## 3. How Stages Run

![A typical pipeline in two rows. First row from left to right: Check, lint and unit tests, highlighted in yellow. Build, the image is built once. Test, integration tests and scans. The Test stage leads down to the second row: Deploy staging with the same image. Approval, by a human or by checks, highlighted in yellow. Deploy production, release done, shown as the final outcome.](../images/ci-cd-pipeline-stages/1796024765343-703171324.png)

*Stages run one after another. The artifact is built once and the same one moves forward.*

Inside a stage, jobs run in parallel when there are enough runners. Across stages, the order is strict. So a *check* stage with lint and unit tests takes as long as its slowest job, not the sum of both.

![What happens at the end of a stage. A stage runs all its jobs together. The key question in yellow: did every job in the stage pass? If yes, the next stage starts with the same commit. If no, the pipeline stops and later stages are skipped, shown in grey. Then the team is told, and the fix lands in minutes, shown as the final outcome.](../images/ci-cd-pipeline-stages/1796024765924-634904521.png)

*A failed stage is a gate that closes. Nothing after it runs.*

> **Note**
> 
> Build once, deploy many. The image built in the build stage should be the exact image that reaches staging and production. Rebuilding for each environment means production might run code that was never tested.

---

## 4. Stages in GitLab CI

GitLab CI has a top level `stages` keyword, which makes the idea very visible. The order of that list is the order of the pipeline. Every job picks its stage with `stage:`.

```yaml
stages:
  - check
  - build
  - test
  - deploy-staging
  - deploy-production

default:
  image: node:22-alpine

lint:
  stage: check
  script:
    - npm ci
    - npm run lint

unit-test:
  stage: check
  script:
    - npm ci
    - npm test

build-image:
  stage: build
  image: docker:27
  services:
    - docker:27-dind
  variables:
    DOCKER_TLS_CERTDIR: "/certs"
  script:
    - echo "$CI_REGISTRY_PASSWORD" | docker login -u "$CI_REGISTRY_USER" --password-stdin "$CI_REGISTRY"
    - docker build -t "$CI_REGISTRY_IMAGE:$CI_COMMIT_SHORT_SHA" .
    - docker push "$CI_REGISTRY_IMAGE:$CI_COMMIT_SHORT_SHA"

integration-test:
  stage: test
  script:
    - npm ci
    - npm run test:integration

deploy-staging:
  stage: deploy-staging
  environment: staging
  script:
    - ./scripts/deploy.sh staging "$CI_COMMIT_SHORT_SHA"

deploy-production:
  stage: deploy-production
  environment: production
  script:
    - ./scripts/deploy.sh production "$CI_COMMIT_SHORT_SHA"
  rules:
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH
      when: manual
```

*.gitlab-ci.yml with five stages. lint and unit-test share the check stage, so they run in parallel.*

- **stages:** the ordered list. If you leave it out, GitLab uses its defaults: `.pre`, `build`, `test`, `deploy` and `.post`.
- **stage:** puts a job into one stage. A job with no stage lands in `test` by default.
- **image tag:** the image is tagged with `$CI_COMMIT_SHORT_SHA`, so staging and production deploy the exact image that was tested.
- **when: manual:** turns the production deploy into a button, which acts as the approval stage, and only on the default branch.

---

## 5. Stages in GitHub Actions and Jenkins

#### GitHub Actions: stages through needs

GitHub Actions has no `stages` keyword. Jobs run in parallel by default, and you build stages by chaining jobs with `needs`. A job with `needs: [lint, unit-test]` waits for both and is skipped if either fails.

```yaml
name: CI
on:
  push:
    branches: [main]
  pull_request:
jobs:
  lint:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: npm ci && npm run lint
  unit-test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: npm ci && npm test
  build:
    needs: [lint, unit-test]
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: docker build -t "web:${{ github.sha }}" .
  deploy-staging:
    needs: build
    if: github.ref == 'refs/heads/main'
    runs-on: ubuntu-latest
    environment: staging
    steps:
      - uses: actions/checkout@v4
      - run: ./scripts/deploy.sh staging "${{ github.sha }}"
```

*.github/workflows/ci.yml: lint and unit-test form the first stage, build the second, deploy-staging the third.*

When unit tests fail, `gh run view` shows the stage effect clearly. On a sample repo the output looks roughly like this; IDs and times will differ.

```plaintext
X main CI · 12087345519
Triggered via push about 3 minutes ago

JOBS
✓ lint in 41s (ID 33712894410)
X unit-test in 1m18s (ID 33712894466)
- build in 0s (ID 33712951032)
- deploy-staging in 0s (ID 33712951187)

ANNOTATIONS
X Process completed with exit code 1.
unit-test: .github#14
```

Lint passed, unit tests failed, and build and deploy were skipped. Rishi's broken deploy could not have happened here.

#### Jenkins: explicit stage blocks

```groovy
pipeline {
  agent any
  stages {
    stage('Checks') {
      parallel {
        stage('Lint') {
          steps { sh 'npm ci && npm run lint' }
        }
        stage('Unit tests') {
          steps { sh 'npm ci && npm test' }
        }
      }
    }
    stage('Build') {
      steps { sh 'docker build -t web:${GIT_COMMIT} .' }
    }
    stage('Deploy to staging') {
      when { branch 'main' }
      steps { sh './scripts/deploy.sh staging' }
    }
  }
}
```

*Declarative Jenkinsfile. The parallel block runs lint and unit tests side by side inside one stage.*

---

## 6. How the Big Tools Express Stages

| Tool | Stage keyword | Parallel work inside a stage | Order between stages |
|---|---|---|---|
| GitLab CI | stages and stage | Jobs in the same stage | Order of the stages list, or needs for a DAG |
| GitHub Actions | None, jobs only | Jobs without needs | needs between jobs |
| Jenkins declarative | stages and stage | parallel block | Order in the Jenkinsfile |
| Azure Pipelines | stages, jobs, steps | Jobs in a stage | Stage order or dependsOn |
| AWS CodePipeline | Stages with actions | Actions with the same run order | Order of stages in the pipeline |

The words differ, but the model is the same everywhere: ordered phases, parallel work inside a phase and a gate between phases.

---

## 7. Rishi's Pipeline, Rebuilt

Rishi spent one week splitting the 400 line script into stages on GitLab CI. Each step below was small.

1. **Turn on strict mode:** added `set -euo pipefail` to the remaining scripts so any failure stops the job.
2. **Move cheap checks first:** lint and unit tests went into a `check` stage that finishes in under 4 minutes.
3. **Build once:** the Docker image is built in one stage and tagged with the commit SHA.
4. **Run slow tests after the build:** integration tests and the image scan use the built image.
5. **Deploy the same image:** staging and production both pull the SHA tagged image.
6. **Add a gate:** production became a manual job, allowed only on the main branch after staging passed.

Lint errors now show up in about 3 minutes instead of 31. A full green pipeline takes 14 minutes, down from 38, because lint and unit tests run in parallel and nothing is rebuilt. Most importantly, a failed test can no longer reach checkout.

> 💡 **What changed**
> 
> The commands inside the pipeline barely changed. Rishi changed their order and added gates between them. Stages turned one long hopeful script into a series of checkpoints where bad code is stopped as early and as cheaply as possible.

---

## 8. Common Myths and Beginner Mistakes

**✅ Pros**

- Reality: more stages add waiting time; group fast related jobs into one stage.
- Reality: stages can pass in two minutes and still catch most mistakes if cheap checks come first.
- Reality: a stage only protects you if its jobs fail loudly with a non zero exit code.
- Reality: the same tested artifact should move through every later stage.

**❌ Cons**

- Myth: every tool or check needs its own stage.
- Myth: a proper pipeline with stages is always slow.
- Myth: having a test stage means broken code cannot reach production.
- Myth: each environment should build its own fresh image.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Slow stages first | Developers wait 30 minutes to learn about a typo | Lint and unit tests in the first stage |
| Rebuilding per environment | Production runs an image that was never tested | Build once, tag by commit, promote it |
| Scripts that swallow errors | A failing test does not fail the stage | Use set -euo pipefail and real exit codes |
| One giant stage | No parallelism and unclear failures | Split into a few clear stages with parallel jobs |
| No gate before production | Every merge goes live untested in staging | Add a manual job or protected environment |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are the typical stages of a CI/CD pipeline? | Source, check, build, test, deploy staging, approval, deploy production, with reasons for the order |
| What happens when a stage fails? | Pipeline stops, later stages are skipped, the team is notified |
| Jobs in one stage: sequential or parallel? | Parallel when runners are free; stages themselves run in order |
| How does GitHub Actions do stages? | No stage keyword; jobs chained with needs |
| Why build once and promote? | The exact tested artifact reaches production; no drift between environments |

#### A weak answer and a strong one

> Stages are build, test and deploy. The pipeline runs them one by one.

> A stage is an ordered phase that groups jobs and acts as a gate. Jobs inside a stage run in parallel, and if any fails the later stages are skipped. I order stages by cost: lint and unit tests first, then a single image build tagged with the commit SHA, then integration tests and scans, staging, an approval gate and production. In GitHub Actions I get the same effect with needs. At my last role this cut feedback on simple errors from 31 minutes to about 3.

---

## 10. Try This Today

Both GitLab.com and GitHub offer free CI minutes, and GitHub Actions is free on public repositories.

- **Create a repo:** make a small public repo with a `package.json` that has `lint` and `test` scripts, even if they only run `echo ok`.
- **Add stages:** copy the GitHub Actions example above, or the GitLab one into `.gitlab-ci.yml`, and push.
- **Break it on purpose:** change the test script to `exit 1`, push and watch build and deploy get skipped.
- **Measure:** note how long the first stage takes, then move a slow job to the end and compare.

---

## 11. Key Takeaways

- A stage is an ordered phase of a pipeline that groups jobs and acts as a gate.
- Jobs inside a stage run in parallel; stages run one after another, and a failure stops everything after it.
- Put cheap, fast checks first so mistakes are caught in minutes.
- Build the artifact once and promote the same one through staging and production.
- GitLab and Jenkins have explicit stages; GitHub Actions builds them with needs.
- Next up is **Jobs**, which looks inside a stage at the unit of work that actually runs on a runner, and how to design jobs well.
