# L2 Regularization

*AI Engineer › Deep Learning Fundamentals › Regularization Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/l2-regularization

The previous lesson covered L1 regularization that pushes many weights to exactly zero. L2 regularization applies a related penalty that shrinks all weights smoothly toward zero instead without necessarily reaching zero exactly.

![Model weights penalized proportional to their squared values encouraging small but nonzero weights](../images/l2-regularization/1785843142697-186905038.png)

*This is exactly what L2 regularization does: it keeps weights small without necessarily zeroing them out.*

---

## 1. Introduction

### 1.1 What is it?

L2 regularization adds a penalty to the loss function based on the sum of the squared values of a model's weights discouraging large weights without necessarily forcing them to exactly zero.

### 1.2 Why does it exist?

L2 regularization exists to reduce overfitting by discouraging any single weight from growing too large spreading influence more evenly across features instead.

### 1.3 Why should you learn it?

L2 regularization is one of the most widely used regularization techniques in deep learning closely related to the weight decay technique covered later in this module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A team that spreads responsibility evenly across its members tends to be more resilient than one that relies heavily on a single person. L2 regularization encourages a model to spread importance more evenly across its weights rather than relying too heavily on just a few.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team notices their model has a few extremely large weights that make it overly sensitive to specific input values. L2 regularization directly discourages this kind of extreme weight growth.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without L2 regularization a model can develop very large weights that fit training data closely but generalize poorly to new data.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| L2 regularization | A penalty based on the sum of squared weight values |
| Weight shrinkage | The effect of the penalty gradually reducing weight magnitudes |
| Ridge regression | A classic linear model that uses L2 regularization by name |

### 3.2 Fundamental principles

L2 regularization adds the sum of squared weight values scaled by a strength value to the normal loss function. Larger weights contribute disproportionately more to this penalty since squaring amplifies bigger values more.

As a formula: total loss = data loss + λ × (w1² + w2² + ... + wn²). For weights 3 and 0.5 with λ = 0.1 the penalty is 0.1 × (9 + 0.25) = 0.925. The weight 3 contributes 36 times more than the weight 0.5 even though it is only 6 times bigger. Some books write the penalty as (λ/2) × sum of w² so that the gradient becomes a clean λw. Both are the same idea with λ rescaled.

![Normal loss measuring prediction error an L2 penalty summing squared weight values and both combining into an L2 regularized loss](../images/l2-regularization/1785762596831-638087552.png)

*This penalty structure is what discourages any single weight from growing too large.*

### 3.3 Important components

- The squared value penalty summed across all of a model's weights.
- The regularization strength a hyperparameter controlling how much the penalty matters.
- Weight shrinkage the smooth reduction in weight magnitude this penalty produces.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Calculate the normal prediction loss as usual.
> - Calculate the L2 penalty as the sum of squared values of all weights.
> - Add the scaled penalty to the normal loss to get the total regularized loss.
> - Run backpropagation and the optimizer on this total loss that shrinks weights smoothly over training.

### 4.2 Internal processing

The gradient of λw² is 2λw. So the pull toward zero is proportional to the weight itself. A weight of 5 is pulled 100 times harder than a weight of 0.05. Big weights shrink fast and small weights barely move which is why L2 rarely produces exact zeros.

With plain gradient descent the update becomes w ← w − lr × (gradient of data loss + 2λw) = (1 − 2 × lr × λ) × w − lr × gradient of data loss. Every step first multiplies each weight by a number slightly below 1. That shrink factor is where the name weight decay comes from and the weight decay lesson later in this module builds on it.

### 4.3 Data flow

Weights flow into both the prediction calculation and the L2 penalty calculation. Gradients from both then combine during backpropagation covered earlier in this course.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The L1 penalty pushes many weights to exactly zero while the L2 penalty shrinks all weights smoothly toward zero. This is the key behavioral difference between the two techniques.

![The L1 penalty pushing many weights to exactly zero the L2 penalty shrinking all weights smoothly toward zero and both representing different shrinkage behavior](../images/l2-regularization/1785762598244-985856561.png)

*This difference in shrinkage behavior is why L1 and L2 regularization suit different situations.*

### 5.2 Component interaction

- L2 regularization contrasts directly with L1 regularization covered in the previous lesson.
- Elastic net from the Regression Algorithms lessons of Machine Learning Fundamentals combines the L1 and L2 penalties into a single term.
- Dropout covered next takes a different route to the same goal by randomly switching off neurons instead of penalising weights.
- Weight decay covered later in this module is the same as L2 for plain SGD but behaves differently with adaptive optimizers like Adam.

### 5.3 Scalability considerations

L2 regularization adds negligible computational cost since the penalty and its gradient are simple to calculate even for very large models.

### 5.4 Where it fits in production

L2 regularization is one of the most commonly used regularization techniques in production deep learning systems often applied by default.

---

## 6. Examples

### 6.1 Beginner example

The same overfitting setup as the L1 lesson: 60 features and 60 training rows where only three features matter. Ridge is the scikit-learn name for linear regression with an L2 penalty.

```python
import numpy as np
from sklearn.linear_model import LinearRegression, Ridge
from sklearn.model_selection import train_test_split

rng = np.random.default_rng(1)
X = rng.normal(size=(120, 60))
y = 4 * X[:, 0] - 3 * X[:, 1] + 2 * X[:, 2] + rng.normal(scale=1.0, size=120)
X_train, X_val, y_train, y_val = train_test_split(X, y, test_size=0.5, random_state=0)

models = [("No penalty", LinearRegression())] + [(f"Ridge alpha={a}", Ridge(alpha=a)) for a in [1, 10, 100]]
for name, m in models:
    m.fit(X_train, y_train)
    w = m.coef_
    print(f"{name:<16} val R2: {m.score(X_val, y_val):7.3f}  mean |w|: {np.abs(w).mean():.3f}  zeros: {int((w == 0).sum())}")
```

```text
No penalty       val R2: -13.928  mean |w|: 1.938  zeros: 0
Ridge alpha=1    val R2:   0.523  mean |w|: 0.389  zeros: 0
Ridge alpha=10   val R2:   0.590  mean |w|: 0.278  zeros: 0
Ridge alpha=100  val R2:   0.327  mean |w|: 0.135  zeros: 0
```

Every Ridge model beats the unregularized one by a huge margin and the average weight size drops as alpha grows. No weight becomes exactly zero. On this data Lasso from the previous lesson did better (0.92) because only three features truly matter. When many features each carry a little signal L2 usually wins instead.

### 6.2 Intermediate example

Where L2 shines is correlated features. Here a flat's area appears twice: once in square feet and once as an almost identical noisy copy. The true effect is 2 per unit of area.

```python
import numpy as np
from sklearn.linear_model import Lasso, Ridge

rng = np.random.default_rng(0)
area = rng.normal(size=300)
area_copy = area + rng.normal(scale=0.01, size=300)
X = np.column_stack([area, area_copy])
y = 2 * area + rng.normal(scale=0.1, size=300)

print("Lasso:", np.round(Lasso(alpha=0.05).fit(X, y).coef_, 2))
print("Ridge:", np.round(Ridge(alpha=1.0).fit(X, y).coef_, 2))
```

```text
Lasso: [1.96 0.  ]
Ridge: [1.01 0.99]
```

Lasso puts all the weight on one copy and zeroes the other. Which copy wins can flip with a small change in data. Ridge splits the effect evenly between the two copies which is more stable and easier to trust.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> L2 is the default in many everyday models. scikit-learn LogisticRegression applies an L2 penalty unless you change it. Most deep learning training scripts set a weight decay value which for plain SGD is exactly an L2 penalty.

---

## 7. Code Implementation

### 7.1 Complete implementation

The script trains a linear model three times on data where only the first two of ten features matter. Run one has no penalty. Run two adds λ × sum of w² to the loss by hand. Run three uses the SGD weight_decay option instead. Only the weights are penalised and the bias is left alone.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
X = torch.randn(200, 10)
y = 3 * X[:, :1] - 2 * X[:, 1:2] + 0.1 * torch.randn(200, 1)
loss_fn = nn.MSELoss()

def train(l2_strength, use_weight_decay=False):
    torch.manual_seed(1)
    model = nn.Linear(10, 1)
    decay = [model.weight]
    no_decay = [model.bias]
    wd = 2 * l2_strength if use_weight_decay else 0.0
    optimizer = torch.optim.SGD([
        {"params": decay, "weight_decay": wd},
        {"params": no_decay, "weight_decay": 0.0},
    ], lr=0.05)
    for step in range(300):
        optimizer.zero_grad()
        loss = loss_fn(model(X), y)
        if not use_weight_decay:
            loss = loss + l2_strength * (model.weight ** 2).sum()
        loss.backward()
        optimizer.step()
    return model.weight.detach()

w_plain = train(0.0)
w_l2 = train(0.1)
w_wd = train(0.1, use_weight_decay=True)
print("No penalty :", [round(v, 3) for v in w_plain[0, :4].tolist()])
print("L2 in loss :", [round(v, 3) for v in w_l2[0, :4].tolist()])
print("SGD decay  :", [round(v, 3) for v in w_wd[0, :4].tolist()])
print("Same result:", torch.allclose(w_l2, w_wd, atol=1e-6))
```

```text
No penalty : [2.989, -2.004, 0.009, 0.012]
L2 in loss : [2.697, -1.789, -0.01, 0.032]
SGD decay  : [2.697, -1.789, -0.01, 0.032]
Same result: True
```

### 7.2 Code explanation

- The L2 penalty pulls the real weights 3 and -2 down to about 2.7 and -1.8. That is the small bias L2 trades for lower variance.
- SGD weight_decay=wd adds wd × w to every gradient which equals the gradient of (wd/2) × sum of w². So weight_decay = 2 × l2_strength gives exactly the same weights as the manual penalty.
- The two parameter groups keep the bias out of the decay. Large models usually also skip normalization layer parameters.
- This exact match holds for SGD. With Adam the manual penalty and torch.optim.Adam(weight_decay=...) are both L2 but AdamW is different as the weight decay lesson explains.

### 7.3 Best coding practices

- Tune the regularization strength on a validation set or with RidgeCV rather than guessing a fixed value.
- Use the optimizer's weight_decay option instead of a manual penalty when using SGD since it gives the same result with less code.
- Never use both a manual penalty and weight_decay unless you really want double the strength.
- Scale features before fitting Ridge so the penalty treats every feature fairly.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn: Ridge and RidgeCV for regression. LogisticRegression uses an L2 penalty by default.
- PyTorch: the weight_decay argument of SGD and Adam adds an L2 gradient term. AdamW applies decoupled decay instead.
- Keras: tf.keras.regularizers.L2 can be attached to any layer through kernel_regularizer.

### 8.2 Frameworks

Most optimizers in major frameworks take a weight_decay argument. For SGD and for PyTorch Adam this adds λw to the gradient which is an L2 penalty. For AdamW the decay is applied separately from the gradient so it is not the same as L2. Always check which one your optimizer uses.

### 8.3 Tools

Weight distribution visualization tools can confirm L2 regularization is smoothly shrinking weight magnitudes as expected.

### 8.4 When to use each

Use L2 regularization as a general-purpose default. Use L1 regularization covered in the previous lesson specifically when feature selection or sparsity is desired.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Smoothly discourages large weights without eliminating any feature entirely.
- Works well as a general-purpose default across many types of models.

### 9.2 Drawbacks

- Does not perform feature selection since weights rarely reach exactly zero.
- Requires tuning the regularization strength carefully to avoid too much or too little shrinkage.

### 9.3 Trade-offs

L2 regularization trades a small increase in bias for reduced variance similar to L1 regularization but without producing a sparse model.

### 9.4 Common mistakes

- Setting the regularization strength too high causing the model to underfit.
- Expecting L2 regularization to remove irrelevant features the way L1 regularization does.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice applies some form of L2 regularization often through weight decay as a default across most training setups.

### 10.2 Optimization techniques

Try several regularization strength values and compare validation performance to find the best balance.

### 10.3 Performance recommendations

For SGD prefer the optimizer's weight_decay option because it matches the manual penalty exactly and avoids an extra loss term. For Adam style optimizers prefer AdamW which the weight decay lesson later in this module explains.

---

## 11. Real Company Usage

### 11.1 Microsoft

The ResNet paper from Microsoft Research (2015) trained its ImageNet models with SGD and a weight decay of 0.0001 which for SGD is an L2 penalty on the weights.

### 11.2 Google

The BERT paper from Google (2018) lists L2 weight decay of 0.01 in its pretraining setup. Its released code applied that decay in the decoupled AdamW style.

### 11.3 Netflix Prize

The matrix factorization recommenders made famous by the Netflix Prize added an L2 penalty on user and movie factor vectors. Without it the factors overfit the few ratings most users give.

### 11.4 scikit-learn

Ridge regression has been a standard method since Hoerl and Kennard described it in 1970. scikit-learn ships Ridge and RidgeCV and its LogisticRegression is L2 regularized by default.

### 11.5 Production architecture

In production L2 appears as a weight decay number in the training config. It is logged with the learning rate and tuned together with it.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a model with and without L2 regularization on a task prone to overfitting and compare the resulting weight magnitudes and validation performance.

### 12.2 Step-by-step implementation

1. Train a model without any regularization and record its weight magnitudes and validation loss.
2. Train an identical model with L2 regularization added.
3. Compare the weight magnitudes between the two models.
4. Compare validation loss to see whether L2 regularization improved generalization.

### 12.3 Production-ready approach

A production-ready approach applies L2 regularization often through weight decay as a sensible default tuning its strength using validation performance.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is applying both a manual L2 penalty and an optimizer's weight decay setting at the same time unintentionally doubling the regularization strength.

### 13.2 Debugging techniques

If a model underfits after adding L2 regularization try reducing the regularization strength before assuming the model itself needs to change.

### 13.3 Monitoring

Monitor average weight magnitude during training to confirm L2 regularization is shrinking weights as expected.

### 13.4 Logging

Log the regularization strength used for every training run alongside training and validation loss.

### 13.5 Security

L2 has no special security risk of its own. Smaller weights do make a model slightly less sensitive to tiny input changes but L2 alone is not a defence against adversarial inputs.

### 13.6 Cost optimization

L2 adds almost no compute. Its real saving is fewer failed training runs: a well tuned weight decay often removes the need for a bigger dataset or a smaller hand designed model.

---

## 14. Summary

### 14.1 Key takeaways

- L2 regularization adds a penalty based on the sum of squared weight values.
- It shrinks all weights smoothly toward zero without necessarily reaching zero exactly.
- It is closely related to the weight decay setting found in many optimizers.

### 14.2 Important points to remember

- L2 regularization does not perform feature selection the way L1 regularization does.
- It is a widely used general-purpose default for reducing overfitting.
- The next lesson covers dropout a regularization method that switches off random neurons instead of penalising weights.

### 14.3 Quick revision

L2 regularization penalizes the sum of squared weight values smoothly shrinking all weights toward zero without necessarily zeroing any out. For plain SGD it is the same as weight decay. The next lesson covers dropout which regularizes a network by randomly switching off neurons during training.

