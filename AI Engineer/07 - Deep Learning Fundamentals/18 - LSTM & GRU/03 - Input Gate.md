# Input Gate

*AI Engineer › Deep Learning Fundamentals › LSTM & GRU* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/input-gate

The previous lesson covered the forget gate which decides what old information to remove from memory. The input gate is its partner. It decides what new information to write into memory and together the two gates complete the cell state update.

![New information with the input gate deciding what to add storing relevant new information in the cell state](../images/input-gate/1785843725421-317480899.png)

*This is exactly what the input gate does: it decides which new information is worth adding to the cell state.*

---

## 1. Introduction

### 1.1 What is it?

The input gate is the part of an LSTM cell that decides how much new information from the current time step gets written into the cell state. It is a vector of numbers between 0 and 1 with one value for each memory slot. A value near 1 means write this slot's new content almost fully. A value near 0 means leave this slot almost untouched.

In symbols the input gate is i_t = σ(W_i · [h_(t−1), x_t] + b_i) and the candidate content is C̃_t = tanh(W_C · [h_(t−1), x_t] + b_C). The cell state is then updated as C_t = f_t ⊙ C_(t−1) + i_t ⊙ C̃_t. Here [h_(t−1), x_t] means the previous hidden state and the current input joined into one vector. The symbol ⊙ means multiplying two vectors slot by slot and f_t is the forget gate from the previous lesson.

### 1.2 Why does it exist?

A plain RNN rewrites its whole hidden state at every step. One noisy input can wash away what the network learned many steps earlier. The input gate makes writing selective. The network learns from data which inputs deserve a place in long term memory and which ones can be mostly ignored.

### 1.3 Why should you learn it?

The input gate and the forget gate together decide every change to the LSTM cell state. Once you understand both you can read the full cell update equation and reason about why an LSTM remembers or forgets something. The same idea of a learned gate that controls how much to write comes back in the GRU update gate later in this module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A student in a lecture does not copy every word the teacher says. She writes the formula and the exam date in full and skips the jokes. For each point she decides how much of it deserves space in her notebook. The input gate makes the same decision for every slot of the cell state that was introduced in the LSTM architecture lesson.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A bank's support team builds an LSTM model that reads a customer chat message by message to tag the issue. When the customer writes that a UPI payment failed this detail must stay in memory for the rest of the chat. Greetings and replies like okay thanks should barely change memory. The input gate learns to open wide on the important message and stay nearly shut on the small talk.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without an input gate the network would add every candidate value at full strength. Memory would fill up with noise and an important fact would be diluted a little more by every new step. The input gate gives the network a learned filter on what reaches long term memory.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Input gate (i_t) | Sigmoid output between 0 and 1 for each memory slot that says how much new content to write |
| Candidate values (C̃_t) | Proposed new content between −1 and 1 produced by a tanh layer |
| Sigmoid | Activation from an earlier module that squashes any number into the range 0 to 1 so it works as a soft switch |
| Tanh | Activation from an earlier module that squashes any number into the range −1 to 1 so candidates can push memory up or down |
| Element wise product (⊙) | Multiplying two vectors of the same length slot by slot |

### 3.2 Fundamental principles

The input gate calculation has two parts that read the same inputs. A sigmoid layer decides how much to write into each slot. A tanh layer proposes what to write. Multiplying the two gives the actual update. Tanh is used for the candidate because its output can be negative as well as positive so new information can lower a memory value as well as raise it. Sigmoid is used for the gate because a value between 0 and 1 behaves like a volume knob.

![Part one a sigmoid deciding how much of the new information matters part two a tanh creating the actual candidate new information and combining both parts to get the actual update](../images/input-gate/1785770045535-854379385.png)

*This two-part structure importance and content calculated separately is exactly what gives the input gate its precise control over what gets added to memory.*

### 3.3 Important components

- The sigmoid part decides how important the new information is for each slot.
- The tanh part generates the actual candidate values that could be written.
- The combined update multiplies these two parts slot by slot and is then added to the cell state.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Join the current input and the previous hidden state into one vector just like the forget gate does.
> - Pass this vector through a learned linear layer and a sigmoid to get the input gate i_t.
> - Pass the same vector through a different learned linear layer and a tanh to get the candidate values C̃_t.
> - Multiply i_t by C̃_t slot by slot to get the new information that will actually be written.
> - Add this to the old cell state that the forget gate has already scaled to get the new cell state C_t.

### 4.2 Internal processing

Internally the sigmoid and tanh calculations run in parallel on the same input and their outputs are multiplied element by element. Real implementations go one step further. All four LSTM blocks are computed with one large matrix multiplication and the result is split into four equal pieces. PyTorch stores these pieces in the order input gate then forget gate then candidate then output gate inside weight_ih_l0 and weight_hh_l0.

### 4.3 Data flow

The current input and previous hidden state flow into both the sigmoid and tanh calculations with their outputs combining into a single update that flows into the cell state.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The forget gate output multiplied by the old cell state and the input gate output multiplied by candidate new information are added together to produce the fully updated cell state.

![The forget gate output multiplied by old cell state the input gate output multiplied by candidate new information and these two results being added together](../images/input-gate/1785770047045-253237418.png)

*This addition of the two results is exactly how the cell state covered in an earlier lesson gets its complete update at every time step.*

### 5.2 Component interaction

- The input gate works alongside the forget gate covered in the previous lesson to fully update the cell state.
- It uses both sigmoid and tanh activations both covered in an earlier module together in its calculation.
- The output gate covered in the next lesson uses this same updated cell state to decide what to actually reveal.

### 5.3 Scalability considerations

All four LSTM blocks have the same size so the input gate and the candidate layer together hold half of all LSTM weights. For input size n and hidden size m each block has m × (n + m) weights plus biases. PyTorch keeps two bias vectors per block so nn.LSTM(4, 8) has 4 × (8 × 12 + 16) = 448 parameters and 224 of them belong to the input gate and the candidate layer.

### 5.4 Where it fits in production

In production you never write the input gate yourself. It sits inside nn.LSTM in PyTorch and keras.layers.LSTM in Keras. On a GPU these layers run all gates together in a fused kernel such as the one in cuDNN.

---

## 6. Examples

### 6.1 Beginner example

Take a cell with a single memory slot so every number is a scalar. The current input is 1.0 and the previous hidden state is 0.5. The old cell state is 2.0 and the forget gate has already given 0.9. The weights below are made up for the example.

```python
import math

def sigmoid(z):
    return 1 / (1 + math.exp(-z))

x_t = 1.0
h_prev = 0.5
c_prev = 2.0
f_t = 0.9

w_ix, w_ih, b_i = 0.8, 0.4, -0.2
w_cx, w_ch, b_c = 1.2, -0.6, 0.1

i_t = sigmoid(w_ix * x_t + w_ih * h_prev + b_i)
c_tilde = math.tanh(w_cx * x_t + w_ch * h_prev + b_c)
c_t = f_t * c_prev + i_t * c_tilde

print(f"input gate i_t    = {i_t:.4f}")
print(f"candidate C~_t    = {c_tilde:.4f}")
print(f"new info added    = {i_t * c_tilde:.4f}")
print(f"new cell state    = {c_t:.4f}")
```

```text
input gate i_t    = 0.6900
candidate C~_t    = 0.7616
new info added    = 0.5255
new cell state    = 2.3255
```

The gate input is 0.8 + 0.2 − 0.2 = 0.8 and σ(0.8) is about 0.69. The candidate input is 1.2 − 0.3 + 0.1 = 1.0 and tanh(1.0) is about 0.76. So the cell keeps 0.9 × 2.0 = 1.8 from the past and writes 0.69 × 0.76 ≈ 0.53 of new content which gives 2.33.

### 6.2 Intermediate example

nn.LSTM does not return its gate values. You can still see them by recomputing every gate from the layer's own weights. The loop below does exactly that for a short random sequence and then checks that the final hidden state matches the built-in layer.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
lstm = nn.LSTM(input_size=3, hidden_size=4, batch_first=True)
x = torch.randn(1, 5, 3)

W_ih = lstm.weight_ih_l0
W_hh = lstm.weight_hh_l0
b = lstm.bias_ih_l0 + lstm.bias_hh_l0
h = torch.zeros(1, 4)
c = torch.zeros(1, 4)

with torch.no_grad():
    for t in range(x.shape[1]):
        gates = x[:, t] @ W_ih.T + h @ W_hh.T + b
        i, f, g, o = gates.chunk(4, dim=1)
        i = torch.sigmoid(i)
        f = torch.sigmoid(f)
        g = torch.tanh(g)
        o = torch.sigmoid(o)
        c = f * c + i * g
        h = o * torch.tanh(c)
        print(f"step {t}: input gate = {[round(v, 2) for v in i[0].tolist()]}")
    out, (h_n, c_n) = lstm(x)
    print("matches nn.LSTM:", torch.allclose(h, h_n[0], atol=1e-6))
```

```text
step 0: input gate = [0.37, 0.61, 0.64, 0.33]
step 1: input gate = [0.34, 0.52, 0.57, 0.41]
step 2: input gate = [0.37, 0.57, 0.56, 0.41]
step 3: input gate = [0.32, 0.45, 0.5, 0.48]
step 4: input gate = [0.51, 0.52, 0.65, 0.4]
matches nn.LSTM: True
```

This model is untrained so the values hover around 0.5. After training on real data the same loop shows slots that open strongly on informative steps and stay low on others. That pattern is what the hands-on project asks you to plot.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In a speech recognition model that reads audio frames one by one some input gate slots tend to open when a new sound begins and stay low during steady silence. The exact pattern differs between trained models so treat it as something to measure on your own network rather than a fixed rule.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of the input gate calculation with PyTorch. It also performs the full cell state update with a fixed forget gate value of 0.9 so you can see where the input gate's output goes.

```python
import torch
import torch.nn as nn

torch.manual_seed(42)
input_size, hidden_size = 4, 8
input_gate = nn.Linear(input_size + hidden_size, hidden_size)
candidate_layer = nn.Linear(input_size + hidden_size, hidden_size)

current_input = torch.rand(1, input_size)
previous_hidden = torch.rand(1, hidden_size)
previous_cell = torch.rand(1, hidden_size)
forget_values = torch.full((1, hidden_size), 0.9)
combined = torch.cat([current_input, previous_hidden], dim=1)

input_values = torch.sigmoid(input_gate(combined))
candidate_values = torch.tanh(candidate_layer(combined))
update = input_values * candidate_values
new_cell = forget_values * previous_cell + update

print("Input gate range:", round(input_values.min().item(), 3), "to", round(input_values.max().item(), 3))
print("Candidate range:", round(candidate_values.min().item(), 3), "to", round(candidate_values.max().item(), 3))
print("Update shape:", tuple(update.shape))
print("New cell state shape:", tuple(new_cell.shape))
```

```text
Input gate range: 0.374 to 0.734
Candidate range: -0.773 to 0.373
Update shape: (1, 8)
New cell state shape: (1, 8)
```

### 7.2 Code explanation

- input_values comes from a sigmoid so every value lies between 0 and 1 and controls how much of each candidate is used.
- candidate_values comes from a tanh so values lie between −1 and 1 and form the actual content of the update.
- forget_values is fixed at 0.9 only to keep the example short. In a real cell it comes from the forget gate layer.
- new_cell is the full update C_t = f_t ⊙ C_(t−1) + i_t ⊙ C̃_t from section 1.1.

### 7.3 Best coding practices

- Use a framework's built-in LSTM implementation that handles the input gate internally rather than implementing it manually for production.
- Study both the sigmoid and tanh components separately to fully understand how the input gate combines importance and content.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch nn.LSTM and Keras keras.layers.LSTM compute the input gate internally inside their standard LSTM layers.
- Matplotlib or seaborn for plotting input gate activations as a heatmap of time steps against memory slots.

### 8.2 Frameworks

Every major deep learning framework's LSTM implementation includes the input gate as a standard built-in component.

### 8.3 Tools

Built-in LSTM layers do not expose their gate values. To inspect them you recompute the gates from the layer weights as in example 6.2 or write a small custom cell that returns them.

### 8.4 When to use each

The input gate is used automatically whenever an LSTM layer is used; there is no separate choice to make about including it.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Allows the network to learn which new information is worth remembering.
- Works with the forget gate to fully control cell state updates.
- Writes into memory by addition rather than by overwriting which helps gradients flow back through many time steps.

### 9.2 Drawbacks

- Adds extra parameters and computation using two separate calculations sigmoid and tanh.
- Its learned behavior is not always easy to interpret directly even though it can be visualized.

### 9.3 Trade-offs

The input gate adds weights and computation in exchange for precise learned control over what new information is remembered. That control is a large part of why LSTMs handle long sequences better than plain RNNs.

### 9.4 Common mistakes

- Confusing the input gate's sigmoid output with the candidate values from the tanh when both are needed together.
- Thinking the input gate writes into the hidden state. It writes into the cell state and the hidden state is produced later through the output gate.
- Assuming PyTorch stores gates in the order input then forget then output then candidate. The real order is input then forget then candidate then output.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice relies on a framework's built-in LSTM implementation that correctly implements the input gate internally.

### 10.2 Optimization techniques

Visualise input gate behaviour when you want to understand what a trained LSTM prioritises. Averages per time step are a good first view and a heatmap per slot shows more detail.

### 10.3 Performance recommendations

Use the built-in layer for training so the GPU can run its fused kernel. A Python loop over time steps like example 6.2 is fine for inspection but many times slower for real training.

---

## 11. Real Company Usage

### 11.1 Google

Google Neural Machine Translation launched in 2016 used deep stacks of LSTM layers in its encoder and decoder as described in the GNMT paper by Wu and colleagues. Every cell in those stacks had its own input gate that decided how much new information to write into memory.

### 11.2 OpenAI

OpenAI Five the Dota 2 agent from 2018 and 2019 used a large single layer LSTM as the core of its policy network. The input gate in that LSTM decided how much new information to write into memory as the game moved from one observation to the next.

### 11.3 Meta

In 2017 Facebook announced that its translation system had moved fully to neural machine translation built on LSTM sequence to sequence models with attention. Each of those LSTM cells relied on its input gate at every word.

### 11.4 Uber

Uber engineers wrote publicly in 2017 about forecasting extreme demand events such as holidays with LSTM networks. In that kind of time series model the input gate decided how much new information to write into memory for every new data point.

### 11.5 Amazon

Amazon's DeepAR forecasting model which is offered as a built-in algorithm in SageMaker is an autoregressive recurrent network built from LSTM cells. The input gate inside those cells decided how much new information to write into memory for each step of the series.

### 11.6 Microsoft

Microsoft's 2016 conversational speech recognition system which matched professional transcribers on the Switchboard benchmark used LSTM based acoustic and language models. Their input gate worked the same way as the one in this lesson.

### 11.7 Production architecture

Since about 2018 many of these products have moved to Transformers. LSTMs still run in small on-device and streaming models where their fixed memory per step is cheap. In every such deployment the input gate runs automatically inside the layer.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train an LSTM on a sequence task and extract input gate values to visualize what new information the model chooses to add.

### 12.2 Step-by-step implementation

1. Train an LSTM on a sequence classification or prediction task.
2. Recompute input gate activations at each time step for a test sequence using the loop from example 6.2.
3. Plot these values over time to see where the model writes significant new information.
4. Discuss how these patterns relate to the actual content of the sequence.

### 12.3 Production-ready approach

A production-ready approach relies on a framework's built-in LSTM implementation using visualization tools to interpret input gate behavior when needed.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug in hand written cells is mixing up the gate order when copying weights from nn.LSTM. Another is using a sigmoid for the candidate values which means new information can never lower a memory value.

### 13.2 Debugging techniques

If an LSTM seems slow to pick up clearly important new information recompute its input gate activations on that sequence and check whether the gate actually opens at the important step.

### 13.3 Monitoring

During development watch the average input gate value. If it sits near 0 for every slot the model has almost stopped writing new information. If it sits near 1 everywhere the gate is not filtering anything. Both patterns are worth investigating.

### 13.4 Logging

Log input gate statistics when debugging unexpected LSTM behavior on specific sequences.

### 13.5 Security

There are no special security concerns unique to the input gate.

### 13.6 Cost optimization

The input gate and the candidate layer are half of the LSTM's weights. If you need a cheaper model the GRU covered later in this module merges the forget and input gates into one update gate and uses three weight blocks instead of four.

---

## 14. Summary

### 14.1 Key takeaways

- The input gate decides how much new information to add to the cell state.
- It combines a sigmoid for importance with a tanh for content.
- It works alongside the forget gate to fully update the cell state at every time step.

### 14.2 Important points to remember

- The input gate uses two separate calculations sigmoid and tanh combined together.
- Together with the forget gate it fully determines the cell state update.
- The next lesson covers the output gate deciding what to actually reveal as output.

### 14.3 Quick revision

The input gate decides how much new information to add to the cell state. It combines a sigmoid for how much with a tanh for what and the update is C_t = f_t ⊙ C_(t−1) + i_t ⊙ C̃_t. The next lesson covers the output gate which decides what part of this updated cell state to reveal as the hidden state.

