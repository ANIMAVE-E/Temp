# Image Caching

*Docker › Docker Images*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-image-caching

Inaya joined a health tech startup in Pune that sells appointment software to around 1,200 clinics. The product is a Node.js API with a React dashboard, built into one Docker image on GitHub Actions. On the first day Inaya noticed something the developers had stopped complaining about: every push took 14 minutes to build. With about 60 pushes a day, the team was spending over 800 runner minutes daily just waiting for `npm ci` to download the same 1.1 GB of packages again and again.

A developer would fix a typo in a README, push, and wait 14 minutes for a green tick. Hotfixes were worse. During one payment bug the fix was a single line, yet the image took a quarter of an hour to build while clinics could not collect fees. Inaya opened the Dockerfile and saw the problem in the third line: `COPY . .` came before `npm ci`. Any change to any file threw away the dependency layer. And because every GitHub runner is a fresh VM, there was no cache to reuse anyway.

Fixing it took one afternoon and cut the build to under 3 minutes. This lesson shows how.

![Map of this topic. A black header node named Image Caching points to six parts. The cache key, how a hit is decided. Cache mounts, keep npm and pip warm. Instruction order, slow steps first. Cache in CI, registry and gha backends. Busting and cleaning, no-cache, pull and prune. And interview questions, what they really ask.](../images/docker-image-caching/1796022470842-745412485.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Image Caching Actually Is

> 💡 **In one line**
> 
> Image caching is Docker reusing the result of a build step from an earlier build when nothing that step depends on has changed, so only the changed steps and everything after them run again.

Every instruction in a Dockerfile, such as `RUN`, `COPY` or `WORKDIR`, produces a step result. Steps that change files produce a layer. Docker stores these results in its **build cache**. On the next build it walks the Dockerfile from the top and asks a simple question at each step: have I already built exactly this, on top of exactly the same parent? If yes, it reuses the stored result in milliseconds. If no, it runs the step for real.

Since Docker Engine 23.0, every `docker build` uses **BuildKit**, the modern build engine. It can skip unused stages, run independent stages in parallel and export its cache so other machines can use it.

> The cache is a chain. Once one link breaks, every link after it breaks too.

---

## 2. How Docker Decides: The Cache Key

For each step, BuildKit computes a cache key from three things. If all three match an earlier build, it is a cache hit.

![Decision flow for one build step. The next instruction, for example COPY package.json, goes to check 1: is the parent layer the same? If yes, check 2: is the instruction text exactly the same? If yes, check 3: for COPY and ADD, do the copied files have the same checksums? If yes, a black node says cache hit, reuse the stored layer. A no at any of the three checks leads to a grey node: cache miss, rebuild this step and every later step.](../images/docker-image-caching/1796022471593-400490114.png)

*Three checks, in order. A no at any of them is a miss for this step and every step below it.*

- **The parent:** the result of the step above. If the base image or any earlier step changed, this step misses.
- **The instruction text:** `RUN npm ci` and `RUN npm ci --omit=dev` are different keys. Even an extra space counts.
- **File checksums for COPY and ADD:** BuildKit hashes the contents of the copied files. File modification times do not matter, contents do.

Notice what is *not* checked. For a `RUN` step Docker only compares the command text. It does not know that `apt-get update` would fetch newer package lists today, or that `curl` would download a newer file. If the text matches, the old result is reused. Build arguments are the one extra input: a `RUN` step after an `ARG` sees that value as an environment variable, so changing the value causes a miss.

#### Seeing hits and misses

```bash
docker build -t clinic-api:dev .
```

*Run a build twice. The second time, look for the word CACHED.*

On Docker Engine 27 in a terminal, a rebuild after editing one source file looks like this; your timings will differ.

```plaintext
[+] Building 24.6s (11/11) FINISHED                         docker:default
 => [internal] load build definition from Dockerfile                  0.0s
 => [internal] load metadata for docker.io/library/node:24-alpine     1.2s
 => [internal] load .dockerignore                                     0.0s
 => [1/6] FROM docker.io/library/node:24-alpine@sha256:4f6c...        0.0s
 => [internal] load build context                                     0.1s
 => CACHED [2/6] WORKDIR /app                                         0.0s
 => CACHED [3/6] COPY package.json package-lock.json ./               0.0s
 => CACHED [4/6] RUN --mount=type=cache,target=/root/.npm npm ci      0.0s
 => [5/6] COPY . .                                                    0.3s
 => [6/6] RUN npm run build                                          21.4s
 => exporting to image                                                1.4s
```

Steps 2 to 4 were reused. Step 5 missed because a source file changed, so step 6 ran too, even though its text did not change. Add `--progress=plain` for the full log of each step.

---

## 3. Order Instructions So the Cache Survives

The single biggest win is putting things that change rarely at the top and things that change often at the bottom. Here is the Dockerfile Inaya found.

```dockerfile
FROM node:24-alpine
WORKDIR /app
COPY . .
RUN npm ci
RUN npm run build
CMD ["node", "dist/server.js"]
```

*Before: any file change breaks the cache at COPY . . and forces npm ci to run again.*

And here is the fixed version.

```dockerfile
FROM node:24-alpine
WORKDIR /app
COPY package.json package-lock.json ./
RUN --mount=type=cache,target=/root/.npm npm ci
COPY . .
RUN npm run build
USER node
CMD ["node", "dist/server.js"]
```

*After: dependencies install from the two manifest files only, so code changes no longer touch that layer.*

- **COPY package.json package-lock.json ./:** copies only the dependency manifests. Their checksums change only when someone adds or upgrades a package.
- **RUN npm ci:** now sits on top of that small copy, so it stays cached through normal code changes.
- **COPY . .:** copies the rest of the source. This step misses on most pushes, and that is fine, because it is fast.
- **RUN npm run build:** runs after every code change, as it should.

The same pattern works in every language: `requirements.txt` before `pip install`, `go.mod` and `go.sum` before `go mod download`, `pom.xml` before `mvn dependency:go-offline`.

#### Keep junk out of the build context with .dockerignore

`COPY . .` hashes everything in the context. If a local `node_modules`, a `.git` folder or a log file changes, the step misses even though the app did not change. A `.dockerignore` file next to the Dockerfile fixes that.

```plaintext
node_modules
.git
dist
*.log
.env
coverage
```

*.dockerignore: these paths never reach the builder, so they never affect checksums. Keeping .env out also stops secrets leaking into layers.*

---

## 4. BuildKit Cache Mounts

Layer caching is all or nothing. When `package-lock.json` changes because one package was upgraded, the `npm ci` layer misses and every package downloads again. A **cache mount** fixes this. It gives a `RUN` step a folder that persists between builds on the same builder but never ends up inside the image.

```dockerfile
RUN --mount=type=cache,target=/root/.npm npm ci
RUN --mount=type=cache,target=/root/.cache/pip pip install -r requirements.txt
RUN --mount=type=cache,target=/root/.cache/go-build go build -o /out/server .
```

*npm, pip and Go keep their download or build caches in these folders when running as root.*

With the mount in place, a lock file change still reruns `npm ci`, but npm finds most packages already in `/root/.npm` and only fetches the one that changed.

> **Note**
> 
> Cache mounts live on the builder machine. On a fresh CI runner the mount starts empty, so in CI the bigger win comes from exporting the layer cache, covered next.

---

## 5. Sharing the Cache in CI

Inaya's second problem was that every GitHub Actions job starts on a brand new VM with an empty cache. BuildKit can export its cache to a store with `--cache-to` and read it back with `--cache-from`.

![Two rows. Row one: runner 1 does a full build in 14 minutes, then cache-to saves the layers to a cache store, which is a registry or the gha cache. Row two: runner 2, a fresh VM, reads the store with cache-from, then only the changed steps run, the copy and the build, and finally a black node says image pushed in under 3 minutes.](../images/docker-image-caching/1796022472314-306847880.png)

*The cache store is the bridge between runners that never share a disk.*

```yaml
name: build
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
          tags: ghcr.io/${{ github.repository }}:${{ github.sha }}
          cache-from: type=gha
          cache-to: type=gha,mode=max
```

*.github/workflows/build.yml: setup-buildx-action creates a builder that can export cache, and type=gha stores it in the GitHub Actions cache.*

`mode=max` exports the cache for every step, including intermediate stages. The default `mode=min` only exports the layers of the final image, which is smaller but misses more. Outside GitHub, the registry backend works with any CI:

```bash
docker buildx build \
  --cache-from type=registry,ref=ghcr.io/acme/clinic-api:buildcache \
  --cache-to type=registry,ref=ghcr.io/acme/clinic-api:buildcache,mode=max \
  -t ghcr.io/acme/clinic-api:1.8.0 --push .
```

*The cache is stored as a separate tag next to the image.*

| Cache backend | Where it lives | Good for | Watch out for |
|---|---|---|---|
| Local layer cache | The builder's own disk | Laptops and long lived build servers | Gone on every fresh CI runner |
| inline | Metadata inside the pushed image | Simple setups with one image | Only min mode, no intermediate stages |
| registry | A separate tag in your registry | Any CI, GitLab, Jenkins, Azure Pipelines | Needs registry write access |
| gha | GitHub Actions cache service | GitHub Actions workflows | Repository cache size limit, old entries evicted |
| local (type=local) | A folder you choose | CI systems that persist a cache folder | You manage the folder yourself |
| Cache mount | Builder disk, outside layers | Package manager downloads | Empty on a fresh runner |

> **Note**
> 
> The classic docker driver can only export inline cache. Registry, gha and local exports need a builder made with `docker buildx create --driver docker-container --use`, which setup-buildx-action does for you in GitHub Actions.

---

## 6. Busting and Cleaning the Cache

Sometimes a cache hit is the bug. The classic case is splitting package installs.

```dockerfile
RUN apt-get update && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/*
```

*Keep update and install in one RUN. A separate RUN apt-get update line stays cached for months and later installs use stale package lists.*

When you need a fresh build on purpose, use these flags.

```bash
docker build --pull -t clinic-api:dev .
docker build --no-cache -t clinic-api:dev .
docker system df
docker builder prune --filter until=72h -f
```

*--pull checks for a newer base image, --no-cache ignores the cache for every step, and builder prune deletes cache entries older than 72 hours.*

On a busy build server, `docker system df` often shows the build cache as the biggest item. The output looks like this; your sizes will differ.

```plaintext
TYPE            TOTAL     ACTIVE    SIZE      RECLAIMABLE
Images          14        3         6.42GB    5.11GB (79%)
Containers      3         3         1.2MB     0B (0%)
Local Volumes   4         2         812MB     310MB (38%)
Build Cache     96        0         9.87GB    9.87GB
```

Use `--pull` in release pipelines so base image security fixes reach production. Keep `--no-cache` for debugging.

---

## 7. Inaya's Pipeline, Fixed Properly

1. **Measure first:** ran the build with `--progress=plain` and saw `npm ci` taking 9 of the 14 minutes on every push.
2. **Reorder the Dockerfile:** copied `package.json` and `package-lock.json` before `npm ci`, and the rest of the source after it.
3. **Add .dockerignore:** kept `node_modules`, `.git`, logs and `.env` out of the context.
4. **Add a cache mount:** `RUN --mount=type=cache,target=/root/.npm npm ci` for the days when dependencies do change.
5. **Export the cache in CI:** switched to docker/build-push-action with `cache-from: type=gha` and `cache-to: type=gha,mode=max`.
6. **Keep releases honest:** the nightly release build uses `--pull` so base image patches are never missed.

Normal code pushes now finish in 2 minutes 40 seconds. Daily runner usage dropped from over 800 minutes to about 170, and the next one line hotfix went from commit to image in under 3 minutes.

> 💡 **What changed**
> 
> Inaya did not buy faster runners. The same steps run, just far fewer of them, because Docker can now prove that the expensive ones have nothing new to do.

---

## 8. Common Myths

**✅ Pros**

- Reality: a RUN step is cached by its text, so it will not notice new packages on the internet.
- Reality: a fresh CI runner has no cache unless you export one with cache-to.
- Reality: cache mounts never become part of the image, so they do not add size.
- Reality: one changed step forces every later step to rerun, so order matters a lot.

**❌ Cons**

- Myth: Docker reruns a RUN step when the internet has newer versions.
- Myth: CI builds are cached automatically like builds on your laptop.
- Myth: cache mounts make the final image bigger.
- Myth: a cache miss only affects the step that changed.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| COPY . . before installing dependencies | Every code change reinstalls all packages | Copy manifest files first, install, then copy source |
| No .dockerignore | node_modules or .git changes break the cache and bloat context | Ignore node_modules, .git, logs and .env |
| apt-get update in its own RUN | Stale package lists stay cached for months | Run update and install in one RUN |
| Using --no-cache on every build | Every build is the slowest possible build | Use --pull for fresh bases, --no-cache only to debug |
| Expecting CI to remember the cache | Fresh runners rebuild everything | Export with cache-to and import with cache-from |
| Never pruning a build server | Build cache quietly fills the disk | Schedule docker builder prune with an age filter |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does Docker decide to reuse a layer? | Same parent, same instruction text, same file checksums for COPY and ADD |
| Why copy package.json before the source? | Dependency layer only changes when manifests change, not on every code edit |
| Why are CI builds slow even with a good Dockerfile? | Fresh runners, no local cache; fix with cache-to and cache-from |
| What is a cache mount? | Persistent folder for a RUN step that never enters a layer |
| When would you bypass the cache? | --pull for base patches, --no-cache to debug, and apt update with install |

#### A weak answer and a strong one

> Docker caches layers so builds are faster. If something changes it rebuilds.

> BuildKit reuses a step when the parent, the instruction text and, for COPY or ADD, the file checksums all match. A miss breaks the chain for every later step, so I copy the lock file and install dependencies before copying source. In CI I export the cache with cache-to type=gha or a registry ref, because runners are fresh. On my last project that took builds from 14 minutes to under 3.

---

## 11. Try This Today

You need Docker Desktop or Docker Engine and about 20 minutes. Everything here is free.

- **Create a project:** run `npm init -y` and `npm install express` in a new folder, then add a small `server.js`.
- **Write the bad Dockerfile:** with `COPY . .` before `RUN npm ci`. Build it twice and note the times.
- **Edit server.js and rebuild:** watch `npm ci` run again even though no package changed.
- **Switch to the good order:** copy the manifests first, rebuild, edit `server.js` again and look for `CACHED` on the install step.
- **Check the cache size:** run `docker system df`, then `docker builder prune -f` and run it again.

---

## 12. Key Takeaways

- A step is reused when its parent, its instruction text and its copied file checksums all match.
- One miss forces every later step to rebuild, so put rarely changing steps first.
- Copy dependency manifests before source, and use .dockerignore to keep noise out.
- Cache mounts keep package downloads warm without adding size to the image.
- Fresh CI runners need cache-to and cache-from with the gha or registry backend.
- Next up is **Multi-stage Images (Concept)**, which shows how to keep compilers and build tools out of the image you ship.
