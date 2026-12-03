# Image Optimization

*Docker › Docker Build*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-image-optimization

Krishna was the only DevOps engineer at an edtech startup in Pune that runs online mock tests for engineering entrance exams. The core service, `quiz-api`, was a FastAPI app running on Amazon ECS with Fargate. Its Docker image weighed 1.46 GB. Nobody worried about it, because the pipeline was green and the app worked.

Then came the morning a big mock test went live for 40,000 students at 10 AM sharp. ECS auto scaling asked for 30 new tasks. Fargate does not keep a warm image cache between tasks, so every single task pulled all 1.46 GB from Amazon ECR before uvicorn could even start. Tasks took close to 3 minutes to become healthy, and for those minutes students saw a spinning loader and a flood of 502 errors. The support inbox got 1,100 emails before lunch.

The same week, the security team ran a scanner over the image and reported more than 600 known vulnerabilities, most of them in compilers and libraries the running app never touched. Krishna had two problems that turned out to be one problem: the image was carrying far too much.

![Map of this topic. A black header node named Image Optimization points to six parts. Measure first, with docker images, history and dive. Smaller base images: slim, alpine and distroless. Layers and cleanup: one RUN, no caches. Multi-stage for Python, where build tools stay behind. Krishna's 1.46 GB image, fixed step by step. And interview questions, what they really ask.](../images/docker-image-optimization/1796022968656-619945593.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Image Optimization Means

> 💡 **In one line**
> 
> Image optimization is the habit of shipping only what the app needs at runtime, by measuring the image, choosing a lean base, keeping caches and build tools out of the final layers, and ordering the Dockerfile so rebuilds stay fast.

Every earlier topic in this module gave you one tool: base images, layers, caching, `.dockerignore`, multi-stage builds. Optimization uses all of them together as a short checklist you run whenever a Dockerfile is written or reviewed.

There are two goals, and they pull in the same direction. A **smaller** image pulls faster, costs less to store and has fewer packages for attackers and scanners to worry about. A **faster to build** image keeps CI quick because Docker can reuse cached layers instead of redoing work.

> If the running app never uses it, it should not be in the image.

---

## 2. Why Image Size Actually Matters

Size sounds like vanity until you see where it shows up.

| Where size hurts | What happens with a 1.46 GB image | Why it matters |
|---|---|---|
| Scaling out | Every new Fargate task or new Kubernetes node pulls the full image | Slow start exactly when traffic spikes |
| CI pipelines | Every push uploads changed layers, every test job pulls them | Longer builds, slower feedback |
| Registry storage | Hundreds of tags each hold unique layers | Amazon ECR and other registries charge per GB stored |
| Network transfer | Pulls across regions or over NAT gateways | Data transfer and NAT processing cost money |
| Security | Compilers, shells and extra libraries ship to production | More CVEs to triage, more tools for an attacker |

A vulnerability scanner reports every outdated package, used or not. When 600 findings come from packages that only existed to compile code, the 3 that matter get lost.

---

## 3. Measure Before You Change Anything

Find out where the bytes are before changing anything. The outputs below come from Krishna's laptop running Docker Desktop; your sizes will differ.

#### How big is the image?

```bash
docker images quiz-api --format 'table {{.Repository}}\t{{.Tag}}\t{{.Size}}'
```

*A Go template keeps the output to the three columns you care about.*

```plaintext
REPOSITORY   TAG       SIZE
quiz-api     1.0       1.46GB
```

#### Which layers are heavy?

```bash
docker history quiz-api:1.0 --format 'table {{.Size}}\t{{.CreatedBy}}' | head -8
```

*`docker history` lists every layer with the instruction that created it, newest first.*

```plaintext
SIZE      CREATED BY
0B        CMD ["uvicorn" "app.main:app" "--host" "0.0.0…
0B        EXPOSE map[8000/tcp:{}]
312MB     RUN /bin/sh -c pip install -r requirements.…
98.6MB    RUN /bin/sh -c apt-get install -y build-essen…
41.2MB    RUN /bin/sh -c apt-get update # buildkit
187MB     COPY . . # buildkit
0B        WORKDIR /app
```

Three things jump out. The 187 MB `COPY . .` layer means `.git`, a local virtualenv and test data went into the image. The `apt-get update` layer is 41 MB of package lists nobody needs at runtime. The pip layer includes its download cache. Under all of that sits the full `python:3.12` base, close to 1 GB on its own.

#### Look inside a layer

`docker history` shows which layer is big but not which files. The open source tool **dive** (`dive quiz-api:1.0`) lets you browse each layer and shows wasted space. For vulnerabilities, `trivy image quiz-api:1.0` gives a CVE count to compare before and after.

---

## 4. Choose a Smaller Base Image

The base image is usually the single biggest chunk. Official images come in variants, and picking the right one is the cheapest win you will ever get.

| Base image | Rough size | What you get | Watch out for |
|---|---|---|---|
| python:3.12 | about 1 GB | Full Debian with compilers and dev headers | Great for building, wasteful for running |
| python:3.12-slim | about 120 to 150 MB | Minimal Debian, glibc, Python | Add runtime libraries like libpq5 yourself |
| python:3.12-alpine | about 50 to 60 MB | Alpine Linux with musl libc | Some wheels need compiling or behave differently on musl |
| Distroless (gcr.io/distroless) | small, varies by image | Runtime only, no shell, no package manager | Harder to debug, you cannot exec a shell |
| scratch | 0 bytes | Nothing at all | Only for static binaries such as Go or Rust |

For Python and Java services the **slim** variant is the safe default. Alpine looks attractive, but some Python packages lack musl wheels and compile from source, which slows the build and can grow the image. Build, test and measure before switching.

![Decision flow for choosing a base image. A yellow question asks whether the app needs a shell or package manager. If no, because it is a static binary, it goes to a black node: distroless or scratch, smallest but hardest to debug. If yes or unsure, a second yellow question asks whether native wheels need glibc. If yes, as for Python or Java, it goes to the white node slim variant, Debian based and a safe default. If no and tested on musl, it goes to the white node alpine variant, with a base under 10 MB. Both slim and alpine lead to a black node: test, scan and measure before switching production.](../images/docker-image-optimization/1796022970360-401392691.png)

*Pick the smallest base your app genuinely runs on, then prove it with tests and a scan.*

---

## 5. Keep Layers Clean

Each instruction creates a layer, and a layer stores the changes it made. Deleting a file in a later layer does not shrink the image, because the earlier layer still holds the bytes. So cleanup must happen in the same `RUN` that created the mess.

```dockerfile
FROM python:3.12-slim
RUN apt-get update && apt-get install -y curl
RUN rm -rf /var/lib/apt/lists/*
```

*Wrong: the package lists are already saved in the second layer, so the third RUN frees nothing.*

```dockerfile
FROM python:3.12-slim
RUN apt-get update \
 && apt-get install -y --no-install-recommends curl \
 && rm -rf /var/lib/apt/lists/*
```

*Right: update, install and cleanup happen in one layer, and --no-install-recommends skips optional packages.*

- **--no-install-recommends:** stops apt from pulling in suggested extras. On Debian this alone can save tens of MB.
- **rm -rf /var/lib/apt/lists/*:** removes the package index downloaded by `apt-get update`.
- **pip install --no-cache-dir:** stops pip from keeping downloaded packages inside the layer.

#### Keep junk out with .dockerignore

The 187 MB `COPY . .` layer came from the build context. A `.dockerignore` file next to the Dockerfile stops those files from ever reaching the builder.

```plaintext
.git
.venv
__pycache__
*.pyc
tests/
docs/
.env
*.log
node_modules
```

*A typical .dockerignore for a Python service. Excluding .env also keeps secrets out of the image.*

#### Order for the cache

Copy the file that changes rarely first. Copy `requirements.txt`, install dependencies, and only then copy the source code. A code change then reuses the cached dependency layer instead of reinstalling every package.

---

## 6. Multi-stage Builds for a Python Service

Krishna's app uses `psycopg2`, which compiles against PostgreSQL headers. Compiling needs `build-essential` and `libpq-dev`. Running needs only the small `libpq5` library. That is a perfect fit for two stages: build in one, run in the other.

```dockerfile
FROM python:3.12-slim AS build
WORKDIR /build
RUN apt-get update \
 && apt-get install -y --no-install-recommends build-essential libpq-dev \
 && rm -rf /var/lib/apt/lists/*
RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

FROM python:3.12-slim
RUN apt-get update \
 && apt-get install -y --no-install-recommends libpq5 \
 && rm -rf /var/lib/apt/lists/* \
 && useradd --system --uid 10001 app
COPY --from=build /opt/venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH" \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1
WORKDIR /app
COPY app/ ./app/
USER 10001
EXPOSE 8000
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
```

*The build stage installs packages into a virtualenv. The runtime stage copies only that virtualenv and the app code.*

- **python -m venv /opt/venv:** puts every installed package in one folder, so a single `COPY --from` moves them all.
- **libpq5 in the runtime stage:** the shared library psycopg2 links to at runtime. Forget it and the app fails on import.
- **useradd and USER 10001:** the app runs as a non root user, a security win that costs nothing.
- **PYTHONDONTWRITEBYTECODE and PYTHONUNBUFFERED:** skip writing .pyc files at runtime and send logs straight to stdout.

![Two stages. Stage 1, build: python:3.12-slim AS build with gcc and libpq-dev added, then pip install into /opt/venv, which compiles the psycopg2 wheel. Stage 2, runtime: python:3.12-slim with only libpq5 added, then COPY --from=build /opt/venv brings in the ready made packages. An arrow carries the virtualenv from the pip step to the COPY step. The runtime stage produces a black node, quiz-api:2.0, about 236 MB and non root. A dotted line from the build stage leads to a grey node: left behind, the compiler, headers and pip cache.](../images/docker-image-optimization/1796022969460-37144747.png)

*Only the virtualenv crosses into the final image. The compiler and headers never ship.*

---

## 7. Krishna's Image, Fixed Properly

Krishna measured after every step.

1. **Measure:** `docker images` and `docker history` showed 1.46 GB, with the base, the build context and pip as the big three.
2. **Add .dockerignore:** the context dropped from 187 MB to 3 MB.
3. **Switch the base to slim:** the biggest single saving.
4. **Split into two stages:** compilers and headers stayed in the build stage.
5. **Clean in the same RUN:** no apt lists, no pip cache.
6. **Run as non root and scan:** `trivy image quiz-api:2.0` to compare CVE counts.
7. **Gate it in CI:** run `hadolint Dockerfile` on every pull request so bad habits do not creep back.

```bash
docker build -t quiz-api:2.0 .
docker images quiz-api --format 'table {{.Repository}}\t{{.Tag}}\t{{.Size}}'
```

*Rebuild and compare both tags side by side.*

```plaintext
REPOSITORY   TAG       SIZE
quiz-api     2.0       236MB
quiz-api     1.0       1.46GB
```

On the next big mock test, new Fargate tasks became healthy in about 40 seconds instead of 3 minutes. The scanner report went from more than 600 findings to a few dozen, mostly low severity issues in Debian base packages that were patched by rebuilding on a fresh slim image. The support inbox stayed quiet.

> 💡 **What changed**
> 
> The app code did not change at all. Krishna changed the base, the build context, the stages and the cleanup. Most of an unoptimised image is not your app but the leftovers of building it.

---

## 8. Common Myths

**✅ Pros**

- Reality: slim images often save more effort than alpine because glibc wheels just work.
- Reality: squashing layers hides waste instead of removing it, and it hurts layer reuse.
- Reality: with layer caching, an optimised Dockerfile usually builds faster, not slower.
- Reality: a distroless image can still be debugged with an ephemeral debug container.

**❌ Cons**

- Myth: alpine is always the best choice because it is the smallest.
- Myth: fewer layers is all that matters, so squash everything into one.
- Myth: optimising images makes builds slower and more complex.
- Myth: you can never troubleshoot a container that has no shell.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Cleaning up in a separate RUN | The bytes stay in the earlier layer | Install and clean in one RUN |
| No .dockerignore | .git, .env and test data land in the image | Add a .dockerignore before the first build |
| Copying all source before installing dependencies | Every code change reinstalls every package | Copy requirements.txt first, then the code |
| Switching to alpine without testing | Wheels compile from source or fail at runtime | Build, run tests and compare sizes first |
| Removing build tools the app needs at runtime | Import errors such as a missing libpq | Keep runtime libraries, drop only compilers and headers |
| Using the latest tag for the base | Size and behaviour change without warning | Pin a version like python:3.12-slim |

---

## 10. Interview Questions on This Topic

Image size questions are popular because they test layers, caching and security in one go.

| Question | What a strong answer includes |
|---|---|
| How do you reduce a Docker image's size? | Measure, slim base, multi-stage, clean in the same RUN, .dockerignore |
| Why does rm in a later RUN not shrink the image? | Layers are immutable changesets; the earlier layer still holds the files |
| Alpine or slim for a Python app? | musl vs glibc, wheel compatibility, test before switching |
| What is distroless? | Runtime only images with no shell or package manager; smaller attack surface |
| How do you keep images small over time? | hadolint and image scanning in CI, size checks in review |

#### A weak answer and a strong one

> I would use alpine because it is small, and I would delete files at the end of the Dockerfile.

> First I measure with docker history to see which layers are heavy. Then I add a .dockerignore, move to a slim base, and use a multi-stage build so compilers stay in the build stage. Cleanup happens in the same RUN as the install, because a later rm cannot shrink an earlier layer. On a FastAPI service this took our image from 1.46 GB to 236 MB and cut Fargate task start time from about 3 minutes to 40 seconds.

The strong answer starts with measuring, explains the layer rule and ends with a real before and after.

---

## 11. Try This Today

This exercise is free and needs only Docker on your laptop. It takes about 30 minutes.

- **Build the heavy version:** write a tiny FastAPI app with a `requirements.txt` containing `fastapi` and `uvicorn`, and build it on `python:3.12` with a plain `COPY . .`.
- **Measure:** run `docker images` and `docker history` and note the size and the three largest layers.
- **Optimise:** add a `.dockerignore`, switch to `python:3.12-slim`, use `--no-cache-dir` and copy `requirements.txt` before the code.
- **Compare:** rebuild with a new tag, list both tags, and check the app still answers on port 8000 with `curl localhost:8000/docs`.

---

## 12. Key Takeaways

- Optimise for two things: a smaller final image and faster cached rebuilds.
- Measure first with docker images, docker history and dive, then fix the biggest layer.
- A slim base is the safe default for Python and Java; test alpine and distroless before using them.
- Clean up in the same RUN that made the mess, because later layers cannot shrink earlier ones.
- Multi-stage builds keep compilers and headers out of production, and .dockerignore keeps the build context lean.
- Next up is **Why Volumes?**, which explains why data written inside a container disappears when the container is removed and how Docker keeps it safe.
