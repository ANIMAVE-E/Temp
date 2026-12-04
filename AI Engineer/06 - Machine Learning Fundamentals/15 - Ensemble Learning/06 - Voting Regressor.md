# Voting Regressor

*AI Engineer › Machine Learning Fundamentals › Ensemble Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/voting-regressor

The previous lesson covered Voting Classifier combining votes for a category. This final lesson of the module covers Voting Regressor applying that same simple combination idea to numeric predictions.

![Three regressors' numeric predictions averaged into one final value](../images/voting-regressor/1785842183133-486231701.png)

*This is exactly what a voting regressor does: it combines several regressors' predictions by averaging them.*

---

## 1. Introduction

### 1.1 What is it?

A Voting Regressor trains several different regression models on the same data. For each new row it asks every model for a number and returns their average. With weights it returns a weighted average: multiply each prediction by its weight add them up and divide by the sum of the weights.

For example if three models predict 50 60 and 70 lakh rupees for a flat the plain average is 60 lakh. With weights 1 1 2 the answer is (50 + 60 + 2 x 70) / 4 which is 62.5 lakh.

### 1.2 Why does it exist?

Regression models make errors in different directions. A linear model may underestimate expensive houses while a tree model overestimates some of them. When the errors are not perfectly correlated averaging cancels part of them so the average is usually more stable than the typical single model.

### 1.3 Why should you learn it?

Voting Regressor completes the ensemble toolkit of this module with the simplest combination option for regression. It is a strong baseline before Stacking and a common last step when several good forecasts already exist.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Averaging several different weather forecasts together often gives a more reliable temperature prediction than trusting just one forecast alone. Voting Regressor applies this same simple averaging idea to combine numeric model predictions.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team has three reasonably good models predicting house prices and wants a quick simple way to combine their estimates. Voting Regressor provides exactly this straightforward averaging.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without Voting Regressor teams wanting a quick simple regression combination would need the added complexity of a full stacking or blending setup even when it is not necessary.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Averaging | Combining several numeric predictions into one by taking their mean |
| Weighted averaging | Giving some models more influence than others in the final average |
| Estimator | Each individual regression model included in the voting ensemble |

### 3.2 Fundamental principles

A Voting Regressor averages the numeric predictions from several independently trained models optionally weighting some models more heavily than others. Unlike Voting Classifier there is no hard or soft choice because the outputs are already numbers.

![Model one predicting 210 model two predicting 195 and model three predicting 205 all averaged together into a final combined prediction of 203](../images/voting-regressor/1785750016884-397844358.png)

*This straightforward averaging is the entire mechanism behind a Voting Regressor.*

### 3.3 Important components

- The individual estimators each trained independently on the same training data when fit is called.
- Simple averaging the default combination method.
- Optional weights set by hand that let more trusted models influence the final result more.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Choose several different regression models to include.
> - Pass them to VotingRegressor which trains a copy of each one on the same training data.
> - Optionally assign weights based on each model's validation error.
> - At prediction time every model predicts and the (weighted) average is returned.

### 4.2 Internal processing

![Bagging and Boosting using the same model type Stacking and Blending using learned combination and Voting using simple fixed combination together as the full ensemble toolkit covered](../images/voting-regressor/1785750018363-716008311.png)

*This recap ties together every ensemble technique covered throughout this entire module into one complete picture.*

### 4.3 Data flow

Several independently trained regression models each produce their own numeric prediction that combine directly through simple or weighted averaging into one final result.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This module covered combining multiple models for better results through Bagging Boosting Stacking Blending and Voting. The next module shifts to measuring exactly how good those combined results actually are through Model Evaluation for regression.

![This module covering combining multiple models for better results with the next module covering measuring exactly how good those results are](../images/voting-regressor/1785750019703-934955149.png)

*Having thoroughly covered how to combine models the course now moves into properly measuring their performance.*

### 5.2 Component interaction

- Voting Regressor can combine any of the regression algorithms covered in Module 10.
- It mirrors the combination idea covered for Voting Classifier in the previous lesson.
- The regression metrics in the next module such as MAE and RMSE are the tools for checking whether the ensemble really beats its base models.

### 5.3 Scalability considerations

Voting Regressor trains each model only once with no extra meta-model training step. The models are independent so n_jobs set to minus 1 trains them in parallel. Prediction cost is the sum of all the models' prediction costs.

### 5.4 Where it fits in production

Production systems use Voting Regressor when several good regression models already exist and a simple average is easy to explain to the business.

---

## 6. Examples

### 6.1 Beginner example

Average a linear regression a random forest and a k-nearest neighbours model for one new house of 1600 square feet. The vote is the plain mean of the three predictions.

```python
import numpy as np
from sklearn.ensemble import VotingRegressor, RandomForestRegressor
from sklearn.linear_model import LinearRegression
from sklearn.neighbors import KNeighborsRegressor

X = np.array([[1000], [1200], [1500], [1800], [2000], [2500]])
y = np.array([200000, 220000, 260000, 300000, 340000, 400000])

voter = VotingRegressor([
    ("lr", LinearRegression()),
    ("rf", RandomForestRegressor(n_estimators=100, random_state=42)),
    ("knn", KNeighborsRegressor(n_neighbors=2)),
]).fit(X, y)

new_house = np.array([[1600]])
for name, model in voter.named_estimators_.items():
    print(f"{name:4s} predicts: {model.predict(new_house)[0]:,.0f}")
print(f"vote predicts: {voter.predict(new_house)[0]:,.0f}")

# Output:
# lr   predicts: 277,533
# rf   predicts: 264,800
# knn  predicts: 280,000
# vote predicts: 274,111
```

Check the maths: (277,533 + 264,800 + 280,000) / 3 is 274,111.

### 6.2 Intermediate example

Compare each model with an equal average and a weighted average that gives the best model (the SVR) double weight. The diabetes dataset ships with scikit-learn. MAE is the average size of the errors in the target's units and lower is better. The next lesson covers it in detail.

```python
from sklearn.datasets import load_diabetes
from sklearn.model_selection import train_test_split
from sklearn.ensemble import VotingRegressor, RandomForestRegressor
from sklearn.linear_model import LinearRegression
from sklearn.svm import SVR
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.metrics import mean_absolute_error

X, y = load_diabetes(return_X_y=True)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.25, random_state=42)

estimators = [
    ("lr", LinearRegression()),
    ("rf", RandomForestRegressor(n_estimators=200, min_samples_leaf=5, random_state=42)),
    ("svr", make_pipeline(StandardScaler(), SVR(C=100, epsilon=10))),
]

for name, model in estimators:
    model.fit(X_train, y_train)
    print(f"{name:8s} MAE: {mean_absolute_error(y_test, model.predict(X_test)):.1f}")

equal = VotingRegressor(estimators).fit(X_train, y_train)
weighted = VotingRegressor(estimators, weights=[1, 1, 2]).fit(X_train, y_train)
print(f"equal    MAE: {mean_absolute_error(y_test, equal.predict(X_test)):.1f}")
print(f"weighted MAE: {mean_absolute_error(y_test, weighted.predict(X_test)):.1f}")

# Output:
# lr       MAE: 41.5
# rf       MAE: 42.1
# svr      MAE: 40.5
# equal    MAE: 39.9
# weighted MAE: 39.8
```

Both averages beat every single model here. The weighted version helps only a little because the three models are close in quality. Choose weights from validation data and not from the test set.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Weather services publish ensemble forecasts that average many model runs because the average is usually more accurate than a single run. Demand forecasting teams use the same idea when they average a statistical model and a gradient boosting model.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example applying a Voting Regressor on a real dataset and confirming that it returns a plain average.

```python
import numpy as np
from sklearn.datasets import load_diabetes
from sklearn.model_selection import train_test_split
from sklearn.ensemble import VotingRegressor, RandomForestRegressor
from sklearn.linear_model import LinearRegression
from sklearn.svm import SVR
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.metrics import mean_absolute_error

X, y = load_diabetes(return_X_y=True)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.25, random_state=42)

model = VotingRegressor(
    estimators=[
        ("lr", LinearRegression()),
        ("rf", RandomForestRegressor(n_estimators=200, min_samples_leaf=5, random_state=42)),
        ("svr", make_pipeline(StandardScaler(), SVR(C=100, epsilon=10))),
    ],
    n_jobs=-1,
)
model.fit(X_train, y_train)

preds = model.predict(X_test)
manual = np.mean([m.predict(X_test) for m in model.estimators_], axis=0)

print("Same as a plain average:", np.allclose(preds, manual))
print("First 3 predictions:", preds[:3].round(1))
print("Test MAE:", round(mean_absolute_error(y_test, preds), 1))

# Output:
# Same as a plain average: True
# First 3 predictions: [137.  183.8 147.7]
# Test MAE: 39.9
```

### 7.2 Code explanation

- load_diabetes gives a small real regression dataset and train_test_split keeps a test set that the models never see.
- estimators lists the individual regression models to combine each with a short label.
- The SVR sits in a pipeline with StandardScaler because SVR is sensitive to feature scale and its C and epsilon are set for a target in the hundreds.
- VotingRegressor averages their predictions. estimators_ holds the fitted models so the manual average matches predict exactly.
- n_jobs set to minus 1 fits the three models in parallel.

### 7.3 Best coding practices

- Choose diverse regression models for the best combined benefit.
- Scale features for distance and kernel based models such as KNN and SVR.
- Consider weighted averaging if some models are more reliable on validation data.
- Evaluate on a test set and not on the training rows.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing VotingRegressor and VotingClassifier.
- XGBoost LightGBM and CatBoost regressors which can be used as estimators since they follow the scikit-learn interface.

### 8.2 Frameworks

scikit-learn Pipelines can bundle preprocessing and Voting Regressor together keeping the whole process consistent.

### 8.3 Tools

The regression evaluation metrics covered in the next module help confirm whether a Voting Regressor outperforms its individual base models.

### 8.4 When to use each

Use Voting Regressor when a simple direct combination is sufficient. This closes Module 15 on Ensemble Learning. The next module moves into Model Evaluation for Regression.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Extremely simple to set up requiring no additional meta-model training.
- Can meaningfully reduce prediction variance by averaging diverse models.
- The output is easy to explain as an average of known models.

### 9.2 Drawbacks

- Less flexible than Stacking since the weights are fixed by hand and not learned.
- Simple averaging can be pulled off course by one poorly performing base model.
- An average can never be outside the range of the base predictions so it cannot fix a shared bias.

### 9.3 Trade-offs

Voting Regressor is simple and requires no extra training. But it trades away the learned weighting that Stacking provides.

### 9.4 Common mistakes

- Including a clearly weak base model that drags down the overall averaged result.
- Using simple averaging when a weighted average would better reflect each model's actual reliability.

---

## 10. Best Practices

### 10.1 Industry standards

Choose diverse and individually reasonable regression models before combining them.

### 10.2 Optimization techniques

Consider weighted averaging when some models are more reliable on validation data than others.

### 10.3 Performance recommendations

Validate that the Voting Regressor outperforms its best individual base model before adopting it.

---

## 11. Real Company Usage

### 11.1 Weather forecasting

National weather centres such as ECMWF run ensemble forecasts with many model runs and publish the ensemble mean. Averaging numeric forecasts this way is the same idea as a Voting Regressor.

### 11.2 M forecasting competitions

The M3 and M4 forecasting competitions found that simple combinations of several forecasting methods were among the most accurate entries. This is one of the best known public results in favour of averaging.

### 11.3 Kaggle competitions

Public regression solutions on Kaggle often end with a weighted average of a few gradient boosting and neural network models.

### 11.4 scikit-learn

scikit-learn ships VotingRegressor and its user guide shows it averaging gradient boosting random forest and linear regression models.

### 11.5 Production architecture

Production systems commonly use Voting Regressor as a quick low-maintenance way to combine several already trusted regression models. The whole fitted VotingRegressor is saved and deployed as one object.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a Voting Regressor on a real dataset and compare it against its individual base models.

### 12.2 Step-by-step implementation

1. Load a dataset with a numeric target.
2. Choose several diverse base regression models.
3. Build a VotingRegressor combining them.
4. Compare its performance against each individual base model.

### 12.3 Production-ready approach

A production-ready approach validates the Voting Regressor against its individual base models on held out data and picks any weights from validation results before deployment.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is including a clearly underperforming base model dragging down the overall averaged prediction.

### 13.2 Debugging techniques

If a Voting Regressor underperforms its best individual model check whether a weaker base model is pulling the average off course.

### 13.3 Monitoring

Monitor each individual base model's performance over time since a degrading model can hurt the overall combined result.

### 13.4 Logging

Log the specific base models and any weights used for each ensemble version for easier debugging later.

### 13.5 Security

There are no special security concerns unique to Voting Regressor. Load saved models only from trusted sources since pickle files can run code when loaded.

### 13.6 Cost optimization

Voting Regressor avoids the extra meta-model training cost that Stacking and Blending require keeping compute costs lower.

---

## 14. Summary

### 14.1 Key takeaways

- Voting Regressor combines several regression models by averaging their numeric predictions.
- It requires no additional meta-model training unlike Stacking or Blending.
- Weighted averaging can reflect differing trust in individual base models.

### 14.2 Important points to remember

- Choose diverse individually reasonable base models.
- Consider weighted averaging when appropriate.
- Validate that the ensemble outperforms individual models.

### 14.3 Quick revision

Voting Regressor combines several regression models through simple or weighted averaging requiring no extra meta-model training. This closes Module 15 on Ensemble Learning. The next module moves into Model Evaluation for Regression.

