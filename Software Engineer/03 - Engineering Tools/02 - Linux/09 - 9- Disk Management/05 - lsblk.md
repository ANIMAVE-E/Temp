# lsblk

*Linux › 9: Disk Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/lsblk

`lsblk` lists block devices as a tree. It is the friendliest way to see what storage a machine actually has.

---

## 1. The Whole Picture

![A disk and its partitions shown as a tree](../images/lsblk/1785568290010-60656007.png)

```bash
lsblk
NAME   MAJ:MIN RM   SIZE RO TYPE MOUNTPOINTS
sda      8:0    0 465.8G  0 disk
├─sda1   8:1    0   512M  0 part /boot/efi
├─sda2   8:2    0 464.3G  0 part /
└─sda3   8:3    0     1G  0 part [SWAP]
sdb      8:16   1  14.6G  0 disk
└─sdb1   8:17   1  14.6G  0 part /media/usb
```

Disks at the top level and partitions indented underneath. Mount points on the right. One command and you understand the machine's storage.

---

## 2. Why It Beats fdisk -l

`fdisk -l` needs root and prints a wall of text. `lsblk` runs as any user and draws the relationships.

It also shows what is mounted where, which `fdisk` does not know about at all.

---

## 3. A Real-Life Analogy

A floor plan against a list of room dimensions.

The list is accurate and you still have to build the layout in your head. The plan shows you which rooms are inside which, immediately.

---

## 4. Choosing Columns

```bash
lsblk -f                          # file systems, labels and UUIDs
lsblk -o NAME,SIZE,TYPE,MOUNTPOINT
lsblk -o NAME,SIZE,FSTYPE,UUID
```

`-f` is the form you want before mounting something. It tells you whether a partition even has a file system and what type it is.

---

## 5. Identifying a New Disk

```bash
lsblk        # before plugging it in
# plug in the USB stick
lsblk        # the new device is the one that appeared
```

This is the safe way to find a device name. Guessing that a USB stick is `/dev/sdb` and being wrong means formatting something else.

The `RM` column marks removable devices with a 1, which is another good hint.

---

## 6. Reading the Type Column

| TYPE | Means |
|---|---|
| disk | A whole physical device |
| part | A partition on one |
| lvm | A logical volume |
| crypt | An encrypted volume |
| rom | An optical drive |

On a server with LVM you will see logical volumes nested under partitions. The tree makes that structure obvious, which is worth a lot when you are trying to work out where the space actually lives.

---

