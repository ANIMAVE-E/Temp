# Dataset Splitting

*AI Engineer › NumPy & Pandas for ML/AI Engineers › NumPy + Pandas for ML* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/dataset-splitting

By the end of the last lesson in this module you had two clean arrays sitting in memory: X your matrix of features and y your array of target values. That is exactly where this lesson picks up. You have done the hard work of getting your data into a shape a model can actually learn from. Now comes a step that looks almost too simple to deserve its own lesson splitting that data into a training portion and a testing portion and yet getting it wrong is one of the most common ways people fool themselves about how good their model really is.

![Dataset Splitting](../images/dataset-splitting/1785442707231-931832815.png)

*Right where the last lesson left off: X and y are ready and now they need to be split.*

---

## 1. Introduction

Splitting a dataset sounds like a formality something you do in one line of code and move past quickly. In one sense that is true scikit-learn really does let you do it in a single line most of the time. But the decisions hiding inside that one line how much to hold out whether to fix the randomness whether to preserve class balance and whether the data even allows a random split at all are decisions that can quietly make or break every result you report afterward.

This lesson walks through all of it. By the end you will know exactly how to split an ordinary tabular dataset the standard way how to keep that split reproducible how to protect a rare class from vanishing by accident and how to handle the one case where every habit above gets thrown out the window: time series data.

- why a model needs a genuinely separate test set and why testing it on its own training data barely tells you anything real
- train_test_split the standard scikit-learn tool for splitting ordinary tabular data
- test_size and how it controls how much data gets held back for testing
- random_state and why fixing it matters for reproducibility tying back to seeding in the Random Module lesson
- stratify and why it matters so much for imbalanced classification problems like fraud detection
- the crucial exception why time series data must never be split with a random shuffle and how to split it correctly instead

---

## 2. Why You Need a Genuinely Separate Test Set

Before touching any code it is worth being completely clear on why this step exists at all. It would be so much easier to just train a model on every row you have and then check how well it does on those same rows. Easier and almost completely useless.

---

### 2.1 Testing on Training Data Tells You Almost Nothing

A model that is complex enough and most modern ML models are can simply memorize its training data rather than actually learning the underlying pattern behind it. Give it enough capacity and enough time and it can essentially store a lookup table of every row it has already seen along with the correct answer for that row. Ask it about a row it has already memorized and of course it gets the answer right. That does not prove the model understood anything. It proves the model has a good memory.

![Testing on Training Data Tells You Almost Nothing](../images/dataset-splitting/1785442707231-320100444.png)

*Testing a model on its own training rows mostly measures how well it memorized not how well it learned.*

This is exactly the trap. A model evaluated only on the data it trained on can score close to perfect and still be worthless the moment it meets a single row it has never seen before. The score you get is not a lie exactly it is just answering the wrong question.

---

### 2.2 What a Genuine Held Out Test Set Buys You

The fix is to set aside a chunk of your data that the model never gets to see during training at all and only bring it out afterward purely to check performance. That held out chunk is your test set. Because the model genuinely has never encountered those rows before how it performs on them is a much more honest preview of how it will perform once it is out in the real world facing data it has never encountered either.

![What a Genuine Held Out Test Set Buys You](../images/dataset-splitting/1785442707232-406108719.png)

*A genuine test set is data the model never touches during training that is exactly what makes it a fair check.*

> **Memorizing is not the same as generalizing**
> 
> A model that memorizes its training data has learned nothing transferable. A model that generalizes has picked up on the real pattern behind the data that is the only kind of learning that is actually useful once you deploy it. A held out test set is how you tell the two apart.

---

## 3. train_test_split: The Standard Tool

For ordinary tabular data data where the order of the rows carries no special meaning scikit-learn gives you exactly one function you need for almost every split: train_test_split. It lives in sklearn.model_selection and it does the shuffling and dividing for you in a single call.

---

### 3.1 A Simple Random Split for Ordinary Tabular Data

At its simplest train_test_split takes your X and y arrays shuffles the rows randomly and hands back four pieces: X_train X_test y_train and y_test. The row that ends up third in X_train and the row that ends up third in y_train are still the correct match for each other the shuffle moves rows around but always keeps X and y aligned.

```python
import numpy as np
from sklearn.model_selection import train_test_split

X = np.random.rand(100, 4)
y = np.random.randint(0, 2, size=100)

X_train, X_test, y_train, y_test = train_test_split(X, y)

print(X_train.shape, X_test.shape)
# (75, 4) (25, 4)
```

![A Simple Random Split for Ordinary Tabular Data](../images/dataset-splitting/1785442707232-508114541.png)

*train_test_split shuffles your rows first then divides them into a train portion and a test portion.*

---

### 3.2 test_size: Controlling the Split Proportion

Called with no other arguments train_test_split holds back 25 percent of the rows for testing. You almost always want to set the proportion explicitly with test_size so anyone reading your code can see it. Pass it a fraction between 0 and 1 and that fraction of your rows gets held back for testing with the rest going to training.

```python
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.2
)
# 80 percent of rows go to training, 20 percent go to testing
```

There is no single correct value for test_size but 0.2 and 0.25 are by far the most common choices you will see in practice holding back a fifth or a quarter of the data. Smaller datasets sometimes need a larger test fraction just to get a test set big enough to trust while very large datasets can often get away with a smaller one since even a small fraction of a huge dataset is still plenty of rows.

| test_size Value | Rows Held Back for Testing | When People Reach for It |
|---|---|---|
| 0.2 | 20 percent | the most common default in practice |
| 0.25 | 25 percent | a bit more conservative common with smaller datasets |
| 0.3 | 30 percent | when you want extra confidence in the test score and can afford fewer training rows |

![test_size: Controlling the Split Proportion](../images/dataset-splitting/1785442707232-910582072.png)

*test_size is simply the fraction of rows that get held back for the test set.*

### 3.3 A Third Split: The Validation Set

A test set only stays honest if you look at it once at the very end. In real projects you try many things along the way: different models different features different settings. If you check every one of them against the test set you slowly start picking whatever happens to suit those particular test rows and the final score is no longer a fair preview.

The usual answer is a third portion called the validation set. You train on the training rows compare your options on the validation rows and only touch the test rows once you have made every decision. scikit-learn has no single call for a three way split so you simply call train_test_split twice.

```python
import numpy as np
from sklearn.model_selection import train_test_split

rng = np.random.default_rng(0)
X = rng.random((1000, 5))
y = (rng.random(1000) < 0.1).astype(int)

X_temp, X_test, y_temp, y_test = train_test_split(
    X, y, test_size=0.2, random_state=42, stratify=y
)
X_train, X_val, y_train, y_val = train_test_split(
    X_temp, y_temp, test_size=0.25, random_state=42, stratify=y_temp
)

print(len(X_train), len(X_val), len(X_test))
# 600 200 200
```

The second call uses test_size=0.25 because it works on the 800 rows left after the first split. A quarter of 800 is 200 so you end with a 60 20 20 split of the original 1000 rows.

> **Fit preprocessing on the training rows only**
> 
> Split first and preprocess after. A scaler or an imputer should learn its means and medians from X_train alone and then be applied to the validation and test rows. If you fit it on the full dataset before splitting a little information about the test rows leaks into training and your score comes out slightly better than it should be. The Preparing Data for Scikit-Learn lesson later in this module shows how a Pipeline handles this for you.

---

## 4. random_state: Reproducibility

Run train_test_split twice on the same data without setting anything else and you will get two different splits because the shuffle underneath is genuinely random. Most of the time that is exactly the kind of unpredictability you do not want.

---

### 4.1 Why the Same Split Every Time Matters

You have already seen this exact idea before back in the Random Module lesson when you set a seed so that np.random calls produced the same sequence of numbers every time the code ran. random_state does the same job here. Pass it a fixed integer commonly 42 but genuinely any integer works and train_test_split will produce the exact same train and test rows every single time you rerun the code.

```python
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.2, random_state=42
)
# rerun this line a hundred times, the split is identical every time
```

![Why the Same Split Every Time Matters](../images/dataset-splitting/1785442707233-698242408.png)

*random_state is a fixed seed the same idea as seeding NumPy random just applied to the split itself.*

---

### 4.2 Debugging and Fair Comparisons

A fixed random_state matters for two very practical reasons. First debugging. If a bug only shows up with a particular arrangement of rows you need that exact same arrangement to come back every time you rerun the code or the bug becomes nearly impossible to pin down. Second and more importantly fair comparison. If you are testing whether a new model architecture beats an old one both models need to train and test on the identical split. Otherwise a difference in score might just mean one model got an easier test set by chance not that it is actually better.

> **Fix the seed before you compare anything**
> 
> Whenever you are comparing two models two sets of features or two hyperparameter choices make absolutely sure random_state is the same fixed value across every run being compared. Otherwise you are not comparing models you are comparing which one got luckier with its test rows.

---

## 5. Stratified Splitting for Imbalanced Classes

A plain random split works well when your classes are roughly balanced. It can quietly fall apart the moment one class is rare.

---

### 5.1 The Problem: A Random Split Can Miss a Rare Class

Picture a fraud detection dataset where genuine fraud cases make up only about 2 percent of all rows. A plain random split has no awareness of the y labels at all it just shuffles rows blindly. Purely by chance it is entirely possible to end up with a test set that contains almost no fraud examples maybe just a handful out of thousands of rows or in an unlucky case close to none at all.

![The Problem: A Random Split Can Miss a Rare Class](../images/dataset-splitting/1785442707616-522470816.png)

*A blind random split can accidentally strip a rare class almost entirely out of the test set.*

When that happens any evaluation you run on that test set is close to meaningless. A model could correctly flag zero fraud cases and still post a deceptively high accuracy score simply because there was almost nothing to catch in the first place. You would walk away thinking your model works when really your test set just never gave it anything to prove itself against.

> **Imbalanced problems need extra care**
> 
> The rarer the class you care about the more a plain random split can accidentally sideline it. Fraud rare disease diagnosis and equipment failure prediction are classic examples where this bites people who skip stratification.

---

### 5.2 stratify=y: Preserving Class Proportions

The fix is a single extra argument. Pass stratify=y to train_test_split and it stops shuffling blindly. Instead it makes sure the train set and the test set each end up with roughly the same proportion of every class as the full original dataset. If fraud is 2 percent of the whole dataset stratify=y aims to keep it at roughly 2 percent in both the train set and the test set.

```python
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.2, random_state=42, stratify=y
)
# both X_train and X_test now preserve roughly the same 2 percent fraud rate as the full dataset
```

![stratify=y: Preserving Class Proportions](../images/dataset-splitting/1785442707617-246199850.png)

*stratify=y makes sure every class keeps its original proportion in both the train and test sets.*

| Split Method | Fraud Share in Train Set | Fraud Share in Test Set |
|---|---|---|
| Plain random split | around 2 percent but not guaranteed | could be far off 2 percent purely by chance |
| train_test_split with stratify=y | around 2 percent | around 2 percent matching the full dataset |

> **stratify only needs the labels**
> 
> You pass stratify=y not stratify=X. It only needs to know the class labels to balance train and test proportions by it does not look at the feature columns at all.

---

## 6. The Crucial Exception: Never Shuffle Time Series Data

Everything covered so far assumes the order of your rows carries no meaning that is true for most ordinary tabular data. Time series data breaks that assumption completely and if you carry the habits from the sections above into a time series problem without thinking you will quietly wreck your evaluation.

---

### 6.1 Restating Lookahead Bias Specifically for Splitting

The Lag Features lesson covered lookahead bias in depth and section 6.4 of that lesson made a specific promise: that this exact topic splitting time series data correctly would get the full treatment here. This is that promise delivered.

The short version since it was already taught in full earlier in this module: lookahead bias happens whenever a feature or a split accidentally lets information from the future leak backward into training. train_test_split default behavior shuffles rows randomly before dividing them and for time series data that shuffle is exactly the mistake. Once chronological order is scrambled rows from next month can land in your training set right next to or even before rows from last month that you are supposedly trying to predict.

![Restating Lookahead Bias Specifically for Splitting](../images/dataset-splitting/1785442707617-690662866.png)

*Shuffle a time series before splitting and rows from the future end up training the model that is supposed to predict them.*

> **The one habit that matters most in this whole lesson**
> 
> For time series data never let shuffle happen before a split. If a time series model performs suspiciously well during evaluation the very first thing to check is whether future rows leaked into training through exactly this mistake.

---

### 6.2 The Correct Approach: A Chronological Cutoff

The fix is to stop thinking about the split as a random draw at all. Instead pick a single point in time and cut the data there. Every row before that point goes to training. Every row after it goes to testing. Nothing gets shuffled nothing gets reordered the calendar itself decides which rows belong where.

![The Correct Approach: A Chronological Cutoff](../images/dataset-splitting/1785442707618-780531678.png)

*The only split time series data should ever get: a cutoff in time past for training future for testing.*

This mirrors exactly how the model will actually be used once it is deployed. In production a time series model only ever has the past to work with when it makes a prediction it never gets a peek at the future. A chronological split is the only kind of split that honestly recreates that same condition during evaluation.

---

### 6.3 Achieving It: shuffle=False or a Manual Index Split

There are two equally valid ways to get a proper chronological split in practice. The first stays inside train_test_split itself by passing shuffle=False. With shuffling turned off train_test_split simply cuts the array at the proportion given by test_size without touching row order at all that for already chronologically sorted data produces exactly the cutoff you want.

```python
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.2, shuffle=False
)
# with shuffle turned off, this is just a chronological cutoff at the 80 percent mark
```

![Achieving It: shuffle=False or a Manual Index Split](../images/dataset-splitting/1785442707618-642450312.png)

*shuffle=False is what turns train_test_split from a random shuffler into a plain chronological cutoff.*

The second way skips train_test_split entirely and just slices the array or DataFrame by index that is arguably even clearer about what is happening. Pick a cutoff index take everything before it for training and everything from it onward for testing.

```python
cutoff = int(len(df) * 0.8)

train = df.iloc[:cutoff]
test = df.iloc[cutoff:]
# the first 80 percent of rows, in original chronological order, become training
# the last 20 percent, still in order, become testing
```

> **Both approaches produce the identical result**
> 
> shuffle=False inside train_test_split and a manual index based slice do exactly the same job. Use whichever one reads more clearly in your own code. What actually matters is that neither one reorders a single row.

One more tool is worth knowing for later. When you start doing cross validation on time series data scikit-learn gives you TimeSeriesSplit in sklearn.model_selection. It produces several chronological train and test windows where every training window ends before its test window begins. It follows the same rule as the cutoff above. It just repeats that cutoff a few times so you get more than one honest score.

---

## 7. Worked Example: Normal Split Versus Time Series Split

Time to see the whole contrast side by side on two small examples so the difference is completely concrete rather than abstract.

---

### 7.1 An Ordinary Tabular Dataset Split With Stratification

Take a small customer churn dataset. Each row is one customer X holds features like monthly spend and account age and y holds a churned label that is either 0 or 1. Churn is rare here only around 10 percent of customers actually churn so this is a good candidate for stratify=y.

```python
import numpy as np
from sklearn.model_selection import train_test_split

# 200 customers, y is 1 for churned, 0 for stayed, churn is rare at about 10 percent
X = np.random.rand(200, 4)
y = np.array([1] * 20 + [0] * 180)

X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.2, random_state=42, stratify=y
)

print(y_train.sum(), 'churned customers in training set out of', len(y_train))
print(y_test.sum(), 'churned customers in test set out of', len(y_test))
# 16 churned customers in training set out of 160
# 4 churned customers in test set out of 40
```

Notice everything at play here at once. test_size holds back a fifth of the customers. random_state makes the exact split reproducible for anyone rerunning this code. stratify=y makes sure both the training set and the test set keep that same 10 percent churn rate rather than leaving it to chance. Here the numbers divide cleanly so you get exactly 16 of 160 and 4 of 40. And crucially shuffling is completely fine here because customer rows have no meaningful order to protect in the first place.

---

### 7.2 A Time Series Dataset Split With a Chronological Cutoff

Now take the daily sales series from the Lag Features lesson extended out to thirty days with lag_1 and lag_7 already engineered as features. This time the rows have a real order day after day after day and that order is exactly what needs protecting.

```python
import numpy as np
import pandas as pd

np.random.seed(0)
df = pd.DataFrame({
    'date': pd.date_range('2024-01-01', periods=30, freq='D'),
    'sales': np.random.randint(150, 300, size=30),
})
df['lag_1'] = df['sales'].shift(1)
df['lag_7'] = df['sales'].shift(7)
df = df.dropna(subset=['lag_1', 'lag_7']).reset_index(drop=True)

X = df[['lag_1', 'lag_7']].values
y = df['sales'].values

cutoff = int(len(df) * 0.8)
X_train, X_test = X[:cutoff], X[cutoff:]
y_train, y_test = y[:cutoff], y[cutoff:]

print(len(df), 'rows after dropping the first 7 days, cutoff at row', cutoff)
print('training on days', df['date'].iloc[0].date(), 'through', df['date'].iloc[cutoff - 1].date())
print('testing on days', df['date'].iloc[cutoff].date(), 'onward')
# 23 rows after dropping the first 7 days, cutoff at row 18
# training on days 2024-01-08 through 2024-01-25
# testing on days 2024-01-26 onward
```

The first seven days disappear because lag_7 has no value for them. That leaves 23 rows and 80 percent of 23 rounds down to row 18. So days 8 to 25 of January train the model and days 26 to 30 test it.

No stratify here class balance is not even a concept for a continuous sales figure. No shuffling and definitely no randomizing function anywhere near the split the cutoff is computed by hand from the row count and applied directly with plain index slicing. Training gets every early day testing gets every later day and not a single row crosses that boundary in the wrong direction.

![A Time Series Dataset Split With a Chronological Cutoff](../images/dataset-splitting/1785442707618-578679438.png)

*The same goal two completely different mechanics: random and stratified for tabular data chronological for time series.*

---

### 7.3 The Contrast in One Table

|  | Ordinary Tabular Split | Time Series Split |
|---|---|---|
| Row order | Meaningless safe to shuffle | Meaningful must stay intact |
| Tool | train_test_split with default shuffling | train_test_split with shuffle=False or a manual index slice |
| stratify | Use it whenever a class is rare or imbalanced | Not applicable there usually is no class to balance |
| Goal | A fair random sample of unseen rows | A genuine future nothing before the cutoff peeks ahead |

---

## 8. Summary and What Comes Next

Splitting a dataset looks like the easiest step in the whole pipeline and for ordinary tabular data it mostly is one function call with a couple of sensible arguments. The two things worth carrying forward are what test_size and random_state and stratify actually protect you from and the hard line that time series data draws around all of it.

- a genuine test set exists so you can honestly estimate how a model performs on data it has never seen since testing on training data mostly just measures memorization
- train_test_split is the standard tool for splitting ordinary tabular data with test_size controlling how much gets held back for testing
- a three way split into train validation and test sets lets you tune and compare models on the validation rows and keep the test rows untouched for one final honest score
- random_state fixes the randomness so the exact same split happens every rerun essential for debugging and for fair comparisons between models
- stratify=y preserves each class original proportion in both the train and test sets that matters enormously whenever a class is rare
- time series data must never be split with a random shuffle since that leaks future rows into training the same lookahead bias already covered in the Lag Features lesson
- the correct time series split is always a chronological cutoff achieved with shuffle=False or a manual index slice everything before the cutoff for training everything after for testing

> **Coming up next: Statistical Analysis**
> 
> With your data split into train and test sets the right way for whatever kind of data you are working with the next lesson turns to statistical analysis using the tools in this module to actually understand the numbers you have been preparing all along.

