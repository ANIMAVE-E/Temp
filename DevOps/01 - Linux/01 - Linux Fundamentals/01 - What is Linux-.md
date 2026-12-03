# What is Linux?

*Linux › Linux Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-what-is-linux

Kunal had been a Java developer at a fintech startup in Bengaluru for two years. Every bit of work happened on a MacBook: write code, run tests, push to GitHub. Production was something the two DevOps engineers looked after. Then one Friday both of them were on leave, and at 2:10 AM the payment service stopped responding. The on call phone rang, and Kunal was the only engineer awake.

The service ran on three Linux servers on AWS. Kunal connected to the first one and stared at a black screen with a blinking cursor. No Finder, no Activity Monitor, no mouse. It took 40 minutes and a lot of searching to discover the real problem: the disk was 100% full of old log files, so the app could not write anything. A single command would have shown it in two seconds. That night Kunal decided to learn Linux properly, and this course starts at the same place.

![Map of this topic. In the centre is What is Linux. Around it are six parts: the kernel, the core of the system. Why DevOps needs it, servers, containers and cloud. How it is built, three main layers. Your first commands, df, free and ps. Linux at work, Kunal's 2 AM incident. And interview questions, what they really ask.](../images/linux-what-is-linux/1796020376464-648449062.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Linux Actually Is

> 💡 **In one line**
> 
> Linux is a free and open source operating system kernel, the core program that controls the CPU, memory, disks and network, and around which complete operating systems like Ubuntu, Red Hat Enterprise Linux and Amazon Linux are built.

Strictly speaking, **Linux** is only the kernel. Linus Torvalds, a student in Helsinki, released the first version in 1991 as a hobby project. What people call "Linux" in daily work is a full operating system: the kernel plus a shell, system tools, a package manager and libraries. These complete bundles are called **distributions**, and you will meet them in the next topic.

Linux is open source under the GPL licence. Anyone can read, change and share the code, and thousands of companies and individuals contribute to it. That is a big reason it runs almost everywhere: nobody has to pay per server, and nobody is locked to one vendor.

> When a DevOps engineer says "the server", nine times out of ten they mean a Linux machine.

---

## 2. Why a DevOps Engineer Cannot Skip Linux

Look at where your code actually runs, and Linux is under almost all of it.

| Where code runs | What is underneath | What that means for you |
|---|---|---|
| Cloud servers on AWS, Azure, GCP | Mostly Linux images such as Amazon Linux and Ubuntu | You will SSH into Linux machines regularly |
| Docker containers | Linux kernel features (namespaces, cgroups) | Every container is a Linux process in disguise |
| Kubernetes clusters | Linux nodes running the kubelet and container runtime | Debugging a pod often means debugging Linux |
| CI/CD runners | GitHub Actions and GitLab runners default to Linux | Your pipeline scripts are Linux shell scripts |
| Android phones and most routers | The Linux kernel | Linux is far bigger than servers |

Every one of the top 500 supercomputers runs Linux, and it has been that way since 2017. You do not need to become a kernel developer. You do need to be comfortable on a Linux command line, because that is where deployments, debugging and automation happen.

---

## 3. How Linux Is Built: The Layers

A Linux system is a stack of layers. Each layer only talks to the one directly below it.

![Layers of a Linux system from top to bottom: applications such as nginx, a Java app, Docker and Python. Then the shell and system tools such as bash, ls, systemctl and apt. Then system libraries, where glibc turns calls into system calls. Then the Linux kernel, which manages processes, memory, files and network, highlighted in yellow. At the bottom is the hardware: CPU, RAM, disk and network card.](../images/linux-what-is-linux/1796020377352-797276237.png)

*Applications never touch hardware directly. Everything goes through the kernel.*

- **Hardware:** the physical or virtual CPU, RAM, disk and network card.
- **Kernel:** schedules processes, hands out memory, manages files and drivers, and enforces permissions. It runs in a protected mode called kernel space.
- **System libraries:** such as glibc, which give programs friendly functions and translate them into system calls the kernel understands.
- **Shell and tools:** bash, ls, grep, systemctl and the rest. These run in user space like any other program.
- **Applications:** your Java service, nginx, Docker, Python scripts.

Here is what happens when you read a log file. The shell starts the `cat` program, `cat` asks the kernel to open and read the file through system calls, the kernel checks your permissions and reads the disk, and the text comes back to your terminal.

![Flow of one command from top to bottom: you type cat /var/log/app.log. The shell starts the cat program. The program makes system calls, open and read. The kernel checks permissions and reads the disk. The output, the log lines, appears in your terminal.](../images/linux-what-is-linux/1796020377968-890226070.png)

*Even a simple command crosses from user space into the kernel and back.*

---

## 4. Your First Linux Commands

These are the commands Kunal needed at 2 AM. They work on any modern distribution. The outputs below are from an Ubuntu 24.04 server on AWS; your numbers will differ.

#### Which system am I on?

```bash
uname -r
cat /etc/os-release | head -3
```

*`uname -r` prints the kernel version. `/etc/os-release` names the distribution.*

```plaintext
6.8.0-1021-aws
PRETTY_NAME="Ubuntu 24.04.1 LTS"
NAME="Ubuntu"
VERSION_ID="24.04"
```

#### Is the disk full?

```bash
df -h /
```

*`df -h` shows disk usage in human readable sizes. This one command would have solved Kunal's incident.*

```plaintext
Filesystem      Size  Used Avail Use% Mounted on
/dev/root        20G   20G     0 100% /
```

#### How much memory is free?

```bash
free -h
```

```plaintext
               total        used        free      shared  buff/cache   available
Mem:           3.8Gi       1.9Gi       312Mi       2.0Mi       1.6Gi       1.6Gi
Swap:             0B          0B          0B
```

Notice that *available* (1.6 GiB) is much higher than *free* (312 MiB). Linux uses spare memory as disk cache and gives it back when an app needs it, so low "free" memory alone is not a problem.

#### What is running and using the CPU?

```bash
ps aux --sort=-%cpu | head -4
```

```plaintext
USER         PID %CPU %MEM    VSZ   RSS TTY      STAT START   TIME COMMAND
app         1432 38.5 31.2 3125440 1229384 ?   Ssl  01:58  12:04 java -jar payment-service.jar
root         721  1.2  0.6 1801216 24512 ?      Ssl  Nov29   3:11 /usr/bin/containerd
syslog       612  0.4  0.1 222404  5248 ?       Ssl  Nov29   0:57 /usr/sbin/rsyslogd -n
```

> **Note**
> 
> Everything in Linux is either a file or a process. Disks, logs, configuration and even hardware devices appear as files under paths like /var/log and /dev. Once that idea clicks, most commands start to make sense.

---

## 5. Linux Compared With What You Already Use

|  | Linux server | Windows | macOS |
|---|---|---|---|
| Cost | Free and open source | Paid licence | Comes with Apple hardware |
| Typical use in DevOps | Servers, containers, CI runners | Some enterprise apps, .NET servers | Developer laptops |
| How you manage it | Command line over SSH | Mostly GUI, PowerShell | GUI and a Unix like terminal |
| Software install | Package managers: apt, dnf | Installers, winget | App Store, Homebrew |
| Path separator | / (forward slash) | \ (backslash) | / (forward slash) |
| Case sensitive file names | Yes, App.log and app.log differ | No | Usually no |

macOS is Unix based, so many terminal commands feel familiar. But macOS ships BSD versions of tools, so flags can differ. `sed -i` is a classic example that behaves differently on a Mac and on a Linux server.

---

## 6. Kunal's Incident, Replayed Properly

Here is how the same 2 AM incident goes once Kunal knows the basics. The whole fix takes under five minutes.

1. **Connect:** `ssh ubuntu@10.0.3.21` from the bastion host.
2. **Check the obvious:** `df -h /` shows the root disk at 100%.
3. **Find the culprit:** `sudo du -sh /var/log/* | sort -h | tail -3` shows 14 GB in `/var/log/payment`.
4. **Free space safely:** compress and remove logs older than 7 days instead of deleting everything.
5. **Restart and verify:** `sudo systemctl restart payment`, then `systemctl status payment` shows *active (running)*.
6. **Stop it happening again:** add a logrotate rule so logs rotate daily and old ones are compressed.

```bash
sudo find /var/log/payment -name '*.log' -mtime +7 -exec gzip {} \;
sudo find /var/log/payment -name '*.gz' -mtime +30 -delete
df -h /
```

*Compress logs older than 7 days, delete compressed ones older than 30 days, then check the disk again.*

```plaintext
Filesystem      Size  Used Avail Use% Mounted on
/dev/root        20G  6.1G   14G  31% /
```

> 💡 **What changed**
> 
> Nothing about the tools. Kunal used the same server and the same terminal. What changed was knowing that on Linux, the first questions are always: is the disk full, is memory exhausted, is the process running, and what do the logs say.

---

## 7. Common Myths

**✅ Pros**

- Reality: daily DevOps work uses a few dozen commands, and you learn them by using them.
- Reality: most production servers run Linux, so it is the default, not a niche skill.
- Reality: you can practise for free on WSL, a VM or a cloud free tier instance.
- Reality: Linux has GUIs too; servers simply run without one to save resources.

**❌ Cons**

- Myth: Linux is only for hackers and kernel developers.
- Myth: you can do DevOps without touching Linux because the cloud hides it.
- Myth: you need a separate computer to learn Linux.
- Myth: Linux is just a black screen and nothing else.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running everything as root | One typo can delete system files | Use a normal user and sudo only when needed |
| Deleting log files that are still open | Disk space is not freed until the process restarts | Rotate or truncate logs, or restart the process |
| Copying commands from a Mac | BSD flags fail or behave differently | Check man pages on the server itself |
| Ignoring case | app.log and App.log are two different files | Always match exact case in paths |
| Reading only free memory | You panic about RAM that is just cache | Look at the available column |

---

## 9. Interview Questions on This Topic

This topic shows up in almost every DevOps interview, usually in the first ten minutes.

| Question | What a strong answer includes |
|---|---|
| What is Linux? | Kernel versus full distribution, open source under GPL, where it runs |
| What is the kernel's job? | Process scheduling, memory, file systems, drivers, permissions, system calls |
| Kernel space vs user space? | Kernel runs privileged; apps run in user space and ask the kernel through system calls |
| How do you check disk and memory? | df -h, du -sh, free -h, and why available matters more than free |
| Why do containers need Linux? | Containers use kernel features like namespaces and cgroups |

#### A weak answer and a strong one

> Linux is an operating system that is used on servers because it is secure and free.

> Linux is the open source kernel Linus Torvalds started in 1991. Distributions like Ubuntu and RHEL add tools and package managers on top. It runs most cloud servers, and Docker containers depend on its kernel features like namespaces and cgroups. Last month I traced a full disk on an Ubuntu server with df and du and fixed it with a logrotate rule.

The second answer separates the kernel from the distribution, connects Linux to containers and ends with something the candidate actually did. That last line invites follow up questions the candidate can answer.

---

## 10. Try This Today

Set up a Linux environment in about 20 minutes and run your first commands.

- **On Windows:** install WSL with `wsl --install` in an admin PowerShell, then open Ubuntu.
- **On a Mac:** install Multipass and run `multipass launch --name lab` then `multipass shell lab`.
- **In the cloud:** launch a free tier Ubuntu instance on AWS and connect with SSH.
- **Then run:** `uname -r`, `cat /etc/os-release`, `df -h`, `free -h` and `ps aux | head`, and write down what each one tells you.

---

## 11. Key Takeaways

- Linux is the open source kernel; Ubuntu, RHEL and Amazon Linux are full distributions built around it.
- Most servers, containers, Kubernetes nodes and CI runners run on Linux.
- Applications reach the hardware only through the kernel, using system calls.
- df, du, free and ps answer the first questions in almost every incident.
- In Linux, almost everything is a file or a process.
- Next up is **Linux Distributions**, which explains how Ubuntu, RHEL, Debian and Amazon Linux differ and which one to pick.
