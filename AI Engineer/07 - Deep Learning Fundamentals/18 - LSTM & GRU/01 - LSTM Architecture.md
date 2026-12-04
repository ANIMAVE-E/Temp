# LSTM Architecture

*AI Engineer › Deep Learning Fundamentals › LSTM & GRU* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/lstm-architecture

The previous module covered vanilla RNNs and their vanishing and exploding gradient problems. This module covers LSTM and GRU which are recurrent cells redesigned to keep information and gradients alive over long sequences. It starts with the overall LSTM architecture.

![A cell state controlled by forget input and output gates preserving long term memory reliably](../images/lstm-architecture/1785843722004-942839373.png)

*This is exactly what LSTM architecture does: its gates work together to preserve important long term memory reliably.*

---

## 1. Introduction

### 1.1 What is it?

LSTM stands for Long Short-Term Memory. It is a recurrent cell introduced by Hochreiter and Schmidhuber in 1997. Besides the hidden state h_t it keeps a second vector called the cell state c_t and uses three learned gates (forget input and output) to decide what to erase what to write and what to reveal at each step. The forget gate was added by Gers Schmidhuber and Cummins in 2000 and is part of every standard LSTM today.

### 1.2 Why does it exist?

A vanilla RNN rewrites its whole memory at every step with a tanh and a matrix multiply so gradients shrink or grow exponentially through time. The LSTM updates its cell state mostly by addition: c_t = f_t ⊙ c_(t-1) + i_t ⊙ g_t. When the forget gate f_t is close to 1 the gradient flows back through c with a factor close to 1 so it does not vanish over many steps.

### 1.3 Why should you learn it?

LSTM was the standard sequence model from about 2014 to 2018 for translation speech recognition and text generation and is still used for time series streaming audio and small on device models. Its gates are also the clearest way to understand gating which reappears in GRU and in modern models such as gated linear units in transformers.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Keeping a separate carefully protected notebook for truly important long-term facts distinct from the quick mental notes you jot down and forget every day helps you retain important information much longer. LSTM adds this same kind of protected long-term notebook alongside the regular working memory used in a vanilla RNN.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's vanilla RNN from the previous module forgets a customer's early complaint by the time it reaches the 50th message in a support chat. An LSTM can learn to keep that complaint in its cell state with the forget gate open until it is needed.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a gated memory long range tasks such as following a long document or a long conversation were impractical with recurrent networks. LSTM made them workable for the first time.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| LSTM | Long Short-Term Memory. A recurrent cell with a cell state and three gates |
| Cell state c_t | The long term memory path updated mostly by addition. Covered in depth in a later lesson of this module |
| Hidden state h_t | The output of the cell at step t and the input to the gates at step t+1 |
| Gate | A vector of values between 0 and 1 from a sigmoid that scales another vector element by element |
| Forget gate f_t | Decides how much of c_(t-1) to keep |
| Input gate i_t | Decides how much of the new candidate g_t to write |
| Output gate o_t | Decides how much of tanh(c_t) to reveal as h_t |
| Candidate g_t | New content proposed at this step computed with tanh |

### 3.2 Fundamental principles

A vanilla RNN keeps one hidden state and rewrites it completely every step. An LSTM keeps the hidden state h_t plus a separate cell state c_t. At each step it computes four vectors from x_t and h_(t-1): f_t = σ(W_f · [h_(t-1) x_t] + b_f) and i_t = σ(W_i · [h_(t-1) x_t] + b_i) and o_t = σ(W_o · [h_(t-1) x_t] + b_o) and g_t = tanh(W_g · [h_(t-1) x_t] + b_g). Then c_t = f_t ⊙ c_(t-1) + i_t ⊙ g_t and h_t = o_t ⊙ tanh(c_t). Here σ is the sigmoid and ⊙ means element wise multiplication.

![A vanilla RNN using a single hidden state rewritten completely every step LSTM keeping hidden state plus a separate cell state as long-term memory and LSTM adding a second more protected memory](../images/lstm-architecture/1785769880733-906631647.png)

*This addition of a second protected memory pathway is the single most important structural difference between LSTM and the vanilla RNN covered in the previous module.*

### 3.3 Important components

- The cell state c_t which carries long term memory and is changed only by element wise scaling and addition.
- The hidden state h_t which is the cell's output at each step just like in the vanilla RNN.
- The forget input and output gates covered one by one in the next three lessons.
- The candidate g_t which is a tanh layer proposing new content to write into the cell state.
- Four weight blocks (one per gate and one for the candidate) each reading the same [h_(t-1) x_t].

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take x_t h_(t-1) and c_(t-1).
> - Compute the forget gate input gate output gate and candidate from x_t and h_(t-1).
> - Update the cell state: keep f_t ⊙ c_(t-1) and add i_t ⊙ g_t.
> - Compute the new hidden state h_t = o_t ⊙ tanh(c_t).
> - Pass h_t and c_t to the next time step.

### 4.2 Internal processing

The gradient of c_t with respect to c_(t-1) along the direct path is just f_t. With f_t near 1 the gradient passes back almost unchanged step after step instead of being multiplied by W_hh and a tanh derivative each time. This is often called the constant error carousel. It greatly reduces vanishing gradients but does not remove them completely and it does not stop exploding gradients so LSTMs are still trained with gradient clipping.

### 4.3 Data flow

Both h_t and c_t flow forward from step to step. The gates read h_(t-1) and x_t. The cell state runs along the top of the usual LSTM diagram like a conveyor belt with only a multiply by f_t and an add of i_t ⊙ g_t at each step.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A forget gate decides what old information to drop. An input gate decides what new information to add. An output gate decides what to reveal as the hidden state. Three gates control the flow of information in and out of the cell state.

![A forget gate deciding what old information to drop an input gate deciding what new information to add an output gate deciding what to reveal as output and three gates controlling the flow of information](../images/lstm-architecture/1785769882204-242726284.png)

*These three gates covered individually in the next three lessons are exactly what give LSTM its fine-grained control over information flow.*

### 5.2 Component interaction

- LSTM eases the vanishing gradient problem from the previous module through the additive cell state path.
- The forget input and output gates in the next three lessons together control the cell state and hidden state.
- The cell state lesson later in this module looks at the memory path itself in detail.
- GRU later in this module merges the gates into two and drops the separate cell state for a smaller faster cell.

### 5.3 Scalability considerations

An LSTM has four weight blocks where a vanilla RNN has one so it has about 4 times the parameters and compute per step. For input size D and hidden size H that is 4 × (H × D + H × H) weights plus biases. PyTorch keeps two bias vectors so the total is 4H(D + H) + 8H. Like all RNNs it processes time steps one after another.

### 5.4 Where it fits in production

LSTMs powered production speech recognition machine translation and keyboard prediction in the mid 2010s. Transformers have since replaced them for most large language tasks but LSTMs remain common for time series forecasting streaming audio sensor data and small models on phones and microcontrollers.

---

## 6. Examples

### 6.1 Beginner example

Count the parameters of a vanilla RNN and an LSTM with the same sizes and check the shapes of the two states an LSTM returns. Then rebuild one LSTM step by hand to see the equations from section 3.2 in code. This is the complete implementation in section 7.1. For D = 1 and H = 8 the RNN has 8 + 64 + 16 = 88 parameters and the LSTM has 4 × 88 = 352.

### 6.2 Intermediate example

Compare how much gradient reaches the first input of a 10 50 and 100 step sequence in a vanilla RNN and in an LSTM. The LSTM's forget gate bias is set to 3 so f_t starts near 0.95 and the cell state can carry the gradient back.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
H = 32
rnn = nn.RNN(input_size=1, hidden_size=H, batch_first=True)
lstm = nn.LSTM(input_size=1, hidden_size=H, batch_first=True)
with torch.no_grad():
    lstm.bias_ih_l0[H:2 * H].fill_(3.0)

def first_input_grad(layer, steps):
    torch.manual_seed(1)
    x = torch.randn(1, steps, 1, requires_grad=True)
    output, _ = layer(x)
    output[:, -1].sum().backward()
    return x.grad[0, 0].abs().item()

for steps in (10, 50, 100):
    print(f"T={steps:3d}  RNN {first_input_grad(rnn, steps):.1e}  LSTM {first_input_grad(lstm, steps):.1e}")
```

```text
T= 10  RNN 5.8e-03  LSTM 9.4e-02
T= 50  RNN 1.0e-11  LSTM 2.7e-02
T=100  RNN 1.3e-22  LSTM 4.5e-02
```

The vanilla RNN's gradient for the first input collapses to about 10⁻²² at 100 steps. The LSTM keeps it around 10⁻² so the first input can still be learned from. PyTorch packs the gate biases in the order input forget candidate output so H:2H is the forget gate slice.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Google's 2016 neural machine translation system (GNMT) used an 8 layer LSTM encoder and an 8 layer LSTM decoder with attention. Google also reported in 2015 that LSTM acoustic models trained with CTC made voice search faster and more accurate.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that creates an LSTM layer in PyTorch counts its parameters against a vanilla RNN and then rebuilds the same computation by hand from the equations in section 3.2.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
D, H = 1, 8
lstm = nn.LSTM(input_size=D, hidden_size=H, batch_first=True)
rnn = nn.RNN(input_size=D, hidden_size=H, batch_first=True)

count = lambda m: sum(p.numel() for p in m.parameters())
print("RNN parameters:", count(rnn))
print("LSTM parameters:", count(lstm))

sequence = torch.rand(1, 10, D)
output, (h_n, c_n) = lstm(sequence)
print("output:", tuple(output.shape), "h_n:", tuple(h_n.shape), "c_n:", tuple(c_n.shape))

W_ih, W_hh = lstm.weight_ih_l0, lstm.weight_hh_l0
b = lstm.bias_ih_l0 + lstm.bias_hh_l0
h = torch.zeros(H)
c = torch.zeros(H)
for t in range(sequence.size(1)):
    gates = W_ih @ sequence[0, t] + W_hh @ h + b
    i, f, g, o = gates.chunk(4)
    i, f, g, o = torch.sigmoid(i), torch.sigmoid(f), torch.tanh(g), torch.sigmoid(o)
    c = f * c + i * g
    h = o * torch.tanh(c)

print("manual LSTM matches nn.LSTM:", torch.allclose(h, h_n[0, 0], atol=1e-6) and torch.allclose(c, c_n[0, 0], atol=1e-6))
```

```text
RNN parameters: 88
LSTM parameters: 352
output: (1, 10, 8) h_n: (1, 1, 8) c_n: (1, 1, 8)
manual LSTM matches nn.LSTM: True
```

### 7.2 Code explanation

- nn.LSTM returns output and a tuple (h_n c_n). The vanilla RNN returns only h_n.
- output holds h_t for every step. h_n and c_n hold the final hidden and cell states with shape (layers batch H).
- PyTorch stacks the four weight blocks in one matrix in the order input forget candidate output so chunk(4) splits them.
- The manual loop applies sigmoid to the three gates and tanh to the candidate then updates c and h and matches nn.LSTM exactly.

### 7.3 Best coding practices

- Use nn.LSTM rather than a hand written loop since it runs fused cuDNN kernels on GPU.
- Pass and receive the state as a tuple (h c) and reset both for each new sequence.
- Set the forget gate bias to 1 or more at initialisation (Keras does this by default with unit_forget_bias=True) so the cell remembers by default early in training.
- Still clip gradient norms because LSTMs can explode.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch: nn.LSTM and nn.LSTMCell with num_layers bidirectional dropout and proj_size options.
- Keras: keras.layers.LSTM which uses cuDNN automatically when its defaults are kept.
- JAX with Flax: an LSTM cell scanned over time.
- Forecasting libraries such as GluonTS and PyTorch Forecasting ship LSTM based models like DeepAR.

### 8.2 Frameworks

Every major deep learning framework provides an optimised LSTM layer. The default settings matter because changing activations or adding recurrent dropout can turn off the fast cuDNN path.

### 8.3 Tools

Plot the gate activations and the cell state over time for a few inputs. Forget gate values near 1 for long stretches show the cell is holding information. Karpathy Johnson and Fei-Fei (2015) used this approach to find LSTM cells that track quotes and line length in text.

### 8.4 When to use each

Use LSTM when a recurrent model must learn dependencies longer than about 10 to 20 steps. Try GRU when you want fewer parameters. Use transformers for large text tasks where parallel training over the whole sequence matters.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Additive cell state updates keep gradients alive over hundreds of steps instead of about 10 to 20.
- Gates learn what to keep and what to forget from data.
- Mature fast implementations in every framework.
- Works naturally on streaming data with constant memory per step.

### 9.2 Drawbacks

- About 4 times the parameters and compute of a vanilla RNN with the same hidden size.
- Still sequential over time so training cannot be parallelised across steps the way transformers can.
- Still needs gradient clipping because exploding gradients can happen.
- Harder to interpret and to write from scratch than a vanilla RNN.

### 9.3 Trade-offs

LSTM trades about 4 times more compute per step for far better long range memory. That trade made it the default recurrent cell for years. Transformers later traded sequential processing for full parallelism and attention over all positions.

### 9.4 Common mistakes

- Confusing h_n and c_n or passing only h when the layer expects the tuple (h c).
- Expecting the LSTM to fix exploding gradients and skipping clipping.
- Leaving the forget gate bias at zero in a hand written LSTM so it forgets quickly early in training.
- Using a vanilla RNN for tasks that clearly need long range memory.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice for recurrent models is an LSTM or GRU with gradient clipping forget bias initialised to 1 dropout between stacked layers and the framework's fused implementation.

### 10.2 Optimization techniques

Stack 2 to 4 layers for harder tasks use bidirectional LSTMs when the whole sequence is available at once and use pack_padded_sequence for batches of different lengths.

### 10.3 Performance recommendations

Try GRU later in this module as a smaller alternative and compare on your validation set. Neither is better on every task.

---

## 11. Real Company Usage

### 11.1 Google

Google's 2015 voice search update used LSTM acoustic models and its 2016 GNMT translation system used deep LSTM encoders and decoders. Google later moved these products to transformer based models.

### 11.2 OpenAI

OpenAI's 2017 sentiment neuron work (Radford and others) trained a multiplicative LSTM with 4,096 units on Amazon product reviews and found a single unit that tracked sentiment.

### 11.3 Microsoft

Microsoft Research's 2016 conversational speech recognition system that reported human parity on the Switchboard benchmark combined convolutional and bidirectional LSTM acoustic models with LSTM language models.

### 11.4 Amazon

Amazon's DeepAR forecasting model (Salinas and others 2017) which is offered as a built in SageMaker algorithm is built on stacked LSTM layers.

### 11.5 Production architecture

Today LSTMs are mainly found in forecasting streaming speech and on device models where their constant memory per step is an advantage. Large language tasks moved to transformers from 2018 onwards.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a long range memory task and compare a vanilla RNN and an LSTM on it with the same training budget.

### 12.2 Step-by-step implementation

1. Create sequences where the label is the sign of the first value and the rest is noise. Try lengths 20 50 and 100.
2. Train a vanilla RNN and an LSTM with the same hidden size optimiser and gradient clipping.
3. Record test accuracy and training time for each length.
4. Repeat the LSTM with forget gate bias 0 and 1 and compare.
5. Plot the forget gate values over time for a correct LSTM prediction.

### 12.3 Production-ready approach

For production use nn.LSTM with clipping forget bias initialisation and packed sequences and keep a GRU and a small transformer as baselines to compare against.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are unpacking output h = lstm(x) instead of output (h c) = lstm(x) carrying (h c) across unrelated sequences and using output[:, -1] with padded sequences where the last real step is earlier.

### 13.2 Debugging techniques

Compare one step of your model against the manual equations as in section 7.1. Check that both h and c are reset or detached where you expect. Plot gate values to see if the forget gate is stuck near 0 (forgets everything) or near 1 (never updates).

### 13.3 Monitoring

Monitor the gradient norm the mean forget gate value and validation loss by sequence length during training.

### 13.4 Logging

Log hidden size number of layers bidirectional dropout forget bias initialisation and clipping threshold for every run.

### 13.5 Security

There are no security concerns unique to LSTM. In streaming systems keep each user's (h c) state separate and delete it at the end of a session.

### 13.6 Cost optimization

An LSTM costs about 4 times a vanilla RNN and about 4/3 of a GRU with the same hidden size. If a GRU or a smaller hidden size reaches the same validation score use it.

---

## 14. Summary

### 14.1 Key takeaways

- LSTM adds a cell state c_t alongside the hidden state h_t.
- Three sigmoid gates (forget input output) and a tanh candidate control c_t = f_t ⊙ c_(t-1) + i_t ⊙ g_t and h_t = o_t ⊙ tanh(c_t).
- The additive cell path lets gradients flow back over long ranges which greatly reduces vanishing gradients.
- It has about 4 times the parameters of a vanilla RNN and still needs gradient clipping.

### 14.2 Important points to remember

- LSTM manages two states (h c) while a vanilla RNN has only h.
- PyTorch orders the gate blocks as input forget candidate output.
- The next lesson covers the forget gate the gate that decides what to drop from the cell state.

### 14.3 Quick revision

LSTM adds a cell state updated by addition and three gates that decide what to forget what to write and what to reveal. This lets gradients and information survive over long sequences at about 4 times the cost of a vanilla RNN. The next lesson covers the forget gate which decides what old information to drop from the cell state.

