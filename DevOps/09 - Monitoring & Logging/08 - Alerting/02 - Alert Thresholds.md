# Alert Thresholds

*Monitoring & Logging › Alerting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-alert-thresholds

Shaurya was an SRE at a payments startup in Noida that processed UPI and card payments for about 300 online merchants. The alert thresholds had been set two years earlier by someone who had since left. Latency paged when p99 crossed 300 ms, and it fired almost every evening between 8 and 10 PM. The team had learned to acknowledge it and go back to sleep.

Then a quieter problem slipped through. One night a bank partner's gateway began rejecting 0.8% of payments. The error alert was set to fire above 1%, so it never fired. For nine hours, about 5,000 customers saw "payment failed", and merchants started calling support at 10 AM. The postmortem had a blunt line: one alert was too sensitive and cried wolf every night, the other was too relaxed and missed real money. Shaurya was asked to fix both.

![Map of this topic. A black header node reads Alert Thresholds and points to a dashed box with six parts in two rows. Thresholds from data, baseline before numbers. SLO burn rate, alert on budget spend. Duration and flapping, for and keep_firing_for. Shaurya's fix, the silent failed payments. Warning versus critical, plus predictive alerts. And interview questions, what they really ask.](../images/monitoring-logging-alert-thresholds/1796024172024-22584916.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Alert Threshold Actually Is

> 💡 **In one line**
> 
> An alert threshold is the line, plus the time window, that separates normal behaviour from behaviour a human must act on; set too low it creates noise, set too high it hides real problems.

In the last topic you learned how a rule is written. The threshold is the number inside it, such as `> 0.5`, together with the `for` duration that decides how long the line must be crossed. Choosing these numbers is where most alerting goes wrong.

| Threshold type | How it works | Good for |
|---|---|---|
| Static | A fixed number, such as p99 above 500 ms | Latency, error ratio, queue depth with stable patterns |
| Multi level | A warning line and a higher critical line | Giving early notice without paging |
| Predictive | Alert on where a metric is heading, using predict_linear | Disks, certificates, quotas that fill steadily |
| SLO burn rate | Alert on how fast the error budget is being spent | User facing reliability, the most trusted pages |
| Anomaly or dynamic | Compare with a learned baseline, such as CloudWatch anomaly detection | Traffic with strong daily and weekly patterns |

---

## 2. Start From Real Data, Not Round Numbers

The 300 ms threshold was a round number someone liked. Shaurya's first step was to look at what normal actually was, using four weeks of data so that weekends and a sale day were included.

![Steps for choosing a threshold, top to bottom. Pull 2 to 4 weeks of data, including peak hours and sale days. Find the normal peak, here p99 at peak is 340 ms. Set the threshold above the peak, highlighted in yellow: warning at 500 ms and critical at 800 ms. Pick a for duration long enough to skip spikes. Finally, shown in black, review firings monthly and tune or delete noisy rules.](../images/monitoring-logging-alert-thresholds/1796024173874-122056879.png)

*A threshold should sit clearly above normal peak behaviour, not above the daily average.*

```bash
curl -s http://localhost:9090/api/v1/query --data-urlencode \
  'query=quantile_over_time(0.95, histogram_quantile(0.99, sum by (le) (rate(http_request_duration_seconds_bucket{job="payments"}[5m])))[28d:5m])' \
  | jq -r '.data.result[0].value[1]'
curl -s http://localhost:9090/api/v1/query --data-urlencode \
  'query=max_over_time(histogram_quantile(0.99, sum by (le) (rate(http_request_duration_seconds_bucket{job="payments"}[5m])))[28d:5m])' \
  | jq -r '.data.result[0].value[1]'
```

*A subquery samples p99 every 5 minutes for 28 days. The first query gives the 95th percentile of those values, the second gives the worst one.*

On Shaurya's Prometheus server the answers looked like this, in seconds; your numbers will differ:

```plaintext
0.338
0.412
```

So p99 sat at or below about 340 ms most of the time, and even the worst 5 minute window in a month reached only 412 ms. A 300 ms threshold sat *below* normal peak, which is why it fired every evening. Shaurya chose 500 ms for a warning and 800 ms for a page, both clearly above anything the system did on a healthy day.

> **Note**
> 
> Heavy subqueries over 28 days are fine to run once by hand. For dashboards or rules, save the p99 as a recording rule first and query that series instead.

---

## 3. Duration Matters as Much as the Number

A threshold without a duration is half a decision. One slow garbage collection pause can push p99 over any line for 30 seconds. The `for` clause asks: has this stayed bad long enough to matter?

| Situation | Typical for | Why |
|---|---|---|
| Service fully down (up == 0) | 1m to 2m | Users are failing right now |
| Error ratio well above normal | 2m to 5m | Real, but avoid single scrape blips |
| Latency warning | 10m to 15m | Short spikes are common and harmless |
| Disk predicted full in hours | 10m to 30m | Trend must be stable before you trust it |
| Certificate expiring in 14 days | 1h or more | Nothing changes minute to minute |

The opposite problem is **flapping**: a metric that hovers around the line fires, resolves, fires again, and sends a fresh notification each time. Prometheus has `keep_firing_for` for this. With `keep_firing_for: 10m` an alert stays firing for 10 minutes after the condition clears, so a metric bouncing around 800 ms produces one incident, not six.

---

## 4. Warning and Critical: Two Lines, Two Audiences

Using two levels lets you see trouble early without waking anyone. Warnings go to a Slack channel for working hours; critical alerts page the on call engineer. Here are Shaurya's latency rules plus a predictive disk rule:

```yaml
groups:
  - name: payments-latency
    rules:
      - alert: PaymentLatencyHigh
        expr: |
          histogram_quantile(0.99,
            sum by (le) (rate(http_request_duration_seconds_bucket{job="payments"}[5m]))
          ) > 0.5
        for: 10m
        labels:
          severity: warning
        annotations:
          summary: "Payments p99 is {{ $value | humanizeDuration }}, normal peak is about 340ms"
      - alert: PaymentLatencyCritical
        expr: |
          histogram_quantile(0.99,
            sum by (le) (rate(http_request_duration_seconds_bucket{job="payments"}[5m]))
          ) > 0.8
        for: 5m
        keep_firing_for: 10m
        labels:
          severity: critical
        annotations:
          summary: "Payments p99 is {{ $value | humanizeDuration }}, users are waiting"
      - alert: DiskWillFillIn4Hours
        expr: |
          predict_linear(node_filesystem_avail_bytes{mountpoint="/"}[1h], 4 * 3600) < 0
          and
          node_filesystem_avail_bytes{mountpoint="/"}
            / node_filesystem_size_bytes{mountpoint="/"} < 0.25
        for: 10m
        labels:
          severity: critical
        annotations:
          summary: "{{ $labels.instance }} root disk will be full within 4 hours"
```

*payments-latency.yml: a warning at 500 ms, a critical at 800 ms with keep_firing_for, and a disk rule that looks ahead.*

- **Warning at 500 ms for 10m:** clearly above the 340 ms normal peak, long enough to ignore GC pauses.
- **Critical at 800 ms for 5m:** users are visibly waiting, so it pages sooner, and stays firing for 10 minutes after recovery to avoid flapping.
- **predict_linear:** fits a straight line to the last hour of free space and asks if it reaches zero within 4 hours. The extra condition, less than 25% free, stops it firing on huge disks that merely wobble.

A plain *disk above 90%* rule fails in both directions. On a 2 TB volume, 10% is still 200 GB and can last weeks. On a busy 20 GB log disk, the last 2 GB can vanish in minutes. Asking *when* the disk will be full is the better question.

---

## 5. SLO Burn Rate: The Threshold Users Actually Feel

The 1% error threshold missed a 0.8% failure rate for nine hours. Lowering it to 0.5% would have paged every time a single bank had a hiccup. The better tool is the **error budget**.

Shaurya's team agreed on an SLO: 99.9% of payments succeed over 30 days. That leaves an error budget of 0.1%, which is about 43 minutes of full outage in a month. The **burn rate** is how fast you spend it: the current error ratio divided by 0.001. A burn rate of 1 uses the budget exactly in 30 days. The 0.8% night was a burn rate of 8, enough to empty a whole month's budget in under four days.

![Burn rate tiers, top to bottom. The SLO is 99.9% success over 30 days. That gives an error budget of 0.1%, about 43 minutes of failure. The burn rate, highlighted in yellow, is the error ratio divided by 0.001. It splits into three tiers in one row: fast burn at 14.4 times, checked over 1 hour and 5 minutes, which pages, in black. Slow burn at 6 times, checked over 6 hours and 30 minutes, which also pages, in black. Steady burn at 1 times, checked over 3 days and 6 hours, which opens a ticket, in white.](../images/monitoring-logging-alert-thresholds/1796024175604-352250963.png)

*Each tier uses a long window to prove the problem is real and a short window to prove it is still happening.*

These tiers come from the Google SRE Workbook. A 14.4x burn for one hour spends 2% of the monthly budget; a 6x burn for six hours spends 5%. Both windows must agree, so the alert fires only for sustained problems and resolves quickly once the errors stop.

```yaml
groups:
  - name: payments-slo
    rules:
      - alert: PaymentErrorBudgetFastBurn
        expr: |
          (
            sum(rate(payment_requests_total{status="failed"}[1h]))
              / sum(rate(payment_requests_total[1h])) > (14.4 * 0.001)
          )
          and
          (
            sum(rate(payment_requests_total{status="failed"}[5m]))
              / sum(rate(payment_requests_total[5m])) > (14.4 * 0.001)
          )
        for: 2m
        labels:
          severity: critical
        annotations:
          summary: "Payments are burning error budget 14.4 times too fast"
      - alert: PaymentErrorBudgetSlowBurn
        expr: |
          (
            sum(rate(payment_requests_total{status="failed"}[6h]))
              / sum(rate(payment_requests_total[6h])) > (6 * 0.001)
          )
          and
          (
            sum(rate(payment_requests_total{status="failed"}[30m]))
              / sum(rate(payment_requests_total[30m])) > (6 * 0.001)
          )
        for: 15m
        labels:
          severity: critical
        annotations:
          summary: "Payments are burning error budget 6 times too fast"
```

*payments-slo.yml: multiwindow burn rate alerts for a 99.9% SLO.*

> 💡 **Why burn rate works**
> 
> A static threshold asks whether the error ratio is high right now. A burn rate asks whether you will break your promise to users if this continues. A small leak that lasts all night and a big spike that lasts minutes both get caught, and harmless blips do not page anyone.

---

## 6. Shaurya's Thresholds, Fixed

1. **Baseline everything:** four weeks of p99, error ratio and disk growth for each service.
2. **Move latency lines above normal peak:** 500 ms warning, 800 ms critical, instead of 300 ms paging.
3. **Replace the 1% error page** with fast and slow burn rate alerts on a 99.9% SLO.
4. **Replace disk above 90%** with predict_linear plus a free space guard.
5. **Add keep_firing_for** to rules that used to flap around the line.
6. **Review monthly:** any rule that fired with no action taken gets tuned or deleted.

The nightly latency pages stopped the first week, because nothing had actually been wrong. Three weeks later a different bank gateway began failing 0.9% of payments just after 9 PM. The old 1% rule would have stayed silent all night again. This time the slow burn alert paged Shaurya a little after 1 AM, the team routed that bank's traffic to a backup gateway within 20 minutes, and merchants never had to call support. Monthly pages fell from 31 to 6, and every one of them needed a human.

---

## 7. Common Myths

**✅ Pros**

- Reality: good thresholds come from weeks of real data, including peaks.
- Reality: lower thresholds mostly add noise; burn rate catches small leaks better.
- Reality: thresholds drift as traffic grows, so review them every month or quarter.
- Reality: predictive and SLO based alerts beat simple percentages for disks and errors.

**❌ Cons**

- Myth: round numbers like 80% CPU or 300 ms are safe defaults.
- Myth: a lower threshold always means you catch problems sooner.
- Myth: once thresholds are set, they never need to change.
- Myth: disk above 90% is the right disk alert for every server.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Threshold below normal peak | Fires every busy evening and gets ignored | Set it above the 4 week peak with margin |
| Thresholds on averages | A healthy average hides slow users | Use p95 or p99 for latency |
| Same for on every rule | Urgent alerts are slow, noisy ones still flap | Match for to urgency and metric behaviour |
| Percentage based disk alerts | Big disks page early, small ones too late | Use predict_linear with a free space guard |
| Error ratio with no traffic guard | 2 errors out of 3 requests at 4 AM look like 66% | Use burn rate windows or a minimum request rate |
| Never revisiting numbers | Growth makes old lines meaningless | Review firings and baselines monthly |

---

## 9. Interview Questions on This Topic

Thresholds come up in SRE interviews as design questions, often framed as "how would you alert on this service?"

| Question | What a strong answer includes |
|---|---|
| How do you choose a latency threshold? | Weeks of p99 data, set above normal peak, warning and critical, a for clause |
| What is an error budget burn rate? | Error ratio divided by allowed ratio, 1 means budget gone exactly at period end |
| Why multiwindow burn rate alerts? | Long window proves it is real, short window proves it is still happening |
| How do you alert on disk space? | predict_linear on free bytes, plus a guard, not a fixed percentage |
| How do you stop flapping alerts? | Longer for, keep_firing_for, smoothing windows in the query |

#### A weak answer and a strong one

> I would alert when the error rate goes above 1% and latency goes above 300 ms, because those are standard numbers.

> I first pull a few weeks of p99 and error data to find the normal peak. For latency I set a warning and a critical line above that peak, each with a for duration. For errors I define an SLO, say 99.9%, and page on multiwindow burn rates, 14.4x over 1 hour and 5 minutes and 6x over 6 hours and 30 minutes. That catches a slow 0.8% leak overnight that a 1% static line would miss, without paging on short blips.

The strong answer starts from data, explains the mechanism and shows a case where the naive threshold fails.

---

## 10. Try This Today

About 30 minutes, free, on any Prometheus you can reach, or a local one in Docker with node_exporter.

- **Find your baseline:** run `max_over_time` and `quantile_over_time` subqueries on a metric you care about, as in section 2.
- **Try predict_linear:** graph `predict_linear(node_filesystem_avail_bytes{mountpoint="/"}[1h], 4 * 3600)` next to the real free bytes and see how the forecast moves.
- **Do the burn rate maths:** pick an SLO of 99.5% and work out the error budget in minutes for 30 days, and the burn rate of a 2% error ratio.
- **Audit one rule:** take any alert at your workplace or college project and check whether its threshold sits above the normal peak.

For the maths: 99.5% leaves 0.5% of 43,200 minutes, which is 216 minutes, and a 2% error ratio is a burn rate of 4.

---

## 11. Key Takeaways

- A threshold is a number plus a duration; both must come from real data.
- Set static lines above the normal peak, with separate warning and critical levels.
- Use keep_firing_for and sensible for durations to stop flapping and blips.
- Alert on where disks are heading with predict_linear, not on a fixed percentage.
- SLO burn rate alerts catch slow leaks and big spikes while ignoring harmless noise.
- Next up is **Notification Channels**, which covers where alerts go once they fire: Slack, email, PagerDuty and phone calls, and how to route each severity.
