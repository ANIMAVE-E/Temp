# Trainer API

*AI Engineer › Hugging Face Ecosystem › Training Models* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/huggingface/trainer-api

The previous lesson covered streaming datasets and closed the Datasets module. This lesson opens the Training Models module with the Trainer API: a Transformers class that runs the training loop you wrote by hand in the PyTorch category for you.

![A manual PyTorch training loop covered in the PyTorch category Trainer API wrapping that entire loop into one ready-made class resulting in real fine-tuning achieved with dramatically less boilerplate code](../images/trainer-api/1785939472636-235014225.png)

*This is exactly what the Trainer API does: taking the entire manual training loop and wrapping it into one ready-made class you configure instead of rewriting.*

---

## 1. Introduction

### 1.1 What is it?

Trainer is a class in Transformers that takes a model and a TrainingArguments object and datasets and optionally a tokenizer and data collator and metric function. trainer.train() then runs the full loop: batching and shuffling and forward pass and loss and backward pass and optimizer and learning rate scheduler steps plus logging and evaluation and checkpointing. trainer.evaluate() and trainer.predict() run evaluation and prediction with the same setup.

### 1.2 Why does it exist?

A correct training loop has many small parts that are easy to get wrong: moving batches to the right device and zeroing gradients and stepping the scheduler and switching between train and eval mode and saving checkpoints and resuming them and mixed precision and multi GPU support. Trainer implements all of these once and is used by thousands of projects so the common bugs have already been found.

### 1.3 Why should you learn it?

You will fine tune models with Trainer in the rest of this module and in the Fine-Tuning category. Knowing what it does under the hood helps you debug it when the loss does not fall or a column goes missing.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A pre-built well-tested car engine lets a mechanic focus on tuning it for a specific vehicle rather than machining every engine part from scratch each time. The Trainer API gives fine-tuning that same pre-built ready-to-configure foundation.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wrote a new PyTorch loop for every fine tuning project. One loop forgot model.eval() during validation and another never stepped the learning rate scheduler. Results could not be compared across projects. Moving to Trainer gave every project the same tested loop and the same logged metrics.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The training loop validation loop and saving checkpoints all covered in the PyTorch category together form a complete correct training process written by hand. The Trainer API wraps that exact same process into a ready-made class useful whenever fine-tuning a Hugging Face model without rewriting all that boilerplate each time.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Trainer | The class that runs training and evaluation and prediction for a Transformers or PyTorch model |
| TrainingArguments | The settings object for batch size and learning rate and epochs and logging and saving. Covered in the next lesson |
| train_dataset / eval_dataset | Tokenized datasets. Rows must contain the model inputs and a label column |
| processing_class | The tokenizer or processor. Saved with the model. Replaces the old tokenizer argument |
| data_collator | Builds a batch from rows. DataCollatorWithPadding pads each batch to its longest row |
| compute_metrics | A function that receives logits and labels and returns a dict such as accuracy |
| trainer.train() / evaluate() / predict() | Run training or evaluation or prediction and return loss and metrics |

### 3.2 Fundamental principles

Trainer does not hide anything new. It is the same loop from the PyTorch category: for each batch run the model and compute the loss and call backward and step the optimizer and scheduler. Transformers models compute the loss themselves when the batch contains labels so Trainer only needs to read outputs.loss.

![A hand-written PyTorch training loop covered earlier being correct but repetitive every time compared with Trainer API being that same correct loop already written and ready to configure](../images/trainer-api/1785939474714-838948141.png)

*This comparison shows exactly what the Trainer API saves: the real repeated effort of rewriting the same correct training loop for every new fine-tuning project.*

### 3.3 Important components

- The model which must return a loss when labels are passed. Every AutoModelFor... class does this.
- TrainingArguments which holds every setting for the run.
- The datasets which must already be tokenized.
- The data collator which pads batches and renames label to labels.
- compute_metrics and callbacks which add metrics and custom hooks such as early stopping.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Load a tokenizer and a model with the right number of labels.
> - Tokenize the train and validation splits with map.
> - Create TrainingArguments and a Trainer with the datasets and collator and metric function.
> - Call trainer.train() then trainer.evaluate() and save the model with trainer.save_model().

### 4.2 Internal processing

On train() Trainer builds a DataLoader that shuffles the training set and uses the data collator. It removes dataset columns that the model's forward method does not accept (remove_unused_columns). It creates an AdamW optimizer and a linear learning rate schedule unless you pass your own. For each step it runs the forward and backward pass with gradient accumulation and clipping and mixed precision if enabled. At the intervals set in TrainingArguments it logs and evaluates and saves checkpoints.

![Preparing a model a processed dataset and training arguments passing all three into a Trainer instance calling trainer.train running the full training loop automatically fine-tuned model produced without writing a manual training loop yourself](../images/trainer-api/1785939476367-946624291.png)

*This flow is exactly the practical process behind fine-tuning a model with the Trainer API.*

### 4.3 Data flow

Each training step moves a batch from the dataset through the collator to the device and into the model. The loss flows back through backward and the optimizer updates the weights. During evaluation Trainer gathers logits and labels from every batch and passes them to compute_metrics as an EvalPrediction. Logs go to the console and to any tool set in report_to.

![Why use the Trainer API instead of a manual PyTorch loop including removing repetitive boilerplate every fine-tuning project would otherwise need including built-in support for checkpointing logging and evaluation and letting you focus on configuration instead of reimplementing the same loop](../images/trainer-api/1785939478013-968772514.png)

*Recognizing these benefits together is exactly what a developer needs to see why the Trainer API is the standard efficient way to fine-tune a Hugging Face model.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a fine tuning project Trainer sits in the middle. Datasets and a tokenizer feed it. TrainingArguments configures it. Checkpoints and the final model in output_dir come out of it and can be pushed to the Hub or loaded with pipeline for inference.

![A fine-tuning task needing a reliable well-tested training process Trainer combining a model dataset and configuration into one managed process training validation checkpointing and logging all handled automatically fine-tuned model produced reliably with dramatically less manual code](../images/trainer-api/1785939479612-181174653.png)

*This end-to-end view is exactly how the Trainer API fits into a real fine-tuning project from raw pieces to a finished trained model.*

### 5.2 Component interaction

- The previous lesson covered streaming datasets which Trainer also accepts as an IterableDataset when max_steps is set.
- The next lesson covers TrainingArguments in detail.
- The Evaluation lesson later in this module covers metrics and compute_metrics in depth.

### 5.3 Scalability considerations

The same Trainer code runs on CPU or one GPU or many GPUs. Launch the script with torchrun or accelerate launch and Trainer uses distributed data parallel through Accelerate. Larger models need mixed precision and gradient checkpointing and DeepSpeed or FSDP which are set through TrainingArguments.

### 5.4 Where it fits in production

Trainer is the standard way to fine tune encoder models such as BERT for classification. For language model fine tuning teams often use TRL whose SFTTrainer is built on top of Trainer. A fully custom loop is kept for unusual training methods.

---

## 6. Examples

### 6.1 Beginner example

Build a Trainer and look at what it feeds the model. The dataloader drops the text column and token_type_ids because DistilBERT's forward method does not accept them. The collator pads each batch and renames label to labels. 1,000 rows at batch size 16 give 63 steps per epoch. The output is from a real run.

```python
from datasets import load_dataset
from transformers import (
    AutoModelForSequenceClassification,
    AutoTokenizer,
    DataCollatorWithPadding,
    Trainer,
    TrainingArguments,
)

model_name = "distilbert/distilbert-base-uncased"
tokenizer = AutoTokenizer.from_pretrained(model_name)
model = AutoModelForSequenceClassification.from_pretrained(model_name, num_labels=2)

train = load_dataset("cornell-movie-review-data/rotten_tomatoes", split="train[:1000]")
train = train.map(lambda b: tokenizer(b["text"], truncation=True, max_length=64), batched=True)

args = TrainingArguments(output_dir="tmp-trainer", per_device_train_batch_size=16, report_to="none", use_cpu=True)
trainer = Trainer(
    model=model,
    args=args,
    train_dataset=train,
    processing_class=tokenizer,
    data_collator=DataCollatorWithPadding(tokenizer),
)

loader = trainer.get_train_dataloader()
batch = next(iter(loader))
print("Batches per epoch:", len(loader))
print({k: tuple(v.shape) for k, v in batch.items()})
print("Columns dropped because the model does not use them:", sorted(set(train.column_names) - set(batch) - {"label"}))
```

```text
Batches per epoch: 63
{'input_ids': (16, 47), 'attention_mask': (16, 47), 'labels': (16,)}
Columns dropped because the model does not use them: ['text', 'token_type_ids']
```

### 6.2 Intermediate example

Train for 60 steps then predict on validation and save the model. The saved folder loads straight into pipeline because Trainer saved the tokenizer and id2label with it. Numbers are from a real CPU run with seed 42 and will differ a little on other hardware.

```python
import numpy as np
from datasets import load_dataset
from transformers import (
    AutoModelForSequenceClassification,
    AutoTokenizer,
    DataCollatorWithPadding,
    Trainer,
    TrainingArguments,
    pipeline,
)

model_name = "distilbert/distilbert-base-uncased"
tokenizer = AutoTokenizer.from_pretrained(model_name)
model = AutoModelForSequenceClassification.from_pretrained(
    model_name, num_labels=2, id2label={0: "neg", 1: "pos"}, label2id={"neg": 0, "pos": 1}
)

reviews = load_dataset("cornell-movie-review-data/rotten_tomatoes")
tok = lambda b: tokenizer(b["text"], truncation=True, max_length=64)
train = reviews["train"].shuffle(seed=42).select(range(1000)).map(tok, batched=True)
val = reviews["validation"].shuffle(seed=42).select(range(200)).map(tok, batched=True)

args = TrainingArguments(output_dir="rt-small", max_steps=60, per_device_train_batch_size=16,
                         save_strategy="no", report_to="none", use_cpu=True, seed=42)
trainer = Trainer(model=model, args=args, train_dataset=train, processing_class=tokenizer,
                  data_collator=DataCollatorWithPadding(tokenizer))
trainer.train()

out = trainer.predict(val)
preds = np.argmax(out.predictions, axis=-1)
print("Validation accuracy:", round(float((preds == out.label_ids).mean()), 3))
print("Predicted pos / neg:", int((preds == 1).sum()), "/", int((preds == 0).sum()))

trainer.save_model("rt-small/final")
clf = pipeline("text-classification", model="rt-small/final")
print(clf(["A warm and funny film.", "Two hours I will never get back."]))
```

```text
Validation accuracy: 0.8
Predicted pos / neg: 103 / 97
[{'label': 'pos', 'score': 0.9151998162269592}, {'label': 'neg', 'score': 0.7573599815368652}]
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team fine tunes DistilBERT on a few thousand labelled support tickets with Trainer. compute_metrics reports accuracy and F1 every epoch and load_best_model_at_end keeps the best checkpoint. The final model and tokenizer are pushed to a private Hub repository and served behind an API.

---

## 7. Code Implementation

### 7.1 Complete implementation

The script below fine tunes DistilBERT on 1,000 movie reviews for one epoch on CPU. It evaluates before and after training so you can see that training actually helped. It took about 25 seconds on a laptop CPU. The output is from a real run.

```python
import numpy as np
from datasets import load_dataset
from transformers import (
    AutoModelForSequenceClassification,
    AutoTokenizer,
    DataCollatorWithPadding,
    Trainer,
    TrainingArguments,
)

model_name = "distilbert/distilbert-base-uncased"
tokenizer = AutoTokenizer.from_pretrained(model_name)
model = AutoModelForSequenceClassification.from_pretrained(
    model_name,
    num_labels=2,
    id2label={0: "neg", 1: "pos"},
    label2id={"neg": 0, "pos": 1},
)

reviews = load_dataset("cornell-movie-review-data/rotten_tomatoes")
train = reviews["train"].shuffle(seed=42).select(range(1000))
val = reviews["validation"].shuffle(seed=42).select(range(200))

def tokenize(batch):
    return tokenizer(batch["text"], truncation=True, max_length=64)

train = train.map(tokenize, batched=True)
val = val.map(tokenize, batched=True)

def compute_metrics(eval_pred):
    logits, labels = eval_pred
    preds = np.argmax(logits, axis=-1)
    return {"accuracy": float((preds == labels).mean())}

args = TrainingArguments(
    output_dir="rt-distilbert",
    num_train_epochs=1,
    per_device_train_batch_size=16,
    per_device_eval_batch_size=32,
    learning_rate=5e-5,
    eval_strategy="epoch",
    save_strategy="no",
    logging_steps=20,
    report_to="none",
    use_cpu=True,
    seed=42,
)

trainer = Trainer(
    model=model,
    args=args,
    train_dataset=train,
    eval_dataset=val,
    processing_class=tokenizer,
    data_collator=DataCollatorWithPadding(tokenizer),
    compute_metrics=compute_metrics,
)

before = trainer.evaluate()
print(f"Accuracy before training: {before['eval_accuracy']:.2f}")
result = trainer.train()
print(f"Steps: {result.global_step}  train loss: {result.training_loss:.3f}")
after = trainer.evaluate()
print(f"Accuracy after training: {after['eval_accuracy']:.2f}")
```

```text
Accuracy before training: 0.54
Steps: 63  train loss: 0.587
Accuracy after training: 0.77
```

Trainer also prints its own log lines such as {'loss': ..., 'learning_rate': ..., 'epoch': ...} every 20 steps and the evaluation metrics at the end of the epoch.

### 7.2 Code explanation

- The model is loaded with num_labels=2 and label names. Its classification head is new so Transformers reports those weights as missing which is expected.
- The data is shuffled before select because the raw splits can be sorted by label. Training on the first 1,000 rows of a sorted split would show the model only one class.
- processing_class=tokenizer saves the tokenizer with the model. The old tokenizer= argument was removed in Transformers 5.
- compute_metrics turns logits into predictions and returns accuracy. Trainer adds the eval_ prefix.
- Accuracy went from 0.54 (random head) to 0.77 after 63 steps on a small sample. More data and epochs raise it further.

### 7.3 Best coding practices

- Shuffle and check the label balance of your training data before training.
- Pass processing_class and a data collator so batches are padded dynamically.
- Always pass an eval_dataset and compute_metrics so you see real metrics and not only loss.
- Evaluate once before training to get a baseline.
- Set report_to explicitly so you know where logs go.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Transformers provides Trainer and TrainingArguments and data collators.
- Datasets provides the tokenized train and eval datasets.
- Accelerate runs Trainer on several GPUs and handles mixed precision.
- TRL builds SFTTrainer and DPOTrainer on top of Trainer for language model fine tuning.

### 8.2 Frameworks

Accelerate powers Trainer's device handling and distributed training. DeepSpeed and FSDP can be switched on through TrainingArguments for models too big for one GPU.

### 8.3 Tools

TensorBoard and Weights and Biases and MLflow and Trackio are supported through report_to. Trainer logs loss and learning rate and metrics to whichever you choose.

### 8.4 When to use each

Use Trainer for standard supervised fine tuning of Transformers models. Use TRL trainers for chat and preference fine tuning of language models. Use a manual PyTorch loop or Accelerate directly when the training step itself is unusual such as several models updated together.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Removes boilerplate for batching and devices and mixed precision and checkpoints.
- Same code runs on CPU and one GPU and many GPUs.
- Built in evaluation and logging and checkpoint resume and Hub upload.

### 9.2 Drawbacks

- Unusual training steps need subclassing and overriding methods such as compute_loss.
- Silent defaults such as removing unused columns can surprise you.
- It has many options and the error messages can be long.

### 9.3 Trade-offs

Trainer trades some flexibility for a loop that is tested and complete. For most fine tuning that trade is worth it. When you need full control write your own loop with Accelerate.

### 9.4 Common mistakes

- Passing an untokenized dataset or one with string labels.
- Using the removed tokenizer= argument from old tutorials instead of processing_class=.
- Training on a sorted split without shuffling first.
- Forgetting eval_dataset so evaluation cannot run.
- Naming the label column something other than label or labels.

---

## 10. Best Practices

### 10.1 Industry standards

Teams log a baseline evaluation and track metrics every epoch. They keep the best checkpoint and push the final model and tokenizer together.

### 10.2 Optimization techniques

Use dynamic padding with a data collator. Turn on mixed precision on GPUs. Use gradient accumulation when the batch does not fit in memory.

### 10.3 Performance recommendations

Tune batch size to fill the GPU without running out of memory. auto_find_batch_size can find a size that fits.

---

## 11. Real Company Usage

### 11.1 Hugging Face

The official Transformers example scripts such as run_glue.py and run_ner.py are built on Trainer.

### 11.2 TRL

TRL's SFTTrainer and DPOTrainer and GRPOTrainer extend Trainer. They are widely used to fine tune open language models.

### 11.3 Sentence Transformers

Sentence Transformers v3 introduced SentenceTransformerTrainer which is built on the Transformers Trainer.

### 11.4 SetFit

SetFit is a Hugging Face library for few shot text classification whose trainer follows the same Trainer style API.

### 11.5 Axolotl

Axolotl is an open source fine tuning tool that builds its training on top of Transformers and TRL trainers.

### 11.6 Hugging Face course

The Hugging Face LLM course teaches fine tuning with Trainer before showing the same loop written manually with Accelerate.

### 11.7 Production architecture

A typical setup is a training script that loads a versioned dataset and runs Trainer on a GPU machine. It logs to an experiment tracker and pushes the best model to the Hub. A separate service loads that model for inference.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fine tune a sentiment classifier on a small sample and compare it with the untrained model.

### 12.2 Step-by-step implementation

1. Load and shuffle rotten_tomatoes and select 2,000 training rows and 500 validation rows.
2. Tokenize with a batched map and create a Trainer with a data collator and compute_metrics.
3. Run trainer.evaluate() before training and note the accuracy.
4. Train for two epochs and evaluate again.
5. Save the model and load it with pipeline to classify five of your own sentences.

### 12.3 Production-ready approach

A production ready approach shuffles and checks data and records a baseline. It evaluates every epoch with real metrics and keeps the best checkpoint. It saves the tokenizer with the model and logs everything to a tracker.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common errors are ValueError about the model not returning a loss which means no labels reached the model and TypeError about an unexpected tokenizer argument from old tutorial code. Another is KeyError on a column that Trainer removed because remove_unused_columns is on.

### 13.2 Debugging techniques

Call trainer.get_train_dataloader() and inspect one batch as in the beginner example. Check that labels are present and shapes look right. Train on 50 rows for a few steps first: the loss should drop fast. If it does not the data or labels are wrong.

### 13.3 Monitoring

Watch training loss and eval loss and your metric each epoch. Eval loss rising while training loss falls means overfitting.

### 13.4 Logging

Set logging_steps and report_to so every run is recorded with its arguments and metrics.

### 13.5 Security

Use hub_private_repo or a private repository when pushing models trained on private data. Keep tokens in environment variables.

### 13.6 Cost optimization

Start with a small model and a sample of data to check the pipeline before paying for long GPU runs.

---

## 14. Summary

### 14.1 Key takeaways

- Trainer runs the full training loop and evaluation and prediction for a Transformers model.
- It needs a model and TrainingArguments and tokenized datasets plus a collator and compute_metrics.
- Use processing_class for the tokenizer. The tokenizer argument was removed in Transformers 5.

### 14.2 Important points to remember

- Shuffle data and evaluate a baseline before training.
- Inspect a batch from get_train_dataloader when debugging.
- The next lesson covers TrainingArguments.

### 14.3 Quick revision

Trainer wraps the training loop from the PyTorch category: batching and loss and backward and optimizer and scheduler steps plus evaluation logging and checkpoints. Give it a model and TrainingArguments and tokenized data and call train. The next lesson covers TrainingArguments.

