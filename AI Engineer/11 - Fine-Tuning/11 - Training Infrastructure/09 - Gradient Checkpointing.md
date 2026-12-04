# Gradient Checkpointing

*AI Engineer › Fine-Tuning › Training Infrastructure* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/gradient-checkpointing

The previous lesson covered bf16 a stable reduced precision format. This lesson covers gradient checkpointing a technique that trades extra computation for a significant reduction in the activation memory a model needs during training.

![Forward pass activations mostly discarded and recomputed during the backward pass needing far less activation memory](../images/gradient-checkpointing/1785865501151-236190922.png)

*Gradient checkpointing discards most activations after the forward pass and recomputes them during the backward pass needing far less stored memory.*

---

## 1. Introduction

### 1.1 What is it?

During training the forward pass keeps intermediate outputs called activations. The backward pass needs them to compute gradients. Gradient checkpointing (also called activation checkpointing or activation recomputation) keeps only some of these activations. It throws the rest away and recomputes them from the nearest saved point when the backward pass needs them.

The gradients you get are exactly the same as normal training. Only the memory and the time change. You use less memory and spend extra compute on a second forward pass through the checkpointed parts.

### 1.2 Why does it exist?

Activation memory grows with the number of layers the batch size and the sequence length. For a transformer fine-tune with long sequences activations often take more memory than the weights themselves. In 2016 Chen and others showed that by saving activations only at about the square root of n points in an n layer network memory drops from order n to order square root of n. The price is roughly one extra forward pass.

### 1.3 Why should you learn it?

It is one of the first switches people flip when a fine-tune hits CUDA out of memory. In Hugging Face it is one line. Knowing what it really does helps you decide when the 20 to 40 percent slowdown is worth it. It also helps you fix the common errors it causes with LoRA and with the KV cache. It builds on the VRAM Management lesson earlier in this module where activations were one of the main memory consumers.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> On a long road trip from Delhi to Mumbai you do not photograph every kilometre. You save a photo at every big city. If someone later asks what the road looked like near Udaipur you start from the Udaipur photo and drive that small stretch again. Gradient checkpointing saves activations at a few points and replays only the short stretch it needs.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team in Pune fine-tunes a 1.5B model on a single 24 GB GPU. With batch size 16 and 2048 token sequences the job crashes with CUDA out of memory. The weights and optimizer states fit. The activations do not. Turning on gradient checkpointing lets the same batch fit at the cost of about a third more time per step. That is cheaper than renting a bigger GPU.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The VRAM Management lesson split training memory into weights gradients optimizer states and activations. BF16 from the previous lesson shrinks all of them by half compared with fp32. Gradient checkpointing goes further on activations only. It can cut them by 5 to 10 times in deep models.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Activation | An intermediate output computed in the forward pass and normally kept for the backward pass |
| Checkpoint | An activation that is kept so later activations can be recomputed from it |
| Segment | A group of layers between two checkpoints that is recomputed as one unit |
| Recomputation | Running a segment's forward pass again during the backward pass |
| Reentrant and non-reentrant | Two implementations inside torch.utils.checkpoint. PyTorch recommends use_reentrant=False |
| Selective recomputation | Recomputing only cheap but memory heavy parts such as attention scores instead of whole layers |

### 3.2 Fundamental principles

Normal training keeps every activation until the backward pass uses it. Peak activation memory is therefore proportional to the number of layers. With checkpointing you keep only the inputs of each segment. During the backward pass one segment at a time is recomputed and then freed.

So peak activation memory is about the number of checkpoints plus one segment's worth of activations. With n layers split into k segments that is roughly k plus n divided by k layers. This is smallest when k is near the square root of n.

![Normal training storing every activation for the backward pass compared with checkpointing storing few and recomputing the rest when needed](../images/gradient-checkpointing/1785865503026-552073328.png)

*This comparison is the trade-off gradient checkpointing makes sacrificing some compute time for major memory savings.*

### 3.3 Important components

- Checkpoints are the sparse set of activations that are kept. In Hugging Face models each transformer layer's input is a checkpoint.
- Recomputation happens inside the backward pass one segment at a time. Only that segment's activations are alive at once.
- RNG state is saved with each checkpoint. With preserve_rng_state=True dropout produces the same mask when a segment is recomputed so gradients stay exact.
- The compute and memory trade-off is the central idea. Fewer checkpoints save more memory but need longer recomputation.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The forward pass runs through the model.
> - Only a few checkpoint activations get saved.
> - The backward pass recomputes missing activations as needed.
> - Gradients get computed with much less stored memory.

### 4.2 Internal processing

In PyTorch you wrap a function with torch.utils.checkpoint.checkpoint. In the forward pass it runs the function without keeping its intermediate tensors and stores only the inputs. In the backward pass it runs the function again with gradients enabled and then backpropagates through it. With use_reentrant=False this works even when inputs do not require gradients and it supports nested checkpoints.

```python
import torch
import torch.nn as nn
from torch.utils.checkpoint import checkpoint

class TwoLayer(nn.Module):
    def __init__(self):
        super().__init__()
        self.block1 = nn.Sequential(nn.Linear(64, 256), nn.ReLU(), nn.Linear(256, 64))
        self.block2 = nn.Sequential(nn.Linear(64, 256), nn.ReLU(), nn.Linear(256, 64))
        self.head = nn.Linear(64, 1)

    def forward(self, x):
        x = checkpoint(self.block1, x, use_reentrant=False)
        x = checkpoint(self.block2, x, use_reentrant=False)
        return self.head(x)

torch.manual_seed(0)
model = TwoLayer()
x = torch.randn(32, 64)
loss = model(x).pow(2).mean()
loss.backward()
print("loss:", round(loss.item(), 4))
print("grad shape of block1 first layer:", tuple(model.block1[0].weight.grad.shape))

# Output:
# loss: 0.0007
# grad shape of block1 first layer: (256, 64)
```

Each block's internal activations such as the 256 wide hidden layer are not stored. Only the 64 wide inputs to block1 and block2 are kept.

![The forward pass saving only a few checkpoint activations backward pass recomputing missing ones gradients computed with much less stored memory](../images/gradient-checkpointing/1785865504579-76633768.png)

*This flow is how gradient checkpointing reduces activation memory while still producing correct gradients.*

### 4.3 Data flow

Forward: input goes through segment 1 and its output is saved as checkpoint 1. Internal activations are dropped. The same happens for every segment. Backward: the gradient arrives at the last segment. Its forward is rerun from the last checkpoint and gradients are computed through it. Then those activations are freed and the process moves one segment back.

Total compute is one normal forward plus about one more forward for the recomputed segments plus the normal backward. Since a backward pass costs about twice a forward pass a full extra forward adds roughly 33 percent. In practice teams see about 20 to 40 percent slower steps.

![The core trade-off of less memory used for activations in exchange for more compute needed for recomputation](../images/gradient-checkpointing/1785865506203-868234545.png)

*This is the balance to weigh when deciding whether gradient checkpointing is worth enabling for a specific training job.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A 24 layer transformer is fine-tuned with checkpointing on every layer. Only each layer's input is kept during the forward pass. During the backward pass each layer is recomputed just before its gradient is needed. Activation memory drops so a larger batch or longer sequence fits in the same VRAM.

![A deep model with gradient checkpointing enabled activation memory dropping significantly larger batch size or model fitting in VRAM](../images/gradient-checkpointing/1785865507949-846277366.png)

*This end-to-end view is how gradient checkpointing fits into the broader memory optimization toolkit covered throughout this course.*

### 5.2 Component interaction

- It builds on VRAM Management earlier in this module which named activations as one of the main memory consumers.
- It combines with bf16 from the previous lesson. BF16 halves each activation and checkpointing reduces how many are kept.
- The next lesson covers flash attention. It avoids storing the large attention score matrix and recomputes it in the backward pass which is the same recompute idea applied inside one operation.
- FSDP and DeepSpeed in the next module offer activation checkpointing wrappers that work together with sharding.

### 5.3 Scalability considerations

Savings grow with depth batch size and sequence length because all three increase activation memory. For very long contexts even one layer's activations can be large. Then teams add selective recomputation or CPU offloading of checkpoints on top. DeepSpeed and Unsloth both offer offloading options.

### 5.4 Where it fits in production

It is enabled by default in many LoRA and QLoRA fine-tuning recipes because those runs target small GPUs. For large pretraining runs on big clusters teams prefer selective recomputation so they lose less speed. It is a training only technique. Inference does not run a backward pass so it gains nothing.

---

## 6. Examples

### 6.1 Beginner example

The example in section 4.2 is the smallest useful case. Two blocks are wrapped with checkpoint so only their inputs are stored. Try removing the checkpoint calls. The loss and gradients stay the same.

### 6.2 Intermediate example

Measure the effect on a 16 block network. The script counts the bytes saved for backward using saved_tensors_hooks and counts how many times blocks run forward. It also checks that gradients match the normal run.

```python
import torch
import torch.nn as nn
from torch.utils.checkpoint import checkpoint_sequential

torch.manual_seed(0)
calls = 0

class Block(nn.Module):
    def __init__(self, dim):
        super().__init__()
        self.net = nn.Sequential(nn.Linear(dim, 4 * dim), nn.GELU(), nn.Linear(4 * dim, dim))

    def forward(self, x):
        global calls
        calls += 1
        return x + self.net(x)

def run(model, x, segments=None):
    global calls
    calls = 0
    saved = 0

    def pack(t):
        nonlocal saved
        saved += t.numel() * t.element_size()
        return t

    model.zero_grad()
    with torch.autograd.graph.saved_tensors_hooks(pack, lambda t: t):
        if segments is None:
            out = model(x)
        else:
            out = checkpoint_sequential(model, segments, x, use_reentrant=False)
    out.pow(2).mean().backward()
    grad = model[0].net[0].weight.grad.clone()
    return saved / 1e6, calls, grad

model = nn.Sequential(*[Block(256) for _ in range(16)])
x = torch.randn(512, 256)

base_mb, base_calls, base_grad = run(model, x)
print(f"no checkpointing: saved {base_mb:.1f} MB, block forward calls {base_calls}")
for segments in [8, 4]:
    mb, n, grad = run(model, x, segments)
    same = torch.allclose(grad, base_grad, atol=1e-6)
    print(f"{segments} segments: saved {mb:.1f} MB, block forward calls {n}, same gradients {same}")

# Output:
# no checkpointing: saved 108.0 MB, block forward calls 16
# 8 segments: saved 17.3 MB, block forward calls 30, same gradients True
# 4 segments: saved 28.8 MB, block forward calls 28, same gradients True
```

With 8 segments saved activations drop from 108 MB to 17.3 MB and blocks run 30 times instead of 16. The last segment is not recomputed by checkpoint_sequential so the count is 16 plus 14. With 4 segments fewer blocks rerun but the last segment is larger so more memory is kept. Gradients are the same in every case.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team fine-tuning a 0.5B model with the Hugging Face Trainer turns on checkpointing and disables the KV cache which is not used in training and conflicts with checkpointing. This lets them move from batch size 4 to 16 on the same GPU.

```python
from transformers import AutoModelForCausalLM, TrainingArguments

model = AutoModelForCausalLM.from_pretrained("Qwen/Qwen2.5-0.5B")
model.activation_checkpointing_enable(activation_checkpointing_kwargs={"use_reentrant": False})
model.config.use_cache = False

args = TrainingArguments(
    output_dir="out",
    per_device_train_batch_size=16,
    gradient_accumulation_steps=1,
    activation_checkpointing=True,
    activation_checkpointing_kwargs={"use_reentrant": False},
    bf16=True,
)
```

Transformers 5 renamed the feature to activation checkpointing. Older code calls model.gradient_checkpointing_enable() and passes gradient_checkpointing=True to TrainingArguments. Those names still work as deprecated aliases with a warning and will be removed in version 6. Use the new names in new code and the old ones only if you are pinned to Transformers 4.

If you train with LoRA using the older reentrant mode also call model.enable_input_require_grads(). Otherwise frozen embeddings give inputs with no gradient and the LoRA weights receive no gradient. PEFT's prepare_model_for_kbit_training does this for you.

---

## 7. Code Implementation

### 7.1 Complete implementation

A common mistake is to count only the stored checkpoints and forget the segment that must be rebuilt during the backward pass. This version models peak activation memory and extra compute for every segment count. It shows why about square root of n segments is the sweet spot.

```python
import math

def peak_activation_units(num_layers, segments):
    layers_per_segment = math.ceil(num_layers / segments)
    return segments + layers_per_segment

def recompute_fraction(num_layers, segments):
    layers_per_segment = math.ceil(num_layers / segments)
    recomputed_layers = num_layers - layers_per_segment
    return recomputed_layers / num_layers

if __name__ == "__main__":
    num_layers = 48
    print(f"no checkpointing: {num_layers} units, 0% extra forward")
    for segments in [2, 4, 7, 12, 24]:
        peak = peak_activation_units(num_layers, segments)
        extra = 100 * recompute_fraction(num_layers, segments)
        print(f"{segments:>2} segments: about {peak} units, {extra:.0f}% extra forward")

# Output:
# no checkpointing: 48 units, 0% extra forward
#  2 segments: about 26 units, 50% extra forward
#  4 segments: about 16 units, 75% extra forward
#  7 segments: about 14 units, 85% extra forward
# 12 segments: about 16 units, 92% extra forward
# 24 segments: about 26 units, 96% extra forward
```

### 7.2 Code explanation

- peak_activation_units counts one stored input per segment plus the layers of one segment alive during recomputation. One unit is one layer's activations.
- recompute_fraction follows checkpoint_sequential which does not recompute the last segment.
- The output shows memory is lowest near 7 segments which is close to the square root of 48. Using more segments increases memory again and costs more compute.

### 7.3 Best coding practices

- Use model.activation_checkpointing_enable() in Hugging Face (gradient_checkpointing_enable() in Transformers 4) or torch.utils.checkpoint in plain PyTorch instead of writing your own recompute logic.
- Always pass use_reentrant=False explicitly. PyTorch recommends it and warns when the argument is left out.
- Set model.config.use_cache = False during training. The KV cache is for generation and conflicts with checkpointing.
- Checkpoint whole repeated blocks such as transformer layers. Do not wrap tiny operations because the bookkeeping costs more than it saves.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch torch.utils.checkpoint with checkpoint and checkpoint_sequential plus apply_activation_checkpointing for FSDP models.
- Hugging Face Transformers with model.activation_checkpointing_enable() and the activation_checkpointing=True Trainer flag. Transformers 4 calls them gradient_checkpointing_enable() and gradient_checkpointing=True.
- JAX with jax.checkpoint also known as jax.remat.
- DeepSpeed and Megatron-LM with activation checkpointing and selective recomputation options.

### 8.2 Frameworks

Hugging Face Trainer TRL Axolotl LLaMA-Factory and Unsloth all expose a gradient checkpointing flag. Unsloth also offers an offloaded mode that moves checkpoints to CPU memory. PyTorch Lightning supports it through the model code or FSDP strategy settings.

### 8.3 Tools

Use torch.cuda.max_memory_allocated() before and after enabling it to measure the real saving. torch.cuda.memory._record_memory_history() with the PyTorch memory visualiser shows which tensors are alive at the peak. Time a few hundred steps to measure the slowdown.

### 8.4 When to use each

| Situation | Choice |
|---|---|
| Out of memory and activations are the largest part | Enable full gradient checkpointing |
| Plenty of free VRAM | Leave it off because it only slows training |
| Large cluster where speed matters most | Selective recomputation of attention parts only |
| Still out of memory with checkpointing | Add CPU offloading of checkpoints or reduce sequence length or shard with FSDP |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Cuts activation memory sharply in deep models. Order n becomes about order square root of n with good segment choice.
- Gradients are mathematically identical to normal training so model quality does not change.
- Needs no change to the architecture. It is a wrapper or one flag.
- Lets you use larger batches or longer sequences on the same GPU.

### 9.2 Drawbacks

- Training steps get about 20 to 40 percent slower because segments run forward twice.
- It does not reduce memory for weights gradients or optimizer states.
- It can clash with features that keep state across the forward pass such as the KV cache.
- Reentrant mode needs an input that requires gradients which breaks frozen embedding setups like LoRA unless handled.

### 9.3 Trade-offs

You pay compute to save memory. If the memory saving lets you double the batch the extra compute is often paid back by better GPU utilisation. If you already fit comfortably it is pure slowdown.

### 9.4 Common mistakes

- Turning it on when activations are not the problem. If weights and optimizer states do not fit use LoRA quantisation or sharding instead.
- Leaving use_cache=True. Transformers then warns and disables the cache for you but the warning confuses many people.
- Using LoRA with reentrant checkpointing and no enable_input_require_grads. The loss does not go down because LoRA weights get no gradients.
- Checkpointing every small operation so recompute overhead grows with very little memory saved.

---

## 10. Best Practices

### 10.1 Industry standards

Checkpointing each transformer layer is the standard setting in fine-tuning recipes for small GPUs. Large pretraining runs often use selective recomputation as described in NVIDIA's 2022 paper Reducing Activation Recomputation in Large Transformer Models.

### 10.2 Optimization techniques

Combine it with bf16 LoRA or QLoRA and flash attention for the largest memory saving. If you have spare memory after enabling it increase the batch size and reduce gradient accumulation steps. That recovers some speed.

### 10.3 Performance recommendations

Measure tokens per second and peak memory with it on and off for 100 steps. Keep it on only if the memory saving lets you run something you could not run before or a larger batch that is faster overall.

---

## 11. Real Company Usage

### 11.1 Google

Google's JAX library provides jax.checkpoint also called jax.remat. Its documentation uses it to control which intermediate values are saved and which are recomputed.

### 11.2 NVIDIA

NVIDIA's Megatron-LM supports full and selective activation recomputation. Its 2022 paper showed that recomputing only attention parts saves most of the memory with far less overhead than full recomputation.

### 11.3 Meta

Meta maintains PyTorch which ships torch.utils.checkpoint and the apply_activation_checkpointing helper used with FSDP for large model training.

### 11.4 Hugging Face

Hugging Face Transformers exposes activation_checkpointing_enable() on supported models and an activation_checkpointing flag in TrainingArguments. Earlier versions used the gradient_checkpointing names. Its performance guide lists it as a main way to reduce memory.

### 11.5 Amazon

AWS SageMaker's model parallelism library documents activation checkpointing as a configurable option for large model training jobs.

### 11.6 Microsoft

Microsoft's DeepSpeed has an activation checkpointing section in its config with options such as partition_activations and cpu_checkpointing.

### 11.7 Production architecture

A typical fine-tuning pipeline loads the model in bf16. It enables layer wise gradient checkpointing with use_reentrant=False and disables the KV cache. It then picks the largest batch that fits. The setting is stored in the run config so results can be reproduced.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a memory planner. It takes a small transformer like model and reports saved activation memory step time and gradient equality for no checkpointing and for different segment counts.

### 12.2 Step-by-step implementation

1. Start from the script in section 6.2 and replace the MLP blocks with nn.TransformerEncoderLayer blocks.
2. Add a timer around each run and repeat each run 5 times to get a stable average.
3. Try segment counts 1 2 4 and close to the square root of the number of layers.
4. On a GPU also record torch.cuda.max_memory_allocated() after torch.cuda.reset_peak_memory_stats().
5. Print a table and pick the setting with the best memory saving per percent of slowdown.

### 12.3 Production-ready approach

In production turn on checkpointing through the framework flag. Log peak memory and tokens per second for the first few hundred steps. Then raise the batch size to use the freed memory. Keep a test that compares one step's gradients with and without checkpointing on a tiny model.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The loss does not change when training LoRA with checkpointing. This usually means reentrant mode with inputs that do not require gradients. PyTorch warns that none of the inputs have requires_grad=True. Fix it with use_reentrant=False or model.enable_input_require_grads(). Another bug is custom code that changes state inside a checkpointed function such as appending to a list. That code runs twice.

### 13.2 Debugging techniques

Run one step on a tiny model with and without checkpointing and compare gradients with torch.allclose. Check that LoRA parameters have non zero .grad after backward. Read all warnings from the first step because PyTorch and Transformers both explain misconfigurations there.

### 13.3 Monitoring

Track peak GPU memory and tokens per second. Expect memory to drop and step time to rise by about a fifth to two fifths. A much larger slowdown suggests too many small checkpoints or CPU offloading.

### 13.4 Logging

Log whether checkpointing was on the reentrant setting and the batch size it allowed. Without this two runs with the same hyperparameters can show very different speeds and nobody knows why.

### 13.5 Security

Checkpointing has no direct security impact. The real risk is code inside a checkpointed function with side effects such as logging data or sending metrics. It runs twice and can duplicate records. Keep checkpointed functions pure.

### 13.6 Cost optimization

Checkpointing can let a job fit on a 24 GB GPU instead of an 80 GB one. Rental prices differ several times between those classes so a 30 percent slower run on a cheaper GPU is often much cheaper overall. Compare cost per run not cost per hour.

---

## 14. Summary

### 14.1 Key takeaways

- Gradient checkpointing keeps only some activations and recomputes the rest during the backward pass.
- Gradients are identical. Memory falls and step time rises by roughly 20 to 40 percent.
- Peak activation memory is about checkpoints plus one segment and is lowest near the square root of the layer count.
- It only helps activation memory not weights gradients or optimizer states.

### 14.2 Important points to remember

- Use use_reentrant=False and set use_cache=False in training.
- With LoRA in reentrant mode call enable_input_require_grads().
- Turn it on only when activations are what does not fit.
- The next lesson covers flash attention which computes attention without storing the full attention score matrix.

### 14.3 Quick revision

Gradient checkpointing saves activations at a few checkpoints and recomputes each segment during the backward pass. It gives exact gradients with much less activation memory for about one extra forward pass. Use the framework flag with use_reentrant=False and no KV cache. The next lesson covers flash attention which computes attention without storing the full attention score matrix.

