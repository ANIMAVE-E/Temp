# Population vs Sample

*AI Engineer › Statistics & Probability › Statistics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/population-vs-sample

A population is the entire group a question is actually about while a sample is the smaller subset that gets measured in practice because measuring the whole population is usually impossible too slow or too expensive. Nearly every number reported in statistics and machine learning from a poll result to a model accuracy is really a sample statistic standing in for an unknown population parameter and keeping that distinction straight is what separates careful reasoning from quietly overconfident claims.

![Population versus sample overview](../images/population-vs-sample/1785178637336-951093514.png)

*The core ideas this lesson connects together*

---

## 1. What a Population Actually Is

A population is the complete set of items people events or measurements that a question is genuinely about. If the question is what fraction of a country supports a policy the population is every eligible voter in that country not just the ones who happened to answer a phone call. A population can be finite and countable like every customer who has ever used an app or effectively infinite like every possible dice roll that could ever occur.

Populations are usually too large too expensive or too slow to measure in full that is precisely why sampling covered in the sampling lesson exists as a practical necessity rather than a shortcut taken out of laziness. Defining the population precisely and honestly before collecting any data is the first and most easily skipped step in any statistical study.

Populations come in two practical flavors worth telling apart. A finite population can in principle be enumerated in full every current employee at a company every car sold last year by a manufacturer. An effectively infinite population cannot realistically be enumerated even in principle every photo a camera could ever capture every sentence a language model could ever be asked to complete. Both kinds still have a true mean and standard deviation mu and sigma even when nobody can ever measure them directly.

- Finite and fully countable: every registered voter in a city every part manufactured on a specific production line this year.
- Finite but impractical to fully measure: every patient who has ever been treated for a given condition worldwide.
- Effectively infinite: every possible dice roll every image a camera sensor could ever produce every input a deployed model could ever be asked to handle.

---

## 2. What a Sample Actually Is

A sample is the subset of the population that is actually observed measured or collected. A survey of 1000 voters out of 40 million eligible voters is a sample a batch of 500 labeled images out of an unbounded stream of real-world photos is a sample and a training dataset of any size is a sample of every input a model could ever encounter.

The entire enterprise of statistics exists because a sample is not the population it is only a stand-in for it and every conclusion drawn from a sample carries some amount of uncertainty about whether it generalizes back to the population it was drawn from.

> **A useful mental check**
> 
> Before trusting any reported number mean income click through rate model accuracy ask what the underlying population is and whether the sample used to compute that number was actually drawn from it fairly. A perfectly correct calculation on a badly chosen sample still produces a misleading answer about the population.

It is worth seeing this play out numerically rather than just accepting it abstractly. Drawing several different samples from the exact same population produces a slightly different sample mean every single time even though the true population mean mu never moves.

```python
import numpy as np

population = np.array([62, 64, 65, 68, 69, 70, 71, 73, 75, 78, 66, 72, 67, 74, 63])
true_mu = population.mean()
rng = np.random.default_rng(4)

for trial in range(5):
    sample = rng.choice(population, size=5, replace=False)
    print("trial", trial, "x_bar:", sample.mean(), "vs true mu:", round(true_mu, 2))
# trial 0 x_bar: 69.8 vs true mu: 69.13
# trial 1 x_bar: 70.0 vs true mu: 69.13
# trial 2 x_bar: 66.8 vs true mu: 69.13
# trial 3 x_bar: 71.6 vs true mu: 69.13
# trial 4 x_bar: 69.4 vs true mu: 69.13
```

![A population circle with a highlighted sample subset](../images/population-vs-sample/inline-56.svg)

*The sample is a smaller actually measured subset drawn from the larger mostly unmeasured population*

---

## 3. Parameters Describe Populations Statistics Describe Samples

A population parameter is a fixed usually unknown true numerical fact about the entire population such as the true average height of every adult in a country. A sample statistic is a numerical summary computed from the sample actually collected such as the average height of the 500 people who were measured. The parameter exists whether or not anyone ever measures it the statistic only exists once data has been collected.

This is the single most important vocabulary distinction in the whole subject. A parameter is a property of the population a statistic is a property of the sample and a statistic is always used as an estimate of the corresponding parameter never as the parameter itself no matter how large or careful the sample was.

| Concept | Population parameter | Sample statistic |
|---|---|---|
| Mean | mu (population mean) | x-bar (sample mean) |
| Standard deviation | sigma (population standard deviation) | s (sample standard deviation) |
| Variance | sigma squared (population variance) | s squared (sample variance) |
| Size | N (population size) | n (sample size) |
| Proportion | P (population proportion) | p-hat (sample proportion) |

---

## 4. Greek Letters for Truth Roman Letters for Estimates

Statistical notation follows a consistent rule that is worth memorizing on its own: Greek letters mu for the mean and sigma for the standard deviation denote the true fixed usually unknowable population values while Roman letters x-bar for the mean and s for the standard deviation denote the values actually computed from a sample. Seeing mu in a formula is a signal that the formula describes a population fact seeing x-bar is a signal that the formula describes an estimate built from data.

This convention is not arbitrary decoration it is load bearing. Mixing the notation up writing mu when x-bar is meant quietly implies that a computed estimate is actually the exact truth that is exactly the kind of overconfident claim careful notation is designed to prevent.

```python
import numpy as np

# Suppose this array happened to be the ENTIRE population (rare in practice)
population = np.array([62, 64, 65, 68, 69, 70, 71, 73, 75, 78])
mu = population.mean()          # true population mean
sigma = population.std(ddof=0)  # true population standard deviation
print("mu:", mu, "sigma:", round(sigma, 2))   # mu: 69.5 sigma: 4.76

# Now draw a smaller sample from that population
rng = np.random.default_rng(1)
sample = rng.choice(population, size=4, replace=False)
x_bar = sample.mean()           # sample mean, an ESTIMATE of mu
s = sample.std(ddof=1)          # sample standard deviation, an ESTIMATE of sigma
print("x_bar:", x_bar, "s:", round(s, 2))   # x_bar: 71.5 s: 4.51
```

The same Greek-versus-Roman pattern extends beyond the mean and standard deviation to nearly every other statistic in the field. Population correlation is written rho its sample counterpart is written r. Population proportion is written P its sample counterpart is written p-hat. Recognizing this pattern once means it never needs to be relearned for each new statistic encountered later.

| Plain English name | Population symbol | Sample symbol |
|---|---|---|
| mean | mu | x-bar |
| standard deviation | sigma | s |
| variance | sigma squared | s squared |
| correlation | rho | r |
| proportion | P | p-hat |

---

## 5. Population Variance and Standard Deviation

When every member of a population is actually available the population variance is defined as the average squared deviation from the population mean mu summing the squared deviations of every single member and dividing by the full population size N. The population standard deviation sigma is simply the square root of that value bringing the units back to the original scale exactly as covered in the standard deviation lesson.

Dividing by N is appropriate here precisely because mu is already known exactly there is no estimation uncertainty left to correct for every deviation is measured against the true center of the data rather than a guess at it.

```python
import numpy as np

population = np.array([62, 64, 65, 68, 69, 70, 71, 73, 75, 78])
pop_variance = np.var(population, ddof=0)
pop_std = np.std(population, ddof=0)
print("population variance:", round(pop_variance, 2), "population std:", round(pop_std, 2))   # 22.65 4.76
```

---

## 6. Sample Variance and Bessel's Correction

When only a sample is available computing variance by dividing by n rather than N introduces a subtle but genuine downward bias because the sample mean x-bar used in place of mu is itself computed from the same data and by construction the data points sit slightly closer to x-bar than they would to the true unknown mu. Dividing by n minus 1 instead of n corrects for this bias and this adjustment is known as Bessel's correction named after the mathematician who identified it.

This is genuinely one of the most important small details in applied statistics not a pedantic footnote. The variance lesson and the standard deviation lesson both already flagged this exact n versus n minus 1 divisor distinction when introducing the formulas and this lesson is the natural place to explain the why behind it rather than just the mechanics.

```python
import numpy as np

sample = np.array([64, 69, 71, 75])
sample_var_biased = np.var(sample, ddof=0)
sample_var_corrected = np.var(sample, ddof=1)
print("biased (n):", sample_var_biased)                           # 15.6875
print("corrected (n minus 1):", round(sample_var_corrected, 2))   # 20.92
```

---

## 7. Why n Minus 1 Corrects a Degrees of Freedom Bias

The intuition behind Bessel's correction rests on degrees of freedom. Once the sample mean x-bar has been computed from n data points only n minus 1 of those points are still free to vary the last one is fully determined by the requirement that all n values must average out to exactly x-bar. Because one degree of freedom has already been used up estimating the mean dividing the sum of squared deviations by the full n systematically understates the true spread and dividing by n minus 1 exactly corrects that understatement on average.

A useful way to picture this: x-bar is by definition the single value that minimises the sum of squared deviations for that particular sample. So measuring deviations from x-bar can never give a larger sum than measuring them from the true unseen mu and it almost always gives a smaller one. Dividing by n minus 1 instead of n exactly compensates for that shortfall on average. This makes the sample variance s squared an unbiased estimator of the population variance. (The square root s is still very slightly biased low for sigma but the effect is small.)

> **Why this matters more for small samples**
> 
> The gap between dividing by n and by n minus 1 shrinks as sample size grows since losing one degree of freedom out of 10000 barely matters but losing one degree of freedom out of 4 matters a great deal. This is exactly why Bessel's correction is most consequential for small samples and becomes practically negligible for very large ones.

---

## 8. Sampling Error Not a Mistake

Sampling error is the natural expected difference between a sample statistic and the true population parameter it is estimating arising purely from the fact that a sample is a subset rather than the whole population. It is not a bug a mistake or evidence of bad measurement it is a mathematical certainty that any two different samples drawn from the same population will produce slightly different statistics none of which will exactly equal the true parameter.

Sampling error is fundamentally different from bias. Sampling error shrinks as sample size grows following the law of large numbers introduced in the sampling lesson and averages out to zero across many repeated samples. Bias by contrast is a systematic distortion such as a poorly designed survey that consistently over-represents one group that does not shrink no matter how large the biased sample gets.

| Property | Sampling error | Bias |
|---|---|---|
| Cause | Natural variability from sampling a subset | Flawed sampling method or measurement |
| Direction | Random cancels out on average | Systematic consistently one direction |
| Fixed by | Collecting a larger sample | Fixing the flawed method itself |

Sampling error is also what standard error directly quantifies. The sampling lesson and the confidence intervals lesson both build on this same idea. The standard error of the sample mean measures the typical size of sampling error to expect from sample to sample and it equals sigma divided by the square root of the sample size. Quadrupling the sample halves the standard error. That is exactly why collecting more data is the standard remedy for excessive sampling error but does nothing at all to fix bias.

---

## 9. A Notation and Formula Cheat Sheet

Because population and sample formulas differ only in their divisor and their notation it helps to keep the two side by side rather than relying on memory alone under time pressure. The pattern below covers the vast majority of everyday calculations.

- Population mean mu equals the sum of every population value divided by N the true population size.
- Sample mean x-bar equals the sum of every sampled value divided by n the sample size and estimates mu.
- Population variance sigma squared divides the sum of squared deviations from mu by N.
- Sample variance s squared divides the sum of squared deviations from x-bar by n minus 1 applying Bessel's correction.
- Population standard deviation sigma is the square root of sigma squared sample standard deviation s is the square root of s squared.

---

## 10. Population Versus Sample Formulas in Code

Numerical libraries make the population versus sample choice explicit through a single parameter rather than a separate function that is convenient but also an easy place to silently pick the wrong one. In numpy the ddof argument short for delta degrees of freedom controls the divisor directly: ddof equal to 0 divides by N or n matching the population formula while ddof equal to 1 divides by n minus 1 matching the sample formula with Bessel's correction applied.

```python
import numpy as np

data = np.array([12, 15, 14, 18, 20, 17, 13, 19])

pop_style_var = np.var(data, ddof=0)
pop_style_std = np.std(data, ddof=0)

sample_style_var = np.var(data, ddof=1)
sample_style_std = np.std(data, ddof=1)

print("population style:", pop_style_var, round(pop_style_std, 2))          # 7.5 2.74
print("sample style:", round(sample_style_var, 2), round(sample_style_std, 2))   # 8.57 2.93
```

Pandas defaults its variance and standard deviation methods to ddof equal to 1 the sample convention on the reasoning that almost any dataset a data analyst loads is itself a sample rather than a full population while raw numpy defaults to ddof equal to 0. Knowing which default a library uses rather than assuming avoids a quiet and easy to miss source of error.

---

## 11. Training Data Is Always a Sample

Every dataset used to train a machine learning model is a sample never the true population of every input the model could ever encounter in the real world. A dataset of a million labeled photos is a sample of the effectively infinite population of every possible photo a camera could ever produce and a dataset of logged user clicks is a sample of the population of every interaction every current and future user could ever generate.

This reframes a familiar fact in precise statistical language: a model never sees the population it only ever sees a sample and every number computed from that sample including every training loss value and every reported metric is a sample statistic rather than a population parameter. The population level question everyone actually cares about how well will this model perform on genuinely new unseen data is never directly observable only estimated.

Mapping the classic population and sample vocabulary directly onto machine learning terms makes the parallel concrete rather than merely rhetorical.

| Classic statistics concept | Traditional example | Machine learning equivalent |
|---|---|---|
| Population | every eligible voter in a country | every input the model could ever be asked to handle |
| Population parameter | true approval rate mu | true generalization performance unknowable exactly |
| Sample | the 1000 voters actually surveyed | the training validation and test datasets |
| Sample statistic | the polled approval rate x-bar | the measured training validation or test accuracy |

---

## 12. Model Metrics Are Sample Statistics With Sampling Error

Because a training set a validation set and a test set are each a sample rather than the true population every metric computed on any of them loss accuracy precision recall carries sampling error just like a sample mean does. An accuracy of 91 percent measured on a test set is an estimate of the true population level accuracy not the true accuracy itself and a different equally valid test set drawn from the same underlying distribution would almost certainly produce a slightly different number.

This single idea is precisely why held-out validation and test sets cross-validation and confidence intervals around reported metrics all matter so much in AI practice. None of them exist merely as procedural rituals they exist because a model's true population level performance is unknowable directly and can only ever be estimated from samples with all the sampling error that estimation implies.

---

## 13. Why Held-Out Validation Test Sets and Cross-Validation Matter

A held-out validation set and a separate test set exist specifically to keep the sample used to tune a model distinct from the sample used to report its final performance since evaluating a model on the very same sample it was trained on produces an optimistic overly rosy statistic that reflects memorization of that particular sample rather than true generalization to the population.

Cross-validation extends this idea by repeatedly splitting the available data into different train and test samples and averaging the resulting metrics that produces a more stable estimate of population level performance and just as importantly reveals how much the metric varies from split to split a direct empirical measurement of sampling error rather than a single potentially misleading number.

```python
from sklearn.datasets import make_classification
from sklearn.model_selection import cross_val_score
from sklearn.linear_model import LogisticRegression

X, y = make_classification(n_samples=500, n_features=10, random_state=0)
scores = cross_val_score(LogisticRegression(max_iter=1000), X, y, cv=5)
print("per-fold accuracy (each fold is a different sample):", scores)   # [0.81 0.85 0.79 0.83 0.83]
print("mean estimate of population accuracy:", round(scores.mean(), 3))   # 0.822
print("spread, a direct look at sampling error:", round(scores.std(ddof=1), 3))   # 0.023
```

> **Confidence intervals close the loop**
> 
> Reporting a model's accuracy as a single number 91 percent hides how much sampling error is present. Reporting it as 91 percent with a 95 percent confidence interval of 88 to 94 percent using the same machinery covered in the confidence intervals lesson communicates honestly that the true population level accuracy is uncertain and roughly how uncertain.

This same population versus sample framing is exactly why comparing two models fairly requires more than glancing at two accuracy numbers side by side. If model A scores 90 percent and model B scores 91 percent on the same test sample that 1 percentage point gap might reflect a genuine population level improvement or it might simply be sampling error from that one particular test sample. A statistical test such as a paired t-test across cross-validation folds checks whether the observed gap is larger than sampling error alone would typically produce. Treat it as a rough check. Cross-validation folds share training data so they are not fully independent and the plain paired t-test tends to give p-values that are too small.

```python
import numpy as np
from scipy import stats

model_a_scores = np.array([0.90, 0.88, 0.91, 0.89, 0.90])
model_b_scores = np.array([0.91, 0.90, 0.92, 0.90, 0.92])

t_stat, p_value = stats.ttest_rel(model_b_scores, model_a_scores)
print("p-value:", round(p_value, 4))   # 0.0046
```

---

## 14. A Worked Example

A factory produces light bulbs and an engineer wants to know the true average lifetime in hours of every bulb the factory will ever produce the population parameter mu. Testing every bulb ever made is impossible since testing destroys the bulb so the engineer tests a sample of 6 bulbs instead recording lifetimes of 980 1005 995 1010 990 and 1000 hours.

```python
import numpy as np

lifetimes = np.array([980, 1005, 995, 1010, 990, 1000])

x_bar = lifetimes.mean()
s = lifetimes.std(ddof=1)
s_squared = lifetimes.var(ddof=1)

print("x_bar (estimate of mu):", round(x_bar, 1))   # 996.7
print("s (estimate of sigma):", round(s, 1))        # 10.8
print("s squared:", round(s_squared, 1))            # 116.7
```

The computed x-bar of about 996.7 hours is not the true mu it is a sample statistic subject to sampling error and a different batch of 6 bulbs would almost certainly produce a slightly different x-bar. Using ddof equal to 1 rather than 0 is the correct choice here because these 6 bulbs are a sample standing in for every bulb the factory will ever produce not the entire population of bulbs.

| Quantity | Symbol | Computed value | What it estimates |
|---|---|---|---|
| Sample mean | x-bar | about 996.7 | population mean mu |
| Sample standard deviation | s | about 10.8 | population standard deviation sigma |

---

## 15. Common Mistakes

- Using the population divisor N or ddof equal to 0 on data that is clearly only a sample that silently underestimates the true variance and standard deviation.
- Writing mu or sigma when x-bar or s is actually meant quietly overstating a computed estimate as if it were an exactly known population fact.
- Treating a metric measured on a training set as the true population level performance of a model when it is really an optimistic sample statistic biased by the model having already seen that exact data.
- Forgetting that a validation or test set is also only a sample so even a carefully held-out accuracy number still carries genuine sampling error and deserves a confidence interval rather than blind trust.
- Assuming Bessel's correction barely matters when in fact the gap between dividing by n and by n minus 1 can be substantial precisely in the small sample regime where careful estimation matters most.

> **One more subtle mix-up**
> 
> Notation for proportions is less consistent than for means. This lesson writes the population proportion as capital P but many textbooks write it as lowercase p which is easy to mix up with a probability p from probability theory. In every convention the sample estimate is p-hat. Whatever letter a source uses always check whether it means a true population value or an estimate computed from data.

---

## 16. Practice: Compare Both Variance Conventions

Given the dataset [23 19 25 21 24 20 22 26] compute the variance twice once treating the data as the entire population ddof equal to 0 and once treating it as a sample drawn from a larger population ddof equal to 1 then compare the two results and explain in a sentence why the sample version comes out larger.

```python
import numpy as np

data = np.array([23, 19, 25, 21, 24, 20, 22, 26])

population_style = np.var(data, ddof=0)
sample_style = np.var(data, ddof=1)

print("population style (divide by N):", population_style)       # 5.25
print("sample style (divide by n minus 1):", sample_style)       # 6.0
print("difference:", sample_style - population_style)            # 0.75
```

---

## Key Takeaway

A population is the entire group a question is actually about while a sample is the smaller subset that gets measured and everything downstream mu versus x-bar sigma versus s dividing by N versus by n minus 1 exists to keep a straight line between what is true of the whole population and what has merely been estimated from a piece of it. Bessel's correction and sampling error are not footnotes they are the mechanism by which a sample statistic honestly admits it is an estimate rather than a fact.

A trained model never sees its true population only ever a sample of it that means every reported loss and accuracy number is itself a sample statistic carrying sampling error exactly like the sample mean and sample variance covered throughout this lesson. Held-out validation sets test sets cross-validation and confidence intervals around reported metrics all exist for the same underlying reason: to measure and honestly communicate how much a sample based estimate can be trusted as a stand-in for the population level truth no one can ever fully observe.

