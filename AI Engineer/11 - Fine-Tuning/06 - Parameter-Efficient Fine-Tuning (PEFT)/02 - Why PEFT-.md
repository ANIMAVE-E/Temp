# Why PEFT?

*AI Engineer › Fine-Tuning › Parameter-Efficient Fine-Tuning (PEFT)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/why-peft

The previous lesson defined PEFT: you freeze the pretrained model and train only a small number of new or selected parameters. This lesson answers the practical question. Why do teams almost always pick PEFT over full fine-tuning today? The answer comes down to four things you can measure: GPU memory during training, training cost, storage per task and how well the base model keeps what it already knew.

![Why PEFT matters shown through much lower memory use faster cheaper training and easy storage and swapping of many small adapters](../images/why-peft/1785862015045-308857707.png)

*These are exactly the concrete benefits that explain why PEFT has become so widely adopted.*

---

## 1. Introduction

### 1.1 What is it?

Why PEFT is a set of concrete and measurable benefits. When you fine-tune all weights of a 7 billion parameter model with the Adam optimizer you need roughly 112 GB of GPU memory before counting activations. When you freeze those weights and train a LoRA adapter you need about 15 GB. That gap decides whether you can fine-tune at all on the hardware you have.

### 1.2 Why does it exist?

Full fine-tuning was the default when models had a few hundred million parameters. A BERT base model has about 110 million parameters and fits on almost any GPU. Modern LLMs have billions of parameters. Training every one of them needs memory for the weights, the gradients and the optimizer state, and that grows faster than most teams can afford. PEFT exists so that adapting these large models stays possible on one or two ordinary GPUs.

### 1.3 Why should you learn it?

In real projects someone will ask why you did not just fine-tune the whole model. You should be able to answer with numbers: memory needed, cost per training run, size of the saved checkpoint and risk of forgetting. Knowing these numbers also helps you choose between the PEFT methods in the rest of this module, because each method trades these benefits differently.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a big coaching institute in Kota. It does not build a new building for every batch of students. It keeps one building and changes the timetable and the teacher for each batch. The building is the frozen base model. The timetable is the small adapter. One building serves many batches at a fraction of the cost.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Bengaluru startup wants a support bot that answers in Hinglish and knows its own product. It has one rented 24 GB GPU. Full fine-tuning of a 7B model needs more than 100 GB of GPU memory, so it cannot even start. With LoRA the frozen 7B model takes about 14 GB in bf16 and the adapter adds only a small amount of training state. With QLoRA the base drops to about 4 GB. The same GPU that could not start a full fine-tune can now train the model in a few hours.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The previous lesson explained the mechanism of PEFT. Without the numbers behind it PEFT can look like a shortcut that hurts quality. This lesson shows that for most tasks it gets close to full fine-tuning quality while cutting memory, cost and storage by large factors. That is why it became the default.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Memory footprint | Total GPU memory a training run needs: weights plus gradients plus optimizer state plus activations |
| Optimizer state | Extra numbers Adam keeps per trainable parameter (two moment values and often an fp32 master copy) |
| Trainable parameters | Parameters that get gradients and updates; in PEFT usually under 1% of the model |
| Adapter | The small set of trained PEFT weights saved as its own file |
| Adapter swapping | Loading a different adapter on the same base model to switch tasks |
| Catastrophic forgetting | When fine-tuning on a new task makes the model worse at things it could do before |

### 3.2 Fundamental principles

Full fine-tuning in mixed precision with Adam costs about 16 bytes per parameter: 2 bytes for bf16 weights, 2 bytes for gradients and about 12 bytes for the fp32 master weights and the two Adam moments. For 7 billion parameters that is about 112 GB. With PEFT the frozen weights need only 2 bytes each in bf16 (or about 0.5 bytes in 4 bit) and get no gradients or optimizer state. Only the small trainable part pays the full 16 bytes.

![Full fine-tuning needing massive expensive GPU hardware compared with PEFT being feasible on a single modest GPU](../images/why-peft/1785862016927-714881934.png)

*This comparison is exactly why PEFT matters so much in practice: it removes a hardware barrier that would otherwise block most teams entirely.*

### 3.3 Important components

- Memory: frozen weights need no gradients and no optimizer state, so most of the 16 bytes per parameter disappears.
- Compute: gradients still flow back through the model but no weight gradients are computed or applied for frozen layers, so each step is cheaper.
- Storage: an adapter is often tens of MB while a full checkpoint of a 7B model is about 14 GB.
- Forgetting: the original weights never change, so the base model's general skills are better protected.
- Swapping: one base model in GPU memory can serve many adapters, one per task or customer.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Write down the model size, for example 7B parameters.
> - Estimate full fine-tuning memory: 7 x 16 bytes = about 112 GB plus activations.
> - Compare with your GPU, for example 24 GB. Full fine-tuning does not fit.
> - Estimate LoRA memory: 7 x 2 bytes = 14 GB for the frozen base plus a small amount for the adapter. It fits.
> - If it is still tight use QLoRA: the base in 4 bit is about 4 GB.
> - Train the adapter and save only the adapter file.

### 4.2 Internal processing

Inside a training step the forward pass runs through the whole model as usual. In the backward pass gradients still travel through frozen layers so that they can reach the adapter, but PyTorch does not compute or store weight gradients for parameters with requires_grad set to False. The optimizer only sees the adapter parameters. That is where the memory and compute savings come from. Activations are still stored, so batch size and sequence length still matter; gradient checkpointing helps there.

![Limited GPU memory making full fine-tuning infeasible PEFT training a small fittable set instead making fine-tuning possible](../images/why-peft/1785862018565-127269130.png)

*This flow is exactly the practical benefit PEFT delivers: turning an impossible task into a feasible one given real hardware constraints.*

### 4.3 Data flow

After training a full fine-tune saves a complete copy of the model for every task. A PEFT run saves only the adapter. With LoRA rank 16 on two attention matrices of a 32 layer model with hidden size 4096 the adapter has about 8.4 million parameters, which is about 17 MB in bf16. The base model is stored once and shared.

![A full fine-tuned model needing a full copy per task compared with a PEFT adapter being a tiny file per task sharing a common base](../images/why-peft/1785862020443-612156277.png)

*This is exactly another major benefit of PEFT: dramatically cheaper storage when supporting many different specialized tasks.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

One shared base model sits in GPU memory. Small adapters for task A, task B and task C sit next to it. Each request picks its adapter and the base model does the heavy work for all of them.

![A shared base model supporting separate small adapters for task A task B and task C](../images/why-peft/1785862022126-937930858.png)

*This end-to-end view is exactly how PEFT's benefits play out architecturally: one shared base model efficiently serving many specialized needs.*

### 5.2 Component interaction

- The previous lesson (What is PEFT?) defined the idea of training only a small part of the model.
- The next lesson covers Adapter Tuning, one of the earliest PEFT methods, which inserts small bottleneck layers into each transformer block.
- The later LoRA and QLoRA module shows the most widely used PEFT method and how 4 bit quantization pushes the memory savings further.

### 5.3 Scalability considerations

Storage and serving cost stay almost flat as tasks grow. Ten tasks need ten full checkpoints of 14 GB each (140 GB) with full fine-tuning but only one 14 GB base plus ten small adapters with PEFT. Serving engines such as vLLM can keep many LoRA adapters ready for one base model and apply the right one per request in the same batch.

### 5.4 Where it fits in production

In production PEFT is used for per customer customisation, per language or per domain variants and quick experiments. Teams train an adapter, evaluate it, store it in a model registry next to the base model version it was trained on, and load it at serving time. Because adapters are small they are easy to version, roll back and A/B test.

---

## 6. Examples

### 6.1 Beginner example

Check what a PEFT config actually trains. This example builds a tiny GPT-2 style model locally (no download) and adds a LoRA adapter to its attention layer.

```python
import torch
from transformers import GPT2Config, GPT2LMHeadModel
from peft import LoraConfig, get_peft_model

torch.manual_seed(0)
config = GPT2Config(n_layer=4, n_embd=256, n_head=4, vocab_size=5000, bos_token_id=0, eos_token_id=0)
model = GPT2LMHeadModel(config)

total = sum(p.numel() for p in model.parameters())
print(f"Full fine-tuning trains {total:,} parameters")

lora_config = LoraConfig(r=8, lora_alpha=16, target_modules=["c_attn"], lora_dropout=0.05, fan_in_fan_out=True, task_type="CAUSAL_LM")
peft_model = get_peft_model(model, lora_config)
peft_model.print_trainable_parameters()

# Output:
# Full fine-tuning trains 4,701,696 parameters
# trainable params: 32,768 || all params: 4,734,464 || trainable%: 0.6921

```

Only 32,768 of about 4.7 million parameters are trainable, which is 0.69%. On a real 7B model the same idea gives a trainable share well under 1%.

### 6.2 Intermediate example

Estimate whether a model fits your GPU before you rent anything. Multiply the parameter count in billions by 16 for full fine-tuning and by about 2 for a LoRA base in bf16. A 13B model needs about 208 GB for full fine-tuning but about 27 GB for LoRA, so it fits on one 40 GB or 48 GB GPU. With QLoRA it needs about 8 GB plus activations. Section 7 turns this rule into code.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A SaaS company serving hundreds of business customers keeps one base model on its GPUs and trains one LoRA adapter per customer on that customer's documents. Storing hundreds of 17 MB adapters is cheap. Storing hundreds of 14 GB full models would need several TB and many more GPUs to serve. Multi LoRA serving systems such as vLLM, LoRAX and the S-LoRA research system were built for exactly this pattern.

---

## 7. Code Implementation

### 7.1 Complete implementation

This script estimates training memory and storage for full fine-tuning, LoRA and QLoRA. It counts weights, gradients and optimizer state but not activations, so treat the numbers as a lower bound.

```python
BYTES_FULL = 2 + 2 + 12
BYTES_FROZEN_BF16 = 2
BYTES_FROZEN_4BIT = 0.5


def full_finetune_gb(params_billion):
    return params_billion * BYTES_FULL


def peft_gb(params_billion, trainable_fraction, frozen_bytes):
    frozen = params_billion * frozen_bytes
    trainable = params_billion * trainable_fraction * BYTES_FULL
    return frozen + trainable


def lora_params(layers, hidden, r, matrices_per_layer):
    return layers * matrices_per_layer * r * (hidden + hidden)


def storage_mb(num_tasks, base_mb, adapter_mb):
    full = base_mb * num_tasks
    peft = base_mb + adapter_mb * num_tasks
    return full, peft


if __name__ == "__main__":
    for size in [1, 7, 13]:
        full = full_finetune_gb(size)
        lora = peft_gb(size, 0.005, BYTES_FROZEN_BF16)
        qlora = peft_gb(size, 0.005, BYTES_FROZEN_4BIT)
        print(f"{size}B model: full {full:.0f} GB | LoRA {lora:.1f} GB | QLoRA {qlora:.1f} GB")

    adapter = lora_params(layers=32, hidden=4096, r=16, matrices_per_layer=2)
    adapter_mb = adapter * 2 / 1e6
    print(f"LoRA adapter for a 7B model: {adapter:,} params = {adapter_mb:.1f} MB")

    for tasks in [1, 10, 50]:
        full, peft = storage_mb(tasks, base_mb=14000, adapter_mb=adapter_mb)
        print(f"{tasks} tasks: full copies {full / 1000:.0f} GB | base + adapters {peft / 1000:.1f} GB")

# Output:
# 1B model: full 16 GB | LoRA 2.1 GB | QLoRA 0.6 GB
# 7B model: full 112 GB | LoRA 14.6 GB | QLoRA 4.1 GB
# 13B model: full 208 GB | LoRA 27.0 GB | QLoRA 7.5 GB
# LoRA adapter for a 7B model: 8,388,608 params = 16.8 MB
# 1 tasks: full copies 14 GB | base + adapters 14.0 GB
# 10 tasks: full copies 140 GB | base + adapters 14.2 GB
# 50 tasks: full copies 700 GB | base + adapters 14.8 GB

```

### 7.2 Code explanation

- BYTES_FULL is 16: bf16 weight (2) plus bf16 gradient (2) plus fp32 master copy and two Adam moments (12).
- peft_gb charges only 2 bytes (bf16) or 0.5 bytes (4 bit) for frozen weights and the full 16 bytes only for the small trainable fraction.
- lora_params counts a LoRA adapter: each adapted square matrix adds r x (input size + output size) parameters.
- storage_mb compares saving one full model per task with one shared base plus one adapter per task. The gap grows with every new task.

### 7.3 Best coding practices

- Always estimate memory before you start; activations and long sequences can add many GB on top of these numbers.
- Use print_trainable_parameters() after get_peft_model to confirm you are training what you think you are training.
- Save adapters with save_pretrained and record which base model version they belong to. An adapter only works with the base it was trained on.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face PEFT: LoRA, prefix tuning, prompt tuning, P-tuning, IA3 and more behind one config based API.
- Hugging Face TRL: SFTTrainer accepts a peft_config so PEFT plugs straight into supervised fine-tuning.
- bitsandbytes: 4 bit and 8 bit loading used by QLoRA.

### 8.2 Frameworks

Unsloth, Axolotl, LLaMA-Factory and torchtune wrap PEFT style training with ready recipes and memory optimisations. On the serving side vLLM and LoRAX can serve many LoRA adapters on one base model.

### 8.3 Tools

torch.cuda.max_memory_allocated() tells you the real peak memory of a training run. The Hugging Face accelerate estimate-memory command gives a quick estimate of the memory a model's weights need before you load it.

### 8.4 When to use each

Use PEFT when the GPU memory you have is far below 16 bytes per parameter, when you need many task variants of one model, or when you want to protect the base model's general skills. Consider full fine-tuning when you have the hardware and the task needs a very large change to the model, for example heavy continued pretraining on a new language or domain.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Training memory drops from about 16 bytes per parameter to about 2 bytes (bf16) or 0.5 bytes (4 bit) for most of the model.
- Each training step is cheaper because frozen weights get no gradients or optimizer updates.
- Adapters are MB sized files that are fast to save, upload, version and swap.
- The frozen base keeps more of its general ability; the paper LoRA Learns Less and Forgets Less (Biderman et al. 2024) found LoRA forgets less than full fine-tuning.
- For many tasks quality comes close to full fine-tuning, as the original LoRA paper showed on GPT-3 175B.

### 9.2 Drawbacks

- On tasks that need a large change to the model, such as learning a new programming language or heavy domain pretraining, PEFT can fall short of full fine-tuning.
- PEFT does not reduce activation memory, so long sequences still need gradient checkpointing or smaller batches.
- Each adapter is tied to one exact base model version; upgrade the base and you must retrain the adapters.
- Serving many adapters needs a serving engine that supports it, otherwise you pay extra latency to load and swap them.

### 9.3 Trade-offs

You give up a little peak quality on hard tasks in exchange for a large drop in memory, cost and storage. For most business tasks such as style, output format, domain vocabulary or classification that trade is clearly worth it.

### 9.4 Common mistakes

- Assuming PEFT removes all memory limits and then running out of memory because of long sequences and large batches.
- Loading an adapter on a different base model than the one it was trained on.
- Reusing the full fine-tuning learning rate; PEFT methods usually need a higher one (for LoRA often around 1e-4 to 2e-4).
- Keeping a full model copy per task out of habit instead of storing only adapters.

---

## 10. Best Practices

### 10.1 Industry standards

Most open model fine-tuning today starts with LoRA or QLoRA. The Hugging Face Hub hosts many thousands of adapters next to their base models, and the big cloud providers offer parameter efficient tuning in their managed fine-tuning services.

### 10.2 Optimization techniques

Combine PEFT with gradient checkpointing and bf16 to cut activation memory, use 4 bit loading (QLoRA) when the base model is still too big, and pack short training examples together to keep the GPU busy.

### 10.3 Performance recommendations

Run a short trial of a few steps and read the peak memory before starting a long run. Compare the adapter's evaluation scores with the base model and, if you can afford it once, with a full fine-tune of a small model, so you know how much quality the savings cost you.

---

## 11. Real Company Usage

### 11.1 Google

Google Cloud's Vertex AI offers supervised tuning for Gemini models and describes it as parameter efficient tuning, so customers get a tuned model without Google storing a full model copy for each of them.

### 11.2 Microsoft

LoRA was introduced by researchers at Microsoft (Hu et al. 2021). Their paper reported that on GPT-3 175B LoRA cut trainable parameters by about 10,000 times and training GPU memory by about 3 times while matching full fine-tuning on their benchmarks. Microsoft's Azure OpenAI fine-tuning documentation states that it uses LoRA.

### 11.3 Meta

Meta's Llama ecosystem includes official fine-tuning recipes, and the PyTorch torchtune library ships LoRA and QLoRA recipes so the open Llama models can be fine-tuned on a single GPU.

### 11.4 Apple

Apple's 2024 foundation models report describes small LoRA adapters on top of one on device base model in Apple Intelligence. Different adapters are loaded for features such as summarisation or proofreading, which is adapter swapping in a real product.

### 11.5 Hugging Face

Hugging Face maintains the open source PEFT library used in this course. The QLoRA paper (Dettmers et al. 2023) used it together with bitsandbytes to fine-tune a 65B parameter model on a single 48 GB GPU.

### 11.6 Multi adapter serving

Open source serving engines such as vLLM and LoRAX let one deployed base model serve many LoRA adapters at once, so a platform with many customers does not need one GPU deployment per customer.

### 11.7 Production architecture

A typical setup is one base model per GPU group, an adapter registry in object storage such as S3, and a serving engine that loads adapters on demand and keeps the popular ones in GPU memory.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small calculator that tells a user whether full fine-tuning, LoRA or QLoRA fits on their GPU for a given model size, and check one estimate by running a real PEFT model.

### 12.2 Step-by-step implementation

1. Write a function that returns full fine-tuning memory as 16 bytes per parameter.
2. Write a function that returns LoRA and QLoRA memory using 2 bytes and 0.5 bytes for the frozen base plus 16 bytes for the trainable part.
3. Take the GPU size as input and print which options fit, with a 20% margin for activations.
4. Build a tiny GPT-2 model from a config as in example 6.1, wrap it with LoraConfig and check that the trainable count matches your formula.

### 12.3 Production-ready approach

Add a column for storage across N tasks, read real parameter counts from model configs instead of typing them in, and print a short recommendation. This is the kind of check a senior engineer does before spending money on a GPU.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is setting up PEFT but still training the whole model, for example by building a custom optimizer from the original model's parameters before wrapping it. Another is out of memory errors that come from activations, not weights, when sequences are long.

### 13.2 Debugging techniques

Call print_trainable_parameters() and check the percentage. Log torch.cuda.max_memory_allocated() after a few steps. If memory is still too high, turn on gradient checkpointing, lower the batch size or load the base in 4 bit.

### 13.3 Monitoring

Track peak GPU memory, step time and evaluation loss for each adapter. In serving, track adapter load time, cache hit rate and latency per adapter.

### 13.4 Logging

Log the base model name and revision, the PEFT method and its config (for LoRA: r, lora_alpha and target_modules) and the dataset version next to every saved adapter.

### 13.5 Security

Keep each customer's adapter in its own storage path with access control. An adapter trained on one customer's private data can leak that data if it is served to another customer.

### 13.6 Cost optimization

Rent the smallest GPU that fits the PEFT estimate, use spot instances for short adapter runs and store adapters instead of full checkpoints. These savings add up quickly when you train many variants.

---

## 14. Summary

### 14.1 Key takeaways

- Full fine-tuning needs about 16 bytes of GPU memory per parameter; PEFT needs about 2 (bf16) or 0.5 (4 bit) for the frozen part.
- That turns a 112 GB job for a 7B model into one that fits a single 24 GB GPU.
- Adapters are MB sized, so many tasks can share one stored and served base model.
- Frozen base weights help protect the model's general skills.

### 14.2 Important points to remember

- PEFT does not reduce activation memory; plan for it separately.
- An adapter only works with the exact base model it was trained on.
- The next lesson covers Adapter Tuning, one of the earliest PEFT methods.

### 14.3 Quick revision

PEFT matters because it makes fine-tuning fit real hardware: about 16 bytes per parameter for full fine-tuning against about 2 or less for PEFT, MB sized adapters instead of GB sized checkpoints, and less forgetting. The next lesson covers Adapter Tuning, one of the earliest PEFT methods.

