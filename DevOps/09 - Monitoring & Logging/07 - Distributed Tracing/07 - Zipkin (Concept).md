# Zipkin (Concept)

*Monitoring & Logging › Distributed Tracing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-zipkin-concept

Krishna worked as an SRE at a quick commerce startup in Hyderabad. One Tuesday evening the checkout API slowed down badly. The p99 latency, which normally sat near 900 ms, jumped to 4.2 seconds right after a release. About 18% of carts were being abandoned at the payment step, and the business team estimated the loss at roughly ₹6 lakh in orders every evening.

Checkout touched seven microservices: cart, pricing, coupons, inventory, payment, notification and the order service. Each team opened its own logs and dashboards, and each team said the same thing: our service looks fine. Every log line had a timestamp, but nothing tied one request in the cart service to the same request in pricing or inventory. After two days of meetings the problem was still a mystery. Krishna decided to stop guessing and set up Zipkin.

![Map of this topic. A black header node reads Zipkin (Concept) and points to a dashed box with six parts in two rows. Spans and traces, the Zipkin data model. Running Zipkin with Docker, the API and storage. How it is built, with collector, storage and UI. Reading a trace, Krishna's slow checkout. B3 headers, how context travels. And interview questions, what they really ask.](../images/monitoring-logging-zipkin-concept/1796023733090-411513908.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Zipkin Actually Is

> 💡 **In one line**
> 
> Zipkin is an open source distributed tracing system that collects timing data, called spans, from every service a request passes through and joins them into one trace, so you can see exactly where the time went.

Zipkin was built at Twitter, based on ideas from the Google Dapper paper, and open sourced in 2012. Today it is maintained by the OpenZipkin community. It is a single Java server that receives spans, stores them, and gives you an API plus a web UI to search and view traces.

Logs tell you what one service did. Metrics tell you how a service behaves on average. A trace tells you the story of *one request* across all services, with a start time and duration for every hop. That is the missing piece Krishna needed: one view that shows the full journey of a slow checkout.

> Metrics tell you something is slow. Logs tell you what each service saw. A trace tells you where the time actually went.

---

## 2. Traces, Spans and Annotations

Zipkin's data model is small, and once it clicks, every tracing tool feels familiar.

- **Trace:** the whole journey of one request. Every span in it shares the same `traceId`, a 16 or 32 character hex value.
- **Span:** one unit of work, such as an HTTP call or a database query. It has its own `id`, a `name`, a start `timestamp` and a `duration`, both in microseconds.
- **Parent span:** the span that caused this one. The `parentId` field builds the tree, so Zipkin can draw the waterfall.
- **Tags and annotations:** tags are key value details such as `http.status_code`; annotations are timestamped events inside a span, such as a retry.

Here is one span in Zipkin's v2 JSON format, the format every reporter sends to the server:

```json
[
  {
    "traceId": "80f198ee56343ba864fe8b2a57d3eff7",
    "id": "e457b5a2e4d86bd1",
    "parentId": "05e3ac9a4f6e3b90",
    "name": "get /stock",
    "kind": "CLIENT",
    "timestamp": 1764484200123456,
    "duration": 281000,
    "localEndpoint": { "serviceName": "pricing", "ipv4": "10.0.4.17" },
    "remoteEndpoint": { "serviceName": "inventory", "port": 8080 },
    "tags": { "http.method": "GET", "http.path": "/stock" }
  }
]
```

*A duration of 281000 microseconds means this call took 281 ms.*

| Span kind | Meaning | Example |
|---|---|---|
| SERVER | This service received a request | Pricing handling POST /price |
| CLIENT | This service called another one | Pricing calling inventory GET /stock |
| PRODUCER | A message was sent to a queue | Order service publishing to Kafka |
| CONSUMER | A message was taken from a queue | Notification service reading that event |

---

## 3. How Zipkin Is Built

Zipkin has four parts. In small setups all of them run inside one process; in larger setups storage runs separately.

![Zipkin architecture in two rows. Top row from left to right: services instrumented with Brave or OTel send spans over a transport, HTTP or Kafka, to the collector, highlighted in yellow, which checks spans. The collector writes to the bottom row: storage, here Elasticsearch, then the query API at /api/v2, then the Zipkin UI shown in black on port 9411.](../images/monitoring-logging-zipkin-concept/1796023734365-138270133.png)

*Spans flow from your services into the collector, land in storage, and are read back through the API and UI.*

- **Instrumentation:** libraries inside your services that create spans. Brave is the classic Java tracer, and Spring Boot apps get it through Micrometer Tracing. Teams using OpenTelemetry can send spans to Zipkin too, usually through the OpenTelemetry Collector.
- **Collector:** receives spans over HTTP at `POST /api/v2/spans` on port 9411, or from a Kafka topic, then validates and indexes them.
- **Storage:** in memory for testing, or Elasticsearch (and OpenSearch), Cassandra or MySQL for real use.
- **Query API and UI:** the API at `/api/v2/` and the web UI at `/zipkin/`, served on the same port 9411.

Reporting is asynchronous. A service finishes its work, then a background reporter batches spans and ships them. If Zipkin is down, requests still work; you only lose trace data.

---

## 4. How Trace Context Travels: B3 Headers

For spans from seven services to join into one trace, every service must pass the trace ID along. Zipkin's tracers use the **B3** propagation format, named after Twitter's original internal tracer, BigBrotherBird.

![Flow from top to bottom. The checkout service receives a request and starts trace 80f1 to eff7. It adds B3 headers, highlighted in yellow: TraceId, SpanId and Sampled equal to 1. The pricing service reads those headers and keeps the same TraceId with a new SpanId. Each service reports its spans asynchronously after the work ends. Finally Zipkin, shown in black, joins all spans into one trace and one waterfall.](../images/monitoring-logging-zipkin-concept/1796023735288-227292947.png)

*The trace ID rides along in headers on every call, and each service adds its own span to the same trace.*

```plaintext
X-B3-TraceId: 80f198ee56343ba864fe8b2a57d3eff7
X-B3-SpanId: e457b5a2e4d86bd1
X-B3-ParentSpanId: 05e3ac9a4f6e3b90
X-B3-Sampled: 1
```

*The multi header form. X-B3-Sampled: 1 means record this trace, 0 means skip it.*

```plaintext
b3: 80f198ee56343ba864fe8b2a57d3eff7-e457b5a2e4d86bd1-1-05e3ac9a4f6e3b90
```

*The single header form packs TraceId, SpanId, sampling decision and ParentSpanId into one value.*

Sampling is decided once, by the first service that sees the request, and the decision travels downstream in the header. This is called **head based sampling**. Many teams record 10% of traffic in production to control storage cost, and 100% in staging.

> **Note**
> 
> If one service in the chain does not forward the headers, the trace breaks into two separate traces. A broken trace is almost always a missing propagation library, a custom HTTP client or a message queue that drops headers.

---

## 5. Running Zipkin Locally

The quickest way to try Zipkin is the official Docker image. It starts with in memory storage, which is perfect for learning.

```bash
docker run -d --name zipkin -p 9411:9411 openzipkin/zipkin:3
curl -s http://localhost:9411/health
```

*Starts Zipkin on port 9411 and checks that it is up.*

```plaintext
{"status":"UP","zipkin":{"status":"UP","details":{"InMemoryStorage{}":{"status":"UP"}}}}
```

You do not need an app to see a trace. Post a span by hand with curl, exactly as a tracer would:

```bash
curl -s -o /dev/null -w '%{http_code}\n' -X POST http://localhost:9411/api/v2/spans \
  -H 'Content-Type: application/json' \
  -d '[{"traceId":"80f198ee56343ba864fe8b2a57d3eff7","id":"05e3ac9a4f6e3b90","name":"post /checkout","kind":"SERVER","timestamp":1764484200000000,"duration":4210000,"localEndpoint":{"serviceName":"checkout"}}]'
```

*Zipkin answers 202 Accepted when it takes the spans.*

```plaintext
202
```

Now query it back through the API. The `minDuration` filter is in microseconds, so 3000000 means slower than 3 seconds.

```bash
curl -s http://localhost:9411/api/v2/services
curl -s 'http://localhost:9411/api/v2/traces?serviceName=checkout&minDuration=3000000&limit=5' \
  | jq -r '.[][] | "\(.localEndpoint.serviceName) \(.name) \(.duration / 1000) ms"'
```

```plaintext
["checkout"]
checkout post /checkout 4210 ms
```

Open `http://localhost:9411/zipkin/` in a browser, pick the service and click Run Query to see the same trace in the UI.

---

## 6. Storage and a Production Setup

In memory storage keeps at most 500,000 spans by default and loses everything on restart. For real traffic Krishna used Elasticsearch. This setup runs with Docker Compose on a laptop; in production the same settings move to Kubernetes or VMs.

```yaml
services:
  elasticsearch:
    image: docker.elastic.co/elasticsearch/elasticsearch:8.15.3
    environment:
      - discovery.type=single-node
      - xpack.security.enabled=false
      - ES_JAVA_OPTS=-Xms1g -Xmx1g
    ports:
      - "9200:9200"
  zipkin:
    image: openzipkin/zipkin:3
    environment:
      - STORAGE_TYPE=elasticsearch
      - ES_HOSTS=http://elasticsearch:9200
      - ES_INDEX_REPLICAS=0
    ports:
      - "9411:9411"
    depends_on:
      - elasticsearch
```

*docker-compose.yml: Zipkin storing spans in a single node Elasticsearch. Security is off only because this is a local lab.*

Zipkin writes spans into daily indexes such as `zipkin-span-2026-11-30`. Zipkin itself does not delete old data, so you set retention in Elasticsearch, for example with an index lifecycle policy that removes indexes after 7 days.

The Dependencies page, which draws which service calls which, needs one more piece with Elasticsearch, Cassandra or MySQL: the `zipkin-dependencies` batch job, usually run once a day as a cron job. With in memory storage the links are computed on the fly.

If your services already use OpenTelemetry, the OpenTelemetry Collector can forward traces to Zipkin:

```yaml
receivers:
  otlp:
    protocols:
      grpc:
        endpoint: 0.0.0.0:4317
      http:
        endpoint: 0.0.0.0:4318
processors:
  batch: {}
exporters:
  zipkin:
    endpoint: http://zipkin:9411/api/v2/spans
service:
  pipelines:
    traces:
      receivers: [otlp]
      processors: [batch]
      exporters: [zipkin]
```

*Collector config: receive OTLP from apps, batch, and export to Zipkin. The zipkin exporter ships in the contrib distribution.*

|  | Zipkin | Jaeger | Grafana Tempo |
|---|---|---|---|
| Started by | Twitter, 2012 | Uber, CNCF graduated | Grafana Labs |
| Default UI or API port | 9411 | 16686 for the UI | 3200 for the API |
| Typical storage | Elasticsearch, Cassandra, MySQL | Elasticsearch, OpenSearch, Cassandra | Object storage such as S3 |
| Native format | Zipkin v2 JSON, B3 headers | OTLP | OTLP, also Zipkin and Jaeger |
| Best fit | Simple setup, Java and Spring shops | Kubernetes teams on OpenTelemetry | Teams already on Grafana |

---

## 7. Krishna's Slow Checkout, Traced

With tracing on in staging at 100% and production at 10%, Krishna filtered for checkout traces slower than 3 seconds. The first trace told the whole story. This is a simplified text view of the waterfall the Zipkin UI drew:

```plaintext
checkout: post /checkout                          4210 ms
  cart: get /cart                                    45 ms
  pricing: post /price                             3480 ms
    pricing -> inventory: get /stock (x12)    about 280 ms each, one after another
  payment: post /charge                             520 ms
  order: post /orders                                88 ms
```

1. **Filter:** service `checkout`, min duration 3s, last 1 hour. Forty traces matched.
2. **Open the slowest:** the waterfall showed pricing taking 3.48 of the 4.21 seconds.
3. **Expand pricing:** twelve CLIENT spans to inventory, each starting only after the previous one ended.
4. **Read the tags:** each call asked for the stock of one item. The release had replaced a batch call with a loop over cart items.
5. **Fix:** the pricing team restored the batch endpoint, so one call fetched stock for all items.
6. **Verify:** new traces showed one inventory span of 310 ms, and checkout p99 dropped back to 850 ms.

> 💡 **What changed**
> 
> No team was lying. Every service really was fast on its own. The bug lived in how pricing called inventory, which no single service log could show. Only a trace that joined all seven services made the twelve sequential calls visible, and the fix took one afternoon instead of another week of meetings.

Cart abandonment went back to its normal level by the weekend, and the ₹6 lakh evening loss disappeared with it.

---

## 8. Common Myths

**✅ Pros**

- Reality: Zipkin is still maintained and works well, and the trace model it popularised is the same one OpenTelemetry uses.
- Reality: reporting is asynchronous and sampled, so overhead on requests is usually tiny.
- Reality: tracing complements logs and metrics; you still need all three.
- Reality: you can trace a few critical paths first and grow coverage over time.

**❌ Cons**

- Myth: Zipkin is old, so its ideas no longer matter.
- Myth: tracing every request will slow production down badly.
- Myth: once you have tracing, you can throw away logs and metrics.
- Myth: tracing is useless until every single service is instrumented.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running in memory storage in production | All traces vanish on every restart | Use Elasticsearch, Cassandra or MySQL |
| Custom HTTP clients without propagation | Traces split into disconnected pieces | Use instrumented clients or forward B3 headers |
| Mixing B3 and W3C formats | Some hops start fresh traces | Pick one propagation format for all services |
| Sampling 100% at high traffic | Storage grows by many GB a day | Sample 5 to 10% and keep errors visible |
| Reading duration as milliseconds | Numbers look 1000 times too large | Zipkin stores microseconds; divide by 1000 |
| No retention policy | Elasticsearch disk fills up | Delete daily zipkin indexes after a set number of days |

---

## 10. Interview Questions on This Topic

Tracing questions usually come up when the role involves microservices or SRE work.

| Question | What a strong answer includes |
|---|---|
| What is distributed tracing? | One request across services, trace ID shared, spans with timing and parents |
| What is a span in Zipkin? | Unit of work with traceId, id, parentId, name, kind, timestamp, duration |
| How does the trace ID cross services? | B3 headers or the single b3 header, injected and extracted by tracers |
| What are Zipkin's components? | Instrumentation, collector, storage, query API and UI on port 9411 |
| How do you keep tracing cheap? | Head based sampling, retention policies, async reporting |

#### A weak answer and a strong one

> Zipkin is a tool that shows logs of microservices in one place so we can debug them.

> Zipkin is a distributed tracing system from Twitter. Each service creates spans with a shared trace ID, passes context in B3 headers, and reports spans asynchronously to the collector on port 9411, which stores them in Elasticsearch. Once, a trace showed a pricing service calling inventory twelve times in a loop, which explained a 4 second checkout. We sampled 10% in production to control storage.

The second answer gets the data model right, explains propagation, names real components, and backs it up with a concrete debugging story.

---

## 11. Try This Today

Everything here is free and runs on your laptop in about 20 minutes.

- **Start Zipkin:** `docker run -d -p 9411:9411 openzipkin/zipkin:3` and open `http://localhost:9411/zipkin/`.
- **Send spans by hand:** post a parent span for `checkout` and two child spans for `pricing` with the same `traceId` and the parent's id as `parentId`.
- **Find it:** search by service, then open the trace and check that the children appear under the parent.
- **Break it:** send one child with a different `traceId` and watch it appear as a separate trace. That is what missing propagation looks like.

---

## 12. Key Takeaways

- Zipkin collects spans from every service and joins them into one trace per request.
- A span has a traceId, id, parentId, name, kind, timestamp and duration in microseconds.
- B3 headers carry the trace context between services; one missing hop breaks the trace.
- The collector, storage, query API and UI all meet on port 9411 by default.
- Use real storage, sampling and retention in production, and trace the critical paths first.
- Next up is **Alert Rules**, which shows how to turn the metrics you collect into alerts that page someone only when something is really wrong.
