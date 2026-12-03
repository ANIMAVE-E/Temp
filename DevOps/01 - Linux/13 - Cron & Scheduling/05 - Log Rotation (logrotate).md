# Log Rotation (logrotate)

*Linux › Cron & Scheduling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-log-rotation-logrotate

Anika worked as a site reliability engineer at a cloud kitchen startup in Pune that ran six nginx servers in front of its ordering app. Each server had a 50 GB disk. On a Saturday at 8:40 PM, right in the dinner rush, one server started returning 500 errors. Anika logged in and found the root disk at 100%. The culprit was `/var/log/nginx/access.log`, a single file of 41 GB that nobody had looked at in weeks.

A teammate had once deleted an old access log by hand, but nginx still had it open, so the space never came back. A custom rule copied from a blog had a typo in the path and had never matched anything. In the 18 minutes it took to fix, roughly 3,200 orders failed and the support team spent the next day issuing refunds. The fix that night was a quick truncate. The real fix, which this lesson builds step by step, was a logrotate setup that keeps every log small, compressed and predictable.

![Map of this topic. A black header node reads Log Rotation (logrotate) and points to a dashed box with six parts. Top row: what rotation means, rename, compress and delete, in yellow. How a run works, timer, config and state file. Writing a rule, the directives that matter. Bottom row: testing rules safely with logrotate -d and -f, in yellow. Anika's dinner rush, a 41 GB access log. Interview questions, what they really ask, in grey.](../images/linux-log-rotation-logrotate/1796022497708-883982899.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Log Rotation Means

> 💡 **In one line**
> 
> Log rotation is the routine of closing off a growing log file, renaming it, compressing older copies and deleting the oldest, so logs stay useful without ever filling the disk; on Linux the standard tool for this is logrotate.

Most programs simply append to a file forever. A busy nginx server can write 2 to 5 GB of access logs a day. Without rotation, the file only grows, searches get slower and one day the disk fills up and the whole server stops writing anything, including the database and the app.

**logrotate** solves this with a small set of rules per log: how often to rotate, how many old copies to keep, whether to compress them and what to run after rotating. It comes preinstalled on Ubuntu, Debian, RHEL, Rocky Linux and Amazon Linux, and most packages like nginx, apache, rsyslog and MySQL drop their own rule into `/etc/logrotate.d/` when you install them.

> A log that is never rotated is a disk outage that has not happened yet.

---

## 2. How a logrotate Run Works

logrotate is not a daemon. It is a command that runs, does its work and exits. Something has to start it on a schedule. On modern distributions that is a systemd timer called `logrotate.timer`; older systems used `/etc/cron.daily/logrotate`.

![Three rows showing one logrotate run. Top row from left to right: the timer fires once a day. logrotate starts and reads its config. It checks each log for age, size and state, highlighted in yellow. An arrow drops to the second row: it renames access.log to access.log.1. It shifts old files, compressing them with gzip and deleting extras. It makes a new empty file with mode 0640. An arrow drops to the third row: postrotate, where nginx gets the USR1 signal, in yellow. Final black node: the result, nginx writes a fresh file.](../images/linux-log-rotation-logrotate/1796022498565-237597868.png)

*One run of logrotate, from the timer firing to nginx writing into a brand new file.*

- **/etc/logrotate.conf:** the main config with global defaults such as `weekly` and `rotate 4`, plus the line `include /etc/logrotate.d`.
- **/etc/logrotate.d/:** one file per app. Rules here override the global defaults for the logs they name.
- **State file:** remembers when each log was last rotated. It is `/var/lib/logrotate/status` on Ubuntu and Debian and `/var/lib/logrotate/logrotate.status` on RHEL family systems.

Check the timer first. The output below is from an Ubuntu 24.04 server; your dates will differ.

```bash
systemctl list-timers logrotate.timer
grep -v '^#' /etc/logrotate.conf | grep -v '^$'
```

*The first command shows when logrotate last ran and when it runs next. The second prints the global config without comments and blank lines.*

```plaintext
NEXT                        LEFT LAST                        PASSED UNIT            ACTIVATES
Tue 2026-12-01 00:00:00 IST  13h Mon 2026-11-30 00:00:04 IST     10h ago logrotate.timer logrotate.service

1 timers listed.
weekly
su root adm
rotate 4
create
include /etc/logrotate.d
```

---

## 3. Reading a Real Rule: the nginx Default

The best way to learn the syntax is to read a rule that ships with a package. This is `/etc/logrotate.d/nginx` as installed on Ubuntu 24.04.

```plaintext
/var/log/nginx/*.log {
	daily
	missingok
	rotate 14
	compress
	delaycompress
	notifempty
	create 0640 www-data adm
	sharedscripts
	prerotate
		if [ -d /etc/logrotate.d/httpd-prerotate ]; then \
			run-parts /etc/logrotate.d/httpd-prerotate; \
		fi \
	endscript
	postrotate
		invoke-rc.d nginx rotate >/dev/null 2>&1
	endscript
}
```

*The default nginx rule on Ubuntu 24.04. A path or glob, then directives inside braces.*

- **daily:** rotate once a day. Other choices are `hourly`, `weekly`, `monthly` and `yearly`.
- **rotate 14:** keep 14 old files; the 15th oldest is deleted.
- **compress and delaycompress:** gzip old files, but leave the newest one, `access.log.1`, uncompressed for one more cycle in case a process is still writing to it.
- **missingok and notifempty:** do not complain if the file is missing, and skip rotation when it is empty.
- **create 0640 www-data adm:** after renaming, make a new empty file with this mode, owner and group.
- **sharedscripts:** run the postrotate script once for the whole glob, not once per matching file.
- **postrotate ... endscript:** shell commands run after rotation. Here they ask nginx to reopen its log files.

---

## 4. Writing Your Own Rule

Anika's app, a Node.js service called orders-api, writes to `/var/log/orders-api/app.log` and cannot reopen its file on a signal. It needs a rule of its own.

```plaintext
/var/log/orders-api/*.log {
    daily
    maxsize 1G
    rotate 10
    maxage 14
    compress
    delaycompress
    missingok
    notifempty
    dateext
    dateformat -%Y%m%d-%s
    copytruncate
    su ordersapi ordersapi
}
```

*/etc/logrotate.d/orders-api: daily rotation, or sooner once a file passes 1 GB, at most 10 old files and none older than 14 days.*

- **maxsize 1G:** rotate early when the file passes 1 GB, even if a day has not passed. logrotate only notices this when it runs, which is why the next section makes it run every hour.
- **size 1G:** a different directive: rotate whenever the file is bigger than 1 GB and ignore the time schedule completely. Use one or the other, not both.
- **maxage 14:** delete rotated files older than 14 days, even if fewer than 10 exist.
- **dateext with dateformat:** name old files like `app.log-20261130-1796015640` instead of `app.log.1`. Adding `%s` keeps names unique when rotating more than once a day.
- **copytruncate:** copy the file, then empty the original in place, so the app keeps writing to the same open file.
- **su ordersapi ordersapi:** rotate as this user and group, which logrotate requires when the log folder is writable by a non root user.

> **Note**
> 
> Lines written between the copy and the truncate in copytruncate can be lost. For a busy app that is usually a handful of lines. If you cannot accept that, make the app reopen its log or log to stdout instead.

![Decision flow for choosing a rotation method. A yellow question at the top asks whether the app can reopen its log on a signal or a reload. If yes, a black node says use create plus a postrotate signal. If no, a second yellow question asks whether you can lose a few lines during the copy. If yes, use copytruncate, which copies and then empties the file. If no, log to stdout and let journald or the container runtime keep it.](../images/linux-log-rotation-logrotate/1796022499462-983937757.png)

*Pick create when the app can reopen its file, and copytruncate only when it cannot.*

---

## 5. Testing Rules Without Breaking Anything

Never wait until midnight to find out a rule is wrong. logrotate has a debug mode that reads the config and prints its decisions without touching a single file.

```bash
sudo logrotate -d /etc/logrotate.d/orders-api
```

*`-d` means debug. It implies verbose output and changes nothing.*

```plaintext
warning: logrotate in debug mode does nothing except printing debug messages!  Consider using verbose mode (-v) instead if this is not what you want.

reading config file /etc/logrotate.d/orders-api
Reading state from file: /var/lib/logrotate/status
Handling 1 logs

rotating pattern: /var/log/orders-api/*.log  after 1 days empty log files are not rotated, log files >= 1073741824 are rotated earlier, (10 rotations), old logs are removed
switching euid from 0 to 999 and egid from 0 to 999
considering log /var/log/orders-api/app.log
  Now: 2026-11-30 10:42
  Last rotated at 2026-11-30 00:00
  log does not need rotating (log has been already rotated)
```

*Trimmed output on Ubuntu 24.04 with logrotate 3.21. The wording changes slightly between versions.*

When the dry run looks right, force one real rotation and check the result.

```bash
sudo logrotate -v -f /etc/logrotate.d/orders-api
ls -lh /var/log/orders-api/
```

*`-f` forces rotation even if the schedule says it is not due. `-v` prints what it does.*

```plaintext
total 509M
-rw-r----- 1 ordersapi ordersapi    0 Nov 30 10:44 app.log
-rw-r----- 1 ordersapi ordersapi 412M Nov 30 10:44 app.log-20261130-1796015640
-rw-r----- 1 ordersapi ordersapi  97M Nov 30 00:00 app.log-20261130-1795977004.gz
```

If logrotate errors with *skipping because parent directory has insecure permissions*, the folder is group or world writable. Add the `su` line shown above rather than loosening the folder further.

---

## 6. Rotating More Often Than Once a Day

Writing `hourly` or `maxsize` in a rule is not enough on its own, because the timer still starts logrotate only once a day. For busy servers, make the timer fire every hour with a systemd override.

```bash
sudo systemctl edit logrotate.timer
```

*Opens an override file for the timer. Add the three lines below, save and exit.*

```plaintext
[Timer]
OnCalendar=
OnCalendar=hourly
```

*The empty `OnCalendar=` clears the default daily schedule before setting the new one.*

```bash
sudo systemctl daemon-reload
sudo systemctl restart logrotate.timer
systemctl list-timers logrotate.timer
```

```plaintext
NEXT                        LEFT LAST                        PASSED UNIT            ACTIVATES
Mon 2026-11-30 11:00:00 IST  14min Mon 2026-11-30 10:00:02 IST  45min ago logrotate.timer logrotate.service

1 timers listed.
```

Running hourly does not mean every log rotates hourly. A `daily` rule still rotates once a day; the hourly run only lets `maxsize` and `hourly` rules react in time.

---

## 7. Directive Reference

| Directive | What it does | Typical value |
|---|---|---|
| daily / weekly / monthly / hourly | How often to rotate | daily for web and app logs |
| rotate N | How many old files to keep | 7 to 30 |
| maxsize / size / minsize | Size based triggers and limits | maxsize 500M or 1G |
| compress / delaycompress | gzip old files, skip the newest one | Both, for most apps |
| create mode owner group | Make a fresh empty file after renaming | create 0640 www-data adm |
| copytruncate | Copy then empty the file in place | Apps that cannot reopen logs |
| postrotate / endscript | Commands after rotation | Send USR1 or reload the service |
| sharedscripts | Run scripts once per rule, not per file | Any rule with a glob |
| missingok / notifempty | Tolerate missing or empty files | Almost always on |
| maxage N | Delete rotated files older than N days | 14 or 30 |
| su user group | Rotate as this user and group | When the folder is not root owned |

---

## 8. Anika's Dinner Rush, Fixed Properly

Here is what Anika did on the Monday after the outage, on all six servers, in about an hour.

1. **Free space safely:** `sudo truncate -s 0 /var/log/nginx/access.log` instead of deleting a file nginx still had open.
2. **Find the broken rule:** `sudo logrotate -d /etc/logrotate.conf` showed the custom rule pointed at `/var/log/ngnix/`, a typo, so it never matched.
3. **Remove the duplicate:** deleted that rule and kept the packaged `/etc/logrotate.d/nginx`, adding `maxsize 2G` to it.
4. **Add the app rule:** created `/etc/logrotate.d/orders-api` with `copytruncate`, as shown earlier.
5. **Run it hourly:** overrode `logrotate.timer` with `OnCalendar=hourly`.
6. **Prove it:** forced one rotation with `-f` and confirmed new files and a working postrotate.
7. **Watch it:** added a disk alert at 80% so the next surprise is a warning, not an outage.

```bash
sudo logrotate -v -f /etc/logrotate.d/nginx
sudo ls -lh /var/log/nginx/
df -h /
```

*Force a rotation for nginx, list the files and check the disk.*

```plaintext
total 2.3G
-rw-r----- 1 www-data adm    0 Dec  1 10:12 access.log
-rw-r----- 1 www-data adm 1.9G Dec  1 10:12 access.log.1
-rw-r----- 1 www-data adm 214M Nov 30 23:59 access.log.2.gz
-rw-r----- 1 www-data adm  12K Dec  1 10:12 error.log
-rw-r----- 1 www-data adm  96K Dec  1 10:12 error.log.1
Filesystem      Size  Used Avail Use% Mounted on
/dev/root        49G   15G   34G  31% /
```

*Output on one of Anika's servers the next morning; your sizes will differ.*

Access logs compress very well, often 8 to 10 times, because they repeat the same patterns. A 1.9 GB file became about 214 MB after gzip. The disk has stayed near 31% ever since, through two festival sales.

> 💡 **What changed**
> 
> Anika did not buy bigger disks. Every log on the box now has an owner rule, a size limit and a fixed number of old copies, and logrotate checks them every hour. Disk use became a flat line instead of a slope.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: logrotate only touches files that a rule names; a new app needs its own rule.
- Reality: deleting an open log does not free space until the process closes it.
- Reality: maxsize only works as often as logrotate runs, so busy servers need an hourly timer.
- Reality: create plus a reopen signal loses nothing; copytruncate can drop a few lines.

**❌ Cons**

- Myth: logrotate rotates everything under /var/log automatically.
- Myth: rm on a huge log file frees the disk straight away.
- Myth: writing maxsize 1G is enough to stop a file growing past 1 GB.
- Myth: copytruncate is always the safest choice.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Typo in the log path | The rule matches nothing and logs grow forever | Run logrotate -d and read which files it considers |
| Two rules for the same file | logrotate reports duplicate log entry errors and may skip it | Keep one rule per log, edit the packaged one |
| No postrotate for nginx or apache | The server keeps writing into access.log.1 | Send USR1 or use the packaged rule |
| Forgetting compress | 14 days of raw logs can still fill the disk | Add compress and delaycompress |
| Testing only with -f | A forced run hides schedule and state mistakes | Use -d first, then -f once |

---

## 10. Interview Questions on This Topic

Disk full incidents are a favourite interview story, and logrotate is where the follow up questions go.

| Question | What a strong answer includes |
|---|---|
| How does logrotate run? | Not a daemon; logrotate.timer or cron.daily, logrotate.conf, logrotate.d, state file |
| create vs copytruncate? | create needs the app to reopen its file; copytruncate can lose lines |
| Why delaycompress? | The newest rotated file may still be written to, so compress it next cycle |
| size vs maxsize? | size ignores time; maxsize rotates early but still on schedule |
| How do you test a rule? | logrotate -d for a dry run, then -v -f once, then check files |
| Disk full but you deleted the log? | Process still holds it open; lsof +L1, restart or truncate |

#### A weak answer and a strong one

> logrotate deletes old logs every day so the disk does not get full.

> logrotate runs from logrotate.timer and applies rules from /etc/logrotate.d. For nginx I keep the packaged rule with create and a postrotate USR1 so nginx reopens its files, and for apps that cannot reopen I use copytruncate and accept a few lost lines. I set maxsize and run the timer hourly on busy servers, and I always test with logrotate -d first. That setup fixed a 41 GB access log that took down one of our servers in a dinner rush.

The strong answer explains how logrotate is scheduled, compares two rotation methods, shows how to test a rule and ends with a real incident.

---

## 11. Try This Today

Practise on a free tier Ubuntu instance, a local VM or WSL. It takes about 15 minutes.

- **Make a log:** `sudo mkdir -p /var/log/demo` then `seq 1 500000 | sudo tee /var/log/demo/app.log >/dev/null`.
- **Write a rule:** create `/etc/logrotate.d/demo` with `daily`, `rotate 3`, `compress`, `delaycompress`, `missingok` and `notifempty`.
- **Dry run:** `sudo logrotate -d /etc/logrotate.d/demo` and read every line it prints.
- **Rotate for real:** run `sudo logrotate -v -f /etc/logrotate.d/demo` three times, adding lines in between, and watch `app.log.1` become `app.log.2.gz`.
- **Check the timer:** `systemctl list-timers logrotate.timer` and note when the next real run happens.

---

## 12. Key Takeaways

- logrotate is a command started by logrotate.timer, not a daemon, and it reads logrotate.conf plus every file in /etc/logrotate.d.
- A rule names a path and sets how often to rotate, how many copies to keep and whether to compress them.
- Use create with a postrotate reopen signal when the app supports it, and copytruncate only when it does not.
- maxsize needs logrotate to run often, so busy servers get an hourly timer.
- Always test with logrotate -d before forcing a real rotation with -f.
- Next up is **df**, which shows how full each file system is, the first command to run when you suspect logs are eating the disk.
