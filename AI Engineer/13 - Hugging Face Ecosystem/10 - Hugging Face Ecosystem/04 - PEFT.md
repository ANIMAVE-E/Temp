# PEFT

*AI Engineer › Hugging Face Ecosystem › Hugging Face Ecosystem* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/huggingface/peft

The previous lesson covered Hugging Face Transformers the library that loads and trains models. This lesson covers PEFT. It is the Hugging Face library that adds LoRA and QLoRA and the other parameter-efficient methods from Modules 6 and 7 to any Transformers model in a few lines of code.

![Parameter-efficient methods like LoRA wrapped by a unified library letting efficient fine-tuning be applied with just a few lines](../images/peft/1785870980358-977417402.png)

*This is exactly what PEFT does: it wraps methods like LoRA in a unified library letting anyone apply efficient fine-tuning with just a few lines of code.*

---

## 1. Introduction

### 1.1 What is it?

PEFT stands for Parameter-Efficient Fine-Tuning. The library takes a model loaded with Transformers and injects small trainable modules into it. The original weights stay frozen. Only the injected parameters are trained and saved. It supports LoRA and DoRA and AdaLoRA and LoHa and LoKr and IA3 and prompt tuning and prefix tuning and P-tuning among others. With bitsandbytes it also runs QLoRA.

### 1.2 Why does it exist?

You could write LoRA yourself. You would need to find every target layer in each architecture and wrap it and freeze the rest. Then you would write save and load and merge code that handles different layer types such as Linear and Conv1D. PEFT does this once for hundreds of architectures. It also gives a standard adapter file format that the Hub and vLLM and other tools understand.

### 1.3 Why should you learn it?

Almost every open source LoRA or QLoRA run you will see uses PEFT directly or through TRL or Unsloth or Axolotl or LLaMA-Factory. Knowing its three core calls LoraConfig and get_peft_model and PeftModel.from_pretrained lets you read and debug those tools. It also lets you build multi-adapter systems where one base model serves many customers.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a travel adapter. You do not rewire your laptop charger for every country. You plug a small adapter on top of it. LoRA adapters work the same way. The big base model stays as it is and a small adapter on top changes its behaviour. PEFT is the shop that makes adapters to fit almost every model.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An edtech company in Pune wants separate tutors for JEE physics and NEET biology and UPSC current affairs. Fully fine-tuning a 7 billion parameter model three times means three copies of about 15 GB each. With PEFT they train three LoRA adapters of a few tens of megabytes each on top of one shared base model. They can load whichever adapter a request needs.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Module 7 explained rank r and alpha and target modules and NF4 quantization in theory. PEFT is where those ideas become real arguments in LoraConfig and BitsAndBytesConfig. You choose the values and the library does the wiring.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| PEFT | Parameter-Efficient Fine-Tuning. Both the family of methods and Hugging Face's library for them |
| LoraConfig | Settings for LoRA: r (rank) and lora_alpha and lora_dropout and target_modules and task_type |
| get_peft_model | Wraps a base model with the chosen method and freezes all original weights |
| print_trainable_parameters | Prints how many parameters will be trained compared with the total |
| Adapter | The small set of trained weights saved as adapter_model.safetensors plus adapter_config.json |
| PeftModel.from_pretrained | Loads a saved adapter on top of a base model |
| merge_and_unload | Adds the LoRA update into the base weights and returns a plain Transformers model |
| prepare_model_for_kbit_training | Prepares a 4-bit or 8-bit model for QLoRA training |

### 3.2 Fundamental principles

PEFT never changes the frozen base weights during training. For LoRA it replaces each target layer with a wrapper that computes the original output plus a low rank update B times A scaled by alpha divided by r. B starts at zero so the wrapped model behaves exactly like the base model at step zero. The optimizer only sees the A and B matrices. That is why memory for gradients and optimizer states drops so much.

![Manual LoRA implementation requiring custom code for each model compared with PEFT library providing ready-made support across many model types](../images/peft/1785870982428-671231259.png)

*This comparison is exactly why PEFT became the standard way to apply LoRA and similar methods in practice.*

### 3.3 Important components

- LoraConfig: the hyperparameters from Module 7.
- get_peft_model: wraps and freezes the base model.
- Adapter files: what you save and share and version.
- PeftModel: loads one or more adapters onto a base model and switches between them.
- merge_and_unload: bakes an adapter into the base weights for simple deployment.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Load the base model with Transformers. For QLoRA load it in 4-bit with BitsAndBytesConfig.
> - Print the module names and choose target_modules.
> - Create a LoraConfig and call get_peft_model.
> - Check print_trainable_parameters.
> - Train with Trainer or TRL's SFTTrainer or your own loop.
> - Save only the adapter with save_pretrained.
> - Load it later with PeftModel.from_pretrained or merge it into the base model.

### 4.2 Internal processing

get_peft_model walks through every named module in the model. When a module name matches target_modules it swaps that layer for a LoRA layer that holds the original weight plus new A and B matrices. Then it sets requires_grad to False on everything except the new matrices. If no module matches it raises an error instead of training nothing. On save it writes only the adapter weights and a config that records the base model id.

![A pretrained model wrapped with PEFT's LoRA configuration training only added parameters adapters saved and loaded easily](../images/peft/1785870984144-881229483.png)

*This flow is exactly how PEFT turns the LoRA concepts covered earlier in this course into a practical few-line workflow.*

### 4.3 Data flow

PEFT covers several method families. Additive low rank methods include LoRA and DoRA and AdaLoRA and LoHa and LoKr. Scaling methods include IA3. Soft prompt methods include prompt tuning and prefix tuning and P-tuning. QLoRA is LoRA on top of a 4-bit base model loaded through bitsandbytes. LoRA and QLoRA are by far the most used.

![PEFT methods supported including LoRA and QLoRA covered earlier and prefix tuning and prompt tuning](../images/peft/1785870986090-878904184.png)

*This is exactly the range of parameter-efficient methods PEFT supports through one consistent configuration interface.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a project the base model is loaded once and frozen. PEFT adds adapters that hold all the task knowledge. Training produces a folder of a few megabytes to a few hundred megabytes. At serving time you either merge the adapter into the base model or keep the base model shared and load adapters per request.

![A fine-tuning project with PEFT wrapping the base model training only a small adapter base model frozen efficient fine-tuning with minimal code](../images/peft/1785870987610-497198044.png)

*This end-to-end view is exactly how PEFT fits into a practical fine-tuning pipeline built on top of Transformers.*

### 5.2 Component interaction

- The next lesson covers TRL. Its SFTTrainer and DPOTrainer accept a peft_config argument and call PEFT for you.
- Hugging Face Transformers from the previous lesson provides the base model that PEFT wraps.
- Module 6 covered what PEFT methods are and Module 7 covered LoRA rank and alpha and target modules and merging adapters and QLoRA. This lesson turns them into code.

### 5.3 Scalability considerations

Trainable parameters grow with r and with the number and size of target layers. They do not grow with the full model size. A 7 billion parameter model with r set to 16 on all linear layers trains around 40 million parameters. Serving engines such as vLLM and LoRAX can keep one base model in memory and apply many LoRA adapters to different requests at once.

### 5.4 Where it fits in production

PEFT is used in production mainly at training time and for packaging adapters. Deployment then either merges the adapter for a single task model or serves base plus adapters with multi-LoRA support in vLLM.

---

## 6. Examples

### 6.1 Beginner example

Start small. Load GPT-2 and print the layer names of one block. GPT-2 calls its attention projection c_attn. Llama and Qwen and Mistral use q_proj and k_proj and v_proj and o_proj instead. GPT-2 uses Conv1D layers that store weights transposed so fan_in_fan_out is set to True.

```python
from peft import LoraConfig, TaskType, get_peft_model
from transformers import AutoModelForCausalLM

model = AutoModelForCausalLM.from_pretrained("gpt2")
print([name for name, _ in model.named_modules() if name.startswith("transformer.h.0.")])

config = LoraConfig(
    task_type=TaskType.CAUSAL_LM,
    r=8,
    lora_alpha=16,
    lora_dropout=0.05,
    target_modules=["c_attn"],
    fan_in_fan_out=True,
)
peft_model = get_peft_model(model, config)
peft_model.print_trainable_parameters()

```

Output:

```text
['transformer.h.0.ln_1', 'transformer.h.0.attn', 'transformer.h.0.attn.c_attn', 'transformer.h.0.attn.c_proj', 'transformer.h.0.attn.attn_dropout', 'transformer.h.0.attn.resid_dropout', 'transformer.h.0.ln_2', 'transformer.h.0.mlp', 'transformer.h.0.mlp.c_fc', 'transformer.h.0.mlp.c_proj', 'transformer.h.0.mlp.act', 'transformer.h.0.mlp.dropout']
trainable params: 294,912 || all params: 124,734,720 || trainable%: 0.2364
```

Only about 0.24 percent of the parameters are trainable. The 124,734,720 total includes the 294,912 new LoRA parameters on top of GPT-2's 124,439,808.

### 6.2 Intermediate example

QLoRA loads a large model in 4-bit NF4 and trains LoRA adapters in bfloat16 on top. This needs a CUDA GPU and the bitsandbytes package. A 7 billion parameter model fits in about 6 to 8 GB of GPU memory for the weights this way.

```python
import torch
from peft import LoraConfig, get_peft_model, prepare_model_for_kbit_training
from transformers import AutoModelForCausalLM, BitsAndBytesConfig

bnb_config = BitsAndBytesConfig(
    load_in_4bit=True,
    bnb_4bit_quant_type="nf4",
    bnb_4bit_use_double_quant=True,
    bnb_4bit_compute_dtype=torch.bfloat16,
)
model = AutoModelForCausalLM.from_pretrained(
    "Qwen/Qwen2.5-7B-Instruct",
    quantization_config=bnb_config,
    device_map="auto",
)
model = prepare_model_for_kbit_training(model)

lora_config = LoraConfig(
    task_type="CAUSAL_LM",
    r=16,
    lora_alpha=32,
    lora_dropout=0.05,
    target_modules="all-linear",
)
model = get_peft_model(model, lora_config)
model.print_trainable_parameters()

```

target_modules set to all-linear applies LoRA to every linear layer except the output head. For Qwen2.5-7B with r set to 16 this gives about 40.4 million trainable parameters which is roughly half a percent of the total.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> vLLM can serve one base model with many LoRA adapters loaded at the same time and pick the adapter per request. A company can train one PEFT adapter per customer or per language on a shared base model. It then serves all of them from one GPU deployment instead of running a separate model for each.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete run with the real library. It wraps GPT-2 with LoRA and trains it for 30 steps on one support sentence. It is deliberately overfitting so you can see the loss fall. Then it saves the adapter and reloads it on a fresh base model and merges it.

```python
import os
import torch
from peft import LoraConfig, PeftModel, get_peft_model
from transformers import AutoModelForCausalLM, AutoTokenizer

torch.manual_seed(0)
tokenizer = AutoTokenizer.from_pretrained("gpt2")
base = AutoModelForCausalLM.from_pretrained("gpt2")
config = LoraConfig(task_type="CAUSAL_LM", r=8, lora_alpha=16, lora_dropout=0.0,
                    target_modules=["c_attn", "c_proj"], fan_in_fan_out=True)
model = get_peft_model(base, config)
model.print_trainable_parameters()

text = "Customer: How do I reset my UPI PIN? Agent: Choose Forgot UPI PIN in the app and verify with your debit card."
batch = tokenizer(text, return_tensors="pt")
optimizer = torch.optim.AdamW([p for p in model.parameters() if p.requires_grad], lr=1e-3)

model.train()
for step in range(1, 31):
    loss = model(**batch, labels=batch["input_ids"]).loss
    loss.backward()
    optimizer.step()
    optimizer.zero_grad()
    if step in (1, 10, 20, 30):
        print(f"step {step:>2}  loss {loss.item():.3f}")

model.save_pretrained("upi-lora")
size_kb = sum(os.path.getsize(os.path.join("upi-lora", f)) for f in os.listdir("upi-lora")) / 1024
print("Adapter files:", sorted(os.listdir("upi-lora")), f"{size_kb:.0f} KB")

fresh_base = AutoModelForCausalLM.from_pretrained("gpt2")
reloaded = PeftModel.from_pretrained(fresh_base, "upi-lora")
merged = reloaded.merge_and_unload()
print("Merged model type:", type(merged).__name__)

```

Output:

```text
trainable params: 811,008 || all params: 125,250,816 || trainable%: 0.6475
step  1  loss 4.327
step 10  loss 1.543
step 20  loss 0.128
step 30  loss 0.018
Adapter files: ['README.md', 'adapter_config.json', 'adapter_model.safetensors'] 3183 KB
Merged model type: GPT2LMHeadModel
```

### 7.2 Code explanation

- LoraConfig targets both c_attn and c_proj so the trainable count rises to 811,008. c_proj matches both the attention output and the MLP output layers in GPT-2.
- The optimizer receives only parameters with requires_grad set to True which are the LoRA matrices.
- The loss falls from 4.3 to almost zero because the model memorises one sentence. Real training uses many examples and watches validation loss.
- save_pretrained writes only the adapter. It is about 3 MB while the full GPT-2 is about 500 MB in float32.
- PeftModel.from_pretrained puts the adapter back on a fresh base model and merge_and_unload returns a normal GPT2LMHeadModel with the update baked in.

### 7.3 Best coding practices

- Always call print_trainable_parameters after wrapping to confirm the count is what you expect.
- Print model.named_modules to pick target module names for a new architecture or use all-linear.
- Save adapters separately and record the exact base model id and revision in your run log.
- Merge only into a full precision or bfloat16 base model. Merging into a 4-bit model loses precision.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PEFT: the adapter methods covered in this lesson.
- Transformers: the base models PEFT wraps.
- bitsandbytes: 4-bit and 8-bit loading for QLoRA.
- TRL: trainers that accept a peft_config and apply PEFT for you.

### 8.2 Frameworks

Unsloth and Axolotl and LLaMA-Factory later in this module all produce PEFT compatible LoRA adapters. vLLM and SGLang can load those adapters for serving.

### 8.3 Tools

The Hugging Face Hub hosts adapters as normal repos. The adapter config records the base model so PeftModel.from_pretrained or AutoPeftModelForCausalLM can rebuild the full model in one call.

### 8.4 When to use each

Use LoRA for most tasks. Use QLoRA when the base model in bfloat16 does not fit in GPU memory. Try DoRA by setting use_dora to True when LoRA quality falls short of full fine-tuning. Use prompt tuning only for light task steering on large models.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Trains well under one percent of the parameters for typical LoRA settings.
- Adapters are small so you can keep one per task or customer.
- Works with hundreds of architectures and with QLoRA.
- Standard adapter format understood by the Hub and vLLM and other tools.

### 9.2 Drawbacks

- Target module names differ between architectures and must be checked.
- LoRA can still lag full fine-tuning on tasks that need large changes in knowledge.
- An unmerged adapter adds a little latency at inference time.
- QLoRA needs a CUDA GPU with bitsandbytes.

### 9.3 Trade-offs

Lower rank and fewer target modules mean less memory and smaller adapters but less capacity. Targeting all linear layers usually gives better quality than only attention layers at the cost of more trainable parameters.

### 9.4 Common mistakes

- Copying q_proj and v_proj from a Llama tutorial onto GPT-2 and getting a target modules not found error.
- Forgetting fan_in_fan_out for Conv1D based models such as GPT-2.
- Saving the full merged model when only the adapter is needed.
- Loading an adapter on a different base model or revision than the one it was trained on.

---

## 10. Best Practices

### 10.1 Industry standards

LoRA through PEFT is the default open source method for adapting large models on a budget. Model cards on the Hub list the base model so others can reproduce the setup.

### 10.2 Optimization techniques

Start with r of 8 or 16 and alpha of twice r as discussed in Module 7. Raise r or add target modules only when validation loss shows the adapter lacks capacity.

### 10.3 Performance recommendations

Use QLoRA with gradient checkpointing for large models on a single GPU. Use bfloat16 compute when the GPU supports it.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemma documentation includes guides for fine-tuning Gemma with LoRA using Hugging Face Transformers and PEFT.

### 11.2 OpenAI

OpenAI's gpt-oss models are on the Hub and the Hugging Face fine-tuning recipes for them use LoRA through PEFT.

### 11.3 Meta

Meta's llama-cookbook recipes for fine-tuning Llama models support LoRA through Hugging Face PEFT.

### 11.4 Predibase

Predibase built the open source LoRAX server to serve many fine-tuned LoRA adapters on one shared base model. It loads adapters in the PEFT format.

### 11.5 Amazon

Amazon SageMaker JumpStart and the Hugging Face containers on SageMaker support LoRA fine-tuning with PEFT for open models.

### 11.6 Microsoft

Microsoft researchers introduced LoRA in 2021. The LoRA method that PEFT implements comes from that paper.

### 11.7 Production architecture

A typical pipeline loads a base model and wraps it with PEFT and trains with TRL. It saves the adapter to a private Hub repo and either merges it for deployment or serves it with multi-LoRA support.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build two LoRA adapters on one small base model such as GPT-2 or a small Qwen model. One answers banking questions and one answers railway booking questions. Switch between them at runtime.

### 12.2 Step-by-step implementation

1. Write 50 to 100 short dialogues for each domain.
2. Wrap the base model with a LoraConfig and train one adapter per domain.
3. Save each adapter to its own folder and compare its size with the base model.
4. Load the base model once and add both adapters with load_adapter.
5. Switch adapters with set_adapter and compare answers for the same question.
6. Merge one adapter with merge_and_unload and confirm the merged model gives the same answers.

### 12.3 Production-ready approach

A production version uses QLoRA or LoRA on a 7 billion parameter or larger model through TRL. It evaluates each adapter on a held out set and serves them from one vLLM deployment with LoRA support turned on.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is target module names that do not exist in the model. Current PEFT raises a target modules not found error instead of training nothing. A quieter bug is a pattern that matches more layers than you meant. The trainable parameter count is the quickest way to catch it.

### 13.2 Debugging techniques

Print the trainable parameter count and list the names of trainable parameters. If the loss does not move check that the optimizer received the LoRA parameters and that gradient checkpointing is set up with enable_input_require_grads or prepare_model_for_kbit_training.

### 13.3 Monitoring

Watch training and validation loss and compare the adapter with the base model on the same evaluation set. An adapter that does not beat the base model is not worth deploying.

### 13.4 Logging

Log the full LoraConfig and the base model id and revision and the PEFT version for every run. The saved adapter_config.json already stores most of this.

### 13.5 Security

Adapters downloaded from the Hub can change a model's behaviour including its safety behaviour. Run the safety evaluation from Module 15 on any adapter before use and prefer safetensors files.

### 13.6 Cost optimization

Train adapters instead of full models and store only the adapters. One base model plus many small adapters costs far less in storage and GPU memory than many full fine-tuned copies.

---

## 14. Summary

### 14.1 Key takeaways

- PEFT injects small trainable modules into a frozen Transformers model.
- LoraConfig and get_peft_model and PeftModel.from_pretrained are the core calls.
- Adapters are small files that can be swapped or merged.
- QLoRA combines PEFT with 4-bit loading through bitsandbytes.

### 14.2 Important points to remember

- Check target module names for each architecture or use all-linear.
- Always print the trainable parameter count.
- Record the base model and revision with every adapter.
- The next lesson covers TRL the library for SFT and preference tuning that uses PEFT under the hood.

### 14.3 Quick revision

PEFT turns LoRA and QLoRA and other efficient methods into a few lines of code on top of Transformers. You train and save small adapters and load or merge them later. The next lesson covers TRL the library for SFT and preference and reinforcement learning based training.

