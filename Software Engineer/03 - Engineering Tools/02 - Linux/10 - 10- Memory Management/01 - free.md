# free

*Linux › 10: Memory Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/free

`free` shows how memory is being used. It is also the command whose output is misread more often than any other on Linux.

---

## 1. The Output

```bash
free -h
              total   used   free  shared  buff/cache   available
Mem:           7.7Gi  2.1Gi  312Mi   180Mi       5.3Gi       5.1Gi
Swap:          2.0Gi     0B  2.0Gi
```

The alarming number is `free` at 312Mi. People see that and conclude the machine is out of memory. It is not.

---

## 2. Cache Is Not Wasted Memory

![Total memory split between programs cache and truly free](../images/free/1785568483582-585109622.png)

Linux uses spare RAM to cache files it has read from disk. That cache makes everything faster and it is handed straight back the moment a program asks for memory.

Unused RAM is wasted RAM. A healthy Linux machine shows almost no free memory, because the kernel put it to work.

---

## 3. The Column That Matters

![The free column against the available column](../images/free/1785568483582-843978884.png)

`available` is the honest number. It is the kernel's estimate of how much a new program could get, counting cache it would reclaim.

```bash
free -h | awk 'NR==2 {print $7}'    # just the available figure
```

In the example above, `free` says 312Mi and `available` says 5.1Gi. The second one is the truth.

> **The one sentence version**
> 
> Ignore the free column. Read the available column. Everything confusing about Linux memory reporting comes from reading the wrong one.

---

## 4. A Real-Life Analogy

A restaurant with every table laid but only a few occupied.

Walk in and it looks full. In reality any laid table can be cleared for you in seconds. Counting laid tables as unavailable gives you completely the wrong picture of the room.

---

## 5. Swap Is the Real Warning

![Memory pressure pushing pages onto disk and slowing everything](../images/free/1785568483582-839926315.png)

Swap is disk space used as overflow memory. When it starts filling, the machine is genuinely short of RAM.

Disk is thousands of times slower than memory. A machine that is swapping heavily feels frozen even though the CPU is mostly idle.

```bash
free -h            # is swap used
vmstat 1 5         # is it actively swapping right now
```

Some swap in use is not a problem on its own. The kernel moves idle pages out to make room for cache. Continuous swap traffic is the thing to worry about.

---

## 6. Useful Forms

```bash
free -h        # human readable
free -m        # in megabytes
free -s 5      # refresh every five seconds
free -h -t     # add a total row
```

`free -s 5` is a quick way to watch memory during a load test without installing anything.

---

## 7. Where the Numbers Come From

```bash
cat /proc/meminfo | head
```

`free` reads `/proc/meminfo` and formats it. Everything it reports is available directly, which is worth knowing on a stripped down container where `free` is not installed.

---

