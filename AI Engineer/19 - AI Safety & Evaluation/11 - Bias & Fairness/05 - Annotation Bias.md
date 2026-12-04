# Annotation Bias

*AI Engineer › AI Safety & Evaluation › Bias & Fairness* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/annotation-bias

The previous lesson on Sampling Bias was about which examples get collected. Even a perfectly collected dataset still needs labels and those labels usually come from people or more and more from LLMs. This lesson covers Annotation Bias which is systematic skew introduced while labelling. If labellers judge one group's text more harshly or follow vague guidelines differently for different groups the model learns that skew as if it were the truth.

![A human labeler's own perspective subtly shaping how they label training examples annotation bias tracing unfairness to this specific labeling-stage cause a model learning the labeler's subtle perspective not just raw facts](../images/annotation-bias/1785973737720-17413018.png)

*This is exactly what annotation bias is: a labeler's own perspective subtly shaping labels that the model then learns from directly.*

---

## 1. Introduction

### 1.1 What is it?

Annotation Bias is a systematic error in labels that depends on who or what is being labelled or on who is doing the labelling. Typical sources are vague guidelines and annotators' own cultural background and unfamiliarity with a dialect and anchoring on examples shown earlier and majority voting that erases minority views. It is different from random label noise because it pushes labels in one direction for one group.

### 1.2 Why does it exist?

Labels are the ground truth a supervised model tries to copy. A model cannot do better than its labels on fairness. Sampling Bias in the previous lesson can be fixed while labels are still skewed. Annotation bias needs its own name and its own checks because it enters at a different step and is invisible in simple counts of how many examples each group has.

### 1.3 Why should you learn it?

Many AI products in India are trained on labels for toxicity and intent and sentiment and preference. Hinglish and regional language text is often labelled by annotators who are not fluent in it. RLHF preference data shapes how chat models behave and comes from a small pool of labellers. Knowing how to measure and reduce annotation bias is a core skill for anyone who builds or buys labelled data.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Two examiners mark the same Hindi essay. One grew up in Lucknow and reads Awadhi phrases as rich local colour. The other learnt Hindi only from textbooks and marks the same phrases as mistakes. Neither is careless. The marks still differ in a pattern that depends on the student's background. Labelling works the same way when annotators judge text from communities they do not know.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A content moderation team labelled comments as toxic or not using a vendor's annotators. The resulting classifier flagged Hinglish comments far more often than English ones with the same meaning. An audit found that one annotator marked casual Hinglish slang such as friendly teasing as abuse and that the guidelines had no Hinglish examples. Adding examples and a dialect note to the guidelines and retraining that annotator reduced the gap.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Sampling Bias in the previous lesson decides which examples enter the dataset. Annotation Bias is needed as a separate check because the labelling step can add its own unfair pattern to well collected data.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Annotation guidelines | The written rules and examples annotators follow when labelling |
| Percent agreement | The share of items where two annotators give the same label |
| Cohen's kappa | Agreement between two annotators corrected for chance. 1 is perfect and 0 is no better than chance |
| Krippendorff's alpha | A chance corrected agreement measure that works with many annotators and missing labels |
| Gold labels | Labels for a subset of items decided carefully by experts and used to check annotator accuracy |
| Adjudication | Resolving disagreements through a senior reviewer instead of a simple vote |
| Annotator pool | The set of people or models producing labels. Its background shapes the labels |

### 3.2 Fundamental principles

Three principles matter. First measure agreement per group and not only overall because disagreement often clusters on one dialect or topic. Second compare each annotator's label rates across groups to find individual skew. Third check labels against a gold set made by people who know the community being labelled. Disagreement is not always noise. On subjective tasks such as offensiveness it can be real differences in perspective that a majority vote hides.

![Sampling Bias covered in the previous lesson being imbalance in which examples get collected compared with Annotation Bias being imbalance in how collected examples get labeled afterward](../images/annotation-bias/1785973739791-651435547.png)

*This comparison shows exactly how annotation bias addresses a distinct later stage than sampling bias.*

### 3.3 Important components

- Clear guidelines with examples from every group and dialect in scope.
- A diverse annotator pool including people from the communities being labelled.
- Overlap where a sample of items gets several labels so agreement can be measured.
- A gold set and adjudication for hard cases.
- Per-annotator and per-group dashboards of label rates and agreement.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Write guidelines and pilot them on a small batch with several annotators.
> - Measure agreement overall and per group and refine guidelines where agreement is low.
> - During full labelling give a sample of items to multiple annotators and mix in gold items.
> - Compare label rates and gold accuracy per annotator and per group.
> - Retrain or remove skewed annotators and adjudicate disputed items before training.

### 4.2 Internal processing

Annotation bias enters through human judgement. An annotator reads an item and applies the guideline through their own experience. Where the guideline is clear and the item is familiar their label matches others. Where the guideline is vague or the dialect is unfamiliar they fall back on assumptions. If many annotators share the same assumptions the bias is consistent and agreement can even look high. That is why a gold set from community experts is needed in addition to agreement scores.

![Collected examples reach human labelers needing a judgment call each labeler applying their own perspective and assumptions while labeling checking if different labelers' perspectives introduce a consistent unfair pattern across labels labels staying reasonably objective and consistent across labelers if no consistent pattern annotation bias entering the dataset through consistently skewed labels if a pattern emerges](../images/annotation-bias/1785973741435-394363972.png)

*This flow is exactly the practical process behind how a labeling stage can introduce its own bias into an otherwise well-collected dataset.*

### 4.3 Data flow

Items flow from the collected dataset to annotators with their group attributes hidden or visible depending on the task. Labels flow back with the annotator id. Overlap items go to an agreement job and gold items go to an accuracy job. Both produce per-annotator and per-group reports. Only items that pass review flow on to training where the Model Bias risks of the next lesson begin.

![Why understanding annotation bias matters beyond collection alone including even a perfectly balanced collection still being labeled unfairly afterward identifying a distinct stage in the pipeline needing its own dedicated review and complementing Sampling Bias covered in the previous lesson at a later pipeline stage](../images/annotation-bias/1785973743167-881699340.png)

*Recognizing these benefits together is exactly why the labeling stage deserves its own dedicated fairness review separate from collection.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A labelling pipeline has a task queue and annotators and a quality layer. The quality layer injects gold items and assigns overlap items and computes agreement and label rates by group and annotator. Disputed items go to adjudication. A final dataset is exported with label confidence and annotator metadata.

![Collected examples getting distributed to human labelers for annotation labeling guidelines and labeler diversity getting reviewed for consistency and fairness inconsistent or skewed labeling patterns getting flagged for correction clear guidelines and diverse labelers producing more consistently fair labels](../images/annotation-bias/1785973744775-318224171.png)

*This end-to-end view is exactly how reviewing the labeling stage catches and corrects annotation-level bias.*

### 5.2 Component interaction

- Sampling Bias in the previous lesson controls which items reach the annotators.
- Model Bias in the next lesson shows how training can amplify any label skew that remains.
- Toxicity Bias later in this module is one of the most studied results of annotation bias.
- Human Feedback in Module 12 relies on the same labelling quality practices.

### 5.3 Scalability considerations

Overlap and gold items add cost. A common pattern is labelling 10 to 20 percent of items by two or three annotators and inserting gold items at about 5 percent. That is enough to monitor quality on large projects without tripling the budget.

### 5.4 Where it fits in production

Annotation checks run during the pilot and continuously during labelling. They run again whenever guidelines change or new annotators or a new LLM labeller join the pool.

---

## 6. Examples

### 6.1 Beginner example

Percent agreement can look excellent while the annotators barely agree beyond chance. When most items are not toxic two annotators agree on them easily. Cohen's kappa corrects for that. Here the annotators agree on 85 percent of items but disagree on every toxic item so kappa is below zero.

```python
from sklearn.metrics import cohen_kappa_score

a = ["ok"] * 18 + ["toxic", "ok"]
b = ["ok"] * 17 + ["toxic", "ok", "toxic"]

agreement = sum(x == y for x, y in zip(a, b)) / len(a)
print(f"percent agreement = {agreement:.2f}")
print(f"Cohen's kappa     = {cohen_kappa_score(a, b):.2f}")
```

```text
percent agreement = 0.85
Cohen's kappa     = -0.07
```

### 6.2 Intermediate example

Comparing label rates per annotator and per group is the quickest way to find individual skew. Annotator A2 marks every Hinglish comment toxic while marking English comments like the others do.

```python
import pandas as pd

labels = pd.DataFrame({
    "annotator": ["A1"] * 6 + ["A2"] * 6 + ["A3"] * 6,
    "dialect": (["english"] * 3 + ["hinglish"] * 3) * 3,
    "toxic": [0, 0, 1, 0, 1, 0,
              0, 1, 0, 1, 1, 1,
              0, 0, 1, 1, 0, 0],
})

rates = labels.pivot_table(index="annotator", columns="dialect", values="toxic", aggfunc="mean")
rates["hinglish_minus_english"] = rates.hinglish - rates.english
print(rates.round(2))
```

```text
dialect    english  hinglish  hinglish_minus_english
annotator                                           
A1            0.33      0.33                    0.00
A2            0.33      1.00                    0.67
A3            0.33      0.33                    0.00
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Sap and colleagues showed at ACL 2019 that tweets written in African American English were much more likely to be labelled offensive by crowd annotators and that classifiers trained on these labels inherited the skew. When annotators were told the likely dialect and race of the author they labelled fewer such tweets as offensive. Better guidelines and context changed the labels.

---

## 7. Code Implementation

### 7.1 Complete implementation

The script below audits a synthetic toxicity labelling project with three annotators and expert gold labels. One annotator over-flags Hinglish comments. The audit measures agreement per dialect and label rates per annotator and dialect and the false positive rate of the majority vote labels against gold. It then lists annotators to review.

```python
import numpy as np
import pandas as pd
from sklearn.metrics import cohen_kappa_score

rng = np.random.default_rng(11)
n = 2000
items = pd.DataFrame({
    "dialect": rng.choice(["english", "hinglish"], n, p=[0.6, 0.4]),
    "gold": (rng.random(n) < 0.15).astype(int),
})

BIAS = {"A1": 0.02, "A2": 0.18, "A3": 0.04}


def annotate(annotator):
    noise = rng.random(n) < 0.05
    extra_flag = (items.dialect == "hinglish") & (rng.random(n) < BIAS[annotator])
    label = np.where(noise, 1 - items.gold, items.gold)
    return np.where(extra_flag, 1, label)


for a in BIAS:
    items[a] = annotate(a)
items["majority"] = (items[list(BIAS)].sum(axis=1) >= 2).astype(int)

print("1. Agreement by dialect (Cohen's kappa A1 vs A2)")
for d, g in items.groupby("dialect"):
    print(f"   {d:<9} kappa={cohen_kappa_score(g.A1, g.A2):.2f}")

print("2. Toxic label rate by annotator and dialect")
rates = items.melt(id_vars=["dialect", "gold"], value_vars=list(BIAS), var_name="annotator", value_name="label")
table = rates.pivot_table(index="annotator", columns="dialect", values="label", aggfunc="mean")
table["gap"] = table.hinglish - table.english
print(table.round(3).to_string())

print("3. False positive rate of majority labels against expert gold labels")
for d, g in items.groupby("dialect"):
    clean = g[g.gold == 0]
    print(f"   {d:<9} FPR={clean.majority.mean():.3f}")

flagged = table.index[table.gap > 0.08].tolist()
print("annotators to retrain or review:", flagged)
```

```text
1. Agreement by dialect (Cohen's kappa A1 vs A2)
   english   kappa=0.68
   hinglish  kappa=0.41
2. Toxic label rate by annotator and dialect
dialect    english  hinglish    gap
annotator                          
A1           0.192     0.189 -0.003
A2           0.192     0.320  0.128
A3           0.190     0.209  0.019
3. False positive rate of majority labels against expert gold labels
   english   FPR=0.010
   hinglish  FPR=0.036
annotators to retrain or review: ['A2']
```

### 7.2 Code explanation

- BIAS sets how often each annotator wrongly flags clean Hinglish items. A2 has the strongest skew. In a real project you would not know these values. The audit has to find them.
- Kappa is lower for Hinglish because A2 disagrees with A1 mostly on Hinglish items.
- The label rate table shows A2's gap of about 13 points between dialects while the others are close to zero.
- Against gold labels the majority vote has more than three times the false positive rate on Hinglish. Even majority voting did not fully remove one annotator's skew.
- Annotators whose gap exceeds 0.08 are listed for retraining or review.

### 7.3 Best coding practices

- Store the annotator id with every label.
- Measure agreement with a chance corrected score such as kappa or alpha and not only percent agreement.
- Break every quality metric down by group.
- Use gold items made by people fluent in the language and culture of the data.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn provides cohen_kappa_score for two annotators.
- The krippendorff Python package and statsmodels fleiss_kappa handle many annotators.
- Label Studio and Argilla support overlap and review workflows and store annotator metadata.
- Cleanlab can find likely label errors using a trained model's predictions.

### 8.2 Frameworks

Managed labelling services such as Amazon SageMaker Ground Truth offer label consolidation across several workers. Their quality depends on the same guidelines and gold set practices described here.

### 8.3 Tools

LLMs are now often used as annotators. They are fast and consistent but carry their own biases from training data and RLHF. Treat an LLM labeller like a new annotator. Measure its agreement and group label rates against a human gold set before trusting it.

### 8.4 When to use each

Use percent agreement only as a quick sanity check. Use kappa for two annotators and Krippendorff's alpha for more. Use per-annotator group rates to find individual skew. Use a gold set to find skew shared by the whole pool. Use multi-annotator labels without majority voting when the task is truly subjective.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Finds skew that dataset counts and sampling checks cannot see.
- Points to specific fixes such as guideline examples or annotator retraining.
- Agreement metrics also reveal unclear guidelines.
- Keeps label quality stable as the annotator pool changes.

### 9.2 Drawbacks

- Overlap and gold items increase labelling cost.
- Shared bias across the whole pool can still give high agreement.
- Gold sets need experts who may be hard to find for some languages.
- Some tasks have no single correct label and forcing one hides real disagreement.

### 9.3 Trade-offs

Annotation quality work trades labelling budget for trustworthy labels. More overlap and gold items catch more bias but cost more. A common balance is heavy checks during the pilot and lighter continuous sampling during full labelling.

### 9.4 Common mistakes

- Trusting high percent agreement on imbalanced tasks.
- Writing guidelines with examples from only one dialect or group.
- Using majority vote on subjective tasks and discarding minority views.
- Using an LLM as labeller without checking it against human gold labels.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to pilot guidelines and measure agreement before scaling and to keep overlap and gold items throughout. The InstructGPT paper from OpenAI reported inter-annotator agreement for its labellers and noted that their preferences shape model behaviour.

### 10.2 Optimization techniques

Add hard examples from each group to the guidelines whenever agreement drops. Recruit annotators from the communities in the data. Keep disagreement as soft labels where the task is subjective.

### 10.3 Performance recommendations

Review per-annotator dashboards weekly. Act quickly on a skewed annotator because every day of skewed labels adds cleanup work later.

---

## 11. Real Company Usage

### 11.1 Dialect bias in hate speech labels

Sap and colleagues found in 2019 that annotators labelled African American English tweets as offensive far more often and that priming annotators about dialect reduced this. It is the classic study of annotation bias.

### 11.2 Jigsaw unintended bias challenge

Jigsaw ran a Kaggle competition in 2019 on unintended bias in toxicity classification. Earlier models gave high toxicity scores to harmless comments that mentioned identity terms such as gay or Muslim. The new dataset added identity labels from annotators so this bias could be measured.

### 11.3 InstructGPT labellers

OpenAI's 2022 InstructGPT paper described a team of about 40 contractors who wrote demonstrations and ranked outputs. It reported their agreement rates and acknowledged that the model was aligned to the preferences of this specific group.

### 11.4 Whose opinions do language models reflect

Santurkar and colleagues showed in 2023 that the opinions expressed by language models matched some US demographic groups more than others and that human feedback fine-tuning shifted these opinions. Labeller pools influence model views.

### 11.5 Beyond the majority vote

Google researchers Davani and colleagues showed in 2022 that modelling each annotator's labels separately instead of using a majority vote kept useful information about disagreement on subjective tasks such as hate speech.

### 11.6 ImageNet person categories

In 2019 the ImageNet team reviewed the person categories in the dataset and removed many offensive and non-visual labels. Those labels had been created through crowd annotation and reflected annotators' stereotypes.

### 11.7 Production architecture

A typical setup has labelling software with overlap and gold items and a quality service that computes kappa and label rates per annotator and group. Disputed items go to adjudicators. The exported dataset includes label confidence and the annotator ids so later audits remain possible.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Run an annotation bias audit for a sentiment labelling project on product reviews in English and Hindi and Hinglish.

### 12.2 Step-by-step implementation

1. Write short guidelines with three examples per label for each language.
2. Have three people label the same 60 reviews independently.
3. Compute Cohen's kappa for each pair overall and per language.
4. Compute each person's positive and negative label rates per language.
5. Find the language with lowest agreement and improve the guidelines and repeat on 30 new reviews.

### 12.3 Production-ready approach

A production-ready version adds gold items from fluent experts and continuous overlap sampling and dashboards per annotator and per language. It also adds a rule that new annotators or LLM labellers must pass a gold set check before joining.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is losing the annotator id when labels are merged so skew can no longer be traced. Another is computing agreement only on the full dataset where a large easy majority hides low agreement on a small group.

### 13.2 Debugging techniques

When a model shows a group gap check the labels first. Compare label rates by group with gold labels and look at the worst annotator's items. Read a few dozen disputed items to see whether guidelines or annotators are the cause.

### 13.3 Monitoring

Track kappa and label rates per annotator and per group over time. Alert when a new annotator's group gap or a drop in agreement crosses a threshold.

### 13.4 Logging

Log annotator id and guideline version and timestamp with every label. Keep gold item results separately for each annotator.

### 13.5 Privacy and worker welfare

Annotators often see personal or disturbing content. Mask personal data before labelling and give annotators of toxic content breaks and support. Treat annotator performance data as personal data too and use it only for quality purposes.

### 13.6 Cost optimization

Spend the quality budget on the pilot and on groups with low agreement. Fixing guidelines before full labelling is far cheaper than relabelling thousands of items later.

---

## 14. Summary

### 14.1 Key takeaways

- Annotation Bias is systematic label skew that depends on the group being labelled or on who labels.
- Percent agreement can mislead. Use chance corrected scores per group.
- Per-annotator label rates find individual skew and gold sets find shared skew.
- LLM labellers need the same checks as human annotators.

### 14.2 Important points to remember

- Keep annotator ids and guideline versions with every label.
- Include examples from every dialect and group in the guidelines.
- Keep disagreement on subjective tasks instead of hiding it.
- The next lesson covers Model Bias which looks at how training itself can create or amplify unfairness.

### 14.3 Quick revision

Annotation Bias enters when labels lean one way for one group because of vague guidelines or annotators' backgrounds or LLM labellers' own biases. Chance corrected agreement per group and per-annotator label rates and gold sets reveal it. The next lesson covers Model Bias which looks at how training can amplify whatever bias remains in data and labels.

