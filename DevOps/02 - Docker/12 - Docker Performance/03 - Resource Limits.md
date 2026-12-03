# Resource Limits

*Docker › Docker Performance*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-resource-limits

Aarav was the only DevOps engineer at an edtech startup in Pune that ran mock tests for engineering entrance exams. Everything lived on one big EC2 machine with 8 vCPUs and 16 GB of RAM: the exam API, a Redis cache, an Nginx proxy, a PDF report worker and five smaller containers. Nobody had ever set a single limit on any of them. For months it did not matter.

Then came result day. At 6 PM about 40,000 students logged in together, and the report worker started building score PDFs for all of them. A memory leak in the PDF library made it grow past 13 GB, and it pinned all 8 cores while doing it. The exam API went from 180 ms responses to 6 second timeouts. For 22 minutes students saw a spinner, the support inbox filled up, and finally the kernel OOM killer stepped in. Aarav spent the night asking one question: why could one container take the whole machine?

The answer was simple. By default, a Docker container can use all the CPU and memory the host has. Limits are something you have to ask for. This lesson shows how they work, what happens when a container hits one, and how Aarav set them properly.

![Map of this topic. A black header node reads Resource Limits and points to six parts in a dashed box. Top row: why limits matter, the noisy neighbour; how Docker enforces limits, through cgroup v2 files; memory limits, OOM kill and exit 137. Bottom row: CPU limits, throttling and not killing; right sizing with docker stats and Compose; and interview questions, what they really ask.](../images/docker-resource-limits/1796028184460-628462630.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Resource Limits Are

> 💡 **In one line**
> 
> Resource limits are caps you set on a container, such as memory, CPU time and number of processes, which the Linux kernel enforces through cgroups so that one container cannot starve the others on the same host.

A container is just a Linux process with some isolation around it. Namespaces control what the process can *see*. Cgroups control how much it can *use*. Docker sets up a cgroup for every container, but unless you pass limit flags, that cgroup has no ceiling at all.

This is the **noisy neighbour** problem. It rarely needs an attacker. A memory leak, an infinite loop, a load test pointed at the wrong host or a batch job that runs longer than planned is enough. On a shared host, an unlimited container is only as safe as its worst bug.

---

## 2. How Docker Enforces Limits

Docker does not police your containers itself. It writes your limits into a few small files, and the kernel does the rest. On a modern host like Ubuntu 24.04, Debian 12 or Amazon Linux 2023, that means **cgroup v2**.

![Flow from top to bottom. docker run with --memory 1g and --cpus 2. Then dockerd and containerd put the limits in the OCI runtime spec. Then runc creates the container cgroup. Then the cgroup v2 files memory.max, cpu.max and pids.max hold the values, highlighted in yellow. At the bottom, in black, the Linux kernel enforces them: it throttles CPU and OOM kills on memory.](../images/docker-resource-limits/1796028185353-344866252.png)

*Docker only writes the numbers. The kernel enforces them on every scheduling tick and every memory allocation.*

You can see those files yourself. With cgroup v2, a container gets its own cgroup namespace by default, so inside the container its own cgroup appears at `/sys/fs/cgroup`.

```bash
docker run -d --name api --memory 512m --cpus 1.5 --pids-limit 200 nginx:1.27
docker exec api cat /sys/fs/cgroup/memory.max /sys/fs/cgroup/cpu.max /sys/fs/cgroup/pids.max
docker info --format '{{.CgroupVersion}} {{.CgroupDriver}}'
```

*Start a limited container, read its cgroup files, then confirm the cgroup version and driver on the host.*

```plaintext
536870912
150000 100000
200
2 systemd
```

512 MiB becomes 536870912 bytes. `--cpus 1.5` becomes `150000 100000`, which means 150 ms of CPU time in every 100 ms period, the same as one and a half cores. On the host side, the same files live under `/sys/fs/cgroup/system.slice/docker-<container id>.scope/` when the systemd cgroup driver is in use.

---

## 3. Memory Limits and the OOM Killer

Memory is the limit that hurts most when it is wrong, because memory cannot be slowed down. If a container goes over its hard limit and the kernel cannot reclaim enough cache, the kernel kills a process inside that container.

| Flag | What it does | Example |
|---|---|---|
| --memory or -m | Hard ceiling on RAM. Going over it ends in an OOM kill. | --memory 1g |
| --memory-swap | Total of RAM plus swap. Set it equal to --memory to allow no swap. | --memory-swap 1g |
| --memory-reservation | Soft limit. The kernel pushes the container back towards it when the host is short of memory. | --memory-reservation 768m |
| --oom-kill-disable | Stops the OOM killer for this container. Only safe with --memory set, and still risky. | Avoid in production |

If you set `--memory` but leave `--memory-swap` unset, and the host has swap, the container may use as much swap as its memory limit. On hosts with swap, a leaking container can slow everything down by swapping before it dies.

#### Proving a container was OOM killed

```bash
docker run -d --name leaky --memory 256m --memory-swap 256m python:3.12-slim \
  python -c "a = []
while True: a.append(' ' * 10_000_000)"
sleep 5
docker inspect --format '{{.State.ExitCode}} {{.State.OOMKilled}}' leaky
```

*A tiny Python loop that keeps allocating memory until it hits the 256 MB limit.*

```plaintext
137 true
```

Exit code **137** means the process was killed by signal 9 (128 plus 9). `OOMKilled true` confirms the kernel did it because of the memory limit. You can also watch for it live with `docker events --filter event=oom`. If a container keeps restarting with 137, raising the limit only buys time when the real cause is a leak.

> **Note**
> 
> Runtimes like the JVM and Node.js size their heap from the memory they think they have. Modern JVMs read the cgroup limit by default, so -XX:MaxRAMPercentage works well. For Node.js, set --max-old-space-size comfortably below the container limit so the app hits its own limit before the kernel steps in.

---

## 4. CPU Limits: Throttling, Not Killing

CPU behaves very differently. A container that wants more CPU than allowed is never killed for it. It is **throttled**: it uses up its quota for the current period, then waits until the next one. The app keeps running, only slower.

![What happens when a container wants more than its limit. On the left path, CPU goes over cpu.max because the quota for this period is used up, so the container is throttled and waits for the next 100 ms period, which ends in slower responses while the process keeps running. On the right path, memory goes over memory.max and the kernel cannot reclaim enough, so the OOM killer kills a process in the cgroup, which ends in exit code 137 with OOMKilled set to true.](../images/docker-resource-limits/1796028186112-587352923.png)

*Too much CPU makes a container slow. Too much memory makes it dead.*

| Flag | Type | What it means |
|---|---|---|
| --cpus 2 | Hard cap | At most two cores worth of time, spread across any cores |
| --cpu-shares 512 | Relative weight | Default is 1024. Only matters when the host CPU is busy. |
| --cpuset-cpus 0,1 | Pinning | Run only on cores 0 and 1 |

`--cpu-shares` is invisible on an idle host. If nobody else wants the CPU, a container with 512 shares can still use every core. It only decides who wins when containers compete. `--cpus` is a ceiling that applies even when the host is idle.

Throttling shows up in the cgroup statistics. If `nr_throttled` keeps rising and latency is high, your CPU limit is probably too tight.

```bash
docker exec api cat /sys/fs/cgroup/cpu.stat
```

```plaintext
usage_usec 48211934
user_usec 39102231
system_usec 9109703
nr_periods 18420
nr_throttled 2675
throttled_usec 311845120
nr_bursts 0
burst_usec 0
```

Here the container was throttled in 2675 of 18420 periods, about 14% of the time, and lost about 312 seconds waiting. That is the signal to raise `--cpus` or make the code cheaper.

---

## 5. PIDs, Open Files and Other Limits

Two more limits are worth setting on almost every production container.

- **--pids-limit:** caps the number of processes and threads in the container. A fork bomb or a thread leak hits this wall instead of exhausting the host's process table. Values like 200 to 500 suit most web services.
- **--ulimit nofile=65535:65535:** sets the soft and hard limit on open files. Busy proxies and databases need more than the usual default, and "too many open files" errors come from this.

```bash
docker run -d --name proxy --pids-limit 300 --ulimit nofile=65535:65535 --memory 256m --cpus 0.5 nginx:1.27
docker exec proxy sh -c 'ulimit -n'
```

```plaintext
65535
```

---

## 6. Right Sizing With Real Numbers

A limit picked without measuring is a guess. Too loose and it protects nothing. Too tight and you cause the outage yourself. Measure under realistic load, not at idle.

```bash
docker stats --no-stream
```

*One snapshot of live usage for every running container. Drop --no-stream to keep watching.*

```plaintext
CONTAINER ID   NAME            CPU %     MEM USAGE / LIMIT     MEM %     NET I/O           BLOCK I/O         PIDS
3f9c2a1b7d44   exam-api        92.41%    611.2MiB / 1GiB       59.69%    1.92GB / 2.41GB   12.3MB / 0B       41
8a71e0c5d2f9   report-worker   148.07%   1.402GiB / 2GiB       70.10%    88.1MB / 4.2MB    210MB / 1.3GB     23
c02b6d9e8f13   redis           6.18%     402.7MiB / 768MiB     52.43%    3.11GB / 2.87GB   0B / 41.2MB       6
d5e4f3a2b1c0   nginx           3.42%     38.5MiB / 256MiB      15.04%    4.56GB / 4.61GB   0B / 0B           5
```

CPU % above 100 means more than one core is in use, so 148% is about one and a half cores. A good rule of thumb: set the memory limit about 25% to 50% above the peak you measured under load, and the CPU limit at or a little above the peak cores. Then watch OOM kills and throttling for a week and adjust.

#### Limits in Docker Compose

Most teams do not type `docker run` flags by hand. In Compose, limits live under `deploy.resources`, which Docker Compose v2 applies on a single host too.

```yaml
services:
  exam-api:
    image: registry.example.com/exam-api:2.4.1
    deploy:
      resources:
        limits:
          cpus: "2.0"
          memory: 1G
          pids: 300
        reservations:
          memory: 512M
  report-worker:
    image: registry.example.com/report-worker:1.9.0
    memswap_limit: 2G
    deploy:
      resources:
        limits:
          cpus: "1.5"
          memory: 2G
          pids: 200
  redis:
    image: redis:7.4
    command: ["redis-server", "--maxmemory", "600mb", "--maxmemory-policy", "allkeys-lru"]
    deploy:
      resources:
        limits:
          cpus: "0.5"
          memory: 768M
```

*compose.yaml with limits on every service. memswap_limit equal to the memory limit means no swap for the worker.*

Notice Redis gets both a container limit and its own `--maxmemory` below it. The app evicts old keys at 600 MB, long before the kernel would kill it at 768 MB. For a running container you can also change limits live with `docker update --memory 2g --memory-swap 2g --cpus 1.5 report-worker`, which is handy during an incident.

---

## 7. Aarav's Result Day, Replayed Properly

Before the next result day, Aarav went through the host container by container. The whole change took one afternoon.

1. **Measure:** ran a load test of 40,000 simulated students and recorded peaks with `docker stats`.
2. **Cap the risky worker:** `report-worker` got `cpus: "1.5"`, `memory: 2G` and no swap, so a leak can only hurt itself.
3. **Protect the API:** `exam-api` got 2 CPUs and 1 GB, plus a reservation of 512 MB, sized from the measured peak of 610 MB.
4. **Fix the app side:** the worker now processes reports in batches of 200 and restarts cleanly through `restart: unless-stopped` if it is ever OOM killed.
5. **Add alerts:** a small script watches `docker events --filter event=oom` and the `nr_throttled` counter, and posts to Slack.
6. **Verify:** a second load test with the leak still present showed the worker killed twice with exit 137, while the API stayed under 250 ms.

> 💡 **What changed**
> 
> The leak was still there on the next result day. What changed was its blast radius. The worker restarted twice with exit code 137 and finished its PDFs a few minutes late, while 40,000 students saw their results in under a second. A limit turns a host wide outage into one slow background job.

---

## 8. Common Myths

**✅ Pros**

- Reality: with no flags, a container can use all host CPU and memory.
- Reality: hitting a CPU limit only throttles; hitting a memory limit kills.
- Reality: --cpu-shares only matters when containers compete for CPU.
- Reality: a higher limit hides a leak for a while but never fixes it.

**❌ Cons**

- Myth: Docker gives every container a sensible default limit.
- Myth: a container over its CPU limit gets killed like one over memory.
- Myth: --cpu-shares 512 means the container can never use more than half a core.
- Myth: raising the memory limit is the fix for repeated exit code 137.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No limits on a shared host | One leak or loop takes down every service | Set memory, CPU and pids limits on every container |
| Sizing limits from idle usage | Containers get OOM killed at the first traffic peak | Measure with docker stats under a realistic load test |
| Setting --memory but forgetting swap | A leaking container swaps and slows the host | Set --memory-swap equal to --memory |
| JVM or Node heap larger than the limit | The kernel kills the app before its own GC reacts | Size the heap below the container limit |
| Reading 137 as a crash in the code | Hours spent on stack traces that do not exist | Check State.OOMKilled with docker inspect first |

---

## 10. Interview Questions on This Topic

Resource limits come up in Docker rounds and again in Kubernetes rounds, where the same ideas appear as requests and limits.

| Question | What a strong answer includes |
|---|---|
| What happens if a container has no limits? | It can use all host CPU and memory, the noisy neighbour problem |
| Container exits with code 137. What do you check? | 128 plus signal 9, docker inspect State.OOMKilled, docker stats, then leak or limit |
| Difference between --cpus and --cpu-shares? | Hard cap always applies; shares are a relative weight used only under contention |
| How does Docker enforce limits? | Writes cgroup v2 files like memory.max and cpu.max; the kernel enforces them |
| How do you choose the numbers? | Measure peaks under load, add headroom, watch OOM kills and throttling |

#### A weak answer and a strong one

> You can use --memory and --cpus to limit containers so they do not use too much.

> Without flags a container can use the whole host, so I set --memory, --cpus and --pids-limit on every service. Docker writes them into cgroup v2 files and the kernel enforces them. CPU over the limit is throttled, memory over the limit is OOM killed with exit code 137. I size them from docker stats under a load test, and last term that kept a leaking PDF worker from taking down our exam API.

The strong answer covers the mechanism, both failure modes and how the numbers were chosen, then ends with a real result.

---

## 11. Try This Today

You need any Linux machine or a Mac or Windows laptop with Docker Desktop. Everything here is free and takes about 20 minutes.

- **See the default:** run `docker run -d --name free nginx:1.27` and then `docker stats --no-stream free`. The LIMIT column shows the whole machine's memory.
- **Trigger an OOM kill:** run the `leaky` Python example from section 3, then check `docker inspect --format '{{.State.ExitCode}} {{.State.OOMKilled}}' leaky`.
- **Watch throttling:** run `docker run -d --name busy --cpus 0.5 alpine sh -c 'while true; do :; done'`, check that `docker stats` shows about 50%, then read `nr_throttled` in `cpu.stat`.
- **Change it live:** run `docker update --cpus 1 busy` and watch CPU % double.
- **Clean up:** run `docker rm -f free leaky busy`.

---

## 12. Key Takeaways

- By default a container has no CPU or memory ceiling, so set limits on every container on a shared host.
- Docker writes limits into cgroup v2 files like memory.max and cpu.max, and the kernel enforces them.
- Over the CPU limit means throttling and slower responses; over the memory limit means an OOM kill and exit code 137.
- --cpus is a hard cap, while --cpu-shares is a weight that matters only under contention.
- Size limits from docker stats under real load, add headroom, and keep app heaps below the container limit.
- Next up is **Build Optimization**, which shows how to make Docker builds fast with BuildKit, smart layer order, cache mounts and shared CI caches.
