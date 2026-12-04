# /var/log/syslog

*Linux › 19: Log Files*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/var-log-syslog

`/var/log/syslog` is the Debian and Ubuntu equivalent of `/var/log/messages`. Same purpose, different filename.

---

## 1. The Naming Split

![The general system log named differently on the two families](../images/var-log-syslog/1785570109823-956463831.png)

```bash
sudo tail -f /var/log/syslog          # Debian and Ubuntu
sudo tail -f /var/log/messages        # Red Hat and Fedora
```

This trips people up when moving between distributions. A tutorial that names one file simply does not work on the other family.

```bash
ls /var/log/{syslog,messages} 2>/dev/null
```

---

## 2. What Is In It

Everything the system considers general. Service messages, cron output, network events, kernel notices.

```bash
sudo grep CRON /var/log/syslog
sudo grep -i "out of memory" /var/log/syslog
sudo grep -i usb /var/log/syslog | tail
```

That second one finds the kernel's out of memory killer, which is the explanation when a process disappeared and nothing in its own log says why.

---

## 3. A Real-Life Analogy

The same logbook with a different title on the cover.

Nothing about what goes inside changed. Only the label, and only because two organisations chose different words.

---

## 4. Ubuntu Is Moving Away From It

Recent Ubuntu releases lean on the journal and may not install rsyslog by default, so `/var/log/syslog` can be missing on a fresh install.

```bash
sudo journalctl -f
sudo apt install rsyslog     # if you want the file back
```

---

## 5. Filtering Usefully

```bash
sudo grep "$(date '+%b %e')" /var/log/syslog | grep -i error
sudo awk '$5 ~ /nginx/' /var/log/syslog | tail -20
sudo tail -f /var/log/syslog | grep --line-buffered -i fail
```

`--line-buffered` matters on that last one. Without it `grep` holds output in a buffer and the live view appears to be frozen.

---

## 6. Sending Your Own Messages

```bash
logger "Backup completed successfully"
logger -p user.err "Backup failed"
logger -t myscript "Started run"
```

`logger` writes into syslog from a script. That puts your script's messages in the same place, with the same timestamps, as everything else on the machine.

It is much better than a private log file nobody knows to look at.

---

## 7. Central Logging

```bash
# in /etc/rsyslog.conf
*.* @@logserver.example.com:514
```

Sending logs off the machine matters for two reasons. You can search across a fleet at once, and logs survive on a server that has been compromised or has lost its disk.

---

