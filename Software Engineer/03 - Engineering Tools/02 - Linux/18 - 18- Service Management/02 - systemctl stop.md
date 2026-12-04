# systemctl stop

*Linux › 18: Service Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/systemctl-stop

`systemctl stop` shuts a service down. Like `start`, it applies only to right now.

---

## 1. Stopping

![A service moving between inactive running and failed](../images/systemctl-stop/1785570108433-131726137.png)

```bash
sudo systemctl stop nginx
systemctl is-active nginx      # inactive
```

systemd sends the service a termination signal and waits for it to exit cleanly.

---

## 2. It Will Come Back After a Reboot

```bash
sudo systemctl stop nginx        # stopped now
sudo systemctl disable nginx     # and will not start at boot
sudo systemctl disable --now nginx   # both
```

Stopping without disabling means the service returns on the next restart. If you stopped it for a reason, disable it too.

---

## 3. A Real-Life Analogy

Closing a shop for the evening against cancelling the lease.

Closing up is for today. Tomorrow the shop opens again on schedule unless somebody changed the arrangement.

---

## 4. When It Hangs

```bash
sudo systemctl stop myapp
# nothing happens for ninety seconds
```

systemd waits for a timeout before forcing the issue. A service that ignores the termination signal makes you wait out the full period.

```bash
sudo systemctl kill myapp              # send TERM again
sudo systemctl kill -s KILL myapp      # force it
```

A well behaved service stops in a second or two. One that regularly needs forcing has a bug in its shutdown handling.

---

## 5. Stopping Several

```bash
sudo systemctl stop nginx php-fpm redis
```

Order matters when they depend on each other. Stopping a database before the application that uses it produces a burst of errors in the application's log.

---

## 6. What Happens to Connections

Active connections are dropped when the process exits. For a web server that means requests in flight fail.

```bash
sudo systemctl reload nginx     # reread config without dropping anything
```

If the goal is applying a configuration change, `reload` is almost always the right command and `stop` is not.

---

## 7. Masking

```bash
sudo systemctl mask nginx      # cannot be started at all
sudo systemctl unmask nginx
```

Masking links the unit to `/dev/null`, so nothing can start it, including another service that depends on it.

It is the strongest form of off. Use it when you need certainty that something will not come back.

---

