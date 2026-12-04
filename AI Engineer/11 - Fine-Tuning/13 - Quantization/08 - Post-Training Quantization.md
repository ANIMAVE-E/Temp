# Post-Training Quantization

*AI Engineer › Fine-Tuning › Quantization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/post-training-quantization

The previous lesson covered quantization aware training simulating quantization during training. This final lesson in the module covers post-training quantization directly applying quantization to a model after it has already finished training without needing the original training pipeline.

![An already trained model quantized after training finishes with no access to the training pipeline needed](../images/post-training-quantization/1785869230256-143273667.png)

*This is exactly what post-training quantization does: it quantizes a model that is already fully trained without needing access to its original training pipeline or data.*

---

## 1. Introduction

### 1.1 What is it?

Post-training quantization or PTQ converts the weights and sometimes the activations of an already trained model to lower precision without any gradient updates. It needs only the trained weights and for some methods a few hundred calibration samples. Everything else in this module apart from QAT is a form of PTQ. Plain round to nearest int8 and int4 are the simplest forms and GPTQ AWQ and GGUF k-quants are smarter forms that cut the rounding error.

### 1.2 Why does it exist?

PTQ exists because most people who quantize a model did not train it and could not afford to retrain it. A 70B model took millions of GPU hours to train. PTQ of the same model takes minutes to hours on one machine and still cuts memory by two to four times.

### 1.3 Why should you learn it?

This last lesson of the module ties the earlier ones together. Once you know the PTQ design choices such as weight only or weights plus activations and per tensor or per channel or per group and static or dynamic scales you can read any quantized checkpoint name and know what it does and how much quality to expect.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Repackaging a finished product into a more compact box for shipping does not require going back to the factory that originally built it. Post-training quantization repackages a finished model the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fintech team in Mumbai serves an 8B open model for document Q&A. In BF16 it needs a 24 GB GPU with little room for the KV cache. With int8 weight PTQ it fits with room for longer contexts and with 4 bit AWQ it fits on a cheaper GPU. They never touch the original training data.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Quantization aware training from the previous lesson gives the best low bit accuracy but needs data GPUs and a training run. PTQ is the first thing to try. You only move to QAT if PTQ at your chosen bit width fails your evaluation.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Post-training quantization | Lowering precision of a trained model with no gradient updates |
| Weight only | Only weights are stored in low precision such as W8A16 or W4A16. Activations stay in 16 bit |
| Weight and activation | Both are quantized such as W8A8 int8 or FP8 so matrix multiplies run on low precision tensor cores |
| Granularity | How many values share one scale. Per tensor then per channel then per group such as 128 weights |
| Static scale | Activation scale fixed ahead of time from calibration data |
| Dynamic scale | Activation scale computed on the fly for every token or batch at inference time |
| Calibration data | A few hundred representative samples used to measure activation ranges or guide GPTQ and AWQ |

### 3.2 Fundamental principles

Every PTQ method answers three questions. What gets quantized which is weights only or weights and activations. At what granularity which is per tensor or per channel or per group. And how scales are chosen which is plain min max or a smarter search such as GPTQ error compensation or AWQ activation aware scaling. Finer granularity and smarter scale choice cost a little more storage or compute and buy back accuracy.

![QAT simulated during training itself compared with post-training quantization applied to a model that is already done](../images/post-training-quantization/1785869232225-386701468.png)

*This comparison is exactly the key distinction between these two approaches and why post-training quantization is so much more broadly accessible.*

### 3.3 Important components

- Weight only PTQ such as bitsandbytes int8 and NF4 and GPTQ and AWQ and GGUF. It cuts memory and speeds up memory bound decoding.
- Weight and activation PTQ such as SmoothQuant W8A8 and FP8. It also speeds up compute bound prefill on GPUs with int8 or FP8 tensor cores.
- Calibration data which sets static activation scales and guides GPTQ and AWQ. Data free methods such as bitsandbytes need none.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start with the trained full precision model and an evaluation set.
> - Pick the target format from your hardware. For example W4A16 for memory bound GPU serving or FP8 W8A8 for H100 class GPUs or GGUF for laptops.
> - Collect 128 to 512 calibration samples that look like real traffic if the method needs them.
> - Run the method layer by layer to compute scales and quantized weights.
> - Evaluate against the full precision model and keep sensitive layers such as lm_head in higher precision if needed.

### 4.2 Internal processing

For weights the method computes a scale per tensor channel or group and stores rounded integers plus scales. For static activation quantization it runs the calibration samples through the model and records the range of every layer's input to fix its scale. LLM activations have a few huge outlier channels which is why W8A8 int8 needs tricks such as SmoothQuant that moves the outlier scale into the weights. That is the same idea AWQ uses for protection.

![A fully trained model choosing a quantization method applying quantization with calibration data quantized model ready for deployment](../images/post-training-quantization/1785869233923-982542961.png)

*This flow is exactly the standard path most quantized models including many popular open-source ones actually take.*

### 4.3 Data flow

At inference a weight only model loads int4 or int8 weights and dequantizes them inside the matrix multiply kernel so activations stay in 16 bit. A W8A8 model quantizes each activation with its static or dynamic scale then runs an int8 or FP8 matrix multiply and rescales the result. The KV cache can also be quantized to FP8 or int8 which saves memory for long contexts.

![Post-training quantization working on any already-trained model much faster than retraining or quantization aware training](../images/post-training-quantization/1785869236384-23948386.png)

*This is exactly why post-training quantization dominates real-world practice despite quantization aware training sometimes achieving better accuracy.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A publicly released model has post-training quantization applied by anyone producing a quantized version without original training access widely shared and deployed by the community.

![A publicly released model with post-training quantization applied by anyone quantized version produced without training access widely shared](../images/post-training-quantization/1785869238063-118120299.png)

*This end-to-end view is exactly why post-training quantization is central to how the open-source community shares and deploys efficient model versions.*

### 5.2 Component interaction

- The next module covers Alignment Training including RLHF reward models and DPO.
- GPTQ AWQ and GGUF from earlier in this module are all PTQ methods. They differ in how they choose scales and in their target hardware.
- Quantization aware training from the previous lesson is the fallback when PTQ at your bit width is not accurate enough.

### 5.3 Scalability considerations

PTQ cost grows roughly linearly with model size because methods work one layer or block at a time. Round to nearest and bitsandbytes are almost instant. AWQ and GPTQ take minutes for a 7B model and hours for very large ones. Memory needed is mostly one layer's weights and activations at a time.

### 5.4 Where it fits in production

In production PTQ is a build step in the model release pipeline. Teams keep the full precision checkpoint as the source of truth and produce several quantized variants such as FP8 for H100 servers and AWQ int4 for cheaper GPUs and GGUF for local use. Each variant passes the same evaluation gate before release.

---

## 6. Examples

### 6.1 Beginner example

Run the PyTorch script in section 7. It trains a tiny network and compares 8 4 and 3 bit weight PTQ at two granularities plus W8A8 with static activation scales.

### 6.2 Intermediate example

Load Qwen2.5-1.5B-Instruct three ways on a GPU. BF16 then bitsandbytes int8 then bitsandbytes NF4. Compare memory footprint tokens per second and perplexity on the same text.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team serving an open 70B model on H100 GPUs converts it to FP8 W8A8 with dynamic per token activation scales. It halves weight memory compared with BF16 and uses the FP8 tensor cores. They check their evaluation suite and see a drop well under one point so they ship it without trying int4.

---

## 7. Code Implementation

### 7.1 Complete implementation

This PyTorch script trains a small classifier and then applies different kinds of PTQ to the trained weights with no further training. It uses symmetric round to nearest with a per tensor or per output channel scale and for W8A8 a static activation scale per layer measured on 256 calibration samples.

```python
import torch
import torch.nn as nn
import torch.nn.functional as F

torch.manual_seed(0)

X = torch.randn(4000, 20)
y = ((X[:, :10] ** 2).sum(1) > (X[:, 10:] ** 2).sum(1)).long()
X_train, y_train, X_test, y_test = X[:3000], y[:3000], X[3000:], y[3000:]

model = nn.Sequential(nn.Linear(20, 64), nn.ReLU(), nn.Linear(64, 64), nn.ReLU(), nn.Linear(64, 2))
opt = torch.optim.Adam(model.parameters(), lr=1e-2)
for _ in range(30):
    for i in range(0, 3000, 100):
        loss = F.cross_entropy(model(X_train[i:i + 100]), y_train[i:i + 100])
        opt.zero_grad()
        loss.backward()
        opt.step()

def quantize(t, bits, per_channel):
    qmax = 2 ** (bits - 1) - 1
    amax = t.abs().amax(dim=1, keepdim=True) if per_channel else t.abs().max()
    scale = amax.clamp(min=1e-8) / qmax
    return torch.clamp(torch.round(t / scale), -qmax, qmax) * scale

def run(x, w_bits=None, per_channel=False, act_scales=None):
    layers = [m for m in model if isinstance(m, nn.Linear)]
    for k, layer in enumerate(layers):
        w = layer.weight if w_bits is None else quantize(layer.weight, w_bits, per_channel)
        if act_scales is not None:
            x = torch.clamp(torch.round(x / act_scales[k]), -127, 127) * act_scales[k]
        x = F.linear(x, w, layer.bias)
        if k < len(layers) - 1:
            x = F.relu(x)
    return x

def calibrate(x):
    scales = []
    layers = [m for m in model if isinstance(m, nn.Linear)]
    for k, layer in enumerate(layers):
        scales.append(x.abs().max() / 127)
        x = F.linear(x, layer.weight, layer.bias)
        if k < len(layers) - 1:
            x = F.relu(x)
    return scales

def acc(out):
    return (out.argmax(1) == y_test).float().mean().item()

with torch.no_grad():
    act_scales = calibrate(X_train[:256])
    print(f"FP32:                        {acc(run(X_test)):.3f}")
    print(f"W8 per tensor:               {acc(run(X_test, 8)):.3f}")
    print(f"W4 per tensor:               {acc(run(X_test, 4)):.3f}")
    print(f"W4 per channel:              {acc(run(X_test, 4, True)):.3f}")
    print(f"W3 per tensor:               {acc(run(X_test, 3)):.3f}")
    print(f"W3 per channel:              {acc(run(X_test, 3, True)):.3f}")
    print(f"W8A8 static per channel:     {acc(run(X_test, 8, True, act_scales)):.3f}")

```

Running the file on CPU prints this.

```text
FP32:                        0.902
W8 per tensor:               0.904
W4 per tensor:               0.888
W4 per channel:              0.892
W3 per tensor:               0.852
W3 per channel:              0.866
W8A8 static per channel:     0.904
```

Int8 is essentially lossless here. Accuracy starts to fall at 4 bits and more at 3 bits and per channel scales recover part of the loss. Real LLMs behave the same way which is why 4 bit methods use per group scales of 128 and smarter scale choice like GPTQ and AWQ.

### 7.2 Code explanation

- quantize rounds a tensor to a symmetric signed grid. per_channel gives every output row its own scale while per tensor uses one scale for the whole matrix.
- calibrate runs 256 training samples through the float model and stores max abs / 127 of each layer's input as a static int8 activation scale.
- run applies the chosen weight quantization and optional activation quantization layer by layer with no training.
- The model is trained once and every row of output reuses the same weights so the differences come only from PTQ settings.

### 7.3 Best coding practices

- Use maintained tools for real models. bitsandbytes for quick int8 or NF4 loading and llm-compressor or the engine's own tools for GPTQ AWQ and FP8 checkpoints.
- Always evaluate on your task and not only on perplexity since small perplexity changes can hide big drops on reasoning or code.
- Keep embeddings and lm_head in higher precision unless memory is very tight.

For a real model the quickest PTQ path is loading it in 4 bit with bitsandbytes through Transformers. NF4 is a data free 4 bit format so no calibration data is needed. This needs a CUDA GPU and downloads the model.

```python
import torch
from transformers import AutoModelForCausalLM, AutoTokenizer, BitsAndBytesConfig

config = BitsAndBytesConfig(
    load_in_4bit=True,
    bnb_4bit_quant_type="nf4",
    bnb_4bit_compute_dtype=torch.bfloat16,
)
model_id = "Qwen/Qwen2.5-1.5B-Instruct"
model = AutoModelForCausalLM.from_pretrained(model_id, quantization_config=config, device_map="auto")
tokenizer = AutoTokenizer.from_pretrained(model_id)
print(f"Memory footprint: {model.get_memory_footprint() / 1e9:.2f} GB")

```

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- bitsandbytes for data free int8 and NF4 loading in Transformers.
- llm-compressor from the vLLM project for GPTQ AWQ SmoothQuant and FP8 checkpoints. It is the maintained successor for AutoAWQ style workflows while AutoGPTQ has given way to GPTQModel.
- torchao for PyTorch native int8 int4 and FP8 PTQ.
- llama.cpp llama-quantize for GGUF and NVIDIA TensorRT Model Optimizer for TensorRT-LLM.

### 8.2 Frameworks

Serving engines such as vLLM SGLang TGI and TensorRT-LLM load PTQ checkpoints directly and pick kernels based on the quantization config stored with the model.

### 8.3 Tools

lm-evaluation-harness and perplexity scripts measure quality loss. The engine's own benchmark tool measures throughput and latency for each variant.

### 8.4 When to use each

Use int8 or FP8 when you want almost no quality loss. Use 4 bit weight only methods when memory is the bottleneck. Use QAT only when PTQ at your bit width fails your evaluation.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Post-training quantization works on any already-trained model without needing the original training setup.
- It is much faster and simpler than quantization aware training or retraining.

### 9.2 Drawbacks

- Accuracy drops quickly below 4 bits where QAT does much better.
- W8A8 int8 is hard for LLMs without outlier handling such as SmoothQuant.
- Calibration based methods depend on calibration data that matches real traffic.

### 9.3 Trade-offs

Post-training quantization trades some potential accuracy for dramatically greater speed simplicity and accessibility.

### 9.4 Common mistakes

- Assuming post-training quantization always matches quantization aware training's accuracy without checking for a specific task.
- Skipping calibration data quality checks undermining the accuracy of methods like GPTQ or AWQ.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice defaults to post-training quantization as the standard approach reserving quantization aware training for accuracy-critical exceptions.

### 10.2 Optimization techniques

Choose a calibrated method like GPTQ or AWQ over naive quantization whenever aiming for aggressive precision levels like int4.

### 10.3 Performance recommendations

Validate accuracy on real evaluation data after post-training quantization regardless of which specific method is used.

---

## 11. Real Company Usage

### 11.1 Meta

Meta released official FP8 quantized versions of Llama 3.1 405B so it could be served on a single 8 GPU node.

### 11.2 Hugging Face

Transformers supports many PTQ backends such as bitsandbytes GPTQ AWQ torchao and FP8 through one quantization_config argument.

### 11.3 Qwen team

The Qwen team publishes official AWQ GPTQ int4 and int8 and GGUF variants of its models produced with PTQ.

### 11.4 vLLM

vLLM's llm-compressor library produces GPTQ AWQ SmoothQuant and FP8 checkpoints and vLLM serves them with optimised kernels.

### 11.5 NVIDIA

NVIDIA TensorRT Model Optimizer applies PTQ such as FP8 INT8 SmoothQuant and INT4 AWQ before deployment with TensorRT-LLM.

### 11.6 MIT Han Lab

The SmoothQuant and AWQ papers came from MIT's Han Lab and both methods are now built into mainstream serving stacks.

### 11.7 Production architecture

A typical production deployment pipeline defaults to post-training quantization since it works reliably regardless of where a model originally came from.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a PTQ report for one real open model that compares several quantized variants on memory speed and quality.

### 12.2 Step-by-step implementation

1. Pick a small model such as Qwen2.5-0.5B-Instruct and a 200 sample evaluation set from your domain.
2. Load it in BF16 then int8 and NF4 with bitsandbytes and download its official AWQ or GGUF variants.
3. Record memory footprint tokens per second and task accuracy for each variant.
4. Write a one page recommendation that picks a variant for a GPU server and for a laptop.

### 12.3 Production-ready approach

A production-ready approach uses an established post-training quantization library validates accuracy on real data and reserves quantization aware training only for accuracy-critical exceptions.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are quantizing lm_head or embeddings and losing a lot of quality and setting static activation scales from calibration data that does not include the chat template or long prompts. Another is a model that loads but is slower than BF16 because the GPU lacks the needed int4 or FP8 kernels.

### 13.2 Debugging techniques

Quantize one layer type at a time to find the sensitive ones. Compare per layer outputs of the quantized and full precision models on the same input and look for layers with a much larger error than the rest.

### 13.3 Monitoring

Monitor accuracy and real-world quality for post-training quantized models especially after any change in quantization method or calibration data.

### 13.4 Logging

Log the exact post-training quantization method and calibration data used for every deployed model.

### 13.5 Security

Treat post-training quantized models with the same access controls as their full precision originals.

### 13.6 Cost optimization

Post-training quantization's speed and simplicity make it one of the most cost-effective ways to prepare a model for efficient deployment.

---

## 14. Summary

### 14.1 Key takeaways

- PTQ lowers precision of a trained model with no gradient updates and is how almost all quantized checkpoints are made.
- Its key choices are weight only or weight and activation and the scale granularity and how scales are found.
- Int8 and FP8 are usually near lossless while 4 bit needs per group scales and methods like GPTQ or AWQ and below 4 bits QAT often wins.

### 14.2 Important points to remember

- Default to post-training quantization unless accuracy needs demand quantization aware training.
- Use good calibration data with methods like GPTQ or AWQ for the best results.
- The next module covers Alignment Training including RLHF reward models and DPO.

### 14.3 Quick revision

PTQ quantizes a trained model without retraining. Choose weight only or W8A8 based on hardware and pick per channel or per group scales and a method such as GPTQ AWQ or SmoothQuant then evaluate before shipping. The next module covers Alignment Training including RLHF reward models and DPO.

