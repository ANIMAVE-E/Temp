# /var/log/messages

*Linux › 19: Log Files*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/var-log-messages

`/var/log/messages` is the general system log on Red Hat family systems. It collects messages from the kernel and from most services.

---

## 1. What Goes In It

![The main log files under /var/log](../images/var-log-messages/1785570109822-983174548.png)

```bash
sudo tail -50 /var/log/messages
sudo tail -f /var/log/messages
sudo grep -i error /var/log/messages
```

Kernel messages, service start and stop notices, hardware events and anything a program sends to syslog without a category of its own.

---

## 2. Reading a Line

```bash
Aug  1 09:12:44 web01 sshd[812]: Accepted publickey for asha from 10.0.0.5
```

Timestamp, hostname, the program and its process id, then the message. That format is consistent, which is what makes these files easy to filter.

---

## 3. A Real-Life Analogy

A building's general logbook.

Deliveries, maintenance visits, alarms. Anything worth recording that does not have its own dedicated register.

---

## 4. It Needs root

```bash
cat /var/log/messages
cat: /var/log/messages: Permission denied

sudo cat /var/log/messages
```

System logs are readable by root only, because they contain usernames, source addresses and occasionally more than that.

---

## 5. Rotation

```bash
ls /var/log/messages*
/var/log/messages
/var/log/messages-20260725.gz
```

`logrotate` renames and compresses old logs on a schedule. Searching history means including the compressed ones.

```bash
sudo zgrep -i error /var/log/messages-*.gz
```

---

## 6. On systemd Machines

```bash
sudo journalctl -n 50
sudo journalctl -f
```

Modern Red Hat systems keep the same information in the journal. `/var/log/messages` may still exist through rsyslog or may be absent entirely.

If the file is missing, use `journalctl`. It is the same content in a different store.

---

## 7. Where to Look First

```bash
sudo tail -100 /var/log/messages | grep -iE 'error|fail|warn'
sudo grep -i "$(date '+%b %e')" /var/log/messages | tail -50
```

That second command narrows to today, which matters on a machine that has been up for months and has a very large log.

---

