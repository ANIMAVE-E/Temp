# FROM

*Docker › Dockerfile*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-from

Kartik joined the platform team of a logistics startup in Pune that tracks delivery vans for about 300 small businesses. The tracking API was a Node.js service running on 12 EC2 servers behind a load balancer. Every release took 38 minutes, and nobody could explain why. The code was small. The image was not: 1.4 GB, and every server had to pull it during a rolling deploy.

Then came a Thursday night before a big sale. At 11 PM a routine build failed with a native module error that nobody had touched. The first line of the Dockerfile said `FROM node:latest`. Overnight, `latest` had started pointing to a newer major version of Node, and one dependency could not compile against it. The team rolled back by hand and lost two hours. Kartik opened the Dockerfile the next morning and realised both problems came from a single line. This lesson is about that line.

![Map of this topic. A black header node reads FROM and points to six parts. What FROM does, the starting layers. Syntax and options, tag, digest, AS and platform. Picking a base, full, slim, alpine and distroless. Multi stage builds, one FROM per stage. Kartik's image, 1.4 GB down to 210 MB. And interview questions, what they really ask.](../images/docker-from/1796022482589-189872809.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What FROM Actually Does

> 💡 **In one line**
> 
> `FROM` starts a new build stage and sets its base image, the existing read only layers that every later instruction in that stage builds on top of.

A Docker image is a stack of layers. You almost never build that stack from nothing. Instead you begin with an image somebody already made and trusted, such as the official `node`, `python` or `ubuntu` images, and you add your own layers on top. `FROM` is how you pick that starting point.

Whatever the base image contains, your image contains too. That includes the operating system files, the language runtime, the default user, environment variables, and every security vulnerability that ships with them. So the base image decides a large part of your image size, your attack surface and how your build behaves on a new day.

---

## 2. The Full Syntax of FROM

The Dockerfile reference allows three shapes, and each one can take an optional platform flag and an optional stage name.

```dockerfile
FROM [--platform=<platform>] <image> [AS <name>]
FROM [--platform=<platform>] <image>[:<tag>] [AS <name>]
FROM [--platform=<platform>] <image>[@<digest>] [AS <name>]
```

*The three forms of FROM from the Dockerfile reference.*

| Part | Example | What it means |
|---|---|---|
| Image name | node | Short for docker.io/library/node on Docker Hub |
| Tag | :22-bookworm-slim | A movable label chosen by the image publisher |
| Digest | @sha256:3f1c... | A content hash that never changes |
| Stage name | AS build | Lets later stages copy from this one by name |
| Platform | --platform=linux/amd64 | Forces a CPU architecture instead of the host default |
| No tag at all | FROM node | Treated as node:latest |

#### ARG before FROM

Every Dockerfile needs at least one `FROM`, and `ARG` is the only instruction allowed before it. It lets you choose the base image at build time. An `ARG` declared before `FROM` lives outside any stage, so you must declare it again inside the stage if you want to use its value there.

```dockerfile
ARG NODE_VERSION=22
FROM node:${NODE_VERSION}-bookworm-slim
ARG NODE_VERSION
RUN echo "Building on Node ${NODE_VERSION}"
```

*The second ARG NODE_VERSION, with no value, brings the earlier value into the stage.*

```bash
docker build --build-arg NODE_VERSION=24 -t tracking-api:test .
```

*Override the version without editing the Dockerfile.*

#### The platform flag

If you build on an Apple Silicon Mac, Docker picks `linux/arm64` base images by default. Push that image to an x86 EC2 server and the container dies with `exec format error`. You can build for the target with `docker build --platform linux/amd64`, or use the automatic `BUILDPLATFORM` argument in `FROM` so the compiler runs natively and cross compiles.

```dockerfile
FROM --platform=$BUILDPLATFORM golang:1.25-bookworm AS build
ARG TARGETOS
ARG TARGETARCH
WORKDIR /src
COPY . .
RUN CGO_ENABLED=0 GOOS=$TARGETOS GOARCH=$TARGETARCH go build -o /out/api ./cmd/api

FROM scratch
COPY --from=build /out/api /api
ENTRYPOINT ["/api"]
```

*BuildKit fills BUILDPLATFORM, TARGETOS and TARGETARCH for you. The second stage starts from scratch, an empty image.*

---

## 3. Tags, latest and Digests

A tag is just a pointer that the publisher can move. `latest` is not special in any way except that Docker uses it when you write no tag. On the official `node` image it follows the newest release, so it moves to a new major version every time Node ships one. That is exactly what broke Kartik's Thursday build.

Tags come in levels of precision. `node:22` moves with every Node 22 patch and with Debian updates. `node:22-bookworm-slim` also fixes the Debian release. A digest fixes every byte.

```bash
docker buildx imagetools inspect node:22-bookworm-slim
```

*Shows the digest of the multi platform index that the tag points to right now.*

```plaintext
Name:      docker.io/library/node:22-bookworm-slim
MediaType: application/vnd.oci.image.index.v1+json
Digest:    sha256:3f1c8a2b9e4d7c6f5a0b1e2d3c4f5a6b7c8d9e0f1a2b3c4d5e6f7a8b9c0d1e2f

Manifests:
  Name:      docker.io/library/node:22-bookworm-slim@sha256:9a8b7c6d5e4f3a2b1c0d9e8f7a6b5c4d3e2f1a0b9c8d7e6f5a4b3c2d1e0f9a8b
  MediaType: application/vnd.oci.image.manifest.v1+json
  Platform:  linux/amd64

  Name:      docker.io/library/node:22-bookworm-slim@sha256:1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0c1d2e3f4a5b6c7d8e9f0a1b2c
  MediaType: application/vnd.oci.image.manifest.v1+json
  Platform:  linux/arm64/v8
```

*Output shape from Docker Desktop; real digests are different and change whenever the image is rebuilt. The list is trimmed.*

```dockerfile
FROM node:22-bookworm-slim@sha256:3f1c8a2b9e4d7c6f5a0b1e2d3c4f5a6b7c8d9e0f1a2b3c4d5e6f7a8b9c0d1e2f
```

*When both a tag and a digest are given, the digest wins. The tag stays only as a note for humans.*

Pinning by digest gives you repeatable builds, but you also stop receiving security patches until you update the digest yourself. Teams that pin digests usually let a bot such as Renovate or Dependabot open a pull request whenever a new digest appears, so updates are deliberate and reviewed.

---

## 4. Picking a Base Image

Most official images come in several variants. The difference is mostly what the operating system layer contains.

| Variant | Example | Approx size | Good for | Watch out for |
|---|---|---|---|---|
| Full | node:22-bookworm | about 1.1 GB | Builds that need compilers and many tools | Huge pulls and many CVEs |
| Slim | node:22-bookworm-slim | about 230 MB | Most production apps | Missing tools like curl and git |
| Alpine | node:22-alpine | about 160 MB | Small images with a shell | musl libc can break native modules |
| Distroless | gcr.io/distroless/nodejs22-debian12 | about 130 MB | Final runtime stage | No shell, so debugging is harder |
| Scratch | scratch | 0 bytes | Static binaries in Go or Rust | No CA certificates or time zones unless you copy them |

Sizes are rough numbers for linux/amd64. Check them yourself after pulling.

```bash
docker pull node:22-bookworm
docker pull node:22-bookworm-slim
docker pull node:22-alpine
docker image ls --format "table {{.Repository}}\t{{.Tag}}\t{{.Size}}" node
```

*The format flag keeps the output the same across Docker versions.*

```plaintext
REPOSITORY   TAG                SIZE
node         22-alpine          162MB
node         22-bookworm-slim   231MB
node         22-bookworm        1.12GB
```

*Typical output on a Linux laptop running Docker Engine; your sizes will differ a little.*

> **Note**
> 
> Alpine uses musl instead of glibc. Pure JavaScript, Python or Go code usually runs fine, but prebuilt native binaries built for glibc may fail or need extra packages. If you hit strange crashes after a switch to Alpine, try slim before you spend a day debugging.

Also check who publishes the image. Docker Official Images and Verified Publisher images are maintained and scanned. A random image with a nice name on Docker Hub can contain anything, including a crypto miner.

---

## 5. How Docker Resolves a FROM Line

When BuildKit reads `FROM`, a few steps happen before your first `RUN` ever starts.

![Flow from top to bottom. The FROM line node:22-bookworm-slim. The name is expanded to docker.io/library/node. Registry lookup turns the tag or digest into a manifest, highlighted in yellow. The platform is picked, the amd64 or arm64 manifest, also yellow. Layers are pulled or reused from the local cache. Finally the stage starts and the next instructions add layers, shown in black.](../images/docker-from/1796022483388-673019642.png)

*A tag first becomes a manifest list, then one manifest for your platform, then layers.*

1. **Expand the name:** `node` becomes `docker.io/library/node`. An image like `ghcr.io/acme/base` keeps its own registry.
2. **Resolve the reference:** the registry turns the tag into a digest. Most official images return an index that lists one manifest per platform.
3. **Pick the platform:** BuildKit chooses the manifest matching the target platform, or the one given in `--platform`.
4. **Fetch layers:** any layer already in the local cache is reused; the rest are downloaded.
5. **Start the stage:** the image config, such as `ENV`, `WORKDIR`, `USER` and `CMD`, is inherited and your instructions continue from there.

Two flags matter here. `docker build --pull` always checks the registry for a newer image behind the tag instead of trusting the local copy. `docker history` shows which layers came from the base.

```bash
docker history --format "table {{.CreatedBy}}\t{{.Size}}" tracking-api:1.8.0 | head -6
```

```plaintext
CREATED BY                                      SIZE
CMD ["dist/server.js"]                          0B
EXPOSE map[3000/tcp:{}]                         0B
COPY /app/dist ./dist # buildkit                1.9MB
COPY /app/node_modules ./node_modules # build   78.4MB
WORKDIR /app                                    0B
```

*Trimmed output for the final image from section 6; the rows below these belong to the distroless base.*

---

## 6. Multi Stage Builds Start With FROM

Every `FROM` starts a fresh stage. Only the last stage becomes the image you ship, unless you pick another one with `--target`. This is how you keep compilers and dev dependencies out of production.

![Two rows. Top row: build stage, node slim AS build. Then npm ci and build, with dev packages. Then the output, dist and node_modules, in yellow. An arrow goes down to the bottom row: final stage, distroless nodejs22, in yellow. Then COPY --from, only what runs. Then the shipped image of about 210 MB, in black.](../images/docker-from/1796022484266-454455364.png)

*The heavy build stage is thrown away. Only the copied files reach the final image.*

```dockerfile
FROM node:22-bookworm-slim AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build && npm prune --omit=dev

FROM gcr.io/distroless/nodejs22-debian12:nonroot
WORKDIR /app
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/dist ./dist
EXPOSE 3000
CMD ["dist/server.js"]
```

*The distroless Node image already sets node as its entrypoint, so CMD only passes the script path. The nonroot tag runs as an unprivileged user.*

- **AS build:** names the stage so `COPY --from=build` can reach into it.
- **npm prune --omit=dev:** removes dev dependencies after the build, so only runtime packages get copied.
- **A stage as a base:** a later stage can say `FROM build AS test` and reuse everything the build stage made.
- **--target:** `docker build --target build .` stops at that stage, which is handy for running tests in CI.

---

## 7. Kartik's Image, Fixed Properly

Here is what Kartik changed over one afternoon, using nothing more than this lesson.

1. **Measure first:** `docker image ls` and `docker history` showed 1.1 GB of the 1.4 GB came from the full base image.
2. **Stop the drift:** replaced `node:latest` with `node:22-bookworm-slim`, matching the Node version the app had always been tested on.
3. **Split the build:** moved `npm ci` and the TypeScript build into a stage called `build`.
4. **Ship less:** made the final stage `gcr.io/distroless/nodejs22-debian12:nonroot` and copied only `dist` and production `node_modules`.
5. **Pin and automate:** added the digest and turned on Renovate so base updates arrive as reviewed pull requests every week.
6. **Check the platform:** set `--platform linux/amd64` in CI because the servers are x86 while half the team uses Apple Silicon.

```plaintext
REPOSITORY     TAG     SIZE
tracking-api   1.7.3   1.41GB
tracking-api   1.8.0   212MB
```

*Before and after, from the team's build server.*

The next rolling deploy across all 12 servers took 9 minutes instead of 38. The image scanner reported about a tenth of the earlier CVEs, mostly because the full Debian toolchain was gone. And when the next major Node release came out, nothing broke, because nothing in the Dockerfile asked for it.

> 💡 **What changed**
> 
> The application code did not change at all. One deliberate `FROM` in the build stage and another in the final stage turned a slow, fragile image into a small, repeatable one.

---

## 8. Common Myths

**✅ Pros**

- Reality: latest is just the default tag name and can jump major versions at any time.
- Reality: smaller is good, but Alpine's musl libc can break native modules; slim is often the safer default.
- Reality: ARG can come before FROM, and so can comments and parser directives.
- Reality: a multi stage Dockerfile ships only its last stage, so extra FROM lines cost nothing in the final image.

**❌ Cons**

- Myth: latest means the newest stable and safest version.
- Myth: Alpine is always the best base image.
- Myth: nothing at all may appear above FROM.
- Myth: more FROM lines mean a bigger image.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using FROM node or node:latest | Builds change on their own and break at bad times | Pin a specific tag such as node:22-bookworm-slim |
| Shipping the full image | Slow pulls and hundreds of extra CVEs | Use slim or distroless in the final stage |
| Pinning a digest and forgetting it | Security fixes never reach the image | Let Renovate or Dependabot bump digests |
| Using an ARG from before FROM inside the stage | The value is empty | Declare the ARG again after FROM |
| Building on a Mac and deploying to x86 | exec format error at startup | Build with --platform linux/amd64 or multi platform |
| Pulling random community images | Unknown code runs in production | Prefer Official or Verified Publisher images |

---

## 10. Interview Questions on This Topic

Base image questions come up whenever an interviewer asks you to review or optimise a Dockerfile.

| Question | What a strong answer includes |
|---|---|
| What does FROM do? | Starts a stage, sets the base layers and inherited config |
| Why avoid latest? | Tags move, builds stop being repeatable, surprise major upgrades |
| Tag versus digest? | A tag is a movable pointer; a digest is an immutable content hash |
| Slim, Alpine or distroless? | Size versus glibc compatibility versus no shell for debugging |
| What is scratch? | An empty base for static binaries; copy CA certs if you call HTTPS |
| How do multi stage builds help? | Build tools stay in earlier stages; only the last stage ships |

#### A weak answer and a strong one

> FROM is the first line of the Dockerfile and it says which image to use, usually ubuntu or node latest.

> FROM starts a build stage and sets its base layers and inherited config like ENV and USER. I never use latest because it moves. In production I pin a specific tag like node:22-bookworm-slim, often with a digest, and let Renovate bump it. I use a multi stage build with a slim builder and a distroless final stage. On my last team that cut an image from 1.4 GB to about 210 MB and deploys from 38 minutes to 9.

The strong answer explains why tags move, weighs the variants and ends with a measured result.

---

## 11. Try This Today

This takes about 20 minutes on Docker Desktop or Docker Engine on any Linux machine, both free.

- **Compare variants:** pull `python:3.12`, `python:3.12-slim` and `python:3.12-alpine`, then list their sizes with the format flag from section 4.
- **Inspect a tag:** run `docker buildx imagetools inspect python:3.12-slim` and count how many platforms it supports.
- **Break it on purpose:** write a Dockerfile with `ARG PY=3.12` before `FROM python:${PY}-slim` and `RUN echo $PY` without redeclaring the ARG. Build it, see the empty value, then fix it.
- **Go multi stage:** turn any small app into a two stage build and compare the final size with `docker image ls`.

---

## 12. Key Takeaways

- `FROM` starts a build stage and sets the base layers and config everything else builds on.
- No tag means `latest`, and `latest` moves. Pin a specific tag, and a digest when repeatability matters.
- Only `ARG`, comments and parser directives may come before `FROM`, and ARG values must be redeclared inside the stage.
- Full, slim, Alpine, distroless and scratch trade size against tools and compatibility.
- Each `FROM` in a multi stage build is a new stage, and only the last one ships.
- Next up is **RUN**, which covers how commands execute during the build and how each one becomes a layer on top of your base image.
