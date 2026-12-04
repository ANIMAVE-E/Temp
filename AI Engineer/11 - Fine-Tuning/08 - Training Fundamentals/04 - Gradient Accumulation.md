# Gradient Accumulation

*AI Engineer › Fine-Tuning › Training Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/gradient-accumulation

The previous lesson covered mini-batches the basic unit of training. This lesson covers gradient accumulation a technique that simulates training with a much larger batch size without needing the memory a large batch would normally require.

![Several small mini-batches with gradients accumulated across them updating weights once as if one big batch](../images/gradient-accumulation/1785863715567-530987795.png)

*This is exactly what gradient accumulation does: it processes several small mini-batches accumulates their gradients and updates the model as if it had used one large batch.*

---

## 1. Introduction

### 1.1 What is it?

Gradient accumulation runs several small mini-batches through the model one after another and adds up their gradients before the optimizer updates the weights once. The result is the same update you would get from one large batch, but only one small mini-batch has to sit in GPU memory at a time.

### 1.2 Why does it exist?

Activation memory grows with batch size and sequence length. On a 16 GB or 24 GB GPU a 7B model in QLoRA often fits only 1 to 4 sequences of 2,048 tokens at once, while published fine-tuning recipes ask for effective batches of 16 to 128. Gradient accumulation closes that gap without buying a bigger GPU.

### 1.3 Why should you learn it?

Almost every fine-tuning config you will meet (Hugging Face Trainer, Axolotl, torchtune, DeepSpeed) has a gradient accumulation setting. If you do not understand it you cannot read a recipe, reproduce a result or explain why your loss curve differs from someone else's.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Saving up several small paychecks before making one larger purchase achieves the same result as receiving one big paycheck all at once. Gradient accumulation works the same way with training updates.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A startup in Bengaluru wants to fine-tune a 7B model on support tickets using a single rented 24 GB GPU. The recipe they follow uses a batch size of 32 but only 2 sequences fit in memory. Setting gradient accumulation to 16 gives them the same effective batch of 32 on the hardware they already pay for.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Mini-batches covered in the previous lesson are the basic training unit. Gradient accumulation shows how several small mini-batches can be combined to behave like one much larger one.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Accumulation steps | The number of mini-batches processed before a weight update happens |
| Effective batch size | The combined batch size gradient accumulation simulates |
| Gradient | The signal computed from a mini-batch used to update the model's weights |

### 3.2 Fundamental principles

The gradient of an average loss over a batch is the average of the per-example gradients. So if you split a batch of 32 into four mini-batches of 8, compute each mini-batch loss, divide it by 4 and call backward on each, PyTorch adds the four gradients into the same .grad buffers and you end up with exactly the gradient of the full batch of 32. Peak memory is set by the mini-batch of 8, not by 32.

![Direct large batch needing a lot of memory at once compared with gradient accumulation using small batches combined over several steps](../images/gradient-accumulation/1785863717561-771136679.png)

*This comparison is exactly why gradient accumulation is such a useful trick for training under memory constraints.*

### 3.3 Important components

- Accumulation steps covered in this lesson as the number of mini-batches combined before updating.
- Effective batch size covered here as the resulting simulated batch size.
- The gradient itself covered here as the value being accumulated across steps.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Clear gradients with optimizer.zero_grad().
> - Run a forward pass on one mini-batch and compute its loss.
> - Divide the loss by the number of accumulation steps and call backward. PyTorch adds the new gradients to whatever is already in .grad.
> - Repeat for the remaining mini-batches without calling optimizer.step().
> - After the last mini-batch, optionally clip gradients, call optimizer.step() once, update the scheduler and zero the gradients again.

### 4.2 Internal processing

PyTorch does not overwrite .grad on each backward call. It adds to it. Gradient accumulation simply relies on this behaviour: the optimizer step is delayed until N mini-batches have contributed. Dividing each loss by N turns the sum of N mean gradients into their average, so the update has the same scale as one big batch. Activations from each mini-batch are freed after its backward pass, which is why memory stays low.

![A small mini-batch processed gradients computed but not applied repeated for several mini-batches then summed gradients update weights once](../images/gradient-accumulation/1785863719183-317608843.png)

*This flow is exactly how gradient accumulation turns several small steps into one large effective training update.*

### 4.3 Data flow

Effective batch size = per device mini-batch size × accumulation steps × number of GPUs. With 2 sequences per device, 16 accumulation steps and 1 GPU the effective batch is 32. With 4 GPUs and the same settings it becomes 128. One optimizer step consumes the whole effective batch, so the number of optimizer steps per epoch is dataset size divided by effective batch size.

![Effective batch size formula as mini-batch size times accumulation steps achieving the same effective size with less peak memory](../images/gradient-accumulation/1785863720848-602732665.png)

*This is exactly the formula used to configure gradient accumulation for a desired effective batch size.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Limited GPU memory decides the mini-batch size. Gradient accumulation then decides how many mini-batches make one update, which gives the effective batch size the recipe asks for. The learning rate, warmup and scheduler are all counted in optimizer steps, so they see the effective batch, not the mini-batch.

![Limited GPU memory with gradient accumulation applied over steps simulating a larger batch size achieving stable training within memory limits](../images/gradient-accumulation/1785863722480-360633801.png)

*This end-to-end view is exactly how gradient accumulation fits into the broader memory optimization toolkit covered in the previous module.*

### 5.2 Component interaction

- The next lesson covers learning rate controlling how big each weight update is.
- This connects to mini-batches covered in the previous lesson as the basic unit being accumulated over multiple steps.
- It also connects to memory optimization covered in the previous module as one of the standard techniques for training under tight memory.

### 5.3 Scalability considerations

Accumulation lets you raise the effective batch size as far as you like, but bigger is not always better. Past a certain size each extra example adds little new information, so you spend more compute per update for little gain. In multi GPU training each micro step would normally trigger a gradient all-reduce. PyTorch DDP's no_sync() context and Accelerate's accumulate() skip that sync on the intermediate steps so communication happens only once per update.

### 5.4 Where it fits in production

In practice you first pick the largest mini-batch that fits (often with activation checkpointing and mixed precision switched on), then set accumulation steps so that the effective batch matches your target. The same config can then move between a single 24 GB GPU and an 8 GPU node by changing only the accumulation steps.

---

## 6. Examples

### 6.1 Beginner example

You want an effective batch of 32 but only 8 examples fit. Set accumulation steps to 4. The short PyTorch script in section 7 proves that four scaled mini-batches of 8 give exactly the same gradient as one batch of 32.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
model = nn.Linear(10, 1)
optimizer = torch.optim.AdamW(model.parameters(), lr=1e-3)
loss_fn = nn.MSELoss()
batches = [(torch.randn(8, 10), torch.randn(8, 1)) for _ in range(12)]
accumulation_steps = 4
updates = 0

optimizer.zero_grad()
for i, (xb, yb) in enumerate(batches):
    loss = loss_fn(model(xb), yb) / accumulation_steps
    loss.backward()
    is_last = (i + 1) == len(batches)
    if (i + 1) % accumulation_steps == 0 or is_last:
        torch.nn.utils.clip_grad_norm_(model.parameters(), max_norm=1.0)
        optimizer.step()
        optimizer.zero_grad()
        updates += 1

print("Micro batches seen:", len(batches))
print("Optimizer updates:", updates)

# Output:
# Micro batches seen: 12
# Optimizer updates: 3
```

### 6.2 Intermediate example

With Hugging Face Transformers you never write the loop yourself. You set per_device_train_batch_size and gradient_accumulation_steps in TrainingArguments and the Trainer handles loss scaling, delayed optimizer steps and step counting.

```python
from transformers import TrainingArguments

args = TrainingArguments(
    output_dir="qlora-run",
    per_device_train_batch_size=2,
    gradient_accumulation_steps=16,
    learning_rate=2e-4,
    report_to="none",
)

num_gpus = 1
effective = args.per_device_train_batch_size * args.gradient_accumulation_steps * num_gpus
print("Effective batch size:", effective)

# Output:
# Effective batch size: 32
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team wants to reproduce a QLoRA recipe written for a 48 GB GPU with a per device batch of 16, but they only have a 24 GB card. They drop the per device batch from 16 to 4 and set gradient accumulation to 4. The effective batch, the number of optimizer steps and the learning rate schedule all stay the same as the recipe, so their results are comparable.

---

## 7. Code Implementation

### 7.1 Complete implementation

This script trains a tiny linear model two ways: once with a full batch of 32 and once with four mini-batches of 8 using gradient accumulation. It then checks that both produce the same gradient.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
X = torch.randn(32, 10)
y = torch.randn(32, 1)
loss_fn = nn.MSELoss()

def fresh_model():
    torch.manual_seed(42)
    return nn.Linear(10, 1)

big = fresh_model()
loss_fn(big(X), y).backward()
full_grad = big.weight.grad.clone()

model = fresh_model()
optimizer = torch.optim.SGD(model.parameters(), lr=0.1)
micro_batch_size = 8
accumulation_steps = 4

optimizer.zero_grad()
for step in range(accumulation_steps):
    start = step * micro_batch_size
    xb = X[start:start + micro_batch_size]
    yb = y[start:start + micro_batch_size]
    loss = loss_fn(model(xb), yb) / accumulation_steps
    loss.backward()

accumulated_grad = model.weight.grad.clone()
optimizer.step()
optimizer.zero_grad()

print("Micro batch size:", micro_batch_size)
print("Effective batch size:", micro_batch_size * accumulation_steps)
print("Same gradient as one big batch:", torch.allclose(full_grad, accumulated_grad, atol=1e-6))

# Output:
# Micro batch size: 8
# Effective batch size: 32
# Same gradient as one big batch: True
```

### 7.2 Code explanation

- fresh_model() resets the seed so both runs start from identical weights.
- The first run computes the gradient of the full batch of 32 in one go.
- The second run divides each mini-batch loss by accumulation_steps and calls backward four times without stepping, so gradients add up in model.weight.grad.
- torch.allclose confirms the accumulated gradient matches the full batch gradient (tiny floating point differences are expected, so a tolerance is used).
- optimizer.step() and optimizer.zero_grad() are called only once, after all four mini-batches.

### 7.3 Best coding practices

- Prefer the framework option (gradient_accumulation_steps in Transformers, accumulate() in Accelerate, accumulate_grad_batches in Lightning) over a hand written loop.
- If you write the loop yourself, divide each loss by the number of accumulation steps and step on the last partial group at the end of an epoch.
- Clip gradients, step the optimizer and step the scheduler only on update steps, not on every mini-batch.
- In multi GPU training skip gradient sync on intermediate steps with DDP's no_sync() or Accelerate's accumulate() to avoid wasted communication.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers: the gradient_accumulation_steps argument in TrainingArguments.
- Hugging Face Accelerate: Accelerator(gradient_accumulation_steps=N) together with the accelerator.accumulate(model) context manager.
- PyTorch Lightning: Trainer(accumulate_grad_batches=N).
- DeepSpeed: gradient_accumulation_steps in the JSON config, where train_batch_size must equal micro batch × accumulation steps × number of GPUs.

### 8.2 Frameworks

Fine-tuning frameworks built on these libraries, such as Axolotl, torchtune, Unsloth and TRL, expose the same setting in their configs. Each one counts warmup and scheduler steps in optimizer updates, so changing accumulation changes how many steps a run takes.

### 8.3 Tools

torch.cuda.max_memory_allocated() and nvidia-smi show whether a smaller mini-batch really lowered peak memory. Experiment trackers such as Weights & Biases or TensorBoard let you compare loss curves of an accumulated run against a reference run.

### 8.4 When to use each

Use the Trainer argument when you already use Transformers or TRL. Use Accelerate when you write your own loop but still want multi GPU and mixed precision handled. Use DeepSpeed when you need ZeRO sharding for very large models.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gradient accumulation achieves a large effective batch size without needing large batch memory.
- It requires no changes to the model itself only to the training loop.

### 9.2 Drawbacks

- Training is slower in wall clock time than a truly large batch, because the mini-batches run one after another instead of in parallel.
- Batch normalisation statistics are computed per mini-batch, so models using BatchNorm do not behave exactly like a large batch. Transformers use LayerNorm, so this rarely matters for LLMs.
- With token level losses and padding, averaging per mini-batch can weight short and long sequences differently from a true large batch unless the loss is normalised by the total number of tokens.

### 9.3 Trade-offs

Gradient accumulation trades training speed for the ability to reach a large effective batch size under tight memory constraints.

### 9.4 Common mistakes

- Forgetting to divide the loss by the accumulation steps, which makes the update N times larger, as if the learning rate were multiplied by N.
- Calling optimizer.step() or scheduler.step() on every mini-batch, which silently turns accumulation off.
- Forgetting zero_grad() after the step, so gradients keep growing across updates.
- Dropping the last incomplete group at the end of an epoch, which loses data.

---

## 10. Best Practices

### 10.1 Industry standards

A common rule is to keep the effective batch size the same as the recipe you are reproducing. If you do change it, retune the learning rate; a simple starting point is to scale it roughly in proportion to the change and then verify on a short run.

### 10.2 Optimization techniques

Combine gradient accumulation with mixed precision (bf16), activation checkpointing, 4-bit QLoRA and 8-bit or paged optimizers. Each attacks a different part of the memory budget, so together they let a 7B to 13B model train on a single consumer GPU.

### 10.3 Performance recommendations

Balance accumulation steps against training speed since more steps mean slower wall-clock progress for the same effective batch size.

---

## 11. Real Company Usage

### 11.1 Google

Google's Optax library for JAX ships optax.MultiSteps, a wrapper that accumulates gradients over several steps before applying an update. It is the JAX world's version of the same idea.

### 11.2 Hugging Face

The Hugging Face Trainer exposes gradient_accumulation_steps. In late 2024 Hugging Face fixed a bug where accumulated runs gave a higher loss than full batch runs because of how token level losses were normalised across mini-batches. It is a good real example of why the details of loss averaging matter.

### 11.3 Meta

Meta's torchtune fine-tuning recipes for Llama models include a gradient_accumulation_steps field in their YAML configs, so the same recipe can run on different GPU sizes.

### 11.4 Microsoft

Microsoft's DeepSpeed library makes gradient accumulation part of its core config. It checks that train_batch_size equals micro batch size × accumulation steps × number of GPUs and refuses to start otherwise.

### 11.5 PyTorch Lightning

Lightning's Trainer takes accumulate_grad_batches as a single argument, and the GradientAccumulationScheduler callback can change the accumulation factor at chosen epochs.

### 11.6 Cloud training services

Managed training services such as Amazon SageMaker, Google Vertex AI and Azure Machine Learning run your own training script, so gradient accumulation is simply a hyperparameter you pass to that script.

### 11.7 Production architecture

A typical pipeline reads a target effective batch size from the config, detects how many GPUs are available, picks the largest mini-batch that fits and derives the accumulation steps from those two numbers.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small PyTorch script that trains the same model twice, once with a full batch and once with gradient accumulation, and compares both the gradients and the final loss.

### 12.2 Step-by-step implementation

1. Start from the code in section 7 and wrap it in a loop over 50 updates for both versions.
2. Log the loss after every optimizer step for both runs and plot them on one chart.
3. Break it on purpose: remove the division by accumulation_steps and watch the loss curve jump or diverge.
4. Measure torch.cuda.max_memory_allocated() (or process memory on CPU) for mini-batches of 8 and 32 to see the memory saving.

### 12.3 Production-ready approach

In production, set gradient_accumulation_steps in the Trainer or Accelerate config, log the effective batch size with every run, and keep a short reference run so any loss curve change after a hardware move is easy to spot.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is calling optimizer.step() inside the inner loop on every mini-batch. Training still runs, but with the small batch size, and the configured accumulation silently does nothing. The second is forgetting to divide the loss, which behaves like an N times larger learning rate.

### 13.2 Debugging techniques

Check the number of optimizer steps the run reports. It should equal dataset size divided by effective batch size per epoch. Then compare a few hundred steps of an accumulated run against a full batch run on a small model; the loss curves should almost overlap.

### 13.3 Monitoring

Track loss, gradient norm and learning rate per optimizer step, not per mini-batch. A gradient norm that is roughly N times higher than expected points to missing loss scaling.

### 13.4 Logging

Log per device batch size, accumulation steps, number of GPUs and the resulting effective batch size for every run so results stay reproducible.

### 13.5 Security

Keep training configs in version control alongside the code. A changed accumulation value changes the effective batch and the schedule, so it should be reviewed like any other code change.

### 13.6 Cost optimization

Gradient accumulation lets an affordable single GPU instance follow a recipe written for a much larger and costlier machine. The trade-off is longer training time, so compare the total rupee cost of both options before deciding.

---

## 14. Summary

### 14.1 Key takeaways

- Gradient accumulation adds up gradients from several mini-batches and updates the weights once.
- Effective batch size = mini-batch size × accumulation steps × number of GPUs.
- Dividing each loss by the accumulation steps makes the result match one large batch.
- It saves memory but costs wall clock time.

### 14.2 Important points to remember

- Step the optimizer, scheduler and gradient clipping only once per accumulated group.
- Warmup and scheduler steps are counted in optimizer updates, not mini-batches.
- Retune the learning rate if you change the effective batch size.
- The next lesson covers learning rate, which controls how big each weight update is.

### 14.3 Quick revision

Gradient accumulation runs several small mini-batches, adds their scaled gradients and updates the weights once, giving the same result as one large batch with far less memory. Effective batch size is mini-batch × accumulation steps × GPUs. Divide the loss by the steps, step only once per group and log the effective batch size. The next lesson covers learning rate, which controls how big each weight update is.

