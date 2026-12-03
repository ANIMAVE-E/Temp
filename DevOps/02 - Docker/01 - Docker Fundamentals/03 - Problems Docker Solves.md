# Problems Docker Solves

*Docker › Docker Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-problems-docker-solves

Rudra was a backend engineer at an edtech startup in Pune that ran online mock tests for engineering entrance exams. On a Sunday morning, 12,000 students were due to start a timed test at 9 AM. Rudra had shipped a small change to the exam API on Saturday night. It passed every test on the laptop, and the deploy script reported success.

At 9:02 AM the support inbox exploded. The exam API was crashing on start with a `SyntaxError`. Rudra's code used a `match` statement, which needs Python 3.10 or newer. The laptop had Python 3.12. The production server, set up in 2021, still had Python 3.8, because an older reporting service on the same machine broke on anything newer. Nobody could upgrade one without breaking the other. The test was delayed by 47 minutes, the team refunded 1,800 paid attempts, and the founder asked one question in the postmortem: how do we make sure this never happens again?

![Map of this topic. At the top is the header Problems Docker Solves, pointing to six parts. Works on my machine, where the laptop and server differ. Dependency conflicts, two apps needing two versions. Drift and rollbacks, servers that grow apart. Slow onboarding, days lost to setup. What Docker cannot fix, such as kernel, CPU and bad code. And interview questions, what they really ask.](../images/docker-problems-docker-solves/1796022477124-239834510.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Why Software Breaks When It Moves

> 💡 **In one line**
> 
> Docker solves the problems that come from an app depending on whatever happens to be installed on a machine, by packaging the app together with its runtime, libraries and settings into an image that runs the same way on every machine with a container engine.

Your code is never alone. It needs a language runtime such as Python, Java or Node.js, a set of libraries, system packages like `libpq` or `openssl`, environment variables and a few config files. On a normal server, all of these are installed directly on the operating system and shared by every app on that machine.

That shared setup is where the trouble starts. Each machine ends up with a slightly different mix, and every difference is a chance for the app to behave differently. Rudra's outage was not a coding bug. It was an environment bug, and environment bugs are the family of problems Docker was built for.

---

## 2. Problem One: It Works on My Machine

The classic version of Rudra's outage is two machines with different runtimes. Here is what the two machines reported when Rudra finally checked.

```bash
python3 --version
```

*Run on the laptop first, then over SSH on the production server.*

```plaintext
Python 3.12.12

Python 3.8.10
```

*The first line came from Rudra's laptop, the second from the Ubuntu 20.04 production server. Your patch numbers will differ.*

With Docker, the runtime stops being a property of the machine. It becomes a line in a **Dockerfile**, a plain text recipe that is stored in Git next to the code. This is the Dockerfile Rudra added to the exam API repository.

```dockerfile
FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
EXPOSE 8000
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
```

*FROM picks the official Python 3.12 slim image. Requirements are copied and installed before the code so that layer is reused when only code changes.*

- **FROM:** the base image. Every build starts from the same Python 3.12 on Debian, no matter what the host has.
- **WORKDIR:** sets `/app` as the folder inside the image where the next steps run.
- **COPY and RUN:** bring in the dependency list, install it, then copy the application code.
- **EXPOSE:** documents that the app listens on port 8000. It does not publish the port by itself.
- **CMD:** the command that starts the app when a container runs.

```bash
docker build -t exam-api:1.4.0 .
docker run --rm exam-api:1.4.0 python --version
```

*Build the image, then ask a throwaway container which Python it has.*

```plaintext
Python 3.12.12
```

*Same answer on the laptop, the CI runner and the production server, because the runtime lives inside the image.*

![How one image removes the works on my machine problem. A Dockerfile with the base image, packages and code goes into docker build, which runs each step once. That produces the image exam-api version 1.4.0, highlighted in yellow, containing the app plus Python 3.12 and its libraries. The same image then runs in three places side by side: the laptop with docker run, the CI runner which tests the same image, and production, shown in black, which runs the same image.](../images/docker-problems-docker-solves/1796022477859-498912317.png)

*Build once, run the identical image everywhere. The environment travels with the app.*

---

## 3. Problem Two: Dependency Conflicts on One Server

Rudra could not simply upgrade Python on the server, because the reporting service needed 3.8 and an old pinned version of pandas. Two apps, one machine, two incompatible needs. Virtual environments help with Python libraries, but they do not isolate system packages or the interpreter build itself, so teams often bought a separate server per app.

With containers, each app brings its own filesystem with its own runtime and libraries. Both can run on the same server at the same time without knowing about each other.

```bash
docker run --rm python:3.8-slim python --version
docker run --rm python:3.12-slim python --version
```

*Two runtimes on one host, with nothing installed on the host itself.*

```plaintext
Python 3.8.20
Python 3.12.12
```

After the move, the production server ran both services as containers. On an Ubuntu server `docker ps` shows something like this; your IDs and times will differ.

```bash
docker ps --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}'
```

```plaintext
NAMES         IMAGE                 STATUS        PORTS
exam-api      exam-api:1.4.0        Up 3 hours    0.0.0.0:8000->8000/tcp
reports-svc   reports-svc:2.9.1     Up 3 hours    0.0.0.0:8100->8100/tcp
```

![Two containers on one server. In the top row, the reports-svc container with Python 3.8 and old libraries sits next to the exam-api container, highlighted in yellow, with Python 3.12 and new libraries. Both point down to the Docker Engine, which keeps each filesystem separate. At the bottom, in black, is one Ubuntu server with one shared Linux kernel.](../images/docker-problems-docker-solves/1796022478575-269566181.png)

*Each container carries its own runtime. They share the kernel, not the libraries.*

> **Note**
> 
> Containers share the host kernel. That is why they start fast and use little memory, and it is also why a Linux container needs a Linux kernel underneath. The next topic compares this with virtual machines in detail.

---

## 4. Problem Three: Drifting Servers and Painful Rollbacks

Even servers that start identical grow apart. Someone runs `apt upgrade` on one machine during an incident, someone else hand edits a config file, and a year later no two servers match. People call these **snowflake servers**: each one is unique, and nobody can rebuild it from scratch with confidence.

Rollbacks suffer for the same reason. Before Docker, rolling back meant reinstalling an old package version and hoping the old dependencies were still downloadable. With Docker, every release is an image with a tag and a content digest that never changes. Rolling back is running the previous image.

```bash
docker image inspect --format '{{index .RepoDigests 0}}' 123456789012.dkr.ecr.ap-south-1.amazonaws.com/exam-api:1.4.0
```

*The digest is a SHA256 hash of the image content. Two servers running the same digest are running byte for byte the same image.*

```plaintext
123456789012.dkr.ecr.ap-south-1.amazonaws.com/exam-api@sha256:4f9c2a71d0b84e1c8a3e5f6b7d29c0e1a4b8f3d6c2e9a7b5d1f0c3e8a6b4d2f9
```

Rudra wrote a tiny deploy script so that deploying and rolling back are the same command with a different tag.

```bash
#!/usr/bin/env bash
set -euo pipefail

IMAGE="123456789012.dkr.ecr.ap-south-1.amazonaws.com/exam-api"
TAG="${1:?usage: deploy.sh <tag>}"

docker pull "${IMAGE}:${TAG}"
docker rm -f exam-api 2>/dev/null || true
docker run -d --name exam-api --restart unless-stopped \
  -p 8000:8000 --env-file /etc/exam-api.env "${IMAGE}:${TAG}"
docker ps --filter name=exam-api --format '{{.Names}} {{.Image}} {{.Status}}'
```

*deploy.sh: pull the tag, replace the running container, print what is now running. The env file keeps secrets out of the image.*

```bash
./deploy.sh 1.3.2
```

```plaintext
1.3.2: Pulling from exam-api
Digest: sha256:9b1e7d3c5a2f8e4d6c0b9a7f1e3d5c2b8a6f4e0d9c7b5a3f1e8d6c4b2a0f9e7d
Status: Downloaded newer image for 123456789012.dkr.ecr.ap-south-1.amazonaws.com/exam-api:1.3.2
123456789012.dkr.ecr.ap-south-1.amazonaws.com/exam-api:1.3.2
exam-api
3c1f5e8a9b2d7e6f0a4c8b1d3e5f7a9c2b4d6e8f0a1c3e5b7d9f2a4c6e8b0d1f3a
exam-api 123456789012.dkr.ecr.ap-south-1.amazonaws.com/exam-api:1.3.2 Up 1 second
```

*Output of a rollback on an EC2 server. `docker pull` prints the image name, `docker rm -f` prints the removed container name, and the long hex line is the new container ID.*

---

## 5. Problem Four: Slow Onboarding

Two weeks after the outage, a new developer joined Rudra's team. Setting up the exam API used to mean installing the right Python, PostgreSQL 16, Redis and a few system libraries by hand. The last new joiner had lost two full working days to it.

Docker Compose describes the whole local stack in one YAML file in the repository.

```yaml
services:
  api:
    build: .
    ports:
      - "8000:8000"
    environment:
      DATABASE_URL: postgresql://exam:exam@db:5432/exam
      REDIS_URL: redis://cache:6379/0
    depends_on:
      - db
      - cache
  db:
    image: postgres:16
    environment:
      POSTGRES_USER: exam
      POSTGRES_PASSWORD: exam
      POSTGRES_DB: exam
    volumes:
      - pgdata:/var/lib/postgresql/data
  cache:
    image: redis:7
volumes:
  pgdata:
```

*compose.yaml: the API is built from the Dockerfile, PostgreSQL and Redis come from official images, and a named volume keeps database data between restarts.*

- **services:** each entry becomes a container. Containers reach each other by service name, so the API connects to `db` and `cache`.
- **depends_on:** starts the database and cache before the API. It controls start order only, not whether PostgreSQL is ready to accept connections.
- **volumes:** the named volume `pgdata` stores database files outside the container, so data survives a restart.

```bash
git clone git@github.com:example/exam-api.git
cd exam-api
docker compose up -d
```

```plaintext
[+] Running 5/5
 ✔ Network exam-api_default     Created
 ✔ Volume "exam-api_pgdata"     Created
 ✔ Container exam-api-db-1      Started
 ✔ Container exam-api-cache-1   Started
 ✔ Container exam-api-api-1     Started
```

*Output after the first image build finishes on a laptop with Docker Desktop. Exact formatting varies a little between Compose versions.*

The new joiner had the full stack running in about 15 minutes, most of it spent downloading images. The only thing installed on the laptop was Docker itself.

---

## 6. Before and After, and What Docker Does Not Fix

| Problem | Before Docker | With Docker |
|---|---|---|
| Works on my machine | Runtime and libraries differ per machine | Runtime is pinned in the Dockerfile and shipped in the image |
| Dependency conflicts | One server per app, or fragile workarounds | Each container has its own runtime and libraries |
| Server drift | Hand edits and upgrades make snowflakes | Servers only run images; rebuild instead of patching by hand |
| Rollbacks | Reinstall old packages and hope | Run the previous image tag or digest |
| Onboarding | Days of manual setup | Clone the repo and run docker compose up |
| Wasted servers | A full VM per app to keep apps apart | Many lightweight containers share one host |

Docker is not magic, and a strong engineer knows its limits.

- **Kernel:** containers share the host kernel. A Linux image needs a Linux kernel, which is why Docker Desktop on a Mac or Windows runs a small Linux VM in the background.
- **CPU architecture:** an image built only for `linux/arm64` on an Apple Silicon Mac will not run on an `amd64` server unless you build for that platform too, for example with `docker buildx build --platform linux/amd64,linux/arm64`.
- **Bad code and bad config:** a bug inside the image ships everywhere, faithfully. Wrong environment variables still break the app.
- **Data:** anything written inside a container is lost when it is removed. Databases need volumes or a managed service.
- **Security:** an image with an old, vulnerable base still has those vulnerabilities. Images need rebuilding and scanning.

---

## 7. Rudra's Release, Replayed Properly

Here is how the same Saturday night release goes after the team moved to Docker.

1. **Write the change:** Rudra uses the `match` statement and runs the tests with `docker compose run --rm api pytest`, inside Python 3.12.
2. **Build once in CI:** the pipeline runs `docker build -t exam-api:1.5.0 .` and runs the same tests against that image.
3. **Push:** CI pushes `exam-api:1.5.0` to Amazon ECR.
4. **Deploy:** `./deploy.sh 1.5.0` on the server pulls and runs exactly the image CI tested.
5. **Leave the neighbour alone:** the reporting service keeps running its own Python 3.8 container, untouched.
6. **Have an escape hatch:** if anything looks wrong, `./deploy.sh 1.4.0` brings the old version back in under a minute.

> 💡 **What changed**
> 
> The code was the same. What changed was that Python 3.12 stopped being something the server had to have and became something the image carried. When the environment ships with the app, a laptop test is a real test of production.

The next Sunday test ran for 14,500 students without a single restart, and the 2021 server was finally replaced by a fresh one that only needed Docker installed.

---

## 8. Common Myths

**✅ Pros**

- Reality: Docker fixes environment differences, not bugs in your own code.
- Reality: containers share the host kernel, so they are lighter than VMs but not a full replacement for VM isolation.
- Reality: Docker is just as useful on a single server or a laptop as in a big cluster.
- Reality: images still need rebuilding when the base image gets security fixes.

**❌ Cons**

- Myth: once an app is in Docker, it can never break in production.
- Myth: a container is just a smaller virtual machine with its own kernel.
- Myth: Docker only matters if you run Kubernetes.
- Myth: build an image once and it stays safe forever.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using the latest tag everywhere | The base image changes under you and builds stop being repeatable | Pin a version such as python:3.12-slim and your own tags like 1.4.0 |
| Rebuilding the image for each environment | Staging and production run different images | Build once, promote the same image, change only config |
| Baking secrets into the image | Anyone who can pull the image can read the password | Pass secrets at run time with env files or a secrets manager |
| Storing database data inside the container | Data disappears when the container is removed | Use a named volume or a managed database |
| Building on an M series Mac and deploying to amd64 | exec format error on the server | Build with --platform linux/amd64 or a multi platform build |

---

## 10. Interview Questions on This Topic

This topic usually comes up as an opener: why would a team use Docker at all?

| Question | What a strong answer includes |
|---|---|
| What problem does Docker solve? | Environment differences, packaging the app with its runtime and libraries into an image |
| How does Docker fix works on my machine? | Runtime pinned in the Dockerfile, build once, same image in dev, CI and production |
| How do two apps with different versions share a server? | Separate containers, each with its own filesystem, sharing only the kernel |
| How do you roll back a containerised app? | Run the previous image tag or digest; images are immutable |
| What does Docker not solve? | Kernel and CPU architecture limits, bad code, data persistence, vulnerable base images |

#### A weak answer and a strong one

> Docker makes apps portable and solves the it works on my machine problem.

> Docker packages an app with its runtime, libraries and settings into an immutable image, so the image tested in CI is exactly what runs in production. That fixes environment mismatches, lets apps with conflicting versions share a host, and makes rollback a matter of running the previous tag. It does not fix bugs in the code or kernel and architecture differences. We once had a Python 3.8 versus 3.12 outage that a pinned base image would have prevented.

---

## 11. Try This Today

Recreate Rudra's version conflict and fix it in about 20 minutes, for free.

- **Install:** Docker Desktop on Windows or Mac (free for personal use and small businesses), or Docker Engine on an Ubuntu VM or free tier cloud instance.
- **Run two runtimes:** `docker run --rm python:3.8-slim python --version` and the same with `python:3.12-slim`. Notice nothing was installed on your machine.
- **Write a Dockerfile:** create `app.py` containing `import sys; print(sys.version)` and a Dockerfile with `FROM python:3.12-slim`, `COPY app.py .` and `CMD ["python", "app.py"]`.
- **Build and run:** `docker build -t hello-py:1.0 .` then `docker run --rm hello-py:1.0`. Change the base to 3.11, build as 1.1, and run both tags.
- **Check:** run `docker image ls hello-py` and note that both versions exist side by side, ready for a rollback.

---

## 12. Key Takeaways

- Most deployment surprises are environment problems, not code problems.
- A Dockerfile pins the runtime and libraries, and the image carries them everywhere.
- Containers let apps with conflicting versions share one server.
- Immutable images with tags and digests end server drift and make rollback a one line command.
- Docker Compose turns days of local setup into one command.
- Docker does not fix kernel or CPU architecture differences, bad code, lost data or vulnerable base images.
- Next up is **Virtual Machine vs Container**, which explains exactly why containers are lighter than VMs and where each one fits.
