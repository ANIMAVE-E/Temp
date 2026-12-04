# Swish

*AI Engineer › Deep Learning Fundamentals › Activation Functions* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/swish

The previous lesson covered GELU grounded specifically in probability theory. Swish offers a similar smooth shape but it was discovered through systematic automated experimentation rather than derived from theory.

![An input multiplied by the sigmoid of itself producing a smooth self gated output](../images/swish/1785842903891-402534856.png)

*This is exactly what Swish does: it multiplies an input by its own sigmoid gating itself smoothly.*

---

## 1. Introduction

### 1.1 What is it?

Swish is a smooth activation function defined as f(x) = x * sigmoid(beta * x). In practice beta is almost always 1 so Swish is simply the input multiplied by its own sigmoid. With beta = 1 it is also called SiLU short for Sigmoid Linear Unit.

### 1.2 Why does it exist?

In 2017 Ramachandran Zoph and Le at Google Brain used an automated search to test many candidate activation formulas on real networks. Swish was among the best and beat ReLU on several image classification and translation benchmarks. The same formula with beta = 1 had been proposed a little earlier as SiLU but the search results are what made it popular.

### 1.3 Why should you learn it?

Swish illustrates an important modern trend: using automated search and experimentation not just human intuition to discover effective deep learning components.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Rather than a chef inventing a recipe purely from intuition imagine systematically testing thousands of ingredient combinations and keeping whichever ones taste best. Swish was found through this same kind of systematic automated search rather than pure human design.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants to use an activation function that has been empirically shown through rigorous automated testing to outperform common alternatives across many tasks. Swish offers exactly this kind of empirically validated performance.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without Swish and similar search-discovered functions the field would rely entirely on human intuition for activation function design potentially missing genuinely better options.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Self-gating | Using a function of the input itself to scale that same input |
| Automated search | Using algorithms to systematically explore many possible function designs |
| Empirical performance | How well a function actually performs in practice tested experimentally |

### 3.2 Fundamental principles

Swish multiplies an input by the sigmoid of that same input. This creates a self-gating mechanism where the input itself controls how much of it passes through. Like GELU it is not monotonic. It dips to about -0.28 near x = -1.28 and then returns toward zero for very negative inputs.

![Taking the input value multiplying it by its own sigmoid and the result being a smooth self-gated curve](../images/swish/1785757968011-70499158.png)

*This simple self-gating formula is the entire mathematical definition behind Swish.*

### 3.3 Important components

- The input value itself used both directly and inside the sigmoid.
- The sigmoid gate controlling how much of the input passes through.
- The resulting smooth curve similar in shape to GELU.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Calculate a neuron's weighted sum as usual.
> - Calculate the sigmoid of that same sum.
> - Multiply the original sum by this sigmoid value.
> - Pass this smooth self-gated result forward to the next layer.

### 4.2 Internal processing

Internally Swish reuses the sigmoid calculation covered earlier in this module combining it multiplicatively with the original input to produce its distinctive smooth shape.

### 4.3 Data flow

A weighted sum flows into both the direct multiplication and the sigmoid calculation with the two combined to produce Swish's final smoothly gated output.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Automated search tried many possible function shapes and Swish consistently outperformed hand-designed alternatives across a range of tasks. This search-based origin is unique among the activation functions covered in this module.

![Automated search trying many possible function shapes Swish consistently outperforming hand-designed alternatives and this search-based origin being unique among activation functions](../images/swish/1785757969338-34243345.png)

*This unusual systematic discovery process sets Swish apart from every other activation function covered in this module.*

### 5.2 Component interaction

- Swish is mathematically built directly on sigmoid covered earlier in this module using it as a self-gating mechanism.
- It shares a similar smooth shape and performance profile with GELU covered in the previous lesson.
- Softplus covered next offers yet another smooth alternative specifically as a smooth version of ReLU itself.

### 5.3 Scalability considerations

Swish is somewhat more computationally expensive than plain ReLU due to its internal sigmoid calculation though this cost is generally manageable in modern hardware.

### 5.4 Where it fits in production

Swish appears in efficient vision models such as EfficientNet and in the YOLOv5 and YOLOv8 detectors. Its biggest use today is inside SwiGLU the gated feedforward layer of Llama PaLM and many other large language models.

---

## 6. Examples

### 6.1 Beginner example

Check a manual Swish against PyTorch's built-in F.silu and find the lowest point of the curve.

```python
import torch
import torch.nn.functional as F

x = torch.linspace(-6, 6, 12001)
manual = x * torch.sigmoid(x)
built_in = F.silu(x)

print("manual matches F.silu:", torch.allclose(manual, built_in, atol=1e-6))
i = torch.argmin(built_in)
print(f"lowest point: x={x[i]:.3f}, swish={built_in[i]:.4f}")
print("swish(-6) =", round(F.silu(torch.tensor(-6.0)).item(), 4))
```

```text
manual matches F.silu: True
lowest point: x=-1.278, swish=-0.2785
swish(-6) = -0.0148
```

The manual formula and the built-in function agree. The curve bottoms out at about -0.28 and then creeps back toward zero so very negative inputs still give a small output and a small gradient.

### 6.2 Intermediate example

First vary beta to see how Swish moves between a near linear function and ReLU. Then build a SwiGLU feedforward block of the kind used in Llama style language models.

```python
import torch
import torch.nn as nn
import torch.nn.functional as F

def swish(x, beta):
    return x * torch.sigmoid(beta * x)

x = torch.tensor([-2.0, -0.5, 0.5, 2.0])
for beta in [0.1, 1.0, 10.0]:
    print(f"beta={beta:4}: {[round(v, 3) for v in swish(x, beta).tolist()]}")
print(f"relu     : {[round(v, 3) for v in F.relu(x).tolist()]}")

class SwiGLU(nn.Module):
    def __init__(self, d_model=64, d_hidden=172):
        super().__init__()
        self.gate = nn.Linear(d_model, d_hidden, bias=False)
        self.up = nn.Linear(d_model, d_hidden, bias=False)
        self.down = nn.Linear(d_hidden, d_model, bias=False)

    def forward(self, x):
        return self.down(F.silu(self.gate(x)) * self.up(x))

torch.manual_seed(0)
tokens = torch.randn(2, 8, 64)
print("SwiGLU output shape:", tuple(SwiGLU()(tokens).shape))
```

```text
beta= 0.1: [-0.9, -0.244, 0.256, 1.1]
beta= 1.0: [-0.238, -0.189, 0.311, 1.762]
beta=10.0: [-0.0, -0.003, 0.497, 2.0]
relu     : [0.0, 0.0, 0.5, 2.0]
SwiGLU output shape: (2, 8, 64)
```

A small beta makes Swish close to x / 2 and a large beta makes it almost identical to ReLU. In SwiGLU one projection goes through Swish and acts as a gate that multiplies a second projection element by element before the final down projection.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Meta's Llama models replace the plain transformer feedforward layer with SwiGLU. Swish is applied to one linear projection and the result gates a second projection. The Llama paper credits this change to earlier work showing gated layers beat ReLU and GELU at the same compute.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example implementing Swish and using PyTorch's equivalent SiLU function.

```text
x=-5: swish=-0.0335
x=-1: swish=-0.2689
x=0: swish=0.0000
x=1: swish=0.7311
x=5: swish=4.9665
Sequential(
  (0): Linear(in_features=10, out_features=16, bias=True)
  (1): SiLU()
  (2): Linear(in_features=16, out_features=1, bias=True)
)
```

```python
import torch
import torch.nn as nn
import numpy as np

def swish(x):
    return x * (1 / (1 + np.exp(-x)))

for x in [-5, -1, 0, 1, 5]:
    print(f"x={x}: swish={swish(x):.4f}")

model = nn.Sequential(
    nn.Linear(10, 16),
    nn.SiLU(),  # SiLU is PyTorch's name for Swish
    nn.Linear(16, 1)
)
print(model)
```

### 7.2 Code explanation

- The manual swish function directly implements the input times sigmoid formula.
- PyTorch calls this same function SiLU short for Sigmoid Linear Unit providing an optimized built-in implementation.

### 7.3 Best coding practices

- Use the framework's built-in SiLU implementation rather than a manual Swish calculation for both speed and stability.
- Consider Swish as an experimental alternative to ReLU when squeezing out extra performance genuinely matters.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing Swish under the name SiLU as a standard built-in activation function.
- TensorFlow also providing Swish as a standard built-in activation option.

### 8.2 Frameworks

Most major deep learning frameworks include Swish sometimes under the name SiLU as a readily available activation function.

### 8.3 Tools

Swish was found with a reinforcement learning controller that proposed formulas and trained small networks to score each one. Searches like this need large compute budgets so in daily work you simply use the built-in SiLU.

### 8.4 When to use each

Try Swish as an experimental alternative to ReLU or GELU especially in architectures where squeezing out extra empirical performance genuinely matters.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Empirically shown to outperform ReLU on several benchmark tasks.
- Smooth everywhere similar to GELU without ReLU's sharp corner.

### 9.2 Drawbacks

- More computationally expensive than plain ReLU due to its internal sigmoid calculation.
- Its benefit over GELU or ReLU is not always significant depending on the specific task.

### 9.3 Trade-offs

Swish offers empirically validated performance gains in many settings. But it trades away some computational simplicity compared to plain ReLU.

### 9.4 Common mistakes

- Assuming Swish always meaningfully outperforms ReLU or GELU when the actual benefit varies by task.
- Implementing Swish manually and inefficiently instead of using the framework's optimized SiLU function.

---

## 10. Best Practices

### 10.1 Industry standards

Try Swish as an experimental alternative when fine-tuning performance on established well-benchmarked architectures.

### 10.2 Optimization techniques

Use the framework's optimized SiLU implementation rather than a manual Swish calculation.

### 10.3 Performance recommendations

Compare Swish against ReLU and GELU empirically on your specific task before committing to any one choice.

---

## 11. Real Company Usage

### 11.1 Google Brain

Swish came from the 2017 Google Brain paper Searching for Activation Functions. Google's EfficientNet image models published in 2019 use Swish throughout.

### 11.2 Google MobileNetV3

MobileNetV3 for phones uses hard swish. It replaces the sigmoid with a cheap piecewise linear version so it runs fast on mobile chips. PyTorch provides it as nn.Hardswish.

### 11.3 Meta

Meta's Llama models use SwiGLU in every feedforward layer. Google's PaLM and many open models such as Mistral also use it.

### 11.4 Ultralytics YOLO

The YOLOv5 and YOLOv8 object detectors from Ultralytics use SiLU after their convolutions.

### 11.5 Production architecture

Swish is now one of the most used activations in large models mainly through SwiGLU. Plain Swish is common in efficient vision and detection models.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare training performance between ReLU GELU and Swish on the same classification problem.

### 12.2 Step-by-step implementation

1. Build three identical networks each using a different activation: ReLU GELU and Swish.
2. Train all three on the same dataset.
3. Compare final validation accuracy across the three.
4. Discuss which activation performed best and whether the difference was meaningful.

### 12.3 Production-ready approach

A production-ready approach experiments with Swish as one of several activation candidates selecting based on empirical validation performance for the specific task.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is manually implementing Swish inefficiently instead of using the framework's optimized SiLU function.

### 13.2 Debugging techniques

If a Swish-based model trains unusually slowly confirm the built-in SiLU implementation is being used rather than a manual calculation.

### 13.3 Monitoring

Monitor training speed and accuracy when experimenting with Swish comparing against ReLU and GELU baselines.

### 13.4 Logging

Log activation function choice alongside training results for easier comparison across experiments.

### 13.5 Security

There are no special security concerns unique to Swish beyond standard model handling practices.

### 13.6 Cost optimization

Use the optimized SiLU implementation to minimize the extra computational cost of Swish compared to plain ReLU.

---

## 14. Summary

### 14.1 Key takeaways

- Swish multiplies an input by its own sigmoid creating a self-gating mechanism.
- It was discovered through automated search rather than hand design.
- It has empirically outperformed ReLU on several benchmark tasks.

### 14.2 Important points to remember

- PyTorch calls Swish by the name SiLU.
- Compare it empirically against ReLU and GELU for your specific task.
- Use the framework's optimized implementation not a manual one.

### 14.3 Quick revision

Swish uses a self-gating formula input times its own sigmoid discovered through automated search to consistently outperform many hand-designed alternatives. The next lesson covers Softplus a smooth version of ReLU itself.

