# TrainingArguments

*AI Engineer › Hugging Face Ecosystem › Training Models* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/huggingface/trainingarguments

The previous lesson introduced the Trainer API. This lesson covers TrainingArguments: the settings object that tells Trainer how long to train and how big each batch is and how fast to learn and when to evaluate and save and where to log.

![Trainer covered earlier needing to know exactly how to train TrainingArguments setting every detail learning rate to batch size resulting in training behaves exactly as deliberately configured](../images/trainingarguments/1785939572540-282385091.png)

*This is exactly what TrainingArguments does: giving the Trainer every important setting it needs deliberately chosen rather than left to chance.*

---

## 1. Introduction

### 1.1 What is it?

TrainingArguments is a dataclass in Transformers with well over a hundred fields. Only output_dir is commonly set every time and every other field has a default. In practice you set about ten of them: epochs or max_steps and batch sizes and learning rate and warmup and weight decay and the evaluation and saving and logging strategies and mixed precision.

### 1.2 Why does it exist?

Trainer itself stays the same for every task. What changes from one project to the next is the configuration: a small dataset on a laptop needs different settings from a large model on eight GPUs. Keeping all of it in one object makes runs easy to compare and reproduce. Trainer saves the arguments as training_args.bin in output_dir with every checkpoint.

### 1.3 Why should you learn it?

Most failed fine tuning runs come from settings rather than code: a learning rate that is too high or evaluation that never runs or checkpoints that fill the disk. Knowing the important fields and their defaults avoids these problems.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A thermostat with adjustable settings letting you set the exact temperature and schedule for your specific home works far better than one stuck permanently on a single generic default. TrainingArguments gives the Trainer that same deliberate adjustable control.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team copied a tutorial's TrainingArguments for a new classifier. It never evaluated during training and saved a checkpoint every 500 steps without a limit. The disk filled up overnight and the final model was not the best one. Setting eval_strategy and save_strategy to epoch with save_total_limit=2 and load_best_model_at_end=True fixed both problems.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The Trainer API lesson showed the loop. TrainingArguments decides every number inside that loop: how many steps run and what the learning rate is at each step and when metrics are computed.

---

## 3. Core Concepts

### 3.1 Key terminology

| Argument | Default | What it controls |
|---|---|---|
| output_dir | trainer_output | Where checkpoints and the final model are written |
| num_train_epochs / max_steps | 3 / -1 | How long to train. max_steps overrides epochs when set |
| per_device_train_batch_size | 8 | Rows per step on each GPU or CPU |
| gradient_accumulation_steps | 1 | Steps to accumulate before one optimizer update |
| learning_rate | 5e-5 | Peak learning rate of AdamW |
| lr_scheduler_type / warmup_steps | linear / 0 | Learning rate schedule. warmup_steps below 1 is a fraction of total steps |
| weight_decay | 0.0 | L2 style penalty applied by AdamW |
| eval_strategy / save_strategy | no / steps | When to evaluate and save: no or steps or epoch |
| save_total_limit | None | How many checkpoints to keep on disk |
| load_best_model_at_end | False | Reload the best checkpoint by metric_for_best_model after training |
| bf16 / fp16 | False | Mixed precision on supported GPUs |
| report_to | none | Logging integrations such as tensorboard or wandb or trackio |

### 3.2 Fundamental principles

The number of optimizer updates is what really defines a run. Effective batch size equals per_device_train_batch_size times gradient_accumulation_steps times the number of devices. Steps per epoch equal the number of rows divided by the effective batch size rounded up. The learning rate schedule and warmup and logging and evaluation intervals are all counted in these optimizer steps.

![Trainer's silent defaults alone working but may not suit your specific task compared with TrainingArguments deliberately configuring every important training setting](../images/trainingarguments/1785939574746-264524412.png)

*This comparison shows exactly why deliberate configuration matters: a default that works generically is not the same as a setting genuinely matched to your specific task.*

### 3.3 Important components

- Duration: num_train_epochs or max_steps.
- Batching: per_device_train_batch_size and per_device_eval_batch_size and gradient_accumulation_steps.
- Optimizer: learning_rate and weight_decay and optim (adamw_torch_fused by default) and max_grad_norm.
- Schedule: lr_scheduler_type and warmup_steps.
- Evaluation and saving: eval_strategy and save_strategy and save_total_limit and load_best_model_at_end and metric_for_best_model.
- Hardware and logging: bf16 or fp16 and gradient_checkpointing and logging_steps and report_to.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Set output_dir and the training length.
> - Pick a batch size that fits memory and use gradient accumulation to reach the effective batch size you want.
> - Set learning rate and warmup and weight decay.
> - Set eval_strategy and save_strategy to the same value and add save_total_limit and load_best_model_at_end.

### 4.2 Internal processing

When you create TrainingArguments it validates the combination of fields. For example load_best_model_at_end needs eval_strategy and save_strategy to match. When train() starts Trainer computes the total optimizer steps from the dataset size and batch settings. It builds the optimizer and scheduler from the arguments and uses the logging and evaluation and save intervals to decide when to call each callback.

![Deciding key settings like learning rate batch size and epochs creating a TrainingArguments object with those settings explicit passing that TrainingArguments object into the Trainer directly training runs using exactly the deliberately chosen configuration](../images/trainingarguments/1785939576590-440665660.png)

*This flow is exactly the practical process behind configuring the Trainer's behavior deliberately.*

### 4.3 Data flow

Values flow from TrainingArguments into every part of the loop. Batch sizes go to the DataLoader. learning_rate and weight_decay and optim go to the optimizer. warmup_steps and lr_scheduler_type go to the scheduler. The strategies and step counts drive the callback system that logs and evaluates and saves. report_to decides where the logs end up.

![Why deliberate TrainingArguments configuration matters including matching training behavior to your specific task and hardware constraints controlling checkpointing logging and evaluation frequency directly and documenting the exact training setup for reproducibility later](../images/trainingarguments/1785939578351-382422843.png)

*Recognizing these benefits together is exactly what a developer needs to see why TrainingArguments deserves real deliberate attention not just default values.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a project TrainingArguments is often built from a config file or command line flags with HfArgumentParser. The same script can then run a quick test on a laptop and a full run on a GPU machine just by changing arguments.

![A fine-tuning task needing training behavior matched to its specific needs TrainingArguments explicitly setting learning rate batch size and other key settings Trainer running using exactly that deliberately chosen configuration training behavior matched precisely to the task's real requirements](../images/trainingarguments/1785939579961-253345051.png)

*This end-to-end view is exactly how TrainingArguments fits into a real fine-tuning project needing deliberately matched behavior.*

### 5.2 Component interaction

- The previous lesson covered the Trainer API which reads every value set here.
- The next lesson covers Evaluation including compute_metrics and choosing metric_for_best_model.
- The learning rate scheduler lesson in the PyTorch category explains the linear schedule with warmup that Trainer uses by default.

### 5.3 Scalability considerations

When moving to bigger hardware raise per_device_train_batch_size until memory is nearly full. If the batch that fits is too small for stable training use gradient_accumulation_steps. On several GPUs the effective batch size grows with the number of devices so you may need to adjust the learning rate.

### 5.4 Where it fits in production

Production jobs keep TrainingArguments in version control with the code and log them with each run. training_args.bin in every checkpoint records exactly which settings produced a model.

---

## 6. Examples

### 6.1 Beginner example

Create TrainingArguments with only output_dir and print the defaults that matter most. Note that evaluation is off by default and checkpoints are saved every 500 steps. The output is from a real run on Transformers 5.

```python
from transformers import TrainingArguments

args = TrainingArguments(output_dir="out")
for name in ["learning_rate", "num_train_epochs", "per_device_train_batch_size",
             "optim", "lr_scheduler_type", "warmup_steps", "weight_decay",
             "eval_strategy", "save_strategy", "save_steps", "logging_steps", "seed"]:
    value = getattr(args, name)
    print(f"{name:<28} {getattr(value, 'value', value)}")
```

```text
learning_rate                5e-05
num_train_epochs             3.0
per_device_train_batch_size  8
optim                        adamw_torch_fused
lr_scheduler_type            linear
warmup_steps                 0
weight_decay                 0.0
eval_strategy                no
save_strategy                steps
save_steps                   500
logging_steps                500
seed                         42
```

### 6.2 Intermediate example

Check the step arithmetic and the learning rate schedule. 160 rows with batch size 8 and 2 accumulation steps give an effective batch of 16 so 10 optimizer steps per epoch and 20 in total. warmup_steps=0.2 means the first 20% of steps (4 steps) warm up. The logged learning rate rises to its peak and then decays linearly to zero. The output is from a real CPU run.

```python
import math
from datasets import load_dataset
from transformers import (AutoModelForSequenceClassification, AutoTokenizer,
                          DataCollatorWithPadding, Trainer, TrainingArguments)

name = "distilbert/distilbert-base-uncased"
tokenizer = AutoTokenizer.from_pretrained(name)
model = AutoModelForSequenceClassification.from_pretrained(name, num_labels=2)
train = load_dataset("cornell-movie-review-data/rotten_tomatoes", split="train").shuffle(seed=1).select(range(160))
train = train.map(lambda b: tokenizer(b["text"], truncation=True, max_length=48), batched=True)

args = TrainingArguments(
    output_dir="ta-steps",
    per_device_train_batch_size=8,
    gradient_accumulation_steps=2,
    num_train_epochs=2,
    learning_rate=4e-5,
    warmup_steps=0.2,
    logging_steps=2,
    save_strategy="no",
    report_to="none",
    use_cpu=True,
    disable_tqdm=True,
)
effective = args.per_device_train_batch_size * args.gradient_accumulation_steps
print("Effective batch size:", effective)
print("Expected optimizer steps:", math.ceil(len(train) / effective) * int(args.num_train_epochs))

trainer = Trainer(model=model, args=args, train_dataset=train,
                  data_collator=DataCollatorWithPadding(tokenizer))
trainer.train()
print("Actual optimizer steps:", trainer.state.global_step)
lrs = [round(log["learning_rate"] * 1e5, 1) for log in trainer.state.log_history if "learning_rate" in log]
print("Learning rate every 2 steps (x1e-5):", lrs)
```

```text
Effective batch size: 16
Expected optimizer steps: 20
Actual optimizer steps: 20
Learning rate every 2 steps (x1e-5): [1.0, 3.0, 3.8, 3.3, 2.8, 2.2, 1.8, 1.2, 0.8, 0.2]
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team fine tuning a classifier on a 24 GB GPU uses per_device_train_batch_size=32 with bf16 and a learning rate of 2e-5 with 10% warmup. It evaluates and saves every epoch and keeps two checkpoints and reloads the best by F1 at the end. The same script runs on a laptop for testing with max_steps=20 and use_cpu=True.

---

## 7. Code Implementation

### 7.1 Complete implementation

The script below uses a realistic set of arguments for fine tuning a classifier. It evaluates and saves every epoch and keeps at most two checkpoints and reloads the best one by accuracy. bf16 is turned on only when the GPU supports it. The output is from a real run and will vary slightly by hardware.

```python
import numpy as np
import torch
from datasets import load_dataset
from transformers import (AutoModelForSequenceClassification, AutoTokenizer,
                          DataCollatorWithPadding, Trainer, TrainingArguments)

name = "distilbert/distilbert-base-uncased"
tokenizer = AutoTokenizer.from_pretrained(name)
model = AutoModelForSequenceClassification.from_pretrained(name, num_labels=2)

reviews = load_dataset("cornell-movie-review-data/rotten_tomatoes")
tok = lambda b: tokenizer(b["text"], truncation=True, max_length=64)
train = reviews["train"].shuffle(seed=42).select(range(1000)).map(tok, batched=True)
val = reviews["validation"].shuffle(seed=42).select(range(200)).map(tok, batched=True)

def compute_metrics(eval_pred):
    logits, labels = eval_pred
    return {"accuracy": float((np.argmax(logits, axis=-1) == labels).mean())}

use_bf16 = torch.cuda.is_available() and torch.cuda.is_bf16_supported()

args = TrainingArguments(
    output_dir="rt-args",
    num_train_epochs=2,
    per_device_train_batch_size=16,
    per_device_eval_batch_size=64,
    learning_rate=3e-5,
    weight_decay=0.01,
    warmup_steps=0.1,
    lr_scheduler_type="linear",
    eval_strategy="epoch",
    save_strategy="epoch",
    save_total_limit=2,
    load_best_model_at_end=True,
    metric_for_best_model="accuracy",
    logging_steps=25,
    bf16=use_bf16,
    report_to="none",
    seed=42,
    disable_tqdm=True,
)

trainer = Trainer(model=model, args=args, train_dataset=train, eval_dataset=val,
                  processing_class=tokenizer, data_collator=DataCollatorWithPadding(tokenizer),
                  compute_metrics=compute_metrics)
trainer.train()

for log in trainer.state.log_history:
    if "eval_accuracy" in log:
        print(f"epoch {log['epoch']:.0f}: eval_loss={log['eval_loss']:.3f} accuracy={log['eval_accuracy']:.3f}")
print("Best checkpoint:", trainer.state.best_model_checkpoint)
print("Best accuracy:", trainer.state.best_metric)
```

```text
epoch 1: eval_loss=0.473 accuracy=0.765
epoch 2: eval_loss=0.438 accuracy=0.790
Best checkpoint: rt-args/checkpoint-126
Best accuracy: 0.79
```

### 7.2 Code explanation

- eval_strategy and save_strategy are both epoch which load_best_model_at_end requires.
- metric_for_best_model="accuracy" uses the key returned by compute_metrics. Trainer adds the eval_ prefix itself.
- 1,000 rows at batch size 16 give 63 steps per epoch so the epoch 2 checkpoint is checkpoint-126.
- warmup_steps=0.1 warms up over the first 10% of the 126 steps and the linear scheduler then decays to zero.
- evaluation_strategy and warmup_ratio from older tutorials no longer exist in Transformers 5. Use eval_strategy and a fractional warmup_steps.

### 7.3 Best coding practices

- Always set eval_strategy so you see validation metrics during training.
- Keep save_strategy equal to eval_strategy and set save_total_limit.
- Use warmup of about 5 to 10% of steps and a learning rate between 1e-5 and 5e-5 for BERT style fine tuning.
- Set report_to explicitly. In Transformers 5 the default is none.
- Use max_steps and a tiny dataset to test the full script before a long run.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Transformers provides TrainingArguments and HfArgumentParser which turns the fields into command line flags.
- TRL extends it with SFTConfig and DPOConfig which add fields for language model fine tuning.
- Accelerate reads the device and precision settings when Trainer runs.

### 8.2 Frameworks

Trainer reads every field when it builds the dataloaders and optimizer and scheduler and callbacks. Settings such as deepspeed and fsdp hand larger setups over to those frameworks.

### 8.3 Tools

TensorBoard and Weights and Biases and MLflow and Trackio receive logs when named in report_to. training_args.bin in each checkpoint can be loaded with torch.load(weights_only=False) to check what settings a model used.

### 8.4 When to use each

Use epochs for small datasets and max_steps for streaming or very large datasets where an epoch is not well defined. Use bf16 on GPUs that support it and fp16 only on older GPUs.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- One object records every setting of a run.
- Sensible defaults let you start with just output_dir.
- The same script scales from CPU tests to multi GPU runs by changing arguments.

### 9.2 Drawbacks

- Over a hundred fields make it easy to miss an important one.
- Field names change across major versions so old tutorials can break.
- Defaults such as no evaluation and unlimited checkpoints are rarely what you want.

### 9.3 Trade-offs

Using defaults is fast but rarely optimal. Tuning the important ten fields takes a little time and gives better and safer runs.

### 9.4 Common mistakes

- Using evaluation_strategy or warmup_ratio from old tutorials which raise TypeError in Transformers 5.
- Setting load_best_model_at_end without matching eval_strategy and save_strategy.
- Leaving save_total_limit unset and filling the disk.
- Using a learning rate such as 1e-3 that is far too high for fine tuning a pretrained transformer.
- Enabling fp16 or bf16 on hardware that does not support it.

---

## 10. Best Practices

### 10.1 Industry standards

Teams keep a tested base configuration per model size and change only a few fields per task. They save the arguments with the model and log them to the experiment tracker.

### 10.2 Optimization techniques

Use the largest batch that fits with gradient accumulation for the rest. Turn on bf16 and gradient_checkpointing for large models. Set dataloader_num_workers to keep the GPU fed.

### 10.3 Performance recommendations

Evaluate every epoch for small datasets and every few hundred steps for large ones. Evaluating too often slows training.

---

## 11. Real Company Usage

### 11.1 Hugging Face

The Transformers example scripts read TrainingArguments from the command line with HfArgumentParser so every field is a flag such as --learning_rate.

### 11.2 TRL

TRL's SFTConfig and DPOConfig subclass TrainingArguments so language model fine tuning uses the same fields plus a few extra ones.

### 11.3 Model cards

Model cards generated by Trainer list the training hyperparameters such as learning rate and batch size and scheduler taken from TrainingArguments.

### 11.4 BERT paper

The original BERT paper recommended fine tuning learning rates of 5e-5 or 3e-5 or 2e-5 with batch sizes of 16 or 32 for 2 to 4 epochs. These ranges still guide the defaults people choose.

### 11.5 Weights and Biases

Weights and Biases integrates with Trainer through report_to="wandb" and records every TrainingArguments field with the run.

### 11.6 Axolotl

Axolotl takes YAML configs whose keys largely map onto TrainingArguments fields.

### 11.7 Production architecture

A typical setup keeps arguments in a YAML or JSON file parsed by HfArgumentParser. CI runs the script with max_steps set to a small number and the real job runs with the full config.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare two TrainingArguments setups on the same small dataset.

### 12.2 Step-by-step implementation

1. Fine tune DistilBERT on 1,000 shuffled rotten_tomatoes reviews with default arguments plus eval_strategy="epoch".
2. Repeat with learning_rate=3e-5 and warmup_steps=0.1 and weight_decay=0.01.
3. Add save_strategy="epoch" and save_total_limit=2 and load_best_model_at_end=True.
4. Compare eval accuracy across runs and print trainer.state.best_model_checkpoint.
5. Try learning_rate=1e-3 and note what happens to the loss.

### 12.3 Production-ready approach

A production ready configuration sets duration and batch sizes and learning rate and warmup explicitly. It evaluates and saves on the same schedule with a checkpoint limit and keeps the best model. It turns on mixed precision when supported and logs to a tracker.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common errors are TypeError for removed names such as evaluation_strategy and a ValueError when load_best_model_at_end is set but the evaluation and save strategies do not match. A silent bug is a loss that becomes nan with fp16 or a learning rate that is too high.

### 13.2 Debugging techniques

Print the arguments with print(args) and compare with a run that worked. Run with max_steps=10 and logging_steps=1 to see the learning rate and loss at every step.

### 13.3 Monitoring

Watch the logged learning_rate to confirm warmup and decay. Track eval metrics per epoch to catch overfitting early.

### 13.4 Logging

Set logging_steps so you get at least 20 to 50 points per run. Store training_args.bin or the arguments as JSON with each model.

### 13.5 Security

Use hub_private_repo=True when push_to_hub is on and the data is private. Keep hub_token out of code and use environment variables.

### 13.6 Cost optimization

save_total_limit and evaluating less often save disk and time. bf16 and gradient accumulation let you use cheaper GPUs.

---

## 14. Summary

### 14.1 Key takeaways

- TrainingArguments holds every setting Trainer uses.
- Effective batch size is batch size times accumulation steps times devices and it decides the number of optimizer steps.
- Defaults evaluate never and save every 500 steps so set the strategies yourself.

### 14.2 Important points to remember

- Use eval_strategy and fractional warmup_steps in Transformers 5.
- Match eval_strategy and save_strategy when loading the best model.
- The next lesson covers Evaluation.

### 14.3 Quick revision

TrainingArguments sets the length and batch sizes and learning rate schedule and evaluation and saving and logging of a Trainer run. Set eval_strategy and save_strategy and save_total_limit yourself and check the step arithmetic. The next lesson covers Evaluation.

