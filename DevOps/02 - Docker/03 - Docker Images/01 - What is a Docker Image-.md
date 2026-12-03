# What is a Docker Image?

*Docker › Docker Images*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-what-is-a-docker-image

Om worked as a backend engineer at a quick commerce startup in Pune. The payments API ran as Docker containers on four EC2 servers, and on a busy Saturday evening the payment gateway started timing out. Om found the cause quickly: a timeout value of 5 seconds in `/app/config.yaml` was too low for the gateway's slow responses. Om ran `docker exec` into each of the four containers, edited the file with `sed`, restarted the app process inside, and watched checkouts recover. It felt like a clean save.

At 9:40 the next morning the team deployed an unrelated change. Every container was replaced, and within minutes the timeouts were back. For 38 minutes about 2,300 orders failed at checkout, close to ₹9 lakh in carts, before someone noticed the timeout was 5 seconds again. Om's fix had lived inside running containers, and containers are thrown away on every deploy. The image they were created from had never changed. That morning Om learnt what a Docker image really is, and this lesson walks the same path.

![Map of this topic. At the top is the header What is a Docker Image. Below it six parts: a read only template made of files plus settings. Image versus container, blueprint and running copy. What is inside, layers, config and manifest. Building one, from Dockerfile to image. Names, tags and digests, how images are found. And Om's lost hotfix together with interview questions.](../images/docker-what-is-a-docker-image/1796022419690-226959973.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Docker Image Actually Is

> 💡 **In one line**
> 
> A Docker image is a read only, versioned package that holds everything an application needs to run, its files, libraries and runtime, plus settings such as the start command, and Docker creates containers from it.

Think of an image as a frozen snapshot of a small Linux file system. Inside the payments API image there is a slim Debian userland, Python 3.12, the pip packages from `requirements.txt`, Om's code in `/app`, and a note that says "start with `python app.py` and listen on port 8000".

Two words in the definition matter most. **Read only** means nothing you do in a running container ever changes the image. **Versioned** means each build produces a new image with its own ID, so `1.4.2` and `1.4.3` are separate, comparable things. Images follow the open OCI image specification, which is why the same image runs on Docker, containerd, Podman, Kubernetes and managed services like Amazon ECS or Azure Container Apps.

> An image is what you ship. A container is what runs. If a fix is not in the image, it is not really deployed.

---

## 2. Image vs Container

Beginners mix these two up all the time, and it is exactly the mistake Om made. The cleanest comparison is a class and its objects in Java: one class, many objects created from it, each with its own state.

|  | Image | Container |
|---|---|---|
| What it is | A read only template on disk | A running (or stopped) process created from an image |
| Can it change? | Never, a new build makes a new image | Yes, but only in its own writable layer |
| How many | One image | Many containers from the same image |
| Lifetime | Kept until you delete it | Usually replaced on every deploy |
| Created by | docker build or docker pull | docker run or docker create |
| Listed with | docker image ls | docker ps -a |

![One image named payments-api 1.4.2, shown in yellow, made of read only layers that never change. Three arrows go from it to Container 1, Container 2 and Container 3, each with its own thin writable layer. From Container 3 an arrow leads to a black box saying the container is removed and its writable layer is gone.](../images/docker-what-is-a-docker-image/1796022420490-729925423.png)

*Every container shares the same read only image and adds a small writable layer that dies with the container.*

When Om edited `config.yaml` inside a container, Docker copied that file up into the container's writable layer and changed the copy. The image underneath still had the old file. When the deploy removed the old containers, their writable layers were deleted too, and the new containers started from the untouched image.

---

## 3. What Is Inside an Image

An image is not one big file. Under the hood it is three kinds of pieces, each identified by a `sha256` hash of its content.

- **Layers:** compressed tar archives of file system changes. One layer may hold the Debian base files, another the Python packages, another your code. Containers stack them into one view.
- **Config:** a small JSON document with the start command, environment variables, working directory, exposed ports, user, OS and CPU architecture.
- **Manifest:** the table of contents that lists the config and every layer by digest. For multi platform images an *image index* points to one manifest per platform, such as linux/amd64 and linux/arm64.

You can read the config without starting anything. The output below is from an Ubuntu 24.04 server running Docker Engine; your IDs and sizes will differ.

```bash
docker image inspect payments-api:1.4.2 --format '{{.Os}}/{{.Architecture}}'
docker image inspect payments-api:1.4.2 --format '{{json .Config.Cmd}} {{.Config.WorkingDir}}'
docker image inspect payments-api:1.4.2 --format '{{len .RootFS.Layers}} layers'
```

*Each `--format` template pulls one field out of the image's JSON metadata.*

```plaintext
linux/amd64
["python","app.py"] /app
8 layers
```

Eight layers is normal. The `python:3.12-slim` base brings several of its own, and each `COPY` and `RUN` line in your Dockerfile adds one more. The next topic, Image Layers, opens these up properly.

---

## 4. Building Your First Image

Images are built from a **Dockerfile**, a plain text recipe. This is the one for Om's payments API.

```dockerfile
FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
ENV APP_ENV=production
EXPOSE 8000
CMD ["python", "app.py"]
```

*Dockerfile for a small Python API.*

- **FROM:** the base image to start from, here the official slim Python image.
- **WORKDIR:** sets `/app` as the working directory for the following lines and for the container.
- **COPY requirements.txt and RUN pip install:** install dependencies first, so this slow step is reused when only code changes.
- **COPY . .:** copies the source code into the image.
- **ENV, EXPOSE and CMD:** write settings into the image config. They add metadata, not files.

```bash
docker build -t payments-api:1.4.2 .
docker image ls payments-api
```

*`-t` gives the image a name and tag; the dot is the build context, the folder Docker can copy files from.*

```plaintext
[+] Building 18.4s (10/10) FINISHED                              docker:default
 => [internal] load build definition from Dockerfile                    0.0s
 => [internal] load metadata for docker.io/library/python:3.12-slim     1.9s
 => [internal] load .dockerignore                                       0.0s
 => [1/5] FROM docker.io/library/python:3.12-slim@sha256:9c1d...        6.2s
 => [internal] load build context                                       0.1s
 => [2/5] WORKDIR /app                                                  0.3s
 => [3/5] COPY requirements.txt .                                       0.0s
 => [4/5] RUN pip install --no-cache-dir -r requirements.txt            8.7s
 => [5/5] COPY . .                                                      0.1s
 => exporting to image                                                  1.0s

REPOSITORY     TAG     IMAGE ID       CREATED          SIZE
payments-api   1.4.2   3f9a1c27b6e4   10 seconds ago   187MB
```

Notice only five numbered steps. `ENV`, `EXPOSE` and `CMD` do not create file layers, so BuildKit records them in the config instead. Newer Docker versions may lay out the `image ls` table a little differently, but the same facts are there.

---

## 5. Names, Tags and Digests

A full image reference has up to four parts: `registry/repository:tag@digest`. When you leave parts out, Docker fills in defaults.

| You type | Docker reads it as | Notes |
|---|---|---|
| nginx | docker.io/library/nginx:latest | Docker Hub and the latest tag are the defaults |
| python:3.12-slim | docker.io/library/python:3.12-slim | Official images live under library |
| om/payments-api:1.4.2 | docker.io/om/payments-api:1.4.2 | A user or organisation repository on Docker Hub |
| 123456789012.dkr.ecr.ap-south-1.amazonaws.com/payments-api:1.4.2 | Amazon ECR in Mumbai | A private registry is named by its host |
| payments-api@sha256:4b1c... | One exact image by content | A digest can never point to anything else |

A **tag** is a movable label. Someone can rebuild and push `payments-api:latest` tomorrow and it will point at a different image. A **digest** is the hash of the manifest, so it always means the same bytes. Production teams tag with real versions such as `1.4.3` or a Git commit SHA, and pin by digest where it matters.

```bash
docker image ls --digests payments-api
```

```plaintext
REPOSITORY     TAG     DIGEST                                                                    IMAGE ID       CREATED       SIZE
payments-api   1.4.2   sha256:4b1c8e0d2a97f3c6e5b1d09a7c4f8e2b6d3a1f0c9e8b7a6d5c4b3a2f1e0d9c8b   3f9a1c27b6e4   2 hours ago   187MB
```

> **Note**
> 
> A digest only appears for an image that has been pushed to or pulled from a registry, because the digest belongs to the manifest stored there. A freshly built local image often shows <none> in that column.

---

## 6. How an Image Travels From Laptop to Server

Images are built once and then copied, not rebuilt on each server. That is what makes them reliable.

![Pipeline in two rows. First row: a Dockerfile plus your source code goes into docker build, which makes layers, producing a local image named payments-api 1.4.3, shown in yellow. Second row: docker push uploads new layers to a registry such as Docker Hub, ECR or ACR, shown in yellow, and finally servers pull and run the same image, shown in black.](../images/docker-what-is-a-docker-image/1796022421102-557545311.png)

*Build once, push to a registry, pull the identical image on every server.*

```bash
docker tag payments-api:1.4.3 123456789012.dkr.ecr.ap-south-1.amazonaws.com/payments-api:1.4.3
docker push 123456789012.dkr.ecr.ap-south-1.amazonaws.com/payments-api:1.4.3
```

*`docker tag` adds a second name pointing at the same image; `docker push` uploads it. You must log in to the registry first.*

```plaintext
The push refers to repository [123456789012.dkr.ecr.ap-south-1.amazonaws.com/payments-api]
7d2e1a9c4b3f: Pushed
a81f0c6e2d5b: Pushed
5c3b9e7a1f20: Layer already exists
e4d8f2a6c1b9: Layer already exists
1.4.3: digest: sha256:a7e3f1c9d2b48e6f0a5c7d3b9e1f4a8c6d2e0b7f5a3c1e9d8b6f4a2c0e8d7b5a size: 1995
```

Only layers the registry does not already have get uploaded. Since `1.4.3` changed only the code layer, most layers report *already exists*, and the push takes seconds instead of minutes.

---

## 7. Om's Fix, Done Properly

After the Sunday outage, Om redid the timeout fix the way images are meant to work. The whole change took about 20 minutes, most of it waiting for CI.

1. **Change the source:** set the gateway timeout to 15 seconds in `config.yaml` in the Git repository, not inside a container.
2. **Build a new image:** `docker build -t payments-api:1.4.3 .` in the CI pipeline.
3. **Check it before shipping:** `docker run --rm payments-api:1.4.3 grep timeout /app/config.yaml` prints the new value.
4. **Push it:** tag and push to Amazon ECR, and note the digest from the push output.
5. **Deploy by version:** the deploy file now references `payments-api:1.4.3` instead of `latest`.
6. **Verify on every server:** `docker ps --format '{{.Image}}'` shows 1.4.3 on all four servers.

> 💡 **What changed**
> 
> Om's first fix changed four running containers. The second fix changed the image, the one thing every future container is created from. Deploys, restarts and new servers now all get the 15 second timeout automatically, and rolling back is as easy as deploying 1.4.2 again.

Two weeks later the team added two more servers for a sale. Nobody had to remember the timeout. The new containers came up from 1.4.3 and checkouts stayed green.

---

## 8. Common Myths

**✅ Pros**

- Reality: an image is read only; changes inside a container never reach it.
- Reality: an image holds a userland, not a kernel; containers share the host's kernel.
- Reality: latest is just a tag name that someone chose to push, not a guarantee of newest.
- Reality: images are layered, so unchanged layers are shared and not stored twice.

**❌ Cons**

- Myth: editing files in a running container updates the image.
- Myth: an Ubuntu image contains its own full Ubuntu kernel.
- Myth: the latest tag always points to the newest stable version.
- Myth: ten images built from one base use ten times the disk.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hotfixing inside a running container | The fix vanishes on the next deploy or restart | Change source, rebuild, push a new tag |
| Deploying the latest tag | Servers can run different images with the same name | Use version tags or commit SHAs, pin digests |
| Baking secrets into the image | Anyone who can pull the image can read them | Pass secrets at runtime from a secret manager |
| Rebuilding on each server | Small differences creep in between servers | Build once in CI, push, then pull everywhere |
| Confusing docker image ls and docker ps | You look for running things in the wrong list | Images in image ls, containers in ps -a |

---

## 10. Interview Questions on This Topic

Images come up early in any Docker round, and interviewers listen for whether you truly separate images from containers.

| Question | What a strong answer includes |
|---|---|
| What is a Docker image? | Read only, versioned template of files plus config, built from a Dockerfile, follows the OCI spec |
| Image vs container? | Template vs running instance, many containers per image, writable layer per container |
| What is inside an image? | Layers, a config JSON and a manifest, all addressed by sha256 digests |
| Tag vs digest? | Tag is a movable label, digest is a content hash that never changes |
| Does an image contain a kernel? | No, containers use the host kernel; the image carries only user space files |

#### A weak answer and a strong one

> A Docker image is like a zip file of the app that you run with Docker.

> An image is a read only, versioned template: a stack of file system layers plus a config with the start command, env and ports, tied together by a manifest. Containers are created from it, each with its own writable layer, so changes in a container never reach the image. We build once in CI, push to ECR with a version tag and deploy by tag or digest. I once lost a hotfix by editing files inside running containers, and that is exactly why the fix belongs in the image.

The strong answer names the parts, explains read only with a real consequence and shows how images are used in a pipeline.

---

## 11. Try This Today

Everything here runs free on Docker Desktop, on a Linux VM, or on the free Play with Docker lab in your browser. Plan for about 25 minutes.

- **Pull and inspect:** `docker pull python:3.12-slim`, then `docker image inspect python:3.12-slim --format '{{json .Config.Cmd}}'`.
- **Build your own:** write the Dockerfile from section 4 with a tiny `app.py` and run `docker build -t hello-image:1.0 .`.
- **Prove read only:** run `docker run --name t1 hello-image:1.0 sh -c 'echo hi > /app/note.txt'`, then start a fresh container and run `ls /app`. The file is not there.
- **Count layers:** `docker image inspect hello-image:1.0 --format '{{len .RootFS.Layers}}'` and compare it with the number of lines in your Dockerfile.
- **Clean up:** `docker rm t1` and `docker image rm hello-image:1.0`.

---

## 12. Key Takeaways

- A Docker image is a read only, versioned template of files plus config that containers are created from.
- Containers add a thin writable layer that is deleted with the container, so fixes must go into the image.
- Inside, an image is layers, a config JSON and a manifest, each identified by a sha256 digest.
- Tags are movable labels; digests always point to the same exact image.
- Build once, push to a registry and pull the same image on every server.
- Next up is **Image Layers**, which shows how each Dockerfile line becomes a layer and why layer order decides how fast your builds are.
