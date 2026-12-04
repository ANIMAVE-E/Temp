# Categorical Cross Entropy

*AI Engineer › Deep Learning Fundamentals › Loss Functions* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/categorical-cross-entropy

The previous lesson covered Binary Cross Entropy scoring probabilities for exactly two classes. Categorical Cross Entropy extends this exact same idea to problems with many classes at once.

![Predicted class probabilities compared to a true one hot encoded label](../images/categorical-cross-entropy/1785842958687-978793651.png)

*This is exactly what categorical cross entropy does: it compares predicted class probabilities against a one hot true label.*

---

## 1. Introduction

### 1.1 What is it?

Categorical Cross Entropy measures how well a model's predicted probability distribution across multiple classes matches the true one-hot encoded label.

### 1.2 Why does it exist?

Binary Cross Entropy only handles two classes. Categorical Cross Entropy exists to extend this same scoring principle to problems with three or more mutually exclusive classes.

### 1.3 Why should you learn it?

Categorical Cross Entropy is the standard loss for multi-class classifiers. It is also the exact loss used to pretrain large language models. Predicting the next token is a classification over a vocabulary of tens of thousands of tokens and the training loss is cross entropy on the correct token. Understanding it here makes LLM training curves and perplexity easy to read later.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Judging a multiple-choice test by how much probability a student assigned to the correct answer not just whether they picked it gives a much richer confidence-aware measure of understanding. Categorical Cross Entropy scores a model's predictions this same rich way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building an image classifier across 100 categories wants their training process to reward the model for assigning high probability to the correct category not just barely picking it. Categorical Cross Entropy creates exactly this training pressure.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without Categorical Cross Entropy training a multi-class classifier would lack a properly calibrated way to reward confident correct predictions across many possible categories.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| One-hot encoding | Representing the true class as a vector with a 1 in the correct position and 0s elsewhere |
| Logits | The raw scores from the last layer before softmax |
| Probability distribution | The full set of softmax probabilities across every possible class |
| Cross entropy | A measure of how well a predicted distribution matches a target distribution |
| Soft labels | Target vectors that spread probability over several classes such as label smoothing |

### 3.2 Fundamental principles

For one example with K classes target vector y and predicted probabilities p the loss is

```text
CCE = - sum over k of  y_k * log(p_k)
```

With a one-hot target only the correct class has y_k = 1 so the sum collapses to minus log of the probability given to the correct class. The final loss is the average over all examples. With two classes this is exactly Binary Cross Entropy from the previous lesson.

![The true label as one-hot with one class marked correct comparing against the full softmax probability distribution and penalizing based on the probability given to the correct class](../images/categorical-cross-entropy/1785758535973-414059953.png)

*This comparison against the correct class's assigned probability is the entire mechanism behind Categorical Cross Entropy.*

A model that spreads probability equally over K classes scores log K. For 3 classes that is 1.099 and for 10 classes 2.303. A freshly initialised network should start near this value. If it starts far above it something is wrong with the labels or the output layer.

### 3.3 Important components

- The one-hot encoded true label marking exactly one class as correct.
- The softmax probability distribution the model's confidence across every class.
- The cross entropy calculation focusing specifically on the correct class's assigned probability.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Get the model's softmax probability distribution across all classes.
> - Identify the true class from its one-hot encoded label.
> - Take the negative logarithm of the probability assigned to that true class.
> - Average this value across all examples into the final loss.

### 4.2 Internal processing

Internally since the one-hot label has zeros everywhere except the correct class the calculation simplifies to the negative logarithm of the probability assigned to that one class.

Frameworks never compute softmax and then log separately. They use log_softmax which subtracts the largest logit before exponentiating so nothing overflows. The gradient of the loss with respect to each logit is simply p_k minus y_k. The correct class is pushed up by how far it is from 1 and every wrong class is pushed down by the probability it wrongly received.

### 4.3 Data flow

Softmax probabilities and one-hot true labels flow into the cross entropy formula producing a single averaged loss value used to guide training.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A softmax output layer produces a full probability distribution and categorical cross entropy scores that distribution against the true label. This pairing of softmax and categorical cross entropy is the standard setup for multi-class classification.

![A softmax output layer producing a full distribution categorical cross entropy scoring that distribution and this pairing being the standard for multi-class classification](../images/categorical-cross-entropy/1785758537396-769053419.png)

*This softmax-plus-categorical-cross-entropy pairing mirrors the sigmoid-plus-binary-cross-entropy pairing covered in the previous lesson extended to many classes.*

### 5.2 Component interaction

- Categorical Cross Entropy directly extends Binary Cross Entropy covered in the previous lesson to more than two classes.
- It is standardly paired with the softmax activation function covered earlier in Module 3. In PyTorch the softmax lives inside nn.CrossEntropyLoss so the model outputs raw logits.
- Sparse categorical cross entropy covered next computes the same value from integer class labels instead of one-hot vectors.
- KL divergence later in this module is cross entropy minus the entropy of the target. With one-hot targets the two are equal.

### 5.3 Scalability considerations

Categorical Cross Entropy scales to any number of classes. Two costs grow with the class count. One-hot label tensors take batch size times K memory which sparse labels avoid. The softmax over K logits also grows and for LLM vocabularies of over 100000 tokens the final layer and its loss are a large share of memory. Libraries use fused or chunked cross entropy kernels to handle this.

### 5.4 Where it fits in production

Categorical Cross Entropy is the standard default training loss for virtually every production multi-class classification neural network.

---

## 6. Examples

### 6.1 Beginner example

Compute Categorical Cross Entropy for a 3-class example where the true class is dog.

```python
import numpy as np

classes = ["cat", "dog", "bird"]
y_onehot = np.array([0, 1, 0])
probs = np.array([0.2, 0.7, 0.1])

loss = -np.sum(y_onehot * np.log(probs))
print("Loss when dog gets 0.7:", round(loss, 4))

probs_bad = np.array([0.6, 0.1, 0.3])
loss_bad = -np.sum(y_onehot * np.log(probs_bad))
print("Loss when dog gets 0.1:", round(loss_bad, 4))

print("Uniform guess baseline log(3):", round(np.log(3), 4))

```

Output:

```text
Loss when dog gets 0.7: 0.3567
Loss when dog gets 0.1: 2.3026
Uniform guess baseline log(3): 1.0986
```

Giving the correct class 0.7 costs 0.357. Giving it only 0.1 costs 2.303 which is worse than the uniform guessing baseline of 1.099. Notice that the probabilities on cat and bird do not appear in the loss directly. They matter only through the probability left over for dog.

### 6.2 Intermediate example

Look at what the loss does to the logits. This example checks that the gradient equals softmax probabilities minus the target and then shows label smoothing which uses a soft target instead of a pure one-hot vector.

```python
import torch
import torch.nn.functional as F

logits = torch.tensor([[2.0, 1.0, 0.1]], requires_grad=True)
target = torch.tensor([[1.0, 0.0, 0.0]])

loss = F.cross_entropy(logits, target)
loss.backward()

probs = F.softmax(logits, dim=1)
print("softmax probs :", [round(v, 4) for v in probs[0].tolist()])
print("loss          :", round(loss.item(), 4))
print("grad of logits:", [round(v, 4) for v in logits.grad[0].tolist()])
print("probs - target:", [round(v, 4) for v in (probs - target)[0].tolist()])

smooth = F.cross_entropy(logits, target, label_smoothing=0.1)
print("loss with label smoothing 0.1:", round(smooth.item(), 4))

```

Output:

```text
softmax probs : [0.659, 0.2424, 0.0986]
loss          : 0.417
grad of logits: [-0.341, 0.2424, 0.0986]
probs - target: [-0.341, 0.2424, 0.0986]
loss with label smoothing 0.1: 0.5137
```

The gradient for the correct class is minus 0.341 so gradient descent raises that logit. The two wrong classes get positive gradients equal to their probabilities so their logits are lowered. Label smoothing raises the loss slightly because the target now asks for a little probability on every class. This discourages overconfident predictions.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Image classifiers trained on ImageNet such as ResNet use softmax with cross entropy over 1000 classes. Language models such as GPT and Llama are pretrained with the same loss over their token vocabulary. Their reported perplexity is just e raised to the average cross entropy.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example. Points are drawn around three centres so the classes are learnable. The loss is written by hand from one-hot labels and then checked against nn.CrossEntropyLoss.

```python
import torch
import torch.nn as nn
import torch.nn.functional as F

torch.manual_seed(0)
centers = torch.tensor([[2.0, 0.0], [-2.0, 2.0], [0.0, -2.5]])
y_indices = torch.randint(0, 3, (300,))
X = centers[y_indices] + 0.8 * torch.randn(300, 2)
y_onehot = F.one_hot(y_indices, num_classes=3).float()

model = nn.Sequential(nn.Linear(2, 16), nn.ReLU(), nn.Linear(16, 3))
optimizer = torch.optim.Adam(model.parameters(), lr=0.01)

for epoch in range(200):
    optimizer.zero_grad()
    logits = model(X)
    log_probs = F.log_softmax(logits, dim=1)
    loss = -(y_onehot * log_probs).sum(dim=1).mean()
    loss.backward()
    optimizer.step()
    if epoch % 50 == 0:
        print(f"epoch {epoch:3d}  loss {loss.item():.4f}")

with torch.no_grad():
    logits = model(X)
    manual = -(y_onehot * F.log_softmax(logits, dim=1)).sum(dim=1).mean()
    builtin = nn.CrossEntropyLoss()(logits, y_onehot)
    accuracy = (logits.argmax(dim=1) == y_indices).float().mean()
print(f"manual {manual.item():.4f}  built in {builtin.item():.4f}  accuracy {accuracy.item():.2f}")

```

Output:

```text
epoch   0  loss 1.4926
epoch  50  loss 0.1133
epoch 100  loss 0.1010
epoch 150  loss 0.0971
manual 0.0952  built in 0.0952  accuracy 0.96
```

### 7.2 Code explanation

- F.one_hot converts class indices into the one-hot vectors the formula compares against.
- The manual loss multiplies the one-hot label by log_softmax and sums across classes which is exactly the formula from section 3.2.
- The first loss of 1.49 is above the log 3 baseline of 1.099 because the random initial weights are not perfectly neutral. It falls below 0.1 as the model learns.
- nn.CrossEntropyLoss gives the same value when you pass the one-hot float tensor as the target.

### 7.3 Best coding practices

- In practice use nn.CrossEntropyLoss which applies log_softmax internally. Feed it raw logits and never a softmax output.
- nn.CrossEntropyLoss accepts integer class indices or probability targets such as one-hot or label smoothed vectors.
- Check that the output layer size matches the number of classes before training.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch has nn.CrossEntropyLoss with label_smoothing and weight options.
- Keras has keras.losses.CategoricalCrossentropy for one-hot targets with a from_logits option.
- scikit-learn has sklearn.metrics.log_loss which computes the same quantity for multi-class evaluation.

### 8.2 Frameworks

Every major deep learning framework includes Categorical Cross Entropy as one of its most standard widely used loss functions.

### 8.3 Tools

Training monitoring dashboards commonly plot Categorical Cross Entropy loss curves alongside accuracy for multi-class classifiers.

### 8.4 When to use each

Use Categorical Cross Entropy for multi-class classification with one-hot encoded labels or sparse categorical cross entropy covered next with simple integer labels.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Properly rewards well-calibrated confidence across many classes at once.
- The standard well-understood choice for training multi-class classifiers.

### 9.2 Drawbacks

- One-hot labels can be memory heavy for very many classes.
- Built for mutually exclusive classes. Multi label problems need Binary Cross Entropy on each label.
- It keeps rewarding more confidence even after the answer is right which can make models overconfident. Label smoothing is a common fix.

### 9.3 Trade-offs

Categorical Cross Entropy properly extends binary cross entropy to many classes. But it trades away memory efficiency for very large class counts an issue sparse categorical cross entropy covered next addresses.

### 9.4 Common mistakes

- Manually implementing softmax and cross entropy separately instead of using the framework's more stable combined function.
- Using Categorical Cross Entropy for a multi-label problem where several classes can apply simultaneously.

---

## 10. Best Practices

### 10.1 Industry standards

Use Categorical Cross Entropy as the standard loss for mutually exclusive multi-class classification networks.

### 10.2 Optimization techniques

Use the framework's combined softmax-and-loss function for better numerical stability and efficiency.

### 10.3 Performance recommendations

Use sparse categorical cross entropy instead when working with a very large number of classes to avoid one-hot encoding overhead.

---

## 11. Real Company Usage

### 11.1 Google

The Inception v3 paper from Google (Rethinking the Inception Architecture for Computer Vision) trained ImageNet models with softmax cross entropy and introduced label smoothing to reduce overconfidence. Label smoothing is now a standard option in PyTorch and Keras.

### 11.2 OpenAI

The GPT papers describe pretraining as maximising the log likelihood of the next token. That is the same as minimising Categorical Cross Entropy over the vocabulary.

### 11.3 Meta

Meta's Llama models are pretrained with the same next token cross entropy objective. Their training loss curves in the papers are cross entropy values.

### 11.4 Production architecture

Categorical Cross Entropy is the default standard training loss across the vast majority of production multi-class classification neural networks.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a multi-class classifier trained with Categorical Cross Entropy and examine how the loss relates to prediction confidence.

### 12.2 Step-by-step implementation

1. Load a dataset with three or more classes.
2. Build a network with a softmax output layer matching the number of classes.
3. Train it using Categorical Cross Entropy loss.
4. Examine how loss values relate to the confidence of correct versus incorrect predictions.

### 12.3 Production-ready approach

A production-ready approach uses the framework's combined numerically stable Categorical Cross Entropy implementation for any multi-class classification network.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a mismatch between the number of output neurons and the number of classes causing a shape error when calculating this loss.

### 13.2 Debugging techniques

If Categorical Cross Entropy raises a shape error check that the output layer size exactly matches the number of classes.

### 13.3 Monitoring

Monitor Categorical Cross Entropy loss alongside accuracy throughout training for a complete view of classifier progress.

### 13.4 Logging

Log loss values at regular intervals during training to track convergence and catch instability early.

### 13.5 Security

There are no special security concerns unique to Categorical Cross Entropy beyond standard model handling practices.

### 13.6 Cost optimization

Use sparse labels instead of one-hot encoding for very large class counts to reduce memory overhead.

---

## 14. Summary

### 14.1 Key takeaways

- Categorical Cross Entropy extends binary cross entropy to many mutually exclusive classes.
- It penalizes based on the probability assigned to the correct class.
- It is standardly paired with a softmax output layer.

### 14.2 Important points to remember

- Feed raw logits to the framework's combined softmax and loss function.
- Use one-hot or soft label targets here and integer labels with the sparse version.
- It applies to mutually exclusive classes. A starting loss near log K is a healthy sign.

### 14.3 Quick revision

Categorical Cross Entropy extends binary cross entropy to many classes scoring a model's full probability distribution against a one-hot encoded true label. The next lesson covers sparse categorical cross entropy that achieves the exact same result but works directly with simple integer labels instead.

