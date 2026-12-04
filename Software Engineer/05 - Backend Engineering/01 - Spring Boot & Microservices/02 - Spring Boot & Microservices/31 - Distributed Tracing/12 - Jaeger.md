# Jaeger

*Spring Boot & Microservices › Distributed Tracing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-31-distributed-tracing/spring-boot-microservices-a-to-z-jaeger

*Jaeger is another popular tracing backend originally built at Uber and it is now a widely adopted CNCF project with strong Kubernetes integration.*

![Zipkin covered one mature tracing backend with broad ecosystem support while jaeger is another popular tracing backend originally built at uber since it is now a widely adopted cncf project with strong kubernetes integration](../images/spring-boot-microservices-a-to-z-jaeger/1788326329525-281934574.png)

---

## 1. What is Jaeger?

An agent runs next to each service and forwards spans locally.

A collector receives spans from every agent and writes them to storage.

A query service and UI let engineers search and view traces.

> 💡 **Definition**
> 
> Jaeger is a distributed tracing backend where an agent runs next to each service and forwards spans locally a collector receives spans from every agent and writes them to storage and a query service and UI let engineers search and view traces.

---

## 2. Why Jaeger Matters

Sending every span directly from each service to the collector creates tight coupling and adds network latency to every request.

Routing spans through a local agent first instead keeps service code simple and batches traffic efficiently.

### What Jaeger's Architecture Provides

- Simple client code since services only talk to a local agent
- Efficient batching of spans before they reach the collector
- Strong native integration with Kubernetes environments
- A rich UI for filtering and comparing traces across services

---

## 3. Analogy: An Air Traffic Control Tower

Picture an air traffic control tower tracking every flight across a wide region where each flight reports its position continuously to the tower and controllers see the full picture of traffic across many routes at once.

> 💡 **Analogy**
> 
> An air traffic control tower tracking every flight across a wide region has each flight report its position continuously to the tower. Controllers see the full picture of traffic across many routes at once from a single vantage point. Jaeger gives engineers that same full picture across many services.

![An air traffic control tower tracking every flight across a wide region where each flight reports its position continuously to the tower and controllers see the full picture of traffic across many routes at once](../images/spring-boot-microservices-a-to-z-jaeger/1788326330374-559277117.png)

---

## 4. Core Concepts

A few core ideas define exactly how Jaeger behaves.

### 4.1 The Local Agent

An agent runs next to each service and forwards spans locally.

### 4.2 The Collector

A collector receives spans from every agent and writes them to storage.

### 4.3 Query And UI

A query service and UI let engineers search and view traces.

![Core jaeger ideas including an agent runs next to each service and forwards spans locally a collector receives spans from every agent and writes them to storage and a query service and ui let engineers search and view traces](../images/spring-boot-microservices-a-to-z-jaeger/1788326331298-582439461.png)

---

## 5. How It Works

A span travels through the agent and collector before it becomes part of a searchable trace.

1. A service emits a span to its local Jaeger agent
2. The agent batches spans and forwards them to the collector
3. The collector validates and writes spans into the storage backend
4. The query service assembles stored spans into traces for the UI

![Service emitting a span to its local jaeger agent the agent batching spans and forwarding them to the collector the collector validating and writing spans into the storage backend and the query service assembling stored spans into traces for the ui](../images/spring-boot-microservices-a-to-z-jaeger/1788326332769-958544366.png)

---

## 6. Architecture & Components

Jaeger separates collection storage and querying into distinct deployable pieces.

- A lightweight agent deployed alongside each service instance
- A collector that validates and persists incoming spans
- A pluggable storage backend such as Elasticsearch or Cassandra
- A query service and web UI for exploring traces

| Routing Choice | Tradeoff |
|---|---|
| Sending every span directly from each service to the collector | Creates tight coupling and adds network latency to every request |
| Routing spans through a local agent first instead | Keeps service code simple and batches traffic efficiently |

---

## 7. Setup & Configuration

Reporting spans to Jaeger through OpenTelemetry needs only an exporter endpoint pointed at the collector.

**yaml**

```yaml
management:
  otlp:
    tracing:
      endpoint: http://jaeger-collector:4318/v1/traces
```

This exact configuration sends every finished span through the OTLP exporter to the Jaeger collector.

---

## 8. Basic Implementation

Running the Jaeger all in one image is a common way to try Jaeger locally before a full production rollout.

**bash**

```bash
docker run -p 16686:16686 -p 4318:4318 jaegertracing/all-in-one:latest
```

This exact command starts a single Jaeger instance combining the agent collector storage and UI for local testing.

---

## 9. Advanced Concepts

Choosing direct reporting versus an intermediate agent changes coupling latency and operational simplicity.

### 9.1 Direct Reporting

Sending every span directly from each service to the collector creates tight coupling and adds network latency to every request.

### 9.2 Agent Based Reporting

Routing spans through a local agent first instead keeps service code simple and batches traffic efficiently.

![Sending every span directly from each service to the collector creating tight coupling and adding network latency to every request compared to routing spans through a local agent first instead which keeps service code simple and batches traffic efficiently](../images/spring-boot-microservices-a-to-z-jaeger/1788326333795-144298109.png)

---

## 10. Practical / Real-World Usage

Chasing a latency spike on a dashboard shows exactly how Jaeger's filtering speeds up root cause analysis.

- Latency spikes appear on a dashboard for one particular endpoint
- An engineer opens the Jaeger UI and filters traces by that endpoint
- The slowest span in the waterfall points directly to the root cause
- A targeted fix is shipped without guessing across the whole system

![Latency spikes appearing on a dashboard for one particular endpoint an engineer opening the jaeger ui and filtering traces by that endpoint and the slowest span in the waterfall pointing directly to the root cause](../images/spring-boot-microservices-a-to-z-jaeger/1788326334614-848347072.png)

---

## 11. Error Handling & Troubleshooting

Most Jaeger issues trace back to a misconfigured agent address or a collector that cannot keep up with span volume.

| Problem | Likely Cause | Fix |
|---|---|---|
| Spans never reach the collector | The agent or exporter endpoint is misconfigured | Verify the agent and collector addresses match the deployment |
| The collector drops spans under load | Storage cannot keep up with the incoming span volume | Scale the storage backend or add collector replicas |
| Traces show gaps between services | One service is not exporting spans to Jaeger at all | Verify every service has tracing instrumentation enabled |
| The UI shows stale results | The query service is pointed at the wrong storage instance | Verify the query service storage configuration matches the collector |

> **Note**
> 
> Jaeger only stays reliable in production when the collector and storage layer are sized for real traffic volume rather than default local settings.

---

## 12. Testing Performance & Security

### Testing

Verify a request touching several services produces a complete trace visible in the Jaeger UI.

### Performance

Agent based batching keeps per request overhead low even as span volume grows across the platform.

### Security

The Jaeger UI and collector endpoint should stay restricted to the internal network only.

---

## 13. Best Practices

- Deploy an agent alongside every service rather than reporting directly
- Scale the collector and storage to match real span volume
- Restrict Jaeger access to the internal network only
- Verify every service has tracing instrumentation enabled
- Monitor collector health as a critical observability dependency

### Key Takeaway

1. Jaeger is a CNCF tracing backend with strong Kubernetes integration
2. An agent collector and query service form its core architecture
3. Agent based reporting keeps service code simple and batches traffic
4. The next topic covers trace sampling and controlling collection volume

