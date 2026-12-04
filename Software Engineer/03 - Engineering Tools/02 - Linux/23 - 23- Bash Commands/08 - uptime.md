# uptime

*Linux › 23: Bash Commands*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/uptime

`uptime` tells you how long the machine has been running and how busy it is. Two useful facts in one short line.

---

## 1. The Output

![The three things uptime reports](../images/uptime/1785570537668-934502013.png)

```bash
uptime
 14:22:10 up 42 days,  3:14,  2 users,  load average: 0.42, 0.35, 0.28
```

Current time, how long since boot, how many users are logged in, then three load averages.

---

## 2. Why Uptime Matters

An unexpectedly low uptime means the machine rebooted and probably nobody meant it to.

```bash
uptime -s        # when it booted
last reboot | head
who -b
```

If a service mysteriously stopped, checking uptime first can turn a long investigation into a short one. The machine restarted and the service was never enabled.

---

## 3. A Real-Life Analogy

An odometer and a rev counter on the same dashboard.

One says how far the machine has come. The other says how hard it is working right now. Both matter and they answer different questions.

---

## 4. Reading Load Average

```bash
load average: 0.42, 0.35, 0.28
#              1min  5min  15min
```

Load is roughly how many processes want CPU. Compare it against the number of cores.

```bash
nproc            # core count
uptime
```

A load of 4.0 on four cores is fully busy and fine. The same figure on one core means work is queuing badly.

---

## 5. The Trend Is the Point

Three numbers are given for a reason. Reading them together tells you the direction.

- **Rising, such as 4.0 1.0 0.5** means something just started and it is getting worse.
- **Falling, such as 0.5 1.0 4.0** means a spike has passed.
- **Flat and high** means a sustained problem rather than a burst.

---

## 6. High Load Is Not Always CPU

On Linux the load average counts processes waiting on disk as well as waiting on CPU.

```bash
uptime           # high load
top              # but plenty of idle CPU
vmstat 1 5       # check the wa column
```

High load with idle CPU almost always means the disk is the bottleneck. Adding cores would change nothing.

---

## 7. Quick Health Check

```bash
uptime && free -h && df -h | head -5
```

Three commands that take a second and rule out the three most common causes of a machine behaving strangely. Worth running before any deeper investigation.

---

