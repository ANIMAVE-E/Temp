# Warmup

*AI Engineer › Fine-Tuning › Training Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/warmup

The previous lesson covered learning rate, which controls how big each weight update is. This lesson covers warmup, a technique that starts training with a small learning rate and raises it step by step to the full value instead of applying the full rate from the first step.

![Training starting with learning rate rising gradually from zero reaching full rate after warmup ends](../images/warmup/1785863886080-570040307.png)

*This is exactly what warmup does: it starts training with a very small learning rate and gradually increases it rather than jumping straight to the full target rate.*

---

## 1. Introduction

### 1.1 What is it?

Warmup is a short phase at the start of training in which the learning rate rises from zero (or a small value) to the target learning rate over a fixed number of optimizer steps. After warmup ends, a scheduler takes over and usually decays the rate for the rest of training.

### 1.2 Why does it exist?

The first steps of training are the most fragile. Adam style optimizers estimate the size of each gradient from a running average, and in the first few steps that average is built from very few samples, so the per parameter step sizes can be badly off. In fine-tuning there are also freshly initialised parts, such as a new classification head or LoRA adapters, and a new data distribution that can produce large early gradients. A full learning rate on top of this can push the pretrained weights somewhere bad in a handful of steps. Warmup keeps those early steps small until the optimizer statistics settle.

### 1.3 Why should you learn it?

Almost every LLM training and fine-tuning recipe has a warmup setting, usually written as a number of steps or a fraction of total steps. Knowing what it does helps you read recipes, choose sensible values and diagnose runs that blow up in the first few minutes.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A runner warms up with light jogging before sprinting at full speed avoiding injury from starting too hard too fast. Warmup protects training the same way easing into the full learning rate gradually.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team fine-tuning a 7B model with LoRA at a learning rate of 2e-4 sees the loss jump from 1.8 to 6 within the first 20 steps and then stay high. Adding a warmup of 3% of total steps lets the same run train smoothly. One failed run on rented GPUs is wasted money, so a cheap setting that prevents it is worth understanding.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Learning rate covered in the previous lesson sets the target step size. Warmup decides how training approaches that target safely at the very start.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Warmup steps | The number of optimizer steps over which the learning rate rises to its target |
| Warmup ratio | Warmup length written as a fraction of total training steps, for example 0.03 for 3% |
| Target (peak) learning rate | The learning rate reached when warmup finishes |
| Linear warmup | Learning rate grows by the same amount each step during warmup |
| Optimizer step | One weight update; with gradient accumulation one step covers several mini-batches |

### 3.2 Fundamental principles

Without warmup the optimizer takes full size steps while its own estimates are still unreliable. With linear warmup the learning rate at step t is target_lr × t / warmup_steps, so the first update is tiny and the full rate is reached only after warmup_steps updates. Warmup is counted in optimizer steps, so with gradient accumulation of 8, a warmup of 100 steps covers 800 mini-batches.

![No warmup applying full learning rate immediately compared with warmup ramping learning rate up gradually first](../images/warmup/1785863888508-554489413.png)

*This comparison is exactly why warmup helps avoid instability during the earliest most sensitive part of training.*

### 3.3 Important components

- Warmup steps or warmup ratio, which set how long the ramp lasts.
- Target learning rate, the peak that the ramp climbs to.
- Warmup shape, which is linear in most recipes; constant warmup (a fixed small rate) and exponential warmup also exist but are less common.
- The scheduler that takes over after warmup, covered in the last lesson of this module.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pick a target learning rate and the total number of optimizer steps.
> - Choose the warmup length, for example 3% to 10% of total steps for fine-tuning.
> - At each optimizer step during warmup set lr = target_lr × step / warmup_steps.
> - When warmup ends, hand over to the main schedule, such as constant, linear decay or cosine decay.

### 4.2 Internal processing

Frameworks implement warmup as a multiplier on the optimizer's base learning rate. After every optimizer.step(), scheduler.step() moves the counter forward and writes the new learning rate into each parameter group. Nothing about the model changes; only the size of each update does.

![Training beginning with a very small learning rate gradually increasing over a set number of steps reaching the full target rate](../images/warmup/1785863891142-844319197.png)

*This flow is exactly how warmup structures the earliest phase of a training run before normal training proceeds.*

### 4.3 Data flow

Adam divides each gradient by the square root of a running average of squared gradients. Early on that average is based on very few gradients, so its variance is high and some parameters get far larger steps than they should. Research on RAdam (Liu et al., 2019) showed that this variance is a main reason warmup helps Adam. Small early steps let those estimates settle before full size updates begin.

![Randomly initialized weights producing unstable gradients small early steps avoiding bad initial updates](../images/warmup/1785863893210-517350175.png)

*This is exactly why warmup matters most in the very first steps of training when the model is least stable.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A full run is a warmup phase followed by the main phase. The scheduler object owns both: for the first warmup steps it ramps the rate up, then it keeps it constant or decays it. Logging the learning rate per step shows this shape clearly.

![A full training run with a warmup phase at the start learning rate ramping up smoothly main training phase at full rate](../images/warmup/1785863895113-702522747.png)

*This end-to-end view is exactly how warmup fits as the opening phase of a complete training schedule.*

### 5.2 Component interaction

- The next lesson covers weight decay, a technique that keeps weights from growing too large.
- This connects directly to learning rate covered in the previous lesson, since warmup decides how quickly training reaches that rate.
- It also connects to scheduler, the last lesson of this module, which combines warmup with decay for the rest of training.
- It interacts with gradient accumulation, because warmup is counted in optimizer steps rather than mini-batches.

### 5.3 Scalability considerations

Larger batch sizes and higher learning rates usually need a longer warmup. Pretraining runs often warm up over a few thousand steps. Fine-tuning runs are shorter, so a ratio such as 3% to 10% of total steps or a fixed 10 to 100 steps is common.

### 5.4 Where it fits in production

In production fine-tuning, warmup is set once in the training config next to the learning rate and scheduler. Recipes for LoRA and QLoRA, such as the original QLoRA training scripts, use a warmup ratio of 0.03 with a constant or cosine schedule.

---

## 6. Examples

### 6.1 Beginner example

A simple PyTorch loop with a LambdaLR scheduler that warms up a learning rate of 2e-4 over 10 steps. You can see the rate climb in equal steps and then stay flat.

```python
import torch
import torch.nn as nn
from torch.optim.lr_scheduler import LambdaLR

model = nn.Linear(10, 1)
optimizer = torch.optim.AdamW(model.parameters(), lr=2e-4)

warmup_steps = 10

def warmup_factor(step):
    if step < warmup_steps:
        return (step + 1) / warmup_steps
    return 1.0

scheduler = LambdaLR(optimizer, lr_lambda=warmup_factor)

for step in range(14):
    lr = scheduler.get_last_lr()[0]
    if step in (0, 1, 4, 9, 13):
        print(f"step {step:2d}: lr = {lr:.2e}")
    optimizer.step()
    scheduler.step()

# Output:
# step  0: lr = 2.00e-05
# step  1: lr = 4.00e-05
# step  4: lr = 1.00e-04
# step  9: lr = 2.00e-04
# step 13: lr = 2.00e-04
```

### 6.2 Intermediate example

Hugging Face Transformers provides ready made schedules such as get_linear_schedule_with_warmup, which warms up and then decays linearly to zero. This example uses 3% of 1,000 steps as warmup.

```python
import torch
import torch.nn as nn
from transformers import get_linear_schedule_with_warmup

model = nn.Linear(10, 1)
optimizer = torch.optim.AdamW(model.parameters(), lr=2e-4)

total_steps = 1000
warmup_steps = int(0.03 * total_steps)
scheduler = get_linear_schedule_with_warmup(
    optimizer, num_warmup_steps=warmup_steps, num_training_steps=total_steps
)

lrs = []
for step in range(total_steps):
    lrs.append(scheduler.get_last_lr()[0])
    optimizer.step()
    scheduler.step()

print("warmup steps:", warmup_steps)
print(f"lr at step 0:   {lrs[0]:.2e}")
print(f"lr at step 15:  {lrs[15]:.2e}")
print(f"lr at step 30:  {lrs[30]:.2e}")
print(f"lr at step 999: {lrs[999]:.2e}")

# Output:
# warmup steps: 30
# lr at step 0:   0.00e+00
# lr at step 15:  1.00e-04
# lr at step 30:  2.00e-04
# lr at step 999: 2.06e-07
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team moves from full fine-tuning at 2e-5 to LoRA at 2e-4, ten times higher. Their first LoRA run diverges in the opening steps. They keep the higher learning rate but set warmup to 3% of total steps, and the loss now falls smoothly. In the Trainer this is a single setting, shown in section 7.

---

## 7. Code Implementation

### 7.1 Complete implementation

This version uses the Hugging Face Trainer settings directly. In Transformers 5 the separate warmup_ratio argument is gone; warmup_steps accepts either a whole number of steps or a float between 0 and 1 meaning a fraction of total steps.

```python
from transformers import TrainingArguments

args = TrainingArguments(
    output_dir="sft-run",
    learning_rate=2e-4,
    warmup_steps=0.03,
    lr_scheduler_type="cosine",
    report_to="none",
)
print(args.warmup_steps, args.lr_scheduler_type.value)

# Output:
# 0.03 cosine
```

### 7.2 Code explanation

- warmup_steps=0.03 means 3% of total training steps are used for warmup; an integer such as 100 would mean exactly 100 steps.
- lr_scheduler_type="cosine" tells the Trainer what to do after warmup, here a cosine decay towards zero.
- Older code that uses warmup_ratio=0.03 should move to warmup_steps=0.03 on Transformers 5.
- The examples in section 6 show the same ramp written by hand with LambdaLR and with get_linear_schedule_with_warmup.

### 7.3 Best coding practices

- Use the framework's built-in schedules instead of setting optimizer.param_groups by hand.
- Call scheduler.step() once per optimizer step, after optimizer.step(), not once per mini-batch or per epoch.
- Express warmup as a ratio when you expect the dataset size to change, so it scales automatically.
- Plot the learning rate for a dry run before launching a long job.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers: get_linear_schedule_with_warmup, get_cosine_schedule_with_warmup, get_constant_schedule_with_warmup and the warmup_steps argument of TrainingArguments.
- PyTorch: torch.optim.lr_scheduler.LambdaLR for custom warmup, and LinearLR chained with another schedule through SequentialLR.

### 8.2 Frameworks

TRL, Axolotl, torchtune and DeepSpeed all expose a warmup setting. DeepSpeed's WarmupLR and WarmupDecayLR schedulers can be set in its JSON config.

### 8.3 Tools

Weights & Biases and TensorBoard log the learning rate per step, which is the easiest way to confirm the warmup ramp and the handover to decay.

### 8.4 When to use each

Use TrainingArguments when you use the Trainer or TRL. Use the get_*_schedule_with_warmup helpers in your own loop. Use LambdaLR or SequentialLR when you need a shape the helpers do not provide.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Warmup reduces the risk of unstable destabilizing updates early in training.
- It is simple to implement and widely supported across training frameworks.

### 9.2 Drawbacks

- The right warmup length depends on model, batch size and learning rate, so it often needs a short experiment.
- With the linear helpers the learning rate at step 0 is exactly zero, so the very first update does nothing; this is harmless but surprises people reading logs.
- In very short fine-tuning runs a long warmup eats a large share of the training budget.

### 9.3 Trade-offs

Warmup trades a small amount of slower early progress for meaningfully more stable overall training.

### 9.4 Common mistakes

- Skipping warmup when using a high learning rate, as is common with LoRA, and getting an early loss spike.
- Setting warmup in mini-batches when the framework counts optimizer steps, which makes warmup much longer than intended with gradient accumulation.
- Making warmup longer than total training, so the target learning rate is never reached.

---

## 10. Best Practices

### 10.1 Industry standards

Common defaults are a few hundred to a few thousand steps for pretraining and around 3% to 10% of total steps for fine-tuning. Treat these as starting points and adjust when you change batch size or learning rate.

### 10.2 Optimization techniques

Pair warmup with a decay schedule such as cosine or linear decay. If you raise the batch size or learning rate, lengthen warmup in proportion as a first guess.

### 10.3 Performance recommendations

Watch the loss and the gradient norm during the first few hundred steps. A smooth fall with no spikes means warmup is doing its job.

---

## 11. Real Company Usage

### 11.1 Google

The original Transformer paper from Google, Attention Is All You Need (2017), used 4,000 warmup steps followed by an inverse square root decay. That schedule made warmup a standard part of training transformers.

### 11.2 OpenAI

OpenAI's GPT-3 paper (2020) reports a linear warmup over the first 375 million tokens followed by cosine decay, a pattern many later LLM papers followed.

### 11.3 Meta

Meta's Llama 2 paper (2023) describes pretraining with a 2,000 step warmup and cosine decay, and its open fine-tuning recipes also include a warmup setting.

### 11.4 Hugging Face

Hugging Face Transformers ships warmup with every built-in schedule, and the default Trainer setup is linear warmup followed by linear decay when warmup steps are set.

### 11.5 QLoRA authors

The QLoRA paper (Dettmers et al., 2023) and its public training scripts use a warmup ratio of 0.03, which is why that number appears in so many LoRA and QLoRA tutorials.

### 11.6 Microsoft

Microsoft's DeepSpeed provides WarmupLR and WarmupDecayLR schedulers that can be selected in its config file without writing any scheduler code.

### 11.7 Production architecture

A typical production pipeline stores learning rate, warmup and scheduler type in one versioned config file, logs the learning rate every step and alerts if the loss spikes during the first few hundred steps.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small script that trains a tiny model with and without warmup at a high learning rate and compares the early loss curves.

### 12.2 Step-by-step implementation

1. Create a small model and dataset in PyTorch and pick a deliberately high learning rate.
2. Train once with no warmup and once with get_linear_schedule_with_warmup using 5% warmup.
3. Log loss and learning rate per step and plot both runs.
4. Try warmup of 1%, 5% and 20% and note which reaches the lowest loss in a fixed budget.

### 12.3 Production-ready approach

In production, set warmup as a ratio in the training config, plot the learning rate in your tracker and keep a short smoke test that runs the first 50 steps before launching the full job.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is calling scheduler.step() once per epoch instead of once per optimizer step, so warmup lasts for many epochs instead of a few steps. The opposite bug, calling it once per mini-batch with gradient accumulation, finishes warmup far too early.

### 13.2 Debugging techniques

If the loss spikes early, first plot the logged learning rate to confirm warmup is actually applied. Then try a longer warmup or a lower peak learning rate on a short run before changing anything else.

### 13.3 Monitoring

Watch training loss and gradient norm during warmup. Both should fall or stay steady; a sudden jump means the ramp is too steep.

### 13.4 Logging

Log the warmup steps or ratio, the scheduler type and the peak learning rate for every run.

### 13.5 Security

Keep warmup and learning rate settings in versioned configs so any deployed model can be traced back to the exact schedule it was trained with.

### 13.6 Cost optimization

A run that diverges in the first hundred steps can waste hours of GPU time before someone notices. A sensible warmup is a cheap way to avoid that.

---

## 14. Summary

### 14.1 Key takeaways

- Warmup raises the learning rate from zero to the target over the first part of training.
- It protects the model while Adam's running statistics are still unreliable and new layers are still random.
- It is counted in optimizer steps, so gradient accumulation affects how many mini-batches it covers.
- Fine-tuning recipes commonly use 3% to 10% of total steps.

### 14.2 Important points to remember

- On Transformers 5 use warmup_steps with a float for a ratio; warmup_ratio was removed.
- Call scheduler.step() once per optimizer step.
- Longer warmup for higher learning rates or larger batches.
- The next lesson covers weight decay, a technique that keeps weights from growing too large.

### 14.3 Quick revision

Warmup ramps the learning rate from zero to its target over the first optimizer steps so that early updates stay small while optimizer statistics settle. Fine-tuning usually uses 3% to 10% of steps, LoRA's higher learning rates make it especially useful, and it is followed by a decay schedule. The next lesson covers weight decay, a technique that keeps weights from growing too large.

