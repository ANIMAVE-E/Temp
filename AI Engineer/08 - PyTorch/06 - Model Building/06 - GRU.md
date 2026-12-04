# GRU

*AI Engineer › PyTorch › Model Building* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/gru

The previous lesson covered LSTM which adds gates and a memory cell to a basic RNN. This lesson covers GRU or gated recurrent unit. It simplifies the same idea into two gates and one state and often matches LSTM with fewer parameters.

![LSTM's three gates and separate memory cell covered earlier GRU simplifying this into two gates and one combined state resulting in similar memory benefits with fewer parameters and faster training](../images/gru/1785935638987-511864418.png)

*This is exactly what GRU does: keeping LSTM's core memory benefits while simplifying its structure into fewer gates and one combined state.*

---

## 1. Introduction

### 1.1 What is it?

GRU or gated recurrent unit was introduced by Kyunghyun Cho and colleagues in 2014. It is an RNN variant with an update gate and a reset gate around a single hidden state. There is no separate memory cell. It gets most of LSTM's long-range memory with a simpler structure.

PyTorch's nn.GRU computes three things at each step. The reset gate is r_t = sigmoid(W_ir x_t + b_ir + W_hr h_(t-1) + b_hr). The update gate z_t uses the same form with its own weights. The candidate state is n_t = tanh(W_in x_t + b_in + r_t * (W_hn h_(t-1) + b_hn)). The new hidden state is h_t = (1 - z_t) * n_t + z_t * h_(t-1).

Read the last equation slowly. When z_t is close to 1 the old state is copied forward almost unchanged. That plays the role of LSTM's forget gate and gives gradients a clean path back through time. When z_t is close to 0 the state is replaced by the new candidate. The reset gate decides how much of the old state is used while building that candidate. Some textbooks swap the roles of z and 1 - z. The formula above is the one PyTorch uses.

### 1.2 Why does it exist?

GRU exists because LSTM's three gates candidate and separate cell state cost four sets of weights per layer. GRU needs only three sets. It has no output gate and no separate cell. So it is cheaper per step while keeping the gating that solves the vanishing gradient problem.

### 1.3 Why should you learn it?

This builds directly on LSTM covered in the previous lesson offering a simpler often faster alternative worth knowing before reaching for the more complex option by default.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A simpler tool that does ninety percent of what a more complex one does but is faster to use and easier to maintain is often the smarter practical choice. GRU gives sequence modeling that same simpler often equally effective choice.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needed to train many sequence models quickly for a rapid experimentation phase and LSTM's extra parameters were slowing down each training run noticeably. Switching to GRU cut training time meaningfully while barely affecting final accuracy on their specific problem.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> LSTM covered in the previous lesson uses three gates and a separate memory cell. GRU instead simplifies this into two gates and one combined state useful whenever LSTM's full complexity is not genuinely needed for the problem at hand.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Update gate | Decides how much of the previous hidden state to carry forward |
| Reset gate | Decides how much past information to ignore when computing a new candidate state |
| Combined hidden state | GRU's single state replacing LSTM's separate hidden state and memory cell |

### 3.2 Fundamental principles

LSTM covered earlier uses three gates and separate hidden and memory states. GRU instead uses two gates and one combined state simpler and often faster.

| Feature | Plain RNN | GRU | LSTM |
|---|---|---|---|
| Gates | None | Reset and update | Forget and input and output |
| States carried forward | Hidden state | Hidden state | Hidden state and cell state |
| Weight sets per layer | 1 | 3 | 4 |
| Parameters for input 3 and hidden 4 | 36 | 108 | 144 |
| Returned by PyTorch | output, h_n | output, h_n | output, (h_n, c_n) |
| Long-range memory | Weak | Good | Good |

![LSTM covered earlier using three gates and separate hidden and memory states compared with GRU using two gates and one combined state simpler and often faster](../images/gru/1785935641425-470921862.png)

*This comparison shows exactly what GRU simplifies: fewer gates and one unified state while keeping the core memory benefit.*

### 3.3 Important components

- The update gate controlling how much of the previous state carries forward unchanged.
- The reset gate controlling how much past information gets ignored for the current step.
- The combined hidden state replacing LSTM's separate hidden state and memory cell with one unified state.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take a new element and the previous combined hidden state.
> - The update gate decides how much of the old state to keep.
> - The reset gate decides how much past information to ignore.
> - The updated combined state is carried forward to the next step.

### 4.2 Internal processing

Inside one step the layer computes the reset gate and the update gate from the input and the previous state. It builds the candidate state using the reset gate to scale the old state's contribution. It then blends old state and candidate using the update gate. The blended vector is both this step's output and the state passed to the next step.

![Taking a new element and the previous combined hidden state update gate deciding how much of the old state to keep reset gate deciding how much past information to ignore updated combined state carried forward to the next step](../images/gru/1785935643386-534671360.png)

*This flow is exactly the practical process behind how a GRU cell processes each step of a sequence.*

### 4.3 Data flow

Reasons to choose GRU over LSTM are practical. It has 25 percent fewer recurrent parameters for the same hidden size. So it is a bit faster and lighter. Studies such as Chung and colleagues (2014) found it performs close to LSTM on many sequence tasks. Its single state is also simpler to handle in code. The actual speed gain on a GPU is often smaller than 25 percent since both use optimised cuDNN kernels.

![Why choose GRU over LSTM for a given problem including fewer parameters meaning faster training and less overfitting risk often matching LSTM performance on many real-world tasks and a simpler structure being easier to understand and debug](../images/gru/1785935648880-416001988.png)

*Recognizing these benefits together is exactly what a developer needs to see why GRU is genuinely worth trying before defaulting straight to LSTM.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Sequential data needing long-range memory with limited compute has a GRU process each step with update and reset gates. The combined hidden state efficiently retains important information achieving a prediction with fewer parameters than an equivalent LSTM.

![Sequential data needing long-range memory with limited compute GRU processing each step with update and reset gates combined hidden state efficiently retaining important information prediction achieved with fewer parameters than an equivalent LSTM](../images/gru/1785935651105-397651974.png)

*This end-to-end view is exactly how GRU fits into a real problem needing long-range memory under tighter compute constraints.*

### 5.2 Component interaction

- The next lesson covers transformer basics the architecture behind most modern large language models.
- This builds directly on LSTM covered in the previous lesson.
- Like any RNN a GRU benefits from gradient clipping covered in the Model Optimization module.

### 5.3 Scalability considerations

GRU uses three quarters of the recurrent weights of an LSTM with the same hidden size. That saves memory and compute. Both are still limited by step-by-step processing across time.

### 5.4 Where it fits in production

Teams often choose GRU when model size or latency matters. Examples are on-device speech enhancement and small recommendation or forecasting models where a slightly smaller recurrent layer adds up.

---

## 6. Examples

### 6.1 Beginner example

The first example writes the GRU equations by hand using nn.GRU's own weights. It prints the update gate at each step and checks the result against PyTorch. Then it compares parameter counts with RNN and LSTM.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
gru = nn.GRU(input_size=3, hidden_size=4, batch_first=True)
x = torch.randn(1, 6, 3)

w_ir, w_iz, w_in = gru.weight_ih_l0.chunk(3)
w_hr, w_hz, w_hn = gru.weight_hh_l0.chunk(3)
b_ir, b_iz, b_in = gru.bias_ih_l0.chunk(3)
b_hr, b_hz, b_hn = gru.bias_hh_l0.chunk(3)

h = torch.zeros(1, 4)
for t in range(x.size(1)):
    x_t = x[:, t]
    r = torch.sigmoid(x_t @ w_ir.T + b_ir + h @ w_hr.T + b_hr)
    z = torch.sigmoid(x_t @ w_iz.T + b_iz + h @ w_hz.T + b_hz)
    n = torch.tanh(x_t @ w_in.T + b_in + r * (h @ w_hn.T + b_hn))
    h = (1 - z) * n + z * h
    print(f"step {t}: update gate {[round(v, 2) for v in z[0].tolist()]}")

output, h_n = gru(x)
print("manual loop matches nn.GRU:", torch.allclose(h, h_n[0], atol=1e-6))
for name, layer in [("RNN", nn.RNN(3, 4)), ("GRU", gru), ("LSTM", nn.LSTM(3, 4))]:
    print(f"{name:4s} parameters: {sum(p.numel() for p in layer.parameters())}")
```

Output:

```text
step 0: update gate [0.79, 0.49, 0.65, 0.54]
step 1: update gate [0.79, 0.43, 0.62, 0.44]
step 2: update gate [0.65, 0.56, 0.62, 0.49]
step 3: update gate [0.66, 0.51, 0.56, 0.62]
step 4: update gate [0.68, 0.52, 0.53, 0.47]
step 5: update gate [0.82, 0.46, 0.61, 0.32]
manual loop matches nn.GRU: True
RNN  parameters: 36
GRU  parameters: 108
LSTM parameters: 144
```

The hand-written loop matches nn.GRU exactly. The weights are stacked in the order reset then update then candidate. That is why chunk(3) splits them correctly. The counts 36 then 108 then 144 show the one to three to four ratio of weight sets.

### 6.2 Intermediate example

The second example trains a GRU and an LSTM with the same hidden size on the same forecasting task and compares size and error.

```python
import math
import torch
import torch.nn as nn

t = torch.linspace(0, 8 * math.pi, 400)
wave = torch.sin(t) + 0.5 * torch.sin(3 * t)
window = 30
x = torch.stack([wave[i:i + window] for i in range(len(wave) - window)]).unsqueeze(-1)
y = wave[window:].unsqueeze(-1)


class Forecaster(nn.Module):
    def __init__(self, cell):
        super().__init__()
        self.rnn = cell(input_size=1, hidden_size=24, batch_first=True)
        self.head = nn.Linear(24, 1)

    def forward(self, x):
        output, _ = self.rnn(x)
        return self.head(output[:, -1])


for name, cell in [("GRU", nn.GRU), ("LSTM", nn.LSTM)]:
    torch.manual_seed(0)
    model = Forecaster(cell)
    optimizer = torch.optim.Adam(model.parameters(), lr=0.01)
    for step in range(150):
        optimizer.zero_grad()
        loss = nn.functional.mse_loss(model(x), y)
        loss.backward()
        optimizer.step()
    params = sum(p.numel() for p in model.rnn.parameters())
    print(f"{name:4s} recurrent parameters {params:5d}  final mse {loss.item():.5f}")
```

Output:

```text
GRU  recurrent parameters  1944  final mse 0.00037
LSTM recurrent parameters  2592  final mse 0.00012
```

Both models learn the wave very well. The GRU uses 25 percent fewer recurrent parameters. On this task the LSTM ends with a slightly lower error. On another dataset the result could flip. That is exactly why you benchmark both on your own data instead of assuming.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team running frequent experiments on sequential customer data switches from LSTM to GRU cutting training time noticeably across dozens of daily experiments while maintaining nearly identical model accuracy.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small GRU model that turns a sequence into one prediction. It compares its parameter count with an LSTM of the same size.

```python
import torch
import torch.nn as nn


class SimpleGRU(nn.Module):
    def __init__(self, input_size, hidden_size, output_size):
        super().__init__()
        self.gru = nn.GRU(input_size, hidden_size, batch_first=True)
        self.output_layer = nn.Linear(hidden_size, output_size)

    def forward(self, x):
        output, hidden_state = self.gru(x)
        last_output = output[:, -1, :]
        return self.output_layer(last_output), hidden_state


if __name__ == "__main__":
    torch.manual_seed(0)
    model = SimpleGRU(input_size=4, hidden_size=8, output_size=1)
    sequence = torch.rand(2, 10, 4)

    prediction, hidden_state = model(sequence)
    lstm = nn.LSTM(4, 8, batch_first=True)
    print("Hidden state shape:", tuple(hidden_state.shape))
    print("Prediction shape:  ", tuple(prediction.shape))
    print("GRU layer parameters: ", sum(p.numel() for p in model.gru.parameters()))
    print("LSTM layer parameters:", sum(p.numel() for p in lstm.parameters()))
```

Output:

```text
Hidden state shape: (1, 2, 8)
Prediction shape:   (2, 1)
GRU layer parameters:  336
LSTM layer parameters: 448
```

### 7.2 Code explanation

- nn.GRU returns output for every step and a single h_n. There is no cell state tuple as with LSTM.
- h_n has shape (num_layers, batch, hidden_size) even with batch_first=True.
- Apart from the unpacking the code is the same as the LSTM model. So switching between them is a one line change.
- 336 against 448 parameters is exactly the three to four ratio.

### 7.3 Best coding practices

- Try GRU as a faster simpler first option before committing to LSTM's additional complexity.
- Compare GRU and LSTM directly on your specific problem since their relative performance genuinely varies by task.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing nn.GRU as the direct building block for this architecture.
- TensorFlow providing a comparable GRU implementation for teams working in that ecosystem.

### 8.2 Frameworks

Keras offers a GRU layer with the same idea. PyTorch also has nn.GRUCell for writing custom step-by-step loops.

### 8.3 Tools

Experiment trackers make it easy to log GRU and LSTM runs side by side with the same data and seed so the comparison is fair.

### 8.4 When to use each

Use GRU when training speed or a smaller parameter count matters and LSTM when its slightly more expressive gating has shown a measurable benefit on your specific problem.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- GRU has 25 percent fewer recurrent parameters than an LSTM of the same hidden size so it is lighter to train and serve.
- It often performs close to LSTM on many real sequence tasks.

### 9.2 Drawbacks

- GRU sometimes underperforms LSTM on tasks that need very fine control of memory such as some long counting or language modelling tasks.
- Like LSTM it processes steps one after another so it is slower than a fully parallel transformer on long sequences.

### 9.3 Trade-offs

GRU trades a little of LSTM's flexibility for a smaller layer. Which one wins depends on the data. So the trade is settled by measurement.

### 9.4 Common mistakes

- Assuming GRU always underperforms LSTM without actually testing both on the specific problem at hand.
- Mishandling GRU's single combined hidden state as if it had a separate memory cell like LSTM.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice tries GRU as a faster first option only moving to LSTM when it shows a measurable worthwhile performance improvement.

### 10.2 Optimization techniques

Benchmark GRU and LSTM directly against each other on your specific dataset before committing to either one for a production system.

### 10.3 Performance recommendations

Consider a transformer covered next for very large problems where step-by-step processing in both GRU and LSTM becomes a bottleneck.

---

## 11. Real Company Usage

### 11.1 Cho et al. 2014

The GRU first appeared in the 2014 paper by Cho and colleagues on the RNN Encoder Decoder for statistical machine translation. There it scored phrase pairs for a translation system.

### 11.2 Bahdanau attention

The 2014 paper by Bahdanau Cho and Bengio that introduced attention for neural machine translation used GRU style gated units in its bidirectional encoder and decoder.

### 11.3 Chung et al. 2014 comparison

Chung and colleagues compared GRU LSTM and plain tanh RNNs on music and speech modelling. Both gated units clearly beat the plain RNN and neither was a clear winner over the other.

### 11.4 GRU4Rec

GRU4Rec by Hidasi and colleagues (ICLR 2016) used GRUs for session-based recommendations. It predicts the next item a user clicks from the sequence of clicks in the current session.

### 11.5 RNNoise

RNNoise from Jean-Marc Valin at Xiph.Org and Mozilla is an open source noise suppression library. It uses small GRU layers and runs in real time on an ordinary CPU.

### 11.6 LPCNet

LPCNet by Valin and Skoglund (2019) combines classic linear prediction with GRU layers to generate speech at low compute. It is used in low bitrate speech coding research.

### 11.7 Production architecture

A typical production architecture chooses between GRU and LSTM based on a direct benchmark favoring GRU when training speed and resource use matter more.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build both a GRU and an LSTM model on the same sample sequence data and compare them.

### 12.2 Step-by-step implementation

1. Create a sample sequential dataset with a meaningful long-range pattern.
2. Train a GRU model and record its accuracy and training time.
3. Train an LSTM model with a comparable hidden size and record the same metrics.
4. Compare parameter counts accuracy and training time between the two models.

### 12.3 Production-ready approach

A production-ready approach benchmarks GRU against LSTM directly on the target problem choosing based on measured performance rather than assumption.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is treating GRU's output the same way as LSTM's tuple output incorrectly trying to unpack a separate memory cell that GRU does not have.

### 13.2 Debugging techniques

When switching between GRU and LSTM code carefully check how each layer's output is structured and unpacked since they differ.

### 13.3 Monitoring

Monitor training time and accuracy side by side when comparing GRU and LSTM confirming which genuinely fits your problem and constraints better.

### 13.4 Logging

Log which architecture GRU or LSTM was used for each experiment supporting a clear comparison across a series of trials.

### 13.5 Security

Ensure a GRU model trained on sensitive sequential data is stored and served with appropriate access controls matching LSTM's handling.

### 13.6 Cost optimization

Choosing GRU over LSTM when performance is comparable reduces both training and inference compute cost meaningfully.

---

## 14. Summary

### 14.1 Key takeaways

- GRU simplifies LSTM into two gates and one combined hidden state.
- It often matches LSTM's performance with fewer parameters and faster training.
- Benchmarking both directly on a specific problem is the best way to choose between them.

### 14.2 Important points to remember

- Try GRU as a faster first option before defaulting to LSTM.
- Handle GRU's single combined hidden state correctly distinct from LSTM's separate states.
- The next lesson covers transformer basics the architecture behind most modern large language models.

### 14.3 Quick revision

GRU simplifies LSTM into two gates and one combined state often matching its memory benefits with fewer parameters and faster training. The next lesson covers transformer basics the architecture behind most modern large language models.

