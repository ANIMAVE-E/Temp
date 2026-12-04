# fdisk

*Linux › 9: Disk Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/fdisk

A new disk is not usable until it has partitions and a file system. `fdisk` is the traditional tool for the partition step.

---

## 1. The Three Layers

![A physical disk divided into partitions formatted then mounted](../images/fdisk/1785568290010-931674312.png)

A disk is divided into partitions. Each partition gets a file system. Each file system is mounted somewhere in the tree.

`fdisk` does only the first of those. Formatting is `mkfs` and attaching is `mount`.

---

## 2. Looking Before Touching

```bash
sudo fdisk -l              # every disk and its partitions
sudo fdisk -l /dev/sdb     # just one
```

`-l` only lists. It changes nothing and it is the command to run first, every time, to confirm which device you actually mean.

---

## 3. A Real-Life Analogy

Dividing an empty warehouse with walls.

You decide where the walls go before anything is stored. Moving them later means emptying the sections first. That is why partitioning is done at the start and rarely revisited.

---

## 4. Editing Partitions

```bash
sudo fdisk /dev/sdb
```

| Key | Does |
|---|---|
| p | Print the current table |
| n | New partition |
| d | Delete a partition |
| t | Change a partition type |
| w | Write changes and exit |
| q | Quit without saving |

Nothing is written until you press `w`. That means you can explore freely and press `q` to walk away with the disk untouched.

> **The one to be certain about**
> 
> Check the device name against lsblk before you start. Running fdisk on /dev/sda when you meant /dev/sdb destroys the partition table of the system disk and there is no confirmation beyond the w you typed yourself.

---

## 5. MBR and GPT

![MBR limited to two terabytes against GPT for modern disks](../images/fdisk/1785568290010-587678346.png)

MBR is the old partition scheme. It cannot address more than 2 TB and allows only four primary partitions.

GPT is the modern replacement with no practical limits. Any disk larger than 2 TB must use it, and any new system should.

```bash
sudo fdisk /dev/sdb    # then press g for a GPT table
sudo parted /dev/sdb mklabel gpt
```

Older versions of `fdisk` could not do GPT at all, which is why a lot of documentation tells you to use `parted`. Current versions handle both.

---

## 6. The Full Sequence

```bash
sudo fdisk /dev/sdb          # create the partition
sudo mkfs.ext4 /dev/sdb1     # put a file system on it
sudo mkdir /mnt/data
sudo mount /dev/sdb1 /mnt/data
```

Four commands from bare disk to usable storage. Each one is a separate layer and skipping any of them produces a confusing error at the next step.

---

## 7. Telling the Kernel

```bash
sudo partprobe /dev/sdb
```

After changing partitions on a disk that is in use, the kernel may still be working from the old table. `partprobe` asks it to reread. If that fails, a reboot is the reliable option.

---

