# Training Large Models on Limited GPUs

*AI Engineer › Fine-Tuning › LoRA & QLoRA (Very Important)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/training-large-models-on-limited-gpus

The previous lesson covered memory optimization and the separate tricks for cutting each kind of training memory. This final lesson of the module puts everything together into one practical recipe for fine-tuning a large model on a single limited GPU.

![A consumer GPU with a QLoRA style setup applied letting a huge model train successfully](../images/training-large-models-on-limited-gpus/1785863525791-458675406.png)

*This is exactly what training on limited GPUs looks like in practice: combining quantization LoRA and other techniques so a huge model can train successfully on modest hardware.*

---

## 1. Introduction

### 1.1 What is it?

Training a large model on a limited GPU means fitting four things into one card's memory: the model weights the gradients the optimizer state and the activations. You do it by stacking the techniques from this module. That means a 4-bit NF4 base with double quantization and LoRA adapters. It also means gradient checkpointing a small micro batch with gradient accumulation and a memory efficient optimizer.

### 1.2 Why does it exist?

Full fine-tuning in mixed precision with AdamW needs about 16 bytes per parameter for weights gradients and optimizer state. For an 8B model that is about 128 GB before a single activation is stored. Most people in India learn and build on a 16 GB or 24 GB GPU or a single rented card. The recipe in this lesson brings the same 8B model down to under 12 GB.

### 1.3 Why should you learn it?

This is the recipe you will actually use for most of your own fine-tuning projects. It also teaches you to reason about memory as a budget with separate lines. When a run crashes with an out of memory error you will know which line to cut instead of guessing.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Moving a big sofa through a narrow staircase takes several tricks together. You take the legs off and tilt it and turn it at the landing. No single trick is enough. Fitting an 8B model on a 16 GB GPU works the same way: 4-bit weights LoRA checkpointing and small micro batches each solve a different part of the problem.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A two person startup in Jaipur wants to fine-tune an 8B model on 20000 examples of Hindi customer replies. Renting an 80 GB GPU for a week costs far more than their budget. They have one 16 GB GPU. Without a plan every attempt ends in an out of memory error. With the recipe in this lesson the run fits and finishes overnight.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Each earlier lesson solved one part. LoRA and target modules cut the number of trainable parameters. 4-bit NF4 and double quantization shrink the frozen weights. Memory optimization introduced checkpointing and optimizer tricks. This lesson shows how to combine them and in what order to reach for them.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Training state | Gradients plus optimizer state for the trainable parameters. AdamW keeps two extra values per parameter |
| Activations | Intermediate outputs saved during the forward pass so the backward pass can compute gradients |
| Gradient checkpointing | Saving only some activations and recomputing the rest during backward. Transformers 5 calls it activation checkpointing |
| Micro batch | The examples processed in one forward and backward pass |
| Gradient accumulation | Adding gradients from several micro batches before one optimizer step |
| Paged 8-bit optimizer | An optimizer that stores its state in 8 bits and can page it to CPU memory during spikes |
| QLoRA | Training LoRA adapters on top of a frozen 4-bit NF4 base model |

### 3.2 Fundamental principles

Think of GPU memory as four lines in a budget. Weights are 2 bytes per parameter in bfloat16 and about 0.52 bytes in NF4 with double quantization. Training state is about 16 bytes per trainable parameter with AdamW. That is huge for full fine-tuning and tiny for LoRA. Activations grow with micro batch size times sequence length times model depth. On top come CUDA overhead and temporary buffers of a GB or two. Each technique in this module shrinks one specific line.

![Data center GPUs with huge memory for full precision training compared with consumer GPUs needing quantization plus LoRA](../images/training-large-models-on-limited-gpus/1785863527881-450795067.png)

*This comparison is exactly why the techniques covered throughout this module matter so much for anyone without access to data center hardware.*

### 3.3 Important components

- 4-bit NF4 with double quantization which shrinks the weights line by about 3.5 times.
- LoRA adapters which shrink the training state line from about 128 GB to well under 1 GB for an 8B model.
- Gradient checkpointing a small micro batch and a short enough sequence length which shrink the activations line. Gradient accumulation keeps the effective batch size large.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Write down the memory budget: weights training state activations and overhead.
> - Load the base model in 4-bit NF4 with double quantization and bfloat16 compute if bfloat16 LoRA does not fit.
> - Attach LoRA adapters to all linear layers and turn on gradient checkpointing.
> - Start with micro batch 1 and raise it until memory is about 90 percent used. Then set gradient accumulation to reach the effective batch you want.
> - Use a paged 8-bit optimizer if spikes still cause out of memory errors.

### 4.2 Internal processing

During training the frozen 4-bit weights are dequantized layer by layer for each matrix multiply. Only the LoRA adapters receive gradients and optimizer updates. With checkpointing the forward pass keeps only each layer's input. The backward pass recomputes one layer at a time. That costs about 20 to 30 percent extra compute but cuts activation memory many times over.

![Choosing a large model loading it in 4-bit attaching LoRA adapters training on a single limited GPU](../images/training-large-models-on-limited-gpus/1785863529598-798271035.png)

*This flow is exactly the standard QLoRA recipe for fine-tuning a large model on modest hardware.*

### 4.3 Data flow

Order matters. QLoRA or LoRA gives the biggest saving so it comes first. Checkpointing comes next because activations dominate at long sequence lengths. Micro batch and accumulation then tune throughput. Paged 8-bit optimizers CPU offload and multi GPU sharding are for when the first three are not enough.

![A checklist for limited GPU training including 4-bit quantization plus LoRA gradient checkpointing and small batch size with gradient accumulation](../images/training-large-models-on-limited-gpus/1785863531319-146750045.png)

*This is exactly the combined checklist that turns training a huge model on a small GPU from impossible into practical.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The end to end setup is an 8B base in NF4 on one GPU with LoRA adapters on every linear layer. Checkpointing is on. The run uses micro batch 1 or 2 with accumulation to an effective batch of 16 and a paged 8-bit AdamW. The output is a small adapter which you later merge into a 16-bit base for serving.

![A large pretrained model with the full memory optimization stack applied fitting on a single consumer GPU producing a fine-tuned model](../images/training-large-models-on-limited-gpus/1785863532916-29825918.png)

*This end-to-end view is exactly the outcome this entire module has been building toward: making large model fine-tuning accessible on modest hardware.*

### 5.2 Component interaction

- The next module covers Training Fundamentals starting with epochs then batch size mini-batches gradient accumulation and learning rate settings you will tune on this exact setup.
- Every earlier lesson in this module from low rank decomposition to memory optimization is one ingredient of this recipe.
- Multi GPU and distributed training later in the course is the next step when one GPU is not enough even with every trick here.

### 5.3 Scalability considerations

The recipe scales from 1B models on laptops to 70B models on a single 80 GB GPU. Beyond one GPU FSDP can shard a 4-bit model across several cards. Answer.AI showed this in 2024 by training a 70B model on two 24 GB gaming GPUs. The cost is time: everything runs slower than full precision training on large hardware.

### 5.4 Where it fits in production

Small teams and solo developers use this recipe for most domain fine-tunes. Larger teams use it for fast experiments before spending on multi GPU runs. The trained adapters are merged and quantized for serving as described in the earlier lessons.

---

## 6. Examples

### 6.1 Beginner example

First see why full fine-tuning is out of reach and how much LoRA and QLoRA save. The script counts bytes per parameter for an 8B model with about 42 million LoRA parameters. That is rank 16 on all linear layers.

```python
params = 8.03e9
lora_params = 42e6
GB = 1e9

setups = {
    "full fine-tune bf16 + AdamW": params * (2 + 2 + 4 + 8),
    "LoRA on bf16 base": params * 2 + lora_params * (2 + 2 + 4 + 8),
    "QLoRA on NF4 + double quant": params * 4.127 / 8 + lora_params * (2 + 2 + 4 + 8),
}

for name, total in setups.items():
    print(f"{name:30s} {total / GB:6.1f} GB before activations")
```

```text
full fine-tune bf16 + AdamW     128.5 GB before activations
LoRA on bf16 base                16.7 GB before activations
QLoRA on NF4 + double quant       4.8 GB before activations
```

Full fine-tuning needs over 128 GB just for weights gradients and AdamW state. LoRA drops the training state to under 1 GB but keeps 16 GB of bfloat16 weights. QLoRA shrinks the weights too. In practice add about 1.5 GB to the QLoRA figure because the embeddings and output head stay in 16-bit.

### 6.2 Intermediate example

Next measure the effect of gradient checkpointing. This script counts the bytes PyTorch saves for the backward pass in a small 8 layer Llama style model with LoRA. It uses autograd saved tensor hooks and compares checkpointing off and on at two micro batch sizes.

```python
import torch
from transformers import LlamaConfig, LlamaForCausalLM
from peft import LoraConfig, get_peft_model


def build(checkpointing):
    torch.manual_seed(0)
    config = LlamaConfig(vocab_size=1000, hidden_size=256, intermediate_size=688,
                         num_hidden_layers=8, num_attention_heads=4, num_key_value_heads=4)
    model = LlamaForCausalLM(config)
    if checkpointing:
        model.activation_checkpointing_enable(activation_checkpointing_kwargs={"use_reentrant": False})
    model = get_peft_model(model, LoraConfig(r=8, target_modules="all-linear"))
    model.train()
    return model


def saved_activation_mb(model, batch, seq):
    saved = 0

    def pack(t):
        nonlocal saved
        saved += t.numel() * t.element_size()
        return t

    ids = torch.randint(0, 1000, (batch, seq))
    with torch.autograd.graph.saved_tensors_hooks(pack, lambda t: t):
        loss = model(input_ids=ids, labels=ids).loss
    loss.backward()
    return saved / 1e6


for ckpt in (False, True):
    model = build(ckpt)
    for batch in (1, 4):
        mb = saved_activation_mb(model, batch, seq=256)
        print(f"checkpointing={str(ckpt):5s} micro batch {batch}: {mb:7.1f} MB saved for backward")
```

```text
checkpointing=False micro batch 1:    83.4 MB saved for backward
checkpointing=False micro batch 4:   246.8 MB saved for backward
checkpointing=True  micro batch 1:     5.7 MB saved for backward
checkpointing=True  micro batch 4:    19.7 MB saved for backward
```

Checkpointing cuts saved activations by about 12 to 15 times here and activation memory still grows with micro batch size. In older Transformers versions the same switch is called gradient_checkpointing_enable.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team fine-tunes Llama 3.1 8B on a 16 GB GPU. They load it in NF4 with double quantization and add rank 16 LoRA on all linear layers. They turn on checkpointing and use micro batch 2 with accumulation 8 at sequence length 2048 and paged 8-bit AdamW. Peak memory stays near 12 GB. The adapter is about 80 MB and is merged into a bfloat16 base on a bigger machine for serving.

---

## 7. Code Implementation

### 7.1 Complete implementation

This script is a memory planner. It estimates each line of the budget for full fine-tuning LoRA and QLoRA. It then searches for the first setup that fits in 90 percent of a given GPU. Treat the numbers as rough guides because real use depends on kernels attention implementation and sequence lengths.

```python
from dataclasses import dataclass
from itertools import product

GB = 1e9


@dataclass
class ModelShape:
    params: float
    layers: int
    hidden: int
    vocab: int
    lora_trainable: float


def estimate(shape, method, seq, micro_batch, checkpointing, optimizer="adamw"):
    embed = 2 * shape.vocab * shape.hidden
    if method == "full":
        trainable = shape.params
        weights = shape.params * 2
    elif method == "lora":
        trainable = shape.lora_trainable
        weights = shape.params * 2
    else:
        trainable = shape.lora_trainable
        weights = (shape.params - embed) * 4.127 / 8 + embed * 2
    state_bytes = 2 if optimizer == "adamw_8bit" else 8
    training_state = trainable * (2 + 4 + state_bytes)
    tokens = seq * micro_batch
    per_layer = 34 * tokens * shape.hidden
    if checkpointing:
        activations = 2 * tokens * shape.hidden * shape.layers + per_layer
    else:
        activations = per_layer * shape.layers
    logits = tokens * shape.vocab * 4
    overhead = 1.5 * GB
    parts = dict(weights=weights, training_state=training_state,
                 activations=activations, logits=logits, overhead=overhead)
    return sum(parts.values()), parts


def plan(shape, gpu_gb, seq, target_batch):
    options = product(["full", "lora", "qlora"], [False, True], ["adamw", "adamw_8bit"], [8, 4, 2, 1])
    for method, ckpt, optim, micro in options:
        total, parts = estimate(shape, method, seq, micro, ckpt, optim)
        if total <= gpu_gb * GB * 0.9:
            accum = max(1, target_batch // micro)
            return method, ckpt, optim, micro, accum, total, parts
    return None


if __name__ == "__main__":
    llama_8b = ModelShape(params=8.03e9, layers=32, hidden=4096, vocab=128256, lora_trainable=42e6)
    for gpu in (80, 24, 16):
        result = plan(llama_8b, gpu, seq=2048, target_batch=16)
        if result is None:
            print(f"{gpu} GB GPU: nothing fits, use a smaller model or more GPUs")
            continue
        method, ckpt, optim, micro, accum, total, parts = result
        print(f"{gpu} GB GPU: {method}, checkpointing={ckpt}, optim={optim}, "
              f"micro batch {micro} x accumulation {accum}, about {total / GB:.1f} GB")
        print("   " + ", ".join(f"{k} {v / GB:.1f}" for k, v in parts.items()))
```

```text
80 GB GPU: lora, checkpointing=False, optim=adamw, micro batch 4 x accumulation 4, about 58.9 GB
   weights 16.1, training_state 0.6, activations 36.5, logits 4.2, overhead 1.5
24 GB GPU: lora, checkpointing=True, optim=adamw, micro batch 1 x accumulation 16, about 20.0 GB
   weights 16.1, training_state 0.6, activations 0.8, logits 1.1, overhead 1.5
16 GB GPU: qlora, checkpointing=True, optim=adamw, micro batch 2 x accumulation 8, about 11.5 GB
   weights 5.7, training_state 0.6, activations 1.6, logits 2.1, overhead 1.5
```

Once the plan says QLoRA fits this is what the real training script looks like. It needs a CUDA GPU bitsandbytes access to the model and a train.jsonl file with a text field.

```python
import torch
from datasets import load_dataset
from peft import LoraConfig, get_peft_model, prepare_model_for_kbit_training
from transformers import (AutoModelForCausalLM, AutoTokenizer, BitsAndBytesConfig,
                          DataCollatorForLanguageModeling, Trainer, TrainingArguments)

model_id = "meta-llama/Llama-3.1-8B"

bnb_config = BitsAndBytesConfig(
    load_in_4bit=True,
    bnb_4bit_quant_type="nf4",
    bnb_4bit_use_double_quant=True,
    bnb_4bit_compute_dtype=torch.bfloat16,
)
tokenizer = AutoTokenizer.from_pretrained(model_id)
tokenizer.pad_token = tokenizer.eos_token
model = AutoModelForCausalLM.from_pretrained(model_id, quantization_config=bnb_config,
                                             device_map="auto")
model = prepare_model_for_kbit_training(model)
model = get_peft_model(model, LoraConfig(r=16, lora_alpha=32, lora_dropout=0.05,
                                         target_modules="all-linear", task_type="CAUSAL_LM"))
model.print_trainable_parameters()

data = load_dataset("json", data_files="train.jsonl")["train"]
data = data.map(lambda row: tokenizer(row["text"], truncation=True, max_length=2048),
                remove_columns=data.column_names)

args = TrainingArguments(
    output_dir="qlora-8b",
    per_device_train_batch_size=1,
    gradient_accumulation_steps=16,
    activation_checkpointing=True,
    activation_checkpointing_kwargs={"use_reentrant": False},
    optim="paged_adamw_8bit",
    learning_rate=2e-4,
    warmup_steps=20,
    lr_scheduler_type="cosine",
    num_train_epochs=1,
    bf16=True,
    logging_steps=10,
    save_strategy="epoch",
    report_to="none",
)

trainer = Trainer(model=model, args=args, train_dataset=data,
                  data_collator=DataCollatorForLanguageModeling(tokenizer, mlm=False))
trainer.train()
print(f"Peak GPU memory: {torch.cuda.max_memory_allocated() / 1e9:.1f} GB")
model.save_pretrained("qlora-8b/adapter")
```

### 7.2 Code explanation

- estimate splits memory into weights training state activations logits and overhead. Training state uses 14 bytes per trainable parameter with AdamW and 8 with 8-bit AdamW.
- Activations use a rough 34 bytes per token per hidden unit per layer without checkpointing. With checkpointing only layer inputs are kept plus one layer being recomputed.
- The logits line is often forgotten. A 128256 word vocabulary at 2048 tokens needs about 1 GB per sequence in float32.
- plan tries full fine-tuning LoRA and QLoRA in that order with checkpointing off or on and micro batch 8 down to 1. It picks the first setup that fits and sets accumulation to keep the effective batch at 16.
- The training script applies the plan: NF4 with double quantization all-linear LoRA activation checkpointing micro batch 1 accumulation 16 and paged_adamw_8bit.

### 7.3 Best coding practices

- Estimate memory before you launch and keep about 10 percent headroom for spikes.
- Run 20 steps with your longest sequence first because peak memory comes from the longest batch.
- Print torch.cuda.max_memory_allocated after a few steps and adjust micro batch and accumulation from the real number.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers PEFT and bitsandbytes: the standard QLoRA stack with BitsAndBytesConfig LoraConfig and TrainingArguments.
- TRL: SFTTrainer and other trainers that accept a peft_config for supervised and preference fine-tuning.
- Unsloth: optimised kernels for LoRA and QLoRA that lower memory use and speed up training on a single GPU.
- DeepSpeed and PyTorch FSDP: CPU offload and sharding when one GPU is not enough.

### 8.2 Frameworks

Axolotl LLaMA-Factory and torchtune wrap the same recipe in config files. You set the base model quantization LoRA rank checkpointing micro batch and accumulation in one place.

### 8.3 Tools

nvidia-smi shows overall memory. torch.cuda.max_memory_allocated and torch.cuda.memory_summary show what PyTorch actually used. The PyTorch memory snapshot tool shows which tensors filled memory at the moment of a crash.

### 8.4 When to use each

If bfloat16 LoRA fits use it since it is faster and simpler than QLoRA. If it does not fit switch to QLoRA. If QLoRA at micro batch 1 with checkpointing still does not fit shorten the sequence length or use CPU offload or FSDP across two GPUs. If none of that works pick a smaller model.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Fine-tune 7B to 13B models on one 16 GB or 24 GB GPU and 70B models on one 80 GB GPU.
- Each technique is well tested and supported by mainstream libraries.
- The output is a small adapter that is cheap to store and share.

### 9.2 Drawbacks

- Training is slower. 4-bit dequantization and checkpoint recomputation together often add 30 to 60 percent to step time.
- QLoRA can lose a little quality compared with bfloat16 LoRA on some tasks.
- Long sequence lengths still need a lot of activation memory even with checkpointing.

### 9.3 Trade-offs

You trade training speed and a little quality for the ability to fine-tune at all on cheap hardware. For most domain tasks that trade is clearly worth it.

### 9.4 Common mistakes

- Lowering micro batch to 1 but forgetting to raise gradient accumulation so the effective batch becomes tiny and training is noisy.
- Testing memory on short examples and crashing later on the longest ones.
- Turning on every trick at once without measuring which one actually helped.

---

## 10. Best Practices

### 10.1 Industry standards

A common starting config is NF4 with double quantization and bfloat16 compute. It uses all-linear LoRA at rank 16 and alpha 32 with checkpointing on. Training runs at micro batch 1 to 4 with an effective batch of 16 to 64 using paged_adamw_8bit and a learning rate near 2e-4.

### 10.2 Optimization techniques

Reach for techniques in order of saving per effort: QLoRA then checkpointing then micro batch and accumulation then 8-bit or paged optimizers then CPU offload or sharding.

### 10.3 Performance recommendations

Sort or bucket training examples by length and set a sensible maximum length. Padding every example to the longest one wastes both memory and time.

---

## 11. Real Company Usage

### 11.1 QLoRA paper

The 2023 QLoRA paper fine-tuned a 65B model on a single 48 GB GPU. It combined NF4 double quantization paged optimizers and LoRA and matched 16-bit fine-tuning on its benchmarks.

### 11.2 Answer.AI FSDP and QLoRA

In 2024 Answer.AI released an open source system combining FSDP and QLoRA. It trained a 70B model on two 24 GB consumer gaming GPUs.

### 11.3 DeepSpeed ZeRO-Offload

Microsoft's DeepSpeed ZeRO-Offload moves optimizer state and computation to the CPU. Its 2021 paper showed training models of over 13 billion parameters on a single GPU.

### 11.4 Gradient checkpointing research

The 2016 paper Training Deep Nets with Sublinear Memory Cost by Chen and colleagues introduced the recompute trade-off that gradient checkpointing uses in every major framework today.

### 11.5 Unsloth

Unsloth is an open source library focused on fast low memory LoRA and QLoRA fine-tuning on a single GPU. Its free notebooks run on small cloud GPUs.

### 11.6 Hugging Face PEFT

PEFT provides prepare_model_for_kbit_training and LoRA support for 4-bit models. These are the two building blocks of most single GPU QLoRA scripts.

### 11.7 Production architecture

A typical small team pipeline runs a memory plan and then a 20 step smoke test with the longest examples. A full QLoRA run follows with logging and evaluation. The adapter is merged into a 16-bit base and quantized for serving.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a memory planner for your own GPU and model. Then verify its estimates against a real run on a tiny model.

### 12.2 Step-by-step implementation

1. Extend tl3 with your GPU size your sequence length and the shape of the model you want.
2. Add an option for CPU offload of optimizer state and see how it changes the plan.
3. On any GPU run a small model with the suggested settings and compare peak memory with the estimate.
4. Write down which setting saved the most memory for your case.

### 12.3 Production-ready approach

A production approach keeps the planner and the training config in version control. It runs a short smoke test with the longest examples before every long run and logs peak memory and step time. It saves the adapter with its full config.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common failure is an out of memory error a few hundred steps in when a long example arrives. Others are bitsandbytes failing to load on an unsupported GPU or driver and loss becoming NaN when float16 compute is used on a GPU without bfloat16 support.

### 13.2 Debugging techniques

When a run hits out of memory read the budget lines in order. Is checkpointing actually on? Lower the micro batch and raise accumulation. Cap the sequence length. Then check for a large logits tensor or memory left over from evaluation.

### 13.3 Monitoring

Log GPU memory step time tokens per second and loss every few steps. A slow climb in memory usually means tensors are being kept by mistake such as storing losses without calling item.

### 13.4 Logging

Log the full config with every run: quantization settings LoRA rank and targets checkpointing micro batch accumulation optimizer sequence length and library versions.

### 13.5 Security

Keep training data on encrypted storage and do not upload private data to free notebook services without checking their terms. Load base models only from trusted publishers.

### 13.6 Cost optimization

A QLoRA run on one 24 GB GPU often costs a small fraction of renting multi GPU nodes for full fine-tuning. Start with a short run on a small data slice to make sure the setup and the data are right before paying for the full run.

---

## 14. Summary

### 14.1 Key takeaways

- Training memory has four lines: weights training state activations and overhead.
- QLoRA shrinks the weights and training state while checkpointing and small micro batches shrink activations.
- Gradient accumulation keeps the effective batch large when the micro batch is small.

### 14.2 Important points to remember

- Estimate first then smoke test with the longest examples then train.
- Use bfloat16 LoRA if it fits and QLoRA if it does not.
- The next module covers Training Fundamentals starting with epochs.

### 14.3 Quick revision

Training large models on limited GPUs means stacking 4-bit NF4 weights LoRA gradient checkpointing small micro batches with accumulation and memory efficient optimizers. Each one cuts a different line of the memory budget. With them an 8B model fine-tunes on a 16 GB GPU. The next module covers Training Fundamentals starting with epochs.

