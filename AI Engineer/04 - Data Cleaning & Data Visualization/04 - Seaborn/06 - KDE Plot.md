# KDE Plot

*AI Engineer › Data Cleaning & Data Visualization › Seaborn* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/kde-plot

The previous lesson covered the count plot tallying category frequencies. This lesson covers the KDE plot a smoothed alternative to the histogram revealing a numeric variable's distribution shape as a continuous curve rather than blocky bars.

![A histogram blocky bin-dependent shape smoothed by a KDE plot into a continuous flowing curve resulting in the underlying distribution shape being visible without binning artifacts](../images/kde-plot/1785928977698-82646157.png)

*This is exactly what a KDE plot does: smoothing a distribution into a continuous curve revealing its shape without binning artifacts.*

---

## 1. Introduction

### 1.1 What is it?

A KDE plot short for kernel density estimate smooths a numeric variable's distribution into a continuous curve revealing its shape without the blocky bin-dependent appearance of a histogram.

### 1.2 Why does it exist?

A histogram's shape can change noticeably with the bin count and with where the bins start. A KDE plot has no bin edges so it gives a smoother view of the same data. It still has one smoothing choice of its own called the bandwidth.

### 1.3 Why should you learn it?

This builds directly on the histogram covered in the Matplotlib module offering a smoother often clearer alternative especially useful for comparing several distributions at once.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A smoothed weather forecast curve rather than a blocky bar for each individual hour gives a clearer sense of the overall trend. A KDE plot smooths a distribution's shape the same way revealing the underlying pattern more clearly.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's histogram of order values looked noticeably different depending on which bin count they chose which made it hard to trust the exact shape. A KDE plot gave a smoother view that did not depend on bin edges. They still compared two or three bandwidth settings before trusting it.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The count plot covered in the previous lesson tallies discrete categories. A KDE plot instead reveals the smooth continuous shape of a numeric variable's distribution complementing the histogram covered earlier in this category.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Kernel density estimate | A smoothed curve estimating the underlying distribution of values |
| Kernel | A small bell shaped curve placed on each data point. Seaborn uses a Gaussian kernel |
| Bandwidth | The width of each kernel which controls how smooth or detailed the curve is |
| bw_adjust | A multiplier on the default bandwidth in Seaborn |
| Density | The height of the curve. The total area under it is 1 so heights are not probabilities |

### 3.2 Fundamental principles

A histogram covered earlier shows blocky bars whose shape depends on bin count. A KDE plot instead shows a smooth continuous curve estimating the underlying distribution.

![Histogram covered earlier showing blocky bars whose shape depends on bin count compared with KDE plot showing a smooth continuous curve estimating the underlying distribution](../images/kde-plot/1785928981426-193042162.png)

*This comparison shows exactly what a KDE plot adds: a smoother less arbitrary view of the same underlying distribution shape.*

### 3.3 Important components

- The underlying values the same raw numeric data a histogram would also use.
- A smoothing method estimating a continuous curve from those discrete values.
- Bandwidth a setting controlling how smooth or detailed the resulting curve appears.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take a single numeric variable's full set of values.
> - Estimate a smooth curve fitting the overall density of values.
> - Draw that curve without relying on blocky binned bars.
> - The underlying distribution shape becomes visible more smoothly than a histogram.

### 4.2 Internal processing

Seaborn places a small bell shaped Gaussian curve called a kernel on top of every data point. Every kernel has the same width which is the bandwidth. Adding all the kernels and dividing by the number of points gives one smooth curve whose total area is 1. By default the bandwidth comes from Scott's rule: the data's standard deviation times n to the power minus one fifth. More data therefore gives a finer curve. bw_adjust multiplies that bandwidth so values below 1 show more detail and values above 1 smooth more. The height of the curve is a density and not a probability so it can go above 1 when values are tightly packed.

![Taking a single numeric variable full set of values estimating a smooth curve fitting the overall density of values drawing that curve without relying on blocky binned bars underlying distribution shape becoming visible more smoothly than a histogram](../images/kde-plot/1785928983232-947830539.png)

*This flow is exactly the practical process behind revealing a distribution's shape smoothly with a KDE plot.*

### 4.3 Data flow

Three uses are most common. You can overlay several distributions on one chart to compare their shapes. You can view a distribution's shape without depending on bin edges. You can also pair a KDE curve with a histogram to see both the raw counts and the smooth shape.

![Common KDE plot use cases including comparing several distributions overlaid on one chart revealing a distribution shape without bin-count sensitivity and pairing with a histogram for both detail and smooth shape](../images/kde-plot/1785928985159-454020109.png)

*Recognizing these use cases together is exactly what a developer needs to see where a KDE plot helps.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An analysis that needs a smooth view of a variable's distribution estimates a density curve from the full set of values. The curve does not depend on a bin count so the shape of the distribution reaches the viewer smoothly and clearly.

![An analysis needing a smooth view of a variable distribution shape density curve estimated smoothly from the full set of values curve drawn without depending on an arbitrary bin count distribution shape communicated smoothly and clearly to the viewer](../images/kde-plot/1785928986876-723442584.png)

*This end-to-end view is exactly how a KDE plot fits into a real analysis needing a smooth view of a distribution's shape.*

### 5.2 Component interaction

- The next lesson covers the violin plot which combines a KDE shape with a box plot summary.
- This builds directly on the histogram covered in the Matplotlib module and follows the count plot from the previous lesson which handled categories instead of numbers.
- Distribution analysis in the Statistical Visualization module later in this category relies on both histograms and KDE plots for understanding data shape.

### 5.3 Scalability considerations

A KDE plot handles a large number of underlying values efficiently producing one smooth curve regardless of how many individual points contributed to it.

### 5.4 Where it fits in production

Production analytics use KDE plots for comparing distribution shapes across several groups overlaid on the same chart something a histogram handles less gracefully.

---

## 6. Examples

### 6.1 Beginner example

Building KDE curves for a bimodal set of test scores at three bandwidth settings. A small bw_adjust follows the data closely and a large one smooths the two peaks into one. The code counts the peaks in each curve to show this.

```python
import numpy as np
import seaborn as sns
import matplotlib.pyplot as plt

rng = np.random.default_rng(7)
scores = np.concatenate([rng.normal(45, 6, 150), rng.normal(75, 6, 150)])

fig, ax = plt.subplots()
for adjust in [0.3, 1, 3]:
    sns.kdeplot(x=scores, bw_adjust=adjust, ax=ax, label=f"bw_adjust={adjust}")
ax.set_xlabel("Test score")
ax.legend()
fig.savefig("bandwidth_compare.png")
plt.close(fig)

for line, adjust in zip(ax.lines, [0.3, 1, 3]):
    y = line.get_ydata()
    peaks = int(np.sum((y[1:-1] > y[:-2]) & (y[1:-1] > y[2:])))
    print(f"bw_adjust={adjust}: {peaks} peak(s)")

```

Output:

```text
bw_adjust=0.3: 2 peak(s)
bw_adjust=1: 2 peak(s)
bw_adjust=3: 1 peak(s)

```

### 6.2 Intermediate example

Overlaying session length curves for 900 free users and 100 paid users with hue. By default common_norm=True scales the curves so their areas add up to 1 across all groups. The small paid group then looks tiny even though its shape is the interesting part. common_norm=False gives each group its own area of 1 so the shapes can be compared directly.

```python
import numpy as np
import pandas as pd
import seaborn as sns
import matplotlib.pyplot as plt

rng = np.random.default_rng(1)
sessions = pd.DataFrame({
    "minutes": np.concatenate([rng.gamma(2.0, 4.0, 900), rng.gamma(6.0, 4.0, 100)]),
    "segment": ["free"] * 900 + ["paid"] * 100,
})

fig, (shared, separate) = plt.subplots(1, 2, figsize=(10, 4), sharey=True)
sns.kdeplot(data=sessions, x="minutes", hue="segment", ax=shared)
sns.kdeplot(data=sessions, x="minutes", hue="segment", common_norm=False, ax=separate)
shared.set_title("common_norm=True (default)")
separate.set_title("common_norm=False")
fig.savefig("segments_kde.png")
plt.close(fig)

for name, ax in [("default", shared), ("separate", separate)]:
    areas = [round(float(np.trapezoid(line.get_ydata(), line.get_xdata())), 2) for line in ax.lines]
    print(name, "area under each curve:", sorted(areas))

```

Output:

```text
default area under each curve: [0.1, 0.9]
separate area under each curve: [1.0, 1.0]

```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A product analytics team overlays KDE plots of session duration for two user segments with common_norm=False. The curves reveal that one segment has a distinctly bimodal pattern of very short and very long sessions which an average would have hidden.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete function that builds a filled Seaborn KDE plot and then checks the same estimate with SciPy's gaussian_kde which Seaborn uses underneath.

```python
import numpy as np
import seaborn as sns
import matplotlib.pyplot as plt
from scipy.stats import gaussian_kde


def build_kde_plot(values, title):
    fig, ax = plt.subplots()
    sns.kdeplot(x=values, ax=ax, color="#2563EB", fill=True)
    ax.set_title(title)
    ax.set_xlabel("Order Value (Rs)")
    ax.set_ylabel("Density")
    return fig


if __name__ == "__main__":
    order_values = [20, 25, 22, 30, 28, 45, 60, 24, 26, 29, 31]

    fig = build_kde_plot(order_values, "Smoothed Distribution of Order Values")
    fig.savefig("kde_plot.png")
    plt.close(fig)

    kde = gaussian_kde(order_values)
    grid = np.linspace(0, 100, 2001)
    density = kde(grid)
    print("Scott factor:", round(kde.factor, 3))
    print("peak near Rs", round(float(grid[density.argmax()]), 1))
    print("area under curve:", round(float(np.trapezoid(density, grid)), 3))

```

Output:

```text
Scott factor: 0.619
peak near Rs 26.4
area under curve: 1.0

```

### 7.2 Code explanation

- kdeplot estimates a smooth density curve directly from the raw list of values without any binning.
- fill=True shades the area under the curve making the shape easier to read.
- gaussian_kde uses Scott's rule by default. With 11 values the factor is 11 to the power minus 0.2 which is about 0.619 times the data's standard deviation.
- The peak sits near Rs 26 where most orders cluster and the area under the curve comes out as 1 as every density should.

### 7.3 Best coding practices

- Pair a KDE plot with a histogram when both fine detail and a smooth overall shape matter. sns.histplot(kde=True) draws both in one call.
- Adjust bw_adjust deliberately if the default smoothing hides or exaggerates a real pattern in the data.
- Use cut=0 or clip=(0, None) for values that cannot be negative such as prices and durations because by default the curve extends 3 bandwidths past the data.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Seaborn providing kdeplot and histplot(kde=True) which overlays a KDE curve on a histogram.
- SciPy providing scipy.stats.gaussian_kde which Seaborn uses to compute the estimate.
- scikit-learn providing KernelDensity for using density estimates inside ML code such as anomaly scoring.

### 8.2 Frameworks

Statistical analysis workflows commonly pair histograms and KDE plots together for a fuller picture of a distribution.

### 8.3 Tools

Exploratory data analysis notebooks commonly generate KDE plots as a standard step when first examining a new numeric variable.

### 8.4 When to use each

Use a KDE plot when comparing several distributions overlaid together or when bin-count sensitivity is a genuine concern and a histogram for detailed exact frequency counts.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A KDE plot reveals a distribution's shape without the arbitrary appearance changes a histogram's bin count can cause.
- It overlays cleanly for comparing multiple distributions on the same chart.

### 9.2 Drawbacks

- The chosen bandwidth can smooth away or exaggerate genuine detail similar to how bin count affects a histogram.
- A KDE plot can show density in regions with no actual underlying data since it's an estimate not the raw counts.

### 9.3 Trade-offs

A KDE plot trades some direct connection to exact raw counts for a smoother often clearer view of the underlying distribution shape.

### 9.4 Common mistakes

- Treating a KDE plot's smooth curve as an exact frequency count rather than a smoothed estimate.
- Not adjusting bandwidth when the default smoothing clearly hides or distorts a genuine pattern.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice pairs KDE plots with histograms for a fuller view and adjusts bandwidth deliberately when the default smoothing seems misleading.

### 10.2 Optimization techniques

Overlay KDE plots for multiple groups on the same axes when comparing distribution shapes is the primary goal.

### 10.3 Performance recommendations

Test a couple of different bandwidth settings before finalizing a KDE plot confirming the shape reflects the underlying data.

---

## 11. Real Company Usage

### 11.1 Where KDE comes from

Kernel density estimation comes from statistics papers by Murray Rosenblatt in 1956 and Emanuel Parzen in 1962. It is still sometimes called the Parzen Rosenblatt window method.

### 11.2 Built into data tools

pandas offers Series.plot.kde which calls SciPy underneath. scikit-learn offers KernelDensity which can score new points by their estimated density and so flag rare points as anomalies.

### 11.3 Comparing model score distributions

ML engineers often overlay KDE curves of a classifier's predicted probabilities for the positive class and the negative class. Little overlap between the two curves means the model separates the classes well.

### 11.4 Product analytics

Analytics teams overlay session length or order value curves for different user segments. Shape differences such as a second peak show up clearly where an average would hide them.

### 11.5 Production architecture

A typical production architecture uses KDE plots for distribution comparison across groups in analytics dashboards complementing histograms for a fuller picture.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool generating and comparing KDE plots for two sample groups.

### 12.2 Step-by-step implementation

1. Create two sample groups of numeric data with slightly different distributions.
2. Write a function overlaying both groups' KDE plots on the same chart.
3. Compare the resulting shapes to see how the groups differ.
4. Discuss how you would decide on an appropriate bandwidth.

### 12.3 Production-ready approach

A production-ready approach pairs KDE plots with histograms tests bandwidth choices deliberately and overlays groups for direct comparison.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a misleadingly smooth KDE plot caused by a bandwidth that is too wide for the data. Another is a curve that shows density below zero for prices or durations because the default cut=3 extends past the data. A third appears with hue: the default common_norm=True makes a small group's curve look almost flat.

### 13.2 Debugging techniques

When a KDE plot's shape seems suspiciously smooth compare it against a histogram of the same data and try bw_adjust values such as 0.5 and 2. When grouped curves look oddly sized check the common_norm setting.

### 13.3 Monitoring

Monitor a key variable's KDE-estimated shape over time watching for a meaningful change in the underlying distribution.

### 13.4 Logging

Log the bandwidth setting used to generate each KDE plot supporting debugging of unexpected shape changes.

### 13.5 Security

Ensure a KDE plot of sensitive individual data is aggregated enough to avoid revealing information about any single person.

### 13.6 Cost optimization

A KDE plot computed once and reused across comparisons avoids the cost of repeatedly recalculating the same distribution estimate.

---

## 14. Summary

### 14.1 Key takeaways

- A KDE plot smooths a numeric variable's distribution into a continuous curve.
- It avoids the bin-count sensitivity that can affect a histogram's appearance.
- It overlays cleanly for comparing multiple distributions on the same chart.

### 14.2 Important points to remember

- Pair a KDE plot with a histogram for a fuller picture.
- Adjust bandwidth deliberately if the default smoothing seems misleading.
- The next lesson covers violin plot combining a KDE shape with a box plot summary.

### 14.3 Quick revision

A KDE plot smooths a numeric variable's distribution into a continuous curve revealing its shape without a histogram's bin-count sensitivity. The next lesson covers violin plot combining a KDE shape with a box plot summary.

