# Disk Usage Monitoring

*Scripting › Real-World Automation*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-disk-usage-monitoring

Viraj was the only DevOps engineer at an edtech company in Hyderabad that ran online mock tests for engineering entrance exams. On the evening the national results came out, about 40,000 students logged in within the same hour to compare their mock scores with the real ones. At 7:42 PM the results API started returning 500 errors, and the support inbox filled up faster than anyone could read it.

Viraj logged in to the API server and found the 97 GB root disk at 100%. A developer had turned on debug logging two days earlier to chase a bug and forgotten to turn it off. The app wrote 31 GB of log in a single day, and once the disk filled, the app could not even create the small temporary files it needed for each request. The outage lasted 35 minutes. The monitoring dashboard had alerts for CPU and memory, but nothing for disk.

The painful part was that the disk had been filling steadily for two days. A ten line script would have warned Viraj on the first afternoon. This topic builds that script and the habits around it.

![Map of this topic. A black header node Disk Usage Monitoring points to six parts. Reading df properly, size, used, avail and Use%. A threshold script, warn at 80 and critical at 90. Inodes, the other way disks fill. Schedule and trend, cron and days left. Finding the culprit, du, find and lsof. And interview questions, what they really ask.](../images/scripting-disk-usage-monitoring/1796026104737-202784779.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Disk Usage Monitoring Means

> 💡 **In one line**
> 
> Disk usage monitoring is checking, on a schedule, how full each file system is in both space and inodes, alerting before it crosses a safe limit, and knowing how to find what is eating the space.

A full disk rarely announces itself. Databases stop accepting writes, apps fail to create temp files, package installs break and even SSH logins can fail when the shell cannot write history. Almost all of this is avoidable, because disks usually fill slowly over hours or days. These are the tools you will use.

| Command | What it answers | Typical use |
|---|---|---|
| df -hT | How full is each mounted file system? | First check in any incident |
| df -i | How many inodes (file slots) are left? | Many small files, disk shows free space |
| du -xh --max-depth=1 | Which folders use the most space? | Finding the culprit |
| find -size +1G | Which single files are huge? | Naming the exact files |
| lsof +L1 | Which deleted files are still held open? | df says full but du disagrees |
| journalctl --disk-usage | How much space do systemd journals take? | Checking log growth on systemd hosts |

---

## 2. Reading df Properly

`df` reports file systems, not folders. `-h` gives human sizes, `-T` adds the type, and `-x` hides types you never care about, like memory backed tmpfs.

```bash
df -hT -x tmpfs -x devtmpfs -x squashfs
```

This is Viraj's API server on Ubuntu 24.04 in AWS the evening before the outage; your device names will differ.

```plaintext
Filesystem      Type  Size  Used Avail Use% Mounted on
/dev/root       ext4   97G   83G  9.1G  91% /
/dev/nvme1n1    xfs   200G   61G  139G  31% /srv/uploads
/dev/nvme0n1p16 ext4  881M  155M  665M  19% /boot
/dev/nvme0n1p15 vfat  105M  6.1M   99M   6% /boot/efi
```

- **Size is more than Used plus Avail:** on ext4, about 5% of blocks are reserved for root by default. Normal users hit "No space left on device" before root does.
- **Use%:** is Used divided by Used plus Avail, rounded up. That is why 83 of 92.1 shows as 91%.
- **Separate mounts:** student answer sheet uploads live on their own 200 GB volume, so a full root disk does not touch them, and the other way round.

For scripts, pick exact columns with `--output` so you never have to guess which field is which.

```bash
df --output=target,pcent,ipcent -x tmpfs -x devtmpfs -x squashfs
```

```plaintext
Mounted on          Use% IUse%
/                    91%   23%
/srv/uploads         31%    1%
/boot                19%    1%
/boot/efi             6%     -
```

The `-` for `/boot/efi` is normal. FAT file systems do not have inodes in the Linux sense, so a script must handle that dash.

---

## 3. Inodes: The Other Way a Disk Fills

Every file and folder uses one **inode**, a small record that stores its owner, permissions and where its data lives. An ext4 file system gets a fixed number of inodes when it is created. Run out of inodes and you cannot create a single new file, even with gigabytes free.

A month after the results night, a different server of Viraj's showed 40% free space but the app logged "No space left on device". `df -i` explained it in one line:

```bash
df -i /
```

```plaintext
Filesystem      Inodes   IUsed IFree IUse% Mounted on
/dev/root      6451200 6451200     0  100% /
```

```bash
sudo find / -xdev -type f -printf '%h\n' | sort | uniq -c | sort -n | tail -3
```

*Counts files per folder on the root file system only. `-xdev` stops find from crossing into other mounts.*

```plaintext
  18342 /usr/lib/python3/dist-packages/botocore/data
  41207 /var/lib/dpkg/info
5901233 /var/lib/php/sessions
```

Nearly six million tiny PHP session files had never been cleaned up because the session cleanup job was disabled. Deleting old sessions freed the inodes at once.

---

## 4. Finding What Is Using the Space

When df says a disk is full, `du` tells you where. Start at the top of the mount and walk down the biggest folder each time.

```bash
sudo du -xh --max-depth=1 / 2>/dev/null | sort -h | tail -5
```

*`-x` stays on one file system, `--max-depth=1` shows only the first level, and `sort -h` sorts human sizes like 3.4G and 71G correctly.*

```plaintext
1.9G	/opt
3.4G	/usr
4.2G	/home
71G	/var
83G	/
```

```bash
sudo du -xh --max-depth=1 /var | sort -h | tail -3
sudo find /var/log -xdev -type f -size +1G -exec ls -lh {} +
```

```plaintext
3.1G	/var/cache
66G	/var/log
71G	/var
-rw-r----- 1 app app 29G Nov 27 23:59 /var/log/results-api/app.log.1
-rw-r----- 1 app app 31G Nov 28 19:40 /var/log/results-api/app.log
```

![Troubleshooting flow from top to bottom. A black start node says df -h shows 91%, root disk nearly full. Next, du -xh --max-depth=1 on root finds which top folder is big. Then drill into /var and then /var/log. A yellow node says find with -size +1G names the exact files. A yellow decision asks whether df and du agree. If yes, rotate or compress and fix the log settings. If no, run lsof +L1 to find files that were deleted but are still open.](../images/scripting-disk-usage-monitoring/1796026106300-34092457.png)

*Walk down from the mount to the exact file, and check for deleted open files when the numbers do not match.*

#### When df and du disagree

If someone runs `rm` on a log that a process still has open, the name disappears but the space stays used until the process closes it. du cannot see it, df still counts it.

```bash
sudo lsof +L1 2>/dev/null | head -3
```

```plaintext
COMMAND  PID USER   FD   TYPE DEVICE   SIZE/OFF NLINK   NODE NAME
java    2214  app    7w   REG  259,1 6442450944     0 524301 /var/log/results-api/debug.log (deleted)
```

Restart the process to release it, or empty the file through the process's file descriptor with `sudo truncate -s 0 /proc/2214/fd/7`. Next time, use `truncate -s 0` or logrotate instead of `rm` on a live log.

---

## 5. A Threshold Check Script

Here is the script Viraj now runs on every server. It checks space and inodes on every real mount, warns at 80%, goes critical at 90%, logs to syslog and posts to a team chat webhook.

```bash
#!/usr/bin/env bash
set -euo pipefail

WARN=80
CRIT=90
WEBHOOK_URL=$(< /etc/disk-check/webhook)
HOST=$(hostname)
status=0

while read -r target pcent ipcent; do
  used=${pcent%\%}
  iused=${ipcent%\%}
  [[ "$iused" == "-" ]] && iused=0
  level=""
  if (( used >= CRIT || iused >= CRIT )); then
    level="CRITICAL"
    status=2
  elif (( used >= WARN || iused >= WARN )); then
    level="WARNING"
    [[ $status -eq 0 ]] && status=1
  fi
  if [[ -n "$level" ]]; then
    msg="$level: $target on $HOST is ${used}% full, inodes ${iused}% used"
    logger -t disk-check "$msg"
    curl -fsS -m 10 -H 'Content-Type: application/json' \
      -d "{\"text\":\"$msg\"}" "$WEBHOOK_URL" >/dev/null \
      || logger -t disk-check "webhook post failed"
  fi
done < <(df --output=target,pcent,ipcent -x tmpfs -x devtmpfs -x squashfs -x overlay | tail -n +2)

exit "$status"
```

*/usr/local/bin/disk-check.sh. It passes shellcheck cleanly.*

- **${pcent%\%}:** strips the trailing percent sign so bash can compare numbers with `(( ))`.
- **tail -n +2:** skips the header line from df.
- **done < <(...):** feeds df into the loop without a pipe, so `status` keeps its value after the loop.
- **-x overlay:** skips Docker's overlay mounts, which repeat the host disk many times over.
- **exit codes 0, 1, 2:** OK, warning and critical, the same convention Nagios style checks use, so other tools can read the result.
- **webhook file:** the URL lives in a root only file, `/etc/disk-check/webhook`, with mode 600, not inside the script.

![How the check runs, from top to bottom. cron every 5 minutes runs disk-check.sh. df with --output prints target, pcent and ipcent. A yellow node compares each mount with 80 and 90 percent. Below 80, a grey node says stay quiet and exit 0. From 80 to 89, a WARNING goes to syslog and the webhook with exit 1. At 90 and above, a black CRITICAL node sends to syslog and the webhook with exit 2.](../images/scripting-disk-usage-monitoring/1796026105494-473530920.png)

*One df call, two thresholds, three possible outcomes.*

---

## 6. Scheduling the Check and Watching the Trend

A file in `/etc/cron.d` runs the check every 5 minutes and records the daily trend just after midnight. Files in this folder need a user column, here `root`.

```plaintext
*/5 * * * * root /usr/local/bin/disk-check.sh
5 0 * * * root /usr/local/bin/disk-trend.sh >> /var/log/disk-trend-report.log 2>&1
```

*/etc/cron.d/disk-check*

A single percentage tells you where you are. The trend tells you when you will hit the wall. This script stores one reading a day and works out the days left from the last eight readings.

```bash
#!/usr/bin/env bash
set -euo pipefail

CSV="/var/log/disk-trend.csv"
pct=$(df --output=pcent / | tail -n 1 | tr -d ' %')
echo "$(date +%F),$pct" >> "$CSV"

tail -n 8 "$CSV" | awk -F, '
  NR == 1 { first = $2 }
  END {
    if (NR < 2) { print "need two days of data"; exit }
    rate = ($2 - first) / (NR - 1)
    if (rate <= 0) { print "disk not growing"; exit }
    printf "growing %.1f%% a day, about %d days left\n", rate, (100 - $2) / rate
  }'
```

*/usr/local/bin/disk-trend.sh. With readings from 52% to 66% over eight days it prints the line below.*

```plaintext
growing 2.0% a day, about 17 days left
```

> **Note**
> 
> Scripts are perfect for a handful of servers. At larger scale the same idea lives in proper tools: the Prometheus node exporter exposes `node_filesystem_avail_bytes` and you can alert with `predict_linear`, and the Amazon CloudWatch agent publishes a `disk_used_percent` metric you can alarm on.

---

## 7. Viraj's Disk, Handled Properly

Here is how the results night would have gone with the new setup, and how Viraj cleaned up the real incident.

1. **Day one, 3 PM:** root crosses 80%, and the team chat gets *WARNING: / on results-api-1 is 81% full, inodes 23% used*.
2. **Look, do not guess:** `du -xh --max-depth=1` down to `/var/log/results-api`, and `find -size +1G` names `app.log`.
3. **Fix the cause:** set the log level back to INFO and restart the API, so the growth stops.
4. **Free space safely:** compress `app.log.1` with `gzip` instead of deleting the live file, which cut 29 GB to about 2 GB.
5. **Stop it returning:** add a logrotate rule with `daily`, `rotate 7`, `compress` and `maxsize 2G`.
6. **Confirm:** `df -h /` back at 38%, and the trend report shows the line flattening.

> 💡 **What changed**
> 
> The disk was the same size and the app had the same bug. The difference was a two day head start. A warning at 80% turns a 35 minute outage in front of 40,000 students into a ten minute fix in the middle of a normal afternoon.

---

## 8. Common Myths

**✅ Pros**

- Reality: a disk can be completely unusable with free space if it runs out of inodes.
- Reality: deleting an open log frees nothing until the process lets go of the file.
- Reality: alert at 80% so there is time to act, and treat 90% as urgent.
- Reality: knowing the growth rate matters more than today's number.

**❌ Cons**

- Myth: if df -h shows free space, the disk cannot be full.
- Myth: rm on a big log file always frees the space at once.
- Myth: an alert at 98% is enough warning.
- Myth: a disk at 70% is always safe.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Checking only space, not inodes | Small file floods go unnoticed | Read IUse% too, with df -i or --output=ipcent |
| Running du on / without -x | It walks into /proc and network mounts and takes forever | Use du -x so it stays on one file system |
| Using % in a crontab line | cron treats % as a newline, and the command breaks | Put the logic in a script, or escape it as \% |
| Alerting every 5 minutes for the same disk | People mute the channel and miss real alerts | Store the last level in a state file and alert only on change |
| Parsing plain df output by column number | Long device names wrap and shift columns | Use df --output or df -P |

---

## 10. Interview Questions on This Topic

Disk questions are favourites because every engineer has met a full disk.

| Question | What a strong answer includes |
|---|---|
| A disk shows 100%. What do you do? | df -h, then du -xh --max-depth=1 down the tree, find large files, fix the cause, then free space safely |
| df shows space but writes fail. Why? | Inodes exhausted, check df -i; or a read only remount after errors |
| df and du show different usage. Why? | Deleted files still open, find them with lsof +L1, restart or truncate |
| How would you alert on disk usage? | Scheduled script or agent, space and inode thresholds, warn and critical levels, trend based prediction |
| Why is Size more than Used plus Avail? | ext4 reserves about 5% for root by default |

#### A weak answer and a strong one

> I would log in, find big files and delete them to free space.

> I would check df -h and df -i first, because a disk can fill on space or on inodes. Then du -xh --max-depth=1 to walk down to the biggest folder, and find with -size to name the files. If df and du disagree I look for deleted open files with lsof +L1. I fix the cause, like a log level, and free space with compression or logrotate instead of rm on live files. To prevent it, a cron script warns at 80% and goes critical at 90%, with a daily trend that estimates days left.

The strong answer covers inodes, the df and du mismatch, the root cause and prevention, which is exactly what interviewers probe for.

---

## 11. Try This Today

Use any Ubuntu VM, WSL or a free tier cloud instance. It takes about 25 minutes.

- **Look around:** run `df -hT -x tmpfs` and `df -i`, and write down your biggest mount and its IUse%.
- **Find the biggest folder:** run `sudo du -xh --max-depth=1 / | sort -h | tail -5` and drill down twice.
- **Fill a test disk safely:** create a small loop file system with `truncate -s 200M /tmp/disk.img`, `mkfs.ext4 -F /tmp/disk.img`, `sudo mkdir -p /mnt/test` and `sudo mount -o loop /tmp/disk.img /mnt/test`, then fill most of it with `sudo fallocate -l 160M /mnt/test/big`.
- **Run the check:** save the threshold script, point the webhook file at a free test endpoint such as webhook.site, run it, and see a WARNING or CRITICAL message for `/mnt/test`.
- **Clean up:** `sudo umount /mnt/test` and `rm /tmp/disk.img`.

---

## 12. Key Takeaways

- Check both space with df -h and inodes with df -i; a disk can fill either way.
- Walk down with du -xh --max-depth=1 and name the files with find -size before deleting anything.
- If df and du disagree, look for deleted but open files with lsof +L1.
- A small cron script with 80% and 90% thresholds and a webhook gives you hours or days of warning.
- Track the trend, because days left matters more than today's percentage.
- Next up is **API Calls (curl)**, which shows how scripts talk to web APIs like the webhook this alert posts to.
