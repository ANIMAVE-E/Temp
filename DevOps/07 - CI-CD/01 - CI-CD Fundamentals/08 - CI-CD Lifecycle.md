# CI/CD Lifecycle

*CI/CD › CI/CD Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-cicd-lifecycle

Tvisha was the only DevOps engineer at an exam preparation startup in Pune. About 40 developers built a web app that 3 lakh students used to take mock tests. Releases happened every second Friday night. A senior developer built the code on a laptop, zipped it, copied it to four servers one by one and restarted them. Nine people stayed on a video call from 9 PM until about 3 AM, waiting to see if anything broke.

Something usually did. Of the last 10 releases, 4 needed a hotfix within a day. The worst one went out the night before a national mock test, and 18,000 students saw a blank page for 52 minutes while the team tried to work out which commit was actually live. Nobody knew, because nothing recorded it. The CTO asked Tvisha a simple question the next Monday: *what exactly happens to a change between a developer's laptop and a student's screen?* Tvisha could not answer it. So Tvisha drew the whole lifecycle on a whiteboard, and that drawing became the plan.

![Map of this topic. In the centre is CI/CD Lifecycle. Around it are six parts: the stages, from plan to monitor. One change's journey, from commit to production. As a pipeline file, GitHub Actions jobs. Gates and feedback, where a change stops. Measuring it, the DORA metrics. And interview questions, what they really ask.](../images/ci-cd-cicd-lifecycle/1796023872960-387140186.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the CI/CD Lifecycle Is

> 💡 **In one line**
> 
> The CI/CD lifecycle is the repeatable path every code change follows, from planning and commit through automated build, test, release and deployment to monitoring in production, with feedback from each stage flowing back to the people who write the next change.

**CI** stands for continuous integration: every change is merged often and checked automatically. **CD** stands for continuous delivery, or continuous deployment, which takes those checked changes all the way to users. The lifecycle is the whole loop, not just the pipeline tool.

Two words matter most here. *Repeatable* means every change goes through the same steps, in the same order, with no special cases. *Loop* means the lifecycle does not end at deployment. What you learn in production becomes the next ticket.

---

## 2. The Stages One by One

Here is the version most teams use.

| Stage | What happens | Common tools | What it produces |
|---|---|---|---|
| Plan | Work is described and prioritised | Jira, Linear, GitHub Issues | A ticket with a clear goal |
| Code | A developer writes code on a short lived branch | Git, VS Code, IntelliJ | Commits and a pull request |
| Build | Code is compiled or bundled, dependencies installed | npm, Maven, Gradle, Docker | A build output or image |
| Test | Automated checks run on every change | Jest, JUnit, pytest, linters | Pass or fail, with reports |
| Release | The tested output is versioned and stored | Artifact stores, container registries | An immutable artifact |
| Deploy | The artifact goes to staging, then production | GitHub Actions, Argo CD, Jenkins | A running new version |
| Operate and monitor | The running system is watched | Prometheus, Grafana, CloudWatch | Metrics, logs, alerts |

Notice the last column. Each stage hands a concrete thing to the next one. When a team cannot name what a stage produces, that stage is usually manual and fragile. In Tvisha's company, the Release stage produced nothing at all, which is exactly why nobody knew which commit was live.

---

## 3. How One Change Travels

Follow a single change, say a fix to the mock test timer, through the whole loop.

![The journey of one change in three rows. First row: plan and code, with a ticket, branch and commit. Then pull request, with review and a CI run. Then build and test, with lint, unit tests and build, highlighted in yellow. Second row: release artifact, versioned and built once, highlighted in yellow. Then deploy to staging, where smoke tests run. Then deploy to production, after approval. Third row: operate and monitor, watching errors, latency and usage, shown in black. Then feedback, which becomes new tickets and fixes.](../images/ci-cd-cicd-lifecycle/1796023874964-262212153.png)

*The change moves left to right, row by row, and production feedback starts the next loop.*

1. A developer picks up the ticket, creates a branch and commits the fix.
2. Opening a pull request triggers CI. Lint, unit tests and a build run within minutes.
3. A teammate reviews the code while CI runs. Both must pass before merging.
4. Merging to `main` triggers the pipeline again, and this run builds the release artifact.
5. The same artifact is deployed to staging, where smoke tests check the key pages.
6. After approval, that same artifact is deployed to production.
7. Dashboards and alerts watch error rate and latency. Anything odd becomes a new ticket.

The most important rule hides in steps 4 to 6: **build once, deploy many times**. The artifact tested in staging must be byte for byte the one that reaches production. Rebuilding for each environment lets small differences sneak in.

---

## 4. The Lifecycle as a Pipeline File

Here is the pipeline Tvisha wrote for the web app, as a GitHub Actions workflow saved at `.github/workflows/release.yml`. Each job maps to a stage of the lifecycle.

```yaml
name: release

on:
  push:
    branches: [main]
  pull_request:

concurrency:
  group: release-${{ github.ref }}
  cancel-in-progress: false

jobs:
  build-and-test:
    runs-on: ubuntu-24.04
    timeout-minutes: 15
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-node@v5
        with:
          node-version: 22
          cache: npm
      - run: npm ci
      - run: npm run lint
      - run: npm test -- --ci
      - run: npm run build
      - uses: actions/upload-artifact@v4
        with:
          name: web-${{ github.sha }}
          path: dist/

  deploy-staging:
    if: github.ref == 'refs/heads/main'
    needs: build-and-test
    runs-on: ubuntu-24.04
    environment: staging
    steps:
      - uses: actions/checkout@v5
      - uses: actions/download-artifact@v4
        with:
          name: web-${{ github.sha }}
          path: dist/
      - run: ./scripts/deploy.sh staging dist/
      - run: ./scripts/smoke-test.sh https://staging.example.com

  deploy-production:
    needs: deploy-staging
    runs-on: ubuntu-24.04
    environment: production
    steps:
      - uses: actions/checkout@v5
      - uses: actions/download-artifact@v4
        with:
          name: web-${{ github.sha }}
          path: dist/
      - run: ./scripts/deploy.sh production dist/
      - run: ./scripts/smoke-test.sh https://www.example.com

```

*Build and test on every push and pull request, then staging and production deploys on main only.*

- **on:** runs the workflow on pushes to `main` and on every pull request.
- **concurrency:** stops two runs on the same branch from deploying at the same time. `cancel-in-progress: false` lets a running deploy finish instead of being killed halfway.
- **build-and-test:** is the CI part. `npm ci` installs exact versions from the lock file, then lint, tests and build run in order. Any failing step fails the job.
- **upload-artifact:** stores the build output, named after the commit SHA. This is the Release stage, and it answers the question of which commit is live.
- **needs:** chains the jobs. Staging waits for tests, and production waits for staging.
- **environment:** links a job to a GitHub environment. You can add required reviewers to `production` in the repository settings, which turns it into an approval gate.
- **if:** on the staging job keeps pull requests from deploying. Production is skipped too, because it needs staging.

The smoke test is a small script in the repository. It fails the job if any key page does not return HTTP 200.

```bash
#!/usr/bin/env bash
set -euo pipefail

base_url="$1"

for path in / /api/health /courses; do
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 10 "${base_url}${path}")
  if [ "$code" != "200" ]; then
    echo "FAIL ${path} returned ${code}"
    exit 1
  fi
  echo "OK   ${path} returned ${code}"
done

```

*scripts/smoke-test.sh checks three URLs and exits with a non zero code on the first failure.*

In the job log on a healthy staging deploy, the output looks like this:

```plaintext
OK   / returned 200
OK   /api/health returned 200
OK   /courses returned 200
```

From a laptop with the GitHub CLI installed, you can see recent runs of the workflow. Your titles, IDs and times will differ.

```bash
gh run list --workflow release.yml --limit 3
```

```plaintext
STATUS  TITLE                       WORKFLOW  BRANCH     EVENT         ID           ELAPSED  AGE
✓       Fix mock test timer reset   release   main       push          13492018822  11m4s    about 2 hours ago
X       Add UPI retry on checkout   release   upi-retry  pull_request  13491876310  3m51s    about 3 hours ago
✓       Update course card layout   release   main       push          13490552917  10m48s   about 5 hours ago
```

---

## 5. Gates and Feedback Loops

A lifecycle without gates is just a conveyor belt. Gates are the points where a change must prove itself before it moves on. Each gate also sends feedback to someone.

![Decision flow of gates. A change is pushed and the pipeline starts. First gate, highlighted in yellow: do checks pass, meaning lint, tests and build? If no, the pipeline stops and the author is told within minutes, shown in grey. If yes, second gate: is staging healthy, meaning smoke tests and approval? If no, the pipeline stops again. If yes, third gate: is production healthy, judged by error rate and latency? If no, roll back to the last good artifact. If yes, the change is done and users have it, shown in black.](../images/ci-cd-cicd-lifecycle/1796023880848-338128622.png)

*Every gate either lets the change move on or sends it back with a clear reason.*

| Gate | Who gets feedback | How fast |
|---|---|---|
| Lint and unit tests | The developer who pushed | Under 5 minutes |
| Code review | The author and reviewer | Within a few hours |
| Staging smoke tests | The team channel | About 10 minutes after merge |
| Production monitoring | On call engineer, then the team | Within minutes of a spike |

The faster a gate gives feedback, the cheaper the fix. A failing unit test found in 3 minutes costs one developer a coffee break. The same bug found by students costs an incident call, a hotfix and trust. The next topic is all about moving checks earlier for exactly this reason.

---

## 6. Delivery Versus Deployment

The letters CD hide two different ideas. Interviewers love asking about the difference.

|  | Continuous integration | Continuous delivery | Continuous deployment |
|---|---|---|---|
| What is automated | Merge, build and test | Everything up to a production ready release | Everything, including the production deploy |
| Who triggers production | Not covered | A person approves | The pipeline, if all gates pass |
| Release frequency | Not covered | Whenever the business wants | Every passing change to main |
| Needs most | Fast, reliable tests | Good staging and approvals | Strong tests, monitoring and rollback |
| Typical fit | Every team | Regulated apps, banks, mobile apps | Web apps and internal services |

Tvisha's workflow is continuous delivery, because a person approves the production environment. Removing the required reviewers would make it continuous deployment. The YAML would not change at all.

---

## 7. Tvisha's Release, Measured and Fixed

To know if the lifecycle was getting better, Tvisha tracked the four DORA metrics, from the long running DevOps Research and Assessment programme now run by Google Cloud.

| Metric | What it measures | Before | After three months |
|---|---|---|---|
| Deployment frequency | How often production gets a deploy | Every 2 weeks | 3 to 5 times a day |
| Lead time for changes | Commit to running in production | About 9 days | About 40 minutes |
| Change failure rate | Deploys that need a fix or rollback | 4 in 10 | About 1 in 12 |
| Failed deployment recovery time | Time to recover from a bad deploy | 52 minutes or more | About 4 minutes |

A quick way to count changes reaching `main` in a week is plain Git. Run it inside the repository; the number will differ for you.

```bash
git log --first-parent main --since="7 days ago" --oneline | wc -l
```

```plaintext
      23
```

The steps that got there were not fancy:

1. **Draw the lifecycle:** every stage, its owner and what it produces, on one page.
2. **Automate CI first:** lint, unit tests and build on every pull request, with branch protection so red builds cannot merge.
3. **Create a real release:** one artifact per commit, named by SHA, built once.
4. **Automate deploys:** the same script for staging and production, with smoke tests after each.
5. **Add the approval gate:** required reviewers on the production environment.
6. **Close the loop:** a Grafana dashboard for error rate and an alert that pings the team channel.
7. **Practise rollback:** redeploy the previous SHA's artifact, and time it.

> 💡 **What changed**
> 
> The servers, the code and the team were the same. What changed was that every change now took the same visible path, every stage produced something you could point at, and every gate gave fast feedback. Release night disappeared, and nobody has stayed up until 3 AM for a deploy since.

---

## 8. Common Myths

**✅ Pros**

- Reality: the lifecycle is a process; tools like Jenkins or GitHub Actions only automate parts of it.
- Reality: monitoring and feedback are stages too, and skipping them leaves the loop open.
- Reality: small teams gain the most, because they cannot afford six hour release nights.
- Reality: continuous delivery still allows a human approval before production.

**❌ Cons**

- Myth: installing a CI tool means you have CI/CD.
- Myth: the lifecycle ends when the deploy succeeds.
- Myth: CI/CD is only worth it for big companies.
- Myth: CD always means every commit goes straight to users.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Rebuilding for each environment | Production runs code that staging never tested | Build once, promote the same artifact |
| No versioned artifact | Nobody can say which commit is live | Name artifacts and images by commit SHA |
| Slow tests at the start | Developers wait 30 minutes to learn about a typo | Run lint and unit tests first |
| Stopping at deploy | Bad releases are found by users | Add monitoring, alerts and smoke tests |
| Never testing rollback | Recovery takes an hour during an incident | Rehearse rolling back to the last good SHA |

---

## 10. Interview Questions on This Topic

Expect at least one lifecycle question early in any DevOps or SRE interview.

| Question | What a strong answer includes |
|---|---|
| Walk me through the CI/CD lifecycle. | Plan, code, build, test, release, deploy, monitor, with feedback looping back |
| Continuous delivery vs continuous deployment? | Delivery keeps a human approval before production; deployment does not |
| Why build once and deploy many times? | Staging and production run the identical artifact, so tests mean something |
| How do you measure a pipeline's health? | DORA metrics: frequency, lead time, change failure rate, recovery time |
| What happens when production breaks after a deploy? | Alerts fire, roll back to the last good artifact, then fix forward with a test |

#### A weak answer and a strong one

> CI/CD is when Jenkins builds the code and deploys it to the server automatically.

> The lifecycle runs from plan and code through build, test, release, deploy and monitor, and production feedback starts the next loop. Each stage hands over something concrete, like a tested artifact named by commit SHA, and gates stop bad changes early. At my last team we tracked lead time and change failure rate, and moving lint to the front of the pipeline cut feedback from 30 minutes to 4.

The strong answer names every stage, explains why the loop closes and backs it up with a real number.

---

## 11. Try This Today

Build a tiny lifecycle of your own in about 30 minutes. A public GitHub repository gets free Actions minutes on standard runners.

- **Create a repo:** with a small Node or Python project and one unit test.
- **Add a workflow:** at `.github/workflows/release.yml` with a build and test job, using the example above as a starting point.
- **Add environments:** named `staging` and `production` in the repository settings, and add yourself as a required reviewer on production.
- **Fake the deploy:** with `echo "deploying $GITHUB_SHA"` so you can see which commit each job would ship.
- **Break it on purpose:** push a failing test on a branch, open a pull request and watch the later jobs never start.

---

## 12. Key Takeaways

- The CI/CD lifecycle is the repeatable loop from plan and code to build, test, release, deploy and monitor.
- Every stage should produce something concrete, ending with an immutable artifact named by commit SHA.
- Build once and promote the same artifact through staging and production.
- Gates stop bad changes, and the faster a gate gives feedback, the cheaper the fix.
- Continuous delivery keeps a human approval before production; continuous deployment removes it.
- DORA metrics tell you if the lifecycle is actually improving.
- Next up is **Shift Left Testing**, which shows how to move checks earlier in this lifecycle so problems are caught when they are cheapest to fix.
