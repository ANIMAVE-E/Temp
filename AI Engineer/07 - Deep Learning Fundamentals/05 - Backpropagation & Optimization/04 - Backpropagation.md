# Backpropagation

*AI Engineer › Deep Learning Fundamentals › Backpropagation & Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/backpropagation

The previous lesson calculated gradients for single weights using the chain rule. Backpropagation is the algorithm that calculates every gradient in an entire network in one organised backward pass.

![Output error with gradients flowing backward through every layer to the input](../images/backpropagation/1785843029323-769231694.png)

*This is exactly what backpropagation does: it pushes the error signal backward through the network to compute every gradient.*

---

## 1. Introduction

### 1.1 What is it?

Backpropagation is the algorithm that calculates the gradient of the loss for every weight in a neural network. It runs a forward pass to get the loss then works backward from the output layer to the input layer. At each layer it reuses the gradient already computed for the layer after it. It was popularised for neural networks by Rumelhart Hinton and Williams in their 1986 Nature paper and it is a special case of reverse mode automatic differentiation.

For a layer z = W × a + b followed by an activation h = f(z) the backward step needs only three rules. If δ is the gradient arriving at z then ∂L/∂W = δ × aᵀ and ∂L/∂b = δ and the gradient passed to the previous layer is Wᵀ × δ multiplied element by element by that layer's activation derivative. Repeating this from the last layer to the first gives every gradient.

### 1.2 Why does it exist?

You could estimate each gradient by nudging one weight and running the network again. That costs two forward passes per weight so a model with one million weights would need two million forward passes per step. Backpropagation gets every gradient for roughly the cost of two to three forward passes in total because the gradient flowing into a layer is shared by all of that layer's weights.

### 1.3 Why should you learn it?

Every neural network you will train in this course from a small MLP to a fine tuned LLM learns through backpropagation. Knowing what it computes helps you read errors about missing gradients and understand why training needs so much more memory than inference. It also explains why deep networks can suffer from vanishing or exploding gradients.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A company conducting one thorough organized review meeting to distribute feedback to everyone at once is far more efficient than holding a completely separate meeting for every single employee individually. Backpropagation calculates every weight's feedback this same efficient organized way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team training a network with millions of parameters needs gradients calculated for every single one of them without waiting an impractically long time. Backpropagation is exactly the algorithm that makes this feasible.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without backpropagation gradient based training of large networks would be far too slow. Finite differences scale with the number of parameters while backpropagation costs about the same as a couple of forward passes whatever the parameter count.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Forward pass | Computing the network's prediction and loss from input to output |
| Backward pass | Computing every gradient by working from the output back to the input |
| Shared computation reuse | Reusing intermediate results across many gradient calculations for efficiency |

### 3.2 Fundamental principles

Backpropagation works backward layer by layer. Each layer receives δ from the layer above. It uses δ and the values it saved during the forward pass to get its own weight gradients. It then sends a new δ down to the layer below. No gradient is ever computed twice.

![A forward pass computing the prediction calculating the loss a backward pass computing every gradient and updating every weight](../images/backpropagation/1785759469426-311632480.png)

*This full forward-then-backward cycle is repeated many times throughout training gradually improving the network.*

### 3.3 Important components

- The forward pass computing the network's prediction and resulting loss.
- The backward pass calculating gradients by working from output back to input.
- Reused intermediate calculations the key to backpropagation's remarkable efficiency.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Run a forward pass to compute the network's prediction and loss.
> - Start at the output layer and calculate its gradient with respect to the loss.
> - Move backward one layer at a time reusing the previous layer's calculated gradient.
> - Continue until every weight in the network has a calculated gradient.

### 4.2 Internal processing

Internally each layer applies the chain rule once. For the output of a two layer network with MSE the starting signal is ∂L/∂ŷ = 2(ŷ − y) / N. That signal gives the last layer's weight gradient as hᵀ × δ. It then travels back through W₂ᵀ and is multiplied by ReLU′(z₁) which is 1 where z₁ was positive and 0 elsewhere. The result gives the first layer's gradient as Xᵀ × δ₁. Section 6.1 implements exactly these lines in NumPy.

> 💡 **A tiny worked chain**
> 
> Take a two step chain with one weight per layer: h = w₁ × x and ŷ = w₂ × h with loss L = (ŷ − y)².- With x = 1 and w₁ = 2 and w₂ = 3 and y = 5 the forward pass gives h = 2 and ŷ = 6 and L = 1.
> - ∂L/∂ŷ = 2 × (6 − 5) = 2.
> - ∂L/∂w₂ = 2 × h = 4.
> - The signal passed back is ∂L/∂h = 2 × w₂ = 6.
> - ∂L/∂w₁ = 6 × x = 6.
> 
> Step 4 is the reuse: ∂L/∂h is computed once and then serves every weight below it.

### 4.3 Data flow

The forward pass stores activations for every layer. The backward pass consumes them in reverse order. The gradient signal shrinks or grows as it is multiplied by each layer's weights and activation derivatives which is where vanishing and exploding gradients come from.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A naive approach would recalculate everything separately for every single weight that is extremely wasteful. Backpropagation instead reuses shared intermediate results letting one efficient backward pass compute all gradients at once.

![A naive approach recalculating everything for every single weight backpropagation reusing shared intermediate results and one efficient backward pass computing all gradients at once](../images/backpropagation/1785759471082-633845613.png)

*This dramatic efficiency gain from reuse is exactly what makes backpropagation practical for networks with millions of parameters.*

### 5.2 Component interaction

- Backpropagation applies the chain rule and the gradient calculation from the previous lesson across a whole network.
- It walks the computational graph from the first lesson of this module in reverse order.
- Gradient descent which comes next uses these gradients to update the weights. Backpropagation itself never changes a weight.

### 5.3 Scalability considerations

The compute cost of the backward pass is about twice the forward pass regardless of the number of parameters. The real limit at scale is memory because every layer's activations must be kept until the backward pass reaches it. Gradient checkpointing and mixed precision and pipeline parallelism all exist to manage that memory.

### 5.4 Where it fits in production

In production you never write backpropagation yourself. loss.backward() runs it. A training job repeats forward then backward then optimiser step for thousands to millions of steps and distributed jobs average the gradients across GPUs after each backward pass.

---

## 6. Examples

### 6.1 Beginner example

Implement backpropagation for a two layer ReLU network in NumPy using the rules from section 4.2. Then check every gradient against PyTorch autograd.

```python
import numpy as np
import torch

rng = np.random.default_rng(0)
X = rng.normal(size=(5, 3))
y = rng.normal(size=(5, 1))
W1 = rng.normal(size=(3, 4)); b1 = np.zeros(4)
W2 = rng.normal(size=(4, 1)); b2 = np.zeros(1)

z1 = X @ W1 + b1
h = np.maximum(z1, 0)
y_hat = h @ W2 + b2
loss = np.mean((y_hat - y) ** 2)

d_yhat = 2 * (y_hat - y) / len(X)
dW2 = h.T @ d_yhat
db2 = d_yhat.sum(axis=0)
d_h = d_yhat @ W2.T
d_z1 = d_h * (z1 > 0)
dW1 = X.T @ d_z1
db1 = d_z1.sum(axis=0)

tW1, tW2 = torch.tensor(W1, requires_grad=True), torch.tensor(W2, requires_grad=True)
tb1, tb2 = torch.tensor(b1, requires_grad=True), torch.tensor(b2, requires_grad=True)
t_loss = ((torch.relu(torch.tensor(X) @ tW1 + tb1) @ tW2 + tb2 - torch.tensor(y)) ** 2).mean()
t_loss.backward()

print("loss:", round(loss, 6), "torch:", round(t_loss.item(), 6))
for name, mine, ref in [("W1", dW1, tW1.grad), ("b1", db1, tb1.grad), ("W2", dW2, tW2.grad), ("b2", db2, tb2.grad)]:
    print(name, "matches autograd:", np.allclose(mine, ref.numpy()))
```

Output:

```text
loss: 0.581214 torch: 0.581214
W1 matches autograd: True
b1 matches autograd: True
W2 matches autograd: True
b2 matches autograd: True
```

### 6.2 Intermediate example

Compare the work needed by finite differences with backpropagation on a network with 385 parameters. Both give the same gradients but the cost is very different.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
model = nn.Sequential(nn.Linear(10, 32), nn.Tanh(), nn.Linear(32, 1)).double()
X, y = torch.randn(64, 10, dtype=torch.double), torch.randn(64, 1, dtype=torch.double)
loss_of = lambda: nn.functional.mse_loss(model(X), y)
params = list(model.parameters())
n_params = sum(p.numel() for p in params)

loss_of().backward()
backprop = torch.cat([p.grad.flatten() for p in params])

numeric, forwards, h = [], 0, 1e-6
with torch.no_grad():
    for p in params:
        flat = p.view(-1)
        for i in range(flat.numel()):
            old = flat[i].item()
            flat[i] = old + h; up = loss_of().item()
            flat[i] = old - h; down = loss_of().item()
            flat[i] = old
            numeric.append((up - down) / (2 * h))
            forwards += 2

print("parameters:", n_params)
print("forward passes for finite differences:", forwards)
print("passes for backprop: 1 forward + 1 backward")
diff = (backprop - torch.tensor(numeric, dtype=torch.double)).abs().max().item()
print("gradients agree within 1e-6:", diff < 1e-6)
```

Output:

```text
parameters: 385
forward passes for finite differences: 770
passes for backprop: 1 forward + 1 backward
gradients agree within 1e-6: True
```

For a model with a billion parameters finite differences would need two billion forward passes per step. Backpropagation still needs one forward and one backward.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production training loop is the same five lines repeated: zero_grad then forward then loss then backward then step. Here a small network learns y = sin(x₁) + x₂² and the falling loss shows backpropagation guiding every update.

```python
import torch
import torch.nn as nn

torch.manual_seed(1)
X = torch.rand(256, 2) * 4 - 2
y = torch.sin(X[:, :1]) + X[:, 1:] ** 2

model = nn.Sequential(nn.Linear(2, 32), nn.ReLU(), nn.Linear(32, 32), nn.ReLU(), nn.Linear(32, 1))
optimizer = torch.optim.SGD(model.parameters(), lr=0.05)

for step in range(1, 501):
    optimizer.zero_grad()
    loss = nn.functional.mse_loss(model(X), y)
    loss.backward()
    optimizer.step()
    if step in (1, 50, 100, 250, 500):
        print(f"step {step:3d} loss {loss.item():.4f}")
```

Output:

```text
step   1 loss 3.6358
step  50 loss 0.1477
step 100 loss 0.0464
step 250 loss 0.0303
step 500 loss 0.0135
```

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of one training step. A seed is set so the numbers repeat and the loss is checked again after the update.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
model = nn.Sequential(nn.Linear(4, 8), nn.ReLU(), nn.Linear(8, 1))
optimizer = torch.optim.SGD(model.parameters(), lr=0.1)
loss_fn = nn.MSELoss()

X = torch.rand(20, 4)
y = torch.rand(20, 1)

optimizer.zero_grad()
predictions = model(X)          # forward pass
loss = loss_fn(predictions, y)
loss.backward()                 # backpropagation: backward pass
print("First layer grad shape:", tuple(model[0].weight.grad.shape))
optimizer.step()                # weight update using calculated gradients

print("Loss before the step:", round(loss.item(), 4))
print("Loss after the step: ", round(loss_fn(model(X), y).item(), 4))
```

Output:

```text
First layer grad shape: (8, 4)
Loss before the step: 0.6819
Loss after the step:  0.2978
```

### 7.2 Code explanation

- model(X) performs the forward pass and saves the activations each layer needs for backward.
- loss.backward() runs backpropagation and fills .grad for every parameter. The first layer's gradient has the same (8, 4) shape as its weight.
- optimizer.step() is the separate update that actually changes the weights using those gradients.
- optimizer.zero_grad() at the start clears gradients left from any earlier step.

### 7.3 Best coding practices

- Follow the order zero_grad then forward then loss then backward then step on every iteration.
- Use model.eval() and torch.no_grad() for validation so no backward graph is built.
- Check a hand written layer once with torch.autograd.gradcheck before trusting it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch autograd runs backpropagation through loss.backward().
- TensorFlow runs it through tf.GradientTape.
- JAX runs it through jax.grad and jax.vjp on traced functions.

### 8.2 Frameworks

Higher level libraries such as PyTorch Lightning and the Hugging Face Trainer wrap the same forward then backward then step loop with logging and checkpointing.

### 8.3 Tools

torch.profiler shows the time and memory taken by each forward and backward operation. Use it to find which layer dominates the backward pass.

### 8.4 When to use each

Implement backpropagation by hand once for learning as in section 6.1. For all real work use the framework and spend your effort on the training loop and the model.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Calculates gradients for every weight in a network efficiently in a single organized pass.
- Made training deep networks with millions of parameters computationally practical.

### 9.2 Drawbacks

- Requires storing intermediate values from the forward pass using significant memory for very large networks.
- Can suffer from vanishing or exploding gradients in extremely deep networks without careful design.

### 9.3 Trade-offs

Backpropagation computes every gradient for a small constant multiple of the forward cost. The price is memory because intermediate activations must be kept until the backward pass uses them.

### 9.4 Common mistakes

- Forgetting to zero gradients before each new backward pass so they accumulate.
- Thinking backpropagation updates the weights when it only computes gradients.
- Calling optimizer.step() before loss.backward() so the update uses old or empty gradients.

---

## 10. Best Practices

### 10.1 Industry standards

Follow the standard zero_grad and forward and loss and backward and step pattern in every training loop.

### 10.2 Optimization techniques

Use gradient checkpointing techniques for very large models where backpropagation's memory usage becomes a genuine bottleneck.

### 10.3 Performance recommendations

Profile the forward and backward pass separately. The backward pass usually takes about twice as long as the forward pass so most speed work targets it.

---

## 11. Real Company Usage

### 11.1 Rumelhart Hinton and Williams

The 1986 Nature paper Learning representations by back-propagating errors by Rumelhart Hinton and Williams showed that backpropagation lets hidden layers learn useful features.

### 11.2 Linnainmaa and reverse mode

Seppo Linnainmaa described reverse mode automatic differentiation in 1970 and Paul Werbos proposed using it to train neural networks in the 1970s and early 1980s.

### 11.3 Meta PyTorch

PyTorch from Meta runs backpropagation through its autograd engine every time loss.backward() is called.

### 11.4 Google TensorFlow and JAX

TensorFlow and JAX from Google implement the same algorithm through GradientTape and jax.grad.

### 11.5 Gradient checkpointing

The 2016 paper Training Deep Nets with Sublinear Memory Cost (Chen et al) introduced gradient checkpointing which recomputes some activations during backpropagation to save memory. It is now built into PyTorch and Hugging Face Transformers.

### 11.6 Microsoft DeepSpeed

Microsoft's DeepSpeed library splits backpropagation's memory load across GPUs so very large models can be trained.

### 11.7 Production architecture

A production training step is forward then backward then a gradient all-reduce across GPUs then an optimiser step. Backpropagation is the backward part and usually the most expensive part.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Implement a full training loop using backpropagation and track how the loss decreases over successive training steps.

### 12.2 Step-by-step implementation

1. Build a two layer network in NumPy and a small regression dataset.
2. Implement the forward pass and the backward pass by hand using the rules from section 4.2.
3. Check your gradients against PyTorch autograd as in section 6.1.
4. Add an update step and train for a few hundred steps while tracking the loss.
5. Rebuild the same model in PyTorch and confirm the loss curves match.

### 12.3 Production-ready approach

In production rely on autograd and focus on the loop around it: mixed precision and gradient clipping and gradient accumulation and checkpoints. Keep the hand written version only as a test of your understanding.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is calling loss.backward() but never calling optimizer.step() so gradients are calculated but weights never change. Another is calling model(X) inside torch.no_grad() during training so there is no graph and backward fails.

### 13.2 Debugging techniques

If the loss does not move check that parameters change after optimizer.step() by comparing a weight before and after. Then check that every parameter's .grad is not None and not all zeros.

### 13.3 Monitoring

Monitor training loss and the total gradient norm together. A loss that stops falling while gradient norms are near zero suggests vanishing gradients. Spiking norms suggest exploding ones.

### 13.4 Logging

Log loss values and gradient statistics at regular intervals to track training progress and catch issues early.

### 13.5 Security

Gradients computed by backpropagation contain information about the training data. In shared or federated training they can leak private examples so they should be protected like the data itself.

### 13.6 Cost optimization

The backward pass is roughly two thirds of the compute in a training step. Mixed precision and fused kernels from torch.compile reduce that cost and gradient checkpointing trades extra compute for lower memory.

---

## 14. Summary

### 14.1 Key takeaways

- Backpropagation efficiently calculates gradients for every weight in a network at once.
- It works backward from the output layer reusing shared intermediate calculations.
- It is the algorithm that made training deep networks computationally practical.

### 14.2 Important points to remember

- Always follow the standard forward backward and optimizer step pattern.
- Backpropagation only calculates gradients it does not itself update weights.
- It can suffer from vanishing or exploding gradients in very deep networks.

### 14.3 Quick revision

Backpropagation calculates gradients for every weight by working backward from the output and reusing the error signal of each layer. It makes deep network training practical. The next lesson covers gradient descent which uses these gradients to update every weight.

