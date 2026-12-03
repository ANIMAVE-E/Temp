# What is Docker?

*Docker › Docker Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-what-is-docker

Ishaan was a Java developer at a logistics startup in Gurugram. The team had just moved its route planning service to a new cloud setup, and on Monday the tech lead said, "Ship route-service as a Docker image by Friday." Ishaan had heard the word Docker in every standup for a year but had never used it. That evening Ishaan installed Docker, copied a command from a blog and ran `docker run nginx`.

The terminal froze, so Ishaan closed the tab and tried again with a port. This time Docker answered with `Bind for 0.0.0.0:8080 failed: port is already allocated`. By Wednesday night `docker ps -a` listed 11 forgotten containers, images were eating 3.4 GB of disk, and Ishaan was trying to SSH into a container as if it were a small server. Two and a half days were gone and nothing had shipped.

Nothing was wrong with Docker. Ishaan was just missing a clear picture of what Docker is and what happens when you type a command. That picture is what this topic gives you.

![Map of this topic. A black header node reads What is Docker? and points into a dashed box of six parts. The big idea, an app plus its needs. Building blocks, image, container and more. Under the hood, dockerd and runc. First commands, run, ps, logs and stop. Ishaan's first image, route-service:1.0. Interview questions, what they really ask.](../images/docker-what-is-docker/1796022636406-127971778.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Docker Actually Is

> 💡 **In one line**
> 
> Docker is an open source platform that packages an application with its runtime, libraries and settings into an image, and runs that image as an isolated process called a container on any machine that has a container engine.

Docker did not invent containers. Linux already had the kernel features that isolate processes. What Docker added in 2013 was a simple way to use them: one file to describe the environment, one command to build it, one command to run it, and a public place to share the result.

Today the word "Docker" means a few things at once. **Docker Engine** is the open source software that builds and runs containers on Linux. **Docker Desktop** is the app for Mac and Windows that runs Docker Engine inside a small Linux virtual machine for you. **Docker Hub** is the default public registry where images are stored. And Docker Inc. is the company behind all three.

> **Note**
> 
> Docker images follow the Open Container Initiative (OCI) standards. That is why an image you build with Docker also runs on Kubernetes, Podman or Amazon ECS without changes.

---

## 2. The Five Building Blocks

Almost every Docker conversation uses these five words. Get them straight and the rest of the course becomes much easier.

| Term | What it is | Everyday comparison | Example |
|---|---|---|---|
| Dockerfile | A text file with build instructions | A recipe | FROM eclipse-temurin:21-jre |
| Image | A read only package made of layers | A sealed lunch box | route-service:1.0 |
| Container | A running instance of an image | The lunch box opened and eaten | A java process on port 8080 |
| Registry | A server that stores and serves images | A shared fridge | Docker Hub, Amazon ECR, GHCR |
| Docker Engine | The daemon that builds and runs everything | The kitchen | dockerd on an Ubuntu server |

The relationship is simple. A Dockerfile is built into an image. An image is pushed to a registry. Any machine pulls the image and runs one or many containers from it. One image can start a hundred containers, just like one class can create a hundred objects.

> An image is what you ship. A container is what runs.

---

## 3. How Docker Works Under the Hood

When you type a docker command, the `docker` program does very little itself. It is a client that sends your request to a background service.

![Docker architecture from top to bottom. The docker CLI, the command you type, sends requests to dockerd, which exposes a REST API on docker.sock and is highlighted in yellow. dockerd talks to a registry such as Docker Hub, ECR or GHCR, and to containerd, which manages images and the container lifecycle. containerd uses runc, which sets up namespaces and cgroups and is highlighted in yellow. At the bottom, shown in black, is the container, which is a normal Linux process.](../images/docker-what-is-docker/1796022637159-406912468.png)

*The CLI only talks. dockerd, containerd and runc do the work.*

- **docker CLI:** the client. It talks to the daemon over the Unix socket `/var/run/docker.sock` on Linux.
- **dockerd:** the Docker daemon. It handles builds, images, networks and volumes, and pulls from registries.
- **containerd:** a separate daemon that manages the life of each container. Kubernetes nodes often run containerd directly, without dockerd.
- **runc:** a small tool that asks the Linux kernel to create the isolated process, using namespaces for what it can see and cgroups for what it can use.

The important idea: a container is not a tiny virtual machine. On the host it is a normal process with walls around it. You can even see it with `ps` on the server.

```bash
ps -eo pid,user,cmd | grep '[j]ava -jar'
```

*Run on the Linux host, not inside the container. The bracket trick stops grep from matching itself.*

```plaintext
  41873 1000     java -jar app.jar
```

---

## 4. What Happens When You Run docker run

![The docker run flow in two rows. First row from left to right: docker run nginx:1.27. Image local?, check the cache, highlighted in yellow. Pull layers, only the missing ones. Second row: Create container, with a writable layer and network. Start process, isolated by the kernel, highlighted in yellow. Running, with port 8080 mapped to 80, shown in black.](../images/docker-what-is-docker/1796022638002-623132329.png)

*One command, six steps. Most of them take milliseconds once the image is cached.*

1. **Request:** the CLI sends `run nginx:1.27` to dockerd.
2. **Look locally:** dockerd checks whether the image is already on this machine.
3. **Pull:** if not, it downloads the image from Docker Hub, layer by layer, skipping layers it already has.
4. **Create:** it adds a thin writable layer on top of the read only image and connects a network interface.
5. **Start:** containerd and runc start the main process inside new namespaces and cgroups.
6. **Run:** the container lives as long as that main process lives. When the process exits, the container stops.

That last step explains Ishaan's frozen terminal. Without `-d`, Docker attaches your terminal to the container's main process, so nginx's output takes over the screen.

---

## 5. Your First Docker Commands

The outputs below are from Docker Engine on an Ubuntu 24.04 server; your IDs, times and versions will differ.

#### Check that the client and daemon both work

```bash
docker run --rm hello-world
```

*`--rm` deletes the container as soon as it exits, so test runs do not pile up.*

```plaintext
Hello from Docker!
This message shows that your installation appears to be working correctly.

To generate this message, Docker took the following steps:
 1. The Docker client contacted the Docker daemon.
 2. The Docker daemon pulled the "hello-world" image from the Docker Hub.
    (amd64)
 3. The Docker daemon created a new container from that image which runs the
    executable that produces the output you are currently reading.
 4. The Docker daemon streamed that output to the Docker client, which sent it
    to your terminal.
```

The output above is trimmed. Notice that it describes the exact flow from the previous section.

#### Run a web server in the background

```bash
docker run -d --name web -p 8080:80 nginx:1.27
curl -sI localhost:8080 | head -2
```

*`-d` runs it detached, `--name` gives it a readable name and `-p 8080:80` maps port 8080 on the host to port 80 in the container.*

```plaintext
7c1e9a4b52d08f3e6a91c2b7d4f05e83a6c9b1d2e7f40a85c3b6d9e1f2a7c4b8
HTTP/1.1 200 OK
Server: nginx/1.27.5
```

#### See, inspect and clean up

```bash
docker ps --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}'
docker logs --tail 1 web
docker stop web && docker rm web
```

*`docker ps` lists running containers, `docker logs` shows the main process output and `stop` then `rm` removes the container.*

```plaintext
NAMES     IMAGE        STATUS          PORTS
web       nginx:1.27   Up 21 seconds   0.0.0.0:8080->80/tcp, [::]:8080->80/tcp
172.17.0.1 - - [30/Nov/2026:10:15:42 +0000] "HEAD / HTTP/1.1" 200 0 "-" "curl/8.5.0" "-"
web
web
```

---

## 6. Ishaan's First Image, Done Properly

On Thursday morning, with the picture clear, Ishaan wrote a five line Dockerfile next to the built jar.

```dockerfile
FROM eclipse-temurin:21-jre
WORKDIR /app
COPY target/route-service.jar app.jar
EXPOSE 8080
USER 1000
CMD ["java", "-jar", "app.jar"]
```

*`FROM` picks a base image with Java 21, `COPY` adds the jar, `EXPOSE` documents the port, `USER` avoids running as root and `CMD` is the main process.*

```bash
docker build -t route-service:1.0 .
docker run -d --name route -p 8080:8080 route-service:1.0
docker image ls route-service --format 'table {{.Repository}}\t{{.Tag}}\t{{.Size}}'
```

```plaintext
REPOSITORY      TAG       SIZE
route-service   1.0       312MB
```

Then Ishaan cleaned up the mess from earlier in the week. `docker container prune` removed the 11 stopped containers and `docker image prune` removed unused dangling images. The image was pushed to the company registry on Thursday at 4 PM, a day early, and the QA team ran exactly the same image the same evening.

> 💡 **What changed**
> 
> Ishaan stopped thinking of containers as small servers to log into. An image is a sealed package, a container is a process started from it, and dockerd does the work behind every command. With that model, every error message started to make sense.

---

## 7. Containers Compared With Virtual Machines

|  | Container | Virtual machine |
|---|---|---|
| What it includes | App, libraries, runtime | Full guest OS with its own kernel |
| Kernel | Shares the host kernel | Has its own kernel |
| Start time | Usually under a second | Often tens of seconds or more |
| Typical size | Tens to hundreds of MB | Several GB |
| Isolation | Process level, through kernel features | Hardware level, through a hypervisor |
| Runs a different OS kernel? | No, a Linux container needs a Linux kernel | Yes, Windows on Linux hosts and so on |

This is also why Docker Desktop on a Mac quietly runs a Linux VM. Linux containers need a Linux kernel, and macOS does not have one.

---

## 8. Common Myths

**✅ Pros**

- Reality: a container is an isolated Linux process that shares the host kernel.
- Reality: Docker Engine is open source and free; Docker Desktop has paid plans for larger companies.
- Reality: Kubernetes runs OCI images, so images built with Docker work there unchanged.
- Reality: containers stop when the main process exits; they are meant to be replaced, not patched.

**❌ Cons**

- Myth: a container is a lightweight virtual machine.
- Myth: Docker always costs money.
- Myth: Kubernetes dropped Docker, so Docker images are dead.
- Myth: you should SSH into a container to fix it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running without -d | The terminal is stuck on the container's output | Use -d for services and docker logs to read output |
| Reusing a busy host port | port is already allocated error | Check docker ps and pick a free host port |
| Never removing test containers | Hundreds of stopped containers and GBs of disk | Use --rm for tests and docker container prune |
| Using the latest tag | Different machines get different versions | Pin a version like nginx:1.27 |
| Editing files inside a running container | Changes vanish when it is replaced | Change the Dockerfile and rebuild |

---

## 10. Interview Questions on This Topic

Expect at least one of these in any DevOps or backend interview that mentions containers.

| Question | What a strong answer includes |
|---|---|
| What is Docker? | Packages app and dependencies into an image, runs it as an isolated container |
| Image vs container? | Read only layered template versus a running instance with a writable layer |
| Container vs VM? | Shared host kernel and process isolation versus a full guest OS on a hypervisor |
| What happens on docker run? | CLI to dockerd, pull if missing, create, start through containerd and runc |
| What isolates a container? | Namespaces for visibility and cgroups for resource limits |

#### A weak answer and a strong one

> Docker is a tool to make containers, which are like small virtual machines for running apps.

> Docker packages an app with its runtime and libraries into an OCI image, and runs it as a container, which is a normal Linux process isolated with namespaces and limited with cgroups. The CLI talks to dockerd, which uses containerd and runc underneath. Unlike a VM there is no guest kernel, so containers start in about a second. I recently containerised a Spring Boot service into a 312 MB image that QA and production run unchanged.

The strong answer corrects the VM idea, names the real parts and ends with real work the candidate did.

---

## 11. Try This Today

You need about 30 minutes and no money.

- **Get Docker:** on Linux or WSL, follow Docker's official Engine install guide for your distribution; on a Mac or Windows laptop, Docker Desktop is free for personal use. A free tier Ubuntu instance on AWS also works.
- **Test it:** run `docker run --rm hello-world` and read the four steps it prints.
- **Run a server:** `docker run -d --name web -p 8080:80 nginx:1.27`, open localhost:8080, then read `docker logs web`.
- **See the process:** on a Linux host run `ps -ef | grep [n]ginx` and find the container's nginx processes.
- **Clean up:** `docker stop web && docker rm web`, then `docker system df` to see how much disk Docker uses.

---

## 12. Key Takeaways

- Docker packages an app with everything it needs into an image and runs it as a container.
- Dockerfile builds an image, a registry stores it, and containers are running instances of it.
- The CLI talks to dockerd, which uses containerd and runc to start isolated Linux processes.
- A container shares the host kernel, which makes it light and fast, unlike a virtual machine.
- Use -d, --name, -p, --rm and pinned tags from day one to avoid the classic beginner mess.
- Next up is **Why Docker?**, which looks at the real problems teams had before containers and why Docker spread so quickly.
