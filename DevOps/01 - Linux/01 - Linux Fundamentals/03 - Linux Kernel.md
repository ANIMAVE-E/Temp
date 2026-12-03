# Linux Kernel

*Linux › Linux Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-linux-kernel

Diya was the only SRE on call at a fashion e-commerce company in Hyderabad on the first night of the end of season sale. At 8:30 PM traffic jumped to four times normal, and the checkout service started restarting. Six pods, 41 restarts in two hours, and roughly 1,800 shoppers who saw a spinner and then an error page with items still in their carts.

The developers kept asking for the application logs, and the logs showed nothing. The last line before every restart was a normal "order validated" message. No stack trace, no exception, no shutdown message. It was as if something outside the app was switching it off mid sentence. Something was: the Linux kernel. Diya found it only after running one command on the node, and the fix took ten minutes once the real cause was clear.

To understand what happened, you need to know what the kernel is, what it controls and how to read what it tells you.

![Map of this topic. At the top is Linux Kernel. Below it are six parts: kernel vs user space, who can touch hardware. System calls, how apps ask, with strace. What it manages, processes, memory and files. Kernel logs and OOM, Diya's sale night. Modules and sysctl, with lsmod, /proc and /sys. And interview questions, what they really ask.](../images/linux-linux-kernel/1796020907767-505075358.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Kernel Actually Is

> 💡 **In one line**
> 
> The Linux kernel is the core program that loads first at boot, runs with full control of the hardware, and decides which process runs, how much memory each gets, how files are stored and how packets move, while every other program has to ask it for these things.

The CPU runs code in two modes. **Kernel space** has full access to memory and devices. **User space** is where everything else runs: bash, nginx, your Java service, even the root user's programs. A user space program cannot touch the disk or the network card directly. It must ask the kernel.

Linux is a **monolithic kernel with loadable modules**. The scheduler, memory manager, file systems and network stack all run inside one big program in kernel space, which makes it fast. Drivers and optional features can be loaded and unloaded as modules while the system runs. The code is mostly C, with Rust support added from kernel 6.1 onwards.

> Root is powerful in user space. The kernel is more powerful than root.

---

## 2. What the Kernel Manages

| Area | What the kernel does | Where you see it as a DevOps engineer |
|---|---|---|
| Processes | Creates processes and shares CPU time between them (the EEVDF scheduler since kernel 6.6) | ps, top, load average, CPU throttling in containers |
| Memory | Virtual memory, page cache, swap, and the OOM killer when memory runs out | free -h, OOMKilled pods, exit code 137 |
| File systems | One common layer (VFS) over ext4, XFS, overlayfs and others | df, mount, Docker image layers |
| Devices | Drivers for disks, network cards and GPUs | lsblk, ip link, NVMe volumes on EC2 |
| Networking | TCP/IP stack, routing, netfilter for firewalls | ss, iptables or nftables, kube-proxy rules |
| Isolation and security | Namespaces, cgroups, capabilities, SELinux and AppArmor | Every container and every Kubernetes pod |

That last row is why the kernel matters so much in DevOps. A container is not a small VM. It is a normal process that the kernel isolates with **namespaces** (what it can see) and limits with **cgroups** (what it can use). All containers on a node share one kernel.

---

## 3. System Calls: How Programs Ask the Kernel

A **system call** is a request from user space to the kernel: open this file, read these bytes, create this process, open this socket. Linux has a few hundred of them, such as `openat`, `read`, `write`, `clone` and `execve`.

![Path of one write from top to bottom. First row: in user space a Java app calls write(), glibc wraps it as a syscall, and the system call, in yellow, makes the CPU enter kernel mode. Second row: the kernel, in yellow, checks the file and permissions, VFS and ext4 handle the page cache and block layer, and the data reaches the disk, an NVMe volume, shown in black.](../images/linux-linux-kernel/1796020908666-540869203.png)

*Every disk write, network packet and new process crosses this line between user space and the kernel.*

You can watch system calls with `strace`. Install it with `sudo apt install strace` or `sudo dnf install strace`.

```bash
strace -e trace=openat,read,write cat /etc/hostname
```

*`-e trace=` limits the output to the calls you care about.*

On an Ubuntu 24.04 EC2 instance the important lines look like this (library loading trimmed); your hostname will differ:

```plaintext
openat(AT_FDCWD, "/etc/hostname", O_RDONLY) = 3
read(3, "ip-10-0-3-21\n", 131072)        = 13
write(1, "ip-10-0-3-21\n", 13ip-10-0-3-21
)            = 13
read(3, "", 131072)                     = 0
+++ exited with 0 +++
```

Read it line by line. The kernel opened the file and returned file descriptor 3, `cat` read 13 bytes from it, wrote them to file descriptor 1 (your terminal, which is why the hostname appears mid line), then got 0 bytes back, which means end of file. When an app hangs or fails with a vague error, `strace -p PID` on the running process often shows exactly which call is stuck or failing.

---

## 4. Kernel Versions and Modules

#### Reading a kernel version

```bash
uname -r
```

```plaintext
6.8.0-1021-aws
```

Here `6.8.0` is the upstream version, `1021` is Ubuntu's build number and `aws` is a flavour tuned for EC2. A new mainline kernel comes out roughly every nine to ten weeks, and kernel.org marks some versions as **longterm**, maintained for years. Distros pick one version and backport security fixes into it, so an old looking number on RHEL can still be fully patched.

#### Kernel modules

```bash
lsmod | grep -E '^(overlay|br_netfilter)'
modinfo -F description overlay
```

*`lsmod` lists loaded modules. `modinfo` describes one.*

```plaintext
br_netfilter           32768  0
overlay               212992  6
Overlay filesystem
```

Both modules matter for Kubernetes. `overlay` provides the layered file system that container images use, and `br_netfilter` lets firewall rules see bridged pod traffic. The Kubernetes install guide loads them like this:

```bash
printf 'overlay\nbr_netfilter\n' | sudo tee /etc/modules-load.d/k8s.conf
sudo modprobe overlay
sudo modprobe br_netfilter
```

*`modprobe` loads a module now, and the file under `/etc/modules-load.d/` loads it again at every boot.*

---

## 5. Talking to the Kernel Through /proc, /sys and sysctl

The kernel shows its live state as files. `/proc` holds process and system information, `/sys` holds devices and cgroups. Nothing in them is stored on disk; the kernel generates the content when you read it.

```bash
cat /proc/loadavg
sysctl net.core.somaxconn net.ipv4.ip_local_port_range
```

```plaintext
0.42 0.37 0.31 2/287 48211
net.core.somaxconn = 4096
net.ipv4.ip_local_port_range = 32768	60999
```

The first three numbers are the load average over 1, 5 and 15 minutes. `sysctl` reads and changes kernel settings at runtime. To make a change survive a reboot, put it in a file under `/etc/sysctl.d/` and reload:

```bash
printf 'net.core.somaxconn = 8192\nnet.ipv4.ip_local_port_range = 10240 65000\n' | sudo tee /etc/sysctl.d/99-tuning.conf
sudo sysctl --system
```

*Raises the connection backlog limit and widens the range of local ports a busy proxy can use for outgoing connections, then applies every file in the sysctl folders.*

> **Note**
> 
> Change kernel settings one at a time, with a reason and a ticket. A copied list of twenty sysctl tweaks from a blog is how servers end up slower and nobody knows why.

---

## 6. Kernel Logs and the OOM Killer

The kernel keeps its own log, separate from application logs. Read it with `dmesg` or `journalctl -k`. This is where Diya finally found the answer, on the node running the checkout pods:

```bash
sudo dmesg -T | grep -iE 'oom|killed process' | tail -3
```

*`-T` prints readable timestamps instead of seconds since boot.*

On that EKS node the output looked like this (the node clock is in UTC):

```plaintext
[Sat Nov 14 15:12:17 2026] java invoked oom-killer: gfp_mask=0xcc0(GFP_KERNEL), order=0, oom_score_adj=936
[Sat Nov 14 15:12:17 2026] memory: usage 1572864kB, limit 1572864kB, failcnt 2241
[Sat Nov 14 15:12:17 2026] Memory cgroup out of memory: Killed process 48211 (java) total-vm:4123904kB, anon-rss:1561344kB, file-rss:20480kB, shmem-rss:0kB, UID:1000 pgtables:3312kB oom_score_adj:936
```

![OOM kill flow in two rows. First row: the Java heap grows inside the pod, the cgroup limit is hit when memory.max is reached, shown in yellow, and the kernel tries to reclaim memory by dropping page cache first. Second row: the OOM killer, in yellow, picks the process, sends SIGKILL so the exit code is 137, and the kubelet restarts the pod with reason OOMKilled, shown in black.](../images/linux-linux-kernel/1796020909323-276942647.png)

*The app never gets a chance to log anything. SIGKILL cannot be caught.*

The memory line explains everything: usage 1,572,864 kB equals the limit of 1.5 GiB. The pod had `limits.memory: 1536Mi`, and the JVM was started with `-Xmx1536m`. The heap alone could fill the whole limit, and Java also needs memory outside the heap for threads, class metadata and network buffers. Under sale traffic it crossed the line, and the kernel did its job.

```bash
kubectl describe pod checkout-7d9f8c6b5-x2lqp | grep -A5 'Last State'
```

```plaintext
    Last State:     Terminated
      Reason:       OOMKilled
      Exit Code:    137
      Started:      Sat, 14 Nov 2026 15:01:05 +0000
      Finished:     Sat, 14 Nov 2026 15:12:17 +0000
    Restart Count:  41
```

> 💡 **Why exit code 137**
> 
> When a process dies from a signal, the shell reports 128 plus the signal number. SIGKILL is signal 9, so 128 + 9 = 137. Whenever you see 137 next to a container, think memory limit first.

---

## 7. Diya's Sale Night, Fixed Properly

1. **Confirm the cause:** `kubectl describe pod` showed OOMKilled and exit code 137, and `dmesg` on the node showed the cgroup hitting its 1.5 GiB limit.
2. **Raise the limit with room:** the memory limit went to 2 GiB, with the request set to the same value so the scheduler reserves it.
3. **Let the JVM size itself:** `-Xmx1536m` was replaced with `-XX:MaxRAMPercentage=75.0`, so the heap is 1.5 GiB and 512 MiB stays free for everything outside the heap.
4. **Roll out:** `kubectl apply -f checkout.yaml`, then watch the restart count stay at zero.
5. **Alert next time:** an alert on container memory above 85% of the limit and on any OOMKilled event.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout
spec:
  replicas: 6
  selector:
    matchLabels:
      app: checkout
  template:
    metadata:
      labels:
        app: checkout
    spec:
      containers:
        - name: checkout
          image: registry.example.com/checkout:4.12.0
          env:
            - name: JAVA_TOOL_OPTIONS
              value: "-XX:MaxRAMPercentage=75.0"
          resources:
            requests:
              cpu: "500m"
              memory: "2Gi"
            limits:
              memory: "2Gi"
```

*checkout.yaml: the cgroup limit the kernel enforces comes from `limits.memory`.*

The rest of the sale ran with zero restarts. The real lesson for the team was simple: when an app dies without a word in its own logs, ask the kernel.

---

## 8. Common Myths

**✅ Pros**

- Reality: containers share the host kernel, so a kernel bug or limit affects every container on the node.
- Reality: root runs in user space too and still makes system calls; the kernel enforces limits even on root.
- Reality: distros backport security fixes, so the version number alone does not tell you if a kernel is patched.
- Reality: most DevOps kernel work is reading logs, limits and settings, not writing kernel code.

**❌ Cons**

- Myth: each container has its own small kernel inside it.
- Myth: the root user is the same thing as the kernel.
- Myth: an older looking kernel version is always insecure.
- Myth: you must be a C programmer to work with the kernel.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Looking only at app logs when a process vanishes | The OOM kill is invisible there | Check dmesg, journalctl -k and the pod's last state |
| Setting Java heap equal to the container limit | Non heap memory pushes it over and it gets killed | Use MaxRAMPercentage around 75 and leave headroom |
| Copying sysctl tweaks from blogs | Unclear side effects, slower servers | Change one setting at a time, with a reason |
| Using sysctl -w and calling it done | The change disappears on reboot | Put it in /etc/sysctl.d/ and run sysctl --system |
| Upgrading the kernel package without a reboot | The old kernel keeps running unpatched | Plan the reboot, then confirm with uname -r |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does the kernel do? | Processes, memory, file systems, drivers, networking, security, through system calls |
| Kernel space vs user space? | Privileged mode with hardware access versus normal programs that must ask |
| What is a system call? Give examples. | Request to the kernel; openat, read, write, clone, execve; strace to watch them |
| A pod restarts with exit code 137. Why? | SIGKILL, usually the OOM killer at the cgroup memory limit; check describe and dmesg |
| How do you change a kernel parameter permanently? | sysctl for runtime, a file in /etc/sysctl.d/ for persistence |

#### A weak answer and a strong one

> The kernel is the main part of Linux. It controls the hardware and everything runs on top of it.

> The kernel runs in privileged mode and manages processes, memory, files, devices and networking. Apps in user space reach it only through system calls, which I can watch with strace. It also provides namespaces and cgroups, which is all a container really is. Last year our pods kept restarting with exit code 137, and dmesg showed the OOM killer at the cgroup limit because the heap equalled the limit. We moved to MaxRAMPercentage and the restarts stopped.

The strong answer covers the job, the boundary, the link to containers and a real debugging story. That story usually becomes the next ten minutes of the interview.

---

## 11. Try This Today

On any free Linux machine, such as WSL, a Multipass VM or a free tier EC2 instance, spend 20 minutes with the kernel.

- **Version:** run `uname -r` and explain each part of the number.
- **System calls:** install strace and run `strace -c ls /`. The `-c` flag prints a table counting each call.
- **Modules:** run `lsmod | head` and look up two modules with `modinfo`.
- **Trigger an OOM safely:** on a Linux machine with Docker, run `docker run --rm -m 64m python:3.12-slim python -c "x = bytearray(200 * 1024 * 1024)"`, then `echo $?` to see 137 and `sudo dmesg -T | tail` to see the kill.

---

## 12. Key Takeaways

- The kernel runs in privileged mode and manages processes, memory, files, devices and networking.
- Programs in user space, even as root, reach hardware only through system calls; strace shows them.
- Containers are processes isolated by namespaces and limited by cgroups, all sharing one kernel.
- Exit code 137 means SIGKILL; check dmesg and the pod's last state for an OOM kill.
- Use sysctl and files in /etc/sysctl.d/ to tune the kernel, one change at a time.
- Next up is **Linux vs Unix**, which explains where Linux came from and how it differs from the Unix systems that came before it.
