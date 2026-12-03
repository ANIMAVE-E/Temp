# Jobs

*CI/CD › Pipeline Design*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-jobs

Samar moved from backend work to DevOps at a digital lending company in Gurugram. The loan service had a single GitHub Actions job called `ci`. It compiled the Java code, ran 1,900 unit tests, started PostgreSQL, ran integration tests, built a Docker image and pushed it. One job, one runner, 42 minutes every time.

The pain came in three forms. One flaky integration test failed about once a day, and the only option was to rerun all 42 minutes. Once the integration step hung on a database lock and the job sat there for six hours, because nobody had set a timeout and GitHub's default is 360 minutes. And when Samar tried to split the work, the new test job could not find the JAR the build job had just produced. The team was burning runner minutes and patience. Samar needed to understand **jobs** properly.

![Map of this topic. A black header node called Jobs points to six parts. What a job is, one unit on one runner. Sharing between jobs, artifacts and outputs. Anatomy of a job, runner, needs and timeout. Samar's split pipeline, from 42 minutes to 13. How a job runs, on a fresh machine every time. Interview questions, what they really ask.](../images/ci-cd-jobs/1796024911935-618610963.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Job Is

> 💡 **In one line**
> 
> A job is the unit of work in a CI/CD pipeline: a set of steps that runs from start to finish on one runner, in its own fresh environment, and ends with a single pass or fail result.

The previous topic grouped jobs into stages. Now zoom in. A job is what the CI system actually schedules. It is the thing that waits in a queue, gets a runner, shows up as one row in the pipeline view and can be retried on its own.

Three properties matter most. A job runs on **one runner**, so all its steps share the same disk and tools. A job gets a **fresh environment**, so nothing from the last job is there unless you pass it. And a job has **one result**: if any step fails, the job fails. Inside a job, the individual commands are called steps, which is the next topic.

---

## 2. How a Job Runs

![Life of a job in two rows. First row from left to right: Queued, the job waits for a runner. Runner picks it, matching runs-on or runner tags. Fresh environment, a clean VM or container, highlighted in yellow. This leads down to the second row: Steps run, such as checkout, build and test. Result, decided by the exit code, highlighted in yellow. Torn down, only artifacts survive, shown as the final outcome.](../images/ci-cd-jobs/1796024912840-396318940.png)

*Every job starts clean and ends with its machine thrown away.*

On GitHub hosted runners, each job gets a brand new virtual machine. On GitLab with the Docker executor, each job gets a new container from the job's `image`. Either way, when the job ends, the environment is destroyed. That is why Samar's test job could not see the JAR: it was built on a machine that no longer existed.

> **Note**
> 
> Fresh environments are a feature, not a bug. They make jobs repeatable, because nothing left behind by an earlier run can change the result.

---

## 3. Anatomy of a Job

These are the settings a working engineer touches most often. GitHub Actions and GitLab CI name them differently but do the same things.

| What you control | GitHub Actions key | GitLab CI key | Why it matters |
|---|---|---|---|
| Where it runs | runs-on | tags and image | Picks the runner and the OS or container |
| What it waits for | needs | needs or stage order | Builds the order of the pipeline |
| When it runs | if | rules | Skips jobs on branches or events where they make no sense |
| How long it may run | timeout-minutes | timeout | Stops hung jobs from burning hours |
| Runs of one job definition | strategy.matrix | parallel:matrix | Same job across versions or platforms |
| Files for later jobs | actions/upload-artifact | artifacts | Passes build output forward |
| Small values for later jobs | outputs | artifacts:reports:dotenv | Passes a version or tag forward |
| Failure that should not block | continue-on-error | allow_failure | Lets an advisory check fail without stopping the pipeline |

---

## 4. Jobs in GitHub Actions

Here is the loan service pipeline after Samar split it into three jobs. Each one has a clear purpose, a timeout and only what it needs.

```yaml
name: CI
on:
  push:
    branches: [main]
  pull_request:
concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: true
jobs:
  unit-test:
    runs-on: ubuntu-latest
    timeout-minutes: 10
    strategy:
      matrix:
        java: ["17", "21"]
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: ${{ matrix.java }}
          cache: maven
      - run: mvn -B test
  build:
    needs: unit-test
    runs-on: ubuntu-latest
    timeout-minutes: 15
    outputs:
      version: ${{ steps.meta.outputs.version }}
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: "21"
          cache: maven
      - run: mvn -B -DskipTests package
      - id: meta
        run: echo "version=1.4.${{ github.run_number }}" >> "$GITHUB_OUTPUT"
      - uses: actions/upload-artifact@v4
        with:
          name: loan-service-jar
          path: target/loan-service.jar
          retention-days: 5
  integration-test:
    needs: build
    runs-on: ubuntu-latest
    timeout-minutes: 20
    services:
      postgres:
        image: postgres:16
        env:
          POSTGRES_PASSWORD: test
        ports:
          - 5432:5432
    steps:
      - uses: actions/checkout@v4
      - uses: actions/download-artifact@v4
        with:
          name: loan-service-jar
          path: target
      - run: ./scripts/integration-test.sh target/loan-service.jar
      - run: echo "Tested version ${{ needs.build.outputs.version }}"
```

*.github/workflows/ci.yml with three jobs. The matrix turns unit-test into two parallel jobs, one per Java version.*

- **timeout-minutes:** caps each job. A hung integration test now fails after 20 minutes instead of six hours.
- **strategy.matrix:** runs the same job once for Java 17 and once for Java 21, side by side.
- **outputs:** exposes the version string so later jobs can read it as `needs.build.outputs.version`.
- **upload-artifact and download-artifact:** move the JAR from the build job's machine to the test job's machine.
- **services:** starts a PostgreSQL 16 container next to the job for integration tests.
- **concurrency:** cancels an older run on the same branch when a new push arrives, so runners are not wasted.

On a sample repo, `gh run view` lists each job with its time. IDs and timings will differ.

```plaintext
✓ main CI · 12093318842
Triggered via push about 14 minutes ago

JOBS
✓ unit-test (17) in 3m52s (ID 33730114051)
✓ unit-test (21) in 3m47s (ID 33730114079)
✓ build in 2m31s (ID 33730398812)
✓ integration-test in 6m08s (ID 33730511906)
```

---

## 5. Sharing Data Between Jobs

Because every job starts clean, you choose deliberately how data moves forward. There are three tools, and each has one job.

![Choosing how to pass data to the next job. The key question in yellow: what does the next job need? If it needs a built file, use an artifact, uploaded then downloaded. If it needs a short value, use a job output such as a version, tag or flag. If the goal is speed only, use a cache for dependencies, which may miss, shown in grey. Artifacts and outputs both lead to the next job, where a fresh runner gets the data, shown as the final outcome.](../images/ci-cd-jobs/1796024913793-277590243.png)

*Artifacts and outputs are guaranteed hand offs. A cache is only a speed boost.*

- **Artifacts:** files such as a JAR, a test report or a coverage file. Reliable, kept for a set number of days.
- **Outputs:** small strings like a version number or an image tag. Set in a step, read by jobs that list this job in `needs`.
- **Cache:** dependencies like the Maven or npm folder. It speeds things up, but a job must still work when the cache is empty.

---

## 6. Jobs in GitLab CI

In GitLab, every top level key that is not a reserved keyword, and does not start with a dot, is a job. The same ideas appear with different names.

```yaml
unit-test:
  stage: test
  image: maven:3.9-eclipse-temurin-21
  script:
    - mvn -B test
  timeout: 10m
  retry:
    max: 2
    when:
      - runner_system_failure
      - stuck_or_timeout_failure

build-jar:
  stage: build
  image: maven:3.9-eclipse-temurin-21
  script:
    - mvn -B -DskipTests package
  artifacts:
    paths:
      - target/loan-service.jar
    expire_in: 5 days

dependency-audit:
  stage: test
  image: maven:3.9-eclipse-temurin-21
  script:
    - mvn -B org.owasp:dependency-check-maven:check
  allow_failure: true
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
```

*Three GitLab jobs. retry only covers runner problems, not real test failures.*

Notice the retry rule. It retries only on runner system failures and timeouts. Retrying real test failures automatically hides flaky tests instead of fixing them. GitLab's default job timeout is one hour at the project level, which is still worth tightening for fast jobs.

---

## 7. Samar's Pipeline, Split Properly

1. **Split by purpose:** one job became unit-test, build and integration-test, each with a clear name.
2. **Add timeouts:** 10, 15 and 20 minutes, so a hang fails fast instead of eating six hours.
3. **Pass the JAR as an artifact:** upload in build, download in integration-test.
4. **Run in parallel where possible:** the matrix runs both Java versions at once.
5. **Rerun only what failed:** when the flaky test fails, `gh run rerun 12093318842 --failed` reruns just that job, about 6 minutes instead of 42.
6. **Fix the flaky test:** with failures now isolated to one job, the team found a missing database cleanup and fixed it.

A full green run now takes about 13 minutes. A rerun takes minutes, not most of an hour, and the six hour hang cannot happen again.

> 💡 **What changed**
> 
> The commands were the same Maven and Docker commands as before. Samar changed the boundaries: each job does one thing, has a time limit and passes its result forward on purpose. Small jobs fail clearly, retry cheaply and run in parallel.

---

## 8. Common Myths and Beginner Mistakes

**✅ Pros**

- Reality: each job runs on a fresh machine, so files must be passed as artifacts.
- Reality: a few focused jobs finish faster and rerun cheaper than one huge job.
- Reality: a cache can miss at any time; the job must still work without it.
- Reality: retrying real failures hides flaky tests; retry only runner problems.

**❌ Cons**

- Myth: jobs in the same pipeline share one disk.
- Myth: one big job is simpler and therefore faster.
- Myth: the cache is a safe way to pass the build output.
- Myth: setting retry to 2 on everything makes a pipeline reliable.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No timeout on jobs | A hung job burns hours of runner time | Set timeout-minutes or timeout per job |
| Expecting files from another job | File not found in the next job | Use artifacts for files, outputs for values |
| Splitting into dozens of tiny jobs | Setup time dominates and queues get long | Group steps that always run together |
| Auto retrying test failures | Flaky tests stay hidden for months | Retry only infrastructure failures |
| Same heavy job on every event | Slow pull requests and wasted minutes | Use if or rules to run jobs only when needed |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a job in CI/CD? | Unit of work on one runner, fresh environment, one pass or fail result |
| How do you pass a build output to another job? | Artifacts for files, outputs for small values, not the cache |
| Jobs vs stages? | Stages are ordered phases; jobs are the units that run inside them, in parallel |
| A job hung for hours. How do you prevent it? | Per job timeouts, plus fixing the root cause of the hang |
| How do you handle a flaky test job? | Isolate it in its own job, rerun failed jobs only, then fix the test |

#### A weak answer and a strong one

> A job is a part of the pipeline that runs some commands.

> A job is the unit the CI system schedules: a set of steps on one runner, in a fresh VM or container, with one result. Because jobs do not share disks, I pass files with artifacts and small values with job outputs, and treat the cache only as a speed boost. I give each job a timeout and keep jobs focused, so failures are clear and cheap to rerun. Splitting one 42 minute job into three cut our pipeline to 13 minutes and made reruns about 6 minutes.

---

## 10. Try This Today

GitHub Actions is free for public repositories, so this costs nothing.

- **Create two jobs:** in a public repo, add a `build` job that runs `echo hello > out.txt` and a `test` job with `needs: build` that runs `cat out.txt`.
- **Watch it fail:** the test job fails with *No such file or directory*, because it runs on a new machine.
- **Fix it:** add `actions/upload-artifact@v4` in build and `actions/download-artifact@v4` in test, then push again.
- **Add limits:** set `timeout-minutes: 5` on both jobs and add a step with `sleep 400` to see the timeout cancel the job.

---

## 11. Key Takeaways

- A job is a set of steps that runs on one runner in a fresh environment and ends with one result.
- Jobs do not share disks; use artifacts for files and outputs for small values.
- Give every job a timeout and keep each job focused on one purpose.
- Matrix jobs and parallel jobs cut total time; rerunning only failed jobs cuts retry time.
- Retry infrastructure failures automatically, but fix flaky tests instead of retrying them.
- Next up is **Steps**, which looks inside a job at the individual commands and actions, how they run in order and how they share state.
