# Multi-stage Builds

*CI/CD › Docker in CI/CD*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-multi-stage-builds

Anvi joined the platform team of a B2B payments SaaS company in Pune as its first DevOps engineer. The product had eleven Java services, and every merge to main built a Docker image and pushed it to Amazon ECR. The pipeline took 14 minutes on a good day. Developers merged about 40 times a day, so the team was spending more than nine hours of runner time daily mostly waiting for images to upload.

Anvi opened the payments service image to see why. It was 1.12 GB. Inside sat the full Maven install, a JDK 21, the complete source code, 400 MB of downloaded dependencies in the `.m2` folder, and somewhere in the middle, the one 45 MB jar that production actually needed. The security team had also flagged the image: the scanner listed 212 known vulnerabilities, most of them in compilers and tools that never ran in production. Pulling this image on a fresh Kubernetes node took close to two minutes, which made every scale out slow.

The fix did not need a new tool. It needed one Docker feature that many teams skip: the multi-stage build.

![Map of this topic. A black header node reads Multi-stage Builds and points to six parts. What it is, several FROM lines in one file. A real Dockerfile, Maven build and JRE runtime. Why images bloat, compilers shipped to prod. Targets in CI, the test stage and --target. How stages work, only the artefact moves. Interview questions, what they really ask.](../images/ci-cd-multi-stage-builds/1796024388454-272404747.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Multi-stage Build Is

> 💡 **In one line**
> 
> A multi-stage build is a single Dockerfile with more than one `FROM` instruction, where early stages compile and test the code and the final stage copies only the finished artefact into a small runtime image.

Each `FROM` starts a fresh stage with its own base image and its own filesystem. You can name a stage with `AS`, for example `FROM maven:3.9-eclipse-temurin-21 AS build`. A later stage can then pull files out of it with `COPY --from=build`. Whatever you do not copy is simply not in the final image.

Docker added multi-stage builds in version 17.05 back in 2017. Before that, teams kept two Dockerfiles and a shell script that built the code in one container, copied the jar out to the host and built a second image. That was called the builder pattern, and multi-stage builds replaced it with one file and one command.

> Build with everything you need. Ship with only what you run.

---

## 2. Why Single-stage Images Hurt a Pipeline

A single-stage Dockerfile uses one base image for everything. If the code needs a compiler, the compiler ends up in production. Here is the Dockerfile Anvi found in the payments repo.

```dockerfile
FROM maven:3.9-eclipse-temurin-21
WORKDIR /src
COPY . .
RUN mvn -B -q package
EXPOSE 8080
CMD ["java", "-jar", "target/payments.jar"]
```

*One stage: the build tools, the source and the jar all ship together.*

Every item below costs something real in CI/CD, not just disk space.

| What ends up in the image | Why it is there | What it costs you |
|---|---|---|
| Full JDK and Maven | Needed only to compile | Hundreds of MB to push and pull on every deploy |
| Source code and tests | `COPY . .` grabs everything | Your code is readable by anyone who pulls the image |
| The .m2 dependency cache | Maven downloaded it during the build | Extra layers and slower registry uploads |
| Compilers, git, curl, shells | Came with the build base image | More packages for scanners to flag and attackers to use |
| Secrets copied by mistake | A stray .env file in the context | A leaked credential that lives in a layer forever |

The pull time matters most during an incident. When traffic spikes and Kubernetes adds nodes, each new node must download the image before a pod can start. A 1.1 GB image on a busy node can take one to two minutes. A 300 MB image is usually ready in a fraction of that.

---

## 3. How Stages Work

Think of each stage as a separate temporary machine. The `build` stage has Maven, the JDK and the source code. It produces `payments.jar`. The `runtime` stage starts from a clean JRE image and copies in that one file. When the build finishes, Docker keeps only the layers of the final stage in the image you tag and push.

![Diagram in two rows. First row from left to right: a grey build stage with Maven, JDK 21 and the source, which is thrown away after the build. It produces payments.jar, highlighted in yellow as the only thing copied. That goes into the runtime stage, a clean JRE 21 base plus app.jar. Below it, in black, is the final image you push: 318 MB with no Maven and no JDK.](../images/ci-cd-multi-stage-builds/1796024390016-971067984.png)

*Only the artefact crosses from the build stage into the image you ship.*

- **FROM image AS name:** starts a new stage and gives it a name you can refer to later.
- **COPY --from=name:** copies files from an earlier stage. It also accepts an image reference, so `COPY --from=nginx:1.27 /etc/nginx/nginx.conf .` works too.
- **The last stage:** is what `docker build` produces by default, unless you pick another with `--target`.
- **BuildKit:** the default builder since Docker Engine 23.0. It works out which stages the target really needs and skips the rest, and it runs independent stages in parallel.

---

## 4. A Real Multi-stage Dockerfile for a Java Service

This is the Dockerfile Anvi wrote for the payments service. It has three stages: `build`, `test` and `runtime`.

```dockerfile
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /src
COPY pom.xml .
RUN mvn -B -q dependency:go-offline
COPY src ./src
RUN mvn -B -q package -DskipTests

FROM build AS test
RUN mvn -B -q test

FROM eclipse-temurin:21-jre AS runtime
WORKDIR /app
RUN useradd --system --uid 10001 appuser
COPY --from=build /src/target/payments.jar app.jar
USER 10001
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
```

*Three stages in one file. Checked with hadolint, no warnings.*

- **COPY pom.xml first:** dependencies are downloaded in their own layer, so a code change does not download them again. The next topic goes deep on this.
- **FROM build AS test:** the test stage starts from the build stage, so it already has the compiled code and Maven.
- **eclipse-temurin:21-jre:** a Java runtime without the compiler. It is far smaller than the Maven image.
- **useradd and USER 10001:** the app runs as a normal user, not root, which scanners and Kubernetes policies expect.

Build both versions and compare. On a laptop with Docker 29 the sizes looked like this; yours will differ with the app and base image updates.

```bash
docker build -f Dockerfile.single -t payments:single-stage .
docker build -t payments:multi-stage .
docker image ls payments --format "table {{.Repository}}\t{{.Tag}}\t{{.Size}}"
```

```plaintext
REPOSITORY   TAG            SIZE
payments     multi-stage    318MB
payments     single-stage   1.12GB
```

#### Going smaller with distroless or scratch

Compiled languages like Go can go much further, because the binary needs no runtime at all.

```dockerfile
FROM golang:1.25 AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -o /out/api ./cmd/api

FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=build /out/api /api
ENTRYPOINT ["/api"]
```

*A static Go binary on a distroless base. The final image is often under 25 MB.*

| Runtime base | Typical size | Has a shell? | Good for |
|---|---|---|---|
| eclipse-temurin:21-jre | About 270 MB | Yes | Java apps that need a normal Linux userland |
| Alpine variants | About 8 MB base, more once a runtime is added | Yes, busybox sh | Small images when musl libc is fine for your app |
| gcr.io/distroless images | From about 2 MB to a few hundred MB | No | Production images with the smallest attack surface |
| scratch | 0 MB, completely empty | No | Fully static binaries such as Go with CGO off |

---

## 5. Build Targets and a Test Stage in CI

The `--target` flag stops the build at a named stage. This turns one Dockerfile into several CI steps.

```bash
docker build --target test --progress=plain -t payments:test .
```

*Runs the build and test stages only. If any test fails, the command exits with a non zero code and the pipeline stops.*

```plaintext
#9 [build 4/5] COPY src ./src
#9 DONE 0.1s
#10 [build 5/5] RUN mvn -B -q package -DskipTests
#10 DONE 48.2s
#11 [test 1/1] RUN mvn -B -q test
#11 DONE 61.7s
```

Now the clever part. When you build the default target, `runtime`, BuildKit sees that `runtime` only copies from `build` and never touches `test`. So it skips the test stage entirely, and the build stage comes straight from cache because the test run just built it.

![Pipeline in two rows. First row from left to right: push to main starts the pipeline. Build with target test runs mvn test inside, highlighted in yellow. Tests pass check, where a failure stops the job. Second row: build with target runtime reuses cached layers, highlighted in yellow. Push to registry, tagged with the commit SHA, shown in black as the final outcome.](../images/ci-cd-multi-stage-builds/1796024391297-464761113.png)

*One Dockerfile drives both the test step and the release image.*

> **Note**
> 
> The old legacy builder did not skip unused stages. It built every stage up to the target in order. If someone on your team says the test stage slows down every build, check that BuildKit is on. It is the default in Docker Desktop and in Docker Engine 23.0 and later.

---

## 6. Wiring It Into GitHub Actions

The payments repo moved to GitHub Actions, so Anvi wired both targets into one job. The same idea works in GitLab CI, Jenkins or Azure Pipelines with plain `docker build --target` commands.

```yaml
name: payments-image
on:
  push:
    branches: [main]
jobs:
  image:
    runs-on: ubuntu-latest
    permissions:
      contents: read
      packages: write
    steps:
      - uses: actions/checkout@v5
      - uses: docker/setup-buildx-action@v3
      - uses: docker/login-action@v3
        with:
          registry: ghcr.io
          username: ${{ github.actor }}
          password: ${{ secrets.GITHUB_TOKEN }}
      - name: Run unit tests in the test stage
        uses: docker/build-push-action@v6
        with:
          context: .
          target: test
      - name: Build and push the runtime image
        uses: docker/build-push-action@v6
        with:
          context: .
          target: runtime
          push: true
          tags: ghcr.io/pinecart/payments:${{ github.sha }}
```

*Checked with actionlint and yamllint.*

- **setup-buildx-action:** creates a BuildKit builder that keeps its cache for the rest of the job, so the second build reuses layers from the first.
- **target: test:** builds only up to the test stage. Nothing is pushed, the step just passes or fails.
- **target: runtime:** builds the small image and pushes it, tagged with the commit SHA so every image maps to one commit.
- **permissions:** gives the built in token write access to packages and nothing more.

---

## 7. Anvi's Pipeline, Fixed Properly

Anvi rolled the change out over one week, one service at a time, starting with payments.

1. **Measure first:** note the image size, push time and pull time for each service.
2. **Split the Dockerfile:** a `build` stage on the Maven image and a `runtime` stage on `eclipse-temurin:21-jre`.
3. **Move tests inside:** add a `test` stage and run it with `--target test` in CI.
4. **Run as non root:** add a system user and a `USER` line in the runtime stage.
5. **Add a .dockerignore:** exclude `target/`, `.git` and `.env` so they never enter the build context.
6. **Compare and roll out:** check the new numbers, then repeat for the other ten services.

The payments image dropped from 1.12 GB to 318 MB. The push step went from about 6 minutes to under 2, and the full pipeline from 14 minutes to 7. The scanner report fell from 212 findings to 31, because the compilers and build tools were simply gone. New Kubernetes nodes started payments pods in about 25 seconds instead of nearly two minutes.

> 💡 **What changed**
> 
> The Java code did not change and the tests did not change. Anvi only drew a clear line between what is needed to build the app and what is needed to run it, and let Docker throw away everything on the build side.

---

## 8. Common Myths

**✅ Pros**

- Reality: a multi-stage build is still one Dockerfile and one docker build command.
- Reality: with BuildKit, stages the target does not need are skipped, so builds are often faster.
- Reality: interpreted languages gain too, by leaving out compilers, dev dependencies and caches.
- Reality: smaller images also mean fewer packages for scanners to flag and attackers to use.

**❌ Cons**

- Myth: multi-stage builds need extra scripts or a special CI plugin.
- Myth: more stages always make the build slower.
- Myth: multi-stage builds only help Go and Java.
- Myth: the only benefit is saving a little disk space.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using the build image as the final stage | The image is still huge with all the tools inside | End with a small runtime base such as a JRE or distroless |
| COPY --from of a whole folder | Source and caches sneak back into the final image | Copy only the exact artefact path you need |
| Relying on stage numbers like --from=0 | Adding a stage later silently copies from the wrong one | Name every stage with AS and use the names |
| Using scratch for a dynamically linked binary | The container fails at start with a file not found error | Build static with CGO_ENABLED=0 or use a distroless base |
| Running the runtime stage as root | Scanners flag it and Kubernetes policies may reject it | Create a user and add a USER line |

---

## 10. Interview Questions on This Topic

Multi-stage builds come up in almost every Docker or CI/CD round, often as a follow up to "how would you reduce image size?"

| Question | What a strong answer includes |
|---|---|
| What is a multi-stage build? | Several FROM lines, named stages, COPY --from, only the final stage is shipped |
| How do you reduce a Docker image size? | Multi-stage, small runtime base, .dockerignore, fewer layers, no dev dependencies |
| What does --target do? | Stops the build at a named stage, used for test or debug stages in CI |
| Does Docker build every stage? | BuildKit builds only stages the target depends on; the legacy builder built all of them |
| Scratch vs distroless? | Scratch is empty; distroless adds CA certificates, timezone data and a non root user but no shell |

#### A weak answer and a strong one

> A multi-stage build uses more than one stage to make the image smaller.

> A multi-stage build has several FROM lines in one Dockerfile. I compile in a stage based on the Maven image, run tests in a stage built from it, and copy only the jar into an eclipse-temurin JRE stage. In CI I call --target test first, then build the runtime target, which BuildKit serves mostly from cache. On our payments service that took the image from 1.1 GB to about 320 MB and cut the pipeline time in half.

The strong answer names the instructions, explains how the stages connect, shows how CI uses them and ends with a measured result.

---

## 11. Try This Today

You need about 30 minutes and Docker Desktop or any Linux machine with Docker. Everything here is free.

- **Start small:** create a Go hello world with `go mod init demo` and a `main.go` that prints a line.
- **Single stage first:** write a Dockerfile with only `FROM golang:1.25`, build it and note the size with `docker image ls`.
- **Go multi-stage:** add a second stage on `gcr.io/distroless/static-debian12:nonroot` and copy only the binary. Build again and compare.
- **Try a target:** add a stage that runs `go test ./...` and build it with `--target`. Then make a test fail and watch the build stop.
- **Look inside:** run `docker history` on both images and see which layers disappeared.

---

## 12. Key Takeaways

- A multi-stage build uses several FROM lines in one Dockerfile, and only the final stage becomes the shipped image.
- COPY --from moves just the artefact, so compilers, source and caches stay behind.
- Smaller images push and pull faster, start faster on new nodes and give scanners less to flag.
- --target lets CI run a test stage from the same Dockerfile, and BuildKit skips stages the target does not need.
- Pick the runtime base on purpose: JRE, Alpine, distroless or scratch, and run as a non root user.
- Next up is **Docker Layer Caching**, which shows how to order your Dockerfile and configure CI so unchanged layers are reused and builds take seconds instead of minutes.
