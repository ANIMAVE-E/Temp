# Logging

*SRE › Monitoring & Alerting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-logging

Aryan was an SRE at a digital lending startup in Gurugram with about 12 lakh active loans. In the week after Diwali, 37 customers wrote in with the same angry message: their EMI had been debited twice. Finance wanted answers by Monday. The CEO wanted to know whether it was 37 customers or 3,700.

The EMI service ran as 14 pods on Kubernetes. Aryan's first problem was that most of the logs were simply gone. Pods had been redeployed twice since the incident, and the only copies of the logs lived on the nodes, where the kubelet keeps a few small rotated files per container. What survived was plain text in three different formats, with no request ID linking one service's lines to another. Worse, some lines contained full PAN numbers and phone numbers, which the compliance team flagged the moment they saw them.

It took three people three days to piece together what had happened. The same month, the cloud bill showed about ₹3.5 lakh spent on log storage, mostly DEBUG lines from a release that nobody had turned off. Lots of logs, high cost, and still no answers. This lesson is about fixing all of that.

![Map of this topic. A black header node labelled Logging points to six parts arranged in two columns. What a log is: one event, one record. Structured logs: JSON, not prose. Levels and trace IDs: find one request. The log pipeline: stdout to Loki. Retention and PII: cost and compliance. Interview questions: what they really ask.](../images/sre-logging/1796026907800-126139355.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Log Is

> 💡 **In one line**
> 
> A log is a timestamped record of one event that happened inside a system, written so that a person or a tool can later reconstruct exactly what happened, to which request, and in what order.

Metrics tell you that the error rate went up. Logs tell you which loan, which customer request, which downstream call and which error message. That is why SREs lean on logs during an investigation and especially when writing a postmortem days later, when memories have faded but the evidence has not.

A log line is only useful if three things are true: you can still find it, you can understand it without the person who wrote it, and you can link it to the other lines from the same request. Aryan's logs failed all three.

> A log you cannot search is a diary. A log you can search and join on a trace ID is evidence.

---

## 2. Structured Logs: JSON, Not Prose

A plain text line like `Debit done for loan 88213 amt 4500` is easy to write and painful to query. Every team formats it differently, and parsing it needs a fragile regex. A **structured log** writes each event as key and value pairs, usually one JSON object per line.

Here is a small Python example using only the standard library. It writes JSON to stdout, adds context fields and masks PAN and phone numbers before anything leaves the process.

```python
import json
import logging
import re
import sys
from datetime import datetime, timezone

PAN_RE = re.compile(r"\b[A-Z]{5}[0-9]{4}[A-Z]\b")
PHONE_RE = re.compile(r"\b[6-9][0-9]{9}\b")


def mask(text):
    text = PAN_RE.sub("XXXXX****X", text)
    return PHONE_RE.sub(lambda m: "******" + m.group()[-4:], text)


class JsonFormatter(logging.Formatter):
    def format(self, record):
        entry = {
            "ts": datetime.fromtimestamp(record.created, timezone.utc).isoformat(timespec="milliseconds"),
            "level": record.levelname.lower(),
            "service": "emi-service",
            "msg": mask(record.getMessage()),
        }
        entry.update(getattr(record, "ctx", {}))
        return json.dumps(entry)


handler = logging.StreamHandler(sys.stdout)
handler.setFormatter(JsonFormatter())
log = logging.getLogger("emi")
log.addHandler(handler)
log.setLevel(logging.INFO)

log.info(
    "debit requested for PAN ABCDE1234F, phone 9876543210",
    extra={"ctx": {"trace_id": "4bf92f3577b34da6a3ce929d0e0e4736", "loan_id": "LN-88213", "amount_inr": 4500}},
)
log.debug("this line is dropped at INFO level")
```

*applog.py: JSON logs with context fields and masking, using only the standard library.*

Running `python3 applog.py` prints one line. The DEBUG call prints nothing because the logger level is INFO.

```plaintext
{"ts": "2026-11-30T08:20:17.544+00:00", "level": "info", "service": "emi-service", "msg": "debit requested for PAN XXXXX****X, phone ******3210", "trace_id": "4bf92f3577b34da6a3ce929d0e0e4736", "loan_id": "LN-88213", "amount_inr": 4500}
```

Now every field is searchable: all errors for `loan_id=LN-88213`, all debits above ₹10,000, all lines for one `trace_id`. In real services you would usually reach for a library such as structlog in Python, Logback with a JSON encoder in Java or zap in Go, but the idea is the same.

---

## 3. Log Levels and Trace IDs

Levels let you control volume without changing code. Most teams run production at INFO and switch one service to DEBUG for a short window while investigating.

| Level | Use it for | Example | In production? |
|---|---|---|---|
| DEBUG | Detail for developers while debugging | Full request payload with secrets masked | Off, or briefly for one service |
| INFO | Normal business events worth a record | EMI debit requested, debit confirmed | Yes |
| WARN | Something odd that the system handled | Gateway timeout, retrying once | Yes |
| ERROR | A request failed and a user may notice | Debit failed after retries | Yes, and count them |
| FATAL | The process cannot continue | Cannot read config at startup | Yes, rare |

Levels help you filter. **Trace IDs** help you join. When a request enters the system, it gets a trace ID, which every service passes along in the W3C `traceparent` header and writes into every log line. OpenTelemetry does this for you, and it is the same ID the Tracing topic uses for spans. With it, one search shows the full story of one request across the API gateway, the EMI service and the payment gateway client.

> **Note**
> 
> Business IDs like `loan_id` or `order_id` are just as valuable as trace IDs. Customers and finance teams never quote a trace ID, but they always quote a loan number.

---

## 4. The Logging Pipeline

On Kubernetes, applications should write to stdout and stderr, not to files inside the container. The container runtime saves that output on the node under `/var/log/containers`, and a log agent running as a DaemonSet ships it somewhere durable before the kubelet rotates it away.

![Pipeline in two rows. Top row: the app writes JSON lines to stdout, the node stores them in /var/log/containers, and Fluent Bit tails, labels and filters them, shown in yellow. Bottom row: Loki stores 30 days hot with an S3 archive, shown in yellow, Grafana Explore runs LogQL queries, and the on call engineer, in black, finds the trace_id.](../images/sre-logging/1796026908536-541036764.png)

*Logs leave the node quickly, so a pod restart no longer destroys evidence.*

Common choices in 2026: Fluent Bit, Vector or the OpenTelemetry Collector as the agent; Grafana Loki, OpenSearch or Elasticsearch as the store; and on managed clouds, Amazon CloudWatch Logs, Azure Monitor Logs or Google Cloud Logging. Here is a Fluent Bit configuration in its YAML format that ships Kubernetes logs to Loki.

```yaml
service:
  flush: 1
  log_level: info

pipeline:
  inputs:
    - name: tail
      path: /var/log/containers/*.log
      multiline.parser: docker, cri
      tag: kube.*
      mem_buf_limit: 50MB
      skip_long_lines: true

  filters:
    - name: kubernetes
      match: kube.*
      merge_log: true
      keep_log: false
    - name: grep
      match: kube.*
      exclude: path ^/healthz$

  outputs:
    - name: loki
      match: kube.*
      host: loki-gateway.monitoring.svc
      port: 80
      labels: job=fluent-bit, namespace=$kubernetes['namespace_name'], app=$kubernetes['labels']['app']
      line_format: json
```

*fluent-bit.yaml: tail container logs, add Kubernetes metadata, drop health check noise, send to Loki.*

- **tail with multiline.parser:** reads container log files and understands both Docker and containerd (CRI) formats.
- **kubernetes filter:** adds pod, namespace and labels, and `merge_log` lifts the app's JSON fields to the top level.
- **grep exclude:** drops health check lines before they cost anything.
- **loki labels:** keep labels few and low cardinality, such as namespace and app. Never put `trace_id` or `loan_id` in labels; they stay inside the JSON and are searched with filters.

---

## 5. Finding Things Fast

Before the pipeline existed, Aryan's only tools were on the cluster itself. They are still worth knowing for quick checks.

```bash
kubectl logs deploy/emi-service -n payments --since=30m --tail=200
kubectl logs emi-service-7d9f8b6c4-x2k8p -n payments --previous
journalctl -u nginx --since "1 hour ago" -p err --no-pager
```

*Recent logs from a deployment, logs from the crashed previous container, and error level logs for a systemd service on a VM.*

Once logs are in Loki, LogQL in Grafana Explore does the real work. The first query filters by labels and then parses JSON; the second turns logs into a metric you can graph.

```plaintext
{namespace="payments", app="emi-service"} | json | loan_id="LN-88213"

sum by (app) (count_over_time({namespace="payments"} | json | level="error" [5m]))
```

*LogQL: every line for one loan, then error lines per app in 5 minute buckets.*

For one of the double debited loans, the first query in Grafana returned these lines; your output will differ.

```plaintext
2026-11-03 21:14:02.118  {"level":"info","msg":"debit requested","loan_id":"LN-88213","trace_id":"4bf92f35...","attempt":1}
2026-11-03 21:14:12.121  {"level":"warn","msg":"gateway timeout after 10000 ms, retrying","loan_id":"LN-88213","trace_id":"4bf92f35..."}
2026-11-03 21:14:12.402  {"level":"info","msg":"debit requested","loan_id":"LN-88213","trace_id":"4bf92f35...","attempt":2}
2026-11-03 21:14:13.007  {"level":"info","msg":"debit confirmed","loan_id":"LN-88213","gateway_ref":"PG-71920"}
2026-11-03 21:14:14.530  {"level":"info","msg":"debit confirmed","loan_id":"LN-88213","gateway_ref":"PG-71921"}
```

Two debit requests, two different gateway references, and a retry after a timeout. The first request had not failed; it was just slow. The retry sent a second debit with no idempotency key.

---

## 6. Retention, Cost and Sensitive Data

Logs are the most expensive telemetry per byte, and they are the easiest place to leak personal data. Both need a plan.

| Decision | Sensible default | Why |
|---|---|---|
| Hot, searchable retention | 14 to 30 days | Covers investigations and postmortems written a week or two later |
| Archive retention | 1 year or more in object storage such as S3 | Audits and disputes; cheap storage, slower to query |
| Production level | INFO, with DEBUG switched on per service briefly | DEBUG can multiply volume many times |
| Noisy lines | Drop health checks, sample repeated success lines | Pay for evidence, not for noise |
| Personal data | Never log passwords, OTPs, tokens, full PAN, Aadhaar or card numbers | India's DPDP Act 2023 and payment rules put real duties on how personal data is handled |

Mask at the source, in the application, as the Python example does. Masking later in the pipeline still leaves raw data on the node disk and in the agent's buffers.

---

## 7. Aryan's Investigation, Done Properly

Over the next month Aryan rebuilt logging in a fixed order, and then got to test it for real.

![Investigation flow from top to bottom. An alert or a customer complaint, shown in black, leads to filtering logs by service and level, using app, namespace and level equals error. Then pick one bad request and copy its trace_id, shown in yellow. Then search every service for the same trace_id. This ends with a timeline and root cause, what happened in order, shown in black.](../images/sre-logging/1796026909252-533033744.png)

*Filter wide, pick one request, then follow it everywhere.*

1. **Switch every service to JSON on stdout** with `ts`, `level`, `service`, `trace_id` and business IDs.
2. **Mask PAN, Aadhaar and phone numbers in code**, with a unit test that fails if a raw PAN appears in output.
3. **Deploy Fluent Bit as a DaemonSet** shipping to Loki, with 30 days hot and one year in S3.
4. **Set production to INFO** and drop health check lines in the agent.
5. **Save the common LogQL queries** in a Grafana dashboard linked from runbooks.
6. **Add an idempotency key** to every debit request so a retry can never charge twice.

The log bill fell from about ₹3.5 lakh to about ₹90,000 a month. In January a customer reported a double debit on a different loan. Aryan searched by loan number, found the trace ID, and in 12 minutes showed that the bank, not the app, had sent a duplicate reversal. No guesswork, no three day hunt, and no PAN numbers anywhere in the results.

> 💡 **What changed**
> 
> Aryan did not log more. The team logged less, in a fixed shape, with the right IDs, shipped off the node within seconds and kept for as long as investigations need. The logs went from a cost to an answer machine.

---

## 8. Common Myths

**✅ Pros**

- Reality: well chosen INFO lines with IDs answer more questions than DEBUG everywhere.
- Reality: logs on the node vanish with rotation and pod restarts; ship them off quickly.
- Reality: masked, structured logs are both safer and easier to search.
- Reality: metrics tell you something is wrong; logs tell you what happened to one request.

**❌ Cons**

- Myth: logging everything at DEBUG means you will never miss anything.
- Myth: kubectl logs is enough, the logs are always there.
- Myth: logging full payloads is fine because only engineers read logs.
- Myth: once you have metrics dashboards, logs are optional.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing logs to files inside the container | Logs vanish with the pod and agents never see them | Write to stdout and stderr |
| No trace ID or business ID | You cannot join lines across services | Add trace_id and IDs like loan_id to every line |
| High cardinality Loki labels | Index explodes and queries slow down | Keep IDs inside the JSON, label only app and namespace |
| Logging secrets and personal data | Compliance breach, leaked tokens | Mask in code and test that masking works |
| DEBUG left on in production | Huge bills and slow searches | INFO by default, DEBUG per service for a short time |

---

## 10. Interview Questions on This Topic

Logging questions check whether you have actually investigated incidents in a distributed system.

| Question | What a strong answer includes |
|---|---|
| Why structured logging? | Queryable fields, no fragile regex, consistent across services |
| How do you follow one request across services? | Trace ID in traceparent and in every log line, plus business IDs |
| How do logs flow on Kubernetes? | stdout, node files, DaemonSet agent such as Fluent Bit, a store like Loki or OpenSearch |
| How do you control logging cost? | Levels, dropping noise, sampling, hot plus archive retention |
| What must never be logged? | Passwords, OTPs, tokens, full PAN, Aadhaar, card numbers; mask at source |

#### A weak answer and a strong one

> We log everything to files and when something breaks we SSH in and grep through them.

> Services write JSON to stdout with level, service, trace_id and business IDs, and PII is masked in code. Fluent Bit runs as a DaemonSet and ships to Loki with 30 days hot and a year in S3. I start from an alert or a customer's ID, filter by service and level in LogQL, then follow one trace_id across services. That is how we traced a double debit to a retry without an idempotency key.

The strong answer covers format, IDs, pipeline, retention, privacy and a real investigation, in that order.

---

## 11. Try This Today

Practise structured logging and log queries for free in about 30 minutes.

- **Write JSON logs:** copy the `applog.py` example above, run it with `python3 applog.py` and confirm the PAN is masked.
- **Query with jq:** pipe it through `python3 applog.py | jq -r 'select(.level=="info") | .loan_id'` to see how structured fields make filtering trivial.
- **Try LogQL:** create a free Grafana Cloud account, which includes Loki on its free tier, and run the queries from this lesson in Explore.
- **Audit your own logs:** pick one service you work on and list every field a log line has. Is there a trace ID? Is any personal data printed?

---

## 12. Key Takeaways

- A log is a timestamped record of one event, and it is the main evidence for investigations and postmortems.
- Write structured JSON logs to stdout with level, service, trace_id and business IDs.
- Ship logs off the node with an agent like Fluent Bit to a store like Loki, OpenSearch or CloudWatch Logs.
- Keep labels low cardinality and search IDs inside the log body.
- Mask personal data in code, run INFO in production and plan hot plus archive retention.
- Next up is **Metrics**, which covers the cheap numeric signals that tell you something changed before you ever open the logs.
