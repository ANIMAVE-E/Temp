# ZeRO Stage 3

*AI Engineer › Fine-Tuning › Distributed Training Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/zero-3

The previous lesson covered ZeRO stage 2 which shards optimizer state and gradients. This final lesson of the module covers ZeRO stage 3 which also shards the model weights. Under stage 3 no part of the training state is kept as a full copy on every GPU.

![Weights gradients and optimizer state all fully sharded with no component duplicated across GPUs](../images/zero-3/1785868426481-947077037.png)

*This is exactly what ZeRO stage 3 does: it fully shards weights gradients and optimizer state so no single component is ever duplicated across GPUs.*

---

## 1. Introduction

### 1.1 What is it?

ZeRO stage 3 (P_os+g+p in the ZeRO paper) splits the weights gradients and optimizer state across all data parallel GPUs. Each GPU permanently stores only its own slice of every layer. When a layer is needed for the forward or backward pass the GPUs all-gather its full weights for a moment then free them again. It is the same idea that PyTorch FSDP from earlier in this module implements.

### 1.2 Why does it exist?

Stage 2 still keeps 2 bytes per parameter of bf16 weights on every GPU. For a 70B model that is 140 GB which is more than any single GPU has. Stage 3 removes this last copy so memory per GPU becomes 16Ψ / N. With enough GPUs the model state for almost any model size fits. The price is extra communication since weights must be gathered layer by layer in every step.

### 1.3 Why should you learn it?

Stage 3 is how teams fully fine-tune 30B to 70B models and how the Hugging Face Trainer loads models that are bigger than one GPU. It also comes with settings you must understand such as prefetching how to save weights and how to load a model directly in sharded form. Without these a stage 3 job is often slow or saves empty checkpoints.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A group of students share one very thick reference book for an exam. Nobody can carry the whole book so each keeps a few chapters. When the group studies chapter 7 the student who owns it makes quick photocopies for everyone. They study it and throw the copies away before moving to chapter 8. Each student carries little but they spend time copying. ZeRO stage 3 treats model layers the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants to fully fine-tune a 70B model on 16 A100 80 GB GPUs. Stage 2 needs 140 GB of weights on every GPU so it cannot work. Stage 3 needs 70 x 16 / 16 = 70 GB of model state per GPU which still leaves too little for activations. With 32 GPUs it drops to 35 GB. Adding CPU offload of the optimizer and gradient checkpointing brings it down further.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> ZeRO stage 2 from the previous lesson left the bf16 weights fully copied. Stage 3 shards them too. FSDP from earlier in this module is PyTorch's own version of this full sharding idea.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| ZeRO stage 3 (P_os+g+p) | Shards weights gradients and optimizer state across data parallel GPUs |
| Parameter all-gather | Collecting all slices of one layer's weights so every GPU briefly has the full layer |
| Prefetch | Starting the all-gather for the next layers while the current layer is computing. Set by stage3_prefetch_bucket_size |
| Persistence threshold | Parameters smaller than stage3_param_persistence_threshold are kept whole on every GPU since sharding tiny tensors is not worth the messages |
| zero.Init | A DeepSpeed context that creates a model already sharded so the full model never sits on one GPU or in CPU RAM |
| ZeRO-Infinity | Offload of parameters gradients and optimizer state to CPU or NVMe on top of stage 3 |
| 16 bit gather on save | stage3_gather_16bit_weights_on_model_save. Rebuilds full bf16 weights when saving so a normal checkpoint is written |

### 3.2 Fundamental principles

Memory per GPU under stage 3 is (2Ψ + 2Ψ + 12Ψ) / N = 16Ψ / N bytes plus whatever full layers are gathered at that moment. In the ZeRO paper example of a 7.5B model on 64 GPUs this is about 1.9 GB compared with 16.6 GB for stage 2. Communication rises to about 3Ψ per step instead of 2Ψ because weights are gathered once for forward and once again for backward and gradients are reduce-scattered. That is about 1.5 times plain data parallelism.

![ZeRO stage 2 leaving weights fully duplicated compared with ZeRO stage 3 sharding weights across GPUs too](../images/zero-3/1785868428707-450544358.png)

*This comparison is exactly the final step stage 3 takes completing the full sharding of every major memory component.*

### 3.3 Important components

- Parameter partitioning: every layer's weights are split so each GPU owns 1 / N of each layer.
- Gather and release hooks: before a layer runs DeepSpeed all-gathers its weights. After the layer finishes the full copy is freed.
- Prefetcher: gathers the next layers early so communication overlaps with compute.
- Gradient reduce-scatter and sharded optimizer from stage 2.
- Optional offload of parameters and optimizer state to CPU or NVMe (ZeRO-Infinity).

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Each GPU stores only its slice of every layer's weights gradients and optimizer state.
> - Forward pass: for each layer the GPUs all-gather its full weights compute the layer then free the gathered copy.
> - Backward pass: each layer's weights are gathered again to compute gradients then freed.
> - Gradients are reduce-scattered so each GPU keeps only its slice.
> - Each GPU updates its own slice. No all-gather of weights is needed after the step since the next forward pass gathers them.

### 4.2 Internal processing

Only one or a few layers are ever whole on a GPU at the same time. stage3_max_live_parameters limits how many gathered parameters can exist at once. Small tensors such as layer norms and biases below the persistence threshold are simply kept whole. With overlap_comm and prefetching the next layer's gather runs while the current layer computes so fast links hide most of the extra traffic.

![Each GPU holding its own shard of everything gathering full weights temporarily computing forward and backward pass discarding afterward](../images/zero-3/1785868430401-67517229.png)

*This flow is exactly the same pattern used by FSDP covered earlier in this module since both achieve the same complete sharding goal.*

### 4.3 Data flow

Per layer and per step the data moves as slices in and full layers out for the forward pass then the same again for backward then gradient slices back to their owners. Activations are not sharded by ZeRO at all. For long sequences they can still be the largest memory user so gradient checkpointing is used with stage 3 almost every time.

![ZeRO stage 3 being most memory-efficient because no component is fully duplicated enabling the very largest models to be trained](../images/zero-3/1785868431961-267751116.png)

*This is exactly why stage 3 is reserved for the largest models where every bit of memory efficiency genuinely matters.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Each GPU holds 1 / N of everything. Layer weights are rebuilt on the fly with all-gather and gradients are sent to their owners with reduce-scatter. The model size you can train grows with the number of GPUs and with offload it can exceed total GPU memory.

![An extremely large model training job with ZeRO stage 3 sharding weights gradients and optimizer state maximum memory efficiency models becoming trainable](../images/zero-3/1785868434013-720676294.png)

*This end-to-end view is exactly why ZeRO stage 3 represents the culmination of the sharding progression covered throughout this module.*

### 5.2 Component interaction

- The next module covers Quantization including int8 int4 GPTQ AWQ and GGUF.
- ZeRO stage 2 from the previous lesson is the base stage 3 completes.
- FSDP from earlier in this module is the PyTorch implementation of the same full sharding idea. FSDP's FULL_SHARD strategy matches stage 3.
- Tensor and pipeline parallelism from this module are alternatives or partners when stage 3 communication becomes too slow across many nodes.

### 5.3 Scalability considerations

Stage 3 scales model size with GPU count but its extra parameter traffic grows with it. Inside one node with NVLink it is usually fast. Across nodes on slow Ethernet it can leave GPUs waiting. Large pretraining runs therefore often use tensor parallelism inside a node and sharded data parallelism across nodes. ZeRO++ from Microsoft adds quantized and hierarchical communication to cut stage 3 traffic on slower networks.

### 5.4 Where it fits in production

Stage 3 is the standard choice when the bf16 weights do not fit on one GPU. Typical cases are full fine-tuning of 30B to 70B models and loading very large models for training with zero.Init.

---

## 6. Examples

### 6.1 Beginner example

Fine-tune an 8B model on 4 GPUs with the Hugging Face Trainer and stage 3. Create TrainingArguments before from_pretrained so the Trainer can load the model straight into sharded form with zero.Init. chats.jsonl holds one record per line with a text field.

```python
from datasets import load_dataset
from transformers import (
    AutoModelForCausalLM,
    AutoTokenizer,
    DataCollatorForLanguageModeling,
    Trainer,
    TrainingArguments,
)

MODEL = "meta-llama/Llama-3.1-8B"

args = TrainingArguments(
    output_dir="out",
    per_device_train_batch_size=2,
    gradient_accumulation_steps=8,
    bf16=True,
    gradient_checkpointing=True,
    deepspeed="ds_config_zero3.json",
)

tokenizer = AutoTokenizer.from_pretrained(MODEL)
tokenizer.pad_token = tokenizer.eos_token
raw = load_dataset("json", data_files="chats.jsonl")["train"]
train_dataset = raw.map(
    lambda row: tokenizer(row["text"], truncation=True, max_length=1024),
    remove_columns=raw.column_names,
)

model = AutoModelForCausalLM.from_pretrained(MODEL)
trainer = Trainer(
    model=model,
    args=args,
    train_dataset=train_dataset,
    data_collator=DataCollatorForLanguageModeling(tokenizer, mlm=False),
)
trainer.train()
trainer.save_model("final")
```

```json
{
  "train_micro_batch_size_per_gpu": "auto",
  "gradient_accumulation_steps": "auto",
  "train_batch_size": "auto",
  "bf16": {"enabled": "auto"},
  "zero_optimization": {
    "stage": 3,
    "overlap_comm": true,
    "contiguous_gradients": true,
    "stage3_prefetch_bucket_size": "auto",
    "stage3_param_persistence_threshold": "auto",
    "stage3_max_live_parameters": 1000000000,
    "stage3_gather_16bit_weights_on_model_save": true
  }
}
```

stage3_gather_16bit_weights_on_model_save makes trainer.save_model write a normal full weights file. Without it the saved model is empty or contains only placeholders and you must convert the sharded checkpoint with zero_to_fp32.py.

### 6.2 Intermediate example

When GPUs are few add parameter and optimizer offload. Weights and Adam state live in CPU RAM and are streamed to the GPU when needed. This is very slow per step but it lets a single 8 GPU node fine-tune a 70B model if the machine has enough CPU RAM (about 1.1 TB for the 16 bytes per parameter state).

```json
{
  "train_micro_batch_size_per_gpu": 1,
  "gradient_accumulation_steps": 16,
  "bf16": {"enabled": true},
  "optimizer": {"type": "AdamW", "params": {"lr": 1e-5}},
  "zero_optimization": {
    "stage": 3,
    "overlap_comm": true,
    "offload_optimizer": {"device": "cpu", "pin_memory": true},
    "offload_param": {"device": "cpu", "pin_memory": true},
    "stage3_gather_16bit_weights_on_model_save": true
  }
}
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Microsoft's ZeRO-Infinity paper (2021) built on stage 3 with CPU and NVMe offload. It reported fine-tuning a trillion parameter model on a single DGX-2 node with 16 GPUs and training models of tens of trillions of parameters on 512 GPUs. These are research scale numbers but they show how far stage 3 plus offload can stretch.

---

## 7. Code Implementation

### 7.1 Complete implementation

This runnable script simulates 4 GPUs holding a 4 layer network under stage 3. Each simulated GPU keeps one quarter of every layer. The forward pass gathers one layer at a time. The script checks that outputs and gradients match a normal full model and prints how much each GPU stores.

```python
import torch

torch.manual_seed(0)
NUM_GPUS = 4
LAYERS = 4
DIM = 8
full_layers = [torch.randn(DIM, DIM) * 0.3 for _ in range(LAYERS)]
X = torch.randn(16, DIM)
Y = torch.randn(16, DIM)


def forward(weights_for_layer, x):
    for i in range(LAYERS):
        x = torch.tanh(x @ weights_for_layer(i))
    return x


class Rank:
    def __init__(self, rank):
        self.shards = [
            w.flatten().chunk(NUM_GPUS)[rank].clone().requires_grad_(True)
            for w in full_layers
        ]


def all_gather_layer(ranks, i, gathered_sizes):
    w = torch.cat([r.shards[i] for r in ranks]).view(DIM, DIM)
    gathered_sizes.append(w.numel())
    return w


if __name__ == "__main__":
    reference = [w.clone().requires_grad_(True) for w in full_layers]
    ref_out = forward(lambda i: reference[i], X)
    ((ref_out - Y) ** 2).mean().backward()

    ranks = [Rank(r) for r in range(NUM_GPUS)]
    gathered_sizes = []
    out = forward(lambda i: all_gather_layer(ranks, i, gathered_sizes), X)
    ((out - Y) ** 2).mean().backward()

    output_diff = (out - ref_out).abs().max().item()
    grad_diff = max(
        (ranks[r].shards[i].grad - reference[i].grad.flatten().chunk(NUM_GPUS)[r]).abs().max().item()
        for r in range(NUM_GPUS)
        for i in range(LAYERS)
    )
    owned = sum(s.numel() for s in ranks[0].shards)
    print("Max output difference:", output_diff)
    print("Max gradient difference:", grad_diff)
    print("Weight values a GPU owns permanently:", owned)
    print("Full model weight values:", LAYERS * DIM * DIM)
    print("Largest temporary gather (one layer):", max(gathered_sizes))
```

Output:

```text
Max output difference: 0.0
Max gradient difference: 0.0
Weight values a GPU owns permanently: 64
Full model weight values: 256
Largest temporary gather (one layer): 64
```

### 7.2 Code explanation

- Rank keeps one quarter of each layer's flattened weights which is what stage 3 stores permanently.
- all_gather_layer joins the 4 slices into one full layer only when that layer runs. In real DeepSpeed the gathered copy is freed right after use.
- The output and gradients equal the full model exactly so sharding changes memory and not the math.
- Each shard's gradient is the matching slice of the full gradient which is what reduce-scatter delivers to each GPU.
- Peak weight memory per GPU is its own 64 values plus one gathered layer of 64 instead of all 256.

### 7.3 Best coding practices

- Create TrainingArguments or use deepspeed.zero.Init before building the model so it is never fully materialised on one device.
- Turn on stage3_gather_16bit_weights_on_model_save or convert checkpoints with zero_to_fp32.py.
- Inside custom code use deepspeed.zero.GatheredParameters when you need to read or change full weights.
- Call save functions on every rank since saving under stage 3 is a collective operation.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- DeepSpeed: "zero_optimization": {"stage": 3} with optional offload_param and offload_optimizer.
- PyTorch FSDP: FULL_SHARD strategy in FSDP1 or fully_shard in FSDP2 gives the same full sharding natively.
- Hugging Face Trainer and Accelerate: support both DeepSpeed stage 3 and FSDP.
- Axolotl and LLaMA-Factory: ship ready zero3 configs with and without CPU offload.

### 8.2 Frameworks

With the Hugging Face Trainer stage 3 is a config change but model loading and saving behave differently. The Trainer handles zero.Init and the 16 bit gather for you when the config asks for it.

### 8.3 Tools

DeepSpeed's memory estimator estimate_zero3_model_states_mem_needs_all_live gives per GPU and CPU needs for a model before you launch. ds_report checks the environment. The flops profiler and wall_clock_breakdown show whether gathers are slowing the step.

### 8.4 When to use each

Use stage 3 when the bf16 weights do not fit on one GPU or leave too little room for activations. Choose DeepSpeed stage 3 when you want CPU or NVMe offload. Choose FSDP when you prefer native PyTorch. Use stage 2 when the model fits since it is faster.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Model state memory per GPU falls to 16Ψ / N so model size grows with GPU count.
- With offload it can train models larger than total GPU memory.
- zero.Init lets you build models that would not fit in CPU RAM as a full copy.

### 9.2 Drawbacks

- About 1.5 times the communication of plain data parallelism so slow links hurt.
- Saving loading and inspecting weights need special handling.
- Many small layers mean many small messages which lowers efficiency.
- Offload makes steps several times slower.

### 9.3 Trade-offs

Stage 3 trades extra communication and more complex checkpoint handling for the largest memory saving. Use it when the model does not fit otherwise and pair it with fast links.

### 9.4 Common mistakes

- Using stage 3 for a model that fits with stage 2 and losing speed.
- Calling model.save_pretrained directly and getting empty tensors because the weights are sharded.
- Loading the full model before creating TrainingArguments so each process loads a full copy into CPU RAM and the machine runs out of memory.
- Reading model.weight in custom code and seeing an empty tensor without GatheredParameters.
- Running stage 3 across nodes on slow Ethernet without checking network speed.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is stage 3 with bf16 gradient checkpointing overlap_comm and auto prefetch settings plus 16 bit gather on save. Teams keep separate tested configs with and without offload.

### 10.2 Optimization techniques

Tune stage3_prefetch_bucket_size and stage3_max_live_parameters only after measuring. Increase the micro batch until memory is nearly full since bigger batches spread the fixed gather cost over more tokens.

### 10.3 Performance recommendations

Keep stage 3 inside a single NVLink node when possible. For multi node runs use InfiniBand or consider ZeRO++ or hybrid sharding that only shards within a node.

---

## 11. Real Company Usage

### 11.1 Microsoft

Microsoft introduced stage 3 in the ZeRO paper and extended it with ZeRO-Infinity for CPU and NVMe offload and ZeRO++ for lower communication.

### 11.2 Meta and PyTorch

PyTorch FSDP is built on the ZeRO stage 3 idea. Meta's Llama 3 paper describes combining tensor pipeline and context parallelism with FSDP style sharded data parallelism.

### 11.3 Google

Google's open source MaxText trainer for JAX on TPUs and GPUs has an fsdp sharding axis that shards weights and optimizer state across devices in the same spirit.

### 11.4 Hugging Face

The Hugging Face DeepSpeed docs give full stage 3 configs and explain zero.Init and the 16 bit gather on save used in this lesson.

### 11.5 Amazon

AWS documents DeepSpeed and FSDP based training on Amazon SageMaker and EC2 so stage 3 configs can run as managed jobs.

### 11.6 Fine-tuning tools

Axolotl and LLaMA-Factory ship zero3 configs including CPU offload variants that the community uses to fully fine-tune large open models.

### 11.7 Production architecture

A typical pipeline loads the model with zero.Init trains with stage 3 bf16 and gradient checkpointing saves sharded checkpoints for resuming and writes a 16 bit full model at the end for evaluation and serving.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a ZeRO stage chooser that compares all three stages for a model and cluster and prints the lowest stage that fits.

### 12.2 Step-by-step implementation

1. Write functions for per GPU model state: stage 1 = 4Ψ + 12Ψ / N stage 2 = 2Ψ + 14Ψ / N stage 3 = 16Ψ / N.
2. Add an activation allowance and a 10 percent buffer for temporary gathers and fragmentation.
3. For 8B 34B and 70B models on 8 16 and 32 GPUs print each stage's memory and mark what fits in 80 GB.
4. Extend the section 7 script to 8 simulated GPUs and confirm owned values fall to 32 while the gather stays one layer.

### 12.3 Production-ready approach

In production run the chooser before every job then do a 20 step test with the chosen config and record peak memory and tokens per second before launching the full run.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common stage 3 bugs are saved models with empty or tiny weight files host RAM running out while loading the model and very slow steps across nodes. Another is custom code that reads a parameter and gets a size zero tensor.

### 13.2 Debugging techniques

Check checkpoint file sizes right after the first save. Watch host RAM during model load to confirm zero.Init is used. Compare step time on one node and two nodes to see the network cost. Use NCCL_DEBUG=INFO to confirm the right interface is used.

### 13.3 Monitoring

Track peak GPU memory tokens per second and time spent waiting on communication. Also track host RAM when offload is on since CPU memory becomes the limit.

### 13.4 Logging

Log the full DeepSpeed config including prefetch persistence and offload settings with the number of GPUs and nodes for every run.

### 13.5 Security

Keep the parameter traffic on a private network. Sharded checkpoints together hold the whole model so protect the checkpoint folder like the final weights.

### 13.6 Cost optimization

Stage 3 can let a 70B full fine-tune run on 32 GPUs instead of a much larger tensor parallel setup. Offload can shrink the GPU count further but the run takes longer so compare the total GPU hours.

---

## 14. Summary

### 14.1 Key takeaways

- ZeRO stage 3 shards weights gradients and optimizer state so memory per GPU is 16Ψ / N.
- Layers are all-gathered just in time for forward and backward then freed.
- Communication is about 1.5 times plain data parallelism so fast links matter.

### 14.2 Important points to remember

- Load models with zero.Init and save with the 16 bit gather or zero_to_fp32.py.
- Use stage 3 only when stage 2 does not fit and add offload only when needed.
- The next module covers Quantization including int8 int4 GPTQ AWQ and GGUF.

### 14.3 Quick revision

ZeRO stage 3 shards every part of the training state and rebuilds each layer only while it is in use. It gives the largest memory saving at the cost of about 1.5 times the communication and more care when loading and saving. The next module covers Quantization including int8 int4 GPTQ AWQ and GGUF.

