# Removing Duplicates

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Pandas Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/removing-duplicates

Duplicate rows sneak into real datasets more often than you would expect. A pipeline retries after a timeout and writes the same batch twice. Two data sources get merged and they overlap. A logging system records one event twice. A user double clicks the submit button on a form. Whatever the cause you end up with rows that should not be there. Pandas gives you a small and clean toolkit for finding them and removing them.

In pandas a duplicate row is a row whose values match an earlier row in every column you compare. By default that means every column. The index is never part of the comparison so two rows with different index labels can still be duplicates.

![Removing Duplicates](../images/removing-duplicates/1785442120891-501136216.png)

*This is the single most common real world cause of duplicate rows.*

---

## 1. Why Duplicates Happen

- A data pipeline runs twice either from a retry after a failure or a scheduling mistake.
- Two overlapping data sources get merged and some rows exist in both.
- A logging system retries a failed write and ends up recording the same event twice.
- A form gets submitted twice by an accidental double click.

For an ML or AI engineer duplicates are more than untidy data. They inflate counts and averages. They make the model see some rows two or three times so it leans towards those examples. Worst of all a duplicated row can land in both the training set and the test set after a split. The model then gets tested on rows it has already seen and the score looks better than it really is. Removing duplicates before you split the data prevents this leak.

---

## 2. Detecting Duplicates

.duplicated() returns a boolean Series with one True or False value per row. It does not flag every copy by default. It flags only the extra copies and the keep parameter decides which copy counts as the original.

![Detecting Duplicates](../images/removing-duplicates/1785442120891-842711229.png)

*The default: the first copy is treated as the real one later copies are flagged.*

Here is a small orders table where order 102 was written three times.

```python
import pandas as pd

df = pd.DataFrame({
    "order_id": [101, 102, 102, 103, 102],
    "city": ["Pune", "Indore", "Indore", "Surat", "Indore"],
    "amount": [450, 1200, 1200, 300, 1200],
})

print(df.duplicated())
```

```text
0    False
1    False
2     True
3    False
4     True
dtype: bool
```

Row 1 is the first time order 102 appears so it is treated as the real one. Rows 2 and 4 are flagged as the extra copies. keep='first' is the default so you get this behaviour without passing anything.

---

### 2.1 The keep Parameter

![The keep Parameter](../images/removing-duplicates/1785442120891-201773213.png)

*Flip it around: treat the last copy as the real one.*

![The keep Parameter](../images/removing-duplicates/1785442120892-923740152.png)

*Useful when you want to inspect every copy of a duplicate not just the extras.*

| keep value | Behavior |
|---|---|
| first (default) | Marks the second and later occurrences as duplicates keeps the first |
| last | Marks the first and earlier occurrences as duplicates keeps the last |
| False | Marks every occurrence of a duplicated row including the first |

```python
import pandas as pd

df = pd.DataFrame({
    "order_id": [101, 102, 102, 103, 102],
    "city": ["Pune", "Indore", "Indore", "Surat", "Indore"],
    "amount": [450, 1200, 1200, 300, 1200],
})

print(df.duplicated(keep="last").tolist())
print(df.duplicated(keep=False).tolist())
print(df[df.duplicated(keep=False)])
```

```text
[False, True, True, False, False]
[False, True, True, False, True]
   order_id    city  amount
1       102  Indore    1200
2       102  Indore    1200
4       102  Indore    1200
```

With keep='last' the final copy (row 4) is the one that survives so rows 1 and 2 are flagged. With keep=False every copy is flagged. Putting that mask inside df[...] shows all copies side by side which is the easiest way to inspect them before you delete anything.

---

## 3. Removing Duplicates

.drop_duplicates() removes exactly the rows that .duplicated() would flag. It accepts the same keep and subset parameters. It returns a new DataFrame and leaves the original untouched so assign the result to a variable.

![Removing Duplicates](../images/removing-duplicates/1785442120892-561735906.png)

*The natural next step after duplicated: actually get rid of the extras.*

```python
import pandas as pd

df = pd.DataFrame({
    "order_id": [101, 102, 102, 103, 102],
    "city": ["Pune", "Indore", "Indore", "Surat", "Indore"],
    "amount": [450, 1200, 1200, 300, 1200],
})

clean = df.drop_duplicates()
print(clean)
print(len(df), len(clean))

clean = df.drop_duplicates(ignore_index=True)
print(clean.index.tolist())
```

```text
   order_id    city  amount
0       101    Pune     450
1       102  Indore    1200
3       103   Surat     300
5 3
[0, 1, 2]
```

Notice the index of the first result: 0 1 3. drop_duplicates keeps the original index labels so the removed rows leave gaps. If later code uses positions or you want a tidy 0 to n range pass ignore_index=True or call reset_index(drop=True) afterwards.

---

## 4. Matching on a Subset of Columns

By default both duplicated() and drop_duplicates() need every single column to match before they call two rows duplicates. In practice that is often too strict. The subset parameter lets you compare only the columns that decide whether two rows describe the same real world thing.

![Matching on a Subset of Columns](../images/removing-duplicates/1785442120892-512540087.png)

*A shared ID or email is often what actually makes two rows the same event not every column.*

```python
df.drop_duplicates(subset=["email"])
df.drop_duplicates(subset=["user_id", "event_type"])
```

![Matching on a Subset of Columns](../images/removing-duplicates/1785442120892-509810037.png)

*A full row match would miss this since the timestamps differ but the subset match catches it correctly.*

Here a payment event was logged twice two seconds apart. The timestamps differ so a full row match finds nothing. A subset match on user_id and event_type catches the repeat.

```python
import pandas as pd

events = pd.DataFrame({
    "user_id": [7, 7, 8, 7],
    "event_type": ["payment", "payment", "payment", "refund"],
    "logged_at": ["10:00:01", "10:00:03", "10:05:00", "11:00:00"],
})

print(events.duplicated().sum())
print(events.duplicated(subset=["user_id", "event_type"]).sum())
print(events.drop_duplicates(subset=["user_id", "event_type"]))
```

```text
0
1
   user_id event_type logged_at
0        7    payment  10:00:01
2        8    payment  10:05:00
3        7     refund  11:00:00
```

> **subset is what you use most in practice**
> 
> Exact full row matches are rare in real data. Almost every real deduplication task comes down to picking the columns that truly identify one record. Be careful though. In this example the user could genuinely make two payments in a day. Choose a subset that matches your business rule and not just whatever removes the most rows.

---

## 5. Near Duplicates Escape Exact Matching

Exact matching (even with a subset) only catches values that are identical in the columns you checked. Real data is messier than that. 'Acme Corp' and 'acme corp ' with a trailing space are the same company but they do not match exactly.

![Near Duplicates Escape Exact Matching](../images/removing-duplicates/1785442120892-58209188.png)

*Exact matching alone will miss this pair entirely.*

A common fix is to build a normalised key column and deduplicate on that key. The original text stays as it was for display.

```python
import pandas as pd

companies = pd.DataFrame({"company": ["Acme Corp", "acme corp ", "Zenith Labs"]})

print(companies.duplicated(subset=["company"]).sum())

companies["company_key"] = companies["company"].str.strip().str.lower()
print(companies.duplicated(subset=["company_key"]).sum())
print(companies.drop_duplicates(subset=["company_key"]))
```

```text
0
1
       company  company_key
0    Acme Corp    acme corp
2  Zenith Labs  zenith labs
```

> **A thorough dedup strategy needs string cleaning too**
> 
> Catching near duplicates usually means normalising text first: lowercasing and stripping whitespace before you check for duplicates. The String Operations lesson in Module 4 (Data Cleaning and Feature Engineering) covers these cleaning techniques in depth. Spelling variations such as 'Acme Corporation' need fuzzy matching which goes beyond drop_duplicates.

---

## 6. Counting Before Deciding

Before you drop anything find out how big the problem is. True counts as 1 and False as 0 so chaining .sum() onto duplicated() gives you the number of extra rows. value_counts() then tells you which records repeat and how often.

![Counting Before Deciding](../images/removing-duplicates/1785442120892-637124084.png)

*Know the scale of the problem before you act on it.*

```python
import pandas as pd

df = pd.DataFrame({
    "order_id": [101, 102, 102, 103, 102],
    "city": ["Pune", "Indore", "Indore", "Surat", "Indore"],
    "amount": [450, 1200, 1200, 300, 1200],
})

extra = df.duplicated().sum()
print(f"{extra} extra rows out of {len(df)} ({extra / len(df):.0%})")
print(df.value_counts().loc[lambda counts: counts > 1])
```

```text
2 extra rows out of 5 (40%)
order_id  city    amount
102       Indore  1200      3
Name: count, dtype: int64
```

If only a handful of rows repeat a simple drop is fine. If 40 percent of the table is duplicated something upstream is broken and you should fix the pipeline as well as clean the data.

---

## 7. Worked Example: Cleaning User Signups

Say you have a signups DataFrame where the same email address shows up more than once. Each copy has a slightly different signup_timestamp which usually comes from a retried signup flow. You want one row per email and you want the earliest signup.

```python
import pandas as pd

signups = pd.DataFrame({
    "email": ["riya@mail.in", "arjun@mail.in", "riya@mail.in", "kavya@mail.in", "arjun@mail.in"],
    "plan": ["free", "free", "pro", "free", "free"],
    "signup_timestamp": pd.to_datetime([
        "2026-03-02 10:15", "2026-03-01 09:00", "2026-03-01 18:40",
        "2026-03-03 12:00", "2026-03-01 09:02",
    ]),
})

print(signups.duplicated(subset=["email"]).sum())

naive = signups.drop_duplicates(subset=["email"], keep="first")
print(naive)

earliest = (
    signups.sort_values("signup_timestamp")
    .drop_duplicates(subset=["email"], keep="first")
    .reset_index(drop=True)
)
print(earliest)
```

```text
2
           email  plan    signup_timestamp
0   riya@mail.in  free 2026-03-02 10:15:00
1  arjun@mail.in  free 2026-03-01 09:00:00
3  kavya@mail.in  free 2026-03-03 12:00:00
           email  plan    signup_timestamp
0  arjun@mail.in  free 2026-03-01 09:00:00
1   riya@mail.in   pro 2026-03-01 18:40:00
2  kavya@mail.in  free 2026-03-03 12:00:00
```

![Worked Example: Cleaning User Signups](../images/removing-duplicates/1785442121236-602656867.png)

*keep=first keeps the earliest signup for each email that is usually the one you actually want.*

Look closely at the first result. keep='first' keeps the first row in the current row order and not the earliest timestamp. Riya's surviving row is from 2 March even though she signed up on 1 March. Sorting by signup_timestamp before deduplicating makes the choice explicit so keep='first' really does mean the earliest signup. Sort in descending order (or use keep='last' after an ascending sort) when you want the most recent signup per email instead.

---

## 8. Recap

- duplicated() flags rows and drop_duplicates() removes them. Both share the same keep and subset parameters.
- keep controls which copy survives: 'first' (the default) or 'last'. keep=False flags every copy so you can inspect them.
- drop_duplicates() returns a new DataFrame and keeps the old index labels. Use ignore_index=True for a clean 0 to n index.
- subset compares only the columns that decide uniqueness. That is what most real deduplication needs.
- Exact matching misses near duplicates caused by case or whitespace. Normalise a key column first.
- keep='first' follows row order. Sort by a timestamp first when you need the earliest or latest record.
- Count duplicates with duplicated().sum() before deciding how aggressively to deduplicate and remove them before a train test split.

