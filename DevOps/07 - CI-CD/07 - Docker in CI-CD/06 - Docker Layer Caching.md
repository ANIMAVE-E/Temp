# Docker Layer Caching

*CI/CD › Docker in CI/CD*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-docker-layer-caching

Rudra was the only DevOps engineer at an edtech startup in Hyderabad that sold live coding classes to college students. The backend was a Node.js API, and every push to main built a Docker image on GitHub Actions and shipped it to Amazon ECR. The build took 9 minutes. With about 60 pushes a day, developers kept saying the same thing in standups: "Waiting for the pipeline."

Rudra looked at the build log line by line. Out of the 9 minutes, almost 4 went into `npm ci`, downloading the same 1,100 packages every single time, even when someone had only fixed a typo in a README. On the laptop, the same build took 40 seconds the second time. So why was CI starting from zero on every run? The monthly GitHub Actions bill had also crossed ₹18,000, and the founders wanted to know why.

The answer was Docker layer caching: how it works, how a Dockerfile can quietly break it, and why CI runners lose it unless you tell them where to keep it.

![Map of this topic. A black header node reads Docker Layer Caching and points to six parts. What it is, reuse unchanged layers. Cache hit rules, one miss breaks the rest. Ordering the Dockerfile, dependencies before code. Empty CI runners, why the cache vanishes. Cache backends, gha, registry and cache mounts. Interview questions, what they really ask.](../images/ci-cd-docker-layer-caching/1796024603782-184679472.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Docker Layer Caching Is

> 💡 **In one line**
> 
> Docker layer caching means that when you rebuild an image, Docker reuses the stored result of every build step whose inputs have not changed, and only runs the steps that actually need to run again.

A Docker image is a stack of layers. Instructions like `RUN`, `COPY` and `ADD` each produce a layer, which is the set of file changes that step made. BuildKit, the builder Docker uses by default, stores each result. On the next build, if a step would produce exactly the same thing, it skips the work and reuses the stored layer.

That is why a second build on a laptop is so fast. Nothing changed in `npm ci`, so its 4 minutes become 0 seconds. The trick in CI/CD is making sure the cache is both *valid* (your Dockerfile does not break it) and *available* (the runner can actually reach it).

> A cache that exists on yesterday's runner does nothing for today's build.

---

## 2. How Docker Decides a Cache Hit

For every instruction, the builder asks a short series of questions. If any answer is no, that step runs again.

![Decision flow from top to bottom. Next instruction, for example RUN npm ci. Yellow question: same instruction text on the same parent layer? If no, a grey box says cache miss, rebuild this and every later step. If yes, the next yellow question: for COPY or ADD, are the file checksums unchanged? If no, cache miss. If yes, a black box says cache hit, layer reused and shown as CACHED.](../images/ci-cd-docker-layer-caching/1796024604548-228004007.png)

*Each step is checked in order. The first miss forces every later step to run.*

- **Same parent:** a layer is only reusable on top of the exact same layers below it. That is why one miss breaks everything after it.
- **Same instruction:** for `RUN`, Docker compares the command string. It does not check whether the internet now has newer packages.
- **Same files:** for `COPY` and `ADD`, Docker checks the content of the copied files. Timestamps do not matter, content does.
- **Build args:** changing an `ARG` value that a later step uses also counts as a change from that step on.

> **Note**
> 
> Because RUN only compares the command text, `RUN apt-get update` can stay cached for weeks and serve stale package lists. Combine it with the install in one RUN, and rebuild without cache on a schedule with `--no-cache` or `--pull` so base images and packages get fresh security fixes.

---

## 3. Ordering Your Dockerfile for Cache Hits

Here is the Dockerfile Rudra found. It looks harmless.

```dockerfile
FROM node:22-alpine
WORKDIR /app
COPY . .
RUN npm ci
RUN npm run build
USER 1000
CMD ["node", "dist/server.js"]
```

*The problem: COPY . . sits before npm ci.*

`COPY . .` copies the whole repo. Any change to any file, even a README, changes that layer. Since `npm ci` comes after it, the dependency install runs again on every build. The fix is to copy only the files that decide dependencies first, install, and copy the rest of the code later.

```dockerfile
FROM node:22-alpine
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build
USER 1000
CMD ["node", "dist/server.js"]
```

*Things that change rarely go on top, things that change on every commit go at the bottom. Checked with hadolint.*

Add a `.dockerignore` too, so local folders never enter the build context and never change the `COPY . .` layer by accident.

```plaintext
node_modules
dist
.git
.env
*.log
```

*.dockerignore in the repo root.*

Now change one line in a source file and rebuild. On a laptop with Docker 29 the build output looks like this; your timings will differ.

```bash
docker build -t learnpath-api:dev .
```

```plaintext
 => [1/6] FROM docker.io/library/node:22-alpine                      0.0s
 => CACHED [2/6] WORKDIR /app                                         0.0s
 => CACHED [3/6] COPY package.json package-lock.json ./               0.0s
 => CACHED [4/6] RUN npm ci                                           0.0s
 => [5/6] COPY . .                                                    0.4s
 => [6/6] RUN npm run build                                          38.1s
```

Steps 2 to 4 show `CACHED`. Only the code copy and the build ran. The same ordering idea works in every language.

| Stack | Copy first and install | Then copy the rest |
|---|---|---|
| Node.js | package.json, package-lock.json, then npm ci | COPY . . and npm run build |
| Python | requirements.txt, then pip install -r requirements.txt | COPY . . |
| Java with Maven | pom.xml, then mvn dependency:go-offline | COPY src ./src and mvn package |
| Go | go.mod, go.sum, then go mod download | COPY . . and go build |

---

## 4. Why CI Runners Lose the Cache

On a laptop, BuildKit keeps its cache on the local disk between builds. GitHub hosted runners, GitLab shared runners and most cloud CI agents are fresh virtual machines for every job. When the job ends, the machine and its cache are destroyed. So the next build starts with an empty cache, and every step runs as if for the first time.

That was Rudra's 9 minutes. The Dockerfile order was one problem, and the empty runner was the other. To fix the second, the cache has to live somewhere outside the runner. BuildKit can export it after a build and import it before the next one. These are the common places to keep it.

| Cache backend | Where it is stored | Good for | Watch out for |
|---|---|---|---|
| type=gha | GitHub Actions cache service | GitHub hosted runners | Repository cache storage is limited, older entries get evicted |
| type=registry | A separate tag in your registry, such as ECR or GHCR | Any CI system, shared across runners | ECR needs image-manifest=true and oci-mediatypes=true |
| type=inline | Metadata inside the pushed image itself | Simple setups | Only supports mode=min, so earlier stages are not cached |
| type=local | A folder on disk | Self hosted runners with persistent disks | You must clean it up yourself |
| type=s3 | An S3 bucket | AWS heavy teams with many runners | Still marked experimental, needs bucket access |

Exporting needs a BuildKit builder that supports these exporters. In GitHub Actions, `docker/setup-buildx-action` creates one using the docker-container driver.

---

## 5. Cache in GitHub Actions

This is the workflow Rudra ended up with. It logs in to ECR with OIDC, so there are no long lived AWS keys in GitHub secrets.

```yaml
name: api-image
on:
  push:
    branches: [main]
jobs:
  build:
    runs-on: ubuntu-latest
    permissions:
      contents: read
      id-token: write
    steps:
      - uses: actions/checkout@v5
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/gha-ecr-push
          aws-region: ap-south-1
      - id: ecr
        uses: aws-actions/amazon-ecr-login@v2
      - uses: docker/setup-buildx-action@v3
      - uses: docker/build-push-action@v6
        with:
          context: .
          push: true
          tags: ${{ steps.ecr.outputs.registry }}/learnpath-api:${{ github.sha }}
          cache-from: type=gha
          cache-to: type=gha,mode=max
```

*Checked with actionlint and yamllint.*

- **cache-from: type=gha:** before building, pull previously saved layers from the GitHub Actions cache.
- **cache-to: type=gha,mode=max:** after building, save layers back. `mode=max` saves layers of every stage, including build stages of a multi-stage Dockerfile.
- **mode=min:** the default, which saves only layers that end up in the final image. It is smaller but misses build stages, often where the slow steps are.
- **Scope:** if one repo builds several images, give each its own scope, like `type=gha,scope=api`, so they do not overwrite each other.

![Pipeline in two rows. First row from left to right: a fresh runner with no local layers. Import cache with cache-from gha, highlighted in yellow. Build, where old unchanged steps show CACHED. Second row: export cache with cache-to mode=max, highlighted in yellow. Push image to ECR, tagged with the commit SHA, in black as the final outcome.](../images/ci-cd-docker-layer-caching/1796024605313-155214214.png)

*The cache travels with the repo, not with the runner.*

---

## 6. Registry Cache and Cache Mounts

#### Registry cache for any CI system

GitLab, Jenkins and Azure Pipelines have no `type=gha`. A registry cache works everywhere because every pipeline can already reach the registry. This script runs in a GitLab job, where `CI_COMMIT_SHORT_SHA` is a built in variable.

```bash
#!/usr/bin/env bash
set -euo pipefail
REPO="123456789012.dkr.ecr.ap-south-1.amazonaws.com/learnpath-api"
docker buildx build \
  --cache-from "type=registry,ref=${REPO}:buildcache" \
  --cache-to "type=registry,ref=${REPO}:buildcache,mode=max,image-manifest=true,oci-mediatypes=true" \
  -t "${REPO}:${CI_COMMIT_SHORT_SHA}" \
  --push .
```

*Cache lives in a separate buildcache tag, next to the real image tags. Checked with shellcheck.*

#### Cache mounts for package managers

Layer caching is all or nothing. If `package-lock.json` changes by one line, `npm ci` downloads all 1,100 packages again. A BuildKit cache mount keeps the npm download cache between builds, so only the new packages come from the internet.

```dockerfile
FROM node:22-alpine
WORKDIR /app
COPY package.json package-lock.json ./
RUN --mount=type=cache,target=/root/.npm npm ci
COPY . .
RUN npm run build
USER 1000
CMD ["node", "dist/server.js"]
```

*The /root/.npm folder is kept by BuildKit and never becomes part of the image.*

One catch: cache mounts live in the builder's local storage and are not included in `--cache-to` exports. On a throwaway runner they help little unless you persist that storage. On self hosted runners with persistent disks, they help a lot.

---

## 7. Rudra's Pipeline, Fixed Properly

1. **Measure:** note how long each Dockerfile step takes from the build log over a week of runs.
2. **Reorder:** copy `package.json` and `package-lock.json` first, run `npm ci`, then copy the code.
3. **Ignore noise:** add a `.dockerignore` for `node_modules`, `.git`, `dist` and `.env`.
4. **Persist the cache:** add `docker/setup-buildx-action` and `cache-from` plus `cache-to: type=gha,mode=max`.
5. **Refresh weekly:** a scheduled workflow builds with `no-cache: true` and `pull: true` every Sunday, so base images and packages get security updates.
6. **Compare:** check the new numbers and share them with the team.

Builds that only touched code dropped from 9 minutes to about 2 minutes 10 seconds. Builds that changed dependencies took around 5 minutes, still faster than before. The GitHub Actions bill fell by more than half the next month, and nobody mentioned waiting for the pipeline in standup again.

> 💡 **What changed**
> 
> Rudra did not buy faster runners. The Dockerfile now puts slow, rarely changing steps first, and the cache now lives outside the runner, so each build only does the work that is actually new.

---

## 8. Common Myths

**✅ Pros**

- Reality: Docker compares file content for COPY, so touching a file without changing it keeps the cache.
- Reality: a stale RUN apt-get update layer can hide security fixes, so schedule fresh builds.
- Reality: hosted CI runners start empty, so the cache must be exported and imported.
- Reality: mode=max often matters most, because slow steps usually sit in build stages.

**❌ Cons**

- Myth: any change to a file's timestamp breaks the cache.
- Myth: a cached layer is always safe to reuse forever.
- Myth: CI keeps the Docker cache between jobs automatically.
- Myth: the default cache mode saves every layer you build.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| COPY . . before installing dependencies | Every code change reinstalls all packages | Copy the lock file first, install, then copy the code |
| No .dockerignore | node_modules or .git changes break the cache and bloat the context | Ignore local build output, git data and secrets |
| Putting a changing value early, like ARG BUILD_DATE | Every step after it misses the cache | Use changing args only in the last steps |
| Expecting cache on hosted runners with no setup | Each job builds from zero | Use cache-from and cache-to with gha or registry |
| Never building without cache | Old base images and packages stay in production | Run a scheduled build with --no-cache and --pull |

---

## 10. Interview Questions on This Topic

Expect this right after Dockerfile basics, often phrased as "our Docker builds are slow, what would you do?"

| Question | What a strong answer includes |
|---|---|
| How does Docker layer caching work? | Each step is cached; a hit needs the same parent, same instruction and same files; one miss rebuilds everything after |
| Why order instructions carefully? | Rarely changing steps first, so code changes do not reinstall dependencies |
| Why are CI builds slower than local ones? | Ephemeral runners start empty; export and import cache with gha or registry |
| mode=min vs mode=max? | min caches only final image layers; max caches every stage, including builders |
| Can caching cause problems? | Stale apt or package layers; fix with scheduled --no-cache --pull builds |

#### A weak answer and a strong one

> Docker caches layers so builds are faster. I would use the cache to speed things up.

> Each Dockerfile step is cached, and a step is reused only if its parent, instruction and copied files are unchanged. The first miss forces every later step to rerun, so I copy lock files and install dependencies before copying code, and use a .dockerignore. Hosted runners start empty, so I export the cache with cache-to type=gha or a registry buildcache tag in mode=max. On our Node API that took builds from 9 minutes to about 2.

The strong answer explains the rule, the Dockerfile fix and the CI fix, and backs it with a number.

---

## 11. Try This Today

This takes about 30 minutes on Docker Desktop or any Linux machine, and a free GitHub account.

- **Make a tiny app:** run `npm init -y` and `npm install express`, and add a small `server.js`.
- **Break the cache:** write a Dockerfile with `COPY . .` before `npm ci`. Build twice, edit `server.js`, build again and watch `npm ci` rerun.
- **Fix the order:** copy the package files first and repeat. Look for `CACHED` on the install step.
- **Add CI cache:** push to a public GitHub repo, add a workflow with `build-push-action` and `type=gha`, run it twice and compare the build step times.
- **Check the cache:** open the repo's Actions tab and look under Caches to see the stored entries.

---

## 12. Key Takeaways

- Docker reuses a step only when its parent layer, instruction and copied files are unchanged.
- The first cache miss forces every step after it to run again, so order matters.
- Copy lock files and install dependencies before copying the rest of the code, and use a .dockerignore.
- Hosted CI runners start empty, so export and import the cache with type=gha or a registry cache, using mode=max.
- Cached layers can go stale, so schedule builds with --no-cache and --pull.
- Next up is **Image Scanning**, which shows how to find known vulnerabilities in your images before they reach production and how to fail a pipeline on them.
