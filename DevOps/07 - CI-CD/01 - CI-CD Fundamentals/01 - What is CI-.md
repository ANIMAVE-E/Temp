# What is CI?

*CI/CD › CI/CD Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-what-is-ci

Yuvan was a backend developer at a payroll software company in Hyderabad. Fourteen developers worked on one codebase that ran salary processing for about 40 client companies. Everyone worked on their own feature branch for two or three weeks, and in the last week of every month the team had what they called merge week.

In March, nine branches had to come together before the 25th, when clients ran payroll. Merging them took three full days and produced 61 conflicts. Two developers had changed the same tax calculation in different ways, and nobody noticed until a client's PF deductions came out wrong for 1,200 employees. The fix shipped at 11 PM on the 26th, and the support team spent the next morning on the phone apologising.

At the retrospective the tech lead asked a simple question: why do we only find out that our code does not fit together once a month? Yuvan volunteered to answer it, and the answer had a name.

![Map of this topic. A black header node, What is CI?, points to six parts. The idea, merge small and test always. Merge week pain, why old branches hurt. What runs on a push, build, lint and test. Your first pipeline, a GitHub Actions file. Keep main green, small, fast and fix first. Interview questions, what they really ask.](../images/ci-cd-what-is-ci/1796034295453-837277958.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What CI Actually Is

> 💡 **In one line**
> 
> Continuous Integration (CI) is the practice of every developer merging small changes into the shared main branch at least once a day, with an automated build and test run on every change, so problems show up within minutes instead of at the end of the month.

CI has two halves, and both matter. The first half is a **team habit**: integrate often, in small pieces. The second half is **automation**: a CI server that builds and tests every push without anyone asking. A tool without the habit is just a slow build server. The habit without the tool means nobody notices when something breaks.

The idea came from the Extreme Programming movement in the late 1990s, when teams found that integrating code daily was far less painful than integrating it monthly. Today every serious engineering team in India, from two person startups to large IT services companies, runs some form of CI.

> If integrating hurts, do it more often, in smaller pieces, until it stops hurting.

---

## 2. The Problem CI Solves

Every branch drifts away from main the longer it lives. Two weeks of separate work means two weeks of other people's changes you have never tested against. The pain of merging grows much faster than the size of the branch.

|  | Long lived branches | Continuous Integration |
|---|---|---|
| How often code reaches main | Every two to four weeks | At least once a day per developer |
| Size of a typical merge | Thousands of lines across many files | A few dozen lines |
| When conflicts are found | During merge week, all at once | Within hours, one at a time |
| Who finds broken builds | QA, or worse, a customer | The CI server, within minutes |
| State of main | Unknown until someone tests it | Always built and tested |

Teams call the old way **integration hell**. Yuvan's merge week was a textbook case: the code in each branch was fine on its own, but nobody had ever run it together.

---

## 3. What Happens on Every Push

A CI system listens to your Git repository. When someone pushes a commit or opens a pull request, it starts a fresh machine called a **runner** and walks through the same steps every time.

![What runs on every push, in two rows. First row, left to right: the developer pushes a small change, the CI server wakes up on the push or pull request, highlighted in yellow, and a fresh runner checks out the code and installs dependencies. An arrow goes down to the second row: build and lint, which asks does it compile, then run tests, highlighted in yellow, which asks does it still work, then green or red, shown in black, the result posted on the pull request.](../images/ci-cd-what-is-ci/1796034296217-591384583.png)

*The same steps run on a clean machine for every change, so works on my laptop stops being an excuse.*

- **Trigger:** a push or a pull request fires the pipeline through a webhook from GitHub, GitLab or Bitbucket.
- **Fresh runner:** a clean virtual machine or container, so the result does not depend on anyone's laptop.
- **Checkout and install:** the exact commit is checked out and dependencies are installed from the lock file.
- **Build and lint:** the code compiles and style rules pass.
- **Tests:** unit tests, plus some integration tests if they run quickly.
- **Report:** a green tick or red cross appears on the commit and the pull request, and the team is notified.

---

## 4. Your First CI Pipeline

Yuvan's service was a Node.js API on GitHub, so the first pipeline was a GitHub Actions workflow. A workflow is a YAML file in `.github/workflows/`. This one is the whole CI setup the team started with.

```yaml
name: ci

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

concurrency:
  group: ci-${{ github.ref }}
  cancel-in-progress: true

jobs:
  build-and-test:
    runs-on: ubuntu-latest
    timeout-minutes: 15
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-node@v5
        with:
          node-version: 24
          cache: npm
      - run: npm ci
      - run: npm run lint
      - run: npm test
      - run: npm run build
```

*.github/workflows/ci.yml*

- **on:** run on every push to main and every pull request that targets main.
- **concurrency:** if you push again while a run is going, cancel the old run and test only the newest commit.
- **runs-on: ubuntu-latest:** a fresh GitHub hosted Linux runner for every run.
- **timeout-minutes:** kill a stuck run after 15 minutes instead of the default six hours.
- **npm ci:** installs exactly what `package-lock.json` says, which is what you want in CI. `npm install` may update the lock file.
- **cache: npm:** reuses downloaded packages between runs, which saved Yuvan's team about a minute per run.

Developers then work in small branches and open a pull request within a day.

```bash
git switch -c fix/tds-rounding
git add src/tax/tds.js test/tds.test.js
git commit -m "Round TDS to the nearest rupee"
git push -u origin fix/tds-rounding
gh pr create --fill
gh run list --limit 3
```

*`gh` is the GitHub CLI. `gh run list` shows recent workflow runs for the repository.*

A few minutes later, `gh run list` shows something like this; your titles, IDs and times will differ.

```plaintext
STATUS  TITLE                          WORKFLOW  BRANCH            EVENT         ID           ELAPSED  AGE
*       Round TDS to the nearest rupee ci        fix/tds-rounding  pull_request  14820377312  1m02s    about 1 minute ago
X       Add PF slab for April          ci        feat/pf-april     pull_request  14820119045  4m48s    about 22 minutes ago
✓       Merge pull request #412        ci        main              push          14819874420  6m10s    about 1 hour ago
```

The star means still running, the cross means a step failed, and the tick means everything passed. `gh run view 14820119045 --log-failed` prints only the logs of the failing step.

---

## 5. The Same Idea on Other CI Tools

CI is a practice, not a product. Every major tool does the same job with its own file format.

| Tool | Pipeline file | Where it runs | Common in |
|---|---|---|---|
| GitHub Actions | .github/workflows/*.yml | GitHub hosted or self hosted runners | Startups and open source |
| GitLab CI/CD | .gitlab-ci.yml | GitLab runners, shared or your own | Companies hosting GitLab themselves |
| Jenkins | Jenkinsfile | Your own controller and agents | Large enterprises and IT services firms |
| Azure Pipelines | azure-pipelines.yml | Microsoft hosted or self hosted agents | Microsoft and .NET heavy teams |
| AWS CodeBuild | buildspec.yml | Managed build containers on AWS | Teams that keep everything in AWS |

Here is the same CI idea in GitLab, so you can see how little changes.

```yaml
stages:
  - test
  - build

test:
  stage: test
  image: node:24
  script:
    - npm ci
    - npm run lint
    - npm test

build:
  stage: build
  image: node:24
  script:
    - npm ci
    - npm run build
```

*.gitlab-ci.yml: two stages, each job runs inside a node:24 container.*

---

## 6. The Rules That Keep Main Green

Installing a CI tool takes an afternoon. Getting value from it takes a few team rules, and most CI failures in real companies come from skipping these.

![The pull request gate, top to bottom. A pull request is opened with a few hours of work. Required checks run, highlighted in yellow: build, lint and tests. A decision, all green? If yes, merge to main, shown in black, and main stays releasable. If no, fix it first and push again in minutes, which sends the change back to the required checks.](../images/ci-cd-what-is-ci/1796034296864-219667014.png)

*Nothing reaches main until the checks pass. A red build is fixed before anything else.*

1. **Integrate at least daily:** branches live for hours or a day or two, never weeks.
2. **Make checks required:** in GitHub, add a branch ruleset on main that requires the `build-and-test` check to pass before merging.
3. **Keep the build fast:** aim for under ten minutes. A slow build makes people batch changes, which brings merge week back.
4. **Fix a broken main first:** if main goes red, the person who broke it fixes or reverts it before anyone merges anything else.
5. **Write tests with the code:** CI is only as good as the tests it runs. No tests means a green tick that proves nothing.
6. **Use feature flags for unfinished work:** merge incomplete features hidden behind a flag instead of keeping a long branch.

> **Note**
> 
> A green build means only that your tests passed. If the tax calculation has no test, CI will happily approve a wrong tax calculation.

---

## 7. Yuvan's Team, Replayed Properly

Yuvan rolled CI out over two sprints. The tech lead agreed to one hard rule: no pull request stays open longer than two working days.

- Week 1: the workflow above went live, and a ruleset made it required on main.
- Week 2: Yuvan wrote tests for the PF and TDS calculations, the two areas that had hurt clients. Coverage on the tax module went from 12% to 78%.
- Week 3: the build was taking 14 minutes, so the team cached dependencies and split slow integration tests into a second job. It dropped to 6 minutes.
- Week 4: the team merged 37 small pull requests into main. The biggest conflict touched four lines.

In April there was no merge week. Two changes to the same tax slab clashed on a Tuesday afternoon, the CI run went red within six minutes, and the two developers sorted it out over chai. Payroll for all 40 clients ran on the 25th without a single support ticket about deductions.

> 💡 **What changed**
> 
> The developers were the same and the code was just as complex. What changed was finding out within minutes, many times a day, instead of once a month when everything had piled up. Small problems found early stay small.

---

## 8. Common Myths

**✅ Pros**

- Reality: CI is a team practice of merging small changes often; the tool only automates the checks.
- Reality: a two person team gets the same benefit, and GitHub Actions is free for public repositories with a free monthly allowance for private ones.
- Reality: CI checks every change; shipping to production automatically is continuous deployment, a separate step.
- Reality: CI makes teams faster, because less time goes into merges and debugging old changes.

**❌ Cons**

- Myth: installing Jenkins or GitHub Actions means you are doing CI.
- Myth: CI is only worth it for big teams.
- Myth: CI means every commit goes live to customers.
- Myth: running tests on every push slows the team down.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running CI but keeping two week branches | Merge pain stays, CI only checks big late merges | Merge to main at least once a day |
| Ignoring a red main | Everyone builds on broken code and failures pile up | Fix or revert a broken main before anything else |
| Using npm install instead of npm ci | The lock file changes and builds differ run to run | Use npm ci so installs match the lock file |
| A 40 minute pipeline | People stop waiting and merge without results | Cache dependencies, run jobs in parallel, keep it under ten minutes |
| Retrying flaky tests until they pass | Real failures get hidden as noise | Fix or quarantine flaky tests the same week |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is CI? | Merging small changes to main often, with automated build and tests on every change |
| Is CI a tool or a practice? | A practice; tools like GitHub Actions or Jenkins automate it |
| What runs in a typical CI pipeline? | Checkout, install from lock file, build, lint, unit tests, report back on the PR |
| What do you do when main breaks? | Stop merging, fix or revert at once, find why the checks missed it |
| How fast should a CI build be? | Under about ten minutes, using caching and parallel jobs |

#### A weak answer and a strong one

> CI is when we use Jenkins to build our code automatically.

> CI is a practice where every developer merges small changes into main at least daily, and a CI server builds and tests each change on a fresh runner. Tools like GitHub Actions or Jenkins only automate it. In my last team we went from monthly merges with 61 conflicts to small daily pull requests with a required six minute check, and payroll bugs stopped reaching clients.

The strong answer separates the practice from the tool, explains what runs and why, and gives a real before and after.

---

## 11. Try This Today

Set up real CI on a free GitHub account in about 30 minutes.

- **Create a repo:** make a public repository with a tiny Node.js project: one function that adds GST to a price, and one test for it using the built in `node --test` runner.
- **Add the workflow:** copy the `ci.yml` above into `.github/workflows/`, remove the lint and build steps you do not have, and push.
- **Watch it run:** open the Actions tab and watch every step. Then break the test on a branch, open a pull request and see the red cross.
- **Protect main:** in Settings, add a ruleset on main that requires the check to pass, then try to merge the red pull request.

---

## 12. Key Takeaways

- CI means merging small changes into main at least daily, with an automated build and test on every change.
- It is a team practice first; GitHub Actions, GitLab CI/CD, Jenkins and others only automate it.
- Every push gets the same steps on a fresh runner: checkout, install, build, lint, test, report.
- Required checks, fast builds and fixing a red main first are what make CI actually work.
- CI is only as good as its tests, so write tests for the code that hurts most when it breaks.
- Next up is **What is CD?**, which takes the tested build that CI produces and gets it safely out to real users.
