# Jaeger (Concept)

*Monitoring & Logging › Distributed Tracing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-jaeger-concept

Kiara was a DevOps engineer at a bus and train ticket booking startup in Bengaluru. Every morning at 10 AM, when Tatkal train bookings opened, around 12,000 people tried to book in 15 minutes. For the last three weeks, the booking confirm step had slowed to a p99 of 7 seconds during that window, and about 9 percent of users gave up. Each failed morning cost an estimated ₹6 lakh in lost bookings.

The team had already instrumented every service with OpenTelemetry and sent spans to Jaeger. The trouble was the Jaeger itself: a single all in one container on one VM, storing traces in memory. At 10 AM it filled up, crashed and restarted, so by the time anyone looked at 10:20, every trace from the slow window was gone. Kiara had tracing on paper and nothing to read when it mattered. Fixing that meant understanding how Jaeger actually works.

![Map of this topic. A black header node labelled Jaeger (Concept) points to a dashed box with six parts. Yellow: what Jaeger is, open source tracing. Yellow: finding slow traces, with search, timeline and API. White: how it is built, v2 on the Collector. White: sampling, remote strategies. White: storage, from memory to OpenSearch. Grey: interviews, what they ask.](../images/monitoring-logging-jaeger-concept/1796026556941-224474069.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Jaeger Actually Is

> 💡 **In one line**
> 
> Jaeger is an open source, CNCF graduated distributed tracing backend that receives spans, stores them in a database of your choice and gives you a UI and API to search traces, read their timelines and see how services depend on each other.

Jaeger was built at Uber in 2015, open sourced in 2017 and graduated in the CNCF in 2019. In the last topic you saw that OpenTelemetry produces and ships telemetry but does not store it. Jaeger is one of the most common places that data lands, especially for teams that want a free, self hosted tracing tool.

Jaeger does only traces. It does not store metrics or logs, and it does not replace Prometheus or Loki. Its job is narrow: keep spans, find them fast, and show them well.

| Backend | Type | Storage | Good fit |
|---|---|---|---|
| Jaeger | Open source, CNCF | Elasticsearch, OpenSearch, Cassandra, Badger, memory | Self hosted tracing with a mature UI |
| Grafana Tempo | Open source, Grafana Labs | Object storage such as S3 | Cheap long retention, Grafana users |
| Zipkin | Open source, older | Elasticsearch, Cassandra, MySQL, memory | Simple setups, B3 based systems |
| AWS X-Ray | Managed AWS service | Managed by AWS | Teams fully on AWS |

---

## 2. How Jaeger Is Built

The current major version, **Jaeger v2**, released in November 2024, is built on the OpenTelemetry Collector framework. Jaeger is now one binary, `jaeger`, and a YAML file decides which role it plays. The older v1 binaries (jaeger-agent, jaeger-collector, jaeger-query, jaeger-ingester) are deprecated, so new setups should start on v2.

![Inside one Jaeger v2 process, in two rows. First row, left to right: the otlp receiver on ports 4317 and 4318. The batch processor groups spans. The storage exporter, highlighted in yellow, writes spans. Second row, left to right: the jaeger_storage extension, highlighted in yellow, configured for memory, Elasticsearch or Cassandra. The jaeger_query extension serves the search API. In black, the Jaeger UI on port 16686.](../images/monitoring-logging-jaeger-concept/1796026557850-7818324.png)

*Jaeger v2 is an OpenTelemetry Collector with Jaeger's storage and query parts added as extensions.*

| Role | What it does | Main ports |
|---|---|---|
| Collector | Receives spans, mostly as OTLP, and writes them to storage or Kafka | 4317 gRPC, 4318 HTTP |
| Query | Serves the search API and the web UI | 16686 HTTP UI and API, 16685 gRPC |
| Ingester | Reads spans from Kafka and writes them to storage | None for clients |
| All in one | All roles in one process, for labs and small setups | All of the above |

Because v2 is a Collector inside, it accepts OTLP natively. You do not need a Jaeger specific exporter or client library in your apps, which is why the old Jaeger clients were retired in favour of OpenTelemetry SDKs.

---

## 3. Running Jaeger for Learning

The quickest start is the all in one image with in memory storage.

```bash
docker run --rm --name jaeger \
  -p 16686:16686 -p 4317:4317 -p 4318:4318 \
  jaegertracing/jaeger:2.4.0
```

*Open http://localhost:16686 for the UI and point any OTel SDK at localhost:4317.*

That default stores traces in memory, which is exactly what Kiara had in production. To see what it really does, here is a v2 configuration that matches it. Every Jaeger v2 config has the same shape as a Collector config, plus Jaeger's two extensions.

```yaml
service:
  extensions: [jaeger_storage, jaeger_query]
  pipelines:
    traces:
      receivers: [otlp]
      processors: [batch]
      exporters: [jaeger_storage_exporter]

extensions:
  jaeger_storage:
    backends:
      main_store:
        memory:
          max_traces: 100000
  jaeger_query:
    storage:
      traces: main_store

receivers:
  otlp:
    protocols:
      grpc:
        endpoint: 0.0.0.0:4317
      http:
        endpoint: 0.0.0.0:4318

processors:
  batch:

exporters:
  jaeger_storage_exporter:
    trace_storage: main_store
```

*jaeger-memory.yaml. The exporter and the query extension both point at the same named backend, main_store.*

> **Note**
> 
> In memory storage keeps at most max_traces traces and loses everything on restart. It is perfect for a laptop and wrong for production, however big you make the VM.

---

## 4. Storage Backends and Retention

Storage is the biggest production decision in Jaeger. Spans are small, but there are a lot of them: Kiara's 14 services produced about 40 million spans a day even at 20 percent sampling.

| Storage | Where it fits | Watch out for |
|---|---|---|
| Memory | Labs and demos | Lost on restart, limited by RAM |
| Badger | One node, small teams | Local disk only, no horizontal scaling |
| Elasticsearch or OpenSearch | Most production setups, rich tag search | Cluster sizing and index cleanup |
| Cassandra | Very high write volume | Harder to run, weaker ad hoc search |
| Remote storage over gRPC | Other databases through a plugin | Depends on the plugin's maturity |

Kiara chose OpenSearch, because the company already ran a small OpenSearch cluster for logs. Jaeger talks to it with the same `elasticsearch` or `opensearch` backend block. This is the storage part of the new config.

```yaml
extensions:
  jaeger_storage:
    backends:
      main_store:
        opensearch:
          server_urls:
            - http://opensearch.observability:9200
          indices:
            index_prefix: jaeger-main
            spans:
              date_layout: "2006-01-02"
              rollover_frequency: day
              shards: 3
              replicas: 1
  jaeger_query:
    storage:
      traces: main_store
```

*Jaeger writes one span index per day, such as jaeger-main-jaeger-span-2026-11-30. The odd date layout is Go's reference date format.*

Daily indices make retention simple: you delete whole indices older than N days. Jaeger ships an index cleaner tool you can run as a daily cron job, or you can use an index lifecycle policy in Elasticsearch or OpenSearch. Kiara kept 7 days.

#### Adding Kafka for traffic spikes

A 10 AM spike can write faster than the database can index. Putting Kafka between the collector and storage lets spans wait safely in a queue while the ingester catches up.

![A production Jaeger layout in two rows. First row, left to right: OpenTelemetry Collectors from every service. The Jaeger collector receives OTLP. A Kafka topic, highlighted in yellow, absorbs spikes. Second row, left to right: the Jaeger ingester reads from Kafka. OpenSearch, highlighted in yellow, stores daily span indices. In black, Jaeger query serves the UI for engineers.](../images/monitoring-logging-jaeger-concept/1796026558750-960294819.png)

*Kafka turns a 10 AM write spike into a short delay instead of lost spans.*

---

## 5. Finding a Slow Trace

The Jaeger UI has a few views worth knowing well.

- **Search:** pick a service and operation, add tags such as `http.response.status_code=503`, set Min Duration to 2s and a time range.
- **Trace timeline:** the waterfall of spans, where the long bar or the gap between bars usually points at the problem.
- **Compare:** put a fast and a slow trace of the same operation side by side to see which spans differ.
- **System Architecture:** a service dependency graph built from traces. With Elasticsearch, OpenSearch or Cassandra it needs a separate dependencies job to compute it.
- **Monitor:** service level request rate, error rate and latency, which Jaeger reads from a Prometheus compatible store fed by the spanmetrics connector.

The same search works over HTTP, which is handy in scripts. This is the internal JSON API the UI uses, so treat it as convenient rather than a stable contract; Jaeger also offers an api/v3 for programmatic use.

```bash
curl -s 'http://localhost:16686/api/traces?service=booking-api&operation=POST%20/bookings/confirm&minDuration=2s&lookback=1h&limit=5' \
  | jq -r '.data[] | "\(.traceID) \(.spans | length) spans \((([.spans[].duration] | max) / 1000) | floor) ms"'
```

*Durations in this API are in microseconds, so dividing by 1000 gives milliseconds.*

Against Kiara's staging Jaeger after a load test, the output looked like this; your IDs and numbers will differ.

```plaintext
3f9a1c7e5b2d48e6a0c4f1b9d7e2a5c3 27 spans 6894 ms
8b2e4d6f1a3c5e7b9d0f2a4c6e8b1d3f 27 spans 6712 ms
c1d3e5f7a9b0c2d4e6f8a1b3c5d7e9f0 25 spans 4521 ms
0e2c4a6b8d1f3e5a7c9b2d4f6a8c0e1b 27 spans 6640 ms
5a7c9e1b3d5f7a9c2e4b6d8f0a1c3e5d 26 spans 2210 ms
```

---

## 6. Sampling Strategies Jaeger Serves

Jaeger can also tell your SDKs how much to sample. The collector serves **remote sampling** strategies, either from a file you write or adaptively, where Jaeger adjusts each operation's rate to hit a target number of traces per second. OpenTelemetry SDKs that support it, such as the Java agent, read these when you set `OTEL_TRACES_SAMPLER=parentbased_jaeger_remote`.

```json
{
  "default_strategy": {
    "type": "probabilistic",
    "param": 0.1
  },
  "service_strategies": [
    {
      "service": "booking-api",
      "type": "probabilistic",
      "param": 0.5,
      "operation_strategies": [
        {
          "operation": "GET /health",
          "type": "probabilistic",
          "param": 0.0
        }
      ]
    }
  ]
}
```

*A file based strategy: 10 percent by default, 50 percent for booking-api, and no health check traces at all.*

The big advantage is control without redeploys. Kiara could raise booking-api to 100 percent for the 10 AM window while debugging, then turn it back down.

---

## 7. Kiara's Tatkal Hour, Traced

1. **Replace the single container:** two Jaeger collectors and one query instance on Kubernetes, all v2.
2. **Move storage to OpenSearch:** daily span indices with 7 day retention, so traces survive restarts.
3. **Add Kafka:** the morning spike went into a Kafka topic, and two ingesters drained it within a minute.
4. **Sample smarter:** health checks dropped to zero, booking-api went to 100 percent between 9:55 and 10:30.
5. **Search the next morning:** slow confirm traces at 6.8 seconds all showed the seat lock call to a partner operator API retrying three times with a 2 second timeout.
6. **Fix and confirm:** the team cut the timeout to 800 ms with one retry and a circuit breaker. Two days later p99 was 1.4 seconds and drop offs fell to under 2 percent.

> 💡 **What changed**
> 
> The services and the instrumentation stayed the same. Jaeger stopped being a demo container and became a real system with durable storage, a buffer for spikes and sampling Kiara could steer. Only then could the traces answer the 10 AM question.

---

## 8. Common Myths

**✅ Pros**

- Reality: Jaeger v2 accepts OTLP, so apps use OpenTelemetry SDKs, not Jaeger clients.
- Reality: Jaeger stores and shows traces only; metrics and logs need other tools.
- Reality: all in one with memory storage is for labs; production needs durable storage.
- Reality: the dependency graph with Elasticsearch, OpenSearch or Cassandra needs a separate job.

**❌ Cons**

- Myth: you must add a Jaeger library to every service.
- Myth: Jaeger is a full observability platform.
- Myth: the all in one image is fine for production if the VM is big.
- Myth: the service graph always appears on its own.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Memory storage in production | All traces vanish on every restart | Use OpenSearch, Elasticsearch or Cassandra |
| No index cleanup | The search cluster fills its disk in weeks | Delete daily indices older than N days |
| Starting new setups on v1 binaries | Deprecated components and old docs | Start on Jaeger v2 with a YAML config |
| Exposing port 16686 to the internet | Anyone can read traces with URLs and IDs | Keep the UI private behind VPN or an auth proxy |
| Same sampling for every service | Health checks flood storage, rare flows go missing | Use per service and per operation strategies |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Jaeger? | CNCF graduated tracing backend; stores, searches and visualises traces |
| How is Jaeger v2 different from v1? | Built on the OTel Collector, one binary with YAML roles, OTLP native |
| Which storage would you pick? | Memory or Badger for labs, OpenSearch or Elasticsearch for most production, Cassandra for huge writes |
| Why put Kafka in front of storage? | Buffers spikes, collector and ingester scale separately, no lost spans |
| How does remote sampling work? | Collector serves strategies; SDKs use the jaeger_remote sampler |

#### A weak answer and a strong one

> Jaeger is a UI where we can see traces of our microservices.

> Jaeger is a CNCF graduated tracing backend. Version 2 is built on the OpenTelemetry Collector, so it takes OTLP directly, with storage and query added as extensions. We ran collectors, Kafka, ingesters and OpenSearch with daily indices and 7 day retention, and used remote sampling to trace 100 percent of bookings during our 10 AM peak. That is how we found a partner API retry loop adding 5 seconds.

The second answer shows architecture, storage trade offs and a real problem found with it.

---

## 11. Try This Today

About 30 minutes with Docker. Everything is free.

- **Start Jaeger:** run the docker command from section 3 and open localhost:16686.
- **Generate traces:** run `docker run --rm ghcr.io/open-telemetry/opentelemetry-collector-contrib/telemetrygen:v0.115.0 traces --otlp-insecure --otlp-endpoint host.docker.internal:4317 --traces 50 --service demo-api` and find demo-api in the Search page.
- **Find the slow one:** point the Flask app from the OpenTelemetry Basics exercise at this Jaeger, call its slow route a few times and search with Min Duration 1s.
- **Compare:** select a fast and a slow trace and press Compare.
- **Script it:** run the curl and jq command from section 5 against your own Jaeger.

---

## 12. Key Takeaways

- Jaeger is a CNCF graduated, open source backend that stores, searches and visualises traces.
- Jaeger v2 is built on the OpenTelemetry Collector and accepts OTLP on 4317 and 4318, with the UI on 16686.
- Memory storage is for labs; production uses OpenSearch, Elasticsearch or Cassandra with retention.
- Kafka between collector and storage absorbs spikes, and remote sampling lets you steer volume without redeploys.
- Search, timeline and compare views turn a slow request into a specific slow span.
- Next up is **Zipkin (Concept)**, which covers the older open source tracer, its B3 headers and how it compares with Jaeger.
