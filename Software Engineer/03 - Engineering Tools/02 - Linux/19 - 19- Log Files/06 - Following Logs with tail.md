# Following Logs with tail

*Linux › 19: Log Files*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/following-logs-with-tail

`tail -f` watches a log as it is written. It is the single most used technique for working out why something is failing.

---

## 1. The Technique

![Following a log while reproducing the problem](../images/following-logs-with-tail/1785570109825-777244978.png)

```bash
sudo tail -f /var/log/nginx/error.log
```

Start following. Go to another window and trigger the failure. Watch the reason appear as it happens.

This is far more effective than reproducing the problem and then searching a large log for the right moment.

---

## 2. Following Several Files

```bash
sudo tail -f /var/log/nginx/access.log /var/log/nginx/error.log
```

It prints a header whenever the output switches file. Watching an access log and an error log together shows you which request produced which error.

---

## 3. Use -F on Rotating Logs

```bash
sudo tail -F /var/log/syslog
```

`-f` follows the open file. When `logrotate` renames it, you are watching a file nothing writes to anymore and everything appears to go quiet.

`-F` follows the name and reopens the new file automatically. On any system log, use the capital letter.

---

## 4. A Real-Life Analogy

Standing at the printer while the job runs.

You are not interested in the pages already stacked up. You want the sheet coming out now, because that is the one that tells you whether it is going wrong.

---

## 5. Filtering While Following

```bash
sudo tail -f /var/log/syslog | grep --line-buffered -i error
sudo tail -f app.log | grep --line-buffered -E 'ERROR|WARN'
```

`--line-buffered` is required. Without it `grep` waits until its buffer fills before printing anything, and the command looks like it has hung.

---

## 6. Starting With Some Context

```bash
sudo tail -n 100 -f /var/log/nginx/error.log
```

This prints the last hundred lines first and then follows. You see what led up to now rather than starting from an empty screen.

---

## 7. Better Alternatives

```bash
sudo less +F /var/log/syslog     # follow, Ctrl-C to scroll back, Shift-F to resume
sudo journalctl -u nginx -f      # for a systemd service
sudo multitail /var/log/syslog /var/log/auth.log
```

`less +F` is genuinely better than `tail -f`. You can stop, scroll back to read what just went past, and resume following without losing anything.

---

