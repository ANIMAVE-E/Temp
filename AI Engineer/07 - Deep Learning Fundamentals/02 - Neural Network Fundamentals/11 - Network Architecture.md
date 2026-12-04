# Network Architecture

*AI Engineer › Deep Learning Fundamentals › Neural Network Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/network-architecture

The previous lesson covered forward propagation how one single pass through a network works. This lesson steps back to cover network architecture the practical decisions behind designing the overall shape that data actually flows through.

![A network architecture made up of an input layer hidden layers and an output layer](../images/network-architecture/1785842842787-895026188.png)

*This is exactly what network architecture describes: how layers are structured and connected throughout a model.*

---

## 1. Introduction

### 1.1 What is it?

Network architecture is the overall design of a neural network: how many layers it has (depth) and how many neurons each layer has (width) and how the layers are connected. In this module we use fully connected layers where every neuron feeds every neuron of the next layer. Later modules introduce other connection patterns such as convolutions and attention.

### 1.2 Why does it exist?

Neurons and layers can be arranged in countless ways. Two networks trained on the same data can behave very differently only because of their shape. Architecture design is the practice of picking a shape that can learn the pattern in the data without wasting compute or memorising noise.

### 1.3 Why should you learn it?

Architecture decides how many parameters a model has and so how much memory and compute it needs and how much data it needs. Many famous progress jumps in deep learning came from new architectures such as convolutional networks for images and the Transformer for language. Even in a simple MLP the choice of depth and width is one of the first things you tune.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> An architect designs a building's overall shape and floor plan before construction begins balancing purpose space and cost. Choosing a network's architecture is this same kind of upfront purposeful design decision.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants a network large enough to capture their problem's real complexity but not so large that it wastes compute or overfits on limited data. Choosing the right architecture is exactly how this balance gets struck.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without careful architecture design a network could easily be too simple to learn the real pattern or too complex and prone to overfitting on the available data.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Depth | The number of layers with weights stacked in a network. Two hidden layers plus an output layer gives depth 3 |
| Width | The number of neurons contained within a single layer |
| Connectivity pattern | How layers are connected. Fully connected (dense) is the one used in this module |
| Capacity | How complex a pattern the network can represent. It grows with depth and width |
| Underfitting | Both training and validation scores are poor because the network is too simple |
| Overfitting | Training score is much better than validation score because the network memorised the training data |

### 3.2 Fundamental principles

Network architecture is defined by three main choices: how deep the network is and how wide each layer is and what connectivity pattern links the layers. For a fully connected network the parameter count follows directly from these choices. A layer from n to m units adds n × m + m parameters so doubling the width of two neighbouring hidden layers roughly quadruples the weights between them.

| What you see | Likely cause | What to try |
|---|---|---|
| Training and validation scores both low | Too little capacity (underfitting) | Add width or depth or train longer |
| Training score high and validation far lower | Too much capacity for the data (overfitting) | Get more data or use a smaller network or regularisation |
| Both scores high and close | A good fit | Stop growing the network and check cost |

![Depth being how many layers width being how many neurons per layer connectivity being how layers link together and together these choices defining a network architecture](../images/network-architecture/1785757059444-176513538.png)

*These three choices combined together fully define any given neural network's architecture.*

### 3.3 Important components

- Depth controlling how many transformation steps the data passes through.
- Width controlling how much information each individual layer can represent.
- Connectivity defining exactly how information flows between layers.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Assess the complexity of the problem and the amount of available training data.
> - Choose an initial depth and width as a reasonable starting point.
> - Train and evaluate the network watching for underfitting or overfitting.
> - Adjust depth and width based on these observed results.

### 4.2 Internal processing

Internally a deeper or wider architecture means more weight matrices or larger ones in the same forward propagation process covered in the previous lesson. Depth adds sequential steps that must run one after another while width makes each matrix multiplication bigger but still parallel. That is why very deep networks have higher latency per example even when two designs have similar parameter counts.

### 4.3 Data flow

The chosen architecture directly defines the exact sequence and shape of layers that data flows through during both forward propagation and training.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A network too small cannot learn the real underlying pattern while a network too large overfits easily on limited data. A right-sized architecture carefully matches the problem's actual complexity.

![A network too small being unable to learn the real pattern a network too large overfitting easily and a right-sized architecture matching problem complexity](../images/network-architecture/1785757060999-557507095.png)

*Finding this right-sized balance is the central practical challenge of network architecture design.*

### 5.2 Component interaction

- Network architecture determines exactly how the layers covered earlier in this module are arranged and connected.
- It directly shapes the forward propagation process covered in the previous lesson.
- The universal approximation theorem covered next provides the theoretical foundation for why these architectures can work so well at all.

### 5.3 Scalability considerations

Compute and memory grow with parameter count and the data needed to train well usually grows too. Width costs grow quadratically: a 1,024 to 1,024 layer has about 1.05 million weights while a 4,096 to 4,096 layer has about 16.8 million.

### 5.4 Where it fits in production

Architecture is fixed early in a project because changing it means retraining from scratch. In practice teams almost always start from a proven family such as a ResNet for images or a pretrained Transformer for text and change only the width and depth or the final layers.

---

## 6. Examples

### 6.1 Beginner example

The two moons dataset is a classic toy problem: two curved clusters of points that no straight line can separate. We train three architectures on it with the same training loop and compare validation accuracy.

```python
import torch
import torch.nn as nn
from sklearn.datasets import make_moons
from sklearn.model_selection import train_test_split

X, y = make_moons(n_samples=600, noise=0.2, random_state=0)
X_train, X_val, y_train, y_val = train_test_split(X, y, test_size=0.3, random_state=0)
X_train, X_val = torch.tensor(X_train, dtype=torch.float32), torch.tensor(X_val, dtype=torch.float32)
y_train, y_val = torch.tensor(y_train, dtype=torch.float32), torch.tensor(y_val, dtype=torch.float32)

def train_and_score(model, steps=1000):
    optimizer = torch.optim.Adam(model.parameters(), lr=0.01)
    loss_fn = nn.BCEWithLogitsLoss()
    for _ in range(steps):
        optimizer.zero_grad()
        loss_fn(model(X_train).squeeze(1), y_train).backward()
        optimizer.step()
    with torch.no_grad():
        acc = lambda X, y: ((model(X).squeeze(1) > 0).float() == y).float().mean().item()
        return acc(X_train, y_train), acc(X_val, y_val)

architectures = {
    "no hidden layer": lambda: [nn.Linear(2, 1)],
    "1 hidden x 4": lambda: [nn.Linear(2, 4), nn.ReLU(), nn.Linear(4, 1)],
    "2 hidden x 32": lambda: [nn.Linear(2, 32), nn.ReLU(), nn.Linear(32, 32), nn.ReLU(), nn.Linear(32, 1)],
}
for name, build in architectures.items():
    torch.manual_seed(0)
    model = nn.Sequential(*build())
    params = sum(p.numel() for p in model.parameters())
    train_acc, val_acc = train_and_score(model)
    print(f"{name:16s} params={params:5d}  train={train_acc:.3f}  val={val_acc:.3f}")
```

Output:

```text
no hidden layer  params=    3  train=0.890  val=0.867
1 hidden x 4     params=   17  train=0.900  val=0.878
2 hidden x 32    params= 1185  train=0.993  val=0.956
```

With no hidden layer the model can only draw a straight line so it stalls near 87%. A single hidden layer of 4 ReLU units barely helps. Two hidden layers of 32 units bend the boundary around the moons and reach about 96% on validation. Capacity that matches the problem made the difference.

### 6.2 Intermediate example

Now give the network very little data: only 30 noisy training points. We train three sizes and compare training accuracy with accuracy on 1,000 fresh validation points.

```python
import torch
import torch.nn as nn
from sklearn.datasets import make_moons

X_val, y_val = make_moons(n_samples=1000, noise=0.35, random_state=2)
X_val, y_val = torch.tensor(X_val, dtype=torch.float32), torch.tensor(y_val, dtype=torch.float32)

def build(width, depth):
    layers, size = [], 2
    for _ in range(depth):
        layers += [nn.Linear(size, width), nn.ReLU()]
        size = width
    return nn.Sequential(*layers, nn.Linear(size, 1))

def accuracy(model, X, y):
    with torch.no_grad():
        return ((model(X).squeeze(1) > 0).float() == y).float().mean().item()

def run(width, depth, n_train):
    X, y = make_moons(n_samples=n_train, noise=0.35, random_state=1)
    X, y = torch.tensor(X, dtype=torch.float32), torch.tensor(y, dtype=torch.float32)
    torch.manual_seed(0)
    model = build(width, depth)
    optimizer = torch.optim.Adam(model.parameters(), lr=0.01)
    loss_fn = nn.BCEWithLogitsLoss()
    for _ in range(2000):
        optimizer.zero_grad()
        loss_fn(model(X).squeeze(1), y).backward()
        optimizer.step()
    train, val = accuracy(model, X, y), accuracy(model, X_val, y_val)
    print(f"n_train={n_train:4d} hidden_layers={depth} width={width:3d}  "
          f"train={train:.3f}  val={val:.3f}  gap={train - val:.3f}")

for width, depth in [(8, 1), (64, 2), (256, 4)]:
    run(width, depth, n_train=30)
```

Output:

```text
n_train=  30 hidden_layers=1 width=  8  train=0.967  val=0.816  gap=0.151
n_train=  30 hidden_layers=2 width= 64  train=1.000  val=0.830  gap=0.170
n_train=  30 hidden_layers=4 width=256  train=1.000  val=0.862  gap=0.138
```

The two larger networks score 100% on training. With this much noise no real rule can be perfect so that means they memorised individual points. The gap of 0.14 to 0.17 between training and validation is the overfitting signal. Notice that the biggest network did not get the worst validation score here. Modern training often tolerates large networks better than old rules of thumb suggest which is exactly why you must measure validation accuracy instead of guessing.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Google's MobileNet family is a public example of architecture chosen for cost. Its papers add a width multiplier that shrinks every layer by the same factor so teams can trade a few points of accuracy for a model small and fast enough to run on a phone.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that compares two architectures with the same input and output sizes. It reports depth and hidden widths and parameter count and prints PyTorch's built-in summary of the larger model.

```python
import torch.nn as nn

small_architecture = nn.Sequential(
    nn.Linear(10, 8), nn.ReLU(), nn.Linear(8, 1)
)

large_architecture = nn.Sequential(
    nn.Linear(10, 64), nn.ReLU(),
    nn.Linear(64, 64), nn.ReLU(),
    nn.Linear(64, 32), nn.ReLU(),
    nn.Linear(32, 1)
)

def count_parameters(model):
    return sum(p.numel() for p in model.parameters())

def describe(model):
    linears = [m for m in model if isinstance(m, nn.Linear)]
    hidden_widths = [m.out_features for m in linears[:-1]]
    return f"depth={len(linears)} hidden widths={hidden_widths}"

for name, model in [("Small", small_architecture), ("Large", large_architecture)]:
    print(f"{name}: {describe(model)} parameters={count_parameters(model)}")

print(large_architecture)
```

Output:

```text
Small: depth=2 hidden widths=[8] parameters=97
Large: depth=4 hidden widths=[64, 64, 32] parameters=6977
Sequential(
  (0): Linear(in_features=10, out_features=64, bias=True)
  (1): ReLU()
  (2): Linear(in_features=64, out_features=64, bias=True)
  (3): ReLU()
  (4): Linear(in_features=64, out_features=32, bias=True)
  (5): ReLU()
  (6): Linear(in_features=32, out_features=1, bias=True)
)
```

### 7.2 Code explanation

- Both models take 10 features and return 1 value so only their inner shape differs.
- The small model has 10 × 8 + 8 = 88 parameters in its hidden layer and 8 + 1 = 9 in its output layer which gives 97.
- The large model has 704 + 4,160 + 2,080 + 33 = 6,977 parameters. Adding depth and width grew it about 72 times.
- Printing an nn.Sequential lists every layer with its in_features and out_features which is a quick way to review an architecture.

### 7.3 Best coding practices

- Start with a smaller architecture and increase capacity only if both training and validation scores show underfitting.
- Track parameter count as a simple proxy for a network's capacity and cost.
- Write a small builder function that takes depth and width as arguments so you can try many shapes with the same code as in section 6.2.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch and TensorFlow Keras for defining architectures with nn.Sequential or the Keras Sequential and functional APIs.
- torchinfo for a layer by layer summary with output shapes and parameter counts.
- Optuna and KerasTuner for automatically searching over depth width and other settings.

### 8.2 Frameworks

PyTorch builds a model from nn.Module pieces in Python code so any connection pattern is possible. Keras offers the Sequential API for simple stacks and the functional API when layers branch or merge.

### 8.3 Tools

torchinfo.summary and Keras model.summary() print each layer's output shape and parameter count. Experiment trackers such as MLflow or Weights & Biases record which architecture produced which validation score.

### 8.4 When to use each

Use a framework to build the model and a summary tool to check its shape. Use a search tool such as Optuna only after a manual baseline works because every trial costs a full training run.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A well-chosen architecture directly and significantly improves model performance.
- Careful architecture design balances capacity against overfitting risk.

### 9.2 Drawbacks

- Finding the ideal architecture often requires significant experimentation.
- There is no single formula guaranteeing the best architecture for a given problem.

### 9.3 Trade-offs

Careful architecture design significantly improves performance. But it trades away simplicity requiring genuine experimentation and iteration to get right.

### 9.4 Common mistakes

- Choosing an architecture far too large for the amount of available training data without checking the validation gap.
- Judging architectures by training accuracy alone instead of validation accuracy.
- Never experimenting with architecture at all and sticking to a first arbitrary guess.

---

## 10. Best Practices

### 10.1 Industry standards

Start from established architectures relevant to the problem type before customizing further.

### 10.2 Optimization techniques

Increase architecture capacity gradually monitoring validation performance at each step to avoid overfitting.

### 10.3 Performance recommendations

Balance architecture size against both available data volume and production compute budget.

---

## 11. Real-World Usage

### 11.1 Scaling depth

Microsoft Research's ResNet paper (2015) showed that adding skip connections let networks grow to 152 layers and still train well. It won the ImageNet 2015 classification challenge and changed how deep networks are built.

### 11.2 Scaling width and depth together

Google's EfficientNet paper (2019) scaled depth width and input resolution together with one rule instead of tuning each by hand and reached better accuracy with fewer parameters than earlier models.

### 11.3 Language models

Published Transformer language models are described mainly by their architecture numbers. GPT-3 for example was reported with 96 layers and a hidden size of 12,288 for its 175 billion parameter version.

### 11.4 Production architecture

Production teams usually keep a small set of tested architectures and pick a size from that family to fit their latency budget rather than designing new shapes for every product.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Experiment with several different architectures on the same dataset tracking performance and parameter count for each.

### 12.2 Step-by-step implementation

1. Build three networks with increasingly larger depth and width on the same problem.
2. Train and evaluate all three on the same training and validation split.
3. Compare validation performance and parameter count across the three.
4. Discuss which architecture best balances performance and cost for this problem.

### 12.3 Production-ready approach

A production-ready approach documents the chosen architecture and the experimentation that justified it supporting future maintenance and iteration.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is choosing an architecture by intuition alone. Another is a size bug where a layer's in_features does not match the previous layer's out_features which shows up as a shape error on the first forward pass.

### 13.2 Debugging techniques

If a model underperforms first check training accuracy. If it is low the model underfits so try a bigger architecture. If training is high and validation is low the model overfits so try a smaller one or more data. This one comparison tells you which direction to move.

### 13.3 Monitoring

Monitor both training and validation performance together to catch architecture-driven overfitting or underfitting.

### 13.4 Logging

Log the exact architecture depth width and parameter count alongside every experiment for easier comparison.

### 13.5 Security

Architecture itself rarely adds security risk. Very large models can memorise and leak rare training records more easily so models trained on private data deserve extra checks.

### 13.6 Cost optimization

Choose the smallest architecture that meets the accuracy target. Section 7 showed that a modest change in depth and width multiplied the parameters by 72 and serving cost grows with them.

---

## 14. Summary

### 14.1 Key takeaways

- Network architecture defines a network's depth width and connectivity pattern.
- A well-chosen architecture balances learning capacity against overfitting risk.
- Architecture choice significantly impacts both performance and production cost.

### 14.2 Important points to remember

- Start from established architectures for the relevant problem type.
- Increase capacity gradually monitoring validation performance.
- Balance architecture size against data volume and compute budget.

### 14.3 Quick revision

Network architecture the choice of depth width and connectivity is one of the most impactful design decisions in any deep learning project requiring genuine experimentation to get right. The next lesson covers the universal approximation theorem the theoretical guarantee behind why these architectures can work so well in the first place.

