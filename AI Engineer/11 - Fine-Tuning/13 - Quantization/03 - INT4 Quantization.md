# Int4 Quantization

*AI Engineer › Fine-Tuning › Quantization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/int4-quantization

The previous lesson covered int8 quantization which keeps 256 levels per scale. This lesson covers int4 quantization which keeps only 16. That cuts weight memory to about a quarter of bf16 but simple rounding with one scale per tensor loses too much accuracy. Int4 therefore depends on small groups with their own scales and on smarter methods covered in the next lessons.

![32-bit floating point weights compressed to just 16 possible values using about an eighth the original memory](../images/int4-quantization/1785868727005-728503146.png)

*This is exactly what int4 quantization does: it compresses each weight into just 16 possible values shrinking the model to roughly an eighth its original memory footprint.*

---

## 1. Introduction

### 1.1 What is it?

Int4 quantization stores each weight as a 4 bit integer with 16 possible values (0 to 15 unsigned or −8 to 7 signed). Two weights are packed into one byte. Every small group of weights usually 32 64 or 128 of them gets its own scale and often its own zero point. In LLM serving int4 is almost always weight-only (W4A16). Weights are unpacked and dequantized to bf16 inside the kernel and activations stay in 16 bit.

### 1.2 Why does it exist?

Int4 exists because memory decides which model you can run. A 70B model needs 140 GB in bf16 and 70 GB in int8 but only about 36 to 40 GB in int4 with group scales which fits on one 48 GB or 80 GB GPU. An 8B model drops to about 5 GB and runs on a laptop GPU. For token by token generation fewer bytes per weight also means more tokens per second.

### 1.3 Why should you learn it?

Int4 is the most common format for running open LLMs locally and on smaller GPUs. Most AWQ GPTQ and GGUF Q4 models are int4 variants. Understanding group size zero points and packing lets you read model cards correctly and pick between versions such as Q4_K_M AWQ and GPTQ-Int4.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A tailor who stocks only 16 shirt sizes for a whole city will fit many people badly. If instead each locality gets its own 16 sizes chosen from the people who live there almost everyone gets a good fit with the same 16 labels. Int4 groups work this way: each group of 128 weights gets its own 16 levels.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Hyderabad company wants to run a 32B coding assistant for its developers on one 48 GB GPU. In bf16 the weights need 64 GB. In int8 they need 32 GB and leave little space for the KV cache. In int4 with group size 128 they need about 17 GB which leaves room for long code files in the KV cache.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Int8 from the previous lesson is very safe but only halves memory. Int4 halves it again but 16 levels are so few that per group scales and calibrated methods like GPTQ and AWQ become necessary for good quality.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Int4 | A 4 bit integer with 16 levels. Two values fit in one byte |
| Group size | How many consecutive weights share one scale and zero point. 128 is the most common choice |
| Packing | Storing two 4 bit values in one byte (or eight in a 32 bit word) so the memory saving is real |
| W4A16 | Weights in int4 and activations in 16 bit. The usual int4 setup for LLMs |
| Round to nearest (RTN) | Plain rounding of each weight to the nearest level with no calibration |
| Calibration | Using a few hundred sample inputs to choose scales or adjust weights so that layer outputs change as little as possible |
| NF4 | A 4 bit format whose 16 levels follow a normal distribution. Used by QLoRA through bitsandbytes |
| FP4 formats | 4 bit floating point formats such as MXFP4 and NVFP4 with hardware support on NVIDIA Blackwell GPUs |

### 3.2 Fundamental principles

With 16 levels the step size is large so one big weight in a group stretches the scale and the small weights around it collapse onto one or two levels. Smaller groups limit the damage to a few weights. The cost is the storage for scales: a 16 bit scale and a 4 bit zero point per group of 128 add about 0.16 bits so the real size is about 4.16 bits per weight. Methods such as GPTQ and AWQ go further by choosing how to round or how to scale each channel using calibration data.

![Int8 with 256 values providing a safer accuracy margin compared with int4 with 16 values being much more aggressively compressed](../images/int4-quantization/1785868729328-120366942.png)

*This comparison is exactly why int4 quantization typically needs more careful techniques than int8 to preserve acceptable accuracy.*

### 3.3 Important components

- The 16 level grid: unsigned 0 to 15 with a zero point or signed −8 to 7 with a symmetric scale.
- Group scales and zero points: stored in 16 bit next to the packed weights.
- Packed storage: two weights per byte which the kernel unpacks on the fly.
- Fused kernels such as Marlin ExLlama and the llama.cpp kernels: unpack dequantize and multiply in one pass so int4 is actually fast.
- Optional calibration method: GPTQ AWQ or similar to reduce the error beyond plain rounding.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Split each weight row into groups of for example 128 values.
> - For each group find the min and max and compute scale = (max − min) / 15 and a zero point.
> - Round each weight to an integer 0 to 15 (or let GPTQ or AWQ choose the rounding using calibration data).
> - Pack two 4 bit values into each byte and save them with the group scales and zero points.
> - At run time a fused kernel unpacks and dequantizes each group and multiplies it with bf16 activations.

### 4.2 Internal processing

Inside the kernel each group's 4 bit integers are turned back into bf16 values with (q − zero) x scale while they sit in fast on chip memory. They never go back to GPU main memory in 16 bit. This is why int4 can be close to 4x faster than bf16 at batch size 1 where reading weights is the bottleneck. At large batch sizes the extra unpacking work matters more so the speedup shrinks and FP8 or int8 W8A8 may be faster.

![Trained model weights mapped into 16 integer levels careful scale calibration for accuracy deploying a dramatically smaller model file](../images/int4-quantization/1785868731121-187494581.png)

*This flow is exactly why int4 quantization is often paired with specific calibration techniques covered in the next two lessons rather than applied naively.*

### 4.3 Data flow

Weight memory drops to about 26 percent of bf16 once scales are counted. The KV cache and activations do not shrink so for long context serving the KV cache can become the larger part of memory. Quality loss with good group sizes and methods is usually small for 7B and larger models and grows for small models and for hard tasks such as maths and code.

![Int4 worth using when deploying huge models on limited hardware cost savings outweighing a small accuracy trade-off](../images/int4-quantization/1785868732981-627172061.png)

*This is exactly the situation where int4 quantization's aggressive compression genuinely pays off despite its added accuracy risk.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A deployment pipeline takes the bf16 model runs an int4 method with a calibration set saves packed weights with scales in a format such as safetensors (GPTQ or AWQ) or GGUF and serves them with an engine that has fast int4 kernels.

![A large trained model with int4 quantization applied carefully fitting on smaller cheaper hardware deployment cost reduced significantly](../images/int4-quantization/1785868735596-794775279.png)

*This end-to-end view is exactly why int4 quantization matters most for the largest models facing the tightest hardware budgets.*

### 5.2 Component interaction

- The next lesson covers GPTQ which uses calibration data and second order information to choose int4 rounding.
- Int8 quantization from the previous lesson is the safer choice when memory allows.
- The 4-bit quantization and NF4 lessons in the LoRA and QLoRA module used 4 bit weights for fine-tuning rather than serving.
- AWQ and GGUF later in this module are other popular ways to make and ship int4 models.

### 5.3 Scalability considerations

The saving matters more as models grow. Int4 often lets one GPU replace two or four which also removes the need for tensor parallel communication. For multi user serving remember that each user's KV cache stays in 16 bit unless you also quantize it.

### 5.4 Where it fits in production

Int4 is standard for local and edge use (GGUF Q4 files) for serving on 24 GB to 48 GB GPUs (AWQ and GPTQ) and for very large models where it decides whether a model fits on one node.

---

## 6. Examples

### 6.1 Beginner example

Load a 7B model in 4 bit with bitsandbytes NF4 and check its memory. Needs a CUDA GPU and pip install bitsandbytes.

```python
import torch
from transformers import AutoModelForCausalLM, BitsAndBytesConfig

MODEL = "Qwen/Qwen2.5-7B-Instruct"

config = BitsAndBytesConfig(
    load_in_4bit=True,
    bnb_4bit_quant_type="nf4",
    bnb_4bit_compute_dtype=torch.bfloat16,
)
model = AutoModelForCausalLM.from_pretrained(MODEL, quantization_config=config, device_map="auto")
print(f"4 bit footprint: {model.get_memory_footprint() / 1e9:.2f} GB")
```

Expect a footprint of roughly 5 to 6 GB compared with about 15 GB in bf16. Embeddings and the output layer stay in 16 bit which is why it is more than a quarter. bitsandbytes 4 bit is convenient for testing and QLoRA but pre-quantized AWQ or GPTQ checkpoints are usually faster for serving.

### 6.2 Intermediate example

Download the AWQ or GPTQ-Int4 version of a model (many model publishers release them alongside the bf16 weights) and serve it with vLLM. Compare answers and tokens per second with the bf16 model on 50 of your own prompts.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Meta's official quantized Llama 3.2 1B and 3B models (2024) use 4 bit weights in groups of 32 with 8 bit dynamic activations. Meta reported much lower memory and faster decoding on Android phones with quality close to bf16. They show how group size and careful training make int4 usable even for small models.

---

## 7. Code Implementation

### 7.1 Complete implementation

This runnable script quantizes a realistic weight matrix with a few outliers to int4 using different group sizes. It measures error and bits per weight and then packs two values per byte and checks that unpacking gives the same values.

```python
import numpy as np


def quantize_int4_groups(w, group_size):
    groups = w.reshape(-1, group_size)
    w_min = groups.min(axis=1, keepdims=True)
    w_max = groups.max(axis=1, keepdims=True)
    scale = (w_max - w_min) / 15
    zero = np.round(-w_min / scale)
    q = np.clip(np.round(groups / scale) + zero, 0, 15).astype(np.uint8)
    return q, scale, zero


def dequantize_int4_groups(q, scale, zero, shape):
    return ((q.astype(np.float32) - zero) * scale).reshape(shape)


def pack_int4(q):
    flat = q.reshape(-1)
    return (flat[0::2] | (flat[1::2] << 4)).astype(np.uint8)


def unpack_int4(packed):
    low = packed & 0x0F
    high = packed >> 4
    return np.stack([low, high], axis=1).reshape(-1)


def bits_per_weight(group_size):
    return 4 + (16 + 4) / group_size


if __name__ == "__main__":
    rng = np.random.default_rng(0)
    w = rng.normal(0, 0.02, size=(1024, 1024)).astype(np.float32)
    w[rng.integers(0, 1024, 20), rng.integers(0, 1024, 20)] = 0.25

    for group_size in (1024 * 1024, 1024, 128, 32):
        q, scale, zero = quantize_int4_groups(w, group_size)
        error = np.abs(dequantize_int4_groups(q, scale, zero, w.shape) - w).mean()
        print(f"group {group_size:>7}: mean abs error {error:.6f}, {bits_per_weight(group_size):.3f} bits per weight")

    q, scale, zero = quantize_int4_groups(w, 128)
    packed = pack_int4(q)
    print("Packed bytes:", packed.nbytes, "for", q.size, "weights")
    print("Unpack matches:", bool(np.array_equal(unpack_int4(packed), q.reshape(-1))))
```

Output:

```text
group 1048576: mean abs error 0.005723, 4.000 bits per weight
group    1024: mean abs error 0.002232, 4.020 bits per weight
group     128: mean abs error 0.001740, 4.156 bits per weight
group      32: mean abs error 0.001383, 4.625 bits per weight
Packed bytes: 524288 for 1048576 weights
Unpack matches: True
```

### 7.2 Code explanation

- quantize_int4_groups reshapes the weights into groups and gives each group its own scale and zero point on a 0 to 15 grid.
- With one group for the whole matrix the 20 outliers stretch the scale and the error is highest. Groups of 128 cut the error to about a third for only 0.156 extra bits per weight.
- Groups of 32 lower the error further but cost 4.625 bits per weight so 64 or 128 is the usual balance.
- pack_int4 stores two 4 bit values per byte so a million weights take 524288 bytes. unpack_int4 restores them exactly.
- Real formats pack in kernel friendly orders and sometimes store zero points in 4 bits but the idea is the same.

### 7.3 Best coding practices

- Use group size 128 (or 64 for small models) as a starting point.
- Use GPTQ or AWQ rather than plain rounding for production LLMs.
- Choose a format your serving engine has fast kernels for on your GPU.
- Keep embeddings and the output layer in 16 bit unless memory is very tight.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- GPTQModel and llm-compressor: create GPTQ and other int4 checkpoints (next lesson).
- AutoAWQ and llm-compressor: create AWQ int4 checkpoints (covered later in this module).
- llama.cpp: creates GGUF files with Q4_0 Q4_K_M and other 4 bit types.
- bitsandbytes: on the fly NF4 and FP4 loading in Transformers used by QLoRA.

### 8.2 Frameworks

vLLM SGLang and TensorRT-LLM serve GPTQ and AWQ int4 models with fast kernels such as Marlin. Ollama and LM Studio run GGUF 4 bit files on laptops. Transformers can load all of these formats for testing.

### 8.3 Tools

Use lm-evaluation-harness and your own prompts to compare int4 with bf16. Use the serving engine's benchmark scripts to check speed at your real batch size. The model card's bits per weight and group size tell you what you are getting.

### 8.4 When to use each

Use int4 when int8 does not fit or when you need the speed at small batch sizes. Use AWQ or GPTQ for GPU serving GGUF for CPU and laptop use and bitsandbytes NF4 for QLoRA fine-tuning and quick experiments.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Weight memory falls to about a quarter of bf16 so much larger models fit on one GPU.
- Generation at small batch sizes speeds up because far fewer bytes are read per token.
- Mature tools and kernels exist for GPUs CPUs and laptops.

### 9.2 Drawbacks

- Only 16 levels so accuracy depends on group size and method. Small models lose more.
- Speedups shrink at large batch sizes where compute dominates.
- Speed depends on having the right kernel. A missing kernel can make int4 slower than bf16.
- Scales add about 0.1 to 0.6 bits per weight depending on group size.

### 9.3 Trade-offs

Int4 trades some accuracy for about 4x less weight memory than bf16. For most deployments a larger model in int4 beats a smaller model in bf16 that uses the same memory.

### 9.4 Common mistakes

- Using one scale per tensor or very large groups.
- Using plain rounding instead of GPTQ or AWQ for a production LLM.
- Comparing int4 and bf16 only on perplexity and missing drops on maths code or long answers.
- Picking a format the serving engine cannot run with fast kernels.

---

## 10. Best Practices

### 10.1 Industry standards

The common default is int4 weight-only with group size 128 made with AWQ or GPTQ for GPU serving and Q4_K_M GGUF for local use.

### 10.2 Optimization techniques

If quality drops too much try a smaller group size a better calibration set or keeping a few sensitive layers in 8 or 16 bit before giving up on int4.

### 10.3 Performance recommendations

Benchmark at the batch sizes and prompt lengths you will serve and compare int4 with FP8 or int8 since the faster format depends on the workload.

---

## 11. Real Company Usage

### 11.1 Google

Google released quantization-aware trained int4 versions of Gemma 3 in 2025 so that the 27B model fits on a single consumer GPU with quality close to bf16.

### 11.2 OpenAI

OpenAI's open weight gpt-oss models use MXFP4 a 4 bit floating point format with shared block scales for their expert weights. It follows the same groups plus scales idea as int4.

### 11.3 Meta

Meta released official 4 bit quantized Llama 3.2 1B and 3B models in 2024 using groups of 32 weights for mobile deployment.

### 11.4 Alibaba Qwen

The Qwen team publishes official AWQ and GPTQ-Int4 versions of many Qwen models on Hugging Face next to the bf16 weights.

### 11.5 NVIDIA

NVIDIA Blackwell GPUs add hardware support for 4 bit floating point (NVFP4) and NVIDIA's TensorRT Model Optimizer produces int4 AWQ and FP4 checkpoints for TensorRT-LLM.

### 11.6 llama.cpp

llama.cpp's Q4_K_M and Q4_0 GGUF types are among the most downloaded model files and are what Ollama typically runs by default.

### 11.7 Production architecture

A typical pipeline quantizes the bf16 model to int4 with AWQ or GPTQ using a few hundred in domain prompts. It evaluates against bf16 and serves the passing version with vLLM or a similar engine. The bf16 model stays as a fallback.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an int4 calculator and error explorer that tells you how much memory a model needs at each group size and how much error each group size adds.

### 12.2 Step-by-step implementation

1. Run the section 7 script and add group sizes 64 and 256.
2. Write a function that takes a parameter count and group size and returns the int4 weight size in GB using bits_per_weight.
3. Print sizes for 8B 32B and 70B models at group sizes 32 64 and 128 and mark which fit in 24 GB 48 GB and 80 GB with 30 percent left for the KV cache.
4. Change the outlier value from 0.25 to 1.0 and see which group sizes handle it well.

### 12.3 Production-ready approach

For production compare a GPTQ or AWQ int4 version with bf16 on your own evaluation set at your real batch size and record quality memory and speed before switching.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Typical int4 problems are repeated or nonsense tokens from a bad quantization of one layer and a model that is slower than expected because the engine fell back to a generic kernel. Another is a quality drop on long answers that short benchmark prompts did not show.

### 13.2 Debugging techniques

Compare greedy outputs of the int4 and bf16 models on the same prompts. Measure each layer's output error to find the worst layer and try keeping it in 16 bit. Check engine logs for the chosen kernel such as Marlin.

### 13.3 Monitoring

Track task quality against the bf16 baseline tokens per second and memory per replica. Rerun a fixed prompt set after every new quantized build.

### 13.4 Logging

Log the method (RTN GPTQ AWQ) bit width group size symmetric or asymmetric choice calibration dataset and tool version for each int4 model.

### 13.5 Security

Download quantized models only from the original publisher or trusted sources since anyone can upload a model under a familiar name. Prefer safetensors or GGUF from known publishers.

### 13.6 Cost optimization

Int4 can cut the number of GPUs per replica by 2x to 4x compared with bf16. Measure cost per thousand tokens at your real traffic to see the real saving.

---

## 14. Summary

### 14.1 Key takeaways

- Int4 stores weights with 16 levels and packs two per byte.
- Per group scales (usually 128 weights per group) are essential and add about 0.16 bits per weight.
- Int4 for LLMs is usually weight-only W4A16 with fused kernels.

### 14.2 Important points to remember

- Use GPTQ or AWQ rather than plain rounding for production models.
- Check quality on your own tasks and speed at your real batch size.
- The next lesson covers GPTQ a calibrated method for int4 quantization.

### 14.3 Quick revision

Int4 quantization keeps only 16 levels per group so it needs small groups with their own scales and usually a calibrated method. It cuts weight memory to about a quarter of bf16 and speeds up small batch generation when fast kernels exist. The next lesson covers GPTQ a technique that calibrates int4 quantization using sample data.

