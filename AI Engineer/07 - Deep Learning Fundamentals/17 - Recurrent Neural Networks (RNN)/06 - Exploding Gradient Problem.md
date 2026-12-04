# Exploding Gradient Problem

*AI Engineer › Deep Learning Fundamentals › Recurrent Neural Networks (RNN)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/exploding-gradient-problem

The previous lesson covered the vanishing gradient problem where gradients shrink towards zero over long chains. This lesson closes the module with the opposite failure: gradients that grow out of control.

![A gradient growing repeatedly going backward through time making training unstable](../images/exploding-gradient-problem/1785843676175-234684689.png)

*This is exactly what the exploding gradient problem is: gradients grow so large going backward that training becomes unstable.*

---

## 1. Introduction

### 1.1 What is it?

The exploding gradient problem happens when gradients grow extremely large as they flow backward through many time steps. One huge gradient produces a huge weight update that can wreck a model that was training well and can even turn the loss into inf or NaN.

### 1.2 Why does it exist?

BPTT from earlier in this module multiplies the gradient by W_hhᵀ · diag(1 - h_t²) at every step back. When W_hh stretches vectors (its largest singular value is well above 1) and the units are not saturated each step can make the gradient bigger and k steps multiply that growth k times. Pascanu Mikolov and Bengio (2013) showed that a largest singular value above 1 is necessary for long term gradients to explode in a tanh RNN.

### 1.3 Why should you learn it?

Exploding gradients are the cause of many sudden loss spikes and NaN crashes in recurrent training. The fix gradient clipping is simple but you need to know when and why to use it. Together with the previous lesson this explains the full set of problems that LSTM and GRU in the next module were built to ease.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A small sound repeatedly amplified by a chain of microphones and speakers can quickly turn into an overwhelming uncontrollable screech of feedback. The exploding gradient problem causes a similar runaway amplification effect for the training signal traveling backward through many time steps.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team training a recurrent network notices the training loss suddenly spikes to an enormous value or turns into an invalid number partway through training. The exploding gradient problem is a very likely cause of this exact kind of instability.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without this idea a loss that jumps from 0.3 to 10⁶ in one step or a run that ends in NaN after hours of training looks like random bad luck. With it you know to check the gradient norm and add clipping.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Exploding gradient | A gradient that grows extremely large as it flows backward through many steps |
| Gradient norm | The overall size of all gradients combined (the square root of the sum of squares) |
| Gradient clipping by norm | Rescaling all gradients together when their total norm is above a threshold. Covered in the Gradient Clipping lesson of the Regularization Techniques module |
| Gradient clipping by value | Capping each gradient element to a range such as -1 to 1 |
| Training instability | Sudden loss spikes or NaN values caused by extreme weight updates |

### 3.2 Fundamental principles

Each backward step multiplies the gradient by a matrix that can stretch it. If the stretch is consistently above 1 the gradient grows roughly exponentially with the number of steps. In float32 any value above about 3.4 × 10³⁸ becomes inf and inf multiplied by 0 becomes NaN which then spreads into every weight.

![Each backward step multiplying the gradient by a value greater than one repeating this multiplication many times growing the gradient fast and gradients becoming enormous even infinite](../images/exploding-gradient-problem/1785769758308-626574211.png)

*This repeated growing multiplication is the precise mathematical mirror image of the vanishing gradient problem covered in the previous lesson.*

### 3.3 Important components

- Repeated multiplication by W_hhᵀ during BPTT the same operation that causes vanishing but now growing.
- Large recurrent weights: a W_hh whose largest singular value is above 1 stretches the gradient at every step.
- Unsaturated or ReLU units: tanh near 0 and active ReLU units have derivative close to 1 so they do not damp the growth.
- Gradient clipping from the Regularization Techniques module which caps the size of the update.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Compute the gradient of the loss at the last time step.
> - Step back once: multiply by W_hhᵀ and the activation derivative.
> - If W_hh stretches the gradient and the units are not saturated the gradient is now larger.
> - Repeat over many steps so the growth compounds.
> - The optimiser applies a huge update. The loss spikes and weights may become inf or NaN.

### 4.2 Internal processing

Exploding gradients usually show up as rare spikes rather than constant growth. Pascanu and others described cliffs in the loss surface of RNNs: regions where the loss changes very sharply. Most steps are normal but when training reaches a cliff the gradient is enormous and one update throws the weights far away.

### 4.3 Data flow

The gradient signal flows backward through the unrolled chain and grows at every step where W_hh stretches it. The weight update at the end uses this huge total gradient.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A huge gradient causes an enormous weight update that pushes the weights to extreme values. Training loss suddenly spikes or becomes NaN and the run may never recover.

![A huge gradient causing an enormous weight update this pushing weights to extreme unstable values and training loss suddenly spiking or becoming an invalid number](../images/exploding-gradient-problem/1785769759795-229091004.png)

*This practical consequence sudden training instability is exactly why exploding gradients are such a disruptive problem in practice.*

### 5.2 Component interaction

- The exploding gradient problem is the mirror image of the vanishing gradient problem from the previous lesson and both come from BPTT.
- Gradient clipping from the Gradient Clipping lesson in the Regularization Techniques module is the standard direct fix.
- LSTM and GRU in the next module ease vanishing gradients but can still explode so clipping is still used with them.
- This lesson closes the recurrent neural network module before LSTM and GRU in the next module.

### 5.3 Scalability considerations

Longer sequences give more steps for the gradient to grow through. Large learning rates make each exploding gradient do more damage. ReLU recurrent networks explode more easily than tanh ones because ReLU does not squash large values.

### 5.4 Where it fits in production

Production training pipelines apply gradient norm clipping on every update as a standard safeguard for recurrent models and for transformers too. They also log the pre clipping gradient norm so spikes are visible.

---

## 6. Examples

### 6.1 Beginner example

Multiply a gradient of 1 by 2 at every step back. After 10 steps it is about 1,000 and after 50 steps about 10¹⁵. In float32 it overflows to inf at step 128 and any later multiplication by 0 gives NaN.

```python
import torch

gradient = torch.tensor(1.0)
for step in range(1, 131):
    gradient = gradient * 2.0
    if step in (10, 50, 127, 128):
        print(f"after {step:3d} steps back: {gradient.item():.3e}")

print("inf times 0 gives:", (gradient * 0).item())
```

```text
after  10 steps back: 1.024e+03
after  50 steps back: 1.126e+15
after 127 steps back: 1.701e+38
after 128 steps back: inf
inf times 0 gives: nan
```

### 6.2 Intermediate example

Measure a real ReLU RNN cell with an orthogonal W_hh scaled by 1.0 1.5 2.0 and 3.0. The code compares the gradient reaching step 0 with the gradient at step 29.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)

def grad_ratio(scale, steps=30):
    cell = nn.RNNCell(1, 32, nonlinearity="relu")
    with torch.no_grad():
        nn.init.orthogonal_(cell.weight_hh)
        cell.weight_hh.mul_(scale)
        cell.bias_hh.zero_()
        cell.bias_ih.zero_()
    h = torch.zeros(1, 32)
    states = []
    for _ in range(steps):
        h = cell(torch.rand(1, 1), h)
        h.retain_grad()
        states.append(h)
    states[-1].sum().backward()
    return states[0].grad.norm().item() / states[-1].grad.norm().item()

for scale in (1.0, 1.5, 2.0, 3.0):
    print(f"W_hh scale {scale}: gradient at step 0 / step 29 = {grad_ratio(scale):.1e}")
```

```text
W_hh scale 1.0: gradient at step 0 / step 29 = 2.0e-03
W_hh scale 1.5: gradient at step 0 / step 29 = 5.8e+01
W_hh scale 2.0: gradient at step 0 / step 29 = 5.9e+04
W_hh scale 3.0: gradient at step 0 / step 29 = 1.7e+10
```

At scale 1.0 the early gradient is still small because ReLU switches some units off. From 1.5 onwards the early gradient is larger than the late one and at 3.0 it is ten billion times larger. Small changes in W_hh flip the network from vanishing to exploding.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Mikolov's RNN language model work in the early 2010s used gradient clipping to train recurrent language models stably and Pascanu Mikolov and Bengio (2013) made norm clipping the standard. The PyTorch word language model example and most LSTM training recipes clip the gradient norm by default.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of an exploding gradient and norm clipping in PyTorch. A ReLU RNN gets an orthogonal W_hh scaled by 1.5 so the gradient explodes over 50 steps.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
rnn = nn.RNN(input_size=1, hidden_size=8, nonlinearity="relu", batch_first=True)
with torch.no_grad():
    nn.init.orthogonal_(rnn.weight_hh_l0)
    rnn.weight_hh_l0.mul_(1.5)

sequence = torch.rand(1, 50, 1)
target = torch.rand(1, 8)

output, hidden = rnn(sequence)
loss = nn.functional.mse_loss(hidden.squeeze(0), target)
loss.backward()

total_norm = torch.nn.utils.clip_grad_norm_(rnn.parameters(), max_norm=1.0)
clipped_norm = torch.norm(torch.stack([p.grad.norm() for p in rnn.parameters()]))

print(f"Total gradient norm before clipping: {total_norm.item():.2e}")
print(f"Total gradient norm after clipping: {clipped_norm.item():.2f}")
```

```text
Total gradient norm before clipping: 6.50e+10
Total gradient norm after clipping: 1.00
```

### 7.2 Code explanation

- Scaling an orthogonal W_hh by 1.5 makes every backward step stretch the gradient by up to 1.5 times so 50 steps can multiply it by billions.
- clip_grad_norm_ returns the total norm before clipping which is the number you should log.
- When the total norm is above max_norm every gradient is multiplied by max_norm / total_norm. The direction stays the same and only the size shrinks so the total becomes 1.0.
- Clipping happens after loss.backward() and before optimizer.step().

### 7.3 Best coding practices

- Clip by norm with clip_grad_norm_ on every update when training recurrent models. Values between 0.25 and 5 are common and 1.0 is a good start.
- Log the norm returned by clip_grad_norm_ so you know how often clipping triggers.
- Prefer norm clipping to value clipping because it keeps the gradient direction.
- Pass error_if_nonfinite=True during debugging to stop as soon as the gradient becomes inf or NaN.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch: torch.nn.utils.clip_grad_norm_ and clip_grad_value_.
- Keras: the clipnorm global_clipnorm and clipvalue arguments on every optimizer.
- Hugging Face Trainer: the max_grad_norm argument which defaults to 1.0.
- Optax for JAX: clip_by_global_norm chained before the optimiser.

### 8.2 Frameworks

Every major training framework has gradient clipping built in. Higher level trainers such as Hugging Face Trainer and PyTorch Lightning turn it on with a single setting.

### 8.3 Tools

TensorBoard or Weights and Biases plots of the pre clipping gradient norm show exploding gradient events as tall spikes. Pair them with the loss curve to see which spikes caused damage.

### 8.4 When to use each

Use norm clipping for recurrent models and transformers by default. Use value clipping only when a specific parameter group misbehaves. Lower the learning rate as well if clipping triggers on most steps.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Knowing this problem explains sudden loss spikes and NaN crashes in recurrent training.
- The standard fix gradient norm clipping is one line of code and costs almost nothing.
- Gradient norm logging gives an early warning before the run is ruined.

### 9.2 Drawbacks

- One bad update can undo hours of training and a NaN usually ends the run.
- Exploding events are rare so they can appear late in training after you thought the setup was stable.
- Clipping thresholds that are too low slow down learning and thresholds that are too high give little protection.

### 9.3 Trade-offs

Clipping trades a little tuning of the threshold for reliable protection. If clipping fires on almost every step the threshold is acting like a smaller learning rate and you should lower the learning rate instead.

### 9.4 Common mistakes

- Not clipping at all when training recurrent networks on long sequences.
- Clipping before loss.backward() or after optimizer.step() where it has no effect.
- With mixed precision forgetting to call scaler.unscale_(optimizer) before clipping so the threshold is applied to scaled gradients.
- Using a very large learning rate and relying on clipping alone to keep training stable.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice applies gradient norm clipping on every update for recurrent models and large transformers and logs the gradient norm as a core training metric.

### 10.2 Optimization techniques

Choose the threshold from data: train for a few hundred steps without clipping log the gradient norm and set the threshold a little above its typical value so it only fires on spikes.

### 10.3 Performance recommendations

Combine clipping with sensible initialisation such as orthogonal W_hh a moderate learning rate and a warmup period for the most stable training.

---

## 11. Real Company Usage

### 11.1 Research history

Pascanu Mikolov and Bengio's 2013 paper On the difficulty of training recurrent neural networks analysed exploding gradients and proposed clipping the gradient norm. It is now the standard fix.

### 11.2 Google

Google's 2014 sequence to sequence paper by Sutskever Vinyals and Le trained deep LSTMs with the gradient norm clipped at 5. Keras which Google maintains exposes clipnorm on every optimizer.

### 11.3 Hugging Face

The Hugging Face Trainer clips the gradient norm at 1.0 by default through max_grad_norm so most fine tuning runs in the open source ecosystem use clipping without the user setting it.

### 11.4 Production architecture

Production training loops run backward then clip the gradient norm and log it then step the optimiser. Alerts fire on NaN losses or sudden norm spikes so a bad run is stopped and resumed from the last checkpoint.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Make a recurrent network explode on purpose then make it stable with clipping and a better setup.

### 12.2 Step-by-step implementation

1. Build a ReLU RNN and scale its orthogonal W_hh by 1.5 as in section 7.1.
2. Train it on a 50 step regression task without clipping and log the loss and the gradient norm every step.
3. Note the step where the loss spikes or becomes NaN.
4. Add clip_grad_norm_ with max_norm=1.0 and train again with the same seed.
5. Try tanh instead of ReLU and a scale of 1.0 and compare how often clipping fires.

### 12.3 Production-ready approach

A production ready approach clips the gradient norm on every update logs the pre clipping norm saves checkpoints often and stops the run automatically on NaN.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a loss that becomes NaN with no clear cause. Another is clipping placed in the wrong spot in the training loop so it never affects the update.

### 13.2 Debugging techniques

When the loss spikes or turns NaN look at the gradient norm on the steps just before it. Turn on torch.autograd.set_detect_anomaly(True) to find the operation that first produced NaN and rerun from the last good checkpoint with clipping or a lower learning rate.

### 13.3 Monitoring

Monitor the pre clipping gradient norm and the fraction of steps where clipping fired. A rising norm over time is an early warning.

### 13.4 Logging

Log the clipping threshold the learning rate and the gradient norm for every step of every recurrent training run.

### 13.5 Security

There are no security concerns unique to exploding gradients. Unusual inputs in training data can trigger spikes so validate training data ranges.

### 13.6 Cost optimization

Clipping costs almost nothing per step and prevents wasted GPU hours on runs that crash with NaN. Frequent checkpoints reduce the cost of any run that still fails.

---

## 14. Summary

### 14.1 Key takeaways

- Exploding gradients happen when the backward product stretches the gradient at every step so it grows roughly exponentially.
- They cause huge weight updates sudden loss spikes and inf or NaN values.
- Gradient norm clipping is the standard fix and keeps the gradient direction.
- LSTM and GRU reduce vanishing gradients but are still trained with clipping.

### 14.2 Important points to remember

- Clip the gradient norm on every update when training recurrent models.
- Log the pre clipping gradient norm to see exploding events.
- This closes the recurrent neural network module. The next module starts with the LSTM architecture.

### 14.3 Quick revision

The exploding gradient problem is the backward product in BPTT growing out of control so one update throws the weights far away or turns them into NaN. Gradient norm clipping is the standard fix. This closes the recurrent neural network module from the vanilla RNN through both gradient problems. The next module covers LSTM and GRU starting with the LSTM architecture.

