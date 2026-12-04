# Bootloader (GRUB)

*Linux › 25: Linux Boot Process*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/bootloader-grub

GRUB is the program the firmware hands control to. Its job is to find a kernel, load it into memory and start it.

---

## 1. What It Does

![GRUB showing a menu then loading the kernel and initramfs](../images/bootloader-grub/1785570537670-52722295.png)

It shows a menu of the kernels and operating systems it knows about, waits briefly, then loads the chosen kernel and the initial ramdisk into memory and jumps to the kernel.

---

## 2. The Menu

```bash
sudo nano /etc/default/grub
GRUB_TIMEOUT=5
GRUB_DEFAULT=0
GRUB_CMDLINE_LINUX_DEFAULT="quiet splash"

sudo update-grub          # Debian and Ubuntu
sudo grub2-mkconfig -o /boot/grub2/grub.cfg    # Red Hat
```

You edit `/etc/default/grub` and then regenerate the real config. Editing `grub.cfg` directly works until the next regeneration wipes it.

---

## 3. A Real-Life Analogy

The departures board and the person who walks you to the gate.

It shows the options, waits for a choice, and takes you there. Once you are on the plane it has nothing further to do with the journey.

---

## 4. Booting an Older Kernel

This is why the menu matters. A kernel update that breaks something is recoverable because the previous kernel is still listed.

```bash
# hold Shift or press Esc during boot to show the menu
# choose Advanced options, then an older kernel

uname -r        # which kernel you ended up on
```

Keeping at least two kernels installed is not clutter. It is the recovery path.

---

## 5. Editing a Boot Entry Once

```bash
# at the GRUB menu press e
# find the linux line and add:  single
# press Ctrl-x to boot
```

Adding `single` boots to a single user shell. That is how you reset a forgotten root password or repair a system that fails during normal startup.

It also means physical access to a machine is effectively root access, which is why servers set a GRUB password and encrypt their disks.

---

## 6. Kernel Parameters

```bash
cat /proc/cmdline        # what this boot was given

# common ones
quiet            # hide most boot messages
nomodeset        # disable kernel graphics modes, for a black screen
systemd.unit=rescue.target
```

`nomodeset` is the standard fix for a machine that boots to a blank screen on new graphics hardware.

---

## 7. When GRUB Is Broken

```bash
# from a live USB
sudo mount /dev/sda2 /mnt
sudo mount /dev/sda1 /mnt/boot/efi
for d in dev proc sys; do sudo mount --bind /$d /mnt/$d; done
sudo chroot /mnt
grub-install /dev/sda && update-grub
```

This is the standard repair after a Windows install overwrites the boot loader. You mount the installed system, enter it with `chroot` and reinstall GRUB from inside.

---

