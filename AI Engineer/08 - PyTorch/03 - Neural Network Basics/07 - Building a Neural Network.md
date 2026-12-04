# Building a Neural Network

*AI Engineer › PyTorch › Neural Network Basics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/building-a-neural-network

The previous lesson covered the forward pass producing a prediction. This final lesson of the Neural Network Basics module brings everything together assembling layers activations a loss function and an optimizer into one complete trainable neural network.

![Layers activations loss and optimizer assembled together into one complete trainable model resulting in model ready to learn from real data](../images/building-a-neural-network/1785934021914-206290419.png)

*This is exactly what building a neural network means: taking every individual piece covered so far and assembling them into one working trainable system.*

---

## 1. Introduction

### 1.1 What is it?

Building a neural network means combining layers activation functions a loss function and an optimizer into one complete system ready to take in real data and gradually improve through training.

### 1.2 Why does it exist?

This concept exists because understanding each individual piece layers activations loss and optimizers is not the same as knowing how to assemble them into a genuinely working model. Putting them together is the real practical skill.

### 1.3 Why should you learn it?

This closes out the Neural Network Basics module pulling together torch.nn layers activation functions loss functions optimizers and the forward pass all covered earlier into one coherent whole.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Knowing how an engine wheels and a steering system each work individually is not the same as knowing how to assemble them into a functioning car. Building a neural network is exactly that final practical assembly step.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A new team member understood layers loss functions and optimizers individually from earlier lessons but struggled to write their first actual working training script until they saw all the pieces assembled together in one place at which point everything clicked into place.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Every concept covered earlier in this module layers activations loss and optimizers is a necessary piece. Building a neural network is what shows how those pieces actually combine into a single working trainable system.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Model | The complete nn.Module combining all layers and activations |
| Loss function | The nn loss object such as nn.CrossEntropyLoss that scores the model's output against the targets |
| Optimizer | The torch.optim object created from model.parameters() that updates the weights |
| Training step | One full cycle of zero_grad forward pass loss computation backward pass and optimizer step |
| Epoch | One complete pass through an entire training dataset |
| Logits | The raw class scores from the last layer. argmax over them gives the predicted class |
| Accuracy | The fraction of examples whose predicted class matches the label. Used to judge the model while the loss is used to train it |

### 3.2 Fundamental principles

Each earlier lesson gave you one piece. A working network needs all of them to agree with each other. The last layer's output size must match the loss. Two logits per example work with CrossEntropyLoss and integer labels while one output works with MSELoss or BCEWithLogitsLoss. The optimizer must be built from the same model's parameters. The training step must run in the order zero_grad then forward then loss then backward then step.

![Each piece alone covered earlier being layers loss and optimizer separately compared with a complete neural network being all pieces working together as one system](../images/building-a-neural-network/1785934024830-892138227.png)

*This comparison shows exactly what this lesson adds: not a new individual concept but the assembly of every concept covered so far into one working whole.*

### 3.3 Important components

- The model an nn.Module combining layers and activations into a forward pass.
- The loss function measuring how far the model's prediction is from correct.
- The optimizer using computed gradients to update the model's weights.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define a model class combining layers and activations.
> - Choose a loss function matching the problem.
> - Choose an optimizer to update the model's weights.
> - Run forward passes compute loss and call backward.
> - The optimizer updates weights and the model gradually improves.

### 4.2 Internal processing

model(x) builds the autograd graph while computing logits. loss_fn(logits, y) adds the loss at the end of that graph. loss.backward() walks the graph in reverse and writes a gradient into .grad for every weight. optimizer.step() reads those gradients and changes the weights in place. optimizer.zero_grad() at the start of the next step clears the old gradients. After many steps the weights settle at values that give a low loss.

![Defining a model class combining layers and activations choosing a loss function matching the problem choosing an optimizer to update the model's weights running forward passes computing loss and calling backward optimizer updates weights model gradually improves](../images/building-a-neural-network/1785934027624-133598321.png)

*This flow is exactly the practical process behind assembling and running a complete trainable neural network.*

### 4.3 Data flow

Inputs of shape (batch, features) flow into the model and come out as logits of shape (batch, classes). Logits and labels flow into the loss which returns one number. Gradients flow back from that number into every weight and the optimizer turns them into weight changes. For evaluation the same inputs flow through the model in eval mode and argmax turns logits into predicted classes.

![Why learn to assemble a full model instead of just its pieces including showing how every concept covered so far fits together mirroring exactly how real models get built in practice and preparing you for the full training pipeline next](../images/building-a-neural-network/1785934029522-592798629.png)

*Recognizing these benefits together is exactly what a developer needs to see why this assembly step is the real capstone of the Neural Network Basics module.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Raw data needing a complete end-to-end trainable model has a model loss function and optimizer assembled together. A forward pass loss calculation and backward pass run in sequence updating the model's weights and readying it for the next training step.

![Raw data needing a complete end-to-end trainable model model loss function and optimizer assembled together forward pass loss calculation and backward pass run in sequence model weights updated ready for the next training step](../images/building-a-neural-network/1785934031449-769307070.png)

*This end-to-end view is exactly how a complete assembled model fits into a real working training process.*

### 5.2 Component interaction

- The next module covers Data Loading feeding real datasets into a model efficiently.
- This closes out the Neural Network Basics module following torch.nn layers activation functions loss functions optimizers and the forward pass.
- It also connects directly to the training loop covered in the Training Pipeline module that repeats this exact assembled process across a full dataset.

### 5.3 Scalability considerations

The same five lines of the training step work for a 354 parameter toy model and a billion parameter transformer. What changes at scale is everything around them such as loading data in batches moving tensors to the GPU mixed precision and multiple GPUs which later modules cover.

### 5.4 Where it fits in production

Every PyTorch training script follows this pattern of a defined model a chosen loss function and a chosen optimizer working together. Higher level tools like PyTorch Lightning and the Hugging Face Trainer still run exactly this step inside.

---

## 6. Examples

### 6.1 Beginner example

Assemble a model a loss and an optimizer and run one training step by hand. Computing the loss again after the step shows that the weights moved in a direction that lowered the loss.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
model = nn.Sequential(nn.Linear(2, 4), nn.ReLU(), nn.Linear(4, 1))
loss_fn = nn.MSELoss()
optimizer = torch.optim.SGD(model.parameters(), lr=0.01)

x = torch.tensor([[1.0, 2.0]])
target = torch.tensor([[5.0]])

prediction = model(x)
loss = loss_fn(prediction, target)
optimizer.zero_grad()
loss.backward()
optimizer.step()

with torch.no_grad():
    new_loss = loss_fn(model(x), target)
print("loss before the step:", round(loss.item(), 4))
print("loss after the step: ", round(new_loss.item(), 4))
```

```text
loss before the step: 26.1559
loss after the step:  22.5306
```

### 6.2 Intermediate example

Now repeat the step in a loop. The model learns the rule y = 3 x1 - 2 x2 + 1 from 200 random examples and the loss falls steadily.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
x = torch.randn(200, 2)
y = (3 * x[:, 0] - 2 * x[:, 1] + 1).unsqueeze(1)

model = nn.Sequential(nn.Linear(2, 16), nn.ReLU(), nn.Linear(16, 1))
loss_fn = nn.MSELoss()
optimizer = torch.optim.Adam(model.parameters(), lr=0.01)

for epoch in range(1, 201):
    optimizer.zero_grad()
    loss = loss_fn(model(x), y)
    loss.backward()
    optimizer.step()
    if epoch % 50 == 0:
        print(f"epoch {epoch:3d} loss {loss.item():.4f}")
```

```text
epoch  50 loss 0.4439
epoch 100 loss 0.0652
epoch 150 loss 0.0370
epoch 200 loss 0.0234
```

Each pass over all 200 examples is one epoch here because the whole dataset is used in every step. The Data Loading module shows how to split data into mini batches instead.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team building a tabular churn classifier starts with exactly this assembly: an MLP from nn.Sequential with nn.CrossEntropyLoss and AdamW. They first check that it can overfit one small batch and only then train on the full dataset with a DataLoader and a validation set.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete script that builds a classifier for points inside or outside a circle. It trains with CrossEntropyLoss and AdamW and then measures accuracy on separate test points.

```python
import torch
import torch.nn as nn

class CircleClassifier(nn.Module):
    def __init__(self, hidden=16):
        super().__init__()
        self.net = nn.Sequential(
            nn.Linear(2, hidden),
            nn.ReLU(),
            nn.Linear(hidden, hidden),
            nn.ReLU(),
            nn.Linear(hidden, 2),
        )

    def forward(self, x):
        return self.net(x)

def make_data(n):
    x = torch.rand(n, 2) * 4 - 2
    labels = (x.pow(2).sum(dim=1) < 1.5).long()
    return x, labels

if __name__ == "__main__":
    torch.manual_seed(0)
    x_train, y_train = make_data(800)
    x_test, y_test = make_data(200)

    model = CircleClassifier()
    loss_fn = nn.CrossEntropyLoss()
    optimizer = torch.optim.AdamW(model.parameters(), lr=0.01)

    for epoch in range(1, 301):
        model.train()
        optimizer.zero_grad()
        logits = model(x_train)
        loss = loss_fn(logits, y_train)
        loss.backward()
        optimizer.step()
        if epoch % 100 == 0:
            print(f"epoch {epoch} train loss {loss.item():.4f}")

    model.eval()
    with torch.inference_mode():
        predictions = model(x_test).argmax(dim=1)
    accuracy = (predictions == y_test).float().mean().item()
    print(f"test accuracy {accuracy:.2%}")
    print("parameters:", sum(p.numel() for p in model.parameters()))
```

```text
epoch 100 train loss 0.0261
epoch 200 train loss 0.0123
epoch 300 train loss 0.0074
test accuracy 98.50%
parameters: 354
```

### 7.2 Code explanation

- CircleClassifier stacks Linear and ReLU layers in nn.Sequential and outputs 2 logits per point one for each class.
- make_data labels a point 1 if it lies inside a circle of radius about 1.22 which a straight line cannot separate so the ReLU layers are needed.
- Each epoch runs zero_grad forward loss backward and step on all 800 training points.
- For evaluation model.eval() and torch.inference_mode() switch off training behaviour and argmax picks the predicted class.
- Test accuracy is measured on 200 points the model never trained on.

### 7.3 Best coding practices

- Call optimizer.zero_grad() once per step before backward so gradients do not accumulate across steps.
- Make the output size match the loss. C logits for CrossEntropyLoss and one value for MSELoss or BCEWithLogitsLoss.
- Keep the model definition and the training code separate so the same model can be loaded for inference.
- Always measure the model on data it did not train on.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing torch.nn for models torch.optim for optimizers and autograd for gradients all working together.
- PyTorch Lightning covered later in this course wraps this same assembly into a LightningModule with training_step and configure_optimizers.
- torchmetrics provides ready made accuracy F1 and other metrics that work on PyTorch tensors.

### 8.2 Frameworks

The training loop covered in the Training Pipeline module repeats this exact assembled process automatically across an entire dataset and many epochs.

### 8.3 Tools

Print the loss every few epochs while learning. For real projects TensorBoard covered later in this course or Weights & Biases plots training and validation curves. torchinfo prints the model's layers and parameter count before training starts.

### 8.4 When to use each

Use MSELoss with one output for regression. Use CrossEntropyLoss with one logit per class for classification. AdamW is a safe first optimizer for both and SGD with momentum is common when following CNN recipes.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Assembling a full model shows exactly how every concept covered so far fits together into a working whole.
- It mirrors precisely how real models get built and trained in practice not just an abstract exercise.

### 9.2 Drawbacks

- A single manual training step as shown here is not yet a full training loop across many examples and epochs.
- Choosing a mismatched model loss or optimizer combination can silently prevent effective learning.

### 9.3 Trade-offs

Writing the training step yourself takes a few more lines than using a framework but you see every piece. Once it is familiar frameworks save boilerplate without hiding anything you do not understand.

### 9.4 Common mistakes

- Forgetting optimizer.zero_grad() causing gradients to accumulate across steps.
- Choosing a loss that does not match the output such as one output with CrossEntropyLoss or float labels where class indices are needed.
- Judging the model only by training loss and never checking accuracy on held out data.
- Leaving the model in train mode during evaluation.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice builds the model as an nn.Module class keeps hyperparameters such as hidden size lr and epochs in a config and seeds random number generators so runs can be repeated.

### 10.2 Optimization techniques

Before a long run check that the model can overfit a single small batch to almost zero loss. If it cannot then something in the assembly is broken and more data or epochs will not help.

### 10.3 Performance recommendations

For classification with C classes the very first loss should be close to log(C). A much higher first loss points to bad initialisation or a wrong loss setup.

---

## 11. Real Company Usage

### 11.1 PyTorch official tutorials

The PyTorch Quickstart tutorial trains a FashionMNIST classifier with exactly this assembly: an nn.Module with Linear and ReLU layers nn.CrossEntropyLoss and torch.optim.SGD.

### 11.2 torchvision

The torchvision reference training scripts for image classification build the model choose CrossEntropyLoss and an optimizer and run the same zero_grad backward step sequence.

### 11.3 Hugging Face

The Transformers Trainer creates an AdamW optimizer computes the model's loss and calls backward and step for you. Writing the loop by hand as in this lesson is shown in its custom training loop guides.

### 11.4 PyTorch Lightning

Lightning asks you to write training_step which returns the loss and configure_optimizers which returns the optimizer. The framework then runs zero_grad backward and step around them.

### 11.5 fast.ai

The fast.ai course builds a training loop by hand with the same five steps before introducing its Learner class which automates them.

### 11.6 Kaggle notebooks

Public Kaggle notebooks for tabular and image competitions commonly use this same nn.Module plus loss plus optimizer pattern as their starting baseline.

### 11.7 Production architecture

A typical production setup defines the model loss and optimizer once in code driven by a config file and then hands them to a training loop that adds batching validation checkpoints and logging as covered in the next two modules.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small classifier for the circle dataset from section 7.1 and compare a model with ReLU layers against one without.

### 12.2 Step-by-step implementation

1. Generate 1000 random points in a square and label them 1 if they are inside a circle.
2. Build the CircleClassifier and a copy that removes the ReLU layers.
3. Train both with CrossEntropyLoss and AdamW for 300 epochs printing the loss every 50 epochs.
4. Compare test accuracy and explain why the linear version cannot get much above the fraction of the larger class.

### 12.3 Production-ready approach

A production-ready approach seeds everything checks the first loss against log(C) overfits one batch as a sanity test and keeps a held out test set that is never used for training decisions.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is forgetting to zero gradients before backward so gradients from previous steps add up and the effective step grows every iteration. Another is building the optimizer from one model object and then training a different one so the loss never moves.

### 13.2 Debugging techniques

The best first check for any new network is to overfit one tiny batch. A correct assembly drives the loss close to zero. Also compare the first loss with log(C) for C classes.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
model = nn.Sequential(nn.Linear(10, 32), nn.ReLU(), nn.Linear(32, 3))
loss_fn = nn.CrossEntropyLoss()
optimizer = torch.optim.Adam(model.parameters(), lr=0.01)

x = torch.randn(8, 10)
y = torch.randint(0, 3, (8,))

for step in range(200):
    optimizer.zero_grad()
    loss = loss_fn(model(x), y)
    loss.backward()
    optimizer.step()
    if step == 0:
        print("first loss:", round(loss.item(), 4), "expected about log(3) = 1.0986")

print("final loss on the tiny batch:", round(loss.item(), 4))
```

```text
first loss: 0.9674 expected about log(3) = 1.0986
final loss on the tiny batch: 0.0003
```

### 13.3 Monitoring

Watch the training loss and a validation metric such as accuracy together. If training loss falls but validation accuracy stops improving the model has started to overfit.

### 13.4 Logging

Log the model architecture the loss and optimizer names with their settings the random seed and the loss and accuracy per epoch so any run can be reproduced.

### 13.5 Security

Keep training data and saved weights in access controlled storage. When you later save and load models load weights only from trusted sources because torch.load uses pickle.

### 13.6 Cost optimization

The overfit one batch check takes seconds on a CPU and catches most assembly bugs before you pay for hours of GPU time.

---

## 14. Summary

### 14.1 Key takeaways

- Building a neural network assembles layers activations a loss function and an optimizer into one working system.
- A training step is zero_grad then forward then loss then backward then step.
- The output size must match the loss and the model must be judged on data it did not train on.

### 14.2 Important points to remember

- Always call zero_grad before backward to avoid gradient accumulation.
- Test a small manual training step before scaling up to a full loop.
- The next module covers Data Loading feeding real datasets into a model efficiently.

### 14.3 Quick revision

Building a neural network assembles layers activations a loss function and an optimizer into one complete trainable system ready to learn from real data. The next module covers Data Loading feeding real datasets into a model efficiently.

