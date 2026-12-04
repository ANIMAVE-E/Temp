# Overfitting

*AI Engineer › Deep Learning Fundamentals › Regularization Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/overfitting

The previous module covered how to choose a good starting point for a network's weights. This module covers regularization a set of techniques for keeping a trained model from memorizing noise starting with overfitting itself.

![A model fitting training data perfectly but failing to generalize to new data](../images/overfitting/1785843135324-557972267.png)

*This is exactly what overfitting looks like: a model that memorizes training data instead of learning patterns that generalize.*

---

## 1. Introduction

### 1.1 What is it?

Overfitting happens when a model learns the training data too closely including its noise and quirks instead of learning the general patterns that would help it on new data.

### 1.2 Why does it exist?

Overfitting exists because a sufficiently complex model can fit almost any training set perfectly including its random noise if trained for long enough without any restraint. Noise here means the part of each label that the input features cannot explain such as measurement errors or plain luck. A network with millions of weights and only a few thousand examples has more than enough freedom to memorise every example one by one.

### 1.3 Why should you learn it?

Recognizing overfitting is the first step toward every regularization technique covered in this module since each one exists specifically to fight this problem.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A student who memorizes the exact answers to last year's exam questions may score perfectly on those same questions again but struggle badly on this year's exam with different questions. Overfitting is a model doing the same thing memorizing training examples instead of learning the underlying subject.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team notices their model scores excellently on training data but performs poorly once deployed on real new customer data. This gap is the classic symptom of overfitting.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without understanding overfitting teams might chase perfect training scores without realizing this can actually make real-world performance worse.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Overfitting | A model learning training data too closely including its noise |
| Training loss | How well a model fits the data it was trained on |
| Validation loss | How well a model performs on data it has not seen during training |
| Generalization | A model's ability to perform well on new unseen data |

### 3.2 Fundamental principles

As training continues training loss keeps dropping since the model keeps adjusting to fit its training examples. Validation loss falls at first while the model learns real patterns. Then it flattens and often starts rising again because the model is now fitting noise that does not repeat in new data. The size of the gap between the two curves is called the generalization gap.

![Training loss continuing to drop validation loss starting to rise again and a growing gap between the two](../images/overfitting/1785761261409-163390062.png)

*This growing gap between training and validation loss is the clearest sign of overfitting.*

### 3.3 Important components

- Training data that the model can memorize instead of generalize from.
- Validation data used to detect overfitting by measuring performance on unseen examples.
- Model complexity that determines how easily a model can memorize noise.
- Training time since the longer a flexible model trains on the same small dataset the more noise it absorbs.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Train a model and track both training loss and validation loss at every epoch.
> - Watch for training loss continuing to fall while validation loss stops falling or starts rising.
> - Identify the point where this gap begins growing as the onset of overfitting.
> - Apply a regularization technique covered throughout this module to reduce the gap.

### 4.2 Internal processing

Internally a model with enough capacity can adjust its weights to fit even the random noise in its training examples producing very low training loss but poor generalization.

### 4.3 Data flow

Training data flows through the model repeatedly during training gradually being memorized in detail. Validation data kept separate reveals whether this memorization has gone too far.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An overfit model memorizes training examples exactly and fails on new unseen examples. A well-fit model learns general patterns instead and performs well on new unseen examples.

![An overfit model memorizing training examples exactly and failing on new examples versus a well-fit model learning general patterns and performing well on new examples](../images/overfitting/1785761262824-865496958.png)

*This contrast between memorizing and generalizing is the central idea behind every regularization technique in this module.*

### 5.2 Component interaction

- Overfitting connects directly to model capacity that relates to the network architecture choices covered earlier in this course.
- Underfitting covered next is the opposite problem where a model is too simple to learn even the useful patterns.
- Most topics in this module such as L1 and L2 regularization dropout data augmentation and weight decay exist to reduce overfitting.

### 5.3 Scalability considerations

Larger models with more parameters are generally more prone to overfitting especially when trained on relatively small datasets. More data is the most reliable cure because noise does not repeat across examples while real patterns do. Doubling the data often helps more than any regularization setting.

### 5.4 Where it fits in production

Every production training pipeline monitors for overfitting using a held-out validation set before deciding a model is ready to deploy.

---

## 6. Examples

### 6.1 Beginner example

Fit polynomials to 15 noisy points drawn from a sine curve. A degree 3 polynomial follows the real curve. A degree 14 polynomial has enough freedom to pass almost through every point. Its training error is lower but its validation error is many times higher.

```python
import numpy as np
from sklearn.linear_model import LinearRegression
from sklearn.metrics import mean_squared_error
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import PolynomialFeatures

rng = np.random.default_rng(0)
x_train = np.sort(rng.uniform(0, 1, 15)).reshape(-1, 1)
y_train = np.sin(2 * np.pi * x_train).ravel() + rng.normal(0, 0.2, 15)
x_val = rng.uniform(0, 1, 200).reshape(-1, 1)
y_val = np.sin(2 * np.pi * x_val).ravel() + rng.normal(0, 0.2, 200)

for degree in [3, 14]:
    model = make_pipeline(PolynomialFeatures(degree), LinearRegression())
    model.fit(x_train, y_train)
    train_mse = mean_squared_error(y_train, model.predict(x_train))
    val_mse = mean_squared_error(y_val, model.predict(x_val))
    print(f"degree {degree}: train MSE {train_mse:.4f}, val MSE {val_mse:.4f}")

# Output:
# degree 3: train MSE 0.0108, val MSE 0.0586
# degree 14: train MSE 0.0072, val MSE 0.4353
```

### 6.2 Intermediate example

A network can even memorise labels that are pure coin flips. Here the 100 training labels are random so there is no pattern to learn at all. The network still reaches 100 percent training accuracy while validation accuracy stays at chance level of about 50 percent. Perfect training accuracy on its own proves nothing.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
X_train = torch.randn(100, 20)
y_train = torch.randint(0, 2, (100,)).float()
X_val = torch.randn(1000, 20)
y_val = torch.randint(0, 2, (1000,)).float()

model = nn.Sequential(nn.Linear(20, 256), nn.ReLU(), nn.Linear(256, 1))
optimizer = torch.optim.Adam(model.parameters(), lr=0.01)
loss_fn = nn.BCEWithLogitsLoss()

for step in range(500):
    optimizer.zero_grad()
    loss = loss_fn(model(X_train).squeeze(1), y_train)
    loss.backward()
    optimizer.step()

with torch.no_grad():
    train_acc = ((model(X_train).squeeze(1) > 0).float() == y_train).float().mean()
    val_acc = ((model(X_val).squeeze(1) > 0).float() == y_val).float().mean()
print(f"Train accuracy on random labels: {train_acc.item():.0%}")
print(f"Validation accuracy: {val_acc.item():.0%}")

# Output:
# Train accuracy on random labels: 100%
# Validation accuracy: 49%
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Kaggle competitions show a public leaderboard scored on part of the hidden test data and decide the final ranking on a private part. Teams that tune their models again and again to climb the public board often drop many places on the private board. They overfitted to the public test split.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example demonstrating overfitting with PyTorch. The target depends on only the first two features plus noise and the network is trained on just 20 examples.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
X_train = torch.rand(20, 10)
y_train = X_train[:, :2].sum(dim=1, keepdim=True) + 0.3 * torch.randn(20, 1)
X_val = torch.rand(200, 10)
y_val = X_val[:, :2].sum(dim=1, keepdim=True) + 0.3 * torch.randn(200, 1)

model = nn.Sequential(nn.Linear(10, 200), nn.ReLU(), nn.Linear(200, 1))
optimizer = torch.optim.Adam(model.parameters(), lr=0.01)
loss_fn = nn.MSELoss()

best_val, best_epoch = float("inf"), 0
for epoch in range(300):
    optimizer.zero_grad()
    train_loss = loss_fn(model(X_train), y_train)
    train_loss.backward()
    optimizer.step()

    with torch.no_grad():
        val_loss = loss_fn(model(X_val), y_val).item()
    if val_loss < best_val:
        best_val, best_epoch = val_loss, epoch

    if epoch % 50 == 0 or epoch == 299:
        print(f"Epoch {epoch}: train {train_loss.item():.4f}, val {val_loss:.4f}")

print(f"Best val {best_val:.4f} at epoch {best_epoch}")

# Output:
# Epoch 0: train 1.5141, val 0.4306
# Epoch 50: train 0.0392, val 0.1394
# Epoch 100: train 0.0108, val 0.1573
# Epoch 150: train 0.0030, val 0.1824
# Epoch 200: train 0.0002, val 0.2095
# Epoch 250: train 0.0000, val 0.2180
# Epoch 299: train 0.0000, val 0.2191
# Best val 0.1331 at epoch 42
```

### 7.2 Code explanation

- A small training set of 20 examples combined with a model of about 2400 weights makes overfitting likely.
- Training loss falls to zero which is below the noise level of 0.09 (0.3 squared). That is only possible by memorising the noise.
- Validation loss is lowest around epoch 42 and then rises steadily. That best epoch is where you would stop training.
- torch.manual_seed makes the printed numbers repeatable.

### 7.3 Best coding practices

- Always keep a separate validation set to detect overfitting never judge a model using only training performance.
- Track both training and validation metrics throughout training not just at the end.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch and TensorFlow both providing straightforward ways to evaluate on a validation set during training.
- Experiment tracking tools like TensorBoard commonly used to plot training and validation curves side by side.

### 8.2 Frameworks

Most training frameworks include built-in support for validation loops making it easy to monitor for overfitting throughout training.

### 8.3 Tools

Visualization tools that plot loss curves side by side are the most common way teams detect overfitting in practice.

### 8.4 When to use each

Always monitor for overfitting whenever training a model with enough capacity to memorize its training data.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Understanding overfitting helps teams correctly interpret training results instead of chasing misleading training scores.
- It motivates every regularization technique covered in the rest of this module.

### 9.2 Drawbacks

- Detecting overfitting requires setting aside validation data that cannot be used for training.
- Some overfitting can be subtle and only show up with careful monitoring.

### 9.3 Trade-offs

Setting aside data for validation reduces the amount of data available for training. But without it overfitting can go completely undetected until deployment.

### 9.4 Common mistakes

- Judging a model only by its training loss missing signs of overfitting entirely.
- Not setting aside a proper validation set before training begins.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice always includes a validation set and tracks both training and validation metrics throughout training.

### 10.2 Optimization techniques

Watch for the point where validation loss stops improving or starts rising and treat this as a signal to apply regularization or stop training.

### 10.3 Performance recommendations

When validation loss rises first try to get more training data or data augmentation. Then add regularization such as weight decay or dropout and tune its strength on the validation set.

---

## 11. Real Company Usage

### 11.1 Google

The 2017 Google Brain paper Understanding deep learning requires rethinking generalization by Zhang and colleagues showed that standard image networks can reach zero training error on CIFAR-10 even when every label is replaced by a random one. This proved that modern networks have enough capacity to memorise and that a held out set is the only honest measure of learning.

### 11.2 OpenAI

The GPT-3 paper from OpenAI includes a section on measuring benchmark contamination. The team searched the training data for overlap with each test set because a model that has seen the test questions during training can score well by memory rather than by skill.

### 11.3 Meta

Meta AI (then Facebook AI) launched Dynabench in 2021 because models were reaching very high scores on fixed benchmarks yet failing on slightly different inputs. Humans write new examples that fool the current model so the test set keeps changing and cannot be memorised.

### 11.4 Netflix

The Netflix Prize split its hidden data into a quiz set shown on the public leaderboard and a test set used only to pick the winner. This stopped teams from winning by tuning against leaderboard feedback which is a form of overfitting to the evaluation data.

### 11.5 Amazon

Amazon SageMaker Debugger provides built-in rules that watch training jobs. Its Overfit rule compares training and validation loss and raises an alert when the validation loss stops tracking the training loss.

### 11.6 Production architecture

Production machine learning pipelines universally include validation monitoring as a standard required step before any model is approved for deployment.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a high-capacity model on a small dataset and observe overfitting directly through its training and validation loss curves.

### 12.2 Step-by-step implementation

1. Create a small training set and a larger separate validation set.
2. Train a model with enough capacity to memorize the training set.
3. Plot training and validation loss together across all epochs.
4. Identify the epoch where the two curves begin to diverge.

### 12.3 Production-ready approach

A production-ready approach always tracks validation performance and treats a widening gap from training performance as a signal to intervene.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is training for a fixed number of epochs without checking validation loss potentially training well past the point where overfitting began.

### 13.2 Debugging techniques

If deployed performance is worse than expected check the training and validation loss curves from training for signs of overfitting.

### 13.3 Monitoring

Monitor training and validation loss together in real time during training not just at the very end.

### 13.4 Logging

Log both training and validation metrics at every epoch to make overfitting visible after the fact.

### 13.5 Security

There are no special security concerns unique to overfitting itself.

### 13.6 Cost optimization

Detecting overfitting early can save significant compute cost by stopping training before it wastes further epochs on a model that will not improve.

---

## 14. Summary

### 14.1 Key takeaways

- Overfitting happens when a model learns training data too closely including its noise.
- A growing gap between training and validation loss is the clearest sign of overfitting.
- More data is the most reliable cure and most techniques in this module exist to reduce overfitting.

### 14.2 Important points to remember

- Always keep a separate validation set to detect overfitting.
- Low training loss alone does not mean a model is good.
- The next lesson covers underfitting the opposite problem.

### 14.3 Quick revision

Overfitting happens when a model memorizes training data instead of learning general patterns shown by a growing gap between training and validation loss. The next lesson covers underfitting where a model is too simple to learn even the useful patterns in the first place.

