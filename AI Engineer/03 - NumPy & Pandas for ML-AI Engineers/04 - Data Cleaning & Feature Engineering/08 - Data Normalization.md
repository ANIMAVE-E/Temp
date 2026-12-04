# Data Normalization

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Data Cleaning & Feature Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/data-normalization

In the very next lesson you are going to standardize a column. Right now you are going to normalize one. People throw these two words around like they mean the same thing in blog posts in interview answers sometimes even in library docs and it causes real avoidable confusion. They are not the same operation. Normalization rescales a numeric column into a fixed bounded range almost always 0 to 1. Standardization centers a column around a mean of 0 with a standard deviation of 1 and it has no fixed upper or lower bound at all. Related problems genuinely different math genuinely different results. Get that straight before anything else in this lesson and the next one will click a lot faster.

![Data Normalization](../images/data-normalization/1785442559201-587769668.png)

*The whole lesson in one picture: rescale the range stabilize the model.*

---

## 1. Introduction

Here is what this lesson actually covers. You will see why scale matters at all why an algorithm that computes distances or runs gradient descent can get badly misled by a column that happens to range in the millions next to one that ranges from 0 to 1. Then the min max formula itself worked by hand on a tiny column so the mechanic is completely obvious before any library gets involved. Then the pandas one-liner version followed by the standard scikit-learn way with MinMaxScaler and why you will reach for the library version in any real pipeline. Then two gotchas that matter a lot in practice: the exact same fit-on-train-only rule you already learned in the missing value imputation lesson and a vulnerability specific to min max normalization its sensitivity to outliers tied back to what you learned in the outlier detection lesson.

- Normalization rescales a column into a fixed bounded range most commonly 0 to 1 using the column's min and max
- Standardization covered in the very next lesson centers a column around a mean of 0 with a standard deviation of 1 and has no fixed bound
- Distance based algorithms like k-nearest neighbors and k-means and anything trained with gradient descent get distorted by unscaled features
- The formula is simple: subtract the min from a value then divide by the max minus the min and the result always lands between 0 and 1
- MinMaxScaler from scikit-learn is the standard tool for real pipelines using the same fit and transform split you already met with SimpleImputer
- Fitting a scaler on your full dataset including test rows is data leakage the exact same mistake covered in the missing value imputation lesson
- Min max normalization depends entirely on two single values the min and the max that makes it unusually sensitive to a single extreme outlier

Here is the distinction laid out side by side worth bookmarking mentally since the two terms get confused constantly.

| Aspect | Normalization (min max) | Standardization |
|---|---|---|
| What it does | Rescales values into a fixed bounded range almost always 0 to 1 | Centers values around a mean of 0 with a standard deviation of 1 |
| Formula | x minus min divided by max minus min | x minus mean divided by standard deviation |
| Resulting range | Always bounded 0 to 1 by default | Not bounded values can land anywhere |
| What it depends on | The min and max of the column | The mean and standard deviation of the column |
| Sensitivity to outliers | Very high one extreme value stretches the whole range | Lower though mean and standard deviation still shift somewhat |
| Common scikit-learn tool | MinMaxScaler | StandardScaler |
| Good fit for | Inputs that need a fixed range such as image pixel values and distance based models like KNN | Features with no natural bounds for linear models with gradient based or regularised training PCA and most neural network inputs |

![Introduction](../images/data-normalization/1785442559201-64931519.png)

*Same starting column two different destinations. Do not mix them up.*

---

## 2. Why Scale Matters For Many ML Algorithms

A lot of machine learning algorithms do not just look at a feature's value they do math directly on top of it math that assumes every feature is roughly on the same footing. When that assumption breaks because one column ranges from 0 to 1 and another ranges from 0 to 1000000 the algorithm does not politely ignore the mismatch. It lets the larger range quietly take over and it does that purely because of scale not because that feature is actually more important.

![Why Scale Matters For Many ML Algorithms](../images/data-normalization/1785442559201-151684240.png)

*A tiny genuinely important feature gets drowned out by a huge careless one.*

---

### 2.1 Distance Based Algorithms

Algorithms like k-nearest neighbors and k-means clustering decide who is close to whom by computing a distance between rows usually Euclidean distance that means squaring the difference in every feature and adding them up. If one feature's differences are typically single digits and another feature's differences are typically in the hundreds of thousands that second feature dominates the sum almost entirely no matter what the first feature actually represents.

```python
import numpy as np

point_a = np.array([0.2, 50000])   # [feature_1, feature_2]
point_b = np.array([0.9, 52000])

diff = point_a - point_b
squared = diff ** 2
print(squared.round(2).tolist())    # feature_2 swamps feature_1 completely
print(np.sqrt(squared.sum()))      # distance is essentially just feature_2's difference

# [0.49, 4000000.0]
# 2000.0001224999962
```

Look at those squared differences. Feature 1 moved by 0.7 and contributed 0.49 to the total. Feature 2 moved by 2000 and contributed four million. The overall distance is for all practical purposes just measuring feature 2. Feature 1 might be the single most predictive column in your whole dataset and this calculation would never know it purely because of the units it happens to be measured in.

---

### 2.2 Gradient Descent And Unscaled Features

Gradient descent has a version of the same problem. It nudges every weight in the direction that reduces the loss and the size of that nudge is tied to the scale of the input feature that weight multiplies. A feature sitting in the millions produces gradients that are enormous compared to a feature sitting between 0 and 1 so the optimizer ends up taking wildly uneven steps across different weights. In practice this shows up as slow unstable zig zagging training that takes far longer to converge than it should sometimes it does not converge at all without a carefully tuned learning rate.

> **Scale is not the same thing as importance**
> 
> Nothing about a feature ranging in the millions makes it more informative than a feature ranging from 0 to 1. It only means the units happen to be bigger. Distance calculations and gradient descent cannot tell the difference between scale and importance on their own that is exactly the gap normalization exists to close.

---

## 3. The Min-Max Formula

The fix is a small formula. For any value x in a column the min max normalized version of it is x minus the column's minimum divided by the column's maximum minus its minimum.

```python
x, column_min, column_max = 75, 62, 99

x_normalized = (x - column_min) / (column_max - column_min)
print(round(x_normalized, 3))

# 0.351
```

![The Min-Max Formula](../images/data-normalization/1785442559201-826323735.png)

*Same formula walked through one step at a time.*

---

### 3.1 Why It Always Lands Between 0 And 1

This is worth sitting with for a second because it explains the whole point of the formula. Plug in x equals the column's minimum and you get min minus min over max minus min that is 0 divided by anything always 0. Plug in x equals the column's maximum and you get max minus min over max minus min that is that same number divided by itself always 1. Anything strictly between the min and the max produces a fraction strictly between 0 and 1 and the ordering of values never changes the smallest value always still maps to the smallest normalized value. That is the entire guarantee: the minimum of the original column always becomes exactly 0 the maximum always becomes exactly 1 and everything else lines up proportionally in between.

---

### 3.2 A Worked Example By Hand

Nothing beats doing this once by hand before you ever call a library. Say you have five quiz scores out of 100: 62 75 88 91 and 99. The minimum is 62 the maximum is 99 so the range max minus min is 37.

| Raw score | Score minus min (62) | Divided by range (37) | Normalized value |
|---|---|---|---|
| 62 | 0 | 0 / 37 | 0.000 |
| 75 | 13 | 13 / 37 | 0.351 |
| 88 | 26 | 26 / 37 | 0.703 |
| 91 | 29 | 29 / 37 | 0.784 |
| 99 | 37 | 37 / 37 | 1.000 |

The lowest score 62 lands exactly on 0. The highest score 99 lands exactly on 1. Every score in between lands proportionally 88 is fairly close to the top of the original range and it ends up fairly close to 1 as well. Check it in plain python before reaching for anything else just to prove the formula to yourself.

```python
scores = [62, 75, 88, 91, 99]
lo, hi = min(scores), max(scores)

normalized = [(x - lo) / (hi - lo) for x in scores]
print(normalized)
# [0.0, 0.3513513513513513, 0.7027027027027027, 0.7837837837837838, 1.0]
```

![A Worked Example By Hand](../images/data-normalization/1785442559201-406643702.png)

*Same five scores same order brand new scale.*

---

## 4. Doing It Directly In Pandas

The exact same formula translates directly into a pandas one-liner using the Series methods you already know: .min() and .max().

```python
import pandas as pd

df = pd.DataFrame({"score": [62, 75, 88, 91, 99]})

df["score_normalized"] = (df["score"] - df["score"].min()) / (df["score"].max() - df["score"].min())
print(df)

#    score  score_normalized
# 0     62          0.000000
# 1     75          0.351351
# 2     88          0.702703
# 3     91          0.783784
# 4     99          1.000000
```

Same numbers as the hand calculation just computed across the whole column at once instead of one value at a time. This is genuinely fine for quick exploration in a notebook. Where it starts to fall short is a real pipeline where you need to compute min and max once on training data and reapply those exact same two numbers to new data later that is a job pandas alone was not really built for. That is exactly what the next section fixes.

---

## 5. The scikit-learn Way: MinMaxScaler

scikit-learn ships MinMaxScaler a preprocessing tool that does the exact same min max math but wraps it in the same fit and transform interface you already used with SimpleImputer in the missing value imputation lesson.

---

### 5.1 The Fit And Transform Interface

fit looks at whatever data you hand it computes the min and the max for each column and stores those two numbers inside the scaler object. transform then takes those already computed numbers and applies the formula to whatever data you pass in next without recomputing anything. fit_transform is just a convenience that does both in one call useful the very first time you use it on training data.

```python
import pandas as pd
from sklearn.preprocessing import MinMaxScaler

scores = pd.DataFrame({"score": [62, 75, 88, 91, 99]})

scaler = MinMaxScaler()
scaled = scaler.fit_transform(scores[["score"]])
print(scaled.ravel().round(4).tolist())

print(scaler.data_min_, scaler.data_max_)   # the two numbers it learned and stored

# [0.0, 0.3514, 0.7027, 0.7838, 1.0]
# [62.] [99.]
```

Identical output to the manual calculation and the pandas version that is exactly what you want to see. The scaler learned the min of 62 and the max of 99 and stored them on itself as data_min_ and data_max_.

---

### 5.2 Why The Library Version Wins In A Real Pipeline

Two concrete reasons you will reach for MinMaxScaler over the pandas one-liner once you move past a notebook. First it shares the exact same fit and transform interface as every other scikit-learn preprocessor SimpleImputer StandardScaler OneHotEncoder all of it so it drops cleanly into a Pipeline object alongside the rest of your preprocessing steps and the model itself no special casing required. Second a fitted scaler is just an object. You can pickle it save it to disk and load it back up weeks later to apply that exact same learned min and max to brand new incoming data without ever needing the original training set again. A pandas one-liner recomputes min and max from whatever DataFrame you feed it that is exactly the wrong behavior once new data starts arriving after training.

---

### 5.3 Scaling To A Different Range

0 to 1 is the default and by far the most common choice but it is not the only option. MinMaxScaler accepts a feature_range argument if some downstream step genuinely needs a different bounded range negative 1 to 1 shows up sometimes for certain neural network activation functions. The formula underneath does not change it just rescales the 0 to 1 result into whatever range you asked for.

```python
import pandas as pd
from sklearn.preprocessing import MinMaxScaler

scores = pd.DataFrame({"score": [62, 75, 88, 91, 99]})

scaler_neg1_1 = MinMaxScaler(feature_range=(-1, 1))
scaled = scaler_neg1_1.fit_transform(scores[["score"]])
print(scaled.ravel().round(4).tolist())

# [-1.0, -0.2973, 0.4054, 0.5676, 1.0]
```

Same five quiz scores from earlier same underlying min and max just stretched to land between negative 1 and 1 instead of 0 and 1. Unless you have a specific reason tied to the model you are feeding the plain 0 to 1 default is almost always the right call.

---

## 6. Data Leakage: Fit On Train Only

You already met this exact problem in the missing value imputation lesson and the rule carries over here word for word. Fit the scaler on your training data only then use that already fitted scaler to transform both the training data and the test data. Never fit on the full dataset before splitting it and never refit on test data. Computing min and max from rows that include your test set lets information about those supposedly unseen rows leak into a number your model training depends on the exact same data leakage covered in that earlier lesson just showing up in a scaler instead of an imputer this time.

![Data Leakage: Fit On Train Only](../images/data-normalization/1785442559202-840257934.png)

*fit only ever looks at training rows. Test data has not entered the picture yet.*

![Data Leakage: Fit On Train Only](../images/data-normalization/1785442559202-319797746.png)

*transform reuses the numbers learned from training. It never recomputes from test rows.*

```python
import pandas as pd
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import MinMaxScaler

X = pd.DataFrame({"feature": [12, 150, 7, 88, 23, 61, 34, 45, 19, 50]})

# WRONG: fitting before the split lets test rows influence the min and max
scaler_wrong = MinMaxScaler()
scaler_wrong.fit(X[["feature"]])            # X still contains the test rows here

# RIGHT: split first, fit only on the training rows
X_train, X_test = train_test_split(X, test_size=0.2, random_state=42)
scaler_right = MinMaxScaler()
scaler_right.fit(X_train[["feature"]])       # only ever sees training rows
X_train["feature"] = scaler_right.transform(X_train[["feature"]]).ravel()
X_test["feature"] = scaler_right.transform(X_test[["feature"]]).ravel()

print("wrong max:", scaler_wrong.data_max_[0], " right max:", scaler_right.data_max_[0])

# wrong max: 150.0  right max: 88.0
```

![Data Leakage: Fit On Train Only](../images/data-normalization/1785442560359-949855979.png)

*This is data leakage wearing a slightly different outfit than it did in the imputation lesson.*

> **Same leakage rule different preprocessor**
> 
> If you already internalized fit on train only transform on both from the missing value imputation lesson you have nothing new to learn here conceptually. MinMaxScaler StandardScaler any encoder they all follow the identical rule. Fitting on anything that includes test or production data quietly inflates how good your model looks during evaluation.

---

## 7. Outlier Sensitivity: Why Order Matters

Min max normalization has a specific weak spot the comparison table earlier already hinted at. The formula depends entirely on exactly two numbers from the whole column the min and the max. Change either one of those two numbers and every single normalized value in the column shifts because the entire 0 to 1 range gets redefined around them.

---

### 7.1 One Outlier Compresses Everything

Picture a column of otherwise ordinary values say 10 12 15 18 and 20 sitting alongside one wildly extreme outlier 10000. That single outlier becomes the new max and it drags the whole range out to nearly 10000 while every ordinary value that used to look spread out and meaningfully different from each other now gets squeezed into a tiny sliver right next to 0.

```python
import pandas as pd
from sklearn.preprocessing import MinMaxScaler

values = pd.DataFrame({"v": [10, 12, 15, 18, 20, 10000]})

scaler = MinMaxScaler()
scaled = scaler.fit_transform(values)
print(scaled.ravel().round(4).tolist())

# [0.0, 0.0002, 0.0005, 0.0008, 0.001, 1.0]
```

Look at that output. Five values that used to be clearly usefully different from one another 10 through 20 all get flattened into numbers so close to 0 that a model would struggle to tell them apart at all. Only the outlier gets to use any meaningful chunk of the 0 to 1 range. That is the whole column's spread getting sacrificed for one bad value.

![One Outlier Compresses Everything](../images/data-normalization/1785442560361-82807984.png)

*One extreme value and the rest of the column effectively stops mattering.*

---

### 7.2 Handle Outliers Before You Normalize Not After

This is precisely why the outlier detection lesson matters here and not just on its own. Find and deal with a genuine outlier first using the IQR or z-score approach you already learned there cap it remove the row or transform the column and only then run min max normalization on what remains. Normalize first and you have baked the distortion permanently into the 0 to 1 range before you ever get a clean look at it.

![Handle Outliers Before You Normalize Not After](../images/data-normalization/1785442560362-514159727.png)

*Outlier handling comes first. Normalizing a still dirty column just locks the damage in.*

> **Min max is more outlier sensitive than standardization**
> 
> This is the practical reason the comparison table earlier flagged outlier sensitivity as a real difference between the two techniques. Standardization uses the mean and standard deviation that shift some when an outlier is present but not nearly as violently as a min or a max can. If your data has real uninvestigated outliers that is a strong signal to deal with them using what you already know from the outlier detection lesson before choosing either scaling method.

---

## 8. Worked Example: MinMaxScaler On A Train And Test Split

Time to put the whole pipeline together on something closer to a real dataset a small set of house square footage values split into a training portion and a held out test portion scaled the correct way. shuffle is turned off here on purpose just so the split is easy to verify by hand instead of depending on a random draw.

```python
import pandas as pd
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import MinMaxScaler

df = pd.DataFrame({
    "square_feet": [1250, 900, 2100, 1500, 850, 1800, 1100, 1650, 2400, 1400]
})

X_train, X_test = train_test_split(df, test_size=0.3, shuffle=False)

scaler = MinMaxScaler()
scaler.fit(X_train[["square_feet"]])                       # learn min and max from training rows only

X_train["scaled"] = scaler.transform(X_train[["square_feet"]]).ravel()
X_test["scaled"] = scaler.transform(X_test[["square_feet"]]).ravel()   # reuse the same learned min and max

print("learned min:", scaler.data_min_[0], " learned max:", scaler.data_max_[0])
print(X_train)
print(X_test)

# learned min: 850.0  learned max: 2100.0
#    square_feet  scaled
# 0         1250    0.32
# 1          900    0.04
# 2         2100    1.00
# 3         1500    0.52
# 4          850    0.00
# 5         1800    0.76
# 6         1100    0.20
#    square_feet  scaled
# 7         1650    0.64
# 8         2400    1.24
# 9         1400    0.44
```

With shuffle off the first seven rows become the training set and the last three become the test set in the exact order they appear above. The scaler fits on those seven training rows only learning a min of 850 and a max of 2100 a range of 1250.

| Split | square_feet | scaled value |
|---|---|---|
| train | 1250 | 0.320 |
| train | 900 | 0.040 |
| train | 2100 | 1.000 |
| train | 1500 | 0.520 |
| train | 850 | 0.000 |
| train | 1800 | 0.760 |
| train | 1100 | 0.200 |
| test | 1650 | 0.640 |
| test | 2400 | 1.240 |
| test | 1400 | 0.440 |

The training rows land cleanly between 0 and 1 because the scaler's min and max came directly from those seven rows. The test rows get scaled using that same training min and max not their own. Two of the three test rows land comfortably inside 0 to 1. The third 2400 square feet is larger than anything the scaler saw during training so it scales to 1.240 past the top of the range. That is expected correct behavior not a bug. It is the honest cost of never letting the scaler peek at test data a genuinely larger house shows up as a value past 1 instead of quietly redefining the whole scale.

![Worked Example: MinMaxScaler On A Train And Test Split](../images/data-normalization/1785442560362-523750671.png)

*One fit call two transform calls and both splits end up on the same honest scale.*

---

## 9. Summary And What's Next

Min max normalization solves one specific common problem: features living on wildly different scales distorting distance calculations and gradient updates for reasons that have nothing to do with which feature actually matters. It does that by rescaling a column into a fixed range using nothing but the column's own min and max. Standardization up next solves a related but genuinely different problem and reaches for a different pair of numbers the mean and the standard deviation to do it.

| Concern | Handled in this lesson | Handled next |
|---|---|---|
| Fixed range like 0 to 1 | Yes min max normalization | No |
| Mean of 0 standard deviation of 1 | No | Yes data standardization |
| Fit on train only transform on both | Yes same rule as imputation | Yes identical rule applies again |
| Sensitive to a single extreme outlier | Very sensitive depends on min and max directly | Somewhat less sensitive but still worth handling outliers first |

- Normalization rescales a column into a fixed bounded range most often 0 to 1 using x minus min divided by max minus min
- Standardization centers a column around a mean of 0 with a standard deviation of 1 and has no fixed bound that is next not the same technique
- Distance based algorithms like k-nearest neighbors and k-means and anything trained with gradient descent get distorted when features sit on very different scales
- The min always maps to exactly 0 and the max always maps to exactly 1 that is why the formula always produces a value between those two bounds
- MinMaxScaler is the standard scikit-learn tool sharing the same fit and transform interface as SimpleImputer and it can be saved and reapplied to new data later
- Fit the scaler on training data only then transform both training and test data with it fitting on the full dataset before splitting is data leakage
- A single extreme outlier can compress every normal value into a tiny sliver near 0 that is exactly why outliers get handled before normalizing not after

