# Pie Chart

*AI Engineer › Data Cleaning & Data Visualization › Matplotlib* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/pie-chart

The previous lesson covered the histogram showing how a single numeric variable is distributed. This lesson covers the pie chart a chart type built for a different more specific question: how do a set of parts contribute to one complete whole?

![Parts that together make up one complete whole represented by a pie chart as proportional slices resulting in each part share of the whole becoming visible](../images/pie-chart/1785928387695-473352091.png)

*This is exactly what a pie chart does: representing each part as a proportional slice of one complete whole revealing its share.*

---

## 1. Introduction

### 1.1 What is it?

A pie chart represents each part of a whole as a proportional slice showing at a glance how much each category contributes to the complete total.

### 1.2 Why does it exist?

A pie chart exists for one question: what share of a complete total does each part hold? It answers that question well only when the parts really add up to one whole.

### 1.3 Why should you learn it?

Share of a whole questions come up constantly in reports and dashboards. Drawing a pie chart correctly and knowing when a bar chart would do the job better are both part of choosing charts honestly.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Slicing an actual pie into pieces of different sizes to represent how a budget is divided among departments makes each department's share instantly visible. A pie chart does exactly this for any set of parts making up a whole.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wanted to quickly show how their total revenue was split across four product lines. A pie chart made each product line's relative contribution to the total immediately clear at a glance.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The histogram covered in the previous lesson shows how one variable's values are spread. A pie chart instead answers a different question: how parts contribute to one specific complete whole.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Slice | One part of the pie sized proportionally to its share of the whole |
| Whole | The complete total that all the slices must sum to |
| Percentage share | How much of the total whole a specific slice represents |

### 3.2 Fundamental principles

A bar chart covered previously compares absolute values across categories. A pie chart instead shows how each category's share contributes to one whole total.

![Bar chart covered previously comparing absolute values across categories compared with pie chart showing how each category share contributes to one whole total](../images/pie-chart/1785928389707-230805673.png)

*This comparison shows exactly what makes a pie chart specific: showing proportional share of a whole not comparing absolute values.*

### 3.3 Important components

- The whole the complete total every slice must sum up to.
- Individual slices each representing one category's proportional share.
- Percentage labels making each slice's exact share explicit and readable.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Confirm the parts sum to one complete whole.
> - Calculate each part's percentage of the total.
> - Draw a slice for each part sized to its percentage.
> - Each part's relative share of the whole becomes visible.

### 4.2 Internal processing

Matplotlib adds up all the values you pass and divides each one by that total. Each fraction is multiplied by 360 to get the angle of its wedge. A value of 40 out of a total of 100 becomes a 144 degree wedge. Because ax.pie normalises the values for you it accepts raw numbers such as rupees or counts. By default the first wedge starts at the 3 o'clock position and the rest follow anticlockwise. Setting startangle=90 and counterclock=False starts at 12 o'clock and runs clockwise which is how most readers scan a pie.

![Confirming the parts sum to one complete whole calculating each part percentage of the total drawing a slice for each part sized to its percentage each part relative share of the whole becoming visible](../images/pie-chart/1785928391345-281407719.png)

*This flow is exactly the practical process behind revealing how parts contribute to a complete whole.*

### 4.3 Data flow

Three checks decide whether a pie chart is the right choice. Keep the number of categories small because many thin slices cannot be compared. Make sure the parts really sum to one complete total. Show the percentages directly on the chart so nobody has to estimate angles by eye.

![Pie chart considerations including few categories too many slices become impossible to compare genuine whole parts must actually sum to one complete total and clear labels percentages should be shown directly on the chart](../images/pie-chart/1785928393014-527804250.png)

*Recognizing these considerations together is exactly what a developer needs to use a pie chart correctly and honestly.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An analysis needing to show how parts contribute to one complete whole calculates each part's percentage of the total. A proportional slice is drawn for each part communicating its relative share within the whole clearly to the viewer.

![An analysis needing to show how parts contribute to one complete whole each part percentage of the total calculated a proportional slice drawn for each part relative share of each part within the whole communicated clearly to the viewer](../images/pie-chart/1785928394726-372896381.png)

*This end-to-end view is exactly how a pie chart fits into a real analysis needing to show parts contributing to a whole.*

### 5.2 Component interaction

- The next lesson covers the box plot which summarises a distribution's spread and outliers.
- The previous lesson covered the histogram. A histogram shows how one numeric variable is spread while a pie chart shows how categories share one total.
- Categorical analysis in the Statistical Visualization module later in this category returns to category proportions and compares pie charts with bar charts.

### 5.3 Scalability considerations

A pie chart only works well for a small number of categories typically five or fewer since comparing many thin slices becomes visually impossible.

### 5.4 Where it fits in production

Production dashboards use pie charts sparingly reserved specifically for the small number of cases where showing a share of a whole is the intended question.

---

## 6. Examples

### 6.1 Beginner example

Showing how an annual budget of Rs 100 lakh is split across three departments. The code also prints each share so you can check the labels against the data.

```python
import matplotlib.pyplot as plt

departments = ["Engineering", "Marketing", "Operations"]
budget_lakh = [50, 30, 20]

fig, ax = plt.subplots()
ax.pie(budget_lakh, labels=departments, autopct="%1.1f%%", startangle=90, counterclock=False)
ax.set_title("Annual budget split (Rs lakh)")
fig.savefig("budget_pie.png")
plt.close(fig)

total = sum(budget_lakh)
for name, value in zip(departments, budget_lakh):
    print(f"{name}: {value / total:.1%}")

```

Output:

```text
Engineering: 50.0%
Marketing: 30.0%
Operations: 20.0%

```

### 6.2 Intermediate example

Showing revenue across six product lines where two lines are too small to read as separate slices. The code groups every line under 5 percent of revenue into one Other slice. Setting a wedge width in wedgeprops removes the centre and turns the pie into a donut chart. The width is a fraction of the radius so 0.4 leaves a ring 40 percent as thick as the radius.

```python
import pandas as pd
import matplotlib.pyplot as plt

revenue = pd.Series({"Electronics": 420, "Clothing": 260, "Home": 180, "Sports": 70, "Books": 40, "Toys": 30})
share = revenue / revenue.sum()

main = revenue[share >= 0.05]
other = pd.Series({"Other": revenue[share < 0.05].sum()})
grouped = pd.concat([main, other])
print(grouped)

fig, ax = plt.subplots()
ax.pie(grouped, labels=grouped.index, autopct="%1.0f%%", startangle=90, counterclock=False, wedgeprops={"width": 0.4})
ax.set_title("Revenue share by product line")
fig.savefig("revenue_donut.png")
plt.close(fig)

```

Output:

```text
Electronics    420
Clothing       260
Home           180
Sports          70
Other           70
dtype: int64

```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A finance team uses a donut chart in a quarterly report to show how total spending divides across four or five major expense heads. Smaller heads are grouped into Other so every slice stays readable and the shares add up to 100 percent.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete function that builds a labelled pie chart with Matplotlib and returns the percentage labels it drew so you can check them.

```python
import matplotlib.pyplot as plt


def build_pie_chart(categories, values, title):
    fig, ax = plt.subplots()
    wedges, texts, autotexts = ax.pie(
        values,
        labels=categories,
        autopct="%1.1f%%",
        startangle=90,
        counterclock=False,
        colors=["#2563EB", "#60A5FA", "#93C5FD", "#BFDBFE"],
    )
    ax.set_title(title)
    return fig, autotexts


if __name__ == "__main__":
    categories = ["Electronics", "Clothing", "Home", "Sports"]
    revenue_crore = [12, 9, 6, 3]

    fig, autotexts = build_pie_chart(categories, revenue_crore, "Revenue Share by Product Line")
    fig.savefig("pie_chart.png")
    plt.close(fig)
    print([t.get_text() for t in autotexts])

```

Running it prints the four percentage labels drawn on the slices:

```text
['40.0%', '30.0%', '20.0%', '10.0%']

```

### 7.2 Code explanation

- ax.pie divides each value by the total so revenue in crore can be passed directly. 12 out of 30 becomes 40 percent.
- autopct="%1.1f%%" formats each slice's share with one decimal place. The doubled %% prints a literal percent sign.
- startangle=90 with counterclock=False starts the first slice at 12 o'clock and runs clockwise so the largest slice reads first.
- ax.pie returns three lists: the wedges and the outer labels and the percentage texts. Printing the percentage texts confirms the labels match the data.

### 7.3 Best coding practices

- Limit a pie chart to a small number of categories typically five or fewer.
- Sort slices from largest to smallest before plotting so the order itself carries meaning.
- Always label slices with their exact percentage rather than relying on a viewer to estimate slice size.
- Call plt.close(fig) after saving in scripts that generate many charts so open figures do not pile up in memory.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Matplotlib provides ax.pie which supports labels autopct explode startangle and wedgeprops for donut charts.
- pandas can draw a pie straight from a Series with Series.plot.pie which calls Matplotlib underneath.
- Plotly covered later in this category draws interactive pie and donut charts that show exact values on hover.

### 8.2 Frameworks

Business intelligence tools such as Power BI and Tableau include pie and donut charts as standard visuals. Many style guides still recommend a bar chart once there are more than a few categories.

### 8.3 Tools

Seaborn has no dedicated pie function. When you work with Seaborn you still call Matplotlib's ax.pie for a pie chart. Style guides caution against overusing pie charts because people judge angles and areas less accurately than lengths.

### 8.4 When to use each

Use a pie chart only when showing how a small number of parts contribute to one complete whole and a bar chart for most other category comparisons.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A pie chart makes each part's share of a whole immediately intuitively visible.
- It works especially well for communicating proportion to a non-technical audience.

### 9.2 Drawbacks

- A pie chart with more than a handful of slices becomes hard to compare accurately.
- Comparing two similarly sized slices by eye alone is notoriously difficult even with just a few categories.

### 9.3 Trade-offs

A pie chart trades comparison precision for intuitive communication of a whole-part relationship when used sparingly and correctly.

### 9.4 Common mistakes

- Using a pie chart with too many categories making individual slices impossible to compare.
- Using a pie chart for data that doesn't represent parts of one complete whole.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice limits pie charts to a small number of categories and always labels percentages directly on each slice.

### 10.2 Optimization techniques

Group smaller categories into an "other" slice when there are too many to show individually keeping the chart readable.

### 10.3 Performance recommendations

Consider a bar chart instead whenever precise comparison between categories matters more than the overall whole-part relationship.

---

## 11. Real Company Usage

### 11.1 Where the pie chart came from

William Playfair published one of the earliest known pie charts in his Statistical Breviary in 1801. He used it to show how the territory of the Turkish Empire was split between Asia Europe and Africa. The chart type has always been about one whole divided into a few parts.

### 11.2 Research on reading charts

In 1984 William Cleveland and Robert McGill published experiments on graphical perception. People judged position and length more accurately than angle and area. This is the main reason style guides prefer bar charts when readers must compare values precisely.

### 11.3 Budget and annual reports

Government budgets and company annual reports often use pie or donut charts for a whole that readers already understand such as where each rupee of spending goes. India's Budget at a Glance document has long shown Rupee Comes From and Rupee Goes To breakdowns in this form.

### 11.4 Product analytics dashboards

Analytics dashboards commonly use a single donut chart for a simple split such as traffic by device type or orders by payment method. These splits have only three or four parts and the reader only needs the rough proportion.

### 11.5 Production architecture

A typical production architecture reserves pie charts specifically for whole-part questions with a small number of categories defaulting to bar charts otherwise.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool generating a pie chart from a sample dataset representing parts of a whole.

### 12.2 Step-by-step implementation

1. Create a sample dataset with four or fewer categories that sum to one complete whole.
2. Write a function building a pie chart from that data using Matplotlib.
3. Add percentage labels directly to each slice.
4. Discuss when a bar chart would actually be a better choice than this pie chart.

### 12.3 Production-ready approach

A production-ready approach limits pie charts to a small number of genuine whole-part categories and labels every slice with its exact percentage.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a pie chart with many tiny unreadable slices because it was used for data with too many categories. Another is passing values that do not form a whole such as average ratings per product. ax.pie still normalises them and draws a full circle so meaningless shares look real. Negative values are rejected outright with a ValueError saying wedge sizes must be non negative.

### 13.2 Debugging techniques

When a pie chart looks cluttered check whether small categories should be combined into an Other slice or the chart switched to a sorted bar chart. When the percentages look wrong print values divided by their sum and compare them with the labels.

### 13.3 Monitoring

Monitor whether a pie chart's category count grows over time watching for it outgrowing what a pie chart can represent clearly.

### 13.4 Logging

Log the category count and total value used to generate each pie chart supporting debugging of unexpected rendering.

### 13.5 Security

Ensure a pie chart of sensitive proportional data like individual budget allocations respects appropriate access controls.

### 13.6 Cost optimization

On servers that render many charts set the MPLBACKEND environment variable to Agg so no display is needed. Close each figure after saving it so memory does not grow with every chart. Reserving pie charts for real whole part questions also saves the cost of readers misreading a cluttered chart.

---

## 14. Summary

### 14.1 Key takeaways

- A pie chart shows how a small number of parts contribute to one complete whole.
- It works best with a small number of categories typically five or fewer.
- A bar chart is often a better choice for comparing many categories precisely.

### 14.2 Important points to remember

- Limit pie charts to a small number of categories.
- Always label each slice with its exact percentage.
- The next lesson covers box plot summarizing a distribution's spread and outliers.

### 14.3 Quick revision

A pie chart shows how a small number of parts contribute to one complete whole representing each part as a proportional labeled slice. The next lesson covers box plot summarizing a distribution's spread and outliers.

