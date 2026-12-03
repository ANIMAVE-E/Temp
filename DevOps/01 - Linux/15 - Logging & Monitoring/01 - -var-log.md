# /var/log

*Linux › Logging & Monitoring*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-varlog

Saanvi had just moved from an Ubuntu shop to an insurance tech company in Hyderabad, where the claims platform ran on Rocky Linux 9 servers. On the third day, at 7:15 AM, the support lead called. The claims API on `claims-prod-2` had restarted 14 times overnight, and about 3,800 claim submissions had failed between 1 AM and 7 AM.

Saanvi connected and did what years on Ubuntu had taught: `less /var/log/syslog`. The answer was `No such file or directory`. Thirty five minutes went into guessing file names and scrolling the wrong logs while the API kept crashing. To make the week harder, the compliance team also wanted a list of everyone who had logged in to production over the last month, by Friday. Both answers were sitting in `/var/log` the whole time. Saanvi just did not know where.

![Map of this topic. A black header node reads /var/log and points to a dashed box with six parts. Top row: what /var/log is, the server's diary, in yellow. Files that matter, Ubuntu vs RHEL names. Reading logs with tail, less, grep and awk. Bottom row: where to look first, from symptom to file, in yellow. Access and disk space, the adm group, root and du. Interview questions, what they really ask, in grey.](../images/linux-varlog/1796022946424-856782484.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What /var/log Actually Is

> 💡 **In one line**
> 
> /var/log is the standard Linux directory where the system logger, services and most server software write their log files, so it is the first place to look when you need to know what happened on a machine, and when.

The Filesystem Hierarchy Standard puts data that changes while the system runs under `/var`, short for variable. Logs live in `/var/log`. Some files are written by the system logger, some by programs like nginx or your own service, and a few are binary records that need special commands.

Most log files are plain text with one event per line. Each line carries a timestamp, a host name, the program that wrote it and a message. Once you know which file holds which kind of event, a 35 minute hunt becomes a 2 minute check.

---

## 2. The Files That Matter

This is where Saanvi got stuck. The two big distribution families use different names for the same things.

| What you want | Ubuntu and Debian | RHEL, Rocky, AlmaLinux | What is inside |
|---|---|---|---|
| General system messages | /var/log/syslog | /var/log/messages | Services, systemd, kernel, most daemons |
| Logins, sudo, SSH | /var/log/auth.log | /var/log/secure | Accepted and failed logins, sudo commands |
| Kernel only | /var/log/kern.log | Inside messages | Drivers, disk errors, OOM kills |
| Scheduled jobs | Inside syslog | /var/log/cron | Every cron job that started |
| Package changes | /var/log/dpkg.log, /var/log/apt/ | /var/log/dnf.log, dnf.rpm.log | What was installed or upgraded |
| Security audit trail | /var/log/audit/ if auditd is installed | /var/log/audit/audit.log | Detailed auditd records |
| Login history (binary) | wtmp, btmp | wtmp, btmp | Read with last and lastb |

Two more things change between systems. Ubuntu 24.04 writes timestamps like `2026-11-30T03:12:44.512304+05:30`, while RHEL 9 keeps the classic `Nov 30 03:12:44` style. And some newer images, such as Amazon Linux 2023 and recent Debian, do not install rsyslog at all, so these text files are missing and only the systemd journal has the events.

Here is the directory on Saanvi's server, from Rocky Linux 9 on EC2. Your list depends on what is installed.

```bash
ls /var/log
```

```plaintext
audit     cloud-init.log         dnf.log      messages           sssd
boot.log  cloud-init-output.log  dnf.rpm.log  messages-20261122  tuned
btmp      cron                   hawkey.log   private            wtmp
chrony    cron-20261122          lastlog      secure
claims    dnf.librepo.log        maillog      secure-20261122
```

*Files ending in a date such as messages-20261122 are older copies. RHEL rotates logs weekly by default and adds the date to the name.*

---

## 3. How Logs Get There

There are two paths into `/var/log`, and mixing them up is the most common reason people search the wrong file.

![How logs reach /var/log. The kernel, with OOM kills and disk errors, and systemd services, with their stdout and stderr, both feed systemd-journald, which collects everything and is highlighted in yellow. journald passes messages to rsyslog, also yellow, which sorts them by facility and writes the text files messages, secure and syslog, shown in black. Separately, apps with their own files such as nginx and claims-api write straight into their own folders like /var/log/nginx and /var/log/claims, also shown in black.](../images/linux-varlog/1796022947302-717596037.png)

*System events flow through journald and rsyslog. Many apps write their own files directly.*

- **Through the system logger:** the kernel and systemd services send events to `systemd-journald`. rsyslog reads them and writes text files according to its rules. Whether the journal itself is kept on disk depends on the distribution; the journalctl topic covers that.
- **Straight from the app:** nginx, PostgreSQL, Tomcat and many custom services open their own files under `/var/log/<app>/`. Those lines never reach `messages` or `syslog`.

---

## 4. Reading Logs Without Drowning

You almost never read a log from the top. These are the commands you will use every day. Outputs are from `claims-prod-2` on the morning of the incident.

#### The end of a file, and following it live

```bash
sudo tail -n 4 /var/log/messages
sudo tail -f /var/log/claims/app.log
```

*`tail -n` prints the last lines. `tail -f` keeps printing new lines as they arrive until you press Ctrl+C.*

```plaintext
Nov 30 06:58:02 claims-prod-2 kernel: Out of memory: Killed process 48211 (java) total-vm:9823412kB, anon-rss:7312844kB, file-rss:0kB, shmem-rss:0kB, UID:1001 pgtables:15124kB oom_score_adj:0
Nov 30 06:58:02 claims-prod-2 systemd[1]: claims.service: A process of this unit has been killed by the OOM killer.
Nov 30 06:58:02 claims-prod-2 systemd[1]: claims.service: Failed with result 'oom-kill'.
Nov 30 06:58:12 claims-prod-2 systemd[1]: claims.service: Scheduled restart job, restart counter is at 14.
```

Four lines tell the full story. The kernel ran out of memory and killed the Java process, systemd noticed and restarted it, and this had now happened 14 times.

#### Searching across current and old files

```bash
sudo grep -c 'Out of memory' /var/log/messages /var/log/messages-20261122
sudo less +G /var/log/messages
```

*`grep -c` counts matches per file. `less +G` opens at the end; press `?` to search backwards and `F` to follow like tail.*

```plaintext
/var/log/messages:14
/var/log/messages-20261122:0
```

On Ubuntu, older logs are gzipped, such as `syslog.2.gz`. Use `zgrep`, `zcat` or `zless` to read them without unpacking. On RHEL, rotated files stay plain text by default, so normal grep works.

#### Turning lines into answers

The compliance request needed every successful SSH login. In the classic format, the ninth field of an `Accepted` line is the user name.

```bash
sudo grep -h 'Accepted' /var/log/secure* | awk '{print $9}' | sort | uniq -c | sort -rn
```

*Combines the current and rotated secure files, keeps successful logins and counts them per user.*

```plaintext
    212 deploy
     41 saanvi
     17 rohit
      3 ec2-user
```

---

## 5. Where to Look First

During an incident, start from the symptom, not from the biggest file.

![A decision diagram. A black node asks what went wrong and branches into three white nodes: service died or keeps restarting, who logged in or ran sudo, and requests failing with 502, 504 or slow responses. Each leads to a yellow node with the file to read first: for a dead service, messages or syslog and then the app folder. For logins, secure or auth.log plus the last and lastb commands. For failing requests, the nginx error.log and then access.log.](../images/linux-varlog/1796022948004-604750390.png)

*Match the symptom to the file and you skip most of the searching.*

| Symptom | Read this first | Then |
|---|---|---|
| Service crashed or restarting | messages or syslog | The app's own folder |
| Suspicious login or change | secure or auth.log | last, sudo lastb, audit.log |
| 502 or 504 from the site | /var/log/nginx/error.log | access.log and the app log |
| Disk or hardware errors | messages or kern.log | dmesg |
| Something changed after an update | dnf.log or apt/history.log | messages around that time |
| Instance boot script failed | cloud-init-output.log | cloud-init.log |

---

## 6. Access, Binary Logs and Disk Space

#### Who can read the logs

Logs hold user names, IP addresses and sometimes tokens, so they are locked down. The rules differ by family.

```bash
ls -l /var/log/messages /var/log/secure
```

```plaintext
-rw-------. 1 root root 4182233 Nov 30 07:16 /var/log/messages
-rw-------. 1 root root  391842 Nov 30 07:14 /var/log/secure
```

*On Rocky Linux 9 these files are readable only by root, so you need sudo. The dot after the permissions means an SELinux context is set.*

On Ubuntu, `syslog` and `auth.log` are owned by `syslog:adm` with mode 640. Adding a user to the `adm` group gives read access to them without full root.

#### Binary login records

```bash
last -n 3
sudo lastb -n 3
```

*`last` reads `wtmp` for successful logins and reboots. `lastb` reads `btmp` for failed ones. Running cat on these files prints garbage.*

```plaintext
saanvi   pts/0        10.20.4.15       Mon Nov 30 07:16   still logged in
deploy   pts/1        10.20.1.8        Mon Nov 30 02:05 - 02:07  (00:02)
reboot   system boot  5.14.0-503.14.1. Sun Nov 22 03:00   still running

wtmp begins Sun Nov  1 00:00:01 2026
admin    ssh:notty    203.0.113.77     Mon Nov 30 06:41 - 06:41  (00:00)
root     ssh:notty    203.0.113.77     Mon Nov 30 06:41 - 06:41  (00:00)
ubuntu   ssh:notty    198.51.100.23    Mon Nov 30 05:12 - 05:12  (00:00)

btmp begins Sun Nov  1 00:00:02 2026
```

#### Keeping the folder from filling the disk

```bash
sudo du -sh /var/log/* 2>/dev/null | sort -h | tail -3
```

```plaintext
86M	/var/log/audit
412M	/var/log/messages
2.3G	/var/log/claims
```

logrotate, which you met in the cron module, keeps these files in check. Never `rm` a log that a process still has open; the space is not freed until the process lets go. Truncate it with `sudo truncate -s 0 file` or rotate it instead. Many hardening guides, such as the CIS benchmarks, also recommend a separate partition for `/var/log` so runaway logs cannot fill the root disk.

> **Note**
> 
> A log line is evidence. During a security incident, copy the relevant files somewhere safe before anyone rotates, truncates or restarts anything.

---

## 7. Saanvi's Morning, Replayed Properly

Two days later Saanvi wrote a runbook. In a drill on a staging server, the same failure was explained in under 3 minutes.

1. **Know the family:** `cat /etc/os-release`, then use `messages` and `secure` on RHEL, `syslog` and `auth.log` on Ubuntu.
2. **Read the end first:** `sudo tail -n 50 /var/log/messages` showed the OOM kills right away.
3. **Confirm the pattern:** `grep -c` across current and rotated files showed 14 kills, all since 1 AM.
4. **Check the app log:** `/var/log/claims/app.log` showed a nightly batch job loading every open claim into memory.
5. **Fix the cause:** the team paged the batch query and lowered the Java heap from 7 GB to 5 GB on the 8 GB server.
6. **Answer compliance:** the awk pipeline on `secure*` plus `last` produced the login report in minutes.

```bash
#!/usr/bin/env bash
set -euo pipefail

if [ -f /var/log/messages ]; then
  SYS=/var/log/messages
  AUTH=/var/log/secure
else
  SYS=/var/log/syslog
  AUTH=/var/log/auth.log
fi

echo "== OOM kills =="
grep -E 'Out of memory|oom-kill' "$SYS" | tail -5 || true

echo "== Services that failed =="
grep 'Failed with result' "$SYS" | tail -5 || true

echo "== SSH logins in the current file =="
grep -c 'Accepted' "$AUTH" || true

echo "== Biggest items in /var/log =="
du -sh /var/log/* 2>/dev/null | sort -h | tail -5
```

*logtriage.sh: the first 30 seconds of the runbook. It picks the right file names for Ubuntu or RHEL. Run it with sudo.*

> 💡 **What changed**
> 
> Nothing about the server or the tools. Saanvi already knew tail and grep. What changed was knowing that the same kind of event lives in a different file on each distribution family, and starting from the symptom instead of scrolling the largest log.

The claims API has not restarted since, and the compliance report went in on Wednesday, two days early.

---

## 8. Common Myths

**✅ Pros**

- Reality: Ubuntu writes syslog, but RHEL writes messages, and some images have neither.
- Reality: many apps write only to their own folder, never to the system log.
- Reality: deleting a log a process holds open frees no space until the process lets go.
- Reality: rotated files hold the history, so search them too.

**❌ Cons**

- Myth: every Linux server has /var/log/syslog.
- Myth: if something happened, it will be in the main system log.
- Myth: rm on a huge log always frees the disk immediately.
- Myth: the current log file has everything you need.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Assuming Ubuntu file names everywhere | Minutes lost on RHEL servers | Check /etc/os-release, then use the right names |
| Scrolling a huge file with cat | The terminal floods and the clue scrolls past | Use tail, less +G and grep |
| Searching only the current file | Older events are missed | Include rotated files with a glob or zgrep |
| Reading wtmp or btmp with cat | Unreadable binary output | Use last and lastb |
| Deleting an open log to free space | Space is not freed | Truncate or rotate it |

---

## 10. Interview Questions on This Topic

Log questions show quickly whether a candidate has really debugged a server.

| Question | What a strong answer includes |
|---|---|
| Where are SSH logins logged? | auth.log on Ubuntu, secure on RHEL, plus last and lastb |
| A service keeps restarting. Which logs do you read? | messages or syslog for OOM and systemd lines, then the app's own log |
| Why might /var/log/syslog be missing? | RHEL uses messages; some images ship without rsyslog and use only the journal |
| How do you search old compressed logs? | zgrep, zcat, zless, and include rotated files |
| Why can a normal user not read the logs? | Root only on RHEL, syslog:adm 640 on Ubuntu, add to adm |

#### A weak answer and a strong one

> All the logs are in /var/log/syslog. I open it and look for errors.

> It depends on the distribution. On Ubuntu I check syslog and auth.log, on RHEL messages and secure, and apps like nginx keep their own folders. I start from the symptom: for a restarting service I tail messages for OOM and systemd lines, then read the app log. I once traced 14 overnight restarts to OOM kills in /var/log/messages in a few minutes.

The strong answer knows the family differences, has an order of attack and ends with a real incident the interviewer can dig into.

---

## 11. Try This Today

Use a free tier EC2 instance, a Multipass VM or WSL. It takes about 20 minutes, and trying both families is even better.

- **Explore:** run `ls -l /var/log` and note which files are root only and which belong to `adm`.
- **Watch a login:** run `sudo tail -f /var/log/auth.log` (or `secure`), then SSH in from a second terminal and watch the Accepted line appear.
- **Count logins:** use the awk pipeline from section 4 to count logins per user.
- **Find old events:** list rotated files with `ls /var/log/syslog*` and search one with `zgrep` or grep.

---

## 12. Key Takeaways

- /var/log is where the system, its services and most server software keep their logs.
- Ubuntu uses syslog and auth.log; the RHEL family uses messages and secure.
- System events go through journald and rsyslog, while many apps write their own folders.
- Start from the symptom: a service crash, a login question or failing requests each point to a different file.
- Use tail, less, grep, zgrep and awk, include rotated files, and use last and lastb for binary records.
- Next up is **syslog**, which explains the protocol and the rsyslog daemon that write these files, and how to send logs from many servers to one place.
