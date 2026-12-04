# What is Linux?

*Linux › 1: Introduction to Linux*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/what-is-linux

You have used Linux today. Probably several times, without noticing.

If you searched for something, the server that answered was almost certainly running Linux. If you used an Android phone, that is Linux underneath. Your home router runs it. So do most smart TVs, most cloud servers, and every single one of the world's fastest supercomputers.

For something so widespread, Linux is oddly misunderstood, mostly because people mean slightly different things when they say the word. Let us fix that first.

![The Linux kernel running on servers phones routers and supercomputers](../images/what-is-linux/1785477404324-515972753.png)

---

## 1. Linux Is a Kernel

Strictly speaking, **Linux is a kernel**, the core program that sits between your software and your hardware.

When a program wants to read a file, it does not talk to the hard drive itself. It asks the kernel. When two programs want to run at once, they do not negotiate with each other for the processor. The kernel decides who runs and for how long.

The kernel is the part that manages the machine. Everything else on your system is a program running on top of it.

> **Definition**
> 
> The kernel is the central part of an operating system. It manages the CPU memory storage and devices and it is the only software allowed to talk to hardware directly. Every other program has to ask the kernel to do those things on its behalf.

---

## 2. A Real-Life Analogy

Think of a busy restaurant kitchen.

Customers do not walk into the kitchen and start using the stove. They give an order to a waiter, the waiter passes it to the kitchen, and the kitchen decides which dish gets cooked on which burner and in what order. Nobody burns anybody else's food, and nobody fights over the oven.

The kernel is that kitchen. Your programs are the customers. They ask for things like memory, files and network access, and the kernel schedules and manages all of it so that fifty programs can share one machine without stepping on each other.

![A command travelling from the shell through the kernel to hardware and back](../images/what-is-linux/1785477404325-801248763.png)

---

## 3. So What Is Ubuntu?

Here is where the confusion usually starts.

A kernel on its own is not something you can sit down and use. There is no way to type a command, no way to browse files, no way to install anything. You need a shell, a set of utilities, a package manager, and usually a desktop.

A **distribution**, or distro, is the kernel plus all of that, packaged together so it actually boots and works. Ubuntu, Debian, Fedora and Arch are distributions. They all run the same Linux kernel; they differ in what they bundle around it and how they make decisions.

![One Linux kernel shared by Ubuntu Debian Fedora and Arch](../images/what-is-linux/1785477404325-698973654.png)

So when someone says "I use Linux," they mean they use a distribution built on the Linux kernel. Both statements are correct. They are just at different levels of detail.

---

## 4. Where It Came From

In 1991, Linus Torvalds was a student in Finland who wanted a Unix-like system he could run on his own PC. He wrote a kernel and posted it online, describing it as a hobby project that would not be "big and professional."

He also released it under a license that let anyone read the source, change it, and share their changes, as long as they passed the same freedom along. That decision mattered more than the code itself. Thousands of people improved it, companies adopted it because they could adapt it without asking permission, and thirty years later it runs most of the internet.

---

## 5. Why It Won on Servers

Linux dominates servers for reasons that are practical rather than ideological.

- **It is free to run.** Deploying a thousand servers costs nothing in licensing.
- **It is stable.** Linux servers routinely run for years without a restart.
- **It is adaptable.** Because the source is open, you can strip it down for a router or tune it for a supercomputer.
- **It is built to be automated.** Everything can be driven from the command line, which is what makes managing thousands of machines possible.

That last point is why this course spends so much time in the terminal. On a server there is no desktop to click on. The command line is the interface.

---

## 6. What Comes Next

Now that the word means something specific, the next topic opens the box: how the kernel, the shell and your programs are actually layered, and what happens in between when you run a command.

---

