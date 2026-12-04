# Zipkin

*Spring Boot & Microservices › Distributed Tracing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-31-distributed-tracing/spring-boot-microservices-a-to-z-zipkin

*Zipkin is one concrete backend that stores and visualizes traces submitted to it and it has been a widely used tracing backend since long before OpenTelemetry existed as a standard.*

![Opentelemetry covered the vendor neutral standard for telemetry data while zipkin is one concrete backend that stores and visualizes traces submitted to it since it has been a widely used tracing backend since long before opentelemetry existed](../images/spring-boot-microservices-a-to-z-zipkin/1788326237741-957882100.png)

---

## 1. What is Zipkin?

A Zipkin server receives spans over an HTTP api.

It stores those spans in a configured storage backend.

Its web UI lets anyone search and visualize completed traces.

> 💡 **Definition**
> 
> Zipkin is a tracing backend that receives spans over an HTTP api stores them in a configured storage backend and provides a web UI for searching and visualizing completed traces.

---

## 2. Why Zipkin Matters

Running Zipkin with its default in memory storage in production loses every stored trace the moment the server restarts or crashes.

Backing Zipkin with a durable storage backend instead keeps historical traces available across restarts and outages.

### What A Durable Zipkin Setup Provides

- Historical traces that survive server restarts and outages
- A mature battle tested backend with broad ecosystem support
- A simple web UI accessible without special training
- Straightforward integration through the Micrometer Tracing Brave bridge

---

## 3. Analogy: A Film Developing Lab

Picture a film developing lab that turns raw negatives into viewable prints where raw span data arrives and the lab processes it into a viewable form and anyone can then browse the finished prints through a simple interface.

> 💡 **Analogy**
> 
> A film developing lab that turns raw negatives into viewable prints has raw span data arrive and the lab process it into a viewable form. Anyone can then browse the finished prints through a simple interface without needing technical skill. Zipkin turns raw spans into a browsable trace that same accessible way.

![A film developing lab that turns raw negatives into viewable prints where raw span data arrives and the lab processes it into a viewable form and anyone can then browse the finished prints through a simple interface](../images/spring-boot-microservices-a-to-z-zipkin/1788326239069-490909084.png)

---

## 4. Core Concepts

A few core ideas define exactly how Zipkin behaves.

### 4.1 Receiving Spans

A Zipkin server receives spans over an HTTP api.

### 4.2 Storing Spans

It stores those spans in a configured storage backend.

### 4.3 Searching And Visualizing

Its web UI lets anyone search and visualize completed traces.

![Core zipkin ideas including a zipkin server receives spans over an http api it stores those spans in a configured storage backend and its web ui lets anyone search and visualize completed traces](../images/spring-boot-microservices-a-to-z-zipkin/1788326239693-723999881.png)

---

## 5. How It Works

Spans reported by every service flow into Zipkin where they are grouped and made searchable.

1. A service finishes a span and reports it to the Zipkin endpoint
2. Zipkin receives the span and persists it to its storage backend
3. Spans sharing the same trace id are grouped together automatically
4. An engineer searches the Zipkin UI and views the assembled trace

![Service finishing a span and reporting it to the zipkin endpoint zipkin receiving the span and persisting it to its storage backend spans sharing the same trace id being grouped together automatically and an engineer searching the zipkin ui and viewing the assembled trace](../images/spring-boot-microservices-a-to-z-zipkin/1788326240700-892560378.png)

---

## 6. Architecture & Components

Zipkin combines a collection api storage and a search UI into one deployable server.

- A collection endpoint accepting spans from reporting services
- A pluggable storage backend such as in memory Cassandra or Elasticsearch
- A query api used by both the UI and external tools
- A web UI for searching and visualizing traces

| Storage Choice | Tradeoff |
|---|---|
| Running Zipkin with its default in memory storage in production | Loses every stored trace the moment the server restarts or crashes |
| Backing Zipkin with a durable storage backend instead | Keeps historical traces available across restarts and outages |

---

## 7. Setup & Configuration

Reporting spans to Zipkin requires only pointing the reporter at the server's endpoint.

**yaml**

```yaml
management:
  zipkin:
    tracing:
      endpoint: http://zipkin-server:9411/api/v2/spans
```

This exact configuration sends every finished span to the Zipkin server running at the configured address.

---

## 8. Basic Implementation

Running Zipkin backed by Elasticsearch is a common durable storage choice for production.

**yaml**

```yaml
STORAGE_TYPE: elasticsearch
ES_HOSTS: http://elasticsearch:9200
```

This exact environment configuration runs the Zipkin server against a durable Elasticsearch cluster instead of ephemeral in memory storage.

---

## 9. Advanced Concepts

Choosing ephemeral in memory storage versus a durable backend dramatically affects whether historical traces survive an outage.

### 9.1 In Memory Storage

Running Zipkin with its default in memory storage in production loses every stored trace the moment the server restarts or crashes.

### 9.2 Durable Storage

Backing Zipkin with a durable storage backend instead keeps historical traces available across restarts and outages.

![Running zipkin with its default in memory storage in production losing every stored trace the moment the server restarts or crashes compared to backing zipkin with a durable storage backend instead keeping historical traces available across restarts and outages](../images/spring-boot-microservices-a-to-z-zipkin/1788326241415-195857815.png)

---

## 10. Practical / Real-World Usage

Investigating a support ticket by trace id shows exactly how Zipkin's UI speeds up debugging.

- An engineer receives a trace id from a customer support ticket
- They paste it into the Zipkin search box and open the matching trace
- The full waterfall of spans appears showing exactly where time was spent
- The root cause is identified without touching any raw log files

![Engineer receiving a trace id from a customer support ticket with them pasting it into the zipkin search box and opening the matching trace so the full waterfall of spans appears showing exactly where time was spent](../images/spring-boot-microservices-a-to-z-zipkin/1788326242065-663377702.png)

---

## 11. Error Handling & Troubleshooting

Most Zipkin issues trace back to a reporting endpoint mismatch or storage that cannot handle the traffic volume.

| Problem | Likely Cause | Fix |
|---|---|---|
| Spans never appear in Zipkin | The reporting endpoint is misconfigured or unreachable | Verify the Zipkin endpoint address and network connectivity |
| Historical traces disappear after a restart | Zipkin is running with ephemeral in memory storage | Configure a durable storage backend for production use |
| The UI becomes slow under heavy search load | Storage was not sized for the platform's real trace volume | Scale the storage backend to match actual trace volume |
| Some traces show incomplete spans | Not every service was reporting spans to the same Zipkin instance | Verify all services point at the same Zipkin endpoint |

> **Note**
> 
> Zipkin only preserves useful historical data when it runs against a durable storage backend rather than the default in memory option.

---

## 12. Testing Performance & Security

### Testing

Verify a request touching several services produces a complete trace visible in the Zipkin UI.

### Performance

Storage backend choice directly affects Zipkin's ability to handle high trace volume without dropping data.

### Security

The Zipkin UI and collection endpoint should stay restricted to the internal network only.

---

## 13. Best Practices

- Back Zipkin with durable storage for any production deployment
- Restrict Zipkin access to the internal network only
- Scale storage to match real observed trace volume
- Verify every service points at the same Zipkin endpoint
- Monitor Zipkin's own health as a critical observability dependency

### Key Takeaway

1. Zipkin is a mature widely used tracing backend with a simple web UI
2. It receives stores and lets engineers search and visualize traces
3. Durable storage is essential for retaining historical traces in production
4. The next topic covers Jaeger another popular tracing backend option

