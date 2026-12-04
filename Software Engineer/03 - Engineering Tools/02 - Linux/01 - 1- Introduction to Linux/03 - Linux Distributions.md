# Linux Distributions

*Linux › 1: Introduction to Linux*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/linux-distributions

The last two topics said that Linux is a kernel and that a distribution is the kernel plus everything around it. Now we look at the distributions themselves.

There are hundreds of them. That number scares beginners into thinking they must pick correctly or waste months. They do not. Underneath they are far more similar than they look.

---

## 1. What a Distribution Bundles

A kernel on its own gives you nothing you can use. It cannot show you a prompt or install software.

A distribution fills that gap. It takes the kernel and adds a shell so you can type commands. It adds the standard utilities like `ls` and `cp`. It adds a package manager so you can install more. It adds an installer so the whole thing can be put on a disk.

![A distribution as the kernel plus shell utilities and a package manager](../images/linux-distributions/1785479183764-215038235.png)

> **Definition**
> 
> A Linux distribution is a complete operating system built around the Linux kernel. It bundles the kernel with system utilities a package manager default configuration and an installer so the result actually boots and can be used.

---

## 2. A Real-Life Analogy

Think of car manufacturers who buy the same engine.

Several brands fit the identical engine into very different cars. One tunes it for comfort. Another tunes it for speed. The bodywork and dashboard are nothing alike. But the engine is the same part, built in the same factory.

The kernel is that engine. Ubuntu and Fedora and Arch are the cars built around it.

---

## 3. The Two Big Families

Almost every distribution you will meet descends from one of two ancestors.

Debian came first. Ubuntu is built on Debian and Kali is built on Ubuntu. This family uses `apt` to install software and `.deb` package files.

Red Hat is the other line. Fedora and CentOS and Rocky come from it. This family uses `dnf` or `yum` and `.rpm` package files.

![Debian and Red Hat as the two ancestor families of most distributions](../images/linux-distributions/1785479183768-409693123.png)

Knowing which family you are on tells you which install command to type. That is most of what the difference amounts to day to day.

---

## 4. What Actually Differs

| What changes | What it means for you |
|---|---|
| Package manager | apt on Debian systems and dnf on Red Hat systems |
| Release model | Fixed versions every few years or a rolling stream of updates |
| Default software | Which desktop and tools are installed before you touch anything |
| Support window | How many years of security updates a release gets |

Notice what is missing from that list. The commands in this course work everywhere. Permissions work the same. Processes work the same. The file system is laid out the same. You are learning Linux and not learning Ubuntu.

---

## 5. The Ones Worth Knowing

- **Ubuntu** is the usual starting point. Huge community and almost every tutorial assumes it.
- **Debian** is the conservative parent. Older software but famously stable so servers love it.
- **Fedora** ships new technology early and feeds what works into Red Hat.
- **CentOS and Rocky** are the free rebuilds of Red Hat Enterprise Linux.
- **Arch** gives you nothing by default and expects you to assemble the system yourself.
- **Kali** is Debian preloaded with security testing tools.

---

## 6. Fixed Release or Rolling Release

This is the one real design split.

A fixed release freezes its software versions and only ships security patches. You get the same predictable system for years. Ubuntu and Debian work this way.

A rolling release updates packages the moment they are ready. You always have the newest version of everything. You also occasionally get an update that breaks something. Arch works this way.

Servers want fixed releases. Predictability beats novelty when a machine has to stay up.

---

## 7. How to Choose

![Choosing a distribution based on what you plan to do with it](../images/linux-distributions/1785479183769-411974813.png)

If you are learning then pick Ubuntu and stop thinking about it. Every guide you find will match what you see on screen.

Switching later costs almost nothing. The skills move with you because they were never about the distribution in the first place.

---

