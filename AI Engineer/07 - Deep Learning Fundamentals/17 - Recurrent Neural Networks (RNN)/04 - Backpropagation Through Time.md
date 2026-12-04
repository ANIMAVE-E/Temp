# Backpropagation Through Time

*AI Engineer › Deep Learning Fundamentals › Recurrent Neural Networks (RNN)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/backpropagation-through-time

The previous lesson covered unrolling visualizing the recurrent loop as a flat chain. Backpropagation through time describes how gradients actually flow backward through that chain letting a recurrent network learn from its errors.

![Loss at the final time step with gradients flowing backward through each time step all the way to the first](../images/backpropagation-through-time/1785843672593-343439348.png)

*This is exactly what backpropagation through time does: it pushes gradients backward across every time step in the sequence.*

---

## 1. Introduction

### 1.1 What is it?

Backpropagation through time (BPTT) is ordinary backpropagation run on the unrolled chain from the previous lesson. The loss is pushed backward from the last time step to the first. At every step the gradient for the shared weights is collected and all of these pieces are added up before one weight update.

### 1.2 Why does it exist?

A recurrent network uses W_xh and W_hh at every time step. A change to W_hh changes h_1 which changes h_2 and so on all the way to the loss. To get the true gradient you must follow every one of those paths back through time. BPTT is simply the bookkeeping that does this.

### 1.3 Why should you learn it?

BPTT explains how every RNN LSTM and GRU learns. It also shows where the vanishing and exploding gradient problems in the next two lessons come from and why long sequences are trained in chunks with truncated BPTT.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Reviewing an entire chain of decisions that led to a final outcome tracing backward from the result to identify exactly which earlier decisions contributed and by how much is exactly what backpropagation through time does for a recurrent network's errors.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team trains a model that reads a customer's last 30 app events and predicts churn. The prediction is made only after event 30 but event 3 (a failed payment) is what really matters. BPTT is how the error at step 30 travels back to adjust the weights that processed event 3.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without BPTT you could only train the weights based on their effect at the last step. The network would never learn that what it did with an early input mattered for a later error.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| BPTT | Backpropagation applied to the unrolled recurrent chain from the last step back to the first |
| δ_t (delta) | The gradient of the loss with respect to the hidden state h_t |
| Gradient accumulation over time | Adding the gradient for a shared weight from every time step before the update |
| Truncated BPTT | Running backpropagation over chunks of k steps and cutting the gradient between chunks while still passing the hidden state forward |
| Jacobian ∂h_t/∂h_(t-1) | How much the new hidden state changes when the previous one changes. For a vanilla RNN it equals diag(1 - h_t²) · W_hh |

### 3.2 Fundamental principles

The loss can be computed at the last step only (for example sequence classification) or at every step and summed (for example next value prediction). Either way the gradient for the hidden state at step t has two sources: the loss at step t itself and the gradient coming back from step t+1. For a vanilla RNN this gives δ_t = ∂L_t/∂h_t + W_hhᵀ · (δ_(t+1) ⊙ (1 - h_(t+1)²)). The gradient for W_hh is then the sum over t of (δ_t ⊙ (1 - h_t²)) · h_(t-1)ᵀ.

![Calculating loss at the end of the unrolled chain flowing the gradient backward through every time step and accumulating gradient contributions from each step](../images/backpropagation-through-time/1785769574509-275770123.png)

*Gradients flow backward along the same arrows the hidden state used going forward and each step adds its share to the shared weights.*

### 3.3 Important components

- The unrolled chain from the previous lesson which gives the paths gradients flow along.
- The stored forward values h_1 to h_T which BPTT needs for the tanh derivative 1 - h_t².
- The recursive delta δ_t that carries the gradient from step t+1 back to step t through W_hhᵀ.
- Gradient accumulation that sums each step's contribution for W_xh W_hh and the bias.
- The chain rule from the backpropagation module applied once per time step.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Run the forward pass over all T steps and keep every hidden state h_1 to h_T.
> - Compute the loss at the last step or at every step.
> - Start at t = T with δ_T equal to the loss gradient for h_T.
> - Multiply by the tanh derivative (1 - h_t²) and add (δ_t ⊙ (1 - h_t²)) · h_(t-1)ᵀ to the W_hh gradient (and the matching term to W_xh).
> - Pass the gradient back with W_hhᵀ to get δ_(t-1) and add any loss at step t-1.
> - Repeat until t = 1 then update the weights once with the summed gradient.

### 4.2 Internal processing

The key detail is the repeated factor W_hhᵀ · diag(1 - h_t²) that the gradient is multiplied by at every step back. Going back k steps multiplies k of these factors together. If they are mostly smaller than 1 the gradient shrinks towards zero and if they are mostly larger than 1 it grows. That single product is the root of the vanishing and exploding gradient problems in the next two lessons.

### 4.3 Data flow

Forward values flow left to right and are stored. Gradients flow right to left along the same arrows. Each step adds its share to the shared weight gradients so the final gradient for W_hh is one total built from every step.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Every time step contributes its own gradient for the same shared weights. These contributions are summed and the shared weights are updated once using the total.

![Every time step contributing its own gradient for the same shared weights these contributions being summed together and the shared weights updating once using this combined total](../images/backpropagation-through-time/1785769576086-58598741.png)

*This combining of gradients from every time step is exactly what lets a single set of shared weights covered in the previous lesson learn from an entire sequence at once.*

### 5.2 Component interaction

- BPTT is the backpropagation algorithm from the earlier module applied to the unrolled chain from the previous lesson.
- The repeated W_hh factor in the backward pass causes the vanishing gradient problem in the next lesson and the exploding gradient problem in the lesson after.
- An optimiser such as SGD or Adam from earlier modules then applies the summed gradient to the shared weights.
- LSTM and GRU in the next module change the recurrent step so that the backward product does not shrink as fast.

### 5.3 Scalability considerations

Full BPTT over T steps costs about as much compute as the forward pass and must store T hidden states so memory grows linearly with T. Truncated BPTT (described by Williams and Peng in 1990) caps this by backpropagating over chunks of k steps. Memory then depends on k not on the full sequence length but the model cannot learn dependencies much longer than k.

### 5.4 Where it fits in production

In production BPTT runs automatically whenever you call loss.backward() on a recurrent model. Your real decisions are the chunk length for truncated BPTT whether the loss is per step or at the end and gradient clipping to guard against explosions.

---

## 6. Examples

### 6.1 Beginner example

Write BPTT by hand for a 4 step vanilla RNN with a squared error loss on the last hidden state and compare the W_hh gradient with PyTorch autograd. The backward loop is the δ_t recursion from section 3.2.

```python
import torch

torch.manual_seed(0)
H, D, T = 3, 2, 4
W_xh = torch.randn(H, D) * 0.5
W_hh = torch.randn(H, H) * 0.5
xs = torch.randn(T, D)
target = torch.tensor([0.5, -0.2, 0.1])

hs = [torch.zeros(H)]
for t in range(T):
    hs.append(torch.tanh(W_xh @ xs[t] + W_hh @ hs[-1]))

dW_hh = torch.zeros(H, H)
dh = hs[-1] - target
for t in reversed(range(T)):
    da = dh * (1 - hs[t + 1] ** 2)
    dW_hh += torch.outer(da, hs[t])
    dh = W_hh.T @ da

W = W_hh.clone().requires_grad_(True)
h = torch.zeros(H)
for t in range(T):
    h = torch.tanh(W_xh @ xs[t] + W @ h)
loss = 0.5 * ((h - target) ** 2).sum()
loss.backward()

print("manual BPTT matches autograd:", torch.allclose(dW_hh, W.grad, atol=1e-6))
```

```text
manual BPTT matches autograd: True
```

dh starts as the loss gradient for h_T. At each step da applies the tanh derivative then torch.outer(da hs[t]) adds this step's share to the W_hh gradient and W_hh.T @ da sends the gradient back to the previous step.

### 6.2 Intermediate example

Measure how large the gradient is at each time step of a 30 step vanilla RNN when the loss is only at the last step. retain_grad() keeps the gradient of every hidden state so we can print it.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
cell = nn.RNNCell(input_size=1, hidden_size=16)
head = nn.Linear(16, 1)
sequence = torch.randn(30, 1, 1)

h = torch.zeros(1, 16)
states = []
for t in range(30):
    h = cell(sequence[t], h)
    h.retain_grad()
    states.append(h)

loss = head(states[-1]).pow(2).mean()
loss.backward()

for t in [29, 25, 20, 10, 0]:
    print(f"step {t:2d} gradient norm {states[t].grad.norm().item():.2e}")
```

```text
step 29 gradient norm 1.13e-01
step 25 gradient norm 7.52e-03
step 20 gradient norm 3.42e-04
step 10 gradient norm 4.88e-07
step  0 gradient norm 7.46e-10
```

The gradient falls by roughly a factor of 10 every 3 to 4 steps back. By step 0 it is about a hundred million times smaller than at step 29 so the first inputs barely affect learning. This is the vanishing gradient problem covered in the next lesson.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Recurrent language models in the 2010s were trained with truncated BPTT. For example the AWD-LSTM language model (Merity and others 2017) backpropagated over chunks of about 70 tokens while carrying the hidden state forward across the whole text.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of BPTT in PyTorch. One call to loss.backward() runs the whole backward pass through all 5 time steps.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
rnn = nn.RNN(input_size=1, hidden_size=4, batch_first=True)
output_layer = nn.Linear(4, 1)

sequence = torch.rand(1, 5, 1)
target = torch.rand(1, 1)

output, hidden = rnn(sequence)
prediction = output_layer(hidden.squeeze(0))
loss = nn.functional.mse_loss(prediction, target)

loss.backward()
print("loss:", round(loss.item(), 4))
print("weight_hh_l0 grad shape:", tuple(rnn.weight_hh_l0.grad.shape))
print("weight_hh_l0 grad norm:", round(rnn.weight_hh_l0.grad.norm().item(), 4))
```

```text
loss: 1.4774
weight_hh_l0 grad shape: (4, 4)
weight_hh_l0 grad norm: 0.5426
```

Here is truncated BPTT on a 1,000 step sine wave in chunks of 50 steps. The hidden state is passed forward between chunks but detach() stops the gradient at the chunk border.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
rnn = nn.RNN(input_size=1, hidden_size=16, batch_first=True)
head = nn.Linear(16, 1)
optimizer = torch.optim.Adam(list(rnn.parameters()) + list(head.parameters()), lr=0.01)

long_series = torch.sin(torch.linspace(0, 60, 1001)).view(1, -1, 1)
inputs, targets = long_series[:, :-1], long_series[:, 1:]
chunk = 50

h = None
for start in range(0, inputs.size(1), chunk):
    x = inputs[:, start:start + chunk]
    y = targets[:, start:start + chunk]
    if h is not None:
        h = h.detach()
    out, h = rnn(x, h)
    loss = nn.functional.mse_loss(head(out), y)
    optimizer.zero_grad()
    loss.backward()
    optimizer.step()

print("chunks trained:", inputs.size(1) // chunk)
print("last chunk loss below 0.05:", loss.item() < 0.05)
```

```text
chunks trained: 20
last chunk loss below 0.05: True
```

### 7.2 Code explanation

- loss.backward() runs BPTT: autograd walks the recorded unrolled chain backward through all 5 steps.
- weight_hh_l0.grad has the same shape as W_hh (4 × 4) and holds the sum of the contributions from every step.
- In the truncated example h.detach() keeps the hidden state values but cuts the graph so each backward pass covers only 50 steps.
- Calling optimizer.step() once per chunk gives many updates per long sequence which also speeds up training.

### 7.3 Best coding practices

- Let autograd do BPTT. Write it by hand only to learn or to check a custom cell.
- For long sequences use truncated BPTT with detach() between chunks.
- Clip gradients with torch.nn.utils.clip_grad_norm_ before optimizer.step() to guard against exploding gradients.
- Call optimizer.zero_grad() every step since PyTorch adds new gradients to old ones by default.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch: autograd runs BPTT automatically and detach() gives you truncated BPTT.
- TensorFlow and Keras: tf.GradientTape records the recurrent loop and stateful=True layers let you train in chunks while carrying state.
- JAX: jax.grad through a jax.lax.scan loop performs BPTT.

### 8.2 Frameworks

No framework asks you to write BPTT. They differ only in how you carry state between chunks and how you cut the gradient.

### 8.3 Tools

Gradient hooks or retain_grad() as in section 6.2 show the gradient size at each time step. TensorBoard or Weights and Biases can log the total gradient norm per training step to spot vanishing or exploding gradients early.

### 8.4 When to use each

Use full BPTT when sequences are short (up to a few hundred steps) and fit in memory. Use truncated BPTT for long streams such as long texts audio or sensor logs.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gives the exact gradient for shared weights by summing their effect at every time step.
- Reuses standard backpropagation so no new learning algorithm is needed.
- Truncated BPTT makes training on very long streams practical.

### 9.2 Drawbacks

- Memory grows with the number of steps backpropagated because every hidden state must be stored.
- The repeated multiplication by W_hh makes gradients vanish or explode over long ranges.
- Steps must be processed in order so BPTT cannot be parallelised across time.
- Truncated BPTT cannot learn dependencies much longer than the chunk length.

### 9.3 Trade-offs

Longer backpropagation windows let the model learn longer dependencies but cost more memory and time and suffer more from vanishing and exploding gradients. Shorter windows are cheap and stable but blind to long range effects.

### 9.4 Common mistakes

- Carrying the hidden state across chunks without detach() so the graph keeps growing.
- Forgetting optimizer.zero_grad() so gradients from earlier chunks pile up.
- Assuming the loss must be at the last step only when per step losses give a stronger training signal.
- Training on full very long sequences and running out of GPU memory instead of using truncated BPTT.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is automatic BPTT through autograd with truncated BPTT for long data and gradient norm clipping on every update.

### 10.2 Optimization techniques

Pick the truncation length from the data: it should cover the longest dependency you expect. Sort or bucket sequences by length to reduce padding and use per step losses when every step has a label.

### 10.3 Performance recommendations

Log the gradient norm every step. Sudden spikes point to exploding gradients and tiny early step gradients point to vanishing gradients which the next two lessons cover in detail.

---

## 11. Real Company Usage

### 11.1 Google (Keras)

Keras which Google maintains supports chunked training of long sequences through stateful recurrent layers. The layer keeps its final state from one batch as the starting state for the next while gradients stay within each batch which is truncated BPTT.

### 11.2 Meta (PyTorch)

PyTorch which began at Meta performs BPTT through autograd. Its official word language model example trains an LSTM with a bptt length argument and detaches the hidden state between chunks.

### 11.3 Research history

Paul Werbos described backpropagation through time in 1990 and Williams and Peng described the truncated form in the same year. Most recurrent language models of the 2010s including AWD-LSTM used truncated BPTT.

### 11.4 Production architecture

Production recurrent training loops read long data as a stream split it into fixed length chunks carry the detached hidden state forward clip gradients and update once per chunk.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a small RNN measure the gradient reaching each time step and compare full and truncated BPTT on a long sequence.

### 12.2 Step-by-step implementation

1. Build the 30 step gradient probe from section 6.2 and plot gradient norm against time step on a log scale.
2. Repeat with sequence lengths 10 50 and 100 and note where the gradient becomes negligible.
3. Train the sine wave model from section 7.1 with chunk lengths 10 50 and 200 and record time memory and final loss.
4. Add gradient clipping and compare training stability with and without it.

### 12.3 Production-ready approach

A production ready approach uses autograd for BPTT a truncation length chosen from the data detach() between chunks gradient clipping and logging of gradient norms.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are a growing graph from a missing detach() between chunks gradients summed across iterations from a missing zero_grad() and RuntimeError: Trying to backward through the graph a second time when a hidden state from an old graph is reused.

### 13.2 Debugging techniques

Check a custom recurrent cell against autograd with a small manual BPTT as in section 6.1 or with torch.autograd.gradcheck on double precision inputs. Use retain_grad() to see how large the gradient is at each step.

### 13.3 Monitoring

Track the global gradient norm and the per layer gradient norms during training. Very small norms for the recurrent weights hint at vanishing gradients and spikes hint at exploding gradients.

### 13.4 Logging

Log the truncation length clipping threshold and whether the loss is per step or at the end with every run since all three change what the model can learn.

### 13.5 Security

BPTT has no special security concerns. Normal training data controls still apply.

### 13.6 Cost optimization

Truncated BPTT reduces memory from the full sequence length to the chunk length and gives more updates per pass over the data which usually shortens training.

---

## 14. Summary

### 14.1 Key takeaways

- BPTT is backpropagation on the unrolled chain going from the last step back to the first.
- The gradient for a shared weight is the sum of its contributions from every time step.
- At each step back the gradient is multiplied by W_hhᵀ and the tanh derivative which can shrink or grow it.
- Truncated BPTT backpropagates over fixed length chunks while carrying the hidden state forward.

### 14.2 Important points to remember

- loss.backward() on a recurrent model runs BPTT for you.
- Use detach() between chunks and zero_grad() every update.
- The next lesson covers the vanishing gradient problem where this backward product shrinks to almost nothing.

### 14.3 Quick revision

Backpropagation through time sends gradients backward through every step of the unrolled chain and sums each step's contribution for the shared weights. Truncated BPTT keeps long sequences affordable. The next lesson covers the vanishing gradient problem which happens when the repeated backward multiplication shrinks the gradient towards zero.

