# Monitoring

*AI Engineer › Orchestration Frameworks › Reliability & Observability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/monitoring

The previous two lessons covered getting predictions out the door fast through batch and real-time serving. Monitoring covers what comes next: continuously watching that deployed system to make sure it stays healthy over time.

![A deployed model with its performance and health watched continuously catching issues early](../images/monitoring/1785842583025-654946802.png)

*This is exactly what monitoring a deployed model means: continuously watching its performance and health not just deploying and forgetting it.*

---

## 1. Introduction

### 1.1 What is it?

Monitoring is the ongoing practice of tracking a deployed model's system health input data and prediction quality to catch problems as early as possible.

Ordinary software monitoring asks whether the service is up and fast. Machine learning monitoring must also ask whether the answers are still good. A model can return a prediction in 5 milliseconds with status 200 every time and still be wrong for most users because the world changed after training. That silent failure is why ML needs extra layers of monitoring.

### 1.2 Why does it exist?

A model that worked well at deployment can silently degrade over time as data and conditions change. Monitoring exists to catch this degradation before it causes real harm.

### 1.3 Why should you learn it?

Monitoring is what separates a genuinely production-ready machine learning system from one that simply works until unnoticed it quietly stops.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A car's dashboard continuously displays speed fuel level and warning lights so problems get caught early rather than discovered only after a breakdown. Monitoring gives a deployed model this same kind of continuous early-warning dashboard.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants to know immediately if their fraud detection model starts missing more fraud than usual rather than discovering the problem weeks later through a spike in customer complaints. Monitoring is designed to catch exactly this kind of issue early.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without monitoring a silently degrading model could keep making increasingly poor predictions for a long time before anyone notices the problem.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| System health | Infrastructure signals like latency error rate throughput and uptime |
| Data health | Whether incoming input data still looks like the training data: missing values ranges and distributions |
| Model health | Whether prediction quality is holding steady over time |
| Prediction distribution | How often the model outputs each class or what its scores look like which can be tracked even without labels |
| Ground truth delay | The time between a prediction and learning the real outcome such as weeks for a loan default or a chargeback |
| Baseline | Reference statistics saved from training or a known good period that live numbers are compared against |

### 3.2 Fundamental principles

Effective monitoring covers three distinct layers: the health of the serving system itself the health of the incoming data and the health of the model's actual predictions.

![System health covering latency errors and uptime data health covering input patterns and missing values model health covering prediction quality over time together giving a complete picture](../images/monitoring/1785754709036-479399760.png)

*Covering all three of these layers is what gives a genuinely complete picture of a deployed model's health.*

### 3.3 Important components

- System health metrics like latency error rate and uptime.
- Data health checks watching for missing fields out of range values and shifts in incoming input.
- Prediction distribution checks that work immediately even before real outcomes arrive.
- Model health metrics such as precision and recall computed once real outcomes are joined back to the predictions.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define key metrics across system data and model health.
> - Continuously track these metrics as the deployed model serves requests.
> - Set sensible thresholds for what counts as a concerning change.
> - Alert the team automatically whenever a metric crosses a defined threshold.

### 4.2 Internal processing

Internally monitoring systems continuously collect metrics from the serving infrastructure and periodically compare recent prediction outcomes against real observed results where available.

Because real outcomes often arrive late teams use proxies first. The prediction distribution and input statistics are available right away so they act as early warnings. Accuracy precision and recall are computed later when labels such as chargebacks or loan repayments arrive and are joined back to the logged predictions by an id. This is why every prediction should be logged with an id a timestamp and the model version.

### 4.3 Data flow

Metrics from the serving system incoming data and prediction outcomes all flow into a monitoring dashboard that compares them against defined thresholds and triggers alerts as needed.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

When a monitored metric crosses a defined threshold an alert fires and notifies the team allowing them to investigate before users are badly affected by a degrading model.

![A metric crossing a defined threshold an alert firing and notifying the team and the team investigating before users are badly affected](../images/monitoring/1785754710784-453142149.png)

*This alert-driven workflow is exactly what allows a team to catch and fix problems proactively rather than reactively after damage is done.*

### 5.2 Component interaction

- Monitoring watches over both the batch and real-time prediction systems covered in the two previous lessons.
- It is the mechanism that first detects the drift problem covered in detail in the next lesson where you will learn proper statistical tests for comparing distributions.
- It directly informs the retraining strategies covered later in this module since a monitored decline often triggers retraining.

### 5.3 Scalability considerations

Monitoring infrastructure needs to scale alongside the prediction system itself since it must process metrics at the same volume as the requests being served.

### 5.4 Where it fits in production

Monitoring is a non-negotiable component of any serious production machine learning system running continuously alongside the serving infrastructure.

---

## 6. Examples

### 6.1 Beginner example

Joining delayed ground truth back to logged predictions. A fraud model's predictions are logged each week and chargebacks arrive later. Joining them by transaction id gives real precision and recall per week.

```python
import pandas as pd
from sklearn.metrics import precision_score, recall_score

predictions = pd.DataFrame({
    "txn_id": range(1, 13),
    "week": ["W1"] * 6 + ["W2"] * 6,
    "predicted_fraud": [1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0],
})
chargebacks = pd.DataFrame({
    "txn_id": [1, 4, 7, 9, 11],
    "actual_fraud": [1, 1, 1, 1, 1],
})

joined = predictions.merge(chargebacks, on="txn_id", how="left")
joined["actual_fraud"] = joined["actual_fraud"].fillna(0).astype(int)

for week, rows in joined.groupby("week"):
    recall = recall_score(rows["actual_fraud"], rows["predicted_fraud"])
    precision = precision_score(rows["actual_fraud"], rows["predicted_fraud"])
    print(f"{week}: precision={precision:.2f} recall={recall:.2f}")

```

Expected output:

```text
W1: precision=1.00 recall=1.00
W2: precision=1.00 recall=0.33
```

In week 2 the model flagged only one of three fraud cases. Latency and error rate would have looked perfectly normal so only this model health check reveals the problem.

### 6.2 Intermediate example

Comparing the incoming input features and prediction rate with a baseline saved at training time to catch early signs of a shifting data pattern. Section 7.1 builds this check into a small monitor class. The next lesson on drift detection replaces the simple mean comparison with proper statistical tests.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Banks and NBFCs in India that use credit scoring models are expected by regulators to keep validating and monitoring them. A typical setup tracks approval rate and score distribution daily and compares default rates by month once repayment data arrives. A sudden jump in approvals is investigated the same day rather than months later when loans start defaulting.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of a small monitor that wraps a model and checks all three layers against a training baseline. It runs one normal day and one day where incomes have shifted upward and some requests are broken.

```python
import time

import numpy as np
from sklearn.linear_model import LogisticRegression

rng = np.random.default_rng(3)
train_income = rng.normal(8, 2, (2000, 1))
train_label = (train_income[:, 0] > 9).astype(int)
model = LogisticRegression().fit(train_income, train_label)

BASELINE = {
    "income_mean": float(train_income.mean()),
    "income_std": float(train_income.std()),
    "positive_rate": float(model.predict(train_income).mean()),
}


class ModelMonitor:
    def __init__(self, baseline):
        self.baseline = baseline
        self.latencies_ms, self.incomes, self.predictions = [], [], []
        self.errors = 0

    def predict(self, income):
        start = time.perf_counter()
        try:
            prediction = int(model.predict([[float(income)]])[0])
        except (TypeError, ValueError):
            self.errors += 1
            return None
        self.latencies_ms.append((time.perf_counter() - start) * 1000)
        self.incomes.append(float(income))
        self.predictions.append(prediction)
        return prediction

    def report(self):
        total = len(self.predictions) + self.errors
        shift = (np.mean(self.incomes) - self.baseline["income_mean"]) / self.baseline["income_std"]
        positive_rate = float(np.mean(self.predictions))
        checks = {
            "system: error rate above 1%": self.errors / total > 0.01,
            "system: p95 latency above 50 ms": np.percentile(self.latencies_ms, 95) > 50,
            "data: income mean moved over 0.5 std": abs(shift) > 0.5,
            "model: positive rate moved over 10 points": abs(positive_rate - self.baseline["positive_rate"]) > 0.10,
        }
        print(f"requests={total} errors={self.errors} income_shift_std={shift:.2f} positive_rate={positive_rate:.2f}")
        for name, fired in checks.items():
            print(("ALERT " if fired else "ok    ") + name)


print(f"baseline positive_rate={BASELINE['positive_rate']:.2f}")

normal_day = ModelMonitor(BASELINE)
for income in rng.normal(8, 2, 500):
    normal_day.predict(income)
normal_day.report()

shifted_day = ModelMonitor(BASELINE)
for income in list(rng.normal(11, 2, 490)) + ["N/A"] * 10:
    shifted_day.predict(income)
shifted_day.report()

```

Expected output:

```text
baseline positive_rate=0.33
requests=500 errors=0 income_shift_std=0.00 positive_rate=0.34
ok    system: error rate above 1%
ok    system: p95 latency above 50 ms
ok    data: income mean moved over 0.5 std
ok    model: positive rate moved over 10 points
requests=500 errors=10 income_shift_std=1.47 positive_rate=0.81
ALERT system: error rate above 1%
ok    system: p95 latency above 50 ms
ALERT data: income mean moved over 0.5 std
ALERT model: positive rate moved over 10 points
```

### 7.2 Code explanation

- BASELINE stores the training income mean and standard deviation and the positive prediction rate. Live numbers are always compared against it.
- predict measures latency with time.perf_counter which is designed for timing and counts failed requests such as the text N/A instead of crashing.
- report computes four checks: error rate and p95 latency for system health the shift of the income mean in standard deviations for data health and the change in positive prediction rate as an early model health signal.
- On the shifted day three alerts fire. The model still answers quickly so a latency only dashboard would have shown nothing wrong.

### 7.3 Best coding practices

- Log structured records such as JSON with request id timestamp model version inputs and output so they can be aggregated and joined to outcomes later.
- Save baseline statistics at training time together with the model artifact.
- Track model health metrics not just system health whenever real outcome data becomes available.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Prometheus and Grafana widely used for collecting and visualizing system health metrics.
- Evidently an open source library for data drift data quality and model performance reports.
- NannyML which estimates model performance before labels arrive and whylogs for lightweight data profiles.

### 8.2 Frameworks

Cloud platforms include model monitoring features such as Amazon SageMaker Model Monitor Vertex AI Model Monitoring and Azure Machine Learning model monitoring which compare live data with a training baseline.

### 8.3 Tools

Alerting tools like PagerDuty are commonly integrated with monitoring systems to notify teams immediately when a metric crosses a threshold.

### 8.4 When to use each

Use general infrastructure tools like Prometheus for system health and specialized ML monitoring tools for data and model health specifically.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches problems early before they cause significant business or user harm.
- Provides an ongoing objective picture of a deployed model's actual health.

### 9.2 Drawbacks

- Requires ongoing investment and maintenance to keep monitoring systems useful.
- Model health metrics often depend on real outcome data that can be delayed or unavailable.

### 9.3 Trade-offs

Thorough monitoring provides essential early warning of problems. But it trades away some simplicity adding ongoing infrastructure and maintenance overhead.

### 9.4 Common mistakes

- Monitoring only system health metrics like latency while ignoring data and model health entirely.
- Setting alert thresholds so loose that genuine problems go unnoticed or so tight that alerts are constantly ignored.

---

## 10. Best Practices

### 10.1 Industry standards

Monitor all three layers system data and model health for any serious production machine learning deployment.

### 10.2 Optimization techniques

Set alert thresholds based on historical variation. For example look at how much the positive rate moved on normal days over the last month and alert only beyond that range.

### 10.3 Performance recommendations

Regularly review and adjust monitoring thresholds as the system and its usage patterns evolve over time.

---

## 11. Real Company Usage

### 11.1 Google

Google's paper Hidden Technical Debt in Machine Learning Systems and its ML Test Score rubric both stress monitoring input data prediction distributions and model quality in production as separate checks from normal software monitoring.

### 11.2 Uber

Uber has published engineering blog posts about monitoring data quality and model performance across the many models running on its Michelangelo platform.

### 11.3 Cloud providers

AWS Google Cloud and Azure all ship managed model monitoring that compares live inputs and predictions with a training baseline and sends alerts. This reflects how standard these checks have become.

### 11.4 Production architecture

Production machine learning architectures log every prediction with an id and model version stream system metrics to a tool like Prometheus run scheduled data and prediction checks against a baseline and join outcomes later to compute real quality metrics.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Add basic monitoring to a deployed prediction service tracking latency error rate and input data characteristics.

### 12.2 Step-by-step implementation

1. Build a simple prediction service.
2. Add logging for latency and errors on every request.
3. Track basic statistics on incoming input data like feature averages.
4. Discuss what threshold-based alerts would make sense for this service.

### 12.3 Production-ready approach

A production-ready approach implements monitoring across all three layers from day one treating it as a core part of the deployment not an afterthought.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is monitoring only infrastructure metrics while completely ignoring whether the model's actual predictions are still accurate.

### 13.2 Debugging techniques

If users report a model behaving poorly but system health metrics look fine check data and model health metrics next.

### 13.3 Monitoring

Regularly review whether current monitoring thresholds are still appropriate as the business and data landscape evolves.

### 13.4 Logging

Maintain structured consistent logs across system data and model health for easy long-term analysis.

### 13.5 Security

Ensure monitoring data itself that can include sensitive input patterns is stored and accessed securely.

### 13.6 Cost optimization

Balance the granularity of monitoring against its storage and processing cost especially for very high-traffic systems.

---

## 14. Summary

### 14.1 Key takeaways

- Monitoring tracks system data and model health continuously after deployment.
- It catches problems early before they cause significant harm.
- It requires ongoing investment and threshold tuning to stay useful.

### 14.2 Important points to remember

- Monitor all three layers: system data and model health.
- Set sensible regularly reviewed alert thresholds.
- Treat monitoring as a core part of deployment not an afterthought.

### 14.3 Quick revision

Monitoring continuously tracks a deployed model's system data and prediction health catching problems early before they cause real harm. The next lesson covers drift detection a specific and serious problem that monitoring is built to catch.

