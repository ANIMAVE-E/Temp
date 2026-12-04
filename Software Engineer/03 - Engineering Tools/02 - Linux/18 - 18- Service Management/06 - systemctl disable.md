# systemctl disable

*Linux › 18: Service Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/systemctl-disable

`systemctl disable` stops a service starting at boot. It leaves it running right now.

---

## 1. Removing the Boot Link

![disable preventing autostart while mask blocks starting entirely](../images/systemctl-disable/1785570109822-170273506.png)

```bash
sudo systemctl disable nginx
Removed /etc/systemd/system/multi-user.target.wants/nginx.service

systemctl is-active nginx      # still running
```

Same pattern as `enable` in reverse. The link goes and the running process stays.

```bash
sudo systemctl disable --now nginx     # disable and stop
```

---

## 2. Why You Would

- A service installed as a dependency that you do not want running.
- A database that starts automatically and exposes a port you have not secured yet.
- Something being replaced, kept installed while you migrate.
- Reducing what starts on a machine with limited memory.

```bash
sudo apt install postgresql
sudo systemctl disable --now postgresql    # configure it before it listens
```

---

## 3. A Real-Life Analogy

Taking a recurring meeting out of the calendar.

Today's meeting is still happening. It simply will not appear again next week.

---

## 4. Disable Is Not Always Enough

```bash
sudo systemctl disable cups
# something still starts it
```

A disabled service can still be started by another unit that depends on it, or by a socket unit activating it on demand.

```bash
sudo systemctl mask cups
```

Masking makes it impossible to start by any route. That is the tool when disabling did not stick.

---

## 5. Finding What Starts at Boot

```bash
systemctl list-unit-files --state=enabled
systemd-analyze blame           # what took longest to start
systemd-analyze critical-chain  # what the boot actually waited on
```

`systemd-analyze blame` is the right place to start when a machine boots slowly. It usually reveals one service waiting on a timeout.

---

## 6. Sockets and Timers Too

```bash
sudo systemctl disable --now cups.socket
sudo systemctl disable --now man-db.timer
```

Disabling a service and leaving its socket enabled achieves nothing, because the socket starts the service on the first connection. Both need disabling.

---

## 7. Undoing It

```bash
sudo systemctl enable --now nginx
sudo systemctl unmask nginx      # if it was masked
```

A masked unit cannot be enabled until it is unmasked, and the error message about that is not especially clear. If `enable` refuses, check for a mask first.

---

