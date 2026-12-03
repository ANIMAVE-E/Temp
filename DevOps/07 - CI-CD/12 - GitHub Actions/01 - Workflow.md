# Workflow

*CI/CD › GitHub Actions*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-workflow

Yuvan was a backend engineer at a logistics startup in Pune that printed shipping labels for about 1,200 small online brands. The team had moved to GitHub a year earlier, and someone had written a single GitHub Actions file to "do CI". By November it was 410 lines long: one job with 31 steps that linted, tested, built a Docker image and then deployed to staging, with a shell `if` buried in step 27 that was supposed to deploy only from `main`.

It ran on every push to every branch, took 24 minutes and burned through the organisation's included Actions minutes by the 18th of the month. When it failed, the Actions tab showed one red cross and a log of 9,000 lines. Then a developer pushed a half finished feature branch, the shell check misread the branch name, and the branch went to staging. QA lost an afternoon of testing on a build that should never have been there.

Yuvan was asked to clean it up. The fix was not a new tool. It was understanding what a **workflow** is, what belongs in one and when to split it into several.

![Map of this topic. A black header node reads Workflow and points to six parts. What a workflow is, one YAML file describing one process. Where it lives, the .github/workflows folder. Anatomy of the file, on, jobs and steps. Watching runs, gh run list and gh run view. Guard rails, permissions, timeouts and concurrency. Interview questions, what they really ask.](../images/ci-cd-workflow/1796033967191-146052459.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Workflow Actually Is

> 💡 **In one line**
> 
> A GitHub Actions workflow is a YAML file in the repository's .github/workflows folder that says which events start it and which jobs, made of steps, should run on which runners.

Every piece of automation in GitHub Actions starts from a workflow file. The file answers three questions. *When* should this run? That is the `on` key. *What* should run? That is `jobs`, and each job is a list of `steps`. *Where* should it run? That is `runs-on`, which picks a runner, the machine that actually executes the job.

Each time a matching event happens, GitHub creates a **workflow run**, a single execution of that file with its own number, logs and result. One workflow file can produce thousands of runs over its life. When people say "the workflow failed", they almost always mean one run failed.

```yaml
name: hello

on: push

jobs:
  greet:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v5
      - run: echo "Hello from ${{ github.repository }} on ${{ github.ref_name }}"
```

*.github/workflows/hello.yml, the smallest useful workflow*

---

## 2. Where Workflows Live and How GitHub Finds Them

GitHub only looks in one place: `.github/workflows/` at the root of the repository. Files must end in `.yml` or `.yaml`. Subfolders inside `.github/workflows` are not scanned, so a file at `.github/workflows/backend/ci.yml` is silently ignored.

Which copy of the file is used depends on the event. For a `push`, GitHub uses the workflow files as they exist in the pushed commit, so a branch can change its own CI. For a `pull_request`, it uses the files from the merge commit GitHub prepares for the pull request. Scheduled runs and the `workflow_dispatch` Run button only appear for a workflow once its file is on the default branch.

![Hierarchy of a workflow from top to bottom. A black node, the repository with its .github/workflows folder. Below it a yellow node, the workflow file ci.yml with its name and on keys. Below it the jobs, lint and test, which run in parallel. Below them the steps, each either uses an action or runs a command. At the bottom a yellow node, the runner, a fresh virtual machine for every job.](../images/ci-cd-workflow/1796033967919-892499578.png)

*A repository holds workflows, a workflow holds jobs, a job holds steps, and every job gets its own runner.*

---

## 3. Anatomy of a Real Workflow File

Here is the CI file Yuvan ended up with for the label service. It looks long, but every key has one clear job, and the reference table below explains them.

```yaml
name: CI
run-name: CI for ${{ github.ref_name }} by ${{ github.actor }}

on:
  pull_request:
    branches: [main]
  push:
    branches: [main]

permissions:
  contents: read

concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: true

env:
  NODE_VERSION: "22"

jobs:
  lint:
    runs-on: ubuntu-latest
    timeout-minutes: 10
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-node@v5
        with:
          node-version: ${{ env.NODE_VERSION }}
          cache: npm
      - run: npm ci
      - run: npm run lint

  test:
    runs-on: ubuntu-latest
    timeout-minutes: 15
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-node@v5
        with:
          node-version: ${{ env.NODE_VERSION }}
          cache: npm
      - run: npm ci
      - name: Unit tests
        run: npm test -- --ci

  build:
    needs: [lint, test]
    runs-on: ubuntu-latest
    timeout-minutes: 15
    steps:
      - uses: actions/checkout@v5
      - name: Build the image
        run: docker build -t shipkart-api:${{ github.sha }} .
```

*.github/workflows/ci.yml, checked with actionlint*

| Key | Where it goes | What it does |
|---|---|---|
| name | Top level | Label shown in the Actions tab and in status checks |
| run-name | Top level | Title of each run, can use the github and inputs contexts |
| on | Top level | Events that start the workflow, with filters such as branches |
| permissions | Top level or job | Scopes for the automatic GITHUB_TOKEN; keep them minimal |
| concurrency | Top level or job | Groups runs so a newer run can cancel or wait for an older one |
| env | Workflow, job or step | Environment variables; the narrower level wins |
| runs-on | Job | Runner label, for example ubuntu-latest or self-hosted |
| needs | Job | Makes this job wait for other jobs to succeed |
| timeout-minutes | Job or step | Kills a stuck job; the default for a job is 360 minutes |
| steps | Job | Ordered list of uses or run entries |

> **Note**
> 
> YAML does not allow tabs for indentation. Run actionlint before you push and most typos are caught on your laptop, not in a failed run.

---

## 4. Jobs, Steps and the Order Things Run

Inside a workflow, jobs start in parallel by default. In the file above, `lint` and `test` start at the same moment on two separate runners. The `build` job has `needs: [lint, test]`, so it waits for both and is skipped if either fails.

Steps inside one job run strictly top to bottom on the same machine, so they share the file system. That is why `npm ci` in one step leaves `node_modules` ready for `npm run lint` in the next. Jobs do not share a file system. If `build` needs a file that `test` produced, you pass it with an artifact or a job output, which later lessons in this module cover.

![Life of a workflow run in two rows. Top row from left to right: an event, a push or pull request. The workflow files are read at that commit. A trigger matches and a run starts, highlighted in yellow. Bottom row from left to right: jobs are queued and needs sets the order, highlighted in yellow. Runners execute the steps in order. A check is reported on the commit or pull request, shown in black.](../images/ci-cd-workflow/1796033968541-795003538.png)

*From a push to a green or red check, every run follows the same path.*

Branch protection can require a check such as `test` to pass before a pull request merges, so the workflow becomes a gate, not just a report.

---

## 5. Watching Runs from the Terminal

The GitHub CLI is faster than the Actions tab when you live in a terminal. These commands are read only.

```bash
gh workflow list
gh run list --workflow ci.yml --limit 3
```

*`gh workflow list` shows every workflow GitHub has registered. `gh run list` shows recent runs of one workflow.*

For Yuvan's repository the output looked like this; your names, IDs and times will differ.

```plaintext
NAME            STATE   ID
CI              active  118204417
Deploy staging  active  118204418
Nightly cleanup active  118204419

STATUS  TITLE                                  WORKFLOW  BRANCH          EVENT         ID           ELAPSED  AGE
✓       CI for main by yuvan-k                 CI        main            push          19830211457  6m52s    about 1 hour ago
X       CI for 412/merge by riya-shipkart      CI        fix-cod-labels  pull_request  19830190334  3m10s    about 1 hour ago
✓       CI for 409/merge by aman-dev           CI        feat-rto-rates  pull_request  19829987120  7m05s    about 3 hours ago
```

The failed run is the interesting one. Instead of scrolling 9,000 lines, ask for only the failing step:

```bash
gh run view 19830190334 --log-failed | tail -4
```

```plaintext
test	Unit tests	2026-11-28T09:14:52.118Z FAIL src/labels/cod.test.ts
test	Unit tests	2026-11-28T09:14:52.119Z   ● COD label › prints amount in rupees
test	Unit tests	2026-11-28T09:14:52.121Z     Expected: "₹1,499.00"  Received: "₹1499.00"
test	Unit tests	2026-11-28T09:14:52.744Z ##[error]Process completed with exit code 1.
```

Each line starts with the job and step name, which is why named jobs pay off. `gh run watch` follows a run live.

---

## 6. One Big File or Several Focused Ones

A repository can hold many workflows, and each one triggers and fails independently. Yuvan split the old file into three: `ci.yml` for checks, `deploy.yml` for staging and `nightly.yml` for cleanup jobs.

```yaml
name: Deploy staging

on:
  push:
    branches: [main]

permissions:
  contents: read

concurrency:
  group: deploy-staging
  cancel-in-progress: false

jobs:
  deploy:
    runs-on: ubuntu-latest
    environment: staging
    timeout-minutes: 20
    steps:
      - uses: actions/checkout@v5
      - name: Deploy to staging
        run: ./scripts/deploy.sh staging "${{ github.sha }}"
```

*.github/workflows/deploy.yml, runs only after code lands on main*

This workflow triggers only on pushes to `main`, so a feature branch push never matches it. `environment: staging` links the job to a GitHub environment that holds staging secrets and protection rules.

|  | One big workflow | Several focused workflows |
|---|---|---|
| Triggers | One on block has to suit every task | Each file has exactly the triggers it needs |
| Failure view | One red cross, hunt through a huge log | The failing workflow and job are named |
| Run time | Everything runs in sequence | Independent jobs and files run in parallel |
| Permissions | Widest permission needed by any task | Each file asks only for what it uses |
| Reviewing changes | Every edit touches the risky deploy logic | CI edits and deploy edits are separate pull requests |

Split by purpose, then share repeated setup through a composite action or a reusable workflow called with `workflow_call`.

---

## 7. Guard Rails Every Workflow Should Have

A workflow runs code with access to your repository and often your cloud. Four small settings make it cheaper and safer.

- **permissions:** set `contents: read` at the top and add more only where a job needs it. Otherwise the token gets the repository default, sometimes write access.
- **timeout-minutes:** a hung test can otherwise hold a runner for the default 360 minutes. Pick a limit a little above the normal run time.
- **concurrency:** with `cancel-in-progress: true`, pushing three quick fixes to a pull request cancels the two older runs. For deploys keep it `false`, so a running deploy is never cut off halfway.
- **Pinned action versions:** use a major tag such as `@v5` at the very least, and a full commit SHA for third party actions in sensitive workflows.

> 💡 **Why concurrency mattered so much**
> 
> Developers pushed small fixes in bursts, and every push ran a full 24 minute run even though only the last one mattered. One concurrency block removed most of that waste.

---

## 8. Yuvan's Clean Up, Step by Step

Here is how the 410 line file became three small workflows in two days, without stopping anyone's work.

1. **Measure first:** `gh run list --limit 200` showed about 160 runs a day, most on feature branches nobody had a pull request for.
2. **Fix the triggers:** CI now runs on `pull_request` to main and `push` to main, not on every branch push.
3. **Split by purpose:** checks in `ci.yml`, staging deploy in `deploy.yml`, cleanup in `nightly.yml`.
4. **Split by job:** lint and test became parallel jobs, and build waits for both with `needs`.
5. **Add guard rails:** read only permissions, timeouts on every job and a concurrency group per branch.
6. **Make it a gate:** branch protection on main now requires the lint and test checks to pass.

CI dropped from 24 minutes to about 7 and monthly Actions minutes fell by roughly 60 percent. Feature branches never reached staging again, because the deploy workflow could not even start from them. A failed test now pointed to one named job and step.

---

## 9. Myths and Beginner Mistakes

**✅ Pros**

- Reality: a repository can have many workflow files, and splitting by purpose is the normal pattern.
- Reality: jobs run in parallel by default; only needs makes them wait.
- Reality: each job gets a fresh runner, so files must be passed on with artifacts or outputs.
- Reality: a workflow is just YAML in the repo, reviewed and versioned like any other code.

**❌ Cons**

- Myth: a repository can only have one CI file.
- Myth: jobs run one after another in the order they are written.
- Myth: a later job can read files the earlier job created.
- Myth: CI configuration is set in GitHub settings, not in code.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Workflow file in a subfolder of .github/workflows | GitHub never registers it and nothing runs | Keep every workflow directly in .github/workflows |
| on: push with no branch filter for deploys | Any branch push can deploy | Trigger deploys on push to main or on a release |
| One job with dozens of steps | Slow runs and unreadable failures | Split into named jobs that run in parallel |
| No timeout-minutes | A hung test holds a runner for up to 6 hours | Set a timeout slightly above the normal run time |
| No permissions block | The token may get write access it never needs | Start with contents: read and add scopes per job |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a GitHub Actions workflow? | YAML in .github/workflows, triggered by events, made of jobs and steps on runners |
| Workflow vs job vs step? | File and process, unit on one runner, single action or command; parallel jobs, sequential steps |
| How do you make one job wait for another? | needs, and the waiting job is skipped if a needed job fails |
| Why split workflows into several files? | Separate triggers, permissions, failures and reviews for CI and deploy |
| How do you stop duplicate runs on a busy PR? | concurrency group on workflow and ref with cancel-in-progress true |

#### A weak answer and a strong one

> A workflow is the YAML file where we write our CI steps, and GitHub runs it when we push code.

> A workflow is a YAML file in .github/workflows. The on key says which events start it, jobs run in parallel on separate runners unless linked with needs, and steps inside a job run in order on one machine. I keep CI and deploy in separate files, give each a minimal permissions block, timeouts and a concurrency group. On my last team that change took CI from 24 minutes to 7 and stopped feature branches from reaching staging.

The strong answer explains the structure, how it behaves at run time and ends with a measured result.

---

## 11. Try This Today

This needs only a free GitHub account. Public repositories get GitHub hosted runner minutes free.

- **Create:** a public repository and add `.github/workflows/hello.yml` from section 1.
- **Push:** a commit and open the Actions tab. Click into the run, then the job, then each step.
- **Add a second job:** with `needs: greet` and watch it wait. Remove `needs` and watch both start together.
- **Break it on purpose:** add a step that runs `exit 1`, then run `gh run view --log-failed` on that run.
- **Lint locally:** install actionlint and run it on your workflow folder before every push.

---

## 12. Key Takeaways

- A workflow is a YAML file in .github/workflows that defines triggers, jobs and steps.
- Each matching event creates a workflow run with its own logs and result.
- Jobs run in parallel on fresh runners; needs creates order; steps in a job share one machine.
- Split workflows by purpose, and share repeated setup with composite actions or reusable workflows.
- Every workflow deserves minimal permissions, timeouts and, where runs pile up, a concurrency group.
- Next up is **Events**, which explains everything you can put under the on key, from push and pull_request to schedules, manual runs and filters.
