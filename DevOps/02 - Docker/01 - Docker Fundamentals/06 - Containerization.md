# Containerization

*Docker › Docker Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-containerization

Mira was a backend engineer at a logistics startup in Pune. The team's route planning service told about 1,200 delivery riders which stop to take next, and it ran on 8 virtual machines behind a load balancer. Releases went out through a shell script that logged into each machine, pulled the code from Git and ran `pip install -r requirements.txt`. On Mira's laptop everything passed. It always did.

One Saturday the release used a Python `match` statement, which needs Python 3.10 or newer. Five of the VMs had Python 3.12. Three older ones still had Python 3.8 from an Ubuntu 20.04 image nobody had replaced. Those three crashed on start with a `SyntaxError`, and the load balancer kept sending 3 of every 8 requests to them. For 25 minutes riders saw a spinner instead of a route, and about 4,000 requests failed. The rollback took another 40 minutes because pip had to reinstall old versions and one package mirror kept timing out.

In the incident review, the CTO asked a simple question: why can the same code behave differently on eight machines? The honest answer was that the team shipped code, not the environment the code needed. Containerization fixes exactly that, and this lesson shows how.

![Map of this topic. A black header box says Containerization and points to a dashed group of six boxes in two rows. Top row: The core idea, one package, any host. Kernel tricks, namespaces and cgroups. The image format, OCI layers and registries. Bottom row: Many runtimes, Podman and containerd. At work, Mira's 8 server rollout. Interview questions, what they really ask.](../images/docker-containerization/1796022480066-378610377.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Containerization Actually Is

> 💡 **In one line**
> 
> Containerization is packaging an application together with its runtime, libraries and settings into a standard image, then running that image as an isolated process that shares the host's kernel, so it behaves the same on every machine.

The key word is **standard**. A container image is not a zip file with a README that says "install Python 3.12 first". The Python interpreter, the pip packages, the system libraries and the start command are all inside it. The host only needs a container runtime and a compatible kernel.

Docker is the tool that made this popular in 2013, but containerization is the bigger idea. Docker is one implementation. Podman, containerd and CRI-O are others, and they all run the same images. Kubernetes and the cloud care about containers, not about Docker as a brand.

> You stop shipping code and hoping the server is ready. You ship the server's userland along with the code.

---

## 2. How We Got Here: Bare Metal, VMs, Containers

Containerization is the third step in a long search for a cheap way to run many isolated apps on shared hardware.

| Era | How apps were isolated | Main pain |
|---|---|---|
| Bare metal | One app per physical server | Servers sat mostly idle and new ones took weeks to buy |
| Virtual machines | A hypervisor runs many guest operating systems | Each VM carries a full OS: GBs of disk, its own boot, its own patching |
| Containers | Isolated processes on one shared kernel | Weaker isolation than a VM, and the image must match the host kernel family |

Each step did not kill the one before it. Most containers in the cloud still run inside VMs, such as EC2 instances or Kubernetes worker nodes.

Linux had the pieces for years before Docker: chroot from the Unix days, namespaces added to the kernel gradually through the 2000s, and cgroups merged in 2008. Docker's real contribution was a friendly workflow and a portable image format, which later became the open standard from the **Open Container Initiative** (OCI), started in 2015.

---

## 3. The Kernel Tricks: Namespaces and cgroups

A container is not a tiny virtual machine. It is a normal Linux process that the kernel lies to, in two ways.

- **Namespaces:** control what a process can see. The PID namespace gives it its own process list, the network namespace its own interfaces and ports, the mount namespace its own file system view, and UTS its own hostname. There are also IPC, user, cgroup and time namespaces.
- **cgroups:** control what a process can use: CPU time, memory, number of processes and disk I/O. Modern distributions such as Ubuntu 22.04 and newer use cgroups v2 by default.

![Three containers sit side by side at the top: route-planner running Python 3.12, billing running Java 21, and a proxy running nginx 1.27. Below them, in yellow, are namespaces, which decide what each one can see, and cgroups, which decide what each one can use. Both point down to a black box: one shared Linux kernel on one host.](../images/docker-containerization/1796022480792-771601106.png)

*Three different runtimes on one machine, isolated by the kernel, not by separate operating systems.*

#### See a namespace with your own eyes

You can create a PID namespace without Docker at all. Run this on a Linux VM you own, not on a shared server.

```bash
sudo unshare --pid --fork --mount-proc bash
ps aux
```

*`unshare` starts bash in a new PID namespace. `--mount-proc` mounts a fresh /proc so ps sees only that namespace.*

```plaintext
USER         PID %CPU %MEM    VSZ   RSS TTY      STAT START   TIME COMMAND
root           1  0.0  0.1   8836  5504 pts/0    S    10:42   0:00 bash
root           8  0.0  0.1  10884  4352 pts/0    R+   10:42   0:00 ps aux
```

Inside, bash believes it is PID 1 and the only thing running. On the host it has an ordinary PID like 48213. Type `exit` to leave. That is the heart of every container.

#### See a cgroup limit

```bash
docker run -d --name planner --memory 512m --cpus 1 route-planner:1.4.0
docker stats --no-stream planner
docker exec planner cat /sys/fs/cgroup/memory.max
```

*Start a container capped at 512 MB of RAM and one CPU, check its live usage, then read the limit the kernel enforces.*

```plaintext
CONTAINER ID   NAME      CPU %     MEM USAGE / LIMIT   MEM %     NET I/O       BLOCK I/O   PIDS
9c41e7a2b1f0   planner   3.42%     187.4MiB / 512MiB   36.60%    1.2kB / 0B    0B / 0B     5
536870912
```

The last line is 512 MiB in bytes, written by Docker into the container's cgroup. If the app goes past it, the kernel's OOM killer stops the process, and `docker inspect` will show `OOMKilled: true`. Outputs here are from an Ubuntu 24.04 host; your numbers will differ.

---

## 4. The Image: A Standard Package Format

The thing you ship is an **image**: a stack of read only file system layers plus a small JSON config that says which command to run, which user, which ports and which environment variables. The OCI defines three specs: the image format, the runtime behaviour, and how registries store and serve images.

Here is the Dockerfile Mira's team ended up with for the route planner.

```dockerfile
FROM python:3.12-slim
RUN useradd --create-home --uid 10001 planner
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
USER 10001
EXPOSE 8000
CMD ["gunicorn", "--bind", "0.0.0.0:8000", "app:app"]
```

*The Python version is fixed by the base image, dependencies are installed at build time, and the app runs as a non root user.*

- **FROM:** picks the base image. Python 3.12 is now part of the package, not a hope about the server.
- **COPY requirements.txt then RUN pip install:** comes before copying the code, so the dependency layer is reused from cache when only code changes.
- **USER:** drops root by switching to the planner user's numeric ID. A process that escapes its container as a normal user does far less damage.
- **CMD:** is the default start command, written in JSON array form so signals reach gunicorn directly.

```bash
docker build -t route-planner:1.4.0 .
docker image inspect --format '{{.Os}}/{{.Architecture}}, {{len .RootFS.Layers}} layers' route-planner:1.4.0
```

```plaintext
linux/amd64, 9 layers
```

Once pushed, every image gets a **digest** such as `sha256:4f1c...`, a hash of its content. A tag like `1.4.0` can be moved to point at a new image; a digest cannot change. Pulling by digest is how you guarantee all eight servers run exactly the same bytes.

![Two rows. Top row from left to right: the Dockerfile, the recipe kept in Git. Build once, in CI. The OCI image made of read only layers, in yellow. An arrow goes down to the bottom row: the registry stores it by tag plus digest. Every host pulls the same digest. Running containers that are identical everywhere, in black.](../images/docker-containerization/1796022481641-544356129.png)

*Build once, store once, run the same bytes everywhere.*

---

## 5. One Image, Many Runtimes

Because the format is open, the image Mira builds with Docker runs unchanged under other tools.

| Tool | What it is | Where you meet it |
|---|---|---|
| Docker Engine | dockerd daemon plus CLI, using containerd and runc underneath | Developer laptops, CI runners, single servers |
| Podman | Daemonless engine with a Docker compatible CLI, rootless by default | RHEL, Fedora and teams that avoid a root daemon |
| containerd | Lower level runtime that manages images and containers | Most managed Kubernetes services, such as EKS, GKE and AKS |
| CRI-O | Runtime built only to serve Kubernetes | Red Hat OpenShift |
| runc and crun | Low level runtimes that actually create the namespaces and cgroups | Called by all of the above |

Kubernetes removed its built in Docker integration (dockershim) in version 1.24 in 2022. Images built with `docker build` kept working everywhere, because nodes run containerd or CRI-O and those read the same OCI images. That is the practical value of a standard.

> **Note**
> 
> Containers share the host kernel, so a Linux image needs a Linux kernel. On a Mac or Windows laptop, Docker Desktop and Podman Desktop quietly run a small Linux VM to provide one. Windows containers exist too, but they need a Windows host.

---

## 6. Mira's Rollout, Done Properly

Two weeks after the incident, the team moved the route planner to containers. The servers stayed the same; only the way code reached them changed.

1. **Write the Dockerfile** above and commit it next to the code.
2. **Build once in CI** on every merge, tagged with the Git commit, for example `route-planner:7f3a9c2`.
3. **Run the tests inside that image**, not on the runner, so the tested bytes are the shipped bytes.
4. **Push to a private registry** such as Amazon ECR and record the digest.
5. **Roll out two servers at a time**: pull the digest, start the new container, check `/health`, then move on.
6. **Roll back** by starting the previous tag, which is still cached on every host.

```bash
docker pull registry.example.com/route-planner@sha256:4f1c9e0b7a2d
docker rm -f planner
docker run -d --name planner --restart unless-stopped -p 8000:8000 --memory 512m registry.example.com/route-planner@sha256:4f1c9e0b7a2d
curl -fsS http://localhost:8000/health
```

*The per server steps. The digest here is shortened for the page; a real one has 64 hex characters.*

```plaintext
{"status":"ok","python":"3.12.8","version":"7f3a9c2"}
```

The next release went to all 8 machines in about 6 minutes. A later bad build was rolled back in under 2 minutes, with no pip and no mirror involved. The old Ubuntu 20.04 VMs no longer mattered, because the Python version lived in the image.

> 💡 **What changed**
> 
> The servers did not change. What changed is the unit of delivery: instead of shipping code and trusting each machine, the team shipped one tested image and asked each machine only for a kernel and a container runtime.

---

## 7. Common Myths

**✅ Pros**

- Reality: a container is a normal Linux process with namespaces and cgroups applied.
- Reality: Docker is one tool; Podman, containerd and CRI-O run the same OCI images.
- Reality: containers share the host kernel, so isolation is weaker than a VM unless you add more layers.
- Reality: an image fixes the userland, but the kernel, CPU architecture and config still come from outside.

**❌ Cons**

- Myth: a container is a lightweight virtual machine with its own kernel.
- Myth: containerization and Docker are the same thing.
- Myth: containers are automatically as secure as VMs.
- Myth: once it is in a container it will run identically on literally any machine.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using the latest tag in production | Two servers pull on different days and get different images | Pin a version tag or, better, a digest |
| Building the image separately on each server | Each build resolves packages again and can differ | Build once in CI and pull everywhere |
| Running the app as root | An escape from the container lands as root on the host | Add a USER line with a non root user |
| No memory limit | One leaking container starves every other one on the host | Set --memory and watch docker stats |
| Building on an M series Mac and deploying to x86 | exec format error on the server | Build with --platform linux/amd64 or a multi platform build |
| Storing data inside the container | Data vanishes when the container is replaced | Use volumes or a managed database |

---

## 9. Interview Questions on This Topic

Expect at least one of these early in any DevOps or SRE interview.

| Question | What a strong answer includes |
|---|---|
| What is containerization? | App plus dependencies in a standard image, run as an isolated process on a shared kernel |
| Container vs VM? | Shared kernel vs guest OS, start time in seconds vs minutes, isolation trade off |
| What isolates a container? | Namespaces for visibility, cgroups for resource limits |
| Is Docker required to run containers? | No; OCI images run on Podman, containerd, CRI-O; Kubernetes dropped dockershim in 1.24 |
| How do you guarantee every server runs the same build? | Build once, push, deploy by digest rather than a mutable tag |

#### A weak answer and a strong one

> Containerization means using Docker to make the app lightweight, like a small VM.

> Containerization packages the app with its runtime and libraries into an OCI image and runs it as an isolated process on the host kernel, using namespaces for what it can see and cgroups for what it can use. Docker popularised it, but containerd and CRI-O run the same images in Kubernetes. In a past project we moved 8 VMs from pip based deploys to one image built in CI and deployed by digest, and rollbacks dropped from 40 minutes to under 2.

The strong answer names the mechanism, separates the idea from the tool and ends with a measured result.

---

## 10. Try This Today

Everything here is free and takes about 30 minutes on any Linux VM, WSL or a free tier cloud instance with Docker installed.

- **Namespaces:** run `sudo unshare --pid --fork --mount-proc bash`, then `ps aux`, and compare with `ps aux` on the host.
- **Same image, two runtimes:** run `docker run --rm python:3.12-slim python -V`, and if you have Podman, `podman run --rm docker.io/library/python:3.12-slim python -V`. Both print the same version.
- **cgroups:** start `docker run -d --name cap --memory 128m nginx` and read `docker exec cap cat /sys/fs/cgroup/memory.max`.
- **Digests:** run `docker image inspect --format '{{index .RepoDigests 0}}' python:3.12-slim` and note the sha256 value. Clean up with `docker rm -f cap`.

---

## 11. Key Takeaways

- Containerization ships the application together with its runtime and libraries as one standard image.
- A container is a Linux process isolated by namespaces and limited by cgroups, sharing the host kernel.
- OCI images run on Docker, Podman, containerd and CRI-O, which is why Kubernetes could drop dockershim.
- Build once, push to a registry and deploy by digest so every server runs the same bytes.
- Containers do not replace VMs; in the cloud they usually run on top of them.
- Next up is **Docker Use Cases**, which walks through where teams actually use Docker day to day, from laptops and CI to ML and legacy apps.
