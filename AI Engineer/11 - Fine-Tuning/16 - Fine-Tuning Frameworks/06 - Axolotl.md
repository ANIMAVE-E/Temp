# Axolotl

*AI Engineer › Fine-Tuning › Fine-Tuning Frameworks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/axolotl

The previous lesson covered Unsloth which speeds up fine-tuning with hand written GPU kernels. This lesson covers Axolotl an open source framework where the whole fine-tuning run (model dataset format adapter type hyperparameters and multi GPU settings) lives in one YAML file and you launch it with a single command instead of writing a training script.

![A YAML configuration file describing the entire fine-tuning setup declaratively letting training run without writing custom training code](../images/axolotl/1785871399129-946974564.png)

*This is exactly what Axolotl does: it lets a fine-tuning setup be described entirely in a configuration file running training without writing custom training code.*

---

## 1. Introduction

### 1.1 What is it?

Axolotl is a fine-tuning framework maintained by Axolotl AI. You write a YAML config that names a base model one or more datasets and their format an adapter such as LoRA or QLoRA and the training settings. The axolotl command line tool reads that file prepares the data and runs supervised fine-tuning or preference training (DPO KTO ORPO GRPO) using Transformers PEFT TRL and Accelerate underneath.

### 1.2 Why does it exist?

Every fine-tuning script you write by hand repeats the same work: load the model with the right quantization attach adapters format chat data with the right template mask the prompt tokens pack short examples and wire up multi GPU training. Small mistakes in this glue code silently hurt quality. Axolotl gives you tested versions of all of it so a run is described by data and settings and can be shared and repeated exactly.

### 1.3 Why should you learn it?

Many open fine-tuned models on the Hugging Face Hub are trained with Axolotl and their configs are public. Reading and writing these configs is a practical skill. It also teaches you which knobs matter in a real run since every key in the file maps to a concept from earlier in this course.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Ordering a custom kurta from a tailor works through a measurement slip: chest length sleeve fabric. You do not cut the cloth yourself and the same slip gives the same kurta next time. An Axolotl YAML file is that slip for a fine-tuning run.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team fine-tunes a model every week on new support conversations. With hand written scripts each engineer had slightly different code and results could not be compared. Moving to one Axolotl config per experiment stored in Git means anyone can rerun last Tuesday's model exactly and a reviewer can see what changed by reading a diff of a YAML file.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Transformers PEFT TRL and Accelerate covered earlier in this module are the building blocks. Axolotl combines them behind one configuration format and adds the data preparation and sample packing that you would otherwise write yourself.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| YAML config | The file that describes a full run. Keys like base_model adapter lora_r datasets and learning_rate |
| Dataset type | How Axolotl reads records such as alpaca for instruction input output fields or chat_template for a list of role and content messages |
| adapter | lora or qlora. Leave it out for full fine-tuning. qlora also needs load_in_4bit: true |
| Sample packing | Joining several short examples into one sequence up to sequence_len so fewer tokens are wasted on padding |
| Preprocess | axolotl preprocess tokenizes the dataset ahead of training and caches it in dataset_prepared_path |
| rl | A key that switches from SFT to preference or reinforcement training such as dpo kto orpo or grpo |

### 3.2 Fundamental principles

A hand written training script mixes what you want with how to do it. An Axolotl config states only what you want and the framework owns the how. That makes configs short (often 40 to 80 lines) and makes two runs easy to compare. The cost is that anything the config does not expose needs a plugin or a custom script.

![A custom training script written and maintained by hand compared with Axolotl using a configuration file describing the whole setup declaratively](../images/axolotl/1785871401144-778429765.png)

*This comparison is exactly why Axolotl makes fine-tuning setups faster to create and easier to share and reproduce.*

### 3.3 Important components

- The YAML config file: the single source of truth for a run and the thing you version control.
- Dataset loaders and prompt strategies: they turn each record into tokens with the correct chat template and mask the prompt so only the response is trained.
- Trainers: SFT by default and TRL based trainers when rl is set.
- Integrations: DeepSpeed and FSDP for multi GPU Weights and Biases or MLflow for logging and FlashAttention and Liger kernels for speed.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start from an example config for your model family (axolotl fetch examples).
> - Point datasets at your data and choose its type.
> - Run axolotl preprocess to check tokenization and see a few formatted samples.
> - Run axolotl train config.yaml on one or more GPUs.
> - Test with axolotl inference and merge the adapter with axolotl merge-lora.

### 4.2 Internal processing

Axolotl validates the YAML against its schema then loads the tokenizer and model (in 4 bit if load_in_4bit is set) and wraps it with PEFT adapters when adapter is lora or qlora. lora_target_linear: true attaches adapters to every linear layer. Datasets are tokenized with the chosen prompt strategy and packed if sample_packing is on. The resulting trainer is launched through Accelerate so the same config runs on one GPU or many.

![A YAML file describing model data and method read by Axolotl building the pipeline handling data loading and training automatically launching from a single command](../images/axolotl/1785871402917-807662485.png)

*This flow is exactly how Axolotl turns a simple configuration file into a complete running fine-tuning pipeline.*

### 4.3 Data flow

Records flow from JSONL or Hub datasets through the dataset type into token ids and labels. Prompt tokens get label minus 100 so they are ignored by the loss. Packed batches feed the trainer and checkpoints and the final adapter are written to output_dir. If val_set_size is above zero a slice is held out to report evaluation loss during training.

![Axolotl configuration controlling dataset format and preprocessing and LoRA settings and distributed training options](../images/axolotl/1785871405338-552895846.png)

*This is exactly the breadth of a fine-tuning setup that a single Axolotl configuration file can describe.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A project's requirements become a single Axolotl YAML. Axolotl reads it builds the model adapters and data pipeline from Transformers PEFT and TRL and launches training through Accelerate with DeepSpeed or FSDP when needed. The output is an adapter or full checkpoint plus the exact config that produced it.

![A fine-tuning project expressed as a single Axolotl YAML configuration orchestrating Transformers PEFT and Accelerate reproducible shareable setup](../images/axolotl/1785871407386-461744810.png)

*This end-to-end view is exactly how Axolotl simplifies fine-tuning by wrapping several underlying libraries behind one configuration file.*

### 5.2 Component interaction

- The next lesson covers LLaMA-Factory another unified fine-tuning framework that adds a web interface on top of YAML configs.
- This connects directly to Transformers PEFT TRL and Accelerate covered earlier in this module which Axolotl orchestrates internally.
- It also connects to instruction datasets and chat templates covered in an earlier module since the dataset type and chat_template keys handle that formatting.

### 5.3 Scalability considerations

The same config scales from one consumer GPU with QLoRA to a multi node cluster. You add a deepspeed key pointing to a ZeRO config or fsdp settings and launch on more GPUs. Sample packing and Liger or FlashAttention kernels raise throughput so bigger runs finish sooner.

### 5.4 Where it fits in production

Teams keep configs in Git and run axolotl train from a CI job or a cloud GPU platform. Several GPU clouds such as Modal and RunPod publish ready Axolotl templates. The trained adapter is merged and served with vLLM or another inference server.

---

## 6. Examples

### 6.1 Beginner example

The smallest useful run fine-tunes a small model with QLoRA on an instruction dataset. Install Axolotl fetch the bundled examples and launch one.

```bash
pip install axolotl
axolotl fetch examples
axolotl train examples/llama-3/qlora-1b.yml
```

Example file names change between releases so list the examples folder and pick a QLoRA config for a small model. The first run downloads the model and dataset then prints a loss every few steps.

### 6.2 Intermediate example

Write your own config for a chat style dataset with QLoRA sample packing and gradient checkpointing. This is the file generated by the script in section 7.

```yaml
base_model: Qwen/Qwen2.5-1.5B-Instruct
load_in_4bit: true
adapter: qlora
lora_r: 16
lora_alpha: 32
lora_dropout: 0.05
lora_target_linear: true
chat_template: tokenizer_default
datasets:
- path: data/tickets.jsonl
  type: chat_template
  field_messages: messages
dataset_prepared_path: last_run_prepared
val_set_size: 0.05
output_dir: ./outputs/qwen-tickets
sequence_len: 2048
sample_packing: true
micro_batch_size: 2
gradient_accumulation_steps: 8
num_epochs: 3
optimizer: adamw_bnb_8bit
lr_scheduler: cosine
learning_rate: 0.0002
warmup_ratio: 0.1
bf16: auto
gradient_checkpointing: true
logging_steps: 10
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team maintains one config per model and task in a Git repository. Pull requests change a few lines such as lora_r or learning_rate and CI runs axolotl train on a GPU runner followed by an evaluation suite. Hugging Face model cards produced by these runs show the Built with Axolotl badge and include the full config for anyone who wants to reproduce them.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a real setup script for an Axolotl run. It writes a chat format JSONL dataset builds the QLoRA config validates a few rules and saves the YAML. Run it then run the printed commands on a machine with a CUDA GPU and Axolotl installed.

```python
import json
from pathlib import Path

import yaml

conversations = [
    {"messages": [
        {"role": "system", "content": "You classify support tickets for a payments app."},
        {"role": "user", "content": "UPI payment failed but money got debited"},
        {"role": "assistant", "content": "payments"},
    ]},
    {"messages": [
        {"role": "system", "content": "You classify support tickets for a payments app."},
        {"role": "user", "content": "I want to change my registered mobile number"},
        {"role": "assistant", "content": "account"},
    ]},
]

Path("data").mkdir(exist_ok=True)
with open("data/tickets.jsonl", "w") as f:
    for row in conversations:
        f.write(json.dumps(row) + "\n")

config = {
    "base_model": "Qwen/Qwen2.5-1.5B-Instruct",
    "load_in_4bit": True,
    "adapter": "qlora",
    "lora_r": 16,
    "lora_alpha": 32,
    "lora_dropout": 0.05,
    "lora_target_linear": True,
    "chat_template": "tokenizer_default",
    "datasets": [{"path": "data/tickets.jsonl", "type": "chat_template", "field_messages": "messages"}],
    "dataset_prepared_path": "last_run_prepared",
    "val_set_size": 0.05,
    "output_dir": "./outputs/qwen-tickets",
    "sequence_len": 2048,
    "sample_packing": True,
    "micro_batch_size": 2,
    "gradient_accumulation_steps": 8,
    "num_epochs": 3,
    "optimizer": "adamw_bnb_8bit",
    "lr_scheduler": "cosine",
    "learning_rate": 0.0002,
    "warmup_ratio": 0.1,
    "bf16": "auto",
    "gradient_checkpointing": True,
    "logging_steps": 10,
}

REQUIRED = ["base_model", "datasets", "output_dir", "micro_batch_size", "num_epochs", "learning_rate"]
missing = [key for key in REQUIRED if key not in config]
if config["adapter"] == "qlora" and not config.get("load_in_4bit"):
    missing.append("load_in_4bit (needed for qlora)")
if missing:
    raise SystemExit(f"Config problems: {missing}")

Path("qwen_tickets_qlora.yaml").write_text(yaml.safe_dump(config, sort_keys=False))
effective_batch = config["micro_batch_size"] * config["gradient_accumulation_steps"]
print(f"Wrote qwen_tickets_qlora.yaml with {len(conversations)} examples")
print(f"Effective batch size per GPU: {effective_batch}")
print("Next: axolotl preprocess qwen_tickets_qlora.yaml")
print("Then: axolotl train qwen_tickets_qlora.yaml")
```

Output:

```text
Wrote qwen_tickets_qlora.yaml with 2 examples
Effective batch size per GPU: 16
Next: axolotl preprocess qwen_tickets_qlora.yaml
Then: axolotl train qwen_tickets_qlora.yaml
```

Two examples are only enough to show the format. A real run needs hundreds or thousands of conversations and with so little data val_set_size would leave nothing to hold out.

### 7.2 Code explanation

- Each JSONL line holds a messages list with system user and assistant turns which the chat_template dataset type reads through field_messages.
- adapter qlora with load_in_4bit loads the base model in 4 bit and trains LoRA adapters of rank 16 with alpha 32 on every linear layer.
- chat_template: tokenizer_default uses the template stored with the Qwen tokenizer so training matches inference.
- micro_batch_size times gradient_accumulation_steps gives the effective batch size per GPU which the script prints as 16.
- The validation block catches a common mistake: asking for qlora without load_in_4bit.

### 7.3 Best coding practices

- Start from a tested example config for the same model family and change a few keys at a time.
- Run axolotl preprocess first and read the decoded samples to confirm the template and prompt masking look right.
- Version control configs alongside the evaluation results they produced.
- Pin the Axolotl version since key names and defaults evolve between releases.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Axolotl installed from PyPI or the official Docker images.
- Transformers PEFT TRL and Accelerate covered earlier in this module which Axolotl orchestrates.
- bitsandbytes for 4 bit and 8 bit loading and DeepSpeed for multi GPU memory savings.

### 8.2 Frameworks

Axolotl and LLaMA-Factory (next lesson) are the two most common config driven frameworks. Unsloth (previous lesson) focuses on single GPU speed and Axolotl can use some of its kernels. TRL directly is the choice when you need fully custom training code.

### 8.3 Tools

The examples folder in the Axolotl repository has tested configs for popular model families. Weights and Biases or MLflow log loss curves when you set wandb_project or mlflow keys.

### 8.4 When to use each

Use Axolotl when you want repeatable config driven runs on one or many GPUs. Use Unsloth when a single GPU and speed matter most. Use plain TRL code when you need a custom loss or data pipeline.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Runs are short readable YAML files that are easy to diff share and reproduce.
- Chat templates prompt masking sample packing and multi GPU setup are handled by tested code.
- One tool covers SFT LoRA QLoRA full fine-tuning and preference methods like DPO and GRPO.

### 9.2 Drawbacks

- Custom training logic such as a new loss is harder to express and may need a plugin.
- Config keys and defaults change between releases so old configs from blog posts may fail.
- Errors can surface deep inside the stack and are harder to trace than in your own script.

### 9.3 Trade-offs

Axolotl trades some low-level flexibility for a much faster more reproducible configuration-driven fine-tuning workflow.

### 9.4 Common mistakes

- Writing a config from scratch instead of starting from a tested example for the same model.
- Using the wrong dataset type so instructions and responses are read from the wrong fields.
- Skipping preprocess and discovering a template problem only after hours of training.
- Not version controlling configs which throws away the reproducibility Axolotl is meant to provide.

---

## 10. Best Practices

### 10.1 Industry standards

Teams keep a library of tested Axolotl configs per model family and task. Public models trained with Axolotl usually publish the exact config in their model card.

### 10.2 Optimization techniques

Turn on sample_packing for datasets with many short examples. Use gradient_checkpointing when memory is tight. Use an 8 bit optimizer such as adamw_bnb_8bit to save optimizer memory.

### 10.3 Performance recommendations

Version control configuration files alongside training data and results for full experiment reproducibility.

---

## 11. Real Company Usage

### 11.1 Open model community

Many fine-tuned models on the Hugging Face Hub show a Built with Axolotl badge in their model card along with the YAML config used.

### 11.2 Nous Research

Nous Research's OpenHermes 2.5 and several Hermes models were trained with Axolotl and their model cards say so.

### 11.3 Axolotl AI

The project is maintained by Axolotl AI which ships official Docker images and documentation for multi GPU and multi node training.

### 11.4 GPU clouds

GPU platforms such as Modal and RunPod publish ready Axolotl templates so teams can launch a config without setting up CUDA themselves.

### 11.5 Preference training

Axolotl wraps TRL trainers so the same config style runs DPO KTO ORPO and GRPO by setting the rl key.

### 11.6 Multi GPU training

Axolotl supports DeepSpeed ZeRO and FSDP through config keys which is how larger open models are trained with it across many GPUs.

### 11.7 Production architecture

A typical team using Axolotl maintains a shared library of configuration files making fine-tuning setups consistent and reproducible across projects.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fine-tune a small instruct model on a ticket classification dataset with Axolotl and QLoRA.

### 12.2 Step-by-step implementation

1. Collect or generate at least 300 chat format conversations and save them as JSONL.
2. Generate the config with the script in section 7 and run axolotl preprocess to inspect the formatted samples.
3. Run axolotl train and watch training and evaluation loss.
4. Test the adapter with axolotl inference on held out tickets and merge it with axolotl merge-lora.

### 12.3 Production-ready approach

A production-ready approach keeps configs data checks and an evaluation script in one repository pins the Axolotl version or Docker image and only promotes an adapter that beats the current model on a held out test set.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a dataset type that does not match the records. For example using alpaca on chat data gives empty prompts. Another is a chat template mismatch where training uses one format and the serving stack uses another so the model answers poorly after deployment.

### 13.2 Debugging techniques

Read the error message for the exact config key since Axolotl validates the YAML before training. Run axolotl preprocess with debug output to see decoded samples and which tokens are masked. Try a tiny run with max_steps set to a small number before a full run.

### 13.3 Monitoring

Track training and evaluation loss in Weights and Biases or MLflow. A training loss that falls while evaluation loss rises means overfitting so reduce epochs or add data.

### 13.4 Logging

Log the exact configuration file used for every training run alongside the resulting model checkpoint.

### 13.5 Security

Keep Hugging Face tokens and Weights and Biases keys in environment variables not in the config file. Be careful with trust_remote_code: true since it runs Python from the model repository.

### 13.6 Cost optimization

QLoRA sample packing and gradient checkpointing let a 7B or 8B model fit on a single 24 GB GPU. Reusing tested configs also avoids paying for failed runs caused by setup mistakes.

---

## 14. Summary

### 14.1 Key takeaways

- Axolotl describes a whole fine-tuning run in one YAML file and runs it with the axolotl CLI.
- It handles chat templates prompt masking sample packing LoRA QLoRA preference training and multi GPU setup.
- Configs are easy to version share and reproduce.

### 14.2 Important points to remember

- Start from a tested example config and check samples with axolotl preprocess.
- Version control configs and pin the Axolotl version.
- The next lesson covers LLaMA-Factory another unified framework that adds a web interface.

### 14.3 Quick revision

Axolotl turns a YAML file into a full fine-tuning run handling data formatting LoRA or QLoRA sample packing and multi GPU training through the axolotl CLI. The next lesson covers LLaMA-Factory another unified framework that adds a web interface.

