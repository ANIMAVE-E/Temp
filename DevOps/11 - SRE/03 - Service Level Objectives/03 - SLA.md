# SLA

*SRE › Service Level Objectives*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-sla

Esha was the only SRE at a payroll software company in Pune with about 120 business customers. In August the sales team closed the biggest deal in the company's history: a private bank paying ₹15 lakh a month to run salaries for 40,000 employees. The contract had a line nobody in engineering had read: *the service will be available 99.99% of the time each month, or the customer receives service credits.*

In November two things went wrong. A database failover took 38 minutes, and a bad deploy took the login page down for another 9. The team's own dashboard, which checked a health endpoint from inside the Kubernetes cluster, showed only 31 minutes of trouble and called the month 99.93%. The bank's monitoring, hitting the public URL from outside, counted all 47 minutes. Their procurement team sent a credit claim for 25% of the monthly fee, ₹3.75 lakh, along with a polite email asking how a 99.99% promise had been made at all.

Esha spent the next two weeks reading the contract line by line. The problem was not just the outage. Nobody had agreed on what "available" meant, where it would be measured from, or whether the company could even hit four nines with a single database. This lesson is about that piece of paper, the **SLA**, and how an SRE makes it honest.

![Map of this topic. At the top is SLA, pointing to six parts. What an SLA is, a promise with a price. SLI, SLO and SLA, three layers in one stack. Downtime maths, what each nine allows. Measuring it, with probes from outside. Service credits, Esha's costly month. And interview questions, what they really ask.](../images/sre-sla/1796024611099-849580997.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an SLA Actually Is

> 💡 **In one line**
> 
> A Service Level Agreement (SLA) is a written promise from a provider to a customer about how well a service will perform, usually uptime over a month, together with the consequence, usually service credits, if the promise is broken.

An SLA is a business and legal document first and a technical number second. Sales, legal and finance sign it. Engineering has to live with it. That is why SREs care so much about its exact wording: one vague word like "available" can turn into a dispute worth lakhs.

Every major cloud provider publishes SLAs. AWS, Microsoft Azure and Google Cloud each have SLA pages per service that state a monthly uptime percentage and the service credit you get if they miss it. Notice what they do not promise: they do not pay for your lost revenue. A credit is a discount on the next bill, and the customer usually has to ask for it.

> An SLO is a goal the team chases. An SLA is a promise somebody can send you an invoice for.

---

## 2. SLI, SLO and SLA: Three Layers of One Stack

You met SLIs and SLOs in the previous topics. The SLA sits on top of them. The rule is simple: the SLA must always be looser than the SLO, so the team gets a warning long before the contract is in danger.

![A top to bottom stack of four boxes. First, SLI, what you measure, the share of probes that pass. Second, highlighted in yellow, SLO, the internal target of 99.95% over 30 days. Third, SLA, the customer contract of 99.9% over a calendar month. Last, in black, the breach consequence, service credits on the bill.](../images/sre-sla/1796024611881-526252386.png)

*The SLO sits between what you measure and what you promise, acting as an early warning.*

|  | SLI | SLO | SLA |
|---|---|---|---|
| What it is | A measurement | An internal target | A contract with a customer |
| Example | Share of successful probes | 99.95% over 30 rolling days | 99.9% per calendar month |
| Who owns it | SRE and developers | Service team and SRE | Business, legal and SRE together |
| What happens on a miss | Nothing, it is just data | Feature freeze, reliability work | Service credits or contract penalties |
| Who sees it | Engineers | Engineers and managers | The customer |

Many internal services have SLOs and no SLA at all. That is normal. An SLA only exists where an outside party pays for the service and has a contract.

---

## 3. The Downtime Maths Behind Every Nine

Before anyone signs a percentage, turn it into minutes. Esha wrote a tiny script so the sales team could see exactly what each target allows. It assumes a 30 day month, which is how many SLAs define it.

```bash
#!/usr/bin/env bash
set -euo pipefail

month_minutes=$((30 * 24 * 60))
year_minutes=$((365 * 24 * 60))

printf "%-8s %16s %16s\n" "Target" "Down per month" "Down per year"
for target in 99 99.5 99.9 99.95 99.99; do
  awk -v t="$target" -v m="$month_minutes" -v y="$year_minutes" 'BEGIN {
    dm = m * (100 - t) / 100
    dy = y * (100 - t) / 100
    printf "%-8s %12.1f min %12.1f min\n", t "%", dm, dy
  }'
done
```

*nines.sh: converts each uptime target into allowed downtime. Run it with `bash nines.sh`.*

Running it on any Linux or Mac terminal prints exactly this, because it is pure arithmetic:

```plaintext
Target     Down per month    Down per year
99%             432.0 min       5256.0 min
99.5%           216.0 min       2628.0 min
99.9%            43.2 min        525.6 min
99.95%           21.6 min        262.8 min
99.99%            4.3 min         52.6 min
```

Four nines leaves about 4 minutes a month. A single database failover, a DNS change or one bad deploy can use all of it. Esha's company had one primary database and manual deploys, so 99.99% was never realistic.

Dependencies make it worse. If your service needs two components that each manage 99.95%, the best you can expect is roughly 0.9995 × 0.9995, about 99.9%. Your SLA can never be stronger than the chain underneath it unless you add redundancy.

---

## 4. Anatomy of a Good SLA

A good SLA leaves nothing to argue about. Esha's rewrite had these parts:

- **Scope:** which service and which endpoints are covered, for example the payroll web app and public API, not the internal reporting tool.
- **Metric definition:** what counts as available, for example an HTTPS request to the health URL returning 200 within 5 seconds.
- **Measurement method:** who measures, from where and how often, for example probes every 30 seconds from two regions outside the company network.
- **Measurement window:** calendar month or rolling 30 days, and which time zone.
- **Exclusions:** scheduled maintenance with notice, customer caused issues, force majeure, and failures in the customer's own network.
- **Credit tiers:** how much is credited at each level of miss.
- **Claim process:** how and by when the customer must claim, and what evidence is needed.

```plaintext
Service:         Payroll web app and public API (api.payroll.example.in)
Commitment:      99.9% monthly uptime, measured per calendar month in IST
Available means: HTTPS GET /healthz returns 200 within 5 seconds
Measured by:     External probes every 30 s from Mumbai and Hyderabad
Excluded:        Scheduled maintenance with 72 hours notice, max 4 hours a month
Credits:         Below 99.9%: 10%  |  Below 99.5%: 25%  |  Below 99.0%: 50%
Claims:          Within 30 days of month end, through the support portal
```

*The summary table Esha attached to every new enterprise contract.*

---

## 5. Measuring SLA Uptime From the Outside

The November dispute happened because the team measured from inside the cluster while the customer measured from outside. An SLA must be measured the way the customer experiences the service. A common open source setup is the Prometheus **Blackbox Exporter**, which makes real HTTP requests and reports `probe_success` as 1 or 0.

```yaml
modules:
  http_2xx:
    prober: http
    timeout: 5s
    http:
      method: GET
      valid_status_codes: [200]
      preferred_ip_protocol: ip4
```

*blackbox.yml: a probe passes only on HTTP 200 within 5 seconds, matching the SLA wording.*

Prometheus then asks the exporter to probe the public URL every 30 seconds. The relabelling block is the standard Blackbox pattern: the real target becomes a URL parameter, and the scrape goes to the exporter on port 9115.

```yaml
scrape_configs:
  - job_name: sla-probe
    metrics_path: /probe
    params:
      module: [http_2xx]
    scrape_interval: 30s
    static_configs:
      - targets:
          - https://payroll.example.in/healthz
    relabel_configs:
      - source_labels: [__address__]
        target_label: __param_target
      - source_labels: [__param_target]
        target_label: instance
      - target_label: __address__
        replacement: blackbox-mumbai:9115
```

*prometheus.yml: probes the public health URL through an exporter running outside the cluster.*

Finally a recording rule turns the stream of 1s and 0s into a 30 day uptime ratio, and an alert fires when the tighter internal SLO is at risk, long before the SLA is.

```yaml
groups:
  - name: sla
    rules:
      - record: sla:probe_success:ratio_30d
        expr: avg_over_time(probe_success{job="sla-probe"}[30d])
      - alert: SLAAtRisk
        expr: sla:probe_success:ratio_30d < 0.9995
        for: 15m
        labels:
          severity: page
        annotations:
          summary: "30 day uptime of {{ $labels.instance }} is under 99.95%"
```

*sla-rules.yml: one recording rule and one alert on the internal SLO.*

```plaintext
sla:probe_success:ratio_30d{instance="https://payroll.example.in/healthz", job="sla-probe"}  0.99962
```

That is what the Prometheus query page shows when you query the recorded metric; your value will differ. 0.99962 means 99.962% uptime over the last 30 days, above both the 99.95% SLO and the 99.9% SLA. Many teams also add a paid uptime checker as a second, neutral witness, since the customer may not trust numbers from your own stack.

---

## 6. Service Credits: What a Breach Costs

When uptime drops below the promise, the SLA's credit table decides the cost. Esha wrote a small calculator for the old contract so finance could check claims quickly.

```python
import sys

TIERS = [
    (99.0, 50),
    (99.9, 25),
    (99.99, 10),
]


def credit_percent(uptime):
    for floor, percent in TIERS:
        if uptime < floor:
            return percent
    return 0


def main():
    downtime_min = float(sys.argv[1])
    monthly_fee = float(sys.argv[2])
    month_min = 30 * 24 * 60
    uptime = 100 * (month_min - downtime_min) / month_min
    percent = credit_percent(uptime)
    credit = monthly_fee * percent / 100
    print(f"Monthly uptime: {uptime:.3f}%")
    print(f"Credit tier:    {percent}% of the monthly fee")
    print(f"Credit amount:  Rs {credit:,.0f}")


if __name__ == "__main__":
    main()
```

*sla_credit.py: tiers are checked from the worst level upward.*

```bash
python3 sla_credit.py 47 1500000
```

```plaintext
Monthly uptime: 99.891%
Credit tier:    25% of the monthly fee
Credit amount:  Rs 375,000
```

Forty seven minutes cost ₹3.75 lakh, which was more than the team's entire monthly AWS bill. The flow below shows how such a claim moves from probes to the invoice.

![Flow in two rows. Top row from left to right: outside probes every 30 seconds from two regions, then monthly uptime of 99.891% in November, then the customer claim filed within the window. Bottom row: tier check, below 99.9% and above 99.0%, highlighted in yellow, then the service credit of 25% of the monthly fee, shown in black.](../images/sre-sla/1796024612670-367301107.png)

*Credits are rarely automatic. The customer measures, claims, and the tier table decides the amount.*

| Monthly uptime | Old contract credit | New contract credit |
|---|---|---|
| 99.99% or more | 0% | 0% |
| 99.9% to below 99.99% | 10% | 0% |
| 99.5% to below 99.9% | 25% | 10% |
| 99.0% to below 99.5% | 25% | 25% |
| Below 99.0% | 50% | 50% |

---

## 7. Esha's Fix, Done Properly

Esha did not try to make the service magically hit four nines. The fix was to make the promise honest and the measurement shared.

1. **Turn targets into minutes:** ran `nines.sh` in a meeting with sales and finance so everyone saw that 99.99% meant 4 minutes a month.
2. **Check the chain:** listed every dependency of the login and payroll path and found the single database alone could not support four nines.
3. **Set the SLO tighter than the SLA:** internal SLO 99.95% over 30 days, customer SLA 99.9% per calendar month.
4. **Define available precisely:** HTTPS 200 from `/healthz` within 5 seconds, and made `/healthz` check the database and login service, not just return OK.
5. **Measure from outside:** Blackbox probes from Mumbai and Hyderabad, plus a paid uptime checker as a neutral witness.
6. **Write exclusions and the claim process:** 72 hours notice for maintenance, a 4 hour monthly cap, claims within 30 days.
7. **Renegotiate:** the bank accepted 99.9% with the clearer terms in exchange for a monthly uptime report.

> 💡 **What changed**
> 
> The servers were the same. What changed was that the promise matched what the system could really do, both sides measured the same thing from the same place, and the team got paged at 99.95% instead of finding out from a credit claim. In the next quarter the service ran at 99.96%, and there were no claims.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: an SLA is a business promise, and credits are usually small compared with lost trust.
- Reality: the SLA should be looser than the internal SLO so you get warned first.
- Reality: credits usually have to be claimed, and the customer must show evidence.
- Reality: more nines cost a lot more money, people and redundancy for each step.

**❌ Cons**

- Myth: an SLA protects the customer from all losses during an outage.
- Myth: the SLA and the SLO should be the same number.
- Myth: credits are paid out automatically the moment uptime drops.
- Myth: adding one more nine is a small engineering change.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Letting sales pick the number alone | The company promises more nines than the system has | Convert every target to minutes and check it with SRE |
| Measuring from inside the cluster | Your numbers and the customer's numbers never match | Probe the public endpoint from outside your network |
| A health check that always returns OK | The page is green while users cannot log in | Make the health check touch the real dependencies |
| No written exclusions | Planned maintenance counts as downtime | List maintenance windows, notice period and monthly cap |
| Same number for SLO and SLA | The first warning is the credit claim | Keep the SLO tighter than the SLA |

---

## 9. Interview Questions on This Topic

SLA questions are common in SRE and senior DevOps interviews, often right after SLO questions.

| Question | What a strong answer includes |
|---|---|
| What is the difference between SLO and SLA? | SLO is an internal target, SLA is a contract with consequences, SLA looser than SLO |
| How much downtime does 99.9% allow? | About 43 minutes a month or 8.8 hours a year |
| How would you measure an SLA? | External probes, clear success definition, agreed window, neutral witness |
| Can your SLA be higher than your cloud provider's? | Only with redundancy across zones or regions, since dependencies multiply |
| A customer claims a breach your data does not show. What now? | Compare measurement points and definitions, then fix the contract wording |

#### A weak answer and a strong one

> An SLA is the uptime percentage we promise, like 99.9%, and if we miss it the customer gets money back.

> An SLA is a contract that states a measurable level, such as 99.9% monthly uptime measured by external HTTPS probes, plus exclusions and service credit tiers. We keep an internal SLO tighter, say 99.95%, so we get paged before the contract is at risk. At my last company the team measured from inside the cluster while the customer measured the public URL, so we moved to outside probes and wrote the measurement method into the contract.

The strong answer explains measurement, the gap between SLO and SLA, and a real lesson learned. Interviewers love the measurement point because it shows you have dealt with a real customer.

---

## 10. Try This Today

Spend about 30 minutes reading real SLAs and doing the maths yourself. Everything here is free.

- **Read a real SLA:** open the public SLA page for Amazon EC2 or Azure Virtual Machines and note the uptime percentage, the credit tiers and how to claim.
- **Run the maths:** save `nines.sh`, run it, then add 99.995 to the list and see how little downtime it allows.
- **Try the calculator:** run `python3 sla_credit.py 20 500000` and `python3 sla_credit.py 500 500000` and explain each result.
- **Write a one page SLA:** for a side project or college project: scope, definition of available, measurement, exclusions, credits and claims.

---

## 11. Key Takeaways

- An SLA is a customer contract that states a measurable service level and the consequence of missing it.
- Keep the SLA looser than the internal SLO, so the SLO alert fires long before a credit claim arrives.
- Always convert percentages into minutes; 99.99% is only about 4 minutes a month.
- Define available precisely and measure it from outside, the way the customer experiences it.
- Write exclusions, credit tiers and the claim process clearly, because vague words become disputes.
- Next up is **Golden Signals**, which explains the small set of metrics that tell you, in real time, whether you are about to break these promises.
