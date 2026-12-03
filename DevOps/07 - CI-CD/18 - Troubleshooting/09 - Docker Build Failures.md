# Docker Build Failures

*CI/CD › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-docker-build-failures

Neel was the DevOps engineer at an edtech startup in Hyderabad with 14 developers and one Node.js API that served about 80,000 students. Every push to main built a Docker image on four self hosted GitHub Actions runners and shipped it to EKS. For a year it just worked. Then one week the image build started failing, again and again.

In two days there were 23 red builds. Each attempt took about 9 minutes, and developers had started clicking *Re-run jobs* three times before asking for help, because "it builds fine on my Mac". When Neel finally read the logs, there was not one problem but three: a file that Docker said did not exist, a pull from Docker Hub refused with `429 Too Many Requests`, and a hotfix image built on a laptop that crashed in Kubernetes with `exec format error`. This lesson is how Neel sorted them out.

![Map of this topic. A black header node reads Docker Build Failures and points to six parts. Reading the error, the first ERROR line and the exit code. Base images and platforms, rate limits and arm64 versus amd64. How a build runs, context, layers and export. Cache done right, fast builds with no stale layers. COPY and RUN failures, .dockerignore and npm ci. And interview questions, what they really ask.](../images/ci-cd-docker-build-failures/1796023436498-632944212.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Docker Build Failure Really Is

> 💡 **In one line**
> 
> A Docker build failure is any step in turning a Dockerfile and its build context into an image that stops with an error, and the fix almost always comes from finding the exact instruction that failed and the first error line it printed.

Modern Docker uses **BuildKit** as its build engine, both in `docker build` and `docker buildx build`. BuildKit runs each Dockerfile instruction as a step, caches the result as a layer, and stops the whole build when any step fails. In CI this blocks everything after it: no image means no scan, no push and no deploy.

The good news is that build failures are very repeatable. The same Dockerfile, context and base image give the same result, so if CI fails and your laptop passes, one of those three is different.

---

## 2. How a Build Runs, Step by Step

![Stages of a Docker build in two rows. Top row: send the context, where .dockerignore filters files, then FROM pulls the base image, where auth, rate limits and platform matter, highlighted in yellow, then COPY layers, where the file must exist in the context. Bottom row: RUN layers, where a non zero exit fails the build, highlighted in yellow, then export the image, which needs disk space and a valid tag, then push, which needs login and permissions, shown in black.](../images/ci-cd-docker-build-failures/1796023437156-497540117.png)

*Each stage has its own typical failure. Knowing the stage tells you where to look.*

- **Context:** the folder you pass at the end of `docker build`, minus anything matched by `.dockerignore`. COPY can only see files in it.
- **FROM:** pulls the base image from a registry, for the platform being built.
- **COPY and RUN:** each creates a layer. RUN executes a shell command and fails the build if it exits non zero.
- **Export and push:** writes the image locally or pushes it, which needs disk space and registry access.

---

## 3. Reading the Error Properly

CI logs from BuildKit are compact by default. Add `--progress=plain` to see the full output of every step, which is what you want when debugging.

```bash
docker build --progress=plain -t learnhub/api:debug .
```

*Plain progress prints every line from every step instead of a collapsed view.*

This is the first failure Neel hit, on Docker 27 with BuildKit:

```plaintext
#9 [build 3/6] COPY package.json package-lock.json ./
#9 ERROR: failed to calculate checksum of ref 9c1f6e0a-3b7d-4c2e-a8f1-2d5b7e9c4a10::k3m8x2p9q7r4: "/package-lock.json": not found
------
Dockerfile:3
--------------------
   1 |     FROM node:22-alpine AS build
   2 |     WORKDIR /app
   3 | >>> COPY package.json package-lock.json ./
   4 |     RUN npm ci
   5 |     COPY . .
--------------------
ERROR: failed to solve: failed to compute cache key: failed to calculate checksum of ref 9c1f6e0a-3b7d-4c2e-a8f1-2d5b7e9c4a10::k3m8x2p9q7r4: "/package-lock.json": not found
```

Read it in this order: the step label `[build 3/6]` (stage *build*, step 3 of 6), the `>>>` arrow pointing at the Dockerfile line, then the reason at the end. Most failures fit one of these patterns:

| Error text | Stage | Usual cause | First fix to try |
|---|---|---|---|
| "/file": not found | COPY | File missing from context or excluded by .dockerignore | Check the path and .dockerignore |
| did not complete successfully: exit code: 1 | RUN | The command itself failed | Read the lines above it, run the stage locally |
| exit code: 137 | RUN | Killed, usually out of memory | More memory or a lighter build step |
| toomanyrequests | FROM | Docker Hub pull rate limit | Log in, or use a mirror or your own registry |
| no space left on device | Any | Runner disk full of layers | docker buildx prune, bigger disk |
| exec format error | Runtime | Image built for the wrong CPU architecture | Build with --platform linux/amd64 |

---

## 4. COPY and RUN Steps That Fail

#### File not found: the build context

The lock file was right there in the repo, so why "not found"? A developer had added `*.json` to `.dockerignore` to keep big test fixtures out of the image. That pattern also removed `package.json` and `package-lock.json` from the context. A narrow rule fixes it:

```plaintext
node_modules
.git
dist
*.log
test/fixtures/
```

*.dockerignore after the fix. Exclude folders you really do not need, never broad patterns like *.json.*

#### RUN fails with exit code 1

With the lock file back, the next build failed one step later:

```plaintext
#10 [build 4/6] RUN npm ci
#10 1.913 npm error code EUSAGE
#10 1.913 npm error `npm ci` can only install packages when your package.json and package-lock.json or npm-shrinkwrap.json are in sync. Please update your lock file with `npm install` before continuing.
#10 ERROR: process "/bin/sh -c npm ci" did not complete successfully: exit code: 1
```

Docker was fine here; the command inside it failed. Someone had changed `package.json` without committing the updated lock file. On a laptop `npm install` quietly fixes that, which is why it "worked on my Mac". To debug a RUN step, build up to its stage and open a shell inside it:

```bash
docker build --target build -t learnhub/api:build-stage .
docker run --rm -it learnhub/api:build-stage sh
```

*--target stops at a named stage. Then run the failing command by hand inside the container.*

> **Note**
> 
> An exit code of 137 inside RUN means the process received SIGKILL, very often from the out of memory killer. Frontend bundlers and Java builds are common culprits on small runners.

---

## 5. Base Images, Registries and Platforms

#### Pull rate limits

Neel's four runners sat behind one NAT gateway, so Docker Hub saw every anonymous pull as coming from the same IP address. On a busy Monday the limit ran out:

```plaintext
ERROR: failed to solve: node:22-alpine: failed to resolve source metadata for docker.io/library/node:22-alpine: 429 Too Many Requests - Server message: toomanyrequests: You have reached your unauthenticated pull rate limit. https://www.docker.com/increase-rate-limit
```

Docker Hub gives authenticated accounts much higher pull limits than anonymous users. Log in before building with a Docker Hub access token stored as a CI secret, or mirror base images into your own registry such as Amazon ECR.

#### exec format error

The third problem was not a build failure at all, but it started at build time. A developer built a hotfix on an Apple Silicon Mac and pushed it by hand. The EKS nodes run on x86, and the pod crashed with `exec /usr/local/bin/docker-entrypoint.sh: exec format error`.

```bash
docker image inspect --format '{{.Os}}/{{.Architecture}}' learnhub/api:hotfix-1
docker buildx build --platform linux/amd64 -t learnhub/api:hotfix-2 --push .
```

*Check which platform an image was built for, then build explicitly for the nodes that will run it.*

```plaintext
linux/arm64
```

---

## 6. Cache: Fast Builds Without Stale Layers

BuildKit reuses a cached layer when the instruction and its inputs have not changed. Once one step misses the cache, every step after it runs again. That is why the order of instructions matters so much.

![Layer cache in a well ordered Dockerfile, in two rows. Top row: FROM node is cached, then COPY of the lock files is cached if they are unchanged, then RUN npm ci is cached and saves about 4 minutes, highlighted in yellow. Bottom row: COPY . . misses the cache because code changed, highlighted in yellow, then RUN build runs again, then the image is ready in about 2 minutes, shown in black.](../images/ci-cd-docker-build-failures/1796023437853-691400698.png)

*Copy dependency files first, then the source. A code change then skips the slow install step.*

```dockerfile
FROM node:22-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build

FROM node:22-alpine
WORKDIR /app
ENV NODE_ENV=production
COPY --from=build /app/package.json /app/package-lock.json ./
RUN npm ci --omit=dev && npm cache clean --force
COPY --from=build /app/dist ./dist
USER 1000
EXPOSE 3000
CMD ["node", "dist/server.js"]
```

*A two stage build. Dependencies install before the source is copied, and the final image runs as the non root node user, uid 1000.*

Cache can also hide problems. If you suspect a stale layer, for example an `apt-get update` layer cached from weeks ago, rebuild once with `--no-cache`. If that passes, the cache was the issue. In CI, the buildx GitHub Actions cache keeps layers between runs:

```yaml
name: image
on:
  push:
    branches: [main]
jobs:
  build:
    runs-on: [self-hosted, linux]
    timeout-minutes: 20
    steps:
      - uses: actions/checkout@v4
      - uses: docker/setup-buildx-action@v3
      - uses: docker/login-action@v3
        with:
          username: ${{ vars.DOCKERHUB_USERNAME }}
          password: ${{ secrets.DOCKERHUB_TOKEN }}
      - uses: docker/build-push-action@v6
        with:
          context: .
          platforms: linux/amd64
          push: false
          tags: learnhub/api:${{ github.sha }}
          cache-from: type=gha
          cache-to: type=gha,mode=max
```

*Logged in pulls, an explicit platform, and layer cache stored in the GitHub Actions cache.*

---

## 7. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Rerunning a red build without reading it | Same deterministic failure, 9 minutes wasted each time | Find the step label and the first ERROR line |
| Broad .dockerignore patterns like *.json | Needed files vanish from the context | Exclude specific folders only |
| COPY . . before installing dependencies | Every code change reinstalls all packages | Copy lock files first, then the source |
| Anonymous pulls from shared runners | 429 toomanyrequests on busy days | Log in or mirror base images |
| Pushing images built on a Mac by hand | exec format error on x86 nodes | Build in CI with --platform linux/amd64 |

---

## 8. Common Myths

**✅ Pros**

- Reality: builds are deterministic, so a difference between laptop and CI is a clue, not bad luck.
- Reality: --no-cache is a test to rule the cache in or out, not a permanent setting.
- Reality: the important line is the first ERROR, not the last line of the log.
- Reality: images are built for one CPU architecture unless you ask for more.

**❌ Cons**

- Myth: Docker builds are flaky, so rerunning will fix it.
- Myth: always build with --no-cache to be safe.
- Myth: the last line of the log tells you everything.
- Myth: a Docker image runs on any machine with Docker.

---

## 9. Neel's Builds, Fixed Properly

1. **Stop rerunning:** open one failed run and find the step label and the `>>>` line.
2. **Fix the context:** replace `*.json` in `.dockerignore` with `test/fixtures/`.
3. **Fix the RUN step:** commit the updated `package-lock.json`, and add `npm ci` to the pull request checks.
4. **Fix the pulls:** add `docker/login-action` with a Docker Hub token from secrets.
5. **Fix the platform:** block manual pushes and build every image in CI with `platforms: linux/amd64`.
6. **Speed it up:** reorder the Dockerfile and turn on the `gha` cache.

Builds went from 9 minutes to about 2 for a normal code change, and the team went three weeks without a single red image build.

> 💡 **What changed**
> 
> Neel did not learn any secret Docker flag. The change was reading the failed step and its first error before touching anything, then fixing the cause in the repo so it could not come back.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| A build passes locally but fails in CI. How do you debug? | Compare context, base image and platform; --progress=plain; read the failed step |
| Why order COPY package files before COPY . .? | Layer cache: dependency install stays cached when only code changes |
| What causes exec format error? | Image architecture does not match the node; build with --platform |
| When would you use --no-cache? | To test whether a stale layer is the cause, not as a default |
| How do you avoid Docker Hub rate limits in CI? | Authenticated pulls, registry mirror or copying base images to ECR |

#### A weak answer and a strong one

> I would clear the Docker cache and run the build again.

> I would open the failed run with plain progress, find which step failed and read the first error. If COPY says not found, I check the context and .dockerignore. If RUN fails, I build to that stage with --target and run the command in a shell. Last quarter I fixed a not found error caused by a *.json rule in .dockerignore.

---

## 11. Try This Today

You only need Docker Desktop or Docker on any free Linux VM.

- **Break the context:** in a small Node project add `*.json` to `.dockerignore`, build, and read the not found error.
- **Break a RUN step:** add a dependency to `package.json` without updating the lock file and watch `npm ci` fail.
- **Watch the cache:** fix both, build twice, change one source file, and see which steps say CACHED.
- **Check the platform:** run `docker image inspect --format '{{.Os}}/{{.Architecture}}'` on your image.

---

## 12. Key Takeaways

- Find the failed step label and the first ERROR line before changing anything.
- COPY not found errors come from the build context and .dockerignore.
- RUN failures are the command's own errors; debug them with --target and a shell.
- Log in for pulls, and build for the platform your servers actually run.
- Copy lock files before source code so the dependency layer stays cached.
- This completes the **CI/CD** course. You can now build, test, ship and troubleshoot pipelines end to end, from the first commit to a running deployment.
