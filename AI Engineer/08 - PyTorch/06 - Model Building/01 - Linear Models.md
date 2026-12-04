# Linear Models

*AI Engineer › PyTorch › Model Building* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/linear-models

This module moves into building specific named architectures. This lesson covers linear models the simplest possible neural network fitting a straight-line relationship directly between input features and an output prediction.

![Input features with a roughly straight-line relationship linear model fitting a weighted sum directly to the output resulting in simple interpretable prediction from a straight-line fit](../images/linear-models/1785935149716-562233257.png)

*This is exactly what a linear model does: fitting a simple weighted sum of features directly to a prediction with no hidden complexity.*

---

## 1. Introduction

### 1.1 What is it?

A linear model predicts an output as a weighted sum of input features plus a bias term. In PyTorch it is a single nn.Linear layer with no hidden layers and no activation between input and output.

For three features x1 x2 and x3 the prediction is y = w1·x1 + w2·x2 + w3·x3 + b. The weights w1 to w3 and the bias b are the only things the model learns. nn.Linear(3, 1) stores the weights as a tensor of shape (1, 3) which is (out_features, in_features) and computes x @ weight.T + bias for a whole batch at once.

### 1.2 Why does it exist?

Linear models exist because many real relationships are genuinely close to linear and even when they are not a linear model gives a fast simple interpretable baseline to compare more complex models against.

### 1.3 Why should you learn it?

This starts the Model Building module building on torch.nn and layers covered in the Neural Network Basics module applying that foundation to the simplest possible real architecture.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A simple rule like "every extra hour of study adds roughly two points to a test score" captures a genuinely useful straight-line relationship without needing a complicated model. A linear model captures that same kind of simple direct relationship.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team jumped straight to a complex deep model for a pricing problem only to find a simple linear model trained in minutes performed almost as well since the underlying relationship between features and price was genuinely close to linear. That baseline saved significant time and complexity.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> torch.nn and layers covered in the Neural Network Basics module provide the building blocks. A linear model is the simplest possible way to use them a single layer useful as a fast interpretable starting point before reaching for anything more complex.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Weight | A learned number multiplied by one input feature scaling its influence |
| Bias | A learned constant added to the weighted sum shifting the prediction |
| Linear regression | A linear model that predicts a number and is trained with mean squared error (nn.MSELoss) |
| Logistic regression | A linear model for yes or no labels. The output (a logit) goes through a sigmoid to become a probability and it is trained with nn.BCEWithLogitsLoss |
| Logit | The raw score from the linear layer before any sigmoid or softmax |

### 3.2 Fundamental principles

A deep multi-layer model covered next uses many layers to capture complex patterns. A linear model instead uses one layer a simple directly interpretable relationship.

![A deep multi-layer model covered next using many layers for complex patterns compared with linear model using one layer a simple directly interpretable relationship](../images/linear-models/1785935153566-457813076.png)

*This comparison shows exactly where a linear model sits: the simplest possible starting point before adding any real complexity.*

### 3.3 Important components

- Weights one learned number per input feature controlling its influence on the prediction.
- The bias a single learned constant shifting the entire prediction up or down.
- The nn.Linear layer PyTorch's direct implementation of this weighted-sum-plus-bias computation.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take input features for one example.
> - Multiply each feature by its learned weight and sum them.
> - Add a bias term to the weighted sum.
> - The final sum is the model's direct prediction.

### 4.2 Internal processing

Inside nn.Linear the forward pass is a single matrix multiply plus an add. A batch X of shape (batch, 3) is multiplied by weight.T of shape (3, 1) giving (batch, 1) and the bias is broadcast and added to every row. The small check below sets the weights by hand and shows that the layer gives exactly the same number as the formula: 2·1 − 1·2 + 0.5·3 + 4 = 5.5.

```python
import torch
import torch.nn as nn

layer = nn.Linear(3, 1)
with torch.no_grad():
    layer.weight.copy_(torch.tensor([[2.0, -1.0, 0.5]]))
    layer.bias.fill_(4.0)

x = torch.tensor([[1.0, 2.0, 3.0]])
manual = x @ layer.weight.T + layer.bias
print(layer(x).item(), manual.item())

```

```text
5.5 5.5
```

During training autograd computes the gradient of the loss with respect to weight and bias and the optimizer nudges them. For mean squared error the loss surface of a linear model is a simple bowl with one lowest point so gradient descent reliably finds it when the learning rate is sensible.

![Taking input features for one example multiplying each feature by its learned weight and summing them adding a bias term to the weighted sum final sum is the model's direct prediction](../images/linear-models/1785935155744-221802683.png)

*This flow is exactly the practical process behind a linear model's prediction start to finish.*

### 4.3 Data flow

Reasons to start with a linear model before anything more complex include being fast to train and easy to understand directly giving a strong simple baseline to compare complex models against and working well when the real relationship is genuinely linear.

![Why start with a linear model before anything more complex including being fast to train and easy to understand directly giving a strong simple baseline to compare complex models against and working well when the real relationship is genuinely linear](../images/linear-models/1785935157584-490355157.png)

*Recognizing these benefits together is exactly what a developer needs to see why starting simple with a linear model is almost always a smart first step.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A problem needing a fast interpretable first model gets a linear model built from a single nn.Linear layer. The weighted sum of features is computed directly as the prediction establishing a baseline performance before trying a more complex model.

![A problem needing a fast interpretable first model linear model built from a single nn.Linear layer weighted sum of features computed directly as the prediction baseline performance established before trying a more complex model](../images/linear-models/1785935159458-321774970.png)

*This end-to-end view is exactly how a linear model fits into a real project as the fast simple first step.*

### 5.2 Component interaction

- The next lesson covers MLP feedforward networks stacking layers to learn genuinely non-linear patterns.
- This starts the Model Building module building on torch.nn and layers covered in the Neural Network Basics module.
- It also connects to weight initialization covered in the Model Optimization module that matters even for a simple linear model's starting weights.

### 5.3 Scalability considerations

A linear model scales to a large number of features easily since it remains just one weighted sum regardless of how many inputs it has.

### 5.4 Where it fits in production

Production teams use linear models both as a fast interpretable baseline and when the underlying relationship is genuinely simple as the final deployed model itself.

---

## 6. Examples

### 6.1 Beginner example

Building a linear model on data whose true rule is y = 3·x1 − 2·x2 + 0.5·x3 + 1 plus a little noise and checking that training recovers that rule. The full code is in section 7.1 and the learned weights come out as 2.99 −2.0 and 0.5 with a bias of 1.0.

### 6.2 Intermediate example

A linear model for classification. Students pass when hours studied plus five times attendance is above 7. The features are standardised (mean 0 and standard deviation 1) before training so that the learned weights can be compared fairly.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
hours = torch.rand(300, 1) * 10
attendance = torch.rand(300, 1)
X = torch.cat([hours, attendance], dim=1)
X = (X - X.mean(dim=0)) / X.std(dim=0)
passed = ((hours + 5 * attendance) > 7).float()

model = nn.Linear(2, 1)
loss_fn = nn.BCEWithLogitsLoss()
optimizer = torch.optim.Adam(model.parameters(), lr=0.05)

for epoch in range(300):
    optimizer.zero_grad()
    loss = loss_fn(model(X), passed)
    loss.backward()
    optimizer.step()

with torch.no_grad():
    probs = torch.sigmoid(model(X))
    accuracy = ((probs > 0.5).float() == passed).float().mean()
print("Accuracy:", round(accuracy.item(), 3))
print("Weights:", [round(w, 2) for w in model.weight.squeeze().tolist()])

```

```text
Accuracy: 0.997
Weights: [4.79, 2.51]
```

Hours gets the bigger weight even though attendance has the bigger coefficient in the raw rule. That is because hours vary over a range of 10 while attendance varies over a range of 1. Once both are standardised the weight measures the effect of one standard deviation of change which is the fair way to read feature importance.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team builds a linear model as their first baseline for a pricing problem discovering it captures most of the signal in the data and only reaches for a more complex model after confirming the linear baseline genuinely leaves meaningful accuracy on the table.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete linear regression model trained on synthetic data where we know the true weights so we can check what the model learned.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)


class LinearModel(nn.Module):
    def __init__(self, num_features):
        super().__init__()
        self.linear = nn.Linear(num_features, 1)

    def forward(self, x):
        return self.linear(x)


X = torch.randn(200, 3)
true_w = torch.tensor([[3.0], [-2.0], [0.5]])
y = X @ true_w + 1.0 + 0.1 * torch.randn(200, 1)

model = LinearModel(num_features=3)
optimizer = torch.optim.SGD(model.parameters(), lr=0.1)
loss_fn = nn.MSELoss()

for epoch in range(100):
    optimizer.zero_grad()
    loss = loss_fn(model(X), y)
    loss.backward()
    optimizer.step()

print("Final loss:", round(loss.item(), 4))
print("Learned weights:", [round(w, 2) for w in model.linear.weight.squeeze().tolist()])
print("Learned bias:", round(model.linear.bias.item(), 2))
print("Weight shape:", tuple(model.linear.weight.shape))

```

```text
Final loss: 0.0114
Learned weights: [2.99, -2.0, 0.5]
Learned bias: 1.0
Weight shape: (1, 3)
```

### 7.2 Code explanation

- LinearModel wraps a single nn.Linear layer which is the entire architecture of this model.
- The forward method directly returns the linear layer's output with no activation or additional layers.
- The data is generated from known weights 3 −2 and 0.5 and bias 1 so the learned values 2.99 −2.0 0.5 and 1.0 prove that training worked.
- The weight shape (1, 3) is (out_features, in_features) which is the layout every nn.Linear uses.

### 7.3 Best coding practices

- Always try a linear model first as a fast baseline before building something more complex.
- Standardise features before comparing weights. A raw weight depends on the unit of its feature so it is not a fair importance score on its own.
- For classification return raw logits from the model and use nn.BCEWithLogitsLoss or nn.CrossEntropyLoss instead of adding a sigmoid or softmax inside forward.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing nn.Linear as the direct building block for a linear model.
- scikit-learn providing LinearRegression Ridge and LogisticRegression which solve the same models with classical solvers and are handy for checking your PyTorch result.
- statsmodels providing OLS with p values and confidence intervals when you need statistical inference about each coefficient.

### 8.2 Frameworks

Model comparison frameworks commonly include a linear model as the required baseline before evaluating any more complex architecture.

### 8.3 Tools

statsmodels and scikit-learn report a linear model's coefficients directly. With standardised features these coefficients tell you which features push a prediction up or down and by how much.

### 8.4 When to use each

Use a linear model when the relationship is genuinely close to linear or as a fast baseline and an MLP covered next when a genuinely non-linear pattern needs capturing.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A linear model is fast to train and directly interpretable through its learned weights.
- It gives a strong simple baseline that any more complex model should meaningfully beat to justify its added complexity.

### 9.2 Drawbacks

- A linear model cannot capture a genuinely curved or complex relationship in the data.
- It underperforms significantly when the real relationship is far from linear.

### 9.3 Trade-offs

A linear model trades modeling power for speed simplicity and interpretability a trade worth making whenever the relationship is genuinely close to linear.

### 9.4 Common mistakes

- Jumping straight to a complex model without ever trying a linear baseline for comparison.
- Expecting a linear model to capture a genuinely non-linear relationship it fundamentally cannot represent.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice always establishes a linear baseline before investing in a more complex model using the gap between them to justify added complexity.

### 10.2 Optimization techniques

Standardise inputs so gradient descent converges quickly and weights are comparable. If the model overfits on many features add L2 regularisation through the optimizer's weight_decay argument.

### 10.3 Performance recommendations

Compare a linear model's validation performance directly against any more complex model confirming the added complexity is genuinely worth it.

---

## 11. Real Company Usage

### 11.1 Click through rate prediction

Google's 2013 paper "Ad Click Prediction: a View from the Trenches" describes a large scale logistic regression system for predicting ad clicks. Linear models were the standard for click prediction for years because they train fast on billions of rows and are easy to debug.

### 11.2 Wide and Deep models

Google's Wide and Deep model for app recommendations in Google Play pairs a wide linear part with a deep network. The linear part memorises simple feature combinations while the deep part generalises. It shows that linear layers stay useful even inside larger systems.

### 11.3 Credit scoring

Banks and lenders widely use logistic regression scorecards for credit risk because each weight can be explained to a customer or a regulator. This interpretability is often worth more than a small gain in accuracy.

### 11.4 Production architecture

A typical production architecture establishes a linear model baseline early in a project using it both as a sanity check and a benchmark for any later more complex model.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build and train a small linear model on a sample dataset then inspect its learned weights.

### 12.2 Step-by-step implementation

1. Create a small sample dataset with three numeric features and one numeric target.
2. Build a linear model and train it for a few epochs using a training loop.
3. Print the model's learned weights and bias after training.
4. Discuss which feature appears to have the largest influence on the prediction based on its weight.

### 12.3 Production-ready approach

A production-ready approach always tries a linear baseline first inspects learned weights for insight and only adds complexity when genuinely justified by performance gains.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is expecting a linear model to fit data with a genuinely curved relationship leading to consistently poor predictions no amount of extra training fixes.

### 13.2 Debugging techniques

When a linear model performs poorly plot predictions against actual values to check whether the underlying relationship is genuinely non-linear.

### 13.3 Monitoring

Monitor a deployed linear model's performance over time watching for drift that might signal the underlying relationship has changed.

### 13.4 Logging

Log a linear model's learned weights after training supporting later comparison and interpretation of feature importance.

### 13.5 Security

Because a linear model's weights are easy to read anyone with access to the model file can see exactly how each feature affects the output. If the model scores fraud or credit risk keep the weights private so people cannot learn how to game the score.

### 13.6 Cost optimization

A linear model trains and runs inference extremely cheaply making it an attractive option whenever it meets the required accuracy.

---

## 14. Summary

### 14.1 Key takeaways

- A linear model predicts an output as a weighted sum of features plus a bias using a single layer.
- It is fast interpretable and a strong first baseline before trying anything more complex.
- It cannot capture a genuinely non-linear relationship in the data.

### 14.2 Important points to remember

- Always establish a linear baseline before building a more complex model.
- Inspect learned weights directly for genuine interpretable insight.
- The next lesson covers MLP feedforward networks stacking layers to learn genuinely non-linear patterns.

### 14.3 Quick revision

A linear model fits a simple interpretable weighted-sum relationship between features and a prediction making it a fast and valuable first baseline. The next lesson covers MLP feedforward networks stacking layers to learn genuinely non-linear patterns.

