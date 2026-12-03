# What is the Linux kernel and what does it do

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-linux-kernel-and-what-does-it-do

#### **Interviewer:**

What does the Linux kernel do?

#### **Himanshu:**

It sits between your hardware and every program running on the system.

It manages the CPU and memory and disks and network cards.

Nothing touches hardware directly except the kernel.

#### **Interviewer:**

How does a normal program talk to the kernel then?

#### **Himanshu:**

Through system calls.

When your program wants to read a file or open a network socket and it cannot do that on its own.

It asks the kernel through a system call and the kernel does the actual work on its behalf.

The program itself never touches hardware directly.

It always goes through that layer.

This is also what keeps one program from stomping on another program's memory or files. Since the kernel is the gatekeeper for all of it.

#### **Interviewer:**

Is the kernel the same thing as the operating system as a whole?

#### **Himanshu:**

Not exactly and no.

The kernel is the core piece and the most critical part.

The operating system as a whole also includes the shell and system utilities and libraries built around that kernel.

People sometimes use the two terms loosely and interchangeably. But technically they mean different things.

#### **Interviewer:**

What happens when the kernel boots up?

#### **Himanshu:**

A few key things happen very early.

- It initializes the CPU and detects available hardware
- It sets up memory management
- It mounts the root filesystem
- It starts the very first process and PID 1

From that point forward and PID 1 takes over starting everything else and all the services and programs that make the system usable.

On most modern distributions and PID 1 is systemd.

Everything from that first process onward is really userland and not the kernel itself anymore.

#### **Interviewer:**

Why do people say the kernel is monolithic? What does that mean here?

#### **Himanshu:**

Monolithic means most of the core operating system services run in one single address space and in kernel mode.

Things like the filesystem code and networking stack and device drivers all run as part of that same kernel.

This is different from a microkernel design and where a lot of those services would run as separate isolated processes instead.

Linux is technically a hybrid these days.

It supports loadable kernel modules. This can be added or removed at runtime without needing a full reboot.

But the core design philosophy is still monolithic and favoring performance over that stricter isolation.
