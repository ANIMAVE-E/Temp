# Quantization

*AI Engineer › Deep Learning Fundamentals › Production Deep Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/quantization

Quantization stores numbers with fewer bits. It is used on model weights to make a network smaller and faster and on embedding vectors to make a vector index smaller. This lesson focuses on quantizing model weights and shows the exact math behind it so the same idea is easy to recognise when it appears in vector search.

![Full precision weights reduced to lower numerical precision producing a smaller faster model](../images/quantization/1785844301868-961309864.png)

*This is exactly what quantization does: it reduces numerical precision to shrink a model and speed it up.*

---

## 1. Introduction

### 1.1 What is it?

Quantization reduces the numeric precision used to store a model's weights (and sometimes its activations). A 32 bit float becomes an 8 bit or 4 bit integer plus a small scale factor. The model becomes smaller and faster while keeping most of its accuracy.

### 1.2 Why does it exist?

Quantization exists because 32 bit floats carry far more precision than a trained network needs. A 7 billion parameter model needs about 28 GB in float32 but only about 7 GB in int8 and about 3.5 GB in 4 bit. That difference decides whether the model fits on one GPU a laptop or a phone at all.

### 1.3 Why should you learn it?

Quantization is one of the most common techniques for deploying models efficiently. Almost every open LLM you run locally is a quantized version and every vector database offers some form of vector quantization. Knowing the math lets you predict how much memory you save and where accuracy will suffer.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Rounding prices to the nearest rupee instead of tracking every paisa still gives a useful picture of a monthly budget while being much simpler to work with. Quantization applies this same idea to a model's weights using less precise numbers that are still close enough to work well.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needs to deploy a model on a device with limited memory and compute like a phone or an edge device. Quantization solves this by shrinking the model's size and speeding up inference often with only a small accuracy trade-off.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without quantization deploying large models on memory or compute constrained hardware would be far more difficult since full-precision weights demand more resources than many devices can provide.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Quantization | Reducing the numeric precision used to represent a model's weights or activations |
| Precision | How many bits are used to represent each numeric value |
| Scale | The step size between two neighbouring integer levels so that real value ≈ (integer − zero point) × scale |
| Zero point | The integer that represents the real value 0 in asymmetric quantization |
| Per-tensor vs per-channel | One scale for a whole weight matrix versus one scale for each output row which is more accurate |
| Post-training quantization | Applying quantization after a model has already been fully trained |
| Quantization-aware training | Simulating the rounding during training so the model learns to tolerate it |

### 3.2 Fundamental principles

Weights stored as 32 bit numbers are converted to 8 bit numbers. Each 8 bit integer can take only 256 values so the range of the real weights is cut into 256 equal steps. Every weight is rounded to its nearest step. The result is a model about four times smaller with similar accuracy.

![Weights stored as 32-bit numbers converting to 8-bit numbers producing a smaller faster model with similar accuracy](../images/quantization/1785782422662-363814965.png)

*This precision reduction is exactly what makes quantization such an effective widely used optimization technique.*

### 3.3 Important components

- The original full-precision weights typically stored as 32-bit numbers.
- A quantization process converting these weights to a lower precision format like 8-bit numbers.
- A calibration step ensuring the lower precision weights still represent the original values accurately enough.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start with a fully trained model using standard full-precision weights.
> - Analyze the range of values these weights actually take a step called calibration.
> - Convert the weights to a lower precision format based on this calibration.
> - Validate that the quantized model still performs acceptably on the target task.

### 4.2 Internal processing

Internally quantization is a simple affine mapping. For 8 bit unsigned integers the scale is (max − min) / 255 and the zero point is round(−min / scale). A weight x becomes q = round(x / scale) + zero point clipped to 0 to 255. To use it again the model computes (q − zero point) × scale. The rounding error for any weight is at most half a step which is scale / 2.

```python
import numpy as np

weights = np.array([-1.8, -0.5, 0.0, 0.3, 0.9, 2.4], dtype=np.float32)

scale = (weights.max() - weights.min()) / 255
zero_point = int(np.round(-weights.min() / scale))
q = np.clip(np.round(weights / scale) + zero_point, 0, 255).astype(np.uint8)
restored = (q.astype(np.float32) - zero_point) * scale

print(round(float(scale), 5), zero_point)              # 0.01647 109
print(q)                                               # [  0  79 109 127 164 255]
print(np.round(restored, 3))                           # [-1.795 -0.494  0.     0.296  0.906  2.405]
print(round(float(np.abs(weights - restored).max()), 4))   # 0.0059
```

The largest error is 0.0059 which is below half a step (0.0082). Notice that one large weight such as 2.4 stretches the range and makes every step bigger. That is why outlier weights hurt quantization and why per-channel scales which give each row its own range work better than one scale for the whole matrix.

### 4.3 Data flow

Full-precision weights flow through the quantization process producing lower-precision weights that flow into a smaller faster version of the model.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A full-precision model is larger and has slower inference. A quantized model is smaller and has faster inference. Quantization adjusts this balance between size speed and accuracy.

![A full precision model being larger with slower inference and a quantized model being smaller with faster inference with quantization adjusting this balance](../images/quantization/1785782424228-859983795.png)

*This size and speed improvement is exactly what makes quantization such a valuable tool for efficient model deployment.*

### 5.2 Component interaction

- Quantization can be combined with compilers such as TensorRT or ONNX Runtime which run int8 kernels directly on the hardware.
- QLoRA uses 4 bit quantization of a frozen base model so that fine-tuning fits on a single GPU.
- Pruning offers a complementary way to reduce model size by removing weights entirely instead of storing them with fewer bits.
- In vector search the same scalar quantization stores each embedding coordinate as int8 instead of float32 and product quantization pushes the idea further by encoding whole groups of coordinates with one code.

### 5.3 Scalability considerations

Quantized models require significantly less memory making it possible to deploy larger models on more constrained hardware than would otherwise be feasible.

### 5.4 Where it fits in production

Quantization is widely used in production for deploying models on mobile devices edge hardware and other resource-constrained environments.

Vector databases use the same trick on embeddings. A 768 dimensional float32 embedding takes 3072 bytes. Storing each coordinate as int8 cuts it to 768 bytes and binary quantization with one bit per coordinate cuts it to 96 bytes. The lost precision is usually recovered by re-scoring the top candidates with the original vectors.

---

## 6. Examples

### 6.1 Beginner example

Quantize a small array of weights by hand using the scale and zero point formulas from section 4.2 then compare the restored values with the originals. Next quantize a real PyTorch layer and compare its storage size before and after as shown in section 7.

### 6.2 Intermediate example

Measure the accuracy difference between a full-precision model and quantized versions of it at 8 4 and 2 bits on a held-out test set. The code below trains a tiny classifier and then rounds its weights to each bit width.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
X = torch.randn(2000, 20)
y = (X[:, :5].sum(dim=1) > 0).long()
X_train, y_train, X_test, y_test = X[:1500], y[:1500], X[1500:], y[1500:]

model = nn.Sequential(nn.Linear(20, 64), nn.ReLU(), nn.Linear(64, 2))
optimizer = torch.optim.Adam(model.parameters(), lr=0.01)
for _ in range(200):
    optimizer.zero_grad()
    loss = nn.functional.cross_entropy(model(X_train), y_train)
    loss.backward()
    optimizer.step()

def fake_quantize(weight, bits):
    levels = 2 ** (bits - 1) - 1
    scale = weight.abs().amax(dim=1, keepdim=True) / levels
    return torch.round(weight / scale).clamp(-levels, levels) * scale

def accuracy(m):
    with torch.no_grad():
        return (m(X_test).argmax(dim=1) == y_test).float().mean().item()

print("float32:", round(accuracy(model), 3))
original = [layer.weight.data.clone() for layer in (model[0], model[2])]
for bits in [8, 4, 2]:
    for layer, w in zip((model[0], model[2]), original):
        layer.weight.data = fake_quantize(w, bits)
    print(f"int{bits}:", round(accuracy(model), 3))
# float32: 0.97
# int8: 0.97
# int4: 0.972
# int2: 0.946
```

8 bit and 4 bit weights keep the accuracy of this small model while 2 bit weights (only three levels −1 0 and 1 times the scale) start to lose it. Large language models behave the same way in broad terms: int8 is usually close to lossless and 4 bit needs careful methods such as GPTQ AWQ or NF4 to stay close.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Phones run quantized models for keyboard suggestions speech and camera features. Locally run LLMs are almost always distributed as 4 bit or 8 bit files in formats such as GGUF so that a 7 billion parameter model fits in a few gigabytes of RAM.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of post-training int8 weight quantization written in plain PyTorch. It uses one scale per output row (per-channel symmetric quantization) and stores the weights as real int8 tensors.

```python
import torch
import torch.nn as nn

def quantize_per_channel(weight):
    scale = weight.abs().amax(dim=1, keepdim=True) / 127
    q = torch.clamp(torch.round(weight / scale), -127, 127).to(torch.int8)
    return q, scale

class Int8Linear(nn.Module):
    def __init__(self, linear):
        super().__init__()
        q, scale = quantize_per_channel(linear.weight.data)
        self.register_buffer("q_weight", q)
        self.register_buffer("scale", scale)
        self.register_buffer("bias", linear.bias.data.clone())

    def forward(self, x):
        weight = self.q_weight.float() * self.scale
        return x @ weight.T + self.bias

torch.manual_seed(0)
model = nn.Sequential(nn.Linear(100, 50), nn.ReLU(), nn.Linear(50, 10)).eval()
quantized_model = nn.Sequential(Int8Linear(model[0]), nn.ReLU(), Int8Linear(model[2])).eval()

def weight_bytes(m):
    return sum(t.numel() * t.element_size() for t in list(m.parameters()) + list(m.buffers()))

x = torch.randn(4, 100)
with torch.no_grad():
    gap = (model(x) - quantized_model(x)).abs().max().item()
print("Original:", weight_bytes(model), "bytes")       # Original: 22240 bytes
print("Quantized:", weight_bytes(quantized_model), "bytes")   # Quantized: 5980 bytes
print("Largest output difference:", round(gap, 4))   # Largest output difference: 0.0032
```

### 7.2 Code explanation

- quantize_per_channel finds the largest absolute weight in each output row and maps it to 127 so every row uses the full int8 range.
- Int8Linear keeps the weights as int8 plus one float scale per row and turns them back into floats only inside forward.
- The weights shrink from 22240 bytes to 5980 bytes (close to four times smaller) and the outputs change by at most 0.0032.
- This example saves memory but still multiplies in float. Real speed gains come from int8 kernels in tools such as torchao ONNX Runtime or TensorRT which multiply the integers directly.

PyTorch's older built-in helper torch.ao.quantization.quantize_dynamic still appears in many tutorials. Current PyTorch marks that whole module as deprecated and points users to the quantize_ API in the separate torchao library so check the PyTorch documentation for the version you use before copying old code.

### 7.3 Best coding practices

- Always validate a quantized model's accuracy on representative data before deploying it.
- Choose a quantization approach like dynamic or static that fits the specific model and deployment target.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- torchao the PyTorch team's library for int8 int4 and float8 quantization of PyTorch models.
- LiteRT (formerly TensorFlow Lite) offering post-training quantization for mobile and edge deployment.
- ONNX Runtime with static and dynamic int8 quantization tools for exported models.
- bitsandbytes providing 8 bit and 4 bit (NF4) loading for Hugging Face transformers models.
- llama.cpp and the GGUF file format used to run quantized LLMs on laptops and phones.

### 8.2 Frameworks

Most major deep learning frameworks include built-in support for quantizing trained models.

### 8.3 Tools

Model evaluation tools help measure the accuracy trade-off introduced by quantization on a specific task.

### 8.4 When to use each

Use quantization when deploying to memory or compute constrained hardware. Skip it when maximum accuracy matters more than efficiency and resources are ample.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Significantly reduces model size and memory usage.
- Often speeds up inference especially on hardware optimized for lower precision computation.

### 9.2 Drawbacks

- Can introduce a small accuracy loss compared to the full-precision model.
- Some model architectures are more sensitive to quantization than others.

### 9.3 Trade-offs

Quantization reduces size and speeds up inference but this efficiency gain can come with a small accuracy trade-off that needs careful validation.

### 9.4 Common mistakes

- Applying quantization without validating the resulting accuracy on real data.
- Using an inappropriate quantization approach for a model architecture sensitive to precision loss.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice validates quantized models carefully against representative test data before deploying them to production.

### 10.2 Optimization techniques

Combine quantization with other optimization techniques like TensorRT covered in the previous lesson for maximum efficiency.

### 10.3 Performance recommendations

Benchmark both accuracy and speed after quantization to confirm it meets the specific deployment requirements.

---

## 11. Real Company Usage

### 11.1 Google

Google documents post-training quantization in LiteRT (formerly TensorFlow Lite) as a standard step for shipping models to Android phones and edge devices.

### 11.2 OpenAI

OpenAI released its open-weight gpt-oss models in 2025 with the mixture-of-experts weights already quantized to the 4 bit MXFP4 format so the larger model fits on a single 80 GB GPU.

### 11.3 Meta

Meta released quantized versions of its Llama 3.2 1B and 3B models in 2024 for on-device use and maintains ExecuTorch for running quantized PyTorch models on phones.

### 11.4 Hugging Face

The Hugging Face transformers library can load models in 8 bit or 4 bit through integrations such as bitsandbytes and its model hub hosts thousands of community quantized checkpoints.

### 11.5 llama.cpp

The open-source llama.cpp project made the GGUF format popular. GGUF files store LLM weights in 2 to 8 bit variants so that people can run large models on ordinary laptops.

### 11.6 Microsoft

Microsoft ships quantization tools in ONNX Runtime and its Olive optimization toolkit for preparing quantized models for CPUs GPUs and NPUs.

### 11.7 Production architecture

A typical production system deploys a quantized version of a model to resource-constrained environments validating accuracy carefully before rollout.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Quantize a trained model and compare its size speed and accuracy against the original full-precision version.

### 12.2 Step-by-step implementation

1. Train or load a full-precision model.
2. Apply post-training quantization to reduce its numeric precision.
3. Measure the resulting model size and inference speed.
4. Compare accuracy between the original and quantized versions on a test dataset.

### 12.3 Production-ready approach

A production-ready approach validates quantized models thoroughly against production-representative data before deploying them to resource-constrained environments.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is applying quantization without checking whether the specific model architecture is sensitive to precision loss.

### 13.2 Debugging techniques

If accuracy drops significantly after quantization try a different quantization approach or calibration method.

### 13.3 Monitoring

Monitor accuracy metrics closely after deploying a quantized model watching for any unexpected degradation.

### 13.4 Logging

Log the quantization method and settings used for each deployed model for reproducibility.

### 13.5 Security

Verify quantized model files come from a trusted validated source before deploying them in production.

### 13.6 Cost optimization

Quantization directly reduces memory and compute requirements lowering infrastructure costs for serving models at scale.

---

## 14. Summary

### 14.1 Key takeaways

- Quantization reduces a model's numeric precision making it smaller and faster.
- It can introduce a small accuracy trade-off that needs careful validation.
- It is widely used for deploying models on resource-constrained hardware.

### 14.2 Important points to remember

- Quantization can be combined with tools like TensorRT or ONNX Runtime for even greater efficiency.
- Different model architectures respond differently to quantization and outlier weights are the usual cause of accuracy loss.
- Pruning is the complementary technique that removes weights that matter less instead of storing them with fewer bits.

### 14.3 Quick revision

Quantization maps real numbers to a small set of integer levels using a scale and a zero point. This shrinks a model about four times at 8 bits and about eight times at 4 bits while keeping most of its accuracy. The same idea compresses embedding vectors in vector search where product quantization takes it a step further.

