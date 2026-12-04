# Output Gate

*AI Engineer › Deep Learning Fundamentals › LSTM & GRU* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/output-gate

The previous lesson covered the input gate which writes relevant new information into the cell state. The output gate is the last of the three LSTM gates. It decides what part of that updated memory to reveal as output at this time step.

![A cell state with the output gate deciding what to reveal becoming the new hidden state](../images/output-gate/1785843727031-868466959.png)

*This is exactly what the output gate does: it decides what part of the cell state becomes the visible hidden state.*

---

## 1. Introduction

### 1.1 What is it?

The output gate is the part of an LSTM cell that decides what part of the updated cell state becomes the new hidden state. The hidden state is what the cell shows to the outside world at this step. It goes to the next layer and to the gates of the next time step. Like the other gates the output gate is a vector of values between 0 and 1 with one value per memory slot.

In symbols the output gate is o_t = σ(W_o · [h_(t−1), x_t] + b_o) and the new hidden state is h_t = o_t ⊙ tanh(C_t). Here C_t is the cell state after the forget and input gates have updated it and ⊙ means multiplying two vectors slot by slot. Because tanh keeps values between −1 and 1 and o_t lies between 0 and 1 every value of h_t also lies between −1 and 1.

### 1.2 Why does it exist?

The cell state may hold things that matter later but not right now. For example a model reading a sentence may remember that the subject is plural so it can pick the right verb many words later. Showing that fact at every step would only confuse the next layer. The output gate lets the cell keep the fact in memory while revealing it only when it is useful.

### 1.3 Why should you learn it?

The output gate completes the set of three gates in the LSTM architecture from the first lesson of this module. Once you know it you can trace the full path from input to output in one LSTM step. It also explains why an LSTM returns two things. The hidden state is the filtered view and the cell state is the full private memory.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A doctor knows your full medical history. When you come in with a sprained ankle she talks about the ankle and does not recite your childhood fever records. She has not forgotten them. She simply does not mention them today. The output gate does the same thing. It decides what to say from memory without erasing anything from memory.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A logistics company forecasts daily parcel volume for a city hub with an LSTM. The cell state can carry slow signals such as the approaching Diwali season for weeks. On an ordinary Tuesday the model's forecast should depend mostly on recent days. The output gate lets the seasonal signal stay in memory while revealing it strongly only when it starts to matter for the next prediction.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without an output gate the hidden state would always be tanh(C_t). Every slot of memory would reach the next layer and the next time step at every step. The network could not hold something quietly for later and would have to choose between remembering it and hiding it.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Output gate (o_t) | Sigmoid output between 0 and 1 for each slot that decides how much of the memory to reveal |
| Cell state (C_t) | The LSTM's private long term memory after the forget and input gates have updated it |
| Hidden state (h_t) | The visible output of the cell at each time step computed as o_t ⊙ tanh(C_t) |
| tanh(C_t) | The cell state squashed into the range −1 to 1 before it is filtered |

### 3.2 Fundamental principles

The cell state holds everything the network remembers but not all of it is relevant to show right now. The output gate filters what actually becomes the output. Filtering does not change the cell state. Whatever the gate hides stays in memory and can be revealed at a later step.

![The cell state holding everything the network remembers not all of it being relevant to show right now and the output gate filtering what actually becomes the output](../images/output-gate/1785770132036-902600693.png)

*This exact distinction between total memory and relevant output is what the output gate resolves at every single time step.*

### 3.3 Important components

- The sigmoid layer reads the current input and previous hidden state and decides which parts of memory are relevant right now.
- The tanh applied to the updated cell state squashes it into the range −1 to 1. This tanh has no weights of its own.
- The product of these two parts is the new hidden state which goes to the next time step and to any layer above.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Join the current input and the previous hidden state into one vector just like the other gates do.
> - Pass this vector through a learned linear layer and a sigmoid to get o_t.
> - Apply tanh to the cell state C_t that the forget and input gates have just updated.
> - Multiply o_t by tanh(C_t) slot by slot to produce the new hidden state h_t.

### 4.2 Internal processing

Internally o_t is computed in the same large matrix multiplication as the other gates. PyTorch stores it as the fourth block of weight_ih_l0 and weight_hh_l0. Only after the cell state has been updated is o_t applied to tanh(C_t). So the output gate is the last calculation in an LSTM step.

### 4.3 Data flow

The updated cell state and the output gate's values flow together into a multiplication step. The result is the new hidden state. It flows to the next time step and to any output layer. The cell state itself flows to the next time step unchanged by the output gate.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A sigmoid decides which parts of memory are relevant right now and a tanh squashes the cell state into a bounded range. Multiplying these together produces the new hidden state.

![A sigmoid deciding which parts of memory are relevant right now a tanh squashing the cell state into a bounded range and multiplying these together to produce the new hidden state](../images/output-gate/1785770133383-391120095.png)

*This combination of relevance filtering and value squashing is exactly how the output gate produces a clean useful hidden state at every time step.*

### 5.2 Component interaction

- The output gate completes the trio of gates alongside the forget and input gates from the previous two lessons.
- It acts on the cell state only after the forget and input gates have finished updating it.
- The next lesson looks at the cell state itself which is the memory pathway that all three gates work together to manage.

### 5.3 Scalability considerations

The output gate is one of the four equal sized blocks in an LSTM. For input size n and hidden size m it has m × (n + m) weights plus biases so it holds a quarter of the layer's parameters. The tanh on the cell state adds no parameters.

### 5.4 Where it fits in production

In production the output gate sits inside nn.LSTM in PyTorch and keras.layers.LSTM in Keras. These layers return the full sequence of hidden states plus the final hidden and cell states. In PyTorch that is output and the pair (h_n, c_n).

---

## 6. Examples

### 6.1 Beginner example

This continues the worked example from the input gate lesson. The cell state after the update was 2.3255. The input is 1.0 and the previous hidden state is 0.5. The output gate weights are made up for the example.

```python
import math

def sigmoid(z):
    return 1 / (1 + math.exp(-z))

x_t = 1.0
h_prev = 0.5
c_t = 2.3255

w_ox, w_oh, b_o = 0.5, 0.6, -0.3

o_t = sigmoid(w_ox * x_t + w_oh * h_prev + b_o)
squashed = math.tanh(c_t)
h_t = o_t * squashed

print(f"output gate o_t   = {o_t:.4f}")
print(f"tanh(C_t)         = {squashed:.4f}")
print(f"new hidden h_t    = {h_t:.4f}")
```

```text
output gate o_t   = 0.6225
tanh(C_t)         = 0.9811
new hidden h_t    = 0.6107
```

The gate input is 0.5 + 0.3 − 0.3 = 0.5 and σ(0.5) is about 0.62. The cell state of 2.33 is large but tanh squashes it to 0.98. The output gate then lets about 62 percent through so the hidden state is 0.61 while the cell state keeps its full 2.33 for the next step.

### 6.2 Intermediate example

nn.LSTM returns the final cell state c_n and the final hidden state h_n. You can recompute the output gate for the last step from the layer's own weights and check that h_n really equals o ⊙ tanh(c_n).

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
lstm = nn.LSTM(input_size=3, hidden_size=4, batch_first=True)
x = torch.randn(1, 5, 3)

with torch.no_grad():
    out, (h_n, c_n) = lstm(x)
    h_before_last = out[:, -2]
    gates = x[:, -1] @ lstm.weight_ih_l0.T + h_before_last @ lstm.weight_hh_l0.T + lstm.bias_ih_l0 + lstm.bias_hh_l0
    o = torch.sigmoid(gates.chunk(4, dim=1)[3])

print("cell state c_n :", [round(v, 3) for v in c_n[0, 0].tolist()])
print("output gate o  :", [round(v, 3) for v in o[0].tolist()])
print("hidden h_n     :", [round(v, 3) for v in h_n[0, 0].tolist()])
print("h_n == o * tanh(c_n):", torch.allclose(h_n[0], o * torch.tanh(c_n[0]), atol=1e-6))
```

```text
cell state c_n : [-0.035, 0.099, 0.183, 0.398]
output gate o  : [0.612, 0.505, 0.551, 0.509]
hidden h_n     : [-0.021, 0.05, 0.1, 0.192]
h_n == o * tanh(c_n): True
```

The output gate is the fourth chunk because PyTorch orders the blocks as input then forget then candidate then output. Each hidden value is smaller than its cell value because the output gate scales it down. In a trained model some slots show output gate values near 0 at most steps which means that memory is being held quietly for later.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In language modelling a classic analysis by Karpathy and colleagues in 2015 found individual LSTM cells that track things such as whether the text is inside quotes or how far into a line it is. A slot like that can sit in the cell state for many characters while the output gate decides how strongly it affects each next character prediction.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of the output gate calculation with PyTorch. The cell state is deliberately given large values to show how tanh and the gate keep the hidden state small.

```python
import torch
import torch.nn as nn

torch.manual_seed(42)
input_size, hidden_size = 4, 8
output_gate = nn.Linear(input_size + hidden_size, hidden_size)

current_input = torch.rand(1, input_size)
previous_hidden = torch.rand(1, hidden_size)
updated_cell_state = torch.randn(1, hidden_size) * 3
combined = torch.cat([current_input, previous_hidden], dim=1)

output_values = torch.sigmoid(output_gate(combined))
new_hidden_state = output_values * torch.tanh(updated_cell_state)

print("Cell state range:", round(updated_cell_state.min().item(), 3), "to", round(updated_cell_state.max().item(), 3))
print("Output gate range:", round(output_values.min().item(), 3), "to", round(output_values.max().item(), 3))
print("Hidden state range:", round(new_hidden_state.min().item(), 3), "to", round(new_hidden_state.max().item(), 3))
```

```text
Cell state range: -1.967 to 4.794
Output gate range: 0.472 to 0.659
Hidden state range: -0.616 to 0.531
```

### 7.2 Code explanation

- output_values comes from a sigmoid so each value lies between 0 and 1 and decides how much of each memory slot is revealed.
- torch.tanh(updated_cell_state) squashes memory values as large as 4.8 into the range −1 to 1.
- Multiplying the two gives new_hidden_state which always stays between −1 and 1 however large the cell state grows.

### 7.3 Best coding practices

- Use a framework's built-in LSTM implementation that handles the output gate internally rather than implementing it manually for production.
- Study how the output gate uses the already-updated cell state from the forget and input gates covered in the previous two lessons.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch nn.LSTM and Keras keras.layers.LSTM compute the output gate internally inside their standard LSTM layers.
- Matplotlib or seaborn for plotting output gate activations as a heatmap of time steps against memory slots.

### 8.2 Frameworks

Every major deep learning framework's LSTM implementation includes the output gate as a standard built-in component.

### 8.3 Tools

Built-in LSTM layers return hidden and cell states but not gate values. To study the output gate recompute it from the layer weights as in example 6.2 or write a small custom cell that returns its gates.

### 8.4 When to use each

The output gate is used automatically whenever an LSTM layer is used; there is no separate choice to make about including it.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Allows the network to reveal only the currently relevant parts of its memory.
- Lets the cell keep information quietly for later without exposing it at every step.
- Keeps the hidden state bounded between −1 and 1 which helps the layers above train stably.

### 9.2 Drawbacks

- Adds extra parameters and computation similar to the other two gates.
- Its learned behavior is not always easy to interpret directly even though it can be visualized.

### 9.3 Trade-offs

The output gate adds a quarter of the LSTM's weights in exchange for learned control over what is revealed at each step. That separation between what the cell knows and what it shows is something a plain RNN cannot do.

### 9.4 Common mistakes

- Thinking the output gate changes the cell state. It only filters what is revealed and the cell state passes to the next step unchanged by it.
- Applying the output gate to the old cell state C_(t−1) instead of the updated C_t.
- Using the cell state c_n where the hidden state h_n is expected such as when feeding a classifier.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice relies on a framework's built-in LSTM implementation that correctly implements the output gate internally.

### 10.2 Optimization techniques

When you study what an LSTM reveals at each step compare the output gate values with tanh(C_t). A slot with large memory but a small output gate is information the model is holding for later.

### 10.3 Performance recommendations

Use the built-in layer for training so the GPU can run its fused kernel. Recomputing gates in Python is fine for analysis on a few sequences but far too slow for training.

---

## 11. Real Company Usage

### 11.1 Google

Google Neural Machine Translation launched in 2016 used deep stacks of LSTM layers in its encoder and decoder as described in the GNMT paper by Wu and colleagues. Every cell in those stacks had its own output gate that decided what part of memory to pass on as the hidden state.

### 11.2 OpenAI

OpenAI Five the Dota 2 agent from 2018 and 2019 used a large single layer LSTM as the core of its policy network. The output gate in that LSTM decided what part of memory to pass on as the hidden state as the game moved from one observation to the next.

### 11.3 Meta

In 2017 Facebook announced that its translation system had moved fully to neural machine translation built on LSTM sequence to sequence models with attention. Each of those LSTM cells relied on its output gate at every word.

### 11.4 Uber

Uber engineers wrote publicly in 2017 about forecasting extreme demand events such as holidays with LSTM networks. In that kind of time series model the output gate decided what part of memory to pass on as the hidden state for every new data point.

### 11.5 Amazon

Amazon's DeepAR forecasting model which is offered as a built-in algorithm in SageMaker is an autoregressive recurrent network built from LSTM cells. The output gate inside those cells decided what part of memory to pass on as the hidden state for each step of the series.

### 11.6 Microsoft

Microsoft's 2016 conversational speech recognition system which matched professional transcribers on the Switchboard benchmark used LSTM based acoustic and language models. Their output gate worked the same way as the one in this lesson.

### 11.7 Production architecture

Since about 2018 many of these products have moved to Transformers. LSTMs still run in small on-device and streaming models. In every such deployment the output gate runs automatically as the last step of each LSTM cell.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train an LSTM on a sequence task and extract output gate values to visualize what information the model reveals at each step.

### 12.2 Step-by-step implementation

1. Train an LSTM on a sequence classification or prediction task.
2. Recompute output gate activations at each time step for a test sequence from the layer weights as in example 6.2.
3. Plot these values next to tanh(C_t) to see where the model reveals more or less of its memory.
4. Discuss how these patterns relate to the actual content of the sequence.

### 12.3 Production-ready approach

A production-ready approach relies on a framework's built-in LSTM implementation using visualization tools to interpret output gate behavior when needed.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

In hand written cells a common bug is reading the wrong chunk of the weight matrix for the output gate. In PyTorch it is the last of the four chunks. Another bug is forgetting the tanh on the cell state which lets the hidden state grow without limit.

### 13.2 Debugging techniques

If an LSTM's predictions ignore information you know is in the cell state compare tanh(C_t) with the output gate values at those steps. A gate stuck near 0 for those slots explains why the information never reaches the output.

### 13.3 Monitoring

During development track the average output gate value per layer. Values stuck near 0 or near 1 for every slot suggest the gate is not doing useful filtering.

### 13.4 Logging

Log output gate statistics when debugging unexpected LSTM behavior on specific sequences.

### 13.5 Security

There are no special security concerns unique to the output gate.

### 13.6 Cost optimization

The output gate holds a quarter of the LSTM's weights. The GRU covered later in this module has no separate output gate and exposes its memory directly which is one reason it is a little cheaper.

---

## 14. Summary

### 14.1 Key takeaways

- The output gate decides what part of the updated cell state becomes the new hidden state.
- It combines a sigmoid for relevance with a tanh applied to the cell state.
- It completes the set of three gates alongside forget and input that define LSTM.

### 14.2 Important points to remember

- The output gate acts on the cell state after the forget and input gates have updated it.
- It produces the hidden state h_t = o_t ⊙ tanh(C_t) which is the cell's output at each time step.
- The next lesson covers the cell state which is the memory pathway that all three gates work together to protect.

### 14.3 Quick revision

The output gate decides what part of the updated cell state becomes the new hidden state with h_t = o_t ⊙ tanh(C_t). It filters what is shown without erasing anything from memory. The next lesson covers the cell state itself which is the protected memory pathway that all three gates work together to manage.

