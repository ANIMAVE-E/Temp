# Random Search

*AI Engineer › Machine Learning Fundamentals › Hyperparameter Tuning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/random-search

The previous lesson covered grid search that tests every single combination exhaustively. Random Search takes a different approach sampling a fixed number of random combinations instead of testing everything.

![A hyperparameter space with random combinations sampled often finding a good result faster](../images/random-search/1785842385643-78296352.png)

*This is exactly what random search does: it samples combinations randomly instead of checking every single one.*

---

## 1. Introduction

### 1.1 What is it?

Random Search samples a fixed number of hyperparameter combinations at random from ranges or probability distributions that you define. Each sampled combination is scored with cross validation just like in grid search. In scikit-learn this is RandomizedSearchCV and the number of samples is set with n_iter.

### 1.2 Why does it exist?

Grid search cost multiplies with every added hyperparameter. Random search fixes the budget instead. You decide to spend 30 or 60 trials and the search spreads them over the whole space no matter how many hyperparameters there are.

### 1.3 Why should you learn it?

In most real problems only one or two hyperparameters matter much. Bergstra and Bengio showed in 2012 that random search then finds settings as good as grid search with far fewer trials because it tries many more distinct values of the important ones. That makes it a strong default and a fair baseline for smarter methods.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Instead of trying every single combination of oven temperature and baking time a baker might randomly try 20 promising combinations and likely find a great result much faster. Random search applies this same efficient sampling idea.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team with a large hyperparameter search space and a limited compute budget wants to explore as much of that space as possible within their time constraints. Random search lets them do exactly this.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without random search teams with large search spaces would be forced to either drastically shrink their grid or spend far too much time on exhaustive grid search.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Parameter distribution | The range or distribution random search samples values from such as randint or loguniform from scipy.stats |
| Number of iterations | How many random combinations to test set in advance with n_iter |
| Log-uniform distribution | Samples so that every power of ten is equally likely. Used for C alpha and learning rate |
| Search efficiency | How well a technique explores a space given a fixed compute budget |

### 3.2 Fundamental principles

Random search samples a fixed number of combinations at random from the defined parameter ranges then evaluates each one just like grid search would.

![Defining ranges for each hyperparameter randomly sampling a fixed number of combinations and testing each sampled combination](../images/random-search/1785752296920-360996736.png)

*This random sampling step is the entire difference between random search and grid search.*

### 3.3 Important components

- The parameter ranges or distributions defining where values can be sampled from.
- The number of iterations controlling how many combinations get tested.
- The random sampling process itself replacing grid search's exhaustive enumeration.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define a range or distribution for each hyperparameter.
> - Decide how many random combinations to test.
> - Randomly sample that many combinations from the defined ranges.
> - Evaluate each sampled combination using cross validation and pick the best.

### 4.2 Internal processing

Internally RandomizedSearchCV uses ParameterSampler. For each of the n_iter trials it draws one value per hyperparameter independently. A scipy distribution is sampled with its rvs method and a plain list is sampled uniformly. If every entry is a list it samples without replacement so no combination repeats. The random_state argument fixes these draws.

Note that random_state on the search controls only which combinations are sampled. A random forest inside it still needs its own random_state for fully repeatable results.

### 4.3 Data flow

Parameter ranges feed into a random sampling process producing a fixed set of candidate combinations that flow through cross validation just like in grid search.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Grid search tests fixed points arranged on a rigid grid while random search spreads its samples freely across the entire range. For the same budget random search often ends up covering more of the space that actually matters.

![Grid search using fixed points on a rigid grid random search spreading freely across the range and random search covering more of the space](../images/random-search/1785752298351-559122537.png)

*This coverage advantage is exactly why random search often outperforms grid search given the same computational budget.*

### 5.2 Component interaction

- Random search directly improves on grid search covered in the previous lesson by sampling instead of exhaustively testing.
- It still relies on the same cross validation techniques covered in the previous module for fair evaluation.
- Bayesian optimization covered next goes a step further by learning from past tries to pick smarter combinations.

### 5.3 Scalability considerations

Cost is n_iter x the number of folds plus one refit. It does not grow when you add hyperparameters which is why random search scales to large spaces. If one trial takes 10 seconds then 60 trials with 5-fold cross validation take about 50 minutes on one core.

### 5.4 Where it fits in production

Random search is a common default hyperparameter tuning method in production pipelines especially for larger search spaces.

---

## 6. Examples

### 6.1 Beginner example

Tune an SVM on the breast cancer dataset with 20 trials each way. The grid uses 4 values of C and 5 of gamma. Random search samples both from log-uniform ranges.

```python
from scipy.stats import loguniform
from sklearn.datasets import load_breast_cancer
from sklearn.model_selection import GridSearchCV, RandomizedSearchCV
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.svm import SVC

X, y = load_breast_cancer(return_X_y=True)
pipe = make_pipeline(StandardScaler(), SVC())

grid = GridSearchCV(pipe, {"svc__C": [0.1, 1, 10, 100], "svc__gamma": [0.0001, 0.001, 0.01, 0.1, 1]}, cv=5)
rand = RandomizedSearchCV(pipe, {"svc__C": loguniform(0.1, 100), "svc__gamma": loguniform(0.0001, 1)},
                          n_iter=20, cv=5, random_state=0)

for name, search in [("Grid  ", grid), ("Random", rand)]:
    search.fit(X, y)
    tried_C = {round(p["svc__C"], 3) for p in search.cv_results_["params"]}
    print(f"{name} trials: {len(search.cv_results_['params'])}  distinct C values: {len(tried_C):2d}  best score: {search.best_score_:.3f}")
```

```text
Grid   trials: 20  distinct C values:  4  best score: 0.979
Random trials: 20  distinct C values: 20  best score: 0.981
```

With the same 20 trials the grid only ever tries 4 values of C while random search tries 20. Here the best scores end up close because both ranges cover the good region. Random search pulls ahead when the space has more dimensions and only a few of them matter.

### 6.2 Intermediate example

How many trials are enough? If the best 5 percent of the space counts as a good result each random trial has a 5 percent chance of landing there. The chance that at least one of n trials does is 1 - 0.95 to the power n.

```python
for n in [10, 20, 30, 60, 100]:
    p = 1 - 0.95 ** n
    print(f"{n:3d} random trials: chance of at least one in the top 5 percent = {p:.1%}")
```

```text
 10 random trials: chance of at least one in the top 5 percent = 40.1%
 20 random trials: chance of at least one in the top 5 percent = 64.2%
 30 random trials: chance of at least one in the top 5 percent = 78.5%
 60 random trials: chance of at least one in the top 5 percent = 95.4%
100 random trials: chance of at least one in the top 5 percent = 99.4%
```

This result does not depend on how many hyperparameters there are. It explains the common rule of thumb that about 60 random trials are usually enough to find a near best setting.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A typical first tuning pass for a gradient boosting model samples learning_rate from a log-uniform range such as 0.01 to 0.3 along with max_depth subsample and number of trees for 50 to 100 trials. The best region found is then refined or handed to Bayesian optimization.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of random search using scikit-learn.

```python
import pandas as pd
from scipy.stats import randint
from sklearn.model_selection import RandomizedSearchCV
from sklearn.ensemble import RandomForestClassifier

data = pd.DataFrame({
    "tumor_size": [1.2, 1.5, 0.9, 4.5, 1.1, 1.4, 4.8, 1.0, 4.6, 1.3],
    "is_malignant": [0,   0,   0,   1,   0,   0,   1,   0,   1,   0]
})

X = data[["tumor_size"]]
y = data["is_malignant"]

param_distributions = {
    "n_estimators": randint(50, 300),
    "max_depth": randint(2, 20)
}

random_search = RandomizedSearchCV(
    RandomForestClassifier(random_state=0), param_distributions, n_iter=15, cv=3, random_state=42
)
random_search.fit(X, y)

print("Best parameters:", random_search.best_params_)
print("Best score:", random_search.best_score_)
print("Combinations tried:", len(random_search.cv_results_["params"]))
```

```text
Best parameters: {'max_depth': 8, 'n_estimators': 229}
Best score: 1.0
Combinations tried: 15
```

### 7.2 Code explanation

- randint(50, 300) samples whole numbers from 50 up to 299. The upper bound is excluded just like range in Python.
- n_iter=15 tests exactly 15 random combinations no matter how wide the ranges are.
- random_state=42 on the search fixes the sampled combinations and random_state=0 on the forest fixes the trees. Both are needed for repeatable results.
- Every trial scores 1.0 because the toy data is perfectly separable so the reported best is simply the first sampled combination. On real data the scores spread out.

### 7.3 Best coding practices

- Set random_state on both the search and the model for reproducible results.
- Use loguniform for scale hyperparameters such as C alpha and learning rate and randint for counts.
- Choose n_iter from your time budget. Around 60 trials is a good starting point for most problems.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing RandomizedSearchCV ParameterSampler and the experimental HalvingRandomSearchCV.
- SciPy providing the distributions such as randint uniform and loguniform that random search samples from.
- Optuna and Ray Tune which both offer a random sampler as a baseline.

### 8.2 Frameworks

Optuna has RandomSampler and Ray Tune has tune.uniform and tune.loguniform. Both let you run random search across many machines with the same objective code you would later use for smarter samplers.

### 8.3 Tools

Managed services such as Amazon SageMaker Automatic Model Tuning and Google Vertex AI hyperparameter tuning both offer random search as a strategy.

### 8.4 When to use each

Use random search for larger search spaces where grid search would be too slow. Use grid search for small focused fine-tuning.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Covers a large search space more efficiently than exhaustive grid search.
- Cost is controlled directly by the number of iterations regardless of search space size.

### 9.2 Drawbacks

- Does not guarantee finding the best combination since it only samples a subset.
- Results change between runs unless the seeds are fixed.
- Does not learn from earlier trials so it keeps sampling poor regions it has already seen.

### 9.3 Trade-offs

Random search explores large spaces efficiently. But it trades away the exhaustive guarantee that grid search provides within its defined grid.

### 9.4 Common mistakes

- Setting n_iter too low leaving too much of the search space unexplored.
- Forgetting to set a random seed making results hard to reproduce.

---

## 10. Best Practices

### 10.1 Industry standards

Use random search as a strong default for most hyperparameter tuning tasks especially with larger search spaces.

### 10.2 Optimization techniques

Increase n_iter gradually and monitor whether the best found score keeps improving meaningfully.

### 10.3 Performance recommendations

Follow up random search with a focused grid search around the best region found for final fine-tuning.

---

## 11. Real Company Usage

### 11.1 Bergstra and Bengio 2012

James Bergstra and Yoshua Bengio published Random Search for Hyper-Parameter Optimization in JMLR in 2012. They showed random search matched or beat grid search on neural network tuning with a fraction of the trials because few hyperparameters mattered for each dataset.

### 11.2 scikit-learn RandomizedSearchCV

The scikit-learn documentation includes an example comparing randomized search and grid search for an SGD classifier. Random search reaches a similar score in much less time.

### 11.3 Hyperband

Hyperband by Li and colleagues in 2017 samples configurations at random and gives more training budget only to those that do well early. It shows that plain random sampling plus early stopping is a strong method.

### 11.4 Baseline for new methods

Research papers on hyperparameter optimization routinely compare against random search. A new method that cannot beat random search with the same budget is not considered useful.

### 11.5 Cloud tuning services

Amazon SageMaker Automatic Model Tuning offers a Random strategy that can run many trials in parallel because no trial depends on an earlier result.

### 11.6 Parallel friendly

Because every trial is independent random search is easy to spread across many machines. Teams with large clusters often use it for exactly this reason.

### 11.7 Production architecture

Production tuning pipelines commonly use random search as the default first-pass tuning method before more advanced techniques.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare random search and grid search on the same model and search space tracking both the best score and total runtime for each.

### 12.2 Step-by-step implementation

1. Load a classification dataset.
2. Define a moderately large hyperparameter search space.
3. Run both grid search and random search with a comparable time budget.
4. Compare the best scores and total runtimes found by each.

### 12.3 Production-ready approach

A production-ready approach uses random search as a first-pass tuning step followed by focused grid search for final refinement.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is sampling a learning rate with uniform(0.0001, 1). About 90 percent of samples then fall between 0.1 and 1 and values below 0.01 are almost never tried. Use loguniform instead. Another is passing a scipy distribution like uniform(10, 100) and expecting a range from 10 to 100. scipy uniform takes loc and scale so this samples from 10 to 110.

### 13.2 Debugging techniques

If random search results seem inconsistent across runs increase n_iter or set a fixed random seed for more stable comparisons.

### 13.3 Monitoring

Monitor how the best found score changes as n_iter increases to judge whether more iterations are still worth the added compute cost.

### 13.4 Logging

Log every sampled combination and its score not just the final best result for future analysis.

### 13.5 Security

There are no special security concerns unique to random search beyond standard data handling practices.

### 13.6 Cost optimization

Control cost directly through the n_iter parameter balancing thoroughness against available compute budget.

---

## 14. Summary

### 14.1 Key takeaways

- Random search samples a fixed number of random hyperparameter combinations instead of testing all of them.
- It often outperforms grid search for the same computational budget especially on larger search spaces.
- It does not guarantee finding the absolute best combination.

### 14.2 Important points to remember

- Set n_iter based on available compute budget.
- Use a fixed random seed for reproducible results.
- Follow up with grid search for final fine-tuning if needed.

### 14.3 Quick revision

Random search samples a fixed number of combinations from ranges or distributions. It usually matches grid search with far fewer trials because it tries many distinct values of the hyperparameters that matter. Use loguniform for scale settings and seed both the search and the model. The next lesson covers Bayesian optimization which learns from past trials to pick smarter combinations.

