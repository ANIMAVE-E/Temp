# Build Process

*CI/CD › CI Pipeline*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-build-process

Shanaya ran DevOps for a logistics software company in Gurugram. Its route planning service told about 3,000 warehouse staff across 40 hubs which truck should carry which parcel. Releases were simple and scary: a senior developer built the JAR on a laptop, copied it to six EC2 servers with `scp`, and restarted the service.

One Thursday at 6:40 PM, peak dispatch time, a developer who had recently upgraded the laptop to JDK 21 built the release. The servers still ran Java 17. The service crashed on startup on all six servers with `UnsupportedClassVersionError`. Rolling back took 25 minutes because nobody was sure which JAR was the last good one, and about 1,800 shipments missed their dispatch slot. In the review the CTO asked one question: which commit is running in production right now? Nobody could answer. Shanaya's job was to make sure no laptop ever built a release again.

![Map of this topic. A black header node reads Build Process and points to six parts. What a build is, turning code into an artifact. Container builds, a multi stage Dockerfile. Inside a build, compile, package and label. Shanaya's outage, a laptop built JAR. Real build commands, Maven, Go and Vite. And interview questions, what they really ask.](../images/ci-cd-build-process/1796024473859-190109037.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Build Step Is

> 💡 **In one line**
> 
> The build step turns checked out source code and its installed dependencies into a runnable artifact, such as a JAR, a binary, a bundle of static files or a container image, on a clean CI runner with pinned tools, and labels it so you always know which commit it came from.

Source code as written is usually not what runs in production. Java compiles to bytecode and is packaged into a JAR. Go compiles to a single binary. TypeScript is transpiled to JavaScript and bundled. Almost every service then gets wrapped in a container image.

The build is also the first real quality gate. A missing method, a type error or a broken import fails here, in a minute or two, long before any test or user sees it. The rule every CI tool follows is simple: if a command exits with a non zero code, the step fails and the pipeline stops.

> Build once, in CI, from a known commit. Then deploy those exact bytes everywhere.

---

## 2. What "Build" Means in Each Ecosystem

| Stack | Typical CI command | Artifact produced | Where it lands |
|---|---|---|---|
| Java with Maven | ./mvnw -B -ntp package | JAR file | target/ |
| Java with Gradle | ./gradlew build | JAR file | build/libs/ |
| Go | go build -o bin/app ./cmd/app | Single static binary | bin/ |
| React or Vue with Vite | npm run build | HTML, JS and CSS bundle | dist/ |
| Python library | python -m build | Wheel and source archive | dist/ |
| .NET | dotnet publish -c Release | DLLs or a self contained app | bin/Release/ |
| Any service | docker build | Container image | Local image store, then a registry |

Notice the `./mvnw` and `./gradlew`. These are **wrapper scripts** committed to the repo. They download the exact Maven or Gradle version the project expects, so the runner, the laptop and the Dockerfile all use the same build tool version.

---

## 3. Inside a Build

![Build flow in two rows. First row: source and dependencies, already checked out and installed. Compile, or transpile and bundle, highlighted in yellow. Stop on errors, any non zero exit code. Second row: package into a JAR, binary, dist folder or image, also yellow. Label it with a version and the commit SHA. The build artifact, ready for tests, shown in black.](../images/ci-cd-build-process/1796024474890-514954219.png)

*Every ecosystem follows the same shape: compile, stop on errors, package, label.*

- **Compile:** turn source into something the runtime understands. Errors like *cannot find symbol* or *TS2322* stop the build here.
- **Package:** bundle the output with its resources into one file or folder: a fat JAR, a binary, a `dist` folder or an image layer.
- **Label:** embed a version and the commit SHA, through a file name, a build flag or an image tag, so the artifact can always be traced back.
- **Hand over:** the artifact is passed to the test stage and later stored, so the same bytes are tested and deployed.

---

## 4. Build Commands You Will Actually Run

#### A Java service in GitHub Actions

```yaml
name: build
on:
  push:
    branches: [main]
  pull_request:

permissions:
  contents: read

jobs:
  build:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-java@v5
        with:
          distribution: temurin
          java-version: '21'
          cache: maven
      - name: Compile and package
        run: ./mvnw -B -ntp package -DskipTests
      - name: Show the artifact
        run: ls -lh target/*.jar
```

*setup-java pins the JDK, the Maven wrapper pins Maven, and -DskipTests leaves testing to the next stage.*

A successful run ends like this on a GitHub hosted runner; the size and time will differ for your project.

```plaintext
[INFO] --- jar:3.4.1:jar (default-jar) @ route-service ---
[INFO] Building jar: /home/runner/work/route-service/route-service/target/route-service-1.8.0.jar
[INFO] --- spring-boot:3.4.1:repackage (repackage) @ route-service ---
[INFO] ------------------------------------------------------------------------
[INFO] BUILD SUCCESS
[INFO] ------------------------------------------------------------------------
[INFO] Total time:  52.318 s
-rw-r--r-- 1 runner docker 48M Nov 30 10:42 target/route-service-1.8.0.jar
```

And a broken commit fails fast with the file and line number:

```plaintext
[ERROR] COMPILATION ERROR :
[ERROR] /home/runner/work/route-service/route-service/src/main/java/com/shipfast/route/RouteController.java:[42,31] cannot find symbol
  symbol:   method findByHub(java.lang.String)
  location: interface com.shipfast.route.RouteRepository
[INFO] BUILD FAILURE
Error: Process completed with exit code 1.
```

To stop Shanaya's exact outage at the source, pin the bytecode level in `pom.xml` with `<maven.compiler.release>21</maven.compiler.release>` and make sure the runtime image uses the same Java version.

#### A Go service

```bash
GIT_SHA=$(git rev-parse --short HEAD)
CGO_ENABLED=0 go build -trimpath -ldflags="-s -w -X main.version=${GIT_SHA}" -o bin/tracker ./cmd/tracker
file bin/tracker
```

*CGO_ENABLED=0 gives a static binary, -trimpath removes local paths, and -X writes the commit SHA into a version variable.*

```plaintext
bin/tracker: ELF 64-bit LSB executable, x86-64, version 1 (SYSV), statically linked, stripped
```

#### A frontend with Vite

```bash
npm run build
```

*The build script in package.json usually runs tsc for type checks and then vite build.*

```plaintext
vite v7.1.5 building for production...
✓ 412 modules transformed.
dist/index.html                  0.62 kB │ gzip:  0.38 kB
dist/assets/index-BvX1q2Lk.css  18.40 kB │ gzip:  4.12 kB
dist/assets/index-C7d9fK2a.js  246.85 kB │ gzip: 78.30 kB
✓ built in 3.84s
```

---

## 5. Container Builds

Most teams ship a container image, not a bare JAR. A **multi stage Dockerfile** builds with the full JDK and ships only the small runtime, so build tools never reach production.

```dockerfile
FROM eclipse-temurin:21-jdk AS build
WORKDIR /src
COPY .mvn/ .mvn/
COPY mvnw pom.xml ./
RUN ./mvnw -B -ntp dependency:go-offline
COPY src/ src/
RUN ./mvnw -B -ntp package -DskipTests

FROM eclipse-temurin:21-jre
WORKDIR /app
RUN useradd --system --uid 10001 app
COPY --from=build /src/target/route-service-*.jar app.jar
USER 10001
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
```

*Dependencies are fetched in their own layer before the source is copied, so a code change does not download them again.*

```bash
GIT_SHA=$(git rev-parse --short HEAD)
docker build -t "ghcr.io/shipfast/route-service:${GIT_SHA}" .
```

*Tag the image with the commit SHA, never only with latest.*

```plaintext
[+] Building 96.4s (15/15) FINISHED                                docker:default
 => [build 5/7] RUN ./mvnw -B -ntp dependency:go-offline                41.2s
 => [build 7/7] RUN ./mvnw -B -ntp package -DskipTests                   38.9s
 => [stage-1 4/4] COPY --from=build /src/target/route-service-*.jar app.jar  0.3s
 => exporting to image                                                    1.1s
 => => naming to ghcr.io/shipfast/route-service:3f9c2a1                  0.0s
```

![Build once and promote, in two rows. First row: commit 3f9c2a1 merged to main. CI builds once with a pinned JDK 21, in yellow. The registry holds route-service tagged 3f9c2a1, also yellow. Second row: staging runs the same image, production runs the same image, and the result in black is traceable, because the tag points to the commit.](../images/ci-cd-build-process/1796024475564-750973039.png)

*The artifact is built one time; every environment after that receives the same bytes.*

---

## 6. Reproducible and Fast Builds

A good build gives the same result for the same commit, on any runner, on any day. These habits get you there.

- **Pin the toolchain:** set the JDK, Node or Go version in the pipeline, and use wrapper scripts for Maven and Gradle.
- **Install from lock files:** the previous topic made dependencies repeatable; the build relies on that.
- **Run non interactively:** flags like `-B` for Maven stop the build waiting for input that will never come.
- **Never build on a laptop for release:** local builds are for feedback only. Release artifacts come from CI.
- **Cache wisely:** cache dependency downloads and use Docker layer order or BuildKit caching, but never cache final outputs between different commits.
- **Keep it fast:** a build under 5 minutes keeps developers waiting less; split huge builds by module if needed.

> 💡 **Why build once matters**
> 
> If staging and production each rebuild from source, they can get different dependency downloads, base images or tool versions. Building one artifact per commit and promoting it means what you tested is exactly what you ship.

---

## 7. Shanaya's Pipeline, Fixed Properly

1. **Move the build to CI:** every push to main builds on a GitHub hosted runner. Laptop builds were banned for releases.
2. **Pin Java everywhere:** `setup-java` with Temurin 21, `maven.compiler.release` set to 21, and the runtime image moved to `eclipse-temurin:21-jre`.
3. **Use the wrapper:** the Maven wrapper was committed so Maven itself was the same version on every machine.
4. **Build an image:** the multi stage Dockerfile produced an image tagged with the short commit SHA and pushed it to the registry.
5. **Promote, do not rebuild:** staging and production pulled the same tag, so the CTO's question now had a one line answer.
6. **Speed it up:** Maven caching and the dependency layer cut the warm build from about 4 minutes to 1 minute 50 seconds.

Three months later a developer pushed a commit that called a repository method nobody had written yet. The build failed in CI in 70 seconds, nothing reached the servers, and the 40 hubs never noticed. Rollbacks now meant deploying the previous SHA tag, which took under 3 minutes.

---

## 8. Common Myths

**✅ Pros**

- Reality: release artifacts should only come from CI, built from a known commit.
- Reality: building once and promoting is safer than rebuilding per environment.
- Reality: a failed build is cheap feedback that protects every later stage.
- Reality: interpreted languages still have build steps: bundling, type checks, wheels, images.

**❌ Cons**

- Myth: if it builds on my laptop, it is fine to ship.
- Myth: rebuilding for each environment makes the build fresher and better.
- Myth: a red build is an annoyance that slows the team down.
- Myth: Python and JavaScript projects do not need a build step.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using whatever JDK or Node the runner has | The version changes under you and builds break or differ | Pin it with setup-java, setup-node or a toolchain file |
| Tagging images only as latest | Nobody can tell which commit is deployed | Tag with the commit SHA, plus a version if you like |
| Rebuilding for staging and production | Production runs bytes nobody tested | Build once and promote the same artifact |
| Single stage Dockerfile with the full JDK | Huge images that ship build tools | Use a multi stage build with a JRE runtime |
| Hiding errors with \|\| true | Broken builds pass and fail later in deploy | Let non zero exit codes fail the step |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What happens in the build stage? | Compile, fail on errors, package and label an artifact from one commit |
| What is an artifact? | The built output, such as a JAR, binary, bundle or image, stored and promoted |
| Why build once and deploy many? | Tested bytes equal shipped bytes, no drift between environments |
| How do you make builds reproducible? | Pinned toolchains, wrappers, lock files, clean runners, SHA labels |
| Why use a multi stage Dockerfile? | Build tools stay in the build stage, the runtime image is small and safer |

#### A weak answer and a strong one

> The build stage compiles the code. We run mvn package and then deploy the JAR.

> The build stage turns one commit into one artifact on a clean runner with pinned tools: setup-java with Temurin 21, the Maven wrapper and batch mode. It fails fast on any compile error, then a multi stage Dockerfile produces an image tagged with the commit SHA. We promote that same image through staging and production. I set this up after a laptop built JAR with the wrong Java version took down a service for 25 minutes.

The strong answer names the artifact, the pinning, the traceability and a real failure that the setup prevents.

---

## 11. Try This Today

About 30 minutes, free, with a GitHub account and Docker Desktop or Podman installed locally.

- **Generate a project:** create a Spring Boot project at start.spring.io with Maven and Java 21, or use any small Go or Vite app you have.
- **Build locally:** run `./mvnw -B -ntp package` and find the JAR in `target/`.
- **Break it:** rename a method call so it no longer compiles and read the error with file and line number.
- **Add CI:** push the workflow from section 4 to a public repo and watch the build step on the Actions tab.
- **Containerise:** add the multi stage Dockerfile, build it tagged with `git rev-parse --short HEAD` and compare the image size with a single stage JDK image.

---

## 12. Key Takeaways

- The build turns source and dependencies into a labelled, runnable artifact on a clean CI runner.
- Any non zero exit code fails the build, making it the first fast quality gate.
- Pin toolchains with setup actions and wrapper scripts so every machine builds the same way.
- Multi stage Dockerfiles keep build tools out of production images; tag images with the commit SHA.
- Build once and promote the same artifact through every environment.
- Next up is **Unit Testing**, which runs fast, focused tests against the freshly built code before anything moves further down the pipeline.
