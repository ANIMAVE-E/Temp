# top

*Linux › 33: Performance Monitoring*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/top-performance-monitoring

An earlier module introduced `top`. This one is about using it as the first step of a performance investigation.

---

## 1. Read the Header First

![top always present against htop being easier to read](../images/top-performance-monitoring/1785571500384-705038944.png)

```bash
top -bn1 | head -5
top - 14:32:01 up 12 days, load average: 4.21, 3.98, 2.10
%Cpu(s): 12.1 us, 3.2 sy, 0.0 ni, 22.4 id, 61.8 wa
```

Most people go straight to the process list. The header answers the more important question, which is what kind of problem this is.

In that example, 61.8 percent wait and only 12 percent user time means the disk is the bottleneck. No amount of looking at CPU hungry processes will explain it.

---

## 2. The Four Numbers That Matter

| Field | High value means |
|---|---|
| us | Applications are using CPU |
| sy | The kernel is busy often heavy IO or context switching |
| id | Idle. High idle plus a slow machine means CPU is not the problem |
| wa | Waiting on disk. The disk is the constraint |

---

## 3. A Real-Life Analogy

Checking the dashboard before opening the bonnet.

Temperature, fuel and oil pressure narrow it down in five seconds. Starting with the engine means taking apart the wrong thing.

---

## 4. Sorting to Find the Culprit

```bash
top          # then M for memory, P for CPU
top -o %MEM  # start sorted by memory
top -u www-data
```

Once the header has told you which resource is scarce, sort by that resource. Sorting by CPU when the problem is memory finds nothing.

---

## 5. One Process at a Time

```bash
top -p 4821
top -p $(pgrep -d, nginx)
```

Watching a single suspect for a minute answers whether its memory climbs or its CPU is steady, which a snapshot cannot.

---

## 6. Capturing for Later

```bash
top -bn1 > /tmp/top-$(date +%s).txt
while true; do top -bn1 | head -20 >> /tmp/samples.txt; sleep 60; done
```

Intermittent problems are the hard ones. Sampling every minute into a file gives you something to look at afterwards.

---

## 7. Where to Go Next

| Header says | Next tool |
|---|---|
| High us | top sorted by CPU then the application |
| High wa | iotop and iostat |
| High sy | vmstat check context switches |
| Low idle nothing obvious | mpstat per core |

---

