# Dockerfile Best Practices

*Docker › Dockerfile*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-dockerfile-best-practices

Anika was the only DevOps engineer at a logistics startup in Chennai that tracked parcels for about 200 online sellers. The shipment tracker, a Spring Boot service, ran on Amazon EKS. Two weeks before Diwali, traffic tripled and the cluster added nodes to keep up. Each new node took about 70 seconds just to pull the tracker image, which was 1.41 GB. Tracking pages timed out while pods waited, and sellers flooded the support WhatsApp group.

The problems did not stop there. Every pull request waited 11 minutes for the image build in GitHub Actions, even for a one line change. The container ran as root. A Trivy scan reported 184 HIGH and CRITICAL vulnerabilities, most of them in tools the service never used at run time. The Dockerfile was five lines long, started `FROM maven:latest`, and copied the entire repository, `.git` folder included. Anika blocked out one afternoon to fix it properly.

![Map of this topic. A black header node reads Dockerfile Best Practices and points to six parts. Base and context, pinned tags and .dockerignore. Cache friendly order, rarely changed first. Multi stage builds, tools stay behind. Safer layers, non root and no secrets. Lint and scan, hadolint, build checks and Trivy. Interview questions, what they really ask.](../images/docker-dockerfile-best-practices/1796023098954-492597368.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Makes a Dockerfile Good

> 💡 **In one line**
> 
> Dockerfile best practices are a small set of habits, like pinned minimal base images, cache friendly ordering, multi stage builds, a non root user and no secrets in layers, that make images small, fast to build, safe to run and the same every time.

A Dockerfile that merely works is easy. A good one is judged on four things, and every practice in this lesson serves at least one of them.

| Goal | What it means | Practices that help |
|---|---|---|
| Small | Fewer MB to push, pull and scan | Slim base, multi stage, cleaned package caches |
| Fast | Rebuilds take seconds, not minutes | Layer ordering, .dockerignore, cache mounts |
| Safe | Little to attack, nothing to steal | Non root user, no secrets, fewer packages, scans |
| Reproducible | Same input gives the same image | Pinned tags or digests, lock files, no latest |

---

## 2. Start From the Right Base and Send Less Context

#### Pick a small, trusted, pinned base

Use Docker Official Images or images from a verified publisher. Choose the smallest variant that still has what the app needs at run time: a JRE instead of a JDK, `-slim` instead of the full Debian image. Never ship on `latest`, because it can change under you between two builds.

| Reference style | Example | Trade off |
|---|---|---|
| latest | maven:latest | Changes without warning; never use in production |
| Version tag | eclipse-temurin:21-jre | Readable, gets patch updates when rebuilt |
| Tag plus digest | eclipse-temurin:21-jre@sha256:... | Byte for byte repeatable; let Renovate or Dependabot bump it |

#### Keep the build context small

Everything in the folder you pass to `docker build` is sent to the builder unless `.dockerignore` excludes it. Anika's context was 812 MB, mostly `.git` and old `target` folders.

```plaintext
.git
target
.idea
.vscode
*.md
.env
docker-compose*.yml
```

*A .dockerignore for a Maven project. Excluding .env also stops local secrets from reaching the image.*

---

## 3. Order Instructions for the Cache

Docker reuses a cached layer only if that instruction and every instruction above it are unchanged. Once one step misses the cache, every step after it rebuilds. So put what changes rarely at the top and what changes on every commit at the bottom.

![Layer order from top to bottom. A white base image node changes every few weeks. A white dependency manifest node copies pom.xml. A yellow download dependencies node is slow but cached when the pom is unchanged. A white source code node copies src and changes every commit. A black compile and package node is the only step that usually reruns.](../images/docker-dockerfile-best-practices/1796023099723-511534762.png)

*Copy the dependency manifest before the source, so a code change does not download every library again.*

The single most valuable line pair in most Dockerfiles is copying only the manifest, installing, then copying the code. The same idea works everywhere: `package.json` and `package-lock.json` for Node, `requirements.txt` for Python, `go.mod` and `go.sum` for Go.

---

## 4. Multi Stage Builds Keep Tools Out of Production

Compilers, Maven, test tools and source code are needed to build, not to run. A multi stage build compiles in one stage and copies only the result into a clean, small final stage.

![Multi stage build. In the first row a white build stage node with the JDK, Maven and source code leads to a yellow mvn package node that produces one jar. In the second row a yellow runtime stage node holds a JRE plus the jar copied with COPY --from=build, which leads to a black final image node: 327 MB with no build tools.](../images/docker-dockerfile-best-practices/1796023100433-527583775.png)

*Only the jar crosses from the build stage to the final image.*

Here is Anika's new Dockerfile:

```dockerfile
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /src
COPY pom.xml .
RUN --mount=type=cache,target=/root/.m2 mvn -B -q dependency:go-offline
COPY src ./src
RUN --mount=type=cache,target=/root/.m2 mvn -B -q package -DskipTests

FROM eclipse-temurin:21-jre
RUN groupadd --system app && useradd --system --gid app --no-create-home app
WORKDIR /app
COPY --from=build --chown=app:app /src/target/*.jar app.jar
USER app
EXPOSE 8080
ENTRYPOINT ["java", "-XX:MaxRAMPercentage=75", "-jar", "app.jar"]
```

*Tests run in their own CI step before this build, which is why packaging skips them here.*

- **Two FROM lines:** the first stage is named `build`; only the last stage becomes the image.
- **Cache mounts:** `--mount=type=cache` keeps the Maven repository between builds on the same builder without storing it in a layer.
- **COPY --from=build:** pulls just the jar out of the build stage. Spring Boot's plain `*.jar.original` file does not match the pattern, so one jar is copied.
- **-XX:MaxRAMPercentage=75:** lets the JVM size its heap from the container memory limit instead of the node's RAM.

---

## 5. Smaller and Safer Layers

#### Install packages in one clean RUN

```dockerfile
FROM ubuntu:24.04
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl \
 && rm -rf /var/lib/apt/lists/*
```

*Update and install in the same RUN, skip recommended extras, and delete the package lists in that same layer.*

If `apt-get update` sits in its own RUN, it gets cached and later installs use a stale package index. If you delete files in a later RUN, the earlier layer still contains them, so the image does not shrink. hadolint will also suggest pinning apt package versions (rule DL3008); many teams accept that warning and pin the base image digest instead.

#### The rest of the safety list

- **Run as non root:** create a system user and switch with `USER`. A container escape as root is far worse than as an unprivileged user.
- **Exec form for ENTRYPOINT and CMD:** the app runs as PID 1 and receives `SIGTERM`, so Kubernetes can stop it cleanly.
- **No secrets in ARG, ENV or COPY:** use `RUN --mount=type=secret` at build time and inject runtime secrets from the platform.
- **One process per container:** and log to stdout and stderr so `docker logs` and your log collector can read it.
- **Prefer COPY over ADD:** ADD can fetch URLs and unpack archives, which surprises reviewers. Use it only when you need that.

> **Note**
> 
> Kubernetes ignores the Dockerfile HEALTHCHECK instruction. On EKS, health is defined with liveness, readiness and startup probes in the pod spec.

---

## 6. Check Your Work: Lint, Build Checks and Scans

```bash
hadolint Dockerfile
docker build --check .
trivy image --severity HIGH,CRITICAL shipment-tracker:2.0
```

*hadolint lints the file, docker build --check runs Docker's built in checks without building, and Trivy scans the finished image.*

For Anika's final Dockerfile, hadolint printed only one info level note (DL3066) suggesting a numeric user ID, which some Kubernetes policies prefer. The build check and the Trivy summary (abridged) looked like this; your counts will change as new CVEs are published:

```plaintext
Check complete, no warnings found.

shipment-tracker:2.0 (ubuntu 24.04)
===================================
Total: 3 (HIGH: 3, CRITICAL: 0)
```

Docker Scout (`docker scout cves`) gives similar results if your team uses Docker's tooling. Run all three in CI so a bad Dockerfile fails the pull request, not the deploy.

---

## 7. Anika's Image, Fixed Properly

1. **Add .dockerignore:** the build context dropped from 812 MB to 1.4 MB.
2. **Split into two stages:** Maven and the JDK stay in the build stage, and only the jar reaches `eclipse-temurin:21-jre`.
3. **Reorder:** `pom.xml` and dependency download before `src`, with a Maven cache mount.
4. **Cache in CI:** `docker/build-push-action` with `cache-from: type=gha` and `cache-to: type=gha,mode=max`, so layer cache survives between GitHub Actions runs.
5. **Harden:** non root user, exec form ENTRYPOINT, pinned tags, no secrets.
6. **Gate:** hadolint, build checks and Trivy run on every pull request.

```bash
docker image ls --format 'table {{.Repository}}\t{{.Tag}}\t{{.Size}}' shipment-tracker
```

```plaintext
REPOSITORY         TAG       SIZE
shipment-tracker   2.0       327MB
shipment-tracker   1.0       1.41GB
```

| Measure | Before | After |
|---|---|---|
| Image size | 1.41 GB | 327 MB |
| Build time for a code change | About 11 minutes | About 2 minutes |
| Image pull on a new EKS node | About 70 seconds | About 15 seconds |
| HIGH and CRITICAL findings | 184 | 3 |
| Runs as | root | app (system user) |

On the Saturday before Diwali the cluster scaled from 6 to 15 nodes, and new tracker pods were serving traffic in under 30 seconds. The support group stayed quiet.

> 💡 **What changed**
> 
> None of the fixes was clever. Each one removed something: tools the app did not need at run time, files the build did not need, root access the process did not need, and repeated work the cache could skip.

---

## 8. Common Myths

**✅ Pros**

- Reality: a pinned tag or digest makes builds repeatable; latest does not.
- Reality: deleting files in a later RUN does not shrink earlier layers.
- Reality: multi stage builds work for interpreted languages too, to drop compilers and dev packages.
- Reality: the smallest base is not always best; pick one your app and debugging needs fit.

**❌ Cons**

- Myth: latest always gives you the newest, safest image.
- Myth: a final RUN rm -rf cleans up everything installed earlier.
- Myth: multi stage builds are only useful for Java and Go.
- Myth: always use Alpine or distroless whatever the app needs.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| COPY . . before installing dependencies | Every code change reinstalls all libraries | Copy the manifest, install, then copy the source |
| No .dockerignore | Huge context, .git and .env sent to the builder | Exclude .git, build output and secrets |
| Shipping the build image | Compilers and CVEs in production | Use a multi stage build with a runtime base |
| apt-get update in its own RUN | Stale package index from the cache | Update and install in one RUN |
| Leaving the default root user | A breakout gets root inside the container | Create a user and add USER |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you make an image smaller? | Slim base, multi stage, clean package caches in the same layer, .dockerignore |
| Why does layer order matter? | A cache miss rebuilds every later step, so put rarely changing steps first |
| Why not run as root? | Smaller blast radius after a compromise; many clusters block root pods |
| latest, tag or digest? | Never latest; tags for readability, digests for repeatability with automated bumps |
| How do you catch bad Dockerfiles early? | hadolint, docker build --check and an image scanner in CI |

#### A weak answer and a strong one

> I use a small base image and try to keep the Dockerfile short.

> I pin a slim base, add a .dockerignore, copy the dependency manifest before the source so installs stay cached, and use a multi stage build so only the artifact reaches a runtime image. It runs as a non root user with an exec form entrypoint, secrets come in through build secret mounts, and CI runs hadolint, docker build --check and Trivy. On a Spring Boot service that took the image from 1.41 GB to 327 MB and builds from 11 minutes to about 2.

The strong answer is a checklist with reasons, followed by measured results.

---

## 11. Try This Today

About 30 minutes, all free, using Docker Desktop or a free tier VM:

- **Pick an image:** take any Dockerfile you have, or a sample app from GitHub, and note its size with `docker image ls`.
- **Lint it:** install hadolint (`brew install hadolint` or the Docker image `hadolint/hadolint`) and run it, then run `docker build --check .`.
- **Fix three things:** add a .dockerignore, move the dependency install above `COPY . .`, and add a non root USER.
- **Measure:** rebuild after changing one source file and compare time and size with the original.

---

## 12. Key Takeaways

- Good images are small, fast to build, safe to run and reproducible.
- Pin slim, trusted base images and keep the build context small with .dockerignore.
- Copy dependency manifests before source code so expensive installs stay cached.
- Multi stage builds leave compilers and build tools out of production.
- Run as non root, use exec form, keep secrets out of layers, and lint and scan in CI.
- Next up is **docker build**, which looks closely at the command itself: contexts, tags, targets, BuildKit output and the flags you will use every day.
