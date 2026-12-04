# Reset Gate

*AI Engineer › Deep Learning Fundamentals › LSTM & GRU* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/reset-gate

The previous lesson covered the update gate which sets the balance between the old state and new content. The reset gate is the GRU's second gate and the last topic of this module. It decides how much of the old state is used when the new candidate content is created.

![A past state with the reset gate deciding how much to forget when computing the new candidate state](../images/reset-gate/1785843733337-630537626.png)

*This is exactly what the reset gate does: it decides how much past information to ignore when forming a new candidate state.*

---

## 1. Introduction

### 1.1 What is it?

The reset gate r_t is the part of a GRU that decides for each slot how much of the previous hidden state is allowed into the calculation of the candidate h̃_t. It is a sigmoid vector with values between 0 and 1. A value near 1 lets the old state shape the candidate fully. A value near 0 makes the candidate depend almost only on the current input.

In symbols r_t = σ(W_r · [h_(t−1), x_t] + b_r) and h̃_t = tanh(W_h · [r_t ⊙ h_(t−1), x_t] + b_h). The update gate from the previous lesson then blends as h_t = (1 − z_t) ⊙ h_(t−1) + z_t ⊙ h̃_t. Notice that the reset gate only touches the candidate. The h_(t−1) in the final blend is not reset.

### 1.2 Why does it exist?

Sometimes the old state is the wrong context for building something new. Cho and colleagues who introduced the GRU in 2014 described the reset gate as a way for a unit to drop information that is found to be irrelevant and start again from the current input. The update gate still decides separately how much of the result replaces the old state.

### 1.3 Why should you learn it?

The reset gate completes the GRU. With it you can read the full GRU equations and see how two gates cover the jobs of the LSTM's three. It also shows a useful design idea. One gate controls what context is used to compute something new and another gate controls how much of that new thing is kept.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> When a new project starts in an office a manager sometimes asks the team to set aside the old plan while they brainstorm. The old plan is not thrown away. It is only kept out of the room while the new ideas are formed. Later the team decides how much of the new idea to adopt. The reset gate is the set aside step and the update gate is the adopt step.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A support chatbot model reads a long conversation where the customer suddenly moves from a delivery question to a refund question. The context about delivery should not shape how the model reads the refund request. A reset gate near 0 at that turn lets the GRU build its new candidate mostly from the new message.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without the reset gate the candidate content would always be computed from the full previous state. Every new proposal would be anchored to old context even when that context no longer applies.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Reset gate (r_t) | Sigmoid vector that decides how much of the previous state goes into the candidate |
| Candidate content (h̃_t) | The proposed new state computed with a tanh from the current input and the reset scaled old state |
| Reset after | The variant used by PyTorch and cuDNN where r_t multiplies the result of the hidden state matrix multiply instead of h_(t−1) itself |

### 3.2 Fundamental principles

The reset gate reads the current input and the previous hidden state and decides how much of the old state to use when creating new content. A value near 0 makes the candidate ignore the old state for that slot. Cho and colleagues observed that units which capture short term patterns tend to have reset gates that are often active while units that capture long term patterns rely more on the update gate.

![Looking at current input and previous hidden state deciding how much of the old state to use when creating new content and a value near zero effectively ignoring the old state](../images/reset-gate/1785770470967-847402976.png)

*This filtering of past influence specifically during content generation is the entire mechanism behind the reset gate.*

### 3.3 Important components

- The sigmoid output gives a value between 0 and 1 for each slot.
- The previous hidden state is scaled by this value before it enters the candidate calculation.
- A tanh then produces the candidate content between −1 and 1.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Join the current input and the previous hidden state into one vector.
> - Pass it through a learned linear layer and a sigmoid to get r_t.
> - Multiply the previous hidden state by r_t slot by slot.
> - Join this scaled state with the current input and pass it through a linear layer and a tanh to get h̃_t.
> - Hand h̃_t to the update gate which blends it with the unscaled previous state.

### 4.2 Internal processing

Internally the original 2014 GRU applies r_t to h_(t−1) before the matrix multiply. PyTorch nn.GRU and cuDNN apply it after as tanh(W_in x_t + b_in + r_t ⊙ (W_hn h_(t−1) + b_hn)). This reset after form lets the hidden state matrix multiply for all three gates run as one operation which is faster on GPUs. Keras exposes the choice through reset_after which defaults to True.

### 4.3 Data flow

The previous hidden state scaled by the reset gate flows into the candidate calculation with the current input. The update gate then blends that candidate with the original previous state.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The reset gate shapes the candidate content itself while the update gate covered in the previous lesson blends old state with that candidate. Together they fully define how GRU updates.

![The reset gate shaping the candidate content itself the update gate blending old state with that candidate and together they fully defining how GRU updates](../images/reset-gate/1785770472336-738075182.png)

*This complete picture of both gates working together is exactly how GRU achieves its simplified but effective design contrasting with LSTM's three gates covered earlier in this module.*

### 5.2 Component interaction

- The reset gate works with the update gate from the previous lesson to define the GRU's update.
- It uses the same sigmoid and tanh activations as the LSTM gates in this module.
- This closes the LSTM and GRU module before the attention mechanism module that comes next.

### 5.3 Scalability considerations

The reset gate is one of the GRU's three weight blocks with m × (n + m) weights plus biases for input size n and hidden size m. That is a third of the layer's parameters.

### 5.4 Where it fits in production

In production the reset gate runs inside nn.GRU and nn.GRUCell in PyTorch and keras.layers.GRU in Keras. In PyTorch's stored weights it is the first of the three blocks.

---

## 6. Examples

### 6.1 Beginner example

Take one slot with previous state 0.8 and current input 1.0. The weights are made up for the example. The code also shows what the candidate would be if the reset gate were fully open or fully closed.

```python
import math

def sigmoid(v):
    return 1 / (1 + math.exp(-v))

x_t = 1.0
h_prev = 0.8

w_rx, w_rh, b_r = -1.0, 0.5, 0.0
w_hx, w_hh, b_h = -0.6, 0.5, 0.1

r_t = sigmoid(w_rx * x_t + w_rh * h_prev + b_r)
print(f"reset gate r_t = {r_t:.4f}")

for r in [r_t, 1.0, 0.0]:
    candidate = math.tanh(w_hx * x_t + w_hh * (r * h_prev) + b_h)
    print(f"r = {r:.4f}: candidate = {candidate:+.4f}")
```

```text
reset gate r_t = 0.3543
r = 0.3543: candidate = -0.3437
r = 1.0000: candidate = -0.0997
r = 0.0000: candidate = -0.4621
```

The gate input is −1.0 + 0.4 = −0.6 and σ(−0.6) is about 0.354. So only about a third of the old state reaches the candidate. With the gate fully open the old positive state pulls the candidate up to about −0.10. With the gate closed the candidate is tanh(−0.5) ≈ −0.46 which comes from the input alone.

### 6.2 Intermediate example

With the reset gate closed the candidate should not depend on the old state at all. The example below uses the candidate weights of a real nn.GRUCell and two very different memories to check this.

```python
import torch
import torch.nn as nn

torch.manual_seed(3)
cell = nn.GRUCell(input_size=2, hidden_size=3)
W_in = cell.weight_ih.chunk(3)[2]
W_hn = cell.weight_hh.chunk(3)[2]
b_in = cell.bias_ih.chunk(3)[2]
b_hn = cell.bias_hh.chunk(3)[2]

x_t = torch.tensor([[0.5, -1.0]])
memories = {"memory A": torch.tensor([[0.9, -0.7, 0.4]]), "memory B": torch.tensor([[-0.8, 0.6, -0.5]])}

with torch.no_grad():
    for r_value in [1.0, 0.0]:
        r = torch.full((1, 3), r_value)
        for name, h in memories.items():
            n = torch.tanh(x_t @ W_in.T + b_in + r * (h @ W_hn.T + b_hn))
            print(f"r = {r_value}, {name}: candidate = {[round(v, 3) for v in n[0].tolist()]}")
```

```text
r = 1.0, memory A: candidate = [0.239, -0.328, -0.292]
r = 1.0, memory B: candidate = [0.001, -0.16, -0.737]
r = 0.0, memory A: candidate = [-0.311, -0.284, -0.193]
r = 0.0, memory B: candidate = [-0.311, -0.284, -0.193]
```

With r = 1 the two memories give different candidates. With r = 0 both give exactly the same candidate because the old state has been shut out. This uses PyTorch's reset after form where r multiplies W_hn h + b_hn.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In a speech or text model the reset gate in some slots can drop sharply at a boundary such as the start of a new word or sentence so that the next candidate is built from fresh input. Whether a given trained model does this is something to measure rather than assume.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of the reset gate calculation with PyTorch. It follows the original 2014 form where the old state is scaled before the candidate layer.

```python
import torch
import torch.nn as nn

torch.manual_seed(5)
input_size, hidden_size = 4, 8
reset_gate = nn.Linear(input_size + hidden_size, hidden_size)
candidate_layer = nn.Linear(input_size + hidden_size, hidden_size)

current_input = torch.rand(1, input_size)
previous_hidden = torch.rand(1, hidden_size)
combined = torch.cat([current_input, previous_hidden], dim=1)

reset_values = torch.sigmoid(reset_gate(combined))
scaled_hidden = reset_values * previous_hidden
candidate_input = torch.cat([current_input, scaled_hidden], dim=1)
candidate_content = torch.tanh(candidate_layer(candidate_input))

print("Reset gate     :", [round(v, 2) for v in reset_values[0].tolist()])
print("Previous hidden:", [round(v, 2) for v in previous_hidden[0].tolist()])
print("Scaled hidden  :", [round(v, 2) for v in scaled_hidden[0].tolist()])
print("Candidate      :", [round(v, 2) for v in candidate_content[0].tolist()])
```

```text
Reset gate     : [0.55, 0.57, 0.55, 0.71, 0.64, 0.46, 0.57, 0.35]
Previous hidden: [0.0, 0.62, 0.16, 0.96, 0.9, 0.17, 0.13, 0.54]
Scaled hidden  : [0.0, 0.35, 0.09, 0.68, 0.58, 0.08, 0.07, 0.19]
Candidate      : [-0.31, -0.1, -0.4, -0.26, -0.02, 0.39, -0.47, 0.23]
```

### 7.2 Code explanation

- reset_values is r_t and controls how much of previous_hidden reaches the candidate.
- scaled_hidden is r_t ⊙ h_(t−1). Slot 7 keeps only 35 percent of its old value so 0.54 becomes 0.19.
- candidate_content is h̃_t which the update gate will blend with the unscaled previous_hidden.

### 7.3 Best coding practices

- Use the built-in GRU layer for training and recompute gates only for analysis.
- When comparing a hand written GRU with nn.GRU use the reset after form or the numbers will not match.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch nn.GRU and nn.GRUCell and Keras keras.layers.GRU compute the reset gate internally.
- Matplotlib or seaborn for plotting reset gate values as a heatmap of time steps against slots.

### 8.2 Frameworks

PyTorch and cuDNN use the reset after form. Keras supports both forms through reset_after and needs reset_after=True to use the fast cuDNN kernel. Weights trained with one form cannot be loaded into the other without retraining.

### 8.3 Tools

Built-in GRU layers do not return gate values. Use nn.GRUCell in your own loop or recompute the gates from the weights to study them.

### 8.4 When to use each

The reset gate is used automatically whenever a GRU layer is used; there is no separate choice to make about including it.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Lets the network build a fresh candidate without irrelevant old context.
- Works with the update gate so that what context to use and how much to keep are separate decisions.

### 9.2 Drawbacks

- Adds a full weight block which is a third of the GRU's parameters.
- Gate values are not always easy to interpret even when you can plot them.

### 9.3 Trade-offs

The reset gate costs one weight block in exchange for control over what context shapes new content. Together with the update gate it gives the GRU most of the LSTM's power with fewer parameters.

### 9.4 Common mistakes

- Confusing the reset gate with the update gate. The reset gate shapes the candidate and the update gate decides how much of it to keep.
- Applying the reset gate to the h_(t−1) in the final blend. Only the candidate uses the reset state.
- Comparing a before matmul GRU with nn.GRU and expecting identical numbers.

---

## 10. Best Practices

### 10.1 Industry standards

Rely on the framework's GRU layer. If you export a model between frameworks check that both use the same reset gate form.

### 10.2 Optimization techniques

To study a trained model look at reset gate values around boundaries in your data such as new sentences or new sessions. Slots that drop there are the ones that start fresh.

### 10.3 Performance recommendations

Keep the reset after form for GPU training since it allows the fused kernel. The difference in accuracy between the two forms is usually small.

---

## 11. Real Company Usage

### 11.1 Google

Google's Tacotron text to speech model from 2017 used GRU layers in its attention and decoder networks and a bidirectional GRU inside its CBHG modules. WaveRNN from DeepMind in 2018 generated audio with a single GRU style layer small enough to run in real time on a mobile CPU. Every GRU layer in these systems uses a reset gate to decide what part of its old state shapes each new candidate.

### 11.2 Mozilla and Xiph

RNNoise released by Jean-Marc Valin through Mozilla and Xiph in 2017 removes background noise from calls with a small network built from GRU layers. LPCNet from 2019 uses GRUs to synthesise speech cheaply on ordinary CPUs. Every GRU layer in these systems uses a reset gate to decide what part of its old state shapes each new candidate.

### 11.3 Gravity R&D

GRU4Rec by Hidasi and colleagues at Gravity R&D was published at ICLR 2016. It used GRUs to recommend the next item from a user's clicks in a browsing session and became a standard baseline for session based recommendation. Every GRU layer in these systems uses a reset gate to decide what part of its old state shapes each new candidate.

### 11.4 Research comparisons

Chung and colleagues compared GRU and LSTM in 2014 and found them broadly comparable on music and speech modelling. Jozefowicz and colleagues at Google tested thousands of variants in 2015 and found that GRU often beat LSTM unless LSTM got a forget gate bias of 1. Every GRU layer in these systems uses a reset gate to decide what part of its old state shapes each new candidate.

### 11.5 Production architecture

These systems process every audio frame or click under a small compute budget. The reset gate is part of every step they run and costs one of the GRU's three weight blocks.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a GRU on a sequence task involving clear topic shifts and extract reset gate values to visualize how the model handles these transitions.

### 12.2 Step-by-step implementation

1. Build or pick a dataset where the content clearly changes part way through such as two joined product reviews on different topics.
2. Train a GRU on a task over this data.
3. Recompute reset gate values at each time step with nn.GRUCell or from the layer weights.
4. Plot them and check whether some slots drop near the change point.

### 12.3 Production-ready approach

A production-ready approach relies on the built-in GRU layer and keeps a small analysis script for gate inspection when a model behaves unexpectedly.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug in hand written GRU code is applying r_t in the wrong place. Using the before matmul form with weights copied from nn.GRU gives different outputs from the framework.

### 13.2 Debugging techniques

If a GRU struggles when the content changes suddenly look at its reset gate values at those steps. Values that stay near 1 mean the old context still shapes every new candidate.

### 13.3 Monitoring

During development track the average reset gate value per layer. Values stuck near 1 for every slot mean the gate is not being used.

### 13.4 Logging

Log reset gate statistics when debugging unexpected GRU behavior on specific sequences.

### 13.5 Security

There are no special security concerns unique to the reset gate.

### 13.6 Cost optimization

The reset gate is a third of the GRU's parameters. The GRU as a whole is still about 25 percent smaller than an LSTM of the same hidden size.

---

## 14. Summary

### 14.1 Key takeaways

- The reset gate decides how much of the previous state shapes the new candidate content.
- It acts only on the candidate and not on the final blend.
- Together with the update gate it completes the GRU's two gate design.

### 14.2 Important points to remember

- The reset gate and the update gate have different jobs that complement each other.
- PyTorch applies the reset gate after the hidden state matrix multiply.
- This closes the LSTM and GRU module.

### 14.3 Quick revision

The reset gate decides how much of the old state is used to build the new candidate while the update gate decides how much of that candidate is kept. This closes the module from the LSTM's three gates and cell state to the GRU's two gate design. The next module covers attention which lets a model look back at every earlier step directly instead of squeezing the past into one state.

