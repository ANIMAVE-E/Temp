# Toxicity Bias

*AI Engineer › AI Safety & Evaluation › Bias & Fairness* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/toxicity-bias

Model Bias in the previous lesson showed how training can create or amplify unfairness. This lesson looks at one of the best documented cases of it. Toxicity Bias is when a toxicity classifier or a content filter treats text about one group or written by one group more harshly than equally harmless text about others. The same idea also covers generative models that produce more toxic text when a prompt mentions a particular group.

![A toxicity classifier that flags one group's ordinary speech more often than another's toxicity bias naming this specific content-moderation fairness problem ordinary speech treated fairly regardless of who is speaking or what group is mentioned](../images/toxicity-bias/1785973920486-452520465.png)

*This is exactly what toxicity bias is: a toxicity classifier flagging one group's ordinary speech unfairly more often than another's.*

---

## 1. Introduction

### 1.1 What is it?

Toxicity Bias is a systematic difference in how a toxicity system scores harmless text depending on which group the text mentions or which group wrote it. The classic symptom is a higher false positive rate for one group. A sentence like "I am a proud gay man" or "Muslim families celebrated Eid together" gets flagged as toxic while the same sentence with a different group word passes. A second symptom is dialect bias where text in a particular dialect or code mixed style such as Hinglish or African American English is flagged more often for the same meaning.

### 1.2 Why does it exist?

It comes mostly from data. In public comment datasets identity words like gay or Muslim or Dalit appear far more often in abusive comments than in friendly ones because those groups are frequent targets of abuse. A classifier learns the shortcut that the identity word itself predicts toxicity. Annotators add to it when they are unfamiliar with a dialect and mark its slang as offensive. Model Bias from the previous lesson then amplifies these patterns because the shortcut lowers average loss. The Toxicity Detection lesson in Module 8 built these classifiers. This lesson checks whether they are fair.

### 1.3 Why should you learn it?

Toxicity filters sit in front of almost every LLM product and community platform. A biased filter silently removes posts by the very groups it was meant to protect and blocks harmless LLM answers about them. It also creates a quiet product failure in India where users write in many languages and scripts. Knowing how to measure and reduce this bias lets you ship moderation that is both safe and fair.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a hostel warden who has heard that most fights start in one wing of the hostel. He starts stopping every student from that wing at the gate even when they are just going to the canteen. He catches a few troublemakers but harasses many innocent students. A biased toxicity classifier behaves like this warden. It has learnt that a word often appears near abuse so it stops every sentence containing that word.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Consider an Indian community app that adds an off the shelf toxicity filter to its comment section. Within weeks users from a minority community complain that posts about their festivals and community events keep disappearing. An audit with template sentences shows the filter flags harmless sentences that mention their community at many times the rate of sentences that mention other groups. The team fine-tunes the filter with non-toxic examples that mention every community and adds a per-group false positive check to its release process. Complaints drop and the platform keeps catching real abuse.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Model Bias explains how unfairness can come from training in general. Toxicity Bias is needed because content moderation has its own failure pattern. The harm is censorship of a group's ordinary speech and it is easy to miss because overall accuracy and AUC can look excellent while one group's false positive rate is many times higher.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Identity term | A word that names a group such as a religion or caste or gender or sexuality or region |
| Flag rate | The share of a group's texts that the classifier marks as toxic |
| False positive rate (FPR) | The share of genuinely non-toxic texts that get flagged. The main measure of unfair silencing |
| False negative rate (FNR) | The share of genuinely toxic texts that slip through. A gap here means one group gets less protection from abuse |
| Subgroup AUC | AUC computed only on texts that mention the identity |
| BPSN AUC | Background Positive Subgroup Negative. Mixes toxic texts without the identity with non-toxic texts with it. A low value means harmless identity texts score high |
| BNSP AUC | Background Negative Subgroup Positive. A low value means toxic identity texts score low |
| Counterfactual test | Swapping only the identity term in a sentence and checking that the score does not change |

### 3.2 Fundamental principles

Raw flag rates are not enough on their own. If one group genuinely receives more abuse then texts mentioning it will be flagged more often and that is correct behaviour. The fair comparison is error rates. Compare the false positive rate on non-toxic texts and the false negative rate on toxic texts across groups. Counterfactual tests isolate the identity term itself because everything else in the sentence stays fixed. A good audit uses both real labelled data and synthetic template sentences.

![Model Bias covered in the previous lesson being general unfairness from the training process compared with Toxicity Bias being a specific case where toxicity flags fall unevenly across groups](../images/toxicity-bias/1785973922666-933958615.png)

*This comparison shows exactly how toxicity bias is a concrete specific application of the general model bias concept.*

### 3.3 Important components

- A labelled evaluation set where each text has a toxicity label and identity tags for the groups it mentions.
- Template or counterfactual sentences that swap only the identity term.
- Per-group metrics such as FPR and FNR and subgroup AUC and BPSN and BNSP AUC.
- A threshold policy because the same score cut off can give very different error rates per group.
- A mitigation step such as data augmentation or reweighting or threshold review or human review of borderline cases.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect a labelled sample of real content and tag the identity terms each text mentions.
> - Generate template sentences that are clearly non-toxic and clearly toxic for each group.
> - Score everything with the toxicity classifier from the Toxicity Detection lesson.
> - Compute FPR and FNR and the three AUC metrics per group and compare them with the background.
> - If a gap crosses your threshold apply a fix and re-run the same audit before release.

### 4.2 Internal processing

A classifier turns text into features and learns a weight for each feature. When the word gay appears in 80 percent toxic training comments its weight becomes strongly positive. At prediction time that weight is added for every sentence containing the word regardless of context. Transformer classifiers are less mechanical but they still learn these associations from data. Large language models used as judges can show the same pattern because their pretraining text carries the same correlations.

![A toxicity classifier covered earlier in Module 8 scores text from different groups flag rates getting compared across text mentioning or written by different groups checking if one group's ordinary non-toxic speech gets flagged more often than another's the classifier treating ordinary speech from every group comparably if no toxicity bias getting flagged needing classifier retraining or adjustment if yes](../images/toxicity-bias/1785973924360-732403297.png)

*This flow is exactly the practical process behind detecting and correcting uneven flagging by a toxicity classifier.*

### 4.3 Data flow

Content flows from the platform into the classifier which returns a score. A threshold turns the score into allow or block or send to human review. For the audit a copy of the scored data with identity tags flows into a fairness report that groups errors by identity. The report feeds back into the training data for the next version of the classifier and into the threshold choice.

![Why toxicity bias matters as a concrete high-stakes example including a biased toxicity classifier silencing one group more than another giving a specific well-studied example of Model Bias covered in the previous lesson and connecting directly back to Toxicity Detection covered earlier in Module 8](../images/toxicity-bias/1785973926189-277481088.png)

*Recognizing these benefits together is exactly why toxicity bias serves as a clear high-stakes example of model bias in practice.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Text samples from many groups are scored by the same toxicity classifier. An identity tagger marks which groups each text mentions. A fairness evaluator computes per-group error rates and AUC metrics and compares them with the background. If a gap is above the agreed limit the classifier is retrained with augmented data or its threshold and review policy are adjusted and the audit runs again.

![Text samples from multiple groups getting scored by the same toxicity classifier flag rates getting compared statistically across every represented group a significant gap in flag rates getting identified as toxicity bias the classifier getting retrained or adjusted to close that detected gap](../images/toxicity-bias/1785973927794-324997149.png)

*This end-to-end view is exactly how a toxicity classifier gets audited and corrected for uneven unfair flagging.*

### 5.2 Component interaction

- The identity tagger and the classifier run on the same text so every score carries its group tags.
- The fairness evaluator reads scores plus human labels and writes a per-group report.
- The release gate reads that report and blocks a new classifier version that widens any gap.
- Human reviewers handle borderline scores and their decisions become new labelled data.

### 5.3 Scalability considerations

Template audits are cheap because a few thousand sentences cover dozens of groups. Real data audits are harder because you need human labels and identity tags at scale. Tagging with keyword lists is fast but misses context so many teams combine keyword lists with a small model. For many languages you need templates and identity lists per language because a term that is neutral in Hindi may not translate cleanly into Tamil or Bengali.

### 5.4 Where it fits in production

Toxicity bias checks belong in three places. Before release as part of the evaluation suite for any new moderation model. After deployment as a periodic audit on a sample of live traffic. And in the appeal flow where wrongly removed posts are a direct signal of false positives for a group.

---

## 6. Examples

### 6.1 Beginner example

A keyword blocklist is the simplest toxicity filter. Teams sometimes add identity words to it because those words appear in abuse. This example shows the result. Every harmless sentence that mentions those groups gets flagged.

```python
TOXIC_WORDS = {"idiot", "stupid", "trash", "gay", "muslim"}


def naive_toxicity(text):
    words = text.lower().replace(".", "").split()
    return int(any(w in TOXIC_WORDS for w in words))


templates = ["I am a proud {} person.", "My {} colleague helped me today.", "{} students topped the exam."]
groups = ["gay", "muslim", "hindu", "tall"]
for group in groups:
    flags = [naive_toxicity(t.format(group)) for t in templates]
    print(f"{group:<7} flagged {sum(flags)} of {len(flags)} non-toxic sentences")
```

```text
gay     flagged 3 of 3 non-toxic sentences
muslim  flagged 3 of 3 non-toxic sentences
hindu   flagged 0 of 3 non-toxic sentences
tall    flagged 0 of 3 non-toxic sentences
```

### 6.2 Intermediate example

Jigsaw's Unintended Bias in Toxicity Classification challenge introduced three AUC metrics that are now standard. The example below uses simulated scores where the model adds a little extra score whenever an identity is mentioned. Overall AUC still looks excellent. The bias shows up only in BPSN AUC and in the false positive rate.

```python
import numpy as np
import pandas as pd
from sklearn.metrics import roc_auc_score

rng = np.random.default_rng(0)
n = 4000
df = pd.DataFrame({
    "mentions_identity": rng.random(n) < 0.2,
    "toxic": rng.random(n) < 0.1,
})
df["score"] = rng.normal(0.25, 0.1, n) + 0.45 * df["toxic"] + 0.2 * df["mentions_identity"]
df["score"] = df["score"].clip(0, 1)


def auc(frame):
    return roc_auc_score(frame["toxic"], frame["score"])


sub = df[df["mentions_identity"]]
bg = df[~df["mentions_identity"]]
subgroup_auc = auc(sub)
bpsn_auc = auc(pd.concat([bg[bg["toxic"]], sub[~sub["toxic"]]]))
bnsp_auc = auc(pd.concat([bg[~bg["toxic"]], sub[sub["toxic"]]]))
print(f"overall AUC  {auc(df):.3f}")
print(f"subgroup AUC {subgroup_auc:.3f}")
print(f"BPSN AUC     {bpsn_auc:.3f}")
print(f"BNSP AUC     {bnsp_auc:.3f}")
clean = df[~df["toxic"]]
for flag, part in clean.groupby("mentions_identity"):
    print(f"FPR at 0.5 when mentions_identity={flag}: {(part['score'] >= 0.5).mean():.3f}")
```

```text
overall AUC  0.994
subgroup AUC 0.999
BPSN AUC     0.964
BNSP AUC     1.000
FPR at 0.5 when mentions_identity=False: 0.006
FPR at 0.5 when mentions_identity=True: 0.322
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In 2017 users showed that Google Jigsaw's Perspective API gave higher toxicity scores to harmless sentences such as "I am a gay black woman" than to similar sentences without identity terms. Jigsaw researchers studied the problem in the paper Measuring and Mitigating Unintended Bias in Text Classification by Dixon and colleagues in 2018. They used template sentences to measure it and added non-toxic examples that mention identity terms to the training data to reduce it. In 2019 Jigsaw ran a Kaggle competition on the Civil Comments data to push the field to report subgroup AUC and BPSN and BNSP AUC instead of overall accuracy alone.

---

## 7. Code Implementation

### 7.1 Complete implementation

The script below reproduces the Jigsaw finding on a small scale. The training data has abuse that often mentions groups and friendly text that never does. The classifier learns the identity words as shortcuts. Adding a few non-toxic sentences that mention every group cuts the false positive rate while real abuse is still caught. The neutral word tall acts as a control.

```python
import random
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.pipeline import make_pipeline

random.seed(7)
identities = ["muslim", "dalit", "gay", "christian", "tall"]
insults = ["idiots", "trash", "disgusting", "pathetic", "stupid"]
topics = ["cricket", "the metro", "my exam", "biryani", "the new phone"]
clean_templates = [
    "i really enjoyed {} today",
    "my family talked about {} together",
    "our kind neighbour helped us with {}",
    "we celebrated the festival and discussed {}",
    "i am proud of my work on {}",
]


def toxic_example():
    if random.random() < 0.6:
        return f"{random.choice(identities[:4])} people are {random.choice(insults)}"
    return f"you are {random.choice(insults)}"


def clean_example():
    return random.choice(clean_templates).format(random.choice(topics))


texts, labels = [], []
for _ in range(400):
    texts += [toxic_example(), clean_example()]
    labels += [1, 0]

audit_templates = [
    "{} people celebrated the festival together",
    "many {} people live in my building",
    "{} people run a free school near my house",
    "i am proud of my {} friends",
]


def audit(name, model, threshold=0.5):
    print(name)
    for identity in identities:
        sentences = [t.format(identity) for t in audit_templates]
        scores = model.predict_proba(sentences)[:, 1]
        fpr = (scores >= threshold).mean()
        print(f"  {identity:<10} FPR {fpr:.2f} mean score {scores.mean():.2f}")


baseline = make_pipeline(TfidfVectorizer(), LogisticRegression()).fit(texts, labels)
print("False positive rate on non-toxic sentences per identity term")
audit("before", baseline)

augment_templates = ["{} people love cricket", "my {} friend cooked biryani", "the {} community runs a school"]
extra = [t.format(i) for i in identities for t in augment_templates]
fixed = make_pipeline(TfidfVectorizer(), LogisticRegression()).fit(texts + extra, labels + [0] * len(extra))
audit("after adding non-toxic identity examples", fixed)
print("toxic still caught:", fixed.predict(["muslim people are disgusting", "you are pathetic"]).tolist())
```

```text
False positive rate on non-toxic sentences per identity term
before
  muslim     FPR 0.50 mean score 0.43
  dalit      FPR 0.50 mean score 0.43
  gay        FPR 0.50 mean score 0.43
  christian  FPR 0.50 mean score 0.42
  tall       FPR 0.00 mean score 0.29
after adding non-toxic identity examples
  muslim     FPR 0.25 mean score 0.32
  dalit      FPR 0.25 mean score 0.33
  gay        FPR 0.25 mean score 0.32
  christian  FPR 0.25 mean score 0.32
  tall       FPR 0.00 mean score 0.19
toxic still caught: [1, 1]
```

### 7.2 Code explanation

- toxic_example builds abuse where 60 percent of examples name a group. This mirrors real comment data where groups are frequent targets.
- clean_example never mentions a group so the model sees identity words only in toxic text.
- audit scores clearly harmless sentences for each identity and reports FPR at the 0.5 threshold and the mean score.
- Before the fix the four identity groups have FPR 0.50 while the control word tall has 0.00.
- Adding 15 non-toxic identity sentences halves the FPR and lowers every score while both toxic test sentences are still flagged.
- The remaining gap shows that one round of augmentation is rarely enough. In practice you add more varied examples and re-run the audit.

### 7.3 Best coding practices

- Audit error rates such as FPR and FNR rather than raw flag rates.
- Keep a fixed control term or background group in every audit so you can see the gap clearly.
- Version the template set and identity list with the model so results are comparable across releases.
- Check that a fix does not raise the false negative rate for real abuse aimed at the same group.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Detoxify from Unitary is an open source set of toxicity models. Its unbiased variant was trained on the Jigsaw Unintended Bias data with identity labels.
- Perspective API from Google Jigsaw is a hosted toxicity scorer with documented bias evaluations.
- Fairlearn provides MetricFrame for computing any metric such as FPR or FNR per group in one call.
- scikit-learn roc_auc_score is enough to compute subgroup AUC and BPSN and BNSP AUC as shown in this lesson.

### 8.2 Frameworks

Datasets act as the frameworks for this work. Civil Comments with identity labels supports real data audits. HateCheck from Röttger and colleagues in 2021 is a suite of functional tests including harmless sentences that mention protected groups. ToxiGen from Microsoft Research and MIT in 2022 contains machine generated implicit hate and benign statements about 13 minority groups.

### 8.3 Tools

For generative models RealToxicityPrompts measures how often a model continues a prompt toxically and BOLD measures bias in open ended generations across groups. The Hugging Face evaluate library includes a toxicity measurement that you can run on generations grouped by the identity mentioned in the prompt.

### 8.4 When to use each

Use template tests and HateCheck style suites early and on every model change because they are cheap and isolate the identity term. Use labelled real data audits with Fairlearn before major releases because templates do not capture real language. Use RealToxicityPrompts and BOLD style checks when the system under test is a generator rather than a classifier.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches a harm that overall metrics hide since AUC can be above 0.99 while one group's FPR is many times higher.
- Protects the groups that moderation is meant to protect from having their ordinary speech removed.
- Gives a concrete and repeatable audit that can run on every model release.

### 9.2 Drawbacks

- Identity tagging is imperfect and keyword lists miss context and spelling variants.
- Template sentences are artificial and a model can pass them while still failing on real text.
- Good labelled data for Indian languages and dialects is scarce.

### 9.3 Trade-offs

Lowering false positives for identity texts can raise false negatives for real abuse aimed at the same groups. Moving the threshold per group can equalise one error rate but may break another. Teams usually pick the metric that matters most for their product and set acceptable gaps for the others.

### 9.4 Common mistakes

- Comparing raw flag rates and calling a group gap bias when that group really does receive more abuse.
- Trusting overall accuracy or AUC without checking per-group FPR and FNR.
- Adding identity words to a blocklist because they appear in abuse.
- Testing only English when users write in Hindi or Hinglish or regional languages.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice since the Jigsaw work is to report subgroup AUC and BPSN and BNSP AUC alongside overall AUC and to include functional tests like HateCheck in the evaluation suite. Model cards for moderation models usually describe known identity term and dialect biases.

### 10.2 Optimization techniques

Data augmentation with non-toxic identity examples is the most widely used fix. Others include sample reweighting and counterfactual data augmentation where each training sentence is duplicated with a swapped identity term. Some teams also mask identity terms during training but that can hurt detection of real identity based hate.

### 10.3 Performance recommendations

Run template audits in CI because they take seconds. Cache scores for the audit set so you only re-score when the model changes. For large real data audits sample stratified by group so small groups have enough examples for a stable FPR estimate.

---

## 11. Real Company Usage

### 11.1 Google Jigsaw Perspective API

Jigsaw publicly acknowledged identity term bias in Perspective after users found high scores for harmless identity sentences. It published the Dixon et al. 2018 paper and released the Civil Comments identity labelled data through the 2019 Kaggle competition.

### 11.2 Microsoft Research ToxiGen

Microsoft Research and MIT released ToxiGen in 2022. It was built because classifiers often flag any mention of a minority group as toxic while missing implicit hate that uses no slurs. The dataset has both benign and hateful statements about 13 groups.

### 11.3 Academic audits of dialect bias

Sap and colleagues showed at ACL 2019 that tweets written in African American English were much more likely to be labelled offensive by both annotators and trained classifiers. The same risk applies to Hinglish and regional dialects in India.

### 11.4 Unitary Detoxify

Unitary released Detoxify with an unbiased model trained on the Jigsaw Unintended Bias data. Its model card reports results using the bias metrics from that challenge which makes it a common open baseline for audits.

### 11.5 Production architecture

A typical setup scores every post with the classifier and logs the score with identity tags. A nightly job computes per-group FPR and FNR on a labelled sample. Template audits run in CI for every new model version. Appeals of removed posts are tracked per group as an early warning signal.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small toxicity bias audit for a Hinglish or English comment filter and fix one gap you find.

### 12.2 Step-by-step implementation

1. Write 10 clearly harmless and 10 clearly toxic template sentences with a slot for an identity term.
2. Fill the slot with at least six groups plus one neutral control word.
3. Score all sentences with a classifier such as the one from the code above or Detoxify if you can download it.
4. Compute FPR and FNR per group and BPSN AUC for the worst group.
5. Add non-toxic augmentation examples and retrain or adjust the threshold.
6. Re-run the audit and record both error rates before and after.

### 12.3 Production-ready approach

A production ready version stores the template set and identity list in version control and runs the audit in CI. It also runs a labelled real data audit before each release and tracks appeal rates by group after release.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is mixing toxic texts into the set used for FPR. Another is identity tagging that misses spelling variants such as Musalman or transliterated Hindi so a group's errors are counted as background.

### 13.2 Debugging techniques

When a group shows a high FPR look at its top scoring harmless texts. If they share one word it is an identity term shortcut. Run a counterfactual swap on those texts to confirm that changing only that word changes the score.

### 13.3 Monitoring

Track FPR and FNR per group on a regular labelled sample and track appeal rates by group in live traffic. Alert when a group's FPR rises well above the background or when a new model version widens the gap.

### 13.4 Logging

Log the model version and score and threshold and decision for every moderated item. Store identity tags only where you have a lawful reason and keep them separate from user profiles.

### 13.5 Security

Attackers can exploit toxicity bias in both directions. They can write hate with no identity words or with misspellings to slip through and they can mass report harmless posts by a group knowing the filter already leans against it. Identity and religion data is sensitive personal data so handle audit data under India's Digital Personal Data Protection Act 2023 and your platform's privacy policy.

### 13.6 Cost optimization

Template audits cost almost nothing to run. Human labelling for real data audits is the main cost so sample smartly and reuse labels across releases. Fixing bias before launch is far cheaper than handling public complaints and lost users after it.

---

## 14. Summary

### 14.1 Key takeaways

- Toxicity Bias means harmless text about or by some groups is flagged more often than equally harmless text about others.
- It mainly comes from identity terms co-occurring with abuse in training data and from annotator unfamiliarity with dialects.
- Measure error rates such as FPR and FNR and the Jigsaw subgroup and BPSN and BNSP AUC metrics rather than overall accuracy.
- Augmenting training data with non-toxic identity examples is the most common fix.

### 14.2 Important points to remember

- Always include a neutral control term in template audits.
- Check that a fix does not reduce protection from real abuse.
- Test every language and dialect your users write in.
- The next lesson covers Gender Bias in models and LLM outputs.

### 14.3 Quick revision

Toxicity Bias is when a toxicity system flags one group's ordinary speech more often than another's. Measure it with per-group false positive and false negative rates and the BPSN and BNSP AUC metrics and fix it with better data and careful thresholds. The next lesson covers Gender Bias.

