# What Is Quantization

*AI Engineer › Fine-Tuning › Quantization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/what-is-quantization

The previous module covered distributed training techniques for spreading training across many GPUs. This module is about quantization which is mostly used after training to make models cheaper to run. It starts with the basic question: what does it mean to store a model's numbers with fewer bits and why does it work?

![High precision model weights converted to lower precision numbers producing a smaller model with faster inference and some accuracy loss](../images/what-is-quantization/1785868538342-320549240.png)

*This is exactly what quantization does: it converts a model's weights to lower precision numbers trading some accuracy for a smaller faster model.*

---

## 1. Introduction

### 1.1 What is it?

Quantization stores a model's numbers with fewer bits than they were trained with. A weight kept as a 16 bit float takes 2 bytes. Stored as an 8 bit integer it takes 1 byte and as a 4 bit integer half a byte. Each low bit number is paired with a scale factor so the original value can be recovered approximately as integer x scale. Weights are almost always quantized. Activations (the values flowing between layers at run time) are sometimes quantized too.

### 1.2 Why does it exist?

A trained model rarely needs every bit of precision it was trained with. Weights in a large network are mostly small numbers packed near zero and the network tolerates small rounding errors. Meanwhile memory is the main cost of serving an LLM. A 7B model needs 14 GB in bf16 but only about 3.5 GB in 4 bit. During text generation each new token reads every weight from GPU memory once so fewer bytes per weight also means faster tokens on memory bound hardware.

### 1.3 Why should you learn it?

Almost every open model you will run is quantized in some way. Models on Hugging Face come in GPTQ AWQ and GGUF versions. Ollama and llama.cpp default to 4 bit files. vLLM and TensorRT-LLM serve FP8 and int4 models. To pick the right version for a GPU budget and to judge the quality you lose you need to understand what quantization actually does to the numbers.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of measuring the height of everyone in a college with a laser device accurate to a tenth of a millimetre. For deciding T-shirt sizes you only need the nearest centimetre. Writing heights to the nearest centimetre takes fewer digits and the size decisions stay the same. Quantization rounds a model's weights the same way: a little detail is lost but the answers mostly stay the same.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Pune edtech startup wants to serve a fine-tuned 8B model for doubt solving. In bf16 the weights need 16 GB which forces a 24 GB or larger GPU per replica. At 4 bit the weights need about 4 to 5 GB so the model fits on a cheaper 16 GB card with room for the KV cache and serves more students per rupee.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The quantization basics and 4-bit quantization lessons in the LoRA and QLoRA module used quantization to shrink a frozen base model while fine-tuning. This module looks at quantization for deployment. Most of it is post-training quantization applied after training is done and the module also covers quantization-aware training where the model learns to cope with low precision.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Quantization | Storing numbers with fewer bits by mapping them to a small set of levels |
| Scale | The step size between two neighbouring levels. real value ≈ integer x scale |
| Zero point | An integer offset used in asymmetric quantization so that the real value 0 maps exactly to an integer |
| Symmetric quantization | Levels centred on zero with no zero point. Common for weights |
| Asymmetric quantization | Uses the real min and max with a zero point. Useful for values that are mostly positive such as some activations |
| Granularity | How many values share one scale: per tensor per channel (per row) or per group of for example 128 values |
| Weight-only quantization | Only weights are low bit. They are converted back to 16 bit inside the matrix multiply. Written W4A16 or W8A16 |
| Weight and activation quantization | Both are low bit so the matrix multiply itself runs in int8 or FP8. Written W8A8 |
| PTQ and QAT | Post-training quantization converts a finished model. Quantization-aware training simulates low precision during training |
| Calibration | Running a few hundred sample inputs through the model to choose good scales |

### 3.2 Fundamental principles

Pruning removes weights entirely and changes the model's structure. Quantization keeps every weight but stores each one with fewer bits. The basic mapping is q = round(x / scale) for symmetric quantization or q = round(x / scale) + zero_point for asymmetric quantization. The value is then clipped to the integer range. To use the weight you dequantize: x ≈ scale x q or scale x (q − zero_point). The rounding error is at most half a step so more bits (more levels) or a smaller range per scale means less error.

![Pruning removing weights entirely from a model compared with quantization keeping all weights but storing them more compactly](../images/what-is-quantization/1785868541084-103589702.png)

*This comparison is exactly why quantization and pruning are considered separate though sometimes complementary model compression techniques.*

### 3.3 Important components

- Bit width: 8 bit gives 256 levels and 4 bit gives only 16 levels so 4 bit needs more care.
- Number format: integers (int8 int4) or small floats (FP8 and newer 4 bit float formats such as MXFP4 and NVFP4).
- Scales and zero points: stored next to the low bit values. Smaller groups mean more scales but better accuracy.
- Method: simple rounding (round to nearest) or smarter methods such as GPTQ and AWQ that reduce the error using calibration data.
- Runtime kernels: the serving library must have fast code for the chosen format or the model may run slower than bf16.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start from a trained model in fp32 or bf16.
> - Choose the format (int8 int4 FP8) the granularity (per channel or per group) and the method (round to nearest GPTQ AWQ).
> - If the method needs it run a small calibration set through the model to collect value ranges.
> - Compute scales (and zero points) and convert the weights. Save them with the scales in a format your runtime can load.
> - Evaluate the quantized model against the original on your own task before deploying.

### 4.2 Internal processing

At inference time a weight-only quantized layer reads the packed low bit weights and their scales from memory. It dequantizes them to bf16 inside a fused GPU kernel and multiplies with bf16 activations. Because the memory read is the slow part for token by token generation this is faster even though there is extra arithmetic. A W8A8 layer also quantizes the activations and runs the multiply on int8 or FP8 tensor cores which speeds up compute heavy work such as long prompts and large batches.

![A trained model with full precision weights target lower precision format chosen weights converted smaller faster model ready for deployment](../images/what-is-quantization/1785868542810-568692189.png)

*This flow is exactly the standard quantization process applied after a model has already finished training.*

### 4.3 Data flow

Two things improve: memory and speed. Memory falls in direct proportion to the bits: 16 to 8 bits halves it and 16 to 4 bits cuts it to about a quarter plus a little for scales. Speed depends on the hardware and kernels. Small batch generation is limited by memory bandwidth so it speeds up with weight-only quantization. Large batch serving is limited by compute so it needs W8A8 or FP8 to speed up.

![Main goals of quantization including reducing storage and memory footprint and speeding up inference on supported hardware](../images/what-is-quantization/1785868545263-798433933.png)

*This is exactly why quantization matters so much for deploying models efficiently in production.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A model deployment pipeline applies a quantization step before serving producing a smaller model file deployed to production resulting in faster cheaper inference for end users.

![A model deployment pipeline applying quantization before serving smaller model file deployed faster cheaper inference for end users](../images/what-is-quantization/1785868546847-564754224.png)

*This end-to-end view is exactly where quantization fits within a typical path from a trained model to a deployed production-ready service.*

### 5.2 Component interaction

- The next lesson covers int8 quantization the most widely supported low precision level.
- The quantization basics 4-bit quantization and NF4 lessons in the LoRA and QLoRA module used the same ideas to shrink the base model during fine-tuning.
- Model export in the Inference and Serving module often includes a quantization step when preparing a model for deployment.
- Later lessons in this module cover int4 GPTQ AWQ GGUF quantization-aware training and post-training quantization in detail.

### 5.3 Scalability considerations

The saving applies on every request. A model that needs half the memory can run twice as many replicas on the same GPUs or keep a larger KV cache for more users at once. For an API serving millions of requests a day this is often the biggest single cost lever after choosing the model size.

### 5.4 Where it fits in production

Common choices in 2026 are FP8 for large models on H100 and newer GPUs. int4 weight-only (GPTQ or AWQ) is common for serving on smaller GPUs. GGUF 4 bit and 5 bit files are used for laptops and CPUs. bf16 is kept where every bit of quality matters.

---

## 6. Examples

### 6.1 Beginner example

Load the same small model in bf16 and in int8 and compare memory. This needs a CUDA GPU and pip install bitsandbytes.

```python
import torch
from transformers import AutoModelForCausalLM, BitsAndBytesConfig

MODEL = "Qwen/Qwen2.5-1.5B-Instruct"

full = AutoModelForCausalLM.from_pretrained(MODEL, dtype=torch.bfloat16, device_map="auto")
print(f"bf16 footprint: {full.get_memory_footprint() / 1e9:.2f} GB")

int8 = AutoModelForCausalLM.from_pretrained(
    MODEL,
    quantization_config=BitsAndBytesConfig(load_in_8bit=True),
    device_map="auto",
)
print(f"int8 footprint: {int8.get_memory_footprint() / 1e9:.2f} GB")
```

The int8 footprint is a bit more than half of bf16 because embeddings and layer norms usually stay in 16 bit and every quantized row also stores a scale.

### 6.2 Intermediate example

Take a 7B chat model and compare its bf16 version with a 4 bit AWQ or GGUF version on 50 questions from your own use case. Check the answers side by side and measure tokens per second and memory. This is the real test that decides whether 4 bit is good enough for you.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> OpenAI released its open weight gpt-oss models in 2025 with the mixture of experts weights stored in the 4 bit MXFP4 format. This lets the 120B parameter model run on a single 80 GB GPU. It is a clear public example of quantization deciding which hardware a model needs.

---

## 7. Code Implementation

### 7.1 Complete implementation

This runnable script quantizes a few weights with symmetric int8 and asymmetric uint8. It dequantizes them back. It then measures the error of 8 bit and 4 bit on a realistic layer and prints model sizes at different bit widths.

```python
import numpy as np


def quantize_symmetric(x, bits):
    qmax = 2 ** (bits - 1) - 1
    scale = np.abs(x).max() / qmax
    q = np.clip(np.round(x / scale), -qmax, qmax).astype(np.int8)
    return q, scale


def dequantize_symmetric(q, scale):
    return q.astype(np.float32) * scale


def quantize_asymmetric(x, bits):
    qmax = 2 ** bits - 1
    scale = (x.max() - x.min()) / qmax
    zero_point = int(np.round(-x.min() / scale))
    q = np.clip(np.round(x / scale) + zero_point, 0, qmax).astype(np.uint8)
    return q, scale, zero_point


def dequantize_asymmetric(q, scale, zero_point):
    return (q.astype(np.float32) - zero_point) * scale


def model_size_gb(num_params, bits):
    return num_params * bits / 8 / 1e9


if __name__ == "__main__":
    small = np.array([0.12, 0.87, -0.45, 0.33, 0.99], dtype=np.float32)
    q, scale = quantize_symmetric(small, bits=8)
    print("int8 values:", q.tolist(), "scale:", round(float(scale), 6))
    print("dequantized:", [round(float(v), 4) for v in dequantize_symmetric(q, scale)])

    qa, scale_a, zp = quantize_asymmetric(small, bits=8)
    print("uint8 values:", qa.tolist(), "zero point:", zp)
    print("dequantized:", [round(float(v), 4) for v in dequantize_asymmetric(qa, scale_a, zp)])

    rng = np.random.default_rng(0)
    layer = rng.normal(0, 0.02, size=(1024, 1024)).astype(np.float32)
    for bits in (8, 4):
        q, scale = quantize_symmetric(layer, bits)
        error = np.abs(dequantize_symmetric(q, scale) - layer).mean()
        print(f"{bits}-bit mean abs error on a 1024x1024 layer: {error:.6f}")

    for bits in (32, 16, 8, 4):
        print(f"7B model at {bits:>2} bits: {model_size_gb(7e9, bits):5.1f} GB")
```

Output:

```text
int8 values: [15, 112, -58, 42, 127] scale: 0.007795
dequantized: [0.1169, 0.8731, -0.4521, 0.3274, 0.99]
uint8 values: [101, 234, 0, 138, 255] zero point: 80
dequantized: [0.1186, 0.8696, -0.4518, 0.3275, 0.9882]
8-bit mean abs error on a 1024x1024 layer: 0.000197
4-bit mean abs error on a 1024x1024 layer: 0.003571
7B model at 32 bits:  28.0 GB
7B model at 16 bits:  14.0 GB
7B model at  8 bits:   7.0 GB
7B model at  4 bits:   3.5 GB
```

### 7.2 Code explanation

- quantize_symmetric uses one scale = max |x| / 127 for 8 bit so the largest weight maps to 127. Here 0.99 becomes 127 and 0.12 becomes 15.
- dequantize_symmetric multiplies back by the scale. The values come back close to the originals but not exactly which is the rounding error.
- quantize_asymmetric uses the real min and max and a zero point of 80 so −0.45 maps to 0 and 0.99 maps to 255.
- On a 1024 x 1024 layer with one scale for the whole tensor 4 bit error is about 18 times larger than 8 bit. Later lessons show how per group scales and GPTQ shrink it.
- The int4 values are stored one per byte here for clarity. Real libraries pack two 4 bit values into each byte.
- model_size_gb ignores scales and layers kept in 16 bit so real files are a little larger.

### 7.3 Best coding practices

- Use an established library (bitsandbytes GPTQ AWQ tools llama.cpp or the serving engine's own tools) for real models.
- Always compare the quantized model with the original on your own evaluation set and not only on a public benchmark.
- Check that your serving engine has fast kernels for the format on your GPU before choosing it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- bitsandbytes: on the fly int8 and 4 bit loading in Transformers.
- GPTQ and AWQ tools such as GPTQModel and llm-compressor: calibrated int4 and int8 quantization covered later in this module.
- llama.cpp: creates and runs GGUF files for CPUs laptops and GPUs.
- torchao and NVIDIA TensorRT Model Optimizer: PyTorch and NVIDIA tooling for int8 int4 and FP8.

### 8.2 Frameworks

Serving engines such as vLLM SGLang TensorRT-LLM Ollama and llama.cpp load quantized models directly. Transformers can load GPTQ AWQ bitsandbytes and other formats through a quantization_config.

### 8.3 Tools

Use lm-evaluation-harness or your own test set to measure quality. Use the serving engine's benchmark scripts to measure tokens per second and memory. model.get_memory_footprint in Transformers gives a quick memory check.

### 8.4 When to use each

Use 8 bit or FP8 when you want almost no quality loss. Use 4 bit when memory is tight and you have checked quality. Keep 16 bit for small models where memory is not a problem or for tasks that are very sensitive to small errors such as some maths and code tasks.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Model memory falls by 2x at 8 bit and about 4x at 4 bit.
- Small batch generation gets faster because fewer bytes are read per token.
- No retraining is needed for post-training quantization.
- Larger models fit on cheaper GPUs laptops and phones.

### 9.2 Drawbacks

- Some accuracy is lost and the loss grows quickly below 4 bits.
- Speed gains depend on kernels. Without a fast kernel a quantized model can be slower than bf16.
- Outlier values in LLM activations make activation quantization harder than weight quantization.
- Further fine-tuning of a quantized model needs special methods such as QLoRA.

### 9.3 Trade-offs

Fewer bits save memory and often time but add rounding error. A larger model at 4 bit usually beats a smaller model at 16 bit with the same memory so quantization often lets you run a better model rather than just a cheaper one.

### 9.4 Common mistakes

- Judging a quantized model only by perplexity or a public benchmark and missing quality drops on your own task.
- Choosing a format your serving engine or GPU does not accelerate.
- Using one scale for a whole tensor at 4 bit which gives large errors.
- Forgetting that the KV cache and activations also use memory so the weight saving is not the whole picture.

---

## 10. Best Practices

### 10.1 Industry standards

Teams keep the original bf16 model as the reference and run the same evaluation on each quantized version. They write down the quality change next to the memory and speed change before deciding.

### 10.2 Optimization techniques

Try 8 bit or FP8 first. If memory is still a problem try 4 bit with per group scales and a calibrated method such as GPTQ or AWQ. Go below 4 bit only with careful testing.

### 10.3 Performance recommendations

Measure on the target GPU with realistic prompt lengths and batch sizes since the speedup of weight-only quantization shrinks as the batch grows.

---

## 11. Real Company Usage

### 11.1 Google

Google released quantization-aware trained versions of its open Gemma 3 models in 2025 so the int4 versions keep quality close to bf16 while fitting on consumer GPUs.

### 11.2 OpenAI

OpenAI's open weight gpt-oss models ship with MXFP4 quantized expert weights which lets the 120B model run on one 80 GB GPU.

### 11.3 Meta

Meta released official quantized versions of Llama 3.2 1B and 3B in 2024 for phones and edge devices built with quantization-aware training and the SpinQuant method.

### 11.4 NVIDIA

NVIDIA's H100 and newer GPUs have FP8 tensor cores and its TensorRT Model Optimizer and TensorRT-LLM tools quantize and serve FP8 and int4 models.

### 11.5 llama.cpp and Ollama

llama.cpp defines the GGUF format with many quantization types and Ollama which builds on it downloads 4 bit versions of models by default so most people running models on laptops use quantized weights.

### 11.6 Microsoft

Microsoft's ONNX Runtime includes int8 and int4 quantization tools and Microsoft Research published BitNet b1.58 which trains models with ternary weights from the start.

### 11.7 Production architecture

A typical deployment pipeline takes the fine-tuned bf16 model quantizes it to one or two formats runs an automatic evaluation against the bf16 baseline and deploys the smallest version that passes the quality bar.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a quantization explorer that shows how bit width and group size change the error on real looking weights.

### 12.2 Step-by-step implementation

1. Start from the section 7 functions.
2. Add a group option: reshape the layer into groups of 32 64 128 and 1024 values and give each group its own scale.
3. For 8 4 and 3 bits print the mean error and the extra memory taken by the scales (one 16 bit scale per group).
4. Add a few large outlier values to the layer and see how the per tensor error jumps while small group error barely changes.
5. Write down which setting you would choose for a 16 GB GPU and why.

### 12.3 Production-ready approach

For a real model use a library to make two or three quantized versions run your own evaluation set on each and record quality memory and tokens per second in one table before choosing.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common problems are a quantized model that suddenly gives repeated or broken text which is usually a bad scale or an unsupported layer. Another is a model that is slower than bf16 because the engine fell back to a slow kernel. A third is a model that loads on GPU but fails on CPU because the format needs CUDA kernels.

### 13.2 Debugging techniques

Compare outputs of the quantized and original model on the same prompts with greedy decoding. Measure the difference layer by layer to find which layer loses the most. Check the serving logs to confirm which kernel was selected.

### 13.3 Monitoring

Track the same quality metrics you track for the bf16 model plus latency and memory per replica. Keep a small fixed prompt set that you run after every new quantized build.

### 13.4 Logging

Log the base model version the quantization method bit width group size calibration dataset and library version for every deployed model.

### 13.5 Security

Load quantized models only from trusted sources and prefer the safetensors format. Older pickle based files can run code when loaded. A quantized model keeps the base model's behaviour so apply the same access rules.

### 13.6 Cost optimization

Halving or quartering model memory can cut the number of GPUs per replica or move serving to cheaper cards. Measure cost per thousand tokens before and after to see the real saving.

---

## 14. Summary

### 14.1 Key takeaways

- Quantization stores weights (and sometimes activations) with fewer bits plus a scale so value ≈ integer x scale.
- 8 bit halves memory and 4 bit cuts it to about a quarter with some rounding error.
- Weight-only quantization speeds up memory bound generation and W8A8 or FP8 speeds up compute bound work.

### 14.2 Important points to remember

- Smaller groups and calibrated methods reduce error especially at 4 bit.
- Always evaluate on your own task and check kernel support on your hardware.
- The next lesson covers int8 quantization a specific and widely supported precision level.

### 14.3 Quick revision

Quantization maps each weight to one of a small number of integer levels and keeps a scale to recover it approximately. It cuts memory by 2x to 4x and speeds up generation when fast kernels exist at the cost of some rounding error. The next lesson covers int8 quantization a specific and widely supported precision level.

