# SLI

*SRE › Service Level Objectives*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-sli

Zara was an SRE at a bus ticket booking platform in Chennai. During festival weekends the app sold over two lakh seats a day, mostly overnight routes to Madurai, Coimbatore and Bengaluru. The reliability dashboard on the office TV showed one big green number: **99.98% uptime**. It came from a probe that called `/healthz` on the booking service every 30 seconds.

On the Saturday before Pongal, the seat lock service slowed down under load. For about three hours, roughly 7% of booking attempts failed and many more spun for over 10 seconds before the app gave up. Around 14,000 bookings were lost, close to ₹1.3 crore in tickets, and customer care logged 2,400 complaints. The dashboard stayed green the whole time, because `/healthz` only checked that the process was alive. The team was measuring something real, just not anything users cared about.

![Map of this topic. A black header node reads SLI and points to six parts. What an SLI is, good events over valid events. Kinds of SLIs, availability, latency and freshness. User journeys, start from what users do. Where to measure, client, edge or service. SLIs in Prometheus, recording rules. And interview questions, what they really ask.](../images/sre-sli/1796026884329-441584967.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an SLI Actually Is

> 💡 **In one line**
> 
> An SLI, service level indicator, is a carefully defined measurement of how well a service is working from the user's point of view, usually written as the share of good events out of all valid events.

An SLI is a number, not a goal. It answers one question: right now, and over the last few minutes, how much of what users tried actually worked well? Setting a target for that number is the job of the SLO, the next topic. Without a good SLI, every SLO, error budget and alert built on top of it is measuring the wrong thing.

- **SLI:** the measurement, for example 99.71% of booking requests succeeded in the last 5 minutes.
- **SLO:** the target for that measurement, for example 99.9% over 28 days.
- **SLA:** a contract with customers, usually looser than the SLO, with money attached.

---

## 2. The Formula: Good Events Over Valid Events

The Google SRE Workbook recommends writing every SLI as a ratio, so it always sits between 0% and 100%, where 100% means everything worked.

```plaintext
SLI = good events / valid events x 100%

Booking requests in the last 5 minutes:  48,200
Client errors (bad seat id, expired OTP):   1,150  -> not valid
Valid requests:                            47,050
Server errors and timeouts:                   136  -> not good
Good requests:                             46,914

SLI = 46,914 / 47,050 = 99.71%
```

*Worked example with numbers from a normal Friday evening.*

- **Valid events:** the requests the service is responsible for. Most teams exclude 4xx client errors such as a wrong seat id, because the service answered correctly. Rate limiting with 429 is often counted as bad, since the user still could not book.
- **Good events:** valid requests that worked the way users expect: a 2xx or 3xx response, and for latency SLIs, a response under a threshold.

These decisions sound small, but write them down. If one engineer counts 4xx as bad and another does not, the same week can look like 99.9% or 98.6%, and every argument after that is about the formula instead of the service.

---

## 3. Kinds of SLIs

Different kinds of systems need different SLIs. This table follows the categories in the Google SRE Workbook.

| System type | SLI kind | Good event means | Example |
|---|---|---|---|
| Request driven | Availability | Request answered without a server error | Booking API returns 2xx |
| Request driven | Latency | Request answered under a threshold | Booking confirmed within 2.5 s |
| Request driven | Quality | Full answer, not a degraded fallback | Seat map shown with live prices |
| Pipeline or batch | Freshness | Data updated recently enough | Seat counts less than 60 s old |
| Pipeline or batch | Correctness | Output is right | Refund amount matches the fare rules |
| Storage | Durability | Written data can be read back | Ticket PDF still downloadable |

Most services start with two: availability and latency. Add others only when a real user complaint is not covered by those two.

---

## 4. Start From User Journeys, Not From Servers

Zara's old dashboard started from servers: is the process up, how busy is the CPU. A good SLI starts from what a user is trying to do. The Workbook calls these critical user journeys. For the bus app the most important ones were search, seat selection, booking and ticket download.

![Two rows showing how an SLI is built. Top row from left to right: user journey, book a bus seat. What users want, confirmed and fast. SLI specification, share of bookings confirmed, in yellow. An arrow drops to the second row: SLI implementation, booking-api metrics where 5xx is bad. Then a black node: a recording rule that produces one number every 30 seconds.](../images/sre-sli/1796026885868-168442331.png)

*Begin with the journey and what users want, then decide how to measure it.*

The Workbook separates two things here. The **SLI specification** is what you care about, in plain words: the share of booking attempts that are confirmed. The **SLI implementation** is how you measure it: which metric, which labels, which status codes. One specification can have several implementations, each with different blind spots.

```plaintext
Journey:      Book a seat
Specification: Share of valid booking attempts that end in a confirmed booking
Good:         HTTP 2xx or 3xx from POST /v1/bookings
Valid:        All POST /v1/bookings except 4xx client errors; 429 counts as valid
Latency:      Good if confirmed within 2.5 seconds
Measured at:  booking-api Prometheus metrics, 5 minute rate
Owner:        Booking team, reviewed by SRE
```

*The SLI definition Zara's team wrote and stored in the service repository.*

---

## 5. Where to Measure

A request passes through several places, and each one sees a different slice of the truth.

![Two rows showing a booking request path. Top row from left to right: phone app, closest to the user. Load balancer, sees every request. booking-api, rich labels per route, in yellow. An arrow drops to the second row: seat-lock service, a dependency and not the journey. Then a grey node: seat database, a cause and not the user view.](../images/sre-sli/1796026887297-102711469.png)

*Measure as close to the user as you can while still getting clean, trustworthy data.*

| Where | Good at | Blind to |
|---|---|---|
| Client app (real user monitoring) | What users truly saw, including mobile networks | Noisy data, delayed upload, ad blockers |
| Load balancer logs or metrics | Every request, even when the app crashes | Which business action a request was |
| Service metrics | Rich labels: route, method, status code | Requests that never reached the service |
| Synthetic probes | Steady signal even at 3 AM with no traffic | Real user paths and real data |
| Health checks | Telling an orchestrator to restart a pod | Almost everything users care about |

Many teams use service metrics for the main SLI because they are clean and cheap, then add a load balancer or client side check to catch what the service cannot see.

---

## 6. Writing SLIs as Prometheus Recording Rules

The booking service already exposed two standard metrics from its Prometheus client library: a counter `http_requests_total` with `route` and `code` labels, and a histogram `http_request_duration_seconds`. Zara turned the written definition into recording rules, so the SLI is computed once and every dashboard and alert reads the same number.

```yaml
groups:
  - name: booking-sli
    interval: 30s
    rules:
      - record: sli:booking_availability:ratio_rate5m
        expr: |
          sum(rate(http_requests_total{job="booking-api",route="/v1/bookings",code=~"2..|3.."}[5m]))
          /
          sum(rate(http_requests_total{job="booking-api",route="/v1/bookings",code=~"2..|3..|5..|429"}[5m]))
      - record: sli:booking_latency:ratio_rate5m
        expr: |
          sum(rate(http_request_duration_seconds_bucket{job="booking-api",route="/v1/bookings",le="2.5"}[5m]))
          /
          sum(rate(http_request_duration_seconds_count{job="booking-api",route="/v1/bookings"}[5m]))
```

*booking-sli.yml, loaded through rule_files in prometheus.yml.*

- **code=~"2..|3..":** the good events: any 2xx or 3xx response.
- **code=~"2..|3..|5..|429":** the valid events: everything except 4xx client errors, with 429 kept in.
- **le="2.5":** the histogram bucket for requests that finished within 2.5 seconds. The threshold must match a bucket boundary exactly; 2.5 is one of the default buckets in the official client libraries.
- **interval: 30s:** how often Prometheus evaluates these rules and stores a fresh value.

```bash
curl -s http://prometheus.internal:9090/api/v1/query \
  --data-urlencode 'query=sli:booking_availability:ratio_rate5m' | jq -r '.data.result[0].value[1]'
curl -s http://prometheus.internal:9090/api/v1/query \
  --data-urlencode 'query=sli:booking_latency:ratio_rate5m' | jq -r '.data.result[0].value[1]'
```

*Read the current value of both SLIs through the Prometheus HTTP API.*

```plaintext
0.9971238
0.9842107
```

*Output on a busy Friday evening: 99.71% of valid bookings succeeded, and 98.42% finished within 2.5 seconds. Your values will differ.*

---

## 7. Zara's SLIs, Done Properly

After Pongal, Zara rebuilt the reliability dashboard around journeys instead of hosts.

1. **List the journeys:** search, seat selection, booking and ticket download, agreed with the product team.
2. **Write the specification:** one plain sentence per journey describing a good experience.
3. **Agree what counts:** 4xx excluded, 429 counted as bad, latency threshold of 2.5 seconds for booking.
4. **Implement it:** recording rules from booking-api metrics, plus a load balancer check for 5xx responses from crashed pods.
5. **Replace the big green number:** the office TV now shows four journey SLIs instead of probe uptime.
6. **Test it against history:** replaying the Pongal Saturday data, the booking SLI dropped to 92.8% within 6 minutes of the slowdown.

Two months later, on the Friday before Diwali, the seat lock database started to slow down again. The booking latency SLI fell from 98.4% to 91.0% in five minutes, the team saw it at once and added read capacity. The slowdown lasted 14 minutes instead of three hours.

> 💡 **What changed**
> 
> The servers, the code and even the metrics were the same. What changed was the question. The old dashboard asked whether the process was alive. The new SLIs asked whether people trying to book a seat were getting one, quickly. Only the second question tracks what users and the business feel.

---

## 8. Common Myths

**✅ Pros**

- Reality: an SLI measures what users experience, such as successful bookings, not server health.
- Reality: two or three SLIs per critical journey beat fifty dashboards of host metrics.
- Reality: health checks are for orchestrators; they say little about user experience.
- Reality: averages hide pain; ratio SLIs count every slow or failed request.

**❌ Cons**

- Myth: CPU, memory and disk usage are good SLIs.
- Myth: more SLIs always means better reliability visibility.
- Myth: if /healthz returns 200, the service is available.
- Myth: average latency is a fine latency SLI.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using probe uptime as the SLI | The service looks green while users fail | Count real user requests as good or bad |
| Counting 4xx as failures | A bot sending bad input wrecks the SLI | Exclude client errors, decide on 429 explicitly |
| One SLI for the whole service | A broken checkout hides behind a healthy home page | One SLI per critical journey |
| Latency threshold not on a bucket boundary | The query silently returns nothing or the wrong share | Pick a threshold that matches a histogram bucket |
| Definition lives in one person's head | Teams argue about numbers, not the service | Write the specification and keep it in the repo |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an SLI? | A user focused measurement, usually good events over valid events |
| SLI vs SLO vs SLA? | Measurement, internal target, external contract with consequences |
| Which SLIs would you pick for an API? | Availability and latency per critical journey, with a clear threshold |
| Should 4xx errors count against the SLI? | Usually not, but decide explicitly, and treat 429 carefully |
| Where would you measure it and why? | Trade offs between client, load balancer, service and probes |

#### A weak answer and a strong one

> An SLI is a metric like uptime or CPU usage that tells us whether our servers are healthy.

> An SLI measures what users experience, written as good events over valid events. For a booking API I would use availability, 2xx and 3xx over all requests except client 4xx, and latency, the share confirmed within 2.5 seconds, both per critical journey. I measure from service metrics with Prometheus recording rules and add a load balancer check for requests the service never sees. At my last job we replaced probe uptime with these, and the next slowdown was caught in five minutes.

The strong answer gives the formula, makes explicit choices about what counts, names where it is measured and ends with a real result.

---

## 11. Try This Today

Build a real SLI on your laptop in 15 minutes, for free, using the metrics Prometheus exposes about itself.

```bash
docker run -d --name prom -p 9090:9090 prom/prometheus:v3.5.0
for _ in $(seq 1 40); do
  curl -s -o /dev/null 'http://localhost:9090/api/v1/query?query=up'
  curl -s -o /dev/null 'http://localhost:9090/api/v1/query?query=up('
done
```

*Start Prometheus and send 40 good queries and 40 broken ones. The broken query returns HTTP 400, a client error.*

- **Open the UI:** go to `http://localhost:9090` and run `sum by (code) (rate(prometheus_http_requests_total{handler="/api/v1/query"}[5m]))` to see 200 and 400 side by side.
- **Build the SLI:** run `sum(rate(prometheus_http_requests_total{handler="/api/v1/query",code=~"2.."}[5m])) / sum(rate(prometheus_http_requests_total{handler="/api/v1/query",code=~"2..|5..|429"}[5m]))`. It shows 1, because the 400s are excluded as client errors.
- **Try the other choice:** remove the code filter from the bottom half and watch the SLI drop to about 0.5. That is the 4xx decision in action.
- **Clean up:** `docker rm -f prom` when you are done.

---

## 12. Key Takeaways

- An SLI measures how well a service works for users, usually as good events over valid events.
- Start from critical user journeys, not from servers, and write the specification in plain words.
- Decide and document what counts as valid and good, especially 4xx, 429 and the latency threshold.
- Measure close to the user where data is still clean, and cover blind spots with a second source.
- Recording rules keep one shared SLI number for every dashboard and alert.
- Next up is **SLO**, which shows how to put a target and a time window on these SLIs and choose numbers that are ambitious but honest.
