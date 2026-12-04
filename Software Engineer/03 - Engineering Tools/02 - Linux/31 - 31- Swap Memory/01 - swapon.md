# swapon

*Linux › 31: Swap Memory*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/swapon

Swap is disk space the kernel uses when memory runs short. `swapon` activates it.

---

## 1. Turning Swap On

![Idle pages moving out to swap when memory is tight](../images/swapon/1785571019571-460652957.png)

```bash
sudo swapon /swapfile
sudo swapon /dev/sda3
sudo swapon --show
free -h
```

`swapon --show` lists what is active, its size and how much is in use.

---

## 2. A Real-Life Analogy

An overflow storage room down the corridor.

Things you are not using right now get moved there. Fetching one back takes a walk, which is why you only do it with things you rarely need.

---

## 3. It Is Not Extra Memory

Disk is thousands of times slower than RAM. Swap prevents processes being killed when memory runs out and it does not make the machine faster.

A system swapping heavily feels frozen even with idle CPU, because everything is waiting on disk.

```bash
vmstat 1 5     # watch si and so
```

Occasional swap use is fine. Continuous traffic in both directions means the machine genuinely needs more RAM.

---

## 4. Making It Permanent

```bash
# in /etc/fstab
/swapfile none swap sw 0 0

sudo swapon -a      # activate everything in fstab
```

Without an `fstab` entry, swap is gone after a reboot and the machine quietly loses its safety margin.

---

## 5. Priority

```bash
sudo swapon -p 10 /dev/sda3       # faster device, used first
sudo swapon -p 1 /swapfile        # slower fallback
```

With several swap areas, higher priority is used first. Equal priorities are striped across, which is faster.

---

## 6. Swappiness

```bash
cat /proc/sys/vm/swappiness       # usually 60
sudo sysctl vm.swappiness=10
echo "vm.swappiness=10" | sudo tee -a /etc/sysctl.conf
```

This controls how eagerly the kernel swaps. Lower values keep more in RAM and are usually right for a server with plenty of memory.

Setting it to zero does not disable swap. It only makes the kernel avoid swapping until it has no choice.

---

## 7. How Much Is Enough

| RAM | Suggested swap |
|---|---|
| 2 GB or less | Twice the RAM |
| 2 to 8 GB | Equal to the RAM |
| More than 8 GB | 4 to 8 GB is usually plenty |

The old rule of twice the RAM comes from an era of much smaller machines. On a server with 64 GB it would waste a lot of disk for no benefit.

Hibernation is the exception. It writes all of memory to swap, so it needs swap at least the size of RAM.

---

