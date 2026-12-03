# Virtual Machine vs Container

*Docker › Docker Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-virtual-machine-vs-container

Sara was a platform engineer at a logistics startup in Hyderabad that handled last mile deliveries for about 40 online sellers. The company ran 38 small microservices, and each one lived on its own EC2 virtual machine with 2 vCPUs and 4 GB of RAM. That was the rule from the early days: one service, one VM, so a crash in one could never hurt another.

The rule was expensive. The monthly report showed average CPU across those 38 VMs at 7%, while the bill for them was about ₹1.1 lakh a month. Then came the Diwali rush. Order volume tripled in ten minutes, autoscaling kicked in, and each new VM took close to three minutes to launch, boot, install its agent and pass health checks. For those three minutes, delivery partners in Secunderabad saw spinning loaders. Sara's manager asked a simple question: why do we boot a whole operating system just to start one small Go service?

![Map of this topic. At the top is the header Virtual Machine vs Container, pointing to six parts. How a VM works, with a hypervisor and guest OS. How a container works, with namespaces and cgroups. Side by side, comparing speed, size and density. Isolation and security, where VMs still win. Using both together, containers inside VMs. And interview questions, what they really ask.](../images/docker-virtual-machine-vs-container/1796022632614-127328670.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Two Ways to Share One Machine

> 💡 **In one line**
> 
> A virtual machine virtualises hardware and boots its own complete operating system with its own kernel, while a container is an isolated group of ordinary processes that shares the host's kernel, which is why containers start in about a second and VMs take tens of seconds or more.

Both ideas answer the same question: how do we run many isolated workloads on one physical server without them stepping on each other? They differ in *where* the isolation happens. A VM draws the line at the hardware. A container draws the line inside the operating system.

Every other difference you will read about, from boot time to memory use to security, follows from that one design choice. Keep it in mind and the rest of this topic becomes easy to remember.

---

## 2. How a Virtual Machine Works

A **hypervisor** is software that slices one physical machine into several virtual ones. Each VM gets virtual CPUs, virtual RAM, a virtual disk and a virtual network card, and it boots a full guest operating system on them, kernel and all.

- **Type 1 hypervisor:** runs directly on the hardware. Examples are VMware ESXi, Microsoft Hyper-V, Xen and KVM, which is built into the Linux kernel. AWS EC2 instances on the Nitro system run on a KVM based hypervisor.
- **Type 2 hypervisor:** runs as an app on top of a normal operating system, like VirtualBox or VMware Workstation on a laptop.
- **Guest OS:** each VM has its own kernel, init system, libraries and package manager, exactly like a physical server.

Because a VM boots a whole operating system, it pays the full startup cost. On an Ubuntu 24.04 EC2 instance these commands show it; your numbers will differ.

```bash
systemd-detect-virt
systemd-analyze
```

*`systemd-detect-virt` names the virtualisation in use. `systemd-analyze` shows how long the guest OS took to boot.*

```plaintext
amazon
Startup finished in 2.412s (kernel) + 6.873s (userspace) = 9.285s
multi-user.target reached after 6.501s in userspace
```

*This is only the guest OS boot. EC2 also needs time to place and start the instance before this clock begins.*

Nine seconds of booting plus instance provisioning, then the app starts, then the load balancer health checks pass. That is where Sara's three minutes went.

---

## 3. How a Container Works

A container has no hypervisor and no guest kernel. It is a normal Linux process, started with two kernel features that change what it can see and what it can use.

- **Namespaces:** limit what a process can *see*. The pid namespace gives it its own process list, net gives it its own network interfaces and ports, mnt gives it its own filesystem view, and uts, ipc, user and cgroup namespaces isolate the rest.
- **cgroups:** control groups limit what a process can *use*: CPU, memory, number of processes and disk I/O.
- **Image filesystem:** the container's files come from its image, layered with a thin writable layer on top, usually through the overlay2 storage driver.

You can prove the kernel is shared in two commands. On an Ubuntu 24.04 host with Docker installed the output looks like this.

```bash
uname -r
docker run --rm alpine uname -r
```

```plaintext
6.8.0-1021-aws
6.8.0-1021-aws
```

*Alpine is a different distribution, but it reports the host's kernel, because there is only one.*

#### One process, two points of view

```bash
docker run --rm alpine ps
```

*Inside its pid namespace, the container sees only itself.*

```plaintext
PID   USER     TIME  COMMAND
    1 root      0:00 ps
```

```bash
docker run -d --name web nginx:1.27
ps -eo pid,uid,cmd | grep '[n]ginx'
```

*From the host, the same nginx is just another process with a normal PID.*

```plaintext
  24518     0 nginx: master process nginx -g daemon off;
  24571   101 nginx: worker process
  24572   101 nginx: worker process
```

*On a 2 vCPU host nginx starts one worker per CPU. UID 101 is the nginx user from the image.*

```bash
sudo ls -l /proc/24518/ns
```

*The namespaces this process lives in. Each number is a namespace ID.*

```plaintext
lrwxrwxrwx 1 root root 0 Nov 30 10:43 cgroup -> 'cgroup:[4026532368]'
lrwxrwxrwx 1 root root 0 Nov 30 10:43 ipc -> 'ipc:[4026532304]'
lrwxrwxrwx 1 root root 0 Nov 30 10:43 mnt -> 'mnt:[4026532302]'
lrwxrwxrwx 1 root root 0 Nov 30 10:43 net -> 'net:[4026532306]'
lrwxrwxrwx 1 root root 0 Nov 30 10:43 pid -> 'pid:[4026532305]'
lrwxrwxrwx 1 root root 0 Nov 30 10:43 uts -> 'uts:[4026532303]'
```

*Trimmed to the main entries. A process outside the container would show different IDs.*

Here is the path a `docker run` takes until the process exists.

![How a container starts, in two rows. Top row: docker run, where the CLI sends the request, then dockerd, which handles the image and network, then containerd, which hands off via a shim. Bottom row: runc, highlighted in yellow, asks for isolation. The kernel, also yellow, creates namespaces and cgroups. Finally nginx, in black, runs as PID 1 inside the container.](../images/docker-virtual-machine-vs-container/1796022634207-65676040.png)

*No operating system boots. The kernel that is already running simply starts one more isolated process.*

---

## 4. Side by Side

![Two stacks side by side, each under a grey header. Left, Containers: App A and App B, one per container, sit on a container runtime such as Docker or containerd. Below is the host OS kernel, one kernel shared by all, highlighted in yellow, and at the bottom the physical server or VM with CPU, RAM and disk, in black. Right, Virtual machines: App A and App B, one per VM, sit on a guest OS per VM with its own kernel and libraries, highlighted in yellow. Below is the hypervisor such as KVM, ESXi or Hyper-V, and at the bottom the physical server with CPU, RAM and disk, in black.](../images/docker-virtual-machine-vs-container/1796022633469-747414496.png)

*The container stack has one kernel. The VM stack repeats a whole operating system for every app.*

|  | Virtual machine | Container |
|---|---|---|
| What is virtualised | Hardware | The operating system view |
| Kernel | Its own guest kernel | Shares the host kernel |
| Start time | Tens of seconds to minutes | Usually under a second to a few seconds |
| Typical size | Several GB disk image | Tens to hundreds of MB image |
| Memory overhead | Hundreds of MB for each guest OS | A few MB beyond the app itself |
| Isolation | Strong, hardware level boundary | Process level, shared kernel |
| Different OS | Yes, for example Windows on a Linux host | No, Linux containers need a Linux kernel |
| Common tools | KVM, ESXi, Hyper-V, VirtualBox, EC2 | Docker, containerd, Podman, CRI-O |

```bash
time docker run --rm alpine true
docker run -d --name capped --memory 256m --cpus 0.5 nginx:1.27
docker stats --no-stream capped
```

*Measure a container start, then run nginx with cgroup limits of 256 MB RAM and half a CPU.*

```plaintext
real	0m0.412s
user	0m0.021s
sys	0m0.017s
CONTAINER ID   NAME     CPU %     MEM USAGE / LIMIT   MEM %     NET I/O       BLOCK I/O     PIDS
8d2f1c7a9b3e   capped   0.00%     3.1MiB / 256MiB     1.21%     1.02kB / 0B   0B / 8.19kB   3
```

*From an Ubuntu 24.04 host with the alpine image already pulled. An idle nginx uses about 3 MB.*

---

## 5. Isolation and Security: Where VMs Still Win

Sharing a kernel is what makes containers light, and it is also their weak spot. If an attacker escapes a container through a kernel bug or a badly configured container, they land on the host, next to every other container. A VM escape is far harder because the attacker must break through the hypervisor.

- **Risky settings:** `--privileged`, mounting `/var/run/docker.sock` into a container, or running as root without need all weaken the boundary.
- **Hardening:** run as a non root user, drop Linux capabilities with `--cap-drop`, keep the host kernel patched, and use seccomp and AppArmor or SELinux profiles.
- **Stronger sandboxes:** gVisor puts a user space kernel between the container and the host, and Kata Containers runs each container inside a lightweight VM. AWS built Firecracker microVMs to run Lambda functions with VM level isolation and near container speed.

> **Note**
> 
> For untrusted code from strangers, such as an online code runner or a multi tenant SaaS, plain containers alone are not enough. Add a VM boundary or a sandbox like gVisor.

---

## 6. Using Both Together

In real companies this is rarely VM *or* container. It is usually containers *inside* VMs.

- **Kubernetes in the cloud:** Amazon EKS, Azure Kubernetes Service and Google Kubernetes Engine run your pods on worker nodes that are VMs.
- **Docker Desktop:** on a Mac or Windows laptop it starts a small Linux VM, because Linux containers need a Linux kernel. On Windows it typically uses WSL 2.
- **CI runners:** GitHub hosted runners are fresh VMs, and your jobs often start containers inside them.

| Situation | Better fit | Why |
|---|---|---|
| Many small stateless services | Containers | Fast start, high density, easy scaling |
| Need Windows and Linux on one host | VMs | Each VM can run a different OS and kernel |
| Running untrusted customer code | VMs or microVMs | Hardware level isolation |
| Legacy app tied to a specific kernel | VM | It needs its own kernel version |
| Fast autoscaling for traffic spikes | Containers on a few VMs | New copies start in seconds |

---

## 7. Sara's Migration, Done Properly

Sara did not throw away VMs. The team changed what each VM was for.

1. **Measure first:** CloudWatch showed 34 of the 38 services were stateless and used under 300 MB of RAM each.
2. **Containerise:** each stateless service got a Dockerfile and an image in Amazon ECR.
3. **Set limits:** every container ran with memory and CPU limits, so one leak could not starve its neighbours.
4. **Pack onto fewer VMs:** the 34 services moved onto a small pool of larger EC2 nodes running containers.
5. **Keep VMs where they matter:** the payments integration and two stateful services stayed on their own VMs for stronger isolation.
6. **Scale containers, not VMs:** on a traffic spike, new copies of a service start on existing nodes in about two seconds.

> 💡 **What changed**
> 
> The isolation did not disappear. Sara moved the boundary to where it was needed. Strong VM walls stayed around payments, and lightweight container walls replaced them for small stateless services that were paying for 38 operating systems they did not need.

At the next sale, order volume tripled again. New service copies were ready in seconds, delivery partners never saw the loaders, and the monthly bill for that workload dropped from about ₹1.1 lakh to under ₹50,000.

---

## 8. Common Myths

**✅ Pros**

- Reality: a container is a process with namespaces and cgroups, not a small VM.
- Reality: VMs still win for strong isolation, different kernels and untrusted code.
- Reality: on Mac and Windows, Docker Desktop runs your Linux containers inside a Linux VM.
- Reality: in the cloud, containers almost always run inside VMs.

**❌ Cons**

- Myth: a container is just a lightweight virtual machine with its own kernel.
- Myth: containers have made virtual machines obsolete.
- Myth: Docker on a Mac runs Linux containers directly on the macOS kernel.
- Myth: you have to choose either VMs or containers for the whole company.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running containers with --privileged by default | The container gets almost full access to the host | Grant only the specific capabilities needed |
| Treating a container like a VM with SSH and cron inside | Images grow huge and hard to update | Run one main process per container and rebuild to change it |
| No memory limits on containers | One leaking app eats the whole host | Set --memory and --cpus, or Kubernetes resource limits |
| Running untrusted code in plain containers | A kernel bug can expose the host | Use VMs, microVMs or gVisor for that code |
| Expecting a Windows app in a Linux container | It cannot run on the Linux kernel | Use a Windows host with Windows containers or a VM |

---

## 10. Interview Questions on This Topic

This is one of the most asked Docker questions, often followed by a security follow up.

| Question | What a strong answer includes |
|---|---|
| VM vs container, what is the difference? | Hardware virtualisation with guest kernel versus shared host kernel with namespaces and cgroups |
| Why does a container start faster? | No OS boot; the kernel just starts an isolated process |
| Which is more secure? | VMs have a stronger boundary; containers share the kernel; hardening and sandboxes help |
| Can you run a Windows container on Linux? | No, containers use the host kernel; Linux containers need Linux |
| Do containers replace VMs? | No, in the cloud they usually run inside VMs |

#### A weak answer and a strong one

> Containers are lightweight VMs. They are faster and smaller than virtual machines.

> A VM virtualises hardware, so each one boots its own guest kernel on a hypervisor like KVM. A container is a Linux process isolated with namespaces and limited with cgroups, sharing the host kernel, so it starts in about a second and uses only a few MB of overhead. The trade off is isolation: a kernel bug can affect every container on the host, so for untrusted code I would use VMs or something like gVisor. In practice we run containers on EKS nodes, which are VMs.

---

## 11. Try This Today

See the difference with your own eyes in about 20 minutes, for free.

- **Start a VM:** on a Mac run `multipass launch --name vmlab`, or on Windows use WSL, or launch a free tier Ubuntu instance on AWS. Note how long it takes to be ready.
- **Compare kernels:** run `uname -r` on your laptop and inside the VM. They differ, because the VM booted its own kernel.
- **Install Docker in the VM:** follow the official Docker Engine install steps for Ubuntu, then run `docker run --rm alpine uname -r`. It matches the VM's kernel.
- **Time it:** run `time docker run --rm alpine true` and compare it with the VM launch time.
- **Peek inside:** start `nginx:1.27`, find its PID with `docker inspect --format '{{.State.Pid}}' web`, and list `/proc/PID/ns`.

---

## 12. Key Takeaways

- A VM virtualises hardware and boots its own guest kernel; a container shares the host kernel.
- Containers are processes isolated by namespaces and limited by cgroups.
- That design makes containers start in about a second with a few MB of overhead.
- VMs give a stronger security boundary and can run a different OS or kernel.
- In real systems, containers usually run inside VMs, so the two work together.
- Next up is **Benefits of Containers**, which turns this mechanism into the day to day wins teams actually feel.
