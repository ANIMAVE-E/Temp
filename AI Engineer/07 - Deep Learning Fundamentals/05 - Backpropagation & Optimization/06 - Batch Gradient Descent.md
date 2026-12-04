# Batch Gradient Descent

*AI Engineer › Deep Learning Fundamentals › Backpropagation & Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/batch-gradient-descent

The previous lesson covered the general idea of Gradient Descent stepping downhill on the loss surface. Batch Gradient Descent is the specific version that looks at the entire dataset before taking each step.

![The entire dataset used to compute one gradient per step giving stable but slow updates](../images/batch-gradient-descent/1785843032287-370626908.png)

*This is exactly what batch gradient descent does: it uses the whole dataset for every single update.*

---

## 1. Introduction

### 1.1 What is it?

Batch Gradient Descent (also called full batch gradient descent) calculates the gradient of the loss over the entire training dataset and then makes one weight update. The update rule is w ← w − η × ∇L(w) where η is the learning rate and L(w) is the average loss over all N training examples. One update therefore costs one full pass over the data which is one epoch.

Be careful with the word batch. In everyday PyTorch code batch size usually means a small chunk such as 32 or 256 examples. Batch Gradient Descent means the batch is the whole dataset.

### 1.2 Why does it exist?

Using every example gives the exact gradient of the training loss rather than a noisy estimate. Each step therefore moves in the true steepest downhill direction for the current weights. For convex problems like linear or logistic regression with a suitable learning rate this converges smoothly to the global minimum.

### 1.3 Why should you learn it?

Batch Gradient Descent is the clean baseline for every optimiser in this module. Once you see its smooth but expensive updates the reasons for Stochastic Gradient Descent and Mini-Batch Gradient Descent and Momentum become obvious. Full batch methods are also still the right tool for small classical models.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A company that surveys every single customer before making any business decision gets an extremely accurate stable picture but the process takes a very long time to complete before any action can be taken. Batch Gradient Descent works this same careful thorough but slow way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants the most stable accurate possible gradient estimate at every single training step and is willing to accept slower progress in exchange for that stability. Batch Gradient Descent is exactly designed for this trade-off.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Batch Gradient Descent is the reference point. Every faster method in this module is judged by how closely its noisy gradient matches this exact full dataset gradient and by how many more updates it gets per epoch.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Full batch | Using every single training example in one gradient calculation |
| Epoch | One complete pass through the entire training dataset |
| Gradient averaging | Combining the gradient contribution from every example into one overall value |

### 3.2 Fundamental principles

For a loss averaged over N examples the gradient is ∇L = (1/N) × Σ ∇Lᵢ. Batch Gradient Descent computes all N terms then takes one step. For linear regression with MSE this is ∇L = (2/N) × Xᵀ(Xw − y).

![Looking at every single training example averaging their gradients together and taking one single very stable step](../images/batch-gradient-descent/1785759651468-981338297.png)

*This full-dataset averaging is the entire defining characteristic of Batch Gradient Descent.*

### 3.3 Important components

- The full training dataset used entirely for every single gradient calculation.
- Gradient averaging combining every example's contribution into one overall estimate.
- The single weight update applied only once per complete pass through the data.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Run a forward pass on the entire training dataset.
> - Calculate the gradient contribution from every single example.
> - Average all these gradients together into one overall gradient.
> - Update every weight once using this single averaged gradient.

> 💡 **Worked example**
> 
> Fit y ≈ w × x to two points (1, 2) and (2, 4) starting from w = 0 with η = 0.1.- Predictions are 0 and 0 so the errors are −2 and −4.
> - Per example gradients of (wx − y)² are 2 × (−2) × 1 = −4 and 2 × (−4) × 2 = −16.
> - The average gradient is (−4 − 16) / 2 = −10.
> - Update: w = 0 − 0.1 × (−10) = 1. One more step gives w = 1.5 and then 1.75 so w moves smoothly towards the true value 2.

### 4.2 Internal processing

Batch Gradient Descent does not require the whole dataset to fit in memory at once. You can run the data through in chunks and add up the gradients before taking a single step. This is gradient accumulation and it gives exactly the same full batch gradient (section 6.3). What it cannot avoid is touching every example before each update.

### 4.3 Data flow

Every example flows through the forward and backward pass and the gradients are summed into .grad. Only after the last example does the optimiser apply one update. The next epoch starts again with the updated weights.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Batch Gradient Descent produces a smooth loss curve that falls on every step when the learning rate is small enough. But with a million examples you get only one update per million gradient computations. Stochastic and mini-batch methods get thousands of updates for the same work.

![Very stable smooth progress toward the minimum but only one update per full pass through the data and this being extremely slow for large datasets](../images/batch-gradient-descent/1785759653093-24751768.png)

*This trade-off between stability and speed is exactly why alternative approaches became necessary for large-scale training.*

### 5.2 Component interaction

- Batch Gradient Descent applies the general Gradient Descent idea using the exact gradient over all the data.
- Stochastic Gradient Descent sits at the opposite extreme with one example per update.
- Mini-Batch Gradient Descent which comes after that uses small chunks and is what nearly all deep learning uses.
- Momentum later in this module can be added to any of these to speed up progress along consistent directions.

### 5.3 Scalability considerations

Cost per update grows linearly with the dataset size N. Doubling the data doubles the time per step without giving more steps. For deep networks with millions of examples this is far too slow and the extra precision of the exact gradient is mostly wasted.

### 5.4 Where it fits in production

Full batch training is used for small tabular models and classical statistics. Libraries often pair it with smarter full batch optimisers such as L-BFGS which use curvature information. It is rarely used to train deep networks.

---

## 6. Examples

### 6.1 Beginner example

Batch Gradient Descent on a linear regression in NumPy reaches the same answer as the exact least squares formula.

```python
import numpy as np

rng = np.random.default_rng(42)
X = np.c_[np.ones(100), rng.uniform(0, 10, 100)]
y = 4 + 3 * X[:, 1] + rng.normal(0, 1, 100)

w = np.zeros(2)
lr = 0.02
for step in range(2000):
    grad = 2 / len(X) * X.T @ (X @ w - y)
    w -= lr * grad

closed_form = np.linalg.lstsq(X, y, rcond=None)[0]
print("batch GD weights:   ", np.round(w, 3))
print("least squares answer:", np.round(closed_form, 3))
```

Output:

```text
batch GD weights:    [3.949 3.008]
least squares answer: [3.949 3.008]
```

The data was generated with intercept 4 and slope 3 plus noise. Both methods recover the same best fit values.

### 6.2 Intermediate example

The learning rate decides whether full batch descent converges at all. Too small is slow and too large diverges.

```python
import numpy as np

rng = np.random.default_rng(42)
X = np.c_[np.ones(100), rng.uniform(0, 10, 100)]
y = 4 + 3 * X[:, 1] + rng.normal(0, 1, 100)

for lr in (0.001, 0.02, 0.06):
    w = np.zeros(2)
    for step in range(200):
        w -= lr * 2 / len(X) * X.T @ (X @ w - y)
    loss = np.mean((X @ w - y) ** 2)
    print(f"lr={lr:<6} loss after 200 steps: {loss:.4g}")
```

Output:

```text
lr=0.001  loss after 200 steps: 3.233
lr=0.02   loss after 200 steps: 1.024
lr=0.06   loss after 200 steps: 9.425e+182
```

Because the gradient is exact there is no noise to blame. Divergence at η = 0.06 is purely a step size problem since the steps overshoot the bottom of the bowl and grow each time.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Full batch optimisation is standard for small classical models. scikit-learn's LogisticRegression uses the L-BFGS solver by default which computes the gradient over the full training set at every iteration. When data is too big for one pass in memory gradient accumulation gives the same full batch gradient in chunks.

```python
from sklearn.datasets import load_breast_cancer
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import train_test_split
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

X, y = load_breast_cancer(return_X_y=True)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.25, random_state=0)

clf = make_pipeline(StandardScaler(), LogisticRegression(solver="lbfgs", max_iter=1000))
clf.fit(X_train, y_train)

print("training rows used per step:", len(X_train))
print("iterations:", clf[-1].n_iter_[0])
print("test accuracy:", round(clf.score(X_test, y_test), 3))
```

Output:

```text
training rows used per step: 426
iterations: 18
test accuracy: 0.958
```

Gradient accumulation in PyTorch gives the exact full batch gradient without loading everything at once:

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
X, y = torch.randn(10_000, 8), torch.randn(10_000, 1)
model = nn.Linear(8, 1)
loss_fn = nn.MSELoss(reduction="sum")

model.zero_grad()
(loss_fn(model(X), y) / len(X)).backward()
full = model.weight.grad.clone()

model.zero_grad()
for chunk_X, chunk_y in zip(X.split(1_000), y.split(1_000)):
    (loss_fn(model(chunk_X), chunk_y) / len(X)).backward()
accumulated = model.weight.grad.clone()

print("chunks used:", len(X.split(1_000)))
print("same gradient as one full pass:", torch.allclose(full, accumulated, atol=1e-6))
```

Output:

```text
chunks used: 10
same gradient as one full pass: True
```

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of Batch Gradient Descent in PyTorch on data generated from known weights so you can see the model recover them.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
X = torch.rand(200, 4)
true_w = torch.tensor([[2.0], [-1.0], [0.5], [3.0]])
y = X @ true_w + 1.0 + 0.1 * torch.randn(200, 1)

model = nn.Linear(4, 1)
optimizer = torch.optim.SGD(model.parameters(), lr=0.2)
loss_fn = nn.MSELoss()

for epoch in range(1, 501):
    optimizer.zero_grad()
    predictions = model(X)         # entire dataset used at once
    loss = loss_fn(predictions, y)
    loss.backward()
    optimizer.step()               # one update per full epoch
    if epoch in (1, 10, 100, 500):
        print(f"epoch {epoch:3d} loss {loss.item():.4f}")

print("learned weights:", [round(v, 2) for v in model.weight.flatten().tolist()])
```

Output:

```text
epoch   1 loss 8.8846
epoch  10 loss 0.3971
epoch 100 loss 0.0130
epoch 500 loss 0.0110
learned weights: [2.01, -1.01, 0.49, 3.02]
```

### 7.2 Code explanation

- The full X and y go through the model in one forward pass per epoch so each update uses all 200 examples.
- Only one optimizer.step() happens per epoch which is exactly the definition of Batch Gradient Descent.
- torch.optim.SGD does not imply stochastic here. It only applies w − lr × grad and the data you feed decides which variant you get.
- The final loss of about 0.011 is close to the noise level 0.1² = 0.01 so the model has found the true weights.

### 7.3 Best coding practices

- Use full batch training only for small datasets that fit comfortably in memory or use accumulation.
- Scale features first because unscaled features make the loss surface stretched and force a tiny learning rate.
- For convex problems prefer L-BFGS or a closed form solution when one exists.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch and TensorFlow implement it when you pass the whole dataset (or accumulate gradients over all of it) before each step.
- torch.optim.LBFGS is a full batch quasi Newton optimiser that takes a closure re-evaluating the loss.
- scikit-learn's LogisticRegression (lbfgs solver) and SciPy's scipy.optimize.minimize work on the full dataset at every iteration.

### 8.2 Frameworks

Deep learning data loaders default to small batches. To get full batch behaviour set the batch size to the dataset size or accumulate gradients over every batch before calling optimizer.step().

### 8.3 Tools

Plot the loss per update. A full batch curve should fall smoothly. Any zigzag or rise points to a learning rate that is too large.

### 8.4 When to use each

Use full batch methods for small convex problems like linear and logistic regression. Use mini-batch methods for neural networks and any large dataset.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Produces smooth progress where every step lowers the training loss when the learning rate is small enough.
- Uses the exact gradient so results are deterministic and easy to reason about.
- Works well with line search and quasi Newton methods like L-BFGS.

### 9.2 Drawbacks

- Very slow for large datasets since only one update happens per full pass.
- Needs the whole dataset (or accumulation over all of it) for every step.
- The lack of gradient noise can make it settle into sharp minima in non convex networks and research suggests these can generalise worse.

### 9.3 Trade-offs

Batch Gradient Descent gives exact gradients and smooth curves. It gives up update frequency which makes it impractical for large datasets and deep networks.

### 9.4 Common mistakes

- Using full batch training on a large dataset so each update takes far too long.
- Assuming exact gradients always give a better final model than noisy mini-batch ones.
- Forgetting to scale features so a learning rate that works for one weight makes another diverge.

---

## 10. Best Practices

### 10.1 Industry standards

Reserve Batch Gradient Descent for small datasets where its stability genuinely matters and slow updates are not a practical concern.

### 10.2 Optimization techniques

For large data switch to Mini-Batch Gradient Descent. For small convex problems try L-BFGS which usually needs far fewer full passes than plain gradient descent.

### 10.3 Performance recommendations

Estimate the time per epoch before committing. If one epoch takes minutes then full batch training needs that time for every single update.

---

## 11. Real Company Usage

### 11.1 scikit-learn

scikit-learn's LogisticRegression uses the full batch L-BFGS solver by default as shown in section 6.3.

### 11.2 SciPy

SciPy's scipy.optimize.minimize offers full batch methods such as BFGS and L-BFGS-B and is used across scientific computing to fit models to complete datasets.

### 11.3 PyTorch LBFGS

PyTorch ships torch.optim.LBFGS for full batch problems such as small regressions and neural style transfer.

### 11.4 Large batch research

Keskar et al (2017) in On Large-Batch Training for Deep Learning reported that very large batches tend to reach sharp minima that generalise worse. This is one reason deep learning moved away from full batch training.

### 11.5 Meta large minibatch training

Goyal et al at Facebook (2017) trained ResNet-50 on ImageNet in one hour with mini-batches of 8192 using a linear learning rate scaling rule. Even this very large batch was a tiny fraction of the 1.28 million images.

### 11.6 Statistics software

Classical statistics packages such as statsmodels fit generalised linear models with full data iterative methods because the data is small and exact answers matter.

### 11.7 Production architecture

Production deep learning uses mini-batches. Full batch methods remain in classical machine learning pipelines for small tabular models.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a model using Batch Gradient Descent and measure how training time changes as the dataset size grows.

### 12.2 Step-by-step implementation

1. Generate a linear regression dataset with known weights.
2. Train it with full batch gradient descent in NumPy and compare with np.linalg.lstsq.
3. Try three learning rates and plot the loss curves.
4. Grow the dataset from 1,000 to 1,000,000 rows and record the time per update.
5. Train the same data with mini-batches of 64 and compare loss after the same total compute.

### 12.3 Production-ready approach

A production-ready approach uses mini-batch gradient descent instead of full Batch Gradient Descent for anything beyond small-scale training.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is a learning rate that makes the loss explode as in section 6.2. Because the gradient is exact this is always a step size or feature scaling problem and not noise.

### 13.2 Debugging techniques

If the loss rises from the first step reduce the learning rate or scale the features. If it falls but very slowly check whether a closed form solution or L-BFGS fits the problem better.

### 13.3 Monitoring

Monitor loss per update and time per update together. In full batch training the loss should fall on every step.

### 13.4 Logging

Log time per epoch alongside loss values to track both training speed and progress.

### 13.5 Security

Training on the full dataset each step means every record passes through the training job each epoch. Apply the same access control and privacy rules to the training pipeline as to the raw data.

### 13.6 Cost optimization

Avoid Batch Gradient Descent for large datasets since its slow update frequency directly increases total training time and cost.

---

## 14. Summary

### 14.1 Key takeaways

- Batch Gradient Descent uses the entire dataset for every single weight update.
- It produces very stable accurate gradient estimates.
- It becomes impractically slow for large datasets.

### 14.2 Important points to remember

- Reserve it for small datasets where stability matters most.
- It represents one extreme on the batch-size spectrum.
- Most production training uses mini-batch approaches instead.

### 14.3 Quick revision

Batch Gradient Descent uses the entire training dataset for every update which gives the exact gradient and smooth progress but very slow training on large datasets. The next lesson covers Stochastic Gradient Descent which takes the opposite extreme with one fast noisy step per example.

