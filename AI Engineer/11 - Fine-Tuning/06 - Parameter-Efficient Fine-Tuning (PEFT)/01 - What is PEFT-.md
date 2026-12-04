# What is PEFT?

*AI Engineer › Fine-Tuning › Parameter-Efficient Fine-Tuning (PEFT)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/what-is-peft

The previous module covered supervised fine-tuning from the training objective to a full pipeline. In every example there the whole model could be updated. This module covers parameter efficient fine-tuning or PEFT. It adapts a large model by training only a tiny set of parameters while the original weights stay frozen. The first topic explains what PEFT is and how it works.

![Most of a model frozen with only a small number of parameters trained giving efficient cheaper fine-tuning](../images/what-is-peft/1785861905293-221297684.png)

*This is exactly what PEFT is: keeping most of a model frozen and training only a small number of parameters instead.*

---

## 1. Introduction

### 1.1 What is it?

Parameter efficient fine-tuning is a family of methods that adapt a pretrained model by training a small number of parameters that is often well under 1 percent of the total. The pretrained weights are frozen. Training either adds a few new parameters such as LoRA matrices or adapters or updates a small chosen subset such as bias terms.

The training objective does not change. You still run SFT with the same data and the same next token loss. Only the set of parameters that receive gradient updates is different.

### 1.2 Why does it exist?

Full fine-tuning a 7B model in mixed precision with the AdamW optimiser needs roughly 16 bytes per parameter for weights and gradients and optimiser state. That is over 100 GB before counting activations so it needs several large GPUs. PEFT keeps the frozen weights in 16 bit or even 4 bit and stores gradients and optimiser state only for the small trainable part. The same 7B model can then be fine-tuned on a single 24 GB GPU and with 4 bit quantisation on even less.

### 1.3 Why should you learn it?

Most open model fine-tuning today uses PEFT and especially LoRA. It changes how much a fine-tune costs and how much disk each version takes and how many task variants you can serve. Every lesson in the next modules on LoRA and QLoRA and training on limited GPUs builds on the ideas here.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A Bollywood film dubbed for Tamil audiences does not reshoot the movie. It keeps every frame and adds a new audio track. One film can carry many audio tracks for many languages. PEFT works the same way. The base model stays as it is and each task gets a small add on that can be swapped in.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An edtech startup wants separate models for JEE doubt solving and NEET doubt solving and essay feedback. Full fine-tuning would mean three copies of a 7B model at about 14 GB each and GPUs they cannot afford. With PEFT they train three adapters of a few tens of MB each on one rented GPU and serve them all on top of one base model.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The previous module explained what to train on and how to run SFT. PEFT changes which weights that training updates. The data and chat templates and pipeline from the SFT module stay the same. Only the model stage changes.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Frozen parameters | Pretrained weights with requires_grad set to False. They are used in the forward pass but never updated |
| Trainable parameters | The small set that receives gradients and optimiser updates |
| Adapter | A small trainable module added to a frozen model. The word is also used loosely for any PEFT add on such as a LoRA adapter |
| LoRA | Low rank adaptation. Learns two small matrices whose product is added to a frozen weight matrix |
| Prompt or prefix tuning | Learns a few virtual token vectors that are fed to the frozen model |
| Selective fine-tuning | Updates only a chosen subset of existing weights such as biases in BitFit |
| Trainable percent | Trainable parameters divided by total parameters. Usually well under 1 percent with LoRA |

### 3.2 Fundamental principles

Full fine-tuning updates every weight. It needs memory for gradients and optimiser state for all parameters and produces a full copy of the model for every task. PEFT freezes the base. Gradients still flow backwards through the frozen layers to reach the trainable parameters but no gradient or optimiser state is stored for the frozen weights. Each task produces only a small file.

Research such as the LoRA paper showed that on many tasks PEFT matches full fine-tuning quality closely. It can fall behind when the task needs a lot of new knowledge or a very different skill and that is the main case where full fine-tuning is still worth its cost.

![Full fine-tuning updating every parameter expensive compared with PEFT updating a small fraction cheap](../images/what-is-peft/1785861910144-82144032.png)

*This comparison is exactly why PEFT has become so popular: it captures much of the benefit of fine-tuning at a fraction of the cost.*

### 3.3 Important components

- The frozen base model which holds almost all the knowledge.
- The PEFT modules such as LoRA matrices or adapter layers or virtual prompt tokens which hold the task specific change.
- The PEFT config that says which method to use and where. For LoRA this includes the rank r and alpha and target modules.
- The saved adapter which is a small file loaded on top of the same base model at inference.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Load the pretrained base model and tokenizer.
> - Write a PEFT config such as a LoRA config with rank and target modules.
> - Wrap the model with get_peft_model. This freezes base weights and adds trainable modules.
> - Check the trainable parameter count with print_trainable_parameters().
> - Train with the same SFT pipeline and data as before.
> - Save only the adapter. At inference load the base model and attach the adapter or merge it into the weights.

### 4.2 Internal processing

Take LoRA as the example. A frozen weight matrix W maps inputs x to outputs Wx. LoRA adds two small matrices A and B with rank r so the output becomes Wx + (alpha/r)BAx. B starts at zero so the model starts exactly as the base model. During training only A and B change. For a 4096 by 4096 matrix with r = 8 that is 65,536 trainable values instead of about 16.8 million.

![A pretrained model with most weights frozen a small set of parameters trained producing an adapted model with far fewer changes](../images/what-is-peft/1785861917576-382695853.png)

*This flow is exactly the standard PEFT pattern achieving adaptation while touching only a small fraction of the model.*

### 4.3 Data flow

PEFT methods fall into three broad groups. Additive methods add new parameters. Examples are adapter layers and prefix and prompt tuning and IA3 which learns small vectors that rescale activations. Selective methods train a subset of existing weights such as BitFit which trains only bias terms. Reparameterisation methods such as LoRA learn a low rank update to existing weight matrices. LoRA and its quantised form QLoRA are by far the most used today.

![PEFT methods including adapter based approaches prompt based approaches and selective methods like IA3](../images/what-is-peft/1785861923314-985840153.png)

*These are exactly the main families of PEFT techniques this module will explore in more depth.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A mostly frozen base model gets a small trainable component added trained on task specific data producing efficient specialized adaptation.

![A mostly frozen base model with a small trainable component added trained on task data producing efficient adaptation](../images/what-is-peft/1785861926363-831478272.png)

*This end-to-end view is exactly how PEFT fits within the broader fine-tuning lifecycle covered throughout this course.*

### 5.2 Component interaction

- The next lesson covers why PEFT and looks more closely at its cost and storage and serving benefits.
- This connects to what is fine-tuning and types of fine-tuning in Module 1 which introduced full fine-tuning and PEFT as options.
- It plugs into the SFT training pipeline from the previous module where PEFT replaces only the model stage.
- It leads to the LoRA and QLoRA module later in this course which covers rank and alpha and target modules and 4 bit quantisation in depth.

### 5.3 Scalability considerations

PEFT keeps memory close to the size of the frozen weights plus activations. Combined with 4 bit quantisation in QLoRA the QLoRA paper fine-tuned a 65B model on a single 48 GB GPU. Storage also scales well. A hundred task adapters may take a few GB while a hundred full copies of a 7B model would take over a terabyte.

### 5.4 Where it fits in production

Production teams usually keep one base model and many adapters. Serving engines such as vLLM can load several LoRA adapters on one base model and choose one per request. When only one adapter is needed it can be merged into the base weights so inference has no extra cost.

---

## 6. Examples

### 6.1 Beginner example

Wrap a small model with a LoRA config and call print_trainable_parameters(). Then train it with the same Trainer setup from the previous module. Nothing else in the pipeline changes. Section 7 shows this on a tiny model.

### 6.2 Intermediate example

Estimate memory before choosing between full fine-tuning and PEFT. The rough numbers below count only weights and gradients and optimiser state. Activations add more and depend on batch size and sequence length.

```python
def full_finetune_gb(params_b):
    bytes_per_param = 2 + 2 + 4 + 4 + 4
    return params_b * bytes_per_param


def lora_gb(params_b, trainable_fraction=0.005, weight_bytes=2):
    frozen = params_b * weight_bytes
    trainable = params_b * trainable_fraction * 16
    return frozen + trainable


for size in (1.5, 7, 70):
    print(f"{size:>5}B model | full fine-tune ~{full_finetune_gb(size):6.0f} GB"
          f" | LoRA bf16 ~{lora_gb(size):5.1f} GB | QLoRA 4-bit ~{lora_gb(size, weight_bytes=0.5):5.1f} GB")

# Output:
#   1.5B model | full fine-tune ~    24 GB | LoRA bf16 ~  3.1 GB | QLoRA 4-bit ~  0.9 GB
#     7B model | full fine-tune ~   112 GB | LoRA bf16 ~ 14.6 GB | QLoRA 4-bit ~  4.1 GB
#    70B model | full fine-tune ~  1120 GB | LoRA bf16 ~145.6 GB | QLoRA 4-bit ~ 40.6 GB
```

Full fine-tuning with AdamW in mixed precision needs about 16 bytes per parameter. That is 2 for bf16 weights and 2 for gradients and 4 for an fp32 master copy and 8 for the two Adam moments. LoRA keeps the frozen weights at 2 bytes and pays the 16 bytes only for the small trainable part. QLoRA stores the frozen weights in about half a byte.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A legal tech team fine-tunes a 7B open model on 20,000 Indian contract clauses with LoRA on one 24 GB GPU. The adapter trains well under 1 percent of the parameters and is a few tens of MB on disk. They keep separate adapters for clause summarisation and risk tagging and serve both from one base model.

---

## 7. Code Implementation

### 7.1 Complete implementation

The script below uses the real Hugging Face PEFT library on a tiny GPT-2 model built from scratch. It adds LoRA to the attention projection and trains three steps. It proves the base weights did not change and compares the saved adapter size with the full model.

```python
import os

import torch
from peft import LoraConfig, get_peft_model
from transformers import GPT2Config, GPT2LMHeadModel
from transformers.utils import logging

logging.set_verbosity_error()
logging.disable_progress_bar()
torch.manual_seed(0)

base = GPT2LMHeadModel(GPT2Config(vocab_size=1000, n_positions=128, n_embd=256, n_layer=4, n_head=4))
frozen_copy = base.transformer.h[0].attn.c_attn.weight.detach().clone()
base.save_pretrained("peft-out/full")

config = LoraConfig(r=8, lora_alpha=16, lora_dropout=0.0, target_modules=["c_attn"],
                    fan_in_fan_out=True, task_type="CAUSAL_LM")
model = get_peft_model(base, config)
model.print_trainable_parameters()

optimizer = torch.optim.AdamW([p for p in model.parameters() if p.requires_grad], lr=1e-3)
ids = torch.randint(0, 1000, (4, 32))
for step in range(3):
    loss = model(input_ids=ids, labels=ids).loss
    loss.backward()
    optimizer.step()
    optimizer.zero_grad()

w = model.base_model.model.transformer.h[0].attn.c_attn
print("base weight unchanged:", torch.equal(w.base_layer.weight, frozen_copy))
print("LoRA B is no longer zero:", bool(w.lora_B["default"].weight.abs().sum() > 0))

model.save_pretrained("peft-out/adapter")
kb = lambda path: os.path.getsize(path) // 1024
print(f"adapter file: {kb('peft-out/adapter/adapter_model.safetensors')} KB")
print(f"full model file: {kb('peft-out/full/model.safetensors')} KB")

# Output:
# trainable params: 32,768 || all params: 3,481,088 || trainable%: 0.9413
# base weight unchanged: True
# LoRA B is no longer zero: True
# adapter file: 128 KB
# full model file: 13474 KB
```

### 7.2 Code explanation

- LoraConfig sets rank 8 and alpha 16 and targets c_attn which is the attention projection in GPT-2. fan_in_fan_out=True is needed because GPT-2 stores this layer as a Conv1D with transposed weights.
- get_peft_model freezes all base weights and adds LoRA A and B matrices. Only 32,768 of 3,481,088 parameters are trainable which is 0.94 percent.
- The optimiser receives only parameters with requires_grad=True so no optimiser state is kept for frozen weights.
- After training the base weight is exactly unchanged while LoRA B has moved away from its zero start.
- save_pretrained on the PEFT model writes only the adapter. Here it is 128 KB against about 13 MB for the full model. On a real 7B model the gap is gigabytes against megabytes.

### 7.3 Best coding practices

- Always call print_trainable_parameters() before training to confirm the base is frozen.
- Use the Hugging Face PEFT library rather than writing adapters by hand.
- Use a higher learning rate than full fine-tuning. Around 1e-4 to 2e-4 is a common LoRA starting point.
- Save and version the adapter together with the exact base model name and revision it was trained on.
- Merge the adapter with merge_and_unload() when you need a single model with no inference overhead.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face PEFT with LoRA and AdaLoRA and IA3 and prefix tuning and prompt tuning and more behind one API.
- bitsandbytes for 4 bit and 8 bit loading used by QLoRA.
- TRL SFTTrainer which accepts a peft_config argument and handles PEFT for you.
- Unsloth for faster and lower memory LoRA training.

### 8.2 Frameworks

Axolotl and LLaMA-Factory support LoRA and QLoRA through config options. Meta's torchtune has LoRA and QLoRA recipes. On the serving side vLLM and LoRAX can serve many LoRA adapters on one base model.

### 8.3 Tools

Use torch.cuda.max_memory_allocated() or nvidia-smi to confirm the memory savings you expect. Compare the trainable parameter count against your estimate before every run.

### 8.4 When to use each

Use LoRA as the default PEFT method. Use QLoRA when GPU memory is tight. Use prompt or prefix tuning when you need extremely small per task files and can accept lower quality. Choose full fine-tuning only when PEFT clearly falls short on your evaluation.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Far less GPU memory because gradients and optimiser state exist only for a tiny set of parameters.
- Small adapter files so many tasks can share one base model.
- Lower risk of damaging the base model's general skills because its weights stay frozen.
- Faster experiments and lower cost per run.

### 9.2 Drawbacks

- Can fall short of full fine-tuning on tasks that need a lot of new knowledge or a big change in behaviour.
- Adds hyperparameters such as rank and alpha and target modules.
- An adapter only works with the exact base model it was trained on.
- Unmerged adapters add a small amount of inference compute.

### 9.3 Trade-offs

PEFT trades a small and often negligible loss in peak quality for large savings in memory and storage and cost. For most instruction and style and task fine-tunes that trade is clearly worth it.

### 9.4 Common mistakes

- Forgetting to freeze the base or wrapping the model twice so far more parameters train than expected.
- Using a full fine-tuning learning rate such as 1e-5 with LoRA so the adapter barely learns.
- Loading an adapter on a different base model or revision.
- Targeting too few modules and concluding PEFT does not work.
- Assuming PEFT removes the need for good data. It does not.

---

## 10. Best Practices

### 10.1 Industry standards

The common practice for open models is LoRA or QLoRA through the Hugging Face PEFT library or a framework built on it. Full fine-tuning is kept for cases where evaluation shows PEFT is not enough.

### 10.2 Optimization techniques

Start with LoRA on all linear layers of the attention and MLP blocks. Use a moderate rank such as 8 or 16 and tune from there. The LoRA module later in this course covers these choices in detail.

### 10.3 Performance recommendations

Compare the PEFT model with the base model and if affordable with a full fine-tune on the same evaluation set. Keep the method that meets the quality target at the lowest cost.

---

## 11. Real Company Usage

### 11.1 Microsoft (LoRA)

LoRA was introduced in 2021 by researchers at Microsoft. Their paper showed that low rank updates could match full fine-tuning on GPT-3 175B while cutting trainable parameters by about 10,000 times.

### 11.2 Google (Adapters and prompt tuning)

Researchers at Google introduced adapter modules for transformers in 2019 and prompt tuning in 2021. Both are core PEFT methods.

### 11.3 University of Washington (QLoRA)

The QLoRA paper from the University of Washington combined 4 bit quantisation with LoRA and fine-tuned a 65B model on a single 48 GB GPU.

### 11.4 Hugging Face

Hugging Face maintains the PEFT library which implements LoRA and IA3 and prompt tuning and many other methods and integrates them with Transformers and TRL.

### 11.5 Meta

Meta's torchtune library ships LoRA and QLoRA fine-tuning recipes for Llama models so they can be adapted on modest hardware.

### 11.6 Amazon

Amazon SageMaker JumpStart offers parameter efficient fine-tuning options such as LoRA for several open models.

### 11.7 Production architecture

A typical production system stores one base model and a registry of LoRA adapters with the base model revision recorded for each. A serving engine loads adapters on demand or a single adapter is merged for deployment.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a PEFT experiment that measures what PEFT actually saves.

### 12.2 Step-by-step implementation

1. Run the code in section 7 and note the trainable percent and adapter size.
2. Change r from 8 to 32 and predict the new trainable count before running.
3. Add more target modules such as c_proj and c_fc and compare counts.
4. Use the estimate in section 6.2 for a 7B model and check it against a real run if you have a GPU.
5. Train a small LoRA adapter with the SFT pipeline from the previous module and merge it with merge_and_unload().

### 12.3 Production-ready approach

A production ready approach uses LoRA or QLoRA through the PEFT library. It checks the trainable count before every run and versions adapters with their base model. It serves many adapters on one base or merges a single one.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is all parameters still being trainable because the model was not wrapped correctly or a module was unfrozen by mistake. Another is a target_modules name that matches nothing in the model which raises an error or trains far fewer layers than intended.

### 13.2 Debugging techniques

Print model.print_trainable_parameters() and list the names of modules with requires_grad=True. If memory is higher than expected check for gradient storage on frozen layers and for very long sequences that inflate activations.

### 13.3 Monitoring

Track the trainable parameter count and peak GPU memory. Track training loss and validation loss too. A trainable percent far above your estimate is an early warning.

### 13.4 Logging

Log the PEFT method and its config and the base model name and revision and the adapter path for every run.

### 13.5 Security

An adapter can carry knowledge from sensitive training data just like a full model. Store and share adapters under the same access rules as the data.

### 13.6 Cost optimization

PEFT is one of the biggest cost savers in fine-tuning. Pair it with 4 bit loading for very large models. Keep many small adapters instead of many full model copies.

---

## 14. Summary

### 14.1 Key takeaways

- PEFT adapts a model by training a small set of parameters while the base weights stay frozen.
- The training data and loss are the same as SFT. Only the trainable parameters change.
- Main families are additive methods and selective methods and reparameterisation methods such as LoRA.
- It cuts GPU memory and storage dramatically and lets many tasks share one base model.

### 14.2 Important points to remember

- Check print_trainable_parameters() before every run.
- Use a higher learning rate for LoRA than for full fine-tuning.
- An adapter only works with its own base model.
- The next lesson covers why PEFT and looks more closely at its benefits.

### 14.3 Quick revision

PEFT freezes a pretrained model and trains only a small set of added or chosen parameters with the same SFT data and loss. It makes large model fine-tuning affordable and lets one base model serve many small adapters. The next lesson covers why PEFT and looks more closely at its benefits.

