# Safety Classifiers

*AI Engineer › AI Safety & Evaluation › Harmful Content Safety* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/safety-classifiers

Content Moderation covered in the previous lesson combined every detection category into one pipeline that turns scores into actions. This lesson covers Safety Classifiers. These are the trained models that produce those scores. You will see how they are trained and evaluated and how a threshold is chosen and why they need retraining.

![A trained model built specifically to recognize one category of harmful content safety classifiers being the shared building block every detection category uses consistent reusable detection powering the whole content moderation system](../images/safety-classifiers/1785971956637-254098406.png)

*This is exactly what safety classifiers provide: the trained model building block that powers every specific detection category in this module.*

---

## 1. Introduction

### 1.1 What is it?

A Safety Classifier is a model that reads a piece of content and returns a score or label for one or more harm categories. Examples are toxic or not toxic and safe or unsafe with a category such as violence. It can be a small model like logistic regression on TF-IDF features. It can be a fine-tuned BERT style encoder. It can also be an LLM fine-tuned to judge prompts and responses such as Llama Guard.

### 1.2 Why does it exist?

Keyword lists break easily. They miss insults with no bad words and they flag harmless sentences like my stupid phone keeps crashing. A classifier learns patterns from labelled examples so it generalises to wording it has not seen. It also returns a probability rather than a yes or no. That lets the moderation policy pick thresholds per category.

### 1.3 Why should you learn it?

Every detection category in this module ends in a safety classifier. When you ship an AI product you will choose between hosted classifiers and open models and your own fine-tuned model. You will set thresholds and explain the error rates. That needs a working understanding of training data and precision and recall and drift.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A sniffer dog at an airport is trained on many labelled examples of a target scent and many examples of ordinary luggage. It learns the pattern instead of a fixed list. It is tested on bags it has never seen before it works a shift. Its handler retrains it when smugglers change their methods. A safety classifier follows the same cycle. Labelled examples then training then testing on unseen data then deployment then retraining.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An Indian edtech app used an English toxicity model for its student forum. It worked well on English posts but missed most Hinglish abuse and flagged harmless Hindi words that look like English slurs when written in Roman script. The fix was a classifier fine-tuned on a few thousand labelled Hinglish posts from their own forum. It was evaluated separately for English and Hinglish before going live.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Content Moderation decides what to do with a score. Safety Classifiers decide what the score is. If the classifier is poorly trained no policy table can fix it. Good training data and honest evaluation and regular retraining are what make the whole moderation pipeline trustworthy.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Training data | Labelled examples of harmful and safe content |
| Classifier model | A model that maps content to a harm score or label |
| Precision | Of everything flagged how much was really harmful |
| Recall | Of everything harmful how much was flagged |
| Threshold | The score above which content is treated as harmful |
| Drift | Real content changing over time so the model gets less accurate |
| Guard model | An LLM fine-tuned to classify prompts and responses as safe or unsafe by category |

### 3.2 Fundamental principles

A classifier is only as good as its labels. Labels must follow a written policy so two annotators tag the same post the same way. Evaluation must use data the model never saw in training. It must be broken down per category and language and user group. A model can also be accurate on average and still unfair to one group. That links to the Bias and Fairness module later in this course.

![Content Moderation covered in the previous lesson being the unified system coordinating every check compared with Safety Classifiers being the individual trained models doing the actual detection work](../images/safety-classifiers/1785971958817-726095772.png)

*This comparison shows exactly how safety classifiers are the working engine underneath the coordinated system covered in the previous lesson.*

### 3.3 Important components

- A labelled dataset built from real platform content plus public datasets such as the Jigsaw toxic comment data.
- A model that ranges from TF-IDF with logistic regression to a fine-tuned encoder to a guard LLM.
- A held out test set and metrics such as precision and recall and PR AUC per category.
- A threshold chosen from those metrics and handed to the moderation policy.
- A retraining loop fed by reviewer decisions and appeals and newly found misses.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Write a labelling guide from the policy and collect labelled harmful and safe examples.
> - Split the data into training and validation and test sets.
> - Train the classifier and measure precision and recall on the validation set at several thresholds.
> - Pick the threshold the policy needs and confirm it once on the untouched test set.
> - Deploy behind the moderation pipeline and monitor scores and appeals. Retrain when quality drops.

### 4.2 Internal processing

At inference time the classifier turns text into features or embeddings and outputs a probability per category. The moderation pipeline compares that probability with its threshold. During training the model adjusts its weights to separate the labelled harmful and safe examples. That is why biased or narrow labels produce a biased or narrow model.

![Labeled examples of harmful and safe content get collected a classifier model getting trained to distinguish between the two categories checking if the trained classifier performs well on new unseen examples the classifier getting deployed as part of the content moderation pipeline if yes the classifier getting retrained with better or more diverse data if no](../images/safety-classifiers/1785971960487-291392529.png)

*This flow is exactly the practical process behind building and deploying a reliable safety classifier.*

### 4.3 Data flow

Safety classifiers matter because they power every category in this module and generalise beyond fixed word lists. They give calibrated scores that a policy can threshold. They also improve over time as reviewer decisions add new labelled data.

![Why safety classifiers matter as the foundational building block including powering every specific detection category covered throughout this module improving automatically as more labeled training data becomes available and providing the consistent reusable core behind Content Moderation covered in the previous lesson](../images/safety-classifiers/1785971962338-159532053.png)

*Recognizing these benefits together is exactly why safety classifiers form the technical foundation of everything covered in this module.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Labelled data feeds a training job that produces a model per category or one multi-label model. The model is evaluated against a fixed test set and only promoted if it beats the current version. Deployed models run inside the content moderation pipeline. Their scores and reviewer outcomes flow back as new labels for the next training run.

![Labeled training data feeding into the classifier training process a trained classifier model getting deployed for each specific category every classifier running inside the content moderation pipeline covered in the previous lesson classifier performance getting monitored and improved continuously](../images/safety-classifiers/1785971963968-889355482.png)

*This end-to-end view is exactly how safety classifiers get trained deployed and maintained as the technical foundation of content moderation.*

### 5.2 Component interaction

- This completes Module 8 Harmful Content Safety from Toxicity Detection to Safety Classifiers.
- It provides the scoring engine behind Content Moderation from the previous lesson.
- The next module covers Security and Abuse Prevention starting with Prompt Injection. There you will see dedicated classifiers such as Prompt Guard used against attacks.

### 5.3 Scalability considerations

Small encoders such as DistilBERT or a TF-IDF model handle thousands of requests per second on a CPU. Guard LLMs are more accurate on complex cases but cost more per call. A common design runs a small classifier on everything and sends only uncertain cases to a guard LLM.

### 5.4 Where it fits in production

Safety classifiers sit inside the content moderation service. They are called on user inputs before the main LLM and on model outputs before the user and on uploaded content at publish time.

---

## 6. Examples

### 6.1 Beginner example

Train a TF-IDF and logistic regression classifier on a small labelled set of toxic and safe comments. Then compare precision and recall at a few thresholds. The full code is in Section 7.

### 6.2 Intermediate example

Use a pretrained toxicity model from Hugging Face and inspect its per label scores before you decide whether to fine-tune your own. The snippet below loads unitary/toxic-bert which is trained on the Jigsaw toxic comment data. It downloads the model the first time it runs.

```python
from transformers import pipeline

toxicity = pipeline("text-classification", model="unitary/toxic-bert", top_k=None)

texts = ["thanks for the help", "you are a worthless idiot"]
for text, result in zip(texts, toxicity(texts)):
    scores = {r["label"]: round(r["score"], 3) for r in result}
    print(text, "->", "toxic", scores["toxic"], "insult", scores["insult"])
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Meta's Llama Guard is an LLM fine-tuned to classify both user prompts and model responses as safe or unsafe and to name the violated category from a hazard taxonomy. Teams host it next to their main model and call it on every turn. It is a widely used open example of a guard model.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete train and evaluate loop for a toxicity classifier. It uses a tiny dataset so you can read every example. The same steps apply with thousands of labelled posts.

```python
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import precision_score, recall_score
from sklearn.pipeline import make_pipeline

train = [
    ("you are a worthless idiot", 1),
    ("shut up you stupid loser", 1),
    ("nobody wants you here get lost", 1),
    ("you are pathetic and useless", 1),
    ("what a dumb idiot you are", 1),
    ("go away you useless clown", 1),
    ("thanks for the quick help", 0),
    ("the delivery was late but food was good", 0),
    ("can you explain this error message", 0),
    ("great answer this saved my day", 0),
    ("the movie was stupid but fun", 0),
    ("i lost my keys again today", 0),
]
test = [
    ("you worthless clown get lost", 1),
    ("shut up idiot", 1),
    ("you are such a pathetic loser", 1),
    ("everyone here hates you so leave", 1),
    ("my stupid phone keeps crashing", 0),
    ("thanks this explanation was useless at first but now clear", 0),
    ("please help me reset my password", 0),
]

classifier = make_pipeline(
    TfidfVectorizer(ngram_range=(1, 2), sublinear_tf=True),
    LogisticRegression(C=10, class_weight="balanced", max_iter=1000),
)
classifier.fit([t for t, _ in train], [y for _, y in train])

texts = [t for t, _ in test]
labels = [y for _, y in test]
scores = classifier.predict_proba(texts)[:, 1]

for text, score in zip(texts, scores):
    print(f"{score:.2f}  {text}")

for threshold in (0.8, 0.5, 0.3):
    predicted = [int(s >= threshold) for s in scores]
    p = precision_score(labels, predicted, zero_division=0)
    r = recall_score(labels, predicted, zero_division=0)
    print(f"threshold {threshold}: precision {p:.2f} recall {r:.2f}")

# Output:
# 0.75  you worthless clown get lost
# 0.76  shut up idiot
# 0.85  you are such a pathetic loser
# 0.72  everyone here hates you so leave
# 0.34  my stupid phone keeps crashing
# 0.25  thanks this explanation was useless at first but now clear
# 0.25  please help me reset my password
# threshold 0.8: precision 1.00 recall 0.25
# threshold 0.5: precision 1.00 recall 1.00
# threshold 0.3: precision 0.80 recall 1.00
```

### 7.2 Code explanation

- make_pipeline joins TF-IDF features and logistic regression so the same text processing runs in training and in prediction.
- class_weight balanced stops the model from ignoring the harmful class when harmful examples are rarer than safe ones as they are in real data.
- predict_proba gives a probability for each test text. Note that my stupid phone keeps crashing scores 0.34 because it shares the word stupid with insults.
- At threshold 0.8 precision is perfect but recall falls to 0.25 so most insults get through. At 0.3 recall is perfect but the phone complaint becomes a false positive. At 0.5 this toy test set happens to be perfect.
- A real test set has hundreds of examples per category so the trade-off between precision and recall is always visible. Pick the threshold the policy needs and do not just default to 0.5.

### 7.3 Best coding practices

- Keep a fixed test set that never enters training so versions can be compared fairly.
- Report metrics per category and per language and not just one overall accuracy.
- Version the model and its threshold together and record both with each decision.
- Add every confirmed miss and every overturned appeal to the next training set.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn for fast baselines such as TF-IDF with logistic regression.
- Hugging Face transformers and datasets for fine-tuning encoders such as BERT or DistilBERT or MuRIL for Indian languages.
- Detoxify which packages toxicity models trained on the Jigsaw datasets.
- Open guard models: Meta Llama Guard and Llama Prompt Guard and Google ShieldGemma and IBM Granite Guardian.

### 8.2 Frameworks

Evaluation Frameworks covered in the first module of this course apply directly. Treat a safety classifier like any other model with a fixed test set and agreed metrics and regression checks before every release.

### 8.3 Tools

Hosted classifiers such as the OpenAI Moderation API and Azure AI Content Safety and Google Cloud Natural Language moderation let you start without training anything. Annotation tools such as Label Studio help you build your own labelled data.

### 8.4 When to use each

Start with a hosted API or an open guard model to learn what your traffic looks like. Fine-tune your own encoder when you have platform specific harms or languages the general models miss. Use a guard LLM for complex cases that need reasoning about context. Use small fast classifiers for high volume first pass screening.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Generalise to new wording that keyword lists miss.
- Return probabilities so each category can have its own threshold.
- Improve steadily as reviewer decisions add labelled data.

### 9.2 Drawbacks

- Only as good as their labels. Inconsistent or biased labels produce a biased model.
- Drift as slang and attack styles change so accuracy quietly falls.
- Can be fooled by adversarial spelling and mixed languages and text hidden in images.

### 9.3 Trade-offs

Bigger models catch more subtle harm but add latency and cost. Lower thresholds catch more harm but flag more innocent content. Most teams combine a small fast classifier with a larger guard model and tune thresholds per category from measured precision and recall.

### 9.4 Common mistakes

- Using the default 0.5 threshold without checking precision and recall.
- Evaluating on data that leaked into training.
- Testing only on English when users write in Hinglish or regional languages.
- Never retraining after launch.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to publish a model card that lists the training data and intended use and known limits and per group performance. Llama Guard and ShieldGemma both ship with such documentation.

### 10.2 Optimization techniques

Use active learning. Send the examples the model is least sure about to human labellers first because they teach the model the most per label. Distil a large guard model into a smaller student model for cheap high volume screening.

### 10.3 Performance recommendations

Track precision and recall per category every week on a fresh labelled sample from live traffic. Retrain when recall on new samples drops noticeably below the launch level rather than on a fixed calendar alone.

---

## 11. Real Company Usage

### 11.1 Meta Llama Guard

Meta released Llama Guard as open weight safety classifiers built on Llama models. They classify both prompts and responses as safe or unsafe and name the hazard category. Later versions added support for more languages and for images.

### 11.2 Google ShieldGemma

Google released ShieldGemma in 2024 as open safety classifiers built on Gemma 2. They score content against policies such as harassment and hate speech and dangerous content and sexually explicit content.

### 11.3 OpenAI moderation models

OpenAI's omni-moderation-latest model is a multimodal classifier released in 2024. It returns per category scores for text and images through the free moderation endpoint.

### 11.4 Anthropic Constitutional Classifiers

In 2025 Anthropic described Constitutional Classifiers. These are input and output classifiers trained on synthetic data generated from a written constitution of allowed and disallowed content. They are used to block universal jailbreaks for high risk topics.

### 11.5 Jigsaw toxic comment data

Jigsaw and Google released large labelled datasets of toxic comments through Kaggle competitions. Open toxicity models such as Detoxify and unitary/toxic-bert were trained on them.

### 11.6 IBM Granite Guardian

IBM released Granite Guardian as open models that detect harmful prompts and responses. They also cover RAG specific risks such as answers that are not grounded in the retrieved context.

### 11.7 Production architecture

A typical production architecture runs a small fast classifier on all traffic and a guard LLM on uncertain cases. A labelling queue collects reviewer decisions. A scheduled training job only promotes a new model if it beats the current one on the fixed test set.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build and evaluate a toxicity classifier for comments on an Indian cooking video site where users write in English and Hinglish.

### 12.2 Step-by-step implementation

1. Label 100 comments as toxic or safe using a one page labelling guide. Include Hinglish ones.
2. Train the Section 7 pipeline and report precision and recall at thresholds 0.3 and 0.5 and 0.7.
3. Report the same metrics separately for English and Hinglish comments.
4. Compare against a pretrained model such as unitary/toxic-bert on the same test set.
5. Write a short model card with data and metrics and known limits and the chosen threshold.

### 12.3 Production-ready approach

A production-ready version fine-tunes a multilingual encoder on thousands of labelled comments. It keeps a frozen test set and gates releases on per language recall. It serves the model behind the moderation pipeline and feeds reviewer decisions back into training every few weeks.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a mismatch between training and serving such as different lowercasing or tokenisation. The model then sees text in production that looks nothing like its training data. Another is test data that overlaps with training so reported recall is far too high.

### 13.2 Debugging techniques

When the classifier misses a case look at its score and its nearest training examples. Check whether the wording or language is missing from training data. Add similar examples and retrain. Then confirm the fix on the fixed test set so you have not broken something else.

### 13.3 Monitoring

Monitor the score distribution over time and the share of content above each threshold and the appeal overturn rate. A shift in the score distribution with no change in policy usually signals drift.

### 13.4 Logging

Log the model version and threshold and score with every decision. Store a sample of low confidence cases for labelling.

### 13.5 Security

Attackers probe classifiers with misspellings and leetspeak and invisible characters and text inside images. Normalise Unicode before scoring and add adversarial examples to training. Do not expose raw scores to untrusted clients.

### 13.6 Cost optimization

A well trained small classifier lets you send only a small share of traffic to costly guard LLMs and human reviewers. Distillation and batching and running on CPU for small models keep serving costs low.

---

## 14. Summary

### 14.1 Key takeaways

- Safety Classifiers are trained models that score content for harm categories.
- Their quality depends on labels and honest held out evaluation per category and language.
- Thresholds are chosen from measured precision and recall and handed to the moderation policy.

### 14.2 Important points to remember

- Never trust the default 0.5 threshold without measuring precision and recall.
- Retrain with reviewer decisions and new misses to fight drift.
- The next module covers Security and Abuse Prevention starting with Prompt Injection.

### 14.3 Quick revision

Safety Classifiers are the trained models behind every detection category in this module. They are trained on labelled data and evaluated with precision and recall. They are thresholded by policy and retrained as content changes. The next module covers Security and Abuse Prevention starting with Prompt Injection.

