# Encoding Categories

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Data Cleaning & Feature Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/encoding-categories

Pretty much every machine learning algorithm speaks one language: numbers. Linear regression multiplies your features by weights and adds them up. K nearest neighbors measures distances between points. A neural network runs matrix multiplication on every input it receives. None of that math works on the string 'red' or the string 'Mumbai'. Before a model can learn from a categorical column like color city or plan tier you have to turn those text labels into numbers it can actually compute with.

This is a genuinely different problem from the category dtype you saw in the changing data types lesson. That lesson was about pandas storing repeated strings more efficiently under the hood the values were still text as far as any model was concerned. Here the goal is different: you are producing brand new numeric columns that a model can multiply add and measure distances on. Efficient storage and model ready numbers are two separate jobs and this lesson is entirely about the second one.

> **Not the same problem as category dtype**
> 
> astype('category') from the earlier lesson makes a text column cheaper to store in memory. It does not make the column usable by a model that expects numbers. The encoding techniques in this lesson actually replace the text with numeric values a model can compute on.

![Encoding Categories](../images/encoding-categories/1785442416431-247967438.png)

*Every encoding technique in this lesson exists to solve exactly this conversion problem.*

---

## 1. Why Machine Learning Models Need Numbers

Try to picture what a model actually does internally. Linear regression computes a weighted sum of your feature values. Gradient descent nudges those weights by computing a derivative. A distance based algorithm like k nearest neighbors subtracts one row from another and squares the result. Every one of those operations is arithmetic and arithmetic needs numbers not the word 'red' or the string 'Mumbai'.

- A color column: red blue green
- A city column: Mumbai Delhi Pune
- A subscription tier: free basic premium
- An education level: high school bachelors masters
- A customer satisfaction rating: low medium high

Feed a raw text column straight into most scikit-learn models and you will not get a gentle warning you will get a hard crash.

```python
import pandas as pd
from sklearn.linear_model import LinearRegression

df = pd.DataFrame({
    "color": ["red", "blue", "green", "red", "blue"],
    "price": [100, 120, 90, 110, 125],
})

model = LinearRegression()
model.fit(df[["color"]], df["price"])
# ValueError: could not convert string to float: 'red'
```

That error is the whole reason this lesson exists. Encoding is the step that turns 'red' into something a model can actually multiply. There are two main families of technique for doing this and picking the wrong one for your data is one of the most common and most quietly damaging mistakes in a feature engineering pipeline.

This conversion step is usually called encoding. In this module it comes after the cleaning steps you have just seen such as imputing missing values and handling outliers and before scaling and model training. Get the encoding wrong and every downstream step inherits the mistake no matter how careful the rest of your pipeline is.

---

## 2. Label Encoding: Turning Categories Into Integers

Label encoding is the simplest possible idea: look at every unique value in a column and assign each one a plain integer 0 1 2 and so on. 'red' might become 0 'blue' might become 1 'green' might become 2. The column keeps the same number of rows it just holds integers instead of strings now.

![Label Encoding: Turning Categories Into Integers](../images/encoding-categories/1785442416432-424978471.png)

*Each unique category gets one integer. Nothing about the assignment is meaningful yet.*

---

### 2.1 Label Encoding With pandas factorize()

pandas' own factorize() function is the fastest way to label encode a column. It returns two things: an array of integer codes one per row and an array of the unique labels in the order it assigned them.

```python
import pandas as pd

df = pd.DataFrame({"color": ["red", "blue", "green", "red", "blue"]})

codes, uniques = pd.factorize(df["color"])
print(codes)     # [0 1 2 0 1]
print(uniques)   # Index(['red', 'blue', 'green'], dtype='str')

df["color_encoded"] = codes
```

factorize() assigns codes in the order each value first appears in the column not alphabetically and not by any meaningful real world order. That detail matters a lot later in this lesson.

> **factorize() has a quirk with missing values**
> 
> Any NaN in the original column gets the code -1 in the output not a new separate category and it does not appear in the uniques array either. Keep that in mind if your column still has missing values when you encode it. Handle them deliberately either before or after rather than letting a silent -1 slip into your feature.

---

### 2.2 Label Encoding With scikit-learn LabelEncoder

scikit-learn's LabelEncoder does the same basic job but it fits naturally into an sklearn pipeline and importantly lets you fit on your training data and then apply that exact same mapping to your test data with transform().

```python
import pandas as pd

df = pd.DataFrame({"color": ["red", "blue", "green", "red", "blue"]})
from sklearn.preprocessing import LabelEncoder

encoder = LabelEncoder()
df["color_encoded"] = encoder.fit_transform(df["color"])

print(encoder.classes_)              # ['blue' 'green' 'red'], sorted alphabetically
print(encoder.transform(["blue"]))   # [0], reuses the exact same mapping
```

Notice LabelEncoder sorts alphabetically by default while factorize() goes by order of first appearance. Different rule same underlying idea and neither one produces an order that is meaningful by itself.

> **LabelEncoder is meant for the target column**
> 
> scikit-learn documents LabelEncoder as a tool for encoding target labels y such as the classes of a classifier. It works on one column at a time and cannot sit inside a ColumnTransformer for features. For feature columns scikit-learn offers OrdinalEncoder for ordered categories and OneHotEncoder for unordered ones. Both are covered below.

Both tools do fundamentally the same job but a few practical differences decide which one fits your workflow better.

| Aspect | pd.factorize() | sklearn LabelEncoder |
|---|---|---|
| Returns | Codes array plus a separate uniques array | Just the encoded array the mapping lives on the encoder object |
| Order used | First appearance in the column | Alphabetical order of the unique values |
| Reapply to new data | Not built in you rebuild it yourself | Built in call transform() again with the fitted encoder |
| Typical use case | Quick one off encoding inside a pandas script | Encoding the target labels y of a classification problem |

---

## 3. The Danger: Label Encoding Implies a False Ordering

Here is the part of label encoding that trips up a lot of people. Once 'red' becomes 0 'blue' becomes 1 and 'green' becomes 2 a model has no way of knowing those numbers were assigned arbitrarily. All it sees is a numeric column and to a numeric column 1 genuinely sits between 0 and 2 and the gap from 0 to 1 is the same size as the gap from 1 to 2.

![The Danger: Label Encoding Implies a False Ordering](../images/encoding-categories/1785442416432-799811557.png)

*The model has no idea this ordering was arbitrary. It just sees numbers and treats them like numbers.*

That is a completely made up relationship. Blue is not literally between red and green. Green is not twice as far from red as blue is. But plenty of algorithms will happily compute exactly that fake relationship and treat it as real. Linear and logistic regression will fit a single coefficient assuming a steady numeric trend across the categories. Distance based algorithms like k nearest neighbors and k means clustering will compute distances where the gap between color codes 0 and 2 is silently treated as twice the gap between 0 and 1. Tree based models like decision trees and random forests are somewhat more forgiving since they just pick split thresholds rather than computing distances but even they can end up with strange hard to interpret splits from an ordering that never should have existed.

```python
red, blue, green = 0, 1, 2
print(abs(red - blue))    # 1
print(abs(red - green))   # 2, model reads green as "further" from red than blue is
```

> **This is a genuinely common genuinely costly mistake**
> 
> Label encoding a non-ordinal column like color city or product category and feeding it straight into a distance based or linear model is one of the most frequent silent bugs in real feature engineering work. The model will still train and still produce predictions it will just be learning from a relationship that was never actually there.

---

## 4. When Label Encoding Is Actually Correct: Ordinal Categories

None of this means label encoding is a bad technique it means it is the wrong technique for the wrong kind of column. Some categorical columns have a genuine real world order baked into them. Think of a size column with small medium and large or a satisfaction rating of low medium and high or an education level of high school bachelors and masters. In every one of these the order is not made up it reflects something true about the data.

![When Label Encoding Is Actually Correct: Ordinal Categories](../images/encoding-categories/1785442416433-553118965.png)

*When the order is genuinely real label encoding captures it correctly instead of inventing it.*

For a column like this the numeric distance actually means something. Large genuinely is further from small than medium is in the exact sense the encoding implies. This is the one situation where label encoding is not just acceptable it is the right tool for the job.

There is one important catch. Both factorize() and LabelEncoder assign codes by order of appearance or alphabetically not by the meaningful order you actually care about. If you let either one run on a size column without guidance you might get 'medium' as 0 just because it appeared first in the dataset that quietly breaks the whole point. For a true ordinal column you need to specify the order explicitly.

```python
import pandas as pd

df = pd.DataFrame({"size": ["small", "large", "medium", "small", "large"]})

size_order = {"small": 0, "medium": 1, "large": 2}
df["size_encoded"] = df["size"].map(size_order)
```

The same explicit mapping approach works for any ordinal column not just size. A customer satisfaction rating of low medium and high follows exactly the same pattern. One caution: map() turns any value missing from your dictionary into NaN. A stray 'Medium' with a capital M would silently become NaN so check df['size_encoded'].isna().sum() after mapping.

```python
import pandas as pd

df = pd.DataFrame({"satisfaction": ["low", "high", "medium", "low"]})

satisfaction_order = {"low": 0, "medium": 1, "high": 2}
df["satisfaction_encoded"] = df["satisfaction"].map(satisfaction_order)
```

Inside a scikit-learn pipeline the same idea is OrdinalEncoder with the categories argument. You pass the order yourself and the encoder stores it so the exact same mapping is reused on test data.

```python
import pandas as pd
from sklearn.preprocessing import OrdinalEncoder

df = pd.DataFrame({"size": ["small", "large", "medium", "small"]})

encoder = OrdinalEncoder(categories=[["small", "medium", "large"]])
df["size_encoded"] = encoder.fit_transform(df[["size"]])
print(df)

#      size  size_encoded
# 0   small           0.0
# 1   large           2.0
# 2  medium           1.0
# 3   small           0.0
```

> **Never trust the default order on an ordinal column**
> 
> factorize() and LabelEncoder both ignore the real world meaning of your categories. For genuinely ordinal data always build an explicit mapping dictionary yourself instead of relying on whatever order the function happens to produce.

---

## 5. One Hot Encoding: The Standard Fix for Non-Ordinal Categories

For categories with no real order red blue green or Mumbai Delhi Pune the standard fix is one hot encoding. Instead of squeezing every category into one numeric column you create a separate binary column for each category. Each new column holds a 1 if that row belongs to that category and a 0 otherwise.

```python
import pandas as pd

df = pd.DataFrame({"color": ["red", "blue", "green", "red", "blue"]})

print(pd.get_dummies(df["color"], dtype=int))

#    blue  green  red
# 0     0      0    1
# 1     1      0    0
# 2     0      1    0
# 3     0      0    1
# 4     1      0    0
```

![One Hot Encoding: The Standard Fix for Non-Ordinal Categories](../images/encoding-categories/1785442416927-780525032.png)

*Each category gets its own independent 0 or 1 flag so no fake numeric relationship gets introduced.*

Because every one of these new columns is just an independent flag there is no implied ordering and no implied distance between categories anymore. Green is not numerically close to or far from red they are simply separate yes or no columns. This is exactly what solves the false ordering problem from section 3. Two details are worth knowing. get_dummies() sorts the new columns alphabetically. Since pandas 2 it also returns True and False columns by default so pass dtype=int when you want 0 and 1.

### 5.1 OneHotEncoder for Train and Test Data

get_dummies() looks only at the values present in the data you give it. Run it separately on a training set and a test set and you can get different columns. A city seen only in the test data creates an extra column and a city missing from it drops one.

```python
import pandas as pd

train = pd.DataFrame({"city": ["Mumbai", "Delhi", "Pune", "Delhi"]})
test = pd.DataFrame({"city": ["Pune", "Jaipur"]})

print(pd.get_dummies(train["city"], dtype=int).columns.tolist())
print(pd.get_dummies(test["city"], dtype=int).columns.tolist())

# ['Delhi', 'Mumbai', 'Pune']
# ['Jaipur', 'Pune']
```

scikit-learn's OneHotEncoder fixes this by learning the categories during fit() on the training data only. handle_unknown set to 'ignore' makes an unseen category such as Jaipur come out as all zeros instead of raising an error.

```python
import pandas as pd
from sklearn.preprocessing import OneHotEncoder

train = pd.DataFrame({"city": ["Mumbai", "Delhi", "Pune", "Delhi"]})
test = pd.DataFrame({"city": ["Pune", "Jaipur"]})

encoder = OneHotEncoder(handle_unknown="ignore", sparse_output=False)
encoder.fit(train[["city"]])

print(encoder.get_feature_names_out())
print(encoder.transform(test[["city"]]))

# ['city_Delhi' 'city_Mumbai' 'city_Pune']
# [[0. 0. 1.]
#  [0. 0. 0.]]
```

Use get_dummies() for quick exploration in a notebook. Use OneHotEncoder whenever the same encoding has to be applied to a test set or to live data later.

---

## 6. The Dummy Variable Trap and drop_first

One hot encoding a column with N categories technically only needs N minus 1 columns not N. If you have red blue and green and you know a row is not red and not blue it has to be green there is no other option left. The third column is fully predictable from the other two that makes it redundant.

![The Dummy Variable Trap and drop_first](../images/encoding-categories/1785442416928-762243096.png)

*If is_red and is_blue are both 0 the row has to be green. Keeping all three columns wastes information you already have.*

```python
import pandas as pd

df = pd.DataFrame({"color": ["red", "blue", "green", "red", "blue"]})
dummies = pd.get_dummies(df["color"], dtype=int)

print((dummies["blue"] + dummies["green"] + dummies["red"]).tolist())

# [1, 1, 1, 1, 1]
```

pandas' get_dummies() has a drop_first parameter built exactly for this. Set it to True and it drops the first category's column in alphabetical order keeping only N minus 1 columns. For red blue and green that means blue is dropped.

```python
import pandas as pd

df = pd.DataFrame({"color": ["red", "blue", "green", "red", "blue"]})

print(pd.get_dummies(df["color"], drop_first=True, dtype=int))

#    green  red
# 0      0    1
# 1      0    0     (this row is blue, implied by both columns being 0)
# 2      1    0
# 3      0    1
# 4      0    0
```

![The Dummy Variable Trap and drop_first](../images/encoding-categories/1785442416928-899381147.png)

*Two columns instead of three with zero loss of information.*

This matters most for linear models. If you keep all N columns alongside the model's intercept those columns always sum to exactly 1 for every row and so they duplicate the intercept. That is called perfect multicollinearity. The coefficients stop being unique because many different combinations fit the data equally well. Libraries either pick one of them quietly or warn about a singular matrix and the individual coefficients can no longer be interpreted. OneHotEncoder offers the same fix through drop='first'.

> **The dummy variable trap mostly bites linear models**
> 
> Tree based models like random forests and gradient boosting are generally unaffected by keeping all N columns since they do not rely on the same linear independence assumption. Even so dropping one column with drop_first is a safe sensible default habit no matter which model you end up using.

---

## 7. The Real Cost of One Hot Encoding: Dimensionality Explosion

One hot encoding solves the false ordering problem completely but it comes with a real practical cost: every unique category becomes an entirely new column. For a color column with three categories that is barely noticeable. For a column with genuinely many unique values it stops being harmless.

![The Real Cost of One Hot Encoding: Dimensionality Explosion](../images/encoding-categories/1785442416928-162277108.png)

*High cardinality columns turn one hot encoding from a clean fix into a serious dimensionality problem.*

Imagine a city column with 500 unique city names across your dataset. One hot encoding that single column creates 500 brand new columns almost all of which will be 0 for any given row. Your dataframe balloons in width most of the data becomes sparse training slows down and you run straight into what is often called the curse of dimensionality where a model has to work far harder to find real patterns buried in a mostly empty extremely wide feature space.

The width increase is easy to see directly. The code below builds a dataframe with 12 columns one of which is a city column holding 500 unique city names. One hot encoding it replaces that one column with 500 new ones.

```python
import numpy as np
import pandas as pd

rng = np.random.default_rng(0)
df = pd.DataFrame(rng.normal(size=(10000, 11)), columns=[f"f{i}" for i in range(11)])
df["city"] = [f"city_{i % 500}" for i in range(10000)]

print(df.shape)
print(pd.get_dummies(df, columns=["city"]).shape)

# (10000, 12)
# (10000, 511)
```

---

### 7.1 Alternatives for High Cardinality Columns

When a column has too many unique values for one hot encoding to make sense there are other techniques worth knowing. Frequency encoding replaces each category with how often it appears in the dataset which is a one liner with value_counts() and map(). Target encoding replaces each category with the average value of your target variable for that category. That can be powerful but it leaks information from the target into your features if the averages are computed on the same rows the model trains on. scikit-learn's TargetEncoder reduces this risk by computing the averages with cross fitting inside fit_transform().

![Alternatives for High Cardinality Columns](../images/encoding-categories/1785442416929-450672238.png)

*Both approaches keep the column to a single number instead of hundreds of new columns at the cost of some added complexity.*

---

## 8. Choosing Between Label Encoding and One Hot Encoding

By now the decision mostly comes down to one question: does the order of your categories mean something real? Everything else in this lesson flows from the answer.

| Situation | Use this technique | Why |
|---|---|---|
| Genuine natural order like small medium large | Label encoding with an explicit mapping or OrdinalEncoder | The numeric order matches something real about the data |
| No natural order like color city or product category | One hot encoding | Avoids inventing a false order and false distances between categories |
| Non-ordinal column with very many unique values | One hot encoding is risky consider frequency or target encoding | Avoids a dimensionality explosion from hundreds of new columns |
| Feeding a linear or logistic regression model | One hot encoding with drop_first=True or OneHotEncoder(drop='first') | Prevents the dummy variable trap and perfect multicollinearity |

> **A quick heuristic when you are not sure**
> 
> Ask yourself: if I randomly swapped the order of two categories would anything about their real world meaning change? If yes the column is ordinal and label encoding with an explicit mapping is right. If swapping them changes nothing at all the column is non-ordinal and one hot encoding is right.

---

## 9. Worked Example: Size vs Color Side by Side

The cleanest way to see the difference is to encode two columns from the exact same small dataset side by side one genuinely ordinal one genuinely not.

```python
import pandas as pd

df = pd.DataFrame({
    "size":  ["small", "large", "medium", "small", "large"],
    "color": ["red",   "blue",  "green",  "blue",  "red"],
})
print(df)

#      size  color
# 0   small    red
# 1   large   blue
# 2  medium  green
# 3   small   blue
# 4   large    red
```

---

### 9.1 Encoding the Ordinal Size Column

size has a real order: small is genuinely smaller than medium and medium is genuinely smaller than large. Label encoding with an explicit mapping is exactly right here.

```python
size_order = {"small": 0, "medium": 1, "large": 2}
df["size_encoded"] = df["size"].map(size_order)

print(df[["size", "size_encoded"]])

#      size  size_encoded
# 0   small             0
# 1   large             2
# 2  medium             1
# 3   small             0
# 4   large             2
```

![Encoding the Ordinal Size Column](../images/encoding-categories/1785442416929-113217744.png)

*One column in one meaningful numeric column out. No new columns needed.*

---

### 9.2 Encoding the Non-Ordinal Color Column

color has no real order red is not smaller or bigger than blue. One hot encoding with drop_first to avoid the dummy variable trap is the right call.

```python
color_dummies = pd.get_dummies(df["color"], prefix="color", drop_first=True, dtype=int)
df = pd.concat([df, color_dummies], axis=1)

print(df[["color", "color_green", "color_red"]])

#    color  color_green  color_red
# 0    red            0          1
# 1   blue            0          0
# 2  green            1          0
# 3   blue            0          0
# 4    red            0          1
```

![Encoding the Non-Ordinal Color Column](../images/encoding-categories/1785442416929-985627720.png)

*Blue is implied whenever both new columns are 0. Nothing about red or green is treated as bigger or smaller.*

---

### 9.3 The Result Side by Side

Look at what happened to each column. size went from three text values to a single numeric column where the numbers genuinely mean something. color went from three text values to two independent binary flags specifically because forcing it into a single ordered number would have invented a relationship that was never there.

| Column | Type | Technique used | Columns produced |
|---|---|---|---|
| size | Ordinal | Label encoding with explicit mapping | 1 (size_encoded) |
| color | Non-ordinal | One hot encoding with drop_first | 2 (color_green color_red) |

![The Result Side by Side](../images/encoding-categories/1785442416930-325720871.png)

*Same dataset same lesson two different techniques because the two columns are fundamentally different kinds of categorical data.*

---

## 10. Recap

| Aspect | Label Encoding | One Hot Encoding |
|---|---|---|
| What it produces | One numeric column with integer codes | One binary column per category |
| Best for | Genuinely ordinal categories with real order | Non-ordinal categories with no real order |
| Main risk | Implies a false order and false distance if used on non-ordinal data | Dimensionality explosion on high cardinality columns |
| Typical tools | pd.factorize() with an explicit map() or sklearn OrdinalEncoder (LabelEncoder for target labels) | pd.get_dummies() or sklearn OneHotEncoder |

- Almost every ML algorithm needs pure numeric input so text categories have to be converted before training.
- Label encoding assigns each unique category an arbitrary integer and it is fast but that arbitrary order can be silently misread as meaningful by the model.
- Use label encoding only for genuinely ordinal categories and always supply an explicit mapping rather than trusting the default order.
- One hot encoding creates one binary column per category and completely avoids the false ordering problem making it the standard choice for non-ordinal data.
- Use drop_first to avoid the dummy variable trap especially before feeding one hot encoded columns into a linear or logistic regression model.
- Watch out for high cardinality columns since one hot encoding hundreds of unique categories creates hundreds of new columns and can hurt both memory and model performance.
- Use OneHotEncoder with handle_unknown='ignore' when the same encoding must be reused on test or live data since get_dummies() only sees the categories in the data you pass it.

