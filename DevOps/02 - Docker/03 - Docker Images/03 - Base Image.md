# Base Image

*Docker › Docker Images*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-base-image

Ved was a platform engineer at a health insurance tech company in Chennai. The claims API, a Spring Boot service, was about to go live for a large hospital chain, and the client's security team asked for a container scan report before signing. Ved ran Trivy on the image on a Monday afternoon. The report listed 186 known vulnerabilities, 11 of them marked HIGH, and the image was 1.1 GB. The client wanted a clean report by Friday.

Almost none of those vulnerabilities were in Ved's own code. They came from the first line of the Dockerfile, `FROM ubuntu:latest`, followed by a full JDK, curl and vim installed with apt. Worse, `latest` had quietly moved to a newer Ubuntu release a few weeks earlier, so two builds of the same commit had different operating systems inside. Ved realised the most important choice in the Dockerfile was the one nobody on the team had ever thought about: the base image.

![Map of this topic. At the top is the header Base Image. Below it six parts: the FROM line, where every image starts. Kinds of bases, full, slim, Alpine and distroless. What FROM does, index, platform and layers. Choosing well, balancing size, tools and security. Pin, scan, update, using digests and CVE scans. And Ved's audit together with interview questions.](../images/docker-base-image/1796022712144-543503768.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Base Image Is

> 💡 **In one line**
> 
> A base image is the existing image named in the FROM line that your image is built on top of, and it decides which operating system files, libraries, tools and runtime your container starts with.

Every Dockerfile starts with `FROM`. Whatever you name there becomes the bottom layers of your image. Your `COPY` and `RUN` steps only add layers on top, so everything inside the base image, including its bugs and vulnerabilities, ships with your app.

Some people use *base image* and *parent image* as the same thing. Strictly, a parent image is whatever your `FROM` points to, while a base image is one with no parent at all, built `FROM scratch`. Day to day, most engineers and most interviewers say base image for the FROM line, and that is how this lesson uses it.

> You do not just ship your code. You ship your code plus everything your base image brought along.

---

## 2. The Main Kinds of Base Images

| Kind | Examples | Size (about) | Shell and package manager | Good for |
|---|---|---|---|---|
| Full OS | ubuntu:24.04, debian:trixie | 75 to 120 MB | Yes, bash and apt | Legacy apps, debugging, learning |
| Slim | debian:trixie-slim, python:3.12-slim | 75 to 130 MB | Yes, trimmed | Most language apps |
| Alpine | alpine:3.23, node:22-alpine | 8 MB for alpine itself | Yes, ash and apk | Small images when musl is fine |
| Language runtime | eclipse-temurin:21-jre-noble, node:22 | Base plus the runtime | Yes | Java, Node, Python services |
| Distroless | gcr.io/distroless/static-debian12 | About 2 MB for static | No shell, no package manager | Production images with a small attack surface |
| scratch | FROM scratch | 0 MB | Nothing at all | Fully static binaries |

Sizes are rough, uncompressed figures and change with every release. Two details matter more than size.

- **Alpine uses musl, not glibc:** most Linux binaries and many prebuilt packages expect glibc. Some work fine on musl, some need extra packages, and some behave differently, so test before switching a Java or Python service to Alpine.
- **Distroless and scratch have no shell:** you cannot `docker exec` into them with bash. That is the point: fewer tools for an attacker. For debugging, teams use `docker debug` on Docker Desktop or an ephemeral debug container in Kubernetes.

Hardened base images from vendors, such as Docker Hardened Images and Chainguard images, follow the same idea as distroless: minimal contents and fast security patches.

---

## 3. What Docker Does With the FROM Line

A name like `eclipse-temurin:21-jre-noble` is not one image. Most official images are **multi platform**: the tag points to an image index that lists one manifest per CPU architecture.

![A flow from top to bottom. The FROM line names eclipse-temurin 21 jre noble. A registry lookup follows, where Docker Hub sends back an image index. Then, in yellow, Docker picks the platform, linux amd64 or linux arm64. Then it fetches missing layers and reuses ones already stored locally. Finally, in black, your own steps such as WORKDIR, COPY and USER build on top.](../images/docker-base-image/1796022712863-664069308.png)

*One tag, many platforms. Docker picks the manifest that matches the machine doing the build.*

```bash
docker buildx imagetools inspect eclipse-temurin:21-jre-noble
```

*Reads the index straight from the registry without pulling any layers.*

```plaintext
Name:      docker.io/library/eclipse-temurin:21-jre-noble
MediaType: application/vnd.oci.image.index.v1+json
Digest:    sha256:8f2c6a1e4b9d0c7f3a5e1b8d6c2f9a4e0b7d3c1f5a8e2b6d9c4f0a3e7b1d5c8f

Manifests:
  Name:      docker.io/library/eclipse-temurin:21-jre-noble@sha256:3d4b7f1a9c2e...
  MediaType: application/vnd.oci.image.manifest.v1+json
  Platform:  linux/amd64

  Name:      docker.io/library/eclipse-temurin:21-jre-noble@sha256:a91e5c3f7b0d...
  MediaType: application/vnd.oci.image.manifest.v1+json
  Platform:  linux/arm64
  ...
```

The output above is trimmed and the digests are examples; your list will show more platforms and attestation entries. This is why the same Dockerfile builds on an Intel laptop, an Apple Silicon Mac and an AWS Graviton server. It is also why a laptop build can silently differ from a server build if you are not careful about `--platform`.

---

## 4. Choosing a Base Image

Start from what the app actually needs while it runs, not while it builds.

![A decision tree from a black box at the top: what does the app need at runtime? Three branches. One static binary, such as Go or Rust, leads to a yellow box: scratch or distroless, the smallest option with no shell. A language runtime, such as the JVM, Python or Node, leads to a yellow box: an official slim or JRE image, Debian or Ubuntu based. Full OS tools, such as a legacy app that runs apt at runtime, leads to a grey box: ubuntu or debian, pinned and kept patched.](../images/docker-base-image/1796022713529-285577584.png)

*Pick the smallest base that still gives the app everything it needs at runtime.*

| App | Sensible base | Why |
|---|---|---|
| Spring Boot jar | eclipse-temurin:21-jre-noble | JRE only, no compiler, glibc based |
| FastAPI service | python:3.12-slim | Debian slim, wheels just work |
| Next.js or Express | node:22-slim | Smaller than node:22, still glibc |
| Go binary built with CGO_ENABLED=0 | gcr.io/distroless/static-debian12:nonroot | No OS tools needed, runs as non root |
| Old app needing system packages | ubuntu:24.04 or debian:trixie-slim | Full apt access, pinned release |

A Go service can be this short. The binary is built in CI first; the next modules show how multi stage builds do it inside Docker.

```dockerfile
FROM gcr.io/distroless/static-debian12:nonroot
COPY bin/ledger /ledger
ENTRYPOINT ["/ledger"]
```

*No shell, no package manager, no root user. Only the binary.*

---

## 5. Pinning, Scanning and Updating

A base image choice is not a one time decision. It needs three habits.

- **Pin:** never use `latest`. Use a specific tag such as `21-jre-noble`, and for production add the digest so the bytes cannot change under you.
- **Scan:** run a scanner such as Trivy, Grype or Docker Scout in CI. Amazon ECR, Azure Container Registry with Microsoft Defender for Cloud and Google Artifact Registry can also scan pushed images.
- **Update:** base images get security patches every few weeks. Let Dependabot or Renovate open pull requests that bump the digest, and rebuild.

This is Ved's new Dockerfile. The jar is built by Maven earlier in the pipeline.

```dockerfile
FROM eclipse-temurin:21-jre-noble@sha256:3d4b7f1a9c2e8d6b0f5a7c1e3b9d2f8a6c4e0b7d1f3a5c9e2b8d6f0a4c7e1b3d
WORKDIR /opt/app
COPY target/claims-api.jar app.jar
USER 10001
EXPOSE 8080
ENTRYPOINT ["java", "-XX:MaxRAMPercentage=75", "-jar", "app.jar"]
```

*The digest is an example; use the one your own pull or imagetools inspect prints.*

- **21-jre-noble:** Java 21 runtime only, on Ubuntu 24.04 (noble). No compiler, no Maven.
- **@sha256:...:** locks the exact image; the tag is kept for humans to read.
- **USER 10001:** runs the app as a non root user ID.
- **-XX:MaxRAMPercentage=75:** lets the JVM size its heap from the container's memory limit.

```bash
trivy image --severity HIGH,CRITICAL claims-api:2.0.0
```

*Scan only for serious findings. Trivy is free and open source.*

```plaintext
claims-api:2.0.0 (ubuntu 24.04)
===============================
Total: 0 (HIGH: 0, CRITICAL: 0)


Java (jar)
==========
Total: 0 (HIGH: 0, CRITICAL: 0)
```

That output is from Ved's CI run on the day of the audit. Scans change daily as new vulnerabilities are published, which is exactly why they belong in the pipeline and not in a one off report.

---

## 6. Ved's Migration, Done Properly

1. **Measure:** scanned the old image and grouped findings by package. Nearly all came from Ubuntu packages, the JDK and tools like vim that the app never used.
2. **Pick the runtime, not the toolkit:** switched from Ubuntu plus a full JDK to `eclipse-temurin:21-jre-noble`.
3. **Remove extras:** dropped curl and vim. Health checks moved to the Spring Boot actuator endpoint.
4. **Pin by digest:** added the digest and enabled Renovate to raise a pull request when a new one is published.
5. **Run as non root:** added `USER 10001`.
6. **Gate the pipeline:** CI fails if Trivy finds any CRITICAL issue with a fix available.

The new image was 310 MB instead of 1.1 GB. The scan went from 186 findings with 11 HIGH to a handful of LOW ones and no HIGH or CRITICAL. Ved sent the report on Thursday, a day early.

> 💡 **What changed**
> 
> Ved did not patch 186 vulnerabilities one by one. Ved removed the packages that carried them by choosing a base that held only what the claims API needs to run, then made pinning and scanning automatic so the image stays clean after go live.

---

## 7. Common Myths

**✅ Pros**

- Reality: most vulnerabilities in a typical image come from the base, not your code.
- Reality: Alpine is small but uses musl, so test before moving Java or Python apps to it.
- Reality: a pinned base still needs regular rebuilds to pick up security patches.
- Reality: no shell in production is a feature; debug with dedicated tools instead.

**❌ Cons**

- Myth: the base image does not matter as long as my code is secure.
- Myth: Alpine is always the best base because it is the smallest.
- Myth: once you pin a base image, it is safe forever.
- Myth: an image without bash is impossible to debug.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| FROM ubuntu:latest | The OS changes under you without any code change | Pin a release tag, and a digest for production |
| Shipping a full JDK or build tools | Hundreds of MB and many extra CVEs | Use a JRE or runtime only image |
| Installing vim and curl just in case | More packages, more vulnerabilities | Keep runtime images minimal, debug with tools |
| Switching to Alpine blindly | glibc only binaries fail or behave oddly | Test on musl or use a slim glibc base |
| Never rebuilding | Known fixed CVEs stay in production | Automate base updates and rebuild regularly |

---

## 9. Interview Questions on This Topic

Base image questions often lead into security questions, so expect follow ups about scanning and non root users.

| Question | What a strong answer includes |
|---|---|
| What is a base image? | The image in FROM; its layers, OS files and runtime ship with your app |
| Alpine vs slim vs distroless? | Size, musl vs glibc, shell and package manager, attack surface |
| Why avoid latest in FROM? | It moves, builds stop being reproducible; pin tag plus digest |
| How do you keep base images secure? | Minimal base, CI scanning, automated digest updates, regular rebuilds |
| What is FROM scratch? | An empty base with nothing in it, used for static binaries |

#### A weak answer and a strong one

> A base image is the starting OS image, and I usually use Ubuntu or Alpine because they are popular.

> The base image is whatever FROM points to, and its packages ship with my app, so it drives size and most CVEs. I pick the smallest base that has what the app needs at runtime: a JRE image for Spring Boot, slim for Python, distroless for static Go binaries. I pin a tag plus digest, scan in CI with Trivy and let Renovate bump digests. On one service that took the image from 1.1 GB to 310 MB and cleared all HIGH findings before a client audit.

The strong answer explains why the choice matters, gives a rule for choosing and closes with a measured result.

---

## 10. Try This Today

About 20 minutes, all free on Docker Desktop, a Linux VM or Play with Docker. Install Trivy with your package manager, or run it as a container.

- **Compare sizes:** pull `ubuntu:24.04`, `debian:trixie-slim` and `alpine:3.23`, then run `docker image ls`.
- **Look inside:** run `docker run --rm alpine:3.23 ls /bin | head` and notice BusyBox tools.
- **Inspect platforms:** `docker buildx imagetools inspect python:3.12-slim` and count the platforms.
- **Scan two bases:** `trivy image ubuntu:24.04` and `trivy image alpine:3.23`, and compare the totals.
- **Try no shell:** `docker run --rm --entrypoint sh gcr.io/distroless/static-debian12` fails, because there is no sh to run.

---

## 11. Key Takeaways

- The base image is the FROM line, and everything inside it ships with your app.
- Full, slim, Alpine, language runtime, distroless and scratch trade tools against size and attack surface.
- Most official images are multi platform; Docker picks the manifest for your CPU architecture.
- Choose the smallest base that has what the app needs at runtime, not at build time.
- Pin by tag and digest, scan in CI and rebuild when base images are patched.
- Next up is **Official Images**, which explains who maintains images like python and nginx on Docker Hub, how they differ from community images and how to tell them apart.
