# Flash Attention

*AI Engineer › Fine-Tuning › Training Infrastructure* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/flash-attention

The previous lesson covered gradient checkpointing trading compute for less activation memory. This final lesson in the module covers flash attention a specialized technique that dramatically reduces the memory needed to compute attention especially for long sequences.

![Standard attention storing a full matrix compared with flash attention computing in small chunks using far less memory and often faster too](../images/flash-attention/1785865591360-939032486.png)

*Instead of storing a full attention matrix it processes attention in small chunks using far less memory while often running faster.*

---

## 1. Introduction

### 1.1 What is it?

FlashAttention is a fast GPU implementation of exact attention introduced by Tri Dao and others in 2022. It computes the same softmax(QK^T / sqrt(d)) V result as normal attention. It never writes the full N by N score matrix to GPU main memory. Instead it loads small tiles of queries keys and values into the GPU's fast on chip memory. It computes attention for those tiles and combines the partial results with a running softmax.

It is exact. The output matches standard attention up to normal floating point rounding. It is not an approximation like sparse or linear attention.

### 1.2 Why does it exist?

For a sequence of N tokens attention builds an N by N score matrix for every head. At 8192 tokens that is 67 million scores per head. Standard implementations write this matrix to the GPU's high bandwidth memory (HBM) and read it back for softmax and again for the multiply with V. The GPU spends most of its time moving data rather than doing maths.

FlashAttention is IO aware. It keeps the work inside on chip SRAM which is far faster than HBM. Memory for attention becomes linear in sequence length instead of quadratic. Fewer memory reads make it faster too. Compute is still quadratic because every query still looks at every key.

### 1.3 Why should you learn it?

PyTorch's scaled_dot_product_attention uses a FlashAttention kernel on supported GPUs. Hugging Face models use it through attn_implementation. Long context fine-tuning on a single GPU is often only possible because of it. You need to know when it is active and what it requires so you do not silently lose its benefit.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A teacher totals marks for 60 students across 10 subjects. One way is to copy every mark onto a giant chart on the staffroom wall and walk back and forth to it. The other is to take one student's sheet to the desk and keep a running total in hand. Both give the same totals. The desk method avoids the slow walks. FlashAttention keeps the running total on the GPU's small fast desk instead of the big slow wall.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A legal tech startup in Delhi fine-tunes a model on 16000 token court judgments. With standard attention one sequence's score matrices alone need many gigabytes and the job crashes. With FlashAttention the score matrix is never stored. The same 24 GB GPU can now train on full length judgments and each step is also faster.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Gradient checkpointing from the previous lesson saves memory by recomputing whole layers. FlashAttention uses the same recompute idea inside one operation. In its backward pass it recomputes attention scores from Q and K instead of storing them. This saves memory and usually makes attention faster rather than slower.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Attention score matrix | The N by N matrix QK^T / sqrt(d) with one score for every query and key pair |
| HBM | High bandwidth memory. The GPU's main memory such as the 80 GB on an A100. Large but slow compared with SRAM |
| SRAM | Small on chip memory inside each GPU processor. Very fast but only a few hundred KB per processor |
| Tiling | Splitting Q K and V into blocks that fit in SRAM and processing one block at a time |
| Online softmax | Computing softmax block by block by tracking a running maximum and running sum |
| Kernel fusion | Doing matmul softmax and the second matmul in one GPU kernel so intermediate results never go to HBM |

### 3.2 Fundamental principles

Standard attention runs three separate steps. It writes the score matrix to HBM then reads it for softmax then writes the probabilities and reads them again for the multiply with V. FlashAttention fuses these into one kernel. Each block of scores lives only in SRAM and is thrown away after use.

The trick that makes this possible is online softmax. Softmax needs the maximum and the sum over the whole row. FlashAttention keeps a running maximum and sum. When a new block shows a larger maximum it rescales the earlier partial output by exp(old max minus new max). The final result is identical.

![Standard attention storing the full attention matrix compared with flash attention processing chunks without storing the full matrix](../images/flash-attention/1785865593157-499029984.png)

*This comparison is why flash attention scales so much better to long sequences than standard attention.*

### 3.3 Important components

- Tiling splits queries keys and values into blocks sized to fit in SRAM.
- Online softmax keeps a running maximum and sum per row so the row never needs to be stored whole.
- Kernel fusion keeps all intermediate values on chip and writes only the output and a small per row statistic to HBM.
- Recomputation in the backward pass rebuilds score blocks from Q and K instead of loading a stored matrix.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Split Q into row blocks and K and V into column blocks.
> - Load one Q block into SRAM and start a running max and sum for its rows.
> - For each K and V block compute the score tile and update the running max and sum.
> - Rescale the partial output and add the new tile's contribution.
> - After the last block divide by the running sum and write the output block to HBM.

### 4.2 Internal processing

Here is the online softmax idea in plain PyTorch on a CPU. It processes keys and values in blocks of 64 and never holds the full score matrix. A real FlashAttention kernel also splits the queries into blocks and runs everything inside SRAM but the maths is the same.

```python
import torch

def standard_attention(q, k, v):
    scores = (q @ k.T) / q.shape[-1] ** 0.5
    weights = torch.softmax(scores, dim=-1)
    return weights @ v, scores.numel()

def tiled_attention(q, k, v, block=64):
    n, d = q.shape
    out = torch.zeros_like(q)
    row_max = torch.full((n, 1), float("-inf"))
    row_sum = torch.zeros(n, 1)
    largest_tile = 0
    for start in range(0, n, block):
        kb = k[start:start + block]
        vb = v[start:start + block]
        scores = (q @ kb.T) / d ** 0.5
        largest_tile = max(largest_tile, scores.numel())
        new_max = torch.maximum(row_max, scores.max(dim=-1, keepdim=True).values)
        correction = torch.exp(row_max - new_max)
        p = torch.exp(scores - new_max)
        row_sum = row_sum * correction + p.sum(dim=-1, keepdim=True)
        out = out * correction + p @ vb
        row_max = new_max
    return out / row_sum, largest_tile

torch.manual_seed(0)
n, d = 1024, 64
q, k, v = torch.randn(n, d), torch.randn(n, d), torch.randn(n, d)

ref, full_scores = standard_attention(q, k, v)
tiled, tile_scores = tiled_attention(q, k, v)
print("max difference:", f"{(ref - tiled).abs().max().item():.1e}")
print("score values held at once, standard:", full_scores)
print("score values held at once, tiled:", tile_scores)

# Output:
# max difference: 3.7e-07
# score values held at once, standard: 1048576
# score values held at once, tiled: 65536
```

The tiled version matches standard attention to within float rounding. It holds 16 times fewer score values at once for this 1024 token example. The gap grows with sequence length.

![Query key and value vectors processed in small blocks using fast GPU memory combined without storing the full matrix same output with much less memory](../images/flash-attention/1785865594916-472972627.png)

*This flow is how flash attention achieves identical results to standard attention while using far less memory.*

### 4.3 Data flow

Standard attention memory grows with N squared because the score matrix is stored. FlashAttention stores only the output plus a running max and sum for each row so its extra memory grows with N. Doubling the context from 4096 to 8192 tokens makes the standard score matrix 4 times bigger. FlashAttention's extra memory only doubles.

![Full attention matrix growing quadratically with sequence length chunked processing avoiding ever storing it fully](../images/flash-attention/1785865596515-482476770.png)

*This is why flash attention's benefit becomes more dramatic as sequence length increases.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Inside each transformer layer the attention block calls one fused attention kernel instead of three separate operations. The rest of the layer is unchanged. Training on long sequences becomes possible because attention no longer stores N by N matrices.

![A transformer model with long sequences using flash attention memory usage staying manageable training on longer sequences becoming feasible](../images/flash-attention/1785865598127-716540541.png)

*This end-to-end view is why flash attention has become nearly universal in modern transformer implementations.*

### 5.2 Component interaction

- It builds on the attention mechanism from earlier in the course. FlashAttention changes how attention is computed not what it computes.
- It works alongside gradient checkpointing from the previous lesson. Checkpointing saves the remaining per layer activations.
- It needs fp16 or bf16 inputs which ties it to the BF16 lesson.
- The next module covers Distributed Training Techniques starting with data parallelism. Longer sequences per GPU from FlashAttention also mean less need to split sequences across GPUs.

### 5.3 Scalability considerations

Savings grow with sequence length. At 512 tokens the score matrix is small and the gain is modest. At 8000 tokens and beyond it decides whether training fits at all. For contexts that are too long even for one GPU teams add context or sequence parallelism which splits the sequence across GPUs.

### 5.4 Where it fits in production

Training frameworks and inference servers such as vLLM and Hugging Face Text Generation Inference use FlashAttention style kernels. Note that FlashAttention does not shrink the KV cache during generation. Techniques such as PagedAttention and grouped query attention handle that.

---

## 6. Examples

### 6.1 Beginner example

You rarely write attention kernels yourself. In PyTorch call scaled_dot_product_attention. It picks the fastest backend available. On a supported GPU with fp16 or bf16 inputs that is FlashAttention. On a CPU it uses a plain implementation but gives the same result.

```python
import torch
import torch.nn.functional as F

torch.manual_seed(0)
batch, heads, seq, head_dim = 2, 8, 512, 64
q = torch.randn(batch, heads, seq, head_dim)
k = torch.randn(batch, heads, seq, head_dim)
v = torch.randn(batch, heads, seq, head_dim)

out = F.scaled_dot_product_attention(q, k, v, is_causal=True)

mask = torch.ones(seq, seq, dtype=torch.bool).tril()
scores = (q @ k.transpose(-2, -1)) / head_dim ** 0.5
scores = scores.masked_fill(~mask, float("-inf"))
manual = torch.softmax(scores, dim=-1) @ v

print("output shape:", tuple(out.shape))
print("matches manual attention:", torch.allclose(out, manual, atol=1e-5))
print("score matrix the manual version stored:", tuple(scores.shape), f"{scores.numel() * 4 / 1e6:.1f} MB")

# Output:
# output shape: (2, 8, 512, 64)
# matches manual attention: True
# score matrix the manual version stored: (2, 8, 512, 512) 16.8 MB
```

The manual version had to store a 16.8 MB score tensor for just 512 tokens. With the flash backend on a GPU that tensor is never created.

### 6.2 Intermediate example

To be sure the flash kernel is used force the backend. If the inputs or GPU are not supported PyTorch raises an error instead of falling back silently. This needs a CUDA GPU with Ampere or newer architecture.

```python
import torch
import torch.nn.functional as F
from torch.nn.attention import SDPBackend, sdpa_kernel

q = torch.randn(1, 8, 4096, 64, device="cuda", dtype=torch.bfloat16)
k = torch.randn_like(q)
v = torch.randn_like(q)

with sdpa_kernel(SDPBackend.FLASH_ATTENTION):
    out = F.scaled_dot_product_attention(q, k, v, is_causal=True)
print(out.shape)
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team fine-tuning on long chat transcripts loads its model with the flash-attn package backend. FlashAttention 2 needs an Ampere or newer GPU and fp16 or bf16 weights.

```python
import torch
from transformers import AutoModelForCausalLM

model = AutoModelForCausalLM.from_pretrained(
    "Qwen/Qwen2.5-0.5B",
    dtype=torch.bfloat16,
    attn_implementation="flash_attention_2",
    device_map="cuda",
)
print(model.config._attn_implementation)
```

Without the flash-attn package installed use attn_implementation="sdpa" which is the default in recent Transformers versions and still uses PyTorch's built in flash kernel when it can.

---

## 7. Code Implementation

### 7.1 Complete implementation

The earlier illustration said flash attention memory depends only on chunk size. That is wrong because the output itself grows with sequence length. This version estimates real bytes per head in bf16 for the score matrix in standard attention versus the extra memory FlashAttention needs.

```python
def standard_scores_mb(seq_len, bytes_per_value=2):
    return seq_len * seq_len * bytes_per_value / 1e6

def flash_extra_mb(seq_len, bytes_per_stat=4):
    return seq_len * bytes_per_stat / 1e6

if __name__ == "__main__":
    for seq_len in [512, 2048, 8192, 32768]:
        std = standard_scores_mb(seq_len)
        flash = flash_extra_mb(seq_len)
        print(f"{seq_len:>6} tokens: standard scores {std:9.1f} MB per head, flash extra {flash:.3f} MB per head")

# Output:
#    512 tokens: standard scores       0.5 MB per head, flash extra 0.002 MB per head
#   2048 tokens: standard scores       8.4 MB per head, flash extra 0.008 MB per head
#   8192 tokens: standard scores     134.2 MB per head, flash extra 0.033 MB per head
#  32768 tokens: standard scores    2147.5 MB per head, flash extra 0.131 MB per head
```

### 7.2 Code explanation

- standard_scores_mb counts the N by N score matrix stored in bf16 for one head of one sequence. A 32 layer model with 32 heads multiplies this by 1024.
- flash_extra_mb counts the per row log sum exp value that FlashAttention saves for the backward pass. It grows linearly.
- At 32768 tokens standard attention would need over 2 GB per head just for scores while FlashAttention needs a fraction of a megabyte extra.

### 7.3 Best coding practices

- Call torch.nn.functional.scaled_dot_product_attention instead of writing softmax(QK^T)V yourself.
- Use fp16 or bf16 inputs on Ampere or newer GPUs. FlashAttention kernels do not run on fp32 inputs.
- Pass is_causal=True for decoder models instead of building a full mask tensor. A custom dense mask can force a slower backend.
- Pin the flash-attn package version to one that has a prebuilt wheel for your CUDA and PyTorch versions.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The flash-attn package from Dao AI Lab with FlashAttention 2 and FlashAttention 3 for Hopper GPUs.
- PyTorch scaled_dot_product_attention with flash memory efficient cuDNN and math backends.
- Hugging Face Transformers through attn_implementation set to sdpa or flash_attention_2.
- xFormers from Meta with memory efficient attention kernels.

### 8.2 Frameworks

vLLM SGLang and Text Generation Inference use FlashAttention style kernels for serving. Training stacks such as TRL Axolotl and Unsloth enable them by default when the hardware allows.

### 8.3 Tools

Use the sdpa_kernel context manager to force a backend and confirm it works. Check model.config._attn_implementation in Transformers. Use torch.cuda.max_memory_allocated() and the PyTorch profiler to see whether a flash kernel appears in the trace.

### 8.4 When to use each

| Situation | Choice |
|---|---|
| Ampere or newer GPU with fp16 or bf16 | FlashAttention through sdpa or flash_attention_2 |
| H100 GPUs and the flash-attn package | FlashAttention 3 if your stack supports it |
| T4 or V100 GPU | sdpa which falls back to the memory efficient backend |
| CPU or fp32 debugging | sdpa math backend or eager attention |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Attention memory becomes linear in sequence length instead of quadratic.
- It is usually 2 to 4 times faster than unfused attention because it reads and writes far less HBM.
- Results are exact so model quality is unchanged.
- It is a drop in change through sdpa or a single model loading argument.

### 9.2 Drawbacks

- Compute is still quadratic in sequence length. Very long contexts still take a long time.
- FlashAttention 2 needs Ampere or newer GPUs and fp16 or bf16 inputs.
- The flash-attn package must match your CUDA and PyTorch versions and building it from source is slow.
- Some custom attention masks or biases are not supported and force a slower path.

### 9.3 Trade-offs

There is little to trade away on supported hardware. The main cost is setup and compatibility work. That is why PyTorch's built in sdpa is a good default. It gives most of the benefit with no extra install.

### 9.4 Common mistakes

- Expecting FlashAttention to shrink the KV cache at inference. It does not.
- Loading a model in fp32 with flash_attention_2. Transformers warns or errors because the kernel needs fp16 or bf16.
- Passing padded batches with large attention masks. Packing sequences without padding works better with flash kernels.
- Thinking it changes the model. It is the same maths so a model trained with it can be served without it.

---

## 10. Best Practices

### 10.1 Industry standards

Using a fused attention kernel is now the default in PyTorch Transformers and every major serving engine. Writing attention as separate matmul and softmax calls is only done for teaching or debugging.

### 10.2 Optimization techniques

Combine FlashAttention with bf16 gradient checkpointing and sequence packing. Packing several short examples into one sequence with correct boundaries avoids wasted compute on padding. Transformers supports this with DataCollatorWithFlattening.

### 10.3 Performance recommendations

Benchmark a few hundred steps with eager sdpa and flash_attention_2. Measure tokens per second and peak memory. On short sequences the difference may be small. On long sequences it is large.

---

## 11. Real Company Usage

### 11.1 Stanford and Princeton research

FlashAttention was published in 2022 by Tri Dao and colleagues at Stanford. FlashAttention 2 followed in 2023 and FlashAttention 3 for Hopper GPUs in 2024. The code is open source in the Dao AI Lab flash-attention repository.

### 11.2 PyTorch

PyTorch 2.0 added scaled_dot_product_attention with a FlashAttention backend. Later versions updated it to FlashAttention 2 kernels. Any model that calls this function gets the benefit automatically on supported GPUs.

### 11.3 Meta

Meta's xFormers library provides memory efficient attention kernels. PyTorch's memory efficient sdpa backend is based on that work.

### 11.4 Hugging Face

Transformers supports attn_implementation values such as eager sdpa and flash_attention_2. Its documentation lists which model architectures support FlashAttention.

### 11.5 vLLM

The vLLM serving engine uses FlashAttention based kernels together with PagedAttention for its KV cache.

### 11.6 NVIDIA

NVIDIA's cuDNN library provides a fused flash style attention kernel that PyTorch exposes as the cuDNN sdpa backend. NVIDIA's Transformer Engine also offers fused attention.

### 11.7 Production architecture

A typical stack loads the model in bf16 with sdpa or flash_attention_2. It packs training sequences to avoid padding and combines this with gradient checkpointing. At serving time an engine such as vLLM uses its own flash style kernels.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an attention benchmark. It compares manual attention the tiled online softmax version from section 4.2 and PyTorch sdpa on outputs and memory across sequence lengths.

### 12.2 Step-by-step implementation

1. Reuse standard_attention and tiled_attention from section 4.2 and add sdpa from section 6.1.
2. Run them for sequence lengths 256 512 1024 and 2048 and check that all outputs match with torch.allclose.
3. Record the largest score tensor each version holds.
4. On a GPU time each version with torch.cuda.synchronize() and record peak memory.
5. Plot memory against sequence length and note which curve is quadratic.

### 12.3 Production-ready approach

In production do not use your own kernel. Use sdpa or the flash-attn package. Add a startup check that logs the active attention implementation and fails if flash was requested but is not available.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Installing flash-attn fails or crashes on import because its CUDA build does not match PyTorch. Another bug is a silent fallback. Plain sdpa calls pick another backend without telling you if inputs are fp32 or the mask is unsupported. A third is wrong results from padding when a custom mask is passed incorrectly.

### 13.2 Debugging techniques

Wrap a call in sdpa_kernel(SDPBackend.FLASH_ATTENTION). PyTorch then raises an error with the reason flash cannot be used. Check dtype device head dimension and mask. Compare outputs against the math backend on a small input.

### 13.3 Monitoring

Track tokens per second and peak memory per step. A sudden drop in speed after a library upgrade often means the flash path stopped being used.

### 13.4 Logging

Log the attention implementation the flash-attn PyTorch and CUDA versions and the GPU model for every run.

### 13.5 Security

Install flash-attn and other GPU kernel packages only from official sources such as PyPI or the project's GitHub releases. Prebuilt binary wheels run native code with full access to the machine so unofficial builds are a supply chain risk.

### 13.6 Cost optimization

Faster attention and lower memory let you train longer contexts on the same GPU or use a cheaper GPU. For long context fine-tunes the speedup alone can cut GPU hours a lot.

---

## 14. Summary

### 14.1 Key takeaways

- FlashAttention computes exact attention with tiling and online softmax inside fast on chip memory.
- It never stores the N by N score matrix so attention memory becomes linear in sequence length.
- It is usually faster because it reads and writes far less GPU main memory. Compute is still quadratic.
- Use it through PyTorch sdpa or attn_implementation in Transformers on Ampere or newer GPUs with fp16 or bf16.

### 14.2 Important points to remember

- Force the backend with sdpa_kernel when you need to be sure it is active.
- It does not reduce the KV cache at inference.
- This is the last lesson of the Training Infrastructure module.
- The next module covers Distributed Training Techniques starting with data parallelism.

### 14.3 Quick revision

FlashAttention tiles Q K and V into on chip SRAM and uses online softmax so it never writes the full score matrix to GPU memory. It is exact. Memory becomes linear in sequence length and speed usually improves. Use it through sdpa or flash_attention_2 with fp16 or bf16 on Ampere or newer GPUs. The next module covers Distributed Training Techniques starting with data parallelism.

