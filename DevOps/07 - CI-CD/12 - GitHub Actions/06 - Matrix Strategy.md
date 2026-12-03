# Matrix Strategy

*CI/CD › GitHub Actions*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-matrix-strategy

Trisha maintained the payments SDK at a fintech company in Pune. The SDK was an npm package, and 40 merchant apps pulled it into their checkout pages. The CI pipeline on GitHub Actions was simple and fast: one job on `ubuntu-latest` with Node 22. Every pull request turned green in about 70 seconds, and nobody thought twice about it.

Then version 3.4.0 went out on a Tuesday. By evening, 11 merchants who ran their servers on Windows reported that refunds were failing. A helper built a file path with a hard coded forward slash, and it broke on Windows. Linux never saw the problem, so CI never saw it either. Support handled 260 angry tickets, two merchants paused their integration, and Trisha spent the night shipping 3.4.1 by hand.

The next morning the team lead asked a fair question: why were tests only running on one operating system and one Node version when customers used three systems and two Node versions? The answer was a few lines of YAML called a **matrix strategy**. This lesson walks through it the way Trisha learned it.

![Map of this topic. A black header node reads Matrix Strategy and points to six parts. What a matrix is, one job with many combinations. Failure controls, fail-fast and max-parallel. Your first matrix, OS and Node versions. Dynamic matrices, fromJSON from a job. include and exclude, which shape the combinations. Interview questions, what they really ask.](../images/ci-cd-matrix-strategy/1796023086463-830937905.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Matrix Strategy Is

> 💡 **In one line**
> 
> A matrix strategy lets one job definition in a GitHub Actions workflow run many times in parallel, once for every combination of the variables you list, such as operating system and language version.

Without a matrix, testing on three systems and two Node versions means writing six almost identical jobs. Six copies drift apart over time: someone adds a step to one and forgets the other five. A matrix keeps a single job definition and tells GitHub to stamp out one copy per combination.

The matrix lives under `jobs.<job_id>.strategy.matrix`. Each key you add is a variable, and each variable holds a list of values. GitHub multiplies the lists together, so 3 operating systems times 2 Node versions gives 6 jobs. Inside the job you read the current values with the `matrix` context, for example `${{ matrix.node }}`.

> Write the job once. Let the matrix decide how many times it runs.

---

## 2. Your First Matrix

This is the workflow Trisha committed as `.github/workflows/ci.yml` the morning after the incident.

```yaml
name: CI

on:
  push:
    branches: [main]
  pull_request:

jobs:
  test:
    runs-on: ${{ matrix.os }}
    strategy:
      matrix:
        os: [ubuntu-latest, windows-latest, macos-latest]
        node: [22, 24]
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-node@v5
        with:
          node-version: ${{ matrix.node }}
          cache: npm
      - run: npm ci
      - run: npm test
```

*One job definition, six real jobs. The runner label and the Node version both come from the matrix.*

- **strategy.matrix:** holds the variables. The names `os` and `node` are your choice; GitHub has no special meaning for them.
- **runs-on: ${{ matrix.os }}:** picks a different hosted runner for each combination.
- **node-version: ${{ matrix.node }}:** passes the Node version into the setup step.
- **cache: npm:** lets setup-node cache the npm download folder, so six jobs do not each fetch every package from scratch.

GitHub names each job after its matrix values. After a push, `gh run view` in the repository folder prints something like this; your run IDs and timings will differ.

```plaintext
✓ main CI · 19734025518
Triggered via push about 6 minutes ago

JOBS
✓ test (ubuntu-latest, 22) in 1m4s (ID 56543210981)
✓ test (ubuntu-latest, 24) in 1m1s (ID 56543210986)
✓ test (windows-latest, 22) in 2m37s (ID 56543210990)
✓ test (windows-latest, 24) in 2m41s (ID 56543210994)
✓ test (macos-latest, 22) in 1m48s (ID 56543210999)
✓ test (macos-latest, 24) in 1m52s (ID 56543211003)

For more information about a job, try: gh run view --job=<job-id>
```

The six jobs ran side by side, so the whole run took about as long as the slowest one, roughly 2 minutes 40 seconds. Run one after another they would have taken more than ten.

---

## 3. How GitHub Expands a Matrix

When a workflow run starts, GitHub turns the matrix into a list of concrete jobs before any runner picks them up. The order of operations matters once you start using `exclude` and `include`.

![Matrix expansion in two rows. Top row from left to right: matrix keys with 3 operating systems and 2 Node versions, then the cross product of 6 combinations highlighted in yellow, then exclude, which removes matching combinations. Bottom row from left to right: include, which extends or adds combinations, then the job queue with one job per combination highlighted in yellow, then runners, which run the jobs in parallel, shown in black.](../images/ci-cd-matrix-strategy/1796023087663-110770345.png)

*GitHub builds the full list of combinations first, then removes, then adds, then queues one job for each.*

- **Cross product:** every value of every key is paired with every value of the others.
- **exclude:** removes any combination that matches all the key and value pairs in an exclude entry.
- **include:** runs after exclude. It adds extra variables to matching combinations, or creates brand new ones.
- **Limit:** a single matrix can produce at most 256 jobs per workflow run. Hitting that number is a sign the matrix needs trimming.

| Key | Where it goes | What it does | Default |
|---|---|---|---|
| matrix | strategy | Lists variables and their values | None |
| include | strategy.matrix | Extends combinations or adds new ones | None |
| exclude | strategy.matrix | Removes matching combinations | None |
| fail-fast | strategy | Cancels the rest of the matrix when one job fails | true |
| max-parallel | strategy | Caps how many matrix jobs run at once | As many as runners allow |
| continue-on-error | job | Lets this job fail without failing the run | false |

---

## 4. Shaping the Matrix With include and exclude

Real projects rarely want every combination. Trisha found that the macOS runners were the slowest to start and that only Node 24 mattered there, because the two merchants on macOS servers had already upgraded. Coverage reports only needed one job, and the team wanted an early warning for the newest Node release line without blocking merges.

```yaml
jobs:
  test:
    runs-on: ${{ matrix.os }}
    continue-on-error: ${{ matrix.experimental == true }}
    strategy:
      fail-fast: false
      max-parallel: 4
      matrix:
        os: [ubuntu-latest, windows-latest, macos-latest]
        node: [22, 24]
        exclude:
          - os: macos-latest
            node: 22
        include:
          - os: ubuntu-latest
            node: 24
            coverage: true
          - os: ubuntu-latest
            node: 26
            experimental: true
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-node@v5
        with:
          node-version: ${{ matrix.node }}
          cache: npm
      - run: npm ci
      - run: npm test
      - if: matrix.coverage
        run: npm run coverage
```

*exclude drops one combination, the first include entry extends an existing one, and the second creates a new job.*

Here is how the count works out. The cross product gives 6 combinations. The exclude removes macOS with Node 22, leaving 5. The first include entry matches the existing Ubuntu and Node 24 job, so it only adds `coverage: true` to it. The second entry, Node 26, matches nothing, so GitHub creates a sixth job for it.

> **Note**
> 
> An include entry never overwrites an original matrix value. If its os and node already match an existing combination, the extra keys are attached to that job. If they do not match any combination, a new job is created.

---

## 5. Failure Controls: fail-fast, max-parallel and continue-on-error

Three settings decide what happens when one job in the matrix goes red, and how many jobs run at once.

![Decision flow when one matrix job fails, for example Windows with Node 24, shown in black at the top. First check: is continue-on-error true for this job? If yes, the other jobs keep running and the run can still pass. If no, the next check is: is fail-fast true for the matrix? If yes, GitHub cancels the rest, so queued and running jobs stop. If no, the other jobs finish and the run is marked failed.](../images/ci-cd-matrix-strategy/1796023088799-608310142.png)

*continue-on-error is checked per job. fail-fast is a single switch for the whole matrix.*

- **fail-fast:** defaults to true. One failure cancels every queued and in progress job in that matrix. Good for saving minutes, bad when you want the full picture of which platforms are broken.
- **max-parallel:** caps concurrent jobs. Useful when tests hit a shared staging database that falls over with more than a few connections.
- **continue-on-error:** set on the job. Combined with a matrix value like `experimental`, it lets a preview runtime fail without turning the pull request red.

Trisha set `fail-fast: false` on purpose. When a Windows job fails, the team now sees whether macOS and Linux passed too, which tells them in seconds whether the bug is platform specific.

---

## 6. Dynamic Matrices With fromJSON

Sometimes the list of values is not known when you write the workflow. A monorepo with a folder per service is the classic case: a new folder should get its own build job without anyone editing YAML. The pattern is two jobs. The first writes a JSON array to a job output, and the second reads it with `fromJSON`.

```yaml
jobs:
  plan:
    runs-on: ubuntu-latest
    outputs:
      services: ${{ steps.list.outputs.services }}
    steps:
      - uses: actions/checkout@v5
      - id: list
        run: |
          services=$(find services -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort | jq -R -s -c 'split("\n") | map(select(length > 0))')
          echo "services=$services" >> "$GITHUB_OUTPUT"

  build:
    needs: plan
    if: needs.plan.outputs.services != '[]'
    runs-on: ubuntu-latest
    strategy:
      matrix:
        service: ${{ fromJSON(needs.plan.outputs.services) }}
    steps:
      - uses: actions/checkout@v5
      - run: make -C "services/${{ matrix.service }}" test
```

*The plan job discovers folders at run time; the build job fans out one job per folder.*

In the logs of the plan job, the value written to `GITHUB_OUTPUT` looks like this for a repository with three service folders:

```plaintext
services=["checkout","ledger","refunds"]
```

The `if` guard matters. If the array is empty, GitHub fails the run because a matrix variable has no values. Skipping the job avoids that error.

---

## 7. Trisha's Pipeline, Replayed Properly

Two weeks later a teammate opened a pull request that read a config file with a path built by string concatenation. Here is what happened, step by step.

1. **Push:** the pull request triggers `ci.yml`, and GitHub expands the matrix into six jobs.
2. **Run in parallel:** Ubuntu jobs finish green in about a minute.
3. **Catch the bug:** `test (windows-latest, 24)` and `test (windows-latest, 22)` fail with `ENOENT` on the config path.
4. **Keep context:** because fail-fast is false, macOS finishes too, confirming the bug is Windows only.
5. **Block the merge:** branch protection requires the named matrix checks, so the merge button stays disabled.
6. **Fix and rerun:** the teammate switches to `path.join`, pushes again, and all six jobs pass in under three minutes.

> 💡 **What changed**
> 
> The code review was the same and the developers were the same. The difference was that CI now tested on the systems customers actually used, so a Windows only bug failed a pull request instead of failing 11 merchants.

No merchant ever saw that bug. The support team counted zero tickets for the next release, and the two paused merchants came back the following month.

---

## 8. Common Myths

**✅ Pros**

- Reality: matrix jobs run in parallel, so wall clock time grows with the slowest job, not the number of jobs.
- Reality: include and exclude let you test only the combinations that matter.
- Reality: with fail-fast false you see every failing combination in one run.
- Reality: a matrix can hold any values, such as database versions, regions or service names.

**❌ Cons**

- Myth: a matrix makes CI six times slower.
- Myth: a matrix must test every possible combination.
- Myth: you only ever see the first failure in a matrix.
- Myth: a matrix is only for operating systems and language versions.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving fail-fast on during a platform investigation | One failure cancels the rest, hiding which platforms pass | Set fail-fast: false for test matrices |
| Requiring a check named just test | Matrix jobs are named test (ubuntu-latest, 22), so the required check never reports | Require the full matrix job names, or add one summary job that needs the matrix |
| Adding every OS and version | Hundreds of jobs burn minutes, and macOS minutes cost far more than Linux | Use exclude and test edge versions only on Linux |
| Expecting job outputs per combination | Matrix jobs share one output name, so you only get one leg's value | Upload artifacts per leg or write results to separate files |
| Feeding an empty array to fromJSON | The run fails because the matrix has no values | Guard the job with an if check on the output |

---

## 10. Interview Questions on This Topic

Matrix questions come up in most CI/CD rounds, often as a follow up to "how would you test a library on many platforms?"

| Question | What a strong answer includes |
|---|---|
| What is a matrix strategy? | One job definition, one run per combination, read values with the matrix context |
| How do include and exclude differ? | exclude removes combinations first; include then extends existing ones or adds new ones |
| What does fail-fast do? | Default true; one failure cancels the remaining matrix jobs |
| How do you build a matrix at run time? | A first job writes JSON to GITHUB_OUTPUT; the second uses fromJSON in strategy.matrix |
| How do you make a matrix a required check? | Require each named job, or add a final job with needs on the matrix and require that one |

#### A weak answer and a strong one

> A matrix runs the job on different operating systems so we can test everything.

> A matrix strategy runs one job definition once per combination of variables, in parallel. I used os and node keys for a payments SDK, excluded macOS with the older Node, and added an experimental Node 26 job with continue-on-error. I set fail-fast to false so a Windows failure did not hide the other results, and branch protection required the matrix checks. That setup caught a Windows path bug in a pull request instead of in production.

The strong answer names the keys, explains a choice about fail-fast, and links the setup to a real outcome. That gives the interviewer plenty to ask about.

---

## 11. Try This Today

This takes about 20 minutes and is free on a public repository.

- **Create:** a public GitHub repository with a small Node project that has one test in `npm test`.
- **Add:** the first workflow from section 2 and push. Open the Actions tab and count the jobs.
- **Break it:** make a test fail only on Windows by checking `process.platform === "win32"`, and watch fail-fast cancel the other jobs.
- **Change it:** set `fail-fast: false`, add an exclude and an include, then predict the job count before you push.
- **Check:** run `gh run view` locally and compare the job names with your prediction.

---

## 12. Key Takeaways

- A matrix strategy runs one job definition once for every combination of its variables, in parallel.
- Read values with the matrix context, such as `${{ matrix.os }}` in runs-on.
- exclude is applied first, then include extends existing combinations or adds new ones.
- fail-fast defaults to true; set it to false when you need to see every failing platform.
- fromJSON on a job output builds a matrix at run time, but guard against an empty list.
- Next up is **Caching**, which shows how to stop every one of those matrix jobs from downloading the same dependencies again and again.
