# Feature Selection

*AI Engineer › NumPy & Pandas for ML/AI Engineers › NumPy + Pandas for ML* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/feature-selection

The last lesson Data Preprocessing put the whole cleaning checklist together. One of its steps was engineering new features and back in the Feature Creation lesson you learned to make more columns out of what you already had: a profit margin here an age bucket there an interaction feature somewhere else. This lesson does almost the opposite job. Instead of asking what new column you could build it asks a harder question. Out of everything sitting in your DataFrame right now including the columns you just engineered which ones actually deserve a seat at the table when you train a model? Feature creation grows your feature set. Feature selection shrinks it back down on purpose to only what earns its place.

![Feature Selection](../images/feature-selection/1785442705660-422246204.png)

*Two lessons two directions. One grows your feature set the other trims it down to what matters.*

---

## 1. Introduction

Feature selection is the practice of deliberately choosing a subset of the columns available to you and leaving the rest out of training entirely. It sounds almost like a step backward after spending a whole lesson learning to create new columns but the two skills work together. Once you have engineered every feature you can reasonably justify you almost always end up with more columns than you started with and not every one of them is going to help. Some will be dead weight. Some will just repeat information another column already carries. Feature selection is how you find those columns and cut them loose before a model ever sees them.

---

### 1.1 More Features Is Not Automatically Better

It is tempting to assume that handing a model more information can only help. More columns more context more chances to find a pattern right. In practice that intuition breaks down fast and the reason has a name: the curse of dimensionality. As you add more and more feature columns the space a model has to search through to find a good pattern grows enormously and the amount of data you actually have to fill that space does not grow anywhere near as fast. A model faced with hundreds of thin mostly irrelevant columns has a much harder time separating real signal from pure coincidence than a model looking at a dozen genuinely useful ones.

More irrelevant or redundant features can genuinely hurt a model's ability to generalize to new data it has not seen before. They add noise the model has to wade through on every prediction. They slow down training significantly since every extra column is extra computation on every single row every single pass. And they make a model meaningfully harder to interpret because now you have to explain a decision in terms of fifty inputs instead of eight. More is not free. Every column you keep has to earn that cost back.

![More Features Is Not Automatically Better](../images/feature-selection/1785442705660-593437399.png)

*The curse of dimensionality in one picture. Extra columns are never neutral they always cost something.*

> **More is not free**
> 
> It is easy to think of unused columns as harmless just sitting there doing nothing. They are not neutral. Every column you feed a model adds noise it has to filter through computation it has to pay for and complexity you have to explain later. Cutting a genuinely useless column is a pure win not a tradeoff.

---

### 1.2 What This Lesson Covers

This lesson works through four practical techniques for trimming a feature set down roughly in order from simplest to most systematic all of them implementable with pandas and NumPy alone plus one standard scikit-learn tool worth knowing about.

- Removing zero and near zero variance columns the simplest possible filter
- Removing highly correlated redundant features using a correlation matrix between features
- Checking correlation between each feature and the target column as a relevance filter
- Variance thresholding as a more formal systematic version of the near zero variance idea

It closes with a worked example on a realistic feature rich dataset that runs all three pandas techniques back to back and ends with a visibly smaller more focused set of columns than it started with.

---

## 2. Removing Zero and Near Zero Variance Columns

Start with the easiest case there is. A column where almost every single row holds the exact same value carries essentially no information for a model to learn from. If a signup_country column reads US for every row in your dataset a model cannot possibly use it to distinguish one row from another because there is nothing to distinguish. Every row looks identical on that one column. This is called zero variance or near zero variance when a handful of rows differ but the overwhelming majority still sit on one repeated value.

![Removing Zero and Near Zero Variance Columns](../images/feature-selection/1785442705661-268036574.png)

*A column that barely changes cannot help a model tell rows apart. It is dead weight and it is the easiest kind to spot.*

---

### 2.1 Spotting Dead Columns With .var and .nunique

Pandas gives you two extremely quick ways to flag these columns. `.var()` computes the statistical variance of a numeric column and a variance at or near zero means the values barely move at all. `.nunique()` counts how many distinct values a column holds numeric or not and a column where `nunique()` returns 1 is holding exactly one repeated value across every row no exceptions.

```python
import pandas as pd

df = pd.DataFrame({
    'user_id': [101, 102, 103, 104, 105],
    'signup_country': ['US', 'US', 'US', 'US', 'US'],
    'age': [25, 34, 45, 29, 51],
    'is_active': [1, 1, 1, 1, 1],
})

print(df.var(numeric_only=True))
print(df.nunique())
# user_id        2.5
# age          119.2
# is_active      0.0
# dtype: float64
# user_id           5
# signup_country    1
# age               5
# is_active         1
# dtype: int64
```

The output tells the story immediately. `is_active` has a variance of exactly 0.0 since every row holds the same value 1. `signup_country` is not numeric so it does not show up in `.var()` at all but `.nunique()` reports 1 for it the same dead giveaway in a different tool. `age` by contrast has real spread in both its variance and its unique value count meaning it is genuinely carrying information from row to row. Notice user_id too. It has plenty of variance and five unique values but it is just a row label. An ID column passes every variance check and still carries no real signal so drop identifiers by judgment before any of these filters run.

---

### 2.2 Dropping the Dead Weight

Once you have flagged the offenders dropping them is a one line operation. Use `.var()` for your numeric columns and `.nunique()` for everything else since a constant text column will never show up in a numeric variance check at all.

```python
near_zero_var_cols = df.var(numeric_only=True)
dead_numeric_cols = near_zero_var_cols[near_zero_var_cols < 0.01].index.tolist()

single_value_cols = [c for c in df.columns if df[c].nunique() <= 1]

df = df.drop(columns=list(set(dead_numeric_cols + single_value_cols)))
print(df.columns.tolist())
# ['user_id', 'age']
```

> **Numeric variance and nunique are not interchangeable**
> 
> A variance threshold only makes sense on numeric columns. In current pandas calling df.var() on a DataFrame with text columns raises a TypeError so you pass numeric_only=True and text columns are simply left out. .nunique() works on every column type numeric or text but it only catches the extreme case of a single repeated value. Variance is also scale dependent. A 0 or 1 flag that is 1 in 99 rows out of 100 has a variance of only about 0.01 while a price column in rupees can have a variance in the crores even if it barely changes in relative terms. Pick thresholds per kind of column and eyeball value_counts() on anything borderline before you commit to dropping it.

---

## 3. Removing Highly Correlated Redundant Features

The next filter builds on correlation something you already have some working knowledge of from earlier in this course. If two feature columns are extremely highly correlated with each other close to 1 or close to negative 1 they are largely carrying the same information twice. Keeping both adds redundancy to your feature set without adding any real new signal for the model to work with. For linear models it also causes multicollinearity which makes the learned coefficients unstable and hard to interpret. This lesson only goes deep enough into correlation to use it as a practical filter. The Correlation Analysis lesson later in this module covers correlation itself in real depth.

![Removing Highly Correlated Redundant Features](../images/feature-selection/1785442705661-109714962.png)

*A correlation matrix is how you catch two columns that are quietly saying the same thing twice.*

---

### 3.1 Building a Correlation Matrix With df.corr

`df.corr()` computes the pairwise correlation between every numeric column in a dataframe all at once and returns the result as a square matrix. Every row and column pairing shows how strongly those two columns move together.

```python
homes = pd.DataFrame({
    'price': [200000, 350000, 275000, 410000, 190000],
    'square_footage': [1200, 2100, 1650, 2400, 1100],
    'square_meters': [111.5, 195.1, 153.3, 223.0, 102.2],
})

print(homes.corr())
#                    price  square_footage  square_meters
# price           1.000000        0.998881       0.998887
# square_footage  0.998881        1.000000       1.000000
# square_meters   0.998887        1.000000       1.000000
```

The matrix comes back showing `square_footage` and `square_meters` correlated at essentially 1.0. That is not a coincidence it is a unit conversion of the exact same underlying measurement. A model that gets both columns is not getting two different pieces of information about a home it is getting the same piece of information twice once in feet and once in meters.

---

### 3.2 Deciding Which of a Redundant Pair to Drop

Once a correlation matrix flags a redundant pair the fix is simple: keep one of the two and drop the other. Which one you keep is mostly a judgment call favor whichever is more directly interpretable to whoever reads the model later or whichever is cheaper and more reliable to collect at prediction time. Here keeping `square_footage` and dropping `square_meters` is a reasonable default since square footage is the more common unit in this dataset's market.

```python
homes = homes.drop(columns=['square_meters'])
print(homes.columns.tolist())
# ['price', 'square_footage']
```

![Deciding Which of a Redundant Pair to Drop](../images/feature-selection/1785442705662-3257793.png)

*Two columns saying the same thing does not double the signal a model gets. It just doubles the redundancy.*

> **Correlation analysis gets its own lesson later in this module**
> 
> A single correlation number close to 1 is a strong practical signal to act on but it is a simplified read. Real correlation matrices on real datasets can have several near redundant pairs at once and choosing which member of each pair to keep can get more nuanced than a single rule of thumb. The Correlation Analysis lesson later in this module covers that in the depth it deserves. For now treat anything above roughly 0.9 or below roughly negative 0.9 between two features as worth a second look.

---

## 4. Feature Versus Target Correlation as a Relevance Filter

So far both filters looked only at the feature columns among themselves. This one brings the actual target column into the picture the thing you are trying to predict. Computing a correlation matrix specifically between each feature and the target gives you a simple genuinely useful relevance filter. A feature with a correlation close to zero against the target is a weak candidate on its own since it barely moves in step with the very thing you are trying to model.

![Feature Versus Target Correlation as a Relevance Filter](../images/feature-selection/1785442705662-373545440.png)

*If a feature barely moves with the target it has little to offer a model on its own.*

---

### 4.1 Computing Feature to Target Correlation

The mechanics are almost identical to the feature versus feature check from the previous section just read one specific row or column of the result back out the one matching your target.

```python
churn = pd.DataFrame({
    'churn': [1, 0, 1, 0, 0, 1, 0, 1],
    'tenure_months': [2, 34, 5, 41, 29, 3, 55, 6],
    'monthly_charges': [95, 42, 88, 39, 45, 91, 37, 84],
    'favorite_color_code': [3, 1, 4, 2, 5, 2, 3, 1],
})

target_corr = churn.corr()['churn'].drop('churn')
print(target_corr)
# tenure_months         -0.931028
# monthly_charges        0.989465
# favorite_color_code   -0.094916
# Name: churn, dtype: float64
```

`tenure_months` and `monthly_charges` both come back with a real sizeable correlation against `churn` that lines up with the intuition that shorter tenure and higher monthly charges genuinely relate to whether someone cancels. `favorite_color_code` comes back with a correlation near zero that is exactly what you would expect from a column that has nothing meaningful to do with the outcome. It is a solid candidate to drop.

---

### 4.2 The Linear Relationship Limitation

Here is the real limitation you have to keep in mind before you drop anything based on this filter alone. Correlation only captures linear relationships. It measures how closely a straight line describes the relationship between a feature and the target. A feature can be genuinely powerful in a nonlinear way moving the target strongly in a curve a threshold or some other non straight-line pattern while still showing a low simple correlation score because a straight line is just the wrong shape to describe what that feature is actually doing.

![The Linear Relationship Limitation](../images/feature-selection/1785442705663-833777730.png)

*Correlation only sees straight lines. A feature can be quietly powerful in a curve and still score close to zero.*

> **Correlation only captures linear relationships**
> 
> This is the single most important caveat in this entire lesson. A near zero correlation with the target is a helpful first filter not a final verdict. Do not treat it as proof a feature is useless. Treat it as a flag worth a second look ideally alongside a nonlinear model's own feature importance output before you commit to dropping anything on correlation alone.

> **Select features on the training rows only**
> 
> Feature versus target correlation uses the target so it is a fitted statistic just like the median and the scaling numbers in the Data Preprocessing lesson. If you compute it on the full dataset and then split you leak test information into your choice of columns and your test score looks better than it should. In a real project split first and run every target based selection check on the training rows only. The examples in this lesson use one small DataFrame to keep the mechanics clear.

---

## 5. Variance Thresholding as a Formal Tool

Section 2 dropped dead columns by hand computing variance and nunique yourself and deciding on a cutoff as you went. Variance thresholding is a slightly more formal systematic version of that exact same idea and it is worth knowing the standard tool for doing it at scale once your dataset grows past a handful of columns you can eyeball.

![Variance Thresholding as a Formal Tool](../images/feature-selection/1785442705902-768012202.png)

*Same idea as computing variance by hand just packaged into one reusable systematic step.*

---

### 5.1 scikit-learn's VarianceThreshold

`VarianceThreshold` from `sklearn.feature_selection` is the standard tool for this at scale. You give it a threshold fit it on your numeric feature columns and it hands back a boolean mask telling you exactly which columns cleared the bar and which did not.

```python
from sklearn.feature_selection import VarianceThreshold

numeric_cols = df.select_dtypes(include='number').columns

selector = VarianceThreshold(threshold=0.01)
selector.fit(df[numeric_cols])

kept_columns = numeric_cols[selector.get_support()]
print(kept_columns.tolist())
# ['user_id', 'age']
```

For a small hand inspectable dataset computing `.var()` yourself and eyeballing the result is often faster and perfectly fine. `VarianceThreshold` starts earning its keep once you have dozens or hundreds of numeric columns and need one reusable repeatable step you can drop straight into a preprocessing pipeline rather than a one off manual check. It is fitted like any other scikit-learn transformer so fit it on training data only. Notice that user_id survives here too which is a reminder that no variance filter replaces dropping identifier columns by judgment.

---

## 6. Worked Example: Narrowing Down a Feature Rich Dataset

Time to put all three pandas techniques from this lesson to work together back to back on one dataset. A real estate dataset arrives with a price target and six feature columns. Some of those columns are dead weight one pair is quietly redundant and one is barely related to price at all. None of that is obvious just from glancing at the raw dataframe. It only becomes obvious once you actually run the checks.

![Worked Example: Narrowing Down a Feature Rich Dataset](../images/feature-selection/1785442705904-154812480.png)

*Three filters applied in sequence on the exact same dataset. Each one earns its place before the next runs.*

---

### 6.1 The Raw Data

```python
import numpy as np
import pandas as pd

data = pd.DataFrame({
    'price': [200000, 350000, 275000, 410000, 190000, 300000, 430000, 230000],
    'square_footage': [1200, 2100, 1650, 2400, 1100, 1800, 2600, 1400],
    'square_meters': [111.5, 195.1, 153.3, 223.0, 102.2, 167.2, 241.5, 130.1],
    'bedrooms': [2, 4, 3, 4, 2, 3, 5, 2],
    'bathrooms': [1, 3, 2, 4, 1, 2, 3, 2],
    'year_built': [1998, 2015, 1975, 2020, 2005, 2001, 2022, 1990],
    'listing_currency': ['USD', 'USD', 'USD', 'USD', 'USD', 'USD', 'USD', 'USD'],
    'lucky_number': [42, 7, 88, 15, 63, 29, 91, 3],
})
print(data.shape)
# (8, 8)
```

Seven feature columns sit alongside `price` the target: `square_footage` `square_meters` `bedrooms` `bathrooms` `year_built` `listing_currency` and `lucky_number`. That is eight columns total once you count price itself. Not every one of those seven features deserves to reach a model.

---

### 6.2 Dropping Zero and Near Zero Variance Columns

Run the same check from section 2 across the whole dataset. `listing_currency` reads USD in every single row so it should jump out immediately.

```python
single_value_cols = [c for c in data.columns if data[c].nunique() <= 1]
print(single_value_cols)
# ['listing_currency']

data = data.drop(columns=single_value_cols)
print(data.columns.tolist())
# ['price', 'square_footage', 'square_meters', 'bedrooms', 'bathrooms', 'year_built', 'lucky_number']
```

`listing_currency` is gone. It never carried any information a model could use in the first place since every home in this dataset is listed in the exact same currency.

---

### 6.3 Dropping a Redundant Correlated Pair

Next build a correlation matrix across the remaining numeric feature columns and look for anything sitting close to 1 or negative 1. Reading a big matrix by eye gets hard quickly so the code also lists every pair above 0.9. It keeps only the upper triangle of the matrix so each pair appears once and the diagonal of 1s is ignored.

```python
feature_cols = ['square_footage', 'square_meters', 'bedrooms', 'bathrooms', 'year_built', 'lucky_number']
corr = data[feature_cols].corr().abs()

upper = corr.where(np.triu(np.ones(corr.shape, dtype=bool), k=1))
pairs = upper.stack()
print(pairs[pairs > 0.9].sort_values(ascending=False).round(3))
# square_footage  square_meters    1.000
#                 bedrooms         0.973
# square_meters   bedrooms         0.973
#                 bathrooms        0.912
# square_footage  bathrooms        0.912
# dtype: float64
```

`square_footage` and `square_meters` come back correlated at 1.0 exactly as expected since one is a straight unit conversion of the other. Drop one of the two. The list also flags `bedrooms` at 0.97 and `bathrooms` at 0.91 against square footage. This is where the 0.9 rule needs judgment. Bedrooms and bathrooms measure different things about a home that just happen to grow with its size and on only eight rows a correlation estimate is very noisy. Here we keep them and let the target check decide. On a real dataset with thousands of rows a correlation that high would be worth a closer look especially if you plan to fit a linear model where multicollinearity makes coefficients unstable.

```python
data = data.drop(columns=['square_meters'])
print(data.columns.tolist())
# ['price', 'square_footage', 'bedrooms', 'bathrooms', 'year_built', 'lucky_number']
```

---

### 6.4 Checking Feature Versus Target Correlation

Finally check each remaining feature against `price` itself the target this whole dataset exists to predict.

```python
target_corr = data.corr(numeric_only=True)['price'].drop('price')
print(target_corr)
# square_footage    0.998695
# bedrooms          0.969155
# bathrooms         0.921889
# year_built        0.666389
# lucky_number      0.040972
# Name: price, dtype: float64
```

`square_footage` `bedrooms` and `bathrooms` all come back strongly correlated with `price` which matches real world intuition about what drives a home's value. `year_built` shows a moderate correlation of about 0.67 which is real but weaker. `lucky_number` unsurprisingly given its name comes back at about 0.04 which is barely above zero. It is flagged as a weak candidate and dropped.

```python
data = data.drop(columns=['lucky_number'])
print(data.columns.tolist())
# ['price', 'square_footage', 'bedrooms', 'bathrooms', 'year_built']
```

---

### 6.5 Before and After

Line the two feature sets up side by side and the reduction is immediate. Seven feature columns walked in. Four walked out each one having earned its place through an actual check rather than a guess.

| Stage | Feature Columns |
|---|---|
| Before selection | square_footage square_meters bedrooms bathrooms year_built listing_currency lucky_number |
| After selection | square_footage bedrooms bathrooms year_built |

![Before and After](../images/feature-selection/1785442705905-685852206.png)

*Same dataset same target fewer columns and every one still in the mix is pulling real weight.*

Nothing about the model or the target changed. The only thing that changed is which columns get to compete for the model's attention and that alone is often enough to produce a model that trains faster generalizes better and is genuinely easier to explain to somebody else.

---

## 7. Recap

![Recap](../images/feature-selection/1785442705906-187506881.png)

*Four ideas from this lesson all aimed at the same goal a feature set with nothing riding along for free.*

- Feature selection is the counterpart to feature creation choosing intelligently which columns deserve to reach a model rather than adding more of them
- More features is not automatically better the curse of dimensionality means irrelevant or redundant columns add noise slow training and hurt generalization and interpretability
- A column with zero or near zero variance carries essentially no information and .var() or .nunique() catch these dead columns in seconds
- A correlation matrix between features flags redundant pairs close to 1 or negative 1 where keeping both columns adds no real new signal
- A correlation matrix between each feature and the target is a simple relevance filter but it only captures linear relationships so a low score is a first filter not a final verdict
- VarianceThreshold from scikit-learn is the standard systematic tool for the same near zero variance idea once a dataset grows past what you can eyeball by hand
- Any check that uses the target or is fitted like VarianceThreshold belongs on the training rows only so feature selection does not leak test information
- The worked example took a seven feature dataset down to four by running variance feature correlation and target correlation checks in sequence each one removing exactly what it was designed to catch

