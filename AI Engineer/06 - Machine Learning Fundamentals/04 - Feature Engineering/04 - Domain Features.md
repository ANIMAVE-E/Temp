# Domain Features

*AI Engineer › Machine Learning Fundamentals › Feature Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/domain-features

The previous lesson covered general-purpose extraction techniques. This lesson focuses on a more specific idea: features shaped directly by real business or industry knowledge.

![Domain knowledge combined with raw data to produce a feature that reflects real expertise](../images/domain-features/1785841522326-328146859.png)

*This is exactly what a domain feature is: one shaped by real subject matter expertise not just generic data manipulation.*

---

## 1. Introduction

### 1.1 What is it?

A domain feature is a feature designed using real expert knowledge about the specific industry or problem a model is being built for. It is usually a ratio or a rule or a known formula from that field. Debt to income in lending and BMI in health and strike rate in cricket are all domain features. Each one combines raw columns in the exact way experts already think about the problem.

### 1.2 Why does it exist?

General-purpose techniques cannot capture knowledge specific to a field like medicine or finance. A model given only monthly income and EMI as two separate columns has to learn their ratio on its own from data. A tree model needs many splits to approximate a ratio and a linear model cannot represent it at all. Handing the model the ratio directly fills exactly that gap.

### 1.3 Why should you learn it?

Domain features are often the single highest-impact features in a real project since they encode knowledge no generic technique could discover on its own. They also make a model easier to explain because a loan officer already understands what a high debt to income ratio means.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Body Mass Index or BMI is a domain feature. It divides weight in kilograms by height in metres squared. The formula was proposed by Adolphe Quetelet in the 1830s and is still the standard first screen for weight related health risk. It encodes medical knowledge into a single useful number.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A retail team knows from experience that customers who buy during a sale are more likely to return an item. Encoding "purchased during a sale" as a feature captures knowledge a generic algorithm would likely miss.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without domain features a model is limited to patterns it can discover purely from the numbers missing valuable knowledge that real experts already understand.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Domain knowledge | Real-world expertise about a specific industry or problem |
| Domain feature | A feature built directly from that real-world expertise |
| Subject matter expert | A person with deep practical knowledge of the problem area |

### 3.2 Fundamental principles

The best domain features usually come from talking to people who deeply understand the problem not from data alone. A domain rule is also tied to its context. The WHO adult BMI cut off for overweight is 25. Indian clinical guidelines use lower cut offs of 23 for overweight and 25 for obesity because Asian Indians face higher health risk at the same BMI. Copying the wrong cut off into a feature quietly changes what it means.

![Industry expertise business rules and expert intuition as sources for domain features](../images/domain-features/1785741122986-451328666.png)

*These three sources together are where most genuinely valuable domain features actually come from.*

### 3.3 Important components

- Established formulas from a specific field like BMI in medicine.
- Business rules that reflect known company policy or behavior.
- Expert intuition gathered by talking directly to people who know the problem well.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Talk to people who deeply understand the specific problem area.
> - Identify known formulas rules or patterns relevant to the problem.
> - Translate that knowledge into a calculable feature.
> - Validate the new domain feature against the target just like any other feature.

### 4.2 Internal processing

![Height and weight alone combining using a known medical formula to become BMI a feature doctors already trust](../images/domain-features/1785741124377-959749217.png)

*This is a perfect example of domain knowledge being translated directly into a genuinely useful feature.*

### 4.3 Data flow

Raw data combines with real-world domain knowledge to produce a feature that encodes expert understanding directly into the dataset.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers features guided by expert knowledge. The next lesson covers features built from combining variables together called interaction features.

![This lesson covering features guided by expert knowledge with the next lesson covering features built from combining variables](../images/domain-features/1785741125828-929088285.png)

*Domain features often naturally combine multiple variables setting up the interaction features covered next.*

### 5.2 Component interaction

- Domain features often combine several raw columns similar to the interaction features covered in the next lesson.
- A well-designed domain feature can reduce the need for many separate weaker generic features.
- Domain knowledge gathered here also helps interpret model behavior later covered in Module 22 on explainable AI.

### 5.3 Scalability considerations

Domain feature calculations are usually simple formulas so they scale easily even to very large datasets.

### 5.4 Where it fits in production

Production systems calculate domain features using the exact same formulas validated during development applied consistently to new data.

---

## 6. Examples

### 6.1 Beginner example

Calculating BMI from height in centimetres and weight in kilograms and then turning it into a category with the Indian cut offs. pd.cut assigns each BMI to a band and right=False makes each band include its lower edge.

```python
import pandas as pd

patients = pd.DataFrame({
    "height_cm": [165, 158, 172, 180],
    "weight_kg": [60, 62, 78, 72],
})

height_m = patients["height_cm"] / 100
patients["bmi"] = (patients["weight_kg"] / height_m ** 2).round(1)
patients["bmi_class_india"] = pd.cut(
    patients["bmi"],
    bins=[0, 18.5, 23, 25, 100],
    labels=["underweight", "normal", "overweight", "obese"],
    right=False,
)
print(patients)

# Output
#    height_cm  weight_kg   bmi bmi_class_india
# 0        165         60  22.0          normal
# 1        158         62  24.8      overweight
# 2        172         78  26.4           obese
# 3        180         72  22.2          normal
```

Notice the second and third patients. With the global WHO bands they would be normal and overweight. With the Indian bands they are overweight and obese. The domain context changes the feature.

### 6.2 Intermediate example

Building lending features the way an Indian credit team thinks. FOIR or Fixed Obligation to Income Ratio adds up all monthly EMIs including the new loan and divides by monthly income. Credit utilisation divides the card balance by the card limit. A simple business rule then flags risky applicants. The thresholds here are illustrative and each lender sets its own.

```python
import pandas as pd

applicants = pd.DataFrame({
    "monthly_income": [80000, 45000, 120000, 30000],
    "existing_emi": [20000, 22000, 15000, 3000],
    "new_loan_emi": [10000, 6000, 25000, 4000],
    "card_limit": [200000, 50000, 300000, 40000],
    "card_balance": [40000, 46000, 60000, 5000],
})

applicants["foir"] = ((applicants["existing_emi"] + applicants["new_loan_emi"]) / applicants["monthly_income"]).round(2)
applicants["credit_utilisation"] = (applicants["card_balance"] / applicants["card_limit"]).round(2)
applicants["high_risk"] = ((applicants["foir"] > 0.5) | (applicants["credit_utilisation"] > 0.8)).astype(int)

print(applicants[["foir", "credit_utilisation", "high_risk"]])

# Output
#    foir  credit_utilisation  high_risk
# 0  0.38                0.20          0
# 1  0.62                0.92          1
# 2  0.33                0.20          0
# 3  0.23                0.12          0
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Credit scoring models use domain features like debt to income ratio and credit utilisation. FICO publicly lists amounts owed including utilisation as about 30 percent of its score. These ratios came from decades of lending experience long before machine learning.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example calculating BMI a classic domain feature from height and weight. The result is rounded to one decimal because that is how BMI is reported in practice.

```python
import pandas as pd

data = pd.DataFrame({
    "height_m": [1.75, 1.60, 1.80],
    "weight_kg": [70, 55, 95]
})

data["bmi"] = (data["weight_kg"] / (data["height_m"] ** 2)).round(1)

print(data)

# Output
#    height_m  weight_kg   bmi
# 0      1.75         70  22.9
# 1      1.60         55  21.5
# 2      1.80         95  29.3
```

### 7.2 Code explanation

- The BMI formula divides weight in kilograms by height in metres squared.
- The ** operator squares every height value at once and the division runs row by row across the whole column.
- The third person has a BMI of 29.3. Raw height and weight alone do not make that health risk obvious to a model but the ratio does.

### 7.3 Best coding practices

- Document the source and reasoning behind every domain feature clearly.
- Validate a domain feature against the target just like any generically created feature.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas for calculating domain-specific formulas across a dataset.
- Industry libraries that ship ready formulas such as TA-Lib and pandas-ta for trading indicators like RSI and moving averages.

### 8.2 Frameworks

There is no single dedicated framework for domain features. They are built using standard tools guided by real expertise.

### 8.3 Tools

Collaboration with subject matter experts is the most valuable tool for designing genuinely strong domain features.

### 8.4 When to use each

Use domain features whenever a well-established formula or business rule exists for the problem. The next lesson covers Interaction Features built from combining variables together.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Often produces some of the most powerful high-impact features in a project.
- Encodes real expert knowledge that a purely data-driven approach could easily miss.

### 9.2 Drawbacks

- Requires access to real domain expertise that is not always available.
- A domain formula from one context might not transfer well to a different one.

### 9.3 Trade-offs

Domain features often deliver the strongest results. But they require real collaboration with experts that takes more time than purely automated feature generation.

### 9.4 Common mistakes

- Skipping conversations with domain experts and relying only on generic techniques.
- Applying a domain formula outside the context it was originally designed for such as WHO BMI bands for an Indian patient population.
- Dividing by a column that can be zero such as income for a student which gives infinite values. Guard ratios against zero denominators.

---

## 10. Best Practices

### 10.1 Industry standards

Involve subject matter experts early when designing features for a specialized problem area.

### 10.2 Optimization techniques

Reuse well-established trusted domain formulas rather than inventing new ones from scratch.

### 10.3 Performance recommendations

Prioritize domain features early in a project since they often deliver more value than many rounds of generic feature engineering.

---

## 11. Real Company Usage

### 11.1 Home Credit Default Risk on Kaggle

In the public Home Credit Default Risk competition on Kaggle popular notebooks added ratios like credit amount to income and annuity to income. Many shared solutions started their feature engineering with exactly these lending ratios before trying anything automated.

### 11.2 FICO score factors

FICO publishes the broad weights behind its credit score. Payment history is about 35 percent and amounts owed is about 30 percent and length of credit history is about 15 percent. Each of these is a domain feature built from raw account records.

### 11.3 RFM analysis in marketing

Recency and Frequency and Monetary value is a decades old marketing technique for scoring customers. Retail and e-commerce teams still build these three domain features before training churn or lifetime value models.

### 11.4 WHO and Indian BMI bands

The WHO defines adult BMI bands for underweight and normal and overweight and obese. Indian consensus guidelines lower the overweight and obese cut offs for Asian Indians. Health models in India should use the bands that match their population.

### 11.5 Cricket analytics

Strike rate is runs per 100 balls and economy rate is runs conceded per over. Fantasy cricket and broadcast analytics models use these domain features instead of raw run and ball counts.

### 11.6 FOIR in Indian lending

Indian banks and NBFCs check the Fixed Obligation to Income Ratio before approving a loan. It is a direct example of a business rule that becomes a feature in a credit model.

### 11.7 Production architecture

Production feature stores commonly document the domain reasoning behind key features preserving that expert knowledge for future teams.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Design and calculate a domain feature for a real dataset using a known formula or business rule.

### 12.2 Step-by-step implementation

1. Choose a dataset from a field with well-known formulas like health or finance.
2. Research or recall a relevant established domain formula.
3. Calculate that feature from the existing columns.
4. Check whether the new domain feature relates meaningfully to the target.

### 12.3 Production-ready approach

A production-ready approach documents the source and reasoning behind each domain feature clearly so future team members understand why it exists.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is applying a domain formula with the wrong units like mixing centimetres and metres in a BMI calculation. Height in centimetres gives BMI values around 0.002 instead of around 22 which a quick describe() call will reveal.

### 13.2 Debugging techniques

If a domain feature produces strange values double check that all inputs use the units the formula actually expects.

### 13.3 Monitoring

Monitor domain feature values in production for unexpected changes that might indicate an upstream data problem.

### 13.4 Logging

Log the source and formula behind each domain feature clearly in project documentation.

### 13.5 Security

Be careful that domain features involving sensitive attributes like health data are handled with proper care and compliance.

### 13.6 Cost optimization

A strong domain feature can sometimes replace several weaker generic features simplifying and speeding up the overall pipeline.

---

## 14. Summary

### 14.1 Key takeaways

- Domain features encode real expert knowledge directly into the data.
- They often deliver more value than purely generic feature engineering.
- Collaboration with subject matter experts is key to designing strong domain features.

### 14.2 Important points to remember

- Use well-established trusted formulas whenever they exist for the problem.
- Document the reasoning behind every domain feature clearly.
- Validate domain features against the target like any other feature.

### 14.3 Quick revision

Domain features encode real business or industry expertise directly into the data often becoming some of the most valuable features in a project. The next lesson covers Interaction Features built from combining variables together.

