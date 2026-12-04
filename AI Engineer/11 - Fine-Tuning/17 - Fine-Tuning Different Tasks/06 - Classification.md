# Classification

*AI Engineer › Fine-Tuning › Fine-Tuning Different Tasks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/classification

The previous lesson covered translation where the model generates a full sentence in another language. This lesson covers classification fine-tuning. The model does not generate text at all. It picks one label from a fixed list such as billing or delivery or account. The next three lessons on sentiment and intent and topic classification are all special cases of what you learn here.

![A piece of text fine-tuned to assign one of several categories with the model predicting the correct category label](../images/classification/1785872284131-675126805.png)

*This is exactly what classification fine-tuning does: it trains a model to assign one of several predefined categories to a piece of text.*

---

## 1. Introduction

### 1.1 What is it?

Classification fine-tuning trains a model to map a piece of text to one of a fixed set of labels. The usual setup takes a pretrained transformer and adds a small classification head. This is a linear layer that turns the model's final hidden state into one score (logit) per label. The whole model or a LoRA adapter plus the head is trained with cross entropy loss on labelled examples. At inference the label with the highest score wins and a softmax over the scores gives a confidence.

### 1.2 Why does it exist?

Many real tasks have a closed answer set: route a ticket or flag spam or decide whether a loan document is complete. Generating free text for these is slow and hard to validate. A classifier returns exactly one valid label with a probability and runs in milliseconds. That makes it easy to threshold and audit and plug into existing systems.

### 1.3 Why should you learn it?

Classification is the most common fine-tuning job in industry because it is cheap and measurable. A fine-tuned encoder with about 100M parameters can often match or beat a prompted large model on a narrow labelling task at a tiny fraction of the cost per request. You will also need the evaluation habits from this lesson: per-class metrics and baselines and handling imbalance. They apply to every later classification lesson.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> At an India Post sorting centre a sorter reads each envelope and drops it into exactly one bin for its region. They do not write a description of the letter. A new sorter learns by watching thousands of envelopes go into the right bins. A fine-tuned classifier learns the same way. It sees many texts with the correct bin and learns which words and patterns point to each one.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An e-commerce support team gets 30,000 tickets a day. Agents spend the first minute of each ticket deciding whether it is billing or delivery or account. A classifier fine-tuned on 20,000 past tickets with their final team labels routes each new ticket in milliseconds. Low-confidence tickets go to a human triage queue. That keeps wrong routing rare while most tickets skip manual sorting.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The cross-entropy-loss lesson in Module 9 covered the loss used here and the encoder-models lesson in Module 2 covered the models that are most often fine-tuned for classification. Earlier lessons in this module trained models to generate text. Classification swaps the language modelling head for a label head. This changes how data is prepared and how results are measured.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Label or class | One of a fixed set of possible outputs such as billing |
| label2id and id2label | Mappings between label names and the integer ids the model trains on |
| Classification head | A linear layer on top of the transformer that outputs one logit per label |
| Logits and softmax | Raw scores per label and the probabilities obtained from them |
| Class imbalance | Some labels have far more examples than others |
| Precision and recall and F1 | Per-class measures of how many predictions were right and how many true cases were found and their balance |
| Macro F1 | The F1 averaged equally over classes so rare classes count as much as common ones |

### 3.2 Fundamental principles

Text generation produces open-ended text. Classification chooses one label from a fixed set. Three principles guide it. First always compare with a simple baseline such as TF-IDF plus logistic regression. If the transformer barely beats it then the extra cost is not justified. Second judge the model per class and not only by overall accuracy. A model that ignores a rare class can still score 95 percent accuracy. Third label definitions must be clear and agreed. Two annotators who disagree on what account means will produce a model that is confused in the same way.

![Text generation producing open-ended new text compared with classification choosing one label from a fixed set](../images/classification/1785872285941-691870437.png)

*This comparison is exactly why classification uses a different model output structure than open-ended text generation tasks.*

### 3.3 Important components

- A labelled dataset with a train and validation and test split that keeps label proportions (a stratified split).
- A pretrained backbone: an encoder such as BERT or DeBERTa or ModernBERT or a decoder model with a sequence classification head.
- The classification head: newly initialised and always trained.
- Cross entropy loss: optionally weighted by class to handle imbalance.
- Evaluation: per-class precision and recall and F1 plus a confusion matrix.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define the label set and write a one line definition with examples for each label.
> - Collect and label data. Make a stratified train and validation and test split.
> - Train a TF-IDF plus logistic regression baseline.
> - Fine-tune a transformer with a classification head using cross entropy loss. Use class weights if the data is imbalanced.
> - Compare with the baseline on per-class F1. Inspect the confusion matrix and choose a confidence threshold for routing to humans.

### 4.2 Internal processing

The tokenised text goes through the transformer. Encoder models usually take the hidden state of the first [CLS] token as a summary of the whole text. Decoder models such as GPT-2 use the hidden state of the last non-padding token. That vector goes through the classification head to produce one logit per label. Cross entropy compares the logits with the true label and the gradient flows back through the head and into the backbone or its LoRA adapter. This is why the head is listed as newly initialised when you load the model. It has to be learned from your data.

![Labeled examples used to fine-tune with cross-entropy loss on labels model learning to map text to correct category classifying new text accurately](../images/classification/1785872287494-315466797.png)

*This flow is exactly how classification fine-tuning teaches a model to reliably sort text into the correct predefined categories.*

### 4.3 Data flow

The same machinery covers many tasks. Single-label classification picks exactly one label. Multi-label classification can assign several labels at once and uses a sigmoid per label with binary cross entropy. Sentiment and intent and topic classification in the next lessons are single-label or multi-label problems with their own data challenges.

![Common classification applications including sentiment analysis and intent and topic classification covered in the next lessons](../images/classification/1785872289213-175628042.png)

*This is exactly the set of more specific classification tasks this lesson's general foundation supports.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Incoming text is cleaned and tokenised and passed to the fine-tuned classifier. The classifier returns a label and a probability. A threshold step sends confident predictions straight to the target system such as a ticket queue. Low-confidence ones go to people. Human decisions are logged and used as new training labels.

![A base model plus labeled category data fine-tuned with a classification head using cross-entropy loss deployed for automatic text categorization](../images/classification/1785872290826-443535334.png)

*This end-to-end view is exactly how classification fine-tuning fits into building a practical automatic categorization system.*

### 5.2 Component interaction

- The previous lesson on translation used sequence-to-sequence generation. Classification replaces generation with a label head.
- The cross-entropy-loss lesson in Module 9 explains the loss. The token-classification-loss lesson covers the per-token version used later in named entity recognition.
- The next lesson covers sentiment analysis which is a classification task with its own pitfalls such as sarcasm and mixed opinions.

### 5.3 Scalability considerations

Classifiers are cheap to serve because they need one forward pass and no token-by-token generation. A base sized encoder can classify many short texts per second even on a CPU. Inputs longer than the model's maximum length must be truncated. Keep the most informative part such as the subject line and first message of a ticket.

### 5.4 Where it fits in production

Fine-tuned classifiers run ticket routing and spam and abuse filters and document type detection and lead scoring. They usually sit in front of larger systems: a classifier decides which team or which prompt or which model should handle a request.

---

## 6. Examples

### 6.1 Beginner example

All examples in this section use the small ticket dataset below. Save it as tickets.py. The beginner example trains a TF-IDF plus logistic regression baseline and prints a per-class report. Every classification project should start with a baseline like this.

```python
TRAIN = [
    ("My UPI payment failed but money was deducted", "billing"),
    ("I was charged twice for one order", "billing"),
    ("Please send the GST invoice for my purchase", "billing"),
    ("Refund has not reached my bank account yet", "billing"),
    ("Why is there an extra convenience fee on my bill", "billing"),
    ("EMI amount on my card looks wrong", "billing"),
    ("My parcel is stuck in transit for a week", "delivery"),
    ("Delivery boy marked delivered but I got nothing", "delivery"),
    ("Can I change the delivery address of my order", "delivery"),
    ("Courier has not picked up my return", "delivery"),
    ("Order shows shipped but tracking is not updating", "delivery"),
    ("Package arrived damaged and wet", "delivery"),
    ("I cannot log in with my mobile number", "account"),
    ("OTP is not coming to my phone", "account"),
    ("How do I delete my account permanently", "account"),
    ("Change the email linked to my profile", "account"),
    ("My account got locked after wrong password attempts", "account"),
    ("Someone else logged into my account", "account"),
]
TEST = [
    ("Amount debited twice from my card", "billing"),
    ("Where is my refund", "billing"),
    ("Tracking says out for delivery since Monday", "delivery"),
    ("Return pickup not done yet", "delivery"),
    ("Not receiving OTP for login", "account"),
    ("Please update the phone number on my account", "account"),
]
LABELS = sorted({label for _, label in TRAIN})
```

```python
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import classification_report
from sklearn.pipeline import make_pipeline

from tickets import TEST, TRAIN

baseline = make_pipeline(TfidfVectorizer(ngram_range=(1, 2)), LogisticRegression(max_iter=1000))
baseline.fit([t for t, _ in TRAIN], [l for _, l in TRAIN])
pred = baseline.predict([t for t, _ in TEST])
print(classification_report([l for _, l in TEST], pred, zero_division=0))
```

Output:

```text
              precision    recall  f1-score   support

     account       1.00      0.50      0.67         2
     billing       0.67      1.00      0.80         2
    delivery       1.00      1.00      1.00         2

    accuracy                           0.83         6
   macro avg       0.89      0.83      0.82         6
weighted avg       0.89      0.83      0.82         6
```

### 6.2 Intermediate example

The intermediate example handles class imbalance. It computes balanced class weights for a skewed dataset and shows that a weighted loss penalises a missed rare-class example more heavily.

```python
import numpy as np
import torch
from sklearn.utils.class_weight import compute_class_weight

classes = np.array(["account", "billing", "delivery"])
train_labels = ["billing"] * 80 + ["delivery"] * 15 + ["account"] * 5
weights = compute_class_weight("balanced", classes=classes, y=train_labels)
print({str(c): round(float(w), 2) for c, w in zip(classes, weights)})

logits = torch.tensor([[0.2, 2.0, 0.1],
                       [0.1, 2.0, 0.3],
                       [0.3, 2.0, 0.2]])
targets = torch.tensor([1, 1, 0])
plain = torch.nn.CrossEntropyLoss()(logits, targets)
weighted = torch.nn.CrossEntropyLoss(weight=torch.tensor(weights, dtype=torch.float))(logits, targets)
print(f"batch with one missed 'account' ticket: plain loss {plain:.3f} weighted loss {weighted:.3f}")
```

Output:

```text
{'account': 6.67, 'billing': 0.42, 'delivery': 2.22}
batch with one missed 'account' ticket: plain loss 0.853 weighted loss 1.808
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A lending app classifies uploaded documents as salary slip or bank statement or ID proof or other. The team fine-tunes a multilingual encoder on 40,000 OCR texts labelled by operations staff. Bank statements are common and ID proofs are rarer so they use class weights. They release only when macro F1 beats the old keyword rules. Predictions below 0.8 confidence go to manual review.

---

## 7. Code Implementation

### 7.1 Complete implementation

The complete example fine-tunes GPT-2 with a sequence classification head and a LoRA adapter on the ticket dataset. GPT-2 is used because it is small and quick to download. AutoModelForSequenceClassification works the same way with encoder checkpoints such as BERT or DeBERTa which are the usual choice for classification.

```python
import torch
from peft import LoraConfig, TaskType, get_peft_model
from sklearn.metrics import accuracy_score
from transformers import AutoModelForSequenceClassification, AutoTokenizer

from tickets import LABELS, TEST, TRAIN

torch.manual_seed(0)
label2id = {label: i for i, label in enumerate(LABELS)}
id2label = {i: label for label, i in label2id.items()}

tok = AutoTokenizer.from_pretrained("gpt2")
tok.pad_token = tok.eos_token
model = AutoModelForSequenceClassification.from_pretrained(
    "gpt2", num_labels=len(LABELS), id2label=id2label, label2id=label2id
)
model.config.pad_token_id = tok.pad_token_id
model = get_peft_model(model, LoraConfig(task_type=TaskType.SEQ_CLS, r=8, lora_alpha=16, lora_dropout=0.0, target_modules=["c_attn"], fan_in_fan_out=True))
model.print_trainable_parameters()

def batch(rows):
    enc = tok([t for t, _ in rows], padding=True, truncation=True, max_length=64, return_tensors="pt")
    enc["labels"] = torch.tensor([label2id[l] for _, l in rows])
    return enc

def predict(texts):
    model.eval()
    with torch.no_grad():
        enc = tok(texts, padding=True, return_tensors="pt")
        return [id2label[i] for i in model(**enc).logits.argmax(-1).tolist()]

optimizer = torch.optim.AdamW([p for p in model.parameters() if p.requires_grad], lr=2e-3)
for epoch in range(10):
    model.train()
    order = torch.randperm(len(TRAIN)).tolist()
    total = 0.0
    for start in range(0, len(order), 6):
        loss = model(**batch([TRAIN[i] for i in order[start:start + 6]])).loss
        loss.backward()
        optimizer.step()
        optimizer.zero_grad()
        total += loss.item()
    if (epoch + 1) % 2 == 0:
        preds = predict([t for t, _ in TEST])
        print(f"epoch {epoch + 1} loss {total / 3:.2f} test accuracy {accuracy_score([l for _, l in TEST], preds):.2f}")

for text, pred in zip([t for t, _ in TEST], predict([t for t, _ in TEST])):
    print(f"{pred:9} <- {text}")
```

Output:

```text
trainable params: 297,216 || all params: 124,739,328 || trainable%: 0.2383
epoch 2 loss 1.29 test accuracy 0.33
epoch 4 loss 0.74 test accuracy 0.67
epoch 6 loss 0.20 test accuracy 0.83
epoch 8 loss 0.07 test accuracy 1.00
epoch 10 loss 0.01 test accuracy 1.00
billing   <- Amount debited twice from my card
billing   <- Where is my refund
delivery  <- Tracking says out for delivery since Monday
delivery  <- Return pickup not done yet
account   <- Not receiving OTP for login
account   <- Please update the phone number on my account
```

### 7.2 Code explanation

- label2id and id2label are stored in the model config so saved checkpoints return label names and not just numbers.
- GPT-2 has no pad token so the EOS token is reused. The model config needs pad_token_id to find the last real token in each padded row.
- TaskType.SEQ_CLS tells PEFT to train the new classification head fully along with the LoRA weights. Only about 0.24 percent of the parameters are trained.
- With 18 training examples the fine-tuned model reaches 1.00 on this tiny test set while the TF-IDF baseline reached 0.83. Six test examples are far too few to trust. Real projects need hundreds of labelled examples per class and a proper test set.

### 7.3 Best coding practices

- Keep the label mapping in the model config and in version control.
- Use a stratified split so every class appears in validation and test.
- Report macro F1 and per-class recall and not only accuracy.
- Set a random seed and keep a baseline score next to every fine-tuned score.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers provides AutoModelForSequenceClassification and Trainer. PEFT adds LoRA with TaskType.SEQ_CLS.
- scikit-learn provides strong baselines and classification_report and confusion_matrix and compute_class_weight.
- SetFit from Hugging Face trains good classifiers from only a few labelled examples per class using sentence embeddings.

### 8.2 Frameworks

Plain Transformers Trainer is the standard framework for encoder classifiers. LLaMA-Factory and Axolotl focus on generative fine-tuning. If you want an LLM to output labels you can also use SFT with the label as the completion but a classification head is usually faster and better calibrated.

### 8.3 Tools

Label Studio and Argilla are common for labelling. Confusion matrix plots show which pairs of classes get mixed up. Cleanlab can find likely mislabelled examples in your training data.

### 8.4 When to use each

Use TF-IDF plus logistic regression when data is small or the labels depend on obvious keywords. Use SetFit when you have only a handful of examples per class. Use a fine-tuned encoder when you have hundreds or more examples per class and need the best accuracy. Use a prompted LLM when labels change often and volume is low.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Fast and cheap inference with exactly one valid label per input.
- Probabilities make it easy to set thresholds and route uncertain cases to humans.
- Results are straightforward to measure per class.

### 9.2 Drawbacks

- A fixed label set cannot handle new kinds of input without retraining. Add an other label or a confidence threshold.
- Imbalanced data biases the model toward common classes.
- Labels are only as good as the guidelines annotators followed.

### 9.3 Trade-offs

Merging similar classes raises accuracy but gives downstream teams less useful information. Splitting classes too finely makes each class rare and hard to learn. Choose the label set from what the downstream action needs.

### 9.4 Common mistakes

- Reporting only accuracy on imbalanced data.
- Skipping the baseline and then not knowing whether the transformer helped.
- Letting near-duplicate texts appear in both train and test.
- Forgetting pad_token_id for decoder models so the wrong token is used for the prediction.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice uses a stratified split and a simple baseline and macro F1 as the headline metric. It reviews the confusion matrix and writes clear labelling guidelines with examples for each class.

### 10.2 Optimization techniques

Handle imbalance with class weights or oversampling of rare classes. Tune the learning rate first because it matters most. Use early stopping on validation macro F1.

### 10.3 Performance recommendations

Pick a confidence threshold from the validation set that meets your precision target. Measure latency at your real batch size and maximum length.

---

## 11. Real Company Usage

### 11.1 Google

Google researchers introduced BERT in 2018. Its paper showed that fine-tuning one pretrained encoder with a small classification head set new results on benchmarks such as GLUE. That is the recipe this lesson follows.

### 11.2 OpenAI

OpenAI's fine-tuning guide lists classification as a common use case. Its moderation endpoint is a hosted classifier that labels text into categories such as harassment or violence.

### 11.3 Meta

Meta's RoBERTa (2019) improved BERT pretraining and became a standard backbone for text classification. Meta has also released Llama Guard models that classify prompts and responses as safe or unsafe across set categories.

### 11.4 Hugging Face

Hugging Face maintains the text classification task guide and the SetFit library. Its Hub hosts thousands of fine-tuned classification checkpoints that teams use as starting points.

### 11.5 Amazon

Amazon Comprehend offers custom classification where you upload labelled documents and it trains a classifier for your categories without you managing models.

### 11.6 Microsoft

Azure AI Language offers custom text classification for single-label and multi-label projects trained on your own labelled data.

### 11.7 Production architecture

A typical pipeline is: incoming text then preprocessing then the fine-tuned classifier then a confidence threshold then automatic routing or human review. Human labels flow back into the next training set.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a ticket router for a small online store with four teams. Label at least 50 tickets per team and train both a baseline and a fine-tuned model and compare them.

### 12.2 Step-by-step implementation

1. Collect and label tickets and write one line definitions for each label.
2. Train the TF-IDF baseline from the beginner example and record its macro F1.
3. Fine-tune with the code from section 7 using class weights if the classes are uneven.
4. Compare per-class F1 and choose a confidence threshold that sends uncertain tickets to a person.

### 12.3 Production-ready approach

A production version uses an encoder backbone with labelling guidelines and stratified splits. It adds class weights and threshold-based routing and monitoring of per-class metrics on fresh labelled samples every month.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a model with high overall accuracy that almost never predicts the rare class. Another is a label mapping that changed between training and serving so predictions come out under the wrong names.

### 13.2 Debugging techniques

Print the confusion matrix and read 20 misclassified examples. Often the errors come from inconsistent labels rather than the model. Check that id2label in the saved config matches the serving code.

### 13.3 Monitoring

Monitor the distribution of predicted labels over time. A sudden shift often means the incoming data changed. Also track the share of low-confidence predictions.

### 13.4 Logging

Log the input hash and predicted label and confidence and model version for every prediction. This makes audits and retraining data easy to build.

### 13.5 Security

Check labelled data for bias such as names or regions that correlate with a label for the wrong reasons. Make sure classifiers used for moderation or eligibility are reviewed for fairness.

### 13.6 Cost optimization

Distil or quantise the fine-tuned encoder for CPU serving. Batch requests. Use the classifier to send only hard cases to expensive LLMs.

---

## 14. Summary

### 14.1 Key takeaways

- Classification fine-tuning adds a label head to a pretrained model and trains it with cross entropy.
- Always compare against a simple baseline and report per-class metrics.
- Handle imbalance with class weights or resampling and route low-confidence cases to people.

### 14.2 Important points to remember

- Store label2id and id2label in the model config.
- Use macro F1 and the confusion matrix and not only accuracy.
- Set pad_token_id when using decoder models for classification.
- The next lesson covers sentiment analysis.

### 14.3 Quick revision

Classification fine-tuning trains a pretrained model with a classification head to pick one label from a fixed set using cross entropy. Baselines and per-class metrics and imbalance handling and confidence thresholds turn it into a reliable production component. The next lesson covers sentiment analysis.

