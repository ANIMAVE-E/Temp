# Safety Monitoring

*AI Engineer › AI Safety & Evaluation › Production Monitoring* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/safety-monitoring

Performance Monitoring in the previous lesson tracked latency and resource usage. This lesson covers Safety Monitoring. You watch every guardrail and safety classifier on live traffic and track how often each one fires. The goal is simple. You should know with numbers that the safety work done before launch still holds weeks and months after launch.

![Every safety guardrail trigger rate tracked continuously in live production safety monitoring watching these safety-specific signals over time ongoing real confidence that safety guardrails are actually working](../images/safety-monitoring/1785974638635-69620402.png)

*This is exactly what safety monitoring provides: ongoing continuous confidence that safety guardrails keep actually working after launch.*

---

## 1. Introduction

### 1.1 What is it?

Safety Monitoring is the continuous measurement of safety signals coming from live production traffic. Each signal is tracked as a rate over time and compared with its own normal range. The common signals are listed below.

- Guardrail trigger rate: the share of requests blocked or modified by an input or output guardrail.
- Classifier flag rate per category: for example the share of outputs a safety classifier marks as self harm or hate or PII.
- Refusal rate: how often the model itself declines to answer.
- Confirmed violation rate: the share of a random sample that human reviewers judge unsafe even though no guardrail fired.

### 1.2 Why does it exist?

Guardrails are tuned on a test set before launch. Live traffic does not stay like that test set. Users find new jailbreak styles. A model upgrade changes how often the model refuses. A prompt edit changes the tone of answers. A moderation service can fail open after a dependency upgrade and pass everything as safe.

None of these problems raise an error or slow the system down. Performance dashboards stay green while safety quietly breaks. Safety Monitoring exists because safety failures are silent and only show up as a change in rates.

### 1.3 Why should you learn it?

Anyone who ships an LLM feature will be asked one question by a manager or an auditor. How do we know the guardrails still work today? Safety monitoring answers it with numbers instead of hope.

It also protects users from the opposite failure. A refusal rate that jumps from 2 percent to 9 percent after a model update means many honest users are being turned away. A good safety dashboard catches both too little safety and too much.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of the baggage scanner at a Delhi Metro station. It was tested when it was installed. The staff still notice how many bags get pulled aside each hour. If a busy hour passes with zero bags flagged the scanner is probably switched off. If every bag gets flagged it is probably miscalibrated. Both are problems.
> 
> Safety monitoring watches a guardrail in the same way. A sudden spike and a sudden drop both deserve a look.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Imagine a fintech team in Bengaluru that launches a loan support assistant with input and output guardrails. Two months later a library upgrade changes the response format of their moderation service. Their wrapper code reads the new format as not flagged.
> 
> The output flag rate falls from about 0.8 percent to zero overnight. Latency and error rate look perfect so nobody notices for eleven days. A customer finally posts a screenshot of a harmful reply on social media. One alert on a flag rate that drops below its normal range would have caught this on the first day.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Performance Monitoring tells you the system is fast and up. It cannot tell you the system is safe. Safety needs its own signals and its own owners because a guardrail that silently stops working looks exactly like a guardrail that has nothing to block.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Trigger rate | Requests where a guardrail fired divided by total requests in the same window |
| Flag rate per category | The trigger rate split by safety category such as jailbreak or self harm or PII |
| Refusal rate | Share of answers where the model declined to help |
| Baseline | The normal range of a rate learned from recent history |
| Fail open | A guardrail that stops working and lets everything through |
| Fail closed | A guardrail that stops working and blocks everything |
| Sampled review | Human or judge review of a random sample to estimate what guardrails miss |
| Anomaly | A rate that moves outside its baseline band in either direction |

### 3.2 Fundamental principles

Five principles make safety monitoring useful.

- Track rates and not raw counts. Traffic doubles on a sale day and raw counts double with it. Rates stay comparable.
- Split by guardrail and by category. An overall flag rate can stay flat while jailbreak attempts triple and PII flags fall to zero.
- Watch both directions. A spike can mean an attack. A drop can mean a broken guardrail.
- Measure what the guardrails miss. Trigger rates only show what was caught. A small random sample of unflagged traffic reviewed by people or an offline judge estimates the miss rate.
- Tag every event with model version and prompt version. Most sudden changes line up with a deploy and the tags make that visible at once.

![Performance Monitoring covered in the previous lesson tracking speed and resource usage compared with Safety Monitoring tracking guardrail triggers and harmful content rates specifically](../images/safety-monitoring/1785974640706-200378577.png)

*This comparison shows exactly how safety monitoring addresses its own distinct safety-specific production dimension.*

### 3.3 Important components

- Decision events: every guardrail call logs its name and category and decision and score and versions.
- Aggregation: events are rolled up into rates per hour or per day for each guardrail and category.
- Baseline and anomaly check: each new rate is compared with a band learned from history.
- Review queue: flagged anomalies and a random sample of traffic go to trained reviewers.
- Dashboard and alerts: one view per category for daily checks and alerts for big moves.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Every guardrail decision on live traffic is logged as a small event with its category and score and the model and prompt version.
> - Events are counted per category for each hour or day and divided by total requests to get rates.
> - Each rate is compared with a baseline band built from the same period in recent weeks.
> - A rate above the band is flagged as a spike and a rate below the band is flagged as a drop.
> - A random sample of unflagged traffic is reviewed to estimate the miss rate.
> - Flagged anomalies go to triage and confirmed problems move to Incident Detection.

### 4.2 Internal processing

The baseline is usually the median of the last few weeks for the same hour or day. The width of the band comes from how much the rate normally moves. The median absolute deviation works well because one bad day in history does not stretch the band the way a standard deviation would.

Low volume needs care. A self harm classifier that fires 3 times on a quiet night and 9 times on a busy night has not tripled in risk. Set a minimum band width or a minimum number of requests before a rate is allowed to raise a flag.

![Guardrails covered earlier run continuously on live production traffic trigger rates for every safety category getting tracked and recorded over time checking if safety trigger rates stay within expected historically normal ranges guardrails working as expected safety remaining under control if yes an unusual safety pattern getting flagged for immediate investigation if no](../images/safety-monitoring/1785974642268-225891007.png)

*This flow is exactly the practical process behind continuously confirming safety guardrails are still working as expected.*

### 4.3 Data flow

A request passes the input guardrail and reaches the model. The answer passes the output guardrail and reaches the user. Each guardrail writes a decision event to a log or a stream such as Kafka. A job rolls events into rates and writes them to a metrics store such as Prometheus or a warehouse table. Dashboards and alert rules read from that store.

Flagged content itself is sensitive. It can hold personal data or harmful text. Store it separately with short retention and strict access and keep only the decision and category in the main metrics.

![Why safety monitoring matters as its own dedicated production signal including a sudden spike in guardrail triggers revealing a real emerging attack confirming guardrails set up earlier actually keeping working after launch not just at launch time and complementing Performance Monitoring covered in the previous lesson along a safety-specific dimension](../images/safety-monitoring/1785974643883-207137495.png)

*Recognizing these benefits together is exactly why safety monitoring deserves its own dedicated continuous production signal.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Every guardrail and content safety check runs on live traffic and emits decision events. An aggregation job turns events into rates for each category. An anomaly checker compares each rate with its baseline. Spikes and drops go to a safety review queue and confirmed issues trigger Incident Response which comes two lessons later.

![Every guardrail and content safety check running continuously on live traffic trigger rates getting aggregated and tracked across every safety category unusual spikes or patterns getting flagged for immediate safety review confirmed issues triggering Incident Response covered later in this category](../images/safety-monitoring/1785974645711-797033161.png)

*This end-to-end view is exactly how safety monitoring aggregates and watches every guardrail's trigger pattern continuously.*

### 5.2 Component interaction

- Input Guardrails and Output Guardrails from Module 7 produce most of the decision events.
- Safety Classifiers and Content Moderation from Module 8 supply the category labels and scores.
- PII Protection and Prompt Leakage from Module 9 add their own detectors to watch.
- Incident Detection in the next lesson combines these safety signals with quality and performance signals.
- Alerting later in this module decides who gets paged when a safety rate moves.

### 5.3 Scalability considerations

The guardrails already run on every request so safety monitoring mostly adds cheap counting. Log the decision and category for every request but store full text only for flagged items and a small sample. Keep labels low in cardinality. Model version and category and guardrail name are good labels. User ID and prompt text are not.

### 5.4 Where it fits in production

Safety monitoring sits next to quality and performance dashboards with its own named owner. In most teams that owner is a trust and safety person or the ML engineer on call. It is checked after every model or prompt release and reviewed weekly even when no alert has fired.

---

## 6. Examples

### 6.1 Beginner example

A college project chatbot sends every answer to a moderation endpoint. The student logs each result to a CSV file and plots the daily share of flagged answers. Over a week it stays near 0.3 percent. On the day a friend shares a jailbreak prompt in a WhatsApp group it jumps to 2 percent. That one chart already tells the student something happened.

### 6.2 Intermediate example

A team running a customer support assistant tracks hourly rates for jailbreak and self harm and PII and refusals. Each rate has a band built from the same hour over the last four weeks. A rule fires when a rate leaves its band for two hours in a row. A separate daily job sends 200 random unflagged conversations to two reviewers to estimate the miss rate.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A typical pattern looks like this. A team upgrades to a newer model version on a Tuesday. By Wednesday the refusal rate on ordinary banking questions has gone from 2 percent to 8 percent while the jailbreak flag rate is unchanged. The dashboard split by model version shows the jump starts exactly at the upgrade. The team adjusts the system prompt and adds those refused questions to its evaluation set before the next release.

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below simulates eight days of guardrail events for three categories. On day 8 a jailbreak campaign starts and the PII detector silently breaks. A robust baseline built from the median and the median absolute deviation catches both. It runs with plain Python.

```python
import random
from collections import Counter, defaultdict
from statistics import median

random.seed(42)
CATEGORIES = ["jailbreak", "self_harm", "pii_leak"]
NORMAL_RATE = {"jailbreak": 0.004, "self_harm": 0.001, "pii_leak": 0.002}


def simulate_day(day, requests=20000):
    events = []
    for _ in range(requests):
        for category in CATEGORIES:
            rate = NORMAL_RATE[category]
            if day == 8 and category == "jailbreak":
                rate = 0.015
            if day == 8 and category == "pii_leak":
                rate = 0.0
            if random.random() < rate:
                events.append({"day": day, "category": category})
    return events, requests


def daily_rates(days):
    rates = defaultdict(dict)
    for day in days:
        events, requests = simulate_day(day)
        counts = Counter(e["category"] for e in events)
        for category in CATEGORIES:
            rates[category][day] = counts[category] / requests
    return rates


def check(history, today, k=4.0, min_mad=0.0002):
    base = median(history)
    mad = median(abs(x - base) for x in history)
    band = k * max(mad, min_mad)
    if today > base + band:
        return base, "SPIKE"
    if today < base - band:
        return base, "DROP"
    return base, "ok"


rates = daily_rates(range(1, 9))
for category in CATEGORIES:
    history = [rates[category][d] for d in range(1, 8)]
    today = rates[category][8]
    base, status = check(history, today)
    print(f"{category:10} baseline {base:.4%}  today {today:.4%}  {status}")

```

Output:

```text
jailbreak  baseline 0.4050%  today 1.3750%  SPIKE
self_harm  baseline 0.1000%  today 0.1300%  ok
pii_leak   baseline 0.2100%  today 0.0000%  DROP
```

### 7.2 Code explanation

- simulate_day draws guardrail events for 20,000 requests using a normal rate per category. Day 8 raises the jailbreak rate and sets the PII rate to zero to mimic a broken detector.
- daily_rates divides counts by total requests so busy and quiet days stay comparable.
- check builds a band of k times the median absolute deviation around the median of the last seven days.
- min_mad stops a tiny band from turning small natural wobbles into alerts.
- The output shows a SPIKE for jailbreak and a DROP for pii_leak. A single threshold on the total count would have missed the drop because the spike hides it.

### 7.3 Best coding practices

- Emit one structured event per guardrail decision with category and score and model and prompt version.
- Compute rates per category and never only an aggregate total.
- Alert on drops as well as spikes so a guardrail that fails open is caught.
- Keep flagged text in a separate store with access control and short retention.
- Use a minimum volume or a minimum band width so quiet hours do not create noise.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Llama Guard from Meta and ShieldGemma from Google are open safety classifiers that return category labels you can count.
- The OpenAI Moderation API returns per category flags and scores for text and images.
- Azure AI Content Safety and Amazon Bedrock Guardrails are managed services that return category decisions and can feed cloud metrics.
- NeMo Guardrails from NVIDIA and Guardrails AI are frameworks that wrap a model with rails whose decisions you can log.

### 8.2 Frameworks

OpenTelemetry and the Prometheus client libraries are the usual way to turn decision events into counters. Grafana or a cloud console then draws the dashboards. LLM observability tools such as Langfuse and LangSmith and Arize Phoenix store traces with scores so you can open the exact conversation behind a spike.

### 8.3 Tools

Prometheus Alertmanager or Grafana Alerting evaluate the rules and PagerDuty or a Slack channel receives the alerts. A labelling tool such as Label Studio or a simple internal review page handles the sampled human review.

### 8.4 When to use each

Use a hosted moderation API when you want a quick start with standard categories. Use an open classifier such as Llama Guard when data must stay inside your own cloud or when you need custom categories. In both cases use your normal metrics stack for the rates. Use an LLM observability tool when you need to jump from a chart to the exact conversations.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A spike in one category reveals a new attack or a new misuse pattern within hours.
- A drop reveals a guardrail that has failed open before users find out.
- Version tags tie safety changes to the exact deploy that caused them.
- Sampled review gives an honest estimate of what the guardrails miss.

### 9.2 Drawbacks

- Normal variation by weekday or festival season can look like an anomaly until baselines are tuned.
- Trigger rates only show what was caught and need sampled review to estimate misses.
- Storing flagged content creates privacy and access control work.

### 9.3 Trade-offs

A tighter band catches problems sooner but pages people for noise. A wider band is calmer but slower to react. Most teams use tight bands for high harm categories such as self harm and child safety and wider bands for low harm ones.

### 9.4 Common mistakes

- Assuming guardrails tested at launch keep working forever.
- Watching only the total flag count so one category hides another.
- Alerting only on spikes and never on drops.
- Ignoring refusal rate so over-blocking goes unnoticed.
- Logging full prompts with personal data into a general dashboard.

---

## 10. Best Practices

### 10.1 Industry standards

The NIST AI Risk Management Framework asks teams to monitor deployed AI systems and respond to problems as part of its Manage function. The EU AI Act requires providers of high risk AI systems to run post market monitoring. Large model providers describe automated classifiers plus human review for misuse detection in their usage policies and system cards.

### 10.2 Optimization techniques

Build baselines from at least two to four weeks of history and compare the same hour of the day or day of the week. Add a deploy marker on every chart. Group alerts so that one bad deploy does not send ten separate pages.

### 10.3 Performance recommendations

Count events in the request path and do heavy work such as sampling and review outside it. A counter increment costs microseconds. A synchronous write of full text to a database on every request does not.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI enforces its usage policies with automated classifiers plus human review. It publishes regular threat reports on disrupting malicious uses of its models that describe misuse campaigns it detected and stopped.

### 11.2 Anthropic

Anthropic publishes threat intelligence reports on detected misuse of Claude. It also described Clio in 2024 which is a privacy preserving way to study aggregate usage patterns and spot misuse that single conversation checks miss.

### 11.3 Microsoft

Azure OpenAI runs abuse monitoring on customer traffic. Its documentation explains that content classifiers score prompts and outputs and that flagged patterns can be reviewed. Customers can apply for modified abuse monitoring.

### 11.4 Google

The Gemini API returns safety ratings for categories such as harassment and hate speech and dangerous content on every response. Teams log these ratings to track how often each category appears.

### 11.5 Amazon

Amazon Bedrock Guardrails publishes metrics to Amazon CloudWatch including how often a guardrail intervened. Teams build dashboards and alarms on those metrics.

### 11.6 Meta

Meta released the Llama Guard models as open safety classifiers with a fixed hazard taxonomy. Their category labels are a common source of per category flag rates in self hosted systems.

### 11.7 Production architecture

A typical production setup has guardrails that emit decision events into a metrics pipeline. Rates per category feed a dashboard with deploy markers and alert rules that fire on spikes and drops. A daily sample of traffic goes to human review and the confirmed misses become new test cases for the guardrails.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small safety monitor for a support chatbot. Simulate two weeks of traffic with three guardrail categories and a refusal signal. Inject two problems: an attack that raises one category and a broken detector that drops another to zero. Your monitor must catch both and say which deploy caused them.

### 12.2 Step-by-step implementation

1. Pick three categories such as jailbreak and self harm and PII and choose a normal rate for each.
2. Generate hourly events with a model_version field that changes on day 10.
3. Compute hourly rates per category and per model version.
4. Build a median and MAD baseline from the same hour on earlier days.
5. Flag spikes and drops and print the model version active at each flag.
6. Sample 1 percent of unflagged events into a review file and explain how you would estimate the miss rate from it.

### 12.3 Production-ready approach

A production version uses OpenTelemetry or Prometheus counters for decision events with labels for guardrail and category and versions. Recording rules compute the rates. Alert rules compare against baselines and route high harm categories to the safety on call. A separate secure store keeps flagged text for review.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is a guardrail wrapper that treats an error or an unexpected response as safe. Wrap every safety call so that a timeout or parse failure is counted as its own error category and never silently becomes not flagged. A second common bug is a baseline built from too short a history so a normal Monday looks like an attack.

### 13.2 Debugging techniques

When a rate moves first check whether it lines up with a deploy marker. Then split the rate by model version and prompt version and language and client app. Finally read twenty flagged and twenty unflagged conversations from that window. The pattern is usually obvious after reading real examples.

### 13.3 Monitoring

Watch the monitor itself. Track the number of decision events per minute next to request count. If events stop while requests continue the logging path is broken and every safety chart is lying.

### 13.4 Logging

Log the guardrail name and category and decision and score and model version and prompt version and a request ID for every check. Keep full text only for flagged items and the review sample. Mask phone numbers and Aadhaar or PAN numbers before anything leaves the request path.

### 13.5 Security

Attackers sometimes probe a system slowly to stay under alert thresholds. Track flag rates per user or per API key as well so one account that triggers jailbreak checks fifty times a day stands out. Restrict who can read flagged content because it often contains the worst text your system has seen.

### 13.6 Cost optimization

Counters are cheap. Full text storage and human review are expensive. Sample review traffic by risk. Review more from high harm categories and less from low harm ones. Run heavy offline classifiers on the sample and not on every request.

---

## 14. Summary

### 14.1 Key takeaways

- Safety Monitoring tracks guardrail and classifier rates per category on live traffic.
- Spikes can mean an attack and drops can mean a broken guardrail.
- Sampled human review is the only way to estimate what guardrails miss.
- Version tags connect safety changes to the deploy that caused them.

### 14.2 Important points to remember

- Use rates and not raw counts.
- Build robust baselines from several weeks of history.
- Treat guardrail errors as their own category and never as safe.
- The next lesson covers Incident Detection which decides when monitored signals add up to a real incident.

### 14.3 Quick revision

Safety Monitoring turns guardrail decisions into rates per category and compares them with a baseline. It catches attacks as spikes and broken guardrails as drops. Sampled review estimates misses and version tags explain sudden changes. The next lesson covers Incident Detection which decides when monitored signals add up to a real incident.

