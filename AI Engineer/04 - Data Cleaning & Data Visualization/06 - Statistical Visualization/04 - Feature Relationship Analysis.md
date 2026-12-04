# Feature Relationship Analysis

*AI Engineer › Data Cleaning & Data Visualization › Statistical Visualization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/feature-relationship-analysis

The previous lesson covered outlier visualization spotting unusual values. This lesson covers feature relationship analysis digging deeper into a specific pair of variables to understand the shape strength and direction of how they actually interact.

![Two features flagged as related by a correlation heatmap feature relationship analysis digging into how they actually interact resulting in shape strength and direction of the relationship understood](../images/feature-relationship-analysis/1785930101131-708606980.png)

*This is exactly what feature relationship analysis does: taking a flagged relationship and understanding it in full visual detail.*

---

## 1. Introduction

### 1.1 What is it?

Feature relationship analysis is the practice of visually exploring a specific pair of variables in depth checking the shape strength direction and any exceptions in how they relate to each other.

### 1.2 Why does it exist?

Feature relationship analysis exists because a single correlation score only captures a straight line summary. Digging deeper visually can reveal a curved relationship a pattern that splits by group or a few exceptions that the score alone would miss. A score of 0 can even hide a perfect curve as the first example below shows.

### 1.3 Why should you learn it?

This builds directly on the correlation heatmap covered earlier in this module. The heatmap tells you which pairs to look at and this lesson shows how to look at them properly. The decisions that follow are real modelling decisions. You may add a squared term for a curved pair or split a model by segment. You may also drop a feature whose apparent effect comes from mixing two groups.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A doctor who sees a lab result flagged as abnormal still looks at the full chart before deciding what it means. Feature relationship analysis gives an analyst that same closer fuller look at a flagged relationship.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A pricing team's correlation heatmap showed a moderate relationship between marketing spend and sales but a closer scatter plot revealed the relationship only held for one product category and was flat for others. That closer look changed how the team allocated the next budget.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The correlation heatmap covered earlier in this module gives a fast overview across many pairs. Feature relationship analysis picks up from there giving the small number of genuinely interesting pairs the deeper look they deserve.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Trend line | A fitted line showing the general direction of a relationship on a scatter plot |
| Grouped relationship | A relationship that differs depending on a category like product type |
| Non-linear relationship | A relationship shaped like a curve rather than a straight line |
| Simpson's paradox | A trend that appears in every group but reverses or disappears when the groups are combined |
| R squared | The share of the variation in y that a fitted line or curve explains from 0 to 1 |

### 3.2 Fundamental principles

A correlation score alone covered earlier is one number summarizing strength. Feature relationship analysis instead gives the full visual detail of shape and exception cases. Three checks matter most. Is the shape straight or curved? Does the relationship hold in every group? Are there a few points that drive the whole trend? Each check needs a chart because none of them can be read from the score.

![A correlation score alone covered earlier being one number summarizing strength compared with feature relationship analysis giving full visual detail of shape and exception cases](../images/feature-relationship-analysis/1785930102967-168203023.png)

*This comparison shows exactly what a deeper look adds: the shape and exceptions a single correlation number cannot show.*

### 3.3 Important components

- A scatter plot or grouped chart showing the raw relationship between the two features directly.
- A trend line summarizing the general direction while still showing individual points.
- Grouping splitting the relationship by a relevant category to check consistency.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start from a correlation score flagged as interesting or strong.
> - Plot the two features against each other directly.
> - Check whether the relationship is linear curved or grouped.
> - Look for points that break the overall pattern.
> - The relationship is understood well enough to inform feature decisions.

### 4.2 Internal processing

You start from a flagged correlation score plot the two features directly check whether the pattern is linear curved or grouped look for points breaking the pattern and the relationship then becomes clear enough to act on.

![Starting from a correlation score flagged as interesting or strong plotting the two features against each other directly checking whether the relationship is linear curved or grouped looking for points that break the overall pattern relationship understood well enough to inform feature decisions](../images/feature-relationship-analysis/1785930104527-161749687.png)

*This flow is exactly the practical process behind moving from a flagged score to a real understanding of a relationship.*

### 4.3 Data flow

Reasons to analyze a feature relationship beyond a single correlation score include revealing a curved relationship a linear score would miss showing whether a relationship holds across all groups or just some and surfacing exceptions worth investigating further.

![Why analyze a feature relationship beyond a single correlation score including revealing a curved relationship a linear score would miss showing whether a relationship holds across all groups or just some and surfacing exceptions worth investigating further](../images/feature-relationship-analysis/1785930106205-741118997.png)

*Recognizing these benefits together is exactly what a developer needs to see why a correlation score alone is only ever a starting point.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Two features flagged for a deeper relationship check get plotted against each other with grouping or trend lines added. Shape strength and any exceptions are reviewed visually feeding that relationship understanding into feature engineering decisions.

![Two features flagged for a deeper relationship check features plotted against each other with grouping or trend lines added shape strength and any exceptions reviewed visually relationship understanding feeds into feature engineering decisions](../images/feature-relationship-analysis/1785930107706-493355264.png)

*This end-to-end view is exactly how feature relationship analysis fits into a real feature engineering workflow.*

### 5.2 Component interaction

- The next lesson covers categorical analysis comparing groups and categories side by side.
- This builds directly on the correlation heatmap covered earlier in this module.
- It also connects to the scatter plot and pair plot covered in the Matplotlib and Seaborn modules both used as the underlying chart type here.

### 5.3 Scalability considerations

Feature relationship analysis scales fine since it focuses on one pair at a time though reviewing many flagged pairs individually still takes real analyst time.

### 5.4 Where it fits in production

Feature engineering workflows use relationship analysis as a manual review step right after an automated correlation heatmap flags candidate pairs.

---

## 6. Examples

### 6.1 Beginner example

Here profit rises with discount up to about 20 percent and then falls. The Pearson score is almost exactly 0 so a heatmap would call this pair unrelated. A straight line fit explains nothing but a degree 2 curve explains over 99 percent of the variation. On a chart sns.regplot(data=df, x="discount_pct", y="profit_k", order=2) draws that curve.

```python
import numpy as np
import pandas as pd

df = pd.DataFrame({"discount_pct": np.arange(0, 41, 5)})
df["profit_k"] = [21, 33, 45, 49, 52, 51, 43, 35, 19]

print("Pearson r:", round(df["discount_pct"].corr(df["profit_k"]), 3))

for degree in (1, 2):
    coeffs = np.polyfit(df["discount_pct"], df["profit_k"], degree)
    fitted = np.polyval(coeffs, df["discount_pct"])
    ss_res = ((df["profit_k"] - fitted) ** 2).sum()
    ss_tot = ((df["profit_k"] - df["profit_k"].mean()) ** 2).sum()
    print(f"degree {degree} fit R^2: {1 - ss_res / ss_tot:.3f}")

```

Output:

```text
Pearson r: -0.015
degree 1 fit R^2: 0.000
degree 2 fit R^2: 0.994

```

### 6.2 Intermediate example

This example shows Simpson's paradox. Inside each category more ad spend goes with more orders. Electronics simply has higher spend and fewer orders than groceries. So the combined data shows a strong negative score that is true for neither group. Coloring the scatter plot by category with hue makes this obvious at once.

```python
import pandas as pd

df = pd.DataFrame({
    "ad_spend_k": [10, 12, 14, 16, 40, 42, 44, 46],
    "orders": [200, 225, 236, 262, 80, 93, 98, 112],
    "category": ["groceries"] * 4 + ["electronics"] * 4,
})

print("Overall r:", round(df["ad_spend_k"].corr(df["orders"]), 2))
for name, group in df.groupby("category"):
    print(f"{name} r:", round(group["ad_spend_k"].corr(group["orders"]), 2))

```

Output:

```text
Overall r: -0.92
electronics r: 0.99
groceries r: 0.99

```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A pricing analyst investigating a flagged correlation between discount percentage and order volume discovers through a grouped scatter plot that the relationship is strong for new customers but nearly flat for repeat customers reshaping the team's discount strategy.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example of a grouped scatter plot with a trend line per group. It also prints each group's slope and correlation so the chart can be backed by numbers.

```python
import numpy as np
import pandas as pd
import seaborn as sns


def analyze_relationship(df, x_col, y_col, group_col):
    grid = sns.lmplot(data=df, x=x_col, y=y_col, hue=group_col, palette=["#2563EB", "#9CA3AF"])
    summary = {}
    for name, group in df.groupby(group_col):
        slope, intercept = np.polyfit(group[x_col], group[y_col], 1)
        summary[name] = {"slope": round(slope, 2), "r": round(group[x_col].corr(group[y_col]), 2)}
    return grid, pd.DataFrame(summary).T


if __name__ == "__main__":
    data = pd.DataFrame({
        "discount_pct": [5, 10, 15, 20, 5, 10, 15, 20],
        "order_volume": [100, 130, 170, 220, 300, 310, 305, 320],
        "customer_type": ["new", "new", "new", "new", "repeat", "repeat", "repeat", "repeat"],
    })

    grid, summary = analyze_relationship(data, "discount_pct", "order_volume", "customer_type")
    grid.savefig("feature_relationship.png")
    print("Overall r:", round(data["discount_pct"].corr(data["order_volume"]), 2))
    print(summary)

```

Output:

```text
Overall r: 0.31
        slope     r
new       8.0  0.99
repeat    1.1  0.83

```

### 7.2 Code explanation

- lmplot builds a scatter plot and fits a linear regression line with a confidence band for each group.
- The hue parameter splits the analysis by customer type. Two clearly different colors are passed because the Blues palette made the two groups hard to tell apart.
- The overall score is only 0.31 but inside each group it is 0.99 and 0.83. The new customer slope of 8 extra orders per discount point is about seven times the repeat customer slope.
- Running this file saves an image with separate trend lines for new and repeat customers and prints the summary table.

### 7.3 Best coding practices

- Always start feature relationship analysis from a pair genuinely flagged as interesting not an arbitrary pair.
- Check for grouped or non-linear patterns before concluding a relationship is simple and consistent.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Seaborn providing lmplot and regplot for scatter plots with fitted trend lines. regplot accepts order for polynomial fits and lowess=True for a smooth curve.
- Statsmodels providing more detailed statistical fitting such as OLS summaries and the LOWESS smoother used by Seaborn.
- scikit-learn providing mutual_info_regression which scores non-linear dependence that Pearson misses.

### 8.2 Frameworks

scikit-learn provides PartialDependenceDisplay in sklearn.inspection. After a model is trained it plots how the prediction changes as one feature changes. That is the model's view of a feature relationship and you will meet it again in the ML and AI Visualization module.

### 8.3 Tools

Exploratory data analysis notebooks commonly use grouped scatter plots and Seaborn's FacetGrid or relplot with col to draw one panel per group. This keeps each group readable when color alone gets crowded.

### 8.4 When to use each

Use feature relationship analysis on a specific pair genuinely flagged as interesting and a correlation heatmap for a first broad overview across many pairs.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Feature relationship analysis reveals a curved relationship a single correlation score would miss.
- It shows whether a relationship holds across all groups or only some informing better feature decisions.

### 9.2 Drawbacks

- It takes more manual time than a broad correlation heatmap so it does not scale to checking every pair.
- A grouped chart with too many groups can become cluttered and hard to read.

### 9.3 Trade-offs

Feature relationship analysis trades the speed of a broad correlation heatmap for a much deeper more reliable understanding of a specific relationship.

### 9.4 Common mistakes

- Trusting a correlation score alone without ever checking the actual shape of the relationship visually.
- Grouping by too many categories at once producing a cluttered chart instead of a clear comparison.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice always follows up a flagged correlation with a direct visual check before making a final feature engineering decision.

### 10.2 Optimization techniques

Focus relationship analysis time on the small number of pairs a correlation heatmap actually flags as interesting not every possible pair.

### 10.3 Performance recommendations

On large datasets a scatter plot with hundreds of thousands of points becomes a solid blob and lmplot slows down. Plot a random sample of rows or use a hexbin or 2D histogram such as sns.histplot with both x and y set. Compute the fitted line on the full data and draw it over the sampled points.

---

## 11. Real Company Usage

### 11.1 Anscombe's quartet

Francis Anscombe's 1973 quartet has four datasets with the same mean variance and correlation of about 0.82. One is a clean line one is a curve one has a single outlier and one is driven by a single extreme point. Only plotting them shows the difference.

### 11.2 Berkeley admissions

A 1975 Science paper by Bickel and colleagues studied 1973 graduate admissions at the University of California Berkeley. Overall admission rates looked lower for women. Department by department the gap mostly disappeared because women had applied more to departments with low admission rates. It is the textbook case of Simpson's paradox.

### 11.3 Datasaurus Dozen

Autodesk Research published the Datasaurus Dozen in 2017. Thirteen datasets share the same summary statistics yet look completely different on a scatter plot. One of them is a dinosaur.

### 11.4 Seaborn documentation

The Seaborn regression tutorial uses the built in tips dataset to show lmplot split by smoker and time. It is a public walkthrough of exactly the grouped relationship check in this lesson.

### 11.5 scikit-learn

The scikit-learn user guide on partial dependence and individual conditional expectation plots shows how one feature's effect on a model can differ across rows. It is the model side version of grouped relationship analysis.

### 11.6 Pricing teams

Retail and e-commerce pricing teams routinely plot discount against volume by customer segment before setting offers. A curved or segment specific response changes how deep a discount is worth giving.

### 11.7 Production architecture

A typical production architecture pairs an automated correlation heatmap step with a manual feature relationship review for the top flagged pairs before finalizing a model's feature set.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool generating a grouped scatter plot with trend lines for a flagged feature pair.

### 12.2 Step-by-step implementation

1. Create a small sample dataset with two related numeric columns and one category column.
2. Write a function building a grouped scatter plot with fitted trend lines using Seaborn.
3. Check whether the relationship's strength and direction differ across groups.
4. Discuss what a correlation heatmap alone would have missed about this relationship.

### 12.3 Production-ready approach

A production-ready approach reviews every flagged correlation visually before it informs a feature engineering decision checking for grouped or non-linear patterns.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is trusting a moderate correlation score as evidence of a consistent relationship when it only holds for one subgroup. The opposite also happens. A combined score can point the wrong way as in Simpson's paradox. Another bug is fitting a straight line to a curved pair and concluding that the feature does not matter.

### 13.2 Debugging techniques

When a flagged relationship seems weaker in practice than its correlation score suggested try grouping the scatter plot by a relevant category to check for a hidden split.

### 13.3 Monitoring

Monitor a key feature relationship over time watching for its shape or strength shifting as new data comes in.

### 13.4 Logging

Log which feature pairs were reviewed in depth and what was found supporting an audit trail of feature engineering decisions.

### 13.5 Security

Grouped charts can expose small groups. A scatter plot split by a rare category such as one small branch or one PIN code may show individual customers. Merge tiny groups into an other bucket before sharing charts built on personal data.

### 13.6 Cost optimization

Focusing deep relationship analysis only on flagged pairs avoids wasting analyst time on relationships unlikely to matter.

---

## 14. Summary

### 14.1 Key takeaways

- Feature relationship analysis digs deeper into a specific pair of variables flagged by a correlation heatmap.
- It reveals shape grouping and exceptions that a single correlation score cannot show. A score near 0 can hide a perfect curve.
- It should focus on genuinely flagged pairs and not every possible combination.

### 14.2 Important points to remember

- Always follow up a flagged correlation with a direct visual check.
- Group by a relevant category to check whether a relationship is consistent split or even reversed.
- The next lesson covers categorical analysis which compares groups and categories side by side.

### 14.3 Quick revision

Feature relationship analysis takes a flagged correlation and examines it visually revealing shape grouping and exceptions a single score cannot show. The next lesson covers categorical analysis comparing groups and categories side by side.

