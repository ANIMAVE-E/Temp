# Fancy Indexing

*AI Engineer › NumPy & Pandas for ML/AI Engineers › NumPy Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/fancy-indexing

Picture a playlist of twenty songs. Basic slicing lets you grab a contiguous chunk of it like tracks five through nine in order. Boolean masking lets you grab whichever tracks match some condition like every song longer than four minutes. **Fancy indexing** is the third tool: you hand NumPy an explicit list of track numbers in whatever order you feel like and it hands you back exactly those tracks in exactly that order repeats and all if you ask for them.

![Fancy Indexing](../images/fancy-indexing/1785441815418-382127786.png)

*Fancy indexing pulls out exactly the positions you name in the order you name them.*

---

## 1. Introduction

You have already seen two ways to pull values out of a NumPy array. A slice like `arr[2:5]` grabs a contiguous run of elements and hands back a view into the same memory. A boolean mask like `arr[arr > 10]` grabs whatever elements satisfy a condition in their original relative order. **Fancy indexing** is different from both. You pass an array or list of explicit integer positions and NumPy returns exactly those elements in exactly the order you listed them.

```python
import numpy as np

arr = np.array([10, 20, 30, 40, 50])
result = arr[[0, 2, 4]]
print(result)   # [10 30 50]
```

Notice what just happened. You asked for positions 0 2 and 4 and got back a brand new three element array holding exactly those three values in exactly that order. That is the whole idea. No condition was evaluated no contiguous run was required. You simply named the positions you wanted.

> **Not the same tool as boolean masking**
> 
> Boolean masking uses an array of True and False values the same length as the original array. Fancy indexing uses an array of integer positions and its length can be anything you want shorter than the original longer than the original if you repeat positions or any length in between.

---

### 1.1 Two Ways to Trigger Fancy Indexing

You can hand NumPy a plain Python list of integers or a NumPy array of integers both work exactly the same way. Most people reach for a plain list when writing the indices out by hand and reach for an array when the indices come from a computation like a random permutation you will meet later in this lesson.

```python
arr = np.array([10, 20, 30, 40, 50])

print(arr[[0, 2, 4]])            # [10 30 50], plain Python list of ints
print(arr[np.array([0, 2, 4])])  # [10 30 50], NumPy array of ints, same result
```

Both lines above print the exact same thing. Pick whichever is more convenient for the situation you are in there is no performance difference worth worrying about.

---

## 2. Fancy Indexing Always Returns a Copy

Here is the single most important fact in this entire lesson the one that trips people up constantly when they move from basic slicing to fancy indexing. A **basic slice** returns a **view** a window onto the same underlying memory as the original array. **Fancy indexing** always returns a **copy** brand new memory completely independent of the original array. Always. No exceptions.

![Fancy Indexing Always Returns a Copy](../images/fancy-indexing/1785441815418-323758499.png)

*A slice hands you a window into the same memory. Fancy indexing always hands you a fresh independent copy.*

```python
arr = np.array([10, 20, 30, 40, 50])

view = arr[1:3]         # basic slice, a view
view[0] = 999
print(arr)              # [ 10 999  30  40  50]  original changed too

copy = arr[[1, 2]]      # fancy indexing, a copy
copy[0] = -1
print(arr)              # [ 10 999  30  40  50]  original untouched
```

Mutating the view changed the original array because the view and the original are literally the same block of memory viewed two different ways. Mutating the result of fancy indexing did nothing to the original because by the time you got that result NumPy had already gone through and copied each requested value into a brand new array.

> **Always a copy no exceptions**
> 
> This is not a special case for certain index patterns. Whether you fancy index with one element ten thousand elements sorted indices shuffled indices or repeated indices the result is always an independent copy. If you need to change the original array do not edit the result. Assign through the index directly like `arr[[1, 2]] = 0` (covered in section 3.1) or work through a slice view.

![Fancy Indexing Always Returns a Copy](../images/fancy-indexing/1785441815418-161951077.png)

*Editing values in a fancy indexed result never leaks back into the array it came from.*

---

### 2.1 Why NumPy Cannot Give You a View Here

A view works by describing a chunk of memory using a starting offset a length and a fixed stride between elements that is all a slice like `arr[2:9:1]` really is under the hood. A view has to be expressible as a simple pattern like that. Fancy indexing lets you pick position 4 then position 0 then position 0 again then position 7. There is no fixed stride that produces that sequence so there is no way to describe it as a window into the original memory. NumPy has no choice but to actually visit each requested position and copy the value out into a new array.

Once you see fancy indexing this way the always copy rule stops feeling like an arbitrary restriction and starts feeling obvious. Arbitrary order and repetition are exactly what makes fancy indexing powerful and exactly why it cannot be a view.

---

## 3. Reordering and Repeating Elements Freely

A slice has two hard rules: the elements it returns must be evenly spaced at one fixed step in the original array and they must come back in the same relative order they started in (or exactly reversed with a negative step). Fancy indexing throws both rules out. You can list indices in any order you like and you can list the same index more than once.

![Reordering and Repeating Elements Freely](../images/fancy-indexing/1785441815418-993975106.png)

*Fancy indexing does not care about the original order at all it follows the order of your index list.*

```python
arr = np.array([10, 20, 30, 40])

reordered = arr[[3, 1, 0]]
print(reordered)   # [40 20 10]
```

There is no slice you could write that produces `[40 20 10]` from `[10 20 30 40]` because a slice always walks forward or backward at a constant step and 40 to 20 to 10 is a step of 2 then a step of 1. Fancy indexing does not have that limitation. It just follows your list.

![Reordering and Repeating Elements Freely](../images/fancy-indexing/1785441815418-392521584.png)

*Listing an index more than once repeats that element in the result as many times as you list it.*

```python
arr = np.array([10, 20, 30, 40])

repeated = arr[[2, 0, 0, 1]]
print(repeated)   # [30 10 10 20]
```

> **Where this actually gets used**
> 
> Building a specific batch from a list of stored row ids oversampling a rare class by repeating its indices during training or reconstructing a specific ordering of records that came back from a database query. All three are just fancy indexing with a carefully chosen index list.

---

### 3.1 Fancy Indexing Also Works for Assignment

Everything so far has used fancy indexing to read values out of an array but the exact same index lists work on the left side of an assignment too. NumPy walks the index list and writes each incoming value into the matching position.

```python
arr = np.array([10, 20, 30, 40, 50])

arr[[0, 2, 4]] = [100, 300, 500]
print(arr)   # [100  20 300  40 500]

arr[[1, 1]] = [7, 8]
print(arr)   # [100   8 300  40 500], position 1 ends up as 8, the last write wins
```

This is genuinely different from the read case because here you are mutating the original array in place not producing a copy. If you repeat a position in the index list during an assignment whichever value lines up with the last occurrence of that position is the one that sticks since NumPy processes the writes in order and later writes simply overwrite earlier ones.

> **Read makes a copy write mutates in place**
> 
> It is worth holding both facts in your head at once. `arr[[0, 2]]` on the right side of an assignment reads out a fresh copy. `arr[[0, 2]]` on the left side of an assignment writes directly into arr itself. The indexing expression looks identical. The direction you use it in is what changes the behavior.

Repeated indices have one more trap that bites people writing counters or histograms. An in place operator like `+=` with repeated indices does not add once per occurrence. NumPy reads the old values once adds once and writes back so the repeats collapse. When you really want every occurrence to count use `np.add.at`.

```python
counts = np.zeros(4, dtype=int)
counts[[1, 1, 3]] += 1
print(counts)   # [0 1 0 1], index 1 was only incremented once

counts = np.zeros(4, dtype=int)
np.add.at(counts, [1, 1, 3], 1)
print(counts)   # [0 2 0 1], every occurrence counted
```

---

## 4. Fancy Indexing on Multiple Axes at Once

Things get more interesting once you work with a two dimensional array. With a single index list NumPy picks whole rows in the order you list them. That is the everyday case: pulling a batch of samples out of a feature matrix.

```python
grid = np.array([
    [ 0,  1,  2,  3],
    [10, 11, 12, 13],
    [20, 21, 22, 23],
])

print(grid[[2, 0]])
# [[20 21 22 23]
#  [ 0  1  2  3]]
```

Now things get more surprising. Fancy index the same array on both axes at the same time passing one index array for the rows and one for the columns.

```python
grid = np.array([
    [ 0,  1,  2,  3],
    [10, 11, 12, 13],
    [20, 21, 22, 23],
])

result = grid[[0, 1, 2], [0, 1, 2]]
print(result)   # [ 0 11 22]
```

If your mental model is select these rows and these columns you might expect a 3 by 3 grid back. That is not what happened. You got back a flat array of three values: `grid[0, 0]` then `grid[1, 1]` then `grid[2, 2]`. NumPy paired up the two index arrays position by position first entry with first entry second with second third with third exactly like the diagonal of the grid.

![Fancy Indexing on Multiple Axes at Once](../images/fancy-indexing/1785441815605-187164272.png)

*Two index arrays pair up position by position. This is the gotcha that surprises almost everyone the first time.*

> **The gotcha in one sentence**
> 
> `grid[rows, cols]` with two index arrays does not mean every row crossed with every column. It means pair element i of rows with element i of cols for every i. If the two arrays are not the same length and cannot be broadcast to the same length NumPy raises an IndexError instead of guessing what you meant.

---

### 4.1 Getting the Actual Cross Product With np.ix_

When what you actually want is a full submatrix every one of these rows crossed with every one of these columns reach for `np.ix_` instead of plugging the two index arrays straight in.

```python
grid = np.array([
    [ 0,  1,  2,  3],
    [10, 11, 12, 13],
    [20, 21, 22, 23],
])

rows = [0, 2]
cols = [1, 3]
submatrix = grid[np.ix_(rows, cols)]
print(submatrix)
# [[ 1  3]
#  [21 23]]
```

![Getting the Actual Cross Product With np.ix_](../images/fancy-indexing/1785441815605-144350342.png)

*np.ix_ reshapes the two index arrays so they broadcast into the full cross product grid instead of pairing positionally.*

`np.ix_` reshapes your row list into a column shape and your column list into a row shape behind the scenes so ordinary broadcasting rules stretch them into a full grid automatically. The result is exactly the 2 by 2 submatrix formed by rows 0 and 2 crossed with columns 1 and 3. That is almost always the thing people actually meant when they first tried `grid[rows, cols]` and got surprised.

| Expression | What you get |
|---|---|
| grid[[0, 2], [1, 3]] | Two single values paired positionally: grid[0, 1] which is 1 and grid[2, 3] which is 23 so [ 1 23] |
| grid[np.ix_([0, 2], [1, 3])] | A full 2 by 2 submatrix with every listed row crossed with every listed column |

---

## 5. Combining Fancy Indexing With a Slice

You are not limited to fancy indexing every axis at once. It is completely normal and very common to fancy index one axis and use a plain slice on another axis in the same expression.

```python
grid = np.array([
    [ 0,  1,  2,  3],
    [10, 11, 12, 13],
    [20, 21, 22, 23],
])

result = grid[[0, 2], 1:3]
print(result)
# [[ 1  2]
#  [21 22]]
```

![Combining Fancy Indexing With a Slice](../images/fancy-indexing/1785441815605-505359476.png)

*Mix and match freely: fancy index the axis where you need arbitrary picks slice the axis where a contiguous range is enough.*

Here rows 0 and 2 were picked explicitly with a list in that exact order while columns 1 and 2 came from an ordinary slice. The result keeps the shape you would expect two rows because the row list had two entries two columns because the slice covered two columns.

---

## 6. Worked Example: Shuffling a Dataset

One of the most common places fancy indexing shows up in real machine learning code is shuffling a dataset before training or before splitting it into train and test sets. You almost never want to shuffle the feature array and the label array separately because that would scramble which label belongs to which row of features. Fancy indexing with one shared permutation solves this cleanly.

---

### 6.1 Generating a Random Permutation of Indices

A random permutation is a random reordering of the integers from 0 up to n exclusive. Modern NumPy code creates a random generator with `np.random.default_rng` and calls its `permutation` method. That reordering is exactly the kind of index list fancy indexing was built for. The next lesson on the random module covers generators and seeds in full. You will also see the older `np.random.permutation(n)` in a lot of existing code and it does the same job.

```python
rng = np.random.default_rng(42)   # fixed seed so the result is reproducible
num_rows = 6
perm = rng.permutation(num_rows)
print(perm)   # [3 2 5 4 1 0], a different seed gives a different order
```

![Generating a Random Permutation of Indices](../images/fancy-indexing/1785441815605-30898408.png)

*np.random.permutation gives you a random reordering of positions 0 through n minus 1 ready to feed straight into fancy indexing.*

Without a seed you get a different random ordering on every run. With a fixed seed you get the same ordering every time which is what you want when you need to reproduce an experiment. Either way the result is just an array of integers the same kind of index list you have been using throughout this whole lesson.

---

### 6.2 Applying the Same Permutation to Features and Labels

The trick that makes this pattern so useful is applying the exact same permutation array to both the feature matrix and the label array using fancy indexing on each one separately.

```python
features = np.array([
    [1.0, 2.0],
    [3.0, 4.0],
    [5.0, 6.0],
    [7.0, 8.0],
    [9.0, 10.0],
    [11.0, 12.0],
])
labels = np.array([0, 1, 0, 1, 0, 1])

rng = np.random.default_rng(0)
perm = rng.permutation(len(features))
print(perm)               # [3 2 5 4 0 1]

shuffled_features = features[perm]
shuffled_labels = labels[perm]

print(shuffled_features[0], shuffled_labels[0])   # [7. 8.] 1, still row 3 and label 3 together
# shuffled_features[i] still belongs to shuffled_labels[i], for every i
```

![Applying the Same Permutation to Features and Labels](../images/fancy-indexing/1785441815605-745884564.png)

*One permutation applied twice. Because both arrays are indexed with the exact same list row i of features still matches label i after the shuffle.*

Because `perm` is applied to both arrays row 0 of `shuffled_features` and entry 0 of `shuffled_labels` still describe the same original training example they just moved to a new position together. This is the whole reason fancy indexing not two independent random shuffles is the correct way to shuffle paired data.

> **Remember: this makes a copy**
> 
> shuffled_features and shuffled_labels are brand new arrays independent of features and labels. That is usually exactly what you want before training but it does mean you are holding two copies of your data in memory at once worth keeping in mind for very large datasets.

---

## 7. Fancy Indexing Slicing and Boolean Masking Side by Side

You now have all three ways of pulling values out of a NumPy array. Here is how they stack up against each other.

![Fancy Indexing Slicing and Boolean Masking Side by Side](../images/fancy-indexing/1785441815606-552809740.png)

*Three tools three different jobs: a contiguous view a condition based copy or an arbitrarily ordered and repeatable copy.*

| Technique | How you select | View or copy | Order and repeats |
|---|---|---|---|
| Basic slicing | A start stop and step like arr[2:9:1] | View | Evenly spaced at one step in original or reversed order |
| Boolean masking | A True or False array the same shape as arr | Copy | Keeps original relative order no repeats |
| Fancy indexing | An array or list of explicit integer positions | Copy | Any order repeats allowed any length |

- Reach for a slice when you want a contiguous chunk and want to be able to mutate the original through it.
- Reach for a boolean mask when you are selecting by a condition like every value above a threshold.
- Reach for fancy indexing when you need specific positions in a specific order possibly with repeats like a shuffled dataset or a hand picked batch of ids.

---

### 7.1 Quick Recap

1. Fancy indexing means indexing with an array or list of explicit integer positions instead of a slice or single index.
2. It always returns a copy never a view no matter what indices you pass.
3. It can repeat and reorder elements freely unlike a slice which must move at one fixed step in order.
4. Two index arrays used together pair up positionally they do not form a cross product grid use np.ix_ when you actually want the grid.
5. You can combine a fancy index on one axis with a plain slice on another axis in the same expression.
6. Shuffling a dataset by generating one random permutation and fancy indexing both features and labels with it is a core everyday ML data prep pattern.
7. With repeated indices plain assignment keeps the last write and += counts each index once; use np.add.at when every occurrence must count.

