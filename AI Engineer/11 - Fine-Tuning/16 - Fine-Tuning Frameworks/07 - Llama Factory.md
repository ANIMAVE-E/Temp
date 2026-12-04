# LLaMA-Factory

*AI Engineer › Fine-Tuning › Fine-Tuning Frameworks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/llama-factory

The previous lesson covered Axolotl a framework driven by YAML configuration files. This last lesson of the module covers LLaMA-Factory (the repository is now called LlamaFactory). It is another unified fine-tuning framework built on Transformers and PEFT. It can be driven by YAML files from the command line like Axolotl and it also ships a browser interface called LLaMA Board for people who prefer to click instead of editing files.

![Fine-tuning setup options presented through a visual web interface letting training be configured and launched without writing code](../images/llama-factory/1785871506092-217365076.png)

*This is exactly what LLaMA-Factory does: it presents fine-tuning setup options through a visual web interface letting someone configure and launch training entirely without writing code.*

---

## 1. Introduction

### 1.1 What is it?

LLaMA-Factory is an open source framework that fine-tunes more than a hundred open models (Llama Qwen Gemma Mistral DeepSeek and many more) through one tool. You describe a run with a model a dataset a training stage such as SFT or DPO and a method such as full fine-tuning LoRA or QLoRA. You then launch it with the llamafactory-cli command or from the LLaMA Board web interface.

### 1.2 Why does it exist?

Every model family has its own chat template special tokens and quirks. Writing a separate training script for each one wastes time and causes subtle bugs such as training on the wrong prompt format. LLaMA-Factory packs these details into named templates and one training entry point. Its web interface removes even the YAML step for people who are new to fine-tuning.

### 1.3 Why should you learn it?

It lets you try a fine-tuning idea in minutes on a single GPU and then move the exact same configuration to a scripted pipeline. It also exposes in one place the ideas you learnt earlier in this module: Transformers models PEFT adapters TRL style training stages and Accelerate or DeepSpeed for scale.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a car showroom configurator. You pick the model the engine and the colour from menus and the showroom turns your picks into a full order sheet for the factory. LLaMA-Factory works the same way. Your menu picks or YAML keys become a full training configuration that Transformers PEFT and TRL style trainers then execute.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Bengaluru startup wants a support bot that classifies tickets and replies in Hindi and English. The ML engineer is busy so a product analyst prototypes it on LLaMA Board using a 1.5B Qwen model and 2000 past tickets. Once the results look promising the engineer copies the generated YAML into the CI pipeline. Nobody had to write a training loop.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Axolotl covered in the previous lesson needs a YAML file. LLaMA-Factory accepts the same style of YAML and also offers a visual front end that shows you the exact command it will run. That makes it a good bridge between clicking around and fully scripted training.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| llamafactory-cli | The command line entry point with sub commands such as train chat export api and webui |
| LLaMA Board | The Gradio based web interface launched with llamafactory-cli webui |
| stage | The kind of training: pt (continued pre-training) sft rm (reward model) ppo dpo or kto |
| finetuning_type | How weights are updated: full freeze or lora (QLoRA is lora plus quantization_bit 4) |
| template | The chat format for a model family such as llama3 qwen or gemma used for both training and inference |
| dataset_info.json | A registry file that maps a dataset name to its file and column format (Alpaca or ShareGPT style) |

### 3.2 Fundamental principles

Axolotl and LLaMA-Factory both turn a declarative description into a training run. The difference is the front end: LLaMA-Factory adds a web interface and a single CLI that also covers chatting with the result merging adapters and serving an OpenAI compatible API. Under the hood both call the same Hugging Face libraries so the concepts and hyperparameters you learnt earlier still decide quality.

![Axolotl requiring configuration written as a YAML file compared with LLaMA-Factory setting configuration through a visual interface](../images/llama-factory/1785871508046-583290087.png)

*This comparison is exactly why LLaMA-Factory is often considered even more approachable than Axolotl for beginners.*

### 3.3 Important components

- The CLI and YAML configs: the reproducible way to train and the way production pipelines use the tool.
- LLaMA Board: the visual layer that fills the same settings through menus and sliders and can preview the equivalent command.
- Templates and dataset registry: the parts that make data formatting correct for each model family.
- Export and serving: llamafactory-cli export merges a LoRA adapter into the base model and llamafactory-cli api serves a model behind an OpenAI style endpoint.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Register your dataset in data/dataset_info.json.
> - Pick the base model template stage and fine-tuning type in LLaMA Board or in a YAML file.
> - Set hyperparameters such as LoRA rank learning rate epochs and cutoff length.
> - Launch training and watch the loss curve.
> - Chat with the adapter to sanity check it then export a merged model.

### 4.2 Internal processing

Whether settings come from the browser or a YAML file LLaMA-Factory parses them into argument objects for the model data training and fine-tuning. It loads the model with Transformers wraps it with PEFT adapters when finetuning_type is lora formats each example with the chosen template and hands everything to a trainer for the chosen stage. Distributed runs go through Accelerate or DeepSpeed which you can enable with a deepspeed config path.

![LLaMA-Factory's web interface with model dataset and method selected from menus settings adjusted visually training launched directly](../images/llama-factory/1785871509673-488483772.png)

*This flow is exactly how LLaMA-Factory turns fine-tuning into a fully visual no-code experience.*

### 4.3 Data flow

Data flows from your JSON file through the dataset registry into the template formatter which turns each record into prompt and response tokens. Only the response tokens count toward the SFT loss by default. Checkpoints and adapters land in output_dir and the same template is used again when you chat or export so the prompt format at inference matches training.

![A visual interface helping by lowering the barrier to entry for beginners and making experimenting with settings faster and more intuitive](../images/llama-factory/1785871511249-812860396.png)

*This is exactly why LLaMA-Factory has become popular among those newer to fine-tuning or wanting to iterate quickly.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A user interacting with the web interface has LLaMA-Factory translate their selections into a training configuration with underlying Transformers and PEFT libraries handling training producing a fine-tuned model without manual coding.

![A user interacting with the web interface LLaMA-Factory translating selections into a training configuration Transformers and PEFT handling training](../images/llama-factory/1785871512867-827902138.png)

*This end-to-end view is exactly how LLaMA-Factory turns simple visual selections into a complete working fine-tuning pipeline.*

### 5.2 Component interaction

- The next module Fine-Tuning Different Tasks applies these frameworks to concrete tasks starting with instruction following.
- This connects directly to Axolotl covered in the previous lesson as another configuration driven framework.
- It also connects to Transformers PEFT TRL Accelerate and Unsloth covered earlier in this module since LLaMA-Factory uses them internally (Unsloth through use_unsloth: true).

### 5.3 Scalability considerations

For one GPU you can run LoRA or 4 bit QLoRA on small and mid sized models. For bigger models you launch the same YAML on several GPUs and add a DeepSpeed ZeRO config. The web interface is meant for a single machine while the CLI is what you use on clusters and in CI.

### 5.4 Where it fits in production

Teams usually prototype in LLaMA Board then commit the YAML file to Git and run llamafactory-cli train from a scheduled job. The merged model from llamafactory-cli export can be served with vLLM or any Transformers compatible server.

---

## 6. Examples

### 6.1 Beginner example

Install LLaMA-Factory and open the web interface. Pick a small model pick a demo dataset such as alpaca_en_demo choose LoRA and press Start. Then switch to the Chat tab to talk to the adapter.

```bash
git clone --depth 1 https://github.com/hiyouga/LlamaFactory.git
cd LlamaFactory
pip install -e .
llamafactory-cli webui
```

The interface opens in your browser (Gradio uses port 7860 by default). Every setting you change in the form maps to a YAML key so you can later save it as a file.

### 6.2 Intermediate example

Compare three LoRA ranks on your own dataset by generating one YAML file per rank and running them one after another from the CLI. This is more reproducible than changing a slider three times.

```yaml
model_name_or_path: Qwen/Qwen2.5-1.5B-Instruct
stage: sft
do_train: true
finetuning_type: lora
lora_rank: 8
lora_target: all
dataset: support_sft
dataset_dir: data
template: qwen
cutoff_len: 1024
output_dir: saves/qwen-support-r8
per_device_train_batch_size: 2
gradient_accumulation_steps: 8
learning_rate: 0.0001
num_train_epochs: 3.0
lr_scheduler_type: cosine
warmup_ratio: 0.1
bf16: true
logging_steps: 10
```

This is the rank 8 file generated by the script in section 7. The rank 16 and rank 32 files differ only in lora_rank and output_dir.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A product manager prototypes a ticket classifier on LLaMA Board. An engineer then commits the YAML from that run trains it nightly with llamafactory-cli train on new tickets runs an evaluation suite and merges the best adapter with llamafactory-cli export before deploying it behind vLLM.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a real setup script for a LLaMA-Factory run. It writes an Alpaca style dataset registers it in dataset_info.json and generates one training YAML per LoRA rank. Run it from the LlamaFactory folder (or set dataset_dir to wherever data lives) then run the printed commands on a GPU machine.

```python
import json
from pathlib import Path

import yaml

records = [
    {"instruction": "Translate to Hindi", "input": "Good morning", "output": "Suprabhat"},
    {"instruction": "Classify the ticket", "input": "My UPI payment failed but money got debited", "output": "payments"},
]

data_dir = Path("data")
data_dir.mkdir(exist_ok=True)
(data_dir / "support_sft.json").write_text(json.dumps(records, ensure_ascii=False, indent=2))

dataset_info = {"support_sft": {"file_name": "support_sft.json"}}
(data_dir / "dataset_info.json").write_text(json.dumps(dataset_info, indent=2))


def make_config(rank):
    return {
        "model_name_or_path": "Qwen/Qwen2.5-1.5B-Instruct",
        "stage": "sft",
        "do_train": True,
        "finetuning_type": "lora",
        "lora_rank": rank,
        "lora_target": "all",
        "dataset": "support_sft",
        "dataset_dir": "data",
        "template": "qwen",
        "cutoff_len": 1024,
        "output_dir": f"saves/qwen-support-r{rank}",
        "per_device_train_batch_size": 2,
        "gradient_accumulation_steps": 8,
        "learning_rate": 1.0e-4,
        "num_train_epochs": 3.0,
        "lr_scheduler_type": "cosine",
        "warmup_ratio": 0.1,
        "bf16": True,
        "logging_steps": 10,
    }


for rank in [8, 16, 32]:
    path = Path(f"qwen_support_r{rank}.yaml")
    path.write_text(yaml.safe_dump(make_config(rank), sort_keys=False))
    print(f"llamafactory-cli train {path}")
```

Output:

```text
llamafactory-cli train qwen_support_r8.yaml
llamafactory-cli train qwen_support_r16.yaml
llamafactory-cli train qwen_support_r32.yaml
```

After training merge the best adapter into a standalone model with an export config:

```yaml
model_name_or_path: Qwen/Qwen2.5-1.5B-Instruct
adapter_name_or_path: saves/qwen-support-r16
template: qwen
finetuning_type: lora
export_dir: output/qwen-support-merged
```

```bash
llamafactory-cli chat merge_r16.yaml
llamafactory-cli export merge_r16.yaml
```

### 7.2 Code explanation

- records uses the Alpaca format with instruction input and output fields which LLaMA-Factory reads by default.
- dataset_info.json registers the file under the name support_sft so the config can refer to it with dataset: support_sft.
- make_config sets stage sft with finetuning_type lora and lora_target all which attaches adapters to every linear layer.
- template qwen must match the model family or the prompt format will be wrong. learning_rate 1.0e-4 is a common LoRA starting point.
- The export YAML points at the base model and the trained adapter. chat lets you test it and export writes merged weights to export_dir.

### 7.3 Best coding practices

- Keep every run as a YAML file in Git even when you start in the web interface.
- Always set the template that matches the base model and use the same template at inference.
- Start with a small model and a short run to check data formatting before spending GPU hours.
- Add quantization_bit: 4 for QLoRA when GPU memory is tight.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LLaMA-Factory itself installed from GitHub or PyPI as llamafactory.
- Hugging Face Transformers PEFT and TRL style trainers which do the actual training.
- Optional accelerators: Unsloth FlashAttention bitsandbytes DeepSpeed and vLLM for faster inference during evaluation.

### 8.2 Frameworks

LLaMA-Factory and Axolotl sit on the same Hugging Face stack. Axolotl is popular for config first multi GPU pipelines. LLaMA-Factory stands out for its very wide model and template coverage and its built in web interface chat and export commands.

### 8.3 Tools

LLaMA Board shows a live loss curve during training. You can also report to Weights and Biases or TensorBoard with the report_to setting just like a Transformers Trainer.

### 8.4 When to use each

Use LLaMA Board to learn and prototype. Use the CLI with YAML for anything you need to repeat. Use plain Transformers PEFT and TRL code when you need a custom loss or training loop that a framework does not expose.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- LLaMA-Factory makes fine-tuning accessible without writing any code.
- Its visual interface makes experimenting with settings fast and intuitive.

### 9.2 Drawbacks

- Highly custom training logic such as a new loss function is easier to write directly with TRL or Transformers.
- Many settings in the web form have defaults that users change without understanding them.
- The project moves fast so config keys and supported models change between versions. Pin the version you use.

### 9.3 Trade-offs

LLaMA-Factory trades some flexibility and depth for maximum accessibility and speed of experimentation.

### 9.4 Common mistakes

- Choosing the wrong template for the model so training and inference prompts do not match.
- Changing settings in the web interface without saving the YAML so a good run cannot be reproduced.
- Setting cutoff_len too short so long examples are silently truncated.
- Forgetting to register a new dataset in dataset_info.json and getting a dataset not found error.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses LLaMA-Factory for rapid prototyping then formalizes successful configurations into more automated pipelines for production.

### 10.2 Optimization techniques

Understand the underlying concepts like LoRA rank and learning rate covered in earlier modules to make informed choices even through a visual interface.

### 10.3 Performance recommendations

Use bf16 on GPUs that support it. Increase gradient_accumulation_steps instead of batch size when memory is short. Try use_unsloth: true on a single GPU for faster LoRA training.

---

## 11. Real Company Usage

### 11.1 Research community

LLaMA-Factory was presented as LlamaFactory: Unified Efficient Fine-Tuning of 100+ Language Models at ACL 2024 and is one of the most starred fine-tuning projects on GitHub.

### 11.2 Industry users

The project README lists Amazon NVIDIA and Aliyun among the organisations that use it.

### 11.3 Open model families

New open models from Meta Alibaba Google Mistral and DeepSeek usually get LLaMA-Factory templates soon after release which is why many people use it to fine-tune the latest Llama Qwen and Gemma versions.

### 11.4 Notebooks and courses

The repository links ready to run Colab notebooks so learners can fine-tune a small model on a free GPU.

### 11.5 Serving

llamafactory-cli api starts an OpenAI compatible endpoint and can use vLLM as the backend so a fine-tuned model can be tested with the same client code as a hosted model.

### 11.6 Evaluation

Teams often run the merged model through lm-evaluation-harness or their own task suite after export since training loss alone does not prove the model improved.

### 11.7 Production architecture

A typical workflow uses LLaMA-Factory for quick prototyping exporting the resulting configuration into a formalized production pipeline afterward.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fine-tune a small instruct model as a support ticket classifier with LLaMA-Factory and compare three LoRA ranks.

### 12.2 Step-by-step implementation

1. Create 200 or more Alpaca style records from real or synthetic tickets and register them in dataset_info.json.
2. Generate YAML files for LoRA ranks 8 16 and 32 with the script in section 7.
3. Train each with llamafactory-cli train and note the final loss and training time.
4. Chat with each adapter on 20 held out tickets and count correct labels then export the best one.

### 12.3 Production-ready approach

A production-ready approach keeps the dataset YAML configs and evaluation script in one repository runs training from CI with a pinned LLaMA-Factory version and only exports and deploys an adapter that beats the current model on the held out set.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a model that answers well in the LLaMA Board chat tab but badly after deployment because the serving code uses a different chat template. Another is a dataset loaded with the wrong columns so instruction and output end up swapped or empty.

### 13.2 Debugging techniques

Print a few formatted training examples before a long run. Check that the template used at training appears in the export or serving config. If a run fails at start read the first error line since most failures are a misspelled key or an unregistered dataset.

### 13.3 Monitoring

Watch the loss curve in LLaMA Board or Weights and Biases. A loss that drops to almost zero within an epoch usually means a tiny dataset is being memorised.

### 13.4 Logging

Export and log the underlying configuration for every training run made through the interface.

### 13.5 Security

LLaMA Board has no login by default so do not expose it on a public IP. Use an SSH tunnel or keep it on a private network. Only load models and datasets from sources you trust.

### 13.6 Cost optimization

Rapid visual prototyping with LLaMA-Factory can help identify a good configuration quickly avoiding wasted compute on poorly chosen settings.

---

## 14. Summary

### 14.1 Key takeaways

- LLaMA-Factory fine-tunes 100 plus open models through one CLI (llamafactory-cli) and an optional LLaMA Board web interface.
- A run is described by model template stage finetuning_type dataset and hyperparameters in YAML or in the web form.
- It uses Transformers PEFT and TRL style trainers internally and can export merged models and serve an OpenAI style API.

### 14.2 Important points to remember

- Save and version control the YAML for every run.
- Match the chat template at training and inference.
- The next module Fine-Tuning Different Tasks starts with instruction following.

### 14.3 Quick revision

LLaMA-Factory is a unified fine-tuning framework driven by YAML and llamafactory-cli with the LLaMA Board web interface on top making it easy to prototype visually and then reproduce the run from code. The next module Fine-Tuning Different Tasks starts with instruction following.

