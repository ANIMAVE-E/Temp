# Deep Learning Workflow

*AI Engineer › Deep Learning Fundamentals › Introduction to Deep Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/deep-learning-workflow

The previous lesson showcased the incredible breadth of deep learning applications. This lesson covers the concrete repeatable workflow used to actually build any of them from raw data through to a deployed working model.

![Data architecture design training evaluation and deployment in sequence](../images/deep-learning-workflow/1785842769439-953099229.png)

*This is exactly the standard deep learning workflow the stages a project moves through from raw data to a deployed model.*

---

## 1. Introduction

### 1.1 What is it?

The deep learning workflow is the repeatable sequence of steps used to build any deep learning project: define the problem and metric then prepare and split the data then build a model then train it while watching validation results then test it once on held out data and finally deploy and monitor it.

| Stage | What you do | Typical output |
|---|---|---|
| 1. Define the problem | Decide the input and output and the metric that matters such as accuracy or recall | A clear task and a target number |
| 2. Prepare data | Collect and clean and label data and split it into train and validation and test sets | Three datasets that do not overlap |
| 3. Build a baseline | Start with a simple model or a pretrained model | A first score to beat |
| 4. Train | Feed mini batches and update weights with a loss function and an optimizer | Trained weights and a loss curve |
| 5. Validate and tune | Check validation results each epoch and adjust learning rate or size or data | The best model on validation data |
| 6. Test | Measure the final model once on the untouched test set | An honest estimate of real performance |
| 7. Deploy and monitor | Save the model and serve it and watch live performance | A running model and alerts |

### 1.2 Why does it exist?

Without a clear process building a deep learning model can feel overwhelming and unstructured. This workflow exists to break the process into manageable well-understood stages.

### 1.3 Why should you learn it?

This workflow is the backbone every specific technique covered throughout the rest of this course fits into giving you a mental map of the whole journey.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Building a house follows a general process laying the foundation framing the structure adding utilities and finishing the interior regardless of the house's specific style. Deep learning projects follow this same kind of general staged process.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team starting their first deep learning project wants a clear roadmap of what steps to follow rather than feeling lost about where to even begin. This workflow provides exactly that roadmap.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a clear workflow teams risk skipping important steps like proper evaluation or getting stuck without a sense of what comes next in their project.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Data preparation | Collecting and cleaning and formatting data for training |
| Train validation test split | Three separate sets: train to learn weights and validation to choose settings and test for one final honest score |
| Mini batch | A small group of examples such as 64 used for one weight update |
| Epoch | One full pass over the training data |
| Loss function | A number measuring how wrong the predictions are. Training tries to lower it |
| Optimizer | The algorithm such as Adam that updates the weights using the gradients |
| Evaluation | Measuring how well the trained model performs on data it did not train on |

### 3.2 Fundamental principles

Every deep learning project moves through the same general stages: preparing data designing and training a network evaluating results and eventually deploying the finished model.

![Collecting and preparing data designing and training a network evaluating and tuning the model and deploying and monitoring](../images/deep-learning-workflow/1785756082775-277293721.png)

*This four-stage chain represents the complete journey any deep learning project follows regardless of its specific application.*

### 3.3 Important components

- Data preparation gathering and formatting the raw material training depends on.
- Training the process of teaching the network from that prepared data.
- Evaluation and deployment confirming quality and putting the model to real use.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define the task and the metric and collect a relevant dataset.
> - Split it into train and validation and test sets and normalise using statistics from the training set only.
> - Build a simple baseline network and check it can overfit one small batch.
> - Train in mini batches for several epochs and check validation accuracy as you go.
> - Tune settings using validation results and retrain.
> - Measure the chosen model once on the test set then save and deploy it.

### 4.2 Internal processing

Inside training the same loop repeats for every mini batch: forward pass to get predictions then the loss then backward pass to get gradients then an optimizer step to update the weights. Between epochs the model is switched to evaluation mode and scored on the validation set. When validation results stop improving or start to fall while training loss keeps dropping the model is overfitting and you loop back to adjust data or model size or regularisation.

### 4.3 Data flow

Raw data is cleaned and split. Training batches flow through the network forward and gradients flow backward. Validation data only flows forward to give a score. Test data is touched once at the end. The saved weights flow into deployment where new inputs get the same preprocessing as training.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A first attempt rarely works perfectly. Teams loop back adjust and retrain repeatedly achieving steady improvement through this repeated iteration rather than a single perfect attempt.

![A first attempt rarely working perfectly looping back to adjust and retrain and steady improvement through repeated iteration](../images/deep-learning-workflow/1785756084287-866935028.png)

*This iterative non-linear reality is an essential part of the workflow that beginners often underestimate.*

### 5.2 Component interaction

- This workflow puts into practice the applications covered in the previous lesson.
- It reuses the train and test splitting and evaluation metrics and hyperparameter tuning from the classical ML course.
- Types of deep learning problems covered next describes the kinds of tasks this workflow gets applied to.

### 5.3 Scalability considerations

This workflow scales from a small personal project to a massive team-based production system with the same fundamental stages applying at every scale.

### 5.4 Where it fits in production

This general workflow is the conceptual backbone that production MLOps practices covered in the classical ML course automate and formalize.

---

## 6. Examples

### 6.1 Beginner example

Section 7.1 walks through the full workflow on the scikit-learn digits dataset of 1,797 small 8 by 8 handwritten digit images. It splits the data and normalises it and trains in mini batches and checks validation accuracy and measures test accuracy once and then saves and reloads the model as a simple deployment step.

### 6.2 Intermediate example

A key debugging step before a long training run is to check that the model can overfit one tiny batch. If it cannot drive the loss close to zero on 32 examples there is a bug in the data or the model or the training loop.

```python
import torch
from torch import nn
from sklearn.datasets import load_digits

torch.manual_seed(0)

digits = load_digits()
xb = torch.tensor(digits.data[:32] / 16.0, dtype=torch.float32)
yb = torch.tensor(digits.target[:32])

model = nn.Sequential(nn.Linear(64, 64), nn.ReLU(), nn.Linear(64, 10))
loss_fn = nn.CrossEntropyLoss()
optimizer = torch.optim.Adam(model.parameters(), lr=1e-2)

for step in range(201):
    optimizer.zero_grad()
    loss = loss_fn(model(xb), yb)
    loss.backward()
    optimizer.step()
    if step % 50 == 0:
        print(f"step {step}: loss {loss.item():.4f}")

```

Output:

```text
step 0: loss 2.3070
step 50: loss 0.0020
step 100: loss 0.0008
step 150: loss 0.0006
step 200: loss 0.0004
```

Notice the starting loss is about 2.30 which is ln(10). A model that guesses evenly among 10 classes should start there so this also confirms the output layer and loss are wired correctly. The loss then falls close to zero so the pipeline works and it is safe to train on the full dataset.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Andrej Karpathy's widely read 2019 post A Recipe for Training Neural Networks describes this same workflow in practice: first become one with the data then set up an end to end skeleton with a simple baseline then overfit and then regularise and tune. It stresses that most failures come from silent bugs that a careful step by step workflow catches.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete PyTorch workflow on real data. It covers splitting and normalising and mini batch training and validation and a final test score and saving and reloading the model.

```python
import torch
from torch import nn
from torch.utils.data import DataLoader, TensorDataset
from sklearn.datasets import load_digits
from sklearn.model_selection import train_test_split

torch.manual_seed(0)

digits = load_digits()
X = digits.data.astype("float32")
y = digits.target
X_train, X_temp, y_train, y_temp = train_test_split(X, y, test_size=0.3, random_state=0, stratify=y)
X_val, X_test, y_val, y_test = train_test_split(X_temp, y_temp, test_size=0.5, random_state=0, stratify=y_temp)

mean, std = X_train.mean(), X_train.std()


def to_tensors(features, labels):
    return torch.tensor((features - mean) / std), torch.tensor(labels)


train_ds = TensorDataset(*to_tensors(X_train, y_train))
X_val_t, y_val_t = to_tensors(X_val, y_val)
X_test_t, y_test_t = to_tensors(X_test, y_test)
train_loader = DataLoader(train_ds, batch_size=64, shuffle=True)

model = nn.Sequential(nn.Linear(64, 64), nn.ReLU(), nn.Linear(64, 10))
loss_fn = nn.CrossEntropyLoss()
optimizer = torch.optim.Adam(model.parameters(), lr=1e-3)


def accuracy(features, labels):
    model.eval()
    with torch.no_grad():
        return (model(features).argmax(dim=1) == labels).float().mean().item()


for epoch in range(1, 16):
    model.train()
    for xb, yb in train_loader:
        optimizer.zero_grad()
        loss = loss_fn(model(xb), yb)
        loss.backward()
        optimizer.step()
    if epoch % 5 == 0:
        print(f"epoch {epoch}: last batch loss {loss.item():.3f} val accuracy {accuracy(X_val_t, y_val_t):.3f}")

print(f"test accuracy: {accuracy(X_test_t, y_test_t):.3f}")

torch.save(model.state_dict(), "digits_model.pt")
deployed = nn.Sequential(nn.Linear(64, 64), nn.ReLU(), nn.Linear(64, 10))
deployed.load_state_dict(torch.load("digits_model.pt"))
deployed.eval()
with torch.no_grad():
    print("prediction for first test image:", deployed(X_test_t[:1]).argmax(dim=1).item(), "true label:", y_test[0])

```

Output:

```text
epoch 5: last batch loss 0.410 val accuracy 0.896
epoch 10: last batch loss 0.178 val accuracy 0.952
epoch 15: last batch loss 0.113 val accuracy 0.967
test accuracy: 0.959
prediction for first test image: 4 true label: 4
```

### 7.2 Code explanation

- The data is split 70 15 15 into train and validation and test sets. The mean and standard deviation come from the training set only so no information leaks from validation or test data.
- DataLoader with batch_size=64 and shuffle=True gives a fresh order of mini batches each epoch.
- model.train() and model.eval() switch layers like dropout between training and inference behaviour. torch.no_grad() skips gradient tracking during evaluation.
- Validation accuracy is printed every 5 epochs to watch progress. The test set is used only once at the end.
- torch.save(model.state_dict()) stores the weights. Loading them into a fresh model of the same shape and predicting is the simplest form of deployment.

### 7.3 Best coding practices

- Always evaluate on data separate from training even in a quick example like this.
- Treat each workflow stage as its own well-tested unit making it easy to loop back and adjust just one piece.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch for models and training with torch.utils.data for datasets and data loaders.
- scikit-learn for splitting data and computing evaluation metrics shared with classical machine learning.
- PyTorch Lightning and Hugging Face Accelerate which remove boilerplate from training loops.
- TensorBoard and Weights & Biases and MLflow for tracking loss curves and experiments.

### 8.2 Frameworks

Every major deep learning framework is organized around supporting this same general data-train-evaluate-deploy workflow.

### 8.3 Tools

Experiment tracking and MLOps tools covered in the classical ML course formalize and automate this workflow at production scale.

### 8.4 When to use each

Follow this general workflow for any deep learning project adjusting the specific techniques within each stage to fit the problem's domain.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides a clear repeatable structure for approaching any deep learning project.
- Applies consistently across every domain and application covered in the previous lesson.

### 9.2 Drawbacks

- The reality is rarely as linear as the workflow diagram suggests requiring frequent iteration.
- Following the workflow does not guarantee success without genuine expertise in each stage.

### 9.3 Trade-offs

This workflow provides essential structure and a clear mental map. But it trades away some nuance since real projects rarely move through these stages in a perfectly straight line.

### 9.4 Common mistakes

- Skipping the evaluation stage and assuming a model works well without properly checking.
- Treating the workflow as strictly linear rather than expecting to loop back and iterate.

---

## 10. Best Practices

### 10.1 Industry standards

Follow this general workflow structure for any new deep learning project adapting specific techniques to the problem at hand.

### 10.2 Optimization techniques

Expect and plan for iteration treating the first pass through the workflow as a starting point not a final result.

### 10.3 Performance recommendations

Invest proportionally more time in the data preparation stage since data quality often has the biggest impact on final results.

---

## 11. Real Company Usage

### 11.1 Google

Google's Rules of Machine Learning guide by Martin Zinkevich advises starting with a simple model and getting the pipeline right end to end before adding complexity which is the baseline first step of this workflow.

### 11.2 OpenAI

OpenAI's GPT-4 technical report (2023) describes building infrastructure that let them predict the final model's loss from much smaller training runs. That is the start small then scale step of the workflow at very large scale.

### 11.3 Meta

Meta's PyTorch team publishes official tutorials that teach this exact loop: datasets and data loaders and a model and a loss and an optimizer and a train and test loop.

### 11.4 Netflix

Netflix's 2021 deep learning recommender case study notes that offline metrics did not always match online A/B test results. This is why the deploy and monitor stage matters and not only test accuracy.

### 11.5 Amazon

Amazon SageMaker structures its managed service around the same stages with separate tools for data labelling and training jobs and model evaluation and endpoints for deployment.

### 11.6 Microsoft

Microsoft's Team Data Science Process documentation describes a similar lifecycle of business understanding and data acquisition and modelling and deployment and customer acceptance.

### 11.7 Production architecture

Production deep learning systems are built by scaling and automating this same general workflow into formal repeatable pipelines.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Walk through the complete workflow data preparation training evaluation and a simple deployment step for a basic classification problem.

### 12.2 Step-by-step implementation

1. Prepare a small clean dataset for a classification task.
2. Design and train a simple neural network.
3. Evaluate the model's accuracy on held-out data.
4. Save the trained model as a simple form of deployment.

### 12.3 Production-ready approach

A production-ready approach formalizes this workflow into an automated pipeline connecting directly to the MLOps practices covered in the classical ML course.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs include data leakage where test images also appear in training and normalising with statistics from the whole dataset. Another is forgetting model.eval() during evaluation so dropout and batch norm behave as in training. Accidentally shuffling labels separately from inputs also gives a model stuck at chance accuracy.

### 13.2 Debugging techniques

If a model underperforms work backward through the stages. First look at a few raw examples and their labels. Then confirm the model can overfit one small batch. Then compare training and validation curves to tell underfitting from overfitting before changing the architecture.

### 13.3 Monitoring

Track progress and results at every workflow stage not just the final evaluation number.

### 13.4 Logging

Log decisions and results made at each stage supporting easier debugging and iteration later.

### 13.5 Security

Keep personal data out of training sets unless you have consent and the right to use it. Restrict access to the test set and saved weights and load model files only from trusted sources because torch.load on untrusted files can be unsafe. Recent PyTorch versions default to weights_only=True to reduce this risk.

### 13.6 Cost optimization

Catch data or design problems early in the workflow before investing significant compute in a full training run.

---

## 14. Summary

### 14.1 Key takeaways

- The deep learning workflow moves through data preparation training evaluation and deployment.
- This general process applies across every application domain.
- Real projects are iterative looping back through stages rather than moving in a straight line.

### 14.2 Important points to remember

- Invest heavily in data preparation since it drives most final results.
- Expect to loop back and iterate rather than succeed on the first pass.
- Never skip proper evaluation before deployment.

### 14.3 Quick revision

The deep learning workflow provides the general iterative process data training evaluation deployment that every project follows regardless of domain. The next lesson covers the specific types of deep learning problems this general process gets applied to.

