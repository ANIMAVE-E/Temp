# Build Optimization

*Docker › Docker Performance*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-build-optimization

Saanvi was a platform engineer at a billing software company in Hyderabad. Twenty five developers pushed about 60 pull requests a day, and every one of them built the same Docker image in GitHub Actions: a Python API with a small React dashboard baked in. Each build took 11 minutes. A developer who fixed one typo in a log message still waited 11 minutes for a green tick.

Saanvi timed every step for a week. Sending the build context took 40 seconds because it included the `.git` folder and 900 MB of test fixtures. Reinstalling 140 Python packages took 6 minutes, on every single build, even when `requirements.txt` had not changed in a month. The dashboard build ran after the Python install, never alongside it. About 660 runner minutes a day were going into work that had already been done.

None of this needed new tools. It needed the Dockerfile to work with the build cache instead of against it. This lesson walks through exactly what Saanvi changed.

![Map of this topic. A black header node reads Build Optimization and points to six parts in a dashed box. Top row: how the cache works, BuildKit cache keys; instruction order, slow steps first; build context and .dockerignore. Bottom row: cache mounts that keep pip and npm caches; parallel stages in multi stage builds; and a shared CI cache through a registry and GitHub Actions.](../images/docker-build-optimization/1796028366042-823532339.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Build Optimization Means

> 💡 **In one line**
> 
> Build optimization is shaping your Dockerfile, build context and CI setup so that BuildKit reuses as much earlier work as possible, runs independent work in parallel and sends as little data as it needs, which makes builds fast and repeatable.

This is a different problem from image size. A small image can still take 10 minutes to build, and a big image can build in 20 seconds if the cache is used well. Here the goal is **build time**, mostly for the build you run most often: the one where only your application code changed.

Since Docker Engine 23.0, **BuildKit** is the default builder on Linux, and Docker Desktop has used it for longer. BuildKit builds a graph of your Dockerfile, skips stages you do not need, runs independent stages in parallel and supports cache mounts and remote caches. Everything below assumes BuildKit.

---

## 2. How BuildKit Decides What to Rebuild

Each instruction produces a layer, and each layer has a cache key. For `RUN` the key comes from the parent layer and the command text. For `COPY` and `ADD` it also includes a checksum of the files being copied. File timestamps do not count, only content.

![Cache decision loop from top to bottom. Take the next instruction such as COPY, RUN or ADD. A yellow decision asks whether the cache key matches, based on the parent layer, the command and file checksums. If yes, the step is CACHED and the old layer is reused, then the loop moves to the next instruction. If no, the instruction runs and a new layer is built, and in black: every later step rebuilds because the chain is broken.](../images/docker-build-optimization/1796028367130-375568900.png)

*One cache miss invalidates every instruction after it in that stage.*

That last box is the rule that matters. If the fourth instruction misses, instructions five, six and seven run again even if nothing about them changed. So the order of your instructions decides how much work every build repeats.

---

## 3. Order Instructions and Shrink the Context

Here is roughly what Saanvi's original Dockerfile looked like.

```dockerfile
FROM python:3.12-slim
WORKDIR /app
COPY . .
RUN pip install -r requirements.txt
EXPOSE 8000
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
```

*Before: COPY . . comes first, so any code change invalidates the pip install.*

`COPY . .` copies the whole project. Change one line in any file and its checksum changes, so the next step, the 6 minute `pip install`, misses the cache every time. The fix is to copy only the dependency file first, install, and copy the code last.

```dockerfile
FROM python:3.12-slim AS builder
WORKDIR /app
COPY requirements.txt .
RUN --mount=type=cache,target=/root/.cache/pip \
    pip install --prefix=/install -r requirements.txt

FROM python:3.12-slim
WORKDIR /app
COPY --from=builder /install /usr/local
COPY app/ ./app/
USER 65534
EXPOSE 8000
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
```

*After: dependencies install only when requirements.txt changes, and the code is copied last. This file passes hadolint.*

#### Send less with .dockerignore

Before any instruction runs, the client sends the **build context** to the builder. Everything in the folder goes, unless `.dockerignore` excludes it. A big context is slow to send and also makes `COPY . .` miss the cache when unrelated files change.

```plaintext
.git
**/__pycache__
*.pyc
node_modules
web/node_modules
tests/fixtures
.env
*.log
dist
```

*.dockerignore at the root of the build context.*

The build log tells you the context size. These two lines are from Saanvi's CI runner before and after adding the file.

```plaintext
#5 [internal] load build context
#5 transferring context: 1.21GB 38.4s done

#5 [internal] load build context
#5 transferring context: 2.84MB 0.1s done
```

> **Note**
> 
> A .dockerignore also keeps secrets out of images. A .env file copied by COPY . . stays in that layer even if a later RUN deletes it.

---

## 4. Cache Mounts for Package Managers

Good ordering helps when dependencies have not changed. But when someone adds one package to `requirements.txt`, the install layer misses and pip downloads all 140 packages again. A **cache mount** fixes that.

`RUN --mount=type=cache,target=/root/.cache/pip` mounts a persistent folder during that one step. pip finds its download and wheel cache from the last build, so only the new package is downloaded. The cache is never part of the image and never adds to its size. It lives in the builder on that machine.

| Package manager | Cache mount target | Install command |
|---|---|---|
| pip | /root/.cache/pip | pip install -r requirements.txt |
| npm | /root/.npm | npm ci |
| Go modules | /go/pkg/mod and /root/.cache/go-build | go build ./... |
| Maven | /root/.m2 | mvn -B package |
| apt | /var/cache/apt and /var/lib/apt | apt-get install (add sharing=locked) |

Use the cache directory of the user the step runs as. If your step runs as a non root user, the path is under that user's home, not `/root`.

---

## 5. Parallel Stages in Multi Stage Builds

BuildKit reads the whole Dockerfile as a graph. Stages that do not depend on each other run at the same time, and stages the target does not need are skipped. The old builder did neither.

```dockerfile
FROM node:22-alpine AS web
WORKDIR /web
COPY web/package.json web/package-lock.json ./
RUN --mount=type=cache,target=/root/.npm npm ci
COPY web/ .
RUN npm run build

FROM python:3.12-slim AS deps
WORKDIR /app
COPY requirements.txt .
RUN --mount=type=cache,target=/root/.cache/pip \
    pip install --prefix=/install -r requirements.txt

FROM python:3.12-slim
WORKDIR /app
COPY --from=deps /install /usr/local
COPY --from=web /web/dist ./app/static
COPY app/ ./app/
USER 65534
EXPOSE 8000
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
```

*The web and deps stages never reference each other, so BuildKit builds them in parallel.*

![Parallel stages. A black docker build node, whose target is the final stage, points to three stages side by side: the web stage running npm ci and npm run build, the deps stage running pip install, and, with a dotted arrow, a grey test stage that is not needed and is skipped. Arrows from the web stage and the deps stage both go to the yellow final stage, which copies the dist folder and site packages. The final stage leads to a black box: a small runtime image ready to push.](../images/docker-build-optimization/1796028367856-352058161.png)

*The final stage waits only for the slower of its two parents, not for both one after the other.*

For Saanvi this alone saved about 3 minutes on a cold build, because the 3 minute dashboard build now overlapped the Python install. To check what really ran in parallel, build with `--progress=plain` and look at the step timings.

---

## 6. Sharing the Cache Across CI Runners

Everything so far works great on a laptop. A GitHub hosted runner, though, is a fresh machine for every job, so its local cache is empty every time. The fix is to export the cache somewhere the next runner can read it.

| Cache backend | Where it lives | Good fit |
|---|---|---|
| inline | Inside the pushed image itself, min mode only | Simple setups, final stage only |
| registry | A separate cache image in your registry | Any CI, supports mode=max for all stages |
| gha | The GitHub Actions cache service | GitHub Actions without a registry login on PRs |
| local | A folder on disk | Self hosted runners with a persistent disk |
| s3 and azblob | An S3 bucket or Azure Blob container | Large caches on AWS or Azure |

The default `docker` driver cannot export most of these unless the containerd image store is turned on, so create a `docker-container` builder first. `mode=max` exports layers from every stage, not only the final one, which is what makes the `web` and `deps` stages reusable.

```bash
docker buildx create --name ci --driver docker-container --use
docker buildx build \
  --cache-from type=registry,ref=ghcr.io/acme/billing-api:buildcache \
  --cache-to type=registry,ref=ghcr.io/acme/billing-api:buildcache,mode=max \
  -t ghcr.io/acme/billing-api:1.8.0 --push .
```

#### The GitHub Actions version

```yaml
name: build
on:
  pull_request:
  push:
    branches: [main]
permissions:
  contents: read
  packages: write
jobs:
  image:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
      - uses: docker/setup-buildx-action@v3
      - uses: docker/login-action@v3
        if: github.event_name == 'push'
        with:
          registry: ghcr.io
          username: ${{ github.actor }}
          password: ${{ secrets.GITHUB_TOKEN }}
      - uses: docker/build-push-action@v6
        with:
          context: .
          push: ${{ github.event_name == 'push' }}
          tags: ghcr.io/${{ github.repository }}:${{ github.sha }}
          cache-from: type=gha
          cache-to: type=gha,mode=max
```

*.github/workflows/build.yml. Pull requests build with the shared cache, and only pushes to main log in and push. It passes actionlint.*

Two limits to know. Cache mounts from section 4 stay inside the builder, so on fresh runners they start empty; the exported layer cache is what saves the time. And the GitHub Actions cache has a size limit per repository, so old entries are evicted when it fills up.

---

## 7. Saanvi's Pipeline, Replayed

1. **Measure first:** built once with `--progress=plain` and wrote down the time of every step.
2. **Shrink the context:** added `.dockerignore`, and context transfer fell from 38 seconds to under one.
3. **Reorder:** copied `requirements.txt` and `package-lock.json` before the code.
4. **Add cache mounts:** pip and npm keep their download caches between local builds.
5. **Split stages:** the dashboard and the Python install became parallel stages.
6. **Share the cache:** switched CI to `docker/build-push-action` with `type=gha,mode=max`.

This is what a typical pull request build log looked like afterwards, when only application code changed.

```plaintext
#9 [deps 4/4] RUN --mount=type=cache,target=/root/.cache/pip     pip install --prefix=/install -r requirements.txt
#9 CACHED
#12 [web 6/6] RUN npm run build
#12 CACHED
#13 [stage-2 3/5] COPY --from=deps /install /usr/local
#13 CACHED
#15 [stage-2 5/5] COPY app/ ./app/
#15 DONE 0.1s
```

> 💡 **What changed**
> 
> The code and the tests did not change. The typo fix that used to cost 11 minutes now finished in 1 minute 50 seconds, most of it checkout and pushing. A build that touched requirements.txt took about 4 minutes. Developers stopped switching tabs while waiting, and runner minutes dropped by more than 70%.

---

## 8. Common Myths

**✅ Pros**

- Reality: build time and image size are separate problems with separate fixes.
- Reality: BuildKit is already the default builder in current Docker Engine.
- Reality: cache mounts never end up inside the image.
- Reality: a fresh CI runner has an empty cache unless you export one.

**❌ Cons**

- Myth: a smaller image always builds faster.
- Myth: you must set DOCKER_BUILDKIT=1 to get BuildKit on a modern install.
- Myth: cache mounts make the final image bigger.
- Myth: Docker layer caching just works on GitHub hosted runners.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| COPY . . before installing dependencies | Every code change reinstalls every package | Copy the lock file, install, then copy the code |
| No .dockerignore | Huge context uploads and cache misses from .git changes | Exclude .git, node_modules, fixtures and secrets |
| pip install with no cache mount | One new package downloads everything again | Use RUN --mount=type=cache for the package cache |
| cache-to without mode=max | Only final stage layers are saved, builder stages rebuild | Use mode=max for multi stage builds |
| Changing a build arg on every build early on | Everything after the ARG misses the cache | Declare changing args as late as possible |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why does my Docker build reinstall packages every time? | Cache keys, COPY . . before install, one miss invalidates the rest |
| What is a cache mount? | RUN --mount=type=cache keeps a package cache across builds and is not in the image |
| How do you get caching on ephemeral CI runners? | Export cache to registry, gha or s3 with buildx, mode=max |
| What does BuildKit do better than the legacy builder? | Graph based, parallel stages, skips unused stages, cache mounts, secrets |
| How do you find the slow step? | --progress=plain timings and checking which steps show CACHED |

#### A weak answer and a strong one

> I make builds faster by using a smaller base image like Alpine.

> I first measure each step with --progress=plain. Then I order the Dockerfile so dependency files are copied and installed before the code, add a .dockerignore, and use cache mounts for pip or npm. Independent stages run in parallel under BuildKit. On CI I export the layer cache with buildx to the GitHub Actions cache in mode=max. That took our PR builds from 11 minutes to under 2.

The weak answer confuses image size with build time. The strong one starts from measurement, explains the cache rule, covers CI and ends with a number.

---

## 11. Try This Today

You need Docker Desktop or Docker Engine and any small Python or Node project. It takes about 30 minutes and costs nothing.

- **Baseline:** write a Dockerfile with `COPY . .` before the install, build it, change one line of code, and time the second build with `time docker build -t demo .`.
- **Reorder:** copy only the dependency file first, rebuild twice, and compare the time after a one line code change.
- **Add a cache mount:** add `--mount=type=cache` to the install step, add one package, and see that only that package downloads.
- **Inspect the cache:** run `docker system df` to see how much space the build cache uses, and `docker builder prune` to clear it.
- **Bonus:** push the workflow from section 6 to a free public GitHub repository and compare the first and second run times.

---

## 12. Key Takeaways

- Build time and image size are separate problems; this topic is about build time.
- One cache miss rebuilds every later step, so copy dependency files and install before copying code.
- A .dockerignore shrinks the context, avoids pointless cache misses and keeps secrets out.
- Cache mounts keep pip, npm and other package caches between builds without touching the image.
- BuildKit runs independent stages in parallel; on CI, export the cache with buildx and mode=max.
- Next up is **Namespaces**, which opens up the Linux kernel feature that makes a container feel like its own machine.
