# Logistic Regression

*AI Engineer › Machine Learning Fundamentals › Classification Algorithms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/logistic-regression

The previous module covered predicting numeric values through regression. This module moves to a different task which is predicting categories. It starts with logistic regression.

![A weighted sum of inputs squashed by a sigmoid curve into a class probability](../images/logistic-regression/1785841972083-846607075.png)

*This is exactly what logistic regression does: it turns a weighted sum into a probability using a sigmoid curve.*

---

## 1. Introduction

### 1.1 What is it?

Logistic regression predicts the probability that a row belongs to the positive class such as spam or churned or defaulted. It computes a weighted sum of the features just like linear regression. Then it passes that sum through the sigmoid function so the output always lies between 0 and 1. A threshold turns the probability into a class label.

In symbols z = w1x1 + w2x2 + ... + b and p = 1 / (1 + e^(-z)). The sum z is called the log-odds or logit because log(p / (1 - p)) = z. So logistic regression is a linear model of the log-odds and not of the probability itself.

### 1.2 Why does it exist?

Despite its name logistic regression is a classification method. Plain linear regression on 0 and 1 labels can predict values like 1.4 or -0.3 which are not valid probabilities. The sigmoid fixes this by squeezing any number into the range 0 to 1 while keeping the model simple and linear inside.

### 1.3 Why should you learn it?

Logistic regression is the standard baseline for classification. It trains in seconds and gives calibrated looking probabilities and its coefficients can be read as odds ratios. Every other classifier in this module is usually compared against it. It is also the building block of the output layer of neural network classifiers.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A doctor estimating the probability a patient has a certain condition then making a yes-or-no diagnosis based on that probability mirrors exactly how logistic regression works.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A company wants to predict whether a customer will churn a clear yes-or-no outcome. Logistic regression estimates the probability of churn and converts it into a final prediction.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without logistic regression many straightforward yes-or-no prediction problems would require unnecessarily complex algorithms to solve.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Sigmoid function | 1 / (1 + e^(-z)). The S-shaped curve that turns any number into a probability between 0 and 1 |
| Log-odds (logit) | log(p / (1 - p)). Logistic regression models this as a straight line of the features |
| Odds ratio | e raised to a coefficient. It is how much the odds multiply when that feature goes up by one unit |
| Log loss | Also called binary cross-entropy. The loss logistic regression minimises during training. Confident wrong predictions are punished heavily |
| Decision boundary | The set of points where the predicted probability equals the threshold. For one feature and threshold 0.5 it is x = -b / w |
| Binary classification | A classification problem with exactly two possible classes |

### 3.2 Fundamental principles

Logistic regression learns weights so that the predicted probabilities match the observed labels as closely as possible. It does this by minimising log loss which equals -[y log(p) + (1 - y) log(1 - p)] averaged over rows. There is no closed form answer like ordinary least squares so scikit-learn uses an iterative solver called lbfgs by default.

![A raw input value being squashed by an S-shaped curve into a probability between zero and one](../images/logistic-regression/1785746473372-641982.png)

*This sigmoid transformation is exactly what allows logistic regression to output genuine usable probabilities.*

### 3.3 Important components

- The linear score z built from coefficients and an intercept.
- The sigmoid function that converts z into a probability.
- The decision threshold which is 0.5 by default and can be tuned.
- Regularisation which scikit-learn applies by default through C=1.0. A smaller C means a stronger penalty on large coefficients.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Split your data into training and test sets.
> - Scale numeric features and encode categorical ones inside a Pipeline.
> - Fit a logistic regression model. The solver adjusts the weights to minimise log loss.
> - Get probabilities on the test set with predict_proba and apply a threshold to get final classes.

### 4.2 Internal processing

![A predicted probability above 0.5 being classified as positive class and below 0.5 being classified as negative class](../images/logistic-regression/1785746474857-215799581.png)

*This threshold-based decision is exactly how logistic regression converts a probability into an actual final prediction.*

### 4.3 Data flow

A new row is turned into a score z using the learned weights. The sigmoid converts z into a probability. The threshold converts the probability into a class. With more than two classes scikit-learn fits a multinomial model that uses the softmax function to give one probability per class.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers a mathematical formula-based approach to classification. The next lesson covers a very different similarity-based approach called K-Nearest Neighbors.

![This lesson covering a mathematical formula-based approach with the next lesson covering a similarity-based approach instead](../images/logistic-regression/1785746476229-681616616.png)

*Logistic regression represents one entire family of classification algorithms. The next lesson introduces a genuinely different one.*

### 5.2 Component interaction

- Logistic regression uses the feature scaling and encoding covered in Modules 5 and 6 inside a Pipeline.
- The threshold tuning covered in Module 7 directly changes where its decision boundary sits.
- Its evaluation uses metrics such as AUC and log loss covered in Module 17.

### 5.3 Scalability considerations

Logistic regression trains fast even on millions of rows. For very large or streaming data scikit-learn's SGDClassifier with loss="log_loss" trains the same model with stochastic gradient descent.

### 5.4 Where it fits in production

Production systems commonly use logistic regression for its speed and interpretability especially as a strong baseline classification model.

---

## 6. Examples

### 6.1 Beginner example

Fit a model that predicts whether a student passes from hours studied. Then compute the sigmoid by hand and check it against predict_proba.

```python
import numpy as np
import pandas as pd
from sklearn.linear_model import LogisticRegression

data = pd.DataFrame({
    "hours_studied": [1, 2, 2.5, 3, 3.5, 4, 4.5, 5, 5.5, 6, 7, 8],
    "passed":        [0, 0, 0,   0, 1,   0, 1,   1, 0,   1, 1, 1]
})
X = data[["hours_studied"]]
y = data["passed"]

model = LogisticRegression().fit(X, y)
w = model.coef_[0][0]
b = model.intercept_[0]

print(f"w = {w:.3f}  b = {b:.3f}")
print(f"Odds of passing multiply by {np.exp(w):.2f} for every extra hour")
print(f"50 percent boundary at {-b / w:.2f} hours")
for hours in [2, 4, 6]:
    z = w * hours + b
    p = 1 / (1 + np.exp(-z))
    print(f"{hours} hours: z = {z:.2f}  sigmoid(z) = {p:.3f}  predict_proba = {model.predict_proba(pd.DataFrame({'hours_studied': [hours]}))[0, 1]:.3f}")
```

This prints w = 0.860 and b = -3.687. Each extra hour multiplies the odds of passing by 2.36. The 50 percent boundary sits at 4.29 hours. At 2 hours z is -1.97 and the probability is 0.123. At 4 hours it is 0.439 and at 6 hours it is 0.814. The hand computed sigmoid matches predict_proba exactly which shows there is nothing hidden inside the model.

### 6.2 Intermediate example

Train on an imbalanced dataset where only 15 percent of rows are positive and compare the default 0.5 threshold with 0.3.

```python
import numpy as np
from sklearn.datasets import make_classification
from sklearn.model_selection import train_test_split
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import accuracy_score, recall_score, precision_score

X, y = make_classification(n_samples=3000, n_features=6, n_informative=4, weights=[0.85, 0.15], random_state=0)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.3, stratify=y, random_state=0)

model = make_pipeline(StandardScaler(), LogisticRegression())
model.fit(X_train, y_train)
proba = model.predict_proba(X_test)[:, 1]

for threshold in [0.5, 0.3]:
    pred = (proba >= threshold).astype(int)
    print(f"threshold={threshold}  accuracy={accuracy_score(y_test, pred):.3f}  precision={precision_score(y_test, pred):.3f}  recall={recall_score(y_test, pred):.3f}")
```

At threshold 0.5 accuracy is 0.881 but recall is only 0.305 so the model misses about 70 percent of positive cases. At threshold 0.3 recall rises to 0.518 while precision falls from 0.827 to 0.537 and accuracy dips to 0.854. The probabilities did not change. Only the cut-off moved. This is why you should look at probabilities and pick the threshold that fits the cost of each type of mistake.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Banks and NBFCs have long built credit scorecards on logistic regression. Each coefficient converts into points on a scorecard that a credit officer or regulator can check. More complex models are often compared against this transparent baseline before they are approved.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that predicts telecom customer churn from the monthly bill and support calls and tenure and plan type. Scaling and one-hot encoding sit inside one Pipeline so the same steps run at prediction time.

```python
import numpy as np
import pandas as pd
from sklearn.model_selection import train_test_split
from sklearn.compose import ColumnTransformer
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import StandardScaler, OneHotEncoder
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import accuracy_score

rng = np.random.default_rng(0)
n = 2000
data = pd.DataFrame({
    "monthly_bill": rng.uniform(199, 999, n),
    "support_calls": rng.poisson(1.5, n),
    "tenure_months": rng.integers(1, 60, n),
    "plan": rng.choice(["prepaid", "postpaid"], n),
})
z = (
    -1.0
    + 0.002 * (data["monthly_bill"] - 600)
    + 0.6 * data["support_calls"]
    - 0.05 * data["tenure_months"]
    + np.where(data["plan"] == "prepaid", 0.8, 0)
)
data["churned"] = (rng.random(n) < 1 / (1 + np.exp(-z))).astype(int)

X = data.drop(columns="churned")
y = data["churned"]
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.25, stratify=y, random_state=0)

numeric = ["monthly_bill", "support_calls", "tenure_months"]
model = Pipeline([
    ("prep", ColumnTransformer([
        ("num", StandardScaler(), numeric),
        ("cat", OneHotEncoder(drop="first"), ["plan"]),
    ])),
    ("clf", LogisticRegression(C=1.0)),
])
model.fit(X_train, y_train)

print(f"Churn rate in test set: {y_test.mean():.3f}")
print(f"Test accuracy: {accuracy_score(y_test, model.predict(X_test)):.3f}")
names = model.named_steps["prep"].get_feature_names_out()
for name, coef in zip(names, model.named_steps["clf"].coef_[0]):
    print(f"{name}: coef={coef:+.2f}  odds x{np.exp(coef):.2f}")
customer = pd.DataFrame([{"monthly_bill": 899, "support_calls": 4, "tenure_months": 3, "plan": "prepaid"}])
print(f"Churn probability for a new unhappy customer: {model.predict_proba(customer)[0, 1]:.2f}")
```

Running this prints a churn rate of 0.274 and a test accuracy of 0.802. The coefficients show support_calls with odds x2.00 and tenure_months with odds x0.47 and prepaid plan with odds x2.58 compared to postpaid. Because numeric features were standardised these odds are per one standard deviation. So one standard deviation more support calls doubles the odds of churning. A new prepaid customer with a 899 rupee bill and 4 support calls and 3 months of tenure gets a churn probability of 0.91.

### 7.2 Code explanation

- ColumnTransformer scales the numeric columns and one-hot encodes plan in one step. drop="first" keeps prepaid only so its coefficient is measured against postpaid.
- LogisticRegression(C=1.0) is the default L2 regularised model. In scikit-learn 1.8 and later the penalty argument is deprecated. Use l1_ratio to choose L1 or elastic net and C=np.inf for no penalty.
- predict_proba returns one column per class. Column 1 is the probability of churn.
- exp(coef) turns each coefficient into an odds ratio which is easier to explain than log-odds.

### 7.3 Best coding practices

- Always scale numeric features before logistic regression because the default penalty treats all coefficients equally.
- Look at predict_proba and choose the threshold based on business costs.
- If you see a ConvergenceWarning scale the features first and only then raise max_iter.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn LogisticRegression for most work and SGDClassifier with loss="log_loss" for very large data.
- statsmodels Logit which reports standard errors and p-values for each coefficient.

### 8.2 Frameworks

scikit-learn Pipelines can bundle preprocessing and logistic regression together keeping the whole process consistent.

### 8.3 Tools

Classification metrics covered in Module 17 such as AUC and log loss help judge logistic regression properly. Accuracy alone can mislead on imbalanced data.

### 8.4 When to use each

Use logistic regression as a fast interpretable baseline for classification problems. The next lesson covers K-Nearest Neighbors a similarity-based alternative approach.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Simple and fast and interpretable through odds ratios.
- Outputs probabilities and not just class labels.
- Works well as a baseline and scales to very large datasets.

### 9.2 Drawbacks

- Draws a straight line decision boundary in the original features. Curved boundaries need polynomial or interaction features from Module 4.
- Sensitive to unscaled features and strongly correlated features which make coefficients unstable.
- When the classes are perfectly separable an unregularised model pushes coefficients towards infinity.

### 9.3 Trade-offs

Logistic regression is simple and fast and interpretable. It trades away the ability to learn complex non-linear boundaries on its own which tree ensembles and neural networks can do.

### 9.4 Common mistakes

- Treating the default 0.5 threshold as always correct even for imbalanced problems.
- Forgetting to scale features so the default regularisation penalises some coefficients much more than others.
- Reading coefficients as direct changes in probability. They are changes in log-odds.

---

## 10. Best Practices

### 10.1 Industry standards

Always inspect predicted probabilities alongside final class predictions.

### 10.2 Optimization techniques

Tune the decision threshold especially for imbalanced classification problems following the techniques covered in Module 7.

### 10.3 Performance recommendations

Use logistic regression as a fast interpretable baseline before trying more complex classification algorithms.

---

## 11. Real Company Usage

### 11.1 Google

Google's 2013 KDD paper Ad Click Prediction: a View from the Trenches described large scale logistic regression trained online with the FTRL-Proximal algorithm to predict clicks on search ads.

### 11.2 Meta

Facebook's 2014 paper Practical Lessons from Predicting Clicks on Ads at Facebook combined boosted decision trees with a logistic regression model that produced the final click probability.

### 11.3 Banking and credit scoring

Credit scorecards used by banks and lenders around the world are traditionally built with logistic regression. The coefficients convert into score points that are easy to audit and explain to customers.

### 11.4 Medical research

The Framingham Heart Study used multiple logistic analysis in a 1967 paper by Truett and Cornfield and Kannel to estimate coronary heart disease risk from factors such as cholesterol and blood pressure. Risk scores of this kind are still common in medicine.

### 11.5 Production architecture

Production systems commonly start with a logistic regression baseline inside a Pipeline. Teams move to a more complex classifier only when it beats this baseline on validation metrics by enough to justify the extra cost and lower transparency.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fit a logistic regression model on a real classification dataset and evaluate its predictions.

### 12.2 Step-by-step implementation

1. Load a dataset with a binary classification target.
2. Split the data into training and test sets.
3. Fit a LogisticRegression model.
4. Evaluate its predicted probabilities and final class predictions on the test set.

### 12.3 Production-ready approach

A production-ready approach saves the fitted model and validates the chosen decision threshold against real-world costs of different types of mistakes.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is fitting logistic regression on unscaled features. The solver may stop early with a ConvergenceWarning and the default penalty shrinks some coefficients far more than others. Another is using the default 0.5 threshold on a heavily imbalanced problem so the model almost never predicts the minority class.

### 13.2 Debugging techniques

If classification results look poor for the minority class revisit the threshold tuning techniques covered in Module 7.

### 13.3 Monitoring

Monitor classification performance over time since the relationship between features and the target can shift as conditions change.

### 13.4 Logging

Log the fitted coefficients and chosen threshold for every model version for easier debugging later.

### 13.5 Security

Probabilities from logistic regression are often used for decisions about people such as loans. Check that features like gender or religion or proxies for them are not driving predictions unfairly. Also load pickle or joblib model files only from trusted sources because loading them can run code.

### 13.6 Cost optimization

Logistic regression is extremely cheap to train and predict with making it a very cost-efficient choice when it fits the data well.

---

## 14. Summary

### 14.1 Key takeaways

- Logistic regression models the log-odds as a linear function and uses the sigmoid to turn it into a probability.
- It is trained by minimising log loss with L2 regularisation on by default in scikit-learn.
- Coefficients become odds ratios when you take e to their power.
- It draws a straight line boundary unless you add non-linear features.

### 14.2 Important points to remember

- Scale features and keep preprocessing in a Pipeline.
- Inspect probabilities and tune the threshold for imbalanced problems.
- Use it as a strong interpretable baseline.

### 14.3 Quick revision

Logistic regression turns a linear score into a probability with the sigmoid and a threshold turns that into a class. It is trained by minimising log loss. The next lesson covers K-Nearest Neighbors a similarity-based alternative approach.

