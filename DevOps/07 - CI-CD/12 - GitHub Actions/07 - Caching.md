# Caching

*CI/CD › GitHub Actions*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-caching

Kartik joined an edtech startup in Hyderabad as its first DevOps engineer. The product was a Next.js web app in a private GitHub repository, and every pull request ran one GitHub Actions workflow: install packages, run tests, build the app and build a Docker image. Each run took about 11 minutes. With 45 runs on a normal day, developers spent a lot of time staring at yellow dots.

Then the finance team forwarded the GitHub bill. The plan included 3,000 Linux minutes a month, and the team had used more than 14,000. The overage came to about ₹14,000 for one month, and the founder asked Kartik to fix it within a week. Kartik opened a few run logs and saw the same picture every time: `npm ci` downloading 900 packages for 3 minutes 40 seconds, `next build` compiling everything from zero for 5 minutes, and Docker rebuilding every layer.

Nothing in the lock file had changed in most of those runs. The workflow was downloading and rebuilding the same things 45 times a day. The fix was **caching**, and this lesson follows how Kartik set it up.

![Map of this topic. A black header node reads Caching and points to six parts. What a cache is, reusing files between runs. Scope and limits, branches, 10 GB and 7 days. Keys and restore-keys, exact and partial matches. Docker and split steps, the gha cache, restore and save. Your first cache, npm in a real job. Interview questions, what they really ask.](../images/ci-cd-caching/1796023293849-40684291.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Caching Means in GitHub Actions

> 💡 **In one line**
> 
> Caching in GitHub Actions saves files that are slow to produce, such as downloaded packages or build output, under a key, and restores them in later workflow runs so the job does not have to download or rebuild them again.

Every GitHub hosted runner is a fresh virtual machine. When a job ends, the machine is thrown away along with every package it downloaded. A cache stores selected folders in GitHub's cache storage at the end of one run, and the next run pulls them back down before the slow step starts.

People often confuse caches with artifacts. They solve different problems.

|  | Cache | Artifact |
|---|---|---|
| Purpose | Speed up future runs | Keep outputs of this run |
| Typical content | ~/.npm, ~/.m2, .next/cache | Test reports, built binaries, coverage |
| Looked up by | A key you design | Name within a run |
| Shared between | Runs on the same or related branches | Jobs in the same run, or download later |
| If missing | The job still works, only slower | A later job that needs it fails |
| Action | actions/cache | actions/upload-artifact and download-artifact |

> A cache is an optimisation. If the job breaks when the cache is missing, it was never really a cache.

---

## 2. How actions/cache Works: key, path and restore-keys

The `actions/cache` action takes three main inputs. `path` is the folder to save and restore. `key` is the exact name of the cache entry. `restore-keys` is an ordered list of prefixes to try when the exact key is not found.

![Cache lookup flow from top to bottom. A black node: job starts and the actions/cache step runs. Then a yellow check: exact key match, the key is checked first. If yes, restore files and cache-hit is true. If no, a second yellow check: restore-keys match, a prefix search. If yes, restore the newest match and cache-hit is false. If no, start empty with a full download. Both of those paths lead to a black node: the post step saves under the new key.](../images/ci-cd-caching/1796023294555-740817620.png)

*An exact hit skips the save. A partial hit or a miss saves a fresh entry at the end of the job.*

- **Exact hit:** the files are restored and the output `cache-hit` is `true`. Nothing is saved at the end, because that key already exists.
- **Partial hit:** a restore key prefix matched an older entry. The newest matching entry is restored, `cache-hit` is `false`, and the job saves a new entry under the full key at the end.
- **Miss:** nothing matched. The job does the slow work and saves the result at the end.
- **Immutable keys:** once a key is saved it cannot be overwritten. A new version of the files needs a new key.

That last rule is why keys usually contain `hashFiles()` of a lock file. When the lock file changes, the hash changes, the key changes, and a fresh cache is saved.

---

## 3. Your First Cache: npm Packages

This is the test job Kartik changed first. It caches the npm download folder, not `node_modules`.

```yaml
name: CI

on:
  pull_request:
  push:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-node@v5
        with:
          node-version: 24
      - uses: actions/cache@v4
        with:
          path: ~/.npm
          key: ${{ runner.os }}-npm-${{ hashFiles('**/package-lock.json') }}
          restore-keys: |
            ${{ runner.os }}-npm-
      - run: npm ci --prefer-offline
      - run: npm test
```

*The key changes only when package-lock.json changes. The restore key falls back to the newest npm cache for this OS.*

- **path: ~/.npm:** the global npm cache where downloaded package tarballs live.
- **runner.os:** keeps Linux, Windows and macOS caches apart, since files are not always portable between them.
- **hashFiles:** returns a SHA 256 hash of the matching files, so any lock file change gives a new key.
- **npm ci --prefer-offline:** uses the cached tarballs when they are present and only goes to the registry for missing ones.

On the first run the cache step reports a miss, and the post job step saves it. The log on an `ubuntu-latest` runner looks like this; your hash and sizes will differ.

```plaintext
Run actions/cache@v4
Cache not found for input keys: Linux-npm-d7ceb4761bdf7b8cac05921b848ef0e0e8a76eba4ed1e89380f92a39f419403a, Linux-npm-
...
Post job cleanup.
Cache Size: ~182 MB (190873421 B)
Cache saved successfully
Cache saved with key: Linux-npm-d7ceb4761bdf7b8cac05921b848ef0e0e8a76eba4ed1e89380f92a39f419403a
```

On the next run with the same lock file, the step restores it in a few seconds.

```plaintext
Run actions/cache@v4
Received 190873421 of 190873421 (100.0%), 98.4 MBs/sec
Cache Size: ~182 MB (190873421 B)
Cache restored successfully
Cache restored from key: Linux-npm-d7ceb4761bdf7b8cac05921b848ef0e0e8a76eba4ed1e89380f92a39f419403a
```

> **Note**
> 
> The setup actions can do this for you. `actions/setup-node` with `cache: npm`, `actions/setup-python` with `cache: pip` and `actions/setup-java` with `cache: maven` or `gradle` build a sensible key from your lock file. `actions/setup-go` caches modules by default. Use actions/cache directly when you need custom paths or keys.

---

## 4. Choosing Paths and Keys for Common Tools

| Tool | Path to cache | Hash this file in the key | Built in option |
|---|---|---|---|
| npm | ~/.npm | package-lock.json | setup-node cache: npm |
| pip | ~/.cache/pip | requirements.txt | setup-python cache: pip |
| Maven | ~/.m2/repository | pom.xml | setup-java cache: maven |
| Gradle | ~/.gradle/caches and ~/.gradle/wrapper | *.gradle* and gradle-wrapper.properties | setup-java cache: gradle |
| Go | ~/go/pkg/mod and ~/.cache/go-build | go.sum | setup-go, on by default |
| Next.js | .next/cache | package-lock.json plus source files | None, use actions/cache |

Build output caches like `.next/cache` need a two level key. The Next.js docs suggest the lock file hash plus a hash of source files, with a restore key that matches only the lock file part. That way a code change still restores most of the previous build cache.

```yaml
      - uses: actions/cache@v4
        with:
          path: ${{ github.workspace }}/.next/cache
          key: ${{ runner.os }}-nextjs-${{ hashFiles('**/package-lock.json') }}-${{ hashFiles('**/*.ts', '**/*.tsx') }}
          restore-keys: |
            ${{ runner.os }}-nextjs-${{ hashFiles('**/package-lock.json') }}-
```

*Same dependencies but changed code gives a partial hit, so next build only recompiles what changed.*

---

## 5. Scope, Limits and Eviction

Caches are not shared freely across the whole repository. GitHub scopes them by branch, which keeps one branch from poisoning another.

![Cache scope and limits. A black node at the top: main branch caches, readable by every branch. It points to two white nodes: feature/login, which reads main and its own caches, and feature/search, which cannot read the caches of feature/login. Below them are two yellow nodes: storage limit, 10 GB per repository by default, and eviction, when a cache is unused for 7 days or the oldest entries go first.](../images/ci-cd-caching/1796023295303-79602556.png)

*A branch can read its own caches and the default branch's caches, never a sibling branch's.*

- **Branch scope:** a run can restore caches created on its own branch or on the default branch. A pull request run can also restore caches from its base branch.
- **Warm the default branch:** run the workflow on pushes to main, so new branches start with a useful cache instead of a miss.
- **Storage:** each repository gets 10 GB of cache storage by default. When it fills up, GitHub evicts the least recently used entries.
- **Expiry:** any cache not accessed for 7 days is removed.

You can see and clean caches with the GitHub CLI. In Kartik's repository the list looked like this; your IDs will differ.

```bash
gh cache list --limit 5
gh cache delete 4417730315
```

*List the newest caches, then delete one by ID when you suspect a bad entry.*

```plaintext
Showing 5 of 23 caches in eduflow/web

ID          KEY                             SIZE        CREATED            ACCESSED
4417730315  Linux-nextjs-d7ceb4761bdf...    412.07 MiB  about 2 hours ago  about 9 minutes ago
4417729981  Linux-npm-d7ceb4761bdf7b8...    182.03 MiB  about 2 hours ago  about 9 minutes ago
4409812274  buildkit-blob-1-sha256:5f2c...  96.11 MiB   about 1 day ago    about 2 hours ago
4409811930  buildkit-blob-1-sha256:a1e7...  38.52 MiB   about 1 day ago    about 2 hours ago
4398775102  Linux-npm-0b6e94c17a2d58f...    181.77 MiB  about 4 days ago   about 4 days ago
```

---

## 6. Docker Layers and Split Restore and Save Steps

#### Docker layer cache

Docker builds have their own cache. With Buildx, `type=gha` stores layers in the same GitHub Actions cache storage, so an unchanged base image and dependency layer are reused.

```yaml
      - uses: docker/setup-buildx-action@v3
      - uses: docker/build-push-action@v6
        with:
          context: .
          push: false
          tags: eduflow/web:ci
          cache-from: type=gha
          cache-to: type=gha,mode=max
```

*mode=max also caches intermediate stages of a multi stage Dockerfile, not just the final image layers.*

#### Save the cache even when tests fail

The plain action saves only in its post step, and only when the job succeeds. If tests fail on a branch, the downloaded packages are lost. Splitting restore and save fixes that.

```yaml
      - id: npm-cache
        uses: actions/cache/restore@v4
        with:
          path: ~/.npm
          key: ${{ runner.os }}-npm-${{ hashFiles('**/package-lock.json') }}
      - run: npm ci --prefer-offline
      - if: steps.npm-cache.outputs.cache-hit != 'true'
        uses: actions/cache/save@v4
        with:
          path: ~/.npm
          key: ${{ steps.npm-cache.outputs.cache-primary-key }}
      - run: npm test
```

*The save runs right after install, before tests, and only when there was no exact hit.*

---

## 7. Kartik's Pipeline, Replayed Properly

1. **Measure first:** Kartik noted the time of every step across 10 runs. Install, build and Docker together were 10 of the 11 minutes.
2. **Cache dependencies:** the npm cache with a lock file key cut install from 3 minutes 40 seconds to about 25 seconds.
3. **Cache the build:** `.next/cache` with a two level key cut `next build` from 5 minutes to under 2.
4. **Cache Docker layers:** `type=gha` with `mode=max` made unchanged layers free.
5. **Warm main:** the workflow also runs on push to main, so new branches restore a warm cache on their first run.
6. **Watch storage:** a weekly look at `gh cache list` kept total cache use well under 10 GB.

> 💡 **What changed**
> 
> The tests, the build and the Dockerfile stayed exactly the same. The workflow simply stopped redoing work whose inputs had not changed, and the lock file hash told it exactly when the inputs did change.

The average run dropped from 11 minutes to about 4. Monthly usage fell from 14,000 minutes to about 5,200, the overage bill shrank to a fraction of what it was, and developers got feedback before their tea went cold.

---

## 8. Common Myths

**✅ Pros**

- Reality: a cache only speeds things up; jobs must still work when it is missing.
- Reality: caches are immutable, so changed files need a new key.
- Reality: unused caches expire after 7 days, and old ones are evicted when storage fills.
- Reality: caching the npm download folder is safer than caching node_modules with npm ci.

**❌ Cons**

- Myth: a cache is a place to pass build outputs to the deploy job.
- Myth: saving again with the same key updates the cache.
- Myth: once saved, a cache stays forever.
- Myth: caching node_modules is always the fastest option.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| A fixed key like npm-cache | The first save is reused forever and never updates | Put hashFiles of the lock file in the key |
| Leaving runner.os out of the key | A Linux cache is restored on Windows and breaks native modules | Start keys with runner.os |
| Caching node_modules with npm ci | npm ci deletes node_modules first, so the restore is wasted | Cache ~/.npm or use setup-node cache: npm |
| Using a cache to pass files between jobs | A miss or eviction breaks the deploy | Use upload-artifact and download-artifact |
| Caching folders that hold secrets | Tokens end up in storage that other branches can read | Cache only package and build folders |

---

## 10. Interview Questions on This Topic

Caching questions are common because they show whether a candidate has run CI at real scale and cost.

| Question | What a strong answer includes |
|---|---|
| Cache versus artifact? | Cache speeds up future runs and is optional; artifacts carry outputs of a run and are required |
| How do key and restore-keys work? | Exact key first; prefix fallback restores the newest match; a new entry is saved on a miss or partial hit |
| Why put a lock file hash in the key? | Keys are immutable, so the hash creates a new entry exactly when dependencies change |
| Why is a new branch's first run slow? | Branch scope; fix it by warming caches on the default branch |
| How do you cache Docker builds? | Buildx with cache-from and cache-to type=gha, mode=max for multi stage builds |

#### A weak answer and a strong one

> We use actions/cache to cache node_modules so the pipeline is faster.

> I cache the npm download folder with a key built from runner.os and a hash of package-lock.json, plus a restore key prefix for partial hits. Keys are immutable, so the hash makes a new entry only when dependencies change. I warm caches on main because branches can read the default branch's caches, and I cache Docker layers with type=gha. That took our runs from 11 minutes to 4 and cut our Actions minutes by more than half.

The strong answer explains the key design, knows about immutability and branch scope, and ends with a measured result.

---

## 11. Try This Today

This takes about 20 minutes and is free on a public repository.

- **Create:** a public repository with a small Node project that has a few dependencies and a package-lock.json.
- **Add:** the workflow from section 3 and push twice. Compare the install time and the cache log lines in both runs.
- **Change:** one dependency version, push again, and watch the restore key give a partial hit and save a new key.
- **Inspect:** run `gh cache list` and find both entries, then delete the older one with `gh cache delete`.

---

## 12. Key Takeaways

- Caches restore slow to produce files in later runs; artifacts carry outputs within and after a run.
- An exact key hit skips saving; a partial hit or a miss saves a new entry at the end of the job.
- Keys are immutable, so build them from runner.os and a hash of the lock file.
- Branches read their own and the default branch's caches; storage is 10 GB by default and unused caches expire after 7 days.
- Use setup action shortcuts for simple cases, and Buildx type=gha for Docker layers.
- Next up is **Reusable Workflows**, which shows how to write this caching setup once and call it from every repository instead of copying it.
