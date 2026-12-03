# Monitoring Containers

*Monitoring & Logging › Monitoring in Kubernetes & Docker*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-monitoring-containers

Riya was the only platform engineer at an edtech company in Pune. On board exam results day, about 2.4 lakh students and parents were expected on the results page between 10 AM and 1 PM. Everything ran as 12 Docker Compose containers on one EC2 instance with 16 GB of RAM. Riya had a Grafana dashboard for the host, fed by node_exporter, and it looked perfect: CPU at 38%, memory at 41%.

At 10:09 AM the support line lit up. Every few minutes the results page returned 502 errors for about 40 seconds, then worked again. The host graphs stayed calm the whole time. It took Riya almost two hours to find the truth: the `results-api` container had a 512 MB memory limit, an in memory cache was growing with every request, and the kernel was killing the container each time it crossed the limit. It restarted 23 times. Around 18,000 page loads failed, and screenshots of the error were all over social media.

The host had 9 GB of free memory, but that did not matter. The container could only ever use 512 MB. Riya had been watching the building while one room was on fire. This lesson is about watching the rooms.

![Map of this topic. A black header node reads Monitoring Containers and points to six parts in a dashed box, in two rows. The first row: What to watch, limits, throttling and OOM. Docker's own tools, stats, inspect and events. cAdvisor setup, metrics per container. The second row: Queries and alerts, PromQL that catches it. Health and logs, checks and rotation. Interview questions, exit 137 and working set.](../images/monitoring-logging-monitoring-containers/1796024022178-755666673.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Container Monitoring Means

> 💡 **In one line**
> 
> Container monitoring is measuring CPU, memory, restarts, health and logs for each container against its own limits, because a container can be starving or dying while the host it runs on looks perfectly healthy.

A container is a normal Linux process that the kernel isolates with namespaces and limits with **cgroups** (control groups). When you start a container with `--memory 512m` or `mem_limit: 512m`, the kernel enforces that ceiling for that process group. If the container needs more, the kernel's OOM killer ends it, Docker records exit code 137, and the restart policy brings it back.

Containers also come and go. A container that crashed and restarted may have a fresh process and fresh counters a few seconds later. So container monitoring needs two things host monitoring does not: per container numbers measured against per container limits, and a record of restarts and kills over time.

---

## 2. What to Watch on Every Container

| Signal | Metric from cAdvisor | Why it matters |
|---|---|---|
| Memory vs limit | container_memory_working_set_bytes and container_spec_memory_limit_bytes | Near 100% means an OOM kill is coming |
| CPU usage | container_cpu_usage_seconds_total | Cores used, compare with the --cpus limit |
| CPU throttling | container_cpu_cfs_throttled_periods_total | Slow responses even when CPU looks moderate |
| Restarts | container_start_time_seconds (changes) | Crash loops hide between scrapes |
| Network | container_network_receive_bytes_total and transmit | Traffic spikes, a container that went silent |
| Disk and logs | container_fs_usage_bytes, log file size | Runaway logs can fill the host disk |

Use **working set**, not plain usage, for memory. Working set is roughly memory in use minus cache the kernel can easily reclaim, and it is the number the kernel compares against the limit when deciding to kill. Plain usage includes page cache and can look alarming when nothing is wrong.

---

## 3. Docker's Own Tools

Before any dashboard, Docker itself answers a lot. The outputs below are from Riya's Ubuntu 24.04 host running Docker Engine 27; your numbers will differ.

#### Live usage against limits

```bash
docker stats --no-stream results-api results-web
```

*`--no-stream` prints one snapshot instead of a live screen, which is handy in scripts.*

```plaintext
CONTAINER ID   NAME          CPU %     MEM USAGE / LIMIT   MEM %     NET I/O           BLOCK I/O     PIDS
a41c9e2f7b10   results-api   164.37%   497.2MiB / 512MiB   97.11%    1.84GB / 2.37GB   11.9MB / 0B   41
7d03b5c81e42   results-web   12.08%    88.4MiB / 256MiB    34.53%    2.61GB / 2.92GB   2.1MB / 0B    9
```

CPU above 100% is normal: it means more than one core. The line that matters is `497.2MiB / 512MiB`. That container is seconds away from being killed.

#### How many times has it restarted, and why?

```bash
docker inspect --format 'restarts={{.RestartCount}} started={{.State.StartedAt}}' results-api
docker events --since 2h --until "$(date +%s)" --filter container=results-api \
  --filter event=oom --filter event=die --format '{{.Time}} {{.Action}} {{.Actor.Attributes.name}}'
```

*RestartCount counts restarts done by the restart policy. docker events replays the kernel OOM events and container deaths from the last two hours, then exits.*

```plaintext
restarts=23 started=2026-05-14T05:19:56.031842179Z
1778735531 oom results-api
1778735531 die results-api
1778735992 oom results-api
1778735992 die results-api
```

*Trimmed to the last two kills. Timestamps are Unix seconds. An oom right before a die is the fingerprint of a memory limit kill.*

![Decision flow for a restarting container. A black node reads Container keeps restarting and points to a yellow decision, exit code. If 137 with an OOM event, the memory limit was hit, so fix the leak or raise the limit. If 137 with no OOM event, it was killed by SIGKILL, for example a stop timeout or a manual kill. If exit code 1 or another code, the app crashed, so read docker logs. All three lead to a black node: confirm on graphs, working set against limit.](../images/monitoring-logging-monitoring-containers/1796024023861-952573432.png)

*Exit code 137 alone does not prove an OOM kill. Look for the oom event too.*

#### Straight from the kernel

```bash
CID=$(docker inspect --format '{{.Id}}' results-api)
cat /sys/fs/cgroup/system.slice/docker-"$CID".scope/memory.max
cat /sys/fs/cgroup/system.slice/docker-"$CID".scope/memory.current
grep -E 'nr_periods|nr_throttled|throttled_usec' /sys/fs/cgroup/system.slice/docker-"$CID".scope/cpu.stat
```

*On cgroup v2 hosts with the systemd cgroup driver, the default on Ubuntu 24.04, each container gets a docker-ID.scope folder.*

```plaintext
536870912
519962624
nr_periods 48211
nr_throttled 9874
throttled_usec 612448310
```

The limit is exactly 512 MiB, current use is about 496 MiB, and the container was throttled in about 20% of CPU periods. Every tool you will meet, including cAdvisor, reads these same files.

---

## 4. Where the Numbers Come From

![Data flow in two rows. First row from left to right: the container process, results-api with a 512 MB limit. The cgroup files, memory.current and cpu.stat, highlighted yellow. cAdvisor, which reads every cgroup, highlighted yellow. cAdvisor leads down to the second row: Prometheus, which scrapes every 15 seconds. Then Grafana and alerts, graphs and pages to on call, shown in black.](../images/monitoring-logging-monitoring-containers/1796024023096-174878304.png)

*The kernel keeps the counters. cAdvisor turns them into Prometheus metrics.*

- **cgroups:** the kernel tracks CPU time, memory, I/O and throttling for every container in files under `/sys/fs/cgroup`.
- **cAdvisor:** Container Advisor, an open source agent from Google, reads those files for every container on the host and exposes them on `/metrics`, port 8080 by default.
- **Prometheus:** scrapes cAdvisor, stores the time series and evaluates alert rules.
- **Grafana and Alertmanager:** draw the graphs and route alerts to on call.

In Kubernetes you rarely run cAdvisor yourself, because the kubelet on each node already includes it. On plain Docker hosts like Riya's, you run it as one more container.

---

## 5. Running cAdvisor and Prometheus With Compose

Riya added two services to the existing Compose file. cAdvisor needs read only access to the host's root, `/sys` and Docker's data folder to see every container.

```yaml
services:
  results-api:
    image: registry.example.in/results-api:3.4.2
    mem_limit: 1g
    cpus: 2
    restart: unless-stopped

  cadvisor:
    image: gcr.io/cadvisor/cadvisor:v0.49.1
    privileged: true
    devices:
      - /dev/kmsg
    volumes:
      - /:/rootfs:ro
      - /var/run:/var/run:ro
      - /sys:/sys:ro
      - /var/lib/docker/:/var/lib/docker:ro
      - /dev/disk/:/dev/disk:ro
    restart: unless-stopped

  prometheus:
    image: prom/prometheus:v3.5.0
    ports:
      - "127.0.0.1:9090:9090"
    volumes:
      - ./prometheus.yml:/etc/prometheus/prometheus.yml:ro
      - ./container-alerts.yml:/etc/prometheus/container-alerts.yml:ro
    restart: unless-stopped
```

*compose.yaml. cAdvisor publishes no port at all: Prometheus reaches it as cadvisor:8080 on the Compose network, so its metrics are not exposed to the internet.*

```yaml
global:
  scrape_interval: 15s

rule_files:
  - /etc/prometheus/container-alerts.yml

scrape_configs:
  - job_name: cadvisor
    static_configs:
      - targets: ["cadvisor:8080"]
    metric_relabel_configs:
      - source_labels: [name]
        regex: ""
        action: drop
```

*prometheus.yml. The relabel rule drops series with an empty name label, which are system cgroups rather than containers, and saves a lot of storage.*

```bash
docker compose up -d cadvisor prometheus
docker compose ps cadvisor prometheus
```

```plaintext
NAME                   IMAGE                              COMMAND                  SERVICE      CREATED          STATUS                             PORTS
results-cadvisor-1     gcr.io/cadvisor/cadvisor:v0.49.1   "/usr/bin/cadvisor -…"   cadvisor     12 seconds ago   Up 11 seconds (health: starting)   8080/tcp
results-prometheus-1   prom/prometheus:v3.5.0             "/bin/prometheus --c…"   prometheus   12 seconds ago   Up 11 seconds                      127.0.0.1:9090->9090/tcp
```

> **Note**
> 
> Pin image versions like v0.49.1 and v3.5.0 instead of latest, so a monitoring upgrade never surprises you on a busy day. Check the project release pages for newer versions when you set this up.

---

## 6. Queries and Alerts That Catch It

With metrics flowing, three alerts would have caught Riya's problem before any student noticed.

```yaml
groups:
  - name: containers
    rules:
      - alert: ContainerMemoryNearLimit
        expr: |
          container_memory_working_set_bytes{name!=""}
            / (container_spec_memory_limit_bytes{name!=""} > 0) > 0.9
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: "{{ $labels.name }} is above 90% of its memory limit"
      - alert: ContainerRestarting
        expr: changes(container_start_time_seconds{name!=""}[15m]) > 2
        labels:
          severity: page
        annotations:
          summary: "{{ $labels.name }} restarted more than twice in 15 minutes"
      - alert: ContainerCpuThrottled
        expr: |
          rate(container_cpu_cfs_throttled_periods_total{name!=""}[5m])
            / rate(container_cpu_cfs_periods_total{name!=""}[5m]) > 0.25
        for: 10m
        labels:
          severity: warning
        annotations:
          summary: "{{ $labels.name }} is throttled in over 25% of CPU periods"
```

*container-alerts.yml. The > 0 filter skips containers with no memory limit, where the limit metric is 0 and the ratio would be meaningless.*

You can try any of these expressions directly against the Prometheus HTTP API.

```bash
curl -s -G 'http://127.0.0.1:9090/api/v1/query' \
  --data-urlencode 'query=container_memory_working_set_bytes{name="results-api"} / container_spec_memory_limit_bytes{name="results-api"}' \
  | jq -r '.data.result[] | "\(.metric.name) \(.value[1])"'
```

```plaintext
results-api 0.4217
```

*After the fix: the container uses about 42% of its new 1 GiB limit.*

> 💡 **Why host graphs lied**
> 
> node_exporter measures the whole machine: 16 GB of RAM, 41% used. The kernel enforces limits per cgroup: 512 MB for results-api. Both numbers were true at the same time. Alerts must compare each container with its own limit, or a single room can burn while the building looks fine.

---

## 7. Health Checks and Container Logs

Metrics show resources. A **health check** shows whether the app inside actually answers. Docker runs the check inside the container and marks it healthy or unhealthy.

```dockerfile
FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
USER nobody
EXPOSE 8000
HEALTHCHECK --interval=30s --timeout=3s --start-period=20s --retries=3 \
  CMD ["python", "-c", "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/healthz', timeout=2)"]
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
```

*The slim Python image has no curl, so the check uses Python itself. A failed request raises an error, the check exits non zero, and after 3 failures the container is unhealthy.*

```bash
docker ps --filter name=results --format 'table {{.Names}}\t{{.Status}}'
```

```plaintext
NAMES                  STATUS
results-api            Up 3 hours (healthy)
results-web            Up 3 hours (healthy)
```

One detail surprises many people: plain Docker only *marks* a container unhealthy. It does not restart it. Swarm, Kubernetes probes or your own automation must act on that status.

#### Logs without filling the disk

By default Docker uses the `json-file` log driver with no size limit, so a chatty container can fill the host disk. Set rotation for the whole daemon in `/etc/docker/daemon.json`:

```json
{
  "log-driver": "json-file",
  "log-opts": {
    "max-size": "50m",
    "max-file": "5"
  }
}
```

*Each container keeps at most five 50 MB log files. The setting applies to containers created after the Docker daemon restarts.*

```bash
docker logs --since 15m --tail 3 results-api
```

```plaintext
INFO:     172.18.0.5:51522 - "GET /results/2026/MH1234567 HTTP/1.1" 200 OK
INFO:     172.18.0.5:51530 - "GET /healthz HTTP/1.1" 200 OK
INFO:     172.18.0.5:51536 - "GET /results/2026/MH7654321 HTTP/1.1" 200 OK
```

*uvicorn access log lines; the client address is results-web on the Compose network.*

---

## 8. Riya's Fix, Step by Step

1. **Confirm the kill:** `docker events` showed oom followed by die, 23 times since 10:09.
2. **Stop the bleeding:** raise `mem_limit` to 1g with `docker compose up -d results-api`, which recreates only that container. Restarts stopped within minutes.
3. **Fix the cause:** the results cache had no size cap. Release 3.4.2 capped it at 150 MB with least recently used eviction.
4. **Add visibility:** cAdvisor and Prometheus in Compose, plus a Grafana panel of working set against limit for every container.
5. **Add alerts:** the three rules above, with the restart alert paging on call.
6. **Prove it:** a load test at three times results day traffic held working set at about 430 MiB with zero restarts.

On the next results day, two months later, the memory alert fired once at 10:31 AM for a different container, `pdf-renderer`. Riya raised its limit before a single student saw an error. The host graphs, once again, looked perfectly calm.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: each container is limited by its own cgroup, so it can die with the host half empty.
- Reality: plain Docker marks a container unhealthy but does not restart it.
- Reality: working set is what the kernel compares with the limit; usage includes cache.
- Reality: exit 137 means SIGKILL; only an oom event proves the memory limit did it.

**❌ Cons**

- Myth: if host memory looks fine, every container is fine.
- Myth: a HEALTHCHECK makes Docker restart broken containers automatically.
- Myth: container_memory_usage_bytes is the best number for OOM alerts.
- Myth: exit code 137 always means out of memory.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Only node_exporter on Docker hosts | Container OOM kills stay invisible | Run cAdvisor and alert on working set vs limit |
| No memory limit at all | One leaking container can starve the whole host | Set mem_limit on every service |
| Publishing cAdvisor on 0.0.0.0:8080 | Anyone can read your container inventory | Keep it on the internal network only |
| No log rotation | json-file logs fill the disk over weeks | Set max-size and max-file in daemon.json |
| Alerting on CPU percent only | Throttled containers are slow but look fine | Alert on the throttled periods ratio |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| A container keeps restarting. How do you debug it? | docker ps, inspect RestartCount, docker events for oom and die, exit code meaning, logs |
| What does exit code 137 mean? | 128 plus 9, killed by SIGKILL; often OOM, confirm with the oom event |
| How does cAdvisor get its data? | Reads cgroup files per container, exposes /metrics, built into the kubelet |
| Usage vs working set memory? | Working set excludes easily reclaimed cache and is what the OOM decision uses |
| What is CPU throttling? | The CFS quota is used up within a period, so the container waits, raising latency |

#### A weak answer and a strong one

> I would check the server memory with free and top, and if memory is fine I would look at the application code.

> Host memory can be fine while one container hits its own cgroup limit. I check docker inspect for the restart count, then docker events for an oom right before each die, because exit 137 alone only means SIGKILL. Then I graph container working set against container_spec_memory_limit_bytes from cAdvisor. On a results day outage that showed a 512 MB container with an unbounded cache, and an alert at 90% of the limit now catches it early.

The strong answer separates host and container views, knows what 137 really means and names the exact metrics.

---

## 11. Try This Today

Watch the kernel kill a container on purpose. Docker Desktop or a free tier Linux VM is enough, and it takes ten minutes.

- **Start a listener:** in one terminal run `docker events --filter event=oom --filter event=die`.
- **Break the limit:** in another run `docker run --name hog --memory 64m --memory-swap 64m python:3.12-slim python -c "x = bytearray(200 * 1024 * 1024)"`.
- **Read the evidence:** run `docker inspect --format '{{.State.OOMKilled}} {{.State.ExitCode}}' hog`. You should see `true 137`, and the oom and die events in the first terminal.
- **Go further:** start cAdvisor with the Compose snippet above and graph `container_memory_working_set_bytes` for your containers. Clean up with `docker rm hog`.

---

## 12. Key Takeaways

- Containers are limited by their own cgroups, so judge each one against its own limit, not the host.
- docker stats, docker inspect and docker events answer most questions before any dashboard exists.
- cAdvisor reads cgroup files and exposes per container metrics for Prometheus.
- Alert on working set near the limit, restarts in a window and CPU throttling.
- Plain Docker marks unhealthy containers but does not restart them, and json-file logs need rotation.
- Next up is **Monitoring Kubernetes**, which adds nodes, pods, deployments and the control plane on top of everything in this lesson.
