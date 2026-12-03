# Pipeline Dependencies

*CI/CD › Pipeline Design*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-pipeline-dependencies

Ruhi was the only DevOps engineer at a logistics startup in Gurugram with 28 engineers. Their GitLab monorepo held four services: tracking in Go, billing in Java, a notifications service and the API used by the driver mobile app. The pipeline had three classic stages, build, test and deploy, and every merge to `main` took about 34 minutes.

One Monday morning the tracking service started showing wrong delivery ETAs for around 12,000 parcels a day. The fix was four lines of Go. Building and testing tracking on its own took about 6 minutes, yet the hotfix sat in the pipeline for 34, because every test job waited for the 11 minute billing build and every deploy job waited for every test. The same week, a backend change renamed one API field. The driver app team ran their contract tests by hand only after releases, forgot that day, and the app crashed for about 1,400 drivers for 50 minutes. Ruhi's pipeline had plenty of jobs. What it lacked was the right links between them.

![Map of this topic. In the centre is Pipeline Dependencies. Around it are six parts: stages versus a graph, wait for all or some. GitLab needs, start as soon as ready. GitHub Actions needs, the job graph and results. Outputs and artifacts, passing data forward. Pipeline to pipeline, using trigger and workflow_run. And interview questions, what they really ask.](../images/ci-cd-pipeline-dependencies/1796024914278-529813861.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Pipeline Dependencies Are

> 💡 **In one line**
> 
> A pipeline dependency is an explicit rule that one job, or one whole pipeline, must wait for another to finish successfully, usually because it needs its result, such as a compiled binary, an image tag or a passing test run.

Dependencies answer two separate questions, and beginners often mix them up. **Order:** when is this job allowed to start? **Data:** what files or values does it get from earlier jobs? GitLab and GitHub Actions both use a `needs` keyword for order, and artifacts or outputs for data.

There are also two scopes. Most of the time you link jobs inside one pipeline. Sometimes you link whole pipelines, for example a backend release that must kick off the mobile team's contract tests in a different repository.

---

## 2. Stages Versus a Dependency Graph

Classic stages are like school periods. Nobody goes to the second period until everyone has finished the first. That is simple to read, but one slow job holds everyone back.

|  | Stage based | Graph based (needs) |
|---|---|---|
| When a job starts | After every job in the earlier stage finishes | As soon as the jobs it lists finish |
| Effect of one slow job | Delays every later job | Delays only the jobs that need it |
| Artifacts downloaded by default | From all jobs in earlier stages | Only from the jobs it needs |
| Readability | Very easy to scan | Needs a graph view to follow |
| Best for | Small pipelines with a few jobs | Monorepos and many parallel services |

The graph is a **directed acyclic graph**, or DAG. Directed, because dependencies point one way. Acyclic, because a job can never end up waiting for itself. Both GitLab and GitHub reject a configuration with a loop.

![Ruhi's pipeline as a graph. build-tracking, Go, about 2 minutes, leads to test-tracking, which now starts at minute 2 and is highlighted in yellow. build-billing, Java, about 11 minutes, leads to test-billing, which waits only for billing. lint has needs set to an empty list and starts at once. Both lint and test-tracking lead to deploy-tracking, shown in black, live in about 9 minutes.](../images/ci-cd-pipeline-dependencies/1796024915374-528579157.png)

*With needs, the tracking path no longer waits for the slow billing build.*

---

## 3. needs in GitLab CI

Here is the pipeline Ruhi ended up with. Stages are still there for the pipeline view, but `needs` decides when each job really starts.

```yaml
stages: [build, test, deploy]

build-tracking:
  stage: build
  image: golang:1.23
  script:
    - cd services/tracking && go build -o bin/tracking ./cmd/server
  artifacts:
    paths:
      - services/tracking/bin/
    expire_in: 1 day

build-billing:
  stage: build
  image: maven:3.9-eclipse-temurin-21
  script:
    - cd services/billing && mvn -B -q package -DskipTests
  artifacts:
    paths:
      - services/billing/target/*.jar
    expire_in: 1 day

lint:
  stage: test
  image: golangci/golangci-lint:v1.61.0
  needs: []
  script:
    - cd services/tracking && golangci-lint run

test-tracking:
  stage: test
  image: golang:1.23
  needs: [build-tracking]
  script:
    - cd services/tracking && go test ./...

test-billing:
  stage: test
  image: maven:3.9-eclipse-temurin-21
  needs: [build-billing]
  script:
    - cd services/billing && mvn -B -q test

deploy-tracking:
  stage: deploy
  image: alpine:3.20
  needs:
    - job: build-tracking
    - job: test-tracking
      artifacts: false
    - job: lint
      artifacts: false
  script:
    - ./scripts/deploy.sh tracking services/tracking/bin/tracking
  rules:
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH

trigger-driver-app:
  stage: deploy
  needs: [deploy-tracking]
  trigger:
    project: logistics/driver-app
    branch: main
    strategy: depend
  rules:
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH
```

*`.gitlab-ci.yml` for the monorepo. Passes `yamllint`; check it in your project with the pipeline editor's Validate tab.*

- **needs: [build-tracking]:** `test-tracking` starts the moment the Go build finishes, without waiting for billing.
- **needs: []:** `lint` has nothing to wait for, so it starts at the very beginning of the pipeline, even though it sits in the test stage.
- **artifacts: false:** `deploy-tracking` must wait for tests and lint to pass, but only downloads the binary from `build-tracking`. Less download time and no surprise files.
- **trigger with strategy: depend:** starts the driver app pipeline in another project and waits for it. If the downstream pipeline fails, this job fails too.

Jobs can also need other jobs in the same stage, which lets you drop stages entirely if you want. In stage based jobs, the older `dependencies:` keyword controls which earlier jobs' artifacts are downloaded, without changing order.

> **Note**
> 
> If a job lists a job in `needs` that is not in the pipeline, for example because its `rules` excluded it, GitLab refuses to create the pipeline. Either keep the rules of both jobs in step, or mark the link `optional: true`.

---

## 4. needs and Outputs in GitHub Actions

In GitHub Actions, jobs run in parallel by default. `needs` is the only way to create order, and it also gives a job access to the results and outputs of the jobs it lists.

```yaml
name: release

on:
  push:
    branches: [main]

permissions:
  contents: read

jobs:
  version:
    runs-on: ubuntu-latest
    outputs:
      tag: ${{ steps.meta.outputs.tag }}
    steps:
      - id: meta
        run: echo "tag=$(date +%Y%m%d)-${GITHUB_SHA::7}" >> "$GITHUB_OUTPUT"

  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-go@v5
        with:
          go-version: '1.23'
      - run: go build -o bin/tracking ./cmd/server
      - uses: actions/upload-artifact@v4
        with:
          name: tracking-bin
          path: bin/tracking
          retention-days: 1

  test:
    needs: build
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-go@v5
        with:
          go-version: '1.23'
      - run: go test ./...

  scan:
    needs: build
    runs-on: ubuntu-latest
    steps:
      - uses: actions/download-artifact@v4
        with:
          name: tracking-bin
          path: bin
      - run: sha256sum bin/tracking

  deploy:
    needs: [version, test, scan]
    runs-on: ubuntu-latest
    environment: production
    steps:
      - uses: actions/checkout@v4
      - uses: actions/download-artifact@v4
        with:
          name: tracking-bin
          path: bin
      - name: Deploy
        env:
          TAG: ${{ needs.version.outputs.tag }}
        run: ./scripts/deploy.sh tracking "bin/tracking" "$TAG"

  notify:
    needs: deploy
    if: failure()
    runs-on: ubuntu-latest
    steps:
      - name: Report
        env:
          DEPLOY_RESULT: ${{ needs.deploy.result }}
        run: echo "deploy finished with ${DEPLOY_RESULT}"
```

*`.github/workflows/release.yml` for a tracking service in its own repository. Passes `actionlint`.*

- **version and build:** have no `needs`, so both start at once.
- **test and scan:** both need `build`, so they run side by side after it.
- **deploy:** waits for `version`, `test` and `scan`. That diamond shape is a typical DAG.
- **needs.version.outputs.tag:** a small string passed from one job to another through `$GITHUB_OUTPUT` and the job's `outputs` map.
- **needs.deploy.result:** one of `success`, `failure`, `cancelled` or `skipped`. The `notify` job uses `if: failure()` so it runs only when something it depends on failed.

In the Actions tab, the run summary draws this graph for you. A green run of this workflow looks roughly like this:

```plaintext
release  #212  main  Success  Total duration 6m 48s

version   Success   4s
build     Success   1m 52s
test      Success   2m 31s
scan      Success   21s
deploy    Success   1m 37s
notify    Skipped
```

---

## 5. Passing Data: Outputs, Artifacts and Cache

Every job runs on a fresh machine, so nothing on disk survives from one job to the next. You must pass data on purpose.

| Mechanism | Size | Lives for | Use it for |
|---|---|---|---|
| Job outputs | Small strings | The current run | Image tags, versions, true or false flags |
| Artifacts | Files, up to several GB | Days, set by retention | Binaries, test reports, built websites |
| Cache | Files, best effort | Across many runs | Dependency folders like node_modules or .m2 |

> 💡 **Artifacts are not cache**
> 
> An artifact is the output of this run, and a later job depends on it being there. A cache is only a speed up, and your job must still work if it is missing. Mixing them up leads to deploys of yesterday's binary.

GitLab has no job outputs keyword. The usual trick is a `build.env` file with lines like `IMAGE_TAG=20261130-a1b2c3d`, saved with `artifacts: reports: dotenv: build.env`. Jobs that need that job get `IMAGE_TAG` as a normal variable.

With `actions/upload-artifact@v4`, an artifact name is unique within a run and cannot be changed once uploaded. Two matrix jobs uploading the same name will fail, so add the matrix value to the name.

---

## 6. Linking Whole Pipelines Together

Sometimes the dependency crosses a repository boundary. Ruhi's driver app incident was exactly that.

![A cross pipeline dependency in two rows. First row: the backend pipeline, where deploy-tracking passes, leads to the trigger job with strategy depend, highlighted in yellow, which starts the driver app pipeline that runs contract tests. Second row: the status is sent back while the trigger job waits, and the final outcome in black is that the backend pipeline is green only if both passed.](../images/ci-cd-pipeline-dependencies/1796024916485-174219390.png)

*With strategy: depend, the upstream pipeline reflects the downstream result.*

#### GitLab: multi project and parent child pipelines

A job with `trigger: project:` starts a pipeline in another project. A job with `trigger: include:` starts a child pipeline from a YAML file in the same project, which is a neat way to split a huge monorepo config. Without `strategy: depend`, the trigger job turns green as soon as the downstream pipeline is created.

#### GitHub Actions: workflow_run

```yaml
name: contract-tests

on:
  workflow_run:
    workflows: [release]
    types: [completed]
    branches: [main]

jobs:
  contracts:
    if: github.event.workflow_run.conclusion == 'success'
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Run contract tests against the new API
        env:
          RUN_ID: ${{ github.event.workflow_run.id }}
        run: |
          echo "Testing release run ${RUN_ID}"
          npm ci
          npm run test:contracts
```

*`.github/workflows/contract-tests.yml`. Passes `actionlint`.*

`workflow_run` fires when the named workflow completes, whatever the result, so the `if` on the conclusion is essential. Two limits to remember: the workflow file must exist on the default branch, and GitHub allows at most three levels of workflows chained this way.

#### Jenkins: the build step

```groovy
stage('Driver app contract tests') {
  steps {
    build job: 'driver-app/main',
          wait: true,
          propagate: true,
          parameters: [string(name: 'API_COMMIT', value: env.GIT_COMMIT)]
  }
}
```

*A stage in a Declarative Jenkinsfile. `propagate: true` fails this stage if the downstream job fails.*

---

## 7. Ruhi's Pipeline, Fixed Properly

1. **Draw the real graph:** on a whiteboard, list each job and what it truly needs. Most test jobs needed one build, not all four.
2. **Add needs per service:** each test job needs only its own build job.
3. **Free the quick checks:** `needs: []` on lint and secret scanning so they start at minute zero.
4. **Trim downloads:** `artifacts: false` on links that are only about order. The deploy job went from pulling 1.8 GB to 40 MB.
5. **Link the mobile pipeline:** a trigger job with `strategy: depend` runs driver app contract tests after every tracking deploy.
6. **Check the graph view:** in the GitLab pipeline page, group jobs by job dependencies and confirm the shape matches the whiteboard.

The next ETA hotfix went live 9 minutes after merge instead of 34. The full pipeline dropped to about 16 minutes because billing no longer held up the other three services. Two weeks later, another field rename failed the driver app contract tests inside the backend pipeline, and nobody's phone crashed.

---

## 8. Common Myths

**✅ Pros**

- Reality: needs makes a pipeline faster without removing a single check.
- Reality: a job that needs another only gets its files when that job saved them as artifacts.
- Reality: a trigger job reflects the downstream result only with strategy: depend.
- Reality: stages still help humans read the pipeline even when needs controls timing.

**❌ Cons**

- Myth: the only way to speed up a pipeline is to delete slow tests.
- Myth: jobs share a workspace, so files from the build are just there.
- Myth: a green trigger job means the downstream pipeline passed.
- Myth: once you use needs, stages are useless and must be removed.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Expecting files to carry over between jobs | The deploy job finds an empty folder | Upload artifacts and download them where needed |
| Using cache to pass a build output | An old or missing binary gets deployed | Use artifacts for outputs, cache for dependencies |
| Needing a job excluded by rules | GitLab refuses to create the pipeline | Match rules or use optional: true |
| Trigger job without strategy: depend | Upstream is green while downstream is red | Add strategy: depend |
| workflow_run without a conclusion check | Contract tests run after a failed release | Check workflow_run.conclusion == 'success' |
| Same artifact name in matrix jobs | Upload fails on the second job | Include the matrix value in the name |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Stages versus needs? | Stages wait for all earlier jobs; needs builds a DAG so jobs start when their own inputs are ready |
| How do you pass a value between jobs? | GITHUB_OUTPUT and job outputs, or dotenv artifacts in GitLab |
| Artifacts versus cache? | Artifacts are required outputs of this run; cache is an optional speed up across runs |
| How do you trigger another repository's pipeline? | GitLab trigger with strategy: depend, GitHub workflow_run or repository_dispatch, Jenkins build step |
| Why might a needs pipeline fail to start? | A needed job is excluded by rules; fix the rules or mark it optional |

#### A weak answer and a strong one

> I use stages so that build happens before test and test happens before deploy.

> I start with stages for readability, then add needs so each job waits only for what it actually uses. In a monorepo that stopped a slow Java build from delaying a Go hotfix, which went from 34 minutes to 9. Data moves through artifacts for files and outputs for small values, never through cache. For the mobile team's repository I used a trigger job with strategy: depend, so a breaking API change fails our pipeline, not their users.

The strong answer separates order from data, gives a measured result and shows awareness of dependencies beyond one repository.

---

## 11. Try This Today

About 30 minutes on a free GitLab.com project or a free public GitHub repository.

- **Build a slow job:** create two build jobs, one with `sleep 10` and one with `sleep 120`, and a test job for each, all in classic stages.
- **Measure:** note when the fast test job starts in the pipeline view.
- **Add needs:** link each test job only to its own build, run again and compare start times.
- **Pass a value:** in GitHub Actions, write `tag=v1` to `$GITHUB_OUTPUT` in one job and print `needs.<job>.outputs.tag` in another.

---

## 12. Key Takeaways

- Dependencies control two things: when a job starts and what data it receives.
- Stages wait for everything before them; needs builds a graph so jobs start as soon as their inputs are ready.
- Pass small values with outputs, files with artifacts, and keep cache only for speed.
- Link pipelines across repositories with GitLab trigger and strategy: depend, GitHub workflow_run or the Jenkins build step.
- Always check the downstream result, or a green upstream pipeline can hide a red one.
- Next up is **Pipeline Triggers**, which covers every way a pipeline can start, from pushes and pull requests to manual runs, webhooks and API calls.
