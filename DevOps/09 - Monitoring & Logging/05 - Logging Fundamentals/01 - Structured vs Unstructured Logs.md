# Structured vs Unstructured Logs

*Monitoring & Logging › Logging Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-structured-vs-unstructured-logs

Siddhant was a backend engineer at an edtech company in Pune that sold course subscriptions to about 3 lakh students. One Monday morning, support escalated a complaint: a student had paid ₹1,499 on Sunday night, the money left the bank account, but the course never unlocked. Siddhant had the order ID, `ORD-88213`, and 12 pods that wrote about 40 GB of plain text logs a day.

Every service logged in its own style. One wrote `Payment failed for order ORD-88213`, another wrote `[ERROR] gateway timeout ord=ORD-88213 after 3012ms`, and the nginx access log did not mention the order at all. The Logstash grok pattern that was meant to pull out order IDs had silently stopped matching two weeks earlier, when a developer changed the wording of a message. Siddhant spent three hours with `grep`, `awk` and guesswork to piece together one failed payment. This lesson is about making that a 30 second query instead.

![Map of this topic. In the centre is Structured vs Unstructured Logs. Around it are six parts: the difference, text for humans and fields for machines. Three formats, plain, logfmt and JSON. Writing them, in app code and nginx. Querying fields, with jq and LogQL. Correlation IDs, to follow one request. And interview questions, what they really ask.](../images/monitoring-logging-structured-vs-unstructured-logs/1796025812185-219998938.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Difference Actually Is

> 💡 **In one line**
> 
> An unstructured log is a free text sentence written for humans, while a structured log is a set of named fields, usually one JSON object per line, that machines can filter, count and join without guessing.

Both kinds of log can carry the same facts. The difference is who has to do the work of finding them. With an unstructured line, every tool that reads it must use a regular expression to recover the order ID, the status or the duration. With a structured line, the application already wrote those values as fields, so a tool can simply ask for `order_id`.

That is why almost every modern log platform, including Grafana Loki, Elasticsearch, OpenSearch, Amazon CloudWatch Logs and Google Cloud Logging, can read JSON logs and query fields inside them directly.

> Unstructured logs are easy to write and hard to use. Structured logs are slightly harder to write and easy to use. You write a line once and read it many times.

---

## 2. Three Formats Side by Side

Here is the same event, a failed payment, in the three formats you will meet most often.

```plaintext
Plain text:
2026-11-30 19:42:07 ERROR Payment failed for order ORD-88213 via upi after 3012ms

logfmt:
ts=2026-11-30T19:42:07+05:30 level=error msg="payment failed" order_id=ORD-88213 gateway=upi duration_ms=3012

JSON:
{"ts":"2026-11-30T19:42:07+05:30","level":"error","msg":"payment failed","order_id":"ORD-88213","gateway":"upi","duration_ms":3012}
```

|  | Plain text | logfmt | JSON |
|---|---|---|---|
| Readable by a human | Easiest | Easy | Fine with jq, noisy raw |
| Parsing | Regex or grok per format | Simple key=value parser | Standard JSON parser |
| Nested data and types | None | Flat strings only | Objects, arrays, numbers, booleans |
| Breaks when wording changes | Yes | No | No |
| Typical users | Legacy apps, syslog | Go tools, Heroku style apps, Loki | Most modern services and log platforms |

logfmt is a good middle ground for small tools, and Loki can parse it with the `| logfmt` stage. For services in production, JSON is the safest default because every collector and store understands it.

---

## 3. Why Unstructured Logs Hurt at Scale

On one server with a few MB of logs, `grep` works fine. Siddhant's problems started at 12 pods and 40 GB a day.

- **Regex is fragile:** a grok pattern like `order %{NOTSPACE:order_id}` stops matching the day someone writes `ord=` instead. Nothing fails loudly; the field is just missing.
- **Every service is different:** one pattern per team, per format, per version. Someone has to maintain them all.
- **Numbers are text:** you cannot ask for requests slower than 2 seconds when the duration is buried inside a sentence as `3012ms`.
- **Multi line stack traces:** a Java exception spreads over 40 lines, and a line based collector turns it into 40 separate, useless events unless you configure multi line rules.
- **Parsing costs CPU:** regex parsing on a collector at thousands of lines per second uses real CPU on every node.

Here is what the search looked like that Monday. Three services, three styles, and still no line from nginx:

```bash
grep -h "ORD-88213" /var/log/app/*.log
```

```plaintext
2026-11-30 19:42:04 INFO Payment started for order ORD-88213 amount 1499
[ERROR] 19:42:07 gateway timeout ord=ORD-88213 after 3012ms
WARN  order ORD-88213 status mismatch, expected PAID got PENDING
```

---

## 4. Writing Structured Logs

The best place to add structure is where the log is created. You do not need a heavy library. This Python example uses only the standard `logging` module and prints one JSON object per line to stdout, which is what containers should do.

```python
import json
import logging
import sys
from datetime import datetime, timezone


class JsonFormatter(logging.Formatter):
    def format(self, record):
        entry = {
            "ts": datetime.fromtimestamp(record.created, tz=timezone.utc).isoformat(timespec="milliseconds"),
            "level": record.levelname.lower(),
            "logger": record.name,
            "msg": record.getMessage(),
        }
        entry.update(getattr(record, "fields", {}))
        if record.exc_info:
            entry["error"] = self.formatException(record.exc_info)
        return json.dumps(entry)


handler = logging.StreamHandler(sys.stdout)
handler.setFormatter(JsonFormatter())
log = logging.getLogger("payments")
log.addHandler(handler)
log.setLevel(logging.INFO)

log.info("payment started", extra={"fields": {"order_id": "ORD-88213", "user_id": 51920, "amount_inr": 1499}})
log.error(
    "payment failed",
    extra={"fields": {"order_id": "ORD-88213", "user_id": 51920, "gateway": "upi", "duration_ms": 3012, "trace_id": "4bf92f3577b34da6a3ce929d0e0e4736"}},
)
```

*json_logging.py: the message stays short and fixed, and the details go into fields.*

Running `python3 json_logging.py` with Python 3.12 prints this; your timestamps will differ:

```plaintext
{"ts": "2026-11-30T14:12:07.412+00:00", "level": "info", "logger": "payments", "msg": "payment started", "order_id": "ORD-88213", "user_id": 51920, "amount_inr": 1499}
{"ts": "2026-11-30T14:12:07.412+00:00", "level": "error", "logger": "payments", "msg": "payment failed", "order_id": "ORD-88213", "user_id": 51920, "gateway": "upi", "duration_ms": 3012, "trace_id": "4bf92f3577b34da6a3ce929d0e0e4736"}
```

In other languages the same idea comes from well known libraries: `log/slog` with a JSON handler in Go, Logback with the Logstash encoder in Java, and pino in Node.js.

#### Structured access logs in nginx

```plaintext
log_format json_combined escape=json
  '{'
    '"time":"$time_iso8601",'
    '"remote_addr":"$remote_addr",'
    '"method":"$request_method",'
    '"uri":"$request_uri",'
    '"status":$status,'
    '"bytes":$body_bytes_sent,'
    '"request_time":$request_time,'
    '"upstream_time":"$upstream_response_time",'
    '"request_id":"$request_id"'
  '}';

access_log /var/log/nginx/access.json json_combined;
```

*Inside the http block of nginx.conf. escape=json makes nginx escape quotes and special characters safely.*

`$status`, `$body_bytes_sent` and `$request_time` are always numbers, so they are left unquoted and stay numeric. `$upstream_response_time` can be `-` or a list like `0.1, 3.0` after a retry, so it is quoted. `$request_id` is a random 32 character ID nginx generates for every request. Run `sudo nginx -t` before reloading.

---

## 5. How Structured Logs Travel and Get Queried

![Path of a structured log from top to bottom: the app writes JSON, one object per line to stdout, highlighted in yellow. The container runtime saves the lines under /var/log/pods. A collector such as Fluent Bit or Grafana Alloy reads them. It parses without regex, so JSON keys become fields, in yellow. The lines land in a log store such as Loki, Elasticsearch or OpenSearch. Finally you query by field, such as order_id, level or trace_id, in black.](../images/monitoring-logging-structured-vs-unstructured-logs/1796025812885-770159033.png)

*No regex anywhere in the path. The fields the developer wrote are the fields you query.*

#### On a single server: jq

```bash
jq -r 'select(.status >= 500) | .uri' access.json | sort | uniq -c | sort -rn
jq -c 'select(.request_time > 1) | {time, uri, status, request_time}' access.json
```

*First: which URLs return 5xx most. Second: every request slower than 1 second, with only the useful fields.*

On a sample of Siddhant's nginx JSON log the output looks like this:

```plaintext
   2 /api/pay
   1 /api/health
{"time":"2026-11-30T19:42:07+05:30","uri":"/api/pay","status":502,"request_time":3.004}
{"time":"2026-11-30T19:42:08+05:30","uri":"/api/pay","status":502,"request_time":3.002}
```

Notice that `request_time > 1` is a real numeric comparison. With plain text logs you would need a regex and an awk conversion to do the same.

#### Across the cluster: LogQL in Grafana Loki

```plaintext
{app="payments"} | json | level="error" | order_id="ORD-88213"

sum by (gateway) (count_over_time({app="payments"} | json | level="error" [5m]))
```

*The json stage turns every key into a field you can filter on. The second query counts errors per gateway, ready for a Grafana panel.*

> **Note**
> 
> In Loki, keep stream labels like app, namespace and env low in cardinality. Put high cardinality values such as order_id, user_id and trace_id inside the JSON body and filter them with the json stage, not as labels.

---

## 6. Correlation IDs: Following One Request

Structure pays off most when every service logs the same ID for the same request. Then one query returns the whole story, across nginx, the API and the payment service.

![One request across services. Top row from left to right: the user taps Pay and the request reaches nginx. nginx creates a request_id, highlighted in yellow. The API service logs request_id and trace_id. Second row: the payment service logs the same trace_id, then one query on trace_id shows every line, in black.](../images/monitoring-logging-structured-vs-unstructured-logs/1796025813514-234954566.png)

*Pass the ID in a header such as X-Request-ID or the W3C traceparent header, and log it in every service.*

- **request_id:** created at the edge (nginx, a load balancer or API gateway) and passed on in a header like `X-Request-ID`.
- **trace_id:** the 32 character hex ID from the W3C `traceparent` header. OpenTelemetry instrumentation can add it to log records automatically, which links logs to traces.
- **Business IDs:** order_id, user_id and tenant_id let support staff search with what the customer gives them.

---

## 7. Rules for Good Fields

| Rule | Example | Why |
|---|---|---|
| Fixed message, variable fields | msg="payment failed", order_id=... | Lets you count and group by message |
| One name everywhere | order_id in every service, never ord or orderId | One query works across services |
| Keep types stable | duration_ms always a number | Elasticsearch mapping conflicts drop or reject fields |
| Put units in the name | duration_ms, size_bytes, amount_inr | Nobody guesses seconds versus milliseconds |
| Follow a shared schema | Elastic Common Schema or OpenTelemetry semantic conventions | Dashboards and tools understand the fields |
| Never log secrets or raw PII | no passwords, card numbers, Aadhaar or OTPs | Logs are copied widely and kept for months |

---

## 8. Siddhant's Fix

Siddhant did not rewrite every log line on day one. The rollout took three sprints.

1. **Agree on a schema:** ts, level, msg, service, request_id, trace_id, plus business fields like order_id, written up on one wiki page.
2. **Add a JSON formatter:** a shared logging package for the Python and Java services, so teams changed a config, not every line.
3. **Switch nginx:** the json_combined log format with `$request_id`, passed on as `X-Request-ID`.
4. **Drop the grok patterns:** Fluent Bit now only parses the container format and the inner JSON.
5. **Build saved queries:** a Grafana dashboard with an order ID variable that runs the LogQL query for support.

> 💡 **What changed**
> 
> The next time a student complained about a payment, support pasted the order ID into the dashboard. One query on order_id returned seven lines from three services in about 30 seconds: payment started, gateway timeout after 3012 ms, retry succeeded, and the bug, a status update that never ran after the retry. A three hour hunt became a coffee break.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: jq and Grafana make JSON logs easy to read, and the msg field stays human.
- Reality: a JSON formatter is usually one config change in a shared logging library.
- Reality: structured logs often cost less to process because there is no regex parsing.
- Reality: fields are only useful if every service uses the same names and types.

**❌ Cons**

- Myth: JSON logs are unreadable for humans.
- Myth: moving to structured logs means rewriting every log line.
- Myth: structured logging is too expensive at scale.
- Myth: any JSON is good JSON.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting values inside msg | Every line is unique and cannot be grouped | Keep msg fixed, put values in fields |
| duration as "3012ms" string | No numeric filters or averages | duration_ms as a number |
| Same field, different types | Elasticsearch rejects or drops the field | Agree on types in the schema |
| order_id as a Loki label | Huge number of streams slows Loki down | Keep it in the body, filter with json |
| Logging full request bodies | Leaks PII and costs a lot of storage | Log only the IDs and fields you need |
| Printing JSON across many lines | Collectors split one event into many | One JSON object per line |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Structured vs unstructured logs? | Free text versus named fields, regex versus direct queries |
| Why JSON over plain text? | Standard parsers, types, nested data, no fragile grok |
| How do you trace one request through logs? | request_id or trace_id in a header, logged in every service |
| What fields should every log line have? | timestamp, level, message, service, request or trace ID |
| What should never be logged? | Passwords, tokens, card numbers, OTPs, raw personal data |

#### A weak answer and a strong one

> Structured logs are in JSON and unstructured logs are normal text. JSON is better.

> Unstructured logs are sentences, so every tool needs regex to pull out values, and the regex breaks when wording changes. Structured logs write named fields, usually one JSON object per line, so Loki or Elasticsearch can filter on order_id or compare duration_ms as a number. I keep the message fixed, follow one schema across services and log a trace_id everywhere. At my last company that turned a three hour payment investigation into a 30 second query.

---

## 11. Try This Today

About 20 minutes on any laptop with Python 3 and jq.

- **Write logs:** save the Python example above and run `python3 json_logging.py > app.log` a few times, changing the order ID.
- **Query them:** run `jq -c 'select(.level=="error")' app.log` and `jq -r '.order_id' app.log | sort | uniq -c`.
- **Compare:** write the same events as plain text and try to find all errors slower than 2 seconds with grep alone.
- **Go further:** send the file to Grafana Cloud's free tier with Grafana Alloy and run the LogQL query from this lesson.

---

## 12. Key Takeaways

- Unstructured logs are sentences for humans; structured logs are named fields for machines and humans.
- JSON, one object per line on stdout, is the safest default for services in production.
- Keep the message fixed and put values like order_id and duration_ms in typed fields.
- Log a request_id or trace_id in every service so one query follows one request.
- Use one schema everywhere, keep high cardinality IDs out of Loki labels, and never log secrets.
- Next up is **Log Levels**, which explains when to use debug, info, warn and error so your structured logs stay useful instead of noisy.
