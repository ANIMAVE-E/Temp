# Trace Metrics Correlation

*Spring Boot & Microservices › Distributed Tracing*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-31-distributed-tracing/spring-boot-microservices-a-to-z-trace-metrics-correlation

*Trace metrics correlation links a metric spike back to the exact traces since a graph alone shows that latency rose but not which requests caused it.*

![Trace logs correlation covered linking a trace id to raw log lines while trace metrics correlation links a metric spike back to the exact traces since a graph alone shows that latency rose but not which requests caused it](../images/spring-boot-microservices-a-to-z-trace-metrics-correlation/1788326789161-562262026.png)

---

## 1. What is Trace Metrics Correlation?

An exemplar attaches a sample trace id to a metric data point.

A dashboard showing a latency spike can link directly to that exemplar.

Opening the linked trace shows exactly what happened inside one slow request.

> 💡 **Definition**
> 
> Trace metrics correlation is the practice where an exemplar attaches a sample trace id to a metric data point a dashboard showing a latency spike can link directly to that exemplar and opening the linked trace shows exactly what happened inside one slow request.

---

## 2. Why Trace Metrics Correlation Matters

Leaving metrics and traces as two separate disconnected tools forces engineers to manually guess which trace matches a spike.

Attaching exemplar trace ids to metric data points instead lets engineers jump from a graph directly into the causing trace.

### What Exemplar Linking Provides

- A direct path from an aggregate graph to one concrete request
- No manual guessing across a wide time window of candidate traces
- Faster root cause analysis when a dashboard shows a spike
- A single workflow spanning metrics logs and traces together

---

## 3. Analogy: A Seismograph And Field Sensors

Picture a seismograph recording an earthquakes magnitude on a chart where the chart shows that something shook but not where the fault line slipped and field sensors at the exact location reveal what moved underground.

> 💡 **Analogy**
> 
> A seismograph recording an earthquakes magnitude on a chart has the chart show that something shook but not where the fault line slipped. Field sensors at the exact location reveal what moved underground with real detail. Exemplars give a metrics dashboard that same link from the chart down to the exact cause.

![A seismograph recording an earthquakes magnitude on a chart where the chart shows that something shook but not where the fault line slipped and field sensors at the exact location reveal what moved underground](../images/spring-boot-microservices-a-to-z-trace-metrics-correlation/1788326789744-600788900.png)

---

## 4. Core Concepts

A few core ideas define exactly how trace metrics correlation behaves.

### 4.1 Exemplars

An exemplar attaches a sample trace id to a metric data point.

### 4.2 Dashboard Linking

A dashboard showing a latency spike can link directly to that exemplar.

### 4.3 Trace Inspection

Opening the linked trace shows exactly what happened inside one slow request.

![Core metrics correlation ideas including an exemplar attaches a sample trace id to a metric data point a dashboard showing a latency spike can link directly to that exemplar and opening the linked trace shows exactly what happened inside one slow request](../images/spring-boot-microservices-a-to-z-trace-metrics-correlation/1788326790379-390846306.png)

---

## 5. How It Works

A single trace id rides alongside the metric it describes making the two systems directly clickable together.

1. A request completes and its duration is recorded into a histogram
2. The metrics library attaches the current trace id as an exemplar
3. A dashboard renders the histogram with clickable exemplar points
4. An engineer clicks an exemplar and jumps directly into that one trace

![Request completing and its duration being recorded into a histogram the metrics library attaching the current trace id as an exemplar a dashboard rendering the histogram with clickable exemplar points and an engineer clicking an exemplar and jumping directly into that one trace](../images/spring-boot-microservices-a-to-z-trace-metrics-correlation/1788326790958-837865850.png)

---

## 6. Architecture & Components

Exemplar support requires cooperation between the metrics library the metrics backend and the dashboard tool.

- A metrics library capable of attaching exemplars to histogram buckets
- A metrics backend that stores exemplars alongside aggregate data
- A dashboard tool that renders exemplars as clickable points
- A tracing backend that resolves the linked trace id on click

| Correlation Choice | Tradeoff |
|---|---|
| Leaving metrics and traces as two separate disconnected tools | Forces engineers to manually guess which trace matches a spike |
| Attaching exemplar trace ids to metric data points instead | Lets engineers jump from a graph directly into the causing trace |

---

## 7. Setup & Configuration

Enabling exemplars in Micrometer needs only a histogram flag alongside the existing tracing setup.

**yaml**

```yaml
management:
  metrics:
    distribution:
      percentiles-histogram:
        http.server.requests: true
```

This exact configuration enables histogram buckets for request duration which is required before exemplars can attach to any data point.

---

## 8. Basic Implementation

Querying a metrics backend that supports exemplars returns the sample trace id alongside the aggregate value.

**bash**

```bash
curl -s http://prometheus:9090/api/v1/query?query=http_server_requests_seconds_bucket
```

This exact query returns histogram buckets whose exemplar fields carry the trace id of a sample request falling into that bucket.

---

## 9. Advanced Concepts

Choosing disconnected tools versus exemplar linked tools changes how quickly a spike on a graph turns into a root cause.

### 9.1 Disconnected Tools

Leaving metrics and traces as two separate disconnected tools forces engineers to manually guess which trace matches a spike.

### 9.2 Exemplar Linked Tools

Attaching exemplar trace ids to metric data points instead lets engineers jump from a graph directly into the causing trace.

![Leaving metrics and traces as two separate disconnected tools forcing engineers to manually guess which trace matches a spike compared to attaching exemplar trace ids to metric data points instead which lets engineers jump from a graph directly into the causing trace](../images/spring-boot-microservices-a-to-z-trace-metrics-correlation/1788326791540-758337550.png)

---

## 10. Practical / Real-World Usage

Chasing a latency spike on a dashboard shows exactly how an exemplar click turns a vague graph into a concrete cause.

- A latency dashboard shows a sharp spike during a five minute window
- An engineer clicks an exemplar point sitting inside that spike
- The linked trace reveals a slow downstream call causing the spike
- A fix targets that exact downstream dependency without wider guessing

![Latency dashboard showing a sharp spike during a five minute window an engineer clicking an exemplar point sitting inside that spike and the linked trace revealing a slow downstream call causing the spike](../images/spring-boot-microservices-a-to-z-trace-metrics-correlation/1788326792107-985880364.png)

---

## 11. Error Handling & Troubleshooting

Most exemplar issues trace back to disabled histograms an unsupported metrics backend or a dashboard missing exemplar rendering.

| Problem | Likely Cause | Fix |
|---|---|---|
| Exemplars never appear on the graph | Histogram buckets were never enabled for that metric | Enable percentiles histogram for the relevant metric |
| Exemplars exist but the dashboard cannot render them | The dashboard tool lacks exemplar support enabled | Enable exemplar rendering in the dashboard configuration |
| Clicking an exemplar opens the wrong trace | The metrics backend and tracing backend trace ids do not match formats | Verify both backends use the same trace id format |
| Only a few metrics show exemplars | Exemplars were enabled selectively rather than platform wide | Enable exemplar support consistently across all key metrics |

> **Note**
> 
> Trace metrics correlation only closes the loop when the metrics backend the tracing backend and the dashboard tool all agree on the same trace id format.

---

## 12. Testing Performance & Security

### Testing

Verify a known slow request produces an exemplar that links back to its own trace on the dashboard.

### Performance

Exemplars add a small fixed overhead per histogram bucket and stay cheap even at high request volume.

### Security

Exemplar trace ids are safe to expose in dashboards since they carry no sensitive request data on their own.

---

## 13. Best Practices

- Enable histogram buckets for every metric that needs exemplars
- Verify metrics and tracing backends agree on trace id format
- Enable exemplar rendering across every relevant dashboard
- Use exemplars as the first step when chasing a latency spike
- Keep metrics logs and traces working together as one workflow

### Key Takeaway

1. Trace metrics correlation links a metric spike to its causing trace
2. Exemplars attach a sample trace id directly to a metric data point
3. This closes the loop between dashboards logs and traces together
4. This completes Module 31 on distributed tracing across the platform

