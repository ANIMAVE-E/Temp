# iostat

*Linux › 33: Performance Monitoring*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/iostat

`iostat` reports disk activity per device. It answers whether the storage is genuinely saturated or merely busy.

---

## 1. Running It

![The two iostat columns that matter](../images/iostat/1785571019826-172812814.png)

```bash
sudo apt install sysstat
iostat -x 1 5        # extended stats, one second apart
```

As with `vmstat`, ignore the first block. It averages since boot.

---

## 2. The Two Columns

```bash
Device  r/s    w/s   rkB/s   wkB/s  await  %util
sda    12.0  340.0  480.0  8200.0  45.20   98.4
```

| Column | Means |
|---|---|
| %util | Percentage of time the device had a request in flight |
| await | Average milliseconds a request waited |
| r/s and w/s | Reads and writes per second |

`%util` near 100 with a high `await` means the disk cannot keep up. That is saturation.

---

## 3. %util Lies on SSDs

The figure measures how often at least one request was outstanding. An SSD handles many requests at once, so it can show 100 percent while barely working.

On SSDs and on RAID arrays, `await` is the number to trust. On a spinning disk both are meaningful.

---

## 4. A Real-Life Analogy

A queue at a counter.

Percentage utilisation says the counter was occupied. Waiting time says how long people actually stood there, and that is what anyone in the queue cares about.

---

## 5. What Is Normal

| Device | Typical await |
|---|---|
| NVMe SSD | Under 1 ms |
| SATA SSD | 1 to 5 ms |
| Spinning disk | 5 to 20 ms |
| Network storage | Varies often higher |

An `await` of 45 ms on an SSD means something is badly wrong. The same figure on a spinning disk under load is unremarkable.

---

## 6. Per Partition and Per Device

```bash
iostat -x -p 1 5          # include partitions
iostat -x nvme0n1 1       # one device only
iostat -xm 1              # megabytes instead of kilobytes
```

---

## 7. Combining the Tools

```bash
top          # high wa
iostat -x 1  # which device, how saturated
sudo iotop -o # which process
```

Three commands in order. The resource, then the device, then the process. Skipping steps means guessing at one of them.

---

