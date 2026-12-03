# Measuring Reliability

*SRE › Service Level Objectives*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-measuring-reliability

Ved was a site reliability engineer at an online bus ticketing company in Pune that sold about 1.8 lakh seats a day. Every Monday at 11 AM, product, support and engineering met for a reliability review, and every Monday it turned into the same 90 minute argument. The support lead said the app had been "down half the weekend". The engineering manager showed an uptime tool that said 99.98% for the month. Both had numbers. Nobody trusted the other side's numbers.

Ved dug in. The uptime tool pinged `/healthz` once a minute from a single location, and `/healthz` only checked that the pod was alive. Meanwhile, between 8 PM and 10 PM, the payment step was timing out against the gateway. About 1.2% of bookings failed, which at peak meant roughly 2,100 failed bookings a day and a lot of angry calls to the support team. The servers were up. The users were not getting tickets. The company was measuring the wrong thing, in the wrong place.

The team had already written an SLO of 99.9% for booking success. What it did not have was an honest way to measure it. This lesson is about that last step: turning SLIs and SLOs into numbers that everyone in the room accepts.

![Map of this topic. A black header node labelled Measuring Reliability points to six parts arranged in two columns. What it means: users, not servers. Where to measure: four vantage points. Good and valid events: the SLI formula. Synthetic probes: test the real journey. The SLO report: 28 days and a review. Interview questions: what they really ask.](../images/sre-measuring-reliability/1796026606692-393305255.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Measuring Reliability Means

> 💡 **In one line**
> 
> Measuring reliability means counting, from the user's point of view, how many of the things users tried to do actually worked well enough, over a fixed window, and comparing that number with your SLO.

You already know the pieces. An **SLI** is the measured ratio. An **SLO** is the target for that ratio. The **error budget** is the gap between 100% and the target. Measuring reliability is the plumbing that connects them: which events you count, where you count them, how you store them and who looks at the result.

The key shift is from *server health* to *user outcomes*. CPU at 40% and every pod running tells you the machines are fine. It does not tell you whether a passenger in Nagpur got a ticket. A reliability number should move when users suffer and stay flat when they do not.

> If your reliability number stays green while support is on fire, the number is wrong, not the support team.

---

## 2. Where You Measure: Four Vantage Points

The same request can be measured at several points on its way from the phone to the database. Each point sees a different slice of the truth.

![Diagram of measurement points. A black node labelled Users, app and browser, points to a dashed group of four measurement points. Client side RUM, closest to the user, in yellow. Synthetic probes, a fake user every minute. Load balancer, every request in one place, in yellow. Server metrics, rich detail per route. The group points to a black node labelled SLI, good events over valid events.](../images/sre-measuring-reliability/1796026607958-283125784.png)

*Every vantage point trades coverage against detail. Most teams combine two.*

| Vantage point | What it sees | What it misses | Typical tools |
|---|---|---|---|
| Server metrics | Status, latency and route for every request the app handled | Requests that never reached the app, such as DNS or load balancer failures | Prometheus client libraries, OpenTelemetry |
| Load balancer | Every request in one place, including ones the app never saw | Failures before the load balancer and inside the user's network | AWS ALB metrics in CloudWatch, NGINX or Envoy access logs |
| Synthetic probes | A full journey tested on a schedule, even at 3 AM with no traffic | Only the paths you script, from a few locations | Prometheus Blackbox Exporter, CloudWatch Synthetics, Checkly |
| Client side RUM | What real users actually experienced on real networks | Noisy data, ad blockers, needs an SDK in the app | OpenTelemetry for web and mobile, Grafana Faro, vendor RUM tools |

For Ved's team the sensible starting point was the load balancer plus server metrics for the SLI itself, and a synthetic probe of the booking journey to catch quiet hours. On AWS, an Application Load Balancer already publishes `RequestCount`, `HTTPCode_Target_5XX_Count`, `HTTPCode_ELB_5XX_Count` and `TargetResponseTime` to CloudWatch, which makes it a cheap and honest place to count.

---

## 3. Good Events and Valid Events

Every SLI is a fraction: **good events divided by valid events**. Most measurement bugs come from fuzzy definitions of those two words, so write them down.

- **Valid events:** real user requests to the booking API. Health checks, load tests and requests from internal monitoring are excluded, because they are not users.
- **Good events:** valid requests that returned a non 5xx status within 800 ms. A 404 for a wrong bus ID is the user's mistake, so it still counts as good.
- **Window:** a rolling 28 days, so every window contains exactly four of each weekday and the weekend peak is always included.

With the definitions agreed, Ved encoded them as Prometheus recording rules. Recording rules precompute expensive queries every evaluation interval and store the result as a new time series, so dashboards and alerts stay fast.

```yaml
groups:
  - name: booking-sli
    interval: 30s
    rules:
      - record: sli:booking_requests:rate5m
        expr: sum(rate(http_requests_total{job="booking-api", route!="/healthz"}[5m]))
      - record: sli:booking_errors:rate5m
        expr: sum(rate(http_requests_total{job="booking-api", route!="/healthz", code=~"5.."}[5m]))
      - record: sli:booking_availability:ratio_rate5m
        expr: 1 - (sli:booking_errors:rate5m / sli:booking_requests:rate5m)
```

*booking-sli.rules.yml: valid events exclude health checks, bad events are 5xx responses.*

The names follow the Prometheus convention of `level:metric:operations`, which tells anyone reading a dashboard what the series is without opening the rule file. Run `promtool check rules booking-sli.rules.yml` before loading the file; it catches YAML and PromQL mistakes in a second.

---

## 4. Request Based or Time Based?

There are two common ways to turn events into a percentage, and they give different numbers for the same month.

|  | Request based | Time based (good minutes) |
|---|---|---|
| Question it answers | What share of user requests worked? | What share of minutes was the service healthy? |
| Formula | good requests divided by valid requests | good minutes divided by total minutes |
| 99.9% over 30 days allows | About 5,400 failed requests out of 54 lakh | 43.2 bad minutes out of 43,200 |
| Fair to busy hours? | Yes, a peak hour failure weighs more | No, a 3 AM minute counts the same as 9 PM |
| Works with little traffic? | Poorly, one failure out of ten is 90% | Yes, a minute is good or bad either way |

Ved's outage hit the 8 PM peak, so a time based SLI would have understated it: two bad hours look small among 720 hours. A request based SLI weighs those hours by the bookings that actually failed. Most consumer services use request based SLIs; time based ones suit low traffic internal systems and batch jobs.

> **Note**
> 
> A single bad minute in a time based SLI needs its own definition too, such as "error ratio above 1% or p99 latency above 800 ms". Write that threshold into the SLO document, not just into a dashboard.

---

## 5. Synthetic Probes for the Quiet Hours

At 3 AM there are almost no bookings, so a broken search page might not produce a single failed request. A synthetic probe acts like a user on a schedule. The Prometheus Blackbox Exporter (port 9115 by default) does this with HTTP, TCP, DNS and ICMP probes.

```yaml
modules:
  search_flow:
    prober: http
    timeout: 5s
    http:
      method: GET
      valid_status_codes: [200]
      preferred_ip_protocol: ip4
      fail_if_body_not_matches_regexp:
        - '"results":\s*\['
```

*blackbox.yml: the probe fails unless the search returns 200 and a results list, not just any page.*

```yaml
scrape_configs:
  - job_name: probe-search
    metrics_path: /probe
    scrape_interval: 60s
    params:
      module: [search_flow]
    static_configs:
      - targets:
          - https://api.example.com/v1/search?from=pune&to=mumbai
    relabel_configs:
      - source_labels: [__address__]
        target_label: __param_target
      - source_labels: [__param_target]
        target_label: instance
      - target_label: __address__
        replacement: blackbox-exporter:9115
```

*The relabel steps pass the URL to the exporter as a parameter and keep it as the instance label.*

Each probe produces `probe_success` (1 or 0) and `probe_duration_seconds`. Notice the probe checks the body, not only the status code. Ved's old check returned 200 from `/healthz` while bookings failed, which is exactly what a body match is meant to catch.

---

## 6. From SLI to an SLO Report

The last step turns five minute ratios into the one number the Monday meeting cares about: how much of the 28 day budget is left.

![Pipeline in two rows. Top row: raw events, requests and status codes, flow into recording rules that produce 5 minute SLI ratios, which flow into a 28 day window using sum_over_time, shown in yellow. Bottom row: error budget left, compared with the SLO, in yellow, flows into the weekly review, ship or slow down, in black.](../images/sre-measuring-reliability/1796026608950-965391499.png)

*Measurement only matters once it reaches a decision.*

```plaintext
1 - (
  sum_over_time(sli:booking_errors:rate5m[28d])
  /
  sum_over_time(sli:booking_requests:rate5m[28d])
)
```

*PromQL for 28 day availability. Summing rates before dividing weights busy hours correctly.*

Dividing sums is deliberate. Averaging the five minute ratios would give a quiet 3 AM slot the same weight as the 9 PM peak, which is the same mistake as a time based SLI. In the Prometheus UI, Ved's first honest run looked like this; your numbers will differ.

```plaintext
{}    0.99872
```

Then the budget. With a 99.9% SLO the allowed error ratio is 0.1%. The measured error ratio was 0.128%, so the team had spent 128% of its budget, not the comfortable 2% the uptime tool implied.

```plaintext
(1 - 0.99872) / (1 - 0.999)  =  0.00128 / 0.001  =  1.28  ->  128% of the error budget spent
```

---

## 7. Ved's Review, Done Properly

With honest measurement in place, the next Monday meeting took 20 minutes instead of 90. Ved followed a fixed order every week.

1. **Agree the definitions once:** valid events, good events and the 28 day window go into a short SLO document signed off by product and engineering.
2. **Measure at the load balancer and the app:** recording rules for the request based SLI, plus a Blackbox probe of the search and booking journey.
3. **Publish one dashboard:** current 28 day SLI, SLO target, budget left and a burn chart. No CPU graphs on this page.
4. **Review every Monday:** anything that spent more than 10% of the budget in a week gets a named owner.
5. **Act on the policy:** budget above zero means ship as planned; below zero means reliability work comes first.
6. **Check the measurement itself monthly:** compare SLI dips with support tickets. If users complained and the SLI stayed green, fix the SLI.

The 128% number ended the argument. The team spent one sprint on reliability: a 3 second timeout with one retry against the payment gateway and a fallback to a second gateway. The following 28 days measured 99.94%, the support lead agreed with the number, and feature work resumed.

> 💡 **What changed**
> 
> The servers, the code and the SLO target were the same. What changed was that everyone counted the same events, at the same place, over the same window, so the meeting discussed decisions instead of whose graph was right.

---

## 8. Common Myths

**✅ Pros**

- Reality: an uptime check proves the server answers; reliability is whether users completed what they came to do.
- Reality: a few well defined SLIs for key journeys beat a hundred dashboard panels.
- Reality: measuring at the load balancer or with probes catches failures the app never logs.
- Reality: the measurement needs regular checks against real complaints, or it slowly drifts from the truth.

**❌ Cons**

- Myth: a 99.99% ping uptime means the service is reliable.
- Myth: more metrics automatically mean better reliability measurement.
- Myth: if the application did not log an error, the user did not see one.
- Myth: once the SLI is set up, the job is finished.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Counting health checks as valid events | Thousands of easy 200s hide real failures | Exclude /healthz, probes and load tests from valid events |
| Averaging five minute ratios over a month | Quiet night hours dilute a peak hour outage | Divide summed errors by summed requests |
| Treating 4xx as failures | User typos burn the budget and pages fire for nothing | Count 5xx and slow responses; track 4xx separately |
| Measuring only inside the app | DNS, TLS and load balancer failures stay invisible | Add load balancer metrics or synthetic probes |
| Using calendar months | February and March are not comparable | Use a rolling 28 day window |

---

## 10. Interview Questions on This Topic

Interviewers use this topic to check whether you can move from SLO theory to something you would actually build.

| Question | What a strong answer includes |
|---|---|
| Where would you measure an availability SLI? | Vantage points and trade offs; load balancer or server for the SLI, probes for quiet hours |
| Request based vs time based SLI? | Formulas, how each treats peak hours and low traffic, which fits which service |
| What counts as a valid event? | Exclude health checks and test traffic; decide on 4xx explicitly |
| How do you compute 28 day availability in Prometheus? | Recording rules, sum_over_time of rates, dividing sums not averaging ratios |
| Your SLI is green but users complain. What now? | Treat the SLI as wrong, compare with tickets, move the vantage point closer to users |

#### A weak answer and a strong one

> We measure reliability with an uptime monitor that pings our site every minute, and it shows 99.99%.

> I define the SLI as good events over valid events, for example non 5xx booking requests under 800 ms, excluding health checks. I measure at the load balancer and the app with Prometheus recording rules, add a Blackbox probe for quiet hours, and report a rolling 28 day number by dividing summed errors by summed requests. Every Monday we compare it with the error budget, and once our uptime check said 99.98% while the real SLI was 99.87%.

The strong answer defines the events, names where they are counted, explains the window and the maths, and shows the candidate has seen a measurement lie before.

---

## 11. Try This Today

You can build a working SLI pipeline on your laptop in about 45 minutes with free tools.

- **Start the stack:** run Prometheus and the Blackbox Exporter with Docker, using the official `prom/prometheus` and `prom/blackbox-exporter` images.
- **Probe something real:** point the `probe-search` job above at any public page you own, or at `https://example.com`, with a body match.
- **Write the SLI:** query `avg_over_time(probe_success[1h])` and read it as the share of good probes in the last hour.
- **Break it:** change the body regex so it fails, wait five minutes, and watch the SLI drop. Write down how many minutes of budget that cost at a 99.9% target.

---

## 12. Key Takeaways

- Measuring reliability means counting user outcomes, not checking whether servers answer pings.
- Every SLI is good events over valid events, and both words need a written definition.
- Load balancer and server metrics give the SLI; synthetic probes cover quiet hours and full journeys.
- Request based SLIs weigh peak hours properly; time based ones suit low traffic systems.
- Compute long window SLIs by dividing summed errors by summed requests over a rolling 28 days.
- A weekly review that acts on the error budget is what makes the measurement worth building.
- Next up is **Monitoring**, which shows how to watch these signals continuously and alert the right person when users start to suffer.
