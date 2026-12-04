# /dev

*Linux › 2: Linux File System*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/dev

Linux takes the phrase everything is a file further than most people expect. Your hard disk is a file. So is your keyboard. So is your sound card.

`/dev` is where all of them appear.

---

## 1. Hardware With a Path

Every device attached to the machine gets an entry in `/dev`. These are not normal files. They are handles that the kernel connects to real hardware.

![Physical devices exposed as entries under /dev](../images/dev/1785520297362-999584958.png)

```bash
ls /dev | head
lsblk         # a friendlier view of your disks
```

---

## 2. Why This Is Clever

Because devices look like files, ordinary tools work on them.

Copying a disk image needs no special disk copying program. `dd` reads from one path and writes to another. It does not know or care that one of them is a physical drive.

```bash
sudo dd if=ubuntu.iso of=/dev/sdb bs=4M status=progress
```

One idea removed the need for a whole category of specialised tools.

> **Careful**
> 
> That command writes directly to a device and destroys everything on it. Check the target with lsblk first. Getting sdb wrong when you meant sdc is not recoverable.

---

## 3. A Real-Life Analogy

A hotel gives every room a numbered door on one corridor.

The rooms are wildly different inside. A kitchen, a laundry, a boiler room. But from the corridor they all look the same and you reach every one of them the same way.

`/dev` is that corridor and the devices are the rooms.

---

## 4. Names Worth Recognising

| Entry | What it is |
|---|---|
| /dev/sda | The first disk with /dev/sda1 as its first partition |
| /dev/nvme0n1 | An NVMe SSD |
| /dev/tty | Your terminal |
| /dev/null | A hole that discards anything written to it |
| /dev/zero | An endless supply of zero bytes |
| /dev/random | A source of random data |

---

## 5. The Two Fake Devices You Will Use

Two entries here are not hardware at all and you will use both constantly.

![Output discarded into /dev/null and zero bytes read from /dev/zero](../images/dev/1785520297362-621164848.png)

`/dev/null` throws away everything written to it. Redirect noise into it when you only care about errors.

```bash
./script.sh > /dev/null        # hide normal output
./script.sh 2> /dev/null       # hide errors instead
```

`/dev/zero` produces zeros forever. It is how you create a file of a given size or wipe a disk.

---

## 6. It Is Built at Boot

`/dev` is not stored on disk. The kernel creates it in memory every time the machine starts, and a service called `udev` adds and removes entries as hardware comes and goes.

Plug in a USB stick and a new entry appears within a second. Pull it out and the entry disappears. The directory is a live picture of what is currently attached.

---

