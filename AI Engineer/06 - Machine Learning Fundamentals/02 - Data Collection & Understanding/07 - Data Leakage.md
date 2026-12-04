# Data Leakage

*AI Engineer › Machine Learning Fundamentals › Data Collection & Understanding* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/data-leakage

The previous lesson covered catching bad or messy values in data. This lesson covers a subtler problem: information accidentally leaking into training that should not be there.

![Test set information leaking into training making a model look accurate but fail in production](../images/data-leakage/1785841417227-178023756.png)

*This is exactly the danger of data leakage: a model that looks great during testing but was secretly given an unfair advantage.*

---

## 1. Introduction

### 1.1 What is it?

Data leakage happens when a model is trained with information it would not actually have at the moment it makes a real prediction. The leaked information can come from the test set from the future or from the answer itself.

### 1.2 Why does it exist?

Leakage is not a feature of any library. It is a name for a family of mistakes made while preparing data. The idea gets its own name because these mistakes are common and hard to see. The code runs without any error and the score looks great so nothing warns you that something is wrong.

### 1.3 Why should you learn it?

A model with leaked data looks great during testing but fails badly in the real world. Understanding leakage prevents this exact trap.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Imagine studying for an exam by accidentally seeing the answer key beforehand. You would score perfectly on that exam. But that score would not reflect how well you actually understand the material. Data leakage causes the same false confidence in a model.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A hospital builds a model to predict patient readmission. The training data accidentally includes a column recorded only after a patient is readmitted. The model looks perfect in testing then fails completely in production since that column is not available at prediction time.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A leaked model usually fails silently. It passes every offline test and only shows its true quality after real users depend on it. Learning to spot leakage early saves weeks of work and protects the trust people place in your model.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Target leakage | A feature that contains information about the outcome you are trying to predict |
| Train-test contamination | Information from the test set influencing the training process such as fitting a scaler on all rows |
| Temporal leakage | Using future information that would not be available at prediction time |
| Group leakage | The same person or item appearing in both training and test data so the model memorises it |
| Prediction time | The exact moment the model is asked for an answer in real use. Only data known by then is allowed |

### 3.2 Fundamental principles

A model should only ever see information that would genuinely be available at the moment it makes a real prediction. Anything else is leakage.

A simple way to apply this rule is to imagine the exact moment of prediction. For a loan model that moment is when the application is submitted. Salary and past repayment history are known then. The number of EMIs missed after the loan was given is not known then so it must never be a feature even though it predicts default almost perfectly.

![Target leakage and train-test contamination as the two main types of data leakage](../images/data-leakage/1785740082623-188732828.png)

*Most leakage bugs belong to one of these two families. Temporal leakage is a special case of target leakage where the leaked information comes from the future.*

### 3.3 Important components

- Target leakage where a feature reveals the answer.
- Train-test contamination where test information leaks into training.
- Temporal leakage where future data leaks into a past prediction.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Split your data into training and test sets first before any other processing.
> - Fit any transformation like scaling only on the training set.
> - Apply that same fitted transformation to the test set without refitting it.
> - Check every feature and ask whether it would genuinely be available at real prediction time.

### 4.2 Internal processing

![The correct order of fitting a scaler on training data only versus the wrong order of fitting on all data before splitting](../images/data-leakage/1785740084082-770821305.png)

*This single ordering mistake fitting a transformation before splitting is one of the most common leakage bugs in real projects.*

Why does this order matter? A scaler learns the mean and standard deviation of whatever data you give it. If the test rows are included those numbers already contain a little knowledge of the test set. The same is true for filling missing values with a column mean. It is also true for encoders that learn categories and for feature selection that looks at the target. Each of these is a fit step and every fit step must see training rows only.

### 4.3 Data flow

Data should always flow through a split first then through any fitting step never the other way around.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers avoiding information leaks. The next lesson covers the correct way to split data into training validation and test sets.

![This lesson covering avoiding information leaks with the next lesson covering the correct way to split data into sets](../images/data-leakage/1785740086173-322735149.png)

*Avoiding leakage and splitting data correctly are two sides of the same problem covered back to back in this module.*

### 5.2 Component interaction

- Data cleaned in the previous lesson still needs a leakage check before it reaches feature engineering in Module 4.
- The train-validation-test split covered in the next lesson is where many leakage mistakes actually happen.
- Any transformation fitted during feature engineering must follow the same train-first rule shown here.

### 5.3 Scalability considerations

Leakage checks need to become part of an automated pipeline. Manually checking every feature by hand does not scale once a project has hundreds of features and several people adding new ones.

### 5.4 Where it fits in production

Production systems usually compute features with the same code for training and for serving and record the time each value became known. This keeps future values out of training data and keeps training and serving consistent.

---

## 6. Examples

### 6.1 Beginner example

Here the dataset has one very large income in the test rows. Fitting the scaler on all rows lets that test value change what the model learns. Fitting on the training rows only keeps the test set truly unseen.

```python
import pandas as pd
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler

data = pd.DataFrame({"income": [40000, 55000, 62000, 48000, 71000, 39000, 250000, 52000]})
train, test = train_test_split(data, test_size=0.25, random_state=0)
print("Test rows:", test["income"].tolist())

wrong = StandardScaler().fit(data)
right = StandardScaler().fit(train)
print("Mean learned from all rows:  ", round(wrong.mean_[0]))
print("Mean learned from train only:", round(right.mean_[0]))
```

Running this prints:

```text
Test rows: [250000, 62000]
Mean learned from all rows:   77125
Mean learned from train only: 50833
```

### 6.2 Intermediate example

Leakage can create accuracy out of nothing. The data below is pure random noise so no honest model can beat about 50 percent. Selecting the best features using all rows and then cross validating gives a fake high score. Doing the same selection inside a Pipeline gives the honest answer.

```python
import numpy as np
from sklearn.feature_selection import SelectKBest, f_classif
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import cross_val_score
from sklearn.pipeline import make_pipeline

rng = np.random.default_rng(0)
X = rng.normal(size=(100, 5000))
y = rng.integers(0, 2, size=100)

X_selected = SelectKBest(f_classif, k=20).fit_transform(X, y)
leaky = cross_val_score(LogisticRegression(), X_selected, y, cv=5).mean()

pipe = make_pipeline(SelectKBest(f_classif, k=20), LogisticRegression())
honest = cross_val_score(pipe, X, y, cv=5).mean()

print(f"Select on all data then CV: {leaky:.2f}")
print(f"Select inside a Pipeline:   {honest:.2f}")
```

Running this prints:

```text
Select on all data then CV: 0.85
Select inside a Pipeline:   0.48
```

With 5,000 random columns some of them match the labels by pure chance. When selection sees every row it picks exactly those lucky columns including the rows that will later be used for testing. Inside the Pipeline selection is refitted on the training folds only so the lucky columns do not help on the held out fold.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A bank builds a loan default model. One column counts the reminder calls made to a customer. Reminder calls start only after a payment is missed so the column almost reveals the answer. Credit teams review every feature against the moment the loan application is made and remove anything recorded after it.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example showing the correct order: split first then fit a scaler only on the training data.

```python
import pandas as pd
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler

data = pd.DataFrame({
    "income": [40000, 55000, 62000, 48000, 71000, 39000],
    "purchased": [0, 1, 1, 0, 1, 0]
})

X = data[["income"]]
y = data["purchased"]

X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.33, random_state=42)

scaler = StandardScaler()
X_train_scaled = scaler.fit_transform(X_train)
X_test_scaled = scaler.transform(X_test)

print("Training rows:", X_train["income"].tolist())
print("Mean learned from training data:", scaler.mean_[0])
print("Scaled test values:", X_test_scaled.ravel().round(2).tolist())
```

Running this prints:

```text
Training rows: [39000, 62000, 71000, 48000]
Mean learned from training data: 55000.0
Scaled test values: [-1.21, 0.0]
```

The mean of 55,000 comes only from the four training rows. The test rows are scaled with that mean and are never used to learn it. The same idea can be written more safely with a Pipeline which bundles the scaler and the model so that fit always runs on training data only.

```python
import pandas as pd
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import train_test_split
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import StandardScaler

data = pd.DataFrame({
    "income": [40000, 55000, 62000, 48000, 71000, 39000, 66000, 45000],
    "purchased": [0, 1, 1, 0, 1, 0, 1, 0]
})

X_train, X_test, y_train, y_test = train_test_split(
    data[["income"]], data["purchased"], test_size=0.25, random_state=42, stratify=data["purchased"]
)

model = Pipeline([
    ("scale", StandardScaler()),
    ("clf", LogisticRegression())
])
model.fit(X_train, y_train)
print("Test accuracy:", model.score(X_test, y_test))
print("Scaler mean inside the pipeline:", model.named_steps["scale"].mean_[0])
```

Running this prints:

```text
Test accuracy: 1.0
Scaler mean inside the pipeline: 52666.666666666664
```

### 7.2 Code explanation

- train_test_split runs first before any transformation touches the data.
- fit_transform is called only on X_train so the scaler learns its mean and standard deviation from training rows alone.
- transform and not fit_transform is called on X_test so the same numbers are reused without refitting.
- In the Pipeline version model.fit runs the scaler fit and the model fit on training data. model.score only transforms the test rows. Passing the whole Pipeline to cross_val_score keeps this safe inside every fold too.

### 7.3 Best coding practices

- Always split your data before fitting any transformation.
- Double-check every feature by asking whether it would genuinely exist at real prediction time.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn Pipeline and ColumnTransformer which keep every fit step inside the training data.
- scikit-learn TimeSeriesSplit for time ordered data so validation always comes after training.
- scikit-learn GroupKFold and GroupShuffleSplit which keep all rows of one customer or patient on the same side of the split.
- pandas for inspecting each feature and the time at which it is recorded.

### 8.2 Frameworks

scikit-learn Pipelines are the standard way to prevent leakage caused by fitting transformations in the wrong order. They also work with cross_val_score and GridSearchCV so tuning stays leak free.

### 8.3 Tools

A quick audit is to train a tiny model on each feature alone and look at its score. A single column that predicts the target almost perfectly is a strong hint of target leakage. Profiling tools like ydata-profiling can show such suspiciously strong correlations in one report.

### 8.4 When to use each

Use a Pipeline whenever a project has any fitted step. Use TimeSeriesSplit when rows have dates and GroupKFold when one person can appear in many rows. The next lesson covers Train Validation Test Split which builds directly on the split first principle from this lesson.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catching leakage early prevents a model from failing embarrassingly after deployment.
- A leakage-free model gives an honest trustworthy estimate of real-world performance.

### 9.2 Drawbacks

- Leakage can be genuinely subtle and easy to miss even for experienced practitioners.
- Removing a leaked feature sometimes drops apparent performance significantly that can be an uncomfortable but necessary correction.

### 9.3 Trade-offs

An honest leakage-free model may look less impressive on paper. But it will actually work once deployed that is what really matters.

### 9.4 Common mistakes

- Fitting a scaler or encoder on the full dataset before splitting.
- Including a feature that is only recorded after the event you are trying to predict.

---

## 10. Best Practices

### 10.1 Industry standards

Always split data first then fit any transformation strictly on the training portion.

### 10.2 Optimization techniques

Use scikit-learn Pipelines to enforce correct ordering automatically removing the chance of human error.

### 10.3 Performance recommendations

Audit every feature and ask a simple question: would this value genuinely be known before the event you are predicting happens?

---

## 11. Real Company Usage

### 11.1 Google

Google's Rules of Machine Learning guide by Martin Zinkevich warns about training serving skew and advises logging the features used at serving time so training uses the same values the model will really see.

### 11.2 OpenAI

OpenAI's GPT-3 paper has a full section on test set contamination. The team measured how much benchmark data had overlapped with the web training data and reported results on clean subsets.

### 11.3 Meta

Meta's Llama 2 paper includes a dataset contamination analysis that checks whether evaluation benchmarks appeared in the pretraining data.

### 11.4 Netflix

For recommendation systems like the ones streaming services run the classic leakage risk is using viewing events that happened after the moment being predicted. Such models are trained on past windows and tested on later windows.

### 11.5 Amazon

Amazon SageMaker Feature Store keeps an event time for every record so teams can build point in time correct training sets that contain only values known at each moment.

### 11.6 Microsoft

Automated ML for forecasting in Azure Machine Learning uses rolling origin cross validation so every validation fold comes after its training data in time.

### 11.7 Production architecture

Production feature stores keep an offline store for training and an online store for serving. They join features using point in time lookups so a training row only gets values that existed at that row's timestamp.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Take a dataset split it correctly then audit each feature for possible leakage. For every column write down when that value becomes known compared with the moment of prediction.

### 12.2 Step-by-step implementation

1. Split a dataset into training and test sets before touching any other processing step.
2. Build a Pipeline with a StandardScaler and a model and fit it on the training set only.
3. Score the Pipeline on the test set and also with cross_val_score on the training set.
4. Train a one feature model for each column and flag any column whose score is close to perfect.
5. For each flagged column decide whether it is known before the prediction moment and drop it if not.

### 12.3 Production-ready approach

A production-ready approach wraps the entire process in a scikit-learn Pipeline. This removes leakage caused by fitting in the wrong order. Target and temporal leakage still need a human review of each feature because no tool can know when a value is recorded in your business.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A suspiciously perfect test score is one of the strongest warning signs of hidden data leakage. Another common bug is removing duplicates after the split so that copies of the same row sit in both training and test data.

### 13.2 Debugging techniques

If a model performs unexpectedly well check every feature for a connection to the target before trusting the result.

### 13.3 Monitoring

Monitor real production performance closely. A large gap from test performance often points back to leakage.

### 13.4 Logging

Log exactly which features were used in each model version making leakage easier to trace later.

### 13.5 Security

Be careful that sensitive information does not leak into a model through an indirect seemingly harmless feature.

### 13.6 Cost optimization

Catching leakage before deployment is far cheaper than discovering it after a costly production failure.

---

## 14. Summary

### 14.1 Key takeaways

- Data leakage means information that should not be available sneaks into training.
- Always split data before fitting any transformation on it.
- A suspiciously perfect result is a strong sign that leakage happened.

### 14.2 Important points to remember

- Fit transformations only on training data.
- Audit every feature for a hidden connection to the target.
- Use a Pipeline to enforce correct ordering automatically.

### 14.3 Quick revision

Data leakage means information the model would not really have leaks into training and creates falsely great results. The next lesson covers Train Validation Test Split the correct way to divide your data into separate sets.

