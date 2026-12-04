# SFT Training Pipeline

*AI Engineer › Fine-Tuning › Supervised Fine-Tuning (SFT)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/sft-training-pipeline

The previous lesson covered curriculum learning which changes the order of training examples on purpose. This final lesson of the module puts everything together. It walks through the SFT training pipeline: the full sequence of steps that turns a raw dataset and a base model into a fine-tuned model you can trust and reproduce.

![A prepared dataset loading a model training it evaluating it and saving the fine-tuned model](../images/sft-training-pipeline/1785861774676-278558277.png)

*This is exactly the SFT training pipeline at a glance: a defined sequence from prepared data all the way to a saved fine-tuned model.*

---

## 1. Introduction

### 1.1 What is it?

The SFT training pipeline is the repeatable chain of stages for one fine-tuning run. Data is validated and cleaned. It is formatted with the chat template and tokenized with prompt tokens masked. It is split and shuffled. Then the model is trained with evaluation and checkpoints. The best checkpoint is tested on held out data and saved along with the exact config that produced it.

In code this is usually a short script built on the Hugging Face Trainer or TRL SFTTrainer plus a config file. The value is not in any single line. It is in running the same stages the same way every time.

### 1.2 Why does it exist?

A fine-tuning run touches many moving parts such as data files and templates and tokenizers. It also depends on hyperparameters and hardware and random seeds. If any of these change silently you cannot explain why one run was better than another. A defined pipeline makes each stage explicit so runs can be compared and debugged and repeated months later.

### 1.3 Why should you learn it?

Every later module builds on this pipeline. PEFT and LoRA change the model stage. Training fundamentals tune the optimiser stage and evaluation modules extend the evaluation stage. If you understand the full pipeline you will know exactly where each later technique plugs in.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A dabbawala network in Mumbai delivers lakhs of lunch boxes daily with very few errors because every box goes through the same fixed stages of pickup and coding and sorting at the station and then train transfer and delivery. Each stage has a clear check. An SFT pipeline gives fine-tuning the same fixed stages and checks.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team fine-tuned a support model in a notebook and got great results. Two months later nobody could reproduce it. The dataset file had been edited. The learning rate was changed in a cell and the best checkpoint was overwritten. A scripted pipeline with versioned data and a config file and saved checkpoints would have made the run reproducible.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Each earlier lesson in this module explained one piece such as what SFT is or chat formatting or task and multi task data and ordering. This lesson shows the order in which those pieces run and the checks between them so a real fine-tuning project works end to end.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Pipeline stage | One step such as validate or tokenize or train or evaluate or save |
| Data collator | The function that pads a batch and builds input_ids and attention_mask and labels |
| Training loop | Forward pass then loss then backward pass then optimiser step. Repeated for every batch |
| Evaluation strategy | How often validation runs such as every epoch or every N steps |
| Checkpoint | A saved copy of model weights and optimiser state at a point in training |
| Best checkpoint | The checkpoint with the best validation metric. Not always the last one |
| Run config | All settings for a run including data version and base model and template and hyperparameters and seed |

### 3.2 Fundamental principles

Three principles hold the pipeline together. Every stage validates its input so bad data stops early. Every run is defined by a config and a seed so it can be repeated. Model selection uses held out data. The final model is the best checkpoint on validation and not simply the last one. Validation loss alone is not enough either. You must read sample outputs because a model can have low loss and still get the important tokens wrong.

![An ad hoc training script being hard to reproduce or debug compared with a defined SFT pipeline being reliable and repeatable](../images/sft-training-pipeline/1785861781086-143529747.png)

*This comparison is exactly why a defined pipeline matters: it turns fine-tuning from a fragile one-off effort into something dependable.*

### 3.3 Important components

- Data stage that loads and validates and deduplicates and versions the dataset.
- Formatting stage that applies the chat template and tokenizes and masks prompt tokens with -100.
- Split and shuffle stage that builds train and validation sets without leakage.
- Training stage where the model and optimiser and learning rate schedule and batch size are set in one config.
- Evaluation and checkpoint stage that validates on a schedule and keeps the best checkpoint and reads sample outputs.
- Export stage that saves the final model and tokenizer and run config together.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Load raw data and drop empty and malformed and duplicate rows.
> - Format with the chat template and tokenize with prompt masking.
> - Split into train and validation and shuffle the training set.
> - Load the base model and tokenizer at a pinned revision.
> - Set the config with learning rate and epochs and batch size and evaluation and save strategy and seed.
> - Train while evaluating and checkpointing on schedule.
> - Reload the best checkpoint and run sample generations and a held out test.
> - Save the model with the tokenizer and the run config.

### 4.2 Internal processing

Inside the training stage the Trainer pulls a shuffled batch. The data collator pads it and builds labels. The model computes the loss on unmasked tokens. Gradients are computed and the optimiser updates weights following the learning rate schedule. At each evaluation point the Trainer runs the validation set and records the loss and saves a checkpoint. With load_best_model_at_end it reloads the checkpoint with the best validation metric when training finishes.

![A prepared dataset loading a base model the training loop running and monitored and the fine-tuned model saved](../images/sft-training-pipeline/1785861783409-30960845.png)

*This flow is exactly the standard SFT training pipeline pattern tying together data model and training into one working process.*

### 4.3 Data flow

Data flows from raw JSONL to cleaned rows. Then to token IDs and labels and then to padded batches. Metrics flow the other way into logs and dashboards. Artefacts flow out as checkpoints and a final model folder that also stores the run config. Keeping these three flows separate and logged is what makes a run reproducible.

![SFT pipeline stages including data loading the training loop and checkpointing and evaluation](../images/sft-training-pipeline/1785861787239-363975703.png)

*These are exactly the core stages that make up a real working SFT training pipeline.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A dataset and base model drive an SFT training pipeline with checkpoints saved during training producing a final fine-tuned model.

![A dataset and base model driving an SFT training pipeline checkpoints saved during training producing a final fine-tuned model](../images/sft-training-pipeline/1785861790160-802993368.png)

*This end-to-end view is exactly how the SFT training pipeline fits within the broader supervised fine-tuning covered throughout this module closing it out.*

### 5.2 Component interaction

- The next module covers parameter efficient fine-tuning starting with what PEFT is. PEFT changes the model stage of this pipeline so only a small set of weights is trained.
- This lesson connects every earlier lesson in this module: SFT basics and chat formatting and task and multi task data and curriculum ordering all plug into its stages.
- It builds on the dataset preparation module before it which supplies the cleaned and templated and packed and shuffled data.
- It connects to training loops and checkpointing in Deep Learning Fundamentals which explain what the Trainer does for you here.

### 5.3 Scalability considerations

The same pipeline should run a 50 example smoke test on a laptop and a 200,000 example job on GPUs by changing only the config. As runs grow add gradient accumulation for larger effective batches. Add bf16 precision and PEFT to save memory and use multi GPU launch with Accelerate or DeepSpeed. Checkpoint more often on long runs so a crash costs minutes not days.

### 5.4 Where it fits in production

In production the pipeline runs as a job: a script plus a config in Git. The dataset is pinned by version or hash and the base model by revision. Results are logged to an experiment tracker. A model is promoted only after it passes the evaluation stage and a human review of sample outputs.

---

## 6. Examples

### 6.1 Beginner example

Start every new project with a smoke test. Run the full pipeline on 50 examples for a few steps. It should finish in minutes and prove that data loading and masking and training and evaluation and saving all work before you spend money on a large run.

### 6.2 Intermediate example

A realistic production run uses TRL with LoRA. A config like the one below sets accumulation and a cosine schedule with warmup. It evaluates and saves checkpoints every 200 steps and loads the best checkpoint. It needs a GPU and downloads a model so it is a template. In Transformers 5 a float warmup_steps below 1 is read as a ratio of total steps.

```python
from datasets import load_dataset
from peft import LoraConfig
from trl import SFTConfig, SFTTrainer

data = load_dataset("json", data_files={"train": "train.jsonl", "eval": "eval.jsonl"})

config = SFTConfig(
    output_dir="support-sft",
    num_train_epochs=2,
    per_device_train_batch_size=4,
    gradient_accumulation_steps=4,
    learning_rate=2e-4,
    lr_scheduler_type="cosine",
    warmup_steps=0.03,
    max_length=2048,
    assistant_only_loss=True,
    bf16=True,
    eval_strategy="steps",
    eval_steps=200,
    save_strategy="steps",
    save_steps=200,
    save_total_limit=2,
    load_best_model_at_end=True,
    seed=42,
    report_to="none",
)
lora = LoraConfig(r=16, lora_alpha=32, lora_dropout=0.05, target_modules="all-linear", task_type="CAUSAL_LM")

trainer = SFTTrainer(
    model="Qwen/Qwen2.5-1.5B-Instruct",
    args=config,
    train_dataset=data["train"],
    eval_dataset=data["eval"],
    peft_config=lora,
)
trainer.train()
trainer.save_model("support-sft/final")
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A fintech team keeps its SFT pipeline in Git as one training script and one YAML config per run. Each run pins the dataset version and the base model revision and the chat template. The job trains a LoRA adapter on two GPUs. It evaluates every 200 steps and keeps the best two checkpoints. After training it runs 300 held out prompts and saves outputs for review. The run config and metrics are stored with the adapter so any release can be traced back to its exact data and settings.

---

## 7. Code Implementation

### 7.1 Complete implementation

The script below runs a complete SFT pipeline with the real Hugging Face Trainer on a tiny GPT-2 style model built from scratch so it runs on a CPU in seconds. It cleans data and masks prompts and splits. It trains with per epoch evaluation and checkpoints and reloads the best checkpoint. Then it samples an output and saves the model with its run config.

```python
import json
import math

import torch
from datasets import Dataset, disable_progress_bars
from transformers import GPT2Config, GPT2LMHeadModel, PrinterCallback, Trainer, TrainingArguments, set_seed
from transformers.utils import logging

logging.set_verbosity_error()
logging.disable_progress_bar()
disable_progress_bars()
set_seed(42)

raw = [{"prompt": f"Status of order {n}? ", "completion": f"Order {n} is on the way."} for n in range(101, 125)]
raw += [{"prompt": "", "completion": "orphan answer"}, dict(raw[0])]

seen, rows = set(), []
for ex in raw:
    key = (ex["prompt"], ex["completion"])
    if ex["prompt"].strip() and ex["completion"].strip() and key not in seen:
        seen.add(key)
        rows.append(ex)
print(f"1. data: {len(raw)} raw -> {len(rows)} clean rows")

chars = sorted({c for ex in rows for c in ex["prompt"] + ex["completion"]})
stoi = {c: i + 1 for i, c in enumerate(chars)}
EOS = len(stoi) + 1


def tokenize(ex):
    p = [stoi[c] for c in ex["prompt"]]
    r = [stoi[c] for c in ex["completion"]] + [EOS]
    return {"input_ids": p + r, "labels": [-100] * len(p) + r}


ds = Dataset.from_list(rows).map(tokenize, remove_columns=["prompt", "completion"])
splits = ds.train_test_split(test_size=0.2, seed=42)
print(f"2. split: {len(splits['train'])} train / {len(splits['test'])} eval")


def collate(batch):
    width = max(len(b["input_ids"]) for b in batch)
    pad = lambda xs, v: [x + [v] * (width - len(x)) for x in xs]
    return {
        "input_ids": torch.tensor(pad([b["input_ids"] for b in batch], 0)),
        "labels": torch.tensor(pad([b["labels"] for b in batch], -100)),
        "attention_mask": torch.tensor(pad([[1] * len(b["input_ids"]) for b in batch], 0)),
    }


model = GPT2LMHeadModel(GPT2Config(vocab_size=EOS + 1, n_positions=64, n_embd=64, n_layer=2,
                                   n_head=2, bos_token_id=EOS, eos_token_id=EOS, pad_token_id=0))
args = TrainingArguments(
    output_dir="sft-out",
    num_train_epochs=10,
    per_device_train_batch_size=2,
    learning_rate=3e-3,
    eval_strategy="epoch",
    save_strategy="epoch",
    save_total_limit=1,
    load_best_model_at_end=True,
    metric_for_best_model="eval_loss",
    logging_strategy="no",
    report_to="none",
    disable_tqdm=True,
    use_cpu=True,
    dataloader_pin_memory=False,
)
trainer = Trainer(model=model, args=args, train_dataset=splits["train"],
                  eval_dataset=splits["test"], data_collator=collate)
trainer.remove_callback(PrinterCallback)
result = trainer.train()
print(f"3. train: {result.global_step} steps, final train loss {result.training_loss:.3f}")

evals = [round(h["eval_loss"], 2) for h in trainer.state.log_history if "eval_loss" in h]
print("4. eval loss per epoch:", evals)
print("   best checkpoint:", trainer.state.best_model_checkpoint)
metrics = trainer.evaluate()
print(f"   reloaded best model eval loss {metrics['eval_loss']:.3f} (perplexity {math.exp(metrics['eval_loss']):.1f})")

itos = {i: c for c, i in stoi.items()}
prompt = "Status of order 150? "
ids = torch.tensor([[stoi[c] for c in prompt]])
model = trainer.model.eval()
with torch.no_grad():
    for _ in range(30):
        nxt = model(input_ids=ids).logits[0, -1].argmax().item()
        if nxt == EOS:
            break
        ids = torch.cat([ids, torch.tensor([[nxt]])], dim=1)
print("5. sample:", prompt + "".join(itos.get(i, "?") for i in ids[0, len(prompt):].tolist()))

trainer.save_model("sft-out/final")
with open("sft-out/final/run_config.json", "w") as f:
    json.dump({"seed": 42, "rows": len(rows), "lr": args.learning_rate, "epochs": args.num_train_epochs}, f)
print("6. saved: sft-out/final")

# Output:
# 1. data: 26 raw -> 24 clean rows
# 2. split: 19 train / 5 eval
# 3. train: 100 steps, final train loss 0.558
# 4. eval loss per epoch: [1.53, 0.7, 0.36, 0.24, 0.22, 0.21, 0.19, 0.2, 0.2, 0.19]
#    best checkpoint: sft-out/checkpoint-70
#    reloaded best model eval loss 0.192 (perplexity 1.2)
# 5. sample: Status of order 150? Order 111 is on the way.
# 6. saved: sft-out/final
```

### 7.2 Code explanation

- Stage 1 drops the empty row and the duplicate so 26 raw rows become 24 clean ones.
- Stage 2 tokenizes with prompt labels set to -100 and splits with a fixed seed. The custom collate pads input_ids with 0 and labels with -100.
- Stage 3 uses TrainingArguments with eval_strategy and save_strategy set to epoch. save_total_limit=1 with load_best_model_at_end keeps the best checkpoint on disk.
- Stage 4 shows validation loss falling from 1.53 to 0.19. The best checkpoint is checkpoint-70 from epoch 7 and it is reloaded at the end.
- Stage 5 is the important lesson. Validation loss is very low but the model answers order 111 for order 150. It learned the sentence pattern but not to copy the number. Only reading samples reveals this.
- Stage 6 saves the model and a run_config.json next to it.

### 7.3 Best coding practices

- Keep the pipeline in a script and a config file under version control and not in notebook cells.
- Fix and log the seed and data version and base model revision and chat template.
- Evaluate on a schedule and keep the best checkpoint not just the last.
- Always generate and read sample outputs at the end of a run.
- Run a small smoke test before every large run.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers Trainer and TrainingArguments for the training loop and evaluation and checkpoints.
- TRL SFTTrainer and SFTConfig which add SFT specific features such as completion only and assistant only loss and packing.
- PEFT for LoRA and QLoRA in the model stage.
- Accelerate and DeepSpeed for multi GPU training.

### 8.2 Frameworks

Axolotl and LLaMA-Factory and Unsloth wrap the whole pipeline in a YAML or CLI config with presets for many models. They are a fast way to get a correct pipeline when you do not need custom code.

### 8.3 Tools

Weights and Biases and MLflow and TensorBoard track loss curves and configs. lm-evaluation-harness runs standard benchmarks. DVC or dataset hashes in object storage keep data versions pinned.

### 8.4 When to use each

Use TRL directly when you need custom data or loss logic. Use Axolotl or LLaMA-Factory for config driven runs across many models. Use a managed fine-tuning API when you do not want to run GPUs. Whatever the tool keep the same stages and the same checks.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Runs are reproducible and comparable.
- Bad data and masking bugs are caught early by stage checks.
- Checkpoints protect long runs from crashes and let you pick the best model.
- The same pipeline scales from a laptop smoke test to multi GPU jobs.

### 9.2 Drawbacks

- Building a clean pipeline takes upfront effort.
- Too much ceremony can slow down early experiments.
- Checkpoints use a lot of disk for large models.
- A pipeline can give false confidence if its evaluation stage is weak.

### 9.3 Trade-offs

A defined pipeline trades some upfront engineering for runs you can trust. Keep it light for early experiments with a smoke test and a config file. Then add tracking and data versioning and review gates as the project moves toward production.

### 9.4 Common mistakes

- Picking the last checkpoint instead of the best one on validation.
- Judging a run only by loss without reading outputs.
- Changing settings in notebook cells without recording them.
- Evaluating on data that leaked from the training set.
- Skipping a smoke test and discovering a masking bug after hours of GPU time.

---

## 10. Best Practices

### 10.1 Industry standards

The accepted practice is a scripted pipeline with a versioned config and pinned data and model versions. It uses scheduled evaluation and checkpoints with best checkpoint selection and a final review of sample outputs.

### 10.2 Optimization techniques

Use gradient accumulation to reach a useful effective batch size on small GPUs. Use bf16 where the hardware supports it and LoRA to cut memory. Pack short examples when the trainer supports it correctly.

### 10.3 Performance recommendations

Evaluate often enough to catch overfitting early but not so often that evaluation dominates run time. Keep at most two or three checkpoints on disk for large models.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI's fine-tuning API runs a managed SFT pipeline. You upload training and validation files. It validates the format and trains and reports training and validation loss per step. It also saves checkpoints from the last epochs that you can use.

### 11.2 Google

Google Cloud Vertex AI supervised tuning runs a managed pipeline for Gemini models with training and validation datasets and reports metrics for each tuning job.

### 11.3 Meta

Meta's torchtune library provides ready SFT and LoRA recipes for Llama and other models with YAML configs and checkpointing built in.

### 11.4 Hugging Face

Hugging Face's alignment-handbook publishes the full recipes and configs used for models such as Zephyr so others can rerun the same SFT pipeline.

### 11.5 Amazon

Amazon SageMaker and Bedrock run fine-tuning as managed jobs with training data in S3 with logged metrics and saved model artefacts.

### 11.6 Microsoft

Microsoft's DeepSpeed powers large scale training pipelines and Azure AI Foundry runs managed fine-tuning jobs with training and validation files.

### 11.7 Production architecture

A typical production system keeps the pipeline in Git and runs it as a GPU job. It pulls a pinned dataset version and logs to an experiment tracker. It stores the best checkpoint with its config in a model registry and only then hands it to evaluation and deployment.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a reproducible SFT pipeline script with a config file and run it twice to prove it gives the same result.

### 12.2 Step-by-step implementation

1. Start from the code in section 7 and move every setting into a JSON or YAML config.
2. Add a data validation stage that fails on empty or malformed or duplicate rows.
3. Add a smoke test mode that trains on 20 examples for a few steps.
4. Run the full pipeline twice with the same seed and confirm the metrics match.
5. Change the learning rate in the config and compare the two runs side by side.
6. Add a stage that writes sample generations to a file for review.

### 12.3 Production-ready approach

A production ready approach is a scripted pipeline with a versioned config and pinned data and base model. It adds a smoke test and scheduled evaluation with best checkpoint selection. It ends with sample output review and an experiment tracker. With these the model that ships can always be traced back to how it was made.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs include padding tokens counted in the loss and a missing end of sequence token. Others are a tokenizer or template mismatch between training and serving and resuming from a checkpoint with a different config. Another is a validation set that silently overlaps the training set.

### 13.2 Debugging techniques

Run the smoke test and decode one batch to check masking. If loss does not fall check the learning rate and labels. If validation loss rises early reduce epochs or learning rate. When a run crashes resume with trainer.train(resume_from_checkpoint=True) so it continues from the latest checkpoint.

### 13.3 Monitoring

Track training loss and validation loss and learning rate. Also track gradient norm and GPU memory and throughput. A sudden spike in gradient norm or loss usually points to bad data or a learning rate that is too high.

### 13.4 Logging

Log the run config and dataset version or hash and base model revision. Log library versions and seed and the path of the best checkpoint for every run.

### 13.5 Security

Training data and checkpoints may contain personal data or memorised secrets. Store them in access controlled buckets. Do not push checkpoints to public model hubs without review.

### 13.6 Cost optimization

Smoke tests catch bugs before expensive runs. Checkpoints prevent full restarts after crashes. Early stopping on validation loss avoids paying for epochs that only overfit.

---

## 14. Summary

### 14.1 Key takeaways

- The SFT pipeline runs fixed stages that validate data then format and mask then split and shuffle then train and evaluate and checkpoint and save.
- Every run is defined by a versioned config and a seed.
- The final model is the best checkpoint on validation and must be checked by reading outputs.
- The same pipeline should scale from a smoke test to a large GPU job.

### 14.2 Important points to remember

- Low validation loss does not guarantee correct outputs.
- Save the run config next to every model.
- Resume crashed runs from the latest checkpoint.
- The next module covers parameter efficient fine-tuning starting with what PEFT is.

### 14.3 Quick revision

The SFT training pipeline chains data validation and formatting and splitting and training and evaluation and saving into one repeatable run defined by a config and a seed. It keeps the best checkpoint and checks real outputs before anything ships. This closes the supervised fine-tuning module and the next module covers parameter efficient fine-tuning starting with what PEFT is.

