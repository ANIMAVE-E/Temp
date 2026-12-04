# Tanh

*AI Engineer › Deep Learning Fundamentals › Activation Functions* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/tanh

The previous lesson covered sigmoid squashing output between 0 and 1. Tanh works similarly but squashes output between negative 1 and 1 instead fixing one specific weakness of sigmoid along the way.

![Any real input squashed by tanh into a smooth curve between negative one and one](../images/tanh/1785842894462-302198125.png)

*This is exactly what tanh does: it smoothly squashes any input into a value between negative one and one.*

---

## 1. Introduction

### 1.1 What is it?

Tanh (short for hyperbolic tangent) is an activation function that smoothly squashes any input into a value between −1 and 1. Its formula is tanh(x) = (e^x − e^(−x)) / (e^x + e^(−x)). Negative inputs give negative outputs and positive inputs give positive outputs and tanh(0) = 0.

### 1.2 Why does it exist?

Sigmoid outputs are always positive with an average near 0.5. Tanh gives the same S shape but centred on zero so a layer's outputs average close to 0. Its gradient is also larger: up to 1.0 at x = 0 compared with sigmoid's 0.25. Both properties usually make training faster than with sigmoid hidden layers.

### 1.3 Why should you learn it?

Tanh is the standard activation inside recurrent networks such as LSTMs and GRUs which come later in this course. It is also used wherever a bounded signed output is needed such as a steering value between −1 and 1. Understanding it completes the picture of saturating activations before ReLU changes the approach.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A thermostat measuring temperature relative to a comfortable zero point allowing both negative and positive readings gives more balanced information than one that only ever reports positive numbers. Tanh gives a network this same kind of balanced zero-centered signal.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team training a small network to score customer reviews from −1 (very negative) to +1 (very positive) needs an output that is bounded and can be negative. Sigmoid cannot give negative values. A tanh output gives exactly the −1 to 1 range and the same team finds that tanh hidden layers also train faster than sigmoid ones.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Sigmoid hidden layers feed only positive numbers to the next layer which makes learning slower and the small sigmoid gradient makes deep training harder still. Tanh fixes the first issue and softens the second which is why it replaced sigmoid as the usual hidden activation before ReLU arrived.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Hyperbolic tangent | tanh(x) = (e^x − e^(−x)) / (e^x + e^(−x)). Output range −1 to 1 |
| Zero-centred output | Outputs that are both positive and negative and average around zero |
| Derivative | tanh′(x) = 1 − tanh(x)². Its largest value is 1 at x = 0 |
| Relation to sigmoid | tanh(x) = 2σ(2x) − 1. It is a stretched and shifted sigmoid |
| Saturation | Where the function flattens out near −1 or 1 for large inputs and the gradient approaches 0 |

### 3.2 Fundamental principles

Tanh maps very negative inputs close to −1 and very positive inputs close to 1 and passes through 0 at x = 0. It is an odd function: tanh(−x) = −tanh(x). So positive and negative inputs of the same size give outputs of the same size with opposite sign.

![Sigmoid outputs always being positive and skewed tanh outputs being centered around zero and zero-centered outputs helping gradients flow more evenly](../images/tanh/1785757435424-554858234.png)

*This zero-centering is the specific practical advantage tanh offers over sigmoid.*

### 3.3 Important components

- The output range spanning from negative 1 to positive 1.
- Zero-centering the key practical advantage over sigmoid.
- Saturation regions where the function still flattens at extreme inputs.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Calculate a neuron's weighted sum as usual.
> - Apply the tanh formula to that sum.
> - Get a smooth output value between negative 1 and 1.
> - Pass this zero-centered value forward to the next layer.

### 4.2 Internal processing

Internally tanh is a rescaled and shifted sigmoid: tanh(x) = 2σ(2x) − 1. Squeezing the input by 2 makes the curve steeper and stretching the output by 2 and shifting it down by 1 moves the range to −1 to 1. The gradient follows from the output: tanh′(x) = 1 − tanh(x)² so frameworks reuse the forward value in the backward pass.

### 4.3 Data flow

A weighted sum flows into the tanh formula producing a zero-centered value between negative 1 and 1 that flows forward as the neuron's output.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Tanh fixes sigmoid's zero-centring problem and has a 4 times larger peak gradient. It still flattens out for large inputs: at x = 3 its gradient is only about 0.01. So stacked tanh layers can still suffer from vanishing gradients in deep networks.

![Tanh fixing the zero-centering problem but still flattening out at extreme inputs and the vanishing gradient problem still remaining](../images/tanh/1785757436807-273678433.png)

*This partial fix is better than sigmoid but not a complete solution and it sets up the motivation for ReLU covered next.*

### 5.2 Component interaction

- Tanh is a rescaled sigmoid from the previous lesson with the same S shape.
- It is used inside LSTM and GRU cells which are covered in Module 18.
- ReLU covered next has gradient exactly 1 for every positive input so it does not saturate on that side.

### 5.3 Scalability considerations

Like sigmoid tanh's vanishing gradient problem grows with depth. Careful weight initialisation such as Xavier (Glorot) initialisation covered in Module 6 was designed with tanh like activations in mind and helps keep values in the non saturated range.

### 5.4 Where it fits in production

In production tanh appears inside recurrent layers and as a bounded output for values such as normalised controls or scores. Many reinforcement learning policies for continuous actions also squash their outputs with tanh to keep them within the allowed range.

---

## 6. Examples

### 6.1 Beginner example

Compare tanh and sigmoid and their gradients at the same inputs.

```python
import numpy as np

def sigmoid(x):
    return 1 / (1 + np.exp(-x))

print(" x     tanh   tanh'   sigmoid  sigmoid'")
for x in [-3, -1, 0, 1, 3]:
    t = np.tanh(x)
    s = sigmoid(x)
    print(f"{x:2d}  {t:7.4f}  {1 - t ** 2:.4f}   {s:.4f}   {s * (1 - s):.4f}")
```

Output:

```text
 x     tanh   tanh'   sigmoid  sigmoid'
-3  -0.9951  0.0099   0.0474   0.0452
-1  -0.7616  0.4200   0.2689   0.1966
 0   0.0000  1.0000   0.5000   0.2500
 1   0.7616  0.4200   0.7311   0.1966
 3   0.9951  0.0099   0.9526   0.0452
```

Tanh is symmetric around 0 and its gradient at 0 is 1.0 against sigmoid's 0.25. Notice at x = ±3 the tanh gradient is already smaller than sigmoid's. Tanh is steeper so it also saturates sooner.

### 6.2 Intermediate example

Train the same small network on the two moons problem twice with the same seed and learning rate. Only the hidden activation changes.

```python
import torch
import torch.nn as nn
from sklearn.datasets import make_moons

X, y = make_moons(n_samples=500, noise=0.2, random_state=0)
X = torch.tensor(X, dtype=torch.float32)
y = torch.tensor(y, dtype=torch.float32).unsqueeze(1)

def train(activation):
    torch.manual_seed(0)
    model = nn.Sequential(nn.Linear(2, 16), activation(), nn.Linear(16, 16), activation(), nn.Linear(16, 1))
    optimizer = torch.optim.SGD(model.parameters(), lr=0.5)
    loss_fn = nn.BCEWithLogitsLoss()
    history = []
    for step in range(1, 301):
        optimizer.zero_grad()
        loss = loss_fn(model(X), y)
        loss.backward()
        optimizer.step()
        if step in (50, 100, 300):
            history.append(f"{loss.item():.3f}")
    return history

print("loss at steps 50 / 100 / 300")
print("sigmoid hidden:", " / ".join(train(nn.Sigmoid)))
print("tanh hidden:   ", " / ".join(train(nn.Tanh)))
```

Output:

```text
loss at steps 50 / 100 / 300
sigmoid hidden: 0.685 / 0.656 / 0.309
tanh hidden:    0.293 / 0.253 / 0.083
```

After 300 steps the tanh network's loss is 0.083 against 0.309 for sigmoid. The larger gradients and zero-centred outputs let tanh make faster progress with the same settings. This is one run on one problem but the direction matches what practitioners usually see.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Inside an LSTM cell the gates use sigmoid but the candidate memory and the final output use tanh. tanh keeps the cell's contribution between −1 and 1 so values can increase or decrease the memory without blowing up. This design has stayed standard in LSTMs used for speech and time series forecasting.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that implements tanh and its derivative and checks two claims from this lesson: that tanh is a rescaled sigmoid and that its outputs are zero-centred.

```python
import numpy as np

def tanh(x):
    return np.tanh(x)

def tanh_derivative(x):
    return 1 - np.tanh(x) ** 2

def sigmoid(x):
    return 1 / (1 + np.exp(-x))

for x in [-5, -1, 0, 1, 5]:
    print(f"x={x:2d}: tanh={tanh(x):7.4f}  gradient={tanh_derivative(x):.4f}  sigmoid={sigmoid(x):.4f}")

z = np.linspace(-4, 4, 9)
print("tanh(x) equals 2*sigmoid(2x) - 1:", np.allclose(np.tanh(z), 2 * sigmoid(2 * z) - 1))

rng = np.random.default_rng(0)
inputs = rng.normal(size=10_000)
print(f"mean output for zero-mean inputs: tanh={tanh(inputs).mean():.3f}  sigmoid={sigmoid(inputs).mean():.3f}")
```

Output:

```text
x=-5: tanh=-0.9999  gradient=0.0002  sigmoid=0.0067
x=-1: tanh=-0.7616  gradient=0.4200  sigmoid=0.2689
x= 0: tanh= 0.0000  gradient=1.0000  sigmoid=0.5000
x= 1: tanh= 0.7616  gradient=0.4200  sigmoid=0.7311
x= 5: tanh= 0.9999  gradient=0.0002  sigmoid=0.9933
tanh(x) equals 2*sigmoid(2x) - 1: True
mean output for zero-mean inputs: tanh=0.004  sigmoid=0.502
```

### 7.2 Code explanation

- np.tanh computes the hyperbolic tangent and tanh_derivative implements 1 − tanh(x)².
- The gradient is 1.0 at 0 and only 0.0002 at ±5 which shows saturation.
- np.allclose confirms tanh(x) = 2σ(2x) − 1 on a range of inputs.
- For 10,000 inputs drawn around zero the average tanh output is 0.004 while the average sigmoid output is 0.502. That is what zero-centred means in practice.

### 7.3 Best coding practices

- Use tanh in recurrent cells and for bounded outputs that can be negative.
- In PyTorch use torch.tanh or nn.Tanh rather than writing the exponential formula yourself.
- Remember that tanh still suffers from vanishing gradients at large input values so scale inputs and use suitable initialisation.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch: torch.tanh and nn.Tanh. nn.LSTM and nn.GRU use tanh internally.
- TensorFlow Keras: activation="tanh" and the default activation of keras.layers.LSTM and GRU is tanh.
- NumPy: np.tanh for experiments.

### 8.2 Frameworks

Every major framework includes tanh. In recurrent layers it is the default activation so you often use it without writing it.

### 8.3 Tools

Plot tanh and sigmoid together with their derivatives in matplotlib to see the different ranges and peak gradients.

### 8.4 When to use each

Use tanh for recurrent cells and for bounded signed outputs. Prefer ReLU family activations covered next for most deep feedforward hidden layers.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Zero-centred output so the next layer receives balanced positive and negative inputs.
- Peak gradient of 1 which is 4 times sigmoid's.
- Bounded output between −1 and 1 which keeps values stable in recurrent loops.

### 9.2 Drawbacks

- Still suffers from vanishing gradients at large input values and saturates even faster than sigmoid there.
- Needs exponentials so it is slightly costlier than ReLU.
- Less common than ReLU family activations in modern deep feedforward networks.

### 9.3 Trade-offs

Tanh fixes sigmoid's zero-centring weakness and gives larger gradients. It still saturates at large inputs so it does not remove the vanishing gradient problem in deep networks.

### 9.4 Common mistakes

- Assuming tanh fully solves the vanishing gradient problem when it only partially improves on sigmoid.
- Using tanh throughout a very deep feedforward network where ReLU-family activations would train better.

---

## 10. Best Practices

### 10.1 Industry standards

Use tanh specifically in architectures like recurrent networks where it remains a standard well-tested choice.

### 10.2 Optimization techniques

Use Xavier (Glorot) initialisation with tanh layers and normalise inputs so that early weighted sums stay near zero where tanh's gradient is largest.

### 10.3 Performance recommendations

Prefer ReLU-family activations covered next for deep feedforward networks reserving tanh for its established niche uses.

---

## 11. Real-World Usage

### 11.1 LSTM and GRU

The LSTM (Hochreiter and Schmidhuber 1997) uses tanh for its candidate memory and output and the GRU (Cho and colleagues 2014) uses tanh for its candidate state. Both remain built into PyTorch and Keras with tanh as the default.

### 11.2 Classic neural networks

Yann LeCun's 1998 paper "Efficient BackProp" recommended tanh style activations over sigmoid because their outputs are zero-centred. This advice shaped neural network practice until ReLU took over around 2010 to 2012.

### 11.3 Bounded outputs

Continuous control methods in reinforcement learning such as Soft Actor-Critic squash their action outputs with tanh so that predicted actions always stay inside the allowed range.

### 11.4 Production architecture

Production recurrent architectures commonly use tanh internally even as most modern feedforward networks have moved to ReLU family activations.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare training speed and final performance for a network using sigmoid hidden layers versus tanh hidden layers on the same problem.

### 12.2 Step-by-step implementation

1. Build a network with sigmoid hidden layers on a classification problem.
2. Build an identical network with tanh hidden layers instead.
3. Train both and compare their training speed and final accuracy.
4. Discuss whether tanh's zero-centering made a noticeable difference.

### 12.3 Production-ready approach

A production-ready approach uses tanh specifically where it is well established like recurrent architectures and ReLU-family activations elsewhere.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is feeding unscaled inputs such as raw rupee amounts into tanh layers. Weighted sums become large and most units sit at −1 or 1 with almost zero gradient so training stalls.

### 13.2 Debugging techniques

Check the fraction of tanh outputs with absolute value above 0.99. If it is high scale your inputs or reduce the initial weights. If training is still slow in a deep stack try ReLU family activations covered next.

### 13.3 Monitoring

Monitor gradient magnitudes per layer during training to catch vanishing gradients early.

### 13.4 Logging

Log the mean and standard deviation of each tanh layer's outputs. Healthy layers have a mean near 0 and are not stuck near ±1.

### 13.5 Security

Tanh adds no special security concerns. Its bounded output does limit how extreme a single unit's value can get which can make recurrent models more stable on unusual inputs.

### 13.6 Cost optimization

Tanh is cheap to compute. The bigger cost risk is slow training from saturation so good input scaling and initialisation save more GPU time than anything else here.

---

## 14. Summary

### 14.1 Key takeaways

- Tanh smoothly squashes any input into a value between −1 and 1 and tanh(x) = 2σ(2x) − 1.
- Its zero-centred output and peak gradient of 1 improve on sigmoid.
- It still saturates and suffers from vanishing gradients at large input values.
- It remains standard inside LSTM and GRU cells.

### 14.2 Important points to remember

- Use tanh especially in recurrent network architectures.
- It only partially fixes sigmoid's vanishing gradient problem.
- Prefer ReLU-family activations for most modern feedforward networks.

### 14.3 Quick revision

Tanh improves on sigmoid with a zero-centred output range and larger gradients but it still saturates at large values. The next lesson covers ReLU a different shape whose gradient is exactly 1 for every positive input so it does not saturate on that side.

