# How does the Linux boot process work step by step

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-does-the-linux-boot-process-work-step-by-step

#### **Interviewer:**

Can you walk me through the Linux boot process and step by step?

#### **Himanshu:**

BIOS or UEFI runs first.

It does basic hardware checks and then hands off control to the bootloader and usually GRUB.

#### **Interviewer:**

What happens after that?

#### **Himanshu:**

GRUB loads the kernel into memory.

The kernel then initializes hardware and mounts the root filesystem.

#### **Interviewer:**

And after the kernel is loaded and running?

#### **Himanshu:**

The kernel starts PID 1. This is systemd on most modern distributions.

Systemd then brings up every other service in the correct order and based on their declared dependencies.

From that point forward and the boot process is really systemd orchestrating everything.

#### **Interviewer:**

How would you see how long each stage of the boot took?

#### **Himanshu:**

Systemd-analyze gives a breakdown.

It shows total boot time and which services took the longest to start.

Systemd-analyze blame ranks every unit specifically by how long it took and sorted from slowest to fastest.

That is useful when a boot feels slower than it should. Since it points directly at the actual culprit instead of guessing.

#### **Interviewer:**

What would you check first if a server was failing to boot entirely?

#### **Himanshu:**

Console access first. Since SSH is obviously not an option if the system has not fully booted.

From the console and I would watch the boot messages directly to see exactly where it is getting stuck.

A failure very early on usually points at hardware or the bootloader itself.

A failure later on and after the kernel has already loaded and usually points at a specific service failing to start. This systemd would normally report clearly if you can reach an emergency shell.
