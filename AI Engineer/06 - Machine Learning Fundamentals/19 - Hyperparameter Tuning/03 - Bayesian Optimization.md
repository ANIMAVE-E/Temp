# Bayesian Optimization

*AI Engineer › Machine Learning Fundamentals › Hyperparameter Tuning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/bayesian-optimization

The previous lesson covered random search that samples combinations with no memory between tries. Bayesian Optimization learns from every previous try using that knowledge to pick smarter combinations going forward.

![Past trial results used to intelligently pick the next hyperparameter combination to try](../images/bayesian-optimization/1785842387125-53014736.png)

*This is exactly what Bayesian optimization does: it learns from past trials to choose smarter combinations to try next.*

---

## 1. Introduction

### 1.1 What is it?

Bayesian Optimization is a tuning method that builds a cheap model of the score surface from every trial so far. It then uses that model to choose the next hyperparameters to try. The cheap model is called the surrogate. The rule that picks the next point is called the acquisition function.

### 1.2 Why does it exist?

Grid search and random search ignore what earlier trials showed. If gamma = 10 scored badly they may still try gamma = 8. When one trial means training a model for an hour that waste is expensive. Bayesian optimization exists to spend each trial where it is most likely to help.

### 1.3 Why should you learn it?

Most modern tuning tools use some form of model based search. Optuna covered next uses a related method called TPE by default and also offers a Gaussian process sampler. Knowing the surrogate and acquisition idea makes their settings and logs easy to understand.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A chef adjusting a recipe learns from every attempt tasting each version and using that feedback to guide the next change rather than randomly changing ingredients each time. Bayesian optimization tunes hyperparameters the same intelligent way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team with an expensive-to-train model wants to find good hyperparameters in as few tries as possible since each try is costly. Bayesian optimization is specifically designed to be efficient in exactly this kind of expensive-to-evaluate setting.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without Bayesian optimization teams with expensive models would have to rely on grid or random search wasting many costly training runs on clearly unpromising combinations.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Surrogate model | A cheap model that predicts the score and its uncertainty for any untested hyperparameters |
| Gaussian process | A common surrogate that gives a predicted mean and a standard deviation at every point. Module 20 covers it in detail |
| Acquisition function | The rule that scores candidate points and picks the next trial. Expected Improvement is the most common |
| Exploration | Trying points where the surrogate is uncertain |
| Exploitation | Trying points near the current best-known result |

### 3.2 Fundamental principles

Bayesian optimization builds a surrogate model of the search space from every previous result then uses that model to intelligently choose the next combination to try.

![Trying a combination and seeing the score updating belief about which regions look promising and picking the next combination using that belief](../images/bayesian-optimization/1785752386548-682046486.png)

*This continuous learning loop is what separates Bayesian optimization from the blind sampling of random search.*

### 3.3 Important components

- The surrogate model estimating performance across the search space based on past results.
- Exploration testing uncertain regions that might hide a great result.
- Exploitation refining around the best result found so far.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Try a handful of initial hyperparameter combinations.
> - Build a surrogate model estimating performance across the search space.
> - Use that model to pick the next most promising combination to try.
> - Update the surrogate model with the new result and repeat.

### 4.2 Internal processing

With a Gaussian process surrogate every untested point gets a predicted mean score and an uncertainty. Expected Improvement or EI combines both. It asks how much better than the current best this point is likely to be on average. A point with a high mean scores well and so does a point with high uncertainty. That is how the balance between exploitation and exploration happens without any manual rule.

Other surrogates exist. TPE models which hyperparameters appear in good versus bad trials. SMAC uses a random forest. They follow the same loop of fit surrogate then pick next point then evaluate then update.

### 4.3 Data flow

Each trial's result flows into the surrogate model refining its estimates. Those refined estimates then guide which combination gets tried next.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Bayesian optimization automatically balances exploitation trying combinations near the current best against exploration trying combinations in uncertain regions that might hide something better.

![Exploiting by trying combinations near the current best exploring by trying combinations in uncertain regions and Bayesian optimization balancing both automatically](../images/bayesian-optimization/1785752388072-344151027.png)

*This automatic balance is exactly what makes Bayesian optimization more sample-efficient than either grid or random search.*

### 5.2 Component interaction

- Bayesian optimization improves on grid search and random search covered in the two previous lessons by learning from past trials.
- It is most valuable for expensive models like the gradient boosting models from Module 11 and neural networks.
- Optuna covered next is a popular library for model based tuning. Its default TPE sampler follows the same loop.

### 5.3 Scalability considerations

Bayesian optimization usually needs fewer trials than random search to reach a good score. The trials are sequential though because each one depends on the last. A Gaussian process also becomes slow beyond a few thousand trials and struggles above about 20 hyperparameters. For large spaces or many parallel workers TPE or random search with early stopping often scales better.

### 5.4 Where it fits in production

Bayesian optimization is commonly used in production for tuning large expensive-to-train models where every training run has a real cost.

---

## 6. Examples

### 6.1 Beginner example

See what a surrogate believes after 3 trials. The hyperparameter x has been tried at 0.5 2.5 and 4.5. The Gaussian process predicts the score everywhere else.

```python
import numpy as np
from sklearn.gaussian_process import GaussianProcessRegressor
from sklearn.gaussian_process.kernels import Matern

tried_x = np.array([[0.5], [2.5], [4.5]])
scores = np.array([0.70, 0.86, 0.78])

gp = GaussianProcessRegressor(kernel=Matern(length_scale=1.0, nu=2.5), optimizer=None, normalize_y=True)
gp.fit(tried_x, scores)

for x in [0.5, 1.5, 2.5, 3.5, 7.0]:
    mean, std = gp.predict([[x]], return_std=True)
    print(f"x = {x:.1f}  predicted score = {mean[0]:.3f}  uncertainty = {std[0]:.3f}")
```

```text
x = 0.5  predicted score = 0.700  uncertainty = 0.000
x = 1.5  predicted score = 0.780  uncertainty = 0.047
x = 2.5  predicted score = 0.860  uncertainty = 0.000
x = 3.5  predicted score = 0.820  uncertainty = 0.047
x = 7.0  predicted score = 0.779  uncertainty = 0.065
```

At tried points the uncertainty is zero. Between tried points it is moderate. Far away at x = 7 the model knows the least so the uncertainty is highest and the mean falls back to the average score.

### 6.2 Intermediate example

Expected Improvement picks the next point from that surrogate. The xi setting asks for a minimum improvement. Raising it pushes the search towards uncertain regions.

```python
import numpy as np
from scipy.stats import norm
from sklearn.gaussian_process import GaussianProcessRegressor
from sklearn.gaussian_process.kernels import Matern

tried_x = np.array([[0.5], [2.5], [4.5]])
scores = np.array([0.70, 0.86, 0.78])
gp = GaussianProcessRegressor(kernel=Matern(length_scale=1.0, nu=2.5), optimizer=None, normalize_y=True)
gp.fit(tried_x, scores)

candidates = np.linspace(0, 7, 701).reshape(-1, 1)
mu, sigma = gp.predict(candidates, return_std=True)
best = scores.max()

for xi in [0.0, 0.05, 0.2]:
    improvement = mu - best - xi
    z = improvement / np.maximum(sigma, 1e-9)
    ei = improvement * norm.cdf(z) + sigma * norm.pdf(z)
    pick = candidates[np.argmax(ei), 0]
    print(f"xi = {xi:4.2f}  next x = {pick:.2f}  predicted score there = {mu[np.argmax(ei)]:.3f}  uncertainty = {sigma[np.argmax(ei)]:.3f}")
```

```text
xi = 0.00  next x = 3.00  predicted score there = 0.849  uncertainty = 0.035
xi = 0.05  next x = 3.22  predicted score there = 0.837  uncertainty = 0.043
xi = 0.20  next x = 7.00  predicted score there = 0.779  uncertainty = 0.065
```

With xi = 0 the search exploits and stays close to the best point at 2.5. With xi = 0.2 it explores and jumps to the far edge where nothing is known. The default in most libraries is a small value such as 0.01.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> DeepMind reported in 2018 that it used Bayesian optimization to tune AlphaGo during development and that this improved its win rate in self play. Each trial meant many games so saving trials mattered a lot.

---

## 7. Code Implementation

### 7.1 Complete implementation

The original example used BayesSearchCV from scikit-optimize. That project is no longer actively maintained and it is not part of the standard toolset used in this course. The version below builds the full loop with scikit-learn and SciPy so every step is visible. It tunes gamma of an SVM on the breast cancer dataset using 3 random trials then 7 trials chosen by Expected Improvement.

```python
import numpy as np
from scipy.stats import norm
from sklearn.datasets import load_breast_cancer
from sklearn.gaussian_process import GaussianProcessRegressor
from sklearn.gaussian_process.kernels import Matern
from sklearn.model_selection import cross_val_score
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.svm import SVC

X, y = load_breast_cancer(return_X_y=True)

def objective(log_gamma):
    model = make_pipeline(StandardScaler(), SVC(C=10, gamma=10 ** log_gamma))
    return cross_val_score(model, X, y, cv=5).mean()

def expected_improvement(candidates, gp, best, xi=0.01):
    mu, sigma = gp.predict(candidates, return_std=True)
    sigma = np.maximum(sigma, 1e-9)
    z = (mu - best - xi) / sigma
    return (mu - best - xi) * norm.cdf(z) + sigma * norm.pdf(z)

rng = np.random.default_rng(0)
candidates = np.linspace(-5, 1, 400).reshape(-1, 1)

tried = list(rng.uniform(-5, 1, size=3))
scores = [objective(g) for g in tried]

for step in range(7):
    gp = GaussianProcessRegressor(kernel=Matern(nu=2.5), normalize_y=True, alpha=1e-6, random_state=0)
    gp.fit(np.array(tried).reshape(-1, 1), scores)
    ei = expected_improvement(candidates, gp, max(scores))
    next_g = float(candidates[np.argmax(ei), 0])
    tried.append(next_g)
    scores.append(objective(next_g))

for i, (g, s) in enumerate(zip(tried, scores), start=1):
    kind = "random" if i <= 3 else "chosen by EI"
    print(f"Trial {i:2d} ({kind:12}): log10 gamma = {g:5.2f}  accuracy = {s:.4f}")

best = int(np.argmax(scores))
print(f"Best gamma = {10 ** tried[best]:.5f} with accuracy {scores[best]:.4f}")
```

```text
Trial  1 (random      ): log10 gamma = -1.18  accuracy = 0.9631
Trial  2 (random      ): log10 gamma = -3.38  accuracy = 0.9666
Trial  3 (random      ): log10 gamma = -4.75  accuracy = 0.8823
Trial  4 (chosen by EI): log10 gamma = -3.54  accuracy = 0.9614
Trial  5 (chosen by EI): log10 gamma = -2.29  accuracy = 0.9737
Trial  6 (chosen by EI): log10 gamma =  1.00  accuracy = 0.6274
Trial  7 (chosen by EI): log10 gamma = -1.71  accuracy = 0.9789
Trial  8 (chosen by EI): log10 gamma = -2.79  accuracy = 0.9719
Trial  9 (chosen by EI): log10 gamma = -0.52  accuracy = 0.9173
Trial 10 (chosen by EI): log10 gamma = -1.96  accuracy = 0.9789
Best gamma = 0.01964 with accuracy 0.9789
```

### 7.2 Code explanation

- objective trains a scaled SVM with a given gamma and returns its 5-fold accuracy. This is the expensive black box.
- gamma is searched on a log10 scale from -5 to 1 because its useful values span several powers of ten.
- Each step refits the Gaussian process on all trials so far and computes Expected Improvement on 400 candidate points.
- Trial 6 tried the edge at log10 gamma = 1 because nothing was known there. It scored badly so the search moved back. That is exploration in action.
- Trials 7 and 10 refine the region around log10 gamma = -1.8 which is exploitation.

### 7.3 Best coding practices

- Search scale hyperparameters such as C gamma and learning rate in log space.
- Start with a few random trials so the surrogate has something to learn from. Around 5 to 10 is common.
- Use a library such as Optuna for real projects. Writing the loop yourself is for understanding.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Optuna with TPESampler by default and GPSampler for Gaussian process search.
- BoTorch and Ax from Meta built on PyTorch for Gaussian process based optimization.
- Hyperopt which introduced TPE and SMAC3 which uses random forest surrogates.
- KerasTuner which includes a BayesianOptimization tuner for Keras models.

### 8.2 Frameworks

Most of these libraries share the same shape. You write an objective function that takes hyperparameters and returns a score. The library owns the surrogate and the acquisition step.

### 8.3 Tools

Managed services such as Amazon SageMaker Automatic Model Tuning and Google Vertex AI Vizier use Bayesian optimization as their default search strategy.

### 8.4 When to use each

Use Bayesian optimization when each training run is expensive and sample efficiency matters most. Use random search when trials are cheap and simplicity matters more.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Finds good hyperparameters using far fewer trials than grid or random search.
- Automatically balances exploring new regions against refining known good ones.

### 9.2 Drawbacks

- Trials run mostly one after another so it uses large clusters less well than random search.
- Gaussian process surrogates slow down with many trials and work poorly in high dimensional or heavily categorical spaces.
- Adds tuning settings of its own such as the kernel and xi.

### 9.3 Trade-offs

Bayesian optimization saves trials when each trial is expensive. When trials are cheap or you have many machines running in parallel random search may finish sooner in wall clock time.

### 9.4 Common mistakes

- Using Bayesian optimization for very cheap fast-to-train models where the overhead is not worth it.
- Giving it too few initial trials to build a meaningful surrogate model.

---

## 10. Best Practices

### 10.1 Industry standards

Use Bayesian optimization specifically for expensive-to-train models where minimizing the number of trials matters most.

### 10.2 Optimization techniques

Allow enough initial random trials before relying heavily on the surrogate model's guidance.

### 10.3 Performance recommendations

Track how the best score improves over trials to judge when the search has converged and can be stopped early.

---

## 11. Real Company Usage

### 11.1 Google Vizier

Google described its internal tuning service Vizier in a KDD 2017 paper by Golovin and colleagues. Its default algorithm is Gaussian process based Bayesian optimization and it is offered on Google Cloud as Vertex AI Vizier.

### 11.2 Snoek Larochelle and Adams 2012

The NeurIPS 2012 paper Practical Bayesian Optimization of Machine Learning Algorithms showed Gaussian process tuning beating expert hand tuning on several models. Its Spearmint code made the method popular in machine learning.

### 11.3 Meta Ax and BoTorch

Meta open sourced Ax and BoTorch in 2019. They are used for tuning models and for running adaptive experiments where each trial is costly.

### 11.4 DeepMind AlphaGo

The 2018 paper Bayesian Optimization in AlphaGo by Chen and colleagues at DeepMind describes tuning AlphaGo hyperparameters this way before its matches.

### 11.5 Amazon SageMaker

SageMaker Automatic Model Tuning uses Bayesian optimization as its default strategy and also offers random grid and Hyperband strategies.

### 11.6 Microsoft NNI

Microsoft's open source NNI toolkit includes TPE and Gaussian process tuners among its built in algorithms for hyperparameter search.

### 11.7 Production architecture

Production tuning pipelines for expensive models commonly rely on Bayesian optimization to minimize the number of costly training runs needed.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare Bayesian optimization against random search on the same model tracking how quickly each converges to a good result.

### 12.2 Step-by-step implementation

1. Load a classification dataset with a moderately expensive model to train.
2. Run random search with a fixed number of trials.
3. Run Bayesian optimization with the same number of trials.
4. Compare the best score found by each and how quickly it was reached.

### 12.3 Production-ready approach

A production-ready approach uses Bayesian optimization specifically for expensive-to-train models where minimizing trial count has real cost savings.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is searching a scale parameter on a linear range so the surrogate sees huge flat regions. Another is a noisy objective. If the same settings give different scores the surrogate chases noise. Fix seeds inside the objective or use more folds.

### 13.2 Debugging techniques

If Bayesian optimization is no better than random search plot score against each hyperparameter. A flat plot means that hyperparameter barely matters. A very noisy plot means the objective needs more folds or fixed seeds.

### 13.3 Monitoring

Monitor the best-score-over-trials curve to catch early whether the search has plateaued and can be stopped.

### 13.4 Logging

Log every trial's combination and score since this history is exactly what the surrogate model relies on.

### 13.5 Security

There are no special security concerns unique to Bayesian optimization beyond standard data handling practices.

### 13.6 Cost optimization

Bayesian optimization directly reduces cost for expensive models by minimizing the number of training runs required.

---

## 14. Summary

### 14.1 Key takeaways

- Bayesian optimization learns from every previous trial to pick smarter combinations.
- It balances exploration and exploitation automatically.
- It is especially valuable for expensive-to-train models.

### 14.2 Important points to remember

- Allow enough initial trials before relying on the surrogate model.
- Use it specifically when training runs are costly.
- It adds overhead that may not be worth it for very cheap models.

### 14.3 Quick revision

Bayesian optimization fits a surrogate to past trials and uses an acquisition function such as Expected Improvement to choose the next one. It balances exploring uncertain regions with exploiting good ones and saves trials when each is expensive. The next lesson covers Optuna a popular library that runs this kind of model based search for you.

