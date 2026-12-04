# Binary Cross Entropy

*AI Engineer › Deep Learning Fundamentals › Loss Functions* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/binary-cross-entropy

The loss functions covered so far in this module measure error for regression numeric predictions. Binary Cross Entropy shifts focus to classification measuring exactly how well a model's predicted probabilities match a true two-class label.

![A predicted probability compared to a true binary label penalizing wrong confident predictions](../images/binary-cross-entropy/1785842957143-428532177.png)

*This is exactly what binary cross entropy does: it heavily penalizes confident predictions that turn out to be wrong.*

---

## 1. Introduction

### 1.1 What is it?

Binary Cross Entropy measures how well a model's predicted probability matches the true label in a binary classification problem heavily penalizing confident but wrong predictions.

### 1.2 Why does it exist?

Regression loss functions like MSE are a poor fit for probability outputs. When a sigmoid output is confidently wrong its slope is almost flat so the MSE gradient almost vanishes. The model learns slowest exactly when it is most wrong. Binary Cross Entropy fixes this. Its gradient with respect to the logit is simply p minus y which stays large when the prediction is badly wrong.

### 1.3 Why should you learn it?

Binary Cross Entropy is the standard loss for binary classifiers such as spam detection and fraud detection and click prediction. It is also the loss for multi label problems where each label is its own yes or no question. Reward models used in RLHF are trained with a closely related form. You will use it constantly.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A weather forecaster who confidently predicts sunshine and it rains anyway should be judged more harshly than one who said there was only a slight chance of sunshine. Binary Cross Entropy applies this exact same confidence-aware judgment to a model's predictions.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team training a spam classifier wants their training process to specifically punish confidently wrong predictions more than uncertain ones. Binary Cross Entropy is designed exactly to create this kind of training pressure.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without Binary Cross Entropy training a binary classifier would lack a properly calibrated way to penalize overconfident wrong predictions during learning.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Predicted probability | The model's confidence between 0 and 1 that an example belongs to the positive class |
| True label | The actual correct class either 0 or 1 |
| Logarithmic penalty | A penalty that grows extremely large for confident wrong predictions |

### 3.2 Fundamental principles

For one example with true label y (0 or 1) and predicted probability p for class 1 the loss is

```text
BCE = -[ y * log(p) + (1 - y) * log(1 - p) ]
```

Only one of the two terms is active for each example. If y = 1 the loss is minus log p. If y = 0 the loss is minus log of 1 minus p. In both cases it is the negative log of the probability the model gave to the correct class. The final loss is the average over all examples.

![Confident and correct getting a very small penalty unsure but correct getting a moderate penalty confident but wrong getting a huge penalty and the loss averaging these penalties across all predictions](../images/binary-cross-entropy/1785758450493-997451314.png)

*This escalating penalty for confident wrong answers is the entire principle behind Binary Cross Entropy.*

| Probability given to the correct class | Loss (natural log) |
|---|---|
| 0.99 | 0.010 |
| 0.9 | 0.105 |
| 0.5 | 0.693 |
| 0.1 | 2.303 |
| 0.01 | 4.605 |

A model that always says 0.5 scores 0.693 which is log 2. Treat that as the baseline. A trained classifier on a balanced dataset should be well below it.

### 3.3 Important components

- The predicted probability the model's confidence in the positive class.
- The true label the actual correct binary outcome.
- The logarithmic penalty formula punishing confident wrong predictions severely.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Get the model's predicted probability for each example.
> - Compare this probability against the true binary label.
> - Apply the logarithmic penalty formula based on this comparison.
> - Average all these penalties into the final Binary Cross Entropy loss.

### 4.2 Internal processing

Internally Binary Cross Entropy takes the negative logarithm of the probability assigned to the true class and averages it across every example.

In practice the model outputs a raw score called a logit and the sigmoid turns it into p. Computing sigmoid first and then log can lose precision when p gets very close to 0 or 1. nn.BCEWithLogitsLoss takes the logit directly and uses the log sum exp trick to compute the same value stably. PyTorch's plain nn.BCELoss guards itself by clamping the log to at least minus 100 but that silently caps the loss and its gradient.

### 4.3 Data flow

Predicted probabilities and true labels flow through the logarithmic penalty formula producing a single averaged loss value used to guide training.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A sigmoid output layer produces a probability and binary cross entropy scores that probability against the true label. This pairing of sigmoid and binary cross entropy is the standard setup for binary classification.

![A sigmoid output layer producing a probability binary cross entropy scoring that probability and this pairing being the standard for binary classification](../images/binary-cross-entropy/1785758451909-824158392.png)

*This sigmoid-plus-binary-cross-entropy pairing is one of the most fundamental widely used combinations in all of deep learning.*

### 5.2 Component interaction

- Binary Cross Entropy is the same quantity as log loss covered in the classical ML course. Logistic regression is just a single linear layer trained with it.
- It is standardly paired with the sigmoid activation function covered earlier in Module 3. Together their gradient with respect to the logit is simply p minus y.
- For multi label problems you put one sigmoid per label and apply Binary Cross Entropy to each label independently.
- Categorical cross entropy covered next extends the same idea to one choice among many classes.

### 5.3 Scalability considerations

Binary Cross Entropy is computationally cheap scaling easily to very large datasets and batch sizes.

### 5.4 Where it fits in production

Binary Cross Entropy is the default training loss for production binary classifiers and multi label taggers. It is also the core of click through rate models in ads and recommendations where the predicted probability itself is used for ranking and pricing so good calibration matters.

---

## 6. Examples

### 6.1 Beginner example

Compute Binary Cross Entropy by hand for four predictions and confirm it matches PyTorch.

```python
import numpy as np
import torch
import torch.nn as nn

y_true = np.array([1, 0, 1, 0])
p_pred = np.array([0.9, 0.2, 0.6, 0.4])

per_example = -(y_true * np.log(p_pred) + (1 - y_true) * np.log(1 - p_pred))
print("Per example loss:", per_example.round(4))
print("BCE by hand:", round(per_example.mean(), 4))

bce = nn.BCELoss()(torch.tensor(p_pred), torch.tensor(y_true, dtype=torch.float64))
print("PyTorch BCELoss:", round(bce.item(), 4))

```

Output:

```text
Per example loss: [0.1054 0.2231 0.5108 0.5108]
BCE by hand: 0.3375
PyTorch BCELoss: 0.3375
```

The first example is confident and correct so it costs only 0.105. The last two are only mildly right or wrong and each cost 0.511.

### 6.2 Intermediate example

Take an example whose true label is 1 and move the predicted probability from confidently right to confidently wrong. Compare the loss and the gradient with respect to the logit for Binary Cross Entropy and for MSE on the sigmoid output.

```python
import torch
import torch.nn.functional as F

y = torch.tensor(1.0)
for p in [0.9, 0.5, 0.1, 0.01]:
    logit = torch.logit(torch.tensor(p)).requires_grad_()

    bce = F.binary_cross_entropy(torch.sigmoid(logit), y)
    bce_grad, = torch.autograd.grad(bce, logit)

    mse = (torch.sigmoid(logit) - y) ** 2
    mse_grad, = torch.autograd.grad(mse, logit)

    print(f"p={p:<5} BCE={bce.item():.3f} grad={bce_grad.item():+.3f}   MSE={mse.item():.3f} grad={mse_grad.item():+.3f}")

```

Output:

```text
p=0.9   BCE=0.105 grad=-0.100   MSE=0.010 grad=-0.018
p=0.5   BCE=0.693 grad=-0.500   MSE=0.250 grad=-0.250
p=0.1   BCE=2.303 grad=-0.900   MSE=0.810 grad=-0.162
p=0.01  BCE=4.605 grad=-0.990   MSE=0.980 grad=-0.020
```

As the prediction becomes confidently wrong the BCE loss climbs to 4.6 and its gradient grows to almost minus 1. The MSE gradient does the opposite. It falls to minus 0.02 at p = 0.01 because the sigmoid is flat there. This is the main reason classifiers are trained with cross entropy and not MSE.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Ad click prediction is a classic binary problem. Facebook's 2014 paper on predicting ad clicks evaluated its models with normalised entropy which is the average log loss divided by the entropy of the background click rate. Google's Wide and Deep model for app recommendations in Google Play was trained with logistic loss which is Binary Cross Entropy.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example. The labels come from a hidden linear rule so there is a real pattern to learn. The model outputs logits and is trained with nn.BCEWithLogitsLoss.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
X = torch.randn(400, 5)
true_w = torch.tensor([1.5, -2.0, 0.5, 0.0, 1.0])
y = (X @ true_w + 0.3 * torch.randn(400) > 0).float().unsqueeze(1)

X_train, y_train = X[:300], y[:300]
X_test, y_test = X[300:], y[300:]

model = nn.Sequential(nn.Linear(5, 16), nn.ReLU(), nn.Linear(16, 1))
optimizer = torch.optim.Adam(model.parameters(), lr=0.01)
loss_fn = nn.BCEWithLogitsLoss()

for epoch in range(200):
    optimizer.zero_grad()
    logits = model(X_train)
    loss = loss_fn(logits, y_train)
    loss.backward()
    optimizer.step()
    if epoch % 50 == 0:
        print(f"epoch {epoch:3d}  train BCE {loss.item():.4f}")

with torch.no_grad():
    probs = torch.sigmoid(model(X_test))
    test_loss = loss_fn(model(X_test), y_test).item()
    accuracy = ((probs > 0.5).float() == y_test).float().mean().item()
print(f"test BCE {test_loss:.4f}  test accuracy {accuracy:.2f}")

```

Output:

```text
epoch   0  train BCE 0.6777
epoch  50  train BCE 0.1279
epoch 100  train BCE 0.0593
epoch 150  train BCE 0.0465
test BCE 0.0440  test accuracy 0.98
```

### 7.2 Code explanation

- The last layer has no sigmoid. It outputs a raw logit for each example.
- nn.BCEWithLogitsLoss applies the sigmoid and the log together in one numerically stable step.
- At epoch 0 the loss is about 0.68 which is close to the log 2 baseline of a model that guesses 0.5.
- torch.sigmoid is applied only at prediction time to turn logits into probabilities. A threshold of 0.5 then gives the class.
- Labels are float tensors of 0 and 1 with the same shape as the logits.

### 7.3 Best coding practices

- Use nn.BCEWithLogitsLoss on raw logits instead of a Sigmoid layer followed by nn.BCELoss.
- Make labels float with the same shape as the model output.
- For imbalanced data use the pos_weight argument of BCEWithLogitsLoss to give the rare class more weight.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch has nn.BCELoss for probabilities and nn.BCEWithLogitsLoss for logits.
- Keras has keras.losses.BinaryCrossentropy with a from_logits option.
- scikit-learn has sklearn.metrics.log_loss which computes the same quantity for evaluation.

### 8.2 Frameworks

Every major deep learning framework includes Binary Cross Entropy as one of its most standard widely used loss functions.

### 8.3 Tools

Training monitoring dashboards commonly plot Binary Cross Entropy loss curves as a primary indicator of classifier training progress.

### 8.4 When to use each

Use Binary Cross Entropy for any binary classification problem and its combined numerically stable variant whenever available in your framework.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Properly rewards well-calibrated confidence in binary classification predictions.
- The standard well-understood choice for training binary classifiers.

### 9.2 Drawbacks

- Can be numerically unstable if implemented naively as sigmoid followed by log.
- On heavily imbalanced data the many easy negatives dominate the average. Class weights or focal loss covered later in this module help.
- Handles one yes or no decision per output. For one choice among many classes use categorical cross entropy.

### 9.3 Trade-offs

Binary Cross Entropy rewards well calibrated confidence and gives strong gradients when the model is wrong. But it treats every example equally so rare positives can be drowned out unless you add class weights or switch to focal loss.

### 9.4 Common mistakes

- Putting a Sigmoid layer before nn.BCEWithLogitsLoss which applies sigmoid twice and quietly hurts training.
- Using Binary Cross Entropy with one output for a problem where exactly one of many classes is correct. Use categorical cross entropy there.
- Passing integer labels or labels with a different shape than the output.

---

## 10. Best Practices

### 10.1 Industry standards

Use Binary Cross Entropy as the standard loss for any binary classification network.

### 10.2 Optimization techniques

Use a combined sigmoid-and-loss implementation like BCEWithLogitsLoss for better numerical stability.

### 10.3 Performance recommendations

Monitor Binary Cross Entropy loss alongside accuracy during training for a fuller picture of classifier performance.

---

## 11. Real Company Usage

### 11.1 Google

The Wide and Deep paper from Google (2016) trained an app recommendation model for Google Play with logistic loss. Google's SigLIP model (2023) replaced the softmax contrastive loss of CLIP with a sigmoid loss that treats every image and text pair as its own binary classification.

### 11.2 Meta

Facebook's 2014 paper Practical Lessons from Predicting Clicks on Ads at Facebook used normalised entropy as its main metric. That is the average Binary Cross Entropy divided by the entropy of the average click rate.

### 11.3 OpenAI

The InstructGPT paper trained its reward model on pairs of responses with the loss minus log sigmoid of the score difference. That is Binary Cross Entropy where the label says which response humans preferred.

### 11.4 Production architecture

Binary Cross Entropy is the default standard training loss across the vast majority of production binary classification neural networks.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a binary classifier trained with Binary Cross Entropy and observe how the loss changes as predictions become more or less confident and correct.

### 12.2 Step-by-step implementation

1. Build a simple binary classification network with a sigmoid output.
2. Train it using Binary Cross Entropy loss.
3. Manually calculate the loss for a few example predictions at different confidence levels.
4. Discuss how the loss value changes with confidence and correctness.

### 12.3 Production-ready approach

A production-ready approach uses the numerically stable combined sigmoid-and-loss function for training any binary classification network.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is numerical instability from applying sigmoid and BCELoss separately instead of using a combined stable implementation.

### 13.2 Debugging techniques

If Binary Cross Entropy produces NaN values during training switch to a combined sigmoid-and-loss implementation for better stability.

### 13.3 Monitoring

Monitor Binary Cross Entropy loss alongside accuracy throughout training for a complete view of classifier progress.

### 13.4 Logging

Log loss values at regular intervals during training to track convergence and catch instability early.

### 13.5 Security

There are no special security concerns unique to Binary Cross Entropy beyond standard model handling practices.

### 13.6 Cost optimization

Binary Cross Entropy is computationally cheap adding negligible cost to training.

---

## 14. Summary

### 14.1 Key takeaways

- Binary Cross Entropy measures how well predicted probabilities match true binary labels.
- It heavily penalizes confident but wrong predictions.
- It is standardly paired with a sigmoid output layer.

### 14.2 Important points to remember

- Use nn.BCEWithLogitsLoss on raw logits for numerical stability.
- Use it for binary and multi label problems. Use categorical cross entropy when exactly one of many classes is correct.
- A loss of 0.693 means the model is no better than guessing 0.5.

### 14.3 Quick revision

Binary Cross Entropy scores how well predicted probabilities match true binary labels heavily penalizing confident wrong answers and pairs standardly with sigmoid output layers. The next lesson covers categorical cross entropy extending this exact same idea to problems with many classes at once.

