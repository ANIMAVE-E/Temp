# Focal Loss

*AI Engineer › Deep Learning Fundamentals › Loss Functions* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/focal-loss

The previous lesson covered Hinge Loss that focuses purely on margin not calibrated probability. Focal Loss addresses a different problem entirely: making sure training focuses on hard rare examples rather than being dominated by easy ones.

![Easy confident examples down weighted and hard misclassified examples emphasized in focal loss](../images/focal-loss/1785842963260-138294351.png)

*This is exactly what focal loss does: it focuses training attention on hard examples instead of easy ones.*

---

## 1. Introduction

### 1.1 What is it?

Focal Loss is a modified version of cross entropy that reduces the contribution of easy already well-classified examples letting training focus more on hard or rare examples instead.

### 1.2 Why does it exist?

When most training examples are easy standard cross entropy loss ends up dominated by those easy cases. Focal Loss exists specifically to rebalance this by down-weighting them.

### 1.3 Why should you learn it?

Focal Loss was introduced in 2017 by Facebook AI Research in the RetinaNet paper Focal Loss for Dense Object Detection. It let a simple one stage detector match the accuracy of slower two stage detectors. It is now a standard option for object detection and medical image segmentation and any classifier where easy negatives vastly outnumber the cases you care about.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A teacher grading a stack of easy mostly correct homework alongside a few genuinely difficult problems should spend more attention on the hard problems not the ones already clearly done well. Focal Loss directs a model's training attention this same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building an object detector where 99 percent of image regions are easy background and only a rare few contain the actual object of interest wants training to focus on those rare hard cases. Focal Loss is specifically designed for exactly this situation.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without Focal Loss a model trained on severely imbalanced data risks spending most of its learning capacity on easy already-solved examples at the expense of the rare hard cases that actually matter most.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Easy example | A training example the model already classifies confidently and correctly |
| Hard example | A training example the model still struggles to classify correctly |
| p_t | The probability the model gives to the true class of an example |
| Focusing parameter gamma | Controls how strongly easy examples are down weighted. gamma = 0 gives plain cross entropy |
| Balancing weight alpha | An optional per class weight on positives and negatives |

### 3.2 Fundamental principles

Let p_t be the probability the model gives to the true class. Cross entropy for one example is minus log p_t. Focal Loss multiplies it by a modulating factor

```text
FL(p_t) = - alpha_t * (1 - p_t)^gamma * log(p_t)
```

When an example is easy p_t is close to 1 so (1 minus p_t) to the power gamma is close to 0 and the loss nearly vanishes. When an example is hard p_t is small and the factor stays close to 1 so the loss is almost plain cross entropy. With gamma = 0 and no alpha Focal Loss is exactly cross entropy. The RetinaNet paper found gamma = 2 with alpha = 0.25 worked best for its detector.

![An easy example already confident and correct having its contribution shrunk sharply by focal loss and training attention shifting toward harder examples instead](../images/focal-loss/1785758806388-635886519.png)

*This automatic down-weighting of easy examples is the entire mechanism behind Focal Loss.*

### 3.3 Important components

- The base cross entropy term the same calculation covered in the previous lessons of this module.
- The focusing factor shrinking the penalty for confidently correct easy examples.
- The focusing parameter controlling exactly how aggressively easy examples get down-weighted.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Calculate the standard cross entropy loss for each example as usual.
> - Calculate how confident and correct the model already is on that example.
> - Multiply the cross entropy loss by a factor that shrinks for confidently correct examples.
> - Average these adjusted penalties into the final Focal Loss value.

### 4.2 Internal processing

Internally Focal Loss computes the ordinary per example cross entropy then computes p_t from the predicted probability and the label. It raises 1 minus p_t to the power gamma and multiplies. With gamma = 2 an example with p_t = 0.9 gets its loss cut by 100 times while an example with p_t = 0.5 is cut only 4 times. For numerical stability work from logits with binary_cross_entropy_with_logits and compute the probability with sigmoid only for the factor.

### 4.3 Data flow

Predicted probabilities and true labels flow into both the standard cross entropy calculation and the focusing factor calculation with the two combined into the final reweighted loss.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

When the vast majority of examples are easy negatives they would normally dominate the total loss under standard cross entropy. Focal Loss down-weights these easy examples rebalancing training toward what actually matters.

![The vast majority of examples being easy negatives easy examples normally dominating total loss and focal loss down-weighting them to rebalance training](../images/focal-loss/1785758807867-748338174.png)

*This rebalancing is exactly why Focal Loss has become so popular for severely imbalanced classification tasks.*

### 5.2 Component interaction

- Focal Loss directly builds on cross entropy covered in the earlier lessons of this module adding a reweighting factor.
- It is an alternative or a complement to class weights and resampling covered in the classical ML course. Class weights rescale whole classes while Focal Loss rescales individual examples by difficulty.
- KL Divergence covered next takes yet another angle by measuring the gap between two entire probability distributions.

### 5.3 Scalability considerations

Focal Loss adds only a small amount of extra computation on top of standard cross entropy remaining efficient even at large scale.

### 5.4 Where it fits in production

Focal Loss is used in one stage object detectors such as RetinaNet and EfficientDet and in dense prediction tasks like segmentation of small structures. It also appears in tabular fraud and defect models but there it must beat simpler class weighting on a validation set to earn its place.

---

## 6. Examples

### 6.1 Beginner example

Compare cross entropy and Focal Loss with gamma = 2 for examples of different difficulty.

```python
import numpy as np

gamma = 2.0
print("p_t    CE      focal   focal/CE")
for p_t in [0.99, 0.9, 0.5, 0.1]:
    ce = -np.log(p_t)
    focal = (1 - p_t) ** gamma * ce
    print(f"{p_t:<5}  {ce:.4f}  {focal:.4f}  {focal / ce:.4f}")

```

Output:

```text
p_t    CE      focal   focal/CE
0.99   0.0101  0.0000  0.0001
0.9    0.1054  0.0011  0.0100
0.5    0.6931  0.1733  0.2500
0.1    2.3026  1.8651  0.8100
```

The last column is the factor (1 minus p_t) squared. A confidently correct example at 0.99 keeps only one ten thousandth of its loss while a badly wrong example at 0.1 keeps 81 percent.

### 6.2 Intermediate example

Now see why this matters for imbalance. Take 1000 easy negatives with p_t = 0.95 and 10 hard positives with p_t = 0.3 and measure what share of the total loss comes from the hard ones.

```python
import numpy as np

gamma = 2.0
easy = np.full(1000, 0.95)
hard = np.full(10, 0.3)

for name, g in [("cross entropy", 0.0), ("focal gamma 2", gamma)]:
    easy_total = np.sum((1 - easy) ** g * -np.log(easy))
    hard_total = np.sum((1 - hard) ** g * -np.log(hard))
    share = hard_total / (easy_total + hard_total)
    print(f"{name:14s} easy total {easy_total:7.2f}  hard total {hard_total:5.2f}  hard share {share:.0%}")

```

Output:

```text
cross entropy  easy total   51.29  hard total 12.04  hard share 19%
focal gamma 2  easy total    0.13  hard total  5.90  hard share 98%
```

With cross entropy the 1000 easy examples still produce 81 percent of the total loss even though each one is tiny. Their sheer number drowns out the 10 hard examples. With Focal Loss the hard examples produce 98 percent of the loss so the gradient is mostly about them.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A one stage detector like RetinaNet scores about 100000 candidate boxes per image and almost all of them are plain background. With cross entropy those easy boxes dominated training. Focal Loss with gamma = 2 and alpha = 0.25 let RetinaNet train on all boxes without hard example sampling. The paper also normalises the total loss by the number of positive boxes rather than all boxes.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example. Only 45 of 2000 points are positive. The same network is trained for 300 steps with BCE then with Focal Loss and then with Focal Loss plus alpha = 0.25. We measure recall and precision on the rare class.

```python
import torch
import torch.nn as nn
import torch.nn.functional as F

def focal_loss(logits, targets, alpha=None, gamma=2.0):
    ce = F.binary_cross_entropy_with_logits(logits, targets, reduction="none")
    p = torch.sigmoid(logits)
    p_t = targets * p + (1 - targets) * (1 - p)
    loss = (1 - p_t) ** gamma * ce
    if alpha is not None:
        loss = (targets * alpha + (1 - targets) * (1 - alpha)) * loss
    return loss.mean()

torch.manual_seed(0)
X = torch.randn(2000, 2)
y = ((X[:, 0] > 1.6) & (X[:, 1] > 0.0)).float()
print(f"positives {int(y.sum())} of {len(y)}")

def train(loss_fn):
    torch.manual_seed(1)
    model = nn.Sequential(nn.Linear(2, 16), nn.ReLU(), nn.Linear(16, 1))
    optimizer = torch.optim.Adam(model.parameters(), lr=0.01)
    for epoch in range(300):
        optimizer.zero_grad()
        loss = loss_fn(model(X).squeeze(1), y)
        loss.backward()
        optimizer.step()
    with torch.no_grad():
        pred = (model(X).squeeze(1) > 0).float()
    recall = (pred * y).sum() / y.sum()
    precision = (pred * y).sum() / pred.sum().clamp(min=1)
    return recall.item(), precision.item()

runs = [
    ("BCE", F.binary_cross_entropy_with_logits),
    ("Focal", focal_loss),
    ("Focal a=0.25", lambda l, t: focal_loss(l, t, alpha=0.25)),
]
for name, fn in runs:
    r, p = train(fn)
    print(f"{name:12s} recall on rare class {r:.2f}  precision {p:.2f}")

```

Output:

```text
positives 45 of 2000
BCE          recall on rare class 0.71  precision 0.97
Focal        recall on rare class 0.87  precision 1.00
Focal a=0.25 recall on rare class 0.56  precision 1.00
```

### 7.2 Code explanation

- focal_loss works on raw logits. binary_cross_entropy_with_logits gives a stable per example cross entropy.
- p_t picks the probability of the true class for each example and (1 - p_t) ** gamma is the focusing factor.
- Within the same 300 steps Focal Loss finds 87 percent of the rare positives against 71 percent for BCE because easy negatives no longer dominate the gradient.
- Adding alpha = 0.25 made recall worse here. In RetinaNet alpha = 0.25 down weights positives to balance the strong effect of gamma on a detector. It is not a universal default so tune alpha and gamma together on validation data.

### 7.3 Best coding practices

- Start with gamma = 2 and compare alpha values including no alpha on a validation set.
- Compute the loss from logits and never from probabilities passed through a separate Sigmoid layer.
- Judge it by recall and precision or average precision on the rare class and not only by the loss value.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- torchvision provides torchvision.ops.sigmoid_focal_loss with alpha = 0.25 and gamma = 2 as defaults.
- Keras provides keras.losses.BinaryFocalCrossentropy and CategoricalFocalCrossentropy.
- Detection libraries such as Detectron2 and MMDetection use it in their RetinaNet configurations.

### 8.2 Frameworks

Most modern object detection frameworks include Focal Loss as a tested option. For other tasks a ten line custom function like the one in section 7.1 is enough.

### 8.3 Tools

Precision recall curves from scikit-learn and per class metrics in experiment trackers are the right tools to judge Focal Loss. Its loss values are much smaller than cross entropy so comparing raw loss numbers between the two is meaningless.

### 8.4 When to use each

Use Focal Loss specifically for severely imbalanced classification problems especially object detection where easy examples vastly outnumber hard rare ones.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Automatically shifts training focus toward hard rare examples.
- Particularly effective for severely imbalanced classification problems.

### 9.2 Drawbacks

- Adds gamma and often alpha as hyperparameters and the best values depend on the task.
- Loss values are not comparable with plain cross entropy which can confuse monitoring.
- On mislabelled data it can focus hard on noisy examples because they always look hard.

### 9.3 Trade-offs

Focal Loss effectively rebalances training toward hard examples. But it trades away the simplicity of standard cross entropy adding a tunable hyperparameter.

### 9.4 Common mistakes

- Using Focal Loss on a roughly balanced dataset where it provides little to no benefit over standard cross entropy.
- Choosing a gamma value without any empirical tuning or validation.

---

## 10. Best Practices

### 10.1 Industry standards

Reserve Focal Loss specifically for severely imbalanced classification problems where easy examples vastly outnumber hard ones.

### 10.2 Optimization techniques

Tune the gamma parameter empirically starting from commonly used default values like 2.0.

### 10.3 Performance recommendations

Combine Focal Loss with the imbalanced data handling techniques covered in the classical ML course for the most robust results.

---

## 11. Real Company Usage

### 11.1 Meta

Focal Loss was introduced by Facebook AI Research in the 2017 RetinaNet paper by Lin and colleagues. Meta's Detectron2 library ships RetinaNet trained with it.

### 11.2 Google

Google Brain's EfficientDet detectors published in 2020 are one stage detectors trained with Focal Loss for classification.

### 11.3 Open source libraries

torchvision and Keras both include built in focal loss functions. That availability reflects how widely it is used beyond detection.

### 11.4 Production architecture

Production object detection and severely imbalanced classification systems commonly use Focal Loss as their standard training objective.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train classifiers using standard cross entropy and Focal Loss on the same severely imbalanced dataset comparing their performance on the rare class.

### 12.2 Step-by-step implementation

1. Create a severely imbalanced binary classification dataset.
2. Train one model with standard binary cross entropy.
3. Train a second identical model with Focal Loss.
4. Compare recall on the rare minority class between the two models.

### 12.3 Production-ready approach

A production-ready approach uses Focal Loss specifically for severely imbalanced problems tuning gamma based on validation performance.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is applying Focal Loss to a roughly balanced dataset where it provides little benefit and adds unnecessary complexity.

### 13.2 Debugging techniques

If Focal Loss does not seem to improve results over standard cross entropy confirm the dataset is actually severely imbalanced enough to benefit.

### 13.3 Monitoring

Monitor performance specifically on the rare minority class when using Focal Loss since that is what it is designed to improve.

### 13.4 Logging

Log the chosen gamma value alongside training results for easier comparison and reproducibility.

### 13.5 Security

There are no special security concerns unique to Focal Loss beyond standard model handling practices.

### 13.6 Cost optimization

Focal Loss adds negligible extra computational cost compared to standard cross entropy.

---

## 14. Summary

### 14.1 Key takeaways

- Focal Loss down-weights easy confidently correct examples during training.
- It shifts training focus toward hard rare examples instead.
- It is especially effective for severely imbalanced classification problems.

### 14.2 Important points to remember

- Reserve it for severely imbalanced problems not roughly balanced ones.
- Tune the gamma focusing parameter empirically.
- Monitor performance specifically on the rare minority class.

### 14.3 Quick revision

Focal Loss reweights standard cross entropy to down-weight easy examples and focus training on hard rare ones making it especially valuable for severely imbalanced problems. The next lesson covers KL Divergence that measures the gap between two entire probability distributions.

