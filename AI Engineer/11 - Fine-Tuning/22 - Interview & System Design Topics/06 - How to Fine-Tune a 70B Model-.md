# How to Fine-Tune a 70B Model

*AI Engineer › Fine-Tuning › Interview & System Design Topics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/how-to-fine-tune-a-70b-model

The previous lesson showed how to estimate GPU memory for a fine-tuning job. This lesson applies that method to the classic system design question: how would you fine-tune a 70B model? There is no single answer. There are four realistic plans and the right one depends on your GPUs and data size and quality needs.

![A 70B parameter model far too large for one GPU made feasible by combining quantization LoRA and distributed techniques together](../images/how-to-fine-tune-a-70b-model/1785876077065-686723114.png)

*This is exactly the challenge this lesson works through: making a 70 billion parameter model fine-tunable by combining quantization LoRA and distributed training techniques together.*

---

## 1. Introduction

### 1.1 What is it?

Fine-tuning a 70B model means adapting a model such as Llama 3.1 70B or Qwen 2.5 72B to your data. At this size the bf16 weights alone take about 141 GB and full fine-tuning state is over 1 TB. So the work is mostly planning. You choose between QLoRA on one large GPU or QLoRA sharded with FSDP over several smaller GPUs or LoRA sharded over a node of 80 GB GPUs or full fine-tuning across many nodes. Then you make the run reliable.

### 1.2 Why does it exist?

70B class open models are often much stronger than 7B or 8B models on reasoning and instruction following and domain tasks. Teams fine-tune them when a smaller model is not good enough and a closed API is ruled out by privacy or cost or control. The combined techniques from this course are what make that affordable.

### 1.3 Why should you learn it?

Interviewers use this question to see whether you can connect memory math and quantization and LoRA and sharding and checkpointing into one plan with numbers. In real work the same reasoning decides whether a project needs one rented H100 for a day or a multi-node cluster for a week.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Moving a large almirah into a third floor flat in old Mumbai needs several tricks at once. You remove the doors to make it lighter and tilt it through the frame and use more people on the staircase. No single trick is enough. A 70B model is the almirah. QLoRA removes the doors and gradient checkpointing tilts it and extra GPUs are the extra people.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A healthcare company in Chennai must keep patient data on its own cloud account. Its 8B model makes too many clinical reasoning mistakes. It wants to fine-tune a 70B model on about twenty million tokens of de-identified notes. The budget allows either one 80 GB H100 for a few days or one 8 GPU node for a few hours. The team needs a plan with memory and time and cost before asking for approval.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> QLoRA and gradient checkpointing and FSDP and ZeRO were all covered in earlier modules and the previous lesson gave the memory formulas. This lesson shows how they combine into concrete plans for one of the hardest fine-tuning scenarios.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| 70B model | A model with about 70 billion parameters such as Llama 3.1 70B with 80 layers and hidden size 8192 |
| FSDP | Fully Sharded Data Parallel: each GPU stores a slice of weights and gradients and optimizer states and gathers full layers only when needed |
| ZeRO-3 | DeepSpeed's equivalent of full sharding |
| FSDP + QLoRA | Sharding 4-bit quantized weights across GPUs so that many small GPUs can hold a 70B model |
| CPU offload | Keeping some weights or optimizer states in CPU RAM to save GPU memory at the cost of speed |
| MFU | Model FLOPs utilisation: the share of the GPU's peak compute the training job actually uses |

### 3.2 Fundamental principles

A small model often needs only one trick to fit. A 70B model needs several at once. The order matters. First reduce what each parameter costs with LoRA or QLoRA. Then reduce activations with gradient checkpointing and FlashAttention. Then split whatever remains across GPUs with FSDP or ZeRO. Each step trades speed for memory so you stop as soon as the job fits.

| Plan | Hardware | Memory per GPU (estimate) | Main trade-off |
|---|---|---|---|
| QLoRA single GPU | 1 x 80 GB H100 or A100 | About 48 GB | Cheapest setup but slowest per token |
| FSDP + QLoRA | 4 x 24 GB consumer or L4 class GPUs | About 17 GB | Low cost hardware but more setup and slower interconnect |
| LoRA + FSDP | 8 x 80 GB in one node | About 27 GB | Fast and no quantization error but needs a full node |
| Full fine-tuning + ZeRO-3 | About 32 x 80 GB across 4 nodes | About 44 GB | Highest quality ceiling and highest cost and complexity |

![A small model often sufficing with a single technique like LoRA compared with a 70B model requiring combining multiple techniques together](../images/how-to-fine-tune-a-70b-model/1785876079232-650132220.png)

*This comparison is exactly why the largest models demand a more thoughtful combined approach than smaller ones typically need.*

### 3.3 Important components

- Parameter efficient method: LoRA or QLoRA so that only about 207 million adapter parameters need gradients and Adam states at rank 16.
- Activation savers: gradient checkpointing and FlashAttention and a modest micro batch with gradient accumulation.
- Sharding: FSDP or DeepSpeed ZeRO-3 when one GPU cannot hold the model state.
- Data pipeline: clean chat formatted data and sequence packing so expensive GPUs do not process padding.
- Checkpointing to disk: save adapters often because long runs on rented GPUs can be interrupted.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Prove the need: compare a fine-tuned 8B model and a prompted 70B model on your evaluation set first.
> - Estimate memory and time for each plan using the formulas from the previous lesson.
> - Pick the plan that fits your GPUs with 10 percent headroom and the lowest total cost.
> - Prepare data in the model's chat template and pack sequences and hold out an evaluation split.
> - Run a smoke test of 20 steps with the longest sequences and record peak memory and tokens per second.
> - Train with frequent adapter checkpoints and evaluation every few hundred steps.
> - Evaluate the final adapter and merge it into a bf16 base if needed and evaluate again.

### 4.2 Internal processing

With FSDP every GPU holds only its shard of each layer. Before a layer runs FSDP gathers the full layer from all GPUs and runs it and then frees the gathered copy. Gradients for trainable parameters are reduced and scattered back to their owners. With QLoRA the shards are 4-bit tensors. For FSDP to split them the 4-bit data must be stored in the same dtype as the other parameters. That is why the bnb_4bit_quant_storage setting exists. Gradient checkpointing keeps only each layer's input and recomputes the rest during backward. It costs about one extra forward pass.

![Available hardware assessed against the 70B model QLoRA applied to shrink memory distributed training or checkpointing added if needed fine-tuning proceeding](../images/how-to-fine-tune-a-70b-model/1785876080964-403292231.png)

*This flow is exactly the practical step-by-step decision process for making a 70B model fine-tuning project actually work.*

### 4.3 Data flow

A common interview framing asks you to walk through fine-tuning a 70B model and justify the techniques you combine. Data flows from tokenized and packed batches through the sharded 4-bit or 16-bit base and the LoRA adapters. Only adapter gradients are reduced across GPUs. A short answer you can give:

> 💡 **Sample interview answer**
> 
> First I check that 70B is really needed by comparing against a fine-tuned 8B. Full fine-tuning needs about 16 bytes per parameter which is over 1.1 TB so I would only do it on a multi-node cluster. On one 80 GB GPU I use QLoRA: NF4 base at about 40 GB plus rank 16 adapters plus checkpointed activations comes to roughly 48 GB. With a full 8 GPU node I prefer LoRA in bf16 sharded with FSDP because it is faster and avoids quantization error. With only 24 GB cards I shard QLoRA with FSDP across four of them. I always run a smoke test and checkpoint adapters often.

![Common interview framing asking to walk through fine-tuning a 70B model and what techniques you would combine and why](../images/how-to-fine-tune-a-70b-model/1785876082654-970612314.png)

*This is exactly the kind of question this lesson prepares a clear well-reasoned practical answer for.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The system has a data stage that tokenizes and packs and versions the dataset. A training stage runs Accelerate or torchrun with FSDP or DeepSpeed and the PEFT model. A checkpoint store on object storage holds adapters and optimizer state. An evaluation stage compares the new adapter with the base model and the previous version. A small orchestration script restarts the job from the last checkpoint if a node fails.

![A 70B model fine-tuning project combining QLoRA gradient checkpointing and possibly multi-GPU memory and compute brought within reach](../images/how-to-fine-tune-a-70b-model/1785876084190-708802720.png)

*This end-to-end view is exactly how the individual techniques covered throughout this course combine to make an ambitious fine-tuning project actually achievable.*

### 5.2 Component interaction

- How Much GPU is Needed in the previous lesson provides the memory formulas used here.
- FSDP and DeepSpeed and ZeRO-3 from the Distributed Training module provide the sharding.
- LoRA vs QLoRA and Why QLoRA Uses NF4 earlier in this module explain the per parameter savings.
- Gradient Checkpointing and Flash Attention from the Training Infrastructure module cut activations.
- The next lesson covers how to reduce hallucinations which is often the reason a team moves to a 70B model at all.

### 5.3 Scalability considerations

Within one node GPUs talk over NVLink which is fast. Across nodes they use InfiniBand or Ethernet which is much slower. LoRA keeps cross GPU traffic small because only adapter gradients are reduced. FSDP still gathers weights every step though. So a single 8 GPU node is far easier than several nodes. In 2024 Answer.AI showed FSDP + QLoRA training a 70B model on two 24 GB gaming GPUs by also offloading to CPU RAM. That works but is slow.

### 5.4 Where it fits in production

Most teams fine-tune 70B models with LoRA or QLoRA and keep full fine-tuning for model labs. For serving they either merge the adapter and quantize the merged model with AWQ or GPTQ or FP8 for a high throughput server. Or they keep the base model shared and load adapters per customer. Serving a 70B model in bf16 still needs about 141 GB for weights plus KV cache so two 80 GB GPUs or a quantized model on one GPU is typical.

---

## 6. Examples

### 6.1 Beginner example

One rented H100 with 80 GB. QLoRA with NF4 and rank 16 on all linear layers and sequence length 2048 and micro batch 1 and gradient accumulation 16 with checkpointing on. The estimate in section 7 is about 48 GB so it fits. Twenty million tokens take about 12 hours at the assumed efficiency.

### 6.2 Intermediate example

Four 24 GB GPUs in one workstation. A single card cannot hold even the 4-bit model. FSDP + QLoRA shards the 4-bit weights and needs about 17 GB per GPU at sequence length 2048. Two such cards would need about 28 GB each which does not fit without CPU offload.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The Chennai team compares plans. QLoRA on one H100 takes about 12 GPU hours. LoRA in bf16 on an 8 GPU node takes about 1 hour or 8 GPU hours and avoids quantization error. Because the node is available they choose LoRA + FSDP. A smoke test peaks near 30 GB per GPU. They train for two epochs with adapters saved every 200 steps. The tuned 70B beats the tuned 8B on their clinical evaluation set before it is approved for a pilot.

---

## 7. Code Implementation

### 7.1 Complete implementation

This planner uses the shape of Llama 3.1 70B. It computes memory per GPU for each plan with full sharding and adds two gathered layers for FSDP and checkpointed activations at sequence length 2048. It also estimates training time from FLOPs. The time model assumes 6 times parameters FLOPs per token for LoRA and QLoRA with checkpointing and 8 times for full fine-tuning. It assumes an H100 peak of 989 TFLOPS in bf16 at 30 percent utilisation or 20 percent for QLoRA. All numbers are planning estimates.

```python
GB = 1e9
LLAMA_70B = dict(params=70.6e9, layers=80, hidden=8192, intermediate=28672, kv_dim=1024, vocab=128256)
BYTES_PER_BASE_PARAM = {"full": 16.0, "lora": 2.0, "qlora": 0.516}


def lora_params(cfg, r=16):
    per_layer = (2 * cfg["hidden"]) * 2 + (cfg["hidden"] + cfg["kv_dim"]) * 2 + (cfg["hidden"] + cfg["intermediate"]) * 3
    return r * per_layer * cfg["layers"]


def model_states_gb(cfg, method):
    if method == "full":
        return cfg["params"] * 16 / GB
    embed_and_head = 2 * cfg["vocab"] * cfg["hidden"]
    linear = cfg["params"] - embed_and_head
    base = linear * BYTES_PER_BASE_PARAM[method] + embed_and_head * 2
    return (base + lora_params(cfg) * 16) / GB


def activations_gb(cfg, seq_len, micro_batch):
    tokens = seq_len * micro_batch
    stored = 2 * tokens * cfg["hidden"] * cfg["layers"] + 34 * tokens * cfg["hidden"]
    logits = tokens * cfg["vocab"] * 4
    return (stored + logits) / GB


def per_gpu_gb(cfg, method, n_gpus, seq_len=2048, micro_batch=1):
    sharded = model_states_gb(cfg, method) / n_gpus
    weight_bytes = 2.0 if method == "full" else BYTES_PER_BASE_PARAM[method]
    gathered_layers = 0 if n_gpus == 1 else 2 * cfg["params"] / cfg["layers"] * weight_bytes / GB
    return sharded + gathered_layers + activations_gb(cfg, seq_len, micro_batch) + 1.0


def training_hours(cfg, method, n_gpus, tokens, peak_tflops=989, mfu=None):
    flops_per_token = (8 if method == "full" else 6) * cfg["params"]
    mfu = mfu or (0.2 if method == "qlora" else 0.3)
    return flops_per_token * tokens / (n_gpus * peak_tflops * 1e12 * mfu) / 3600


plans = [("qlora", 1, 80), ("qlora", 2, 24), ("qlora", 4, 24), ("lora", 8, 80), ("full", 16, 80), ("full", 32, 80)]
print(f"LoRA r=16 trainable params: {lora_params(LLAMA_70B) / 1e6:.0f}M")
for method, n, gpu_gb in plans:
    need = per_gpu_gb(LLAMA_70B, method, n)
    verdict = "fits" if need <= 0.9 * gpu_gb else "does not fit"
    print(f"{method:5s} on {n:2d} x {gpu_gb} GB: {need:5.1f} GB per GPU -> {verdict}")

tokens = 20_000_000
for method, n in [("qlora", 1), ("lora", 8), ("full", 32)]:
    print(f"{method:5s} on {n:2d} x H100, 20M tokens: about {training_hours(LLAMA_70B, method, n, tokens):.1f} hours")
```

Running it prints:

```text
LoRA r=16 trainable params: 207M
qlora on  1 x 80 GB:  48.2 GB per GPU -> fits
qlora on  2 x 24 GB:  27.6 GB per GPU -> does not fit
qlora on  4 x 24 GB:  16.9 GB per GPU -> fits
lora  on  8 x 80 GB:  26.9 GB per GPU -> fits
full  on 16 x 80 GB:  79.4 GB per GPU -> does not fit
full  on 32 x 80 GB:  44.1 GB per GPU -> fits
qlora on  1 x H100, 20M tokens: about 11.9 hours
lora  on  8 x H100, 20M tokens: about 1.0 hours
full  on 32 x H100, 20M tokens: about 0.3 hours
```

For FSDP + QLoRA the quantized weights must be stored in the same dtype as the rest of the model so that FSDP can shard them:

```python
import torch
from transformers import BitsAndBytesConfig

bnb_config = BitsAndBytesConfig(
    load_in_4bit=True,
    bnb_4bit_quant_type="nf4",
    bnb_4bit_use_double_quant=True,
    bnb_4bit_compute_dtype=torch.bfloat16,
    bnb_4bit_quant_storage=torch.bfloat16,
)
print(bnb_config.bnb_4bit_quant_storage)
```

This prints torch.bfloat16. Load the model with this config and dtype=torch.bfloat16 and launch training with accelerate launch and an FSDP config.

### 7.2 Code explanation

- model_states_gb counts base weights at 16 or 2 or 0.516 bytes per parameter and 16 bytes per adapter parameter. It keeps embeddings and the output head in 16-bit.
- per_gpu_gb divides model state across GPUs as FSDP full sharding does. It adds two gathered layers for the current and prefetched layer and checkpointed activations and 1 GB overhead.
- QLoRA on two 24 GB cards comes to about 28 GB per GPU so it needs CPU offload. Four cards fit at about 17 GB.
- Full fine-tuning does not fit on 16 x 80 GB but fits on 32 which is four 8 GPU nodes.
- Total GPU hours are similar across plans: about 12 for QLoRA and 8 for LoRA and 10 for full. Wall clock time and setup complexity differ a lot.

### 7.3 Best coding practices

- Start from a known working recipe such as the PEFT or TRL FSDP + QLoRA examples rather than writing the distributed setup yourself.
- Pin library versions because FSDP and bitsandbytes and PEFT interactions change between releases.
- Save adapters and optimizer state to object storage regularly so a lost node costs minutes and not hours.
- Run the smoke test with your longest sequences and the exact launch command you will use for the real run.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Transformers and PEFT and bitsandbytes: the model and LoRA adapters and NF4 quantization.
- Accelerate: launches FSDP or DeepSpeed from a config file.
- TRL: SFTTrainer handles chat templates and packing and PEFT configs.
- DeepSpeed: ZeRO-3 sharding and CPU or NVMe offload for full fine-tuning.

### 8.2 Frameworks

Axolotl and LLaMA-Factory ship ready configs for 70B LoRA and QLoRA with FSDP or DeepSpeed. Unsloth focuses on fast single GPU QLoRA. torchtune from the PyTorch team has recipes for distributed LoRA and QLoRA on Llama 70B models.

### 8.3 Tools

Use nvidia-smi and torch.cuda.max_memory_allocated for memory. Use Weights and Biases or MLflow for loss and throughput. Use the PyTorch profiler to find whether time goes to compute or to communication.

### 8.4 When to use each

Use single GPU QLoRA for small datasets and tight budgets. Use FSDP + QLoRA when you only have consumer or 24 GB class GPUs. Use LoRA + FSDP on an 8 GPU node for speed and the cleanest results. Use full fine-tuning only when parameter efficient methods have clearly hit a quality ceiling and you have a cluster.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Brings 70B class quality to private data on your own infrastructure.
- Parameter efficient plans need only one GPU or one node instead of a cluster.
- Adapters are small files of a few hundred MB so many versions are cheap to store and serve.

### 9.2 Drawbacks

- Training is slow: a single GPU QLoRA run can take half a day for twenty million tokens.
- Distributed setups add failure modes such as hangs and communication errors and version mismatches.
- Serving a 70B model is expensive so the inference bill often outweighs the training bill.

### 9.3 Trade-offs

Fewer GPUs means more memory savers and slower training. More GPUs means faster training but more communication and orchestration. Choose the plan with the lowest total cost that meets your deadline and quality bar.

### 9.4 Common mistakes

- Fine-tuning a 70B model before checking whether a tuned 8B model or a prompted 70B model is good enough.
- Forgetting bnb_4bit_quant_storage when combining QLoRA with FSDP.
- Using a different chat template in training than in serving.
- Not saving adapters often and losing hours of progress when a spot instance is reclaimed.

---

## 10. Best Practices

### 10.1 Industry standards

The common pattern is LoRA or QLoRA on all linear layers at rank 16 to 64 with bf16 compute and gradient checkpointing and packed sequences. It uses FSDP or ZeRO-3 when more than one GPU is involved and evaluates every few hundred steps.

### 10.2 Optimization techniques

Pack sequences to avoid padding and use FlashAttention. Raise micro batch until memory is about 85 percent used. Prefer one large node over several small ones to avoid slow cross node traffic.

### 10.3 Performance recommendations

Measure tokens per second in the smoke test and compute expected hours before the full run. If real throughput is far below the estimate check for padding or CPU offload or a slow data loader.

---

## 11. Real Company Usage

### 11.1 Meta

Meta's Llama cookbook documents multi-GPU PEFT fine-tuning with FSDP for its larger Llama models.

### 11.2 Answer.AI

Answer.AI released FSDP + QLoRA in 2024 and showed a 70B model trained on two 24 GB gaming GPUs.

### 11.3 Hugging Face

Hugging Face's PEFT documentation includes guides for FSDP + QLoRA and DeepSpeed + QLoRA fine-tuning of 70B Llama models on multiple GPUs.

### 11.4 PyTorch

The torchtune library from the PyTorch team published LoRA and QLoRA recipes for Llama 70B models on multi-GPU machines.

### 11.5 Amazon

AWS and Hugging Face have published SageMaker examples that fine-tune Llama 70B class models with QLoRA and FSDP on multi-GPU instances.

### 11.6 Microsoft

Microsoft's DeepSpeed library provides ZeRO-3 sharding and CPU and NVMe offload which are the usual tools for full fine-tuning at 70B scale.

### 11.7 Production architecture

A typical production setup is versioned data in object storage and a training job on one 8 GPU node with FSDP and LoRA. Adapters are checkpointed to object storage. An evaluation gate compares against the base model and the previous version. Deployment merges or serves the adapter on a quantized 70B server.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Extend the planner from section 7 into a 70B planning report that compares memory and time and cost for every plan.

### 12.2 Step-by-step implementation

1. Add an hourly price for each GPU type you can rent and print total cost per plan.
2. Add sequence lengths of 4096 and 8192 and show which plans stop fitting.
3. Add a CPU offload option that moves adapter optimizer states off the GPU and recompute the two 24 GB GPU case.
4. Print a recommendation that picks the lowest cost plan meeting a deadline you pass in.
5. If you have access to a GPU run a QLoRA smoke test on an 8B model and compare its peak memory with the same formulas.

### 12.3 Production-ready approach

A production version stores the plan with the run. It launches the chosen recipe with pinned versions and runs the smoke test automatically. It also restarts from the last adapter checkpoint after a failure.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Frequent bugs include FSDP errors about mixed dtypes when quant storage is not set and NCCL timeouts when one rank is slower or stuck. Another is out of memory at the first checkpoint save because the full state dict is gathered on one GPU. Save sharded state or adapters only.

### 13.2 Debugging techniques

Reproduce problems with the same launch command on a small model first. Turn on NCCL debug logs for hangs. Check that every rank sees the same number of batches. Print peak memory per rank because one rank often runs higher than the others.

### 13.3 Monitoring

Track loss and evaluation loss and tokens per second and peak memory per GPU and GPU utilisation. A sudden drop in utilisation usually points to data loading or communication problems.

### 13.4 Logging

Log the plan and library versions and launch config and data version and LoRA settings and checkpoint locations for every run.

### 13.5 Security

Training data for 70B projects is often sensitive. Keep it inside your own cloud account and encrypt checkpoints. Make sure base model licence terms such as the Llama licence allow your use case.

### 13.6 Cost optimization

Compare plans by total GPU hours times price and not by GPU count. Use spot instances only with frequent checkpoints. Stop early when evaluation stops improving because the last epoch on a 70B model is expensive.

---

## 14. Summary

### 14.1 Key takeaways

- Full fine-tuning of a 70B model needs over 1 TB of model state so it needs a multi-node cluster.
- QLoRA brings the model state to about 43 GB so one 80 GB GPU can train it.
- FSDP shards whatever remains across GPUs. FSDP + QLoRA makes 24 GB cards usable and LoRA + FSDP on one node is fast.
- Gradient checkpointing and packing and small micro batches with accumulation keep activations in check.

### 14.2 Important points to remember

- Prove that 70B is needed before paying for it.
- Estimate memory and time for each plan and smoke test before the full run.
- Save adapters often and evaluate again after merging.
- The next lesson covers how to reduce hallucinations.

### 14.3 Quick revision

Shrink per parameter cost with LoRA or QLoRA. Cut activations with checkpointing. Shard the rest with FSDP or ZeRO-3. One 80 GB GPU with QLoRA or one 8 GPU node with LoRA covers most real projects. The next lesson covers how to reduce hallucinations.

