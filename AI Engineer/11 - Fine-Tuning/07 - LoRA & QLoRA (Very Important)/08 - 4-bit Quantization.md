# 4-bit Quantization

*AI Engineer › Fine-Tuning › LoRA & QLoRA (Very Important)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/4-bit-quantization

The previous lesson covered quantization basics: low bit integers plus a scale. This lesson covers 4-bit quantization the most common low bit level for large language models. Each weight becomes one of only 16 possible values.

![Full precision weights compressed to just 16 possible values shrinking the model to about a quarter its size](../images/4-bit-quantization/1785863175896-494485365.png)

*This is exactly what 4-bit quantization does: it compresses each weight down to one of only 16 possible values shrinking the model dramatically.*

---

## 1. Introduction

### 1.1 What is it?

4-bit quantization stores each weight in 4 bits so it can take one of 2 to the power 4 equals 16 levels. Two weights are packed into one byte. Each small block of weights also stores a scale. With the usual block of 64 weights the real cost is about 4.5 bits per weight once the scales are counted.

### 1.2 Why does it exist?

8-bit halves the memory of a bfloat16 model but that is often not enough. A 70B model is still about 70 GB in 8-bit. In 4-bit it is about 35 to 40 GB which fits on a single 48 GB GPU. A 7B model drops from about 14 GB to under 4 GB. That leaves room on a consumer card for activations the KV cache and LoRA training.

### 1.3 Why should you learn it?

4-bit weights are what make QLoRA possible: the frozen base is stored in 4 bits while small LoRA adapters train in 16-bit. 4-bit formats such as GPTQ AWQ and GGUF Q4 are also the most common way to run open models locally and cheaply. You will meet 4-bit in almost every fine-tuning or deployment project.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Imagine marking exam scores on a scale of only 16 grades instead of exact marks out of 100. You save space and the grade still tells you roughly how each student did. You lose the difference between 71 and 74 though. 4-bit quantization keeps the rough value of each weight and loses fine detail.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A student team in Hyderabad wants to fine-tune a 7B model on a free cloud notebook GPU with 16 GB of memory. In bfloat16 the weights alone take about 15 GB and nothing else fits. Loaded in 4-bit the weights take under 5 GB. That leaves enough room for LoRA adapters optimizer state and activations.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The previous lesson showed that error grows as bits shrink and that small blocks protect against outliers. At 4 bits both effects matter a lot. With only 16 levels each level covers a wide range so block size and level placement decide whether the model still works.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| 4-bit quantization | Storing each weight as one of 16 levels in 4 bits |
| Level (code) | One of the 16 values a 4-bit weight can take such as minus 8 to 7 for INT4 |
| Block size | How many weights share one scale such as 64 in bitsandbytes or 128 in many GPTQ and AWQ models |
| Packing | Storing two 4-bit codes in one byte |
| Compute dtype | The precision such as bfloat16 that weights are dequantized to before each matrix multiply |
| INT4 FP4 NF4 | Three ways to place the 16 levels: evenly spaced integers a tiny float format and normal float levels |

### 3.2 Fundamental principles

8-bit gives 256 levels and 4-bit gives only 16. Each 4-bit step is about 16 times wider so the rounding error per weight is roughly 16 times larger. Blocks of 64 bring that error down a lot. One float32 scale per 64 weights adds 32 divided by 64 equals 0.5 bits per weight. That is why bitsandbytes 4-bit costs about 4.5 bits per weight. It is about 28 percent of bfloat16 rather than exactly a quarter.

![8-bit quantization with 256 possible values per number compared with 4-bit quantization with only 16 possible values](../images/4-bit-quantization/1785863178531-819902329.png)

*This comparison is exactly why 4-bit quantization saves so much more memory than 8-bit at the cost of coarser precision.*

### 3.3 Important components

- The 16 levels: evenly spaced for INT4. Floating point style for FP4. Spaced to match a normal distribution for NF4 in the next lesson.
- The per block scales that adapt the levels to each group of 64 to 128 weights.
- The kernels that unpack the codes and dequantize them to bfloat16 on the fly during each matrix multiply.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Split each weight matrix into blocks of 64 weights.
> - For each block compute the scale from its largest absolute value.
> - Map every weight to the nearest of the 16 levels and pack two codes per byte.
> - At run time unpack each block dequantize it to bfloat16 and run the normal matrix multiply.

### 4.2 Internal processing

The 4-bit weights are only a storage format. GPUs do the arithmetic in bfloat16 or float16. Every forward pass dequantizes the weights it needs and multiplies them with 16-bit activations. Memory drops by about 3.5 times. Speed can go up or down depending on how well the kernel hides the unpacking work.

![Original weight values mapped into 16 buckets stored using 4 bits model using about a quarter the memory](../images/4-bit-quantization/1785863180203-913409624.png)

*This flow is exactly how 4-bit quantization achieves such a large reduction in memory footprint.*

### 4.3 Data flow

4-bit weights cannot be trained directly because a small gradient step is far smaller than one quantization level and would be rounded away. That is why QLoRA keeps the 4-bit base frozen and puts all learning into 16-bit LoRA adapters. The NF4 and double quantization lessons explain the two tricks QLoRA uses to make that 4-bit base as accurate and small as possible.

![4-bit quantization fitting huge models on one GPU and enabling QLoRA fine-tuning](../images/4-bit-quantization/1785863181925-791541809.png)

*This is exactly why 4-bit quantization became so widely adopted since it turns previously impossible fine-tuning jobs into feasible ones.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A bfloat16 checkpoint is loaded and quantized block by block into packed 4-bit codes and scales. The model then runs on a single GPU for inference. For QLoRA LoRA adapters are attached on top of the frozen 4-bit layers.

![A large language model with 4-bit quantization applied fitting on a consumer GPU making fine-tuning or inference feasible](../images/4-bit-quantization/1785863183528-25345581.png)

*This end-to-end view is exactly why 4-bit quantization has become central to accessible large model fine-tuning.*

### 5.2 Component interaction

- The next lesson covers NF4 a 4-bit format whose 16 levels are placed to match how neural network weights are spread.
- Quantization basics from the previous lesson gave the scale rounding and granularity ideas used here.
- QLoRA the combination of a 4-bit frozen base with LoRA adapters is the main training use of 4-bit weights.

### 5.3 Scalability considerations

Absolute savings grow with model size. From bfloat16 to 4-bit saves about 10 GB on a 7B model about 25 GB on a 13B model and over 100 GB on a 70B model. Quality loss also tends to be smaller on larger models because they have more redundancy.

### 5.4 Where it fits in production

In production 4-bit is used two ways. For fine-tuning bitsandbytes loads the base in 4-bit for QLoRA. For serving teams use calibrated formats such as GPTQ or AWQ on GPUs and GGUF Q4 files on CPUs and laptops.

---

## 6. Examples

### 6.1 Beginner example

Quantize eight weights to INT4 with one absmax scale and pack them two per byte. The script then unpacks them to prove nothing was lost in packing.

```python
import torch

w = torch.tensor([0.12, 0.87, -0.45, 0.33, 0.99, -0.60, 0.05, -0.91])

scale = w.abs().max() / 7
q = torch.round(w / scale).clamp(-8, 7).to(torch.int8)
restored = q.float() * scale

print("4-bit codes (-8 to 7):", q.tolist())
print("restored:", [round(v, 3) for v in restored.tolist()])
print("max error:", round((w - restored).abs().max().item(), 4))

nibbles = (q + 8).to(torch.uint8)
packed = nibbles[0::2] | (nibbles[1::2] << 4)
print("8 weights packed into", packed.numel(), "bytes:", packed.tolist())

low = (packed & 0x0F).to(torch.int8) - 8
high = (packed >> 4).to(torch.int8) - 8
unpacked = torch.stack([low, high], dim=1).flatten()
print("unpack matches:", torch.equal(unpacked, q))
```

```text
4-bit codes (-8 to 7): [1, 6, -3, 2, 7, -4, 0, -6]
restored: [0.141, 0.849, -0.424, 0.283, 0.99, -0.566, 0.0, -0.849]
max error: 0.0614
8 weights packed into 4 bytes: [233, 165, 79, 40]
unpack matches: True
```

The error is much larger than in the int8 example from the previous lesson. Only 16 levels exist and the largest weight decides the step size. The 0.05 weight even rounds all the way to zero.

### 6.2 Intermediate example

Now compare int8 and int4 on a large set of weights that look like real model weights. Each is tried with one scale for the whole tensor and with blocks of 64. The script also counts the extra bits that the float32 scales cost.

```python
import torch

def quant_error(w, bits, block):
    qmax = 2 ** (bits - 1) - 1
    groups = w.view(-1, block)
    scale = groups.abs().amax(dim=1, keepdim=True) / qmax
    restored = torch.round(groups / scale).clamp(-qmax - 1, qmax) * scale
    return (groups - restored).pow(2).mean().sqrt().item()

torch.manual_seed(0)
w = torch.randn(4096 * 64) * 0.02

for bits in (8, 4):
    for block in (w.numel(), 64):
        label = "whole tensor" if block == w.numel() else f"blocks of {block}"
        extra = 32 / block
        print(f"int{bits} {label:13s} rms error {quant_error(w, bits, block):.6f}"
              f"  bits per weight {bits + extra:.3f}")
```

```text
int8 whole tensor  rms error 0.000212  bits per weight 8.000
int8 blocks of 64  rms error 0.000119  bits per weight 8.500
int4 whole tensor  rms error 0.003840  bits per weight 4.000
int4 blocks of 64  rms error 0.002155  bits per weight 4.500
```

At 4 bits the error is about 18 times larger than at 8 bits. Blocks of 64 cut the 4-bit error almost in half for an extra half bit per weight. Every practical 4-bit format makes that trade.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team fine-tunes a 70B model for their internal coding assistant. They load the base in 4-bit with bitsandbytes and train LoRA adapters on one 80 GB GPU instead of renting a multi GPU node. For serving they merge the adapter into a 16-bit copy of the base. Then they quantize the merged model to 4-bit AWQ for vLLM and check pass rates on their test suite before and after.

---

## 7. Code Implementation

### 7.1 Complete implementation

This script builds a small 4-bit linear layer. It splits the weight into blocks of 64 and stores packed codes plus float16 scales. It dequantizes on every forward pass just as real 4-bit kernels do.

```python
import torch
import torch.nn as nn


class FourBitLinear(nn.Module):
    def __init__(self, linear, block_size=64):
        super().__init__()
        w = linear.weight.detach()
        self.shape = w.shape
        groups = w.reshape(-1, block_size)
        scale = groups.abs().amax(dim=1, keepdim=True).clamp(min=1e-8) / 7
        codes = torch.round(groups / scale).clamp(-8, 7).to(torch.int16) + 8
        codes = codes.flatten().to(torch.uint8)
        self.register_buffer("packed", codes[0::2] | (codes[1::2] << 4))
        self.register_buffer("scale", scale.to(torch.float16))
        self.bias = linear.bias

    def dequantize(self):
        low = (self.packed & 0x0F).to(torch.float32) - 8
        high = (self.packed >> 4).to(torch.float32) - 8
        codes = torch.stack([low, high], dim=1).reshape(self.scale.shape[0], -1)
        return (codes * self.scale.float()).reshape(self.shape)

    def forward(self, x):
        return nn.functional.linear(x, self.dequantize(), self.bias)

    def nbytes(self):
        return self.packed.numel() + self.scale.numel() * 2


if __name__ == "__main__":
    torch.manual_seed(0)
    layer = nn.Linear(4096, 4096, bias=False)
    nn.init.normal_(layer.weight, std=0.02)
    q_layer = FourBitLinear(layer)

    x = torch.randn(8, 4096)
    with torch.no_grad():
        ref, got = layer(x), q_layer(x)

    bf16_bytes = layer.weight.numel() * 2
    rel_error = ((ref - got).norm() / ref.norm()).item()
    print(f"bf16 weight      {bf16_bytes / 2**20:.1f} MiB")
    print(f"4-bit + scales   {q_layer.nbytes() / 2**20:.1f} MiB")
    print(f"size ratio       {q_layer.nbytes() / bf16_bytes:.3f}")
    print(f"relative output error {rel_error:.3f}")
```

```text
bf16 weight      32.0 MiB
4-bit + scales   8.5 MiB
size ratio       0.266
relative output error 0.108
```

On a real GPU you never write this yourself. Transformers and bitsandbytes do it when you pass a BitsAndBytesConfig. The snippet below needs a CUDA GPU and the bitsandbytes package. fp4 is the bitsandbytes default 4-bit type. The next lesson switches it to nf4.

```python
import torch
from transformers import AutoModelForCausalLM, AutoTokenizer, BitsAndBytesConfig

model_id = "Qwen/Qwen2.5-7B-Instruct"

bnb_config = BitsAndBytesConfig(
    load_in_4bit=True,
    bnb_4bit_quant_type="fp4",
    bnb_4bit_compute_dtype=torch.bfloat16,
)

tokenizer = AutoTokenizer.from_pretrained(model_id)
model = AutoModelForCausalLM.from_pretrained(
    model_id,
    quantization_config=bnb_config,
    device_map="auto",
)

print(f"Weights in memory: {model.get_memory_footprint() / 1e9:.1f} GB")

inputs = tokenizer("Explain 4-bit quantization in one line.", return_tensors="pt").to(model.device)
output = model.generate(**inputs, max_new_tokens=40)
print(tokenizer.decode(output[0], skip_special_tokens=True))
```

### 7.2 Code explanation

- FourBitLinear stores two 4-bit codes per byte in packed and one float16 scale per 64 weights in scale.
- dequantize unpacks the codes shifts them back to the range minus 8 to 7 and multiplies each block by its scale.
- The stored size is 0.266 of bfloat16 because float16 scales add 0.25 bits per weight. bitsandbytes uses float32 scales so it pays 0.5 bits.
- The relative output error of about 11 percent comes from evenly spaced levels. NF4 in the next lesson reduces it by placing levels where weights actually are.
- get_memory_footprint in the GPU snippet reports how many bytes the loaded model uses so you can check the savings.

### 7.3 Best coding practices

- Use library kernels from bitsandbytes GPTQ AWQ or llama.cpp for real models and keep hand written code for learning.
- Set the compute dtype to bfloat16 on GPUs that support it so matrix multiplies run in 16-bit.
- Keep the 16-bit checkpoint. Re-quantize from it instead of converting one 4-bit format into another.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- bitsandbytes: 4-bit FP4 and NF4 loading through BitsAndBytesConfig with load_in_4bit set to true. It is used by QLoRA.
- GPTQ and AWQ: calibrated 4-bit methods usually with groups of 128 weights. They are widely used for GPU serving.
- llama.cpp GGUF: block 4-bit types such as Q4_0 and Q4_K_M for CPU and Apple Silicon inference.
- torchao: PyTorch native int4 weight only quantization.

### 8.2 Frameworks

Transformers loads all of these through quantization configs. PEFT and TRL train LoRA adapters on top of bitsandbytes 4-bit models. vLLM and TensorRT-LLM serve GPTQ and AWQ models with fast 4-bit kernels.

### 8.3 Tools

nvidia-smi and torch.cuda.max_memory_allocated show the real memory used. model.get_memory_footprint in Transformers reports the weight memory after loading.

### 8.4 When to use each

Use bitsandbytes 4-bit for QLoRA training. Use AWQ or GPTQ for fast 4-bit serving on GPUs. Use GGUF Q4 for laptops and CPUs. Stay at 8-bit or 16-bit when every bit of accuracy matters and memory allows.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- About 3.5 times less weight memory than bfloat16 including scales.
- Lets 7B to 13B models fine-tune on a single consumer GPU and 70B models fit on one large GPU.
- Large models usually lose only a little quality with good 4-bit formats.

### 9.2 Drawbacks

- Evenly spaced INT4 or FP4 levels lose noticeably more accuracy than 8-bit.
- 4-bit weights cannot be updated by gradients so training needs adapters such as LoRA.
- Dequantization work can make some 4-bit paths slower than bfloat16 for large batches.

### 9.3 Trade-offs

4-bit gives the biggest common memory saving at a real but usually acceptable accuracy cost. Good level placement and small blocks decide how small that cost is.

### 9.4 Common mistakes

- Assuming 4-bit means exactly a quarter of the memory and forgetting about block scales.
- Leaving bnb_4bit_compute_dtype at float32 which makes training slower and uses more memory.
- Trying to fully fine-tune a 4-bit model instead of training LoRA adapters on top of it.

---

## 10. Best Practices

### 10.1 Industry standards

For fine-tuning the common setup is 4-bit NF4 with double quantization and bfloat16 compute plus LoRA. That is the QLoRA recipe. For serving teams pick a calibrated 4-bit format and verify quality on their own test set.

### 10.2 Optimization techniques

Use blocks of 64 to 128 weights. Keep the embeddings and the output head in 16-bit since they are small and sensitive. bitsandbytes and most serving formats do this by default.

### 10.3 Performance recommendations

Check speed on your real batch sizes. 4-bit often speeds up single user generation because it moves fewer bytes. It can slow large batch throughput if the kernel is not optimised.

---

## 11. Real Company Usage

### 11.1 QLoRA paper

The 2023 QLoRA paper fine-tuned a 65B model on a single 48 GB GPU by storing the frozen base in 4 bits. It matched 16-bit fine-tuning quality on its benchmarks.

### 11.2 The case for 4-bit precision

A 2022 study by Tim Dettmers and Luke Zettlemoyer tested many bit widths and model sizes. It found that 4-bit weights with small blocks give the best accuracy for a fixed memory budget in zero shot use.

### 11.3 bitsandbytes

bitsandbytes provides the 4-bit layers that Transformers uses when you set load_in_4bit. It is the standard backend for QLoRA fine-tuning.

### 11.4 AWQ

AWQ from MIT researchers protects the most important weight channels using activation statistics. It won a best paper award at MLSys 2024 and is supported by vLLM and Transformers.

### 11.5 llama.cpp

llama.cpp popularised running 4-bit GGUF models on laptops and CPUs. Q4_K_M is one of the most popular quantization types for open models.

### 11.6 Hugging Face Hub

Many open models on the Hugging Face Hub are published in 4-bit GPTQ AWQ or GGUF versions next to the original 16-bit weights.

### 11.7 Production architecture

A typical pipeline keeps the 16-bit model as the master copy. It uses bitsandbytes 4-bit only during QLoRA training. It builds a separate calibrated 4-bit artifact for serving and evaluates it before release.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a 4-bit layer lab. Take the FourBitLinear class and measure how output error changes with block size and with different level placements.

### 12.2 Step-by-step implementation

1. Run FourBitLinear with block sizes 32 64 128 and 4096 and record size and relative error.
2. Swap the evenly spaced levels for a 16 entry lookup table and try a table with more levels near zero.
3. Replace every linear layer of a tiny Llama model and compare its logits with the original.
4. Write a short note on which block size you would choose and why.

### 12.3 Production-ready approach

A production approach uses bitsandbytes for QLoRA and a calibrated method such as AWQ or GPTQ for serving. It always evaluates the quantized model on task data before switching traffic.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is bitsandbytes failing to load because no CUDA GPU or matching build is present. Another is training in 4-bit with float32 compute dtype which wastes memory and time. A third is reading a 4-bit model's speed on batch size 1 and expecting the same at batch size 64.

### 13.2 Debugging techniques

If a 4-bit model underperforms compare it with the same model in 8-bit and bfloat16 on the same prompts. If 8-bit is fine and 4-bit is not try NF4 smaller blocks or a calibrated method such as AWQ.

### 13.3 Monitoring

Monitor quality metrics latency and GPU memory together for 4-bit deployments since a change in kernel or library version can affect all three.

### 13.4 Logging

Log the 4-bit format block size compute dtype and library versions with every training run and every served model.

### 13.5 Security

Load quantized checkpoints only from trusted sources and prefer safetensors. A 4-bit file is still a full model and can carry hidden behaviour like any other.

### 13.6 Cost optimization

4-bit weights often let you drop to a smaller GPU class or run more replicas per GPU. For many teams that is the single largest saving on both fine-tuning and serving bills.

---

## 14. Summary

### 14.1 Key takeaways

- 4-bit quantization stores each weight as one of 16 levels with one scale per small block.
- With blocks of 64 and float32 scales the real cost is about 4.5 bits per weight.
- 4-bit weights are dequantized to bfloat16 for every matrix multiply and stay frozen during QLoRA training.

### 14.2 Important points to remember

- Use small blocks and bfloat16 compute and keep the 16-bit master checkpoint.
- Validate quality on your own task since 4-bit loses more than 8-bit.
- The next lesson covers NF4 a 4-bit format whose levels are placed for normally distributed weights.

### 14.3 Quick revision

4-bit quantization stores weights as 16 levels plus block scales and cuts weight memory to about 28 percent of bfloat16. It makes QLoRA and cheap local inference possible at a modest accuracy cost. The next lesson covers NF4 quantization a smarter 4-bit format built for neural network weights.

