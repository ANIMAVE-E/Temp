# Early Stopping

*AI Engineer › Deep Learning Fundamentals › Regularization Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/early-stopping

The previous lesson covered Optuna which runs many trials to search for good hyperparameters. Early Stopping answers a narrower question inside a single training run: after how many rounds or epochs should training stop? Optuna's pruning feature is the same idea applied to whole trials.

![A validation score improving then stopping halting training automatically](../images/early-stopping/1785842390239-392460072.png)

*This is exactly what early stopping does: it halts training once the validation score stops improving avoiding wasted effort.*

---

## 1. Introduction

### 1.1 What is it?

Early stopping monitors a model's validation performance during training and stops training once that performance stops improving.

It works for any model that is trained in rounds. A round is one boosting iteration for gradient boosted trees or one epoch (one full pass over the training data) for a neural network. Instead of fixing the number of rounds in advance you set a generous upper limit and let the validation score decide where to stop.

### 1.2 Why does it exist?

Training for too long makes a model memorise noise in the training data. The training loss keeps falling but the validation loss bottoms out and starts rising. Early stopping exists to catch that turning point and keep the model from around it.

### 1.3 Why should you learn it?

Early stopping is one of the simplest and most effective ways to prevent overfitting. It also turns the number of rounds from a hyperparameter you must search into one that is found automatically. It is used in nearly every gradient boosting and deep learning training run.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A student who keeps re-reading the same practice questions eventually starts memorizing them instead of actually understanding the material hurting their performance on new questions. Training a model for too long has this same overfitting effect.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team training a large model wants to avoid wasting compute on extra training rounds once performance has already peaked. Early stopping saves both time and the risk of overfitting at once.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without early stopping a model would keep training past its peak performance quietly overfitting the training data while validation performance actually gets worse.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Validation performance | How well the model does on held-out data it was not trained on checked after every round |
| Patience | How many rounds without improvement to tolerate before stopping |
| Min delta (tolerance) | The smallest change that counts as an improvement so tiny random wiggles are ignored |
| Best checkpoint | The saved version of the model from its best-performing round |
| Restore best | Rolling the model back to the best checkpoint after stopping instead of keeping the last round |

### 3.2 Fundamental principles

Early stopping tracks validation performance throughout training and halts once that performance has not improved by at least the minimum delta for patience rounds in a row. It acts as a regulariser. Stopping early keeps the model simpler in the same way a penalty on large weights would.

![Training error continuing to drop validation error starting to rise again and that being the signal to stop](../images/early-stopping/1785752542020-206109678.png)

*This diverging pattern between training and validation error is the classic overfitting signal early stopping watches for.*

### 3.3 Important components

- The validation metric monitored regularly throughout training.
- Patience the number of rounds without improvement tolerated before stopping.
- The best checkpoint ensuring the final model comes from its best round not necessarily the last one.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Check the model's validation performance after every training round.
> - Save a checkpoint whenever performance improves.
> - Count how many consecutive rounds pass without improvement.
> - Stop training once that count reaches the chosen patience value restoring the best checkpoint.

### 4.2 Internal processing

Internally early stopping keeps only a few things: the best validation score so far the round where it happened a copy of the model at that round and a counter of rounds since the last improvement. After each round it compares the new score with the best. If it is better by more than the minimum delta the counter resets. Otherwise the counter goes up and training stops when it reaches the patience value.

### 4.3 Data flow

Validation data flows through the model after every training round producing a score that early stopping compares against the best score seen so far.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Early stopping watches the validation score every round waits a set number of rounds without improvement called the patience and then stops training keeping the best round found.

![Watching validation score every round waiting a set number of rounds without improvement and stopping training while keeping the best round](../images/early-stopping/1785752543431-245179278.png)

*This patience-based waiting period prevents early stopping from quitting too soon on a temporary dip in performance.*

### 5.2 Component interaction

- Early stopping is used with the gradient boosting algorithms from Modules 10 and 11 and with neural networks in the Deep Learning Fundamentals course.
- It works alongside the grid random Bayesian and Optuna searches from this module. A common pattern is to let early stopping choose the number of rounds inside each trial so the search only tunes the other hyperparameters.
- Hyperparameter spaces covered next addresses a different question: what values to search over in the first place.

### 5.3 Scalability considerations

Early stopping saves compute because it avoids running rounds after performance has plateaued. The cost is one validation pass per round. For very large datasets evaluate on a fixed sample or every few rounds to keep that pass cheap.

### 5.4 Where it fits in production

Early stopping is a standard almost universal practice in production training pipelines for any iteratively trained model.

---

## 6. Examples

### 6.1 Beginner example

scikit-learn's HistGradientBoostingClassifier has early stopping built in. Here we allow up to 1,000 rounds and let it carve out 15 percent of the training rows as a validation set with a patience of 20.

```python
from sklearn.datasets import make_classification
from sklearn.model_selection import train_test_split
from sklearn.ensemble import HistGradientBoostingClassifier

X, y = make_classification(n_samples=5000, n_features=20, n_informative=8, flip_y=0.05, random_state=0)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=0)

model = HistGradientBoostingClassifier(
    max_iter=1000,
    learning_rate=0.1,
    early_stopping=True,
    validation_fraction=0.15,
    n_iter_no_change=20,
    random_state=0,
)
model.fit(X_train, y_train)

print("Rounds allowed:", 1000)
print("Rounds actually trained:", model.n_iter_)
print("Test accuracy:", round(model.score(X_test, y_test), 3))
```

```text
Rounds allowed: 1000
Rounds actually trained: 128
Test accuracy: 0.937
```

Training stopped after 128 rounds. Note that this scikit-learn class does not roll back to the best round. It keeps the last 20 rounds as well. XGBoost and Keras behave differently as shown later.

### 6.2 Intermediate example

Neural networks usually need a hand written loop in plain PyTorch. This example trains a deliberately oversized network on 400 rows and stops when the validation loss has not improved for 10 epochs. It then restores the weights from the best epoch.

```python
import copy
import torch
from torch import nn

torch.manual_seed(0)
X = torch.randn(600, 10)
y = (X[:, 0] + 0.5 * X[:, 1] + 0.8 * torch.randn(600) > 0).float().unsqueeze(1)
X_train, y_train = X[:400], y[:400]
X_val, y_val = X[400:], y[400:]

model = nn.Sequential(nn.Linear(10, 256), nn.ReLU(), nn.Linear(256, 256), nn.ReLU(), nn.Linear(256, 1))
optimizer = torch.optim.Adam(model.parameters(), lr=0.01)
loss_fn = nn.BCEWithLogitsLoss()

patience = 10
best_loss = float("inf")
best_state = None
rounds_without_improvement = 0

for epoch in range(1, 501):
    model.train()
    optimizer.zero_grad()
    loss = loss_fn(model(X_train), y_train)
    loss.backward()
    optimizer.step()

    model.eval()
    with torch.no_grad():
        val_loss = loss_fn(model(X_val), y_val).item()

    if val_loss < best_loss - 1e-4:
        best_loss = val_loss
        best_epoch = epoch
        best_state = copy.deepcopy(model.state_dict())
        rounds_without_improvement = 0
    else:
        rounds_without_improvement += 1
        if rounds_without_improvement >= patience:
            print(f"Stopped at epoch {epoch}")
            break

model.load_state_dict(best_state)
print(f"Best epoch: {best_epoch}  best validation loss: {best_loss:.4f}")
print(f"Training loss at the last epoch: {loss.item():.4f}")
```

```text
Stopped at epoch 18
Best epoch: 8  best validation loss: 0.4239
Training loss at the last epoch: 0.3176
```

The training loss kept falling after epoch 8 while the validation loss did not. Without early stopping the model would have kept training for 500 epochs and memorised the training rows.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The XGBoost LightGBM and CatBoost documentation all recommend early stopping on a validation set rather than guessing the number of rounds. In deep learning the Keras EarlyStopping callback and PyTorch Lightning's EarlyStopping callback are standard parts of training scripts.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example on scikit-learn's built-in breast cancer dataset. It trains GradientBoostingClassifier once with a fixed 1,000 rounds and once with early stopping and compares rounds used and test accuracy.

```python
from sklearn.datasets import load_breast_cancer
from sklearn.model_selection import train_test_split
from sklearn.ensemble import GradientBoostingClassifier

X, y = load_breast_cancer(return_X_y=True)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.25, stratify=y, random_state=42)

settings = {
    "Fixed 1000 rounds": GradientBoostingClassifier(n_estimators=1000, random_state=42),
    "Early stopping": GradientBoostingClassifier(
        n_estimators=1000,
        validation_fraction=0.2,
        n_iter_no_change=10,
        tol=1e-4,
        random_state=42,
    ),
}

for name, model in settings.items():
    model.fit(X_train, y_train)
    print(f"{name:<18} rounds used: {model.n_estimators_:>4}  test accuracy: {model.score(X_test, y_test):.3f}")
```

```text
Fixed 1000 rounds  rounds used: 1000  test accuracy: 0.958
Early stopping     rounds used:  130  test accuracy: 0.951
```

Early stopping used about one eighth of the rounds for almost the same accuracy. The small difference here comes from two things. The early stopped model trained on 20 percent fewer rows because they were held back for validation. And on only 143 test rows one prediction changes accuracy by 0.007.

### 7.2 Code explanation

- n_iter_no_change=10 turns early stopping on and sets the patience.
- validation_fraction=0.2 holds back 20 percent of the training rows to measure validation loss after every round.
- tol=1e-4 is the minimum delta. Smaller changes do not count as an improvement.
- n_estimators_ reports how many rounds were actually fitted.
- The test set is never used for stopping. That keeps the final test accuracy an honest estimate.

### 7.3 Best coding practices

- Monitor a held-out validation set never the training set.
- Keep a separate test set. The validation score at the stopping point is slightly optimistic because it was used to choose that point.
- Pick patience with the noise of the metric in mind. 10 to 50 rounds is common for boosting and 5 to 20 epochs for neural networks.
- After choosing the number of rounds you may retrain on all the data for that number of rounds.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- XGBoost LightGBM and CatBoost provide built-in early stopping on an eval_set.
- scikit-learn's GradientBoosting and HistGradientBoosting estimators and SGD and MLP models have n_iter_no_change and validation_fraction parameters.
- Keras provides the EarlyStopping callback. Set restore_best_weights=True because it defaults to False.
- Core PyTorch has no early stopping callback. You write the loop yourself as in 6.2 or use PyTorch Lightning's EarlyStopping callback.

For reference this is how the same idea looks in XGBoost 2.x and later where early_stopping_rounds is a constructor argument. Older code passed it to fit() which no longer works. After early stopping predict and score use the best round automatically.

```python
import xgboost as xgb
from sklearn.datasets import load_breast_cancer
from sklearn.model_selection import train_test_split

X, y = load_breast_cancer(return_X_y=True)
X_train, X_rest, y_train, y_rest = train_test_split(X, y, test_size=0.4, stratify=y, random_state=42)
X_val, X_test, y_val, y_test = train_test_split(X_rest, y_rest, test_size=0.5, stratify=y_rest, random_state=42)

model = xgb.XGBClassifier(
    n_estimators=1000,
    learning_rate=0.05,
    eval_metric="logloss",
    early_stopping_rounds=50,
)
model.fit(X_train, y_train, eval_set=[(X_val, y_val)], verbose=False)

print("Best round:", model.best_iteration)
print("Best validation logloss:", round(model.best_score, 4))
print("Test accuracy:", round(model.score(X_test, y_test), 3))
```

### 8.2 Frameworks

Most training frameworks expose the same three settings: the metric to monitor the patience and the minimum delta. Read the defaults carefully. Some restore the best round and some keep the last.

### 8.3 Tools

Training monitoring dashboards commonly plot training and validation curves side by side making the right moment to stop easy to see visually.

### 8.4 When to use each

Use early stopping for any iteratively trained model like gradient boosting or neural networks whenever overfitting from too much training is a concern.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Prevents overfitting by stopping training at the right moment.
- Saves compute by avoiding unnecessary extra training rounds.

### 9.2 Drawbacks

- Requires a separate validation set using up some data that could otherwise be used for training.
- A poorly chosen patience value can stop training too early or too late.

### 9.3 Trade-offs

Early stopping protects against overfitting and saves compute. But it trades away a portion of training data for the validation set needed to monitor performance.

### 9.4 Common mistakes

- Monitoring training performance instead of validation performance which defeats the entire purpose of early stopping.
- Setting patience far too low and stopping before the model has truly converged.
- Reporting the validation score used for stopping as the final result instead of scoring a separate test set.

---

## 10. Best Practices

### 10.1 Industry standards

Use early stopping by default for any iteratively trained model monitoring a genuinely held-out validation set.

### 10.2 Optimization techniques

Tune the patience value based on how noisy the validation metric tends to be for your specific problem.

### 10.3 Performance recommendations

Restore the best checkpoint found during training rather than keeping whatever model exists at the final round. Check whether your library does this for you. Keras needs restore_best_weights=True and scikit-learn's gradient boosting keeps the last fitted round.

---

## 11. Real Company Usage

### 11.1 XGBoost and LightGBM

The official XGBoost and LightGBM documentation both describe early stopping on a validation set as the standard way to choose the number of boosting rounds.

### 11.2 Keras

Keras (developed at Google) ships an EarlyStopping callback with monitor patience min_delta and restore_best_weights options. It is one of the most widely used callbacks in Keras training code.

### 11.3 PyTorch Lightning

PyTorch Lightning includes an EarlyStopping callback that watches a logged validation metric. It is the usual way to add early stopping to PyTorch training without writing the loop yourself.

### 11.4 Optuna pruning

Optuna applies the same idea at the level of whole trials. Its pruners such as MedianPruner stop unpromising trials early based on their intermediate validation scores.

### 11.5 Production architecture

Production training pipelines almost universally include early stopping as a default safeguard against overfitting and wasted compute.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a gradient boosting model both with and without early stopping comparing their validation performance and total training time.

### 12.2 Step-by-step implementation

1. Load a classification dataset and split it into training and validation sets.
2. Train a model for a large fixed number of rounds without early stopping.
3. Train the same model with early stopping enabled.
4. Compare validation performance and total rounds used between the two.

### 12.3 Production-ready approach

A production-ready approach uses early stopping by default for any iteratively trained model saving both compute and protecting against overfitting.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is accidentally monitoring training performance instead of validation performance. Training loss almost always keeps improving so early stopping never triggers.

### 13.2 Debugging techniques

If a model stops far too early try increasing the patience value since the validation metric may just be temporarily noisy.

### 13.3 Monitoring

Plot training and validation curves together during development to visually confirm early stopping is triggering at a sensible point.

### 13.4 Logging

Log the round at which early stopping triggered and the corresponding best validation score for every training run.

### 13.5 Security

Early stopping adds no security risk of its own. Do not let the validation set leak into training through shared preprocessing such as a scaler fitted on all the data because that makes the stopping point look better than it really is.

### 13.6 Cost optimization

Early stopping directly reduces training cost by cutting off unnecessary extra rounds once performance has plateaued.

---

## 14. Summary

### 14.1 Key takeaways

- Early stopping halts training once validation performance stops improving.
- It prevents overfitting and saves compute at the same time.
- It requires monitoring a genuinely held-out validation set.

### 14.2 Important points to remember

- Always monitor validation performance never training performance.
- Choose a sensible patience value and minimum delta for your problem.
- Restore the best checkpoint and know whether your library does it for you.
- Report final performance on a separate test set.

### 14.3 Quick revision

Early stopping monitors validation performance and halts training at the right moment preventing overfitting while saving compute. The next lesson covers hyperparameter spaces that addresses a different question entirely: what values to search over in the first place.

