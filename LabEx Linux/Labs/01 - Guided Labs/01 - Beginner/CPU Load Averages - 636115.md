# CPU Load Averages

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Resource Monitoring, Output Redirection, Hardware Information, Text Field Extraction, Command Pipelines, File Viewing |
| Lab page | [https://labex.io/labs/cpu-load-averages-636115](https://labex.io/labs/cpu-load-averages-636115) |

> In this lab, you will learn how to check and interpret CPU load averages on a Linux system using commands like uptime and nproc to understand system performance.

## Steps

1. Introduction
2. View Load Averages (uptime) *(checked)*
3. Understand Load Trends *(checked)*
4. Count CPU Cores (nproc) *(checked)*
5. Analyze System Health *(checked)*
6. Summary

---

## 1. Introduction

Imagine a bridge with a toll booth.

- **CPU Cores**: Lanes open.
- **Load**: Cars trying to cross.

- 4 Lanes, 2 Cars (Load 2.0): Smooth.
- 4 Lanes, 8 Cars (Load 8.0): Jammed.

In this lab, you will count the lanes and cars to check for traffic jams.

Load average is one of the most frequently misunderstood Linux metrics. It is not a simple "CPU percentage." It is closer to a measure of how much runnable or waiting work the system is carrying over time.

## 2. View Load Averages (uptime)

Check the traffic report with `uptime`:

```bash
uptime
```

Output:

```plaintext
 15:28:46 up 109 days... load average: 0.28, 0.51, 0.59
```

The numbers at the end (`0.28, 0.51, 0.59`) are the **Load Averages**.

Because there are three values, load average is useful both for the current moment and for seeing whether the system has been getting busier or calmer over time.

Save the report:

```bash
uptime > ~/project/uptime.log
```

*This step is checked by the lab.*

## 3. Understand Load Trends

Why three numbers? They are the average load over time:

1. **1 minute** (Traffic right now).
2. **5 minutes** (Traffic 5 mins ago).
3. **15 minutes** (Traffic 15 mins ago).

**Reading the Trend:**

- **1 min < 15 min**: Traffic is clearing up.
- **1 min > 15 min**: Traffic is building up (Jam starting).

Trend matters because a single instant can be misleading. A load spike that is already falling is a very different story from one that is still rising.

Extract the numbers using `awk`:

```bash
uptime | awk -F'load average: ' '{print $2}' > ~/project/load_averages.txt
cat ~/project/load_averages.txt
```

*This step is checked by the lab.*

## 4. Count CPU Cores (nproc)

Is Load `1.0` bad? It depends on your lanes (Cores).

- **1 Core**: Load 1.0 is 100% full.
- **4 Cores**: Load 1.0 is 25% full.

That is why core count changes the interpretation completely. The same load value can be harmless on a multi-core machine and severe on a single-core one.

Check your lanes with `nproc`:

```bash
nproc
```

Output:

```plaintext
4
```

(You have a 4-Lane highway).

Save it:

```bash
nproc > ~/project/core_count.txt
```

*This step is checked by the lab.*

## 5. Analyze System Health

Do the math:

1. **Check Load**: `cat ~/project/load_averages.txt` (First number).
2. **Check Cores**: `cat ~/project/core_count.txt`.

**Golden Rule**:

- **Load < Cores**: Smooth (**Safe**).
- **Load > Cores**: Traffic Jam (**Overloaded**).

This is a useful beginner rule of thumb, even though real performance analysis can be more nuanced depending on I/O waits and workload type.

In your LabEx environment, the load is likely much lower than the core count (Smooth).

*This step is checked by the lab.*

## 6. Summary

In this lab, you learned to read the Traffic Report. You learned:

- **uptime**: To check the volume of traffic (Load Average).
- **Trend Reading**: 1-min vs 15-min trends tell you if traffic is building up.
- **nproc**: To count the number of lanes (Cores).
- **The Rule**: Keep Load < Cores for a happy server.

Now you can tell if a server is actually slow or just working hard!

