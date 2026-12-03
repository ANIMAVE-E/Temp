# SLA

*Monitoring & Logging › Metrics & Monitoring*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-sla

Ahana led engineering at a B2B startup in Chennai that sold an identity and document verification API to lending fintechs and NBFCs. In January, the sales team closed the biggest deal in the company's history: a large NBFC paying ₹36 lakh a month. To win it, the contract promised "99.99% monthly uptime", with a 10% credit on the monthly fee for any miss. Nobody from engineering read the contract before it was signed.

In March, two things went wrong. The OCR vendor the API depended on had a 34 minute outage, and a database failover a week later took another 18 minutes. That was 52 minutes of downtime in a 31 day month, or 99.88% uptime. The customer's finance team sent a credit claim for ₹3.6 lakh, and their numbers were even worse, 71 minutes, because they were counting timeouts from their own office network. Two weeks of angry emails followed about whose numbers were right.

The CEO asked Ahana to make sure this never happened again. The problem was not just the outages. It was a promise that the system could never keep, written in a contract that did not say how anything would be measured. This lesson is about the Service Level Agreement, and how Ahana rewrote it properly.

![Map of this topic. A black header node reads SLA and points to six parts in two rows. First row: What an SLA is, a promise with penalties. SLI, SLO, SLA, how the three connect. Credits and terms, tiers, exclusions and claims. Second row: Composite SLAs, dependencies cap your promise. SLAs at work, Ahana's costly contract. Interview questions, what they really ask.](../images/monitoring-logging-sla/1796025858647-544283153.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an SLA Actually Is

> 💡 **In one line**
> 
> A Service Level Agreement (SLA) is a written contract between a provider and a customer that promises a level of service, defines exactly how it is measured, and states what the provider owes, usually service credits, if the promise is missed.

The SLA is a business and legal document first and a technical one second. Lawyers, sales and finance all have a say in it. But engineers must shape it, because only engineers know what the system can really deliver and how it can be measured.

You meet SLAs from both sides. As a customer, you rely on the SLAs of AWS, Azure, Google Cloud and SaaS vendors. Each cloud provider publishes an SLA page per service with monthly uptime targets and credit tiers, and the numbers often differ between a single instance and a setup spread across zones. As a provider, your own company may sign SLAs with its customers, like Ahana's did.

> An SLO is a promise to yourself. An SLA is a promise to someone who can send you a bill.

---

## 2. SLI, SLO and SLA Side by Side

These three terms are often mixed up in meetings. They build on each other in a fixed order.

|  | SLI | SLO | SLA |
|---|---|---|---|
| What it is | A measurement | An internal target | An external contract |
| Example | Share of requests not 5xx | 99.95% over 30 rolling days | 99.9% per calendar month or credits |
| Who owns it | Engineering | Engineering and product | Business, legal and engineering |
| If it is missed | Nothing by itself | Error budget policy kicks in | Credits, penalties or contract exit |
| Who sees it | Dashboards and alerts | The whole company | The customer |
| Typical strictness | Not a target | Tighter | Looser than the SLO |

![Top to bottom flow of how the three levels connect. First, the SLI, what we measure. It feeds the internal SLO of 99.95 percent, highlighted yellow, which gives an early warning with no penalty. That sits above the external SLA of 99.9 percent, in black, the contract with credits if missed. At the bottom is the customer, who claims a credit with evidence.](../images/monitoring-logging-sla/1796025859541-482375509.png)

*The SLO sits above the SLA so the team gets warned long before money is at stake.*

The key rule: **the SLO must be stricter than the SLA**. If they are equal, the first warning you get is also the moment you owe money. With a 99.95% SLO and a 99.9% SLA, a bad month shows up as a missed SLO and a frozen release train, while there is still margin before any credit is due.

---

## 3. What Goes Into an SLA

Ahana's old contract had one line about uptime. A proper SLA answers every question a lawyer or a finance team could ask in a dispute.

- **Scope:** which services, endpoints and regions are covered. Beta features are usually excluded.
- **Metric definition:** exactly what counts as "down", for example "a minute in which synthetic probes from two regions both fail, or more than 5% of requests return 5xx".
- **Measurement source:** whose data decides. Usually the provider's monitoring, with logs shared on request.
- **Window:** most SLAs use a calendar month, because invoices are monthly.
- **Exclusions:** scheduled maintenance announced in advance, customer caused problems such as exceeding rate limits, issues in the customer's own network, and force majeure.
- **Credits:** tiers of credit by how badly the target was missed, usually with a cap.
- **Claim process:** the customer must claim within a set period, often 30 days, with request IDs or timestamps.

> **Note**
> 
> Credits are usually the customer's main remedy, and most providers cap them. A credit of 10% rarely covers the customer's real losses. That is why serious customers care more about your track record and architecture than about the credit table.

---

## 4. Service Credits and How They Are Calculated

Here is the tiered credit table Ahana proposed in the new contract. The shape is typical; the exact numbers are always negotiated.

| Monthly uptime | Credit on that month's fee |
|---|---|
| 99.9% or higher | No credit |
| 99.0% to below 99.9% | 10% |
| 95.0% to below 99.0% | 25% |
| Below 95.0% | 50%, the maximum |

Monthly uptime is simply the minutes the service was up divided by the total minutes in the month. A small script makes the maths repeatable, so finance and engineering get the same answer every time.

```python
import sys

TIERS = [(99.9, 0), (99.0, 10), (95.0, 25)]
MAX_CREDIT = 50


def uptime_percent(days, downtime_minutes):
    total = days * 24 * 60
    return (total - downtime_minutes) / total * 100


def credit_percent(uptime):
    for floor, credit in TIERS:
        if uptime >= floor:
            return credit
    return MAX_CREDIT


days = int(sys.argv[1])
downtime = float(sys.argv[2])
fee = float(sys.argv[3])
uptime = uptime_percent(days, downtime)
credit = credit_percent(uptime)
print(f"Monthly uptime: {uptime:.3f}%")
print(f"Credit: {credit}% of fee = Rs {fee * credit / 100:,.0f}")
```

*sla_credit.py: arguments are days in the month, downtime minutes and the monthly fee in rupees.*

```bash
python3 sla_credit.py 31 52 3600000
```

Running it for Ahana's March numbers on any machine with Python 3 prints the following. Python groups digits in thousands, so 360,000 is ₹3.6 lakh.

```plaintext
Monthly uptime: 99.884%
Credit: 10% of fee = Rs 360,000
```

---

## 5. Composite SLAs: Your Promise Cannot Beat Your Dependencies

When a request has to pass through several components in series, and each can fail on its own, the best possible availability is roughly the product of their availabilities. This is the maths that sank Ahana's 99.99% promise.

![Diagram of a request passing through dependencies in series, in two rows. Top row: the customer request to verify a document, then our API at 99.95 percent on its own, then a managed database at 99.95 percent in its SLA. Bottom row: the OCR vendor at 99.9 percent in its SLA, shown in grey, leading to the best possible result in black, about 99.80 percent overall.](../images/monitoring-logging-sla/1796025860398-179829939.png)

*Every dependency in the path multiplies in. The chain can never be more available than its weakest links allow.*

```plaintext
0.9995 x 0.9995 x 0.999 = 0.998

Best possible availability: about 99.80%
Allowed downtime at 99.80% in 30 days: about 86 minutes
```

So even if every dependency met its own promise exactly, the API could be down about 86 minutes a month and still be "working as designed". A 99.99% SLA allows only about 4.3 minutes. The contract was broken on the day it was signed.

#### How to raise the ceiling

- **Redundancy:** two independent OCR vendors behind a fallback turn a 99.9% part into roughly 1 minus 0.001 squared, close to 99.9999%, if their failures really are independent.
- **Multi zone setups:** cloud providers usually offer a higher SLA for resources spread across availability zones than for a single instance.
- **Graceful degradation:** queue the request and answer later instead of failing, where the business allows it.

---

## 6. Measuring the SLA From Outside

Half of Ahana's dispute was about whose numbers were right. The fix is to measure the SLA the way the customer experiences it, from outside, and to write that method into the contract. Ahana used the Prometheus blackbox exporter, which listens on port 9115 by default, running in two cloud regions.

```yaml
modules:
  http_2xx:
    prober: http
    timeout: 5s
    http:
      method: GET
      valid_status_codes: [200]
      preferred_ip_protocol: ip4
      fail_if_body_not_matches_regexp:
        - '"status":"ok"'
```

*blackbox.yml: a probe succeeds only on HTTP 200 with a body that says the deep health check passed.*

The health endpoint here is a deep one: it checks the database and makes a tiny test call to the OCR vendor. A shallow endpoint would say "up" while real verifications fail. A central Prometheus scrapes both exporters:

```yaml
scrape_configs:
  - job_name: kyc-api-sla
    metrics_path: /probe
    scrape_interval: 30s
    params:
      module: [http_2xx]
    static_configs:
      - targets: ["https://api.example.in/v1/verify/health"]
        labels:
          region: mumbai
          exporter: "probe-mumbai.internal:9115"
      - targets: ["https://api.example.in/v1/verify/health"]
        labels:
          region: hyderabad
          exporter: "probe-hyderabad.internal:9115"
    relabel_configs:
      - source_labels: [__address__]
        target_label: __param_target
      - source_labels: [__param_target]
        target_label: instance
      - source_labels: [exporter]
        target_label: __address__
      - action: labeldrop
        regex: exporter
```

*Part of prometheus.yml. The relabel rules pass the API URL to the exporter as the target and send the scrape to the right exporter in each region.*

The contract defined a minute as down only if both regions failed, so one region's network blip does not count against the provider. The query takes the best result across regions for each minute and averages it over the month:

```plaintext
avg_over_time(
  (max by (instance) (probe_success{job="kyc-api-sla"}))[30d:1m]
)
```

*probe_success is 1 when a probe passes and 0 when it fails. max by (instance) keeps a minute up if either region succeeded. The [30d:1m] subquery samples that every minute for 30 days.*

For June, the result in the Prometheus UI was the following. Multiply by 100 for the uptime percentage; your numbers will differ.

```plaintext
{instance="https://api.example.in/v1/verify/health"}  0.99928
```

---

## 7. Ahana's New SLA, Step by Step

Ahana worked with the CEO, the sales head and a lawyer for three weeks. These were the steps.

1. **Do the dependency maths:** the composite ceiling was about 99.80%, so 99.99% was impossible.
2. **Raise the ceiling:** add a second OCR vendor with automatic fallback and move the database to a multi zone setup.
3. **Set the internal SLO first:** 99.95% over 30 rolling days, with burn rate alerts and an error budget policy.
4. **Set the SLA below it:** 99.9% per calendar month, with the tiered credits above and a 50% cap.
5. **Define measurement and exclusions:** probes from Mumbai and Hyderabad, both must fail, maintenance announced 72 hours ahead.
6. **Send a monthly SLA report** to the customer with uptime, incidents and any credit due, before they ask.

The NBFC accepted the new terms because the report and the architecture gave them more confidence than the old 99.99% ever had. In the next six months there were no SLA breaches. The worst month was June, with 31 minutes of downtime and 99.93% uptime. That missed the internal 99.95% SLO, which froze risky releases for a week, but it stayed above the 99.9% SLA, so no credit was owed and no angry emails were sent.

> 💡 **What changed**
> 
> The system got more reliable, but the bigger change was honesty. The promise now matched what the architecture could deliver, the SLO gave the team an early warning before money was at risk, and both sides measured the same way, so there was nothing to argue about.

---

## 8. Common Myths

**✅ Pros**

- Reality: the SLA should be looser than the SLO, so the team is warned before any penalty.
- Reality: credits are usually small and capped; reliability matters far more than the credit table.
- Reality: an SLA can never beat the combined availability of the dependencies in its path.
- Reality: many internal services need only an SLO; an SLA makes sense where there is a paying customer.

**❌ Cons**

- Myth: the SLA and the SLO should be the same number.
- Myth: a generous credit table protects the customer from outages.
- Myth: we can promise 99.99% if we just try hard enough.
- Myth: every service needs a formal SLA.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Sales signs an SLA without engineering | Promises the system cannot keep | Engineering reviews every SLA target before signing |
| No measurement method in the contract | Both sides argue over different numbers | Name the source, the probe regions and what counts as down |
| SLA equal to the SLO | The first warning is already a penalty | Keep the internal SLO stricter than the SLA |
| Ignoring dependency SLAs | The composite ceiling is below the promise | Multiply dependencies and add redundancy |
| Measuring with a shallow health check | Real failures are invisible in the report | Probe a deep endpoint that touches key dependencies |

---

## 10. Interview Questions on This Topic

SLA questions often come right after SLI and SLO questions, and they test whether you can connect engineering to business.

| Question | What a strong answer includes |
|---|---|
| What is an SLA? | An external contract with a target, a measurement method and consequences such as credits |
| SLA vs SLO? | SLO is internal and stricter; SLA is external, looser and has penalties |
| Why should the SLO be tighter? | It gives an early warning and margin before money is at stake |
| How do dependencies affect an SLA? | Availabilities in series multiply, so the chain caps your promise |
| How would you measure an SLA? | External synthetic probes on a deep endpoint, plus load balancer data, written into the contract |

#### A weak answer and a strong one

> An SLA is the uptime we guarantee, like 99.99%. If we go down we pay the customer.

> An SLA is a contract that promises a service level, defines how it is measured and what credits are owed if it is missed. It should sit below an internal SLO, for example SLA 99.9% and SLO 99.95%. Before signing one I multiply the availability of every dependency in the path. At my last job a 99.99% promise had a ceiling of about 99.80%, so we added an OCR fallback, measured from two regions with blackbox probes and moved to a 99.9% SLA with no breaches in six months.

The strong answer covers all parts of an SLA, shows the layering with the SLO, does the dependency maths and ends with a real outcome.

---

## 11. Try This Today

This exercise is free and takes about 30 minutes.

- **Read a real SLA:** open the public SLA page of a cloud service you use, such as Amazon EC2, Azure Virtual Machines or Google Compute Engine, and note the target, the credit tiers, the exclusions and the claim deadline.
- **Do the composite maths:** list the dependencies of one service you know, write down each one's SLA and multiply them to find your ceiling.
- **Run the credit script:** save sla_credit.py from section 4 and try different downtime minutes to see where each credit tier starts.
- **Write one SLA sentence:** include the metric, the window, the measurement source and one exclusion.

---

## 12. Key Takeaways

- An SLA is an external contract: a target, a measurement method, exclusions and credits when it is missed.
- SLI measures, SLO sets the internal goal, SLA makes the promise, and the SLO must be stricter than the SLA.
- Availabilities in series multiply, so dependencies set a hard ceiling on what you can promise.
- Measure SLAs from outside with deep synthetic probes and write the method into the contract.
- Credits are usually small and capped; an honest promise and a reliable system matter far more.
- Next up is **Golden Signals (Latency, Traffic, Errors, Saturation)**, which shows the four measurements to put at the top of every service dashboard and use for your SLIs.
