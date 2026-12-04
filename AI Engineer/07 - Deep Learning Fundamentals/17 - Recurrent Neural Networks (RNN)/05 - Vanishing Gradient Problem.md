# Vanishing Gradient Problem

*AI Engineer › Deep Learning Fundamentals › Recurrent Neural Networks (RNN)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/vanishing-gradient-problem

The previous lesson covered how gradients flow backward across many time steps during backpropagation through time. The vanishing gradient problem describes what can go wrong when that chain of time steps is very long specifically gradients shrinking away to almost nothing.

![A gradient shrinking repeatedly going backward through time leaving early time steps barely learning anything](../images/vanishing-gradient-problem/1785843674122-689351329.png)

*This is exactly what the vanishing gradient problem is: gradients shrink so much going backward that early time steps stop learning.*

---

## 1. Introduction

### 1.1 What is it?

The vanishing gradient problem happens when the gradient shrinks towards zero as it flows backward through many time steps. The part of the gradient that links a late loss to an early input becomes so tiny that the network cannot learn from the early part of a long sequence.

### 1.2 Why does it exist?

In the previous lesson BPTT multiplied the gradient by W_hhᵀ · diag(1 - h_t²) at every step back. The tanh derivative 1 - h_t² is never more than 1 and is close to 0 when tanh saturates. If W_hh also tends to shrink vectors (its largest singular value is below 1) then every step back shrinks the gradient and k steps back shrink it roughly exponentially in k.

### 1.3 Why should you learn it?

This is the main reason vanilla RNNs fail on long sequences and the reason LSTM and GRU in the next module were invented. The same idea later shaped residual connections and layer design in deep feedforward networks and transformers so it is a common interview topic.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A message passed through a very long chain of people each one repeating it slightly quieter than the last eventually becomes inaudible by the time it reaches the far end of the chain. The vanishing gradient problem causes a similar fade-out effect for the training signal traveling backward through many time steps.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team training an RNN on long documents notices the model seems to completely ignore information from the beginning of each document. The vanishing gradient problem is very likely the cause since the network cannot effectively learn from those distant early time steps.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without this idea it is unclear why a vanilla RNN that can in theory carry information for any number of steps in practice forgets anything more than about 10 to 20 steps back.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Vanishing gradient | A gradient that shrinks towards zero as it flows backward through many steps |
| Long range dependency | A link between distant time steps that the model must learn such as a subject at word 2 deciding the verb at word 30 |
| Gradient flow | How the gradient signal moves backward through the network during training |
| Saturation | tanh or sigmoid outputs close to their limits where the derivative is almost zero |
| Spectral radius or largest singular value of W_hh | A measure of how much W_hh can stretch a vector. Below 1 the backward product tends to shrink |

### 3.2 Fundamental principles

Going back k steps multiplies the gradient by k factors of the form W_hhᵀ · diag(1 - h_t²). Each tanh derivative is at most 1 so when W_hh does not stretch vectors the product shrinks roughly like a number below one raised to the power k. Pascanu Mikolov and Bengio (2013) showed that for tanh a largest singular value of W_hh below 1 is enough for long term gradients to vanish.

![Each backward step multiplying the gradient by a value less than one repeating this multiplication many times shrinking the gradient fast and early time steps ending up with an almost zero gradient](../images/vanishing-gradient-problem/1785769672391-811031135.png)

*This repeated shrinking multiplication is the precise mathematical mechanism behind the vanishing gradient problem.*

### 3.3 Important components

- Repeated multiplication by W_hhᵀ during BPTT from the previous lesson.
- Activation derivatives: tanh' is at most 1 and sigmoid' is at most 0.25 so saturated units pass back almost nothing.
- The size of W_hh: small recurrent weights shrink the gradient at every step.
- Distance in time: the number of steps between the input and the loss sets how many factors are multiplied.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Compute the gradient of the loss at the last time step.
> - Step back once: multiply by the tanh derivative (at most 1) and by W_hhᵀ.
> - If the combined factor is below 1 the gradient is now a little smaller.
> - Repeat for every earlier step so the shrinking compounds.
> - After 20 to 50 steps the part of the gradient coming from early inputs is many orders of magnitude smaller than the part from recent inputs.

### 4.2 Internal processing

An important detail: the total gradient for W_hh does not become zero. It is a sum over time steps and the short range terms stay healthy. What vanishes is the contribution from long range terms. So training loss still goes down but the model only learns patterns spanning a few steps and silently ignores the rest.

### 4.3 Data flow

The gradient signal flows backward through the unrolled chain from the previous lessons and shrinks at every step. By the time it reaches early inputs it is too small to change the weights in a useful way compared with the much larger signal from recent steps.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A near zero gradient from early time steps means the weight updates are driven almost entirely by recent steps. The network learns short range patterns and long range patterns are never learned.

![A near-zero gradient meaning almost no weight update the network effectively stopping learning from early time steps and long-range patterns getting forgotten during training](../images/vanishing-gradient-problem/1785769673839-910031260.png)

*This practical consequence forgetting long-range patterns is exactly why vanishing gradients hurt real-world performance on long sequences.*

### 5.2 Component interaction

- The vanishing gradient problem follows directly from the repeated multiplication in BPTT from the previous lesson.
- The exploding gradient problem in the next lesson is the same product growing instead of shrinking.
- LSTM and GRU in the next module add an additive cell or gated path so the gradient can flow back with a factor close to 1.
- Residual connections and attention in later modules solve the same problem in deep feedforward networks and transformers by giving the gradient a short path.

### 5.3 Scalability considerations

The problem gets worse as the gap between cause and effect grows. A vanilla RNN may learn a 5 step dependency easily struggle at 20 steps and almost never learn a 100 step one. Making the model bigger does not fix this.

### 5.4 Where it fits in production

Production systems avoid the problem by architecture choice: LSTM or GRU for recurrent models and transformers with residual connections for most language work. Careful initialisation such as orthogonal W_hh helps but does not remove the need for gating.

---

## 6. Examples

### 6.1 Beginner example

Multiply a gradient of 1 by 0.5 at every step back. After 10 steps only about one thousandth is left and after 20 steps about one millionth. The tanh derivative shows why such factors are common: at h = 0.9 it is only 0.19.

```python
import torch

gradient = torch.tensor(1.0)
for step in range(1, 21):
    gradient = gradient * 0.5
    if step in (1, 5, 10, 20):
        print(f"after {step:2d} steps back: {gradient.item():.2e}")

h = torch.tensor([0.0, 0.5, 0.9, 0.99])
print("tanh derivative 1 - h^2:", [round(v, 4) for v in (1 - h ** 2).tolist()])
```

```text
after  1 steps back: 5.00e-01
after  5 steps back: 3.12e-02
after 10 steps back: 9.77e-04
after 20 steps back: 9.54e-07
tanh derivative 1 - h^2: [1.0, 0.75, 0.19, 0.0199]
```

### 6.2 Intermediate example

Measure the real gradient that a vanilla RNN's last output sends back to its first input and its last input for different sequence lengths.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
rnn = nn.RNN(input_size=1, hidden_size=32, batch_first=True)

for steps in (5, 10, 25, 50, 100):
    x = torch.randn(1, steps, 1, requires_grad=True)
    out, _ = rnn(x)
    out[:, -1].sum().backward()
    first = x.grad[0, 0].abs().item()
    last = x.grad[0, -1].abs().item()
    print(f"T={steps:3d}  grad at first input {first:.1e}  grad at last input {last:.1e}")
```

```text
T=  5  grad at first input 5.5e-02  grad at last input 2.5e-01
T= 10  grad at first input 4.4e-03  grad at last input 2.9e-01
T= 25  grad at first input 4.3e-06  grad at last input 2.5e-01
T= 50  grad at first input 1.3e-11  grad at last input 2.6e-01
T=100  grad at first input 1.0e-22  grad at last input 2.6e-01
```

The gradient for the last input stays around 0.25 while the gradient for the first input falls by about 10 times every 2 to 3 steps. At 100 steps it is effectively zero in float32 training.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Sepp Hochreiter analysed vanishing gradients in his 1991 diploma thesis and Bengio Simard and Frasconi showed in 1994 that gradient based learning of long term dependencies is hard. These results led directly to the LSTM published by Hochreiter and Schmidhuber in 1997 which is covered in the next module.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example showing how the size of W_hh controls vanishing. W_hh is set to an orthogonal matrix scaled by 0.5 0.9 or 1.0 and the code compares the gradient that reaches step 0 with the gradient at step 49.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)

def grad_ratio(scale, steps=50):
    cell = nn.RNNCell(1, 32)
    with torch.no_grad():
        nn.init.orthogonal_(cell.weight_hh)
        cell.weight_hh.mul_(scale)
    h = torch.zeros(1, 32)
    states = []
    for _ in range(steps):
        h = cell(torch.randn(1, 1) * 0.1, h)
        h.retain_grad()
        states.append(h)
    states[-1].sum().backward()
    return states[0].grad.norm().item() / states[-1].grad.norm().item()

for scale in (0.5, 0.9, 1.0):
    print(f"W_hh scale {scale}: gradient at step 0 / step 49 = {grad_ratio(scale):.1e}")
```

```text
W_hh scale 0.5: gradient at step 0 / step 49 = 6.0e-16
W_hh scale 0.9: gradient at step 0 / step 49 = 1.5e-04
W_hh scale 1.0: gradient at step 0 / step 49 = 1.1e-01
```

### 7.2 Code explanation

- nn.init.orthogonal_ makes W_hh a rotation that neither stretches nor shrinks vectors and mul_(scale) then shrinks it on purpose.
- Small inputs (times 0.1) keep tanh out of saturation so the effect of W_hh is easy to see.
- retain_grad() keeps the gradient for each hidden state and the ratio compares step 0 with step 49.
- With scale 0.5 the early gradient is about 10⁻¹⁶ of the late one. With scale 1.0 it keeps about 11 percent which is why orthogonal initialisation helps vanilla RNNs.

### 7.3 Best coding practices

- Use LSTM or GRU from the next module for any task with dependencies longer than about 10 to 20 steps.
- If you must use a vanilla RNN initialise W_hh orthogonally and keep inputs scaled so tanh does not saturate.
- Log the gradient at early and late time steps as in section 6.2 to confirm vanishing rather than guessing.
- Remember that gradient clipping fixes exploding gradients only. It does nothing for vanishing ones.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch and Keras provide LSTM and GRU layers that are the standard fix.
- torch.nn.init.orthogonal_ and Keras Orthogonal initializer for recurrent weights. Keras LSTM and GRU already use orthogonal recurrent initialisation by default.
- Training dashboards such as TensorBoard or Weights and Biases for logging gradient norms per layer.

### 8.2 Frameworks

Frameworks give you the tools (gated layers and initialisers) but they do not warn you about vanishing gradients. You have to measure gradients yourself.

### 8.3 Tools

Hooks or retain_grad() give per step gradients. Plot them on a log scale against time step. A straight downward line is the signature of vanishing gradients.

### 8.4 When to use each

If the dependency is short a vanilla RNN with good initialisation is fine. If it is long use LSTM or GRU. If it is very long or the data is text consider attention based models from later modules.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Knowing this problem explains why vanilla RNNs forget beyond about 10 to 20 steps.
- It tells you which fixes help (gating orthogonal initialisation skip paths) and which do not (gradient clipping a bigger hidden state).
- The same idea explains residual connections and normalisation in deep networks.

### 9.2 Drawbacks

- The model still trains and its loss still falls so the problem is easy to miss.
- It cannot be fixed by tuning the learning rate because long range terms are many orders of magnitude smaller than short range ones.
- Detecting it needs per step gradient measurements that most training loops do not log by default.

### 9.3 Trade-offs

The fixes have small costs. An LSTM has 4 times and a GRU 3 times the parameters of a vanilla RNN of the same hidden size and both are slower per step but they learn dependencies a vanilla RNN never will.

### 9.4 Common mistakes

- Blaming the data when a vanilla RNN ignores the start of long sequences.
- Using gradient clipping and expecting it to fix vanishing gradients.
- Using sigmoid as the recurrent activation which shrinks gradients even faster than tanh.
- Initialising W_hh with very small random values so it shrinks the gradient at every step.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is to use gated recurrent layers or attention models for long sequences and to treat vanilla RNNs as baselines only.

### 10.2 Optimization techniques

Orthogonal or identity based initialisation of W_hh (as in the IRNN of Le Jaitly and Hinton 2015) and keeping activations away from saturation help a vanilla RNN reach a bit further back.

### 10.3 Performance recommendations

Switch to LSTM or GRU from the next module as soon as gradient measurements show long range terms vanishing. Do not spend days tuning a vanilla RNN.

---

## 11. Real Company Usage

### 11.1 Research history

Hochreiter's 1991 thesis and Bengio Simard and Frasconi's 1994 paper Learning Long Term Dependencies with Gradient Descent is Difficult identified the problem. Pascanu Mikolov and Bengio's 2013 paper On the difficulty of training recurrent neural networks gave the singular value conditions used in section 3.2.

### 11.2 Google

Google's 2016 neural machine translation system used stacked LSTM layers with residual connections between layers. Both choices exist to keep gradients from vanishing through time and through depth.

### 11.3 Microsoft Research

Microsoft Research's ResNet paper (He and others 2015) applied the same lesson to very deep image networks. Skip connections give the gradient a direct path so it does not vanish through 100 or more layers.

### 11.4 Production architecture

Production sequence models avoid vanishing gradients by design. Recurrent systems use LSTM or GRU and transformers use residual connections and attention which links any two positions in a single step.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a task that needs long range memory show that a vanilla RNN fails because of vanishing gradients and show that a gated layer does better.

### 12.2 Step-by-step implementation

1. Create sequences of length T with a 1 or 0 at step 0 and random noise afterwards. The label is the value at step 0.
2. Train a vanilla RNN for T = 5 20 and 50 and record accuracy.
3. Log the gradient at the first input as in section 6.2 during training.
4. Repeat with orthogonal W_hh initialisation and note any change.
5. After the next module repeat with nn.LSTM and compare.

### 12.3 Production-ready approach

In production pick gated or attention based layers for long sequences from the start and keep gradient monitoring in the training dashboard.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The common failure is a model that trains without errors and reaches decent loss yet ignores information more than a few steps back. Accuracy on examples that need the early context stays at chance.

### 13.2 Debugging techniques

Build a test set where the answer depends only on early inputs. If accuracy there is at chance while the overall loss looks fine measure per step gradients as in section 6.2 to confirm vanishing gradients.

### 13.3 Monitoring

Track the norm of the recurrent weight gradients and if possible the gradient at early time steps on a fixed probe batch throughout training.

### 13.4 Logging

Log sequence length initialisation scheme and activation choice with gradient statistics so you can tell which change helped.

### 13.5 Security

There are no security concerns unique to vanishing gradients.

### 13.6 Cost optimization

Measuring gradients early in a run saves days of training a vanilla RNN that cannot learn the required long range pattern.

---

## 14. Summary

### 14.1 Key takeaways

- Vanishing gradients come from multiplying by W_hhᵀ and tanh derivatives at every step back.
- Long range gradient terms shrink roughly exponentially with distance while short range terms stay healthy.
- The model then learns only short patterns and ignores early context.
- LSTM and GRU in the next module are the standard fix. Gradient clipping does not help.

### 14.2 Important points to remember

- The longer the dependency the worse the problem.
- Measure per step gradients to confirm it.
- The next lesson covers the exploding gradient problem the opposite case where the same product grows out of control.

### 14.3 Quick revision

The vanishing gradient problem is the repeated backward multiplication in BPTT shrinking long range gradient terms to almost nothing so a vanilla RNN cannot learn dependencies more than a few steps long. Gated layers good initialisation and skip paths help but clipping does not. The next lesson covers the exploding gradient problem where the same product grows out of control instead.

