# Scatter Plot

*AI Engineer › Data Cleaning & Data Visualization › Matplotlib* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/scatter-plot

The previous lesson covered the bar chart comparing values across discrete categories. This lesson covers the scatter plot a chart type built specifically to reveal the relationship between two numeric variables measured on the same records.

![Two numeric variables measured on the same records placed by a scatter plot as points based on both values resulting in the relationship between the two variables becoming visible](../images/scatter-plot/1785928205999-21810803.png)

*This is exactly what a scatter plot does: placing every record as a point based on two values at once revealing the relationship between them.*

---

## 1. Introduction

### 1.1 What is it?

A scatter plot places each record as a point on a chart using two numeric values as its horizontal and vertical position revealing how those two variables relate to each other.

### 1.2 Why does it exist?

A scatter plot exists because understanding the relationship between two variables like whether one tends to rise as the other does is genuinely hard to see from a table but becomes obvious once plotted this way.

### 1.3 Why should you learn it?

This builds directly on the bar chart covered in the previous lesson extending single-variable comparison into revealing how two variables relate to one another.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Plotting height against weight for a group of people quickly reveals that taller people tend to weigh more a pattern much harder to notice by reading a table of both measurements. A scatter plot reveals this kind of relationship for any two numeric variables.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wanted to know whether higher marketing spend actually led to higher sales. Plotting spend against sales for every campaign as a scatter plot revealed a clear positive relationship that a table of numbers had hidden.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The bar chart covered in the previous lesson compares one value across categories. A scatter plot instead reveals how two different numeric values relate to each other across many records at once.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Point | One record plotted at a position determined by its two values |
| Positive relationship | Both variables tending to increase together |
| Negative relationship | One variable tending to decrease as the other increases |

### 3.2 Fundamental principles

A bar chart covered previously compares one value across discrete categories. A scatter plot instead shows the relationship between two numeric variables at once.

![Bar chart covered previously comparing one value across discrete categories compared with scatter plot showing the relationship between two numeric variables at once](../images/scatter-plot/1785928207825-22677972.png)

*This comparison shows exactly what makes a scatter plot different: two variables considered together not one value compared across categories.*

### 3.3 Important components

- The x-axis representing the first numeric variable.
- The y-axis representing the second numeric variable.
- Individual points each representing one record positioned by both values.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take two numeric values measured on each record.
> - Plot each record as a point using both values as coordinates.
> - Look at the overall shape formed by all the points.
> - The relationship or pattern between the two variables becomes visible.

### 4.2 Internal processing

ax.scatter creates one PathCollection that holds every point. Because of this each point can get its own colour through c and its own size through s taken straight from your data. With c set to a numeric array and a colormap such as viridis a third variable appears as colour and fig.colorbar adds the key. ax.plot with marker="o" and linestyle="none" also draws points. It is faster for very large data because every point shares one style.

![Taking two numeric values measured on each record plotting each record as a point using both values as coordinates looking at the overall shape formed by all the points relationship or pattern between the two variables becoming visible](../images/scatter-plot/1785928209377-398010063.png)

*This flow is exactly the practical process behind revealing a relationship between two numeric variables.*

### 4.3 Data flow

A scatter plot can reveal several patterns. In a positive relationship both values rise together. In a negative relationship one falls as the other rises. With no relationship the points form a shapeless cloud. It can also show curves that a straight line would miss along with separate clusters and single outliers far from the rest.

![Patterns a scatter plot can reveal including a positive relationship both values rising together a negative relationship one value falling as the other rises and no clear relationship points scattered without a visible pattern](../images/scatter-plot/1785928210931-128027231.png)

*Recognizing these patterns together is exactly what a developer needs to interpret a scatter plot correctly.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An analysis needing to understand how two numeric variables relate plots each record as a point using both values as coordinates. The overall shape of all the points reveals the relationship communicating the pattern or lack of one clearly to the viewer.

![An analysis needing to understand how two numeric variables relate each record plotted as a point using both values as coordinates overall shape of all the points revealing the relationship pattern or lack of a relationship communicated clearly to the viewer](../images/scatter-plot/1785928212407-481604724.png)

*This end-to-end view is exactly how a scatter plot fits into a real analysis needing to understand a relationship between two variables.*

### 5.2 Component interaction

- The next lesson covers histogram showing how a single numeric variable is distributed.
- This builds directly on the bar chart covered in the previous lesson.
- It also connects to feature relationship analysis covered later in this category that relies heavily on scatter plots to explore relationships between variables.

### 5.3 Scalability considerations

A scatter plot with a very large number of points can become an overwhelming overlapping blob often needing transparency or sampling to stay readable.

### 5.4 Where it fits in production

Production analytics tools use scatter plots for exploratory analysis helping teams spot relationships worth investigating further before building a formal model.

---

## 6. Examples

### 6.1 Beginner example

Ten students report their daily study hours and their exam score. Each student becomes one point. np.corrcoef gives the Pearson correlation which puts a number on what the eye sees.

```python
import numpy as np
import matplotlib.pyplot as plt

hours = [1, 2, 2, 3, 4, 5, 5, 6, 7, 8]
scores = [35, 42, 48, 50, 58, 62, 66, 70, 74, 85]

fig, ax = plt.subplots()
ax.scatter(hours, scores)
ax.set_title("Study hours vs exam score")
ax.set_xlabel("Study hours per day")
ax.set_ylabel("Exam score")
fig.savefig("hours_scores.png")

r = np.corrcoef(hours, scores)[0, 1]
print(f"Pearson correlation r = {r:.2f}")

```

```text
Pearson correlation r = 0.99

```

An r of 0.99 is a very strong positive relationship. It still does not prove that studying more causes higher scores because other factors could drive both.

### 6.2 Intermediate example

With thousands of points solid markers pile into a blob and hide where most points are. Smaller markers with low alpha let dense areas look darker. Colouring by a third variable adds one more dimension to the same chart.

```python
import numpy as np
import matplotlib.pyplot as plt

rng = np.random.default_rng(42)
n = 5000
spend = rng.uniform(10, 100, n)
sales = 3 * spend + rng.normal(0, 40, n)
channel_score = rng.uniform(0, 1, n)

fig, (solid, faded) = plt.subplots(1, 2, figsize=(11, 4), sharey=True)
solid.scatter(spend, sales)
solid.set_title("5000 solid points")
points = faded.scatter(spend, sales, c=channel_score, cmap="viridis", s=8, alpha=0.3)
faded.set_title("Small faded points coloured by a third variable")
fig.colorbar(points, ax=faded, label="Channel quality score")
for ax in (solid, faded):
    ax.set_xlabel("Marketing spend (INR thousands)")
solid.set_ylabel("Sales (INR thousands)")
fig.tight_layout()
fig.savefig("dense_scatter.png")

print(f"Points: {n} | correlation r = {np.corrcoef(spend, sales)[0, 1]:.2f}")

```

```text
Points: 5000 | correlation r = 0.89

```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A product analytics team plots user engagement time against subscription retention across thousands of users discovering a clear positive relationship that informs which engagement features to invest in further.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a reusable function for a labelled scatter plot.

```python
import matplotlib.pyplot as plt


def build_scatter_plot(x_values, y_values, title):
    fig, ax = plt.subplots()
    ax.scatter(x_values, y_values, color="#2563EB", alpha=0.7)
    ax.set_title(title)
    ax.set_xlabel("Marketing Spend (INR)")
    ax.set_ylabel("Sales (INR)")
    return fig


if __name__ == "__main__":
    marketing_spend = [1000, 2000, 3000, 4000, 5000, 1500, 3500, 4500]
    sales = [12000, 18000, 25000, 31000, 40000, 13000, 27000, 36000]

    fig = build_scatter_plot(marketing_spend, sales, "Marketing Spend vs Sales")
    fig.savefig("scatter_plot.png")
    plt.close(fig)
    print("Scatter plot saved as scatter_plot.png showing the relationship between spend and sales.")

```

```text
Scatter plot saved as scatter_plot.png showing the relationship between spend and sales.

```

### 7.2 Code explanation

- scatter plots each record as one point using its x and y values.
- alpha=0.7 makes points slightly transparent so overlapping points show up darker.
- Both axis labels include the unit so the reader knows the scale.
- Running this file saves scatter_plot.png showing a clear positive relationship between spend and sales.

### 7.3 Best coding practices

- Use transparency for a scatter plot with many overlapping points revealing density that solid points would hide.
- Never assume a visible pattern in a scatter plot proves causation only a genuine relationship worth investigating further.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Matplotlib providing the core scatter function used to build a scatter plot.
- Seaborn covered later in this category providing scatterplot with hue and size options and regplot or lmplot which add a fitted regression line.

### 8.2 Frameworks

Plotly covered later in this category builds interactive scatter plots supporting hover details and zooming.

### 8.3 Tools

Statistical analysis tools commonly pair a scatter plot with a correlation coefficient to quantify the strength of a visible relationship.

### 8.4 When to use each

Use a scatter plot whenever you need to explore or reveal the relationship between two numeric variables.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A scatter plot reveals a relationship between two variables that a table of numbers would hide entirely.
- It can reveal not just whether a relationship exists but roughly its shape and strength.

### 9.2 Drawbacks

- A very large number of points can overlap into an unreadable blob without careful handling.
- A visible pattern in a scatter plot never proves that one variable actually causes the other.

### 9.3 Trade-offs

A scatter plot trades some risk of overplotting at large scale for genuinely revealing relationships a table alone would hide.

### 9.4 Common mistakes

- Assuming a visible relationship in a scatter plot proves causation rather than just correlation.
- Not using transparency or sampling on a very large densely overlapping scatter plot.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses transparency or sampling for dense scatter plots and is careful never to claim causation from a visible correlation alone.

### 10.2 Optimization techniques

Sample a very large dataset down to a representative subset before plotting. Pair the chart with a correlation coefficient when the strength of a relationship must be stated precisely. Remember that Pearson r only measures straight line relationships so a strong curve can still give r close to zero.

### 10.3 Performance recommendations

For more than a few hundred thousand points use ax.hexbin which counts points per hexagon instead of drawing each one. When saving to PDF or SVG pass rasterized=True to scatter so the file does not store every point as a separate shape.

---

## 11. Real Company Usage

### 11.1 TensorFlow

The TensorFlow Embedding Projector shows high dimensional embeddings as a 2D or 3D scatter plot after reducing them with PCA or t-SNE or UMAP.

### 11.2 Gapminder

Gapminder made the bubble chart of income per person against life expectancy famous. It is a scatter plot where bubble size shows population and colour shows region.

### 11.3 Our World in Data

Our World in Data publishes many scatter plots such as GDP per capita against life expectancy with one point per country.

### 11.4 Airbnb

Apache Superset which began at Airbnb in 2015 includes scatter and bubble chart types for exploring how two metrics move together.

### 11.5 Uber

kepler.gl which Uber open sourced has a point layer that is essentially a scatter plot of latitude against longitude drawn on a map.

### 11.6 scikit-learn

The scikit-learn documentation draws its example datasets as scatter plots coloured by class to show how classifiers and clustering algorithms split the data.

### 11.7 Production architecture

A typical production architecture uses scatter plots during exploratory analysis to identify relationships worth formalizing into a statistical or machine learning model.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool generating a scatter plot from a sample dataset with two numeric variables.

### 12.2 Step-by-step implementation

1. Create a sample dataset with two related numeric variables.
2. Write a function building a scatter plot from that data using Matplotlib.
3. Add transparency to handle any overlapping points.
4. Describe the relationship visible in the resulting chart.

### 12.3 Production-ready approach

A production-ready approach uses transparency or sampling for large datasets and pairs the visual with a quantitative correlation measure.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a scatter plot that looks like a meaningless blob because a very large number of points were plotted without any transparency or sampling.

### 13.2 Debugging techniques

When a scatter plot looks uninterpretable check the total point count and consider whether transparency or sampling would help reveal the underlying pattern.

### 13.3 Monitoring

Monitor whether scatter plots in a dashboard remain readable as the underlying dataset continues to grow.

### 13.4 Logging

Log the point count and any sampling applied when generating a scatter plot supporting debugging of unexpected results.

### 13.5 Security

Ensure a scatter plot of sensitive data like individual customer behavior doesn't inadvertently expose identifiable information through hover details.

### 13.6 Cost optimization

Sampling a very large dataset before plotting reduces rendering cost without meaningfully losing the visible relationship.

---

## 14. Summary

### 14.1 Key takeaways

- A scatter plot places records as points based on two numeric values revealing their relationship.
- Positive negative and no clear relationship are the common patterns to look for.
- A visible pattern shows correlation never proof of causation.

### 14.2 Important points to remember

- Use transparency or sampling for a large dense scatter plot.
- Never claim causation from a visible correlation alone.
- The next lesson covers histogram showing how a single numeric variable is distributed.

### 14.3 Quick revision

A scatter plot places records as points based on two numeric values revealing the relationship or lack of one between them. The next lesson covers histogram showing how a single numeric variable is distributed.

