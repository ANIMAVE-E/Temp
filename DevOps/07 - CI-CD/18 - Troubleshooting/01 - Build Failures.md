# Build Failures

*CI/CD › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-build-failures

Veer was a backend engineer at a logistics startup in Gurugram that built a shipment tracking API in TypeScript. On a Thursday at 11 AM the build on `main` turned red. Fourteen developers could not merge anything, and a release promised to a large e-commerce client by 5 PM was waiting behind it.

What followed was three hours of guessing. Someone re-ran the job six times. Someone cleared the GitHub Actions cache. Someone switched the runner label, and someone else spent forty minutes checking whether the npm registry was down. The last lines of the log said only `Process completed with exit code 1`, so that is what everyone kept staring at. The real cause sat on line 9 of the install step: a teammate had added a library to `package.json` by hand and never updated `package-lock.json`. The fix took four minutes. The guessing cost about 42 engineer hours and a missed client deadline.

![Map of this topic. At the top is Build Failures. Below it are six parts: the idea, a step exits non zero. Five usual suspects: dependencies, code, environment, memory and infrastructure. Reading the log, the first error and not the last. Reproduce like CI, with the same commit and same versions. Fixes and guardrails, such as lockfiles, .nvmrc and pipefail. And interview questions, what they really ask.](../images/ci-cd-build-failures/1796025777290-449075174.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Build Failure Is

> 💡 **In one line**
> 
> A build failure is any step in the build stage, such as installing dependencies, compiling or packaging, that exits with a non zero code, which stops the pipeline before tests or deployment can run.

CI tools do not understand your code. They run commands and look at one number: the exit code. Zero means success; anything else fails the step and, by default, every step after it is skipped. That is why the log's last line is almost always a generic *exit code 1*. The useful information is higher up, in whatever the failing command printed before it gave up.

Build failures are the cheapest failures you will ever get. Nothing reached users. The job of troubleshooting is to keep them cheap by finding the cause in minutes, not hours.

---

## 2. The Five Usual Suspects

Almost every build failure falls into one of five groups. Naming the group early tells you where to look next.

| Group | Typical log line | First thing to check |
|---|---|---|
| Dependencies | npm ci can only install packages when your package.json and package-lock.json are in sync | Was a manifest changed without its lockfile? |
| Code | error TS2322: Type 'string \| undefined' is not assignable to type 'string' | Which commit touched that file? |
| Environment | The engine "node" is incompatible with this module | Tool versions in CI versus .nvmrc or local |
| Resources | JavaScript heap out of memory, or exit code 137 | Memory and disk on the runner |
| Infrastructure | 401 Unauthorized, 429 Too Many Requests, ETIMEDOUT | Registry credentials, rate limits, service status |

Other ecosystems have their own versions of the same groups: Maven prints `Could not resolve dependencies`, Go prints `missing go.sum entry`, and pip prints `ResolutionImpossible`. The method below works for all of them.

---

## 3. Read the Log from the First Error

![Triage flow from top to bottom. The build goes red and main is blocked, shown in black. Open the failed step with gh run view --log-failed. Find the first error, not the last line, highlighted in yellow. Then ask: does it point to infrastructure, such as 401, 429, a timeout or a lost runner? If yes, rerun once and check the registry and runner. If no, reproduce locally with the same commit and versions, highlighted in yellow.](../images/ci-cd-build-failures/1796025778169-677679637.png)

*Most wasted hours come from skipping the second and third boxes.*

The GitHub CLI pulls only the failed step's log, which is much faster than scrolling the web page.

```bash
gh run list --branch main --limit 2
gh run view 12045718233 --log-failed | grep -n -m 5 -i 'error'
```

*grep -m 5 stops after the first five matches, which is where the real cause usually is.*

In a terminal, on Veer's repository, the output looked like this; your run IDs will differ.

```plaintext
STATUS  TITLE                    WORKFLOW  BRANCH  EVENT  ID           ELAPSED  AGE
X       Add address validation   build     main    push   12045718233  41s      about 3 hours ago
✓       Fix ETA rounding         build     main    push   12045502117  3m12s    about 4 hours ago

9:build	Install dependencies	2026-11-26T05:31:07.4418210Z npm error code EUSAGE
11:build	Install dependencies	2026-11-26T05:31:07.4420113Z npm error `npm ci` can only install packages when your package.json and package-lock.json or npm-shrinkwrap.json are in sync. Please update your lock file with `npm install` before continuing.
13:build	Install dependencies	2026-11-26T05:31:07.4421506Z npm error Missing: zod@3.25.76 from lock file
```

Three facts jump out. The failure is in *Install dependencies*, not in compile. The previous commit was green, so this commit introduced it. And the message says exactly what is missing. None of this needed a rerun.

> **Note**
> 
> Rerun a job only when the first error points to infrastructure, such as a registry 429, a network timeout or a runner that lost contact. Rerunning a deterministic failure just gives you the same red build a few minutes later. When a rerun makes sense, `gh run rerun 12045718233 --failed` repeats only the failed jobs.

---

## 4. Reproduce Locally the Way CI Does

"It works on my machine" usually means your machine is not running what CI ran. A fair reproduction matches four things.

![Reproducing a CI failure in two rows. First row: use the same commit with git switch --detach and the SHA. Use the same tool versions from .nvmrc or the CI image. Do a clean install with npm ci and no old node_modules, highlighted in yellow. Second row: run the same command, npm run build, and get the same error locally, shown in black, so now you can fix it.](../images/ci-cd-build-failures/1796025778879-802462348.png)

*Match the commit, the versions, the install and the command, in that order.*

```bash
#!/usr/bin/env bash
set -euo pipefail

sha="$1"
git fetch origin
git switch --detach "$sha"
echo "expected node: $(cat .nvmrc), local node: $(node --version)"
rm -rf node_modules
npm ci
npm run build
```

*repro.sh, run as ./repro.sh 4c9e2a7*

```plaintext
expected node: 22, local node: v22.21.0
npm error code EUSAGE
npm error
npm error `npm ci` can only install packages when your package.json and package-lock.json or npm-shrinkwrap.json are in sync. Please update your lock file with `npm install` before continuing.
npm error
npm error Missing: zod@3.25.76 from lock file
```

Veer's laptop had passed earlier only because it ran `npm install`, which quietly updates the lockfile, while CI runs `npm ci`, which refuses to. That single difference explains a large share of "passes locally, fails in CI" reports.

If your local tools differ from the runner, run the build inside the same base image CI uses:

```bash
docker run --rm -v "$PWD":/app -w /app node:22-bookworm bash -c "npm ci && npm run build"
```

---

## 5. Fixing the Common Ones

#### Lockfile out of sync

```bash
npm install
git add package.json package-lock.json
git commit -m "Add zod to the lockfile"
git push
```

Run the install once locally so the lockfile records the new package, then commit both files together. Never fix this by switching CI to `npm install`; that hides the drift and makes builds less repeatable.

#### Compile errors

```bash
npx tsc --noEmit
```

```plaintext
src/routes/orders.ts(42,7): error TS2322: Type 'string | undefined' is not assignable to type 'string'.

Found 1 error in src/routes/orders.ts:42
```

The file, line and column are right there. Run the same type check locally and in a pre push hook so this never reaches CI.

#### Version mismatch

Commit a `.nvmrc` containing `22` and point CI at it, so the laptop and the runner read the same file. Java teams do the same with the Maven toolchain or a pinned JDK image, and Python teams with a `.python-version` file.

#### Out of memory

A build that dies with `FATAL ERROR: Reached heap limit Allocation failed - JavaScript heap out of memory`, or a container that exits with code 137, ran out of memory. Raise the Node heap with `NODE_OPTIONS=--max-old-space-size=4096` if the runner has the RAM, split the build, or use a larger runner. Check disk too: `df -h` in a debug step shows if Docker layers filled it.

---

## 6. A Build Workflow That Fails Clearly

Good pipelines make failures easy to read. This GitHub Actions workflow gives every stage its own named step, pins the toolchain and saves the build log when something breaks.

```yaml
name: build

on:
  push:
    branches: [main]
  pull_request:

jobs:
  build:
    runs-on: ubuntu-24.04
    timeout-minutes: 15
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-node@v5
        with:
          node-version-file: .nvmrc
          cache: npm
      - name: Show tool versions
        run: node --version && npm --version
      - name: Install dependencies
        run: npm ci
      - name: Type check
        run: npx tsc --noEmit
      - name: Build
        shell: bash
        run: npm run build 2>&1 | tee build.log
      - name: Upload build log
        if: failure()
        uses: actions/upload-artifact@v4
        with:
          name: build-log
          path: build.log
```

*.github/workflows/build.yml*

- **node-version-file: .nvmrc:** CI and laptops read the same version, which removes a whole class of mismatches.
- **Separate named steps:** the red step's name tells you the group at a glance: install, type check or build.
- **shell: bash:** an explicit bash shell runs with `-eo pipefail`. Without it, the default shell has no pipefail, so `npm run build | tee` would report the exit code of `tee` and a failed build could show green.
- **timeout-minutes: 15:** a hung build fails in 15 minutes instead of the 6 hour job limit on GitHub hosted runners.
- **Upload build log:** keeps the full output as an artifact for anyone investigating later.

---

## 7. Veer's Build, Replayed Properly

Two weeks later main went red again, this time with a type error. Veer had written a short runbook, and the team followed it.

1. **Look before acting:** `gh run view --log-failed` showed the failure in the *Type check* step.
2. **Find the first error:** `TS2322` in `src/routes/orders.ts` at line 42.
3. **Classify:** a code error, not infrastructure, so nobody pressed rerun.
4. **Find the commit:** `git log -1 --format='%h %an' -- src/routes/orders.ts` pointed to that morning's change.
5. **Reproduce:** `./repro.sh` with the failing SHA showed the same error in under two minutes.
6. **Fix and confirm:** a one line null check, pushed, and the build went green 11 minutes after it first failed.

> 💡 **What changed**
> 
> The tools were the same: the same CI, the same log and the same codebase. What changed was the order. Read the first error, classify it, reproduce it exactly, and only then fix. Rerunning and cache clearing stopped being the first move.

The team also added the type check to a pre push hook and required pull requests to pass CI before merging, so fewer broken commits reached main at all.

---

## 8. Common Myths

**✅ Pros**

- Reality: the cause is usually printed early in the failed step; the end of the log is just the exit code.
- Reality: most build failures are deterministic, so a rerun returns the same error.
- Reality: npm ci failing on lockfile drift is protecting you from unrepeatable builds.
- Reality: if it passes locally but fails in CI, your machine is running something different.

**❌ Cons**

- Myth: the last line of the log tells you what went wrong.
- Myth: rerunning the job is a good first step for any red build.
- Myth: switching CI to npm install is a reasonable fix for lockfile errors.
- Myth: if it builds on my laptop, CI must be broken.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Reading only the last lines | You see exit code 1 and nothing useful | Search the failed step for the first error |
| Rerunning again and again | Same failure, more minutes lost | Rerun only for infrastructure errors |
| Editing package.json by hand | Lockfile drifts and npm ci fails | Use npm install and commit both files |
| Different tool versions | Passes locally, fails in CI | Pin with .nvmrc or a CI image |
| Piping build output without pipefail | A failed build shows as green | Set shell: bash or set -o pipefail |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| The build is red. What do you do first? | Open the failed step, find the first error, classify it before acting |
| It passes locally but fails in CI. Why? | Different versions, npm install versus npm ci, cached modules, environment variables |
| When is rerunning a job the right call? | Only for infrastructure causes like 429, timeouts or lost runners |
| What does exit code 137 mean? | The process was killed with SIGKILL, often by the out of memory killer |
| How do you prevent repeat failures? | Lockfiles, pinned versions, pre push checks, required status checks |

#### A weak answer and a strong one

> I would rerun the pipeline, and if it still fails I would clear the cache and try again.

> I open the failed step with gh run view --log-failed and look for the first error, not the last line. I classify it as dependencies, code, environment, resources or infrastructure. Only infrastructure gets a rerun. Otherwise I check out the same SHA, match the versions from .nvmrc, run npm ci and the same command, and fix what I can now see. Last month that took a lockfile error from three hours of guessing to about ten minutes.

The strong answer shows a method, explains when a rerun is justified and ends with a measurable result.

---

## 11. Try This Today

Use a free public GitHub repository and about 20 minutes.

- **Set up:** create a small Node project with `npm init -y`, add a build script, commit the lockfile and add the workflow from section 6.
- **Break it on purpose:** add a dependency to `package.json` by hand without running `npm install`, and push.
- **Triage:** run `gh run view --log-failed` on the failed run and find the first error line.
- **Reproduce:** run `npm ci` locally after deleting `node_modules` and confirm the same message.
- **Fix:** run `npm install`, commit both files and watch the build go green.
- **Bonus:** remove `shell: bash`, make the build script fail, and see whether the piped step still shows green.

---

## 12. Key Takeaways

- A build failure is a step that exits non zero; the cause is printed earlier in that step's output.
- Classify the first error as dependencies, code, environment, resources or infrastructure before acting.
- Rerun only for infrastructure errors; deterministic failures need a fix, not another try.
- Reproduce with the same commit, versions, clean install and command that CI used.
- Pin versions, commit lockfiles, use npm ci and keep pipefail on so failures are clear and honest.
- Next up is **Test Failures**, which looks at red test stages, flaky tests and how to tell a real bug from a fragile test.
