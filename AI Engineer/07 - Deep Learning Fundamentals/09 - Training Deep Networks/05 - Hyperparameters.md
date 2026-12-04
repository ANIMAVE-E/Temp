# Hyperparameters

*AI Engineer › Deep Learning Fundamentals › Training Deep Networks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/hyperparameters

The previous lesson covered iterations individual weight update steps. Hyperparameters are the settings that shape every one of those steps chosen by a team before training even begins.

![Learning rate batch size and layer count chosen before training compared with weights learned automatically during training](../images/hyperparameters/1785843251413-404826162.png)

*This is exactly what hyperparameters are: settings chosen before training starts unlike weights that are learned automatically.*

---

## 1. Introduction

### 1.1 What is it?

A hyperparameter is a setting you choose before training begins that controls how training happens. A parameter is different. It is a value such as a weight or a bias that the model learns by itself through gradient descent.

A quick test tells them apart. If the optimizer changes the value during training it is a parameter. If you write the value in a config file or pass it to a function before training starts it is a hyperparameter. Learning rate batch size number of epochs number of layers and dropout rate are all hyperparameters.

### 1.2 Why does it exist?

Hyperparameters exist because many aspects of training like learning rate or batch size cannot be learned by the model itself and must be chosen deliberately in advance.

### 1.3 Why should you learn it?

Recognizing hyperparameters as a distinct category ties together nearly every setting covered throughout this course from learning rate to dropout rate to number of layers.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Before starting a road trip a driver chooses settings like which route to take and how fast to drive decisions made before the trip begins. Once driving the car itself continuously adjusts smaller things like steering. Hyperparameters are these pre-trip decisions while parameters are what gets adjusted automatically along the way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team is unsure which specific settings like learning rate or batch size will work best for their new task. Understanding hyperparameters as a distinct tunable category helps organize the search for good settings systematically.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a clear concept of hyperparameters it would be harder to organize and systematically improve the many settings that affect training scattered across earlier modules of this course.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Hyperparameter | A setting chosen before training that controls how training happens |
| Parameter | A value like a weight or bias learned automatically during training |
| Hyperparameter tuning | The process of searching for good hyperparameter values |
| Search space | The range of values allowed for each hyperparameter during tuning |
| Trial | One training run with one particular set of hyperparameter values |

### 3.2 Fundamental principles

Parameters like weights and biases are learned automatically through backpropagation and optimization covered in an earlier module. Hyperparameters like learning rate or batch size are chosen by a team before training even starts.

![Parameters weights and biases learned automatically and hyperparameters settings chosen before training begins representing two different kinds of numbers](../images/hyperparameters/1785764017287-702578132.png)

*This distinction is fundamental to understanding what training actually optimizes versus what a team must choose in advance.*

### 3.3 Important components

- Model hyperparameters like number of layers or activation function choice covered in earlier modules.
- Training hyperparameters like learning rate batch size and number of epochs covered in this and earlier modules.
- Regularization hyperparameters like dropout rate or weight decay strength covered in an earlier module.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify the hyperparameters relevant to the task such as learning rate batch size and number of layers.
> - Choose initial values based on common defaults or prior experience.
> - Train the model and evaluate performance on a validation set.
> - Adjust hyperparameters based on results repeating until performance is satisfactory.

### 4.2 Internal processing

Internally hyperparameters are read once when the model optimizer and DataLoader are built. Some stay fixed for the whole run such as batch size or number of layers. Others follow a schedule that is itself fixed in advance such as a learning rate that decays over the iterations covered in the previous lesson. Parameters on the other hand change at every single iteration.

### 4.3 Data flow

Hyperparameters do not flow through the model with the data. Instead they configure how the training process itself behaves at every step.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Learning rate batch size and number of epochs are all hyperparameters chosen by the team. So are number of layers and dropout rate and regularization strength and optimizer choice.

![Learning rate batch size and number of epochs along with number of layers and dropout rate and regularization strength and optimizer choice all being hyperparameters chosen by the team](../images/hyperparameters/1785764018770-710677482.png)

*This wide range of examples shows just how many settings covered throughout this course are actually hyperparameters.*

### 5.2 Component interaction

- Nearly every setting covered in earlier modules from learning rate to weight decay is technically a hyperparameter.
- Learning curves covered next are the primary tool used to evaluate whether chosen hyperparameters are working well.
- Hyperparameter tuning often relies on validation performance covered in an earlier module to compare different choices.

### 5.3 Scalability considerations

Hyperparameter tuning becomes more expensive as models and datasets grow larger since each experiment takes longer to run.

### 5.4 Where it fits in production

Production machine learning teams often run systematic hyperparameter search processes before finalizing a model configuration for deployment.

---

## 6. Examples

### 6.1 Beginner example

This example makes the difference concrete. A small config dictionary holds five hyperparameters and the model built from it has hundreds of parameters that training will learn.

```python
import torch.nn as nn

config = {"hidden_size": 32, "dropout": 0.2, "learning_rate": 0.001, "batch_size": 64, "epochs": 20}

model = nn.Sequential(
    nn.Linear(10, config["hidden_size"]),
    nn.ReLU(),
    nn.Dropout(config["dropout"]),
    nn.Linear(config["hidden_size"], 1),
)

num_params = sum(p.numel() for p in model.parameters())
print("Hyperparameters you chose:", len(config))
print("Parameters training will learn:", num_params)
for name, p in model.named_parameters():
    print(f"  {name}: shape {tuple(p.shape)}")

```

Output:

```text
Hyperparameters you chose: 5
Parameters training will learn: 385
  0.weight: shape (32, 10)
  0.bias: shape (32,)
  3.weight: shape (1, 32)
  3.bias: shape (1,)
```

The 385 parameters are 10 × 32 + 32 for the first layer and 32 + 1 for the second. You never set any of them by hand. Dropout has no parameters at all. The five config values are hyperparameters and you choose every one of them.

### 6.2 Intermediate example

A grid search tries every combination from a small list of values for each hyperparameter and keeps the one with the best validation score. Here it tunes learning rate and batch size for a small network on the two moons dataset from scikit-learn.

```python
import itertools
import torch
import torch.nn as nn
from torch.utils.data import TensorDataset, DataLoader
from sklearn.datasets import make_moons

X, y = make_moons(n_samples=1200, noise=0.25, random_state=0)
X = torch.tensor(X, dtype=torch.float32)
y = torch.tensor(y, dtype=torch.float32).unsqueeze(1)
X_train, y_train = X[:1000], y[:1000]
X_val, y_val = X[1000:], y[1000:]

def train_and_score(lr, batch_size, epochs=20):
    torch.manual_seed(0)
    model = nn.Sequential(nn.Linear(2, 32), nn.ReLU(), nn.Linear(32, 1))
    optimizer = torch.optim.Adam(model.parameters(), lr=lr)
    loader = DataLoader(TensorDataset(X_train, y_train), batch_size=batch_size, shuffle=True)
    for epoch in range(epochs):
        for xb, yb in loader:
            loss = nn.functional.binary_cross_entropy_with_logits(model(xb), yb)
            optimizer.zero_grad()
            loss.backward()
            optimizer.step()
    with torch.no_grad():
        preds = (model(X_val) > 0).float()
    return (preds == y_val).float().mean().item()

results = {}
for lr, batch_size in itertools.product([0.1, 0.01, 0.001], [16, 128]):
    results[(lr, batch_size)] = train_and_score(lr, batch_size)
    print(f"lr {lr:<5} batch {batch_size:>3}: validation accuracy {results[(lr, batch_size)]:.3f}")

best = max(results, key=results.get)
print("Best combination:", best)

```

Output:

```text
lr 0.1   batch  16: validation accuracy 0.970
lr 0.1   batch 128: validation accuracy 0.965
lr 0.01  batch  16: validation accuracy 0.960
lr 0.01  batch 128: validation accuracy 0.960
lr 0.001 batch  16: validation accuracy 0.935
lr 0.001 batch 128: validation accuracy 0.860
Best combination: (0.1, 16)
```

Learning rate clearly matters more than batch size here. A learning rate of 0.001 is too slow for 20 epochs especially with large batches that make fewer updates. Also notice that the top two results differ by 0.005 which is just one of the 200 validation examples. Differences that small are noise so a real search would repeat trials with different seeds before picking a winner.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Large model teams cannot afford many full size trials. A common approach is to tune on small proxy models and transfer the settings. In 2022 researchers from Microsoft and OpenAI published µTransfer which parametrises a model so that the best learning rate and initialisation found on a small model carry over to a much larger one. They used it to tune a 6.7 billion parameter GPT-3 model at a small fraction of its training cost.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that compares learning rates fairly by scoring each one on a held out validation set.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
X = torch.randn(600, 10)
true_w = torch.randn(10, 1)
y = X @ true_w + 0.3 * torch.randn(600, 1)
X_train, y_train = X[:500], y[:500]
X_val, y_val = X[500:], y[500:]

loss_fn = nn.MSELoss()
for lr in [0.1, 0.01, 0.001]:
    torch.manual_seed(1)
    model = nn.Linear(10, 1)
    optimizer = torch.optim.Adam(model.parameters(), lr=lr)
    for epoch in range(50):
        optimizer.zero_grad()
        loss = loss_fn(model(X_train), y_train)
        loss.backward()
        optimizer.step()
    with torch.no_grad():
        val_loss = loss_fn(model(X_val), y_val).item()
    print(f"Learning rate {lr:<5}: train loss {loss.item():.4f}  validation loss {val_loss:.4f}")

```

Output:

```text
Learning rate 0.1  : train loss 0.1278  validation loss 0.1501
Learning rate 0.01 : train loss 7.4815  validation loss 9.0856
Learning rate 0.001: train loss 12.7685  validation loss 15.0196
```

### 7.2 Code explanation

- The data has a real linear pattern plus noise and is split into 500 training and 100 validation examples.
- torch.manual_seed(1) before building each model gives every learning rate the same starting weights so only the hyperparameter changes.
- Each trial builds a fresh model and optimizer. Reusing one model across trials would let later trials start from already trained weights.
- With only 50 steps Adam at 0.001 barely moves the weights. 0.1 reaches a validation loss close to the noise level so it wins this comparison.
- The printed train loss is the loss of the last training step before its update.

### 7.3 Best coding practices

- Change one hyperparameter at a time when possible to clearly understand its individual effect.
- Use a validation set covered in an earlier module to compare hyperparameter choices fairly.
- Keep all hyperparameters in one config object or file instead of scattering numbers through the code.
- Search learning rate and weight decay on a log scale such as 0.1 0.01 0.001 because their effect changes by orders of magnitude.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Optuna and Ray Tune are popular libraries for automated hyperparameter search with smarter samplers than grid search and early stopping of bad trials.
- Scikit-learn provides GridSearchCV and RandomizedSearchCV for classic models.
- KerasTuner provides random search Hyperband and Bayesian optimisation for Keras models.
- Hugging Face Trainer has a hyperparameter_search method that can run Optuna or Ray Tune as its backend.

### 8.2 Frameworks

Most machine learning frameworks either provide or integrate with dedicated hyperparameter tuning tools.

### 8.3 Tools

Experiment tracking tools help organize and compare results across many different hyperparameter combinations.

### 8.4 When to use each

Use manual tuning or a small grid for one or two hyperparameters. Use random search when there are several because random search tries more distinct values of the few that really matter for the same number of trials. Use Optuna or Ray Tune when trials are expensive and you want bad trials stopped early.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Choosing hyperparameters well can dramatically improve model performance.
- Systematic hyperparameter tuning tools make the search process more efficient and reproducible.

### 9.2 Drawbacks

- Hyperparameter tuning can be computationally expensive especially for large models.
- Poor hyperparameter choices can waste significant compute without producing a usable model.

### 9.3 Trade-offs

More thorough hyperparameter tuning generally improves results but costs more compute and time requiring a balance based on available resources.

### 9.4 Common mistakes

- Tuning hyperparameters using the test set instead of a separate validation set covered in an earlier module.
- Changing too many hyperparameters at once making it hard to know which change actually helped.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses a validation set and sometimes automated search tools to systematically tune hyperparameters before final training.

### 10.2 Optimization techniques

Start with well known defaults from similar tasks. For example Adam with a learning rate of 0.001 when training a small network from scratch or AdamW with 0.00002 to 0.00005 when fine tuning a pre trained transformer. Then refine based on validation performance. Search learning rate on a log scale and tune it first because it usually has the largest effect.

### 10.3 Performance recommendations

Prioritize tuning the hyperparameters known to have the largest impact such as learning rate before fine-tuning less impactful ones.

---

## 11. Real Company Usage

### 11.1 Google: Vizier

Google described its internal black box optimisation service Vizier in a 2017 paper. It runs hyperparameter tuning for many teams inside Google and an open source version called OSS Vizier was released in 2022.

### 11.2 Meta: Ax and BoTorch

Meta open sourced Ax and BoTorch in 2019. Ax is an adaptive experimentation platform built on Bayesian optimisation in BoTorch and it is used to tune machine learning models as well as other systems.

### 11.3 Microsoft and OpenAI: µTransfer

The Tensor Programs V paper from Microsoft and OpenAI showed that hyperparameters tuned on a small model can transfer to a large one under the µP parametrisation. Microsoft released the mup library so others can use the same method.

### 11.4 Amazon: SageMaker automatic model tuning

Amazon SageMaker offers automatic model tuning as a managed service. You define the search space and the metric and it runs the trials with Bayesian optimisation random search grid search or Hyperband.

### 11.5 Production architecture

Production machine learning pipelines typically include a dedicated hyperparameter tuning phase before a model is approved for deployment.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Run a small hyperparameter search over learning rate and batch size and identify the best-performing combination.

### 12.2 Step-by-step implementation

1. Choose a small set of values for learning rate and batch size.
2. Train a model for every combination of these values.
3. Record validation performance for each combination.
4. Identify and explain the best-performing hyperparameter combination.

### 12.3 Production-ready approach

A production-ready approach uses a validation set and a systematic search process to choose hyperparameters before committing to a final expensive training run.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is tuning hyperparameters on test set performance which makes the test score optimistic and no longer a fair final evaluation. Another frequent bug is reusing the same model object across trials so later trials start from weights already trained by earlier ones. Build a fresh model and optimizer for every trial and fix the random seed so trials are comparable.

### 13.2 Debugging techniques

If a model underperforms review its hyperparameters against well-known defaults for similar tasks as an early debugging step.

### 13.3 Monitoring

Monitor validation performance across different hyperparameter trials to track which settings are working best.

### 13.4 Logging

Log every hyperparameter value used for each training run making it possible to reproduce and compare results later.

### 13.5 Security

Hyperparameters themselves are not secret but tuning jobs often read config files and launch many training runs on shared clusters. Never load configs with unsafe loaders such as yaml.load without a safe loader and cap the number and size of trials a user can launch so a bad search space cannot burn the whole compute budget.

### 13.6 Cost optimization

Efficient hyperparameter search strategies can significantly reduce the total compute spent finding a good model configuration.

---

## 14. Summary

### 14.1 Key takeaways

- Hyperparameters are settings chosen before training unlike parameters that are learned automatically.
- Nearly every setting covered throughout this course from learning rate to dropout rate is a hyperparameter.
- Systematic tuning using a validation set improves the chances of finding good hyperparameter values.

### 14.2 Important points to remember

- Never tune hyperparameters using the test set.
- Prioritize tuning high-impact hyperparameters like learning rate first.
- The next lesson covers learning curves the primary tool for evaluating hyperparameter choices.

### 14.3 Quick revision

Hyperparameters are settings chosen before training begins covering nearly every configurable aspect discussed throughout this course. The next lesson covers learning curves the tool used to read and interpret the results these hyperparameter choices produce.

