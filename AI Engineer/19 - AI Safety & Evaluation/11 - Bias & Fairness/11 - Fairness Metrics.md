# Fairness Metrics

*AI Engineer › AI Safety & Evaluation › Bias & Fairness* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/fairness-metrics

Responsible Outputs in the previous lesson changed what a model produces. This lesson covers Fairness Metrics. They are the formulas that turn the question is this fair into numbers you can compare across groups and model versions. This is the last lesson of the Bias and Fairness module so it also ties together the measurements used in earlier lessons.

![Every bias finding from this module needing a common standardized way to be measured fairness metrics providing that shared standardized measurement system consistent comparable numbers behind every fairness claim in this module](../images/fairness-metrics/1785974275015-633086886.png)

*This is exactly what fairness metrics provide: the shared standardized numbers behind every fairness claim made throughout this module.*

---

## 1. Introduction

### 1.1 What is it?

Fairness Metrics are quantitative measures that compare a model's outcomes or errors across groups such as gender or region or caste. Group metrics compare rates such as how often each group is selected or how often each group's qualified members are missed. Individual metrics ask whether similar people get similar results. Each metric encodes a different definition of fair so choosing a metric is a decision about values as well as maths.

### 1.2 Why does it exist?

Earlier lessons measured bias in different ways. Toxicity Bias used false positive rates. Racial Bias used selection rates and impact ratios. Without shared definitions two teams can look at the same model and reach opposite conclusions. Fairness metrics give precise names and formulas so that fairness goals can be written down and tested and tracked in production.

### 1.3 Why should you learn it?

Regulators and auditors increasingly ask for numbers. Hiring tools in New York City must report impact ratios. The EU AI Act asks high risk systems to examine bias. Inside a company a release gate needs a metric and a threshold. You also need to understand why some metrics cannot all be satisfied together so you can explain the trade-off you chose.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a cricket selection committee choosing players from two state academies. One fairness view says both academies should send the same share of players. Another says a truly talented player should have the same chance of selection wherever they trained. A third says a player who gets picked should be equally likely to succeed whichever academy they came from. All three sound fair but they can lead to different selections. Fairness metrics are these three views written as formulas.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fintech lender reports to its board that its loan model is fair because it does not use gender or region. An audit using fairness metrics shows rural applicants are approved at only 0.58 times the urban rate and qualified rural applicants are missed more often. The team now has precise numbers. They decide equal opportunity for qualified borrowers is their main goal and set a limit on the true positive rate gap and track demographic parity as a secondary check.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Every earlier lesson in this module found a kind of bias. Fairness Metrics are needed to measure all of them in a common language and to make the choice between competing definitions of fairness explicit rather than accidental.

---

## 3. Core Concepts

### 3.1 Key terminology

| Metric | Formula idea | Fair when |
|---|---|---|
| Demographic parity | Selection rate P(prediction = 1) per group | Every group is selected at the same rate |
| Disparate impact ratio | Lowest selection rate divided by highest | Ratio is close to 1. Below 0.8 fails the four-fifths rule |
| Equal opportunity | True positive rate per group | Qualified people in every group are found equally often |
| Equalized odds | True positive rate and false positive rate per group | Both error rates match across groups |
| Predictive parity | Precision P(qualified given selected) per group | A positive prediction means the same in every group |
| Calibration within groups | Observed outcome rate for each score bucket per group | A score of 0.7 means 70 percent in every group |
| Individual fairness | Distance between outputs for similar people | Similar individuals get similar outcomes |

### 3.2 Fundamental principles

The key principle is that these metrics can conflict. Research by Kleinberg and colleagues in 2016 and by Chouldechova in 2017 proved that when groups have different base rates a model cannot have calibration and equal false positive and false negative rates at the same time unless it predicts perfectly. Demographic parity also conflicts with accuracy when base rates differ. So you must choose which metric matters most for your use case and report the others alongside it.

![Responsible Outputs covered in the previous lesson actively generating fairer content compared with Fairness Metrics being the standardized numbers used to measure how well that actually works](../images/fairness-metrics/1785974277314-224748025.png)

*This comparison shows exactly how fairness metrics provide the measurement layer validating responsible output practices.*

### 3.3 Important components

- A confusion matrix per group with true and false positives and negatives.
- Rates derived from it such as selection rate and TPR and FPR and precision.
- A summary across groups as a difference or a ratio.
- Sample sizes per group and confidence intervals so small groups are not over-read.
- Intersectional groups such as gender and region together.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Decide the outcome and the groups to compare and write down which metric matters most and why.
> - Collect predictions and true labels and group membership for an evaluation set.
> - Compute per-group rates from the confusion matrix and summarise them as differences or ratios.
> - Check intersections and sample sizes and confidence intervals.
> - Compare with your limits and track the same metrics for every model version and in production.

### 4.2 Internal processing

Every group metric is a rate computed on a slice of the data. Selection rate uses all members of the group. True positive rate uses only the members whose true label is positive. Precision uses only the members the model selected. Because each rate uses a different slice a change in threshold or base rate moves them differently. That is why one threshold can equalise true positive rates and at the same time widen the precision gap.

![Bias findings from across this whole module accumulate over time standardized fairness metrics getting calculated consistently across every finding checking if the metrics show meaningful improvement over time as corrections get applied fairness genuinely improving confirmed by consistent standardized numbers if yes further correction being needed guided by the same standardized metrics if no](../images/fairness-metrics/1785974278974-854756266.png)

*This flow is exactly the practical process behind tracking real fairness progress using consistent standardized measures.*

### 4.3 Data flow

Predictions and labels and group tags flow into a metrics job. The job splits rows by group and computes the confusion matrix for each. Rates flow into a summary table of differences and ratios. The table flows to the release gate before launch and to a monitoring dashboard after launch where the Production Monitoring module picks it up.

![Why fairness metrics matter for closing this module consistently including giving every bias topic covered in this module a shared comparable language letting teams track fairness progress consistently over time not just as a one-time check and tying Bias Detection Fairness Evaluation and every specific source covered together into one system](../images/fairness-metrics/1785974280829-901750448.png)

*Recognizing these benefits together is exactly why fairness metrics serve as the unifying measurement system closing this module.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A fairness metrics service reads predictions and labels and group tags from the evaluation store. A slicer builds groups and intersections. A calculator computes rates and summary metrics with confidence intervals. A policy file lists the primary metric and limits for each model. The gate and the dashboard both read from the same results so offline and online numbers match.

![Findings from every bias topic across this module feeding into a shared metric system standardized metrics getting calculated and tracked consistently metrics revealing which areas have genuinely improved and which still need work ongoing monitoring using these same metrics to track fairness over the long term](../images/fairness-metrics/1785974282598-596753674.png)

*This end-to-end view is exactly how fairness metrics unify every finding from this module into one consistent trackable system.*

### 5.2 Component interaction

- The slicer must use the same group definitions as the bias tests in earlier lessons.
- The calculator needs true labels so metrics like TPR are often delayed until outcomes are known.
- The policy file links each model to its primary metric and threshold.
- Regression Detection in the next module compares these metrics across versions and alerts on drops.

### 5.3 Scalability considerations

The maths is cheap. The hard part is labels and group data. True outcomes such as loan repayment can take months. Group membership is sensitive and often missing. Teams use consented samples and delayed label joins and report confidence intervals for small groups.

### 5.4 Where it fits in production

Fairness metrics run in the evaluation suite before release and in scheduled production jobs after release. This lesson completes Module 11. The next module on Production Monitoring starts with Evaluation Monitoring which tracks these and other quality metrics over time.

---

## 6. Examples

### 6.1 Beginner example

Demographic parity is the simplest metric. It only needs predictions and group labels. The difference and the ratio are both common. A ratio of 0.5 means one group is selected half as often as the other.

```python
approved = {
    "group_a": [1, 1, 0, 1, 1, 0, 1, 1],
    "group_b": [1, 0, 0, 1, 0, 0, 1, 0],
}
rates = {g: sum(v) / len(v) for g, v in approved.items()}
print("selection rates:", rates)
print(f"demographic parity difference: {max(rates.values()) - min(rates.values()):.3f}")
print(f"demographic parity ratio: {min(rates.values()) / max(rates.values()):.3f}")
```

```text
selection rates: {'group_a': 0.75, 'group_b': 0.375}
demographic parity difference: 0.375
demographic parity ratio: 0.500
```

### 6.2 Intermediate example

Checking one attribute at a time can hide unfairness. In this example selection rates are identical by gender and identical by region. But women in the north and men in the south are selected at half the rate of the other two groups. This is why audits should include intersections when sample sizes allow.

```python
import pandas as pd

df = pd.DataFrame({
    "gender": ["F"] * 100 + ["M"] * 100,
    "region": (["north"] * 50 + ["south"] * 50) * 2,
})
rates = {("F", "north"): 0.30, ("F", "south"): 0.60, ("M", "north"): 0.60, ("M", "south"): 0.30}
df["selected"] = 0
for (g, r), rate in rates.items():
    idx = df[(df.gender == g) & (df.region == r)].index
    df.loc[idx[: int(rate * len(idx))], "selected"] = 1

print(df.groupby("gender")["selected"].mean().to_string())
print(df.groupby("region")["selected"].mean().to_string())
print(df.groupby(["gender", "region"])["selected"].mean().to_string())
```

```text
gender
F    0.45
M    0.45
region
north    0.45
south    0.45
gender  region
F       north     0.3
        south     0.6
M       north     0.6
        south     0.3
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The 2016 ProPublica analysis of the COMPAS risk tool found that Black defendants who did not reoffend were labelled high risk far more often than white defendants. The developer Northpointe replied that the scores were equally accurate for both groups in the sense of predictive parity. Both claims were true at the same time because the groups had different base rates. This debate led directly to the impossibility results above and is the standard example of why teams must choose and justify a fairness metric.

---

## 7. Code Implementation

### 7.1 Complete implementation

The script below computes every common group metric for a loan approval model where rural applicants have a lower base rate. It compares one shared threshold with a lower threshold for rural applicants. Watch how the change improves equal opportunity and equalized odds but makes predictive parity worse.

```python
import numpy as np
import pandas as pd


def group_report(y_true, y_pred, groups):
    rows = []
    for g in sorted(set(groups)):
        m = groups == g
        t, p = y_true[m], y_pred[m]
        rows.append({
            "group": g,
            "n": int(m.sum()),
            "base_rate": t.mean(),
            "selection_rate": p.mean(),
            "TPR": p[t == 1].mean(),
            "FPR": p[t == 0].mean(),
            "precision": t[p == 1].mean(),
        })
    return pd.DataFrame(rows).set_index("group")


def summary(report):
    return {
        "demographic_parity_ratio": report["selection_rate"].min() / report["selection_rate"].max(),
        "equal_opportunity_diff": report["TPR"].max() - report["TPR"].min(),
        "equalized_odds_diff": max(report["TPR"].max() - report["TPR"].min(), report["FPR"].max() - report["FPR"].min()),
        "predictive_parity_diff": report["precision"].max() - report["precision"].min(),
    }


rng = np.random.default_rng(42)
n = 20000
groups = np.where(rng.random(n) < 0.7, "urban", "rural")
y_true = (rng.random(n) < np.where(groups == "urban", 0.5, 0.3)).astype(int)
score = np.clip(0.5 + 0.25 * (2 * y_true - 1) + rng.normal(0, 0.2, n) - 0.08 * (groups == "rural"), 0, 1)

single = (score >= 0.5).astype(int)
per_group = (score >= np.where(groups == "rural", 0.42, 0.5)).astype(int)

pd.set_option("display.precision", 3)
for name, pred in [("one threshold 0.5", single), ("rural threshold 0.42", per_group)]:
    report = group_report(y_true, pred, groups)
    print(f"== {name}")
    print(report.to_string())
    print({k: round(float(v), 3) for k, v in summary(report).items()})
```

```text
== one threshold 0.5
           n  base_rate  selection_rate    TPR    FPR  precision
group                                                           
rural   5998      0.304           0.284  0.830  0.046      0.888
urban  14002      0.495           0.494  0.895  0.102      0.896
{'demographic_parity_ratio': 0.575, 'equal_opportunity_diff': 0.065, 'equalized_odds_diff': 0.065, 'predictive_parity_diff': 0.008}
== rural threshold 0.42
           n  base_rate  selection_rate    TPR    FPR  precision
group                                                           
rural   5998      0.304           0.343  0.910  0.096      0.805
urban  14002      0.495           0.494  0.895  0.102      0.896
{'demographic_parity_ratio': 0.695, 'equal_opportunity_diff': 0.016, 'equalized_odds_diff': 0.016, 'predictive_parity_diff': 0.091}
```

### 7.2 Code explanation

- group_report builds selection rate and TPR and FPR and precision for each group from predictions and labels.
- summary turns the per-group rates into a demographic parity ratio and differences for equal opportunity and equalized odds and predictive parity.
- With one threshold the TPR gap is 0.065 and the demographic parity ratio is 0.575 while precision is almost equal.
- With a 0.42 threshold for rural applicants the TPR gap drops to 0.016 and the equalized odds gap drops too but the precision gap grows from 0.008 to 0.091.
- Demographic parity stays below 0.8 because rural applicants truly repay less often in this data. Forcing parity would mean approving people likely to default or rejecting qualified urban applicants.
- Group specific thresholds can be legally restricted in some domains. Check the rules for your sector before using them.

### 7.3 Best coding practices

- Choose one primary metric per use case and document the reason.
- Always report sample size per group with every rate.
- Report both the difference and the ratio because they can tell different stories.
- Compute metrics on the same evaluation set for every model version.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Fairlearn provides MetricFrame for any metric by group and helpers such as demographic_parity_difference and equalized_odds_difference. It also has ThresholdOptimizer for post-processing.
- AIF360 from IBM includes more than 70 fairness metrics and mitigation algorithms.
- pandas and NumPy are enough to compute every metric in this lesson as the code shows.
- Google's What-If Tool lets you explore thresholds and fairness metrics visually.

### 8.2 Frameworks

Fairlearn and AIF360 are the two main open source frameworks. Fairlearn focuses on metrics and a few strong mitigation methods with scikit-learn style APIs. AIF360 covers a wider range of metrics and pre-processing and in-processing and post-processing algorithms.

### 8.3 Tools

For LLM systems metrics are usually computed on structured outcomes extracted from outputs such as a score or a yes or no decision. The counterfactual harnesses from the Gender Bias and Racial Bias lessons produce exactly this kind of data and can feed the same metrics.

### 8.4 When to use each

Use demographic parity when access itself should be equal such as showing job ads. Use equal opportunity when missing qualified people is the main harm such as hiring or lending. Use equalized odds when both false positives and false negatives hurt such as fraud flags. Use calibration and predictive parity when scores are read as probabilities by humans.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Turn vague fairness goals into precise numbers that can be tested.
- Make trade-offs between definitions explicit.
- Allow tracking across model versions and in production.

### 9.2 Drawbacks

- Different metrics can conflict and no model can satisfy all of them.
- Many metrics need true labels which can arrive late.
- Small groups give noisy rates and group data is sensitive to collect.

### 9.3 Trade-offs

Improving one metric often worsens another as the threshold example showed. Pushing for demographic parity when base rates differ can reduce accuracy for everyone. Teams should choose based on the harm that matters most and be open about the cost.

### 9.4 Common mistakes

- Reporting one metric and calling the model fair.
- Ignoring sample size so one rate from 12 people drives a decision.
- Checking single attributes and missing intersectional gaps.
- Computing metrics on different datasets for different versions.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to state a primary metric and limit in the model card and report several metrics with confidence intervals. The four-fifths rule is a widely used screening threshold in hiring. Audits under laws such as NYC Local Law 144 publish impact ratios by group.

### 10.2 Optimization techniques

Mitigation methods line up with metrics. Reweighting and data augmentation act before training. Constrained training such as Fairlearn's ExponentiatedGradient enforces a metric during training. Threshold optimisation adjusts decisions after training for metrics like equalized odds.

### 10.3 Performance recommendations

Compute metrics in a batch job and store them with the model version. Use bootstrap resampling for confidence intervals on small groups. Recompute when labels arrive rather than waiting for a full retrain.

---

## 11. Real Company Usage

### 11.1 COMPAS debate

ProPublica and Northpointe used different fairness metrics on the same COMPAS data and reached opposite conclusions. The case is now the standard teaching example for metric choice.

### 11.2 Microsoft Fairlearn

Fairlearn began at Microsoft Research and is now a community project. Its MetricFrame API is widely used to report any metric by group and its user guide explains how to pick metrics for a use case.

### 11.3 IBM AI Fairness 360

IBM Research released AIF360 in 2018 as an open source toolkit with many fairness metrics and bias mitigation algorithms. It is now hosted under the Linux Foundation AI and Data.

### 11.4 NYC Local Law 144 audits

Employers using automated hiring tools in New York City must publish bias audit summaries with selection rates and impact ratios by sex and race and ethnicity. It is one of the first laws that requires a specific fairness metric.

### 11.5 Production architecture

A typical setup stores predictions and group tags and delayed labels in a warehouse. A scheduled job computes per-group metrics and intersections with intervals and writes them to a metrics table. The release gate reads the primary metric for new versions and dashboards show trends for all metrics.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a fairness metrics report for a loan or hiring model.

### 12.2 Step-by-step implementation

1. Generate or load a dataset with predictions and true labels and two group attributes.
2. Compute selection rate and TPR and FPR and precision per group with the code above.
3. Add intersections of the two attributes and bootstrap confidence intervals.
4. Choose a primary metric and justify it in two sentences.
5. Try a threshold change and report which metrics improve and which get worse.

### 12.3 Production-ready approach

A production ready version runs the report on every model version and on a schedule in production. It stores results with the model version and alerts when the primary metric crosses its limit.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is computing TPR on all rows instead of only rows with a true positive label. Another is dividing by zero when a group has no selected members which makes precision undefined.

### 13.2 Debugging techniques

When a metric looks wrong check the per-group confusion matrix counts first. Then check sample sizes and recompute with a bootstrap interval. Finally slice by intersections to see which subgroup drives the gap.

### 13.3 Monitoring

Track the primary fairness metric and selection rates by group in production. Alert on drops beyond the agreed limit. The next module covers Evaluation Monitoring and Regression Detection which handle this in detail.

### 13.4 Logging

Log metric values with model version and dataset version and time window and sample sizes. This makes trends and audits reproducible.

### 13.5 Security

Fairness metrics need sensitive group data. Store it separately with strict access and collect it with consent under India's Digital Personal Data Protection Act 2023. Publish aggregate metrics only when groups are large enough that no individual can be identified.

### 13.6 Cost optimization

Metrics are cheap to compute so the main cost is labelling and collecting group data. Reuse evaluation sets across versions and sample small groups more heavily to get stable estimates without labelling everything.

---

## 14. Summary

### 14.1 Key takeaways

- Fairness Metrics turn fairness definitions into formulas over per-group rates.
- Main group metrics are demographic parity and equal opportunity and equalized odds and predictive parity and calibration.
- When base rates differ these metrics cannot all be satisfied together so you must choose.
- Always check sample sizes and intersections.

### 14.2 Important points to remember

- Pick a primary metric based on the main harm in your use case.
- Report several metrics with confidence intervals.
- This completes Module 11 Bias and Fairness.
- The next module Production Monitoring starts with Evaluation Monitoring.

### 14.3 Quick revision

Fairness Metrics compare selection rates and error rates and precision across groups. They often conflict so choose one primary metric and report the rest. This completes the Bias and Fairness module. The next lesson starts Production Monitoring with Evaluation Monitoring.

