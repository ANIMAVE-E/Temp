# Build Docker Images

*CI/CD › Docker in CI/CD*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-build-docker-images

Ira was the first DevOps hire at a lending fintech in Gurugram. The `payments-api` service, a Node.js app, shipped as a Docker image, but nobody owned how that image got built. Developers ran `docker build` on their own laptops and pushed whatever came out. The CI pipeline also had a build step, and it took 14 minutes on every commit. Everyone had learned to open a second tab and wait.

The real trouble came on a Friday evening. A developer with a new M3 MacBook built a hotfix image locally and pushed it. All four x86 EC2 instances pulled it, and every container exited at once with `exec /usr/local/bin/docker-entrypoint.sh: exec format error`. Loan disbursements stopped for 35 minutes while Ira worked out that the image had been built for `arm64`. Looking deeper, Ira found the other problems too: a 1.1 GB build context, an image of 1.4 GB, and a Dockerfile that reinstalled every npm package on each change to a single line of code.

![Map of this topic. In the centre is Build Docker Images. Around it are six parts: how a build works, with context, BuildKit and layers. The build command and the flags you really use. Good Dockerfiles, with the right order and .dockerignore. Building in CI with buildx and a smoke test. Platforms, amd64 versus arm64. And interview questions, what they really ask.](../images/ci-cd-build-docker-images/1796025122863-85785352.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Building an Image Really Means

> 💡 **In one line**
> 
> Building a Docker image means sending a build context to BuildKit, which runs the Dockerfile instructions in order, reuses cached layers where nothing changed, and produces an image for a specific platform that later pipeline steps can test, tag and push.

`docker build` looks like one command, but there are two programs involved. The Docker CLI collects your files and sends them to the builder. The builder, **BuildKit**, does the actual work. BuildKit has been the default builder in Docker Engine since version 23.0, and today `docker build` is a shortcut for `docker buildx build`.

This module is about Docker inside pipelines. This topic covers building. The next topics cover tagging, pushing and pulling, then multi stage builds, layer caching and image scanning in depth. Here you will get a build that is correct, fast enough and repeatable.

> If an image can only be built on one person's laptop, it is not a build. It is a souvenir.

---

## 2. The Build Command and Its Flags

A typical local build looks like this. The final `.` is the build context, the folder whose files the build can see.

```bash
docker build -t payments-api:dev .
docker build -f docker/Dockerfile.prod -t payments-api:prod-test --build-arg NODE_ENV=production .
docker build --platform linux/amd64 --pull --progress=plain -t payments-api:ci .
```

*Three builds: the default, one with a different Dockerfile and a build argument, and one fixed to amd64 with a fresh base image and plain logs.*

| Flag | What it does | When you use it |
|---|---|---|
| -t name:tag | Names the resulting image | Almost always; can be repeated for several tags |
| -f path | Uses a Dockerfile other than ./Dockerfile | Several Dockerfiles in one repo |
| --build-arg KEY=value | Sets an ARG value for this build | Versions, commit SHA; never secrets |
| --platform linux/amd64 | Builds for a target OS and CPU | Laptop CPU differs from servers |
| --pull | Always checks for a newer base image | CI builds, so base updates are deliberate |
| --no-cache | Ignores all cached layers | Debugging a suspicious cache |
| --target name | Stops at a named stage | Multi stage builds, covered later |
| --progress=plain | Prints full logs instead of the live view | CI logs and debugging RUN steps |
| --load or --push | Sends the result to the local store or a registry | buildx builders that do not load by default |

> **Note**
> 
> Build arguments end up in the image history, where anyone with the image can read them. Pass secrets with `--secret id=npmrc,src=.npmrc` and a `RUN --mount=type=secret` instruction instead.

---

## 3. How a Build Works, and the Build Context

![How a build works in two rows. First row: docker build is run in the repo folder, it sends the build context, the files left after .dockerignore, and BuildKit, highlighted in yellow, reads the Dockerfile. Second row: for each instruction BuildKit does a cache check, then creates new layers only for changed steps. The result, shown in black, is an image in the local store or a registry.](../images/ci-cd-build-docker-images/1796025124137-574798827.png)

*Every instruction either hits the cache or creates a new layer.*

The first thing a build does is upload the context to BuildKit. Without a `.dockerignore` file, that includes `node_modules`, the whole `.git` folder, coverage reports and any stray `.env` file. In Ira's repository, this line appeared in every CI log:

```plaintext
 => [internal] load build context                                  48.7s
 => => transferring context: 1.12GB                                48.5s
```

Almost a minute was spent copying files the image never used, and a local `.env` file with real keys was one careless `COPY . .` away from being baked into the image. A `.dockerignore` file in the repository root fixes both.

```plaintext
.git
node_modules
coverage
dist
*.log
.env
.env.*
.github
docs
```

*.dockerignore. It uses the same pattern style as .gitignore.*

```plaintext
 => [internal] load build context                                   0.1s
 => => transferring context: 1.12MB                                 0.1s
```

The same build, with the context down from 1.12 GB to 1.12 MB.

---

## 4. A Dockerfile That Builds Well

BuildKit caches each instruction. If an instruction and its inputs are unchanged, the cached layer is reused, and so is everything before it. Once one step changes, every step after it runs again. That is why order matters so much.

```dockerfile
FROM node:24-slim
WORKDIR /app
ENV NODE_ENV=production
COPY package.json package-lock.json ./
RUN npm ci --omit=dev
COPY src ./src
USER 1000
EXPOSE 3000
CMD ["node", "src/server.js"]
```

*Dockerfile for payments-api*

- **FROM node:24-slim:** a pinned major version on a slim Debian base, not `node:latest`. Pinning by digest is even stricter, and comes up again under image versioning.
- **COPY package files first:** dependencies change rarely, source changes on every commit. Copying the lock file alone lets the `npm ci` layer stay cached.
- **npm ci --omit=dev:** installs exactly what the lock file says and skips dev dependencies.
- **COPY src last:** a code change now invalidates only this small layer.
- **USER 1000:** the official Node images ship a non root user called `node` with UID 1000, and a numeric ID works on every runtime; running as root inside a container is an avoidable risk.

Ira's old Dockerfile had `COPY . .` on line three, before `npm ci`. Any change, even to a README, threw away the dependency layer and reinstalled 900 packages. Multi stage builds, which shrink the final image much further, have their own topic later in this module.

---

## 5. Reading the Build Output

BuildKit prints one line per step with its time. On an Ubuntu 24.04 machine with Docker Engine, the first build looks like this; your times and digests will differ.

```bash
docker build -t payments-api:dev .
```

```plaintext
[+] Building 38.6s (10/10) FINISHED                                 docker:default
 => [internal] load build definition from Dockerfile                          0.0s
 => => transferring dockerfile: 241B                                          0.0s
 => [internal] load metadata for docker.io/library/node:24-slim               1.4s
 => [internal] load .dockerignore                                             0.0s
 => => transferring context: 96B                                              0.0s
 => [1/5] FROM docker.io/library/node:24-slim@sha256:41dcbc835a621d6e711c6   5.8s
 => [internal] load build context                                             0.1s
 => => transferring context: 1.12MB                                           0.1s
 => [2/5] WORKDIR /app                                                        0.2s
 => [3/5] COPY package.json package-lock.json ./                              0.0s
 => [4/5] RUN npm ci --omit=dev                                              27.9s
 => [5/5] COPY src ./src                                                      0.0s
 => exporting to image                                                        2.6s
 => => exporting layers                                                       2.5s
 => => writing image sha256:f428162256782f9bd7e1cc1af641961bd1bb8d85a7504091  0.0s
 => => naming to docker.io/library/payments-api:dev                           0.0s
```

Now change one line in `src/server.js` and build again. The dependency layer comes from the cache. Only the interesting lines are shown here.

```plaintext
[+] Building 1.9s (10/10) FINISHED                                  docker:default
 => CACHED [2/5] WORKDIR /app                                                 0.0s
 => CACHED [3/5] COPY package.json package-lock.json ./                       0.0s
 => CACHED [4/5] RUN npm ci --omit=dev                                        0.0s
 => [5/5] COPY src ./src                                                      0.0s
 => exporting to image                                                        0.3s
```

- **[n/5]:** the instruction number. `ENV`, `USER`, `EXPOSE` and `CMD` only change metadata, so they do not get numbered steps.
- **CACHED:** the layer was reused. Seeing `CACHED` on the dependency step is the single best sign of a well ordered Dockerfile.
- **docker:default:** the builder that ran the build, here the default one built into the Docker Engine.

---

## 6. Building Inside the CI Pipeline

The CI runner, not a laptop, should be the only place that builds images that go anywhere. That makes every image traceable to a commit and built on a known platform.

![CI build flow in two rows. First row: checkout of commit 4e1d9a2, then set up buildx to get a BuildKit builder, then build for linux/amd64 with labels, highlighted in yellow. Second row: a smoke test that runs the container and curls /health, then the image is ready to tag and push, shown in black.](../images/ci-cd-build-docker-images/1796025125026-852111502.png)

*Build, prove the container starts, and only then hand it on.*

```yaml
name: build-image
on:
  pull_request:
  push:
    branches: [main]
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: docker/setup-buildx-action@v3
      - uses: docker/build-push-action@v6
        with:
          context: .
          platforms: linux/amd64
          pull: true
          load: true
          push: false
          tags: payments-api:ci-${{ github.sha }}
          labels: org.opencontainers.image.revision=${{ github.sha }}
      - name: Smoke test
        run: |
          docker run -d --name api -p 3000:3000 payments-api:ci-${{ github.sha }}
          curl --fail --retry 10 --retry-delay 2 --retry-connrefused http://localhost:3000/health
          docker logs api
```

*.github/workflows/build-image.yml*

- **setup-buildx-action:** creates a BuildKit builder on the runner, which unlocks multi platform builds and remote cache options later.
- **load: true:** puts the image into the runner's local Docker so the smoke test can run it. Pushing is the subject of a later topic.
- **platforms: linux/amd64:** the image matches the servers no matter what the runner is.
- **Smoke test:** starts the container and calls the health endpoint. A missing file or wrong `CMD` fails here, not in production.

On GitLab, the common pattern is a Docker in Docker service. It needs a runner that allows privileged containers; teams that cannot allow that use rootless builders such as Buildah or a remote BuildKit instance.

```yaml
build-image:
  stage: build
  image: docker:28
  services:
    - docker:28-dind
  variables:
    DOCKER_TLS_CERTDIR: "/certs"
  script:
    - docker build --pull --platform linux/amd64 -t "$CI_REGISTRY_IMAGE:$CI_COMMIT_SHORT_SHA" .
```

*.gitlab-ci.yml job*

---

## 7. Platforms: amd64, arm64 and Exec Format Errors

An image contains compiled binaries for one CPU architecture. Apple Silicon Macs and AWS Graviton instances are `arm64`; most other servers and CI runners are `amd64`. Build on one and run on the other, and the kernel refuses to execute the binary, which is exactly Ira's Friday error. You can check what an image was built for.

```bash
docker image inspect payments-api:hotfix --format '{{.Os}}/{{.Architecture}}'
```

```plaintext
linux/arm64
```

Fix it by always stating the platform. For one target, pass `--platform linux/amd64`. If you run both x86 and Graviton nodes, build a multi platform image with a `docker-container` builder; BuildKit uses QEMU emulation for the foreign architecture, which is slower, or native nodes if you configure them.

```bash
docker buildx create --name multi --driver docker-container --use
docker buildx build --platform linux/amd64,linux/arm64 -t ghcr.io/lendkart/payments-api:4e1d9a2 --push .
```

*The result is one image index with an amd64 and an arm64 manifest. Each server pulls the one that matches it.*

---

## 8. Ira's Build, Done Properly

Ira made the changes over one week and announced a simple rule: images that leave CI are the only images that run anywhere.

1. **Add .dockerignore:** the context dropped from 1.12 GB to about 1 MB.
2. **Reorder the Dockerfile:** package files and `npm ci` before the source, slim base, non root user.
3. **Pin the platform:** `platforms: linux/amd64` in the workflow, so no arm64 image reaches x86 servers.
4. **Smoke test:** every build starts the container and checks `/health` before anything else happens.
5. **Lock down pushes:** developer accounts lost push rights to the production registry; only the CI job can push.
6. **Measure:** the build step fell from 14 minutes to under 3 on a typical commit, and the image from 1.4 GB to about 260 MB.

> 💡 **What changed**
> 
> Ira did not buy faster runners or a new CI tool. The build became fast because it stopped doing useless work, and it became safe because there was one place and one platform where images were built. The Friday error cannot happen again, because a laptop build can no longer reach the servers.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: a build is only repeatable when it runs in CI, from a commit, for a stated platform.
- Reality: instruction order decides how much of the cache survives a change.
- Reality: ARG values and copied files can be read from the image by anyone who pulls it.
- Reality: a slow build is usually a large context or a bad layer order, not a slow machine.

**❌ Cons**

- Myth: if it builds on my laptop, it builds the same everywhere.
- Myth: Docker caches everything automatically, so order does not matter.
- Myth: passing a token with --build-arg keeps it out of the image.
- Myth: the only fix for slow builds is a bigger runner.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No .dockerignore | Huge context, slow builds, secrets copied in | Ignore .git, node_modules, .env and build output |
| COPY . . before installing dependencies | Every code change reinstalls all packages | Copy lock files, install, then copy source |
| Building on a Mac and pushing | exec format error on amd64 servers | Build only in CI with --platform set |
| Using FROM node:latest | Base changes under you without warning | Pin a major version, or a digest |
| No test after the build | Broken CMD or missing file reaches staging | Run the container and hit a health check |

---

## 10. Interview Questions on This Topic

Build questions are popular because they show quickly whether a candidate has debugged a real pipeline.

| Question | What a strong answer includes |
|---|---|
| What is the build context? | Files sent to the builder, filtered by .dockerignore; affects speed and safety |
| How does layer caching affect order? | Changed step invalidates all later steps; dependencies before source |
| What is BuildKit? | Default builder since Engine 23.0, parallel steps, secrets, multi platform |
| Why exec format error? | Image architecture does not match the host; use --platform or multi platform |
| How do you pass secrets during a build? | --secret with RUN --mount=type=secret, never ARG or COPY |

#### A weak answer and a strong one

> I write a Dockerfile and run docker build with a tag, then push it to the registry.

> Builds run only in CI with buildx. The Dockerfile copies lock files and installs dependencies before copying source so the dependency layer stays cached, and .dockerignore keeps the context small and keeps .env files out. We set --platform linux/amd64 because a laptop built arm64 image once caused an exec format error in production, and every build runs a smoke test against the health endpoint before it is tagged and pushed.

The strong answer covers speed, safety and correctness, and it uses one real failure to explain why each choice exists.

---

## 11. Try This Today

This takes about 30 minutes with Docker installed locally and a free GitHub account.

- **Write the app:** create a tiny Node app with a `/health` route, a `package.json` and a lock file, plus the Dockerfile from section 4.
- **Measure the context:** build once without a `.dockerignore` after running `npm install`, note the transferring context size, then add the file and compare.
- **Watch the cache:** change one line of source, rebuild and confirm `CACHED` on the `npm ci` step. Then move `COPY src` above it and see what happens.
- **Run it in CI:** push the workflow from section 6 to a public repository and check that the smoke test passes on the Actions tab.

---

## 12. Key Takeaways

- docker build sends a context to BuildKit, which runs each instruction and reuses cached layers.
- A .dockerignore file keeps the context small and keeps secrets and junk out of the image.
- Copy dependency files and install them before copying source, so code changes rebuild only a small layer.
- Build only in CI, state the platform, and smoke test the container before anything else.
- Never pass secrets with --build-arg; use BuildKit secret mounts.
- Next up is **Tag Docker Images**, which covers how to name every image you build so anyone can tell exactly which commit and version it holds.
