# Tempo

*OpenShift › Observability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-tempo

Rishi was a site reliability engineer at a travel booking company in Gurugram. The booking platform ran as 14 microservices on an OpenShift cluster on AWS, and on most days it was fine. But every evening between 8 and 10 PM, about 3% of checkout requests took more than 6 seconds. Customers abandoned their carts, and the growth team estimated the loss at around ₹4 lakh a week.

Metrics showed the slowness clearly, but not where it came from. Every service looked healthy on its own dashboard. The team had tried tracing once with an old Jaeger setup backed by Elasticsearch. It cost about ₹95,000 a month in storage and compute, and to save money they kept only 6 hours of traces. By the time anyone looked at a slow evening the next morning, the traces were gone.

Rishi wanted traces kept for days, stored cheaply, and searchable from the OpenShift console. That led to Tempo. This lesson follows Rishi from installing it to finding the real cause of those slow checkouts.

![Map of this topic. A black header node, Tempo, points to a dashed box with six parts in two columns. What Tempo is: traces on object storage. Sending traces: the OpenTelemetry collector. Inside a TempoStack: distributor to compactor. TraceQL search: find the slow span. Install and configure: the operator and a TempoStack. Interview questions: what they really ask, in grey.](../images/openshift-tempo/1796023148224-907202776.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Tempo Is

> 💡 **In one line**
> 
> Tempo is an open source distributed tracing backend from Grafana Labs that stores traces as compressed blocks in object storage such as S3, indexes almost nothing, and lets you find traces by ID or with the TraceQL query language.

A **trace** is the full journey of one request through your services. Each step inside it is a **span**, with a start time, a duration, a service name and attributes such as the HTTP route or status code. You learnt how traces are produced in the previous topics. Tempo is where they are kept and searched.

The key design choice in Tempo is that it does not build a heavy search index like Elasticsearch does. Traces are written in the Apache Parquet columnar format into object storage, which is cheap and practically unlimited. That is why teams can afford to keep traces for days or weeks instead of hours.

On OpenShift, Red Hat ships Tempo as the **Tempo Operator**, part of the Red Hat OpenShift distributed tracing platform. It replaces the older Jaeger based platform, which Red Hat has deprecated. You describe what you want in a custom resource, and the operator runs and upgrades the Tempo components for you.

---

## 2. Tempo on OpenShift: The Building Blocks

Before touching YAML, it helps to know the names you will meet in the Red Hat documentation and in `oc get` output.

| Piece | What it is | When you use it |
|---|---|---|
| Tempo Operator | Installs and manages Tempo from OperatorHub | Once per cluster, by the platform team |
| TempoStack | Custom resource for a distributed Tempo with separate components | Production, object storage, multiple teams |
| TempoMonolithic | Custom resource for a single pod Tempo | Labs, small clusters, memory or PV storage |
| Red Hat build of OpenTelemetry | Operator for OpenTelemetry collectors | Receiving spans from apps and sending them to Tempo |
| Cluster Observability Operator | Adds a distributed tracing UI plugin | Viewing traces under Observe, Traces in the console |
| TraceQL | Tempo's query language for spans | Searching for slow or failing requests |

Rishi picked **TempoStack** because the booking platform produced about 2,500 spans per second at peak, and each component needed to scale on its own. A TempoMonolithic is perfect for learning, but it puts everything in one pod.

---

## 3. Inside a TempoStack

A TempoStack is not one program. The operator runs several components, each with one job. When something is slow or broken, knowing which component does what tells you which pod to look at.

![Architecture of a TempoStack from top to bottom. A black node, the OpenTelemetry collector, sends spans on OTLP port 4317 to the Distributor, which routes spans by trace ID. The Distributor sends them to the Ingester, highlighted in yellow, which builds blocks and keeps a write ahead log. The Ingester writes to Object storage, also yellow, an S3 bucket that holds trace blocks. The Compactor merges blocks and applies retention on object storage. On the read side, the Query frontend splits a search into jobs and passes them to the Querier, which reads recent data from ingesters and older data from object storage.](../images/openshift-tempo/1796023149058-194325738.png)

*Writes go through the distributor and ingester. Reads go through the query frontend and querier. Object storage is the long term home.*

- **Distributor:** receives spans over OTLP, Jaeger or Zipkin protocols and sends each span to ingesters chosen by a hash of its trace ID, so all spans of one trace land together.
- **Ingester:** holds recent spans in memory and a write ahead log on its volume, then cuts them into blocks and uploads them to object storage. It runs as a StatefulSet.
- **Compactor:** merges small blocks into bigger ones and deletes blocks older than the retention period.
- **Query frontend:** accepts searches and trace lookups, splits them into many small jobs and collects the answers.
- **Querier:** runs those jobs, reading from ingesters for the last few minutes and from object storage for everything older.
- **Gateway:** optional, adds authentication and multi tenancy, for example one tenant per team, using OpenShift logins.

---

## 4. Installing Tempo and Creating a TempoStack

#### Step 1: install the operator

Cluster admins usually install the operator from OperatorHub in the console. The same thing as YAML, which is what you would keep in Git, looks like this. The package name in the Red Hat catalog is `tempo-product`.

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: openshift-tempo-operator
---
apiVersion: operators.coreos.com/v1
kind: OperatorGroup
metadata:
  name: openshift-tempo-operator
  namespace: openshift-tempo-operator
spec:
  upgradeStrategy: Default
---
apiVersion: operators.coreos.com/v1alpha1
kind: Subscription
metadata:
  name: tempo-product
  namespace: openshift-tempo-operator
spec:
  channel: stable
  name: tempo-product
  source: redhat-operators
  sourceNamespace: openshift-marketplace
```

*An empty OperatorGroup spec means the operator watches all namespaces, so any team can create a TempoStack.*

#### Step 2: give Tempo a bucket

Rishi created an S3 bucket in the Mumbai region and stored its details in a Secret. The key names matter, because the operator reads them exactly. In production, use short lived credentials through AWS STS instead of static keys.

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: tempo-s3
  namespace: tracing-system
type: Opaque
stringData:
  endpoint: https://s3.ap-south-1.amazonaws.com
  bucket: booking-tempo-traces
  access_key_id: REPLACE_ME
  access_key_secret: REPLACE_ME
```

#### Step 3: create the TempoStack

```yaml
apiVersion: tempo.grafana.com/v1alpha1
kind: TempoStack
metadata:
  name: booking
  namespace: tracing-system
spec:
  storageSize: 10Gi
  storage:
    secret:
      name: tempo-s3
      type: s3
  retention:
    global:
      traces: 168h
  resources:
    total:
      limits:
        cpu: 4000m
        memory: 8Gi
  template:
    queryFrontend:
      jaegerQuery:
        enabled: true
        ingress:
          type: route
          route:
            termination: edge
```

*storageSize is the ingester volume, not the trace store. retention keeps 7 days of traces. resources.total is shared out among the components by the operator.*

```bash
oc apply -f tempo-s3-secret.yaml -f tempostack.yaml
oc -n tracing-system get tempostack booking -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}{"\n"}'
oc -n tracing-system get pods
```

*Prints True once every component is up.*

On an OpenShift 4.19 cluster the output looks roughly like this; suffixes, ages and container counts can differ with the operator version.

```plaintext
secret/tempo-s3 created
tempostack.tempo.grafana.com/booking created
True
NAME                                            READY   STATUS    RESTARTS   AGE
tempo-booking-compactor-6d8f7c9b5d-k2lqp        1/1     Running   0          3m12s
tempo-booking-distributor-7b9c6d5f8-x8wzr       1/1     Running   0          3m12s
tempo-booking-ingester-0                        1/1     Running   0          3m12s
tempo-booking-querier-5f6b8d7c9-r4mtn           1/1     Running   0          3m12s
tempo-booking-query-frontend-6c7d9f8b4-q2hzv    2/2     Running   0          3m12s
```

> **Note**
> 
> Every component is named tempo-<name>-<component>. So the distributor Service for this stack is tempo-booking-distributor, and that is the address the collector sends spans to.

---

## 5. Sending Traces Through the OpenTelemetry Collector

Apps should not send spans straight to Tempo. They send them to an OpenTelemetry collector in their own namespace, which batches them, protects itself from memory spikes and forwards them. Rishi created this collector with the Red Hat build of OpenTelemetry operator.

```yaml
apiVersion: opentelemetry.io/v1beta1
kind: OpenTelemetryCollector
metadata:
  name: otel
  namespace: booking
spec:
  mode: deployment
  config:
    receivers:
      otlp:
        protocols:
          grpc:
            endpoint: 0.0.0.0:4317
          http:
            endpoint: 0.0.0.0:4318
    processors:
      memory_limiter:
        check_interval: 1s
        limit_percentage: 75
        spike_limit_percentage: 15
      batch: {}
    exporters:
      otlp:
        endpoint: tempo-booking-distributor.tracing-system.svc.cluster.local:4317
        tls:
          insecure: true
    service:
      pipelines:
        traces:
          receivers: [otlp]
          processors: [memory_limiter, batch]
          exporters: [otlp]
```

*The operator creates a Service called otel-collector. Port 4317 is OTLP over gRPC and 4318 is OTLP over HTTP. Put memory_limiter first in the processor list.*

Each app then needs only a few standard environment variables. These work with the OpenTelemetry SDKs and the Java agent alike.

```bash
oc -n booking set env deployment/payment-api \
  OTEL_SERVICE_NAME=payment-api \
  OTEL_EXPORTER_OTLP_ENDPOINT=http://otel-collector.booking.svc:4317 \
  OTEL_EXPORTER_OTLP_PROTOCOL=grpc \
  OTEL_TRACES_SAMPLER=parentbased_traceidratio \
  OTEL_TRACES_SAMPLER_ARG=0.25
```

*parentbased_traceidratio with 0.25 keeps one in four new traces and always follows the decision of the calling service, so traces never arrive half sampled.*

---

## 6. Finding Slow Requests With TraceQL

TraceQL selects spans by their fields inside curly braces. Attributes are prefixed with `resource.` for things about the service and `span.` for things about one operation. Here are the queries Rishi used most.

| Question | TraceQL |
|---|---|
| Slow checkouts | `{ resource.service.name = "payment-api" && duration > 2s }` |
| Any failed span | `{ status = error }` |
| Server errors on one route | `{ span.http.route = "/api/checkout" && span.http.response.status_code >= 500 }` |
| Slow child under a slow parent | `{ duration > 5s } >> { resource.service.name = "coupon-service" }` |

In the console, these go into Observe, Traces once the Cluster Observability Operator's tracing plugin is enabled. The same search is also available over Tempo's HTTP API on port 3200, which is handy in scripts. This works for a stack without the gateway; with multi tenancy on, you go through the gateway route instead.

```bash
oc -n tracing-system port-forward svc/tempo-booking-query-frontend 3200:3200 &
curl -sG http://localhost:3200/api/search \
  --data-urlencode 'q={ resource.service.name = "payment-api" && duration > 2s }' \
  --data-urlencode 'limit=2'
```

*Run the port forward from your laptop with a logged in oc session.*

A trimmed response from Rishi's cluster looked like this. Trace IDs and timings will be different on yours.

```plaintext
{
  "traces": [
    {
      "traceID": "4f2a9c1e7b3d5a60c8e1f2a3b4c5d6e7",
      "rootServiceName": "booking-web",
      "rootTraceName": "POST /api/checkout",
      "startTimeUnixNano": "1764511200412000000",
      "durationMs": 6124
    },
    {
      "traceID": "a81c3e5f7092b4d6e8f1a3c5b7d9e0f2",
      "rootServiceName": "booking-web",
      "rootTraceName": "POST /api/checkout",
      "startTimeUnixNano": "1764511263907000000",
      "durationMs": 6087
    }
  ]
}
```

Fetching one trace is `GET /api/traces/<traceID>`. In the console you click the trace ID and read the waterfall, where the long bar is usually your answer.

---

## 7. Rishi's Slow Checkouts, Solved

With traces now kept for 7 days, Rishi did not have to be awake at 9 PM. The next morning the investigation took about 20 minutes.

![Investigation flow in two rows. First row, left to right: a Checkout request where the trace starts at the edge, then the payment-api span at 6.1 seconds in total, then the coupon-service span, highlighted in yellow, which waits on a fraud API. Second row: a TraceQL search for spans slower than 2 seconds, then the Root cause in yellow, a 5 second timeout plus a retry, then a black final node, Fix and verify, with p99 back to 900 milliseconds.](../images/openshift-tempo/1796023149872-834618693.png)

*One trace showed the whole story that 14 separate dashboards could not.*

1. **Search:** TraceQL for payment-api spans over 2 seconds between 8 and 10 PM returned about 1,900 traces.
2. **Open one:** the waterfall showed payment-api waiting on coupon-service for 5.9 seconds.
3. **Go deeper:** inside coupon-service, an outgoing call to a third party fraud check API hit its 5 second timeout and was retried once.
4. **Confirm the pattern:** `{ resource.service.name = "coupon-service" && span.http.response.status_code = 504 }` matched almost every slow trace.
5. **Fix:** the team cut the fraud check timeout to 800 milliseconds, removed the retry and let checkout continue with a manual review flag.
6. **Verify:** the next evening the checkout p99 latency stayed around 900 milliseconds.

> 💡 **What changed**
> 
> The services and the bug were the same as before. What changed was retention and cost. Tempo on S3 kept a week of traces for about ₹14,000 a month, so the evidence was still there when someone had time to look.

---

## 8. Common Myths

**✅ Pros**

- Reality: Tempo stores traces in object storage and needs only light indexing, so long retention stays affordable.
- Reality: Tempo only stores what apps send; services must be instrumented with OpenTelemetry first.
- Reality: TraceQL can search by service, duration, status and any attribute, not only by trace ID.
- Reality: Red Hat supports Tempo as the tracing backend, while the Jaeger based platform is deprecated.

**❌ Cons**

- Myth: keeping traces for a week is always too expensive.
- Myth: installing the Tempo Operator gives you traces for every app automatically.
- Myth: in Tempo you can only look up a trace if you already know its ID.
- Myth: on OpenShift, Jaeger with Elasticsearch is still the recommended setup.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Wrong key names in the storage Secret | Pods crash with storage errors | Use endpoint, bucket, access_key_id, access_key_secret |
| Apps sending straight to the distributor | Every app must change when Tempo moves | Send to a collector in the app namespace |
| Thinking storageSize is trace storage | Ingester volume fills or bucket is forgotten | Size the bucket and set retention separately |
| Sampling at 100% on busy services | Storage and collector CPU grow fast | Use parentbased_traceidratio with a sensible ratio |
| Missing OTEL_SERVICE_NAME | Spans show as unknown_service | Set a clear service name on every deployment |

---

## 10. Interview Questions on This Topic

Tempo questions come up in SRE and platform interviews, often right after a question on OpenTelemetry.

| Question | What a strong answer includes |
|---|---|
| What is Tempo and why use it? | Trace backend on object storage, Parquet blocks, cheap long retention, TraceQL |
| Name the TempoStack components | Distributor, ingester, compactor, querier, query frontend, optional gateway |
| TempoStack or TempoMonolithic? | Stack for production and scale, monolithic for labs and small setups |
| How do traces reach Tempo? | SDK or agent, OTLP to an OpenTelemetry collector, exporter to the distributor on 4317 |
| A trace is missing spans. Why? | Sampling mismatch, context not propagated, a service not instrumented, collector dropping data |

#### A weak answer and a strong one

> Tempo is a tool from Grafana to see traces, similar to Jaeger.

> Tempo is a tracing backend that writes traces as Parquet blocks to object storage instead of keeping a big index, so long retention is cheap. On OpenShift we run a TempoStack through the Tempo Operator, with an OpenTelemetry collector per namespace forwarding OTLP to the distributor. We keep 7 days, and a TraceQL search for slow spans once led us to a 5 second third party timeout that dashboards had hidden.

The strong answer explains why Tempo is cheap, shows how it is wired on OpenShift and ends with a real finding the interviewer can ask about.

---

## 11. Try This Today

You can run a small Tempo on your laptop for free in about an hour.

- **Get a cluster:** install Red Hat OpenShift Local with a free Red Hat developer account, give it at least 6 CPUs and 20 GB of memory with `crc config set`, then run `crc setup` and `crc start`.
- **Install operators:** from OperatorHub install the Tempo Operator and the Red Hat build of OpenTelemetry.
- **Create a small Tempo:** in a project called `tempo-lab`, create a TempoMonolithic with `spec.storage.traces.backend: memory` and `spec.jaegerui.enabled: true` with a route.
- **Send test traces:** run the `telemetrygen` image from the OpenTelemetry contrib project as a pod, pointing it at the Tempo Service on port 4317 with `--otlp-insecure`. Use `oc get svc` to find the exact Service name.
- **Search:** open the Jaeger UI route or Observe, Traces and try `{ duration > 100ms }`, then `{ status = error }`.

---

## 12. Key Takeaways

- Tempo stores traces as Parquet blocks in object storage, which keeps long retention cheap.
- On OpenShift, the Tempo Operator manages a TempoStack for production or a TempoMonolithic for small setups.
- Writes flow through the distributor and ingester; reads go through the query frontend and querier.
- Apps send OTLP to an OpenTelemetry collector, and the collector forwards to the Tempo distributor on port 4317.
- TraceQL finds slow or failing spans by service, duration, status and attributes.
- Next up is **Prometheus**, which covers how OpenShift collects and queries metrics for both the platform and your own apps.
