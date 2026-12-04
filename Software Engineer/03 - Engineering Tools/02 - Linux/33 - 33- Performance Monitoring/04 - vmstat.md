# vmstat

*Linux › 33: Performance Monitoring*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/vmstat-performance-monitoring

`vmstat` is the fastest way to decide which resource is the bottleneck. One command and about five seconds.

---

## 1. Running It

![Reading vmstat columns to identify the constrained resource](../images/vmstat-performance-monitoring/1785571500385-437758112.png)

```bash
vmstat 1 10        # ten samples, one second apart
```

Ignore the first line, which is an average since boot. The lines after it are real measurements.

---

## 2. The Decision

| Column | High means |
|---|---|
| si and so | Swapping. The machine needs more RAM. |
| wa | Waiting on disk. Storage is the constraint. |
| r | Processes queued for CPU. Compare against core count. |
| cs | Context switches. Very high suggests too many threads. |

Those four cover almost every performance question. Whichever one is elevated tells you where to look next and, more usefully, where not to.

---

## 3. A Real-Life Analogy

Taking vital signs before ordering tests.

Pulse, temperature and blood pressure narrow the possibilities immediately. Ordering every test first wastes time and money.

---

## 4. Swap In and Swap Out

`so` alone is often harmless. The kernel is moving idle pages out to make room for cache.

`si` means pages are being pulled back because something needed them. Sustained `si` is thrashing, and it is the clearest possible sign that RAM is insufficient.

---

## 5. Reading r Correctly

```bash
nproc          # core count
vmstat 1 5     # compare r against it
```

An `r` of 4 on four cores is fully utilised. The same figure on one core means work is queuing three deep.

---

## 6. Disk Statistics

```bash
vmstat -d 1 5      # per device
vmstat -w 1        # wider columns, easier to read
```

`-w` is worth using. The default columns are narrow and large numbers run together, which is easy to misread in a hurry.

---

## 7. Capturing During an Incident

```bash
vmstat 5 720 > /tmp/vmstat-$(date +%F).log &
```

That samples every five seconds for an hour. When a problem is intermittent, having the data from when it happened is the difference between diagnosing it and guessing.

---

