# Hugging Face Transformers

*AI Engineer › Fine-Tuning › Fine-Tuning Frameworks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/hugging-face-transformers

The previous lesson on safety evaluation closed Module 15 on evaluation. This module turns to the practical frameworks you will use to fine-tune models. It starts with Hugging Face Transformers. This is the library that loads and runs and trains thousands of pretrained models through one interface. Every other framework in this module builds on it.

![Thousands of pretrained models with a unified library providing a common interface making fine-tuning and inference accessible](../images/hugging-face-transformers/1785870869817-133728609.png)

*This is exactly what Hugging Face Transformers provides: a unified library giving access to thousands of pretrained models through one consistent interface.*

---

## 1. Introduction

### 1.1 What is it?

Hugging Face Transformers is an open source Python library. It contains the model code for hundreds of architectures such as BERT and Llama and Qwen and Gemma and Mistral and Whisper. It downloads their pretrained weights from the Hugging Face Hub with one call. It also gives you tokenizers and a pipeline helper for quick inference and a generate method for text generation and a Trainer class for fine-tuning. Since version 5 the library targets PyTorch only.

### 1.2 Why does it exist?

Before Transformers every research paper came with its own code. Loading BERT from Google and GPT-2 from OpenAI meant learning two codebases with different weight formats. The library began in 2018 as pytorch-pretrained-bert and became Transformers in 2019. Its idea was simple. Every model gets the same from_pretrained and save_pretrained methods and the same forward pass shape. Switching models became a one line change.

### 1.3 Why should you learn it?

Every technique in this course from LoRA to QLoRA to DPO assumes you can load a model and tokenizer and run a training loop. PEFT and TRL and Accelerate and Unsloth and Axolotl and LLaMA-Factory all sit on top of Transformers. If you understand the Auto classes and the Trainer you can read and debug almost any open fine-tuning script you find.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A universal remote control that works with televisions from many different manufacturers saves someone from learning a completely new interface for every device. Transformers works the same way across many different model architectures.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Bengaluru startup wants a support bot that answers UPI and loan questions in English and Hinglish. The team wants to compare Llama and Qwen and Gemma before picking one. With Transformers they write the loading and training code once and change only the model id for each experiment. The same saved folder can later be served with vLLM because it uses the standard Hub format.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> LoRA and quantization and alignment training are ideas. To use them you need code that loads a real model and its tokenizer in the right precision on the right device and trains it. Transformers is the standard way that happens in open source practice.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Hugging Face Hub | A website and git based store of models and datasets. Each model repo holds config.json and weight files and tokenizer files |
| config.json | The file that describes the architecture such as number of layers and hidden size and model_type |
| AutoTokenizer | Loads the right tokenizer for a model id and turns text into token ids and back |
| AutoModelForCausalLM | An Auto class that reads config.json and builds the right decoder model with a language modelling head. Others include AutoModelForSequenceClassification and AutoModelForTokenClassification |
| pipeline | A one line helper that wraps tokenizer and model and post-processing for a task |
| generate | The method that produces text token by token with greedy or sampling or beam search decoding |
| Trainer and TrainingArguments | The built in training loop and its settings such as batch size and learning rate and logging and saving |
| safetensors | The default weight file format. It is fast to load and cannot run code when loaded unlike old pickle .bin files |

### 3.2 Fundamental principles

A model on the Hub is a folder with three kinds of files. config.json describes the architecture. Weight files hold the numbers. Tokenizer files hold the vocabulary and the chat template. The Auto classes read model_type from config.json and pick the right Python class for you. The same base model can be loaded with different task heads. AutoModelForCausalLM adds a next token head for chat models. AutoModelForSequenceClassification adds a small classifier head that starts untrained.

![Building from scratch implementing model architectures manually compared with Transformers library providing pretrained models and utilities ready to use](../images/hugging-face-transformers/1785870872397-599174627.png)

*This comparison is exactly why Transformers became the standard starting point for nearly all practical language model work.*

### 3.3 Important components

- Model hub: the source of pretrained models and the place you push your fine-tuned ones.
- Tokenizer: turns text into ids and applies the chat template from Module 4.
- Auto model classes: build the right architecture with the right task head.
- generate: runs decoding for inference and quick checks during training.
- Trainer: the training loop with mixed precision and gradient accumulation and checkpointing and logging built in.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pick a model id from the Hub and check its licence and model card.
> - Load the tokenizer and model with from_pretrained choosing dtype and device.
> - Tokenize your dataset with the tokenizer and the chat template.
> - Train with Trainer or with TRL's SFTTrainer which extends it.
> - Evaluate with generate and your evaluation suite from Module 15.
> - Save with save_pretrained or push_to_hub.

### 4.2 Internal processing

When you call from_pretrained the library downloads the repo files into a local cache under ~/.cache/huggingface/hub. It reads config.json and builds an empty model of the right class. Then it loads the safetensors weights into it in the dtype you asked for such as bfloat16. With device_map set to auto it uses Accelerate to spread layers across available GPUs and CPU memory. The next call with the same id loads from the cache without downloading.

![Choosing a pretrained model from the hub loading with standard code fine-tuning or running with shared utilities consistent workflow across models](../images/hugging-face-transformers/1785870874326-667167195.png)

*This flow is exactly how Transformers lets a developer work with wildly different model architectures using nearly identical code.*

### 4.3 Data flow

A whole ecosystem sits around Transformers. Datasets loads and processes training data. PEFT adds LoRA and other adapters. TRL adds SFT and DPO and GRPO trainers. Accelerate handles devices and distributed training. bitsandbytes adds 4-bit and 8-bit loading for QLoRA. Unsloth and Axolotl and LLaMA-Factory wrap all of these into faster or config driven tools. Serving engines such as vLLM and SGLang load the same Hub format.

![An ecosystem built around Transformers including PEFT for parameter-efficient fine-tuning and TRL for alignment training](../images/hugging-face-transformers/1785870876264-206746582.png)

*This is exactly the broader tooling ecosystem covered throughout the rest of this module all building directly on top of Transformers.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a fine-tuning project Transformers provides the model and tokenizer and usually the training loop. Your data pipeline feeds it tokenized examples. PEFT wraps the model with adapters. Accelerate places it on devices. The output folder is in the standard Hub format so evaluation scripts and serving engines can load it without changes.

![A fine-tuning project relying on Transformers for model tokenizer and trainer consistent code regardless of model faster reliable development](../images/hugging-face-transformers/1785870877850-172536694.png)

*This end-to-end view is exactly why Transformers has become the standard foundation for nearly every fine-tuning project covered throughout this course.*

### 5.2 Component interaction

- The next lesson covers PEFT. It wraps a Transformers model with LoRA and other adapters from Modules 6 and 7.
- TRL in lesson 3 builds its SFTTrainer and DPOTrainer on top of the Transformers Trainer.
- Accelerate in lesson 4 is what the Trainer itself uses for devices and mixed precision and distributed training.

### 5.3 Scalability considerations

The same code loads a 124 million parameter GPT-2 on a laptop and a 70 billion parameter model on a GPU server. For large models you pass dtype as bfloat16 and device_map as auto and a BitsAndBytesConfig for 4-bit loading. For multi-GPU training the Trainer supports FSDP and DeepSpeed from Module 12 through TrainingArguments.

### 5.4 Where it fits in production

In production Transformers is used mostly for training and evaluation and offline batch jobs. High traffic inference usually moves to vLLM or SGLang or a managed endpoint because they batch requests far more efficiently. They read the same model folder so there is no conversion step.

---

## 6. Examples

### 6.1 Beginner example

The pipeline helper is the fastest way to try a model. It picks the tokenizer and handles decoding for you. GPT-2 is used here because it is small enough to run on a laptop CPU.

```python
from transformers import pipeline

generator = pipeline("text-generation", model="gpt2")
result = generator("Bengaluru is known as the", max_new_tokens=12, do_sample=False)
print(result[0]["generated_text"])

```

Output:

```text
Bengaluru is known as the "most beautiful city in India" and is home to the
```

### 6.2 Intermediate example

Under the pipeline sit the tokenizer and the model. Loading them yourself gives full control over dtype and devices and decoding settings. do_sample set to False makes decoding greedy so the output is repeatable.

```python
import torch
from transformers import AutoModelForCausalLM, AutoTokenizer

model_id = "gpt2"
tokenizer = AutoTokenizer.from_pretrained(model_id)
model = AutoModelForCausalLM.from_pretrained(model_id, dtype=torch.float32)

inputs = tokenizer("Fine-tuning a language model means", return_tensors="pt")
print("Token ids:", inputs["input_ids"][0].tolist())
print("Parameters:", f"{model.num_parameters():,}")

with torch.no_grad():
    output_ids = model.generate(**inputs, max_new_tokens=10, do_sample=False, pad_token_id=tokenizer.eos_token_id)
print(tokenizer.decode(output_ids[0], skip_special_tokens=True))

```

Output:

```text
Token ids: [34389, 12, 28286, 278, 257, 3303, 2746, 1724]
Parameters: 124,439,808
Fine-tuning a language model means that the language model is not only a good way
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Google released Gemma and OpenAI released gpt-oss with Transformers support on the day of launch. Their model cards show the same from_pretrained and pipeline code you saw above. A team can download either one and fine-tune it with the same Trainer script by changing only the model id and the chat template handling.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete small fine-tuning run with the real library. It trains GPT-2 on a few UPI support dialogues using Trainer for one epoch on CPU. It is tiny on purpose so it finishes in seconds. The same structure scales to real models and datasets.

```python
import torch
from datasets import Dataset
from transformers import (AutoModelForCausalLM, AutoTokenizer, DataCollatorForLanguageModeling,
                          Trainer, TrainingArguments)

torch.manual_seed(0)
model_id = "gpt2"
tokenizer = AutoTokenizer.from_pretrained(model_id)
tokenizer.pad_token = tokenizer.eos_token
model = AutoModelForCausalLM.from_pretrained(model_id)

texts = [
    "Customer: My UPI payment failed but money was debited. Agent: The amount is auto reversed within 3 to 5 working days.",
    "Customer: How do I reset my UPI PIN? Agent: Open the app and choose Forgot UPI PIN and verify with your debit card.",
    "Customer: Can I cancel a UPI payment? Agent: UPI payments cannot be cancelled once successful. Please contact the receiver.",
    "Customer: What is the daily UPI limit? Agent: Most banks allow up to 1 lakh rupees per day for regular UPI payments.",
] * 8

dataset = Dataset.from_dict({"text": texts})
tokenized = dataset.map(lambda batch: tokenizer(batch["text"], truncation=True, max_length=64),
                        batched=True, remove_columns=["text"])

args = TrainingArguments(
    output_dir="gpt2-upi-support",
    per_device_train_batch_size=4,
    num_train_epochs=1,
    learning_rate=5e-5,
    logging_steps=4,
    save_strategy="no",
    report_to="none",
    use_cpu=True,
)

trainer = Trainer(
    model=model,
    args=args,
    train_dataset=tokenized,
    data_collator=DataCollatorForLanguageModeling(tokenizer=tokenizer, mlm=False),
)
result = trainer.train()
print(f"Steps: {result.global_step}  final train loss: {result.training_loss:.2f}")

```

Output (train_runtime and speed lines vary by machine):

```text
{'loss': '3.578', 'grad_norm': '28.2', 'learning_rate': '3.125e-05', 'epoch': '0.5'}
{'loss': '2.487', 'grad_norm': '24.81', 'learning_rate': '6.25e-06', 'epoch': '1'}
{'train_runtime': '3.071', 'train_samples_per_second': '10.42', 'train_steps_per_second': '2.605', 'train_loss': '3.032', 'epoch': '1'}
Steps: 8  final train loss: 3.03
```

### 7.2 Code explanation

- GPT-2 has no padding token so the end of text token is reused as padding. Forgetting this is one of the most common errors.
- dataset.map tokenizes all texts in batches and removes the raw text column.
- DataCollatorForLanguageModeling with mlm set to False pads each batch and copies input ids into labels for next token prediction.
- TrainingArguments holds the settings. report_to none turns off experiment trackers and use_cpu forces CPU so the run is repeatable.
- trainer.train returns the global step count and average training loss. Loss falls from about 3.6 to 2.5 as the model learns the support style.

### 7.3 Best coding practices

- Use the Auto classes so you can swap models by changing one id.
- Pass dtype explicitly. In version 5 the old torch_dtype argument is replaced by dtype.
- Pin both the library version and the model revision for reproducible runs.
- Call save_pretrained on both the model and the tokenizer so the folder loads anywhere.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Transformers: model code and tokenizers and pipeline and Trainer.
- Datasets: loading and mapping and streaming training data.
- huggingface_hub: downloading and uploading files and the hf command line tool.
- safetensors: safe fast weight files.
- Evaluate: common metrics such as accuracy and ROUGE.

### 8.2 Frameworks

Transformers version 5 targets PyTorch only. Earlier versions also supported TensorFlow and JAX but that support was removed. Training frameworks such as TRL and Unsloth and Axolotl and LLaMA-Factory all build on the Transformers model classes.

### 8.3 Tools

The Hub website lets you search models by task and size and licence. The hf command line tool logs you in with hf auth login and downloads repos with hf download. Gated models such as Llama need you to accept the licence on the website first.

### 8.4 When to use each

Use pipeline for quick experiments. Use the Auto classes and generate when you need control. Use Trainer for standard training and TRL trainers for SFT and preference tuning. Move to a serving engine such as vLLM when you need high throughput inference.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- One interface for hundreds of architectures and many thousands of checkpoints on the Hub.
- New open models usually ship with Transformers support on launch day.
- The Trainer gives mixed precision and gradient accumulation and checkpointing without extra code.
- Huge community so most errors already have answers online.

### 9.2 Drawbacks

- Plain generate is much slower than vLLM or SGLang for serving many users.
- Full fine-tuning of large models needs a lot of GPU memory unless you add PEFT and quantization.
- Major versions bring breaking changes. Version 5 removed TensorFlow and JAX and renamed torch_dtype to dtype.
- The generic code is not as fast as hand tuned kernels which is why tools like Unsloth exist.

### 9.3 Trade-offs

Transformers trades some raw speed for breadth and a consistent API. You use it for training and research and switch to specialised engines when inference speed matters.

### 9.4 Common mistakes

- Forgetting to set a pad token for decoder models such as GPT-2 and many Llama variants.
- Using right padding for batched generation with a decoder model. Set tokenizer.padding_side to left for generation.
- Loading a large model in float32 by default and running out of memory instead of passing dtype as bfloat16.
- Not pinning the library version and model revision.

---

## 10. Best Practices

### 10.1 Industry standards

Most open models publish their weights on the Hub in the Transformers format with a model card that shows example loading code. Fine-tuned models are usually shared the same way.

### 10.2 Optimization techniques

Load in bfloat16 on modern GPUs and use gradient checkpointing and gradient accumulation from Module 11 to fit bigger models. Use SDPA or Flash Attention through the attn_implementation argument when the model supports it.

### 10.3 Performance recommendations

Combine Transformers with PEFT and bitsandbytes for QLoRA on a single GPU. Use Accelerate or the Trainer's FSDP and DeepSpeed options when one GPU is not enough.

---

## 11. Real Company Usage

### 11.1 Google

Google releases its Gemma open models on the Hugging Face Hub with Transformers support and example code in each model card.

### 11.2 OpenAI

OpenAI released its open weight gpt-oss models on the Hub with Transformers support at launch.

### 11.3 Meta

Meta distributes its Llama models through the Hub in the Transformers format alongside its own downloads.

### 11.4 Alibaba Qwen

The Qwen team at Alibaba publishes its Qwen model families on the Hub and their model cards show Transformers code for loading and chat.

### 11.5 Amazon

Amazon SageMaker offers Hugging Face Deep Learning Containers so teams can run Transformers training and inference jobs on AWS.

### 11.6 Microsoft

Microsoft publishes its Phi small language models on the Hub with Transformers support and Azure AI Foundry includes a Hugging Face model catalog.

### 11.7 Production architecture

A typical pipeline pulls a base model from the Hub and fine-tunes it with Transformers plus PEFT or TRL. It evaluates it and pushes the result to a private Hub repo or object storage. A serving engine then loads the same folder.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fine-tune a small causal language model such as GPT-2 or a small Qwen model on 200 to 500 support dialogues from your own domain. Compare its answers before and after training.

### 12.2 Step-by-step implementation

1. Write the dialogues in a JSON Lines file with one text field per example.
2. Load them with Datasets and tokenize with the model's tokenizer.
3. Generate answers for five test questions with the base model and save them.
4. Train with Trainer for one to three epochs and watch the loss.
5. Generate answers for the same five questions with the fine-tuned model and compare.
6. Save the model and tokenizer with save_pretrained and reload them in a new script to confirm the folder works.

### 12.3 Production-ready approach

A production version uses a larger base model with LoRA through PEFT and bfloat16 and gradient checkpointing. It logs to an experiment tracker and pins library versions and the base model revision. It pushes the result to a private Hub repo with a model card.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs include a missing pad token and labels that do not ignore padding and mismatched tokenizer and model ids. After upgrading to version 5 old code may warn or break on renamed arguments such as torch_dtype.

### 13.2 Debugging techniques

Print a decoded batch from your data collator before training to confirm the text and labels look right. When a model fails to load read the model_type in its config.json and check that your Transformers version supports that architecture.

### 13.3 Monitoring

Watch training loss and evaluation loss and GPU memory. A loss that does not move usually means the learning rate is wrong or labels are masked. A loss of exactly zero usually means a data bug.

### 13.4 Logging

Log the Transformers version and the model id and its revision commit hash and all TrainingArguments for every run. The Trainer can report these to TensorBoard or Weights and Biases or MLflow.

### 13.5 Security

Prefer repos that ship safetensors weights. Avoid trust_remote_code set to True unless you have read the repo's Python code because it runs that code on your machine. Pin a revision so a repo update cannot change what you load.

### 13.6 Cost optimization

Load in bfloat16 to halve memory compared with float32. Use 4-bit loading with PEFT for large models. Cache models on a shared disk so many jobs do not download the same weights again.

---

## 14. Summary

### 14.1 Key takeaways

- Transformers loads and runs and trains hundreds of architectures through one interface.
- Auto classes read config.json and build the right model with the right task head.
- pipeline is for quick use and generate gives full control and Trainer runs training.
- PEFT and TRL and Accelerate and Unsloth and Axolotl and LLaMA-Factory all build on it.

### 14.2 Important points to remember

- Set a pad token for decoder models and use left padding for batched generation.
- Pass dtype explicitly and pin library and model versions.
- Prefer safetensors and avoid trust_remote_code unless you trust the code.
- The next lesson covers PEFT the library that adds LoRA and other efficient fine-tuning methods to Transformers models.

### 14.3 Quick revision

Hugging Face Transformers gives one interface to load and run and fine-tune models from the Hub using Auto classes and pipeline and generate and Trainer. It is the base for the rest of this module. The next lesson covers PEFT the library that adds LoRA and other efficient fine-tuning methods.

