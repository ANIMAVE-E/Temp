# vmstat

*Linux › 10: Memory Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/vmstat

`free` gives you a number. `vmstat` gives you movement, and movement is what tells you whether memory is actually a problem.

---

## 1. Running It Properly

```bash
vmstat 1 5      # five samples, one second apart
```

Running `vmstat` with no arguments prints averages since boot, which is almost never useful. Always give it an interval.

Ignore the first line. It is the since-boot average. The lines after it are real measurements.

---

## 2. The Columns Worth Reading

![The vmstat columns that actually diagnose a problem](../images/vmstat/1785568483582-837986332.png)

| Column | Means |
|---|---|
| r | Processes waiting for CPU |
| free | Free memory in kilobytes |
| si | Memory swapped in from disk |
| so | Memory swapped out to disk |
| bi and bo | Blocks read from and written to disk |
| wa | Percent of time waiting on IO |

Most columns are noise most of the time. The pairs to watch are `si` with `so`, and `wa`.

---

## 3. Diagnosing With It

![Reading vmstat to decide whether memory disk or CPU is the bottleneck](../images/vmstat/1785568483582-113927974.png)

- **si and so above zero continuously** means the machine is short of RAM. Nothing else will fix it.
- **wa high with low si and so** means disk is the bottleneck and memory is fine.
- **r consistently above your core count** means CPU is the constraint.
- **All of them near zero on a slow machine** means the problem is elsewhere, often the network or an external service.

This is the value of `vmstat`. It tells you which resource to stop investigating.

---

## 4. A Real-Life Analogy

A doctor taking a pulse rather than reading a chart.

The chart says what the numbers were. The pulse tells you what is happening now and how fast it is changing. For an acute problem the second one is what you need.

---

## 5. Swap In Against Swap Out

The two are not equally bad.

`so` alone means the kernel is moving idle pages out to make room. That is housekeeping and often harmless.

`si` means pages are being pulled back in because something needed them. Sustained `si` is the machine thrashing, and it is the clearest sign that RAM is genuinely insufficient.

---

## 6. Other Views

```bash
vmstat -s        # a plain list of memory statistics
vmstat -d        # per disk statistics
vmstat -w 1      # wider columns, easier to read
```

`-w` is worth using. The default columns are narrow and large numbers run together, which is easy to misread when you are in a hurry.

---

