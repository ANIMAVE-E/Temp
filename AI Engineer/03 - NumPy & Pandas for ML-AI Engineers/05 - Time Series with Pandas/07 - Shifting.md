# Shifting

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Time Series with Pandas* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/shifting

Picture a spreadsheet of daily stock prices sitting in front of you. Someone asks what changed from yesterday to today. Your first instinct is to look at today's row and yesterday's row at the same time and do the subtraction. That instinct lining up 'today's value' next to 'yesterday's value' in the same row is exactly what pandas `.shift()` exists to automate. It takes a column and slides its values forward or backward relative to where they started without touching the row labels sitting next to them. Once the mechanic clicks a huge chunk of time series work day over day change week over week growth predicting tomorrow from today starts to feel almost mechanical.

![Shifting](../images/shifting/1785442561055-562475478.png)

*The sign of the periods argument decides which direction values travel.*

---

## 1. Introduction

Here is the plain English version of what shift does. It takes every value in a column and slides it up or down by however many rows you tell it to while the index stays exactly where it is. Nothing about the row labels changes. Only the values move. That one sentence explains almost everything you will do with shift for the rest of this lesson.

You will run into this constantly in time series work. Any time someone mentions 'yesterday's value' 'last week's total' or a model that 'looks back one step' there is a good chance shift is doing the heavy lifting behind the scenes. It is a small method but it is one of the most quietly load bearing tools in the entire pandas time series toolkit.

- the exact mechanic of shift(1) and shift(-1): moving values down or up by one row
- how to compute period over period change and percent change using a shifted column
- why a shifted column is the seed of a genuinely predictive feature a preview of the dedicated Lag Features lesson coming up next
- the freq parameter that shifts the date index itself instead of just repositioning values within the existing rows
- the NaN values shift always leaves behind and why you need to handle them on purpose rather than ignore them

---

## 2. The Core Mechanic of shift

Strip away everything else and shift does one thing: it moves the values in a column a fixed number of rows in one direction either down toward later rows or up toward earlier rows. That fixed number of rows is called periods and it defaults to 1. Everything else in this lesson is really just this one idea applied to different problems.

```python
import pandas as pd

df = pd.DataFrame({'value': [10, 20, 30, 40]})
df['shifted'] = df['value'].shift(1)
print(df)
#    value  shifted
# 0     10      NaN
# 1     20     10.0
# 2     30     20.0
# 3     40     30.0
```

---

### 2.1 Moving Values Down with shift(1)

Call shift(1) and every value moves down one row. Whatever used to be in row 2 now shows up in row 3. Whatever used to be in row 1 now shows up in row 2. And row 1 itself? There is no row before it to pull a value from so pandas has nothing to put there except NaN. That first NaN is not a bug it is pandas being honest that no earlier value exists.

```python
df = pd.DataFrame({'value': [10, 20, 30]})
df['prev'] = df['value'].shift(1)
print(df)
#    value  prev
# 0     10   NaN
# 1     20  10.0
# 2     30  20.0
```

![Moving Values Down with shift1](../images/shifting/1785442561056-848463497.png)

*shift(1): each row now holds what the previous row used to hold and row 1 has nothing to inherit.*

> **Read it as "the previous row's value"**
> 
> Whenever you see .shift(1) read it in your head as 'give me what the row above used to have'. That mental translation makes almost every use of shift in this lesson easier to follow.

---

### 2.2 Moving Values Up with shift(-1)

shift(-1) is the mirror image. Instead of pulling from the row above it pulls from the row below. Every value moves up one row so each row now shows what the next row used to hold. The very last row has no row after it to pull from so it becomes NaN instead.

```python
df = pd.DataFrame({'value': [10, 20, 30]})
df['next'] = df['value'].shift(-1)
print(df)
#    value  next
# 0     10  20.0
# 1     20  30.0
# 2     30   NaN
```

![Moving Values Up with shift-1](../images/shifting/1785442561287-168622433.png)

*shift(-1): each row now holds what the next row used to hold and the last row has nothing to inherit.*

---

### 2.3 The Index Never Moves

This is the detail people miss the first time they use shift. The index the row labels themselves do not move at all. Row 0 is still called row 0 after you shift. Only the values sitting inside that row change. If your DataFrame is indexed by date the dates stay exactly where they are it is only the numbers next to them that slide.

![The Index Never Moves](../images/shifting/1785442561288-93113410.png)

*Default shift repositions values within the existing rows. The row labels themselves are untouched.*

> **Why this matters**
> 
> Because the index does not move a shifted column always lines up perfectly with the original column row for row. That alignment is exactly what makes subtracting one from the other that is the next section so straightforward.

---

## 3. Computing Period over Period Change

The single most common thing people actually use shift for is computing how much something changed from one period to the next. Because a shifted column lines up row for row with the original subtracting the two gives you the change directly no manual looping no matching dates by hand.

---

### 3.1 Subtracting a Shifted Column

If df['price'] holds today's price in every row then df['price'].shift(1) holds yesterday's price in every row already lined up correctly. Subtract one from the other and you get the day over day change in a single line.

```python
df = pd.DataFrame({'price': [100, 105, 103]})
df['change'] = df['price'] - df['price'].shift(1)
print(df)
#    price  change
# 0    100     NaN
# 1    105     5.0
# 2    103    -2.0
```

![Subtracting a Shifted Column](../images/shifting/1785442561289-110132471.png)

*The original column minus its own shift(1) gives the day over day change row by row.*

---

### 3.2 pct_change as the Built In Shortcut

Change in absolute terms is useful but percent change is usually what people actually want to compare across different price levels. You can compute it by hand with the same shift trick: subtract the shifted value then divide by the shifted value. Or you can skip the manual formula entirely and call pct_change() that does exactly this division for you in one call.

```python
df['pct_manual'] = (df['price'] - df['price'].shift(1)) / df['price'].shift(1)
df['pct_change'] = df['price'].pct_change()
print(df[['price', 'pct_manual', 'pct_change']])
#    price  pct_manual  pct_change
# 0    100         NaN         NaN
# 1    105    0.050000    0.050000
# 2    103   -0.019048   -0.019048
```

![pct_change as the Built In Shortcut](../images/shifting/1785442561289-615042280.png)

*pct_change() is not a different idea it is the same shift based division wrapped in one convenient call.*

| Approach | Code | What It Computes |
|---|---|---|
| Manual formula | (df['price'] - df['price'].shift(1)) / df['price'].shift(1) | Percent change built by hand out of shift and subtraction |
| Built in shortcut | df['price'].pct_change() | The identical percent change in a single call |

---

## 4. A Shifted Column as a Predictive Feature

Change and percent change are both about describing the past. But shift has a second arguably even more important job: producing an input feature for a model. A model that is trying to predict tomorrow's price often benefits enormously from literally being shown yesterday's actual price as one of its inputs. That is exactly what shift(1) hands you. The first row has no previous price so it is dropped before the feature and target are split. Most models refuse NaN inputs.

```python
df['price_prev'] = df['price'].shift(1)

model_data = df[['price_prev', 'price']].dropna()
features = model_data[['price_prev']]
target = model_data['price']
print(features.shape, target.shape)
# (2, 1) (2,)
```

![A Shifted Column as a Predictive Feature](../images/shifting/1785442561290-621982469.png)

*A shifted column handed to a model as an input is the seed of what a lag feature actually is.*

> **This is a preview not the full picture**
> 
> Turning shifted columns into a systematic set of model inputs deciding how many periods back to go that columns are worth lagging how to name them is its own dedicated topic. The Lag Features lesson coming up next in this course builds directly on the mechanic you just learned here so keep this example in mind. For now the only thing to take away is that a lag feature is fundamentally just a shifted column.

---

## 5. Row Based Shift vs Time Based Shift with freq

Everything so far has been what you could call row based shifting: values move to a different row position and the index just comes along unchanged. But shift() has another mode entirely triggered by the freq parameter and it is important not to confuse the two.

---

### 5.1 The Default: Shifting by Row Position

Without freq shift(1) counts rows. It does not care what the index actually contains dates integers strings it just moves values down by one physical row. This is the behavior you have seen in every example so far.

```python
df = pd.DataFrame(
    {'price': [100, 105, 103]},
    index=pd.to_datetime(['2024-01-01', '2024-01-02', '2024-01-03'])
)
print(df['price'].shift(1))
# 2024-01-01      NaN
# 2024-01-02    100.0
# 2024-01-03    105.0
# dates are unchanged, only the values moved
```

---

### 5.2 Shifting by Real Time with freq

Pass freq='1D' and the operation changes completely. Instead of repositioning values within the existing rows shift now moves the date index itself forward by a real calendar amount. Every timestamp in the index gets pushed forward by one day and the values stay matched to their original row. Nothing gets left behind as NaN because nothing is being pulled from a row that does not exist the dates themselves are simply relabeled.

```python
shifted_index = df['price'].shift(1, freq='1D')
print(shifted_index)
# 2024-01-02    100
# 2024-01-03    105
# 2024-01-04    103
# same values, but every date moved forward by one day
```

![Shifting by Real Time with freq](../images/shifting/1785442561291-990805268.png)

*Two genuinely different operations that both happen to be called shift. Do not mix them up.*

> **freq needs a real DatetimeIndex**
> 
> This only works if your DataFrame or Series is actually indexed by dates or time deltas. Try freq on a plain integer index and pandas has no calendar to shift along. It raises NotImplementedError: This method is only implemented for DatetimeIndex PeriodIndex and TimedeltaIndex.

---

### 5.3 Why freq Matters When Dates Are Missing

The two modes give the same answer only when your dates have no gaps. Real data often skips a day. A shop may close on a holiday or a sensor may drop a reading. A row based shift(1) then quietly hands you the last recorded row and calls it yesterday. A freq based shift moves every date forward by a real day so after you line it back up with reindex each row gets exactly the previous calendar day or NaN when that day is missing.

```python
sales = pd.Series(
    [200, 220, 260, 240],
    index=pd.to_datetime(['2024-01-01', '2024-01-02', '2024-01-04', '2024-01-05']),
)

compare = pd.DataFrame({
    'sales': sales,
    'row_prev': sales.shift(1),
    'yesterday': sales.shift(1, freq='1D').reindex(sales.index),
})
print(compare)
#             sales  row_prev  yesterday
# 2024-01-01    200       NaN        NaN
# 2024-01-02    220     200.0      200.0
# 2024-01-04    260     220.0        NaN
# 2024-01-05    240     260.0      260.0
```

Look at January 4th. row_prev says yesterday's sales were 220 but that number is really from January 2nd. yesterday correctly shows NaN because nothing was recorded on January 3rd. If your model or report means the previous calendar day this freq plus reindex pattern is the safe one.

---

### 5.4 Side by Side Comparison

| Aspect | Row Based shift (default) | Time Based shift (freq) |
|---|---|---|
| What actually moves | The values slide to a different row | The index labels move forward or backward in time |
| Needs a real date index | No works on any index | Yes needs a proper DatetimeIndex |
| Leaves NaN behind | Yes at the start or end depending on direction | No values stay matched to their original row |
| Typical use | Lag features period over period change | Matching each row to the true previous day or week when some dates are missing |

---

## 6. The NaN Gotcha at the Boundaries

Every row based shift you do is going to leave at least one NaN behind and it is worth being deliberate about what happens next instead of letting it slide through unnoticed.

---

### 6.1 Why the NaN Shows Up

shift(1) pulls each value from the row before it. The first row has no row before it so there is nothing to pull and pandas fills that gap with NaN. shift(-1) has the exact same problem at the opposite end: the last row has no row after it so it becomes NaN instead. This is not something you can configure away it is a direct unavoidable consequence of shifting values past the edge of your data.

![Why the NaN Shows Up](../images/shifting/1785442561291-778914171.png)

*A shift always produces a NaN at one boundary. What you do about it is a decision you have to make.*

---

### 6.2 Handling It Deliberately

Leaving that NaN sitting in your data unaddressed is asking for trouble later especially once you start feeding shifted columns into calculations or into a model. This connects directly back to the Handling Missing Values lesson: the same two tools apply here dropna and fillna you just now have a very specific very predictable reason for why the NaN exists.

```python
df = pd.DataFrame({'price': [100, 105, 103]})
df['prev'] = df['price'].shift(1)

df_clean = df.dropna(subset=['prev'])
print(len(df_clean))
# 2

df['prev_filled'] = df['price'].shift(1, fill_value=df['price'].iloc[0])
print(df)
#    price   prev  prev_filled
# 0    100    NaN          100
# 1    105  100.0          100
# 2    103  105.0          105
```

Option one drops the row that has no valid previous value. Option two uses the fill_value argument of shift to fill the gap at the moment it is created. Think about what the filler means. Filling a previous price with 0 would make day one look like a jump from 0 to 100 which is a huge fake change. Filling it with the first real price says no change on day one which is far more honest.

> **Watch for NaN chaining downstream**
> 
> If you compute df['change'] using a shifted column that already has a NaN in it that NaN carries straight through into change as well. Decide on a handling strategy before you build more calculations on top of the shifted column not after.

---

## 7. Worked Example: A Stock Price Dataset

Let's put shift(1) and pct_change() to work together on one continuous example: a small stock price dataset computing the previous day's price the day over day change and the day over day percent change all in the same DataFrame.

---

### 7.1 Setting Up the Data

```python
import pandas as pd

df = pd.DataFrame({
    'date': pd.to_datetime([
        '2024-01-01', '2024-01-02', '2024-01-03',
        '2024-01-04', '2024-01-05', '2024-01-06',
    ]),
    'price': [100, 105, 103, 108, 110, 107],
})
df = df.set_index('date')
print(df)
```

---

### 7.2 Previous Day Price

A single call to shift(1) gives every row the price from the day before it with the very first day landing on NaN since there is no day before it in this dataset.

```python
df['prev_price'] = df['price'].shift(1)
print(df[['price', 'prev_price']])
#             price  prev_price
# date
# 2024-01-01    100         NaN
# 2024-01-02    105       100.0
# 2024-01-03    103       105.0
# 2024-01-04    108       103.0
# 2024-01-05    110       108.0
# 2024-01-06    107       110.0
```

![Previous Day Price](../images/shifting/1785442561292-943195915.png)

*Day 2's previous price is day 1's price. Day 3's previous price is day 2's price. That is the whole mechanic.*

---

### 7.3 Day over Day Change

With prev_price sitting right there the change column is just a subtraction.

```python
df['change'] = df['price'] - df['prev_price']
print(df[['price', 'prev_price', 'change']])
#             price  prev_price  change
# date
# 2024-01-01    100         NaN     NaN
# 2024-01-02    105       100.0     5.0
# 2024-01-03    103       105.0    -2.0
# 2024-01-04    108       103.0     5.0
# 2024-01-05    110       108.0     2.0
# 2024-01-06    107       110.0    -3.0
```

---

### 7.4 Day over Day Percent Change

And for the percent version pct_change() does the same underlying shift and subtraction just packaged as one convenient call.

```python
df['pct_change'] = df['price'].pct_change()
print(df[['price', 'change', 'pct_change']])
#             price  change  pct_change
# date
# 2024-01-01    100     NaN         NaN
# 2024-01-02    105     5.0    0.050000
# 2024-01-03    103    -2.0   -0.019048
# 2024-01-04    108     5.0    0.048544
# 2024-01-05    110     2.0    0.018519
# 2024-01-06    107    -3.0   -0.027273
```

![Day over Day Percent Change](../images/shifting/1785442561292-740733212.png)

*One shifted column two derived columns: an absolute change and a percent change computed the same continuous way.*

| date | price | prev_price | change | pct_change |
|---|---|---|---|---|
| 2024-01-01 | 100 | NaN | NaN | NaN |
| 2024-01-02 | 105 | 100 | 5 | 0.0500 |
| 2024-01-03 | 103 | 105 | -2 | -0.0190 |
| 2024-01-04 | 108 | 103 | 5 | 0.0485 |
| 2024-01-05 | 110 | 108 | 2 | 0.0185 |
| 2024-01-06 | 107 | 110 | -3 | -0.0273 |

---

## 8. Summary and What Comes Next

shift() is a small method carrying a lot of weight. Once you can see it clearly a lot of pandas time series code stops looking like magic and starts looking like a handful of the same trick applied in different places.

- shift(1) moves values down one row the first row becomes NaN
- shift(-1) moves values up one row the last row becomes NaN
- the index itself never moves under the default row based shift only the values do
- subtracting a shifted column from the original gives period over period change and pct_change() gives the percent version in one call
- a shifted column handed to a model as an input is the seed of a lag feature
- freq='1D' is a genuinely different operation. It moves the date index itself rather than repositioning values and with reindex it gives the true previous calendar day even when dates are missing
- the NaN a shift leaves behind needs a deliberate answer dropna or fillna not silence

> **Coming up next: Lag Features**
> 
> This lesson deliberately stayed focused on the mechanic of shift itself. The next topic in this module Lag Features takes the idea from section 4 and turns it into a full feature engineering habit: choosing how many periods back to look building several lag columns at once and thinking about what a model can and cannot fairly see. Everything you just practiced here is the foundation that lesson builds on.

