# Learning Rate

*AI Engineer › Statistics & Probability › Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/learning-rate

The previous lesson covered Stochastic Gradient Descent which takes many fast and noisy steps toward lower loss. This lesson covers the learning rate. It is the number η (eta) in the update rule w ← w − η × gradient and it decides how big each of those steps actually is. It is one of the most important settings in all of training.

![A learning rate dial controlling the step size of each update moving the model toward better weights](../images/learning-rate/1785863798300-673925332.png)

*This is exactly what learning rate does: it acts as a dial controlling how big a step the model takes toward better weights with every single update.*

---

## 1. Introduction

### 1.1 What is it?

Learning rate is a number that controls how big a step the model's weights take with each training update based on the computed gradient.

### 1.2 Why does it exist?

Learning rate exists because gradients alone only indicate a direction to move. Something has to decide how far to actually move in that direction.

### 1.3 Why should you learn it?

Learning rate is arguably the single most important setting in training since getting it wrong can prevent a model from learning at all.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Taking small careful steps down a steep hill is safer than taking huge leaps that might overshoot the path. Learning rate controls exactly this kind of step size during training.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team whose model either fails to improve or behaves erratically during training often finds the root cause is a learning rate that is too low or too high.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The gradient descent and SGD lessons showed how to find the downhill direction. A gradient only gives a direction and a steepness. It never says how far to walk. The learning rate is that missing piece and it decides how strongly each gradient actually moves the model's weights.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Learning rate | A number scaling how large each gradient-based weight update is |
| Convergence | When training reaches a stable good set of weights |
| Divergence | When training becomes unstable and fails to improve often from too high a learning rate |

### 3.2 Fundamental principles

A learning rate that is too high takes large steps risking overshooting good weights. A learning rate that is too low takes tiny steps making progress very slow.

A tiny example makes this exact. Take the loss f(w) = w² whose minimum is at w = 0. Its gradient is 2w so one update gives w ← w − η × 2w = w × (1 − 2η). Every step multiplies w by the same factor (1 − 2η). If that factor is between −1 and 1 then w shrinks toward 0 and training converges. If η is above 1 the factor is below −1 and w grows bigger with every step and flips sign each time. That is divergence.

| Learning rate η | Factor 1 − 2η | What happens |
|---|---|---|
| 0.01 | 0.98 | Converges but very slowly |
| 0.1 | 0.8 | Converges smoothly |
| 0.5 | 0 | Jumps to the minimum in one step |
| 0.9 | −0.8 | Converges while bouncing from side to side |
| 1.1 | −1.2 | Diverges and blows up |

![Too high a learning rate risking overshooting compared with too low a learning rate causing very slow progress](../images/learning-rate/1785863800946-499149903.png)

*This comparison is exactly why finding a good learning rate matters so much for successful training.*

### 3.3 Important components

- The learning rate value itself which is the single number that scales every update.
- Convergence which is the successful outcome where the loss settles at a low stable value.
- Divergence which is the failure mode where the loss grows instead and often ends as NaN.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Compute the gradient from the current example or batch.
> - Multiply the gradient by the learning rate.
> - Subtract the result from the current weights.
> - Weights move a step toward lower loss and the loop repeats.

### 4.2 Internal processing

A computed gradient gets multiplied by the learning rate and the result is subtracted from the current weights moving them a small step toward better values.

![A computed gradient multiplied by the learning rate subtracted from current weights moving them a small step toward better values](../images/learning-rate/1785863802974-378079856.png)

*This flow is exactly the core weight update rule used in essentially every training algorithm.*

### 4.3 Data flow

A good learning rate helps the model find a good minimum in its loss landscape. A bad learning rate can cause the model to bounce around or stall entirely.

![A good learning rate finding a good minimum compared with a bad learning rate causing bouncing or stalling](../images/learning-rate/1785863804943-431083970.png)

*This is exactly why learning rate is described as one of the most sensitive settings in the entire training process.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A training loop has learning rate set as a hyperparameter scaling every weight update letting the model gradually converge toward good performance.

![A training loop with learning rate set as a hyperparameter scaling every weight update model converging toward good performance](../images/learning-rate/1785863806694-767046784.png)

*This end-to-end view is exactly how learning rate shapes the entire trajectory of a training run from start to finish.*

### 5.2 Component interaction

- The previous lesson on Stochastic Gradient Descent showed noisy single example steps. A smaller learning rate shrinks that noise while a larger one magnifies it.
- The next lesson on local minima shows another effect. A learning rate that is too small can leave the model stuck in the first dip it finds.
- In the Deep Learning Fundamentals course optimizers like Adam and learning rate schedules such as warmup and decay build on this same single number.

### 5.3 Scalability considerations

Learning rate often needs adjustment as batch size or model size changes. Bigger batches give less noisy gradients and usually allow a larger rate. Bigger models usually need a smaller one. The GPT-3 paper for example used 6 × 10⁻⁴ for its smallest model and 0.6 × 10⁻⁴ for the largest.

### 5.4 Where it fits in production

Production teams tune learning rate carefully for every new model or dataset since it directly determines whether training succeeds at all.

---

## 6. Examples

### 6.1 Beginner example

Running gradient descent on f(w) = w² from w = 5 for ten steps with five different learning rates. This is the table from section 3.2 brought to life.

```python
def run(learning_rate, steps=10):
    w = 5.0
    for _ in range(steps):
        gradient = 2 * w
        w = w - learning_rate * gradient
    return w

for learning_rate in [0.01, 0.1, 0.5, 0.9, 1.1]:
    print(f"lr = {learning_rate:<4}  w after 10 steps = {run(learning_rate):10.4f}")

# Output:
# lr = 0.01  w after 10 steps =     4.0854
# lr = 0.1   w after 10 steps =     0.5369
# lr = 0.5   w after 10 steps =     0.0000
# lr = 0.9   w after 10 steps =     0.5369
# lr = 1.1   w after 10 steps =    30.9587
```

Notice that 0.1 and 0.9 end at the same distance from 0. With 0.1 w creeps toward 0 from one side. With 0.9 it flips sides every step while shrinking. A learning rate of 1.1 has already moved w from 5 to about 31.

### 6.2 Intermediate example

Training the same small PyTorch linear model for 200 steps with five learning rates. This shows the speed versus stability trade-off on a real model.

```python
import torch
import torch.nn as nn

def train(learning_rate):
    torch.manual_seed(0)
    X = torch.rand(100, 3)
    y = X @ torch.tensor([[2.0], [-1.0], [0.5]]) + 1.0
    model = nn.Linear(3, 1)
    optimizer = torch.optim.SGD(model.parameters(), lr=learning_rate)
    loss_fn = nn.MSELoss()
    for _ in range(200):
        optimizer.zero_grad()
        loss = loss_fn(model(X), y)
        loss.backward()
        optimizer.step()
    return loss.item()

for learning_rate in [0.001, 0.01, 0.1, 0.5, 1.0]:
    print(f"lr = {learning_rate:<5}  final loss = {train(learning_rate):.4g}")

# Output:
# lr = 0.001  final loss = 1.278
# lr = 0.01   final loss = 0.2306
# lr = 0.1    final loss = 0.001892
# lr = 0.5    final loss = 1.278e-10
# lr = 1.0    final loss = nan
```

The loss keeps improving as the rate grows from 0.001 to 0.5 and then training falls off a cliff at 1.0 and turns into NaN. The best learning rate often sits just below the point where training breaks. That is why people search over values on a log scale such as 0.001 then 0.01 then 0.1.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team fine-tuning a pretrained language model copies a learning rate of 1e-3 from a training-from-scratch recipe. Within a few hundred steps the loss shoots up and the model forgets what it knew. They drop the rate to 2e-5 which is in the range the BERT paper recommends for fine-tuning and training becomes stable.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a simplified illustration of a weight update using a learning rate.

```python
def update_weight(weight, gradient, learning_rate):
    return weight - learning_rate * gradient

if __name__ == "__main__":
    weight = 10.0
    gradient = 2.0
    for learning_rate in [0.5, 0.1, 0.01]:
        new_weight = update_weight(weight, gradient, learning_rate)
        print(f"Learning rate {learning_rate}: weight moves from {weight} to {new_weight}")

# Output:
# Learning rate 0.5: weight moves from 10.0 to 9.0
# Learning rate 0.1: weight moves from 10.0 to 9.8
# Learning rate 0.01: weight moves from 10.0 to 9.98
```

### 7.2 Code explanation

- update_weight applies the standard gradient descent update rule w − η × gradient.
- The loop keeps the same gradient and only changes the learning rate so the change in step size is entirely due to η.
- The step size is exactly learning_rate × gradient. A rate of 0.5 moves the weight by 1.0 while 0.01 moves it by only 0.02.

### 7.3 Best coding practices

- Start with a learning rate recommended for similar models and tasks before tuning further. In PyTorch both torch.optim.SGD and torch.optim.Adam default to lr=0.001 but the right value for SGD is often larger.
- Search learning rates on a log scale such as 1e-4 then 1e-3 then 1e-2 rather than in equal steps.
- Monitor training loss closely when trying a new learning rate and watch for spikes or NaN.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch takes the learning rate as the lr argument of every optimizer and stores it in optimizer.param_groups so it can be changed during training.
- scikit-learn SGDRegressor and SGDClassifier use eta0 as the starting learning rate and a learning_rate option that picks how it shrinks over time.
- Optuna can search for a good learning rate with trial.suggest_float('lr', 1e-5, 1e-1, log=True).

### 8.2 Frameworks

Every deep learning framework treats learning rate as one of its most fundamental training settings.

### 8.3 Tools

Learning rate finder tools such as Tuner.lr_find in PyTorch Lightning and lr_find in fastai raise the rate step by step during a short trial run. They plot loss against learning rate so you can pick a value just before the loss starts to rise.

### 8.4 When to use each

Adjust learning rate whenever training is unstable too slow or when batch size or model architecture changes significantly.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A well-chosen learning rate leads to fast stable training convergence.
- It is a single simple setting with a very direct effect on training behavior.

### 9.2 Drawbacks

- Finding the right learning rate often requires experimentation.
- The ideal learning rate can vary significantly between different models and tasks.

### 9.3 Trade-offs

Learning rate trades training speed against stability since faster progress from a higher rate risks instability.

### 9.4 Common mistakes

- Choosing a learning rate far too high causing training to diverge entirely.
- Choosing a learning rate far too low wasting time on painfully slow progress.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice starts from published learning rate values for similar model and task combinations adjusting from there.

### 10.2 Optimization techniques

Use a learning rate finder or small sweep to identify a reasonable value before committing to a full training run.

### 10.3 Performance recommendations

Watch training loss curves closely in early training adjusting learning rate quickly if instability appears.

---

## 11. Real Company Usage

### 11.1 Google

Google's BERT paper recommends fine-tuning learning rates of 5e-5 or 3e-5 or 2e-5. That is far smaller than typical training-from-scratch values because the pretrained weights are already good.

### 11.2 OpenAI

OpenAI's GPT-3 paper lists a separate learning rate for each model size. It falls from 6 × 10⁻⁴ for the 125 million parameter model to 0.6 × 10⁻⁴ for the 175 billion parameter model.

### 11.3 Meta

Meta's Llama 2 paper reports a peak learning rate of 3 × 10⁻⁴ for the 7B and 13B models and 1.5 × 10⁻⁴ for the 34B and 70B models. The rate is warmed up and then decayed with a cosine schedule.

### 11.4 fast.ai

Leslie Smith's 2015 paper on cyclical learning rates introduced the learning rate range test. The fastai library made it popular as lr_find and it is now a common first step before a training run.

### 11.5 Amazon

Amazon SageMaker automatic model tuning lets you declare the learning rate as a continuous hyperparameter with logarithmic scaling. It then searches that range across many training jobs.

### 11.6 Microsoft

Microsoft's DeepSpeed library sets the learning rate inside its JSON config under the optimizer section. It also offers built-in schedulers such as WarmupLR and WarmupDecayLR.

### 11.7 Production architecture

A typical production pipeline includes a learning rate search or sweep step before committing to a final training configuration.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool comparing weight updates across several different learning rates on the same gradient.

### 12.2 Step-by-step implementation

1. Implement the weight update function.
2. Test with a range of learning rate values.
3. Compare the resulting step sizes.
4. Consider how this would guide choosing a learning rate for a real training run.

### 12.3 Production-ready approach

A production-ready approach uses a learning rate finder monitors training loss closely and adjusts learning rate based on observed stability.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is training loss suddenly spiking or turning into NaN values usually caused by a learning rate that is far too high.

### 13.2 Debugging techniques

When training diverges the first thing to check is almost always whether the learning rate is too high for the current setup.

### 13.3 Monitoring

Track training loss continuously watching closely in early training steps where learning rate problems usually show up first.

### 13.4 Logging

Log the exact learning rate value and any schedule applied to it for every training run.

### 13.5 Security

The learning rate itself is not a security setting. One related risk is worth knowing. Fine-tuning an aligned model with an aggressive learning rate can wipe out behaviour it learned earlier including its safety behaviour. So re-run safety and quality checks after every fine-tune.

### 13.6 Cost optimization

A well-tuned learning rate reduces the number of wasted training runs directly saving compute cost.

---

## 14. Summary

### 14.1 Key takeaways

- Learning rate controls how big a step the model's weights take with each update.
- Too high a rate risks instability while too low a rate makes progress painfully slow.
- Finding a good learning rate is one of the most important parts of successful training.

### 14.2 Important points to remember

- Start from a value recommended for similar models and tasks and search on a log scale.
- Watch training loss closely for spikes or NaN which usually mean the rate is too high.
- The next lesson covers local minima where the size of each step also decides which valley the model ends up in.

### 14.3 Quick revision

Learning rate controls how big a step the model's weights take with each update. On f(w) = w² any rate above 1 makes training blow up while a tiny rate barely moves. The next lesson covers local minima the dips in the loss surface where gradient descent can get stuck.

