# SLI

*Monitoring & Logging › Metrics & Monitoring*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-sli

Rishi was the only SRE at an online pharmacy in Pune that handled about 45,000 orders a day. Every Monday the team looked at one number on the dashboard: uptime. An external check called `/health` on the checkout service every minute, and for November it showed 99.99%. Everyone felt good about it.

Then the support lead walked over with a spreadsheet. In two weeks, 1,900 customers had written in saying "order failed, money not deducted, please help". Almost all of them had tried to order between 7 PM and 10 PM. Rishi dug through the load balancer logs and found that about 3% of *Place order* calls in that window returned 502, because checkout pods were timing out while waiting on the payment gateway. The `/health` endpoint never called the payment gateway, so it stayed green the whole time.

The CTO asked a simple question in the next review: "How reliable is checkout, really?" Rishi had no honest answer. The 99.99% measured whether a tiny endpoint replied, not whether customers could buy medicine. What Rishi needed was a Service Level Indicator, and this lesson is about building one properly.

![Map of this topic. A black header node reads SLI and points to six parts in two rows. First row: What an SLI is, a number users feel. Good over valid, the ratio formula. Types and where, kinds and measure points. Second row: SLIs in PromQL, queries and rules. SLIs at work, Rishi's checkout fix. Interview questions, what they really ask.](../images/monitoring-logging-sli/1796025543899-106624069.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an SLI Actually Is

> 💡 **In one line**
> 
> A Service Level Indicator (SLI) is a carefully defined, measured number that tells you how well a service is serving its users right now, usually written as the percentage of valid events that were good.

The term comes from Google's Site Reliability Engineering practice, and it is now used by almost every SRE and platform team. An SLI is not just any metric. CPU usage is a metric. Heap size is a metric. An SLI is a metric chosen because it moves when users are happy or unhappy.

Three words do the heavy lifting in a good SLI:

- **Measured:** it comes from real data such as load balancer logs or Prometheus counters, not from a feeling.
- **User facing:** it describes something a user notices, such as a failed order or a slow search.
- **Precise:** it says exactly which requests count, where they are measured and over what time window.

The SLI is the foundation for the SLO and the SLA in the next two topics. If it measures the wrong thing, everything built on top is wrong too.

---

## 2. The Formula: Good Events Over Valid Events

The Google SRE Workbook recommends writing almost every SLI in the same shape: the number of good events divided by the number of valid events, as a percentage. This one shape makes SLIs easy to compare, easy to alert on and easy to explain to a manager.

![A top to bottom flow showing how an SLI is calculated. First, all events, every request in the window. Next, valid events, after dropping health checks and bots. Then, highlighted in yellow, good events, the requests that were not 5xx and finished under 800 milliseconds. Finally, in black, the SLI, which is good events divided by valid events.](../images/monitoring-logging-sli/1796025544626-863199608.png)

*Filter first, then count the good ones. The ratio is the SLI.*

- **All events:** everything the service received, including noise.
- **Valid events:** the events you actually want to judge. Teams usually remove health checks, load test traffic and obvious bot floods.
- **Good events:** valid events that met your definition of success, for example a response that was not a 5xx and arrived in under 800 ms.

So if checkout got 2,10,000 valid requests in an hour and 2,08,950 were good, the SLI for that hour is 2,08,950 divided by 2,10,000, which is 99.5%. A value of 100% means every user was happy. Anything lower tells you how many were not.

> **Note**
> 
> A common question is whether 4xx responses are bad events. Most teams treat them as good or leave them out, because a 404 for a mistyped URL is the client's mistake. A 429 thrown by your own overloaded rate limiter is different, because the user did nothing wrong. Decide once and write it down.

---

## 3. Types of SLIs

Not every system serves requests, so the right SLI depends on what kind of system you run. The SRE Workbook groups them like this.

| System type | SLI | Good event looks like |
|---|---|---|
| Request driven (APIs, websites) | Availability | Response that is not a 5xx |
| Request driven | Latency | Response faster than a threshold, such as 800 ms |
| Request driven | Quality | Full response, not a degraded fallback page |
| Data pipelines | Freshness | Data updated within the last 10 minutes |
| Data pipelines | Correctness | Output record that passes validation |
| Data pipelines | Coverage | Input record that was actually processed |
| Storage | Durability | Written object that can still be read back |

For a typical web service, start with two SLIs: availability and latency. Rishi chose exactly these two for checkout, because "my order failed" and "the app keeps spinning" were the two kinds of tickets support received.

Notice that latency is written as a proportion too, not as an average. "92% of checkout requests finished under 800 ms" fits the good over valid shape, while "average latency was 420 ms" hides the slow users completely.

---

## 4. Where You Measure It

The same SLI can give very different numbers depending on where you measure it. Each point in the request path sees a different slice of reality.

![Diagram of measurement points for an SLI. In the top row are the user's phone, using real user monitoring closest to users, and a synthetic probe, sending fake traffic from outside. Both point down to the load balancer, an ALB or ingress, highlighted in yellow as the best balance. The load balancer points to service metrics from Prometheus, which miss load balancer errors, and service metrics point to dependencies such as the database and payment gateway, shown in grey.](../images/monitoring-logging-sli/1796025545317-158024065.png)

*The closer you measure to the user, the more honest the number, and usually the noisier it gets.*

| Where | Example source | Strength | Weakness |
|---|---|---|---|
| Client side | Real user monitoring SDK in the app | Sees exactly what users see | Noisy: bad phone networks look like outages |
| Load balancer | AWS ALB metrics or ingress-nginx metrics | Sees every real request, including 502s from dead pods | Misses failures before the request reaches you |
| Service metrics | Prometheus counters in the app | Rich labels, easy to query | Misses requests that never reached the app |
| Synthetic probe | Prometheus blackbox exporter | Works even with zero traffic at 3 AM | Tests a fake path, not real user journeys |

Rishi's old check was a synthetic probe on an endpoint that did no real work. The 502s happened at the load balancer, when pods took too long, so the service's own metrics would also have hidden a part of them. Rishi moved the availability SLI to the ingress controller, which sees every real checkout request.

---

## 5. Writing an SLI in PromQL

Rishi's cluster runs ingress-nginx, which exports a request counter with a `status` label and a latency histogram. On a typical install the metric names are `nginx_ingress_controller_requests` and `nginx_ingress_controller_request_duration_seconds`. The checkout ingress is identified by its `ingress` label.

#### Availability SLI

```plaintext
sum(rate(nginx_ingress_controller_requests{ingress="checkout",status!~"5.."}[5m]))
/
sum(rate(nginx_ingress_controller_requests{ingress="checkout"}[5m]))
```

*Good events are requests whose status does not match 5xx. Valid events are all checkout requests. Both are per second rates over 5 minutes.*

#### Latency SLI

```plaintext
sum(rate(nginx_ingress_controller_request_duration_seconds_bucket{ingress="checkout",le="1"}[5m]))
/
sum(rate(nginx_ingress_controller_request_duration_seconds_count{ingress="checkout"}[5m]))
```

*The bucket with le="1" counts requests that finished in 1 second or less. Dividing by the total count gives the share of fast requests.*

There is a catch here. A histogram can only answer "how many were under X" for an X that is an actual bucket boundary. The default ingress-nginx buckets include 0.5 and 1 second but not 0.8, so Rishi used 1 second at first and later added an 0.8 second bucket in the app's own histogram. Always check your buckets before you pick a threshold.

To get the number for the evening rush, Rishi queried the Prometheus HTTP API on its default port 9090, at 8 PM IST (14:30 UTC):

```bash
curl -s -G 'http://localhost:9090/api/v1/query' \
  --data-urlencode 'query=sum(rate(nginx_ingress_controller_requests{ingress="checkout",status!~"5.."}[5m])) / sum(rate(nginx_ingress_controller_requests{ingress="checkout"}[5m]))' \
  --data-urlencode 'time=2026-11-24T14:30:00Z' | jq '.data.result'
```

The output looks like this; the value is a fraction, so 0.9712 means 97.12% of checkout requests were good. Your numbers will differ.

```plaintext
[
  {
    "metric": {},
    "value": [
      1795530600,
      "0.9712"
    ]
  }
]
```

That one number was the honest answer to the CTO. During the evening rush, nearly 3 out of every 100 people trying to pay were failing, while the old dashboard still said 99.99%.

---

## 6. Recording Rules Make SLIs Cheap and Consistent

Long SLI queries get copied into dashboards and alerts, and soon three versions exist with slightly different filters. The fix is a Prometheus **recording rule**: Prometheus runs the query on a schedule and stores the result as a new time series with a clear name.

```yaml
groups:
  - name: checkout-sli
    interval: 30s
    rules:
      - record: ingress:sli_availability:ratio_rate5m
        expr: |
          sum by (ingress) (rate(nginx_ingress_controller_requests{ingress="checkout",status!~"5.."}[5m]))
          /
          sum by (ingress) (rate(nginx_ingress_controller_requests{ingress="checkout"}[5m]))
      - record: ingress:sli_latency:ratio_rate5m
        expr: |
          sum by (ingress) (rate(nginx_ingress_controller_request_duration_seconds_bucket{ingress="checkout",le="1"}[5m]))
          /
          sum by (ingress) (rate(nginx_ingress_controller_request_duration_seconds_count{ingress="checkout"}[5m]))
```

*Saved as checkout-sli.rules.yml and listed under rule_files in prometheus.yml. The names follow the level:metric:operations convention.*

- **groups:** a named set of rules that Prometheus evaluates together.
- **record:** the name of the new series. Dashboards and alerts now use this name instead of the long query.

Before reloading, check the file with `promtool check rules checkout-sli.rules.yml`, which ships with Prometheus. After a reload, querying the new name is short and fast:

```bash
curl -s -G 'http://localhost:9090/api/v1/query' \
  --data-urlencode 'query=ingress:sli_availability:ratio_rate5m' | jq '.data.result'
```

```plaintext
[
  {
    "metric": {
      "__name__": "ingress:sli_availability:ratio_rate5m",
      "ingress": "checkout"
    },
    "value": [
      1795755600,
      "0.9991"
    ]
  }
]
```

---

## 7. Rishi's SLIs, Built Properly

Here is the order Rishi followed to replace the fake 99.99% with SLIs the whole company could trust. It took about a week.

1. **List the user journeys:** browse medicines, upload a prescription, place an order. Checkout came first because it carried the money.
2. **Ask what users feel:** support tickets showed two pains, failed orders and slow payment pages.
3. **Write the SLI in plain words first:** "The share of checkout requests at the ingress that are not 5xx" and "the share that finish within 1 second".
4. **Pick the measurement point:** the ingress controller, so 502s from slow pods are counted.
5. **Turn it into PromQL and recording rules,** then check the rules file with promtool.
6. **Put both SLIs at the top of the checkout dashboard** and remove the old /health uptime panel.

The first full week of data was uncomfortable. Availability was 99.3% across the week and 97.1% in the evening rush. With the real problem visible, the fix was quick: the payment client got a sane timeout, a small retry with backoff and a larger connection pool. The next Monday the evening availability SLI read 99.91%, and support tickets about failed orders dropped from about 135 a day to under 10.

> 💡 **What changed**
> 
> The servers, the code paths and the payment gateway were the same. What changed was the question being measured. "Did a health endpoint reply?" became "Did a real customer's checkout succeed?", and once the number was honest, the team fixed the right thing in two days.

---

## 8. Common Myths

**✅ Pros**

- Reality: uptime of a health endpoint can be 99.99% while real users fail, so measure real requests.
- Reality: two or three SLIs per user journey are enough; dozens of SLIs are just more metrics.
- Reality: averages hide slow users, so latency SLIs count the share of requests under a threshold.
- Reality: a perfect 100% SLI usually means you are measuring too little, not that users are happy.

**❌ Cons**

- Myth: a green uptime check proves the service is reliable.
- Myth: more SLIs always mean better monitoring.
- Myth: average latency is a good enough latency SLI.
- Myth: if the SLI shows 100%, there is nothing left to improve.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using CPU or memory as an SLI | Users can suffer while CPU looks calm | Pick events users feel: failed or slow requests |
| Measuring a shallow /health endpoint | Real journeys fail while the SLI stays green | Measure real traffic at the load balancer or ingress |
| Counting health checks as valid events | Thousands of easy requests inflate the SLI | Filter probes and load tests out of valid events |
| Choosing a latency threshold with no bucket | The PromQL ratio quietly uses the wrong boundary | Check histogram buckets, add one if needed |
| Copying the query into every dashboard | Versions drift and numbers stop matching | Use one recording rule and reuse its name |

---

## 10. Interview Questions on This Topic

SLIs come up in almost every SRE interview and in many senior DevOps rounds, usually right before questions on SLOs and error budgets.

| Question | What a strong answer includes |
|---|---|
| What is an SLI? | A measured, user facing indicator, written as good events over valid events |
| How is an SLI different from a metric? | Every SLI is a metric, but it is chosen because it reflects user happiness |
| Which SLIs would you pick for an API? | Availability and latency, with a clear threshold, per critical journey |
| Where would you measure it? | Load balancer or ingress for real traffic, trade offs of client side and probes |
| How do you write a latency SLI in Prometheus? | Histogram bucket at the threshold divided by the count, using rate over a window |

#### A weak answer and a strong one

> An SLI is a metric like CPU or uptime that we put on Grafana to see if the server is fine.

> An SLI is a quantitative measure of service level that reflects what users feel, written as good events over valid events. For our checkout API I used two: the share of requests at the ingress that were not 5xx, and the share that finished within 1 second. Measuring at the ingress caught 502s that our health check missed, and the evening SLI went from 97.1% to 99.9% once we fixed a payment client timeout.

The strong answer gives the definition, the ratio shape, a measurement point with a reason and a real result.

---

## 11. Try This Today

You can build a real SLI in about 20 minutes on your laptop, using Prometheus itself as the service. Prometheus exposes a counter of its own HTTP requests, so you get real data for free.

- **Start Prometheus:** run `docker run -d --name prom -p 9090:9090 prom/prometheus`. The default config already scrapes Prometheus itself.
- **Create traffic:** open `http://localhost:9090`, click around for a minute and run a few queries.
- **Write the availability SLI:** in the query box, run `sum(rate(prometheus_http_requests_total{code!~"5.."}[5m])) / sum(rate(prometheus_http_requests_total[5m]))`.
- **Write the latency SLI:** check the buckets with `prometheus_http_request_duration_seconds_bucket`, pick one boundary such as 0.1 and divide that bucket's rate by the count's rate. Run `docker rm -f prom` when you finish.

---

## 12. Key Takeaways

- An SLI is a measured number that reflects what users feel, not what the servers feel.
- Write SLIs as good events divided by valid events, so every SLI is a percentage.
- Start with availability and latency for request driven services, and freshness or correctness for pipelines.
- Where you measure matters: the load balancer or ingress catches failures a health check or the app itself can miss.
- Use histogram buckets for latency SLIs and recording rules to keep one consistent definition.
- Next up is **SLO**, which puts a target on each SLI and turns the gap between that target and 100% into an error budget.
