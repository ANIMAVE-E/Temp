# Memory Optimization

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Performance Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/memory-optimization

The previous lesson covered double quantization which compresses the quantization scale values themselves. This lesson steps back and looks at the whole memory bill of a training run. You will see exactly where the GPU memory goes and how quantization LoRA mixed precision gradient checkpointing and 8-bit or paged optimizers each attack a different part of that bill.

![Limited GPU memory with multiple optimization techniques combined letting a large model fit and train](../images/memory-optimization/1785863438809-869471344.png)

*This is exactly what memory optimization is about: combining several techniques together so a large model can actually fit and train within limited GPU memory.*

---

## 1. Introduction

### 1.1 What is it?

Memory optimization is the practice of reducing the peak GPU memory a training run needs so that a large model fits on the hardware you actually have. It works by attacking the four things that live in GPU memory during training: the model weights the gradients the optimizer states and the activations saved for the backward pass.

### 1.2 Why does it exist?

It exists because the memory bill of plain full fine-tuning is far larger than the model file. With the AdamW optimizer every trainable parameter needs its weight its gradient and two optimizer statistics. In mixed precision that adds up to about 16 bytes per parameter. A 7 billion parameter model therefore needs about 112 GB before a single activation is stored while a single A100 has 40 or 80 GB and a typical consumer GPU has 8 to 24 GB.

### 1.3 Why should you learn it?

This lesson ties together everything covered so far in this module. Once you can do the memory arithmetic yourself you can look at a model size and a GPU and decide in a minute whether you need LoRA alone QLoRA or QLoRA plus gradient checkpointing. That is the decision you will make on every real fine-tuning project and the next lesson puts it into practice.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Packing for a trip with one cabin bag means combining several strategies at once. You roll clothes to save space wear the bulky jacket instead of packing it and leave behind anything you can buy at the destination. Each trick saves space in a different way. Memory optimization works the same way: each technique shrinks a different part of the memory bill.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A startup in Bengaluru wants to fine-tune a 7B open model on its own support tickets. Full fine-tuning needs well over 100 GB of GPU memory which means renting several A100s. With QLoRA and gradient checkpointing the same job fits on one 24 GB GPU which costs a small fraction of that per hour.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Quantization and LoRA each help on their own but they shrink different things. Quantization shrinks the frozen base weights. LoRA shrinks the number of trainable parameters which removes most of the gradient and optimizer memory. Neither one touches activations which is where gradient checkpointing comes in. Knowing which technique attacks which part of the bill is the whole skill.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Peak memory usage | The maximum GPU memory a training job needs at any single moment usually during the backward pass |
| Optimizer states | Extra numbers the optimizer keeps per trainable parameter. AdamW keeps two (momentum and variance) usually in fp32 so 8 bytes per parameter |
| Activations | Intermediate outputs of every layer saved during the forward pass so the backward pass can compute gradients. They grow with batch size and sequence length |
| Gradient checkpointing | Saving only some activations and recomputing the rest during backpropagation. It trades extra compute (roughly one more forward pass) for much less activation memory |
| Mixed precision training | Running the forward and backward pass in bf16 or fp16 while keeping a master copy of the weights in fp32 for stable updates |
| 8-bit and paged optimizers | Optimizers from bitsandbytes that store their states in 8 bits or move them to CPU memory when the GPU runs short |

### 3.2 Fundamental principles

Naive training keeps everything in memory at once: full precision weights gradients for every parameter two AdamW states for every parameter and every activation from the forward pass. Optimized training removes or shrinks each of these piece by piece. The table below shows the rough bytes per parameter for each part so you can see which technique to reach for.

| Part of the bill | Full fine-tune (mixed precision) | LoRA on bf16 base | QLoRA on 4-bit base |
|---|---|---|---|
| Base weights | 2 bytes bf16 plus 4 bytes fp32 master copy | 2 bytes bf16 (frozen) | about 0.5 bytes 4-bit (frozen) |
| Gradients | 2 bytes per parameter | only for adapter parameters | only for adapter parameters |
| AdamW states | 8 bytes per parameter | only for adapter parameters | only for adapter parameters |
| Activations | depend on batch and sequence length | same as full fine-tune | same as full fine-tune |
| Rough total for a 7B model excluding activations | about 112 GB | about 15 GB | about 4 GB |

![Naive training keeping everything in memory at once compared with optimized training reducing peak memory usage through combined techniques](../images/memory-optimization/1785863440644-352403356.png)

*This comparison is exactly why memory optimization techniques matter so much for training large models on limited hardware.*

### 3.3 Important components

- Quantization covered earlier in this module shrinks the frozen base weights from 2 bytes to about half a byte per parameter.
- LoRA covered earlier in this module trains small adapter matrices instead of the full model which removes most gradient and optimizer memory.
- Mixed precision runs computation in bf16 which halves activation memory and speeds up training on modern GPUs.
- Gradient checkpointing stores only a few activations and recomputes the rest during the backward pass.
- 8-bit and paged optimizers shrink optimizer states or spill them to CPU memory during memory spikes.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Estimate the memory bill for weights gradients optimizer states and activations.
> - Load the base model in 4-bit if the weights alone do not fit comfortably.
> - Attach LoRA adapters so only a tiny fraction of parameters needs gradients and optimizer states.
> - Turn on bf16 mixed precision and gradient checkpointing to cut activation memory.
> - Use a paged 8-bit optimizer to absorb memory spikes.
> - Measure the real peak memory and adjust batch size or sequence length.

### 4.2 Internal processing

During a QLoRA step the 4-bit base weights are dequantized to bf16 one layer at a time just for the matrix multiply and then discarded. Gradients flow through the frozen base weights but are only stored for the LoRA adapters. With checkpointing on the forward pass keeps only the inputs to each transformer block. The backward pass recomputes each block's activations right before it needs them so only one block's activations are in memory at a time.

![Applying quantization LoRA and checkpointing together peak memory usage dropping significantly training becoming feasible](../images/memory-optimization/1785863442287-714738512.png)

*This flow is exactly how memory optimization techniques stack together to turn an infeasible training job into a workable one.*

### 4.3 Data flow

Memory flows through a training step in a fixed order. Weights are always resident. Activations pile up during the forward pass and peak just before the backward pass begins. Gradients and optimizer states appear during the backward pass and the optimizer step. This is why out of memory errors usually show up at the first backward pass or the first optimizer step rather than when the model loads.

![Common memory optimization techniques including quantization and LoRA gradient checkpointing and mixed precision training](../images/memory-optimization/1785863443976-951566234.png)

*This is exactly the typical combination of techniques used together when fine-tuning a large model under memory constraints.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The stack has layers. At the bottom the base model is loaded in 4-bit with bitsandbytes. On top of it PEFT attaches LoRA adapters. The Trainer then adds bf16 mixed precision gradient checkpointing and a paged optimizer. Each layer of the stack removes a different slice of memory so together they turn an impossible job into one that fits on a single GPU.

![A large model training job with a memory optimization stack applied reduced peak memory footprint training running successfully](../images/memory-optimization/1785863445560-138205457.png)

*This end-to-end view is exactly how the individual techniques covered in this module come together into one practical training setup.*

### 5.2 Component interaction

- The next lesson covers training large models on limited GPUs and applies this whole stack in practice.
- Quantization NF4 and double quantization covered earlier in this module provide the 4-bit base weights.
- LoRA covered earlier in this module provides the small trainable adapters.
- When one GPU is still not enough tools like DeepSpeed ZeRO and PyTorch FSDP shard weights gradients and optimizer states across several GPUs.

### 5.3 Scalability considerations

Activations are the part that scales with your data. Doubling the sequence length roughly doubles activation memory and attention can grow even faster without memory efficient attention kernels. That is why gradient checkpointing and smaller micro batches with gradient accumulation matter most for long context fine-tuning. Weight and optimizer memory on the other hand scale with model size and only quantization LoRA or sharding can reduce them.

### 5.4 Where it fits in production

In production fine-tuning QLoRA with gradient checkpointing and bf16 is a common default for adapting 7B to 70B open models on one or a few GPUs. Teams record the exact stack with each run because changing any one setting changes both memory use and final model quality.

---

## 6. Examples

### 6.1 Beginner example

Fine-tuning a 1B parameter model with LoRA in bf16. The base weights take about 2 GB and the adapters add very little so this fits on an 8 GB laptop GPU or a free Colab T4 with room for activations.

### 6.2 Intermediate example

Fine-tuning a 7B model with LoRA in bf16 plus gradient checkpointing on a 24 GB GPU. The weights take about 14 GB and checkpointing keeps activations small enough to fit the rest.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Fine-tuning a 65B or 70B model with QLoRA. The QLoRA paper fine-tuned a 65B model on a single 48 GB GPU by combining 4-bit NF4 weights double quantization LoRA adapters and paged optimizers. Without these techniques the same job would need well over a terabyte of GPU memory spread across many GPUs.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small estimator that does the memory arithmetic from this lesson. It counts weights gradients optimizer states and the fp32 master copy and leaves activations out because they depend on batch size and sequence length.

```python
def training_memory_gb(n_params_billion, weight_bytes, trainable_fraction,
                       grad_bytes=2, optim_bytes=8, master_bytes=4):
    n = n_params_billion * 1e9
    trainable = n * trainable_fraction
    weights = n * weight_bytes
    grads = trainable * grad_bytes
    optimizer = trainable * optim_bytes
    master = trainable * master_bytes if weight_bytes < 4 else 0
    return (weights + grads + optimizer + master) / 1e9

setups = {
    "Full fine-tune fp32 + AdamW": dict(weight_bytes=4, trainable_fraction=1.0, grad_bytes=4),
    "Full fine-tune bf16 mixed precision": dict(weight_bytes=2, trainable_fraction=1.0),
    "LoRA on bf16 base (0.5% trainable)": dict(weight_bytes=2, trainable_fraction=0.005),
    "QLoRA on 4-bit base (0.5% trainable)": dict(weight_bytes=0.5, trainable_fraction=0.005),
}

if __name__ == "__main__":
    for name, cfg in setups.items():
        print(f"{name:40s} {training_memory_gb(7, **cfg):6.1f} GB")

# Full fine-tune fp32 + AdamW               112.0 GB
# Full fine-tune bf16 mixed precision       112.0 GB
# LoRA on bf16 base (0.5% trainable)         14.5 GB
# QLoRA on 4-bit base (0.5% trainable)        4.0 GB
```

### 7.2 The same stack with Transformers and PEFT

Here is how that stack looks in real code. It needs a CUDA GPU and the bitsandbytes package and it downloads model weights so run it on a GPU machine. The model name is only an example and any causal language model works.

```python
import torch
from transformers import AutoModelForCausalLM, BitsAndBytesConfig, TrainingArguments
from peft import LoraConfig, get_peft_model, prepare_model_for_kbit_training

bnb_config = BitsAndBytesConfig(
    load_in_4bit=True,
    bnb_4bit_quant_type="nf4",
    bnb_4bit_use_double_quant=True,
    bnb_4bit_compute_dtype=torch.bfloat16,
)

model = AutoModelForCausalLM.from_pretrained(
    "Qwen/Qwen2.5-7B",
    quantization_config=bnb_config,
    device_map="auto",
)
model = prepare_model_for_kbit_training(model, use_gradient_checkpointing=True)

lora_config = LoraConfig(
    r=16,
    lora_alpha=32,
    lora_dropout=0.05,
    target_modules=["q_proj", "k_proj", "v_proj", "o_proj"],
    task_type="CAUSAL_LM",
)
model = get_peft_model(model, lora_config)
model.print_trainable_parameters()

args = TrainingArguments(
    output_dir="out",
    per_device_train_batch_size=2,
    gradient_accumulation_steps=8,
    bf16=True,
    gradient_checkpointing=True,
    optim="paged_adamw_8bit",
)

torch.cuda.reset_peak_memory_stats()
# ... build a Trainer with args and run trainer.train() ...
print(f"peak memory: {torch.cuda.max_memory_allocated() / 1e9:.1f} GB")
```

### 7.3 Code explanation

- training_memory_gb counts bytes per parameter for each part of the bill and multiplies by the parameter count.
- Full fine-tuning in fp32 and in bf16 mixed precision both come to about 16 bytes per parameter because mixed precision keeps an fp32 master copy. Mixed precision saves activation memory and time rather than static memory.
- LoRA removes gradients and optimizer states for 99.5% of the parameters which is why it drops the bill from 112 GB to about 15 GB.
- QLoRA then shrinks the frozen weights to 4-bit which brings the total to about 4 GB plus activations and a little extra for quantization constants.
- In the real code BitsAndBytesConfig loads NF4 weights with double quantization prepare_model_for_kbit_training enables checkpointing and get_peft_model attaches LoRA adapters.
- torch.cuda.max_memory_allocated reports the true peak which is the number that decides whether a run fits.

### 7.4 Best coding practices

- Do the arithmetic first then confirm it with torch.cuda.max_memory_allocated on a few real steps.
- Add techniques one at a time and measure peak memory and step time after each one.
- Lower the micro batch size and raise gradient accumulation steps to keep the same effective batch size with less activation memory.
- Keep compute in bf16 on GPUs that support it (A100 H100 L4 RTX 30 and 40 series) because it is more stable than fp16.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers PEFT and Accelerate which expose quantized loading LoRA mixed precision and checkpointing through simple flags.
- bitsandbytes which provides 4-bit and 8-bit quantization plus 8-bit and paged optimizers.
- DeepSpeed and PyTorch FSDP which shard model state across GPUs when one GPU is not enough.
- Unsloth and TRL which wrap these techniques into ready made fine-tuning recipes.

### 8.2 Frameworks

Fine-tuning frameworks such as Hugging Face TRL Axolotl torchtune and Unsloth bundle these techniques behind one configuration file. You switch on 4-bit loading LoRA bf16 and gradient checkpointing with a few settings instead of writing the plumbing yourself.

### 8.3 Tools

nvidia-smi shows live GPU memory from the command line. Inside Python torch.cuda.max_memory_allocated and torch.cuda.memory_summary show what PyTorch itself allocated and the PyTorch memory snapshot tool records a timeline of every allocation when you need to find a spike.

### 8.4 When to use each

Use LoRA when the bf16 weights fit but full fine-tuning does not. Add 4-bit quantization when even the bf16 weights do not fit comfortably. Add gradient checkpointing when long sequences or larger batches run out of memory. Reach for sharding with DeepSpeed or FSDP only when a single GPU is still too small.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Combining techniques makes fine-tuning 7B to 70B models feasible on a single GPU.
- Each technique targets a different part of the memory bill so they complement each other well.
- Lower memory means cheaper hardware and the ability to try more experiments per rupee spent.

### 9.2 Drawbacks

- Gradient checkpointing usually slows each training step by roughly 20 to 30 percent because of the recomputation.
- 4-bit quantization adds dequantization work to every forward pass and can cost a little quality compared to bf16 LoRA.
- Combining many techniques adds configuration complexity and more ways for a setting to be silently ignored.

### 9.3 Trade-offs

Every technique trades something for memory. Quantization trades a little precision. LoRA trades some flexibility because only the adapters learn. Checkpointing trades compute time. The right stack is the smallest one that fits your hardware because every extra technique costs speed or quality.

### 9.4 Common mistakes

- Applying every technique by default even when the model already fits and paying the speed cost for nothing.
- Forgetting that activations grow with sequence length and testing only with short samples.
- Enabling gradient checkpointing while the model still has use_cache=True which wastes memory and triggers warnings.
- Using fp16 instead of bf16 on GPUs that support bf16 and then fighting loss overflow.

---

## 10. Best Practices

### 10.1 Industry standards

A common practice is to start with the techniques that save the most memory for the least cost. LoRA comes first because it removes most of the optimizer and gradient memory. 4-bit quantization comes next for large models. Checkpointing and paged optimizers are added only when the measured peak still does not fit.

### 10.2 Optimization techniques

Measure peak memory after each change on a few real training steps. Keep a change only if it is needed to fit or if its speed cost is acceptable.

### 10.3 Performance recommendations

Use the largest micro batch that fits once your stack is set because GPU throughput improves with bigger batches. Memory efficient attention kernels such as FlashAttention or PyTorch scaled_dot_product_attention also cut activation memory for long sequences without slowing training.

---

## 11. Real Company Usage

### 11.1 QLoRA research

The QLoRA paper by Tim Dettmers and colleagues at the University of Washington (2023) introduced NF4 double quantization and paged optimizers and showed a 65B model fine-tuned on a single 48 GB GPU. It is the reason QLoRA is now a standard option in Hugging Face tooling.

### 11.2 Hugging Face

Hugging Face integrates bitsandbytes quantization PEFT LoRA adapters and gradient checkpointing directly into Transformers and Accelerate so these techniques are available through configuration flags.

### 11.3 Microsoft

Microsoft's open source DeepSpeed library introduced ZeRO which shards optimizer states gradients and weights across GPUs and can offload them to CPU memory. LoRA itself also came from a Microsoft research paper in 2021.

### 11.4 Meta

Meta's PyTorch team ships FSDP for sharded training and the torchtune library with published single GPU LoRA and QLoRA recipes for fine-tuning Llama models.

### 11.5 NVIDIA

NVIDIA researchers published the original mixed precision training method in 2018 and NVIDIA GPUs from the A100 onward support bf16 natively which is why bf16 mixed precision is the default today.

### 11.6 Open source fine-tuning tools

Tools such as Unsloth and Axolotl package QLoRA checkpointing and memory efficient kernels into recipes that let individual developers fine-tune 7B to 14B models on a single consumer GPU.

### 11.7 Production architecture

A typical production pipeline stores the full memory stack with each run: quantization settings LoRA rank and target modules precision checkpointing optimizer micro batch size and the measured peak memory. Reproducing a good run later depends on all of these.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small command line tool that takes a model size in billions and your GPU memory in GB and tells you which stack fits: full fine-tuning LoRA in bf16 or QLoRA. Then confirm one of its answers on a real GPU.

### 12.2 Step-by-step implementation

1. Extend training_memory_gb with an activation estimate based on batch size sequence length hidden size and number of layers.
2. Add an option that divides activation memory by the number of layers to model gradient checkpointing.
3. Print every setup for a 1B 7B and 13B model against a 16 GB and a 24 GB GPU and mark which ones fit.
4. Run the Transformers and PEFT example on a small model in Colab and compare torch.cuda.max_memory_allocated with your estimate.

### 12.3 Production-ready approach

A production-ready approach estimates first measures on a few steps adds techniques only as needed and saves the final configuration together with its measured peak memory so the next run starts from a known good setup.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a setting that is silently ignored. For example gradient checkpointing is enabled in TrainingArguments but the model still has use_cache=True or the input embeddings do not require gradients so checkpointing has nothing to work with. prepare_model_for_kbit_training handles both for quantized models.

### 13.2 Debugging techniques

When a job runs out of memory read the traceback to see whether it failed during loading the forward pass the backward pass or the optimizer step. Each points at a different part of the bill. Then halve the micro batch size and check whether the error moves.

### 13.3 Monitoring

Monitor GPU memory throughout training not just at the start. Peak usage often appears at the first optimizer step when optimizer states are created or when an unusually long sample arrives.

### 13.4 Logging

Log the full set of memory settings and the measured peak memory for every training run so a failed run can be compared with a good one.

### 13.5 Security

Load quantized and adapter weights only from sources you trust. Older pickle based checkpoint files can run code when loaded so prefer safetensors files which Transformers and PEFT use by default.

### 13.6 Cost optimization

Fitting a 7B fine-tune on one 24 GB GPU instead of four 80 GB GPUs cuts the hourly cloud bill by a large factor. Even after the checkpointing slowdown the total cost of the run is usually far lower.

---

## 14. Summary

### 14.1 Key takeaways

- Training memory is weights plus gradients plus optimizer states plus activations.
- Full fine-tuning with AdamW needs about 16 bytes per parameter before activations so a 7B model needs about 112 GB.
- LoRA removes most gradient and optimizer memory. 4-bit quantization shrinks the frozen weights. Checkpointing shrinks activations.
- Combining these lets 7B to 70B models be fine-tuned on a single GPU.

### 14.2 Important points to remember

- Do the memory arithmetic before you rent hardware.
- Add techniques one at a time and measure peak memory after each.
- Every technique costs some speed or quality so use the smallest stack that fits.
- The next lesson covers training large models on limited GPUs and applies this stack in practice.

### 14.3 Quick revision

Training memory has four parts: weights gradients optimizer states and activations. LoRA cuts gradients and optimizer states. Quantization cuts weights. Gradient checkpointing and mixed precision cut activations. Paged and 8-bit optimizers handle the rest. The next lesson covers training large models on limited GPUs and applies these techniques together in practice.

