# Parallel Jobs

*CI/CD › Pipeline Design*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-parallel-jobs

Saanvi was the only DevOps engineer at an edtech company in Pune with 40 developers and one main web app. Every pull request ran the same GitHub Actions pipeline: lint for 3 minutes, unit tests for 14, integration tests for 12, a Docker build for 6 and a security scan for 3. All of it ran one step after another inside a single job. That is 38 minutes for every push, and the team pushed about 60 times a day.

Developers started batching changes to avoid the wait, which made reviews bigger and bugs harder to find. One senior developer even suggested skipping integration tests on pull requests. Then the head of engineering asked Saanvi a simple question in a standup: "Our laptops have eight cores and GitHub gives us twenty runners. Why does everything wait in one line?" That question is what this topic answers.

![Map of this topic. A black header node reads Parallel Jobs and points to six parts. Why serial is slow, a 38 minute pipeline. Test sharding, split one big suite. Fan out, fan in, needs controls the order. GitLab and Jenkins, parallel keyword and stages. GitHub Actions, jobs run side by side. Limits and cost, runners, minutes and interviews.](../images/ci-cd-parallel-jobs/1796034337573-614134005.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Parallel Jobs Are

> 💡 **In one line**
> 
> Parallel jobs are independent units of pipeline work that run at the same time on separate runners, so total pipeline time becomes the length of the slowest path instead of the sum of every task.

A **job** is a group of steps that runs on one runner, which is usually a fresh virtual machine or container. A **step** runs inside a job, one after another. So if you want two things to happen at once, they must live in two different jobs. Putting everything in one long job is the most common reason pipelines are slow.

The math is simple. Serial time is the sum of all tasks. Parallel time is the length of the *longest chain* of tasks that depend on each other, which engineers call the critical path. Saanvi's 38 minutes was a sum. The work itself never needed to be a sum.

> Parallelism does not make any single task faster. It stops fast tasks from waiting behind slow ones.

---

## 2. Fan Out, Fan In

Most real pipelines follow one shape. Cheap, independent checks fan out and run together. When all of them pass, the pipeline fans in to a job that needs every result, such as building and pushing an image.

![Fan out and fan in diagram. A black node, pull request pushed, one commit and one workflow run, points to three jobs on the same row: lint taking 3 minutes, unit tests in 4 shards taking 5 minutes, and integration tests in 2 shards taking 7 minutes. The two test jobs are yellow. All three point to build image, which needs all three to pass. Build image points to a black node, deploy to staging, about 13 minutes in total.](../images/ci-cd-parallel-jobs/1796034347665-388093412.png)

*Three jobs start together. The build waits for all of them, so the run takes as long as the slowest branch plus the build.*

Two rules decide what can run in parallel. First, the jobs must not depend on each other's output. Lint does not need test results, so they can run together. Second, anything that needs another job's output must wait for it. The image build needs passing tests, so it waits.

---

## 3. Parallel Jobs in GitHub Actions

In GitHub Actions, every job under `jobs:` runs in parallel by default. You only add order with the `needs` keyword. This is Saanvi's new workflow at `.github/workflows/ci.yml`.

```yaml
name: ci
on:
  pull_request:
  push:
    branches: [main]

jobs:
  lint:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 22
          cache: npm
      - run: npm ci
      - run: npm run lint

  unit:
    runs-on: ubuntu-24.04
    strategy:
      matrix:
        shard: [1, 2, 3, 4]
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 22
          cache: npm
      - run: npm ci
      - run: npx jest --shard=${{ matrix.shard }}/4

  integration:
    runs-on: ubuntu-24.04
    strategy:
      matrix:
        shard: [1, 2]
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 22
          cache: npm
      - run: npm ci
      - run: npm run test:integration -- --shard=${{ matrix.shard }}/2

  build:
    needs: [lint, unit, integration]
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - run: docker build -t learnhub-web:${{ github.sha }} .
```

*lint, unit and integration have no needs, so they start together. build lists all three in needs, so it waits.*

- **runs-on:** picks the runner image for each job. Every job gets its own fresh machine.
- **strategy.matrix.shard:** creates one copy of the job per value. Here it makes four unit test jobs and two integration jobs. The next topic covers matrix builds in depth.
- **jest --shard=1/4:** runs only the first quarter of the test files. Jest supports this flag from version 28.
- **needs:** turns a list of jobs into a gate. If any of them fails, the waiting job is skipped by default.

After a run, `gh run view` from the GitHub CLI shows every job with its time. The output below is from a sample run of this workflow; your IDs and timings will differ.

```bash
gh run view 12890455120
```

```plaintext
✓ feature/quiz-timer ci · 12890455120
Triggered via pull_request about 14 minutes ago

JOBS
✓ lint in 2m48s (ID 36001230011)
✓ unit (1) in 4m52s (ID 36001230047)
✓ unit (2) in 5m03s (ID 36001230052)
✓ unit (3) in 4m41s (ID 36001230060)
✓ unit (4) in 4m57s (ID 36001230068)
✓ integration (1) in 6m55s (ID 36001230073)
✓ integration (2) in 7m10s (ID 36001230081)
✓ build in 5m47s (ID 36001231190)

For more information about a job, try: gh run view --job=<job-id>
View this run on GitHub: https://github.com/learnhub/web/actions/runs/12890455120
```

The slowest branch is integration at about 7 minutes, then the build adds about 6. The run finished in roughly 13 minutes instead of 38.

---

## 4. Test Sharding: Splitting One Slow Job

Running lint beside tests helps, but the biggest win usually comes from splitting the test suite itself. This is called **sharding**. Each shard gets a slice of the test files and runs on its own runner.

| Tool | How to shard across runners | Notes |
|---|---|---|
| Jest | `jest --shard=2/4` | Splits test files; built in since Jest 28 |
| Playwright | `npx playwright test --shard=2/4` | Merge reports later with `npx playwright merge-reports` |
| pytest | Plugins such as pytest-split, or your own file list | `pytest -n auto` from pytest-xdist only uses cores on one machine |
| Go | `go test` on a subset of packages per job | Go already runs packages in parallel on one machine |
| Maven Surefire | `-Dtest` with a different pattern per job | `forkCount` parallelises inside one machine |

Shards work best when they take similar time. If shard 3 holds all the slow database tests, it finishes long after the others and the pipeline waits for it. Some teams split by recorded timings instead of file count for this reason.

> **Note**
> 
> Parallel inside a machine and parallel across machines are different things. pytest -n auto or Maven forkCount use the cores of one runner. Separate jobs use separate runners. You can combine both.

---

## 5. Parallel Jobs in GitLab CI and Jenkins

#### GitLab CI

In GitLab, jobs in the same stage run in parallel, and stages run in order. The `parallel` keyword clones one job into several, and GitLab sets `CI_NODE_INDEX` (starting at 1) and `CI_NODE_TOTAL` in each clone.

```yaml
stages:
  - test
  - build

lint:
  stage: test
  image: node:22
  script:
    - npm ci
    - npm run lint

unit:
  stage: test
  image: node:22
  parallel: 4
  script:
    - npm ci
    - npx jest --shard=$CI_NODE_INDEX/$CI_NODE_TOTAL

build:
  stage: build
  image: node:22
  script:
    - npm ci
    - npm run build
```

*.gitlab-ci.yml: lint and the four unit jobs run together in the test stage. build runs only after the whole stage passes.*

GitLab names the clones `unit 1/4`, `unit 2/4` and so on. You can also use `needs` in GitLab to let a job start as soon as its own needs finish, without waiting for the whole stage.

#### Jenkins

In a declarative Jenkinsfile, a `parallel` block inside a stage runs its child stages at the same time, on whatever agents they ask for.

```groovy
pipeline {
  agent none
  options { parallelsAlwaysFailFast() }
  stages {
    stage('Checks') {
      parallel {
        stage('Lint') {
          agent { label 'linux' }
          steps { sh 'npm ci && npm run lint' }
        }
        stage('Unit') {
          agent { label 'linux' }
          steps { sh 'npm ci && npm test' }
        }
      }
    }
    stage('Build') {
      agent { label 'linux' }
      steps { sh 'docker build -t learnhub-web .' }
    }
  }
}
```

*parallelsAlwaysFailFast() aborts the other branches as soon as one fails, which saves agent time.*

---

## 6. How the Runner Actually Schedules Them

![Scheduling flow in three rows of two. First row: workflow triggered, the jobs graph is read. Then jobs with no needs are queued at the same time, highlighted yellow. Second row: the runner pool takes them, up to the concurrency limit. Then a fresh VM per job, which must check out and install again. Third row: a waiting job starts after every need succeeds, highlighted yellow. Then the black run result node, green only if all pass.](../images/ci-cd-parallel-jobs/1796034349142-747550756.png)

*Parallel jobs share nothing by default. Each one starts on a clean machine.*

Three practical facts come out of this flow.

- **Each job repeats setup:** checkout, setup-node and npm ci run in every job. Dependency caching with `cache: npm` keeps that cost to seconds instead of minutes.
- **Jobs do not share files:** to pass a build output to a later job, upload it with `actions/upload-artifact` and download it in the next job.
- **Concurrency is capped:** GitHub hosted runners have a per account limit on concurrent jobs that depends on your plan, and the Free plan limit is lower than paid plans. Extra jobs simply wait in the queue.

> 💡 **What parallelism costs**
> 
> Hosted runner minutes are billed per job. Six jobs of 5 minutes cost 30 minutes even though the developer waited only 5. Saanvi's bill went from 38 minutes per run to about 45, because every job repeats setup. Faster feedback for 40 developers was worth it, but it is a trade, not free speed.

---

## 7. Saanvi's Pipeline, Rebuilt

Saanvi did not split everything on day one. The change went in small, measured steps over one week.

1. **Measure first:** open the last 20 runs and note each step's time. Unit and integration tests were 26 of the 38 minutes.
2. **Split by independence:** move lint, unit tests, integration tests and the security scan into separate jobs with no needs.
3. **Gate the expensive work:** give the build job `needs: [lint, unit, integration]` so no image is built from broken code.
4. **Shard the slow suites:** four Jest shards for unit tests and two for integration tests.
5. **Cut repeated setup:** turn on `cache: npm` so each job installs dependencies in about 40 seconds.
6. **Check balance:** look at shard times for a week and move two slow test files so no shard runs much longer than the rest.

The result was a pull request pipeline of about 13 minutes. Developers stopped batching changes, review size dropped, and nobody mentioned skipping integration tests again.

---

## 8. Common Myths

**✅ Pros**

- Reality: parallel jobs cut waiting time but usually raise total billed minutes.
- Reality: more shards help only until setup time starts to dominate each job.
- Reality: parallel jobs run on separate machines and share nothing unless you pass artifacts.
- Reality: the pipeline is only as fast as its slowest dependent chain.

**❌ Cons**

- Myth: running jobs in parallel always saves money.
- Myth: splitting tests into 20 shards makes them 20 times faster.
- Myth: a file built in one job is available in the next job automatically.
- Myth: adding parallel jobs fixes a slow pipeline no matter how it is structured.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting everything in one job as steps | Steps run one by one, so nothing runs in parallel | Split independent work into separate jobs |
| Forgetting needs on the deploy job | Deploy starts while tests are still running | Gate deploy and build jobs with needs |
| Too many tiny shards | Setup time is bigger than test time | Keep each shard to at least a few minutes of real work |
| Expecting files to carry over | The next job fails with file not found | Use upload-artifact and download-artifact |
| Two parallel jobs writing the same resource | Tests clash on one shared database or bucket | Give each job its own service container or unique names |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you speed up a slow pipeline? | Measure step times, split independent work into jobs, shard slow tests, cache dependencies |
| Jobs vs steps for parallelism? | Steps in a job are sequential; separate jobs run on separate runners at once |
| How do you control order between parallel jobs? | needs in GitHub Actions and GitLab, stages in GitLab, parallel blocks in Jenkins |
| What is test sharding? | Splitting one suite across runners, for example jest --shard, and balancing by time |
| Downsides of parallel jobs? | More billed minutes, repeated setup, concurrency limits, shared resource clashes |

#### A weak answer and a strong one

> I would make all the jobs run in parallel so the pipeline is faster.

> I would first measure where time goes. In one pipeline, tests were 26 of 38 minutes, so I moved lint, tests and scans into separate jobs, sharded Jest four ways and gated the build with needs. Wall time fell to about 13 minutes. Billed minutes went up a little because each job repeats setup, so I added dependency caching to keep that small.

The strong answer starts with measurement, names the exact mechanisms and admits the cost. Interviewers look for that balance.

---

## 11. Try This Today

Use a free public GitHub repository, where standard hosted runner minutes are free.

- **Create:** a small Node project with `npm init -y`, install Jest and add eight tiny test files.
- **Run serial first:** write one job that runs lint and `npx jest` as steps, push and note the time.
- **Go parallel:** split it into a lint job and a unit job with a `shard: [1, 2]` matrix using `--shard`, then add a build job with `needs`.
- **Compare:** run `gh run view` on both runs and compare wall time with the sum of job times.

---

## 12. Key Takeaways

- Steps inside a job run in order; separate jobs can run at the same time on separate runners.
- Pipeline time equals the slowest dependent chain, so split independent work and gate the rest with needs.
- Sharding splits one slow test suite across runners; keep shards balanced by time.
- GitLab uses stages and the parallel keyword; Jenkins uses parallel blocks inside a stage.
- Parallel jobs repeat setup and add billed minutes, so pair them with caching and measure the gain.
- Next up is **Matrix Builds**, which shows how one job definition can fan out across versions, operating systems and settings.
