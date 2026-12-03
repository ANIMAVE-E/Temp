# Knative Eventing

*OpenShift › Serverless*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-knative-eventing

Advik was a backend engineer at an online electronics retailer in Bengaluru, running on OpenShift. When a customer placed an order, the order API called five other services one after another over HTTP: invoice, SMS notification, loyalty points, warehouse picking and analytics. Each call took 40 to 120 ms on a normal day, and the order API waited for all of them before answering the customer.

On the first morning of the festive sale, the SMS provider slowed down and the SMS service started taking 4 seconds per call. The order API's p99 latency climbed past 6 seconds, the load balancer began timing out, and about 3,200 orders failed in 25 minutes. Nobody had lost money on SMS. They lost it because an SMS was blocking a payment confirmation. Two weeks later the data team asked to receive orders too, and that meant another code change and another release of the order API. Advik wanted the order API to announce "an order was created" once and let everyone else react on their own time. That is exactly what Knative Eventing is for.

![Map of this topic. In the centre is Knative Eventing. Around it are six parts: what Eventing is, events instead of calls. CloudEvents, the standard envelope. Event sources, Ping, Kafka and API server. Brokers and Triggers, filter and deliver. Retries and dead letters, Advik's sale day fix. And interview questions, what they really ask.](../images/openshift-knative-eventing/1796032005814-305178840.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Knative Eventing Is

> 💡 **In one line**
> 
> Knative Eventing is the part of Knative that lets producers publish events and consumers subscribe to them through Kubernetes resources like Brokers, Triggers and Sources, so services are loosely coupled and the platform handles routing, filtering, retries and dead letters.

With direct HTTP calls, the caller must know every consumer and wait for each one. With Eventing, the producer sends one event to a Broker and moves on. Consumers declare what they care about with Triggers. Adding a sixth consumer is a new Trigger, not a change to the producer.

Eventing is installed separately from Serving. On OpenShift you switch it on with a `KnativeEventing` resource in the `knative-eventing` namespace. Consumers are often Knative Services, which fits nicely: a consumer with no events can scale to zero. But any addressable target works, including a plain Kubernetes Service.

---

## 2. CloudEvents: The Standard Envelope

Every event in Knative is a **CloudEvent**, a CNCF specification for describing events the same way across systems. Over HTTP, the most common form is binary mode: the event attributes travel as headers that start with `ce-`, and the body is your data.

| Attribute | Required | Example | Purpose |
|---|---|---|---|
| specversion | Yes | 1.0 | Which version of the CloudEvents spec |
| id | Yes | 8f2c1a | Unique per event from one source; used to spot duplicates |
| source | Yes | /orders/api | Who produced the event |
| type | Yes | com.example.order.created | What happened; Triggers usually filter on this |
| datacontenttype | No | application/json | Format of the data |
| time | No | 2026-11-28T06:42:17Z | When it happened |

Here is the order API's event, sent by hand with curl from a pod inside the cluster. The URL is the Broker's address, which you will create in section 4.

```bash
curl -s -o /dev/null -w '%{http_code}\n' \
  -X POST http://broker-ingress.knative-eventing.svc.cluster.local/shop/default \
  -H 'Ce-Id: 8f2c1a' \
  -H 'Ce-Specversion: 1.0' \
  -H 'Ce-Type: com.example.order.created' \
  -H 'Ce-Source: /orders/api' \
  -H 'Content-Type: application/json' \
  -d '{"orderId":"ORD-48213","amount":1499}'
```

*`-w` prints only the HTTP status, so you see whether the Broker accepted the event.*

```plaintext
202
```

**202 Accepted** means the Broker took responsibility for the event. It does not mean any consumer has processed it yet. That is the whole point: the producer is free.

---

## 3. The Building Blocks

| Resource | API group | What it does |
|---|---|---|
| Source | sources.knative.dev | Turns something outside (a cron schedule, a Kafka topic, Kubernetes API events) into CloudEvents |
| Broker | eventing.knative.dev | An event hub in a namespace; receives events and hands them to matching Triggers |
| Trigger | eventing.knative.dev | A filter plus one subscriber; says which events from a Broker go where |
| Channel | messaging.knative.dev | A lower level pipe that copies every event to all its subscriptions |
| Subscription | messaging.knative.dev | Connects one Channel to one subscriber, with an optional reply target |
| Sink | any addressable | Where events are delivered: ksvc, Kubernetes Service, Broker or Channel |

![Broker and Trigger flow from top to bottom. Two producers, order-api posting order.created events and a PingSource firing every 15 minutes, both in white, send events to the Broker named default, in black, which receives every event. The Broker feeds three Triggers in yellow. Two Triggers filter on type order.created and one filters on type ping. The first sends events to the invoice Knative Service, the second to the sms-notify Knative Service, and the third to the stock-sync Knative Service.](../images/openshift-knative-eventing/1796032007734-270116879.png)

*Producers only know the Broker. Each Trigger picks the events one consumer needs.*

Most teams start with Brokers and Triggers, because filtering by attribute is what real systems need. Channels and Subscriptions are the building blocks underneath the default Broker, and you use them directly mainly for simple fan out where every subscriber wants every event.

---

## 4. Brokers and Triggers on OpenShift

First switch Eventing on, once per cluster.

```yaml
apiVersion: operator.knative.dev/v1beta1
kind: KnativeEventing
metadata:
  name: knative-eventing
  namespace: knative-eventing
```

*The OpenShift Serverless Operator installs the Eventing control plane when this resource appears.*

```bash
oc apply -f knative-eventing.yaml
oc get pods -n knative-eventing
```

On an OpenShift cluster with OpenShift Serverless the output looks like this; names and counts vary by version.

```plaintext
NAME                                   READY   STATUS    RESTARTS   AGE
eventing-controller-7c9b8d6f5c-9xk2p   2/2     Running   0          4m
eventing-webhook-6d8f7c9b5d-4hmzq      2/2     Running   0          4m
imc-controller-5f9c8b7d6c-tq7wn        2/2     Running   0          4m
imc-dispatcher-7b6d9c8f5d-x8vlm        2/2     Running   0          4m
mt-broker-controller-6c8d7f9b5-pk2rj   2/2     Running   0          4m
mt-broker-filter-5d9f8c7b6d-hw4ns      2/2     Running   0          4m
mt-broker-ingress-7f8c9d6b5c-r2mzt     2/2     Running   0          4m
```

The `mt-broker-ingress` pods receive events for every Broker in the cluster, and the `mt-broker-filter` pods evaluate Triggers and deliver. The `imc` pods run the InMemoryChannel that backs the default Broker.

#### Create a Broker and Triggers

```bash
kn broker create default -n shop
kn trigger create invoice-on-order -n shop --broker default \
  --filter type=com.example.order.created --sink ksvc:invoice
kn trigger create sms-on-order -n shop --broker default \
  --filter type=com.example.order.created --sink ksvc:sms-notify
kn trigger list -n shop
```

*`--filter` can be repeated; every filter must match. `--sink ksvc:NAME` points at a Knative Service.*

```plaintext
NAME               BROKER    SINK             AGE   CONDITIONS   READY   REASON
invoice-on-order   default   ksvc:invoice     21s   7 OK / 7     True
sms-on-order       default   ksvc:sms-notify  14s   7 OK / 7     True
```

The same Trigger in YAML, ready for Git:

```yaml
apiVersion: eventing.knative.dev/v1
kind: Trigger
metadata:
  name: invoice-on-order
  namespace: shop
spec:
  broker: default
  filter:
    attributes:
      type: com.example.order.created
  subscriber:
    ref:
      apiVersion: serving.knative.dev/v1
      kind: Service
      name: invoice
```

*Attribute filters are exact matches. Newer upstream Knative releases also offer a `filters` field with prefix, suffix and SQL like expressions.*

> **Note**
> 
> The default Broker class uses InMemoryChannel, which keeps events in memory. If a dispatcher pod restarts, events in flight can be lost. For production on OpenShift, use the Knative Broker for Apache Kafka, enabled through the KnativeKafka resource, so events are stored in Kafka topics.

---

## 5. Event Sources

Producers do not have to be your own code. Sources bring outside events in.

- **PingSource:** sends a fixed event on a cron schedule. A clean replacement for small CronJobs that only need to poke a service.
- **ApiServerSource:** turns Kubernetes API events, such as pods being created or deleted, into CloudEvents.
- **KafkaSource:** reads messages from Kafka topics, for example from AMQ Streams on OpenShift, and sends them as CloudEvents.
- **SinkBinding:** injects the sink URL into your own Deployment or Job as the `K_SINK` environment variable, so your code knows where to post events.
- **ContainerSource:** runs your own container image that produces events and posts them to `K_SINK`.

```yaml
apiVersion: sources.knative.dev/v1
kind: PingSource
metadata:
  name: stock-sync
  namespace: shop
spec:
  schedule: "*/15 * * * *"
  contentType: application/json
  data: '{"job":"stock-sync"}'
  sink:
    ref:
      apiVersion: eventing.knative.dev/v1
      kind: Broker
      name: default
```

*Every 15 minutes this sends an event of type `dev.knative.sources.ping` to the Broker, where a Trigger can route it.*

To see what events really look like, point a Trigger at the Knative sample `event_display` service and read its logs. For the order event sent earlier the log looks like this; IDs and times will differ.

```plaintext
☁️  cloudevents.Event
Context Attributes,
  specversion: 1.0
  type: com.example.order.created
  source: /orders/api
  id: 8f2c1a
  datacontenttype: application/json
Extensions,
  knativearrivaltime: 2026-11-28T06:42:17.351Z
Data,
  {
    "orderId": "ORD-48213",
    "amount": 1499
  }
```

---

## 6. Retries and Dead Letters

Events are only useful if failures are handled. Each Trigger, Broker or Subscription can carry a `delivery` block.

```yaml
apiVersion: eventing.knative.dev/v1
kind: Trigger
metadata:
  name: sms-on-order
  namespace: shop
spec:
  broker: default
  filter:
    attributes:
      type: com.example.order.created
  subscriber:
    ref:
      apiVersion: serving.knative.dev/v1
      kind: Service
      name: sms-notify
  delivery:
    retry: 5
    backoffPolicy: exponential
    backoffDelay: PT0.5S
    deadLetterSink:
      ref:
        apiVersion: serving.knative.dev/v1
        kind: Service
        name: failed-events
```

*`backoffDelay` is an ISO 8601 duration. With exponential backoff the waits are 0.5s, 1s, 2s, 4s and 8s.*

![Delivery flow from top to bottom. The Broker filter sends an event to the subscriber. A decision checks whether the response is 2xx within the timeout. If yes, the event is delivered, shown in black. If no, it retries with backoff, in yellow, waiting 0.5s, 1s, 2s, 4s and 8s. A second decision asks whether it is still failing after 5 retries. If no, it is delivered. If yes, it goes to the dead letter sink, the failed-events service, in yellow.](../images/openshift-knative-eventing/1796032009418-780853128.png)

*A slow or failing consumer gets retries, and anything still failing is parked, not lost.*

When an event lands in the dead letter sink, Knative adds extension attributes such as `knativeerrorcode` and `knativeerrordest`, so the failed-events service can record what failed and where. Because retries can deliver the same event twice, consumers should use the CloudEvent `id` to skip duplicates.

---

## 7. Advik's Sale Day, Handled Properly

1. **Publish, do not call:** the order API saves the order, posts one `com.example.order.created` event to the Broker and answers the customer. Its p99 dropped from about 300 ms to 85 ms.
2. **One Trigger per consumer:** invoice, SMS, loyalty, warehouse and analytics each got their own Trigger filtering on that type.
3. **Durable broker:** the team enabled the Kafka backed Broker, so a restarted pod never loses orders in flight.
4. **Retries and dead letters:** every Trigger got `retry: 5`, exponential backoff and the failed-events dead letter sink.
5. **Idempotent consumers:** each consumer stores processed event ids and skips repeats.
6. **New consumer, zero release:** the data team's request became one new Trigger in Git, with no change to the order API.

At the next sale the SMS provider slowed down again. SMS messages arrived up to two minutes late and 140 events landed in the dead letter sink for a replay. Not a single order failed.

> 💡 **What changed**
> 
> The SMS service was just as slow as before. What changed was that slowness in one consumer no longer travelled back to the customer. The Broker absorbed it, retries smoothed it, and the dead letter sink kept the few failures safe for later.

---

## 8. Common Myths

**✅ Pros**

- Reality: a 202 from the Broker means accepted; processing happens later and can fail, so plan for retries.
- Reality: retries mean a consumer can see the same event twice, so consumers must be idempotent.
- Reality: the default InMemoryChannel suits learning; production needs a durable Kafka backed Broker.
- Reality: consumers can be plain Kubernetes Services too, not only Knative Services.

**❌ Cons**

- Myth: once the Broker returns 202, the event is fully processed.
- Myth: Knative guarantees every event is delivered exactly once.
- Myth: the default Broker is durable enough for payments and orders.
- Myth: Eventing only works if every consumer runs on Knative Serving.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using InMemoryChannel in production | Events in flight are lost when a dispatcher pod restarts | Use the Kafka backed Broker on OpenShift |
| No deadLetterSink | After the last retry the event is dropped and nobody knows | Always set a dead letter sink and alert on it |
| Vague event types like update | Triggers cannot tell events apart | Use reverse DNS types such as com.example.order.created |
| Non idempotent consumers | A retry sends two SMS messages or double counts points | Track processed CloudEvent ids |
| Doing slow work before replying | Delivery times out and triggers needless retries | Keep handlers fast, or raise the delivery timeout |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What problem does Knative Eventing solve? | Loose coupling; producers publish once, consumers subscribe with Triggers |
| Broker and Trigger versus Channel and Subscription? | Broker filters by attributes per Trigger; Channel fans out every event to all subscribers |
| What is a CloudEvent? | CNCF spec; required id, source, specversion, type; ce- headers in binary mode |
| How are failures handled? | delivery block with retry, backoffPolicy, backoffDelay and deadLetterSink |
| Which Broker for production on OpenShift? | Kafka backed Broker via KnativeKafka, not InMemoryChannel |

#### A weak answer and a strong one

> Knative Eventing is used for event driven architecture. Services send events and other services receive them.

> Eventing decouples producers from consumers. Our order API posts one CloudEvent of type com.example.order.created to a Broker and returns. Each consumer has a Trigger that filters on that type. Delivery has five exponential retries and a dead letter sink, consumers deduplicate on the event id, and we run the Kafka backed Broker because the in memory one can lose events. A slow SMS provider no longer fails orders.

The strong answer covers the flow, the failure path and the durability choice, then ties it to a measurable result. Interviewers usually probe exactly those three areas.

---

## 11. Try This Today

Use the free `kn quickstart kind` cluster, which already includes Eventing, and spend about 30 minutes.

- **Consumer:** deploy the sample display service: `kn service create event-display --image gcr.io/knative-releases/knative.dev/eventing/cmd/event_display`.
- **Broker and Trigger:** `kn broker create default`, then `kn trigger create all --broker default --sink ksvc:event-display`.
- **Source:** `kn source ping create heartbeat --schedule "*/1 * * * *" --data '{"msg":"hi"}' --sink broker:default`.
- **Watch:** `kubectl logs -l serving.knative.dev/service=event-display -c user-container -f` and read one event every minute. Then add a filter on `type=dev.knative.sources.ping` and see it still arrive.

---

## 12. Key Takeaways

- Knative Eventing decouples producers and consumers: publish once to a Broker, subscribe with Triggers.
- Every event is a CloudEvent with id, source, specversion and type; Triggers usually filter on type.
- Sources such as PingSource, KafkaSource and ApiServerSource bring outside events into the cluster.
- Set retry, backoff and a deadLetterSink on every Trigger, and make consumers idempotent.
- The default in memory Broker is for learning; use the Kafka backed Broker in production on OpenShift.
- Next up is **Services**, which goes deeper into the Knative Service resource: its spec, URLs, private services and how it ties Serving together.
