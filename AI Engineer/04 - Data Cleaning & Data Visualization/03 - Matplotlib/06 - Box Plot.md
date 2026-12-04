# Box Plot

*AI Engineer › Data Cleaning & Data Visualization › Matplotlib* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/box-plot

The previous lesson covered the pie chart showing how parts contribute to a whole. This lesson covers the box plot a compact chart type summarizing a numeric variable's spread center and outliers all in one small information-dense shape.

![A numeric variable spread center and outliers summarized by a box plot in one compact shape resulting in the distribution summary and outliers being visible at a single glance](../images/box-plot/1785928489447-32835835.png)

*This is exactly what a box plot does: summarizing a variable's spread center and outliers in one compact information-dense shape.*

---

## 1. Introduction

### 1.1 What is it?

A box plot summarizes a numeric variable's median spread and outliers in one compact shape using a box for the middle range and whiskers extending to the typical range.

### 1.2 Why does it exist?

A box plot exists because a full histogram takes real space and sometimes you just need a compact side-by-side summary comparing spread and outliers across several groups at once.

### 1.3 Why should you learn it?

The histogram from two lessons back shows the full shape of one distribution. A box plot packs the same data into a five number summary which makes it the better tool when you need to compare many groups side by side.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A five-number weather summary like typical low typical high and record extremes packs a lot of useful information into a small space. A box plot gives any numeric variable that same compact information-dense summary.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needed to compare delivery times across ten different regions at once and ten full histograms side by side would have been unreadable. Ten compact box plots side by side made the comparison instantly clear.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The histogram covered two lessons back shows the full shape across many bins. A box plot compresses that information into a compact summary that stays readable even when ten or twenty groups sit side by side.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Median | The middle value of the data marked by the line inside the box |
| First quartile (Q1) | The value below which 25 percent of the data falls and the bottom edge of the box |
| Third quartile (Q3) | The value below which 75 percent of the data falls and the top edge of the box |
| Interquartile range (IQR) | Q3 minus Q1 which is the height of the box and the spread of the middle 50 percent |
| Whisker | A line from the box to the furthest data point that lies within 1.5 times the IQR |
| Outlier (flier) | A point beyond the whiskers drawn individually |

### 3.2 Fundamental principles

A histogram covered two lessons back shows the full shape across many bins. A box plot instead compresses that shape into five key summary numbers: the lower whisker end and Q1 and the median and Q3 and the upper whisker end.

![Histogram covered previously showing the full shape across many bins compared with box plot compressing that shape into five key summary numbers](../images/box-plot/1785928491706-498841413.png)

*This comparison shows exactly what makes a box plot valuable: a compact summary ideal for comparing many groups at once.*

### 3.3 Important components

- The box spanning the middle 50 percent of values from the first to third quartile.
- The median line marking the center of the data within the box.
- Whiskers and outlier points showing the typical range and any extreme values beyond it.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Calculate the median and quartiles of the data.
> - Draw a box spanning the middle 50 percent of values.
> - Extend whiskers to the typical range and flag outliers.
> - Center spread and outliers are all visible in one compact shape.

### 4.2 Internal processing

Matplotlib sorts the values and computes the first quartile and the median and the third quartile. The box runs from Q1 to Q3 so its height is the interquartile range. It then sets two fences at Q1 minus 1.5 times the IQR and Q3 plus 1.5 times the IQR. Each whisker stops at the furthest real data point that is still inside its fence. Anything beyond a fence is drawn as a separate point called a flier. For delivery times 2 2 2 3 3 4 10 the quartiles are 2 and 3.5 so the IQR is 1.5. The upper fence is 5.75 so the whisker stops at 4 and the 10 day delivery shows up as an outlier. The whis argument changes the 1.5 multiplier.

![Calculating the median and quartiles of the data drawing a box spanning the middle 50 percent of values extending whiskers to the typical range and flagging outliers center spread and outliers all visible in one compact shape](../images/box-plot/1785928493381-384988556.png)

*This flow is exactly the practical process behind summarizing a distribution compactly with a box plot.*

### 4.3 Data flow

A box plot has three visual parts. The box spans the middle 50 percent of values. The line inside it marks the median. The whiskers and the separate outlier points show the typical range and anything extreme beyond it.

![Box plot components including the box spanning the middle 50 percent of values the median line marking the center of the data and whiskers and outlier points showing range and extreme values](../images/box-plot/1785928495112-436951214.png)

*Recognizing these components together is exactly what a developer needs to interpret a box plot correctly.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An analysis that needs a compact summary of spread and outliers first calculates the median and quartiles and draws them as a box. Whiskers and flagged outliers extend beyond it so the viewer sees the whole distribution summary in one small shape.

![An analysis needing a compact summary of a variable spread and outliers median and quartiles calculated and drawn as a box whiskers and flagged outliers extend beyond the box full distribution summary communicated compactly to the viewer](../images/box-plot/1785928496778-242639327.png)

*This end-to-end view is exactly how a box plot fits into a real analysis needing a compact distribution summary.*

### 5.2 Component interaction

- The next lesson covers subplots which arrange several charts together in one figure.
- The previous lesson covered the pie chart. The histogram from two lessons back is the closer relative since both show the distribution of one numeric variable.
- Handling outliers in the Data Cleaning module and outlier visualization in the Statistical Visualization module both use the box plot as a standard tool for spotting outliers.

### 5.3 Scalability considerations

Box plots scale exceptionally well for comparing many groups side by side something a full histogram per group would make impractically cluttered.

### 5.4 Where it fits in production

Production analytics tools use box plots for comparing a metric's distribution across many segments like regions or customer groups at once.

---

## 6. Examples

### 6.1 Beginner example

Building a single box plot for seven delivery times and computing the same quartiles and fences by hand with NumPy so the box is not a black box.

```python
import numpy as np
import matplotlib.pyplot as plt

delivery_days = np.array([2, 3, 2, 4, 3, 2, 10])

q1, median, q3 = np.percentile(delivery_days, [25, 50, 75])
iqr = q3 - q1
lower_fence = q1 - 1.5 * iqr
upper_fence = q3 + 1.5 * iqr
outliers = delivery_days[(delivery_days < lower_fence) | (delivery_days > upper_fence)]

print(f"Q1={q1} median={median} Q3={q3} IQR={iqr}")
print(f"fences: {lower_fence} to {upper_fence}")
print("outliers:", outliers)

fig, ax = plt.subplots()
ax.boxplot(delivery_days)
ax.set_ylabel("Delivery time (days)")
fig.savefig("single_box.png")
plt.close(fig)

```

Output:

```text
Q1=2.0 median=3.0 Q3=3.5 IQR=1.5
fences: -0.25 to 5.75
outliers: [10]

```

### 6.2 Intermediate example

Placing box plots for three regions side by side from a pandas DataFrame. showmeans=True adds a marker for the mean so you can see when one long delay pulls the mean above the median.

```python
import pandas as pd
import matplotlib.pyplot as plt

df = pd.DataFrame({
    "region": ["North"] * 6 + ["South"] * 6 + ["West"] * 6,
    "days": [2, 3, 3, 4, 2, 3, 5, 6, 5, 7, 6, 14, 3, 4, 4, 5, 3, 4],
})

print(df.groupby("region")["days"].median())

groups = [g.to_numpy() for _, g in df.groupby("region")["days"]]
names = sorted(df["region"].unique())

fig, ax = plt.subplots()
ax.boxplot(groups, tick_labels=names, showmeans=True)
ax.set_ylabel("Delivery time (days)")
ax.set_title("Delivery time by region")
fig.savefig("region_boxes.png")
plt.close(fig)

```

Output:

```text
region
North    3.0
South    6.0
West     4.0
Name: days, dtype: float64

```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A logistics company compares delivery time distributions across twenty warehouses using side by side box plots. One glance shows which warehouses have slower typical times and which have more extreme outlier delays.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete function that builds side by side box plots with Matplotlib and prints the numbers each box is drawn from.

```python
import matplotlib.pyplot as plt
from matplotlib.cbook import boxplot_stats


def build_box_plot(data_groups, labels, title):
    fig, ax = plt.subplots()
    ax.boxplot(data_groups, tick_labels=labels)
    ax.set_title(title)
    ax.set_ylabel("Delivery Time (days)")
    return fig


if __name__ == "__main__":
    region_a = [2, 3, 2, 4, 3, 2, 10]
    region_b = [5, 6, 5, 7, 6, 5, 6]

    fig = build_box_plot([region_a, region_b], ["Region A", "Region B"], "Delivery Time by Region")
    fig.savefig("box_plot.png")
    plt.close(fig)

    for name, stats in zip(["Region A", "Region B"], boxplot_stats([region_a, region_b])):
        print(name, "median", stats["med"], "box", stats["q1"], "to", stats["q3"], "whiskers", stats["whislo"], "to", stats["whishi"], "outliers", [int(x) for x in stats["fliers"]])

```

Output:

```text
Region A median 3.0 box 2.0 to 3.5 whiskers 2 to 4 outliers [10]
Region B median 6.0 box 5.0 to 6.0 whiskers 5 to 7 outliers []

```

### 7.2 Code explanation

- ax.boxplot computes the median and quartiles and whiskers and outliers for each group passed in.
- tick_labels names each box. Older tutorials pass labels which was renamed to tick_labels in Matplotlib 3.9 and now fails with a TypeError in current releases.
- matplotlib.cbook.boxplot_stats returns the same numbers the plot uses so you can log or test them.
- Region A has a box from 2 to 3.5 days and its 10 day delivery sits beyond the whisker as an outlier. Region B is slower on a typical day but has no outliers.

### 7.3 Best coding practices

- Label each box clearly when comparing multiple groups so it is obvious which box belongs to which category.
- Investigate any flagged outlier points individually rather than assuming they are errors.
- For long category names draw horizontal boxes with orientation="horizontal" which replaced the older vert=False in Matplotlib 3.10.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Matplotlib provides ax.boxplot with whis notch showmeans and orientation options.
- pandas offers DataFrame.boxplot and DataFrame.plot.box which call Matplotlib underneath.
- Seaborn covered in the next module offers sns.boxplot which groups by a DataFrame column for you.

### 8.2 Frameworks

Statistical tools such as R and SPSS and most notebook environments draw box plots as a standard way to compare experimental groups.

### 8.3 Tools

Business intelligence tools increasingly offer box plots for compact side-by-side distribution comparisons.

### 8.4 When to use each

Use a box plot when comparing spread and outliers across several groups and a histogram when you need the full detailed shape of a single distribution.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A box plot compactly summarizes spread center and outliers all at once.
- It scales exceptionally well for comparing many groups side by side.

### 9.2 Drawbacks

- A box plot hides the detailed shape a histogram would reveal like whether a distribution is bimodal.
- A viewer unfamiliar with quartiles may need extra explanation to interpret a box plot correctly.

### 9.3 Trade-offs

A box plot trades some loss of detailed shape information for a compact comparable summary across many groups.

### 9.4 Common mistakes

- Assuming a flagged outlier is automatically an error without investigating it individually.
- Using a box plot when the underlying audience isn't familiar with quartiles without explaining what the shape means.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses box plots specifically for comparing spread and outliers across multiple groups and investigates flagged outliers individually.

### 10.2 Optimization techniques

Combine a box plot with a brief explanation for audiences unfamiliar with quartiles ensuring the summary is understood.

### 10.3 Performance recommendations

Pair a box plot with a histogram for a single particularly important group when detailed shape information also matters.

---

## 11. Real Company Usage

### 11.1 John Tukey and exploratory analysis

The statistician John Tukey popularised the box plot in his 1977 book Exploratory Data Analysis. His rule of flagging points beyond 1.5 times the IQR is still the default whisker rule in Matplotlib and Seaborn and pandas.

### 11.2 Scientific papers

Box plots are a standard figure in biology and medicine papers for comparing measurements across treatment groups. Nature Methods ran a 2014 Points of Significance column on drawing and reading box plots well.

### 11.3 Latency and performance analysis

Engineering teams compare response time distributions across services or releases with box plots. The median shows a typical request and the outlier points show the slow requests worth investigating.

### 11.4 Machine learning experiments

When several models are trained across cross validation folds or random seeds a box plot of the scores per model shows both the typical score and how much it varies. Two models with the same average score can have very different boxes.

### 11.5 Production architecture

A typical production architecture uses box plots for side-by-side comparison of a key metric's distribution across many operational segments at once.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool generating side-by-side box plots comparing two sample groups.

### 12.2 Step-by-step implementation

1. Create two sample groups of numeric data one containing a deliberate outlier.
2. Write a function building side-by-side box plots for both groups using Matplotlib.
3. Label each box clearly.
4. Describe what the box plot reveals about each group's spread and outliers.

### 12.3 Production-ready approach

A production-ready approach uses box plots for comparing many groups at once and investigates every flagged outlier individually rather than dismissing it automatically.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is treating every flier as a data error when it may be a real rare event. Another is reading too much into boxes built from very few values. With five values the quartiles depend on the interpolation method so NumPy and Excel can draw different boxes. A box plot also hides sample size so a box from 5 values looks as solid as one from 5000.

### 13.2 Debugging techniques

When a box plot flags an outlier look up the underlying record before deciding whether it is an error or a real rare case. Print the output of boxplot_stats or the group sizes when two boxes look surprisingly different.

### 13.3 Monitoring

Monitor how a group's box plot shape changes over time watching for a shift in median or spread that could indicate a real change.

### 13.4 Logging

Log the quartile values and outlier count used to generate each box plot supporting debugging and review.

### 13.5 Security

Ensure a box plot comparing sensitive group data like individual team performance respects appropriate access controls.

### 13.6 Cost optimization

A box plot efficiently summarizes many groups' distributions in one compact chart avoiding the cost of rendering many separate detailed histograms.

---

## 14. Summary

### 14.1 Key takeaways

- A box plot compactly summarizes a variable's median spread and outliers.
- The box median line whiskers and outlier points together make up its structure.
- It scales exceptionally well for comparing distributions across many groups at once.

### 14.2 Important points to remember

- Investigate flagged outliers individually rather than assuming they're errors.
- Use box plots specifically when comparing groups side by side.
- The next lesson covers subplots arranging several charts together in one figure.

### 14.3 Quick revision

A box plot compactly summarizes a variable's median spread and outliers working especially well for comparing many groups side by side. The next lesson covers subplots arranging several charts together in one figure.

