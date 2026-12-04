# /boot

*Linux › 2: Linux File System*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/boot

Every directory covered so far matters once the system is running. `/boot` matters before that.

It holds the files needed to get from a powered off machine to a working Linux system.

---

## 1. What Is In It

![The kernel the initial ramdisk and the boot loader inside /boot](../images/boot/1785520297363-656477005.png)

| File | What it does |
|---|---|
| vmlinuz | The compressed Linux kernel itself |
| initrd or initramfs | A tiny temporary file system with early drivers |
| grub/ | The boot loader and its menu configuration |
| config-* | Which options this kernel was built with |

Every one of these is needed before your real file system is available.

---

## 2. The Boot Sequence

![From power on through the boot loader and kernel to a login prompt](../images/boot/1785520297363-240749508.png)

Power arrives and the firmware runs first. BIOS on older machines and UEFI on newer ones. It finds a disk marked bootable and hands over to the boot loader.

GRUB is the usual boot loader. It shows the menu and loads the kernel and the initial ramdisk into memory.

The kernel starts, sets up memory and devices, then mounts the real root file system. Finally it starts `systemd`, which brings up services and gives you a login prompt.

---

## 3. A Real-Life Analogy

Starting a car engine.

The starter motor is not part of driving. It is a small system whose only job is to get the big system turning. Once the engine runs the starter is irrelevant until next time.

`/boot` is the starter motor.

---

## 4. Why the Initial Ramdisk Exists

There is a chicken and egg problem at boot.

The kernel needs to mount the root file system. But that file system might be on an encrypted disk or a RAID array, and the drivers for those live on that very file system.

The initial ramdisk solves it. It is a small file system loaded straight into memory alongside the kernel, carrying just enough drivers to reach the real disk. Once the real root is mounted the ramdisk is discarded.

---

## 5. It Fills Up

This is the practical problem you will actually hit.

Every kernel update installs a new kernel and keeps the old ones so you can boot back if something breaks. `/boot` is often a small separate partition. After a few updates it runs out of space and the next upgrade fails.

```bash
df -h /boot                    # how much room is left
dpkg --list | grep linux-image # which kernels are installed
sudo apt autoremove            # remove the ones no longer needed
```

---

## 6. Break It Carefully

A wrong edit in `/etc` gives you a broken service. A wrong edit here gives you a machine that does not start.

Never delete the kernel you are currently running. Check with `uname -r` before removing anything. And keep at least one known good kernel in the GRUB menu, because that menu is the only way back when a new kernel fails.

---

