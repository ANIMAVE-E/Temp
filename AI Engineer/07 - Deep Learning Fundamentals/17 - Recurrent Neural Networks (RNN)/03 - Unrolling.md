# Unrolling

*AI Engineer › Deep Learning Fundamentals › Recurrent Neural Networks (RNN)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/unrolling

The previous lesson covered hidden state memory passing from one time step to the next. Unrolling gives a way to visualize this repeated passing across the whole sequence laying out the recurrent loop as a flat chain.

![A cell at time one time two and time three the same weights repeated across each time step](../images/unrolling/1785843671101-957161414.png)

*This is exactly what unrolling shows: the same recurrent cell repeated across time making the sequence processing visible step by step.*

---

## 1. Introduction

### 1.1 What is it?

Unrolling means writing out a recurrent network as one copy of its recurrent step for every time step of the input. A loop that feeds back into itself becomes a flat chain: h_0 goes into copy 1 which makes h_1 which goes into copy 2 and so on up to h_T. Every copy uses the same weights.

### 1.2 Why does it exist?

A loop that feeds into itself is hard to reason about and impossible to differentiate as drawn. The unrolled chain is an ordinary feedforward graph with no cycles. That means the normal forward pass and backpropagation from earlier modules apply to it directly.

### 1.3 Why should you learn it?

Unrolling is more than a picture. When PyTorch runs an RNN with autograd it records exactly this unrolled chain so it can compute gradients. That explains why memory grows with sequence length and it is the basis for backpropagation through time in the next lesson.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Laying out a repeating weekly routine as a single flat calendar of every individual day rather than describing it only as one abstract repeating week makes it much easier to see exactly what happens on each specific day. Unrolling does this same flattening for a recurrent network's repeated loop.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team training a recurrent model on 2,000 step sensor sequences sees GPU memory run out while the same model on 200 step sequences is fine. The looped diagram gives no hint why. The unrolled view shows it at once: the autograd graph holds 2,000 copies of every activation instead of 200.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without unrolling there is no clear way to explain how a recurrent network processes a sequence how its training signal flows back through time or why its cost grows with sequence length.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Unrolling | Writing a recurrent network as one copy of its step per time step so the loop becomes a flat chain |
| Unrolled chain | The resulting acyclic graph from h_0 to h_T |
| Shared weights | The same W_xh W_hh and bias used by every copy in the chain |
| Unroll length T | The number of copies which equals the sequence length (or the chunk length in truncated training) |
| Computational graph | The record of operations autograd keeps for the backward pass. For an RNN it is the unrolled chain |

### 3.2 Fundamental principles

A recurrent layer drawn as one box with an arrow back into itself is unrolled by drawing that box once per time step and replacing the self arrow with an arrow from each copy to the next. For three steps you get h_1 = f(x_1 h_0) then h_2 = f(x_2 h_1) then h_3 = f(x_3 h_2) where f is the same function with the same weights every time.

![A recurrent loop drawn as a single step feeding back into itself unrolling drawing this same loop once for every time step and the result looking like a long flat chain of copies](../images/unrolling/1785769480452-703282443.png)

*This flat chain view is exactly what makes it easier to trace how information and gradients move through a recurrent network step by step.*

### 3.3 Important components

- The recurrent step f from the vanilla RNN lesson repeated once per position in the chain.
- Arrows between consecutive copies carrying the hidden state from the previous lesson.
- Inputs x_t entering each copy from below and optional outputs y_t leaving from above.
- Shared weights: every copy points to the same parameter tensors not to its own copy.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start from the looped diagram with one recurrent box.
> - Draw one copy of the box for each time step t = 1 to T.
> - Feed x_t into copy t and draw an arrow carrying h_t from copy t to copy t+1.
> - Label every copy with the same weight names to show they are shared.
> - Read left to right for the forward pass and right to left for the backward pass.

### 4.2 Internal processing

Mathematically unrolling changes nothing: the unrolled chain computes exactly the same numbers as the loop. What changes is what the framework stores. During training autograd keeps the inputs and activations of every copy so memory grows linearly with T. During inference with torch.no_grad() nothing is stored and memory stays flat.

### 4.3 Data flow

In the forward pass data flows left to right with copy t receiving x_t and h_(t-1). In the backward pass gradients flow right to left along the same arrows. Because every copy uses the same weights the gradient for a weight is the sum of the gradients collected at every copy.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Every copy in the unrolled chain uses the exact same weights with only the input and hidden state changing at each position. It is still one recurrent layer with one set of parameters even though the drawing looks like T layers.

![Every copy in the unrolled chain using the exact same weights only the input and hidden state changing at each position and this still being one single recurrent layer](../images/unrolling/1785769481939-564552864.png)

*This shared-weight property is crucial to remember since the unrolled view can otherwise look misleadingly like many separate layers.*

### 5.2 Component interaction

- Unrolling combines the recurrent step from the vanilla RNN lesson with the hidden state flow from the previous lesson into one picture.
- Backpropagation through time in the next lesson is ordinary backpropagation run on this unrolled chain.
- The vanishing and exploding gradient lessons later in this module follow from the long chain of repeated multiplications it shows.
- The same unrolled view applies to LSTM and GRU in the next module and to RNN encoders and decoders.

### 5.3 Scalability considerations

A chain of T copies needs T sequential steps and during training T sets of stored activations. Doubling the sequence length doubles both time and training memory. Long sequences are therefore split into chunks of fixed unroll length which is the truncated backpropagation through time covered in the next lesson.

### 5.4 Where it fits in production

Some frameworks unroll literally. Keras recurrent layers take an unroll=True argument that writes the loop out as a flat graph which can be faster for short sequences but uses more memory and only suits short fixed lengths. PyTorch's nn.RNN runs the loop inside an optimised kernel (cuDNN on NVIDIA GPUs) while autograd still records what it needs to go backwards.

---

## 6. Examples

### 6.1 Beginner example

Unroll a scalar RNN h_t = tanh(w · h_(t-1) + x_t) with w = 0.5 over the inputs 0.5 -0.3 and 0.2. First let autograd see one shared w. Then write the chain by hand with three separate copies w1 w2 and w3 that hold the same value. The gradient of the shared weight equals the sum of the gradients of the copies.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
w = torch.tensor(0.5, requires_grad=True)
xs = [0.5, -0.3, 0.2]

h = torch.tensor(0.0)
for x in xs:
    h = torch.tanh(w * h + x)
h.backward()
print("gradient of shared w through the unrolled chain:", round(w.grad.item(), 4))

h0 = torch.tensor(0.0)
w1 = torch.tensor(0.5, requires_grad=True)
w2 = torch.tensor(0.5, requires_grad=True)
w3 = torch.tensor(0.5, requires_grad=True)
h1 = torch.tanh(w1 * h0 + xs[0])
h2 = torch.tanh(w2 * h1 + xs[1])
h3 = torch.tanh(w3 * h2 + xs[2])
h3.backward()
per_copy = [w1.grad.item(), w2.grad.item(), w3.grad.item()]
print("gradient seen by each copy:", [round(g, 4) for g in per_copy])
print("sum of copies:", round(sum(per_copy), 4))
```

```text
gradient of shared w through the unrolled chain: 0.1568
gradient seen by each copy: [0.0, 0.2238, -0.067]
sum of copies: 0.1568
```

The first copy gets zero gradient because it multiplies w by h_0 = 0. This sum over copies is exactly how shared weights are trained in the next lesson.

### 6.2 Intermediate example

Compare a 5 step and a 50 step sequence. The unrolled chain for 50 steps has 50 copies so training stores ten times as many activations and the backward pass walks ten times as many arrows. Try it by running the code in section 7.1 with a longer sequence and counting the tanh nodes.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Andrej Karpathy's min-char-rnn script unrolls a character level RNN for a fixed 25 steps at a time. It runs the forward loop over 25 characters then walks back over the same 25 steps to collect gradients then moves on with the last hidden state. Real training code for recurrent language models used the same fixed unroll length idea.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that unrolls a recurrent computation by hand with nn.RNNCell then checks it against nn.RNN and counts the copies that autograd recorded.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
rnn_cell = nn.RNNCell(input_size=1, hidden_size=4)
sequence = torch.tensor([[1.0], [2.0], [3.0]])

hidden = torch.zeros(1, 4)
hidden_states = []
for t in range(sequence.size(0)):
    hidden = rnn_cell(sequence[t:t+1], hidden)
    hidden_states.append(hidden)

print("Number of unrolled steps:", len(hidden_states))

layer = nn.RNN(input_size=1, hidden_size=4)
with torch.no_grad():
    layer.weight_ih_l0.copy_(rnn_cell.weight_ih)
    layer.weight_hh_l0.copy_(rnn_cell.weight_hh)
    layer.bias_ih_l0.copy_(rnn_cell.bias_ih)
    layer.bias_hh_l0.copy_(rnn_cell.bias_hh)
output, h_n = layer(sequence.unsqueeze(1))
print("Manual unroll equals nn.RNN:", torch.allclose(hidden, h_n[0], atol=1e-6))

def count_tanh(fn, seen=None):
    seen = seen if seen is not None else set()
    if fn is None or fn in seen:
        return 0
    seen.add(fn)
    here = 1 if "Tanh" in type(fn).__name__ else 0
    return here + sum(count_tanh(next_fn, seen) for next_fn, _ in fn.next_functions)

print("tanh nodes in the autograd graph:", count_tanh(hidden.grad_fn))
```

```text
Number of unrolled steps: 3
Manual unroll equals nn.RNN: True
tanh nodes in the autograd graph: 3
```

### 7.2 Code explanation

- nn.RNNCell is one copy of the recurrent step. Calling it inside a Python loop is literally the unrolled chain.
- Copying the cell's weights into nn.RNN shows that the layer computes the same final hidden state as the hand unrolled loop.
- count_tanh walks backward through the autograd graph from the final hidden state and finds one tanh node per time step. That graph is the unrolled chain autograd will use in backpropagation through time.

### 7.3 Best coding practices

- Use nn.RNN nn.LSTM or nn.GRU for full sequences because they run optimised kernels.
- Use the cell classes (RNNCell LSTMCell GRUCell) when each step depends on the previous output such as a decoder that feeds its prediction back in.
- Wrap inference in torch.no_grad() so the unrolled graph is not stored.
- Keep unroll length in mind when you size batches since training memory grows with it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch: nn.RNN for the whole sequence and nn.RNNCell for one step you unroll yourself.
- Keras: SimpleRNN LSTM and GRU layers with the unroll argument plus SimpleRNNCell wrapped in keras.layers.RNN for custom loops.
- JAX: jax.lax.scan which runs one step function over time and is how Flax recurrent layers are built.

### 8.2 Frameworks

Frameworks hide the unrolled chain behind a single call. The cell level classes and scan style functions expose it when you need custom behaviour at each step.

### 8.3 Tools

Draw unrolled diagrams with any diagram tool. To see the real graph PyTorch builds use a graph visualiser such as torchviz on the final hidden state or walk grad_fn as in section 7.1.

### 8.4 When to use each

Use the unrolled picture to reason and debug. Use the layer classes for speed and the cell classes only when each step must do something custom.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Turns a looped model into an ordinary feedforward graph so normal backpropagation applies.
- Makes the cost of long sequences visible: T copies means T steps and T sets of stored activations.
- Explains how a shared weight gets its gradient as the sum over all copies.

### 9.2 Drawbacks

- The drawing can suggest many separate layers with separate weights when it is one layer with shared weights.
- Long unrolled chains are slow to run and memory heavy to train.
- Literal unrolling in a graph (like Keras unroll=True) only suits short fixed length sequences.

### 9.3 Trade-offs

Longer unroll lengths let gradients reach further back in time but cost more memory and training time. Shorter unroll lengths are cheap but the model cannot learn dependencies longer than the chunk.

### 9.4 Common mistakes

- Thinking each copy in the chain has its own weights.
- Running inference without torch.no_grad() so the unrolled graph is stored for nothing.
- Writing a Python loop over RNNCell for full sequences in production where nn.RNN would be much faster.
- Forgetting that a decoder that feeds back its own predictions must be unrolled step by step.

---

## 10. Best Practices

### 10.1 Industry standards

Textbooks and course material such as the Deep Learning book by Goodfellow Bengio and Courville explain recurrent networks with the unrolled computational graph. Teams use the same picture in design docs to show where state is reset and where gradients are cut.

### 10.2 Optimization techniques

When a recurrent model trains badly unroll it on paper for a few steps and trace one input to the output. It quickly shows whether the hidden state is being passed wrongly reset too often or cut by an accidental detach.

### 10.3 Performance recommendations

Let the framework handle unrolling in optimised kernels. Choose an unroll length (chunk size) that fits memory and covers the longest dependency your task needs.

---

## 11. Real Company Usage

### 11.1 Google (Keras)

Keras which Google maintains exposes an unroll argument on its recurrent layers. Its documentation states that unrolling can speed up an RNN but is more memory intensive and only suitable for short sequences.

### 11.2 Meta (PyTorch)

PyTorch which began at Meta records the unrolled chain through autograd whenever a recurrent layer runs with gradients enabled and exposes RNNCell LSTMCell and GRUCell for hand written unrolled loops.

### 11.3 NVIDIA (cuDNN)

NVIDIA's cuDNN library provides fused RNN kernels that PyTorch and TensorFlow call on GPUs. They run the whole unrolled loop inside one optimised routine instead of launching one small operation per step.

### 11.4 Production architecture

Production training pipelines pick a fixed unroll length per batch and carry the hidden state between chunks. Production inference runs the loop without storing the unrolled graph so memory stays constant no matter how long the stream runs.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Hand unroll an RNN with nn.RNNCell measure how training memory grows with sequence length and draw the matching diagram.

### 12.2 Step-by-step implementation

1. Use nn.RNNCell to process a short sequence one step at a time and record each hidden state.
2. Check the result against nn.RNN with the same weights as in section 7.1.
3. Count the tanh nodes in the autograd graph for sequence lengths 10 100 and 1,000.
4. Measure peak memory for each length with and without torch.no_grad().
5. Draw the unrolled diagram for 3 steps with shared weight labels and gradient arrows.

### 12.3 Production-ready approach

In production use the built in layer let it record the unrolled graph only during training and split very long sequences into fixed length chunks.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is out of memory errors on long sequences during training caused by the unrolled graph. Another is a step by step decoding loop in evaluation code without torch.no_grad() which stores a graph that is never used.

### 13.2 Debugging techniques

Unroll the computation for a few steps by hand or with RNNCell and compare each hidden state with the layer's output tensor. Walking grad_fn as in section 7.1 shows whether the graph is as long as you expect.

### 13.3 Monitoring

Monitor peak GPU memory per batch against sequence length. A straight line confirms memory comes from the unrolled graph. Sudden jumps usually mean a hidden state was carried across batches without detach.

### 13.4 Logging

Log the sequence or chunk length for each batch since it sets the length of the unrolled chain and so the memory and time cost.

### 13.5 Security

Unrolling has no security concerns of its own. Cap input length in served models so one very long request cannot create a huge unrolled computation.

### 13.6 Cost optimization

Training cost grows linearly with the unroll length. Bucket sequences by length so batches contain similar lengths and padding steps do not waste compute.

---

## 14. Summary

### 14.1 Key takeaways

- Unrolling writes a recurrent network as one copy of its step per time step forming a flat chain.
- Every copy uses the same shared weights so a weight's gradient is the sum over all copies.
- Autograd records this unrolled chain during training so memory grows with sequence length.
- Inference under torch.no_grad() runs the same loop without storing the chain.

### 14.2 Important points to remember

- Unrolling does not change the numbers computed. It changes what is stored for training.
- Long sequences are split into fixed length chunks to keep the unrolled chain manageable.
- The next lesson covers backpropagation through time which sends gradients backward through this unrolled chain.

### 14.3 Quick revision

Unrolling turns a recurrent loop into a flat chain of identical steps that share one set of weights. It is the graph autograd records during training which is why memory grows with sequence length. The next lesson covers backpropagation through time which sends gradients backward through this chain.

