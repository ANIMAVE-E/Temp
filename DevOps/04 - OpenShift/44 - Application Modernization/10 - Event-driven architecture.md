# Event-driven architecture

*OpenShift › Application Modernization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-event-driven-architecture

Dhruv was a platform engineer at a food delivery startup in Hyderabad that handled about 40,000 orders on a normal evening. When a customer tapped Place Order, the order service did a lot before replying: it saved the order, then called the invoice service, the SMS service, the loyalty points service, the restaurant notification service and the analytics service, one after another. Only when all five answered did the app show the green tick.

On the night of the IPL final, the third party SMS provider slowed down. Each SMS call took around 8 seconds instead of 200 milliseconds. The order API had a 10 second timeout, so orders started failing even though payment, kitchen and riders were all fine. In one hour, 4,800 orders failed, which was 12% of the traffic, and the support team handled more than 2,000 angry chats. The SMS was the least important step, yet it took the whole checkout down. The next morning Dhruv wrote one line on the whiteboard: the order service should announce that an order was placed, and stop waiting for everyone else.

![Map of this topic. A black header node reads Event-driven architecture and points to six parts in a dashed box. What an event is, a fact that happened. Why sync calls hurt, one slow call hurts all. Kafka on OpenShift, operator managed Kafka. Consumers done right, idempotent with a dead letter queue. Serverless eventing, Knative Triggers. Interview questions, what they really ask.](../images/openshift-event-driven-architecture/1796022711897-154795457.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Event-driven Architecture Means

> 💡 **In one line**
> 
> Event-driven architecture is a design where services publish events, facts about something that already happened such as order placed, to a broker, and other services subscribe and react in their own time, so the publisher never waits for or even knows about the consumers.

An **event** is written in the past tense: *OrderPlaced*, *PaymentCaptured*, *RiderAssigned*. It is not a request asking someone to do something. It is a record that something happened. The service that emits it is the **producer**. The services that react are **consumers**. In between sits a **broker** such as Apache Kafka, which stores the events durably and hands them out.

This flips the dependency. In Dhruv's old design, the order service depended on five services. In the new design, five services depend on one event, and the order service depends only on the broker.

> A command says do this. An event says this happened. Event-driven systems are built on the second.

---

## 2. Synchronous Calls Versus Events

|  | Synchronous REST calls | Events through a broker |
|---|---|---|
| Caller waits? | Yes, for every downstream reply | No, it publishes and returns |
| One slow service | Slows or fails every caller | Only that consumer falls behind |
| Adding a new reaction | Change and redeploy the caller | Add a new consumer group, caller untouched |
| Consumer is down | Requests fail | Events wait in the topic until it returns |
| Consistency | Immediate, but fragile | Eventual: consumers catch up in seconds |
| Debugging | One call chain to trace | Need event IDs, lag metrics and tracing |
| Best for | Queries that need an answer now | Side effects that can happen a moment later |

Events are not a replacement for every API call. The order service still calls the payment gateway synchronously, because it cannot confirm an order without knowing the payment worked. But SMS, invoice, loyalty points and analytics do not need to finish before the customer sees the green tick.

![Event flow from top to bottom. The black order-service node saves the order and emits an event. It writes to the yellow Kafka topic order-placed, which has 6 partitions and 3 replicas. Three white consumers read from the topic, each in its own consumer group: sms-service, invoice-service and loyalty-service.](../images/openshift-event-driven-architecture/1796022712691-565193860.png)

*One event, many independent readers. Each consumer group keeps its own position in the topic.*

---

## 3. Kafka on OpenShift

On OpenShift, the usual way to run Kafka is **Streams for Apache Kafka**, Red Hat's supported distribution of the Strimzi operator, installed from OperatorHub. The operator lets you describe the cluster, topics and users as Kubernetes custom resources. Recent releases run Kafka in KRaft mode, so there is no separate ZooKeeper cluster.

**Key words:** a **topic** is a named stream of events. It is split into **partitions** so many consumers can read in parallel. Each event in a partition has an **offset**, a position number. A **consumer group** is a set of pods sharing the work, and Kafka remembers the last offset each group committed.

#### The cluster

```yaml
apiVersion: kafka.strimzi.io/v1beta2
kind: KafkaNodePool
metadata:
  name: dual-role
  labels:
    strimzi.io/cluster: events
spec:
  replicas: 3
  roles:
    - controller
    - broker
  storage:
    type: jbod
    volumes:
      - id: 0
        type: persistent-claim
        size: 50Gi
        deleteClaim: false
        kraftMetadata: shared
---
apiVersion: kafka.strimzi.io/v1beta2
kind: Kafka
metadata:
  name: events
  annotations:
    strimzi.io/node-pools: enabled
    strimzi.io/kraft: enabled
spec:
  kafka:
    listeners:
      - name: plain
        port: 9092
        type: internal
        tls: false
      - name: tls
        port: 9093
        type: internal
        tls: true
    config:
      default.replication.factor: 3
      min.insync.replicas: 2
      offsets.topic.replication.factor: 3
      transaction.state.log.replication.factor: 3
      transaction.state.log.min.isr: 2
  entityOperator:
    topicOperator: {}
    userOperator: {}
```

*kafka.yaml: three nodes that act as both controller and broker, 50 GiB disks each, and safe replication defaults.*

#### A topic

```yaml
apiVersion: kafka.strimzi.io/v1beta2
kind: KafkaTopic
metadata:
  name: order-placed
  labels:
    strimzi.io/cluster: events
spec:
  partitions: 6
  replicas: 3
  config:
    retention.ms: 604800000
    min.insync.replicas: 2
```

*topic.yaml: six partitions so up to six pods per consumer group can read in parallel, three copies of every event, kept for seven days.*

```bash
oc apply -f kafka.yaml -n events
oc apply -f topic.yaml -n events
oc get pods -n events -l strimzi.io/cluster=events
oc get kafkatopic order-placed -n events
```

*Apply both files and check the pods and the topic. Output from an OpenShift 4 cluster with the operator installed; names and ages will differ.*

```plaintext
kafkanodepool.kafka.strimzi.io/dual-role created
kafka.kafka.strimzi.io/events created
kafkatopic.kafka.strimzi.io/order-placed created
NAME                                      READY   STATUS    RESTARTS   AGE
events-dual-role-0                        1/1     Running   0          4m12s
events-dual-role-1                        1/1     Running   0          4m12s
events-dual-role-2                        1/1     Running   0          4m12s
events-entity-operator-7c9d5b6f8d-xk2wp   2/2     Running   0          3m30s
NAME           CLUSTER   PARTITIONS   REPLICATION FACTOR   READY
order-placed   events    6            3                    True
```

Inside the cluster, producers and consumers connect to the bootstrap Service the operator creates, `events-kafka-bootstrap:9092` for the plain listener and port 9093 for TLS.

---

## 4. Writing a Consumer That Survives Real Life

Kafka delivers events *at least once*. If a pod crashes after sending an SMS but before committing its offset, the event comes back after a restart. So every consumer must be **idempotent**: processing the same event twice must have the same effect as processing it once. Dhruv's SMS consumer stores each finished event ID in Redis and skips IDs it has already handled.

```python
import json

import redis
from confluent_kafka import Consumer, Producer

consumer = Consumer({
    "bootstrap.servers": "events-kafka-bootstrap:9092",
    "group.id": "sms-service",
    "enable.auto.commit": False,
    "auto.offset.reset": "earliest",
})
dlq = Producer({"bootstrap.servers": "events-kafka-bootstrap:9092"})
seen = redis.Redis(host="sms-redis", port=6379)
consumer.subscribe(["order-placed"])


def send_sms(order):
    print(f"SMS to {order['phone']}: order {order['orderId']} confirmed")


while True:
    msg = consumer.poll(1.0)
    if msg is None or msg.error():
        continue
    event = json.loads(msg.value())
    key = f"sms:{event['eventId']}"
    if not seen.exists(key):
        for attempt in range(3):
            try:
                send_sms(event)
                seen.set(key, 1, ex=86400)
                break
            except Exception:
                if attempt == 2:
                    dlq.produce("order-placed.dlq", msg.value())
                    dlq.flush()
    consumer.commit(message=msg)
```

*consumer.py: manual offset commits, an event ID check for duplicates, three attempts, then the event goes to a dead letter topic so one bad message never blocks the partition.*

![Consumer decision flow from top to bottom. Poll an event from order-placed. Then, in yellow, check whether the event ID is already in Redis. If it was seen before, the grey node says skip the work and just commit the offset. If it is new, do the work and send the SMS. On success, the black node says commit the offset and move to the next event. If it fails 3 times, the event goes to the dead letter topic order-placed.dlq.](../images/openshift-event-driven-architecture/1796022713508-83844975.png)

*Check, act, commit. Bad events are parked, not retried forever.*

#### Watching consumer lag

Lag is the number of events a consumer group has not processed yet. It is the first metric to check when someone says SMS messages are late.

```bash
oc exec -n events events-dual-role-0 -- bin/kafka-consumer-groups.sh --bootstrap-server localhost:9092 --describe --group sms-service
```

*Run the Kafka tool that ships inside the broker image.*

```plaintext
GROUP        TOPIC        PARTITION  CURRENT-OFFSET  LOG-END-OFFSET  LAG   CONSUMER-ID                                 HOST          CLIENT-ID
sms-service  order-placed 0          18210           18214           4     sms-1-3b1c9e2a-6f0d-4c1e-9a77-2d5f8e1b0c11  /10.128.2.41  sms-1
sms-service  order-placed 1          17988           17988           0     sms-1-3b1c9e2a-6f0d-4c1e-9a77-2d5f8e1b0c11  /10.128.2.41  sms-1
sms-service  order-placed 2          18402           18405           3     sms-1-3b1c9e2a-6f0d-4c1e-9a77-2d5f8e1b0c11  /10.128.2.41  sms-1
sms-service  order-placed 3          18117           18117           0     sms-2-8e4a7d10-1b2c-4f3e-8d9a-6c5b4a3f2e10  /10.131.0.27  sms-2
sms-service  order-placed 4          18355           18361           6     sms-2-8e4a7d10-1b2c-4f3e-8d9a-6c5b4a3f2e10  /10.131.0.27  sms-2
sms-service  order-placed 5          18076           18076           0     sms-2-8e4a7d10-1b2c-4f3e-8d9a-6c5b4a3f2e10  /10.131.0.27  sms-2
```

Two pods share six partitions, three each, and total lag is 13 events. If lag keeps climbing, scale the consumer Deployment up to at most six pods, because extra pods beyond the partition count sit idle.

---

## 5. Publishing Events Safely: The Outbox Pattern

There is a trap on the producer side. If the order service saves the order to PostgreSQL and then publishes to Kafka, a crash between the two leaves an order with no event, or an event with no order. The **outbox pattern** fixes this: the service writes the order and an outbox row in the same database transaction, and a separate relay, often Debezium change data capture, reads the outbox table and publishes to Kafka.

> 💡 **Why it matters**
> 
> Dual writes to a database and a broker cannot be made atomic directly. The outbox turns two writes into one database transaction, and the relay can retry publishing as many times as needed without losing or inventing orders.

---

## 6. Serverless Eventing on OpenShift

Not every team wants to write Kafka consumer loops. **OpenShift Serverless**, based on Knative, includes Eventing. Events are CloudEvents, a standard envelope with fields such as `type`, `source` and `id`. A **Broker** receives events, and a **Trigger** sends matching ones to a subscriber over HTTP. The Broker can itself be backed by Kafka.

```yaml
apiVersion: eventing.knative.dev/v1
kind: Trigger
metadata:
  name: loyalty-on-order
spec:
  broker: default
  filter:
    attributes:
      type: in.swaadexpress.order.placed
  subscriber:
    ref:
      apiVersion: serving.knative.dev/v1
      kind: Service
      name: loyalty
```

*trigger.yaml: every event of type in.swaadexpress.order.placed is posted to the loyalty Knative Service, which can scale to zero between bursts.*

| Approach | You write | Good fit |
|---|---|---|
| Plain Kafka consumer | A long running consumer loop with commits | High volume, ordered processing, full control |
| Knative Broker and Trigger | An HTTP handler that receives CloudEvents | Spiky, low to medium volume reactions |
| Kafka Connect | Connector config, no code | Moving data in or out of databases and storage |

---

## 7. Dhruv's Rollout, Step by Step

1. **Install the operator:** Streams for Apache Kafka from OperatorHub, then apply kafka.yaml in an events project.
2. **Define the event:** agree on an OrderPlaced schema with eventId, orderId, phone, amount and timestamp.
3. **Add the outbox:** the order service writes the order and an outbox row in one transaction; a relay publishes to order-placed.
4. **Move SMS first:** the SMS service becomes a consumer with idempotency, retries and a dead letter topic.
5. **Remove the sync call:** delete the SMS call from the order path once lag and delivery look healthy.
6. **Repeat:** invoice, loyalty and analytics move to their own consumer groups, one per week.
7. **Alert on lag:** page someone if any group's lag stays above 5,000 events for ten minutes.

A month later the SMS provider had another bad night. SMS lag climbed to 9,000 events and the SMS messages arrived about six minutes late. Orders did not fail at all. The order API's p95 latency stayed near 280 milliseconds, down from 9.2 seconds on the IPL night, and the SMS consumers worked through the backlog once the provider recovered.

---

## 8. Common Myths

**✅ Pros**

- Reality: events suit side effects; queries that need an answer now stay synchronous.
- Reality: Kafka gives at least once delivery by default, so consumers must handle duplicates.
- Reality: events add lag, schemas and dead letter topics to monitor.
- Reality: an event records a fact; it should not tell consumers what to do.

**❌ Cons**

- Myth: every service call should become an event.
- Myth: Kafka guarantees each event is processed exactly once with no effort.
- Myth: event-driven systems are simpler to operate than REST.
- Myth: an event is just a remote command sent through a queue.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Non idempotent consumers | Customers get two SMS or two loyalty credits | Track processed event IDs or use natural idempotent writes |
| Auto commit before work finishes | A crash loses events silently | Commit offsets after the work succeeds |
| Retrying a bad event forever | One poison message blocks the whole partition | Retry a few times, then send it to a dead letter topic |
| Saving to DB then publishing separately | Crashes create orders without events | Use the outbox pattern |
| More consumer pods than partitions | Extra pods sit idle | Plan partitions for peak parallelism |
| No schema agreement | A field rename breaks every consumer | Version event schemas and add fields, never rename |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an event versus a command? | Event is a past fact with many readers; command asks one service to act |
| How do you handle duplicate events? | At least once delivery, idempotent consumers, event IDs, commit after work |
| What is consumer lag and why watch it? | Unprocessed events per group; rising lag means consumers cannot keep up |
| How do you publish reliably? | Outbox pattern with a relay such as Debezium, no dual writes |
| How do you run Kafka on OpenShift? | Streams for Apache Kafka operator, Kafka, KafkaNodePool and KafkaTopic resources |

#### A weak answer and a strong one

> Event-driven means using Kafka so services communicate asynchronously and the system is faster.

> Producers publish facts like OrderPlaced to a broker and consumers react on their own, so a slow consumer only builds lag instead of failing the caller. Kafka is at least once, so our consumers check event IDs and commit after the work, with a dead letter topic for poison messages. We publish with an outbox to avoid dual writes. After we moved SMS off the order path, an SMS outage meant late messages instead of failed orders, and p95 order latency fell from 9.2 seconds to about 280 milliseconds.

The strong answer explains the decoupling, names delivery guarantees and how they are handled, covers the producer side and ends with a measured result.

---

## 11. Try This Today

Use OpenShift Local on your laptop, or any free local Kubernetes such as kind with the upstream Strimzi operator, which uses the same resources.

- **Install the operator:** Streams for Apache Kafka from OperatorHub on OpenShift Local, or Strimzi on kind.
- **Create a small cluster:** apply a KafkaNodePool with one replica, a Kafka resource and a KafkaTopic with three partitions.
- **Produce and consume:** use `bin/kafka-console-producer.sh` and `bin/kafka-console-consumer.sh` inside a broker pod with `oc exec -it`.
- **Watch lag:** stop the consumer, produce 20 messages, run `kafka-consumer-groups.sh --describe` and watch lag fall when the consumer comes back.

---

## 12. Key Takeaways

- An event is a past fact published once and read by any number of consumer groups.
- Events remove slow side effects from the request path; keep synchronous calls for answers you need now.
- On OpenShift, Streams for Apache Kafka manages Kafka through Kafka, KafkaNodePool and KafkaTopic resources.
- Consumers must be idempotent, commit after work, and park poison messages in a dead letter topic.
- The outbox pattern makes publishing reliable, and consumer lag is the metric to alert on.
- Next up is **Java/Spring Boot on OpenShift**, which shows how to build, configure and run Spring Boot services on OpenShift with healthy probes and sane JVM memory.
