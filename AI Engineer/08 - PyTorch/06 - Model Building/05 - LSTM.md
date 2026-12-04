# LSTM

*AI Engineer › PyTorch › Model Building* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/lstm

The previous lesson covered RNN basics and why a plain RNN struggles to remember information from far back. This lesson covers LSTM or long short-term memory. It is an improved RNN with a gated memory cell built to keep long-range information.

![Long sequence covered earlier as a basic RNN's weakness LSTM adding a gated memory cell to retain long-range information resulting in model remembers important details from far earlier in the sequence](../images/lstm/1785935540871-687051506.png)

*This is exactly what LSTM does: adding a deliberately gated memory cell that solves a basic RNN's biggest weakness remembering far-back information.*

---

## 1. Introduction

### 1.1 What is it?

LSTM or long short-term memory is an RNN variant introduced by Sepp Hochreiter and Juergen Schmidhuber in 1997. The forget gate used today was added by Gers and colleagues in 2000. Besides the hidden state an LSTM carries a second vector called the cell state or memory cell. Three gates control it. The forget gate decides what to erase. The input gate decides what to write. The output gate decides what to reveal as the hidden state.

At each step PyTorch's nn.LSTM computes four vectors from the input x_t and the previous hidden state h_(t-1). Each is a linear layer of both. The forget gate f_t and input gate i_t and output gate o_t pass through a sigmoid so every value lies between 0 and 1. The candidate g_t passes through tanh so it lies between minus one and one. Then c_t = f_t * c_(t-1) + i_t * g_t and h_t = o_t * tanh(c_t). Here * means element by element multiplication.

The key is the plus sign in the cell update. When the forget gate is close to 1 and the input gate is close to 0 the cell value is copied forward almost unchanged. The gradient flowing back through the cell is then multiplied by roughly 1 at each step instead of shrinking. A plain RNN multiplies by W_hh and the tanh slope at every step. That is how LSTM avoids most of the vanishing gradient problem.

### 1.2 Why does it exist?

LSTM exists because a basic RNN covered in the previous lesson struggles to carry information across many steps. LSTM's gates give the network deliberate control over what to remember and what to forget.

### 1.3 Why should you learn it?

This builds directly on RNN basics covered in the previous lesson fixing its most significant limitation with a more sophisticated deliberately gated memory mechanism.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A careful note-taker deliberately decides what to write down what to cross out and what to share when asked rather than trying to remember everything or nothing at all. LSTM gives a network that same deliberate selective memory control.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's basic RNN used to analyze long customer support conversations kept losing track of an important detail mentioned early in the conversation by the time it reached the end. Switching to LSTM let the model deliberately retain that early detail meaningfully improving its final classification accuracy.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A basic RNN covered in the previous lesson struggles to remember far-back information. LSTM instead uses a gated memory cell deliberately retaining long-range information useful whenever a sequence is long enough that early details genuinely matter later.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Memory cell | The core state LSTM deliberately carries forward storing long-range information |
| Forget gate | Decides which parts of the memory cell to discard at the current step |
| Input and output gates | Decide what new information to store and what to reveal as output |

### 3.2 Fundamental principles

A basic RNN covered earlier struggles to remember far-back information. LSTM instead uses a gated memory cell deliberately retaining long-range information.

| Part | Activation | Range | Job |
|---|---|---|---|
| Forget gate f_t | sigmoid | 0 to 1 | How much of each cell value to keep from the last step |
| Input gate i_t | sigmoid | 0 to 1 | How much of the new candidate to write into the cell |
| Candidate g_t | tanh | -1 to 1 | The new information that could be written |
| Output gate o_t | sigmoid | 0 to 1 | How much of the cell to expose as the hidden state |
| Cell state c_t | none (additive update) | unbounded | Long-term memory carried between steps |
| Hidden state h_t | o_t * tanh(c_t) | -1 to 1 | Short-term output passed to the next layer and next step |

Since there are four gate computations instead of one an LSTM layer has four times the parameters of a plain RNN layer of the same size. The count is 4 x (hidden x input + hidden x hidden + 2 x hidden). In PyTorch the weights of the four parts are stacked in one matrix in the order input gate then forget gate then candidate then output gate.

![A basic RNN covered earlier struggling to remember far-back information compared with LSTM using a gated memory cell deliberately retaining long-range information](../images/lstm/1785935543461-306154633.png)

*This comparison shows exactly what LSTM fixes: the specific well-known weakness of a basic RNN with long sequences.*

### 3.3 Important components

- The memory cell the core state carrying long-range information across many time steps.
- The forget gate deciding what old information in the memory cell to discard.
- The input and output gates controlling what new information gets stored and what gets revealed.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take a new element in the sequence and the previous memory cell.
> - The forget gate decides what old memory to discard deliberately.
> - The input gate decides what new information to add to memory.
> - The output gate decides what part of memory to reveal as this step's output.
> - The updated memory cell is carried forward to the next step.

### 4.2 Internal processing

Inside one step the layer multiplies the input and the previous hidden state by stacked weight matrices to get all four gate vectors at once. Sigmoid and tanh are applied. The old cell is scaled by the forget gate and the new candidate is scaled by the input gate and added. The output gate then filters tanh of the new cell to produce the hidden state. The new cell state and hidden state both move to the next step.

![Taking a new element in the sequence and the previous memory cell forget gate deciding what old memory to discard deliberately input gate deciding what new information to add to memory output gate deciding what part of memory to reveal as this step's output updated memory cell carried forward to the next step](../images/lstm/1785935546668-933617956.png)

*This flow is exactly the practical process behind how an LSTM cell processes each step of a sequence.*

### 4.3 Data flow

Reasons to use LSTM instead of a basic RNN include remembering important information from much earlier in a sequence gates letting the network learn what to keep and what to forget and working reliably on long sequences a basic RNN would struggle with.

![Why use LSTM instead of a basic RNN including remembering important information from much earlier in a sequence gates letting the network learn what to keep and what to forget and working reliably on long sequences a basic RNN would struggle with](../images/lstm/1785935548897-982976956.png)

*Recognizing these benefits together is exactly what a developer needs to see why LSTM became the standard choice over a basic RNN for many years.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Sequential data with genuinely long-range dependencies has an LSTM process each step with forget input and output gates. The memory cell deliberately retains important information across many steps producing a prediction informed by both recent and genuinely distant context.

![Sequential data with genuinely long-range dependencies LSTM processing each step with forget input and output gates memory cell deliberately retains important information across many steps prediction informed by both recent and genuinely distant context](../images/lstm/1785935550736-358586944.png)

*This end-to-end view is exactly how LSTM fits into a real problem needing genuinely long-range sequence understanding.*

### 5.2 Component interaction

- The next lesson covers GRU a simpler alternative to LSTM with similar memory benefits.
- This builds directly on RNN basics covered in the previous lesson.
- Transformer basics covered later in this module explains the attention based architecture that replaced LSTMs in most language tasks.

### 5.3 Scalability considerations

LSTM handles much longer sequences than a basic RNN. It still processes time steps one after another. So long sequences cannot be parallelised across time and each layer has four times the parameters of a plain RNN layer of the same size. On GPUs PyTorch uses fused cuDNN kernels for nn.LSTM which helps a lot.

### 5.4 Where it fits in production

LSTMs powered most production speech recognition machine translation and handwriting systems from about 2014 to 2018. Transformers covered later in this module now handle most large-scale text work. LSTMs remain common for time series and small streaming models.

---

## 6. Examples

### 6.1 Beginner example

The first example writes the LSTM equations by hand using nn.LSTM's own weights. It prints the forget gate at every step and checks the result against PyTorch. It also compares parameter counts with a plain RNN.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
lstm = nn.LSTM(input_size=3, hidden_size=4, batch_first=True)
x = torch.randn(1, 6, 3)

h = torch.zeros(1, 4)
c = torch.zeros(1, 4)
for t in range(x.size(1)):
    gates = x[:, t] @ lstm.weight_ih_l0.T + lstm.bias_ih_l0 + h @ lstm.weight_hh_l0.T + lstm.bias_hh_l0
    i, f, g, o = gates.chunk(4, dim=1)
    i, f, g, o = torch.sigmoid(i), torch.sigmoid(f), torch.tanh(g), torch.sigmoid(o)
    c = f * c + i * g
    h = o * torch.tanh(c)
    print(f"step {t}: forget gate {[round(v, 2) for v in f[0].tolist()]}")

output, (h_n, c_n) = lstm(x)
print("h matches:", torch.allclose(h, h_n[0], atol=1e-6), " c matches:", torch.allclose(c, c_n[0], atol=1e-6))
print("RNN parameters: ", sum(p.numel() for p in nn.RNN(3, 4).parameters()))
print("LSTM parameters:", sum(p.numel() for p in lstm.parameters()))
```

Output:

```text
step 0: forget gate [0.39, 0.53, 0.63, 0.52]
step 1: forget gate [0.35, 0.52, 0.55, 0.43]
step 2: forget gate [0.28, 0.49, 0.52, 0.55]
step 3: forget gate [0.41, 0.49, 0.65, 0.54]
step 4: forget gate [0.51, 0.45, 0.7, 0.53]
step 5: forget gate [0.49, 0.6, 0.76, 0.45]
h matches: True  c matches: True
RNN parameters:  36
LSTM parameters: 144
```

The hand-written loop matches nn.LSTM for both h and c. So the equations above are exactly what the layer does. The forget gate values hover around 0.5 since the network is untrained. Training pushes them towards 1 for information worth keeping. The LSTM has 144 parameters against 36 for an RNN of the same size which is the four times rule.

### 6.2 Intermediate example

The second example measures how much the first input of a sequence can still influence the last output. That is the gradient that training needs. It compares a plain RNN with an LSTM and with an LSTM whose forget gate starts almost fully open.

```python
import torch
import torch.nn as nn


def influence_of_first_step(layer, seq_len):
    x = torch.randn(16, seq_len, 8, requires_grad=True)
    output, _ = layer(x)
    output[:, -1].sum().backward()
    return x.grad[:, 0].norm().item()


torch.manual_seed(0)
rnn = nn.RNN(8, 32, batch_first=True)
lstm = nn.LSTM(8, 32, batch_first=True)
lstm_open = nn.LSTM(8, 32, batch_first=True)
with torch.no_grad():
    lstm_open.bias_ih_l0[32:64].fill_(5.0)

for seq_len in (5, 20, 50):
    torch.manual_seed(1)
    r = influence_of_first_step(rnn, seq_len)
    torch.manual_seed(1)
    a = influence_of_first_step(lstm, seq_len)
    torch.manual_seed(1)
    b = influence_of_first_step(lstm_open, seq_len)
    print(f"length {seq_len:2d}  RNN {r:.2e}  LSTM {a:.2e}  LSTM with open forget gate {b:.2e}")
```

Output:

```text
length  5  RNN 7.53e-01  LSTM 1.82e-01  LSTM with open forget gate 1.19e+00
length 20  RNN 3.19e-05  LSTM 2.76e-04  LSTM with open forget gate 1.56e+00
length 50  RNN 2.29e-13  LSTM 1.52e-09  LSTM with open forget gate 2.09e+00
```

For the plain RNN the influence of step one collapses to about 1e-13 after 50 steps. Training could never learn anything from that far back. An untrained LSTM also shrinks since its forget gates start near 0.5. When the forget gate is held open (a bias of 5 makes sigmoid about 0.99) the influence stays at the same size over 50 steps. Training can learn to open the gate for information worth keeping. That is the whole point of the LSTM design.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team builds an LSTM model to analyze long customer support conversations deliberately retaining an important detail mentioned early on and using it correctly to inform the final sentiment classification at the conversation's end.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small LSTM model that turns a sequence into one prediction. It prints the shapes of the hidden state and the memory cell.

```python
import torch
import torch.nn as nn


class SimpleLSTM(nn.Module):
    def __init__(self, input_size, hidden_size, output_size):
        super().__init__()
        self.lstm = nn.LSTM(input_size, hidden_size, batch_first=True)
        self.output_layer = nn.Linear(hidden_size, output_size)

    def forward(self, x):
        output, (hidden_state, memory_cell) = self.lstm(x)
        last_output = output[:, -1, :]
        return self.output_layer(last_output), hidden_state, memory_cell


if __name__ == "__main__":
    torch.manual_seed(0)
    model = SimpleLSTM(input_size=4, hidden_size=8, output_size=1)
    sequence = torch.rand(2, 10, 4)

    prediction, hidden_state, memory_cell = model(sequence)
    print("Sequence shape:   ", tuple(sequence.shape))
    print("Hidden state h_n: ", tuple(hidden_state.shape))
    print("Memory cell c_n:  ", tuple(memory_cell.shape))
    print("Prediction shape: ", tuple(prediction.shape))
    print("LSTM parameters:  ", sum(p.numel() for p in model.lstm.parameters()))
```

Output:

```text
Sequence shape:    (2, 10, 4)
Hidden state h_n:  (1, 2, 8)
Memory cell c_n:   (1, 2, 8)
Prediction shape:  (2, 1)
LSTM parameters:   448
```

### 7.2 Code explanation

- nn.LSTM returns output for every step and a tuple (h_n, c_n) with the final hidden state and the final memory cell.
- Both h_n and c_n have shape (num_layers, batch, hidden_size) even with batch_first=True.
- output[:, -1, :] is the last step's hidden state and feeds the linear output layer.
- 448 parameters is 4 x (8 x 4 + 8 x 8 + 2 x 8) which matches the formula above.

### 7.3 Best coding practices

- Prefer LSTM over a basic RNN whenever sequences are long enough that long-range dependencies matter.
- Use batch_first=True consistently and unpack the output as output, (h_n, c_n).
- Clip gradients with torch.nn.utils.clip_grad_norm_ and use packed sequences for padded batches.
- For stacked LSTMs use the num_layers and dropout arguments of nn.LSTM instead of building separate layers by hand.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing nn.LSTM for whole sequences and nn.LSTMCell for one step at a time.
- TorchText covered in the PyTorch Ecosystem module was often paired with LSTMs in older tutorials. Its development has stopped and new projects use Hugging Face tokenizers and datasets.

### 8.2 Frameworks

Before transformers most natural language processing toolkits and speech systems were built around LSTM layers. Examples are the original ELMo embeddings and Google's 2016 neural machine translation system.

### 8.3 Tools

Printing or plotting the forget gate values over a sequence (as in the first example) shows which parts of the input the model chooses to remember.

### 8.4 When to use each

Use LSTM over a basic RNN whenever long-range dependencies matter and consider GRU covered next when a simpler faster alternative is preferred.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- LSTM remembers important information from much earlier in a sequence than a basic RNN can manage.
- Its gates let the network learn deliberately what to keep and what to forget rather than losing information passively.

### 9.2 Drawbacks

- LSTM has more parameters and computation than a basic RNN due to its additional gates.
- It is still processed step by step inherently slower than a fully parallel architecture like a transformer.

### 9.3 Trade-offs

LSTM trades some extra computation and complexity for dramatically better performance on sequences with genuine long-range dependencies.

### 9.4 Common mistakes

- Using a basic RNN on a problem genuinely needing long-range memory when LSTM would perform noticeably better.
- Forgetting that LSTM returns both a hidden state and a separate memory cell mishandling one or the other.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice reaches for LSTM whenever sequence data has meaningful long-range dependencies a basic RNN would likely miss.

### 10.2 Optimization techniques

Compare LSTM against GRU covered next on your own problem. GRU often matches LSTM with fewer parameters.

### 10.3 Performance recommendations

Consider a transformer covered later in this module for large text problems where step-by-step processing becomes a bottleneck.

---

## 11. Real Company Usage

### 11.1 Google voice search

In 2015 Google announced that voice search in the Google app had moved to LSTM based acoustic models trained with CTC. It reported faster and more accurate recognition.

### 11.2 Google Neural Machine Translation

Google's 2016 GNMT system that powered Google Translate used deep stacks of LSTM layers in both the encoder and the decoder. It was later replaced by transformer models.

### 11.3 Gboard handwriting

In 2019 Google described handwriting recognition in its Gboard keyboard built on a bidirectional LSTM trained with CTC. It was small enough to run on the phone.

### 11.4 Uber forecasting

Uber Engineering published a 2017 article on forecasting extreme events such as holidays with LSTM networks for ride demand planning.

### 11.5 Amazon DeepAR

Amazon's DeepAR forecasting model is an autoregressive recurrent network built from LSTM cells. It is offered as a built-in algorithm in Amazon SageMaker.

### 11.6 ELMo

ELMo from the Allen Institute for AI (2018) produced word embeddings from a two-layer bidirectional LSTM language model. It was one of the last big LSTM milestones before BERT.

### 11.7 Production architecture

A typical production architecture uses LSTM for sequence problems needing genuine long-range memory though many teams now also evaluate transformer-based alternatives.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small LSTM and compare its performance against a basic RNN on a sequence with a long-range dependency.

### 12.2 Step-by-step implementation

1. Create a sample sequence where an early value determines the correct later output.
2. Train a basic RNN on this sequence and note its accuracy.
3. Train an LSTM on the same sequence and compare its accuracy.
4. Discuss why the LSTM likely performed better on this specific long-range dependency task.

### 12.3 Production-ready approach

A production-ready approach chooses LSTM deliberately for problems with genuine long-range dependencies and compares against GRU and transformer alternatives.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is mishandling LSTM's output tuple confusing the hidden state with the memory cell or discarding one incorrectly.

### 13.2 Debugging techniques

When an LSTM-based model behaves unexpectedly check that both the hidden state and memory cell are being unpacked and used correctly.

### 13.3 Monitoring

Monitor an LSTM model's performance specifically on longer sequences confirming it genuinely retains long-range information as expected.

### 13.4 Logging

Log sequence lengths and corresponding performance supporting analysis of how well the LSTM handles varying context lengths.

### 13.5 Security

Ensure an LSTM trained on sensitive sequential data is stored and served with appropriate access controls.

### 13.6 Cost optimization

Choosing LSTM only when long-range dependencies genuinely matter avoids the extra computation cost when a simpler architecture would suffice.

---

## 14. Summary

### 14.1 Key takeaways

- LSTM adds forget input and output gates to deliberately control a memory cell.
- It remembers important information from much earlier in a sequence than a basic RNN can.
- It trades some extra computation for meaningfully better performance on long sequences.

### 14.2 Important points to remember

- Choose LSTM over a basic RNN whenever long-range dependencies genuinely matter.
- Correctly handle LSTM's output tuple both hidden state and memory cell.
- The next lesson covers GRU a simpler faster alternative to LSTM with similar memory benefits.

### 14.3 Quick revision

LSTM adds a deliberately gated memory cell to a basic RNN letting it remember important information from much earlier in a sequence. The next lesson covers GRU a simpler faster alternative to LSTM with similar memory benefits.

