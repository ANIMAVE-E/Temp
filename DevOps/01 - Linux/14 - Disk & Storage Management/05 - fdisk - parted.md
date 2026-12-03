# fdisk / parted

*Linux › Disk & Storage Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-fdisk-parted

Myra was an infrastructure engineer at a stockbroking firm in Mumbai that ran its own VMware cluster. The compliance team wanted a full PostgreSQL backup every night, about 2.4 TB, so the storage team gave Myra a new 4 TB virtual disk. Myra opened it with `fdisk`, pressed `n` and Enter a few times, then `w`, formatted it with XFS and mounted it at `/backup`. There was a warning on screen, but it scrolled past.

For three nights the backup job failed at about 3:40 AM with *No space left on device*. On the fourth morning Myra ran `df -h /backup` and saw 2.0T, not 4.0T. fdisk had created an old style MBR partition table, which cannot address more than 2 TiB, and the warning had said exactly that. Half the disk was unusable and three nights of backups were missing. This lesson is how Myra learned to use `fdisk` and `parted` properly, and how the disk was fixed.

![Map of this topic. A black header node reads fdisk / parted and points to a dashed box with six parts. Top row: two partition tools and what each one is for, in yellow. Reading the table with fdisk -l and parted print. An fdisk session with g, n, p and w. Bottom row: parted in scripts with mklabel, mkpart and resizepart, in yellow. Myra's 2 TB wall, an MBR on a 4 TB disk. Interview questions, what they really ask, in grey.](../images/linux-fdisk-parted/1796022818726-437258056.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Two Tools for One Job

> 💡 **In one line**
> 
> fdisk and parted are the standard Linux tools for creating, viewing, resizing and deleting partitions on a disk; fdisk is an interactive menu that writes only when you press w, while parted can be scripted and applies each change immediately.

You already know from the Partitions topic that a disk needs a partition table (MBR or GPT) and at least one partition before it gets a file system. fdisk and parted are how you actually write those. Both ship with RHEL, Rocky Linux, Ubuntu, Debian and Amazon Linux, and both handle MBR and GPT today.

- **fdisk:** part of util-linux. A text menu with one letter commands. Safe for learning because nothing touches the disk until you press `w`.
- **parted:** from the GNU project. Works interactively or as a one line command with `-s`, which makes it the usual choice in scripts, cloud init and Ansible.
- **Relatives:** `sfdisk` is fdisk for scripts and table backups, `gdisk` and `sgdisk` are GPT only tools, and `growpart` grows one partition in place.

> Partition tools do not ask twice. Know which disk you are on before you press Enter.

---

## 2. Reading the Partition Table First

Every partition job starts with read only commands. This is the broken disk from Myra's story on a RHEL 9 VM; your numbers will differ.

```bash
lsblk /dev/sdb
sudo fdisk -l /dev/sdb
```

*`lsblk` confirms the disk is the one you think it is. `fdisk -l` lists its table without opening the menu.*

```plaintext
NAME   MAJ:MIN RM SIZE RO TYPE MOUNTPOINTS
sdb      8:16   0   4T  0 disk
└─sdb1   8:17   0   2T  0 part /backup
Disk /dev/sdb: 4 TiB, 4398046511104 bytes, 8589934592 sectors
Disk model: Virtual disk
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disklabel type: dos
Disk identifier: 0x5a3c9e21

Device     Boot Start        End    Sectors Size Id Type
/dev/sdb1        2048 4294967295 4294965248   2T 83 Linux
```

Two lines tell the whole story. `Disklabel type: dos` means MBR. The partition ends at sector 4294967295, which is 2 to the power 32, minus 1, the last sector an MBR entry can describe with 512 byte sectors. That is the 2 TiB wall.

```bash
sudo parted /dev/sdb unit GiB print
```

*The same disk seen by parted. `unit GiB` makes the numbers easy to read.*

```plaintext
Model: VMware Virtual disk (scsi)
Disk /dev/sdb: 4096GiB
Sector size (logical/physical): 512B/512B
Partition Table: msdos
Disk Flags:

Number  Start    End      Size     Type     File system  Flags
 1      0.00GiB  2048GiB  2048GiB  primary  xfs
```

---

## 3. An fdisk Session, Step by Step

fdisk keeps every change in memory. You can experiment, print the result, and quit with `q` if anything looks wrong. Only `w` writes the new table.

![Steps of an fdisk session in two rows. Top row from left to right: open the disk with sudo fdisk /dev/sdb. Press g for a new GPT label, in yellow. Press n for a new partition. An arrow drops to the second row: press p to review, still in memory. Press w to write to the disk, in yellow. Final black node: the kernel rereads the table and /dev/sdb1 appears.](../images/linux-fdisk-parted/1796022819507-902094054.png)

*Every change in fdisk stays in memory until w.*

Here is the session Myra should have run on the empty 4 TB disk. It is trimmed for length, and wording can differ a little between util-linux versions.

```bash
sudo fdisk /dev/sdb
```

```plaintext
Welcome to fdisk (util-linux 2.37.4).
Changes will remain in memory only, until you decide to write them.
Be careful before using the write command.

Device does not contain a recognized partition table.
The size of this disk is 4 TiB (4398046511104 bytes). DOS partition table format cannot be used on drives for volumes larger than 2199023255040 bytes for 512-byte sectors. Use GUID partition table format (GPT).

Command (m for help): g
Created a new GPT disklabel (GUID: 7C1E0B8A-3F2D-4E6B-9A51-0D2C8F4E7B19).

Command (m for help): n
Partition number (1-128, default 1):
First sector (2048-8589934558, default 2048):
Last sector, +/-sectors or +/-size{K,M,G,T,P} (2048-8589934558, default 8589932543):

Created a new partition 1 of type 'Linux filesystem' and of size 4 TiB.

Command (m for help): p
Disklabel type: gpt
Device     Start        End    Sectors Size Type
/dev/sdb1   2048 8589932543 8589930496   4T Linux filesystem

Command (m for help): w
The partition table has been altered.
Calling ioctl() to re-read partition table.
Syncing disks.
```

- **g and o:** `g` creates an empty GPT table, `o` an empty MBR (DOS) table. On an empty disk fdisk starts with DOS unless you press `g`, which is exactly what caught Myra.
- **n:** new partition. Pressing Enter accepts defaults: next number, first aligned sector 2048 (1 MiB in) and the rest of the disk. Type `+100G` for a fixed size.
- **t:** change the type. Recent versions accept aliases like `lvm`, `swap` or `linux`, or `L` to list them all.
- **d:** delete a partition, still only in memory.
- **p, w, q:** print the table, write and exit, or quit without saving anything.

---

## 4. parted: One Line Commands for Scripts

parted does the same work without a menu, which is why it shows up in cloud init, Ansible and runbooks. The big difference: **every parted command is written to disk immediately**. There is no `w` and no undo.

```bash
sudo parted -s /dev/sdb mklabel gpt
sudo parted -s -a optimal /dev/sdb mkpart backups xfs 0% 100%
sudo parted /dev/sdb align-check optimal 1
sudo parted /dev/sdb unit GiB print
```

*`-s` is script mode, so parted never stops to ask a question. `0% 100%` lets parted pick aligned start and end points.*

```plaintext
1 aligned
Model: VMware Virtual disk (scsi)
Disk /dev/sdb: 4096GiB
Sector size (logical/physical): 512B/512B
Partition Table: gpt
Disk Flags:

Number  Start    End      Size     File system  Name     Flags
 1      0.00GiB  4096GiB  4096GiB               backups
```

*Output on Myra's VM after the two writes.*

- **mklabel gpt:** writes a new, empty GPT table. On a disk that already has partitions this makes them all disappear from the table.
- **mkpart backups xfs 0% 100%:** on GPT the first word is a partition name. `xfs` is only a hint stored in the table; it does not format anything.
- **align-check optimal 1:** confirms partition 1 starts on a boundary that suits the storage, usually 1 MiB.
- **resizepart 1 100%:** moves the end of partition 1, used after a virtual disk or cloud volume is grown.
- **rm 1:** deletes partition 1 at once.

> **Note**
> 
> Unlike fdisk, parted interactive mode also writes each command as soon as you press Enter. Treat every parted line as final.

---

## 5. After the Table Is Written

A new table is only useful once the kernel knows about it and a file system sits on the partition.

```bash
sudo partprobe /dev/sdb
lsblk /dev/sdb
sudo mkfs.xfs -L backup /dev/sdb1
sudo mount /dev/sdb1 /backup
df -h /backup
```

*`partprobe` asks the kernel to reread the table. Then format the partition, never the whole disk by mistake, and mount it.*

```plaintext
NAME   MAJ:MIN RM SIZE RO TYPE MOUNTPOINTS
sdb      8:16   0   4T  0 disk
└─sdb1   8:17   0   4T  0 part
Filesystem      Size  Used Avail Use% Mounted on
/dev/sdb1       4.0T   29G  4.0T   1% /backup
```

*XFS uses a little space for its own log and metadata, so Used is not zero on an empty file system.*

If `partprobe` says the device is busy, a partition on that disk is mounted or in use. Unmount it first or, for a disk holding the root file system, use `growpart`, which is built to work on a mounted disk.

#### Two safety habits

```bash
sudo sfdisk -d /dev/sdb | tee sdb-table.txt
sudo wipefs /dev/sdb
```

*`sfdisk -d` saves the partition table as text, and feeding that file back into `sfdisk /dev/sdb` restores it. `wipefs` without `-a` only lists old signatures on the disk.*

---

## 6. Which Tool When

![Decision flow for picking a partition tool. A yellow question asks whether you work by hand or in a script. By hand leads to fdisk, menu driven, writes on w. Script leads to a second yellow question: a new disk or growing one? A new disk leads to parted -s with mklabel and mkpart, shown in black. Growing leads to growpart or resizepart, then grow the file system.](../images/linux-fdisk-parted/1796022820239-24150676.png)

*fdisk for careful manual work, parted or growpart when a script does it.*

| Tool | Style | Writes when | Best for |
|---|---|---|---|
| fdisk | Interactive menu | Only on w | Manual work, learning, quick checks with -l |
| parted | Interactive or -s | Every command, at once | Scripts, cloud init, Ansible, resizepart |
| sfdisk | Text input and output | When the script runs | Backing up and cloning partition tables |
| gdisk / sgdisk | Menu / script, GPT only | gdisk on w, sgdisk at once | GPT repairs, MBR to GPT conversion |
| growpart | One command | At once | Growing the last partition after a volume resize |

---

## 7. Myra's Disk, Fixed Properly

The disk held only half written backups, so Myra could start clean. On a disk with data you would move the data off first or plan an in place conversion with gdisk after a full backup.

1. **Stop the job and unmount:** disabled the backup timer and ran `sudo umount /backup`.
2. **Prove it is the right disk:** `lsblk` and `fdisk -l` showed `sdb` at 4T with the 2T MBR partition, and nothing else on it.
3. **Save the old table:** dumped it to a text file with `sudo sfdisk -d /dev/sdb`, just in case.
4. **Clear old signatures:** `sudo wipefs -a /dev/sdb1` then `sudo wipefs -a /dev/sdb`.
5. **Write GPT and one partition:** `parted -s mklabel gpt` and `mkpart backups xfs 0% 100%`, then `align-check`.
6. **Format, mount and update fstab:** `mkfs.xfs`, a new UUID line in `/etc/fstab`, checked with `findmnt --verify` and `mount -a`.
7. **Run the backup by hand:** the 2.4 TB backup finished at 4:05 AM with 1.6 TB still free.

> 💡 **What changed**
> 
> The disk was the same 4 TB all along. What changed was reading the warning, choosing GPT on purpose, and checking the result with print and df before trusting it with three nights of backups.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: modern fdisk handles GPT fine; press g before creating partitions.
- Reality: fdisk changes stay in memory until w, so q leaves the disk untouched.
- Reality: parted writes each command at once, so there is no undo.
- Reality: the file system word in mkpart is only a hint; mkfs does the formatting.

**❌ Cons**

- Myth: fdisk only does MBR, so you must use parted for big disks.
- Myth: opening a disk in fdisk is dangerous by itself.
- Myth: parted, like fdisk, waits for you to save before touching the disk.
- Myth: mkpart xfs formats the partition as XFS.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| MBR on a disk over 2 TiB | Everything past 2 TiB is unusable | Press g in fdisk or use mklabel gpt |
| Partitioning the wrong disk | The root or data disk is wiped | Check lsblk, size and serial before writing |
| mklabel on a disk with data | All partitions vanish from the table | Back up with sfdisk -d, empty the disk first |
| Formatting /dev/sdb instead of /dev/sdb1 | The partition table is overwritten | Format the partition, then check with lsblk -f |
| Ignoring device busy | Kernel keeps the old table | Unmount first, then partprobe |

---

## 9. Interview Questions on This Topic

Expect these in Linux admin, SRE and DevOps rounds, usually around adding or growing a disk.

| Question | What a strong answer includes |
|---|---|
| fdisk vs parted? | fdisk writes on w and is menu driven; parted writes at once and scripts well |
| Why can't MBR use a 4 TB disk? | 32 bit sector addresses, 2 TiB with 512 byte sectors; use GPT |
| Steps to add a new disk? | lsblk, GPT label, partition, partprobe, mkfs, mount, fstab by UUID |
| How do you grow a partition? | Grow the volume, growpart or resizepart, then resize2fs or xfs_growfs |
| Device busy after writing a table? | Partition in use, unmount, then partprobe or use growpart |

#### A weak answer and a strong one

> I use fdisk to make partitions, then I format them and mount them.

> For a new disk I check lsblk and the size first, then use parted -s with mklabel gpt and mkpart 0% 100%, or fdisk with g, n and w when I am working by hand. fdisk keeps changes in memory until w, while parted writes each command at once. Anything over 2 TiB must be GPT, because MBR stops at 2 TiB with 512 byte sectors. I once fixed a 4 TB backup disk that had been left with an MBR and only showed 2 TB.

The strong answer names both tools, explains when each writes, knows the 2 TiB limit and backs it with a real fix.

---

## 10. Try This Today

Use a loop device so no real disk is at risk. This works on any Ubuntu VM, WSL 2 or free tier instance.

- **Make a fake disk:** `truncate -s 3G ~/lab.img` then `sudo losetup -fP --show ~/lab.img`, which prints a name such as `/dev/loop3`.
- **fdisk practice:** `sudo fdisk /dev/loop3`, press `g`, make a `+1G` partition and a second one for the rest, print with `p`, then quit with `q` and confirm nothing changed.
- **parted practice:** `sudo parted -s /dev/loop3 mklabel gpt mkpart data ext4 0% 100%`, then `sudo parted /dev/loop3 print` and `lsblk /dev/loop3`.
- **Clean up:** `sudo losetup -d /dev/loop3` and delete `~/lab.img`.

---

## 11. Key Takeaways

- fdisk and parted both create, view, resize and delete partitions on MBR and GPT disks.
- fdisk changes stay in memory until w; parted writes every command immediately.
- Disks larger than 2 TiB need GPT; in fdisk press g, in parted use mklabel gpt.
- Read first with lsblk, fdisk -l and parted print, and save the table with sfdisk -d before risky changes.
- After writing, run partprobe, format the partition and mount it by UUID.
- Next up is **File Systems (ext4, xfs)**, which explains what mkfs actually builds on a partition and how to pick between ext4 and xfs.
