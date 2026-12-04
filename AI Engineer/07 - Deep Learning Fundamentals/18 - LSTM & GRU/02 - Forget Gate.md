# Forget Gate

*AI Engineer › Deep Learning Fundamentals › LSTM & GRU* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/forget-gate

The previous lesson covered the overall LSTM structure with its hidden state cell state and three gates. The forget gate is the first of those gates. It decides what old information to drop from the cell state at each step.

![A cell state with the forget gate deciding what to discard removing irrelevant old information](../images/forget-gate/1785843723767-432109519.png)

*This is exactly what the forget gate does: it decides what old information the cell state should let go of.*

---

## 1. Introduction

### 1.1 What is it?

The forget gate is a vector f_t of values between 0 and 1 one for each unit of the cell state. It is computed as f_t = σ(W_f · [h_(t-1) x_t] + b_f) and multiplies the old cell state element by element: the kept part is f_t ⊙ c_(t-1). A value of 1 keeps that unit fully and a value of 0 wipes it.

### 1.2 Why does it exist?

The first LSTM in 1997 had no forget gate. Its cell state could only add new content so on long continuous streams it kept growing and the cell saturated. Gers Schmidhuber and Cummins added the forget gate in 2000 (Learning to Forget) so the network can reset parts of its memory when they stop being useful. Every standard LSTM since includes it.

### 1.3 Why should you learn it?

The forget gate controls both what the LSTM remembers and how well gradients flow back through time. Along the cell state path the gradient from c_t to c_(t-1) is exactly f_t. Knowing this explains why forget gate initialisation matters so much and why GRU later in this module builds a similar gate into its update rule.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Clearing out old no-longer-relevant notes from a notebook while keeping the still-important ones intact helps keep that notebook useful and focused. The forget gate performs this same kind of selective clearing on the cell state covered in the previous lesson.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a model to track conversation context needs it to forget details from a topic that has since changed while keeping details still relevant to the ongoing conversation. The forget gate provides exactly this kind of learned selective forgetting.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a forget gate the cell state could only accumulate. Old irrelevant information would pile up and dilute the useful signal and the cell values would drift until the tanh on the output saturated.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Forget gate f_t | A vector of values between 0 and 1 that scales the old cell state element by element |
| Gate value | A single entry of f_t. 1 means keep fully and 0 means forget fully |
| Sigmoid σ | The activation from the earlier activation functions module that squashes any number into the range 0 to 1 |
| Forget bias b_f | The bias inside the forget gate. A positive value makes the gate start near keep |
| Element wise product ⊙ | Multiplying two vectors position by position so each memory unit gets its own keep amount |

### 3.2 Fundamental principles

The forget gate reads the current input x_t and the previous hidden state h_(t-1) multiplies them by its own weights W_f adds the bias b_f and applies a sigmoid. The result f_t has one value per cell state unit. The old cell state is then scaled by it: f_t ⊙ c_(t-1). This happens before the input gate in the next lesson adds new content.

![Looking at the current input and previous hidden state deciding for each piece of cell state how much to keep and multiplying the old cell state by this keep amount](../images/forget-gate/1785769963269-77061569.png)

*This multiply-to-keep-or-discard mechanism is the entire operation performed by the forget gate.*

### 3.3 Important components

- The inputs: x_t and h_(t-1) joined into one vector [h_(t-1) x_t].
- The weights W_f and bias b_f which belong only to the forget gate.
- The sigmoid which turns each score into a keep amount between 0 and 1.
- The old cell state c_(t-1) from the previous lesson which is multiplied by f_t.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Join x_t and h_(t-1) into one vector.
> - Multiply by W_f and add b_f to get one score per cell unit.
> - Apply the sigmoid so every score becomes a value between 0 and 1.
> - Multiply c_(t-1) by these values element by element.
> - Pass the result on so the input gate can add new content to it.

### 4.2 Internal processing

Each unit of the cell state gets its own keep amount so the LSTM can hold one fact for 100 steps in one unit while clearing another unit every few steps. Keep amounts compound over time: a unit with f = 0.9 keeps only about 0.5 percent of its value after 50 steps while f = 0.99 keeps about 60 percent. The same product is the factor the gradient is multiplied by when it flows back along the cell state.

### 4.3 Data flow

x_t and h_(t-1) flow into the forget gate's linear layer and sigmoid. The resulting f_t flows into an element wise multiplication with c_(t-1). The scaled cell state then flows on to the input gate's addition step.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The forget gate uses a sigmoid for its output. A value near 0 means forget this unit almost entirely and a value near 1 means keep it almost entirely. Values in between keep part of it.

![The forget gate using a sigmoid for its output a value near zero meaning forget this almost entirely and a value near one meaning keep this almost entirely](../images/forget-gate/1785769964755-113980160.png)

*This zero-to-one range from the sigmoid covered in an earlier module is exactly what makes the forget gate's decisions smoothly adjustable rather than strictly binary.*

### 5.2 Component interaction

- The forget gate acts on the cell state introduced in the previous lesson as the first step of each memory update.
- The input gate in the next lesson then decides what new content to add to the scaled cell state.
- The output gate later in this module decides how much of the updated cell state to reveal as h_t.
- In GRU later in this module the update gate plays both roles: z_t decides how much to keep and 1 - z_t how much to add.

### 5.3 Scalability considerations

The forget gate is one of the four weight blocks in an LSTM so it holds about a quarter of the layer's parameters: H × (D + H) weights plus the bias for input size D and hidden size H.

### 5.4 Where it fits in production

In production the forget gate runs inside the fused LSTM kernel and you never call it directly. What you control is its bias initialisation and you can inspect its values to understand what the model keeps.

---

## 6. Examples

### 6.1 Beginner example

Use one cell unit with w_x = 2 w_h = -1 and b_f = 0.5. With x_t = 1 and h_(t-1) = 0.5 the score is 2 × 1 - 1 × 0.5 + 0.5 = 2.0 and σ(2.0) = 0.8808. If the old cell value is 0.8 the unit keeps 0.8808 × 0.8 = 0.7046. The code also shows how keep amounts compound over 50 steps.

```python
import math

def sigmoid(z):
    return 1 / (1 + math.exp(-z))

w_x, w_h, b = 2.0, -1.0, 0.5
x_t, h_prev, c_prev = 1.0, 0.5, 0.8

z = w_x * x_t + w_h * h_prev + b
f_t = sigmoid(z)
print(f"z = {z}  f_t = {f_t:.4f}  kept = {f_t * c_prev:.4f}")

for keep in (0.5, 0.9, 0.99):
    print(f"keep {keep} for 50 steps leaves {keep ** 50:.2e} of the memory")
```

```text
z = 2.0  f_t = 0.8808  kept = 0.7046
keep 0.5 for 50 steps leaves 8.88e-16 of the memory
keep 0.9 for 50 steps leaves 5.15e-03 of the memory
keep 0.99 for 50 steps leaves 6.05e-01 of the memory
```

### 6.2 Intermediate example

Read the forget gate values out of a real nn.LSTM by running its own weights step by step. Then change the forget bias to 1 and see the gate open up. PyTorch stores the gate blocks in the order input forget candidate output so the forget gate is rows H to 2H.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
H = 8
lstm = nn.LSTM(input_size=4, hidden_size=H, batch_first=True)

def forget_values(layer, x):
    W_ih, W_hh = layer.weight_ih_l0, layer.weight_hh_l0
    b = layer.bias_ih_l0 + layer.bias_hh_l0
    h = torch.zeros(H)
    c = torch.zeros(H)
    means = []
    for t in range(x.size(1)):
        gates = W_ih @ x[0, t] + W_hh @ h + b
        i, f, g, o = gates.chunk(4)
        i, f, g, o = torch.sigmoid(i), torch.sigmoid(f), torch.tanh(g), torch.sigmoid(o)
        c = f * c + i * g
        h = o * torch.tanh(c)
        means.append(round(f.mean().item(), 3))
    return means

x = torch.randn(1, 5, 4)
with torch.no_grad():
    print("default bias  :", forget_values(lstm, x))
    lstm.bias_ih_l0[H:2 * H].fill_(1.0)
    lstm.bias_hh_l0[H:2 * H].zero_()
    print("forget bias 1 :", forget_values(lstm, x))
```

```text
default bias  : [0.512, 0.469, 0.464, 0.505, 0.448]
forget bias 1 : [0.752, 0.724, 0.715, 0.721, 0.7]
```

With PyTorch's default random bias the gate starts around 0.5 so the cell keeps only half its memory each step. Setting the forget bias to 1 (recommended by Gers and others in 2000 and by Jozefowicz Zaremba and Sutskever in 2015) starts it near 0.73 so memories last much longer early in training. Keras does this by default with unit_forget_bias=True.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Karpathy Johnson and Fei-Fei (2015) studied the gates of character level LSTMs trained on text and source code. They found many forget gate units that stayed close to 1 for long stretches which let cells track things like whether the model was inside a quote or how far into a line it was.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of the forget gate on its own in PyTorch. A linear layer and a sigmoid produce f_t and it is applied to an old cell state.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
input_size, hidden_size = 4, 8
forget_gate = nn.Linear(input_size + hidden_size, hidden_size)

current_input = torch.rand(1, input_size)
previous_hidden = torch.rand(1, hidden_size)
previous_cell = torch.linspace(-1.0, 1.0, hidden_size).unsqueeze(0)
combined = torch.cat([current_input, previous_hidden], dim=1)

forget_values = torch.sigmoid(forget_gate(combined))
kept_cell = forget_values * previous_cell

print("Forget gate values (0 to 1):", forget_values.detach().numpy().round(3))
print("Old cell state:             ", previous_cell.numpy().round(3))
print("Cell state after forgetting:", kept_cell.detach().numpy().round(3))
print("All values between 0 and 1:", bool(((forget_values > 0) & (forget_values < 1)).all()))
```

```text
Forget gate values (0 to 1): [[0.582 0.539 0.371 0.423 0.484 0.612 0.539 0.468]]
Old cell state:              [[-1.    -0.714 -0.429 -0.143  0.143  0.429  0.714  1.   ]]
Cell state after forgetting: [[-0.582 -0.385 -0.159 -0.06   0.069  0.262  0.385  0.468]]
All values between 0 and 1: True
```

### 7.2 Code explanation

- combined joins x_t and h_(t-1) which is the [h_(t-1) x_t] input of the forget gate formula.
- forget_gate is W_f and b_f in one nn.Linear layer and torch.sigmoid turns its scores into keep amounts.
- forget_values * previous_cell is the element wise product f_t ⊙ c_(t-1). Each unit shrinks by its own amount.
- Inside nn.LSTM the same computation happens as one quarter of the fused gate matrix as shown in section 6.2.

### 7.3 Best coding practices

- Use nn.LSTM for real models and read gate values with a manual pass like section 6.2 only when analysing.
- Initialise the forget bias to 1 or higher when your task needs long memory.
- When you change bias_ih_l0 remember PyTorch also has bias_hh_l0 and the two are added.
- Check gate values on a few real sequences before and after training to see whether memory is being used.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch: nn.LSTM and nn.LSTMCell. The forget gate is the second quarter of weight_ih_l0 weight_hh_l0 and the biases.
- Keras: keras.layers.LSTM with unit_forget_bias=True by default.
- Matplotlib or seaborn heatmaps for plotting forget gate values over time.

### 8.2 Frameworks

Framework LSTMs include the forget gate automatically and do not expose its values. To read them you recompute the gates from the layer's weights or write a small LSTMCell loop.

### 8.3 Tools

Heatmaps of f_t over time steps (rows) and units (columns) are the standard way to see what an LSTM keeps. Long bright stripes show units holding information and dark columns show units that reset often.

### 8.4 When to use each

There is no choice to make about including the forget gate since every standard LSTM has it. The real choice is the forget bias: use 1 by default and try larger values like 2 or 3 for very long dependencies.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Lets the network learn when to drop old information and reset parts of memory.
- Gives a gradient path through the cell state with factor f_t which can stay close to 1.
- Works per unit so different memories can last for different lengths of time.

### 9.2 Drawbacks

- Adds about a quarter of the LSTM's parameters and compute.
- Keep amounts compound so even f = 0.9 loses most memory over 50 steps unless training pushes it closer to 1.
- Its values are only a rough guide to what the model has learned because the input and output gates also matter.

### 9.3 Trade-offs

A forget gate that stays near 1 keeps memory and gradients for a long time but makes it hard to clear stale information. A gate near 0 clears memory quickly but loses long range information. Training learns the balance per unit and the bias initialisation sets the starting point.

### 9.4 Common mistakes

- Thinking the forget gate makes a yes or no decision when it outputs a smooth amount per unit.
- Thinking a value of 1 means forget. In this standard formulation 1 means keep.
- Leaving the forget bias near 0 in a hand written LSTM so memory halves at every step at the start of training.
- Studying the forget gate alone and ignoring how the input and output gates work with it.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice uses the framework's LSTM with a positive forget bias initialisation (Keras default) and reads gate values only for analysis and debugging.

### 10.2 Optimization techniques

For tasks with very long dependencies try forget bias values of 1 2 and 3 and compare validation results. A larger bias helps the cell hold information early in training.

### 10.3 Performance recommendations

If an LSTM still forgets too quickly check its mean forget gate value. If it stays well below 0.9 on inputs where memory should be kept raise the forget bias or train longer.

---

## 11. Real Company Usage

### 11.1 Research history

Gers Schmidhuber and Cummins introduced the forget gate in their 2000 paper Learning to Forget: Continual Prediction with LSTM. The 1997 LSTM by Hochreiter and Schmidhuber did not have it.

### 11.2 Google (Keras)

Keras which Google maintains initialises the forget gate bias to 1 by default through unit_forget_bias=True citing Jozefowicz Zaremba and Sutskever's 2015 study An Empirical Exploration of Recurrent Network Architectures.

### 11.3 Stanford research

Karpathy Johnson and Fei-Fei's 2015 paper Visualizing and Understanding Recurrent Networks analysed LSTM gate activations and showed forget gates that stay open for long stretches to track long range structure.

### 11.4 Production architecture

In every production LSTM the forget gate runs inside the fused LSTM kernel. Teams set its bias at initialisation and inspect it only when analysing model behaviour.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train an LSTM on a task where memory must be kept and then reset and plot the forget gate to see the resets.

### 12.2 Step-by-step implementation

1. Create sequences of digits with a special reset token. The label at each step is the count of 1s since the last reset token.
2. Train an nn.LSTM with hidden size 16 and a per step linear head.
3. Recompute the forget gate values for a test sequence with a manual pass as in section 6.2.
4. Plot f_t as a heatmap and mark the reset tokens.
5. Retrain with forget bias 0 and 3 and compare training speed and the heatmaps.

### 12.3 Production-ready approach

In production use the built in LSTM set a positive forget bias at initialisation and keep a small analysis script that reads gate values for debugging.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is setting the forget bias by indexing the wrong slice of the bias vector. In PyTorch the forget gate is rows H to 2H (order input forget candidate output) while other libraries use other orders.

### 13.2 Debugging techniques

If an LSTM seems to forget important information recompute f_t on that input. Values far below 1 at the point where memory should be kept confirm the gate is the cause.

### 13.3 Monitoring

During development log the mean forget gate value on a fixed probe batch every few epochs to see whether the model learns to keep or to reset memory.

### 13.4 Logging

Log the forget bias initialisation with every run since it changes how quickly the model learns long dependencies.

### 13.5 Security

There are no security concerns unique to the forget gate.

### 13.6 Cost optimization

Setting a sensible forget bias is free and often shortens training on long sequence tasks.

---

## 14. Summary

### 14.1 Key takeaways

- The forget gate f_t = σ(W_f · [h_(t-1) x_t] + b_f) gives a keep amount between 0 and 1 for each cell unit.
- It scales the old cell state: f_t ⊙ c_(t-1).
- Keep amounts compound over steps and f_t is also the gradient factor along the cell state path.
- A forget bias of 1 or more at initialisation helps the LSTM remember early in training.

### 14.2 Important points to remember

- 1 means keep and 0 means forget in the standard formulation.
- The forget gate was added to LSTM in 2000 and is part of every standard LSTM now.
- The next lesson covers the input gate which decides what new information to add to the cell state.

### 14.3 Quick revision

The forget gate is a sigmoid layer that gives each cell unit a keep amount between 0 and 1 and scales the old cell state by it. Its values compound over time and set how far memory and gradients can travel. The next lesson covers the input gate which decides what new information should be added to the cell state.

