# Correlation IDs

*Monitoring & Logging › Logging Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-correlation-ids

Pihu was an SRE at a grocery delivery startup in Hyderabad. On a busy Sunday evening a support ticket came in: a customer had paid ₹1,240 through UPI, the money had left the bank account, but the app showed "Order failed". Support wanted to know what happened, and the customer wanted the money back or the groceries, preferably both.

The order had passed through nginx, the orders service, the payments service, a Kafka topic and a notification worker. Those five components ran on 18 pods and wrote about 9 million log lines a day into OpenSearch. Pihu had only the customer's phone number and a rough time, 7:42 PM. At 300 requests per second, every second of that minute held hundreds of possible matches. Pihu lined up timestamps across services by hand, guessed which payment line belonged to which order line, and after 2 hours and 40 minutes was still not fully sure.

The next morning the team lead asked one question: "Why do our logs not share a request ID?" This lesson is the answer Pihu built that week.

![Map of this topic. A black header node, Correlation IDs, points to six parts arranged in two columns. What it is, one ID per request. Queues and jobs, the ID in message headers. Create it at the edge, with nginx, ALB or Envoy. Search by one ID, with jq, kubectl and OpenSearch. Log and forward it, with middleware everywhere. Interview questions, what they really ask.](../images/monitoring-logging-correlation-ids/1796026161925-173134676.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Correlation ID Actually Is

> 💡 **In one line**
> 
> A correlation ID is a unique value created once when a request enters your system, passed along to every service, queue and job that request touches, and written into every log line, so one search returns the whole story of that request.

Think of it like the AWB number on a courier parcel. The parcel moves through a pickup centre, a sorting hub, a truck and a delivery rider, and at every stop someone scans the same number. You never ask "which parcel was scanned at 7:42 in Nagpur?". You just type the AWB number and see the whole journey.

The ID itself is boring on purpose: usually a random UUID or 32 hex characters such as `7f3c9a1e5b2d4c8f9a0b1c2d3e4f5a6b`. What matters is the discipline around it. It is created at exactly one place, it is never replaced along the way, and every log line carries it in the same field name.

---

## 2. Why Timestamps Are Not Enough

Pihu's first instinct was to match logs by time. That breaks down quickly in a real system.

- **Volume:** at 300 requests per second, a one second window holds 300 unrelated requests in every service.
- **Clock drift:** pods on different nodes can disagree by tens of milliseconds, so "the next line" in another service may not be the next event at all.
- **Concurrency:** a Python or Java service handles many requests at once, so its log lines for different customers are interleaved.
- **Async hops:** the notification worker may pick up the Kafka message seconds or minutes later, far away from the original timestamp.

A shared ID removes all of this guesswork. Time becomes a sort order, not a search key.

---

## 3. How the ID Travels Through a System

The rule is simple: create at the edge, carry it everywhere, log it everywhere. Here is the path Pihu designed for the order flow.

![Flow of one order. First row from left to right: the customer app sends POST /orders. nginx at the edge, highlighted in yellow, creates the X-Request-ID. The orders service logs it and forwards it. Second row: the payments service writes the same ID in its logs. The Kafka message carries the ID in its record headers, highlighted in yellow. The notification worker writes the same ID in its logs. Finally the notification worker leads to the central log store, in black, where one search finds every line.](../images/monitoring-logging-correlation-ids/1796026162699-877342138.png)

*The ID is created once at the edge and then only copied, never replaced.*

Every hop has two jobs. On the way in it reads the ID from the incoming header or message. On the way out it copies the same ID into the outgoing HTTP header or message header. If even one service in the middle forgets the second job, the chain breaks there and everything downstream starts with a brand new ID.

---

## 4. Creating the ID at the Edge

The best place to create the ID is the first component that sees every request: your load balancer, reverse proxy or API gateway. nginx has a built in variable, `$request_id`, which is 32 random hex characters per request. This config reuses an ID if a trusted upstream already set one, otherwise creates one, logs it and passes it on.

```plaintext
map $http_x_request_id $req_id {
    default $http_x_request_id;
    ""      $request_id;
}

log_format json_main escape=json
  '{"time":"$time_iso8601","request_id":"$req_id",'
  '"method":"$request_method","uri":"$request_uri",'
  '"status":$status,"rt":$request_time}';

server {
    listen 80;
    access_log /var/log/nginx/access.json json_main;

    location / {
        proxy_set_header X-Request-ID $req_id;
        add_header X-Request-ID $req_id always;
        proxy_pass http://orders:8080;
    }
}
```

*nginx config in the http block. The map picks the incoming header if present, else nginx's own $request_id. add_header returns the ID to the client so support can quote it.*

Check it from your laptop. The value comes back in the response headers:

```bash
curl -si https://api.example.in/health | grep -i x-request-id
```

```plaintext
x-request-id: 7f3c9a1e5b2d4c8f9a0b1c2d3e4f5a6b
```

You do not always need nginx for this. Many edges already create an ID, but the header names differ, so pick one name for your whole company and stick to it.

| Header | Who sets it | Format example | Notes |
|---|---|---|---|
| X-Request-ID | nginx (with config above), Envoy, many gateways | 32 hex chars or a UUID | The most common choice for logs |
| X-Correlation-ID | Your own middleware | Any UUID | Same idea, just a different name; do not mix the two |
| X-Amzn-Trace-Id | AWS Application Load Balancer | Root=1-6749a3f2-... | Added automatically; log it if you run behind an ALB |
| traceparent | OpenTelemetry SDKs, W3C Trace Context | 00-4bf92f35...-00f067aa...-01 | Carries a trace ID; the tracing module covers it |

---

## 5. Reading, Logging and Forwarding It in Code

Inside each service, a small piece of middleware does the work once, so no developer has to remember it in every function. The decision it makes is shown below.

![Decision inside one service, top to bottom. A request arrives at a service. A yellow decision node asks whether a valid X-Request-ID header is present. If yes, reuse that ID and never make a new one. If no, generate a new one with uuid4 hex. Both paths go to the yellow node store in request context, using a contextvar in Python or MDC in Java. The final black node says every log line, every outgoing call and the response carry it.](../images/monitoring-logging-correlation-ids/1796026163385-467932907.png)

*Reuse if present, create only if missing, then keep it in request context.*

Here is the Python version Pihu shipped for the orders service. It works with any WSGI app such as Flask or Django under Gunicorn, uses only the standard library, and also rejects junk IDs so nobody can inject fake log lines through the header.

```python
import contextvars
import json
import logging
import re
import uuid

request_id = contextvars.ContextVar("request_id", default="-")
SAFE_ID = re.compile(r"[A-Za-z0-9-]{8,64}")


class RequestIdFilter(logging.Filter):
    def filter(self, record):
        record.request_id = request_id.get()
        return True


class JsonFormatter(logging.Formatter):
    def format(self, record):
        return json.dumps({
            "time": self.formatTime(record, "%Y-%m-%dT%H:%M:%S"),
            "level": record.levelname,
            "service": "orders",
            "request_id": record.request_id,
            "msg": record.getMessage(),
        })


class RequestIdMiddleware:
    def __init__(self, app):
        self.app = app

    def __call__(self, environ, start_response):
        incoming = environ.get("HTTP_X_REQUEST_ID", "")
        rid = incoming if SAFE_ID.fullmatch(incoming) else uuid.uuid4().hex
        token = request_id.set(rid)

        def start(status, headers, exc_info=None):
            headers.append(("X-Request-ID", rid))
            return start_response(status, headers, exc_info)

        try:
            return self.app(environ, start)
        finally:
            request_id.reset(token)


handler = logging.StreamHandler()
handler.setFormatter(JsonFormatter())
handler.addFilter(RequestIdFilter())
log = logging.getLogger("orders")
log.addHandler(handler)
log.setLevel(logging.INFO)
```

*request_id.py: a context variable holds the ID per request, a logging filter stamps it on every record, and the middleware reads, validates, stores and returns it.*

Running a test request through this middleware with Python 3.12, once with a header and once without, prints lines like these. Only the IDs and times will differ for you.

```plaintext
{"time": "2026-11-30T19:42:07", "level": "INFO", "service": "orders", "request_id": "7f3c9a1e5b2d4c8f9a0b1c2d3e4f5a6b", "msg": "order received"}
{"time": "2026-11-30T19:42:07", "level": "INFO", "service": "orders", "request_id": "7f3c9a1e5b2d4c8f9a0b1c2d3e4f5a6b", "msg": "calling payments"}
{"time": "2026-11-30T19:42:08", "level": "INFO", "service": "orders", "request_id": "fc88ea9dd2ed48d99987eb4d06406362", "msg": "order received"}
```

The first two lines reused the ID nginx sent. The third request had no header, so the service created its own. Forwarding is one extra header on every outgoing call:

```python
import requests

from request_id import request_id


def charge(order_id, amount_paise):
    return requests.post(
        "http://payments:8080/v1/charges",
        json={"order_id": order_id, "amount": amount_paise},
        headers={"X-Request-ID": request_id.get()},
        timeout=5,
    )
```

*The payments service runs the same middleware, so it reads this header and logs the same ID.*

Java teams do the same thing with a servlet filter that puts the ID in SLF4J's `MDC` and a `%X{request_id}` pattern in Logback. Node teams use `AsyncLocalStorage`.

---

## 6. Across Queues and Background Jobs

HTTP headers vanish the moment work goes into a queue. Kafka, RabbitMQ and SQS all support message headers or attributes, so put the ID there. This is the Kafka version with the `confluent-kafka` Python client.

```python
import json
import uuid

from request_id import request_id, log


def publish(producer, order_id, event):
    producer.produce(
        "order-events",
        key=order_id,
        value=json.dumps(event),
        headers=[("x-request-id", request_id.get().encode())],
    )


def consume(msg):
    headers = dict(msg.headers() or [])
    rid = headers.get("x-request-id", b"").decode() or uuid.uuid4().hex
    token = request_id.set(rid)
    try:
        log.info("sending order confirmation SMS")
    finally:
        request_id.reset(token)
```

*The producer copies the ID into the record headers. The consumer sets it in context before doing any work, so its logs join the same story.*

> **Note**
> 
> For a scheduled job or a cron task there is no incoming request at all. Generate one ID per job run and log it at the start, so every line of that run can still be grouped together.

---

## 7. Finding Every Line for One Request

Once every service logs `request_id`, searching is the easy part. On a single server with JSON log files:

```bash
RID=7f3c9a1e5b2d4c8f9a0b1c2d3e4f5a6b
jq -c --arg rid "$RID" 'select(.request_id == $rid) | {time, service, msg}' /var/log/shop/*.json | sort
```

*jq filters on the exact field and sort orders the lines by time, because time is the first key in each output object.*

In Kubernetes, remember that `kubectl logs` with a label selector shows only the last 10 lines per pod unless you say otherwise:

```bash
kubectl logs -n shop -l app=payments --since=2h --tail=-1 --prefix --max-log-requests=20 | grep "$RID"
```

In a central store like OpenSearch, map `request_id` as a `keyword` field and run an exact term query:

```bash
curl -s -u "$OS_USER:$OS_PASS" -H 'Content-Type: application/json' \
  "https://logs.internal:9200/app-logs-*/_search?filter_path=hits.hits._source" -d '{
  "size": 50,
  "sort": [{"@timestamp": "asc"}],
  "_source": ["@timestamp", "service", "msg"],
  "query": {"term": {"request_id": "7f3c9a1e5b2d4c8f9a0b1c2d3e4f5a6b"}}
}'
```

When the same customer issue came back two weeks later, this is the whole investigation Pihu ran. The app now showed the X-Request-ID as a reference number on the error screen, and support pasted it into the ticket.

1. **Get the ID:** support copies it from the ticket, no phone number guessing.
2. **Search once:** the term query returns 14 lines from four services in under a second.
3. **Read in order:** orders sent the charge at 19:42:07.120 and gave up at 19:42:15.130, an 8 second timeout.
4. **Spot the gap:** payments logged "UPI success" at 19:42:16.410, after orders had already given up.
5. **Fix the cause:** the timeouts were aligned and a reconciliation job now settles late successes.

```plaintext
2026-11-30T19:42:07.118 orders        order received
2026-11-30T19:42:07.120 orders        calling payments
2026-11-30T19:42:07.131 payments      charge created, waiting for UPI
2026-11-30T19:42:15.130 orders        payments timed out after 8000 ms
2026-11-30T19:42:15.134 orders        order marked FAILED
2026-11-30T19:42:16.410 payments      UPI success, amount 124000 paise
```

*Trimmed result of the search, as Pihu saw it in OpenSearch Dashboards. Six of the 14 lines are shown.*

> 💡 **What changed**
> 
> The services, the bug and the log volume were all the same. The difference was one extra field. Two hours and forty minutes of matching timestamps became twenty seconds and one query, and the real bug, a timeout mismatch, was obvious once the lines sat next to each other.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Every service creates its own ID | No two services share a value, so the chain is useless | Create only when the incoming header is missing |
| Forgetting queues and async calls | The trail stops at Kafka or SQS | Copy the ID into message headers and read it in consumers |
| Putting the ID inside the message text | You need slow full text search to find it | Log it as its own JSON field, mapped as keyword |
| Trusting any incoming header | Attackers send huge or newline filled IDs to fake log lines | Validate length and characters, else generate a new one |
| Using kubectl logs -l without --tail | Only 10 lines per pod show up and you miss the error | Add --tail=-1 and a --since window |
| Mixing header names | One team uses X-Correlation-ID, another X-Request-ID | Agree on one name across the company |

---

## 9. Common Myths

**✅ Pros**

- Reality: correlation IDs pay off from the second service onward, long before a full tracing setup.
- Reality: a correlation ID and a trace ID can be the same value; many teams log the OpenTelemetry trace ID as the request ID.
- Reality: it costs one header and one log field, with no measurable latency.
- Reality: it identifies a request, not a person, so it is safe to show to customers as a reference.

**❌ Cons**

- Myth: you need Jaeger or a paid APM tool before request IDs help.
- Myth: correlation IDs and distributed tracing can never work together.
- Myth: adding an ID to every log line slows the service down.
- Myth: a request ID is personal data and must be hidden from users.

---

## 10. Interview Questions on This Topic

Expect this in SRE and platform interviews.

| Question | What a strong answer includes |
|---|---|
| What is a correlation ID? | One ID per request, created at the edge, propagated and logged everywhere |
| Where should it be generated? | At the first hop: load balancer, gateway or ingress; services only create one if it is missing |
| How do you propagate it through Kafka? | Message headers on produce, read and set in context on consume |
| How is it different from a trace ID? | A trace ID also has spans with timing and parent links; the correlation ID is just the shared key |
| How do you make it searchable? | Structured JSON field, keyword mapping, exact term query |

#### A weak answer and a strong one

> A correlation ID is an ID we add to logs so we can find them later.

> It is one ID per request, created at the edge, for us nginx's $request_id, passed as X-Request-ID on every HTTP call and in Kafka headers, and stamped on every log line by middleware using a context variable. It is a keyword field in OpenSearch, so a support ticket turns into one term query. It once showed us an 8 second client timeout racing a slower UPI callback.

The strong answer covers creation, propagation, logging and search, and ends with a real bug it helped find.

---

## 11. Try This Today

You need Python 3 and about 30 minutes, nothing else.

- **Build it:** save the `request_id.py` code above, then wrap a tiny WSGI app with `RequestIdMiddleware` and serve it with `python3 -m wsgiref.simple_server` style code or Flask.
- **Call it twice:** `curl -si -H 'X-Request-ID: test-12345678' localhost:8000` and once without the header. Check the response header and the log lines.
- **Break it:** send `X-Request-ID: bad id` and confirm a fresh ID is generated instead.
- **Search it:** redirect the logs to a file and find one request with the `jq` command from section 7.

---

## 12. Key Takeaways

- A correlation ID is one value per request that every service, queue and job copies and logs.
- Create it once at the edge and only generate a new one when it is missing or invalid.
- Middleware plus a context variable or MDC means developers never pass it by hand.
- Queues need the ID in message headers, or the trail ends there.
- Log it as its own keyword field, and a support ticket becomes a single exact search.
- Next up is **Log Retention**, which decides how long all these correlated logs stay searchable and what they cost to keep.
