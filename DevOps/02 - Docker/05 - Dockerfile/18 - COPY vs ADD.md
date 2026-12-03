# COPY vs ADD

*Docker › Dockerfile*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-copy-vs-add

Aarav was a DevOps engineer at a lending startup in Chennai. The loans API was a Spring Boot service, and its Dockerfile had been written in a hurry two years earlier. It started with `ADD . /app`. Every push to main took 11 minutes to build, and the final image was 1.62 GB for an app whose JAR was 74 MB.

Then two things happened in one week. A security scan of the registry found a `.env` file with a staging database password baked into the image. And the nightly build broke at 2 AM because another `ADD` line downloaded a monitoring agent from a URL that always pointed to the latest release. The vendor had shipped a new major version, and the app crashed on start. Aarav's job was to clean this up, and it started with one question: when should a Dockerfile use COPY, and when ADD?

![Map of this topic. A black header node reads COPY vs ADD and points to six parts. COPY basics, local files and predictable. What ADD adds, URLs, archives and Git. Build context and .dockerignore. Flags that matter, chown, chmod, from and link. Choosing one, a simple decision. Interview questions, what they really ask.](../images/docker-copy-vs-add/1796022804524-757814775.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Two Instructions That Look the Same

> 💡 **In one line**
> 
> COPY puts files from your build context or another build stage into the image exactly as they are, while ADD does the same but can also download remote files, fetch Git repositories and automatically unpack local tar archives.

Both instructions take a source and a destination, and both create a new image layer. For a plain file or folder they produce the same result. The difference is everything ADD does on top, sometimes without you noticing.

| Feature | COPY | ADD |
|---|---|---|
| Copy local files and folders | Yes | Yes |
| Copy from another stage or image (--from) | Yes | No |
| Download a file from an HTTP or HTTPS URL | No | Yes |
| Clone a Git repository by URL | No | Yes, with BuildKit |
| Unpack a local tar, tar.gz, tar.bz2 or tar.xz | No, copies the archive as is | Yes, automatically |
| Verify a download with --checksum | Not needed | Yes, for remote sources |
| --chown, --chmod, --link | Yes | Yes |

> COPY does one thing. ADD does several things, and you only want them when you ask for them on purpose.

---

## 2. COPY in Practice

COPY is the instruction you will write most. Here is the basic shape and the rules that trip people up.

```dockerfile
FROM alpine:3.20
COPY certs.tar.gz /tmp/
ADD certs.tar.gz /etc/ssl/custom/
COPY --chmod=644 --link config/ /app/config/
COPY --from=nginx:1.27 /etc/nginx/nginx.conf /tmp/nginx.conf
```

*A small lab Dockerfile that shows the main behaviours side by side.*

- **Line 2:** COPY puts `certs.tar.gz` into `/tmp/` as a single archive file.
- **Line 3:** ADD sees a local tar archive and unpacks it, so `/etc/ssl/custom/` ends up with the certificate files, not the archive.
- **Line 4:** copies the *contents* of `config/`, not the folder itself, sets permissions and builds the layer independently of earlier layers.
- **Line 5:** copies one file straight out of the official nginx image without running it.

Two path rules are worth remembering. Sources are always relative to the build context, so `COPY ../secrets /x` fails. And when you copy several sources, the destination must end with a slash, like `COPY package.json package-lock.json ./`.

> **Note**
> 
> ADD decides whether to unpack by looking at the file's contents, not its name. A gzip tarball renamed to bundle.bin is still unpacked. A remote archive downloaded with ADD is not unpacked.

---

## 3. The Build Context and .dockerignore

COPY and ADD can only see files that were sent to the builder. When you run `docker build .`, the dot is the **build context**, and everything in it is sent to BuildKit unless `.dockerignore` excludes it.

![Build context flow in two rows. Top row: the project folder with code, .git, .env and target goes through .dockerignore, highlighted in yellow, which drops what you list, and becomes the build context sent to BuildKit. Bottom row: COPY picks files only from the context, and the result is a new image layer, cached by file contents, shown as the black final node.](../images/docker-copy-vs-add/1796022805318-454091594.png)

*Anything that passes .dockerignore can end up in the image with a careless COPY . or ADD .*

Aarav's repository had no `.dockerignore`. So `ADD . /app` pulled in the 880 MB `.git` folder, local build output in `target/` and the `.env` file. BuildKit shows the size of the context at the start of every build. This is from Aarav's Ubuntu 24.04 build runner before and after the fix; your sizes will differ.

```plaintext
 => [internal] load build context                                  38.2s
 => => transferring context: 912.40MB                              37.9s

 => [internal] load build context                                   0.3s
 => => transferring context: 2.18MB                                 0.2s
```

```plaintext
.git
.env
.env.*
target
*.log
.idea
.vscode
Dockerfile
.dockerignore
```

*.dockerignore: one pattern per line, matched from the root of the context.*

---

## 4. What ADD Does That COPY Cannot

#### Remote files

`ADD https://example.com/file /dest` downloads the file during the build. Downloaded files get permissions 600 by default, owned by root, which breaks an app that runs as a non root user. Without a checksum, the build silently changes whenever the remote file changes. That is exactly what broke Aarav's nightly build.

#### Git repositories

With BuildKit, ADD can take a Git URL with a tag or commit, such as `ADD https://github.com/org/repo.git#v1.4.0 /src`. The `.git` folder is left out unless you pass `--keep-git-dir=true`.

#### Local archives

ADD unpacks local tar files compressed with gzip, bzip2 or xz, as well as plain tar. This is handy when you ship a root file system or a vendor bundle as an archive. It is a surprise when you wanted the archive itself, which is why linters flag ADD for plain files.

```bash
hadolint Dockerfile
```

*hadolint is a free Dockerfile linter. This was the result on the old Dockerfile.*

```plaintext
Dockerfile:3 DL3020 error: Use COPY instead of ADD for files and folders
```

---

## 5. The Flags That Matter

| Flag | Works on | What it does |
|---|---|---|
| --chown=app:app | COPY and ADD | Sets owner and group of the copied files |
| --chmod=644 | COPY and ADD | Sets permissions in the same step, no extra RUN chmod layer |
| --from=build | COPY only | Copies from an earlier stage or any image |
| --link | COPY and ADD | Builds the layer independently so it can be reused when the base image changes |
| --checksum=sha256:... | ADD only | Fails the build if a remote file does not match the hash |
| --keep-git-dir=true | ADD only | Keeps .git when adding a Git repository |

A separate `RUN chown -R` after a COPY duplicates every file into a new layer, so the image can double in size. Setting ownership with `--chown` on the COPY itself avoids that.

---

## 6. Aarav's Fixed Dockerfile

The new Dockerfile uses a multi stage build, COPY for everything local and one deliberate ADD for the monitoring agent, pinned to a version and a hash.

```dockerfile
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /src
COPY pom.xml .
RUN mvn -B dependency:go-offline
COPY src ./src
RUN mvn -B package -DskipTests

FROM eclipse-temurin:21-jre
WORKDIR /app
RUN useradd --system --uid 10001 app
ADD --checksum=sha256:4f2a7c9e1b3d5f60718293a4b5c6d7e8f9a0b1c2d3e4f5061728394a5b6c7d8e --chmod=644 \
  https://github.com/open-telemetry/opentelemetry-java-instrumentation/releases/download/v2.10.0/opentelemetry-javaagent.jar \
  /opt/otel/opentelemetry-javaagent.jar
COPY --from=build --chown=app:app /src/target/loans-api.jar /app/app.jar
USER app
EXPOSE 8080
ENTRYPOINT ["java", "-javaagent:/opt/otel/opentelemetry-javaagent.jar", "-jar", "/app/app.jar"]
```

*The hash shown is a placeholder. Put the real SHA256 of the file you download.*

```bash
curl -fsSLO https://github.com/open-telemetry/opentelemetry-java-instrumentation/releases/download/v2.10.0/opentelemetry-javaagent.jar
sha256sum opentelemetry-javaagent.jar
```

*Run this once on your laptop to get the real hash for the --checksum flag.*

- **COPY pom.xml first:** dependencies are downloaded in their own layer, which stays cached until pom.xml changes.
- **COPY src after:** a code change only rebuilds from this line down.
- **ADD with a version and a hash:** the build is repeatable and fails loudly if the file ever changes.
- **--chmod=644:** the non root app user can read the agent, which a default 600 download would block.
- **COPY --from=build:** only the final JAR reaches the runtime image, not Maven or the source.

```bash
docker image ls loans-api
```

```plaintext
REPOSITORY   TAG      IMAGE ID       CREATED          SIZE
loans-api    after    41d0a8c3be19   3 minutes ago    318MB
loans-api    before   9c1e5b7a2f43   2 hours ago      1.62GB
```

Builds on a cached runner dropped from 11 minutes to about 3, the image went from 1.62 GB to 318 MB, and the next registry scan found no secrets. The agent stayed on v2.10.0 until the team chose to upgrade.

---

## 7. Choosing Between Them

![Decision flow. A black start node asks what you need in the image, then a yellow question asks whether it is local. If no, a white node says remote file or Git repo, use ADD with --checksum. If yes, a second yellow question asks whether it is a local tar to unpack. If no, a black node says COPY, the safe default. If yes, a white node says ADD, which extracts it on purpose.](../images/docker-copy-vs-add/1796022806055-515675091.png)

*Start with COPY and reach for ADD only when you want one of its extra powers.*

1. **Local files or folders:** use COPY.
2. **Files from a build stage or another image:** use `COPY --from`.
3. **A local tar you want unpacked:** ADD is fine, and the intent is clear.
4. **A remote file:** use ADD with `--checksum` and a pinned version URL, or `RUN curl` with a checksum check if you also need to process the file in the same layer.
5. **A Git repository:** ADD with a tag or commit, or clone in a build stage.

> 💡 **Make intent obvious**
> 
> The next engineer reading your Dockerfile should know what each line does without testing it. COPY says copy. ADD says something extra may happen. Use ADD only on lines where that extra thing is the point.

---

## 8. Common Myths

**✅ Pros**

- Reality: ADD has real uses, such as checked remote downloads and unpacking local archives.
- Reality: ADD only unpacks local archives; remote archives are saved as files.
- Reality: .dockerignore decides what COPY . can see, so it is your first line of defence.
- Reality: COPY --from works with any image, not only earlier stages in the same file.

**❌ Cons**

- Myth: ADD is deprecated and should never be used.
- Myth: ADD unpacks any archive, including ones it downloads from a URL.
- Myth: secrets are safe as long as the app never reads the .env file.
- Myth: COPY --from only works with named stages.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| COPY . . with no .dockerignore | .git, .env and build output end up in the image | Write .dockerignore before the Dockerfile |
| ADD for plain files | Archives get unpacked by surprise and linters complain | Use COPY unless you need ADD's extras |
| ADD from a latest URL | Builds change or break without any code change | Pin a version and add --checksum |
| COPY then RUN chown -R | Every file is duplicated into a second layer | Use COPY --chown in one step |
| COPY . before installing dependencies | Any code change reinstalls all dependencies | Copy the dependency file first, install, then copy the code |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the difference between COPY and ADD? | ADD also downloads URLs, adds Git repos and unpacks local tars; COPY only copies |
| Which one should you prefer and why? | COPY by default for predictability; ADD only for its specific features |
| Does ADD unpack a tar from a URL? | No, only local archives are unpacked |
| How do you keep secrets out of an image? | .dockerignore, never COPY .env, use build secrets or runtime env |
| What does COPY --from do? | Copies from a build stage or any image; the core of multi stage builds |

#### A weak answer and a strong one

> COPY copies files and ADD also copies files but can download from the internet.

> Both copy from the build context, but ADD also downloads remote files, fetches Git repos and unpacks local tar archives, and only COPY supports --from. I default to COPY so behaviour is predictable, and use ADD with --checksum when I want a pinned remote file. On one project a careless ADD . with no .dockerignore shipped a .env and 880 MB of .git; fixing that and moving to multi stage COPY took the image from 1.6 GB to about 300 MB.

The strong answer lists the real differences, gives a rule, covers the remote archive edge case and ends with measured results.

---

## 11. Try This Today

About 15 minutes with Docker Desktop or on a free tier Linux instance.

- **Make an archive:** `mkdir -p certs config && echo hi > certs/a.pem && echo x=1 > config/app.conf && tar czf certs.tar.gz certs`
- **Build the lab:** save the small Dockerfile from section 2 and run `docker build -t copylab .`
- **Compare:** `docker run --rm copylab ls -l /tmp /etc/ssl/custom /app/config` shows the archive in /tmp and the unpacked folder under /etc/ssl/custom.
- **Lint it:** run `hadolint Dockerfile`, then add the line `ADD config/ /app/config2/` and see DL3020 appear.
- **Check context size:** add a 100 MB dummy file, rebuild and watch *transferring context* grow, then list it in .dockerignore.

---

## 12. Key Takeaways

- COPY copies files from the build context or another stage, exactly as they are.
- ADD also downloads URLs, adds Git repos and unpacks local tar archives.
- Prefer COPY; use ADD only when one of its extras is the point, and pin remote files with --checksum.
- A good .dockerignore keeps .git, .env and build output out of the context and the image.
- --chown, --chmod and --from on COPY keep images small and builds clean.
- Next up is **RUN vs CMD**, which explains the difference between commands that run while building an image and the command that runs when a container starts.
