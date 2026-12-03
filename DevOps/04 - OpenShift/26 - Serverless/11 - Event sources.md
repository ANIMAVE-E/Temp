# Event sources

*OpenShift › Serverless*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-event-sources

Kartik ran the platform for a food delivery startup in Hyderabad. Over two years, the team had built seven small helper pods on OpenShift that did nothing most of the time. One ran a `while true; sleep 300` loop to trigger rider payouts. One polled the `orders` Kafka topic and sent notifications. One kept asking the Kubernetes API every 30 seconds whether any pod was stuck in CrashLoopBackOff. Each pod reserved 500 millicores and 1 GiB of memory, all day and all night.

The finance review in March put a number on it: about ₹42,000 a month of cluster capacity was reserved for pods that were idle 95% of the time. Two weeks later the Kafka poller crashed in the middle of a Friday dinner rush. It had committed its offsets before processing the messages, so about 1,800 order updates never reached customers. Kartik had installed OpenShift Serverless a month earlier for a new API. Now the question was different: could Knative Eventing replace these hand built pollers with something smaller and safer? The answer was event sources.

![Map of this topic. A black header node reads Event sources and points to six parts. What a source is: watch, wrap and send. Sinks, which can be a service, a broker or a channel. Ping and API sources, meaning PingSource for cron schedules and ApiServerSource for the cluster. KafkaSource, turning records into events. SinkBinding, making your code a source. And interview questions, what they really ask.](../images/openshift-event-sources/1796031601292-503375693.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Event Source Is

> 💡 **In one line**
> 
> An event source is a Knative Eventing object that watches something outside your app, such as a schedule, a Kafka topic or the Kubernetes API, and turns each change into a CloudEvent that it sends over HTTP to a sink you choose.

In OpenShift Serverless, event sources are custom resources. You write a small YAML file that says *what to watch* and *where to send*, and a controller runs the adapter that does the watching. Your own service never polls anything. It simply waits for HTTP POST requests, which means it can scale to zero when nothing is happening.

Every source produces events in the **CloudEvents** format, a CNCF specification. Each event carries a few standard attributes: `specversion`, `id`, `source` and `type`, plus optional ones like `time` and `datacontenttype`. Because every source speaks the same format, the receiving service does not care whether an event came from a cron schedule or from Kafka.

> A source answers one question: when something happens out there, who should hear about it?

---

## 2. How a Source Delivers Events

The path is the same for every source type. Something happens, the adapter notices it, wraps it as a CloudEvent and POSTs it to the address of the sink.

![Event delivery from top to bottom. Something happens, such as a cron tick, a Kafka record or a pod event. The event source adapter, highlighted in yellow, reads it and wraps it as a CloudEvent. It sends an HTTP POST to the sink with ce headers and a JSON body. The sink is a Knative service, a broker or a channel. At the bottom, the pod wakes from zero, handles the event and scales down again.](../images/openshift-event-sources/1796031602572-320619599.png)

*The adapter does the watching. Your service only answers HTTP requests.*

The `sink` field accepts three kinds of targets:

- **A Knative service:** the simplest choice. One source, one consumer. Good for a single job like payouts.
- **A broker:** a hub that many consumers can subscribe to with triggers. You will meet brokers in the next topic.
- **A channel or a plain URI:** a channel for fan out without filtering, or `uri:` for any HTTP endpoint, even one outside the cluster.

If the sink returns a 2xx status, the event is delivered. If it fails, the source retries according to its delivery settings. Sources deliver at least once, so the same event can occasionally arrive twice. Your handler should use the event `id` to ignore duplicates.

---

## 3. The Built In Sources on OpenShift

OpenShift Serverless ships a set of core sources with Knative Eventing, and adds the Kafka source when you enable it. The `kn` CLI can list what your cluster supports. The output below is from an OpenShift 4.18 cluster with Serverless and the Kafka source installed; your list may differ.

```bash
kn source list-types
```

```plaintext
TYPE              S     NAME                                   DESCRIPTION
ApiServerSource   X     apiserversources.sources.knative.dev   Watch and send Kubernetes API events to a sink
ContainerSource   X     containersources.sources.knative.dev   Generate events by Container image and send to a sink
KafkaSource       X     kafkasources.sources.knative.dev       Route events from Apache Kafka Server to a sink
PingSource        X     pingsources.sources.knative.dev        Send periodically ping events to a sink
SinkBinding       X     sinkbindings.sources.knative.dev       Binding for connecting a PodSpecable to a sink
```

| Source | What it watches | Typical use | Replaces |
|---|---|---|---|
| PingSource | A cron schedule | Nightly reports, payout runs, cache warmups | A sleep loop pod or a CronJob that only calls an API |
| ApiServerSource | Kubernetes API objects such as Events or Pods | Alerting on crashes, auditing changes | A pod that polls the API every few seconds |
| KafkaSource | One or more Kafka topics | Reacting to orders, payments, clicks | A hand written consumer that runs all day |
| SinkBinding | Nothing itself; injects the sink into your pods | Existing apps that already produce events | Hard coded URLs in config files |
| ContainerSource | Whatever your container image does | Custom sources for APIs Knative does not cover | A one off integration pod with its own config |

---

## 4. PingSource: Events on a Schedule

Kartik started with the payout loop. A PingSource sends a fixed payload on a cron schedule. All PingSources in the cluster share one adapter in the `knative-eventing` namespace, so you do not pay for a pod per schedule.

```yaml
apiVersion: sources.knative.dev/v1
kind: PingSource
metadata:
  name: rider-payout-tick
  namespace: delivery
spec:
  schedule: "*/5 * * * *"
  timezone: Asia/Kolkata
  contentType: application/json
  data: '{"job": "rider-payouts"}'
  sink:
    ref:
      apiVersion: serving.knative.dev/v1
      kind: Service
      name: payout-runner
```

*`schedule` is standard cron. `timezone` avoids surprises, because the default is UTC. `data` is the event body.*

The same thing with the `kn` CLI, followed by a check:

```bash
kn source ping create rider-payout-tick \
  --schedule "*/5 * * * *" \
  --data '{"job": "rider-payouts"}' \
  --sink ksvc:payout-runner -n delivery

kn source list -n delivery
```

```plaintext
Ping source 'rider-payout-tick' created in namespace 'delivery'.

NAME                TYPE         RESOURCE                          SINK                 READY
rider-payout-tick   PingSource   pingsources.sources.knative.dev   ksvc:payout-runner   True
```

To see what actually arrives, point a source at the upstream `event_display` sample service and read its logs. Each event looks roughly like this; the id and time change every run.

```bash
oc logs -l serving.knative.dev/service=event-display -c user-container --tail=20 -n delivery
```

```plaintext
☁️  cloudevents.Event
Context Attributes,
  specversion: 1.0
  type: dev.knative.sources.ping
  source: /apis/v1/namespaces/delivery/pingsources/rider-payout-tick
  id: 5c0e1f8a-77d2-4a39-9a51-0c2f3c4e9b11
  time: 2026-11-30T09:35:00.000412Z
  datacontenttype: application/json
Data,
  {
    "job": "rider-payouts"
  }
```

---

## 5. ApiServerSource: Watching the Cluster

Next was the crash watcher. An ApiServerSource watches Kubernetes resources and sends an event for every add, update or delete. It runs with a service account, so you must give that account read access to what it watches.

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: event-watcher
  namespace: delivery
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: event-reader
  namespace: delivery
rules:
  - apiGroups: [""]
    resources: ["events"]
    verbs: ["get", "list", "watch"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: event-watcher-reads-events
  namespace: delivery
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: event-reader
subjects:
  - kind: ServiceAccount
    name: event-watcher
    namespace: delivery
```

*The source needs get, list and watch on exactly the resources it follows. Nothing more.*

```yaml
apiVersion: sources.knative.dev/v1
kind: ApiServerSource
metadata:
  name: cluster-events
  namespace: delivery
spec:
  serviceAccountName: event-watcher
  mode: Resource
  resources:
    - apiVersion: v1
      kind: Event
  sink:
    ref:
      apiVersion: serving.knative.dev/v1
      kind: Service
      name: crash-alerter
```

*`mode: Resource` sends the full object. The default, `Reference`, sends only kind, name and namespace.*

Events from this source have types like `dev.knative.apiserver.resource.add` and `dev.knative.apiserver.resource.update`. The `crash-alerter` service reads the body, and when the Kubernetes Event reason is `BackOff`, it posts a message to the team's Slack channel. No polling, and the alerter pod sleeps at zero replicas until something goes wrong.

> **Note**
> 
> Unlike PingSource, each ApiServerSource runs its own adapter deployment in your namespace. Watching a busy resource like Pods across a large namespace can produce thousands of events an hour, so watch the narrowest resource and add a label `selector` where you can.

---

## 6. KafkaSource: Reading a Topic

The Kafka poller was the one that lost orders, so Kartik replaced it carefully. KafkaSource is not on by default in OpenShift Serverless. A cluster admin enables it through the `KnativeKafka` resource.

```yaml
apiVersion: operator.serverless.openshift.io/v1alpha1
kind: KnativeKafka
metadata:
  name: knative-kafka
  namespace: knative-eventing
spec:
  source:
    enabled: true
  channel:
    enabled: false
  broker:
    enabled: false
  sink:
    enabled: false
```

*Turn on only the Kafka pieces you need. Brokers and channels backed by Kafka are switched on in the same resource.*

```yaml
apiVersion: sources.knative.dev/v1beta1
kind: KafkaSource
metadata:
  name: orders-source
  namespace: delivery
spec:
  consumerGroup: order-notifier
  bootstrapServers:
    - orders-kafka-bootstrap.kafka.svc:9092
  topics:
    - orders
  sink:
    ref:
      apiVersion: serving.knative.dev/v1
      kind: Service
      name: order-notifier
```

*One consumer group per source. The bootstrap address here points to a Kafka cluster run by the Streams for Apache Kafka operator.*

Each Kafka record becomes one CloudEvent with type `dev.knative.kafka.event`. The important difference from Kartik's old poller: the source commits the offset only after the sink accepts the event. If `order-notifier` is down, the records wait in Kafka instead of disappearing. For a production cluster with TLS or SASL, you add a `net` section that points to a secret with the certificates or credentials.

---

## 7. SinkBinding and ContainerSource: Your Code as a Source

One helper did not fit any built in source: a small GPS relay that received rider locations from a partner over a socket. For apps that already produce events, **SinkBinding** is the cleanest option. It does not watch anything. It tells the Eventing webhook to inject the sink address into the pods of a Deployment, Job or other workload you select.

![SinkBinding flow in two rows. First row: the SinkBinding object, highlighted in yellow, selects workloads with label app=gps-relay. The Eventing webhook patches the pods. The pod environment gets K_SINK set. Second row: your code POSTs to the K_SINK address, and rider-tracker, a Knative service, receives it.](../images/openshift-event-sources/1796031603808-817345501.png)

*SinkBinding injects the address. Your code still sends the event.*

```yaml
apiVersion: sources.knative.dev/v1
kind: SinkBinding
metadata:
  name: gps-relay-binding
  namespace: delivery
spec:
  subject:
    apiVersion: apps/v1
    kind: Deployment
    selector:
      matchLabels:
        app: gps-relay
  sink:
    ref:
      apiVersion: serving.knative.dev/v1
      kind: Service
      name: rider-tracker
```

*The subject can be selected by name or by labels.*

```bash
oc label namespace delivery bindings.knative.dev/include=true
```

*The OpenShift Serverless docs label the namespace like this so the SinkBinding webhook acts on its workloads.*

```python
import json
import os
import uuid
import urllib.request

sink = os.environ["K_SINK"]
body = json.dumps({"riderId": "R2207", "lat": 17.44, "lng": 78.38}).encode()
req = urllib.request.Request(
    sink,
    data=body,
    method="POST",
    headers={
        "Content-Type": "application/json",
        "Ce-Specversion": "1.0",
        "Ce-Type": "delivery.rider.location",
        "Ce-Source": "/gps-relay",
        "Ce-Id": str(uuid.uuid4()),
    },
)
with urllib.request.urlopen(req, timeout=5) as resp:
    print(resp.status)
```

*The relay sends a CloudEvent in binary mode: attributes as ce headers, data as the body.*

A **ContainerSource** goes one step further: you give it a container image, and Knative runs it as a Deployment with `K_SINK` already set. Use it when you are writing a brand new source for an API that Knative does not cover. Use SinkBinding when the workload already exists and you only want to stop hard coding URLs.

---

## 8. Kartik's Pods, Replaced

Kartik replaced one helper at a time over one sprint, checked each for two days, then deleted the old pod.

1. **Deploy an event_display service** in a test namespace, so every new source could be checked by reading logs first.
2. **Swap the payout loop** for the `rider-payout-tick` PingSource with the Asia/Kolkata timezone.
3. **Swap the crash watcher** for an ApiServerSource on Events, with a service account that can only read events.
4. **Enable KafkaSource** through KnativeKafka and point `orders-source` at `order-notifier`.
5. **Bind the GPS relay** with a SinkBinding so the target URL came from the cluster, not a config file.
6. **Make every handler idempotent** by storing processed event ids in Redis for 24 hours.

Seven always running pods became four source objects and four Knative services that scale to zero. Reserved capacity at night dropped from 3.5 cores to almost nothing, and the monthly figure fell from about ₹42,000 to about ₹11,000. In a later restart test, the notifier was taken down for ten minutes; when it came back, every queued order update was delivered.

> 💡 **What changed**
> 
> Kartik stopped writing code that asks "did anything happen yet?" The sources do the watching, the cluster does the retrying, and the services only wake up when there is real work.

#### Common myths

**✅ Pros**

- Reality: PingSources share one adapter, so a hundred schedules do not mean a hundred pods.
- Reality: sources deliver at least once, so handlers must ignore duplicate event ids.
- Reality: KafkaSource commits offsets after the sink accepts the event, so a down sink does not lose records.
- Reality: any HTTP service can be a sink, including one written in Go, Java or Python.

**❌ Cons**

- Myth: every event source runs its own heavy pod per object.
- Myth: an event is always delivered exactly once.
- Myth: if the consumer is down, Kafka events are lost forever.
- Myth: sinks must be written with a special Knative SDK.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving out the timezone on a PingSource | The 9 AM report runs at 2:30 PM IST | Set `timezone: Asia/Kolkata` explicitly |
| Giving ApiServerSource cluster admin | A compromised adapter can read secrets everywhere | A Role with get, list and watch on only the watched resources |
| Watching all Pods in a busy namespace | Thousands of update events flood the sink | Watch Events or use a label selector |
| Assuming exactly once delivery | Duplicate payouts or double notifications | Deduplicate on the CloudEvent id |
| Forgetting the namespace label for SinkBinding | K_SINK never appears and the app crashes on startup | Label the namespace with `bindings.knative.dev/include=true` |

---

## 10. Interview Questions on This Topic

These come up in OpenShift and platform engineer interviews, often right after Knative Serving.

| Question | What a strong answer includes |
|---|---|
| What is an event source in Knative? | A custom resource that watches something and sends CloudEvents to a sink |
| Name the built in sources. | PingSource, ApiServerSource, KafkaSource, ContainerSource, SinkBinding, with one use each |
| What can a sink be? | A Knative service, a broker, a channel or a plain URI |
| SinkBinding vs ContainerSource? | SinkBinding injects K_SINK into an existing workload; ContainerSource runs a new image as the source |
| How do you avoid duplicate processing? | At least once delivery, so deduplicate on the event id |

#### A weak answer and a strong one

> An event source sends events to Knative. You can use Kafka or ping.

> An event source is a Knative Eventing resource that watches something outside the app and POSTs CloudEvents to a sink, which can be a Knative service, a broker or a channel. I used a PingSource with the Asia/Kolkata timezone to replace a sleep loop pod, an ApiServerSource with a read only service account for crash alerts, and a KafkaSource because it commits offsets only after the sink accepts the event. Since delivery is at least once, our handlers deduplicate on the event id.

The strong answer names the sink types, ties each source to a real problem and mentions delivery guarantees without being asked.

---

## 11. Try This Today

You can practise this on your laptop for free with a local Knative cluster. Plan about 30 minutes.

- **Set up:** install Docker, kind and the `kn` CLI with its quickstart plugin, then run `kn quickstart kind`. It creates a cluster with Knative Serving and Eventing.
- **Create a sink:** `kn service create event-display --image gcr.io/knative-releases/knative.dev/eventing/cmd/event_display`
- **Create a source:** `kn source ping create tick --schedule "* * * * *" --data '{"hello": "world"}' --sink ksvc:event-display`
- **Watch:** `kubectl logs -l serving.knative.dev/service=event-display -c user-container -f` and note the type, source and id of each event.
- **Stretch:** delete the ping source, wait for the service to scale to zero, then create an ApiServerSource on Events and watch a crashing pod show up as events.

---

## 12. Key Takeaways

- An event source watches something outside your app and POSTs CloudEvents to a sink.
- A sink can be a Knative service, a broker, a channel or a plain URI.
- PingSource handles schedules, ApiServerSource handles cluster changes and KafkaSource handles topics.
- SinkBinding and ContainerSource let your own code act as a source without hard coded URLs.
- Delivery is at least once, so deduplicate on the event id.
- Next up is **Event brokers**, which shows how one hub can collect events from many sources and hand them to many consumers.
