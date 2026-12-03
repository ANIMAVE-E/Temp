# High-Level Request Flow (docker run)

*Docker › Docker Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-high-level-request-flow-docker-run

Esha was an SRE at a payments startup in Gurugram. The checkout API ran as Docker containers on six Ubuntu hosts behind a load balancer, about 14 containers per host. A security fix for Docker Engine came out on a Tuesday, and a teammate patched the first host by running `sudo systemctl restart docker` during the afternoon.

Every container on that host stopped. The restart policy brought most of them back, but two failed health checks and the host served errors for 7 minutes, right when merchants in Delhi were running a lunch time sale. The other five hosts still needed the patch the next day. Esha's manager asked a fair question: why does restarting a daemon kill applications that are already running, and can we avoid it? Answering that meant following one `docker run` command all the way down.

![Map of this topic. At the top is Request Flow of docker run. Below it are six parts: the four programs, CLI, dockerd, containerd and runc. The shim, why containers survive. CLI to API, HTTP over docker.sock. Esha's upgrade, restart without downtime. dockerd prepares, image, network and spec. And interview questions, what they really ask.](../images/docker-high-level-request-flow-docker-run/1796022768419-617490329.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Actually Happens When You Type docker run

> 💡 **In one line**
> 
> docker run is a relay: the CLI sends HTTP requests to dockerd, dockerd prepares the image, network and an OCI spec, containerd manages the container through a small shim process, and runc asks the Linux kernel to create the isolated process.

The previous topic showed the workflow from the outside: build, push, pull, run. This topic opens up the last step. A single `docker run` involves four separate programs, and each one can fail on its own. Knowing which one does what turns vague errors into quick fixes.

---

## 2. The Four Programs in the Chain

| Program | Talks to the next one using | Its job in docker run | Keeps running? |
|---|---|---|---|
| docker (CLI) | HTTP REST API on /var/run/docker.sock | Parses flags, sends create and start requests | No, exits or just streams output |
| dockerd | gRPC on containerd's socket | Images, networks, volumes, port mapping, OCI spec | Yes, a systemd service |
| containerd | Starts a shim process | Container lifecycle, snapshots, tasks | Yes, a systemd service |
| runc | Linux system calls | Creates namespaces and cgroups, starts the process | No, exits once the process starts |

![The request chain from top to bottom: the docker CLI makes a REST call over docker.sock. dockerd, highlighted in yellow, prepares the image, network and OCI spec. containerd handles gRPC calls and the container lifecycle. containerd-shim-runc-v2 runs one per container. runc, highlighted in yellow, sets up namespaces and cgroups and execs the process. At the bottom, shown in black, is the container process, nginx running in isolation.](../images/docker-high-level-request-flow-docker-run/1796022769184-961380784.png)

*Every docker run passes through the same chain of programs.*

You can see the real versions on any host with `docker version`. Under *Server* it lists the Engine, containerd and runc separately, because they are separate projects. Docker donated containerd to the CNCF, and runc is the reference implementation of the OCI runtime spec. Kubernetes nodes often run containerd and runc without dockerd at all.

---

## 3. Step 1: The CLI Turns Your Command Into API Calls

The `docker` binary does not create containers. It converts your flags into JSON and sends HTTP requests to dockerd, by default over the Unix socket `/var/run/docker.sock`. A `docker run -d` is really a create request followed by a start request.

```bash
curl -s --unix-socket /var/run/docker.sock http://localhost/version | jq '{Version, ApiVersion}'
```

*The same API the CLI uses, called directly with curl. Run it as a user in the docker group or with sudo.*

```plaintext
{
  "Version": "27.5.1",
  "ApiVersion": "1.47"
}
```

That output is from an Ubuntu 24.04 host running Docker Engine 27; your versions will differ. Two practical results follow from this design.

- **Permission errors come from the socket:** `permission denied while trying to connect to the Docker daemon socket` means your user cannot open docker.sock. Add the user to the `docker` group, and remember that this group is effectively root on the host.
- **The daemon can be remote:** `DOCKER_HOST=ssh://ops@10.0.4.12` or a `docker context` points the same CLI at another machine's daemon.

---

## 4. Step 2: dockerd Prepares Everything

When the create request arrives, dockerd does most of the visible work.

1. **Find the image:** if it is not on the host, the API returns *No such image*, and the CLI asks dockerd to pull it, then retries the create.
2. **Prepare storage:** a writable layer is added on top of the read only image layers.
3. **Set up networking:** a veth pair connects the container to the `docker0` bridge, it gets an IP such as 172.17.0.2, and `-p 8080:80` adds NAT rules.
4. **Mount volumes** and apply limits such as `--memory` and `--cpus`.
5. **Write an OCI spec:** a `config.json` describing the process, mounts, namespaces and cgroups, then hand it to containerd.

You can watch these steps happen. Run `docker events` in one terminal and the run command in another.

```bash
docker events --filter type=container --filter type=image --filter type=network &
docker run -d --name web -p 8080:80 nginx:1.27
```

```plaintext
Unable to find image 'nginx:1.27' locally
1.27: Pulling from library/nginx
Digest: sha256:9bc02ee2f39c552d604522f2307c819fa7f6ab07def42dc9e209e5a93691e179
Status: Downloaded newer image for nginx:1.27
2026-11-30T10:42:07.112834121+05:30 image pull nginx:1.27 (name=nginx)
2026-11-30T10:42:07.398120554+05:30 container create 4f9c8a2e71b0 (image=nginx:1.27, name=web)
2026-11-30T10:42:07.512238001+05:30 network connect 6b1e0d93c4aa (container=4f9c8a2e71b0, name=bridge, type=bridge)
2026-11-30T10:42:07.801455903+05:30 container start 4f9c8a2e71b0 (image=nginx:1.27, name=web)
4f9c8a2e71b0d5c6a3e8f1b2d7c9a4e0b5f6d8c1a2e3b4c5d6e7f8a9b0c1d2e3
```

IDs are shortened here and labels are trimmed; on your host the events show full IDs. The order tells the story: pull, create, connect to the network, start. Only the last line, the container ID, is printed by `docker run` itself.

---

## 5. Steps 3 and 4: containerd, the Shim and runc

dockerd passes the spec to containerd over gRPC. Docker's containers live in the `moby` namespace inside containerd, which is how they stay separate from anything else using the same containerd.

containerd does not start the process directly. For each container it launches a small helper, `containerd-shim-runc-v2`. The shim calls `runc`, and runc does the kernel level work: it creates namespaces for process IDs, network, mounts and hostname, places the process in cgroups for CPU and memory limits, switches to the container's root file system and finally executes the command. Then runc exits.

![Two rows. Top row: runc creates namespaces, then applies cgroup limits, then execs nginx as PID 1, highlighted in yellow. An arrow leads to the bottom row: runc exits because its job is done, the shim stays as the parent and holds stdio and the exit code, highlighted in yellow, so dockerd can restart while the container keeps running, shown in black.](../images/docker-high-level-request-flow-docker-run/1796022770019-795705275.png)

*runc only starts the container. The shim is what keeps it attached.*

```bash
ps -o pid,ppid,cmd -C containerd-shim-runc-v2,nginx
docker inspect -f '{{.State.Pid}}' web
```

*Look at the real process tree, then ask Docker for the container's main PID.*

```plaintext
    PID    PPID CMD
   4121       1 /usr/bin/containerd-shim-runc-v2 -namespace moby -id 4f9c8a2e71b0d5c6 -address /run/containerd/containerd.sock
   4142    4121 nginx: master process nginx -g daemon off;
   4189    4142 nginx: worker process
   4190    4142 nginx: worker process
4142
```

The shim's ID argument is shortened here. The important part is the PPID column. nginx's parent is the shim, and the shim's parent is PID 1. Neither dockerd nor containerd is the parent of your application. On the host, a container is just a normal Linux process with extra isolation.

> **Note**
> 
> Inside the container, nginx sees itself as PID 1 because it has its own PID namespace. On the host the same process is PID 4142. Same process, two views.

---

## 6. Esha's Upgrade: Restarting dockerd Without Downtime

Now the Tuesday incident makes sense. The container processes never depended on dockerd being alive; the shim holds them. But by default, when dockerd shuts down it stops its containers on purpose. Docker has a setting that changes this: **live restore**.

```json
{
  "live-restore": true
}
```

*/etc/docker/daemon.json. With live restore on, containers keep running while dockerd is down, and dockerd reconnects to them when it comes back.*

```bash
sudo systemctl reload docker
docker info --format '{{.LiveRestoreEnabled}}'
```

*Reloading applies this setting without restarting the daemon, so turning it on causes no downtime.*

```plaintext
true
```

> 💡 **Why this works**
> 
> Live restore is possible only because of the shim. runc has exited, containerd and dockerd are just managers, and the shim keeps each container's stdio and exit status safe. When dockerd returns, it reconnects to containerd and finds every container still running.

Esha's plan for the other five hosts looked like this.

1. Add `"live-restore": true` to daemon.json on every host and run `systemctl reload docker`.
2. Confirm with `docker info` that live restore is enabled.
3. Install the patched Docker Engine package, which restarts dockerd.
4. Check that container uptime in `docker ps` did not reset and the load balancer saw no errors.
5. For a major version upgrade, drain the host from the load balancer first, because live restore is meant for patch releases.

All five hosts were patched by 11 AM the next day. The checkout API served every request, and the uptime column still showed 3 days on each container.

---

## 7. Where docker run Fails, Layer by Layer

| Error you see | Layer that failed | What to check |
|---|---|---|
| permission denied ... docker.sock | CLI to dockerd | User in docker group, or use sudo |
| Cannot connect to the Docker daemon | dockerd not running | systemctl status docker and journalctl -u docker |
| pull access denied / manifest unknown | dockerd to registry | Image name, tag and docker login |
| port is already allocated | dockerd networking | ss -ltnp to find what holds the host port |
| OCI runtime create failed | runc | Bad command path, mounts or kernel limits in the message |
| Exited (137) soon after start | Kernel inside the container | Memory limit hit; check docker inspect for OOMKilled |

---

## 8. Common Myths

**✅ Pros**

- Reality: the CLI only sends API requests; dockerd, containerd and runc do the work.
- Reality: the shim is the parent of the container process, so dockerd can restart with live restore on.
- Reality: a container is a host process isolated with namespaces and cgroups.
- Reality: Kubernetes nodes usually run containerd and runc directly, without dockerd.

**❌ Cons**

- Myth: the docker binary itself creates and runs containers.
- Myth: every container dies the moment dockerd restarts, no matter what.
- Myth: a container is a small virtual machine with its own kernel.
- Myth: Kubernetes needs Docker Engine on every node to run containers.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Restarting docker during traffic | All containers on the host stop | Enable live restore or drain the host first |
| Adding everyone to the docker group | Every member effectively gets root | Limit the group and prefer sudo or rootless mode |
| Exposing the API on TCP 2375 | Anyone on the network can run containers | Use SSH contexts or TLS on 2376 |
| Debugging only with docker logs | runc and daemon errors never appear there | Read journalctl -u docker and docker events too |
| Killing the shim to stop a container | Exit status is lost and state gets confused | Use docker stop or docker kill |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What happens when you run docker run? | CLI REST call, dockerd prepares image, network, spec; containerd, shim, runc |
| What is the role of containerd-shim? | Parent of the container process, holds stdio and exit code, lets daemons restart |
| What does runc do? | OCI runtime: namespaces, cgroups, root file system, exec, then exits |
| How do you upgrade Docker without downtime? | live-restore for patch releases, or drain the host first |
| Why is the docker group dangerous? | Access to docker.sock means root equivalent control of the host |

#### A weak answer and a strong one

> docker run downloads the image and starts the container using the Docker engine.

> The CLI sends create and start requests to dockerd over docker.sock. dockerd pulls the image if needed, sets up the writable layer, network and port NAT, and writes an OCI spec. containerd starts a shim for the container, the shim calls runc, and runc creates namespaces and cgroups and execs the process, then exits. Because the shim stays as the parent, we enabled live restore and patched Docker on six hosts with no downtime.

The strong answer names every program, says what each one does, and links the internals to a real operations result.

---

## 11. Try This Today

Do this on any Linux VM with Docker Engine, such as a free tier cloud instance or a local Multipass VM, in about 20 minutes.

- **Watch the relay:** run `docker events` in one terminal and `docker run -d --name web nginx:1.27` in another.
- **Call the API:** use the curl command from section 3 and compare it with `docker version`.
- **Find the shim:** run the `ps` command from section 5 and confirm who the parent of nginx is.
- **Test live restore:** enable it, reload, run `sudo systemctl restart docker` and check that `docker ps` uptime did not reset.

---

## 12. Key Takeaways

- docker run is a relay: CLI, dockerd, containerd, shim, runc, then your process.
- The CLI only sends REST requests over /var/run/docker.sock; access to that socket is root level access.
- dockerd handles images, networks, volumes and the OCI spec; runc talks to the kernel and exits.
- The shim is the parent of the container process, which is what makes live restore possible.
- Match an error to its layer and you know which log or command to check first.
- Next up is **What is a Docker Image?**, which looks inside the read only layers that every container in this flow starts from.
