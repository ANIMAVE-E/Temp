# He Initialization

*AI Engineer › Deep Learning Fundamentals › Weight Initialization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/he-initialization

The previous lesson covered Xavier initialization a scale well suited to tanh and sigmoid activations. He initialization adapts this same idea specifically for ReLU-family activations covered earlier in this course.

![Weights scaled specifically for ReLU based on the number of input units keeping variance stable](../images/he-initialization/1785843088916-553675795.png)

*This is exactly what He initialization does: it scales weights specifically to keep variance stable through ReLU layers.*

---

## 1. Introduction

### 1.1 What is it?

He initialization is a weight initialization scheme designed specifically for layers using ReLU or ReLU-family activations covered earlier in this course. It is named after Kaiming He the first author of the 2015 paper that introduced it which is why PyTorch calls it kaiming initialization. It draws weights with variance 2 / fan_in. For a normal distribution the standard deviation is √(2 / fan_in). For a uniform distribution the limit is √(6 / fan_in).

### 1.2 Why does it exist?

ReLU zeroes out roughly half of its inputs. Xavier initialization does not account for this. With Xavier each ReLU layer roughly halves the mean squared size of the signal so after 10 layers it has shrunk by about 2¹⁰ which is about a thousand times. He initialization exists to fix this specific mismatch.

### 1.3 Why should you learn it?

ReLU is one of the most commonly used activation functions in modern deep learning. He initialization is the standard well-matched choice for layers that use it.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> If a filter blocks half of the water flowing through a pipe the pipe before it needs to carry roughly twice as much water to maintain the same flow afterward. He initialization applies this same compensating idea to ReLU that blocks roughly half its inputs.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team training a deep ReLU network with Xavier initialization notices activations shrinking toward zero in later layers. He initialization is designed to directly fix this specific problem.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without He initialization deep ReLU networks can suffer from fading signals purely due to a mismatched initialization scale even before any other training issue arises.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| He initialization | A weight initialization scheme scaled specifically for ReLU-family activations |
| Fan-in | The number of inputs coming into a layer used in the He scale calculation |
| Variance compensation | Increasing the initial weight variance to offset ReLU zeroing out roughly half its inputs |
| Mode | Whether the scale uses fan-in to protect the forward signal or fan-out to protect the backward gradients |

### 3.2 Fundamental principles

He initialization sets Var(W) = 2 / fan_in. Compare this with Xavier's 2 / (fan_in + fan_out). When fan-in equals fan-out Xavier gives 1 / fan_in so He uses exactly double the variance. The factor 2 compensates for ReLU zeroing out about half of its input values. For Leaky ReLU with negative slope a the paper gives the more general Var(W) = 2 / ((1 + a²) × fan_in).

![ReLU zeroing out roughly half of its inputs the Xavier scale assuming no such zeroing and signal variance shrinking too fast with Xavier under ReLU](../images/he-initialization/1785761039196-958468202.png)

*This mismatch between Xavier's assumptions and ReLU's actual behavior is exactly what He initialization corrects.*

### 3.3 Important components

- Fan-in the number of inputs to a layer used to calculate the He scale.
- The doubled variance factor compensating specifically for ReLU's zeroing behavior.
- The ReLU activation function itself covered earlier in this course that this scheme is built around.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Count the fan-in for the layer being initialized.
> - Compute the scale. For a layer with 256 inputs the standard deviation is √(2 / 256) ≈ 0.088 and the uniform limit is √(6 / 256) ≈ 0.153.
> - Draw each weight randomly from a distribution using this He scale.
> - Repeat this process for every ReLU-activated layer in the network.

### 4.2 Internal processing

Internally the He scale is calculated from the fan-in value and used as the standard deviation or uniform limit for the random weight distribution. PyTorch also offers mode fan_out which uses the number of outputs instead. Fan-in keeps the forward activations steady and fan-out keeps the backward gradients steady. Both work well in practice.

### 4.3 Data flow

The layer's fan-in value flows into the He formula producing a scale value. This scale then flows into the random number generator used to set the layer's weights.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

He initialization doubles the variance compared to Xavier initialization compensating for ReLU zeroing out half the values keeping signal variance steady under ReLU.

![He initialization doubling the variance compared to Xavier compensating for ReLU zeroing out half the values and signal variance staying steady under ReLU](../images/he-initialization/1785761042913-745184878.png)

*This adjustment is the entire distinguishing feature of He initialization compared to Xavier initialization.*

### 5.2 Component interaction

- He initialization directly adapts Xavier initialization covered in the previous lesson for a different activation function.
- It is specifically matched to ReLU and its variants covered earlier in this course.
- Orthogonal initialization covered next takes a different approach. It makes every weight matrix preserve the length of the vectors it multiplies.

### 5.3 Scalability considerations

He initialization scales naturally to networks of any depth recalculating its scale per layer based on that layer's own fan-in.

### 5.4 Where it fits in production

He initialization is the standard choice for convolutional and fully connected layers using ReLU activations. It is usually set explicitly in the model code because framework defaults differ. Keras defaults to Glorot uniform and PyTorch's default for nn.Linear and nn.Conv2d uses a smaller uniform range of ±1/√fan_in.

---

## 6. Examples

### 6.1 Beginner example

Initialize a 256 to 128 layer with kaiming_normal_ and compare the measured spread with the formula. Note that the He standard deviation is larger than the Xavier one for the same layer.

```python
import math
import torch
import torch.nn as nn

torch.manual_seed(0)
layer = nn.Linear(256, 128)
nn.init.kaiming_normal_(layer.weight, mode="fan_in", nonlinearity="relu")
nn.init.zeros_(layer.bias)

print(f"Formula std sqrt(2/256): {math.sqrt(2 / 256):.4f}")
print(f"Actual std: {layer.weight.std().item():.4f}")
print(f"Xavier std for the same layer: {math.sqrt(2 / (256 + 128)):.4f}")

# Output:
# Formula std sqrt(2/256): 0.0884
# Actual std: 0.0880
# Xavier std for the same layer: 0.0722
```

### 6.2 Intermediate example

Stack thirty ReLU layers and print the root mean square of the activations at layer 1 then 10 then 20 and finally 30. With Xavier the mean square of the signal halves at every layer so the signal is practically zero by layer 30. With He it stays near its starting size.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
x = torch.randn(1000, 256)

def spread(init):
    h = x
    out = []
    for i in range(30):
        layer = nn.Linear(256, 256, bias=False)
        init(layer.weight)
        h = torch.relu(layer(h))
        if i in (0, 9, 19, 29):
            out.append(round(h.pow(2).mean().sqrt().item(), 4))
    return out

print("Xavier normal :", spread(nn.init.xavier_normal_))
print("He normal     :", spread(lambda w: nn.init.kaiming_normal_(w, nonlinearity="relu")))

# Output:
# Xavier normal : [0.7097, 0.0253, 0.0012, 0.0]
# He normal     : [1.002, 0.9027, 0.7476, 0.9072]
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> torchvision's ResNet models initialize every convolution with kaiming_normal_ using mode fan_out and nonlinearity relu. ResNet itself was published by the same Microsoft Research team that introduced He initialization.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example using He initialization with PyTorch.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
layer = nn.Linear(256, 128)
nn.init.kaiming_uniform_(layer.weight, nonlinearity="relu")
nn.init.zeros_(layer.bias)

print("Weight standard deviation:", round(layer.weight.std().item(), 4))

# Output:
# Weight standard deviation: 0.088
```

### 7.2 Code explanation

- nn.init.kaiming_uniform_ implements He initialization. It is named after Kaiming He and uses the fan-in and the nonlinearity type.
- Setting nonlinearity to relu applies the gain √2 which gives the variance 2 / fan_in. The printed 0.088 matches √(2 / 256).
- Without the nonlinearity argument PyTorch assumes leaky_relu with slope 0 which gives the same result as relu.

### 7.3 Best coding practices

- Use He initialization for layers followed by ReLU or a ReLU variant activation.
- Use Xavier initialization instead for layers followed by tanh or sigmoid activations.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing kaiming_uniform_ and kaiming_normal_ initialization functions.
- TensorFlow and Keras providing HeUniform and HeNormal initializers.

### 8.2 Frameworks

Most major frameworks provide He initialization as a built-in option. It is rarely the automatic default so you normally pass it explicitly when you build a ReLU network.

### 8.3 Tools

Model debugging tools can plot activation distributions across ReLU layers to confirm He initialization is keeping the signal scale steady.

### 8.4 When to use each

Use He initialization for ReLU-family activations. Use Xavier initialization for tanh or sigmoid activations covered in the previous lesson.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Keeps signal variance steady across layers specifically for ReLU-family activations.
- Widely supported as a default in modern deep learning frameworks.

### 9.2 Drawbacks

- Less well suited to tanh or sigmoid activations where Xavier initialization works better.
- Still requires knowing the activation function of each layer to apply correctly.

### 9.3 Trade-offs

He initialization trades a small amount of setup complexity for meaningfully more stable training in deep ReLU networks mirroring the same trade-off Xavier initialization makes for tanh and sigmoid networks.

### 9.4 Common mistakes

- Using Xavier initialization for ReLU layers missing out on He initialization's better-matched variance.
- Applying the same initialization scheme uniformly across a network mixing different activation functions.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice defaults to He initialization for ReLU-family layers that make up most modern convolutional and fully connected networks.

### 10.2 Optimization techniques

Check activation distributions early in training to confirm He initialization is keeping ReLU layer outputs in a reasonable range.

### 10.3 Performance recommendations

Rely on framework-provided He initialization functions rather than calculating the scale manually.

---

## 11. Real Company Usage

### 11.1 Google

Keras which was developed at Google provides the HeNormal and HeUniform initializers. Its Dense and Conv layers still default to glorot_uniform so Keras ReLU models need kernel_initializer set to he_normal or he_uniform explicitly.

### 11.2 Meta

torchvision maintained by the PyTorch team that started at Meta AI initializes the convolutions of its ResNet family with kaiming_normal_ in fan_out mode. The torch.nn.init module offers kaiming_uniform_ and kaiming_normal_ with mode and nonlinearity arguments.

### 11.3 Amazon

Apache MXNet which AWS supported for many years ships an initializer named MSRAPrelu. The name comes from Microsoft Research Asia where He initialization was developed and it implements the same ReLU and PReLU aware scale.

### 11.4 Microsoft

He initialization was introduced in the 2015 paper Delving Deep into Rectifiers by Kaiming He and colleagues at Microsoft Research Asia. With it they trained a 30 layer ReLU network that would not train with Xavier initialization. The same team then built ResNet which also used this initialization.

### 11.5 Production architecture

Production systems typically pair He initialization with ReLU-family layers and Xavier initialization with tanh or sigmoid layers within the same overall architecture.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a deep ReLU network with Xavier initialization and compare it against the same network using He initialization.

### 12.2 Step-by-step implementation

1. Build a deep network using ReLU activations throughout.
2. Initialize it once with Xavier initialization and once with He initialization.
3. Compare the activation distributions of each layer right after initialization.
4. Train both versions and compare their loss curves.

### 12.3 Production-ready approach

A production-ready approach uses He initialization by default for ReLU-family layers switching to Xavier initialization for tanh or sigmoid layers.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is using Xavier initialization throughout a network that actually uses ReLU activations leading to unnecessarily slow early training.

### 13.2 Debugging techniques

If activations shrink rapidly across ReLU layers check whether He initialization was applied correctly for those layers.

### 13.3 Monitoring

Monitor the variance of activations across ReLU layers right after initialization before any training happens.

### 13.4 Logging

Log which initialization scheme was used for each layer type especially in architectures mixing ReLU and other activations.

### 13.5 Security

There are no special security concerns unique to He initialization.

### 13.6 Cost optimization

Proper initialization can reduce the number of training epochs needed to reach stable convergence lowering overall training cost.

---

## 14. Summary

### 14.1 Key takeaways

- He initialization scales random weights specifically for ReLU-family activations.
- It uses roughly double the variance Xavier initialization would use compensating for ReLU zeroing out half its inputs.
- It is the standard default for convolutional and ReLU-activated layers.

### 14.2 Important points to remember

- Match He initialization to ReLU-family activations and Xavier initialization to tanh or sigmoid.
- The doubled variance compensates specifically for ReLU's zeroing behavior.
- Orthogonal initialization covered next takes a different approach entirely.

### 14.3 Quick revision

He initialization doubles the variance compared to Xavier initialization correctly compensating for ReLU zeroing out roughly half its inputs. The next lesson covers orthogonal initialization which takes a different approach by making each weight matrix preserve the length of the signals passing through it.

