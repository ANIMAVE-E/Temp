# Explode

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Data Manipulation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/explode

Some columns in a DataFrame do not hold a single value per cell they hold a whole list. You will run into this constantly once you start pulling data from JSON APIs or after you group rows and aggregate them into a list with something like groupby().agg(list). A tags column might hold ['electronics' 'sale' 'featured'] for one single order all packed into one cell. That is exactly the shape df.explode() is built to fix.

- Reading JSON where one field is naturally an array like a list of tags categories or item ids attached to a single record.
- Running groupby().agg(list) to collapse many rows into one that leaves you with a column full of lists you now want to unpack again.
- Pulling data from an API response where a single record nests multiple values like a customer with a list of email addresses or a product with a list of SKUs.

![Explode](../images/explode/1785442271692-577526178.png)

*One cell one list three tags packed together.*

---

## 1. The Problem With List Cells

A cell that holds a list looks harmless in a printed DataFrame it just shows up as [electronics sale featured] inside one row. But that single cell is really three pieces of information hiding behind one value and most pandas tools are not built to look inside a cell and see three separate things. They see one list object and treat it as one opaque value.

```python
import pandas as pd

orders = pd.DataFrame({
    'order_id': [101, 102, 103],
    'tags': [['electronics', 'sale', 'featured'], ['clearance'], ['sale', 'new']]
})
print(orders)
print(orders['tags'].dtype)   # object, pandas just sees Python list objects
```

Try to count how often each tag shows up and you hit a wall fast. value_counts() does run but it treats each whole list as one value so you get three lists each counted once and no count for any single tag. Comparing the column with a tag gives False everywhere because no cell equals the plain string 'sale'. Grouping by the column fails outright since a Python list cannot be hashed and groupby needs hashable keys.

```python
print(orders['tags'].value_counts())
# tags
# [electronics, sale, featured]    1
# [clearance]                      1
# [sale, new]                      1
# Name: count, dtype: int64

print((orders['tags'] == 'sale').tolist())
# [False, False, False]

orders.groupby('tags').size()
# TypeError: unhashable type: 'list'
```

None of that is a bug. pandas is telling you honestly that it sees one list object per cell not three separate tags. To count individual tags filter by a single tag or group by tag you first need every tag sitting in its own row. That is the entire job explode() exists to do.

> **Where these list cells usually come from**
> 
> The three most common sources: reading JSON where a field is naturally an array running groupby().agg(list) to roll many rows into one and pulling API responses where a single record nests several related values together.

---

## 2. What explode Does

df.explode('column') takes a column full of list-like cells and turns each list into its own set of rows one row per item in the list. Every other column in that record gets repeated across all the new rows so nothing about the original data is lost it just gets spread across more rows instead of being folded into one.

![What explode Does](../images/explode/1785442271692-274637239.png)

*explode turns one list cell into one row per item.*

![What explode Does](../images/explode/1785442271692-20870544.png)

*Everything else about the record repeats nothing is lost.*

```python
small = pd.DataFrame({
    'id': [1, 2],
    'items': [['a', 'b'], ['c']]
})
print(small.explode('items'))
#    id items
# 0   1     a
# 0   1     b
# 1   2     c
```

Two input rows became three output rows because the first list had two items and the second had one. The id column repeated across both rows that came from row 0 exactly as you would expect since both of those rows describe the same original record.

---

## 3. Worked Example: Orders With Product Tags

Take the orders table from earlier and add a couple more columns a customer name and an order amount so you can see clearly that explode leaves the rest of a record untouched while it spreads the tags column out.

```python
orders = pd.DataFrame({
    'order_id': [101, 102, 103],
    'customer': ['Aditi', 'Raj', 'Meera'],
    'amount': [450, 120, 890],
    'tags': [
        ['electronics', 'sale', 'featured'],
        ['clearance'],
        ['sale', 'new']
    ]
})
print(orders)
```

```python
tags_exploded = orders.explode('tags')
print(tags_exploded)
```

| order_id | customer | amount | tags |
|---|---|---|---|
| 101 | Aditi | 450 | electronics |
| 101 | Aditi | 450 | sale |
| 101 | Aditi | 450 | featured |
| 102 | Raj | 120 | clearance |
| 103 | Meera | 890 | sale |
| 103 | Meera | 890 | new |

Three orders came in six rows came out. Order 101 had three tags so it became three rows order 102 had one tag so it stayed as one row and order 103 had two tags so it became two rows. customer and amount just repeat down every row that belongs to the same order the way you would want them to since it is genuinely the same order underneath.

![Worked Example: Orders With Product Tags](../images/explode/1785442271692-379648105.png)

*Row count grows by however many extra tags each order had beyond one.*

---

## 4. The Row Index Repeats

Look closely at the index on the left side of tags_exploded above. It is not a clean 0 1 2 3 4 5. It is 0 0 0 1 2 2 the exact original index from orders with each label repeated once for every row that order got split into. explode preserves the original index and repeats it across every new row instead of handing out fresh sequential numbers.

![The Row Index Repeats](../images/explode/1785442271693-615156051.png)

*The index carries over from the source row and repeats it does not reset.*

```python
print(tags_exploded.index.tolist())
# [0, 0, 0, 1, 2, 2]
```

> **Why a repeated index bites you**
> 
> Once the index repeats it stops uniquely identifying a row. tags_exploded.loc[0] now returns three rows instead of one and merging this DataFrame with another one on its index can silently multiply rows in ways you did not plan for.

---

### 4.1 Cleaning Up With reset_index

If you want a normal clean sequential index again after exploding call reset_index(drop=True) right after. drop=True throws away the old repeated index instead of turning it into a regular column.

```python
tags_exploded = orders.explode('tags').reset_index(drop=True)
print(tags_exploded.index.tolist())
# [0, 1, 2, 3, 4, 5]
```

![Cleaning Up With reset_index](../images/explode/1785442271693-455400769.png)

*reset_index drop true replaces the repeated index with a fresh one.*

explode also has its own ignore_index parameter that does the same job in one step without a separate reset_index call afterward. Reach for whichever reads clearer to you both end up with the same fresh sequential index.

```python
tags_exploded = orders.explode('tags', ignore_index=True)
print(tags_exploded.index.tolist())
# [0, 1, 2, 3, 4, 5]
```

---

## 5. Empty Lists Do Not Disappear

Here is the genuine surprise in explode. If a cell holds an empty list you might expect that order to just vanish from the exploded result since it has zero tags to spread out. That is not what happens. An empty list becomes one single row with the tags value set to NaN not zero rows.

![Empty Lists Do Not Disappear](../images/explode/1785442271693-860462571.png)

*Empty list in one NaN row out the row never disappears.*

```python
orders_with_gap = pd.DataFrame({
    'order_id': [201, 202, 203],
    'tags': [['gift'], [], ['sale', 'new']]
})
print(orders_with_gap.explode('tags'))
#    order_id  tags
# 0       201  gift
# 1       202   NaN
# 2       203  sale
# 2       203   new
```

Three orders went in. Four rows came out not three and not two. Order 202 kept its row its tags value just turned into NaN instead of the row dropping out entirely. If you were counting on explode to quietly remove orders with no tags this is exactly where a pipeline goes quietly wrong.

> **The gotcha worth remembering**
> 
> An empty list always survives explode as one row of NaN it never reduces a record to zero rows. If you actually want to drop those rows do it on purpose afterward with dropna on the exploded column.

---

## 6. Exploding Multiple Columns at Once

explode also accepts a list of column names instead of a single one and explodes all of them together in lockstep. Item one of the first column pairs with item one of the second column item two pairs with item two and so on rather than exploding one column and then the other separately.

```python
orders_with_discount = pd.DataFrame({
    'order_id': [301, 302],
    'tags': [['electronics', 'sale'], ['clearance', 'new']],
    'discount_pct': [[10, 20], [15, 5]]
})
print(orders_with_discount.explode(['tags', 'discount_pct']))
#    order_id         tags discount_pct
# 0       301  electronics           10
# 0       301         sale           20
# 1       302    clearance           15
# 1       302          new            5
```

![Exploding Multiple Columns at Once](../images/explode/1785442271693-638572937.png)

*Pass a list of columns and they explode together position by position.*

For this to work the list in tags and the list in discount_pct need the same length in every single row since pandas is pairing them up item by item not guessing which discount belongs to which tag.

---

### 6.1 Length Mismatches Raise an Error

If the lists in the columns you are exploding together do not line up in length for even one row pandas has no sensible way to pair them and raises an error instead of guessing.

```python
bad_orders = pd.DataFrame({
    'order_id': [401],
    'tags': [['electronics', 'sale', 'featured']],
    'discount_pct': [[10, 20]]
})
bad_orders.explode(['tags', 'discount_pct'])
# ValueError: columns must have matching element counts
```

![Length Mismatches Raise an Error](../images/explode/1785442414968-654620604.png)

*Mismatched list lengths across the two columns raise an error rather than a guess.*

> **Check lengths before you explode multiple columns**
> 
> A quick sanity check like (df['tags'].str.len() == df['discount_pct'].str.len()).all() before calling explode catches this kind of mismatch early instead of finding out from a stack trace.

---

## 7. A Common Pattern: Explode Then GroupBy

Once tags are exploded into their own rows counting how often each individual tag shows up across every order becomes an ordinary groupby exactly the kind of thing you could never do while every tag was still buried inside a list.

```python
tag_counts = (
    orders
    .explode('tags')
    .groupby('tags')
    .size()
    .sort_values(ascending=False)
)
print(tag_counts)
```

| tag | count |
|---|---|
| sale | 2 |
| clearance | 1 |
| electronics | 1 |
| featured | 1 |
| new | 1 |

![A Common Pattern: Explode Then GroupBy](../images/explode/1785442414970-940401242.png)

*Explode first then groupby a very common two step combination.*

sale shows up twice because it appears in both order 101 and order 103. value_counts() on the exploded tags column gets you the exact same numbers with less typing orders.explode('tags')['tags'].value_counts() pick whichever reads clearer in the moment.

---

## 8. Quick Reference

| Parameter | Default | What it controls |
|---|---|---|
| column | required | A single column name or a list of column names to explode together in lockstep |
| ignore_index | False | Whether to build a fresh sequential index or keep the original index repeated across new rows |

- An empty list becomes one row of NaN not zero rows dropna afterward if you actually want it gone.
- The row index repeats by default use reset_index(drop=True) or ignore_index=True for a clean sequential index.
- Exploding several columns at once requires their list lengths to match row by row or pandas raises a ValueError.
- Explode right before a groupby or value_counts is the standard way to count how often each individual item appears across every list-containing row.

explode is a narrow tool next to something like melt or pivot_table it solves exactly one problem a column where every cell hides a list. But that one problem shows up constantly once real data starts arriving as JSON or coming back from groupby().agg(list) and explode is the cleanest way to unpack it back into ordinary one value per cell rows.

