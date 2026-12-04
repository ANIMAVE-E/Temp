# journalctl

*Linux › 19: Log Files*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/journalctl

`journalctl` reads the systemd journal. On any modern Linux system it is the main way to look at logs, and it replaces reading files with `grep`.

---

## 1. A Binary Log With a Query Tool

![systemd services writing to the journal and journalctl reading it](../images/journalctl/1785570109823-58536896.png)

```bash
journalctl                 # everything, oldest first
journalctl -n 50           # the last fifty lines
journalctl -f              # follow live
journalctl -r              # newest first
```

The journal is a binary format with indexes, which is why filtering by service or time is instant rather than a scan of a large text file.

---

## 2. Filtering by Service

```bash
journalctl -u nginx
journalctl -u nginx -n 100
journalctl -u nginx -f
journalctl -u nginx --since "10 minutes ago"
```

`-u` is the flag you will use most. It shows one service's messages with nothing else mixed in.

---

## 3. Filtering by Time

```bash
journalctl --since today
journalctl --since "2026-08-01 09:00" --until "2026-08-01 10:00"
journalctl --since "1 hour ago"
journalctl -b                 # this boot only
journalctl -b -1              # the previous boot
```

`-b -1` is the one for investigating a crash. It shows the logs from the boot before the current one, which is where the reason for an unexpected reboot lives.

---

## 4. A Real-Life Analogy

A searchable archive against a shelf of paper folders.

The folders hold the same information. Finding everything from one department between two dates takes a minute in one and an afternoon in the other.

---

## 5. Filtering by Priority

```bash
journalctl -p err              # errors and worse
journalctl -p warning -b       # warnings and worse this boot
journalctl -u myapp -p err --since today
```

Priority runs from `emerg` down to `debug`. Filtering to `err` cuts a very noisy log down to the lines that suggest something is actually wrong.

---

## 6. Disk Usage

```bash
journalctl --disk-usage
sudo journalctl --vacuum-size=500M
sudo journalctl --vacuum-time=30d
```

The journal grows and has a configured cap, but the default can be several gigabytes. On a small disk it is worth checking, because it is a common cause of unexpected disk pressure.

---

## 7. Is It Persistent

```bash
ls /var/log/journal      # exists means logs survive reboots
sudo mkdir -p /var/log/journal && sudo systemctl restart systemd-journald
```

If that directory is missing, the journal lives in `/run` and is lost on every reboot. That is the default on some minimal images and it makes investigating a crash impossible.

---

