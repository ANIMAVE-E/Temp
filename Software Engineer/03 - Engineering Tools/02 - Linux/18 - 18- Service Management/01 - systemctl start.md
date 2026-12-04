# systemctl start

*Linux › 18: Service Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/systemctl-start

`systemctl start` launches a service now. It is one half of a pair, and confusing it with `enable` is the most common systemd mistake.

---

## 1. Starting Something

![start and stop acting now while enable and disable act at boot](../images/systemctl-start/1785570108433-232651150.png)

```bash
sudo systemctl start nginx
sudo systemctl start postgresql
```

Success prints nothing. That is the Unix convention and it means the service is running.

---

## 2. It Does Not Survive a Reboot

```bash
sudo systemctl start nginx      # running now
sudo systemctl enable nginx     # and after a reboot
sudo systemctl enable --now nginx   # both in one command
```

A service you only started is gone after a restart. This is discovered at the worst possible time, usually after an unplanned reboot.

`--now` does both and is the form worth using by default.

---

## 3. A Real-Life Analogy

Turning a light on against wiring it to the timer.

The switch works right now. It says nothing about what happens tomorrow morning, and only the timer decides that.

---

## 4. When It Fails

```bash
sudo systemctl start myapp
Job for myapp.service failed. See 'systemctl status myapp' for details.

systemctl status myapp
journalctl -u myapp -n 50
```

The failure message never contains the reason. It points you at `status`, and `status` shows the last few log lines, which usually do contain it.

---

## 5. Checking Afterwards

```bash
systemctl is-active nginx      # active or inactive
systemctl status nginx         # the full picture
```

`is-active` prints one word and sets an exit status, which makes it the right one for a script.

---

## 6. Dependencies Start Too

A unit can declare that it requires another. Starting it starts those first.

```bash
systemctl list-dependencies nginx
```

This explains why starting one service sometimes brings up several. It also explains why a service refuses to start when something it depends on is masked or broken.

---

## 7. Starting a Timer or Socket

```bash
sudo systemctl start backup.timer
sudo systemctl start docker.socket
```

systemd manages more than services. Timers replace cron jobs and sockets can start a service on demand when a connection arrives, and both are handled with the same commands.

---

