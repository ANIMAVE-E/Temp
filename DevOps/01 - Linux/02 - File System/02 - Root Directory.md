# Root Directory

*Linux › File System*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-root-directory

Saanvi ran DevOps at a small edtech company in Hyderabad. On results day, about 60,000 students were expected to log in between 10 AM and noon to download their scorecards. The API and a PDF worker ran as Docker containers on one EC2 instance, and the database sat on RDS. The instance still had the 8 GB root volume it was launched with a year earlier.

At 9:40 AM Saanvi pushed a small hotfix. The image pull failed with `no space left on device`. Worse, the running API could no longer write the temporary files it needed to build PDFs, so students started getting 502 errors. Every deploy over the past year had pulled a new 600 MB image and nobody had ever removed the old ones. The root file system was at 100%, and for 22 minutes the most important page of the year was down.

A quick `docker image prune` got things running again. But the real lesson was about `/` itself: what lives on it, why filling it breaks everything at once, and how to grow it safely without a reboot.

![Map of this topic. A black header node, Root Directory, points to a dashed box with six parts. Top row: What / really is, the top of the one tree, in yellow. Three kinds of root: /, /root and the root user, in white. Disks under /, mounts and partitions, in white. Bottom row: When / fills up, what breaks first, in yellow. Growing it online, Saanvi's results day fix, in white. Interview questions, what they really ask, in grey.](../images/linux-root-directory/1796020880932-143849695.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Root Directory Is

> 💡 **In one line**
> 
> The root directory, written as a single slash `/`, is the top of the one directory tree on a Linux system; every file, folder, disk and device you can reach has a path that starts from it.

Windows gives each disk its own letter, like `C:\` and `D:\`. Linux does not. There is exactly one tree, and it starts at `/`. When you add a second disk, you **mount** it on an empty directory somewhere inside that tree, and from then on its files appear under that path.

The disk or partition mounted at `/` is called the **root file system**. It is the first thing the kernel mounts during boot, and it holds the programs and configuration needed to bring the rest of the system up. If it is missing or broken, the machine does not boot.

Every **absolute path** begins with `/`. `/var/log/syslog` means: start at the root, go into `var`, then `log`, then open `syslog`.

> There is no folder above /. Run cd .. while you are in /, and you stay in /.

---

## 2. Three Different Things Called Root

New engineers mix these up all the time, and interviewers know it.

| Name | What it is | Example |
|---|---|---|
| / (the root directory) | The top of the file system tree | cd / then ls |
| /root | The home directory of the root user, not the top of the tree | /root/.bashrc, /root/.ssh |
| root user | The superuser account with user ID 0 that can do anything | sudo -i gives you a root shell |
| root file system | The partition or volume mounted at / | /dev/nvme0n1p1 on an EC2 instance |

Normal users get home directories under `/home`. The root user is special and gets `/root`, which sits on the root file system so that it is available even when other disks fail to mount. Its permissions are usually `drwx------`, so other users cannot even list it.

---

## 3. How Disks and Partitions Attach Under /

On a typical cloud server, most of the tree lives on one partition, a few paths have their own partitions, and some paths are not on any disk at all.

![What hangs off the root directory. A black node, / the root directory, top of the one tree, has three children. Root file system on nvme0n1p1 with ext4, in yellow, which leads to a node saying /etc, /usr, /var and /home live on the same disk. Kernel virtual trees /proc, /sys and /dev, which leads to a grey node saying they are built in memory and use no disk space. Other mounts such as /boot, /boot/efi and /data, which leads to a node saying they are their own devices, separate partitions or volumes.](../images/linux-root-directory/1796020881627-310682664.png)

*One tree, several sources. Whatever is not mounted elsewhere uses the root file system.*

- **Root file system:** everything not mounted elsewhere. On a default cloud image that means /etc, /usr, /var, /home and /opt all share one disk, and so they share its free space.
- **Virtual file systems:** `/proc`, `/sys` and `/dev` are created by the kernel in memory. `/run` is usually a tmpfs in RAM.
- **Separate partitions or volumes:** Ubuntu 24.04 cloud images put `/boot` and `/boot/efi` on their own small partitions. Teams often add an extra EBS volume for `/data` or `/var/lib/docker`.

> **Note**
> 
> Because /var shares the root file system by default, runaway logs or Docker images in /var can fill / and take the whole machine down. That is exactly what happened to Saanvi.

---

## 4. Exploring / on a Real Server

These outputs are from Saanvi's Ubuntu 24.04 instance on AWS. Your device names and sizes will differ.

#### Stand at the root and look around

```bash
cd /
pwd
ls -ld / /root
```

*`pwd` prints the current directory. `ls -ld` shows the directories themselves instead of their contents.*

```plaintext
/
drwxr-xr-x 23 root root 4096 Nov 28 09:41 /
drwx------  5 root root 4096 Nov 20 06:15 /root
```

#### Which device is mounted at /?

```bash
findmnt /
```

```plaintext
TARGET SOURCE         FSTYPE OPTIONS
/      /dev/nvme0n1p1 ext4   rw,relatime,discard,errors=remount-ro,commit=30
```

Notice `errors=remount-ro`. If the kernel detects file system errors on /, it remounts it read only to protect your data. A server that suddenly cannot write anything, while the disk is not full, may be in this state.

#### Disks and partitions as a tree

```bash
lsblk
```

```plaintext
NAME         MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
nvme0n1      259:0    0    8G  0 disk
├─nvme0n1p1  259:1    0    7G  0 part /
├─nvme0n1p14 259:2    0    4M  0 part
├─nvme0n1p15 259:3    0  106M  0 part /boot/efi
└─nvme0n1p16 259:4    0  913M  0 part /boot
```

#### How full is it?

```bash
df -h /
```

```plaintext
Filesystem      Size  Used Avail Use% Mounted on
/dev/root       6.8G  6.4G     0 100% /
```

Size is 6.8G and Used is 6.4G, yet Avail is 0. The gap is the ext4 **reserved blocks**: by default ext4 keeps 5% of the space for root so that system services and an administrator can still work when users fill the disk.

```bash
sudo tune2fs -l /dev/nvme0n1p1 | grep -i 'reserved block count'
```

```plaintext
Reserved block count:     91750
```

---

## 5. What Breaks When / Fills Up

A full root file system rarely fails in one clean way. Many unrelated things break at once, which makes it confusing under pressure.

| Symptom | Why it happens |
|---|---|
| no space left on device on docker pull | Images are stored in /var/lib/docker on the root file system |
| App returns 500 or 502 errors | It cannot write temp files, uploads or logs |
| SSH login is slow or prints errors | The shell and PAM cannot write history or session files |
| apt upgrade fails halfway | Package files are downloaded to /var/cache/apt first |
| Logs suddenly stop | journald and the app cannot append to files in /var/log |

Find the culprit by walking down from / one level at a time, and check Docker separately because it is often the biggest user.

```bash
sudo du -xh --max-depth=1 / 2>/dev/null | sort -h | tail -4
sudo du -xh --max-depth=1 /var/lib 2>/dev/null | sort -h | tail -3
docker system df
```

*`-x` keeps du on the root file system. `docker system df` shows how much space images, containers and volumes use.*

```plaintext
41M	/home
1.1G	/usr
5.1G	/var
6.4G	/
38M	/var/lib/apt
4.8G	/var/lib/docker
4.9G	/var/lib
TYPE            TOTAL     ACTIVE    SIZE      RECLAIMABLE
Images          23        3         4.812GB   4.104GB (85%)
Containers      3         3         1.2MB     0B (0%)
Local Volumes   2         1         412.6MB   210.3MB (50%)
Build Cache     0         0         0B        0B
```

Twenty of the 23 images were old versions no container used. `docker image prune -a` removes every image not used by a container, which freed 4.1 GB in seconds. That stopped the outage. It did not fix the fact that an 8 GB root volume was too small for this workload.

---

## 6. Growing the Root Volume Without a Reboot

On AWS you can enlarge an EBS volume while the instance is running, then grow the partition and the file system online. Here is the flow Saanvi followed that afternoon.

![Growing the root volume, in two rows. Top row from left to right: 1, root at 100%, the 8 GB volume is full. 2, resize the EBS volume from 8 GB to 30 GB. 3, growpart makes partition 1 fill the disk, in yellow. Bottom row: 4, resize2fs grows ext4 while it is mounted, in yellow. 5, / has room, 11% used, no reboot, in black.](../images/linux-root-directory/1796020882377-846059167.png)

*Three layers grow in order: the volume, the partition, then the file system.*

1. **Resize the volume:** in the EC2 console choose the volume and Modify volume, or run `aws ec2 modify-volume --volume-id vol-0abc123 --size 30`.
2. **Wait for the state:** the file system can be extended once the modification state is *optimizing* or *completed*.
3. **Check the new disk size:** `lsblk` now shows the disk as 30G but partition 1 still 7G.
4. **Grow the partition:** `sudo growpart /dev/nvme0n1 1`. Note the space before the partition number.
5. **Grow the file system:** `sudo resize2fs /dev/nvme0n1p1` for ext4, or `sudo xfs_growfs -d /` for XFS on Amazon Linux and RHEL.
6. **Verify:** `df -h /`.

```bash
sudo growpart /dev/nvme0n1 1
sudo resize2fs /dev/nvme0n1p1
df -h /
```

```plaintext
CHANGED: partition=1 start=2097152 old: size=14680031 end=16777183 new: size=60817375 end=62914527
resize2fs 1.47.0 (5-Feb-2023)
Filesystem at /dev/nvme0n1p1 is mounted on /; on-line resizing required
old_desc_blocks = 1, new_desc_blocks = 4
The filesystem on /dev/nvme0n1p1 is now 7602171 (4k) blocks long.

Filesystem      Size  Used Avail Use% Mounted on
/dev/root        29G  2.9G   26G  11% /
```

Then Saanvi added a check so the team hears about it long before 100%. It runs from cron every five minutes and writes a warning to the system log, which the monitoring agent already forwards.

```bash
#!/usr/bin/env bash
set -euo pipefail

LIMIT=80
USED=$(df --output=pcent / | tail -1 | tr -dc '0-9')

if [ "$USED" -ge "$LIMIT" ]; then
  logger -p user.warning "root file system at ${USED}% on $(hostname)"
  exit 1
fi
```

*Saved as `/usr/local/bin/check-root.sh`. `df --output=pcent` prints only the use percentage.*

> 💡 **What changed**
> 
> Same instance, same containers, same results day traffic. The root volume now has room to breathe, old images are pruned weekly with `docker image prune -a --filter until=168h`, and an alert fires at 80%. The next results day passed with the disk never going above 41%.

---

## 7. Protecting / From Dangerous Commands

Because everything hangs off /, a destructive command aimed at it is the worst mistake you can make on a server. GNU `rm` refuses to delete / recursively by default:

```bash
sudo rm -rf /
```

```plaintext
rm: it is dangerous to operate recursively on '/'
rm: use --no-preserve-root to override this failsafe
```

That safety net has a hole. `rm -rf /*` is not protected, because the shell expands `/*` into `/bin`, `/etc`, `/usr` and so on before rm ever sees it. The classic way this happens is an empty variable in a script.

```bash
#!/usr/bin/env bash
set -euo pipefail
rm -rf "$BUILD_DIR"/*
```

*If BUILD_DIR is empty, this becomes `rm -rf /*`. ShellCheck warns about it with SC2115.*

```bash
#!/usr/bin/env bash
set -euo pipefail

BUILD_DIR=${BUILD_DIR:?BUILD_DIR must be set}
rm -rf "${BUILD_DIR:?}"/*
```

*`${VAR:?}` makes the script stop with an error if the variable is empty or unset.*

---

## 8. Common Myths

**✅ Pros**

- Reality: /root is only the root user's home; the top of the tree is /.
- Reality: on most cloud servers /var shares the root disk, so logs can fill /.
- Reality: EBS volumes, partitions and ext4 or XFS can all be grown while mounted.
- Reality: rm protects / itself but not /*, so scripts still need guards.

**❌ Cons**

- Myth: /root and / are the same place.
- Myth: logs live somewhere separate and cannot affect the root disk.
- Myth: growing the root disk needs downtime and a reboot.
- Myth: modern Linux makes it impossible to wipe the system with rm.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Keeping the default 8 GB root volume for Docker hosts | Images and logs fill / within months | Size the root volume for the workload or mount /var/lib/docker separately |
| Running resize2fs before growpart | Nothing grows because the partition is still small | Grow the volume, then the partition, then the file system |
| Using resize2fs on XFS | The command fails because XFS needs its own tool | Check the type with findmnt / and use xfs_growfs for XFS |
| Reading Avail 0 as a broken df | Confusion during an incident | Remember the 5% ext4 reserve for root |
| Using unguarded variables in rm paths | An empty variable deletes the whole system | Use ${VAR:?} and run ShellCheck |

---

## 10. Interview Questions on This Topic

Expect at least one of these in a Linux or cloud round, often as a live troubleshooting scenario.

| Question | What a strong answer includes |
|---|---|
| What is the difference between / and /root? | / is the top of the tree, /root is the root user's home directory |
| What is the root file system? | The partition mounted at / first during boot, holding what is needed to start the system |
| The root disk is 100% full. What do you do? | df, du -x level by level, docker system df, free space safely, then fix the cause |
| How do you grow a root EBS volume? | modify-volume, growpart, resize2fs or xfs_growfs, no reboot |
| Why can df show 0 available below 100% of size? | ext4 reserved blocks, 5% by default, kept for root |

#### A weak answer and a strong one

> If the root disk is full I would delete some files and restart the server.

> First I confirm with df -h / and check whether it is the root file system or another mount. Then I walk down with du -xh --max-depth=1 and check docker system df, because images under /var/lib/docker are a common cause. I free space safely, for example pruning unused images, then grow the EBS volume, run growpart and resize2fs online, and add an alert at 80% so it never surprises us again.

The strong answer follows an order, avoids a pointless reboot, and fixes both the symptom and the cause.

---

## 11. Try This Today

Use a free tier Ubuntu instance on AWS with an 8 GB root volume, or any Linux VM. About 30 minutes.

1. Run `findmnt /`, `lsblk` and `df -h /` and note the device, file system type and free space.
2. Run `ls -ld / /root` and explain the difference in permissions.
3. Run `sudo du -xh --max-depth=1 / 2>/dev/null | sort -h` and find the biggest directory.
4. Increase the EBS volume to 10 GB in the console (still free tier), then grow it with `growpart` and `resize2fs` and confirm with `df -h /`.
5. Save the check script from Section 6, run it through `shellcheck`, and test it with `LIMIT=1`.

---

## 12. Key Takeaways

- / is the top of the single Linux directory tree; every absolute path starts there.
- / is the root directory, /root is the root user's home, and the root user is UID 0.
- On default cloud images /etc, /usr, /var and /home share the root file system, so one runaway directory can fill it.
- A full / breaks deploys, apps, logging and even logins at the same time.
- Grow it online in order: EBS volume, growpart, then resize2fs or xfs_growfs.
- Next up is **/etc, /bin, /usr, /var, /home**, which opens the five directories you will visit most and shows what to back up from each.
