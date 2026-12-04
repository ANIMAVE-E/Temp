# LoRA vs QLoRA

*AI Engineer › Fine-Tuning › Interview & System Design Topics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/lora-vs-qlora

The previous module closed the advanced fine-tuning topics with mixture-of-experts fine-tuning and self-improvement loops. This final module turns what you have learned into interview and system design answers. It starts with the comparison interviewers ask most often: LoRA or QLoRA and how to defend the choice with real numbers.

![A fine-tuning decision point choosing between LoRA and QLoRA based on constraints selecting the right technique for available hardware](../images/lora-vs-qlora/1785875586336-947580759.png)

*This is exactly the decision this lesson addresses: choosing between LoRA and QLoRA based on the actual hardware constraints of a specific project.*

---

## 1. Introduction

### 1.1 What is it?

LoRA freezes the base model and trains two small matrices A and B for each target layer. Their product BA is a low rank update that is added to the frozen weight W. In plain LoRA the frozen base is loaded in 16-bit precision (bf16 or fp16). QLoRA keeps exactly the same adapters but stores the frozen base in 4-bit NF4. Whenever a layer runs it dequantizes its 4-bit blocks back to bf16 for the matrix multiply. Gradients flow through the frozen quantized weights but only the 16-bit adapters are updated.

### 1.2 Why does it exist?

In LoRA the frozen base model is by far the largest item in GPU memory. A 70B model in bf16 needs about 141 GB for its weights alone and no single GPU holds that. Storing the same weights in 4-bit cuts them to roughly 40 GB. The QLoRA paper by Dettmers and others (2023) used this idea to fine-tune a 65B model on one 48 GB GPU and reported quality matching 16-bit fine-tuning on its benchmarks. QLoRA exists so that large models can be adapted on hardware that LoRA alone cannot use.

### 1.3 Why should you learn it?

Interviewers use this question to check whether you know where GPU memory actually goes during fine-tuning. A strong answer names the parts of memory and gives rough numbers. It also states what QLoRA costs you: slower steps and a small mismatch when the adapter is merged back into a 16-bit base. The same reasoning drives real decisions about which GPU to rent and which model size to attempt.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> When a family shifts a flat from Pune to Bengaluru they can hire a big truck that carries the furniture as it is. Or they can pack everything flat into a small tempo. The tempo is cheaper and fits narrow lanes but packing and unpacking at both ends takes extra time. LoRA is the big truck that carries the base model in 16-bit. QLoRA packs the base model into 4-bit and unpacks each block every time it is used.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Pune fintech startup wants a support assistant fine-tuned on twenty thousand past tickets. Its cloud budget covers one 24 GB GPU. An 8B model with LoRA needs about 21 GB in the estimate from section 7 which fits but leaves little headroom. A 70B model needs about 149 GB with LoRA and about 47 GB with QLoRA so neither fits one 24 GB card. The team needs a quick and defensible way to decide which model and which method are possible before paying for GPU hours.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> LoRA and 4-bit NF4 quantization were taught separately in the LoRA and QLoRA module. In practice they are not separate choices. QLoRA is simply LoRA on top of a 4-bit base. This lesson puts the two side by side so you can choose between them from memory math instead of habit.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| LoRA | Low Rank Adaptation: freeze W and learn a rank r update BA so the layer computes Wx plus (alpha / r) times BAx |
| QLoRA | LoRA on top of a base model stored in 4-bit NF4 with double quantization and paged optimizers |
| NF4 | 4-bit NormalFloat data type whose 16 levels are placed to suit normally distributed weights |
| Double quantization | Quantizing the per-block scaling constants themselves which saves about 0.37 bits per parameter |
| Paged optimizers | Optimizer states that can spill to CPU RAM through unified memory when GPU memory spikes |
| Compute dtype | The precision used for the actual matrix multiply after dequantization and usually bf16 |
| Memory-speed trade-off | QLoRA saves memory on the frozen weights but spends extra compute dequantizing them on every step |

### 3.2 Fundamental principles

Training memory has four parts: the frozen base weights and the trainable adapter weights with their gradients and optimizer states plus the activations saved for the backward pass. LoRA and QLoRA differ only in the first part. That is why QLoRA saves a lot on big models and does nothing for activation memory.

| Part of memory | LoRA (16-bit base) | QLoRA (4-bit base) |
|---|---|---|
| Frozen base weights | 2 bytes per parameter | About 0.52 bytes per parameter for quantized linear layers |
| Adapter weights + gradients + Adam states | About 16 bytes per trainable parameter | Same as LoRA |
| Activations | Depend on batch size and sequence length and gradient checkpointing | Same as LoRA |
| Speed per step | Faster | Slower because blocks are dequantized before every matmul |
| Quality | The reference point | Very close to 16-bit LoRA in the QLoRA paper but check on your own eval set |

![LoRA using a full precision base model for faster training compared with QLoRA using a quantized base model for lower memory needs](../images/lora-vs-qlora/1785875588205-465175066.png)

*This comparison is exactly the core trade-off to understand when choosing between these two closely related techniques.*

### 3.3 Important components

- Base model precision: bf16 for LoRA and NF4 for QLoRA. This is the only real difference between the two.
- Adapter settings: rank r and alpha and target modules work the same way in both methods.
- Compute dtype: QLoRA dequantizes to this dtype for each matmul so bf16 on modern GPUs is the usual choice.
- GPU memory budget: the number that decides whether the 16-bit base fits at all.
- Merge path: a LoRA adapter merges exactly into its bf16 base while a QLoRA adapter was trained against 4-bit weights.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Write down the model size and the memory of the GPU you can rent.
> - Estimate LoRA memory: 2 bytes per base parameter plus about 16 bytes per trainable parameter plus activations.
> - If that fits with about 10 percent headroom use LoRA.
> - If not estimate QLoRA with about 0.52 bytes per quantized parameter and check again.
> - If QLoRA still does not fit shard across GPUs with FSDP or DeepSpeed or pick a smaller model.
> - Run a few real training steps and read the peak memory before starting the full run.

### 4.2 Internal processing

In LoRA each target layer computes Wx in bf16 and adds the adapter output scaled by alpha over r. In QLoRA W is stored as 4-bit codes in blocks of 64 values with one scale per block. On the forward pass bitsandbytes dequantizes those blocks to the compute dtype and runs the same matmul. On the backward pass it dequantizes again so that gradients can pass through W to earlier layers. W itself never receives a gradient. Only A and B do. This repeated dequantization is the extra work that makes QLoRA steps slower.

![Available GPU memory assessed checking for enough for full precision plus LoRA quantizing and using QLoRA if not fine-tuning proceeding within constraints](../images/lora-vs-qlora/1785875589855-22803366.png)

*This flow is exactly the practical decision process for choosing between LoRA and QLoRA on a real project.*

### 4.3 Data flow

A common interview framing is: when would you choose LoRA over QLoRA and what exactly is the trade-off? Data flows the same way through both methods. The difference is only the format in which the frozen weights sit in memory between steps. A short answer you can give in an interview:

> 💡 **Sample interview answer**
> 
> Both train the same low rank adapters. LoRA keeps the frozen base in bf16 at 2 bytes per parameter. QLoRA stores it in 4-bit NF4 at about half a byte per parameter and dequantizes on the fly. So QLoRA cuts base weight memory by about four times but each step is slower and activations are unchanged. I use LoRA when the 16-bit model fits with headroom because it is faster and merges cleanly. I use QLoRA when it does not fit. For example a 70B model on one 80 GB GPU.

![Common interview framing asking when you would choose LoRA over QLoRA and what the actual trade-off between them is](../images/lora-vs-qlora/1785875591434-17015989.png)

*This is exactly the kind of question this lesson prepares a clear confident answer for.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a fine-tuning platform the choice sits in the model loading step. The training script reads a config flag. With LoRA it loads the base in bf16. With QLoRA it passes a 4-bit quantization config to the loader. Everything after that is identical: the same PEFT adapter config and the same trainer and dataset and the same adapter file at the end.

![A fine-tuning project with a hardware budget choosing LoRA when memory allows and QLoRA when it doesn't loading base model at appropriate precision](../images/lora-vs-qlora/1785875593000-499866664.png)

*This end-to-end view is exactly how this decision fits into planning a real fine-tuning project's hardware requirements.*

### 5.2 Component interaction

- This builds on rank r and alpha and target modules and on 4-bit and NF4 and double quantization from the LoRA and QLoRA module.
- Training Large Models on Limited GPUs in that same module walks through gradient checkpointing and other memory savers that combine with either method.
- The next lesson covers SFT versus RLHF and compares two stages of the fine-tuning pipeline.
- Why QLoRA Uses NF4 later in this module explains the data type choice in depth.

### 5.3 Scalability considerations

As model size grows the base weights grow linearly while the adapters stay small. At rank 16 on all linear layers Llama 3.1 8B has about 42 million trainable parameters and Llama 3.1 70B has about 207 million. So the bigger the model the more QLoRA saves. Beyond one GPU QLoRA can be combined with FSDP to shard the 4-bit weights. Answer.AI showed this in 2024 by training a 70B model on two 24 GB gaming GPUs.

### 5.4 Where it fits in production

Production teams decide per run based on the hardware they have. For serving they either merge the adapter into a bf16 copy of the base or load the adapter on top of the base at runtime. A QLoRA adapter learned to correct a 4-bit base. Merging it into the original bf16 weights gives a model that is close to but not identical to the one you evaluated. So run the evaluation again after merging.

---

## 6. Examples

### 6.1 Beginner example

Fine-tuning Llama 3.1 8B on a 48 GB GPU. LoRA needs about 21 GB in our estimate so it fits easily. Choose LoRA because it trains faster and merges exactly. Changing USE_QLORA to False in the second code block in section 7 is all it takes.

### 6.2 Intermediate example

Fine-tuning Llama 3.1 70B on one 80 GB H100. LoRA would need about 149 GB which does not fit. QLoRA needs about 47 GB which fits with room for a longer sequence length. Choose QLoRA and accept slower steps.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team runs its weekly retraining with LoRA on an 8B model because it fits comfortably and finishes faster. When it tries a 70B model on the same 80 GB machine it switches only the loading config to QLoRA. It keeps the adapter settings and dataset unchanged so that the comparison between the two models stays fair.

---

## 7. Code Implementation

### 7.1 Complete implementation

The first script estimates training memory for both methods and picks one per GPU. It counts LoRA parameters for a Llama style model with adapters on all seven linear layers. It keeps the embedding and output layers in 16-bit because bitsandbytes quantizes only linear layers and skips the output head by default. Activations are a fixed 4 GB guess here and are the same for both methods.

```python
def lora_trainable_params(hidden, layers, intermediate, kv_dim, r):
    attention = (hidden + hidden) * 2 + (hidden + kv_dim) * 2
    mlp = (hidden + intermediate) * 3
    return r * (attention + mlp) * layers


def training_memory_gb(total_params, vocab, hidden, trainable, method, activations_gb=4.0):
    embed_and_head = 2 * vocab * hidden
    linear_params = total_params - embed_and_head
    bytes_per_linear_weight = {"lora": 2.0, "qlora": 0.516}[method]
    base = linear_params * bytes_per_linear_weight + embed_and_head * 2.0
    adapter = trainable * 16
    return (base + adapter) / 1e9 + activations_gb


def choose(gpu_gb, lora_gb, qlora_gb):
    if lora_gb <= gpu_gb * 0.9:
        return "LoRA"
    if qlora_gb <= gpu_gb * 0.9:
        return "QLoRA"
    return "neither: use more GPUs or a smaller model"


models = {
    "Llama 3.1 8B": dict(total_params=8.03e9, vocab=128256, hidden=4096, layers=32, intermediate=14336, kv_dim=1024),
    "Llama 3.1 70B": dict(total_params=70.6e9, vocab=128256, hidden=8192, layers=80, intermediate=28672, kv_dim=1024),
}

for name, m in models.items():
    trainable = lora_trainable_params(m["hidden"], m["layers"], m["intermediate"], m["kv_dim"], r=16)
    lora_gb = training_memory_gb(m["total_params"], m["vocab"], m["hidden"], trainable, "lora")
    qlora_gb = training_memory_gb(m["total_params"], m["vocab"], m["hidden"], trainable, "qlora")
    print(f"{name}: trainable {trainable / 1e6:.1f}M, LoRA ~{lora_gb:.0f} GB, QLoRA ~{qlora_gb:.0f} GB")
    for gpu_gb in (24, 48, 80):
        print(f"  {gpu_gb} GB GPU -> {choose(gpu_gb, lora_gb, qlora_gb)}")
```

Running it prints:

```text
Llama 3.1 8B: trainable 41.9M, LoRA ~21 GB, QLoRA ~10 GB
  24 GB GPU -> LoRA
  48 GB GPU -> LoRA
  80 GB GPU -> LoRA
Llama 3.1 70B: trainable 207.1M, LoRA ~149 GB, QLoRA ~47 GB
  24 GB GPU -> neither: use more GPUs or a smaller model
  48 GB GPU -> neither: use more GPUs or a smaller model
  80 GB GPU -> QLoRA
```

The second script shows that in real code the two methods differ only in how the base model is loaded. It needs an NVIDIA GPU and the bitsandbytes package and access to the model on Hugging Face.

```python
import torch
from transformers import AutoModelForCausalLM, BitsAndBytesConfig
from peft import LoraConfig, get_peft_model, prepare_model_for_kbit_training

MODEL_ID = "meta-llama/Llama-3.1-8B"
USE_QLORA = True

lora_config = LoraConfig(
    r=16,
    lora_alpha=32,
    lora_dropout=0.05,
    target_modules="all-linear",
    task_type="CAUSAL_LM",
)

if USE_QLORA:
    bnb_config = BitsAndBytesConfig(
        load_in_4bit=True,
        bnb_4bit_quant_type="nf4",
        bnb_4bit_use_double_quant=True,
        bnb_4bit_compute_dtype=torch.bfloat16,
    )
    model = AutoModelForCausalLM.from_pretrained(MODEL_ID, quantization_config=bnb_config, device_map="auto")
    model = prepare_model_for_kbit_training(model)
else:
    model = AutoModelForCausalLM.from_pretrained(MODEL_ID, dtype=torch.bfloat16, device_map="auto")

model = get_peft_model(model, lora_config)
model.print_trainable_parameters()
```

### 7.2 Code explanation

- lora_trainable_params adds r times (input size plus output size) for each adapted linear layer. For Llama 3.1 8B at r 16 this gives 41.9 million.
- training_memory_gb uses 2 bytes per base weight for LoRA and 0.516 bytes for QLoRA. That is 4 bits plus the scale overhead left after double quantization.
- Each trainable parameter costs about 16 bytes: an fp32 weight plus its gradient plus two Adam moments.
- choose keeps 10 percent of the GPU free because real runs have fragmentation and spikes.
- In the second script BitsAndBytesConfig with nf4 and double quantization and bf16 compute is the QLoRA recipe. prepare_model_for_kbit_training readies the 4-bit model for training (it enables gradient checkpointing by default).

### 7.3 Best coding practices

- Treat estimates as a starting point and confirm with torch.cuda.max_memory_allocated after a few real steps.
- Keep the LoRA config identical when comparing the two methods so that only base precision changes.
- Use bf16 as the compute dtype on GPUs that support it. fp32 compute wastes speed and fp16 can overflow on some models.
- Store the base model name and revision next to every adapter because an adapter is useless without the exact base.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face PEFT: the same LoraConfig serves both LoRA and QLoRA.
- bitsandbytes: provides the 4-bit NF4 layers and paged optimizers that QLoRA relies on.
- Transformers: loads the base model and accepts a BitsAndBytesConfig through quantization_config.
- TRL: its SFTTrainer accepts a peft_config so either method plugs into the same training loop.

### 8.2 Frameworks

Unsloth and Axolotl and LLaMA-Factory all expose LoRA and QLoRA as a config switch. Unsloth adds custom kernels that make QLoRA steps noticeably faster. For multi-GPU runs Accelerate with FSDP or DeepSpeed ZeRO can shard either method.

### 8.3 Tools

Use nvidia-smi and torch.cuda.max_memory_allocated to read real peak memory. The accelerate estimate-memory command gives a quick size check for a model from the Hub before you download it.

### 8.4 When to use each

Use LoRA when the 16-bit base plus adapters plus activations fits with headroom. Use QLoRA when it does not or when you need the freed memory for a longer sequence length or a larger batch.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- LoRA trains faster because there is no dequantization on each step.
- A LoRA adapter merges exactly into its bf16 base.
- QLoRA cuts base weight memory by about four times so 70B class models fit on one large GPU.
- QLoRA quality stays close to 16-bit LoRA in published results.

### 9.2 Drawbacks

- LoRA needs memory for the whole 16-bit base which rules out large models on small GPUs.
- QLoRA steps are slower because every 4-bit block is dequantized in both passes.
- QLoRA does not reduce activation memory so long sequences can still run out of memory.
- bitsandbytes 4-bit training is best supported on NVIDIA GPUs.

### 9.3 Trade-offs

LoRA trades memory for speed and an exact merge. QLoRA trades speed and a small precision mismatch for a much smaller memory footprint. The right choice depends on whether the 16-bit model fits on the hardware you can afford.

### 9.4 Common mistakes

- Using QLoRA by habit when the 16-bit model fits and LoRA would finish sooner.
- Expecting QLoRA to fix an out of memory error caused by long sequences when activations are the real problem.
- Merging a QLoRA adapter into the 4-bit model and saving that instead of merging into a bf16 copy of the base.
- Comparing LoRA and QLoRA runs that use different ranks or learning rates and blaming quantization for the gap.

---

## 10. Best Practices

### 10.1 Industry standards

The usual recipe is to estimate first and use LoRA in bf16 when it fits. Otherwise use QLoRA with NF4 and double quantization and bf16 compute. Gradient checkpointing is turned on in both cases for large models.

### 10.2 Optimization techniques

Before switching to QLoRA try the cheaper memory savers: gradient checkpointing and a smaller micro batch with gradient accumulation and a shorter maximum sequence length. If the run still does not fit then QLoRA is the right tool.

### 10.3 Performance recommendations

LoRA on a 16-bit base is the quality reference and the faster option. QLoRA usually lands very close but measure it on your own evaluation set rather than assuming zero loss.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemma documentation includes a tutorial that fine-tunes Gemma with Hugging Face Transformers and QLoRA.

### 11.2 OpenAI

OpenAI's hosted fine-tuning service does not expose this choice. For its open weight gpt-oss models the OpenAI Cookbook shows LoRA fine-tuning with Hugging Face TRL and PEFT.

### 11.3 Meta

Meta's Llama cookbook (formerly llama-recipes) fine-tunes Llama with PEFT LoRA and has an option to load the base model in 8-bit or 4-bit for lower memory runs.

### 11.4 Hugging Face

Hugging Face integrated QLoRA into Transformers and PEFT together with the bitsandbytes authors when the paper came out in 2023. That integration is the BitsAndBytesConfig path used in section 7.

### 11.5 Amazon

AWS and Hugging Face have published SageMaker examples that fine-tune large open models with QLoRA so that they fit on fewer GPUs.

### 11.6 Microsoft

Microsoft's Phi cookbook includes guides for fine-tuning Phi models with both LoRA and QLoRA.

### 11.7 Production architecture

A typical pipeline reads the model size and GPU type and estimates memory. It picks LoRA or QLoRA and runs a short smoke test to confirm peak memory. Then it runs the full job and stores the adapter with the base model revision and the method used.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Extend the estimator from section 7 into a small command line tool. It should take a Hugging Face model config and a GPU size and print the LoRA and QLoRA memory estimates and a recommendation.

### 12.2 Step-by-step implementation

1. Read hidden size and layer count and intermediate size and vocabulary size and key value heads from a model's config.json.
2. Compute trainable LoRA parameters for a chosen rank and set of target modules.
3. Add an activation estimate that grows with batch size and sequence length and drops when gradient checkpointing is on.
4. Print estimates for 24 and 48 and 80 GB GPUs and the recommended method.
5. If you have a GPU compare the estimate with torch.cuda.max_memory_allocated from a short real run.

### 12.3 Production-ready approach

A production version runs the estimate and then a short smoke test on the real GPU before launching the full job. It writes the method and base revision and peak memory into the run metadata so later runs can be planned from real data.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The classic bug is an out of memory error with LoRA because the 16-bit base did not leave room for activations. Another is a QLoRA job that crashes on import because bitsandbytes is missing or the machine has no CUDA GPU. A third is a merged model that scores worse than the adapter did during evaluation because a QLoRA adapter was merged into a different precision.

### 13.2 Debugging techniques

When a LoRA job runs out of memory first check which part is too big. If memory explodes only at long sequences the activations are the problem so reduce sequence length or enable gradient checkpointing. If the model barely loads the base weights are the problem and QLoRA is the fix.

### 13.3 Monitoring

Log peak GPU memory and tokens per second for the first steps of every run. A QLoRA run with very low throughput often means the compute dtype was left at fp32.

### 13.4 Logging

Record the method and quantization type and compute dtype and rank and alpha and the base model revision for every run.

### 13.5 Security

Pin the exact base model revision. An adapter loaded on a different revision can quietly misbehave. Load third party adapters only in safetensors format and from sources you trust.

### 13.6 Cost optimization

QLoRA can let you rent one 80 GB GPU instead of two or three. But its slower steps mean more GPU hours. Compare total cost as price per hour times hours for both options rather than looking only at memory.

---

## 14. Summary

### 14.1 Key takeaways

- LoRA and QLoRA train the same low rank adapters. Only the precision of the frozen base differs.
- LoRA keeps the base in bf16 at 2 bytes per parameter. QLoRA stores it in NF4 at about 0.52 bytes per parameter.
- QLoRA saves memory on weights only. Activations and adapter states are unchanged.
- QLoRA is slower per step and its adapter does not merge exactly into a bf16 base.

### 14.2 Important points to remember

- Choose LoRA when the 16-bit model fits with headroom.
- Choose QLoRA when memory for the base weights is the real limit.
- Always confirm the estimate with a short real run.
- The next lesson covers SFT versus RLHF and compares two stages of the fine-tuning pipeline.

### 14.3 Quick revision

LoRA freezes a 16-bit base and trains small adapters. QLoRA freezes a 4-bit NF4 base and trains the same adapters. It cuts weight memory about four times at the cost of slower steps. Pick by memory math and verify with a real run. The next lesson covers SFT versus RLHF.

