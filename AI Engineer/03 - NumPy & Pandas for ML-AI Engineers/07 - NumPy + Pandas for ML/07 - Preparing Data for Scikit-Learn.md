# Preparing Data for Scikit-Learn

*AI Engineer › NumPy & Pandas for ML/AI Engineers › NumPy + Pandas for ML* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/preparing-data-for-scikit-learn

Across this course you have spent lesson after lesson getting a DataFrame into genuinely model ready shape. You cleaned it you imputed the missing values you normalized or standardized the numeric columns you encoded the categorical ones you turned the result into an X array and a y array and you split those arrays into training and test sets. Every one of those steps existed for a reason but none of them exist in isolation. They all exist because a scikit-learn model is waiting on the other end and scikit-learn has very specific opinions about how it wants data handed to it. This lesson is where those opinions get spelled out explicitly and where everything you have learned so far gets assembled into one real working pipeline.

![Preparing Data for Scikit-Learn](../images/preparing-data-for-scikit-learn/1785442707619-207799795.png)

*The whole lesson in one picture from raw data to a working prediction.*

---

## 1. Why Scikit-Learn Needs Its Own Lesson

It would be reasonable to ask why scikit-learn gets its own lesson at all after you have already learned how to build X and y arrays and how to split them. The honest answer is that scikit-learn is not just a library you hand a finished array to and forget about. It has a specific consistent way of expecting that array to look a specific way it reacts when your data is not fully clean and a specific set of tools Pipeline chief among them for making sure the preprocessing you did on your training data actually gets applied the exact same way everywhere else. Skip this lesson and you can still technically call a scikit-learn function. Read it and you will understand why the library behaves the way it does instead of just memorizing which method to call.

---

### 1.1 What the Last Two Lessons Already Gave You

Two things are assumed to already be solid going into this lesson. First you know how to take a cleaned DataFrame and split it into a numeric feature array X and a target array y matching the exact shapes a model expects. Second you know how to split those arrays into a training portion and a held out test portion and you understand why that split has to happen before any fitting takes place. Neither of those mechanics gets re-explained here.

- Building X and y arrays out of a cleaned DataFrame including picking the right columns and the right shape.
- Splitting X and y into training and test sets and why the split has to happen early before any statistic gets learned.
- Fitting a preprocessor like an imputer or a scaler on training data only then reusing it on the test set first covered back in the missing value imputation lesson.

---

### 1.2 The One New Idea This Lesson Adds

What is new here is the idea that scikit-learn is not a loose collection of unrelated functions. It is one consistently designed system and once you understand the pattern that system follows you can predict how almost any tool inside it will behave before you even read its documentation. That pattern is the estimator API and it is the subject of the next section.

By the end of this lesson you will take a genuinely messy DataFrame clean it encode it split it and hand it to a real scikit-learn Pipeline fit correctly on training data only. That worked example is the closest thing this course has to a final exam.

---

## 2. The Estimator API: One Pattern Every Object

Open the documentation for a linear regression model a decision tree a missing value imputer and a feature scaler four objects that do wildly different jobs and you will find they all expose almost exactly the same handful of methods. That is not an accident and it is not laziness on scikit-learn's part. It is a deliberate design choice called the estimator API and it is the single idea that makes the rest of this lesson make sense.

---

### 2.1 Two Flavors of the Same Pattern

Every object in scikit-learn that learns something from data is called an estimator and almost every estimator falls into one of two flavors. Predictors like a regression model or a classifier expose fit and predict. Transformers like a scaler an imputer or an encoder expose fit and transform. The verb changes depending on whether the object's job is to output a prediction or to output a reshaped version of the data itself but the shape of the workflow learn first then apply never changes.

- A model like LinearRegression or DecisionTreeClassifier calls fit to learn from training data then predict to produce outputs on new data.
- A transformer like SimpleImputer StandardScaler or OneHotEncoder calls fit to learn something about the training data then transform to apply that learned knowledge to any data you hand it.
- Both flavors share the same first step. Nothing gets learned until fit is called.

```python
import numpy as np
from sklearn.model_selection import train_test_split
from sklearn.linear_model import LinearRegression
from sklearn.preprocessing import StandardScaler

rng = np.random.default_rng(0)
X = rng.uniform(0, 100, size=(100, 3))
y = X @ np.array([2.0, -1.0, 0.5]) + rng.normal(0, 5, size=100)
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.2, random_state=42
)

model = LinearRegression()
model.fit(X_train, y_train)
predictions = model.predict(X_test)

scaler = StandardScaler()
scaler.fit(X_train)
X_train_scaled = scaler.transform(X_train)
X_test_scaled = scaler.transform(X_test)

print(predictions.shape)
print(model.coef_.round(1))
print(np.abs(X_train_scaled.mean(axis=0)).round(2), X_train_scaled.std(axis=0).round(2))
# (20,)
# [ 2.  -1.   0.5]
# [0. 0. 0.] [1. 1. 1.]
```

The data here is made up on purpose so you can check the result. y was built as 2 times the first column minus the second plus half the third with some noise and fit recovers exactly those coefficients. After the scaler learns its statistics every training column has a mean of 0 and a standard deviation of 1. The snippets in sections 2 to 5 reuse this X_train and X_test so you can run them one after another.

![Two Flavors of the Same Pattern](../images/preparing-data-for-scikit-learn/1785442707619-198189923.png)

*A predictor follows fit on train then predict on new data.*

---

### 2.2 What fit Actually Learns

The word fit means something slightly different depending on what kind of object is calling it and that is worth being explicit about instead of leaving fuzzy. For a model fit means solving for the model's internal parameters the weights and biases or the split points in a tree that make it perform well on the training data. For a scaler fit means computing statistics the mean and standard deviation for StandardScaler or the minimum and maximum for MinMaxScaler. For an imputer fit means computing whatever fill value a mean a median a constant it will later use to patch missing values. Different math same underlying idea: fit is the one and only moment where the object looks at your training data and remembers something about it.

| Estimator | What fit learns | What predict or transform does |
|---|---|---|
| LinearRegression | Coefficients and intercept that best fit the training data | predict returns a number for each row |
| DecisionTreeClassifier | Split rules built from the training data | predict returns a class label for each row |
| StandardScaler | Mean and standard deviation of each training column | transform rescales any data using those values |
| SimpleImputer | A fill value such as a mean or median per training column | transform fills missing values using that value |
| OneHotEncoder | The full set of categories seen in training | transform expands categories into binary columns |

![What fit Actually Learns](../images/preparing-data-for-scikit-learn/1785442707619-533407278.png)

*A transformer follows fit on train then transform on any data.*

---

### 2.3 Why This Was Never a Coincidence

Think back to every fit on train only transform on both warning that showed up in the missing value imputation lesson the data normalization lesson and the data standardization lesson. Each of those warnings was framed as a rule specific to that one preprocessor. It was not. It is the same rule stated once baked directly into how the entire estimator API is designed to be used. Once you see fit and transform as two clearly separated steps built into the library itself rather than a convention you have to remember to follow by hand the leakage rule stops feeling like a special case and starts feeling like the only way the code could possibly be structured.

> **Why the pattern matters more than any single tool**
> 
> You do not need to memorize a separate set of rules for every new scikit-learn class you meet. If it is a transformer it has fit and transform and the train only rule applies. If it is a model it has fit and predict and the same discipline about never letting test data influence fit applies just as much. Learn the pattern once and it transfers everywhere.

---

## 3. The Shape Scikit-Learn Expects

Knowing the estimator API pattern only gets you halfway. The other half is making sure the data you hand to fit and transform is actually shaped the way scikit-learn expects it. Get the shape wrong and you will hit an error before any learning even has a chance to happen.

---

### 3.1 X Must Be Two Dimensional Always

Back in the data transformation work you built X as a genuinely two dimensional array n_samples rows by n_features columns even when there is only one feature. scikit-learn holds you to that shape strictly. It expects X.shape to look like n_samples by n_features full stop no exceptions. A plain one dimensional array of length n_samples the kind of shape you would get from carelessly pulling a single pandas column with .values will be rejected the moment you try to fit a model on it.

```python
import numpy as np
import pandas as pd

rng = np.random.default_rng(1)
df = pd.DataFrame({"square_footage": rng.integers(600, 2500, size=100)})
df["price"] = df["square_footage"] * 150 + rng.integers(-20000, 20000, size=100)

X_wrong = df["square_footage"].values
print(X_wrong.shape)

X_right = df[["square_footage"]].values
print(X_right.shape)
# (100,)
# (100, 1)
```

![X Must Be Two Dimensional Always](../images/preparing-data-for-scikit-learn/1785442707619-502260474.png)

*X is always two dimensional. y is always one dimensional.*

---

### 3.2 y Is a One Dimensional Array

y works the opposite way. scikit-learn expects the target to be a flat one dimensional array of length n_samples not a two dimensional column. Pulling y straight out of a single pandas column with .values already gives you the right shape that is one of the small mercies of working with tabular data.

```python
y = df["price"].values
print(y.shape)
# (100,)
```

---

### 3.3 The Reshape You Will Reach For Constantly

If you ever end up with a 1-D array where scikit-learn wants 2-D the fix is almost always the same one line: reshape(-1, 1). The -1 tells NumPy to figure out the row count automatically and the 1 pins the column count turning a flat array into a single column 2-D array.

```python
print(X_wrong.reshape(-1, 1).shape)
# (100, 1)
```

- A single numeric feature pulled with .values comes back 1-D. Fix it with .reshape(-1, 1) or by selecting the column with double brackets df[["column"]] which already returns a DataFrame and stays 2-D.
- Passing X as 1-D to fit or transform is one of the single most common first errors newcomers to scikit-learn hit.
- y almost never needs reshaping. Leave it flat.

> **Read the error it is telling you exactly what is wrong**
> 
> A message like Expected 2D array got 1D array instead is not cryptic it is scikit-learn telling you precisely which array and which shape it wanted. Reshape and move on.

---

## 4. NaN Handling: No Silent Guessing

Here is a rule that surprises people who are used to more forgiving tools: most of scikit-learn will not guess. Feed a linear model a scaler or an SVM a NaN and it stops cold with an explicit error rather than quietly working around the gap.

---

### 4.1 fit and predict Both Refuse NaN

Most scikit-learn estimators models and transformers alike check for NaN values before doing any real work and they raise immediately if they find one. This applies to fit and it applies just as strictly to predict or transform on brand new data later on. A single missing value anywhere in the array is enough to stop the whole call. The error message even names the few estimators that do handle NaN natively such as HistGradientBoostingRegressor and HistGradientBoostingClassifier. Recent versions of the decision tree and random forest classes also accept NaN. Treat those as exceptions you choose on purpose not as a reason to skip imputation.

```python
from sklearn.linear_model import LinearRegression
import numpy as np

X = np.array([[1.0], [2.0], [np.nan], [4.0]])
y = np.array([10, 20, 30, 40])

model = LinearRegression()
model.fit(X, y)
# ValueError: Input X contains NaN.
# LinearRegression does not accept missing values encoded as NaN natively. ...
```

![fit and predict Both Refuse NaN](../images/preparing-data-for-scikit-learn/1785442846154-453729575.png)

*scikit-learn refuses to fit or predict on data containing NaN.*

> **This is a feature not an annoyance**
> 
> A model that silently guessed how to handle a missing value would be a model quietly making decisions you never reviewed. scikit-learn would rather fail loudly right now than let a hidden assumption about your missing data leak into every prediction it makes later.

---

### 4.2 Why the Imputation Lesson Has to Finish First

This is exactly why the missing value imputation lesson matters so much and has to be genuinely complete before you ever reach this stage. It is not enough to impute most of your columns. Any NaN left anywhere in X even in a single cell in a single column you forgot about is enough to block fit entirely. Before handing data to scikit-learn it is worth a final deliberate check something as simple as confirming X has zero NaN values left rather than assuming your earlier imputation step caught everything.

```python
print(np.isnan(X_train).sum())
# 0

# If X_train is still a pandas DataFrame with text columns use this instead
# print(X_train.isna().sum().sum())
```

---

## 5. fit_transform and the Golden Rule of the Test Set

You have already seen fit and transform called separately. scikit-learn also gives you a convenience method that does both in one call and it comes with a rule that is easy to state and surprisingly easy to accidentally break.

---

### 5.1 fit_transform Is fit and transform Bundled

fit_transform does exactly what it sounds like. It fits the estimator on the data you pass in and then immediately transforms that same data using what it just learned all in a single method call. It exists purely as a shortcut nothing about the underlying math changes.

```python
from sklearn.preprocessing import StandardScaler

scaler = StandardScaler()

# These two lines...
scaler.fit(X_train)
X_train_scaled = scaler.transform(X_train)

# ...do exactly the same thing as this one line
X_train_scaled = scaler.fit_transform(X_train)
```

![fit_transform Is fit and transform Bundled](../images/preparing-data-for-scikit-learn/1785442846156-491366773.png)

*fit_transform learns and transforms in one call meant for the training set.*

---

### 5.2 The Test Set Only Ever Calls transform

Here is the rule and it deserves to be said as plainly as possible: fit_transform belongs to the training set and the training set only. The test set and any brand new data you see later in production gets transform never fit_transform and never a fresh call to fit either. Calling fit_transform or fit on the test set means the scaler encoder or imputer would learn new statistics from data it is supposed to be evaluated on that is precisely the data leakage problem you already met in the imputation and normalization lessons just now expressed as a specific scikit-learn method you have to be careful not to call.

```python
scaler = StandardScaler()

# Correct
X_train_scaled = scaler.fit_transform(X_train)
X_test_scaled = scaler.transform(X_test)

# Wrong, this leaks test set statistics into the scaler
X_test_scaled = scaler.fit_transform(X_test)
```

![The Test Set Only Ever Calls transform](../images/preparing-data-for-scikit-learn/1785442846156-868839603.png)

*The test set only ever calls transform. Calling fit_transform on it leaks information.*

> **One method call one very common mistake**
> 
> It is an easy typo to make fit_transform on the test set instead of transform because the two method names look almost identical and both technically run without erroring. The bug is silent. Your model will still produce numbers they will just be quietly wrong.

---

### 5.3 Restating It As an API Rule Not Just a Concept

Every previous lesson in this module framed leakage as a general concept to watch out for. Inside scikit-learn specifically that concept collapses into one very literal rule you can check by reading your own code.

1. Call fit_transform exactly once on the training set for every preprocessor you use.
2. Call transform and only transform on the test set and on any future data reusing the exact same fitted preprocessor object.
3. Never construct a new separate preprocessor for the test set. Reuse the one already fitted on training data.

---

## 6. Pipeline: One Object Every Step

By now you have a growing list of preprocessing steps that all need to happen in a specific order an imputer maybe a scaler maybe an encoder and finally a model. Calling each one by hand in the right order on the right data every single time is exactly the kind of thing a hand rolled script gets subtly wrong months later. scikit-learn's answer to that problem is the Pipeline class.

---

### 6.1 What a Pipeline Actually Is

A Pipeline chains together a sequence of transformers and optionally one final model and wraps the whole sequence into a single object that itself behaves like an estimator. Call fit once on a Pipeline and it fits every step in order feeding the output of each transformer into the next. Call predict once and it pushes new data through every transform step in the same order before handing the result to the final model.

```python
from sklearn.pipeline import Pipeline
from sklearn.impute import SimpleImputer
from sklearn.preprocessing import StandardScaler
from sklearn.linear_model import LinearRegression

pipe = Pipeline([
    ("imputer", SimpleImputer(strategy="mean")),
    ("scaler", StandardScaler()),
    ("model", LinearRegression()),
])

pipe.fit(X_train, y_train)
predictions = pipe.predict(X_test)
```

![What a Pipeline Actually Is](../images/preparing-data-for-scikit-learn/1785442846156-622075467.png)

*A Pipeline chains preprocessing steps and a final model into one object.*

---

### 6.2 The Drift Problem This Actually Solves

A hand rolled preprocessing script has a quiet failure mode. You write it once it works and then six months later someone updates the training script but forgets to make the exact same edit in the separate script that preprocesses production data. The two versions drift apart in ways that often do not throw an error they just quietly feed the model data shaped slightly differently from what it was trained on. A Pipeline makes that whole failure mode structurally impossible because there is no second script to forget. There is one object and the exact same fitted object handles training evaluation and every future prediction.

![The Drift Problem This Actually Solves](../images/preparing-data-for-scikit-learn/1785442846157-266734841.png)

*A Pipeline guarantees identical steps every time a hand rolled script does not.*

> **A Pipeline is also a single unit you can save**
> 
> Because a fitted Pipeline is one Python object you can save it whole with a tool like joblib and load that exact same object back later in production preprocessing steps and model together with zero risk of the two falling out of sync.

---

### 6.3 Fitting and Predicting Through a Pipeline

The leakage rule from section five still applies inside a Pipeline it is just handled for you automatically. Calling pipe.fit(X_train, y_train) runs fit_transform on every preprocessing step internally using only the training data. Calling pipe.predict(X_test) runs transform never fit_transform on every preprocessing step using the statistics already learned during fit before finally calling predict on the model at the end. You get the discipline of the fit-on-train-only rule automatically without personally having to remember to call the right method at the right time.

```python
# Under the hood, pipe.fit(X_train, y_train) does roughly:
#   X1 = imputer.fit_transform(X_train)
#   X2 = scaler.fit_transform(X1)
#   model.fit(X2, y_train)

# And pipe.predict(X_test) does roughly:
#   X1 = imputer.transform(X_test)
#   X2 = scaler.transform(X1)
#   model.predict(X2)
```

---

## 7. ColumnTransformer: Different Columns Different Treatment

A single Pipeline as shown above applies every step to the entire array. That works fine when every column needs the same treatment. Real DataFrames are rarely that tidy.

---

### 7.1 Why One Preprocessor Rarely Fits Every Column

Numeric columns like age or income need scaling. Categorical columns like city or plan_type need encoding not scaling scaling a category code would be meaningless. Running one single scaler across a DataFrame with both kinds of columns mixed together does not work. ColumnTransformer exists to solve exactly this by letting you route different columns to different preprocessing steps all inside one unified object.

- Numeric columns get routed to something like StandardScaler.
- Categorical columns get routed to something like OneHotEncoder.
- The result of every branch gets combined back into a single array ready for a model.

---

### 7.2 A Quick Look at the Shape

This lesson will not go deep into every ColumnTransformer option that is a topic dense enough to deserve its own dedicated coverage. What matters here is recognizing the shape of it and knowing it exists for exactly the moment you have both numeric and categorical columns that need different handling inside one pipeline.

```python
from sklearn.compose import ColumnTransformer
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import StandardScaler, OneHotEncoder
from sklearn.linear_model import LinearRegression

preprocessor = ColumnTransformer([
    ("num", StandardScaler(), ["age", "income"]),
    ("cat", OneHotEncoder(), ["plan_type"]),
])

# A ColumnTransformer is itself a transformer, so it slots
# straight into step one of a Pipeline, model included
full_pipe = Pipeline([
    ("preprocess", preprocessor),
    ("model", LinearRegression()),
])
```

![A Quick Look at the Shape](../images/preparing-data-for-scikit-learn/1785442846157-703007866.png)

*ColumnTransformer applies different preprocessing to different columns inside one pipeline.*

---

## 8. Capstone: A Full Pipeline From Raw Data to Prediction

Time to put every piece of this course to work at once. Below is a genuinely messy DataFrame missing values a categorical column unscaled numeric columns all of it taken all the way through to a fitted scikit-learn Pipeline making real predictions.

---

### 8.1 The Raw Messy Starting Point

Here is the raw data. Notice the missing square_footage value the missing price and the plan_type column that is plainly categorical and cannot go anywhere near a scaler untouched.

```python
import pandas as pd
import numpy as np

data = {
    "square_footage": [850, 1200, np.nan, 1600, 2100, 950, 1400, 1800, 1100, 2400],
    "bedrooms":        [2, 3, 2, 3, 4, 2, 3, 4, 2, 4],
    "plan_type":       ["basic", "basic", "premium", "premium", "premium",
                          "basic", "premium", "premium", "basic", "premium"],
    "price":           [180000, 240000, 210000, 310000, np.nan,
                          190000, 275000, 350000, 215000, 410000],
}
df = pd.DataFrame(data)
print(df.isna().sum())

# square_footage    1
# bedrooms          0
# plan_type         0
# price             1
# dtype: int64
```

Ten rows two missing values one categorical column. Small enough to trace by hand messy enough to actually need everything covered in this lesson.

---

### 8.2 Separating Features Target and Column Types

First drop rows where the target itself is missing price is the one thing you cannot impute your way around. Then split the remaining DataFrame into a feature set X and a target array y and note which columns are numeric and which are categorical since ColumnTransformer needs that list.

```python
df = df.dropna(subset=["price"])

X = df[["square_footage", "bedrooms", "plan_type"]]
y = df["price"].values

numeric_cols = ["square_footage", "bedrooms"]
categorical_cols = ["plan_type"]
```

---

### 8.3 Splitting Before Anything Else Gets Fit

Split now before any imputing scaling or encoding happens exactly the order the dataset splitting lesson insisted on. Everything downstream of this line only ever fits on X_train and y_train.

```python
from sklearn.model_selection import train_test_split

X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.2, random_state=42
)
print(X_train.shape, X_test.shape)   # (7, 3) (2, 3)
```

---

### 8.4 Assembling the Full Pipeline

Now build the ColumnTransformer that handles the two column types differently wrap it into a Pipeline alongside a model and fit the whole thing in one call on the training data only.

```python
from sklearn.compose import ColumnTransformer
from sklearn.pipeline import Pipeline
from sklearn.impute import SimpleImputer
from sklearn.preprocessing import StandardScaler, OneHotEncoder
from sklearn.linear_model import LinearRegression

numeric_pipeline = Pipeline([
    ("impute", SimpleImputer(strategy="mean")),
    ("scale", StandardScaler()),
])

preprocessor = ColumnTransformer([
    ("num", numeric_pipeline, numeric_cols),
    ("cat", OneHotEncoder(handle_unknown="ignore"), categorical_cols),
])

full_pipeline = Pipeline([
    ("preprocess", preprocessor),
    ("model", LinearRegression()),
])

full_pipeline.fit(X_train, y_train)
```

![Assembling the Full Pipeline](../images/preparing-data-for-scikit-learn/1785442846157-577565121.png)

*The full capstone flow from raw DataFrame to a fitted pipeline.*

---

### 8.5 Predicting on the Test Set the Right Way

One call is all the test set gets. full_pipeline.predict(X_test) runs the imputer transform the scaler transform and the encoder transform all using statistics learned from X_train before the model produces a final number. Nothing in that call refits anything.

```python
predictions = full_pipeline.predict(X_test)
print(predictions.round())
print(y_test)
# [199849. 267175.]
# [215000. 240000.]
```

With only seven training rows the predictions are rough. The first test house is predicted at about 2 lakh against a real price of 2.15 lakh and the second at about 2.67 lakh against 2.4 lakh. Accuracy is not the point of this example. The point is that the whole messy table went from raw rows to predictions through one fitted object without a single manual transform call. OneHotEncoder with handle_unknown="ignore" also means a plan type never seen in training will not crash predict later.

> **Notice what did not happen**
> 
> At no point did the test set touch fit fit_transform or a separately built preprocessor. The exact same fitted Pipeline object that learned from training data is the one making these predictions that is the whole point.

---

## 9. Bringing It All Together

Every rule in this lesson traces back to the same underlying idea. scikit-learn is consistent on purpose and that consistency is what lets a Pipeline exist at all.

- Every estimator follows fit then predict or fit then transform. Learn one you have learned the pattern for all of them.
- X is always two dimensional n_samples by n_features. y is always one dimensional length n_samples.
- NaN values anywhere in X or y will stop fit or predict cold. Imputation has to be complete before this stage not after.
- fit_transform belongs to the training set only. The test set only ever calls transform.
- A Pipeline chains every step into one object removing the risk of a hand rolled script drifting between training and production.
- ColumnTransformer lets a single Pipeline apply different treatment to numeric and categorical columns at once.

| Method | Called on | What it does |
|---|---|---|
| fit | Training data only | Learns parameters or statistics never returns transformed data |
| transform | Training and test data | Applies what fit already learned learns nothing new |
| fit_transform | Training data only | Runs fit then transform in one call purely a shortcut |
| predict | Test or new data | Produces a final output using parameters learned during fit |

That is the whole course compressed into one working object. The next lesson Preparing Data for PyTorch/TensorFlow hands the same kind of clean arrays to deep learning frameworks which expect tensors batches and their own dtype rules instead of plain NumPy arrays.

