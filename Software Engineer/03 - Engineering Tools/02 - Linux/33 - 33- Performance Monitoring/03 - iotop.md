# iotop

*Linux › 33: Performance Monitoring*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/iotop

`top` shows which process uses CPU. `iotop` shows which one is using the disk, and there is no other easy way to find that out.

---

## 1. Finding the Disk Hog

![High wait time in top leading to iotop to find the process](../images/iotop/1785571019825-856125209.png)

```bash
sudo apt install iotop
sudo iotop -o          # only processes actually doing IO
sudo iotop -oPa        # accumulated totals, per process
```

It needs root, because the kernel accounting it reads is privileged.

`-o` is essential. Without it the list is full of idle processes and the busy one is buried.

---

## 2. When to Reach for It

```bash
top              # high wa, low CPU
sudo iotop -o    # who is responsible
```

That is the whole workflow. `top` tells you the disk is the problem and `iotop` tells you which process is causing it.

---

## 3. A Real-Life Analogy

A water meter for each tap rather than for the building.

The building meter says usage is high. Only per tap metering tells you which one was left running.

---

## 4. Reading the Columns

```bash
Total DISK READ: 45.2 M/s | Total DISK WRITE: 12.1 M/s
  TID  PRIO  USER   DISK READ  DISK WRITE  IO>    COMMAND
 4821  be/4  postgres 42.1 M/s   0.0 B/s   88 %  postgres: SELECT
```

`IO>` is the percentage of time that process spent waiting on IO. A figure near 100 means it is doing nothing but wait for the disk.

---

## 5. Accumulated Totals

```bash
sudo iotop -oa
```

The default shows a rate that jumps around. `-a` accumulates since the command started, which makes a steady heavy writer obvious over a minute.

---

## 6. Making a Process Behave

```bash
sudo ionice -c 3 -p 4821          # idle class, only when nothing else wants disk
ionice -c 3 nice -n 19 ./backup.sh
```

`ionice` is to disk what `nice` is to CPU. A backup that saturates the disk during working hours is the classic case for it.

---

## 7. If It Is Not Installed

```bash
sudo iotop -o                          # preferred
cat /proc/PID/io                       # per process counters
pidstat -d 1                           # from the sysstat package
```

`/proc/PID/io` gives read and write byte counts for one process without any extra tools, which is enough when you already have a suspect.

---

