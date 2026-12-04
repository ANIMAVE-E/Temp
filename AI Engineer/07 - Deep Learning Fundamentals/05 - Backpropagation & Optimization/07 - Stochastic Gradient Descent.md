# Stochastic Gradient Descent

*AI Engineer › Deep Learning Fundamentals › Backpropagation & Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/stochastic-gradient-descent

The previous lesson covered gradient descent in its classic form where every single step uses the loss over the entire dataset. That form is often called Batch Gradient Descent and it gives one slow but stable step per full pass. Stochastic Gradient Descent (SGD) takes the opposite extreme. It takes one fast noisy step using just a single randomly picked example at a time.

![A single random example used to compute the gradient giving fast but noisy updates](../images/stochastic-gradient-descent/1785843033907-105971936.png)

*This is exactly what stochastic gradient descent does: it updates using just one random example at a time.*

---

## 1. Introduction

### 1.1 What is it?

Stochastic Gradient Descent updates the network's weights after looking at just a single training example at a time rather than the entire dataset.

In symbols plain gradient descent updates a weight w with w ← w − η × ∇L(w). Here L is the average loss over all n training examples and η (eta) is the learning rate. SGD keeps the same rule but swaps the full gradient for the gradient of one example i picked at random. The update becomes w ← w − η × ∇Lᵢ(w). The learning rate η is the subject of the next lesson.

### 1.2 Why does it exist?

Batch Gradient Descent must look at every example before it can make even one update. With 10 million examples that means 10 million forward and backward calculations for a single step. Stochastic Gradient Descent makes 10 million updates in that same amount of work. It exists so that training can start improving the model long before a full pass over the data is finished.

### 1.3 Why should you learn it?

Stochastic Gradient Descent is the opposite extreme from Batch Gradient Descent. Understanding both extremes makes the practical middle ground called mini-batch gradient descent easy to appreciate when you meet it in the Deep Learning Fundamentals course. The name SGD is also everywhere in code. PyTorch calls its basic optimizer torch.optim.SGD so you will see it in almost every training script.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Making a quick business decision based on feedback from just one single customer lets you act immediately though your decision might be a bit noisy or unrepresentative compared to surveying everyone first. Stochastic Gradient Descent makes this exact same speed-for-stability trade.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team training on a massive dataset cannot afford to wait for a full pass through all the data before making even one weight update. Stochastic Gradient Descent lets them update weights immediately after every single example.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without Stochastic Gradient Descent teams working with very large datasets would have no way to make frequent timely progress during training.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Single example update | Updating weights based on the gradient from just one training example |
| Noisy gradient | A gradient estimate that varies significantly from example to example |
| Update frequency | How often weights are actually adjusted during training |
| Epoch | One full pass over every example in the training set |
| Unbiased estimate | An estimate whose average value over many random draws equals the true value |
| Mini-batch | A small random group of examples such as 32 or 256 used for one update |

### 3.2 Fundamental principles

Stochastic Gradient Descent picks one training example calculates its gradient alone and immediately updates every weight based on just that single example's contribution.

Why does one example give a useful direction at all? Because the example is picked at random. The full gradient is just the average of all n single example gradients. So if every example is equally likely to be picked then the expected value of the single example gradient equals the full gradient. In statistics this is called an unbiased estimate. Any one step can point a little off but the errors cancel out over many steps. That is why SGD still heads toward a good region even though each step is noisy.

![Picking a single random training example calculating its gradient alone and immediately updating every weight](../images/stochastic-gradient-descent/1785759740236-392943565.png)

*This single-example immediate-update cycle is the entire defining mechanism behind Stochastic Gradient Descent.*

### 3.3 Important components

- The single training example providing the only information for that update.
- The noisy gradient estimate varying significantly from one example to the next.
- The high update frequency adjusting weights after every single example.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Randomly select a single training example.
> - Run a forward pass and calculate the gradient using only that example.
> - Immediately update every weight based on this single-example gradient.
> - Repeat this process for every example in the dataset then start over for the next epoch.

### 4.2 Internal processing

Internally each weight update is extremely cheap. Batch Gradient Descent does n gradient calculations per update while SGD does one. For a dataset of 1 lakh examples that is 1 lakh times less work per step. The price is variance. A single example can be unusual so its gradient can point well away from the true downhill direction.

### 4.3 Data flow

One training example at a time flows through the network producing a gradient that immediately updates every weight before the next example is processed.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The path Stochastic Gradient Descent takes toward the minimum is noisy and zigzagging but each step is extremely cheap to compute meaning far more updates happen in the same amount of time compared to Batch Gradient Descent.

![The path to the minimum being noisy and zigzagging each step being extremely cheap to compute and far more updates happening in the same amount of time](../images/stochastic-gradient-descent/1785759741642-357956628.png)

*This noisy-but-fast trade-off is the defining characteristic that distinguishes Stochastic Gradient Descent from its full-batch counterpart.*

### 5.2 Component interaction

- Stochastic Gradient Descent represents the opposite extreme from the full batch form of gradient descent covered in the previous lesson.
- Its noisy updates can sometimes help escape shallow local minima on the loss surface. The local minima lesson later in this module looks at this in detail.
- Mini-batch gradient descent is the practical middle ground between these two extremes. It averages the gradient over a small random group of examples and gets its own lesson in the Deep Learning Fundamentals course.

### 5.3 Scalability considerations

Stochastic Gradient Descent scales well to very large datasets since it never needs to process the entire dataset at once.

### 5.4 Where it fits in production

Pure Stochastic Gradient Descent using exactly one example per update is rarely used directly in production since mini-batches typically offer a better practical balance.

---

## 6. Examples

### 6.1 Beginner example

Implementing Stochastic Gradient Descent on a small dataset and observing its noisier more erratic loss curve compared to Batch Gradient Descent.

```python
import numpy as np

rng = np.random.default_rng(0)
x = rng.uniform(0, 1, 200)
y = 3 * x + 2 + rng.normal(0, 0.1, 200)

w, b = 0.0, 0.0
lr = 0.1

for epoch in range(20):
    for i in rng.permutation(len(x)):
        error = (w * x[i] + b) - y[i]
        grad_w = 2 * error * x[i]
        grad_b = 2 * error
        w -= lr * grad_w
        b -= lr * grad_b

print(f"w = {w:.2f}, b = {b:.2f}")
```

Running this prints w = 2.98 and b = 1.98. The true values are 3 and 2. The small gap is the noise of single example steps with a fixed learning rate. The weights keep jiggling around the answer instead of settling exactly on it.

### 6.2 Intermediate example

Comparing what each method achieves after exactly one pass over the same 1,000 examples. Both use the same learning rate and start from zero.

```python
import numpy as np

rng = np.random.default_rng(0)
x = rng.uniform(0, 1, 1000)
y = 3 * x + 2 + rng.normal(0, 0.1, 1000)

def full_loss(w, b):
    return np.mean((w * x + b - y) ** 2)

lr = 0.1

w, b = 0.0, 0.0
error = w * x + b - y
w -= lr * np.mean(2 * error * x)
b -= lr * np.mean(2 * error)
print(f"Batch GD after one pass: 1 update, loss = {full_loss(w, b):.4f}")

w, b = 0.0, 0.0
for i in rng.permutation(len(x)):
    error = w * x[i] + b - y[i]
    w -= lr * 2 * error * x[i]
    b -= lr * 2 * error
print(f"SGD after one pass: {len(x)} updates, loss = {full_loss(w, b):.4f}")
```

This prints a loss of 7.4404 for Batch Gradient Descent and 0.0107 for SGD. Both did the same amount of computation. Batch Gradient Descent used it for one careful step while SGD used it for 1,000 rough steps and got far closer to the answer.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The core idea behind Stochastic Gradient Descent updating frequently on small amounts of data directly inspired the mini-batch approach that powers virtually all modern large-scale deep learning training.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example in PyTorch. It shuffles the data every epoch and updates after every single example. After each epoch it measures the loss on the whole dataset so you can watch training progress.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
X = torch.rand(50, 4)
true_w = torch.tensor([[1.0], [-2.0], [0.5], [3.0]])
y = X @ true_w + 0.1 * torch.randn(50, 1)

model = nn.Linear(4, 1)
optimizer = torch.optim.SGD(model.parameters(), lr=0.05)
loss_fn = nn.MSELoss()

for epoch in range(5):
    for i in torch.randperm(len(X)):
        optimizer.zero_grad()
        prediction = model(X[i:i+1])
        loss = loss_fn(prediction, y[i:i+1])
        loss.backward()
        optimizer.step()
    with torch.no_grad():
        epoch_loss = loss_fn(model(X), y).item()
    print(f"epoch {epoch + 1}: loss on all 50 examples = {epoch_loss:.4f}")

# Output:
# epoch 1: loss on all 50 examples = 0.4527
# epoch 2: loss on all 50 examples = 0.2506
# epoch 3: loss on all 50 examples = 0.1166
# epoch 4: loss on all 50 examples = 0.0627
# epoch 5: loss on all 50 examples = 0.0408
```

### 7.2 Code explanation

- torch.randperm(len(X)) gives a fresh random order of the 50 examples every epoch which is the stochastic part of SGD.
- X[i:i+1] selects exactly one training example while keeping the batch dimension the model expects.
- optimizer.step() runs after every single example so 50 updates happen per epoch matching the definition of SGD exactly.
- The torch.no_grad() block measures loss on all 50 examples. A single example loss jumps around too much to judge progress.

### 7.3 Best coding practices

- In practice mini-batch gradient descent is almost always preferred over pure single example updates because it uses hardware better.
- Shuffle the dataset before each epoch to ensure examples are processed in a genuinely random order.
- Fix the random seed while experimenting so that two runs can be compared fairly.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch torch.optim.SGD and Keras keras.optimizers.SGD implement the update rule. Whether it acts as pure SGD or mini-batch depends only on how many examples your data loader feeds per step.
- scikit-learn SGDClassifier and SGDRegressor update the model one sample at a time and support partial_fit for data that arrives in chunks.

### 8.2 Frameworks

The optimizer does not decide the batch size. The data pipeline does. In PyTorch a DataLoader uses batch_size=1 by default so you must set it yourself. In Keras model.fit uses a batch size of 32 by default. So the class named SGD is usually running mini-batch updates in real code.

### 8.3 Tools

Training visualization tools clearly show the noisier more erratic loss curve typical of pure Stochastic Gradient Descent.

### 8.4 When to use each

Use pure Stochastic Gradient Descent mainly for understanding the concept while relying on mini-batch approaches for real practical training.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Extremely fast per-step update scaling well to very large datasets.
- Its noisy updates can sometimes help escape shallow unhelpful local minima.

### 9.2 Drawbacks

- Produces a noisy zigzagging path toward the loss minimum.
- Does not take advantage of efficient parallel computation the way batches do.

### 9.3 Trade-offs

Stochastic Gradient Descent offers extremely frequent fast updates. But it trades away the stability and computational efficiency that processing data in batches provides.

### 9.4 Common mistakes

- Using pure single-example updates in practice missing out on the efficiency gains from processing small batches together.
- Forgetting to shuffle the dataset causing the order of examples to bias training.

---

## 10. Best Practices

### 10.1 Industry standards

Understand pure Stochastic Gradient Descent conceptually but use mini-batches for actual training. Batch sizes between 32 and 512 are common starting points.

### 10.2 Optimization techniques

Always shuffle the dataset before each epoch when using any stochastic approach.

### 10.3 Performance recommendations

Recognize that pure single-example updates rarely take full advantage of modern hardware's parallel processing capabilities.

---

## 11. Real Company Usage

### 11.1 Google

Google's 2012 paper Large Scale Distributed Deep Networks (DistBelief) introduced Downpour SGD. Many copies of a model ran SGD on different slices of the data and sent their updates to shared parameter servers.

### 11.2 OpenAI

OpenAI's GPT-3 paper reports training with Adam which is a refined descendant of SGD. It used mini-batches that grew to about 3.2 million tokens per update for the largest model.

### 11.3 Meta

Meta built PyTorch where torch.optim.SGD is the basic optimizer. Its 2017 research paper Accurate Large Minibatch SGD showed how to train ResNet-50 on ImageNet in one hour by scaling SGD across 256 GPUs.

### 11.4 Netflix

During the Netflix Prize Simon Funk popularised training matrix factorisation recommenders with SGD. The 2009 paper Matrix Factorization Techniques for Recommender Systems by members of the winning team describes SGD as a standard way to learn user and movie factors.

### 11.5 Amazon

Amazon SageMaker's built-in Linear Learner trains linear and logistic models with stochastic gradient style optimizers. It lets you pick among options such as plain SGD and Adam.

### 11.6 Microsoft

Vowpal Wabbit is an open source online learning system that began at Yahoo Research and continued at Microsoft Research. It learns from one example at a time with SGD style updates which makes it fast on huge data streams.

### 11.7 Production architecture

Production deep learning training almost universally uses mini-batch approaches that blend the ideas of both Batch and Stochastic Gradient Descent.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare the loss curves of Batch and Stochastic Gradient Descent on the same dataset observing the difference in smoothness and speed.

### 12.2 Step-by-step implementation

1. Train a model using Batch Gradient Descent and record its loss curve.
2. Train an identical model using pure Stochastic Gradient Descent and record its loss curve.
3. Compare the smoothness and total training time between the two approaches.
4. Discuss the practical trade-offs observed.

### 12.3 Production-ready approach

A production-ready approach uses mini-batch gradient descent. It combines the frequent updates of SGD with the stability and hardware efficiency of averaging over a batch.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is not shuffling data before each epoch. If a dataset is sorted by label the model sees all the cats and then all the dogs. Each run of similar examples drags the weights one way and the loss swings wildly.

### 13.2 Debugging techniques

If a Stochastic Gradient Descent loss curve seems unusually noisy confirm the data is being properly shuffled between epochs.

### 13.3 Monitoring

Monitor the loss curve's general trend rather than individual step-to-step fluctuations since noise is expected with Stochastic Gradient Descent.

### 13.4 Logging

Log an averaged loss over recent steps rather than every single noisy individual step for clearer training progress tracking.

### 13.5 Security

Each SGD step is driven by one person's record so a model can end up memorising individual examples. DP-SGD (differentially private SGD from Abadi and others in 2016) clips every example's gradient and adds random noise before the update. The Opacus library brings this to PyTorch for sensitive data such as health or banking records.

### 13.6 Cost optimization

Pure single-example updates do not take advantage of parallel hardware efficiently making mini-batches generally more cost-effective in practice.

---

## 14. Summary

### 14.1 Key takeaways

- Stochastic Gradient Descent updates weights after every single training example.
- It offers extremely frequent fast updates at the cost of a noisier training path.
- It represents the opposite extreme from Batch Gradient Descent.

### 14.2 Important points to remember

- Always shuffle data before each epoch.
- Pure single-example updates are rarely used directly in practice.
- It inspired the mini-batch approach used in modern training.

### 14.3 Quick revision

Stochastic Gradient Descent updates weights after every single example. It trades stability for dramatically more frequent updates than Batch Gradient Descent and its single example gradient is correct on average. The next lesson covers the learning rate η which decides how big each of these noisy steps is.

