# Scheduler

*AI Engineer › Fine-Tuning › Training Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/scheduler

The previous lesson covered optimizers, the algorithms that decide how gradients update weights. This final lesson of the module covers the learning rate scheduler, the component that changes the learning rate over the whole training run, not just at the start.

![A full training run with a scheduler adjusting learning rate over time rate rising then falling as planned](../images/scheduler/1785864063283-495638434.png)

*This is exactly what a scheduler does: it plans out how learning rate should change over the whole training run rising and falling as needed.*

---

## 1. Introduction

### 1.1 What is it?

A learning rate scheduler is an object that sits next to the optimizer and changes its learning rate after every optimizer step according to a planned curve. Most LLM fine-tuning uses a warmup phase followed by a decay phase, and the scheduler implements both.

### 1.2 Why does it exist?

Early in training the model is far from a good solution, so larger steps make fast progress. Near the end it is close to a minimum, and large steps make it bounce around the minimum instead of settling into it. Lowering the learning rate over time lets training move fast first and then settle. In practice a decayed schedule almost always ends at a lower loss than the same run with a fixed rate.

### 1.3 Why should you learn it?

Every training config you will read has an lr_scheduler_type or similar setting, and the choice changes final quality. A wrong total step count, a scheduler stepped once per epoch or a schedule that decays to zero halfway through are common reasons a fine-tune underperforms.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A driver approaching their destination slows down gradually rather than braking suddenly at the last moment. A learning rate scheduler slows training down the same way as it nears the end.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team fine-tunes a model with a fixed learning rate and sees the validation loss stop improving and wobble in the last third of training. Switching to warmup plus cosine decay with the same peak rate gives a lower final loss in the same number of steps, without any extra GPU time.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Warmup covered in an earlier lesson handles the very start of training. A scheduler extends that idea across the entire training run including how the rate decreases toward the end.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Scheduler | An object that updates the optimizer's learning rate after each optimizer step |
| Peak learning rate | The highest rate in the schedule, usually reached at the end of warmup |
| Decay | Gradually reducing the learning rate after warmup |
| Linear decay | The rate falls in a straight line from the peak to zero (or a floor) |
| Cosine decay | The rate follows half a cosine curve: slow drop at first, faster in the middle, slow again near the end |
| Minimum learning rate | An optional floor so the rate never reaches exactly zero, often 10% of the peak |

### 3.2 Fundamental principles

With cosine decay the learning rate after warmup is min_lr + 0.5 × (peak − min_lr) × (1 + cos(π × progress)), where progress goes from 0 right after warmup to 1 at the last step. At progress 0 that gives the peak, at 0.5 the midpoint and at 1 the floor. Linear decay simply interpolates between peak and floor. The schedule is defined over the total number of optimizer steps, so the scheduler has to know that number in advance.

![Constant rate staying the same the whole time compared with scheduled rate changing following a planned curve](../images/scheduler/1785864065842-653049935.png)

*This comparison is exactly why schedulers often outperform a single fixed learning rate across an entire training run.*

### 3.3 Important components

- Warmup, covered earlier in this module, as the rising part at the start.
- The decay shape (constant, linear, cosine, polynomial or warmup-stable-decay) for the rest of training.
- Total training steps, which tells the scheduler where the curve ends.
- An optional minimum learning rate so the final steps still make progress.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Compute total optimizer steps = (examples ÷ effective batch size) × epochs.
> - Create the optimizer with the peak learning rate.
> - Create the scheduler with warmup steps and total steps.
> - In the loop call optimizer.step(), then scheduler.step(), once per optimizer update.
> - By the last step the rate has reached its floor.

### 4.2 Internal processing

The scheduler keeps a step counter. Each scheduler.step() increases it and writes a new value into optimizer.param_groups[i]["lr"]. Most schedulers are a multiplier on the base learning rate given to the optimizer, which is why you pass the peak rate to the optimizer and the shape to the scheduler.

![Training starting with warmup learning rate rising to its peak scheduler gradually decreasing it reaching a low value by the end](../images/scheduler/1785864067446-908718967.png)

*This flow is exactly the typical shape of a complete learning rate schedule combining warmup and decay together.*

### 4.3 Data flow

Common shapes are constant with warmup (no decay, often used for short LoRA runs), linear decay, cosine decay and cosine with a minimum rate. Warmup-stable-decay (WSD) keeps the rate flat for most of training and decays only in the final part, which makes it easy to extend a run. ReduceLROnPlateau is different: it lowers the rate only when a validation metric stops improving.

![Common scheduler shapes including linear decay as a steady straight-line drop and cosine decay as a smooth curved drop](../images/scheduler/1785864069179-374019154.png)

*This is exactly the choice made when configuring how learning rate should decrease over the course of a training run.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The training loop owns three objects: the model, the optimizer holding the current learning rate, and the scheduler that rewrites that learning rate every step. Warmup and decay are just two phases of the same scheduler object.

![A full training schedule with warmup then decay applied learning rate following a planned curve training converging smoothly by the end](../images/scheduler/1785864070850-620658298.png)

*This end-to-end view is exactly how warmup and scheduling combine into one complete learning rate strategy for an entire training run.*

### 5.2 Component interaction

- The next lesson starts the Loss Functions module with cross entropy loss, which measures how wrong the model's predictions are.
- This connects directly to warmup covered earlier in this module, which is the rising phase of most schedules.
- It also connects to learning rate and optimizers, since the scheduler rewrites the optimizer's learning rate at every step.
- With gradient accumulation the scheduler steps once per accumulated update, not once per mini-batch.

### 5.3 Scalability considerations

If you change the dataset size, batch size, number of GPUs or epochs, total optimizer steps change and the schedule must be rebuilt. Frameworks such as the Hugging Face Trainer compute this for you; a hand written loop must compute it explicitly.

### 5.4 Where it fits in production

Production fine-tuning configs set the scheduler type, warmup and peak learning rate together. Cosine with warmup and linear with warmup are the two most common defaults in LLM fine-tuning.

---

## 6. Examples

### 6.1 Beginner example

The Transformers helper get_scheduler builds any named schedule. This script prints the learning rate at a few steps for constant with warmup, linear and cosine schedules on the same 1,000 step run so you can compare their shapes.

```python
import torch
import torch.nn as nn
from transformers import get_scheduler

total_steps = 1000
warmup_steps = 50
checkpoints = [0, 25, 50, 500, 750, 999]

def lr_curve(name):
    model = nn.Linear(4, 1)
    optimizer = torch.optim.AdamW(model.parameters(), lr=2e-4)
    scheduler = get_scheduler(
        name,
        optimizer=optimizer,
        num_warmup_steps=warmup_steps,
        num_training_steps=total_steps,
    )
    lrs = []
    for step in range(total_steps):
        lrs.append(scheduler.get_last_lr()[0])
        optimizer.step()
        scheduler.step()
    return [lrs[s] for s in checkpoints]

print(f"{'step':<10}" + "".join(f"{s:>9}" for s in checkpoints))
for name in ["constant_with_warmup", "linear", "cosine"]:
    label = name.split("_")[0]
    values = lr_curve(name)
    print(f"{label:<10}" + "".join(f"{v:>9.1e}" for v in values))

# Output:
# step              0       25       50      500      750      999
# constant    0.0e+00  1.0e-04  2.0e-04  2.0e-04  2.0e-04  2.0e-04
# linear      0.0e+00  1.0e-04  2.0e-04  1.1e-04  5.3e-05  2.1e-07
# cosine      0.0e+00  1.0e-04  2.0e-04  1.1e-04  3.2e-05  5.5e-10
```

### 6.2 Intermediate example

Plain PyTorch can build the same warmup plus cosine schedule by chaining LinearLR and CosineAnnealingLR with SequentialLR. Here eta_min sets a floor of 1e-5.

```python
import torch
import torch.nn as nn
from torch.optim.lr_scheduler import LinearLR, CosineAnnealingLR, SequentialLR

model = nn.Linear(4, 1)
optimizer = torch.optim.AdamW(model.parameters(), lr=1e-3)

warmup_steps = 10
total_steps = 100
warmup = LinearLR(optimizer, start_factor=0.1, end_factor=1.0, total_iters=warmup_steps)
decay = CosineAnnealingLR(optimizer, T_max=total_steps - warmup_steps, eta_min=1e-5)
scheduler = SequentialLR(optimizer, schedulers=[warmup, decay], milestones=[warmup_steps])

for step in range(total_steps):
    if step in (0, 5, 10, 55, 99):
        print(f"step {step:3d}: lr = {scheduler.get_last_lr()[0]:.2e}")
    optimizer.step()
    scheduler.step()

# Output:
# step   0: lr = 1.00e-04
# step   5: lr = 5.50e-04
# step  10: lr = 1.00e-03
# step  55: lr = 5.05e-04
# step  99: lr = 1.03e-05
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team fine-tuning with LoRA on 50,000 chat examples uses an effective batch of 32 for 3 epochs, giving about 4,690 optimizer steps. They use lr_scheduler_type="cosine" with 3% warmup. When they later add 20,000 more examples, the Trainer recomputes total steps automatically and the cosine curve still ends at the last step.

---

## 7. Code Implementation

### 7.1 Complete implementation

This complete example uses get_cosine_schedule_with_warmup in a real training loop on a small regression problem and checks the learning rate at the start, middle and end of training.

```python
import math
import torch
import torch.nn as nn
from torch.utils.data import DataLoader, TensorDataset
from transformers import get_cosine_schedule_with_warmup

torch.manual_seed(0)
X = torch.randn(512, 8)
y = X @ torch.randn(8, 1) + 0.1 * torch.randn(512, 1)
loader = DataLoader(TensorDataset(X, y), batch_size=32, shuffle=True)

model = nn.Linear(8, 1)
optimizer = torch.optim.AdamW(model.parameters(), lr=0.2)
loss_fn = nn.MSELoss()

epochs = 10
total_steps = math.ceil(len(loader.dataset) / loader.batch_size) * epochs
warmup_steps = int(0.1 * total_steps)
scheduler = get_cosine_schedule_with_warmup(optimizer, warmup_steps, total_steps)

step = 0
for epoch in range(epochs):
    for xb, yb in loader:
        loss = loss_fn(model(xb), yb)
        loss.backward()
        optimizer.step()
        scheduler.step()
        optimizer.zero_grad()
        step += 1
        if step in (1, warmup_steps, total_steps // 2, total_steps):
            print(f"step {step:2d}/{total_steps}  lr={optimizer.param_groups[0]['lr']:.4f}  loss={loss.item():.3f}")

# Output (learning rate shown is the value after each scheduler step):
# step  1/160  lr=0.0125  loss=8.467
# step 16/160  lr=0.2000  loss=1.804
# step 80/160  lr=0.1174  loss=0.019
# step 160/160  lr=0.0000  loss=0.009
```

### 7.2 Code explanation

- total_steps is computed from the data size, batch size and epochs, exactly as a real fine-tuning script should.
- optimizer.step() runs before scheduler.step() on every iteration; reversing them triggers a PyTorch warning and shifts the schedule by one step.
- The learning rate rises to the peak during warmup, then follows the cosine curve towards zero.
- The loss falls from about 8.5 to about 0.01 while the learning rate climbs to 0.2 and then decays to zero. The printed numbers are the real output of the script.

### 7.3 Best coding practices

- Use the framework's schedulers (get_scheduler in Transformers or torch.optim.lr_scheduler) instead of writing your own curve.
- Compute total steps from optimizer updates, not mini-batches.
- Call scheduler.step() once per optimizer step, after optimizer.step().
- Save and restore scheduler.state_dict() with checkpoints so a resumed run continues the same curve.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers: get_scheduler plus helpers such as get_linear_schedule_with_warmup, get_cosine_schedule_with_warmup, get_cosine_with_min_lr_schedule_with_warmup and get_wsd_schedule.
- PyTorch: torch.optim.lr_scheduler with LinearLR, CosineAnnealingLR, OneCycleLR, ReduceLROnPlateau and SequentialLR to chain them.

### 8.2 Frameworks

TRL, Axolotl, torchtune and DeepSpeed all accept a scheduler name in their config and build it from the same building blocks.

### 8.3 Tools

Experiment trackers such as Weights & Biases and TensorBoard plot the learning rate per step, which makes a broken schedule obvious within minutes.

### 8.4 When to use each

Use constant with warmup for short LoRA runs where you may stop early. Use cosine or linear decay when the training length is fixed in advance. Use WSD when you might extend training later. Use ReduceLROnPlateau mainly for classic deep learning with a validation metric checked every epoch.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Schedulers typically produce better final model performance than a single fixed learning rate.
- They combine naturally with warmup to form a complete learning rate strategy.

### 9.2 Drawbacks

- The scheduler must know total steps in advance; if training is stopped early the rate never decays fully.
- Changing the dataset or batch size changes total steps, so old schedules cannot be reused blindly.
- Schedules interact with warmup length and peak rate, so changing one may require retuning the others.

### 9.3 Trade-offs

Schedulers trade some added configuration complexity for typically better final training results.

### 9.4 Common mistakes

- Calling scheduler.step() once per epoch instead of once per optimizer step, so the rate barely moves.
- Computing total steps from mini-batches when gradient accumulation is on, so the decay ends N times too late and never reaches the floor.
- Not saving the scheduler state in checkpoints, so a resumed run restarts warmup.
- Copying a cosine schedule but training for fewer steps than configured, so the run stops at a high learning rate.

---

## 10. Best Practices

### 10.1 Industry standards

Warmup followed by cosine or linear decay is the most common default in LLM fine-tuning. Many pretraining recipes decay to about 10% of the peak instead of to zero.

### 10.2 Optimization techniques

When training length is uncertain, warmup-stable-decay is useful: you can keep training at the stable rate and run the short decay phase whenever you decide to stop.

### 10.3 Performance recommendations

If final quality matters, compare two or three schedules (constant, linear, cosine) on a short run with the same peak rate and pick the one with the best validation loss.

---

## 11. Real Company Usage

### 11.1 Google

The original Transformer paper from Google (2017) used warmup followed by an inverse square root decay, available today as get_inverse_sqrt_schedule in Transformers.

### 11.2 OpenAI

OpenAI's GPT-3 paper (2020) reports cosine decay of the learning rate down to 10% of its peak after a linear warmup.

### 11.3 Meta

Meta's Llama 2 paper (2023) uses a cosine schedule with 2,000 warmup steps and decays the final learning rate to 10% of the peak.

### 11.4 DeepSeek

The DeepSeek LLM paper (2024) used a multi step schedule that holds the rate and then drops it in stages, partly so training can be continued from intermediate checkpoints. This is close in spirit to warmup-stable-decay.

### 11.5 Hugging Face

Hugging Face Transformers makes linear decay the Trainer default and offers cosine, cosine with min rate, polynomial, inverse square root, WSD and reduce on plateau through lr_scheduler_type.

### 11.6 Microsoft

Microsoft's DeepSpeed provides WarmupLR, WarmupDecayLR, WarmupCosineLR and OneCycle schedulers that are selected in its config file.

### 11.7 Production architecture

A typical production pipeline computes total steps from the data and batch settings, builds the scheduler from config, saves its state in every checkpoint and logs the learning rate every step.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small script that trains the same model with constant, linear and cosine schedules and compares the final validation loss.

### 12.2 Step-by-step implementation

1. Start from the code in section 7 and make the scheduler name a parameter.
2. Run each schedule with the same seed, peak learning rate and warmup.
3. Plot learning rate and loss per step for all three runs.
4. Stop one run halfway and resume from a checkpoint with and without the scheduler state to see the difference.

### 12.3 Production-ready approach

In production, let the framework compute total steps, choose the scheduler in config, save scheduler state with checkpoints and keep a plot of the learning rate in your experiment tracker.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a scheduler built with the wrong total step count, for example forgetting gradient accumulation or the number of GPUs, so the decay finishes too early or never finishes.

### 13.2 Debugging techniques

When final quality is worse than expected, plot the logged learning rate first. It should start at zero or near zero, reach the peak after warmup and end near the floor at the last step.

### 13.3 Monitoring

Plot the learning rate used at every step alongside loss and gradient norm to confirm it follows the intended curve.

### 13.4 Logging

Log scheduler type, peak learning rate, warmup steps, minimum rate and total steps for every run.

### 13.5 Security

Keep scheduler settings in versioned configs and save scheduler state with model checkpoints so any deployed model's training can be reproduced exactly.

### 13.6 Cost optimization

A good decay schedule often reaches a target loss in fewer steps than a fixed rate, which directly cuts GPU hours.

---

## 14. Summary

### 14.1 Key takeaways

- A scheduler changes the learning rate after every optimizer step following a planned curve.
- Warmup followed by linear or cosine decay is the standard for LLM fine-tuning.
- The scheduler needs the correct total number of optimizer steps.
- Decayed schedules usually finish at a lower loss than a fixed rate.

### 14.2 Important points to remember

- Call scheduler.step() once per optimizer step, after optimizer.step().
- Save scheduler state in checkpoints.
- Use constant with warmup or WSD when you are not sure how long training will run.
- The next lesson starts the Loss Functions module with cross entropy loss.

### 14.3 Quick revision

A learning rate scheduler rewrites the optimizer's learning rate after every optimizer step. Most fine-tuning uses warmup followed by linear or cosine decay, needs the correct total step count and should be checkpointed with the model. The next lesson starts the Loss Functions module with cross entropy loss, which measures how wrong the model's predictions are.

