# Chunk Processing

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Performance Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/chunk-processing

Every technique in this module so far assumes your DataFrame can fit in memory once it is optimized. Downcasting category dtype and vectorized operations all work on a DataFrame that is already loaded. Sometimes the file genuinely cannot be loaded at all. This final lesson in the Performance Optimization module covers what to do when a file is simply too large to load as one DataFrame no matter how much you optimize it afterward.

![Chunk Processing](../images/chunk-processing/1785442705321-380213446.png)

*No amount of dtype optimization changes this fundamental ceiling. A genuinely different technique is needed.*

---

## 1. The Problem: Data Too Big to Fit in Memory

A 50 GB CSV file simply cannot be loaded into a pandas DataFrame on a laptop with 16 GB of RAM. In practice pandas often needs two to three times the file size while parsing so even a 6 GB file can be too much. This is not a slowness problem you can optimize your way around. It is a hard ceiling. Downcasting numeric columns and converting text to category dtype from the Data Type Optimization lesson shrink a DataFrame after it is loaded but they cannot help if the load itself runs out of memory.

The answer is to stop treating the file as one object. You read it in pieces called chunks and process each piece on its own then keep only the small result you need. This lesson picks up the chunksize option that the Reading Data lesson mentioned and turns it into a set of practical patterns.

---

## 2. The chunksize Parameter

read_csv() accepts a chunksize parameter. When you pass it you no longer get one giant DataFrame back. You get an iterator called a TextFileReader. It is something you can loop over and it yields smaller DataFrames one at a time each holding at most chunksize rows. The examples in this lesson use a sample transactions file so here is code that creates one with ten lakh rows and opens it in chunks.

```python
import numpy as np
import pandas as pd

rng = np.random.default_rng(7)
n = 1_000_000
pd.DataFrame({
    "txn_id": np.arange(n),
    "city": rng.choice(["Mumbai", "Delhi", "Bengaluru", "Hyderabad"], n),
    "amount": rng.exponential(1500, n).round(2),
}).to_csv("transactions.csv", index=False)

with pd.read_csv("transactions.csv", chunksize=100_000) as reader:
    first = next(iter(reader))
print(type(reader).__name__, first.shape)
# TextFileReader (100000, 3)
```

### 2.1 Read Less in Every Chunk

Chunking pairs naturally with the dtype lessons. Pass usecols to read only the columns you need and dtype to give each column a compact type as it is parsed. A chunk with two columns in compact dtypes is far smaller than a chunk with every column in default dtypes so you can use a bigger chunksize and finish faster. Use the with statement as shown so the file is closed even if your loop stops early.

Picking chunksize is a balance. Very small chunks waste time on per chunk overhead and very large chunks bring back the memory problem. A chunk of 1 to 5 lakh rows is a sensible starting point for most CSV files and you can tune it by watching memory use.

![The chunksize Parameter](../images/chunk-processing/1785442705321-294078553.png)

*You are no longer loading the whole file you are loading an iterator you can process piece by piece.*

> **Think of it like a generator**
> 
> If you are familiar with Python generators this is exactly that idea. Nothing is loaded until you actually iterate and each step gives you the next manageable piece rather than everything at once.

![The chunksize Parameter](../images/chunk-processing/1785442705322-949523788.png)

*This is the whole trick: never hold more than one piece at a time.*

---

## 3. Accumulating Results Across Chunks

The most natural use of chunking is a running aggregate. A sum a count or a minimum and maximum can be built up piece by piece as each chunk streams through without ever holding the full dataset in memory.

```python
total = 0.0
count = 0

with pd.read_csv("transactions.csv", usecols=["amount"], chunksize=100_000) as reader:
    for chunk in reader:
        total += chunk["amount"].sum()
        count += len(chunk)

average = total / count
print(count, round(average, 2))
# 1000000 1499.88
```

### 3.1 Grouped Aggregates Across Chunks

A groupby works across chunks too as long as you combine the pieces correctly. Compute the partial sum and count per group in every chunk then add those partials together at the end and only then divide. Never average the per chunk averages. A chunk with 10 rows for Delhi and a chunk with 90,000 rows for Delhi would get equal weight and the answer would be wrong.

```python
partials = []

with pd.read_csv("transactions.csv", usecols=["city", "amount"],
                 dtype={"city": "category"}, chunksize=100_000) as reader:
    for chunk in reader:
        part = chunk.groupby("city", observed=True)["amount"].agg(["sum", "count"])
        partials.append(part)

combined = pd.concat(partials).groupby(level=0).sum()
combined["mean"] = (combined["sum"] / combined["count"]).round(2)
print(combined[["count", "mean"]])
#             count     mean
# city
# Bengaluru  250520  1502.13
# Delhi      249609  1494.72
# Hyderabad  250086  1499.85
# Mumbai     249785  1502.79
```

These numbers match a normal groupby on the fully loaded file exactly. The same sum and count trick works for any statistic that can be built from additive pieces. Variance needs the sum of squares as well. A median or an exact count of distinct values cannot be combined this simply because no chunk knows enough about the others.

![Accumulating Results Across Chunks](../images/chunk-processing/1785442705322-231630267.png)

*The final number is correct and at no point did the full dataset exist in memory simultaneously.*

---

### 3.2 What Genuinely Works and What Does Not

Be honest with yourself about this limitation rather than treating chunking as a universal fix. Aggregation tasks such as sums counts and grouped totals work well because each chunk contributes independently to a final answer. Tasks that need to see the entire dataset at once are awkward with simple chunking. A global sort exact medians and joins between two huge files all fall in this group because no single chunk has enough context to produce a correct global result on its own.

![What Genuinely Works and What Does Not](../images/chunk-processing/1785442705323-368844817.png)

*These tasks combine cleanly because each chunk's contribution is independent of the others.*

![What Genuinely Works and What Does Not](../images/chunk-processing/1785442705323-424718265.png)

*Chunking is a genuinely useful tool not a universal solution. Know where it stops working.*

> **A global sort needs the whole dataset at once**
> 
> Sorting requires comparing values across the entire dataset and a single chunk cannot do that in isolation. If you need a global sort on data too big to fit in memory chunking alone will not get you there. You need an approach built for it such as an external merge sort or a tool like DuckDB or Polars that sorts larger than memory data by spilling to disk.

---

## 4. Filtering a Huge File Chunk by Chunk

A very common real world pattern is that you do not need the whole huge file. You need a much smaller relevant subset of it. Filter each chunk as it streams in and keep only the rows you care about. Then concatenate just the surviving rows across all chunks into one final DataFrame of comfortable size.

![Filtering a Huge File Chunk by Chunk](../images/chunk-processing/1785442705323-82446474.png)

*You filter each piece down immediately rather than waiting to filter everything all at once at the end.*

```python
filtered_chunks = []

with pd.read_csv("transactions.csv", chunksize=100_000) as reader:
    for chunk in reader:
        filtered = chunk[chunk["amount"] > 5000]
        filtered_chunks.append(filtered)

result = pd.concat(filtered_chunks, ignore_index=True)
print(len(result))
# 35565
```

![Filtering a Huge File Chunk by Chunk](../images/chunk-processing/1785442705658-180459659.png)

*The huge file never exists as one object in memory only this small final result does.*

---

## 5. Dask as a More Powerful Alternative

Manual chunking works but it is genuinely manual. You write the loop and manage the combining logic yourself and tasks like sorting stay awkward. Dask is a library built for larger than memory and distributed data processing. Its DataFrame API looks a lot like pandas and it splits the work into partitions for you. Two other tools have become popular for the same job on a single machine. Polars has a lazy API that can stream through data larger than memory and DuckDB runs SQL directly on CSV and Parquet files. All three can read only the columns a query needs from a Parquet file which is often the biggest single win.

![Dask as a More Powerful Alternative](../images/chunk-processing/1785442705659-751268385.png)

*Not covered in depth here but worth knowing exists as the natural next step beyond hand rolled chunking.*

> **Dask is the natural next step not a requirement**
> 
> For most real world chunking needs the read_csv chunksize pattern in this lesson gets the job done. Reach for Dask Polars or DuckDB when manual chunking becomes unwieldy when you need sorts joins or medians on huge data or when you need distributed processing across several machines.

---

## 6. Worked Example: Filtering High Value Transactions

Say a report needs only the high value transactions above 5000 rupees. The file is the transactions file from section 2. The code below streams it in chunks of 2.5 lakh rows keeps the matching rows and also shows how to write results straight to disk when even the filtered output is too large to hold in memory.

```python
chunks = []

with pd.read_csv("transactions.csv", chunksize=250_000) as reader:
    for chunk in reader:
        high_value = chunk[chunk["amount"] > 5000]
        chunks.append(high_value)

high_value_transactions = pd.concat(chunks, ignore_index=True)
print(len(high_value_transactions))
# 35565

# if even the filtered rows are too many, append each piece to a file instead
with pd.read_csv("transactions.csv", chunksize=250_000) as reader:
    for i, chunk in enumerate(reader):
        high_value = chunk[chunk["amount"] > 5000]
        high_value.to_csv("high_value.csv", mode="w" if i == 0 else "a",
                          header=(i == 0), index=False)

print(len(pd.read_csv("high_value.csv")))
# 35565
```

![Worked Example: Filtering High Value Transactions](../images/chunk-processing/1785442705659-303839641.png)

*The full file streams through in manageable pieces and only the small relevant subset survives into the final result.*

At no point does the full transactions file exist as one DataFrame in memory. Each chunk is loaded filtered and then discarded except for the rows that passed the filter. That is exactly why this pattern works even on files that would be impossible to load whole. The second loop goes one step further. It writes the header only for the first chunk and appends every later chunk so memory use stays at one chunk no matter how many rows survive.

---

## 7. Recap

- Some files are too large to load as one DataFrame and no amount of dtype optimization after loading changes that ceiling.
- chunksize on read_csv returns a TextFileReader that yields DataFrames of at most chunksize rows. Use it in a with block.
- Combine chunking with usecols and dtype so every chunk is as small as possible.
- Sums counts and grouped totals work chunk by chunk. For a grouped mean add up partial sums and counts and divide at the end instead of averaging averages.
- A global sort exact medians and big joins do not fit simple chunking.
- Filtering each chunk and keeping only the survivors is a very common pattern. Append to a file with to_csv(mode="a") when even the result is too big.
- Dask Polars and DuckDB handle larger than memory data for you and are the natural next step beyond manual chunking.

