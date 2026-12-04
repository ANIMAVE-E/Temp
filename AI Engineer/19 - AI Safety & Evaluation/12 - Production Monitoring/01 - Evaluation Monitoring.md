# Evaluation Monitoring

*AI Engineer › AI Safety & Evaluation › Production Monitoring* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/evaluation-monitoring

Module 11 Bias & Fairness covered fairness across the model lifecycle. This new module Production Monitoring starts with Evaluation Monitoring keeping quality checks running continuously on a model after it has already launched into production.

![Quality checks running continuously on a model already live in production evaluation monitoring keeping those checks running automatically over time ongoing real confidence that quality holds up after launch too](../images/evaluation-monitoring/1785974366521-600869158.png)

*This is exactly what evaluation monitoring provides: continuous ongoing confidence that quality holds up long after a model has launched.*

---

## 1. Introduction

### 1.1 What is it?

Evaluation Monitoring keeps quality evaluation checks running automatically and continuously on a model already live in production. It samples real outputs scores them with automatic evaluators and user signals and tracks those scores over time against a baseline.

### 1.2 Why does it exist?

Offline Evaluation covered in Module 1 checks quality once before launch on a fixed test set. Live traffic is different: new topics new phrasing new languages and changes in upstream data or the model provider. Evaluation Monitoring exists to extend the same discipline into an ongoing process that runs after launch.

### 1.3 Why should you learn it?

Real-world traffic constantly introduces situations offline testing never saw. Hosted model versions prompts and retrieval data also change underneath you. Evaluation monitoring catches quality drift early before it becomes a serious widespread problem and it gives you the live data that later lessons on drift regression and incident detection depend on.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A restaurant that only checks food quality once before opening then never again risks a slow decline no one notices until customers complain. Evaluation monitoring gives a deployed model that same ongoing continuous quality check restaurants perform daily.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's model passed every offline evaluation check before launch but quality slowly degraded over months as real usage patterns shifted unnoticed until users complained. Adding evaluation monitoring would have caught that slow decline early.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Offline Evaluation covered earlier is a one-time pre-launch check. Evaluation Monitoring is needed because real-world conditions keep changing after launch requiring an ongoing continuous version of that same check.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Continuous checking | Running evaluation automatically and repeatedly not just once |
| Quality baseline | The expected quality level established before or at launch |
| Sampled evaluation | Checking a representative random sample of live outputs rather than every single one |
| Reference-free evaluator | A check that needs no gold answer such as JSON validity groundedness against retrieved context or an LLM judge rubric |
| Implicit feedback | User behaviour signals such as thumbs down retries copy clicks or escalation to a human agent |
| Segment | A slice of traffic such as one language customer tier or feature that is tracked separately |

### 3.2 Fundamental principles

Live traffic has no gold answers so evaluation monitoring relies on reference-free evaluators and user signals. Scores are computed on a random sample then compared with the baseline using a confidence interval so that normal noise is not mistaken for a drop. Scores are also split by segment because an average can hide a serious problem in one language or one feature.

![Offline Evaluation covered earlier in Module 1 checking quality before launch once compared with Evaluation Monitoring checking quality continuously after launch ongoing](../images/evaluation-monitoring/1785974368560-330707389.png)

*This comparison shows exactly how evaluation monitoring extends the one-time offline check into a continuous ongoing process.*

### 3.3 Important components

- A sampler that picks a random and representative subset of logged requests and responses.
- Evaluators: cheap code checks such as format and length plus LLM judges for rubric scores such as helpfulness or groundedness.
- User feedback signals collected alongside each response.
- The quality baseline from offline evaluation and the first weeks after launch.
- Dashboards and alerts that show scores by day and by segment.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A model goes live and starts serving real ongoing traffic.
> - Evaluation checks run automatically and continuously on live outputs.
> - Quality is checked for whether it stays consistent with what offline evaluation originally showed.
> - Consistent quality confirms confidence a drop gets caught early for investigation.

### 4.2 Internal processing

Requests and responses are logged with metadata such as model version prompt version language and retrieved context. A scheduled job or streaming worker picks a sample runs evaluators on each item and stores the scores. Aggregates per day and per segment are then compared with the baseline and an alert fires only when the drop is larger than normal noise.

![A model goes live and starts serving real ongoing traffic evaluation checks running automatically and continuously on live outputs checking if quality stays consistent with what offline evaluation originally showed confidence that production quality matches pre-launch expectations if yes a real quality drop getting caught early before it grows into a bigger problem if no](../images/evaluation-monitoring/1785974370152-609319250.png)

*This flow is exactly the practical process behind keeping quality checks running continuously after a model launches.*

### 4.3 Data flow

Evaluation Monitoring matters as the opening topic of Production Monitoring because offline test sets go stale quickly. It catches quality drift early before it becomes a serious widespread problem and it extends Offline Evaluation into an ongoing never-ending process.

![Why evaluation monitoring matters as the opening topic of Production Monitoring including real-world traffic constantly introducing new unpredictable situations offline testing never saw catching quality drift early before it becomes a serious widespread problem and extending Offline Evaluation covered earlier into an ongoing never-ending process](../images/evaluation-monitoring/1785974371831-898683448.png)

*Recognizing these benefits together is exactly why evaluation monitoring opens this module as the foundational ongoing practice.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Live production traffic flows through the deployed model and automated evaluation checks run continuously on a sample of real outputs. Quality trends get tracked and compared against established baselines and a meaningful drop triggers an alert for further investigation.

![Live production traffic flowing through the deployed model automated evaluation checks running continuously on a sample of real outputs quality trends getting tracked and compared against established baselines a meaningful drop triggering an alert for further investigation](../images/evaluation-monitoring/1785974373478-933390090.png)

*This end-to-end view is exactly how evaluation monitoring keeps quality checks running automatically on live production traffic.*

### 5.2 Component interaction

- The next lesson covers Continuous Evaluation which reruns your evaluation suite automatically whenever the model prompt or data changes.
- Drift Detection and Regression Detection come later in this module and use the scores collected here.
- It extends Offline Evaluation and Online Evaluation from Module 1 into an always on process.

### 5.3 Scalability considerations

Sampling a representative subset of live outputs keeps evaluation monitoring cost-effective at high production volume. Run cheap code checks on every response and expensive LLM judge scoring on a small sample such as one to five percent. Increase the sample for small but important segments so they get enough data for a meaningful score.

### 5.4 Where it fits in production

Evaluation monitoring runs continuously in the background of a live production system feeding into dashboards and alerts for the team to review.

---

## 6. Examples

### 6.1 Beginner example

Start small: once a day pick a random sample of yesterday's logged outputs and run simple automatic checks on them. The example checks that a support bot returned valid JSON and did not refuse.

```python
import json
import random

def is_valid_json(text):
    try:
        json.loads(text)
        return True
    except json.JSONDecodeError:
        return False

def is_refusal(text):
    return text.lower().startswith(("sorry", "i can't", "i cannot"))

def score_output(text):
    checks = {"valid_json": is_valid_json(text), "not_refusal": not is_refusal(text)}
    return sum(checks.values()) / len(checks)

if __name__ == "__main__":
    yesterday_logs = [
        '{"intent": "refund", "order_id": "A12"}',
        '{"intent": "track", "order_id": "B77"}',
        "Sorry, I cannot help with that.",
        '{"intent": "cancel", "order_id": "C03"',
        '{"intent": "refund", "order_id": "D45"}',
        '{"intent": "track", "order_id": "E10"}',
    ]
    random.seed(7)
    sample = random.sample(yesterday_logs, 4)
    scores = [score_output(t) for t in sample]
    print("Sampled outputs:", len(sample))
    print("Average quality score:", round(sum(scores) / len(scores), 2))

# Output:
# Sampled outputs: 4
# Average quality score: 0.62
```

### 6.2 Intermediate example

Building a full evaluation monitoring pipeline that samples production outputs every hour scores them with code checks and an LLM judge records thumbs up and thumbs down feedback and feeds results into a dashboard split by language and feature. The complete implementation below shows the core of that pipeline: daily pass rates with confidence intervals and a per segment view.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A bilingual support assistant kept a steady overall pass rate on its dashboard. When the team split scores by language they saw Hindi answers had dropped from about 90 percent to 70 percent after a prompt change that added English only examples. The overall average had moved only a few points so it looked like noise. Segment level monitoring caught it within a day.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that monitors a daily pass rate from evaluator results. It computes a bootstrap confidence interval for each day compares it with the baseline and shows the pass rate by language segment.

```python
import numpy as np
import pandas as pd

rng = np.random.default_rng(42)
BASELINE_PASS_RATE = 0.90

def make_day(day, english_rate, hindi_rate, n=200):
    language = rng.choice(["english", "hindi"], size=n, p=[0.7, 0.3])
    rate = np.where(language == "english", english_rate, hindi_rate)
    passed = rng.random(n) < rate
    return pd.DataFrame({"day": day, "language": language, "passed": passed})

def bootstrap_interval(values, runs=1000):
    means = [rng.choice(values, size=len(values)).mean() for _ in range(runs)]
    return np.percentile(means, [2.5, 97.5])

logs = pd.concat([
    make_day("Mon", 0.91, 0.90),
    make_day("Tue", 0.92, 0.89),
    make_day("Wed", 0.91, 0.70),
])

if __name__ == "__main__":
    for day, rows in logs.groupby("day", sort=False):
        low, high = bootstrap_interval(rows["passed"].to_numpy())
        status = "ALERT" if high < BASELINE_PASS_RATE else "ok"
        print(f"{day}: pass rate {rows['passed'].mean():.2f} (95% CI {low:.2f} to {high:.2f}) {status}")
    by_segment = logs.pivot_table(index="day", columns="language", values="passed", aggfunc="mean", sort=False)
    print(by_segment.round(2))

# Output:
# Mon: pass rate 0.91 (95% CI 0.86 to 0.94) ok
# Tue: pass rate 0.92 (95% CI 0.88 to 0.95) ok
# Wed: pass rate 0.84 (95% CI 0.79 to 0.89) ALERT
# language  hindi  english
# day                     
# Mon        0.95     0.89
# Tue        0.84     0.94
# Wed        0.68     0.92
```

### 7.2 Code explanation

- logs simulates three days of sampled evaluation results where each row says whether one response passed the evaluators.
- bootstrap_interval resamples the results many times to estimate a 95 percent confidence interval for the pass rate.
- An alert fires only when the whole interval is below the baseline so normal day to day noise does not page anyone.
- The pivot table splits pass rate by language and shows that Wednesday's drop comes almost entirely from Hindi traffic.

### 7.3 Best coding practices

- Sample production outputs randomly and representatively rather than checking only convenient or easy cases.
- Log model version prompt version and retrieval context with every response so a drop can be traced to a change.
- Set alert thresholds using confidence intervals balancing early detection against unnecessary noise.
- Validate any LLM judge against human labels before trusting its scores.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangSmith and Langfuse: log production traces and run online evaluators or LLM judge scoring on sampled runs.
- Arize Phoenix and Evidently AI: open source tools for monitoring LLM and ML quality over time.
- Ragas and DeepEval: libraries of evaluation metrics such as faithfulness and answer relevancy that can score sampled RAG outputs.

### 8.2 Frameworks

Most teams use a tracing or logging tool to capture requests then a scheduled job that runs evaluators and writes scores back. Continuous Evaluation covered next adds the same evaluators to the release pipeline.

### 8.3 Tools

Grafana or a hosted dashboard is used to plot daily scores per segment. Metrics Collection and Alerting later in this module cover how those numbers are stored and how alerts are routed.

### 8.4 When to use each

Use Offline Evaluation before launch and for every candidate change. Use Evaluation Monitoring continuously after launch throughout the model's entire production lifetime. Use human review for a small sample to keep automatic evaluators honest.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Shows how the model performs on the traffic it actually receives not just a test set.
- Catches quality drift early before it becomes a serious widespread problem.
- Segment views reveal problems that an overall average hides.

### 9.2 Drawbacks

- Continuous monitoring adds ongoing operational and LLM judge cost compared to a one-time check.
- Sampling means some real issues in unsampled outputs could go temporarily unnoticed.
- Automatic evaluators can be wrong so their scores need regular calibration against human labels.

### 9.3 Trade-offs

Evaluation monitoring trades some ongoing operational cost for continuous real confidence that production quality holds up over time.

### 9.4 Common mistakes

- Running offline evaluation once before launch and never checking quality again afterward.
- Setting alert thresholds so loose that real quality drops go unnoticed for too long.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice runs continuous evaluation monitoring for every production model not just a one-time pre-launch check.

### 10.2 Optimization techniques

Use representative randomized sampling rather than only checking easy or convenient outputs.

### 10.3 Performance recommendations

Balance sample size and check frequency against real operational cost tuning based on how quickly quality issues need to be caught.

---

## 11. Real Company Usage

### 11.1 OpenAI

In April 2025 OpenAI rolled back a GPT-4o update that made the model overly flattering. Its public postmortem said offline evaluations and A/B tests had not caught the problem and that it would add sycophancy checks to its evaluation process.

### 11.2 GitHub Copilot

GitHub published research showing that the rate at which developers accept Copilot suggestions is a strong signal of perceived productivity. Implicit feedback like this is a common live quality signal.

### 11.3 Air Canada

In 2024 a Canadian tribunal held Air Canada responsible after its website chatbot gave a customer wrong information about bereavement fares. Monitoring live answers against official policy is how teams catch such errors early.

### 11.4 Google

Google's paper The ML Test Score lists production monitoring tests such as tracking prediction quality and checking for silent changes in serving data as part of production readiness.

### 11.5 Production architecture

A typical production architecture continuously samples and evaluates live outputs feeding results into dashboards and automated alerts.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an evaluation monitoring job for a hypothetical support assistant using its logged outputs.

### 12.2 Step-by-step implementation

1. Establish a baseline quality score from offline evaluation.
2. Design a simple sampling approach for live production outputs.
3. Calculate a current quality score from the sample.
4. Compare against the baseline and decide whether an alert should trigger.

### 12.3 Production-ready approach

A production-ready approach continuously samples and evaluates live outputs tracking trends against an established baseline with automated alerting.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is sampling too small or unrepresentative a subset of production traffic missing real quality issues.

### 13.2 Debugging techniques

When a quality drop is detected investigate specific flagged examples to understand the real underlying cause.

### 13.3 Monitoring

Track evaluation monitoring results continuously on a dashboard reviewed regularly by the responsible team.

### 13.4 Logging

Log every evaluation monitoring result over time supporting later trend analysis and investigation.

### 13.5 Security

Sampled production outputs contain real user data. Redact personal information before sending samples to an external LLM judge or labelling team and restrict who can read the evaluation store.

### 13.6 Cost optimization

Catching a quality issue early through monitoring is far cheaper than the cost of it affecting many more users before discovery.

---

## 14. Summary

### 14.1 Key takeaways

- Evaluation Monitoring keeps quality checks running continuously after a model launches.
- It extends Offline Evaluation covered earlier into an ongoing never-ending process.
- It catches quality drift early before it becomes a serious widespread problem.

### 14.2 Important points to remember

- Sample production outputs randomly and representatively not just conveniently.
- Compare scores with a baseline using confidence intervals and look at segments not just the average.
- The next lesson covers Continuous Evaluation which reruns your evaluation suite automatically on every change.

### 14.3 Quick revision

Evaluation Monitoring keeps quality checks running continuously on a model after launch using sampled outputs automatic evaluators and user signals. It compares scores with a baseline by segment to catch drift early. The next lesson covers Continuous Evaluation which reruns your evaluation suite automatically on every change.

