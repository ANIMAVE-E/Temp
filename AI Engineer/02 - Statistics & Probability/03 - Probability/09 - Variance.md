# Variance

*AI Engineer › Statistics & Probability › Probability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/variance

Variance measures how spread out a random variable's outcomes are around its expected value the concept covered in the previous lesson. Two random variables can share the exact same expectation while behaving very differently one hugging its average tightly and the other swinging widely away from it and variance is the number that captures that difference. This lesson builds directly on expectation and its square root standard deviation is covered right after this lesson.

![Each outcome's squared distance from the mean averaged into a variance](../images/variance/1785178572560-881357234.png)

*Variance as the average squared deviation from the mean*

---

## 1. What Variance Measures

Variance quantifies spread how far a random variable's outcomes typically fall from its own expected value. A small variance means outcomes cluster tightly around the mean a large variance means outcomes are frequently far away from it in either direction.

Two random variables with identical expectations can have wildly different variances. A bet on a fair coin that pays 1 or minus 1 and a bet on the same coin that pays 1000 or minus 1000 both have an expected value of 0. The first has a variance of 1 and the second a variance of 1000000 so one is barely risky and the other can wipe out a month's salary on a single toss.

It helps to think of variance as answering the question how far on average does this random variable typically stray from its own center with the emphasis on typically since any single outcome can still land arbitrarily far from the mean.

---

## 2. The Definition: Expected Squared Deviation

Variance is formally defined as the expectation of the squared deviation of a random variable from its own mean. Written out Var(X) equals E of the quantity (X minus E[X]) squared an expectation of an expectation one layer wrapped around another.

```text
Var(X) = E[ (X - E[X])**2 ]
# deviation = X - E[X]
# squared deviation = deviation ** 2
# variance = the expected value of that squared deviation
```

Squaring the deviation serves two purposes: it makes every term nonnegative so that positive and negative deviations from the mean cannot cancel each other out and it penalizes large deviations more heavily than small ones since squaring grows faster than linear distance.

Because the deviation term is itself wrapped in an outer expectation variance is called the second central moment of the distribution because it averages the squared distance from the mean. The mean itself is the first moment and E[X squared] on its own is the second raw moment.

---

## 3. Why Squaring Instead of Absolute Value

Absolute deviation the expectation of the absolute value of X minus E[X] would also make every term nonnegative and is in fact a valid alternative measure of spread called mean absolute deviation. Variance uses squaring instead because squared terms are differentiable everywhere that matters enormously for optimization algorithms used throughout machine learning while absolute value has a sharp corner at zero that complicates gradient based methods.

Squaring also connects variance neatly to the geometry of least squares and to the algebra of covariance matrices that is part of why variance rather than mean absolute deviation became the standard measure of spread across statistics.

For independent random variables there is a neat geometric picture. Var(X + Y) equals Var(X) plus Var(Y) which is the Pythagorean theorem in disguise: standard deviations combine like the two sides of a right angled triangle. Two independent measurement errors with standard deviations 3 and 4 add up to a total error with standard deviation 5 not 7.

Mean absolute deviation still appears occasionally in robust statistics precisely because it is less sensitive to a single extreme outlier than variance whose squaring amplifies the influence of any unusually large deviation far more than a linear absolute value would.

---

## 4. The Computational Shortcut

Expanding the squared deviation formula algebraically produces an equivalent and often more convenient way to compute variance: the expectation of X squared minus the square of the expectation of X.

```python
import numpy as np
# Var(X) = E[(X - E[X])**2] expands to E[X**2] - E[X]**2

x = np.array([1, 2, 3, 4, 5, 6])
probs = np.array([1/6] * 6)
E_x = np.dot(x, probs)
E_x2 = np.dot(x**2, probs)
variance = E_x2 - E_x**2
print(round(variance, 4))   # 2.9167 for a fair six sided die, exactly 35/12
```

The shortcut is the handiest form for working by hand and for proofs. Numerical libraries are more careful though. np.var first computes the mean and then averages the squared deviations because the shortcut subtracts two huge numbers that are nearly equal and can lose all precision in floating point. The block below shows the shortcut returning 0.0 for data whose true variance is 1.25.

```python
import numpy as np
data = 1e9 + np.array([1.0, 2.0, 3.0, 4.0])   # e.g. timestamps or large IDs
shortcut = (data**2).mean() - data.mean()**2
print(shortcut, np.var(data))   # 0.0 1.25, the shortcut lost everything to rounding
```

When data arrives as a stream too large to hold in memory the safe one pass method is Welford's algorithm. It keeps a running mean and a running sum of squared deviations and updates both with each new value so it never subtracts two huge totals.

---

## 5. Variance of a Constant

A constant c never deviates from its own value so its variance is exactly 0. This might look like a trivial edge case but it is a useful sanity check and it shows up as a base case in larger derivations for example when separating a random variable into a deterministic part and a genuinely random part.

```text
Var(c) = E[(c - E[c])**2] = E[(c - c)**2] = E[0] = 0
```

More generally adding a constant to a random variable does not change its variance at all since shifting every outcome by the same amount shifts the mean by that same amount too leaving every deviation from the mean completely unchanged.

This zero variance property is also why a feature column that never changes across a training set contributes nothing useful to a model a fact revisited later in this lesson in the context of variance based feature selection.

---

## 6. How Variance Behaves Under Scaling and Sums

Unlike expectation variance does not scale linearly. Multiplying a random variable by a constant a multiplies its variance by a squared not by a because the constant gets squared inside the deviation term.

```text
Var(a*X + b) = a**2 * Var(X)   # the additive constant b drops out entirely

Var(X + Y) = Var(X) + Var(Y)                 # only when X and Y are independent
Var(X + Y) = Var(X) + Var(Y) + 2*Cov(X, Y)   # true in general
```

The extra covariance term in the general sum formula is the key difference from expectation's linearity covered in the expectation lesson. Variance of a sum equals the sum of variances only under independence or more precisely whenever the covariance between the two variables is zero.

It is worth remembering the asymmetry here: expectation cares only about the coefficient a itself while variance cares about a squared so doubling a random variable quadruples its variance even though it only doubles its expected value.

---

## 7. Variance of a Sample Mean

A direct and practically important consequence of the scaling rule covered above concerns the variance of a sample mean. If X1 through Xn are independent draws from the same distribution with variance sigma squared the variance of their average shrinks as n grows specifically it equals sigma squared divided by n.

This is exactly why collecting more data produces a more reliable estimate of a population mean the sample mean stays centered on the same true expectation covered in the expectation lesson but its own spread around that expectation keeps shrinking as more independent observations are averaged together.

```python
# Var(sample mean) = Var(X) / n
import numpy as np
sigma2 = 4.0
for n in [10, 100, 10000]:
    variance_of_mean = sigma2 / n
    print(n, variance_of_mean)   # shrinks as n grows
```

---

## 8. Variance Thresholding for Feature Selection

Variance also shows up as a practical low cost feature selection technique. A feature column that takes nearly the same value across every training example has a variance close to 0 and by the earlier discussion of variance of a constant a genuinely constant feature carries no information at all for a model to learn from.

Variance thresholding removes features whose variance falls below a chosen cutoff before training even begins a cheap first pass that requires no knowledge of the target label unlike most other feature selection methods which need to inspect the relationship between each feature and the outcome being predicted.

```python
import numpy as np
from sklearn.feature_selection import VarianceThreshold

X_train = np.array([[1.0, 0.0, 3.2],
                    [1.0, 1.0, 2.9],
                    [1.0, 0.0, 4.1],
                    [1.0, 1.0, 3.6]])   # first column never changes

selector = VarianceThreshold(threshold=0.01)
X_reduced = selector.fit_transform(X_train)   # drops near constant columns
print(selector.variances_.round(4))   # [0.     0.25   0.2025]
print(X_reduced.shape)                # (4, 2)
```

---

## 9. Variance in Code

Numerical libraries provide variance directly and it is worth knowing that they distinguish between the population variance dividing by n and the sample variance dividing by n minus 1 to correct for a small downward bias when estimating from a limited sample.

```python
import numpy as np

data = np.array([2, 4, 4, 4, 5, 5, 7, 9])
population_variance = np.var(data)          # divides by n
sample_variance = np.var(data, ddof=1)      # divides by (n - 1)
print(population_variance, round(sample_variance, 4))  # 4.0 4.5714
```

The scipy.stats module also exposes variance for named distributions directly computed analytically rather than from raw samples useful whenever the underlying distribution is known exactly rather than only observed through data.

```python
from scipy import stats
binomial = stats.binom(n=10, p=0.3)
print(binomial.var())   # n * p * (1 - p) = 2.1
```

The difference between dividing by n and by n minus 1 becomes negligible for large datasets but can noticeably bias a variance estimate on small samples that is why most statistical software defaults to the n minus 1 version unless told otherwise.

---

## 10. Variance and Principal Component Analysis

Variance is not only a statistics concept it is literally the quantity that principal component analysis optimizes covered in the PCA intuition and eigenvalues lessons of the linear algebra module. The first principal component is defined as the direction along which the projected data has the largest possible variance and each subsequent component maximizes remaining variance subject to being orthogonal to the ones before it.

The eigenvalues of the covariance matrix that PCA decomposes are themselves variances specifically the variance of the data once projected onto each corresponding eigenvector direction that is why sorting eigenvalues from largest to smallest identifies the directions carrying the most information. This is a direct practical link between the abstract variance formula in this lesson and a widely used dimensionality reduction technique.

This also explains why it is standard practice to examine the proportion of total variance explained by the first few principal components a direct practical readout of how much of the original spread in the data survives the dimensionality reduction.

---

## 11. Bias Variance Tradeoff in Machine Learning

A trained model's prediction error can be decomposed into three parts: bias variance and irreducible noise. Bias measures how far a model's average prediction is from the truth while variance here measures how much the model's predictions would change if it were retrained on a different sample of training data.

A high variance model such as a deep decision tree grown without pruning fits the specific training data very closely but produces very different predictions if the training set changes slightly a symptom called overfitting. A high bias model such as a plain linear model applied to a strongly nonlinear relationship is stable across different training sets but systematically wrong a symptom called underfitting.

```text
# conceptual decomposition for squared error loss
# Expected test error = Bias^2 + Variance + Irreducible noise
# Regularization typically trades a bit of bias for a large reduction in variance
```

Cross validation is the standard experimental tool for actually observing this tradeoff in practice since retraining a model on several different folds of the same dataset directly reveals how much its predictions vary from fold to fold.

---

## 12. Variance of Gradients in Optimization

Stochastic gradient descent estimates the true gradient of a loss function an expectation over the whole training set using only a small batch of examples at each step. That estimate is itself a random variable across different mini batches and its variance directly affects how noisy and unstable the optimization trajectory looks.

Techniques such as increasing batch size momentum and adaptive learning rate methods like Adam are all in part strategies for controlling the variance of the gradient estimate trading off computation for a smoother lower variance descent toward a minimum.

Variance reduction techniques such as control variates borrowed from Monte Carlo simulation are an active area of research precisely because a lower variance gradient estimate generally allows a larger more efficient learning rate to be used safely.

---

## 13. A Worked Example

Consider a simple random variable X representing the number of typos a short paragraph contains taking values 0 1 or 2 with probabilities 0.5 0.3 and 0.2 respectively. First compute E[X] then compute Var(X) using the computational shortcut.

| x | P(x) | x * P(x) | x^2 * P(x) |
|---|---|---|---|
| 0 | 0.5 | 0 | 0 |
| 1 | 0.3 | 0.3 | 0.3 |
| 2 | 0.2 | 0.4 | 0.8 |

```text
E_x = 0 + 0.3 + 0.4          # = 0.7
E_x2 = 0 + 0.3 + 0.8         # = 1.1
variance = E_x2 - E_x**2     # = 1.1 - 0.49 = 0.61
```

So the expected number of typos is 0.7 and the variance of that count is 0.61 a number that is not directly interpretable in units of typos since it is in squared typos exactly the motivation for standard deviation covered in the next lesson.

If this same paragraph were checked by two independent editors instead of one and their typo counts were averaged the earlier section on the variance of a sample mean explains exactly why that averaged count would itself have a smaller variance than either editor alone. With two independent counts each of variance 0.61 the average has variance 0.61 divided by 2 which is 0.305.

---

## 14. Common Mistakes

- Forgetting to square the deviations and computing the expectation of X minus E[X] directly that always equals exactly 0 and measures nothing about spread.
- Assuming Var(X + Y) always equals Var(X) plus Var(Y) forgetting the covariance term that appears when the variables are not independent.
- Mixing up population variance dividing by n with sample variance dividing by n minus 1 especially when comparing results across different libraries or textbooks.
- Interpreting variance directly on the original scale of the data when it is actually measured in squared units making standard deviation the more directly interpretable quantity.
- Believing that a variance of exactly 0 is unusual when it simply and correctly indicates a constant non random quantity as shown earlier in this lesson.

> **A concrete instance of the sum variance mistake**
> 
> Suppose X and Y both represent the daily temperature reading from two thermometers placed side by side in the same room so they are highly dependent rather than independent. Computing Var(X + Y) as simply Var(X) plus Var(Y) would understate the true variance whenever the covariance between the two readings is positive since the correct formula must add 2 times that covariance term as shown earlier in this lesson.

---

## 15. Practice: Compute Variance Two Ways

Try the following exercise. Generate 10000 samples from a Poisson distribution with a rate parameter of 4 then compute the variance both directly with a library function and manually using the E[X squared] minus E[X] squared shortcut confirming the two methods agree.

```python
import numpy as np

rng = np.random.default_rng()
samples = rng.poisson(lam=4, size=10000)
direct_variance = np.var(samples)

E_x = samples.mean()
E_x2 = (samples**2).mean()
shortcut_variance = E_x2 - E_x**2

print(round(direct_variance, 4), round(shortcut_variance, 4))   # equal, and both close to 4.0, the variance of Poisson(4)
```

For a Poisson distribution specifically the mean and the variance are always equal to the same rate parameter a distinctive property worth checking against your simulated result.

As a follow up try repeating the exercise with a rate parameter of 1 instead of 4 and confirm that the resulting variance shrinks to match the smaller mean consistent with the Poisson distribution property that its mean and variance are always equal.

---

## Key Takeaway

Variance takes the expectation formula from the previous lesson and applies it to squared deviations from the mean producing a single number that captures how spread out a random variable's outcomes tend to be. Its computational shortcut E[X squared] minus E[X] squared makes it efficient to compute and its scaling behavior growing with the square of any linear rescaling is a direct consequence of that squared deviation definition.

Variance shows up throughout AI practice from the bias variance tradeoff that governs model complexity to the variance of gradient estimates in stochastic optimization to being the literal quantity that principal component analysis maximizes along each retained direction. Because variance lives in squared units and is often hard to interpret directly the next lesson introduces standard deviation its square root that returns everything back to the original interpretable scale.

