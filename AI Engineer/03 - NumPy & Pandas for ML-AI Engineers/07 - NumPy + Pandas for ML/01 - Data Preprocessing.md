# Data Preprocessing

*AI Engineer › NumPy & Pandas for ML/AI Engineers › NumPy + Pandas for ML* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/data-preprocessing

You have now spent six full modules getting fluent with individual tools: creating and reshaping NumPy arrays building and filtering pandas DataFrames merging and grouping data cleaning messy columns and engineering new ones working with time series and making all of it run fast on real sized data. Every one of those skills got taught mostly in isolation one technique at a time on its own small example. Real projects do not work that way. A real dataset shows up messy and it needs several of those techniques applied together in a specific order before any model can touch it. That is exactly what this final module is about and this opening lesson walks through the entire real world workflow end to end as one coherent pipeline instead of eight separate tricks.

![Data Preprocessing](../images/data-preprocessing/1785442846157-227190030.png)

*The whole preprocessing workflow compressed into four phases. Everything in this lesson fits into one of these boxes.*

---

## 1. Welcome to the Final Module

This is **NumPy plus Pandas for ML** the seventh and final module of this course and **Data Preprocessing** is its opening lesson. Nothing about that placement is an accident. Everything before this module taught you a tool. This module teaches you how to actually use those tools together on a real dataset the way you would on the job.

- NumPy Fundamentals where you learned arrays shapes broadcasting and vectorization
- Pandas Fundamentals where you learned Series DataFrames reading data and basic inspection
- Data Manipulation where you learned merging joining grouping and reshaping
- Data Cleaning and Feature Engineering where you learned imputation outlier handling encoding and scaling
- Time Series with Pandas where you learned datetimes resampling and rolling windows
- Performance Optimization where you learned to make all of the above run fast on real sized data

Every one of those individual techniques is a piece of a puzzle. This lesson does not add a new piece. It shows you the picture the pieces make once you put them together in the right order wrap that order into something reusable and run it start to finish on a small but genuinely messy dataset. Think of everything up to this point as learning individual tools in a shop and this module as finally building the actual piece of furniture.

Call this "production shaped" as a mental label for the rest of the module. A production shaped workflow is not just correct on one notebook run it is something you could hand to a teammate run again next month on fresh data or wire into a scheduled job and trust to behave identically every time. That is a different bar than just getting a script to run once and it is the bar every lesson in this module is aiming at.

> **What this lesson deliberately skips**
> 
> You will not get a fresh deep dive into how median imputation works or the exact formula behind standardization or the mechanics of one hot encoding. Those lessons already did that job properly and this lesson names each one as it comes up so you know exactly where to go back if a detail feels fuzzy. What is new here is the order everything happens in the packaging into one reusable function and the discipline of applying that function consistently on train on test and later on production data.

---

## 2. The Standard Preprocessing Checklist

Strip away the specifics of any dataset and almost every real preprocessing job follows the same shape. Different teams give the steps slightly different names some skip a step because their data genuinely does not need it but the underlying sequence below is close to universal and it is worth having memorized cold. Picture a typical dataset you would actually work with say customer signup records used to predict who is about to churn and every step below maps onto something you would do to that exact dataset before it ever meets a model.

---

### 2.1 The Eight Steps In Order

Here is the checklist stated plainly in the order it typically runs. Hold onto this list the rest of the lesson keeps coming back to it.

1. Load the raw data from a CSV a database an API wherever it actually lives
2. Inspect it shape dtypes missing counts obvious weirdness before changing a single value
3. Handle missing values decide what a gap in the data should become
4. Handle outliers decide what an extreme value should become
5. Encode categorical columns turn text categories into numbers a model can actually use
6. Engineer new features build columns that carry more signal than the raw ones alone
7. Scale or standardize numeric columns put every number on a comparable footing
8. Split into train and test the formal boundary between what the model learns from and what it gets judged on

That last step deserves a flag right away. It is listed last because conceptually it is the final boundary you draw before modeling starts the moment you decide which rows the model is allowed to learn from. In practice though several of the steps before it specifically handling missing values handling outliers and scaling involve fitting a statistic and that statistic is only ever allowed to come from the training rows. The next section untangles exactly what that means.

![The Eight Steps In Order](../images/data-preprocessing/1785442846158-226591775.png)

*The first half of the checklist: getting the data in and understanding what is actually wrong with it.*

![The Eight Steps In Order](../images/data-preprocessing/1785442846158-556362695.png)

*The second half of the checklist: shaping the data into something a model can consume.*

---

### 2.2 Why This Order Matters

Cleaning and encoding come before scaling for a very concrete reason. A scaler works by computing something like a min a max a mean or a standard deviation on a column of numbers. Hand it a column that still contains text categories and it either throws an error or worse silently does something meaningless. So the column has to already be numeric meaning missing values filled and categories encoded before a scaler ever touches it. Outliers matter for the exact same reason you already met in the data normalization lesson: a single extreme value can crush every normal value in a column into a tiny sliver near zero so outliers get capped or removed before scaling never after.

![Why This Order Matters](../images/data-preprocessing/1785442847060-465062709.png)

*Scale a column before it is clean and encoded and the scaler either crashes or lies to you.*

Now for the split. The reason it has to happen before you fit any statistic even though it is listed last on the checklist above comes straight from the data leakage concept you already met in both the missing value imputation lesson and the data normalization lesson. Fitting a median a percentile cap or a mean and standard deviation on rows that include your test set means information about those supposedly unseen rows quietly leaks into a number your training process depends on. The model then looks better during evaluation than it will ever perform on genuinely new data. In real pipelines this usually means splitting the raw dataset early right after the inspection step and then running the missing value outlier encoding and scaling steps on the training and test partitions separately always fitting on train and only ever transforming the test side.

![Why This Order Matters](../images/data-preprocessing/1785442847062-419956753.png)

*Same dataset same scaler two different outcomes depending entirely on when you split.*

| Doing This Out of Order | What Goes Wrong |
|---|---|
| Scaling before encoding | The scaler tries to compute a mean or a min and max on text values and either errors out or produces numbers that mean nothing |
| Scaling before handling outliers | One extreme value dominates the min max mean or standard deviation crushing every normal value into a narrow sliver near zero or one |
| Fitting a scaler or imputer before splitting | Statistics from the test set leak into training so the model looks better during evaluation than it will ever perform in production |
| Engineering features after scaling | Newly created columns land on a completely different scale than everything else so anything you engineer that needs scaling has to exist before the scaling step runs |

> **Order is not a style preference here**
> 
> Every row in the table above is a real common bug not a theoretical edge case. The checklist order exists because each step depends on a guarantee the previous step provides: numeric columns exist before you scale them outliers are handled before they distort a statistic and the training partition never sees test rows before something gets fit on it. Skipping the order does not usually crash your code. It just quietly produces a worse or a dishonestly optimistic model.

---

## 3. Where Each Step Lives

None of the eight steps above are new to you and this lesson is not going to re-teach any of them in depth. What follows is a quick map back to the lesson that already covers each one properly so you know exactly where to look if a detail needs refreshing.

| Checklist Step | Covered In Depth In |
|---|---|
| 1. Load the raw data | Reading Data from the Pandas Fundamentals module |
| 2. Inspect it | Data Inspection |
| 3. Handle missing values | Handling Missing Values and Missing Value Imputation |
| 4. Handle outliers | Outlier Detection |
| 5. Encode categorical columns | Encoding Categories |
| 6. Engineer new features | Feature Creation and Feature Transformation |
| 7. Scale or standardize numeric columns | Data Normalization and Data Standardization |
| 8. Split into train and test | Dataset Splitting later in this module right after Feature Selection and Data Transformation |

![Where Each Step Lives](../images/data-preprocessing/1785442847062-319884098.png)

*Every step in the checklist already has its own dedicated lesson. This is just the map back to each one.*

If any single row in that table feels shaky this is the moment to go back and reread it because everything from here on assumes you can execute each of those steps comfortably on your own. What this lesson adds is the order they run in the packaging into one function and the leakage safe pattern for applying that function to both train and test.

> **You do not need every lesson memorized word for word**
> 
> Nobody keeps the exact formula for standardization or the exact default strategy of SimpleImputer in their head at all times. Knowing which lesson to reopen and knowing where that step belongs in the bigger sequence is the actual skill this module is building. The worked example later in this lesson shows every one of these steps used together that tends to make the whole checklist stick far better than the table above on its own.

---

## 4. From a One Off Script to a Reusable Function

Knowing the checklist is one thing. Applying it consistently every single time on every dataset that touches your model is a different problem entirely and it is where most of the real damage in production ML actually happens.

---

### 4.1 The Problem With Ad Hoc Preprocessing

Picture the common way this actually gets built the first time. You open a notebook load the data and write eight cells one per checklist step each one mutating the DataFrame a little more until it is model ready. It works. The model trains. Three weeks later a fresh batch of data arrives and needs the exact same treatment so you scroll up copy the eight cells into a new notebook and run them again maybe fixing a column name along the way. This is an ad hoc script and it is a completely normal way to first solve the problem.

![The Problem With Ad Hoc Preprocessing](../images/data-preprocessing/1785442847062-446605001.png)

*Copy pasted preprocessing feels fine right up until it silently stops matching itself.*

| Aspect | Ad Hoc Script | Reusable Function |
|---|---|---|
| How each step gets applied to new data | Retyped or copy pasted by hand hoping you remember every line | Called by name guaranteed to run every step in the same order |
| A fitted statistic like a median or an encoder category list | Easy to forget to reuse easy to accidentally refit on the wrong data | Stored once and passed back in explicitly on every later call |
| What happens when the raw schema shifts slightly | Breaks silently somewhere in the middle of a long notebook | Fails fast at one obvious point you can actually debug |
| How training and production preprocessing relate | Two separate pieces of code that quietly drift apart over time | The exact same function called in both places |

A table comparing them side by side makes the pattern obvious: every single row favors the function not because ad hoc scripts are badly written but because nothing about a script structurally prevents the two copies from drifting apart while a function makes drifting apart nearly impossible.

---

### 4.2 Training and Production Quietly Drifting Apart

Here is the specific real failure mode ad hoc scripts cause. The notebook that trained your model fills missing age with the training median caps income at the 99th percentile and one hot encodes three cities. Months later someone writes a separate script for the production service that also fills missing age but uses a slightly different median because it was computed on a different slice of data or forgets the income cap entirely or encodes the cities in a different column order. Nothing crashes. The service runs returns predictions and every one of those predictions is now quietly wrong because the data the model sees at prediction time was not prepared the same way as the data it learned from.

![Training and Production Quietly Drifting Apart](../images/data-preprocessing/1785442847063-45037408.png)

*Two codebases doing almost the same thing is worse than one codebase doing it consistently.*

> **Drift like this is one of the most common real ML bugs**
> 
> It almost never announces itself. There is no error message no failed test no red flag in a dashboard. The model simply performs worse in production than it did in evaluation and by the time anyone notices the two preprocessing paths have usually drifted further apart. The fix is not more discipline or more careful copy pasting. The fix is making it structurally impossible to have two versions in the first place that is exactly what wrapping the checklist into a single function buys you.

---

### 4.3 Wrapping the Checklist Into One Function

The fix is simpler than it sounds: write one function that takes a raw DataFrame in and returns a model ready DataFrame out with every checklist step happening inside it in the fixed order from section 2. Call that exact same function on your training data your test data and later on every new row that shows up in production. Same code same order every time by construction rather than by memory.

```python
def preprocess(df, fitted_stats=None):
    df = df.copy()
    # ... every checklist step happens in here, in order ...
    return df, fitted_stats
```

The second argument is the part that makes this leakage safe rather than just tidy. On the first call on your training data you pass nothing in and the function learns whatever statistics it needs a median here a cap there a mean and standard deviation for scaling and hands them back to you alongside the cleaned DataFrame. On every later call on test data or on a brand new production row you pass those exact same learned statistics back in and the function reuses them instead of learning anything fresh. That returned dictionary is in miniature exactly what a real fitted transformer object is: a set of numbers learned once from training data only and replayed identically everywhere else.

---

## 5. Looking Ahead: The Scikit-Learn Pipeline

The hand rolled fitted_stats dictionary from the previous section is a perfectly reasonable way to learn the pattern but real projects almost always reach for a more formal tool once things get serious: scikit-learn's **Pipeline** class. A Pipeline chains together the exact kind of steps you just built by hand imputers encoders scalers and gives the whole chain a single fit and a single transform formalizing the fit on train transform everywhere pattern you already know from SimpleImputer and StandardScaler in earlier lessons.

![Looking Ahead: The Scikit-Learn Pipeline](../images/data-preprocessing/1785442847063-931987118.png)

*A Pipeline is the formal production grade version of the fitted_stats dictionary from the last section.*

```python
import numpy as np
from sklearn.pipeline import Pipeline
from sklearn.impute import SimpleImputer
from sklearn.preprocessing import StandardScaler

X_train = np.array([[34.0, 52000], [np.nan, 61000], [29.0, 58000], [51.0, 47000]])
X_test = np.array([[np.nan, 55000], [42.0, 62000]])

pipeline = Pipeline([
    ('impute', SimpleImputer(strategy='median')),
    ('scale', StandardScaler()),
])

pipeline.fit(X_train)                        # learns statistics from train only
X_test_ready = pipeline.transform(X_test)     # reuses those exact statistics
print(pipeline.named_steps['impute'].statistics_)
# [3.4e+01 5.5e+04]   median age 34 and median income 55000
```

A Pipeline object can also be saved to disk as a single artifact sits neatly inside cross validation and hyperparameter search and handles a detail that a hand rolled function like the one in this lesson can get wrong keeping encoded columns consistent even when a category is missing from one split but present in another. That last point matters enough that the worked example ahead calls it out directly.

Real datasets usually mix numeric columns that need scaling with categorical columns that need encoding often in the same DataFrame. A companion tool called ColumnTransformer handles exactly that split routing each column to the right step inside a single Pipeline so age gets scaled while city gets encoded all inside one object with one fit and one transform. That combination Pipeline plus ColumnTransformer is close to the industry default for this entire checklist once a project moves past the exploration stage.

> **Not covered in depth here**
> 
> The full mechanics of Pipeline ColumnTransformer and how to mix them with custom transformers get their own proper treatment later in the Preparing Data for Scikit-Learn lesson in this same module. For now just recognize the shape: fit once on train transform everywhere exactly the pattern this whole lesson has been building toward by hand.

---

## 6. Worked Example: One Complete Preprocessing Function

Time to put the whole checklist together on one small deliberately messy dataset: eight customer signup records used to predict churn with missing ages one dramatic income outlier inconsistently cased city names and a raw date column that needs turning into something a model can use.

---

### 6.1 The Raw Messy Data

Here is the dataset exactly as it might arrive from a real signup database problems and all.

```python
import pandas as pd
import numpy as np

raw = pd.DataFrame({
    'age': [34, np.nan, 29, 51, np.nan, 42, 38, 60],
    'income': [52000, 61000, 58000, 47000, 640000, 55000, 62000, 49000],
    'city': [' New York', 'chicago ', 'Austin', 'new york',
             'Chicago', ' austin', 'New York', 'CHICAGO'],
    'signup_date': ['2024-01-15', '2023-11-02', '2024-03-20', '2022-08-09',
                     '2024-01-30', '2023-06-17', '2024-02-11', '2021-12-25'],
    'churned': [0, 1, 0, 1, 0, 0, 1, 0],
})
```

- Two rows have a missing age plain NaN values
- One row has an income of 640000 against a normal range of roughly 47000 to 62000 a clear outlier
- The city column mixes casing and stray whitespace: New York new york and NEW YORK are all the same city
- signup_date is stored as plain text not a real datetime so nothing about how long ago someone signed up is usable yet
- churned is the target column and should never get scaled or encoded like the rest

Running `raw.info()` and `raw.isna().sum()` on this DataFrame straight from the Data Inspection lesson would immediately surface the two missing ages and confirm every other column has a value in every row. That is exactly the point of inspecting before touching anything: it tells you precisely which of the remaining checklist steps this particular dataset actually needs rather than guessing.

![The Raw Messy Data](../images/data-preprocessing/1785442847064-631767543.png)

*Four ordinary extremely common problems all sitting in one eight row dataset.*

| age | income | city | signup_date | churned |
|---|---|---|---|---|
| 34 | 52000 | New York | 2024-01-15 | 0 |
| NaN | 61000 | chicago | 2023-11-02 | 1 |
| 29 | 58000 | Austin | 2024-03-20 | 0 |
| 51 | 47000 | new york | 2022-08-09 | 1 |

---

### 6.2 Building the Function Step by Step

Notice that step 1 loading the data already happened above before this function is ever called since the function takes an already loaded DataFrame as its input. Step 8 splitting happens outside the function too and deliberately right before you call it so the function itself only ever sees rows it is allowed to learn from. Everything from step 2 through step 7 lives inside the function body each one labeled with a comment matching the checklist numbering from section 2.

```python
def preprocess(df, fitted_stats=None):
    df = df.copy()  # never mutate the raw input; step 1 already happened before this call

    # Step 2: inspect, a lightweight guard rail rather than a full exploration
    required = {'age', 'income', 'city', 'signup_date', 'churned'}
    assert required.issubset(df.columns), 'raw schema does not match what this function expects'

    if fitted_stats is None:
        fitted_stats = {}

    # Step 3: handle missing values, median age learned once and reused
    if 'age_median' not in fitted_stats:
        fitted_stats['age_median'] = df['age'].median()
    df['age'] = df['age'].fillna(fitted_stats['age_median'])

    # Step 4: handle outliers, cap income at an IQR fence fitted on train
    if 'income_cap' not in fitted_stats:
        q1, q3 = df['income'].quantile([0.25, 0.75])
        fitted_stats['income_cap'] = q3 + 1.5 * (q3 - q1)
    df['income'] = df['income'].clip(upper=fitted_stats['income_cap'])

    # Step 5: encode categorical columns with a category list fitted on train
    df['city'] = df['city'].str.strip().str.lower()
    if 'city_categories' not in fitted_stats:
        fitted_stats['city_categories'] = sorted(df['city'].unique())
    df['city'] = pd.Categorical(df['city'], categories=fitted_stats['city_categories'])
    df = pd.get_dummies(df, columns=['city'], dtype=int)

    # Step 6: engineer a new feature from the raw signup date
    df['signup_date'] = pd.to_datetime(df['signup_date'])
    reference_date = pd.Timestamp('2024-06-01')
    df['days_since_signup'] = (reference_date - df['signup_date']).dt.days
    df = df.drop(columns=['signup_date'])

    # Step 7: scale numeric columns using statistics fitted on train only
    numeric_cols = ['age', 'income', 'days_since_signup']
    for col in numeric_cols:
        if f'{col}_mean' not in fitted_stats:
            fitted_stats[f'{col}_mean'] = df[col].mean()
            fitted_stats[f'{col}_std'] = df[col].std()
        df[col] = (df[col] - fitted_stats[f'{col}_mean']) / fitted_stats[f'{col}_std']

    return df, fitted_stats
```

A few details worth pointing at directly. The `numeric_cols` list in step 7 deliberately leaves out the one hot encoded city columns since those already sit at 0 or 1 and scaling them further would not mean anything. Step 4 uses the IQR fence from the Outlier Detection lesson (third quartile plus 1.5 times the IQR) rather than a 99th percentile cap. On a training set of only six rows the 99th percentile lands almost on top of the 640000 outlier itself so it would cap nothing. Step 5 also stores the list of city categories learned from training. `pd.get_dummies` on its own only looks at whichever categories happen to be present in the DataFrame you hand it. If every "austin" row ended up in training and none in test the two DataFrames would get different dummy columns and a single production row would get just one. Turning the column into a `pd.Categorical` with the fitted category list first makes get_dummies produce the same columns every time and a city never seen in training simply gets 0 in every city column. scikit-learn's OneHotEncoder with handle_unknown="ignore" does the same job inside a Pipeline.

![Building the Function Step by Step](../images/data-preprocessing/1785442847064-50443562.png)

*Every line inside the function maps back to a specific numbered step from the checklist in section 2.*

---

### 6.3 Running It End to End

Now step 8 the split happens first before `preprocess` gets called at all. The training call learns every statistic fresh. The test call reuses those exact same statistics and learns nothing new. That is the entire leakage safe pattern from section 2.2 in three lines of code and the column check confirms both sides came out with identical columns.

```python
from sklearn.model_selection import train_test_split

# Step 8: split before any statistic gets fit, this is the leakage boundary
train_raw, test_raw = train_test_split(raw, test_size=0.25, random_state=0)

train_ready, stats = preprocess(train_raw)                 # fits on train, transforms train
test_ready, _ = preprocess(test_raw, fitted_stats=stats)    # reuses the exact same stats, fits nothing new

print(stats['income_cap'], stats['city_categories'])
# 74125.0 ['austin', 'chicago', 'new york']
print(train_ready.columns.equals(test_ready.columns))
# True
```

Notice that the second call throws away the second return value entirely with an underscore on purpose. The test call is never allowed to update `fitted_stats` it only ever reads from it. That single underscore is the whole leakage guarantee made visible in code.

| Column | Raw Value | What Happens To It |
|---|---|---|
| age | NaN | Filled with the training median then scaled using the training mean and standard deviation |
| income | 640000 | Capped at the IQR fence learned from training (74125 here) then scaled so this one outlier no longer dominates the column |
| city | ' New York' | Cleaned to new york then encoded into fixed columns city_austin city_chicago and city_new york learned from training |
| signup_date | '2021-12-25' | Converted into days_since_signup then scaled like any other numeric column the original date column gets dropped |

![Running It End to End](../images/data-preprocessing/1785442847065-399795984.png)

*What the raw messy input from section 6.1 looks like after passing through preprocess.*

---

### 6.4 What This Buys You At Prediction Time

This is the entire point of building a function instead of a script. Save `stats` once right after training and reuse it for the rest of the model's life on every batch of test data and on every single row that shows up in production without ever refitting anything.

```python
import pickle

with open('preprocess_stats.pkl', 'wb') as f:
    pickle.dump(stats, f)

# later, inside the production service
with open('preprocess_stats.pkl', 'rb') as f:
    stats = pickle.load(f)

new_customer = pd.DataFrame([{
    'age': np.nan, 'income': 71000, 'city': ' Chicago',
    'signup_date': '2024-05-20', 'churned': None,
}])
ready_row, _ = preprocess(new_customer, fitted_stats=stats)
print(ready_row.columns.tolist())
# ['age', 'income', 'churned', 'city_austin', 'city_chicago', 'city_new york', 'days_since_signup']
```

That new customer row gets the missing age filled with the same median learned from training months earlier the same income cap the same three city columns and the same scaling because it is running through the identical function with the identical stats. No separate production script to keep in sync no risk of a median that quietly drifted and no risk of a scaler that got refit on the wrong data by accident.

This is also exactly what a fitted scikit-learn Pipeline gives you for free once you move to it a single object that already bundles its own learned statistics and exposes the same `transform` call everywhere. The hand rolled `stats` dictionary in this lesson and a saved Pipeline object are solving the identical problem one written by hand to make the mechanics obvious the other written for you and battle tested.

> **Persist the stats not just the code**
> 
> The function definition alone is not enough to reproduce this behavior later. The fitted statistics inside `stats` are just as essential and need to travel with the model typically saved alongside it with pickle or joblib. A model file without its matching preprocessing stats is only half of what production actually needs. Only ever load pickle or joblib files you created yourself or fully trust because loading a pickle can run arbitrary code.

---

## 7. Wrap Up and What Is Next

- The real world preprocessing sequence is close to universal: load inspect missing values outliers encode engineer scale split
- Clean and encode before you scale since a scaler needs numeric columns with outliers already handled to work correctly
- Split before fitting any statistic a median a cap a mean and standard deviation or you leak test information into training
- Every individual step already has its own dedicated lesson this one is only about the order and the packaging
- Wrap the whole sequence into one function that returns both the cleaned data and the statistics it learned including the category list for encoding then reuse that same function and those same statistics everywhere: train test and production
- scikit-learn Pipeline formalizes exactly this pattern for real projects and gets its own proper treatment later in this module

From here the module keeps building on this exact foundation. Feature Selection and Data Transformation come next followed by Dataset Splitting that finally gives the formal treatment step 8 has been pointing toward this whole lesson. After that Statistical Analysis and Correlation Analysis dig into understanding a cleaned dataset more deeply and the module closes with Preparing Data for Scikit-Learn and Preparing Data for PyTorch or TensorFlow handing this exact model ready output to the frameworks that actually train on it.

> **The one habit worth keeping from this lesson**
> 
> Whenever you find yourself about to fit a statistic of any kind a mean a median a cap a set of categories pause and check that you already split the data first and that the fit only ever touches the training rows. Every other detail in this lesson can be looked up again later. That one habit is the difference between a model that works in production and one that only ever looked good in a notebook.

