# Linux Architecture

*Linux › 1: Introduction to Linux*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/linux-architecture

In the previous topic, Linux was described as a kernel with a distribution built around it. This topic zooms in on how those pieces are stacked, and what actually happens between pressing Enter and seeing output.

This is worth understanding properly. Almost every confusing Linux error, whether permission denied, no such file, or out of memory, makes immediate sense once you know which layer produced it.

---

## 1. The Layers

A Linux system is usually described in four layers, from what you touch down to the metal.

![Applications shell system calls kernel and hardware as stacked layers](../images/linux-architecture/1785477404325-20908413.png)

- **User applications**: your editor, browser, and the programs you write.
- **Shell and utilities**: the command line and tools like `ls`, `grep` and `cp`.
- **System calls**: the fixed set of requests a program is allowed to make of the kernel.
- **Kernel**: the manager of processes, memory, files, devices and networking.

Underneath all of it sits the hardware. The rule that shapes everything is simple: **only the kernel touches hardware**. Everything above has to ask.

---

## 2. A Real-Life Analogy

Picture a bank.

You do not walk into the vault and take your money. You go to the counter and make a request. The teller checks who you are and whether you are allowed, then goes into the back and handles it. You get your money without ever entering the secure area.

Your programs are the customers. The system call is the request form. The kernel is the teller with the vault key. This separation is the reason a buggy program can crash without taking the whole machine down with it. It never had direct access to anything critical in the first place.

---

## 3. What the Kernel Actually Manages

The kernel's job splits into five areas, and nearly every Linux command you will learn touches one of them.

![The five responsibilities of the kernel: processes memory files devices and network](../images/linux-architecture/1785477405351-75353342.png)

| Area | What the kernel does | Commands you will meet |
|---|---|---|
| Processes | Decides which program runs on the CPU and when | ps top kill |
| Memory | Hands out RAM and reclaims it | free vmstat |
| Files | Reads and writes storage enforces permissions | ls cat chmod |
| Devices | Talks to disks keyboards network cards | lsblk dmesg |
| Network | Moves packets in and out of the machine | ip ping ss |

---

## 4. What Happens When You Run a Command

Take something as ordinary as `cat notes.txt`. Here is the actual sequence.

The shell reads what you typed and splits it into a command and its arguments. It finds the `cat` program on disk and asks the kernel to start it as a new process. The kernel loads it into memory and lets it run.

Then `cat` makes a system call: *open this file*. The kernel checks whether you have permission. If you do, it reads the data off the disk and hands it back. If you do not, it returns an error, which is where `Permission denied` comes from. The kernel is refusing, not the program failing.

![A program requesting a file read through a system call allowed or denied by the kernel](../images/linux-architecture/1785477405352-623430912.png)

```bash
cat notes.txt        # shell starts cat, cat asks the kernel to open the file
strace cat notes.txt # shows every system call cat actually makes
```

That second command is worth remembering. `strace` prints every request a program makes to the kernel, which turns the abstract diagram above into something you can watch happen.

---

## 5. User Space and Kernel Space

The two halves of that story have names.

**Kernel space** is where the kernel runs, with full access to hardware. **User space** is where everything else runs, fenced off, able to reach hardware only by making system calls.

The separation is enforced by the CPU itself, not by convention. A program in user space physically cannot write to another program's memory or drive the disk directly. This is why one crashing application does not corrupt the others, and why a permission check is something you cannot code your way around.

> **Common confusion**
> 
> A program crashing and the kernel crashing are very different events. A crashed program is cleaned up by the kernel and the system carries on. A crashed kernel takes everything with it that is why kernel code is held to a far stricter standard than ordinary software.

---

## 6. Where the Shell Fits

One point worth being clear about: the shell is not part of the kernel. It is an ordinary program in user space, with no special powers.

When you type a command, the shell is just a program reading your text, finding another program, and asking the kernel to run it. That is why you can swap Bash for Zsh or Fish and the system underneath does not change at all. You have replaced the person taking your order, not the kitchen.

---

