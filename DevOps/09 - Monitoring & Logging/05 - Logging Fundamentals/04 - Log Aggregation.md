# Log Aggregation

*Monitoring & Logging › Logging Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-log-aggregation

Charvi was a platform engineer at an online test series company in Bengaluru. On the Sunday of a big JEE mock test, about 1.8 lakh students logged in. By 11 AM support had 2,400 tickets with the same complaint: payment went through, but the test stayed locked. The flow touched three services, web, payments and entitlement, spread across 14 servers behind a load balancer.

Charvi opened 14 terminal tabs and started running `grep` on each server, one request ID at a time. Half the servers had already rotated the morning's logs into `.gz` files, and the timestamps were in two different formats. It took 3 hours and 10 minutes to find the pattern: entitlement calls timing out on two servers with a stale config. Charvi's lead summed it up in the review: the logs were all there, just in 14 different places.

![Map of this topic. A black header node labelled Log Aggregation points to a dashed box with six parts. Yellow: what aggregation is, many sources into one stream. Yellow: structured logs, JSON fields and request IDs. White: pipeline parts, agent, filters and buffer. White: Kubernetes nodes, a DaemonSet agent. White: a Fluent Bit config, tail, filter and ship. Grey: interview questions, what they really ask.](../images/monitoring-logging-log-aggregation/1796024047360-709208801.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Log Aggregation Actually Is

> 💡 **In one line**
> 
> Log aggregation is collecting the logs from every server, container and service into a single stream, with a small agent on each machine that reads new lines, adds context and ships them to one destination.

In the last topic you kept logs from eating a single server's disk. Aggregation is the next step: getting logs *off* each machine and into one place. The work happens in three moves: **collect** new lines as they are written, **process** them (parse, filter, enrich) and **forward** them reliably to a backend.

Aggregation is about the pipe, the agents and the data flowing through it. Storing, searching and dashboards on the receiving end is centralized logging, the next topic. The two always go together, but they fail in different ways, so it helps to learn them separately.

> If you need SSH to read a log, you have a log file. If you can query every server at once, you have log aggregation.

---

## 2. Why SSH and grep Stop Working

| Problem | With SSH and grep | With aggregation |
|---|---|---|
| Servers to check | Every one, one by one | One query covers all |
| Autoscaled or replaced servers | Logs are gone when the VM or pod dies | Already shipped before it died |
| Rotated files | zgrep through .gz archives | Agent shipped each line as it was written |
| Access | Everyone needs SSH to production | Read access to the log tool only |
| Following one request | Match timestamps by hand across tabs | Filter on one request_id field |

Containers make this worse. A Kubernetes pod that crashes and gets rescheduled takes its local logs with it. On a cluster with 300 pods, the only logs you can trust are the ones already shipped.

---

## 3. The Parts of an Aggregation Pipeline

Every setup, from a three server startup to a bank, has the same building blocks.

![Log aggregation pipeline in two rows. Top row: the app on a server writes JSON lines to a file. The agent tails it and keeps its read offset in a small database. Filters, highlighted in yellow, drop noise and add the host. Bottom row: a disk buffer, highlighted in yellow, survives backend outages. The output sends to Loki or Elasticsearch. The result, in black, is one stream with all servers together.](../images/monitoring-logging-log-aggregation/1796024048241-325367981.png)

*Collect, process, buffer, forward. The buffer is what saves you when the backend has a bad day.*

- **Sources:** log files, the systemd journal, container stdout, syslog over the network.
- **Agent:** a small process on every machine. It tails files and remembers its position, so a restart does not resend or skip lines.
- **Processing:** parse text into fields, drop noise like health checks, add host, environment and service names, and mask secrets.
- **Buffer:** memory or disk space that holds logs while the backend is slow or down. Without it, an outage on the log server becomes lost logs.
- **Output:** the destination: Grafana Loki, Elasticsearch or OpenSearch, a cloud service like CloudWatch Logs, or Kafka in front of any of these.

#### Common agents

| Agent | Known for | Typical place |
|---|---|---|
| Fluent Bit | Written in C, very light, part of the CNCF Fluentd project | Kubernetes DaemonSets, VMs, edge devices |
| Fluentd | Ruby based, huge plugin library | Central aggregation tier |
| Vector | Written in Rust, VRL transform language | Agents and aggregators with heavy parsing |
| OpenTelemetry Collector | filelog receiver, also handles metrics and traces | Teams standardising on OpenTelemetry |
| Grafana Alloy | Grafana's collector, replaces the deprecated Promtail | Loki and Grafana stacks |
| Filebeat or Elastic Agent | Tight Elastic integration | Elasticsearch stacks |
| CloudWatch agent, Azure Monitor Agent, Google Cloud Ops Agent | Native cloud shipping | Single cloud setups |

---

## 4. A Real Fluent Bit Config

Charvi picked Fluent Bit because it uses a few MB of memory and runs the same on VMs and Kubernetes. This is the config for each app server, saved as `/etc/fluent-bit/fluent-bit.yaml`, in Fluent Bit's YAML format.

```yaml
service:
  flush: 1
  log_level: info
  storage.path: /var/lib/fluent-bit/buffer

pipeline:
  inputs:
    - name: tail
      path: /var/log/testseries/*.log
      tag: app.testseries
      parser: json
      db: /var/lib/fluent-bit/tail.db
      storage.type: filesystem

  filters:
    - name: grep
      match: app.*
      exclude: path ^/healthz$

    - name: record_modifier
      match: app.*
      record:
        - hostname ${HOSTNAME}
        - env prod

  outputs:
    - name: loki
      match: app.*
      host: loki.internal
      port: 3100
      labels: job=testseries, env=prod
      line_format: json
      storage.total_limit_size: 5G
```

*Tail JSON logs, drop health checks, add the host and environment, buffer to disk and ship to Loki.*

- **tail with db:** reads new lines and stores the file offset in `tail.db`, so a restart picks up exactly where it stopped. It also follows files across rotation.
- **parser: json:** turns each line into fields instead of one big string.
- **tag and match:** every record gets a tag; filters and outputs pick records by matching it.
- **grep exclude:** drops lines whose `path` field is the health check, which was 30% of Charvi's volume.
- **record_modifier:** adds `hostname` and `env` to every record, so you know where a line came from.
- **storage.type: filesystem:** buffers chunks on disk, and `storage.total_limit_size` caps that buffer at 5 GB per output.

The package's systemd unit points at the classic `fluent-bit.conf`, so Charvi used `sudo systemctl edit fluent-bit` to point it at the YAML file instead.

```plaintext
[Service]
ExecStart=
ExecStart=/opt/fluent-bit/bin/fluent-bit -c /etc/fluent-bit/fluent-bit.yaml
```

```bash
sudo systemctl restart fluent-bit
journalctl -u fluent-bit -n 6 --no-pager
```

```plaintext
[2026/11/30 10:15:02] [ info] [fluent bit] version=4.0.3, commit=a1b2c3d4e5, pid=1844
[2026/11/30 10:15:02] [ info] [storage] ver=1.5.3, type=memory+filesystem, sync=normal, checksum=off, max_chunks_up=128
[2026/11/30 10:15:02] [ info] [input:tail:tail.0] initializing
[2026/11/30 10:15:02] [ info] [input:tail:tail.0] storage_strategy='filesystem' (memory + filesystem)
[2026/11/30 10:15:02] [ info] [sp] stream processor started
[2026/11/30 10:15:02] [ info] [input:tail:tail.0] inotify_fs_add(): inode=262411 watch_fd=1 name=/var/log/testseries/app.log
```

This is the shape of the startup log on an Ubuntu 24.04 server, trimmed; your versions and IDs will differ. The last line confirms the agent found the log file and is watching it.

---

## 5. Structured Logs Make Aggregation Work

An agent can ship plain text, but you get far more out of the pipeline when each line is already JSON. Compare a plain line with a structured one from the same event.

```plaintext
2026-11-30 10:42:17 ERROR unlock failed for user 55821 order 118204

{"ts":"2026-11-30T10:42:17.311Z","level":"error","service":"entitlement","request_id":"req-7f3a91","user_id":"u-55821","order_id":"ord-118204","msg":"test unlock failed","duration_ms":5003}
```

*The same event as plain text and as one JSON line.*

- **One request ID everywhere:** web, payments and entitlement all log the same `request_id`, so one filter follows a request across services. The topic after next, correlation IDs, goes deeper.
- **Fields over regex:** `level`, `service` and `duration_ms` become real fields, so no fragile parsing in the agent.
- **UTC timestamps in ISO 8601:** servers in different time zones still line up.
- **Multiline stack traces:** a Java exception spans many lines. Log it inside one JSON field, or use the agent's multiline parser, or each line arrives as a separate record.

> **Note**
> 
> Mask secrets before they leave the server. Card numbers, OTPs, tokens and passwords should never be in a log line. Once shipped, a secret is copied into every backup of the log store.

---

## 6. Aggregating Logs on Kubernetes

In Kubernetes, apps write to stdout and stderr. The container runtime saves that output under `/var/log/pods`, with links in `/var/log/containers` on each node. So the standard pattern is one agent pod per node, run as a **DaemonSet**.

![Kubernetes log aggregation, top to bottom. Pods write to stdout and stderr. The container runtime writes those streams to files in /var/log/containers on the node. A Fluent Bit DaemonSet pod, one per node and highlighted in yellow, tails those files. The kubernetes filter, also yellow, adds namespace, pod name and labels from the API server. Finally the central backend, in black, receives logs from every node.](../images/monitoring-logging-log-aggregation/1796024048940-654663474.png)

*One agent per node reads every container's output and tags it with Kubernetes metadata.*

```yaml
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: fluent-bit
  namespace: logging
spec:
  selector:
    matchLabels:
      app: fluent-bit
  template:
    metadata:
      labels:
        app: fluent-bit
    spec:
      serviceAccountName: fluent-bit
      containers:
        - name: fluent-bit
          image: cr.fluentbit.io/fluent/fluent-bit:4.0
          args: ["-c", "/fluent-bit/etc/fluent-bit.yaml"]
          resources:
            requests:
              cpu: 50m
              memory: 64Mi
            limits:
              memory: 128Mi
          volumeMounts:
            - name: varlog
              mountPath: /var/log
              readOnly: true
            - name: config
              mountPath: /fluent-bit/etc/
      volumes:
        - name: varlog
          hostPath:
            path: /var/log
        - name: config
          configMap:
            name: fluent-bit-config
```

*A trimmed DaemonSet. The service account needs RBAC to read pods and namespaces for the kubernetes filter.*

```yaml
pipeline:
  inputs:
    - name: tail
      path: /var/log/containers/*.log
      multiline.parser: cri, docker
      tag: kube.*
      db: /var/lib/fluent-bit/kube.db

  filters:
    - name: kubernetes
      match: kube.*
      merge_log: on
      keep_log: off

  outputs:
    - name: loki
      match: kube.*
      host: loki.logging.svc
      port: 3100
      labels: job=k8s, $kubernetes['namespace_name'], $kubernetes['container_name']
```

*The pipeline inside the ConfigMap. merge_log lifts JSON app logs into real fields.*

In practice most teams install this with the official Helm chart, `fluent/fluent-bit`, which ships the RBAC and a working config. Managed clusters also offer built in options, such as CloudWatch Observability on EKS and Cloud Logging on GKE.

---

## 7. Charvi's Results Day, Replayed Properly

Over the next two sprints Charvi rolled out aggregation for all 14 servers. Here is the order that worked.

1. **Agree on a log format:** JSON lines with `ts`, `level`, `service` and `request_id` in all three services.
2. **Install the agent everywhere:** Fluent Bit through the team's Ansible role, with the YAML config from section 4.
3. **Drop the noise at the edge:** health checks and debug lines filtered out, cutting volume from 42 GB to 27 GB a day.
4. **Buffer to disk:** 5 GB per server, so a 30 minute Loki restart loses nothing.
5. **Watch the pipe itself:** alert when an agent stops sending or its retry count climbs.
6. **Test with a fault:** stop Loki for ten minutes in staging and confirm every line arrives after it comes back.

> 💡 **The payoff**
> 
> Three weeks later the same kind of complaint came in during another mock test. Charvi filtered one request_id and saw the web, payments and entitlement lines side by side in under two minutes. The cause, a slow downstream call on one server, was fixed before the ticket count reached 50.

---

## 8. Common Myths

**✅ Pros**

- Reality: aggregation matters as soon as you have two servers or any containers.
- Reality: shipping everything costs money; filter and sample at the edge.
- Reality: a pipeline without a disk buffer loses logs when the backend is down.
- Reality: aggregation moves logs; searching and retention belong to centralized logging.

**❌ Cons**

- Myth: log aggregation is only for big companies with hundreds of servers.
- Myth: ship every line, storage is cheap.
- Myth: agents never lose data because they retry.
- Myth: once logs are aggregated, the logging problem is solved.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No offset database on the tail input | Agent restarts resend or skip lines | Set db so the agent remembers its position |
| Memory only buffering | A backend outage drops logs | Use filesystem storage with a size limit |
| Plain text logs with five formats | Fragile regex parsers break on every release | Log JSON with shared field names |
| Using request_id or user_id as a Loki label | Huge label cardinality slows and breaks Loki | Keep IDs in the log body, labels for service and env |
| Never monitoring the agents | A dead agent means silent gaps | Alert on agent health and retry counts |

---

## 10. Interview Questions on This Topic

Expect these in DevOps and SRE rounds, usually followed by a design question about Kubernetes.

| Question | What a strong answer includes |
|---|---|
| What is log aggregation? | Agents collect, process and forward logs from all sources into one stream |
| How do you collect logs on Kubernetes? | DaemonSet agent tailing /var/log/containers, kubernetes metadata filter |
| What if the log backend goes down? | Disk buffering, retries, size limits, alerting on the agent |
| Why structured logs? | Fields instead of regex, request IDs across services, UTC timestamps |
| How do you control logging cost? | Drop health checks and debug at the edge, sampling, sensible retention |

#### A weak answer and a strong one

> Log aggregation is when we use ELK to put all logs in one place.

> Log aggregation means an agent like Fluent Bit on every node tails logs, parses them as JSON, adds host and service fields and ships them to a backend such as Loki or Elasticsearch. On Kubernetes it runs as a DaemonSet with the kubernetes filter. I buffer to disk so a backend outage loses nothing, and I drop health check lines at the edge, which cut our volume by about a third.

The strong answer names the moving parts, handles failure and shows a real cost decision.

---

## 11. Try This Today

You can see an agent at work in ten minutes with Docker Desktop or any Linux VM, at no cost.

- **Start an agent:** `mkdir -p ~/agg && cd ~/agg && touch app.log`, then `docker run --rm -v "$PWD":/lab fluent/fluent-bit:latest -i tail -p path=/lab/app.log -o stdout`.
- **Write a log line:** in a second terminal run `echo '{"level":"error","request_id":"req-1","msg":"unlock failed"}' >> ~/agg/app.log`.
- **Watch it arrive:** the first terminal prints a record like `[0] tail.0: [[1764497000.123456789, {}], {"log"=>"..."}]`. Only new lines appear, because tail starts at the end of a file by default.
- **Go further:** write a YAML config with a json parser and a record_modifier filter, mount it, and see the fields appear.

---

## 12. Key Takeaways

- Log aggregation collects logs from every machine and container into one stream using an agent on each node.
- A pipeline has sources, an agent, processing, a buffer and an output; the disk buffer is what protects you during outages.
- Structured JSON logs with a shared request_id make aggregated logs easy to filter.
- On Kubernetes, run the agent as a DaemonSet and enrich records with pod and namespace metadata.
- Filter noise at the edge to control cost, and monitor the agents themselves.
- Next up is **Centralized Logging**, which covers where aggregated logs are stored, indexed, searched and kept for the right amount of time.
