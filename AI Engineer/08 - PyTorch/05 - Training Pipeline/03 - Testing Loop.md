# Testing Loop

*AI Engineer › PyTorch › Training Pipeline* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/testing-loop

The previous lesson covered the validation loop that is checked again and again during training. This lesson covers the testing loop. It runs once after every training and tuning decision is final. It uses data the model has never touched in any way.

![Fully trained model tuned using validation results testing loop running it once on data never touched before resulting in final unbiased estimate of real-world performance](../images/testing-loop/1785934748180-38817826.png)

*This is exactly what a testing loop does: giving a model one final completely honest check on data it has never influenced any decision with.*

---

## 1. Introduction

### 1.1 What is it?

A testing loop runs a fully trained and tuned model once on a held-out test set. That data was never used for training and never used for any tuning decision. The result is the final honest performance estimate that you report.

### 1.2 Why does it exist?

Every time you pick a learning rate or an epoch or an architecture because it scored better on validation data you leak a little information from the validation set into the model. After many such choices the validation score becomes optimistic. A test set that played no part in any decision does not have that bias.

### 1.3 Why should you learn it?

This builds directly on the validation loop covered in the previous lesson adding the final one-time honest check that comes only after every other decision is already made.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A driving instructor evaluates a student using practice routes throughout lessons but the actual licensing exam uses a route the student has genuinely never seen. A testing loop gives a model that same final genuinely unseen exam.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team repeatedly tuned their model based on validation performance and validation scores kept improving but they had never checked a truly held-out test set. Running a final testing loop revealed the real performance was noticeably lower than validation suggested since months of tuning decisions had subtly overfit to the validation set itself.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The validation loop covered in the previous lesson gets checked repeatedly and influences tuning decisions. A testing loop instead runs exactly once after every decision is already made useful for a genuinely unbiased final performance number.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Test set | Data completely held out from both training and any tuning decision |
| Data leakage | Any unintended influence of test data on training or tuning decisions |
| Final metrics | The performance numbers computed from the one-time test run reported as the honest result |

### 3.2 Fundamental principles

A validation loop covered earlier gets checked repeatedly and influences tuning decisions. A testing loop instead runs exactly once after every decision is already made.

The code of a testing loop is almost the same as a validation loop. The model is in eval mode. Gradients are off. Loss and metrics are averaged over every example. What makes it a testing loop is the discipline around it. The test set is split off before any training starts. Nobody looks at its numbers during development. It is evaluated once on the final chosen model. In time-based problems such as sales or fraud the test set should be the most recent period. That copies how the model will be used in real life.

| Split | Used for | How often it is looked at | Typical share |
|---|---|---|---|
| Training set | Fitting the weights | Every step | 60 to 80 percent |
| Validation set | Choosing hyperparameters and the best epoch | Every epoch or every N steps | 10 to 20 percent |
| Test set | Final unbiased estimate of real-world performance | Once at the very end | 10 to 20 percent |

![Validation loop covered earlier checked repeatedly influencing tuning decisions compared with testing loop run exactly once after every decision is already made](../images/testing-loop/1785934750599-939223980.png)

*This comparison shows exactly why a testing loop is different: it avoids the subtle bias that repeated validation checks can introduce.*

### 3.3 Important components

- The test set held out completely from both training and every tuning decision.
- The single evaluation run performed only once after the model is finalized.
- Final metrics the honest performance numbers this one run produces.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Finish training and all tuning decisions completely.
> - Load the completely held-out test set.
> - Run the model once in evaluation mode with no gradient tracking.
> - Final test metrics are reported as the honest performance estimate.

### 4.2 Internal processing

You finish training and tuning completely load the held-out test set run the model once in evaluation mode and the final metrics are then reported as the honest performance estimate.

![Finishing training and all tuning decisions completely loading the completely held-out test set running the model once in evaluation mode with no gradient tracking final test metrics reported as the honest performance estimate](../images/testing-loop/1785934754132-302959764.png)

*This flow is exactly the practical process behind running a proper unbiased testing loop.*

### 4.3 Data flow

Data flows through the testing loop in one pass. The test DataLoader yields batches with no shuffling. Each batch goes through a forward pass with no gradients. Loss is summed with each batch weighted by its size. Predictions are compared with labels to count correct answers or to build a confusion matrix. At the end the totals are divided by the number of test examples. Those final numbers are written to the experiment log and the model card. They are the figures a deployment decision is based on.

![Why a separate testing loop matters beyond validation including avoiding the bias of repeated decisions made using validation data giving the most honest possible real-world performance estimate and confirming a model is genuinely ready before deployment](../images/testing-loop/1785934756142-375789746.png)

*Recognizing these benefits together is exactly what a developer needs to see why a genuinely untouched test set is worth protecting so carefully.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A finished model needing a final trustworthy performance check has a testing loop run once on data never used in training or tuning. Final metrics are computed and reported as the true estimate informing a deployment decision based on honest unbiased results.

![A finished model needing a final trustworthy performance check testing loop running once on data never used in training or tuning final metrics computed and reported as the true estimate deployment decision made based on honest unbiased results](../images/testing-loop/1785934758013-810619102.png)

*This end-to-end view is exactly how a testing loop fits into a real project as the final gate before a deployment decision.*

### 5.2 Component interaction

- The next lesson covers saving checkpoints preserving a model's progress during long training runs.
- This builds directly on the validation loop covered in the previous lesson.
- It also connects to model inference covered in the Model Saving & Deployment module that represents the same kind of no-gradient evaluation-mode execution used in testing.

### 5.3 Scalability considerations

A testing loop runs only once so its cost is negligible compared to the full training process regardless of model size.

### 5.4 Where it fits in production

Every production model should pass through a final testing loop on a genuinely untouched test set before being approved for deployment.

---

## 6. Examples

### 6.1 Beginner example

The first example trains a small classifier on 200 points and then runs a single testing pass on 100 points it never saw. It reports test accuracy.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
x = torch.randn(300, 2)
y = (x[:, 0] * x[:, 1] > 0).long()
noise = torch.rand(300) < 0.05
y[noise] = 1 - y[noise]
x_train, y_train = x[:200], y[:200]
x_test, y_test = x[200:], y[200:]

model = nn.Sequential(nn.Linear(2, 16), nn.ReLU(), nn.Linear(16, 2))
optimizer = torch.optim.Adam(model.parameters(), lr=0.05)
loss_fn = nn.CrossEntropyLoss()

for step in range(200):
    optimizer.zero_grad()
    loss_fn(model(x_train), y_train).backward()
    optimizer.step()

model.eval()
with torch.no_grad():
    predictions = model(x_test).argmax(dim=1)
accuracy = (predictions == y_test).float().mean().item()
print(f"test examples: {len(y_test)}")
print(f"test accuracy: {accuracy:.3f}")
```

Output:

```text
test examples: 100
test accuracy: 0.940
```

Five percent of labels were flipped on purpose. So 0.94 is close to the best any model could reach on this data. Notice that the test points were split off before training began and were used only in the final block.

### 6.2 Intermediate example

The second example shows why the test set must stay untouched. The labels are pure coin flips so no model can truly beat 50 percent. Yet if you try 300 random models and keep the one with the best validation score that score looks impressive.

```python
import torch

torch.manual_seed(7)
x_val, y_val = torch.randn(100, 20), torch.randint(0, 2, (100,))
x_test, y_test = torch.randn(1000, 20), torch.randint(0, 2, (1000,))


def accuracy(w, x, y):
    return ((x @ w > 0).long() == y).float().mean().item()


candidates = [torch.randn(20) for _ in range(300)]
val_scores = [accuracy(w, x_val, y_val) for w in candidates]
best = max(range(len(candidates)), key=lambda i: val_scores[i])

print(f"best validation accuracy out of 300 tries: {val_scores[best]:.3f}")
print(f"same model on the untouched test set:      {accuracy(candidates[best], x_test, y_test):.3f}")
```

Output:

```text
best validation accuracy out of 300 tries: 0.650
same model on the untouched test set:      0.492
```

The chosen model reached 65 percent on the 100 validation examples only because it was picked out of 300 tries. On the 1000 untouched test examples it falls back to about 49 percent which is chance. The same thing happens in a milder form when a team tunes many hyperparameters against one validation set. Only an untouched test set exposes it.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team finalizes a fraud detection model after months of validation-guided tuning then runs one final testing loop on a completely untouched test set to confirm real-world performance before approving the model for production deployment.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete pipeline. It splits the data three ways with random_split. It trains with validation after every epoch and keeps the best weights. Then it runs the testing loop exactly once on the best model.

```python
import copy
import torch
import torch.nn as nn
from torch.utils.data import TensorDataset, DataLoader, random_split


def evaluate(model, dataloader, loss_fn):
    model.eval()
    total_loss, correct, count = 0.0, 0, 0
    with torch.no_grad():
        for x_batch, y_batch in dataloader:
            logits = model(x_batch)
            total_loss += loss_fn(logits, y_batch).item() * x_batch.size(0)
            correct += (logits.argmax(dim=1) == y_batch).sum().item()
            count += x_batch.size(0)
    return total_loss / count, correct / count


if __name__ == "__main__":
    torch.manual_seed(0)
    x = torch.randn(1000, 8)
    y = (x[:, :3].sum(dim=1) > 0).long()
    full = TensorDataset(x, y)
    train_set, val_set, test_set = random_split(full, [700, 150, 150], generator=torch.Generator().manual_seed(0))

    train_loader = DataLoader(train_set, batch_size=32, shuffle=True)
    val_loader = DataLoader(val_set, batch_size=150)
    test_loader = DataLoader(test_set, batch_size=150)

    model = nn.Sequential(nn.Linear(8, 32), nn.ReLU(), nn.Linear(32, 2))
    loss_fn = nn.CrossEntropyLoss()
    optimizer = torch.optim.Adam(model.parameters(), lr=0.01)

    best_val_loss, best_state = float("inf"), None
    for epoch in range(10):
        model.train()
        for x_batch, y_batch in train_loader:
            optimizer.zero_grad()
            loss_fn(model(x_batch), y_batch).backward()
            optimizer.step()
        val_loss, val_acc = evaluate(model, val_loader, loss_fn)
        if val_loss < best_val_loss:
            best_val_loss, best_val_acc = val_loss, val_acc
            best_state = copy.deepcopy(model.state_dict())

    model.load_state_dict(best_state)
    test_loss, test_acc = evaluate(model, test_loader, loss_fn)
    print(f"best validation: loss {best_val_loss:.4f}  accuracy {best_val_acc:.3f}")
    print(f"final test (run once): loss {test_loss:.4f}  accuracy {test_acc:.3f}")
```

Output:

```text
best validation: loss 0.0661  accuracy 0.960
final test (run once): loss 0.0396  accuracy 0.993
```

### 7.2 Code explanation

- random_split with a seeded generator splits the data into training validation and test sets before any training happens.
- evaluate is shared by validation and testing. It uses eval mode and no_grad and weights each batch by its size.
- During training only the validation score decides which weights to keep. copy.deepcopy stores the best state_dict in memory.
- The test set is touched in one place only. That is the final call after the best weights are loaded.
- Test accuracy here is slightly higher than validation accuracy. With 150 examples per split a difference of a few points is normal sampling noise and is not a bug.

### 7.3 Best coding practices

- Split off the test set first and never look at its results until training and tuning are completely finished.
- Run the testing loop once on the final model and report that number as the result.
- Fix the random seed for the split and save the test example ids so the same test set can be reused for a fair comparison with a future model.
- Report more than one metric (for example accuracy precision and recall) along with the test set size so readers can judge how reliable the number is.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing eval mode and no_grad for the loop and torch.utils.data.random_split for a seeded three-way split.
- scikit-learn providing train_test_split (call it twice to get three sets) and metrics such as classification_report and confusion_matrix for the final report.
- Hugging Face Trainer providing trainer.predict or trainer.evaluate with metric_key_prefix set to "test" for a final test pass that is logged separately from validation.

### 8.2 Frameworks

Model governance frameworks in regulated industries often formally require documented one-time test set results before approving a model for deployment.

### 8.3 Tools

Experiment tracking tools commonly record final test metrics separately from validation metrics clearly marking them as the honest final result.

### 8.4 When to use each

Use validation repeatedly throughout training to guide tuning decisions and testing exactly once at the very end for the final honest number.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A testing loop avoids the bias of repeated decisions made using validation data.
- It gives the most honest possible estimate of how a model will perform in the real world.

### 9.2 Drawbacks

- Once you have made a decision based on test results the test set is no longer unbiased. A fresh test set is then needed for an honest check.
- A test set that is too small gives a noisy final estimate. With 100 examples one wrong answer moves accuracy by a full percentage point.

### 9.3 Trade-offs

A testing loop trades the ability to iterate freely as with validation for a genuinely trustworthy one-time final performance number.

### 9.4 Common mistakes

- Checking test set performance repeatedly during development defeating the entire purpose of keeping it untouched.
- Making a tuning decision based on test set results silently reintroducing the same bias validation was meant to avoid.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice keeps the test set strictly untouched until training and tuning are entirely finished running it exactly once.

### 10.2 Optimization techniques

Make the test set large enough to give a statistically reliable final estimate especially for a model with real-world consequences.

### 10.3 Performance recommendations

Document and report the final test metrics clearly distinguishing them explicitly from validation metrics seen during development.

---

## 11. Real Company Usage

### 11.1 Kaggle private leaderboard

Kaggle competitions score submissions on hidden test data. Only part of it feeds the public leaderboard during the contest. The final ranking uses the private part that nobody sees until the end. This is a testing loop at competition scale and it regularly reshuffles teams that overfit the public score.

### 11.2 ImageNet challenge

The ImageNet Large Scale Visual Recognition Challenge never released the labels of its test images. Teams uploaded predictions to an evaluation server with a limit on submissions. In 2015 a team was disqualified for creating extra accounts to submit far more often than allowed. That is effectively tuning on the test set.

### 11.3 GLUE and SuperGLUE

The GLUE and SuperGLUE language benchmarks also keep test labels private. Researchers send predictions to the benchmark website which returns scores and limits how often a team can submit.

### 11.4 LLM benchmark contamination

Public benchmark questions sometimes end up in the web text used to pretrain large language models. When that happens the model has effectively seen the test set and its score is inflated. Model reports now often include contamination checks and teams build private held-out sets for this reason.

### 11.5 scikit-learn workflow

The scikit-learn user guide recommends holding out a test set with train_test_split and doing all model selection with cross-validation on the remaining data. The test score is computed only at the end.

### 11.6 Time-based splits

In forecasting and fraud detection teams commonly use the most recent weeks or months as the test set. A random split would let the model learn from the future and give a number that cannot be repeated in production.

### 11.7 Production architecture

A typical production architecture formally gates model deployment behind a documented one-time testing loop result ensuring the reported performance is genuinely trustworthy.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Split a sample dataset into training validation and test sets and run a proper testing loop only at the very end.

### 12.2 Step-by-step implementation

1. Split a sample dataset into three separate sets: training validation and test.
2. Train a small model using only training and validation data to guide any decisions.
3. After training is completely finished run the testing loop exactly once on the test set.
4. Discuss why checking the test set earlier would have compromised the final result.

### 12.3 Production-ready approach

A production-ready approach keeps the test set strictly untouched runs it exactly once and documents the result clearly as the final honest performance number.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is accidentally including test set data in a training or validation split silently leaking information and inflating reported performance.

### 13.2 Debugging techniques

When final test performance looks suspiciously good check carefully for any overlap between the test set and the training or validation data.

### 13.3 Monitoring

Monitor real-world production performance after deployment comparing it against the final test metrics to confirm they genuinely matched.

### 13.4 Logging

Log the final test metrics clearly and permanently forming the documented trustworthy record of a model's expected performance.

### 13.5 Security

Ensure the test set is stored and accessed with strict controls preventing any accidental exposure that could compromise its integrity.

### 13.6 Cost optimization

A proper testing loop run only once avoids the wasted cost of deploying a model whose real performance was never honestly verified.

---

## 14. Summary

### 14.1 Key takeaways

- A testing loop runs a finished model exactly once on completely untouched data.
- It avoids the subtle bias repeated validation checks can introduce over time.
- It gives the most honest possible performance estimate before deployment.

### 14.2 Important points to remember

- Never check the test set until training and tuning are completely finished.
- Run the testing loop exactly once and treat its result as final.
- The next lesson covers saving checkpoints preserving a model's progress during long training runs.

### 14.3 Quick revision

A testing loop runs a finished model exactly once on completely untouched data giving the most honest possible performance estimate before deployment. The next lesson covers saving checkpoints preserving a model's progress during long training runs.

