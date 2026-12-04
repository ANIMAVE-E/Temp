# Lasso

*AI Engineer › Machine Learning Fundamentals › Feature Selection* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/lasso

The previous lesson explained embedded methods. These are methods where feature selection happens inside model training itself. This lesson covers the most famous embedded method for linear models. It is called Lasso and it can push the weight of an unhelpful feature all the way to exactly zero. A feature with a zero weight has no effect on predictions so the model has quietly removed it.

![An L1 penalty shrinking weak feature coefficients to exactly zero leaving only nonzero ones selected](../images/lasso/1785841777828-111536934.png)

*This is exactly what Lasso does for feature selection: its L1 penalty can shrink a coefficient all the way to zero effectively removing that feature.*

---

## 1. Introduction

### 1.1 What is it?

Lasso stands for Least Absolute Shrinkage and Selection Operator. Robert Tibshirani introduced it in 1996. It is ordinary linear regression with one extra term in the loss. Besides the usual squared error it also adds alpha times the sum of the absolute values of all the weights. This extra term is called the L1 penalty. To keep the loss low the model must now justify every non zero weight. Weights that do not reduce the error enough get pushed to exactly zero.

### 1.2 Why does it exist?

Plain linear regression gives every feature some weight even when the feature is pure noise. With thirty candidate columns you get thirty non zero weights and no clear signal about which ones matter. Wrapper methods such as recursive feature elimination answer that question but need many model fits. Lasso answers it in one training run. Selection comes free with the fit.

### 1.3 Why should you learn it?

Lasso is the standard first tool when you have many numeric features and a linear model. The same L1 idea shows up across the course. It appears again as lasso regression and elastic net in the Regression Algorithms module. L1 regularised logistic regression uses it for classification. The idea of sparsity also returns in deep learning and in interpretability research.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A finance team reviews a monthly budget with a rule. Every line item must justify its cost or it is cut to zero. Big useful items stay but get trimmed a little. Small items that add nothing are removed completely rather than reduced. Lasso treats feature weights the same way. Strong features keep a slightly smaller weight and weak ones are cut to exactly zero.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Pune based NBFC is building a model to predict the loan amount a customer will repay. The data team has thirty candidate features such as income and existing EMIs and city tier and many app usage signals. Many of them are noisy or overlap. The team wants a short list of features it can explain to the credit risk committee. A Lasso fit with a cross validated alpha keeps the eight or ten features that carry real signal and sets the rest to zero.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a penalty a linear model spreads small weights across noise features. Those small weights fit accidents in the training data and make predictions on new customers worse. They also make the model harder to explain because every feature appears to matter a little. Lasso turns a long list of maybe useful features into a short list that you can defend.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Lasso | Linear regression with an L1 penalty that can set weights to exactly zero |
| L1 penalty | Alpha times the sum of the absolute values of the weights |
| Regularisation | Adding a penalty to the loss to control model complexity |
| Alpha | The penalty strength. Larger alpha means more weights become zero |
| Sparse model | A model where most weights are exactly zero |
| Regularisation path | How every weight changes as alpha moves from large to small |

### 3.2 Fundamental principles

Why does L1 give exact zeros when the squared L2 penalty used by Ridge does not? Look at the pull each penalty puts on a weight. The L2 pull is proportional to the weight so it weakens as the weight gets small and never quite reaches zero. The L1 pull is the same size for any non zero weight. If a feature cannot reduce the error by at least that fixed amount its weight is snapped to zero. In scikit-learn the loss is the squared error divided by two times the number of rows plus alpha times the sum of absolute weights.

![Regular linear regression giving every feature a weight Lasso adding a shrinkage penalty and unimportant features shrinking all the way to zero](../images/lasso/1785744235922-36371150.png)

*This shrinkage-to-zero effect is exactly what makes Lasso double as both a regression technique and a feature selection technique.*

### 3.3 Important components

- Alpha controls how aggressively weights are shrunk. At alpha close to zero Lasso behaves like plain linear regression. At a large enough alpha every weight is zero.
- Features whose weight is exactly zero are removed from the model.
- Features with a non zero weight are kept. Their weights are also shrunk towards zero a little so they are slightly smaller than the plain regression weights.
- The intercept is not penalised so the model can still predict the average target when every weight is zero.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Split the data into training and test sets first.
> - Scale the features on the training data with StandardScaler since the penalty treats every weight equally.
> - Fit LassoCV which tries many alpha values and picks the one with the best cross validation error.
> - Read the weights. Features with a weight of exactly zero are dropped.
> - Check the score on the test set and look closely at any surprising kept or dropped feature.

### 4.2 Internal processing

![A small penalty removing few features and a large penalty removing many features together requiring choosing the right penalty strength](../images/lasso/1785744237311-624301194.png)

*Tuning this penalty strength correctly is the single most important decision when using Lasso for feature selection.*

### 4.3 Data flow

Scaled features go into coordinate descent which is the algorithm scikit-learn uses for Lasso. It updates one weight at a time. For each weight it computes the best value ignoring the penalty and then applies soft thresholding. That means subtracting the penalty amount from the size of the weight and setting the result to zero if it would cross zero. Repeating this over all weights until nothing changes gives the final sparse weights.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers shrinkage based selection for linear models. The next lesson covers tree based selection which ranks features by how much they help the splits of a decision tree or a forest. That approach also captures non linear patterns that Lasso cannot see.

![This lesson covering shrinkage-based selection with the next lesson covering importance-based selection from trees](../images/lasso/1785744238699-384819025.png)

*Lasso and tree-based selection are two very different but equally valid ways of implementing the embedded method idea.*

### 5.2 Component interaction

- Lasso is a concrete example of the embedded method idea from the previous lesson.
- It depends on the feature scaling from Module 5 because unscaled features get penalised unfairly.
- The Regression Algorithms module in Module 10 returns to it as lasso regression next to ridge regression and elastic net.
- The Cross Validation module in Module 18 explains the k fold scheme that LassoCV uses to choose alpha.

### 5.3 Scalability considerations

Lasso is cheap. Coordinate descent handles thousands of features quickly and LassoCV computes the whole regularisation path with warm starts so trying a hundred alpha values costs far less than a hundred separate fits. Compared with wrapper methods that retrain a model for every candidate subset it is much faster on wide data.

### 5.4 Where it fits in production

There are two common production patterns. You can deploy the fitted scaler and Lasso model together as the final predictor. Or you can use Lasso only as a selection step through SelectFromModel and train a different model on the kept features. In both cases the scaler and the selection must be saved together with the model so new data goes through the exact same steps.

---

## 6. Examples

### 6.1 Beginner example

Start with data where you know the answer. Only the first two of five features affect the target. Watch what happens to the weights as alpha grows.

```python
import numpy as np
from sklearn.linear_model import Lasso
from sklearn.preprocessing import StandardScaler

rng = np.random.default_rng(0)
X = rng.normal(size=(200, 5))
y = 3 * X[:, 0] - 2 * X[:, 1] + rng.normal(scale=0.5, size=200)

X_scaled = StandardScaler().fit_transform(X)
for alpha in [0.01, 0.1, 0.5, 1.0]:
    model = Lasso(alpha=alpha).fit(X_scaled, y)
    print(f"alpha={alpha:<4}", np.round(model.coef_, 2) + 0.0)
# alpha=0.01 [ 2.72 -1.91 -0.01  0.02  0.04]
# alpha=0.1  [ 2.63 -1.81  0.    0.    0.  ]
# alpha=0.5  [ 2.21 -1.4   0.    0.    0.  ]
# alpha=1.0  [ 1.69 -0.88  0.    0.    0.  ]
```

At a tiny alpha the three noise features keep small non zero weights. From alpha 0.1 onwards they are exactly zero while the two real features survive. Notice that the real weights also shrink as alpha grows. That shrinkage is the price Lasso pays for selection.

### 6.2 Intermediate example

Lasso has one well known weakness. When two features are almost copies of each other it tends to keep one and drop the other. Which one it keeps can be close to arbitrary. Ridge splits the weight between them instead.

```python
import numpy as np
from sklearn.linear_model import Lasso, Ridge
from sklearn.preprocessing import StandardScaler

rng = np.random.default_rng(1)
area = rng.normal(size=300)
area_copy = area + rng.normal(scale=0.01, size=300)
noise = rng.normal(size=300)
X = StandardScaler().fit_transform(np.column_stack([area, area_copy, noise]))
y = 4 * area + rng.normal(scale=0.5, size=300)

print("Lasso:", np.round(Lasso(alpha=0.1).fit(X, y).coef_, 2) + 0.0)
print("Ridge:", np.round(Ridge(alpha=1.0).fit(X, y).coef_, 2) + 0.0)
# Lasso: [3.58 0.   0.  ]
# Ridge: [1.87 1.8  0.  ]
```

Lasso put the whole effect on the first copy and zeroed the second. Ridge shared it between both. If you need to keep groups of correlated features together use elastic net from the Regression Algorithms module which mixes the L1 and L2 penalties.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In economics Lasso is used to choose control variables from hundreds of candidates. A well known method called post double selection by Belloni and Chernozhukov and Hansen (2014) runs Lasso twice to pick which controls to keep before estimating a causal effect. It is now a standard tool in applied econometrics.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example on the diabetes dataset that ships with scikit-learn. We add five pure noise columns so we can check whether Lasso drops them. The scaler and LassoCV sit inside one pipeline so the scaling is learned only from training rows.

```python
import numpy as np
from sklearn.datasets import load_diabetes
from sklearn.linear_model import LassoCV
from sklearn.model_selection import train_test_split
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

X, y = load_diabetes(return_X_y=True, as_frame=True)
rng = np.random.default_rng(42)
for i in range(5):
    X[f"noise_{i}"] = rng.normal(size=len(X))

X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.25, random_state=42)

pipe = make_pipeline(StandardScaler(), LassoCV(cv=5, random_state=42))
pipe.fit(X_train, y_train)
lasso = pipe[-1]

coefs = dict(zip(X.columns, np.round(lasso.coef_, 1)))
kept = {name: float(c) for name, c in coefs.items() if c != 0}
dropped = [name for name, c in coefs.items() if c == 0]
print(f"Chosen alpha: {lasso.alpha_:.3f}")
print("Kept:", kept)
print("Dropped:", dropped)
print(f"Test R^2: {pipe.score(X_test, y_test):.3f}")
# Chosen alpha: 2.821
# Kept: {'sex': -6.1, 'bmi': 25.3, 'bp': 15.4, 's1': -2.3, 's3': -12.1, 's5': 18.9, 'noise_3': 1.4}
# Dropped: ['age', 's2', 's4', 's6', 'noise_0', 'noise_1', 'noise_2', 'noise_4']
# Test R^2: 0.502
```

### 7.2 Code explanation

- make_pipeline puts StandardScaler before LassoCV. Scaling is fitted on the training split only so no test information leaks in.
- LassoCV(cv=5) tries a grid of 100 alpha values and keeps the one with the lowest 5 fold cross validation error. Here that is about 2.8.
- Four of the five noise columns were set to exactly zero. noise_3 survived with a small weight of 1.4 which is a reminder that Lasso can keep a lucky noise feature. Always sanity check the kept list.
- Some real features such as age and s2 were dropped too. s1 to s6 are blood measurements that are strongly correlated so Lasso kept a few of them and let them stand in for the others.
- The test R squared of about 0.50 is in line with what linear models usually reach on this dataset.

### 7.3 Best coding practices

- Always put the scaler and Lasso inside one Pipeline.
- Tune alpha with LassoCV or a cross validated grid search and never by guesswork.
- For classification use LogisticRegression with an L1 penalty. In scikit-learn 1.8 and later you set l1_ratio=1.0 with the liblinear or saga solver because the old penalty argument is deprecated.
- Use SelectFromModel when you want Lasso only as a selection step before another model.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn provides Lasso and LassoCV plus lasso_path for the full regularisation path.
- scikit-learn ElasticNet and ElasticNetCV for correlated features.
- statsmodels offers regularised fits through OLS.fit_regularized for those who prefer its interface.
- glmnet from Stanford is the classic R and Fortran implementation that popularised fast coordinate descent for Lasso.

### 8.2 Frameworks

A scikit-learn Pipeline keeps scaling and Lasso together. SelectFromModel wraps a Lasso estimator and turns it into a transformer that keeps only the non zero features so it can sit in front of any other model.

### 8.3 Tools

LassoCV uses the k fold cross validation covered in Module 18. For time ordered data pass a TimeSeriesSplit object as cv so the model never trains on the future.

### 8.4 When to use each

Use Lasso when the relationship is roughly linear and you want a short and explainable feature list. Prefer elastic net when features come in correlated groups. Prefer tree based selection from the next lesson when the important patterns are non linear.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Training and feature selection happen in one step.
- The final model is sparse and easy to explain because dropped features have a weight of exactly zero.
- It is fast even with thousands of features.

### 9.2 Drawbacks

- It only sees linear relationships. A feature that matters through a curve or an interaction can be dropped.
- With correlated features it keeps one more or less arbitrarily and drops the rest.
- Kept weights are biased towards zero. Some teams refit a plain linear model on the selected features to remove that bias.
- When there are more features than rows Lasso can select at most as many features as there are rows.

### 9.3 Trade-offs

Lasso trades a little accuracy on the kept weights for a much simpler model. A higher alpha gives a shorter feature list but more bias. A lower alpha keeps more features and fits the training data more closely. Cross validation finds the balance point for your data.

### 9.4 Common mistakes

- Training Lasso on unscaled features so the penalty hits small scale features harder.
- Fitting the scaler on the full dataset before splitting which leaks test information.
- Choosing alpha by hand instead of by cross validation.
- Treating a dropped feature as useless when it was only dropped because a correlated feature carried the same signal.

---

## 10. Best Practices

### 10.1 Industry standards

Scale inside a Pipeline and tune alpha with cross validation. Report which features were kept along with the chosen alpha so others can reproduce the result.

### 10.2 Optimization techniques

If selection changes a lot between runs check how stable it is. Fit Lasso on many bootstrap samples and keep only the features selected most of the time. This idea is called stability selection.

### 10.3 Performance recommendations

Use Lasso for linear problems with many numeric features. For non linear problems use it only as a quick first filter and compare with tree based selection.

---

## 11. Real Company Usage

### 11.1 Google

Google's 2013 paper Ad Click Prediction: a View from the Trenches describes an online logistic regression trainer called FTRL Proximal. It uses L1 regularisation so that most of the billions of possible feature weights stay at exactly zero. That keeps the served model small enough to fit in memory.

### 11.2 OpenAI

OpenAI's 2024 paper on scaling sparse autoencoders for GPT-4 compared the classic L1 sparsity penalty with a TopK activation. They noted that the L1 penalty shrinks the values that survive which is the same shrinkage bias Lasso shows. That was one reason they preferred TopK.

### 11.3 Stanford glmnet

The glmnet package by Friedman and Hastie and Tibshirani at Stanford computes the full Lasso and elastic net path with coordinate descent. It is the reference implementation in R. scikit-learn uses the same coordinate descent idea for its Lasso solver.

### 11.4 Economics research

The post double selection method of Belloni and Chernozhukov and Hansen uses Lasso to choose control variables before estimating a treatment effect. It is widely used in applied economics papers.

### 11.5 Amazon

Amazon SageMaker's built in Linear Learner algorithm exposes an l1 hyperparameter for L1 regularisation so teams can train sparse linear models on large datasets without writing the solver themselves.

### 11.6 Microsoft

Vowpal Wabbit is a fast online learning library developed at Yahoo Research and later Microsoft Research. It has an --l1 option that adds an L1 penalty and produces sparse linear models for very large feature spaces such as text and ads.

### 11.7 Production architecture

A typical production setup stores one artefact that holds the scaler and the fitted Lasso or the Lasso selector plus the final model. The training job logs the chosen alpha and the kept feature list. The serving code only needs the kept columns which can reduce the data that must be collected at prediction time.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Use the diabetes data from section 7 or the California housing dataset from scikit-learn. Find out which features survive and how stable that list is.

### 12.2 Step-by-step implementation

1. Load the dataset and add a few random noise columns as a control.
2. Build a Pipeline with StandardScaler and LassoCV and fit it on the training split.
3. Print the chosen alpha and the kept and dropped features.
4. Use lasso_path to plot every weight against alpha and see the order in which features drop out.
5. Refit on 20 bootstrap samples and count how often each feature is kept.

### 12.3 Production-ready approach

A production ready version saves the whole Pipeline with joblib. It logs the chosen alpha and the kept features and fails the training job if a known noise control feature is ever selected with a large weight.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is training Lasso on unscaled features. A feature measured in lakhs of rupees needs only a tiny weight while a feature measured as a fraction needs a large one. The penalty then punishes the fraction feature much more and may drop it even when it matters.

### 13.2 Debugging techniques

If Lasso drops a feature you expected to matter first confirm that scaling ran. Then check its correlation with the kept features. Finally look at the regularisation path to see at which alpha it drops out. A feature that survives only at very small alpha carries little extra signal.

### 13.3 Monitoring

Track the kept feature list across retraining runs. A sudden change in which features survive often points to a data pipeline problem such as a column that started arriving empty.

### 13.4 Logging

Log the alpha value and the full weight vector and the list of zero weight features for every model version.

### 13.5 Security

A sparse model needs fewer input columns. Dropping features that carry personal data such as exact location or phone details also reduces privacy risk. Check with your compliance team before you collect a feature that Lasso has already shown adds nothing.

### 13.6 Cost optimization

Lasso selection costs almost nothing extra since it happens during training. Fewer kept features also mean less data to store and fetch at prediction time.

---

## 14. Summary

### 14.1 Key takeaways

- Lasso adds an L1 penalty to linear regression and that penalty sets weak feature weights to exactly zero.
- Alpha controls the strength. Tune it with LassoCV.
- Kept weights are shrunk a little and correlated features compete with each other.

### 14.2 Important points to remember

- Always scale features inside a Pipeline before Lasso.
- Use elastic net for groups of correlated features.
- Lasso sees only linear relationships.

### 14.3 Quick revision

Lasso is linear regression plus an L1 penalty. The penalty snaps unhelpful weights to exactly zero so training and feature selection happen together. Scale first and tune alpha with cross validation and watch for correlated features. The next lesson covers tree based selection which ranks features using decision trees and forests.

