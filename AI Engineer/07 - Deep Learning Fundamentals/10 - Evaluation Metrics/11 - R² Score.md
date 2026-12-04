# R Squared Score

*AI Engineer › Deep Learning Fundamentals › Evaluation Metrics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/r-score

The previous lessons covered MAE MSE and RMSE all measuring the raw size of prediction errors. R squared score measures error relative to a simple baseline instead giving a sense of how much of the variation in the data a model actually explains.

![The total variance in the target with the proportion explained by the model where a value close to one means a strong fit](../images/r-score/1785843295240-654371312.png)

*This is exactly what R squared measures: how much of the target's variance a deep learning regression model actually explains.*

---

## 1. Introduction

### 1.1 What is it?

R squared score measures how much of the variation in the target variable a regression model explains compared with a naive baseline that always predicts the average value.

The formula is R squared = 1 minus SS_res divided by SS_tot. SS_res is the sum of squared errors of the model which is the residual sum of squares. SS_tot is the sum of squared differences between each true value and the mean of the true values. In other words SS_tot is the error the always average baseline would make. If the model's error is only 10 percent of the baseline's error then R squared is 0.90.

### 1.2 Why does it exist?

R squared score exists because raw error metrics like MAE or RMSE covered in the previous lessons are hard to interpret without knowing the natural scale and variability of the target variable.

### 1.3 Why should you learn it?

R squared score is one of the most widely reported metrics for regression tasks giving an intuitive scale-independent sense of how well a model fits the data.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Suppose a weather forecaster in Pune is off by 2 degrees on average. Is that good? It depends on how much the temperature naturally swings. If you compare the forecaster against simply predicting the season's average temperature every day you get a much more meaningful sense of skill than the raw error alone. R squared applies this same relative comparison to any regression model.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team predicting delivery times has an RMSE of 6 minutes from an earlier lesson but is unsure whether that is good or poor. If delivery times barely vary then 6 minutes is bad. If they vary a lot then 6 minutes is excellent. R squared answers this directly by comparing the model against a simple always average baseline on the same data.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without R squared every regression error has to be judged in its own units such as rupees or minutes or degrees. R squared turns the error into a share of variance explained so a reader can quickly tell whether the model has learned anything beyond the average.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| R squared score | 1 minus SS_res divided by SS_tot. The share of the target's variation explained by the model |
| SS_res | Residual sum of squares. The sum of (true minus predicted) squared over all examples |
| SS_tot | Total sum of squares. The sum of (true minus mean of true) squared over all examples |
| Naive baseline | A simple model that always predicts the average value of the target |
| Explained variance | How much of the target's variation the model successfully captures |
| Adjusted R squared | A version that penalises extra input features. Used mainly in classical statistics |

### 3.2 Fundamental principles

A naive baseline always predicts the average value. R squared score compares the actual model against this baseline showing how much better or worse the model performs relative to this simple reference point.

![A naive baseline always predicting the average value an actual model making real predictions and R squared score comparing the model against this baseline](../images/r-score/1785764697666-108420559.png)

*This comparison against a simple always-average baseline is exactly what gives R squared score its intuitive meaning.*

### 3.3 Important components

- The naive baseline which always predicts the target's average value.
- The model's actual predictions whose squared errors are compared directly against the baseline's squared errors.
- The resulting score. It is at most 1.0 and has no lower limit. A very poor model can score far below zero.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Calculate the sum of squared errors for the naive always-average baseline.
> - Calculate the sum of squared errors for the actual model's predictions.
> - Compare these two sums to see how much better the model performs than the baseline.
> - Express this comparison as a single R squared score.

### 4.2 Internal processing

Internally R squared is calculated as one minus the ratio of the model's squared error to the baseline's squared error. A perfect model has zero squared error so it scores exactly one. A model that is only as good as the average scores zero. A model that is worse than the average makes the ratio bigger than one and the score goes negative.

One detail matters in practice. Scikit-learn's r2_score uses the mean of the true values you pass in. So on a test set the baseline is the test set mean which the model never saw. This is why a model that predicts the training mean can still get a slightly negative score on test data.

### 4.3 Data flow

True target values flow into both the baseline calculation and the model's error calculation with both compared together to produce the final R squared score.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An R squared score near 1.0 means the model explains almost all the variation in the data. A score near 0.0 means the model is no better than the naive baseline. A score below 0.0 means the model is actually worse than that baseline. What counts as good depends on the field. Physical measurements often reach 0.95 or more while models of human behaviour such as sales or clicks may be useful at 0.3.

![R squared near 1.0 meaning the model explains almost all the variation near 0.0 meaning no better than the baseline and below 0.0 meaning worse than the baseline all summarizing fit quality in one number](../images/r-score/1785764699218-993343750.png)

*This clear bounded scale is why R squared score is so widely used to summarize regression fit quality.*

### 5.2 Component interaction

- R squared is calculated from the same squared errors used in MSE from an earlier lesson. In fact R squared = 1 minus MSE divided by the variance of the true values.
- It gives a relative complement to MAE and MSE and RMSE from the earlier lessons of this module which are all in the target's own units.
- This closes out the evaluation metrics in this module before moving to hyperparameter tuning next.

### 5.3 Scalability considerations

R squared scales to any dataset size because it only needs the same squared error sums already used for MSE. When evaluating in mini batches do not average per batch R squared values. Add up SS_res and SS_tot across batches and compute R squared once at the end. TorchMetrics R2Score does this for you.

### 5.4 Where it fits in production

R squared is a standard reported metric in production regression systems often alongside RMSE from an earlier lesson. RMSE tells the business the size of a typical error in real units and R squared tells it how much better the model is than a plain average.

---

## 6. Examples

### 6.1 Beginner example

Calculating R squared for a linear regression model on the diabetes dataset that ships with scikit-learn and comparing it against the naive always average baseline. DummyRegressor is scikit-learn's ready made version of that baseline.

```python
from sklearn.datasets import load_diabetes
from sklearn.model_selection import train_test_split
from sklearn.linear_model import LinearRegression
from sklearn.dummy import DummyRegressor
from sklearn.metrics import r2_score, mean_squared_error

X, y = load_diabetes(return_X_y=True)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.25, random_state=0)

for name, model in [("always average", DummyRegressor(strategy="mean")),
                    ("linear regression", LinearRegression())]:
    model.fit(X_train, y_train)
    pred = model.predict(X_test)
    rmse = mean_squared_error(y_test, pred) ** 0.5
    print(f"{name:18s} RMSE {rmse:6.2f}  R2 {r2_score(y_test, pred):.4f}")
```

```text
always average     RMSE  70.46  R2 -0.0001
linear regression  RMSE  56.39  R2 0.3594
```

The baseline scores almost exactly zero as expected. It is a tiny bit negative because it predicts the training mean while R squared measures against the test mean. Linear regression explains about 36 percent of the variation in disease progression. That sounds low but it is typical for this small noisy medical dataset.

### 6.2 Intermediate example

Comparing R squared scores for a linear model and a random forest on a nonlinear synthetic dataset. The last line shows what happens when predictions are worse than the average.

```python
import numpy as np
from sklearn.datasets import make_friedman1
from sklearn.model_selection import train_test_split
from sklearn.linear_model import LinearRegression
from sklearn.ensemble import RandomForestRegressor
from sklearn.metrics import r2_score

X, y = make_friedman1(n_samples=2000, noise=1.0, random_state=0)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.25, random_state=0)

models = {
    "linear regression": LinearRegression(),
    "random forest": RandomForestRegressor(n_estimators=200, random_state=0),
}
for name, model in models.items():
    model.fit(X_train, y_train)
    print(f"{name:18s} R2 {r2_score(y_test, model.predict(X_test)):.3f}")

shifted = np.full_like(y_test, y_train.mean() + 5.0)
print(f"{'bad constant':18s} R2 {r2_score(y_test, shifted):.3f}")
```

```text
linear regression  R2 0.709
random forest      R2 0.861
bad constant       R2 -1.107
```

The random forest captures the nonlinear pattern and explains more variation. The bad constant predicts the training mean plus 5 for every example. It is worse than simply predicting the average so its R squared is well below zero.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Demand forecasting and price prediction models commonly report R squared next to RMSE or MAE. A grocery delivery company for example may report that its demand model explains 85 percent of daily order variation with a typical error of 40 orders per store. The first number shows the model has real skill. The second shows how much buffer stock planners still need.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that calculates R squared by hand with the formula and checks it against scikit-learn.

```python
import numpy as np
from sklearn.metrics import r2_score

y_true = np.array([3.0, 5.0, 2.5, 7.0, 4.5])
y_pred = np.array([2.8, 4.9, 2.7, 6.8, 4.3])

ss_res = np.sum((y_true - y_pred) ** 2)
ss_tot = np.sum((y_true - y_true.mean()) ** 2)

print("SS_res:", round(ss_res, 4))
print("SS_tot:", round(ss_tot, 4))
print("manual R squared:", round(1 - ss_res / ss_tot, 4))
print("sklearn r2_score:", round(r2_score(y_true, y_pred), 4))
```

```text
SS_res: 0.17
SS_tot: 12.7
manual R squared: 0.9866
sklearn r2_score: 0.9866
```

### 7.2 Code explanation

- SS_res adds up the squared prediction errors. Here the errors are small so it is only 0.17.
- SS_tot adds up the squared distances from the mean of 4.4. This is what the always average baseline would get wrong.
- 1 minus 0.17 divided by 12.7 gives 0.9866 which matches r2_score exactly. The model explains about 98.7 percent of the variation in this tiny example.

### 7.3 Best coding practices

- Report R squared alongside RMSE from an earlier lesson for a complete regression evaluation.
- Always compute R squared on a held out test set. Training set R squared only goes up as you add features or model capacity.
- Note the argument order. r2_score(y_true, y_pred) is not symmetric so swapping the arguments gives a different and wrong number.
- Treat a negative R squared as a clear signal that the model is worse than guessing the average.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Scikit-learn provides r2_score and also explained_variance_score which ignores any constant bias in the predictions.
- TorchMetrics provides R2Score for PyTorch tensors which accumulates the sums correctly across batches.
- Keras provides keras.metrics.R2Score to track R squared during training.

### 8.2 Frameworks

Scikit-learn regressors also have a .score(X, y) method that returns R squared directly. This is why model selection tools such as GridSearchCV use R squared by default for regression.

### 8.3 Tools

A predicted versus actual scatter plot is the best companion to R squared. Points close to the diagonal line mean a high score and the plot also shows where the model fails which a single number cannot.

### 8.4 When to use each

Use R squared when you want to know how much better the model is than a plain average. Use RMSE or MAE from earlier lessons when the actual error size in original units matters more such as rupees of pricing error or minutes of delivery delay.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gives an intuitive unitless sense of how much better a model is than predicting the average.
- Makes a quick sanity check easy. Any regression model that scores below zero on test data has learned nothing useful.

### 9.2 Drawbacks

- Does not indicate the actual magnitude of prediction errors in real units.
- Depends on how much the target varies in the test set. The same model can score higher on a varied test set and lower on a narrow one so scores are not comparable across datasets.
- A high R squared does not prove the model is correct. Systematic bias or a wrong functional form can still hide behind a good score.

### 9.3 Trade-offs

R squared trades away the concrete real unit error information that RMSE and MAE from earlier lessons provide. In exchange you get a quick relative summary against the average baseline.

### 9.4 Common mistakes

- Reporting R squared alone without also sharing RMSE or MAE for concrete error magnitude.
- Misinterpreting a negative R squared as simply a low but valid positive value.
- Comparing R squared values from two different test sets as if they were on the same scale.
- Assuming R squared always equals the squared correlation. That is only true for linear regression with an intercept on its own training data.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice reports R squared on a held out test set alongside RMSE or MAE rather than relying on it alone.

### 10.2 Optimization techniques

Use R squared to quickly compare several regression models on the same test set before diving into more detailed error analysis such as looking at the largest errors.

### 10.3 Performance recommendations

Interpret R squared in context. What counts as a good value varies a lot between fields so compare against a sensible baseline or a previous model rather than a fixed number like 0.8.

---

## 11. Real Company Usage

### 11.1 Scikit-learn defaults

Every scikit-learn regressor returns R squared from its score method and cross validation tools use it as the default regression score. This makes it the first metric many practitioners see.

### 11.2 Economics and social science

R squared has been reported in regression tables in economics and social science research for decades. Readers there use it to judge how much of an outcome such as income or test scores the chosen factors explain.

### 11.3 Demand forecasting

Retail and delivery businesses commonly track R squared or the related forecast skill score for demand models to show improvement over a simple average or last year baseline.

### 11.4 Kaggle competitions

Some Kaggle regression competitions use R squared as the official metric. The Mercedes Benz Greener Manufacturing competition is a well known example.

### 11.5 Production architecture

In production R squared is computed in the offline evaluation step on a fixed test set and logged with RMSE and the model version. It is often recomputed weekly on newly arrived ground truth to see whether the model still beats the average.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a regression model and calculate its R squared score comparing it directly against the naive always-average baseline.

### 12.2 Step-by-step implementation

1. Train a regression model on a dataset with a continuous target.
2. Calculate predictions for both the trained model and a naive always-average baseline.
3. Calculate the R squared score for the trained model.
4. Discuss what this score reveals about how much of the target's variation the model actually explains.

### 12.3 Production-ready approach

A production-ready approach reports R squared alongside RMSE and MAE on a held out test set. It adds a predicted versus actual plot so reviewers can see where the errors are.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is treating a negative R squared as a small positive number. Another is passing the arguments in the wrong order. A third is averaging R squared across mini batches instead of computing it once over the whole evaluation set.

### 13.2 Debugging techniques

If R squared is unexpectedly low or negative check that the predictions and targets are aligned row by row and in the same units. Check also whether the target was scaled for training and never scaled back. If R squared is suspiciously close to 1.0 look for a leaked feature.

### 13.3 Monitoring

Monitor R squared over time in production on newly labelled data. A steady drop means the relationship between inputs and target is drifting and the model may need retraining.

### 13.4 Logging

Log R squared alongside RMSE and MAE and the test set size and target variance for every regression model evaluation. Logging the variance explains why R squared moves even when RMSE stays the same.

### 13.5 Security

R squared has no special security risk. Regression targets such as salaries or medical readings can be personal data though so log only the aggregate metrics and keep the evaluation set access controlled.

### 13.6 Cost optimization

Checking R squared against the simple baseline early can save a lot of compute. If a large model barely beats the average then more training is unlikely to help and better features are the real need.

---

## 14. Summary

### 14.1 Key takeaways

- R squared = 1 minus SS_res divided by SS_tot.
- It measures how much of the target's variation a model explains relative to a naive always average baseline.
- A score near one means excellent fit and a score near or below zero means no improvement over the baseline.
- It complements MAE and MSE and RMSE from earlier lessons with a unitless relative view.

### 14.2 Important points to remember

- A negative R squared score means the model is worse than simply guessing the average.
- Always pair R squared score with a concrete error metric like RMSE for a full picture.
- This closes out the evaluation metrics covered in this module.

### 14.3 Quick revision

R squared score compares a regression model against a naive always-average baseline giving an intuitive scale-independent sense of fit quality. This closes out evaluation metrics. The next module covers hyperparameter tuning the systematic process of finding the settings that produce the best possible scores on metrics like these.

