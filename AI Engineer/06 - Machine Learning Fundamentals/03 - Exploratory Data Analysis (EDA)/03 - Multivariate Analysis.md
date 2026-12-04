# Multivariate Analysis

*AI Engineer › Machine Learning Fundamentals › Exploratory Data Analysis (EDA)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/multivariate-analysis

The previous lesson covered relationships between two columns. This lesson expands that to relationships across three or more columns at once.

![Three or more variables examined together all at once](../images/multivariate-analysis/1785841464924-344573384.png)

*This is exactly what multivariate analysis does: it looks at several variables simultaneously not just one or two.*

---

## 1. Introduction

### 1.1 What is it?

Multivariate analysis studies the relationships among three or more variables at the same time. In EDA this usually means looking at many pairs together in one view or checking how the relationship between two variables changes across a third.

### 1.2 Why does it exist?

Some patterns only become visible when several variables are considered together. Looking at just two variables at a time can miss them entirely.

### 1.3 Why should you learn it?

Real problems almost always involve many variables acting together. A third variable can hide a real pattern or create a fake one and the two variable view from the previous lesson cannot tell you which is happening.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A doctor rarely diagnoses a condition using just one symptom. They consider age symptoms test results and history together. Multivariate analysis works the same way looking at many signals at once.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A company notices that neither customer age nor income alone predicts who will churn. But looking at age income and usage frequency together reveals a clear pattern among a specific group.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without multivariate analysis a team might miss an important pattern that only shows up when several variables combine in a specific way.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Pair plot | A grid of scatter plots showing every pair of numeric variables at once with histograms on the diagonal |
| Correlation matrix | A table of correlation values for every pair of numeric columns |
| Heatmap | A colour coded grid that shows a matrix such as a correlation matrix |
| Interaction | A pattern where the effect of one variable depends on the value of another |
| Confounding variable | A third variable that affects both variables you are comparing and can create or hide a relationship |
| Simpson's paradox | A trend that appears in every group but reverses when the groups are combined |
| Multicollinearity | Two or more features that carry almost the same information because they are very highly correlated |

### 3.2 Fundamental principles

A pattern involving three variables can look completely different or even invisible when only two of them are examined.

Three tools cover most multivariate EDA. A correlation matrix and heatmap give a fast overview of every numeric pair. A pair plot shows the actual shapes behind those numbers. A pivot table or a plot coloured by a third column shows whether a relationship changes from one group to another. In seaborn passing hue with a column name to pairplot colours every point by that column.

![Pair plots heatmaps and grouped comparisons as tools for multivariate analysis](../images/multivariate-analysis/1785740328028-554811566.png)

*These three tools cover most of the common ways to explore relationships across several variables at once.*

### 3.3 Important components

- Pair plots showing every variable pair in one grid.
- Heatmaps showing correlation strength across many variables at once.
- Grouped comparisons showing how a relationship changes across a third category.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Select a group of related variables you want to explore together.
> - Build a pair plot or heatmap to see the overall picture.
> - Look for a pattern that only appears when combining multiple variables.
> - Confirm the pattern by grouping data along a third variable.

### 4.2 Internal processing

![Two variables alone showing no clear pattern but adding a third variable revealing a clear group pattern](../images/multivariate-analysis/1785740329779-10055192.png)

*This exact situation a hidden pattern that only appears with a third variable is why multivariate analysis matters so much.*

The pivot table is the workhorse here. pivot_table groups the rows by two columns at once and computes a summary such as the mean in every cell. If the numbers in a row change direction from one column to the next you are looking at an interaction. If the overall average tells a different story from every group you may be looking at Simpson's paradox.

### 4.3 Data flow

Several columns from the same dataset are examined together. Numeric columns go into a correlation matrix and a pair plot. A categorical column is then used as the third variable either as hue in a plot or as a grouping key in a pivot table. Whatever looks interesting is confirmed with exact numbers before it influences a feature decision.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers relationships across many columns. The next lesson moves to summarizing data using key descriptive numbers.

![This lesson covering relationships across many columns with the next lesson covering summarizing data with key numbers](../images/multivariate-analysis/1785740331477-677598254.png)

*After exploring relationships visually the next lesson introduces the numeric summaries that make those patterns precise.*

### 5.2 Component interaction

- Patterns found here often directly inform which combined features to create in Module 4.
- The correlation values shown in heatmaps here connect to covariance analysis later in this module and to correlation based feature selection in Module 8.
- Interaction patterns found here can guide algorithm choice in later modules.

### 5.3 Scalability considerations

Pair plots grow fast. With 10 columns a pair plot already has 100 panels. Use the heatmap to pick a handful of interesting columns and sample a large dataset down to a few thousand rows before plotting.

### 5.4 Where it fits in production

Multivariate exploration happens mostly before the first model is built. It is not thrown away afterwards though. The pairs and interactions you found become checks to repeat when new data arrives because a relationship that held last year can weaken or flip.

---

## 6. Examples

### 6.1 Beginner example

With many columns start by ranking every numeric pair by the strength of its correlation. numeric_only skips the text column and the upper triangle keeps each pair once.

```python
import numpy as np
import pandas as pd

flats = pd.DataFrame({
    "city": ["Pune", "Pune", "Mumbai", "Mumbai", "Delhi", "Delhi", "Pune", "Mumbai"],
    "area_sqft": [600, 900, 550, 1000, 800, 1200, 750, 650],
    "bedrooms": [1, 2, 1, 3, 2, 3, 2, 1],
    "age_years": [12, 5, 20, 3, 8, 2, 15, 18],
    "rent_k": [14, 22, 30, 65, 25, 45, 17, 38]
})

corr = flats.corr(numeric_only=True)
upper = corr.where(np.triu(np.ones(corr.shape, dtype=bool), k=1))
pairs = upper.stack().dropna().sort_values(key=abs, ascending=False)
print(pairs.round(2))
print()
print(flats.groupby("city")["rent_k"].mean().round(1))
```

Running this prints:

```text
area_sqft  bedrooms     0.94
           age_years   -0.89
bedrooms   age_years   -0.86
           rent_k       0.61
area_sqft  rent_k       0.57
age_years  rent_k      -0.43
dtype: float64

city
Delhi     35.0
Mumbai    44.3
Pune      17.7
Name: rent_k, dtype: float64
```

Area and bedrooms move together at 0.94 so they carry much the same information which is called multicollinearity. Rent relates only moderately to area at 0.57. The city averages explain why. Mumbai flats are small but costly so city is a third variable that changes the area and rent relationship. A heatmap would never show this because city is not numeric.

### 6.2 Intermediate example

Spend alone barely separates churners from loyal customers. Adding age group shows two opposite patterns that cancel out when the groups are mixed.

```python
import pandas as pd

customers = pd.DataFrame({
    "age_group": ["Under 30"] * 6 + ["30 plus"] * 6,
    "monthly_spend": ["Low", "Low", "Low", "High", "High", "High"] * 2,
    "churned": [0, 0, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0]
})

print("Churn rate by spend alone:")
print(customers.groupby("monthly_spend")["churned"].mean().round(2))
print()
print("Churn rate by age group and spend together:")
print(customers.pivot_table(index="age_group", columns="monthly_spend", values="churned", aggfunc="mean").round(2))
```

Running this prints:

```text
Churn rate by spend alone:
monthly_spend
High    0.50
Low     0.67
Name: churned, dtype: float64

Churn rate by age group and spend together:
monthly_spend  High   Low
age_group                
30 plus         0.0  1.00
Under 30        1.0  0.33
```

On its own spend looks weak at 50 against 67 percent. Together with age the picture is sharp. Young high spenders always churned here while older high spenders never did. This is an interaction and a model needs both columns or a combined feature to learn it.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A famous medical study compared two kidney stone treatments. Treatment B had the better recovery rate overall. Yet treatment A did better for small stones and also for large stones. The reason was that doctors gave A to more of the hard large stone cases. Stone size was a confounding variable and only a three variable view revealed it. The code below reproduces the numbers.

```python
import pandas as pd

trials = pd.DataFrame({
    "stone_size": ["Small", "Small", "Large", "Large"],
    "treatment": ["A", "B", "A", "B"],
    "patients": [87, 270, 263, 80],
    "recovered": [81, 234, 192, 55]
})

overall = trials.groupby("treatment")[["recovered", "patients"]].sum()
print("Overall recovery rate:")
print((overall["recovered"] / overall["patients"]).round(3))
print()
trials["rate"] = (trials["recovered"] / trials["patients"]).round(3)
print("Recovery rate within each stone size:")
print(trials.pivot(index="stone_size", columns="treatment", values="rate"))
```

Running this prints:

```text
Overall recovery rate:
treatment
A    0.780
B    0.826
dtype: float64

Recovery rate within each stone size:
treatment       A      B
stone_size              
Large       0.730  0.688
Small       0.931  0.867
```

This is Simpson's paradox. Any time a group comparison matters such as a new feature in an A/B test or a treatment check whether a third variable is distributed differently across the groups.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example building a pair plot and a correlation heatmap for several variables together. Both charts are saved as image files so the script runs anywhere. In a notebook you can call plt.show() instead.

```python
import matplotlib.pyplot as plt
import pandas as pd
import seaborn as sns

data = pd.DataFrame({
    "age": [22, 35, 45, 23, 52, 40],
    "income": [30000, 60000, 80000, 32000, 95000, 70000],
    "spending_score": [80, 55, 40, 78, 20, 45]
})

grid = sns.pairplot(data)
grid.savefig("pairplot.png")

correlation_matrix = data.corr()
print(correlation_matrix.round(3))

plt.figure(figsize=(5, 4))
sns.heatmap(correlation_matrix, annot=True, cmap="coolwarm", vmin=-1, vmax=1)
plt.tight_layout()
plt.savefig("heatmap.png")
```

Running this saves pairplot.png and heatmap.png and prints:

```text
                  age  income  spending_score
age             1.000   1.000          -0.996
income          1.000   1.000          -0.995
spending_score -0.996  -0.995           1.000
```

### 7.2 Code explanation

- sns.pairplot builds a grid of scatter plots for every pair of numeric columns with a histogram of each column on the diagonal. It returns a grid object whose savefig writes the image.
- data.corr() computes the Pearson correlation for every pair of numeric columns.
- sns.heatmap draws that matrix as a colour grid. annot writes the numbers in each cell and vmin and vmax fix the colour scale from minus 1 to plus 1 so colours mean the same thing across charts.
- Values near plus or minus 1 between two features warn of redundant features. Values near 0 suggest no straight line relationship.
- In this small sample age and income rise together almost perfectly at 1.000 after rounding and both fall as spending_score rises. In a real project you would keep only one of age and income or combine them since they carry the same information.

### 7.3 Best coding practices

- Limit multivariate plots to a manageable number of variables so patterns stay readable.
- Always follow up a visual pattern with a group-based comparison to confirm it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- seaborn for pairplot heatmap and plots with hue for a third variable.
- pandas for corr pivot_table and crosstab.
- plotly for interactive 3D scatter plots and charts you can hover and zoom.
- scikit-learn PCA which squeezes many correlated columns into a few new ones and is covered later in the course.

### 8.2 Frameworks

seaborn is the most common Python library for multivariate plots because pairplot and heatmap and the hue argument cover most needs in one line each. pandas does the numeric side with corr and pivot_table and crosstab. For datasets with dozens of columns analysts often add automated profiling reports from ydata-profiling which compute correlations across every column pair.

### 8.3 Tools

Interactive plotting tools like plotly let you rotate a three dimensional scatter plot and hover over points which helps when a third numeric variable matters.

### 8.4 When to use each

Use a pair plot for a small group of numeric variables and a heatmap when you want a quick overview of many correlations at once. The next lesson covers Statistical Summary introducing key descriptive numbers.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Reveals patterns that simpler two-variable analysis would completely miss.
- Gives a broad overview of how many variables relate to each other at once.

### 9.2 Drawbacks

- Becomes visually cluttered and hard to read with too many variables at once.
- More variables involved makes a pattern harder to explain simply.

### 9.3 Trade-offs

Multivariate analysis reveals deeper patterns. But it trades away the simplicity and easy interpretation of a single bivariate comparison.

### 9.4 Common mistakes

- Trying to include too many variables in one plot making it unreadable.
- Trusting an overall group comparison without checking whether a third variable explains it.
- Keeping two features that are almost perfectly correlated without noticing they say the same thing.
- Mistaking a complex looking pattern for a meaningful one without confirming it with a grouped table.

---

## 10. Best Practices

### 10.1 Industry standards

Start with a correlation heatmap for a broad overview then zoom into specific interesting variable groups.

### 10.2 Optimization techniques

Select a focused subset of variables for pair plots rather than including every column in the dataset.

### 10.3 Performance recommendations

Sample a large dataset down before building pair plots since plotting every row can be slow and unreadable.

---

## 11. Real Company Usage

### 11.1 Google

Google's Facets Dive tool lets analysts position thousands of rows by one variable colour them by a second and split them into panels by a third. It was built for exactly this kind of multivariate exploration.

### 11.2 OpenAI

OpenAI's scaling laws paper studied model size dataset size and compute together. It showed how loss depends on combinations of them which a single pair could not show.

### 11.3 Meta

Meta's open source HiPlot tool draws parallel coordinates plots so researchers can compare many hyperparameters and the resulting score together in one chart.

### 11.4 Netflix

Recommendation teams at streaming services look at genre device and time of day together. A drama may be popular on TV in the evening but not on mobile during the commute and only a multivariate view shows that.

### 11.5 Amazon

Retailers like Amazon look at price category and season together because a discount that lifts sales in one season or category may do nothing in another.

### 11.6 Microsoft

Power BI from Microsoft includes a Key influencers visual that looks at many columns together to find which ones and which combinations most affect a chosen outcome.

### 11.7 Production architecture

Findings from multivariate analysis often shape which combined features get engineered into a production feature store.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a pair plot and heatmap for a dataset with at least four numeric columns.

### 12.2 Step-by-step implementation

1. Load a dataset with several numeric columns and at least one categorical column.
2. Build a correlation heatmap with numeric_only set to True for a quick overview.
3. Build a pair plot of four or five interesting columns with hue set to the categorical column.
4. Build a pivot table of the target across two other columns and look for an interaction.
5. Note any feature pairs above about 0.9 correlation and any pattern that appears only within groups.

### 12.3 Production-ready approach

A production-ready approach documents which variable combinations mattered most so future feature engineering decisions stay grounded in real findings.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is passing text columns to corr. Since pandas 2.0 DataFrame.corr raises an error when the frame has non numeric columns. Pass numeric_only set to True or select the numeric columns first.

### 13.2 Debugging techniques

If a heatmap looks strange check the dtypes and the number of rows behind each value. Columns with many missing values give correlations based on fewer rows than you think.

### 13.3 Monitoring

Periodically re-check important multivariate patterns as new data arrives since relationships can shift over time.

### 13.4 Logging

Keep a written record of which multivariate patterns were discovered and how they influenced feature decisions.

### 13.5 Security

Be careful when combining several personal attributes together since combinations can sometimes reveal sensitive information.

### 13.6 Cost optimization

Focusing analysis on a smaller well-chosen group of variables saves significant compute and time compared to analyzing everything at once.

---

## 14. Summary

### 14.1 Key takeaways

- Multivariate analysis studies relationships among three or more variables together.
- Some patterns only appear when several variables are considered at once.
- Pair plots and heatmaps are the most common tools for this kind of exploration.

### 14.2 Important points to remember

- Keep the number of variables in a single plot manageable.
- Confirm visual patterns with a group-based comparison.
- Document important multivariate findings for future reference.

### 14.3 Quick revision

Multivariate analysis studies how three or more variables relate together often revealing patterns invisible to simpler analysis. The next lesson covers Statistical Summary introducing the key numbers used to describe data.

