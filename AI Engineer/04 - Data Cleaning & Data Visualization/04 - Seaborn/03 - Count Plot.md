# Count Plot

*AI Engineer › Data Cleaning & Data Visualization › Seaborn* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/count-plot

The previous lesson covered Seaborn's bar plot comparing category averages with built-in uncertainty. This lesson covers the count plot an even simpler tool for a common question: how many records fall into each category?

![A raw list of category labels one per record tallied by a count plot for how many records fall into each category resulting in category frequencies visible as a simple bar chart](../images/count-plot/1785928883744-798236671.png)

*This is exactly what a count plot does: tallying how many records fall into each category and showing the result as a simple clear bar chart.*

---

## 1. Introduction

### 1.1 What is it?

A count plot tallies how many records fall into each distinct category from a raw list of labels drawing the resulting frequency as a bar chart.

### 1.2 Why does it exist?

A count plot exists because counting how many times each category appears is an extremely common question and Seaborn's count plot handles the counting automatically without you writing that logic yourself.

### 1.3 Why should you learn it?

This builds directly on the bar plot covered in the previous lesson addressing a simpler closely related question: raw frequency not an average of some other numeric value.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Tallying how many people voted for each candidate in an election is a count of labels and not an average of some other number about them. A count plot does exactly this for any set of category labels.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needed to know how many customer support tickets fell into each issue category before deciding where to focus improvement efforts. A count plot revealed the answer instantly from the raw ticket category labels.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The bar plot covered in the previous lesson compares an average of some numeric value across categories. A count plot instead answers a simpler question: just how many records fall into each category at all.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Frequency | How many times a specific category appears in the data |
| Relative frequency | A category's count divided by the total and often shown as a percent |
| Category label | The specific value identifying which group a record belongs to |
| Class imbalance | One category having far more or far fewer records than others |

### 3.2 Fundamental principles

A bar plot covered previously compares an average of a numeric value. A count plot instead compares how many records simply belong to each category.

![Bar plot covered previously comparing an average of a numeric value compared with count plot comparing how many records simply belong to each category](../images/count-plot/1785928885627-762628309.png)

*This comparison shows exactly what makes a count plot different: pure frequency not an average of some other value.*

### 3.3 Important components

- Raw category labels one per record with no separate numeric value needed.
- Automatic tallying counting how many records share each distinct label.
- The resulting bars each sized to its category's total count.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Provide a raw list of category labels one per record.
> - Count plot tallies how many records fall into each distinct category.
> - Each category's total count is drawn as a bar.
> - The relative frequency of each category becomes instantly visible.

### 4.2 Internal processing

countplot takes one categorical column. Seaborn counts the rows for each distinct value which is the same tally pandas value_counts gives you. It then draws one bar per category with its height equal to that count. Text categories appear in the order they are first seen in the data while numeric values are sorted. Pass order to control the sequence. Pass stat="percent" or stat="proportion" to show shares instead of raw counts. Missing values are dropped and do not get a bar of their own.

![Providing a raw list of category labels one per record count plot tallying how many records fall into each distinct category each category total count drawn as a bar relative frequency of each category becoming instantly visible](../images/count-plot/1785928887168-8485323.png)

*This flow is exactly the practical process behind counting and comparing category frequencies.*

### 4.3 Data flow

Count plots show up in three common places. Survey analysis counts responses per option. Classification work counts records per class label. Data quality checks look for class imbalance before a model is trained.

![Common count plot use cases including counting survey responses per option counting records per class label in a classification dataset and checking for class imbalance before training a model](../images/count-plot/1785928888727-324608513.png)

*Recognizing these use cases together is exactly what a developer needs to see where a count plot helps.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An analysis that needs to know how many records fall into each category passes the raw labels to a count plot. Seaborn tallies them and draws each total as a bar so the relative frequency of every category is clear at a glance.

![An analysis needing to know how many records fall into each category raw category labels tallied automatically by count plot each category total count drawn as a bar relative frequency across all categories communicated clearly to the viewer](../images/count-plot/1785928890246-727054109.png)

*This end-to-end view is exactly how a count plot fits into a real analysis needing to know category frequency.*

### 5.2 Component interaction

- The next lesson covers KDE plot showing a smoothed version of a numeric distribution.
- This builds directly on the bar plot covered in the previous lesson.
- It also connects to class imbalance concerns covered in the classical machine learning category since a count plot is the standard tool for spotting that problem before training a model.

### 5.3 Scalability considerations

A count plot scales efficiently to a large number of records since it only needs to tally category occurrences not perform any more complex per-record calculation.

### 5.4 Where it fits in production

Production data quality checks use count plots to quickly verify category frequencies look as expected catching an unexpected shift or imbalance early.

---

## 6. Examples

### 6.1 Beginner example

Counting which payment method survey respondents prefer and showing the result as percentages with stat="percent" (available from Seaborn 0.13). The printed value_counts confirms the bar heights.

```python
import pandas as pd
import seaborn as sns
import matplotlib.pyplot as plt

survey = pd.DataFrame({
    "answer": ["UPI", "Card", "UPI", "Cash", "UPI", "Wallet", "Card", "UPI", "Cash", "UPI"],
})

fig, ax = plt.subplots()
sns.countplot(data=survey, x="answer", stat="percent", ax=ax, color="#2563EB")
ax.set_ylabel("Percent of respondents")
ax.set_title("Preferred payment method")
fig.savefig("survey_count.png")
plt.close(fig)

print(survey["answer"].value_counts(normalize=True).mul(100))

```

Output:

```text
answer
UPI       50.0
Card      20.0
Cash      20.0
Wallet    10.0
Name: proportion, dtype: float64

```

### 6.2 Intermediate example

Checking a fraud dataset's class balance before training. With 990 legitimate rows and 10 fraud rows the fraud bar would be almost invisible on a normal scale so the y axis uses a log scale. ax.bar_label writes the exact count on each bar so nobody has to read a log axis.

```python
import pandas as pd
import seaborn as sns
import matplotlib.pyplot as plt

transactions = pd.DataFrame({"label": ["legit"] * 990 + ["fraud"] * 10})

fig, ax = plt.subplots()
sns.countplot(data=transactions, x="label", ax=ax, color="#2563EB")
ax.bar_label(ax.containers[0])
ax.set_yscale("log")
ax.set_title("Class balance before training")
fig.savefig("class_balance.png")
plt.close(fig)

counts = transactions["label"].value_counts()
print(counts)
print(f"fraud share: {counts['fraud'] / counts.sum():.1%}")

```

Output:

```text
label
legit    990
fraud     10
Name: count, dtype: int64
fraud share: 1.0%

```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A machine learning team draws a count plot of the target column before training a fraud detection model. It shows that fraud cases are extremely rare so the team switches from plain accuracy to precision and recall and tries class weighting.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete function that builds a count plot ordered from the most to the least common category with each count written on its bar.

```python
import pandas as pd
import seaborn as sns
import matplotlib.pyplot as plt


def build_count_plot(df, column, title):
    order = df[column].value_counts().index
    fig, ax = plt.subplots()
    sns.countplot(data=df, x=column, order=order, ax=ax, color="#2563EB")
    ax.bar_label(ax.containers[0])
    ax.set_title(title)
    return fig, ax


if __name__ == "__main__":
    data = pd.DataFrame({
        "issue_category": ["billing", "technical", "billing", "billing", "technical", "shipping"],
    })

    fig, ax = build_count_plot(data, "issue_category", "Support Ticket Count by Category")
    fig.savefig("count_plot.png")
    plt.close(fig)

    print([tick.get_text() for tick in ax.get_xticklabels()])
    print([int(bar.get_height()) for bar in ax.patches])

```

Output:

```text
['billing', 'technical', 'shipping']
[3, 2, 1]

```

### 7.2 Code explanation

- value_counts().index gives the categories sorted by frequency and order=order draws them in that sequence.
- countplot receives raw category labels one per record with no separate numeric value needed.
- ax.bar_label(ax.containers[0]) writes each bar's count on top of it.
- The printed tick labels and bar heights confirm billing is the most common issue with 3 tickets.

### 7.3 Best coding practices

- Pass raw category labels directly and let Seaborn handle the counting rather than pre computing counts yourself.
- Order categories by frequency when their order carries no meaning of its own so comparison is easier.
- Use y= instead of x= to draw horizontal bars when category names are long.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Seaborn providing countplot for automatic category tallying with order and hue and stat options.
- pandas providing value_counts as the table version of the same tally and value_counts(normalize=True) for proportions.

### 8.2 Frameworks

Data quality and exploratory analysis workflows commonly use count plots as an early quick check on categorical data.

### 8.3 Tools

Data profiling tools automatically generate frequency counts and count-plot-style visualizations for every categorical column.

### 8.4 When to use each

Use a count plot whenever you need to know how many records fall into each category and a bar plot when comparing an average of some other numeric value across categories.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A count plot answers the frequency question directly from raw labels without manual tallying.
- It quickly reveals class imbalance an important concern before training a classification model.

### 9.2 Drawbacks

- A count plot with too many distinct categories can become cluttered and hard to read.
- It shows only frequency not any other numeric detail about the records within each category.

### 9.3 Trade-offs

A count plot trades broader numeric detail for a quick clear answer to a simple common frequency question.

### 9.4 Common mistakes

- Manually pre-counting categories before plotting when Seaborn's count plot handles it automatically.
- Using a count plot with far too many distinct categories producing an unreadable chart.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice passes raw category labels directly to a count plot and reviews it early in exploratory analysis for imbalance or unexpected patterns.

### 10.2 Optimization techniques

Group or filter to the most frequent categories when there are too many distinct labels to show clearly.

### 10.3 Performance recommendations

Check a count plot early in any classification project since severe class imbalance significantly affects model training decisions later.

---

## 11. Real Company Usage

### 11.1 The credit card fraud dataset

A widely used public dataset of European card transactions released on Kaggle by researchers at ULB contains 492 frauds among 284,807 transactions or about 0.17 percent. A count plot of its Class column is usually the first chart people draw and it shows at once why plain accuracy is misleading there.

### 11.2 Survey reports

Public survey results such as the Stack Overflow Developer Survey are mostly counts or percentages of respondents per answer. That is exactly the view a count plot with stat="percent" draws.

### 11.3 Support and operations dashboards

Support teams track tickets per issue category and operations teams track orders per status. Both are counts of a label column so a sorted count plot is the natural first chart.

### 11.4 Data validation

Data validation tools such as Great Expectations can check that a column contains only an allowed set of values. A count plot is the visual version of that check and makes a misspelled or unexpected category stand out.

### 11.5 Production architecture

A typical production architecture generates count plots automatically during data quality checks flagging an unexpected category imbalance or shift.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool generating a count plot from a sample dataset of raw category labels.

### 12.2 Step-by-step implementation

1. Create a sample dataset with a category column containing repeated labels.
2. Write a function building a Seaborn count plot from those raw labels.
3. Identify which category appears most and least often.
4. Discuss what a severe class imbalance in this data might mean for downstream analysis.

### 12.3 Production-ready approach

A production-ready approach reviews count plots early in exploratory analysis and monitors category frequency shifts over time.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is severe class imbalance discovered only after a classification model has been trained on skewed data. Another is calling countplot on a continuous numeric column such as age or price. Seaborn then draws one bar for every distinct value which produces hundreds of thin bars. Use a histogram for numeric data instead.

### 13.2 Debugging techniques

When a classification model performs poorly on a rare category check a count plot to confirm whether class imbalance is the underlying cause.

### 13.3 Monitoring

Monitor category frequency distributions over time watching for an unexpected shift that could indicate a data or business change.

### 13.4 Logging

Log category counts generated during data quality checks supporting trend analysis and debugging over time.

### 13.5 Security

Ensure a count plot of sensitive categories like individual demographic groups doesn't inadvertently reveal identifiable information for very small groups.

### 13.6 Cost optimization

Catching a class imbalance early with a count plot avoids the far larger cost of retraining a poorly performing model later.

---

## 14. Summary

### 14.1 Key takeaways

- A count plot tallies how many records fall into each category from raw labels.
- It directly answers a simple common frequency question without needing a separate numeric value.
- It is a standard early check for class imbalance before training a classification model.

### 14.2 Important points to remember

- Pass raw category labels directly letting Seaborn tally automatically.
- Check a count plot early in any classification project for imbalance.
- The next lesson covers KDE plot showing a smoothed version of a numeric distribution.

### 14.3 Quick revision

A count plot tallies how many records fall into each category directly from raw labels quickly revealing frequency and any class imbalance. The next lesson covers KDE plot showing a smoothed version of a numeric distribution.

