# Drift Detection

*AI Engineer › Deep Learning Fundamentals › Production Deep Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/drift-detection

The previous lesson covered monitoring. Monitoring runs broad health checks across the whole system such as latency and error rates and accuracy. Drift Detection zooms in on one specific problem that monitoring is built to catch: the world quietly changing under a model's feet while the model itself stays exactly the same.

![Training data distribution compared to production data distribution flagged if they drift apart](../images/drift-detection/1785842584739-324597196.png)

*This is exactly what drift detection does: it compares current data against what the model was trained on flagging meaningful changes.*

---

## 1. Introduction

### 1.1 What is it?

Drift detection identifies when the statistical patterns in incoming data or the relationship a model is trying to predict have changed meaningfully since the model was trained. It works by comparing a reference window of data (usually the training set or a known good period) against a current window of recent production data.

There are four kinds of change worth separating. Data drift (also called covariate shift) means the inputs X look different. Prediction drift means the model's outputs look different. Label drift (also called prior shift) means the share of each outcome changes. Concept drift means the relationship between X and y itself changes so the same inputs should now get a different answer.

### 1.2 Why does it exist?

A model trained on past data can quietly become less accurate as real-world conditions shift. The hard part is that the true answer often arrives late. A loan default shows up months after approval and a fraud chargeback can take weeks. Drift detection exists to give an early warning from the inputs and predictions alone long before the labels arrive to confirm the damage.

### 1.3 Why should you learn it?

Drift is one of the most common reasons a production model degrades over time. Knowing how to measure it and which alerts to trust is a core skill for anyone who owns a model after launch.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A model that predicts order values for an Indian e-commerce app is trained on data from a normal quarter. Then the festive season arrives. Order values jump and cash on delivery orders drop as more people pay by UPI. The model keeps making predictions with full confidence and nobody notices unless someone is specifically watching for this kind of change.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants an early warning the moment customer behaviour starts shifting away from the patterns the model was trained on. They do not want to find out only after business metrics have already suffered at the end of the month.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without drift detection a model can keep making increasingly inaccurate predictions for a long time. Nothing about the model itself changes and its code throws no errors. Only the world around it moves.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Data drift | A change in the distribution of input features P(X). Also called covariate shift |
| Prediction drift | A change in the distribution of the model's outputs such as the approval rate |
| Label drift | A change in how often each outcome occurs P(y). Also called prior shift |
| Concept drift | A change in the relationship between features and target P(y \| X) |
| Reference window | The baseline data the current data is compared against. Usually the training set |
| Current window | A recent slice of production data such as the last 7 days |
| KS test | Kolmogorov-Smirnov test. Measures the largest gap between two cumulative distributions of a numeric feature |
| PSI | Population Stability Index. A binned score of how much a distribution has shifted |

### 3.2 Fundamental principles

Data drift and concept drift are related but distinct problems. Data drift changes what the inputs look like. Concept drift changes the answer the same inputs should get. Data drift can be measured right away from inputs alone. Concept drift usually needs fresh labels because the inputs can look perfectly normal while the correct answers have moved.

![Data drift being incoming input patterns changing concept drift being the relationship being predicted changing and both quietly breaking a model's original assumptions](../images/drift-detection/1785754792282-568780531.png)

*Recognizing which type of drift is occurring helps determine the right way to respond to it.*

### 3.3 Important components

- The reference window representing the data the model was trained on or a known good period.
- The current window representing recent real-world production data.
- A statistical measure per feature such as the KS statistic for numeric features or PSI or a chi-square test for categories.
- A threshold and an alert rule that decide when a measured change is big enough to act on.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Store a reference sample of every important feature and of the model's predictions.
> - On a schedule collect a sample of recent production inputs and predictions.
> - Compute a drift measure for each feature and for the predictions.
> - Flag drift when the measure crosses a threshold and check the result against real accuracy once labels arrive.

### 4.2 Internal processing

For a numeric feature the two-sample KS test compares the cumulative distributions of the reference and current samples. The KS statistic is the largest vertical gap between them (0 means identical and 1 means no overlap) and the p-value says how surprising that gap would be if nothing had changed. For categorical features a chi-square test compares category counts. PSI bins the reference into deciles and adds up (current share minus reference share) times log(current share divided by reference share) across bins.

One trap matters a lot in production. With hundreds of thousands of rows even a tiny and harmless shift gets a p-value near zero. So teams look at an effect size as well as the p-value. A common rule of thumb for PSI is below 0.1 stable and 0.1 to 0.25 moderate and above 0.25 major. For KS many teams also require the statistic itself to pass a minimum such as 0.1.

### 4.3 Data flow

Recent production inputs and predictions flow into a comparison job together with the stored reference sample. The job produces one drift score per feature plus one for the predictions. These scores are checked against alert thresholds and also stored over time so slow gradual drift becomes visible on a chart.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Drift detection compares recent data to a reference baseline. It measures how different the distributions have become and raises a flag if that difference crosses a defined threshold.

![Comparing recent data to a reference baseline measuring how different the distributions have become and flagging it if the difference crosses a threshold](../images/drift-detection/1785754793648-213651515.png)

*This comparison-and-threshold process is the standard mechanism behind most drift detection systems.*

### 5.2 Component interaction

- Drift detection is one specific important signal within the broader monitoring practice covered in the previous lesson.
- It relates closely to the stationarity concept covered earlier in Module 21 both concerned with whether statistical patterns stay stable over time.
- Retraining strategies covered next define exactly how a team should respond once drift has been detected.

### 5.3 Scalability considerations

Drift checks usually run on a schedule such as hourly or daily rather than on every request. Comparing a sample of a few thousand rows per feature is enough for most tests and keeps the job cheap even when the model serves millions of requests.

### 5.4 Where it fits in production

Drift detection is a standard part of any mature production monitoring setup. It sits next to latency and error monitoring and feeds the retraining decision covered in the next lesson.

---

## 6. Examples

### 6.1 Beginner example

Compare one numeric feature (order amount in rupees) between training data and two recent windows. The first window comes from the same period. The second comes from a festive week where amounts are about 35 percent higher.

```python
import numpy as np
from scipy.stats import ks_2samp

rng = np.random.default_rng(42)
train_amount = rng.lognormal(mean=7.0, sigma=0.5, size=2000)
same_month = rng.lognormal(mean=7.0, sigma=0.5, size=2000)
festive_week = rng.lognormal(mean=7.3, sigma=0.5, size=2000)

for name, recent in [("same month", same_month), ("festive week", festive_week)]:
    result = ks_2samp(train_amount, recent)
    print(f"{name}: KS statistic={result.statistic:.3f} p-value={result.pvalue:.4f}")
```

```text
same month: KS statistic=0.041 p-value=0.0693
festive week: KS statistic=0.284 p-value=0.0000
```

The same month window has a small statistic and a p-value above 0.05 so there is no evidence of drift. The festive week has a large statistic and a p-value near zero. That is clear data drift.

### 6.2 Intermediate example

Build a small drift report across several features. Numeric features get a PSI score and the categorical payment method gets a chi-square test. In the current window order values have risen and UPI has grown from 50 to 70 percent of payments.

```python
import numpy as np
import pandas as pd
from scipy.stats import chi2_contingency


def psi(reference, current, bins=10):
    edges = np.quantile(reference, np.linspace(0, 1, bins + 1))
    edges[0], edges[-1] = -np.inf, np.inf
    ref_share = np.histogram(reference, edges)[0] / len(reference)
    cur_share = np.histogram(current, edges)[0] / len(current)
    ref_share = np.clip(ref_share, 1e-4, None)
    cur_share = np.clip(cur_share, 1e-4, None)
    return float(np.sum((cur_share - ref_share) * np.log(cur_share / ref_share)))


def psi_label(value):
    if value < 0.1:
        return "stable"
    if value < 0.25:
        return "moderate"
    return "major"


rng = np.random.default_rng(7)
reference = pd.DataFrame({
    "age": rng.normal(32, 8, 5000),
    "order_value": rng.lognormal(6.5, 0.6, 5000),
    "payment": rng.choice(["upi", "card", "cod"], 5000, p=[0.5, 0.3, 0.2]),
})
current = pd.DataFrame({
    "age": rng.normal(32, 8, 3000),
    "order_value": rng.lognormal(6.8, 0.6, 3000),
    "payment": rng.choice(["upi", "card", "cod"], 3000, p=[0.7, 0.2, 0.1]),
})

for col in ["age", "order_value"]:
    value = psi(reference[col], current[col])
    print(f"{col:12s} PSI={value:.3f} {psi_label(value)}")

counts = pd.crosstab(
    pd.concat([reference["payment"], current["payment"]]),
    ["reference"] * len(reference) + ["current"] * len(current),
)
p_value = chi2_contingency(counts).pvalue
print(f"payment      chi-square p-value={p_value:.2e}")
print(current["payment"].value_counts(normalize=True).round(2).to_dict())
```

```text
age          PSI=0.004 stable
order_value  PSI=0.243 moderate
payment      chi-square p-value=2.57e-75
{'upi': 0.7, 'card': 0.2, 'cod': 0.1}
```

Age is stable. Order value shows a moderate shift that is worth watching. The payment mix has clearly changed. A scheduled job would run this every day and store the scores.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A lender's credit model sees a sudden rise in applicant income after a salary revision season. The drift report flags income but accuracy stays fine because the model already learned how income affects risk. Months later the lender tightens its approval policy. Now no input has drifted at all yet accuracy falls because the right answer for the same applicant has changed. Mature teams watch input drift and prediction drift and real accuracy together for exactly this reason.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that shows both kinds of drift on a loan approval model. Month 1 has data drift (incomes rose) but the rule for approval is unchanged. Month 2 has no data drift but the approval rule has become stricter which is concept drift.

```python
import numpy as np
import pandas as pd
from scipy.stats import ks_2samp
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import accuracy_score


def drift_report(reference, current, alpha=0.01, min_stat=0.1):
    rows = []
    for col in reference.columns:
        res = ks_2samp(reference[col], current[col])
        drifted = res.pvalue < alpha and res.statistic > min_stat
        rows.append({"feature": col, "ks_stat": round(res.statistic, 3),
                     "p_value": round(res.pvalue, 4), "drift": drifted})
    return pd.DataFrame(rows)


rng = np.random.default_rng(0)
n = 4000
X_train = pd.DataFrame({"income_lakh": rng.normal(8, 2, n), "debt_ratio": rng.uniform(0, 1, n)})
y_train = (X_train["income_lakh"] - 6 * X_train["debt_ratio"] > 5).astype(int)
model = LogisticRegression().fit(X_train, y_train)

X_month1 = pd.DataFrame({"income_lakh": rng.normal(10, 2, n), "debt_ratio": rng.uniform(0, 1, n)})
y_month1 = (X_month1["income_lakh"] - 6 * X_month1["debt_ratio"] > 5).astype(int)

X_month2 = pd.DataFrame({"income_lakh": rng.normal(8, 2, n), "debt_ratio": rng.uniform(0, 1, n)})
y_month2 = (X_month2["income_lakh"] - 6 * X_month2["debt_ratio"] > 6.5).astype(int)

for name, X_new, y_new in [("month 1", X_month1, y_month1), ("month 2", X_month2, y_month2)]:
    print(f"--- {name} ---")
    print(drift_report(X_train, X_new).to_string(index=False))
    pred_rate = model.predict(X_new).mean()
    acc = accuracy_score(y_new, model.predict(X_new))
    print(f"approval rate={pred_rate:.2f} accuracy={acc:.3f}")
```

```text
--- month 1 ---
    feature  ks_stat  p_value  drift
income_lakh    0.398   0.0000   True
 debt_ratio    0.030   0.0514  False
approval rate=0.77 accuracy=0.995
--- month 2 ---
    feature  ks_stat  p_value  drift
income_lakh    0.021   0.3410  False
 debt_ratio    0.020   0.4325  False
approval rate=0.51 accuracy=0.791
```

### 7.2 Code explanation

- drift_report runs ks_2samp per feature and marks drift only when the p-value is below alpha and the KS statistic is above min_stat. This guards against flagging tiny harmless shifts in large samples.
- Month 1 flags income_lakh as drifted and the approval rate jumps from about half to 0.77. Yet accuracy stays at 0.995 because the true relationship did not change. Drift does not always mean damage.
- Month 2 shows no input drift at all yet accuracy falls to 0.791. Only labelled outcomes reveal this concept drift. This is why input checks alone are never enough.

### 7.3 Best coding practices

- Run drift checks on a fixed schedule rather than only when a problem is already suspected.
- Check each important feature on its own because drift can hit one feature while leaving the rest unchanged.
- Use an effect size such as the KS statistic or PSI together with the p-value so large samples do not flood the team with alerts.
- Track prediction drift as well because it covers the combined effect of all input changes in one number.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scipy for the standard statistical tests such as ks_2samp and chi2_contingency and wasserstein_distance.
- Evidently AI an open source library that builds data drift reports and dashboards over many columns at once.
- NannyML an open source library that can estimate model performance before labels arrive and detect drift on many features.
- Alibi Detect from Seldon with drift detectors that also work on images and text embeddings.

### 8.2 Frameworks

Managed platforms also include drift monitoring. Amazon SageMaker Model Monitor and Vertex AI Model Monitoring and Azure Machine Learning model monitoring compare live traffic against a training baseline and raise alerts.

### 8.3 Tools

Teams often push daily drift scores into a metrics system and plot them on a dashboard such as Grafana. Seeing a slow upward trend in PSI is often more useful than any single alert.

### 8.4 When to use each

Plain scipy is enough for a handful of features and a scheduled job. Evidently or NannyML save time when there are dozens of features or when stakeholders need readable reports. A managed cloud monitor fits best when the model is already served on that cloud.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches silent model degradation before it causes large business impact.
- Works even when labels arrive weeks or months late.
- Gives an objective basis for deciding when retraining is needed.

### 9.2 Drawbacks

- Statistical drift does not always mean worse predictions as month 1 in the code shows.
- Input checks cannot see concept drift on their own as month 2 shows.
- The reference window has to be maintained and refreshed deliberately.

### 9.3 Trade-offs

Drift detection gives early warning of a changing world. The price is extra infrastructure and careful threshold tuning. Thresholds that are too strict cause alert fatigue and thresholds that are too loose miss real problems.

### 9.4 Common mistakes

- Treating every statistically detected drift as an emergency without checking whether it affects prediction quality.
- Relying only on p-values with very large samples so that every feature looks drifted every day.
- Never updating the reference window so alerts eventually become meaningless against an outdated baseline.
- Watching inputs only and missing concept drift that only labelled outcomes can reveal.

---

## 10. Best Practices

### 10.1 Industry standards

Run drift detection on a regular schedule for every production model whose data could realistically shift. Cover the important input features and the prediction distribution at minimum.

### 10.2 Optimization techniques

Combine statistical drift detection with real prediction quality tracking whenever ground truth becomes available. Drift scores are the early warning and accuracy is the confirmation.

### 10.3 Performance recommendations

Refresh the reference window after each deliberate retraining so it matches what the current model was trained on. Do not refresh it silently on a rolling basis or slow drift will hide inside the baseline.

---

## 11. Real Company Usage

### 11.1 Zillow Offers

Zillow shut down its Zillow Offers home buying business in November 2021 after its pricing models failed to keep pace with a fast changing housing market and the company wrote down hundreds of millions of dollars of homes. It is a widely cited example of what happens when a model meets a world that has moved.

### 11.2 Pandemic demand shock

In 2020 lockdowns changed shopping patterns almost overnight. Many retail and demand forecasting models trained on normal years broke down at once and teams had to intervene by hand. MIT Technology Review covered this in May 2020.

### 11.3 Uber

Uber engineering has written publicly about automated data drift detection for the datasets that feed its Michelangelo machine learning platform since a broken or shifted upstream column silently hurts every model that uses it.

### 11.4 Amazon SageMaker

Amazon SageMaker Model Monitor captures live requests and compares them against a baseline built from training data. It reports data quality and drift violations on a schedule.

### 11.5 Google Cloud

Vertex AI Model Monitoring on Google Cloud detects training serving skew and prediction drift for deployed models and sends alerts when thresholds are crossed.

### 11.6 Microsoft Azure

Azure Machine Learning includes model monitoring that tracks data drift and prediction drift and data quality for deployed models.

### 11.7 Production architecture

A typical production setup logs every request and prediction to storage. A scheduled drift job reads yesterday's sample and compares it with the stored reference. It writes one score per feature to a metrics system and raises an alert when a threshold is crossed. Labels are joined back later to confirm whether accuracy really moved.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a drift monitor for a simulated loan model and use it to tell data drift apart from concept drift.

### 12.2 Step-by-step implementation

1. Create training data with a known distribution and train a simple classifier.
2. Simulate one production month with shifted inputs and another with an unchanged input distribution but a changed labelling rule.
3. Run KS tests and PSI per feature and record the prediction rate for each month.
4. Compare drift flags with real accuracy and write down what action the team should take in each case.

### 12.3 Production-ready approach

A production-ready approach runs the drift job on a schedule. It stores scores over time and alerts the owner when thresholds are crossed. It feeds the results into the retraining decision together with accuracy measured on delayed labels.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is comparing recent data against a reference window that is itself unrepresentative. Examples are a reference taken from a single holiday week or one where a pipeline bug filled missing values with zeros. Every later comparison is then misleading.

### 13.2 Debugging techniques

If drift alerts fire constantly without any drop in prediction quality check the sample sizes and thresholds first. Then look for an upstream change such as a new unit (rupees versus paise) or a renamed category that only looks like drift.

### 13.3 Monitoring

Track drift scores over time for the most important features to catch slow gradual shifts as well as sudden jumps.

### 13.4 Logging

Log drift scores next to prediction quality metrics so the team can learn which features actually matter when they move.

### 13.5 Security

Drift detection has one security angle. A sudden shift in a fraud or spam model's inputs can mean attackers are probing the model. Treat unexplained sharp drift in adversarial domains as a possible attack and not just a data issue. Stored reference samples also contain customer data and need the same access controls as the training set.

### 13.6 Cost optimization

Run drift checks on a sample and on a schedule instead of on every incoming record. A few thousand rows per window is usually enough.

---

## 14. Summary

### 14.1 Key takeaways

- Drift detection compares a current window of production data against a reference window.
- Data drift changes the inputs. Concept drift changes the correct answer for the same inputs.
- KS tests and PSI and chi-square tests are the common measures. Use an effect size as well as a p-value.
- Input drift alone does not prove the model is worse and concept drift needs labels to detect.

### 14.2 Important points to remember

- Run drift checks on a regular schedule.
- Combine drift scores with real accuracy once labels arrive.
- Refresh the reference window deliberately after each retraining.

### 14.3 Quick revision

Drift detection catches changes in incoming data or the relationship being predicted providing essential early warning before a model's accuracy silently degrades. The next lesson covers retraining strategies deciding exactly how and when to respond once this kind of change is detected.

