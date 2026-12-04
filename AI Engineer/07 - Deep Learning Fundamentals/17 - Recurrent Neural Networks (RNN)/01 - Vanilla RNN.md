# Vanilla RNN

*AI Engineer › Deep Learning Fundamentals › Recurrent Neural Networks (RNN)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/vanilla-rnn

The previous module covered sequence data time steps and the encoder decoder pattern. This module opens the box and shows the layer that first made those ideas trainable: the vanilla RNN which is the original and simplest recurrent neural network design.

![Current input combined with the previous hidden state to produce a new hidden state and output](../images/vanilla-rnn/1785843667888-636806398.png)

*This is exactly what a vanilla RNN does: it combines the current input with memory from the previous step at every point in the sequence.*

---

## 1. Introduction

### 1.1 What is it?

A vanilla RNN (also called a simple RNN or an Elman network after Jeffrey Elman who described it in 1990) is a neural network layer that reads a sequence one time step at a time. At every step it mixes the current input with a small memory vector from the previous step and writes out an updated memory. That memory vector is called the hidden state.

### 1.2 Why does it exist?

A fully connected layer from the earlier modules expects a fixed number of inputs. A sentence can have 4 words or 40 and a sensor stream can run for any length. Feeding such data into a fixed layer means padding or chopping it and the layer still has no idea that word 3 comes after word 2. A vanilla RNN fixes both problems by applying one small step again and again in order so the same weights handle any length and every step can see a summary of what came before.

### 1.3 Why should you learn it?

Every modern recurrent model is a variation of this one equation. Once you understand what the vanilla RNN does and exactly where it breaks you will understand why LSTM and GRU in the next module add gates and why attention and transformers later removed recurrence altogether. Interviewers also love asking candidates to write the RNN update from memory.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Reading a story one sentence at a time while keeping a running mental summary of the plot so far rather than forgetting everything after each sentence is exactly how a vanilla RNN processes a sequence carrying forward memory as it goes.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants to process sentences of varying length using the same model without needing a separate network for every possible sentence length. Vanilla RNNs solve this by reusing the same small processing step for every time step regardless of sequence length.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without recurrence you would need a separate input slot for every position in the longest possible sequence. The model would learn a different weight for word 1 and word 20 and could not reuse what it learned about one position at another. The RNN shares one set of weights across all positions which keeps the parameter count small and lets the model generalise across positions.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Vanilla RNN | The original basic recurrent neural network design |
| Recurrence | Reusing the same processing step repeatedly across time steps |
| Hidden state | The memory carried forward from one time step to the next covered in the next lesson |

### 3.2 Fundamental principles

The whole layer is one update rule applied at every step: h_t = tanh(W_xh · x_t + W_hh · h_(t-1) + b). The current input goes through W_xh. The previous memory goes through W_hh. The two results are added with a bias and squashed by tanh so every value stays between -1 and 1. If you need a prediction at that step a separate output layer reads it: y_t = W_hy · h_t + b_y.

![Processing the current time step's input combining it with memory from previous steps and passing this updated memory forward to the next step](../images/vanilla-rnn/1785769200690-259469489.png)

*This loop of read input then update memory then pass it on is the entire mechanism behind a vanilla RNN.*

### 3.3 Important components

- The recurrent step: one small calculation (two matrix products a bias and tanh) reused at every time step.
- The hidden state: the memory vector carried from one step to the next. The next lesson covers it in depth.
- Shared weights: W_xh W_hh and the bias are the same learnable parameters at every time step so the parameter count does not grow with sequence length.
- An optional output layer: a linear layer that turns h_t into a prediction either at every step or only at the last step.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start with h_0 set to all zeros before the first input arrives.
> - At step t compute W_xh · x_t and W_hh · h_(t-1) using the shared weights.
> - Add the two results and the bias then apply tanh to get h_t.
> - Optionally pass h_t through an output layer to get y_t.
> - Hand h_t to step t+1 and repeat until the sequence ends.

### 4.2 Internal processing

Internally nothing changes between steps except the input and the memory. For an input size of D and a hidden size of H the layer holds W_xh of shape H×D and W_hh of shape H×H plus a bias. PyTorch actually keeps two biases (b_ih and b_hh) and adds both which is mathematically the same as one bias. A layer with D = 1 and H = 8 therefore has 8 + 64 + 8 + 8 = 88 parameters whether the sequence is 5 steps long or 5,000.

### 4.3 Data flow

Data flows in two directions at once. Each input x_t flows upward into the hidden state at its own step. The hidden state flows sideways from step t to step t+1. Because each step needs the previous hidden state the steps must run in order which is why RNNs cannot process the positions of one sequence in parallel the way transformers can.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A regular fully connected layer expects a fixed size input but sequences can be any length. The RNN solves this by reusing the same small step repeatedly so the number of weights is fixed while the number of steps follows the data.

![A regular fully connected layer expecting a fixed-size input sequences being able to be any length and RNN solving this by reusing the same small step repeatedly](../images/vanilla-rnn/1785769202540-953354381.png)

*This reuse of the same step across any sequence length is exactly what makes RNNs naturally suited to variable-length sequence data.*

### 5.2 Component interaction

- In the encoder decoder architecture from the previous module an RNN can play both roles: the encoder RNN reads the input and its final hidden state becomes the context for the decoder RNN.
- The hidden state from the next lesson is the memory that a vanilla RNN updates at every step.
- Unrolling and backpropagation through time later in this module explain how the loop is trained.
- LSTM and GRU in the next module replace the single tanh update with gated updates to fix the long sequence problems of this design.

### 5.3 Scalability considerations

Parameters do not grow with sequence length but compute time does. A sequence of T steps needs T sequential updates so a 1,000 step sequence takes roughly 1,000 times as long as one step and cannot be spread across GPU cores along time. Very long sequences also expose the vanishing and exploding gradient problems covered later in this module.

### 5.4 Where it fits in production

Vanilla RNNs are rarely used directly in modern production. LSTM and GRU replaced them for most sequence tasks and transformers later replaced recurrence for most language work. You still meet the vanilla RNN in tiny on device models in teaching code and as the baseline in research papers.

---

## 6. Examples

### 6.1 Beginner example

Trace a vanilla RNN with a 1 number input and a 2 number hidden state over the sequence 1 2 3 using hand picked weights. At t = 0 the memory is zero so h_0 is just tanh([0.5 -0.3] + [0.0 0.1]) = tanh([0.5 -0.2]) = [0.4621 -0.1974]. The code below repeats this for every step so you can check each number.

```python
import numpy as np

W_xh = np.array([[0.5], [-0.3]])
W_hh = np.array([[0.1, 0.4], [-0.2, 0.3]])
b_h = np.array([0.0, 0.1])

h = np.zeros(2)
for t, x in enumerate([1.0, 2.0, 3.0]):
    h = np.tanh(W_xh @ np.array([x]) + W_hh @ h + b_h)
    print(f"t={t} x={x} h={np.round(h, 4)}")
```

```text
t=0 x=1.0 h=[ 0.4621 -0.1974]
t=1 x=2.0 h=[ 0.7475 -0.5728]
t=2 x=3.0 h=[ 0.873 -0.808]
```

Notice how the first value keeps growing towards 1 and the second towards -1. tanh keeps both inside -1 to 1 no matter how big the inputs get.

### 6.2 Intermediate example

Train a small vanilla RNN to predict the next point of a sine wave from the previous 10 points. The model reads the window one step at a time and a linear layer turns the final hidden state into a single prediction.

```python
import torch
import torch.nn as nn

torch.manual_seed(42)

t = torch.linspace(0, 20, 400)
wave = torch.sin(t)
window = 10
X = torch.stack([wave[i:i + window] for i in range(len(wave) - window)]).unsqueeze(-1)
y = wave[window:].unsqueeze(-1)

class NextValueRNN(nn.Module):
    def __init__(self):
        super().__init__()
        self.rnn = nn.RNN(input_size=1, hidden_size=16, batch_first=True)
        self.head = nn.Linear(16, 1)

    def forward(self, x):
        output, h_n = self.rnn(x)
        return self.head(h_n[-1])

model = NextValueRNN()
optimizer = torch.optim.Adam(model.parameters(), lr=0.01)
loss_fn = nn.MSELoss()

for epoch in range(1, 201):
    optimizer.zero_grad()
    loss = loss_fn(model(X), y)
    loss.backward()
    optimizer.step()
    if epoch % 50 == 0:
        print(f"epoch {epoch} loss {loss.item():.4f}")

print("final loss below 0.01:", loss.item() < 0.01)
```

```text
epoch 50 loss 0.0022
epoch 100 loss 0.0003
epoch 150 loss 0.0002
epoch 200 loss 0.0001
final loss below 0.01: True
```

Exact loss values can differ slightly across PyTorch versions and hardware but the loss should fall well below 0.01. A 10 step window is short enough for a vanilla RNN to learn easily.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Tomas Mikolov's RNNLM (2010) used a simple Elman style recurrent network as a language model and beat the n-gram models used in speech recognition at the time. It was one of the first strong results for neural language models before LSTMs and later transformers took over.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example using a vanilla RNN in PyTorch. It also rebuilds the same computation with a manual loop to prove that nn.RNN is just the update rule from section 3.2.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)

rnn = nn.RNN(input_size=1, hidden_size=8, batch_first=True)
sequence = torch.rand(1, 5, 1)
output, final_hidden = rnn(sequence)

print("Output shape (all time steps):", output.shape)
print("Final hidden state shape:", final_hidden.shape)
print("Last output equals final hidden:", torch.allclose(output[:, -1, :], final_hidden[0]))

W_ih, W_hh = rnn.weight_ih_l0, rnn.weight_hh_l0
b_ih, b_hh = rnn.bias_ih_l0, rnn.bias_hh_l0
h = torch.zeros(8)
for t in range(sequence.shape[1]):
    h = torch.tanh(W_ih @ sequence[0, t] + b_ih + W_hh @ h + b_hh)
print("Manual loop matches nn.RNN:", torch.allclose(h, final_hidden[0, 0], atol=1e-6))
```

```text
Output shape (all time steps): torch.Size([1, 5, 8])
Final hidden state shape: torch.Size([1, 1, 8])
Last output equals final hidden: True
Manual loop matches nn.RNN: True
```

### 7.2 Code explanation

- nn.RNN applies h_t = tanh(W_ih · x_t + b_ih + W_hh · h_(t-1) + b_hh) at every time step. tanh is the default nonlinearity and you can pass nonlinearity='relu' instead.
- batch_first=True means tensors are shaped (batch time features) so the input here is 1 sequence of 5 steps with 1 feature each.
- output holds h_t for every step with shape (1 5 8). final_hidden holds only the last step with shape (num_layers batch hidden) = (1 1 8).
- For a single layer single direction RNN the last row of output equals final_hidden which the allclose check confirms.
- The manual loop uses the layer's own weights weight_ih_l0 and weight_hh_l0 and gets the same answer.

### 7.3 Best coding practices

- Use the framework's built in nn.RNN rather than a Python loop because it runs optimised kernels.
- Be explicit about batch_first so you do not mix up the batch and time dimensions.
- Use the last hidden state for sequence level tasks like classification and the full output for per step tasks like tagging.
- Prefer LSTM or GRU from the next module for real tasks since vanilla RNNs struggle with long range patterns.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch: torch.nn.RNN for whole sequences and torch.nn.RNNCell when you want to write the time loop yourself.
- TensorFlow and Keras: keras.layers.SimpleRNN with return_sequences and return_state options.
- JAX with Flax: a simple RNN cell that you scan over time.
- NumPy: useful for writing a from scratch RNN to understand the maths as in section 6.1.

### 8.2 Frameworks

Every major deep learning framework ships a vanilla RNN layer and a single step cell version. The layer version is faster while the cell version gives you full control of the loop for custom decoders.

### 8.3 Tools

TensorBoard or simple matplotlib heatmaps of the hidden state across time steps help you see what the network remembers. Gradient norm logging per step is the standard way to spot the vanishing and exploding gradient problems covered later in this module.

### 8.4 When to use each

Use a vanilla RNN for learning short sequences of maybe 10 to 20 steps and tiny models where every parameter counts. Use LSTM or GRU from the next module when dependencies span many steps. Use transformers from later modules for large language tasks.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Simple structure with one equation that is easy to understand and debug.
- Handles sequences of any length with the same shared weights.
- Very few parameters which suits small and on device models.
- Processes streaming data naturally because it only needs the current input and the last hidden state.

### 9.2 Drawbacks

- Struggles to remember information from many steps back because gradients shrink as they travel backwards (the vanishing gradient problem later in this module).
- Gradients can also blow up during training (the exploding gradient problem later in this module).
- Steps must run one after another so training on long sequences is slow and hard to parallelise.

### 9.3 Trade-offs

The vanilla RNN's simplicity makes it easy to understand but this same simplicity leads to training difficulties on longer sequences that LSTM and GRU covered in the next module were specifically designed to fix.

### 9.4 Common mistakes

- Using a vanilla RNN for long sequences where the dependency you need is 50 or more steps back.
- Mixing up output and final hidden state or the batch and time dimensions when batch_first is not set.
- Forgetting to reset the hidden state between unrelated sequences so memory leaks from one example into the next.
- Feeding unscaled inputs so tanh saturates near -1 or 1 and learning stalls.

---

## 10. Best Practices

### 10.1 Industry standards

Teams treat the vanilla RNN as a baseline and a teaching tool. For production sequence models they pick LSTM or GRU for small streaming models and transformers for large language and vision tasks.

### 10.2 Optimization techniques

Scale inputs to a small range so tanh does not saturate. Keep sequences short or split long ones into windows. Initialise W_hh carefully (orthogonal initialisation is a common choice) and clip gradients during training.

### 10.3 Performance recommendations

Batch many sequences together and pack variable length sequences with torch.nn.utils.rnn.pack_padded_sequence so padding steps are skipped. Switch to LSTM or GRU when loss stops improving on longer sequences.

---

## 11. Real Company Usage

### 11.1 Google (Keras)

Google's Keras API ships keras.layers.SimpleRNN which is the vanilla RNN described here. It appears in the official Keras and TensorFlow guides on recurrent layers as the first layer readers try.

### 11.2 Meta (PyTorch)

PyTorch which began at Meta provides torch.nn.RNN and torch.nn.RNNCell. The update rule in the PyTorch documentation is exactly the one in section 3.2 with tanh or ReLU as the nonlinearity.

### 11.3 Research history

Jeffrey Elman's 1990 paper Finding Structure in Time introduced the simple recurrent network. Tomas Mikolov's RNNLM in 2010 used it for language modelling and Andrej Karpathy's widely shared min-char-rnn script (2015) trains a character level vanilla RNN in about 100 lines of NumPy.

### 11.4 Production architecture

In practice vanilla RNNs show up as baselines and in very small streaming models. Production sequence systems at large companies moved to LSTM and GRU around 2014 to 2016 and then to transformer based models from 2017 onwards.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train the sine wave model from section 6.2 with input windows of 10 steps and then with a task that needs memory from far back (for example predicting the first value of a 100 step window from the full window). Compare how well the vanilla RNN does in each case.

### 12.2 Step-by-step implementation

1. Build the NextValueRNN model from section 6.2.
2. Train it on 10 step windows and record the final loss.
3. Create a task where the target is the value at the start of a long window (try 10 then 50 then 100 steps).
4. Train an identical model on each window length and plot final loss against window length.
5. Repeat with nn.LSTM in place of nn.RNN after the next module and compare.

### 12.3 Production-ready approach

For a production model start with a vanilla RNN only as a quick baseline. Then move to LSTM or GRU with gradient clipping packed sequences and a validation set split by time.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bugs are shape bugs: forgetting batch_first so time and batch are swapped and reading output when you needed final_hidden. Another common bug is carrying the hidden state across unrelated batches so the model sees memory it should not have.

### 13.2 Debugging techniques

Print tensor shapes at every stage. Compare a manual loop with nn.RNN on one example as in section 7.1. Log the gradient norm each step: values near zero mean vanishing gradients and huge values mean exploding gradients.

### 13.3 Monitoring

Track validation loss broken down by sequence length. A vanilla RNN that does well on short inputs but badly on long ones has hit its memory limit.

### 13.4 Logging

Log sequence length gradient norm and loss together for each batch so you can tie a training problem to the inputs that caused it.

### 13.5 Security

There are no security concerns unique to vanilla RNNs. The usual model risks apply: validate input lengths so one huge sequence cannot tie up the server and do not train on data you are not allowed to use.

### 13.6 Cost optimization

Vanilla RNNs are cheap in parameters but slow on long sequences because steps run one by one. If accuracy matters an LSTM or GRU costs only 3 to 4 times the parameters and usually trains far better.

---

## 14. Summary

### 14.1 Key takeaways

- A vanilla RNN computes h_t = tanh(W_xh · x_t + W_hh · h_(t-1) + b) at every time step.
- It reuses the same shared weights at every step so it handles any sequence length with a fixed parameter count.
- Its steps run in order so it cannot be parallelised across time.
- It struggles with long range dependencies which LSTM and GRU later fix.

### 14.2 Important points to remember

- Vanilla RNNs are mostly used for education today not production.
- Hidden state covered in the next lesson is the key memory mechanism.
- The next lesson covers hidden state the memory that actually flows through the recurrent loop.

### 14.3 Quick revision

A vanilla RNN reads a sequence one step at a time and updates its memory with h_t = tanh(W_xh · x_t + W_hh · h_(t-1) + b) using the same weights at every step. It is simple and small but slow on long sequences and poor at long range memory. The next lesson covers the hidden state the memory that flows through this recurrent loop.

