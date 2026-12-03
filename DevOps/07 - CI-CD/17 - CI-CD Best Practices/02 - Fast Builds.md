# Fast Builds

*CI/CD › CI/CD Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-fast-builds

Arnav joined the platform team of an edtech company in Pune that sells exam preparation courses to about four lakh students. The backend was a Node.js and TypeScript monorepo, and 38 engineers pushed to it every day. On the first morning, Arnav asked a simple question in the team channel: how long does CI take? Nobody knew the exact number. Everybody knew it was "too long".

Arnav pulled the numbers. The pull request workflow on GitHub Actions took 24 to 26 minutes for every push, and it ran about 170 times a day. Developers pushed a fix, opened YouTube, and came back half an hour later having forgotten what they were testing. The monthly Actions bill was close to ₹1.4 lakh, and on results day, when a hotfix had to go out in minutes, the pipeline itself was the slowest part of the fix.

Arnav was given two weeks to make CI fast without hiding a single test. This lesson follows how that went, lever by lever.

![Map of this topic. A black header node says Fast Builds and points to six parts. Why speed matters, the feedback loop. Measure first, gh run timings per job. Do less work, path filters and cancelling old runs. Run work in parallel, jobs and test shards. Cache and order, layers and cheap checks first. Arnav's pipeline, 25 minutes down to 6.](../images/ci-cd-fast-builds/1796025442693-920153035.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Fast Build Really Means

> 💡 **In one line**
> 
> A fast build is a pipeline that gives a developer a trustworthy pass or fail signal while they are still thinking about the change, which for most teams means a pull request check that finishes in about ten minutes or less.

Speed is not a vanity number. Every minute of waiting is a developer sitting idle or switching away and paying to switch back. When CI takes 25 minutes, people batch changes and merge with less care.

A fast build is also an honest build. The goal is never to go green faster by removing tests. It is the same checks with less waiting.

- **Wall clock time:** how long the developer waits from push to final status.
- **Runner minutes:** total compute time across all jobs, which is what you pay for.
- **Queue time:** time a job waits for a free runner before it starts.

Parallel jobs often lower wall clock time while raising runner minutes slightly. That is usually a good trade, because engineer time costs far more than runner time.

---

## 2. Measure First, Then Find Where the Time Goes

Arnav did not change a single line of YAML on day one. The first job was to measure. The GitHub CLI can list recent runs with their start and end times, and `jq` turns those into minutes.

```bash
gh run list --workflow ci.yml --branch main --limit 5 \
  --json databaseId,startedAt,updatedAt \
  --jq '.[] | "\(.databaseId)  \(((.updatedAt | fromdateiso8601) - (.startedAt | fromdateiso8601)) / 60 | floor) min"'
```

*`--json` picks the fields, `--jq` converts the two timestamps to seconds, subtracts them and prints whole minutes.*

```plaintext
19387442105  24 min
19386120944  25 min
19384977231  24 min
19383015876  26 min
19381904512  24 min
```

`gh run view` prints each job with its duration, and the web UI shows each step's time. This output is from Arnav's slow workflow; IDs are examples.

```bash
gh run view 19387442105
```

```plaintext
✓ main ci · 19387442105
Triggered via push about 31 minutes ago

JOBS
✓ build-and-test in 24m41s (ID 55301877410)

For more information about a job, try: gh run view --job=<job-id>
```

| Step | Time | Why it was slow |
|---|---|---|
| Checkout with fetch-depth: 0 | 1m 30s | Downloaded six years of git history nobody used |
| npm install, no cache | 4m 10s | Fetched about 1,900 packages from the registry every run |
| Lint | 1m 25s | ESLint checked every file from scratch |
| Type check | 2m 05s | Full tsc run, which is fine |
| Jest, all tests in one process | 10m 50s | 2,400 tests on one 2 vCPU runner, one after another |
| Docker build, no cache | 4m 40s | Dependencies reinstalled because COPY . . came first |

Tests and the uncached installs were more than 70% of the time, so that is where Arnav started.

![Decision flow for speeding up a build, from top to bottom. A black node says measure step times for the last 20 runs on main. A yellow node asks what is the slowest part. It branches to three white nodes: repeated downloads, so cache packages and layers. One long test step, so split it into parallel shards. untouched code rebuilt, so use filters and affected only builds. All three lead to a black node that says measure again and keep the change only if time drops.](../images/ci-cd-fast-builds/1796025444151-261667143.png)

*Every speed change starts and ends with a measurement.*

---

## 3. Do Less Work

The cheapest minute is the one you never run. Three settings removed whole runs without hiding any checks.

```yaml
on:
  pull_request:
    paths-ignore:
      - "docs/**"
      - "**/*.md"
  push:
    branches: [main]

concurrency:
  group: ci-${{ github.ref }}
  cancel-in-progress: ${{ github.event_name == 'pull_request' }}
```

*Top of the workflow file. Docs only changes skip CI, and a new push to the same pull request cancels the older run that is still going.*

- **paths-ignore:** a pull request that only touches README files or the docs folder does not start the workflow at all. If a required status check depends on this workflow, a skipped run leaves that check pending, so plan for it.
- **concurrency with cancel-in-progress:** three quick pushes leave only the latest run going. The expression keeps runs on `main` safe.
- **Shallow checkout:** `actions/checkout` fetches only the latest commit by default. An old `fetch-depth: 0` line for a removed tool cost 80 seconds per run.

In a monorepo, tools like Turborepo and Nx can test only the packages a change affects. This needs the main branch fetched for the comparison.

```bash
npx turbo run test --filter="...[origin/main]"
```

*`[origin/main]` selects packages changed since main, and the leading `...` adds every package that depends on them.*

---

## 4. Run Work in Parallel

Arnav's old workflow was one job doing six things in a row. GitHub Actions runs separate jobs on separate runners at the same time unless you connect them with `needs`. So the first rewrite split the job into three: quick checks, tests and the image build.

Tests were the biggest block. Jest supports splitting a suite into shards with `--shard`, and a matrix starts one runner per shard.

```yaml
  test:
    needs: checks
    runs-on: ubuntu-24.04
    timeout-minutes: 15
    strategy:
      fail-fast: true
      matrix:
        shard: [1, 2, 3, 4]
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-node@v5
        with:
          node-version: 22
          cache: npm
      - run: npm ci
      - run: npx jest --ci --shard=${{ matrix.shard }}/4
```

*Four runners each take a quarter of the test files. `fail-fast: true` cancels the other shards as soon as one fails.*

Each shard still pays for checkout and `npm ci`, so 10m 50s became about 3m 30s per shard, not a clean quarter. Eight shards would have saved maybe a minute more while doubling setup cost.

> **Note**
> 
> Sharding only works when tests do not depend on each other. If test B passes only because test A created a user first, sharding will expose it. That is a real bug in the tests, so fix it rather than turning sharding off.

![Pipeline after the rewrite, from top to bottom. A black node says push to a pull request, and any older run for it is cancelled. It leads to a yellow checks job, lint and tsc, about 2 minutes. That fans out to two white jobs running at the same time: the test job with 4 shards side by side at about 3.5 minutes, and the image job with cached layers at about 3 minutes. Both lead to a black node that says status green in about 6 minutes in total.](../images/ci-cd-fast-builds/1796025443458-744083059.png)

*Cheap checks gate the expensive jobs, and the expensive jobs run side by side.*

---

## 5. Cache What Does Not Change

Most remaining time was repeated downloads. Caching gets its own topic next, but two quick wins belong here.

#### Dependency cache

`actions/setup-node` with `cache: npm` saves the npm download cache keyed on `package-lock.json`. Combined with `npm ci`, install dropped from 4m 10s to about 45 seconds on a cache hit.

#### Docker layer order and layer cache

The old Dockerfile copied the whole repo before installing packages, so any code change invalidated the install layer.

```dockerfile
FROM node:22-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build

FROM node:22-alpine
WORKDIR /app
ENV NODE_ENV=production
COPY package.json package-lock.json ./
RUN npm ci --omit=dev && npm cache clean --force
COPY --from=build /app/dist ./dist
USER 1000
CMD ["node", "dist/server.js"]
```

*Package files first, source code later. A code change now reuses the cached `npm ci` layer. UID 1000 is the `node` user in the official image.*

On a CI runner the Docker cache starts empty every time, so Arnav also stored layers in the GitHub Actions cache through BuildKit.

```yaml
      - uses: docker/setup-buildx-action@v3
      - uses: docker/build-push-action@v6
        with:
          context: .
          push: false
          cache-from: type=gha
          cache-to: type=gha,mode=max
```

*`type=gha` keeps layers in the Actions cache. `mode=max` also saves layers of the build stage, not only the final image.*

A `.dockerignore` excluding `node_modules` and `.git` also stopped hundreds of MB of build context being sent on every build.

---

## 6. Order, Fail Fast and Right Size

Lint and type check take about two minutes and catch many broken pushes. With `needs: checks`, a good push waits two extra minutes, but a push with a type error never starts five expensive jobs. About one push in four failed here, so the trade paid off.

```yaml
  checks:
    runs-on: ubuntu-24.04
    timeout-minutes: 10
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-node@v5
        with:
          node-version: 22
          cache: npm
      - run: npm ci
      - run: npm run lint -- --cache
      - run: npx tsc --noEmit
```

*`timeout-minutes` stops a hung job early instead of the default limit of 360 minutes.*

- **Timeouts:** set one a little above the normal duration so a stuck job cannot burn hours.
- **Right sized runners:** standard hosted Linux runners for private repositories have 2 vCPUs. Larger GitHub runners or self hosted runners can make a CPU heavy step cheaper overall because it finishes sooner.
- **Queue time:** jobs stuck in "Queued" mean a runner capacity problem, not a YAML problem.

---

## 7. Arnav's Pipeline, Rebuilt

Two weeks later every test still ran. Arnav's steps, in order:

1. **Measured** job and step times for the last 20 runs on main.
2. **Removed waste:** dropped `fetch-depth: 0`, added `paths-ignore` for docs and a concurrency group.
3. **Split the single job** into checks, test and image jobs.
4. **Sharded Jest** across four runners and fixed two tests that depended on each other.
5. **Added caching** for npm and Docker layers, and reordered the Dockerfile.
6. **Added timeouts** to every job and put cheap checks first.
7. **Measured again** and shared before and after numbers.

```plaintext
✓ feat/mock-test-timer ci · 19412203318
Triggered via pull_request about 7 minutes ago

JOBS
✓ checks in 2m08s (ID 55389120147)
✓ image in 2m51s (ID 55389301962)
✓ test (1) in 3m31s (ID 55389301977)
✓ test (2) in 3m24s (ID 55389301981)
✓ test (3) in 3m38s (ID 55389301990)
✓ test (4) in 3m19s (ID 55389302004)
```

Push to green now took about 5 minutes 50 seconds, down from almost 25. Runner minutes per run rose a little, but cancelled and skipped runs cut daily runs by a third, and the monthly bill fell to about ₹95,000.

> 💡 **What actually changed**
> 
> Arnav did not buy faster computers or delete tests. The same checks ran, but repeated downloads were cached, independent work ran side by side, and work the change never needed was skipped. Measuring before and after is what made the team trust the result.

The best proof came on the next results day. A score calculation bug was reported at 10:05 AM, the fix was merged at 10:19, and it was live by 10:31. The pipeline was no longer the slowest part of the story.

---

## 8. Common Myths

**✅ Pros**

- Reality: the usual win comes from removing repeated and unneeded work, not from bigger machines.
- Reality: a fast pipeline runs the same checks; deleting tests just moves the failure to production.
- Reality: build time drifts up slowly, so it needs a number someone watches every month.

**❌ Cons**

- Myth: the only way to speed up CI is to pay for larger runners.
- Myth: you can make CI fast by skipping slow tests on pull requests.
- Myth: once CI is fast it stays fast.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Optimising without measuring | Hours spent on a step that takes 20 seconds | Get job and step times first |
| Sharding tests that share state | Random failures that pass on rerun | Make each test set up its own data |
| No timeout on jobs | A hung job burns hours of runner time | Set timeout-minutes on every job |
| Copying the whole repo before npm ci | Every code change reinstalls all packages | Copy package files first in the Dockerfile |
| Cancelling runs on main | A merge commit never gets a full check | Cancel only pull request runs |

---

## 10. Interview Questions on This Topic

Build speed comes up in senior DevOps and platform interviews, often as "our CI takes 40 minutes, what would you do?"

| Question | What a strong answer includes |
|---|---|
| How would you speed up a slow pipeline? | Measure first, then cache, parallelise and skip unneeded work, then measure again |
| Wall clock time vs runner minutes? | What developers wait for vs what you pay for, and why parallel jobs trade one for the other |
| How do you split a long test suite? | Shards through a matrix, tests must be independent, setup cost per shard |
| What does concurrency cancel-in-progress do? | Cancels an older run in the same group, used for PRs, not for main |
| Why does Dockerfile order matter? | Layer cache: copy lock files and install before copying source |

#### A weak answer and a strong one

> I would use a bigger machine and maybe skip some of the slow tests so it finishes quicker.

> First I would pull job and step times for the last few weeks to see where the time goes. Usually it is uncached installs and one long test step. I would cache dependencies and Docker layers, shard tests across parallel jobs, cancel superseded PR runs and skip docs only changes. In my last team that took the PR check from 25 minutes to about 6 with no tests removed, and we tracked the number every month.

The second answer measures first, names concrete levers, keeps every test and ends with a real result.

---

## 11. Try This Today

Use a public repository of your own on GitHub, where standard hosted runners are free. Note before and after numbers for each step.

- **Measure:** run `gh run list --limit 10` and `gh run view` on your workflow and note job times.
- **Do less:** add a `concurrency` group with `cancel-in-progress` for pull requests, push twice quickly, and watch the first run get cancelled.
- **Cache:** add `cache: npm` (or `pip`) to the setup action, run twice and compare install times.
- **Parallelise:** if your tests take more than a few minutes, split them into two shards with a matrix and compare wall clock time.

---

## 12. Key Takeaways

- A fast build gives a trustworthy signal while the developer still remembers the change, ideally within about ten minutes.
- Measure job and step times before changing anything, and again after every change.
- Do less work with path filters, cancelled superseded runs, shallow checkouts and affected only builds.
- Run independent work in parallel and shard long test suites, but only when tests are independent.
- Cache dependencies and Docker layers, order the Dockerfile for the cache, and put cheap checks first.
- Next up is **Pipeline Caching**, which goes deep into what to cache, how cache keys work and how to avoid stale or poisoned caches.
