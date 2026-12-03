# Swap Space

*Linux › Disk & Storage Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-swap-space

Krishna was the only infrastructure engineer at an edtech startup in Pune. The whole live class platform ran on two AWS t3.medium servers with 4 GB of RAM each: a Node.js API, a small Redis cache and an nginx reverse proxy. Every evening at 9 PM about 18,000 students joined the live doubt clearing session, and for months the servers coped.

Then a new feature shipped, and on a Tuesday night at 9:07 PM the API simply vanished. nginx returned 502 to every student for six minutes until systemd restarted the service. The next night it happened again at 9:04 PM. Krishna checked the logs and found one line from the kernel: `Out of memory: Killed process 1874 (node)`. Running `free -h` showed a row Krishna had never paid attention to: `Swap: 0B 0B 0B`. The server had no safety net at all. Upgrading both machines to t3.large would cost roughly ₹2,800 more per server every month, and the founder wanted to know if that was really the only answer.

![Map of this topic. A black header node reads Swap Space and points to a dashed box with six parts. Top row: what swap is, disk as overflow memory, in yellow. How the kernel uses it, cold pages move out. Creating a swapfile with fallocate, mkswap and swapon. Bottom row: swappiness, how eagerly Linux swaps, in yellow. Krishna's 9 PM crash, the OOM killer story. Interview questions, what they really ask, in grey.](../images/linux-swap-space/1796022047909-406852909.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Swap Space Actually Is

> 💡 **In one line**
> 
> Swap space is a part of the disk that the Linux kernel uses as overflow memory, moving rarely used pages of RAM out to disk so that active programs can keep running when physical memory runs short.

RAM is divided into **pages**, usually 4 KB each. Some hold file data the kernel has cached, and some hold *anonymous memory*: the heap and stack of running programs, such as a Node.js or Java heap. Cached file data can be dropped and read again later. Anonymous memory has no file behind it, so to free that RAM the kernel needs somewhere to put the data. That somewhere is swap.

Swap can live in two places. A **swap partition** is a dedicated partition on a disk, the traditional choice on physical servers. A **swapfile** is an ordinary file, usually `/swapfile`, that the kernel treats as swap. On cloud servers a swapfile is far more common because you can add, resize or remove it without touching partitions.

> Swap does not give you more fast memory. It gives you time and a cushion, so a short spike does not turn into a crash.

---

## 2. How the Kernel Decides What to Swap

As free memory gets low, the kernel starts reclaiming pages. It usually shrinks the page cache first, and it moves anonymous pages that have not been touched for a while out to swap. When the program touches a swapped out page again, the kernel reads it back from disk. That **major page fault** is slow compared to RAM.

![Flow from top to bottom. An app asks for memory, node wants 300 MB more. RAM is nearly full and the page cache has already shrunk. The kernel picks cold pages, memory not touched recently, highlighted in yellow. Those pages are written to swap, the /swapfile on the disk. Below that, the normal result in black: RAM is freed for the app and the request succeeds. A dashed arrow labelled swap also full leads to a grey node: the OOM killer kills the biggest process.](../images/linux-swap-space/1796022048685-332074133.png)

*Swap turns an out of memory crash into a slower but still running system.*

When there is no swap, or swap is also full, the kernel has one tool left: the **OOM killer**. It scores every process, mostly by memory used, and kills the highest scorer. On Krishna's server that was always the Node.js API, so the site went down instead of just getting slower.

---

## 3. Checking Swap on a Server

Most official Ubuntu and Amazon Linux cloud images on AWS come with no swap at all, so check first. The outputs below are from an Ubuntu 24.04 t3.medium; your numbers will differ.

#### Is there any swap?

```bash
swapon --show
free -h
```

*`swapon --show` lists active swap areas and prints nothing if there are none. `free -h` shows RAM and swap together.*

```plaintext
               total        used        free      shared  buff/cache   available
Mem:           3.7Gi       3.4Gi       118Mi       4.0Mi       236Mi       152Mi
Swap:             0B          0B          0B
```

Here `swapon --show` printed nothing, and the Swap row is all zeros. With only 152 MiB available, one more spike means the OOM killer.

#### Did the OOM killer already run?

```bash
sudo dmesg -T | grep -i "killed process"
```

*The kernel ring buffer records every OOM kill. `-T` prints readable timestamps.*

```plaintext
[Tue Nov 24 21:07:42 2026] Out of memory: Killed process 1874 (node) total-vm:22846012kB, anon-rss:2914320kB, file-rss:0kB, shmem-rss:0kB, UID:1001 pgtables:8124kB oom_score_adj:0
```

The important number is `anon-rss`: the Node.js process held about 2.8 GB of anonymous memory on a 4 GB machine.

#### Is the server swapping right now?

```bash
grep -E 'pswpin|pswpout' /proc/vmstat
```

*Counters of pages swapped in and out since boot. Run it twice a minute apart; if the numbers jump, the server is actively swapping.*

```plaintext
pswpin 18342
pswpout 52117
```

For a live view, `vmstat 1` prints a line per second; its `si` and `so` columns show swap in and out. Large, constant numbers there mean the server is thrashing: moving pages instead of doing work.

---

## 4. Creating a Swapfile Step by Step

These are the exact commands Krishna ran. They need root, they work on ext4 and XFS root disks, and they take under a minute.

![Two rows of steps. Top row from left to right: fallocate reserves 2 GB on disk. chmod 600 so only root can read it. mkswap writes the swap header, in yellow. An arrow drops to the second row: swapon, the kernel starts using it, in yellow. Then /etc/fstab so it survives a reboot. Finally a black node: swap ready, swappiness set to 10.](../images/linux-swap-space/1796022049354-701600975.png)

*Six steps from an empty disk to a permanent, tuned swapfile.*

```bash
sudo fallocate -l 2G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
```

*`fallocate` reserves the space instantly. `chmod 600` matters because swap can hold passwords and tokens from memory. `mkswap` formats the file and `swapon` activates it.*

```plaintext
Setting up swapspace version 1, size = 2 GiB (2147479552 bytes)
no label, UUID=6b1f0c7e-3d52-4a8e-9f21-0c4d8e7a51b2
```

That output comes from `mkswap`. If `swapon` complains that the file has holes, create it with `sudo dd if=/dev/zero of=/swapfile bs=1M count=2048` instead of `fallocate`.

#### Make it survive a reboot

```bash
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
swapon --show
```

*`swapon` alone lasts only until the next reboot. The line in `/etc/fstab` makes it permanent.*

```plaintext
NAME      TYPE SIZE USED PRIO
/swapfile file   2G   0B   -2
```

#### The same steps as a reusable script

```bash
#!/usr/bin/env bash
set -euo pipefail

SWAPFILE=/swapfile
SIZE="${1:-2G}"

if [[ $EUID -ne 0 ]]; then
  echo "Run this script with sudo" >&2
  exit 1
fi

if swapon --show=NAME --noheadings | grep -qx "$SWAPFILE"; then
  echo "$SWAPFILE is already active"
  exit 0
fi

fallocate -l "$SIZE" "$SWAPFILE"
chmod 600 "$SWAPFILE"
mkswap "$SWAPFILE"
swapon "$SWAPFILE"

if ! grep -q "^$SWAPFILE " /etc/fstab; then
  echo "$SWAPFILE none swap sw 0 0" >> /etc/fstab
fi

echo "vm.swappiness=10" > /etc/sysctl.d/99-swappiness.conf
sysctl -p /etc/sysctl.d/99-swappiness.conf
swapon --show
```

*add-swap.sh: safe to run twice because it exits early if the swapfile is already active and never adds a duplicate fstab line. Run it as `sudo ./add-swap.sh 2G` or put it in EC2 user data.*

---

## 5. Swappiness: How Eagerly Linux Swaps

`vm.swappiness` tells the kernel how willing to be to swap anonymous memory compared with dropping file cache. It accepts values from 0 to 200 on current kernels, and the default on most distributions is 60.

```bash
cat /proc/sys/vm/swappiness
sudo sysctl vm.swappiness=10
echo 'vm.swappiness=10' | sudo tee /etc/sysctl.d/99-swappiness.conf
```

*Read the current value, change it right now, then save it so it survives a reboot.*

```plaintext
60
vm.swappiness = 10
vm.swappiness=10
```

| Value | What it means in practice | Typical use |
|---|---|---|
| 0 | Avoid swapping anonymous memory until memory is critically low; swap is still not fully disabled | Rarely needed, can make OOM kills come sooner |
| 10 | Prefer dropping cache, swap only cold pages under real pressure | Most application servers and databases |
| 60 | Balanced default | Desktops and general systems |
| 100 or more | Treat swapping and cache dropping as equally cheap or cheaper | Fast swap such as zram |

> **Note**
> 
> Swappiness 0 does not turn swap off. To stop using swap, run `sudo swapoff -a` and remove the fstab line.

---

## 6. How Much Swap, and Which Kind

The old "twice your RAM" rule comes from tiny servers. Today swap is a cushion, not capacity. A common starting point looks like this.

| RAM on the server | Sensible swap to start with | Why |
|---|---|---|
| 2 GB or less | About 2 times RAM | Small machines hit spikes often |
| 2 GB to 8 GB | About equal to RAM, or 2 GB for app servers | Enough to absorb a spike |
| 8 GB to 64 GB | At least 4 GB | A cushion, not capacity |
| More than 64 GB | 4 GB or a little more | Huge swap only delays the inevitable |

Besides files and partitions there is **zram**, a compressed block device in RAM used as swap, the default on Fedora.

> 💡 **Kubernetes and swap**
> 
> For years the kubelet refused to start on a node with swap on, so guides said to run swapoff -a everywhere. Recent Kubernetes versions can use swap when the kubelet is configured for it, but many clusters still run with swap off. Check what your cluster expects first.

---

## 7. Krishna's 9 PM Crash, Replayed Properly

Here is how Krishna fixed the problem for good instead of buying bigger servers on day one.

1. **Confirm the cause:** `sudo dmesg -T | grep -i "killed process"` showed the node process killed at 9:07 PM with about 2.8 GB of anonymous memory.
2. **Add a cushion:** ran `add-swap.sh 2G` on both servers, so a spike pushes cold pages to disk instead of killing the API.
3. **Tune it:** set `vm.swappiness=10` so only idle pages, like the monitoring agent, get swapped.
4. **Cap the app:** started Node with `--max-old-space-size=2048` so the heap could never grow past 2 GB and eat the whole machine.
5. **Fix the real bug:** a heap snapshot showed the new feature caching every chat history in memory; it moved to Redis with a 30 minute expiry.
6. **Watch it:** added an alert when swap used stays above 50% for 10 minutes, because steady swapping means it is time to resize the server.

```plaintext
               total        used        free      shared  buff/cache   available
Mem:           3.7Gi       2.1Gi       402Mi       4.0Mi       1.2Gi       1.4Gi
Swap:          2.0Gi       186Mi       1.8Gi
```

*`free -h` at 9:15 PM the next night, during the peak. Only 186 MiB in swap, 1.4 GiB available, no OOM kills.*

The next three evenings passed with zero 502 errors, swap peaked at about 300 MiB, and the founder saved the ₹2,800 per server per month for now. Krishna wrote one more line in the runbook: if swap grows every day, the fix is more RAM, not more swap.

---

## 8. Common Myths

**✅ Pros**

- Reality: a small swap on a server absorbs short spikes and lets idle pages leave RAM.
- Reality: swap used is fine; constant swap in and swap out is the real warning sign.
- Reality: swappiness 0 only makes the kernel very reluctant; swapoff -a actually disables swap.
- Reality: swap buys time for a leak, it never fixes one.

**❌ Cons**

- Myth: servers with enough RAM should never have any swap.
- Myth: any swap usage means the server is about to die.
- Myth: setting swappiness to 0 turns swap off completely.
- Myth: adding more swap fixes a memory leak.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting the fstab line | Swap disappears after the next reboot | Add /swapfile none swap sw 0 0 and check after a reboot |
| Leaving the swapfile readable by everyone | Secrets from memory can be read from disk; swapon warns about insecure permissions | chmod 600 before mkswap |
| Using a huge swap to avoid buying RAM | The server thrashes and becomes slower than a crash | Keep swap small and resize the instance |
| Running swapoff -a on a busy server | All swapped pages must fit back in RAM, which can trigger the OOM killer | Check free -h first and do it in a quiet window |

---

## 10. Interview Questions on This Topic

Swap shows up in Linux rounds and in OOM kill incident scenarios.

| Question | What a strong answer includes |
|---|---|
| What is swap space? | Disk area for anonymous pages, partition or file, a cushion not extra speed |
| How do you add swap without a reboot? | fallocate, chmod 600, mkswap, swapon, then an fstab entry |
| What is swappiness? | vm.swappiness, 0 to 200, default 60, lower values prefer dropping cache |
| How do you know a server is swapping too much? | vmstat si and so, pswpin and pswpout in /proc/vmstat, slow response times |
| What happens with no swap and no free RAM? | Reclaim fails, the OOM killer kills the highest scoring process |

#### A weak answer and a strong one

> Swap is extra memory on the disk. If RAM is full, Linux uses swap.

> Swap is disk space where the kernel moves cold anonymous pages when RAM runs low, either a partition or a swapfile. It is much slower than RAM, so it is a cushion against spikes, not extra capacity. I keep swappiness around 10 on app servers and alert on sustained si and so in vmstat. On one project, adding a 2 GB swapfile stopped nightly OOM kills of a Node API while we fixed the actual memory leak.

The strong answer covers what gets swapped, tuning and monitoring, then ends with a real fix that separates the cushion from the root cause.

---

## 11. Try This Today

Use a free tier Ubuntu instance on AWS, a Multipass VM or WSL. It takes about 15 minutes.

- **Look first:** run `swapon --show`, `free -h` and `cat /proc/sys/vm/swappiness`.
- **Add 1 GB of swap:** run the four commands from section 4 with `-l 1G`, then check `swapon --show` again.
- **Make it permanent:** add the fstab line, reboot with `sudo reboot`, and confirm swap is still active.
- **Watch it work:** run `vmstat 1` in one terminal and `stress-ng --vm 1 --vm-bytes 90% --timeout 30s` in another, after `sudo apt install stress-ng`, and watch the si and so columns move.
- **Clean up:** run `sudo swapoff /swapfile`, remove the fstab line and delete the file.

---

## 12. Key Takeaways

- Swap is disk space the kernel uses for cold anonymous pages when RAM runs short.
- On cloud servers a swapfile is the easy choice: fallocate, chmod 600, mkswap, swapon and an fstab line.
- Without swap, a short memory spike goes straight to the OOM killer.
- vm.swappiness controls how eager the kernel is to swap; 10 suits most app servers, and 0 does not disable swap.
- Watch si and so in vmstat; constant swapping means you need more RAM or less memory use, not more swap.
- Next up is **/var/log**, which shows where Linux and your services write their logs and how to find the right one during an incident.
