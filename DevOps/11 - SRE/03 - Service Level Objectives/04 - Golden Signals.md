# Golden Signals

*SRE › Service Level Objectives*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-golden-signals

Om was one of three SREs at a food delivery startup in Hyderabad. The Grafana setup had grown for four years: 140 panels across 11 dashboards, and 60 alerts on CPU, memory and disk for every host. On call meant getting paged at 3 AM because a batch server hit 85% CPU, which happened almost every night and never mattered.

Then came a Friday at 8:40 PM, peak dinner time. The payment provider slowed down, the checkout service ran out of worker threads waiting on it, and about 12% of orders failed with an error screen. Every host dashboard stayed green: CPU at 35%, memory fine, disks half empty. Nobody was paged. Om found out 18 minutes later from angry posts on social media. Around 1,900 orders had failed, close to ₹8 lakh in lost order value, and the support team had a long weekend.

In the review, the question was simple. With 60 alerts and 140 panels, why did nothing tell the team that users could not pay? The answer led Om to a short section of Google's SRE book and an idea called the **golden signals**.

![Map of this topic. At the top is Golden Signals, pointing to six parts. What they are, four questions about users. Symptoms, not causes, alert on what users feel. RED and USE, two close cousins. Where the data comes from, the app, ingress and load balancer. Om's dinner rush, green hosts and failing orders. And interview questions, what they really ask.](../images/sre-golden-signals/1796024909171-449263535.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Golden Signals Are

> 💡 **In one line**
> 
> Golden signals are the four measurements, latency, traffic, errors and saturation, that tell you whether a user facing service is healthy from the user's point of view, and they are the first things you monitor and alert on.

The idea comes from the chapter on monitoring distributed systems in Google's *Site Reliability Engineering* book. The advice is that if you can only measure four things about a user facing system, measure these four. They are called golden because they are the smallest set that still catches most real problems.

Each signal answers one plain question:

- **Latency:** how long do requests take, and are successful and failed requests both counted separately?
- **Traffic:** how much demand is the service handling right now?
- **Errors:** what share of requests fail, either loudly with a 5xx or quietly with a wrong answer?
- **Saturation:** how full is the service, and how close is it to the limit where things slow down?

This topic is about the idea and how to use it. The next topic takes each of the four signals in depth, with instrumentation code and queries for each one.

---

## 2. Symptoms, Not Causes

Om's old alerts all watched *causes*: CPU, memory, disk. Golden signals watch *symptoms*: what users actually feel. A cause can be bad without hurting users, like a batch server at 85% CPU. And users can be hurt with no cause alert firing, like the thread pool waiting on a slow payment provider.

![Top to bottom flow. Users place orders, about 900 per minute. These reach the ingress and checkout API, highlighted in yellow, where golden signals are measured. From there one arrow goes to a symptom alert, shown in black, that pages on call in 2 minutes. Another arrow goes down to the services and database, where causes live, and below that to host metrics, CPU, memory and disk, shown in grey.](../images/sre-golden-signals/1796024910383-42108465.png)

*Measure and alert where users meet the system. Cause metrics are for digging in after the page.*

|  | Symptom based (golden signals) | Cause based |
|---|---|---|
| Example | 2% of checkout requests return 5xx | Host CPU above 85% |
| Does it mean users are hurt? | Yes, almost always | Maybe, often not |
| Good for paging? | Yes | Rarely, mostly dashboards |
| Catches unknown failures? | Yes, any failure users feel shows up | Only failures you predicted |
| Used for | Alerting and SLOs | Debugging after the alert |

> Page a human for what users feel. Keep the cause metrics for the investigation.

---

## 3. Golden Signals, RED and USE

Two other well known methods overlap with golden signals. You will hear all three names in interviews and in real teams.

| Method | Signals | Best for | Introduced by |
|---|---|---|---|
| Golden signals | Latency, traffic, errors, saturation | Any user facing service | Google SRE book |
| RED | Rate, errors, duration | Request driven microservices | Tom Wilkie |
| USE | Utilisation, saturation, errors | Resources like CPU, disks, pools | Brendan Gregg |

RED is golden signals without saturation: rate is traffic and duration is latency. USE looks at each resource rather than each service. A practical pattern is RED for every service, USE for the resources underneath, and saturation as the bridge between them.

Not every component serves requests, so the signals take a slightly different shape depending on what you are watching.

![Decision diagram. At the top, in black, the question: what kind of component? Three branches. Request driven, such as APIs and web apps, leads to RED plus saturation: rate, errors and duration. Pipeline or queue, such as consumers and batch jobs, leads to flow signals: lag, throughput and failures. Resource, such as disk, CPU or a database pool, leads to the USE method: utilisation, saturation and errors. The three method boxes are yellow.](../images/sre-golden-signals/1796024911294-992552820.png)

*Pick the shape of the signals by the type of component.*

| Signal | Request driven API | Queue consumer | Batch job |
|---|---|---|---|
| Latency | p99 response time | Time a message waits before processing | Job run time |
| Traffic | Requests per second | Messages consumed per second | Records processed per run |
| Errors | Share of 5xx or wrong responses | Messages sent to the dead letter queue | Failed runs |
| Saturation | Worker threads or CPU against limit | Consumer lag, queue depth | Time left before the next run starts |

---

## 4. Where the Data Comes From

You rarely need new tools to get golden signals. Most of the data already exists in one of three places:

- **The application:** client libraries like the Prometheus clients for Python, Go and Java expose counters and histograms on a `/metrics` endpoint.
- **The ingress or load balancer:** ingress-nginx exposes `nginx_ingress_controller_requests` and `nginx_ingress_controller_request_duration_seconds`. An AWS Application Load Balancer sends `RequestCount`, `TargetResponseTime` and `HTTPCode_Target_5XX_Count` to CloudWatch.
- **The service mesh:** Istio sidecars report `istio_requests_total` and request duration histograms for every service without code changes.

A quick way to see what an application exposes is to read its metrics endpoint. Prometheus itself is a good test subject, because it instruments its own HTTP API.

```bash
docker run -d --name prom -p 9090:9090 prom/prometheus:v3.5.0
curl -s localhost:9090/metrics | grep -F 'prometheus_http_requests_total{code="200",handler="/metrics"}'
```

*Start Prometheus locally, then read the request counter it keeps about itself.*

```plaintext
prometheus_http_requests_total{code="200",handler="/metrics"} 5
```

The output looks like this a minute after start, because the default config scrapes Prometheus itself every 15 seconds; your count will differ. One counter with `code` and `handler` labels already gives you traffic and errors. The matching `prometheus_http_request_duration_seconds` histogram gives you latency.

---

## 5. Recording Golden Signals in Prometheus

Om's team ran on Kubernetes with Prometheus. Instead of 140 ad hoc panels, Om wrote one rules file that turns raw metrics into four clean series per service. Recording rules are precomputed queries, so dashboards and alerts stay fast and consistent.

```yaml
groups:
  - name: golden-signals
    interval: 30s
    rules:
      - record: service:http_requests:rate5m
        expr: sum by (service) (rate(http_requests_total[5m]))
      - record: service:http_errors:ratio_rate5m
        expr: |
          sum by (service) (rate(http_requests_total{status=~"5.."}[5m]))
          /
          sum by (service) (rate(http_requests_total[5m]))
      - record: service:http_latency_seconds:p99_5m
        expr: |
          histogram_quantile(0.99,
            sum by (service, le) (rate(http_request_duration_seconds_bucket[5m])))
      - record: namespace:cpu_saturation:ratio
        expr: |
          sum by (namespace) (rate(container_cpu_usage_seconds_total{container!=""}[5m]))
          /
          sum by (namespace) (kube_pod_container_resource_limits{resource="cpu"})
```

*golden-rules.yml: traffic, errors, latency and saturation as four recorded series.*

- **Traffic:** the per second rate of all requests, summed per service.
- **Errors:** 5xx requests divided by all requests, so 0.02 means 2%.
- **Latency:** the 99th percentile from the duration histogram buckets.
- **Saturation:** container CPU used against the CPU limit, from cAdvisor and kube-state-metrics.

Querying the recorded series for checkout in the Prometheus UI during a normal evening looks like this; your values will differ:

```plaintext
service:http_requests:rate5m{service="checkout"}            15.2
service:http_errors:ratio_rate5m{service="checkout"}        0.0031
service:http_latency_seconds:p99_5m{service="checkout"}     0.412
namespace:cpu_saturation:ratio{namespace="checkout"}        0.38
```

> **Note**
> 
> Saturation is the hardest signal, because the real limit is often not CPU. In Om's incident it was the worker thread pool. Expose the resource that actually runs out first, such as busy threads, connection pool usage or queue depth.

---

## 6. Om's Fix, Done Properly

Om rebuilt monitoring for the five most important services in two weeks.

1. **List user journeys:** browse restaurants, add to cart, pay, track order.
2. **Find the measuring point:** the ingress and each API's own metrics, as close to users as possible.
3. **Record four series per service:** the rules file above, one name pattern for every team.
4. **Build one dashboard row per signal:** traffic, errors, latency and saturation at the top of every service dashboard, details below.
5. **Add the missing saturation metric:** busy worker threads against the pool size in checkout.
6. **Page on symptoms:** error ratio and p99 latency, with host alerts moved to tickets.

```yaml
groups:
  - name: golden-signal-alerts
    rules:
      - alert: CheckoutHighErrorRate
        expr: service:http_errors:ratio_rate5m{service="checkout"} > 0.02
        for: 2m
        labels:
          severity: page
        annotations:
          summary: "More than 2% of checkout requests are failing"
      - alert: CheckoutSlow
        expr: service:http_latency_seconds:p99_5m{service="checkout"} > 1.5
        for: 5m
        labels:
          severity: page
        annotations:
          summary: "Checkout p99 latency is above 1.5 seconds"
```

*golden-alerts.yml: two symptom alerts replaced dozens of host alerts.*

Paging alerts went from 60 to 8. Six weeks later the payment provider slowed down again on a Sunday night. The checkout error alert fired within 2 minutes, the saturation panel showed the thread pool at 100%, and the on call engineer switched traffic to the backup payment provider. About 140 orders failed instead of 1,900.

> 💡 **What changed**
> 
> Om did not add more monitoring. Om added the right four questions at the right place and deleted most of the rest. The team now hears about problems from the system, not from customers, and sleeps through nights when a batch server is merely busy.

---

## 7. Myths and Mistakes

**✅ Pros**

- Reality: golden signals are the starting layer, and you still keep detailed metrics for debugging.
- Reality: saturation should track whatever runs out first, not only CPU.
- Reality: they apply to queues and batch jobs too, in a slightly different shape.
- Reality: fewer, symptom based alerts usually catch more real incidents.

**❌ Cons**

- Myth: once you have golden signals you need no other metrics.
- Myth: saturation just means CPU percentage.
- Myth: golden signals only work for HTTP APIs.
- Myth: more alerts means better coverage.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Paging on host CPU and memory | Noisy nights and missed user facing failures | Page on error ratio and latency |
| Using average latency | A slow 1% of users hides inside a good average | Use p95 or p99 from histograms |
| Counting errors only as 5xx | Wrong answers with a 200 go unnoticed | Also count failed business outcomes |
| Measuring deep inside the stack | Load balancer or DNS failures are invisible | Measure at the ingress or load balancer too |
| Different metric names per team | Every dashboard needs custom queries | One recording rule pattern for all services |

---

## 8. Interview Questions on This Topic

Golden signals come up in almost every SRE and observability interview, often as the opening monitoring question.

| Question | What a strong answer includes |
|---|---|
| What are the golden signals? | Latency, traffic, errors, saturation, from the Google SRE book, measured from the user's view |
| Golden signals vs RED vs USE? | RED for services, USE for resources, golden signals add saturation to RED |
| Why alert on symptoms? | Symptoms mean users are hurt; causes can be bad without impact |
| How do you measure saturation? | The resource that runs out first: threads, pools, queue depth, CPU against limit |
| Golden signals for a Kafka consumer? | Lag, messages per second, dead letter count, processing time |

#### A weak answer and a strong one

> Golden signals are the important metrics like CPU, memory and disk that we put on the dashboard.

> Golden signals are latency, traffic, errors and saturation, measured where users meet the system, usually the ingress or the API itself. I page on error ratio and p99 latency because they mean users are hurt, and keep CPU and memory for debugging. For saturation I expose whatever runs out first; in one incident that was a worker thread pool waiting on a slow payment provider while CPU sat at 35%.

The weak answer lists cause metrics, which is the exact opposite of the idea. The strong answer shows the symptom versus cause thinking and backs it with a real story.

---

## 9. Try This Today

This takes about 30 minutes on any laptop with Docker, and it is free.

- **Start Prometheus:** run `docker run -d --name prom -p 9090:9090 prom/prometheus:v3.5.0` and open `http://localhost:9090`.
- **Traffic:** query `sum by (handler) (rate(prometheus_http_requests_total[1m]))`.
- **Errors:** query `sum(rate(prometheus_http_requests_total{code=~"5.."}[5m]))` and explain why it is probably empty.
- **Latency:** query `histogram_quantile(0.99, sum by (le) (rate(prometheus_http_request_duration_seconds_bucket[5m])))`.
- **Saturation:** pick one candidate, such as `process_open_fds` against `process_max_fds`, and say why it fits.
- **Clean up:** run `docker rm -f prom` when you are done.

---

## 10. Golden Signals and Your SLOs

Golden signals and SLOs fit together. Your availability SLI is usually built from the errors signal, and your latency SLI from the latency signal. Traffic tells you how many users each bad minute touched. Saturation is the early warning that the other three are about to get worse. When Om's team later wrote SLOs for checkout, every SLI came straight from the golden signal recording rules, so no new metrics were needed.

---

## 11. Key Takeaways

- Golden signals are latency, traffic, errors and saturation, the smallest set that shows how users experience a service.
- Measure them where users meet the system and page on symptoms, not on host causes.
- RED fits request driven services, USE fits resources, and golden signals bridge the two.
- Saturation means whatever runs out first: threads, pools, queues or CPU against its limit.
- Recording rules give every service the same four series, which makes dashboards, alerts and SLOs consistent.
- Next up is **Four Golden Signals**, which takes each signal one by one with instrumentation code, queries and alert thresholds.
