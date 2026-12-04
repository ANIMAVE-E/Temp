# Model Bias

*AI Engineer › AI Safety & Evaluation › Bias & Fairness* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/model-bias

The last three lessons traced unfairness to data. Dataset Bias looked at skew in what the data contains. Sampling Bias looked at how it was collected and Annotation Bias looked at how it was labelled. This lesson covers Model Bias which is unfairness created or made worse by the model and its training. A model trained on slightly skewed data can produce strongly skewed predictions because of how learning works and not only because of what the data says.

![A model that amplifies a small pattern in training data into a much larger unfair one model bias tracing unfairness to this specific training process stage unfairness emerging from how the model actually learns not just its inputs](../images/model-bias/1785973829658-921703353.png)

*This is exactly what model bias is: the training process itself amplifying a small data pattern into a much larger unfair one.*

---

## 1. Introduction

### 1.1 What is it?

Model Bias is the part of a model's unfair behaviour that comes from the learning process rather than directly from the data. Common causes are optimising average loss so that small groups are underfit and learning shortcuts that work for the majority and too little model capacity to fit several groups at once and decision thresholds chosen for the overall population. The most visible symptom is bias amplification where predictions are more skewed than the training labels.

### 1.2 Why does it exist?

If unfairness came only from data then fixing the data would always be enough. In practice teams balance their data and still see gaps because standard training rewards whatever lowers the average error. A rule that is right for 90 percent of examples wins even if it is wrong for the other 10 percent. Model Bias exists as a concept so that teams test the trained model itself and know the training level fixes that are available.

### 1.3 Why should you learn it?

Engineers control the training objective and model design and thresholds. These choices can cut a group accuracy gap from over 20 points to almost zero as the code in this lesson shows. LLMs add more sources of model bias such as stereotypes absorbed in pretraining and the preferences built in during RLHF. Knowing these mechanisms lets you fix bias at the step you own.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A cricket coach watches mostly right-handed batsmen in the nets. He writes one set of tips that improves the team's average. The few left-handers get advice that does not fit their stance and their scores drop further. The practice sessions were not the problem. The coaching rule that optimised the average was. A model trained to minimise average loss behaves like this coach.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A microfinance lender rebalanced its training data after a fairness audit. The new model still approved qualified rural applicants far less often. Analysis showed why. Urban repayment depended mostly on income while rural repayment depended mostly on repayment history with self-help groups. A single linear model fit the urban pattern because urban applicants were nine out of ten training rows. Group reweighting and adding region specific terms closed the gap without hurting urban accuracy.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Dataset Bias and Sampling Bias and Annotation Bias cover the data that goes into training. Model Bias is needed because the training objective and model design can create or amplify gaps on their own and need their own checks and fixes.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Bias amplification | Predictions are more skewed toward a group than the training labels were |
| Empirical risk minimisation | Standard training that minimises the average loss over all examples |
| Worst-group accuracy | The accuracy of the group the model serves worst. A key fairness training metric |
| Shortcut learning | Relying on a feature that works for the majority but not for everyone |
| Reweighting | Giving examples from small groups larger weights in the loss |
| Group DRO | Training that minimises the loss of the worst group instead of the average |
| Post-processing | Adjusting predictions or thresholds per group after training |

### 3.2 Fundamental principles

The core idea is that the training objective decides who the model serves best. Average loss favours large groups and common patterns. To serve every group you need to change what the model optimises or what it can represent or how its outputs are used. That gives three families of fixes. Pre-processing changes the data the loss sees such as reweighting. In-processing changes the objective such as Group DRO or fairness constraints. Post-processing changes outputs such as thresholds. Always measure accuracy per group before and after because fixes often trade some overall accuracy for fairness.

![Dataset and Annotation Bias covered earlier being imbalance already present in the training data compared with Model Bias being new or amplified unfairness introduced by the training process itself](../images/model-bias/1785973831598-483175338.png)

*This comparison shows exactly how model bias is a distinct stage occurring during training rather than before it.*

### 3.3 Important components

- The training objective and whether it treats every group's loss fairly.
- Model capacity and features that decide whether different group patterns can be learnt.
- Decision thresholds and decoding settings that turn scores into outcomes.
- Per-group metrics such as worst-group accuracy and amplification that reveal model level bias.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Measure the training label rates and the group shares in the data.
> - Train the model and measure prediction rates and accuracy per group on a balanced test set.
> - Compare prediction skew with label skew to detect amplification and compare group accuracies to find underfit groups.
> - Apply a fix such as reweighting or a worst-group objective or group aware features or threshold adjustment.
> - Re-measure every group and overall accuracy and record the trade-off.

### 4.2 Internal processing

Inside training each example adds its loss to the total. When one group is 90 percent of the rows its errors dominate the gradient. The optimiser moves the weights to fix majority errors first. If the minority follows a different pattern the model cannot fit both with limited capacity so it chooses the majority. Shortcuts make this worse. A feature that predicts the label well for most rows gets a large weight even if it is meaningless for a small group. For LLMs greedy decoding adds another layer because it always picks the most common continuation which often is the stereotype.

![Training data with even a small existing imbalance feeds into model training the training process optimizing for overall accuracy across the whole training set checking if the model amplifies that small imbalance into a larger more extreme one the model reflecting the training data's imbalance proportionally if no amplification model bias making the original imbalance measurably worse if amplification occurs](../images/model-bias/1785973833232-463501084.png)

*This flow is exactly the practical process behind how training itself can turn a small data imbalance into a larger unfair one.*

### 4.3 Data flow

Data flows into training with group labels kept aside for evaluation. After training predictions on a stratified test set flow into a per-group report with amplification and worst-group accuracy. If the report fails the fairness standard from the Fairness Evaluation lesson the team picks a fix and retrains. The final report and chosen fix are stored with the model.

![Why understanding model bias matters beyond data alone including training amplifying a small data imbalance into a much larger more harmful one fixing the data alone sometimes not being enough the training process itself needing attention and completing the bias source chain from Dataset and Annotation Bias covered earlier](../images/model-bias/1785973835172-98784099.png)

*Recognizing these benefits together is exactly why the training process itself deserves its own dedicated bias review beyond just the data.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A training pipeline that handles model bias adds three pieces. A weighting or objective module in training that can apply group weights or Group DRO. A per-group evaluation step after training. A threshold or post-processing step that is versioned with the model. All three read the same group definitions so results stay consistent.

![Training data with some existing imbalance entering the training process optimization for overall accuracy unintentionally amplifying minority group errors the resulting model showing a bias gap larger than the original data imbalance training adjustments like reweighting helping reduce this amplification effect](../images/model-bias/1785973836780-881980962.png)

*This end-to-end view is exactly how the training process itself can amplify data imbalance and how adjustments like reweighting help correct it.*

### 5.2 Component interaction

- Annotation Bias in the previous lesson and Dataset Bias and Sampling Bias before it cover the data side.
- Toxicity Bias in the next lesson shows model bias in content moderation models.
- Gender Bias and Racial Bias later in this module apply these ideas to specific attributes in LLMs.
- Fairness Metrics at the end of the module defines the metrics used to judge each fix.

### 5.3 Scalability considerations

Reweighting and threshold changes add almost no training cost. Group DRO and constrained training need group labels for training data and may need several training runs to tune. For large LLMs bias fixes usually happen during fine-tuning and preference training rather than in pretraining.

### 5.4 Where it fits in production

Model bias checks run after every training run and before release. They are part of the fairness scorecard and the release gate from the Fairness Evaluation lesson. For LLM products they also run after prompt and decoding changes.

---

## 6. Examples

### 6.1 Beginner example

Bias amplification compares how skewed the predictions are with how skewed the training labels were. This example uses numbers in the spirit of the well known imSitu study. Training images of cooking show a woman 66 percent of the time but the model predicts a woman for 84 percent of cooking images.

```python
train_images_cooking = {"woman": 660, "man": 340}
predicted_cooking = {"woman": 840, "man": 160}

data_share = train_images_cooking["woman"] / sum(train_images_cooking.values())
pred_share = predicted_cooking["woman"] / sum(predicted_cooking.values())
print(f"share of cooking images with a woman in training data : {data_share:.2f}")
print(f"share of cooking predictions with a woman            : {pred_share:.2f}")
print(f"bias amplification                                    : {pred_share - data_share:+.2f}")
```

```text
share of cooking images with a woman in training data : 0.66
share of cooking predictions with a woman            : 0.84
bias amplification                                    : +0.18
```

### 6.2 Intermediate example

Reweighting is the simplest training level fix. scikit-learn's compute_sample_weight with the balanced option gives each group the same total weight. Here nine urban rows and one rural row each get a total weight of 5. Most scikit-learn models accept these values through the sample_weight argument of fit.

```python
import numpy as np
from sklearn.utils.class_weight import compute_sample_weight

groups = np.array(["urban"] * 9 + ["rural"] * 1)
weights = compute_sample_weight("balanced", groups)
for g in ["urban", "rural"]:
    w = weights[groups == g]
    print(f"{g}: count={len(w)} weight each={w[0]:.2f} total weight={w.sum():.1f}")
```

```text
urban: count=9 weight each=0.56 total weight=5.0
rural: count=1 weight each=5.00 total weight=5.0
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Researchers found in 2019 that Facebook's ad delivery system showed job ads to audiences skewed by gender and race even when advertisers chose neutral targeting. The skew came from the delivery model optimising for predicted engagement. After a 2022 settlement with the US Department of Justice Meta built a Variance Reduction System to reduce this skew in housing ad delivery. The data was not the only problem. The optimisation objective created the bias.

---

## 7. Code Implementation

### 7.1 Complete implementation

The script below shows model bias in a loan default model and three ways of training it. Urban repayment depends mostly on income and rural repayment mostly on repayment history. Rural applicants are only about 10 percent of the training data. The test set is balanced so both groups are measured fairly.

```python
import numpy as np
import pandas as pd
from sklearn.linear_model import LogisticRegression
from sklearn.utils.class_weight import compute_sample_weight


def make_data(n, rural_share, seed):
    rng = np.random.default_rng(seed)
    rural = rng.random(n) < rural_share
    income = rng.normal(0, 1, n)
    repayment_history = rng.normal(0, 1, n)
    score = np.where(rural, 0.3 * income + 1.2 * repayment_history, 1.2 * income + 0.3 * repayment_history)
    y = (score + rng.normal(0, 0.3, n) > 0).astype(int)
    X = np.column_stack([income, repayment_history])
    return X, y, np.where(rural, "rural", "urban")


def with_region(X, g):
    r = (g == "rural").astype(float)[:, None]
    return np.hstack([X, X * r, r])


def report(name, model, X, y, g):
    pred = model.predict(X)
    row = {"model": name}
    for group in ["urban", "rural"]:
        m = g == group
        row[f"{group}_acc"] = (pred[m] == y[m]).mean()
    row["worst_group_acc"] = min(row["urban_acc"], row["rural_acc"])
    row["acc_gap"] = row["urban_acc"] - row["rural_acc"]
    return row


X_train, y_train, g_train = make_data(5000, rural_share=0.10, seed=0)
X_test, y_test, g_test = make_data(20000, rural_share=0.50, seed=1)

share = (g_train == "rural").mean()
print(f"rural share in training data: {share:.2f}")

erm = LogisticRegression().fit(X_train, y_train)
weights = compute_sample_weight("balanced", g_train)
reweighted = LogisticRegression().fit(X_train, y_train, sample_weight=weights)

aware = LogisticRegression().fit(with_region(X_train, g_train), y_train, sample_weight=weights)

rows = [report("plain training", erm, X_test, y_test, g_test),
        report("group reweighting", reweighted, X_test, y_test, g_test)]
rows.append(report("reweighting + region terms", aware, with_region(X_test, g_test), y_test, g_test))
print(pd.DataFrame(rows).round(3).to_string(index=False))
print("coefficients plain      :", erm.coef_.round(2)[0])
print("coefficients reweighted :", reweighted.coef_.round(2)[0])
```

```text
rural share in training data: 0.11
                     model  urban_acc  rural_acc  worst_group_acc  acc_gap
            plain training      0.919      0.677            0.677    0.242
         group reweighting      0.804      0.811            0.804   -0.007
reweighting + region terms      0.923      0.918            0.918    0.005
coefficients plain      : [3.94 1.37]
coefficients reweighted : [1.83 1.88]
```

### 7.2 Code explanation

- make_data gives the two groups different true patterns. This mirrors real cases where one feature matters more for one group.
- Plain training puts a large weight on income because it fits urban rows. Rural accuracy is only 0.677 and the gap is 24 points.
- Group reweighting balances the loss. The gap closes but urban accuracy falls to 0.804 because one linear rule must now fit two patterns.
- Adding region interaction terms gives the model capacity to learn both patterns. With reweighting both groups reach about 0.92.
- The lesson is to check capacity and features as well as weights. Using group attributes as features must be legally allowed for your use case so check that first.

### 7.3 Best coding practices

- Evaluate on a test set with enough examples from every group.
- Track worst-group accuracy and amplification alongside overall accuracy.
- Try reweighting first because it is simple and cheap.
- Record the trade-off of every fix in the model card.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn accepts sample_weight in fit for most models and compute_sample_weight builds group weights.
- Fairlearn provides ExponentiatedGradient for training under fairness constraints and ThresholdOptimizer for post-processing.
- AI Fairness 360 includes reweighing and adversarial debiasing and reject option classification.
- PyTorch makes Group DRO and per-group loss weights straightforward in a custom training loop.

### 8.2 Frameworks

For LLMs the main tools are counterfactual data augmentation during fine-tuning and preference data that rewards unbiased answers. Evaluation sets such as BBQ check whether a fix worked. Prompt level instructions help a little but rarely remove bias learnt in pretraining.

### 8.3 Tools

Experiment trackers such as MLflow or Weights and Biases can log per-group metrics for each run. That makes it easy to compare reweighting and other fixes across runs.

### 8.4 When to use each

Use reweighting when groups are imbalanced. Use Group DRO when you care most about the worst group and have group labels. Use constraint based training when you must meet a specific fairness metric. Use threshold post-processing when you cannot retrain but check legal rules on group specific thresholds. Use counterfactual augmentation and preference tuning for LLMs.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches bias that remains after data fixes.
- Training level fixes such as reweighting are cheap and fast.
- Worst-group accuracy gives a clear single number to improve.
- Fixes can be versioned and tested like any other model change.

### 9.2 Drawbacks

- Many fixes trade some overall or majority group accuracy for fairness.
- Group DRO and constraints need group labels in the training data.
- Group specific thresholds may be legally restricted in some domains.
- Over-correction can create new problems as Google found when it paused Gemini image generation of people in 2024.

### 9.3 Trade-offs

The main trade-off is between average performance and worst-group performance. Reweighting a model with too little capacity lowers majority accuracy as the code shows. Adding capacity or better features can remove much of that trade-off. Always report both numbers so stakeholders can choose knowingly.

### 9.4 Common mistakes

- Assuming balanced data guarantees a fair model.
- Measuring only overall accuracy on a test set that mirrors the skewed training data.
- Applying a fix without re-measuring every group afterwards.
- Over-correcting so that outputs become inaccurate in a new direction.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to report per-group metrics and worst-group accuracy for every candidate model and to try simple fixes first. Model cards document which fix was applied and its trade-off.

### 10.2 Optimization techniques

Combine fixes. Reweight the data and add features that let the model learn group specific patterns and tune thresholds last. For LLMs combine counterfactual augmentation with preference tuning and then test with bias benchmarks.

### 10.3 Performance recommendations

Choose the fix based on what you can change. If you cannot retrain use post-processing. If you can retrain start with reweighting and capacity changes. Reserve heavier methods such as constrained training for high-stakes models.

---

## 11. Real Company Usage

### 11.1 Men also like shopping

Zhao and colleagues showed in 2017 that models trained on the imSitu dataset amplified gender bias. Cooking images were about 33 percent more likely to show women in the training data but the trained model pushed this disparity to about 68 percent.

### 11.2 Ad delivery at Meta

Ali and colleagues showed in 2019 that Facebook's ad delivery skewed audiences by gender and race through its optimisation. After a 2022 settlement with the US Department of Justice Meta deployed a Variance Reduction System for housing ads.

### 11.3 Stable Diffusion analysis

A 2023 Bloomberg analysis of thousands of Stable Diffusion images found that prompts for high paying jobs mostly produced lighter skinned men and prompts for low paying jobs produced darker skinned people more often than real workforce data would suggest.

### 11.4 Gemini image generation pause

In February 2024 Google paused Gemini's image generation of people after it produced historically inaccurate images while trying to show diversity. It is a reminder that bias fixes must be tested for over-correction.

### 11.5 Group DRO research

Sagawa and colleagues at Stanford showed in 2020 that standard training of large neural networks can have poor worst-group accuracy and that Group DRO with strong regularisation improves it substantially. Their Waterbirds benchmark is still widely used.

### 11.6 Dialect prejudice in LLMs

A 2024 Nature paper by Hofmann and colleagues found that language models showed covert negative stereotypes about speakers of African American English even when overt stereotypes had been reduced by human feedback training.

### 11.7 Production architecture

A typical production setup trains several candidate models with different fixes and logs per-group metrics for each. The release gate picks the candidate that meets the fairness standard with the best overall accuracy. The chosen fix and its trade-off are recorded in the model card.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train and compare fixes for a crop insurance claim approval model that must work for small and large farmers.

### 12.2 Step-by-step implementation

1. Simulate data where small farmers are 15 percent of rows and their claim outcome depends on different features.
2. Train a plain logistic regression and report accuracy per group and worst-group accuracy.
3. Retrain with balanced sample weights and report the same metrics.
4. Add group interaction features and retrain.
5. Write a short note on which model you would ship and why.

### 12.3 Production-ready approach

A production-ready version runs these candidates in the training pipeline and logs per-group metrics automatically. It picks the model through the fairness release gate and documents the trade-off in the model card.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is evaluating on a test split that has the same skew as training so the minority group has too few examples for a reliable accuracy. Another is passing sample weights to fit but forgetting them in cross validation or early stopping.

### 13.2 Debugging techniques

When a group has low accuracy look at its errors and the model's feature importance for that group. Check whether the group follows a different pattern that the model cannot represent. Compare prediction rates with label rates to see if training amplified skew.

### 13.3 Monitoring

Track worst-group accuracy and amplification for every model version. Alert if a new version improves overall accuracy while worst-group accuracy drops.

### 13.4 Logging

Log per-group metrics and the fix applied and its parameters with every training run.

### 13.5 Legal and privacy limits

Some fixes need group attributes during training or at decision time. Laws in many domains limit using protected attributes in decisions so check with legal teams before using them as features or thresholds. Store group labels used for training separately with restricted access.

### 13.6 Cost optimization

Reweighting and threshold tuning cost almost nothing. Group DRO and constrained training cost a few extra training runs. These are small compared with retraining after a public incident or a regulatory finding.

---

## 14. Summary

### 14.1 Key takeaways

- Model Bias is unfairness created or amplified by training and model design.
- Average loss training favours large groups and common patterns.
- Fixes are pre-processing and in-processing and post-processing.
- Measure worst-group accuracy and amplification before and after every fix.

### 14.2 Important points to remember

- Balanced data does not guarantee a fair model.
- Check model capacity and features as well as weights.
- Test fixes for over-correction.
- The next lesson covers Toxicity Bias where moderation models flag some groups' harmless text as toxic more often.

### 14.3 Quick revision

Model Bias is the unfairness that training itself creates or amplifies because average loss favours the majority and limited models pick majority patterns. Reweighting and worst-group objectives and better features and thresholds reduce it and per-group metrics show the trade-off. The next lesson covers Toxicity Bias a specific case where toxicity models treat some groups' language unfairly.

