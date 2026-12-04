# Optuna

*AI Engineer › Machine Learning Fundamentals › Hyperparameter Tuning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/optuna

The previous lesson covered the general idea behind Bayesian optimization. Optuna is one of the most popular libraries that puts model based search into practice. It adds useful features such as pruning of unpromising trials and saved studies that you can stop and resume.

![Search trials running with unpromising ones pruned early by Optuna for efficient search](../images/optuna/1785842388699-855977864.png)

*This is exactly what Optuna does: it prunes clearly unpromising trials early saving compute for more promising ones.*

---

## 1. Introduction

### 1.1 What is it?

Optuna is an open source hyperparameter optimization library for Python created by Preferred Networks and described in a KDD 2019 paper by Akiba and colleagues. You write an objective function that trains a model and returns a score. Optuna calls it many times and picks new hyperparameters for each call.

Its key design is define-by-run. The search space is written inside the objective with calls like trial.suggest_int and trial.suggest_float. So it can depend on earlier choices. For example you only ask for max_depth if the model type chosen in that trial is a tree.

### 1.2 Why does it exist?

Writing a Bayesian optimization loop by hand as in the previous lesson takes effort and leaves out many practical needs. Optuna packages the sampler pruning storage of results parallel workers and plots behind a small API.

### 1.3 Why should you learn it?

Optuna is widely used in Kaggle solutions and production projects and is supported directly by tools such as the Hugging Face Trainer. Once you know its objective study and trial pattern you can tune scikit-learn XGBoost LightGBM or PyTorch models the same way.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A cook who notices a dish is clearly failing partway through cooking stops and starts over rather than wasting time finishing it. Optuna's pruning feature applies this same practical instinct to unpromising hyperparameter trials.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants an easy-to-use tool that handles the complexity of smart hyperparameter search for them without needing to implement Bayesian optimization by hand. Optuna gives them exactly this ready-made solution.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a tool like Optuna teams would need significant expertise to implement Bayesian optimization and trial pruning correctly from scratch.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Objective function | The function Optuna calls each trial. It returns the score to maximize or minimize |
| Study | One optimization run that holds all trials and the direction maximize or minimize |
| Trial | One single attempt with one set of hyperparameter values |
| Sampler | The algorithm that picks values. TPESampler is the default for single objective studies |
| Pruner | The rule that stops weak trials early. MedianPruner is the default |

### 3.2 Fundamental principles

Optuna repeatedly suggests hyperparameter values for an objective function learning from each trial's result and automatically stopping trials early if they look unpromising partway through.

![Defining an objective function to maximize or minimize Optuna suggesting values each trial and poor trials getting pruned early automatically](../images/optuna/1785752466689-204545144.png)

*This trial-and-pruning loop is the core practical mechanism behind Optuna.*

### 3.3 Important components

- The objective function defining exactly what Optuna is trying to optimize.
- The suggest methods letting Optuna intelligently pick each hyperparameter value per trial.
- Pruning automatically cutting off trials that are clearly not going to perform well.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define an objective function that trains a model and returns a validation score.
> - Use Optuna's suggest methods inside that function to pick hyperparameter values.
> - Run a study letting Optuna intelligently choose and test many trials.
> - Retrieve the best hyperparameters found once the study completes.

### 4.2 Internal processing

Internally each call to a suggest method asks the sampler for a value. The default TPESampler which stands for Tree-structured Parzen Estimator splits past trials into a good group and a bad group. It models where each group's values lie and suggests values that are likely under the good model and unlikely under the bad one. The first 10 trials are random to give it data to learn from.

For pruning the objective calls trial.report(score, step) during training. The pruner compares that score with other trials at the same step. MedianPruner stops a trial whose score is worse than the median of earlier trials at that step. The objective then raises optuna.TrialPruned.

### 4.3 Data flow

Each trial's intermediate and final results flow back into Optuna's sampler refining its suggestions for future trials and informing its pruning decisions.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

If a trial looks bad partway through training Optuna can stop it early rather than wasting compute finishing it. That saved compute then goes toward testing more promising trials instead.

![A trial looking bad partway through training Optuna stopping it early and saved compute going to more promising trials](../images/optuna/1785752468148-790053067.png)

*This pruning feature is one of Optuna's most valuable practical advantages over plain Bayesian optimization.*

### 5.2 Component interaction

- Optuna applies the model based search idea from the previous lesson. Its default TPE sampler is a different surrogate than the Gaussian process and Optuna also offers GPSampler.
- It works with the deep learning frameworks taught later through pruning callbacks in the optuna-integration package.
- Early stopping covered next addresses a related problem: when to stop a single training run.

### 5.3 Scalability considerations

Optuna scales across processes and machines by pointing several workers at the same storage. Use a SQLite file for one machine or a MySQL or PostgreSQL database for many. Pruning saves the most when each trial trains for many epochs or boosting rounds.

### 5.4 Where it fits in production

Optuna is commonly used in production tuning pipelines especially for models where each training run is time-consuming or costly.

---

## 6. Examples

### 6.1 Beginner example

Tune one hyperparameter: the alpha of ridge regression on the diabetes dataset that ships with scikit-learn. alpha is searched on a log scale because good values span several powers of ten.

```python
import optuna
from sklearn.datasets import load_diabetes
from sklearn.linear_model import Ridge
from sklearn.model_selection import cross_val_score

optuna.logging.set_verbosity(optuna.logging.WARNING)
X, y = load_diabetes(return_X_y=True)

def objective(trial):
    alpha = trial.suggest_float("alpha", 1e-4, 100.0, log=True)
    mse = -cross_val_score(Ridge(alpha=alpha), X, y, cv=5, scoring="neg_mean_squared_error").mean()
    return mse

study = optuna.create_study(direction="minimize", sampler=optuna.samplers.TPESampler(seed=0))
study.optimize(objective, n_trials=30)

print("Best alpha:", round(study.best_params["alpha"], 4))
print("Best cross validated MSE:", round(study.best_value, 1))
print(study.trials_dataframe()[["number", "params_alpha", "value"]].head(3).round(4).to_string(index=False))
```

```text
Best alpha: 0.0005
Best cross validated MSE: 2993.0
 number  params_alpha     value
      0        0.1963 3033.0297
      1        1.9550 3802.5538
      2        0.4136 3129.2002
```

direction="minimize" is used because lower MSE is better. The scikit-learn scorer returns negative MSE so the code flips the sign. trials_dataframe gives every trial as a pandas table which is handy for analysis.

### 6.2 Intermediate example

Now add pruning. An SGDClassifier trains for 20 epochs with partial_fit. After each epoch the trial reports validation accuracy and Optuna decides whether to stop it.

```python
import numpy as np
import optuna
from sklearn.datasets import load_breast_cancer
from sklearn.linear_model import SGDClassifier
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler

optuna.logging.set_verbosity(optuna.logging.WARNING)
X, y = load_breast_cancer(return_X_y=True)
X_train, X_valid, y_train, y_valid = train_test_split(X, y, test_size=0.3, stratify=y, random_state=0)
scaler = StandardScaler().fit(X_train)
X_train, X_valid = scaler.transform(X_train), scaler.transform(X_valid)

def objective(trial):
    alpha = trial.suggest_float("alpha", 1e-6, 1.0, log=True)
    eta0 = trial.suggest_float("eta0", 1e-5, 1.0, log=True)
    model = SGDClassifier(alpha=alpha, learning_rate="constant", eta0=eta0, random_state=0)
    for epoch in range(20):
        model.partial_fit(X_train, y_train, classes=np.unique(y))
        accuracy = model.score(X_valid, y_valid)
        trial.report(accuracy, epoch)
        if trial.should_prune():
            raise optuna.TrialPruned()
    return accuracy

study = optuna.create_study(
    direction="maximize",
    sampler=optuna.samplers.TPESampler(seed=1),
    pruner=optuna.pruners.MedianPruner(n_startup_trials=5, n_warmup_steps=3),
)
study.optimize(objective, n_trials=40)

states = [t.state for t in study.trials]
print("Completed trials:", states.count(optuna.trial.TrialState.COMPLETE))
print("Pruned trials:   ", states.count(optuna.trial.TrialState.PRUNED))
print("Best accuracy:   ", round(study.best_value, 4))
```

```text
Completed trials: 26
Pruned trials:    14
Best accuracy:    0.9649
```

14 of 40 trials were stopped early which saved most of their epochs. n_startup_trials=5 means no pruning happens until 5 trials have finished. n_warmup_steps=3 means a trial is never pruned in its first 3 epochs when scores are still noisy.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team tuning a LightGBM model on a large tabular dataset runs Optuna with a PostgreSQL storage URL on several machines at once. Each worker pulls the next trial from the shared study. Boosting rounds are reported to the pruner so weak trials stop after a few hundred rounds instead of a few thousand.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of hyperparameter tuning using Optuna.

```python
import optuna
import pandas as pd
from sklearn.ensemble import RandomForestClassifier
from sklearn.model_selection import cross_val_score

optuna.logging.set_verbosity(optuna.logging.WARNING)

data = pd.DataFrame({
    "tumor_size": [1.2, 1.5, 0.9, 4.5, 1.1, 1.4, 4.8, 1.0, 4.6, 1.3],
    "is_malignant": [0,   0,   0,   1,   0,   0,   1,   0,   1,   0]
})

X = data[["tumor_size"]]
y = data["is_malignant"]

def objective(trial):
    n_estimators = trial.suggest_int("n_estimators", 50, 300)
    max_depth = trial.suggest_int("max_depth", 2, 20)

    model = RandomForestClassifier(n_estimators=n_estimators, max_depth=max_depth, random_state=0)
    score = cross_val_score(model, X, y, cv=3).mean()
    return score

study = optuna.create_study(direction="maximize", sampler=optuna.samplers.TPESampler(seed=42))
study.optimize(objective, n_trials=20)

print("Best parameters:", study.best_params)
print("Best score:", study.best_value)
print("Trials run:", len(study.trials))
```

```text
Best parameters: {'n_estimators': 144, 'max_depth': 20}
Best score: 1.0
Trials run: 20
```

### 7.2 Code explanation

- trial.suggest_int asks the sampler for an integer in the range including both ends.
- create_study(direction="maximize") is needed because accuracy should go up. The default direction is minimize.
- TPESampler(seed=42) and random_state=0 on the forest make the run repeatable. Without seeds you will see different best parameters each run.
- set_verbosity(WARNING) hides the log line Optuna prints for every trial.
- Every trial scores 1.0 on this perfectly separable toy data so the first trial is reported as best. On real data the scores spread out and the choice becomes meaningful.

### 7.3 Best coding practices

- Keep the objective focused on training and returning one score.
- Use log=True in suggest_float for learning rates and regularisation strengths.
- Report intermediate scores and raise optuna.TrialPruned when trial.should_prune() is true.
- Use a storage URL with load_if_exists=True so long studies survive crashes and can be resumed.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Optuna itself providing studies samplers such as TPESampler GPSampler CmaEsSampler and RandomSampler and pruners such as MedianPruner and HyperbandPruner.
- optuna-integration a separate package with callbacks for PyTorch Lightning XGBoost LightGBM and MLflow.
- optuna-dashboard a web interface for watching studies live.

### 8.2 Frameworks

The Hugging Face Transformers Trainer has a hyperparameter_search method that can use Optuna as its backend. Plain scikit-learn models need no integration at all because cross_val_score fits inside the objective.

### 8.3 Tools

optuna.visualization has functions such as plot_optimization_history and plot_param_importances. They need plotly installed. optuna.visualization.matplotlib offers the same plots with matplotlib.

### 8.4 When to use each

Use Optuna when you want a practical ready-to-use Bayesian optimization tool with automatic pruning support built in.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Combines Bayesian-style smart search with automatic pruning of unpromising trials.
- Easy to integrate into existing training code with minimal changes.

### 9.2 Drawbacks

- Adds a dependency and a new API compared with scikit-learn's built-in search tools.
- Pruning needs a model that trains in steps and code that reports scores at each step.
- Results change between runs unless both the sampler and the model are seeded.

### 9.3 Trade-offs

Optuna offers powerful practical Bayesian optimization with pruning. But it trades away some of the simplicity of scikit-learn's built-in grid and random search tools.

### 9.4 Common mistakes

- Forgetting direction="maximize" when returning accuracy so Optuna searches for the worst model.
- Not reporting intermediate results and so missing out on pruning.
- Searching learning rates on a linear scale instead of using log=True.

---

## 10. Best Practices

### 10.1 Industry standards

Use Optuna as a strong default choice for hyperparameter tuning in modern machine learning projects.

### 10.2 Optimization techniques

Enable pruning wherever possible especially for models with iterative training like gradient boosting or neural networks.

### 10.3 Performance recommendations

Use Optuna's visualization tools to understand which hyperparameters matter most focusing future tuning effort accordingly.

---

## 11. Real Company Usage

### 11.1 Preferred Networks

Optuna was built at the Japanese company Preferred Networks and released as open source in 2018. The KDD 2019 paper Optuna: A Next-generation Hyperparameter Optimization Framework describes its define-by-run design.

### 11.2 Hugging Face Transformers

Trainer.hyperparameter_search in Transformers supports Optuna as one of its backends. You pass a function that returns a search space and the trainer runs the study.

### 11.3 LightGBM Tuner

Optuna provides LightGBMTuner which tunes LightGBM hyperparameters step by step in a fixed order. It now lives in the optuna-integration package.

### 11.4 Kaggle

Optuna appears in many public Kaggle notebooks and competition write-ups for tuning gradient boosting models because it is quick to set up and handles mixed integer float and categorical spaces.

### 11.5 Distributed studies

Optuna documents running one study from many processes by sharing an RDB storage such as MySQL or PostgreSQL. Each worker calls optimize on the same study name.

### 11.6 MLflow tracking

The MLflowCallback in optuna-integration logs every trial as an MLflow run so tuning results sit next to other experiments.

### 11.7 Production architecture

Production tuning pipelines commonly integrate Optuna directly into their training scripts using pruning to save significant compute.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Use Optuna to tune a gradient boosting model comparing its results and runtime against a plain grid search approach.

### 12.2 Step-by-step implementation

1. Load a classification dataset.
2. Define an Optuna objective function for a gradient boosting model.
3. Run an Optuna study with a fixed number of trials.
4. Compare the results and total runtime against a grid search covering a similar space.

### 12.3 Production-ready approach

A production-ready approach integrates Optuna directly into the training pipeline with pruning enabled to save compute on unpromising trials.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is forgetting to return a value from the objective. Optuna then marks the trial as failed. Another is returning accuracy while leaving direction at its default minimize.

### 13.2 Debugging techniques

Call study.trials_dataframe() and sort by value. Check the state column for FAIL or PRUNED trials. If many trials fail rerun one with fixed values outside Optuna to see the real error. If the best values sit at the edge of a range widen that range.

### 13.3 Monitoring

Use Optuna's built-in visualization tools to monitor how the study is progressing and which trials were pruned.

### 13.4 Logging

Optuna keeps every trial's parameters values state and duration in the study. Use a SQLite or database storage URL to keep them after the process ends.

### 13.5 Security

Storage URLs often include database passwords. Read them from environment variables instead of writing them in code.

### 13.6 Cost optimization

Enable pruning to significantly reduce compute cost by cutting off unpromising trials before they finish training.

---

## 14. Summary

### 14.1 Key takeaways

- Optuna implements Bayesian-style hyperparameter optimization as a practical easy-to-use tool.
- Its pruning feature saves significant compute by stopping unpromising trials early.
- It integrates smoothly with most popular machine learning frameworks.

### 14.2 Important points to remember

- Enable pruning wherever possible especially for iterative models.
- Use suggest methods to define the search space inside the objective function.
- Use Optuna's visualization tools to understand hyperparameter importance.

### 14.3 Quick revision

Optuna runs model based hyperparameter search through a simple objective study and trial API. Its default TPE sampler learns from past trials and its pruners stop weak trials early when you report intermediate scores. Seed the sampler and the model for repeatable results. The next lesson covers early stopping which decides when to stop a single training run.

