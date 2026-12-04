# Domain Adaptation

*AI Engineer › Deep Learning Fundamentals › Transfer Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/domain-adaptation

The previous lesson covered frozen layers that keep some parts of a model fixed while training others. This lesson covers domain adaptation that adapts a model to a shifted data distribution.

![A model trained on one domain adapted to perform well on a related domain working despite the domain shift](../images/domain-adaptation/1785843951490-995464890.png)

*This is exactly what domain adaptation does: it helps a model trained in one setting perform well in a different but related one.*

---

## 1. Introduction

### 1.1 What is it?

Domain adaptation adjusts a model trained on one data distribution called the source domain so it performs well on a different but related distribution called the target domain.

### 1.2 Why does it exist?

Domain adaptation exists because a model trained on one type of data often performs poorly when the real-world data it faces later looks noticeably different.

### 1.3 Why should you learn it?

Domain adaptation is essential whenever training data does not perfectly match real-world conditions that happens often in practical machine learning deployments.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A driver used to city roads needs some adjustment time before driving comfortably on highways even though both are still driving. Domain adaptation gives a model this same adjustment period when moving from one type of data to a related but different type.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team trains a model on data from one region but needs it to work well in a different region with different patterns. Domain adaptation adjusts the model using a small amount of target region data without needing to collect an entirely new large dataset.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without domain adaptation a model trained on one distribution could fail badly when facing a different one even if the two domains are conceptually similar.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Source domain | The data distribution a model was originally trained on |
| Target domain | The different but related data distribution the model needs to perform well on |
| Domain shift | The difference in patterns between the source and target domains |
| Covariate shift | The inputs change but the rule from input to label stays the same. Example: phone photos replace scanner images of the same documents |
| Label shift | The share of each class changes. Example: fraud is 0.1 percent in one market and 1 percent in another |
| Supervised adaptation | Adapting with a small set of labelled target examples |
| Unsupervised adaptation | Adapting with only unlabelled target data which is the common real situation |
| Domain adaptive pretraining | Continuing the original self supervised pretraining on unlabelled target domain text before fine-tuning on the task |

### 3.2 Fundamental principles

A model learns patterns from the source domain. Once deployed it may face a target domain where those patterns look different. Its accuracy then drops even though the task is the same. The fix depends on what target data you have. With a few labelled target examples you fine-tune on them. With only unlabelled target data you align the two domains. You can continue pretraining on target text or make the source and target features look alike. One simple check comes first. Train a classifier to tell source rows from target rows. If it can do this easily the shift is real and large.

![A model trained on source domain data being deployed on a target domain with different patterns and performance dropping without domain adaptation](../images/domain-adaptation/1785773792773-513513698.png)

*This drop in performance is exactly the problem that domain adaptation is designed to fix.*

### 3.3 Important components

- Source domain data used for the original training or pretraining.
- A smaller amount of target domain data used to guide adaptation.
- An adaptation process that adjusts the model toward the target domain.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start with a model trained on source domain data.
> - Gather a smaller amount of labeled or unlabeled target domain data.
> - Adapt the model using this target domain data often through further fine-tuning.
> - Evaluate the adapted model specifically on target domain performance.

### 4.2 Internal processing

Domain adaptation reuses the fine-tuning machinery from earlier lessons but aims at a different goal. The task stays the same and only the data distribution changes. Common methods fall into four groups. Continued fine-tuning on a few labelled target examples. Domain adaptive pretraining where a language model keeps doing masked language modelling on unlabelled target text. Feature alignment where per domain normalisation or a matching loss pulls source and target features together. And adversarial training such as DANN from Ganin and Lempitsky in 2015. There a gradient reversal layer trains the feature extractor to fool a domain classifier so the learned features stop revealing which domain an input came from.

### 4.3 Data flow

Source domain data and target domain data flow into the adaptation process together guiding the model toward strong performance on the target domain specifically.

![Source domain data and a small amount of target domain data flowing into the adaptation process producing a model that performs well on the target domain](../images/domain-adaptation/1785773794232-124390791.png)

*This combination of source and target domain data is what allows domain adaptation to succeed with only a limited amount of target data.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers adapting a model to a new data distribution. The next lesson covers parameter efficient fine-tuning training only a small number of extra parameters.

![This lesson covering adapting a model to a new data distribution and the next lesson covering training only a small number of extra parameters](../images/domain-adaptation/1785773795586-446546427.png)

*Parameter efficient fine-tuning covered next is often used as the actual mechanism behind domain adaptation in modern systems.*

### 5.2 Component interaction

- Domain adaptation often relies on the frozen-layer techniques from the previous lesson. Refitting only the head on target data is a cheap first try.
- It builds on the fine-tuning process covered two lessons earlier.
- Parameter efficient fine-tuning covered next offers a lightweight way to keep one small adapter per domain on top of one shared base model.

### 5.3 Scalability considerations

Domain adaptation usually needs far less target domain data than training a new model from scratch would require making it a scalable way to handle new domains.

### 5.4 Where it fits in production

Production systems use domain adaptation when a model moves to a new setting. A new hospital a new language market or a new camera are typical cases. It also helps when live data drifts away from the training data over time. Drift monitoring tells you when adaptation is needed.

---

## 6. Examples

### 6.1 Beginner example

Adapting a classifier to a shifted domain with only 40 labelled target examples. The source and target data below share the same task but the target inputs are moved in feature space. The code first measures the shift with a domain classifier. Then it keeps the source model frozen and refits only a small head on its scores using the 40 target labels. That is the frozen layers idea from the previous lesson applied to a new domain.

```python
import numpy as np
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import cross_val_score

rng = np.random.default_rng(0)
n_features = 100
direction = rng.normal(0, 1, n_features)
direction /= np.linalg.norm(direction)
drift = rng.normal(0, 1, n_features)
drift -= drift @ direction * direction
drift /= np.linalg.norm(drift)

def make_domain(n, offset, skew):
    y = rng.integers(0, 2, n)
    X = rng.normal(0, 1, (n, n_features)) + np.outer(2 * y - 1, direction) * 1.5
    X = X + offset * (direction + skew * drift)
    return X, y

Xs, ys = make_domain(5000, offset=0.0, skew=0.0)
Xt, yt = make_domain(5000, offset=1.2, skew=2.0)
Xt_few, yt_few = Xt[:40], yt[:40]
Xt_test, yt_test = Xt[40:], yt[40:]

source_model = LogisticRegression(max_iter=1000).fit(Xs, ys)
print(f"source model on source data: {source_model.score(Xs, ys):.3f}")
print(f"source model on target data: {source_model.score(Xt_test, yt_test):.3f}")

X_dom = np.vstack([Xs, Xt_test])
d = np.r_[np.zeros(len(Xs)), np.ones(len(Xt_test))]
auc = cross_val_score(LogisticRegression(max_iter=1000), X_dom, d, cv=5, scoring="roc_auc").mean()
print(f"domain classifier AUC: {auc:.3f}")

score_few = source_model.decision_function(Xt_few).reshape(-1, 1)
score_test = source_model.decision_function(Xt_test).reshape(-1, 1)
adapted_head = LogisticRegression().fit(score_few, yt_few)
print(f"source model + head refit on 40 target labels: {adapted_head.score(score_test, yt_test):.3f}")

target_only = LogisticRegression(max_iter=1000).fit(Xt_few, yt_few)
print(f"trained on 40 target labels only: {target_only.score(Xt_test, yt_test):.3f}")
```

Output:

```text
source model on source data: 0.941
source model on target data: 0.797
domain classifier AUC: 0.958
source model + head refit on 40 target labels: 0.910
trained on 40 target labels only: 0.867
```

A domain classifier AUC near 0.5 would mean the domains look the same. Here it is 0.958 so the shift is large and accuracy falls from 0.941 to 0.797. Reusing the source model and refitting only its head beats training from scratch on the same 40 labels. The same idea applies to a sentiment model trained on movie reviews and moved to product reviews.

### 6.2 Intermediate example

Unsupervised adaptation with no target labels at all. A very simple and strong baseline is to normalise each domain with its own statistics. Here each domain is centred on its own mean before training and prediction. For deep networks the same idea is called AdaBN. You recompute BatchNorm statistics on target data. A camera model trained on daytime photos can use this to handle darker nighttime photos.

```python
import numpy as np
from sklearn.linear_model import LogisticRegression

rng = np.random.default_rng(0)
n_features = 100
direction = rng.normal(0, 1, n_features)
direction /= np.linalg.norm(direction)
drift = rng.normal(0, 1, n_features)
drift -= drift @ direction * direction
drift /= np.linalg.norm(drift)

def make_domain(n, offset, skew):
    y = rng.integers(0, 2, n)
    X = rng.normal(0, 1, (n, n_features)) + np.outer(2 * y - 1, direction) * 1.5
    X = X + offset * (direction + skew * drift)
    return X, y

Xs, ys = make_domain(5000, offset=0.0, skew=0.0)
Xt, yt = make_domain(5000, offset=1.2, skew=2.0)

def center(X):
    return X - X.mean(axis=0)

plain = LogisticRegression(max_iter=1000).fit(Xs, ys)
print(f"no adaptation, target accuracy: {plain.score(Xt, yt):.3f}")

aligned = LogisticRegression(max_iter=1000).fit(center(Xs), ys)
print(f"per-domain centering, target accuracy: {aligned.score(center(Xt), yt):.3f}")
```

Output:

```text
no adaptation, target accuracy: 0.798
per-domain centering, target accuracy: 0.926
```

Not a single target label was used. This works here because the shift is mostly a change in the mean of the inputs. When the shift is more complex teams move to methods like DANN or domain adaptive pretraining.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team with a BERT classifier trained on general English moves to Indian legal documents. They first continue masked language model pretraining on unlabelled judgments. Then they fine-tune on a few thousand labelled examples. Gururangan and others showed in the 2020 paper Don't Stop Pretraining that this two step recipe improves results across biomedical computer science news and review domains.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete domain adaptive pretraining script. It continues BERT's masked language modelling on unlabelled target domain text which here is clinical notes. It then loads the adapted body with a new classification head ready for normal fine-tuning on labelled target data. In practice the unlabelled corpus has thousands to millions of sentences.

```python
from datasets import Dataset
from transformers import (
    AutoModelForMaskedLM,
    AutoModelForSequenceClassification,
    AutoTokenizer,
    DataCollatorForLanguageModeling,
    Trainer,
    TrainingArguments,
)

checkpoint = "google-bert/bert-base-uncased"
tokenizer = AutoTokenizer.from_pretrained(checkpoint)

unlabelled_target_text = [
    "Patient presented with chest pain radiating to the left arm",
    "ECG showed ST elevation in leads II III and aVF",
    "Started on aspirin clopidogrel and a statin",
    "HbA1c was 8.2 percent suggesting poor glycaemic control",
    "Advised a low salt diet and review after two weeks",
    "Troponin I was raised at the six hour mark",
]
corpus = Dataset.from_dict({"text": unlabelled_target_text})
corpus = corpus.map(lambda b: tokenizer(b["text"], truncation=True, max_length=128), batched=True, remove_columns=["text"])

mlm_model = AutoModelForMaskedLM.from_pretrained(checkpoint)
collator = DataCollatorForLanguageModeling(tokenizer=tokenizer, mlm_probability=0.15)

dapt_args = TrainingArguments(
    output_dir="./dapt-medical",
    learning_rate=5e-5,
    num_train_epochs=3,
    per_device_train_batch_size=8,
    report_to="none",
)
Trainer(model=mlm_model, args=dapt_args, train_dataset=corpus, data_collator=collator).train()
mlm_model.save_pretrained("./dapt-medical/final")
tokenizer.save_pretrained("./dapt-medical/final")

classifier = AutoModelForSequenceClassification.from_pretrained("./dapt-medical/final", num_labels=2)
print(type(classifier).__name__, "ready for fine-tuning on labelled target data")
```

### 7.2 Code explanation

- DataCollatorForLanguageModeling masks 15 percent of tokens at random. The model learns to predict them which teaches it the vocabulary and style of the target domain without any labels.
- remove_columns drops the raw text so the collator receives only token ids.
- save_pretrained writes the adapted body and tokenizer to one folder.
- Loading that folder with AutoModelForSequenceClassification keeps the adapted encoder and adds a new random classifier head. transformers prints which weights are missing and which are unused and that is expected here.

### 7.3 Best coding practices

- Use a low learning rate during domain adaptation to avoid losing useful source domain knowledge.
- Evaluate separately on both source and target domain data to confirm the adaptation did not hurt general performance too much.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers for domain adaptive pretraining and continued fine-tuning.
- ADAPT a scikit-learn compatible Python library with feature based instance based and parameter based adaptation methods.
- Transfer Learning Library from Tsinghua University which offers PyTorch implementations of DANN CDAN and other deep adaptation methods.

### 8.2 Frameworks

Standard deep learning frameworks support domain adaptation through continued training without requiring specialized infrastructure in most cases.

### 8.3 Tools

Drift tools such as Evidently compare feature distributions between a reference dataset and live data. A simple domain classifier AUC like the one in the example above is often the quickest single number for how far apart two domains are.

### 8.4 When to use each

Use simple continued fine-tuning when domains are only mildly different. Use specialized domain adaptation techniques when the domain shift is severe.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Requires much less target domain data than training a new model from scratch.
- Keeps useful general knowledge from the source domain while adjusting to new patterns.

### 9.2 Drawbacks

- Very large domain shifts can still be difficult to overcome with limited target domain data.
- Adapting too aggressively toward the target domain can hurt performance on the original source domain.

### 9.3 Trade-offs

More target domain data usually leads to better adaptation but that data can be costly or difficult to collect especially for niche target domains.

### 9.4 Common mistakes

- Assuming a model trained on one domain will automatically generalize to a very different one.
- Using too high a learning rate during adaptation erasing valuable knowledge from the source domain.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice measures domain shift before choosing a method. Teams first try the cheapest fixes. These are refitting the head per domain normalisation or a short fine-tune on a few hundred labelled target examples. Heavier methods come only when those are not enough.

### 10.2 Optimization techniques

Use a low learning rate and limited training epochs during domain adaptation to avoid overwriting useful source domain knowledge.

### 10.3 Performance recommendations

Track performance on both source and target domain test sets ensuring the adapted model remains broadly useful.

---

## 11. Real Company Usage

### 11.1 Allen Institute for AI

Researchers at AI2 published Don't Stop Pretraining in 2020. Continued pretraining of RoBERTa on domain text and on task text gave consistent gains across four domains and eight classification tasks.

### 11.2 Biomedical NLP

BioBERT continued BERT pretraining on PubMed abstracts and PMC articles. It improved biomedical named entity recognition relation extraction and question answering over the original BERT.

### 11.3 Finance

FinBERT adapted BERT to financial text by further pretraining on financial communications. It is widely used for financial sentiment analysis.

### 11.4 Google

Google's Med-PaLM models adapted a general large language model to medical question answering through instruction prompt tuning on medical data.

### 11.5 Research benchmarks

The WILDS benchmark from Stanford collects real distribution shifts such as tumour images from different hospitals and satellite images from different regions to test adaptation methods.

### 11.6 Practical pattern

A common production pattern is one shared base model plus a small adapted head or adapter per region language or customer.

### 11.7 Production architecture

A typical production system monitors for domain shift then triggers a domain adaptation process to keep model performance steady over time.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Adapt a sentiment classifier trained on one type of review text to perform well on a different type of review text.

### 12.2 Step-by-step implementation

1. Train or load a classifier on a source domain dataset.
2. Evaluate its performance directly on a different target domain dataset without adaptation.
3. Fine-tune the model on a small amount of labeled target domain data.
4. Compare performance before and after domain adaptation.

### 12.3 Production-ready approach

A production-ready approach continuously monitors for domain shift and triggers adaptation automatically once performance drops below an acceptable threshold.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is evaluating the adapted model on a target test set that overlaps with the target data used for adaptation. Another is normalising the target data with source statistics when the method expects per domain statistics. A third is ignoring label shift. If the class balance in the new market differs the decision threshold usually needs to move even when the features look the same.

### 13.2 Debugging techniques

Compare model performance on source versus target domain test sets to quantify exactly how much domain shift is affecting results.

### 13.3 Monitoring

Continuously monitor production data for signs of drift away from the original training distribution.

### 13.4 Logging

Log which domain adaptation dataset and strategy were used for each adapted model version for reproducibility.

### 13.5 Security

Review target domain data carefully before adaptation since it may come from a different less controlled source than the original training data.

### 13.6 Cost optimization

Domain adaptation is usually far cheaper than training a new model from scratch since it reuses most of the source domain knowledge.

---

## 14. Summary

### 14.1 Key takeaways

- Domain adaptation adjusts a model trained on one distribution to perform well on a different related distribution.
- It typically needs far less target domain data than training a new model from scratch.
- Monitoring for domain shift helps catch performance drops early in production.

### 14.2 Important points to remember

- Measure the shift first. A domain classifier that easily separates source from target is a clear warning.
- With few target labels refit the head or fine-tune gently. With none use per domain normalisation domain adaptive pretraining or adversarial methods.
- The next lesson covers parameter efficient fine-tuning training only a small number of extra parameters.

### 14.3 Quick revision

Domain adaptation adjusts a model trained on a source domain so it performs well on a related but different target domain usually with only a small amount of target data. The next lesson covers parameter efficient fine-tuning a lightweight way to adapt models by training only a small number of extra parameters.

