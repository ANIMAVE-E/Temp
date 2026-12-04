# Covariance Analysis

*AI Engineer › Machine Learning Fundamentals › Exploratory Data Analysis (EDA)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/covariance-analysis

The previous lesson summarised one column at a time with numbers like the mean and standard deviation. This lesson moves to pairs of columns. Covariance measures whether two numeric columns rise and fall together. It is also the raw quantity that correlation is built from.

![Two variables being checked for whether they move together](../images/covariance-analysis/1785841471291-582687365.png)

*This is exactly what covariance analysis captures: the direction in which two variables tend to change together.*

---

## 1. Introduction

### 1.1 What is it?

Covariance measures how two variables vary together. For each row you take how far x is from its mean and how far y is from its mean and multiply the two. Covariance is the average of those products. In symbols the sample covariance is cov(x, y) = Σ (xᵢ − x̄)(yᵢ − ȳ) / (n − 1). The result is in the units of x multiplied by the units of y.

### 1.2 Why does it exist?

Variance tells you how one column spreads. Many questions in ML need to know how columns spread together. Do two features carry the same information? In which direction does the data spread the most? Covariance answers these and the covariance matrix collects the answer for every pair of columns in one table.

### 1.3 Why should you learn it?

Covariance is not just an EDA number. Principal Component Analysis in Module 9 works by finding the eigenvectors of the covariance matrix. Gaussian models and the Mahalanobis distance used in anomaly detection rely on it. Understanding it now makes those later lessons feel natural rather than magical.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think about temperature and cold drink sales at a shop in Chennai. On hotter than average days sales are usually higher than average. Both deviations are positive so their product is positive. On cooler days both deviations are negative and the product is again positive. Averaging these products gives a positive covariance. If one went up while the other went down the products would be negative and so would the covariance.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An analyst has a dataset with study hours and exam scores and hours spent on the phone. She wants to know which pairs move together and in which direction before building a model. The covariance matrix gives the direction for every pair at once. Converting it to correlation then tells her how strong each relationship is on a common scale.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Covariance is the building block. Correlation is covariance divided by the two standard deviations. PCA is a decomposition of the covariance matrix. Without covariance these ideas are just formulas to memorise.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Covariance | The average product of the deviations of two variables from their means |
| Positive covariance | Above average values of one tend to come with above average values of the other |
| Negative covariance | Above average values of one tend to come with below average values of the other |
| Near zero covariance | No straight line tendency. A curved relationship can still exist |
| Variance | The covariance of a variable with itself |
| Covariance matrix | A square symmetric table with variances on the diagonal and covariances off the diagonal |
| Sample covariance | Divides by n minus 1. This is what pandas and np.cov use by default |

### 3.2 Fundamental principles

Covariance tells you direction reliably but its size depends on units. Measure area in square feet instead of square metres and the covariance grows about ten times while the relationship has not changed at all. Correlation fixes this by dividing covariance by the standard deviations of both columns which always gives a value between minus 1 and plus 1.

![Raw covariance value divided by both standard deviations to produce a standardized correlation value](../images/covariance-analysis/1785740619337-348825473.png)

*This is exactly how correlation is calculated. It takes covariance and rescales it into an easy comparable number.*

### 3.3 Important components

- The sign of covariance which shows the direction of a relationship.
- The size of covariance which depends on units and cannot be compared across pairs directly.
- The diagonal of the covariance matrix which holds each column's variance.
- The standard deviations which turn covariance into correlation.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pick the numeric columns you want to study.
> - Subtract each column's mean from its values.
> - Multiply the deviations row by row for each pair and sum them.
> - Divide by n minus 1 to get the sample covariance.
> - Read the sign for direction.
> - Divide by both standard deviations to get correlation if you need strength.

### 4.2 Internal processing

![Positive covariance meaning the variables move in the same direction and negative covariance meaning they move in opposite directions](../images/covariance-analysis/1785740620941-611443720.png)

*The sign of covariance is the most directly useful piece of information it gives you.*

### 4.3 Data flow

The data flows from raw columns to centred columns with the mean removed. Centred columns are multiplied pairwise and averaged into the covariance matrix. That matrix is either rescaled into a correlation matrix for EDA or passed on to methods like PCA.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Covariance sits between the single column summaries of the previous lesson and the many column methods that come later. Variances from the statistical summary sit on its diagonal. Correlation and PCA are both built on top of it.

### 5.2 Component interaction

- Covariance matrices are the mathematical foundation for Principal Component Analysis covered in Module 9.
- Dividing covariance by the standard deviations gives the correlation you used in bivariate and multivariate analysis.
- Feature selection by correlation in Module 8 builds directly on these numbers.
- The next lesson on feature relationships uses these ideas to decide which features help a model and which are redundant.

### 5.3 Scalability considerations

A covariance matrix for p columns has p times p entries and costs about n times p squared operations to compute. For 10 columns that is trivial. For 10,000 columns such as gene expression or text features the matrix has 100 million entries. At that scale people use randomised PCA or work with smaller feature sets.

### 5.4 Where it fits in production

In production covariance usually lives inside other steps. A fitted PCA or a Gaussian anomaly detector stores the covariance or its eigenvectors learned from the training data. New data is transformed with those stored values and is never used to recompute them on the fly.

---

## 6. Examples

### 6.1 Beginner example

Compute covariance by hand for five students and check it against NumPy. The products of deviations are all zero or positive so the covariance is positive.

```python
import numpy as np

hours = np.array([1, 2, 3, 4, 5])
score = np.array([52, 55, 61, 64, 68])

dx = hours - hours.mean()
dy = score - score.mean()
print("Products:", (dx * dy).tolist())
cov_manual = (dx * dy).sum() / (len(hours) - 1)
print("Manual covariance:", cov_manual)
print("np.cov result:", np.cov(hours, score)[0, 1])
```

```text
Products: [16.0, 5.0, 0.0, 4.0, 16.0]
Manual covariance: 10.25
np.cov result: 10.25
```

### 6.2 Intermediate example

Show that the size of covariance depends on units while correlation does not. Area is converted from square feet to square metres. One square foot is about 0.0929 square metres.

```python
import pandas as pd

flats = pd.DataFrame({
    "area_sqft": [550, 700, 850, 1000, 1200],
    "rent_inr": [15000, 18000, 23000, 26000, 31000],
})
flats["area_sqm"] = flats["area_sqft"] * 0.0929

print("Cov using sq ft:", round(flats["area_sqft"].cov(flats["rent_inr"]), 1))
print("Cov using sq m: ", round(flats["area_sqm"].cov(flats["rent_inr"]), 1))
print("Corr using sq ft:", round(flats["area_sqft"].corr(flats["rent_inr"]), 4))
print("Corr using sq m: ", round(flats["area_sqm"].corr(flats["rent_inr"]), 4))
```

```text
Cov using sq ft: 1605000.0
Cov using sq m:  149104.5
Corr using sq ft: 0.9974
Corr using sq m:  0.9974
```

The covariance drops from about 16 lakh to about 1.5 lakh only because the unit changed. Correlation stays at 0.9974 in both cases. This is the main reason correlation is used to compare strength.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Modern portfolio theory introduced by Harry Markowitz in 1952 uses the covariance matrix of asset returns to measure the risk of a portfolio. Two stocks with negative covariance tend to move in opposite directions so holding both reduces overall risk. Portfolio and risk tools still use covariance matrices for this today.

---

## 7. Code Implementation

### 7.1 Complete implementation

This example builds a covariance matrix for three columns then turns it into a correlation matrix by hand. It also shows that the covariance of standardised data is exactly the correlation.

```python
import numpy as np
import pandas as pd

data = pd.DataFrame({
    "hours_studied": [1, 2, 3, 4, 5, 6, 7, 8],
    "exam_score": [50, 55, 60, 65, 70, 78, 85, 90],
    "phone_hours": [6, 6, 5, 5, 4, 3, 2, 2],
})

cov = data.cov()
print("Covariance matrix:")
print(cov.round(2))

std = np.sqrt(np.diag(cov))
corr_from_cov = cov / np.outer(std, std)
print()
print("Correlation built from covariance:")
print(corr_from_cov.round(3))
print()
print("Matches data.corr():", np.allclose(corr_from_cov, data.corr()))

standardized = (data - data.mean()) / data.std()
print("Covariance of standardized data equals correlation:",
      np.allclose(standardized.cov(), data.corr()))
```

```text
Covariance matrix:
               hours_studied  exam_score  phone_hours
hours_studied           6.00       34.93        -3.93
exam_score             34.93      204.70       -23.16
phone_hours            -3.93      -23.16         2.70

Correlation built from covariance:
               hours_studied  exam_score  phone_hours
hours_studied          1.000       0.997       -0.977
exam_score             0.997       1.000       -0.986
phone_hours           -0.977      -0.986        1.000

Matches data.corr(): True
Covariance of standardized data equals correlation: True
```

### 7.2 Code explanation

- data.cov() returns the sample covariance matrix. The diagonal holds the variances so hours_studied has variance 6.0.
- hours_studied and exam_score have a positive covariance of 34.93. phone_hours has negative covariance with both.
- np.diag(cov) pulls out the variances and their square roots are the standard deviations.
- Dividing every entry by the product of the two standard deviations gives correlation which matches data.corr().
- After standardising each column to mean 0 and standard deviation 1 the covariance matrix equals the correlation matrix. This is why PCA is usually run on standardised data.

### 7.3 Best coding practices

- Use correlation not raw covariance when comparing relationship strength across different pairs.
- Remember that np.cov treats each row as a variable by default. Pass two 1D arrays or set rowvar=False for a table with columns as variables.
- Standardise features before PCA unless all columns share the same units.
- Handle missing values first. pandas cov uses pairwise complete rows which means different entries can come from different numbers of rows.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas for Series.cov and DataFrame.cov.
- NumPy for np.cov and the linear algebra used on covariance matrices such as np.linalg.eigh.
- scikit-learn for sklearn.covariance which includes EmpiricalCovariance and LedoitWolf and MinCovDet for robust estimates.

### 8.2 Frameworks

scikit-learn's PCA works on the centred data and its fitted components are the eigenvectors of the covariance matrix. Its EllipticEnvelope anomaly detector fits a robust covariance and flags points with a large Mahalanobis distance.

### 8.3 Tools

Seaborn heatmaps display covariance or correlation matrices visually. For large sample matrices the Ledoit Wolf shrinkage estimator gives a more stable covariance when there are many columns compared to rows.

### 8.4 When to use each

| Situation | Use |
|---|---|
| Direction of a relationship | Sign of covariance or correlation |
| Comparing strength across pairs | Correlation |
| Input to PCA or Mahalanobis distance | Covariance matrix usually of standardised data |
| Many columns and few rows | Shrinkage covariance such as LedoitWolf |
| Data with outliers | Robust covariance such as MinCovDet |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Forms the mathematical foundation for several important machine learning techniques.
- Clearly shows the direction of a relationship between two variables.

### 9.2 Drawbacks

- Its raw value depends on the units of the original variables making direct comparison difficult.
- Harder to interpret at a glance compared to a standardized correlation value.

### 9.3 Trade-offs

Covariance keeps the original units which is exactly what PCA and portfolio risk need. Correlation drops the units which makes it easy to read and compare. Use covariance when a method needs the scale and correlation when a person needs to read the strength.

### 9.4 Common mistakes

- Comparing raw covariance values across pairs with different units.
- Reading a large covariance as a strong relationship when it only reflects large units.
- Reading zero covariance as no relationship when the pattern is curved such as y equal to x squared on symmetric data.
- Passing a DataFrame to np.cov without rowvar=False and getting a matrix of rows instead of columns.

---

## 10. Best Practices

### 10.1 Industry standards

Use correlation for everyday relationship checks in EDA and keep covariance for methods that need it such as PCA and Gaussian models.

### 10.2 Optimization techniques

Standardise variables first when you want covariance values that are comparable across pairs. The covariance of standardised variables is the correlation.

### 10.3 Performance recommendations

Compute the covariance matrix once and reuse it. Use np.linalg.eigh rather than eig on covariance matrices since they are symmetric and eigh is faster and more stable.

---

## 11. Real Company Usage

### 11.1 Portfolio risk

Markowitz's mean variance portfolio theory measures risk as w transpose Σ w where Σ is the covariance matrix of asset returns and w holds the weights. It earned him a share of the 1990 Nobel Prize in economics and is still taught and used in finance.

### 11.2 Eigenfaces

The eigenfaces method from Turk and Pentland in 1991 recognised faces by computing the covariance of face images and keeping its top eigenvectors. It is a classic real use of covariance based PCA.

### 11.3 scikit-learn

scikit-learn ships a full sklearn.covariance module with empirical and shrinkage and robust estimators. Its EllipticEnvelope uses a robust covariance estimate to detect outliers.

### 11.4 Kalman filters

Kalman filters used in GPS and vehicle navigation keep a covariance matrix that describes the uncertainty of the current estimate. Each new sensor reading updates both the estimate and its covariance.

### 11.5 Gaussian models

Gaussian mixture models and Gaussian Naive Bayes describe each cluster or class with a mean and a covariance. In scikit-learn GaussianMixture lets you choose full or diagonal or tied or spherical covariance which controls the shape of each cluster.

### 11.6 Mahalanobis distance

The Mahalanobis distance measures how far a point is from the centre of the data while accounting for covariance between columns. It is a standard tool for multivariate outlier detection.

### 11.7 Production architecture

In production pipelines the covariance matrix or the eigenvectors derived from it are learned once from training data and stored with the model. Every incoming record is transformed with those stored values.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a covariance matrix for a dataset with at least four numeric columns. Convert it to correlation and show how a change of units affects one but not the other.

### 12.2 Step-by-step implementation

1. Load a dataset with four or more numeric columns such as the scikit-learn diabetes dataset.
2. Compute data.cov() and read the signs of each pair.
3. Convert the covariance matrix to correlation by dividing by the outer product of standard deviations.
4. Multiply one column by 100 and recompute both matrices to see which one changes.
5. Standardise the data and confirm its covariance matches the correlation matrix.

### 12.3 Production-ready approach

A production-ready approach computes covariance only where a method needs it such as before PCA. It fits on the training split only and stores the result with the model so that test and live data never influence it.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is calling np.cov on a 2D array of rows and columns without rowvar=False. NumPy treats each row as a variable and returns a matrix the size of the number of rows. Another bug is mixing population and sample covariance since np.cov and pandas use n minus 1 while some formulas use n.

### 13.2 Debugging techniques

If a covariance based method behaves oddly check the shape of the matrix first and then whether features were standardised. One feature measured in rupees can dominate a PCA purely because of its large variance.

### 13.3 Monitoring

When a model stores a covariance matrix compare it with the covariance of recent data from time to time. A large change means the relationships between features have shifted and the model may need retraining.

### 13.4 Logging

Log the shape and the feature order of any stored covariance matrix. Applying it to columns in a different order gives silently wrong results.

### 13.5 Security

Covariance of sensitive attributes such as salary and health indicators can reveal private patterns when computed over very small groups. Share aggregated statistics only for groups large enough to protect individuals.

### 13.6 Cost optimization

For very wide data compute covariance only on the features you need or use randomised methods. Reusing a precomputed matrix saves repeated work.

---

## 14. Summary

### 14.1 Key takeaways

- Covariance is the average product of the deviations of two variables from their means.
- Its sign gives the direction of a relationship but its size depends on units.
- Correlation is covariance divided by both standard deviations.
- The covariance matrix holds variances on its diagonal and drives PCA and Gaussian models.

### 14.2 Important points to remember

- Use correlation for everyday relationship comparisons.
- Use covariance directly only when a specific technique requires it.
- The sign of covariance shows the direction of a relationship.

### 14.3 Quick revision

Covariance measures how two variables move together in raw units and correlation is its standardised form. The covariance matrix sits under PCA and Mahalanobis distance and portfolio risk. The next lesson covers feature relationships and how to use them to choose useful features.

