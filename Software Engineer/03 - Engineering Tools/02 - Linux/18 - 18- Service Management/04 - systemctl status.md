# systemctl status

*Linux › 18: Service Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/systemctl-status

`systemctl status` is the first command to run when a service is misbehaving. It combines state, process information and recent logs in one screen.

---

## 1. What It Shows

![The three parts of a status output](../images/systemctl-status/1785570108433-662227277.png)

```bash
systemctl status nginx
● nginx.service - A high performance web server
     Loaded: loaded (/lib/systemd/system/nginx.service; enabled)
     Active: active (running) since Fri 2026-08-01 09:12:44; 2h ago
   Main PID: 812 (nginx)
      Tasks: 5 (limit: 4915)
     Memory: 12.4M

Aug 01 09:12:44 web01 systemd[1]: Started A high performance web server.
```

---

## 2. Reading the Two Key Lines

`Loaded` ends with `enabled` or `disabled`. That is the boot behaviour.

`Active` is the state right now. Those two are independent, so a service can be enabled and not running, or running and not enabled.

| Active state | Means |
|---|---|
| active (running) | Working normally |
| active (exited) | Ran once and finished that is correct for some units |
| inactive (dead) | Stopped |
| failed | Tried to start and could not |
| activating | Still starting up |

---

## 3. A Real-Life Analogy

A patient chart at the end of the bed.

Current condition, who is treating them and what happened most recently. Enough to decide what to do next without reading the whole file.

---

## 4. The Log Lines Are the Point

The last few journal entries appear at the bottom. When a service fails to start, the reason is almost always there.

```bash
systemctl status myapp -n 50      # show fifty lines instead of ten
journalctl -u myapp -n 100 --no-pager
```

Ten lines is often not enough. A stack trace or a configuration parse error can be longer than that.

---

## 5. Exit Status for Scripts

```bash
systemctl is-active --quiet nginx && echo "up" || echo "down"
systemctl is-enabled nginx
systemctl is-failed nginx
```

`status` is for humans. These three print one word and set a usable exit code, which is what a monitoring script wants.

---

## 6. Seeing Everything

```bash
systemctl list-units --type=service --state=running
systemctl --failed
systemctl list-unit-files --state=enabled
```

`systemctl --failed` is worth running after any reboot. It lists exactly what did not come up, which is far quicker than checking services one at a time.

---

## 7. Reading the Unit File

```bash
systemctl cat nginx           # the unit file and any overrides
systemctl show nginx          # every property and its value
systemctl edit nginx          # create an override safely
```

`systemctl edit` creates a drop in file rather than editing the packaged unit. That means a package update will not wipe your change, which editing the original file directly would allow.

---

