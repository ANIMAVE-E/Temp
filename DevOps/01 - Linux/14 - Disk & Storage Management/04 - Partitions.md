# Partitions

*Linux › Disk & Storage Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-partitions

Saanvi was six months into a DevOps role at a logistics startup in Pune. The reporting server, a single EC2 instance running PostgreSQL, had a 50 GB root disk, and the database was growing by about 2 GB every day. On a Monday morning a CloudWatch alarm fired at 92% disk usage. The team lead attached a new 200 GB gp3 EBS volume from the AWS console and sent one line on Slack: "New disk is on the box, move the Postgres data there before Thursday."

Saanvi ran `df -h` and the 200 GB disk was nowhere. For almost an hour Saanvi assumed the attach had failed and kept detaching and reattaching it. Then Imran, a senior engineer, walked past and typed `lsblk`. There it was: `nvme1n1`, 200G, with nothing under it. "The disk is fine," Imran said. "It is just raw. No partition table, no partition, no file system. Linux cannot store a single file on it yet."

Worse, Saanvi had `sudo mkfs.ext4 /dev/nvme0n1` half typed, because the console called the volume `/dev/sdf` and the server names looked nothing like that. One Enter key would have wiped the production root disk.

![Map of this topic. At the top is a black header node, Partitions. Below it, inside a dashed box, are six parts. What a partition is, a named slice of a disk, in yellow. Inspect the disk with lsblk, blkid and fdisk -l, in yellow. MBR vs GPT, tables, limits and backups. Saanvi's new disk, 200 GB done properly. Device names such as sda1, nvme0n1p1 and vda1. And interview questions, what they really ask, in grey.](../images/linux-partitions/1796022020342-460997528.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Partition Actually Is

> 💡 **In one line**
> 
> A partition is a fixed range of sectors on a disk that the partition table gives a number, a type and a size, so the operating system can treat that range as its own separate block device and put a file system, swap or LVM on it.

A new disk, physical or cloud, is just a long row of numbered sectors, usually 512 bytes each. Before Linux can store files on it, three things happen in order:

- **Partition table:** a small map written at the start of the disk that lists which sector ranges belong to which partition.
- **Partitions:** the ranges themselves. Each one shows up as a new device, for example `/dev/nvme1n1p1`.
- **File system:** ext4 or xfs written inside a partition, which is what finally lets you create files and folders.

> df only shows mounted file systems. A disk with no partition and no file system is invisible to df, but lsblk always shows it.

---

## 2. How Linux Names Disks and Partitions

Every disk gets a device file under `/dev`, and every partition gets the disk name plus a number. The style depends on the controller.

| Where you see it | Whole disk | First partition | Why it looks like this |
|---|---|---|---|
| SATA, SAS, USB, many VMs | /dev/sda | /dev/sda1 | SCSI style naming: sda, sdb, sdc |
| NVMe drives and AWS Nitro instances | /dev/nvme0n1 | /dev/nvme0n1p1 | The name ends in a digit, so a p is added before the partition number |
| KVM virtio disks, many VPS providers | /dev/vda | /dev/vda1 | virtio block driver |
| Older Xen based EC2 instances | /dev/xvda | /dev/xvda1 | Xen virtual block device |

On Nitro EC2 instances the console name, such as `/dev/sdf`, is only a hint. The server sees NVMe devices whose order is not guaranteed, so match a volume by its ID under `/dev/disk/by-id`.

```bash
ls -l /dev/disk/by-id/*vol0a1b2c3d*
```

*Each EBS volume appears with its volume ID (without the dash) in the link name.*

```plaintext
lrwxrwxrwx 1 root root 13 Nov 30 10:12 /dev/disk/by-id/nvme-Amazon_Elastic_Block_Store_vol0a1b2c3d4e5f67890 -> ../../nvme1n1
```

---

## 3. MBR vs GPT: The Two Partition Tables

**MBR** (Master Boot Record, called msdos or dos in Linux tools) comes from the early IBM PC days. **GPT** (GUID Partition Table) is part of the UEFI standard and the default on modern servers and cloud images.

|  | MBR (msdos) | GPT |
|---|---|---|
| Where the table lives | Only the first 512 byte sector | Sector 1 onwards, plus a full backup at the end of the disk |
| Largest disk it can address | 2 TiB with 512 byte sectors | Far beyond any disk you will see (64 bit sector numbers) |
| Number of partitions | 4 primary, or 3 primary plus an extended one holding logical partitions | 128 by default in Linux tools |
| Corruption check | None | CRC32 checksums on the header and the entry list |
| Partition identity | A one byte type code such as 83 or 82 | A type GUID, a unique partition GUID and an optional name |
| Typical use today | Old servers, some small VMs and USB sticks | Every new server, cloud image and disk over 2 TiB |

![Layout of a GPT disk in two rows. Top row from left to right: the protective MBR in sector 0. The GPT header in sector 1 with a checksum, in yellow. The partition entries, 128 slots, in yellow. An arrow leads to the bottom row: your partitions, p1, p2 and so on. Then the backup entries near the end of the disk. Then the backup header in the last sector, in black.](../images/linux-partitions/1796022021202-83710832.png)

*GPT keeps a second copy of its table at the end of the disk, which MBR never had.*

The protective MBR in sector 0 shows old tools one partition of type `ee` covering the disk, so they do not treat it as empty.

---

## 4. Looking at Partitions on a Real Server

These commands only read, so they are safe on production. Outputs are from an Ubuntu 24.04 EC2 instance; your numbers will differ.

#### lsblk: the tree of disks and partitions

```bash
lsblk
```

*Lists every block device as a tree. TYPE disk is a whole disk, TYPE part is a partition.*

```plaintext
NAME         MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
loop0          7:0    0 26.3M  1 loop /snap/amazon-ssm-agent/9881
nvme0n1      259:0    0   50G  0 disk 
├─nvme0n1p1  259:1    0   49G  0 part /
├─nvme0n1p14 259:2    0    4M  0 part 
├─nvme0n1p15 259:3    0  106M  0 part /boot/efi
└─nvme0n1p16 259:4    0  913M  0 part /boot
nvme1n1      259:5    0  200G  0 disk 
```

The root disk `nvme0n1` has four partitions: root, a tiny BIOS boot partition, the EFI partition and `/boot`. The new disk `nvme1n1` has no children, so no partitions yet.

#### lsblk -f and blkid: what is inside each partition

```bash
lsblk -f /dev/nvme0n1
sudo blkid /dev/nvme0n1p1
```

*`-f` adds file system type, label and UUID. `blkid` prints the same identity data for one device.*

```plaintext
NAME         FSTYPE FSVER LABEL           UUID                                 FSAVAIL FSUSE% MOUNTPOINTS
nvme0n1                                                                                    
├─nvme0n1p1  ext4   1.0   cloudimg-rootfs 8a2f4c1e-6d3b-4f8a-9e21-7c5d0b3a9f14    3.9G    92% /
├─nvme0n1p14                                                                               
├─nvme0n1p15 vfat   FAT32 UEFI            6C1E-2B7A                             98.2M     6% /boot/efi
└─nvme0n1p16 ext4   1.0   BOOT            1d7e9b42-3a5c-4e60-8f19-2b6a4c8d0e57  746.1M    11% /boot
/dev/nvme0n1p1: LABEL="cloudimg-rootfs" UUID="8a2f4c1e-6d3b-4f8a-9e21-7c5d0b3a9f14" BLOCK_SIZE="4096" TYPE="ext4" PARTUUID="c41b8e2d-5f07-4a93-b6e1-0d9f2a7c3e58"
```

The **UUID** belongs to the file system and changes if you reformat. The **PARTUUID** belongs to the GPT entry.

#### fdisk -l: the partition table itself

```bash
sudo fdisk -l /dev/nvme1n1
```

*Run after partitioning the new disk. It shows the table type, sector size and exact start and end sectors.*

```plaintext
Disk /dev/nvme1n1: 200 GiB, 214748364800 bytes, 419430400 sectors
Disk model: Amazon Elastic Block Store
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 4096 bytes / 4096 bytes
Disklabel type: gpt
Disk identifier: 6B1D3E2A-0F4C-4F7B-9C8E-2D5A7B913C40

Device         Start       End   Sectors  Size Type
/dev/nvme1n1p1  2048 419428351 419426304  200G Linux filesystem
```

The partition starts at sector 2048, exactly 1 MiB in. Tools align to 1 MiB so partitions line up with the 4 KiB blocks SSDs and cloud volumes use.

---

## 5. Partition Types and Common Layouts

Every partition carries a type. Linux does not enforce it, but installers, boot loaders and LVM rely on it.

| Purpose | fdisk name on GPT | MBR code | parted flag |
|---|---|---|---|
| Normal Linux data or root | Linux filesystem | 83 | none needed |
| Swap space | Linux swap | 82 | swap |
| LVM physical volume | Linux LVM | 8e | lvm |
| UEFI boot files | EFI System | ef | esp |
| GRUB on a BIOS machine with GPT | BIOS boot | not used | bios_grub |

Why split a disk at all? Separate partitions for `/var` or `/home` stop a runaway log from filling the root file system. In the cloud the usual pattern is simpler: keep the image layout on the root volume and give each kind of data its own volume.

> **Note**
> 
> You can put a file system straight on a whole disk with no partition. It works, but other tools then see an unpartitioned disk and may offer to initialise it. One GPT partition is the safer default.

---

## 6. From Raw Disk to Usable Space

Here is the full path a new disk takes. The tools get their own lesson next, so treat this as a preview.

![Flow from a raw disk to usable storage in two rows. Top row from left to right: the raw disk, where lsblk shows nvme1n1. Then the partition table, created with parted mklabel gpt, in yellow. Then the partition, nvme1n1p1 of 200 GB, in yellow. An arrow leads to the bottom row: the file system, mkfs.ext4 on the partition. Then mount at /var/lib/postgresql. Then the final step in black, an fstab entry by UUID that survives every reboot.](../images/linux-partitions/1796022021825-944284388.png)

*Partition first, then file system, then mount. Skipping a step is why the disk stays invisible.*

```bash
sudo parted -s /dev/nvme1n1 mklabel gpt
sudo parted -s -a optimal /dev/nvme1n1 mkpart pgdata ext4 0% 100%
sudo partprobe /dev/nvme1n1
lsblk /dev/nvme1n1
```

*`mklabel gpt` writes an empty GPT table. `mkpart` creates one partition named pgdata across the whole disk. `partprobe` asks the kernel to reread the table.*

```plaintext
NAME        MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
nvme1n1     259:5    0  200G  0 disk 
└─nvme1n1p1 259:6    0  200G  0 part 
```

The `ext4` word in `mkpart` is only a hint in the table. It does not format anything; `mkfs.ext4` does that later.

#### Growing a partition when a cloud volume gets bigger

More often you simply grow the EBS volume, say from 50 GB to 80 GB. The partition and file system do not follow, so you extend them yourself, online.

```bash
sudo growpart /dev/nvme0n1 1
sudo resize2fs /dev/nvme0n1p1
```

*`growpart` takes the disk and the partition number as two separate arguments. Use `xfs_growfs -d /` instead of `resize2fs` if the root is xfs.*

```plaintext
CHANGED: partition=1 start=2097152 old: size=102760415 end=104857567 new: size=165674975 end=167772127
```

> 💡 **Order matters**
> 
> Volume first, partition second, file system last. The console only grows the outer box. growpart moves the partition end, and resize2fs or xfs_growfs stretches the file system. Skip a step and df shows the old size.

---

## 7. Saanvi's Disk, Done Properly

With Imran watching, Saanvi did it again from the start. The whole thing took about 25 minutes, most of it copying 46 GB of data.

1. **Identify the right disk:** `lsblk` and `/dev/disk/by-id` confirmed `nvme1n1` was the new volume.
2. **Create the table:** one GPT label and one aligned partition named pgdata covering the disk.
3. **Format the partition, not the disk:** `sudo mkfs.ext4 -L pgdata /dev/nvme1n1p1`.
4. **Copy the data:** stop PostgreSQL, mount the partition on a temporary path and copy with `rsync -aHAX`.
5. **Mount it for real:** at `/var/lib/postgresql`, with an fstab line using the UUID and `nofail`.
6. **Verify:** `sudo mount -a` returned no errors, `df -h` showed the 200 GB file system, and PostgreSQL started cleanly.

```plaintext
UUID=3f1c2a9e-7b4d-4c61-9a0e-5d2f8b6c1e73  /var/lib/postgresql  ext4  defaults,nofail  0  2
```

*The /etc/fstab line. A UUID never changes when NVMe numbering does.*

The root disk dropped from 92% to 12%, with room for months of growth, and Saanvi wrote a runbook that starts with `lsblk`, never `mkfs`.

---

## 8. Common Myths

**✅ Pros**

- Reality: a new disk only appears in df after it is partitioned, formatted and mounted.
- Reality: GPT is the modern default and the only choice for disks above 2 TiB.
- Reality: partitions can be grown online in the cloud with growpart and a file system resize.
- Reality: device names like nvme1n1 can change order, so fstab should use UUIDs.

**❌ Cons**

- Myth: if df does not show a new disk, the attach must have failed.
- Myth: MBR and GPT are the same thing with different names.
- Myth: growing a partition always needs a reboot and downtime.
- Myth: the device name you choose in the AWS console is what the server uses.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running mkfs on the wrong device | The root or data disk is wiped in seconds | Check lsblk and /dev/disk/by-id before any write |
| Formatting /dev/nvme1n1 when you meant nvme1n1p1 | The partition table is overwritten by the file system | Format the partition device, ending in p1 |
| Using /dev/nvme1n1p1 in fstab | After a reboot names can swap and the wrong disk mounts | Use UUID= or LABEL= in fstab |
| Using MBR on a 4 TB disk | Only the first 2 TiB is usable | Create a GPT label |
| Running growpart /dev/nvme0n1p1 | growpart errors out because it expects disk and number | Run growpart /dev/nvme0n1 1 |
| Resizing the volume and stopping there | df still shows the old size | Grow the partition, then the file system |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a partition? | A sector range defined in the partition table, exposed as its own block device |
| MBR vs GPT? | 2 TiB and 4 primary limits on MBR; GPT has 128 entries, backup table and checksums |
| You attached a disk but df does not show it. Why? | It is raw; check lsblk, then partition, format and mount it |
| Why use UUIDs in fstab? | Device names can change order across reboots, UUIDs do not |
| How do you grow a root partition on EC2? | Modify the volume, growpart disk number, then resize2fs or xfs_growfs |

#### A weak answer and a strong one

> A partition is a part of the hard disk. We use fdisk to make partitions and then we can use them.

> A partition is a range of sectors recorded in the partition table, and the kernel exposes it as its own device like nvme1n1p1. On new servers I use GPT, because MBR stops at 2 TiB and four primary partitions, and GPT keeps a backup table with checksums. When I add an EBS volume I confirm it with lsblk and the volume ID, create one aligned GPT partition, format it, and mount it by UUID in fstab with nofail.

The strong answer defines the term, gives real limits and ends with a safe procedure the interviewer can probe.

---

## 11. Try This Today

Practise with zero risk using a file as a fake disk, on a Linux VM, Multipass, WSL or a free tier Ubuntu instance.

```bash
#!/usr/bin/env bash
set -euo pipefail
truncate -s 1G "$HOME/lab-disk.img"
LOOP=$(sudo losetup --find --show --partscan "$HOME/lab-disk.img")
sudo parted -s "$LOOP" mklabel gpt mkpart data ext4 1MiB 600MiB mkpart spare 600MiB 100%
lsblk "$LOOP"
sudo fdisk -l "$LOOP"
sudo losetup -d "$LOOP"
rm "$HOME/lab-disk.img"
```

*Creates a 1 GB file, attaches it as a loop disk, makes two GPT partitions, prints them and cleans up.*

- **Look for:** two children under the loop device in `lsblk`, and `Disklabel type: gpt` in `fdisk -l`.
- **Then try:** changing `mklabel gpt` to `mklabel msdos` and compare the fdisk output.

---

## 12. Key Takeaways

- A partition is a sector range listed in the partition table and exposed as its own device such as nvme1n1p1.
- A new disk is invisible to df until it has a partition, a file system and a mount point; lsblk always shows it.
- GPT is the modern default with 128 entries, checksums and a backup table; MBR stops at 2 TiB and four primary partitions.
- NVMe and SCSI style names differ, and their order can change, so match disks by ID and mount by UUID.
- To grow a cloud disk: resize the volume, run growpart, then resize2fs or xfs_growfs.
- Next up is **fdisk / parted**, which shows how to create, delete and resize partitions step by step with the two most used tools.
