# Installing Linux

*Linux › 1: Introduction to Linux*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/installing-linux

You cannot learn Linux by reading about it. You need a machine that answers when you type.

The good news is that you do not have to give up the computer you already use. There are four ways in and only one of them is drastic.

---

## 1. The Four Ways

![Four ways to run Linux ordered by how much you commit](../images/installing-linux/1785479183770-982543764.png)

- **Live USB** runs Linux from the stick without touching your disk. Nothing is saved.
- **Virtual machine** runs Linux in a window inside your current system.
- **Dual boot** installs Linux beside your existing system and you pick one at startup.
- **Full install** wipes the disk and Linux is the only system left.

If you are here to learn then use a virtual machine. It is the only option on that list that is both safe and permanent.

---

## 2. Why a Virtual Machine Wins

A virtual machine is a whole computer simulated in software. Linux inside it believes it has its own disk and memory and network card.

![Linux running as a guest inside VirtualBox on your existing system](../images/installing-linux/1785479188922-922217557.png)

The important part is isolation. You can delete the wrong folder or break the boot loader or wipe the disk. Your real machine does not notice. You throw the broken one away and make another in five minutes.

You can also snapshot it before trying something risky and roll back in seconds. Nothing on real hardware is that forgiving.

> **What to install**
> 
> VirtualBox is free and runs on Windows macOS and Linux. VMware Workstation Player is a common alternative. On Windows you can also use WSL that runs Linux without a full virtual machine and is excellent for the command line.

---

## 3. A Real-Life Analogy

A virtual machine is a driving simulator.

You can crash it. You can drive it into a wall to see what happens. Nobody is hurt and nothing needs repairing. You reset and go again.

Dual boot is a real car on a real road. You will learn faster and the mistakes cost more.

---

## 4. What Actually Happens

![The five steps of a Linux install](../images/installing-linux/1785479188924-967579350.png)

You download an ISO file from the distribution's website. That single file contains the whole system.

You write it to a USB stick or point the virtual machine at it. You boot from it. The installer asks which disk to use and what to call yourself and what password to set. It copies the files and reboots.

The whole thing takes about twenty minutes and most of that is waiting.

---

## 5. The One Step Where Care Matters

The installer asks which disk to install onto. On real hardware this is the moment where mistakes are permanent.

Choose the wrong disk and your other operating system is gone. There is no undo and no confirmation dialogue worth trusting.

This is the exact reason to start in a virtual machine. The only disk it can see is the fake one it invented.

---

## 6. First Things to Try

Once it boots, open a terminal and run these. You will meet all of them properly in the next modules.

```bash
pwd        # where am I
ls         # what is here
whoami     # who am I logged in as
uname -a   # which kernel is running
```

If those four print something then your setup works and the rest of this course has a machine to run on.

---

