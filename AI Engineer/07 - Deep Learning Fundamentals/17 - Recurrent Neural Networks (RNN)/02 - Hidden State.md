# Hidden State

*AI Engineer › Deep Learning Fundamentals › Recurrent Neural Networks (RNN)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/hidden-state

The previous lesson introduced the vanilla RNN and its update rule h_t = tanh(W_xh · x_t + W_hh · h_(t-1) + b). This lesson zooms in on the h in that equation. The hidden state is the memory that flows through the recurrent loop carrying a running summary of everything the network has read so far.

![A hidden state at time one carried forward into the hidden state at time two](../images/hidden-state/1785843669615-697040335.png)

*This is exactly what the hidden state is: the memory an RNN carries forward from one time step to the next.*

---

## 1. Introduction

### 1.1 What is it?

The hidden state is a vector of H numbers (H is the hidden size you choose such as 64 or 256) that a recurrent network rewrites at every time step. After step t it is called h_t and it is the network's compressed summary of inputs x_1 to x_t.

### 1.2 Why does it exist?

A layer with no memory treats every input on its own. The hidden state exists so that the network can use information from earlier time steps when it reads later ones. It is the only path through which step 1 can influence step 50.

### 1.3 Why should you learn it?

Almost every RNN bug and design decision comes back to the hidden state: what shape it has when to reset it when to carry it forward and why it forgets. Understanding it also makes LSTM and GRU in the next module easy because they are just smarter ways of updating this same vector.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Keeping a running mental note while reading a mystery novel updating your understanding of the plot after every new chapter is exactly like updating a hidden state at every time step of a sequence. Each new chapter combines with everything you already knew.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a model to detect fraud across a sequence of transactions needs the model to remember earlier suspicious transactions when evaluating later ones. Hidden state provides exactly this kind of persistent memory across the sequence.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a hidden state a recurrent network would just be the same layer applied to each step on its own. It would score transaction 10 with no idea that transactions 3 and 7 were suspicious which defeats the purpose of reading data as a sequence.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Hidden state h_t | A vector of H numbers summarising inputs x_1 to x_t |
| Hidden size H | The length of the hidden state vector. A hyperparameter you choose |
| Initial hidden state h_0 | The starting memory. Usually all zeros |
| Final hidden state h_T | The hidden state after the last step. Often used as a summary of the whole sequence |
| Output vs h_n (PyTorch) | output holds h_t for every step of the last layer. h_n holds only the last step for every layer and direction |

### 3.2 Fundamental principles

At each time step the new hidden state is a function of two things only: the current input and the previous hidden state. In a vanilla RNN that function is h_t = tanh(W_xh · x_t + W_hh · h_(t-1) + b). Because h_(t-1) already summarises everything before it h_t ends up summarising the whole prefix x_1 to x_t. tanh keeps every value between -1 and 1 so the memory cannot grow without limit.

![At each time step combining new input with the existing hidden state producing an updated hidden state and this becoming a running summary of everything seen so far](../images/hidden-state/1785769394456-864117879.png)

*This continuously updated running summary is precisely what gives a recurrent network its memory of the sequence.*

### 3.3 Important components

- The hidden state vector h_t holding the network's current summary of the sequence.
- The update rule that combines x_t and h_(t-1) using the shared weights W_xh and W_hh.
- The initial hidden state h_0 which is usually zeros and sometimes a learned vector.
- The final hidden state h_T which is often fed to a classifier or used as the context for a decoder in the encoder decoder pattern from the previous module.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Set h_0 to all zeros (PyTorch does this for you if you pass no hidden state).
> - At step t multiply x_t by W_xh and h_(t-1) by W_hh.
> - Add the two results and the bias then apply tanh to get h_t.
> - Use h_t for an output at this step if the task needs one.
> - Pass h_t on as the previous state for step t+1 and repeat.

### 4.2 Internal processing

Internally the weights stay fixed while one sequence is processed and only the hidden state changes. For a hidden size of H the hidden to hidden matrix W_hh is H×H so doubling H roughly quadruples that part of the compute. In PyTorch the hidden state tensor has shape (num_layers × num_directions batch H) even when batch_first=True.

### 4.3 Data flow

The hidden state flows sideways from step to step while inputs flow upward into it. Information from an early input reaches a late step only by surviving many repeated multiplications by W_hh and many tanh squashes. That is why old information fades in a vanilla RNN as the example in section 6.1 shows.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Weights represent what the network learned from all of its training data and they are fixed after training. The hidden state represents what the network has seen in this one sequence and it is rebuilt from h_0 for every new sequence. Two different kinds of information are at play.

![Weights representing what the network learned overall hidden state representing what the network has seen so far in this specific sequence and these being two different kinds of information at play](../images/hidden-state/1785769395909-775346693.png)

*This distinction between learned weights and per-sequence hidden state is essential for correctly understanding how recurrent networks actually work.*

### 5.2 Component interaction

- The hidden state is the memory that the vanilla RNN from the previous lesson updates at every step.
- Unrolling in the next lesson draws one copy of the network per time step with the hidden state as the arrow between copies.
- Backpropagation through time later in this module sends gradients back along that same hidden state path.
- LSTM in the next module splits memory into a hidden state and a separate cell state and GRU keeps one hidden state but updates it through gates.

### 5.3 Scalability considerations

Hidden size is the main capacity knob. Typical values range from 32 for tiny streaming models to 1,024 or more for large speech and translation LSTMs. Stacking layers (num_layers) gives each layer its own hidden state and a bidirectional RNN keeps one hidden state per direction.

### 5.4 Where it fits in production

In production you decide whether hidden state is reset per request or carried forward. A sentence classifier resets it for every sentence. A streaming model for live audio or sensor data carries it from one chunk to the next so it never has to re read the past.

---

## 6. Examples

### 6.1 Beginner example

Use a 1 number hidden state with w_x = 0.8 and w_h = 0.5. Feed one spike (1) followed by three zeros. At t = 0 h = tanh(0.8) = 0.6640. After that the input is zero so each step only keeps half of the old memory before tanh.

```python
import math

w_x, w_h, b = 0.8, 0.5, 0.0
h = 0.0
for t, x in enumerate([1.0, 0.0, 0.0, 0.0]):
    h = math.tanh(w_x * x + w_h * h + b)
    print(f"t={t} x={x} h={h:.4f}")
```

```text
t=0 x=1.0 h=0.6640
t=1 x=0.0 h=0.3203
t=2 x=0.0 h=0.1588
t=3 x=0.0 h=0.0792
```

The memory of the spike roughly halves at every step. After 10 such steps it would be close to zero. This is the fading memory that later lessons on the vanishing gradient problem and the LSTM forget gate deal with.

### 6.2 Intermediate example

Check the shapes of the hidden state for a stacked bidirectional RNN and carry hidden state across chunks of a stream. Calling .detach() between chunks keeps the memory values but stops gradients from flowing back into earlier chunks which is the idea behind truncated backpropagation through time later in this module.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)

deep = nn.RNN(input_size=3, hidden_size=16, num_layers=2, batch_first=True, bidirectional=True)
output, h_n = deep(torch.randn(8, 20, 3))
print("output:", tuple(output.shape))
print("h_n:", tuple(h_n.shape))

rnn = nn.RNN(input_size=3, hidden_size=16, batch_first=True)
stream = torch.randn(1, 30, 3)

h = None
for chunk in stream.split(10, dim=1):
    out, h = rnn(chunk, h)
    h = h.detach()

_, h_full = rnn(stream)
print("chunked stream equals full pass:", torch.allclose(h, h_full, atol=1e-6))
```

```text
output: (8, 20, 32)
h_n: (4, 8, 16)
chunked stream equals full pass: True
```

output has 32 features per step because the two directions are joined. h_n has 4 rows because 2 layers × 2 directions each keep their own hidden state.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Streaming speech recognisers built on recurrent networks carry the hidden state from one short audio frame to the next so the model can transcribe live speech without waiting for the sentence to end. Google described this kind of LSTM based acoustic model for voice search in 2015.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that feeds a sequence one step at a time while passing the hidden state in and out then checks the result against a single call on the whole sequence.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
rnn = nn.RNN(input_size=1, hidden_size=4, batch_first=True)
sequence = torch.tensor([[[1.0], [2.0], [3.0]]])

hidden = torch.zeros(1, 1, 4)
for t in range(sequence.size(1)):
    current_input = sequence[:, t:t+1, :]
    output, hidden = rnn(current_input, hidden)
    print(f"after step {t}:", hidden.detach().squeeze().numpy().round(4))

full_output, full_hidden = rnn(sequence)
print("step by step equals one call:", torch.allclose(hidden, full_hidden))
print("hidden shape (layers, batch, size):", tuple(full_hidden.shape))
```

```text
after step 0: [ 0.097   0.6269 -0.0616 -0.4282]
after step 1: [-0.0102  0.8126 -0.6184 -0.4655]
after step 2: [ 0.0223  0.9087 -0.7739 -0.5655]
step by step equals one call: True
hidden shape (layers, batch, size): (1, 1, 4)
```

### 7.2 Code explanation

- hidden starts as zeros with shape (1 1 4) meaning 1 layer 1 sequence in the batch and 4 hidden values.
- Each call passes the previous hidden state in and gets the updated one back exactly like the update rule in section 3.2.
- The printed values change at every step because each one summarises the inputs seen up to that point.
- Running the whole sequence in one call without passing a hidden state starts from zeros and gives the same final hidden state.

### 7.3 Best coding practices

- Reset the hidden state (pass None or zeros) at the start of each independent sequence.
- Detach the hidden state when you carry it across batches so the computation graph does not grow forever.
- Remember that the hidden state shape does not follow batch_first. It is always (layers × directions batch H).
- Tune the hidden size on a validation set rather than picking the largest value that fits in memory.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch: nn.RNN nn.LSTM and nn.GRU accept an optional initial hidden state and return the final one. LSTM returns a pair (h_n c_n).
- Keras: recurrent layers take return_state=True to return the final state and stateful=True to carry state across batches automatically.
- NumPy: a from scratch loop as in section 6.1 is the clearest way to see the hidden state change.

### 8.2 Frameworks

Frameworks manage the hidden state inside the layer when you pass a whole sequence. You only handle it yourself when you stream data in chunks write a custom decoder loop or need to start from a non zero state.

### 8.3 Tools

Plot each hidden unit across time as a heatmap to see which units react to which inputs. Karpathy's 2015 char-rnn analysis found individual LSTM units that tracked things like quote marks and line length which is a good example of what such plots can reveal.

### 8.4 When to use each

Reset the hidden state for independent items like separate sentences or separate customers. Carry it forward when consecutive chunks are parts of one long stream such as live audio or one user's ongoing session.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gives a recurrent network memory across a sequence.
- Fixed size regardless of how long the sequence is so memory use per sequence stays constant.
- Makes streaming easy: you only need the current input and the last hidden state to continue.

### 9.2 Drawbacks

- A fixed size vector must squeeze in everything so detail from long sequences gets lost.
- In a vanilla RNN old information fades quickly because it is multiplied by W_hh and squashed by tanh at every step.
- The hidden state is hard to interpret directly because each unit usually mixes several features.

### 9.3 Trade-offs

A larger hidden state can hold more but W_hh grows with the square of the hidden size so compute and memory rise quickly and the model can overfit small datasets.

### 9.4 Common mistakes

- Carrying the hidden state across unrelated sequences or batches so one example leaks into the next.
- Carrying it across batches without .detach() so memory use and backward time grow with every batch.
- Assuming h_n follows batch_first and indexing the wrong dimension.
- Using output[:, -1] as the sequence summary for a bidirectional RNN where the backward direction's summary sits at position 0.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is to start every independent sequence from a zero hidden state during both training and inference and to only carry state forward on purpose for streaming use cases.

### 10.2 Optimization techniques

Treat hidden size as a hyperparameter and try values like 64 128 and 256. Use dropout between stacked layers (the dropout argument of nn.RNN) rather than inside the recurrent connection.

### 10.3 Performance recommendations

When a vanilla RNN's hidden state cannot hold information long enough move to LSTM or GRU from the next module rather than just making the hidden state larger.

---

## 11. Real Company Usage

### 11.1 Google

Google's 2015 voice search update used recurrent LSTM acoustic models whose hidden state carries context across audio frames. Its 2016 neural machine translation system (GNMT) used stacked LSTM encoder and decoder hidden states.

### 11.2 Meta (PyTorch)

PyTorch which began at Meta defines the hidden state API most readers will use: every recurrent layer takes an optional h_0 and returns h_n with the shape rules in section 7.2.

### 11.3 Amazon

Amazon's DeepAR forecasting model (Salinas and others 2017) offered in SageMaker is an autoregressive recurrent network. Its hidden state summarises a product's sales history before it forecasts future demand.

### 11.4 Production architecture

Recurrent production systems separate two cases. Request based models reset the hidden state per input. Streaming models keep the latest hidden state per user or per device between calls. Transformer models replaced the hidden state with attention over all past tokens which is why later modules talk about a KV cache instead.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a small RNN to classify whether a sequence of numbers contains a spike and plot its hidden state over time for sequences with and without the spike.

### 12.2 Step-by-step implementation

1. Generate sequences of 20 random small values and put a large spike in half of them at a random position.
2. Train an nn.RNN with hidden size 8 and a linear head on the final hidden state.
3. Feed a few test sequences and record the full output tensor which holds h_t for every step.
4. Plot each hidden unit over time as a heatmap.
5. Compare spike and no spike sequences and note how long the spike stays visible in the hidden state.

### 12.3 Production-ready approach

A production ready approach writes down the hidden state policy explicitly: when it is reset how it is stored for streaming users and when it is detached during training.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The classic bug is carrying the hidden state over between unrelated sequences so information leaks from one example into another. The second is keeping the graph attached across batches which shows up as RuntimeError: Trying to backward through the graph a second time or steadily rising memory.

### 13.2 Debugging techniques

If a model gives different answers for the same input depending on what came before check whether the hidden state is reset. Compare a step by step loop with a single call as in section 7.1 to confirm the state handling is right.

### 13.3 Monitoring

Monitor the mean absolute value of the hidden state during training. Values stuck near 1 mean tanh is saturated and learning will slow down. Values near 0 for every input mean the network has stopped using memory.

### 13.4 Logging

Log hidden size number of layers direction count and the reset policy with every training run so experiments can be reproduced.

### 13.5 Security

In multi user streaming systems the stored hidden state is derived from a user's data. Keep it per user so one user's state is never used for another and delete it when the session ends.

### 13.6 Cost optimization

Compute for each step grows with the square of the hidden size. Pick the smallest hidden size that reaches your validation target and in streaming systems store only the latest state rather than the whole history.

---

## 14. Summary

### 14.1 Key takeaways

- The hidden state h_t is a fixed size vector summarising inputs x_1 to x_t.
- It is updated at every step from x_t and h_(t-1) using the same weights.
- Weights are learned once while the hidden state is rebuilt for every sequence.
- In a vanilla RNN old information fades quickly from the hidden state.

### 14.2 Important points to remember

- Reset the hidden state between independent sequences and detach it when carrying it across batches.
- In PyTorch h_n has shape (layers × directions batch H) regardless of batch_first.
- The next lesson covers unrolling which draws the hidden state passing across the whole sequence.

### 14.3 Quick revision

The hidden state is the fixed size memory vector that a recurrent network rewrites at every step from the current input and the previous state. It is reset for each new sequence and carried forward on purpose only for streaming. The next lesson covers unrolling which lays out this repeated state passing across an entire sequence.

