# Bivariate Analysis

*AI Engineer › Machine Learning Fundamentals › Exploratory Data Analysis (EDA)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/bivariate-analysis

The previous lesson covered studying one column at a time. This lesson moves one step further: studying how two columns relate to each other.

![Two variables examined together at the same time](../images/bivariate-analysis/1785841463248-769229703.png)

*This is exactly what bivariate analysis does: it looks at exactly two variables together to see how they relate.*

---

## 1. Introduction

### 1.1 What is it?

Bivariate analysis studies the relationship between exactly two variables at the same time. Bi means two. Most often one of the two is the target you want to predict and the other is a candidate feature.

### 1.2 Why does it exist?

Many important patterns only show up when you compare two columns together. Looking at columns one at a time misses these patterns entirely.

### 1.3 Why should you learn it?

Bivariate analysis is one of the fastest ways to discover which features might help predict your target. It also catches problems early such as a feature that predicts the target suspiciously well which is a sign of the leakage covered in Module 2.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Knowing that both height and weight vary across a group of people is useful. But noticing that taller people also tend to weigh more is a relationship and that relationship is exactly what bivariate analysis reveals.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A retailer wants to know if higher marketing spend actually leads to higher sales. Comparing these two columns directly shows whether that relationship really exists.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without checking relationships between pairs of variables a team might miss the exact signal that would have made their model far more accurate.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Scatter plot | A chart plotting two numeric variables against each other with one dot per row |
| Correlation | A number from minus 1 to plus 1 describing how strongly two numeric variables move together |
| Pearson correlation | Measures how close the points are to a straight line |
| Spearman correlation | Measures whether one variable rises when the other rises even if not in a straight line. It works on ranks |
| Grouped box plot | One box plot of a numeric variable for each category |
| Cross-tabulation | A table of counts for every combination of two categorical variables |

### 3.2 Fundamental principles

Different types of variable pairs need different tools. Two numeric columns need a different approach than a numeric and a categorical column.

| Pair type | Chart | Number to compute |
|---|---|---|
| Numeric and numeric | Scatter plot | Pearson or Spearman correlation |
| Numeric and categorical | Grouped box plot or bar chart of means | Group means or medians with groupby |
| Categorical and categorical | Stacked bar chart or heatmap of counts | Cross-tabulation with row percentages |

![Numeric versus numeric numeric versus categorical and categorical versus categorical as the three types of bivariate analysis](../images/bivariate-analysis/1785740248237-744209604.png)

*Recognizing which type of pair you have tells you exactly which technique to reach for.*

### 3.3 Important components

- Scatter plots for comparing two numeric variables.
- Box plots grouped by category for comparing a numeric variable across groups.
- Cross-tabulations for comparing two categorical variables.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify the type of each of the two variables numeric or categorical.
> - Choose the right visualization based on that type combination.
> - Look for a visible pattern trend or difference between groups.
> - Calculate a numeric measure like correlation to confirm what the chart suggests.

### 4.2 Internal processing

![Low hours studied paired with a low exam score and high hours studied paired with a high exam score](../images/bivariate-analysis/1785740249729-59295501.png)

*This is exactly the kind of clear pattern a scatter plot reveals between two numeric variables.*

Correlation is computed by checking for every row whether both values are above their own averages or both below. If they usually move together the result is close to plus 1. If one goes up while the other goes down it is close to minus 1. If there is no straight line pattern it is close to 0. A correlation of 0 does not mean the two variables are unrelated. It only means they have no straight line relationship as the example in section 6 shows.

### 4.3 Data flow

Two columns from the same dataset are compared directly using a chart or a statistic designed for that specific pair type.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers relationships between two columns. The next lesson expands this to relationships across many columns at once.

![This lesson covering relationships between two columns with the next lesson covering relationships across many columns](../images/bivariate-analysis/1785740251266-815492079.png)

*Bivariate analysis is the foundation multivariate analysis builds on in the next lesson.*

### 5.2 Component interaction

- Bivariate analysis often reveals which features deserve deeper attention in the feature engineering covered in Module 4.
- Correlation values found here connect directly to the correlation analysis covered later in this module.
- A strong relationship found here can guide which features to keep during feature selection in Module 8.

### 5.3 Scalability considerations

The number of pairs grows quickly. With 50 columns there are 1,225 possible pairs. Start with the pairs between the target and each feature which is only 49 checks and look at other pairs only when there is a reason.

### 5.4 Where it fits in production

Bivariate checks are typically a one-time exploration step done before building a production pipeline rather than repeated on every run.

---

## 6. Examples

### 6.1 Beginner example

Plot house size against price and then put a number on it. Pearson checks for a straight line while Spearman only checks that bigger homes cost more. The last part shows a trap where a perfect relationship gets a Pearson value of zero.

```python
import pandas as pd

homes = pd.DataFrame({
    "size_sqft": [550, 650, 800, 950, 1100, 1250, 1400, 1800],
    "price_lakh": [42, 48, 60, 68, 80, 88, 99, 150]
})

print("Pearson: ", round(homes["size_sqft"].corr(homes["price_lakh"]), 3))
print("Spearman:", round(homes["size_sqft"].corr(homes["price_lakh"], method="spearman"), 3))

curve = pd.DataFrame({"x": [-3, -2, -1, 0, 1, 2, 3]})
curve["y"] = curve["x"] ** 2
print("Pearson for y = x squared:", round(curve["x"].corr(curve["y"]), 3))
```

Running this prints:

```text
Pearson:  0.985
Spearman: 1.0
Pearson for y = x squared: 0.0
```

Size and price rise together so both values are high. Spearman is exactly 1 because every bigger home costs more. For y equal to x squared the relationship is perfect but it is a U shape and not a line so Pearson gives 0. Always look at the scatter plot as well as the number.

### 6.2 Intermediate example

Compare income across education levels with groupby. Then compare two categorical columns with a cross-tabulation and draw a grouped box plot.

```python
import pandas as pd

people = pd.DataFrame({
    "education": ["School", "School", "Graduate", "Graduate", "Graduate", "Postgrad", "Postgrad", "School", "Postgrad", "Graduate"],
    "income_lakh": [3.2, 4.0, 6.5, 7.8, 5.9, 11.0, 9.5, 3.6, 14.2, 8.1],
    "owns_car": ["No", "No", "Yes", "No", "Yes", "Yes", "Yes", "No", "Yes", "Yes"]
})

print(people.groupby("education")["income_lakh"].agg(["count", "median", "min", "max"]))
print()
print(pd.crosstab(people["education"], people["owns_car"], normalize="index").round(2))
```

Running this prints:

```text
           count  median  min   max
education                          
Graduate       4    7.15  5.9   8.1
Postgrad       3   11.00  9.5  14.2
School         3    3.60  3.2   4.0

owns_car     No   Yes
education            
Graduate   0.25  0.75
Postgrad   0.00  1.00
School     1.00  0.00
```

Median income rises from school to graduate to postgraduate. normalize set to index turns each row of the cross-tabulation into shares so you can read it as 75 percent of graduates own a car. The grouped box plot below shows the same comparison as a picture.

```python
import matplotlib.pyplot as plt
import pandas as pd

people = pd.DataFrame({
    "education": ["School", "School", "Graduate", "Graduate", "Graduate", "Postgrad", "Postgrad", "School", "Postgrad", "Graduate"],
    "income_lakh": [3.2, 4.0, 6.5, 7.8, 5.9, 11.0, 9.5, 3.6, 14.2, 8.1]
})

people.boxplot(column="income_lakh", by="education")
plt.ylabel("Income (lakh per year)")
plt.savefig("income_by_education.png")
print("Saved income_by_education.png")
```

Running this prints:

```text
Saved income_by_education.png
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Online stores compare page load time with conversion rate. A report by Deloitte for Google called Milliseconds Make Millions found that a 0.1 second faster mobile site was linked with more retail conversions. That is a bivariate finding between one numeric variable and one outcome and it is why speed work gets budget.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example comparing two numeric variables and one numeric-categorical pair.

```python
import matplotlib.pyplot as plt
import pandas as pd

data = pd.DataFrame({
    "hours_studied": [1, 2, 3, 4, 5, 6, 7, 8],
    "exam_score": [50, 55, 60, 65, 70, 78, 85, 90],
    "study_group": ["A", "A", "B", "B", "A", "B", "A", "B"]
})

plt.scatter(data["hours_studied"], data["exam_score"])
plt.xlabel("Hours Studied")
plt.ylabel("Exam Score")
plt.title("Hours Studied vs Exam Score")
plt.savefig("hours_vs_score.png")

print("Correlation:", round(data["hours_studied"].corr(data["exam_score"]), 3))
print(data.groupby("study_group")["exam_score"].mean())
```

Running this prints the following and saves the scatter plot as an image:

```text
Correlation: 0.997
study_group
A    65.00
B    73.25
Name: exam_score, dtype: float64
```

### 7.2 Code explanation

- plt.scatter plots hours studied against exam score and savefig writes the chart to a file. In a Jupyter notebook you can use plt.show() to display it instead.
- corr gives a Pearson correlation of 0.997 which confirms the near straight line seen in the plot.
- groupby splits the data by study_group and compares average scores. Group B scores higher on average.
- Look closer and group B students also studied more hours on average. The group difference may come from study hours and not from the group itself. Spotting such a third variable is the job of multivariate analysis in the next lesson.

### 7.3 Best coding practices

- Always label your axes clearly so the relationship is easy to read.
- Confirm a visual pattern with an actual number like a correlation value before trusting it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- matplotlib for scatter plots box plots and bar charts.
- seaborn for scatterplot regplot boxplot and heatmap which add trend lines and grouping with little code.
- pandas for corr groupby and crosstab summaries.
- scipy.stats for pearsonr and spearmanr which also return a p-value.

### 8.2 Frameworks

seaborn builds on matplotlib and provides convenient functions specifically for bivariate visualization.

### 8.3 Tools

Jupyter notebooks are a common place to iterate through many bivariate comparisons. Profiling tools like ydata-profiling also show correlations and pairwise charts for a dataset automatically.

### 8.4 When to use each

Use scatter plots for two numeric variables box plots for numeric versus categorical and cross-tabulations for two categorical variables. The next lesson covers Multivariate Analysis extending this idea to many variables at once.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Reveals relationships that single-column analysis would completely miss.
- Directly helps identify which features are worth keeping for modeling.

### 9.2 Drawbacks

- Only examines two variables at a time missing more complex multi-variable patterns.
- A visible relationship does not automatically mean one variable causes the other.

### 9.3 Trade-offs

Bivariate analysis is quick and easy to interpret. But it trades away the ability to see how three or more variables interact together.

### 9.4 Common mistakes

- Assuming a strong relationship between two variables means one causes the other.
- Trusting a correlation of 0 to mean no relationship when the pattern is curved.
- Reading a group difference as real when a third variable like study hours explains it.
- Only checking a few obvious pairs and missing an important hidden relationship.

---

## 10. Best Practices

### 10.1 Industry standards

Check the relationship between every feature and the target variable early in a project.

### 10.2 Optimization techniques

Use a correlation matrix covered later in this module to quickly scan many numeric pairs at once.

### 10.3 Performance recommendations

Prioritize checking relationships between the target and each feature before checking every feature against every other feature.

---

## 11. Real Company Usage

### 11.1 Google

Google engineer Jake Brutlag's study Speed Matters for Google Web Search added small delays to search results and measured searches per user. More delay meant fewer searches which is a clear two variable relationship.

### 11.2 OpenAI

OpenAI's 2020 paper Scaling Laws for Neural Language Models plotted test loss against model size dataset size and compute one pair at a time. Each pair followed a smooth power law.

### 11.3 Meta

Social platforms like Facebook and Instagram study pairs such as time spent loading a feed against how long people stay. These pairwise checks help decide which signals are worth turning into ranking features.

### 11.4 Netflix

Netflix's tech blog post on artwork personalisation describes comparing the image shown for a title with how often members start playing it. That is a categorical variable compared with a numeric outcome.

### 11.5 Amazon

Retailers like Amazon compare price with units sold for a product. Plotting these two variables is the first step in estimating how sensitive demand is to price.

### 11.6 Microsoft

Microsoft Excel and Power BI include scatter charts and trend lines with an R squared value which make this kind of two variable check easy for analysts.

### 11.7 Production architecture

Bivariate findings often directly shape which features an engineering team decides to build into a production feature store.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Pick a dataset and explore the relationship between its target variable and each of its features. The Titanic data is a good choice because survival differs clearly by sex and passenger class.

### 12.2 Step-by-step implementation

1. Load a dataset with at least one numeric and one categorical feature.
2. Create a scatter plot for two numeric variables and compute both Pearson and Spearman.
3. Create a grouped box plot comparing a numeric variable across categories.
4. Build a cross-tabulation with row percentages for two categorical variables.
5. Rank the features by how strongly they relate to the target and note any that look too good to be true.

### 12.3 Production-ready approach

A production-ready approach documents which bivariate relationships were found and why specific features were kept creating a clear record for future team members.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is reading correlation on columns that still contain missing values or text. pandas corr skips missing pairs silently so the number may come from far fewer rows than you expect.

### 13.2 Debugging techniques

If a relationship looks surprising double check that both columns were loaded and typed correctly.

### 13.3 Monitoring

In production watch whether known relationships between features and the target stay stable over time.

### 13.4 Logging

Keep a record of which bivariate relationships were explored and what was concluded from each.

### 13.5 Security

Be careful when visualizing relationships involving sensitive personal attributes.

### 13.6 Cost optimization

Focusing bivariate checks on the most promising pairs saves significant analysis time on large datasets.

---

## 14. Summary

### 14.1 Key takeaways

- Bivariate analysis studies the relationship between exactly two variables.
- The right technique depends on whether each variable is numeric or categorical.
- A strong relationship does not automatically prove causation.

### 14.2 Important points to remember

- Use scatter plots for numeric pairs box plots for numeric-categorical pairs and cross-tabulations for categorical pairs.
- Confirm visual patterns with an actual number wherever possible.
- Prioritize checking relationships between the target and each feature.

### 14.3 Quick revision

Bivariate analysis studies how two variables relate to each other using the right chart or statistic for the variable types involved. The next lesson covers Multivariate Analysis extending this idea across many variables at once.

