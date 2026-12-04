# Indexing (loc, iloc)

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Pandas Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/indexing-loc-iloc

## 1. Introduction

Think about how you find someone in your phone. If you know their name you type "Alice" into search and jump straight to her contact. That is selecting by **label**. But sometimes you just want "the fifth contact I added" regardless of what their name is. That is selecting by **position**. Pandas gives you one tool for each of these jobs and mixing them up is one of the most common sources of bugs and confusing warnings for people new to pandas.

You have already seen glimpses of `.loc` and `.iloc` in the Series and DataFrame lessons. This lesson is where you get the full picture: what each one actually does under the hood the slicing behavior that catches almost everyone off guard at least once how to select a mix of rows and columns with either tool how boolean masking plugs into `.loc` and a nasty little trap called chained assignment that silently throws your changes away.

![Introduction](../images/indexing-loc-iloc/1785442118102-964136867.png)

*Two tools two completely different ways of pointing at the same data.*

Every example below uses the same small DataFrame: five employees indexed by their name with columns for department salary and years of experience. Keeping one running example makes it much easier to see exactly what changes between `.loc` and `.iloc`.

```python
import pandas as pd

data = {
    "department": ["Engineering", "Marketing", "Engineering", "Sales", "Marketing"],
    "salary":     [95000, 68000, 105000, 72000, 71000],
    "years":      [3, 5, 8, 2, 4],
}
df = pd.DataFrame(data, index=["alice", "bob", "carol", "dave", "eve"])
print(df)
```

| index label | department | salary | years |
|---|---|---|---|
| alice | Engineering | 95000 | 3 |
| bob | Marketing | 68000 | 5 |
| carol | Engineering | 105000 | 8 |
| dave | Sales | 72000 | 2 |
| eve | Marketing | 71000 | 4 |

> **Two different worlds**
> 
> Notice the DataFrame has both meaningful row labels the employee names and an implicit position for every row 0 through 4. loc lives in the label world. iloc lives in the position world. They will often give you the exact same row but they get there in completely different ways and that difference matters a lot once you start slicing.

---

## 2. .loc: Selecting by Label

`.loc` selects rows and columns using their actual labels the names that show up in the index and in the column headers. It does not care what position something sits at. If you ask for `"carol"` you get whichever row is labeled carol no matter where it physically lives in the DataFrame.

---

### 2.1 Selecting a Single Row or Cell by Label

Pass a single label to get that whole row back as a Series with the column names becoming the new index.

```python
row = df.loc["alice"]
print(row)
# department    Engineering
# salary              95000
# years                   3
# Name: alice, dtype: object
```

To reach a single cell pass both the row label and the column label row first then column separated by a comma.

```python
salary = df.loc["carol", "salary"]
print(salary)   # 105000
```

> **Always row then column**
> 
> This order never flips: `df.loc[row_selector, column_selector]`. If you only give one value pandas assumes you meant the row selector and returns every column for that row.

---

### 2.2 Slicing With .loc Is Inclusive of the End Label

Here is the part that trips up almost everyone the first time. You can slice by label using the same colon syntax you already know from Python lists.

```python
subset = df.loc["alice":"carol"]
print(subset.index.tolist())
# ['alice', 'bob', 'carol']
```

In a normal Python list `my_list[0:2]` stops before index 2 it never touches it. But `df.loc["alice":"carol"]` gives you alice bob AND carol. The end label is included not excluded. This is genuinely different behavior from every other slicing you have used in Python so far and it is not a bug it is intentional pandas design because label slicing needs to feel natural for things like date ranges where you would expect "January 1 through January 31" to actually include January 31.

![Slicing With .loc Is Inclusive of the End Label](../images/indexing-loc-iloc/1785442118102-961090788.png)

*loc slicing from alice to carol keeps carol too. The end label is part of the result.*

> **Inclusive end and it is on purpose**
> 
> df.loc["alice":"carol"] includes carol. Compare that to a plain Python list where list[0:2] would stop before position 2. Label based slicing in pandas is deliberately inclusive on both ends because labels do not have a reliable "next one after this" the way integer positions do.

This inclusive behavior applies to columns too. `df.loc[:, "department":"salary"]` keeps every column from department through salary salary included.

```python
cols = df.loc[:, "department":"salary"]
print(cols.columns.tolist())
# ['department', 'salary']
```

---

### 2.3 Selecting a Mix of Specific Rows and Columns

Instead of a single label or a slice you can pass a plain list of labels. This is how you pick out an arbitrary non contiguous handful of rows.

```python
picked = df.loc[["alice", "carol", "eve"]]
print(picked.index.tolist())
# ['alice', 'carol', 'eve']
```

![Selecting a Mix of Specific Rows and Columns](../images/indexing-loc-iloc/1785442118103-952177280.png)

*A list of labels lets you cherry pick rows that are not next to each other in the DataFrame.*

The same trick works for columns and you can combine a row list with a column list to pull out exactly the rectangle of data you want.

```python
chunk = df.loc[["alice", "carol"], ["department", "years"]]
print(chunk)
#         department  years
# alice  Engineering      3
# carol  Engineering      8
```

---

### 2.4 Boolean Selection With .loc

You already met boolean masking back in the NumPy module: an array of True and False values one per element used to filter data. Pandas Series support that exact same trick and `.loc` is the natural place to plug a boolean mask in because a mask is really just another way of picking out rows not by name and not by position but by whether a condition holds.

```python
mask = df["salary"] > 70000
print(mask.tolist())
# [True, False, True, True, True]

high_earners = df.loc[mask]
print(high_earners.index.tolist())
# ['alice', 'carol', 'dave', 'eve']
```

You can also skip the intermediate variable and write the condition directly inside `.loc` and you can pair it with a column selector in the same call exactly like the row label plus column label pattern from earlier.

```python
departments_of_high_earners = df.loc[df["salary"] > 70000, "department"]
print(departments_of_high_earners)
# alice    Engineering
# carol    Engineering
# dave          Sales
# eve       Marketing
# Name: department, dtype: str
```

![Boolean Selection With .loc](../images/indexing-loc-iloc/1785442118103-823533635.png)

*A boolean mask is just another kind of selector that loc knows how to use.*

> **This connects straight back to NumPy**
> 
> Under the hood that True and False array works the same way boolean masks worked on plain NumPy arrays. Pandas just extends the idea so it lines up with row labels and lets loc use it as a first class selector.

---

## 3. .iloc: Selecting by Position

`.iloc` ignores labels completely. It only cares about pure integer position counting from 0 exactly like a plain Python list or a NumPy array. Row 0 is whatever the first row happens to be regardless of whether its label is "alice" "2024-01-01" or anything else.

---

### 3.1 Selecting a Single Row or Cell by Position

Pass a single integer to get that row back as a Series.

```python
row = df.iloc[0]
print(row.name)   # alice, the label of the row sitting at position 0
```

For a single cell give the row position and the column position in that order same comma pattern as loc.

```python
value = df.iloc[2, 1]
print(value)   # 105000, row position 2 is carol, column position 1 is salary
```

> **Position not label all the way through**
> 
> `df.iloc[2, 1]` has nothing to do with the label carol or the column name salary. It only means "third row second column" counting from zero. It just happens that the third row is carol in this particular DataFrame.

---

### 3.2 Slicing With .iloc Is Exclusive of the End Position

Now for the part that makes iloc feel familiar and predictable in exactly the way loc slicing did not. iloc slices work precisely like slicing a normal Python list or a NumPy array: the end position is excluded.

```python
subset = df.iloc[0:2]
print(subset.index.tolist())
# ['alice', 'bob']     position 2, carol, is NOT included
```

![Slicing With .iloc Is Exclusive of the End Position](../images/indexing-loc-iloc/1785442118512-819790118.png)

*iloc slicing from position 0 to 2 stops before position 2 standard Python slicing rules.*

> **Exclusive end same as any Python list**
> 
> df.iloc[0:2] gives you positions 0 and 1 only. Position 2 is the stopping point not part of the result. This is the ordinary slicing rule you already know from lists and NumPy arrays. iloc never surprises you here loc does.

Put the two side by side and the contrast becomes very easy to remember.

| Call | Rows returned | End included |
|---|---|---|
| df.loc["alice":"carol"] | alice bob carol | Yes |
| df.iloc[0:2] | alice bob | No |
| df.iloc[0:3] | alice bob carol | No position 3 would be dave |

---

### 3.3 Selecting a Mix of Specific Rows and Columns

Exactly like loc you can pass a list of positions instead of a single integer or a slice to grab a non contiguous set of rows.

```python
picked = df.iloc[[0, 2, 4]]
print(picked.index.tolist())
# ['alice', 'carol', 'eve']     same three rows as the loc list example earlier
```

![Selecting a Mix of Specific Rows and Columns](../images/indexing-loc-iloc/1785442118514-284012234.png)

*A list of positions works just like a list of labels does with loc just counted differently.*

And you can combine a row position list with a column position list to select a specific rectangle.

```python
chunk = df.iloc[[0, 2], [0, 2]]
print(chunk)
#         department  years
# alice  Engineering      3
# carol  Engineering      8
```

---

## 4. loc vs iloc: When to Use Which

---

### 4.1 The Simple Rule

Ask yourself one question: do you know the specific meaningful label you want or do you just want "the Nth one" regardless of what it is called?

- You know a specific date an ID or a name you care about like a stock price on "2024-03-15" or the row for customer "CUST-4471". Reach for loc.
- You want the first row the last five rows or "everything from row 10 onward" without caring what their labels happen to be. Reach for iloc.

![The Simple Rule](../images/indexing-loc-iloc/1785442118514-217222772.png)

*When in doubt ask whether the label itself matters to what you are doing.*

A useful habit: if your code has a literal string or a literal date sitting inside the brackets that is a strong sign you want loc. If your code has a plain integer that represents "how many rows in" rather than a real identifier that is a sign you want iloc.

---

### 4.2 Full Comparison

| Aspect | .loc | .iloc |
|---|---|---|
| Selects by | label / index name | integer position |
| Slice end | included | excluded standard Python rule |
| Accepts a boolean mask | yes | only a plain array or list; a boolean Series raises a ValueError so pass mask.to_numpy() |
| Order matters if labels change | no follows the label wherever it sits | yes follows raw position only |
| Typical use case | a known date ID or name | the Nth row a fixed size window |
| Example | df.loc["alice":"carol"] | df.iloc[0:2] |

```python
mask = df["salary"] > 70000
print(df.iloc[mask.to_numpy()].index.tolist())   # ['alice', 'carol', 'dave', 'eve']
# df.iloc[mask] raises ValueError: iLocation based boolean indexing cannot use an indexable as a mask
```

![Full Comparison](../images/indexing-loc-iloc/1785442118515-196659363.png)

*The two headline differences to keep in your head at all times.*

> **One more wrinkle worth knowing**
> 
> If your DataFrame index happens to be plain integers like the default 0 1 2 pandas gives you automatically loc and iloc can look confusingly similar. df.loc[0:2] would then still be inclusive and give you three rows while df.iloc[0:2] gives you two. Same looking numbers different rules because loc is still reading them as labels not positions.

---

## 5. The Chained Assignment Trap

---

### 5.1 Why Chained Assignment Never Works

Here is a pattern that looks completely reasonable and will eventually bite you: filtering a DataFrame with square brackets then immediately trying to assign into a column of the result.

```python
# The trap. Do not write assignments like this.
df[df["salary"] > 70000]["years"] = 0

# pandas 3 prints a warning like:
# ChainedAssignmentError: A value is being set on a copy of a DataFrame or Series
# through chained assignment.

print(df["years"].tolist())   # [3, 5, 8, 2, 4]   nothing changed
```

This is called **chained assignment** because you are chaining two separate bracket operations back to back: first `df[df["salary"] > 70000]` produces a new in between DataFrame and then `["years"] = 0` writes into that in between object. In older pandas versions nobody could say for sure whether that first step handed back a **view** sharing memory with the original or an independent **copy**. It depended on the internal layout of the data. That is why pandas 1 and 2 printed the famous `SettingWithCopyWarning`.

![Why Chained Indexing Is Ambiguous](../images/indexing-loc-iloc/1785442118515-702390279.png)

*The intermediate object from the first set of brackets is the ambiguous part. Pandas genuinely does not always know what it is.*

pandas 3 removed that guesswork with a rule called **Copy-on-Write**. Every object you get back from indexing now behaves as its own copy. Nothing you do to it can leak back into the original. So the chained assignment above never changes `df`. pandas detects the pattern and prints a `ChainedAssignmentError` warning to tell you the line did nothing. `SettingWithCopyWarning` no longer exists in pandas 3 but you will still see it all over Stack Overflow answers and older tutorials.

> **The warning is a symptom not the disease**
> 
> The ChainedAssignmentError warning does not mean your code crashed. It means your assignment was thrown away and the original DataFrame is unchanged. Never ignore it. In pandas 2 the same code sometimes worked and sometimes silently did nothing which made the bug even harder to find. pandas 3 makes it fail the same way every time.

Copy-on-Write also changes what happens when you save a filtered subset in a variable and edit it later. The subset is yours to change freely and the original stays exactly as it was. No warning appears because this is now well defined behaviour.

```python
high = df[df["salary"] > 70000]
high["years"] = 0

print(high["years"].tolist())   # [0, 0, 0, 0]
print(df["years"].tolist())     # [3, 5, 8, 2, 4]   the original is untouched
```

In pandas 2 code you often see `.copy()` added after a filter just to silence the old warning. In pandas 3 that extra copy is no longer needed for correctness. If you want the change to land in the original DataFrame you have to write into the original directly which is what the next section shows.

---

### 5.2 The Fix: One Single .loc Call

The fix is simple once you see it: never chain two separate bracket operations when you intend to change the original. Instead express the row condition and the column you want to touch inside one single `.loc` call on the original DataFrame.

```python
# The fix. One loc call does both the filtering and the assignment.
df.loc[df["salary"] > 70000, "years"] = 0

print(df)
#         department  salary  years
# alice  Engineering   95000      0
# bob      Marketing   68000      5
# carol  Engineering  105000      0
# dave         Sales   72000      0
# eve      Marketing   71000      0
```

Because everything happens inside one call on `df` itself there is no in between object at all. pandas knows exactly which rows and which column you mean and the assignment lands directly on the original. This works the same way in pandas 1 2 and 3 so it is the habit to build no matter which version a project uses.

![The Fix: One Single .loc Call](../images/indexing-loc-iloc/1785442118516-894123125.png)

*One loc call one clear target. No ambiguity no warning.*

> **The rule of thumb to keep for life**
> 
> Reading data back out with `df[df["salary"] > 70000]["years"]` is a bit sloppy but harmless. Assigning with that exact same pattern is a trap that silently does nothing. Whenever you are writing a value not just reading one use a single `df.loc[row_condition, column] = value` call.

---

## 6. Wrapping Up

loc and iloc solve the same underlying problem picking rows and columns out of a DataFrame from two different angles. loc speaks the language of labels: names dates IDs anything meaningful to you. iloc speaks the language of raw position: 0 1 2 exactly like a Python list. Once you have that split clear in your head the slicing behavior the list selection and the boolean masking all fall into place as natural consequences of which world each tool lives in.

![Wrapping Up](../images/indexing-loc-iloc/1785442118516-764983366.png)

*Whether you are using loc or iloc mixing a row selector with a column selector is how you carve out exactly the piece of data you need.*

- loc selects by label. Slices are inclusive of the end label a genuine exception to normal Python slicing rules.
- iloc selects by pure integer position. Slices are exclusive of the end position the same rule every Python list already follows.
- Both accept a single value a slice or a list for rows and for columns and you can mix row and column selectors in one call.
- loc also accepts a boolean mask directly the same idea as boolean masking on NumPy arrays letting you filter rows by a condition.
- Never chain two separate bracket operations when assigning a value. In pandas 3 chained assignment never changes the original and only prints a ChainedAssignmentError warning. Use one single loc call `df.loc[condition, column] = value` instead.

> **Where this goes next**
> 
> Selecting the right slice of data is step one. The next lesson on filtering goes much deeper into boolean conditions combining them with & | and ~ and helpers like isin and between. After that come sorting and selecting columns all of which lean on the same loc and iloc habits you just built here.

