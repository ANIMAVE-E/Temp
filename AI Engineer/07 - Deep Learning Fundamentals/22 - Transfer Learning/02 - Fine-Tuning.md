# Fine-Tuning

*AI Engineer › Deep Learning Fundamentals › Transfer Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/fine-tuning

The previous lesson covered pretraining that builds broad general knowledge from huge data. This lesson covers fine-tuning the process of adapting that knowledge to a specific task.

![A pretrained model further trained on a smaller specific dataset adapting it to the specific task](../images/fine-tuning/1785843948355-801769730.png)

*This is exactly what fine-tuning does: it adapts an already-pretrained model to a specific task using a smaller dataset.*

---

## 1. Introduction

### 1.1 What is it?

Fine-tuning continues training a pretrained model on a smaller task-specific dataset adapting its broad knowledge to perform a specific task well.

### 1.2 Why does it exist?

Fine-tuning exists because a pretrained model while broadly capable still needs focused adjustment to perform any one specific task at its best.

### 1.3 Why should you learn it?

Fine-tuning is the step that turns a general pretrained model into a practical tool for a real task making it one of the most commonly used techniques in applied machine learning.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A doctor completes years of general medical training before specializing in a specific field like cardiology through focused additional training. Fine-tuning works the same way taking a broadly trained model and specializing it for one specific task.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team has a general pretrained language model but needs it to perform well on their specific task like classifying support tickets. Fine-tuning adapts the general model to this specific need using a much smaller focused dataset.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without fine-tuning teams would need to train a full model from scratch for every specific task an approach that is slow costly and usually less accurate than adapting an already pretrained model.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Fine-tuning | Continuing to train a pretrained model on a smaller task-specific dataset |
| Checkpoint | The saved weights of a model at a point in training such as the end of pretraining |
| Task-specific dataset | A smaller dataset labelled or structured for the exact target task |
| Task head | A small new layer added on top of the pretrained body such as a classification layer that starts with random weights |
| Full fine-tuning | Updating all of a pretrained model's weights during adaptation which is the approach this lesson shows |
| Catastrophic forgetting | When aggressive fine-tuning overwrites useful pretrained knowledge and the model gets worse at general language |
| Learning rate warmup | Starting with a tiny learning rate and raising it over the first steps so the random head does not damage the pretrained body |

### 3.2 Fundamental principles

Fine-tuning starts with a pretrained checkpoint. A small task head is usually added on top. For a classifier this is one linear layer that maps the model's sentence representation to class scores. Training then continues on a smaller task-specific dataset. The body already knows grammar and word meaning from pretraining. So it needs only small nudges. The head starts from random weights and learns the most. After a few epochs the whole model specialises in the task.

![Starting with a pretrained checkpoint continuing training on a smaller task-specific dataset and the model now specializing in that task](../images/fine-tuning/1785773630159-108783831.png)

*This three-step flow is exactly what fine-tuning does building directly on the pretrained checkpoint from the previous lesson.*

### 3.3 Important components

- A pretrained checkpoint covered in the previous lesson as the starting point.
- A task-specific dataset usually much smaller than the original pretraining data.
- A training loop that continues updating the model's weights toward the new task.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Load a pretrained checkpoint as the starting point.
> - Prepare a smaller labeled dataset specific to the target task.
> - Continue training the model on this dataset usually with a lower learning rate than pretraining used.
> - Evaluate the fine-tuned model on the specific task and adjust as needed.

### 4.2 Internal processing

Internally fine-tuning uses the same forward pass backpropagation and optimiser steps as pretraining. Three things change. The dataset is small and labelled. The learning rate is much smaller. For BERT style models the original BERT paper searched learning rates of 2e-5 3e-5 and 5e-5 for only 2 to 4 epochs. And the loss is the task loss such as cross entropy over your classes instead of the pretraining objective. A short warmup followed by a linear decay of the learning rate is the common schedule because the random head produces large gradients in the first few steps.

### 4.3 Data flow

The task-specific dataset flows through the already pretrained model repeatedly gradually nudging its weights toward better performance on that one task.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Full fine-tuning updates all model weights. Parameter efficient fine-tuning covered later in this module updates only a small part instead. These are different strategies explored across this module.

![Full fine-tuning updating all model weights parameter efficient fine-tuning updating only a small part and these being different strategies explored across this module](../images/fine-tuning/1785773631518-6648085.png)

*This module explores exactly this range of strategies starting with the full weight updates covered here.*

### 5.2 Component interaction

- Fine-tuning builds directly on the pretrained checkpoint from the previous lesson.
- Frozen layers covered in the next lesson offer a more selective way to fine-tune.
- Domain adaptation and parameter efficient fine-tuning covered later in this module both extend this same basic idea.

### 5.3 Scalability considerations

Full fine-tuning still requires updating every weight in the model that can be expensive for very large models even though the dataset is smaller than pretraining.

### 5.4 Where it fits in production

Fine-tuning is one of the most common steps in production machine learning turning a general pretrained model into a tool tailored for a specific business need.

---

## 6. Examples

### 6.1 Beginner example

Fine-tuning a pretrained text classifier on labelled customer reviews. The first job is always data preparation. Each text is turned into token ids with the same tokenizer that was used during pretraining. A different tokenizer would give ids the model has never seen. This code builds a tiny review dataset and splits it into train and test sets. It then tokenizes it exactly as the model expects.

```python
from datasets import Dataset
from transformers import AutoTokenizer

reviews = {
    "text": [
        "Delivery was quick and the phone works perfectly",
        "Battery died in two days and support never replied",
        "Great value for money and the screen is bright",
        "Package arrived damaged and the refund is still pending",
        "Sound quality is excellent for this price",
        "The charger stopped working after one week",
        "Very comfortable to use and easy to set up",
        "Wrong colour delivered and the exchange took a month",
    ],
    "label": [1, 0, 1, 0, 1, 0, 1, 0],
}

dataset = Dataset.from_dict(reviews).train_test_split(test_size=0.25, seed=42)
tokenizer = AutoTokenizer.from_pretrained("google-bert/bert-base-uncased")

def tokenize(batch):
    return tokenizer(batch["text"], truncation=True, max_length=32)

dataset = dataset.map(tokenize, batched=True)

print(dataset)
example = dataset["train"][0]
print(example["text"])
print(tokenizer.convert_ids_to_tokens(example["input_ids"]))
print("label:", example["label"])
```

Output:

```text
DatasetDict({
    train: Dataset({
        features: ['text', 'label', 'input_ids', 'token_type_ids', 'attention_mask'],
        num_rows: 6
    })
    test: Dataset({
        features: ['text', 'label', 'input_ids', 'token_type_ids', 'attention_mask'],
        num_rows: 2
    })
})
Great value for money and the screen is bright
['[CLS]', 'great', 'value', 'for', 'money', 'and', 'the', 'screen', 'is', 'bright', '[SEP]']
label: 1
```

The tokenizer adds the special [CLS] and [SEP] tokens that BERT saw in pretraining. The classification head will read the final hidden state of [CLS]. Real projects use hundreds or thousands of labelled rows but the steps are the same.

### 6.2 Intermediate example

Fine-tuning with your own PyTorch loop. This shows what the Trainer does for you. It also shows a common trick called discriminative learning rates. The pretrained body gets a small learning rate so its knowledge is not destroyed. The new random head gets a larger one so it learns quickly. A linear warmup and decay schedule and gradient clipping keep the early steps stable.

```python
import torch
from torch.optim import AdamW
from transformers import AutoModelForSequenceClassification, AutoTokenizer, get_linear_schedule_with_warmup

checkpoint = "google-bert/bert-base-uncased"
tokenizer = AutoTokenizer.from_pretrained(checkpoint)
model = AutoModelForSequenceClassification.from_pretrained(checkpoint, num_labels=2)

texts = ["Refund not received yet", "How do I change my address", "Charged twice for one order", "Update my email id please"]
labels = torch.tensor([1, 0, 1, 0])
batch = tokenizer(texts, padding=True, truncation=True, return_tensors="pt")

optimizer = AdamW(
    [
        {"params": model.bert.parameters(), "lr": 2e-5},
        {"params": model.classifier.parameters(), "lr": 1e-4},
    ],
    weight_decay=0.01,
)
epochs = 4
scheduler = get_linear_schedule_with_warmup(optimizer, num_warmup_steps=1, num_training_steps=epochs)

model.train()
for epoch in range(epochs):
    outputs = model(**batch, labels=labels)
    outputs.loss.backward()
    torch.nn.utils.clip_grad_norm_(model.parameters(), max_norm=1.0)
    optimizer.step()
    scheduler.step()
    optimizer.zero_grad()
    print(f"epoch {epoch + 1} loss {outputs.loss.item():.4f} body lr {scheduler.get_last_lr()[0]:.1e}")
```

The scheduler raises the body learning rate to 2e-5 after the single warmup step. It then lowers it in a straight line to zero at the last step. With a real dataset you would loop over mini batches from a DataLoader and evaluate on a validation set after every epoch.

A note on a common misunderstanding. Teams often try to fine-tune a language model so it can answer questions about their internal documents. Fine-tuning is good at teaching a task format tone or labels. It is a poor way to store facts that change often. For document question answering most teams use retrieval augmented generation and keep fine-tuning for style and task behaviour.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support team fine-tunes a BERT style encoder on a few thousand labelled tickets to route each ticket to payments accounts or delivery. A small encoder fine-tuned this way is cheap to serve and often beats a much larger general model prompted with zero examples on a narrow fixed label set.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete fine-tuning script with the Hugging Face Trainer. It builds the dataset tokenizes it loads the pretrained checkpoint with a new two class head and trains with evaluation after every epoch. It runs on the current transformers 5 API.

```python
import numpy as np
from datasets import Dataset
from transformers import (
    AutoModelForSequenceClassification,
    AutoTokenizer,
    DataCollatorWithPadding,
    Trainer,
    TrainingArguments,
)

checkpoint = "google-bert/bert-base-uncased"

tickets = {
    "text": [
        "My UPI payment failed but money was debited",
        "Refund not received for the cancelled order",
        "Card was charged twice for one order",
        "EMI amount deducted on the wrong date",
        "Cashback not credited after payment",
        "Wallet balance missing after recharge",
        "Net banking transaction is stuck as pending",
        "I was billed for a plan I never bought",
        "How do I change my delivery address",
        "Please update the phone number on my account",
        "Where can I download my invoice",
        "I want to reset my password",
        "How do I delete my old saved address",
        "Change the email id linked to my profile",
        "Unable to log in after the app update",
        "How do I add a second user to my account",
    ],
    "label": [1] * 8 + [0] * 8,
}
dataset = Dataset.from_dict(tickets).class_encode_column("label").train_test_split(test_size=0.25, seed=42, stratify_by_column="label")

tokenizer = AutoTokenizer.from_pretrained(checkpoint)
dataset = dataset.map(lambda b: tokenizer(b["text"], truncation=True, max_length=64), batched=True)

model = AutoModelForSequenceClassification.from_pretrained(
    checkpoint,
    num_labels=2,
    id2label={0: "account", 1: "payment"},
    label2id={"account": 0, "payment": 1},
)

def compute_metrics(eval_pred):
    logits, labels = eval_pred
    return {"accuracy": float((np.argmax(logits, axis=-1) == labels).mean())}

args = TrainingArguments(
    output_dir="./finetuned-ticket-model",
    learning_rate=2e-5,
    num_train_epochs=3,
    per_device_train_batch_size=16,
    per_device_eval_batch_size=32,
    weight_decay=0.01,
    warmup_steps=0.1,
    eval_strategy="epoch",
    save_strategy="epoch",
    load_best_model_at_end=True,
    metric_for_best_model="accuracy",
    seed=42,
    report_to="none",
)

trainer = Trainer(
    model=model,
    args=args,
    train_dataset=dataset["train"],
    eval_dataset=dataset["test"],
    processing_class=tokenizer,
    data_collator=DataCollatorWithPadding(tokenizer),
    compute_metrics=compute_metrics,
)
trainer.train()
print(trainer.evaluate())
trainer.save_model("./finetuned-ticket-model/best")
```

### 7.2 Code explanation

- from_pretrained loads the pretrained checkpoint from the previous lesson. num_labels=2 adds a new randomly initialised classification head and transformers prints a warning that these head weights are newly initialised. That warning is expected.
- The tokenizer must come from the same checkpoint so token ids match what the model learned in pretraining.
- DataCollatorWithPadding pads each batch only to its longest sentence which is faster than padding everything to a fixed length.
- A low learning rate of 2e-5 keeps updates gentle and preserves most of the pretrained knowledge. warmup_steps=0.1 means the first 10 percent of steps ramp the learning rate up from zero.
- eval_strategy and save_strategy set to epoch together with load_best_model_at_end keep the checkpoint with the best validation accuracy and not simply the last one.
- processing_class=tokenizer saves the tokenizer next to the model so the saved folder can be loaded later in one line.

### 7.3 Best coding practices

- Use a lower learning rate for fine-tuning than would typically be used for training from scratch.
- Monitor validation performance closely to avoid overfitting on a small task-specific dataset.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers providing the Trainer class and thousands of pretrained checkpoints ready for fine-tuning.
- Hugging Face Datasets for loading tokenizing and splitting task data efficiently.
- PEFT from Hugging Face for parameter efficient fine-tuning which is covered later in this module.
- PyTorch Lightning simplifying the training loop for custom fine-tuning setups.

### 8.2 Frameworks

Most deep learning frameworks provide built-in support for loading a pretrained checkpoint and continuing training on new data.

### 8.3 Tools

Experiment tracking tools such as MLflow and Weights and Biases record each run's learning rate epochs and validation scores so you can compare fine-tuning runs side by side.

### 8.4 When to use each

Use the Trainer class for standard fine-tuning tasks. Write a custom training loop when the task needs behavior the Trainer does not directly support.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Reaches strong task-specific performance with much less data than training from scratch.
- Reuses the broad knowledge from pretraining covered in the previous lesson.

### 9.2 Drawbacks

- Can overfit quickly on very small task-specific datasets.
- Fine-tuning all weights still requires meaningful compute for very large models.

### 9.3 Trade-offs

Full fine-tuning usually gives the strongest task performance but at a higher compute cost than the more selective strategies covered later in this module.

### 9.4 Common mistakes

- Using too high a learning rate that can destroy the useful knowledge gained during pretraining.
- Fine-tuning on too little data without proper validation leading to overfitting.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice starts from a pretrained checkpoint and fine-tunes on task-specific data rather than training from scratch.

### 10.2 Optimization techniques

Use a low learning rate and few epochs to avoid overwriting the knowledge already in the pretrained model. For BERT style encoders a learning rate between 2e-5 and 5e-5 with 2 to 4 epochs and a batch size of 16 or 32 is a reliable starting grid. Add a short warmup and weight decay of around 0.01. Try a few random seeds because small datasets give noisy results.

### 10.3 Performance recommendations

Hold out a validation set during fine-tuning to catch overfitting early especially with smaller task-specific datasets.

---

## 11. Real Company Usage

### 11.1 Google

Google's BERT paper in 2018 made the pretrain then fine-tune recipe standard for NLP. The same pretrained BERT was fine-tuned separately on each GLUE task and on SQuAD question answering and set new state of the art results with only a small task head added.

### 11.2 OpenAI

OpenAI offers a fine-tuning API for some of its models. Customers upload example conversations and receive a private fine-tuned model to adjust tone output format or a narrow task.

### 11.3 Meta

Meta releases Llama base models together with instruction tuned versions. The instruction tuned versions are the base models after supervised fine-tuning and preference tuning so they follow chat instructions.

### 11.4 Hugging Face

The Hugging Face Hub hosts many public fine-tuned checkpoints. For example distilbert-base-uncased-finetuned-sst-2-english is DistilBERT fine-tuned on the SST-2 movie review sentiment dataset.

### 11.5 Amazon

Amazon Bedrock and SageMaker let customers fine-tune foundation models on their own labelled data inside their AWS account.

### 11.6 Microsoft

Microsoft's Azure AI Foundry offers fine-tuning for supported models so enterprise teams can adapt them to their own domain data.

### 11.7 Production architecture

A typical production system loads a pretrained checkpoint fine-tunes it on internal data then serves the fine-tuned model to users.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fine-tune a pretrained text classifier to detect spam messages using a small labeled dataset.

### 12.2 Step-by-step implementation

1. Load a pretrained model and tokenizer suited for text classification.
2. Prepare a small labeled dataset of spam and non-spam messages.
3. Fine-tune the model with a low learning rate for a few epochs.
4. Evaluate performance on a held-out validation set.

### 12.3 Production-ready approach

A production-ready approach tracks fine-tuning experiments validates carefully against a held-out set and versions each fine-tuned checkpoint clearly.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is using a learning rate close to the one used for pretraining such as 1e-3. Loss may drop at first and then accuracy collapses as pretrained knowledge is erased. Another frequent bug is a tokenizer from a different checkpoint than the model which silently feeds the model wrong token ids. A third is test rows that also appear in the training set which makes validation accuracy look far better than it really is.

### 13.2 Debugging techniques

If fine-tuning does not improve results first check that the labels are correct and balanced. Then try to overfit 20 training examples. If the model cannot reach near zero training loss on them something is broken in the data pipeline or the label mapping. If it can then the problem is data size learning rate or epochs.

### 13.3 Monitoring

Track training and validation loss closely during fine-tuning to catch overfitting as early as possible.

### 13.4 Logging

Log the exact pretrained checkpoint dataset and hyperparameters used for every fine-tuning run for reproducibility.

### 13.5 Security

Review task-specific training data for sensitive information before it becomes part of a fine-tuned model.

### 13.6 Cost optimization

Fine-tuning on a smaller well-chosen dataset for fewer epochs keeps compute costs low while still reaching strong task performance.

---

## 14. Summary

### 14.1 Key takeaways

- Fine-tuning continues training a pretrained model on a smaller task-specific dataset.
- It usually uses a lower learning rate to preserve useful pretrained knowledge.
- It is one of the most common techniques for adapting general models to specific tasks.

### 14.2 Important points to remember

- Full fine-tuning updates all model weights unlike the more selective strategies covered later in this module.
- Watch for overfitting when the task-specific dataset is small.
- The next lesson covers frozen layers a more selective way to fine-tune.

### 14.3 Quick revision

Fine-tuning adapts a pretrained model to a specific task by continuing training on a smaller task-specific dataset. The next lesson covers frozen layers where some layers stay fixed while only others get updated during this adaptation.

