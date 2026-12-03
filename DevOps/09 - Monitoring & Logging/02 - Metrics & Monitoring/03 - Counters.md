# Counters

*Monitoring & Logging › Metrics & Monitoring*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-counters

Agastya was an SRE at a UPI payments app in Bengaluru that handled about 4,000 payments a minute in the evening rush. The payment service already had a metric called `upi_payment_failures_total`, and someone had written an alert on it long ago: fire when the value is above 5,000. On busy days the number crossed 5,000 around 3 PM and the alert fired every single afternoon. After a month of that, the team muted it.

One Friday at 7:10 PM, a partner bank's switch started rejecting requests. Failures jumped from about 40 a minute to 1,100 a minute. The muted alert stayed silent, and even the Grafana panel looked calm, because a deploy at 6:45 PM had restarted every pod and reset the counter to zero. For 38 minutes, around 40,000 payments failed before a flood of angry posts reached the support team. In the review, Agastya pointed at the alert rule and said: "We were comparing a running total to a fixed number. That can never work."

![Map of this topic. A black header node labelled Counters points to a dashed box with six parts. Yellow: what a counter is, a total that only grows. Yellow: rate and increase, turning totals into speed. White: counters in code, inc, labels and the _total suffix. White: alerting on counters, Agastya's UPI evening. White: resets, why raw values mislead. Grey: interview questions, what they really ask.](../images/monitoring-logging-counters/1796025815607-310148296.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Counter Actually Is

> 💡 **In one line**
> 
> A counter is a metric that holds a running total of events since the process started; it only goes up, it drops back to zero when the process restarts, and you almost always read it as a rate.

Think of the odometer in a car. It tells you the total kilometres the car has ever driven. That total alone says nothing about how fast you are going right now. To get speed, you look at how much the odometer changed over the last few seconds. Counters work the same way: the raw number is the odometer, and `rate()` is the speedometer.

In the last topic you saw that every metric becomes a time series. A counter series has a special shape: it climbs, it never dips, and when a pod or process restarts it falls to zero and starts climbing again. Prometheus knows this shape and handles it for you, as long as you use the right functions.

> Never ask a counter "how many". Ask it "how fast".

---

## 2. What Makes a Good Counter

Use a counter for anything you would describe with "how many times" or "how much in total".

| Good counter | Example metric | What you usually graph |
|---|---|---|
| Requests handled | http_requests_total | Requests per second |
| Errors or failures | upi_payments_total{result="failed"} | Failures per second, failure ratio |
| Bytes sent or received | node_network_transmit_bytes_total | Bandwidth in bytes per second |
| Time spent busy | node_cpu_seconds_total | CPU utilisation |
| Retries and timeouts | http_client_retries_total | Retries per minute |

If the thing can go down, such as queue length, memory used or active users, it is not a counter. That is a gauge, the next topic. Getting this wrong is a common bug: a queue size declared as a counter will rise forever and never show the backlog draining.

---

## 3. Counters in Code

Here is the payment service counter, written the right way with the official Python client. One metric with labels, instead of separate metrics for success and failure.

```python
import random
import time

from prometheus_client import Counter, start_http_server

PAYMENTS = Counter(
    "upi_payments_total",
    "UPI payment attempts by bank and result",
    ["bank", "result"],
)


def pay(bank):
    ok = random.random() > 0.02
    PAYMENTS.labels(bank=bank, result="success" if ok else "failed").inc()


if __name__ == "__main__":
    start_http_server(8000)
    while True:
        pay(random.choice(["hdfc", "sbi", "icici"]))
        time.sleep(0.05)
```

*payments_metrics.py: one counter, two labels with small fixed value sets.*

- **Counter(name, help, labels):** declares the metric. The name ends in `_total`, the Prometheus convention for counters.
- **.labels(...).inc():** adds 1 to one series. `inc(2.5)` adds any positive amount.
- **No dec():** counters have no way to go down. Calling `inc(-1)` raises a `ValueError`.
- **count_exceptions():** a decorator or context manager that adds 1 whenever the wrapped code raises an exception.

Run it and look at the endpoint. After about 30 seconds on a laptop the output looks like this; your numbers will differ.

```bash
curl -s localhost:8000/metrics | grep '^upi_payments_total'
```

```plaintext
upi_payments_total{bank="sbi",result="success"} 187.0
upi_payments_total{bank="hdfc",result="success"} 191.0
upi_payments_total{bank="icici",result="success"} 182.0
upi_payments_total{bank="hdfc",result="failed"} 5.0
upi_payments_total{bank="icici",result="failed"} 3.0
upi_payments_total{bank="sbi",result="failed"} 4.0
```

> **Note**
> 
> The Python client also exposes a `upi_payments_created` series holding the Unix time each series was created. Prometheus can use it to spot resets more precisely, but you rarely query it yourself.

---

## 4. Resets: Why the Raw Value Misleads

The raw value of a counter depends on when the process last started. Two pods handling identical traffic can show 4 lakh and 900 simply because one restarted this morning. That is why Agastya's "above 5,000" alert was broken twice over: it fired on normal busy days, and it went quiet after every deploy.

![How rate handles a counter reset, in two rows. Top row from left to right: the counter climbs through 1000, 1060 and 1120, then the pod restarts and the counter goes back to 0, then the next scrape reads 30, highlighted in yellow. Bottom row from left to right: rate sees a drop and treats it as a reset, highlighted in yellow, so it counts plus 30 instead of minus 1090, and the result is the correct speed of about 3.5 per second, shown in black.](../images/monitoring-logging-counters/1796025816270-427924070.png)

*A counter can only go down because of a restart, so rate() treats any drop as a reset and keeps counting.*

Here is the arithmetic for samples 15 seconds apart: 1000, 1060, 1120, then a restart, then 30 and 90. The increases are 60, 60, 30 (the new value after the reset) and 60, which is 210 events in 60 seconds, or 3.5 per second. Plain subtraction would give 90 minus 1000, a nonsense negative number.

---

## 5. Reading Counters: rate, irate and increase

PromQL has three functions made for counters. All three take a range vector, the `[5m]` part, and all three handle resets.

| Function | Returns | Use it for |
|---|---|---|
| rate(x[5m]) | Average per second increase over the window | Dashboards and alerts, the default choice |
| irate(x[5m]) | Per second speed from the last two samples only | Very spiky, zoomed in graphs; not alerts |
| increase(x[1h]) | Total increase over the window, rate x seconds | "How many failures in the last hour" |

```plaintext
sum by (bank) (rate(upi_payments_total{result="failed"}[5m]))

sum(increase(upi_payments_total{result="failed"}[1h]))

1 - avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m]))
```

*Failures per second per bank, total failures in the last hour, and CPU utilisation from a counter of idle seconds.*

In the Prometheus UI the first query returns something like this while the test script runs; your numbers will differ.

```plaintext
{bank="hdfc"}   0.13
{bank="icici"}  0.12
{bank="sbi"}    0.14
```

- **Window size:** pick at least four times the scrape interval, so with a 15 second scrape use `[1m]` or more. Grafana's `$__rate_interval` does this for you.
- **Fractions are normal:** `increase()` extrapolates to the edges of the window, so it can return 41.7 failures. That is expected, not a bug.

#### Rate first, then sum

Always apply `rate()` to each raw series and only then add them up. If you sum first, one pod restarting looks like the whole total dropping, and the reset logic can no longer see which series reset.

![Correct order for a counter query, in two rows. Top row from left to right: raw counters, one per pod, then rate first, which fixes resets per pod, highlighted in yellow, then sum by bank, giving one line per bank. Bottom row from left to right: failed divided by all gives the failure ratio, highlighted in yellow, then a check for above 0.05 for 5 minutes, then page the on call engineer with the bank name, shown in black.](../images/monitoring-logging-counters/1796025816974-525612430.png)

*rate() works on each pod's own counter. Only after that do you sum, divide and alert.*

---

## 6. Alerting on Counters

A good counter alert compares a *ratio of rates* to a threshold. Here is the rule Agastya wrote, in a Prometheus rule file.

```yaml
groups:
  - name: upi-payments
    rules:
      - alert: UpiFailureRatioHigh
        expr: |
          (
            sum by (bank) (rate(upi_payments_total{result="failed"}[5m]))
            /
            sum by (bank) (rate(upi_payments_total[5m]))
          ) > 0.05
          and
          sum by (bank) (rate(upi_payments_total[5m])) > 1
        for: 5m
        labels:
          severity: page
        annotations:
          summary: "UPI failures above 5% for {{ $labels.bank }}"
          description: "{{ $value | humanizePercentage }} of payments via {{ $labels.bank }} failed over the last 5 minutes."
```

*payments-rules.yml: page when more than 5% of a bank's payments fail for 5 minutes, but only when that bank has real traffic.*

- **Ratio, not total:** 5% failures means the same thing at 2 PM and at 2 AM, and it does not care when the pods last restarted.
- **by (bank):** one alert per bank, so the page already says where the problem is.
- **and ... > 1:** ignores banks with less than one payment a second, so three failures at 4 AM do not wake anyone.
- **for: 5m:** the condition must hold for 5 minutes, which filters out short blips.

Check the file with `promtool check rules payments-rules.yml` before loading it. promtool ships in the same release archive as Prometheus.

---

## 7. Agastya's Fix, Step by Step

1. **Replace the metric:** swap `upi_payment_failures_total` for `upi_payments_total{bank, result}`, so successes and failures share one name.
2. **Delete the old alert:** the "above 5,000" rule could never be right, so it went entirely.
3. **Rebuild the dashboard:** every counter panel wrapped in `rate()`, with failure ratio per bank as the top panel.
4. **Add the ratio alert:** the rule from section 6, checked with promtool, routed to the payments on call rotation.
5. **Test it:** in staging, inject 10% failures for one bank and confirm a page arrives within about 6 minutes.
6. **Test a deploy:** restart every pod during the injection and confirm the alert keeps firing.

Seven weeks later, at 11:20 AM on a weekday, an issuer bank started timing out. The failure ratio for that bank crossed 5% within a minute, and the page arrived at 11:26 with the bank name in the title. The team switched on a banner telling users of that bank to retry later and alerted the partner. The problem was contained in 12 minutes, around 2,100 payments failed instead of 40,000, and there was a deploy in the middle of it that changed nothing on the graph.

> 💡 **What changed**
> 
> The counter itself was always correct. What changed was the question asked of it. Instead of "is the total big", the team asked "what share of payments is failing right now", which a rate answers no matter when the pods restarted.

---

## 8. Common Myths

**✅ Pros**

- Reality: a counter falling to zero after a restart is expected, and rate() handles it.
- Reality: the raw total depends on uptime, so it is almost never the number you want.
- Reality: increase() is rate() times the window, so it can return fractions.
- Reality: irate() is jumpy by design; rate() is the steadier choice for alerts.

**❌ Cons**

- Myth: a counter dropping to zero means data was lost.
- Myth: a big counter value means the system is busy right now.
- Myth: increase() should always return a whole number.
- Myth: irate() is just a more accurate rate() for alerts.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Alerting on the raw total | Fires on busy days, goes silent after deploys | Alert on a rate or a ratio of rates |
| sum before rate | One pod restart looks like a huge drop | rate() each series, then sum |
| Using a counter for a queue size | The line only rises and hides the backlog | Use a gauge for anything that goes down |
| Separate metrics per outcome | payments_ok and payments_failed are hard to divide | One metric with a result label |
| Window shorter than two scrapes | rate() returns nothing or gaps | Use at least four times the scrape interval |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a counter? | A cumulative total that only goes up and resets to zero on restart |
| Why not graph the raw counter? | It depends on uptime; rate() shows current speed |
| rate vs irate vs increase? | Average per second, last two samples, total over the window |
| How does rate() handle restarts? | Any drop is treated as a reset and the new value is added |
| How would you alert on errors? | Ratio of error rate to total rate, a minimum traffic guard, a for clause |

#### A weak answer and a strong one

> A counter counts things. I would alert when the error counter goes above a limit.

> A counter is a running total that only increases and resets on restart, so the raw value depends on uptime. I read it with rate() over a window of at least four scrapes, apply rate before sum, and alert on errors as a ratio, failed rate over total rate, above 5% for 5 minutes with a minimum traffic guard. In my last team that replaced a raw threshold alert that fired every afternoon.

The strong answer explains resets, the order of rate and sum, and a real alert design, which is exactly what interviewers probe next.

---

## 11. Try This Today

Watch a counter reset and survive it, all on your laptop in about 20 minutes.

- **Step 1:** run `pip install prometheus-client`, save the script from section 3 and run `python3 payments_metrics.py`.
- **Step 2:** run Prometheus in Docker with a `prometheus.yml` that scrapes `host.docker.internal:8000` every 15 seconds.
- **Step 3:** graph `upi_payments_total` and `rate(upi_payments_total[1m])` side by side for five minutes.
- **Step 4:** stop the script with Ctrl+C, start it again, wait two minutes and compare: the raw line falls to zero, the rate line barely moves.

---

## 12. Key Takeaways

- A counter is a running total that only goes up and resets to zero when the process restarts.
- The raw value depends on uptime, so read counters with rate(), irate() or increase().
- rate() treats any drop as a reset, so restarts do not break your graphs.
- Apply rate() to each series first, then sum, then divide.
- Alert on a ratio of rates with a for clause, never on the raw total.
- Next up is **Gauges**, which covers the metric type that moves up and down, like queue length and memory in use.
