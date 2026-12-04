# Pivot Table

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Data Manipulation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/pivot-table

## 1. Introduction

You have probably built a pivot table before even if you have never written a line of pandas. Open a spreadsheet full of sales records drag region into the Rows box drag month into the Columns box drag sale amount into the Values box and Excel or Google Sheets hands you back a clean summary grid. That exact operation reshaping a long list of rows into a wide summary table is what `pd.pivot_table` does except now it is one line of code instead of a few clicks and a mouse.

`pd.pivot_table()` is one of the most useful tools in pandas for turning raw row by row data into something a human can actually read at a glance. A thousand rows of individual sales transactions is exhausting to scan. A small grid with regions down the side months across the top and average sale amounts filling the cells tells you the whole story in one look.

- A sales report with regions down the side and months across the top.
- A grade book with students as rows and subjects as columns.
- A budget spreadsheet with expense categories as rows and months as columns.
- Any Excel pivot table you have ever built by dragging fields into Rows Columns and Values.

Every one of those examples has the same shape underneath. You take long row based data and reshape it into a wide grid where one column's unique values become new row labels another column's unique values become new column headers and a third column gets aggregated to fill in the cells.

![Introduction](../images/pivot-table/1785442415810-235599735.png)

*pivot_table turns long data into a wide summary grid the same thing an Excel pivot table does.*

If you have already worked through the groupby lesson you are in a great position here. pivot_table leans on the exact same split apply combine machinery under the hood that groupby uses. It just arranges the final output differently as a grid instead of a flat list. This lesson builds directly on that foundation so keep the groupby mental model close by.

---

## 2. The Pivot Table Mental Model

Every `pd.pivot_table()` call needs the same three ingredients no matter how complicated it ends up looking. One column supplies the row labels. Another column supplies the column headers. A third column gets aggregated down to a single number that fills in each cell of the resulting grid.

Picture a table of sales records with a region column a product category column and a total sale amount column. Turn region into rows category into columns and average the total for each combination and you get a compact grid where every single cell answers one very specific question: what is the average sale for this region and this category.

---

### 2.1 Rows: The index Parameter

The `index` parameter tells `pivot_table` which column's unique values become the row labels of the result. Pass `index="region"` and pandas collects every distinct region in your data North South East and gives each one its own row in the output grid.

![Rows: The index Parameter](../images/pivot-table/1785442415810-144565126.png)

*index picks which column's values turn into row labels.*

---

### 2.2 Columns: The columns Parameter

The `columns` parameter works exactly the same way just sideways. Pass `columns="category"` and every distinct category in your data becomes a column header stretched across the top of the grid instead of a row running down the side.

![Columns: The columns Parameter](../images/pivot-table/1785442415810-216825507.png)

*columns picks which column's values turn into column headers.*

index and columns are doing the identical job: sorting a column's unique values onto a new axis of the result. The only real difference between them is which direction that axis points once the grid is drawn.

---

### 2.3 Values and aggfunc: What Fills Each Cell

`values` tells `pivot_table` which column supplies the raw numbers and `aggfunc` tells it how to squash however many matching rows down into the single number that lands in each cell. Pass `values="total"` and `aggfunc="mean"` and every cell shows the average total for that specific region and category combination.

If you leave `aggfunc` out entirely `pivot_table` quietly defaults to the mean. That is a real difference from groupby where you always had to name a function explicitly through `.mean()` or `.agg()`. Skipping `aggfunc` here does not raise an error it just silently averages so it is worth typing `aggfunc="mean"` anyway to make your intent obvious to anyone reading the code later including future you.

![Values and aggfunc: What Fills Each Cell](../images/pivot-table/1785442415811-457795907.png)

*values plus aggfunc decide what number lands in each cell.*

![Values and aggfunc: What Fills Each Cell](../images/pivot-table/1785442415811-913348278.png)

*The three core pivot_table parameters mapped directly onto the grid they produce.*

> **aggfunc accepts more than a name**
> 
> You are not limited to string names like "mean" or "sum". aggfunc also accepts an actual function including one you write yourself such as `aggfunc=lambda x: x.max()-x.min()` to get the spread between each cell's largest and smallest value. Anything you could pass into groupby's `.agg()` works here too.

| pandas parameter | Excel pivot table equivalent |
|---|---|
| index | The Rows box |
| columns | The Columns box |
| values | The Values box |
| aggfunc | The Summarize value field by dropdown |

That mapping is exactly why the mental model transfers so directly if you already have Excel muscle memory. Here is the same idea from a different angle contrasting the shape of your raw data against the shape pivot_table hands back to you.

| Long format your raw data | Wide format the pivot table |
|---|---|
| One row per individual observation | One row per unique index value |
| Region repeats across many rows | Region appears once as a row label |
| Category repeats across many rows | Category appears once as a column label |
| The value you care about sits buried in one column | The value you care about fills every cell of the grid |

---

## 3. Your First Pivot Table

Let's make this concrete with the same orders DataFrame from the groupby lesson: seven orders each tagged with a region a product category a total amount spent and a quantity.

```python
import pandas as pd

orders = pd.DataFrame({
    "region":   ["North", "South", "North", "East", "South", "East", "North"],
    "category": ["Electronics", "Clothing", "Clothing", "Electronics", "Electronics", "Clothing", "Electronics"],
    "total":    [250, 80, 120, 300, 150, 60, 400],
    "quantity": [2, 1, 3, 1, 2, 1, 4],
})
orders
```

Grouping by region and category with groupby gave you a tidy list one row per combination with a hierarchical index. pivot_table takes those exact same three columns and lays them out as an actual grid instead.

```python
pd.pivot_table(orders, index="region", columns="category", values="total", aggfunc="mean")

# category  Clothing  Electronics
# region
# East          60.0        300.0
# North        120.0        325.0
# South         80.0        150.0
```

Every one of those numbers should look familiar. They are the exact same averages the groupby version computed: North Electronics at 325.0 East Clothing at 60.0 and so on. pivot_table did not calculate anything new it just arranged the same answers into a grid instead of a stacked list.

---

## 4. Missing Cells: NaN and fill_value

Real data is rarely as tidy as that orders example where every region sold something in every category. Add a third category Home that only shows up in the North and South regions plus a couple of repeat orders so the aggregation actually has something to average and you get a genuine gap in the grid.

```python
orders2 = pd.DataFrame({
    "region":   ["North", "North", "North", "North", "South", "South", "South", "East", "East"],
    "category": ["Electronics", "Electronics", "Clothing", "Home", "Electronics", "Clothing", "Home", "Electronics", "Clothing"],
    "total":    [250, 150, 120, 90, 150, 80, 60, 300, 60],
})
orders2
```

East never sold anything in the Home category so there is no row at all for pivot_table to aggregate for that specific region and category combination. Pivot this and watch what happens in the East row under the Home column.

```python
pd.pivot_table(orders2, index="region", columns="category", values="total", aggfunc="mean")

# category  Clothing  Electronics  Home
# region
# East          60.0        300.0   NaN
# North        120.0        200.0  90.0
# South         80.0        150.0  60.0
```

North Electronics landed on 200.0 instead of a single order total because two separate North Electronics orders 250 and 150 both fell into that one cell and got averaged together. East and Home on the other hand simply never occurred together anywhere in the data. Rather than guessing at a number pandas fills that gap with NaN its standard placeholder for missing data.

![Missing Cells: NaN and fill_value](../images/pivot-table/1785442415811-686223054.png)

*A missing region and category combination shows up as NaN unless you tell pivot_table otherwise.*

> **NaN is not the same as zero**
> 
> Do not assume a NaN cell secretly means zero. It means pandas found no rows at all for that combination. Summing or comparing a column full of NaN values behaves very differently from a column full of real zeros so decide deliberately whether a gap should count as zero stay blank or get handled some other way.

When a gap really does mean zero for example zero sales rather than some unknown or unmeasured value the `fill_value` parameter replaces every one of those NaN cells with whatever you pass in.

```python
pd.pivot_table(orders2, index="region", columns="category", values="total", aggfunc="mean", fill_value=0)

# category  Clothing  Electronics  Home
# region
# East          60.0        300.0   0.0
# North        120.0        200.0  90.0
# South         80.0        150.0  60.0
```

> **fill_value only patches gaps in the grid**
> 
> fill_value fills every NaN in the finished grid. That includes a cell whose source rows do exist but whose values are all null so after filling you can no longer tell no orders apart from orders with unknown totals. Null values in a cell that also has real numbers are simply skipped by mean and sum. If the difference matters to your report clean the nulls in the source DataFrame first (for example with `fillna()` or `dropna()`) before you pivot.

---

## 5. Multiple Aggregations at Once

Sometimes the mean alone does not tell the whole story. Maybe you want the average total per region and category and the total revenue in the very same grid. Pass a list of function names to aggfunc instead of a single string and pivot_table computes every one of them.

```python
pd.pivot_table(orders2, index="region", columns="category", values="total", aggfunc=["mean", "sum"])

#              mean                        sum
# category Clothing Electronics  Home Clothing Electronics  Home
# region
# East         60.0       300.0   NaN     60.0       300.0   NaN
# North       120.0       200.0  90.0    120.0       400.0  90.0
# South        80.0       150.0  60.0     80.0       150.0  60.0
```

The result comes back with an extra level of column headers stacked on top: one full block of columns for mean sitting right next to a second full block of columns for sum both using the same category headers underneath. North Electronics shows a mean of 200.0 and a sum of 400.0 side by side because the two separate orders that landed in that cell get averaged for one block and totaled for the other.

![Multiple Aggregations at Once](../images/pivot-table/1785442416162-416078469.png)

*A list passed to aggfunc produces one stacked block of columns per function.*

> **values can be a list too**
> 
> aggfunc is not the only parameter that accepts a list. Pass a list of column names to values as well such as `values=["total", "quantity"]` and pivot_table produces one stacked block per value column instead of or in addition to one block per aggregation function.

---

## 6. Row and Column Totals with margins

A real report often needs an overall total row and an overall total column the same Grand Total row and column you get for free at the edge of an Excel pivot table. Set `margins=True` and pivot_table adds exactly that.

```python
pd.pivot_table(orders2, index="region", columns="category", values="total", aggfunc="mean", margins=True)

# category    Clothing  Electronics  Home         All
# region
# East       60.000000        300.0   NaN  180.000000
# North     120.000000        200.0  90.0  152.500000
# South      80.000000        150.0  60.0   96.666667
# All        86.666667        212.5  75.0  140.000000
```

The new All row shows the overall average total for each category across every region combined. The new All column shows the overall average for each region across every category combined. The single cell where the All row meets the All column in the bottom right corner is the grand average across the whole dataset.

![Row and Column Totals with margins](../images/pivot-table/1785442416164-652918623.png)

*margins=True adds an All row an All column and one grand total cell.*

> **All is computed from the real data not the visible grid**
> 
> Look at North. Its three visible cells are 120.0 and 200.0 and 90.0 and the plain average of those is 136.67. Yet North's All value is 152.5. That is because margins goes back to North's four actual orders (250 and 150 and 120 and 90) and averages those directly. The two Electronics orders count twice as they should. The same rule means a NaN gap like East under Home never quietly drags a total down or pushes it up. It also means margins and fill_value never interact in a surprising way: fill_value only changes what a missing cell displays and it does not change what the All totals get computed from.

You can rename that row and column away from the default label All with the `margins_name` parameter for example `margins_name="Total"` if that label reads better for whoever ends up looking at the final report.

---

## 7. pivot_table Is Really groupby Plus unstack

Here is the part that ties this whole lesson back to the last one. pivot_table is not a separate engine doing something fundamentally new. It is syntactic sugar over a groupby call followed by an unstack wrapped up into a single convenient function.

Take the plain orders example from earlier and run both versions side by side.

```python
pd.pivot_table(orders, index="region", columns="category", values="total", aggfunc="mean")
```

```python
orders.groupby(["region", "category"])["total"].mean().unstack("category")
```

Both produce the exact same grid.

| region | Clothing | Electronics |
|---|---|---|
| East | 60.0 | 300.0 |
| North | 120.0 | 325.0 |
| South | 80.0 | 150.0 |

`groupby(["region", "category"])` does the split matching pivot_table's index plus columns. `.mean()` does the apply matching pivot_table's values plus aggfunc. `.unstack("category")` does the final reshaping step lifting category out of the row index and laying it across the top as column headers that is exactly the shape pivot_table hands you back directly in one call.

![pivot_table Is Really groupby Plus unstack](../images/pivot-table/1785442416164-680799769.png)

*pivot_table is groupby an aggregation and unstack bundled into one call.*

> **So when should you reach for which**
> 
> Reach for pivot_table when you know up front that you want a grid shaped report especially with multiple aggregation functions or margins since it gets you there in one readable line. Reach for groupby directly when you want a flat list shaped result or when your next step is something unstack cannot easily express like a custom per group function.

---

## 8. Worked Example: A Region by Month Sales Report

Let's put everything from this lesson together and build a report you would genuinely hand to someone: sales data reshaped so regions run down the side months run across the top average sale sits in every cell and a Grand Total row and column summarize the whole quarter.

```python
sales = pd.DataFrame({
    "region": ["North", "North", "North", "North", "North", "North",
               "South", "South", "South", "South", "South", "South",
               "East", "East", "East", "East", "East", "East"],
    "month":  ["Jan", "Jan", "Feb", "Feb", "Mar", "Mar",
               "Jan", "Jan", "Feb", "Feb", "Mar", "Mar",
               "Jan", "Jan", "Feb", "Feb", "Mar", "Mar"],
    "sale":   [200, 240, 210, 230, 180, 220,
               150, 170, 160, 180, 140, 160,
               300, 260, 280, 300, 260, 280],
})
sales
```

Three regions three months two sales recorded for every single region and month combination. Eighteen rows in total that is already a lot to absorb as a flat list. A pivot table turns it into something you can read in one glance.

```python
report = pd.pivot_table(sales, index="region", columns="month", values="sale", aggfunc="mean", margins=True)
report

# month          Feb    Jan         Mar         All
# region
# East    290.000000  280.0  270.000000  280.000000
# North   220.000000  220.0  200.000000  213.333333
# South   170.000000  160.0  150.000000  160.000000
# All     226.666667  220.0  206.666667  217.777778
```

> **Columns land in alphabetical order not calendar order**
> 
> pivot_table sorts columns by default so Jan Feb Mar came back as Feb Jan Mar instead of chronological order. Pandas has no idea that Jan comes before Feb it just sees three text strings and sorts them alphabetically. Reindexing the columns yourself fixes the order for the final report.

```python
report = report.reindex(columns=["Jan", "Feb", "Mar", "All"])
report.round(2)
```

| region | Jan | Feb | Mar | All |
|---|---|---|---|---|
| East | 280.00 | 290.00 | 270.00 | 280.00 |
| North | 220.00 | 220.00 | 200.00 | 213.33 |
| South | 160.00 | 170.00 | 150.00 | 160.00 |
| All | 220.00 | 226.67 | 206.67 | 217.78 |

Read that table for ten seconds and you already know the shape of the quarter. East is comfortably the strongest region every single month. North holds fairly steady around 200 to 220. South trails behind everyone and dips further in March. None of that was easy to see sitting in eighteen separate rows of raw transactions.

And because you now know pivot_table is really groupby underneath you could reproduce the core grid minus the convenience of margins with the same two calls from the previous section.

```python
sales.groupby(["region", "month"])["sale"].mean().unstack("month")
```

![Worked Example: A Region by Month Sales Report](../images/pivot-table/1785442416165-744629349.png)

*The region by month sales report: region as rows month as columns average sale in every cell.*

![Worked Example: A Region by Month Sales Report](../images/pivot-table/1785442416165-266688148.png)

*The same report rebuilt from groupby mean and unstack.*

Notice what you did not have to hand write anywhere in that groupby version: the Grand Total row the Grand Total column and the single overall average sitting in the corner. That bookkeeping is exactly what margins=True buys you for free and it is the main reason pivot_table earns its own function instead of just being a groupby recipe you retype every time.

---

## 9. Quick Recap

- pivot_table reshapes long row based data into a wide grid exactly like the pivot tables you have built by hand in a spreadsheet.
- index picks the column whose unique values become row labels. columns picks the column whose unique values become column headers.
- values picks the column that gets aggregated and aggfunc picks how defaulting quietly to mean if you leave it out.
- A missing row and column combination shows up as NaN by default. fill_value replaces those gaps with a real number such as 0.
- Passing a list to aggfunc or to values produces several stacked blocks of columns in the same result.
- margins=True adds an All row an All column and a grand total cell all computed from the real underlying data rather than the visible grid.
- pivot_table is syntactic sugar over groupby an aggregation and unstack. When the grid shape does not fit what you need groupby directly still works.

| You want to... | Use this |
|---|---|
| Turn one column's values into row labels | index="column_name" |
| Turn another column's values into column headers | columns="column_name" |
| Pick which column gets aggregated into each cell | values="column_name" |
| Choose how it gets aggregated | aggfunc="mean" or a list like ["mean", "sum"] |
| Replace missing combinations with a real number | fill_value=0 |
| Add row and column totals | margins=True |
| See the exact same result as a flat list instead of a grid | groupby([...]) with the matching columns then unstack() |

pivot_table is the tool you reach for the moment a groupby result needs to look like a report instead of a list. Keep the Excel drag and drop picture in your head index into Rows columns into Columns values into Values and every parameter in this lesson will keep making sense long after you have forgotten the exact syntax.

