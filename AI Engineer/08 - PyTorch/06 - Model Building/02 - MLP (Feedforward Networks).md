# MLP (Feedforward Networks)

*AI Engineer › PyTorch › Model Building* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/mlp-feedforward-networks

The previous lesson covered linear models fitting a simple straight-line relationship. This lesson covers the MLP or multilayer perceptron stacking several linear layers with activation functions between them to learn genuinely curved non-linear patterns.

![Data with a genuinely curved non-linear relationship MLP stacking several linear layers with activations between them resulting in model able to learn that complex non-linear pattern](../images/mlp-feedforward-networks/1785935243656-480158581.png)

*This is exactly what an MLP does: stacking linear layers and activations together to capture a relationship a single linear layer alone could never represent.*

---

## 1. Introduction

### 1.1 What is it?

A multilayer perceptron or MLP is a feedforward neural network that stacks several linear layers with activation functions between them. This lets it learn curved non-linear relationships in data.

Each hidden layer computes h = activation(W·x + b) and passes h on to the next layer. The last layer has no activation for regression or returns raw logits for classification. The word feedforward means data moves only forward from input to output. There are no loops and nothing from a later layer flows back into an earlier one during the forward pass.

### 1.2 Why does it exist?

MLPs exist because a linear model covered in the previous lesson can only fit a straight-line relationship. Stacking layers with non-linear activations lets a model capture far more complex real-world patterns.

### 1.3 Why should you learn it?

This builds directly on linear models covered in the previous lesson and activation functions covered in the Neural Network Basics module combining both into the first genuinely deep architecture in this category.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A skilled chef combines many individual ingredients and techniques in sequence to create a genuinely complex dish far beyond what any single ingredient alone could achieve. An MLP combines many layers that same way to capture a genuinely complex relationship.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's linear model baseline plateaued at a mediocre accuracy on a customer churn prediction problem since the real relationship between features and churn was genuinely curved and complex. Switching to an MLP with two hidden layers captured that complexity and improved accuracy noticeably.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A linear model covered in the previous lesson is limited to straight-line relationships. An MLP extends that same foundation with multiple layers and activations useful whenever the real relationship in a dataset is genuinely non-linear.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Hidden layer | A layer between the input and output that learns intermediate representations |
| Hidden units | How many neurons a hidden layer contains which controls its capacity |
| Feedforward | Data flows in one direction from input to output with no loops |
| Non-linearity | An activation such as ReLU that bends the output so stacked layers can fit curves |
| Universal approximation | The theorem that an MLP with one large enough hidden layer can approximate any continuous function on a bounded range. It says nothing about how easy that is to train |

### 3.2 Fundamental principles

A linear model covered earlier is one layer only straight-line relationships. An MLP instead has several layers with activations capturing genuinely non-linear patterns.

![Linear model covered earlier being one layer only straight-line relationships compared with MLP being several layers with activations capturing genuinely non-linear patterns](../images/mlp-feedforward-networks/1785935245814-147621657.png)

*This comparison shows exactly what an MLP adds over a linear model: the depth and non-linearity needed for genuinely complex patterns.*

### 3.3 Important components

- Hidden layers each learning increasingly complex intermediate representations of the input.
- Activation functions placed between layers providing the essential non-linearity.
- The output layer producing the model's final prediction from the last hidden layer's representation.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take input features and pass them into the first layer.
> - Apply an activation function after each hidden layer.
> - Pass the result through each additional hidden layer in sequence.
> - The final output layer produces the model's prediction.

### 4.2 Internal processing

Without an activation two linear layers are still one linear layer. W2·(W1·x + b1) + b2 equals (W2·W1)·x + (W2·b1 + b2) which is just a new weight matrix and a new bias. The code below proves it by building a single nn.Linear with those merged weights and getting exactly the same output.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
no_activation = nn.Sequential(nn.Linear(3, 5), nn.Linear(5, 2))

W1, b1 = no_activation[0].weight, no_activation[0].bias
W2, b2 = no_activation[1].weight, no_activation[1].bias
single = nn.Linear(3, 2)
with torch.no_grad():
    single.weight.copy_(W2 @ W1)
    single.bias.copy_(W2 @ b1 + b2)

x = torch.randn(4, 3)
print(torch.allclose(no_activation(x), single(x), atol=1e-6))

```

```text
True
```

ReLU breaks this collapse. It sets every negative value to zero so each hidden unit behaves like a hinge. Adding many hinges together lets the network build a curved shape out of straight pieces. More hidden units give more pieces and more layers let pieces be reused and combined.

![Taking input features and passing them into the first layer applying an activation function after each hidden layer passing the result through each additional hidden layer in sequence final output layer produces the model's prediction](../images/mlp-feedforward-networks/1785935247431-267016424.png)

*This flow is exactly the practical process behind data moving through a real MLP.*

### 4.3 Data flow

Reasons to use an MLP instead of a simple linear model include learning genuinely curved non-linear relationships more hidden layers and units increasing modeling capacity and serving as the foundation for many more specialized architectures.

![Why use an MLP instead of a simple linear model including learning genuinely curved non-linear relationships more hidden layers and units increasing modeling capacity and serving as the foundation for many more specialized architectures](../images/mlp-feedforward-networks/1785935249448-838840689.png)

*Recognizing these benefits together is exactly what a developer needs to see why an MLP is the natural next step once a linear model is not enough.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A problem needing to learn a genuinely non-linear pattern gets an MLP built from several linear layers with activations between them. Data flows through each hidden layer building increasingly complex features until a final layer produces a prediction capturing the non-linear pattern.

![A problem needing to learn a genuinely non-linear pattern MLP built from several linear layers with activations between them data flows through each hidden layer building increasingly complex features final layer produces a prediction capturing the non-linear pattern](../images/mlp-feedforward-networks/1785935251079-319958062.png)

*This end-to-end view is exactly how an MLP fits into a real problem needing genuinely non-linear modeling power.*

### 5.2 Component interaction

- The next lesson covers CNN basics specialized layers built for understanding images and spatial data.
- This builds directly on linear models covered in the previous lesson and activation functions covered in the Neural Network Basics module.
- It also connects to weight initialization covered in the Model Optimization module that becomes increasingly important as more layers are stacked together.

### 5.3 Scalability considerations

An MLP scales by adding more hidden layers or units though a very deep MLP without proper technique can become harder to train effectively.

### 5.4 Where it fits in production

Production teams use MLPs for tabular data with genuinely non-linear relationships and as building blocks within larger more specialized architectures.

---

## 6. Examples

### 6.1 Beginner example

Points in the square from −1 to 1 are labelled 1 when x1 and x2 have the same sign. No straight line can separate these four quadrants so a linear model stays at chance level while a one hidden layer MLP solves it.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
X = torch.rand(400, 2) * 2 - 1
y = ((X[:, 0] * X[:, 1]) > 0).float().unsqueeze(1)


def train(model, epochs=500):
    optimizer = torch.optim.Adam(model.parameters(), lr=0.02)
    loss_fn = nn.BCEWithLogitsLoss()
    for _ in range(epochs):
        optimizer.zero_grad()
        loss = loss_fn(model(X), y)
        loss.backward()
        optimizer.step()
    with torch.no_grad():
        return ((model(X) > 0).float() == y).float().mean().item()


linear = nn.Linear(2, 1)
mlp = nn.Sequential(nn.Linear(2, 16), nn.ReLU(), nn.Linear(16, 1))
print(f"Linear model accuracy: {train(linear):.2f}")
print(f"MLP accuracy: {train(mlp):.2f}")

```

```text
Linear model accuracy: 0.51
MLP accuracy: 1.00
```

### 6.2 Intermediate example

Building an MLP with two hidden layers and experimenting with different hidden unit counts. Use the class in section 7.1 and try hidden_size of 4 16 and 64 on the beginner example data while watching validation accuracy. Too few units underfit and very many can overfit a small dataset. nn.Sequential as used in 6.1 is a shorter way to write the same kind of model when the forward pass is a simple chain.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team builds an MLP with two hidden layers to predict customer churn capturing complex feature interactions a linear model completely missed meaningfully improving the accuracy of early churn detection.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is an MLP with two hidden layers written as an nn.Module class. It prints each parameter's shape so you can see where the parameter count comes from.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)


class MLP(nn.Module):
    def __init__(self, input_size, hidden_size, output_size):
        super().__init__()
        self.layer1 = nn.Linear(input_size, hidden_size)
        self.activation1 = nn.ReLU()
        self.layer2 = nn.Linear(hidden_size, hidden_size)
        self.activation2 = nn.ReLU()
        self.output_layer = nn.Linear(hidden_size, output_size)

    def forward(self, x):
        x = self.activation1(self.layer1(x))
        x = self.activation2(self.layer2(x))
        return self.output_layer(x)


if __name__ == "__main__":
    model = MLP(input_size=4, hidden_size=8, output_size=1)
    x = torch.rand(5, 4)

    prediction = model(x)
    print("Output shape:", tuple(prediction.shape))
    for name, p in model.named_parameters():
        print(name, tuple(p.shape))
    print("Total parameters:", sum(p.numel() for p in model.parameters()))

```

```text
Output shape: (5, 1)
layer1.weight (8, 4)
layer1.bias (8,)
layer2.weight (8, 8)
layer2.bias (8,)
output_layer.weight (1, 8)
output_layer.bias (1,)
Total parameters: 121
```

### 7.2 Code explanation

- MLP stacks two hidden layers each followed by a ReLU activation before a final output layer.
- The forward method chains these layers and activations together in sequence.
- A batch of 5 rows gives an output of shape (5, 1) because the model handles every row independently.
- The 121 parameters are 4×8 + 8 for layer1 then 8×8 + 8 for layer2 then 8×1 + 1 for the output layer.

### 7.3 Best coding practices

- Start with a small number of hidden layers and units increasing only if a simpler MLP underperforms.
- Always place an activation function between hidden layers never omitting it accidentally.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing nn.Linear and activation functions as the direct building blocks for an MLP.
- Scikit-learn providing a comparable MLPRegressor and MLPClassifier for simpler use cases.

### 8.2 Frameworks

Transformers covered later in this module contain an MLP block (two linear layers with an activation such as GELU) inside every layer. Most CNN image classifiers also end with one or more linear layers that act as a small MLP head.

### 8.3 Tools

Hyperparameter tuning tools commonly search over hidden layer count and size to find the best-performing MLP configuration.

### 8.4 When to use each

Use an MLP for tabular data with a genuinely non-linear relationship and a linear model first as a baseline to confirm the added complexity is worth it.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- An MLP learns genuinely curved non-linear relationships a linear model cannot represent.
- Adding more hidden layers and units increases its modeling capacity for more complex problems.

### 9.2 Drawbacks

- An MLP has more parameters and can overfit more easily than a simple linear model.
- A very deep MLP can be harder to train effectively without careful initialization and tuning.

### 9.3 Trade-offs

An MLP trades some of a linear model's simplicity and interpretability for genuinely greater non-linear modeling power.

### 9.4 Common mistakes

- Adding far more hidden layers or units than the problem genuinely needs risking overfitting on limited data.
- Forgetting an activation function between layers unintentionally collapsing the MLP back into a simple linear model.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice starts with a modest MLP size comparing against a linear baseline and increases capacity only when genuinely justified by validation performance.

### 10.2 Optimization techniques

Use proper weight initialization covered in the Model Optimization module especially as an MLP grows deeper with more layers.

### 10.3 Performance recommendations

Monitor training and validation loss closely as MLP size grows watching for overfitting that a simpler linear model would not have shown.

---

## 11. Real Company Usage

### 11.1 Recommendation models

Meta's open source DLRM recommendation model uses a bottom MLP for numeric features and a top MLP that combines feature interactions into a click probability. YouTube's published deep candidate generation model is also a stack of fully connected ReLU layers.

### 11.2 Inside every transformer

Every layer of GPT style and BERT style transformers contains a position wise feedforward network which is a two layer MLP. In large language models these MLP blocks hold a large share of all parameters.

### 11.3 Tabular data

For tables of numbers and categories MLPs are a common deep learning baseline. Gradient boosted trees such as XGBoost and LightGBM often match or beat them on such data so teams usually compare both.

### 11.4 Production architecture

A typical production architecture uses an MLP directly for tabular data problems or as a component embedded within a larger more specialized model.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build and train a small MLP on a sample non-linear dataset comparing it against a linear baseline.

### 12.2 Step-by-step implementation

1. Create a small sample dataset with a genuinely non-linear relationship between features and target.
2. Train a linear model and record its validation loss.
3. Train an MLP with one hidden layer on the same data and record its validation loss.
4. Compare the two results and discuss what the difference tells you about the data's relationship.

### 12.3 Production-ready approach

A production-ready approach starts with a modest MLP size compares against a linear baseline and monitors for overfitting as capacity grows.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is forgetting an activation function between two linear layers silently collapsing the MLP into a mathematically equivalent single linear layer.

### 13.2 Debugging techniques

When an MLP performs no better than a linear model check that every hidden layer is genuinely followed by an activation function.

### 13.3 Monitoring

Monitor training and validation loss together as MLP size grows catching overfitting before it becomes a serious problem.

### 13.4 Logging

Log MLP architecture details like layer sizes alongside training results supporting later comparison across model variants.

### 13.5 Security

An MLP that scores fraud or credit can be probed by someone who sends many inputs and watches the outputs to copy or game it. Rate limit the prediction API and return only what the caller needs such as a decision instead of the raw score.

### 13.6 Cost optimization

Starting with a modest MLP size and growing only when justified avoids unnecessary training and inference compute cost.

---

## 14. Summary

### 14.1 Key takeaways

- An MLP stacks several linear layers with activation functions between them.
- It learns genuinely curved non-linear relationships that a linear model cannot represent.
- It serves as a foundational building block for many more specialized architectures.

### 14.2 Important points to remember

- Always place an activation function between hidden layers.
- Compare against a linear baseline before committing to a larger MLP.
- The next lesson covers CNN basics specialized layers built for understanding images and spatial data.

### 14.3 Quick revision

An MLP stacks linear layers with activation functions between them letting it learn genuinely curved non-linear relationships a linear model cannot. The next lesson covers CNN basics specialized layers built for understanding images and spatial data.

