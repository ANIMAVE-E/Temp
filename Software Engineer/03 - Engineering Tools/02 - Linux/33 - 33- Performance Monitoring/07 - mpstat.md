# mpstat

*Linux › 33: Performance Monitoring*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/mpstat

`mpstat` reports CPU usage per core. It finds the problem that averages hide.

---

## 1. Per Core Figures

![An average looking fine while one core is saturated](../images/mpstat/1785571019827-342671331.png)

```bash
mpstat -P ALL 1 5

CPU   %usr  %sys  %iowait  %idle
all   12.5   2.1     0.3    85.1
  0   99.2   0.5     0.0     0.3
  1    0.8   0.2     0.1    98.9
```

The `all` row says 85 percent idle and the machine looks healthy. Core 0 is completely saturated and whatever runs on it is stuck.

---

## 2. Why This Happens

A single threaded program can only use one core. On an eight core machine that is 12.5 percent of the total, which every averaged view reports as fine.

The user experiences a completely blocked application. This is the most common false negative in performance work.

---

## 3. A Real-Life Analogy

Average queue length across ten checkouts.

An average of one person suggests a quiet shop. It can also mean nine empty tills and ten people at the only one that is open.

---

## 4. Interrupts

```bash
mpstat -I SUM -P ALL 1 5
cat /proc/interrupts | head
```

A single core handling every network interrupt is a real bottleneck on a busy server. It shows as one core at high `%soft` while the others idle.

```bash
sudo systemctl status irqbalance
```

`irqbalance` spreads interrupts across cores and is usually what fixes it.

---

## 5. Reading the Columns

| Column | Means |
|---|---|
| %usr | Application code |
| %sys | Kernel code |
| %iowait | Idle while waiting for disk |
| %soft | Software interrupts often networking |
| %steal | Time taken by the hypervisor |

`%steal` matters on a virtual machine. A high value means the host is oversubscribed and your instance is not getting the CPU it was sold.

---

## 6. Pinning a Process

```bash
taskset -c 2,3 ./myprogram        # run on cores 2 and 3
taskset -cp 4 4821                # move a running process
```

Occasionally useful to keep a latency sensitive process off the cores handling interrupts. Rarely the right first answer, and worth knowing exists.

---

## 7. The Full Sequence

```bash
uptime           # is load high
top              # which resource
mpstat -P ALL 1  # is it one core or all of them
iostat -x 1      # is the disk saturated
sudo iotop -o    # which process
```

Five commands that identify almost any performance problem on a single machine, in the order that eliminates the most possibilities first.

---

