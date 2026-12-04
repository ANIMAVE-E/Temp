# parted

*Linux › 9: Disk Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/parted

`parted` does the same job as `fdisk` with a different interface. It handles large disks well and it can be scripted.

---

## 1. Two Ways to Run It

```bash
sudo parted /dev/sdb                       # interactive
sudo parted /dev/sdb print                 # one command and exit
sudo parted -s /dev/sdb mklabel gpt        # scripted, no prompts
```

The scripted form is what makes it useful in automation. `fdisk` expects keystrokes and driving it from a script means feeding it characters, which is fragile.

---

## 2. Creating a Partition

```bash
sudo parted -s /dev/sdb mklabel gpt
sudo parted -s /dev/sdb mkpart primary ext4 0% 100%
sudo mkfs.ext4 /dev/sdb1
```

Using `0%` and `100%` rather than exact sizes lets `parted` align the partition properly for the underlying hardware.

Misaligned partitions are a real and invisible performance problem on SSDs. Every write crosses a boundary and turns into two operations.

---

## 3. A Real-Life Analogy

Two tools for cutting a sheet of material.

One is a hand tool you guide yourself. The other takes measurements and does the cut. For one job either is fine. For a hundred identical jobs you want the one that takes instructions.

---

## 4. Reading the Output

```bash
sudo parted /dev/sdb print
Number  Start   End     Size    File system  Name     Flags
 1      1049kB  512MB   511MB   fat32        boot     boot, esp
 2      512MB   1000GB  999GB   ext4         root
```

Sizes are shown in decimal by default. `fdisk` shows binary sizes, which is why the same disk appears to be a different size in the two tools. Neither is wrong.

---

## 5. Resizing

![Resizing a partition then growing the file system inside it](../images/parted/1785568483580-287952693.png)

```bash
sudo parted /dev/sdb resizepart 1 100%
sudo resize2fs /dev/sdb1
```

Two steps and both are needed. `parted` changes the partition boundary. `resize2fs` grows the file system inside it to use the new space.

Doing only the first leaves a bigger partition with the same small file system, and `df` shows no change. This confuses people expanding a cloud volume.

> **Growing is safe shrinking is not**
> 
> Growing a mounted ext4 file system works fine. Shrinking requires unmounting and carries real risk of data loss. Back up before you shrink anything.

---

## 6. parted or fdisk

|  | fdisk | parted |
|---|---|---|
| Interface | Interactive keys | Commands also scriptable |
| Writes changes | Only on w | Immediately on some operations |
| Resize | No | Yes |
| Scripting | Awkward | Built in |

The second row deserves attention. `parted` applies some changes as soon as you enter them. There is no quit without saving to fall back on, so be certain before you type.

---

