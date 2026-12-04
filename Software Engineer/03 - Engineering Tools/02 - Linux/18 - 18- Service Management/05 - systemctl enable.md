# systemctl enable

*Linux › 18: Service Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/systemctl-enable

`systemctl enable` makes a service start at boot. It does not start it now, and that distinction is the thing to get right.

---

## 1. Boot Behaviour Only

![enable creating the link that makes a service start at boot](../images/systemctl-enable/1785570109821-189681304.png)

```bash
sudo systemctl enable nginx
Created symlink /etc/systemd/system/multi-user.target.wants/nginx.service

systemctl is-active nginx     # still inactive
```

The service is now scheduled for the next boot and is not running. Enable and start are separate operations.

```bash
sudo systemctl enable --now nginx      # do both
```

---

## 2. What It Actually Does

It creates a symlink in a `.wants` directory for whatever target the unit says it belongs to.

At boot, systemd reaches that target and starts everything linked under it. Enabling is nothing more than adding the link, which is why it is instant.

---

## 3. A Real-Life Analogy

Adding a task to tomorrow's schedule.

Nothing happens now. Tomorrow it is on the list and gets done, which is a different thing from doing it today.

---

## 4. Checking What Is Enabled

```bash
systemctl is-enabled nginx
systemctl list-unit-files --state=enabled
systemctl list-unit-files --type=service | grep enabled
```

On a server you inherited, that middle command is a good first look. It tells you what the machine is meant to be running before you compare it against what actually is.

---

## 5. The Common Mistake

```bash
sudo systemctl start myapp     # works, tested, everything fine
# reboot three weeks later
# myapp is not running
```

This is the single most common systemd error and it always shows up at the worst moment, because the reboot is usually unplanned.

After starting any service you intend to keep, run `is-enabled` and check.

---

## 6. Enabling With a Different Name

```bash
sudo systemctl enable myapp@production.service
sudo systemctl enable myapp@staging.service
```

A template unit ending in `@` can be enabled several times with different instance names. One unit file then runs several configured copies of the same service.

---

## 7. Timers Instead of Cron

```bash
sudo systemctl enable --now backup.timer
systemctl list-timers
```

A systemd timer does what a cron job does, with logging through the journal, dependency handling and the ability to catch up a run that was missed while the machine was off.

`systemctl list-timers` shows when each one last ran and when it runs next, which crontab cannot tell you.

---

