# Optimizers

*AI Engineer › Fine-Tuning › Training Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/optimizers

The previous lesson covered loss functions which turn predictions into a single number and let loss.backward() compute gradients. This lesson introduces optimizers from torch.optim the algorithms that turn those gradients into actual weight updates.

![Computed gradients with an optimizer deciding how to use them updating weights intelligently](../images/optimizers/1785863976265-799789465.png)

*This is exactly what an optimizer does: it takes computed gradients and decides intelligently how to turn them into actual weight updates.*

---

## 1. Introduction

### 1.1 What is it?

An optimizer is the object that updates a model's weights using their gradients. In PyTorch you create one from torch.optim by passing it model.parameters() and a learning rate. Each call to optimizer.step() reads the .grad of every parameter and changes the weights. Some optimizers such as Adam also keep extra memory about past gradients for every weight.

### 1.2 Why does it exist?

loss.backward() only tells you the direction that increases the loss for each weight. Something still has to move every weight a small step the other way and do it for millions of weights. Writing that loop by hand is easy for one tensor but error prone for a whole model. Plain steps can also be slow on bumpy loss surfaces so better rules such as momentum and Adam were invented.

### 1.3 Why should you learn it?

Loss functions gave you a number and autograd gave you gradients. The optimizer is the last piece needed for learning. The three lines optimizer.zero_grad() then loss.backward() then optimizer.step() appear in every training loop you will write in this course starting with the Training Pipeline module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A driver who remembers recent road conditions can adjust their speed more smartly than one reacting only to what is directly ahead. Optimizers use a similar kind of memory to make smarter weight updates.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team trains a small text classifier with plain SGD and a learning rate of 0.01. After an hour the loss has barely moved. Switching to SGD with momentum or to AdamW with the same budget reaches a much lower loss because these optimizers keep moving in directions that gradients agree on. Choosing the optimizer is a one line change but it can decide whether a run succeeds.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The loss functions lesson ended with gradients sitting in .grad on each parameter. Nothing changes in the model until an optimizer reads those gradients and updates the weights. The optimizer is what actually performs learning.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Optimizer | The object from torch.optim that turns gradients into weight updates |
| Learning rate (lr) | How big each update step is. Too high diverges and too low is slow |
| SGD | Stochastic gradient descent. The update is w = w - lr * grad |
| Momentum | Keeps a running velocity of past gradients so steps build up in consistent directions. Set with momentum=0.9 in torch.optim.SGD |
| Adam | Keeps a running mean (exp_avg) and a running mean of squared gradients (exp_avg_sq) for every weight and gives each weight its own effective step size |
| AdamW | Adam with weight decay applied directly to the weights instead of through the gradient. The usual default for transformers |
| Weight decay | Shrinks weights a little every step to reduce overfitting |
| zero_grad | Clears the .grad of every parameter. Needed because backward adds to existing gradients |
| Optimizer state | The extra tensors an optimizer keeps between steps. Saved with optimizer.state_dict() |

### 3.2 Fundamental principles

Plain gradient descent moves each weight by lr times its gradient. If the gradient is -20 and lr is 0.1 the weight goes up by 2. Momentum adds memory. PyTorch's SGD keeps a buffer v = momentum * v + grad and moves by lr * v so a direction that keeps appearing gets faster. Adam goes further and divides each weight's average gradient by the square root of its average squared gradient. Weights with large noisy gradients take smaller steps and weights with small steady gradients take larger ones.

![Plain gradient descent updating directly using raw gradient compared with modern optimizer tracking history for smarter updates](../images/optimizers/1785863978594-692364146.png)

*This comparison is exactly why modern optimizers covered in more detail in a later module generally outperform plain gradient descent.*

### 3.3 Important components

- The parameters you hand over with model.parameters(). The optimizer only updates tensors it was given.
- The hyperparameters such as lr momentum betas and weight_decay.
- The optimizer state such as momentum buffers or Adam's exp_avg and exp_avg_sq kept for each weight.
- Param groups which let different parts of a model use different settings.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Create the optimizer once with torch.optim.AdamW(model.parameters(), lr=1e-3).
> - At each step call optimizer.zero_grad() to clear old gradients.
> - Run the forward pass and compute the loss then call loss.backward().
> - Call optimizer.step() to update every weight using its gradient and the optimizer state.

### 4.2 Internal processing

optimizer.step() loops over each param group and each parameter in it. A parameter whose .grad is None is skipped. For SGD it applies w = w - lr * grad and adds the momentum buffer if momentum is set. For Adam it updates exp_avg and exp_avg_sq with the new gradient and applies a bias correction for the first few steps. It then moves the weight by lr * exp_avg / (sqrt(exp_avg_sq) + eps). The update happens in place under no_grad so autograd does not record it.

![A gradient from the current step combined with optimizer memory producing a smarter adjusted update applied to weights](../images/optimizers/1785863980229-516396758.png)

*This flow is exactly how modern optimizers improve on simply applying raw gradients directly.*

### 4.3 Data flow

Weights flow forward into the model and produce a loss. Gradients flow backward from the loss into .grad on each weight. The optimizer then reads .grad and its own state and writes new values into the weights. optimizer.zero_grad() resets .grad to None so the next backward starts fresh. The main families are SGD with or without momentum and the adaptive Adam family including AdamW.

![Common optimizer families including SGD using raw gradients and the Adam family tracking gradient history](../images/optimizers/1785863981930-559260455.png)

*This is exactly the choice explored in much more depth in the dedicated Optimizers module later in this course.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A training loop has an optimizer chosen for the run with optimizer state tracked across training steps updating weights more effectively over time.

![A training loop with an optimizer chosen for the run optimizer state tracked across steps weights updated more effectively](../images/optimizers/1785863983609-328663751.png)

*This end-to-end view is exactly how the optimizer fits as a core component of the overall training loop.*

### 5.2 Component interaction

- The next lesson covers the forward pass which produces the predictions the loss is computed from.
- This builds on loss functions from the previous lesson since optimizer.step() uses the gradients created by loss.backward().
- It connects to the learning rate scheduler lesson in the Training Pipeline module which changes the optimizer's lr during training.

### 5.3 Scalability considerations

Optimizer state costs memory. SGD with momentum keeps one extra tensor per weight and Adam keeps two. A model with 1 billion float32 parameters needs about 4 GB for the weights and another 8 GB for Adam's state before counting gradients. Large model training uses tricks such as mixed precision and sharding the optimizer state across GPUs covered later in this course.

### 5.4 Where it fits in production

In production code AdamW is the common default for transformers and fine tuning while SGD with momentum is still widely used for CNN image models. The optimizer is created once and its state_dict is saved in every checkpoint together with the model so training can resume exactly.

---

## 6. Examples

### 6.1 Beginner example

One optimizer step done by hand and by torch.optim.SGD. The weight after optimizer.step() matches w - lr * grad exactly.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
model = nn.Linear(1, 1)
optimizer = torch.optim.SGD(model.parameters(), lr=0.1)

x = torch.tensor([[1.0], [2.0], [3.0]])
y = torch.tensor([[3.0], [5.0], [7.0]])

loss = nn.MSELoss()(model(x), y)
loss.backward()

w_before = model.weight.item()
grad = model.weight.grad.item()
print("weight before:", round(w_before, 4))
print("gradient:", round(grad, 4))
print("expected after w - lr * grad:", round(w_before - 0.1 * grad, 4))

optimizer.step()
print("weight after optimizer.step():", round(model.weight.item(), 4))
```

```text
weight before: -0.0075
gradient: -20.5908
expected after w - lr * grad: 2.0516
weight after optimizer.step(): 2.0516
```

### 6.2 Intermediate example

Gradients add up across backward calls until you clear them. This example shows the weight gradient doubling when zero_grad is skipped and then looks inside Adam's state after one step.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
model = nn.Linear(1, 1)
optimizer = torch.optim.Adam(model.parameters(), lr=0.01)
x = torch.tensor([[1.0], [2.0]])
y = torch.tensor([[3.0], [5.0]])

for step in range(2):
    loss = nn.MSELoss()(model(x), y)
    loss.backward()
    print(f"step {step} weight grad without zero_grad:", round(model.weight.grad.item(), 4))

optimizer.zero_grad()
print("after zero_grad:", model.weight.grad)

loss = nn.MSELoss()(model(x), y)
loss.backward()
optimizer.step()
state = optimizer.state_dict()["state"][0]
print("Adam keeps per weight:", sorted(state.keys()))
print("exp_avg shape matches weight:", tuple(state["exp_avg"].shape) == tuple(model.weight.shape))
```

```text
step 0 weight grad without zero_grad: -11.4281
step 1 weight grad without zero_grad: -22.8562
after zero_grad: None
Adam keeps per weight: ['exp_avg', 'exp_avg_sq', 'step']
exp_avg shape matches weight: True
```

Since PyTorch 2.0 zero_grad sets gradients to None by default instead of filling them with zeros. Adam stores exp_avg and exp_avg_sq with the same shape as each weight which is why it needs about twice the parameter memory.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Fine tuning a BERT style model with Hugging Face Transformers uses AdamW by default with a small learning rate such as 2e-5 and a weight decay of about 0.01. Bias and LayerNorm weights are usually put in a separate param group with weight_decay=0.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete script that trains the same small network to fit y = x squared with three optimizers and the same learning rate and number of steps.

```python
import torch
import torch.nn as nn

def train(optimizer_name, steps=100):
    torch.manual_seed(0)
    model = nn.Sequential(nn.Linear(1, 16), nn.ReLU(), nn.Linear(16, 1))
    if optimizer_name == "sgd":
        optimizer = torch.optim.SGD(model.parameters(), lr=0.01)
    elif optimizer_name == "sgd_momentum":
        optimizer = torch.optim.SGD(model.parameters(), lr=0.01, momentum=0.9)
    else:
        optimizer = torch.optim.AdamW(model.parameters(), lr=0.01, weight_decay=0.01)

    loss_fn = nn.MSELoss()
    x = torch.linspace(-2, 2, 64).unsqueeze(1)
    y = x ** 2

    for step in range(steps):
        optimizer.zero_grad()
        loss = loss_fn(model(x), y)
        loss.backward()
        optimizer.step()
    return loss.item()

if __name__ == "__main__":
    for name in ["sgd", "sgd_momentum", "adamw"]:
        print(f"{name:13s} final loss: {train(name):.4f}")
```

```text
sgd           final loss: 0.7411
sgd_momentum  final loss: 0.0406
adamw         final loss: 0.1510
```

With the same lr of 0.01 plain SGD is still far from the curve after 100 steps. Momentum and AdamW get much closer. The best optimizer depends on the problem and the learning rate so treat these numbers as an example and not a ranking.

### 7.2 Code explanation

- Each run resets the seed so all three start from identical weights.
- torch.optim.SGD with momentum=0.9 keeps a velocity buffer per weight. torch.optim.AdamW keeps two running averages and applies decoupled weight decay.
- The loop follows the standard order zero_grad then forward and loss then backward then step.
- The returned value is the last training loss after 100 steps.

### 7.3 Best coding practices

- Create the optimizer after the model is built and moved to its device and pass model.parameters().
- Call optimizer.zero_grad() once per step before loss.backward().
- Start with AdamW at lr=1e-3 for new models or 2e-5 to 5e-5 for fine tuning transformers. Use SGD with momentum=0.9 when following a CNN recipe.
- Save optimizer.state_dict() with the model checkpoint.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- torch.optim provides SGD Adam AdamW RMSprop Adagrad and more.
- torch.optim.lr_scheduler changes the learning rate of an optimizer over time.
- Hugging Face Transformers Trainer creates an AdamW optimizer for you and exposes lr and weight_decay as TrainingArguments.
- bitsandbytes provides 8 bit Adam variants that cut optimizer memory for large models.

### 8.2 Frameworks

PyTorch Lightning and the Hugging Face Trainer both build on torch.optim. In Lightning you return the optimizer from configure_optimizers and the framework calls zero_grad backward and step for you.

### 8.3 Tools

TensorBoard or Weights & Biases plots loss curves for runs with different optimizers side by side. Logging the current lr from optimizer.param_groups[0]['lr'] helps when a scheduler is changing it.

### 8.4 When to use each

Use AdamW as the default for transformers MLPs and most new models. Use SGD with momentum when a well known recipe for CNNs uses it since it often generalises well on image tasks. Use plain SGD mainly to learn how optimizers work.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- One line swaps between optimizers since all share the same zero_grad and step interface.
- Adaptive optimizers like AdamW work well with little tuning across many model types.
- Momentum speeds up progress in consistent directions and damps oscillation.

### 9.2 Drawbacks

- Adam and AdamW need two extra tensors per weight which matters for large models.
- No optimizer is best for every problem and the learning rate still has to be tuned.

### 9.3 Trade-offs

SGD uses the least memory and is simple but needs careful learning rate tuning. Momentum adds one buffer and usually trains much faster. AdamW adds two buffers and is the most forgiving about learning rate.

### 9.4 Common mistakes

- Forgetting optimizer.zero_grad() so gradients keep adding up across steps.
- Creating the optimizer before adding new layers to the model so the new layers are never updated.
- Using Adam with weight_decay when AdamW was intended. In Adam the decay is mixed into the gradient and behaves differently.
- Using the same learning rate when switching optimizers. Adam usually needs a much smaller lr than SGD.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is AdamW with a warmup and decay learning rate schedule for transformers and SGD with momentum and a step or cosine schedule for many vision models. Settings are copied from a published recipe and then tuned.

### 10.2 Optimization techniques

Use param groups to give different parts of a model different settings such as a smaller lr for a pretrained backbone or no weight decay for biases.

```python
import torch
import torch.nn as nn

model = nn.Sequential(nn.Linear(4, 8), nn.ReLU(), nn.Linear(8, 1))
optimizer = torch.optim.AdamW([
    {"params": model[0].parameters(), "lr": 1e-4},
    {"params": model[2].parameters()},
], lr=1e-3, weight_decay=0.01)

for i, group in enumerate(optimizer.param_groups):
    print(f"group {i}: lr={group['lr']} weight_decay={group['weight_decay']} tensors={len(group['params'])}")
```

```text
group 0: lr=0.0001 weight_decay=0.01 tensors=2
group 1: lr=0.001 weight_decay=0.01 tensors=2
```

### 10.3 Performance recommendations

Run a short learning rate sweep such as 1e-4 3e-4 and 1e-3 for a few hundred steps before a long run. On CUDA many optimizers accept foreach=True or fused=True which update all parameters in fewer kernel launches.

---

## 11. Real Company Usage

### 11.1 Google

Adagrad from 2011 was co-authored by Yoram Singer of Google and the Lion optimizer was published by Google researchers in 2023. Adagrad ships in torch.optim and Lion is available in add on libraries.

### 11.2 OpenAI

Adam was introduced by Kingma and Ba in 2014 and Kingma was later a founding research scientist at OpenAI. The GPT-3 paper reports training with Adam using beta1 of 0.9 and beta2 of 0.95.

### 11.3 Meta

Meta's Llama 2 paper reports AdamW with a cosine learning rate schedule and weight decay of 0.1 for pretraining.

### 11.4 Hugging Face

The Transformers Trainer uses AdamW from torch.optim by default and the library's examples commonly set weight decay only on non bias weights.

### 11.5 torchvision

The torchvision reference training scripts for ResNet use SGD with momentum 0.9 and weight decay 1e-4.

### 11.6 Loshchilov and Hutter

The AdamW paper Decoupled Weight Decay Regularization showed that applying weight decay directly to weights works better than L2 inside Adam. PyTorch added it as torch.optim.AdamW.

### 11.7 Production architecture

A typical production training pipeline stores the optimizer name lr betas and weight decay in a config file and saves the optimizer state with every checkpoint so a crashed run can resume without a jump in the loss.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a script that trains the same small network on the same data with SGD SGD with momentum and AdamW and plots their loss curves.

### 12.2 Step-by-step implementation

1. Generate data such as y = x squared with torch.linspace and build a two layer model with nn.Sequential.
2. Write a train function that takes an optimizer name and returns the loss at every step.
3. Seed the model the same way for each run and train each optimizer for 200 steps.
4. Plot the three loss curves and then try two other learning rates to see how the ranking changes.

### 12.3 Production-ready approach

A production version reads the optimizer settings from a config logs the loss and lr every step and saves model.state_dict() and optimizer.state_dict() together in each checkpoint.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Two common bugs are forgetting zero_grad which makes gradients grow every step as shown in section 6.2 and creating the optimizer from an old model object. If you replace a layer or rebuild the model after creating the optimizer the optimizer keeps updating the old tensors and the new layer never trains.

### 13.2 Debugging techniques

Save a copy of a weight before optimizer.step() and compare after. If nothing changed check that .grad is not None for that parameter and that the parameter is inside optimizer.param_groups. If the loss jumps to nan lower the lr or add gradient clipping.

### 13.3 Monitoring

Track the training loss the current lr and the gradient norm. A loss that bounces up and down suggests the lr is too high for the optimizer. A loss that falls very slowly suggests it is too low.

### 13.4 Logging

Log the optimizer class and every hyperparameter including lr betas momentum eps and weight_decay for every run. Optimizer settings are as important as model settings for reproducing a result.

### 13.5 Security

Optimizer checkpoints are loaded with torch.load which uses pickle. Load optimizer state only from your own runs or trusted sources and keep the weights_only=True default.

### 13.6 Cost optimization

Adam's two extra tensors per weight can decide whether a model fits on one GPU. For large models consider 8 bit optimizers or sharded optimizer state. A better optimizer and lr often reach the target loss in fewer steps which saves more compute than any other change.

---

## 14. Summary

### 14.1 Key takeaways

- An optimizer from torch.optim turns gradients into weight updates.
- SGD steps by lr times the gradient. Momentum adds a velocity and AdamW adapts the step for each weight.
- Every training step is zero_grad then backward then step.

### 14.2 Important points to remember

- Pass model.parameters() when creating the optimizer and clear gradients every step.
- Adam style optimizers need about twice the parameter memory for their state.
- The next lesson covers the forward pass which is the first step of every training iteration before the loss and the optimizer step.

### 14.3 Quick revision

An optimizer reads the gradients left by loss.backward() and updates every weight. SGD momentum and AdamW are the main choices and each step follows zero_grad backward and step. The next lesson covers the forward pass which is the first step of every training iteration before the loss and the optimizer step.

