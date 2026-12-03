# Event brokers

*OpenShift › Serverless*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-event-brokers

Charvi was a backend engineer at an online handicrafts marketplace in Jaipur. The checkout service produced an `order created` event for every purchase, and four services needed it: invoicing, inventory, loyalty points and order emails. In the first version, checkout called each of them in turn over HTTP. Every time a team wanted the event, someone had to change checkout, test it and redeploy it during a quiet window.

So the team moved to OpenShift Serverless and created a Knative broker with the default settings. For three months it worked well. Then, on the first evening of the Diwali sale, with about 9,000 orders an hour coming in, a node was drained for patching. The pod holding the broker's in memory channel restarted, and roughly 2,300 order events vanished. Customers wrote in asking where their loyalty points were. Charvi spent the next two days rebuilding points from the database by hand and promised the team it would never happen again.

![Map of this topic. A black header node reads Event brokers and points to six parts. What a broker is, one hub for many consumers. Why not wire directly, the tangle problem. Create and test, with kn, YAML and curl. Broker classes, channel based or Kafka. Retries and dead letters, so there is no silent loss. And interview questions, what they really ask.](../images/openshift-event-brokers/1796031811893-656421279.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Broker Is

> 💡 **In one line**
> 
> A broker is a Knative Eventing object that acts as a central hub: producers send CloudEvents to its single address, it stores them, and it delivers each event to every subscriber whose trigger filter matches.

In OpenShift Serverless a broker is a custom resource of kind `Broker` in the `eventing.knative.dev/v1` API. Once it is ready, it gets an HTTP address. Anything that can make an HTTP POST, whether an event source, a Knative service or a plain pod, can send events to that address.

Producers do not know who is listening, and consumers do not know who produced the event. That is the whole point. Consumers say what they want through **triggers**, small objects that connect a broker to a subscriber with a filter. Triggers get their own topic next; in this one we focus on the broker itself.

> A broker is a post office for events. Senders drop letters at one counter, and the post office worries about who gets a copy.

---

## 2. Why Not Wire Sources Directly

In the previous topic, each source had one sink. That is fine for one consumer. It breaks down quickly as the number of producers and consumers grows.

|  | Direct wiring | Through a broker |
|---|---|---|
| Adding a consumer | Change and redeploy the producer | Create one trigger, no producer change |
| Connections for 3 producers and 4 consumers | Up to 12 links to manage | 3 links in, 4 triggers out |
| Retries when a consumer fails | Each producer writes its own retry code | Set once on the broker or trigger |
| Filtering by event type | Every consumer filters in its own code | The trigger filter does it before delivery |
| A slow consumer | Can hold up the producer | Producer gets 202 and moves on |

For Charvi, the key line was the first one. After the broker, the analytics team could start receiving order events with a single trigger, and checkout was never touched.

---

## 3. How a Broker Works Inside

A broker has two halves. The **ingress** accepts events and stores them. The **dispatcher** (also called the filter) reads stored events and pushes them to matching subscribers.

![Inside a broker, from top to bottom. Producers, meaning sources and apps, POST events. The broker ingress, in yellow, accepts each event and replies 202. Events go into event storage, a Kafka topic or a channel. The dispatcher, in yellow, checks each trigger filter. Matching events reach the subscribers, shown in black: invoice, stock, points and email.](../images/openshift-event-brokers/1796031813408-394003649.png)

*The producer is done once the ingress replies 202. Delivery to consumers happens after that.*

- **Ingress:** a shared deployment in the `knative-eventing` namespace. It validates the CloudEvent and returns `202 Accepted` once the event is stored.
- **Storage:** where events wait. This is the part that decides whether events survive a pod restart.
- **Dispatcher:** evaluates every trigger on the broker and sends a copy of the event to each match, with retries.

Notice that the 202 means *stored*, not *processed*. The producer never waits for invoicing or emails to finish. This is why a slow consumer cannot slow down checkout.

---

## 4. Creating and Testing a Broker

The quickest way to create a broker is the `kn` CLI. The outputs below are from an OpenShift 4.18 cluster with OpenShift Serverless; names and ages will differ on yours.

```bash
kn broker create default -n shop
oc get broker -n shop
```

*With no class given, the cluster default class is used.*

```plaintext
Broker 'default' successfully created in namespace 'shop'.

NAME      URL                                                                    AGE   READY   REASON
default   http://broker-ingress.knative-eventing.svc.cluster.local/shop/default   12s   True
```

The same broker as YAML, which is what you keep in Git:

```yaml
apiVersion: eventing.knative.dev/v1
kind: Broker
metadata:
  name: default
  namespace: shop
```

You can also ask Eventing to create a broker named `default` in a namespace by labelling it with `eventing.knative.dev/injection=enabled`. It is handy for labs, but an explicit YAML file in Git is easier to review.

#### Send a test event

A broker only accepts CloudEvents. In binary mode, the attributes go in `Ce-` headers and the data goes in the body. This one time pod runs curl inside the cluster, because the broker address is internal.

```bash
oc run curl --rm -i --restart=Never -n shop --image=curlimages/curl -- \
  -s -o /dev/null -w "%{http_code}\n" -X POST \
  http://broker-ingress.knative-eventing.svc.cluster.local/shop/default \
  -H "Ce-Id: A1001" \
  -H "Ce-Specversion: 1.0" \
  -H "Ce-Type: shop.order.created" \
  -H "Ce-Source: /checkout" \
  -H "Content-Type: application/json" \
  -d '{"orderId": "A1001", "amount": 1499}'
```

*The URL is the one `oc get broker` printed: the shared ingress, then the namespace, then the broker name.*

```plaintext
202
pod "curl" deleted
```

A `202` means the broker stored the event. A `400` usually means a missing `Ce-` header, and a `404` means the namespace or broker name in the URL is wrong. A broker with no triggers accepts events and delivers them to nobody, so add a trigger to an `event_display` service while testing:

```bash
kn trigger create log-all --broker default --sink ksvc:event-display -n shop
```

---

## 5. Broker Classes: Channel Based or Kafka

The broker **class** decides how events are stored. You pick it with the `eventing.knative.dev/broker.class` annotation. OpenShift Serverless supports two classes.

|  | MTChannelBasedBroker | Kafka |
|---|---|---|
| Storage | A channel, InMemoryChannel by default | A Kafka topic per broker |
| Survives a pod restart | Not with InMemoryChannel | Yes, events are on Kafka disks |
| Setup effort | None, works out of the box | Needs a Kafka cluster and KnativeKafka |
| Ordering option | No | Ordered delivery per partition on triggers |
| Good for | Labs, demos, development | Production traffic |

This table explains Charvi's Diwali problem exactly. The default class was channel based, and the default channel was `InMemoryChannel`, which keeps events in the memory of a dispatcher pod. When that pod restarted, everything still waiting in memory was gone.

#### Turning on the Kafka broker

A cluster admin enables the Kafka broker in the same `KnativeKafka` resource used for KafkaSource, and gives it default topic settings.

```yaml
apiVersion: operator.serverless.openshift.io/v1alpha1
kind: KnativeKafka
metadata:
  name: knative-kafka
  namespace: knative-eventing
spec:
  broker:
    enabled: true
    defaultConfig:
      bootstrapServers: shop-kafka-bootstrap.kafka.svc:9092
      numPartitions: 10
      replicationFactor: 3
  source:
    enabled: true
```

*Replication factor 3 means each event is copied to three Kafka brokers, so losing one node loses nothing.*

The operator turns these defaults into the `kafka-broker-config` ConfigMap in `knative-eventing`. You can also write your own ConfigMap in your namespace when one broker needs more partitions.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: kafka-broker-config
  namespace: knative-eventing
data:
  default.topic.partitions: "10"
  default.topic.replication.factor: "3"
  bootstrap.servers: "shop-kafka-bootstrap.kafka.svc:9092"
```

For each Kafka broker, Knative creates a topic named `knative-broker-<namespace>-<broker>`, so the `orders` broker in `shop` writes to `knative-broker-shop-orders`.

---

## 6. Retries and Dead Letter Sinks

Storage protects events that have not been sent yet. Delivery settings protect events that a consumer fails to handle. Here is the production broker Charvi wrote:

```yaml
apiVersion: eventing.knative.dev/v1
kind: Broker
metadata:
  name: orders
  namespace: shop
  annotations:
    eventing.knative.dev/broker.class: Kafka
spec:
  config:
    apiVersion: v1
    kind: ConfigMap
    name: kafka-broker-config
    namespace: knative-eventing
  delivery:
    retry: 5
    backoffPolicy: exponential
    backoffDelay: PT0.5S
    deadLetterSink:
      ref:
        apiVersion: serving.knative.dev/v1
        kind: Service
        name: order-dlq
```

*`backoffDelay` uses ISO 8601 duration format. `PT0.5S` is half a second.*

![Delivery with retries, from top to bottom. The dispatcher POSTs the event to a subscriber. The subscriber replies, and a 2xx status means delivered. On a 5xx or a timeout, the event goes to retry with backoff, highlighted in yellow, waiting 0.5, 1, 2, 4 and 8 seconds. If it is still failing, the event goes to the dead letter sink, shown in black, where it is kept for later.](../images/openshift-event-brokers/1796031814482-632360032.png)

*Five retries with exponential backoff take about 15 seconds before an event goes to the dead letter sink.*

- **retry:** how many extra attempts after the first failure.
- **backoffPolicy:** `exponential` doubles the wait each time; `linear` grows it by the same step.
- **deadLetterSink:** where an event goes after the last retry fails. Without one, it is dropped.

The `order-dlq` service is a small Knative service that writes failed events into a database table with the reason. Settings on the broker apply to all its triggers, and a trigger can override them for one subscriber.

> **Note**
> 
> A dead letter sink is only useful if someone looks at it. Charvi added an alert that fires when more than 20 events land in the table in an hour.

---

## 7. Charvi's Broker, Rebuilt

Charvi moved the shop to the new broker over a weekend, a month before the next big sale.

1. **Ask the platform team** to enable the Kafka broker in KnativeKafka, with replication factor 3 on the existing Kafka cluster.
2. **Create the `orders` broker** with the Kafka class, five retries and the `order-dlq` dead letter sink.
3. **Recreate the four triggers** on the new broker and send test events with curl until each consumer logged them.
4. **Point checkout at the new URL** by switching its SinkBinding from the old broker to `orders`.
5. **Run a failure drill**: drain the node running the broker pods in the middle of a load test.
6. **Delete the old broker** once the old in memory channel had stayed idle for a full day.

In the drill, Charvi pushed 50,000 test orders and drained a node halfway through. Every one of the 50,000 events reached all four consumers. During the actual sale, the loyalty service crashed for six minutes after a bad deploy; its events were retried, 14 ended up in the dead letter table, and Charvi replayed them with a script the same evening. No customer asked about missing points.

> 💡 **What changed**
> 
> The broker API did not change at all. Producers still POST to a URL and triggers still pick events. What changed was where events live while they wait, and what happens when a consumer says no.

---

## 8. Common Myths

**✅ Pros**

- Reality: a 202 from the broker means the event is stored, not that any consumer has handled it.
- Reality: the default InMemoryChannel is for development; production needs Kafka or a durable channel.
- Reality: one broker can serve many unrelated consumers through separate triggers.
- Reality: without a dead letter sink, an event that fails every retry is dropped.

**❌ Cons**

- Myth: when the broker returns 202, the order has been processed.
- Myth: every Knative broker is durable by default.
- Myth: each consumer needs its own broker.
- Myth: retries alone guarantee no event is ever lost.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running production on InMemoryChannel | Events vanish when a dispatcher pod restarts | Use the Kafka broker class with replication |
| No dead letter sink | Failed events disappear without a trace | Set deadLetterSink and alert on it |
| Testing without any trigger | Events return 202 and then go nowhere | Add a trigger to event_display while testing |
| Missing Ce- headers in curl tests | The broker replies 400 and nothing is stored | Send Ce-Id, Ce-Specversion, Ce-Type and Ce-Source |
| Replication factor 1 on the broker topic | Losing one Kafka node loses events | Use replication factor 3 in production |

---

## 10. Interview Questions on This Topic

Brokers come up in interviews for platform and OpenShift roles once you mention event driven systems on your resume.

| Question | What a strong answer includes |
|---|---|
| What is a Knative broker? | A hub with one address that stores CloudEvents and delivers them to matching triggers |
| Broker vs channel? | A channel fans out everything; a broker adds trigger filters on top |
| Which broker classes exist on OpenShift? | MTChannelBasedBroker and Kafka, and why Kafka for production |
| What does 202 from a broker mean? | Stored by the broker, not processed by consumers |
| How do you avoid losing events? | Durable storage, retries with backoff, a dead letter sink that someone watches |

#### A weak answer and a strong one

> A broker receives events and sends them to services. We used the default one.

> A broker is a Knative hub with one ingress URL. Producers POST CloudEvents and get a 202 once the event is stored; the dispatcher then delivers it to every trigger whose filter matches. We first ran the default MTChannelBasedBroker on InMemoryChannel and lost about 2,300 events when a pod restarted during a sale. We moved to the Kafka broker class with replication factor 3, five exponential retries and a dead letter sink with an alert, and a node drain drill with 50,000 events lost nothing.

The strong answer explains what 202 really means, names both classes and backs the choice with a failure the candidate lived through.

---

## 11. Try This Today

Practise on a free local cluster in about 30 minutes.

- **Set up:** install Docker, kind and `kn` with the quickstart plugin, then run `kn quickstart kind`.
- **Create:** `kn broker create default`, then `kn service create event-display --image gcr.io/knative-releases/knative.dev/eventing/cmd/event_display` and `kn trigger create log-all --broker default --sink ksvc:event-display`.
- **Send:** run the curl pod from section 4 with `kubectl run`, using the URL from `kubectl get broker`. Check that you get 202 and the event shows up in the logs.
- **Break it:** send an event with the `Ce-Type` header removed and note the status code.
- **Stretch:** add a delivery block with a dead letter sink pointing at a second event_display service, point the trigger at a service that does not exist, and watch where the event lands.

---

## 12. Key Takeaways

- A broker gives producers one address and lets any number of consumers subscribe through triggers.
- The ingress returns 202 once an event is stored; the dispatcher delivers it afterwards.
- The broker class decides storage: InMemoryChannel is for labs, the Kafka class is for production.
- Retries with backoff and a watched dead letter sink stop failed deliveries from disappearing.
- Test brokers from inside the cluster with curl and proper Ce- headers.
- Next up is **Event triggers**, which shows how each consumer picks exactly the events it wants from a broker.
