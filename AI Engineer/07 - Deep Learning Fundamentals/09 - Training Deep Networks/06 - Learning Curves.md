# Learning Curves

*AI Engineer › Deep Learning Fundamentals › Training Deep Networks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/learning-curves

The previous lesson covered hyperparameters the settings chosen before training. Learning curves are the primary tool for reading the results those settings actually produced.

![Loss and accuracy over epochs plotted for training and validation revealing overfitting or underfitting](../images/learning-curves/1785843253189-626561288.png)

*This is exactly what learning curves show: how training and validation performance evolve revealing problems like overfitting.*

---

## 1. Introduction

### 1.1 What is it?

A learning curve is a plot of a model's training and validation loss or another metric over the course of training. The x axis is usually the epoch or the iteration number and the y axis is the metric. Two lines are drawn on the same chart: one measured on the training data and one on the validation data.

You will also meet a second meaning of the term. In classic machine learning and in scikit-learn's learning_curve function the x axis is the number of training examples rather than time. That version answers a different question: would more data help? This lesson focuses on the deep learning version where the x axis is training time.

### 1.2 Why does it exist?

Learning curves exist to give a clear visual way to diagnose how training is progressing revealing patterns like overfitting or underfitting both covered in an earlier module.

### 1.3 Why should you learn it?

Learning curves are the single most common diagnostic tool used throughout deep learning practice directly connecting to nearly every concept covered in the regularization module earlier in this course.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A doctor reading a patient's vital sign chart over time can spot trends and problems far more easily than looking at a single number in isolation. Learning curves give this same kind of over-time view into how a model's training is actually progressing.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants a quick visual way to tell whether their model is overfitting underfitting or training well without manually inspecting numbers at every epoch. Learning curves provide exactly this at a glance.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without learning curves diagnosing training problems would require manually comparing raw numbers across many epochs that is slow and easy to misread.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Learning curve | A plot of a metric like loss over the course of training |
| Training curve | The learning curve calculated from training data |
| Validation curve | The learning curve calculated from validation data |

### 3.2 Fundamental principles

Plotting training and validation loss together over epochs reveals patterns that a single number cannot. Both curves staying high signals underfitting a big gap between them signals overfitting both covered in an earlier module.

![Both curves high and close together signaling underfitting a big gap between curves signaling overfitting and both curves low and close together signaling a good fit all telling a story through the curve shape](../images/learning-curves/1785764100078-960602735.png)

*This ability to diagnose training health from shape alone is exactly why learning curves are so widely used.*

The common shapes and what they usually mean:

| Curve shape | Likely meaning | Typical action |
|---|---|---|
| Both losses high and flat | Underfitting or learning rate too low | Bigger model more epochs or higher learning rate |
| Training loss keeps falling while validation loss turns upward | Overfitting | Stop at the best epoch add regularisation or more data |
| Both losses fall and stay close | Healthy training | Keep going while validation still improves |
| Loss jumps around wildly or becomes nan | Learning rate too high or a data bug | Lower the learning rate or check inputs and labels |
| Training loss does not move at all from the first step | Code bug such as a missing optimizer.step() | Check the training loop |

### 3.3 Important components

- The metric being plotted often loss but sometimes accuracy or another evaluation metric covered in a later module.
- The x-axis usually epoch or iteration number both covered in earlier lessons of this module.
- The gap between training and validation curves the key signal for overfitting covered in an earlier module.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Record training and validation loss at the end of every epoch.
> - Plot both values against epoch number on the same chart.
> - Examine the shape and gap between the two curves.
> - Use this shape to diagnose underfitting overfitting or good healthy training covered in an earlier module.

### 4.2 Internal processing

Internally the training loop covered in the next lesson computes the average training loss over all batches of an epoch. A validation pass then computes the validation loss with the model in eval mode and gradients turned off. Both numbers are appended to lists or sent to a logger at the end of the epoch. Long runs often log the training loss every N iterations as well for a finer view.

### 4.3 Data flow

Metrics calculated during training and validation flow into a log or history object that is then used to generate the learning curve plot.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In early epochs both losses drop quickly. In middle epochs they slow down and may start to diverge. In later epochs the final shape reveals underfitting or overfitting clearly.

![Early epochs where both losses drop quickly middle epochs where losses slow down and start to diverge and later epochs where the shape reveals underfitting or overfitting](../images/learning-curves/1785764101535-230171844.png)

*Watching this progression over time is often more informative than looking only at the final epoch's numbers.*

### 5.2 Component interaction

- Learning curves directly visualize overfitting and underfitting covered in an earlier module.
- They rely on epochs and iterations covered earlier in this module as their time axis.
- Training loops covered next are what actually generate the metrics that get plotted as learning curves.

### 5.3 Scalability considerations

Learning curves scale to any training length though very long training runs may need to plot against iteration rather than epoch for finer detail.

### 5.4 Where it fits in production

Production training pipelines almost universally generate and monitor learning curves as a standard part of the training process.

---

## 6. Examples

### 6.1 Beginner example

The simplest learning curve can be read as a table. This linear model learns a real pattern so both losses fall together.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
X = torch.randn(500, 5)
y = X @ torch.tensor([[2.0], [-1.0], [0.5], [0.0], [1.5]]) + 0.5 * torch.randn(500, 1)
X_train, y_train, X_val, y_val = X[:400], y[:400], X[400:], y[400:]

model = nn.Linear(5, 1)
optimizer = torch.optim.SGD(model.parameters(), lr=0.05)
loss_fn = nn.MSELoss()

print("epoch  train   val")
for epoch in range(1, 41):
    optimizer.zero_grad()
    loss_fn(model(X_train), y_train).backward()
    optimizer.step()
    with torch.no_grad():
        train_loss = loss_fn(model(X_train), y_train).item()
        val_loss = loss_fn(model(X_val), y_val).item()
    if epoch in (1, 5, 10, 20, 40):
        print(f"{epoch:>5}  {train_loss:.3f}  {val_loss:.3f}")

```

Output:

```text
epoch  train   val
    1  6.637  4.609
    5  2.842  2.001
   10  1.106  0.830
   20  0.340  0.350
   40  0.237  0.312
```

Both columns drop fast at first and then flatten close to each other. That is a healthy fit. The noise added to the data has variance 0.25 so a loss near 0.25 is about as good as any model can do. In the first few epochs validation loss is even lower than training loss. With a small validation set of 100 examples that simply means it happens to contain slightly easier examples.

### 6.2 Intermediate example

Now train a large network on only 30 noisy examples with and without weight decay from the regularisation module and compare the curves by their key numbers.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
X_train = torch.rand(30, 1) * 4 - 2
y_train = torch.sin(3 * X_train) + 0.3 * torch.randn(30, 1)
X_val = torch.rand(200, 1) * 4 - 2
y_val = torch.sin(3 * X_val) + 0.3 * torch.randn(200, 1)

def curves(weight_decay, epochs=1500):
    torch.manual_seed(1)
    model = nn.Sequential(nn.Linear(1, 128), nn.Tanh(), nn.Linear(128, 128), nn.Tanh(), nn.Linear(128, 1))
    optimizer = torch.optim.AdamW(model.parameters(), lr=0.01, weight_decay=weight_decay)
    train_losses, val_losses = [], []
    for epoch in range(epochs):
        loss = nn.functional.mse_loss(model(X_train), y_train)
        optimizer.zero_grad()
        loss.backward()
        optimizer.step()
        with torch.no_grad():
            train_losses.append(nn.functional.mse_loss(model(X_train), y_train).item())
            val_losses.append(nn.functional.mse_loss(model(X_val), y_val).item())
    return train_losses, val_losses

for wd in [0.0, 1.0]:
    train_losses, val_losses = curves(wd)
    best = min(range(len(val_losses)), key=val_losses.__getitem__)
    gap = val_losses[-1] - train_losses[-1]
    print(f"weight_decay {wd}: best val {val_losses[best]:.3f} at epoch {best + 1}, "
          f"final train {train_losses[-1]:.3f}, final val {val_losses[-1]:.3f}, gap {gap:.3f}")

```

Output:

```text
weight_decay 0.0: best val 0.118 at epoch 76, final train 0.010, final val 0.175, gap 0.166
weight_decay 1.0: best val 0.110 at epoch 333, final train 0.045, final val 0.115, gap 0.070
```

Without weight decay validation loss is lowest at epoch 76 and then rises while training loss keeps falling towards zero. That widening gap is overfitting. With weight decay the best point comes much later the final gap is less than half and the final validation loss is much better. The curves show the effect of the regularisation far more clearly than a single final number would.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In 2022 Meta published the full logbook of training its OPT-175B language model. It shows the training loss curve with sudden loss spikes and the team restarting from an earlier checkpoint with a lower learning rate each time. Reading the curve live was how they spotted every one of these problems.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that records both curves in the correct way and plots them with matplotlib. The data is small and noisy so the curves show overfitting clearly.

```python
import torch
import torch.nn as nn
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

torch.manual_seed(0)
X_train = torch.rand(30, 1) * 4 - 2
y_train = torch.sin(3 * X_train) + 0.3 * torch.randn(30, 1)
X_val = torch.rand(200, 1) * 4 - 2
y_val = torch.sin(3 * X_val) + 0.3 * torch.randn(200, 1)

torch.manual_seed(1)
model = nn.Sequential(nn.Linear(1, 128), nn.Tanh(), nn.Linear(128, 128), nn.Tanh(), nn.Linear(128, 1))
optimizer = torch.optim.Adam(model.parameters(), lr=0.01)
loss_fn = nn.MSELoss()

train_losses, val_losses = [], []
for epoch in range(600):
    model.train()
    loss = loss_fn(model(X_train), y_train)
    optimizer.zero_grad()
    loss.backward()
    optimizer.step()

    model.eval()
    with torch.no_grad():
        train_losses.append(loss_fn(model(X_train), y_train).item())
        val_losses.append(loss_fn(model(X_val), y_val).item())

best_epoch = min(range(len(val_losses)), key=val_losses.__getitem__) + 1
print(f"Lowest validation loss {min(val_losses):.3f} at epoch {best_epoch}")
print(f"Final train loss {train_losses[-1]:.3f}, final validation loss {val_losses[-1]:.3f}")

epochs = range(1, len(train_losses) + 1)
plt.plot(epochs, train_losses, label="train")
plt.plot(epochs, val_losses, label="validation")
plt.axvline(best_epoch, linestyle="--", color="grey", label=f"best epoch {best_epoch}")
plt.yscale("log")
plt.xlabel("epoch")
plt.ylabel("MSE loss")
plt.legend()
plt.savefig("learning_curve.png", dpi=120)
print("Saved learning_curve.png")

```

Output:

```text
Lowest validation loss 0.118 at epoch 76
Final train loss 0.029, final validation loss 0.142
Saved learning_curve.png
```

The saved plot shows training loss falling all the way while validation loss bottoms out around epoch 76 and slowly rises after that.

### 7.2 Code explanation

- train_losses and val_losses collect one value per epoch.
- Both losses are measured after the update with the model in eval mode so the two lines are measured the same way and are directly comparable.
- The best epoch is the one with the lowest validation loss. That is the point where a checkpoint should have been saved.
- A log scale on the y axis makes the late part of the curves readable even though early losses are much larger.
- matplotlib.use("Agg") lets the script save the image on a server with no display.

### 7.3 Best coding practices

- Always plot training and validation curves together never just one alone to properly diagnose training health.
- Measure validation in eval mode with torch.no_grad() so dropout and batch normalisation behave as they will in production.
- Save learning curve plots or the logged numbers alongside model checkpoints covered later in this module for later review.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Matplotlib the standard Python library for plotting learning curves.
- TensorBoard where SummaryWriter.add_scalar logs a value per step and the dashboard draws the curves live.
- Weights and Biases and MLflow where wandb.log or mlflow.log_metric record metrics that appear as curves across runs.
- scikit-learn's learning_curve for the other kind of learning curve: score against training set size.

### 8.2 Frameworks

Most training frameworks integrate easily with visualization tools that automatically generate learning curves from logged metrics.

### 8.3 Tools

Experiment tracking dashboards typically display learning curves as the primary view for monitoring an active or completed training run.

### 8.4 When to use each

Always review learning curves after training and ideally monitor them live during training for very long runs.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gives a clear visual diagnosis of training health at a glance.
- Makes it easy to compare the effect of different hyperparameters or techniques.

### 9.2 Drawbacks

- Can be noisy for small datasets or small batch sizes making patterns harder to read.
- Requires consistently logging metrics throughout training to generate.

### 9.3 Trade-offs

Generating learning curves adds a small logging overhead in exchange for a much clearer faster way to diagnose training problems.

### 9.4 Common mistakes

- Only plotting training loss missing the validation curve needed to detect overfitting covered in an earlier module.
- Misreading noisy curves as a real trend without considering natural variation.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice always plots training and validation curves together and reviews them before finalizing a model.

### 10.2 Optimization techniques

Use learning curves to guide hyperparameter tuning covered in the previous lesson by comparing curve shapes across different settings.

### 10.3 Performance recommendations

Log metrics frequently enough to produce a smooth readable learning curve without adding excessive logging overhead.

---

## 11. Real Company Usage

### 11.1 Meta: the OPT-175B logbook

Meta released the day by day logbook of its OPT-175B training run. It records loss spikes seen on the learning curve and the restarts and learning rate changes made in response. It is one of the most detailed public examples of reading learning curves at scale.

### 11.2 DeepMind: Chinchilla

DeepMind's 2022 Chinchilla paper trained over 400 language models of different sizes and studied their training loss curves. From these curves it concluded that many large models were undertrained and that model size and training tokens should grow together.

### 11.3 OpenAI: predicting GPT-4 loss

The GPT-4 technical report says OpenAI predicted the final loss of GPT-4 from much smaller runs using a fitted scaling curve. The curve from models trained with up to 10,000 times less compute matched the final result closely.

### 11.4 Production architecture

Production machine learning pipelines universally generate and review learning curves before a model is approved for deployment.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a model and generate a learning curve then use its shape to diagnose whether the model is underfitting overfitting or fitting well.

### 12.2 Step-by-step implementation

1. Train a model while logging training and validation loss at every epoch.
2. Plot both curves together on the same chart.
3. Diagnose whether the curve shape indicates underfitting overfitting or a good fit.
4. Adjust a hyperparameter covered in the previous lesson and repeat to see how the curve shape changes.

### 12.3 Production-ready approach

A production-ready approach reviews learning curves as a standard health check before approving any model for deployment.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is forgetting to log validation metrics which leaves only a training curve that cannot reveal overfitting. Another is comparing a training loss computed in train mode with dropout switched on against a validation loss computed in eval mode. The training line then looks worse than it is and validation can appear lower than training for that reason alone. A third is plotting the loss of only the last batch of each epoch which makes the curve far noisier than the true epoch average.

### 13.2 Debugging techniques

If a learning curve looks unusual check whether metrics were logged correctly and consistently at every epoch.

### 13.3 Monitoring

Monitor learning curves live during long training runs to catch problems early rather than waiting until training completes.

### 13.4 Logging

Log training and validation metrics at every epoch storing them in a format that can be easily plotted later.

### 13.5 Security

Learning curves are not sensitive in themselves but experiment dashboards often show dataset names sample predictions and config values next to them. Keep projects on tools such as Weights and Biases private when the data or model is confidential.

### 13.6 Cost optimization

Catching problems early through learning curves can save significant compute by stopping a poorly configured training run sooner.

---

## 14. Summary

### 14.1 Key takeaways

- A learning curve plots training and validation metrics over the course of training.
- Its shape reveals underfitting overfitting or good healthy training.
- It is one of the most widely used diagnostic tools in deep learning.

### 14.2 Important points to remember

- Always plot training and validation curves together never just one alone.
- Use learning curves to guide hyperparameter tuning decisions.
- The next lesson covers training loops the code that actually produces these metrics.

### 14.3 Quick revision

A learning curve plots training and validation metrics over time with its shape revealing whether a model is underfitting overfitting or training well. The next lesson covers training loops the actual code structure that runs training and produces the metrics behind these curves.

