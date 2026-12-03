# Cache Issues

*CI/CD › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-cache-issues

Tara looked after CI for a 30 developer edtech company in Bengaluru. Every pull request ran a GitHub Actions pipeline that took 24 minutes, and about 9 of those minutes went to downloading the same 1.1 GB of npm packages and rebuilding the same Docker layers. The monthly Actions bill had crossed ₹85,000, and developers had started batching changes into giant pull requests just to avoid waiting.

Tara found the cache step and saw the problem at once. The key ended in `${{ github.sha }}`, so every commit looked for a cache that could not exist. Hit rate: zero. So Tara changed the key to a fixed string and cached `node_modules` directly. Builds dropped to 9 minutes, and everyone was happy for two weeks.

Then a developer removed an old PDF library from `package.json`. Every CI run stayed green, because the cached `node_modules` still had it. Then a new hire tidied up the workflow and renamed the cache key. The next build installed fresh, and 63 tests failed on a Friday evening. The cache had been lying for two weeks. This lesson is about making caches fast and honest at the same time.

![Map of this topic. A black header node, Cache Issues, points to a dashed box of six parts. Keys and restore-keys: how a cache is found. Docker layer cache: order of instructions. Miss, stale, poisoned: three ways it goes wrong. Fixing it properly: right paths and right keys. Reading cache logs: gh cache list and delete. Interview questions: what they really ask.](../images/ci-cd-cache-issues/1796023552893-655850639.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a CI Cache Is

> 💡 **In one line**
> 
> A CI cache is a saved copy of files that are slow to produce but rarely change, like downloaded packages or Docker layers, restored by key at the start of a job so the pipeline can skip work it has already done.

Hosted runners start empty every time. Without a cache, each job downloads every dependency and rebuilds every layer from scratch. A cache trades that repeated work for a quick download from cache storage.

A cache is not the same as an **artifact**. An artifact is an output you want to keep or pass to another job, like a test report or a built binary. A cache is an optimisation. The golden rule: *a build must produce the same result with or without the cache*. If it does not, the cache is part of your build logic, and that is the bug.

---

## 2. How GitHub Actions Finds a Cache

The `actions/cache` action works with a **key** and optional **restore-keys**. A few rules explain most surprises.

- **Exact match first:** if an entry with exactly the key exists, it is restored, and at the end of the job nothing is saved.
- **Caches are immutable:** an existing key is never overwritten. If the key never changes, the cache never updates. Tara's fixed key froze `node_modules` on the day it was first saved.
- **Prefix fallback:** if there is no exact hit, each restore key is tried as a prefix, and the newest match is restored. A new entry is then saved under the full key after a successful job.
- **Branch scope:** a run can restore caches from its own branch and from the default branch, and a pull request also from its base branch. A feature branch cannot read another feature branch's cache.
- **Eviction:** entries not accessed for 7 days are removed, and each repository has a 10 GB cache limit by default, with the oldest entries evicted first.

![Cache lookup flow from top to bottom. The cache step runs with a key built from the lockfile hash. A yellow decision asks whether the exact key is found. If yes, restore it and do not save at the end. If no, a second yellow decision asks whether a restore-keys prefix matches. If yes, restore the newest match and save the new key after the job. If no, a grey cold start node: full download, then save.](../images/ci-cd-cache-issues/1796023553552-937071950.png)

*Only an exact miss leads to a new save, which is why the key must change when the inputs change.*

---

## 3. Three Ways a Cache Goes Wrong

| Problem | Symptom | Usual cause | Fix |
|---|---|---|---|
| Cache miss | Every run slow, log says cache not found | Key includes something unique per run, like the commit SHA or a timestamp | Build the key from the files that define the content, such as the lockfile hash |
| Stale cache | Green in CI, broken on a fresh machine | Key does not change when inputs change, or build outputs restored via restore-keys | Hash the real inputs into the key; cache downloads, not outputs |
| Poisoned cache | Same strange failure on every run, even after a fix | A broken or wrong file was saved and keeps being restored | Delete the entry or bump the key prefix, for example v1 to v2 |
| Cache too big | Restore takes longer than the work it saves | Caching whole folders like node_modules for many branches | Cache smaller download folders and check sizes |

Tara's company hit the first two in a row. The SHA key caused a permanent miss. The fixed key then caused a stale cache that hid a missing dependency for two weeks.

---

## 4. Reading Cache Logs and Managing Entries

Every cache step tells you what happened. Open the step in the job log. A miss, a hit, and a save look like this in `actions/cache` output; your keys will differ.

```plaintext
Cache not found for input keys: Linux-npm-3a7e0c9b41d2f8e6, Linux-npm-

Cache restored from key: v2-Linux-npm-8f3a1c27d94b06e5

Cache hit occurred on the primary key v2-Linux-npm-8f3a1c27d94b06e5, not saving cache.

Cache saved with key: v2-Linux-npm-c41b7e8a2290fd13
```

If you see *not found* on every run, the key is changing every run. If you see *restored* but never *saved*, the key never changes. To look at the stored entries, use the GitHub CLI from your laptop.

```bash
gh cache list --sort size_in_bytes
gh cache list --key linux-node-modules
gh cache delete linux-node-modules
```

*List entries by size, filter by key prefix, then delete a bad entry by its key. Deleting needs a token with the repo scope.*

```plaintext
Showing 3 of 3 caches in learnly/learn-web

ID          KEY                              SIZE        CREATED            ACCESSED
4821937710  linux-node-modules               1.04 GiB    about 16 days ago  about 1 hour ago
4822501882  buildkit-blob-1-sha256:9c1f...   412.30 MiB  about 2 days ago   about 1 hour ago
4822610045  Linux-npm-3a7e0c9b41d2f8e6       388.51 MiB  about 3 hours ago  about 3 hours ago
```

*Output shape from gh 2.x; a 16 day old key still in use is a stale cache warning sign.*

> **Note**
> 
> When a cache looks poisoned, you do not have to hunt down every entry. Change the key prefix from `v1-` to `v2-` in the workflow. Every run starts fresh, and the old entries age out after 7 days.

---

## 5. Fixing Dependency Caches the Right Way

This was Tara's original stale cache. It looks harmless.

```yaml
- uses: actions/cache@v4
  with:
    path: node_modules
    key: linux-node-modules
```

*Two problems: it caches an installed output folder, and the key never changes.*

The fix has two parts. Cache the npm download cache in `~/.npm` instead of `node_modules`, and build the key from the lockfile hash. `npm ci` deletes `node_modules` anyway and installs from the lockfile, using `~/.npm` only to avoid downloads. So even a partly old cache restored through restore-keys cannot change what gets installed.

```yaml
name: ci

on:
  pull_request:
  push:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-node@v4
        with:
          node-version-file: .nvmrc
      - uses: actions/cache@v4
        with:
          path: ~/.npm
          key: v2-${{ runner.os }}-npm-${{ hashFiles('**/package-lock.json') }}
          restore-keys: |
            v2-${{ runner.os }}-npm-
      - run: npm ci
      - run: npm test

  image:
    needs: test
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
      - uses: docker/setup-buildx-action@v3
      - uses: docker/build-push-action@v6
        with:
          context: .
          push: false
          tags: learn-web:${{ github.sha }}
          cache-from: type=gha
          cache-to: type=gha,mode=max
```

*.github/workflows/ci.yml*

- **`v2-` prefix:** a manual switch to throw away every old entry at once.
- **`hashFiles('**/package-lock.json')`:** the key changes exactly when dependencies change, and not otherwise.
- **`restore-keys`:** on a lockfile change, start from the newest older cache, so only new packages are downloaded.
- **`cache-from` and `cache-to: type=gha`:** store Docker BuildKit layers in the same GitHub cache. `mode=max` also keeps intermediate layers.

For simple cases, `actions/setup-node` with `cache: npm` does the same job with one line. The same rule applies everywhere: Maven caches `~/.m2/repository` keyed on `pom.xml`, pip caches `~/.cache/pip` keyed on the requirements file.

---

## 6. Docker Layer Cache Issues

Docker caches each instruction as a layer. When one layer changes, every layer after it is rebuilt. So the order of the Dockerfile decides how much of the cache survives a code change.

```dockerfile
FROM node:24-slim
WORKDIR /app
COPY . .
RUN npm ci --omit=dev
USER 1000:1000
CMD ["node", "server.js"]
```

*Slow: any code change invalidates COPY . . and forces a full npm ci on every build.*

```dockerfile
FROM node:24-slim
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev
COPY . .
USER 1000:1000
CMD ["node", "server.js"]
```

*Fast: dependencies install in their own layer, rebuilt only when the lockfile changes. UID 1000 is the node user in official Node images.*

![Docker layer order from top to bottom. FROM node:24-slim, the base layer, cached. COPY the lockfiles, cached if unchanged. A yellow node, RUN npm ci, cached if the lockfile is the same. COPY dot dot, rebuilt on every code change. A black node at the end: image ready in 40 seconds, not 6 minutes.](../images/ci-cd-cache-issues/1796023554321-212157665.png)

*Put what changes least at the top and what changes most at the bottom.*

BuildKit marks reused layers as `CACHED`. After a code only change, the build log on the runner looks like this.

```plaintext
#7 [3/5] COPY package.json package-lock.json ./
#7 CACHED

#8 [4/5] RUN npm ci --omit=dev
#8 CACHED

#9 [5/5] COPY . .
#9 DONE 0.4s
```

The opposite problem is a layer that is cached when it should not be. A classic is `RUN apt-get update` on its own line: the package index is cached for months, and a later `apt-get install` fails with 404 errors. Keep `apt-get update` and `apt-get install` in the same `RUN`. To prove a cache problem, build once with `docker build --no-cache .` and compare.

---

## 7. Tara's Pipeline, Fixed Properly

1. **Prove it:** ran a cold build of a two week old commit and saw the same 63 failures, so the code had been broken all along and the cache had hidden it.
2. **Fix the code:** the missing PDF library was added back, and the code was moved off it the next sprint.
3. **Change what is cached:** `~/.npm` instead of `node_modules`, keyed on the lockfile hash, with a `v2-` prefix.
4. **Reorder Dockerfiles:** lockfiles first, `npm ci`, then source, with BuildKit cache in `type=gha`.
5. **Clean up:** deleted the old `linux-node-modules` entry with `gh cache delete`.
6. **Add a weekly check:** a scheduled run with a fresh key, so a stale cache can never hide a break for long.

> 💡 **The test that matters**
> 
> A good cache only changes how long a build takes, never whether it passes. Tara's weekly cold build is the proof: if it fails while cached builds pass, the cache is part of the build logic and must be fixed.

Pipelines settled at about 8 minutes with an 86% cache hit rate, the Actions bill fell by more than half, and the weekly cold build has stayed green. When a cache problem does appear now, the logs say so in plain words.

---

## 8. Common Myths

**✅ Pros**

- Reality: a cache must never change the result of a build, only its speed.
- Reality: download caches like ~/.npm are safer than caching node_modules or build outputs.
- Reality: a fixed key freezes the cache; keys must change with their inputs.
- Reality: bumping a key prefix or gh cache delete clears a bad cache in seconds.

**❌ Cons**

- Myth: if CI is green with the cache, the code is fine.
- Myth: caching node_modules is the fastest and best option.
- Myth: once saved, a cache keeps itself up to date.
- Myth: you have to wait for GitHub to expire a bad cache.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting github.sha in the cache key | Zero hit rate, slow builds | Hash the lockfile or build files |
| Using a fixed key forever | The cache never updates and hides breaks | Include hashFiles of real inputs |
| Caching build outputs via restore-keys | Old outputs leak into new builds | Cache downloads; build outputs fresh |
| COPY . . before installing dependencies | Every code change reinstalls everything | Copy lockfiles, install, then copy source |
| Treating a cache as an artifact | Files vanish after 7 days or eviction | Use upload-artifact for outputs to keep |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| The build passes in CI but fails on a clean runner. What do you suspect? | A stale cache; rerun with a new key prefix to prove it |
| How do you design a cache key? | Prefix, OS, and a hash of the files that define the content, plus restore-keys for partial hits |
| Cache vs artifact? | Cache is an optional speed up restored by key; artifact is an output you need to keep or pass on |
| Why is my Docker build slow on every commit? | Layer order; copy lockfiles and install before copying source, and export BuildKit cache |
| How do you clear a bad cache? | gh cache delete, or bump the key prefix |

#### A weak answer and a strong one

> I cache node_modules with a simple key so the build is fast. If something goes wrong I wait for the cache to expire.

> A cache must never change whether a build passes. I cache download folders like ~/.npm, keyed on a version prefix, the OS and a hash of the lockfile, with restore-keys for partial hits. In Dockerfiles I install dependencies before copying source and export BuildKit cache. If I suspect a stale or poisoned cache, I rerun with a new prefix, and delete bad entries with gh cache delete. A weekly cold build keeps us honest.

---

## 11. Try This Today

See a cache hit, a miss and a stale cache yourself in about 30 minutes, on a free public GitHub repo.

- **Set up:** push a small Node project with a committed package-lock.json and the workflow from section 5.
- **Watch a miss then a hit:** run the workflow twice and compare the cache step logs and job times.
- **Trigger a new key:** add a package with `npm install`, push, and see the restore-keys fallback followed by a new save.
- **Inspect and delete:** run `gh cache list`, then delete an entry with `gh cache delete` and watch the next run start cold.

---

## 12. Key Takeaways

- A cache speeds up a build; it must never change whether the build passes.
- GitHub caches are found by exact key, then by restore-keys prefix, and an existing key is never overwritten.
- Build keys from a version prefix, the OS and a hash of the real inputs, never the commit SHA or a fixed string.
- Cache downloads like ~/.npm, not node_modules or build outputs, and order Dockerfiles from least to most changing.
- Clear bad caches with gh cache delete or a new key prefix, and run a regular cold build.
- Next up is **Permission Errors**, which covers pipelines failing with 403s, denied pushes and missing token scopes.
