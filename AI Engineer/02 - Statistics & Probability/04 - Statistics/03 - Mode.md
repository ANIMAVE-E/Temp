# Mode

*AI Engineer › Statistics & Probability › Statistics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/mode

The mode is the value that appears most often in a dataset. It is the only one of the three classic measures of central tendency (mean median and mode) that works just as well on categories like colours or brand names as it does on numbers.

![Overview of the mode](../images/mode/1785178600799-421376912.png)

*The core ideas this lesson connects together*

---

## 1. What the Mode Represents

The mode is simply the most frequently occurring value in a dataset. Unlike the mean and median covered in the previous two lessons the mode makes no assumption that the underlying values can be added sorted or averaged at all it only needs to know when two values are the same or different.

```python
from scipy import stats
data = [3, 7, 3, 2, 3, 9, 7]
result = stats.mode(data)
print(result.mode, result.count)   # 3 3 : the value 3 appears 3 times, more than any other value
```

This makes mode the most permissive of the three central tendency measures it can be computed on literally any data type that supports an equality check numbers strings colors or product categories alike.

The word itself comes from the French phrase à la mode meaning in fashion. The mode is whatever value is most in fashion within the dataset.

---

## 2. The Mode Works on Non-Numeric Data

Because the mode only counts occurrences it can be computed for purely categorical data where the mean and median are not even mathematically defined. A list of favorite colors has no meaningful average but it absolutely has a most common answer.

```python
colors = ["blue", "red", "blue", "green", "blue", "red"]
from collections import Counter
most_common = Counter(colors).most_common(1)
print(most_common)   # [('blue', 3)]
```

> **A concrete example**
> 
> Asking for the average colour of the shirts in a shop makes no sense. Asking for the most common shirt colour (the mode) gives a clear and useful answer for deciding what to restock.

This categorical friendliness is exactly why exploratory data analysis on a new dataset almost always starts with a mode or value count check on every categorical column well before any numeric summary statistics are computed.

---

## 3. A Dataset Can Have More Than One Mode

When two or more values tie for the highest frequency a dataset is called bimodal with exactly two modes or multimodal more generally with several. This is a genuine valid outcome not an error and it often signals that a dataset actually contains two or more distinct underlying groups mixed together.

```python
data = [1, 2, 2, 3, 3, 4]   # both 2 and 3 appear twice, tied for most frequent
from collections import Counter
counts = Counter(data)
max_count = max(counts.values())
modes = [val for val, cnt in counts.items() if cnt == max_count]
print(modes)   # [2, 3], a bimodal dataset
```

> **A concrete example**
> 
> Customer ages at a store selling both baby products and retirement planning services might cluster around 28 and around 65 a bimodal pattern that a single mean or median would blend into a meaningless middle value near 45 while the two modes correctly reveal the two distinct customer groups.

Some functions return only one value when there is a tie and silently hide the other mode. scipy.stats.mode returns the smallest tied value and Python's statistics.mode returns the first one it meets. pandas Series.mode and statistics.multimode return every tied value. Counting directly with Counter as shown here makes the tie visible.

Bimodal and multimodal datasets are common enough in real data that spotting them early rather than blindly summarizing with a single mean is a genuinely important exploratory data analysis skill.

---

## 4. When Every Value Appears Once

If every value in a dataset appears the same number of times there is no meaningful mode. Depending on convention you can say there is no mode or that every value is a mode. Libraries do not agree here either. scipy.stats.mode returns the smallest value while pandas Series.mode and statistics.multimode return all of them. Check what your function does before relying on its output for a dataset that might have no clear winner.

> **A concrete example**
> 
> Rolling a fair die 6 times and getting each face exactly once produces a dataset with no meaningful mode at all every value is equally frequent and reporting any single one of them as the mode would be misleading.

This edge case is rare in large real world datasets since large samples almost always produce at least some difference in frequency but it is worth knowing about when working with very small datasets where ties are far more likely.

---

## 5. Mode Versus Mean and Median at a Glance

| Measure | Works on categories? | Sensitive to outliers? | Can have multiple values? |
|---|---|---|---|
| Mean | no numeric only | yes highly sensitive | no always exactly one value |
| Median | only ordered categories like ratings | no robust | no always exactly one value |
| Mode | yes any category works | no counts frequency only | yes can be bimodal or multimodal |

This table is worth revisiting whenever deciding which single number should represent a new dataset the right choice depends entirely on whether the data is categorical whether outliers are a concern and whether more than one typical value genuinely exists.

None of the three measures is universally superior a well rounded data summary usually reports whichever combination of mean median and mode best matches the type and shape of the data at hand.

---

## 6. Mode of a Discrete Probability Distribution

The mode concept extends naturally to a probability mass function covered in the discrete random variables lesson where the mode is simply the outcome with the highest assigned probability the tallest bar on a PMF bar chart.

```python
outcomes = [1, 2, 3, 4, 5, 6]
probabilities = [0.1, 0.1, 0.4, 0.1, 0.1, 0.2]
mode_outcome = outcomes[probabilities.index(max(probabilities))]
print(mode_outcome)   # 3, the outcome with the single highest probability
```

For a classification model the predicted class is exactly this kind of mode whichever output category the model assigns the highest probability to becomes the single predicted label.

So the predicted class from a softmax output and the mode of a frequency count do the same job. Both pick out the single most likely outcome from a set of competing possibilities.

---

## 7. Mode in AI Practice

- Imputing missing values in a categorical feature column a customer country or a product category commonly fills gaps with the mode the single most common category rather than an average that would not make sense for categories.
- Majority vote ensembling combines several model predictions by taking the mode of their outputs. The original random forest uses this hard vote. Note that scikit-learn's RandomForestClassifier actually averages the trees' predicted probabilities (a soft vote) and then picks the class with the highest average.
- Analyzing the most frequent word token or error type in a dataset is a direct application of the mode often the very first exploratory step before building a text or log analysis pipeline.

These use cases share a common thread whenever the underlying values are counted rather than measured categories votes or predicted labels the mode is almost always the natural way to summarize them into a single answer.

Recommendation systems sometimes fall back on the overall most popular item the mode across all user interactions as a safe default recommendation whenever not enough is known yet about a brand new user.

---

## 8. Finding the Mode of Continuous Data by Binning

Individual continuous measurements like heights or reaction times rarely repeat exactly so computing a raw mode on them usually returns a meaningless answer whichever value happened to be measured twice by coincidence. The standard fix is binning grouping nearby values into ranges first then finding which bin has the most values in it called the modal bin or modal class.

```python
import numpy as np
rng = np.random.default_rng(0)
data = rng.normal(loc=50, scale=5, size=1000)
counts, bin_edges = np.histogram(data, bins=20)
modal_bin_index = np.argmax(counts)
print(round(bin_edges[modal_bin_index], 2), round(bin_edges[modal_bin_index + 1], 2))   # the edges of the bin with the most values
```

Choosing the number of bins matters here too few bins blur real structure together too many bins fragment the data so much that no single bin stands out clearly a tradeoff worth experimenting with on any new dataset.

This binned modal class is often reported alongside the mean and median for continuous data specifically because it can reveal a genuine cluster of typical values that neither the mean nor the median communicate on their own.

---

## 9. Unimodal Bimodal and Multimodal Shapes

A dataset with exactly one clear peak is called unimodal the shape most statistical tools and formulas including the empirical rule from the standard deviation lesson implicitly assume. A dataset with two or more distinct peaks is bimodal or multimodal and applying single-peak assumptions to it such as describing it with just one mean and standard deviation can produce a badly misleading summary.

> **A concrete example**
> 
> A histogram of website session durations that shows one peak near 30 seconds quick bounces and a second peak near 10 minutes engaged visitors is bimodal and a single average session duration would land somewhere in between describing neither group accurately.

Plotting a histogram is usually the fastest way to spot this shape visually before ever computing a formal mode or deciding whether a dataset needs to be split into separate groups for analysis.

Some clustering algorithms like Gaussian mixture models are specifically designed to detect and separate the individual peaks of a multimodal dataset automatically rather than requiring a human to spot the shape by eye first.

---

## 10. Mode Based Imputation Versus Alternatives

Filling in missing categorical values with the overall mode is the simplest imputation strategy fast and easy to explain but it always guesses the single most popular category regardless of what else is known about that particular row. More sophisticated approaches such as K nearest neighbor imputation instead look at similar rows and use their most common category often producing more accurate fills at the cost of extra computation.

```python
import pandas as pd
df = pd.DataFrame({"country": ["US", "US", None, "UK", "US", None]})
mode_value = df["country"].mode()[0]
df["country"] = df["country"].fillna(mode_value)
print(df)
```

Mode based imputation is a reasonable default when missing values are rare and the feature has one dominant category but it can meaningfully distort a model if a large fraction of values are missing since it artificially inflates the frequency of whatever the mode happens to be.

A reasonable middle ground many teams use in practice is a dedicated missing category explicitly labeling gaps as unknown rather than silently folding them into the mode preserving the information that a value was originally absent.

---

## 11. Weighted Mode

Just as the mean lesson introduced a weighted mean for when some observations should count more than others a weighted mode sums the weights attached to each category rather than simply counting occurrences and reports whichever category has the largest total weight. This matters when observations are not all equally important or reliable.

```python
votes = ["A", "B", "A", "C"]
weights = [1, 3, 1, 1]   # the single B vote counts triple
from collections import defaultdict
totals = defaultdict(float)
for v, w in zip(votes, weights):
    totals[v] += w
print(max(totals, key=totals.get))   # B wins despite fewer raw votes, due to its higher weight
```

Weighted votes like this show up in ensemble models where individual predictors are trusted to different degrees a more accurate model contributing more weight to the final combined prediction than a weaker one.

Setting every weight to exactly 1 recovers the plain unweighted mode exactly confirming the weighted version is a strict generalization of the ordinary mode rather than an unrelated calculation.

---

## 12. A Worked Example

A support team logs the category of each incoming ticket for one day: billing billing technical billing shipping technical billing technical technical. Find the mode.

```python
tickets = ["billing", "billing", "technical", "billing", "shipping", "technical", "billing", "technical", "technical"]
from collections import Counter
counts = Counter(tickets)
print(counts)              # Counter({'billing': 4, 'technical': 4, 'shipping': 1})
max_count = max(counts.values())
modes = [k for k, v in counts.items() if v == max_count]
print(modes)                # ['billing', 'technical'], a bimodal result
```

| Category | Count |
|---|---|
| billing | 4 |
| technical | 4 |
| shipping | 1 |

Both billing and technical tie at 4 tickets each making this a genuinely bimodal dataset worth reporting as two co-leading categories rather than arbitrarily picking one.

A support manager reading this result would correctly conclude that both billing and technical issues need equal staffing attention that day rather than assuming one category alone dominates.

Ticket category data like this is exactly the kind of categorical dataset where the mean and median from the previous two lessons simply do not apply making the mode the only one of the three central tendency measures capable of summarizing it at all.

---

## 13. Common Mistakes

- Assuming a dataset always has exactly one mode as sections 3 and 4 show ties and no-clear-winner cases are both common and valid.
- Computing the mode on continuous numeric data without first binning it since individual continuous values rarely repeat exactly the raw mode is often meaningless until the data is grouped into ranges first.
- Reporting only one of several tied modes without noting the tie silently hiding a bimodal or multimodal structure that could be genuinely important to the analysis.
- Assuming the mode is always the best summary statistic for numeric data with a clear center and no ties the mean or median from the previous two lessons is usually far more informative.

A related trap worth naming directly: applying mode based imputation to a feature with dozens of roughly equally common categories where the mode barely represents anything typical a placeholder category or a more sophisticated imputation method is usually a better choice there.

Another subtle trap: treating a numerically encoded category such as a zip code or a product ID stored as an integer as if it were a measurable quantity computing a mean or median on it produces a number that has no meaningful interpretation at all.

---

## 14. Practice: Find the Mode

A survey asks respondents their preferred programming language: python python javascript python java javascript python. Find the mode using the Counter approach from this lesson.

```python
languages = ["python", "python", "javascript", "python", "java", "javascript", "python"]
from collections import Counter
print(Counter(languages).most_common(1))   # [('python', 4)]
```

Now add two more python responses and one more javascript response to the same list then recompute the mode and check whether python still leads or a tie has formed.

Try running this exact check before and after the additional responses are added confirming for yourself whether the leading answer changes or a tie forms exactly the kind of quick sanity check worth building as a habit.

---

## Key Takeaway

The mode is the most frequently occurring value in a dataset the only central tendency measure that works on categorical data and the only one that can validly return more than one answer when frequencies tie. It complements the mean and median rather than replacing them each measure answers a genuinely different question about where the center of a dataset lies.

Checking for multiple modes using the shape classification from section 9 is a quick high value habit before summarizing any new dataset with a single number since a bimodal dataset often hides two genuinely different populations worth analyzing separately.

The percentiles lesson immediately ahead introduces a fourth way to describe a dataset not by its center but by its position setting up the quartiles and interquartile range used throughout outlier detection and robust scaling.

