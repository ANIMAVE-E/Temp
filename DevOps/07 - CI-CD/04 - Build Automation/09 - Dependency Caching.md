# Dependency Caching

*CI/CD › Build Automation*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-dependency-caching

Myra worked as the only DevOps engineer at a logistics SaaS company in Pune. The product had three parts in one GitHub repository: a Spring Boot backend built with Maven, a React dashboard built with npm, and a small Python pricing service. Every pull request ran all three builds, and the team pushed about 60 times on a normal day.

One Monday the engineering manager shared a chart. The three jobs ran side by side and the slowest one took about 9 minutes, but the runners were billed for more than 15 minutes per push. Almost 7 of those billed minutes went into downloading the same libraries again: about 450 MB of Maven jars, around 1,100 npm packages and a few hundred MB of Python wheels. Twice that week a build also failed on a public registry timeout. At roughly 420 wasted minutes a day, the GitHub Actions bill had crossed ₹9,000 a month over the free allowance.

In most runs the lock files had not changed, so the packages had not changed either. Myra's sprint goal was simple: stop downloading the internet on every push. The answer was **dependency caching**, done carefully.

![Map of this topic. A black header node reads Dependency Caching and points to six parts in a dashed box. What gets cached, the download cache and not the installs. GitLab CI caches, key files and policy. Where tools keep it, npm, pip, Maven, Gradle and Go. Myra's pipeline, 7 download minutes saved. Lock file keys, hash, OS and version. And interview questions, what they really ask.](../images/ci-cd-dependency-caching/1796024288406-387127002.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Dependency Caching Means

> 💡 **In one line**
> 
> Dependency caching saves the packages your build downloaded in one pipeline run and restores them in the next run, using a key built from your lock file, so unchanged dependencies are never downloaded twice.

Every CI job starts on a fresh machine with no memory of the last build. Without caching, `mvn verify`, `npm ci` and `pip install` pull every package from the public registry on every run.

A dependency cache is a compressed copy of a folder, stored under a name called the **cache key**. The job restores it at the start if the key exists and saves it at the end if it did not.

The important detail is *which* folder you cache. Package managers keep a **download cache** in your home directory, separate from the **installed** folder like `node_modules`. Caching the download cache is the safe default: the install step still runs, but reads from local disk instead of the network.

---

## 2. Where Each Package Manager Keeps Its Cache

First find out where your tool stores downloads. These are the Linux defaults.

| Tool | Default cache folder on Linux | What to hash for the key |
|---|---|---|
| npm | ~/.npm | package-lock.json |
| pnpm | the store printed by pnpm store path | pnpm-lock.yaml |
| pip | ~/.cache/pip | requirements.txt or a lock file |
| Maven | ~/.m2/repository | every pom.xml |
| Gradle | ~/.gradle/caches and ~/.gradle/wrapper | *.gradle* files and gradle-wrapper.properties |
| Go | ~/go/pkg/mod and ~/.cache/go-build | go.sum |

Myra asked each tool directly inside a job instead of guessing.

```bash
npm config get cache
pip cache dir
go env GOMODCACHE GOCACHE
mvn help:evaluate -Dexpression=settings.localRepository -q -DforceStdout
```

*Each command prints the folder that tool uses for downloads. The Maven one uses the help plugin and prints only the value.*

```plaintext
/home/runner/.npm
/home/runner/.cache/pip
/home/runner/go/pkg/mod
/home/runner/.cache/go-build
/home/runner/.m2/repository
```

This output is from a GitHub hosted `ubuntu-24.04` runner. On a self hosted runner or a GitLab container the home folder differs, which is why you check.

---

## 3. Lock Files Make the Best Keys

A cache should be restored when dependencies are the same and replaced when they change. The lock file pins every package and version, so a good key hashes the lock file plus anything else that changes the downloads.

- **Operating system:** `runner.os` in GitHub Actions. Native packages built for Linux are useless on Windows.
- **Tool or language version:** a cache made by Go 1.22 or Node 20 may not match what Go 1.23 or Node 22 needs.
- **Lock file hash:** `hashFiles('**/package-lock.json')`. Any change to any lock file gives a new key.

`restore-keys` adds a fallback. If the exact key is missing, the CI system restores the newest cache whose key starts with the given prefix. Your build then downloads only the few packages that changed, and the post step saves a fresh cache under the new exact key.

![Decision flow for a cache step, top to bottom. A black node builds the key from OS, tool and lock file hash. A yellow node asks whether the exact key is found, which is checked first. If yes, the cache is restored and the install works offline. If no, a second yellow node asks whether a prefix in restore-keys matches. If yes, an older cache is restored and only new packages are downloaded. If no, the job starts with an empty cache and downloads everything. Both of those paths lead to a black node that saves the cache under the new key so the next run is a full hit.](../images/ci-cd-dependency-caching/1796024290212-482977058.png)

*The exact key gives a full hit. restore-keys gives a partial hit that still saves most of the download.*

> **Note**
> 
> Use `npm ci` in CI, not `npm install`. It installs exactly what the lock file says and fails if `package.json` and the lock file disagree, which keeps the key and the installed packages in step.

---

## 4. Built-in Caching in the setup Actions

On GitHub Actions you often do not need `actions/cache` at all. The official setup actions for Java, Node.js and Python have a `cache` input that picks the right folder and builds a lock file key for you. Here is Myra's final workflow.

```yaml
name: ci
on:
  pull_request:
  push:
    branches: [main]

jobs:
  backend:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: "21"
          cache: maven
      - run: mvn -B -ntp verify

  frontend:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-node@v5
        with:
          node-version: 22
          cache: npm
          cache-dependency-path: web/package-lock.json
      - run: npm ci
        working-directory: web
      - run: npm run build
        working-directory: web

  pricing:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-python@v6
        with:
          python-version: "3.12"
          cache: pip
          cache-dependency-path: pricing/requirements.txt
      - run: pip install -r pricing/requirements.txt
      - run: python -m pytest pricing
```

*Three jobs, three caches. Each setup action caches the download folder of its package manager and keys it on the right file.*

- **cache: maven:** setup-java caches `~/.m2/repository`, keyed on a hash of the `pom.xml` files.
- **cache: npm:** setup-node caches the global npm cache, not `node_modules`. `cache-dependency-path` points at the lock file when it is not in the repository root.
- **cache: pip:** setup-python caches the pip download cache, keyed on the requirements file you name.
- **-B -ntp:** batch mode and no transfer progress. Maven logs stay short instead of printing thousands of download lines.

---

## 5. Writing Your Own Cache Step

For full control over paths and keys, use `actions/cache` directly. This Go service caches both module downloads and compiled build output.

```yaml
name: go-service
on: [push]

jobs:
  build:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-go@v5
        with:
          go-version: "1.23"
          cache: false
      - uses: actions/cache@v4
        with:
          path: |
            ~/go/pkg/mod
            ~/.cache/go-build
          key: go-${{ runner.os }}-1.23-${{ hashFiles('**/go.sum') }}
          restore-keys: |
            go-${{ runner.os }}-1.23-
      - run: go build ./...
      - run: go test ./...
```

*setup-go's own cache is switched off so the two do not fight. The key carries OS, Go version and the go.sum hash.*

The first run saves the cache; the next run with the same `go.sum` restores it.

```plaintext
Run actions/cache@v4
Cache not found for input keys: go-Linux-1.23-6f1c2a9e..., go-Linux-1.23-
...
Post job cleanup.
Cache saved with key: go-Linux-1.23-6f1c2a9e...

Run actions/cache@v4
Cache Size: ~318 MB (333447168 B)
Cache restored from key: go-Linux-1.23-6f1c2a9e...
```

GitHub keeps up to 10 GB of caches per repository by default and removes caches that have not been used for 7 days. When the repository goes over the limit, the oldest caches are removed first. A pull request branch can read caches from the default branch, but caches made on one feature branch are not shared with other feature branches.

---

## 6. The Same Idea in GitLab CI

GitLab CI has caching built into the job syntax. The rule that trips people up is that cache paths must be inside the project directory, so you point the package manager's cache there first.

```yaml
default:
  image: node:22-bookworm

variables:
  npm_config_cache: "$CI_PROJECT_DIR/.npm"

stages:
  - install
  - test

install:
  stage: install
  cache:
    key:
      files:
        - package-lock.json
    paths:
      - .npm/
    policy: pull-push
  script:
    - npm ci --prefer-offline --no-audit

unit-test:
  stage: test
  cache:
    key:
      files:
        - package-lock.json
    paths:
      - .npm/
    policy: pull
  script:
    - npm ci --prefer-offline --no-audit
    - npm test
```

*The npm cache is moved into the project folder with npm_config_cache, then cached with a key based on package-lock.json.*

- **key: files:** GitLab builds the key from the content of up to two files. A lock file change gives a new cache.
- **policy: pull-push:** the default. The job downloads the cache at the start and uploads it at the end.
- **policy: pull:** the job only downloads. Test jobs that do not change dependencies skip the slow upload.
- **--prefer-offline:** npm uses cached data first and goes to the network only for what is missing.

GitLab stores caches on the runner machine by default, or in object storage such as S3 when a shared cache is configured. Without shared storage, each runner machine builds its own cache.

![Layers that a dependency request passes through, in two rows. Top row, left to right: the CI job running npm ci or mvn verify, then the CI cache restored from the last run, highlighted in yellow, then a registry proxy such as Nexus or Artifactory. Bottom row: the public registry such as npmjs, PyPI or Maven Central in grey, then a black outcome node, a fast repeatable build with fewer downloads and fewer failures.](../images/ci-cd-dependency-caching/1796024291053-800742844.png)

*The CI cache answers most requests. A registry proxy inside your network catches the rest before they reach the public internet.*

Many companies add a **registry proxy** such as Sonatype Nexus or JFrog Artifactory as a second layer. It keeps one copy of each package for every team and protects builds when a public registry is slow.

---

## 7. Myra's Pipeline, Replayed Properly

Here is the order Myra followed in one afternoon.

1. **Measure first:** note the download time for each job from five recent runs. Maven downloads took 3 minutes 10 seconds, npm 2 minutes 20 seconds, pip 1 minute 30 seconds.
2. **Find the folders:** print each tool's cache path on the runner, as in section 2.
3. **Turn on built-in caching:** add `cache: maven`, `cache: npm` and `cache: pip` to the setup steps.
4. **Check the keys:** make sure `cache-dependency-path` points at the real lock files in `web/` and `pricing/`.
5. **Run twice:** the first run saves, the second run should print *Cache restored from key*.
6. **Change a lock file:** add one npm package and confirm a new key is saved and the old one is used as a fallback.

```plaintext
Job or step            Before    After (cache hit)
backend job            9m 05s    6m 02s
frontend job           3m 40s    1m 41s
  npm ci               2m 20s    0m 21s
pricing job            2m 30s    1m 14s
  pip install          1m 30s    0m 14s
Billed minutes        15m 15s    8m 57s
Wait for green         9m 05s    6m 02s
```

These numbers are from Myra's runs; yours will differ. The Maven job is still the slowest, but now it spends that time compiling and testing.

> 💡 **What changed**
> 
> No code changed and no package changed. Myra only told the pipeline where the downloads live and when they are still valid. Billed minutes dropped by about 40 percent, and the registry timeouts disappeared because most runs no longer touched the public registry.

---

## 8. Common Myths

**✅ Pros**

- Reality: caching the download cache is usually enough, and the install step stays correct.
- Reality: a lock file hash in the key means a changed dependency always gets a fresh cache.
- Reality: a cache is a speed boost only; the build must still pass with an empty cache.
- Reality: built-in cache inputs in setup actions cover most projects with one line.

**❌ Cons**

- Myth: you must cache node_modules or the cache is pointless.
- Myth: caching means you might build with old packages.
- Myth: once the cache exists, the job can depend on it being there.
- Myth: dependency caching always needs long custom scripts.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Caching node_modules and then running npm ci | npm ci deletes node_modules first, so the restore is wasted time | Cache ~/.npm and keep npm ci |
| A key without the lock file hash | The same old cache is restored forever, even after upgrades | Hash the lock file into the key |
| Leaving OS or language version out of the key | Native modules built for another version break at runtime | Add runner.os and the tool version |
| Caching folders with secrets, like ~/.npmrc or ~/.m2/settings.xml | Tokens end up inside a stored cache | Cache only package folders |
| Letting untrusted jobs save caches that main reads | A poisoned cache can slip bad files into trusted builds | Save caches only from trusted branches |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you speed up dependency installs in CI? | Cache the package manager download folder, keyed on the lock file hash |
| What goes into a good cache key? | OS, tool version, lock file hash, and a prefix for restore-keys |
| Cache vs artifact? | Cache is a best effort speed up between runs; artifacts pass build outputs between jobs or keep them |
| Why not cache node_modules? | npm ci removes it, and it can hold native builds tied to one Node version |
| Can a cache be a security risk? | Yes, cache poisoning and leaked tokens; limit who can save and what is cached |

#### A weak answer and a strong one

> I would add caching to the pipeline so it does not download things again.

> I would cache the package manager's download folder, like ~/.npm or ~/.m2/repository, keyed on runner OS, tool version and a hash of the lock file, with a prefix restore-key as a fallback. The build still runs npm ci so it stays correct, and it must pass with an empty cache. On my last project that cut billed minutes by about 40 percent and the wait for a green build from 9 minutes to 6, and we added a Nexus proxy so builds stopped failing on registry timeouts.

The strong answer names real folders, explains the key and gives a measured result.

---

## 11. Try This Today

You need a free GitHub account and about 20 minutes. Public repositories get free GitHub Actions minutes on hosted runners.

- **Create:** a public repository with a small Node.js app: run `npm init -y` and `npm install express`, and commit `package-lock.json`.
- **Add:** a workflow with `actions/setup-node@v5`, `cache: npm` and a step that runs `npm ci`.
- **Run:** it twice. Compare the `npm ci` time and look for *Cache restored from key* in the setup step log.
- **Change:** the lock file by adding one package, run again and see a new key saved.
- **Inspect:** the repository's Actions tab, then Caches, to see each cache, its size and when it was last used.

---

## 12. Key Takeaways

- Dependency caching stores downloaded packages between runs and restores them by key.
- Cache the package manager's download folder, such as ~/.npm, ~/.cache/pip or ~/.m2/repository, and keep running the normal install command.
- Build keys from OS, tool version and the lock file hash, and use restore-keys for partial hits.
- setup-node, setup-java and setup-python have a cache input; setup-go caches by default; GitLab uses cache:key:files and policy.
- A cache is a speed up, never a requirement, and it must not hold secrets or accept files from untrusted jobs.
- Next up is **Unit Tests**, which opens the testing module by showing how to write fast, focused tests and run them on every push.
