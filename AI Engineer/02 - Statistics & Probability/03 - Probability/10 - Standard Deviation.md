# Standard Deviation

*AI Engineer › Statistics & Probability › Probability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/standard-deviation

Standard deviation is the square root of variance the concept covered in the previous lesson and it exists for one very practical reason: variance is measured in squared units that are almost never intuitive to reason about directly. Standard deviation undoes that squaring and returns spread to the same units as the original random variable making it the number people actually quote when describing how spread out data is.

![Variance in squared units converted back to standard deviation in original units](../images/standard-deviation/1785178587415-470694356.png)

*Standard deviation as the square root of variance*

---

## 1. Why Standard Deviation Exists

If a dataset of exam scores has a variance of 144 that number is in units of points squared a quantity with no direct physical meaning. Taking the square root 12 converts that spread back into ordinary points directly comparable to the scores themselves. This single act of undoing the squaring is the entire reason standard deviation is defined.

Because of this standard deviation is almost always the number reported in practice on a chart's error bars in a scientific paper's summary statistics or in a dashboard's summary tile while variance remains mostly a stepping stone used in derivations and formulas such as the ones covered in the variance lesson.

Standard deviation is not the same as the average distance from the mean. For the data 2 4 4 4 5 5 7 9 the mean is 5 and the average absolute distance from it is 1.5 while the standard deviation is 2. Squaring before averaging gives the far away values 2 and 9 extra weight so standard deviation is always at least as large as the mean absolute deviation.

---

## 2. The Definition

Standard deviation usually written as the Greek letter sigma is defined as the nonnegative square root of variance. Since variance is itself an expectation of a squared deviation standard deviation can be written directly in terms of the original random variable too.

```text
sigma = sqrt(Var(X))
sigma = sqrt( E[(X - E[X])**2] )

# worked with numbers
variance = 144
std_dev = variance ** 0.5
print(std_dev)   # 12.0
```

Because variance can never be negative being built from squared terms its square root is always a well defined real number and by convention standard deviation is always reported as the nonnegative root.

> **A concrete example**
> 
> A variance of 25 square points converts to a standard deviation of exactly 5 points a number that can now be compared directly and meaningfully against the original exam scores rather than against an oddly scaled squared unit.

---

## 3. Standard Deviation in Code

Every numerical library that provides variance also provides standard deviation directly computed simply as the square root of the same underlying calculation and the same population versus sample distinction from the variance lesson carries over here.

```python
import numpy as np

data = np.array([2, 4, 4, 4, 5, 5, 7, 9])
population_std = np.std(data)          # sqrt of population variance, divides by n
sample_std = np.std(data, ddof=1)      # sqrt of sample variance, divides by (n - 1)
print(population_std, round(sample_std, 4))      # 2.0 2.1381
```

The scipy.stats module exposes standard deviation for named distributions the same way it exposes mean and variance computed analytically from the distribution's parameters rather than estimated from samples.

```python
from scipy import stats
normal = stats.norm(loc=0, scale=3)
print(normal.std())   # 3.0, matches the scale parameter directly
```

Watch for the same sample versus population divisor distinction covered in the variance lesson numpy defaults to the population divisor n while pandas defaults to the sample divisor n minus 1 and mixing the two conventions unknowingly is a common source of small but confusing discrepancies.

---

## 4. Scaling and Shifting

Because standard deviation is a square root of variance and variance scales with the square of a constant multiplier standard deviation itself scales linearly not quadratically. Multiplying a random variable by a constant a multiplies its standard deviation by the absolute value of a and adding a constant shift does not change standard deviation at all exactly mirroring the shift invariance of variance covered in the previous lesson.

```text
SD(a*X + b) = abs(a) * SD(X)   # linear scaling, unlike variance's squared scaling
# shifting by b never changes spread, only location
```

Shifting every value by a constant amount adding 10 to every score for instance changes the mean but leaves standard deviation completely unaffected since the spread of the values relative to each other never changes only their location does.

---

## 5. The Empirical Rule: 68 95 99.7

For data that follows an approximately normal bell shaped distribution standard deviation has a remarkably convenient interpretation known as the empirical rule. About 68 percent of values fall within one standard deviation of the mean about 95 percent fall within two standard deviations and about 99.7 percent fall within three standard deviations.

| Range around the mean | Approximate coverage |
|---|---|
| Mean plus or minus 1 sigma | 68 percent |
| Mean plus or minus 2 sigma | 95 percent |
| Mean plus or minus 3 sigma | 99.7 percent |

This rule only holds for roughly normal distributions it does not automatically apply to skewed or heavy tailed data but it is common enough in practice from measurement error to many natural phenomena that it serves as a fast mental benchmark for how unusual a given observation actually is.

This rule gives a fast rough way to judge whether a new observation is unusual a value more than 2 standard deviations from the mean already sits outside the middle 95 percent of a roughly normal distribution worth a second look.

---

## 6. Visualizing Spread with Standard Deviation

A useful way to build intuition is to picture two bell curves with the same mean but different standard deviations one narrow and tall one wide and flat both enclosing the same total area of 1 as required for every valid density in the continuous random variables lesson.

![Two bell curves with the same mean but different standard deviations](../images/standard-deviation/inline-52.svg)

*A small standard deviation produces a tall narrow curve a large standard deviation produces a wide flat curve*

A taller narrower bell curve signals a smaller standard deviation values clustering tightly around the mean while a shorter wider bell curve signals a larger standard deviation values spreading out much further in both directions.

---

## 7. Z Scores and Standardization

Standardization converts a raw value into a z score by subtracting the mean and dividing by the standard deviation producing a value expressed purely in units of how many standard deviations it sits away from the mean regardless of the original variable's scale.

```text
z = (x - mean) / std_dev

# worked example
x = 82
mean = 70
std_dev = 6
z = (x - mean) / std_dev
print(z)   # 2.0, meaning 82 sits exactly two standard deviations above the mean
```

---

### 7.1 Why Standardization Enables Fair Comparison

A z score of 2.0 means the same thing regardless of whether the underlying variable is exam scores house prices or sensor readings that is precisely why standardization is the standard way to compare values that live on completely different original scales.

---

## 8. Standardization Before PCA

The PCA intuition lesson in the linear algebra module and the variance lesson just before this one both explain that principal component analysis maximizes variance along each retained direction. If the input features are left on wildly different original scales for example monthly salary in rupees and years of experience the feature with the larger raw scale will dominate the variance calculation purely because of its units not because it actually carries more information.

Standardizing every feature to zero mean and unit standard deviation before running PCA removes this scale dependence so that the directions of maximum variance PCA discovers reflect genuine structure in the data rather than an artifact of measurement units.

```python
import numpy as np
from sklearn.preprocessing import StandardScaler
from sklearn.decomposition import PCA

# columns: monthly salary in rupees, years of experience
X_raw = np.array([[45000, 2], [52000, 3], [61000, 5], [58000, 6],
                  [75000, 8], [70000, 9], [90000, 11], [85000, 12]], dtype=float)

pca_raw = PCA(n_components=2).fit(X_raw)
print(pca_raw.components_[0].round(3))               # [1. 0.]   salary alone

X_scaled = StandardScaler().fit_transform(X_raw)     # zero mean, unit std per feature
pca_scaled = PCA(n_components=2).fit(X_scaled)
print(pca_scaled.components_[0].round(4))            # [0.7071 0.7071]   both features
print(pca_scaled.explained_variance_ratio_.round(3)) # [0.982 0.018]
```

On the raw data the first component points almost entirely along salary simply because rupee values are thousands of times larger than years. After scaling both features get equal weight and the first component captures 98.2 percent of the variance because salary and experience rise together in this data.

Skipping this step lets whichever feature happens to have the largest raw standard deviation dominate every principal component regardless of whether that feature is actually the most informative one in the dataset.

---

## 9. Feature Standardization Before Training

Beyond PCA specifically most machine learning models train faster and more reliably when every input feature has been standardized to have a mean of 0 and a standard deviation of 1. Gradient based optimizers in particular struggle when different features sit on drastically different scales since the loss surface becomes stretched unevenly slowing convergence.

```python
import numpy as np
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler

rng = np.random.default_rng(0)
X = np.column_stack([rng.normal(60000, 15000, 100), rng.normal(5, 2, 100)])
X_train, X_test = train_test_split(X, test_size=0.2, random_state=0)

scaler = StandardScaler()
X_train_scaled = scaler.fit_transform(X_train)
X_test_scaled = scaler.transform(X_test)   # reuse the training mean and std, never refit on test data
print(X_train_scaled.mean(axis=0).round(4), X_train_scaled.std(axis=0).round(4))   # [-0.  0.] [1. 1.]
print(X_test_scaled.mean(axis=0).round(2))   # [-0.26 -0.13], close to 0 but not exactly
```

An important practical detail is that the mean and standard deviation used for standardization must be computed only from the training data and then reused unchanged on validation and test data otherwise information from outside the training set leaks into the modeling process.

Notice in the output that the test set mean is close to 0 but not exactly 0. That is expected and correct. Inside cross validation the easy way to get this right every time is to put StandardScaler and the model together in a scikit-learn Pipeline so the scaler is refit on each training fold only.

---

## 10. Batch Normalization in Neural Networks

Batch normalization applies the same underlying idea standardizing by a mean and a standard deviation inside a neural network itself rather than only at the input. Each layer's activations are normalized using the mean and standard deviation computed across the current training batch then rescaled by learned parameters keeping the distribution of values flowing through the network stable as training progresses.

```python
import numpy as np

# a batch of 4 examples with 2 features each
x = np.array([[1.0, 50.0], [2.0, 60.0], [3.0, 70.0], [4.0, 80.0]])
epsilon = 1e-5
gamma, beta = np.ones(2), np.zeros(2)   # learned scale and shift, start at 1 and 0

batch_mean = x.mean(axis=0)
batch_var = x.var(axis=0)
x_normalized = (x - batch_mean) / np.sqrt(batch_var + epsilon)   # epsilon avoids division by zero
output = gamma * x_normalized + beta
print(output.round(4))
# [[-1.3416 -1.3416]
#  [-0.4472 -0.4472]
#  [ 0.4472  0.4472]
#  [ 1.3416  1.3416]]
```

At inference time a running average of the mean and standard deviation collected during training is used instead of a fresh batch statistic since a single input at inference time has no batch to compute statistics from.

This keeps the scale of activations flowing through a deep network stable layer after layer directly addressing the same kind of training instability that unstandardized raw input features can cause.

---

## 11. Standard Deviation as a Confidence Signal

Beyond describing a fixed dataset standard deviation is also used to express uncertainty around an estimate itself. A model's predicted value reported alongside a standard deviation sometimes called a predictive standard deviation or an error bar communicates how confident that specific prediction is not just what the single best guess happens to be.

Ensemble methods that train several models and look at the spread of their predictions commonly use the standard deviation across ensemble members as a practical proxy for how uncertain the ensemble is about a particular input higher agreement meaning lower standard deviation and lower agreement meaning higher standard deviation.

As a concrete case imagine five models predicting a delivery time. Predictions of 30 31 29 30 and 30 minutes have a standard deviation of about 0.63 minutes so the ensemble largely agrees. Predictions of 20 40 30 25 and 35 minutes have the same mean of 30 but a standard deviation of about 7.07 minutes which signals genuine disagreement and a prediction worth trusting less.

---

## 12. Coefficient of Variation

Comparing standard deviations directly only makes sense when the two datasets share the same units and a similar scale. The coefficient of variation standard deviation divided by the mean removes that dependency by expressing spread as a fraction of the average size making it possible to compare variability across datasets with completely different units or magnitudes.

```python
import numpy as np
stock_a = np.array([100, 102, 98, 101, 99])   # mean 100, standard deviation about 1.41
stock_b = np.array([10, 12, 8, 11, 9])        # mean 10, the same standard deviation
cv_a = np.std(stock_a) / np.mean(stock_a)
cv_b = np.std(stock_b) / np.mean(stock_b)
print(round(cv_a, 4), round(cv_b, 4))   # 0.0141 0.1414, stock_b is relatively 10 times more volatile
```

> **A concrete example**
> 
> Stock A has a standard deviation of about 1.4 around a mean of 100 while stock B has a standard deviation of about 1.4 around a mean of only 10. Their raw standard deviations look identical but stock B's coefficient of variation is 10 times larger correctly signaling it is proportionally far more volatile.

---

## 13. A Worked Example

Recall the typo counting example from the variance lesson where a random variable X representing typos per paragraph had a computed variance of 0.61. Taking the square root gives a standard deviation of about 0.78 typos a number that is now directly comparable to the expected count of 0.7 typos itself unlike the variance figure of 0.61 typos squared.

```python
import math
variance = 0.61
std_dev = math.sqrt(variance)
print(round(std_dev, 3))   # 0.781
```

This is exactly the kind of conversion that makes standard deviation the number worth quoting in a report or a dashboard: a typical paragraph's typo count sits within roughly 0.78 typos of the expected 0.7 a much more directly meaningful statement than quoting the variance alone.

Carrying a worked example through from variance to standard deviation like this is the best way to internalize that they are not two separate calculations standard deviation is always just the final square root step applied to an already computed variance.

---

## 14. Common Mistakes

- Applying the 68 95 99.7 empirical rule to data that is heavily skewed or has heavy tails when the rule is only reliable for roughly normal distributions.
- Confusing standard deviation with standard error. The standard error is the standard deviation of a sample mean which equals sigma divided by the square root of n as follows from the sigma squared over n result in the variance lesson.
- Fitting a StandardScaler separately on training and test data rather than fitting once on training data and reusing those same statistics on the test set.
- Reporting standard deviation without also reporting the mean it is centered on since the same standard deviation can describe very different situations depending on the scale of the mean.
- Assuming a larger standard deviation always signals a problem when for many naturally variable quantities a wide spread is simply an accurate description of real variation not an error.

When data is clearly not normal there is still a guarantee called Chebyshev's inequality. For any distribution at all at least 75 percent of values lie within 2 standard deviations of the mean and at least about 89 percent lie within 3. These bounds are weaker than 95 and 99.7 percent but they never fail.

---

## 15. Practice: Standardize a Dataset

Try the following exercise. Given a small array of exam scores compute the mean and standard deviation convert every score to a z score by hand using the standardization formula and confirm the result matches what scikit-learn's StandardScaler produces automatically.

```python
import numpy as np
from sklearn.preprocessing import StandardScaler

scores = np.array([[62], [70], [75], [88], [95]])

mean = scores.mean()
std_dev = scores.std()
z_by_hand = (scores - mean) / std_dev

scaler = StandardScaler()
z_from_sklearn = scaler.fit_transform(scores)

print(z_by_hand.flatten())
print(z_from_sklearn.flatten())   # should match z_by_hand closely
```

Both lines print [-1.3352 -0.6676 -0.2503 0.8345 1.4186] up to rounding because StandardScaler performs exactly the subtract the mean and divide by the standard deviation step covered throughout this lesson. Note that it divides by the population standard deviation (ddof 0) like numpy's default std so it will not match pandas .std() which uses n minus 1.

---

## Key Takeaway

Standard deviation exists to solve a single practical problem: variance is measured in squared units and is hard to interpret directly while its square root standard deviation returns spread to the original meaningful scale of the data. From the 68 95 99.7 empirical rule for roughly normal distributions to z score standardization standard deviation is the version of spread that people actually read report and reason about day to day.

In AI practice specifically standard deviation underlies feature standardization before training the scaling step that keeps PCA and gradient based optimizers well behaved and it appears conceptually inside batch normalization that continuously standardizes activations as they flow through a neural network. Together expectation variance and standard deviation form a small but complete toolkit for summarizing where a random variable centers how far it spreads and in what units that spread should be understood.

