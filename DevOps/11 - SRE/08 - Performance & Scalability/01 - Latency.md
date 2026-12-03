# Latency

*SRE › Performance & Scalability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-latency

Charvi was an SRE at an online grocery company in Chennai that delivered to about 3 lakh homes a week. The main Grafana dashboard had one big latency panel, and it was always green: average API response time around 180 ms. Yet every Saturday morning the support team forwarded the same complaint: the checkout page hangs, sometimes for several seconds, and customers give up.

The product team ran the numbers. On Saturdays about 9% of people who reached checkout left without paying, almost double the weekday rate. At an average order of ₹850, that was roughly ₹14 lakh of lost orders every weekend. The dashboard said the system was fast. The customers said it was slow. Charvi suspected both were telling the truth, and that the dashboard was simply asking the wrong question.

![Map of this topic. A black header node reads Latency and points to six parts. What latency is, the time to get an answer. Percentiles, p50, p95 and p99. Where time goes, DNS, TLS, app and database. Tail latency, why p99 hurts users. Measuring it, curl, Prometheus and SLOs. Interview questions, what they really ask.](../images/sre-latency/1796027083595-365372458.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Latency Is

> 💡 **In one line**
> 
> **Latency** is the time between sending a request and receiving its response, and in SRE work it is described as a distribution of values, such as p50 and p99, never as a single average.

Latency is one of the four golden signals, along with traffic, errors and saturation. It is the signal users feel most directly. A service can be up, error free and well within capacity, and still lose customers because it is slow.

Three related words get mixed up in meetings, so it helps to separate them.

- **Latency:** how long one request takes, usually measured in milliseconds.
- **Throughput:** how many requests the system handles per second. You will study it in the next lesson.
- **Response time:** often used as a synonym for latency. Strictly, it includes time spent waiting in queues before work starts, which is exactly the part that grows under load.

Always say where latency is measured. Latency seen by the load balancer, by the app and by the user's phone on a 4G network are three different numbers, and the user's number is the one that matters for business.

---

## 2. Why Averages Lie: Percentiles

Imagine 100 requests. 98 take 100 ms and 2 take 4 seconds. The average is about 178 ms, which looks healthy. But 2 out of every 100 users waited four seconds. The average hides them completely.

A **percentile** answers a better question: how slow is the request that is slower than X% of all requests?

| Percentile | Meaning | What it tells you |
|---|---|---|
| p50 (median) | Half of requests are faster than this | The typical experience |
| p90 | 90% are faster, 1 in 10 is slower | What a regular user hits often |
| p95 | 1 in 20 requests is slower | A common SLO target |
| p99 | 1 in 100 requests is slower | The tail; where most complaints come from |
| p99.9 | 1 in 1,000 requests is slower | Matters for high traffic or fan out systems |
| max | The single slowest request | Noisy; useful for spotting outliers, not for SLOs |

Percentiles cannot be averaged. The p99 of three servers is not the mean of their three p99 values. You need the raw data or histogram buckets combined first, which is why Prometheus histograms are summed before calculating a quantile.

---

## 3. Where the Time Actually Goes

A single HTTPS request passes through several stages, and each one adds time.

![Stages of one request in two rows. Top row in white: DNS lookup, name to IP address, then TCP connect, one round trip, then TLS handshake, one more round trip. That leads to the second row: server work in yellow, covering app code, queues and locks, then database and calls in yellow, covering queries and other services, and finally a black node, response arrives, the total latency.](../images/sre-latency/1796027084400-219565113.png)

*Network setup costs are paid before the server even starts working. Server work is usually where the tail hides.*

`curl` can break a request into these stages with the `-w` option. Each value is the time in seconds from the start of the request, so they add up as they go.

```bash
curl -o /dev/null -s -w 'dns: %{time_namelookup}  connect: %{time_connect}  tls: %{time_appconnect}  ttfb: %{time_starttransfer}  total: %{time_total}\n' https://api.example.in/v1/cart
```

*`ttfb` is time to first byte, the moment the server started replying.*

```plaintext
dns: 0.004211  connect: 0.012876  tls: 0.041539  ttfb: 0.318402  total: 0.321077
```

Run from a laptop in Chennai to a server in AWS Mumbai, this shows about 4 ms for DNS, 9 ms for the TCP handshake, 29 ms for TLS and then 277 ms of server work before the first byte. The network was not the problem here. The server was.

#### Rough numbers worth remembering

| Operation | Typical latency | Why it matters |
|---|---|---|
| Read from RAM | About 100 nanoseconds | Caching in memory is very cheap |
| Random read from an NVMe SSD | Tens of microseconds | Disk is far slower than memory |
| Round trip inside one AZ | Well under 1 ms | Chatty services are fine if they stay close |
| Round trip between AZs in one region | Usually 1 to 2 ms | Small, but adds up over many calls |
| Round trip Mumbai to US East | Around 200 ms | Cross region calls in a request path hurt |

These are orders of magnitude, not promises. Your real numbers depend on hardware, network path and load.

---

## 4. Tail Latency and Fan Out

Modern pages rarely make one call. Charvi's checkout page called 12 backend APIs in parallel through an API gateway, and the page could only render when the slowest one returned.

![Fan out diagram. A black node for the checkout page load, which waits for every call, points to an API gateway making 12 calls in parallel. The gateway points to three services side by side: cart service at 80 ms, pricing service at 95 ms, and inventory service in yellow at 2.4 seconds at p99. All three point to a black node, user waits 2.4 seconds, because the slowest call wins.](../images/sre-latency/1796027085120-660456991.png)

*In a fan out, the user always gets the latency of the slowest call.*

Here is the maths that surprised everyone. If each of the 12 calls has a 1% chance of being slow, the chance that at least one is slow on a given page load is `1 - 0.99^12`, about 11%. One call's p99 had become more than one page load in ten. With 100 backend calls it would be about 63%.

> 💡 **The tail is the user experience**
> 
> In a system with fan out, a backend's p99 is not a rare edge case. It is something a large share of users meet on every visit. That is why SRE teams set latency SLOs on p95 or p99 and not on the average.

---

## 5. Measuring Latency Properly

#### Quick percentiles from the command line

For a fast check against one endpoint, this script sends a number of requests one after another and prints the percentiles.

```bash
#!/usr/bin/env bash
set -euo pipefail

url="${1:?usage: latency.sh URL [count]}"
count="${2:-200}"
out="$(mktemp)"
trap 'rm -f "$out"' EXIT

for _ in $(seq "$count"); do
  curl -o /dev/null -s -w '%{time_total}\n' "$url" >> "$out"
done

sort -n "$out" | awk '
  { a[NR] = $1 }
  function pct(p,  i) { i = int(NR * p); if (i < 1) i = 1; return a[i] * 1000 }
  END {
    printf "requests %d\n", NR
    printf "p50 %.0f ms\n", pct(0.50)
    printf "p95 %.0f ms\n", pct(0.95)
    printf "p99 %.0f ms\n", pct(0.99)
    printf "max %.0f ms\n", a[NR] * 1000
  }'
```

*Save as `latency.sh`, run `chmod +x latency.sh`, then `./latency.sh https://api.example.in/v1/inventory 200`.*

```plaintext
requests 200
p50 142 ms
p95 611 ms
p99 2387 ms
max 2904 ms
```

That output is from Charvi's Saturday test of the inventory API. The median was fine. The p99 was more than 16 times the median.

> **Note**
> 
> A sequential script like this waits for each request before sending the next, so it under reports latency under real load. Proper load tools such as k6 or wrk2 send requests at a fixed rate and avoid this problem, which is called coordinated omission.

#### Percentiles in production with Prometheus

In production, services expose a histogram such as `http_request_duration_seconds`. Prometheus records the buckets, and `histogram_quantile` turns them into percentiles. Recording rules keep dashboards fast, and the alert fires on the p99.

```yaml
groups:
  - name: checkout-latency
    rules:
      - record: service:http_request_duration_seconds:p99_5m
        expr: histogram_quantile(0.99, sum by (service, le) (rate(http_request_duration_seconds_bucket[5m])))
      - record: service:http_request_duration_seconds:p50_5m
        expr: histogram_quantile(0.50, sum by (service, le) (rate(http_request_duration_seconds_bucket[5m])))
      - alert: InventoryP99LatencyHigh
        expr: service:http_request_duration_seconds:p99_5m{service="inventory"} > 0.5
        for: 10m
        labels:
          severity: page
        annotations:
          summary: "Inventory p99 latency above 500 ms for 10 minutes"
```

*`sum by (service, le)` combines buckets from all pods before the quantile is calculated, which is the correct way to get a fleet wide p99.*

Bucket boundaries matter. If your buckets jump from 0.5 seconds to 2.5 seconds, any p99 in between is only an estimate. Put buckets close together around your SLO threshold.

---

## 6. Latency SLOs

A latency SLO combines a percentile or a threshold with a time window. Two common styles are used.

| Style | Example | Strength |
|---|---|---|
| Percentile target | p99 under 500 ms, measured every 5 minutes | Easy to read on a dashboard |
| Good request ratio | 99% of requests under 500 ms over 28 days | Works directly with error budgets |

Charvi's team picked the second style for checkout: 99% of checkout API requests must finish within 500 ms over a rolling 28 day window. Every request slower than that burns error budget, just like a failed request.

---

## 7. Finding and Fixing a Slow Tail

Charvi followed these steps on the inventory service.

1. **Switch the dashboard:** replace the average panel with p50, p95 and p99 per service.
2. **Find the slow service:** inventory p99 was 2.4 s; every other service was under 300 ms.
3. **Look at a slow trace:** distributed tracing showed slow requests spending about 2.1 s waiting for a database connection, not running queries.
4. **Confirm the cause:** the connection pool had 10 connections, and Saturday peak needed about 25 at once.
5. **Fix it:** raise the pool to 30, add an index for the hottest stock query, and set a 300 ms timeout with one retry on the inventory call.
6. **Verify:** rerun the script and watch the p99 panel through the next Saturday peak.

Notice that the fix was not "add more servers". Most tail latency comes from waiting: for a lock, a connection, a thread, a garbage collection pause or a slow dependency. Find the wait first.

---

## 8. Charvi's Saturday, Fixed

The next Saturday the inventory p99 stayed at 410 ms through the morning peak, and checkout p99 dropped from 2.6 s to 520 ms. The average barely moved, from 180 ms to 150 ms, which proved how little the old panel had shown. Checkout abandonment fell from 9% back to about 5%, worth roughly ₹6 lakh of recovered orders every weekend. The old average panel was deleted so nobody would trust it again.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: percentiles show what real users feel; averages hide the slow ones.
- Reality: in fan out systems, a backend's p99 reaches a large share of users.
- Reality: most tail latency comes from waiting, so tracing beats guessing.
- Reality: latency rises sharply as utilisation gets high, because queues grow.

**❌ Cons**

- Myth: a low average latency means users are happy.
- Myth: p99 only affects one user in a hundred, so it can be ignored.
- Myth: slow responses are always fixed by adding more servers.
- Myth: latency stays flat until the system is at 100% CPU.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Alerting on average latency | Slow tails never trigger an alert | Alert on p95 or p99, or a good request ratio |
| Averaging percentiles across pods | The result is mathematically meaningless | Sum histogram buckets, then take the quantile |
| Mixing failed and successful requests | Fast errors make latency look better | Track latency of successful requests separately |
| Coarse histogram buckets | p99 is a rough guess near the SLO | Add buckets around the SLO threshold |
| Testing with one request at a time | Queueing under load is never seen | Use a fixed rate load tool such as k6 or wrk2 |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why use percentiles instead of the average? | Averages hide the tail; p95 and p99 show what slow users feel |
| What is tail latency amplification? | Fan out to many backends; 1 - 0.99^n chance of hitting a slow call |
| How do you compute p99 in Prometheus? | histogram_quantile over summed rate of buckets, grouped by le |
| Latency vs throughput? | Time per request versus requests per second; queueing links them |
| p99 is high but the average is fine. What next? | Find the slow service, look at traces, check pools, locks, GC, dependencies |

#### A weak answer and a strong one

> Latency is how fast the server is. We monitor average response time and add servers if it gets slow.

> Latency is the time from request to response, and I track it as a distribution: p50 for the typical user, p99 for the tail. With fan out, a backend's p99 can hit more than 10% of page loads. In Prometheus I compute p99 from summed histogram buckets and alert on it. Last time our p99 spiked, traces showed requests waiting on a small DB connection pool, not slow queries.

The strong answer explains why percentiles matter, shows the fan out effect, names the tooling and ends with a real diagnosis.

---

## 11. Try This Today

Everything here is free and takes about 30 minutes.

- **Break down one request:** run the `curl -w` command from section 3 against any public HTTPS site and note how much time is network setup versus server work.
- **Get percentiles:** run the script from section 5 against a free test endpoint such as `https://httpbin.org/delay/0` with 100 requests and compare p50, p99 and max.
- **Do the fan out maths:** work out `1 - 0.99^n` for 5, 20 and 50 calls in a spreadsheet and see how quickly it grows.
- **Read a real histogram:** start Prometheus locally with Docker, scrape its own metrics and graph `histogram_quantile(0.99, sum by (le) (rate(prometheus_http_request_duration_seconds_bucket[5m])))`.

---

## 12. Key Takeaways

- Latency is the time from request to response, and it must be described as a distribution.
- Use p50 for the typical case and p95 or p99 for the tail; averages hide slow users.
- In fan out systems, a backend's tail becomes a common user experience.
- Compute fleet percentiles from summed histogram buckets, and alert on them.
- Most tail latency is waiting, so use traces to find what requests are waiting for.
- Next up is **Throughput**, which explains how many requests a system can handle per second and how throughput and latency pull against each other under load.
