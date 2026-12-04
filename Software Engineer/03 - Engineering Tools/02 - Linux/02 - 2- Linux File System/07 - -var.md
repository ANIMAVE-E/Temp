# /var

*Linux › 2: Linux File System*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/var

Most of the file system is static. Programs sit there and do not change until you update them.

`/var` is the opposite. It is the part of the tree that is written to constantly while the machine runs.

---

## 1. Variable Data

The name is short for variable. Anything that grows or changes during normal operation ends up here.

![The main subdirectories of /var with logs growing continuously](../images/var/1785520099972-656724744.png)

| Location | What it holds |
|---|---|
| /var/log | Log files from the system and every service |
| /var/lib | State that services need to keep such as databases |
| /var/spool | Queued work like print jobs and mail |
| /var/cache | Data a program can rebuild if deleted |
| /var/tmp | Temporary files that survive a reboot |

---

## 2. A Real-Life Analogy

A shop has shelves of stock and a back office.

The stock rarely changes shape. The back office fills up with receipts and delivery notes every single day. Nobody planned for it to grow. It just does, because the shop is open.

`/var` is the back office.

---

## 3. Where You Will Spend Your Time

`/var/log` is the first place to look when something is wrong. Every service writes what it is doing there.

```bash
ls /var/log                    # what is being logged
sudo tail -f /var/log/syslog   # watch messages as they arrive
```

That second command is worth remembering. It prints new lines as they are written, so you can trigger the problem and watch the reason appear.

---

## 4. The Failure Nobody Expects

Logs grow forever unless something stops them. A chatty service on a small disk can fill it in days.

![Unbounded log growth filling the disk and breaking services](../images/var/1785520099972-848598693.png)

A full disk is a particularly nasty failure. Services cannot write, databases refuse transactions and the error messages rarely mention disk space. You go looking for a bug that is really a housekeeping problem.

```bash
df -h              # is the disk full
du -sh /var/log/*  # which log is responsible
```

---

## 5. Log Rotation

Linux solves this with a tool called `logrotate`. It runs on a schedule, renames the current log, compresses the old ones and deletes anything past a set age.

That is why you see files like `syslog.1` and `syslog.2.gz`. The system is capping its own growth. If you ever add a service that writes its own log file, give it a rotation rule too.

---

## 6. Why It Is Often Separate

On servers `/var` frequently gets its own partition, for the same reason as `/home` but a different risk.

If logs fill a dedicated `/var` then logging breaks. If they fill the root partition then the entire system breaks. Confining the damage is the whole idea.

---

