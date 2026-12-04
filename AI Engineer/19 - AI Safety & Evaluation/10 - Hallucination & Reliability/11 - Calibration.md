# Calibration

*AI Engineer › AI Safety & Evaluation › Hallucination & Reliability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/calibration

Confidence Scoring covered in the previous lesson attached a number to each answer. This lesson covers Calibration. It checks whether those numbers are honest: of all the answers scored 0.8 about 80 percent should be correct. It also shows how to fix the numbers when they are not.

![A model that says it is ninety percent confident checked against how often it is actually right calibration confirming whether that stated confidence matches real accuracy a model whose confidence numbers can genuinely be trusted](../images/calibration/1785973108174-651177897.png)

*This is exactly what calibration checks: whether a model's stated confidence numbers actually match its real observed accuracy.*

---

## 1. Introduction

### 1.1 What is it?

A model is well calibrated when its stated confidence matches its observed accuracy. Group answers by confidence. In each group the share of correct answers should equal the average confidence of that group. If answers scored around 0.9 are right only 70 percent of the time the model is overconfident. If they are right 99 percent of the time it is underconfident.

Calibration is a separate property from accuracy. A model can be accurate and badly calibrated or weak and well calibrated. A weather service that always forecasts the long run rain rate is perfectly calibrated and useless. Good systems need both accuracy and honest confidence.

### 1.2 Why does it exist?

Raw scores come from places that were never trained to be honest probabilities. Guo and colleagues (2017) showed that modern deep networks tend to be overconfident. The GPT-4 technical report showed that the pre-trained model was well calibrated on a benchmark and that post-training reduced its calibration. Verbalised confidence from chat models is usually too high. So any score you plan to threshold or show must be checked and often corrected.

### 1.3 Why should you learn it?

Every threshold from the previous lesson assumes the score means something. If 0.9 really means 70 percent then auto approving everything above 0.9 lets three in ten errors through. Calibration turns scores into numbers you can plan with: expected error rate and human review load and risk.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A weather forecaster who says "ninety percent chance of rain" should actually be right about ninety percent of the time those exact predictions are made or their forecasts become untrustworthy. Calibration checks a model's confidence numbers the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team discovered their model's "high confidence" answers were only correct about sixty percent of the time far below what the label implied. Running calibration analysis revealed this gap and let them adjust the confidence scoring to be more honest.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Confidence Scoring covered in the previous lesson produces a number but that number alone says nothing about whether it is accurate. Calibration is needed to actually validate that the number means what it claims to mean.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Calibration | How well stated confidence matches observed accuracy |
| Overconfidence | Stated confidence higher than observed accuracy |
| Reliability diagram | A plot or table of average confidence against accuracy per confidence bin |
| ECE | Expected calibration error: the bin size weighted average gap between confidence and accuracy |
| Brier score | Mean squared difference between predicted probability and the 0 or 1 outcome. Lower is better |
| Recalibration | Learning a mapping from raw scores to honest probabilities such as temperature scaling or Platt scaling or isotonic regression |

### 3.2 Fundamental principles

Confidence Scoring covered in the previous lesson produces a number. Calibration validates and repairs that number.

![Confidence Scoring covered in the previous lesson producing a certainty number compared with Calibration verifying that number actually matches real-world accuracy](../images/calibration/1785973110419-520438044.png)

*This comparison shows exactly why calibration is needed as a check on top of confidence scoring not a replacement for it.*

You can only measure calibration with outcomes. You need a labelled set of answers with their scores and whether each was correct. Several hundred examples is a practical minimum for a stable reliability diagram. Fit any recalibration on one part of the data and measure it on a different part.

### 3.3 Important components

- A labelled set of scored answers with correct or incorrect outcomes.
- Binning: grouping answers by confidence for the reliability diagram.
- Metrics: ECE and Brier score.
- A recalibration map fitted on held out data and applied to new scores.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect answers with their raw confidence scores and later label each one correct or incorrect.
> - Split the data into a fitting set and a test set.
> - Bin the test set by confidence and compare average confidence with accuracy in each bin.
> - Compute ECE and Brier score.
> - If the gaps are large fit a recalibration map on the fitting set and check it on the test set.
> - Use the calibrated scores for thresholds and display and repeat when the model or data changes.

### 4.2 Internal processing

ECE splits confidence into bins such as 0.5 to 0.6 and 0.6 to 0.7. For each bin it takes the absolute gap between mean confidence and accuracy. It weights each gap by the share of answers in that bin and adds them up. Brier score averages the squared error between each probability and its 0 or 1 outcome so it rewards both calibration and sharp correct predictions.

![Many confidence scores get collected alongside their actual outcomes answers rated ninety percent confident getting checked are they right about ninety percent of the time checking if stated confidence actually matches the real observed accuracy rate the model being well calibrated its confidence numbers can be trusted if matches closely the model being poorly calibrated and needing adjustment if does not match](../images/calibration/1785973112229-34222981.png)

*This flow is exactly the practical process behind checking whether a model's confidence numbers are honest.*

### 4.3 Data flow

Calibration is what makes confidence scores trustworthy enough to automate decisions. It also tells you when a model update has silently changed what the numbers mean. That is why it runs on a schedule and not just once.

![Why calibration matters beyond just having a confidence number including a confidence score being only useful if it actually reflects real accuracy catching an overconfident model that sounds certain but is often wrong and directly validating Confidence Scoring covered in the previous lesson](../images/calibration/1785973113923-3849334.png)

*Recognizing these benefits together is exactly why calibration is the necessary validation step for confidence scoring to be genuinely trustworthy.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Scored answers and their real outcomes are collected over time. Answers are grouped by confidence and each group's average confidence is compared with its accuracy. Where the gaps are large a recalibration map is fitted and the scoring service applies it to every new score.

![A large sample of confidence scores and real outcomes getting collected scores getting grouped and compared against actual observed accuracy in each group gaps between stated confidence and real accuracy getting identified the model or its scoring getting adjusted to close that gap](../images/calibration/1785973115548-563064646.png)

*This end-to-end view is exactly how calibration analysis reveals and corrects gaps between stated and real confidence.*

### 5.2 Component interaction

- Confidence Scoring covered in the previous lesson produces the raw scores.
- Confidence Intervals covered in the Statistics & Probability module help you judge whether bin accuracies are stable or just noise.
- The next lesson covers Uncertainty Estimation which separates what the model does not know from noise in the data.

### 5.3 Scalability considerations

Calibration analysis needs labels and labels are the bottleneck. Label a steady random sample of production answers each week instead of trying to label everything. The fitted map itself is tiny and applying it costs nothing.

### 5.4 Where it fits in production

Calibration runs offline on labelled samples. The fitted map is deployed next to the scoring code. Every score is mapped before thresholds are applied or a number is shown to users.

---

## 6. Examples

### 6.1 Beginner example

Take 100 answers your system scored between 0.9 and 1.0. Check them by hand. If 93 are correct that bin is well calibrated. If only 68 are correct the scores are overconfident and any rule such as auto approve above 0.9 will let through about one wrong answer in three.

### 6.2 Intermediate example

scikit-learn's calibration_curve builds the reliability diagram data for you. Here the confidence scores are synthetic and deliberately overconfident.

```python
import numpy as np
from sklearn.calibration import calibration_curve

rng = np.random.default_rng(7)
confidence = rng.uniform(0.5, 1.0, 2000)
correct = (rng.uniform(0, 1, 2000) < 0.25 + 0.6 * (confidence - 0.5) / 0.5).astype(int)

accuracy, mean_conf = calibration_curve(correct, confidence, n_bins=10, strategy="uniform")
print("stated  actual  gap")
for c, a in zip(mean_conf, accuracy):
    print(f"{c:6.2f}  {a:6.2f}  {c - a:+.2f}")
```

```text
stated  actual  gap
  0.55    0.29  +0.26
  0.65    0.44  +0.21
  0.75    0.55  +0.20
  0.85    0.66  +0.19
  0.95    0.79  +0.16
```

Every gap is positive so the scores are overconfident in every bin. Plot stated against actual with a diagonal line for perfect calibration to get the classic reliability diagram.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A claims extraction system auto approved fields scored above 0.9. A monthly audit of 500 labelled fields showed that bin was right only 82 percent of the time after a model upgrade. The team fitted isotonic regression on the audit data and moved the threshold so that calibrated confidence above the cut met their error target. Fewer fields were auto approved but the error rate on auto approved fields went back within target.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable calibration check and fix. It simulates overconfident scores and measures ECE and Brier score. Then it fits isotonic regression on half of the data and measures again on the other half.

```python
import numpy as np
from sklearn.isotonic import IsotonicRegression
from sklearn.metrics import brier_score_loss


def expected_calibration_error(confidence, correct, n_bins=10):
    edges = np.linspace(0, 1, n_bins + 1)
    ece = 0.0
    for lo, hi in zip(edges[:-1], edges[1:]):
        mask = (confidence > lo) & (confidence <= hi)
        if mask.any():
            gap = abs(confidence[mask].mean() - correct[mask].mean())
            ece += mask.mean() * gap
    return ece


rng = np.random.default_rng(7)
n = 4000
raw = rng.uniform(0.5, 1.0, n)
true_prob = 0.25 + 0.6 * (raw - 0.5) / 0.5
correct = (rng.uniform(0, 1, n) < true_prob).astype(int)

train, test = slice(0, 2000), slice(2000, None)
iso = IsotonicRegression(out_of_bounds="clip").fit(raw[train], correct[train])
calibrated = iso.predict(raw[test])

print(f"average stated confidence: {raw[test].mean():.2f}")
print(f"actual accuracy:           {correct[test].mean():.2f}")
print(f"ECE before:   {expected_calibration_error(raw[test], correct[test]):.3f}")
print(f"ECE after:    {expected_calibration_error(calibrated, correct[test]):.3f}")
print(f"Brier before: {brier_score_loss(correct[test], raw[test]):.3f}")
print(f"Brier after:  {brier_score_loss(correct[test], calibrated):.3f}")
print("raw 0.95 now means:", round(float(iso.predict([0.95])[0]), 2))
```

Output:

```text
average stated confidence: 0.75
actual accuracy:           0.55
ECE before:   0.198
ECE after:    0.019
Brier before: 0.255
Brier after:  0.216
raw 0.95 now means: 0.86
```

### 7.2 Code explanation

- true_prob makes the real chance of being correct much lower than the stated score. This simulates an overconfident model.
- expected_calibration_error bins scores into ten bins and adds up the gaps weighted by bin size.
- IsotonicRegression learns a non decreasing map from raw score to observed accuracy. out_of_bounds set to clip handles scores outside the fitted range.
- The map is fitted on the first 2000 answers and evaluated on the other 2000 so the improvement is not just memorised.
- ECE drops from about 0.20 to about 0.02. Brier improves less because recalibration fixes honesty but cannot make the model better at telling right answers from wrong ones.

### 7.3 Best coding practices

- Always fit recalibration on one split and evaluate on another.
- Report the reliability diagram together with ECE because one number can hide bins with large gaps.
- Version the calibration map with the model version it was fitted for.
- Use Platt or temperature scaling when data is small and isotonic regression when you have more data.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn: calibration_curve and brier_score_loss and CalibratedClassifierCV with sigmoid (Platt) or isotonic methods.
- PyTorch: temperature scaling is a single learned value that divides logits before softmax and is easy to fit with a few lines.
- netcal and similar packages: ready made calibration metrics and plots.

### 8.2 Frameworks

Holistic benchmarks such as Stanford HELM report calibration metrics next to accuracy for language models. Your own evaluation pipeline should store scores and outcomes so the same metrics can run on your data.

### 8.3 Tools

Matplotlib or any dashboard tool can draw the reliability diagram. Labelling tools feed the outcomes. A scheduled job refits the map when enough new labels arrive.

### 8.4 When to use each

Use temperature scaling when you have logits and a small labelled set. Use Platt scaling for a simple sigmoid fit on any score. Use isotonic regression when you have many labels and the miscalibration is irregular. Use Uncertainty Estimation covered next when you need to know why the model is unsure and not just how sure it is.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Turns raw scores into probabilities you can plan around.
- Makes thresholds meaningful and error rates predictable.
- Detects silent changes after model or prompt updates.

### 9.2 Drawbacks

- Needs labelled outcomes which take time and money.
- A map fitted on one domain may not transfer to another.
- Calibration does not improve accuracy or ranking by itself.

### 9.3 Trade-offs

Simple maps like temperature scaling need little data but can only fix uniform overconfidence. Isotonic regression fixes irregular patterns but needs more data and can overfit at the edges. Per topic calibration is more precise but needs labels for each topic.

### 9.4 Common mistakes

- Fitting and evaluating the calibration map on the same data.
- Trusting verbalised confidence without checking it.
- Reusing an old map after a model upgrade.
- Reading tiny bins with only a few answers as meaningful.

---

## 10. Best Practices

### 10.1 Industry standards

Model evaluations for high stakes use report calibration with reliability diagrams and ECE. Production teams recheck calibration after every model or prompt change that affects scores.

### 10.2 Optimization techniques

Calibrate per segment such as topic or language when the reliability diagram differs a lot between segments. Combine several raw signals in a logistic regression which is also a calibrated model.

### 10.3 Performance recommendations

Label a fixed weekly sample across the whole score range and not only low scores. Otherwise you never learn how accurate the high scores really are.

---

## 11. Real Company Usage

### 11.1 Guo et al. on modern neural networks

The 2017 paper On Calibration of Modern Neural Networks by Guo and colleagues showed that deeper modern networks were more overconfident than older ones. It found that temperature scaling with one learned value fixed most of the problem. It is the standard reference for recalibration.

### 11.2 GPT-4 technical report

OpenAI's GPT-4 technical report included a calibration plot on a multiple choice benchmark. The pre-trained model's confidence closely matched its accuracy while the post-trained model was noticeably less calibrated. Post-training choices change what confidence numbers mean.

### 11.3 Anthropic self evaluation research

Anthropic's 2022 paper Language Models (Mostly) Know What They Know studied calibration of large models on multiple choice and true or false questions. It found that larger models were well calibrated in the right format. This supports using model probabilities as confidence after checking them.

### 11.4 Stanford HELM

Stanford's HELM evaluates language models across many scenarios and reports calibration error next to accuracy and robustness. It treats calibration as a core quality of a model and not an afterthought.

### 11.5 Weather forecasting and the Brier score

The Brier score was introduced by Glenn Brier in 1950 to verify weather forecasts. Weather services still check that days with a forecast 70 percent chance of rain see rain about 70 percent of the time. The same check applies to model confidence.

### 11.6 scikit-learn calibration tools

scikit-learn ships calibration_curve and brier_score_loss and CalibratedClassifierCV. These tools are widely used in industry to calibrate classifiers and work equally well on LLM confidence scores paired with labelled outcomes.

### 11.7 Production architecture

A typical setup logs raw scores with every answer and samples answers for labelling. A scheduled job builds the reliability diagram and computes ECE and refits the map. The new map is deployed with the scoring service and thresholds are reviewed when it changes.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a calibration report for the confidence router from the previous lesson using the code in 7.1.

### 12.2 Step-by-step implementation

1. Collect at least 300 answers with their raw confidence scores.
2. Label each answer correct or incorrect.
3. Draw the reliability diagram and compute ECE and Brier score.
4. Fit isotonic regression or Platt scaling on half and evaluate on the other half.
5. Reset your routing thresholds using calibrated scores and your target error rate.

### 12.3 Production-ready approach

A production-ready approach keeps a steady labelling sample and refits calibration on a schedule and after model changes. It versions the map with the model and always applies it before thresholds or display.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is labelling only escalated low confidence answers. The high confidence bins then have no labels and look perfect. Another is applying a calibration map to scores from a different model version.

### 13.2 Debugging techniques

When calibration suddenly worsens break the reliability diagram down by topic and by model version and by date. The gap usually comes from one new kind of question or one changed component.

### 13.3 Monitoring

Track ECE and the accuracy of the top confidence bin over time. Alert when the top bin's accuracy falls below the level your auto approve rule assumes.

### 13.4 Logging

Log the raw score and calibrated score and map version and the eventual outcome for each sampled answer.

### 13.5 Security

An attacker who can submit many inputs may find a region where the model is confidently wrong and exploit an auto approve rule. Include adversarial examples from Module 9 in the calibration set. Cap what any single auto approved decision can do.

### 13.6 Cost optimization

Labelling is the main cost. A few hundred labels a month is usually enough to keep a simple map current. That is far cheaper than the errors a miscalibrated auto approve rule lets through.

---

## 14. Summary

### 14.1 Key takeaways

- Calibration checks that stated confidence matches observed accuracy.
- Measure it with reliability diagrams and ECE and Brier score on labelled data.
- Fix it with temperature or Platt scaling or isotonic regression fitted on held out data.

### 14.2 Important points to remember

- Calibration is separate from accuracy and needs outcomes to measure.
- Refit after model or prompt changes.
- The next lesson covers Uncertainty Estimation which separates what the model does not know from noise in the data.

### 14.3 Quick revision

Calibration makes confidence honest: answers scored 0.8 should be right about 80 percent of the time. Measure with reliability diagrams and ECE and fix with recalibration on held out labelled data. The next lesson covers Uncertainty Estimation which separates what the model does not know from noise in the data.

