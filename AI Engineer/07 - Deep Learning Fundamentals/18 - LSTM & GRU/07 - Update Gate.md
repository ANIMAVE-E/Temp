# Update Gate

*AI Engineer › Deep Learning Fundamentals › LSTM & GRU* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/update-gate

The previous lesson covered the overall GRU structure and how it simplifies the LSTM. The update gate is the first of the GRU's two gates. It decides the balance between keeping the old state and taking in new content.

![A past state with the update gate deciding how much to keep versus replace blended into the new hidden state](../images/update-gate/1785843731606-399948218.png)

*This is exactly what the update gate does: it decides how much of the past state to carry forward versus replace.*

---

## 1. Introduction

### 1.1 What is it?

The update gate z_t is the part of a GRU that decides for each slot of the hidden state how much of the previous value to keep and how much to replace with new candidate content. It is a vector of values between 0 and 1 produced by a sigmoid.

In this module's convention z_t = σ(W_z · [h_(t−1), x_t] + b_z) and h_t = (1 − z_t) ⊙ h_(t−1) + z_t ⊙ h̃_t. So z_t near 0 keeps the old value and z_t near 1 replaces it with the candidate h̃_t. PyTorch and some textbooks write the formula the other way round so that z_t near 1 means keep. The model is the same and only the label flips.

### 1.2 Why does it exist?

An LSTM uses a forget gate to scale old memory and a separate input gate to scale new content. The GRU ties these two decisions together. Whatever share of a slot it keeps from the past the rest comes from the new candidate. One gate does the work of two which saves a full weight block.

### 1.3 Why should you learn it?

The update gate is the main reason a GRU can remember across long sequences. When z_t stays near 0 for a slot that slot is copied almost unchanged from step to step and gradients pass back through it with little loss. It works together with the reset gate in the next lesson.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of updating your monthly budget sheet. For each line you decide how much to trust last month's figure and how much to move towards this month's new estimate. If you keep 70 percent of the old number you automatically take 30 percent from the new one. You never make two separate decisions. The update gate makes this same single blend decision for every slot of the GRU's hidden state.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team forecasts hourly electricity demand for a city. On normal days the model should lean on the steady daily pattern it has built up. When a heatwave starts the latest readings matter much more. The update gate lets each slot of the GRU state decide how quickly to move towards new evidence.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without the update gate a GRU would replace its state completely at every step like a vanilla RNN and would lose long range memory. With two separate gates instead it would be an LSTM again and lose its parameter saving.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Update gate (z_t) | Sigmoid vector that decides how much of each slot to replace with new content |
| Candidate state (h̃_t) | The proposed new content computed with help from the reset gate in the next lesson |
| Interpolation | Blending two values with weights that add up to 1 such as (1 − z) and z |
| Keep share | The value 1 − z_t which is the fraction of the old state carried forward |

### 3.2 Fundamental principles

The update gate reads the current input and the previous hidden state. It produces one value per slot. Each slot of the new state is then a weighted average of the old value and the candidate value. Because it is an average the new value always lies between the two.

![Looking at current input and previous hidden state deciding how much to keep old state versus new content and blending the two together into the new hidden state](../images/update-gate/1785770385276-341190358.png)

*This single blending decision is the entire mechanism behind GRU's update gate.*

### 3.3 Important components

- The sigmoid output gives a value between 0 and 1 for each slot.
- The previous hidden state is weighted by 1 − z_t which is the share that is kept.
- The candidate content is weighted by z_t which is the share that is replaced.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Join the current input and the previous hidden state into one vector.
> - Pass it through a learned linear layer and a sigmoid to get z_t.
> - Compute the candidate h̃_t using the reset gate from the next lesson.
> - Blend as h_t = (1 − z_t) ⊙ h_(t−1) + z_t ⊙ h̃_t and pass h_t to the next step.

### 4.2 Internal processing

Internally z_t acts as an interpolation weight. When it is near 0 the step reduces to h_t ≈ h_(t−1). The derivative of h_t with respect to h_(t−1) along this direct path is 1 − z_t. So slots that learn to keep their value give gradients a near identity path across many steps. This plays the same role as the LSTM cell state with a forget gate near 1.

### 4.3 Data flow

The current input and previous hidden state flow into the update gate and produce a blend weight. That weight combines the previous state with the candidate content to produce the new hidden state.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An LSTM uses a separate forget gate and input gate. A GRU uses one update gate whose two shares 1 − z_t and z_t always add up to 1. This coupling is simpler but it means a slot cannot keep all of its old value and also take in a lot of new content in the same step.

![LSTM using a separate forget gate and input gate GRU using a single update gate that controls both directions at once and GRU's update gate merging both roles into one](../images/update-gate/1785770386650-87303786.png)

*This merging of two gate roles into one is exactly what gives GRU its efficiency advantage over LSTM covered in earlier lessons.*

### 5.2 Component interaction

- The update gate takes over the roles of the LSTM's forget and input gates.
- It works with the reset gate in the next lesson to define the GRU's behaviour.
- It uses the same sigmoid activation as the LSTM's gates.

### 5.3 Scalability considerations

The update gate is one of three equal weight blocks in a GRU. For input size n and hidden size m it has m × (n + m) weights plus biases. Merging the forget and input decisions into this one block is what removes a quarter of the LSTM's parameters.

### 5.4 Where it fits in production

In production the update gate runs inside nn.GRU in PyTorch and keras.layers.GRU in Keras. In PyTorch's stored weights it is the middle of the three blocks after the reset gate.

---

## 6. Examples

### 6.1 Beginner example

Take a single slot with previous state 0.8 and a candidate value of −0.4. The weights are made up for the example.

```python
import math

def sigmoid(v):
    return 1 / (1 + math.exp(-v))

x_t = 1.0
h_prev = 0.8
h_candidate = -0.4

w_zx, w_zh, b_z = 0.5, -0.5, 0.2
z_t = sigmoid(w_zx * x_t + w_zh * h_prev + b_z)
h_t = (1 - z_t) * h_prev + z_t * h_candidate

print(f"update gate z_t = {z_t:.4f}")
print(f"new hidden h_t  = {h_t:.4f}")

for z in [0.01, 0.5, 0.99]:
    print(f"z = {z}: h_t = {(1 - z) * h_prev + z * h_candidate:+.3f}")
```

```text
update gate z_t = 0.5744
new hidden h_t  = 0.1107
z = 0.01: h_t = +0.788
z = 0.5: h_t = +0.200
z = 0.99: h_t = -0.388
```

The gate input is 0.5 − 0.4 + 0.2 = 0.3 and σ(0.3) is about 0.574. So the slot keeps about 43 percent of 0.8 and takes about 57 percent of −0.4 which gives 0.11. The last three lines show the two extremes. With z = 0.01 the old value survives almost unchanged and with z = 0.99 it is almost fully replaced.

### 6.2 Intermediate example

nn.GRU does not return its gates. The loop below recomputes them from the layer's weights and prints the replace share 1 − z for each step. Remember that PyTorch's own z is the keep share.

```python
import torch
import torch.nn as nn

torch.manual_seed(1)
gru = nn.GRU(input_size=2, hidden_size=3, batch_first=True)
x = torch.randn(1, 5, 2)

W_ir, W_iz, W_in = gru.weight_ih_l0.chunk(3)
W_hr, W_hz, W_hn = gru.weight_hh_l0.chunk(3)
b_ir, b_iz, b_in = gru.bias_ih_l0.chunk(3)
b_hr, b_hz, b_hn = gru.bias_hh_l0.chunk(3)

h = torch.zeros(1, 3)
with torch.no_grad():
    for t in range(x.shape[1]):
        x_t = x[:, t]
        r = torch.sigmoid(x_t @ W_ir.T + b_ir + h @ W_hr.T + b_hr)
        keep = torch.sigmoid(x_t @ W_iz.T + b_iz + h @ W_hz.T + b_hz)
        n = torch.tanh(x_t @ W_in.T + b_in + r * (h @ W_hn.T + b_hn))
        h = (1 - keep) * n + keep * h
        replace = 1 - keep
        print(f"step {t}: replace share = {[round(v, 2) for v in replace[0].tolist()]}")
    _, h_n = gru(x)
print("matches nn.GRU:", torch.allclose(h, h_n[0], atol=1e-6))
```

```text
step 0: replace share = [0.63, 0.44, 0.63]
step 1: replace share = [0.69, 0.42, 0.6]
step 2: replace share = [0.72, 0.39, 0.55]
step 3: replace share = [0.86, 0.32, 0.51]
step 4: replace share = [0.75, 0.32, 0.54]
matches nn.GRU: True
```

Even in this untrained layer the slots behave differently. Slot 0 replaces most of its value at every step while slot 1 keeps about two thirds. After training on real data some slots learn very small replace shares and act as long term memory.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In demand forecasting the update gate can learn to keep a slow seasonal summary almost unchanged while other slots move quickly with the latest readings. Measure this on your trained model by plotting the replace share per slot over time.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of the update gate calculation with PyTorch. It also checks that every new value lies between the old value and the candidate.

```python
import torch
import torch.nn as nn

torch.manual_seed(7)
input_size, hidden_size = 4, 8
update_gate = nn.Linear(input_size + hidden_size, hidden_size)

current_input = torch.rand(1, input_size)
previous_hidden = torch.rand(1, hidden_size)
candidate_content = torch.rand(1, hidden_size) * 2 - 1
combined = torch.cat([current_input, previous_hidden], dim=1)

update_values = torch.sigmoid(update_gate(combined))
new_hidden = (1 - update_values) * previous_hidden + update_values * candidate_content

low = torch.minimum(previous_hidden, candidate_content)
high = torch.maximum(previous_hidden, candidate_content)
print("Update gate:", [round(v, 2) for v in update_values[0].tolist()])
print("New hidden :", [round(v, 2) for v in new_hidden[0].tolist()])
print("Every slot lies between old and candidate:", bool(((new_hidden >= low) & (new_hidden <= high)).all()))
```

```text
Update gate: [0.51, 0.52, 0.64, 0.57, 0.41, 0.42, 0.47, 0.51]
New hidden : [-0.17, 0.11, -0.23, 0.46, 0.45, 0.13, 0.63, -0.22]
Every slot lies between old and candidate: True
```

### 7.2 Code explanation

- update_values is z_t and controls how much of each slot is replaced.
- The blend (1 − z) * old + z * candidate is a weighted average so the result always lies between the two inputs.
- candidate_content is random here only to keep the example short. In a real GRU it comes from the reset gate and a tanh as the next lesson shows.

### 7.3 Best coding practices

- Use the built-in GRU layer for training and recompute gates only for analysis.
- When you read code or papers check which convention they use for z before interpreting gate values.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch nn.GRU and Keras keras.layers.GRU compute the update gate internally.
- Matplotlib or seaborn for plotting the replace share as a heatmap of time steps against slots.

### 8.2 Frameworks

Every major deep learning framework's GRU implementation includes the update gate as a standard built-in component.

### 8.3 Tools

Built-in GRU layers do not expose gate values. Recompute them from the weights as in example 6.2 or use nn.GRUCell inside your own loop when you need them.

### 8.4 When to use each

The update gate is used automatically whenever a GRU layer is used; there is no separate choice to make about including it.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Combines the forget and input decisions into one gate.
- Gives a near identity path for gradients in slots that keep their value.
- Removes a full weight block compared to an LSTM.

### 9.2 Drawbacks

- The keep and replace shares are tied so a slot cannot keep everything and add a lot at once.
- Gate values are not always easy to interpret even when you can plot them.

### 9.3 Trade-offs

The update gate trades the separate control of the LSTM's forget and input gates for one cheaper blend. For many tasks that is enough.

### 9.4 Common mistakes

- Treating the update gate as only a forget gate or only an input gate when it does both.
- Reading PyTorch's z as the replace share. In PyTorch z near 1 means keep.
- Expecting the new state to overshoot the candidate. It is a weighted average so it always lies between the old value and the candidate.

---

## 10. Best Practices

### 10.1 Industry standards

Rely on the framework's GRU layer for training and inference. Keep a small analysis script like example 6.2 for inspecting gates.

### 10.2 Optimization techniques

When a task needs long memory check that some slots have learned small replace shares. If none have the model may need a larger hidden size or a different architecture.

### 10.3 Performance recommendations

Do not run a Python loop over time steps in training. The fused GRU kernel is much faster and gives the same result.

---

## 11. Real Company Usage

### 11.1 Google

Google's Tacotron text to speech model from 2017 used GRU layers in its attention and decoder networks and a bidirectional GRU inside its CBHG modules. WaveRNN from DeepMind in 2018 generated audio with a single GRU style layer small enough to run in real time on a mobile CPU. Every GRU layer in these systems decides its keep and replace shares with an update gate like the one in this lesson.

### 11.2 Mozilla and Xiph

RNNoise released by Jean-Marc Valin through Mozilla and Xiph in 2017 removes background noise from calls with a small network built from GRU layers. LPCNet from 2019 uses GRUs to synthesise speech cheaply on ordinary CPUs. Every GRU layer in these systems decides its keep and replace shares with an update gate like the one in this lesson.

### 11.3 Gravity R&D

GRU4Rec by Hidasi and colleagues at Gravity R&D was published at ICLR 2016. It used GRUs to recommend the next item from a user's clicks in a browsing session and became a standard baseline for session based recommendation. Every GRU layer in these systems decides its keep and replace shares with an update gate like the one in this lesson.

### 11.4 Research comparisons

Chung and colleagues compared GRU and LSTM in 2014 and found them broadly comparable on music and speech modelling. Jozefowicz and colleagues at Google tested thousands of variants in 2015 and found that GRU often beat LSTM unless LSTM got a forget gate bias of 1. Every GRU layer in these systems decides its keep and replace shares with an update gate like the one in this lesson.

### 11.5 Production architecture

These systems process every audio frame or click under a small compute budget. The update gate gives them long memory without the extra cost of an LSTM's separate forget and input gates.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a GRU on a sequence task and extract update gate values to visualize how the model balances old and new information.

### 12.2 Step-by-step implementation

1. Train a GRU on a sequence task such as demand forecasting or sentiment classification.
2. Recompute the update gate at each time step for a test sequence using the loop from example 6.2.
3. Plot the replace share over time for each slot.
4. Discuss how high and low values line up with the actual content of the sequence.

### 12.3 Production-ready approach

A production-ready approach relies on a framework's built-in GRU implementation using visualization tools to interpret update gate behavior when needed.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

In hand written GRU code a common bug is mixing the two conventions. Writing h = z * candidate + (1 − z) * old with weights copied from PyTorch flips keep and replace and the results will not match nn.GRU.

### 13.2 Debugging techniques

If a GRU adapts too slowly to new information check the replace share at the steps where it should react. Values near 0 there mean the gate is holding on to the old state.

### 13.3 Monitoring

During development track the average replace share per layer. A value close to 1 everywhere means the GRU behaves like a vanilla RNN with no long memory.

### 13.4 Logging

Log update gate statistics when debugging unexpected GRU behavior on specific sequences.

### 13.5 Security

There are no special security concerns unique to the update gate.

### 13.6 Cost optimization

Merging two gates into one update gate is the main saving of a GRU over an LSTM. You get one weight block less per layer.

---

## 14. Summary

### 14.1 Key takeaways

- The update gate decides the balance between old hidden state and new candidate content.
- It combines the roles of LSTM's separate forget and input gates into one.
- It contributes directly to GRU's overall efficiency advantage over LSTM.

### 14.2 Important points to remember

- The update gate gives a smooth blend and not a hard keep or replace choice.
- It works with the reset gate in the next lesson to fully define the GRU.
- The next lesson covers the reset gate which decides how much old information shapes the new candidate.

### 14.3 Quick revision

The update gate decides how much of each slot of the GRU state to keep and how much to replace with new content using h_t = (1 − z_t) ⊙ h_(t−1) + z_t ⊙ h̃_t. It does the job of the LSTM's forget and input gates together. The next lesson covers the reset gate which decides how much old information shapes the candidate itself.

