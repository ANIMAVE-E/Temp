# Multi-stage Images (Concept)

*Docker › Docker Images*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-multi-stage-images-concept

Dev worked on the platform team of a logistics startup in Gurugram that tracks about 9,000 delivery vans for e commerce brands. The core service, `fleet-api`, was written in Go and ran on a Kubernetes cluster on Amazon EKS. Its Docker image weighed 1.12 GB. Nobody had questioned that, because the Dockerfile had worked since the first day.

Then the Diwali sale arrived. Traffic tripled in an hour, the cluster autoscaler added 12 new nodes, and every new node had to pull that 1.12 GB image before a single pod could start. Pods sat in `ContainerCreating` for almost 2 minutes while delivery partners in four cities saw spinning loaders. The next week the security team ran a scanner over the image and found 340 known vulnerabilities, most of them in compilers, git and system libraries the running service never used.

The Go binary itself was 14 MB. Everything else in the image was the kitchen used to cook it. Multi-stage builds are how Dev threw the kitchen away and shipped only the meal.

![Map of this topic. A black header node named Multi-stage Images points to six parts. Build vs run, two different needs. Go, Node and Java, real Dockerfiles. Two keywords, FROM AS and COPY --from. Targets and skipping, test stages and --target. Size and security, 1.1 GB down to 15 MB. And interview questions, what they really ask.](../images/docker-multi-stage-images-concept/1796022615504-932972769.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Multi-stage Build Is

> 💡 **In one line**
> 
> A multi-stage build is a single Dockerfile with several FROM instructions, where early stages compile or bundle the app with full toolchains and only the final stage, holding just what the app needs to run, becomes the image you ship.

Building software and running software need very different things. Building a Go service needs the Go compiler, module downloads and source code. Running it needs one binary and maybe CA certificates. Building a React app needs Node.js and hundreds of MB of npm packages. Serving it needs a web server and a `dist` folder.

Before multi-stage builds arrived in Docker 17.05, teams kept two Dockerfiles and a shell script that copied files between them. Now one Dockerfile does it, and the extra stages cost nothing in the final image.

> Build with everything. Ship with almost nothing.

---

## 2. The Problem With a Single Stage

This is roughly the Dockerfile Dev inherited.

```dockerfile
FROM golang:1.25
WORKDIR /src
COPY . .
RUN go build -o /src/fleet-api ./cmd/api
EXPOSE 8080
CMD ["/src/fleet-api"]
```

*Single stage: the compiler, module cache and full source all stay inside the shipped image.*

- **Size:** the `golang` base image alone is several hundred MB. Add the module cache and source and you pass 1 GB.
- **Pull time:** every new node or new region downloads all of it before the pod starts.
- **Attack surface:** a shell, a compiler and package tools give an attacker who gets in plenty to work with.
- **Scanner noise:** vulnerability reports fill with packages the app never touches, so real issues get missed.

---

## 3. How Stages Work: FROM AS and COPY --from

Two keywords do all the work. `FROM image AS name` starts a new stage and gives it a name. `COPY --from=name` copies files out of that stage into the current one. Each `FROM` starts from a clean filesystem, so nothing leaks between stages unless you copy it explicitly.

![Two stages. Stage 1, build: FROM golang:1.25 AS build with the compiler, git and source code, then go build writes /out/fleet-api. Stage 2, final image: FROM distroless static with no shell and no compiler, then COPY --from=build where only the binary arrives. An arrow carries the binary from go build into the COPY step. The final stage produces a black node, fleet-api:1.4.0, about 15 MB, shipped. A dotted line from the build stage leads to a grey node: left behind, the toolchain and the source.](../images/docker-multi-stage-images-concept/1796022616211-55193908.png)

*Only what you name in COPY --from crosses into the final image. The rest of the build stage is thrown away.*

The image Docker tags is the **last stage** in the file, unless you choose another one with `--target`. Earlier stages still live in the build cache, which helps the next build, but they are never part of the image you push.

> **Note**
> 
> You can also copy from any image, not just a stage: `COPY --from=nginx:1.28-alpine /etc/nginx/nginx.conf /tmp/` pulls one file out of a public image. Stage numbers like `--from=0` work too, but names survive when someone adds a stage.

---

## 4. A Real Go Example

```dockerfile
FROM golang:1.25 AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -trimpath -ldflags="-s -w" -o /out/fleet-api ./cmd/api

FROM build AS test
RUN go test ./...

FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=build /out/fleet-api /fleet-api
EXPOSE 8080
ENTRYPOINT ["/fleet-api"]
```

*Three stages: build, test and the final distroless image.*

- **COPY go.mod go.sum first:** so module downloads stay cached until dependencies change, the habit from the image caching topic.
- **CGO_ENABLED=0:** builds a fully static binary that needs no C library, so it can run on a nearly empty base.
- **-trimpath and -ldflags="-s -w":** remove local file paths and debug symbols, which shrinks the binary.
- **FROM build AS test:** a stage that starts from the build stage and runs the tests. More on this in section 6.
- **distroless static nonroot:** a Google maintained base with CA certificates and timezone data but no shell or package manager, running as a non root user.

```bash
docker build -f Dockerfile.single -t fleet-api:single .
docker build -t fleet-api:multi .
docker image ls fleet-api --format "table {{.Tag}}\t{{.Size}}"
```

*Build both versions and compare sizes.*

On a Linux laptop with Docker Engine the comparison looks like this; your sizes will differ with Go version and dependencies.

```plaintext
TAG       SIZE
multi     15.2MB
single    1.12GB
```

---

## 5. The Same Idea in Other Stacks

A React or Vue frontend never compiles in the Go sense, but the bundler and its packages are just as useless at runtime.

```dockerfile
FROM node:24-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build

FROM nginx:1.28-alpine
COPY --from=build /app/dist /usr/share/nginx/html
EXPOSE 80
```

*Node builds the static files; nginx serves them. No Node.js ships to production.*

```dockerfile
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn -q dependency:go-offline
COPY src ./src
RUN mvn -q package -DskipTests

FROM eclipse-temurin:21-jre
WORKDIR /app
COPY --from=build /app/target/app.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
```

*Maven and the full JDK stay in the build stage; the final image only has a JRE and the jar.*

| Stack | Build stage | Final stage | What gets copied |
|---|---|---|---|
| Go | golang | distroless static or scratch | One static binary |
| React, Vue, Angular | node | nginx or caddy | The dist or build folder |
| Java with Maven | maven with a JDK | eclipse-temurin JRE | The jar file |
| .NET | mcr.microsoft.com/dotnet/sdk | mcr.microsoft.com/dotnet/aspnet | The publish output folder |
| Python | python with build tools | python slim | A virtualenv or built wheels |

---

## 6. Targets, Test Stages and Skipped Stages

BuildKit, the default builder since Docker Engine 23.0, works out which stages the target actually needs and skips the rest. That makes it safe to keep helper stages, like a test stage, in the same Dockerfile.

![Two commands and what they build. docker build --target test, the CI test job, builds the test stage, which runs go test. Plain docker build, the release job, builds the final stage, shown in black, distroless plus the binary. Both the test stage and the final stage point with a needs arrow to the yellow build stage, which runs go mod download and go build. Nothing points from the final stage to the test stage.](../images/docker-multi-stage-images-concept/1796022617007-995904936.png)

*Each command builds only the stages its target needs. The release build never touches the test stage.*

```bash
docker build --target test -t fleet-api:test .
docker build -t fleet-api:1.4.0 .
```

*The first command stops at the test stage and fails if any test fails. The second builds the shipped image and skips the tests.*

In CI, Dev's pipeline runs the first command as the test job and the second as the release job. Both share the same cached build stage, so the second build is quick.

---

## 7. Dev's Image, Rebuilt Properly

1. **Measure:** `docker image ls` showed 1.12 GB, and `docker history fleet-api:old` showed most of it came from the Go toolchain.
2. **Split build and run:** moved compilation into a `build` stage and made distroless static the final base.
3. **Build a static binary:** added `CGO_ENABLED=0` so the binary needs no C library at runtime.
4. **Add a test stage:** `FROM build AS test` so CI runs tests with `--target test`.
5. **Rescan:** the vulnerability scanner went from 340 findings to a handful in the base image.
6. **Load test the scale out:** new nodes pulled the 15 MB image in about 2 seconds, and pods were ready well before the old 2 minutes.

> 💡 **What changed**
> 
> The Go code did not change at all. Dev only stopped shipping the compiler along with the program, and that one decision fixed pull time, image size and most of the security report together.

At the next sale, the autoscaler added 15 nodes and the delivery app never showed a loader long enough for anyone to complain.

---

## 8. Common Myths

**✅ Pros**

- Reality: only the last stage, or the one named by --target, becomes the image.
- Reality: interpreted languages gain too, by leaving build tools and dev packages behind.
- Reality: BuildKit skips stages the target does not need, so extra stages cost nothing.
- Reality: you debug a distroless app with logs, metrics or a debug sidecar, not by SSH into the container.

**❌ Cons**

- Myth: every stage in the Dockerfile ends up inside the final image.
- Myth: multi-stage builds only help compiled languages like Go and Java.
- Myth: adding a test stage slows down every normal build.
- Myth: an image without a shell is impossible to debug.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Building Go with CGO on and shipping on scratch | Binary fails with a missing library or file not found | Set CGO_ENABLED=0 or use a base with glibc |
| COPY --from with the wrong path | Build fails or ships an empty folder | Check the exact output path the build stage writes |
| Copying the whole /app from the build stage | node_modules and source sneak back in | Copy only dist, the binary or the jar |
| Unnamed stages with --from=0 | Adding a stage silently changes what is copied | Name every stage with AS |
| Using a full OS image as the final base | Size and vulnerabilities come back | Pick slim, distroless or a runtime only image |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a multi-stage build? | Several FROM stages, only the last or the target becomes the image |
| How do you move files between stages? | COPY --from with a stage name, or even an external image |
| Why does it improve security? | No compiler, shell or package manager in the shipped image, fewer CVEs |
| What does --target do? | Builds up to a named stage, useful for test or dev stages |
| Why might a Go binary fail on scratch? | Dynamic linking with CGO, missing CA certificates or timezone data |

#### A weak answer and a strong one

> Multi-stage builds make images smaller by using multiple FROM lines.

> A multi-stage build separates the build environment from the runtime. I compile in a golang stage, then COPY --from=build only the static binary into distroless, so the compiler and source never ship. BuildKit skips stages the target does not need, so I keep a test stage and run it with --target test in CI. On our fleet service that took the image from 1.12 GB to 15 MB and cut most scanner findings.

---

## 11. Try This Today

This needs Docker and about 20 minutes. It is completely free.

- **Create a tiny Go app:** a `main.go` that starts an HTTP server on port 8080, plus `go mod init demo`.
- **Build single stage:** with `FROM golang:1.25` and note the size in `docker image ls`.
- **Rewrite as multi-stage:** using the Go example above with `gcr.io/distroless/static-debian12:nonroot`.
- **Compare:** run both with `docker run -p 8080:8080`, then compare sizes and try `docker exec` with `sh` on each.
- **Add a test stage:** write one test, then run `docker build --target test .` and break the test on purpose.

---

## 12. Key Takeaways

- Build and run need different things, so they belong in different stages.
- FROM image AS name starts a stage, COPY --from=name copies only what you choose.
- Only the last stage, or the --target stage, becomes the image you ship.
- BuildKit skips stages the target does not need, so test stages are free.
- Smaller final images pull faster, scale faster and give scanners far less to flag.
- Next up is **What is a Container?**, which starts the containers module by showing what actually runs when you start one of these images.
