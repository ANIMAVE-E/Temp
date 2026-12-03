# Docker Workflow

*Docker › Docker Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-workflow

Neel was a backend developer at an edtech startup in Hyderabad with about 80,000 students. Deploying the course API meant logging in to three EC2 servers one by one, running `git pull` and `npm install`, then restarting the process. It took about 25 minutes per release and everyone dreaded it.

One Thursday evening, just before a live exam for 6,000 students, the third server started crashing. It had Node 18 while the other two had Node 22, and a new package refused to install on the older version. Half the exam requests failed for 40 minutes while Neel rebuilt the server by hand. The founder asked a simple question the next morning: how do we make sure all three servers run exactly the same thing? The answer was the Docker workflow.

![Map of this topic. At the top is Docker Workflow. Below it are six parts: the six steps, Dockerfile to container. Deploy and roll back, same image on any server. Build and run, test it on a laptop. Automate in CI, Neel's new release day. Tag and push, versions in a registry. And interview questions, what they really ask.](../images/docker-docker-workflow/1796022619066-622264885.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Docker Workflow Is

> 💡 **In one line**
> 
> The Docker workflow is the path your code takes to production: write a Dockerfile, build an image, run and test it, tag and push it to a registry, then pull and run that exact same image on every server.

Every topic in this module so far looked at one piece: the client, the daemon, the engine, the registry and Docker Hub. The workflow joins them into one loop you will repeat hundreds of times. The key idea is simple. You build **once**, and every environment runs the same image. Nothing is installed on the server at deploy time, so nothing can come out different.

> Servers stop being things you configure and become places where you run images.

---

## 2. The Six Steps and Where Each One Runs

| Step | Command | Where it runs | What you get |
|---|---|---|---|
| 1. Write | none, it is a file | Your editor | A Dockerfile in the repo |
| 2. Build | docker build | Laptop or CI runner | An image with a name and tag |
| 3. Run and test | docker run | Laptop or CI runner | A container you can call |
| 4. Tag and push | docker tag, docker push | Laptop or CI runner | The image stored in a registry |
| 5. Pull | docker pull | Each server | The same image, byte for byte |
| 6. Run | docker run | Each server | The live container |

![Two rows. Top row: the Dockerfile, a recipe in the repo, goes to docker build, which makes an image on the laptop and is highlighted in yellow, then docker run to test it locally. An arrow labelled tests pass leads to the bottom row: docker push puts the tagged image in a registry, highlighted in yellow, then docker pull gets the image on the server, and finally docker run makes the container live, shown in black.](../images/docker-docker-workflow/1796022619849-596661194.png)

*Build and test on one side, then the registry carries the image to every server.*

Each command you type is the Docker client sending a request to the daemon. The daemon builds and runs containers itself, and talks to the registry only for push and pull. The registry is the one piece that sits on another machine, which is exactly what lets the image travel.

---

## 3. Step 1: Write the Dockerfile

Neel's course API is a small Node.js service listening on port 3000. This Dockerfile lives at the root of the repo.

```dockerfile
FROM node:22-alpine
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev
COPY . .
USER 1000:1000
EXPOSE 3000
CMD ["node", "server.js"]
```

*The Node version is now fixed in one line, for every server.*

- **FROM node:22-alpine:** the base image. Pinning the major version ended the Node 18 versus Node 22 problem for good.
- **COPY package files first:** so the slow `npm ci` layer is reused from cache when only code changes.
- **npm ci --omit=dev:** installs exact versions from the lock file and skips dev dependencies.
- **USER 1000:1000:** runs as the built in `node` user instead of root.
- **CMD:** the command the container runs when it starts.

Add a `.dockerignore` with `node_modules`, `.git` and `.env` so local junk and secrets never get copied into the image. Writing Dockerfiles well has its own module later in this course.

---

## 4. Steps 2 and 3: Build and Run Locally

```bash
docker build -t course-api:1.4.0 .
```

*`-t` names the image, and the dot is the build context, the folder sent to the daemon.*

```plaintext
[+] Building 18.4s (10/10) FINISHED                          docker:default
 => [internal] load build definition from Dockerfile            0.0s
 => [internal] load metadata for docker.io/library/node:22-alpine 1.9s
 => [internal] load .dockerignore                               0.0s
 => [1/5] FROM docker.io/library/node:22-alpine                  6.2s
 => [internal] load build context                               0.1s
 => [2/5] WORKDIR /app                                          0.3s
 => [3/5] COPY package.json package-lock.json ./                0.0s
 => [4/5] RUN npm ci --omit=dev                                 8.7s
 => [5/5] COPY . .                                              0.1s
 => exporting to image                                          0.9s
```

That is a first build with BuildKit on Docker Engine 27; your timings will differ, and some detail lines are trimmed. Build again after changing only `server.js` and steps 1 to 4 show `CACHED`, so the build finishes in a couple of seconds.

```bash
docker run -d --name course-api -p 8080:3000 course-api:1.4.0
docker ps --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}'
curl -s localhost:8080/health
```

*`-d` runs in the background, `-p 8080:3000` maps port 8080 on the laptop to 3000 in the container.*

```plaintext
NAMES        IMAGE              STATUS         PORTS
course-api   course-api:1.4.0   Up 4 seconds   0.0.0.0:8080->3000/tcp
{"status":"ok","version":"1.4.0"}
```

If something is wrong, `docker logs course-api` shows the app output. When you are done, `docker rm -f course-api` stops and removes the container. The image stays, ready for the next step.

---

## 5. Step 4: Tag and Push

The local name `course-api:1.4.0` has no registry or namespace, so Docker would read it as an official image. Give it a name that points at your own repository, then push.

```bash
docker tag course-api:1.4.0 neelk/course-api:1.4.0
docker push neelk/course-api:1.4.0
```

```plaintext
The push refers to repository [docker.io/neelk/course-api]
7c2e41a09b3d: Pushed
52f0d8e6a1c4: Pushed
9a4b1f7e3d20: Mounted from library/node
1.4.0: digest: sha256:71dc537dd8942ebca0e4f973038d2c9aa2bab9748987945abfa1648ce7164952 size: 1786
```

Use a real version or the Git commit SHA as the tag. A tag like `latest` moves every time someone pushes, so you can never be sure which code a server is running. The digest in the last line is the image's permanent fingerprint; a server that pulls by tag gets exactly that content.

---

## 6. Steps 5 and 6: Pull and Run on the Server

The servers only need Docker Engine installed. No Node, no npm, no Git. Neel wrote one small script that every server uses.

```bash
#!/usr/bin/env bash
set -euo pipefail
TAG="${1:?usage: deploy.sh TAG}"
IMAGE="neelk/course-api:${TAG}"
docker pull "$IMAGE"
docker rm -f course-api 2>/dev/null || true
docker run -d --name course-api --restart unless-stopped \
  -p 80:3000 --env-file /etc/course-api.env "$IMAGE"
sleep 5
curl -fsS http://localhost/health
```

*deploy.sh: pull the tag, replace the old container, then check health. `--restart unless-stopped` brings it back after a reboot.*

Secrets such as the database URL come from `/etc/course-api.env` on the server, never from the image. The same image can then run in staging and production with different settings.

![Deployment flow from top to bottom: a new tag, course-api:1.4.0, is pushed. deploy.sh pulls it and then replaces the container. A yellow decision asks whether the health check passes. If yes, the release is done and 1.4.0 is live, shown in black. If no, roll back by running deploy.sh with 1.3.2, shown in yellow.](../images/docker-docker-workflow/1796022620512-113657367.png)

*Rolling back is just deploying the previous tag again.*

> 💡 **Why rollback becomes boring**
> 
> The old image 1.3.2 is still in the registry, unchanged. Rolling back is not a rebuild or a git revert under pressure. It is the same script with the previous tag, and it takes under a minute.

---

## 7. Automating It and Neel's New Release Day

Typing these commands by hand is fine for learning. In a team, CI builds and pushes, and humans only approve. This GitHub Actions workflow runs when Neel pushes a Git tag like `v1.4.0`.

```yaml
name: release
on:
  push:
    tags: ["v*"]
jobs:
  image:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - uses: docker/login-action@v3
        with:
          username: ${{ vars.DOCKERHUB_USERNAME }}
          password: ${{ secrets.DOCKERHUB_TOKEN }}
      - uses: docker/setup-buildx-action@v3
      - uses: docker/build-push-action@v6
        with:
          context: .
          push: true
          tags: neelk/course-api:${{ github.ref_name }}
```

*The image tag matches the Git tag, so every image maps to exact source code.*

|  | Old way: SSH and git pull | Docker workflow |
|---|---|---|
| What reaches the server | Source code, then a fresh npm install | A finished, tested image |
| Runtime version | Whatever each server has installed | Fixed in the Dockerfile |
| Time per release | About 25 minutes by hand | About 4 minutes, mostly automatic |
| Rollback | git revert, reinstall, hope | deploy.sh with the previous tag |
| New server setup | Install Node, Git, build tools | Install Docker, run deploy.sh |

Here is what release day looks like for Neel now.

1. Merge the pull request and push the Git tag `v1.4.0`.
2. CI builds the image once and pushes `neelk/course-api:v1.4.0`.
3. Run `deploy.sh v1.4.0` on the first server and watch the health check.
4. Roll it out to the other two servers.
5. If errors rise, run `deploy.sh v1.3.2` everywhere.

Two weeks later a bad query slipped into a release during a mock test. Neel rolled all three servers back in 3 minutes, and only a few hundred requests saw errors. Nobody had to rebuild anything by hand.

---

## 8. Common Myths

**✅ Pros**

- Reality: you build once in CI and every server pulls that exact image.
- Reality: servers only need Docker Engine; the image carries the runtime and libraries.
- Reality: a pinned tag or digest tells you exactly which code is running.
- Reality: config and secrets come in at run time, so one image serves every environment.

**❌ Cons**

- Myth: each server should build its own image from the source code.
- Myth: servers still need Node, Python or Java installed to run containers.
- Myth: the latest tag is fine for production deploys.
- Myth: you need a separate image for staging and production.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deploying the latest tag | Servers drift and rollback has no target | Tag with a version or commit SHA |
| Building on the server | Slow deploys and different results per server | Build once in CI, pull everywhere |
| Baking secrets into the image | Anyone who pulls the image can read them | Pass them with --env-file or a secret store |
| No .dockerignore | node_modules and .env end up in the image | Ignore local folders and secret files |
| Skipping the local run | Broken images reach the registry | docker run and curl it before pushing |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Walk me through the Docker workflow. | Dockerfile, build, run and test, tag, push, pull, run, and who does each |
| Why build once instead of on each server? | Same bytes everywhere, faster deploys, no drift |
| How do you roll back a bad release? | Run the previous immutable tag; old images stay in the registry |
| How do secrets reach the container? | Environment files, orchestrator secrets or a vault at run time, never in the image |
| How do you tag images? | Semantic version or Git SHA, never only latest |

#### A weak answer and a strong one

> We write a Dockerfile, then run docker build and docker run on the server.

> We build the image once in CI from a pinned Dockerfile, tag it with the Git tag, run a smoke test and push it to the registry. Servers only have Docker Engine; a deploy script pulls the tag, replaces the container and checks health. Rollback is the same script with the previous tag. That cut our releases from 25 minutes to about 4 and ended version drift between servers.

The strong answer separates building from running, explains tagging and rollback, and ends with a measured result.

---

## 11. Try This Today

Run the whole workflow end to end with a free Docker Hub account, in about 30 minutes.

- **Write:** a tiny app in any language with a `/health` route, plus a Dockerfile and a .dockerignore.
- **Build and run:** `docker build -t hello:1.0.0 .`, then `docker run -d -p 8080:PORT hello:1.0.0` and curl it.
- **Push:** tag it as `yourname/hello:1.0.0` and push it.
- **Deploy:** on a free tier VM or Play with Docker, pull and run the same tag.
- **Roll back:** push a 1.0.1 with a visible change, deploy it, then run 1.0.0 again.

---

## 12. Key Takeaways

- The workflow is write, build, run, tag and push, then pull and run on every server.
- Build once and ship the same image everywhere; servers only need Docker Engine.
- Tag images with versions or commit SHAs so you always know what is running.
- Keep secrets and config out of the image and pass them at run time.
- Rollback is just running the previous tag again.
- Next up is **High-Level Request Flow (docker run)**, which follows one docker run command through the client, dockerd, containerd and runc until a process is alive.
