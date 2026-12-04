# Log-Cosh Loss

*AI Engineer › Deep Learning Fundamentals › Loss Functions* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/log-cosh-loss

The previous lesson covered Huber Loss that needs a manually chosen delta threshold. Log-Cosh loss achieves a very similar balanced behavior without requiring that threshold to be chosen at all.

![A prediction error with the log of the hyperbolic cosine applied producing smooth Huber like behavior](../images/log-cosh-loss/1785842955248-842191807.png)

*This is exactly what log cosh loss does: it produces a smooth loss curve similar to Huber loss without a hard boundary.*

---

## 1. Introduction

### 1.1 What is it?

Log-Cosh loss is a regression loss function based on the logarithm of the hyperbolic cosine of the error behaving similarly to MSE for small errors and MAE for large errors without any threshold parameter.

### 1.2 Why does it exist?

Huber Loss achieves a good balance but requires choosing a delta value. Log-Cosh gives a very similar balance with one single smooth formula and no extra parameter in the code.

There is a catch worth knowing from day one. Log-Cosh switches from squared behaviour to absolute behaviour around an error of about 1. So it behaves like Huber Loss with delta fixed near 1. If your targets are measured in thousands of rupees almost every error is large and Log-Cosh acts like MAE. Scale or normalise your targets so that a typical error is around 1 and the balance works as intended.

### 1.3 Why should you learn it?

Log-Cosh is a useful lower-maintenance alternative to Huber Loss whenever you want similar robustness benefits without an extra hyperparameter to tune.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A fully automatic camera that adjusts smoothly to lighting conditions without needing a manually set threshold offers convenience over a camera requiring manual calibration. Log-Cosh offers this same automatic threshold-free convenience compared to Huber Loss.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants Huber Loss's outlier robustness but does not want to run a search over delta values. They standardise their delivery time targets so a typical error is around one unit and switch to Log-Cosh. They get a very similar benefit with one less hyperparameter to manage.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Huber Loss is smooth but its curvature drops suddenly to zero at delta. Some optimisers such as the Newton style steps used in gradient boosting libraries need a second derivative that is positive everywhere. Log-Cosh gives that while keeping Huber like robustness.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Hyperbolic cosine | cosh(x) = (e^x + e^-x) / 2. It is 1 at x = 0 and grows like e^\|x\| / 2 for large x |
| Log-Cosh | log(cosh(e)) applied to each error e and then averaged |
| Threshold-free | No delta parameter in the formula. The switch point is fixed at an error of about 1 |
| Smoothness | The curve and all its derivatives change gradually with no sudden jumps |
| tanh | The derivative of log(cosh(x)). It is the gradient Log-Cosh sends back and it always lies between -1 and 1 |

### 3.2 Fundamental principles

Log-Cosh calculates the logarithm of the hyperbolic cosine of each error. Two simple approximations explain its behaviour.

- For small errors log(cosh(e)) is about e squared divided by 2. That is exactly the Huber quadratic region.
- For large errors log(cosh(e)) is about |e| minus log 2 (about 0.693). That is a straight line just like MAE.

The gradient is tanh(e). For small errors tanh(e) is about e so small mistakes get small pushes. For large errors tanh(e) saturates at 1 so an outlier can never push harder than an ordinary large error. This is the same gradient cap that makes Huber Loss robust.

![Small errors behaving like MSE large errors behaving like MAE and one smooth formula with no threshold to choose](../images/log-cosh-loss/1785758361904-608111423.png)

*This automatic built-in balance is exactly what makes Log-Cosh convenient compared to Huber Loss's manual threshold.*

### 3.3 Important components

- The hyperbolic cosine function the mathematical basis of the formula.
- The logarithm applied on top to produce the final loss value.
- The automatic MSE-to-MAE transition built into the formula without any threshold.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Calculate the error for every prediction.
> - Calculate the hyperbolic cosine of each error.
> - Take the natural logarithm of that result.
> - Average all these values into the final Log-Cosh loss.

### 4.2 Internal processing

Computing cosh directly is risky. In float32 cosh overflows to infinity once the error passes about 89 so log(cosh(e)) becomes inf and training breaks. Stable implementations use the identity log(cosh(x)) = |x| + softplus(-2|x|) - log 2. This never computes a huge number. Keras uses this form inside its built in LogCosh loss.

### 4.3 Data flow

Predicted and actual values flow into an error calculation that passes through the hyperbolic cosine and logarithm functions before being averaged into the final loss.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Huber Loss and its slope are both continuous so the curve itself has no visible corner. The kink is hidden one level deeper. Its curvature (second derivative) jumps from 1 to 0 exactly at delta. Log-Cosh has curvature sech squared of e which is positive everywhere and changes gradually. Optimisers that use second derivatives such as XGBoost and LightGBM custom objectives work more reliably with Log-Cosh for that reason.

![Huber Loss having a slight kink where regions meet Log-Cosh being perfectly smooth everywhere and fully smooth functions sometimes being easier to optimize](../images/log-cosh-loss/1785758363341-139606056.png)

*This complete smoothness is Log-Cosh's subtle mathematical advantage over Huber Loss.*

### 5.2 Component interaction

- Log-Cosh achieves a similar practical goal to Huber Loss covered in the previous lesson without a threshold parameter.
- It shares the same underlying motivation as combining MSE and MAE both covered in the classical ML course.
- This closes out the regression loss functions in this module. Binary cross entropy covered next shifts focus to measuring error for classification instead.

### 5.3 Scalability considerations

Log-Cosh is computationally similar in cost to Huber Loss remaining efficient even for large-scale training.

### 5.4 Where it fits in production

Log-Cosh is used in regression models on standardised targets as a low maintenance alternative to Huber Loss. It is also a common custom objective in gradient boosting because its second derivative is positive everywhere.

---

## 6. Examples

### 6.1 Beginner example

Compute Log-Cosh for a range of errors and compare it with the two approximations from section 3.2.

```python
import numpy as np

errors = np.array([0.1, 0.5, 1.0, 2.0, 5.0, 20.0])
log_cosh = np.log(np.cosh(errors))

print("error   log_cosh   e^2/2    |e|-log2")
for e, lc in zip(errors, log_cosh):
    print(f"{e:5.1f}   {lc:8.4f}  {e**2 / 2:7.4f}  {e - np.log(2):8.4f}")

```

Output:

```text
error   log_cosh   e^2/2    |e|-log2
  0.1     0.0050   0.0050   -0.5931
  0.5     0.1201   0.1250   -0.1931
  1.0     0.4338   0.5000    0.3069
  2.0     1.3250   2.0000    1.3069
  5.0     4.3069  12.5000    4.3069
 20.0    19.3069  200.0000   19.3069
```

Below an error of 1 the Log-Cosh column matches e squared over 2. Above about 3 it matches |e| minus log 2. Compare the error of 20. MSE style would charge 200 but Log-Cosh charges only about 19.3.

### 6.2 Intermediate example

Large errors are exactly where a naive implementation fails. This example compares a naive and a stable version and prints the gradient that each error sends back.

```python
import math
import torch
import torch.nn.functional as F

def naive_log_cosh(error):
    return torch.log(torch.cosh(error))

def stable_log_cosh(error):
    a = error.abs()
    return a + F.softplus(-2 * a) - math.log(2.0)

error = torch.tensor([0.5, 3.0, 50.0, 100.0], requires_grad=True)

print("naive :", naive_log_cosh(error).tolist())
print("stable:", [round(v, 4) for v in stable_log_cosh(error).tolist()])

loss = stable_log_cosh(error).sum()
loss.backward()
print("gradient (tanh of error):", [round(g, 4) for g in error.grad.tolist()])

```

Output:

```text
naive : [0.12011449038982391, 2.309328556060791, 49.306854248046875, inf]
stable: [0.1201, 2.3093, 49.3069, 99.3069]
gradient (tanh of error): [0.4621, 0.9951, 1.0, 1.0]
```

The naive version returns inf for an error of 100 because cosh(100) is too big for float32. The stable version gives the correct 99.3069. The gradients show the outlier behaviour. An error of 3 already pushes with almost full strength and an error of 100 pushes no harder than that.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Gradient boosting libraries take a gradient and a second derivative for every row. With Huber Loss the second derivative is zero for every outlier which can stall those updates. Practitioners often write Log-Cosh as a custom XGBoost or LightGBM objective because its gradient tanh(e) and second derivative sech squared of e are both well behaved everywhere.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example. It uses the stable Log-Cosh formula and the same outlier experiment as the Huber Loss lesson. Ten of the 200 training targets are corrupted by adding 50 and we measure error on the 190 clean points.

```python
import math
import torch
import torch.nn as nn
import torch.nn.functional as F

def log_cosh_loss(predictions, targets):
    a = (predictions - targets).abs()
    return torch.mean(a + F.softplus(-2 * a) - math.log(2.0))

torch.manual_seed(0)
X = torch.rand(200, 3)
y = X @ torch.tensor([[2.0], [-1.0], [3.0]]) + 0.1 * torch.randn(200, 1)
y_train = y.clone()
y_train[:10] += 50  # corrupt 10 targets with huge outliers

def train(loss_fn):
    torch.manual_seed(1)
    model = nn.Sequential(nn.Linear(3, 16), nn.ReLU(), nn.Linear(16, 1))
    optimizer = torch.optim.Adam(model.parameters(), lr=0.01)
    for epoch in range(500):
        optimizer.zero_grad()
        loss = loss_fn(model(X), y_train)
        loss.backward()
        optimizer.step()
    with torch.no_grad():
        clean_mae = (model(X[10:]) - y[10:]).abs().mean().item()
    return clean_mae

for name, loss_fn in [("MSE", nn.MSELoss()), ("Huber", nn.HuberLoss(delta=1.0)), ("LogCosh", log_cosh_loss)]:
    print(f"{name:8s} error on clean points {train(loss_fn):.3f}")

```

Output:

```text
MSE      error on clean points 2.580
Huber    error on clean points 0.100
LogCosh  error on clean points 0.101
```

### 7.2 Code explanation

- log_cosh_loss uses |e| + softplus(-2|e|) - log 2 which equals log(cosh(e)) but never overflows.
- It is a plain Python function built from PyTorch operations so autograd computes the tanh gradient automatically.
- MSE is pulled towards the ten outliers and its clean error is about 2.6.
- Log-Cosh ends almost exactly where Huber Loss with delta = 1 ends. That is expected because both cap the outlier gradient at about 1.
- The targets here are already on a small scale. On large scale targets standardise them first or Log-Cosh will act like plain MAE.

### 7.3 Best coding practices

- Use Log-Cosh as an alternative to Huber Loss when you want to avoid tuning a delta parameter.
- Always use the softplus based stable formula instead of torch.log(torch.cosh(e)).
- Standardise regression targets so that typical errors are around 1.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- TensorFlow and Keras ship it built in as keras.losses.LogCosh.
- PyTorch has no built in Log-Cosh loss so you write the short stable function shown in section 7.1.
- XGBoost and LightGBM accept it as a custom objective where you return tanh(e) as the gradient and sech squared of e as the second derivative.
- NumPy is enough to implement and experiment with Log-Cosh directly.

### 8.2 Frameworks

Keras includes Log-Cosh as a built in loss. PyTorch and most boosting libraries need a few lines of custom code like the function in this lesson.

### 8.3 Tools

Experiment trackers such as MLflow and TensorBoard let you log Log-Cosh next to MAE and Huber Loss for each run so you can compare them side by side.

### 8.4 When to use each

Use Log-Cosh when you want Huber-like robustness benefits without spending time tuning a delta threshold.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Combines MSE like and MAE like behaviour without a delta parameter to tune.
- Smooth to every order with a positive second derivative everywhere which suits second order optimisers.

### 9.2 Drawbacks

- Can suffer from numerical overflow with very large errors if not implemented carefully.
- Less widely known and supported natively than MSE MAE or Huber Loss.

### 9.3 Trade-offs

Log-Cosh removes the need to tune a delta threshold unlike Huber Loss. But it trades away some numerical simplicity requiring care around potential overflow for very large errors.

### 9.4 Common mistakes

- Implementing Log-Cosh naively without considering numerical stability for large error values.
- Assuming Log-Cosh is always strictly better than Huber Loss when the practical difference is often minor.

---

## 10. Best Practices

### 10.1 Industry standards

Use Log-Cosh as a convenient threshold-free alternative to Huber Loss for regression problems needing outlier robustness.

### 10.2 Optimization techniques

Use a numerically stable implementation especially if errors can become very large during early training.

### 10.3 Performance recommendations

Compare Log-Cosh against Huber Loss and plain MSE empirically to confirm which works best for your specific problem.

---

## 11. Real Company Usage

### 11.1 Google (TensorFlow and Keras)

Keras which is developed at Google ships LogCosh as a standard built in loss next to MSE and Huber. It is implemented with the stable softplus formula described in this lesson.

### 11.2 Gradient boosting practitioners

Log-Cosh is a popular custom objective in XGBoost and LightGBM competition and forecasting code because it needs only tanh and sech squared which are cheap and well behaved.

### 11.3 General industry practice

There is little public evidence of a specific large company standardising on Log-Cosh. In practice teams treat it as one option to compare against MSE and Huber Loss on a validation set rather than a default.

### 11.4 Production architecture

Production regression systems use Log-Cosh as a low-maintenance alternative to Huber Loss when a smooth robust loss is needed.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train regression models using MSE Huber Loss and Log-Cosh comparing their behavior on data containing outliers.

### 12.2 Step-by-step implementation

1. Create a regression dataset with a few deliberate outliers.
2. Train three models using MSE Huber Loss and Log-Cosh respectively.
3. Compare how each model's predictions are affected by the outliers.
4. Discuss the practical trade-offs observed between the three approaches.

### 12.3 Production-ready approach

A production-ready approach uses Log-Cosh when a robust low-maintenance loss function is preferred over manually tuning Huber Loss's delta.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is numerical overflow in a naive Log-Cosh implementation when errors become very large especially early in training.

### 13.2 Debugging techniques

If Log-Cosh produces infinite or NaN values check for a numerically stable implementation especially handling very large error values carefully.

### 13.3 Monitoring

Monitor for numerical instability during early training when using Log-Cosh since initial errors can sometimes be large.

### 13.4 Logging

Log both Log-Cosh and a simpler metric like MAE together for easier interpretation of typical error size.

### 13.5 Security

There are no special security concerns unique to Log-Cosh beyond standard model handling practices.

### 13.6 Cost optimization

Log-Cosh is computationally similar in cost to Huber Loss adding negligible overhead to a training pipeline.

---

## 14. Summary

### 14.1 Key takeaways

- Log-Cosh behaves like e squared over 2 for small errors and like |e| minus log 2 for large ones.
- Its gradient is tanh(e) so no single error can push harder than 1.
- Its switch point is fixed around an error of 1 so target scale matters.
- It is smooth to every order unlike Huber Loss whose curvature jumps at delta.
- Use the stable softplus formula to avoid overflow.

### 14.2 Important points to remember

- Use it as a convenient threshold-free alternative to Huber Loss.
- Use a numerically stable implementation for large error values.
- Compare empirically against Huber Loss and MSE for your specific problem.

### 14.3 Quick revision

Log-Cosh loss achieves a smooth automatic balance between MSE-like and MAE-like behavior without needing a manually chosen threshold like Huber Loss. This closes out regression loss functions in this module. The next lesson shifts to binary cross entropy measuring error for classification problems instead.

