# How Much GPU Is Needed

*AI Engineer › Fine-Tuning › Interview & System Design Topics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/how-much-gpu-is-needed

The previous lesson explained why QLoRA stores weights in NF4. This lesson turns bytes per parameter into a full answer to one of the most common practical questions: how much GPU memory does a fine-tuning job need? You will learn a back of the envelope method you can do in an interview and a script you can trust before renting hardware.

![Model size and chosen technique used to estimate memory needed for weights optimizer and activations making a right-sized GPU choice confidently](../images/how-much-gpu-is-needed/1785875896292-736769503.png)

*This is exactly what this lesson addresses: estimating GPU memory needs based on model size and technique so hardware choices can be made confidently rather than guessed at.*

---

## 1. Introduction

### 1.1 What is it?

GPU memory estimation means adding up everything that must sit in GPU memory during training. That is the model weights and the gradients and the optimizer states for trainable parameters and the activations saved for the backward pass and a little framework overhead. Each part has a simple formula in terms of parameter count and precision and batch size and sequence length.

### 1.2 Why does it exist?

GPUs are rented by the hour and come in fixed sizes such as 24 GB and 48 GB and 80 GB. Too small means an out of memory crash after the model has loaded. Too large means paying for memory you never use. A ten minute estimate tells you the method and GPU before you spend anything.

### 1.3 Why should you learn it?

How much GPU do you need to fine-tune a 7B or 8B model? is asked in almost every applied LLM interview. A good answer separates weights from optimizer states from activations and gives numbers for full fine-tuning and LoRA and QLoRA. It also names the knobs that change the result such as sequence length and gradient checkpointing.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Before a family books a car for a trip from Delhi to Jaipur they count people and suitcases and the cooler box. They do not just count people because the luggage decides whether a hatchback or an SUV is needed. Model weights are the people. Optimizer states and activations are the luggage that people usually forget.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A legal tech startup in Hyderabad wants to fine-tune Llama 3.1 8B on contracts with sequences of 8192 tokens. One engineer says a 24 GB GPU is enough because the model is 16 GB. Another says they need 160 GB for full fine-tuning. Both are guessing. The team needs a method that gives a number for each option they are considering.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> VRAM Management and Optimizer States and Gradient Checkpointing and Flash Attention were each covered in earlier modules. This lesson combines them into one estimation process you can apply to any model.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Weight memory | Parameters times bytes per parameter: 2 for bf16 and about 0.5 for 4-bit |
| Gradient memory | One gradient per trainable parameter usually in 16-bit or 32-bit |
| Optimizer memory | AdamW keeps two fp32 moments per trainable parameter which is 8 bytes |
| Master weights | An fp32 copy of trainable weights kept in mixed precision training |
| Activation memory | Intermediate values saved for the backward pass and growing with batch size times sequence length |
| Gradient checkpointing | Saving only layer inputs and recomputing the rest during backward to cut activation memory |
| Headroom | Spare memory kept free for fragmentation and spikes and usually about 10 percent |

### 3.2 Fundamental principles

Guessing from the model file size misses most of the memory. Full fine-tuning with mixed precision AdamW needs about 16 bytes per parameter before activations: 2 for bf16 weights and 2 for gradients and 4 for fp32 master weights and 8 for the two Adam moments. LoRA and QLoRA freeze the base so only the small adapter pays those 16 bytes. Activations are separate and scale with tokens per step not with the method.

| Method | Bytes per base parameter before activations | Llama 3.1 8B | Llama 3.1 70B |
|---|---|---|---|
| Full fine-tuning (AdamW mixed precision) | About 16 | About 128 GB | About 1130 GB |
| Full fine-tuning with 8-bit Adam | About 10 | About 80 GB | About 706 GB |
| LoRA (bf16 base) | About 2 plus adapter states | About 17 GB | About 145 GB |
| QLoRA (NF4 base) | About 0.5 to 0.7 plus adapter states | About 6 GB | About 43 GB |
| Inference in bf16 | 2 plus KV cache | About 16 GB | About 141 GB |

![Guessing as picking hardware without real calculation compared with estimating as calculating memory needs based on known factors](../images/how-much-gpu-is-needed/1785875898211-152534069.png)

*This comparison is exactly why a structured estimation process leads to much more reliable hardware planning than guesswork.*

### 3.3 Important components

- Weights: depend on parameter count and storage precision.
- Gradients and optimizer states and master weights: only for trainable parameters. They dominate full fine-tuning and are small for LoRA.
- Activations: about 34 times tokens times hidden size bytes per layer without checkpointing. With checkpointing only about 2 times tokens times hidden size bytes per layer are kept.
- Logits: tokens times vocabulary size times 4 bytes in fp32. This is large for models with 128 thousand token vocabularies and long sequences.
- Overhead: CUDA context and allocator fragmentation and temporary buffers. Budget about 1 GB plus headroom.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Write down parameter count and layers and hidden size and vocabulary from the model config.
> - Pick the method and compute weight memory and the 16 bytes per trainable parameter.
> - Pick sequence length and micro batch size and compute activations with or without checkpointing.
> - Add the logits and about 1 GB overhead.
> - Keep about 10 percent headroom and pick the smallest GPU that fits.
> - Run 20 real steps and compare peak memory with the estimate.

### 4.2 Internal processing

During the forward pass each layer keeps the tensors it needs for the backward pass: inputs to its linear layers and attention outputs and MLP activations. Memory peaks at the start of the backward pass when every layer's activations are alive at once. Gradient checkpointing keeps only each layer's input and recomputes the inside during backward. It costs about one extra forward pass of compute. FlashAttention avoids storing the full attention score matrix so activation memory grows linearly with sequence length instead of quadratically.

![Model size and technique identified weight optimizer and activation memory calculated summed with safety margin GPU chosen confidently](../images/how-much-gpu-is-needed/1785875899890-141182870.png)

*This flow is exactly the step-by-step estimation process that turns hardware planning from guesswork into a reliable calculation.*

### 4.3 Data flow

A common interview framing asks how you would estimate GPU needs for a 7B model and what factors change it. Walk through the parts in order and give numbers. A short answer you can give:

> 💡 **Sample interview answer**
> 
> For a 7B model full fine-tuning with AdamW needs about 16 bytes per parameter so about 112 GB before activations. That means multiple 80 GB GPUs with ZeRO or FSDP. LoRA keeps the base in bf16 at 14 GB and adds a few hundred MB for the adapter so it fits a 24 GB card at moderate sequence lengths. QLoRA brings the base down to about 4 to 5 GB. Then I add activations which depend on batch times sequence length and drop a lot with gradient checkpointing. I keep 10 percent headroom and confirm with a short profiling run.

![Common interview framing asking how you would estimate GPU needs for a 7B model and what factors actually affect memory requirements](../images/how-much-gpu-is-needed/1785875901663-535453384.png)

*This is exactly the kind of question this lesson prepares a clear methodical confident answer for.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a fine-tuning platform the estimator sits before job scheduling. It reads the model config and the requested method and sequence length and batch size. It computes the total memory and picks a GPU type and count. A short smoke test then measures real peak memory and either confirms the plan or reschedules the job on a larger GPU.

![A fine-tuning project's requirements with memory estimation applied across weights optimizer and activations appropriately sized hardware selected](../images/how-much-gpu-is-needed/1785875903254-172556103.png)

*This end-to-end view is exactly how this estimation process fits into planning a real fine-tuning project from the very start.*

### 5.2 Component interaction

- VRAM Management and Gradient Checkpointing and Flash Attention in the Training Infrastructure module explain the activation side.
- Optimizer States in the Optimizers module explains the 8 bytes per parameter for AdamW.
- ZeRO and FSDP in the Distributed Training module show how full fine-tuning memory is split across GPUs.
- The next lesson applies this method to fine-tuning a 70B model end to end.

### 5.3 Scalability considerations

Weight and optimizer memory grow with parameter count. Activation memory grows with micro batch size times sequence length times hidden size times layers. Doubling the sequence length doubles activations even with FlashAttention. When one GPU is not enough ZeRO-3 or FSDP shard weights and gradients and optimizer states across N GPUs so each holds about 1 over N of them. Activations are not sharded that way so the per GPU micro batch still matters.

### 5.4 Where it fits in production

The same method sizes serving. Inference needs the weights plus the KV cache. For Llama 3.1 8B the KV cache costs 2 times 32 layers times 8 key value heads times 128 dimensions times 2 bytes. That is about 128 KB per token. Serving 8 users with 8192 tokens each therefore needs about 8.6 GB of KV cache on top of 16 GB of bf16 weights. A 24 GB card is too tight and a 40 or 48 GB card fits.

---

## 6. Examples

### 6.1 Beginner example

Full fine-tuning of a 1B model: 16 bytes times 1 billion is 16 GB for weights and states. Add a few GB of activations at sequence length 2048 and you need about 20 GB so a 24 GB GPU works.

### 6.2 Intermediate example

Llama 3.1 8B with QLoRA at sequence length 2048 and batch 1 with checkpointing needs about 9 GB in the script below. At sequence length 8192 and batch 4 the same setup needs about 37 GB. The logits alone take about 17 GB there. The method did not change but the tokens per step did.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The Hyderabad team from section 2 runs the estimator. Full fine-tuning of 8B needs about 130 GB so it is ruled out on their budget. LoRA at 8192 tokens and batch 1 with checkpointing fits a 48 GB L40S. They choose that and use gradient accumulation of 16 to reach an effective batch of 16. A 20 step smoke test peaks within a few GB of the estimate.

---

## 7. Code Implementation

### 7.1 Complete implementation

This estimator uses the real shape of Llama 3.1 8B. It adds weights and optimizer states and activations and logits and 1 GB overhead. The activation formula is the standard approximation from Megatron research with FlashAttention so no attention score matrix is stored. Treat results as planning numbers that are good to a few GB and not exact.

```python
GB = 1e9

LLAMA_31_8B = dict(params=8.03e9, layers=32, hidden=4096, intermediate=14336, kv_dim=1024, vocab=128256)


def lora_params(cfg, r=16):
    per_layer = (2 * cfg["hidden"]) * 2 + (cfg["hidden"] + cfg["kv_dim"]) * 2 + (cfg["hidden"] + cfg["intermediate"]) * 3
    return r * per_layer * cfg["layers"]


def activations_gb(cfg, seq_len, batch, checkpointing):
    tokens = seq_len * batch
    per_layer = 34 * tokens * cfg["hidden"]
    if checkpointing:
        stored = 2 * tokens * cfg["hidden"] * cfg["layers"] + per_layer
    else:
        stored = per_layer * cfg["layers"]
    logits = tokens * cfg["vocab"] * 4
    return (stored + logits) / GB


def training_gb(cfg, method, seq_len=2048, batch=1, checkpointing=True, overhead_gb=1.0):
    embed_and_head = 2 * cfg["vocab"] * cfg["hidden"]
    if method == "full":
        weights_and_states = cfg["params"] * 16
    elif method == "lora":
        weights_and_states = cfg["params"] * 2 + lora_params(cfg) * 16
    elif method == "qlora":
        linear = cfg["params"] - embed_and_head
        weights_and_states = linear * 0.516 + embed_and_head * 2 + lora_params(cfg) * 16
    else:
        raise ValueError(method)
    return weights_and_states / GB + activations_gb(cfg, seq_len, batch, checkpointing) + overhead_gb


print(f"LoRA r=16 trainable params: {lora_params(LLAMA_31_8B) / 1e6:.1f}M")
for method in ("full", "lora", "qlora"):
    on = training_gb(LLAMA_31_8B, method, checkpointing=True)
    off = training_gb(LLAMA_31_8B, method, checkpointing=False)
    print(f"{method:5s} seq 2048 batch 1: {on:6.1f} GB with checkpointing, {off:6.1f} GB without")
print(f"qlora seq 8192 batch 4: {training_gb(LLAMA_31_8B, 'qlora', seq_len=8192, batch=4):.1f} GB with checkpointing")
```

Running it prints:

```text
LoRA r=16 trainable params: 41.9M
full  seq 2048 batch 1:  131.4 GB with checkpointing,  139.7 GB without
lora  seq 2048 batch 1:   19.6 GB with checkpointing,   27.9 GB without
qlora seq 2048 batch 1:    9.2 GB with checkpointing,   17.6 GB without
qlora seq 8192 batch 4: 37.3 GB with checkpointing
```

### 7.2 Code explanation

- lora_params counts adapter parameters for all seven linear layers in each block at rank 16.
- activations_gb uses about 34 bytes per token per hidden unit per layer without checkpointing. With checkpointing it keeps only layer inputs plus one layer being recomputed. It adds fp32 logits.
- training_gb uses 16 bytes per parameter for full fine-tuning and 2 or about 0.5 bytes per base parameter plus 16 per adapter parameter for LoRA and QLoRA.
- Full fine-tuning of 8B needs about 131 GB so it never fits one 80 GB GPU without sharding.
- Going from 2048 to 8192 tokens and batch 1 to 4 multiplies tokens per step by 16. That turns 9 GB into 37 GB.

### 7.3 Best coding practices

- Read the shape numbers from config.json instead of typing them by hand.
- Measure with torch.cuda.reset_peak_memory_stats and torch.cuda.max_memory_allocated after a few real steps.
- Raise sequence length or batch size only after the smoke test passes.
- Prefer gradient accumulation over a large micro batch when memory is tight.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Accelerate: the accelerate estimate-memory command sizes a Hub model for different dtypes before download.
- PyTorch: torch.cuda.max_memory_allocated and torch.cuda.memory_summary report real usage.
- DeepSpeed: includes helpers to estimate ZeRO-2 and ZeRO-3 memory per GPU for a given model.

### 8.2 Frameworks

Unsloth and Axolotl and LLaMA-Factory let you switch gradient checkpointing and sequence packing and 8-bit optimizers and LoRA or QLoRA from one config. Those are the main levers in the estimate.

### 8.3 Tools

nvidia-smi shows memory per process while a job runs. The PyTorch memory snapshot tool records allocations over time so you can see which tensors cause a spike.

### 8.4 When to use each

Use the formula during planning and interviews. Use accelerate estimate-memory for a quick weight size check. Use a short profiled run before every expensive job.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Avoids failed runs that crash only after the model has loaded.
- Shows which lever helps most: method or sequence length or batch size or checkpointing.
- Makes GPU cost comparisons concrete before you rent anything.

### 9.2 Drawbacks

- Activation formulas are approximations and differ across architectures and kernels.
- Allocator fragmentation and temporary buffers can add several GB that formulas miss.
- Mixture of experts models and long context tricks change the numbers and need their own checks.

### 9.3 Trade-offs

Memory savers cost speed. Checkpointing adds about one extra forward pass. QLoRA adds dequantization. Smaller micro batches lower GPU utilisation. Pick the cheapest set of savers that fits rather than turning on everything.

### 9.4 Common mistakes

- Estimating from the model file size and forgetting gradients and optimizer states.
- Forgetting the logits tensor which is large for big vocabularies and long sequences.
- Testing with short sequences and then training on long ones.
- Leaving no headroom so the job crashes on the one longest batch.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is to estimate and then run a short profiled smoke test with the longest real sequence length. Keep about 10 percent of GPU memory free.

### 10.2 Optimization techniques

Apply savers in order of cost: gradient checkpointing first and then smaller micro batch with gradient accumulation. Then 8-bit optimizers or LoRA. Then QLoRA. Then sharding across GPUs. Sequence packing improves throughput but does not lower peak memory per step.

### 10.3 Performance recommendations

Once the job fits raise the micro batch until GPU utilisation is high but memory stays under 90 percent. A job that fits with lots of spare memory is often leaving speed on the table.

---

## 11. Real Company Usage

### 11.1 Google

Google Cloud's Vertex AI Model Garden documents the accelerator types and counts its tuning recipes use for open models such as Gemma and Llama.

### 11.2 OpenAI

OpenAI's gpt-oss announcement gave concrete hardware sizes. The 120B model runs on a single 80 GB GPU and the 20B model fits in 16 GB of memory thanks to MXFP4 weights.

### 11.3 Meta

Meta's Llama model cards and cookbook give the model shapes and training precisions that these memory formulas need.

### 11.4 Microsoft

Microsoft's ZeRO paper introduced the 16 bytes per parameter breakdown for mixed precision Adam training that this lesson uses.

### 11.5 Amazon

AWS documentation lists GPU memory per SageMaker instance type such as A10G and A100 and H100 instances so teams can match an estimate to an instance.

### 11.6 Hugging Face

Hugging Face publishes a model memory estimator based on Accelerate and documents the memory cost of each training option in its performance guides.

### 11.7 Production architecture

A typical pipeline estimates memory from the config and picks a GPU type and runs a smoke test. It logs estimated versus measured peak memory so the estimator gets more accurate over time.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Turn the script from section 7 into a GPU planner that reads any Hugging Face config.json and prints a table of methods by GPU sizes.

### 12.2 Step-by-step implementation

1. Parse hidden_size and num_hidden_layers and intermediate_size and num_key_value_heads and head_dim and vocab_size from config.json.
2. Compute parameter count from the shapes instead of typing it.
3. Print full and LoRA and QLoRA estimates for sequence lengths of 2048 and 8192 with and without checkpointing.
4. Mark which of 24 and 48 and 80 GB GPUs each option fits with 10 percent headroom.
5. Add an inference row with weights plus KV cache for a chosen number of concurrent tokens.

### 12.3 Production-ready approach

A production version also runs a 20 step smoke test on the chosen GPU. It records measured peak memory next to the estimate and refuses to launch the full job if the measurement is above 90 percent of GPU memory.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A classic bug is an out of memory error late in an epoch. It happens when the longest example finally appears in a batch. Another is checkpointing silently not active because the model was not told to use it. A third is evaluation running with a larger batch than training and crashing.

### 13.2 Debugging techniques

Sort the dataset by length and run the longest batch first to find the true peak. Print torch.cuda.memory_summary after the first step. Compare it with the estimate part by part to see which part is larger than expected.

### 13.3 Monitoring

Log peak memory per step and tokens per second. A sudden drop in throughput often means the allocator is struggling near the limit.

### 13.4 Logging

Record estimated and measured peak memory and sequence length and micro batch and checkpointing and method for every run.

### 13.5 Security

Shared GPU machines can leave data from other jobs in memory. Use isolated instances or containers with cleaned GPUs for sensitive training data.

### 13.6 Cost optimization

Compare total cost and not hourly price. A larger GPU that fits a bigger batch can finish sooner and cost less overall than a small GPU that needs every memory saver.

---

## 14. Summary

### 14.1 Key takeaways

- Training memory is weights plus gradients and optimizer states plus activations plus overhead.
- Full fine-tuning with AdamW needs about 16 bytes per parameter before activations.
- LoRA needs about 2 bytes per base parameter and QLoRA about 0.5 to 0.7.
- Activations scale with batch times sequence length and gradient checkpointing cuts them sharply.

### 14.2 Important points to remember

- Do not forget logits for large vocabularies.
- Keep about 10 percent headroom.
- Confirm every estimate with a short profiled run on the longest sequences.
- The next lesson applies all of this to fine-tuning a 70B model.

### 14.3 Quick revision

Add weights and trainable states and activations and overhead. Full fine-tuning is about 16 bytes per parameter. LoRA is about 2 and QLoRA about 0.5 plus small adapters. Then add activations for your batch and sequence length. Keep headroom and verify with a real run. The next lesson covers how to fine-tune a 70B model.

