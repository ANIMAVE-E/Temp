# RNN Basics

*AI Engineer › PyTorch › Model Building* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/rnn-basics

The previous lesson covered CNN basics for grid data like images. This lesson covers RNN basics. An RNN is built for sequential data. It processes one element at a time and carries a memory forward through the sequence.

![A sequence like a sentence or time series RNN processing it one step at a time carrying memory forward resulting in prediction informed by the whole sequence seen so far](../images/rnn-basics/1785935432262-651713393.png)

*This is exactly what an RNN does: processing a sequence step by step carrying forward memory of everything it has already seen.*

---

## 1. Introduction

### 1.1 What is it?

A recurrent neural network or RNN processes a sequence one element at a time. At every step it combines the new input with a hidden state carried over from the previous step. The hidden state is a vector that acts as the network's running memory of everything it has read so far.

In PyTorch's nn.RNN the update at time step t is h_t = tanh(W_ih x_t + b_ih + W_hh h_(t-1) + b_hh). Here x_t is the input at step t and h_(t-1) is the previous hidden state. W_ih and W_hh are weight matrices and b_ih and b_hh are biases. The first hidden state h_0 is all zeros unless you pass one in. The same weights are reused at every time step. That is why one small RNN can read a sequence of any length.

### 1.2 Why does it exist?

RNNs exist because order matters in sequences such as sentences and time series. An MLP needs a fixed-size input and treats every position as unrelated. A CNN only looks at a small local window. Neither naturally handles order-dependent sequences of varying length.

### 1.3 Why should you learn it?

This builds on the MLP and CNN both covered earlier in this module introducing a third distinct architecture family this one specialized specifically for sequential ordered data.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Understanding a sentence requires remembering the earlier words as you read each new one not just looking at each word in isolation. An RNN gives a model that same kind of forward-carrying memory across a sequence.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An early prototype tried to predict the next word in a sentence using a plain MLP treating each word independently and it performed poorly since it had no memory of the words that came before. Switching to an RNN carrying context forward through the sentence immediately improved predictions significantly.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A CNN covered in the previous lesson is built for spatial grids like images. An RNN instead is built for ordered sequences carrying memory forward useful whenever data like text or time series has a genuine order that matters.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Hidden state | The RNN's running memory updated and carried forward at every step |
| Time step | One position in the sequence like one word or one point in time |
| Sequence length | How many time steps a given input sequence contains |

### 3.2 Fundamental principles

A CNN covered earlier is built for spatial grids like images. An RNN instead is built for ordered sequences carrying memory forward.

Shapes are where most RNN bugs come from. So learn them once. With batch_first=True the input is (batch size, sequence length, input size). nn.RNN returns two tensors. output holds the hidden state at every time step with shape (batch size, sequence length, hidden size). h_n holds only the final hidden state of each layer with shape (number of layers, batch size, hidden size). h_n is not batch first even when batch_first=True.

| Tensor | Shape with batch_first=True | Use it for |
|---|---|---|
| Input x | (batch, seq_len, input_size) | The sequence fed to the RNN |
| output | (batch, seq_len, hidden_size) | Per-step tasks such as tagging every word |
| h_n | (num_layers, batch, hidden_size) | Sequence-level tasks such as classifying a whole review |
| output[:, -1, :] | (batch, hidden_size) | Same as h_n[-1] for a one-direction RNN without padding |

![A CNN covered earlier being built for spatial grids like images compared with an RNN being built for ordered sequences carrying memory forward](../images/rnn-basics/1785935434576-575120393.png)

*This comparison shows exactly why an RNN exists as its own architecture family: sequences need a fundamentally different kind of structure than images do.*

### 3.3 Important components

- The hidden state the RNN's running memory updated at every time step.
- The recurrent connection feeding the hidden state from one step into the computation of the next.
- Time steps the individual positions like words processed one at a time in sequence.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take a sequence like a sentence one element at a time.
> - Combine each new element with the hidden state from the previous step.
> - Update the hidden state to reflect what has been seen so far.
> - The final hidden state summarizes the whole sequence for a prediction.

### 4.2 Internal processing

Inside the layer the input at each step is multiplied by W_ih and the previous hidden state by W_hh. The two results and the biases are added. tanh squashes the sum into the range minus one to one and that becomes the new hidden state. During training PyTorch unrolls this loop over all time steps and backpropagates through it. This is called backpropagation through time. The gradient that reaches early steps has been multiplied by W_hh and the tanh slope once per step. Over many steps it usually shrinks towards zero (vanishing gradients) or sometimes blows up (exploding gradients). That is why a plain RNN forgets information from far back.

![Taking a sequence like a sentence one element at a time combining each new element with the hidden state from the previous step updating the hidden state to reflect what has been seen so far final hidden state summarizes the whole sequence for a prediction](../images/rnn-basics/1785935438498-933853847.png)

*This flow is exactly the practical process behind how an RNN processes a sequence step by step.*

### 4.3 Data flow

Reasons to use an RNN instead of a plain MLP for sequences are clear. It handles sequences of different lengths with the same weights. It carries context forward from earlier steps. It suits text time series audio frames and other ordered data. It also needs only a constant amount of memory per step when processing a stream.

![Why use an RNN instead of a plain MLP for sequences including handling sequences of varying length naturally carrying context forward from earlier steps in the sequence and being well suited to text time series and other ordered data](../images/rnn-basics/1785935443027-808134520.png)

*Recognizing these benefits together is exactly what a developer needs to see why an RNN is the natural fit for genuinely sequential data.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Sequential data needing order-aware processing has an RNN process each step updating a hidden memory state each time. That hidden state carries context forward through the entire sequence producing a final or per-step prediction from the accumulated context.

![Sequential data needing order-aware processing RNN processing each step updating a hidden memory state each time hidden state carrying context forward through the entire sequence final or per-step prediction produced from the accumulated context](../images/rnn-basics/1785935449040-803557744.png)

*This end-to-end view is exactly how an RNN fits into a real problem needing genuinely order-aware processing.*

### 5.2 Component interaction

- The next lesson covers LSTM an improved RNN that remembers longer-range dependencies.
- This builds on the MLP and CNN both covered earlier in this module as a third distinct architecture family.
- Exploding gradients in RNNs are usually controlled with gradient clipping covered in the Model Optimization module.

### 5.3 Scalability considerations

Time steps must be processed in order. So a long sequence cannot be spread across the GPU the way a CNN spreads an image. Training cost grows linearly with sequence length and the vanishing gradient problem limits how far back a plain RNN can learn. LSTM and GRU covered next are designed to fix the memory problem.

### 5.4 Where it fits in production

Production systems use RNN-family architectures for sequential data like text and time series though many modern systems now favor transformers covered later in this module for the largest-scale problems.

---

## 6. Examples

### 6.1 Beginner example

The first example writes the RNN update by hand with nn.RNN's own weights. It prints the hidden state at every step and checks the result against nn.RNN.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
rnn = nn.RNN(input_size=3, hidden_size=4, batch_first=True)
x = torch.randn(1, 5, 3)

h = torch.zeros(1, 4)
for t in range(x.size(1)):
    h = torch.tanh(x[:, t] @ rnn.weight_ih_l0.T + rnn.bias_ih_l0 + h @ rnn.weight_hh_l0.T + rnn.bias_hh_l0)
    print(f"step {t}: hidden state {[round(v, 3) for v in h[0].tolist()]}")

output, h_n = rnn(x)
print("manual loop matches nn.RNN:", torch.allclose(h, h_n[0], atol=1e-6))
```

Output:

```text
step 0: hidden state [-0.831, 0.302, -0.818, 0.037]
step 1: hidden state [-0.24, -0.65, -0.147, -0.351]
step 2: hidden state [0.526, -0.744, -0.395, 0.006]
step 3: hidden state [-0.263, -0.144, -0.594, -0.319]
step 4: hidden state [-0.654, -0.093, -0.847, 0.104]
manual loop matches nn.RNN: True
```

The hidden state changes at every step since each new input is mixed with the previous memory. The final check proves that nn.RNN is exactly this loop. PyTorch simply runs it in optimised code.

### 6.2 Intermediate example

The second example trains an RNN to look at 20 values of a sine wave and predict the next value.

```python
import math
import torch
import torch.nn as nn

torch.manual_seed(0)
t = torch.linspace(0, 8 * math.pi, 400)
wave = torch.sin(t)
window = 20
x = torch.stack([wave[i:i + window] for i in range(len(wave) - window)]).unsqueeze(-1)
y = wave[window:].unsqueeze(-1)


class NextValueRNN(nn.Module):
    def __init__(self):
        super().__init__()
        self.rnn = nn.RNN(input_size=1, hidden_size=16, batch_first=True)
        self.head = nn.Linear(16, 1)

    def forward(self, x):
        output, h_n = self.rnn(x)
        return self.head(output[:, -1])


model = NextValueRNN()
optimizer = torch.optim.Adam(model.parameters(), lr=0.01)
loss_fn = nn.MSELoss()

for epoch in range(1, 101):
    optimizer.zero_grad()
    loss = loss_fn(model(x), y)
    loss.backward()
    optimizer.step()
    if epoch in (1, 25, 50, 100):
        print(f"epoch {epoch:3d}  mse {loss.item():.5f}")

model.eval()
with torch.no_grad():
    last_window = wave[-window:].view(1, window, 1)
    print(f"predicted next value {model(last_window).item():.3f}  true value {math.sin(8 * math.pi + (t[1] - t[0]).item()):.3f}")
```

Output:

```text
epoch   1  mse 0.65573
epoch  25  mse 0.00979
epoch  50  mse 0.00140
epoch 100  mse 0.00026
predicted next value 0.056  true value 0.063
```

The mean squared error falls from about 0.66 to 0.0003 in 100 full-batch steps. The model reads each window in order and uses the last hidden state to make its prediction. The final prediction of 0.056 is close to the true value of 0.063.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team builds an RNN to process customer support chat transcripts sequentially carrying context forward through the conversation to better classify the overall sentiment by the time the conversation ends.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small RNN model that turns a whole sequence into one prediction. The script prints every shape so you can see where each number comes from.

```python
import torch
import torch.nn as nn


class SimpleRNN(nn.Module):
    def __init__(self, input_size, hidden_size, output_size):
        super().__init__()
        self.rnn = nn.RNN(input_size, hidden_size, batch_first=True)
        self.output_layer = nn.Linear(hidden_size, output_size)

    def forward(self, x):
        output, hidden_state = self.rnn(x)
        last_output = output[:, -1, :]
        return self.output_layer(last_output), output, hidden_state


if __name__ == "__main__":
    torch.manual_seed(0)
    model = SimpleRNN(input_size=4, hidden_size=8, output_size=1)
    sequence = torch.rand(2, 5, 4)

    prediction, output, hidden_state = model(sequence)
    print("Input shape:       ", tuple(sequence.shape))
    print("Output shape:      ", tuple(output.shape))
    print("Hidden state shape:", tuple(hidden_state.shape))
    print("Prediction shape:  ", tuple(prediction.shape))
    print("Last output equals final hidden state:", torch.allclose(output[:, -1, :], hidden_state[-1]))
```

Output:

```text
Input shape:        (2, 5, 4)
Output shape:       (2, 5, 8)
Hidden state shape: (1, 2, 8)
Prediction shape:   (2, 1)
Last output equals final hidden state: True
```

### 7.2 Code explanation

- nn.RNN processes the whole sequence and returns output (every step) and hidden_state (the final step of each layer).
- output[:, -1, :] selects the output at the last time step for every sequence in the batch. It summarises the whole sequence.
- The final check shows that for a single-layer one-direction RNN the last output equals hidden_state[-1]. Either can feed the output layer.
- hidden_state has shape (1, 2, 8) with the layer dimension first even though batch_first=True.

### 7.3 Best coding practices

- Use batch_first=True consistently across a project and remember that h_n stays layer first.
- When sequences in a batch have different lengths pad them and use nn.utils.rnn.pack_padded_sequence. Then the RNN stops at each sequence's real end instead of reading padding.
- Clip gradients with torch.nn.utils.clip_grad_norm_ when training RNNs to avoid exploding gradients.
- Consider LSTM or GRU covered next over a basic RNN whenever sequences are longer than a few dozen steps.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing nn.RNN for whole sequences and nn.RNNCell for one step at a time when you need a custom loop.
- TorchText covered in the PyTorch Ecosystem module was the old text toolkit for PyTorch. Its development has stopped. So new projects usually prepare text with Hugging Face tokenizers and datasets instead.

### 8.2 Frameworks

Time series forecasting and speech libraries have long included RNN-family layers. Today most new NLP work uses transformers while small recurrent models remain common in streaming and on-device settings.

### 8.3 Tools

Plotting the hidden state values step by step (as in the first example) is a simple and useful way to see what an RNN is tracking.

### 8.4 When to use each

Use an RNN for genuinely sequential ordered data and a CNN or MLP for spatial or unordered data respectively.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- An RNN handles sequences of varying length naturally unlike a fixed-input MLP.
- It carries context forward from earlier steps useful whenever order genuinely matters.

### 9.2 Drawbacks

- A basic RNN struggles to remember information from far earlier in a long sequence because of vanishing gradients.
- Steps must be computed one after another. So training is slower than fully parallel architectures like CNNs and transformers.
- Gradients can also explode and make training unstable unless they are clipped.

### 9.3 Trade-offs

An RNN trades some computational parallelism for the ability to naturally handle order-dependent variable-length sequences.

### 9.4 Common mistakes

- Using a basic RNN on a very long sequence expecting it to remember information from far earlier that it structurally struggles to retain.
- Confusing the per-step output with the final hidden state using the wrong one for a given task.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice reaches for LSTM or GRU covered next over a plain RNN whenever longer sequences with meaningful long-range dependencies are involved.

### 10.2 Optimization techniques

Keep sequence lengths reasonable for a basic RNN or move to a more advanced variant for genuinely long sequences.

### 10.3 Performance recommendations

Batch sequences of similar length together and use packed sequences so little computation is wasted on padding.

---

## 11. Real Company Usage

### 11.1 Elman networks

Jeffrey Elman's 1990 paper Finding Structure in Time introduced the simple recurrent network that feeds a hidden layer back into itself. The nn.RNN layer in this lesson is essentially the Elman network.

### 11.2 Vanishing gradient research

Sepp Hochreiter's 1991 thesis and the 1994 paper by Bengio Simard and Frasconi showed why gradient descent struggles to learn long-term dependencies in RNNs. That work led directly to LSTM.

### 11.3 RNN language models

In 2010 Tomas Mikolov and colleagues showed that a recurrent neural network language model (RNNLM) beat classic n-gram models on speech recognition benchmarks. It helped start the shift to neural language models.

### 11.4 char-rnn

Andrej Karpathy's 2015 blog post The Unreasonable Effectiveness of Recurrent Neural Networks trained character-level recurrent models on Shakespeare and Linux source code. It is still one of the best hands-on introductions to the idea.

### 11.5 Modern recurrent models

Recurrence is back in some newer large models. RWKV and state space models such as Mamba can run like an RNN at inference time. They need a fixed amount of memory per token instead of a growing attention cache.

### 11.6 Streaming and on-device use

Because an RNN only needs its current hidden state to process the next input it suits streaming audio and sensor data on small devices. Each new frame updates the state in constant time and memory.

### 11.7 Production architecture

A typical production architecture uses an RNN-family model or increasingly a transformer for sequential data like text or time series.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small RNN processing a sample sequence and inspect its hidden state evolution.

### 12.2 Step-by-step implementation

1. Create a small sample sequence with several time steps and a few features each.
2. Build an RNN and pass the sequence through it printing the output at each time step.
3. Compare the final output to the output at earlier time steps.
4. Discuss why the final output reflects information from the entire sequence.

### 12.3 Production-ready approach

A production-ready approach considers sequence length carefully choosing LSTM or GRU over a basic RNN when long-range dependencies matter.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is using the wrong output from an RNN like the per-step output instead of the final hidden state for a task needing a single sequence-level prediction.

### 13.2 Debugging techniques

When an RNN-based model performs unexpectedly check exactly which output per-step or final is being used for the prediction task.

### 13.3 Monitoring

Monitor an RNN model's performance on longer sequences specifically watching for the degradation a basic RNN is known to show on long-range dependencies.

### 13.4 Logging

Log sequence lengths used during training supporting later analysis of how performance varies with sequence length.

### 13.5 Security

Ensure an RNN trained on sensitive sequential data like chat transcripts is stored and served with appropriate access controls.

### 13.6 Cost optimization

Keeping sequence lengths reasonable for a basic RNN avoids unnecessary computation on data where longer context provides little added benefit.

---

## 14. Summary

### 14.1 Key takeaways

- An RNN processes a sequence one element at a time carrying a hidden memory state forward.
- It naturally handles variable-length order-dependent data like text and time series.
- A basic RNN struggles with long-range dependencies a limitation LSTM and GRU address.

### 14.2 Important points to remember

- Choose the right output per-step or final based on the specific task.
- Consider LSTM or GRU over a basic RNN for longer sequences.
- The next lesson covers LSTM an improved RNN that remembers longer-range dependencies.

### 14.3 Quick revision

An RNN processes a sequence one element at a time carrying a hidden memory state forward to build context across the whole sequence. The next lesson covers LSTM an improved RNN that remembers longer-range dependencies.

