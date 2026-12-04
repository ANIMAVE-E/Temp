# Histogram

*AI Engineer › Data Cleaning & Data Visualization › Matplotlib* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/histogram

The previous lesson covered the scatter plot showing the relationship between two variables. This lesson covers the histogram a chart type for a single numeric variable revealing how its many individual values are actually spread out and distributed.

![A single numeric variable with many individual values grouped by a histogram into bins with counts resulting in the overall shape of how the values are distributed becoming visible](../images/histogram/1785928293864-622047708.png)

*This is exactly what a histogram does: grouping many individual values into bins revealing the overall shape of how they're distributed.*

---

## 1. Introduction

### 1.1 What is it?

A histogram groups a single numeric variable's values into bins (equal width by default) and counts how many values fall into each bin. The bar heights reveal the overall shape of the distribution.

### 1.2 Why does it exist?

A histogram exists because knowing the average of a variable alone doesn't reveal whether most values cluster tightly around it spread widely or form two separate groups entirely.

### 1.3 Why should you learn it?

This builds directly on the scatter plot covered in the previous lesson shifting from a relationship between two variables to understanding the shape of just one.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Knowing the average height of a group of people doesn't tell you whether everyone is close to that average or whether there's a wide mix of very short and very tall people. A histogram reveals exactly that shape for any numeric variable.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team knew their average order value but had no idea whether most customers spent close to that amount or whether a few huge orders were skewing the average. A histogram revealed most orders were actually much smaller than the average suggested.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The scatter plot covered in the previous lesson reveals a relationship between two variables. A histogram instead reveals the internal shape and spread of just one variable's values on their own.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Bin | A range of values grouped together and counted as one bar |
| Frequency | The count of values falling into a specific bin |
| Distribution shape | The overall pattern formed by the bars like symmetric or skewed |

### 3.2 Fundamental principles

A scatter plot covered previously shows the relationship between two variables. A histogram instead shows how one single variable's values are spread out.

![Scatter plot covered previously showing the relationship between two variables compared with histogram showing how one single variable values are spread out](../images/histogram/1785928296131-975572117.png)

*This comparison shows exactly what makes a histogram different: one variable's internal spread not a relationship between two.*

### 3.3 Important components

- Bins which are ranges of values that divide the full range and are equal width by default.
- Frequency which counts how many values fall into each bin.
- The resulting shape which reveals where values concentrate and how far they spread.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take a single numeric variable's full set of values.
> - Divide the value range into equal-width bins.
> - Count how many values fall into each bin.
> - Bar heights reveal the overall shape of the distribution.

### 4.2 Internal processing

ax.hist uses numpy.histogram to compute the bin edges and counts and then draws one bar per bin. It returns the counts and the edges and the drawn patches so you can print the exact numbers. Each bin includes its left edge and excludes its right edge except the last bin which includes both. With bins as an integer the range from the minimum to the maximum is split into that many equal bins. You can also pass a list of edges or a rule name such as "auto". With density=True the bars are rescaled so their total area is 1 which lets you compare groups of different sizes.

![Taking a single numeric variable full set of values dividing the value range into equal-width bins counting how many values fall into each bin bar heights revealing the overall shape of the distribution](../images/histogram/1785928298264-24798319.png)

*This flow is exactly the practical process behind revealing how a single variable's values are actually distributed.*

### 4.3 Data flow

Three distribution shapes come up again and again. A normal distribution is a symmetric bell shape. A skewed distribution has most values bunched on one side with a long tail on the other as with incomes or order values. A bimodal distribution has two separate peaks which often means two different groups are mixed together.

![Common distribution shapes including normal a symmetric bell-shaped curve skewed values bunched toward one side and bimodal two separate peaks instead of one](../images/histogram/1785928300261-200585341.png)

*Recognizing these shapes together is exactly what a developer needs to interpret a histogram correctly.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An analysis needing to understand how a single variable's values are spread divides the value range into bins and counts each value into one. Bar heights per bin reveal the distribution's overall shape communicating concentration spread and shape clearly to the viewer.

![An analysis needing to understand how a single variable values are spread value range divided into bins and each value counted into one bar heights per bin revealing the distribution overall shape concentration spread and shape of the values communicated clearly to the viewer](../images/histogram/1785928301915-268577152.png)

*This end-to-end view is exactly how a histogram fits into a real analysis needing to understand a single variable's distribution.*

### 5.2 Component interaction

- The next lesson covers pie chart showing how parts contribute to a whole.
- This builds directly on the scatter plot covered in the previous lesson.
- It also connects to distribution analysis covered later in this category that builds heavily on histograms for understanding data shape.

### 5.3 Scalability considerations

A histogram summarizes even a very large number of individual values efficiently into a small fixed number of bins scaling well regardless of dataset size.

### 5.4 Where it fits in production

Production analytics tools use histograms during exploratory analysis and quality checks quickly revealing whether a variable's distribution looks as expected.

---

## 6. Examples

### 6.1 Beginner example

Twenty students took a class test. Fixed edges of 30 then 40 and so on up to 100 make each bar cover exactly ten marks. np.histogram returns the same counts that the chart draws so you can print them as a text histogram.

```python
import numpy as np
import matplotlib.pyplot as plt

scores = [34, 45, 52, 55, 58, 61, 63, 64, 66, 67, 68, 70, 71, 72, 74, 75, 78, 81, 85, 92]
edges = list(range(30, 101, 10))

counts, _ = np.histogram(scores, bins=edges)
for low, count in zip(edges, counts):
    print(f"{low}-{low + 10}: {'#' * count}")

fig, ax = plt.subplots()
ax.hist(scores, bins=edges, edgecolor="white")
ax.set_title("Class test scores")
ax.set_xlabel("Score")
ax.set_ylabel("Number of students")
fig.savefig("scores_hist.png")

```

```text
30-40: #
40-50: #
50-60: ###
60-70: ######
70-80: ######
80-90: ##
90-100: #

```

The value 70 falls in the 70 to 80 bin because each bin includes its left edge. The shape is roughly a bell centred in the 60s and 70s.

### 6.2 Intermediate example

Real order values are skewed and a few huge bulk orders can squash every normal order into the first one or two bars. Here 1000 orders include 20 bulk orders. The common 1.5 times IQR rule marks very large values and bins="auto" lets numpy choose a bin count for the rest.

```python
import numpy as np
import matplotlib.pyplot as plt

rng = np.random.default_rng(7)
orders = np.concatenate([rng.normal(450, 120, 980).clip(50), rng.uniform(5000, 20000, 20)])

q1, q3 = np.percentile(orders, [25, 75])
limit = q3 + 1.5 * (q3 - q1)
typical = orders[orders <= limit]

print(f"{'All orders:':<18}n={len(orders)} mean={orders.mean():.0f} median={np.median(orders):.0f}")
print(f"{'Without outliers:':<18}n={len(typical)} mean={typical.mean():.0f} median={np.median(typical):.0f}")
print(f"Square root rule bins: {int(np.sqrt(len(typical)))} | numpy auto bins: {len(np.histogram_bin_edges(typical, bins='auto')) - 1}")

fig, (raw, clean) = plt.subplots(1, 2, figsize=(11, 4))
raw.hist(orders, bins=30, edgecolor="white")
raw.set_title("All orders")
clean.hist(typical, bins="auto", edgecolor="white")
clean.set_title("Orders up to the 1.5 IQR limit")
for ax in (raw, clean):
    ax.set_xlabel("Order value (INR)")
    ax.set_ylabel("Number of orders")
fig.tight_layout()
fig.savefig("orders_hist.png")

```

```text
All orders:       n=1000 mean=656 median=443
Without outliers: n=980 mean=441 median=442
Square root rule bins: 31 | numpy auto bins: 24

```

Twenty bulk orders pull the mean up from 441 to 656 while the median barely moves. The left chart squeezes almost every order into the first two bars followed by a long nearly empty tail. The right chart shows the real bell shape of normal orders.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support platform builds a histogram of ticket resolution times discovering most tickets resolve quickly while a small meaningful tail takes far longer informing where to focus process improvements.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a reusable histogram function that also returns the counts and edges.

```python
import matplotlib.pyplot as plt


def build_histogram(values, bins, title):
    fig, ax = plt.subplots()
    counts, edges, _ = ax.hist(values, bins=bins, color="#2563EB", edgecolor="white")
    ax.set_title(title)
    ax.set_xlabel("Order Value (INR)")
    ax.set_ylabel("Frequency")
    return fig, counts, edges


if __name__ == "__main__":
    order_values = [20, 25, 22, 30, 28, 45, 60, 24, 26, 29, 31, 200]

    fig, counts, edges = build_histogram(order_values, bins=6, title="Distribution of Order Values")
    fig.savefig("histogram.png")
    plt.close(fig)
    print("Bin edges:", [int(e) for e in edges])
    print("Counts:   ", [int(c) for c in counts])

```

```text
Bin edges: [20, 50, 80, 110, 140, 170, 200]
Counts:    [10, 1, 0, 0, 0, 1]

```

### 7.2 Code explanation

- hist splits the range from 20 to 200 into six equal bins of width 30 and counts the values in each.
- It returns the counts and the edges so the script can print the exact numbers behind the chart.
- edgecolor="white" draws a thin gap between bars so individual bins are easy to tell apart.
- The output shows ten of the twelve orders in the first bin and the single 200 order alone in the last bin. Most orders are small and one extreme value stretches the axis.

### 7.3 Best coding practices

- Experiment with different bin counts since too few or too many bins can hide or exaggerate the real shape of the distribution.
- Label the x-axis clearly with the actual variable being measured and the y-axis as frequency or count.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Matplotlib providing the core hist function used to build a histogram.
- Seaborn covered later in this category providing histplot which can add a smooth density curve with kde=True and kdeplot for the curve alone.

### 8.2 Frameworks

Statistical analysis libraries commonly use histograms as a first step in exploring a variable's distribution before further analysis.

### 8.3 Tools

Data profiling tools automatically generate histograms for every numeric column as part of a standard data summary.

### 8.4 When to use each

Use a histogram whenever you need to understand how a single numeric variable's values are spread concentrated or shaped.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A histogram reveals the shape of a distribution that a single average or median number would completely hide.
- It scales well summarizing even a huge number of individual values into one clear readable shape.

### 9.2 Drawbacks

- The chosen bin count can significantly change how the distribution appears sometimes misleadingly.
- A histogram loses the ability to identify any specific individual value once grouped into a bin.

### 9.3 Trade-offs

A histogram trades some loss of individual value precision for a genuinely clear view of a variable's overall shape.

### 9.4 Common mistakes

- Using a bin count so small or large that it hides or distorts the real underlying shape.
- Confusing a histogram that shows one numeric variable's spread with a bar chart that compares separate categories.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice experiments with a few different bin counts before settling on one that genuinely represents the underlying shape.

### 10.2 Optimization techniques

Use a data driven bin count as a starting point. The square root of the number of values is a simple rule and bins="auto" in numpy and Matplotlib picks between the Sturges and Freedman Diaconis rules for you.

### 10.3 Performance recommendations

Histograms stay cheap even for millions of values because only the counts are drawn. For very large data compute the counts once with np.histogram and draw them with ax.stairs. Pair the chart with summary numbers. Use the median and IQR for skewed data because the mean and standard deviation get pulled by the long tail.

---

## 11. Real Company Usage

### 11.1 Google

Facets Overview from Google's PAIR team shows a small histogram for every feature of a machine learning dataset so problems such as skew or missing values stand out.

### 11.2 TensorBoard

TensorBoard has a Histograms dashboard that shows how the distribution of model weights and activations changes over training steps.

### 11.3 Amazon

Amazon product pages show how many reviews gave each star rating. That breakdown is a histogram of a single variable with five bins.

### 11.4 ydata-profiling

The open source ydata-profiling library formerly called pandas-profiling builds a report with a histogram for every numeric column of a DataFrame.

### 11.5 Evidently AI

Evidently is an open source library for monitoring machine learning models. Its data drift reports compare the distribution of each feature in new data against a reference dataset.

### 11.6 Weights and Biases

Weights and Biases can log histograms of gradients and parameters during training so engineers can spot exploding or vanishing values early.

### 11.7 Production architecture

A typical production architecture generates histograms automatically during data quality checks quickly flagging when a variable's distribution shifts unexpectedly.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool generating a histogram from a sample numeric dataset.

### 12.2 Step-by-step implementation

1. Create a sample dataset with a numeric variable containing a range of values.
2. Write a function building a histogram from that data using Matplotlib.
3. Try at least two different bin counts and compare the resulting shapes.
4. Describe the distribution shape visible in the resulting chart.

### 12.3 Production-ready approach

A production-ready approach chooses bin count deliberately pairs the histogram with summary statistics and monitors for unexpected shifts over time.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a misleading histogram shape caused by a bin count that was too small or too large for the actual data.

### 13.2 Debugging techniques

When a histogram's shape seems suspicious try a few different bin counts to check whether the pattern holds consistently.

### 13.3 Monitoring

Monitor a key variable's distribution over time using histograms watching for an unexpected shift that could indicate a data or business change.

### 13.4 Logging

Log the bin count and value range used to generate each histogram supporting debugging of unexpected shape changes.

### 13.5 Security

Ensure a histogram of sensitive individual data like income is aggregated enough to avoid revealing any single person's exact value.

### 13.6 Cost optimization

A histogram efficiently summarizes a huge dataset into a small number of bins making it far cheaper to render than plotting every individual value.

---

## 14. Summary

### 14.1 Key takeaways

- A histogram groups a single variable's values into bins revealing the overall shape of its distribution.
- Normal skewed and bimodal are common distribution shapes to recognize.
- The chosen bin count significantly affects how the distribution appears.

### 14.2 Important points to remember

- Experiment with different bin counts before settling on one.
- Pair a histogram with summary statistics for a fuller picture.
- The next lesson covers pie chart showing how parts contribute to a whole.

### 14.3 Quick revision

A histogram groups a single variable's values into bins revealing the overall shape spread and concentration of the distribution. The next lesson covers pie chart showing how parts contribute to a whole.

