# Gaussian Processes

*AI Engineer › Machine Learning Fundamentals › Probability-Based Models* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/gaussian-processes

The previous lesson covered Hidden Markov Models that assume a fixed number of discrete hidden states. This final lesson of the module covers Gaussian Processes that instead model a smooth continuous function directly along with genuine uncertainty about it.

![A few observed points defining a distribution over possible functions with uncertainty growing away from the data](../images/gaussian-processes/1785842428394-693767919.png)

*This is exactly what a Gaussian process does: it models a whole distribution of possible functions with confidence shrinking far from known points.*

---

## 1. Introduction

### 1.1 What is it?

A Gaussian Process is a probabilistic model that predicts a value at any point while also expressing how confident it is in that prediction.

Formally a Gaussian process is a distribution over functions. Pick any finite set of input points and the function values there follow a joint multivariate normal (Gaussian) distribution. The process is fully described by a mean function (often just zero or the data mean) and a kernel k(x, x′) that gives the covariance between the function values at x and x′. Points the kernel calls similar get similar values.

### 1.2 Why does it exist?

Most regression models give a single number without saying how much to trust it. A Gaussian process gives a full normal distribution at every input point: a mean and a standard deviation. The standard deviation is small where there is data nearby and large where there is none.

### 1.3 Why should you learn it?

Gaussian processes matter wherever knowing the uncertainty matters as much as the prediction. The main example is Bayesian optimisation from Module 19 where a GP is the standard surrogate model. They are also used in experiment design geostatistics (where the same method is called kriging) and calibration of expensive simulations.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A weather forecaster is far more confident about tomorrow's temperature than about the temperature a month from now. A Gaussian process naturally expresses exactly this kind of growing uncertainty the further a prediction reaches from known data.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team deciding where to run an expensive experiment next wants to know not just the predicted outcome but how uncertain that prediction is to prioritize testing the most uncertain potentially informative regions. Gaussian processes provide exactly this uncertainty estimate.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without Gaussian processes teams would have predictions but no honest sense of how much to trust them in regions far from the data they have already seen.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Kernel (covariance function) | A function giving how similar two inputs are which controls how smooth the predicted function is |
| Length scale | How far apart two inputs can be before their values stop being related |
| Noise level | How much random measurement noise the model assumes on each observation |
| Mean prediction | The GP's best guess at a point |
| Predictive standard deviation | How uncertain the GP is at that point. Mean ± 1.96 standard deviations gives a 95 percent interval |

### 3.2 Fundamental principles

Before seeing data the GP allows many functions that the kernel considers plausible. Conditioning on observed points keeps only the functions that pass near those points. The mean of what remains is the prediction and the spread is the uncertainty. Hyperparameters such as the length scale and noise level are usually learned by maximising the marginal likelihood of the training data.

![Observing a few data points fitting a distribution over all possible functions and predicting both a value and how confident to be](../images/gaussian-processes/1785752927012-275114355.png)

*This distribution-over-functions idea is what allows Gaussian processes to naturally express uncertainty.*

### 3.3 Important components

- The kernel function and its hyperparameters (length scale signal variance and noise level).
- The mean prediction representing the model's best guess at any given point.
- The predictive standard deviation that expresses how much uncertainty surrounds that prediction.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect a set of observed data points.
> - Choose a kernel function defining how smoothly the underlying function should behave.
> - Fit the Gaussian process to combine the kernel with the observed data.
> - Predict both a value and a confidence interval at any new point.

### 4.2 Internal processing

Prediction uses two formulas from the multivariate normal distribution. With K the kernel matrix between training points σ² the noise level and k* the kernel values between training points and a new point x* the mean is k*ᵀ (K + σ²I)⁻¹ y. The variance is k(x*, x*) − k*ᵀ (K + σ²I)⁻¹ k*. Solving with the n × n matrix K is what makes GPs exact and also what makes them slow.

### 4.3 Data flow

Observed data points flow into the kernel-based model that then produces both a predicted value and an uncertainty estimate for any new input point.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Near known data points a Gaussian process's uncertainty band is narrow since it has direct evidence there. Far from known data that band widens considerably honestly reflecting how little the model actually knows in that region.

![Near known data points having a narrow uncertainty band far from known data having a wide uncertainty band and confidence shrinking close to what has been observed](../images/gaussian-processes/1785752925689-62515880.png)

*This shrinking and growing confidence is exactly what makes Gaussian processes so valuable for decisions that depend on knowing how much to trust a prediction.*

### 5.2 Component interaction

- Gaussian processes are the usual surrogate model inside Bayesian optimisation from Module 19. The acquisition function uses the GP's mean and standard deviation to choose the next trial.
- Like Bayesian networks and Hidden Markov Models they describe uncertainty with explicit probability distributions. Here the distribution is over continuous functions instead of discrete variables.
- This closes the Probability-Based Models module. The next module Time Series Machine Learning starts with stationarity.

### 5.3 Scalability considerations

Exact GP training costs O(n³) time and O(n²) memory because of the n × n kernel matrix. A few thousand points is comfortable on a laptop. Tens of thousands needs approximations such as sparse GPs with inducing points or GPU libraries like GPyTorch.

### 5.4 Where it fits in production

Gaussian processes are used in production for small data problems that need uncertainty estimates such as Bayesian optimisation of hyperparameters experiment design sensor calibration and spatial interpolation.

---

## 6. Examples

### 6.1 Beginner example

Compute a GP prediction by hand on three points using the formulas from 4.2 and check it against scikit-learn with the same fixed kernel.

```python
import numpy as np
from sklearn.gaussian_process import GaussianProcessRegressor
from sklearn.gaussian_process.kernels import RBF

def rbf(a, b, length_scale=1.0):
    return np.exp(-0.5 * (a.reshape(-1, 1) - b.reshape(1, -1)) ** 2 / length_scale ** 2)

x_train = np.array([1.0, 2.0, 4.0])
y_train = np.array([0.5, 1.0, -0.5])
x_new = np.array([1.5, 3.0, 7.0])
noise = 1e-6

K = rbf(x_train, x_train) + noise * np.eye(3)
K_star = rbf(x_train, x_new)
weights = np.linalg.solve(K, y_train)

mean = K_star.T @ weights
var = 1.0 - np.sum(K_star * np.linalg.solve(K, K_star), axis=0)
print("By hand    mean:", mean.round(3), " std:", np.sqrt(var).round(3))

gp = GaussianProcessRegressor(kernel=RBF(1.0), alpha=noise, optimizer=None)
gp.fit(x_train.reshape(-1, 1), y_train)
m, s = gp.predict(x_new.reshape(-1, 1), return_std=True)
print("sklearn    mean:", m.round(3), " std:", s.round(3))
```

```text
By hand    mean: [ 0.848  0.314 -0.007]  std: [0.171 0.54  1.   ]
sklearn    mean: [ 0.848  0.314 -0.007]  std: [0.171 0.54  1.   ]
```

At x = 1.5 between two training points the standard deviation is small. At x = 3.0 the nearest point is a whole length scale away so it grows. At x = 7.0 far from all data the mean falls back to the prior mean of zero and the standard deviation reaches the prior value of 1.

### 6.2 Intermediate example

The kernel decides what the GP can extrapolate. Daily orders with a weekly cycle are fitted once with an RBF kernel and once with a periodic ExpSineSquared kernel whose period is 7 days. Both are then asked about days 30 33 and 40.

```python
import numpy as np
from sklearn.gaussian_process import GaussianProcessRegressor
from sklearn.gaussian_process.kernels import RBF, ExpSineSquared, WhiteKernel

days = np.arange(0, 28).reshape(-1, 1)
orders = 100 + 20 * np.sin(2 * np.pi * days.ravel() / 7) + np.random.default_rng(1).normal(0, 2, size=28)
future = np.array([[30], [33], [40]])
truth = 100 + 20 * np.sin(2 * np.pi * future.ravel() / 7)

kernels = {
    "RBF": RBF(length_scale=3.0) + WhiteKernel(1.0),
    "Periodic": ExpSineSquared(length_scale=1.0, periodicity=7.0) + WhiteKernel(1.0),
}
for name, kernel in kernels.items():
    gp = GaussianProcessRegressor(kernel=kernel, normalize_y=True, random_state=0).fit(days, orders)
    mean, std = gp.predict(future, return_std=True)
    print(f"{name:<9} predictions: {mean.round(1).tolist()}  std: {std.round(1).tolist()}")
print("True values:        ", truth.round(1).tolist())
```

```text
RBF       predictions: [99.8, 99.8, 99.8]  std: [14.7, 14.7, 14.7]
Periodic  predictions: [119.6, 79.9, 79.8]  std: [1.6, 1.6, 1.6]
True values:         [119.5, 80.5, 80.5]
```

The RBF kernel only knows that nearby days are similar so beyond the data it falls back to the average with a wide interval. The periodic kernel encodes the weekly pattern and extrapolates it correctly.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Bayesian optimisation services use GPs to decide which configuration to try next. Google's Vizier service described a GP bandit algorithm and DeepMind reported tuning AlphaGo's hyperparameters with GP based Bayesian optimisation.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example. It fits a GP to 12 noisy samples of a sine curve between x = 0 and 6. The kernel combines a signal variance an RBF and a WhiteKernel for noise. The hyperparameters are learned from the data. It then predicts inside and far outside the training range.

```python
import numpy as np
from sklearn.gaussian_process import GaussianProcessRegressor
from sklearn.gaussian_process.kernels import ConstantKernel, RBF, WhiteKernel

rng = np.random.default_rng(0)
X_train = np.sort(rng.uniform(0, 6, size=12)).reshape(-1, 1)
y_train = np.sin(X_train).ravel() + rng.normal(0, 0.1, size=12)

kernel = ConstantKernel(1.0) * RBF(length_scale=1.0) + WhiteKernel(noise_level=0.01)
model = GaussianProcessRegressor(kernel=kernel, normalize_y=True, n_restarts_optimizer=5, random_state=0)
model.fit(X_train, y_train)

print("Learned kernel:", model.kernel_)

X_test = np.array([[1.5], [3.0], [8.0], [15.0]])
mean, std = model.predict(X_test, return_std=True)
for x, m, s in zip(X_test.ravel(), mean, std):
    print(f"x = {x:>4}  true = {np.sin(x):>6.2f}  predicted = {m:>6.2f}  95% interval = [{m - 1.96 * s:.2f}, {m + 1.96 * s:.2f}]")
```

```text
Learned kernel: 1.57**2 * RBF(length_scale=1.64) + WhiteKernel(noise_level=0.0256)
x =  1.5  true =   1.00  predicted =   0.90  95% interval = [0.67, 1.13]
x =  3.0  true =   0.14  predicted =   0.08  95% interval = [-0.15, 0.30]
x =  8.0  true =   0.99  predicted =  -0.06  95% interval = [-1.44, 1.32]
x = 15.0  true =   0.65  predicted =  -0.37  95% interval = [-2.00, 1.26]
```

### 7.2 Code explanation

- ConstantKernel × RBF models a smooth signal with a learned height and length scale. WhiteKernel adds learned observation noise. Without a noise term scikit-learn assumes almost noise free data (alpha=1e-10) and fits every wiggle.
- normalize_y=True centres and scales the targets. Far from the data predictions fall back to the training mean instead of zero. Because of this the printed constant is in normalised units.
- n_restarts_optimizer=5 restarts the marginal likelihood optimisation from random starting points to avoid a poor local optimum.
- Inside the data range the intervals are tight and contain the truth. At x = 8 and 15 the GP admits it does not know. The interval is wide and the mean drifts to the training average.

### 7.3 Best coding practices

- Always include a noise term (WhiteKernel or alpha) for real measured data.
- Scale input features so a single length scale makes sense or use one length scale per feature.
- Pick a kernel that matches known structure: periodic for cycles RBF or Matern for smooth trends and a sum of kernels for both.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing GaussianProcessRegressor GaussianProcessClassifier and a library of kernels such as RBF Matern ExpSineSquared and WhiteKernel.
- GPyTorch offering scalable GPU accelerated GPs built on PyTorch.
- BoTorch and Ax from Meta which use GPyTorch models for Bayesian optimisation.
- GPflow built on TensorFlow.

### 8.2 Frameworks

Probabilistic programming frameworks such as PyMC and NumPyro also support GPs as part of larger Bayesian models.

### 8.3 Tools

Bayesian optimisation tools such as scikit-optimize's gp_minimize BoTorch and Ax use GPs as their surrogate model.

### 8.4 When to use each

Use Gaussian processes for small to medium datasets (up to a few thousand rows) where you need uncertainty or where data is expensive to collect. Use gradient boosting or neural networks for large datasets where only the point prediction matters.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gives an uncertainty estimate with every prediction which is reliable when the kernel and noise assumptions fit the data.
- Flexible since kernels can be combined to encode smoothness periodicity and trends.
- Works well with very little data.

### 9.2 Drawbacks

- Scales poorly to large datasets because of O(n³) training cost.
- Choosing a good kernel requires some expertise and experimentation.
- Uncertainty is only as good as the kernel. A wrong kernel gives confident wrong answers.

### 9.3 Trade-offs

Gaussian processes give principled uncertainty estimates on small data. But they trade away scalability and become impractical on very large datasets without approximations.

### 9.4 Common mistakes

- Applying exact Gaussian processes to datasets too large for their cubic cost.
- Choosing a kernel that does not match the true structure of the data.
- Leaving out the noise term so the model interpolates noise exactly and reports overconfident intervals.

---

## 10. Best Practices

### 10.1 Industry standards

Reserve Gaussian processes for smaller datasets where uncertainty estimates matter for decisions. Check that the 95 percent intervals contain roughly 95 percent of held-out values.

### 10.2 Optimization techniques

Experiment with different kernel functions to find one that best matches the true behavior of the underlying data.

### 10.3 Performance recommendations

Consider approximate or sparse Gaussian process methods when working with moderately larger datasets.

---

## 11. Real Company Usage

### 11.1 Google Vizier

Google's published Vizier paper (2017) describes its internal black box optimisation service whose default algorithm was a Gaussian process bandit.

### 11.2 DeepMind AlphaGo

DeepMind's 2018 paper Bayesian Optimization in AlphaGo describes tuning AlphaGo's hyperparameters with GP based Bayesian optimisation.

### 11.3 Meta BoTorch and Ax

Meta open sourced BoTorch and Ax. Both use GP models from GPyTorch for Bayesian optimisation and adaptive experimentation.

### 11.4 Amazon SageMaker

Amazon's paper on SageMaker Automatic Model Tuning describes Bayesian optimisation with a Gaussian process surrogate as its main tuning strategy.

### 11.5 Geostatistics

Kriging used in mining and environmental science since the 1960s to interpolate ore grades and pollution levels is mathematically the same as GP regression.

### 11.6 Production architecture

Production experimentation and optimization systems commonly embed a Gaussian process as their core uncertainty-aware model.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fit a Gaussian process to a small dataset and visualize how its confidence interval changes across the input range.

### 12.2 Step-by-step implementation

1. Create a small set of noisy data points from a known function.
2. Fit a Gaussian process with an appropriate kernel.
3. Predict values and uncertainty across a wide range of input points.
4. Plot the predictions and confidence bands to visualize how uncertainty grows away from the data.

### 12.3 Production-ready approach

A production-ready approach reserves Gaussian processes for smaller-scale problems needing genuine uncertainty estimates like experiment design or hyperparameter tuning.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is leaving out a noise term on real data. The GP then passes exactly through every noisy point and reports intervals that are far too narrow. Another is fitting an exact GP to hundreds of thousands of rows and running out of memory.

### 13.2 Debugging techniques

If predictions look overly smooth or overly wiggly reconsider the kernel choice and its length-scale parameter.

### 13.3 Monitoring

Monitor prediction uncertainty in production treating high-uncertainty predictions with appropriate additional caution.

### 13.4 Logging

Log both the predicted value and its uncertainty for every prediction supporting better downstream decision-making.

### 13.5 Security

GPs add no special security risk. Be careful when a GP's uncertainty drives automated decisions such as which expensive experiment to run. Cap the actions it can take so a badly fitted model cannot burn the budget.

### 13.6 Cost optimization

Use sparse or approximate Gaussian process methods to manage computational cost on moderately larger datasets.

---

## 14. Summary

### 14.1 Key takeaways

- A Gaussian process is a distribution over functions defined by a mean and a kernel.
- It predicts a mean and a standard deviation at every point. Uncertainty shrinks near data and grows away from it.
- The kernel decides what the model can learn and extrapolate.
- Exact GPs cost O(n³) so they suit small datasets.

### 14.2 Important points to remember

- Choose a kernel that matches the expected smoothness of the data.
- Treat high-uncertainty predictions with appropriate caution.
- Reserve Gaussian processes for smaller-scale problems.

### 14.3 Quick revision

Gaussian processes model a smooth continuous function and give an uncertainty estimate with every prediction. This closes the Probability-Based Models module. The next module Time Series Machine Learning starts with stationarity.

