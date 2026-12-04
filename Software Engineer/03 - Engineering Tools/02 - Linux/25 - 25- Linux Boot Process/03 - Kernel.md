# Kernel

*Linux › 25: Linux Boot Process*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/kernel

GRUB loads the kernel and steps aside. From that moment the kernel is in charge of the machine.

---

## 1. What It Does at Startup

![The kernel initialising hardware then starting the first process](../images/kernel/1785570537670-782767456.png)

It decompresses itself, sets up memory management, detects and initialises hardware, mounts the root file system and then starts exactly one process.

That process is PID 1, and on almost every modern system it is `systemd`.

---

## 2. The Initial Ramdisk

```bash
ls /boot/initrd.img-*
lsinitramfs /boot/initrd.img-$(uname -r) | head
```

There is a chicken and egg problem. The kernel needs drivers to mount the root file system, and those drivers live on the root file system.

The initial ramdisk solves it. GRUB loads it into memory alongside the kernel, it contains just enough drivers to reach the real disk, and it is discarded once the real root is mounted.

---

## 3. A Real-Life Analogy

A pilot taking over after the ground crew leave.

Everything before was preparation. From here one entity is responsible for the aircraft and everyone else is a passenger.

---

## 4. Watching It Happen

```bash
dmesg -T | head -50
journalctl -k -b
sudo dmesg -T | grep -i error
```

Every message from this stage is in the kernel ring buffer. When a machine takes a long time to boot or a device does not appear, this is where the reason is.

---

## 5. Which Kernel Is Running

```bash
uname -r                 # version
uname -a                 # everything
cat /proc/version
```

After an update the new kernel is installed and the running one is unchanged until a reboot. `uname -r` is how you tell whether the reboot has happened.

---

## 6. Modules

```bash
lsmod                    # loaded modules
modinfo e1000e           # information about one
sudo modprobe module     # load one
sudo modprobe -r module  # unload it
```

Most drivers are modules loaded on demand rather than built into the kernel. That is why a kernel image of about ten megabytes can support an enormous range of hardware.

---

## 7. Tuning It

```bash
sysctl -a | head
sudo sysctl -w vm.swappiness=10          # until reboot
echo "vm.swappiness=10" | sudo tee -a /etc/sysctl.conf   # permanently
```

`sysctl` exposes kernel parameters that can be changed while running. Network buffer sizes, file handle limits and swap behaviour are all tuned this way.

---

