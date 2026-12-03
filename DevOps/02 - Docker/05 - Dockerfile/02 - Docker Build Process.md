# Docker Build Process

*Docker › Dockerfile*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-build-process

Manav was the only DevOps engineer at a logistics startup in Gurugram. The team's route planner service was a Python FastAPI app that used pandas and Google OR Tools to plan delivery routes for 1,800 riders. Every push to GitHub triggered a Docker build in GitHub Actions, and every build took 14 minutes. With about 40 builds a day, developers were spending more time waiting for green ticks than writing code.

The CTO asked a simple question in standup: "The code change was one line. Why does the build take 14 minutes?" Manav opened the build log and saw the answer scrolling past. Every single build downloaded and installed 620 MB of Python packages from scratch, even when `requirements.txt` had not changed in three weeks. To fix it, Manav first had to understand what `docker build` actually does, step by step.

![Map of this topic. At the top is a black header node, Docker Build Process. It points to a dashed box with six parts. What docker build does, from Enter to a tagged image. Client and BuildKit, who does the real work. Reading build output, progress plain step by step. The build cache, when a step says CACHED. Flags that matter, such as no-cache, pull and target. And Manav's CI fix, from 14 minutes to 2.](../images/docker-docker-build-process/1796022606504-273552107.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What docker build Really Does

> 💡 **In one line**
> 
> docker build sends your Dockerfile and build context to a builder called BuildKit, which plans the steps, reuses whatever it has cached, runs the rest in temporary containers, and saves the result as a tagged image.

It feels like one command, but several separate things happen in order. Knowing those stages turns a slow or broken build from a mystery into something you can reason about. Most build problems fall into one of three buckets: the wrong files reached the builder, the cache was not reused, or a step failed inside its temporary container.

---

## 2. The Players: Docker CLI, Buildx and BuildKit

Since Docker Engine 23.0, `docker build` on Linux uses BuildKit by default, and Docker Desktop has used it for even longer. The old builder is deprecated. Three pieces work together.

| Piece | What it is | What it does in a build |
|---|---|---|
| Docker CLI | The docker command on your machine | Reads your flags and talks to the builder |
| Buildx | The CLI plugin behind docker build | Chooses a builder instance and passes options like --platform and cache settings |
| BuildKit | The build engine, inside dockerd or in its own container | Parses the Dockerfile, schedules steps, manages the cache, exports the image |
| Docker daemon (dockerd) | The background service | Hosts the default builder and stores the finished image |

Run `docker buildx ls` to see your builders. On a plain Docker Engine server you will see one called `default` using the `docker` driver. A builder created with `docker buildx create` uses the `docker-container` driver, which unlocks features such as multi platform builds and cache export.

---

## 3. Step by Step: From Enter to a Tagged Image

![Two rows showing the build flow. Top row, left to right: you run docker build. The client sends the Dockerfile and the build context. BuildKit plans an LLB graph, highlighted in yellow. Bottom row, left to right: resolve the base image, pulling it only if missing. Run each step, from cache or by executing it, highlighted in yellow. Finally export and tag, shown in black, with the image ready.](../images/docker-docker-build-process/1796022607285-166760897.png)

*Every docker build follows these six stages, even when most steps come from cache.*

1. **Load the Dockerfile and .dockerignore:** the client reads them first, so ignored files never leave your machine.
2. **Send the build context:** the files under the path you passed, usually `.`, are transferred to BuildKit. BuildKit can skip files the Dockerfile never copies and files it already received in an earlier build.
3. **Plan:** BuildKit converts the Dockerfile into a graph of steps called LLB. Stages that the target does not need are skipped, and independent stages can run in parallel.
4. **Resolve the base image:** it looks up the digest for the FROM tag and pulls layers only if they are not already local.
5. **Execute:** for each step it checks the cache. A hit is reused instantly. A miss runs the command in a temporary container and snapshots the changed files as a new layer.
6. **Export:** the layers and settings are written as an image and given the name from `-t`. With `--push` they go straight to a registry instead.

---

## 4. Reading a Build with --progress=plain

The default output collapses finished steps. When you are debugging, ask for the full log. Here is the improved Dockerfile Manav ended up with, which section 7 explains in detail.

```dockerfile
FROM python:3.13-slim
WORKDIR /app
RUN useradd --create-home appuser
COPY requirements.txt .
RUN --mount=type=cache,target=/root/.cache/pip pip install -r requirements.txt
COPY . .
USER appuser
EXPOSE 8000
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
```

```bash
docker build --progress=plain -t route-planner:dev .
```

*Plain progress prints every step with its number, status and time.*

This is a rebuild after changing one line of `main.py` on an Ubuntu server running Docker Engine. The exact export lines vary with the Docker version and image store, and your hashes and times will differ.

```plaintext
#0 building with "default" instance using docker driver

#1 [internal] load build definition from Dockerfile
#1 transferring dockerfile: 341B done
#1 DONE 0.0s

#2 [internal] load metadata for docker.io/library/python:3.13-slim
#2 DONE 1.1s

#3 [internal] load .dockerignore
#3 transferring context: 87B done
#3 DONE 0.0s

#4 [1/6] FROM docker.io/library/python:3.13-slim@sha256:9b8e41c2…
#4 DONE 0.0s

#5 [internal] load build context
#5 transferring context: 6.42kB done
#5 DONE 0.0s

#6 [2/6] WORKDIR /app
#6 CACHED

#7 [3/6] RUN useradd --create-home appuser
#7 CACHED

#8 [4/6] COPY requirements.txt .
#8 CACHED

#9 [5/6] RUN --mount=type=cache,target=/root/.cache/pip pip install -r requirements.txt
#9 CACHED

#10 [6/6] COPY . .
#10 DONE 0.1s

#11 exporting to image
#11 exporting layers 0.1s done
#11 naming to docker.io/library/route-planner:dev done
#11 DONE 0.2s
```

- **#1 to #3:** BuildKit reads the Dockerfile, checks the base image metadata and loads .dockerignore.
- **#5 load build context:** only 6.42 kB moved, because BuildKit already had the unchanged files.
- **CACHED:** the step was reused without running anything. Steps 2 to 5 cost zero seconds.
- **DONE 0.1s:** COPY . . ran again because `main.py` changed, and it was the only real work.

---

## 5. How the Build Cache Decides

For each instruction, BuildKit asks a few questions in order. One "no" anywhere means that step and every step after it are rebuilt.

![Decision flow for the build cache, top to bottom. Start with the next instruction in the Dockerfile. First check, in yellow: was the parent step reused, meaning everything above is cached? If no, go to Rebuild, shown in grey, which rebuilds this step and all after it. If yes, check whether the instruction is the same, with the same text and build args. If no, rebuild. If yes, for COPY or ADD, check whether the file content checksums are the same. If changed, rebuild. If the same, or the step is not a copy, reuse the cached layer, shown in black, and the output says CACHED.](../images/docker-docker-build-process/1796022607889-750992497.png)

*One cache miss invalidates every step below it.*

- **RUN steps:** are matched by their command text only. BuildKit does not know that `apt-get update` would fetch newer packages today, so a cached RUN can be weeks old.
- **COPY and ADD steps:** are matched by a checksum of the file contents. Timestamps do not matter, so a fresh `git clone` still hits the cache.
- **ARG values:** used by a step become part of its cache key, so a different `--build-arg` causes a miss from that point.

> 💡 **Why Manav's builds were slow**
> 
> The old Dockerfile had `COPY . .` before `pip install`. Any code change altered the checksum of that COPY, so the pip step below it missed the cache every time. On top of that, GitHub hosted runners start empty, so there was no local cache to hit at all.

---

## 6. Build Flags That Matter

| Flag | What it does | When to use it |
|---|---|---|
| -t name:tag | Names and tags the image | Every build |
| -f path | Uses a Dockerfile with another name or location | Several Dockerfiles in one repo |
| --no-cache | Ignores the cache for every step | Forcing fresh package installs |
| --pull | Always checks the registry for a newer base image | Picking up security patches in the base |
| --build-arg KEY=value | Sets an ARG value | Versions or flags that change per build |
| --target stage | Stops at a named stage | Building a test or dev stage only |
| --platform linux/arm64 | Builds for another CPU architecture | Graviton servers or Apple silicon |
| --progress=plain | Prints full step logs | Debugging a failed or slow build |
| --cache-from / --cache-to | Imports and exports build cache | CI runners that start empty |

---

## 7. Manav's Pipeline, Fixed Properly

Manav made two changes. First, the Dockerfile order you saw in section 4: copy `requirements.txt`, install, and only then copy the source. The `RUN --mount=type=cache` line keeps pip's download cache on the builder between builds, so even when requirements change, unchanged packages are not downloaded again on that builder. Second, the CI workflow now saves and restores BuildKit's layer cache using the GitHub Actions cache.

```yaml
name: build
on:
  push:
    branches: [main]
jobs:
  image:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v5
      - uses: docker/setup-buildx-action@v3
      - uses: docker/build-push-action@v6
        with:
          context: .
          tags: route-planner:${{ github.sha }}
          load: true
          cache-from: type=gha
          cache-to: type=gha,mode=max
```

*setup-buildx-action creates a docker-container builder; cache-to with mode=max saves the layers of every step, not only the final ones.*

The result after a week of builds:

| Build type | Before | After |
|---|---|---|
| Code change only | 14 min | about 1 min 50 s |
| requirements.txt changed | 14 min | about 6 min |
| Runner time per day, 40 builds | about 9 hours | about 1.5 hours |

The one line change now rebuilt one layer. The CTO stopped asking about green ticks in standup.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| COPY . . before installing dependencies | Every code change reinstalls every package | Copy the lock or requirements file first |
| apt-get update in its own RUN line | A cached, stale package list breaks later installs | Run update and install in the same RUN |
| Expecting CI runners to keep cache | Hosted runners start empty every time | Use --cache-from and --cache-to, for example type=gha |
| Using --no-cache to fix every problem | Builds become slow for no reason | Find the step that misses and fix the order |
| Reading only the collapsed output | The real error line is hidden | Rerun with --progress=plain |

---

## 9. Common Myths

**✅ Pros**

- Reality: BuildKit sends context files incrementally and skips the ones it already received.
- Reality: a RUN step's cache key is its command text, not the result it would produce today.
- Reality: independent stages in a multi stage Dockerfile can build in parallel.
- Reality: a cache hit is reused in milliseconds, so good ordering is the cheapest speed up you will find.

**❌ Cons**

- Myth: Docker sends the whole folder again on every single build.
- Myth: Docker notices when packages from apt or pip get newer upstream.
- Myth: a Dockerfile always runs strictly one line at a time.
- Myth: build speed depends mostly on how powerful the machine is.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What happens when you run docker build? | Context sent, BuildKit plans an LLB graph, base resolved, steps run or cached, image exported and tagged |
| How does the layer cache work? | Parent must be cached, instruction text matches, COPY and ADD compare file checksums, one miss rebuilds all later steps |
| Why can apt-get update give stale packages? | RUN is cached by command text; combine update and install, use --pull or --no-cache when needed |
| How do you speed up Docker builds in CI? | Order steps by change frequency, cache mounts, cache export with --cache-to and --cache-from |
| --no-cache vs --pull? | --no-cache reruns every step; --pull refreshes only the base image |

#### A weak answer and a strong one

> docker build reads the Dockerfile and creates the image. If it is slow, I use a bigger machine.

> The CLI sends the Dockerfile and context to BuildKit, which turns it into a graph of steps, resolves the base image, reuses cached steps and runs the rest in temporary containers before exporting a tagged image. Cache hits need the parent cached, the same instruction and, for COPY, the same file checksums. In my last role I moved the requirements copy above the source copy and exported cache to GitHub Actions, and builds fell from 14 minutes to under 2.

---

## 11. Try This Today

About 20 minutes, free, on Docker Desktop, Docker Engine or Play with Docker.

- **Build twice:** write a small Python app with a `requirements.txt`, build it, and build it again. Every step should say CACHED.
- **Change code:** edit one line, rebuild with `--progress=plain` and find the first step that is not CACHED.
- **Break the order:** move `COPY . .` above the pip line, change code again and time the rebuild.
- **Inspect builders:** run `docker buildx ls` and `docker buildx du` to see your builder and how much cache it holds.

---

## 12. Key Takeaways

- docker build hands your Dockerfile and context to BuildKit, the default builder since Docker Engine 23.0.
- BuildKit plans the build as a graph, resolves the base image, runs or reuses each step, then exports a tagged image.
- A step is CACHED only if its parent is cached, its instruction matches and, for COPY or ADD, its files are unchanged.
- Order instructions from least to most frequently changing, and export cache in CI where runners start empty.
- Use --progress=plain to debug, --pull for fresh base images and --no-cache only when you truly need it.
- Next up is **Build Context**, which explains exactly which files the builder can see and how .dockerignore keeps builds small and secrets out.
