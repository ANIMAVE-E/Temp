# Melt

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Data Manipulation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/melt

Picture a spreadsheet someone hands you with a row for every product and a separate column for every single month jan_sales feb_sales mar_sales and so on marching off to the right. It looks tidy at a glance but the moment you try to plot it or feed it into a model it fights you. **Melt** is the pandas function that fixes exactly this problem and understanding it is really just understanding one idea: turning columns into rows.

---

## 1. Introduction

`pd.melt()` takes a **wide** DataFrame one row per entity with many columns holding different measurements or time periods and reshapes it into a **long** DataFrame one row per entity per measurement with a new column recording which measurement it is and another column holding the actual value. Nothing about the underlying data changes. Only its shape does.

![Introduction](../images/melt/1785442271192-97227328.png)

*This is wide format: one row per product one column per month.*

If you already know `pivot_table` you have a huge head start here because melt is the reverse of pivoting. Pivoting takes long data and spreads it wide grouping values into new columns. Melting takes wide data and stacks it back down into rows. They are two names for opposite directions of the same trip and thinking of melt that way will make every parameter in this lesson click faster.

![Introduction](../images/melt/1785442271193-984793633.png)

*Melt and pivot_table are mirror images of each other one direction each.*

> **Melt in one sentence**
> 
> Melt collapses a group of columns into two columns one naming which original column a value came from one holding that value while repeating everything else you told it to keep.

---

## 2. Wide Format vs Long Format

Before touching the melt function itself it helps to be able to spot wide and long format on sight since melt only makes sense once the difference is second nature. Take a tiny sales table with three products and three months of sales as the running example for this whole lesson.

| product_name | jan_sales | feb_sales | mar_sales |
|---|---|---|---|
| Keyboard | 120 | 135 | 150 |
| Monitor | 80 | 95 | 70 |
| Mouse | 200 | 180 | 210 |

Here is that same table as a DataFrame named df. Every code example in sections 3 to 5 uses it.

```python
import pandas as pd

df = pd.DataFrame({
    'product_name': ['Keyboard', 'Monitor', 'Mouse'],
    'jan_sales': [120, 80, 200],
    'feb_sales': [135, 95, 180],
    'mar_sales': [150, 70, 210],
})
```

---

### 2.1 What Wide Format Looks Like

That table above is wide format. Each product gets exactly one row and every month of sales gets its own column sitting off to the right. As more months get added the table keeps growing sideways rather than downward that is the telltale sign of wide data: the number of columns depends on how many time periods or measurements you happen to have.

![What Wide Format Looks Like](../images/melt/1785442271193-569720800.png)

*Wide format grows sideways one new column for every new month.*

---

### 2.2 What Long Format Looks Like

The long version of that exact same data drops the one-column-per-month setup entirely. Instead you get one row for every single product-and-month combination with a column naming which month that row refers to and another column holding the sales number for it.

| product_name | month | sales |
|---|---|---|
| Keyboard | jan_sales | 120 |
| Keyboard | feb_sales | 135 |
| Keyboard | mar_sales | 150 |
| Monitor | jan_sales | 80 |
| Monitor | feb_sales | 95 |
| Monitor | mar_sales | 70 |
| Mouse | jan_sales | 200 |
| Mouse | feb_sales | 180 |
| Mouse | mar_sales | 210 |

Same underlying numbers completely different shape. Nine rows instead of three but only three columns instead of four and it keeps growing downward rather than sideways as more months arrive. That growing-downward-not-sideways habit is the signature of long format. (The rows are grouped by product here to make the idea easy to read. Section 4 shows the order melt actually produces.)

![What Long Format Looks Like](../images/melt/1785442271193-227985304.png)

*Long format keeps a fixed number of columns and adds rows instead.*

---

### 2.3 Why Long Format Is What You Actually Need

Wide format is genuinely nice for humans to skim that is exactly why spreadsheets default to it. But most real analysis work plotting especially wants long format instead because it expects one row per observation not one row per entity with a pile of related columns spread out next to it.

- Plotting libraries like matplotlib and seaborn generally want a single column to map to color a single column to map to the x-axis and a single column to map to the y-axis that only exists cleanly once your months live in one column instead of three.
- Groupby and aggregation get simpler on long data since grouping by the month column is one line versus writing separate logic for jan_sales feb_sales and mar_sales individually.
- Many ML preprocessing steps scalers encoders and most model training loops expect one row per observation not one row per entity carrying several observations squashed into different columns.

![Why Long Format Is What You Actually Need](../images/melt/1785442271193-349171632.png)

*Long format is what most plotting calls and preprocessing steps actually expect.*

> **A quick smell test**
> 
> If you catch yourself about to write a separate line of plotting or aggregation code for jan_sales then feb_sales then mar_sales that repetition is usually a sign you should have melted the data first instead.

---

## 3. The Core Parameters of pd.melt

Once the wide-to-long mental picture is solid the parameters of `pd.melt()` stop being abstract names and start mapping directly onto pieces of that picture. Here is the call with its main parameters and their default values. The next three sub sections go through them one at a time on the sales DataFrame df.

```python
pd.melt(
    df,
    id_vars=None,       # columns to keep as identifiers
    value_vars=None,    # columns to unpivot (None means every column not in id_vars)
    var_name=None,      # name for the column of old column names (None gives 'variable')
    value_name='value'  # name for the column of values
)
```

---

### 3.1 id_vars: The Columns That Stay Put

`id_vars` lists the columns that should not get touched. These are the identifying columns product_name in the running example and melt repeats each one's value for every new row it creates out of that same original row.

![id_vars: The Columns That Stay Put](../images/melt/1785442271194-268594403.png)

*id_vars columns stay exactly as they are and just get repeated down the new rows.*

```python
pd.melt(df, id_vars=['product_name'])
```

---

### 3.2 value_vars: The Columns That Get Unpivoted

`value_vars` lists the columns that should get unpivoted into rows jan_sales feb_sales and mar_sales in the running example. Each one turns into its own row per original entity with its column name and its value peeled apart into the two new columns.

![value_vars: The Columns That Get Unpivoted](../images/melt/1785442271194-6940140.png)

*value_vars columns get unpivoted each one becoming its own row.*

```python
pd.melt(df, id_vars=['product_name'], value_vars=['jan_sales', 'feb_sales', 'mar_sales'])
```

> **Leaving value_vars out entirely**
> 
> If you skip value_vars pandas melts every single column that is not listed in id_vars automatically. That is convenient when you genuinely want everything else unpivoted but it is an easy way to accidentally melt a column you meant to keep so it is worth being explicit whenever the DataFrame has columns you are not fully sure about.

---

### 3.3 var_name and value_name: Naming the New Columns

Left on their own the two brand new columns melt creates are called variable and value generic names that work but rarely read well. `var_name` renames the column holding the original column names and `value_name` renames the column holding the actual numbers.

![var_name and value_name: Naming the New Columns](../images/melt/1785442271194-240579542.png)

*var_name and value_name swap the generic defaults for names that actually describe the data.*

| Parameter left default | Parameter set explicitly |
|---|---|
| variable | var_name='month' |
| value | value_name='sales' |

```python
pd.melt(
    df,
    id_vars=['product_name'],
    value_vars=['jan_sales', 'feb_sales', 'mar_sales'],
    var_name='month',
    value_name='sales'
)
```

---

## 4. Worked Example: Melting Wide Sales Data

Time to run the whole thing end to end on the sales table from earlier. The code builds the wide DataFrame again so this example runs on its own and ends with a clean long one.

```python
import pandas as pd

df = pd.DataFrame({
    'product_name': ['Keyboard', 'Monitor', 'Mouse'],
    'jan_sales': [120, 80, 200],
    'feb_sales': [135, 95, 180],
    'mar_sales': [150, 70, 210],
})
print(df)
```

| product_name | jan_sales | feb_sales | mar_sales |
|---|---|---|---|
| Keyboard | 120 | 135 | 150 |
| Monitor | 80 | 95 | 70 |
| Mouse | 200 | 180 | 210 |

That is the DataFrame from before three rows four columns sales spread wide across three separate month columns. Now melt it keeping product_name as the identifying column and renaming the two new columns to month and sales.

```python
df_long = pd.melt(
    df,
    id_vars=['product_name'],
    value_vars=['jan_sales', 'feb_sales', 'mar_sales'],
    var_name='month',
    value_name='sales'
)
print(df_long)
```

| product_name | month | sales |
|---|---|---|
| Keyboard | jan_sales | 120 |
| Monitor | jan_sales | 80 |
| Mouse | jan_sales | 200 |
| Keyboard | feb_sales | 135 |
| Monitor | feb_sales | 95 |
| Mouse | feb_sales | 180 |
| Keyboard | mar_sales | 150 |
| Monitor | mar_sales | 70 |
| Mouse | mar_sales | 210 |

![Worked Example: Melting Wide Sales Data](../images/melt/1785442271194-856166947.png)

*Three wide sales columns become one month column and one sales column nine long rows total.*

Three products times three months gives nine rows exactly as expected since melt creates one new row for every original row and value_vars column pair. Notice the order too: pandas walks through value_vars column by column so all three products appear for jan_sales first then all three again for feb_sales and so on.

> **Watch the row order**
> 
> Melt does not sort the result by product_name or by month. It just walks through value_vars in the order you gave them. If you need a specific row order for a chart or a report sort df_long explicitly afterward rather than assuming melt already did it.

---

## 5. The Round Trip: Melt and pivot_table

Since melt and pivot_table are inverses running one after the other should land you back close to where you started. Proving that to yourself is one of the fastest ways to make the relationship between the two feel concrete instead of theoretical.

---

### 5.1 Melting Then Pivoting Back

Start from the original wide sales table melt it down to long format the way the worked example just did and then pivot that long table back with product_name as the index and month as the new columns. Conceptually that trip should recover something very close to the original wide shape.

![Melting Then Pivoting Back](../images/melt/1785442271691-821817780.png)

*Melt down then pivot_table back up arrives close to where you started.*

---

### 5.2 Demonstrating It With Code

Picking up df_long from the worked example pivot_table rebuilds a wide table from it.

```python
df_wide_again = df_long.pivot_table(
    index='product_name',
    columns='month',
    values='sales'
).reset_index()
print(df_wide_again)
```

| product_name | feb_sales | jan_sales | mar_sales |
|---|---|---|---|
| Keyboard | 135.0 | 120.0 | 150.0 |
| Monitor | 95.0 | 80.0 | 70.0 |
| Mouse | 180.0 | 200.0 | 210.0 |

Same nine numbers same three products same three months back in wide form. It is close to the original but not identical to it. The column order came out alphabetical (feb_sales before jan_sales before mar_sales) instead of the calendar order from the original df. The numbers also came back as floats like 135.0 because pivot_table runs its default aggfunc mean on every cell even when each cell holds only one value.

> **Why it is close and not always exact**
> 
> pivot_table sorts columns alphabetically by default and its aggfunc defaults to mean so if the long data ever had more than one row per product-and-month combination the round trip would silently average them together instead of complaining. When you know there is exactly one value per cell `pivot()` is the better tool for the trip back. It does no aggregation so integers stay integers and it raises an error if it finds a duplicate instead of hiding it.

```python
df_back = df_long.pivot(index='product_name', columns='month', values='sales').reset_index()
df_back = df_back[['product_name', 'jan_sales', 'feb_sales', 'mar_sales']]
df_back.columns.name = None
print(df_back.equals(df))
# True
```

---

## 6. pd.wide_to_long: A Specialized Cousin

Melt handles any set of columns you hand it whatever their names happen to be. Pandas also ships `pd.wide_to_long()` a narrower cousin built for one specific and extremely common naming pattern: a group of columns that share a common prefix (the stub) followed by a separator and a varying suffix like sales_jan sales_feb sales_mar. Our df uses the opposite pattern (jan_sales) so the example below builds a small table with the prefix first.

![pd.wide_to_long: A Specialized Cousin](../images/melt/1785442271692-966593146.png)

*wide_to_long is built for one specific naming pattern: shared prefix varying suffix.*

```python
df_prefix = pd.DataFrame({
    'product_name': ['Keyboard', 'Monitor', 'Mouse'],
    'sales_jan': [120, 80, 200],
    'sales_feb': [135, 95, 180],
    'sales_mar': [150, 70, 210],
})

long_df = pd.wide_to_long(
    df_prefix,
    stubnames='sales',
    i='product_name',
    j='month',
    sep='_',
    suffix=r'\w+'
)
print(long_df)
#                     sales
# product_name month
# Keyboard     jan      120
# Monitor      jan       80
# Mouse        jan      200
# Keyboard     feb      135
# Monitor      feb       95
# Mouse        feb      180
# Keyboard     mar      150
# Monitor      mar       70
# Mouse        mar      210
```

It reads the suffix straight out of the column names instead of you spelling out value_vars by hand and it puts the result in a MultiIndex of i and j. One trap catches almost everyone the first time. The `suffix` parameter defaults to `r'\d+'` which matches digits only. That suits names like sales_2024 but month names like jan are letters so without `suffix=r'\w+'` you get back an empty DataFrame with no error at all. It is not covered in more depth in this lesson. Just know it exists so you reach for it when your columns fit that prefix and suffix shape.

---

## 7. Summary

- Melt turns wide data one row per entity with many spread out columns into long data one row per entity per measurement.
- id_vars are the columns that stay put and get repeated down the new rows.
- value_vars are the columns that get unpivoted into rows and if you leave value_vars out every column not in id_vars gets melted automatically.
- var_name and value_name rename the two generic new columns variable and value into something that actually describes your data.
- Melt is the reverse of pivoting. Melting and then pivoting back recovers the original wide table (pivot gives an exact match once you reorder the columns while pivot_table also turns the numbers into floats because it averages).
- pd.wide_to_long is a narrower cousin for columns that share a common prefix and a varying suffix.

| Operation | Direction | Key parameters |
|---|---|---|
| pd.melt | Wide to long | id_vars value_vars var_name value_name |
| pivot_table | Long to wide | index columns values aggfunc |
| pd.wide_to_long | Wide to long prefix and suffix pattern only | stubnames i j sep |

Reach for melt any time a DataFrame is spread out sideways and you need it stacked into rows instead whether that is to feed a plotting library run a groupby or hand clean observation rows to a model.

