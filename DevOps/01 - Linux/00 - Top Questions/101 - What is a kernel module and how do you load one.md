# What is a kernel module and how do you load one

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-a-kernel-module-and-how-do-you-load-one

#### **Interviewer:**

What is a kernel module and how do you load one?

#### **Himanshu:**

It is a piece of code that can be loaded into the running kernel and without needing a full reboot.

Drivers are the classic example and things like network card drivers or filesystem drivers.

#### **Interviewer:**

How would you load one?

#### **Himanshu:**

Modprobe modulename loads it and handles any dependencies automatically.

Lsmod shows a list of what is currently loaded. If you want to check what is already active.

#### **Interviewer:**

How would you unload a module. If it was causing issues?

#### **Himanshu:**

Modprobe -r modulename.

Though it will fail if something is still actively using that module. This is a useful safety check and not just an annoyance. Since it prevents you from accidentally pulling a module out from under something that still depends on it.

#### **Interviewer:**

Would you ever need to load a module before the system has even fully booted?

#### **Himanshu:**

Yes. A storage driver is a good example and needed just to be able to find and mount the root filesystem in the first place.

That is part of what an initramfs exists for and loading a small set of critical modules very early in the boot process and before the full system and its normal module loading is even available.

#### **Interviewer:**

How would you find out which kernel module is responsible for a specific piece of hardware on a system?

#### **Himanshu:**

Lspci -k and for PCI devices and shows the hardware along with the kernel driver currently in use for each one.

For other hardware types there are similar tools. But the general idea is the same and matching a piece of hardware to whichever kernel module is driving it.
