# mount / umount

*Linux › Disk & Storage Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-mount-umount

Reyansh was the only DevOps engineer at an edtech startup in Hyderabad that recorded every live class and stored the videos on an EC2 server. The 30 GB root disk was filling up, so Reyansh attached a new 200 GB EBS volume, formatted it, ran one `mount` command to put it at `/data`, moved the uploads there and went home happy.

Three weeks later AWS scheduled maintenance and the server rebooted at 4 AM. The volume did not come back, because Reyansh had never told the system to mount it at boot. The app did not notice. It kept writing uploads into the empty `/data` folder, which now sat on the small root disk. By 9:15 AM the root disk was 100% full, the database could not write, and around 12,000 students could not join their morning classes for 40 minutes. This lesson is everything Reyansh learned that day about `mount` and `umount`.

![Map of this topic. A black header node reads mount / umount and points to a dashed box with six parts. Top row: what mounting means, a disk joins the tree, in yellow. Seeing what is mounted with lsblk, findmnt and df. Mount options such as ro, noexec and noatime. Bottom row: mounts that survive reboot with /etc/fstab and nofail, in yellow. Unmounting safely, target is busy and fuser. Interview questions, what they really ask, in grey.](../images/linux-mount-umount/1796022649312-426516753.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Mounting Means

> 💡 **In one line**
> 
> Mounting attaches a file system, on a disk, partition, network share or memory, to a directory in the single Linux tree, so its files appear under that directory; unmounting detaches it again.

Windows gives each disk a letter like `D:`. Linux has no drive letters. There is one tree that starts at `/`, and every extra disk is grafted onto some directory in that tree. That directory is called the **mount point**. After `mount /dev/nvme1n1 /data`, anything you write under `/data` goes to the new volume, not to the root disk.

![How a disk becomes part of the directory tree. First row: a block device, /dev/nvme1n1 of 200 GB, holds a file system, ext4 made by mkfs. Second row: the mount command makes the mount() system call, highlighted in yellow, and attaches it to the mount point, the /data directory. Final black node: one directory tree, where /data now lives on the volume.](../images/linux-mount-umount/1796022650396-64093308.png)

*A device needs a file system first; mount then attaches that file system to a directory.*

Two facts explain Reyansh's outage. First, a plain `mount` command lasts only until the next reboot. Second, a mount point is a normal directory. When nothing is mounted on it, files written there land on whatever disk holds the parent directory, usually the root disk.

---

## 2. Seeing What Is Mounted

Before mounting anything, look at the disks the server can see. The outputs below are from an Ubuntu 24.04 EC2 instance and are trimmed; your names and numbers will differ.

```bash
lsblk -f
```

*`lsblk` lists block devices as a tree. `-f` adds the file system type, label, UUID and mount point.*

```plaintext
NAME        FSTYPE FSVER LABEL           UUID                                 FSAVAIL FSUSE% MOUNTPOINTS
nvme0n1
└─nvme0n1p1  ext4   1.0   cloudimg-rootfs 3f1c2a8e-5b7d-4e0a-9c61-2d8f4b7e9a10   11.2G    61% /
nvme1n1     ext4   1.0   media           8d2e6f41-0c3b-4a5e-b7d9-61f0a2c4e835
```

`nvme1n1` has an ext4 file system but no mount point, so it is not in use yet. Next, ask what is mounted at a path.

```bash
findmnt /
```

*`findmnt` reads the kernel's mount table. With a path it shows that one mount; with no arguments it prints the whole tree.*

```plaintext
TARGET SOURCE         FSTYPE OPTIONS
/      /dev/nvme0n1p1 ext4   rw,relatime,discard,errors=remount-ro,commit=30
```

> **Note**
> 
> The kernel publishes the live mount table in /proc/self/mounts, and /etc/mtab is just a link to it on modern systems. /etc/fstab is different: it is the list of mounts you want at boot, not what is mounted right now.

---

## 3. Mounting a Volume by Hand

This is what Reyansh did on day one. It works, but only until the next reboot.

```bash
sudo mkdir -p /data
sudo mount /dev/nvme1n1 /data
findmnt /data
df -h /data
```

*Create the mount point, mount the volume and confirm it. mount detects ext4 by itself, so `-t ext4` is optional.*

```plaintext
TARGET SOURCE       FSTYPE OPTIONS
/data  /dev/nvme1n1 ext4   rw,relatime
Filesystem      Size  Used Avail Use% Mounted on
/dev/nvme1n1    196G   28K  186G   1% /data
```

A 200 GB volume shows about 196G in `df` because ext4 uses some space for its own metadata, and it keeps about 5% reserved for root, which is why Avail is lower again. Making the file system with `mkfs` is covered in the File Systems topic; here the volume is already formatted.

#### Other common mounts

```bash
sudo mount -o ro /dev/nvme2n1 /mnt/restore
sudo mount -o remount,ro /data
sudo mount --bind /data/uploads /var/www/app/uploads
sudo mount -t tmpfs -o size=512M tmpfs /mnt/scratch
```

*Read only mount of a restored snapshot, switching a live mount to read only, a bind mount that shows one folder in a second place, and a RAM backed tmpfs.*

---

## 4. Mount Options That Matter

Options go after `-o` on the command line or in the fourth field of `/etc/fstab`.

| Option | What it does | When to use it |
|---|---|---|
| defaults | rw, suid, dev, exec, auto, nouser, async | Starting point for most data disks |
| ro / rw | Read only or read write | ro for restored backups and evidence |
| noexec | Programs on this mount cannot be executed | /tmp and upload folders |
| nosuid | setuid bits are ignored | Anything users can write to |
| nodev | Device files are not honoured | Every mount except / and /dev |
| noatime | Do not update access time on every read | Busy data disks, fewer writes |
| nofail | Do not fail the boot if the device is missing | Every extra volume in the cloud |
| _netdev | Wait for the network before mounting | NFS, EFS and iSCSI mounts |

Reyansh later mounted the upload folder with `noexec,nosuid,nodev`, so even if someone uploaded a script, it could never be run from there.

---

## 5. Mounts That Survive a Reboot: /etc/fstab

Each line in `/etc/fstab` describes one mount that systemd should set up at boot. First get the volume's UUID, because NVMe device names like `nvme1n1` can change order between reboots.

```bash
sudo blkid /dev/nvme1n1
```

```plaintext
/dev/nvme1n1: LABEL="media" UUID="8d2e6f41-0c3b-4a5e-b7d9-61f0a2c4e835" BLOCK_SIZE="4096" TYPE="ext4"
```

```plaintext
UUID=8d2e6f41-0c3b-4a5e-b7d9-61f0a2c4e835  /data  ext4  defaults,nofail,noatime  0  2
```

*The line Reyansh added to /etc/fstab: device, mount point, type, options, dump flag and fsck order.*

- **Field 1, device:** `UUID=` or `LABEL=` is safer than `/dev/nvme1n1`.
- **Field 2, mount point:** the directory, which must already exist.
- **Field 3, type:** ext4, xfs, nfs4, tmpfs and so on.
- **Field 4, options:** comma separated, no spaces.
- **Field 5, dump:** almost always 0.
- **Field 6, fsck order:** 1 for the root file system, 2 for other local disks, 0 to skip the check.

Never reboot to test fstab. Check it while you still have a working SSH session.

```bash
sudo findmnt --verify
sudo systemctl daemon-reload
sudo umount /data
sudo mount -a
findmnt /data
```

*Verify the syntax, let systemd reread fstab, then unmount and let `mount -a` mount everything listed in fstab.*

```plaintext
Success, no errors or warnings detected
TARGET SOURCE       FSTYPE OPTIONS
/data  /dev/nvme1n1 ext4   rw,noatime
```

![What happens to an fstab line at boot. The server boots and systemd reads /etc/fstab. It creates a mount unit per line, data.mount for /data. A yellow question asks whether the device is there, matched by UUID. If yes, a black node says it is mounted at /data and the app starts after it. If no, with nofail, the boot continues with a warning in the journal. If no, without nofail, the server drops to emergency mode with no SSH, console only, shown in grey.](../images/linux-mount-umount/1796022651006-594771968.png)

*nofail decides whether a missing volume costs you a warning or the whole server.*

---

## 6. Unmounting Safely

`umount`, spelled without the first n, detaches a mount. You can pass either the mount point or the device. The common surprise is this:

```bash
sudo umount /data
```

```plaintext
umount: /data: target is busy.
```

Some process has a file open on `/data`, or has it as its current directory. Find it before doing anything drastic.

```bash
sudo fuser -vm /data
sudo lsof +f -- /data
```

*`fuser -vm` lists every process using the mount. `lsof +f --` lists the open files on it.*

```plaintext
                     USER        PID ACCESS COMMAND
/data:               root     kernel mount /data
                     ubuntu     2231 ..c.. bash
                     media      1874 F.... node
```

*In the ACCESS column, c means current directory and F means an open file.*

Here a shell is sitting inside `/data` and the node upload service has files open. Leave the directory with `cd ~`, stop the service with `sudo systemctl stop media-api`, then unmount again.

- **umount -l:** lazy unmount. It detaches the path now and finishes when the last user closes its files. Useful for a hung NFS share, risky for local disks because writes may still be in flight.
- **umount -f:** force. Mainly meant for unreachable NFS servers.
- **fuser -km /data:** kills every process using the mount. Only when you are sure what those processes are.

---

## 7. Reyansh's Outage, Fixed Properly

Here is what Reyansh did after the 40 minute outage, in order.

1. **Mount the volume back:** `sudo mount /dev/nvme1n1 /data` got the old videos visible again.
2. **Find the hidden files:** uploads written while the volume was missing were now hidden under the mount, still eating the root disk.
3. **Reach them with a bind mount of /:** `sudo mount --bind / /mnt/rootfs` shows the root disk without anything mounted on top, so `du -sh /mnt/rootfs/data` found 18 GB.
4. **Move them onto the volume:** `sudo rsync -a /mnt/rootfs/data/ /data/`, then delete the copies under `/mnt/rootfs/data` and unmount `/mnt/rootfs`.
5. **Make it permanent:** the UUID based fstab line with `nofail`, checked with `findmnt --verify` and `mount -a`.
6. **Stop the app writing to the wrong disk:** added `RequiresMountsFor=/data` to the service unit, so systemd starts it only after `/data` is mounted.

```plaintext
[Unit]
Description=Media upload API
RequiresMountsFor=/data

[Service]
User=media
ExecStart=/usr/bin/node /opt/media-api/server.js
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

*/etc/systemd/system/media-api.service: the service now depends on the /data mount.*

```bash
mountpoint -q /data && echo "mounted" || echo "NOT mounted"
df -h / /data
```

*`mountpoint -q` is handy in scripts and health checks.*

```plaintext
mounted
Filesystem      Size  Used Avail Use% Mounted on
/dev/root        29G  8.4G   21G  29% /
/dev/nvme1n1    196G   61G  126G  33% /data
```

*On Reyansh's server after the fix; your sizes will differ.*

Reyansh then rebooted on purpose during a quiet Sunday window. The volume came back at `/data`, the API started after it, and the root disk stayed at 29%.

> 💡 **What changed**
> 
> The one off mount became a declared mount. fstab says what must be mounted, nofail keeps the server reachable if a volume ever goes missing, and RequiresMountsFor stops the app from quietly filling the wrong disk.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: a mount made with the mount command is gone after a reboot unless fstab or a mount unit declares it.
- Reality: files written into an empty mount point stay on the parent disk and are hidden once something is mounted on top.
- Reality: UUIDs and labels are stable; NVMe device names can change order.
- Reality: findmnt --verify and mount -a catch most fstab mistakes without a reboot.

**❌ Cons**

- Myth: once mounted, a disk stays mounted forever.
- Myth: mounting over a folder deletes what was inside it.
- Myth: /dev/nvme1n1 always points to the same volume.
- Myth: you have to reboot to find out if fstab is right.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Mounting only with the mount command | Volume disappears after reboot | Add a UUID line to /etc/fstab |
| No nofail on a cloud volume | A missing volume drops the server into emergency mode | Add nofail to every non root mount |
| Using device names in fstab | Disks swap order and the wrong one mounts | Use UUID= or LABEL= |
| Rebooting to test fstab | One typo and SSH is gone | findmnt --verify, then mount -a |
| umount -f on a busy local disk | Unflushed writes and confused apps | Find users with fuser -vm, stop them, then umount |

---

## 9. Interview Questions on This Topic

Mount questions often come wrapped in a story about a disk that vanished after a reboot.

| Question | What a strong answer includes |
|---|---|
| What does mounting do? | Attaches a file system to a directory in the single tree |
| How do you make a mount permanent? | /etc/fstab with UUID, options, nofail, verify with mount -a |
| What do the six fstab fields mean? | Device, mount point, type, options, dump, fsck order |
| umount says target is busy. Now what? | fuser -vm or lsof to find processes, stop them, then umount |
| Why use nofail? | A missing volume should not block boot and lock you out |
| What is a bind mount? | The same directory shown at a second path, used for chroots and containers |

#### A weak answer and a strong one

> You use the mount command to mount a disk, and you can put it in fstab.

> mount attaches a file system to a directory, and the kernel's mount table shows it in findmnt. A manual mount is lost on reboot, so for permanent mounts I add a UUID based line to /etc/fstab with nofail, run findmnt --verify and mount -a, and only then reboot. If umount says target is busy I use fuser -vm to see who holds it. I once found 18 GB of uploads hidden under an unmounted /data and fixed it with RequiresMountsFor in the service unit.

The strong answer covers the mechanism, the safe way to make it permanent, how to debug a busy mount and a real incident.

---

## 10. Try This Today

Practise without any spare disk by using a file as a disk. It is free on any Ubuntu VM, WSL 2 or a free tier instance.

- **Make a fake disk:** `truncate -s 1G ~/disk.img` then `mkfs.ext4 -F ~/disk.img`.
- **Mount it:** `sudo mkdir -p /mnt/lab` and `sudo mount -o loop ~/disk.img /mnt/lab`, then run `findmnt /mnt/lab` and `df -h /mnt/lab`.
- **See the hidden files trick:** unmount, run `sudo touch /mnt/lab/hidden.txt`, mount again and notice the file vanishes until you unmount.
- **Make it busy:** `cd /mnt/lab` in a second terminal, try `sudo umount /mnt/lab` and find the culprit with `sudo fuser -vm /mnt/lab`.

---

## 11. Key Takeaways

- Mounting attaches a file system to a directory; Linux has one tree and no drive letters.
- lsblk -f, findmnt and df -h show what exists and what is mounted where.
- A manual mount is lost on reboot; /etc/fstab with a UUID and nofail makes it permanent.
- Test fstab with findmnt --verify and mount -a, never with a blind reboot.
- When umount says target is busy, fuser -vm and lsof show who is holding it.
- Next up is **Partitions**, which explains how one disk is split into separate areas before any file system is made or mounted.
