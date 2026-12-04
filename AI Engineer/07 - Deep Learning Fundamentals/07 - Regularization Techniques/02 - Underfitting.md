# Underfitting

*AI Engineer › Deep Learning Fundamentals › Regularization Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/underfitting

The previous lesson covered overfitting where a model is too complex and memorizes noise in the training data. Underfitting is the opposite problem where a model is too simple to learn even the useful patterns in the data.

![A model too simple to capture patterns failing on both training and new data](../images/underfitting/1785843137351-545485880.png)

*This is exactly what underfitting looks like: a model too simple to even capture the patterns in its own training data.*

---

## 1. Introduction

### 1.1 What is it?

Underfitting happens when a model is too simple to capture the real patterns in the data resulting in poor performance on both training and new data.

### 1.2 Why does it exist?

Underfitting happens whenever a model cannot reach a good fit even on the data it trains on. There are four usual causes. The model may have too little capacity with too few layers or neurons. It may have too little training with too few epochs or a learning rate that is too small. It may have too much regularization such as very strong weight decay or dropout. Or the input may be missing features that carry the information the task needs.

### 1.3 Why should you learn it?

Recognizing underfitting prevents teams from applying regularization techniques covered throughout this module to a model that actually needs more capacity not less.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A student who only skims the first page of a textbook will struggle on both practice questions and the real exam since they never learned enough to do well on either. Underfitting is a model in this same position never learning enough to perform well anywhere.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team notices their model performs poorly on both training data and real customer data. Unlike overfitting there is no gap between the two. This is the classic symptom of underfitting.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without recognizing underfitting a team might add regularization to a model that actually needs to be made more powerful instead.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Underfitting | A model too simple to learn the real patterns in the data |
| Model capacity | How complex a relationship a model is able to represent |
| High bias | A tendency to make consistent systematic errors often linked to underfitting |

### 3.2 Fundamental principles

An underfit model shows high error on both training and validation data since it never learned the pattern well enough to perform anywhere. This is different from overfitting where training error is low but validation error is high. To judge whether an error is high compare it with a reference such as a simple baseline or human performance or the known noise level of the labels. If training error sits far above that reference the model is underfitting.

![Training loss staying high and validation loss also staying high both pointing to a model too simple to learn the pattern](../images/underfitting/1785761347816-427077439.png)

*This pattern of consistently poor performance everywhere is the clearest sign of underfitting.*

### 3.3 Important components

- Model capacity that needs to match the complexity of the actual task.
- Training time and learning rate since stopping too early or learning too slowly also looks like underfitting.
- Regularization strength since too much weight decay or dropout holds the model back.
- Feature quality since missing important information can also cause underfitting.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Train a model and check whether both training and validation loss remain high.
> - If both remain high with no meaningful gap between them suspect underfitting.
> - Increase model capacity train for longer raise the learning rate reduce regularization or add more relevant features.
> - Re-check training and validation loss to confirm the fit has improved.

### 4.2 Internal processing

Internally an underfit model's limited capacity or limited training prevents its weights from ever reaching a good fit to the data's real pattern.

### 4.3 Data flow

Data flows through the model just as it would for any well-fit model but the model's limited capacity produces consistently poor predictions across both training and validation sets.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A model that is too simple underfits with high error everywhere. A model that is just right achieves a good fit with low error on both sets. A model that is too complex overfits with low training error only.

![A model too simple underfitting with high error everywhere a model that is just right achieving a good fit and a model too complex overfitting with low training error only](../images/underfitting/1785761349219-517679398.png)

*Underfitting and overfitting sit at opposite ends of this same capacity spectrum.*

### 5.2 Component interaction

- Underfitting sits at the opposite end of the same spectrum as overfitting covered in the previous lesson.
- The bias-variance tradeoff covered next frames both problems as a single formal tradeoff.
- Model architecture choices covered earlier in this course directly affect how much capacity a model has.

### 5.3 Scalability considerations

Underfitting can affect models of any scale though it is more common with small models applied to genuinely complex tasks.

### 5.4 Where it fits in production

Production teams check for underfitting early in development since it is much cheaper to fix by adjusting model capacity than to discover it after deployment.

---

## 6. Examples

### 6.1 Beginner example

Fit a straight line to data that follows a sine curve. The line explains only about two thirds of the variation even on its own training data. A degree 5 polynomial explains almost all of it. Both scores of the straight line are low and close together which is the signature of underfitting.

```python
import numpy as np
from sklearn.linear_model import LinearRegression
from sklearn.model_selection import train_test_split
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import PolynomialFeatures

rng = np.random.default_rng(0)
x = rng.uniform(-3, 3, 300).reshape(-1, 1)
y = 3 * np.sin(x).ravel() + rng.normal(0, 0.3, 300)
x_train, x_val, y_train, y_val = train_test_split(x, y, test_size=0.3, random_state=0)

line = LinearRegression().fit(x_train, y_train)
curve = make_pipeline(PolynomialFeatures(5), LinearRegression()).fit(x_train, y_train)

print(f"Straight line: train R2 {line.score(x_train, y_train):.3f}, val R2 {line.score(x_val, y_val):.3f}")
print(f"Degree 5 curve: train R2 {curve.score(x_train, y_train):.3f}, val R2 {curve.score(x_val, y_val):.3f}")

# Output:
# Straight line: train R2 0.666, val R2 0.596
# Degree 5 curve: train R2 0.983, val R2 0.976
```

### 6.2 Intermediate example

Train tanh networks with 1 then 4 then 32 hidden neurons on a sine wave. With 1 neuron both losses stay high and equal. As capacity grows both losses drop together because there is no overfitting yet on this clean data.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
X = torch.linspace(-3, 3, 400).unsqueeze(1)
y = torch.sin(2 * X)
X_train, y_train = X[::2], y[::2]
X_val, y_val = X[1::2], y[1::2]

for hidden in [1, 4, 32]:
    torch.manual_seed(1)
    model = nn.Sequential(nn.Linear(1, hidden), nn.Tanh(), nn.Linear(hidden, 1))
    optimizer = torch.optim.Adam(model.parameters(), lr=0.01)
    for epoch in range(2000):
        optimizer.zero_grad()
        loss = nn.functional.mse_loss(model(X_train), y_train)
        loss.backward()
        optimizer.step()
    with torch.no_grad():
        val = nn.functional.mse_loss(model(X_val), y_val).item()
    print(f"hidden {hidden:>2}: train {loss.item():.4f}, val {val:.4f}")

# Output:
# hidden  1: train 0.4375, val 0.4375
# hidden  4: train 0.0089, val 0.0082
# hidden 32: train 0.0001, val 0.0001
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Andrej Karpathy's widely read guide A Recipe for Training Neural Networks advises starting with a simple baseline and then deliberately overfitting a single small batch. If the model cannot even drive the loss on a handful of examples close to zero it has a capacity bug or a code bug and underfitting will follow on the full data.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example demonstrating underfitting with PyTorch. A linear model and a small multi layer network are trained on the same nonlinear target and both are scored on a held out validation split.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
X = torch.rand(300, 10)
y = (X ** 2).sum(dim=1, keepdim=True)
X_train, y_train = X[:200], y[:200]
X_val, y_val = X[200:], y[200:]

def fit(model, epochs=500):
    optimizer = torch.optim.Adam(model.parameters(), lr=0.01)
    loss_fn = nn.MSELoss()
    for epoch in range(epochs):
        optimizer.zero_grad()
        loss = loss_fn(model(X_train), y_train)
        loss.backward()
        optimizer.step()
    with torch.no_grad():
        return loss.item(), loss_fn(model(X_val), y_val).item()

linear = nn.Linear(10, 1)
mlp = nn.Sequential(nn.Linear(10, 64), nn.ReLU(), nn.Linear(64, 1))

print("Linear model: train %.4f, val %.4f" % fit(linear))
print("Small MLP:    train %.4f, val %.4f" % fit(mlp))

# Output:
# Linear model: train 0.1938, val 0.1489
# Small MLP:    train 0.0282, val 0.0399
```

### 7.2 Code explanation

- The target is the sum of squared features which a straight line cannot represent no matter how long it trains.
- The linear model's training and validation losses are both high and close together which is the classic symptom of underfitting.
- A small network with one hidden ReLU layer has enough capacity and cuts both losses several times over.

### 7.3 Best coding practices

- Start with a simple baseline model but increase capacity if both training and validation loss remain stubbornly high.
- Check whether the model architecture can represent the actual complexity of the task before assuming something else is wrong.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch and TensorFlow both making it easy to adjust model capacity by changing layer sizes.
- Experiment tracking tools useful for comparing loss curves across models of different capacity.

### 8.2 Frameworks

Most frameworks make it straightforward to scale a model up or down that is the most direct way to address underfitting.

### 8.3 Tools

Visualization tools that plot loss curves make consistently high training and validation loss easy to spot.

### 8.4 When to use each

Increase model capacity train longer or add better features when both training and validation loss remain high together.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- An underfit model is simple fast to train and easy to interpret.
- Recognizing underfitting prevents wasted effort applying regularization to the wrong problem.

### 9.2 Drawbacks

- An underfit model performs poorly everywhere making it unsuitable for real use.
- Fixing underfitting usually requires more compute more data or a redesigned architecture.

### 9.3 Trade-offs

A simpler model underfits but is cheap and easy to understand. A more complex model can fit better but risks overfitting instead covered in the previous lesson.

### 9.4 Common mistakes

- Applying regularization techniques from this module to a model that is actually underfitting.
- Assuming more training epochs alone will fix a model that is fundamentally too simple.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice checks both training and validation loss together to correctly distinguish underfitting from overfitting before taking action.

### 10.2 Optimization techniques

Increase capacity step by step and re-check training and validation loss after each change. When training loss gets close to the level you need and a small gap with validation loss starts to appear the model has enough capacity.

### 10.3 Performance recommendations

Address underfitting before applying regularization since regularization only helps once a model has enough capacity to overfit in the first place.

---

## 11. Real Company Usage

### 11.1 Google

DeepMind (part of Google) showed in its 2022 Chinchilla paper that many large language models of the time were undertrained for their size. Their 70 billion parameter Chinchilla trained on 1.4 trillion tokens beat the 280 billion parameter Gopher which had seen far fewer tokens per parameter. More training data fixed what was effectively underfitting.

### 11.2 OpenAI

OpenAI's 2020 paper Scaling Laws for Neural Language Models found that test loss falls smoothly as a power law when model size data and compute grow together. A model that is too small for its data stays on the high bias side of this curve.

### 11.3 Meta

When Meta released Llama 3 in 2024 it reported that its 8 billion and 70 billion parameter models kept improving after training on 15 trillion tokens which is far beyond the amount considered compute optimal for their size. The models were still not fully fitting the data even at that scale.

### 11.4 Amazon

Amazon SageMaker Debugger includes built-in rules such as LossNotDecreasing that flag a training job whose loss stops improving. A loss that stalls at a high value early is often the first visible sign of underfitting or of a learning rate that is too small.

### 11.5 Production architecture

Production teams typically start with a small baseline model checking for underfitting before scaling capacity up as needed.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fit a very simple model to a clearly nonlinear dataset and confirm both training and validation loss remain high.

### 12.2 Step-by-step implementation

1. Generate a dataset with a clearly nonlinear relationship.
2. Fit a simple linear model to this data.
3. Record both training and validation loss.
4. Increase the model's capacity and observe both losses improving together.

### 12.3 Production-ready approach

A production-ready approach checks for underfitting first only applying regularization techniques once the model has enough capacity to actually overfit.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is adding dropout or weight decay covered later in this module to a model that is underfitting making performance even worse.

### 13.2 Debugging techniques

If both training and validation loss are high with little gap between them increase model capacity rather than adding regularization.

### 13.3 Monitoring

Monitor both training and validation loss together to correctly distinguish underfitting from overfitting.

### 13.4 Logging

Log model capacity settings such as layer sizes alongside training and validation loss for easier comparison across experiments.

### 13.5 Security

There are no special security concerns unique to underfitting.

### 13.6 Cost optimization

Correctly diagnosing underfitting saves compute in two ways. You avoid spending runs on regularization that cannot help and you put the budget into the extra capacity or training time that will.

---

## 14. Summary

### 14.1 Key takeaways

- Underfitting happens when a model is too simple or too constrained to learn the real patterns in the data.
- Both training and validation loss stay high together unlike overfitting.
- The fix is usually more capacity more training less regularization or better features.

### 14.2 Important points to remember

- Do not add regularization to a model that is underfitting. If anything reduce it.
- Underfitting and overfitting sit at opposite ends of the same capacity spectrum.
- The next lesson frames both as a single formal tradeoff.

### 14.3 Quick revision

Underfitting happens when a model is too simple resulting in high error on both training and validation data. The next lesson covers the bias-variance tradeoff that frames underfitting and overfitting as two sides of the same formal tradeoff.

