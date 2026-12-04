# Subplots

*AI Engineer › Data Cleaning & Data Visualization › Matplotlib* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/subplots

The previous lesson covered the box plot summarizing a distribution's spread and outliers. This lesson covers subplots arranging several individual charts together into one shared organized figure instead of viewing them as separate disconnected pieces.

![Several charts needing to be viewed together arranged by subplots into one shared organized figure resulting in multiple perspectives on the data compared side by side](../images/subplots/1785928595533-53715567.png)

*This is exactly what subplots do: arranging several charts into one shared organized figure viewable side by side.*

---

## 1. Introduction

### 1.1 What is it?

Subplots arrange several individual charts together in a grid within one shared figure so they can be compared and viewed side by side.

### 1.2 Why does it exist?

Subplots exist because many real questions need more than one chart to answer fully and viewing related charts together makes comparison far easier than switching between separate figures.

### 1.3 Why should you learn it?

This builds directly on every individual chart type covered earlier in this module giving you the tool to combine them into one organized multi-view figure.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A car's dashboard shows speed fuel level and engine temperature together in one organized view rather than as separate gauges scattered across different locations. Subplots give a set of related charts that same organized side-by-side view.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needed to compare sales customer count and average order value together for one report and switching between three separate charts made comparison awkward. Combining them into subplots let viewers compare all three at a glance.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The box plot covered in the previous lesson and every other chart type in this module are individually useful. Subplots let you combine several of them together into one coherent comparable figure.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Figure | The overall container holding one or more charts |
| Axes | One individual chart area within a figure with its own x axis and y axis and title |
| Grid layout | The arrangement of rows and columns organizing multiple subplots |
| Shared axes | sharex or sharey make panels use the same scale so they can be compared fairly |
| Layout engine | tight_layout or layout="constrained" which adjust spacing so labels do not overlap |

### 3.2 Fundamental principles

Separate figures have each chart rendered on its own disconnected from the others. Subplots instead have several charts arranged together in one shared organized grid.

![Separate figures having each chart rendered on its own disconnected from the others compared with subplots having several charts arranged together in one shared organized grid](../images/subplots/1785928597393-405347280.png)

*This comparison shows exactly what subplots add: organized togetherness instead of disconnected separate charts.*

### 3.3 Important components

- The overall figure the container holding every individual chart.
- Individual axes each one holding a single chart within the figure.
- The grid layout defining how many rows and columns organize the subplots.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Decide how many charts need to be shown together.
> - Arrange a grid of rows and columns to hold them.
> - Draw each individual chart into its assigned position.
> - All charts are viewable together in one organized figure.

### 4.2 Internal processing

plt.subplots(nrows, ncols) creates one Figure and a grid of Axes objects in a single call. It returns the figure and a NumPy array of Axes. With one row or one column the array is one dimensional. With more than one row and column it is two dimensional and you index it as axes[row, col]. A 1 by 1 grid gives you a single Axes object instead of an array because squeeze=True by default. Each chart is then drawn by calling methods on its own Axes such as axes[0].plot or axes[1].bar.

![Deciding how many charts need to be shown together arranging a grid of rows and columns to hold them drawing each individual chart into its assigned position all charts viewable together in one organized figure](../images/subplots/1785928599100-345722222.png)

*This flow is exactly the practical process behind arranging several charts into one organized figure.*

### 4.3 Data flow

Subplots are used in three common ways. You can compare the same metric across several groups with one panel per group. You can show several related views of one dataset such as a trend next to a breakdown. You can also build a small dashboard style summary inside a single image.

![Common subplot use cases including comparing the same metric across several groups showing several related views of one dataset and building a dashboard-style summary in a single figure](../images/subplots/1785928600814-6485015.png)

*Recognizing these use cases together is exactly what a developer needs to see when subplots help.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An analysis that needs several charts compared side by side first creates a grid of rows and columns. Each chart is drawn into its own position within that grid so several views of the data sit together in one organized figure.

![An analysis needing several charts compared side by side grid of rows and columns arranged to hold every chart each chart drawn into its assigned position within the grid multiple perspectives viewable together in one organized figure](../images/subplots/1785928602425-208683541.png)

*This end-to-end view is exactly how subplots fit into a real analysis needing several charts compared side by side.*

### 5.2 Component interaction

- The next lesson covers figure customization which polishes a chart's overall look and feel.
- This builds directly on every individual chart type covered earlier in this module including the box plot from the previous lesson.
- Interactive dashboards in the Plotly module and the Dashboarding module later in this category build on the same idea of arranging several charts into one organized view.

### 5.3 Scalability considerations

A subplot grid scales well to a modest number of charts though too many at once can become individually too small to read clearly.

### 5.4 Where it fits in production

Production reports commonly use subplots to present several related metrics together in one coherent organized visual summary.

---

## 6. Examples

### 6.1 Beginner example

Checking what plt.subplots returns for different grid shapes. Knowing the return type avoids the common error of indexing a single Axes or calling a plotting method on an array.

```python
import matplotlib.pyplot as plt

fig, axes = plt.subplots(1, 2)
print(type(axes).__name__, axes.shape)
plt.close(fig)

fig, axes = plt.subplots(2, 2)
print(type(axes).__name__, axes.shape)
plt.close(fig)

fig, ax = plt.subplots()
print(type(ax).__name__)
plt.close(fig)

```

Output:

```text
ndarray (2,)
ndarray (2, 2)
Axes

```

### 6.2 Intermediate example

Building a two by two grid that compares monthly orders across four regions. sharex and sharey put every panel on the same scale so heights can be compared fairly. layout="constrained" spaces titles and labels automatically. axes.flat lets one loop fill every panel in order.

```python
import matplotlib.pyplot as plt

months = ["Jan", "Feb", "Mar", "Apr"]
orders = {
    "North": [120, 135, 128, 150],
    "South": [90, 95, 110, 105],
    "East": [60, 72, 70, 85],
    "West": [140, 138, 150, 162],
}

fig, axes = plt.subplots(2, 2, figsize=(8, 6), sharex=True, sharey=True, layout="constrained")

for ax, (region, values) in zip(axes.flat, orders.items()):
    ax.plot(months, values, marker="o", color="#2563EB")
    ax.set_title(region)

fig.suptitle("Monthly orders by region")
fig.supylabel("Orders")
fig.savefig("orders_grid.png")
plt.close(fig)
print(len(fig.axes), "panels, shared y range:", axes[0, 0].get_ylim() == axes[1, 1].get_ylim())

```

Output:

```text
4 panels, shared y range: True

```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A monthly business report combines revenue trend and customer growth and category breakdown charts into one subplot figure. Readers get the complete picture in a single image instead of three separate attachments.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete function that places a line chart and a bar chart side by side in one figure.

```python
import matplotlib.pyplot as plt


def build_subplots(months, revenue, categories, category_sales):
    fig, axes = plt.subplots(1, 2, figsize=(10, 4))

    axes[0].plot(months, revenue, color="#2563EB", marker="o")
    axes[0].set_title("Monthly Revenue (Rs thousand)")

    axes[1].bar(categories, category_sales, color="#60A5FA")
    axes[1].set_title("Sales by Category (Rs thousand)")

    fig.suptitle("April business summary")
    fig.tight_layout()
    return fig


if __name__ == "__main__":
    months = ["Jan", "Feb", "Mar", "Apr"]
    revenue = [1000, 1200, 1100, 1400]
    categories = ["A", "B", "C"]
    category_sales = [400, 350, 250]

    fig = build_subplots(months, revenue, categories, category_sales)
    fig.savefig("subplots.png")
    print(len(fig.axes), "charts in one figure:", [ax.get_title() for ax in fig.axes])
    plt.close(fig)

```

Output:

```text
2 charts in one figure: ['Monthly Revenue (Rs thousand)', 'Sales by Category (Rs thousand)']

```

### 7.2 Code explanation

- plt.subplots(1, 2, figsize=(10, 4)) creates a figure with one row and two columns and returns the two Axes as an array.
- axes[0] and axes[1] are drawn into individually with their own plot and bar calls and titles.
- fig.suptitle adds one title for the whole figure above both charts.
- fig.tight_layout() adjusts spacing so titles and tick labels do not overlap. Passing layout="constrained" to plt.subplots is the newer alternative and also handles suptitle and colorbars well.

### 7.3 Best coding practices

- Use tight_layout or layout="constrained" to prevent titles and labels from overlapping between adjacent subplots.
- Use sharex or sharey when panels show the same quantity so their scales match.
- Call methods on each Axes object instead of plt.plot so every chart lands in the panel you intended.
- Only combine charts that relate to each other into the same figure so the comparison stays meaningful.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Matplotlib provides plt.subplots for regular grids and plt.subplot_mosaic for layouts where one chart spans several cells.
- GridSpec gives finer control over row heights and column widths when panels need different sizes.
- Seaborn covered in the next module accepts an ax argument in functions such as sns.barplot so its charts drop straight into a subplot grid. Figure level functions such as sns.relplot build their own grid instead.

### 8.2 Frameworks

Interactive dashboards in the Plotly module and the Dashboarding module later in this category extend the same idea into interactive multi view layouts.

### 8.3 Tools

Report generation tools commonly use subplot grids to produce a complete visual summary in a single output image.

### 8.4 When to use each

Use subplots whenever several related charts need to be compared together and a single chart when one view fully answers the question.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Subplots let several related charts be compared together at a glance.
- They organize a multi-part analysis into one coherent shareable figure.

### 9.2 Drawbacks

- Too many subplots crammed into one figure can make each individual chart too small to read clearly.
- Combining unrelated charts into subplots can create a confusing disjointed figure rather than a coherent one.

### 9.3 Trade-offs

Subplots trade some individual chart size for the ability to compare several related views together in one figure.

### 9.4 Common mistakes

- Cramming too many charts into a subplot grid making each one too small to read.
- Combining charts that don't relate to each other creating a confusing rather than coherent figure.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice only combines related charts into a subplot grid and sizes the overall figure generously enough for each chart to remain readable.

### 10.2 Optimization techniques

Use tight_layout or manual spacing adjustments to prevent titles and labels from overlapping between adjacent subplots.

### 10.3 Performance recommendations

Limit a subplot grid to a reasonable number of charts splitting into multiple figures if a single one becomes too crowded.

---

## 11. Real Company Usage

### 11.1 Small multiples

Edward Tufte popularised the term small multiples in his 1983 book The Visual Display of Quantitative Information. A grid of small charts that share the same axes is exactly what plt.subplots with sharex and sharey produces.

### 11.2 Model training reports

Deep learning training scripts often save one figure with loss curves and accuracy curves side by side for training and validation data. With both panels in one image the gap that signals overfitting is visible at a glance.

### 11.3 Scientific figures

Research papers commonly combine several panels labelled a b c and d into one figure. Matplotlib's plt.subplot_mosaic lets you name each panel with such a label and address it by that name.

### 11.4 Exploratory data analysis

A common first step on a new dataset is a histogram of every numeric column in one grid. pandas DataFrame.hist does this for you by creating one subplot per column.

### 11.5 Production architecture

A typical production architecture generates subplot grids automatically for standard reports combining a defined set of related metrics into one organized figure.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool generating a two-by-two subplot grid combining four related sample charts.

### 12.2 Step-by-step implementation

1. Create four small sample datasets covering different but related aspects of one topic.
2. Write a function building a two-by-two subplot grid using Matplotlib.
3. Draw one chart type into each of the four positions.
4. Use tight_layout to keep the resulting figure clean and readable.

### 12.3 Production-ready approach

A production-ready approach only combines related charts sizes the figure generously and applies consistent spacing across every subplot.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is overlapping titles or labels between adjacent subplots because layout spacing was not adjusted. Another is an indexing mistake. On a one row grid the array is one dimensional so axes[0][1] fails with a TypeError and plt.subplots() with no grid size returns a single Axes that cannot be indexed at all. A third is calling plt.plot after creating a grid which draws into the most recently active Axes rather than the one you meant.

### 13.2 Debugging techniques

When subplot elements overlap switch to layout="constrained" or call fig.tight_layout(). When a chart lands in the wrong panel replace plt calls with explicit Axes method calls. Print axes.shape whenever indexing errors appear.

### 13.3 Monitoring

Monitor whether a subplot-based report remains readable as new charts are added to the grid over time.

### 13.4 Logging

Log the grid dimensions and chart types used in each subplot figure supporting debugging of layout issues.

### 13.5 Security

Ensure a subplot figure combining several charts doesn't inadvertently expose more sensitive data together than any one chart would alone.

### 13.6 Cost optimization

Combining related charts into one subplot figure reduces the number of separate images a report needs to generate and store.

---

## 14. Summary

### 14.1 Key takeaways

- Subplots arrange several charts together into one shared organized figure.
- A grid of rows and columns holds each individual chart in its own position.
- Only related charts should be combined for a coherent result.

### 14.2 Important points to remember

- Only combine related charts into a subplot grid.
- Use tight_layout to prevent overlapping elements.
- The next lesson covers figure customization polishing a chart's overall look and feel.

### 14.3 Quick revision

Subplots arrange several related charts into one shared organized figure letting multiple perspectives be compared together at a glance. The next lesson covers figure customization polishing a chart's overall look and feel.

