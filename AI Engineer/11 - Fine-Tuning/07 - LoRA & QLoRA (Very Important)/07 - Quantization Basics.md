# Quantization Basics

*AI Engineer › Fine-Tuning › LoRA & QLoRA (Very Important)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/quantization-basics

The previous lesson covered merging adapters folding a trained LoRA update into the base weights. This lesson starts the quantization part of the module with the basics: storing a model's weights in fewer bits so the same model needs much less memory.

![32-bit floating point weights converted to a lower precision format producing a smaller model using less memory](../images/quantization-basics/1785863089826-735579279.png)

*This is exactly what quantization does: it converts a model's weights from a high precision format into a lower precision one producing a much smaller model.*

---

## 1. Introduction

### 1.1 What is it?

Quantization maps high precision numbers such as 16-bit floats to a small set of low precision values such as 8-bit integers. Each group of weights stores small integers plus a scale. To use a weight you multiply the integer by the scale which gives back an approximation of the original value.

### 1.2 Why does it exist?

Memory is the first wall you hit with large models. A 7B parameter model needs 28 GB in 32-bit floats and 14 GB in bfloat16 just for its weights. A 24 GB consumer GPU cannot even load a 13B model in bfloat16. Storing weights in 8 bits halves that and 4 bits quarters it. That turns impossible setups into workable ones.

### 1.3 Why should you learn it?

Quantization is behind QLoRA local LLMs on laptops and cheaper serving in production. The next three lessons on 4-bit NF4 and double quantization all build on the scale and rounding idea you learn here. So understand it well now.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A photo saved as a smaller JPEG keeps the picture recognisable while using far fewer bytes. Some fine detail is lost but you rarely notice. Quantization does the same to a model's numbers: fewer bits per number and a small loss of detail.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team in Pune wants to run a 13B open model for internal document search on one 24 GB GPU. In bfloat16 the weights alone need about 26 GB. In 8-bit they need about 13 GB and in 4-bit about 7 GB which leaves room for the KV cache. Quantization decides whether the project needs one GPU or two.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A merged model from the previous lesson is a full size 16-bit checkpoint. Quantization is the usual next step to make it cheaper to serve. It is also the first half of QLoRA where the frozen base is stored in 4 bits while LoRA adapters train on top.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Precision | How many bits store each number such as 32 16 8 or 4 |
| Scale | The number that converts between the float range and the integer range |
| Zero point | An integer offset used in asymmetric quantization so the range does not need to be centred on zero |
| Absmax quantization | Symmetric quantization where the scale is the largest absolute value divided by the largest integer such as 127 |
| Granularity | How many weights share one scale: per tensor per row (per channel) or per block |
| Dequantization | Multiplying integers by their scale to get approximate floats back for computation |
| PTQ and QAT | Post training quantization of a finished model versus quantization aware training that simulates rounding during training |

### 3.2 Fundamental principles

Memory for weights is parameters times bytes per parameter. For a 7B model that is 28 GB in float32 14 GB in bfloat16 7 GB in int8 and about 3.5 GB in 4-bit plus a little for scales. Most open models are released in bfloat16 so the realistic starting point is 16 bits not 32. The cost is rounding error. Every weight moves to the nearest value the low bit format can represent.

![Full precision using 32 bits per number compared with quantized formats using 8 or 4 bits per number](../images/quantization-basics/1785863092058-124567627.png)

*This comparison is exactly why quantization achieves such large memory savings using dramatically fewer bits per stored number.*

### 3.3 Important components

- The low bit integers that replace each weight.
- The scales and sometimes zero points stored for each tensor row or block.
- The granularity choice. Smaller groups mean more scales but much less error when a few weights are very large.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pick a group of weights such as one row or a block of 64.
> - Find its largest absolute value and set scale to that value divided by 127 for int8.
> - Divide each weight by the scale and round to the nearest integer.
> - Store the integers and the scale. At run time multiply them back to approximate floats.

### 4.2 Internal processing

For int8 absmax quantization q equals round(w divided by scale) and the restored value is q times scale. The largest weight in the group maps exactly to 127 or minus 127. Every other weight lands on one of 255 evenly spaced levels. The rounding error per weight is at most half a step. That is half of the scale.

![Original model weights mapped to a smaller numeric range stored using fewer bits producing a smaller model file](../images/quantization-basics/1785863093730-46475966.png)

*This flow is exactly how quantization shrinks a model's storage footprint while trying to preserve its useful behavior.*

### 4.3 Data flow

One very large weight called an outlier forces a large scale for its whole group and wastes levels for all the small weights. The LLM.int8 paper showed that large language models develop such outlier features at scale. That is why practical methods use per row or small block scales instead of one scale per tensor.

![Common quantization levels including 8-bit quantization and 4-bit quantization](../images/quantization-basics/1785863095495-293443843.png)

*This is exactly the choice covered in more detail across the next few lessons comparing different quantization levels.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A trained bfloat16 model is quantized weight by weight into low bit integers plus scales. At inference each layer dequantizes its weights on the fly and multiplies them with 16-bit activations. Most LLM quantization is weight only like this because weights dominate memory.

![A trained full precision model going through quantization producing compressed lower precision weights deployed with lower memory footprint](../images/quantization-basics/1785863097234-15751513.png)

*This end-to-end view is exactly how quantization fits into the path from a trained model to an efficiently deployed one.*

### 5.2 Component interaction

- The next lesson covers 4-bit quantization where only 16 levels are available and block size matters even more.
- Merging adapters from the previous lesson produces the full precision checkpoint that is often quantized for serving.
- QLoRA keeps the base model in 4-bit and trains LoRA adapters in 16-bit on top. NF4 and double quantization later in this module are its two key ideas.

### 5.3 Scalability considerations

The savings grow in absolute terms with model size. Going from bfloat16 to 4-bit saves about 10 GB on a 7B model and about 105 GB on a 70B model. That is what lets a 70B model fit on two 48 GB GPUs instead of needing four.

### 5.4 Where it fits in production

In production quantization is used for serving through formats such as GPTQ AWQ GGUF and FP8. It is used for fine-tuning through bitsandbytes 4-bit in QLoRA. Teams always measure quality on their own task before switching.

---

## 6. Examples

### 6.1 Beginner example

Quantize six weights to int8 by hand with absmax scaling. The largest absolute value 1.2 becomes minus 127 and everything else is rounded onto the same grid.

```python
import torch

w = torch.tensor([0.12, 0.87, -0.45, 0.33, 0.99, -1.20])

scale = w.abs().max() / 127
q = torch.round(w / scale).to(torch.int8)
restored = q.float() * scale

print("scale:", round(scale.item(), 6))
print("int8 values:", q.tolist())
print("restored:", [round(v, 4) for v in restored.tolist()])
print("max error:", round((w - restored).abs().max().item(), 5))
```

```text
scale: 0.009449
int8 values: [13, 92, -48, 35, 105, -127]
restored: [0.1228, 0.8693, -0.4535, 0.3307, 0.9921, -1.2]
max error: 0.00354
```

Every restored value is within half a step of the original. The step is 0.0094 so the error is at most about 0.0047.

### 6.2 Intermediate example

Now see why granularity matters. One outlier is planted in a matrix of small weights. The script compares one scale for the whole tensor against one scale per row and one scale per block of 64.

```python
import torch

def absmax_quant(x, bits=8):
    qmax = 2 ** (bits - 1) - 1
    scale = x.abs().amax(dim=-1, keepdim=True) / qmax
    return torch.round(x / scale).clamp(-qmax, qmax) * scale

torch.manual_seed(0)
w = torch.randn(4, 256) * 0.02
w[0, 7] = 1.5

per_tensor = absmax_quant(w.flatten()).view_as(w)
per_row = absmax_quant(w)
blocks = absmax_quant(w.view(-1, 64)).view_as(w)

for name, approx in [("per tensor", per_tensor), ("per row", per_row), ("blocks of 64", blocks)]:
    err = (w - approx).abs().mean().item()
    print(f"{name:13s} mean abs error {err:.6f}")
```

```text
per tensor    mean abs error 0.002918
per row       mean abs error 0.000858
blocks of 64  mean abs error 0.000285
```

A single scale for the whole tensor is ruined by the outlier. Per row scales protect the other rows. Small blocks protect almost everything. This is why 4-bit formats use blocks of 32 to 128 weights.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team serves a 70B model fine-tuned for legal summaries. In bfloat16 it needs about 140 GB of weights across several GPUs. They quantize it to 4-bit with AWQ and serve it on two 48 GB GPUs. They compare summary quality on 500 held out documents before and after. They roll out only after scores stay within one point of the 16-bit model.

---

## 7. Code Implementation

### 7.1 Complete implementation

This script applies per row weight quantization to every linear layer in a tiny Llama style model. It tries 8 bits and 4 bits and compares the outputs with the original model. It also reports how many bytes the packed weights and scales would take.

```python
import torch
from transformers import LlamaConfig, LlamaForCausalLM


def quantize_rows(weight, bits):
    qmax = 2 ** (bits - 1) - 1
    scale = weight.abs().amax(dim=1, keepdim=True).clamp(min=1e-8) / qmax
    q = torch.round(weight / scale).clamp(-qmax, qmax).to(torch.int8)
    return q, scale


def fake_quantize_model(model, bits):
    weight_bytes = 0
    with torch.no_grad():
        for module in model.modules():
            if isinstance(module, torch.nn.Linear):
                q, scale = quantize_rows(module.weight, bits)
                module.weight.copy_(q.float() * scale)
                weight_bytes += q.numel() * bits / 8 + scale.numel() * 2
    return weight_bytes


def build():
    torch.manual_seed(0)
    config = LlamaConfig(vocab_size=1000, hidden_size=256, intermediate_size=688,
                         num_hidden_layers=2, num_attention_heads=4, num_key_value_heads=4)
    return LlamaForCausalLM(config).eval()


if __name__ == "__main__":
    ids = torch.randint(0, 1000, (1, 32))
    reference = build()
    linear_params = sum(m.weight.numel() for m in reference.modules()
                        if isinstance(m, torch.nn.Linear))
    with torch.no_grad():
        ref_logits = reference(ids).logits
    print(f"bf16 linear weights: {linear_params * 2 / 1e6:.2f} MB")

    for bits in (8, 4):
        model = build()
        size = fake_quantize_model(model, bits)
        with torch.no_grad():
            logits = model(ids).logits
        drift = (logits - ref_logits).abs().mean().item()
        same_top = (logits.argmax(-1) == ref_logits.argmax(-1)).float().mean().item()
        print(f"int{bits}: {size / 1e6:.2f} MB  mean logit drift {drift:.4f}  same top token {same_top:.0%}")
```

```text
bf16 linear weights: 3.67 MB
int8: 1.85 MB  mean logit drift 0.0043  same top token 100%
int4: 0.93 MB  mean logit drift 0.0839  same top token 50%
```

### 7.2 Code explanation

- quantize_rows uses absmax scaling with one scale per output row and returns int8 values and float scales.
- fake_quantize_model replaces each weight with its dequantized version. This simulated quantization lets you measure error without special kernels.
- The byte count assumes the integers are packed at the given bit width and each scale takes 2 bytes. That is how real formats store them.
- int8 barely changes the outputs. int4 with one scale per row drifts much more. Real 4-bit formats use small blocks and better levels to close that gap. The model here is randomly initialised so real models usually lose less.

### 7.3 Best coding practices

- Use a tested library for real models and keep hand written code for learning and debugging.
- Measure quality on your own task. A perplexity number alone does not tell you if your use case still works.
- Know the baseline. Compare against the bfloat16 model not a float32 one when reporting savings.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- bitsandbytes: 8-bit and 4-bit weight quantization used for QLoRA and for loading models with BitsAndBytesConfig in Transformers.
- GPTQ and AWQ: post training methods that use a small calibration set to choose better rounding or scaling. They are widely used for serving.
- llama.cpp GGUF formats: block quantized formats such as Q4_K_M and Q8_0 for CPU and laptop inference.
- torchao: PyTorch native quantization for int8 int4 and float8 weights and activations.

### 8.2 Frameworks

Transformers can load models quantized with bitsandbytes GPTQ AWQ and other methods through quantization configs. Serving engines such as vLLM and TensorRT-LLM run GPTQ AWQ and FP8 models with fast kernels.

### 8.3 Tools

torch.cuda.max_memory_allocated and nvidia-smi show real memory use. Evaluation harnesses such as lm-evaluation-harness compare quality before and after quantization on standard benchmarks.

### 8.4 When to use each

Use bitsandbytes 4-bit for QLoRA training. Use GPTQ AWQ or FP8 for fast GPU serving. Use GGUF for CPU and Apple Silicon. Stay at 8-bit when quality is critical and memory allows.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Weight memory drops by 2 times at 8-bit and about 4 times at 4-bit compared with bfloat16.
- Quality loss at 8-bit is usually very small for large models.
- Token generation is often limited by memory bandwidth so smaller weights can also speed it up when good kernels exist.

### 9.2 Drawbacks

- Rounding error grows quickly below 8 bits and small models suffer more than large ones.
- Speed gains depend on kernels. Some 4-bit paths such as bitsandbytes are slower than plain bfloat16 because of dequantization work.
- Outliers make naive per tensor quantization fail.

### 9.3 Trade-offs

Quantization trades a small loss of accuracy for a large drop in memory and often cost. The right number of bits depends on model size your hardware and how sensitive the task is.

### 9.4 Common mistakes

- Assuming quantization always makes inference faster. It always saves memory but speed depends on the kernels used.
- Using one scale for a whole tensor and losing most precision to a few outliers.
- Quoting savings against float32 when the model already ships in bfloat16.

---

## 10. Best Practices

### 10.1 Industry standards

Teams evaluate the quantized model on their own task data. They keep the 16-bit checkpoint as the source of truth and treat each quantized file as a build artifact with its method and settings recorded.

### 10.2 Optimization techniques

Start with 8-bit or a well known 4-bit method with small blocks. Keep sensitive parts such as the output head and embeddings in higher precision if quality drops. Most libraries do this by default.

### 10.3 Performance recommendations

Measure memory latency and quality together. A setup that saves memory but doubles latency may not be a win for an interactive product.

---

## 11. Real Company Usage

### 11.1 LLM.int8 paper

The 2022 LLM.int8 paper by Tim Dettmers and colleagues showed that large models have a few outlier features. It kept those in 16-bit while quantizing the rest to 8-bit. This method became the 8-bit mode of bitsandbytes.

### 11.2 GPTQ

GPTQ from 2022 showed that models with over 100 billion parameters could be quantized to 3 or 4 bits after training using a small calibration set with little quality loss.

### 11.3 Meta Llama

Meta released official quantized versions of some Llama 3.2 models in 2024 using quantization aware training so they could run on phones.

### 11.4 llama.cpp

llama.cpp and its GGUF file format made block quantized models popular for running LLMs on laptops and CPUs. Many open models are published in several GGUF sizes.

### 11.5 vLLM

vLLM supports serving quantized models in formats such as GPTQ AWQ and FP8 so teams can fit larger models on fewer GPUs.

### 11.6 Hugging Face Transformers

Transformers exposes quantization through configs such as BitsAndBytesConfig so loading a model in 8-bit or 4-bit is a one line change.

### 11.7 Production architecture

A typical pipeline takes the 16-bit model and runs a chosen quantization method. It evaluates the result on a task specific test set and checks latency and memory on the target GPU. It publishes the quantized artifact only if all three meet the targets.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a quantization explorer. It takes any small model and quantizes its linear layers at 8 4 and 3 bits with per tensor per row and per block scales. It prints a table of size and output drift.

### 12.2 Step-by-step implementation

1. Start from quantize_rows and add a block size option that reshapes each row into blocks.
2. Run every combination of bits and granularity on a tiny model.
3. Record bytes mean logit drift and top token agreement for each one.
4. Plot drift against bytes and pick the setting with the best trade-off.

### 12.3 Production-ready approach

A production approach uses a tested method such as GPTQ AWQ or bitsandbytes on the real model. It evaluates on a held out task set and records method bits block size and library version with the artifact.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a quantized model that is suddenly much worse on one kind of input such as long numbers or code because outliers were clipped. Another is loading a 4-bit model on hardware or a library build that lacks the needed kernels which causes errors or very slow runs.

### 13.2 Debugging techniques

When quality drops compare the quantized and 16-bit models on the same prompts. Then try a higher bit width or smaller blocks for the worst layers. If one layer explains most of the drift keep it in 16-bit.

### 13.3 Monitoring

Track task metrics for the quantized model in production next to the 16-bit baseline numbers you measured before launch.

### 13.4 Logging

Log the method bits block size calibration data and library versions for every quantized model you ship.

### 13.5 Security

Quantized files from unknown sources can hide changes just like any model file. Download from trusted publishers and prefer safetensors or well known formats.

### 13.6 Cost optimization

Quantization often lets you move to a smaller or cheaper GPU or fit more replicas on the same one. That is usually the single biggest serving cost saving for large models.

---

## 14. Summary

### 14.1 Key takeaways

- Quantization stores weights as low bit integers plus scales and multiplies them back at run time.
- Weight memory is parameters times bytes so 7B is 14 GB in bfloat16 7 GB in int8 and about 3.5 GB in 4-bit.
- Per row or per block scales protect against outliers.

### 14.2 Important points to remember

- Compare against the bfloat16 baseline and measure quality on your own task.
- Memory savings are certain but speed gains depend on kernels.
- The next lesson covers 4-bit quantization where only 16 levels are available.

### 14.3 Quick revision

Quantization trades a little precision for a large drop in memory by storing weights as small integers with scales. Granularity and outliers decide how much accuracy you lose. The next lesson covers 4-bit quantization a very common precision level that compresses each weight into one of just 16 values.

