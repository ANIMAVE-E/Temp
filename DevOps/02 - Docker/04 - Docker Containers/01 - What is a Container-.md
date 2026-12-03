# What is a Container?

*Docker › Docker Containers*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-what-is-a-container

Aanya was a backend engineer at an edtech company in Hyderabad with about 40,000 college students on its platform. Aanya owned the assignment upload service, a small Python API that ran in a Docker container on one EC2 instance. Students uploaded PDFs, the API saved them to `/app/uploads`, and teachers downloaded them later. It had worked smoothly for three months.

One Friday evening Aanya shipped a small fix. The deploy script did what it always did: `docker rm -f` on the old container and `docker run` on the new image. On Saturday morning the support inbox had 312 emails. Every assignment uploaded on Friday, around 1,800 files and 6 GB of PDFs, was gone. The server disk was fine. The image was fine. The files had simply been deleted along with the old container.

Aanya had always thought of a container as a tiny virtual machine with its own disk. That picture was wrong, and it cost a weekend of apologies. This lesson replaces it with the real one.

![Map of this topic. A black header node named What is a Container? points to six parts. Just a process, on the host kernel. See it yourself, with docker top, ps and diff. Image vs container, the recipe and the running dish. The writable layer, why files vanish. Namespaces and cgroups, what it sees and what it uses. And interview questions, what they really ask.](../images/docker-what-is-a-container/1796022749958-322590301.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Container Actually Is

> 💡 **In one line**
> 
> A container is an ordinary Linux process started from an image, which the host kernel isolates with namespaces, limits with cgroups and gives its own thin writable layer on top of the image's read only layers.

There is no separate operating system inside a container and no hidden kernel. When you run `docker run nginx`, the nginx master process runs on the same kernel as everything else on the host. Docker asks the kernel to give that process a private view of process IDs, network interfaces, hostname and filesystem, and to cap how much CPU and memory it can use. To the process it feels like a machine of its own. To the host it is just another process.

Docker did not invent these kernel features. Namespaces and cgroups existed in Linux for years before Docker launched in 2013. What Docker added was the image format and a simple command line that made them easy to use.

> A container is a process with a costume on. Take off the costume and it is still a process.

---

## 2. Image vs Container

The image is the recipe. The container is the dish cooked from it. You can cook many dishes from one recipe, and eating one does not change the recipe.

|  | Image | Container |
|---|---|---|
| What it is | Read only layers plus metadata | A running or stopped process with a writable layer |
| Changes over time? | Never, a new build makes a new image | Yes, its writable layer changes as it runs |
| How many? | One image, for example nginx:1.28 | Any number started from that image |
| Created by | docker build or docker pull | docker run or docker create |
| Listed with | docker image ls | docker ps, add -a for stopped ones |
| Removed with | docker image rm | docker rm, which also deletes its writable layer |

---

## 3. Under the Hood: Namespaces, cgroups and the Runtime

Two kernel features do the isolation. Everything else is tooling around them.

![Three levels. At the top, two containers side by side: web, running nginx, which sees itself as PID 1, and uploads-api, running Python, which also sees itself as PID 1. Below them, two yellow boxes: namespaces, which control what each process can see, and cgroups, which control how much CPU and RAM it can use. At the bottom a black box: one host kernel, shared by every container.](../images/docker-what-is-a-container/1796022751198-79653870.png)

*Every container on a host shares one kernel. Namespaces and cgroups are what make them feel separate.*

- **PID namespace:** the container sees its own process tree, with its main process as PID 1.
- **Network namespace:** its own interfaces, IP address, routing table and ports.
- **Mount namespace:** its own filesystem tree, built from the image layers.
- **UTS and IPC namespaces:** its own hostname and its own shared memory and message queues.
- **cgroups:** limits and accounting for memory, CPU, process count and disk I/O. Flags like `--memory 512m` and `--cpus 1` become cgroup settings.

#### Who actually starts the process

When you type `docker run`, several programs pass the job along before your app starts.

1. The `docker` CLI sends the request to the Docker daemon, `dockerd`, over `/var/run/docker.sock`.
2. `dockerd` pulls the image if needed and hands the container to `containerd`.
3. `containerd` prepares the filesystem and starts a small shim process for the container.
4. The shim calls `runc`, which creates the namespaces and cgroups and starts your process inside them.
5. `runc` exits. The shim stays as the parent, collecting the exit code and logs.

`runc` follows the OCI runtime specification, an open standard. That is why Kubernetes nodes running containerd or CRI-O can run the very same images you build with Docker.

---

## 4. See It With Your Own Eyes

Start a container and look at it from both sides. These outputs are from an Ubuntu 24.04 EC2 instance with Docker Engine; your IDs and numbers will differ.

```bash
docker run -d --name web -p 8080:80 nginx:1.28
docker top web
```

*`docker top` lists the processes inside a container, using host PIDs.*

```plaintext
UID     PID     PPID    C    STIME   TTY   TIME       CMD
root    48211   48188   0    10:42   ?     00:00:00   nginx: master process nginx -g daemon off;
101     48262   48211   0    10:42   ?     00:00:00   nginx: worker process
101     48263   48211   0    10:42   ?     00:00:00   nginx: worker process
```

```bash
ps -o pid,user,cmd -p "$(docker inspect --format '{{.State.Pid}}' web)"
```

*Ask the host's own ps about the container's main process.*

```plaintext
    PID USER     CMD
  48211 root     nginx: master process nginx -g daemon off;
```

The host sees nginx as PID 48211, a normal process. Its parent, 48188, is the containerd shim. Now look from inside a container.

```bash
docker run --rm alpine:3.22 ps
uname -r
docker run --rm alpine:3.22 uname -r
```

*Inside, ps sees only itself. Both uname commands print the same kernel.*

```plaintext
PID   USER     TIME  COMMAND
    1 root      0:00 ps
6.8.0-1021-aws
6.8.0-1021-aws
```

Inside its PID namespace, `ps` believes it is PID 1 and the only process alive. And the Alpine container reports the Ubuntu host's kernel, because there is no other kernel to report.

---

## 5. The Writable Layer, and Why Aanya's Files Vanished

Image layers are read only and shared by every container started from that image. Each container gets one extra thin **writable layer** on top. Any file the process creates or changes lands there, using copy on write through the overlay2 storage driver or the containerd overlayfs snapshotter.

![Layers as one container sees them. A black node, the container sees slash as one merged filesystem, has two children. On one side, the yellow writable layer, deleted with the container, sits on top of three read only image layers: the app code layer, the pip install layer and the base layer python:3.13-slim. On the other side, the named volume uploads is mounted at /app/uploads and leads to a grey node: survives docker rm, lives in /var/lib/docker/volumes.](../images/docker-what-is-a-container/1796022752163-587374188.png)

*The writable layer belongs to one container. A volume lives outside it.*

```bash
docker exec web sh -c 'echo hello > /usr/share/nginx/html/note.txt'
docker diff web | grep html
```

*`docker diff` shows what changed in the writable layer: A for added, C for changed, D for deleted.*

```plaintext
C /usr/share/nginx/html
A /usr/share/nginx/html/note.txt
```

```bash
docker rm -f web
docker run -d --name web -p 8080:80 nginx:1.28
docker exec web ls /usr/share/nginx/html
```

*Remove and recreate the container, then look for the file.*

```plaintext
50x.html
index.html
```

`note.txt` is gone. That is exactly what happened to the 1,800 assignments. Stopping a container keeps its writable layer, but `docker rm` deletes it, and every deploy that recreates containers does the same. Data that must outlive a container belongs in a volume or in object storage such as Amazon S3.

---

## 6. Containers vs Virtual Machines

|  | Container | Virtual machine |
|---|---|---|
| Kernel | Shares the host kernel | Runs its own full guest kernel |
| Isolation | Namespaces and cgroups | Hypervisor and virtual hardware |
| Start time | Usually under a second | Tens of seconds to minutes |
| Typical size | MBs to a few hundred MB | Several GB |
| Run Windows on Linux? | No, a Linux container needs a Linux kernel | Yes, any OS the hypervisor supports |
| Security boundary | Thinner, one kernel bug can affect all | Stronger, separate kernels |

This is also why Docker Desktop on macOS and Windows quietly runs a small Linux VM. Linux containers need a Linux kernel, and a Mac does not have one.

---

## 7. Aanya's Service, Fixed Properly

On Monday, Aanya rebuilt the deploy with the real model of a container in mind.

```bash
docker volume create uploads
docker run -d --name uploads-api --restart unless-stopped \
  --memory 512m --cpus 1 -p 8000:8000 \
  -v uploads:/app/uploads assignments-api:2.3.0
docker stats --no-stream uploads-api
```

*A named volume for uploads, plus cgroup limits so one bad request cannot eat the whole server.*

```plaintext
CONTAINER ID   NAME          CPU %     MEM USAGE / LIMIT   MEM %     NET I/O         BLOCK I/O        PIDS
7c41e09d2b5a   uploads-api   0.42%     86.3MiB / 512MiB    16.86%    14.2kB / 9.8kB  4.1MB / 1.2MB    5
```

- **-v uploads:/app/uploads:** mounts the named volume over the upload folder, so files skip the writable layer and survive any number of redeploys.
- **--memory 512m and --cpus 1:** cgroup limits. If the API leaks memory, only this container is killed, not the whole host.
- **--restart unless-stopped:** the daemon restarts the process if it crashes or the server reboots.

Two weeks later the team moved uploads to S3 so they could run three API containers behind a load balancer. The deploy script still removes and recreates containers on every release, and not a single file has gone missing since.

> 💡 **What changed**
> 
> Aanya stopped treating the container as a little server to keep alive and started treating it as a disposable process. Anything worth keeping now lives outside it.

---

## 8. Common Myths

**✅ Pros**

- Reality: a container is a host process; it shares the host kernel.
- Reality: data in the writable layer is deleted with docker rm.
- Reality: Linux containers need a Linux kernel, so Docker Desktop runs a Linux VM.
- Reality: isolation is good but thinner than a VM, so run as non root and patch the host.

**❌ Cons**

- Myth: a container is a lightweight virtual machine with its own OS.
- Myth: files inside a container are saved like files on a VM disk.
- Myth: containers run natively on any operating system.
- Myth: containers are fully isolated, so security does not matter.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Saving uploads or databases in the writable layer | Data disappears on docker rm or redeploy | Use a named volume or object storage |
| Treating a container like a server to SSH into | Manual fixes vanish on the next deploy | Change the image, rebuild and redeploy |
| Running without memory limits | One leaky container starves the whole host | Set --memory and --cpus |
| Confusing images and containers | Deleting the wrong thing or expecting edits to persist | Images are recipes, containers are runs |
| Assuming a container has its own kernel | Kernel tuning or modules surprise you | Remember every container shares the host kernel |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a container? | Isolated host process, namespaces, cgroups, writable layer on an image |
| Container vs VM? | Shared kernel vs own kernel, start time, size, isolation strength |
| Image vs container? | Read only layers vs a running instance with its own writable layer |
| What happens to files when a container is removed? | Writable layer is deleted; use volumes for persistent data |
| What does runc do? | OCI runtime that sets up namespaces and cgroups and starts the process |

#### A weak answer and a strong one

> A container is a lightweight VM that packages an app with its dependencies.

> A container is a normal Linux process started from an image. The kernel isolates it with namespaces for PIDs, network and mounts, and limits it with cgroups. It shares the host kernel, so it starts in under a second, and it gets a writable layer that is deleted with docker rm. I learned that the hard way once, and now anything that must persist goes into a volume or S3.

The strong answer names the mechanism, contrasts it with a VM without saying the word, and shows a real consequence the candidate has handled.

---

## 11. Try This Today

You need Docker on any machine, or a free tier Ubuntu instance. It takes about 15 minutes.

- **Start nginx:** `docker run -d --name web -p 8080:80 nginx:1.28` and open `localhost:8080`.
- **Find it on the host:** run `docker top web`, then on Linux find the same PID with `ps`.
- **Compare kernels:** run `docker run --rm alpine:3.22 uname -r` and compare it with the host or the Docker Desktop VM.
- **Lose a file on purpose:** create a file with `docker exec`, check `docker diff`, then remove and recreate the container.
- **Keep it with a volume:** repeat with `-v demo:/usr/share/nginx/html` and confirm the file survives.

---

## 12. Key Takeaways

- A container is a Linux process on the host kernel, not a small VM.
- Namespaces decide what it can see; cgroups decide how much it can use.
- docker, dockerd, containerd, the shim and runc pass the job along to start it.
- The writable layer is deleted with docker rm, so persistent data goes in volumes or object storage.
- One image can start many containers, and none of them change the image.
- Next up is **Container Lifecycle**, which follows a container through created, running, paused, stopped and removed, and the commands that move it between them.
