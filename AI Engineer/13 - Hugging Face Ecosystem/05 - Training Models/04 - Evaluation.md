# Evaluation

*AI Engineer › Hugging Face Ecosystem › Training Models* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/huggingface/evaluation

The previous lessons covered the Trainer API and TrainingArguments which run fine-tuning for you. This lesson covers evaluation. It measures how well the fine-tuned model performs on data it never saw so you know whether fine-tuning actually worked.

![A fine-tuned model covered in the previous lesson evaluation measuring exactly how well it genuinely performs resulting in real honest metrics confirming whether fine-tuning actually worked](../images/evaluation/1785939671201-102999730.png)

*This is exactly what evaluation does: turning a completed training run into real honest proof of how well the resulting model actually performs.*

---

## 1. Introduction

### 1.1 What is it?

Evaluation runs a trained model on a held-out evaluation set and compares its predictions with the true labels. The comparison produces one or more metrics such as accuracy precision recall or F1 score. In the Hugging Face Trainer you plug this in through a compute_metrics function and run it with trainer.evaluate().

### 1.2 Why does it exist?

A training run that finishes without errors only tells you the code ran. The training loss can keep falling while the model memorises the training data and gets worse on new data. Metrics on held-out data are the only way to see what the model will do for real users.

### 1.3 Why should you learn it?

Every fine-tuning job you run in later modules (PEFT LoRA adapters and full fine-tuning) ends with an evaluation step. Knowing how compute_metrics works how to choose the right metric and how to compare against a baseline is what separates a model you can trust from a model you only hope is good.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A student finishing a study session has not proven anything until they sit a test with questions they have not seen before. If the test only repeats the practice questions the student can score full marks by memory. Evaluation gives a fine-tuned model the same kind of fair test on unseen data.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A support team in Bengaluru fine-tunes a ticket classifier and ships it as soon as training finishes. The training loss looked great but nobody checked a held-out set. In production the model routes many refund tickets to the wrong queue and does worse than the old rule based system. Running trainer.evaluate() on a held-out set and comparing with the old system would have caught this before launch.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The Trainer can train a model with one call to trainer.train(). Evaluation is the matching step that turns that run into a number you can compare and defend. Without it a deployment decision is a guess.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Held-out set | Data kept aside during training and used only for evaluation |
| Metric | A number that scores model quality such as accuracy or F1 |
| Precision | Of the items the model marked positive the share that really are positive |
| Recall | Of the items that really are positive the share the model found |
| F1 score | The harmonic mean of precision and recall which stays low if either one is low |
| EvalPrediction | The object Trainer passes to compute_metrics holding predictions (logits) and label_ids |
| compute_metrics | A function you pass to Trainer that turns an EvalPrediction into a dict of metrics |
| trainer.evaluate() | Runs the model on the evaluation set and returns a dict such as eval_loss eval_accuracy and eval_f1 |
| eval_strategy | The TrainingArguments setting that decides when evaluation runs during training (no steps or epoch) |

### 3.2 Fundamental principles

Training loss measures how well the model fits data it has already seen. Evaluation metrics measure how well it handles data it has not seen. Only the second one tells you about real performance. A good evaluation also compares against a baseline such as the model before fine-tuning or the system you already run.

![Assuming fine-tuning worked because training completed providing no real proof compared with evaluation giving concrete metrics proving exactly how well the model performs](../images/evaluation/1785939673261-732344967.png)

*This comparison shows exactly why evaluation matters: a completed training run is not the same thing as a genuinely good model.*

### 3.3 Important components

- A held-out evaluation set that the model never trained on.
- A metric matched to the task. Accuracy works for balanced classes. F1 precision and recall matter when one class is rare.
- A compute_metrics function that receives an EvalPrediction converts logits into predicted classes with argmax and returns a dict of metric values.
- trainer.evaluate() which runs prediction on the evaluation set adds eval_loss and prefixes every metric name with eval_.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Keep a held-out evaluation split aside before training.
> - Choose metrics that match the task such as accuracy and F1.
> - Write compute_metrics and pass it to Trainer together with eval_dataset.
> - Set eval_strategy so the Trainer evaluates during training (for example every epoch).
> - Call trainer.evaluate() at the end and compare the numbers with a baseline.

### 4.2 Internal processing

When you call trainer.evaluate() the Trainer switches the model to eval mode and turns off gradient tracking. It loops over the evaluation set in batches of per_device_eval_batch_size and collects all logits and labels. It then builds an EvalPrediction and passes it to your compute_metrics function. The returned dict is merged with eval_loss and timing values like eval_runtime and every key gets the eval_ prefix.

![Choosing a metric matched to the task like accuracy or F1 running the fine-tuned model on a held-out evaluation set computing the chosen metric from predictions and true labels concrete number confirming exactly how well the model performs](../images/evaluation/1785939674927-341258521.png)

*This flow is exactly the practical process behind evaluating a fine-tuned model honestly.*

### 4.3 Data flow

Data flows from the held-out dataset through the tokenizer and data collator into the model. The model produces logits for each example. The Trainer gathers the logits and labels from every batch into NumPy arrays. compute_metrics turns those arrays into numbers. Those numbers are logged and returned to you and can also drive choices like which checkpoint to keep.

![Why evaluation matters beyond just completing training including confirming fine-tuning genuinely improved performance not just ran providing a concrete number to compare across different models and catching a problem before a model ever reaches real users](../images/evaluation/1785939676599-805483238.png)

*Recognizing these benefits together is exactly what a developer needs to see why evaluation is a non-negotiable step before any real deployment decision.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The evaluation set sits beside the training set inside the Trainer. During training the Trainer pauses at each eval_strategy point runs evaluation logs the metrics and saves a checkpoint. With load_best_model_at_end and metric_for_best_model set the Trainer reloads the checkpoint with the best metric when training ends. That model is then compared with a baseline before anyone approves deployment.

![A fine-tuned model needing honest confirmation of its real quality evaluation metric computed on a held-out set using real predictions concrete comparable number produced confirming actual performance deployment decision made based on honest measured evidence not assumption](../images/evaluation/1785939678347-684118415.png)

*This end-to-end view is exactly how evaluation fits into a real fine-tuning project from a completed training run to an honest deployment decision.*

### 5.2 Component interaction

- The previous lessons on the Trainer API and TrainingArguments set up training. Evaluation reads eval_dataset compute_metrics and eval_strategy from that same setup.
- The next lesson covers saving and loading models so the checkpoint that scored best can be stored and reused.
- It connects to the validation and testing loops from the PyTorch category which follow the same idea of a final check on unseen data.

### 5.3 Scalability considerations

Evaluation is much cheaper than training because there is no backward pass and no optimizer step. It still costs time on large sets so teams often evaluate on a fixed sample during training and run the full test set only at the end. A larger per_device_eval_batch_size speeds it up because no gradients are stored. Watch memory though because the Trainer collects every logit before calling compute_metrics. For tasks with huge outputs (like language modelling) use preprocess_logits_for_metrics to reduce logits to predicted ids early.

### 5.4 Where it fits in production

In production evaluation becomes a gate. A new model is approved only if it beats the current model on the same fixed held-out set by an agreed margin. The numbers go into the model card and the experiment tracker so the decision can be checked later.

---

## 6. Examples

### 6.1 Beginner example

This example calls compute_metrics by hand with fake logits so you can see exactly what the Trainer gives it. Five examples go in and three predictions match the labels so accuracy is 0.6.

```python
import numpy as np
from transformers import EvalPrediction

def compute_metrics(eval_pred):
    logits, labels = eval_pred
    predictions = np.argmax(logits, axis=-1)
    return {"accuracy": float((predictions == labels).mean())}

logits = np.array([[2.0, -1.0], [0.3, 1.2], [1.5, 0.2], [-0.4, 0.9], [0.1, 0.8]])
labels = np.array([0, 1, 1, 1, 0])
print(compute_metrics(EvalPrediction(predictions=logits, label_ids=labels)))
```

```text
{'accuracy': 0.6}
```

### 6.2 Intermediate example

Here the data is imbalanced like fraud data. Only 5 of 100 examples are positive and the model catches just one of them. Accuracy still looks great at 96 percent but recall and F1 expose the problem. This is why you report several metrics with scikit-learn instead of accuracy alone.

```python
import numpy as np
from sklearn.metrics import accuracy_score, f1_score, precision_score, recall_score

def compute_metrics(eval_pred):
    logits, labels = eval_pred
    predictions = np.argmax(logits, axis=-1)
    return {
        "accuracy": accuracy_score(labels, predictions),
        "precision": precision_score(labels, predictions, zero_division=0),
        "recall": recall_score(labels, predictions, zero_division=0),
        "f1": f1_score(labels, predictions, zero_division=0),
    }

labels = np.array([0] * 95 + [1] * 5)
logits = np.zeros((100, 2))
logits[:, 0] = 1.0
logits[95, 1] = 2.0

for name, value in compute_metrics((logits, labels)).items():
    print(f"{name}: {value:.3f}")
```

```text
accuracy: 0.960
precision: 1.000
recall: 0.200
f1: 0.333
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A payments team fine-tunes a fraud classifier. They evaluate the old model and the new model on the same frozen held-out month of transactions. The new model raises recall on fraud from 0.71 to 0.80 while precision stays the same so it is approved. A version that had only higher accuracy would have been rejected because accuracy barely moves when fraud is rare.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete fine-tuning and evaluation run for sentiment classification on a small slice of the IMDB dataset. It records a baseline before training evaluates every epoch and keeps the checkpoint with the best F1. It downloads a model and a dataset so run it on a machine with internet access and ideally a GPU.

```python
import numpy as np
from datasets import load_dataset
from sklearn.metrics import accuracy_score, f1_score
from transformers import (
    AutoModelForSequenceClassification,
    AutoTokenizer,
    DataCollatorWithPadding,
    Trainer,
    TrainingArguments,
)

model_name = "distilbert-base-uncased"
tokenizer = AutoTokenizer.from_pretrained(model_name)
model = AutoModelForSequenceClassification.from_pretrained(model_name, num_labels=2)

dataset = load_dataset("imdb")
train_ds = dataset["train"].shuffle(seed=42).select(range(2000))
eval_ds = dataset["test"].shuffle(seed=42).select(range(500))

def tokenize(batch):
    return tokenizer(batch["text"], truncation=True, max_length=256)

train_ds = train_ds.map(tokenize, batched=True)
eval_ds = eval_ds.map(tokenize, batched=True)

def compute_metrics(eval_pred):
    logits, labels = eval_pred
    predictions = np.argmax(logits, axis=-1)
    return {
        "accuracy": accuracy_score(labels, predictions),
        "f1": f1_score(labels, predictions),
    }

args = TrainingArguments(
    output_dir="./results",
    eval_strategy="epoch",
    save_strategy="epoch",
    num_train_epochs=2,
    per_device_train_batch_size=16,
    per_device_eval_batch_size=32,
    load_best_model_at_end=True,
    metric_for_best_model="f1",
    report_to="none",
)

trainer = Trainer(
    model=model,
    args=args,
    train_dataset=train_ds,
    eval_dataset=eval_ds,
    processing_class=tokenizer,
    data_collator=DataCollatorWithPadding(tokenizer),
    compute_metrics=compute_metrics,
)

baseline = trainer.evaluate(metric_key_prefix="baseline")
trainer.train()
results = trainer.evaluate()

print("Before fine-tuning:", round(baseline["baseline_accuracy"], 3), round(baseline["baseline_f1"], 3))
print("After fine-tuning:", round(results["eval_accuracy"], 3), round(results["eval_f1"], 3))
```

### 7.2 Code explanation

- compute_metrics receives an EvalPrediction which unpacks into logits and labels. np.argmax over the last axis turns logits into predicted class ids.
- eval_strategy="epoch" runs evaluation after every epoch. Older tutorials use evaluation_strategy which was renamed and is gone in Transformers 5 so it now raises an error.
- processing_class=tokenizer replaces the old tokenizer= argument of Trainer.
- load_best_model_at_end with metric_for_best_model="f1" reloads the checkpoint with the highest eval_f1 when training ends. save_strategy must match eval_strategy for this to work.
- trainer.evaluate(metric_key_prefix="baseline") scores the model before training so you can show what fine-tuning added. The final trainer.evaluate() returns keys like eval_loss eval_accuracy eval_f1 eval_runtime and epoch.

### 7.3 Best coding practices

- Pick the metric before training and match it to the task such as F1 for imbalanced classes.
- Never evaluate on data the model trained on. Keep the test split frozen across experiments so numbers are comparable.
- Always record a baseline score next to the fine-tuned score.
- Test compute_metrics on a tiny hand made example (like the beginner example) before a long training run.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Transformers provides Trainer trainer.evaluate() EvalPrediction and the compute_metrics hook.
- scikit-learn provides accuracy_score precision_score recall_score f1_score and classification_report.
- Evaluate covered later in this category provides ready made metrics such as accuracy F1 BLEU and ROUGE through evaluate.load().
- lm-evaluation-harness from EleutherAI runs standard benchmarks for large language models.

### 8.2 Frameworks

For classification you mostly need scikit-learn metrics inside compute_metrics. For text generation tasks like summarisation or translation you use metrics such as ROUGE or BLEU and often Seq2SeqTrainer with predict_with_generate. For large language models teams add benchmark suites and human or LLM judged reviews because one number rarely captures quality.

### 8.3 Tools

Experiment trackers such as Weights and Biases MLflow and TensorBoard receive the eval_ metrics automatically through the report_to setting in TrainingArguments. That lets you compare many runs side by side.

### 8.4 When to use each

Use plain accuracy for balanced classification. Use precision recall and F1 when classes are imbalanced or when one kind of mistake costs more. Use scikit-learn for quick classification metrics and the Evaluate library when you need text metrics like BLEU or ROUGE.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Evaluation shows whether fine-tuning improved the model on unseen data and not just whether training finished.
- It gives a number you can compare across runs settings and models.
- With load_best_model_at_end it also picks the best checkpoint for you.

### 9.2 Drawbacks

- The wrong metric can make a weak model look strong as accuracy does on imbalanced data.
- A score only reflects the held-out set you used. If that set does not look like real traffic the score can mislead.
- Evaluating very often slows training down.

### 9.3 Trade-offs

Evaluating every epoch costs some extra time but lets you catch overfitting early and keep the best checkpoint. Evaluating rarely saves time but you may miss the point where the model was best.

### 9.4 Common mistakes

- Using accuracy alone on an imbalanced dataset.
- Tuning settings again and again against the test set until the test score is no longer honest. Use a validation set for tuning and touch the test set once at the end.
- Using evaluation_strategy or tokenizer= from old tutorials on Transformers 5.
- Forgetting argmax and comparing raw logits with labels.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is to keep separate train validation and test splits. Tune on validation report the final number on test and always show a baseline next to the new score.

### 10.2 Optimization techniques

Report several metrics together such as precision recall and F1 plus a per class breakdown with classification_report. One number alone hides where the model fails.

### 10.3 Performance recommendations

Increase per_device_eval_batch_size since evaluation stores no gradients. Use preprocess_logits_for_metrics to shrink large logits before they are gathered and evaluate on a fixed sample during training when the full set is slow.

---

## 11. Real Company Usage

### 11.1 Hugging Face Open LLM Leaderboard

Hugging Face ran the Open LLM Leaderboard which scored thousands of open models on the same fixed benchmarks using EleutherAI's lm-evaluation-harness. It is a public example of the core rule in this lesson: every model is judged on the same held-out data with the same metric.

### 11.2 GLUE and SuperGLUE

The GLUE and SuperGLUE benchmarks keep the test labels hidden. Researchers submit predictions and the benchmark server returns the scores. This stops anyone from tuning on the test set and is the same discipline you should apply inside your own team.

### 11.3 Model cards on the Hub

Model cards on the Hugging Face Hub have an evaluation results section. Authors list the dataset split metric and score so anyone can compare models before downloading them. When you push a fine-tuned model you should fill this in from your trainer.evaluate() results.

### 11.4 Production architecture

A typical production setup runs evaluation in the training pipeline compares the new model with the current one on a frozen test set and blocks deployment unless the agreed metric improves. The scores are stored with the model version so the decision can be audited later.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Write a compute_metrics function for an imbalanced spam classifier and check it by hand before using it with Trainer.

### 12.2 Step-by-step implementation

1. Create a labels array where only 10 percent of the examples are spam.
2. Create fake logits where the model predicts the majority class most of the time.
3. Write compute_metrics returning accuracy precision recall and F1 with scikit-learn.
4. Work out the expected numbers on paper and confirm the function prints the same values.
5. Pass the function to a Trainer with eval_strategy="epoch" and compare eval_f1 before and after training.

### 12.3 Production-ready approach

A production-ready approach keeps a frozen test set records a baseline score chooses the gating metric in advance and stores every evaluation result with the model version and dataset version.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are forgetting argmax so logits are compared with labels directly and returning NumPy types or arrays instead of plain numbers. Another one is passing evaluation_strategy which Transformers 5 no longer accepts. A missing eval_dataset makes trainer.evaluate() raise an error.

### 13.2 Debugging techniques

When a metric looks wrong call compute_metrics directly on a small hand made EvalPrediction like the beginner example. Also use trainer.predict() to get the raw predictions and look at a few wrong examples yourself.

### 13.3 Monitoring

Track evaluation metrics across fine-tuning runs and after deployment. Re-run evaluation on fresh production samples from time to time because real data drifts away from the original test set.

### 13.4 Logging

Log the metric values the dataset version the model checkpoint and the settings for every run. Setting report_to in TrainingArguments sends the eval_ metrics to your tracker automatically.

### 13.5 Security

Evaluation sets often contain real customer text. Keep them under the same access controls as training data and mask personal details before sharing error examples in reports.

### 13.6 Cost optimization

Evaluate on a fixed sample during training and on the full test set only at the end. Catching a weak model at this stage is far cheaper than finding the problem after it reaches users.

---

## 14. Summary

### 14.1 Key takeaways

- Evaluation scores a model on held-out data it never trained on.
- In the Trainer you write compute_metrics and call trainer.evaluate() which returns eval_ prefixed metrics.
- Choose the metric to match the task and use F1 precision and recall when classes are imbalanced.
- Always compare against a baseline.

### 14.2 Important points to remember

- Use eval_strategy not the removed evaluation_strategy.
- Keep the test set frozen and do not tune on it.
- The next lesson covers saving and loading models so the best checkpoint can be reused.

### 14.3 Quick revision

Evaluation runs a fine-tuned model on held-out data and turns its predictions into metrics through compute_metrics and trainer.evaluate(). Pick metrics that fit the task and compare with a baseline. The next lesson covers saving and loading models.

