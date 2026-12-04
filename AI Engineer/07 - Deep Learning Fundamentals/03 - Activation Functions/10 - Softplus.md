# Softplus

*AI Engineer › Deep Learning Fundamentals › Activation Functions* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/softplus

The previous lesson covered Swish discovered through automated search. Softplus takes a more direct approach offering a smooth mathematically well-behaved version of ReLU itself.

![Any real input passed through a smooth approximation of ReLU always staying positive](../images/softplus/1785842905396-597699075.png)

*This is exactly what softplus does: it behaves like ReLU but stays smooth and always positive.*

---

## 1. Introduction

### 1.1 What is it?

Softplus is a smooth activation function defined as softplus(x) = ln(1 + e^x). It closely resembles ReLU's overall shape but replaces the sharp corner at zero with a gentle curve. For large positive x it is almost exactly x and for large negative x it is almost exactly 0.

### 1.2 Why does it exist?

Some applications need ReLU's general shape but require a smooth differentiable function everywhere. Softplus exists to provide exactly this smooth alternative.

### 1.3 Why should you learn it?

Softplus is particularly useful whenever a model needs a guaranteed strictly positive output making it a valuable specialized tool to have available.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Sanding down a sharp corner on a piece of furniture makes it smoother to the touch while keeping the overall shape essentially the same. Softplus does this same smoothing to ReLU's one sharp corner.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team modeling a quantity that must always be strictly positive like a variance or a rate wants an activation function that guarantees this property. Softplus provides exactly this guaranteed positive output.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without Softplus modeling a strictly positive quantity smoothly would require a less natural more awkward activation function choice.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Smooth approximation | A function that closely resembles another but without any sharp corners |
| Strictly positive output | An output value that is always greater than zero never equal to it |
| Logarithmic formula | The specific mathematical formula involving a logarithm that defines Softplus |

### 3.2 Fundamental principles

Softplus uses the natural logarithm and the exponential function to produce a curve that tracks ReLU but smooths out the corner at zero. Mathematically the output is always above zero. In float32 arithmetic though an input below about -104 makes e^x underflow to 0 so the stored output becomes exactly 0. Models therefore add a tiny constant when they need a value that can never be zero.

![ReLU having a sharp corner right at zero Softplus rounding that corner into a gentle curve and softplus having the same overall shape but smooth](../images/softplus/1785758052949-720032506.png)

*This gentle rounding of ReLU's one sharp point is the entire idea behind Softplus.*

### 3.3 Important components

- The logarithmic formula defining Softplus's exact smooth curve.
- The smoothed corner replacing ReLU's sharp transition at zero.
- The strictly positive output range never reaching exactly zero.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Calculate a neuron's weighted sum as usual.
> - Apply the Softplus formula involving an exponential and a logarithm.
> - Get a smooth always strictly positive output value.
> - Pass this result forward to the next layer.

### 4.2 Internal processing

Internally Softplus computes the natural logarithm of one plus the exponential of the input. Its derivative is exactly the sigmoid function from earlier in this module. So the gradient is close to 0 for very negative inputs and close to 1 for large positive inputs.

### 4.3 Data flow

A weighted sum flows into the Softplus formula producing a smooth strictly positive output that flows forward as the neuron's output.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Softplus never outputs exactly zero staying always positive even for very negative inputs. This makes it especially useful whenever a strictly positive output is genuinely required.

![Softplus never outputting exactly zero output staying always positive even for very negative inputs and this being useful whenever a strictly positive output is required](../images/softplus/1785758054505-774642064.png)

*This strictly positive guarantee is exactly why Softplus is chosen for specific specialized modeling needs.*

### 5.2 Component interaction

- Softplus offers a smooth alternative to ReLU covered earlier in this module sharing a similar overall shape.
- Its strictly positive output makes it useful for modeling parameters like variance in probabilistic models.
- This closes out the individual-neuron activation functions covered in this module. Softmax covered next instead converts an entire layer of outputs into probabilities together.

### 5.3 Scalability considerations

Softplus is more computationally expensive than plain ReLU due to its logarithmic and exponential calculations though this cost is manageable for its specific specialized use cases.

### 5.4 Where it fits in production

Softplus is commonly used in production specifically when a model needs to output a guaranteed strictly positive value like a predicted variance.

---

## 6. Examples

### 6.1 Beginner example

Compute softplus and its gradient for three inputs and compare the gradient with the sigmoid of the same inputs. Then look at what float32 does with a very negative input.

```python
import torch
import torch.nn.functional as F

x = torch.tensor([-2.0, 0.0, 3.0], requires_grad=True)
F.softplus(x).sum().backward()

print("softplus:          ", [round(v, 4) for v in F.softplus(x).tolist()])
print("its gradient:      ", [round(v, 4) for v in x.grad.tolist()])
print("sigmoid of inputs: ", [round(v, 4) for v in torch.sigmoid(x).tolist()])
print("softplus(-200) in float32:", F.softplus(torch.tensor(-200.0)).item())
```

```text
softplus:           [0.1269, 0.6931, 3.0486]
its gradient:       [0.1192, 0.5, 0.9526]
sigmoid of inputs:  [0.1192, 0.5, 0.9526]
softplus(-200) in float32: 0.0
```

The gradient column matches sigmoid exactly. The last line shows the underflow case. On paper softplus(-200) is a tiny positive number but in float32 it is stored as 0.

### 6.2 Intermediate example

Build a regression model that predicts both a mean and a variance. The noise in the data grows with the size of the first feature. Softplus plus a small constant keeps the predicted variance valid and the Gaussian negative log likelihood loss trains both outputs.

```python
import torch
import torch.nn as nn
import torch.nn.functional as F

class MeanVarianceHead(nn.Module):
    def __init__(self, n_features):
        super().__init__()
        self.body = nn.Sequential(nn.Linear(n_features, 32), nn.ReLU())
        self.mean = nn.Linear(32, 1)
        self.raw_var = nn.Linear(32, 1)

    def forward(self, x):
        h = self.body(x)
        variance = F.softplus(self.raw_var(h)) + 1e-6
        return self.mean(h), variance

torch.manual_seed(0)
x = torch.randn(512, 3)
noise_scale = 0.1 + x[:, :1].abs()
y = x.sum(dim=1, keepdim=True) + noise_scale * torch.randn(512, 1)

model = MeanVarianceHead(3)
optimizer = torch.optim.Adam(model.parameters(), lr=0.01)
loss_fn = nn.GaussianNLLLoss()

for _ in range(300):
    optimizer.zero_grad()
    mean, var = model(x)
    loss = loss_fn(mean, y, var)
    loss.backward()
    optimizer.step()

mean, var = model(x)
print(f"smallest predicted variance: {var.min().item():.4f}")
print(f"all variances positive: {bool((var > 0).all())}")

probe = torch.tensor([[0.0, 0.0, 0.0], [2.0, 0.0, 0.0]])
_, probe_var = model(probe)
print("predicted std at x0=0 and x0=2:", [round(v, 2) for v in probe_var.sqrt().squeeze().tolist()])
```

```text
smallest predicted variance: 0.0224
all variances positive: True
predicted std at x0=0 and x0=2: [0.22, 2.4]
```

Every predicted variance is positive and the model has learned that the noise is small near x0 = 0 and large at x0 = 2. The true noise there is 0.1 and 2.1. After only 300 steps the model already has the right pattern even though the exact numbers are still a little off.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Amazon's DeepAR forecasting model predicts a full probability distribution for each future time step. For the Gaussian version the paper computes the standard deviation with softplus so it always stays positive. DeepAR is available as a built-in algorithm in Amazon SageMaker.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example implementing Softplus in a numerically stable way and comparing it against ReLU and a naive formula.

```python
import numpy as np

def softplus(x):
    return np.logaddexp(0, x)

def relu(x):
    return np.maximum(0, x)

for x in [-5, -1, 0, 1, 5]:
    print(f"x={x}: relu={relu(x)}, softplus={softplus(x):.4f}")

print("naive at x=1000:", np.log(1 + np.exp(np.float64(1000))))
print("stable at x=1000:", softplus(1000.0))
```

```text
x=-5: relu=0, softplus=0.0067
x=-1: relu=0, softplus=0.3133
x=0: relu=0, softplus=0.6931
x=1: relu=1, softplus=1.3133
x=5: relu=5, softplus=5.0067
naive at x=1000: inf
stable at x=1000: 1000.0
```

NumPy also prints an overflow warning for the naive line because e^1000 is far too large for a float.

### 7.2 Code explanation

- np.logaddexp(0, x) computes ln(e^0 + e^x) which is exactly softplus without ever forming a huge e^x.
- Comparing outputs shows how closely softplus tracks ReLU away from zero. At x = 0 it gives ln 2 which is about 0.6931.
- The naive formula returns inf for x = 1000 while the stable one returns 1000.

### 7.3 Best coding practices

- Use Softplus specifically when a strictly positive output is genuinely required like for variance or scale parameters.
- Use a numerically stable implementation for large positive inputs since the exponential term can otherwise overflow.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch provides nn.Softplus(beta=1, threshold=20). Above the threshold it simply returns the input which avoids overflow.
- TensorFlow provides tf.nn.softplus and TensorFlow Probability uses a Softplus bijector to keep scale parameters positive.
- NumPy has np.logaddexp which gives a stable softplus for experiments.

### 8.2 Frameworks

Most probabilistic deep learning frameworks include Softplus as a standard tool for producing strictly positive outputs.

### 8.3 Tools

Probabilistic modeling libraries commonly use Softplus internally to ensure variance and scale parameters remain valid.

### 8.4 When to use each

Use Softplus specifically when a model output must be strictly positive and ReLU or its variants otherwise.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides a smooth version of ReLU's overall shape.
- Guarantees a strictly positive output useful for specific modeling needs.

### 9.2 Drawbacks

- More computationally expensive than plain ReLU.
- Its logarithmic formula can suffer from numerical overflow for very large inputs without careful implementation.

### 9.3 Trade-offs

Softplus provides smoothness and a strictly positive output guarantee. But it trades away plain ReLU's computational simplicity and speed.

### 9.4 Common mistakes

- Using Softplus generally as a ReLU replacement without an actual need for a strictly positive output.
- Implementing Softplus naively without numerical stability precautions for large inputs.

---

## 10. Best Practices

### 10.1 Industry standards

Use Softplus specifically for modeling quantities that must remain strictly positive like variance or scale parameters.

### 10.2 Optimization techniques

Use the framework's numerically stable built-in Softplus implementation rather than a naive manual formula.

### 10.3 Performance recommendations

Reserve Softplus for its specific use cases using plain ReLU elsewhere for better computational efficiency.

---

## 11. Real Company Usage

### 11.1 Amazon

Amazon's DeepAR paper uses softplus to produce the standard deviation of its Gaussian output and the shape parameter of its negative binomial output. Both must be positive.

### 11.2 Google

TensorFlow Probability from Google uses the Softplus bijector as a standard way to map an unconstrained number to a positive scale parameter.

### 11.3 Mamba

The Mamba sequence model from Carnegie Mellon and Princeton applies softplus to compute its step size parameter which must be positive.

### 11.4 YOLOv4

The Mish activation used in the YOLOv4 detector is defined as x * tanh(softplus(x)). Softplus is a building block inside it.

### 11.5 Production architecture

Production forecasting and probabilistic models commonly use softplus on output heads that predict variances scales or rates. Hidden layers usually stay with ReLU or GELU.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a simple probabilistic regression model that uses Softplus to predict a strictly positive variance parameter.

### 12.2 Step-by-step implementation

1. Build a network predicting both a mean and a variance for a regression target.
2. Use Softplus specifically on the variance output to guarantee it stays positive.
3. Train the model and confirm the variance predictions are always positive.
4. Discuss why this positivity guarantee matters for the underlying probability math.

### 12.3 Production-ready approach

A production-ready approach uses Softplus specifically for any output requiring a strictly positive guarantee using ReLU elsewhere.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Two bugs are common. A naive formula overflows to inf for large positive inputs. And for very negative inputs softplus underflows to exactly 0 so a variance becomes zero and the log likelihood blows up. Use the built-in function and add a small constant such as 1e-6.

### 13.2 Debugging techniques

If Softplus produces unexpected infinite or NaN values check whether a numerically stable implementation is actually being used.

### 13.3 Monitoring

Monitor for any unexpected non-positive or invalid values from a Softplus output that would indicate an implementation issue.

### 13.4 Logging

Log Softplus output ranges during training to confirm they remain sensible and strictly positive.

### 13.5 Security

There are no special security concerns unique to Softplus beyond standard model handling practices.

### 13.6 Cost optimization

Reserve Softplus for cases genuinely requiring its strictly positive output using cheaper ReLU elsewhere to manage compute cost.

---

## 14. Summary

### 14.1 Key takeaways

- Softplus provides a smooth version of ReLU's general shape.
- It guarantees a strictly positive output useful for specific modeling needs.
- It is more computationally expensive than plain ReLU.

### 14.2 Important points to remember

- Use Softplus specifically for outputs that must be strictly positive.
- Use a numerically stable implementation to avoid overflow.
- Reserve it for its specific use cases rather than general hidden layers.

### 14.3 Quick revision

Softplus smooths out ReLU's single sharp corner while guaranteeing a strictly positive output making it valuable for specific probabilistic modeling needs. The next lesson covers Softmax that shifts focus from individual neurons to converting an entire layer of outputs into probabilities together.

