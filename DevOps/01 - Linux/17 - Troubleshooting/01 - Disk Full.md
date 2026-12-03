# Disk Full

*Linux › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-disk-full

Kabir was the on call SRE at an edtech company in Hyderabad that ran live evening classes for students preparing for engineering entrance exams. At 7:40 PM on a Sunday, with about 18,000 students in live classes, the class API started returning 500 errors. The logs had one line repeating again and again: `ENOSPC: no space left on device`.

Kabir logged in, saw the 50 GB root disk at 100%, found a 21 GB log file and deleted it with `rm`. Then Kabir ran `df -h` again. Still 100%. Panic set in. The team spent 35 minutes and finally rebooted the server in the middle of class, which kicked every student out. The real fix needed one command and about ten seconds.

A full disk is one of the most common Linux incidents you will ever handle. The good news is that it follows a pattern, and once you know the pattern it rarely takes more than five minutes.

![Map of this topic. A black header node, Disk Full, points to six parts. The first two minutes with df -h and df -i, in yellow. Find the big folder with du and sort. Deleted but still open files with lsof +L1. Safe cleanup of the journal, apt cache and Docker. Stop it coming back with logrotate and alerts, in yellow. And interview questions about the classic puzzle, in grey.](../images/linux-disk-full/1796022715174-268802840.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Full Disk Really Means

> 💡 **In one line**
> 
> A disk is full when a file system has no free data blocks or no free inodes left, so any program that tries to create or grow a file gets the error "No space left on device" (ENOSPC).

Notice the two ways to run out. **Blocks** hold file contents, so big files eat them. **Inodes** hold one entry per file, so millions of tiny files eat them even when gigabytes are free. Both give the same error message.

The symptoms rarely say "disk full" directly. You see databases refusing writes, apps crashing on startup, SSH logins that hang, `sudo` complaining it cannot write, or tab completion failing with a strange error. When several unrelated things break at once on one server, check the disk first.

---

## 2. The First Two Minutes: df

Start wide. These outputs are from an Ubuntu 24.04 server on AWS; your sizes will differ.

```bash
df -hT -x tmpfs -x squashfs
```

*`-h` gives readable sizes, `-T` adds the file system type, and `-x` hides tmpfs and snap squashfs mounts, which always look full and only add noise.*

```plaintext
Filesystem      Type  Size  Used Avail Use% Mounted on
/dev/root       ext4   49G   47G     0 100% /
/dev/nvme0n1p16 ext4  881M  133M  687M  17% /boot
/dev/nvme0n1p15 vfat  105M  6.1M   99M   6% /boot/efi
```

Used is 47G, not 49G, yet Avail is 0. That gap is the **root reserve**: ext4 keeps 5% of blocks for root by default, so system services can still write a little when normal users cannot. This is why root owned processes sometimes keep working while your app fails.

```bash
df -i /
```

*Inode usage for the root file system.*

```plaintext
Filesystem      Inodes  IUsed   IFree IUse% Mounted on
/dev/root      3211264 412873 2798391   13% /
```

Inodes are fine here, so Kabir's problem was blocks. Always run both checks, because they lead to completely different fixes.

---

## 3. Finding the Big Folder With du

![Troubleshooting flow from top to bottom. A black node says no space left on device, app writes are failing. Next, in yellow, run df -h, is a disk at 100%? If yes, drill down with du to find the big folder, then a yellow check: is du far below df? If so, check lsof +L1. If df -h is not at 100%, run df -i to see whether inodes are used up, then use du --inodes to find millions of small files.](../images/linux-disk-full/1796022715986-711974784.png)

*The same short decision path works for almost every full disk.*

Walk down one level at a time. The `-x` flag keeps `du` on one file system, so it does not wander into `/proc` or other mounts.

```bash
sudo du -xh --max-depth=1 / 2>/dev/null | sort -h | tail -5
sudo du -xh --max-depth=1 /var 2>/dev/null | sort -h | tail -4
```

*`sort -h` understands sizes like 412M and 39G, so the biggest folders end up at the bottom.*

```plaintext
412M	/root
1.6G	/home
3.8G	/usr
41G	/var
47G	/
1.2G	/var/cache
4.1G	/var/lib
35G	/var/log
41G	/var
```

Now find the actual files. `find` with `-size` is faster than scrolling through folders.

```bash
sudo find /var/log -xdev -type f -size +500M -exec ls -lh {} +
journalctl --disk-usage
```

```plaintext
-rw-r--r-- 1 classapi classapi  21G Nov 30 19:41 /var/log/classapi/app.log
-rw-r--r-- 1 classapi classapi 7.8G Nov 29 23:59 /var/log/classapi/app.log.1
Archived and active journals take up 3.9G in the file system.
```

> **Note**
> 
> On a server you know well, ncdu gives an interactive view of the same data. Install it before an incident, because apt may not work on a full disk.

---

## 4. The Classic Trap: Deleted but Still Open

This is exactly where Kabir got stuck. On Linux, `rm` removes a file's *name* from the folder. The data blocks are freed only when no process has the file open. The node process was still writing to `app.log`, so its 21 GB stayed in use, invisible to `du` but counted by `df`.

![Two rows. Top row from left to right: rm app.log, the name leaves the folder. Node keeps file descriptor 21, the file is still open, in yellow. Blocks stay used, df still shows 100%, in grey. This leads to the bottom row: truncate fd 21 or restart the service, in yellow, then a black node: space is freed and writes work again.](../images/linux-disk-full/1796022716680-544420656.png)

*Deleting a file that a process still holds open frees nothing until the process lets go.*

The tell tale sign is `du` reporting far less than `df`. Find the culprit with `lsof`:

```bash
sudo lsof -nP +L1
```

*`+L1` lists open files with a link count below 1, meaning they have been deleted. `-nP` skips slow name lookups.*

```plaintext
COMMAND  PID     USER   FD   TYPE DEVICE    SIZE/OFF NLINK   NODE NAME
node    2214 classapi   21w   REG  259,1 22548578304     0 524871 /var/log/classapi/app.log (deleted)
```

Process 2214 holds file descriptor 21 for writing (`21w`), and the size is about 21 GiB. You have two clean options:

```bash
sudo truncate -s 0 /proc/2214/fd/21
df -h /
```

*Empty the deleted file through the process's file descriptor, without restarting anything.*

```plaintext
Filesystem      Size  Used Avail Use% Mounted on
/dev/root        49G   26G   21G  56% /
```

The other option is `sudo systemctl restart classapi`, which closes the descriptor. Truncating is better during a live class because nobody gets disconnected. Next time, empty a live log with `sudo truncate -s 0 app.log` instead of deleting it.

---

## 5. Safe Cleanup Targets

Once the emergency is over, these are the usual places to reclaim space safely. Always check what a command will remove before running it on production.

| Where the space goes | How to check | Safe way to reclaim |
|---|---|---|
| systemd journal | journalctl --disk-usage | sudo journalctl --vacuum-size=500M |
| apt package cache | du -sh /var/cache/apt | sudo apt-get clean |
| Old kernels and unused packages | apt list --installed \| grep linux-image | sudo apt autoremove --purge |
| Docker images and build cache | docker system df | docker image prune -a, docker builder prune |
| Docker container logs | du -sh /var/lib/docker/containers | Set max-size in daemon.json |
| Rotated app logs | ls -lh /var/log/app | Compress or delete old .gz files with find -mtime |

```bash
sudo journalctl --vacuum-size=500M
docker system df
```

```plaintext
Vacuuming done, freed 3.4G of archived journals from /var/log/journal/8f2c41d6a0b94e1c9d7f3a52b6e1c0d4.
TYPE            TOTAL     ACTIVE    SIZE      RECLAIMABLE
Images          37        4         18.62GB   16.9GB (90%)
Containers      5         4         1.21GB    310MB (25%)
Local Volumes   9         3         4.3GB     2.1GB (48%)
Build Cache     212       0         6.48GB    6.48GB
```

Be careful with volumes. `docker volume prune` deletes data that a stopped database container might still need. Images and build cache are safe to rebuild; volumes often are not.

---

## 6. When It Is Inodes, Not Bytes

A month later Kabir saw the same error on a different server, but `df -h` showed 38% used. `df -i` told the real story.

```bash
df -i /
sudo du --inodes -x --max-depth=2 /var 2>/dev/null | sort -n | tail -3
```

```plaintext
Filesystem      Inodes   IUsed IFree IUse% Mounted on
/dev/root      3211264 3211264     0  100% /
2961408	/var/lib/classapi
2984116	/var/lib
3104562	/var
```

Almost three million tiny session files sat in `/var/lib/classapi/sessions` because nothing ever expired them. A plain `rm *` fails here with "Argument list too long", so use `find`:

```bash
sudo find /var/lib/classapi/sessions -type f -mmin +1440 -delete
```

*Delete session files older than 24 hours. find handles millions of files without building a giant argument list.*

The lasting fix is in the app: expire sessions, or move them to Redis. On ext4 the inode count is fixed when the file system is created, so you cannot simply add more.

---

## 7. Stop It Coming Back

#### Rotate logs properly

```plaintext
/var/log/classapi/*.log {
    daily
    rotate 7
    maxsize 1G
    compress
    delaycompress
    missingok
    notifempty
    copytruncate
}
```

*/etc/logrotate.d/classapi. Keep 7 compressed days, and rotate early if a file passes 1 GB.*

- **copytruncate:** copies the log and empties the original in place, so an app that never reopens its log keeps writing to a small file. A few lines can be lost during the copy.
- **maxsize 1G:** rotates early when a file is too big, but only when logrotate runs. On Ubuntu the logrotate.timer runs daily, so add an hourly timer if logs grow fast.
- **Test first:** `sudo logrotate -d /etc/logrotate.d/classapi` does a dry run and prints what it would do.

#### Cap Docker logs

```json
{
  "log-driver": "json-file",
  "log-opts": { "max-size": "50m", "max-file": "3" }
}
```

*/etc/docker/daemon.json. Restart Docker after the change; it applies to newly created containers.*

#### Alert before 100%

```bash
#!/usr/bin/env bash
set -euo pipefail
threshold=80
df --output=pcent,target -x tmpfs -x devtmpfs -x squashfs -x overlay | tail -n +2 |
  while read -r pcent target; do
    used=${pcent%\%}
    if [ "$used" -ge "$threshold" ]; then
      logger -t diskcheck "Disk ${target} at ${used}%"
    fi
  done
```

*/usr/local/bin/diskcheck.sh writes a warning to syslog for any disk above 80%. In production, CloudWatch Agent, Prometheus node_exporter or Datadog do the same job with real alerts.*

---

## 8. Kabir's Incident, Replayed Properly

1. **Confirm:** `df -hT` shows / at 100% and `df -i /` shows inodes are fine.
2. **Locate:** `du -xh --max-depth=1` on / and then /var points to /var/log/classapi.
3. **Spot the trap:** the log was already deleted, so `sudo lsof -nP +L1` shows node holding it open.
4. **Free space live:** `sudo truncate -s 0 /proc/2214/fd/21`, and the disk drops to 56% with no restart.
5. **Grow if needed:** if real data fills the disk, extend the EBS volume, then run `sudo growpart /dev/nvme0n1 1` and `sudo resize2fs /dev/nvme0n1p1` (or `xfs_growfs /` on XFS).
6. **Prevent:** add the logrotate rule, cap journal size, and alert at 80%.

Three weeks later the 80% alert fired at 3 PM on a weekday. A new debug flag had been left on. Kabir turned it off, ran logrotate by hand and was done before the evening classes started. No student ever noticed.

> 💡 **What changed**
> 
> Kabir did not learn a magic command. Kabir learned the order: df, then df -i, then du, then lsof when the numbers do not match. And the alert turned a 7:40 PM outage into a 3 PM chore.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: rm frees space only when no process holds the file open.
- Reality: inodes can run out with plenty of gigabytes free.
- Reality: truncating through /proc frees space without a restart.
- Reality: the disk filled for a reason; fix the source or it returns.

**❌ Cons**

- Myth: deleting a big file always frees space at once.
- Myth: if df -h shows free space, the disk cannot be full.
- Myth: a reboot is the only way to free a deleted file's space.
- Myth: once you clear space, the incident is over.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| rm on a log that is being written | Space is not freed and the log is gone | truncate -s 0 the file, or rotate it |
| Running du without -x on / | It crawls /proc and network mounts for minutes | Use du -xh --max-depth=1 |
| Deleting random files in /var/lib | Databases or packages break | Clean only known caches, logs and old artifacts |
| docker system prune --volumes in a hurry | Database data in volumes is deleted | Prune images and build cache; check volumes by hand |
| Checking only df -h | Inode exhaustion goes unnoticed | Always run df -i as well |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| The disk is full. Walk me through it. | df -h, df -i, du -x drill down, find -size, lsof +L1, then prevention |
| du shows 20 GB but df shows 48 GB used. Why? | Deleted files still held open by a process; lsof +L1, truncate or restart |
| df -h shows space but writes fail. Why? | Inodes exhausted; df -i, du --inodes, find -delete |
| Why does Avail show 0 when Used is below Size? | ext4 reserves about 5% of blocks for root |
| How do you stop it happening again? | logrotate with maxsize, journald limits, Docker log caps, alerts at 80% |

#### A weak answer and a strong one

> I would find big files and delete them, and if that does not work I would reboot the server.

> I check df -h and df -i first, because blocks and inodes need different fixes. Then I drill down with du -xh and find -size. If du is far below df, a process is holding deleted files, so I run lsof +L1 and truncate through /proc instead of restarting. After that I fix the cause with logrotate, journald limits and an alert at 80%.

The strong answer has an order, explains the df and du mismatch, avoids a reboot and ends with prevention. Interviewers listen for exactly that.

---

## 11. Try This Today

Use a free Ubuntu VM on Multipass, WSL or an AWS free tier instance. It takes about 20 minutes and cannot harm your real machine.

- **Make a small disk:** `truncate -s 200M disk.img`, `mkfs.ext4 disk.img`, then `sudo mount -o loop disk.img /mnt`.
- **Fill it:** `sudo dd if=/dev/zero of=/mnt/big bs=1M count=300` and watch it stop with No space left on device.
- **Create the trap:** run `sudo tail -f /mnt/big > /dev/null &`, then `sudo rm /mnt/big`, and compare `df -h /mnt` with `du -sh /mnt`.
- **Find and fix:** use `sudo lsof -nP +L1` to find the process, truncate through `/proc/PID/fd/N`, and confirm df drops.
- **Clean up:** kill the tail process, `sudo umount /mnt` and delete disk.img.

---

## 12. Key Takeaways

- A disk can run out of blocks or inodes, and both give No space left on device.
- Always start with df -h and df -i, then drill down with du -xh --max-depth=1.
- If du is far below df, a process holds deleted files open; find them with lsof +L1 and truncate through /proc.
- Clean known targets only: journal, apt cache, old kernels, Docker images and build cache.
- Prevent repeats with logrotate, journald and Docker log limits, and an alert at 80%.
- Next up is **High CPU Usage**, which shows how to find the process eating your CPU, read load average correctly and fix the cause.
