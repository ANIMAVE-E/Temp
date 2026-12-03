# Metrics and Observability

*API Design › Production API Engineering*

Source: https://algorithmxlr8.io/api-design/metrics-and-observability

A health check says the API is alive. It cannot say that checkout got slow at 9 PM. Observability lets you see inside a running API.

![Logs say what happened in one request. Traces say where the time went. Metrics say how the whole API is doing](../images/metrics-and-observability/glance.png)

*Three pillars answer three different questions.*

This lesson covers the RED method and metric types and labels. It also covers SLOs and error budgets and quiet alerts.

---

## 1. Understanding the Words

Logs and traces had their own lessons in API Logging and Distributed Tracing. Here the focus is metrics.

- **Counter:** A number that only goes up, like total requests.
- **Gauge:** A number that goes up and down, like requests in flight.
- **Histogram:** Counts of values in fixed buckets like latency under 100 ms.
- **SLI and SLO:** The thing you measure and the target you promise for it.

> 💡 **Think of It Like This**
> 
> A toll booth on a highway keeps a tally of every vehicle that passes. A board shows cars waiting right now. Waiting times go on a sheet as under 1 minute or under 3 minutes or longer. Each lane has its own tally but no number plate gets one.
> 
> **The tally is a counter and the queue board is a gauge. The waiting time sheet is a histogram. Lanes are good labels and number plates are the cardinality trap.**

---

## 2. The RED Method

For every route track three numbers.

| Signal | Meaning | Metric type |
|---|---|---|
| Rate | Requests per second | Counter |
| Errors | Share of 5xx responses | Counter with a status label |
| Duration | p50 and p95 and p99 latency | Histogram |

For resources like CPU and disk the USE method tracks Utilization and Saturation and Errors.

Averages hide slow users. Latency Optimization showed why p95 matters and histograms give it cheaply.

> **Golden Rule**
> 
> **Golden Rule:** Label with the route template like /orders/:id. Never put a user id or a raw URL like /orders/812 in a label because every new value creates a new time series.

---

## 3. Collecting and Viewing

The API serves plain text at /metrics and a scraper pulls it.

![The API exposes metrics and Prometheus scrapes them every 15 seconds. Grafana draws dashboards and an alert rule on burn rate pages the on call engineer](../images/metrics-and-observability/pipeline.png)

*One scrape feeds both dashboards and alerts.*

OpenTelemetry metrics give you the same counters and histograms with one SDK that can export to Prometheus or any vendor.

---

## 4. SLOs and Error Budgets

An SLO turns metrics into a promise you can check.

```plaintext
SLI: share of requests that return non 5xx under 300 ms
SLO: 99.9% over 30 days
Error budget: 0.1% = 10,000 bad requests out of 10 million
Burn rate: 10,000 used in 3 days means 10 times too fast
```

While budget remains you ship features. When it runs out you fix reliability.

![Cause alerts like high CPU or one pod restart wake you for nothing users feel. Symptom alerts on budget burn or slow p95 fire only when users hurt](../images/metrics-and-observability/alerts.png)

*Page on symptoms and keep causes on the dashboard.*

Every alert must need a human right now. Anything else goes to a dashboard. API analytics splits the same counters by client or endpoint to guide product decisions.

---

## 5. A Real Story: The Label That Ate Memory

A bus ticket API in Nagaon sells 40,000 seats a day across Assam.

> 💡 **Step by Step**
> 
> - Founder Pallabi Medhi asked for latency per customer on the dashboard.
> - Developer Mriganka Choudhury added a user id label and Prometheus memory grew to 30 GB in a week.
> - He switched to the route template label and moved per customer numbers into analytics.
> - Series fell from 2 million to 300 and alerts now fire only on real slowdowns.

---

## 6. Metrics in Code

The demo builds a tiny registry with a counter and a histogram. It records 20 fixed requests and checks a demo SLO of 95% under 300 ms.

The code needs Node.js 18 or newer and uses no packages.

```js
const BUCKETS = [50, 100, 200, 300, 500, 1000];

const counters = new Map();
const histograms = new Map();

const key = (labels) => Object.entries(labels).map(([k, v]) => `${k}="${v}"`).join(",");

function inc(labels) {
  const k = key(labels);
  counters.set(k, (counters.get(k) || 0) + 1);
}

function observe(labels, ms) {
  const k = key(labels);
  const h = histograms.get(k) || { counts: BUCKETS.map(() => 0), inf: 0, sum: 0 };
  BUCKETS.forEach((b, i) => { if (ms <= b) h.counts[i] += 1; });
  h.inf += 1;
  h.sum += ms;
  histograms.set(k, h);
}

const requests = [
  ["GET", "/orders/:id", 200, 42], ["GET", "/orders/:id", 200, 61], ["GET", "/orders/:id", 200, 88],
  ["GET", "/orders/:id", 200, 95], ["GET", "/orders/:id", 404, 30], ["GET", "/orders/:id", 200, 120],
  ["GET", "/orders/:id", 200, 140], ["GET", "/orders/:id", 200, 180], ["GET", "/orders/:id", 200, 75],
  ["GET", "/orders/:id", 200, 90], ["POST", "/orders", 201, 210], ["POST", "/orders", 201, 240],
  ["POST", "/orders", 201, 260], ["POST", "/orders", 500, 900], ["POST", "/orders", 201, 280],
  ["POST", "/orders", 201, 230], ["POST", "/orders", 201, 450], ["POST", "/orders", 201, 190],
  ["POST", "/orders", 201, 220], ["POST", "/orders", 201, 250],
];

for (const [method, route, status, ms] of requests) {
  inc({ method, route, status });
  observe({ method, route }, ms);
}

for (const [k, v] of counters) console.log(`http_requests_total{${k}} ${v}`);
for (const [k, h] of histograms) {
  BUCKETS.forEach((b, i) => console.log(`http_request_duration_ms_bucket{${k},le="${b}"} ${h.counts[i]}`));
  console.log(`http_request_duration_ms_bucket{${k},le="+Inf"} ${h.inf}`);
  console.log(`http_request_duration_ms_sum{${k}} ${h.sum}`);
  console.log(`http_request_duration_ms_count{${k}} ${h.inf}`);
}

const total = requests.length;
const errors = requests.filter((r) => r[2] >= 500).length;
const merged = BUCKETS.map((_, i) => [...histograms.values()].reduce((s, h) => s + h.counts[i], 0));
const target = Math.ceil(total * 0.95);
const p95 = BUCKETS.find((_, i) => merged[i] >= target) ?? Infinity;
const fast = merged[BUCKETS.indexOf(300)];

console.log("");
console.log(`requests ${total} errors ${errors} error rate ${(errors / total * 100).toFixed(1)}%`);
console.log(`p95 latency at most ${p95} ms`);
console.log(`under 300 ms ${fast}/${total} = ${(fast / total * 100).toFixed(1)}%`);
console.log(`SLO 95% under 300 ms ${fast / total >= 0.95 ? "met" : "missed"}`);
```

Save the file as metrics.mjs and run `node metrics.mjs` in a terminal.

```plaintext
http_requests_total{method="GET",route="/orders/:id",status="200"} 9
http_requests_total{method="GET",route="/orders/:id",status="404"} 1
http_requests_total{method="POST",route="/orders",status="201"} 9
http_requests_total{method="POST",route="/orders",status="500"} 1
http_request_duration_ms_bucket{method="GET",route="/orders/:id",le="50"} 2
http_request_duration_ms_bucket{method="GET",route="/orders/:id",le="100"} 7
http_request_duration_ms_bucket{method="GET",route="/orders/:id",le="200"} 10
http_request_duration_ms_bucket{method="GET",route="/orders/:id",le="300"} 10
http_request_duration_ms_bucket{method="GET",route="/orders/:id",le="500"} 10
http_request_duration_ms_bucket{method="GET",route="/orders/:id",le="1000"} 10
http_request_duration_ms_bucket{method="GET",route="/orders/:id",le="+Inf"} 10
http_request_duration_ms_sum{method="GET",route="/orders/:id"} 921
http_request_duration_ms_count{method="GET",route="/orders/:id"} 10
http_request_duration_ms_bucket{method="POST",route="/orders",le="50"} 0
http_request_duration_ms_bucket{method="POST",route="/orders",le="100"} 0
http_request_duration_ms_bucket{method="POST",route="/orders",le="200"} 1
http_request_duration_ms_bucket{method="POST",route="/orders",le="300"} 8
http_request_duration_ms_bucket{method="POST",route="/orders",le="500"} 9
http_request_duration_ms_bucket{method="POST",route="/orders",le="1000"} 10
http_request_duration_ms_bucket{method="POST",route="/orders",le="+Inf"} 10
http_request_duration_ms_sum{method="POST",route="/orders"} 3230
http_request_duration_ms_count{method="POST",route="/orders"} 10

requests 20 errors 1 error rate 5.0%
p95 latency at most 500 ms
under 300 ms 18/20 = 90.0%
SLO 95% under 300 ms missed
```

Here is what each part does.

1. **inc** adds one to the counter for a method and route and status.
2. **observe** adds one to every bucket at or above the duration because buckets are cumulative.
3. **The print loops** write the Prometheus text format that /metrics would serve.
4. **p95** is the first bucket whose count reaches 95% of all requests.

Notice p95 is an upper bound and not an exact value. Two slow POSTs miss the SLO.

Try these changes yourself.

1. Add a 150 ms bucket and see how the p95 answer gets sharper.
2. Add a gauge for requests in flight.
3. Record /orders/812 as the route and count how many series appear.

---

## 7. Interview Questions

These come up in backend and SRE rounds.

| Question | Short Answer |
|---|---|
| What is the RED method? | Rate and Errors and Duration tracked per route. |
| Why not put user id in a label? | Each value makes a new time series and memory explodes. |
| Should you alert on high CPU? | Usually no. Alert on SLO burn that users feel and keep CPU on a dashboard. |

---

## 8. Quick Revision

Here is the lesson in five lines.

- Logs and traces and metrics are the three pillars of observability.
- Track Rate and Errors and Duration for every route.
- Counters only rise and gauges move both ways and histograms give percentiles.
- Use route templates as labels and never ids or raw URLs.
- Set an SLO and spend the error budget and page only on fast burn.

The next lesson **API Deployment Strategies** shows how to ship new versions while these metrics watch for trouble.
