# Gradient Descent

*AI Engineer › Deep Learning Fundamentals › Backpropagation & Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/gradient-descent

The previous lesson showed that a convex loss has one valley while a non-convex loss can have many dips and bumps. Gradient Descent is the algorithm that actually walks across these landscapes. Starting from some guess for the parameters it repeatedly takes a small step downhill until the loss stops improving.

![Current weights stepped opposite the gradient moving them toward lower loss](../images/gradient-descent/1785843030800-302531834.png)

*This is exactly what gradient descent does: it repeatedly steps weights in the direction that reduces loss.*

---

## 1. Introduction

### 1.1 What is it?

Gradient Descent is an optimization algorithm that repeatedly adjusts every parameter (or weight) of a model in the direction that reduces the loss. The gradient is the list of slopes of the loss with respect to each parameter and it points in the direction where the loss rises fastest. So every step moves the parameters the opposite way using the update rule `new value = old value minus learning rate times gradient`.

### 1.2 Why does it exist?

For a loss with one parameter you could try every value and pick the best but a real model has thousands or billions of parameters and no closed form answer. Gradient Descent needs only the local slope at the current point so it can improve a model of any size one small step at a time.

### 1.3 Why should you learn it?

Gradient Descent or a variant of it trains linear regression logistic regression and virtually every neural network including large language models. The later lessons of this module on stochastic gradient descent learning rate and local and global minima all build on the update rule introduced here.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Imagine walking down a foggy hill near Lonavala where you can see only one metre around you. You feel which way the ground slopes down take one small step that way then check again. Short steps are safe but slow. Long strides are fast but you might overshoot a narrow valley and end up higher on the other side. Gradient Descent works the same way with the slope playing the role of your feet and the learning rate playing the role of your stride length.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a house price model in lakhs has a loss function that scores how wrong the model is but no formula gives the best weights directly once the model grows beyond simple linear regression. They need a general procedure that keeps improving the weights using only the slope of the loss. Gradient Descent is that procedure.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The objective function and loss function lessons defined what to minimize. The convexity lesson showed what the landscape can look like. Gradient Descent is the missing piece that actually moves the parameters across that landscape toward a low point.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Parameter or weight | A number inside the model that training is allowed to change |
| Slope | How much the loss changes when one parameter is nudged a tiny bit |
| Gradient | The list of slopes for every parameter which points in the direction of steepest increase in loss |
| Learning rate | A number controlling how large each update step is |
| Loss surface | The landscape showing the loss for every possible combination of parameter values |
| Convergence | The point where steps no longer reduce the loss meaningfully because the slope is close to zero |

### 3.2 Fundamental principles

Gradient Descent moves every parameter a small step in the direction opposite its gradient since the gradient points toward increasing loss and we want to decrease it. The step is the learning rate times the gradient. Near the bottom of a valley the slope shrinks so the steps shrink automatically even with a fixed learning rate. The Calculus (Basic) module later in this course shows how slopes are computed exactly with derivatives. Here you only need the idea that a slope can also be estimated by nudging a parameter a little and measuring how the loss changes.

![Standing somewhere on a hilly loss surface looking at which direction goes downhill and taking a small step in that direction](../images/gradient-descent/1785759563677-437530730.png)

*This repeated downhill stepping is the entire simple idea behind Gradient Descent.*

### 3.3 Important components

- The gradient indicating the direction of steepest increase in loss.
- The learning rate controlling how large each step is.
- A starting point for the parameters often chosen at random.
- The repeated update loop and a stopping rule such as a fixed number of steps or the loss no longer improving.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start from an initial guess for every parameter.
> - Compute the loss and the gradient at the current parameters.
> - Multiply each gradient value by the learning rate.
> - Subtract that amount from the matching parameter.
> - Repeat until the loss stops meaningfully improving.

### 4.2 Internal processing

Take the loss `(x minus 3) squared` starting at x equals 5. The slope there is 2 times (5 minus 3) which is 4. With a learning rate of 0.1 the step is 0.4 so x moves to 4.6. At 4.6 the slope is 3.2 so the next step is only 0.32. Each step removes 20 percent of the remaining distance to 3 so the gap shrinks to 0.8 times its size every step which is why x approaches 3 smoothly without ever overshooting.

### 4.3 Data flow

Data flows in a loop. The current parameters produce predictions. The predictions and the true values produce the loss. The loss produces the gradient. The gradient and learning rate produce new parameters which feed the next round of predictions.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A learning rate that is too small leads to extremely slow progress while one that is too large overshoots the valley and can bounce around or diverge. The right learning rate balances speed and stability and the learning rate lesson later in this module covers how to choose it.

![A learning rate too small causing extremely slow progress a learning rate too large causing overshooting and bouncing and the right learning rate balancing speed and stability](../images/gradient-descent/1785759565092-395444918.png)

*Choosing this learning rate correctly is one of the most important practical decisions in training any neural network.*

### 5.2 Component interaction

- Gradient Descent minimizes the loss functions from the loss function lesson such as MSE and cross-entropy.
- On a convex loss it heads toward the single global valley while on a non-convex loss it can stop in a local minimum as the convexity lesson explained.
- Stochastic gradient descent in the next lesson estimates the gradient from a small sample of the data instead of the full dataset to make each step much cheaper.
- Optimizers such as momentum and Adam used for neural networks are refinements of this same update rule.

### 5.3 Scalability considerations

Plain Gradient Descent computes the gradient over the whole training set before every single step. That is fine for a few thousand rows but becomes very slow for millions which is exactly the problem stochastic gradient descent in the next lesson solves.

### 5.4 Where it fits in production

Every deep learning model in production is trained with some form of Gradient Descent and classical models such as linear models trained with scikit-learn SGDRegressor or SGDClassifier use it too. Gradient boosting libraries such as XGBoost apply the same downhill idea to adding trees one at a time.

---

## 6. Examples

### 6.1 Beginner example

Run Gradient Descent by hand on the loss `(x minus 3) squared` starting from x equals 5. The slope is estimated numerically by nudging x a tiny amount in each direction so no calculus is needed.

```python
def loss(x):
    return (x - 3) ** 2

def slope(f, x, h=1e-5):
    return (f(x + h) - f(x - h)) / (2 * h)   # nudge x both ways and measure the change

x = 5.0
learning_rate = 0.1
for step in range(1, 26):
    x = x - learning_rate * slope(loss, x)
    if step in (1, 2, 3, 10, 25):
        print(step, round(x, 4), round(loss(x), 6))
# 1 4.6 2.56
# 2 4.28 1.6384
# 3 4.024 1.048576
# 10 3.2147 0.046117
# 25 3.0076 5.7e-05

```

### 6.2 Intermediate example

Fit a straight line that predicts exam marks from study hours with three different learning rates and compare the results against the exact best line which has slope 5.1 and intercept 46.7.

```python
import numpy as np

hours = np.array([1.0, 2.0, 3.0, 4.0, 5.0])
marks = np.array([52.0, 57.0, 61.0, 68.0, 72.0])

def train(learning_rate, steps=1000):
    w, b = 0.0, 0.0
    n = len(hours)
    for _ in range(steps):
        error = (w * hours + b) - marks
        grad_w = (2 / n) * np.sum(error * hours)   # slope of MSE with respect to w
        grad_b = (2 / n) * np.sum(error)           # slope of MSE with respect to b
        w -= learning_rate * grad_w
        b -= learning_rate * grad_b
        if abs(w) > 1e6:
            return None
    return w, b, np.mean(((w * hours + b) - marks) ** 2)

for lr in [0.001, 0.05, 0.2]:
    result = train(lr)
    if result is None:
        print(lr, "diverged")
    else:
        w, b, mse = result
        print(lr, round(w, 2), round(b, 2), round(mse, 3))
# 0.001 13.41 16.71 164.117   too small, still far from the answer after 1000 steps
# 0.05 5.1 46.7 0.38          reaches the exact best line
# 0.2 diverged                too large, every step overshoots further

```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team fine-tuning a text classifier logs the training loss every 50 steps. With a learning rate of 0.1 the loss jumps up and turns into NaN within the first few hundred steps. Dropping it to 0.001 makes the loss fall steadily. This is the most common real situation where understanding the update rule saves hours of debugging.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is the same calculation using PyTorch which computes the gradient for you with `loss.backward()`. The update itself is still written by hand so you can see the rule at work.

```python
import torch

x = torch.tensor(5.0, requires_grad=True)  # starting point on the loss surface
learning_rate = 0.1

for step in range(20):
    loss = (x - 3) ** 2  # a simple loss surface with minimum at x=3
    loss.backward()      # fills x.grad with the slope 2 * (x - 3)

    with torch.no_grad():
        x -= learning_rate * x.grad
    x.grad.zero_()       # clear the old slope before the next step

    if step % 5 == 0:
        print(f"Step {step}: x = {x.item():.4f}, loss = {loss.item():.4f}")
# Step 0: x = 4.6000, loss = 4.0000
# Step 5: x = 3.5243, loss = 0.4295
# Step 10: x = 3.1718, loss = 0.0461
# Step 15: x = 3.0563, loss = 0.0050

```

### 7.2 Code explanation

- The loss (x minus 3) squared is a convex bowl with its minimum at x equals 3.
- loss.backward() computes the slope and stores it in x.grad and the update subtracts learning rate times that slope.
- The printed loss is measured before each update and x is shown after it so step 0 shows loss 4 at x equals 5 and then x equals 4.6.
- x.grad.zero_() is needed because PyTorch adds new gradients to old ones by default.

### 7.3 Best coding practices

- In real projects use a framework optimizer such as torch.optim.SGD which applies the same rule to every parameter for you.
- Call optimizer.zero_grad() every step so gradients from earlier steps do not pile up.
- Watch the loss curve while you tune the learning rate since it affects training speed and stability more than any other setting.

The same loop with a built-in optimizer looks like this. `torch.optim.SGD` applies the update rule to every parameter you hand it and this is how real training code is written.

```python
import torch

x = torch.tensor(5.0, requires_grad=True)
optimizer = torch.optim.SGD([x], lr=0.1)

for step in range(20):
    optimizer.zero_grad()
    loss = (x - 3) ** 2
    loss.backward()
    optimizer.step()

print(round(x.item(), 4))   # 3.0231, the same result as the manual update

```

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch torch.optim.SGD and TensorFlow tf.keras.optimizers.SGD implement the update rule for any model.
- scikit-learn SGDRegressor and SGDClassifier train linear models with stochastic gradient descent.
- JAX and Optax are a popular functional alternative used in research.

### 8.2 Frameworks

In deep learning frameworks the basic optimizer is called SGD even when you pass the whole dataset at once. Passing `momentum=0.9` to it adds momentum and other optimizers such as Adam and AdamW follow the same pattern of gradient then step.

### 8.3 Tools

Experiment trackers such as TensorBoard or Weights and Biases plot the loss after every step so you can see at a glance whether Gradient Descent is converging bouncing or diverging.

### 8.4 When to use each

Use plain Gradient Descent to learn the idea and for small convex problems. For large datasets use the stochastic and mini-batch versions from the next lesson and for neural networks most teams start with Adam or AdamW which adapt the step size per parameter.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Simple to implement and needs only the gradient of the loss.
- For a smooth loss and a small enough learning rate every step lowers the loss until the slope is zero.
- On convex problems it reaches the global minimum which makes results reliable and repeatable.

### 9.2 Drawbacks

- Plain Gradient Descent uses the whole dataset for each step which is slow on large data.
- Results depend heavily on the learning rate.
- On non-convex losses it can stop at a local minimum or slow down near saddle points and flat regions.

### 9.3 Trade-offs

Gradient Descent gives a simple reliable foundation. It trades speed for simplicity since it treats every parameter with the same learning rate and computes the gradient on all the data every step. Stochastic gradient descent and adaptive optimizers address those two costs.

### 9.4 Common mistakes

- Choosing a learning rate far too large so the loss rises oscillates or becomes NaN.
- Choosing a learning rate far too small so training takes an impractically long time.
- Forgetting to reset gradients between steps in PyTorch so each update uses the sum of all past gradients.
- Leaving input features on very different scales such as age in years and income in rupees which makes the loss surface a long narrow valley that Gradient Descent crosses slowly.

---

## 10. Best Practices

### 10.1 Industry standards

Scale input features to similar ranges before training and start from a commonly used learning rate for your optimizer such as 0.01 to 0.1 for plain SGD on scaled data and adjust based on the loss curve.

### 10.2 Optimization techniques

Standardizing features to zero mean and unit variance often speeds up Gradient Descent dramatically because it turns a narrow stretched valley into a rounder bowl where the steepest direction points more directly at the minimum.

### 10.3 Performance recommendations

Monitor the loss curve closely. A smooth steady fall is healthy. A loss that rises or zigzags means the learning rate is too large and a loss that barely moves means it is too small.

---

## 11. Real Company Usage

### 11.1 Google research

The BERT paper from Google (2018) reports training with the Adam optimizer which is a refinement of Gradient Descent with a learning rate warmup and decay schedule.

### 11.2 OpenAI

The GPT-3 paper (2020) reports training with Adam together with a cosine learning rate schedule again a Gradient Descent variant applied to billions of parameters.

### 11.3 Meta

The LLaMA paper from Meta AI (2023) reports training with AdamW and a cosine learning rate schedule.

### 11.4 AlexNet

AlexNet from the University of Toronto (2012) which started the deep learning boom in image recognition was trained with stochastic gradient descent with momentum 0.9.

### 11.5 scikit-learn

The open source scikit-learn library ships SGDRegressor and SGDClassifier which fit linear models with stochastic gradient descent and are widely used for large tabular datasets.

### 11.6 Microsoft

The ResNet paper from Microsoft Research (2015) reports training with SGD with momentum 0.9 and a learning rate of 0.1 that was divided by 10 when the error stopped improving.

### 11.7 Production architecture

A typical training pipeline loads a batch computes the loss calls backward to get gradients and calls the optimizer step to update the weights. Then it logs the loss and learning rate and saves checkpoints. This loop is Gradient Descent in its production form.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fit a straight line to a small dataset with plain Gradient Descent using several different learning rates and observe how the choice changes speed and stability.

### 12.2 Step-by-step implementation

1. Create a small dataset such as study hours and exam marks.
2. Write the loss (MSE) and its gradient for the slope and intercept.
3. Train with a very small a moderate and a very large learning rate.
4. Record the loss every few steps and compare the curves against the exact answer from numpy.polyfit.

### 12.3 Production-ready approach

A production-ready approach uses a framework optimizer scales the input features tunes the learning rate on a validation set and switches to the stochastic and mini-batch versions covered next for large datasets.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs include a learning rate so large that the loss explodes into NaN forgetting to zero the gradients between steps and updating weights outside `torch.no_grad()` so the update itself gets tracked by autograd.

### 13.2 Debugging techniques

If the loss is not decreasing first reduce the learning rate by a factor of 10. Then check that features are scaled and print the gradient size. A gradient of exactly zero usually means a bug in the loss while a huge gradient points to unscaled inputs or too large a learning rate.

### 13.3 Monitoring

Plot the training loss and a validation loss over steps. Training loss should fall steadily and the gap to validation loss shows whether the model is starting to overfit.

### 13.4 Logging

Log the loss the learning rate and the overall gradient size at regular intervals so you can tell later whether a bad run came from the data or from the optimizer settings.

### 13.5 Security

Gradients carry information about the training data. Research such as Deep Leakage from Gradients (2019) showed that shared gradients can sometimes be used to reconstruct training examples so teams that share gradients in federated learning add protections such as secure aggregation or differential privacy.

### 13.6 Cost optimization

A well-chosen learning rate and scaled features reduce the number of steps needed and therefore the compute bill. Stopping when validation loss no longer improves avoids paying for steps that add nothing.

---

## 14. Summary

### 14.1 Key takeaways

- Gradient Descent repeatedly updates parameters with new value equals old value minus learning rate times gradient.
- The learning rate controls how large each step is and is the setting that matters most.
- On convex losses it reaches the global minimum while on non-convex losses it can stop in a local minimum.

### 14.2 Important points to remember

- Choose the learning rate carefully balancing speed and stability.
- Scale features and reset gradients each step.
- Monitor the loss curve to diagnose learning rate problems.

### 14.3 Quick revision

Gradient Descent repeatedly nudges every parameter in the direction that reduces loss guided by the gradient and controlled by the learning rate. The next lesson covers stochastic gradient descent which estimates the gradient from a small random sample of the data so each step is much cheaper.

