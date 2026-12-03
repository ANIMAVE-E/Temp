# High Memory Usage

*Linux › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-high-memory-usage

Arnav worked as a DevOps engineer at an edtech startup in Pune that ran live coding classes every evening. The class API was a Node.js service on four EC2 t3.large servers with 8 GB of RAM each. For two weeks, at almost the same time every night, around 8:40 PM, one server would go quiet. About 3,000 students on that server froze mid class, and the API stayed down for 14 minutes until someone logged in and started it again.

The first fix the team tried was money. They moved the four servers to r6i.large machines with 16 GB each, which added about ₹11,000 to the monthly AWS bill. The crash simply moved to 1:30 AM. Arnav realised that nobody had actually looked at where the memory was going. Bigger servers only bought time. This lesson walks through the questions Arnav learnt to ask, in the order an experienced engineer asks them.

![Map of this topic. A black header node reads High Memory Usage and points to six parts. Where RAM goes, apps, cache and kernel. Leak or real need, watch RSS over time. First look, free and /proc/meminfo. Fix it properly, limits, swap and code. Find the process, ps, top and the OOM killer. Interview questions, what they really ask.](../images/linux-high-memory-usage/1796022483593-280093182.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What High Memory Usage Really Means

> 💡 **In one line**
> 
> High memory usage is a real problem only when the memory that applications can still get, shown as available, runs low enough that the kernel starts swapping heavily or the OOM killer begins ending processes.

A Linux server almost always looks full. The kernel keeps recently read files in RAM as **page cache**, because unused RAM is wasted RAM. When an application asks for more memory, the kernel quietly drops some of that cache and hands the pages over. So a dashboard showing 95% used can be perfectly healthy.

The trouble starts when the memory is held by applications themselves. That memory, called **anonymous memory**, has no file behind it, so the kernel cannot simply drop it. It can only push it to swap, if swap exists, or kill something.

![How RAM is shared and what happens when it runs out. A black node, physical RAM of 8 GB on a t3.large, splits into three parts: app memory, heap and stack, which is anonymous. Page cache, file data that is reclaimable, highlighted in yellow. Kernel memory, slab and page tables. App memory and page cache lead to RAM runs low, MemAvailable near zero. That leads to reclaim first, drop cache and use swap, in yellow. If that is still not enough, a black node shows the OOM killer ends a process.](../images/linux-high-memory-usage/1796022488680-733328804.png)

*Cache is given back first. Only when app memory itself fills RAM does the OOM killer step in.*

- **Anonymous memory:** heap, stack and buffers that a program allocated. This is what a leak grows.
- **Page cache:** copies of file data kept for speed. Reclaimable at almost no cost.
- **Slab:** kernel objects such as inode and dentry caches. Mostly reclaimable.
- **Swap:** disk space the kernel uses to park anonymous pages. Much slower than RAM.

---

## 2. First Look: free and /proc/meminfo

Start with the whole machine before you blame any single process. This is what Arnav saw on the failing server at 8:38 PM, two minutes before the crash. It is an Ubuntu 24.04 server on AWS; your numbers will differ.

```bash
free -h
```

*`free -h` prints memory and swap in human readable units.*

```plaintext
               total        used        free      shared  buff/cache   available
Mem:           7.7Gi       7.3Gi       183Mi       2.1Mi       304Mi       392Mi
Swap:             0B          0B          0B
```

Read it right to left. **available** is only 392 MiB out of 7.7 GiB, and **buff/cache** is tiny, so there is almost nothing left to reclaim. There is no swap either. This server is genuinely out of memory, not just showing a scary used number.

```bash
grep -E 'MemTotal|MemFree|MemAvailable|^Cached|SwapTotal|SwapFree|Committed_AS' /proc/meminfo
```

*`/proc/meminfo` is where free gets its numbers. The values are in kB.*

```plaintext
MemTotal:        8029236 kB
MemFree:          187412 kB
MemAvailable:     402160 kB
Cached:           298504 kB
SwapTotal:             0 kB
SwapFree:              0 kB
Committed_AS:   10284512 kB
```

`Committed_AS` is the memory that processes have asked for in total, about 9.8 GB here, more than the RAM on the box. Linux allows this overcommit by default, betting that not every program will touch everything it reserved. When the bet fails, the OOM killer settles the bill.

---

## 3. Finding the Hungry Process

Now find out who holds the memory. Sort every process by **RSS**, the resident set size, which is the RAM a process is actually using right now.

```bash
ps -eo pid,user,rss,%mem,etime,comm --sort=-rss | head -4
```

*RSS is in KiB. `etime` shows how long each process has been running.*

```plaintext
    PID USER       RSS %MEM     ELAPSED COMMAND
   2314 app    6912340 86.0    05:41:12 node
    981 root     48212  0.6  6-02:11:40 containerd
    614 root     27880  0.3  6-02:12:05 amazon-ssm-agen
```

One process, the Node API, holds 6.6 GiB, or 86% of RAM, after running for 5 hours and 41 minutes. In `top`, press **Shift+M** to sort by memory and see the same thing live. For a closer look at a single process, read its status file:

```bash
grep -E 'VmRSS|VmSwap' /proc/2314/status
sudo pmap -x 2314 | tail -1
```

*`VmRSS` is the RAM in use. `pmap -x` totals every memory mapping of the process.*

```plaintext
VmRSS:	 6912340 kB
VmSwap:	       0 kB
total kB        12201844 6912340 6898112
```

| Column | What it means | Use it for |
|---|---|---|
| VSZ / total-vm | All memory the process has mapped, used or not | Rarely useful, often huge |
| RSS / VmRSS | Pages of the process currently in RAM | The main number in a memory incident |
| %MEM | RSS as a share of total RAM | Quick ranking in ps and top |
| VmSwap | Pages of the process pushed to swap | Spotting a process living on disk |
| Dirty (pmap) | Pages changed in memory | Anonymous memory that cannot be dropped |

> **Note**
> 
> RSS counts shared libraries in every process that uses them, so adding RSS across all processes can exceed total RAM. For one big process like this, RSS is still the right number to watch.

---

## 4. Did the OOM Killer Strike?

When RAM and swap are both exhausted, the kernel's **OOM killer** picks the process with the highest `oom_score`, which is mostly the biggest memory user, and sends it SIGKILL. The process gets no chance to log anything, so the evidence is in the kernel log, not in the app's own logs.

```bash
journalctl -k --since "today" | grep -iE 'oom-killer|out of memory'
```

*`-k` shows only kernel messages. `dmesg -T | grep -i oom` works too.*

```plaintext
Nov 28 20:41:07 ip-10-0-2-15 kernel: node invoked oom-killer: gfp_mask=0x140cca(GFP_HIGHUSER_MOVABLE|__GFP_COMP), order=0, oom_score_adj=0
Nov 28 20:41:07 ip-10-0-2-15 kernel: Out of memory: Killed process 2314 (node) total-vm:12201844kB, anon-rss:7489020kB, file-rss:1024kB, shmem-rss:0kB, UID:1001 pgtables:15212kB oom_score_adj:0
```

`anon-rss:7489020kB` confirms the memory was anonymous, which is what a leak looks like. systemd also records the reason the unit stopped:

```bash
systemctl status api --no-pager | head -6
```

```plaintext
× api.service - Live class API
     Loaded: loaded (/etc/systemd/system/api.service; enabled; preset: enabled)
     Active: failed (Result: oom-kill) since Sat 2026-11-28 20:41:08 IST; 3min ago
   Duration: 5h 41min 12.004s
    Process: 2314 ExecStart=/usr/bin/node /opt/api/server.js (code=killed, signal=KILL)
   Main PID: 2314 (code=killed, signal=KILL)
```

`Result: oom-kill` with `signal=KILL` is the fingerprint. The unit had no `Restart=` setting, which is why the API stayed down for 14 minutes every night.

---

## 5. Leak or Real Need?

A process can be big for two very different reasons. Either it really needs that much memory for its workload, or it keeps allocating and never releases. The only reliable way to tell is to watch RSS over time under normal traffic.

```bash
#!/usr/bin/env bash
set -euo pipefail

pid="${1:?usage: memwatch.sh PID}"

while kill -0 "$pid" 2>/dev/null; do
  rss_kb=$(awk '/^VmRSS/ {print $2}' "/proc/$pid/status")
  printf '%s %s MiB\n' "$(date +%H:%M)" "$((rss_kb / 1024))"
  sleep 60
done
```

*memwatch.sh prints the RSS of one process every minute until it exits. Run it with `./memwatch.sh 2314 | tee rss.log`.*

```plaintext
14:00 1210 MiB
14:01 1229 MiB
14:02 1247 MiB
14:03 1266 MiB
14:04 1284 MiB
```

Arnav ran it on a freshly restarted server. RSS climbed by about 18 MiB every minute and never came down, even when traffic dropped after classes. That is a leak. A process that grows during peak load and then flattens or falls is simply busy.

![Triage flow for a memory incident from top to bottom. First free -h, is available low? Then ps sorted by RSS, which process is big? Then watch RSS, growing every minute?, in yellow. From there it splits into two branches side by side. Yes, keeps growing, leak, fix the code, in yellow. No, flat but high, real need, resize. Both branches lead to a black node: add a cgroup limit with MemoryHigh and MemoryMax.](../images/linux-high-memory-usage/1796022489450-275684562.png)

*Whatever the cause, finish by putting a limit around the service so one process cannot take the whole box down.*

If you have sysstat installed, `pidstat -r -p 2314 60` gives the same trend with less code. In a Node, Java or Python service, the next step is a heap snapshot, which usually points to a cache or a list that only ever grows.

---

## 6. Fixing It Properly: Limits, Swap and Code

A good fix has three layers: stop one service from taking down the server, recover automatically if it hits its limit, and remove the real cause. On any modern distribution with cgroup v2, which is the default on Ubuntu 22.04 and later and on RHEL 9, systemd can enforce memory limits per service.

```bash
sudo systemctl edit api
```

*This opens a drop-in file at `/etc/systemd/system/api.service.d/override.conf`.*

```plaintext
[Service]
Environment=NODE_OPTIONS=--max-old-space-size=4096
MemoryHigh=5G
MemoryMax=6G
Restart=on-failure
RestartSec=5
```

*The contents of the drop-in.*

- **MemoryHigh=5G:** above this the kernel throttles the service and reclaims its memory hard. It slows down but keeps running, which gives your alert time to fire.
- **MemoryMax=6G:** a hard ceiling. If the service crosses it, the OOM killer acts inside this cgroup only, so sshd, the agents and the rest of the server stay safe.
- **--max-old-space-size=4096:** caps the V8 heap at 4 GiB, so Node fails fast with a clear heap error instead of growing forever.
- **Restart=on-failure:** systemd starts the service again five seconds after an OOM kill instead of leaving it down.

```bash
sudo systemctl restart api
systemctl show api -p MemoryCurrent -p MemoryHigh -p MemoryMax
```

```plaintext
MemoryCurrent=2318475264
MemoryHigh=5368709120
MemoryMax=6442450944
```

Then add an alert that fires long before the kernel has to act. If you run Prometheus with node_exporter, this rule warns when less than 15% of memory is available for five minutes:

```yaml
groups:
  - name: memory
    rules:
      - alert: LowMemoryAvailable
        expr: node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes < 0.15
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: "Less than 15% memory available on {{ $labels.instance }}"
```

*A Prometheus alerting rule based on MemAvailable, not on used memory.*

| Fix | What it solves | What it does not solve |
|---|---|---|
| Bigger instance | A genuine, steady need for more RAM | A leak, which just takes longer to fill it |
| Swap file | Short spikes and idle pages | Constant pressure, which makes everything slow |
| MemoryHigh and MemoryMax | One service hurting the whole server | The bug inside the service |
| Restart=on-failure | Long outages after a kill | Repeated kills every few hours |
| Fixing the code | The real leak | Nothing, if it is done right |

> 💡 **Why limits come first**
> 
> A limit does not fix a leak, but it turns a server wide outage into one service restarting in five seconds. That buys the calm you need to find the real bug in daylight.

---

## 7. Arnav's Incident, Replayed Properly

Here is the same problem handled with the steps from this lesson. It took one afternoon instead of two weeks of guessing.

1. **Check the machine:** `free -h` shows available at 392 MiB with almost no cache, so the pressure is real.
2. **Find the process:** `ps --sort=-rss` shows the Node API at 86% of RAM.
3. **Confirm the kill:** `journalctl -k` shows `Out of memory: Killed process 2314 (node)` at 20:41.
4. **Measure the trend:** memwatch.sh shows RSS rising about 18 MiB per minute, even off peak.
5. **Contain it:** a systemd drop-in adds MemoryHigh, MemoryMax and Restart=on-failure.
6. **Fix the cause:** a heap snapshot shows an in memory Map of class sessions that never evicted old entries. The developers replace it with an LRU cache capped at 50,000 entries.
7. **Right size:** RSS now stays flat around 1.4 GiB, so the servers go back to t3.large and the extra ₹11,000 a month disappears.

Three weeks later the API had not been OOM killed once, and the low memory alert had stayed silent every evening.

---

## 8. Common Myths

**✅ Pros**

- Reality: low free memory is normal; watch the available column instead.
- Reality: a leak fills any size of RAM, a bigger box only delays the crash.
- Reality: swap helps with spikes, but constant swapping makes a server crawl.
- Reality: dropping caches only throws away useful data the kernel would reclaim anyway.

**❌ Cons**

- Myth: if free shows little free memory, the server is in trouble.
- Myth: more RAM always fixes high memory usage.
- Myth: adding a big swap file solves memory problems for good.
- Myth: running echo 3 into drop_caches frees memory and speeds things up.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Alerting on used memory | Alerts fire all day because of page cache | Alert on MemAvailable as a share of total |
| Looking only at app logs | An OOM kill leaves no app log at all | Check journalctl -k and systemctl status |
| Restarting and moving on | The leak returns at the same time tomorrow | Measure RSS over time and find the cause |
| Adding VSZ across processes | Totals look many times bigger than RAM | Rank by RSS and look at one process |
| No limit on the main service | One process takes sshd and agents down too | Set MemoryHigh and MemoryMax with systemd |

---

## 10. Interview Questions on This Topic

Memory troubleshooting is a favourite scenario round question because it shows whether a candidate understands the kernel or only the dashboard.

| Question | What a strong answer includes |
|---|---|
| free shows 100 MB free. Is that a problem? | Page cache, the available column, when it really matters |
| How do you find the process using the most RAM? | ps sorted by RSS, top with Shift+M, /proc/PID/status |
| What is the OOM killer? | Kernel kills the highest oom_score process with SIGKILL when memory runs out |
| How do you prove a process was OOM killed? | journalctl -k or dmesg, Result: oom-kill in systemctl status |
| How do you tell a leak from real usage? | RSS trend over time, flat versus always rising, then heap analysis |
| How do you protect a server from one hungry service? | cgroup limits with MemoryHigh and MemoryMax, Restart policy |

#### A weak answer and a strong one

> I would check top, find the process using the most memory and restart it. If it keeps happening I would increase the RAM.

> First I check free -h and look at available, not free, because cache is reclaimable. Then I rank processes by RSS and check journalctl -k for OOM kills. To tell a leak from real need I track RSS over time. I contain it with MemoryHigh and MemoryMax in a systemd drop-in plus Restart=on-failure, then fix the root cause. Last month that approach showed a cache that never evicted entries, and we went back to smaller instances.

The second answer follows an order, explains why each step comes next, and separates containment from the real fix. Interviewers listen for exactly that difference.

---

## 11. Try This Today

Cause a safe OOM kill inside a memory limited cgroup and find the evidence, all on a free VM. Use WSL, Multipass or a free tier Ubuntu instance, never a shared server.

- **Install the tool:** `sudo apt install -y stress-ng`.
- **Watch memory:** in a second terminal run `watch -n 1 free -h`.
- **Trigger the kill:** `sudo systemd-run --scope -p MemoryMax=200M -p MemorySwapMax=0 stress-ng --vm 1 --vm-bytes 500M --timeout 20s`. The worker asks for 500 MB inside a 200 MB box.
- **Find the proof:** `journalctl -k --since "5 min ago" | grep -i oom` and read the Killed process line.
- **Explain it:** write two lines on why only the stress worker died and the rest of the VM kept running.

---

## 12. Key Takeaways

- Linux uses spare RAM as cache, so judge memory by the available column, not free.
- Anonymous memory held by applications is what leaks grow and what the OOM killer targets.
- ps sorted by RSS, top with Shift+M and /proc/PID/status find the hungry process.
- An OOM kill leaves proof in journalctl -k and Result: oom-kill in systemctl status.
- Watching RSS over time is how you tell a leak from a real need.
- MemoryHigh, MemoryMax and Restart=on-failure contain the damage while you fix the code.
- Next up is **Permission Denied Errors**, which shows how to work out exactly which check failed when Linux refuses to let a user or service touch a file.
