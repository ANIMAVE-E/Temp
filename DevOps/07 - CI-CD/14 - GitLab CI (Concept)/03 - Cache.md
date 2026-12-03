# Cache

*CI/CD › GitLab CI (Concept)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-cache

Amaira looked after CI for an edtech company in Noida. The main repository held a Next.js website and a Django API, and every merge request ran six jobs. Four of those jobs started with `npm ci`, which took about 3 minutes 40 seconds each, and two started with `pip install`, which took another 2 minutes. With around 60 pipelines a day, the team was spending more runner time downloading packages than running tests. The average pipeline took 19 minutes and the self hosted runners on AWS cost about ₹65,000 a month.

Someone had already "added caching". It did not help. Caches seemed to hit on some days and miss on others, and once the deploy job shipped an old build because the team was using the cache to pass the `.next` folder from the build job to the deploy job. The developers had started calling the cache "random". Amaira spent a week learning how GitLab CI cache really works, and it turned out nothing about it was random.

![Map of this topic. A black header node labelled Cache points to six parts. What cache is, reuse not hand over. Policies and lists, pull, push and up to four caches. How it works, restore, run, save. Where it lives, local disk or S3. Cache keys, files, prefix and fallback. And interview questions, what they really ask.](../images/ci-cd-cache/1796023462960-233843278.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cache Is, and What It Is Not

> 💡 **In one line**
> 
> GitLab CI cache saves files such as downloaded dependencies at the end of a job and restores them at the start of later jobs with the same cache key, so jobs do not download the same things again.

Cache is a **speed optimisation**, nothing more. GitLab tries to restore it, but a job must still work if the cache is missing. That single idea explains most cache bugs, including Amaira's stale deploy. If a later job *needs* a file from an earlier job, that is what **artifacts** are for.

|  | Cache | Artifacts |
|---|---|---|
| Purpose | Speed up repeated downloads | Hand job output to later jobs or people |
| Guaranteed to be there? | No, best effort | Yes, within the same pipeline |
| Shared across pipelines? | Yes, by key | No, tied to one pipeline |
| Typical contents | .npm, .cache/pip, .m2, .gradle | dist/, build/, test reports, binaries |
| Stored where | Runner disk or a cloud bucket | GitLab itself |
| Download from the UI? | No | Yes |

---

## 2. How Cache Works in a Job

![Flow from top to bottom. The job starts and the runner reads its cache settings. The key is computed, for example from the lock file, highlighted in yellow. Restore downloads and extracts the cache if found. The script runs and npm ci finds the files already there. Save zips the paths if the policy allows, also yellow. Finally the cache is stored on the runner disk or in an S3 bucket, shown as the black outcome node.](../images/ci-cd-cache/1796023463601-28364083.png)

*The runner restores before your script and saves after it. Your script never sees the cache logic.*

Two details matter here. First, the runner does all the cache work, not GitLab itself. So where the cache is stored depends on how the runner is configured. Second, cache paths must be inside the project folder, `$CI_PROJECT_DIR`. A path like `~/.npm` or `/root/.cache` is silently ignored, which is why the examples below point the package managers at folders inside the project.

---

## 3. A Real npm Cache

A common first attempt is to cache `node_modules/`. With `npm ci` that does nothing useful, because `npm ci` deletes `node_modules` before every install. The right thing to cache is npm's download cache, moved inside the project.

```yaml
stages:
  - prepare
  - test

.web-npm:
  image: node:22-alpine
  before_script:
    - cd web
    - npm ci --cache .npm --prefer-offline
  cache:
    key:
      files:
        - web/package-lock.json
      prefix: web-npm
    paths:
      - web/.npm/
    policy: pull

warm-web-cache:
  extends: .web-npm
  stage: prepare
  script:
    - echo "npm cache is ready"
  cache:
    policy: pull-push

lint-web:
  extends: .web-npm
  stage: test
  script:
    - npm run lint

test-web:
  extends: .web-npm
  stage: test
  script:
    - npm test -- --ci
```

*One job fills the cache; the others only read it.*

- **npm ci --cache .npm --prefer-offline:** stores downloaded packages in `web/.npm` and uses them before going to the network.
- **key:files:** the key is computed from `web/package-lock.json`. Same lock file, same key; change a dependency, and you get a new key.
- **prefix: web-npm:** is added to the front of the key, so the website cache never clashes with other caches.
- **policy: pull:** test jobs only download the cache. Uploading a large cache from every job wastes time.
- **warm-web-cache with pull-push:** one job in an early stage downloads, updates and uploads the cache for everyone.

On a cache hit, the job log on a runner with an S3 cache looks like this. Your key, bucket and counts will differ.

```plaintext
Restoring cache
Checking cache for web-npm-3f6b2d9c8e1a7f40b5d2e6c1a9f03b7d8e2c4a61-non_protected...
Downloading cache from https://edtech-ci-runner-cache.s3.ap-south-1.amazonaws.com/gitlab-runner/project/48213907/web-npm-3f6b2d9c8e1a7f40b5d2e6c1a9f03b7d8e2c4a61-non_protected
Successfully extracted cache
Executing "step_script" stage of the job script
$ cd web
$ npm ci --cache .npm --prefer-offline
added 1186 packages, and audited 1187 packages in 34s
```

And at the end of the warm job, the save step:

```plaintext
Saving cache for successful job
Creating cache web-npm-3f6b2d9c8e1a7f40b5d2e6c1a9f03b7d8e2c4a61-non_protected...
web/.npm/: found 2841 matching artifact files and directories
Uploading cache.zip to https://edtech-ci-runner-cache.s3.ap-south-1.amazonaws.com/gitlab-runner/project/48213907/web-npm-3f6b2d9c8e1a7f40b5d2e6c1a9f03b7d8e2c4a61-non_protected
Created cache
```

On a miss, the restore step logs a warning that the cache file does not exist, and the job simply installs from the network. That is the correct behaviour, not an error.

---

## 4. Choosing a Cache Key

The key decides who shares a cache. Too broad, and jobs fight over one cache. Too narrow, and nothing is ever reused.

| Key | Who shares it | Good for |
|---|---|---|
| No key (default) | Every job in the project that has no key | Tiny projects only |
| $CI_COMMIT_REF_SLUG | All pipelines on one branch | Build tool caches like .next/cache |
| key:files with a lock file | Every branch with the same dependencies | npm, pip, Maven, Gradle downloads |
| key:files plus prefix | Same, but separated per app or tool | Monorepos with several lock files |
| $CI_JOB_NAME_SLUG | Runs of the same job | Per job tool caches |

`fallback_keys` handle the first pipeline on a new branch. If the branch cache does not exist yet, the runner tries the fallback keys in order before giving up.

```yaml
build-web:
  stage: build
  image: node:22-alpine
  cache:
    key: web-next-$CI_COMMIT_REF_SLUG
    fallback_keys:
      - web-next-$CI_DEFAULT_BRANCH
    paths:
      - web/.next/cache/
  script:
    - cd web
    - npm ci
    - npm run build
```

*A new feature branch starts from main's Next.js build cache instead of from nothing.*

![Decision flow. A yellow node says the key comes from the lock file hash, web-npm plus a SHA. It leads to a check: is there a cache for this key, checked on every job. If yes, restore it, and npm ci finishes in about 35 seconds, shown as the black outcome node. If no, try fallback_keys such as main's cache, then install and save a new cache under the new key.](../images/ci-cd-cache/1796023464229-839734425.png)

*A changed lock file gives a new key, so stale dependencies are never reused by mistake.*

---

## 5. Policies, when, and Several Caches

| Setting | Values | What it changes |
|---|---|---|
| policy | pull-push (default), pull, push | Whether the job downloads, uploads or both |
| when | on_success (default), on_failure, always | Whether the cache is saved after a failed job |
| unprotect | false (default), true | Whether protected and other branches share one cache |
| cache as a list | Up to 4 caches per job | Separate keys for separate tools |

The Django API job uses two caches: one for pip downloads keyed on `requirements.txt`, and one for pytest's own cache keyed on the branch and saved even when tests fail.

```yaml
test-api:
  stage: test
  image: python:3.12-slim
  variables:
    PIP_CACHE_DIR: "$CI_PROJECT_DIR/.cache/pip"
  cache:
    - key:
        files:
          - api/requirements.txt
        prefix: api-pip
      paths:
        - .cache/pip/
    - key: pytest-$CI_COMMIT_REF_SLUG
      paths:
        - api/.pytest_cache/
      when: always
  script:
    - pip install -r api/requirements.txt
    - cd api
    - pytest -q
```

*PIP_CACHE_DIR moves pip's cache inside the project so the runner can save it.*

---

## 6. Where the Cache Actually Lives

This was the real reason Amaira's cache looked random. By default a runner stores cache on its own machine. The company's runners autoscaled on EC2, so a job often landed on a fresh machine with an empty disk. A **distributed cache** fixes this by putting every cache in one bucket that all runners share.

```plaintext
concurrent = 8

[[runners]]
  name = "edtech-ci-autoscaler"
  url = "https://gitlab.com"
  executor = "docker"
  [runners.docker]
    image = "alpine:3.20"
  [runners.cache]
    Type = "s3"
    Path = "gitlab-runner"
    Shared = true
    [runners.cache.s3]
      ServerAddress = "s3.amazonaws.com"
      BucketName = "edtech-ci-runner-cache"
      BucketLocation = "ap-south-1"
      AuthenticationType = "iam"
```

*Part of /etc/gitlab-runner/config.toml, trimmed to the cache settings. The real file also holds the runner token.*

- **Type = "s3":** store caches in S3. Google Cloud Storage and Azure Blob Storage are also supported.
- **Shared = true:** all runners using this config share the same cache objects.
- **AuthenticationType = "iam":** the runner uses the EC2 instance role, so no access keys sit in the file.

Two more behaviours surprise people. Pipelines on **protected branches** and on other branches get separate caches by default, which is why keys end in `-protected` or `-non_protected`. And if a cache goes bad, **Build > Pipelines > Clear runner caches** makes every job start with fresh keys.

> **Note**
> 
> Add an S3 lifecycle rule that expires objects after 14 or 30 days. Old keys from changed lock files are never reused, and without a rule the bucket just keeps growing.

---

## 7. How Amaira Fixed It

1. **Stopped using cache to pass builds.** The `.next` output moved to `artifacts` with `expire_in: 1 day`, and the stale deploy never happened again.
2. **Cached download folders, not node_modules.** npm used `--cache .npm` and pip used `PIP_CACHE_DIR` inside the project.
3. **Keyed on lock files** with a prefix per app, so all branches with the same dependencies shared one cache.
4. **One warm job pushes, the rest pull**, cutting four uploads per pipeline to one.
5. **Moved the cache to S3** with an IAM role, so every autoscaled runner saw the same caches.
6. **Measured** the install step before and after, from the job logs.

> 💡 **The key insight**
> 
> A cache that is local to one machine only helps when the next job lands on that same machine. With autoscaling runners, a shared bucket is what turns occasional hits into nearly every job hitting.

`npm ci` dropped from 3 minutes 40 seconds to about 35 seconds, the average pipeline went from 19 minutes to 7, and the runner bill fell to around ₹28,000 a month.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Passing build output through cache | A later job gets a stale or missing build | Use artifacts for anything a job needs |
| Caching node_modules with npm ci | npm ci deletes it, so the cache is wasted | Cache npm's download folder |
| Paths outside the project | ~/.npm is ignored and never saved | Point tools at folders under CI_PROJECT_DIR |
| Key on the branch for dependencies | Every new branch starts with an empty cache | Key on the lock file |
| Every job uses pull-push | Each job uploads a big zip and slows down | One job pushes, the rest use pull |
| Local cache with autoscaled runners | Most jobs miss because the machine is new | Configure an S3 or GCS distributed cache |

---

## 9. Common Myths

**✅ Pros**

- Reality: cache is best effort, so a job must work when it is missing.
- Reality: with npm ci, caching the npm download folder is what saves time.
- Reality: misses usually come from local caches on autoscaled runners or a key that is too narrow.
- Reality: protected and other branches keep separate caches unless you change it.

**❌ Cons**

- Myth: if a cache is configured, it is always there.
- Myth: caching node_modules is the standard speed trick for every Node project.
- Myth: GitLab cache is random and cannot be trusted.
- Myth: a cache built on main is automatically used by every merge request.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Cache versus artifacts? | Cache is best effort reuse across pipelines; artifacts reliably pass output within a pipeline |
| How do you pick a cache key? | Lock file with key:files and a prefix for dependencies, branch slug for build caches |
| Why is the cache missing so often? | Local cache on autoscaled runners, protected split, key too narrow, paths outside the project |
| What does policy: pull do? | Downloads only and never uploads, used by jobs that just consume the cache |
| How do you share cache across runners? | Distributed cache in S3, GCS or Azure in the runner config |
| How do you reset a bad cache? | Clear runner caches in the Pipelines page, or change the key |

#### A weak answer and a strong one

> Cache stores node_modules so the pipeline runs faster.

> Cache is a best effort speed up for downloads that repeat across pipelines, while artifacts are for output a later job depends on. I key dependency caches on the lock file with a prefix, cache npm's download folder rather than node_modules because npm ci deletes it, let one job push while others pull, and use an S3 distributed cache when runners autoscale. That took our installs from 3 minutes 40 seconds to 35 seconds.

The strong answer draws the line between cache and artifacts, explains each choice, and ends with a measured result.

---

## 11. Try This Today

About 30 minutes on a free GitLab.com project. Hosted runners on GitLab.com already have a shared cache, so you only need the YAML.

1. Create a small Node project with `npm init -y` and add two packages such as `express` and `jest`, then commit `package-lock.json`.
2. Add the npm pipeline from section 3 without the `web/` folder prefix.
3. Run the pipeline twice and compare the `npm ci` time and the cache lines in both job logs.
4. Add one more package, push, and watch a new cache key get created.
5. Click **Clear runner caches** and confirm the next run misses, then hits again.

---

## 12. Key Takeaways

- Cache is a best effort speed up; artifacts are for files a later job depends on.
- Cache paths must live inside the project folder, so point npm and pip caches there.
- Key dependency caches on lock files with a prefix, and use fallback_keys for new branches.
- Let one job push the cache and the rest pull it.
- Autoscaled runners need a distributed cache in S3, GCS or Azure to hit reliably.
- Next up is **Artifacts**, which shows how to pass build output and test reports between jobs reliably, and how long GitLab keeps them.
