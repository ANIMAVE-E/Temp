# What is Logging?

*Monitoring & Logging › Observability Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-what-is-logging

Om was a backend engineer at a food delivery startup in Pune. The refund service ran on six Linux servers behind a load balancer, and it had worked quietly for a year. Then on a Monday morning the support team forwarded 1,200 complaints from the weekend. Customers had cancelled orders, seen "Refund initiated" in the app, and never received the money. Around ₹4.8 lakh was stuck somewhere.

Om opened the code and found the only clue the service left behind: `print("Error occurred")`. No time, no order number, no reason. The output sat in local files on six different servers, and two of those servers had been replaced by autoscaling since Saturday, so their files were gone. Om spent three hours running `ssh` and `grep` on each box and still could not say which refunds had failed or why. The code was fine at moving money. It was terrible at telling anyone what it had done. This lesson is about fixing that.

![Map of this topic. A black header node reads What is Logging and points to six parts. The core idea, a timestamped event record. Structured logs, JSON with request IDs. A good log line, fields and levels. The journey, agent, store and search. Logs on Linux, journald and /var/log. And interview questions, what they really ask.](../images/monitoring-logging-what-is-logging/1796025398724-462788842.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Logging Actually Is

> 💡 **In one line**
> 
> Logging is the practice of having software write a timestamped record of each meaningful event, such as a request served, a payment failed or a user logged in, so that people and tools can later find out exactly what happened.

A **log** is a stream of these records, usually one event per line. A **log line** or **log entry** is a single record. Every program you run as a DevOps engineer writes logs: nginx writes one line per HTTP request, the Linux kernel logs hardware errors, SSH logs every login attempt, and your own application logs whatever its developers decided to log.

Monitoring, from the previous topic, tells you *that* something is wrong, for example "refund errors went up to 8%". Logs tell you *what* went wrong in a specific case: "refund for order 88123 failed at 22:14:07 because the payment gateway returned HTTP 429". You need both. A number cannot tell you which customer was hurt, and a pile of log lines cannot easily tell you a trend.

> Metrics count events. Logs describe them one at a time.

---

## 2. Anatomy of a Good Log Line

Compare what Om's service wrote with what it should have written.

```plaintext
Error occurred
```

*A useless log line. When? Where? For which order? Why?*

```plaintext
{"ts":"2026-11-29T22:14:07.318+00:00","level":"ERROR","service":"refund-api","msg":"gateway rejected refund","request_id":"req-7f3a91","order_id":88123,"amount_inr":412,"gateway_status":429}
```

*A useful log line. Every question has an answer, and a machine can read it.*

A good log line answers five questions.

- **When:** a precise timestamp, ideally in UTC with milliseconds, in ISO 8601 format. Mixed time zones across servers make incident timelines painful.
- **How serious:** a level such as INFO or ERROR, so you can filter noise.
- **Where:** the service name, and the host or pod name, so you know which copy wrote it.
- **What:** a short, fixed message like "gateway rejected refund". Keep it constant so you can search for it.
- **Context:** IDs and values: request_id, order_id, user ID, status codes, durations. The request ID is the one that lets you follow a single request through many services.

#### Log levels

Most languages and frameworks share the same idea of levels, even if the names differ slightly. Linux syslog uses eight numbered levels from 0 (emerg) to 7 (debug), defined in RFC 5424.

| Level | Use it for | Example | On in production? |
|---|---|---|---|
| DEBUG | Details only a developer needs while fixing code | SQL query text, variable values | Usually off |
| INFO | Normal events worth recording | Refund started, order 88123 | Yes |
| WARNING | Something odd that did not fail yet | Retrying gateway call, attempt 2 of 3 | Yes |
| ERROR | One operation failed | Gateway rejected refund with 429 | Yes |
| CRITICAL or FATAL | The service itself cannot continue | Cannot connect to the database at startup | Yes |

---

## 3. Where Logs Live on a Linux Server

On a modern Linux server there are two main places to look. Services managed by systemd send their output to the **systemd journal**, which you read with `journalctl`. Many programs also write plain text files under `/var/log`.

| Path or command | What it holds | Notes |
|---|---|---|
| journalctl -u refund-api | Output of one systemd service | Works on Ubuntu, RHEL, Amazon Linux 2023 |
| /var/log/syslog | General system messages on Ubuntu and Debian | /var/log/messages on RHEL family |
| /var/log/auth.log | SSH logins and sudo use on Ubuntu | /var/log/secure on RHEL family |
| /var/log/nginx/access.log | One line per HTTP request | error.log sits next to it |
| docker logs or kubectl logs | stdout and stderr of a container | Gone when the container is removed unless shipped |

These are the commands you will use daily. The outputs below are from an Ubuntu 24.04 server on AWS; your hosts and numbers will differ.

```bash
journalctl -u refund-api --since "30 min ago" -p err --no-pager
```

*`-u` picks the service, `--since` limits the time window, `-p err` shows only error level and more serious messages.*

```plaintext
Nov 29 22:14:07 ip-10-0-2-41 refund-api[2817]: Traceback (most recent call last):
Nov 29 22:14:07 ip-10-0-2-41 refund-api[2817]: requests.exceptions.HTTPError: 429 Client Error: Too Many Requests
Nov 29 22:14:09 ip-10-0-2-41 refund-api[2817]: Error occurred
```

```bash
sudo tail -f /var/log/nginx/access.log
```

*`tail -f` follows the file and prints new lines as they arrive. Press Ctrl+C to stop.*

```plaintext
10.0.1.12 - - [29/Nov/2026:22:14:07 +0000] "POST /v1/refunds HTTP/1.1" 502 157 "-" "okhttp/4.12.0"
10.0.1.12 - - [29/Nov/2026:22:14:08 +0000] "GET /health HTTP/1.1" 200 2 "-" "ELB-HealthChecker/2.0"
```

That second output is nginx's default `combined` format: client IP, time, request, status code, response size, referrer and user agent. A quick count of failures looks like this:

```bash
awk '$9 == 502' /var/log/nginx/access.log | wc -l
```

*Field 9 is the status code in the combined format.*

```plaintext
1184
```

---

## 4. Structured Logging From Your Code

**Structured logging** means every log line is a set of named fields, almost always JSON, instead of a free text sentence. Tools can then filter on `order_id=88123` exactly, instead of guessing with regular expressions. Here is a small Python example using only the standard library.

```python
import json
import logging
import sys
from datetime import datetime, timezone


class JsonFormatter(logging.Formatter):
    def format(self, record):
        entry = {
            "ts": datetime.fromtimestamp(record.created, timezone.utc).isoformat(timespec="milliseconds"),
            "level": record.levelname,
            "service": "refund-api",
            "msg": record.getMessage(),
        }
        entry.update(getattr(record, "ctx", {}))
        if record.exc_info:
            entry["error"] = self.formatException(record.exc_info)
        return json.dumps(entry)


handler = logging.StreamHandler(sys.stdout)
handler.setFormatter(JsonFormatter())
log = logging.getLogger("refund")
log.addHandler(handler)
log.setLevel(logging.INFO)

ctx = {"request_id": "req-7f3a91", "order_id": 88123, "amount_inr": 412}
log.info("refund started", extra={"ctx": ctx})
log.error("gateway rejected refund", extra={"ctx": {**ctx, "gateway_status": 429}})
```

*A JSON formatter for Python's logging module. Real projects often use a library like structlog or python-json-logger for the same result.*

```plaintext
{"ts": "2026-11-29T22:14:07.301+00:00", "level": "INFO", "service": "refund-api", "msg": "refund started", "request_id": "req-7f3a91", "order_id": 88123, "amount_inr": 412}
{"ts": "2026-11-29T22:14:07.318+00:00", "level": "ERROR", "service": "refund-api", "msg": "gateway rejected refund", "request_id": "req-7f3a91", "order_id": 88123, "amount_inr": 412, "gateway_status": 429}
```

*Running the script prints two JSON lines to stdout. Your timestamps will differ.*

Notice two habits. First, the app writes to **stdout**, not to a file it manages itself. systemd, Docker and Kubernetes all capture stdout automatically, which is why the Twelve Factor App guidelines recommend it. Second, the same `request_id` appears on every line for that request. Generate it at the edge, pass it in a header to every downstream service, and log it everywhere.

---

## 5. The Journey of a Log Line

Logs on a single server are useful. Logs from fifty servers that you have to SSH into one by one are close to useless during an incident. So production systems ship logs to one central place.

![Flow of a log line from top to bottom. The application writes JSON lines to stdout. journald or the container runtime captures every line. A log agent, Fluent Bit, reads and ships the lines, highlighted in yellow. A central log store such as Loki, OpenSearch or CloudWatch Logs keeps them, also highlighted. At the bottom, in black, search, dashboards and alerts give one query for every server.](../images/monitoring-logging-what-is-logging/1796025399694-809969753.png)

*Logs leave the server quickly, so they survive when the server does not.*

A log agent runs on each server or as a DaemonSet on each Kubernetes node. This Fluent Bit config, in its YAML format, reads the refund service's journal entries and sends them to Grafana Loki:

```yaml
service:
  flush: 5
  log_level: info

pipeline:
  inputs:
    - name: systemd
      tag: refund
      systemd_filter: _SYSTEMD_UNIT=refund-api.service

  outputs:
    - name: loki
      match: refund
      host: loki.internal
      port: 3100
      labels: job=refund-api
```

*fluent-bit.yaml: one input reading the systemd journal for one unit, one output sending to Loki on its default port 3100.*

| Piece | Common choices | Good to know |
|---|---|---|
| Agent or shipper | Fluent Bit, Fluentd, Vector, Grafana Alloy, Filebeat | Grafana Alloy replaced the older Promtail agent |
| Self hosted store | Grafana Loki, Elasticsearch, OpenSearch | Loki indexes only labels, so it is cheaper to run |
| Cloud managed store | Amazon CloudWatch Logs, Azure Monitor Logs, Google Cloud Logging | No servers to run, you pay per GB ingested and stored |
| Search UI | Grafana, Kibana, OpenSearch Dashboards, cloud consoles | Where you type queries during an incident |

---

## 6. What Never Goes Into a Log

Logs are copied to many places and read by many people, so treat them as semi public inside the company. Never log passwords, OTPs, full card numbers, CVVs, API keys, session tokens or full Aadhaar numbers. Mask personal data like phone numbers and emails where you can, for example `98******21`. India's Digital Personal Data Protection Act, 2023 makes careless handling of personal data a legal risk, not just a bad habit.

Logs also cost money. A busy service can write tens of GB a day, and cloud log stores charge for every GB ingested and stored. Keep DEBUG off in production, log one line per meaningful event rather than ten, and set a retention period. If you work with Indian regulated systems, note that CERT-In directions from 2022 ask organisations to keep logs of their ICT systems for 180 days within India, so plan retention with your security team.

> 💡 **A useful test**
> 
> Before adding a log line, ask: if this fires at 3 AM, will it help someone find the problem, and would I be comfortable if a customer read it? If either answer is no, change it.

---

## 7. Om's Refund Bug, Solved Properly

Om spent the next sprint on logging instead of new features. Two weeks later a smaller version of the same bug appeared, and this time it took 20 seconds to explain.

![Investigation flow in two rows. Top row, left to right: a complaint that order 88123 was not refunded, a search by order_id with one Loki query, then getting the request_id from that line, highlighted in yellow. Bottom row: follow the request_id across services, highlighted in yellow, an ERROR line showing the gateway said 429, and finally, in black, fixed with retry and backoff.](../images/monitoring-logging-what-is-logging/1796025400446-109664755.png)

*One ID in every log line turns hours of grep into a single search.*

1. **Structured logs:** the refund service now writes JSON lines with `request_id`, `order_id` and `gateway_status`.
2. **Correct levels:** failures log at ERROR, retries at WARNING, normal work at INFO, and DEBUG stays off in production.
3. **Stdout only:** the app no longer writes its own files, so autoscaling no longer deletes evidence.
4. **Central store:** Fluent Bit on every server ships the journal to Loki, kept for 30 days hot and 180 days in cheap storage.
5. **One query:** `{job="refund-api"} | json | order_id="88123"` finds the line and its request ID.
6. **Root cause:** the gateway returned 429 Too Many Requests during the weekend spike and the code swallowed it. Om added retry with backoff and an ERROR log, and finance replayed the 1,200 failed refunds from the log data.

> **Note**
> 
> The bug was in the refund code, but the outage of two days happened because of the logging. Good logs do not prevent bugs. They make bugs cheap to find.

---

## 8. Myth vs Reality

**✅ Pros**

- Reality: a few well chosen lines per request beat thousands of noisy ones.
- Reality: logs on the server disappear with autoscaling, container restarts and full disks.
- Reality: JSON logs are still easy to read with tools like jq or a log UI.
- Reality: metrics show the trend, logs explain the individual case, and you need both.

**❌ Cons**

- Myth: log everything at DEBUG, just in case.
- Myth: logs on each server are good enough, you can always SSH in.
- Myth: structured logs are only for machines and humans cannot read them.
- Myth: once you have good logs, you do not need monitoring.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Messages like "Error occurred" | Nobody can tell what failed or for whom | Log a fixed message plus IDs and the reason |
| No request ID | You cannot follow one request across services | Create one at the edge and log it on every line |
| Logging secrets and personal data | Tokens and phone numbers leak to everyone with log access | Mask or drop sensitive fields before logging |
| Writing to local files only | Logs vanish with the server or container | Write to stdout and ship to a central store |
| Leaving DEBUG on in production | Huge bills and slow searches | Default to INFO and enable DEBUG briefly when needed |
| Mixed time zones | Incident timelines across servers do not line up | Log in UTC with ISO 8601 timestamps |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is logging and why do we need it? | Timestamped event records that explain individual failures, alongside metrics |
| What is structured logging? | Named fields, usually JSON, so tools can filter exactly instead of using regex |
| How do you trace one request across microservices in logs? | A request or correlation ID passed in headers and logged by every service |
| Where do you find logs on a Linux server? | journalctl for systemd services, /var/log files, docker logs and kubectl logs |
| Why centralise logs? | Servers and pods are temporary, and searching fifty hosts by hand is too slow |
| What should never be logged? | Passwords, tokens, card data, OTPs, and unmasked personal data |

#### A weak answer and a strong one

> Logging is when the application prints messages so that we can check errors later in the log file.

> Logging is writing a timestamped record of each important event. In production I log JSON to stdout with a level, service name and a request ID, and an agent like Fluent Bit ships it to a central store such as Loki or CloudWatch Logs. That lets us search every server at once and follow one request across services. I also keep secrets and personal data out of logs and keep DEBUG off in production to control cost.

The strong answer covers format, transport, storage and safety in four sentences, and each part invites a follow up the candidate can handle.

---

## 11. Try This Today

This takes about 20 minutes on any Linux machine, WSL on Windows, or a free tier Ubuntu instance.

- **Read the journal:** run `journalctl -p err -b --no-pager | tail -20` to see errors since the last boot, and `journalctl -u ssh --since today` to see SSH activity.
- **Write structured logs:** save the Python example above as `refund_log.py`, run `python3 refund_log.py`, then pipe it through `jq` with `python3 refund_log.py | jq 'select(.level=="ERROR")'`.
- **Fix a bad log line:** find one `print` or vague log message in a project of yours and rewrite it with a level, a fixed message and at least one ID.
- **Check what a log costs:** run `sudo du -sh /var/log/journal` and `journalctl --disk-usage` to see how much space logs already take.

---

## 12. Key Takeaways

- Logging is a timestamped record of each meaningful event, and it explains individual failures that metrics only count.
- A good log line has a UTC timestamp, a level, the service, a fixed message and context IDs like request_id.
- Structured JSON logs written to stdout are easy for systemd, Docker and Kubernetes to capture and for tools to search.
- Ship logs to a central store such as Loki, OpenSearch or CloudWatch Logs, because servers and pods do not last.
- Keep secrets and personal data out of logs, keep DEBUG off in production, and set retention on purpose.
- Next up is **What is Observability?**, which shows how logs, metrics and traces together let you answer questions you did not plan for in advance.
