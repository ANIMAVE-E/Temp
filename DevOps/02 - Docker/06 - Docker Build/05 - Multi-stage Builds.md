# Multi-stage Builds

*Docker › Docker Build*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-multi-stage-builds

Atharv was a backend engineer at an insurance tech company in Chennai that processed about 18,000 motor claims a day. The claims service was a Spring Boot app running on an Amazon EKS cluster. Its Dockerfile was eight lines long: start from a Maven image, copy the whole repo, run `mvn package`, and start the jar. It worked, so nobody looked at it for two years.

Then three things happened in one month. During a rain triggered claims spike, new nodes took over 70 seconds to pull the 874 MB image, so autoscaling lagged while customers saw timeouts. A Trivy scan flagged 41 high severity vulnerabilities, most of them in build tools the running app never used. And the security team found that the image still held the complete source code and a 300 MB Maven cache. Atharv's lead asked one question in the review: "Why does production need a compiler?" It did not. The answer was a multi-stage build.

![Map of this topic. At the top is a black header node, Multi-stage Builds. It points to a dashed box with six parts. What a stage is, FROM with AS name. Moving files across with COPY --from. How BuildKit runs them, including skipped and parallel stages. Test and debug stages with docker build --target. Other stacks such as Node, Python, Go and frontend apps. And Atharv's claims service, which went from 874 MB down to 331 MB.](../images/docker-multi-stage-builds/1796023143424-807626294.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Multi-stage Build Is

> 💡 **In one line**
> 
> A multi-stage build is a Dockerfile with more than one FROM instruction, where early stages compile and test the app with full tooling, and the final stage copies in only the finished output, so the shipped image contains what the app needs to run and nothing else.

Each `FROM` starts a new stage with a fresh filesystem. You name a stage with `AS`, and a later stage can pull specific files out of it with `COPY --from=name`. Everything you do not copy stays behind. When you run `docker build` without options, the image you get is the last stage in the file.

The idea is simple, but it replaces something teams used to do by hand: a separate build script that compiled on the CI machine, then a second Dockerfile that copied the artifact in. That pattern was often called the builder pattern. Multi-stage builds put both halves in one file, built by one command.

---

## 2. What a Single Stage Costs You

| Problem | Single stage image | Multi-stage image |
|---|---|---|
| Size | JDK, Maven, sources and cache: 874 MB | JRE and one jar: 331 MB |
| Pull time on a new node | Over 70 seconds during the spike | Around 25 seconds on the same nodes |
| Vulnerability surface | Compilers, git, curl and build plugins | Only the runtime and its libraries |
| Source code exposure | Full source and test files inside | Compiled jar only |
| Who can run tests | Tests run on whatever JDK the CI machine has | Tests run inside the same pinned image |

Size is the number people notice first, but the bigger wins are security and consistency. An attacker who gets a shell in a container without a compiler, package manager or source code has far less to work with.

---

## 3. The Claims Service Dockerfile

Here is the Dockerfile Atharv wrote. It has three stages: `build`, `test` and `runtime`. The project's `pom.xml` sets the jar's final name to `claims-service`.

```dockerfile
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /src
COPY pom.xml .
RUN mvn -B -q dependency:go-offline
COPY src ./src
RUN mvn -B -q package -DskipTests

FROM build AS test
RUN mvn -B test

FROM eclipse-temurin:21-jre-noble AS runtime
WORKDIR /app
RUN groupadd --system --gid 10001 app && useradd --system --uid 10001 --gid app app
COPY --from=build /src/target/claims-service.jar app.jar
USER 10001
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
```

*Three stages in one file. Only the runtime stage becomes the shipped image.*

- **FROM maven:3.9-eclipse-temurin-21 AS build:** a full JDK 21 plus Maven. Copying `pom.xml` first and downloading dependencies means that layer stays cached until the dependencies change.
- **FROM build AS test:** starts from the finished build stage, so it already has the code and the dependencies, then runs the test suite.
- **FROM eclipse-temurin:21-jre-noble AS runtime:** a Java runtime only, on Ubuntu 24.04. No Maven, no javac.
- **COPY --from=build:** the only bridge between stages. One jar crosses over, and nothing else does.
- **USER 10001:** a non root user created in the runtime stage, so the app never runs as root.

![The build stage holds the JDK, Maven, sources and cache. A solid arrow leads to COPY --from=build, in yellow, which moves one 62 MB jar file. A dotted arrow leads to a grey box: left behind are the compiler, sources and the .m2 cache. Separately, the runtime stage uses the temurin 21 JRE base. Both the copied jar and the runtime stage feed into the final image, in black, which is 331 MB with no build tools.](../images/docker-multi-stage-builds/1796023145199-405056299.png)

*Only the files you name in COPY --from cross into the final image.*

---

## 4. How BuildKit Decides What to Build

BuildKit, the default builder in current Docker, reads the whole Dockerfile as a graph of stages. It starts from the target stage and builds only the stages that target depends on. Stages that nothing depends on are skipped completely, and stages that do not depend on each other run in parallel.

![Stage graph from top to bottom. The build stage, in yellow, holds the JDK, Maven, source and jar. Two arrows leave it. One goes to the test stage, which starts FROM build and runs mvn test, and from there to a grey note: built only with --target test. The other goes to the runtime stage, in black, a JRE base plus the jar, and from there to a note: built by default, the last stage in the file.](../images/docker-multi-stage-builds/1796023144367-165617114.png)

*A plain docker build builds build and runtime. The test stage runs only when you target it.*

This catches many people. In Atharv's file, `runtime` does not depend on `test`, so a plain `docker build .` never runs the tests at all. That is a feature, not a bug. It lets CI run tests as a separate, explicit step.

```bash
docker build --target test -t claims-service:test .
docker build -t claims-service:1.8.0 .
docker image ls claims-service
```

*The first command builds build and test. The second builds runtime and reuses the cached build stage.*

On Atharv's CI runner the end of the test build and the final listing looked like this. Your timings, IDs and sizes will differ.

```plaintext
#11 [test 1/1] RUN mvn -B test
#11 52.84 [INFO] Tests run: 186, Failures: 0, Errors: 0, Skipped: 0
#11 53.02 [INFO] BUILD SUCCESS
#11 DONE 54.1s

REPOSITORY       TAG       IMAGE ID       CREATED          SIZE
claims-service   1.8.0     4c1f0e9a7b22   9 seconds ago    331MB
claims-service   test      7d2a6b1f03e5   40 seconds ago   912MB
claims-service   1.7.3     9e83d2b51a07   3 days ago       874MB
```

> **Note**
> 
> If you want every plain build to fail on a broken test, make the final stage depend on the test stage, for example by copying a small report file out of it with COPY --from=test. Then BuildKit has to run the test stage first.

---

## 5. More Things COPY --from Can Do

- **Copy from an external image:** `COPY --from=nginx:1.27-alpine /etc/nginx/nginx.conf /tmp/nginx.conf` pulls one file out of any image without making it a stage.
- **Reference a stage by number:** `COPY --from=0` means the first stage. It works, but it breaks silently when someone adds a stage above, so always use names.
- **Start a stage from another stage:** `FROM build AS test` reuses everything the build stage did, instead of repeating it.
- **Copy several paths:** list several sources in one `COPY --from`, or use one line per path, but always name exact paths.

---

## 6. The Same Pattern in Other Stacks

| Stack | Build stage | Final stage | What crosses over |
|---|---|---|---|
| Java | maven or gradle with a JDK | eclipse-temurin JRE | The jar |
| Go | golang | distroless static or scratch | One static binary |
| React or Vue frontend | node | nginx alpine | The dist folder of static files |
| Node.js API | node with dev dependencies | node slim with production dependencies | Compiled JS and prod node_modules |
| Python | python with build tools, creates a venv | python slim | The virtual environment folder |

A frontend app is the most dramatic case, because the final image needs no Node.js at all, only a web server and some static files.

```dockerfile
FROM node:22-alpine AS web
WORKDIR /web
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build

FROM nginx:1.27-alpine
COPY --from=web /web/dist /usr/share/nginx/html
```

*The build stage with node_modules can be over 1 GB. The final nginx image is usually well under 100 MB.*

---

## 7. Debugging a Stage

When the final image is small and has no shell tools, debugging gets harder. Build an intermediate stage instead and look inside it.

```bash
docker build --target build -t claims-service:debug .
docker run --rm -it claims-service:debug ls -lh /src/target
```

*Stop at the build stage and list what it produced.*

```plaintext
total 62M
-rw-r--r-- 1 root root  62M Nov 30 06:41 claims-service.jar
-rw-r--r-- 1 root root 6.1K Nov 30 06:41 claims-service.jar.original
drwxr-xr-x 3 root root 4.0K Nov 30 06:41 classes
drwxr-xr-x 3 root root 4.0K Nov 30 06:41 maven-archiver
```

This is how Atharv confirmed the exact jar path before writing the `COPY --from` line. A wrong path fails the build with a clear "not found" error, which is much better than a broken image.

---

## 8. Atharv's Rollout

1. **Measure first:** `docker image ls` showed 874 MB, and a Trivy scan listed 41 high severity findings.
2. **Split the Dockerfile:** build, test and runtime stages, with a JRE base for runtime.
3. **Check the jar path:** build with `--target build` and list `/src/target`.
4. **Change CI:** run `docker build --target test` first, then build and push the runtime image.
5. **Scan again:** the new image had 6 high findings, all in the JRE base, fixed by a newer base image tag.
6. **Watch the next spike:** image pulls on new nodes dropped from over 70 seconds to about 25.

The next monsoon week brought a bigger claims spike than before, and new pods were serving traffic before the queue had time to grow. The app code had not changed at all.

> 💡 **What changed**
> 
> The build still uses a JDK and Maven. They simply stopped travelling to production. A multi-stage build separates what you need to make the app from what you need to run it.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: only the target stage becomes the image; earlier stages are not shipped.
- Reality: with BuildKit, stages the target does not need are skipped, so a test stage may never run.
- Reality: a slim runtime base still needs a security scan and regular updates.
- Reality: a stage can start FROM another stage and reuse its work.

**❌ Cons**

- Myth: every stage adds its layers to the final image.
- Myth: every stage in the Dockerfile always runs on every build.
- Myth: once the image is small, it is automatically secure.
- Myth: each stage must start from a public image.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting tests in a stage nothing depends on | Tests silently never run | Run --target test in CI or depend on the test stage |
| COPY --from=builder . . | The whole build stage lands in the final image | Copy only the exact artifact path |
| Using --from=0 | Adding a stage on top breaks the copy | Name every stage with AS |
| Same heavy base for every stage | Final image still has the compiler | Use a JRE, slim or distroless base for the last stage |
| Forgetting the user in the final stage | The app runs as root | Create a user and set USER in the runtime stage |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a multi-stage build? | Several FROM stages; build tools in early stages, only artifacts copied to the final one |
| How do files move between stages? | COPY --from=stage name, or an external image name |
| What does --target do? | Builds up to a named stage, useful for tests and debugging |
| Does every stage always build? | No, BuildKit builds only stages the target depends on, in parallel where possible |
| Why not just delete the compiler in a later RUN? | Earlier layers still hold it; the image does not shrink |

#### A weak answer and a strong one

> Multi-stage builds make the image smaller by using more than one FROM.

> I use one stage with the full JDK and Maven to build the jar, a test stage that starts FROM build and runs the suite, and a runtime stage on a JRE base that copies only the jar with COPY --from. CI runs --target test first, because BuildKit skips stages the target does not need. On a claims service this took the image from 874 MB to 331 MB, cut high severity findings from 41 to 6 and made node scale-out much faster.

The strong answer shows the stage design, knows about BuildKit skipping stages, and talks about security and pull time, not only size.

---

## 11. Try This Today

About 20 minutes on Docker Desktop, or free in the browser on Play with Docker.

- **Create a tiny app:** for example a React app with `npm create vite@latest`, or any small Go or Java project you have.
- **Build it single stage:** with one FROM that runs the build and serves the result, then note the size with `docker image ls`.
- **Rewrite it multi-stage:** using the frontend Dockerfile in section 6, then compare the sizes.
- **Add a test stage:** and confirm that a plain build skips it while `--target test` runs it.

---

## 12. Key Takeaways

- Each FROM starts a new stage, and only the target stage, by default the last one, becomes the image.
- COPY --from moves exact files between stages; everything else is left behind.
- BuildKit builds only the stages the target needs, so test stages need --target or a dependency.
- Smaller final images pull faster, expose fewer vulnerabilities and do not ship source code.
- Name every stage and keep the runtime base as small as the app allows.
- Next up is **Build Arguments**, which shows how ARG and --build-arg let one Dockerfile take versions and settings at build time, and why secrets never belong in them.
