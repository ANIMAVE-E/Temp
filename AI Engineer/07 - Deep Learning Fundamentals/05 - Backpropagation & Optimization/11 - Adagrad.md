# Adagrad

*AI Engineer › Deep Learning Fundamentals › Backpropagation & Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/adagrad

The previous lesson covered Nesterov Momentum which changes the direction of each step. Adagrad changes something else: the size of each step. It gives every weight its own learning rate and adjusts it automatically from that weight's history.

![Frequently updated parameters and rarely updated parameters given smaller or bigger steps by Adagrad](../images/adagrad/1785843040001-917424881.png)

*This is exactly what Adagrad does: it gives smaller steps to frequently updated parameters and bigger steps to rare ones.*

---

## 1. Introduction

### 1.1 What is it?

Adagrad short for Adaptive Gradient is an optimizer introduced by Duchi Hazan and Singer in 2011. It keeps a running sum of squared gradients for every weight. It divides the learning rate by the square root of that sum. Weights that have received many large gradients get small steps. Weights that have received few or small gradients keep large steps.

### 1.2 Why does it exist?

With one shared learning rate every weight moves at the same scale. That is a problem for sparse data such as text or user IDs. A weight tied to a common word gets a gradient in almost every batch. A weight tied to a rare word gets a gradient once in a while. A rate small enough for the common weight leaves the rare weight barely learning. Adagrad fixes this per weight without any manual tuning.

### 1.3 Why should you learn it?

Adagrad introduced the idea of a per-weight adaptive learning rate. RMSProp Adadelta and Adam covered next in this module are all fixes and extensions of this one idea. If you understand Adagrad's formula and its weakness the rest of the module follows naturally.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A teacher giving smaller more careful corrections to a student who makes the same type of mistake repeatedly while giving larger guidance for rarer less familiar mistakes mirrors exactly how Adagrad adjusts each weight's learning rate based on its own update history.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team working with sparse data like text with many rare words wants weights connected to rare features to still learn effectively despite infrequent updates. Adagrad is specifically designed to help exactly these rarely updated weights.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without Adagrad using one single shared learning rate for every weight could leave rarely updated but important weights learning far too slowly compared to frequently updated ones.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Adaptive learning rate | A learning rate that is adjusted separately for each weight during training |
| Accumulator G | The running sum of squared gradients that Adagrad stores for every weight |
| Effective learning rate | η / (√G + ε). The step size a weight actually gets at the current step |
| Epsilon (ε) | A tiny constant added to the denominator so it is never zero |
| Sparse features | Input features that are zero in most rows such as rare words or rare product IDs |

### 3.2 Fundamental principles

Adagrad tracks a running total of squared gradients for every weight dividing the learning rate by this accumulated total so that frequently updated weights get progressively smaller steps.

Write g for the gradient of one weight at the current step and η for the base learning rate. Adagrad keeps an accumulator G for that weight. Each step it does G ← G + g² and then w ← w − η·g / (√G + ε). ε is a tiny number such as 1e-10 that avoids division by zero. The effective learning rate of that weight is η / (√G + ε). G only grows so this rate only shrinks.

![A frequently updated weight having its learning rate shrink over time a rarely updated weight keeping a larger learning rate and every weight getting its own independently adjusted rate](../images/adagrad/1785760095673-820371967.png)

*This per-weight adjustment is the entire defining mechanism behind Adagrad.*

### 3.3 Important components

- The accumulated squared gradient a running total tracked separately for every weight.
- The adaptive learning rate dividing the base rate by this accumulated total.
- The base learning rate still set manually but now automatically adjusted per weight.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Calculate the gradient for every weight as usual.
> - Add the square of this gradient to that weight's running accumulated total.
> - Divide the base learning rate by the square root of this accumulated total.
> - Use this resulting weight-specific learning rate to update that weight.

### 4.2 Internal processing

Internally Adagrad stores one accumulator per weight with the same shape as the weight. In PyTorch it is optimizer.state[param]["sum"]. PyTorch starts it at initial_accumulator_value=0 and uses ε=1e-10. Keras starts it at 0.1 instead. Because a weight with a zero gradient adds nothing to G a rarely used weight keeps a high effective rate.

### 4.3 Data flow

Each weight's gradient is squared and added to its own accumulator. The square root of the accumulator divides the base learning rate. The gradient is multiplied by this weight-specific rate to produce the update.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

With sparse features some weights rarely get updated. Adagrad gives these rare weights bigger steps when they do get updated helping them learn effectively despite their infrequent activity.

![Sparse features meaning some weights rarely get updated Adagrad giving these rare weights bigger steps and helping them learn despite infrequent updates](../images/adagrad/1785760097195-953259885.png)

*This special handling of rarely updated weights is exactly why Adagrad became popular for sparse data problems like early natural language processing.*

### 5.2 Component interaction

- Adagrad introduces the per-weight adaptive learning rate idea that builds on the basic Gradient Descent framework covered earlier in this module.
- It directly motivated Adadelta covered next that fixes a key limitation in Adagrad's approach.
- The same adaptive learning rate concept appears again refined further in RMSProp and Adam covered later in this module.

### 5.3 Scalability considerations

Adagrad stores one extra number per weight so optimizer memory equals the model size. For very large embedding tables libraries often use a row-wise variant that keeps one accumulator per row instead of per value. This cuts the memory to a tiny fraction.

### 5.4 Where it fits in production

Adagrad is rarely the default for dense networks today because RMSProp and Adam fix its shrinking rate. It is still used for sparse models such as large embedding tables in recommendation systems and for linear models with millions of sparse features.

---

## 6. Examples

### 6.1 Beginner example

Two weights start with the same learning rate of 0.5. One gets a gradient of 1 at every step. The other gets a gradient only once every 25 steps. We print each weight's effective learning rate.

```python
import math

lr = 0.5
G_frequent, G_rare = 0.0, 0.0

for step in range(1, 101):
    g_frequent = 1.0
    g_rare = 1.0 if step % 25 == 1 else 0.0
    G_frequent += g_frequent ** 2
    G_rare += g_rare ** 2
    if step in (1, 25, 50, 100):
        rate_f = lr / (math.sqrt(G_frequent) + 1e-10)
        rate_r = lr / (math.sqrt(G_rare) + 1e-10)
        print(f"step {step:3d}  frequent weight rate = {rate_f:.3f}   rare weight rate = {rate_r:.3f}")
```

```text
step   1  frequent weight rate = 0.500   rare weight rate = 0.500
step  25  frequent weight rate = 0.100   rare weight rate = 0.500
step  50  frequent weight rate = 0.071   rare weight rate = 0.354
step 100  frequent weight rate = 0.050   rare weight rate = 0.250
```

After 100 steps the frequent weight's rate has dropped ten times to 0.05. The rare weight has only seen four gradients so it still has a rate of 0.25. That is five times larger. This is exactly the behaviour Adagrad was designed for.

### 6.2 Intermediate example

Now a real sparse problem. The target is 1.5 times a common feature plus 4 times a rare feature that is 1 in only about 2 percent of rows. We train with mini-batches of 50 for 30 epochs using plain SGD and Adagrad.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
n = 2000
common = torch.randn(n, 1)
rare = torch.zeros(n, 1)
rare_rows = torch.rand(n) < 0.02
rare[rare_rows] = 1.0
X = torch.cat([common, rare], dim=1)
y = 1.5 * common + 4.0 * rare

def train(make_optimizer, epochs=30, batch=50):
    torch.manual_seed(1)
    model = nn.Linear(2, 1, bias=False)
    nn.init.zeros_(model.weight)
    optimizer = make_optimizer(model.parameters())
    for epoch in range(epochs):
        for i in range(0, n, batch):
            optimizer.zero_grad()
            loss = ((model(X[i:i + batch]) - y[i:i + batch]) ** 2).mean()
            loss.backward()
            optimizer.step()
    w = model.weight.detach().squeeze()
    return w[0].item(), w[1].item()

for name, make in [
    ("SGD", lambda p: torch.optim.SGD(p, lr=0.05)),
    ("Adagrad", lambda p: torch.optim.Adagrad(p, lr=0.5)),
]:
    w_common, w_rare = train(make)
    print(f"{name:8s} common weight = {w_common:.3f} (true 1.5)   rare weight = {w_rare:.3f} (true 4.0)")
```

```text
SGD      common weight = 1.500 (true 1.5)   rare weight = 3.716 (true 4.0)
Adagrad  common weight = 1.500 (true 1.5)   rare weight = 4.000 (true 4.0)
```

Both learn the common weight. SGD has not finished learning the rare weight because it only gets a useful gradient in a few batches. Adagrad gives that weight a larger effective rate and reaches the true value 4.0.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> GloVe word vectors from Stanford (Pennington Socher and Manning 2014) were trained with Adagrad using an initial learning rate of 0.05. Word co-occurrence data is extremely sparse so rare words benefited from larger steps. Recommendation systems with huge embedding tables still use row-wise Adagrad for the same reason.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example with PyTorch on a seeded dataset with known true weights. After training it reads Adagrad's accumulator to show each weight's final effective learning rate.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
X = torch.randn(200, 4)
true_w = torch.tensor([[2.0], [-1.0], [0.5], [3.0]])
y = X @ true_w + 0.1 * torch.randn(200, 1)

model = nn.Linear(4, 1)
optimizer = torch.optim.Adagrad(model.parameters(), lr=0.5)
loss_fn = nn.MSELoss()

for epoch in range(100):
    optimizer.zero_grad()
    loss = loss_fn(model(X), y)
    loss.backward()
    optimizer.step()

print(f"Final loss with Adagrad: {loss.item():.4f}")
G = optimizer.state[model.weight]["sum"]
effective_lr = 0.5 / (G.sqrt() + 1e-10)
print("Effective learning rate per weight:", [round(v, 4) for v in effective_lr.squeeze().tolist()])
```

```text
Final loss with Adagrad: 0.0109
Effective learning rate per weight: [0.1658, 0.2258, 0.2904, 0.0403]
```

### 7.2 Code explanation

- torch.optim.Adagrad keeps the accumulator for every weight automatically.
- lr=0.5 is higher than for SGD because the effective rate starts falling from the very first step.
- optimizer.state[model.weight]["sum"] is the accumulator G. Dividing lr by its square root gives each weight's current rate.
- The fourth weight has the largest true value 3.0 and the largest gradients so its rate has shrunk the most to 0.04.

### 7.3 Best coding practices

- Use Adagrad for sparse features such as bag of words or ID embeddings.
- Start with a larger learning rate than you would use for SGD. 0.01 to 0.5 is a common range.
- Watch the training loss on long runs. If it flattens too early the effective rate has probably become too small.
- For dense networks prefer RMSProp Adam or AdamW covered later in this module.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch: torch.optim.Adagrad with lr lr_decay weight_decay initial_accumulator_value and eps.
- Keras: keras.optimizers.Adagrad with initial_accumulator_value=0.1 by default.
- JAX: optax.adagrad.
- TorchRec and FBGEMM: fused row-wise Adagrad for large embedding tables.

### 8.2 Frameworks

Every major framework ships Adagrad. Recommendation frameworks add a row-wise version that stores one accumulator per embedding row to save memory.

### 8.3 Tools

Log the mean and maximum of the accumulator or of the effective learning rate to TensorBoard. A steadily collapsing rate explains a loss curve that flattens early.

### 8.4 When to use each

Use Adagrad for sparse linear models and embedding heavy recommenders. Use RMSProp Adam or AdamW for dense deep networks and long training runs.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Automatically adjusts learning rate per weight based on update frequency.
- Particularly effective for sparse data with rarely updated features.

### 9.2 Drawbacks

- Its learning rate only ever shrinks eventually becoming too small on long training runs.
- Has largely been superseded by more refined adaptive optimizers.

### 9.3 Trade-offs

Adagrad provides valuable per-weight adaptive learning rates. But it trades away long-term training effectiveness since its learning rate never recovers once it shrinks.

### 9.4 Common mistakes

- Using Adagrad for long dense training runs where its ever-shrinking learning rate eventually stalls progress.
- Using the same small learning rate as SGD. Adagrad shrinks the rate further so training becomes very slow.
- Not recognising when Adadelta or RMSProp covered next would be a better fit.

---

## 10. Best Practices

### 10.1 Industry standards

Consider Adagrad specifically for sparse data problems or shorter training runs where its shrinking learning rate is less of a concern.

### 10.2 Optimization techniques

Watch for signs of an overly shrunk learning rate late in training a known limitation of Adagrad.

### 10.3 Performance recommendations

Consider Adadelta RMSProp or Adam all covered later in this module as more robust alternatives for longer training runs on dense data.

---

## 11. Real Company Usage

### 11.1 Duchi Hazan and Singer 2011

Adagrad was introduced in the paper Adaptive Subgradient Methods for Online Learning and Stochastic Optimization in the Journal of Machine Learning Research in 2011. It came with theoretical guarantees for online learning with sparse features.

### 11.2 Google DistBelief 2012

The Large Scale Distributed Deep Networks paper by Dean et al. at Google (NIPS 2012) used Adagrad with its Downpour SGD system. The paper reported that Adagrad made asynchronous training across many machines much more robust.

### 11.3 Google ad click prediction

The Ad Click Prediction paper by McMahan et al. at Google (KDD 2013) used per-coordinate learning rates of the form η divided by the square root of the summed squared gradients. This is the same idea as Adagrad applied to billions of sparse features.

### 11.4 GloVe word vectors

Stanford's GloVe embeddings (2014) were trained with Adagrad. It suited the very sparse word co-occurrence statistics.

### 11.5 Recommendation embeddings

Meta's open source TorchRec and FBGEMM libraries provide a fused row-wise Adagrad optimizer for very large embedding tables in recommendation models.

### 11.6 Production architecture

Production systems now use Adagrad mainly for sparse parts of a model such as embedding tables. The dense layers of the same model are often trained with Adam or SGD in the same job.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a small model on data that has both frequent and rare features and see how Adagrad treats them differently.

### 12.2 Step-by-step implementation

1. Create a dataset where one feature is present in every row and another in about 2 percent of rows as in example 6.2.
2. Train with SGD and with Adagrad using the same seed and number of epochs.
3. Read optimizer.state[param]["sum"] after training and compute the effective rate of each weight.
4. Explain why the rare feature's weight has the larger rate and which optimizer got closer to its true value.

### 12.3 Production-ready approach

A production-ready approach considers Adagrad specifically for sparse data problems while defaulting to more modern adaptive optimizers for general use.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common issue is training progress stalling on long runs. Adagrad's effective rate never recovers once G is large. Another bug is giving Adagrad the same tiny learning rate as SGD so it barely moves from the start.

### 13.2 Debugging techniques

If training stalls compute lr divided by the square root of the accumulator for a few layers. If the values are near zero switch to RMSProp or Adam or restart with a higher base rate.

### 13.3 Monitoring

Monitor the training loss and the effective learning rate of a few layers during long runs to catch this shrinking early.

### 13.4 Logging

Log the base learning rate initial_accumulator_value and summary statistics of the accumulator when debugging unexpected Adagrad behaviour.

### 13.5 Security

The optimizer has no special security risk. Optimizer state is saved in checkpoints so protect checkpoints like any other model file.

### 13.6 Cost optimization

Adagrad adds one accumulator per weight. For billion row embedding tables the row-wise variant reduces this cost to one number per row.

---

## 14. Summary

### 14.1 Key takeaways

- Adagrad gives every weight its own learning rate η / (√G + ε).
- G is the running sum of squared gradients so frequent weights get smaller steps and rare weights keep larger ones.
- Because G only grows the learning rate only shrinks and can stall long runs.

### 14.2 Important points to remember

- Use it for sparse features and embedding tables.
- Start with a larger base learning rate than for SGD.
- Adadelta and RMSProp covered next fix the shrinking rate.

### 14.3 Quick revision

Adagrad gives each weight its own adaptive learning rate shrinking it for frequently updated weights though this shrinking never recovers on long runs. The next lesson covers Adadelta a fix that lets the learning rate stabilize instead of shrinking forever.

