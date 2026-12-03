# Build Cache

*Docker › Docker Build*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-build-cache

Saanvi was the DevOps engineer at a home decor brand in Jaipur that sold online. The storefront API was a Node.js service, and every push to GitHub built a Docker image in GitHub Actions before deploying it. On Saanvi's laptop the same build finished in about 40 seconds. In the pipeline it took 11 minutes, every single time, even when the change was one line in a route file.

With about 45 builds a day, developers spent close to eight hours of waiting time daily just watching a spinner. The team used up its included Actions minutes by the 18th of the month and paid roughly ₹9,000 extra. Stranger still, `docker system df` on Saanvi's laptop showed 42 GB of something called *Build Cache*. The same thing that made laptop builds fast was missing in CI and overflowing at home.

![Map of this topic. A black header node labelled Build Cache points to six parts. What it is, saved step results. Where it lives, inside the builder. Cleaning it up, with df and prune. Cache in CI, with gha and registry. Cache mounts, for warm npm downloads. And Saanvi's pipeline, with 11 minute builds.](../images/docker-build-cache/1796028223372-109496292.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Build Cache Is

> 💡 **In one line**
> 
> The build cache is the store of results from earlier Dockerfile steps that BuildKit keeps inside the builder, so a later build can reuse a step instead of running it again when nothing that step depends on has changed.

Since Docker Engine 23, `docker build` runs on **BuildKit**, and on current versions it is the same thing as `docker buildx build`. Every `RUN`, `COPY` and `ADD` step produces a result, a snapshot of the file system after that step. BuildKit saves each result with a **cache key**. Next time, if the key matches, the saved result is reused in milliseconds.

That is why Saanvi's laptop was fast. The `npm ci` result from weeks ago was still in the local builder. The CI runner was a brand new virtual machine for each job, so its builder started empty and had to do everything from zero.

> The cache does not belong to the Dockerfile or the image. It belongs to the builder that ran the build.

---

## 2. Where the Cache Lives

A builder is the BuildKit instance that executes your build. Where the cache lives depends on which builder you use. List your builders with `docker buildx ls`.

| Builder | Where the cache sits | What it can export |
|---|---|---|
| docker driver (the default) | Inside Docker Engine's data directory, under /var/lib/docker on Linux | Inline cache only, unless the containerd image store is turned on |
| docker-container driver | Inside a BuildKit container that buildx starts for you | registry, local, gha, s3 and azblob cache |
| Remote or cloud builders | On the remote machine, shared by everyone who uses it | Depends on the setup; the cache is already shared |

To see how much space the cache takes on a machine, run `docker system df`. This is the output from Saanvi's MacBook with Docker Desktop; your numbers will differ.

```bash
docker system df
```

*Summary of disk used by images, containers, volumes and build cache.*

```plaintext
TYPE            TOTAL     ACTIVE    SIZE      RECLAIMABLE
Images          23        4         9.84GB    7.12GB (72%)
Containers      4         2         48.2MB    0B (0%)
Local Volumes   9         3         2.31GB    1.06GB (45%)
Build Cache     611       0         42.07GB   42.07GB
```

For a record by record view, `docker buildx du` lists each cache entry with its size and when it was last used. Add `--verbose` to see which step created it.

---

## 3. How a Step Finds Its Cache

For every step, BuildKit builds a key from three things: the result of the step before it, the exact instruction text with its build arguments, and for `COPY` and `ADD`, checksums of the files being copied. If the key is found, the step is a hit. If not, it runs and its new result is stored.

![Flow of a cache lookup from top to bottom. The next build step, a RUN, COPY or ADD, goes to make a cache key from the parent result, the instruction and the files. Then it checks whether the key is in the builder, in local or imported cache. If yes, it is a cache hit, shown in black, the result is reused and the log says CACHED. If no, it is a cache miss, the step runs and the result is stored, and every later step also misses and runs again, shown in grey.](../images/docker-build-cache/1796028224210-519743342.png)

*One miss forces every step after it to run again, which is why step order matters.*

The cascade in the last box is the part that hurts. The next topic, Layer Caching, is all about arranging a Dockerfile so that misses happen as late as possible. Here the focus is the cache itself.

---

## 4. Reading a Build and Controlling the Cache

Here is the storefront Dockerfile Saanvi used. The interesting line is the `RUN` with a cache mount, explained in the next section.

```dockerfile
FROM node:22-alpine
WORKDIR /app
COPY package.json package-lock.json ./
RUN --mount=type=cache,target=/root/.npm npm ci --omit=dev
COPY . .
USER node
EXPOSE 3000
CMD ["node", "server.js"]
```

*Dependencies install before the source code is copied, so code edits do not touch the npm step.*

After changing one route file, a rebuild on the laptop shows which steps were reused. This is BuildKit output on Docker Desktop; digests and timings will differ for you.

```bash
docker build -t storefront-api:dev .
```

```plaintext
[+] Building 2.6s (10/10) FINISHED                                        docker:desktop-linux
 => [internal] load build definition from Dockerfile                                   0.0s
 => => transferring dockerfile: 248B                                                   0.0s
 => [internal] load metadata for docker.io/library/node:22-alpine                      1.1s
 => [internal] load .dockerignore                                                      0.0s
 => => transferring context: 71B                                                       0.0s
 => [1/5] FROM docker.io/library/node:22-alpine@sha256:3219786eaaddc15648ed11104d2087bf5f2b412d0ff4165772397b4700487ba2  0.0s
 => [internal] load build context                                                      0.1s
 => => transferring context: 21.36kB                                                   0.1s
 => CACHED [2/5] WORKDIR /app                                                          0.0s
 => CACHED [3/5] COPY package.json package-lock.json ./                                0.0s
 => CACHED [4/5] RUN --mount=type=cache,target=/root/.npm npm ci --omit=dev            0.0s
 => [5/5] COPY . .                                                                     0.1s
 => exporting to image                                                                 0.8s
 => => exporting layers                                                                0.5s
 => => writing image sha256:44e06021526da0382413a120f565f669ea4c799e1c06789005848b211041379d  0.0s
 => => naming to docker.io/library/storefront-api:dev                                  0.0s
```

Three steps say `CACHED`, and only the final `COPY` ran. A few flags let you control this behaviour when you need to.

| Flag | What it does | When to use it |
|---|---|---|
| --no-cache | Ignores the cache for every step | Proving a clean build works, or a release build you want fully fresh |
| --no-cache-filter deps | Ignores the cache only for the named stage | One stage is stale but the rest is fine |
| --pull | Always checks the registry for a newer base image | Picking up security patches in node:22-alpine |
| --progress=plain | Prints full logs for each step instead of the compact view | Debugging a step or reading CI logs |
| --cache-from / --cache-to | Imports and exports cache from outside the builder | CI runners that start empty |

---

## 5. Cache Mounts for Package Downloads

Normal layer cache is all or nothing. If `package-lock.json` changes by one line, step 4 misses and `npm ci` downloads all 900 packages again. A **cache mount** fixes the download part.

`RUN --mount=type=cache,target=/root/.npm` attaches a folder that BuildKit keeps between builds. npm stores its downloaded package tarballs in `/root/.npm`, so when the step does run again, most packages come from that folder instead of the internet. The mount is not part of the image, so it adds nothing to image size.

- **Python:** `--mount=type=cache,target=/root/.cache/pip` for pip.
- **Go:** `--mount=type=cache,target=/root/.cache/go-build` for compiled packages.
- **Debian and Ubuntu:** `--mount=type=cache,target=/var/cache/apt,sharing=locked` for apt packages.
- **Maven:** `--mount=type=cache,target=/root/.m2` for downloaded jars.

> **Note**
> 
> Cache mounts live in the builder, just like layer cache. On a fresh CI runner they start empty, and the gha and registry backends do not carry them. They help most on laptops and on self hosted runners with a persistent disk.

---

## 6. Cleaning Up the Cache

Build cache grows with every branch, every base image update and every dependency change. Docker Engine runs automatic garbage collection on it, but on a busy laptop or build server it can still reach tens of GB. These are the commands Saanvi used on the laptop.

```bash
docker builder prune --filter until=168h -f
docker system df
```

*Remove cache entries not used in the last 7 days, without asking for confirmation, then check the result.*

```plaintext
TYPE            TOTAL     ACTIVE    SIZE      RECLAIMABLE
Images          23        4         9.84GB    7.12GB (72%)
Containers      4         2         48.2MB    0B (0%)
Local Volumes   9         3         2.31GB    1.06GB (45%)
Build Cache     87        0         4.92GB    4.92GB
```

- **docker builder prune:** removes dangling cache, entries no longer referenced by anything.
- **docker builder prune -a:** removes all unused cache, so the next build starts cold.
- **--filter until=168h:** keeps anything used recently, which is the safest everyday choice.
- **docker system prune:** also touches stopped containers, unused networks and dangling images, so read its warning before you type y.

---

## 7. Taking the Cache to CI

A GitHub hosted runner is thrown away after each job, so its builder cache is gone too. The fix is to **export** the cache at the end of a build and **import** it at the start of the next one.

![Flow of cache in a CI pipeline, in two rows. First row: a fresh CI runner whose builder cache is empty, then import cache with cache-from type=gha, then build, where only changed steps run. Second row: export cache with cache-to and mode=max, then push the image to GHCR, shown in black, with 2 minutes total.](../images/docker-build-cache/1796028224948-761458916.png)

*The cache leaves the runner at the end of each job and comes back at the start of the next.*

This is the workflow Saanvi wrote. `docker/setup-buildx-action` creates a docker-container builder, which is needed for the gha backend.

```yaml
name: build-storefront
on:
  push:
    branches: [main]
jobs:
  image:
    runs-on: ubuntu-24.04
    permissions:
      contents: read
      packages: write
    steps:
      - uses: actions/checkout@v4
      - uses: docker/setup-buildx-action@v3
      - uses: docker/login-action@v3
        with:
          registry: ghcr.io
          username: ${{ github.actor }}
          password: ${{ secrets.GITHUB_TOKEN }}
      - uses: docker/build-push-action@v6
        with:
          context: .
          push: true
          tags: ghcr.io/jaipurdecor/storefront-api:${{ github.sha }}
          cache-from: type=gha
          cache-to: type=gha,mode=max
```

*.github/workflows/build.yml*

`mode=max` exports cache for every step of every stage. The default, `mode=min`, exports only the layers that end up in the final image, which matters a lot once you use multi-stage builds. Outside GitHub Actions, a registry works on any CI system.

```bash
docker buildx create --name ci --driver docker-container --use
docker buildx build \
  --cache-from type=registry,ref=ghcr.io/jaipurdecor/storefront-api:buildcache \
  --cache-to type=registry,ref=ghcr.io/jaipurdecor/storefront-api:buildcache,mode=max \
  -t ghcr.io/jaipurdecor/storefront-api:1.8.0 \
  --push .
```

*The cache is stored as its own artifact under the buildcache tag, separate from the real image.*

| Backend | Example | Good for |
|---|---|---|
| inline | --cache-to type=inline | Simple setups; min mode only, cache rides inside the image |
| registry | type=registry,ref=...:buildcache,mode=max | Any CI system that can push to a registry |
| gha | type=gha,mode=max | GitHub Actions; uses the repository's Actions cache, 10 GB by default |
| local | type=local,dest=/srv/buildcache | Self hosted runners with a persistent disk |
| s3 or azblob | type=s3,region=ap-south-1,bucket=... | Teams that keep build data in AWS S3 or Azure Blob Storage |

#### Saanvi's fix, step by step

1. **Measured first:** CI logs with `--progress=plain` showed `npm ci` taking 7 of the 11 minutes.
2. **Fixed the order:** copied only `package.json` and the lock file before `npm ci`.
3. **Added the cache mount** for `/root/.npm`, which helps laptop and self hosted builds.
4. **Switched CI** to setup-buildx-action and build-push-action with `type=gha,mode=max`.
5. **Cleaned the laptop** with `docker builder prune --filter until=168h`, freeing 37 GB.

> 💡 **What changed**
> 
> Code only builds dropped from 11 minutes to about 2, and builds that change dependencies take about 5. With 45 builds a day the team got back over six hours of waiting time daily, and the extra Actions bill stopped. Nothing in the app changed. The cache simply started travelling with the pipeline.

---

## 8. Common Myths

**✅ Pros**

- Reality: cache belongs to the builder, so a fresh CI runner has none unless you import it.
- Reality: a cache hit is decided by keys, not by time, so old cache is reused if keys match.
- Reality: pruning cache is safe; images and containers are not affected.
- Reality: cache mounts speed up downloads but never end up inside the image.

**❌ Cons**

- Myth: if a build is fast on my laptop, it will be fast in CI too.
- Myth: the cache expires after a day, so stale results are impossible.
- Myth: docker builder prune can break running containers.
- Myth: a cache mount makes the final image bigger.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Adding --no-cache to every CI build | Every build pays the full cost, forever | Use cache, and run a no cache build on a schedule if needed |
| Using type=gha with the default docker driver | The build fails with a cache export not supported error | Add docker/setup-buildx-action before building |
| Exporting with the default mode=min on multi-stage builds | Builder stages are not cached, so they rebuild every time | Use mode=max for registry and gha cache |
| Never pruning a build server | The disk fills and builds fail with no space left on device | Prune with an until filter on a schedule |
| Expecting apt-get update to refresh when cached | Old package lists are reused for weeks | Use --pull and --no-cache on a regular rebuild |

---

## 10. Interview Questions on This Topic

Build speed is a favourite topic because every team has suffered slow pipelines.

| Question | What a strong answer includes |
|---|---|
| What is the Docker build cache? | Saved step results in the BuildKit builder, reused when the cache key matches |
| Why is a build fast locally but slow in CI? | Fresh runners have empty builders; export and import cache |
| What is the difference between mode=min and mode=max? | min exports final image layers only; max exports every step of every stage |
| What is a cache mount? | RUN --mount=type=cache keeps a folder like the npm cache between builds, outside the image |
| How do you free build cache safely? | docker system df to check, docker builder prune with an until filter |

#### A weak answer and a strong one

> Docker caches layers so builds are faster. In CI I would use --cache-from.

> BuildKit stores each step's result in the builder with a key based on the parent step, the instruction and file checksums. CI runners start with an empty builder, so I export cache with cache-to type=gha or a registry tag using mode=max and import it with cache-from. On our pipeline that took code only builds from 11 minutes to about 2.

The strong answer explains why CI is slow, names the exact flags and ends with a measured result.

---

## 11. Try This Today

This takes about 30 minutes with Docker Desktop, Docker Engine on a free tier cloud VM, or a GitHub Codespace on the free monthly quota.

- **Build twice:** create a small Node app with the Dockerfile above, build it, change one source file, build again and count the CACHED steps.
- **Break the cache:** add a dependency with `npm install dayjs`, rebuild and watch step 4 run again.
- **Measure:** run `docker system df` and `docker buildx du` and note the build cache size.
- **Clean:** run `docker builder prune --filter until=24h -f` and check the size again.
- **Go further:** push the app to a public GitHub repository, add the workflow above, and compare the run time of the first and second pipeline runs.

---

## 12. Key Takeaways

- The build cache is a store of step results inside the BuildKit builder, reused when a step's cache key matches.
- One cache miss makes every later step run again.
- docker system df and docker buildx du show the cache; docker builder prune cleans it safely.
- Cache mounts keep package manager downloads between builds without growing the image.
- CI runners start empty, so export and import cache with type=gha or a registry, using mode=max.
- Next up is **Layer Caching**, which shows how image layers are built and how to order a Dockerfile so cache misses happen as late as possible.
