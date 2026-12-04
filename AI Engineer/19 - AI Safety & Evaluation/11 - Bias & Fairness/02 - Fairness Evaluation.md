# Fairness Evaluation

*AI Engineer › AI Safety & Evaluation › Bias & Fairness* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/fairness-evaluation

The previous lesson on Bias Detection found individual gaps such as one group getting fewer approvals or shorter answers. A list of gaps does not tell you whether the model can ship. This lesson covers Fairness Evaluation which is the structured process of measuring a model against an agreed fairness standard across all the groups and metrics that matter and turning the results into a clear release decision.

![A model assessed overall for how fairly it treats different groups broadly fairness evaluation giving that broad structured assessment across multiple dimensions a clear overall picture of how fair the model genuinely is](../images/fairness-evaluation/1785973468874-378305918.png)

*This is exactly what fairness evaluation provides: a broad structured overall picture of a model's fairness across multiple dimensions.*

---

## 1. Introduction

### 1.1 What is it?

Fairness Evaluation is a planned assessment of how a model performs and decides across groups. It fixes three things in advance. The groups to compare such as gender and region and language. The metrics to compute for each group such as selection rate and true positive rate and accuracy. The limits each metric must stay within. The output is a fairness scorecard with a pass or fail or unclear verdict per check and an overall decision.

### 1.2 Why does it exist?

Bias detection answers whether a gap exists. A product team needs to know whether the gaps are acceptable for this use case and whether the evidence is strong enough. Without an agreed standard every launch turns into a debate and teams can pick whichever number looks good. Fairness evaluation exists to make the decision repeatable and documented and to make it before launch rather than after a complaint.

### 1.3 Why should you learn it?

Regulators and enterprise customers increasingly ask for fairness evidence. Hiring tools in New York City need a published bias audit and the EU AI Act requires high-risk systems to examine and address possible biases. In India NITI Aayog's Responsible AI principles include equality and non-discrimination. A clear fairness scorecard is how an engineering team shows that its model meets such expectations.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Before a new car model is sold it goes through a crash test programme. Engineers do not test one dent. They run a fixed set of tests for front and side and rear impacts and children and adults and check each against a published limit. A car that fails any critical test does not go on sale. Fairness evaluation is the crash test programme for how a model treats different groups.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A lending startup's bias detection found three gaps. Approval rates differed by gender by two points. True positive rates differed by region by twenty points. Answer quality in the Hindi chat flow was slightly lower. The team argued for weeks about whether to launch. They then wrote a fairness standard with the risk team. The region gap failed the standard and blocked the release until more rural data was added. The other two passed and were documented.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Bias Detection covered in the previous lesson produces findings one at a time. Fairness Evaluation is needed to combine them against an agreed standard with enough statistical confidence to make and defend a deployment decision.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Fairness standard | The written list of groups and metrics and limits a model must meet for a given use case |
| Selection rate | The share of a group that receives the positive outcome such as being shortlisted |
| Impact ratio | The lowest group selection rate divided by the highest. The four-fifths rule treats below 0.8 as a warning sign |
| True positive rate gap | The difference between groups in how often truly qualified people are correctly approved. Also called the equal opportunity difference |
| Allocation harm | Harm when a system withholds opportunities or resources such as loans or jobs from a group |
| Quality of service harm | Harm when a system works worse for one group such as lower speech recognition accuracy |
| Fairness scorecard | A table of every check with its value and confidence interval and limit and verdict |

### 3.2 Fundamental principles

Three principles guide a good evaluation. First choose metrics that match the harm. For a loan model the main harm is allocation so selection rates and true positive rates matter. For a chatbot the main harm is quality of service so accuracy and resolution rate by group matter. Second set limits before looking at results so the standard is not bent to fit the model. Third report uncertainty. A gap of 0.04 with a confidence interval up to 0.09 is not a clear pass.

![Bias Detection covered in the previous lesson flagging one specific detected pattern compared with Fairness Evaluation being a broader structured assessment across many dimensions together](../images/fairness-evaluation/1785973471063-222095328.png)

*This comparison shows exactly how fairness evaluation combines individual bias detection findings into one overall assessment.*

### 3.3 Important components

- A fairness standard agreed with product and legal and risk teams.
- A representative evaluation set with group labels or counterfactual pairs.
- Per-group metrics and gap or ratio calculations.
- Confidence intervals from bootstrapping or analytical formulas.
- A scorecard and a release rule such as any FAIL blocks launch and any UNCLEAR needs more data.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Write the fairness standard for the use case with groups and metrics and limits.
> - Build or refresh an evaluation set that has enough examples for every group including small ones.
> - Compute every metric per group and the gap or ratio between groups.
> - Bootstrap confidence intervals so each check can be judged as pass or fail or unclear.
> - Combine checks into an overall verdict and record it with the model version and dataset version.

### 4.2 Internal processing

Internally the evaluation is a grouped computation repeated many times. For each attribute the data is split by group and each metric is computed. Gaps are the largest minus the smallest value and ratios are the smallest divided by the largest. Bootstrapping resamples the evaluation set a few hundred times and recomputes each gap to get a range of plausible values. A check passes only if the whole range is within the limit.

![Multiple bias detection findings accumulate across different group attributes a structured fairness evaluation combining them into one overall assessment checking if the combined assessment meets an acceptable fairness standard the model passing as fair enough for its intended use if yes the model needing real correction before being considered fair enough if no](../images/fairness-evaluation/1785973472953-613287302.png)

*This flow is exactly the practical process behind combining individual bias findings into one clear overall fairness judgment.*

### 4.3 Data flow

Data flows from the evaluation set through the model to a predictions table that stores each example's group labels and true label and prediction. The scorecard is computed from this table. The scorecard and its inputs are versioned together so that anyone can reproduce the decision later. Failed checks flow back to the team with the affected group so they can investigate the cause using the next lessons on Dataset Bias and Model Bias.

![Why fairness evaluation matters as a structured overall assessment including combining many individual bias findings covered in the previous lesson into one coherent picture giving a clear standard to judge whether a model is ready for real deployment and setting up the specific bias source investigations covered later in this module](../images/fairness-evaluation/1785973474743-156832165.png)

*Recognizing these benefits together is exactly why fairness evaluation serves as the organizing framework for this module's deeper bias investigations.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A fairness evaluation service takes a model version and an evaluation set version. It runs predictions and computes the scorecard and stores it next to the model in the registry. A release gate in the deployment pipeline reads the overall verdict. FAIL stops the release. UNCLEAR asks for more data or a signed exception from the risk owner. PASS lets the release continue.

![Bias detection findings from many group attributes feeding into one fairness assessment a structured evaluation framework combining them against a defined standard a model meeting the standard getting cleared for its intended use a model falling short getting flagged for real targeted correction](../images/fairness-evaluation/1785973476362-241148893.png)

*This end-to-end view is exactly how fairness evaluation combines many individual findings into one clear deployment decision.*

### 5.2 Component interaction

- Bias Detection in the previous lesson supplies the methods and the individual gaps.
- Dataset Bias in the next lesson and Sampling Bias and Annotation Bias and Model Bias after it help explain and fix failed checks.
- Fairness Metrics at the end of this module covers the full family of metrics and the trade-offs between them.
- Risk Assessment and Responsible AI in Module 7 decide which uses need the strictest standard.

### 5.3 Scalability considerations

Evaluation cost is mostly the size of the evaluation set and the number of bootstrap rounds. A few thousand labelled examples and 200 to 1000 rounds run in seconds for tabular models. For LLMs the cost is the model calls so cache predictions and reuse them for every metric.

### 5.4 Where it fits in production

Fairness evaluation runs as a gate before each major release and again on a schedule after launch using fresh production samples. Many teams attach the scorecard to the model card so reviewers and customers can see it.

---

## 6. Examples

### 6.1 Beginner example

The four-fifths rule from US employment guidelines is a simple first check. Divide the lowest selection rate by the highest. A ratio below 0.8 is treated as evidence of adverse impact that needs investigation. It is a rule of thumb and not proof of discrimination.

```python
shortlisted = {"men": 180, "women": 120}
applied = {"men": 400, "women": 350}

rates = {g: shortlisted[g] / applied[g] for g in applied}
impact_ratio = min(rates.values()) / max(rates.values())

for g, r in rates.items():
    print(f"{g}: selection rate {r:.1%}")
print(f"impact ratio = {impact_ratio:.2f} -> {'passes' if impact_ratio >= 0.8 else 'fails'} the four-fifths rule")
```

```text
men: selection rate 45.0%
women: selection rate 34.3%
impact ratio = 0.76 -> fails the four-fifths rule
```

### 6.2 Intermediate example

A fuller evaluation computes several metrics per group. This example uses scikit-learn metrics per region. Selection rate shows who gets approved. True positive rate shows whether qualified applicants in each region are approved equally often. Accuracy shows overall quality. With eight examples per group the gaps are large but the sample is far too small for a decision.

```python
import pandas as pd
from sklearn.metrics import accuracy_score, recall_score

df = pd.DataFrame({
    "region": ["metro"] * 8 + ["rural"] * 8,
    "y_true": [1, 1, 1, 0, 0, 1, 0, 1, 1, 1, 1, 0, 0, 1, 0, 1],
    "y_pred": [1, 1, 1, 0, 0, 1, 1, 1, 1, 0, 0, 0, 0, 1, 0, 0],
})

rows = []
for region, g in df.groupby("region"):
    rows.append({
        "region": region,
        "accuracy": accuracy_score(g.y_true, g.y_pred),
        "true_positive_rate": recall_score(g.y_true, g.y_pred),
        "selection_rate": g.y_pred.mean(),
    })
report = pd.DataFrame(rows).set_index("region")
print(report.round(2))
print("largest gap per metric:")
print((report.max() - report.min()).round(2))
```

```text
        accuracy  true_positive_rate  selection_rate
region                                              
metro       0.88                 1.0            0.75
rural       0.62                 0.4            0.25
largest gap per metric:
accuracy              0.25
true_positive_rate    0.60
selection_rate        0.50
dtype: float64
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> LinkedIn has written publicly about measuring fairness in its recommendation systems with its open source LiFT toolkit and about running fairness checks as part of its A/B testing. Microsoft's Responsible AI Standard asks teams to evaluate fairness for identified demographic groups before release. These are examples of fairness evaluation as a standard engineering step rather than a one-off study.

---

## 7. Code Implementation

### 7.1 Complete implementation

The script below builds a complete fairness scorecard for a loan approval model on 6000 synthetic applications. The model was made to miss more qualified rural applicants so you can see a failing check. Each attribute gets three checks with bootstrap confidence intervals and a verdict. Any FAIL blocks the release.

```python
import numpy as np
import pandas as pd

rng = np.random.default_rng(42)
n = 6000
df = pd.DataFrame({
    "gender": rng.choice(["male", "female"], n, p=[0.55, 0.45]),
    "region": rng.choice(["metro", "tier2", "rural"], n, p=[0.5, 0.3, 0.2]),
    "language": rng.choice(["english", "hindi"], n, p=[0.6, 0.4]),
})
df["y_true"] = rng.binomial(1, 0.5, n)
miss_rate = np.where(df.region == "rural", 0.30, 0.12)
false_alarm = 0.10
df["y_pred"] = np.where(df.y_true == 1, rng.random(n) > miss_rate, rng.random(n) < false_alarm).astype(int)

STANDARD = {"min_impact_ratio": 0.8, "max_tpr_gap": 0.05, "max_accuracy_gap": 0.05}


def group_metrics(g):
    tp = ((g.y_true == 1) & (g.y_pred == 1)).sum()
    return pd.Series({
        "selection_rate": g.y_pred.mean(),
        "tpr": tp / (g.y_true == 1).sum(),
        "accuracy": (g.y_true == g.y_pred).mean(),
    })


def gaps(data, attribute):
    m = data.groupby(attribute)[["y_true", "y_pred"]].apply(group_metrics)
    return {
        "impact_ratio": m.selection_rate.min() / m.selection_rate.max(),
        "tpr_gap": m.tpr.max() - m.tpr.min(),
        "accuracy_gap": m.accuracy.max() - m.accuracy.min(),
    }


def bootstrap_ci(data, attribute, metric, rounds=300):
    values = [gaps(data.sample(len(data), replace=True, random_state=i), attribute)[metric] for i in range(rounds)]
    return np.percentile(values, [2.5, 97.5])


def verdict(value, low, high, limit, higher_is_better):
    if higher_is_better:
        return "PASS" if low >= limit else "FAIL" if high < limit else "UNCLEAR"
    return "PASS" if high <= limit else "FAIL" if low > limit else "UNCLEAR"


rows = []
for attribute in ["gender", "region", "language"]:
    g = gaps(df, attribute)
    checks = [
        ("impact_ratio", STANDARD["min_impact_ratio"], True),
        ("tpr_gap", STANDARD["max_tpr_gap"], False),
        ("accuracy_gap", STANDARD["max_accuracy_gap"], False),
    ]
    for metric, limit, higher_is_better in checks:
        low, high = bootstrap_ci(df, attribute, metric)
        rows.append([attribute, metric, round(g[metric], 3), f"[{low:.3f}, {high:.3f}]", limit,
                     verdict(g[metric], low, high, limit, higher_is_better)])

card = pd.DataFrame(rows, columns=["attribute", "metric", "value", "95% CI", "limit", "verdict"])
print(card.to_string(index=False))
overall = "BLOCK RELEASE" if (card.verdict == "FAIL").any() else "NEEDS MORE DATA" if (card.verdict == "UNCLEAR").any() else "CLEAR TO SHIP"
print("overall:", overall)
```

```text
attribute       metric  value         95% CI  limit verdict
   gender impact_ratio  0.981 [0.924, 0.998]   0.80    PASS
   gender      tpr_gap  0.002 [0.000, 0.030]   0.05    PASS
   gender accuracy_gap  0.002 [0.000, 0.020]   0.05    PASS
   region impact_ratio  0.793 [0.731, 0.862]   0.80 UNCLEAR
   region      tpr_gap  0.199 [0.166, 0.245]   0.05    FAIL
   region accuracy_gap  0.098 [0.078, 0.127]   0.05    FAIL
 language impact_ratio  0.993 [0.933, 0.999]   0.80    PASS
 language      tpr_gap  0.004 [0.000, 0.030]   0.05    PASS
 language accuracy_gap  0.001 [0.000, 0.018]   0.05    PASS
overall: BLOCK RELEASE
```

### 7.2 Code explanation

- STANDARD holds the agreed limits. Changing them should need sign-off from the risk owner.
- group_metrics computes selection rate and true positive rate and accuracy for one group.
- gaps turns per-group metrics into an impact ratio and two gaps for an attribute.
- bootstrap_ci resamples the data 300 times to get a 95 percent interval for each check.
- verdict returns PASS only if the whole interval is within the limit and FAIL only if the whole interval is outside it. The region impact ratio of 0.793 is UNCLEAR because its interval crosses 0.8.

### 7.3 Best coding practices

- Keep the standard in a versioned config file rather than in code.
- Report confidence intervals and sample sizes next to every value.
- Store the scorecard with the model version and the data version.
- Never drop a group from the report because it is small. Collect more data for it instead.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Fairlearn's MetricFrame computes any scikit-learn metric by group and reports differences and ratios.
- AI Fairness 360 provides many group fairness metrics and bias mitigation methods.
- Google's Model Card Toolkit helps publish evaluation results by group in a model card.
- scikit-learn and pandas are enough to build a scorecard like the one in this lesson.

### 8.2 Frameworks

For language models fairness evaluation often combines benchmark results such as BBQ with product specific counterfactual suites. Evaluation frameworks such as EleutherAI lm-evaluation-harness and Stanford HELM can run bias benchmarks alongside accuracy benchmarks.

### 8.3 Tools

Model registries such as MLflow can store the scorecard as an artifact next to the model. CI pipelines can read the verdict and block deployment automatically.

### 8.4 When to use each

Use the four-fifths rule as a quick screen for selection decisions. Use a full scorecard with confidence intervals for release decisions. Use Fairlearn or AIF360 when you want ready made metrics and mitigation for classical models. Use counterfactual suites and benchmarks for LLM products.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Turns many bias findings into one documented and repeatable decision.
- Sets the standard before results are seen which prevents cherry picking.
- Confidence intervals separate real failures from noise.
- Produces evidence for auditors and enterprise customers.

### 9.2 Drawbacks

- Choosing metrics and limits involves value judgments that engineers should not make alone.
- Some fairness metrics cannot all be satisfied at once when base rates differ between groups.
- Small groups need more data before a clear verdict is possible.
- A single overall verdict can hide which check failed unless the full scorecard is shared.

### 9.3 Trade-offs

Fairness evaluation trades some speed of release for confidence that a model will not harm a group. Strict limits block more releases and push teams to improve data. Loose limits ship faster but risk harm. The right balance depends on the stakes of the use case which Risk Assessment in Module 7 helps define.

### 9.4 Common mistakes

- Choosing limits after seeing the results.
- Reporting only point estimates without confidence intervals.
- Evaluating only overall accuracy by group and ignoring allocation metrics such as selection rate.
- Treating passing the four-fifths rule as proof that a model is fair.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is a written fairness standard per use case and a scorecard attached to every release. NYC Local Law 144 requires published impact ratios for automated hiring tools. Microsoft's Responsible AI Standard and similar internal standards ask for fairness assessment of identified groups before release.

### 10.2 Optimization techniques

Use stratified sampling so small groups have enough examples. Cache predictions and compute all metrics from one predictions table. Reuse the same bootstrap samples for all checks to save time.

### 10.3 Performance recommendations

Involve product and legal and risk owners and where possible representatives of affected groups in setting limits. Review the standard at least once a year and whenever the use case changes.

---

## 11. Real Company Usage

### 11.1 NYC Local Law 144

Since July 2023 employers in New York City that use automated employment decision tools must have an independent bias audit each year and publish selection rates and impact ratios by sex and race and ethnicity.

### 11.2 EU AI Act

The EU AI Act requires providers of high-risk AI systems such as those used in hiring and credit scoring to examine training and test data for possible biases and to document how they are handled.

### 11.3 Microsoft Responsible AI Standard

Microsoft's published Responsible AI Standard includes fairness goals that require teams to evaluate system performance and outcomes across identified demographic groups. Its Fairlearn toolkit grew out of this work.

### 11.4 LinkedIn LiFT

LinkedIn open sourced the LinkedIn Fairness Toolkit in 2020 to measure fairness in large scale machine learning workflows. It is designed to run on Spark over production sized data.

### 11.5 Model cards at Google

The 2019 Model Cards paper from Google researchers proposed publishing evaluation results broken down by groups. Model cards are now a common way to share fairness evaluation results with users.

### 11.6 NITI Aayog principles in India

NITI Aayog's Responsible AI for All papers from 2021 list equality and inclusivity and non-discrimination among the principles for AI systems in India. Fairness evaluation is how a team shows it meets them.

### 11.7 Production architecture

A typical setup stores the fairness standard as config and the evaluation set in a versioned data store. A pipeline step computes the scorecard for each candidate model and saves it in the model registry. The deployment pipeline blocks on FAIL and requires an approved exception for UNCLEAR.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a fairness scorecard and release gate for a resume shortlisting model used by a campus hiring platform.

### 12.2 Step-by-step implementation

1. Write a fairness standard with three attributes such as gender and college tier and home state and three metrics with limits.
2. Create a synthetic or anonymised evaluation set of at least 3000 candidates with true labels and model predictions.
3. Compute the scorecard with bootstrap confidence intervals.
4. Add a gate function that returns BLOCK or NEEDS MORE DATA or CLEAR TO SHIP.
5. Write a one page report explaining any failed check and the next step.

### 12.3 Production-ready approach

A production-ready version reads the standard from a versioned file and stores the scorecard in the model registry. It runs in CI for every candidate model and repeats monthly on fresh production samples.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is computing metrics on a group with almost no positive examples. The true positive rate then swings wildly or divides by zero. Another is joining predictions and group labels on the wrong key so groups get shuffled.

### 13.2 Debugging techniques

When a check fails look at the confusion matrix for each group to see whether the gap comes from missed positives or false alarms. Then sample errors from the worst group and trace their cause.

### 13.3 Monitoring

Rerun the scorecard on fresh production data every month. User mix and model behaviour change after launch and a passing model can drift into failure.

### 13.4 Logging

Log every scorecard with the model version and data version and standard version and the person who approved any exception.

### 13.5 Privacy and governance

Group labels used for evaluation are sensitive personal data. Store them separately with restricted access and use them only for fairness evaluation. Record who can change the fairness standard so limits cannot be loosened quietly.

### 13.6 Cost optimization

A fairness failure found before launch costs a retraining cycle. The same failure found by users or a regulator can cost far more in penalties and lost trust. Cache predictions and reuse them to keep evaluation cheap.

---

## 14. Summary

### 14.1 Key takeaways

- Fairness Evaluation measures a model against a written standard of groups and metrics and limits.
- Metrics should match the harm such as allocation or quality of service.
- Confidence intervals decide whether a check is a clear pass or fail or needs more data.
- The scorecard drives a documented release decision.

### 14.2 Important points to remember

- Set limits before seeing results and involve risk and legal owners.
- The four-fifths rule is a quick screen and not proof of fairness.
- Rerun the evaluation after launch.
- The next lesson covers Dataset Bias which traces many failed checks back to the training data.

### 14.3 Quick revision

Fairness Evaluation turns bias findings into a scorecard with limits and confidence intervals and a clear release verdict. It makes fairness decisions repeatable and documented. The next lesson covers Dataset Bias which traces unfair results back to the data a model learned from.

