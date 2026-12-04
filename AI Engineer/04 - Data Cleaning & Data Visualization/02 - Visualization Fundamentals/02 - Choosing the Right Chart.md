# Choosing the Right Chart

*AI Engineer › Data Cleaning & Data Visualization › Visualization Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/choosing-the-right-chart

The previous lesson covered why data visualization matters at all. This lesson covers choosing the right chart the practical skill of matching a specific question to the chart type that actually answers it clearly.

![A question about the data needing an answer matched by choosing the right chart to the best-fitting chart type resulting in a chart that actually answers the question clearly](../images/choosing-the-right-chart/1785927728299-996539023.png)

*This is exactly what choosing the right chart means: matching the actual question being asked to the chart type that answers it best.*

---

## 1. Introduction

### 1.1 What is it?

Choosing the right chart means matching the specific question you're trying to answer to the chart type genuinely suited to answering it.

### 1.2 Why does it exist?

This skill exists because different chart types are suited to different kinds of questions and using the wrong one can hide the very insight you're trying to reveal.

### 1.3 Why should you learn it?

This builds directly on why data visualization matters covered in the previous lesson turning that general appreciation for visualization into a practical repeatable decision-making skill.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Using a stopwatch to measure distance instead of time doesn't make sense even though it's a perfectly good tool for its actual purpose. Choosing the wrong chart type is the same mismatch using a tool that doesn't fit the question being asked.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team used a pie chart to show a trend over twelve months and the result was nearly impossible to read meaningfully. Switching to a line chart genuinely suited to trends over time made the pattern immediately clear.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Why data visualization matters covered in the previous lesson explains why charts help at all. Choosing the right chart is what makes sure a specific chart actually delivers on that promise for the question at hand.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Chart type | A specific visual form like a line chart bar chart or histogram |
| Comparison type | The kind of relationship a question asks about like trend or distribution |
| Chart fit | How well a chosen chart type actually answers the intended question |

### 3.2 Fundamental principles

A wrong chart choice technically renders but doesn't actually answer the question. A right chart choice instead directly and clearly answers the question being asked.

![Wrong chart choice technically rendering but not actually answering the question compared with right chart choice directly and clearly answering the question being asked](../images/choosing-the-right-chart/1785927730142-671547330.png)

*This comparison shows exactly why chart choice matters: a technically working chart can still fail to communicate the real answer.*

### 3.3 Important components

- The underlying question what you're actually trying to learn from the data.
- The comparison type whether it's a trend a category comparison or a distribution.
- The matched chart type chosen specifically to fit that comparison type.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify exactly what question the chart needs to answer.
> - Consider what kind of comparison the question requires.
> - Match that comparison type to a suited chart type.
> - The chart clearly and directly answers the original question.

### 4.2 Internal processing

Research by William Cleveland and Robert McGill in 1984 ranked how accurately people read different visual encodings. Position along a shared axis was read most accurately. Length and angle came next. Area was harder still and colour shade was among the hardest. This is the reason behind the usual advice. A bar chart or dot plot uses position and length so small differences are easy to judge. A pie chart uses angle and area so two similar slices are hard to tell apart.

![Identifying exactly what question the chart needs to answer considering what kind of comparison the question requires matching that comparison type to a suited chart type chart clearly and directly answering the original question](../images/choosing-the-right-chart/1785927731682-792416289.png)

*This flow is exactly the practical process behind choosing a chart that genuinely answers the intended question.*

### 4.3 Data flow

Each question type has a natural chart. A trend over time fits a line chart. Comparing categories fits a bar chart. The spread of one variable fits a histogram or box plot. A relationship between two numeric variables fits a scatter plot. Parts of a whole fit a stacked bar chart or a pie chart with very few parts.

![Question types and fitting charts including trend over time fits a line chart comparing categories fits a bar chart and showing distribution fits a histogram or box plot](../images/choosing-the-right-chart/1785927733247-378212453.png)

*Recognizing these matches together is exactly what a developer needs to choose the right chart type reliably.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An analysis needing to answer a specific question about the data identifies the question type and matches it to a suited chart type. The chart is rendered using that well-matched type giving the viewer a clear direct answer to the original question.

![An analysis needing to answer a specific question about the data question type identified and matched to a suited chart type chart rendered using that well-matched type viewer getting a clear direct answer to the original question](../images/choosing-the-right-chart/1785927734768-80893725.png)

*This end-to-end view is exactly how choosing the right chart fits into a real analysis needing to answer a specific question.*

### 5.2 Component interaction

- The next lesson covers data storytelling using visualizations together to guide a clear narrative.
- This builds directly on why data visualization matters covered in the previous lesson.
- It also connects to every specific chart type covered later in this category like the Matplotlib and Seaborn modules giving you the tools to actually build the chart you choose.

### 5.3 Scalability considerations

A consistent framework for matching questions to chart types scales across an entire team keeping chart choices reasoned and consistent rather than arbitrary.

### 5.4 Where it fits in production

Production dashboards benefit enormously from deliberate chart type selection since a poorly chosen chart in a widely viewed dashboard misleads far more people than a private analysis would.

---

## 6. Examples

### 6.1 Beginner example

The question is which product category sold the most units last month. Categories have no natural order so this is a comparison question and a bar chart fits. Each bar starts from zero so its height can be compared directly.

```python
import matplotlib.pyplot as plt

categories = ["Mobiles", "Laptops", "Audio", "Wearables", "Cameras"]
sales = [420, 310, 180, 150, 60]

fig, ax = plt.subplots()
ax.bar(categories, sales)
ax.set_title("Units sold by category in October")
ax.set_ylabel("Units sold")
fig.savefig("category_bar.png")

top = categories[sales.index(max(sales))]
print(f"Question: which category sold the most? Answer from the chart: {top}")

```

```text
Question: which category sold the most? Answer from the chart: Mobiles

```

### 6.2 Intermediate example

Six months of signups can be drawn as a line or as bars. If the question is about the direction of change a line is better because the slope shows growth and the small dip in April. If the question is about one particular month bars are easier to compare against each other. The same numbers answer different questions depending on the chart.

```python
import matplotlib.pyplot as plt

months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun"]
signups = [120, 135, 150, 148, 170, 190]

fig, (left, right) = plt.subplots(1, 2, figsize=(10, 4), sharey=True)
left.plot(months, signups, marker="o")
left.set_title("Question: is signup growth steady?")
right.bar(months, signups)
right.set_title("Question: which month had the most signups?")
for ax in (left, right):
    ax.set_xlabel("Month")
left.set_ylabel("Signups")
fig.tight_layout()
fig.savefig("line_vs_bar.png")

changes = [b - a for a, b in zip(signups, signups[1:])]
print("Month on month change:", changes)

```

```text
Month on month change: [15, 15, -2, 22, 20]

```

The printed changes confirm what the line shows: steady growth with a single small dip in April. The bar version makes it easier to pick out June as the best month.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An analytics team maintains a shared internal guide mapping common business questions to recommended chart types ensuring every dashboard across the company communicates its intended insight clearly.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a simple lookup that maps a question type to a recommended chart and tests it on six realistic questions.

```python
CHART_RECOMMENDATIONS = {
    "trend": "line chart",
    "comparison": "bar chart",
    "distribution": "histogram or box plot",
    "relationship": "scatter plot",
    "composition": "stacked bar chart or a pie chart with very few parts",
}


def recommend_chart(question_type):
    return CHART_RECOMMENDATIONS.get(question_type, "table (no strong visual fit found)")


if __name__ == "__main__":
    questions = {
        "How did daily orders change over the last 90 days?": "trend",
        "Which city brings in the most revenue?": "comparison",
        "How are delivery times spread across all orders?": "distribution",
        "Do longer sessions go with higher spend?": "relationship",
        "What share of revenue comes from each payment method?": "composition",
        "What was the exact refund amount for order 1042?": "lookup",
    }
    for question, kind in questions.items():
        print(f"{question} -> {recommend_chart(kind)}")

```

```text
How did daily orders change over the last 90 days? -> line chart
Which city brings in the most revenue? -> bar chart
How are delivery times spread across all orders? -> histogram or box plot
Do longer sessions go with higher spend? -> scatter plot
What share of revenue comes from each payment method? -> stacked bar chart or a pie chart with very few parts
What was the exact refund amount for order 1042? -> table (no strong visual fit found)

```

### 7.2 Code explanation

- CHART_RECOMMENDATIONS maps a general question type to the chart that suits it including composition questions.
- recommend_chart looks up the chart for a question type and falls back to a table when no chart fits such as an exact lookup.
- Running this file prints the recommendation for six realistic business questions.

### 7.3 Best coding practices

- Ask what the underlying question genuinely is before picking a chart type rather than defaulting to a familiar one out of habit.
- Test whether a chosen chart actually answers the intended question clearly before finalizing it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Matplotlib covered in the next module supporting every basic chart type discussed in this lesson.
- Seaborn covered later in this category offering statistically aware chart types well suited to certain comparison questions.

### 8.2 Frameworks

Tableau has a Show Me panel that suggests chart types based on the fields you select. Many other business intelligence tools offer a similar recommendation feature. Treat these suggestions as a starting point and still check them against your question.

### 8.3 Tools

Chart selection guides group charts by the question they answer. The Financial Times Visual Vocabulary and the From Data to Viz website are two well known free examples.

### 8.4 When to use each

Use a line chart for trends and a bar chart for category comparisons. Use a histogram or box plot for distribution and a scatter plot for the relationship between two numbers. Use a plain table when the reader needs exact individual values.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Choosing the right chart ensures a visualization actually answers its intended question clearly.
- It prevents a technically correct but genuinely unhelpful chart from misleading a viewer.

### 9.2 Drawbacks

- Some questions genuinely don't fit neatly into a standard chart type category requiring judgment.
- Over-strict adherence to a chart-type checklist can miss a creative better-fitting alternative.

### 9.3 Trade-offs

Choosing the right chart trades a small amount of deliberate upfront thought for a visualization that genuinely communicates its intended insight.

### 9.4 Common mistakes

- Using a pie chart to show a trend over time when a line chart would fit far better.
- Defaulting to a familiar chart type out of habit rather than considering what the question actually needs.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice starts every visualization with the underlying question then chooses a chart type deliberately suited to answering it.

### 10.2 Optimization techniques

Maintain a shared reference mapping common question types to recommended chart types keeping choices consistent across a team.

### 10.3 Performance recommendations

Match the chart to the size of the data as well. A scatter plot of a million points is slow to draw and turns into a solid blob so a hexbin or 2D histogram is a better choice. A line chart of years of per second data should be resampled to hourly or daily values before plotting.

---

## 11. Real Company Usage

### 11.1 Netflix

Netflix open sourced Vizceral in 2016 to show traffic between its regions and services. It draws traffic as animated flows between nodes because the question is where requests are going and a flow diagram answers that better than a table of rates.

### 11.2 Amazon

Amazon QuickSight offers an AutoGraph visual that picks a chart type based on the fields you add. Analysts can then switch it to a specific chart when the automatic choice does not fit their question.

### 11.3 Airbnb

Apache Superset started at Airbnb in 2015. Every chart in Superset begins with picking a chart type from a gallery of many options which forces the author to make the choice this lesson describes.

### 11.4 Spotify

Spotify Wrapped is built for a general audience. It mostly uses big single numbers and short ranked lists such as top artists instead of dense charts because that is what a casual viewer reads fastest.

### 11.5 Uber

Uber open sourced kepler.gl for location data. It lets you choose between point and arc and hexbin and heatmap layers because each one answers a different question about the same trips.

### 11.6 Shopify

Shopify Analytics shows merchants sales over time as line charts and breakdowns by channel or product as ranked tables and bars.

### 11.7 Production architecture

A typical production architecture defines a shared standard for matching common business questions to recommended chart types applied consistently across every dashboard.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that recommends a chart type for a set of sample questions.

### 12.2 Step-by-step implementation

1. Define a mapping between common question types and recommended chart types.
2. Write a function looking up the recommended chart for a given question type.
3. Test the function with a few different sample questions.
4. Discuss a case where the recommended chart type might not actually be the best fit.

### 12.3 Production-ready approach

A production-ready approach starts from the underlying question maintains a shared chart-type reference and reviews chosen charts for genuine fit before finalizing them.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a dashboard chart that renders correctly but consistently confuses viewers because its chart type doesn't fit the underlying question.

### 13.2 Debugging techniques

When a chart seems to confuse viewers ask what the actual underlying question is and whether the chosen chart type genuinely fits it.

### 13.3 Monitoring

Monitor user feedback or questions about a dashboard watching for repeated confusion that could indicate a chart type mismatch.

### 13.4 Logging

Log which chart types are used for which kinds of questions across a dashboard supporting review and refinement over time.

### 13.5 Security

Ensure chart type choices don't inadvertently reveal more granular sensitive data than intended.

### 13.6 Cost optimization

Choosing the right chart the first time avoids the cost of a confused audience misinterpreting a dashboard and making a wrong decision.

---

## 14. Summary

### 14.1 Key takeaways

- Choosing the right chart means matching a specific question to the chart type genuinely suited to answering it.
- Trend comparison and distribution questions each fit different chart types.
- A technically correct but poorly matched chart can still fail to communicate its intended insight.

### 14.2 Important points to remember

- Identify the underlying question before choosing a chart type.
- Match line charts to trends bar charts to comparisons and histograms to distributions.
- The next lesson covers data storytelling using visualizations together to guide a clear narrative.

### 14.3 Quick revision

Choosing the right chart means matching a specific question to the chart type genuinely suited to answering it clearly. The next lesson covers data storytelling using visualizations together to guide a clear narrative.

