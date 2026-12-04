# Join

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Data Manipulation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/join

## 1. Introduction

Picture two spreadsheets that both already use the same employee ID as their row labels. If they are lined up that way stapling them together is trivial: row one meets row one row two meets row two and you never had to look anything up by name. That is basically what `join()` does for you in pandas. It combines two DataFrames using their row index instead of asking you to name a column that makes it the natural choice whenever your data already has that kind of meaningful aligned index sitting there ready to use.

You already know `merge()` that is the general purpose tool for combining DataFrames on shared columns. `join()` is not a separate competing idea. It solves the exact same problem from a different starting point and by the end of this lesson you will see it is really just a shortcut for a very specific very common kind of merge.

![Introduction](../images/join/1785442268183-312661913.png)

*join lines rows up by index label not by a named column.*

Here is the contrast in miniature. Notice which one has to name a column and which one does not.

```python
import pandas as pd

orders = pd.DataFrame({"customer_id": ["C1", "C2"], "amount": [250, 90]})
customers = pd.DataFrame({"customer_id": ["C1", "C2"], "name": ["Ravi", "Meera"]})

# merge needs you to name the column to line up on
print(orders.merge(customers, on="customer_id"))
#   customer_id  amount   name
# 0          C1     250   Ravi
# 1          C2      90  Meera

# join uses the index each DataFrame has, so the ID moves into the index first
print(orders.set_index("customer_id").join(customers.set_index("customer_id")))
#              amount   name
# customer_id
# C1              250   Ravi
# C2               90  Meera
```

> **Same join types different backdrop**
> 
> left right outer and inner mean exactly the same thing here as they did with merge. What is genuinely different about join is not that vocabulary it is the default value pandas picks for you and where it expects the join key to live. Keep that framing in mind for the rest of this lesson.

---

## 2. Join by Index: The Default Behavior

Call `df1.join(df2)` with no extra arguments and pandas lines up rows by comparing the index of `df1` against the index of `df2`. Wherever an index value shows up on both sides the columns from both DataFrames land in the same row. There is no column name to pass because the index already is the thing being matched.

```python
import pandas as pd

orders = pd.DataFrame(
    {"amount": [250, 90, 430]},
    index=pd.Index(["C1", "C2", "C3"], name="customer_id"),
)
customers = pd.DataFrame(
    {"name": ["Ravi", "Meera", "Aditya"]},
    index=pd.Index(["C1", "C2", "C3"], name="customer_id"),
)

print(orders.join(customers))
#              amount    name
# customer_id
# C1              250    Ravi
# C2               90   Meera
# C3              430  Aditya
```

![Join by Index: The Default Behavior](../images/join/1785442268183-63053488.png)

*Every matching index label on both sides becomes one combined row.*

---

### 2.1 Setting a Meaningful Index First

join earns its keep specifically once one or both of your DataFrames already have a meaningful index usually because you called `set_index()` on a shared ID column earlier in your pipeline. If your data is still sitting on the default 0 1 2 integer index joining by index is not useful yet since those numbers do not mean anything across the two DataFrames.

```python
raw_orders = pd.DataFrame({
    "customer_id": ["C1", "C2", "C3"],
    "amount": [250, 90, 430],
})
raw_customers = pd.DataFrame({
    "customer_id": ["C1", "C2", "C3"],
    "name": ["Ravi", "Meera", "Aditya"],
})

orders = raw_orders.set_index("customer_id")
customers = raw_customers.set_index("customer_id")
# now both frames share a real, meaningful index, and join becomes useful
```

---

## 3. The how Parameter: Join Defaults to Left Not Inner

join accepts the same `how` values you already used with merge: left right outer and inner and they mean exactly the same thing here. What actually matters is the default pandas picks when you leave `how` out entirely because merge and join do not agree with each other.

| Method call | Default how |
|---|---|
| df1.merge(df2) | inner |
| df1.join(df2) | left |

> **The default that flips on you**
> 
> merge defaults to how equals inner. join defaults to how equals left. Write the same code with each and you can get a different number of rows back purely because of that one default. This is genuinely worth memorizing because it is the single easiest way to get quietly surprised by pandas.

![The how Parameter: Join Defaults to Left Not Inner](../images/join/1785442268184-784191434.png)

*join keeps unmatched left rows by default. merge drops them by default.*

```python
left = pd.DataFrame({"score": [10, 20, 30]}, index=["a", "b", "c"])
right = pd.DataFrame({"grade": ["A", "B"]}, index=["a", "b"])

print(left.join(right))
#    score grade
# a     10     A
# b     20     B
# c     30   NaN     <- row c survives, join defaults to how="left"

print(left.merge(right, left_index=True, right_index=True))
#    score grade
# a     10     A
# b     20     B
#                     <- row c is gone, merge defaults to how="inner"
```

---

### 3.1 Overriding how When You Need To

Nothing stops you from passing `how` explicitly to join same as you would with merge. If you only want rows whose index shows up on both sides ask for it directly.

```python
print(left.join(right, how="inner"))
#    score grade
# a     10     A
# b     20     B
```

---

## 4. Joining a Column Against Another DataFrame’s Index With on

Sometimes the calling DataFrame still has your ID sitting in a regular column not the index while the other DataFrame already has that same ID set as its index. The `on` parameter covers exactly that case: it tells join which column of the calling DataFrame to match against the index of the other one without you having to call `set_index()` first.

![Joining a Column Against Another DataFrame’s Index With on](../images/join/1785442268184-289850065.png)

*on points a column on the calling side at the index on the other side.*

```python
orders = pd.DataFrame({
    "order_id": [101, 102, 103],
    "customer_id": ["C1", "C2", "C1"],
    "amount": [250, 90, 430],
})
customers = pd.DataFrame(
    {"name": ["Ravi", "Meera"]},
    index=pd.Index(["C1", "C2"], name="customer_id"),
)

print(orders.join(customers, on="customer_id"))
#    order_id customer_id  amount   name
# 0       101          C1     250   Ravi
# 1       102          C2      90  Meera
# 2       103          C1     430   Ravi
```

> **on only looks one way**
> 
> on always means a column on the calling DataFrame matched against the index on the other DataFrame. It cannot point at a column on the other side too. If you need column to column matching where the column names differ on each side that is exactly what merge’s left_on and right_on were built for.

---

## 5. Under the Hood: join Is Built on merge

join is not a second independent engine living alongside merge. It is a thin convenience wrapper that pandas built specifically for the index based case and internally it hands the real work off to merge with a particular set of arguments already filled in for you.

![Under the Hood: join Is Built on merge](../images/join/1785442268185-564112672.png)

*join quietly calls merge for you with the index arguments already set.*

```python
# roughly what happens when you write this
orders.join(customers)

# is equivalent, under the hood, to this
orders.merge(customers, left_index=True, right_index=True, how="left")
```

That equivalence is the whole story. Anything join can do you could always write out by hand as a merge call with the right combination of `left_index` `right_index` `on` and `how`. join just saves you the typing for the pattern that comes up constantly: two frames aligned indexes done.

---

## 6. Overlapping Columns: lsuffix and rsuffix

If both DataFrames have a column with the same name that is not the join key pandas needs a way to keep them apart in the result. merge solves this with a single `suffixes` argument a tuple of two strings. Since pandas 3.1 join takes the exact same `suffixes` tuple. Older code uses two separate keyword arguments `lsuffix` and `rsuffix` one string each. Those still work but are deprecated and raise a warning so write new code with `suffixes`.

| Method | Suffix syntax |
|---|---|
| merge | suffixes=("_x", "_y") |
| join on pandas 3.1 and later | suffixes=("_x", "_y") |
| join in older code (deprecated) | lsuffix="_x", rsuffix="_y" |

![Overlapping Columns: lsuffix and rsuffix](../images/join/1785442268185-572153840.png)

*lsuffix and rsuffix rename only the colliding columns one string per side.*

```python
left = pd.DataFrame({"status": ["open", "closed"]}, index=["o1", "o2"])
right = pd.DataFrame({"status": ["shipped", "pending"]}, index=["o1", "o2"])

combined = left.join(right, suffixes=("_order", "_shipment"))
print(combined)
#    status_order status_shipment
# o1         open         shipped
# o2       closed         pending

# leave the suffixes out and pandas refuses to guess
# left.join(right)
# ValueError: columns overlap but no suffix specified
```

> **Old code still uses lsuffix and rsuffix**
> 
> You will see `lsuffix="_order"` and `rsuffix="_shipment"` in a lot of tutorials and older projects. On pandas 3.1 they still run but print a deprecation warning that says to use suffixes instead and a future version will remove them. The new form also matches merge so you only need to remember one spelling for both methods.

---

## 7. Joining Three or More DataFrames at Once

Pass a list of DataFrames to join instead of a single one and pandas lines all of them up against the calling DataFrame’s index in one call. merge cannot do this directly. merge only ever combines two objects at a time so combining three DataFrames with merge means chaining two separate merge calls.

![Joining Three or More DataFrames at Once](../images/join/1785442268560-853411418.png)

*A list of DataFrames one join call everything lined up on the shared index.*

```python
orders = pd.DataFrame({"amount": [250, 90, 430]}, index=pd.Index(["C1", "C2", "C3"], name="customer_id"))
customers = pd.DataFrame({"name": ["Ravi", "Meera", "Aditya"]}, index=pd.Index(["C1", "C2", "C3"], name="customer_id"))
regions = pd.DataFrame({"region": ["West", "South", "North"]}, index=pd.Index(["C1", "C2", "C3"], name="customer_id"))

all_together = orders.join([customers, regions])
print(all_together)
#              amount    name region
# customer_id
# C1              250    Ravi   West
# C2               90   Meera  South
# C3              430  Aditya  North
```

> **Suffixes stop working here**
> 
> Once you pass a list instead of a single DataFrame suffixes are no longer allowed. If any of the DataFrames in the list share a column name pandas raises a ValueError instead of guessing which suffix goes where. Rename the colliding columns yourself before joining a list of frames.

---

## 8. Worked Example: Shared ID Index Join vs Merge Side by Side

Let’s put the whole relationship in one place. You will build two small DataFrames give them a shared ID index join them then write the equivalent merge call and confirm you land on the exact same result.

```python
orders = pd.DataFrame({
    "customer_id": ["C1", "C2", "C3", "C4"],
    "amount": [250, 90, 430, 120],
}).set_index("customer_id")

customers = pd.DataFrame({
    "customer_id": ["C1", "C2", "C3"],
    "name": ["Ravi", "Meera", "Aditya"],
}).set_index("customer_id")
```

![Worked Example: Shared ID Index Join vs Merge Side by Side](../images/join/1785442268561-980546558.png)

*Both DataFrames now share customer_id as a real meaningful index.*

```python
joined = orders.join(customers)
print(joined)
#              amount    name
# customer_id
# C1              250    Ravi
# C2               90   Meera
# C3              430  Aditya
# C4              120     NaN     <- kept, because how="left" is the default
```

![Worked Example: Shared ID Index Join vs Merge Side by Side](../images/join/1785442268561-443467655.png)

*Write it as merge with left_index and right_index and you get the identical table back.*

```python
merged = orders.merge(customers, left_index=True, right_index=True, how="left")
print(merged)
#              amount    name
# customer_id
# C1              250    Ravi
# C2               90   Meera
# C3              430  Aditya
# C4              120     NaN
```

> **Same table two spellings**
> 
> joined and merged above are identical column for column row for row. That is not a coincidence it is the wrapper relationship from section 5 playing out with real data. join simply saved you from writing left_index=True right_index=True and how="left" by hand.

---

## 9. join vs merge: When to Reach for Which

Both tools end up in the same place so the real question is which one gets you there with less friction for the situation you are actually in.

![join vs merge: When to Reach for Which](../images/join/1785442268562-350647071.png)

*When the indexes are already aligned join is less typing for the same result.*

---

### 9.1 Reach for join When

- Both DataFrames already have a meaningful aligned index usually right after you called set_index on a shared ID column.
- You want the shortest possible call for the common case of lining rows up by that shared index.
- You are combining more than two DataFrames at once and they all share the same index since join accepts a list and merge does not.

---

### 9.2 Reach for merge When

- You are working with columns directly and have not set a meaningful index yet.
- The two DataFrames use differently named columns for the same key so you need left_on and right_on to bridge them.
- You want the indicator column to see which side each row came from. join has no indicator option. join does accept validate though so validate alone is not a reason to switch.
- You are combining exactly two DataFrames and the natural join key already lives in a column not the index.

![Reach for merge When](../images/join/1785442268562-367771085.png)

*The two methods side by side the same job two different entry points.*

| Aspect | join | merge |
|---|---|---|
| Default join key | the row index of both DataFrames | a column you name or the index if you ask for it |
| Default how | left | inner |
| Column against index | on points a column on the caller at the other side’s index | left_on and right_on can each point at any column on either side |
| Overlapping column names | suffixes tuple on pandas 3.1 and later (lsuffix and rsuffix in older code) | suffixes tuple |
| Multiple DataFrames at once | yes pass a list | no chain merge calls one at a time |
| indicator and validate | validate yes indicator no | both |
| What it is under the hood | a convenience wrapper | the actual merge engine |

---

## 10. Wrapping Up

join and merge solve the same problem: combining two DataFrames into one. The difference is where each one starts. merge starts from columns you name explicitly. join starts from whatever index each DataFrame already has that makes it the fast path once you have already set up a meaningful aligned index with set_index.

- join lines up rows by index by default not by a column that is the opposite starting point from merge.
- how defaults to left for join and inner for merge. Mixing that up is the single most common surprise people run into.
- on lets a column on the calling DataFrame match against the index of the other DataFrame but only in that direction.
- join is a thin convenience wrapper around merge so anything join can do an equivalent merge call can also do.
- join can combine more than two DataFrames in one call by passing a list. merge only ever combines two at a time.
- For overlapping column names use suffixes the same tuple merge uses. lsuffix and rsuffix are deprecated since pandas 3.1.

> **Where this goes next**
> 
> Combining DataFrames side by side is only half the picture. The next lessons cover stacking DataFrames on top of each other with concat then reshaping and summarizing what you have joined together with groupby and aggregation.

