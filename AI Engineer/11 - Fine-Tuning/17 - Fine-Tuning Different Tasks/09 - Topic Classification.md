# Topic Classification

*AI Engineer › Fine-Tuning › Fine-Tuning Different Tasks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/topic-classification

The previous lesson covered intent classification which detects what a user wants to do. This lesson covers topic classification which detects what a text is about such as business or health or sports. The big new idea is that one text can belong to several topics at once. That changes the model's output layer and loss and evaluation.

![A news article or document fine-tuned to detect its subject matter predicting the correct topic category](../images/topic-classification/1785872693476-80281815.png)

*This is exactly what topic classification does: it trains a model to detect what subject matter a piece of text covers predicting the correct topic category.*

---

## 1. Introduction

### 1.1 What is it?

Topic classification fine-tuning trains a model to assign subject labels to documents such as news articles and support documents and research papers and videos with transcripts. When each document gets exactly one topic it is ordinary single-label classification with softmax. When a document can have several topics it is multi-label classification. Each topic gets its own sigmoid probability and the model is trained with binary cross entropy.

### 1.2 Why does it exist?

Content platforms and newsrooms and enterprise document stores hold far more items than people can tag by hand. Topics power browsing sections and search filters and recommendations and access rules. Manual tagging is slow and inconsistent between editors. A fine-tuned topic classifier tags every new item in milliseconds with the same rules each time.

### 1.3 Why should you learn it?

Topic classification is where you meet multi-label problems most often in practice. The same tools apply to many other tasks such as tagging support tickets with several product areas or labelling a policy document with several compliance categories. Learning sigmoid outputs and per-label thresholds and micro and macro F1 here prepares you for all of them.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A librarian at a college library in Pune catalogues a new book on the economics of cricket broadcasting. It belongs on the sports list and the business list. Forcing it into one section would hide it from half the readers who need it. Multi-label topic classification lets a model tag a text with every subject it really covers just as a librarian adds several subject headings.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A regional news app publishes 3,000 articles a day in English and Hindi. Editors tag them by hand and tags vary: one editor tags a UPI story as business and another as technology. The team fine-tunes a multi-label classifier on two years of edited articles after cleaning the tags. Each article now gets consistent topic tags within seconds of publishing and editors only review low-confidence ones.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The classification lesson assumed exactly one label per text and intent classification added thresholds and fallbacks. Topic classification adds multi-label outputs. Softmax forces labels to compete for one unit of probability. Real documents often cover several topics so each label needs its own independent probability.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Topic | The subject a text is about such as business or health |
| Topic taxonomy | The agreed list of topics and possibly sub-topics such as sports then cricket |
| Single-label | Exactly one topic per text and trained with softmax and cross entropy |
| Multi-label | Any number of topics per text and trained with one sigmoid per topic and binary cross entropy |
| Multi-hot vector | The label format for multi-label training such as [1, 0, 0, 1, 0] |
| Per-label threshold | The probability above which a topic is assigned. It can differ per topic |
| Micro and macro F1 | F1 pooled over all label decisions and F1 averaged equally over topics |

### 3.2 Fundamental principles

Intent is about what the user wants and topic is about what the content covers. Three principles guide topic work. First decide early whether the task is single-label or multi-label because it changes the head and loss and metrics. Second the taxonomy must be stable and documented. Overlapping topics such as tech and gadgets cause inconsistent labels. Third multi-label models need a decision rule. A plain 0.5 threshold can leave some documents with no topic at all. The intermediate example shows exactly that.

![Intent classification detecting what action someone wants compared with topic classification detecting what subject a text covers](../images/topic-classification/1785872695860-435260805.png)

*This comparison is exactly why topic classification and intent classification though both classification tasks serve different practical purposes.*

### 3.3 Important components

- A topic taxonomy with definitions and examples and possibly a hierarchy.
- Labelled documents: single topic or multi-hot labels from editors or past tags after cleaning.
- A classifier head: softmax for single-label or sigmoid per topic for multi-label (problem_type="multi_label_classification" in Transformers).
- A decision rule: per-label thresholds plus always keep the top topic if none pass.
- Evaluation: micro and macro F1 and per-topic precision and recall and exact match.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define the taxonomy and decide single-label or multi-label.
> - Clean historical tags by merging synonyms and dropping retired topics. Convert them to multi-hot vectors.
> - Train a one-vs-rest TF-IDF baseline.
> - Fine-tune a transformer with a multi-label head and binary cross entropy.
> - Tune thresholds per topic on validation data. Evaluate micro and macro F1 and then deploy with a top-label fallback.

### 4.2 Internal processing

The text goes through the backbone and is pooled to one vector as before. For multi-label the head still outputs one logit per topic. A sigmoid is applied to each logit separately so every topic gets a probability between 0 and 1 that does not depend on the others. Binary cross entropy treats each topic as its own yes or no question and averages the loss. When you set problem_type to multi_label_classification the Transformers model uses BCEWithLogitsLoss and expects float multi-hot labels.

![Documents labeled with topic used to fine-tune with cross-entropy loss model learning language patterns tied to each topic categorizing new documents](../images/topic-classification/1785872697439-968989911.png)

*This flow is exactly how topic classification fine-tuning teaches a model to reliably identify subject matter.*

### 4.3 Data flow

Typical news topics are business and politics and sports and technology and health and entertainment. Real taxonomies are often hierarchical such as sports then cricket then IPL. Long documents need care. Most encoders read 512 tokens so teams classify the title and opening paragraphs or split the document into chunks and combine chunk probabilities by taking the maximum or the mean.

![Common topic categories including sports politics and technology and business health and entertainment](../images/topic-classification/1785872699524-899740629.png)

*This is exactly the kind of broad subject-matter category set topic classification is typically trained to recognize.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

New documents arrive from a CMS or document store. The text is trimmed to title plus lead or split into chunks. The multi-label classifier returns a probability per topic. Per-topic thresholds and a top-label fallback produce the final tags. Tags are written back to the content store and used for sections and search filters and recommendations. Editor corrections are logged.

![A base model plus topic-labeled documents fine-tuned with a classification head for topic deployed for automatic content organization](../images/topic-classification/1785872701058-809624292.png)

*This end-to-end view is exactly how topic classification fine-tuning fits into building a practical content organization system.*

### 5.2 Component interaction

- The classification lesson covers single-label training. The intent-classification lesson covers thresholds and fallbacks which reappear here per topic.
- The cross-entropy-loss lesson in Module 9 explains the softmax loss. Multi-label uses binary cross entropy per label instead.
- The next lesson covers token tasks where a label is assigned to every token instead of the whole text.

### 5.3 Scalability considerations

Topic classification runs once per document so even large archives are cheap to tag. Re-tagging the whole archive after a taxonomy change is the expensive part. Keep the taxonomy versioned and plan bulk re-tagging jobs for when it changes.

### 5.4 Where it fits in production

Topic classifiers power news sections and content recommendations and ad targeting by content category and routing of documents to the right team. They are often combined with embedding search: the classifier gives coarse topics and embeddings find similar items.

---

## 6. Examples

### 6.1 Beginner example

The beginner example shows why multi-label needs sigmoid and not softmax. The same logits give probabilities that must share one unit under softmax and independent probabilities under sigmoid. Only sigmoid lets an article be both business and sports.

```python
import torch

topics = ["business", "health", "politics", "sports", "technology"]
logits = torch.tensor([2.1, -3.0, -1.5, 1.8, -2.2])

softmax = logits.softmax(-1)
sigmoid = logits.sigmoid()
print("softmax:", [round(x, 2) for x in softmax.tolist()], "sum", round(float(softmax.sum()), 2))
print("sigmoid:", [round(x, 2) for x in sigmoid.tolist()])
print("single-label pick:", topics[int(softmax.argmax())])
print("multi-label picks:", [t for t, p in zip(topics, sigmoid) if p >= 0.5])
```

Output:

```text
softmax: [0.56, 0.0, 0.02, 0.41, 0.01] sum 1.0
sigmoid: [0.89, 0.05, 0.18, 0.86, 0.1]
single-label pick: business
multi-label picks: ['business', 'sports']
```

### 6.2 Intermediate example

The intermediate example uses the small headline dataset below. Save it as news.py. It trains a one-vs-rest TF-IDF baseline. With so little data no topic reaches 0.5 probability, so a plain threshold leaves every headline with no topic. Adding the top label as a fallback fixes the empty predictions.

```python
TOPICS = ["business", "health", "politics", "sports", "technology"]
TRAIN = [
    ("Sensex closes 600 points higher as bank stocks rally", ["business"]),
    ("RBI keeps repo rate unchanged for the fourth time", ["business"]),
    ("Tata Motors reports record quarterly profit", ["business"]),
    ("Startup funding in India falls for second straight quarter", ["business"]),
    ("Dengue cases rise in Delhi after heavy monsoon", ["health"]),
    ("New vaccine for cervical cancer added to national programme", ["health"]),
    ("Doctors warn about rising diabetes among young adults", ["health"]),
    ("Hospitals told to keep oxygen stocks ready for winter", ["health"]),
    ("Parliament passes new data protection bill", ["politics", "technology"]),
    ("Election Commission announces dates for state polls", ["politics"]),
    ("Opposition walks out over farm law debate", ["politics"]),
    ("Chief minister announces cabinet reshuffle", ["politics"]),
    ("India beat Australia by six wickets in Mumbai", ["sports"]),
    ("Neeraj Chopra wins gold with a throw of 89 metres", ["sports"]),
    ("Kerala Blasters sign new striker for ISL season", ["sports"]),
    ("Hockey team qualifies for Olympic semi final", ["sports"]),
    ("ISRO launches communication satellite from Sriharikota", ["technology"]),
    ("New smartphone chip promises longer battery life", ["technology"]),
    ("UPI crosses ten billion transactions in a month", ["technology", "business"]),
    ("Cricket board signs record media rights deal worth crores", ["sports", "business"]),
    ("Health ministry launches app for digital health records", ["health", "technology"]),
    ("Government announces subsidy for semiconductor plants", ["politics", "technology", "business"]),
    ("Sports ministry orders fitness tests for all national athletes", ["sports", "health", "politics"]),
    ("AI startup raises funding to build Indian language models", ["technology", "business"]),
]
TEST = [
    ("Nifty hits all time high on strong foreign inflows", ["business"]),
    ("Malaria cases fall sharply in Odisha", ["health"]),
    ("Prime minister meets state governors on flood relief", ["politics"]),
    ("Mumbai Indians win the IPL final in a last ball thriller", ["sports"]),
    ("Telecom companies raise mobile tariffs by fifteen percent", ["business", "technology"]),
    ("Football club launches fitness app for fans", ["sports", "technology"]),
]
```

```python
import numpy as np
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import f1_score
from sklearn.multiclass import OneVsRestClassifier
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import MultiLabelBinarizer

from news import TEST, TOPICS, TRAIN

mlb = MultiLabelBinarizer(classes=TOPICS)
y_train = mlb.fit_transform([t for _, t in TRAIN])
y_test = mlb.transform([t for _, t in TEST])

model = make_pipeline(TfidfVectorizer(), OneVsRestClassifier(LogisticRegression(C=10, max_iter=1000)))
model.fit([h for h, _ in TRAIN], y_train)
probs = model.predict_proba([h for h, _ in TEST])

threshold_only = (probs >= 0.5).astype(int)
with_top1 = threshold_only.copy()
with_top1[np.arange(len(probs)), probs.argmax(axis=1)] = 1

for name, pred in [("threshold only", threshold_only), ("threshold + top label", with_top1)]:
    empty = int((pred.sum(axis=1) == 0).sum())
    print(f"{name:22} micro F1 {f1_score(y_test, pred, average='micro', zero_division=0):.2f}  empty predictions {empty}")
for (headline, gold), row in zip(TEST, with_top1):
    print([str(t) for t in mlb.classes_[row == 1]], "<-", headline, "| true:", gold)
```

Output:

```text
threshold only         micro F1 0.00  empty predictions 6
threshold + top label  micro F1 0.57  empty predictions 0
['business'] <- Nifty hits all time high on strong foreign inflows | true: ['business']
['health'] <- Malaria cases fall sharply in Odisha | true: ['health']
['politics'] <- Prime minister meets state governors on flood relief | true: ['politics']
['sports'] <- Mumbai Indians win the IPL final in a last ball thriller | true: ['sports']
['sports'] <- Telecom companies raise mobile tariffs by fifteen percent | true: ['business', 'technology']
['health'] <- Football club launches fitness app for fans | true: ['sports', 'technology']
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A video platform tags uploaded talks with topics from a 60-item taxonomy using the title and description and the first part of the transcript. The model is multi-label with per-topic thresholds tuned to 90 percent precision. Talks where no topic passes keep only their top topic and go to a review queue. Tags feed category pages and the recommender.

---

## 7. Code Implementation

### 7.1 Complete implementation

The complete example fine-tunes GPT-2 with LoRA as a multi-label topic classifier. It uses problem_type="multi_label_classification" and multi-hot float labels and sigmoid probabilities with a top-label fallback.

```python
import torch
from peft import LoraConfig, TaskType, get_peft_model
from transformers import AutoModelForSequenceClassification, AutoTokenizer

from news import TEST, TOPICS, TRAIN

torch.manual_seed(0)
tok = AutoTokenizer.from_pretrained("gpt2")
tok.pad_token = tok.eos_token
model = AutoModelForSequenceClassification.from_pretrained(
    "gpt2",
    num_labels=len(TOPICS),
    problem_type="multi_label_classification",
    id2label=dict(enumerate(TOPICS)),
    label2id={t: i for i, t in enumerate(TOPICS)},
)
model.config.pad_token_id = tok.pad_token_id
lora = LoraConfig(task_type=TaskType.SEQ_CLS, r=8, lora_alpha=16, target_modules=["c_attn"], fan_in_fan_out=True)
model = get_peft_model(model, lora)

def multi_hot(topics):
    return [1.0 if t in topics else 0.0 for t in TOPICS]

def predict(headlines, threshold=0.5):
    model.eval()
    with torch.no_grad():
        enc = tok(headlines, padding=True, return_tensors="pt")
        probs = model(**enc).logits.sigmoid()
    results = []
    for p in probs:
        chosen = [t for t, x in zip(TOPICS, p) if x >= threshold] or [TOPICS[int(p.argmax())]]
        results.append(chosen)
    return results

optimizer = torch.optim.AdamW([p for p in model.parameters() if p.requires_grad], lr=2e-3)
for epoch in range(15):
    model.train()
    order = torch.randperm(len(TRAIN)).tolist()
    for start in range(0, len(order), 6):
        rows = [TRAIN[i] for i in order[start:start + 6]]
        enc = tok([h for h, _ in rows], padding=True, return_tensors="pt")
        labels = torch.tensor([multi_hot(t) for _, t in rows])
        loss = model(**enc, labels=labels).loss
        loss.backward()
        optimizer.step()
        optimizer.zero_grad()
    if (epoch + 1) % 5 == 0:
        print(f"epoch {epoch + 1} BCE loss {loss.item():.3f}")

exact = 0
for (headline, gold), pred in zip(TEST, predict([h for h, _ in TEST])):
    exact += sorted(pred) == sorted(gold)
    print(pred, "<-", headline, "| true:", gold)
print(f"exact match: {exact}/{len(TEST)}")
```

Output:

```text
epoch 5 BCE loss 0.380
epoch 10 BCE loss 0.061
epoch 15 BCE loss 0.010
['business'] <- Nifty hits all time high on strong foreign inflows | true: ['business']
['health'] <- Malaria cases fall sharply in Odisha | true: ['health']
['health'] <- Prime minister meets state governors on flood relief | true: ['politics']
['sports'] <- Mumbai Indians win the IPL final in a last ball thriller | true: ['sports']
['business'] <- Telecom companies raise mobile tariffs by fifteen percent | true: ['business', 'technology']
['sports', 'technology'] <- Football club launches fitness app for fans | true: ['sports', 'technology']
exact match: 4/6
```

### 7.2 Code explanation

- problem_type="multi_label_classification" switches the loss to binary cross entropy with logits. Labels must be float multi-hot vectors which is what multi_hot builds.
- predict applies a sigmoid per topic and keeps every topic above the threshold. If none pass it keeps the top one.
- Four of six headlines get exactly the right topics including the two-topic football app headline. The telecom headline gets business but misses technology. The prime minister headline is tagged health. With only four politics examples the model has not yet learned that meetings of leaders signal politics.
- Twenty-four headlines are only enough to show the mechanics. Real topic classifiers train on thousands of documents per topic.

### 7.3 Best coding practices

- Decide single-label or multi-label before labelling and keep it consistent.
- Store labels as lists of topics and convert to multi-hot vectors in one place.
- Tune thresholds per topic on validation data and always keep a fallback so no document is left untagged.
- Report micro F1 and macro F1 together because rare topics only show up in macro F1.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers supports multi-label heads through problem_type. PEFT adds LoRA. scikit-learn provides MultiLabelBinarizer and OneVsRestClassifier and f1_score.
- Datasets: AG News (four news topics) and 20 Newsgroups for single-label practice. Reuters RCV1 is a classic multi-label news corpus.

### 8.2 Frameworks

fastText from Meta is still a strong fast baseline for topic classification on large datasets. SetFit works when you have few labelled examples per topic. Zero-shot classification with an NLI model such as facebook/bart-large-mnli can bootstrap labels before you have any training data.

### 8.3 Tools

BERTopic and similar tools discover topics in unlabelled text by clustering embeddings. They are useful for designing a taxonomy before you label. Labelling tools such as Label Studio support multi-label tasks.

### 8.4 When to use each

Use zero-shot or embedding similarity when you have no labels yet. Use a TF-IDF or fastText baseline for very large volumes. Use a fine-tuned transformer when topics are subtle or overlap and you have labelled data.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Consistent automatic tags for every document at low cost.
- Multi-label output reflects real documents that cover several subjects.
- Probabilities per topic allow precise per-topic thresholds.

### 9.2 Drawbacks

- Taxonomy changes require relabelling and retraining.
- Rare topics have few examples and lower recall.
- Long documents need truncation or chunking.

### 9.3 Trade-offs

Broad topics are easy to learn and label but give coarse results. Fine-grained hierarchical topics are more useful but need much more data. Many teams predict a broad topic first and then a sub-topic within it.

### 9.4 Common mistakes

- Using softmax for a multi-label problem so only one topic can ever win.
- Using one fixed 0.5 threshold for all topics and leaving documents untagged.
- Training on historical tags without merging synonyms and retired topics.
- Reporting only micro F1 which hides poor rare-topic performance.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice keeps a versioned taxonomy with definitions. It uses multi-hot labels for multi-topic content and per-topic thresholds and reports micro F1 and macro F1 and per-topic recall.

### 10.2 Optimization techniques

Use class weights or pos_weight in binary cross entropy for rare topics. Classify title plus lead for long articles or aggregate chunk predictions.

### 10.3 Performance recommendations

Evaluate on recent documents because topics drift as news and products change. Re-tune thresholds after every retrain.

---

## 11. Real Company Usage

### 11.1 Google

Google Cloud Natural Language API offers content classification that maps a document to categories from a predefined taxonomy of over a thousand categories. It is a useful baseline before building your own.

### 11.2 Reuters

Reuters made available the RCV1 corpus of over 800,000 newswire stories with multi-label topic codes. It became a standard benchmark for multi-label text classification.

### 11.3 Meta

Facebook AI Research released fastText in 2016. It showed that a very fast linear model over word and n-gram embeddings is a strong baseline for topic classification on datasets such as AG News.

### 11.4 IAB Tech Lab

The IAB Content Taxonomy is a standard hierarchical list of content topics used across the advertising industry. Many publishers train topic classifiers to map their articles onto it.

### 11.5 Amazon

Amazon Comprehend custom classification supports a multi-label mode where each document can receive several of your own categories.

### 11.6 Microsoft

Azure AI Language custom text classification supports single-label and multi-label projects trained on your own documents.

### 11.7 Production architecture

A typical pipeline is: new content then text selection or chunking then the multi-label classifier then per-topic thresholds and fallback then tags stored in the CMS. Editor corrections flow back into training.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a multi-label topic tagger for 200 headlines from Indian news sites using five to eight topics. At least 20 percent of the headlines should have two topics.

### 12.2 Step-by-step implementation

1. Write topic definitions and label the headlines as lists of topics.
2. Train the one-vs-rest baseline from the intermediate example and record micro and macro F1.
3. Fine-tune the multi-label model from section 7.
4. Tune a threshold per topic on a validation split and compare F1 and empty predictions before and after.

### 12.3 Production-ready approach

A production version uses a multilingual encoder and a versioned taxonomy and per-topic thresholds and a top-label fallback. It adds weekly evaluation on fresh content and a review queue for low-confidence tags.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are integer labels passed to a multi-label model which causes a dtype error or the wrong loss. Another is documents left with no tags because every probability is below 0.5. A third is a model that never predicts a rare topic.

### 13.2 Debugging techniques

Print probability histograms per topic on validation data to choose thresholds. Read false negatives for the weakest topic. Often its examples are labelled inconsistently or are too few.

### 13.3 Monitoring

Monitor the share of documents per topic over time and the share that needed the fallback. A sudden drop in one topic can mean the model is missing a new kind of story.

### 13.4 Logging

Log the taxonomy version and thresholds and model version with every tag. Then old tags can be traced when the taxonomy changes.

### 13.5 Security

Topic tags can drive what users see and which ads are shown. Review sensitive topics such as health or politics carefully and avoid tagging individuals' private documents without consent.

### 13.6 Cost optimization

Tag each document once and cache the result. Use a fast baseline for the bulk and a transformer only for documents where the baseline is unsure.

---

## 14. Summary

### 14.1 Key takeaways

- Topic classification labels what a text is about and is often multi-label.
- Multi-label uses one sigmoid per topic and binary cross entropy with multi-hot labels.
- Per-topic thresholds and a top-label fallback avoid untagged documents.

### 14.2 Important points to remember

- Set problem_type to multi_label_classification and pass float labels.
- Report micro and macro F1 and exact match.
- Keep the taxonomy versioned and documented.
- The next lesson covers token tasks where every token gets a label.

### 14.3 Quick revision

Topic classification fine-tunes a model to tag documents with subjects. For multi-topic content it uses sigmoid outputs and binary cross entropy and per-topic thresholds with a fallback. A stable taxonomy and micro and macro F1 keep it reliable. The next lesson covers token tasks.

