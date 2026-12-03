# File Systems (ext4, xfs)

*Linux › Disk & Storage Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-file-systems-ext4-xfs

Ayaan ran infrastructure for an edtech startup in Pune with about 2.4 lakh students. Every practice question had a diagram, and every diagram had three thumbnail sizes, all stored as small files on a 200 GB EBS volume mounted at `/data` on an Ubuntu 24.04 server. Nobody had thought about that volume for a year. It just worked.

Then, at 9:40 PM on the night before a mock exam, teachers started reporting that question uploads were failing. The media service log said `No space left on device`. Ayaan ran `df -h /data` and it showed only 38% used, with 115 GB free. For 50 minutes Ayaan restarted services and even rebooted the server while 1,200 students waited. Nothing helped, because the disk was not full of bytes. It had run out of something else, and the reason was a choice made the day someone typed `mkfs.ext4`.

![Map of this topic. A black header node reads File Systems (ext4, xfs) and points to a dashed box with six parts. Top row: what a file system is, order on a raw disk, in yellow. Inside one, the superblock, inodes and journal. ext4 vs xfs, create, mount and fstab. Bottom row: inspect and repair with df -i, tune2fs and xfs_repair, in yellow. Grow without downtime with resize2fs and xfs_growfs. Interview questions, what they really ask, in grey.](../images/linux-file-systems-ext4-xfs/1796022758311-58042079.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a File System Actually Is

> 💡 **In one line**
> 
> A file system is the structure written onto a disk or partition that turns raw numbered blocks into named files and folders, tracking where each file's bytes live, who owns them and how big they are.

A new EBS volume is just a long row of empty blocks. The kernel can read block 81,920, but has no idea it belongs to `q1042.webp`. A file system adds that meaning. You create one with a `mkfs` command, which writes the starting structures, and then you `mount` it on a folder so programs can use it.

On servers two file systems dominate. **ext4** is the default on Ubuntu and Debian. **XFS** is the default on RHEL since version 7, and on Rocky Linux, AlmaLinux and Amazon Linux 2023.

---

## 2. Inside a File System

ext4 and XFS store data differently, but they share the same core ideas.

- **Superblock:** the header of the file system: size, block size, inode count and state. ext4 keeps backup copies in case the first is damaged.
- **Inode:** a small record for each file or folder holding the owner, permissions, size, timestamps and the location of its data. It does not hold the file name.
- **Directory entry:** a name pointing to an inode number. A folder is really a list of these entries.
- **Data blocks:** the actual bytes, usually in 4 KB blocks. Modern file systems track them as *extents*, ranges like "blocks 81,920 to 82,175", instead of listing every block.
- **Journal:** a log where changes to metadata are written first. After a crash or power cut the file system replays the journal instead of scanning the whole disk.

![How a file is found. An app opens the path /data/thumbs/q1042.webp. The directory entry maps that name to inode 5521. Inode 5521, highlighted in yellow, holds the owner, mode, size and extents. The inode points to the data blocks, the actual bytes on disk, shown in black. A yellow journal node with a dotted arrow into the inode shows that metadata changes are logged in the journal first.](../images/linux-file-systems-ext4-xfs/1796022759262-712213997.png)

*A name leads to an inode, and the inode leads to the bytes. The journal protects the metadata along the way.*

Here is the key fact behind Ayaan's outage. **ext4 creates a fixed number of inodes when you run mkfs**, by default one for every 16 KB of space. A 200 GB volume gets about 13.1 million inodes, and that number never grows. One inode is used by every file, however tiny. Thirteen million 5 KB thumbnails use only 70 GB of space but every single inode. **XFS allocates inodes dynamically** as files are created, up to a percentage of the space, so it almost never hits this wall.

---

## 3. ext4 vs XFS Side by Side

|  | ext4 | XFS |
|---|---|---|
| Default on | Ubuntu, Debian | RHEL, Rocky, AlmaLinux, Amazon Linux 2023 |
| Inodes | Fixed count set at mkfs time | Created on demand, capped by imaxpct |
| Grow while mounted | Yes, resize2fs | Yes, xfs_growfs |
| Shrink | Yes, but only unmounted | Not possible, recreate and copy instead |
| Best at | General purpose, root disks, many small to medium files | Large files, big volumes, many parallel writers |
| Check and repair | e2fsck (fsck.ext4) | xfs_repair |
| Tune settings | tune2fs | xfs_admin |
| Show details | tune2fs -l, dumpe2fs | xfs_info |
| Reserved space | 5% for root by default | No root reserve |

XFS splits the disk into *allocation groups* written in parallel, so databases and video pipelines often prefer it. ext4 is simpler, very mature and can be shrunk. Neither is "better" in general. The workload decides.

---

## 4. Creating and Mounting a File System

Ayaan's fix started with a fresh 300 GB gp3 volume attached to the same EC2 instance. The outputs below are from that Ubuntu 24.04 server; your device names and numbers will differ.

#### Find the new disk

```bash
lsblk -o NAME,SIZE,FSTYPE,MOUNTPOINTS
```

*On Nitro based EC2 instances, EBS volumes appear as NVMe devices like nvme1n1.*

```plaintext
NAME          SIZE FSTYPE MOUNTPOINTS
nvme0n1        30G
├─nvme0n1p1    29G ext4   /
├─nvme0n1p14    4M
├─nvme0n1p15  106M vfat   /boot/efi
└─nvme0n1p16  913M ext4   /boot
nvme1n1       200G ext4   /data
nvme2n1       300G
```

`nvme2n1` has no FSTYPE, so it is empty. Always check this before mkfs, which destroys whatever is on the device.

#### Create the file system

```bash
sudo mkfs.xfs -L media /dev/nvme2n1
```

*`-L` sets a label of up to 12 characters. For ext4 the same idea is `sudo mkfs.ext4 -L media /dev/nvme2n1`.*

```plaintext
meta-data=/dev/nvme2n1           isize=512    agcount=4, agsize=19660800 blks
         =                       sectsz=512   attr=2, projid32bit=1
         =                       crc=1        finobt=1, sparse=1, rmapbt=1
         =                       reflink=1    bigtime=1 inobtcount=1
data     =                       bsize=4096   blocks=78643200, imaxpct=25
naming   =version 2              bsize=4096   ascii-ci=0, ftype=1
log      =internal log           bsize=4096   blocks=38400, version=2
```

*Trimmed output. agcount=4 means four allocation groups, and imaxpct=25 means inodes may use up to 25% of the space.*

If you must stay on ext4 for lots of tiny files, give it more inodes up front: `sudo mkfs.ext4 -i 4096 /dev/nvme2n1` creates one inode per 4 KB instead of per 16 KB, four times as many.

#### Mount it and make it permanent

```bash
sudo blkid /dev/nvme2n1
sudo mkdir -p /mnt/newdata
sudo mount /dev/nvme2n1 /mnt/newdata
df -Th /mnt/newdata
```

*`blkid` prints the UUID. `df -T` adds a Type column.*

```plaintext
/dev/nvme2n1: LABEL="media" UUID="9b2e7c1a-4d3f-4a8e-b6c2-1f0e5d7a3c21" BLOCK_SIZE="512" TYPE="xfs"
Filesystem     Type  Size  Used Avail Use% Mounted on
/dev/nvme2n1   xfs   300G  2.2G  298G   1% /mnt/newdata
```

A manual mount disappears on reboot. To keep it, add a line to `/etc/fstab`, always by UUID, because NVMe device names can change between boots.

```plaintext
UUID=9b2e7c1a-4d3f-4a8e-b6c2-1f0e5d7a3c21  /data  xfs  defaults,noatime,nofail  0  0
```

*The fields are: device, mount point, type, options, dump and fsck order. `nofail` lets the server still boot if the volume is missing. XFS uses 0 for the last field; an ext4 data disk normally uses 2.*

```bash
sudo findmnt --verify
sudo systemctl daemon-reload
sudo mount -a
```

*`findmnt --verify` checks fstab for mistakes before a reboot can expose them. On systemd systems, run daemon-reload after editing fstab.*

---

## 5. Inspecting and Repairing

#### Space and inodes

This is the command that would have ended Ayaan's outage in ten seconds.

```bash
df -h /data
df -i /data
```

*`df -h` shows bytes. `df -i` shows inodes.*

```plaintext
Filesystem      Size  Used Avail Use% Mounted on
/dev/nvme1n1    196G   71G  115G  38% /data
Filesystem       Inodes    IUsed IFree IUse% Mounted on
/dev/nvme1n1   13107200 13107200     0  100% /data
```

*From the old ext4 volume during the incident: plenty of bytes, zero inodes.*

#### ext4 details

```bash
sudo tune2fs -l /dev/nvme1n1 | grep -E 'Inode count|Reserved block count|Free inodes|Block size'
```

*`tune2fs -l` prints the superblock. grep keeps the lines that matter here.*

```plaintext
Inode count:              13107200
Reserved block count:     2621440
Free inodes:              0
Block size:               4096
```

The reserved count is 5% of the blocks, kept for root so the system can still recover when users fill the disk. Data volumes often lower it with `sudo tune2fs -m 1 /dev/nvme1n1`. The inode count, however, cannot be changed after creation.

#### XFS details

```bash
xfs_info /data
```

*Works on a mounted XFS file system and prints the same layout as mkfs.xfs.*

#### Checking for corruption

After a crash the journal usually fixes things at mount time. If the kernel log shows file system errors, check it while **unmounted**; repairing a mounted file system can make things worse.

```bash
sudo umount /data
sudo e2fsck -f /dev/nvme1n1
sudo xfs_repair -n /dev/nvme2n1
```

*`e2fsck -f` forces a full ext4 check. `xfs_repair -n` only reports problems on XFS; drop `-n` to actually repair.*

---

## 6. Growing a File System Without Downtime

On the cloud, disks grow often. Both ext4 and XFS can grow while mounted and in use, which is why resizing an EBS volume needs no downtime.

![Two rows showing how to grow a disk on AWS. Top row from left to right: resize the volume in the console or CLI. Run lsblk, which sees the new size. Run growpart, only needed if the disk is partitioned. An arrow drops to the second row: grow the file system with resize2fs or xfs_growfs, highlighted in yellow. Final black node: verify, df -h shows the new size.](../images/linux-file-systems-ext4-xfs/1796022760137-914693513.png)

*Three layers grow in order: the volume, the partition if there is one, then the file system.*

```bash
aws ec2 modify-volume --volume-id vol-0a1b2c3d4e5f67890 --size 500
lsblk /dev/nvme2n1
sudo xfs_growfs /data
```

*Ayaan's data volume has no partition, so the file system grows straight after the volume does.*

A root disk usually has a partition, so it needs one more step. `growpart` comes from the `cloud-guest-utils` package on Ubuntu and `cloud-utils-growpart` on RHEL and Amazon Linux.

```bash
sudo growpart /dev/nvme0n1 1
sudo resize2fs /dev/nvme0n1p1
```

*For an ext4 root on partition 1. On an XFS root, run `sudo xfs_growfs -d /` instead of resize2fs.*

```plaintext
CHANGED: partition=1 start=2099200 old: size=60815327 end=62914526 new: size=102758367 end=104857566
resize2fs 1.47.0 (5-Feb-2023)
Filesystem at /dev/nvme0n1p1 is mounted on /; on-line resizing required
old_desc_blocks = 4, new_desc_blocks = 7
The filesystem on /dev/nvme0n1p1 is now 12844795 (4k) blocks long.
```

*From growing a 30 GB Ubuntu root volume to 50 GB.*

> **Note**
> 
> Plan XFS sizes with care. You can grow XFS any time, but you can never shrink it. Making a volume smaller means creating a new one and copying the data across.

---

## 7. Ayaan's Incident, Replayed Properly

The next evening the team moved the thumbnails to the new XFS volume in a 10 minute window.

1. **Confirm the cause:** `df -i /data` shows 100% IUse% while `df -h` shows plenty of space.
2. **Unblock users now:** delete 4 lakh orphaned thumbnails from a failed import, freeing enough inodes to get through the exam.
3. **Build the new home:** attach a 300 GB gp3 volume and run `mkfs.xfs`, which has no fixed inode count.
4. **Copy while live:** a first rsync runs with the service still up, so the short window only copies what changed.
5. **Switch over:** stop the service, run a final rsync, mount the new volume on `/data` by UUID in fstab and start the service.
6. **Watch it:** add an alert on inode usage above 80%, next to the usual disk space alert.

```bash
#!/usr/bin/env bash
set -euo pipefail

NEW_DEV=/dev/nvme2n1
STAGE=/mnt/newdata

sudo rsync -aHAX --info=progress2 /data/ "$STAGE"/

sudo systemctl stop media-api
sudo rsync -aHAX --delete /data/ "$STAGE"/
sudo umount "$STAGE"
sudo umount /data

UUID=$(sudo blkid -s UUID -o value "$NEW_DEV")
sudo sed -i "s|^UUID=.* /data .*|UUID=$UUID  /data  xfs  defaults,noatime,nofail  0  0|" /etc/fstab
sudo systemctl daemon-reload
sudo mount -a
sudo systemctl start media-api
df -h /data
```

*migrate-data.sh: the copy and switch over Ayaan ran once the new volume was mounted on /mnt/newdata, checked with shellcheck first.*

```bash
df -i /data
```

```plaintext
Filesystem       Inodes    IUsed     IFree IUse% Mounted on
/dev/nvme2n1  157286400 13107305 144179095    9% /data
```

*After the move: the same 13.1 million files now use 9% of the inodes XFS can create.*

> 💡 **What changed**
> 
> The data, the server and the application stayed the same. What changed was matching the file system to the workload: millions of tiny files need an inode budget, and XFS hands inodes out as they are needed instead of fixing the count on day one.

---

## 8. Common Myths

**✅ Pros**

- Reality: a disk can be full of inodes with half its space free, so check df -i as well.
- Reality: XFS grows online easily, but it can never be shrunk.
- Reality: ext4 and XFS are both stable and fast; the workload decides which fits.
- Reality: the journal protects metadata, but it is not a backup of your data.

**❌ Cons**

- Myth: if df -h shows free space, the disk cannot be full.
- Myth: any Linux file system can be resized in both directions.
- Myth: one file system is always the fastest choice.
- Myth: journaling means you never lose data after a crash.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running mkfs on the wrong device | An existing file system is wiped in a second | Check lsblk FSTYPE and MOUNTPOINTS first |
| Using /dev/nvme1n1 in fstab | Device names change and the mount fails after reboot | Mount by UUID or LABEL |
| No nofail on a data disk | A detached volume stops the server from booting | Add nofail and test with findmnt --verify |
| Repairing a mounted file system | Repairs can corrupt it further | Unmount first, or boot a rescue instance |
| Default ext4 for millions of tiny files | Inodes run out long before space does | Use XFS or mkfs.ext4 -i with a smaller ratio |

---

## 10. Interview Questions on This Topic

Storage questions often come as a troubleshooting scenario.

| Question | What a strong answer includes |
|---|---|
| Disk shows free space but writes fail. Why? | Inode exhaustion, df -i, fixed inode count in ext4 |
| ext4 or XFS for a database volume? | XFS for large files and parallel IO, RHEL default, cannot shrink |
| How do you grow a root volume on EC2? | Modify the volume, growpart, then resize2fs or xfs_growfs, no downtime |
| Why mount by UUID? | Device names are not stable across reboots, especially with NVMe |
| What does the journal do? | Logs metadata changes so recovery after a crash is quick and consistent |

#### A weak answer and a strong one

> ext4 and XFS are both Linux file systems. XFS is faster, so I would use XFS.

> ext4 is the Ubuntu default and fixes its inode count at mkfs time; XFS is the RHEL default, creates inodes on demand and handles large files and parallel writes well, but it can only grow, never shrink. I once saw uploads fail with 115 GB free because a 200 GB ext4 volume had used all 13.1 million inodes, so now I alert on df -i as well as df -h and pick XFS for small file stores.

The strong answer compares concrete properties, names the trade off and backs it with a real incident.

---

## 11. Try This Today

You can practise safely with loop files instead of real disks, on WSL, a Multipass VM or a free tier EC2 instance. It takes about 20 minutes.

- **Make two fake disks:** `truncate -s 1G ext4.img xfs.img`, then `mkfs.ext4 ext4.img` and `mkfs.xfs xfs.img` (install `xfsprogs` if needed).
- **Mount them:** `sudo mkdir -p /mnt/e /mnt/x`, then `sudo mount -o loop ext4.img /mnt/e` and the same for XFS.
- **Exhaust the inodes:** on the ext4 one, run `sudo bash -c 'for i in $(seq 1 70000); do touch /mnt/e/f$i; done'` and compare `df -h` with `df -i`.
- **Grow one:** unmount, run `truncate -s 2G xfs.img`, mount again and run `sudo xfs_growfs /mnt/x`.

---

## 12. Key Takeaways

- A file system turns raw blocks into files using a superblock, inodes, directory entries, data blocks and a journal.
- ext4 is the Ubuntu and Debian default; XFS is the default on RHEL and Amazon Linux 2023.
- ext4 fixes its inode count at mkfs time, so always watch df -i on volumes with many small files.
- Both grow while mounted; ext4 can shrink offline, XFS can never shrink.
- Mount by UUID with nofail, and repair only unmounted file systems.
- Next up is **Swap Space**, which shows how Linux uses disk as overflow memory and when that helps or hurts a server.
