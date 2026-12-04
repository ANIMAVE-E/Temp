# Chi-Square

*AI Engineer › Machine Learning Fundamentals › Feature Selection* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/chi-square

The previous lesson covered correlation for numeric features. This lesson covers Chi-Square which is the filter statistic for categorical features and a categorical target.

![A categorical feature tested against a categorical target using a chi square test](../images/chi-square/1785841765820-888892988.png)

*This is exactly what the chi square test checks: whether a categorical feature has a genuine association with a categorical target.*

---

## 1. Introduction

### 1.1 What is it?

The Chi-Square test of independence checks whether a categorical feature and a categorical target are related. It compares the counts you actually see in each category combination with the counts you would expect if the two were completely unrelated.

### 1.2 Why does it exist?

Correlation needs numbers on a scale. A column like payment method with values UPI and card and cash on delivery has no natural order so Pearson r means nothing for it. Chi-Square works directly on counts so it fills exactly this gap.

### 1.3 Why should you learn it?

Most business datasets in India are full of categorical columns: city tier and plan type and payment mode and device brand. Chi-Square is the standard quick test for deciding which of them are worth sending to a classifier and it also appears in interviews as the textbook categorical filter.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> To check whether a coin is fair you compare the actual number of heads and tails with what a fair coin would give. If you get 70 heads in 100 tosses the gap from the expected 50 is too big to be chance. Chi-Square applies the same comparison to every cell of a table of feature category versus target class.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A telecom team wants to know if a customer's payment method relates to churn. If cash on delivery customers churn far more often than UPI customers then payment method is a useful feature. Chi-Square tells them whether the difference they see is bigger than random noise.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without Chi-Square teams working with categorical features would lack a straightforward statistically sound way to check their relationship with a categorical target.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Contingency table | A table of counts with feature categories as rows and target classes as columns |
| Observed count (O) | The actual number of rows in a cell of that table |
| Expected count (E) | The count a cell would have if feature and target were unrelated: row total x column total / grand total |
| Chi-Square statistic | The sum over all cells of (O - E)^2 / E. Bigger means a bigger gap from independence |
| Degrees of freedom | (number of rows - 1) x (number of columns - 1). Used to turn the statistic into a p-value |
| p-value | The probability of seeing a gap at least this big if there were really no relationship |
| Cramer's V | An effect size from 0 to 1 that rescales Chi-Square so it does not grow just because the dataset is large |

### 3.2 Fundamental principles

A large gap between observed and expected counts suggests a genuine relationship exists. A small gap suggests the categories are essentially unrelated.

For example if 15% of all customers churn and 40 customers pay by cash on delivery then you expect 0.15 x 40 = 6 of them to churn. If 18 of them actually churned the cell adds (18 - 6)^2 / 6 = 24 to the statistic. Adding such terms over every cell gives the Chi-Square value.

![Observed counts in each category compared against expected counts if unrelated with a big difference meaning a real relationship](../images/chi-square/1785743685769-114950997.png)

*This comparison is exactly what the Chi-Square statistic calculates and summarizes into a single number.*

### 3.3 Important components

- The contingency table showing counts across every feature category and target class.
- The expected counts computed from the row and column totals.
- The Chi-Square statistic and its p-value which say whether the gap is bigger than chance.
- An effect size such as Cramer's V for comparing features fairly on large datasets.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Build a contingency table counting occurrences across feature and target categories.
> - Calculate the expected counts assuming no real relationship exists.
> - Compare observed counts against those expected counts using the Chi-Square formula.
> - Rank categorical features by their resulting Chi-Square score.

### 4.2 Internal processing

![Chi-Square needing categorical data and not being directly for numeric features both leading to checking feature and target types](../images/chi-square/1785743687198-58802116.png)

*This requirement is important to remember. Numeric features generally need to be binned into categories before Chi-Square applies directly.*

Chi-Square needs categories and counts. If a feature is numeric such as age you either bin it into groups first or use ANOVA from the next lesson instead. Also check that most expected counts are at least 5. Categories with very few rows make the test unreliable so merge rare categories into an Other group first.

### 4.3 Data flow

Categorical feature and target values are tabulated together compared against expected counts and reduced into a single rankable Chi-Square score.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers comparing two categorical variables. The next lesson covers a related tool for comparing a numeric variable across categorical groups called ANOVA.

![This lesson covering two categorical variables compared with the next lesson covering a numeric variable across categorical groups](../images/chi-square/1785743688636-852691028.png)

*Chi-Square handles categorical-to-categorical relationships. The next lesson covers the equivalent tool for a mixed numeric-categorical case.*

### 5.2 Component interaction

- Chi-Square complements the correlation-based selection of the previous lesson by covering the categorical case.
- It relies on the one-hot encoding covered in Module 6 because scikit-learn's chi2 expects count-like columns.
- ANOVA in the next lesson covers the remaining case of a numeric feature against a categorical target.

### 5.3 Scalability considerations

Each feature is tested on its own so the cost grows linearly with the number of features. scikit-learn's chi2 works on sparse matrices which is why it is popular for text data with hundreds of thousands of word count columns.

### 5.4 Where it fits in production

Production pipelines apply a fixed validated categorical feature set chosen through Chi-Square testing consistently to every new incoming record.

---

## 6. Examples

### 6.1 Beginner example

Here is the full test done by hand with SciPy on 100 customers. It builds the contingency table and shows the expected counts next to the observed ones.

```python
import numpy as np
import pandas as pd
from scipy.stats import chi2_contingency

data = pd.DataFrame({
    "payment_method": ["upi"] * 60 + ["card"] * 25 + ["cod"] * 15,
    "churned": [0] * 51 + [1] * 9 + [0] * 20 + [1] * 5 + [0] * 6 + [1] * 9,
})

table = pd.crosstab(data["payment_method"], data["churned"])
print("Observed counts:")
print(table)

stat, p_value, dof, expected = chi2_contingency(table)
print("Expected counts if unrelated:")
print(pd.DataFrame(expected, index=table.index, columns=table.columns).round(1))
print(f"Chi-square = {stat:.2f}, dof = {dof}, p-value = {p_value:.4f}")
```

Output:

```text
Observed counts:
churned          0  1
payment_method       
card            20  5
cod              6  9
upi             51  9
Expected counts if unrelated:
churned            0     1
payment_method            
card            19.2   5.8
cod             11.6   3.4
upi             46.2  13.8
Chi-square = 13.89, dof = 2, p-value = 0.0010
```

Cash on delivery (cod) customers churned 9 times when only 3.4 were expected. UPI customers churned less than expected. The statistic of 13.89 with 2 degrees of freedom gives p = 0.001 so payment method is clearly related to churn.

### 6.2 Intermediate example

Now rank several categorical features of a churn dataset at once. The data is simulated so we know that only contract type and complaints really drive churn.

```python
import numpy as np
import pandas as pd
from sklearn.feature_selection import SelectKBest, chi2
from sklearn.preprocessing import OneHotEncoder

rng = np.random.default_rng(3)
n = 2000
data = pd.DataFrame({
    "contract": rng.choice(["monthly", "yearly", "two_year"], n, p=[0.5, 0.3, 0.2]),
    "city_tier": rng.choice(["tier1", "tier2", "tier3"], n),
    "has_complaint": rng.choice(["yes", "no"], n, p=[0.2, 0.8]),
    "favourite_colour": rng.choice(["red", "blue", "green"], n),
})
risk = (0.35 * (data["contract"] == "monthly") + 0.25 * (data["has_complaint"] == "yes") + 0.05)
data["churned"] = (rng.random(n) < risk).astype(int)

encoder = OneHotEncoder(sparse_output=False)
X = encoder.fit_transform(data.drop(columns="churned"))
names = encoder.get_feature_names_out()

selector = SelectKBest(chi2, k=4).fit(X, data["churned"])
ranking = pd.DataFrame({"chi2": selector.scores_, "p_value": selector.pvalues_}, index=names)
print(ranking.sort_values("chi2", ascending=False).round(4).head(8))
print("Kept:", names[selector.get_support()].tolist())
```

Output:

```text
                            chi2  p_value
contract_monthly        152.3738   0.0000
contract_two_year        78.4791   0.0000
contract_yearly          77.9471   0.0000
has_complaint_yes        69.8653   0.0000
has_complaint_no         17.4118   0.0000
city_tier_tier3           1.5529   0.2127
city_tier_tier2           1.3931   0.2379
favourite_colour_green    0.4111   0.5214
Kept: ['contract_monthly', 'contract_two_year', 'contract_yearly', 'has_complaint_yes']
```

The contract and complaint columns score far higher than city_tier and favourite_colour whose p-values are well above 0.05. SelectKBest kept the top 4 one-hot columns. Notice that ranking happens per one-hot column. If you want to keep or drop whole original features you can take the maximum score across each feature's columns.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Text classifiers such as spam or support ticket routers often start with a bag of words matrix of tens of thousands of word counts. SelectKBest with chi2 keeps the few thousand words most linked to the labels before training. This is a classic pattern shown in the scikit-learn documentation for text feature selection.

---

## 7. Code Implementation

### 7.1 Complete implementation

scikit-learn's chi2 treats every input column as a count or frequency. So the right input for a categorical feature is one-hot columns and not label codes. The code below shows why.

```python
import pandas as pd
from sklearn.feature_selection import chi2
from sklearn.preprocessing import OneHotEncoder

data = pd.DataFrame({
    "payment_method": ["card", "cash", "card", "cash", "card", "cash", "upi", "upi", "upi"],
    "churned": [0, 1, 0, 1, 0, 1, 0, 0, 1]
})
y = data["churned"]

for mapping in [{"card": 0, "cash": 1, "upi": 2}, {"cash": 0, "upi": 1, "card": 2}]:
    codes = data["payment_method"].map(mapping).to_frame()
    score, p = chi2(codes, y)
    print("Label codes", mapping, "-> chi2", score.round(3), "p", p.round(3))

encoder = OneHotEncoder(sparse_output=False)
X = encoder.fit_transform(data[["payment_method"]])
scores, p_values = chi2(X, y)
result = pd.DataFrame({"chi2": scores, "p_value": p_values}, index=encoder.get_feature_names_out())
print(result.round(3))
```

Output:

```text
Label codes {'card': 0, 'cash': 1, 'upi': 2} -> chi2 [0.45] p [0.502]
Label codes {'cash': 0, 'upi': 1, 'card': 2} -> chi2 [4.05] p [0.044]
                     chi2  p_value
payment_method_card  2.40    0.121
payment_method_cash  3.75    0.053
payment_method_upi   0.15    0.699
```

### 7.2 Code explanation

- Label encoding turns card and cash and upi into 0 and 1 and 2. chi2 then treats those codes as counts. Just swapping which category gets which code changes the score from 0.45 to 4.05 which proves the label encoded result is meaningless.
- One-hot encoding gives one 0/1 column per category. chi2 then compares how often each category appears in each class which is what we want.
- Each one-hot column gets its own score and p-value. With only nine rows none of them is significant so you should not drop or keep anything on this sample alone.

### 7.3 Best coding practices

- Feed one-hot or count columns to scikit-learn's chi2 and never arbitrary label codes.
- Fit the encoder and the selector on the training split only.
- Look at the p-value and an effect size together. On big data tiny differences become significant.
- Merge rare categories before testing so expected counts stay above about 5.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing chi2 and SelectKBest and SelectPercentile for feature selection.
- SciPy providing chi2_contingency for a full test of independence on a contingency table.
- pandas crosstab for building the contingency table.

### 8.2 Frameworks

A scikit-learn Pipeline can chain a OneHotEncoder with SelectKBest(chi2) and a classifier. Fitting the whole Pipeline inside cross-validation keeps the selection from peeking at validation rows.

### 8.3 Tools

pandas crosstab and a simple bar chart of churn rate per category are the fastest way to see a relationship before running the formal test.

### 8.4 When to use each

Use chi2 from scikit-learn for fast ranking of many one-hot or count columns. Use chi2_contingency from SciPy when you want the proper test for one feature with all its categories. The next lesson covers ANOVA for a numeric feature against a categorical target.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A well-established statistically grounded method for categorical relationships.
- Fast and easy to apply across many categorical features at once.

### 9.2 Drawbacks

- Needs count-like non-negative input so numeric features must be binned and categorical ones one-hot encoded.
- Unreliable when categories have very few rows (expected counts below about 5).
- The statistic grows with sample size so on large data almost everything looks significant.
- Tests each feature alone and misses features that only matter in combination.

### 9.3 Trade-offs

Chi-Square is a well-established reliable tool for categorical relationships. But it trades away direct applicability to numeric data.

### 9.4 Common mistakes

- Applying chi2 to label encoded categories or raw numeric features.
- Treating a tiny p-value on a huge dataset as proof that a feature is strongly useful.
- Ignoring the p-value and comparing raw scores across features with very different numbers of categories.

---

## 10. Best Practices

### 10.1 Industry standards

Encode categorical features as one-hot or counts before using scikit-learn's chi2 and fit the encoding on training data only.

### 10.2 Optimization techniques

Report an effect size such as Cramer's V next to the p-value. It stays comparable across dataset sizes.

```python
import numpy as np
import pandas as pd
from scipy.stats import chi2_contingency

rng = np.random.default_rng(0)
for n in [1000, 100000]:
    city = rng.choice(["metro", "non_metro"], n)
    clicked = (rng.random(n) < np.where(city == "metro", 0.105, 0.100)).astype(int)
    table = pd.crosstab(city, clicked)
    stat, p, dof, _ = chi2_contingency(table, correction=False)
    cramers_v = np.sqrt(stat / (n * (min(table.shape) - 1)))
    print(f"n = {n}: chi2 = {stat:.2f}, p = {p:.4f}, Cramer's V = {cramers_v:.3f}")
```

Output:

```text
n = 1000: chi2 = 0.40, p = 0.5260, Cramer's V = 0.020
n = 100000: chi2 = 9.78, p = 0.0018, Cramer's V = 0.010
```

The click rate gap between metro and non metro users is the same tiny half a percent in both runs. With 100,000 rows the p-value drops below 0.01 but Cramer's V stays close to 0.01 which says the relationship is real but very weak.

### 10.3 Performance recommendations

Combine Chi-Square with correlation-based selection to cover both categorical and numeric features thoroughly.

---

## 11. Real Company Usage

### 11.1 scikit-learn text classification

The scikit-learn documentation shows SelectKBest with chi2 on bag of words features for document classification. This is the most common production use of chi2 selection.

### 11.2 SciPy

scipy.stats.chi2_contingency is the standard implementation of the test of independence and is what most analysts use for a single categorical feature.

### 11.3 Survey and market research

Market research teams cross tabulate survey answers such as age group against brand preference and use Chi-Square to check if the differences are real.

### 11.4 Telecom churn analysis

Churn analysis on public telecom datasets commonly tests contract type and payment method with Chi-Square before modelling. Contract type almost always shows a strong link with churn.

### 11.5 Clinical studies

Medical papers use Chi-Square to compare outcome rates such as recovered or not across treatment groups. It is one of the most reported tests in clinical research.

### 11.6 A/B testing

Product teams compare conversion counts between two page versions with a Chi-Square test on a 2 x 2 table. It is the same test with the version as the feature.

### 11.7 Production architecture

Production pipelines run Chi-Square-based checks automatically before finalizing a categorical feature set for training.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply Chi-Square feature selection to categorical features in a real dataset.

### 12.2 Step-by-step implementation

1. Load a dataset with categorical features and a categorical target such as a telecom churn dataset.
2. One-hot encode the categorical features on the training split.
3. Apply SelectKBest with chi2 and print each column's score and p-value.
4. Check expected counts for rare categories and report Cramer's V for the top features.

### 12.3 Production-ready approach

A production-ready approach documents the exact Chi-Square thresholds used and applies the resulting feature set consistently to new data.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is passing label encoded categories to chi2. The code runs without error but the score depends on the arbitrary order of the codes as shown in section 7.1.

### 13.2 Debugging techniques

If results look strange print the contingency table with pandas crosstab. Look for categories with very few rows and confirm that the input columns are one-hot or counts.

### 13.3 Monitoring

Periodically re-check Chi-Square relationships as new data arrives since category-target relationships can shift over time.

### 13.4 Logging

Log the exact Chi-Square scores and thresholds used for each model version.

### 13.5 Security

A categorical feature such as PIN code or community can be a proxy for a protected attribute. A strong Chi-Square link between such a feature and the target is a fairness warning as much as a selection signal so review it before using it in lending or hiring models.

### 13.6 Cost optimization

Chi-Square testing is computationally cheap adding negligible cost to a feature selection pipeline.

---

## 14. Summary

### 14.1 Key takeaways

- Chi-Square tests whether a categorical feature is related to a categorical target.
- It compares observed counts with the counts expected if they were unrelated.
- scikit-learn's chi2 needs one-hot or count input and not label codes.

### 14.2 Important points to remember

- Use one-hot encoding before chi2.
- Check the p-value together with an effect size like Cramer's V.
- Merge rare categories so expected counts stay above about 5.

### 14.3 Quick revision

Chi-Square measures whether a categorical feature genuinely relates to a categorical target filling the gap correlation leaves for categorical data. The next lesson covers ANOVA for a numeric feature across categorical groups.

