# Correlation IDs

*OpenShift › Observability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-correlation-ids

Yuvan worked as a platform engineer at a bill payments company in Gurugram. About 3 lakh electricity, broadband and mobile bills were paid through their app every day, and everything ran on an OpenShift cluster: `bill-api`, `ledger-svc`, a Kafka topic and a `notify-worker` that sent the receipt SMS. Together the five services ran as 42 pods and wrote about 9 GB of logs an hour.

One Monday a support ticket arrived. A customer had paid ₹2,340 for an electricity bill at about 2:07 PM. The money left the bank account, but the app still showed the bill as unpaid and no SMS came. Yuvan opened the logs and searched by time. Between 2:06 and 2:08 there were 61,000 log lines across all pods. Searching by phone number found two lines in `bill-api` and nothing anywhere else, because the other services never logged the phone number. Stitching the story together by timestamps and guesswork took three hours.

The fix was not a new tool. It was one small value that every service agreed to carry and print: a correlation ID. This lesson adds one on OpenShift, from the router to the last worker.

![Map of this topic. A black header node, Correlation IDs, points to a dashed box with six parts in two rows. One ID per request, stamped on every log. Router adds it, using the IngressController uniqueId setting. App middleware, which reuses, logs and echoes the ID. Passing it on, through HTTP calls and Kafka. Finding the logs, with oc logs and LogQL. Interview questions, what they really ask.](../images/openshift-correlation-ids/1796032581166-904884166.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Correlation ID Is

> 💡 **In one line**
> 
> A correlation ID is a unique value created once for each incoming request and passed to every service, queue message and log line that request touches, so you can pull every related event together with one search.

Logs from ten services, each with several pods, are a pile of unrelated lines sorted by time. Thousands of requests run at the same moment, so time alone cannot tell you which lines belong together. A correlation ID gives each request a name that travels with it.

The rules are simple. Create it at the edge, never change it, put it in every log line, call and message, and return it to the caller.

---

## 2. Correlation ID, Request ID and Trace ID

These three names get mixed up in meetings. They overlap, but they are not the same thing.

| Name | What it identifies | Typical carrier | Who creates it |
|---|---|---|---|
| Request ID | One HTTP request at one hop | X-Request-ID header | Router, gateway or the first app |
| Correlation ID | One business action across all hops | X-Request-ID or X-Correlation-ID, plus message headers | The first component that sees the action |
| Trace ID | One distributed trace with spans and timings | traceparent header (W3C Trace Context) | OpenTelemetry SDK or the first instrumented hop |
| Span ID | One operation inside a trace | Part of traceparent | Each instrumented service |

Many teams use `X-Request-ID` as the correlation ID, which is fine as long as every service passes the same value on instead of creating a new one per hop. If your services already use OpenTelemetry, the trace ID can be the correlation ID: print `trace_id` in every log line and you get both a log search key and a link to the trace. Plenty of apps have no tracing yet, though, and a header plus a log field is something any team can add in an afternoon.

---

## 3. Let the OpenShift Router Create the ID

Every external request enters the cluster through the Ingress Operator's HAProxy based router. That makes it the best place to create the ID, before any app code runs. The `IngressController` resource has a `spec.httpHeaders.uniqueId` field that tells HAProxy to add a unique ID header to every request it forwards.

```yaml
apiVersion: operator.openshift.io/v1
kind: IngressController
metadata:
  name: default
  namespace: openshift-ingress-operator
spec:
  httpHeaders:
    uniqueId:
      name: X-Request-ID
      format: '%{+X}o\ %ci:%cp_%fi:%fp_%Ts_%rt:%pid'
  logging:
    access:
      destination:
        type: Container
      httpLogFormat: '%ci:%cp [%tr] %ft %b/%s %TR/%Tw/%Tc/%Tr/%Ta %ST %B %ID %{+Q}r'
```

*Apply with oc apply or oc edit as a cluster admin. The operator rolls out new router pods, one at a time.*

- **uniqueId.name:** the header HAProxy adds to the request before it reaches your pod.
- **uniqueId.format:** an HAProxy log format string. This one, also the default when left empty, joins client and frontend IP and port, a timestamp, a request counter and the process ID, in hex.
- **logging.access:** turns on router access logs. `type: Container` adds a `logs` sidecar to each router pod, so the log is visible with `oc logs` and is collected by OpenShift Logging.
- **%ID in httpLogFormat:** prints the same unique ID in the access log, so the router's line matches the app's lines.

Access logs cost collector capacity on a busy cluster, so agree on retention first. Then check that the router writes the ID. On a cluster with this setting, the output looks like this; your IPs, pod names and IDs will differ.

```bash
oc logs -n openshift-ingress deployment/router-default -c logs --since=5m | grep 'bills/pay' | tail -1
```

```plaintext
2026-11-18T08:37:12.204816+00:00 router-default-6b9f7c5d8-x2kqp router-default-6b9f7c5d8-x2kqp[211]: 10.0.14.37:53454 [18/Nov/2026:08:37:12.155] fe_sni~ be_secure:payments:bill-api/pod:bill-api-7d8c9b6f4-mz2lw:bill-api:https:10.131.0.32:8080 0/0/1/48/49 202 318 0A000E25:D0CE_0A00158C:01BB_6AFD63B8_0A41:00D3 "POST /api/bills/pay HTTP/1.1"
```

> **Note**
> 
> The router only sees traffic that comes in through a Route or Ingress. Calls between services inside the cluster go straight from pod to pod, so adding the ID there is the apps' job.

---

## 4. Carrying the ID Inside the App

Each service needs a small piece of middleware that does four things on every request: read the incoming ID, create one if it is missing or looks wrong, store it for the life of the request, and return it in the response. Here is the version Yuvan added to `bill-api`, a Flask app.

```python
import logging
import re
import uuid
from contextvars import ContextVar

import requests
from flask import Flask, request

correlation_id = ContextVar("correlation_id", default="-")
VALID_ID = re.compile(r"^[A-Za-z0-9_:.-]{8,128}$")


class CorrelationFilter(logging.Filter):
    def filter(self, record):
        record.correlation_id = correlation_id.get()
        return True


handler = logging.StreamHandler()
handler.setFormatter(logging.Formatter(
    '{"time":"%(asctime)s","level":"%(levelname)s",'
    '"correlation_id":"%(correlation_id)s","msg":"%(message)s"}'
))
handler.addFilter(CorrelationFilter())
log = logging.getLogger("bill-api")
log.addHandler(handler)
log.setLevel(logging.INFO)

app = Flask(__name__)


@app.before_request
def take_correlation_id():
    incoming = request.headers.get("X-Request-ID", "")
    correlation_id.set(incoming if VALID_ID.match(incoming) else uuid.uuid4().hex)


@app.after_request
def return_correlation_id(response):
    response.headers["X-Request-ID"] = correlation_id.get()
    return response


@app.post("/api/bills/pay")
def pay_bill():
    cid = correlation_id.get()
    log.info("payment request received")
    reply = requests.post(
        "http://ledger-svc.payments.svc:8080/debit",
        json=request.get_json(),
        headers={"X-Request-ID": cid},
        timeout=5,
    )
    log.info("ledger replied %s", reply.status_code)
    return {"status": "accepted", "requestId": cid}, 202
```

*Middleware reads or creates the ID, a logging filter stamps it on every line, and the outgoing call passes it on.*

- **ContextVar:** holds the ID for the current request only, so two requests running at the same time never see each other's value.
- **VALID_ID:** a header from the internet is untrusted input. Accepting only safe characters and a sane length stops someone from injecting fake JSON or huge strings into your logs.
- **CorrelationFilter:** adds the ID to every log record, so developers never have to remember to pass it to `log.info`.
- **after_request:** returns the ID to the caller, so the app can show it on an error screen.

Java teams do the same with a servlet filter and SLF4J's `MDC`, and Node.js teams use `AsyncLocalStorage`.

![Middleware decision, top to bottom. A request arrives at bill-api. Then a yellow check: is there a valid X-Request-ID with safe characters and a sane length? If yes, reuse it and keep the router's ID. If no, generate one with uuid4 hex. Both paths lead to a yellow node, store in context for this request only. The final black node says every log line, response and outgoing call carries it.](../images/openshift-correlation-ids/1796032582610-189378977.png)

*The middleware never replaces a good ID. It only fills the gap when the ID is missing or unsafe.*

---

## 5. Passing It On: HTTP Calls and Kafka

An ID that stops at the first service is only half useful. In Yuvan's system the payment flow crossed one HTTP call and one Kafka topic before the SMS went out.

![Path of one correlation ID in two rows. First row: the customer app sends POST /api/bills/pay; the OpenShift router adds X-Request-ID, highlighted in yellow; bill-api logs and echoes the ID. Second row: ledger-svc receives the same header and the same ID; the Kafka message carries the ID in message headers, highlighted in yellow; and the black final node, notify-worker, logs the same ID.](../images/openshift-correlation-ids/1796032581878-837261051.png)

*The same value crosses the router, an HTTP call and a Kafka topic without ever changing.*

| Hop | Where the ID goes | Common way it breaks |
|---|---|---|
| Router to pod | X-Request-ID request header | uniqueId not set, so the first app must create the ID |
| Service to service HTTP | Same header on the outgoing request | HTTP client built without the header |
| Kafka and AMQ Streams | A record header such as x-request-id | Producer sends only the payload |
| Batch jobs and CronJobs | Generate one ID per run and log it | Every line of the job has a blank ID |
| Third party APIs | Send it if the partner logs it, never secrets | Partner support cannot match your complaint |

For Kafka, the producer adds the ID as a record header, for example `headers=[("x-request-id", cid.encode())]` with the confluent-kafka client, and the consumer reads it back and sets its own context before logging anything. Headers keep the ID separate from business data.

---

## 6. Finding Every Log Line for One ID

Once every service prints the ID, the search is easy. For a quick look at one deployment, `oc logs` with a label selector reads all its pods at once.

```bash
oc logs -n payments -l app=bill-api --prefix --since=2h --max-log-requests=10 | grep '0A000E25:D0CE_0A00158C:01BB_6AFD63B8_0A41:00D3'
```

*--prefix shows which pod wrote each line. --max-log-requests raises the default limit of 5 pods read in parallel.*

```plaintext
[pod/bill-api-7d8c9b6f4-mz2lw/bill-api] {"time":"2026-11-18 08:37:12,161","level":"INFO","correlation_id":"0A000E25:D0CE_0A00158C:01BB_6AFD63B8_0A41:00D3","msg":"payment request received"}
[pod/bill-api-7d8c9b6f4-mz2lw/bill-api] {"time":"2026-11-18 08:37:12,203","level":"INFO","correlation_id":"0A000E25:D0CE_0A00158C:01BB_6AFD63B8_0A41:00D3","msg":"ledger replied 200"}
```

`oc logs` only reads logs still on the nodes, one namespace at a time. For a real incident use OpenShift Logging with LokiStack: in the web console go to **Observe** then **Logs** and run a LogQL query.

```plaintext
{log_type="application", kubernetes_namespace_name="payments"} |= "0A000E25:D0CE_0A00158C:01BB_6AFD63B8_0A41:00D3" | json
```

*LogQL: pick the stream with labels, filter lines containing the ID, then parse the JSON fields.*

For Yuvan's ticket this query returned nine lines from four services, in time order, in under two seconds. Keep the time range tight, and never turn the correlation ID into a Loki label: every request would create a new stream.

---

## 7. Yuvan's Fix, Start to Finish

1. **Agree on the name:** the team picks `X-Request-ID` for HTTP, `x-request-id` for Kafka headers and `correlation_id` as the JSON log field.
2. **Turn it on at the edge:** set `httpHeaders.uniqueId` and container access logs on the default IngressController.
3. **Add middleware:** `bill-api`, `ledger-svc` and the other HTTP services read, validate, store, log and echo the ID.
4. **Forward it:** every HTTP client sets the header, and the Kafka producer writes it into record headers.
5. **Read it in workers:** `notify-worker` sets its context from the record header before it logs anything.
6. **Show it to users:** the app's error screen shows the last request ID, and support pastes it into the Logs page.

A week later another ticket arrived with a screenshot showing the request ID. The search showed the ledger had debited the money and the Kafka message was written, but `notify-worker` failed to parse a bill number with a letter in it and dropped the message.

> 💡 **What changed**
> 
> The same kind of ticket that took three hours of timestamp guessing now took four minutes. Yuvan's team fixed the parser, replayed the 37 messages dropped that week, and every customer got their receipt.

---

## 8. Common Myths

**✅ Pros**

- Reality: a correlation ID is a header and a log field, and it works even with no tracing system at all.
- Reality: the router only adds IDs to traffic that comes through Routes; service to service calls need app code.
- Reality: the ID must be the same at every hop, or the search finds only fragments.
- Reality: IDs belong in log lines, not as Loki labels, because labels with unique values explode the stream count.

**❌ Cons**

- Myth: you need OpenTelemetry and a tracing backend before you can correlate logs.
- Myth: once the router adds X-Request-ID, every call in the cluster has one.
- Myth: each service should create its own fresh ID to be safe.
- Myth: making the ID a log label makes searches faster.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Generating a new ID in every service | One request shows up as five unrelated IDs | Reuse the incoming ID and only create one when it is missing |
| Trusting any header value | Attackers inject fake log lines or huge strings | Validate characters and length before using it |
| Logging the ID only in some lines | The search misses the line that explains the error | Add it through a logging filter or MDC, not by hand |
| Forgetting async hops | The trail stops at the Kafka topic | Write the ID into message headers and read it in consumers |
| Putting personal data in the ID | Phone numbers spread to every log and partner | Use random or router generated values only |

---

## 10. Interview Questions on This Topic

Correlation IDs come up in observability and microservices rounds, often as a debugging scenario.

| Question | What a strong answer includes |
|---|---|
| What is a correlation ID? | One ID per request, carried across services and messages, printed in every log line |
| How is it different from a trace ID? | A trace ID belongs to tracing with spans and timings; the trace ID can serve as the correlation ID |
| Where should the ID be created? | At the edge, such as the OpenShift router with uniqueId, with apps as a fallback |
| How does it survive a message queue? | Producer writes it in message headers, consumer restores it before logging |
| How do you search for it? | oc logs with a label selector for a quick look, LogQL in OpenShift Logging for real incidents |

#### A weak answer and a strong one

> A correlation ID is a unique ID we add to requests so we can find logs.

> It is one ID per request that every hop reuses and logs. On OpenShift I let the router add X-Request-ID with the IngressController uniqueId setting, and each service has middleware that validates it, keeps it in request context, logs it through a filter, returns it in the response and forwards it on HTTP calls and Kafka headers. Then one LogQL query shows the whole request. That turned a three hour hunt for a failed bill payment into a four minute search.

The strong answer covers where the ID is born, how it survives each hop and how it is searched, then ends with a real result.

---

## 11. Try This Today

You can do this for free on the Developer Sandbox for Red Hat OpenShift or on OpenShift Local. Neither lets you edit the IngressController, so the app creates the ID here.

- **Deploy:** run the Flask app from section 4 in a project with `oc new-app` or a simple Deployment, and expose it with `oc expose service`.
- **Call it:** send `curl -si -X POST -H 'Content-Type: application/json' -d '{}' https://<your-route>/api/bills/pay` and note the `X-Request-ID` response header. The call to `ledger-svc` will fail, which is fine for this exercise.
- **Pass your own:** send the same request with `-H 'X-Request-ID: test-12345678'` and confirm the response returns your value.
- **Search:** run `oc logs -l deployment=<name> --prefix | grep test-12345678` and check that every line for the request carries the ID.

---

## 12. Key Takeaways

- A correlation ID is one value per request that every service reuses, logs and forwards.
- On OpenShift, IngressController `spec.httpHeaders.uniqueId` makes the router add the ID, and `%ID` puts it in access logs.
- Apps still need middleware for calls inside the cluster: read, validate, store, log, echo and forward.
- Message queues carry the ID in record headers, and consumers restore it before logging.
- Search with `oc logs -l` for a quick look and LogQL in OpenShift Logging for real incidents, keeping the ID out of labels.
- Next up is **Troubleshooting production applications**, which puts logs, events, metrics and IDs together into a calm, step by step way to fix a failing app on OpenShift.
