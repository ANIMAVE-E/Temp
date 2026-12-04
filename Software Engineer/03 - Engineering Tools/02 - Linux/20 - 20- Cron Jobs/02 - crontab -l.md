# crontab -l

*Linux › 20: Cron Jobs*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/crontab-l

`crontab -l` lists your scheduled jobs without opening an editor. It is the safe way to look.

---

## 1. Listing

![Separate crontabs for each user and for the system](../images/crontab-l/1785570109825-960393189.png)

```bash
crontab -l                # your jobs
sudo crontab -l           # root's jobs
sudo crontab -l -u www-data   # another user's
```

Every user has their own crontab. A job you cannot find is often in a different account's, and `root` is the usual place.

---

## 2. Finding Every Scheduled Job

```bash
for u in $(cut -d: -f1 /etc/passwd); do
    echo "--- $u"
    sudo crontab -l -u "$u" 2>/dev/null
done

cat /etc/crontab
ls /etc/cron.d/
ls /etc/cron.{daily,weekly,monthly}/
```

Jobs live in several places. On an unfamiliar server, checking only `crontab -l` misses most of them.

---

## 3. A Real-Life Analogy

Reading the schedule against opening it to edit.

Looking cannot break anything. Opening the editor means an accidental keystroke and a save can, which is why there are two commands.

---

## 4. Backing It Up

```bash
crontab -l > ~/crontab.backup
crontab ~/crontab.backup      # restore it
```

Worth doing before any change. `crontab -r` removes everything with no confirmation, and it sits one key away from `-e` on the keyboard.

---

## 5. Checking a Job Ran

```bash
grep CRON /var/log/syslog | tail -20
journalctl -u cron --since today
sudo journalctl _COMM=cron --since "1 hour ago"
```

Cron logs every job it starts. If there is no entry, the schedule is wrong. If there is an entry and nothing happened, the script itself failed.

That distinction saves a lot of time, because the two causes need completely different fixes.

---

## 6. Systemd Timers

```bash
systemctl list-timers --all
```

Many distributions now schedule system work with timers instead of cron. A job you cannot find in any crontab may well be a timer.

The listing shows when each ran last and when it runs next, which crontab has no way to tell you.

---

## 7. Removing

```bash
crontab -r        # deletes everything, no confirmation
crontab -i -r     # asks first
```

Always use `-i` with `-r`. Better still, back up first and then edit out the line you actually wanted gone.

---

