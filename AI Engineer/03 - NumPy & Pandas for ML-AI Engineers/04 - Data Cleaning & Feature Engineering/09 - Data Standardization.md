# Data Standardization

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Data Cleaning & Feature Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/data-standardization

Picture two features sitting side by side in the same dataset: a person's age hovering somewhere between 20 and 80 and their monthly income sprawling from twenty thousand rupees to two lakh or more. Feed both of those straight into a lot of ML algorithms and the income column will completely dominate not because it matters more just because its numbers are bigger. Standardization fixes that by rescaling every numeric column so it has a mean of exactly 0 and a standard deviation of exactly 1. That is different from normalization that squeezes values into a fixed range like 0 to 1. This lesson is entirely about standardization: the formula behind it when to reach for it when to skip it and how to do it correctly in pandas and scikit-learn.

---

## 1. What Is Data Standardization

Standardization often called z-score standardization takes a numeric column and rescales it so the transformed values have a mean of 0 and a standard deviation of 1. It does not care what range the original values started in. Ages income temperatures pixel intensities it does not matter the output always lands centered on 0 with a spread of 1.

This is a genuinely different goal from normalization. Normalization forces every value into a fixed bounded range almost always 0 to 1. Standardization does not force values into any particular range at all. It just recenters the data around 0 and rescales it so one unit equals one standard deviation. Both are forms of feature scaling both matter for the same reason keeping features on comparable footing but they get there through different math and they suit different situations.

- Preparing features for regularised linear or logistic regression so the penalty treats every coefficient fairly and gradient based solvers converge faster.
- Running PCA that is mathematically built on variance and needs every feature contributing fairly.
- Feeding input into a neural network where standardized inputs keep training stable from the very first epoch.
- Comparing two features that live on wildly different scales like age in years next to income in dollars.

> **Standardization does not mean normal distribution**
> 
> A common mix up: standardizing a column does not make it follow a normal distribution or bell curve. It only fixes the mean and standard deviation. If the original data was skewed the standardized version is still skewed just recentered and rescaled.

![What Is Data Standardization](../images/data-standardization/1785442418265-512725319.png)

*Standardization always lands on mean 0 and standard deviation 1 no matter where the raw values started.*

---

## 2. The Z-Score Formula

The entire standardization technique boils down to one formula you probably already know from a basic statistics class: the z-score. For every value x in a column subtract the column mean then divide by the column standard deviation. That is it. The result tells you how many standard deviations away from the mean that particular value sits.

---

### 2.1 Breaking Down the Formula

Take it one operation at a time. Subtracting the mean x minus mean recenters the data so the average value becomes exactly 0. If a value equals the mean exactly that subtraction produces 0. Dividing by the standard deviation then rescales everything so one unit in the new column equals one standard deviation in the old one. A value one standard deviation above the mean becomes 1. Two standard deviations above becomes 2. A value below the mean produces a negative number naturally since it sits on the other side of the average.

```python
x, mean, std = 85000, 62000, 18000

z = (x - mean) / std
print(round(z, 2))

# 1.28
```

![Breaking Down the Formula](../images/data-standardization/1785442418265-754058403.png)

*An income of 85000 with a mean of 62000 and a standard deviation of 18000 produces a z-score of about 1.28.*

---

### 2.2 Connecting Back to Mean and Standard Deviation

None of this is new math. The statistical operations lesson in the NumPy module already walked through how NumPy computes the mean and the standard deviation which measures the typical distance of values from the mean. Standardization does not introduce any new statistical idea. It just takes those two numbers you already know how to compute and uses them to rescale a column.

The resulting z-score is a genuinely useful number on its own independent of any ML pipeline. A z-score of 0 means the value equals the mean exactly. A z-score of 2 means the value sits two standard deviations above the mean unusually high for a roughly normal distribution. A z-score of negative 1.5 means the value sits one and a half standard deviations below the mean. That interpretation is exactly why this technique is called z-score standardization in the first place.

> **Standardizing does not change the shape of the distribution**
> 
> Standardization is a linear transformation just a shift and a rescale. It moves and stretches or shrinks the data but it never changes the shape of the distribution. A skewed column stays skewed after standardization it is just centered at 0 now instead of wherever the raw mean happened to be.

---

## 3. No Fixed Bounds

Here is the property that trips people up the first time they use standardization: there is no ceiling and no floor. A standardized value can technically be any real number at all positive or negative large or small. That is a direct consequence of dividing by the standard deviation instead of by a fixed range.

---

### 3.1 Standardization vs Normalization at a Glance

| Aspect | Normalization | Standardization |
|---|---|---|
| Resulting range | Fixed almost always 0 to 1 | No fixed range values can be any real number |
| What it centers on | The minimum and maximum of the column | The mean of the column |
| Formula | x minus min divided by max minus min | x minus mean divided by standard deviation |
| Sensitive to outliers | Very sensitive one extreme value stretches the whole range | Less sensitive proportionally though outliers still shift the mean and standard deviation somewhat |
| Typical use case | Distance based methods needing a bounded input image pixel values | Linear models PCA neural networks |

![Standardization vs Normalization at a Glance](../images/data-standardization/1785442418265-929446660.png)

*Normalization always outputs a bounded range. Standardization has no upper or lower limit at all.*

---

### 3.2 Why Most Values Land Between Negative 3 and 3

Even though there is no hard mathematical bound in practice for data that is roughly normally distributed the overwhelming majority of standardized values end up somewhere between negative 3 and positive 3. That is not a coincidence it falls straight out of how standard deviations work. About 68 percent of values in a normal distribution sit within one standard deviation of the mean about 95 percent sit within two and about 99.7 percent sit within three. Once you standardize those same percentages describe how close a value's z-score sits to 0.

![Why Most Values Land Between Negative 3 and 3](../images/data-standardization/1785442418265-706270885.png)

*For roughly normal data almost every standardized value lands within three standard deviations of 0.*

> **A big z-score is a real signal not a bug**
> 
> If you standardize a column and see a value with a z-score of 6 or 8 that is usually a genuine outlier in the raw data not a mistake in your code. Standardization does not clip or cap anything so extreme raw values produce extreme z-scores. That property is actually useful it is one of the simplest ways to flag outliers in the first place.

---

## 4. Doing It Manually in Pandas

You can standardize a single column in pandas with one line no extra library needed. It is worth doing by hand at least once so the formula stops feeling abstract.

```python
import pandas as pd

df = pd.DataFrame({"income": [32000, 68000, 91000, 145000, 41000, 210000, 118000, 55000]})

df['income_standardized'] = (df['income'] - df['income'].mean()) / df['income'].std()
```

Read it the same way you read the formula itself. df['income'].mean() computes the column's average. Subtracting that from every value in df['income'] recenters the column around 0. df['income'].std() computes the spread. Dividing by it rescales the column so one unit now equals one standard deviation. pandas applies both operations across the entire column at once no loop required.

> **pandas and NumPy disagree on the default std formula**
> 
> This one catches people constantly. pandas' .std() defaults to ddof=1 the sample standard deviation dividing by N minus 1. NumPy's np.std() defaults to ddof=0 the population standard deviation dividing by N. scikit-learn's StandardScaler also divides by N. So the pandas one-liner above and StandardScaler give slightly different numbers on the same column. On a few hundred rows or more the gap is tiny and either is fine for modelling. What matters is using one formula consistently. Pass ddof=0 to pandas .std() when you want it to match StandardScaler exactly.

```python
print(round(df['income_standardized'].mean(), 10))   # 0 up to floating point noise
print(round(df['income_standardized'].std(), 10))    # 1
print(round(df['income_standardized'].std(ddof=0), 4))   # what StandardScaler would report

# 0.0
# 1.0
# 0.9354
```

That is the whole point of standardization proven by direct observation. The mean of the transformed column lands on 0 and the standard deviation lands on 1. Any tiny nonzero digits you might see without rounding are just floating point noise. The last line shows the ddof difference from the note above. Measured the StandardScaler way the same column has a spread of about 0.94 instead of 1.

---

## 5. StandardScaler: The Scikit-learn Way

The manual pandas approach works fine for a quick one off column but real ML pipelines reach for scikit-learn StandardScaler instead. It does the exact same math subtract the mean divide by the standard deviation but it packages that math into an object you can fit once and reuse consistently across many columns many datasets and a full training pipeline.

---

### 5.1 Fit on Train Only

This follows the exact same fit and transform pattern already covered for SimpleImputer in the missing value imputation lesson and the same rule applies here: fit the scaler on your training data only never on the full dataset before splitting. Fitting on everything leaks information about your test set mean and standard deviation into training quietly inflating how well your model appears to perform. The snippets in this section use the X_train and X_test split built in section 9.1.

```python
from sklearn.preprocessing import StandardScaler

scaler = StandardScaler()
scaler.fit(X_train)   # X_train is the training split, as in section 9

print(scaler.mean_)   # the learned mean, one value per column
print(scaler.scale_)  # the learned standard deviation, one value per column
```

![Fit on Train Only](../images/data-standardization/1785442418266-644579528.png)

*fit looks only at the training split and stores the mean and standard deviation it finds there.*

---

### 5.2 Transform Train and Test

Once the scaler is fit use transform not fit_transform on the test set. transform reuses the mean and standard deviation the scaler already learned from training and applies that exact same math to whatever data you hand it.

```python
X_train_scaled = scaler.transform(X_train)
X_test_scaled = scaler.transform(X_test)
```

![Transform Train and Test](../images/data-standardization/1785442418266-669895497.png)

*The test split gets standardized using the training split mean and standard deviation never its own.*

> **fit_transform on the training set only**
> 
> scaler.fit_transform(X_train) is just a shortcut for calling fit and then transform back to back on the same data it is fine and common on the training split. Never call fit_transform on the test split that would let the test data own mean and standard deviation leak into the transformation.

---

## 6. Algorithms That Need Standardized Input

Standardization is not busywork you run on every dataset out of habit. Some algorithms are genuinely built around the assumption that features are on a comparable scale and skipping standardization for those algorithms measurably hurts results.

---

### 6.1 Linear and Logistic Regression

For linear and logistic regression the reason depends on how the model is trained. Plain least squares regression in scikit-learn's LinearRegression is solved directly so scaling does not change its predictions. Scaling matters as soon as gradient based training or regularisation is involved. Gradient descent converges much faster when every feature sits on a similar scale. With wildly different scales the loss surface gets stretched into a long narrow valley and gradient descent zig zags across it before making progress. Regularisation such as Ridge Lasso or the default L2 penalty in LogisticRegression penalises the size of coefficients so a feature measured in rupees and one measured in years must be on the same scale for the penalty to be fair.

![Linear and Logistic Regression](../images/data-standardization/1785442418266-565217211.png)

*Standardized features round out the loss surface so gradient descent converges faster and more directly.*

---

### 6.2 PCA Depends on Standardized Input

The linear algebra module of the Statistics and Probability course covered eigenvalues and eigenvectors. PCA is an eigendecomposition of a covariance matrix and a covariance matrix is built out of variance. Variance is scale dependent. A feature measured in the tens of thousands like income has a far larger variance than a feature measured in the tens like age purely because of its units. Feed PCA unstandardized data and the highest variance feature dominates the first principal component almost automatically. Whenever your features are measured in different units standardize before PCA. Skip it only when all features already share the same unit and their raw variances are meaningful such as pixel intensities.

![PCA Depends on Standardized Input](../images/data-standardization/1785442418266-470330985.png)

*PCA operates on variance so an unstandardized feature with a huge scale can dominate the covariance matrix regardless of its real importance.*

> **scikit-learn PCA does not standardize for you**
> 
> sklearn.decomposition.PCA centers the data by subtracting the mean automatically but it does not divide by the standard deviation. If your features are on different scales you need to run StandardScaler yourself before handing data to PCA. Skipping this step is one of the most common PCA mistakes.

---

### 6.3 Neural Networks

Neural networks train far more stably when their input features are standardized. Large raw input values push weighted sums into extreme territory early in training that can saturate activation functions and produce gradients that are either tiny or huge. Standardized input keeps the numbers flowing into the first layer in a predictable moderate range that keeps gradients well behaved and lets the network learn steadily from the very first few epochs instead of fighting through instability first.

![Neural Networks](../images/data-standardization/1785442418266-838784485.png)

*Standardized input keeps gradient magnitudes in a stable range from the first epoch onward.*

---

## 7. When You Do Not Need Standardization At All

Just as important as knowing when to standardize is knowing when it is genuinely unnecessary. Applying it anyway does not usually hurt but it does not help either and it is easy to waste effort chasing a scaling step that changes nothing about your results.

---

### 7.1 Tree Based Models Are Completely Scale Insensitive

Decision trees random forests and gradient boosted trees all make their splitting decisions by comparing a single feature against a threshold one feature at a time at every node. Whether that feature ranges from 0 to 1 or from 0 to 1000000 makes no difference whatsoever to where the best threshold sits or which rows end up on which side of the split. The relative order of the values is all that matters and standardization being a straightforward shift and rescale never changes that order.

![Tree Based Models Are Completely Scale Insensitive](../images/data-standardization/1785442559198-777722157.png)

*Tree based models split on order and threshold not on scale so standardizing does not change a single split.*

> **Standardizing before a tree model is not wrong just pointless**
> 
> It will not break a decision tree random forest or gradient boosted tree and it will not change a single prediction either. If your pipeline already standardizes other features for a different model it is fine to leave a tree model copy standardized too just do not expect any benefit from it.

---

## 8. Decision Guide: Normalization vs Standardization vs No Scaling

Put everything from this lesson together and the choice usually comes down to which family your algorithm belongs to.

| Algorithm type | Recommended scaling | Why |
|---|---|---|
| Linear regression logistic regression | Standardize | Gradient based solvers converge faster and regularisation penalises every coefficient fairly |
| PCA and other variance based techniques | Standardize | Variance is scale dependent an unstandardized feature can dominate for the wrong reasons |
| Neural networks | Standardize | Keeps weighted sums and gradients in a stable moderate range |
| KNN SVM K means clustering | Normalize or standardize | Distance based methods need every feature contributing fairly either scaling approach generally works |
| Decision trees random forests gradient boosted trees | No scaling needed | Threshold based splits are completely insensitive to feature scale |

![Decision Guide: Normalization vs Standardization vs No Scaling](../images/data-standardization/1785442559200-292883114.png)

*Which scaling method to reach for mapped to the algorithm family you are training.*

When in doubt and you are not sure which family your algorithm falls into standardization is usually the safer default for anything trained with gradient based optimization and no scaling at all is the safer default for anything tree based.

---

## 9. Worked Example: Standardizing Age and Income

Time to put StandardScaler through a realistic example. Age and income are a textbook case of two features that live on completely different scales age sitting somewhere in the 20s to 80s monthly income in rupees sprawling across the tens of thousands to a few lakh. Feed them into a linear model unstandardized and income will completely overshadow age not because it is more predictive just because its raw numbers are bigger.

---

### 9.1 Building the Dataset and Splitting

Start with a small dataset holding those two columns then split it into training and test sets before touching any scaling exactly like every other lesson in this module has insisted on.

```python
import pandas as pd
from sklearn.model_selection import train_test_split

data = pd.DataFrame({
    "age": [23, 35, 41, 52, 29, 61, 47, 33, 58, 26, 44, 39],
    "income": [32000, 68000, 91000, 145000, 41000, 210000, 118000, 55000, 176000, 38000, 102000, 74000],
})
X_train, X_test = train_test_split(data, test_size=0.25, random_state=42)
print(X_train.shape, X_test.shape)

# (9, 2) (3, 2)
```

---

### 9.2 Fitting StandardScaler on the Training Split

Fit the scaler on X_train only just like section 5 laid out. It looks at the training rows and learns one mean and one standard deviation per column.

```python
from sklearn.preprocessing import StandardScaler

scaler = StandardScaler()
scaler.fit(X_train)

print('learned means:', scaler.mean_.round(1).tolist())
print('learned stds:', scaler.scale_.round(1).tolist())

# learned means: [43.9, 108666.7]
# learned stds: [10.6, 54605.7]
```

Notice the scaler learns two completely different numbers for the two columns. Age gets a mean of about 44 years and income a mean of about 1.09 lakh rupees along with two very different standard deviations to match. That is exactly the information it needs to bring both columns down to the same footing.

---

### 9.3 Applying It to the Test Split and Comparing Scales

```python
X_train_scaled = scaler.transform(X_train)
X_test_scaled = scaler.transform(X_test)

print(X_train_scaled[:3].round(2))
print(X_test_scaled[:3].round(2))

# [[ 1.33  1.23]
#  [ 1.61  1.86]
#  [-0.27 -0.32]]
# [[ 0.01 -0.12]
#  [-1.68 -1.29]
#  [-1.96 -1.4 ]]
```

Look at the output and both columns now sit in roughly the same territory mostly between negative 2 and positive 2 regardless of the fact that one started in the 20s to 80s and the other started in the tens of thousands. A model trained on these standardized features weighs age and income based on their actual relationship to whatever you are predicting not based on which one happened to have bigger raw numbers.

![Applying It to the Test Split and Comparing Scales](../images/data-standardization/1785442559200-536216380.png)

*After fitting on the training split both age and income land on the same standardized footing.*

> **Watch for test values outside the training range**
> 
> If a test row has an age or income noticeably outside anything the scaler saw during fit its z-score can land outside the usual negative 3 to 3 band. That is expected the scaler is applying training statistics to genuinely new data it is not a bug in your code.

---

## 10. Recap

- Standardization rescales a column to a mean of 0 and a standard deviation of 1 using the z-score formula x minus mean divided by standard deviation.
- Unlike normalization it has no fixed upper or lower bound though most values land between negative 3 and 3 for roughly normal data.
- You can do it by hand in pandas with one line or with scikit-learn StandardScaler for a reusable pipeline friendly version.
- Fit the scaler on training data only then use transform never fit on the test data.
- Linear models PCA and neural networks genuinely benefit from or depend on standardized input.
- Tree based models like decision trees random forests and gradient boosted trees are completely insensitive to feature scale and do not need it at all.

That wraps up the Data Cleaning and Feature Engineering module. Between imputation outlier handling encoding string and date features feature creation transformation normalization and now standardization you have the full toolkit for taking a messy raw dataset and turning it into something a model can learn from fairly. The next module moves on to time series with pandas.

