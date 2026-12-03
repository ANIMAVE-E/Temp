# Events

*OpenShift › Serverless*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-events

Vanya was a platform engineer at an insurance tech company in Gurugram. Four teams, policy, claims, payments and KYC, all sent JSON messages to the notification service over HTTP. Each team had invented its own envelope. Policy used `eventName`, claims used `event_type`, payments used `kind`, and nobody sent a stable ID. The notification service carried four parsers and a growing list of special cases.

One Tuesday the payments team renamed `txnId` to `transactionId`. The notification parser could no longer spot repeats, a network blip triggered a retry storm, and 2,600 customers got the same "payment received" SMS three or four times. It took Vanya three hours to find the cause, and the SMS bill for the day was ₹41,000 higher than normal.

The real problem was not one rename. It was that every message looked different. Knative Eventing in OpenShift Serverless fixes this by making every event the same shape: a **CloudEvent**.

![Map of this topic. A black header node reads Events and points to six parts. What a CloudEvent is, one standard envelope. Not oc get events, two different things. Attributes and HTTP, binary or structured. The event flow, broker, trigger and subscriber. Delivery and retries, at least once with dead letters. Interview questions, what they really ask.](../images/openshift-events/1796031883033-625767877.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Event Is in Knative

> 💡 **In one line**
> 
> In Knative Eventing an event is a CloudEvent: a small record that something happened, wrapped in a standard envelope with an id, a source, a type and a spec version, so any producer can talk to any consumer without custom parsing.

**CloudEvents** is a CNCF specification, graduated in 2024, that defines how to describe event data in a common way. Knative Eventing, which ships in OpenShift Serverless, sends and receives only CloudEvents. Sources produce them, brokers store and route them, and your services receive them as ordinary HTTP POST requests.

An event is written in the past tense: a payment was received, a policy was issued, a claim was approved. It does not tell anyone what to do. Consumers decide for themselves whether to react.

---

## 2. Kubernetes Events Are Something Else

Beginners often mix these up because both are called events. They have almost nothing in common.

|  | Kubernetes events (oc get events) | CloudEvents in Knative |
|---|---|---|
| Who creates them | Cluster components like the scheduler and kubelet | Your apps and event sources |
| What they describe | Things happening to cluster objects: Scheduled, Pulled, BackOff | Business or system facts: payment received, file uploaded |
| Where they live | Stored briefly in the cluster API, then expire | Sent over HTTP to brokers and subscribers |
| Who reads them | Humans and tools debugging the cluster | Other services that react to them |
| Format | Event objects in the core API | CloudEvents envelope, version 1.0 |

Kubernetes events can be turned into CloudEvents by the ApiServerSource, which you will meet in the next topic. Otherwise, keep them separate in your head.

---

## 3. The Attributes of a CloudEvent

Four attributes are required by the spec. The rest are optional, and you can add your own extensions.

| Attribute | Required | Example | Purpose |
|---|---|---|---|
| specversion | Yes | 1.0 | Which CloudEvents version this is |
| id | Yes | 9b1c6e42-5f0a-4d8e-a3b7-2c41e0d9f115 | Unique per event from a given source |
| source | Yes | /payments/upi | Where the event came from, a URI reference |
| type | Yes | com.example.payment.received | What happened; used for routing and filtering |
| subject | No | POL-88213 | The thing the event is about |
| time | No | 2026-11-30T09:42:17Z | When it happened, RFC 3339 |
| datacontenttype | No | application/json | Format of the data payload |
| dataschema | No | a URI to a JSON Schema | Where the shape of data is described |

The pair `source` plus `id` identifies an event. If a consumer sees the same pair twice, it is the same event delivered twice. That one rule would have stopped Vanya's duplicate SMS storm.

Here is the full event in **structured** form, the whole envelope as one JSON document:

```json
{
  "specversion": "1.0",
  "id": "9b1c6e42-5f0a-4d8e-a3b7-2c41e0d9f115",
  "source": "/payments/upi",
  "type": "com.example.payment.received",
  "subject": "POL-88213",
  "time": "2026-11-30T09:42:17Z",
  "datacontenttype": "application/json",
  "data": {
    "policyNumber": "POL-88213",
    "amount": 12450,
    "currency": "INR"
  }
}
```

*Use a reverse domain name in type so teams never collide. Extension names must be lowercase letters and digits only.*

---

## 4. How Events Travel Over HTTP

CloudEvents defines two HTTP content modes. Knative accepts both.

- **Binary mode:** attributes go in headers prefixed with `ce-`, and the body is just the data. The Content-Type header is the data's type. This is the most common mode inside Knative.
- **Structured mode:** the whole event, attributes and data, is the body, sent with `Content-Type: application/cloudevents+json`.

To try it, create a broker, then send an event from a throwaway pod inside the cluster, because the broker ingress is not exposed outside.

```bash
kn broker create default -n policy
oc get broker -n policy
```

```plaintext
Broker 'default' successfully created in namespace 'policy'.
NAME      URL                                                                       AGE   READY   REASON
default   http://broker-ingress.knative-eventing.svc.cluster.local/policy/default   9s    True
```

```bash
oc run cetest -n policy --rm -it --restart=Never --image=docker.io/curlimages/curl:8.10.1 -- \
  curl -si http://broker-ingress.knative-eventing.svc.cluster.local/policy/default \
  -X POST \
  -H "Ce-Specversion: 1.0" \
  -H "Ce-Id: 9b1c6e42-5f0a-4d8e-a3b7-2c41e0d9f115" \
  -H "Ce-Source: /payments/upi" \
  -H "Ce-Type: com.example.payment.received" \
  -H "Ce-Subject: POL-88213" \
  -H "Content-Type: application/json" \
  -d '{"policyNumber":"POL-88213","amount":12450,"currency":"INR"}'
```

*The same event in binary mode. Header names are case insensitive.*

On an OpenShift 4.20 cluster with OpenShift Serverless the reply looks like this; the date will differ.

```plaintext
HTTP/1.1 202 Accepted
Date: Mon, 30 Nov 2026 09:42:17 GMT
Content-Length: 0

pod "cetest" deleted
```

**202 Accepted** means the broker took the event. It does not mean any subscriber has processed it yet. If you forget a required header such as `Ce-Id`, the broker rejects the request with a 400 error.

---

## 5. The Event Flow in OpenShift Serverless

![Two rows. Top row: a producer POSTs a CloudEvent, the broker accepts it with 202, highlighted in yellow, and a trigger filters on type, also yellow. An arrow goes down to the bottom row. Bottom row: the subscriber, a Knative Service, receives it, replies 2xx because the event is handled, and the event is delivered so the broker moves on, shown in black.](../images/openshift-events/1796031884649-865576365.png)

*Producers only know the broker. Triggers decide who gets what.*

The **Broker** is the hub. A **Trigger** says "send events matching this filter to that subscriber". A subscriber is anything addressable, usually a Knative Service, which means it also scales to zero when no events arrive. The next topics cover sources, brokers and triggers in depth; here is enough to see an event arrive.

```bash
kn service create event-display -n policy \
  --image gcr.io/knative-releases/knative.dev/eventing/cmd/event_display
kn trigger create notify-payments -n policy \
  --broker default \
  --filter type=com.example.payment.received \
  --sink ksvc:event-display
```

*event_display is a small sample service from the Knative project that prints every CloudEvent it receives.*

Send the curl event again, then read the logs. Knative names the app container `user-container` when you do not name it.

```bash
oc logs -n policy -l serving.knative.dev/service=event-display -c user-container --tail=20
```

```plaintext
☁️  cloudevents.Event
Context Attributes,
  specversion: 1.0
  type: com.example.payment.received
  source: /payments/upi
  subject: POL-88213
  id: 9b1c6e42-5f0a-4d8e-a3b7-2c41e0d9f115
  datacontenttype: application/json
Extensions,
  knativearrivaltime: 2026-11-30T09:42:17.381Z
Data,
  {
    "policyNumber": "POL-88213",
    "amount": 12450,
    "currency": "INR"
  }
```

The broker added an extension, `knativearrivaltime`, recording when the event reached it. Everything else is exactly what the producer sent.

---

## 6. Delivery, Retries and Dead Letters

Knative delivers events **at least once**. If the subscriber does not return a 2xx response, the broker retries according to the delivery settings, and finally sends the event to a dead letter sink if one is set.

![Delivery flow from top to bottom. The broker sends the event as an HTTP POST to the subscriber. A yellow response check asks whether a 2xx came back within the timeout. If yes, the event is delivered and done for this trigger, shown in black. If no, it retries with backoff at 0.5, 1, 2, 4 and 8 seconds. If it is still failing, the event goes to the dead letter sink and is kept for review, shown in black.](../images/openshift-events/1796031886160-720106932.png)

*Retries handle short outages. The dead letter sink catches what retries cannot.*

```yaml
apiVersion: eventing.knative.dev/v1
kind: Trigger
metadata:
  name: notify-payments
  namespace: policy
spec:
  broker: default
  filter:
    attributes:
      type: com.example.payment.received
  subscriber:
    ref:
      apiVersion: serving.knative.dev/v1
      kind: Service
      name: notifications
  delivery:
    retry: 5
    backoffPolicy: exponential
    backoffDelay: PT0.5S
    deadLetterSink:
      ref:
        apiVersion: serving.knative.dev/v1
        kind: Service
        name: payments-dlq
```

*backoffDelay is an ISO 8601 duration. With exponential backoff the waits double: 0.5, 1, 2, 4 and 8 seconds.*

Events that land in the dead letter sink carry extra extensions such as `knativeerrorcode` and `knativeerrordest`, so you can see which subscriber failed and with what status.

At least once means duplicates will happen. The consumer must be **idempotent**. This is the check Vanya added to the notification service:

```python
from flask import Flask, request
import redis

app = Flask(__name__)
seen = redis.Redis(host="redis", port=6379)


@app.post("/")
def handle():
    key = f"ce:{request.headers['ce-source']}:{request.headers['ce-id']}"
    if not seen.set(key, 1, nx=True, ex=86400):
        return "", 200
    payment = request.get_json()
    send_sms(payment["policyNumber"], payment["amount"])
    return "", 202


def send_sms(policy_number, amount):
    print(f"SMS for {policy_number}: received Rs {amount}")
```

*SET with nx only succeeds the first time a key is written, so a repeat source and id pair is acknowledged but not processed again.*

> **Note**
> 
> The default broker in OpenShift Serverless is backed by an in memory channel, which is fine for learning but can lose events if its pods restart. Production setups use the Knative broker for Apache Kafka. Also, do not assume events arrive in order unless your broker is configured for ordered delivery.

---

## 7. Vanya's Notifications, Replayed Properly

1. **Agree on types:** each team registered names like `com.example.payment.received` and `com.example.claim.approved`.
2. **Set sources:** each producer used a fixed source such as `/payments/upi` and a UUID for every id.
3. **Publish to the broker:** producers POST to one broker URL and stop calling the notification service directly.
4. **One trigger per type:** the notification service gets only the types it cares about.
5. **Retries and a dead letter sink:** 5 retries with exponential backoff, then `payments-dlq`.
6. **Deduplicate:** the consumer skips any source and id pair it has already handled.

Two months later the payments team changed their data fields again. Nothing broke, because routing and deduplication only used envelope attributes, never the payload. During a 20 minute SMS provider outage, 1,140 events retried, 37 landed in the dead letter sink and were replayed by hand, and not one customer got a duplicate message.

> 💡 **What changed**
> 
> The services did not get smarter. The envelope got standard. Once every event carried the same id, source and type, filtering, retrying and deduplicating became platform features instead of custom code in every team.

---

## 8. Common Myths

**✅ Pros**

- Reality: CloudEvents are plain HTTP requests with a standard set of headers or a JSON envelope.
- Reality: 202 from the broker only means accepted; delivery happens later.
- Reality: at least once delivery means consumers must handle duplicates.
- Reality: Kubernetes events and CloudEvents are separate things with separate uses.

**❌ Cons**

- Myth: CloudEvents need a special client library or protocol.
- Myth: a 202 from the broker means the subscriber processed the event.
- Myth: Knative guarantees each event arrives exactly once.
- Myth: oc get events shows your Knative events.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Generating a new id on every retry | Consumers cannot spot duplicates | Create the id once and reuse it on every resend |
| Vague types like update or event | Triggers cannot filter usefully | Use reverse domain types such as com.example.payment.received |
| Filtering on payload fields | A renamed field silently breaks routing | Filter on envelope attributes like type and source |
| No dead letter sink | Failed events vanish after retries | Set deadLetterSink in the delivery spec |
| Using the in memory broker in production | Events lost when pods restart | Use the Kafka backed broker for real workloads |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a CloudEvent? | CNCF spec, required id, source, specversion and type, optional data and extensions |
| Binary versus structured mode? | ce- headers with the data as body, versus the whole event as application/cloudevents+json |
| How do you avoid processing an event twice? | At least once delivery, idempotent consumer keyed on source plus id |
| What happens when a subscriber is down? | Retries with backoff from the delivery spec, then the dead letter sink |
| Kubernetes events versus CloudEvents? | Cluster object history versus application facts sent over HTTP |

#### A weak answer and a strong one

> Events are messages that one service sends to another, and Knative passes them along.

> In Knative every event is a CloudEvent with id, source, type and specversion. Producers POST to a broker, usually in binary mode with ce- headers, and get 202. Triggers filter on attributes like type and deliver to subscribers at least once, with retries and a dead letter sink. Because duplicates are possible, consumers deduplicate on source plus id. That is how we stopped a duplicate SMS problem that cost us ₹41,000 in a day.

The strong answer names the attributes, the delivery guarantee and the practical consequence.

---

## 11. Try This Today

Use the Developer Sandbox for Red Hat OpenShift if Serverless is enabled there, or run `kn quickstart kind` on your laptop, which installs Knative Eventing and creates an example broker.

- **Create:** a broker and the `event-display` service with a trigger, using the commands above in your own namespace.
- **Send:** one event in binary mode with the curl pod, then the same event in structured mode with `Content-Type: application/cloudevents+json`.
- **Compare:** the event_display logs for both; they should look identical.
- **Break it:** remove the `Ce-Id` header and note the status code, then send the same id twice and see both arrive.

---

## 12. Key Takeaways

- Knative Eventing moves only CloudEvents, a standard envelope defined by the CNCF.
- id, source, specversion and type are required, and source plus id identifies an event.
- Binary mode uses ce- headers; structured mode puts the whole event in a JSON body.
- A 202 from the broker means accepted; triggers deliver at least once with retries and a dead letter sink.
- Consumers must be idempotent, and Kubernetes events are a different thing entirely.
- Next up is **Event sources**, which shows how PingSource, ApiServerSource, KafkaSource and SinkBinding produce CloudEvents for you.
