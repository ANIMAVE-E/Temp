# Task-Specific Fine-Tuning

*AI Engineer › Fine-Tuning › Supervised Fine-Tuning (SFT)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/task-specific-fine-tuning

The previous lesson covered chat fine-tuning where a model learns to act as an assistant across many turns. This lesson covers task specific fine-tuning where the goal is much narrower: make a model do one well defined job such as routing tickets or extracting invoice fields as accurately and cheaply as possible.

![A general purpose model fine-tuned for one specific narrow task becoming a highly specialized model](../images/task-specific-fine-tuning/1785861477056-841865685.png)

*This is exactly what task-specific fine-tuning does: it narrows a model's focus to excel at just one particular task rather than a broad domain.*

---

## 1. Introduction

### 1.1 What is it?

Task specific fine-tuning trains a model on labelled examples of a single task with a fixed input and output format. The task is narrow enough that you can measure it with one clear metric such as accuracy or F1 or exact match.

There are two common ways to do it. You can fine-tune a language model to generate the answer as text such as a label word or a JSON object. Or you can put a small classification head on an encoder model like BERT and train it to output one of a fixed set of labels. Both are task specific fine-tuning. The generative route is more flexible and the classifier route is faster and cheaper for pure classification.

### 1.2 Why does it exist?

General models are good at many tasks but they are large and slow and sometimes inconsistent on the one task a business cares about. A model fine-tuned on a few thousand labelled examples of that task often matches or beats a much larger prompted model on it while costing a fraction per request. It also returns the exact output format every time which makes it easy to plug into other software.

### 1.3 Why should you learn it?

Most production uses of fine-tuning in companies are task specific. They classify or extract or tag or rewrite in a fixed format. Learning how to frame the task and build the dataset and pick the metric and compare against a prompted baseline is the skill you will use most often as an AI engineer.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A GST filing clerk who has processed thousands of invoices can pick out the GSTIN and invoice number and total from a new invoice in seconds. A general accountant knows far more but is slower and makes more slips on this one job. Task specific fine-tuning turns a general model into that clerk.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An e-commerce company receives 50,000 support tickets a day that must be routed to the delivery or refund or payment team. A large general model with a long prompt works but is slow and costly at that volume and sometimes answers with a sentence instead of a label. A small model fine-tuned on 5,000 labelled tickets routes them in milliseconds with a fixed label every time.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Chat fine-tuning in the previous lesson teaches open ended conversation. Many business needs are not conversations. They are one repeated function with a right answer. Task specific fine-tuning is the SFT recipe for that case and it is measured very differently: by one task metric on a held out set.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Task | One function with a fixed input and output format such as text to label or invoice to JSON |
| Generative fine-tuning | Training a language model to write the answer as text |
| Classification head | A small output layer on top of a model that scores a fixed set of labels |
| Held out test set | Labelled examples never used in training. The only fair way to measure the task |
| Baseline | The score of a simpler option such as a prompted large model. The fine-tuned model must beat it |
| Macro F1 | The average F1 score across classes. Useful when some classes are rare |
| Catastrophic forgetting | Loss of general abilities after narrow training. Often acceptable for a single task model |

### 3.2 Fundamental principles

Task specific fine-tuning trades breadth for depth. The fine-tuned model is usually worse at everything else and often forgets general skills. For a single task model this is fine because it will only ever see that task. What matters is that the training data matches real inputs closely and that the label definitions are consistent.

A useful rule is to start with a prompted baseline. If a good prompt on a capable model already meets the target score you may not need fine-tuning. If it does not or if cost and latency are too high then a task specific fine-tune is worth building.

![General fine-tuning giving broad moderate capability compared with task-specific fine-tuning giving narrow very strong capability at one task](../images/task-specific-fine-tuning/1785861478983-163196233.png)

*This comparison is exactly the trade-off task-specific fine-tuning makes: giving up breadth for maximum depth on one specific need.*

### 3.3 Important components

- A precise task definition with a fixed label set or output schema and written labelling rules.
- A labelled dataset that matches real inputs including messy and rare cases. Often a few hundred to a few thousand examples.
- A model choice: a small encoder with a classification head or a small language model trained generatively. LoRA keeps training cheap.
- A held out test set and one main metric such as accuracy or macro F1 or exact match per field.
- A baseline score from prompting to prove the fine-tune is worth it.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define the task with its inputs and allowed outputs and labelling rules.
> - Measure a prompted baseline on a held out test set.
> - Collect and label examples that look like real traffic. Balance rare classes.
> - Choose a classifier head or generative format and fine-tune with a held out validation set.
> - Evaluate on the test set with the chosen metric and look at the errors.
> - Deploy only if it beats the baseline on quality or cost or latency.

### 4.2 Internal processing

With a classification head the model reads the text and its final hidden state is passed through a linear layer that gives one score per label. Cross entropy loss compares those scores with the true label. With the generative route the model is trained exactly like the SFT in this module but the target is a short label or a JSON string. At inference the output is parsed and checked against the schema.

![One specific task driving a focused dataset training a model only on this data producing a highly specialized model](../images/task-specific-fine-tuning/1785861480662-482401552.png)

*This flow is exactly the standard task-specific fine-tuning pattern narrowing focus to achieve the strongest possible performance on one task.*

### 4.3 Data flow

Typical task specific fine-tunes include ticket routing and sentiment or intent classification. Others are extracting fields from invoices or KYC documents and converting questions to SQL for one database and code completion for one language. In each case the data flows as input text to a fixed output format and every prediction can be scored automatically.

![Task-specific fine-tuning examples including sentiment analysis only legal document summarization only and code completion for one language](../images/task-specific-fine-tuning/1785861482428-247786215.png)

*These are exactly the kinds of narrow focused tasks where this specialized approach genuinely pays off.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A base model goes through task-specific fine-tuning using a narrow focused dataset excelling at one specific task.

![A base model going through task-specific fine-tuning using a narrow focused dataset excelling at one specific task](../images/task-specific-fine-tuning/1785861484011-641269073.png)

*This end-to-end view is exactly how task-specific fine-tuning fits within the broader supervised fine-tuning covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers multi task fine-tuning which trains one model on several tasks at once instead of one.
- This builds on the previous lesson on chat fine-tuning. A task specific model usually drops the open conversation and returns only the fixed output.
- It connects to the PEFT module next since one base model can serve many task specific LoRA adapters.
- It also connects to benchmark evaluation later in this course since a task specific model is judged by its score on a fixed held out set.

### 5.3 Scalability considerations

One fully fine-tuned model per task becomes expensive when you have many tasks. LoRA solves much of this. You keep one base model and train a small adapter per task. Serving engines such as vLLM can load several LoRA adapters on one base model and pick the right one per request.

### 5.4 Where it fits in production

In production task specific models usually sit inside a larger pipeline: a ticket router before a support queue or an extractor before a database write. They are monitored by their task metric on a sample of live traffic labelled by humans and they are retrained when the input data changes.

---

## 6. Examples

### 6.1 Beginner example

Ticket routing into delivery and refund and payment teams is a classic first task. Section 7 trains exactly this as a classifier and reports accuracy and macro F1 on a held out set.

### 6.2 Intermediate example

Invoice field extraction is a good generative task. Each training example is a prompt with the invoice text and a completion with the exact JSON. Evaluation parses the output and scores each field. The code below builds one training record and scores three possible model outputs.

```python
import json

INSTRUCTION = "Extract gstin, invoice_no and total from the invoice. Reply with JSON only."


def to_record(invoice_text, fields):
    return {"prompt": f"{INSTRUCTION}\n\n{invoice_text}", "completion": json.dumps(fields)}


record = to_record(
    "Sharma Traders GSTIN 27ABCDE1234F1Z5 Invoice INV-0091 Total Rs 4,720",
    {"gstin": "27ABCDE1234F1Z5", "invoice_no": "INV-0091", "total": 4720},
)
print(json.dumps(record))

gold = {"gstin": "27ABCDE1234F1Z5", "invoice_no": "INV-0091", "total": 4720}
outputs = [
    '{"gstin": "27ABCDE1234F1Z5", "invoice_no": "INV-0091", "total": 4720}',
    '{"gstin": "27ABCDE1234F1Z5", "invoice_no": "INV-91", "total": 4720}',
    'Sure! Here is the JSON: {"gstin": "27ABCDE1234F1Z5"}',
]
for out in outputs:
    try:
        pred = json.loads(out)
        correct = sum(pred.get(k) == v for k, v in gold.items())
        print(f"valid JSON | fields correct {correct}/{len(gold)}")
    except json.JSONDecodeError:
        print("invalid JSON | fields correct 0/3")

# Output:
# {"prompt": "Extract gstin, invoice_no and total from the invoice. Reply with JSON only.\n\nSharma Traders GSTIN 27ABCDE1234F1Z5 Invoice INV-0091 Total Rs 4,720", "completion": "{\"gstin\": \"27ABCDE1234F1Z5\", \"invoice_no\": \"INV-0091\", \"total\": 4720}"}
# valid JSON | fields correct 3/3
# valid JSON | fields correct 2/3
# invalid JSON | fields correct 0/3
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A lending startup processes thousands of salary slips a day. They label 3,000 slips with employer name and month and net pay as JSON and fine-tune a small open model with LoRA. On 500 held out slips the fine-tuned model gets more fields exactly right than their prompted baseline. It always returns valid JSON and costs far less per document. Low confidence outputs are sent to a human reviewer.

---

## 7. Code Implementation

### 7.1 Complete implementation

The script below fine-tunes a tiny BERT style classifier built from scratch for ticket routing so nothing is downloaded. It trains on 18 labelled tickets and evaluates on 6 held out ones with accuracy and macro F1. A real project would start from a pretrained model and use thousands of examples but the steps are the same.

```python
import torch
from sklearn.metrics import accuracy_score, f1_score
from transformers import BertConfig, BertForSequenceClassification
from transformers.utils import logging

logging.set_verbosity_error()
torch.manual_seed(0)

LABELS = ["delivery", "refund", "payment"]
train = [
    ("my parcel is late", 0), ("order not delivered yet", 0), ("courier did not come", 0),
    ("where is my parcel", 0), ("delivery is very late", 0), ("parcel shows not delivered", 0),
    ("want my money back", 1), ("refund not received", 1), ("please return my money", 1),
    ("refund is pending", 1), ("money back for damaged item", 1), ("return and refund please", 1),
    ("upi payment failed", 2), ("card was charged twice", 2), ("payment stuck in upi", 2),
    ("charged but payment failed", 2), ("double charge on card", 2), ("upi money debited twice", 2),
]
test = [
    ("courier is late again", 0), ("my order is not delivered", 0),
    ("refund still pending", 1), ("need money back please", 1),
    ("card payment failed", 2), ("upi charged twice", 2),
]

vocab = {"[PAD]": 0, "[UNK]": 1}
for text, _ in train:
    for w in text.split():
        vocab.setdefault(w, len(vocab))


def encode(texts, width=8):
    ids = [[vocab.get(w, 1) for w in t.split()][:width] for t in texts]
    mask = [[1] * len(x) + [0] * (width - len(x)) for x in ids]
    ids = [x + [0] * (width - len(x)) for x in ids]
    return torch.tensor(ids), torch.tensor(mask)


config = BertConfig(vocab_size=len(vocab), hidden_size=32, num_hidden_layers=1,
                    num_attention_heads=2, intermediate_size=64, num_labels=len(LABELS))
model = BertForSequenceClassification(config)
optimizer = torch.optim.AdamW(model.parameters(), lr=5e-3)

x, mask = encode([t for t, _ in train])
y = torch.tensor([label for _, label in train])
for epoch in range(1, 61):
    model.train()
    loss = model(input_ids=x, attention_mask=mask, labels=y).loss
    loss.backward()
    optimizer.step()
    optimizer.zero_grad()
    if epoch in (1, 60):
        print(f"epoch {epoch:2d} train loss {loss.item():.3f}")

model.eval()
tx, tmask = encode([t for t, _ in test])
with torch.no_grad():
    pred = model(input_ids=tx, attention_mask=tmask).logits.argmax(-1).tolist()
gold = [label for _, label in test]
for (text, g), p in zip(test, pred):
    print(f"{text:<28} gold={LABELS[g]:<9} pred={LABELS[p]}")
print(f"accuracy {accuracy_score(gold, pred):.2f} | macro F1 {f1_score(gold, pred, average='macro'):.2f}")

# Output:
# epoch  1 train loss 1.099
# epoch 60 train loss 0.005
# courier is late again        gold=delivery  pred=delivery
# my order is not delivered    gold=delivery  pred=delivery
# refund still pending         gold=refund    pred=refund
# need money back please       gold=refund    pred=refund
# card payment failed          gold=payment   pred=payment
# upi charged twice            gold=payment   pred=payment
# accuracy 1.00 | macro F1 1.00
```

### 7.2 Code explanation

- LABELS fixes the output space. The model can only ever answer delivery or refund or payment.
- encode turns each ticket into word IDs with padding and an attention mask. A real project would use the pretrained model's tokenizer.
- BertForSequenceClassification adds a classification head and computes cross entropy loss when labels are passed.
- The test tickets are new sentences that never appear in training so the score shows generalisation and not memorisation.
- Macro F1 averages F1 over the three classes so a rare class cannot hide behind a common one. Real data is never this clean so expect lower scores.

### 7.3 Best coding practices

- Write labelling rules before labelling and check agreement between labellers on a sample.
- Keep the test set fixed and never tune on it.
- Report a per class breakdown and a confusion matrix not just one number.
- For generative tasks parse outputs strictly and count invalid outputs as errors.
- Always compare against a prompted baseline.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers for AutoModelForSequenceClassification and the Trainer.
- TRL SFTTrainer for generative task fine-tuning with prompt and completion data.
- PEFT for training one small LoRA adapter per task.
- scikit-learn and the Hugging Face evaluate library for accuracy and F1 and other metrics.

### 8.2 Frameworks

SetFit from Hugging Face is a framework for few shot text classification. It fine-tunes a sentence transformer on a small number of labelled examples and works well when you only have tens of examples per class. For larger datasets the standard Trainer with a classification head is the usual choice.

### 8.3 Tools

Labelling tools such as Label Studio or Argilla help build and review the task dataset. Experiment trackers such as MLflow or Weights and Biases record metrics for every run so you can compare models fairly.

### 8.4 When to use each

Use a classification head on a small encoder for pure classification at high volume. Use generative SFT on a small language model when the output is structured text such as JSON or SQL. Use SetFit when labelled data is very scarce. Use a prompted large model when volume is low and requirements change often.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- High accuracy on the one task that matters often beating much larger prompted models.
- Small fine-tuned models are fast and cheap to serve at high volume.
- The output format is consistent which makes integration simple.
- Results are easy to measure with one clear metric.

### 9.2 Drawbacks

- The model is weak or useless on other tasks and may forget general skills.
- It needs a labelled dataset and labels must follow clear rules.
- Each new task needs new data and a new model or adapter.
- When the input data changes the model must be retrained.

### 9.3 Trade-offs

You trade flexibility for accuracy and speed and cost on one job. When requirements change weekly or volume is low a prompted general model is often more practical. When the task is stable and high volume a task specific fine-tune usually wins.

### 9.4 Common mistakes

- Skipping the prompted baseline so you never know if fine-tuning helped.
- Testing on data that overlaps with training and reporting inflated scores.
- Using accuracy alone on imbalanced classes where a model that always predicts the common class looks good.
- Inconsistent labels from different labellers without written rules.
- Training data that is cleaner than real inputs so production accuracy is much lower than test accuracy.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice starts with a clear task definition and a prompted baseline. It uses a fixed held out test set and per class metrics and deploys the fine-tuned model only when it clearly beats the baseline on quality or cost or latency.

### 10.2 Optimization techniques

Use LoRA to keep training cheap and to store one small adapter per task. Add hard and rare examples found in error analysis to the next training round.

### 10.3 Performance recommendations

Choose the smallest model that meets the target metric. A fine-tuned model of a few hundred million parameters is often enough for classification while extraction and SQL usually need a small generative model.

---

## 11. Real Company Usage

### 11.1 Google (BERT)

Google's BERT paper popularised task specific fine-tuning. One pretrained model was fine-tuned separately for each benchmark task such as GLUE classification and SQuAD question answering with a small task head.

### 11.2 OpenAI

OpenAI's fine-tuning documentation lists classification and structured output tasks as common use cases and suggests fine-tuning smaller models to reach the quality of larger ones on a narrow task.

### 11.3 Hugging Face

Hugging Face hosts thousands of task specific fine-tuned models such as sentiment classifiers and named entity recognition models and provides SetFit for few shot classification.

### 11.4 Predibase (LoRA Land)

Predibase published LoRA Land: many task specific LoRA adapters on one small base model. They reported that these adapters often matched or beat a much larger general model on their individual tasks and served them together with LoRAX.

### 11.5 Amazon

Amazon SageMaker JumpStart and Bedrock let customers fine-tune models on their own labelled data for a single task such as classification or summarisation.

### 11.6 Microsoft

Microsoft Azure AI Foundry supports fine-tuning smaller models for a specific task so they can replace a larger model on that task at lower cost.

### 11.7 Production architecture

A typical production system keeps one shared base model and many task specific LoRA adapters. Each adapter has its own test set and owner. Live traffic is sampled and labelled to track each task metric over time.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a ticket router: a task specific classifier that sends support tickets to the right team and beats a keyword baseline.

### 12.2 Step-by-step implementation

1. Write labelling rules for three or four ticket classes and label at least 200 tickets.
2. Split into train and validation and test sets and keep the test set fixed.
3. Build a simple keyword or prompted baseline and score it on the test set.
4. Fine-tune a classifier using the code in section 7 or a pretrained model from the Hub.
5. Report accuracy and macro F1 and a confusion matrix and compare with the baseline.
6. Add the worst errors as new training examples and retrain once.

### 12.3 Production-ready approach

A production ready approach has written labelling rules and a fixed test set and a baseline. It uses a LoRA or small classifier model that beats the baseline and adds live monitoring with human labelled samples.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is label leakage where the same or near duplicate ticket sits in train and test. Another is a label mapping mismatch where index 1 means refund in training but payment in serving code. For generative models extra text around the answer such as 'Sure here is' breaks parsing.

### 13.2 Debugging techniques

Read the confusion matrix first. It shows which classes are mixed up. Then read the misclassified examples. Most errors come from unclear labelling rules or missing types of input rather than from hyperparameters.

### 13.3 Monitoring

Track the task metric on a weekly human labelled sample of live traffic. Track the class distribution of inputs too. A shift in that distribution is an early warning that retraining is needed.

### 13.4 Logging

Log every prediction with model or adapter version and input and output and confidence so errors can be traced and turned into new training data.

### 13.5 Security

Task data such as KYC documents and salary slips is highly sensitive. Keep it in controlled storage. Mask personal data where it is not needed for the task and restrict who can view logged inputs.

### 13.6 Cost optimization

A small task specific model often costs far less per request than a large general model. LoRA adapters on one shared base model keep both training and serving costs down when you have many tasks.

---

## 14. Summary

### 14.1 Key takeaways

- Task specific fine-tuning trains a model on labelled examples of one narrow task with a fixed output format.
- It can use a classification head or generative SFT that outputs a label or JSON.
- It is judged by one metric on a fixed held out test set against a prompted baseline.
- It trades general ability for accuracy and speed and cost on that task.

### 14.2 Important points to remember

- Always measure a baseline first.
- Use macro F1 or per field exact match when classes or fields are uneven.
- Use LoRA adapters to support many tasks on one base model.
- The next lesson covers multi task fine-tuning which trains one model on several tasks at once.

### 14.3 Quick revision

Task specific fine-tuning trains a model on one well defined task with a fixed output and measures it with one clear metric against a baseline. It often gives a small fast model that beats a large prompted one on that task. The next lesson covers multi task fine-tuning which trains one model on several tasks at once.

