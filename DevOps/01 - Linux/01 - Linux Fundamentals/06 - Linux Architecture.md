# Linux Architecture

*Linux › Linux Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-linux-architecture

Reyansh was an SRE at a logistics startup in Hyderabad. The order API ran as a Java service on six EC2 t3.medium instances with 4 GiB of RAM each. Every evening between 7 and 10 PM, when restaurants and stores pushed the most orders, the service on two or three instances quietly vanished and came back about every 40 minutes. Around 1,800 of 78,000 evening orders failed with a 502, and support tickets piled up.

The application logs showed nothing useful. The last line was a normal request, then a fresh startup banner. The Java team said the code was fine. Reyansh opened the app log again and again, but the answer was not in the app at all. It was one layer down, in the kernel, and Reyansh did not yet know how the layers of a Linux system fit together.

![Map of this topic. At the top is the black header node Linux Architecture, pointing to six parts. Two spaces, kernel and user. Kernel subsystems for CPU, memory and files. Modules, drivers loaded live. System calls, the only door in. Reyansh's crash, traced layer by layer. And interview questions, what they really ask.](../images/linux-linux-architecture/1796020883635-449887415.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Linux Architecture Means

> 💡 **In one line**
> 
> Linux architecture is the way a Linux system is split into a privileged kernel that owns the hardware and an unprivileged user space where every program runs, with system calls as the only official way to cross between them.

You met the basic stack in What is Linux: hardware, kernel, libraries, shell and applications. This lesson opens up each layer and shows how to see it on a real server. That matters because when something breaks in production, your first job is to work out which layer it broke in.

Here is the full stack from the bottom up:

- **Hardware:** CPU, RAM, disks and network cards, physical or virtual.
- **Kernel:** one large program loaded at boot that manages all hardware and shares it between processes.
- **System call interface:** the fixed set of entry points programs use to ask the kernel for work.
- **System libraries:** mainly glibc, which wraps system calls in friendly C functions.
- **Init system:** systemd on almost every modern distribution, the first user space process, PID 1.
- **Shell and utilities:** bash, coreutils and tools like ps and ip.
- **Applications:** your services, databases, web servers and containers.

---

## 2. Kernel Space and User Space

The CPU itself enforces the split. On x86 processors the kernel runs in ring 0, where it can touch any memory and any device. Normal programs run in ring 3, where they cannot. ARM processors, like AWS Graviton, use exception levels for the same idea.

|  | Kernel space | User space |
|---|---|---|
| Who runs here | The kernel and its modules | systemd, bash, nginx, your app |
| Access to hardware | Direct | Only through system calls |
| Memory view | Can see all physical memory | Each process sees only its own virtual memory |
| If code crashes | Kernel panic, the whole machine stops | Only that process dies |
| How you see it | dmesg, journalctl -k, /proc, /sys | ps, top, app logs |

This is why a bug in your app cannot take down the server on its own, and why a bad driver can. It also explains Reyansh's problem: the app log only knows what happens in user space. Decisions the kernel makes about your process are written to the kernel log.

---

## 3. Inside the Kernel: The Subsystems

The kernel is not one blob. It is made of subsystems that each own a resource.

![Kernel architecture from top to bottom. User space, with apps, shell, systemd and glibc, talks to the system call interface, highlighted in yellow, with calls like read, write, clone and mmap. That leads into a dashed box for the kernel containing six subsystems in two rows. Top row: the process scheduler, which decides who gets the CPU. The memory manager for pages, cache and the OOM killer, highlighted in yellow. The virtual file system for ext4, xfs and /proc. Bottom row: the network stack for TCP/IP and sockets. Device drivers for disk, NIC and modules. And IPC for pipes and signals. At the bottom is the hardware: CPU, RAM, disk and NIC.](../images/linux-linux-architecture/1796020884429-149019298.png)

*Every request from user space enters through system calls and is handled by one or more subsystems.*

- **Process scheduler:** decides which process runs on which CPU core and for how long. Since kernel 6.6 the default scheduler is EEVDF.
- **Memory manager:** gives each process virtual memory, maps it to real RAM pages, uses spare RAM as cache, and runs the OOM killer when memory runs out.
- **Virtual file system (VFS):** one common interface over ext4, xfs, NFS and special file systems like /proc and /sys.
- **Network stack:** TCP/IP, sockets, routing and the netfilter hooks behind iptables and nftables.
- **Device drivers:** code that talks to specific hardware, such as the ENA network driver on AWS.
- **IPC:** pipes, signals and shared memory so processes can talk to each other.

The kernel exposes much of its state as files. On an Ubuntu 24.04 server on AWS you can read it directly; your numbers will differ.

```bash
uname -srm
cat /proc/loadavg
grep -E 'MemTotal|MemAvailable' /proc/meminfo
```

*`uname` names the kernel, `/proc/loadavg` comes from the scheduler and `/proc/meminfo` from the memory manager.*

```plaintext
Linux 6.8.0-1021-aws x86_64
0.42 0.37 0.31 2/187 45120
MemTotal:        3964624 kB
MemAvailable:    2711408 kB
```

---

## 4. A Monolithic Kernel With Loadable Modules

Linux is a **monolithic** kernel: the scheduler, memory manager, file systems, network stack and drivers all run together in kernel space. To stay flexible, drivers and features can be built as **loadable modules** and added or removed while the system runs.

|  | Monolithic (Linux) | Microkernel (QNX, seL4) |
|---|---|---|
| What runs in kernel space | Almost all OS services and drivers | Only the minimum: scheduling, memory, IPC |
| Speed | Fast, subsystems call each other directly | More messages between components |
| Fault isolation | A buggy driver can crash the system | A buggy driver crashes only its own service |
| Flexibility | Loadable modules added at runtime | Services started and stopped like programs |

```bash
lsmod | head -5
modinfo -F description ena
```

*`lsmod` lists loaded modules. `modinfo` describes one module, here the AWS network driver.*

```plaintext
Module                  Size  Used by
tls                   155648  0
binfmt_misc            28672  1
nls_iso8859_1          12288  1
ena                   167936  0
Elastic Network Adapter (ENA)
```

*Output from an Ubuntu 24.04 EC2 instance. Your list of modules will differ.*

> **Note**
> 
> Modules run with full kernel privilege. Load only modules from your distribution or a trusted vendor, because a bad module can crash or compromise the whole machine.

---

## 5. System Calls: The Only Door Into the Kernel

A program in user space cannot read a disk, open a socket or create a process by itself. It asks the kernel through a **system call**. Linux on x86_64 has around 450 of them, with names like `openat`, `read`, `write`, `clone` and `mmap`.

`strace` shows every system call a program makes. Install it with `sudo apt install strace` if it is missing.

```bash
strace -e trace=openat,read,write cat /etc/hostname > /dev/null
```

*Trace only the open, read and write calls while cat prints the hostname. The program output goes to /dev/null so only the trace shows.*

```plaintext
openat(AT_FDCWD, "/etc/ld.so.cache", O_RDONLY|O_CLOEXEC) = 3
openat(AT_FDCWD, "/lib/x86_64-linux-gnu/libc.so.6", O_RDONLY|O_CLOEXEC) = 3
read(3, "\177ELF\2\1\1\3\0\0\0\0\0\0\0\0\3\0>\0\1\0\0\0"..., 832) = 832
openat(AT_FDCWD, "/etc/hostname", O_RDONLY) = 3
read(3, "ip-10-0-2-14\n", 131072)       = 13
write(1, "ip-10-0-2-14\n", 13)          = 13
read(3, "", 131072)                     = 0
+++ exited with 0 +++
```

*Output on Ubuntu 24.04, trimmed slightly. Note how cat first loads glibc before doing its real work.*

Read it top to bottom. The dynamic loader opens the library cache and `libc.so.6`. Then cat opens the file, reads 13 bytes, writes them to file descriptor 1 (standard output) and reads again to find the end of the file. Every useful action went through the kernel.

---

## 6. Libraries, PID 1 and the Shell

#### Libraries

Almost every program links to **glibc**, which turns calls like `fopen()` into system calls. `ldd` shows the shared libraries a binary needs.

```bash
ldd /usr/bin/ls
```

```plaintext
	linux-vdso.so.1 (0x00007ffd5b3f2000)
	libselinux.so.1 => /lib/x86_64-linux-gnu/libselinux.so.1 (0x00007f6a1c2b1000)
	libc.so.6 => /lib/x86_64-linux-gnu/libc.so.6 (0x00007f6a1c000000)
	libpcre2-8.so.0 => /lib/x86_64-linux-gnu/libpcre2-8.so.0 (0x00007f6a1bf66000)
	/lib64/ld-linux-x86-64.so.2 (0x00007f6a1c31b000)
```

*On Ubuntu 24.04. linux-vdso is a small helper the kernel maps into every process to make some calls like reading the time faster.*

#### PID 1 and kernel threads

```bash
ps -ef | head -5
readlink -f /sbin/init
```

```plaintext
UID          PID    PPID  C STIME TTY          TIME CMD
root           1       0  0 Nov27 ?        00:00:09 /sbin/init
root           2       0  0 Nov27 ?        00:00:00 [kthreadd]
root           3       2  0 Nov27 ?        00:00:00 [pool_workqueue_release]
root           4       2  0 Nov27 ?        00:00:00 [kworker/R-rcu_g]
/usr/lib/systemd/systemd
```

PID 1 is `/sbin/init`, which is really systemd. It is the first user space process and the parent of every service. PID 2, `kthreadd`, belongs to the kernel and starts kernel threads, shown in square brackets. Seeing both side by side is the architecture in one screen.

Above all of this sits the **shell**, usually bash. It is just another user space program that reads your commands, starts processes and connects them with pipes.

---

## 7. Reyansh's Crash, Traced Through the Layers

Once Reyansh thought in layers, the question changed from "what did the app log?" to "who stopped the app?" Something outside user space had ended the process, so the kernel log was the place to look.

```bash
sudo journalctl -k --since "2 hours ago" | grep -i "killed process"
```

*`journalctl -k` shows only kernel messages. `sudo dmesg -T` shows the same ring buffer.*

```plaintext
Nov 28 19:42:17 ip-10-0-2-14 kernel: Out of memory: Killed process 2318 (java) total-vm:6412236kB, anon-rss:3521480kB, file-rss:0kB, shmem-rss:0kB, UID:1001 pgtables:7428kB oom_score_adj:0
```

![How the crash happened, in two rows. Top row, left to right: the Java heap grows and touches new memory. Page faults mean the kernel must find RAM. The memory manager, in yellow, finds no free pages left. Bottom row: the OOM killer, in yellow, ends the biggest process. Then systemd, shown in black, restarts the service.](../images/linux-linux-architecture/1796020885058-479977391.png)

*The kernel's memory manager ended the Java process. The app never had a chance to log anything.*

The service was started with `-Xmx3584m`, a 3.5 GiB heap, on a machine with 4 GiB of RAM. Add JVM overhead, the CloudWatch agent and the OS itself, and peak traffic pushed total memory past what the box had. The memory manager called the OOM killer, which picked the process with the highest score, the Java service using 3.4 GB of RAM. The unit had `Restart=always`, so systemd started it again, which is why it seemed to vanish and return.

1. **Confirm:** the same OOM line appeared on every instance that restarted, at the same times as the 502s.
2. **Right size the heap:** lower `-Xmx` to 2560m so heap plus JVM overhead fits in RAM.
3. **Cap the service:** set `MemoryMax=3G` in systemd so the service can never starve sshd or the agent.
4. **Alert on it:** ship kernel logs to CloudWatch and alert on "Out of memory" so the next case is found in minutes.

```bash
sudo mkdir -p /etc/systemd/system/order-api.service.d
sudo tee /etc/systemd/system/order-api.service.d/memory.conf > /dev/null <<'EOF'
[Service]
ExecStart=
ExecStart=/usr/bin/java -Xmx2560m -jar /opt/order-api/order-api.jar
MemoryMax=3G
EOF
sudo systemctl daemon-reload
sudo systemctl restart order-api
systemctl show order-api -p MemoryMax
```

*A systemd drop in file. The empty ExecStart= clears the old command before setting the new one.*

```plaintext
MemoryMax=3221225472
```

> 💡 **What changed**
> 
> The Java code stayed the same. Reyansh stopped treating the server as one black box and asked which layer made the decision. The kernel log answered in one line what the app log could never show.

The next evening peak passed with zero restarts and zero 502s across all six instances, and the support queue went quiet.

---

## 8. Common Myths

**✅ Pros**

- Reality: Linux is monolithic, but loadable modules let you add drivers without rebooting.
- Reality: programs reach hardware only through system calls; the CPU blocks direct access.
- Reality: a process can be killed by the kernel, and only the kernel log records why.
- Reality: containers share the host kernel; only user space is packaged in the image.

**❌ Cons**

- Myth: a monolithic kernel means you must rebuild it to add any driver.
- Myth: a program running as root talks to the disk directly.
- Myth: if the app log shows no error, the app was not killed.
- Myth: each container ships its own Linux kernel.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Reading only app logs after a crash | Kernel decisions like OOM kills stay hidden | Check journalctl -k or dmesg too |
| Setting JVM or Node heap close to total RAM | OOM killer ends the service at peak | Leave room for overhead and the OS |
| Loading random kernel modules | Crashes or security holes in kernel space | Use distribution or vendor modules only |
| Thinking containers are tiny VMs | Surprise when a host kernel bug hits every container | Patch the host kernel like any server |
| Editing the main unit file in /lib/systemd | Package updates overwrite the change | Use a drop in under /etc/systemd/system |

---

## 10. Interview Questions on This Topic

Architecture questions test whether you can reason about where a problem lives, not whether you memorised a diagram.

| Question | What a strong answer includes |
|---|---|
| Explain the Linux architecture | Hardware, kernel, system calls, glibc, systemd, shell, apps, and what each owns |
| Kernel space vs user space? | CPU privilege levels, isolation, crashes in each, system calls to cross |
| Monolithic or microkernel? | Monolithic with loadable modules; trade off between speed and isolation |
| What is a system call? Give examples | openat, read, write, clone, mmap; strace to see them |
| A service keeps restarting with no app error. What do you check? | journalctl -k for OOM kills, memory limits, systemd Restart settings |

#### A weak answer and a strong one

> Linux has a kernel and a shell. The kernel talks to hardware and the shell is where we type commands.

> Linux splits into kernel space and user space, enforced by the CPU. The kernel is monolithic with loadable modules and has subsystems for scheduling, memory, file systems, networking and drivers. Programs cross into it only through system calls, usually via glibc, and systemd is PID 1 in user space. Recently a Java service kept restarting with nothing in its logs; journalctl -k showed the OOM killer, so we right sized the heap and set MemoryMax.

The strong answer names the layers, explains the boundary between them and proves the knowledge with a real debugging story.

---

## 11. Try This Today

Use any free Linux environment: WSL, Multipass or a free tier Ubuntu instance. It takes about 20 minutes.

- **Kernel:** run `uname -srm` and `lsmod | wc -l` to see the kernel version and how many modules are loaded.
- **System calls:** install strace and run `strace -c ls /`. Note the three most frequent calls in the summary table.
- **Libraries:** run `ldd /usr/bin/bash` and find libc in the list.
- **PID 1:** run `ps -ef | head -5` and `readlink -f /sbin/init`, and spot the kernel threads in brackets.
- **Kernel log:** run `sudo journalctl -k -b | tail -20` and read what the kernel said since boot.

---

## 12. Key Takeaways

- Linux splits into a privileged kernel space and an unprivileged user space, enforced by the CPU.
- The kernel is monolithic, with subsystems for scheduling, memory, files, networking, drivers and IPC, plus loadable modules.
- System calls are the only door between the two spaces, and strace lets you watch them.
- glibc sits under almost every program, and systemd is PID 1, the parent of every service.
- When an app dies without a trace, ask which layer made the decision and check the kernel log.
- Next up is **Linux Use Cases**, which shows where Linux runs in real companies, from web servers and containers to embedded devices and supercomputers.
