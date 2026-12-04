# Sigmoid

*AI Engineer › Deep Learning Fundamentals › Activation Functions* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/sigmoid

The previous lesson covered the step function a hard abrupt jump that is untrainable in practice. Sigmoid fixes exactly this problem providing a smooth curve between 0 and 1 that can actually be trained using gradient descent.

![Any real input squashed by sigmoid into a smooth curve between zero and one](../images/sigmoid/1785842892794-321837892.png)

*This is exactly what sigmoid does: it smoothly squashes any input into a value between zero and one.*

---

## 1. Introduction

### 1.1 What is it?

Sigmoid (also called the logistic function) is an activation function that squashes any real number into a value between 0 and 1. Its formula is σ(x) = 1 / (1 + e^(−x)). Large negative inputs give values close to 0 and large positive inputs give values close to 1 and x = 0 gives exactly 0.5. Plotted it forms a smooth S shaped curve.

### 1.2 Why does it exist?

The step function's slope is zero almost everywhere so gradient descent cannot train through it. Sigmoid looks like a softened step but has a slope at every point. That slope has a neat formula: σ′(x) = σ(x) · (1 − σ(x)). This made it the standard activation when backpropagation became popular in the 1980s.

### 1.3 Why should you learn it?

Sigmoid is still everywhere even though hidden layers moved to ReLU style activations. It gives the probability in binary classifiers. It controls the gates inside LSTM and GRU networks. It also sits inside newer activations such as SiLU (Swish) which is x · σ(x). Its weakness (vanishing gradients) is the main reason the later activations in this module were invented.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A dimmer switch smoothly transitions a light from off to on rather than flipping instantly. Sigmoid gives a neuron this same smooth transition rather than the step function's abrupt all-or-nothing jump.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A bank's fraud model must give a risk score between 0 and 1 for every card payment so different teams can pick their own cutoffs: 0.9 to block and 0.6 to send an SMS check. A step output would only say yes or no. A sigmoid output gives a smooth score that can be ranked and thresholded.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Multi-layer networks are trained by passing gradients backward through every activation. Sigmoid was one of the first activations with a usable gradient everywhere which is what made training networks with hidden layers practical.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Sigmoid σ(x) | 1 / (1 + e^(−x)). Maps any real number into the range 0 to 1 |
| S-curve | The characteristic smooth S shaped curve of the sigmoid function |
| Derivative σ′(x) | σ(x) · (1 − σ(x)). Its largest value is 0.25 at x = 0 |
| Saturation | When the input is far from 0 the output is stuck near 0 or 1 and barely changes |
| Vanishing gradient | When gradients shrink as they pass back through many layers so early layers learn extremely slowly |
| Zero-centred output | Outputs that average around 0. Sigmoid outputs are always positive so they are not zero-centred |

### 3.2 Fundamental principles

Sigmoid maps very negative inputs close to 0 and very positive inputs close to 1 and moves smoothly through the middle around zero. It is symmetric in a useful way: σ(−x) = 1 − σ(x). So a logit of −2 means a probability of 0.12 and a logit of +2 means 0.88.

![A very negative input producing output near 0 around zero the output smoothly transitioning and a very positive input producing output near 1](../images/sigmoid/1785757353637-619977365.png)

*This smooth S-shaped transition is exactly what makes sigmoid trainable unlike the step function's abrupt jump.*

### 3.3 Important components

- The S-curve shape defining sigmoid's smooth transition from 0 to 1.
- Saturation regions the flat areas at very negative or very positive inputs.
- The useful gradient region concentrated mainly around input values near zero.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Calculate a neuron's weighted sum as usual.
> - Apply the sigmoid formula to that sum.
> - Get a smooth output value strictly between 0 and 1.
> - Use this value either as a probability or as input to the next layer.

### 4.2 Internal processing

Internally sigmoid computes one exponential and one division. Because σ′(x) = σ(x)(1 − σ(x)) frameworks reuse the forward output to compute the gradient cheaply during backpropagation. For very large negative x the term e^(−x) can overflow in a naive implementation so libraries such as torch.sigmoid and scipy.special.expit use numerically safe versions.

### 4.3 Data flow

A weighted sum flows into the sigmoid formula producing a smooth value between 0 and 1 that flows forward as the neuron's output.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Far from zero the sigmoid curve goes nearly flat so its gradient becomes tiny: about 0.000045 at x = 10. Even at its best the gradient is only 0.25. During backpropagation these factors multiply layer by layer so through 10 sigmoid layers the signal can shrink by 0.25¹⁰ which is about one in a million. That is the vanishing gradient problem.

![Far from zero the curve going nearly flat the gradient there becoming extremely small and deep networks struggling to learn through this](../images/sigmoid/1785757355015-703904993.png)

*This vanishing gradient problem is sigmoid's single biggest practical limitation in deep networks.*

### 5.2 Component interaction

- Sigmoid fixes the zero gradient problem of the step function covered in the previous lesson.
- It is the standard output activation for binary classification as described in the output layer lesson of Module 2.
- Tanh covered next is a rescaled sigmoid (tanh(x) = 2σ(2x) − 1) that is centred on zero.
- Binary cross-entropy which pairs with a sigmoid output is covered in the Loss Functions module.

### 5.3 Scalability considerations

The vanishing gradient problem gets worse as networks get deeper so sigmoid hidden layers are rarely used beyond a few layers. Sigmoid is still fine where it sits only once in the path of the gradient such as the output layer or an individual gate.

### 5.4 Where it fits in production

In production sigmoid is a standard output for binary and multi-label classification where each label gets its own independent probability. Inside models it appears as a gate that decides how much of a signal to let through.

---

## 6. Examples

### 6.1 Beginner example

Compute sigmoid for a few inputs and check its symmetry.

```python
import numpy as np

def sigmoid(x):
    return 1 / (1 + np.exp(-x))

for x in [-6, -2, -1, 0, 1, 2, 6]:
    print(f"sigmoid({x:2d}) = {sigmoid(x):.4f}")

x = 1.5
print("sigmoid(-1.5) + sigmoid(1.5) =", round(sigmoid(-x) + sigmoid(x), 6))
```

Output:

```text
sigmoid(-6) = 0.0025
sigmoid(-2) = 0.1192
sigmoid(-1) = 0.2689
sigmoid( 0) = 0.5000
sigmoid( 1) = 0.7311
sigmoid( 2) = 0.8808
sigmoid( 6) = 0.9975
sigmoid(-1.5) + sigmoid(1.5) = 1.0
```

The output changes quickly between −2 and 2 and hardly at all beyond ±6. The last line confirms σ(−x) + σ(x) = 1.

### 6.2 Intermediate example

Now see the vanishing gradient in a real network. We stack 10 hidden layers with sigmoid and measure the average gradient size reaching each layer's weights after one backward pass.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
layers = []
for _ in range(10):
    layers += [nn.Linear(32, 32), nn.Sigmoid()]
model = nn.Sequential(*layers, nn.Linear(32, 1))

x = torch.randn(64, 32)
loss = model(x).pow(2).mean()
loss.backward()

linears = [m for m in model if isinstance(m, nn.Linear)]
for i in [0, 3, 6, 9, 10]:
    print(f"layer {i + 1:2d} weight gradient size: {linears[i].weight.grad.abs().mean().item():.2e}")
```

Output:

```text
layer  1 weight gradient size: 3.29e-11
layer  4 weight gradient size: 5.67e-08
layer  7 weight gradient size: 2.01e-05
layer 10 weight gradient size: 6.63e-03
layer 11 weight gradient size: 2.49e-01
```

The last layer gets a gradient around 0.25 while the first layer gets about 0.00000000003. That is billions of times smaller so with one learning rate the first layers barely move. ReLU in an upcoming lesson was popularised largely to fix this.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Click-through rate models used in online advertising predict the probability that a user clicks an ad. They typically end with a single sigmoid output trained with binary cross-entropy because the predicted probability is used directly in pricing and ranking. Inside LSTM based models sigmoid gates decide what to remember and what to forget.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example. It implements sigmoid and its derivative in NumPy then checks the derivative formula against PyTorch autograd.

```python
import numpy as np
import torch

def sigmoid(x):
    return 1 / (1 + np.exp(-x))

def sigmoid_derivative(x):
    s = sigmoid(x)
    return s * (1 - s)

for x in [-10, -1, 0, 1, 10]:
    print(f"x={x:3d}: output={sigmoid(x):.4f}, gradient={sigmoid_derivative(x):.6f}")

x = torch.tensor([-10.0, -1.0, 0.0, 1.0, 10.0], requires_grad=True)
torch.sigmoid(x).sum().backward()
print("autograd gradients:", [f"{g:.6f}" for g in x.grad.tolist()])
print("formula matches autograd:",
      np.allclose(x.grad.numpy(), sigmoid_derivative(x.detach().numpy()), atol=1e-6))
print("0.25 ** 10 =", f"{0.25 ** 10:.2e}")
```

Output:

```text
x=-10: output=0.0000, gradient=0.000045
x= -1: output=0.2689, gradient=0.196612
x=  0: output=0.5000, gradient=0.250000
x=  1: output=0.7311, gradient=0.196612
x= 10: output=1.0000, gradient=0.000045
autograd gradients: ['0.000045', '0.196612', '0.250000', '0.196612', '0.000045']
formula matches autograd: True
0.25 ** 10 = 9.54e-07
```

### 7.2 Code explanation

- sigmoid implements 1 / (1 + e^(−x)) and sigmoid_derivative implements σ(x)(1 − σ(x)).
- The gradient peaks at 0.25 when x = 0 and falls to 0.000045 at x = ±10 which shows saturation.
- torch.sigmoid with backward() gives the same gradients so the formula is exactly what frameworks use.
- 0.25 ** 10 is the best case shrink factor through 10 sigmoid layers which explains the numbers in section 6.2.

### 7.3 Best coding practices

- Use sigmoid for binary and multi-label output layers and gates and not as the default hidden layer activation.
- In PyTorch output raw logits and train with nn.BCEWithLogitsLoss which applies sigmoid inside the loss in a numerically stable way. Apply torch.sigmoid yourself only when you need probabilities.
- Use library versions such as torch.sigmoid or scipy.special.expit rather than a hand written formula in production code.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch: torch.sigmoid and the nn.Sigmoid module plus nn.BCEWithLogitsLoss.
- TensorFlow Keras: activation="sigmoid" and tf.keras.losses.BinaryCrossentropy(from_logits=True).
- SciPy: scipy.special.expit is a stable sigmoid for NumPy arrays.
- scikit-learn: LogisticRegression is a single linear layer followed by sigmoid.

### 8.2 Frameworks

Every major framework includes sigmoid and also a fused loss that combines sigmoid with binary cross-entropy. The fused version avoids taking the log of values that have rounded to exactly 0 or 1.

### 8.3 Tools

Plotting σ(x) and σ′(x) together with matplotlib makes the saturation regions obvious. Gradient histograms in TensorBoard show vanishing gradients during real training.

### 8.4 When to use each

Use sigmoid with BCEWithLogitsLoss for binary and multi-label outputs. Use it inside gates. Use ReLU family activations covered later in this module for deep hidden layers.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides a smooth trainable alternative to the step function.
- Naturally interpretable as a probability since it always outputs between 0 and 1.

### 9.2 Drawbacks

- Suffers from vanishing gradients: the derivative is at most 0.25 and close to 0 for inputs far from zero.
- Its outputs are always positive and not centred around zero which makes gradient updates for the next layer's weights all share the same sign and can slow training.
- Needs an exponential which is slightly costlier than ReLU's simple comparison.

### 9.3 Trade-offs

Sigmoid gives an interpretable probability-like output and a smooth gradient. It gives up trainability in deep stacks because its gradient is small and vanishes when it saturates.

### 9.4 Common mistakes

- Using sigmoid throughout every hidden layer of a deep network causing severe vanishing gradient problems.
- Putting nn.Sigmoid at the end of a PyTorch model and also using BCEWithLogitsLoss which applies sigmoid twice.
- Using sigmoid on K outputs when exactly one class is correct. Softmax is the right choice there and sigmoid per output is only for multi-label tasks.

---

## 10. Best Practices

### 10.1 Industry standards

Use sigmoid for binary classification output layers and prefer ReLU-family activations covered later for hidden layers.

### 10.2 Optimization techniques

Watch for signs of vanishing gradients such as early layers with gradients many orders of magnitude smaller than later layers when using sigmoid in deeper architectures.

### 10.3 Performance recommendations

Pair sigmoid outputs with binary cross-entropy for stable training. Binary cross-entropy is taught in Module 4.

---

## 11. Real-World Usage

### 11.1 Logistic regression

Logistic regression which is a single linear layer plus sigmoid is still one of the most used models for credit scoring and risk prediction because its outputs are probabilities and its weights are easy to explain.

### 11.2 LSTM and GRU gates

The LSTM (Hochreiter and Schmidhuber 1997) and GRU (Cho and colleagues 2014) use sigmoid gates that output values between 0 and 1 to decide how much information to keep or forget. These networks are covered in Module 18.

### 11.3 Inside newer activations

SiLU also known as Swish computes x · σ(x). It is used in models such as EfficientNet and inside the SwiGLU feed forward layers of many modern large language models including Meta's Llama family.

### 11.4 Production architecture

Production binary classifiers typically output a logit and apply sigmoid only when serving. A separately chosen threshold then turns the probability into a decision.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a binary classifier using sigmoid in its output layer and observe how the resulting probabilities relate to the final classification decision.

### 12.2 Step-by-step implementation

1. Build a small network with a sigmoid output layer for a binary classification problem.
2. Train it and examine the resulting probability outputs.
3. Apply a 0.5 threshold to convert probabilities into final class predictions.
4. Discuss how adjusting this threshold would change the classifier's behavior.

### 12.3 Production-ready approach

A production-ready approach uses sigmoid specifically for binary classification output layers while relying on more modern activations for hidden layers.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is applying sigmoid twice: once in the model and again inside BCEWithLogitsLoss. Training still runs but the loss is computed on the wrong values and the model learns slowly. Another is using sigmoid in many hidden layers so the early layers stall.

### 13.2 Debugging techniques

Print the mean absolute gradient of each layer after one backward pass as in section 6.2. If early layers are thousands of times smaller than late layers you have a vanishing gradient problem.

### 13.3 Monitoring

For a sigmoid output monitor the distribution of predicted probabilities in production. If most predictions pile up near 0 or near 1 the model may be overconfident or the input data may have drifted.

### 13.4 Logging

Log the fraction of sigmoid units that are saturated (outputs below 0.01 or above 0.99) during training. A large and growing fraction is an early warning sign.

### 13.5 Security

Sigmoid probabilities returned by a public API reveal how confident the model is. Attackers can use that signal for model extraction or to search for inputs that just cross the threshold. Return coarse scores where possible.

### 13.6 Cost optimization

Sigmoid itself is cheap but a deep network that trains slowly because of vanishing gradients wastes GPU hours. Choosing the right hidden activation saves more than any micro-optimisation of sigmoid.

---

## 14. Summary

### 14.1 Key takeaways

- Sigmoid σ(x) = 1 / (1 + e^(−x)) smoothly squashes any input into a value between 0 and 1.
- It fixed the step function's zero-gradient problem and its derivative is σ(x)(1 − σ(x)).
- Its gradient is at most 0.25 and vanishes when it saturates so deep sigmoid stacks train badly.
- Today it is used for binary and multi-label outputs and gates.

### 14.2 Important points to remember

- Use sigmoid for binary classification output layers.
- Avoid sigmoid in deep hidden layers due to vanishing gradients.
- Its output is naturally interpretable as a probability.

### 14.3 Quick revision

Sigmoid provides a smooth trainable curve squashing values between 0 and 1 but suffers from vanishing gradients in deep networks. The next lesson covers tanh a related smooth curve squashing values between negative 1 and 1 instead.

