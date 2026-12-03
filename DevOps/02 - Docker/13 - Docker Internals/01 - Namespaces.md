# Namespaces

*Docker › Docker Internals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-namespaces

Advik was an SRE at a logistics company in Chennai that handled about 90,000 parcel bookings a day. One Tuesday at 11:40 AM, the orders API started timing out on roughly one request in three. The API ran in Docker on four EC2 hosts, and its logs said only one thing: `redis: dial tcp: i/o timeout`. In 40 minutes about 1,800 bookings failed.

Advik tried the obvious move, `docker exec -it orders-api sh`, and got an error. The team had moved to a distroless image a month earlier for security, so there was no shell, no `ss`, no `curl` and no `ping` inside the container. Another 35 minutes went into rebuilding a debug version of the image. The real fix, once found, took one line.

What Advik did not know yet was that a container is not a box you have to climb into. It is an ordinary Linux process wearing a few **namespaces**, and the host can step into those namespaces with its own tools whenever it likes. This module opens up Docker's internals, and namespaces are the first piece.

![Map of this topic. A black header node reads Namespaces and points to six parts in a dashed box. Top row: what a namespace is, a private view; the eight types, pid, net, mnt and more; how Docker creates them with runc and clone flags. Bottom row: debugging with nsenter by stepping inside from the host; sharing namespaces on purpose with host and container modes; and user namespaces, root that is not root.](../images/docker-namespaces/1796028517021-186315609.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Namespace Is

> 💡 **In one line**
> 
> A Linux namespace wraps one global kernel resource, such as the process list, the network stack or the mount table, and gives a group of processes their own private copy of it, so they see only what is inside their namespace.

Nothing is duplicated in hardware. There is still one kernel, one CPU and one network card. What changes is the *view*. A process in a new PID namespace sees itself as PID 1. A process in a new network namespace sees its own `eth0`, its own routing table and its own `localhost`.

Docker did not invent any of this. Namespaces were added to the Linux kernel piece by piece over many years. Docker, and the runc runtime underneath it, simply packages them so that one command creates a full set. Namespaces decide what a container can **see**. Cgroups, the next topic, decide what it can **use**.

> A container is not a small virtual machine. It is a normal process that has been given a private view of the system.

---

## 2. The Eight Namespace Types

Current Linux kernels have eight namespace types. Docker uses six of them by default.

| Namespace | What it isolates | Docker default | Flag to share instead |
|---|---|---|---|
| mnt | Mount points, so the container sees its own root file system | Private | None; use -v for specific paths |
| pid | Process IDs, so the app sees itself as PID 1 | Private | --pid=host or --pid=container:NAME |
| net | Interfaces, IPs, routes, ports, iptables rules | Private | --network=host or --network=container:NAME |
| uts | Hostname and domain name | Private | --uts=host |
| ipc | Shared memory, semaphores, message queues | Private | --ipc=host or --ipc=container:NAME |
| cgroup | The view of the cgroup tree | Private on cgroup v2 hosts | --cgroupns=host |
| user | User and group ID mapping | Shared with host unless remapped | --userns=host to opt out of remapping |
| time | Boot and monotonic clocks | Not used by Docker | Not applicable |

The user namespace row surprises people. By default, root inside a Docker container is the same UID 0 as root on the host. It is fenced in by dropped capabilities, seccomp and AppArmor or SELinux, but it is not remapped. Section 7 covers how to change that.

---

## 3. How Docker Creates Them

When you run a container, the request passes from the Docker CLI to dockerd, then to containerd, and finally to runc. runc is the piece that talks to the kernel.

![Flow from top to bottom. docker run orders-api sends the request to dockerd. containerd and runc read the OCI runtime spec. In yellow, runc calls clone and unshare with flags such as CLONE_NEWPID, CLONE_NEWNET and CLONE_NEWNS. New namespaces are created: pid, net, mnt, uts, ipc and cgroup. In black, the process starts as PID 1 inside the container while the host sees it as PID 2481.](../images/docker-namespaces/1796028517776-336218151.png)

*runc asks the kernel for new namespaces with clone and unshare flags, then starts your process inside them.*

The system calls are `clone()`, which creates a process in new namespaces, `unshare()`, which moves the calling process into new ones, and `setns()`, which joins an existing one. Every tool in this lesson is a thin wrapper around those three.

You can see the PID view change with one command each way. The outputs below come from an Ubuntu 24.04 host with Docker Engine; your numbers will differ.

```bash
docker run --rm alpine:3.20 ps
docker inspect --format '{{.State.Pid}}' orders-api
```

*Inside a new container, ps sees only itself. From the host, docker inspect shows the real PID of the orders-api process.*

```plaintext
PID   USER     TIME  COMMAND
    1 root      0:00 ps
2481
```

---

## 4. Seeing Namespaces From the Host

Every process has a folder `/proc/<pid>/ns` with one link per namespace. Two processes are in the same namespace when the numbers in brackets match.

```bash
sudo ls -l /proc/2481/ns
```

```plaintext
lrwxrwxrwx 1 root root 0 Nov 30 11:52 cgroup -> 'cgroup:[4026532367]'
lrwxrwxrwx 1 root root 0 Nov 30 11:52 ipc -> 'ipc:[4026532303]'
lrwxrwxrwx 1 root root 0 Nov 30 11:52 mnt -> 'mnt:[4026532301]'
lrwxrwxrwx 1 root root 0 Nov 30 11:52 net -> 'net:[4026532306]'
lrwxrwxrwx 1 root root 0 Nov 30 11:52 pid -> 'pid:[4026532304]'
lrwxrwxrwx 1 root root 0 Nov 30 11:52 pid_for_children -> 'pid:[4026532304]'
lrwxrwxrwx 1 root root 0 Nov 30 11:52 time -> 'time:[4026531834]'
lrwxrwxrwx 1 root root 0 Nov 30 11:52 time_for_children -> 'time:[4026531834]'
lrwxrwxrwx 1 root root 0 Nov 30 11:52 user -> 'user:[4026531837]'
lrwxrwxrwx 1 root root 0 Nov 30 11:52 uts -> 'uts:[4026532302]'
```

`lsns` gives a friendlier summary. Notice that `time` and `user` are shared with PID 1 of the host, exactly as the table in section 2 said.

```bash
sudo lsns -p 2481
```

```plaintext
        NS TYPE   NPROCS   PID USER COMMAND
4026531834 time      158     1 root /sbin/init
4026531837 user      158     1 root /sbin/init
4026532301 mnt         1  2481 root /server
4026532302 uts         1  2481 root /server
4026532303 ipc         1  2481 root /server
4026532304 pid         1  2481 root /server
4026532306 net         1  2481 root /server
4026532367 cgroup      1  2481 root /server
```

#### Make one yourself with unshare

You can build a tiny container with no Docker at all. This starts a bash shell in new PID and UTS namespaces, and `--mount-proc` remounts `/proc` so `ps` shows the new view.

```bash
sudo unshare --pid --fork --mount-proc --uts bash
hostname lab-ns
ps aux
```

*Run the first line on the host, then the next two inside the new shell. Type exit to leave.*

```plaintext
USER         PID %CPU %MEM    VSZ   RSS TTY      STAT START   TIME COMMAND
root           1  0.0  0.1   8964  5376 pts/1    S    11:58   0:00 bash
root           8  0.0  0.1  10884  4352 pts/1    R+   11:58   0:00 ps aux
```

Bash is PID 1, the host's hundreds of processes are gone, and the new hostname does not change the host's hostname. That is a container in two commands.

---

## 5. Debugging From the Host With nsenter

Here is where Advik's morning turns around. `nsenter` runs a program from the *host* inside chosen namespaces of another process. With only `--net`, the program keeps the host's file system and tools but sees the container's network.

```bash
PID=$(docker inspect --format '{{.State.Pid}}' orders-api)
sudo nsenter --target "$PID" --net ss -tnp
sudo nsenter --target "$PID" --net ip addr show eth0
```

*Join only the network namespace of orders-api and use the host's ss and ip.*

```plaintext
State    Recv-Q Send-Q  Local Address:Port   Peer Address:Port Process
SYN-SENT 0      1          172.18.0.3:48122     10.0.7.15:6379 users:(("server",pid=2481,fd=9))
SYN-SENT 0      1          172.18.0.3:48130     10.0.7.15:6379 users:(("server",pid=2481,fd=11))
ESTAB    0      0          172.18.0.3:8080     172.18.0.2:51744 users:(("server",pid=2481,fd=7))
2: eth0@if7: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue state UP group default
    link/ether 6e:3b:91:0c:4a:d2 brd ff:ff:ff:ff:ff:ff link-netnsid 0
    inet 172.18.0.3/16 brd 172.18.255.255 scope global eth0
       valid_lft forever preferred_lft forever
```

Connections stuck in `SYN-SENT` to `10.0.7.15:6379` told the whole story. That was the old Redis node, retired the week before. One of the four hosts still had a stale env file with the old `REDIS_HOST`, which explained why only about a third of requests failed.

1. **Find the PID:** `docker inspect --format '{{.State.Pid}}' orders-api`.
2. **Look at live connections:** `nsenter --net ss -tnp` showed SYN-SENT to an old IP.
3. **Compare hosts:** `docker inspect --format '{{.Config.Env}}' orders-api` on all four showed one stale `REDIS_HOST`.
4. **Fix and recreate:** corrected the env file and ran `docker compose up -d orders-api` on that host.
5. **Verify:** `ss` through `nsenter` showed `ESTAB` to the new Redis endpoint, and errors dropped to zero.

> 💡 **What changed**
> 
> The distroless image stayed distroless and secure. Advik no longer needed tools inside it, because the host's tools could join the container's network namespace in seconds. The next incident like this took under five minutes from alert to fix, instead of 75.

---

## 6. Sharing Namespaces on Purpose

Sometimes you want two processes in the same namespace. The cleanest debug pattern is a tools container that joins the app's namespaces but keeps its own file system.

```bash
docker run --rm -it --network container:orders-api --pid container:orders-api nicolaka/netshoot:v0.13
```

*netshoot shares the app's network and process namespaces, so ss, curl and tcpdump see exactly what the app sees.*

![Two containers sharing a namespace. On top, side by side: the orders-api container, which keeps its own mount namespace with only the app files, and the netshoot container, which keeps its own mount namespace with the debug tools. Both point to one shared network namespace in yellow with eth0 at 172.18.0.3; the arrow from netshoot is labelled --network container:orders-api. That leads to a black box: same interfaces and ports, so ss, curl and tcpdump see the app.](../images/docker-namespaces/1796028518515-240651162.png)

*Join only the namespaces you need. The debug tools never enter the app image.*

Kubernetes is built on the same idea. Every container in a pod shares one network namespace, which is why they reach each other on `localhost`. You can also ask a pod to share its PID namespace, so a tools container can see and signal the app's processes.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: orders-debug
spec:
  shareProcessNamespace: true
  containers:
    - name: orders-api
      image: registry.example.com/orders-api:3.2.0
      ports:
        - containerPort: 8080
    - name: tools
      image: nicolaka/netshoot:v0.13
      command: ["sleep", "infinity"]
```

*A pod where the tools container can see the app's processes. It passes kubeconform.*

On a running pod, `kubectl debug -it pod/NAME --image=nicolaka/netshoot:v0.13 --target=orders-api` adds an ephemeral container that joins the target container's process namespace, without restarting anything.

> **Note**
> 
> --pid=host, --network=host and hostPID in Kubernetes remove isolation completely. A container with host PID can see every process on the machine, including their command lines and sometimes their secrets. Use them only for trusted node level agents.

---

## 7. User Namespaces: Root That Is Not Root

A user namespace maps IDs inside the container to different IDs on the host. With remapping on, UID 0 inside becomes an unprivileged UID such as 231072 outside. If someone escapes the container, they land on the host as a nobody, not as root.

```json
{
  "userns-remap": "default"
}
```

*/etc/docker/daemon.json. With default, Docker creates a dockremap user and uses its ranges from /etc/subuid and /etc/subgid.*

```bash
sudo systemctl restart docker
grep dockremap /etc/subuid
docker run --rm alpine:3.20 cat /proc/self/uid_map
```

```plaintext
dockremap:231072:65536
         0     231072      65536
```

The map reads: container UID 0 starts at host UID 231072, for 65536 IDs. Two catches: Docker keeps remapped images and containers in a separate data directory, so existing ones seem to vanish until you turn it off, and bind mounted files need ownership that matches the mapped IDs. Rootless Docker and Podman use user namespaces by default, and recent Kubernetes versions support them per pod with `hostUsers: false`.

---

## 8. Common Myths

**✅ Pros**

- Reality: a container is a normal host process with private namespaces.
- Reality: by default, root in a container is UID 0 on the host, fenced by capabilities and seccomp.
- Reality: the host can enter any namespace with nsenter, no shell needed in the image.
- Reality: namespaces limit what a process sees; cgroups limit what it uses.

**❌ Cons**

- Myth: a container is a lightweight virtual machine with its own kernel.
- Myth: root inside a container can never be root on the host.
- Myth: you cannot debug a distroless container without rebuilding it.
- Myth: namespaces also stop a container from using all the memory.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Adding a shell and tools to production images for debugging | Bigger attack surface and larger images | Debug with nsenter or a netshoot container |
| Using --network=host to fix a port problem | Port clashes and no network isolation | Publish ports with -p or fix the app's bind address |
| Running agents with --pid=host casually | The container sees every process and command line | Grant host namespaces only to trusted node agents |
| Entering all namespaces with nsenter -a | Host tools are missing because you joined the mount namespace too | Join only --net or --pid as needed |
| Assuming container root is harmless | An escape lands as real root on the host | Run as non root and consider userns-remap or rootless |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a Linux namespace? | A private view of one kernel resource for a group of processes |
| Which namespaces does Docker use? | mnt, pid, net, uts, ipc, cgroup by default; user only when remapped; not time |
| Namespaces vs cgroups? | Namespaces limit what a process sees, cgroups limit what it uses |
| How do you debug a container with no shell? | docker inspect for the PID, nsenter --net, or a netshoot container sharing namespaces |
| Why do containers in a pod reach each other on localhost? | They share one network namespace held by the pod |

#### A weak answer and a strong one

> Namespaces are what make Docker containers isolated from each other.

> A namespace gives a process a private view of one kernel resource. Docker's runc creates pid, net, mnt, uts, ipc and cgroup namespaces with clone flags, while the user namespace is shared unless you enable userns-remap. Since the container is just a host process, I once debugged a distroless API by running ss through nsenter --net from the host and found it connecting to a retired Redis IP.

The strong answer names the types, explains who creates them, flags the user namespace gap and proves real use with a short story.

---

## 11. Try This Today

You need a Linux VM or a free tier Ubuntu instance with Docker installed. Docker Desktop hides the Linux host inside a VM, so use a real Linux machine for this. It takes about 20 minutes.

- **Make a namespace:** run the `unshare` example from section 4, change the hostname and confirm the host's hostname did not change.
- **Compare views:** start `docker run -d --name web nginx:1.27`, then compare `docker top web` with `docker exec web cat /proc/1/status | head -1`.
- **Read the links:** find the PID with `docker inspect` and run `sudo ls -l /proc/PID/ns` and `sudo lsns -p PID`.
- **Debug from outside:** run `sudo nsenter --target PID --net ss -tlnp` and spot nginx listening on port 80.
- **Clean up:** run `docker rm -f web`.

---

## 12. Key Takeaways

- A namespace gives processes a private view of one kernel resource; there is still one shared kernel.
- Docker creates mnt, pid, net, uts, ipc and cgroup namespaces through runc; user namespaces only with remapping or rootless mode.
- /proc/PID/ns and lsns show which namespaces a process is in.
- nsenter and namespace sharing let you debug a distroless container with tools that never enter the image.
- Host namespace flags remove isolation, so keep them for trusted agents only.
- Next up is **cgroups**, which covers the other half of a container: how the kernel limits and accounts for the CPU, memory and processes it uses.
