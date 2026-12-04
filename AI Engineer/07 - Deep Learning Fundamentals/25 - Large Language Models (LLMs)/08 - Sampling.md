# Sampling

*AI Engineer › Deep Learning Fundamentals › Large Language Models (LLMs)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/sampling

The percentiles lesson finished the toolkit for describing a dataset you already have. This lesson asks the question that comes before any of that: where did the data come from? Sampling is the process of choosing a smaller group to measure when measuring everyone is impossible. How that group is chosen decides whether every mean median and percentile you compute afterwards can be trusted.

---

## 1. Introduction

### 1.1 What is it?

A population is the full group a question is about. Every customer of an app or every voter in a state or every image a deployed model will ever see. A sample is the smaller subset you actually measure. Sampling is the method used to pick that subset. The goal is a sample that looks like a small copy of the population so that a number computed on the sample (a statistic) is a good estimate of the same number for the population (a parameter).

### 1.2 Why does it exist?

Measuring a whole population is usually too slow or too costly and sometimes simply impossible. A bulb factory cannot test every bulb to destruction. A survey team cannot visit all 140 crore people in India every month. A well chosen sample of a few thousand people can still estimate a national figure to within a percentage point or two.

### 1.3 Why should you learn it?

Every training set test set A/B test and offline evaluation in AI is a sample. If the sample is chosen badly the model learns the wrong world and the metrics lie about how it will behave in production. The ideas in this lesson (random selection stratification bias standard error and the bootstrap) come back in the confidence interval and hypothesis testing lessons and in almost every model evaluation you will ever run.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> When dal is cooking you do not eat the whole pot to check the salt. You stir it well and taste one spoon. The stirring is the important part. A spoon from the top of an unstirred pot can taste very different from the bottom. Random sampling is the statistical version of stirring the pot before you taste.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A food delivery company wants to know how satisfied its customers are across Delhi Pune and Indore. It sends a feedback form inside the app and gets 5,000 replies. Most replies come from Delhi and from people who had a very good or a very bad experience. The average rating from this sample says little about the typical customer because the sample was chosen by the customers themselves and not by a fair random process.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a proper sampling method there is no way to know whether a number from a sample reflects the population or just the quirks of who happened to be measured. Good sampling turns a small cheap measurement into a trustworthy estimate with a known margin of error.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Population | The entire group the question is about |
| Sample | The subset of the population that is actually measured |
| Sampling frame | The actual list you draw from such as a customer database. Any gap between the frame and the population becomes bias |
| Sample size n | The number of items in the sample |
| Statistic vs parameter | A statistic is computed from the sample (sample mean). A parameter is the true population value it estimates (population mean) |
| Sampling bias | A systematic difference between the sample and the population caused by how the sample was chosen |
| Sampling distribution | The distribution of a statistic such as the sample mean across many possible samples of the same size |
| Standard error | The standard deviation of the sampling distribution. It measures how much the statistic jumps from sample to sample |

### 3.2 Fundamental principles

Two things decide the quality of a sample. The first is how it was chosen. If every member of the population has a known chance of being picked and the picking is done by a random process then the sample is unbiased on average. The second is how big it is. A larger random sample gives an estimate that varies less from one sample to the next. Size can never fix a biased selection method. A huge biased sample just gives you a very precise wrong answer.

### 3.3 Important components

- A clearly defined population so you know what the estimate is supposed to describe.
- A sampling frame that covers that population as completely as possible.
- A random selection method suited to the structure of the population.
- A sample size large enough for the precision you need which the standard error section below makes concrete.

---

## 4. Sampling Methods

### 4.1 Simple random sampling

In simple random sampling every member of the population has the same chance of being chosen and every possible sample of size n is equally likely. It is the baseline method that most formulas in statistics assume. In code it is one call. Fixing the random seed makes the draw reproducible.

```python
import numpy as np
rng = np.random.default_rng(7)
population = np.arange(1, 10001)
sample = rng.choice(population, size=5, replace=False)
print(sample)   # [6250 6841 9446 5783 8972]
```

Sampling without replacement (replace=False) means no member can be picked twice which is what you want when surveying people. Sampling with replacement comes up later in the bootstrap section.

### 4.2 Stratified sampling

Stratified sampling first splits the population into groups called strata (cities or age bands or classes) and then draws a random sample from each group in proportion to its size. This guarantees every group is represented in the right share and usually gives a more precise estimate than a simple random sample of the same size.

```python
import pandas as pd
df = pd.DataFrame({
    "city": ["Delhi"] * 600 + ["Pune"] * 300 + ["Indore"] * 100,
    "spend": range(1000),
})
simple = df.sample(n=50, random_state=1)
stratified = df.groupby("city", group_keys=False).sample(frac=0.05, random_state=1)
print(simple["city"].value_counts().to_dict())
print(stratified["city"].value_counts().to_dict())
```

The population is 60 percent Delhi 30 percent Pune and 10 percent Indore. The simple random sample of 50 came out at 33 12 and 5 which is close but not exact. The stratified sample matches the shares exactly at 30 15 and 5. With small groups or small samples a simple random draw can miss a group almost completely while stratification cannot.

### 4.3 Systematic sampling

Systematic sampling picks a random starting point and then takes every k-th item from an ordered list where k is the population size divided by the sample size. It is easy to run on a production line or a log file. It goes wrong if the list has a repeating pattern that lines up with k such as picking every 7th row from daily data and landing on the same weekday every time.

```python
import numpy as np
population = np.arange(1, 1001)
k = len(population) // 50
start = np.random.default_rng(3).integers(0, k)
systematic = population[start::k]
print(k, start, len(systematic), systematic[:5])   # 20 16 50 [17 37 57 77 97]
```

### 4.4 Cluster sampling

Cluster sampling randomly picks whole groups (villages or schools or server racks) and then measures everyone inside the chosen groups. It is much cheaper when travelling to each member is costly. The catch is that members of one cluster tend to be similar so the estimate is usually less precise than a simple random sample of the same total size.

```python
import numpy as np
rng = np.random.default_rng(11)
clusters = {f"school_{i}": rng.normal(70 + i, 8, size=40).round() for i in range(20)}
chosen = rng.choice(list(clusters), size=4, replace=False)
scores = np.concatenate([clusters[c] for c in chosen])
print(sorted(str(c) for c in chosen), len(scores), round(scores.mean(), 1))
```

Here 4 schools out of 20 were picked and all 160 students in them were measured. The school averages in this simulated population differ a lot so the result depends heavily on which schools were drawn. That is the precision cost of cluster sampling.

### 4.5 Convenience and voluntary samples

A convenience sample uses whoever is easiest to reach such as your own users on a Monday morning or the first 100 rows of a table. A voluntary response sample uses whoever chooses to reply such as app ratings or online polls. Neither uses a random process so neither supports reliable conclusions about the population. They are fine for quick exploration but not for reported numbers.

| Method | How members are chosen | Main strength | Main risk |
|---|---|---|---|
| Simple random | Every member has an equal chance | Unbiased and matches textbook formulas | Can under represent small groups by chance |
| Stratified | Random sample inside each group in proportion | Every group represented and more precise | Needs group labels for the whole population |
| Systematic | Every k-th item after a random start | Very easy to run on ordered lists | Breaks if the list has a cycle matching k |
| Cluster | Random whole groups then everyone inside | Cheap when members are spread out | Less precise because clusters are internally similar |
| Convenience or voluntary | Whoever is easy to reach or replies | Fast and cheap | Biased with no way to measure how much |

---

## 5. Sampling Bias

### 5.1 Selection bias

Selection bias happens when the sampling frame or method leaves out part of the population. The classic case is the 1936 Literary Digest poll in the United States. The magazine mailed around 10 million ballots drawn largely from its own subscribers and lists of telephone and car owners and got about 2.4 million back. It predicted a clear win for Alf Landon. Franklin Roosevelt won in a landslide. George Gallup predicted the right winner with a far smaller sample because his sample was chosen to represent voters and not just people who were easy to list.

### 5.2 Non-response bias

Even with a good frame the people who answer can differ from those who do not. Customers who are very happy or very angry are more likely to fill a feedback form. If only 20 percent reply the other 80 percent are invisible and the average rating describes the repliers and not the customer base.

### 5.3 Survivorship bias

Survivorship bias means only the items that made it through some filter are in the sample. In the Second World War the statistician Abraham Wald pointed out that bullet holes on returning bombers showed where a plane could be hit and still fly home. The planes hit elsewhere did not return so they were never in the data. In ML the same thing happens when a fraud model is trained only on transactions that an older rule system allowed through.

> **Bigger is not better when the method is wrong**
> 
> The Literary Digest had millions of replies and was still badly wrong. A larger sample shrinks random error but leaves bias exactly where it was. Always fix the selection method before spending money on a bigger sample.

---

## 6. Sampling Distribution and Standard Error

### 6.1 The sampling distribution

If you drew many different random samples of the same size from one population each would give a slightly different sample mean. The spread of all those possible sample means is called the sampling distribution of the mean. You never see it directly in a real study because you only draw one sample. But knowing its shape tells you how far your one sample mean is likely to be from the truth.

### 6.2 Standard error

The standard deviation of the sampling distribution is called the standard error. For the sample mean it equals sigma divided by the square root of n where sigma is the population standard deviation. In practice sigma is unknown so it is replaced by the sample standard deviation s. The simulation below draws 5,000 samples at each size from a skewed population and compares the observed spread of the sample means with the formula.

```python
import numpy as np
rng = np.random.default_rng(0)
population = rng.exponential(scale=10, size=100_000)
sigma = population.std()
for n in [5, 30, 200]:
    means = [rng.choice(population, size=n).mean() for _ in range(5000)]
    print(n, round(np.mean(means), 2), round(np.std(means), 2), round(sigma / np.sqrt(n), 2))
```

Each row prints the sample size then the average of the 5,000 sample means then their observed spread and finally the formula value. The average stays near the true mean of about 10 at every size so the sample mean is unbiased. The observed spread matches sigma over root n closely. Going from 5 to 200 observations shrinks the standard error from about 4.4 to about 0.7. Note the square root. To halve the standard error you need four times as much data.

### 6.3 Central limit theorem

The population in that simulation is an exponential distribution which is heavily skewed. Yet the sample means pile up into a bell shape as n grows. This is the central limit theorem. For a population with finite variance the sampling distribution of the mean gets closer and closer to a normal distribution as the sample size grows whatever the shape of the population. A rough rule of thumb is that n of about 30 is often enough unless the data is extremely skewed. This is why the confidence intervals and hypothesis tests in the next lessons can use normal and t-distribution formulas on data that is not itself normal.

### 6.4 Law of large numbers

The law of large numbers says that as a random sample grows its mean settles towards the population mean. The expected value of a fair die roll is 3.5 and the running average of real rolls closes in on it.

```python
import numpy as np
rng = np.random.default_rng(1)
rolls = rng.integers(1, 7, size=100_000)
for n in [10, 100, 1000, 100_000]:
    print(n, round(rolls[:n].mean(), 3))
```

Note that the first 10 rolls landed on exactly 3.5 by luck. Small samples can be close or far and you cannot tell which from the sample alone. The law only promises that large samples are reliably close.

---

## 7. Sampling With Replacement and the Bootstrap

Sampling with replacement puts each picked item back so it can be picked again. Its most useful application is the bootstrap. You treat your one sample as a stand in for the population and draw thousands of resamples of the same size from it with replacement. Computing a statistic on each resample shows how much that statistic would vary from sample to sample. This works even for statistics like the median where no simple standard error formula exists.

```python
import numpy as np
rng = np.random.default_rng(5)
latencies = np.array([120, 135, 128, 410, 140, 125, 133, 138, 129, 131])
boot_medians = [np.median(rng.choice(latencies, size=len(latencies), replace=True)) for _ in range(10_000)]
print(np.median(latencies), np.percentile(boot_medians, [2.5, 97.5]))
```

The median latency is 132 milliseconds and 95 percent of the bootstrap medians fall between 127 and 138. That range is a bootstrap confidence interval which the next lesson on confidence intervals builds on. Random forests use the same idea through bagging where each tree is trained on a bootstrap sample of the training rows.

---

## 8. Sampling in Machine Learning

### 8.1 Train and test splits

Splitting data into training and test sets is itself random sampling. When one class is rare a plain random split can leave the test set with almost none of it. Passing stratify to scikit-learn's train_test_split keeps the class share the same in both parts.

```python
import numpy as np
from sklearn.model_selection import train_test_split
y = np.array([0] * 950 + [1] * 50)
X = np.arange(1000).reshape(-1, 1)
_, _, _, y_plain = train_test_split(X, y, test_size=0.1, random_state=3)
_, _, _, y_strat = train_test_split(X, y, test_size=0.1, random_state=3, stratify=y)
print(y_plain.sum(), y_strat.sum())   # 2 5 : positives in each test set of 100 rows
```

With 5 percent positives a test set of 100 rows should hold about 5 positives. The plain split happened to get only 2 which makes any recall figure on it almost meaningless. The stratified split gets exactly 5. StratifiedKFold applies the same idea to cross validation.

### 8.2 Mini-batches

Stochastic gradient descent estimates the gradient of the full training loss from a small random sample of rows called a mini-batch. Shuffling the data each epoch (for example shuffle=True in a PyTorch DataLoader) keeps each batch a fair random sample. A batch built from sorted data such as all rows of one class at once gives a biased gradient and training becomes unstable.

### 8.3 Resampling for class imbalance

When a fraud dataset has 1 fraud case per 1,000 transactions a model can score 99.9 percent accuracy by predicting no fraud every time. Undersampling the majority class or oversampling the minority class during training changes what the model sees so it learns the rare class. Apply such resampling only to the training split. The test set must keep the real class ratio or the reported metrics will not match production.

### 8.4 Training sample versus production population

A model is only as good as the match between its training sample and the inputs it meets after deployment. A speech model trained mostly on studio recordings will struggle with phone calls from busy Indian streets. That mismatch is called distribution shift and it is a sampling problem at heart: the training data was not a representative sample of the population the model actually serves.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A well designed random sample of a few thousand items can estimate a population of crores with a small known margin of error.
- Sampling makes destructive testing such as testing bulbs or crash testing cars possible at all.
- The standard error and bootstrap let you state how uncertain an estimate is instead of reporting a bare number.

### 9.2 Drawbacks

- Every sample estimate carries sampling error so two honest samples will give slightly different answers.
- A good random sample needs a good sampling frame and real world frames often miss people such as those without a smartphone.
- Bias from the selection method cannot be measured from the sample itself and cannot be removed by collecting more of the same data.

### 9.3 Common mistakes

- Treating a convenience or voluntary sample such as app ratings as if it represented all users.
- Believing a very large sample must be accurate even when it was chosen in a biased way.
- Taking the first n rows of a sorted or time ordered table as a sample instead of drawing randomly.
- Splitting rare class data without stratify and then trusting metrics from a test set with only a handful of positives.
- Oversampling the minority class before the train and test split so copies of the same row land in both sets and leak into the evaluation.

---

## 10. Real-World Usage

### 10.1 National Sample Survey in India

India's National Sample Survey run by the National Statistics Office under the Ministry of Statistics and Programme Implementation estimates employment and household spending for the whole country. It does this by surveying a sample of households chosen through a stratified multi stage design rather than by visiting every home. The Periodic Labour Force Survey that reports the unemployment rate works the same way.

### 10.2 Opinion polls and exit polls

Election polls interview a few thousand voters chosen to reflect the electorate by region and age and other groups. The Literary Digest failure of 1936 is still taught as the standard warning about selection bias.

### 10.3 A/B testing

When a product team tests a new checkout page it randomly assigns users to the old or new version. Random assignment is sampling applied to experiments. It makes the two groups alike on average so a difference in results can be credited to the change itself. The hypothesis testing lesson shows how to decide whether such a difference is real.

### 10.4 ML libraries

scikit-learn exposes stratified sampling through the stratify argument of train_test_split and through StratifiedKFold. pandas offers DataFrame.sample and groupby followed by sample for stratified draws. PyTorch DataLoader shuffles rows into random mini-batches.

---

## 11. A Worked Example

A delivery company has 10,000 orders from last month and wants the average delivery time in minutes. Instead of auditing every order it audits a simple random sample of 100 and uses the standard error to judge how precise that estimate is. The simulation below also knows the true answer so you can see how close the sample gets.

```python
import numpy as np
rng = np.random.default_rng(2026)
all_orders = rng.gamma(shape=4, scale=8, size=10_000)
sample = rng.choice(all_orders, size=100, replace=False)
x_bar = sample.mean()
se = sample.std(ddof=1) / np.sqrt(len(sample))
print("true mean of all orders:", round(all_orders.mean(), 1))
print("sample mean:", round(x_bar, 1))
print("standard error:", round(se, 1))
```

The sample mean of 32.4 minutes is within one standard error of the true mean of 31.9 minutes even though only 1 percent of orders were checked. The standard error of 1.7 minutes tells the company before it ever sees the true value that its estimate is probably within about 3 to 4 minutes of the truth. The ddof=1 argument divides by n minus 1 and the population versus sample lesson explains why.

| Quantity | Value |
|---|---|
| Population size | 10,000 orders |
| Sample size n | 100 |
| Sample mean | 32.4 minutes |
| Standard error | 1.7 minutes |
| True population mean | 31.9 minutes |

---

## 12. Hands-on Practice

### 12.1 Try it yourself

1. Rerun the worked example with sample sizes of 25 and 400 and check that the standard error roughly doubles and halves.
2. Change the seed ten times at n equal to 100 and count how often the true mean lies within two standard errors of the sample mean. It should be about 95 percent of the time.
3. Build a biased sample by taking only orders with delivery time above 20 minutes and compare its mean with the true mean.
4. Use pandas groupby and sample to draw a stratified 5 percent sample from a dataset of your own and compare group shares with a simple random sample.

---

## 13. Summary

### 13.1 Key takeaways

- Sampling chooses a subset of a population to measure so that sample statistics can estimate population parameters.
- Random selection is what makes a sample trustworthy. Simple random stratified systematic and cluster sampling are the main random designs.
- Bias comes from how a sample is chosen and does not shrink with size. Random error does shrink with size.
- The standard error of the mean is sigma over root n and the central limit theorem makes the sample mean roughly normal for large n.
- The bootstrap resamples your data with replacement to measure uncertainty when no formula is handy.

### 13.2 Important points to remember

- Four times the data halves the standard error.
- Stratify splits when classes are imbalanced and resample only the training split.
- Train and test sets are samples so their metrics carry sampling error too.

### 13.3 Quick revision

Sampling picks a smaller group to measure when the whole population is out of reach. A random method keeps the sample fair while sample size controls how much the estimate wobbles. The next lesson on population versus sample makes the vocabulary precise with mu and x-bar and sigma and s and explains why sample variance divides by n minus 1.

