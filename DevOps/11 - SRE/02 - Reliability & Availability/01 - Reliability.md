# Reliability

*SRE › Reliability & Availability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-reliability

Anvi worked as an SRE at an online grocery company in Pune that delivered to about 2 lakh homes a month. In the first week of October, the uptime dashboard on the big office screen showed 99.98% for the month before. It was green, and everyone was happy. Then the support lead walked over with a printout: 4,100 complaints in September, mostly from the 7 PM to 10 PM rush. Customers said the cart page showed nothing, or the checkout spinner went on for ages.

Anvi dug in. The uptime check pinged `/health` once a minute, and that endpoint really was up almost all the time. But during the evening rush, about 6% of checkout requests took longer than 10 seconds, and a cache bug made the cart API return HTTP 200 with an empty list for roughly 2% of users. Finance estimated ₹18 lakh lost in abandoned orders and refund credits. The servers were up. The service was not reliable. This lesson is about the difference, and how Anvi measured it properly.

![Map of this topic. A black header node says Reliability and points to six parts. What it means, the right answer in time. More than uptime, five things users feel. How to measure it, good events over valid events. Dependency maths, small risks multiply. Anvi's fix, the green dashboard lie. Interview questions, what they really ask.](../images/sre-reliability/1796024489382-770947375.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Reliability Actually Means

> 💡 **In one line**
> 
> Reliability is the probability that a system does what its users expect, correctly and quickly enough, whenever they need it, measured over a period of time.

Classic engineering defines reliability as the probability that a system performs its required function under stated conditions for a stated period. SRE keeps that idea but looks at it from the user's side. A service is reliable when users can complete the thing they came to do: load the cart, pay, see their order. Whether a server process is running is only one small part of that.

Two words in the definition matter a lot. **Expect** means you must write down what good looks like before you can measure it. **Over a period** means reliability is never a single snapshot. A service that was fine at 11 AM and broken every evening is not reliable, even if a spot check at 11 AM says otherwise.

> Users do not care that your server is up. They care that their order went through.

---

## 2. Reliability Is More Than Uptime

Reliability is an umbrella. Under it sit several properties, and a failure in any one of them hurts users. The next few topics zoom into some of these one by one.

| Property | The user's question | Example failure |
|---|---|---|
| Availability | Did I get a response at all? | HTTP 502 from the load balancer |
| Latency | Did it come back fast enough? | Checkout takes 12 seconds at 8 PM |
| Correctness | Was the answer right? | Cart API returns an empty list with HTTP 200 |
| Durability | Is my data still there later? | An order placed yesterday has vanished |
| Freshness | Is the data recent enough? | Stock count is 40 minutes old, items sell out after payment |

Anvi's dashboard watched only the first row. The September pain was all in rows two and three. This is the most common blind spot in teams that are new to SRE: they measure what is easy, which is whether the process answers a ping, instead of what users feel.

---

## 3. How SREs Measure Reliability

The standard SRE approach is to count events, not minutes. You pick a **valid event**, usually a real user request to an important endpoint, and decide what makes it a **good event**. Reliability is then simply good events divided by valid events over a window such as 30 days.

![Decision flow for one request, top to bottom. A valid user request, GET /api/cart, arrives. First check: was it answered without a 5xx error? If no, it is a bad event that counts against reliability. If yes, second check: was it fast enough, under 800 ms? If no, bad event. If yes, third check, highlighted in yellow: was the content correct, meaning the cart was not empty by mistake? If no, bad event. If yes, it is a good event, the user got what they needed.](../images/sre-reliability/1796024490462-714353026.png)

*A request is good only if it passes every check users care about.*

- **Valid events:** requests you agree to judge. Health checks, bots and requests from your own load tests are usually excluded.
- **Good events:** requests that passed every check: no server error, under the latency threshold, and correct where you can tell.
- **Client errors:** a 404 for a product that does not exist is usually counted as good, because the service did the right thing.
- **Window:** a rolling 28 or 30 days is common, so one bad hour does not vanish and one old bad week does not haunt you forever.

This ratio is what later becomes an SLI, and the target you set for it becomes an SLO. You will meet both properly in Module 3. For now, the key habit is to define good from the user's point of view.

---

## 4. Measuring Reliability From Logs

You do not need a fancy tool to get a first number. Anvi's nginx servers used the standard combined log format with `$request_time` added at the end of each line, so a short awk script was enough to count good and bad API requests.

```bash
#!/usr/bin/env bash
set -euo pipefail

log_file="${1:-/var/log/nginx/access.log}"
slow_ms="${2:-800}"

awk -v slow="$slow_ms" '
  $7 ~ /^\/api\// {
    total++
    status = $9 + 0
    ms = $NF * 1000
    if (status >= 500) { errors++; next }
    if (ms > slow) { slow_count++; next }
    good++
  }
  END {
    if (total == 0) { print "no API requests found"; exit 1 }
    printf "valid requests : %d\n", total
    printf "server errors  : %d\n", errors
    printf "too slow       : %d\n", slow_count
    printf "good requests  : %d\n", good
    printf "reliability    : %.2f%%\n", good / total * 100
  }
' "$log_file"
```

*reliability.sh: field 7 is the path, field 9 the status, and the last field is the request time in seconds.*

```bash
chmod +x reliability.sh
./reliability.sh /var/log/nginx/access.log 800
```

Run against one evening's log from a single Ubuntu 24.04 web server, the output looked like this. Your numbers will differ.

```plaintext
valid requests : 412870
server errors  : 1206
too slow       : 24688
good requests  : 386976
reliability    : 93.73%
```

The uptime check said 99.98%. The users' experience on that same evening was closer to 93.7%. That gap was the whole September story in two lines. Notice that this script still cannot see the empty cart bug, because those responses were fast and returned 200. Correctness usually needs help from the application itself.

---

## 5. Measuring It Properly With Prometheus

Logs are good for a first look, but you want a number that updates every minute. Anvi asked the cart team to add one counter, `cart_empty_responses_total`, which goes up whenever the API returns an empty cart for a user who has items saved. With the existing request histogram, three Prometheus recording rules turned that into a live reliability ratio.

```yaml
groups:
  - name: cart-reliability
    rules:
      - record: job:cart_requests:rate5m
        expr: sum(rate(http_request_duration_seconds_count{job="cart",route="/api/cart"}[5m]))
      - record: job:cart_good_requests:rate5m
        expr: |
          sum(rate(http_request_duration_seconds_bucket{job="cart",route="/api/cart",code!~"5..",le="0.8"}[5m]))
          - sum(rate(cart_empty_responses_total{job="cart"}[5m]))
      - record: job:cart_reliability:ratio_rate5m
        expr: job:cart_good_requests:rate5m / job:cart_requests:rate5m
```

*cart-rules.yml: the le="0.8" bucket counts requests that finished within 800 ms, and empty responses are subtracted as bad.*

```bash
promtool check rules cart-rules.yml
```

*promtool ships with Prometheus and checks rule files before you load them.*

```plaintext
Checking cart-rules.yml
  SUCCESS: 3 rules found
```

Once loaded, a Grafana panel on `job:cart_reliability:ratio_rate5m` showed the evening dips that the old uptime panel had hidden for months. For this to work, the histogram must have a bucket boundary at exactly 0.8 seconds, so check the buckets your client library uses.

> **Note**
> 
> Measure as close to the user as you can. Load balancer or gateway metrics catch problems that metrics inside one service will miss, such as a crashed pod that never got the request at all.

---

## 6. Why Small Risks Multiply

One request rarely touches one component. The checkout page at Anvi's company went through a gateway, the cart service, a pricing service and a database. If each one works 99.9% of the time and they fail independently, the journey only works when all four do.

![A request chain in two rows. Top row: a user request for the checkout page goes to the API gateway at 99.9 percent, then the cart service at 99.9 percent. Bottom row: the pricing service at 99.9 percent, then the database at 99.9 percent, ending in a black box that says the whole journey is about 99.6 percent.](../images/sre-reliability/1796024491531-183553262.png)

*Components in a chain multiply their reliability, so the whole is worse than any part.*

```bash
echo "0.999^4" | bc -l
echo "1 - (0.01^2)" | bc -l
```

*First: four components in series. Second: two independent copies in parallel, each 99% reliable.*

```plaintext
.996005996001
.9999
```

Four parts in series drop the journey to about 99.6%. Two copies in parallel, where either one is enough, lift 99% parts to 99.99%. This is why reliability work is mostly about two things: removing unnecessary links from the chain, and adding redundancy to the links that matter. The parallel maths only holds if the copies fail independently, which is exactly what the High Availability and Redundancy topics deal with.

> 💡 **The shift in thinking**
> 
> Stop asking whether each server is up. Ask what share of real user requests succeeded, quickly and correctly, and which link in the chain caused the rest.

---

## 7. Anvi's Fix, Step by Step

Here is what Anvi did over the next three weeks, and it is a good template for any team.

1. **Pick the journeys:** view cart, checkout and payment status, the three that cost money when they fail.
2. **Define good:** no 5xx, under 800 ms for cart and 2 seconds for checkout, and not an empty cart by mistake.
3. **Get a baseline:** run the log script on 30 days of logs. Cart came out at 96.1% at peak hours.
4. **Instrument correctness:** add the empty response counter and the Prometheus recording rules.
5. **Fix the biggest bad bucket:** the cache bug, then a slow pricing query found with the ratio broken down by dependency.
6. **Replace the dashboard:** the office screen now shows good over valid per journey, not ping uptime.

By November, peak hour cart reliability was 99.7%, complaints in the evening rush fell from about 4,100 to under 300 a month, and the dashboard finally told the same story as the support team.

---

## 8. Common Myths

**✅ Pros**

- Reality: a service can be up and still useless if it is slow or wrong.
- Reality: users judge the whole journey, so measure end to end, not per server.
- Reality: 100% is the wrong target; it blocks releases and costs far more than users notice.
- Reality: reliability comes from design, measurement and practice, not from heroic firefighting.

**❌ Cons**

- Myth: uptime and reliability are the same thing.
- Myth: if every component is green, users must be happy.
- Myth: a reliable service should aim for 100%.
- Myth: reliability means having strong engineers on call.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Measuring only a /health ping | Slow and wrong responses stay invisible | Measure real user requests at the load balancer |
| Counting 404s as failures | Bots probing random URLs tank the number | Count only 5xx and your own defined bad cases |
| Including health checks as valid events | Thousands of easy requests hide user pain | Filter out probes, bots and load tests |
| Averaging latency | A 300 ms average hides 6% of requests over 10 s | Use a threshold per request or percentiles |
| Never defining correct | Bugs that return 200 never show up | Add a counter for known wrong answers |

---

## 10. Interview Questions on This Topic

SRE interviews almost always start here, because the answer shows whether you think like a user or like a server.

| Question | What a strong answer includes |
|---|---|
| What is reliability? | Probability of correct, timely service over time, from the user's view |
| Reliability vs availability? | Availability is one part; latency, correctness and durability also count |
| How do you measure it? | Good events over valid events in a rolling window, per user journey |
| Why not aim for 100%? | Cost rises sharply, users cannot tell, and it freezes change |
| Five 99.9% services in a chain? | About 99.5% overall, so cut links or add redundancy |

#### A weak answer and a strong one

> Reliability means the system is up and does not go down. We use monitoring to check uptime.

> Reliability is the share of real user requests that succeed correctly and fast enough over a window like 30 days. Uptime is only one part of it. At my last team the uptime check showed 99.98% while users saw about 93.7% at peak, because of slow checkouts and an empty cart bug. We switched to good over valid events per journey and fixed the gap.

The strong answer gives a measurable definition, separates reliability from uptime, and backs it with a concrete story and numbers. That is what interviewers remember.

---

## 11. Try This Today

You can do this in about 30 minutes on a laptop, for free.

- **Get a log:** install nginx in WSL or a Multipass Ubuntu VM, add `$request_time` to the end of the log format, and hit a few pages with `curl` in a loop.
- **Make it fail:** point one location at a missing upstream so some requests return 502, and add a slow one with a sleep in a small Python app.
- **Measure:** run the reliability script above with thresholds of 200 ms and 800 ms and compare the numbers.
- **Do the maths:** use `bc -l` to work out a five service chain at 99.9% each, then the same chain with one service duplicated.

---

## 12. Key Takeaways

- Reliability is the probability that users get a correct, timely answer whenever they need it, measured over time.
- Uptime is only one part; latency, correctness, durability and freshness matter just as much to users.
- Measure it as good events divided by valid events, per user journey, over a rolling window.
- Components in a chain multiply their risk, while independent copies in parallel reduce it.
- Define what good means before you measure, or bugs that return HTTP 200 will hide forever.
- Next up is **Availability**, which zooms into the most measured part of reliability: the nines, downtime budgets and how to calculate them correctly.
