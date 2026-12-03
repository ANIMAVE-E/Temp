# SLO

*SRE › Service Level Objectives*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-slo

Neel was an SRE at a health tech startup in Ahmedabad that booked doctor appointments for about 900 clinics. In June a database failure took booking down for almost two hours on a Monday morning. In the review that followed, the CTO said the words every SRE dreads: *from now on, 99.99% for everything*. Neel's team wrote it into the dashboards as the SLO for the booking API, measured each calendar month.

Within weeks the number had become noise. 99.99% over 30 days allows only 4.3 minutes of failed bookings. A single slow deploy used that up. Alerts fired 31 times in two weeks, mostly at night and mostly for blips that fixed themselves. The SLO was missed in July, August and September, and by October nobody looked at it. Meanwhile the payment gateway that every booking depended on only promised 99.95% itself. The target was not ambitious. It was impossible, and an impossible target gets ignored.

![Map of this topic. A black header node reads SLO and points to six parts. What an SLO is, an SLI, a target and a window. Choosing the target, from history and dependencies. Choosing the window, rolling or calendar. Writing it down, an SLO document and OpenSLO. Paging on the SLO, burn rate alerts. And interview questions, what they really ask.](../images/sre-slo/1796027044511-54051205.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an SLO Actually Is

> 💡 **In one line**
> 
> An SLO, service level objective, is a target for an SLI measured over a time window, such as 99.9% of valid booking requests succeed over a rolling 28 days, that a team agrees to meet and uses to decide when reliability work comes first.

Every useful SLO has three parts. Leave one out and it stops being something you can measure.

- **The SLI:** the measurement from the previous topic, such as the share of valid bookings that succeed.
- **The target:** the level you aim for, such as 99.9%. It can also be a latency target, such as 99% of bookings confirmed within 2.5 seconds.
- **The window:** the period you judge it over, such as the last 28 days.

An SLO is internal. It is the team's own promise, set tighter than any SLA you sign with customers, so you notice and fix problems before contracts and money are involved. The SLA is the next topic.

---

## 2. Why 100% Is the Wrong Target

It feels responsible to aim for perfect. In practice a 100% target causes three problems.

- **Users cannot tell:** a patient on mobile data in a lift already sees failures from their own network. Going from 99.95% to 99.999% on your side is invisible to them.
- **Every nine costs more:** each extra nine usually means more regions, more replicas, more on call and slower releases. The cost grows much faster than the benefit.
- **No room to change:** if no failure is allowed, every deploy is a risk to the SLO, so teams stop shipping. The gap between the target and 100% is what pays for change, and the Error Budget topic builds on exactly that gap.

The Google SRE book puts it simply: 100% is the wrong reliability target for basically everything. The right target is the level where users are happy and pushing higher would cost more than it is worth.

---

## 3. Choosing the Target From Data

Neel started again, this time with evidence instead of a number from a meeting. The first question was how the booking API had actually performed, week by week, over the last quarter.

![Two rows showing how to choose an SLO target. Top row from left to right: past performance, 13 weeks of SLI data. User pain point, when complaints start. Dependency ceiling, the best you can reach, in yellow. An arrow drops to the second row: cost and effort, what each nine needs. Then a black node: the chosen SLO, achievable first and tightened later.](../images/sre-slo/1796027046072-25204029.png)

*A target comes from four inputs, not from a meeting.*

```bash
curl -s http://prometheus.internal:9090/api/v1/query_range \
  --data-urlencode 'query=sum(increase(http_requests_total{job="booking-api",code=~"2..|3.."}[7d])) / sum(increase(http_requests_total{job="booking-api",code=~"2..|3..|5..|429"}[7d]))' \
  --data-urlencode 'start=2026-07-06T00:00:00Z' \
  --data-urlencode 'end=2026-09-28T00:00:00Z' \
  --data-urlencode 'step=7d' \
  | jq -r '.data.result[0].values[] | "\(.[0] | todate)  \(.[1])"'
```

*Weekly availability SLI for 13 weeks. Prometheus keeps 15 days by default, so this needs longer retention or a long term store such as Thanos or Grafana Mimir.*

```plaintext
2026-07-06T00:00:00Z  0.99931
2026-07-13T00:00:00Z  0.99902
2026-07-20T00:00:00Z  0.99958
2026-07-27T00:00:00Z  0.99887
2026-08-03T00:00:00Z  0.99944
2026-08-10T00:00:00Z  0.99821
2026-08-17T00:00:00Z  0.99936
2026-08-24T00:00:00Z  0.99967
2026-08-31T00:00:00Z  0.99912
2026-09-07T00:00:00Z  0.99925
2026-09-14T00:00:00Z  0.99874
2026-09-21T00:00:00Z  0.99949
2026-09-28T00:00:00Z  0.99918
```

*Output for Neel's booking API. Each value is the week that ended at that time. Your values will differ.*

The weeks ranged from 99.82% to 99.97%, with most around 99.92%. Support tickets about failed bookings only spiked in the three weeks below 99.9%. Then Neel checked the ceiling: the booking API could not be more available than the things it could not work without.

```python
import sys

WINDOW_MINUTES = 28 * 24 * 60


def ceiling(percentages):
    result = 1.0
    for value in percentages:
        result *= value / 100
    return result * 100


def main():
    deps = [float(arg) for arg in sys.argv[1:]]
    best = ceiling(deps)
    bad_minutes = (100 - best) / 100 * WINDOW_MINUTES
    print("Hard dependencies:  " + ", ".join(f"{d}%" for d in deps))
    print(f"Best possible SLO:  {best:.3f}%")
    print(f"Bad minutes in 28d: {bad_minutes:.1f}")


if __name__ == "__main__":
    main()
```

*slo_ceiling.py multiplies the availability of hard dependencies in series. It assumes they fail independently, so treat the result as a rough upper limit.*

```bash
python3 slo_ceiling.py 99.95 99.99 99.99
```

```plaintext
Hard dependencies:  99.95%, 99.99%, 99.99%
Best possible SLO:  99.930%
Bad minutes in 28d: 28.2
```

*Payment gateway at 99.95%, database at 99.99% and the Kubernetes load balancer path at 99.99%.*

With a ceiling of about 99.93%, a 99.99% SLO could never be met without retries, fallbacks or a second payment provider. A 99.9% target matched what users noticed, sat just under past performance and left room for deploys.

---

## 4. Choosing the Window

The window decides how long a bad day keeps counting against you. Two kinds are common.

|  | Rolling window (for example 28 days) | Calendar window (for example a month) |
|---|---|---|
| How it works | Always the last 28 days, moving every minute | Resets on the 1st of each month |
| Good for | Day to day engineering decisions and alerts | Business reports and SLAs |
| Weakness | Harder to explain in a monthly report | A bad 30th is forgotten on the 1st |
| Why 28 days | Always exactly four weekends and four of each weekday | Months have 28 to 31 days |

Most SRE teams use a rolling 28 or 30 day window for the SLO and a calendar month for the SLA. Here is what each target allows over 28 days:

| SLO target | Bad minutes allowed in 28 days | In plain words |
|---|---|---|
| 99% | 403.2 | About 6 hours 43 minutes |
| 99.5% | 201.6 | About 3 hours 22 minutes |
| 99.9% | 40.3 | About 40 minutes |
| 99.95% | 20.2 | About 20 minutes |
| 99.99% | 4.0 | About 4 minutes, less than one bad deploy |

> **Note**
> 
> For request based SLOs, the budget is really a share of requests, not minutes. 99.9% means 1 in 1,000 valid requests may fail. The minutes above assume a full outage, which is the easiest way to feel the size of each target.

---

## 5. How an SLO Drives Decisions

An SLO is only worth having if it changes what the team does. The gap below the target becomes the error budget, and that budget drives both alerts and release decisions.

![Two rows showing how an SLO is used. Top row from left to right: the SLI, 99.91% of bookings succeed. The SLO, 99.9% over 28 days, in yellow. The error budget, 0.1% of requests may fail. An arrow drops to the second row: alerts, page on fast burn. Then a black node: decisions, ship, slow down or fix.](../images/sre-slo/1796027045300-699967697.png)

*The SLO turns a measurement into actions the whole team agrees on.*

- **SLO met with budget to spare:** ship features at the normal pace, and even take planned risks.
- **Budget burning fast:** page the on call engineer, because users are being hurt right now.
- **SLO missed:** slow releases and put reliability work at the top of the next sprint.

---

## 6. Writing the SLO Down

An SLO that lives only on a dashboard gets changed quietly when it becomes inconvenient. Neel's team wrote a short SLO document and had the product head and engineering head approve it.

```plaintext
Service:        Appointment booking API
Journey:        Patient books an appointment
SLI:            Valid POST /v1/bookings answered 2xx or 3xx; 4xx excluded, 429 counted
SLO:            99.9% over a rolling 28 days
Latency SLO:    99% of bookings confirmed within 2.5 seconds, rolling 28 days
Why this level: 13 week history 99.82% to 99.97%; complaints start below 99.9%;
                dependency ceiling about 99.93%
When missed:    feature releases slow down and reliability work goes first
Review:         every quarter, or after any major incident
Approved by:    Head of Engineering, Head of Product
```

*booking-slo.md, kept in the service repository.*

The same SLO can also live as code. OpenSLO is an open, vendor neutral YAML format for SLOs, so the definition goes through pull requests and review like any other change.

```yaml
apiVersion: openslo/v1
kind: SLO
metadata:
  name: booking-availability
  displayName: Appointment booking availability
spec:
  description: Share of valid booking requests that succeed
  service: appointment-booking
  indicator:
    metadata:
      name: booking-good-ratio
    spec:
      ratioMetric:
        counter: true
        good:
          metricSource:
            type: Prometheus
            spec:
              query: sum(http_requests_total{job="booking-api",code=~"2..|3.."})
        total:
          metricSource:
            type: Prometheus
            spec:
              query: sum(http_requests_total{job="booking-api",code=~"2..|3..|5..|429"})
  timeWindow:
    - duration: 28d
      isRolling: true
  budgetingMethod: Occurrences
  objectives:
    - displayName: Bookings succeed
      target: 0.999
```

*booking-availability.yaml in the OpenSLO v1 format. budgetingMethod Occurrences means the budget counts requests, not minutes.*

---

## 7. Paging on the SLO, Not on Every Blip

The old setup paged whenever the SLI dipped for a minute. The new rule pages only when the error budget is burning fast enough to matter. A common starting point from the SRE Workbook is to page when 2% of the budget is spent in one hour. For a 28 day window that is a burn rate of 0.02 × 672 hours = 13.44, so the error ratio must exceed 13.44 × 0.1%.

```yaml
groups:
  - name: booking-slo
    rules:
      - record: sli:booking_errors:ratio_rate5m
        expr: |
          1 - (
            sum(rate(http_requests_total{job="booking-api",code=~"2..|3.."}[5m]))
            /
            sum(rate(http_requests_total{job="booking-api",code=~"2..|3..|5..|429"}[5m]))
          )
      - record: sli:booking_errors:ratio_rate1h
        expr: |
          1 - (
            sum(rate(http_requests_total{job="booking-api",code=~"2..|3.."}[1h]))
            /
            sum(rate(http_requests_total{job="booking-api",code=~"2..|3..|5..|429"}[1h]))
          )
      - alert: BookingSLOFastBurn
        expr: |
          sli:booking_errors:ratio_rate1h > (13.44 * 0.001)
          and
          sli:booking_errors:ratio_rate5m > (13.44 * 0.001)
        labels:
          severity: page
        annotations:
          summary: "Booking is burning its 28 day error budget over 13 times too fast"
```

*booking-slo-rules.yml. The 1 hour window proves the problem is real; the 5 minute window makes the alert stop soon after the fix.*

The Error Budget topic covers the full set of fast and slow burn alerts. For now the point is simple: the SLO decides when a human gets woken up, not a CPU graph and not a one minute blip.

---

## 8. Neel's SLOs, Done Properly

1. **Measure first:** pulled 13 weeks of weekly SLI history for booking.
2. **Find the ceiling:** multiplied dependency availability to get about 99.93%.
3. **Pick achievable targets:** 99.9% availability and 99% of bookings within 2.5 seconds, rolling 28 days.
4. **Get sign off:** the SLO document was approved by engineering and product, including what happens on a miss.
5. **Rewire paging:** replaced 22 threshold alerts with burn rate alerts on the two SLOs.
6. **Review and tighten:** a quarterly review can raise the target once the team meets it comfortably.

Over the next 13 weeks, pages dropped from 31 in two weeks to 3 in a month. The SLO was met in 11 of 13 weeks. Both misses led to real fixes: one traced to the SMS OTP provider, which got a fallback provider, and one to a slow database migration.

> 💡 **What changed**
> 
> The tools barely changed. The target did. 99.99% was a wish that nobody could meet, so everyone ignored it. 99.9% came from data, fitted under the dependency ceiling and had agreed consequences, so when it was at risk people acted.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: the right SLO is the level where users are happy, not the highest number possible.
- Reality: an achievable SLO that people respect beats an ambitious one they ignore.
- Reality: a few SLOs on critical journeys work better than one per endpoint.
- Reality: an SLO is a living target that is reviewed and tightened over time.

**❌ Cons**

- Myth: a higher SLO is always better for the business.
- Myth: setting 99.99% pushes the team to be more reliable.
- Myth: every API endpoint needs its own SLO.
- Myth: once set, an SLO should never change.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Target picked in a meeting | Missed every month and then ignored | Start from history, user pain and dependencies |
| SLO tighter than dependencies allow | Impossible to meet without extra design | Compute the ceiling, or add fallbacks first |
| No window stated | Nobody knows if the SLO was met | State the window, such as rolling 28 days |
| No agreed consequence for a miss | The SLO changes nothing | Write down what happens when it is missed |
| SLO equal to the SLA | The first warning is a customer penalty | Keep the SLO stricter than the SLA |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an SLO? | Target for an SLI over a window, internal, stricter than the SLA |
| Why not aim for 100%? | Users cannot tell, cost grows per nine, no room for change |
| How do you choose the target? | History, user pain point, dependency ceiling, cost, then iterate |
| Rolling or calendar window? | Rolling for engineering decisions, calendar for reports and SLAs |
| How do SLOs change alerting? | Page on error budget burn rate instead of resource thresholds |

#### A weak answer and a strong one

> An SLO is our uptime goal. We usually set it as high as possible, like 99.99%, so the team stays focused on reliability.

> An SLO is a target for an SLI over a window, like 99.9% of valid bookings succeeding over a rolling 28 days. I choose it from past performance, the point where users start complaining and the ceiling set by hard dependencies. In my last team, a 99.99% target sat above our 99.93% dependency ceiling and was ignored. We moved to 99.9%, paged on burn rate instead of CPU and cut pages from 31 in two weeks to 3 a month.

The strong answer names all three parts of an SLO, explains how the number was chosen and shows that the SLO changed real behaviour.

---

## 11. Try This Today

This takes about 30 minutes and costs nothing.

- **Pick one journey:** choose the most important user action in a service you know, such as login or checkout.
- **Find the ceiling:** save the script above as `slo_ceiling.py` and run it with the published availability of that journey's hard dependencies.
- **Look at history:** if you have Prometheus, run the weekly query above for 8 to 13 weeks. If not, use incident records to estimate bad minutes per month.
- **Write the document:** fill in the SLO template from section 6 with your SLI, target, window, reasoning and what happens on a miss, then share it with one teammate for review.

---

## 12. Key Takeaways

- An SLO is a target for an SLI over a time window, and all three parts must be stated.
- 100% is the wrong target; the right one is where users are happy and more reliability is not worth its cost.
- Choose the target from history, user pain, the dependency ceiling and cost, then tighten it over time.
- Rolling windows suit engineering decisions; calendar windows suit reports and contracts.
- Write the SLO down with its consequences, and page on budget burn instead of every blip.
- Next up is **SLA**, which covers the external promise to customers, how it differs from the SLO and what a breach costs.
