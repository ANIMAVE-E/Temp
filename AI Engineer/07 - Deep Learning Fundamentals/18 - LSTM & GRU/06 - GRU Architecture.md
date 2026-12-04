# GRU Architecture

*AI Engineer › Deep Learning Fundamentals › LSTM & GRU* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/gru-architecture

This module has covered the LSTM with its three gates and its protected cell state. The GRU is a simpler design that gets a similar effect with two gates and a single state vector.

![A hidden state controlled by update and reset gates fewer than LSTM simpler but often just as effective](../images/gru-architecture/1785843730030-249376347.png)

*This is exactly what GRU architecture does: it simplifies LSTM down to two gates while staying competitive in practice.*

---

## 1. Introduction

### 1.1 What is it?

GRU stands for Gated Recurrent Unit. It was introduced by Cho and colleagues in 2014 in their work on machine translation. A GRU merges the LSTM's hidden state and cell state into one hidden state h_t and controls it with two gates instead of three. The update gate decides how much of the old state to replace. The reset gate decides how much of the old state to use when proposing new content.

In the convention used in this module one GRU step is r_t = σ(W_r · [h_(t−1), x_t] + b_r) and z_t = σ(W_z · [h_(t−1), x_t] + b_z). The candidate is h̃_t = tanh(W_h · [r_t ⊙ h_(t−1), x_t] + b_h) and the new state is h_t = (1 − z_t) ⊙ h_(t−1) + z_t ⊙ h̃_t. PyTorch writes the last line the other way round as h_t = (1 − z_t) ⊙ h̃_t + z_t ⊙ h_(t−1). Both describe the same model. Only the meaning of z_t flips between replace and keep.

### 1.2 Why does it exist?

The LSTM works well but it has four weight blocks and two state vectors to carry. Researchers wanted to know whether a smaller gated cell could still beat the vanishing gradient problem from the RNN module. The GRU answers yes for many tasks. Its new state is a blend of the old state and new content so information can pass through many steps when the gate keeps the old state.

### 1.3 Why should you learn it?

The GRU is the other gated RNN you will meet in papers and production code. It has about three quarters of the parameters of an LSTM of the same size and often reaches similar accuracy. Knowing both lets you choose sensibly for streaming and on-device models where recurrent networks are still used.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A small kirana shop keeps one register where the owner both strikes out old entries and writes new ones in the same line. A large supermarket keeps a separate stock ledger and a separate display board. The kirana register is simpler and works fine for most needs. The GRU is the single register and the LSTM is the supermarket with its separate cell state and hidden state.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fintech team runs a fraud model on a phone that reads the last 50 transactions of a user. LSTM works but the app has a tight memory and battery budget. Switching to a GRU of the same hidden size cuts the recurrent weights by a quarter and removes the cell state. After testing both the team keeps whichever meets its accuracy target at lower cost.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Before gated cells the choice was between a vanilla RNN that forgets quickly and an LSTM. The GRU showed that a smaller gated cell is often enough and gave practitioners a cheaper option to test.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| GRU | Gated Recurrent Unit which is a gated RNN with one state vector and two gates |
| Update gate (z_t) | Decides how much of the old state to replace with new content and is covered in the next lesson |
| Reset gate (r_t) | Decides how much of the old state to use when building the candidate and is covered in the lesson after that |
| Candidate state (h̃_t) | New content proposed at this step through a tanh |
| Hidden state (h_t) | The single state that is both the GRU's memory and its output |

### 3.2 Fundamental principles

The LSTM keeps a separate cell state and hidden state while the GRU keeps only one state. The LSTM uses three gates while the GRU uses two. The GRU also has no output gate so its whole state is visible as output at every step.

![LSTM using separate hidden state and cell state while GRU merges these into a single state and LSTM using three separate gates while GRU uses only two gates](../images/gru-architecture/1785770306476-681661339.png)

*This merging and reduction is exactly what makes GRU a simpler alternative to the LSTM design covered throughout the rest of this module.*

### 3.3 Important components

- The update gate controls how much of the past state is replaced at this step.
- The reset gate controls how much past information goes into the candidate content.
- A single hidden state replaces the LSTM's separate hidden and cell states.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - At each time step compute the update gate z_t and the reset gate r_t from the current input and the previous hidden state.
> - Use r_t to scale the previous state and compute the candidate h̃_t with a tanh.
> - Blend the previous hidden state and the candidate with z_t.
> - Pass the blended state forward as both the output and the memory for the next step.

### 4.2 Internal processing

Internally the update gate does the job that the LSTM splits between its forget and input gates. Because the weights on the old state and the new content always add up to 1 the GRU cannot keep everything and add a lot at the same time the way an LSTM can. That coupling is what saves parameters. In PyTorch the three blocks are stored in the order reset then update then candidate inside weight_ih_l0 and weight_hh_l0.

### 4.3 Data flow

A single hidden state flows from one time step to the next. The update and reset gates from the next two lessons control exactly how it changes at each step. The same vector also goes to any layer above.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Fewer states and fewer gates mean fewer parameters. For input size n and hidden size m a GRU has 3 weight blocks of m × (n + m) while an LSTM has 4. So a GRU has about 25 percent fewer parameters and does about 25 percent less work per step.

![Fewer states and fewer gates meaning fewer parameters GRU training faster and using less memory than LSTM and it often achieving similar accuracy anyway](../images/gru-architecture/1785770307929-706430686.png)

*This favorable efficiency-versus-accuracy trade-off is exactly why GRU has become a popular alternative to LSTM in many applications.*

### 5.2 Component interaction

- The GRU is an alternative to the LSTM from the previous five lessons with a simpler internal structure.
- The update and reset gates in the next two lessons replace the LSTM's three gates.
- Its blend of old state and new content is what helps it with the vanishing gradient problem.

### 5.3 Scalability considerations

A GRU is about 25 percent cheaper than an LSTM of the same hidden size. On GPUs with fused cuDNN kernels the real speed gap is often smaller than that. The saving matters most for small on-device models and very long streams.

### 5.4 Where it fits in production

GRUs are used where an LSTM would be considered. Typical places today are streaming speech and audio models and small on-device models where memory and battery matter. For large text models Transformers have replaced both.

---

## 6. Examples

### 6.1 Beginner example

Compare the parameter counts of a GRU and an LSTM with the same sizes.

```python
import torch.nn as nn

gru = nn.GRU(input_size=1, hidden_size=8, batch_first=True)
lstm = nn.LSTM(input_size=1, hidden_size=8, batch_first=True)

gru_params = sum(p.numel() for p in gru.parameters())
lstm_params = sum(p.numel() for p in lstm.parameters())

print("GRU parameter count:", gru_params)
print("LSTM parameter count:", lstm_params)
print("GRU weight_ih_l0 shape:", tuple(gru.weight_ih_l0.shape))
print("LSTM weight_ih_l0 shape:", tuple(lstm.weight_ih_l0.shape))
```

```text
GRU parameter count: 264
LSTM parameter count: 352
GRU weight_ih_l0 shape: (24, 1)
LSTM weight_ih_l0 shape: (32, 1)
```

Each block has 8 × (1 + 8) = 72 weights plus 16 bias values because PyTorch keeps two bias vectors. That is 88 per block. The GRU has 3 blocks so 264 and the LSTM has 4 so 352. The stacked weight shapes 24 and 32 are 3 × 8 and 4 × 8.

### 6.2 Intermediate example

Train a GRU and an LSTM on the same toy task. Each sequence has 30 random numbers and the model must output the first one at the end. That needs memory across all 30 steps.

```python
import torch
import torch.nn as nn

def make_batch(n=64, length=30):
    x = torch.rand(n, length, 1)
    y = x[:, 0, 0:1]
    return x, y

class Model(nn.Module):
    def __init__(self, cell):
        super().__init__()
        self.rnn = cell(input_size=1, hidden_size=32, batch_first=True)
        self.head = nn.Linear(32, 1)

    def forward(self, x):
        out, _ = self.rnn(x)
        return self.head(out[:, -1])

for name, cell in [("GRU", nn.GRU), ("LSTM", nn.LSTM)]:
    torch.manual_seed(0)
    model = Model(cell)
    opt = torch.optim.Adam(model.parameters(), lr=0.01)
    for step in range(1, 801):
        x, y = make_batch()
        loss = nn.functional.mse_loss(model(x), y)
        opt.zero_grad()
        loss.backward()
        opt.step()
        if step % 200 == 0:
            print(f"{name} step {step}: loss {loss.item():.4f}")
```

```text
GRU step 200: loss 0.0213
GRU step 400: loss 0.0000
GRU step 600: loss 0.0000
GRU step 800: loss 0.0000
LSTM step 200: loss 0.0641
LSTM step 400: loss 0.0826
LSTM step 600: loss 0.0736
LSTM step 800: loss 0.0704
```

In this run the GRU solves the task while the LSTM stays stuck near 0.083 which is the variance of a uniform random number. That means it is simply predicting the average. Do not read this as GRU is always better. With another seed or a forget gate bias of 1 the LSTM often learns this task too. The lesson is to compare both on your own data with a few seeds before choosing.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Google's Tacotron speech synthesis system and the RNNoise noise suppressor both use GRU layers. In both cases the model must run on every audio frame so the cheaper cell is a real benefit.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example. It runs nn.GRU and then recomputes the same result step by step from the layer's own weights. This shows the exact equations PyTorch uses.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
gru = nn.GRU(input_size=3, hidden_size=4, batch_first=True)
x = torch.randn(2, 6, 3)

output, h_n = gru(x)
print("output:", tuple(output.shape), "h_n:", tuple(h_n.shape))

W_ir, W_iz, W_in = gru.weight_ih_l0.chunk(3)
W_hr, W_hz, W_hn = gru.weight_hh_l0.chunk(3)
b_ir, b_iz, b_in = gru.bias_ih_l0.chunk(3)
b_hr, b_hz, b_hn = gru.bias_hh_l0.chunk(3)

h = torch.zeros(2, 4)
with torch.no_grad():
    for t in range(x.shape[1]):
        x_t = x[:, t]
        r = torch.sigmoid(x_t @ W_ir.T + b_ir + h @ W_hr.T + b_hr)
        z = torch.sigmoid(x_t @ W_iz.T + b_iz + h @ W_hz.T + b_hz)
        n = torch.tanh(x_t @ W_in.T + b_in + r * (h @ W_hn.T + b_hn))
        h = (1 - z) * n + z * h

print("manual loop matches nn.GRU:", torch.allclose(h, h_n[0], atol=1e-6))
```

```text
output: (2, 6, 4) h_n: (1, 2, 4)
manual loop matches nn.GRU: True
```

### 7.2 Code explanation

- nn.GRU returns output and h_n only. There is no cell state unlike nn.LSTM which returns (h_n, c_n).
- PyTorch stacks the gate weights in the order reset then update then candidate so chunk(3) splits them.
- PyTorch applies the reset gate after the hidden state matrix multiply as r * (h @ W_hn.T + b_hn). The original 2014 paper applied it before. Both versions work well.
- The last line uses PyTorch's convention where z near 1 keeps the old state.

### 7.3 Best coding practices

- Try a GRU as a cheaper alternative to an LSTM especially when compute or memory is tight.
- Compare both on the specific task with a few random seeds since results can differ from task to task.
- Remember that nn.GRU takes and returns a single hidden tensor when you carry state across chunks.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch provides nn.GRU and nn.GRUCell for single steps.
- Keras provides keras.layers.GRU with the same idea.

### 8.2 Frameworks

PyTorch and TensorFlow both ship cuDNN backed GRU layers that run all time steps in a fused kernel on NVIDIA GPUs. Keras uses the fast kernel only with its default settings such as tanh activation and reset_after=True.

### 8.3 Tools

torch.utils.benchmark or simple timing with time.perf_counter is enough to compare GRU and LSTM speed on your hardware. torch.cuda.max_memory_allocated reports peak GPU memory.

### 8.4 When to use each

Use a GRU when compute or memory is tight and it meets the accuracy target. Use an LSTM when it clearly does better in your tests. Some studies found LSTMs better at tasks that need exact counting over long sequences. For most new text tasks consider a Transformer first.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- About 25 percent fewer parameters and less work per step than an LSTM of the same size.
- Often reaches accuracy similar to an LSTM.
- Only one state vector to store and pass between chunks.

### 9.2 Drawbacks

- The coupled update gate cannot keep all old memory and also add a lot of new content in the same step.
- Weiss and colleagues showed in 2018 that LSTMs can learn simple counting tasks that GRUs fail at.
- Which one wins varies by task so you still need to test both.

### 9.3 Trade-offs

The GRU trades a little flexibility for a smaller and simpler cell. For many practical tasks that trade is worth it.

### 9.4 Common mistakes

- Assuming the GRU always underperforms the LSTM when they are often comparable.
- Mixing the two update conventions and reading z near 1 as keep in one place and replace in another.
- Passing an (h, c) tuple to nn.GRU as initial state. It expects a single tensor.

---

## 10. Best Practices

### 10.1 Industry standards

Teams that still use recurrent models usually try both GRU and LSTM and pick based on accuracy and latency on their own data.

### 10.2 Optimization techniques

Start with a GRU for its lower cost and switch to an LSTM only if the GRU's accuracy is clearly worse after tuning.

### 10.3 Performance recommendations

Benchmark both on the target hardware with the real batch size and sequence length before deploying. The paper ratio of 3 to 4 does not always show up as a 25 percent speed gain.

---

## 11. Real Company Usage

### 11.1 Google

Google's Tacotron text to speech model from 2017 used GRU layers in its attention and decoder networks and a bidirectional GRU inside its CBHG modules. WaveRNN from DeepMind in 2018 generated audio with a single GRU style layer small enough to run in real time on a mobile CPU.

### 11.2 Mozilla and Xiph

RNNoise released by Jean-Marc Valin through Mozilla and Xiph in 2017 removes background noise from calls with a small network built from GRU layers. LPCNet from 2019 uses GRUs to synthesise speech cheaply on ordinary CPUs.

### 11.3 Gravity R&D

GRU4Rec by Hidasi and colleagues at Gravity R&D was published at ICLR 2016. It used GRUs to recommend the next item from a user's clicks in a browsing session and became a standard baseline for session based recommendation.

### 11.4 Research comparisons

Chung and colleagues compared GRU and LSTM in 2014 and found them broadly comparable on music and speech modelling. Jozefowicz and colleagues at Google tested thousands of variants in 2015 and found that GRU often beat LSTM unless LSTM got a forget gate bias of 1.

### 11.5 Production architecture

These systems process every audio frame or click under a small compute budget which suits a cheap recurrent cell. Large text models have moved to Transformers but GRUs remain common in real time audio and small recommendation models.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train both GRU and LSTM models on the same sequence task and compare their training speed memory usage and final accuracy.

### 12.2 Step-by-step implementation

1. Build a small GRU model for a sequence task such as the remember the first number task in example 6.2.
2. Build the same model with an LSTM.
3. Train both with the same data and three different seeds while measuring time per epoch and peak memory.
4. Compare final accuracy on a held out test set and decide which one you would ship.

### 12.3 Production-ready approach

A production-ready approach compares GRU and LSTM on the real task and chooses the GRU by default unless the LSTM shows a clear accuracy advantage.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug when switching from nn.LSTM to nn.GRU is leaving code that unpacks (h_n, c_n). nn.GRU returns a single h_n so that line fails or silently picks the wrong tensor.

### 13.2 Debugging techniques

If switching from LSTM to GRU hurts accuracy try a larger GRU hidden size first. The GRU can afford it because it is cheaper per unit.

### 13.3 Monitoring

When comparing the two track validation loss and time per epoch together so the choice reflects both accuracy and cost.

### 13.4 Logging

Log the cell type and hidden size and seed with every run so comparisons across experiments are fair.

### 13.5 Security

There are no special security concerns unique to GRU.

### 13.6 Cost optimization

A GRU's 25 percent smaller weights reduce training and inference cost. On edge devices the smaller state also saves memory when many streams run at once.

---

## 14. Summary

### 14.1 Key takeaways

- The GRU merges the LSTM's hidden and cell states into one and uses two gates instead of three.
- It has about 25 percent fewer parameters than an LSTM of the same size.
- It often reaches accuracy comparable to an LSTM.

### 14.2 Important points to remember

- Compare GRU and LSTM on your task since the winner varies.
- PyTorch's update formula uses z near 1 to mean keep the old state.
- The next lesson covers the update gate which is the first of the GRU's two gates.

### 14.3 Quick revision

The GRU simplifies the LSTM by merging its states into one and using two gates. It often matches LSTM accuracy with about a quarter less compute. The next lesson covers the update gate which controls how much of the past state to keep.

