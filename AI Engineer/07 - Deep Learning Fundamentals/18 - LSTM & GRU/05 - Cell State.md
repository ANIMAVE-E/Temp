# Cell State

*AI Engineer › Deep Learning Fundamentals › LSTM & GRU* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/cell-state

The previous three lessons covered the forget gate and the input gate and the output gate which together control an LSTM's memory. This lesson looks at the cell state itself. It is the memory pathway those three gates work together to protect.

![A long term memory line running from time one through time three](../images/cell-state/1785843728574-543351294.png)

*This is exactly what the cell state is: the long term memory line that runs through an LSTM across time.*

---

## 1. Introduction

### 1.1 What is it?

The cell state is the LSTM's long term memory. It is a vector C_t with one value per memory slot and it is carried from one time step to the next. At every step the forget gate scales it down and the input gate adds new content to it. The output gate then reads a filtered view of it to produce the hidden state.

The whole update fits in one line: C_t = f_t ⊙ C_(t−1) + i_t ⊙ C̃_t. Here f_t is the forget gate and i_t is the input gate and C̃_t is the candidate content and ⊙ means multiplying slot by slot. Nothing else touches the cell state on its way from one step to the next.

### 1.2 Why does it exist?

In a vanilla RNN the only memory is the hidden state and it passes through a weight matrix and a tanh at every step. Over many steps the gradient shrinks again and again which is the vanishing gradient problem from the RNN module. The cell state gives information and gradients a second path that only uses slot wise multiplication and addition. That path greatly reduces vanishing gradients. It does not remove them completely and it does nothing about exploding gradients which still need gradient clipping.

### 1.3 Why should you learn it?

The cell state is the main idea that makes an LSTM different from the vanilla RNN in the previous module. Understanding it ties together the three gates from this module and explains why LSTMs could learn dependencies across hundreds of steps. It also prepares you for the GRU in the next lesson which merges the cell state and hidden state into one vector.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a dedicated expressway beside a city road full of signals and turns. A truck that needs to cross the city takes the expressway and arrives quickly with little delay. Local traffic still uses the city road. The cell state is the expressway for information and gradients across time steps. The hidden state is the busy local road.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A telecom company predicts whether a customer will leave based on 90 days of daily usage. A complaint call on day 5 may still matter on day 90. In a vanilla RNN that signal fades after a few dozen steps. In an LSTM the complaint can be written into a cell state slot and kept there because the forget gate for that slot stays close to 1.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without the cell state an LSTM would be a gated RNN whose only memory passes through a matrix multiply and a squashing function at every step. It would run into the same vanishing gradient problem that limits vanilla RNNs to short range patterns.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Cell state (C_t) | The LSTM's long term memory vector carried across time steps |
| Hidden state (h_t) | The filtered output o_t ⊙ tanh(C_t) that the cell shows at each step |
| Gradient highway | An informal name for the cell state path along which gradients shrink much less |
| Element wise operations | Per slot multiplication and addition which are the only operations used to update the cell state |
| Constant error carousel | The name in the original 1997 LSTM paper for a memory cell whose self connection has weight 1 so error can flow back unchanged |

### 3.2 Fundamental principles

The cell state flows across time steps with only slot wise multiplication and addition. There is no weight matrix and no squashing function on the direct path. So the gradient of C_t with respect to C_(t−1) along that path is simply f_t. If the forget gate stays near 1 for a slot the gradient for that slot passes back through many steps with little loss.

A little history helps here. The original LSTM by Hochreiter and Schmidhuber in 1997 had no forget gate. Its memory cell kept everything with a fixed weight of 1 which the authors called the constant error carousel. Gers and colleagues added the forget gate in 2000 so the cell could also clear memory. Modern LSTMs use that later version.

![Cell state flowing across time steps with only simple operations mostly multiplication and addition rather than complex layers and this keeping gradients from shrinking too fast](../images/cell-state/1785770217838-558057187.png)

*This simplicity of operations along the cell state pathway is precisely what protects it from the vanishing gradient problem covered in an earlier module.*

### 3.3 Important components

- The forget gate multiplies the existing cell state slot by slot to keep or clear old information.
- The input gate adds its gated candidate values to bring in new information.
- The output gate reads tanh of the updated cell state to produce the hidden state without changing the cell state.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take the cell state C_(t−1) from the previous time step.
> - Multiply it by the forget gate f_t to scale down or clear old information.
> - Add i_t ⊙ C̃_t from the input gate to bring in new information.
> - Pass the updated C_t forward to the next time step and also to the output gate which uses it for this step's hidden state.

### 4.2 Internal processing

Internally the cell state update uses only element wise multiplication and addition. The gates themselves are computed with matrix multiplications but those sit beside the cell state path rather than on it. In a vanilla RNN by contrast the memory itself passes through a matrix multiply and a tanh at every step.

### 4.3 Data flow

The cell state flows directly from one time step to the next and changes only through the forget scaling and the input addition. The hidden state takes the busier route through the output gate and back into all the gate calculations of the next step.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Cell state is the protected long-term memory pathway while hidden state covered in an earlier module is the filtered short-term output at each step. These are two related but distinct memories in LSTM.

![Cell state being the protected long-term memory pathway hidden state being the filtered short-term output at each step and these being two related but distinct memories in LSTM](../images/cell-state/1785770219322-33403660.png)

*This distinction between cell state and hidden state is exactly what was introduced back in the LSTM architecture lesson now fully explained.*

### 5.2 Component interaction

- The cell state is managed by the forget and input and output gates from the previous three lessons.
- It is the LSTM's answer to the vanishing gradient problem from the RNN module.
- The GRU in the next lesson gets a similar effect with a simpler design that has no separate cell state.

### 5.3 Scalability considerations

The cell state always has the same size as the hidden state. That size is the hidden_size argument of nn.LSTM. Doubling it roughly quadruples the recurrent weights because each gate has a hidden_size × hidden_size matrix for the hidden state.

### 5.4 Where it fits in production

In production the cell state is handled inside the LSTM layer. PyTorch nn.LSTM returns it as c_n beside h_n. You pass the pair back in when you process a long stream in chunks such as live audio or a long log file.

---

## 6. Examples

### 6.1 Beginner example

Trace one memory slot through four steps with chosen gate values. Watch how the slot keeps a value when the forget gate is high and the input gate is closed and how it is overwritten when the forget gate drops.

```python
forget = [0.9, 0.9, 0.1, 0.9]
write = [0.8, 0.0, 0.9, 0.0]
candidate = [1.0, 0.7, -0.5, 0.3]

c = 0.0
for t in range(4):
    c = forget[t] * c + write[t] * candidate[t]
    print(f"step {t}: f={forget[t]} i={write[t]} C~={candidate[t]:+.1f} -> C={c:+.3f}")
```

```text
step 0: f=0.9 i=0.8 C~=+1.0 -> C=+0.800
step 1: f=0.9 i=0.0 C~=+0.7 -> C=+0.720
step 2: f=0.1 i=0.9 C~=-0.5 -> C=-0.378
step 3: f=0.9 i=0.0 C~=+0.3 -> C=-0.340
```

At step 1 the input gate is closed so the candidate 0.7 is ignored and the memory only decays from 0.80 to 0.72. At step 2 the forget gate drops to 0.1 and the input gate opens so the old value is almost cleared and a negative value is written. This is the cell state acting as an editable memory.

### 6.2 Intermediate example

Now compare how much gradient reaches the very first input after 60 steps. The loss is the sum of the last hidden state. The third model sets the forget gate bias to 3 so that σ(3) ≈ 0.95 and the cell state starts out keeping most of its memory.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
seq_len, size = 60, 32
x = torch.randn(1, seq_len, size, requires_grad=True)

rnn = nn.RNN(size, size, batch_first=True)
lstm_default = nn.LSTM(size, size, batch_first=True)
lstm_remember = nn.LSTM(size, size, batch_first=True)
with torch.no_grad():
    lstm_remember.bias_ih_l0[size:2 * size] = 3.0

def first_step_grad(model):
    x.grad = None
    out, _ = model(x)
    out[:, -1].sum().backward()
    return x.grad[0, 0].norm().item()

print(f"RNN                     : {first_step_grad(rnn):.2e}")
print(f"LSTM default init       : {first_step_grad(lstm_default):.2e}")
print(f"LSTM forget bias set 3.0: {first_step_grad(lstm_remember):.2e}")
```

```text
RNN                     : 6.48e-23
LSTM default init       : 6.61e-14
LSTM forget bias set 3.0: 7.01e-01
```

The vanilla RNN's gradient has practically vanished. The LSTM with default initialisation is better but still tiny because its forget gates start near 0.5 and 0.5 multiplied 60 times is very small. With the forget bias raised the gradient survives all 60 steps. The cell state is only a highway when the forget gates keep it open. That is why a positive forget bias is a common initialisation trick and why training learns to keep f_t near 1 for slots that must remember.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> LSTMs with this cell state design learned tasks that need memory across hundreds of steps. The original 1997 paper showed artificial tasks with time lags of more than 1000 steps. Later they became the standard model for speech recognition and machine translation until Transformers took over around 2018.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example. The first part updates three memory slots by hand. The second part shows how PyTorch returns the cell state and how you carry it into the next chunk of a long sequence.

```python
import torch
import torch.nn as nn

forget_values = torch.tensor([0.9, 0.1, 0.8])
old_cell_state = torch.tensor([2.0, 5.0, 1.0])
input_values = torch.tensor([0.2, 0.9, 0.3])
candidate_values = torch.tensor([1.0, 3.0, 0.5])

new_cell_state = forget_values * old_cell_state + input_values * candidate_values
print("New cell state:", new_cell_state)

lstm = nn.LSTM(input_size=3, hidden_size=5, batch_first=True)
x = torch.randn(2, 7, 3)
output, (h_n, c_n) = lstm(x)
print("output:", tuple(output.shape), "h_n:", tuple(h_n.shape), "c_n:", tuple(c_n.shape))

next_chunk = torch.randn(2, 7, 3)
output2, (h_n2, c_n2) = lstm(next_chunk, (h_n, c_n))
print("continued from saved state:", tuple(c_n2.shape))
```

```text
New cell state: tensor([2.0000, 3.2000, 0.9500])
output: (2, 7, 5) h_n: (1, 2, 5) c_n: (1, 2, 5)
continued from saved state: (1, 2, 5)
```

### 7.2 Code explanation

- forget_values * old_cell_state keeps 90 percent of slot 0 but only 10 percent of slot 1.
- input_values * candidate_values adds new content so slot 1 ends at 0.5 + 2.7 = 3.2.
- nn.LSTM returns output for every step plus the final pair (h_n, c_n) with shape (num_layers, batch, hidden_size).
- Passing (h_n, c_n) into the next call continues the same memory across chunks of a long sequence.

### 7.3 Best coding practices

- Use a framework's built-in LSTM implementation that manages cell state internally rather than implementing it manually for production.
- Understand this simple multiply-and-add update as the key mechanism protecting gradients across long sequences.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch nn.LSTM returns the final cell state as c_n and Keras keras.layers.LSTM returns it when return_state=True.
- Matplotlib or seaborn for plotting cell state values over time as a heatmap.

### 8.2 Frameworks

Every major deep learning framework's LSTM implementation manages cell state internally as a standard built-in component.

### 8.3 Tools

To compare gradient flow use autograd as in example 6.2. Read x.grad after backward and compare the size of gradients at early and late steps. TensorBoard can log these numbers over training.

### 8.4 When to use each

Cell state is used automatically whenever an LSTM layer is used; there is no separate choice to make about including it.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Greatly reduces the vanishing gradient problem through its simple multiply and add update.
- Lets the model learn from information spread across long sequences.
- Gives the network an editable memory that it can keep or clear slot by slot.

### 9.2 Drawbacks

- Adds a second state vector to store and pass around compared to a vanilla RNN.
- Does not prevent exploding gradients so gradient clipping is still needed.
- Still processes steps one after another so it cannot be parallelised across time like a Transformer.

### 9.3 Trade-offs

The cell state costs one extra vector per layer per sequence in exchange for much better gradient flow across long sequences.

### 9.4 Common mistakes

- Confusing the cell state with the hidden state. Only the hidden state is the layer's output and feeds the next layer.
- Saying the cell state fully solves vanishing gradients. It helps a lot when forget gates stay near 1 but gradients can still fade.
- Passing only h_n into the next chunk of a stream and leaving out c_n which throws away the long term memory.

---

## 10. Best Practices

### 10.1 Industry standards

Use the framework's built-in LSTM layer which manages the cell state for you. Make the state handling explicit in code when you process long streams so that h and c are always saved and restored together.

### 10.2 Optimization techniques

If a model must remember across long gaps try a positive forget gate bias such as 1 at initialisation. Jozefowicz and colleagues reported in 2015 that this simple change helped LSTMs on several tasks.

### 10.3 Performance recommendations

When you train on long streams in chunks detach (h_n, c_n) from the graph before the next chunk. This keeps memory use fixed while the model still carries its state forward.

---

## 11. Real Company Usage

### 11.1 Google

Google Neural Machine Translation launched in 2016 used deep stacks of LSTM layers in its encoder and decoder as described in the GNMT paper by Wu and colleagues. Every cell in those stacks had its own cell state that carried long term information.

### 11.2 OpenAI

OpenAI Five the Dota 2 agent from 2018 and 2019 used a large single layer LSTM as the core of its policy network. The cell state in that LSTM carried long term information as the game moved from one observation to the next.

### 11.3 Meta

In 2017 Facebook announced that its translation system had moved fully to neural machine translation built on LSTM sequence to sequence models with attention. Each of those LSTM cells relied on its cell state at every word.

### 11.4 Uber

Uber engineers wrote publicly in 2017 about forecasting extreme demand events such as holidays with LSTM networks. In that kind of time series model the cell state carried long term information for every new data point.

### 11.5 Amazon

Amazon's DeepAR forecasting model which is offered as a built-in algorithm in SageMaker is an autoregressive recurrent network built from LSTM cells. The cell state inside those cells carried long term information for each step of the series.

### 11.6 Microsoft

Microsoft's 2016 conversational speech recognition system which matched professional transcribers on the Switchboard benchmark used LSTM based acoustic and language models. Their cell state worked the same way as the one in this lesson.

### 11.7 Production architecture

Since about 2018 many of these products have moved to Transformers. LSTMs still run in small on-device and streaming models where a fixed size cell state per step is cheap compared to a growing attention cache.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train an LSTM on a long-range memory task and compare gradient magnitudes through cell state against a vanilla RNN's hidden state.

### 12.2 Step-by-step implementation

1. Design a task where the label depends on a token near the start of a long sequence such as the first value of 100 random numbers.
2. Train an LSTM on this task and measure the gradient reaching early time steps.
3. Train a vanilla RNN from the previous module on the same task and measure its gradients the same way.
4. Compare the two and also try the LSTM with a forget gate bias of 1 to see how it changes training.

### 12.3 Production-ready approach

A production-ready approach uses the built-in LSTM layer and handles (h, c) explicitly whenever state must carry across requests or chunks.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is passing only the hidden state when carrying LSTM state across batches. PyTorch expects the tuple (h_0, c_0) and Keras expects both states when you pass initial_state.

### 13.2 Debugging techniques

If an LSTM forgets something it should remember check the forget gate values for the relevant slots. Values well below 1 mean the cell state is being cleared at those steps.

### 13.3 Monitoring

Monitor cell state magnitude during training. Unlike the hidden state it is not bounded by tanh and it can grow large on long sequences.

### 13.4 Logging

Log the hidden size and the forget bias initialisation in your model card so that runs can be reproduced.

### 13.5 Security

There are no special security concerns unique to cell state.

### 13.6 Cost optimization

The cell state adds one extra vector per layer per sequence which is a small memory cost. If you need fewer parameters and less state the GRU in the next lesson is the usual alternative.

---

## 14. Summary

### 14.1 Key takeaways

- The cell state is the LSTM's long term memory carried across time steps.
- It updates with only multiplication and addition as C_t = f_t ⊙ C_(t−1) + i_t ⊙ C̃_t.
- It is managed by the forget and input and output gates from the previous three lessons.

### 14.2 Important points to remember

- The cell state greatly reduces vanishing gradients when forget gates stay near 1.
- It is different from the hidden state which is a filtered view of it.
- The next lesson covers the GRU which achieves something similar with a simpler design.

### 14.3 Quick revision

The cell state is the LSTM's protected memory pathway. It is updated only by the forget gate's multiplication and the input gate's addition which lets gradients travel much further than in a vanilla RNN. This completes the LSTM design. The next lesson covers the GRU which gets a similar effect with fewer gates and no separate cell state.

