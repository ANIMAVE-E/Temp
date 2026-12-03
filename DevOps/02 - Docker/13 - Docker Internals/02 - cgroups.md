# cgroups

*Docker › Docker Internals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-cgroups

Aadhya worked as a platform engineer at a food delivery startup in Hyderabad. One EC2 host with 16 GB of RAM ran six containers: the order API, a menu service, Redis, two small workers and an image resize worker that shrank restaurant photos. Nobody had set any resource limits. That worked fine until a Saturday dinner rush when a restaurant chain uploaded 9,000 high resolution photos at once.

The resize worker had a memory leak that only showed up under heavy load. In 25 minutes it grew to 13.4 GB. The host ran out of memory, and the Linux OOM killer had to pick a victim. It picked the order API, the biggest process left after the worker. For 18 minutes customers in three cities saw "Something went wrong" at checkout, and the team later counted about 4,200 failed orders. The worker that caused the trouble kept running happily. Aadhya spent the next week learning how Docker uses **cgroups**, and this lesson follows that week.

![Map of this topic. A black header node named cgroups points to a dashed box with six parts. What cgroups are, kernel limits for processes. Limits with docker run, memory, cpus and pids. How Docker uses them, runc writes cgroup files. When a limit is hit, throttling and OOM kills. Reading cgroup files under /sys/fs/cgroup on the host. And interview questions, what they really ask.](../images/docker-cgroups/1796028113147-703028149.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What cgroups Actually Are

> 💡 **In one line**
> 
> A cgroup (control group) is a Linux kernel feature that puts a set of processes into a group and then limits, accounts for and isolates how much CPU, memory, disk I/O and process IDs that group can use.

Namespaces decide what a container can *see*: its own process list, network and hostname. cgroups decide what a container can *use*. Without cgroups a container is just a normal process with a different view of the system, and it can eat every byte of RAM on the host, exactly like Aadhya's resize worker did.

cgroups were added to the Linux kernel in 2008. There are two versions. **cgroup v1** had a separate tree for each resource, which made it messy to manage. **cgroup v2** uses one unified tree mounted at `/sys/fs/cgroup`, and it is the default on Ubuntu 22.04 and later, RHEL 9, Debian 12, Amazon Linux 2023 and most current distributions. This lesson uses v2 everywhere.

Each kind of resource is handled by a **controller**. The ones you will touch most in Docker work are:

- **memory:** hard and soft memory limits, plus swap limits and OOM event counters.
- **cpu:** how much CPU time a group may use in each period, and its relative weight.
- **pids:** the maximum number of processes and threads, which stops fork bombs.
- **io:** read and write bandwidth or IOPS limits per block device.
- **cpuset:** which exact CPU cores and memory nodes the group may run on.

---

## 2. How Docker Turns Flags Into cgroups

When you pass `--memory` or `--cpus` to `docker run`, Docker itself does not police your container. It hands the numbers down the stack, and the kernel does the enforcing.

![Flow from top to bottom. docker run with --memory 512m and --cpus 1.5. Then dockerd, which stores the limits in the container HostConfig. Then containerd and runc, which create the container scope. Then the cgroup files memory.max, cpu.max and pids.max, highlighted in yellow. At the bottom the Linux kernel, which enforces the limits on every process inside the container.](../images/docker-cgroups/1796028113875-282819246.png)

*Docker only writes numbers into files. The kernel does the enforcing.*

The low level runtime `runc` creates a new cgroup for the container, writes the limits into files inside it, and moves the container's first process into that cgroup. Every child process the container starts later is born inside the same cgroup, so it cannot escape the limit.

Docker supports two **cgroup drivers**. With the `systemd` driver, the default on systemd hosts running cgroup v2, each container lives at `/sys/fs/cgroup/system.slice/docker-<id>.scope`. With the older `cgroupfs` driver it lives at `/sys/fs/cgroup/docker/<id>`. Kubernetes nodes should use the same driver in the kubelet and the container runtime, and that is usually systemd.

---

## 3. Finding a Container's cgroup on the Host

First confirm what your host runs. The outputs in this lesson are from an Ubuntu 24.04 EC2 instance with Docker Engine; your IDs and numbers will differ.

```bash
docker info --format '{{.CgroupDriver}} {{.CgroupVersion}}'
stat -fc %T /sys/fs/cgroup/
cat /sys/fs/cgroup/cgroup.controllers
```

*The driver and version Docker uses, the file system type of the cgroup mount, and the controllers the kernel offers.*

```plaintext
systemd 2
cgroup2fs
cpuset cpu io memory hugetlb pids rdma misc
```

`cgroup2fs` means the host is on cgroup v2. If you see `tmpfs` instead, the host is still on v1.

Now find where a running container sits. Every process lists its cgroup in `/proc/<pid>/cgroup`.

```bash
PID=$(docker inspect --format '{{.State.Pid}}' resizer)
cat /proc/"$PID"/cgroup
systemd-cgls --no-pager -u system.slice | grep docker | head -3
```

*Read the cgroup of the container's main process, then list Docker scopes in the systemd tree.*

```plaintext
0::/system.slice/docker-3f9c2a7d41be8e0c6d2b9a51f4e7c03a9d8b6e21c4f5a7b9d0e3c6f8a1b2d4e6.scope
├─docker-3f9c2a7d41be8e0c6d2b9a51f4e7c03a9d8b6e21c4f5a7b9d0e3c6f8a1b2d4e6.scope
├─docker-91ab07c5d3e2f4a6b8c0d1e3f5a7b9c2d4e6f8a0b1c3d5e7f9a2b4c6d8e0f1a3.scope
├─docker-c47e1d9a0b3f5e7c9d2a4b6e8f0a1c3e5d7b9f2a4c6e8d0b1f3a5c7e9d2b4f6a.scope
```

The `0::` prefix is how cgroup v2 shows its single unified hierarchy.

---

## 4. Setting Limits With docker run

Here is the resize worker started properly. Each flag becomes a value in a cgroup file.

```bash
docker run -d --name resizer \
  --memory 512m \
  --memory-swap 512m \
  --cpus 1.5 \
  --pids-limit 200 \
  registry.example.com/img-resizer:2.4
```

*A 512 MB hard memory cap with no extra swap, one and a half CPUs, and at most 200 processes or threads.*

```bash
CID=$(docker inspect --format '{{.Id}}' resizer)
CG=/sys/fs/cgroup/system.slice/docker-$CID.scope
cat "$CG"/memory.max "$CG"/memory.swap.max "$CG"/cpu.max "$CG"/pids.max
```

*Read the limits straight from the kernel files.*

```plaintext
536870912
0
150000 100000
200
```

`memory.max` is 512 MiB in bytes. `memory.swap.max` is 0 because `--memory-swap` equals `--memory`, which means no swap on top. `cpu.max` reads as 150,000 microseconds of CPU time in every 100,000 microsecond period, which is 1.5 CPUs. A container with no limit shows `max` in these files.

| docker run flag | cgroup v2 file | What it does |
|---|---|---|
| --memory 512m | memory.max | Hard cap; going over triggers the OOM killer inside the cgroup |
| --memory-reservation 256m | memory.low | Soft guarantee; the kernel prefers to reclaim from other groups first |
| --memory-swap 512m | memory.swap.max | Total memory plus swap; equal to --memory means no swap |
| --cpus 1.5 | cpu.max | Quota of CPU time per 100 ms period |
| --cpu-shares 512 | cpu.weight | Relative share when CPUs are busy, not a hard cap |
| --cpuset-cpus 0,1 | cpuset.cpus | Pins the container to specific cores |
| --pids-limit 200 | pids.max | Maximum processes and threads |
| --device-write-bps /dev/nvme0n1:20mb | io.max | Caps write bandwidth on that device |

To watch usage against limits for all containers, use `docker stats`. It reads these same cgroup files.

```bash
docker stats --no-stream resizer redis order-api
```

```plaintext
CONTAINER ID   NAME        CPU %     MEM USAGE / LIMIT     MEM %     NET I/O           BLOCK I/O         PIDS
3f9c2a7d41be   resizer     148.62%   498.3MiB / 512MiB     97.32%    1.2MB / 845kB     0B / 12.3MB       23
91ab07c5d3e2   redis       0.41%     38.2MiB / 1GiB        3.73%     18.4MB / 22.1MB   0B / 4.1MB        6
c47e1d9a0b3f   order-api   12.08%    911.6MiB / 2GiB       44.51%    96.3MB / 120MB    0B / 0B           58
```

CPU above 100% is normal here: 100% means one full core, so the resizer is using almost all of its 1.5 CPU quota.

---

## 5. What Happens When a Limit Is Hit

CPU and memory behave very differently at the limit, and this difference matters on call.

#### CPU: the container slows down

When a container uses its full `cpu.max` quota inside a period, the kernel pauses it until the next period starts. This is **throttling**. Requests get slower, nothing crashes. `cpu.stat` shows it.

```bash
cat /sys/fs/cgroup/system.slice/docker-"$CID".scope/cpu.stat
```

```plaintext
usage_usec 8423190
user_usec 7911022
system_usec 512168
nr_periods 4210
nr_throttled 1876
throttled_usec 41233871
nr_bursts 0
burst_usec 0
```

Here 1,876 of 4,210 periods were throttled, about 45%. If latency is high and the host CPU looks idle, check `nr_throttled` before anything else.

#### Memory: the container gets killed

![Flow in two rows. First row: the app allocates and usage grows. It hits memory.max, the hard limit, highlighted in yellow. The kernel reclaims by dropping page cache. Second row: the OOM killer acts only in this cgroup, highlighted in yellow. The container ends with exit code 137 and OOMKilled is true.](../images/docker-cgroups/1796028114608-303136910.png)

*Memory cannot be throttled like CPU, so the kernel reclaims cache first and then kills a process inside the group.*

Memory cannot be paused like CPU time. When usage hits `memory.max`, the kernel first tries to free page cache inside the cgroup. If that is not enough, the OOM killer kills a process *inside that cgroup only*. The rest of the host is safe. That single fact would have saved Aadhya's order API.

```bash
cat /sys/fs/cgroup/system.slice/docker-"$CID".scope/memory.events
docker inspect --format '{{.State.OOMKilled}} {{.State.ExitCode}}' resizer
```

```plaintext
low 0
high 0
max 1843
oom 3
oom_kill 3
oom_group_kill 0
true 137
```

Exit code 137 is 128 plus 9, meaning the process got SIGKILL. `oom_kill 3` shows the kernel killed a process three times. With a restart policy, Docker brings the container back each time, so the history lives in these counters and in `dmesg`, which shows lines like `Memory cgroup out of memory: Killed process`.

> **Note**
> 
> Runtimes like the JVM, Node.js and Go read cgroup limits to size their heaps. Modern Java is container aware, so `-XX:MaxRAMPercentage=75` gives the heap 75% of `memory.max` instead of 75% of the whole host. Always leave room for non heap memory.

---

## 6. Limits in Docker Compose and on Running Containers

Most teams start containers with Compose, so the limits belong in the Compose file where they are reviewed like code.

```yaml
services:
  resizer:
    image: registry.example.com/img-resizer:2.4
    restart: unless-stopped
    deploy:
      resources:
        limits:
          cpus: "1.5"
          memory: 512M
          pids: 200
        reservations:
          memory: 256M
  order-api:
    image: registry.example.com/order-api:7.1
    restart: unless-stopped
    deploy:
      resources:
        limits:
          cpus: "2"
          memory: 2G
```

*compose.yaml with limits for both services. docker compose up applies deploy.resources.limits on a single host.*

You can also change limits on a running container without a restart. `docker update` rewrites the cgroup files in place.

```bash
docker update --memory 768m --memory-swap 768m resizer
cat /sys/fs/cgroup/system.slice/docker-"$CID".scope/memory.max
```

```plaintext
resizer
805306368
```

In Kubernetes the idea is the same. Pod `resources.limits.memory` becomes `memory.max` and `limits.cpu` becomes `cpu.max` in the pod's cgroup, so everything in this lesson carries straight over.

---

## 7. Aadhya's Incident, Replayed Properly

Here is what Aadhya changed, step by step, and what happened during the next big upload.

1. **Measure first:** ran `docker stats` for a full day of normal traffic and noted the peak memory and CPU of each container.
2. **Set limits with headroom:** about 30% above the observed peak, so the order API got 2 GB and the resize worker got 512 MB.
3. **Disable extra swap:** set `memory-swap` equal to memory so a leaking worker fails fast instead of crawling.
4. **Cap processes:** added a `pids` limit of 200 to every worker.
5. **Tune the runtime:** set `-XX:MaxRAMPercentage=75` for the Java order API.
6. **Alert on kills:** exported `oom_kill` from `memory.events` and `nr_throttled` from `cpu.stat` to the monitoring system.

Three weeks later another chain uploaded 11,000 photos. The resize worker hit its 512 MB limit, got OOM killed inside its own cgroup and was restarted by Docker. Photos took a little longer to process. The order API never noticed, and checkout stayed green for the whole evening.

> 💡 **What changed**
> 
> The leak was still there. What changed was the blast radius. With cgroup limits, a bad container can only hurt itself, and the kernel keeps every other container on the host safe.

---

## 8. Common Myths

**✅ Pros**

- Reality: by default a container has no memory or CPU limit at all and can use the whole host.
- Reality: a CPU limit throttles the container, it never kills it.
- Reality: the OOM killer acts inside the container's cgroup when that container hits its own limit.
- Reality: docker stats only reports usage; the kernel enforces limits through cgroup files.

**❌ Cons**

- Myth: containers are isolated, so one container cannot starve another.
- Myth: a container that goes over its CPU limit gets killed.
- Myth: when a container runs out of memory, the whole host crashes.
- Myth: Docker watches containers and stops them when they use too much.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running containers with no limits | One leak takes down every other service on the host | Set memory and CPU limits on every container |
| Setting the JVM heap equal to the memory limit | Heap plus off heap memory crosses memory.max and gets OOM killed | Use MaxRAMPercentage around 75 and leave headroom |
| Reading only host CPU when latency is high | The host looks idle while the container is throttled | Check nr_throttled in cpu.stat |
| Treating exit code 137 as a code bug | Time wasted reading app logs that end abruptly | Check OOMKilled in docker inspect and memory.events |
| Setting limits by guesswork | Limits too tight cause constant restarts | Measure peaks with docker stats, then add headroom |

---

## 10. Interview Questions on This Topic

cgroups come up whenever an interviewer asks how containers really work, often right after namespaces.

| Question | What a strong answer includes |
|---|---|
| What are cgroups? | Kernel feature to group processes and limit, account and isolate CPU, memory, I/O and pids |
| Namespaces vs cgroups? | Namespaces control what a process sees; cgroups control what it can use |
| What happens when a container hits its memory limit? | Kernel reclaims cache, then the OOM killer acts inside the cgroup, exit 137, OOMKilled true |
| What does --cpus 1.5 do? | Writes cpu.max as 150000 100000, so the container is throttled after its quota |
| cgroup v1 vs v2? | v1 has a tree per controller; v2 has one unified tree at /sys/fs/cgroup |

#### A weak answer and a strong one

> cgroups are used by Docker to limit resources like CPU and memory for containers.

> cgroups are a kernel feature that groups processes and limits what they can use. Docker passes flags like --memory and --cpus down to runc, which writes memory.max and cpu.max for the container's cgroup. Hitting the CPU quota throttles the container, while hitting memory.max ends in an OOM kill inside that cgroup with exit code 137. I once traced slow APIs to nr_throttled in cpu.stat and raised the CPU limit.

The strong answer names the real files, explains the different behaviour of CPU and memory, and ends with a real debugging story.

---

## 11. Try This Today

You need any Linux machine with Docker: a free tier EC2 instance, a Multipass VM or WSL with Docker installed. It takes about 15 minutes.

- **Check your setup:** run `docker info --format '{{.CgroupDriver}} {{.CgroupVersion}}'` and `stat -fc %T /sys/fs/cgroup/`.
- **Start a limited container:** `docker run -d --name lab --memory 100m --memory-swap 100m --cpus 0.5 nginx:1.27`.
- **Read the files:** find the scope with `cat /proc/$(docker inspect --format '{{.State.Pid}}' lab)/cgroup` and read `memory.max` and `cpu.max`.
- **Trigger an OOM kill:** run `docker exec lab sh -c 'head -c 300M /dev/zero | tail'`, then check `memory.events` and `dmesg | tail`.
- **Clean up:** `docker rm -f lab`.

---

## 12. Key Takeaways

- cgroups limit what a group of processes can use; namespaces limit what it can see.
- Docker flags like --memory, --cpus and --pids-limit become memory.max, cpu.max and pids.max in the container's cgroup.
- Containers have no limits by default, so one leak can starve every neighbour.
- Hitting the CPU limit means throttling; hitting the memory limit means an OOM kill inside that cgroup with exit code 137.
- cgroup v2 is the modern default with one unified tree at /sys/fs/cgroup.
- Next up is **Union File System**, which explains how Docker stacks image layers into the single file system a container sees.
