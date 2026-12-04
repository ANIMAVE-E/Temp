# Feature Scaling

*AI Engineer › Deep Learning Fundamentals › Normalization Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/feature-scaling

The previous module covered regularization a set of techniques for keeping a trained model from overfitting. This module covers normalization a set of techniques for keeping signals stable as they flow through a network. It starts with feature scaling which you first met in the Feature Scaling module of Machine Learning Fundamentals. Here the focus is on why it matters so much for gradient based training of neural networks.

![Features on very different scales rescaled to a comparable range making learning easier](../images/feature-scaling/1785843190936-676082110.png)

*This is exactly what feature scaling does: it brings features onto comparable scales so the network learns from them more evenly.*

---

## 1. Introduction

### 1.1 What is it?

Feature scaling transforms input features so they share a similar range or distribution rather than leaving them on wildly different original scales.

### 1.2 Why does it exist?

Feature scaling exists because features with very different scales can cause a model to pay uneven attention to them and can slow down or destabilize training.

### 1.3 Why should you learn it?

Feature scaling is one of the most basic and essential preprocessing steps in machine learning and it sets up the deeper normalization techniques covered throughout the rest of this module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Comparing a person's height in centimeters against their income in dollars directly would make income appear to dominate simply because its numbers are much larger even if height matters just as much. Feature scaling puts both onto a comparable footing before any comparison is made.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team combining features like age in the tens and income in the tens of thousands in the same model finds training is slow and unstable. Feature scaling directly addresses this scale mismatch.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without feature scaling features with naturally larger numeric ranges can dominate a model's learning process regardless of their actual importance.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Feature scaling | Transforming input features to share a similar range or distribution |
| Standardization (z score) | (x − mean) / standard deviation so the feature has mean 0 and standard deviation 1 |
| Min max scaling | (x − min) / (max − min) so the feature lies between 0 and 1. Often loosely called normalization |
| Robust scaling | (x − median) / interquartile range so a few extreme outliers do not squash everyone else |

### 3.2 Fundamental principles

Features with very different original ranges can cause a model to treat them unevenly during training. Feature scaling brings all features onto a similar range before training begins giving each one a fair starting influence.

![A feature with a huge range like income and a feature with a tiny range like a percentage both causing the model to pay uneven attention to each feature](../images/feature-scaling/1785763114331-817742358.png)

*This uneven attention is exactly the problem feature scaling is designed to prevent.*

### 3.3 Important components

- Standardization that centers a feature around zero with unit variance.
- Min-max normalization that rescales a feature into a fixed range like zero to one.
- The choice of scaling method that depends on the feature's distribution and the model being used.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Calculate summary statistics for each feature such as mean and standard deviation or minimum and maximum.
> - Choose a scaling method such as standardization or min-max normalization.
> - Apply this transformation to every value of that feature.
> - Use these same statistics to scale new data consistently at inference time.

### 4.2 Internal processing

Internally scaling statistics are calculated once from the training data then reused to transform both training and future data consistently.

Why does a neural network care? The gradient for a weight is proportional to the input it multiplies. If income is in lakhs of rupees and age is in years the income weight gets gradients thousands of times larger. One learning rate cannot suit both: a rate small enough to keep the income weight stable barely moves the age weight. The loss surface becomes a long narrow valley and gradient descent zigzags across it. After scaling the valley is closer to a round bowl and a single learning rate works for every weight.

### 4.3 Data flow

Raw feature values flow through the scaling transformation before ever reaching the model so the model always sees consistently scaled input data.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Raw features often sit on very different scales. Feature scaling brings them to a similar range so the model treats every feature fairly during training.

![Raw features on very different scales feature scaling bringing them to a similar range and the model treating every feature fairly during training](../images/feature-scaling/1785763115745-605765148.png)

*This fair treatment across features is the entire practical benefit of feature scaling.*

### 5.2 Component interaction

- Feature scaling is applied to raw inputs before they reach the network.
- Batch normalization covered next applies a related standardization step inside the network on every mini batch.
- Well scaled inputs make gradient descent and optimizers from Module 5 Backpropagation & Optimization faster and more stable and they let initialization schemes such as Xavier and He from Module 6 work as designed because those assume inputs of roughly unit scale.
- L1 and L2 penalties from Module 7 only treat features fairly when the features are on comparable scales.

### 5.3 Scalability considerations

Feature scaling adds negligible computational cost since scaling statistics are calculated once and then applied with simple arithmetic.

### 5.4 Where it fits in production

Feature scaling is a standard near-universal preprocessing step in production machine learning pipelines applied before data ever reaches the model.

---

## 6. Examples

### 6.1 Beginner example

Five customers with age in years and annual income in rupees. The last customer earns 25 lakh which is an outlier. Compare three scikit-learn scalers.

```python
import numpy as np
from sklearn.preprocessing import MinMaxScaler, RobustScaler, StandardScaler

X = np.array([[25, 30000], [32, 52000], [41, 85000], [29, 41000], [38, 2500000]], dtype=float)

for scaler in [StandardScaler(), MinMaxScaler(), RobustScaler()]:
    print(type(scaler).__name__)
    print(np.round(scaler.fit_transform(X), 2))
```

```text
StandardScaler
[[-1.37 -0.52]
 [-0.17 -0.5 ]
 [ 1.37 -0.47]
 [-0.69 -0.51]
 [ 0.86  2.  ]]
MinMaxScaler
[[0.   0.  ]
 [0.44 0.01]
 [1.   0.02]
 [0.25 0.  ]
 [0.81 1.  ]]
RobustScaler
[[-0.78 -0.5 ]
 [ 0.    0.  ]
 [ 1.    0.75]
 [-0.33 -0.25]
 [ 0.67 55.64]]
```

StandardScaler gives both columns mean 0 and standard deviation 1. MinMaxScaler squeezes income into 0 to 1 but because of the outlier the four normal incomes all end up between 0 and 0.02 so the model can barely tell them apart. RobustScaler uses the median and interquartile range so normal incomes keep a useful spread and only the outlier gets a big value (55.64). Choose the scaler after looking at the distribution.

### 6.2 Intermediate example

The same linear model is trained with plain gradient descent on raw age and income and then on standardized features.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
age = torch.randint(21, 60, (500, 1)).float()
income = torch.randint(20000, 200000, (500, 1)).float()
X_raw = torch.cat([age, income], dim=1)
y = 0.05 * age + 0.00002 * income + 0.1 * torch.randn(500, 1)

def train(X, lr):
    torch.manual_seed(1)
    model = nn.Linear(2, 1)
    optimizer = torch.optim.SGD(model.parameters(), lr=lr)
    for step in range(200):
        optimizer.zero_grad()
        loss = nn.functional.mse_loss(model(X), y)
        loss.backward()
        optimizer.step()
    return loss.item()

mean, std = X_raw.mean(dim=0), X_raw.std(dim=0)
X_scaled = (X_raw - mean) / std

for lr in [1e-10, 1e-11]:
    print(f"Raw features    lr={lr}: final loss {train(X_raw, lr):.4f}")
print(f"Scaled features lr=0.1  : final loss {train(X_scaled, 0.1):.4f}")
```

```text
Raw features    lr=1e-10: final loss nan
Raw features    lr=1e-11: final loss 37.3903
Scaled features lr=0.1  : final loss 0.0090
```

On raw features a learning rate of 1e-10 is already too high for the income weight and the loss explodes to nan. Dropping to 1e-11 keeps it stable but then the age weight barely learns and the loss is stuck at 37. With standardized features a normal learning rate of 0.1 converges to a loss of 0.009 in the same 200 steps. That is the practical reason every neural network pipeline scales its inputs.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Image models divide pixel values by 255 and then standardize each colour channel with fixed mean and standard deviation values (for example the ImageNet values 0.485 0.456 0.406 and 0.229 0.224 0.225 used by torchvision pretrained models). Tabular models fit a scaler on training data and ship it together with the model.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that keeps the scaler and the model together in a scikit-learn Pipeline so the same statistics are used during training and prediction and saves both in one file.

```python
import joblib
import numpy as np
from sklearn.linear_model import Ridge
from sklearn.model_selection import train_test_split
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

rng = np.random.default_rng(0)
age = rng.integers(21, 60, 400)
income = rng.integers(20000, 200000, 400)
X = np.column_stack([age, income]).astype(float)
y = 0.05 * age + 0.00002 * income + rng.normal(scale=0.1, size=400)

X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.25, random_state=0)

pipeline = make_pipeline(StandardScaler(), Ridge(alpha=1.0))
pipeline.fit(X_train, y_train)

scaler = pipeline.named_steps["standardscaler"]
print("Learned mean :", [round(v, 1) for v in scaler.mean_.tolist()])
print("Learned scale:", [round(v, 1) for v in scaler.scale_.tolist()])
print("Test R2:", round(pipeline.score(X_test, y_test), 3))

joblib.dump(pipeline, "scaled_model.joblib")
loaded = joblib.load("scaled_model.joblib")
new_customer = np.array([[30, 60000]])
print("Prediction for age 30 income 60000:", round(float(loaded.predict(new_customer)[0]), 3))
```

```text
Learned mean : [41.0, 115464.5]
Learned scale: [11.6, 51848.1]
Test R2: 0.991
Prediction for age 30 income 60000: 2.709
```

### 7.2 Code explanation

- make_pipeline(StandardScaler(), Ridge()) fits the scaler on the training rows only and then fits the model on the scaled rows.
- mean_ and scale_ are the statistics learned from training data. They are reused for every future input.
- pipeline.score and loaded.predict scale new data automatically with the stored statistics so there is no way to forget the step.
- joblib.dump saves the scaler and model together which avoids the classic bug of a model in production receiving unscaled inputs.

### 7.3 Best coding practices

- Always fit the scaler only on training data never on validation or test data to avoid leaking information.
- Save the fitted scaler alongside the trained model so new data can be scaled consistently at inference time.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn: StandardScaler and MinMaxScaler and RobustScaler and Pipeline.
- torchvision: v2.Normalize for per channel image standardization.
- Keras: the Normalization preprocessing layer which learns mean and variance with adapt() and becomes part of the saved model.
- TensorFlow Transform: scale_to_z_score computes statistics over the full training set and embeds them in the serving graph.

### 8.2 Frameworks

Most machine learning frameworks either provide built-in scaling utilities or make it easy to apply scaling as a preprocessing step.

### 8.3 Tools

Data preprocessing pipelines often bundle feature scaling together with other transformations applied consistently across training and inference.

### 8.4 When to use each

- Standardization: the default for neural network inputs.
- Min max scaling: when a bounded 0 to 1 range is needed and there are no big outliers. Pixels divided by 255 are an example.
- Robust scaling: when a feature has heavy outliers such as income or transaction amount. A log transform before scaling also helps for such skewed money columns.
- No scaling: tree models such as random forests and gradient boosting do not need it because they split on thresholds.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gives every feature a fair comparable influence during training.
- Often speeds up and stabilizes optimization covered in earlier modules of this course.

### 9.2 Drawbacks

- Requires storing scaling statistics and applying them consistently at inference time.
- Choosing the wrong scaling method for a feature's distribution can be less effective.

### 9.3 Trade-offs

Feature scaling adds a small preprocessing step and bookkeeping requirement in exchange for meaningfully more stable and fair model training.

### 9.4 Common mistakes

- Fitting the scaler on the full dataset including validation or test data that leaks information.
- Forgetting to apply the same scaling to new data at inference time.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice fits scaling statistics only on training data and applies them consistently everywhere else.

### 10.2 Optimization techniques

Choose a scaling method that matches the distribution of each feature rather than applying the same method blindly to every feature.

### 10.3 Performance recommendations

Save the fitted scaler alongside the trained model as part of the deployment package ensuring consistent behavior in production.

---

## 11. Real Company Usage

### 11.1 Google

TensorFlow Transform which is part of Google's TFX platform provides scale_to_z_score and scale_to_0_1. It computes the statistics in a full pass over training data and bakes them into the exported model so serving uses exactly the same scaling.

### 11.2 PyTorch torchvision

torchvision documents that its pretrained ImageNet models expect inputs scaled to 0 to 1 and normalized with mean 0.485 0.456 0.406 and standard deviation 0.229 0.224 0.225.

### 11.3 Microsoft

Microsoft's ML.NET library ships NormalizeMeanVariance and NormalizeMinMax transforms that are saved inside the trained model pipeline.

### 11.4 scikit-learn

scikit-learn's Pipeline exists largely to keep preprocessing such as scaling tied to the model so cross validation does not leak test statistics into training.

### 11.5 Production architecture

In production the scaler is a versioned artifact stored with the model or built into it. Feature stores and monitoring jobs compare live feature distributions with the training statistics to catch drift.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a model on raw unscaled features and compare its training behavior against the same model trained on scaled features.

### 12.2 Step-by-step implementation

1. Create a dataset with features on very different numeric scales.
2. Train a model directly on the raw unscaled features.
3. Apply feature scaling and train an identical model on the scaled features.
4. Compare training speed and stability between the two versions.

### 12.3 Production-ready approach

A production-ready approach always scales features consistently saving the fitted scaler alongside the model for use at inference time.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is fitting a new scaler on production data at inference time instead of reusing the scaler fitted during training causing inconsistent scaling.

### 13.2 Debugging techniques

If a model performs well in testing but poorly in production check whether the same scaling statistics are being applied consistently in both places.

### 13.3 Monitoring

Monitor the distribution of incoming production features to detect drift away from the ranges seen during training.

### 13.4 Logging

Log which scaling method and statistics were used saved alongside the trained model itself.

### 13.5 Security

Feature scaling has no special security risk. Do validate inputs before scaling: an absurd value such as an income of 10 crore typed by mistake becomes a huge scaled value that can push a model into strange predictions.

### 13.6 Cost optimization

Well-scaled features can speed up training convergence reducing the overall compute cost of reaching a good model.

---

## 14. Summary

### 14.1 Key takeaways

- Feature scaling transforms input features to share a similar range or distribution.
- It gives every feature fair comparable influence during training.
- Scaling statistics must be reused consistently between training and inference.

### 14.2 Important points to remember

- Fit scaling statistics only on training data.
- Save the fitted scaler alongside the trained model.
- The next lesson covers batch normalization that applies a related idea continuously inside the network.

### 14.3 Quick revision

Feature scaling transforms raw input features onto a similar range giving every feature fair influence and helping training converge faster. The next lesson covers batch normalization that scales activations continuously inside the network rather than just once at the input.

