# Inodes

*Linux › File System*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-inodes

Avni ran infrastructure for an edtech company in Noida whose student portal served live evening classes. At 7:40 PM on a Tuesday, with about 12,000 students logging in, the portal started failing. New logins broke, homework uploads failed and the app log filled with one line: `No space left on device`.

Avni checked the disk straight away. `df -h` said the 50 GB root volume was only 39% used, with 30 GB free. A colleague suggested doubling the EBS volume anyway. For 70 minutes the team restarted services and stared at that 30 GB of free space, while classes ran without the portal. The disk had plenty of room for data. What it had run out of was **inodes**, because an image resizing feature had quietly saved 3.1 million tiny thumbnail files and never deleted one.

![Map of this topic. A black header node reads Inodes and points to a dashed box with six parts. What an inode is, a record for every file, in yellow. Running out, df -i at 100 percent, in yellow. What it stores, everything except the name. Avni's full disk, 3 million tiny files. Names, mv and rm, how links point to inodes. And in grey, interview questions, what they really ask.](../images/linux-inodes/1796021002076-785265949.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Inode Is

> 💡 **In one line**
> 
> An inode is a small fixed size record that a Linux file system keeps for every file and directory, holding its type, owner, permissions, size, timestamps, link count and the location of its data, but not its name.

The word comes from "index node". When an ext4 file system is created, it sets aside a fixed table of inodes, and every file, directory, symbolic link, socket or device you ever create uses exactly one of them. Each inode has a number that is unique within that file system.

So a disk has two separate budgets. One is **space**, measured in blocks, usually 4 KiB each. The other is **inodes**, one per file. Run out of either one and the kernel refuses to create files with the same error, `ENOSPC`, shown as "No space left on device". That shared error message is exactly what fooled Avni's team.

---

## 2. What an Inode Stores, and What It Does Not

| Stored in the inode | Example value | Not stored in the inode |
|---|---|---|
| File type | regular file | The file name |
| Permissions (mode) | 0644 | The folder the file is in |
| Owner and group | uid 0, gid 0 | The file extension |
| Size | 221 bytes | The data itself (that is in blocks) |
| Timestamps | atime, mtime, ctime, and birth time on ext4 | A full path |
| Link count | 1 |  |
| Where the data is | extents or block pointers |  |

Names live somewhere else: in **directories**. A directory is a list of entries, and each entry is just a name plus an inode number. When you open a path, the kernel walks it one directory at a time until it reaches the inode, and the inode tells it where the bytes are.

![How a path reaches data, from top to bottom. First, open /var/log/portal/app.log, where the kernel walks the path. Then the directory entry, where the name app.log points to inode number 524301. Then inode 524301, highlighted in yellow, holding the type, owner, mode, size, times, link count and block map. At the bottom in black, the data blocks with the actual log lines.](../images/linux-inodes/1796021002691-834750626.png)

*The name is in the directory. Everything else about the file is in the inode.*

---

## 3. Seeing Inodes With ls -i and stat

The outputs below are from an Ubuntu 24.04 server on AWS with an ext4 root volume; your numbers will differ.

```bash
ls -li /etc/hosts
```

*`-i` adds the inode number as the first column.*

```plaintext
262248 -rw-r--r-- 1 root root 221 Nov 12 06:40 /etc/hosts
```

```bash
stat /etc/hosts
```

*`stat` prints almost the whole inode.*

```plaintext
  File: /etc/hosts
  Size: 221       	Blocks: 8          IO Block: 4096   regular file
Device: 259,1	Inode: 262248      Links: 1
Access: (0644/-rw-r--r--)  Uid: (    0/    root)   Gid: (    0/    root)
Access: 2026-11-30 09:14:02.118000000 +0000
Modify: 2026-11-12 06:40:11.552000000 +0000
Change: 2026-11-12 06:40:11.552000000 +0000
 Birth: 2026-11-12 06:40:11.552000000 +0000
```

- **Blocks: 8:** counts 512 byte units, so this 221 byte file uses one 4 KiB block on disk.
- **Links: 1:** is the number of names pointing at this inode.
- **Modify vs Change:** mtime changes when content changes; ctime changes when the inode changes, such as a chmod or chown.

---

## 4. Names, mv, cp and rm Through Inodes

Once you know that names point to inodes, several everyday behaviours suddenly make sense.

```bash
cd /tmp
echo hi > a.txt
ls -i a.txt
mv a.txt b.txt
ls -i b.txt
cp b.txt c.txt
ls -i c.txt
```

```plaintext
1048650 a.txt
1048650 b.txt
1048651 c.txt
```

- **mv on the same file system:** only rewrites the directory entry. The inode and data stay put, which is why moving a 40 GB file within one disk is instant.
- **cp:** creates a new inode and copies every byte into new blocks.
- **rm:** removes a name and lowers the link count. The inode and its blocks are freed only when the count reaches 0 and no process has the file open.

This explains log rotation. When logrotate renames `app.log` to `app.log.1`, the app still holds the same inode open and keeps writing into the renamed file. That is why logrotate configs use a `postrotate` reload or the `copytruncate` option.

#### Deleted but still taking space

```bash
sudo lsof +L1
```

*Lists open files whose link count is below 1, meaning deleted names still held open.*

```plaintext
COMMAND  PID USER   FD   TYPE DEVICE   SIZE/OFF NLINK   NODE NAME
java    1432  app    7w   REG  259,1 8589934592     0 524301 /var/log/portal/app.log (deleted)
```

That 8 GB file has no name any more, but its inode is still in use, so the space returns only when the Java process closes it or restarts.

---

## 5. Running Out of Inodes

On ext4 the number of inodes is fixed when the file system is created, by default one inode for every 16 KiB of space. That is plenty for normal files, but millions of files smaller than 16 KiB will use up the inodes long before the space.

```bash
df -h /
df -i /
```

*These are the numbers from Avni's server during the incident.*

```plaintext
Filesystem      Size  Used Avail Use% Mounted on
/dev/root        49G   19G   30G  39% /
Filesystem      Inodes   IUsed IFree IUse% Mounted on
/dev/root      3276800 3276800     0  100% /
```

```bash
sudo tune2fs -l /dev/nvme0n1p1 | grep -E 'Inode count|Free inodes|Inodes per group|Inode size'
```

```plaintext
Inode count:              3276800
Free inodes:              0
Inodes per group:         8192
Inode size:	          256
```

The maths checks out: 8192 inodes in each of 400 block groups gives 3,276,800, which is one inode per 16 KiB of a 50 GiB file system. Different file systems handle this differently.

| File system | How inodes are allocated | Can you run out? |
|---|---|---|
| ext4 (Ubuntu, Debian default) | Fixed table set at mkfs time with -i or -N | Yes, a classic production issue |
| XFS (RHEL, Amazon Linux default) | Allocated dynamically as files are created, up to a percentage of space | Rarely, but the limit exists |
| Btrfs | Created dynamically inside its trees | Practically no inode limit, space is the limit |
| tmpfs | Limited by the nr_inodes mount option | Yes, if the limit is set low |

For a new ext4 volume that will hold many small files, set a denser ratio when formatting, for example `sudo mkfs.ext4 -i 4096 /dev/nvme1n1`, one inode per 4 KiB. Growing an ext4 volume with `resize2fs` adds inodes in the same ratio, so a bigger disk only delays the problem if files keep piling up.

---

## 6. Finding Where the Inodes Went

When writes fail with "No space left on device", follow the same path every time.

![Troubleshooting flow, from top to bottom. A black node: no space left on device, writes start failing. Run df -h and check whether Use% is near 100. If yes, blocks are full and du -sh finds the big files. If no, run df -i, highlighted in yellow, and check whether IUse% is at 100. If yes, inodes are full, also in yellow, and du --inodes finds the folder. The final black node: remove the tiny files, then add a cleanup job.](../images/linux-inodes/1796021003257-328069723.png)

*Check both budgets. Space and inodes fail with the same error message.*

```bash
sudo du --inodes -x -d 1 /var | sort -n | tail -4
sudo du --inodes -x -d 1 /var/cache | sort -n | tail -3
```

*`--inodes` counts files instead of bytes, `-x` stays on one file system, `-d 1` shows one level.*

```plaintext
3891	/var/log
41210	/var/lib
3104467	/var/cache
3150123	/var
1873	/var/cache/apt
3102540	/var/cache/edu-thumbs
3104467	/var/cache
```

Common inode eaters on real servers are PHP or app session folders, mail queues, build caches like `node_modules` on CI agents, thumbnail caches, and old container layers under `/var/lib/docker`.

> **Note**
> 
> Deleting millions of files takes time, and `rm -rf dir/*` can fail with "Argument list too long" because the shell expands every name. `find dir -type f -delete` streams through them without that limit.

---

## 7. Avni's Disk, Fixed Properly

Once `df -i` showed 100%, the fix took about 20 minutes, and the lasting changes took one more day.

1. **Confirm:** `df -i /` showed IUse% at 100% while `df -h` showed 39%.
2. **Locate:** `du --inodes` pointed to `/var/cache/edu-thumbs` with 3.1 million files.
3. **Free inodes fast:** delete thumbnails older than 7 days with `find`; the app regenerates any that are needed.
4. **Verify:** logins and uploads worked again and `df -i` dropped to 6%.
5. **Automate:** install a daily cleanup script and an alert when IUse% passes 80%.
6. **Redesign:** move thumbnails to S3 behind CloudFront, so the server stops storing them at all.

```bash
#!/usr/bin/env bash
set -euo pipefail

CACHE_DIR="/var/cache/edu-thumbs"

find "$CACHE_DIR" -type f -name '*.webp' -mtime +7 -delete
find "$CACHE_DIR" -mindepth 1 -type d -empty -delete
df -i /
```

*/usr/local/bin/clean-thumbs.sh, checked with shellcheck and run daily by cron.*

```plaintext
Filesystem      Inodes  IUsed   IFree IUse% Mounted on
/dev/root      3276800 176412 3100388    6% /
```

> 💡 **What changed**
> 
> The disk never changed size. Avni simply started watching both budgets. Every disk alert on the team now covers Use% and IUse%, and every feature that writes files to a server has to say who deletes them.

---

## 8. Common Myths

**✅ Pros**

- Reality: a disk can fail writes with plenty of free GB if its inodes are used up.
- Reality: the name lives in the directory entry, not in the inode.
- Reality: inode numbers are unique only within one file system, not across the server.
- Reality: on ext4 a bigger disk adds inodes, but leaking files will fill them again.

**❌ Cons**

- Myth: if df -h shows free space, the disk cannot be full.
- Myth: the inode stores the file name.
- Myth: an inode number identifies one file on the whole machine.
- Myth: resizing the volume is the real fix for running out of inodes.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Checking only df -h | Inode exhaustion looks like a mystery | Always run df -i as well |
| rm -rf dir/* on millions of files | Argument list too long | Use find dir -type f -delete |
| Caches with no cleanup | Tiny files pile up for months | Add a TTL cleanup job or use object storage |
| Deleting a big log that is still open | Space is not freed | Check lsof +L1, then reload or restart |
| Default mkfs for small file workloads | Inodes run out at low space use | Format with mkfs.ext4 -i 4096 or use XFS |

---

## 10. Interview Questions on This Topic

"Disk is full but df shows free space" is one of the most common Linux interview puzzles.

| Question | What a strong answer includes |
|---|---|
| What is an inode? | Per file metadata record, everything except the name, unique per file system |
| Where is the file name stored? | In the directory entry that maps a name to an inode number |
| Disk full, df -h shows 30 GB free. Why? | Inodes exhausted, df -i, du --inodes, or deleted open files |
| What does mv do on the same file system? | Renames the directory entry, same inode, no data copied |
| Why might deleting a file not free space? | A process still has it open; check lsof +L1 |

#### A weak answer and a strong one

> An inode is like an ID for a file, and you can see it with ls -i.

> An inode is the metadata record for a file: type, owner, permissions, size, timestamps, link count and where the data blocks are. The name is not in it; directories map names to inode numbers. On ext4 the inode count is fixed at creation, so millions of tiny files can make writes fail while df -h shows free space. I found exactly that with df -i and du --inodes on a thumbnail cache, cleaned it with find and added an IUse% alert.

The strong answer covers what is and is not stored, why it matters in production and a real fix with monitoring.

---

## 11. Try This Today

About 15 minutes on WSL, a Multipass VM or a free tier Ubuntu instance. This uses a small loop device file, so nothing on your real disk is affected.

- **Make a tiny file system:** `truncate -s 20M /tmp/small.img`, then `mkfs.ext4 -N 1000 /tmp/small.img`, then `sudo mkdir /mnt/small && sudo mount -o loop /tmp/small.img /mnt/small`.
- **Fill the inodes:** `sudo bash -c 'for i in $(seq 1 1200); do touch /mnt/small/f$i; done'` and watch the errors start.
- **Compare both views:** run `df -h /mnt/small` and `df -i /mnt/small` side by side.
- **Clean up:** `sudo umount /mnt/small` and `rm /tmp/small.img`.

---

## 12. Key Takeaways

- Every file and directory uses one inode that stores its metadata and data location, but not its name.
- Directories map names to inode numbers; mv renames an entry, cp makes a new inode, rm lowers the link count.
- ext4 fixes the inode count at creation, so millions of tiny files can fill a disk that still has free GB.
- When you see No space left on device, check both df -h and df -i, then use du --inodes to find the folder.
- Space from a deleted file returns only when no process holds it open; lsof +L1 shows the culprits.
- Next up is **Symbolic Links**, which shows how a small file can point to another path and why so much of Linux, from /bin to Kubernetes volumes, relies on them.
