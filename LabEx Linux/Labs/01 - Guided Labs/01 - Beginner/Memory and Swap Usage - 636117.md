# Memory and Swap Usage

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Resource Monitoring, Output Redirection, File Viewing, Swap Management |
| Lab page | [https://labex.io/labs/memory-and-swap-usage-636117](https://labex.io/labs/memory-and-swap-usage-636117) |

> In this lab, you will learn how to diagnose memory shortages by monitoring memory and swap usage using the free command to identify resource constraints in Linux.

## Steps

1. Introduction
2. Check Memory (free) *(checked)*
3. Check Readable Memory (free -h) *(checked)*
4. Understand Available Memory *(checked)*
5. Check Swap Details *(checked)*
6. Summary

---

## 1. Introduction

Think of memory (RAM) as a physical **Desk**.

- **RAM**: Desk surface (Fast, active work).
- **Swap**: Drawer (Slow, overflow storage).

If your desk is full, you can't work efficiently.

Memory monitoring matters because many performance problems are really resource allocation problems. A system may appear "slow" when it is actually struggling with memory pressure.

In this lab, you will check how cluttered your desk is.

## 2. Check Memory (free)

Check memory status with `free`:

```bash
free
```

Output:

```plaintext
               total        used        free      ...
Mem:        16105788     8255852      288752      ...
Swap:              0           0           0
```

The numbers are in Kilobytes. Hard to read!

This is a common pattern in Linux tools: the raw numbers are precise, but a human-friendly option often makes the output much easier to interpret quickly.

*This step is checked by the lab.*

## 3. Check Readable Memory (free -h)

We want "Gigabytes" (Gi). Use `-h` (Human-readable).

```bash
free -h
```

Output:

```plaintext
               total        used        free      ...
Mem:            15Gi       7.9Gi       279Mi      ...
```

- **total**: Total desk size.
- **used**: Space covered by work.
- **free**: Empty space.

*This step is checked by the lab.*

## 4. Understand Available Memory

**Why is Free so low?**

Linux uses empty RAM to cache files (**buff/cache**) to make things faster.

- **free**: Empty desk space.
- **buff/cache**: Desk space with reference books (can be moved).
- **available**: Total space you **can** use (`free` + `buff/cache`).

This is one of the most common beginner misunderstandings in Linux monitoring. Low "free" memory is not automatically bad, because Linux intentionally uses spare memory for caching to improve performance.

**Rule**: Worry if `available` is low, not `free`.

Save the snapshot:

```bash
free -h > ~/project/memory_info.txt
cat ~/project/memory_info.txt
```

*This step is checked by the lab.*

## 5. Check Swap Details

The **Drawer** (Swap) is used when RAM reaches 100%.

- **Swap Used > 0B**: You are using the slow drawer. System may be slow.

Swap is not evil by itself, but heavy swap activity can be a warning sign that the system does not have enough active RAM for its workload.

Check details:

```bash
swapon --show
```

(If it returns nothing, you have no swap configured).

*This step is checked by the lab.*

## 6. Summary

In this lab, you learned to inspect your workspace capacity. You learned:

- **free -h**: The main dashboard for memory.
- **RAM vs Swap**: The active Desk vs the slow Drawer.
- **Available vs Free**: Why low "free" memory is okay, as long as "available" is high.

Keep an eye on that `available` column. If it gets close to zero, your computer is about to freeze!

