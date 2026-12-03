# Beats (Filebeat, Metricbeat)

*Monitoring & Logging › ELK / OpenSearch Stack*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-beats-filebeat-metricbeat

Aarav ran infrastructure for a logistics company in Ahmedabad that tracked about 40,000 parcels a day across 60 virtual machines. Logs reached the central log server through a cron job that ran `rsync` every 15 minutes. It had worked for years, so nobody questioned it.

Then one night the order service crashed at 11:58 PM. At midnight, logrotate compressed and moved the log file, and the next rsync picked up a fresh, almost empty file. The last two minutes before the crash, the only lines that mattered, never reached the central server. Even the logs that did arrive were up to 15 minutes old during the incident. And there was no CPU or memory history at all, so nobody could tell whether the box had run out of RAM. The team spent 3 hours guessing and the root cause stayed a mystery.

Aarav replaced the cron job with two small agents on every machine: one that streams log lines within seconds and remembers exactly where it stopped, and one that records system metrics every 10 seconds. Those agents are Filebeat and Metricbeat.

![Map of this topic. At the top is Beats, Filebeat and Metricbeat. Below it are six parts: what Beats are, small focused agents. How Filebeat ships, harvesters and the registry. Configuring Filebeat, inputs and modules. Metricbeat, for CPU, memory and services. Beats on Kubernetes, one pod per node. And interview questions, what they really ask.](../images/monitoring-logging-beats-filebeat-metricbeat/1796024178928-422045512.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Beats Are

> 💡 **In one line**
> 
> Beats are lightweight, single purpose data shippers from Elastic, written in Go, that run on each server and send data to Elasticsearch or Logstash: Filebeat ships log files and Metricbeat ships system and service metrics.

Logstash, from the previous lessons, is powerful but runs a JVM and is too heavy to put on every machine. Beats are the opposite: a single small binary that usually uses tens of MB of memory and does one job well. The family has several members.

| Beat | What it ships | Typical use |
|---|---|---|
| Filebeat | Lines from log files | App logs, nginx, syslog, container logs |
| Metricbeat | Metrics collected on a schedule | CPU, memory, disk, nginx, MySQL, Redis, Docker |
| Heartbeat | Uptime checks over HTTP, TCP and ICMP | Is the website up, how fast it answers |
| Packetbeat | Network traffic details | HTTP, DNS and MySQL traffic analysis |
| Auditbeat | Audit and file integrity events | Who changed /etc/passwd, which process ran |
| Winlogbeat | Windows event logs | Windows servers and Active Directory |

This lesson focuses on Filebeat and Metricbeat because almost every ELK or OpenSearch setup uses them.

---

## 2. How Filebeat Ships a Log Line

In a typical setup each server runs both agents. Filebeat sends messy logs through Logstash for parsing, while Metricbeat sends already structured metrics straight to Elasticsearch.

![Architecture of one server's agents. At the top, Filebeat, highlighted in yellow, tails app and nginx logs and sends them to Logstash on port 5044. The second row shows Metricbeat, also highlighted, which reads CPU, memory and nginx stats, next to Logstash, which parses messy lines. Both Metricbeat and Logstash send to Elasticsearch, which stores logs and metrics. At the bottom, Kibana gives one place to search and chart.](../images/monitoring-logging-beats-filebeat-metricbeat/1796024180112-135501338.png)

*Logs and metrics travel different paths but end up side by side in Kibana.*

Inside Filebeat, each input finds files that match its paths. For every file it starts a **harvester** that reads new lines as they are written, like `tail -f`. Events go into an internal queue, the output sends them in batches, and once the receiver acknowledges a batch Filebeat writes the file's position to the **registry**.

![Inside Filebeat, in two rows. First row from left to right: a log file, /var/log/orders/app.log. A harvester reads only new lines, highlighted in yellow. An internal queue buffers events in memory. Second row: the output, where Logstash acknowledges the batch. Then the registry saves the file offset, so a restart continues from the same place.](../images/monitoring-logging-beats-filebeat-metricbeat/1796024186415-22388254.png)

*The registry is why Filebeat can restart or lose its network for an hour and still continue from the exact line it stopped at.*

- **Registry:** stored under `/var/lib/filebeat/registry` on package installs. It records which file and which byte offset has been shipped.
- **At least once delivery:** if Filebeat crashes after sending but before saving the offset, a few lines may be sent twice. Lines are not silently lost while the file still exists.
- **Back pressure:** if Logstash or Elasticsearch is slow, Filebeat simply reads more slowly and retries. It does not drop events to keep up.
- **File rotation:** Filebeat tracks files by identity, not just name, so a rotated file is still read to the end. That alone would have saved Aarav's last two minutes.

---

## 3. Configuring Filebeat

Install Filebeat from the Elastic apt or yum repository and edit `/etc/filebeat/filebeat.yml`. This is the config Aarav rolled out to the order service machines.

```yaml
filebeat.inputs:
  - type: filestream
    id: orders-app
    paths:
      - /var/log/orders/*.log
    parsers:
      - multiline:
          type: pattern
          pattern: '^\d{4}-\d{2}-\d{2}'
          negate: true
          match: after
    fields:
      app: orders
      env: prod

processors:
  - add_host_metadata: ~
  - add_cloud_metadata: ~
  - drop_event:
      when:
        contains:
          message: "GET /healthz"

output.logstash:
  hosts: ["logstash.internal:5044"]
  ssl.certificate_authorities: ["/etc/filebeat/certs/ca.crt"]
```

*/etc/filebeat/filebeat.yml: one filestream input with multiline, three processors and a Logstash output over TLS.*

- **type: filestream:** the current input for log files. The older `log` input is deprecated. Every filestream input needs a unique `id`.
- **multiline:** Java stack traces span many lines. Any line that does not start with a date is joined to the line before it, so one exception becomes one event.
- **fields:** custom fields added to every event, here `fields.app` and `fields.env`. Logstash conditionals can branch on them.
- **processors:** light changes inside Filebeat: add host and cloud details, and drop health check noise before it costs network and storage.
- **output.logstash:** sends to Logstash on 5044. Only one output can be enabled at a time, so use `output.elasticsearch` instead if no parsing is needed.

```bash
sudo filebeat test config
sudo filebeat test output
sudo systemctl enable --now filebeat
```

*Check the YAML, check the connection, then start the service.*

On Aarav's Ubuntu 24.04 servers the two tests print this; your addresses will differ.

```plaintext
Config OK
logstash: logstash.internal:5044...
  connection...
    parse host... OK
    dns lookup... OK
    addresses: 10.20.4.15
    dial up... OK
  TLS...
    security: server's certificate chain verification is enabled
    handshake... OK
    TLS version: TLSv1.3
    dial up... OK
  talk to server... OK
```

#### Filebeat modules

For common software you do not write inputs by hand. **Modules** know where nginx, MySQL, system and many other services keep their logs, and ship ready parsing rules and Kibana dashboards.

```bash
sudo filebeat modules enable nginx system
sudo filebeat modules list | head -5
```

```plaintext
Enabled:
nginx
system

Disabled:
```

```yaml
- module: nginx
  access:
    enabled: true
    var.paths: ["/var/log/nginx/access.log*"]
  error:
    enabled: true
    var.paths: ["/var/log/nginx/error.log*"]
```

*/etc/filebeat/modules.d/nginx.yml after enabling the module.*

> **Note**
> 
> Module parsing runs as Elasticsearch ingest pipelines. If Filebeat ships through Logstash, load those pipelines once with `filebeat setup --pipelines --modules nginx,system` while pointed at Elasticsearch, and set `pipeline => "%{[@metadata][pipeline]}"` in the Logstash elasticsearch output.

---

## 4. Metricbeat: Numbers Every 10 Seconds

Metricbeat works the same way but pulls numbers instead of tailing files. Each **module** talks to one system and each **metricset** is one group of numbers it collects.

```yaml
- module: system
  period: 10s
  metricsets:
    - cpu
    - load
    - memory
    - network
    - process
  process.include_top_n:
    by_cpu: 5
    by_memory: 5
- module: system
  period: 1m
  metricsets:
    - filesystem
    - fsstat
```

*/etc/metricbeat/modules.d/system.yml: fast metrics every 10 seconds, disk usage every minute.*

```yaml
- module: nginx
  metricsets: ["stubstatus"]
  period: 10s
  hosts: ["http://127.0.0.1"]
  server_status_path: "nginx_status"
```

*/etc/metricbeat/modules.d/nginx.yml. Nginx must expose stub_status at /nginx_status on localhost.*

```bash
sudo metricbeat modules enable system nginx
sudo metricbeat test modules system memory
sudo systemctl enable --now metricbeat
```

*test modules runs one metricset once and prints the event, a quick way to check permissions and endpoints.*

Metricbeat overlaps with Prometheus exporters from earlier modules. The difference is the model: Metricbeat pushes into Elasticsearch, while Prometheus scrapes exporters. Teams already on ELK often pick Metricbeat so logs and metrics share one Kibana.

---

## 5. Beats on Kubernetes

On Kubernetes, containers write logs to files under `/var/log/containers` on each node. So Filebeat runs as a **DaemonSet**: exactly one Filebeat pod per node, reading that node's files and adding pod, namespace and label details.

```yaml
filebeat.inputs:
  - type: filestream
    id: kubernetes-container-logs
    paths:
      - /var/log/containers/*.log
    prospector.scanner.symlinks: true
    parsers:
      - container: ~
    processors:
      - add_kubernetes_metadata:
          host: ${NODE_NAME}
          matchers:
            - logs_path:
                logs_path: "/var/log/containers/"

output.logstash:
  hosts: ["logstash.logging.svc:5044"]
```

*filebeat.yml stored in the filebeat-config ConfigMap. The container parser understands the container runtime's log format.*

```yaml
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: filebeat
  namespace: logging
spec:
  selector:
    matchLabels:
      app: filebeat
  template:
    metadata:
      labels:
        app: filebeat
    spec:
      serviceAccountName: filebeat
      containers:
        - name: filebeat
          image: docker.elastic.co/beats/filebeat:9.0.0
          args: ["-c", "/etc/filebeat.yml", "-e"]
          env:
            - name: NODE_NAME
              valueFrom:
                fieldRef:
                  fieldPath: spec.nodeName
          securityContext:
            runAsUser: 0
          resources:
            requests:
              cpu: 100m
              memory: 100Mi
            limits:
              memory: 200Mi
          volumeMounts:
            - name: config
              mountPath: /etc/filebeat.yml
              subPath: filebeat.yml
              readOnly: true
            - name: varlog
              mountPath: /var/log
              readOnly: true
            - name: data
              mountPath: /usr/share/filebeat/data
      volumes:
        - name: config
          configMap:
            name: filebeat-config
        - name: varlog
          hostPath:
            path: /var/log
        - name: data
          hostPath:
            path: /var/lib/filebeat-data
            type: DirectoryOrCreate
```

*The DaemonSet. The filebeat service account also needs a ClusterRole that can get, list and watch pods, namespaces and nodes for the metadata processor.*

The data folder is a hostPath so the registry survives pod restarts. Without it, a restarted Filebeat pod would re ship every log file on the node from the start. Metricbeat runs the same way as a DaemonSet for node metrics, usually with one extra Deployment for cluster wide state.

---

## 6. Beats Compared With Other Agents

| Agent | Strength | Watch out for |
|---|---|---|
| Filebeat and Metricbeat | Simple, light, many modules, tight Kibana fit | Built for Elasticsearch; each Beat is a separate process |
| Elastic Agent with Fleet | One agent for logs, metrics and security, managed centrally | Needs Fleet Server and more setup |
| Fluent Bit | Tiny footprint, many outputs, CNCF graduated project | Parsing rules in its own config style |
| OpenTelemetry Collector | Vendor neutral logs, metrics and traces | More moving parts to configure |
| Prometheus node exporter | Standard for Prometheus metrics | Metrics only, scraped not pushed |

For OpenSearch clusters, note that recent Beats versions talk directly only to Elasticsearch. OpenSearch teams usually send Beats to Logstash with the opensearch output plugin, or use Fluent Bit, Data Prepper or the OpenTelemetry Collector instead.

---

## 7. Common Myths

**✅ Pros**

- Reality: Filebeat remembers offsets in its registry and resumes after restarts and outages.
- Reality: Filebeat can send straight to Elasticsearch when logs are already structured.
- Reality: Beats are small Go binaries that usually use tens of MB of memory.
- Reality: when the output is slow, Filebeat slows down and retries instead of dropping lines.

**❌ Cons**

- Myth: if Filebeat restarts, logs written meanwhile are lost.
- Myth: Filebeat always needs Logstash in front of Elasticsearch.
- Myth: running agents on every server eats a big share of its resources.
- Myth: Filebeat drops logs when Elasticsearch is busy.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No multiline config for Java apps | One stack trace becomes 80 separate events | Join lines that do not start with a date |
| Two filestream inputs with the same id | Inputs clash and files are skipped or re read | Give every filestream input a unique id |
| Registry on a temporary path in containers | Every restart re ships all logs | Keep the data folder on a hostPath or volume |
| Shipping health checks and debug lines | Storage bill grows with useless events | Drop them with drop_event processors |
| Never watching the agents | A dead Filebeat silently stops logs from one server | Alert when a host sends no events for 10 minutes |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Filebeat or Logstash on app servers? | Filebeat on servers because it is light; Logstash as a central parsing tier |
| How does Filebeat avoid losing logs? | Registry offsets, at least once delivery, back pressure, rotation handling |
| How do you ship Java stack traces? | multiline parser with pattern, negate and match |
| How do you collect logs on Kubernetes? | DaemonSet, /var/log/containers, container parser, Kubernetes metadata, hostPath registry |
| Metricbeat or Prometheus? | Push into Elasticsearch versus scrape model; pick by the existing stack |

#### A weak answer and a strong one

> Filebeat is used to send logs to Elasticsearch. Metricbeat sends metrics.

> Filebeat is a light Go agent that tails files with harvesters and records offsets in its registry, so restarts and network drops do not lose lines, and it slows down instead of dropping when the output is busy. We ran it on 60 VMs with filestream inputs, multiline for Java traces and a drop processor for health checks, shipping to Logstash on 5044. Metricbeat sent CPU, memory and nginx metrics every 10 seconds straight to Elasticsearch, and we alerted when any host stopped sending.

The strong answer explains the reliability mechanism, shows real config choices and mentions monitoring the agents themselves, which interviewers rarely hear.

---

## 10. Try This Today

Use the Kibana lab from the previous lesson, or Elastic's start-local script, plus any Linux VM or WSL. It takes about 30 minutes.

1. Install Filebeat and Metricbeat from the Elastic apt repository on the VM.
2. Point `output.elasticsearch` at your local cluster and run `filebeat test output` until every line says OK.
3. Add a filestream input for a test file, then run `echo "$(date) hello" >> /tmp/test.log` a few times and find the lines in Discover.
4. Stop Filebeat, append five more lines, start it again and confirm exactly those five arrive, no gaps and no repeats.
5. Enable the Metricbeat system module and watch `system.memory.actual.used.pct` in a Lens chart.

---

## 11. Aarav's Next Incident

Three weeks after the rollout, the order service crashed again, this time at 2:14 PM. Filebeat had shipped every line up to the crash within seconds, including a stack trace that arrived as one clean event thanks to the multiline rule. Metricbeat showed memory on that VM climbing steadily from 61% to 98% over 40 minutes. The cause was a cache that never evicted old parcels. Aarav found it in 6 minutes instead of 3 hours, and an alert on memory above 90% now warns the team before the next crash.

> 💡 **Why it worked**
> 
> The agents did not make the logs smarter. They made them complete and immediate: every line, in order, within seconds, with the system's numbers right beside them.

---

## 12. Key Takeaways

- Beats are light Go agents; Filebeat ships log files and Metricbeat ships metrics.
- Harvesters read new lines and the registry stores offsets, so restarts do not lose data.
- Use filestream inputs with unique ids, multiline for stack traces and processors to drop noise.
- Modules give ready inputs, parsing and dashboards for nginx, MySQL, system and more.
- On Kubernetes, run Filebeat as a DaemonSet with the registry on a hostPath.
- Next up is **Log Indexing**, which covers what happens to these events once they reach Elasticsearch: indices, mappings, shards and how they stay fast to search.
