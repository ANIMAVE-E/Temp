# Logs

*OpenShift › Observability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-logs

Agastya was a backend engineer at a logistics software company in Chennai. The platform tracked parcels for about 200 online brands and ran as 30 microservices on an OpenShift cluster. Logs went into Loki, roughly 40 GB a day, and almost all of it was plain text written by whoever built each service: some lines had timestamps, some had shipment IDs, most had neither.

One Monday a large fashion brand escalated: 1,800 parcels from their Bhiwandi warehouse had been stuck on "label created" since Saturday. The account manager wanted an answer within the hour. Agastya searched for one sample shipment ID, `SHP-559210`, and found it in two services, but the line that explained the failure did not contain the ID at all. It was a 60 line Java stack trace, split into 60 separate log entries, sitting somewhere among 9 pods. Finding it took 25 minutes of guessing time windows.

The cause was simple once seen: the courier partner's API had started returning 401 after a token rotation. The real fix was in how the services wrote logs. This topic covers what Agastya changed.

![Map of this topic. A black header node, Logs, points to a dashed box with six parts. Events with context: what one request did. Structured logs: JSON, levels and IDs. Path from a pod: stdout to node to Loki. LogQL queries: filter, parse and count. oc logs daily: flags that save time. Interview questions: what they really ask.](../images/openshift-logs/1796023502398-258121167.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Logs Are

> 💡 **In one line**
> 
> A log is a timestamped record of one event that happened inside a program, such as a request handled, a retry or an error, carrying enough context like IDs, level and cause that someone can later understand exactly what happened without rerunning the code.

Metrics tell you *how much* and *how often*. Logs tell you *what exactly*. A metric says the error rate of the tracking service rose to 4% at 2:10 AM. A log says shipment SHP-559210 failed because the courier API returned 401 with the message `token expired`.

That detail is also why logs cost more. One busy service can write millions of lines a day, and every line is stored, indexed by its labels and searched. Good logging is about writing fewer, richer lines that answer real questions.

|  | Metrics | Logs |
|---|---|---|
| Answers | How many, how fast, how full | What happened to this one request |
| Size | Small, fixed per time series | Grows with traffic |
| Best for | Alerts and dashboards | Root cause and audit trails |
| Store on OpenShift | Prometheus through Thanos Querier | LokiStack through OpenShift Logging |

---

## 2. How a Log Line Leaves a Pod

In a container, the only place your app should write logs is **stdout** and **stderr**. The container runtime on each node, CRI-O on OpenShift, captures both streams into a file under `/var/log/pods`.

![Flow from top to bottom. The app process writes to stdout and stderr. The node log file, written by CRI-O, highlighted in yellow. From the node file there are two readers: oc logs, which shows recent lines for one pod, and the Vector collector, which adds pod metadata. Vector sends lines to LokiStack, which is searchable and kept for days, highlighted in yellow. LokiStack feeds the console Logs page, which runs LogQL across pods, shown in black.](../images/openshift-logs/1796023503168-119477801.png)

*One file on the node, two ways to read it: oc logs for now, Loki for history and search.*

Each line in that file has a small prefix added by CRI-O. On an OpenShift 4.18 worker it looks like this:

```plaintext
2026-11-24T09:42:10.381274512+00:00 stdout F {"level":"error","msg":"courier label failed","shipmentId":"SHP-559210"}
2026-11-24T09:42:10.381902117+00:00 stderr F java.lang.IllegalStateException: courier returned 401
```

*Timestamp, stream, a tag where F means a full line and P a partial one, then your text.*

Two things follow from this. First, every newline starts a new entry, which is why a stack trace printed over 60 lines becomes 60 separate log records. Second, the kubelet rotates these files, so `oc logs` only reaches back as far as the files still on the node. Once a pod is deleted, its files go too, and only Loki still has the lines.

---

## 3. oc logs for Daily Work

For a quick look at live pods, `oc logs` is still the fastest tool. These flags do most of the work.

| Flag | What it does | When to use it |
|---|---|---|
| `-f` | Follows new lines as they arrive | Watching a deploy or a test request |
| `--since=30m` | Only lines from the last 30 minutes | Avoid scrolling through a day of output |
| `--tail=100` | Only the last 100 lines | A quick look at a busy pod |
| `--previous` | Lines from the last run of a restarted container | CrashLoopBackOff, OOMKilled |
| `-c NAME` or `--all-containers` | Pick a container or read all of them | Pods with sidecars |
| `-l app=NAME --prefix` | Read every pod matching a label, tagged by pod | A service with many replicas |

```bash
oc logs -l app=tracking-api -n shipments --since=2h --prefix --max-log-requests=10 | grep SHP-559210 | head -3
```

*Search every tracking pod at once. `--max-log-requests` raises the default limit of 5 parallel streams.*

```plaintext
[pod/tracking-api-6c8f9d7b5-kq2xd/tracking-api] {"level":"info","msg":"label requested","shipmentId":"SHP-559210","requestId":"7f3a91c2"}
[pod/tracking-api-6c8f9d7b5-kq2xd/tracking-api] {"level":"error","msg":"courier label failed","shipmentId":"SHP-559210","requestId":"7f3a91c2","status":401}
[pod/tracking-api-6c8f9d7b5-x7mzt/tracking-api] {"level":"info","msg":"retry scheduled","shipmentId":"SHP-559210","attempt":3}
```

This works only while the pods and their files exist. For anything older, across restarts or across services, you need the stored copy in Loki.

---

## 4. What a Good Log Line Looks Like

Compare a line Agastya's services used to write with one they write now.

```plaintext
Label failed for shipment

{"@timestamp":"2026-11-24T09:42:10.381Z","log.level":"ERROR","service.name":"tracking-api","message":"courier label failed","shipmentId":"SHP-559210","requestId":"7f3a91c2","courier":"partner-a","httpStatus":401,"error.message":"token expired"}
```

*The first line says almost nothing. The second answers who, what, which shipment, which request and why, in one searchable record.*

- **One event, one line:** the whole event, including a stack trace, goes in a single JSON object, so it stays one record in Loki.
- **Stable IDs:** shipment, order or request IDs in every line of that flow, so one search finds the full story.
- **A real level:** so you can filter errors without reading everything else.
- **The cause:** status codes and error messages, not just "failed".

#### Log levels and how to use them

| Level | Use it for | In production |
|---|---|---|
| ERROR | A request or job failed and someone may need to act | Always on |
| WARN | Something odd that recovered, such as a retry that worked | Always on |
| INFO | Key business events: order placed, label created | On, but not for every loop |
| DEBUG | Detail for developers while building | Off, or on for one service for a short time |

#### What never to log

Passwords, OTPs, tokens, full card numbers, Aadhaar numbers and full addresses or phone numbers should never appear in logs. Logs are copied, forwarded and read by many people, and India's Digital Personal Data Protection Act, 2023 puts real duties on companies holding personal data. Mask the value or log an internal ID instead.

---

## 5. Structured Logging in Practice

Most frameworks can write JSON without a custom formatter. Spring Boot 3.4 and later supports structured console logging with one property.

```yaml
logging:
  structured:
    format:
      console: ecs
  level:
    root: INFO
    com.shiplane.tracking: INFO
```

*application.yml. `ecs` writes Elastic Common Schema JSON; `logstash` and `gelf` are the other built in formats.*

Values put in the logging MDC, such as a request ID set by a servlet filter, are added to every line written during that request. For a Python service, a small formatter does the same job.

```python
import json
import logging
import sys


class JsonFormatter(logging.Formatter):
    def format(self, record):
        entry = {
            "time": self.formatTime(record),
            "level": record.levelname.lower(),
            "msg": record.getMessage(),
            "logger": record.name,
        }
        entry.update(getattr(record, "ctx", {}))
        if record.exc_info:
            entry["stack"] = self.formatException(record.exc_info)
        return json.dumps(entry)


handler = logging.StreamHandler(sys.stdout)
handler.setFormatter(JsonFormatter())
log = logging.getLogger("rates")
log.addHandler(handler)
log.setLevel(logging.INFO)
log.info("rate fetched", extra={"ctx": {"shipmentId": "SHP-559210", "ms": 184}})
```

*Writes one JSON line to stdout and keeps any stack trace inside a single field.*

```plaintext
{"time": "2026-11-24 09:42:11,027", "level": "info", "msg": "rate fetched", "logger": "rates", "shipmentId": "SHP-559210", "ms": 184}
```

---

## 6. Querying Logs with LogQL

On OpenShift the Logs page under the Observe menu queries LokiStack with **LogQL**. OpenShift Logging stores each line as a JSON record that wraps your text in a `message` field and adds Kubernetes metadata and a `level` field it tries to detect from the line.

![LogQL query pipeline in two rows. First row from left to right: the stream selector picks namespace and log_type. The line filter keeps lines that contain an ID. The parser, json, highlighted in yellow. Second row: the label filter keeps lines where level is error. The format step shows only the message. The result, in black, is lines or counts. The parser feeds the label filter.](../images/openshift-logs/1796023503894-922404133.png)

*A LogQL query narrows step by step: cheap selectors and filters first, parsing after.*

```plaintext
{log_type="application", kubernetes_namespace_name="shipments"} |= "SHP-559210"

{log_type="application", kubernetes_namespace_name="shipments"} |= "SHP-559210" | json | level="error" | line_format "{{.message}}"

sum by (kubernetes_pod_name) (count_over_time({log_type="application", kubernetes_namespace_name="shipments"} | json | level="error" [5m]))
```

*Every line for one shipment; only its errors, showing just the original text; and errors per pod in 5 minute windows, which you can graph.*

> **Note**
> 
> Put the cheap parts first. The stream selector and a `|=` line filter cut the data before `| json` parses it, so queries over a day of logs return in seconds instead of timing out.

---

## 7. Agastya's Escalation, Replayed Properly

Three weeks after the change to JSON logs, another brand reported stuck parcels. This time it went like this.

1. **Search the ID:** one LogQL query with `|= "SHP-604117"` across the shipments namespace for the last 24 hours.
2. **Follow the request:** the error line carries `requestId`, and a second query on that ID shows all 7 lines of the flow across 3 services.
3. **Read the cause:** the error record has `httpStatus: 401` and `token expired` in one entry, stack trace included.
4. **Check the spread:** the per pod error count query shows the errors began at 6:02 AM on every tracking pod at once.
5. **Fix:** the courier credentials secret is updated and the pods restarted, and the queued labels go through.
6. **Time taken:** about 40 seconds to find the cause, compared with 25 minutes before. Daily log volume also fell from 40 GB to 22 GB after debug lines were turned off.

> 💡 **What changed**
> 
> Loki and OpenShift were the same. What changed was the shape of each line: one event per record, a stable ID in every line of a flow, a real level and the actual cause. Logs are only as useful as the questions they were written to answer.

---

## 8. Common Myths

**✅ Pros**

- Reality: more lines cost more and bury the useful ones; fewer, richer lines work better.
- Reality: oc logs only reaches what is still on the node; deleted pods need Loki.
- Reality: JSON lines are easy for people to read in the console and easy for machines to filter.
- Reality: logs explain single events; metrics are the right base for alerts.

**❌ Cons**

- Myth: log everything at DEBUG in production, just in case.
- Myth: oc logs is enough, so there is no need for central logging.
- Myth: structured logs are only for machines and are hard for humans to read.
- Myth: you can build all your alerting on log searches.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing logs to a file inside the container | Nothing reaches the node file or Loki | Write to stdout and stderr only |
| Multi line stack traces as plain text | One error becomes dozens of separate records | Put the stack in one JSON field |
| No ID in related lines | You cannot connect lines across services | Carry a request ID and business ID in every line |
| Logging tokens or customer phone numbers | Personal data leaks to everyone with log access | Mask values or log internal IDs |
| Using IDs as Loki stream labels | Millions of streams and a struggling Loki | Search IDs with `\|=` filters inside the line |

---

## 10. Interview Questions on This Topic

Expect at least one logging question in any backend, SRE or platform interview.

| Question | What a strong answer includes |
|---|---|
| Where should a containerised app write logs? | stdout and stderr; CRI-O writes them to node files that collectors read |
| Logs vs metrics? | Metrics for how many and alerts; logs for what happened to one event |
| What makes a good log line? | Structured JSON, one event per line, level, stable IDs, the real cause, no secrets |
| Why are old logs missing from oc logs? | Node files rotate and vanish with the pod; history lives in Loki |
| How do you find one request across services? | Request ID in every line, LogQL line filter, then follow that ID |

#### A weak answer and a strong one

> I add lots of log statements so that when something breaks I have enough information, and then I grep the pod logs.

> The app writes JSON to stdout, one event per line, with a level, a request ID and the business ID, and never secrets. On OpenShift, Vector ships it to LokiStack, so I can search across pods and after restarts with LogQL: a line filter on the ID first, then json parsing and a level filter. For trends I use metrics, and logs for the single request. That change took one of our searches from 25 minutes to under a minute.

The strong answer covers how to write logs, how they travel and how to query them, and ends with a measured result.

---

## 11. Try This Today

You can do this on the free Developer Sandbox for Red Hat OpenShift.

- **Deploy:** a small app, for example the Python formatter above inside a Flask or FastAPI service, that writes JSON lines to stdout.
- **Read live:** use `oc logs -f`, then `-l app=NAME --prefix` after scaling to 3 replicas.
- **Break it:** print a stack trace as plain text and count the lines; then move it into one JSON field and compare.
- **Query:** if your cluster has the Logs page, run the three LogQL queries from this topic against your namespace; if not, run them on OpenShift Local with a small LokiStack.

---

## 12. Key Takeaways

- Logs record single events with context; metrics count and alert, logs explain.
- Containers log to stdout and stderr; CRI-O writes node files that oc logs and Vector read.
- Write one JSON event per line with a level, stable IDs and the real cause, and never secrets.
- In LogQL, select streams and filter lines first, then parse with json and filter by level.
- oc logs is for live pods; Loki keeps history across restarts and services.
- Next up is **Traces**, which follows one request as it moves through many services and shows where the time went.
