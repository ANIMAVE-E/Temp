# L1 Regularization

*AI Engineer › Deep Learning Fundamentals › Regularization Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/l1-regularization

The previous lesson framed underfitting and overfitting as a formal bias-variance tradeoff. L1 regularization is a specific technique for fighting high variance the tendency toward overfitting.

![Model weights penalized proportional to their absolute values encouraging many weights toward exactly zero](../images/l1-regularization/1785843140872-84765399.png)

*This is exactly what L1 regularization does: it can push weak weights all the way to zero.*

---

## 1. Introduction

### 1.1 What is it?

L1 regularization adds a penalty to the loss function based on the sum of the absolute values of a model's weights encouraging many weights to shrink all the way to exactly zero.

### 1.2 Why does it exist?

L1 regularization exists to reduce overfitting by discouraging unnecessarily large weights and to simplify a model by effectively removing unimportant features.

### 1.3 Why should you learn it?

L1 regularization is a widely used technique especially useful when many input features might be irrelevant and a simpler more interpretable model is preferred.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A person packing for a trip who is forced to bring only the most essential items ends up with a lighter simpler bag dropping anything not truly necessary. L1 regularization forces a model to do something similar dropping unimportant features by pushing their weights to exactly zero.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a model with hundreds of input features suspects many of them are irrelevant and want the model itself to identify which ones matter. L1 regularization directly helps with this by zeroing out the weights of unimportant features.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without L1 regularization a model with many irrelevant features has no built-in pressure to ignore them making it more prone to overfitting and harder to interpret.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| L1 regularization | A penalty based on the sum of the absolute values of a model's weights |
| Sparsity | A property where many weights end up exactly zero |
| Regularization strength | A tunable value controlling how strongly the penalty is applied |

### 3.2 Fundamental principles

L1 regularization adds the sum of absolute weight values scaled by a strength value to the normal loss function. This combined regularized loss is what the optimizer actually minimizes during training.

Written as a formula: total loss = data loss + λ × (|w1| + |w2| + ... + |wn|). Here λ (lambda) is the regularization strength. For weights 2 and -0.5 and 0 with λ = 0.1 the penalty is 0.1 × (2 + 0.5 + 0) = 0.25. The bias term is usually left out of the penalty because it only shifts the output and does not make the model more complex.

![Normal loss measuring prediction error an L1 penalty summing absolute weight values and both combining into an L1 regularized loss](../images/l1-regularization/1785762522655-731280286.png)

*This combined loss is what the optimizers covered earlier in this course actually work to minimize.*

### 3.3 Important components

- The absolute value penalty summed across all of a model's weights.
- The regularization strength a hyperparameter controlling how much the penalty matters.
- Sparsity the resulting property where many weights end up exactly zero.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Calculate the normal prediction loss as usual.
> - Calculate the L1 penalty as the sum of absolute values of all weights.
> - Add the scaled penalty to the normal loss to get the total regularized loss.
> - Run backpropagation and the optimizer on this total loss that pushes unimportant weights toward zero.

### 4.2 Internal processing

The gradient of λ|w| is λ for a positive weight and -λ for a negative weight. So the penalty pushes every weight toward zero by the same fixed amount at each step no matter how big or small the weight is. L2 regularization in the next lesson pushes in proportion to the weight instead so small weights feel almost no pull. This fixed push is why L1 can finish off weak weights completely.

One honest detail: |w| has no gradient exactly at zero. With plain gradient descent or Adam a weight near zero keeps jumping a little to either side so it ends up tiny but rarely exactly 0.0. Solvers built for L1 such as coordinate descent in scikit-learn Lasso or a proximal step called soft thresholding set such weights to exactly zero. Section 7 shows both behaviours side by side.

### 4.3 Data flow

Weights flow into both the prediction calculation and the L1 penalty calculation. Gradients from both then combine during backpropagation covered earlier in this course.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The L1 penalty pushes many weights toward exactly zero. This means the model ends up using only a subset of features that is called a sparse model.

![The L1 penalty pushing many weights toward exactly zero the model ending up using only a subset of features and this being called a sparse model](../images/l1-regularization/1785762524113-695107526.png)

*This sparsity is the defining distinguishing effect of L1 regularization.*

### 5.2 Component interaction

- L1 regularization directly addresses the variance side of the bias-variance tradeoff covered in the previous lesson.
- L2 regularization covered next applies a related but different penalty that shrinks weights smoothly instead.
- Elastic net from the Regression Algorithms lessons of Machine Learning Fundamentals combines the L1 and L2 penalties and handles groups of correlated features better than L1 alone.
- Feature scaling matters here: the penalty treats every weight the same so features must be on comparable scales before L1 can judge them fairly. Module 8 starts with feature scaling.

### 5.3 Scalability considerations

L1 regularization adds negligible computational cost since the penalty and its gradient are simple to calculate even for very large models.

### 5.4 Where it fits in production

L1 regularization is used in production especially when feature selection or model simplicity is valuable such as in models that need to be interpretable.

---

## 6. Examples

### 6.1 Beginner example

Eight input features but only the first three actually affect the target. Lasso is the scikit-learn name for linear regression with an L1 penalty and its alpha argument is the strength λ.

```python
import numpy as np
from sklearn.linear_model import Lasso
from sklearn.preprocessing import StandardScaler

rng = np.random.default_rng(0)
X = rng.normal(size=(200, 8))
y = 3 * X[:, 0] - 2 * X[:, 1] + 0.5 * X[:, 2] + rng.normal(scale=0.5, size=200)

X = StandardScaler().fit_transform(X)
model = Lasso(alpha=0.1).fit(X, y)

print("Coefficients:", np.round(model.coef_, 3))
print("Exactly zero:", int((model.coef_ == 0).sum()), "of", len(model.coef_))
```

```text
Coefficients: [ 2.705 -1.783  0.31  -0.     0.     0.     0.     0.   ]
Exactly zero: 5 of 8
```

The five useless features get a weight of exactly zero. The value -0. is just zero printed with a sign. Notice also that the real weights 3 and -2 and 0.5 came out a little smaller. That shrinkage is the bias L1 adds in return for lower variance.

### 6.2 Intermediate example

Now a harder case: 60 features and only 60 training rows where just three features matter. This is the classic setup where an unregularized model overfits badly.

```python
import numpy as np
from sklearn.linear_model import Lasso, LinearRegression
from sklearn.model_selection import train_test_split

rng = np.random.default_rng(1)
X = rng.normal(size=(120, 60))
y = 4 * X[:, 0] - 3 * X[:, 1] + 2 * X[:, 2] + rng.normal(scale=1.0, size=120)
X_train, X_val, y_train, y_val = train_test_split(X, y, test_size=0.5, random_state=0)

plain = LinearRegression().fit(X_train, y_train)
print("No penalty   val R2:", round(plain.score(X_val, y_val), 3))

for alpha in [0.01, 0.1, 0.5, 2.0]:
    lasso = Lasso(alpha=alpha, max_iter=10000).fit(X_train, y_train)
    kept = np.flatnonzero(lasso.coef_)
    print(f"alpha={alpha:<5} val R2: {lasso.score(X_val, y_val):.3f}  features kept: {len(kept)}")
```

```text
No penalty   val R2: -13.928
alpha=0.01  val R2: 0.777  features kept: 51
alpha=0.1   val R2: 0.920  features kept: 22
alpha=0.5   val R2: 0.883  features kept: 4
alpha=2.0   val R2: 0.334  features kept: 1
```

Plain linear regression memorises the 60 training rows and its validation R2 is far below zero which means it is worse than always predicting the mean. A small alpha already helps. alpha = 0.1 gives the best validation score with 22 features kept and alpha = 0.5 keeps only 4 features at almost the same score. A very large alpha removes useful features too and the score collapses. Picking alpha on a validation set is the whole game.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Text and genomics data often have tens of thousands of features and only a few hundred or thousand labelled rows. Teams use L1 penalised logistic regression or Lasso there to keep a short list of words or genes that still predict well. The short list is also easier to explain to a doctor or a compliance reviewer.

---

## 7. Code Implementation

### 7.1 Complete implementation

In PyTorch there is no L1 switch in the optimizer so you add the penalty yourself. The script below trains the same linear model twice on data where only the first two of ten features matter. The first run adds λ × sum of |w| to the loss. The second run uses a proximal step (soft thresholding) after each SGD update which is how dedicated L1 solvers reach exact zeros.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
X = torch.randn(200, 10)
y = 3 * X[:, :1] - 2 * X[:, 1:2] + 0.1 * torch.randn(200, 1)

def train(proximal):
    torch.manual_seed(1)
    model = nn.Linear(10, 1)
    optimizer = torch.optim.SGD(model.parameters(), lr=0.05)
    loss_fn = nn.MSELoss()
    l1_strength = 0.05
    for step in range(500):
        optimizer.zero_grad()
        loss = loss_fn(model(X), y)
        if not proximal:
            loss = loss + l1_strength * model.weight.abs().sum()
        loss.backward()
        optimizer.step()
        if proximal:
            with torch.no_grad():
                w = model.weight
                w.copy_(torch.sign(w) * torch.clamp(w.abs() - 0.05 * l1_strength, min=0))
    return model.weight.detach()

for name, proximal in [("Penalty in loss", False), ("Proximal step", True)]:
    w = train(proximal)
    print(name)
    print("  weights:", [round(v, 3) for v in w[0].tolist()])
    print("  exactly zero:", int((w == 0).sum()), " below 0.001:", int((w.abs() < 1e-3).sum()))
```

```text
Penalty in loss
  weights: [2.963, -1.975, 0.002, -0.0, -0.0, -0.0, -0.0, -0.002, 0.001, 0.002]
  exactly zero: 0  below 0.001: 5
Proximal step
  weights: [2.964, -1.975, 0.0, 0.0, -0.0, -0.0, 0.0, -0.0, -0.0, 0.0]
  exactly zero: 8  below 0.001: 8
```

### 7.2 Code explanation

- Only model.weight is penalised. The bias is left out which is the usual practice.
- In the first run the penalty gradient makes the eight useless weights hover around zero. They are tiny (five are below 0.001) but none is exactly 0.0.
- The proximal step shrinks each weight by lr × λ and clamps it at zero if it would cross zero. That clamp is what produces eight exact zeros.
- Both runs keep the two real weights close to 3 and -2 so the useful signal is not lost.
- With Adam the effective step size differs per weight so a manual L1 penalty behaves even less like a clean threshold. Use scikit-learn Lasso or a proximal step when you need true sparsity.

### 7.3 Best coding practices

- Scale the features first because the penalty compares raw weight sizes across features.
- Leave the bias out of the penalty.
- Tune the regularization strength on a validation set or with LassoCV rather than guessing a fixed value.
- Count weights below a small tolerance such as 1e-3 when training with gradient descent since exact zeros are rare there.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn: Lasso and LassoCV for regression and LogisticRegression(l1_ratio=1.0) with the liblinear or saga solver for classification. Older code writes penalty='l1' which recent scikit-learn versions deprecate.
- glmnet in R and Python: fits the whole path of λ values quickly with coordinate descent.
- PyTorch and TensorFlow: add the L1 term to the loss yourself. Keras also offers tf.keras.regularizers.L1 that can be attached to a layer.

### 8.2 Frameworks

Classic machine learning libraries treat L1 as a first class option with fast solvers. Deep learning frameworks mostly leave it to you because L1 is rarely used on the hidden layers of large networks. There it is more common to use L2 style weight decay and dropout.

### 8.3 Tools

Feature importance visualization tools can show which weights an L1-regularized model has pushed to zero.

### 8.4 When to use each

Use L1 regularization when feature selection or a sparse interpretable model is valuable. Use L2 regularization covered next for smoother more general shrinkage.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Produces sparse models by pushing unimportant weights to exactly zero.
- Effectively performs feature selection as part of training.

### 9.2 Drawbacks

- Can be unstable when features are highly correlated sometimes arbitrarily zeroing one and keeping another.
- Requires tuning the regularization strength carefully to avoid too much or too little sparsity.

### 9.3 Trade-offs

L1 regularization trades a small increase in bias for reduced variance and improved feature selection. Choosing the right strength value is key to getting this trade right.

### 9.4 Common mistakes

- Setting the regularization strength too high zeroing out too many useful weights.
- Applying L1 regularization to a model that is already underfitting covered earlier in this module.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice tunes the L1 regularization strength using a validation set rather than fixing it arbitrarily.

### 10.2 Optimization techniques

Try several regularization strength values and compare validation performance to find the best balance between sparsity and accuracy.

### 10.3 Performance recommendations

Consider elastic net when L1 alone behaves unstably because of correlated features. With two almost identical features L1 tends to keep one at random and zero the other while elastic net shares the weight between them.

---

## 11. Real Company Usage

### 11.1 Google

Google's 2013 paper Ad Click Prediction: a View from the Trenches describes FTRL-Proximal training with L1 regularization for click prediction. The L1 term made the model sparse which cut memory use when serving billions of predictions.

### 11.2 Microsoft

Microsoft Research published OWL-QN in 2007 an optimizer designed for L1 regularized log linear models. It is still a standard reference algorithm for training sparse models with large feature sets.

### 11.3 Vowpal Wabbit

The open source Vowpal Wabbit learner used for online advertising and recommendation has an --l1 option so very wide sparse models can drop useless features while training.

### 11.4 glmnet and scikit-learn

The glmnet package by Friedman Hastie and Tibshirani is widely used in genomics and medical research to pick a small set of predictive genes or risk factors. scikit-learn Lasso and LassoCV bring the same idea to everyday Python work.

### 11.5 Production architecture

In production L1 shows up mostly in linear and logistic models with very many sparse features such as ads click models and text classifiers. The surviving non zero weights are stored in a compact sparse format which saves memory and makes the model easier to audit.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a model with many irrelevant input features and use L1 regularization to identify which features it keeps versus zeroes out.

### 12.2 Step-by-step implementation

1. Create a dataset with several genuinely useful features and several irrelevant noisy ones.
2. Train a model with L1 regularization on this dataset.
3. Inspect the final weights to see which features were zeroed out.
4. Confirm the zeroed-out features match the irrelevant ones added to the dataset.

### 12.3 Production-ready approach

A production-ready approach tunes L1 regularization strength via validation performance then reviews which features survive as a sanity check.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Two common bugs: applying L1 to unscaled features so a feature measured in rupees gets judged against one measured in percent and including the bias in the penalty. Another is reporting exact zero counts from a gradient descent run where weights only get close to zero.

### 13.2 Debugging techniques

If a model performs surprisingly poorly after adding L1 regularization check how many weights were zeroed out and reduce the strength if it is too many.

### 13.3 Monitoring

Monitor the fraction of near-zero weights during training to track how aggressively the L1 penalty is acting.

### 13.4 Logging

Log the regularization strength and resulting sparsity level for every training run using L1 regularization.

### 13.5 Security

L1 has no special security risk. One practical point: a sparse model shows exactly which inputs it uses which makes it easier to spot a model that relies on a sensitive feature it should not use.

### 13.6 Cost optimization

Sparsity saves money only if you use it. If you drop the zeroed features from the data pipeline you no longer need to collect or compute them and a sparse weight format uses less memory. A dense matrix multiply with zeros inside it runs at the same speed as before.

---

## 14. Summary

### 14.1 Key takeaways

- L1 regularization adds a penalty based on the sum of absolute weight values.
- It pushes many weights to exactly zero producing a sparse model.
- It effectively performs feature selection as part of training.

### 14.2 Important points to remember

- Tune the regularization strength carefully using a validation set.
- L1 regularization can behave unstably with highly correlated features.
- The next lesson covers L2 regularization a related but smoother penalty.

### 14.3 Quick revision

L1 regularization penalizes the sum of absolute weight values pushing many weights to exactly zero and producing a sparse more interpretable model. The next lesson covers L2 regularization a related penalty that shrinks weights smoothly instead of zeroing them out.

