# Availability

*SRE › Reliability & Availability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-availability

Rudra was the only SRE at a payroll software company in Bengaluru with about 600 business customers. The biggest one, a retail chain with 40,000 employees, paid ₹12 lakh a month, and its contract promised 99.95% monthly availability. If the company missed it, the customer got 10% of that month's fee back as a service credit.

On the 2nd of July the customer's IT head sent an email with a spreadsheet. Their own monitoring had logged three outages in June: 19 minutes, 16 minutes and 12 minutes, all during salary processing week. Rudra's dashboard said June was 99.99%. Both could not be right. After an hour of digging, the reason was embarrassing: the uptime tool only checked `/health`, and that endpoint did not touch the database. During all three outages the database connection pool was exhausted, so every payroll API call returned HTTP 503 while `/health` happily returned 200. The real number was 99.89%, the contract was breached, and the company paid ₹1.2 lakh in credits. This lesson is about measuring availability so that never happens to you.

![Map of this topic. A black header node says Availability and points to six parts. The formula, uptime over total time. The nines, the downtime each target allows. Two ways to measure, time based and request based. Prometheus queries, live availability numbers. Rudra's SLA breach, 47 minutes and 1.2 lakh rupees. Interview questions, what they really ask.](../images/sre-availability/1796024666957-217905800.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Availability Actually Means

> 💡 **In one line**
> 
> Availability is the fraction of time, or of requests, in which a service was able to do its job for users, usually written as a percentage such as 99.9%.

The classic formula is simple: **availability = uptime ÷ (uptime + downtime)** over a fixed period. A 30 day month has 43,200 minutes. If a service was down for 43 of them, availability is 43,157 ÷ 43,200, which is 99.90%.

In the previous topic you saw that reliability is the umbrella and availability is one part of it. Availability answers a narrow question: could users get a working response at all? It does not care whether the response was slow or subtly wrong. That narrowness is exactly why it is the most common number in contracts, status pages and dashboards. It is easy to explain and easy to calculate, as long as you are honest about what counts as down.

> Availability is a promise about minutes. Make sure you count the minutes your users count.

---

## 2. The Nines and What They Allow

People describe availability in nines. Three nines is 99.9%, four nines is 99.99%. Every extra nine cuts the allowed downtime by ten times, and usually multiplies the engineering cost.

| Target | Downtime per year | Per 30 day month | Per day |
|---|---|---|---|
| 99% (two nines) | 3.65 days | 7.2 hours | 14.4 minutes |
| 99.5% | 1.83 days | 3.6 hours | 7.2 minutes |
| 99.9% (three nines) | 8.76 hours | 43.2 minutes | 1.44 minutes |
| 99.95% | 4.38 hours | 21.6 minutes | 43.2 seconds |
| 99.99% (four nines) | 52.6 minutes | 4.32 minutes | 8.64 seconds |
| 99.999% (five nines) | 5.26 minutes | 25.9 seconds | 0.86 seconds |

Look at the 99.99% row. You get about 4 minutes a month. If a human has to wake up, open a laptop and log in before anything is fixed, one incident uses the whole month. Four nines is only realistic with automatic failover. Rudra's 99.95% contract allowed 21.6 minutes in June, and the three outages added up to 47.

---

## 3. Two Ways to Measure: Time and Requests

![Two measurement methods side by side, each in its own dashed box. Left, time based: probe /health every minute, count the minutes where the probe failed, good for simple sites and contracts, shown in grey. Right, highlighted in yellow, request based: look at every real user request, count requests that did not return 5xx, good for APIs with real traffic, shown in black.](../images/sre-availability/1796024667801-298211683.png)

*Time based checks ask whether a probe passed. Request based checks ask how many real users succeeded.*

- **Time based:** a synthetic probe calls the service every minute, and each failed minute counts as downtime. Simple, and it works even at 3 AM with no traffic. Its weakness is that it only sees what the probe touches.
- **Request based:** count real requests and how many failed with a server error. Availability is successful requests ÷ total requests. It reflects real users, but needs enough traffic to be meaningful.
- **Partial outages:** if 30% of requests fail for 10 minutes, time based counting must decide whether that minute was up or down. Request based counting handles it naturally: those 10 minutes cost 30% of their requests.
- **What counts as down:** agree on it in writing. Planned maintenance, client errors (4xx) and failures in the customer's own network are usually excluded in contracts.

Most mature teams use both. A deep synthetic probe that exercises the real path, including the database, catches outages when traffic is quiet. Request based numbers from the load balancer tell you what users actually got.

---

## 4. Calculating Availability by Hand

Rudra wrote a tiny Python script to stop doing this maths on a calculator during incidents. It prints the downtime a target allows and checks a list of outages against it.

```python
import sys

PERIODS = {"year": 365 * 24 * 60, "month": 30 * 24 * 60, "day": 24 * 60}


def allowed_downtime(target, minutes):
    return minutes * (1 - target / 100)


def availability(total_minutes, down_minutes):
    return (total_minutes - down_minutes) / total_minutes * 100


def main():
    target = float(sys.argv[1]) if len(sys.argv) > 1 else 99.95
    outages = [float(x) for x in sys.argv[2:]] or [19, 16, 12]
    for name, minutes in PERIODS.items():
        print(f"{target}% allows {allowed_downtime(target, minutes):.1f} min per {name}")
    down = sum(outages)
    actual = availability(PERIODS["month"], down)
    budget = allowed_downtime(target, PERIODS["month"])
    print(f"downtime this month: {down:.0f} min")
    print(f"actual availability: {actual:.3f}%")
    print("target met" if down <= budget else f"target missed by {down - budget:.1f} min")


if __name__ == "__main__":
    main()
```

*availability.py: the first argument is the target, the rest are outage lengths in minutes.*

```bash
python3 availability.py 99.95 19 16 12
```

Running it with Rudra's June outages prints the following:

```plaintext
99.95% allows 262.8 min per year
99.95% allows 21.6 min per month
99.95% allows 0.7 min per day
downtime this month: 47 min
actual availability: 99.891%
target missed by 25.4 min
```

For a quick one liner on any Linux box, `bc` works too: `echo "scale=4; (43200-47)/43200*100" | bc` prints `99.8900`, because `bc` cuts off digits instead of rounding.

---

## 5. Live Availability With Prometheus

Rudra then moved the number out of spreadsheets and into Prometheus. The payroll API already exposed a standard `http_requests_total` counter with a `code` label, so request based availability needed only a few rules, plus an alert that pages before the monthly budget is gone.

```yaml
groups:
  - name: payroll-availability
    rules:
      - record: job:payroll_requests:rate5m
        expr: sum(rate(http_requests_total{job="payroll-api"}[5m]))
      - record: job:payroll_errors:rate5m
        expr: sum(rate(http_requests_total{job="payroll-api",code=~"5.."}[5m]))
      - record: job:payroll_availability:ratio_rate5m
        expr: 1 - (job:payroll_errors:rate5m / job:payroll_requests:rate5m)
      - alert: PayrollAvailabilityLow
        expr: job:payroll_availability:ratio_rate5m < 0.999
        for: 10m
        labels:
          severity: page
        annotations:
          summary: "Payroll API availability below 99.9% for 10 minutes"
```

*payroll-rules.yml: three recording rules and one alert, loaded by Prometheus through rule_files.*

For the monthly figure, Rudra queried the Prometheus HTTP API directly over the last 30 days.

```bash
curl -s http://localhost:9090/api/v1/query \
  --data-urlencode 'query=1 - sum(increase(http_requests_total{job="payroll-api",code=~"5.."}[30d])) / sum(increase(http_requests_total{job="payroll-api"}[30d]))' \
  | jq -r '.data.result[0].value[1]'
```

On their Prometheus server in August the answer came back as:

```plaintext
0.99971
```

If you use the Prometheus blackbox exporter for synthetic probes, the time based version is `avg_over_time(probe_success{job="blackbox"}[30d])`, which is the share of probes that passed. On AWS, an Application Load Balancer gives you the same raw material in CloudWatch: `RequestCount`, `HTTPCode_Target_5XX_Count` and `HTTPCode_ELB_5XX_Count`.

> **Note**
> 
> Measure at the load balancer or gateway when you can. If a server crashes before logging anything, its own metrics will never show the failed requests, but the load balancer will.

---

## 6. Availability Through MTBF and MTTR

There is a second way to look at the same number. Every service cycles between running and broken. How long it runs between failures is the **MTBF** (mean time between failures), and how long it takes to recover is the **MTTR** (mean time to recovery). Both get their own topics later in this module.

![The failure and recovery cycle in two rows. Top row: service running, the time between failures, leads to a failure where users get errors, shown in black, then detect, where an alert fires and an engineer is paged. Bottom row: diagnose and fix with a rollback, restart or failover, then recovered, shown in yellow, back to running.](../images/sre-availability/1796024668666-226706177.png)

*Availability is decided by how often this loop starts and how fast it finishes.*

The formula is **availability = MTBF ÷ (MTBF + MTTR)**. A service that fails once a month (720 hours) and takes 1 hour to fix is at 720 ÷ 721, about 99.86%. Cut recovery to 15 minutes and it becomes 720 ÷ 720.25, about 99.97%, without preventing a single failure.

> 💡 **Where the nines come from**
> 
> Teams often chase availability by trying to prevent every failure. It is usually cheaper and faster to make recovery quick: good alerts, one click rollbacks and automatic failover. Shorter MTTR moves the number more than heroic prevention.

---

## 7. Rudra's Fix, Step by Step

1. **Accept the real number:** recalculate June from load balancer logs. It matched the customer's 99.89%.
2. **Make the health check deep:** add `/health/ready`, which runs a cheap database query, and point the synthetic probe at it.
3. **Switch to request based:** load the Prometheus rules above, so the dashboard shows successful requests over total.
4. **Page early:** the alert fires after 10 minutes below 99.9%, long before 21.6 minutes are used up.
5. **Fix the cause:** raise the connection pool limit and add a timeout so slow reports cannot hold connections forever.
6. **Share the number:** publish monthly availability to customers from the same Prometheus query.

July came in at 99.97% and August at 99.971%. When a database failover happened in September, the alert fired in 4 minutes and recovery took 9. The customer's IT head saw the same 99.98% that Rudra's dashboard showed, and nobody needed a spreadsheet.

---

## 8. Common Myths

**✅ Pros**

- Reality: a green /health check can hide a broken service if it skips the real dependencies.
- Reality: each extra nine costs far more, so pick the target the business truly needs.
- Reality: fast recovery often adds more nines than trying to prevent every failure.
- Reality: an outage at 2 PM on payroll day hurts far more than one at 3 AM on Sunday, even if the minutes match.

**❌ Cons**

- Myth: if the health check is green, the service is available.
- Myth: higher availability is always better, so aim for five nines.
- Myth: availability only improves by having fewer failures.
- Myth: every minute of downtime is equally bad.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Shallow health checks | Service looks up while every real call fails | Probe a path that touches the database and key dependencies |
| Probing every 5 minutes | Short outages fall between probes | Probe every 30 to 60 seconds, or use request based numbers |
| Not defining downtime | You and the customer get different numbers | Write down what counts, including partial outages |
| Counting 4xx as failures | Bad client input lowers your number | Count only server side errors |
| Promising four nines with manual recovery | One incident burns the whole month | Match the target to how fast you can recover |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you calculate availability? | Uptime over total time, or successful requests over total requests |
| How much downtime does 99.9% allow? | About 43 minutes a month, 8.76 hours a year |
| Time based vs request based? | Probe minutes versus real user requests; strengths of each |
| How do MTBF and MTTR relate? | Availability = MTBF ÷ (MTBF + MTTR); cutting MTTR is often cheaper |
| Dashboard says 99.99% but customers complain. Why? | Shallow checks, sparse probes or measuring the wrong place |

#### A weak answer and a strong one

> Availability is how long the server is up. We use an uptime monitor and try to keep it at 100%.

> Availability is the share of time or requests in which users could get a working response. 99.95% gives about 21.6 minutes a month. I prefer request based measurement at the load balancer plus a deep synthetic probe, because a shallow /health check once showed us 99.99% while users saw 99.89%. I also focus on MTTR, since faster recovery moves the number most.

The strong answer uses real numbers, knows both measurement styles, and shows a lesson learned the hard way.

---

## 11. Try This Today

About 30 minutes, free, on any laptop.

- **Do the maths:** run the Python script above for 99.9%, 99.95% and 99.99%, and memorise the monthly numbers.
- **Probe something:** run `while true; do curl -s -o /dev/null -w '%{http_code}\n' https://example.com; sleep 30; done` for 10 minutes and count the codes.
- **Try Prometheus:** start Prometheus and the blackbox exporter in Docker, probe a local nginx, stop nginx for 2 minutes, and query `avg_over_time(probe_success[15m])`.
- **Find your blind spot:** look at a health check in a project you know and write down which dependencies it does not test.

---

## 12. Key Takeaways

- Availability is uptime over total time, or successful requests over total requests, for a fixed period.
- Every extra nine cuts allowed downtime by ten times: 99.9% is 43.2 minutes a month, 99.99% is 4.32.
- A shallow health check can report 99.99% while users see far less, so probe real dependencies.
- Request based measurement at the load balancer reflects what users actually got.
- Availability = MTBF ÷ (MTBF + MTTR), so faster recovery is one of the cheapest ways to gain nines.
- Next up is **High Availability (HA)**, which shows how to design systems with no single point of failure so they stay up when parts break.
