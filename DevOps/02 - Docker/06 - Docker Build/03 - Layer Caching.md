# Layer Caching

*Docker › Docker Build*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-layer-caching

Advik was a platform engineer at a healthtech startup in Hyderabad that ran an appointment booking API for 600 clinics. The API was a Django app in a Docker image, deployed to an Amazon EKS cluster with 18 worker nodes. Every merge to main built a new image, pushed it to Amazon ECR and rolled it out. A rollout took 14 minutes, and during a bad bug that is a very long time to wait for a fix.

The developers were puzzled. Most commits touched a template or a view, a few KB of code. Yet every build reinstalled all Python packages, every push uploaded 414 MB, and every node downloaded those 414 MB again before the new pods could start. That is about 7.4 GB moving through the NAT gateway for a one line change, around 20 times a day. Advik opened the Dockerfile and found the problem on line 3.

![Map of this topic. A black header node labelled Layer Caching points to six parts. What a layer is, a changeset of files. Reading layers, with docker history. Invalidation rules, text, checksums and the cascade. Ordering for cache, rarely changed first. Combine or split RUN, apt and cleanup. And Advik's rollouts, 412 MB every deploy.](../images/docker-layer-caching/1796028384851-152982529.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Layer Is

> 💡 **In one line**
> 
> A layer is a read only set of file system changes produced by one Dockerfile instruction, and layer caching means Docker reuses an existing layer, at build time and at pull time, whenever nothing that layer depends on has changed.

An image is a stack of layers plus a small config file. `RUN`, `COPY` and `ADD` create layers with real files in them. Instructions like `ENV`, `USER`, `EXPOSE` and `CMD` only change the image config and add no files. Each layer stores only what changed compared to the layer below, and each layer is identified by a digest, a SHA256 of its contents.

That digest is what makes layers reusable. If a new image has a layer with the same digest as an old one, the registry already has it and every server that ran the old image already has it. Only new layers move over the network.

> Docker never ships an image. It ships the layers that are missing on the other side.

---

## 2. Reading Layers With docker history

`docker history` shows every layer of an image, newest at the top, with the instruction that created it and its size. This is Advik's original image on an Ubuntu 24.04 build server; your sizes and times will differ.

```bash
docker history carebook-api:2.3.7 | head -8
```

```plaintext
IMAGE          CREATED         CREATED BY                                      SIZE      COMMENT
5f2c9a1d7e30   2 minutes ago   CMD ["gunicorn" "carebook.wsgi:application"…   0B        buildkit.dockerfile.v0
<missing>      2 minutes ago   RUN /bin/sh -c pip install -r requirements.t…   412MB     buildkit.dockerfile.v0
<missing>      3 minutes ago   RUN /bin/sh -c apt-get install -y gcc libpq-…   231MB     buildkit.dockerfile.v0
<missing>      3 minutes ago   RUN /bin/sh -c apt-get update # buildkit        19.4MB    buildkit.dockerfile.v0
<missing>      3 minutes ago   COPY . . # buildkit                             2.31MB    buildkit.dockerfile.v0
<missing>      3 minutes ago   WORKDIR /app                                    0B        buildkit.dockerfile.v0
<missing>      2 weeks ago     CMD ["python3"]                                 0B        buildkit.dockerfile.v0
```

Read it from the bottom up. The base image layers are weeks old. Then comes `COPY . .`, created three minutes ago, and above it every layer is brand new too, including the 412 MB of Python packages. The `<missing>` in the IMAGE column is normal; intermediate layers built with BuildKit do not get their own image IDs.

---

## 3. The Rules That Decide Reuse

When building, Docker walks the Dockerfile from top to bottom and asks for each instruction: can I reuse the layer I made last time? The answer depends on the instruction type.

| Instruction | Reused when | Classic surprise |
|---|---|---|
| FROM | The tag still points to the same base image locally | A stale base stays until you build with --pull |
| RUN | The command text is exactly the same | apt-get update is never rerun, so package lists go stale |
| COPY and ADD | The copied files have the same contents and permissions | Any changed file in COPY . . misses the whole step |
| ENV, LABEL, WORKDIR | The instruction text is the same | Changing an ENV near the top misses everything below |
| ARG | The build argument value is the same | A new value makes later RUN steps miss |

Two more rules matter. File timestamps do not count, so a fresh `git clone` with identical files still hits the cache. And the most important rule: **once one instruction misses, every instruction after it is rebuilt**, even if its own text and files did not change. Here is what that cascade did to Advik's pipeline.

![The cache cascade in two rows. First row: edit views.py, one line changed. Then COPY . . misses because the checksum changed, highlighted in yellow. Then pip install reruns and produces a new 412 MB layer, also yellow. Second row: push to ECR uploads 414 MB, then all 18 nodes pull it, shown in black, for a 14 minute rollout.](../images/docker-layer-caching/1796028385569-428155091.png)

*A one line code change became a 414 MB upload and 18 big downloads.*

---

## 4. Ordering a Dockerfile for Cache

This was the original Dockerfile. The source code is copied on line 3, before anything slow happens.

```dockerfile
FROM python:3.12-slim
WORKDIR /app
COPY . .
RUN apt-get update
RUN apt-get install -y gcc libpq-dev
RUN pip install -r requirements.txt
CMD ["gunicorn", "carebook.wsgi:application", "--bind", "0.0.0.0:8000"]
```

*Before: every code change invalidates the apt and pip layers below it.*

The rule is simple: put things that change rarely at the top and things that change often at the bottom. Dependency files change weekly, source code changes on every commit, so copy them separately.

```dockerfile
FROM python:3.12-slim
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1
WORKDIR /app
RUN apt-get update \
    && apt-get install -y --no-install-recommends gcc libpq-dev \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home appuser
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
USER appuser
EXPOSE 8000
CMD ["gunicorn", "carebook.wsgi:application", "--bind", "0.0.0.0:8000", "--workers", "3"]
```

*After: requirements.txt is copied alone, so pip install reruns only when dependencies change.*

![A Dockerfile ordered by how often each part changes, from top to bottom. FROM python:3.12-slim changes a few times a year. apt packages and the app user change every few months. COPY requirements.txt then pip install changes weekly, highlighted in yellow. COPY . . changes on every commit, also yellow. The result, shown in black: only the last layer is new, about 2 MB per deploy.](../images/docker-layer-caching/1796028386383-493182683.png)

*Stable, slow layers first. Fast changing code last.*

- **Copy manifests first:** `requirements.txt`, `package.json` with its lock file, `go.mod` and `go.sum`, or `pom.xml`, then install, then copy the code.
- **Keep ENV and ARG low:** declare build arguments just before the step that needs them, not at the top.
- **Copy only what you need:** `COPY . .` pulls in everything in the context. The next topic shows how `.dockerignore` keeps junk like `.git` out of it.

---

## 5. Combine or Split RUN Steps

Notice that the new Dockerfile joins `apt-get update`, `apt-get install` and the cleanup into one `RUN`. There are two reasons.

#### Reason 1: a cached update is a stale update

In the old file, `RUN apt-get update` was its own step. Its text never changes, so its layer is reused for months. When someone later adds a package to the install line, apt uses the old package list and may fail with *404 Not Found* because the mirror moved on. Joining update and install in one step means they always run together.

#### Reason 2: deleting in a later layer does not shrink anything

Layers only add. If one `RUN` downloads 19 MB of package lists and a later `RUN` deletes them, the later layer just records a *whiteout* marker that hides the files. The 19 MB still ships in the earlier layer. Cleanup must happen in the same `RUN` that created the files.

> **Note**
> 
> The opposite mistake also exists. Packing the dependency install and the code copy into one giant step means one code edit reruns everything. Combine steps that belong together, and split steps that change at different speeds.

---

## 6. Advik's Pipeline, Rebuilt

1. **Measured:** `docker history` showed the 412 MB pip layer recreated on every build.
2. **Reordered:** copied `requirements.txt` alone, installed, then copied the code.
3. **Merged apt steps** into one `RUN` with cleanup, saving 19 MB and fixing stale lists.
4. **Moved useradd** into the stable system layer instead of after the code.
5. **Checked a pull** on a node to confirm only one small layer was downloaded.

After the next one line change, this is what a node printed when pulling the new tag. The output is from `docker pull`; on EKS the container runtime does the same thing behind the scenes.

```bash
docker pull 123456789012.dkr.ecr.ap-south-1.amazonaws.com/carebook-api:2.4.1
```

```plaintext
2.4.1: Pulling from carebook-api
af302e5c37e9: Already exists
2c4b5b1b9f4e: Already exists
7e1d6a4c0f12: Already exists
4b7f2d9e8a61: Already exists
c8a3e0b17d55: Already exists
61f0d2b8c94e: Already exists
0e7a39c5d218: Already exists
b53d81fa6c07: Already exists
9d1c5e2f7a33: Pull complete
Digest: sha256:3e8f0a7b92c41d6e5f1a0b9c8d7e6f5a4b3c2d1e0f9a8b7c6d5e4f3a2b1c0d9e
Status: Downloaded newer image for 123456789012.dkr.ecr.ap-south-1.amazonaws.com/carebook-api:2.4.1
```

> 💡 **What changed**
> 
> Eight layers said Already exists and one 2.3 MB layer was downloaded. Builds fell from 9 minutes to about 70 seconds, and rollouts across 18 nodes from 14 minutes to under 2. The application code was identical. Only the order of a few lines in the Dockerfile changed.

---

## 7. Common Myths

**✅ Pros**

- Reality: build time cache and pull time reuse both depend on layer order.
- Reality: deleting files in a later step hides them but does not remove their bytes.
- Reality: RUN steps are cached by their text, so the same command never reruns on its own.
- Reality: fewer layers is not the goal; layers that change at the right speed are.

**❌ Cons**

- Myth: layer order only affects build speed, not deploys.
- Myth: RUN rm -rf in a later step makes the image smaller.
- Myth: Docker notices when a package mirror has new versions.
- Myth: always merge every instruction into one RUN.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| COPY . . before installing dependencies | Every code edit reinstalls all packages | Copy the manifest files, install, then copy the code |
| apt-get update in its own RUN | Stale package lists and 404 errors later | Run update and install in one RUN |
| Cleaning up in a separate RUN | The image stays just as big | Delete temporary files in the same RUN |
| Declaring ARG BUILD_DATE at the top | Every RUN misses on every build | Declare it just before the step that uses it |
| Using a moving tag like python:latest | Base layers change without warning | Pin a version tag such as python:3.12-slim |

---

## 9. Interview Questions on This Topic

Expect at least one Dockerfile you have to fix on the spot.

| Question | What a strong answer includes |
|---|---|
| What is an image layer? | A read only changeset from one instruction, identified by a digest |
| How does Docker decide to reuse a layer? | Same parent, same instruction text, same file contents for COPY and ADD |
| Why copy requirements.txt before the code? | Install step reruns only when dependencies change |
| Why combine apt-get update and install? | A cached update gives stale lists; cleanup must be in the same layer |
| How does layer order affect deployments? | Unchanged layers are not pushed or pulled again |

#### A weak answer and a strong one

> Docker caches layers, so you should write the Dockerfile in a good order to make builds faster.

> Each instruction makes a layer, and a miss invalidates everything after it. So I copy the dependency manifest, install, and copy code last. In our Django image that turned a one line change from a new 412 MB layer into a 2 MB one, and since nodes only pull missing layers, rollouts on 18 nodes went from 14 minutes to under 2.

The strong answer states the cascade rule, gives the exact fix, and connects it to deploys, which many candidates forget.

---

## 10. Try This Today

About 30 minutes with Docker Desktop or Docker Engine on a free tier VM.

- **Start bad:** write a tiny Flask or Django app with the before Dockerfile, build it twice and note the time.
- **Edit and rebuild:** change one line of code, rebuild and run `docker history`. Count how many layers were recreated.
- **Fix the order:** switch to the after Dockerfile, build once, edit one line again and rebuild. Look for CACHED on the pip step.
- **See the whiteout:** add `RUN rm -rf /var/lib/apt/lists/*` as a separate step and compare `docker image ls` sizes.

---

## 11. Key Takeaways

- A layer is a read only changeset from one instruction, identified by its digest.
- RUN is cached by its text, COPY and ADD by file contents, and one miss rebuilds everything after it.
- Order a Dockerfile from rarely changed to often changed, copying dependency manifests before code.
- Clean up in the same RUN that creates files; later deletes do not shrink the image.
- Good layer order speeds up builds, pushes and every node's pull.
- Next up is **.dockerignore**, which keeps files like .git and local logs out of the build context so they stop breaking your COPY cache.
