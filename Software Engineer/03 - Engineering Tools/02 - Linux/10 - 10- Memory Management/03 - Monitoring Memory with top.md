# Monitoring Memory with top

*Linux › 10: Memory Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/monitoring-memory-with-top

`free` tells you the machine's total memory picture. `top` tells you which process is responsible.

---

## 1. Sorting by Memory

```bash
top          # then press M
top -o %MEM  # start sorted by memory
```

By default `top` sorts by CPU. One keypress switches it, and for a memory problem that is the view you want.

---

## 2. The Three Memory Columns

![What VIRT RES and SHR each measure](../images/monitoring-memory-with-top/1785568483583-106418468.png)

| Column | Means |
|---|---|
| VIRT | Address space the process reserved. Usually huge and mostly meaningless. |
| RES | Physical RAM actually in use. This is the number that matters. |
| SHR | Memory shared with other processes such as libraries. |

`VIRT` misleads constantly. A Java process may show 10G of VIRT and use 500M of real memory. Reserving address space costs nothing.

Read `RES`. It is the only one that corresponds to RAM the machine has actually given away.

---

## 3. A Real-Life Analogy

Booking a conference room for fifty and turning up with six people.

The booking is the reservation. Six chairs are actually occupied. If you are counting how full the building is, count people and not bookings.

---

## 4. Spotting a Leak

![Steadily climbing memory that never comes back down](../images/monitoring-memory-with-top/1785568483583-860451681.png)

A leak looks like a `RES` figure that only ever rises. Normal processes grow and then plateau or fall back.

```bash
top -bn1 -o %MEM | head -15    # snapshot the top consumers
watch -n 60 'ps -eo pid,rss,comm --sort=-rss | head -5'
```

The second command samples every minute. Leave it running for an hour and a leak is obvious in the trend, which a single snapshot can never show.

---

## 5. The Summary Line

```bash
MiB Mem :   7861.4 total,    312.2 free,   2154.7 used,   5394.5 buff/cache
MiB Swap:   2048.0 total,   2048.0 free,      0.0 used.   5210.3 avail Mem
```

Same trap as `free`. The number to read is `avail Mem` at the end of the second line, not `free` on the first.

Swap used at 0.0 is the healthy state. Watch that figure over time rather than at one moment.

---

## 6. Filtering to One Process

```bash
top -p 4821          # watch a single process
top -u www-data      # only one user's processes
```

When you already suspect something, this removes the noise. Watching one process's `RES` for a few minutes answers the leak question faster than reading the whole list.

---

