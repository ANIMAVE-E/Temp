# BIOS and UEFI

*Linux › 25: Linux Boot Process*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/bios-and-uefi

Before Linux runs, firmware on the motherboard has to start the machine and find something to boot. That firmware is either BIOS or UEFI.

---

## 1. The First Stage

![Firmware testing the hardware then handing over to a boot loader](../images/bios-and-uefi/1785570537670-211334734.png)

Power arrives. The firmware checks the hardware is present and working, then looks for a bootable device and hands control to whatever it finds there.

Everything after that point is the boot loader's job, and the firmware is not involved again until the next power cycle.

---

## 2. The Two Kinds

![BIOS and UEFI and what each supports](../images/bios-and-uefi/1785570537670-570538910.png)

|  | BIOS | UEFI |
|---|---|---|
| Age | 1980s design | Modern replacement |
| Partition scheme | MBR | GPT |
| Maximum disk | 2 TB | Effectively unlimited |
| Boot loader location | First sector of the disk | A FAT partition called the ESP |
| Secure Boot | No | Yes |

Any machine made in the last decade uses UEFI, often with a compatibility mode that behaves like BIOS.

---

## 3. A Real-Life Analogy

The caretaker who unlocks the building before anyone arrives.

They check the lights and the alarms, open the front door and go home. Everything that happens during the day is somebody else's responsibility.

---

## 4. The EFI System Partition

```bash
ls /boot/efi/EFI/
mount | grep efi
lsblk -f | grep -i vfat
```

UEFI reads boot loaders from a small FAT formatted partition. That is why a Linux install on a UEFI machine always creates one, usually around 512 megabytes.

Deleting it makes the machine unbootable even though the operating system is entirely intact.

---

## 5. Which One Am I On

```bash
[ -d /sys/firmware/efi ] && echo UEFI || echo BIOS
```

That directory exists only when the system booted through UEFI. It is the reliable check and it matters when installing a boot loader by hand.

---

## 6. Secure Boot

```bash
mokutil --sb-state
SecureBoot enabled
```

Secure Boot only allows signed boot loaders and kernels. Major distributions ship signed ones so it usually works without you noticing.

It becomes visible when you install a third party driver, such as a graphics or virtualisation module, and it refuses to load because it is unsigned.

---

## 7. Entering Firmware Setup

```bash
sudo systemctl reboot --firmware-setup
```

On a UEFI system this reboots straight into the firmware settings, which saves guessing which key to press and how quickly.

---

