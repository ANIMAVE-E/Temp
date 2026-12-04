# Hyperparameter Spaces

*AI Engineer › Machine Learning Fundamentals › Hyperparameter Tuning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/hyperparameter-spaces

The previous lesson covered early stopping that decides when to stop a single training run. This final lesson of the module steps back to a more fundamental question: how do you decide what values to search over in the first place?

![A hyperparameter space defining ranges for learning rate tree depth and regularization](../images/hyperparameter-spaces/1785842391876-551235342.png)

*This is exactly what a hyperparameter space is: the defined range of values each hyperparameter is allowed to take during a search.*

---

## 1. Introduction

### 1.1 What is it?

A hyperparameter space defines the range or set of values that a tuning technique like grid search random search or Bayesian optimization is allowed to explore for each hyperparameter.

Each hyperparameter gets three decisions: its type (continuous whole number or categorical) its bounds and its scale (linear or logarithmic). Some spaces are also conditional. The gamma of an SVM only exists when the kernel is rbf so it should only be searched in that branch.

### 1.2 Why does it exist?

Every tuning technique needs to know which values are even worth considering. Hyperparameter spaces exist to define exactly that search boundary.

### 1.3 Why should you learn it?

Grid search random search Bayesian optimisation and Optuna from this module can only find the best point inside the space you give them. A space that is too narrow hides the best value. A space on the wrong scale wastes most trials. Designing the space is often worth more than switching to a cleverer search method.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Searching for a good oven temperature only between 500 and 600 degrees would miss the actually correct answer if it happens to be 350 degrees. A poorly defined hyperparameter space causes this same kind of missed opportunity.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants their tuning process to actually have a chance of finding a great result not just the best option among a poorly chosen set of candidates. Careful hyperparameter space design directly determines this.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without careful hyperparameter space design even the most sophisticated tuning technique covered in this module can only find the best option within a badly chosen limited range.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Continuous space | A range where any real value is allowed like a learning rate between 0.0001 and 0.1 |
| Discrete (integer) space | A range of whole numbers like tree depth from 2 to 20 |
| Categorical space | A fixed set of distinct choices like a kernel type or the name of an algorithm |
| Log scale | Sampling so that each power of ten gets the same share of trials |
| Conditional space | A hyperparameter that only exists for some values of another one |

### 3.2 Fundamental principles

Every hyperparameter needs a well defined type of space because each tuning technique samples or enumerates it differently. Grid search needs a finite list per hyperparameter. Random search needs a list or a probability distribution. Bayesian methods and Optuna need typed bounds so they can build a model of which regions look promising.

![A continuous space allowing any value in a range like learning rate a discrete space using whole numbers like tree depth a categorical space using a fixed set of choices and every search method needing a well-defined space](../images/hyperparameter-spaces/1785752645902-709088938.png)

*Recognizing which type of space a hyperparameter belongs to is the first step in designing a good search.*

### 3.3 Important components

- Continuous spaces used for hyperparameters like learning rate or regularization strength.
- Discrete spaces used for hyperparameters like the number of trees or maximum depth.
- Categorical spaces used for hyperparameters like the choice of solver or kernel type.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify each hyperparameter that needs tuning.
> - Decide whether it is continuous discrete or categorical.
> - Choose a sensible range or set of values based on domain knowledge.
> - Decide whether a linear or logarithmic scale fits the parameter best.

### 4.2 Internal processing

Internally the space decides what a trial can even look like. Grid search takes the Cartesian product of every list so 5 values for each of 4 hyperparameters is already 625 fits per fold. Random search draws each hyperparameter from its distribution independently. Optuna's TPE sampler starts by sampling the space at random and then draws more often from the regions where good trials landed.

### 4.3 Data flow

The hyperparameter space definition flows directly into whichever tuning technique is being used shaping every single combination that technique will ever try.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Take a learning rate between 0.0001 and 0.1. On a linear scale 90 percent of the range lies between 0.01 and 0.1 so almost every random sample lands there and values like 0.0005 are almost never tried. A logarithmic scale gives each power of ten (0.0001 to 0.001 then 0.001 to 0.01 then 0.01 to 0.1) an equal share of samples.

![A learning rate from 0.0001 to 0.1 a linear scale wasting most samples on large values and a log scale sampling every order of magnitude fairly](../images/hyperparameter-spaces/1785752647329-90599742.png)

*This scale choice quietly determines whether a search technique actually explores the full range effectively.*

### 5.2 Component interaction

- Hyperparameter spaces are the shared foundation that grid search random search Bayesian optimisation and Optuna from this module all depend on.
- They relate closely to specific algorithms like the regularisation strength alpha in ridge and lasso regression from Module 10 which is usually searched on a log scale.
- Early stopping from the previous lesson can remove the number of rounds from the space entirely and leave the search with fewer dimensions.
- This closes the Hyperparameter Tuning module. The next module Probability-Based Models starts with Bayesian Networks.

### 5.3 Scalability considerations

The size of a grid grows multiplicatively with every hyperparameter you add while random and Bayesian search cost a fixed number of trials. Keep the space to the hyperparameters that really matter (for boosted trees usually learning rate depth and number of rounds or early stopping) and leave the rest at sensible defaults.

### 5.4 Where it fits in production

Hyperparameter space design is a foundational step in any production tuning pipeline defined once and reused across many tuning runs.

---

## 6. Examples

### 6.1 Beginner example

Sample 10,000 learning rates between 0.0001 and 0.1 once on a linear scale and once on a log scale and count where they land.

```python
import numpy as np
from scipy.stats import uniform, loguniform

linear = uniform(loc=0.0001, scale=0.1 - 0.0001).rvs(size=10000, random_state=0)
log_scale = loguniform(0.0001, 0.1).rvs(size=10000, random_state=0)

for name, samples in [("Linear", linear), ("Log", log_scale)]:
    shares = [np.mean((samples >= lo) & (samples < hi)) for lo, hi in [(0.0001, 0.001), (0.001, 0.01), (0.01, 0.1)]]
    print(f"{name:<7} 1e-4 to 1e-3: {shares[0]:.0%}   1e-3 to 1e-2: {shares[1]:.0%}   1e-2 to 1e-1: {shares[2]:.0%}")
```

```text
Linear  1e-4 to 1e-3: 1%   1e-3 to 1e-2: 9%   1e-2 to 1e-1: 90%
Log     1e-4 to 1e-3: 34%   1e-3 to 1e-2: 33%   1e-2 to 1e-1: 33%
```

With a linear scale only 1 in 100 trials ever tests a learning rate below 0.001. With a log scale every order of magnitude is explored equally.

### 6.2 Intermediate example

Compare a narrow linear space with a well designed one using the same search budget. The complete implementation in section 7 does exactly this with 20 trials each.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The XGBoost LightGBM and scikit-learn documentation list typical ranges for their main parameters. Libraries such as Optuna and Ray Tune make log scales and conditional parameters first class options because practitioners need them all the time.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example. RandomizedSearchCV from scikit-learn tunes HistGradientBoostingClassifier on the built-in breast cancer data twice with 20 trials each. The first space is narrow and linear. The second uses log scales and sensible bounds.

```python
from scipy.stats import loguniform, randint, uniform
from sklearn.datasets import load_breast_cancer
from sklearn.model_selection import RandomizedSearchCV
from sklearn.ensemble import HistGradientBoostingClassifier

X, y = load_breast_cancer(return_X_y=True)

spaces = {
    "Narrow linear space": {
        "learning_rate": uniform(0.0001, 0.0009),
        "max_depth": randint(2, 4),
        "max_iter": randint(20, 60),
    },
    "Well designed space": {
        "learning_rate": loguniform(0.001, 0.3),
        "max_depth": randint(2, 9),
        "max_iter": randint(50, 400),
        "l2_regularization": loguniform(1e-4, 10),
    },
}

for name, space in spaces.items():
    search = RandomizedSearchCV(
        HistGradientBoostingClassifier(random_state=0),
        param_distributions=space,
        n_iter=20,
        cv=5,
        scoring="roc_auc",
        random_state=0,
        n_jobs=-1,
    )
    search.fit(X, y)
    best_lr = search.best_params_["learning_rate"]
    print(f"{name:<20} best CV AUC: {search.best_score_:.4f}  best learning_rate: {best_lr:.4f}")
```

```text
Narrow linear space  best CV AUC: 0.9763  best learning_rate: 0.0006
Well designed space  best CV AUC: 0.9948  best learning_rate: 0.1178
```

### 7.2 Code explanation

- scipy.stats.loguniform(0.001, 0.3) samples the learning rate on a log scale. uniform(0.0001, 0.0009) means a start of 0.0001 and a width of 0.0009 so it covers 0.0001 to 0.001.
- randint(2, 9) gives whole numbers from 2 to 8 because the upper bound is excluded.
- l2_regularization is also log scaled because useful values range from almost none to strong.
- The narrow space only allows tiny learning rates and few rounds so even its best trial underfits. The same 20 trials in a well designed space find a much better model.

### 7.3 Best coding practices

- Use a logarithmic scale for hyperparameters that span several orders of magnitude such as learning rate regularisation strength C and gamma.
- Base bounds on library documentation or published defaults rather than arbitrary guesses.
- Give hyperparameters that only apply in some settings a conditional space instead of searching them everywhere.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn uses lists for GridSearchCV and lists or scipy.stats distributions such as loguniform and randint for RandomizedSearchCV.
- Optuna provides suggest_int suggest_float and suggest_categorical with log=True and step options.
- Ray Tune and Hyperopt offer similar loguniform randint and choice building blocks.

Optuna builds the space while the objective runs so conditional spaces are just normal Python if statements. This snippet (it needs pip install optuna) searches over two model families and only asks for gamma when the kernel is rbf.

```python
import optuna
from sklearn.datasets import load_breast_cancer
from sklearn.model_selection import cross_val_score
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.svm import SVC
from sklearn.ensemble import HistGradientBoostingClassifier

X, y = load_breast_cancer(return_X_y=True)

def objective(trial):
    model_name = trial.suggest_categorical("model", ["svm", "boosting"])
    if model_name == "svm":
        c = trial.suggest_float("svm_C", 1e-3, 1e3, log=True)
        kernel = trial.suggest_categorical("svm_kernel", ["linear", "rbf"])
        params = {"C": c, "kernel": kernel}
        if kernel == "rbf":
            params["gamma"] = trial.suggest_float("svm_gamma", 1e-4, 1e1, log=True)
        model = make_pipeline(StandardScaler(), SVC(**params))
    else:
        model = HistGradientBoostingClassifier(
            learning_rate=trial.suggest_float("hgb_learning_rate", 1e-3, 0.3, log=True),
            max_depth=trial.suggest_int("hgb_max_depth", 2, 8),
            max_iter=trial.suggest_int("hgb_max_iter", 50, 800, log=True),
            random_state=0,
        )
    return cross_val_score(model, X, y, cv=5, scoring="roc_auc").mean()

study = optuna.create_study(direction="maximize", sampler=optuna.samplers.TPESampler(seed=0))
study.optimize(objective, n_trials=40)
print("Best parameters:", study.best_params)
print("Best CV AUC:", round(study.best_value, 4))
```

### 8.2 Frameworks

Every tuning framework covered in this module needs an explicit space definition. They differ in how they express it. scikit-learn takes a static dictionary while Optuna defines the space inside the objective function which makes conditional and nested spaces easy.

### 8.3 Tools

Library documentation such as the XGBoost parameter guide and the scikit-learn user guide describes what each hyperparameter does and its default. These are good starting points for bounds.

### 8.4 When to use each

Use continuous log-scaled spaces for hyperparameters like learning rate. Use discrete spaces for counts like tree depth. Use categorical spaces for fixed choices like solver type.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A well-designed space makes every tuning technique in this module far more effective.
- Encodes useful domain knowledge directly into the search process.

### 9.2 Drawbacks

- Requires some upfront domain knowledge or experimentation to design well.
- A poorly chosen space can silently limit how good a result any tuning technique can find.

### 9.3 Trade-offs

A carefully designed hyperparameter space greatly improves tuning results. But it trades away the convenience of blindly picking arbitrary ranges without any domain thought.

### 9.4 Common mistakes

- Using a linear scale for a hyperparameter like learning rate that needs a logarithmic scale.
- Choosing an overly narrow range that excludes the best value entirely.
- Searching hyperparameters that do not apply in a given configuration which wastes trials.

---

## 10. Best Practices

### 10.1 Industry standards

Base initial hyperparameter ranges on published defaults or domain knowledge then refine based on early tuning results.

### 10.2 Optimization techniques

Use logarithmic scales for any hyperparameter that naturally spans multiple orders of magnitude.

### 10.3 Performance recommendations

Start with a wider space during initial exploration then narrow it around promising regions for final fine-tuning.

---

## 11. Real Company Usage

### 11.1 scikit-learn

scikit-learn's RandomizedSearchCV accepts scipy.stats distributions and its documentation recommends loguniform for parameters such as C and gamma.

### 11.2 Optuna

Optuna (developed by Preferred Networks) defines spaces inside the objective with suggest_float(log=True) suggest_int and suggest_categorical. This define by run design is what makes conditional spaces simple.

### 11.3 Random search research

Bergstra and Bengio's 2012 paper Random Search for Hyper-Parameter Optimization showed that random search over a well chosen space often beats grid search because only a few hyperparameters really matter for a given problem.

### 11.4 Google Vizier

Google's published Vizier paper (2017) describes an internal tuning service where every parameter is declared with a type bounds and a scaling option such as linear or log.

### 11.5 Production architecture

Production tuning pipelines commonly maintain well-documented reusable hyperparameter space definitions for their most commonly tuned models.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Design a well-scaled hyperparameter space for a gradient boosting model and compare tuning results against a poorly designed arbitrary space.

### 12.2 Step-by-step implementation

1. Load a classification dataset and choose a gradient boosting model.
2. Define a poorly designed hyperparameter space with a linear-scaled learning rate.
3. Define a well-designed space with a log-scaled learning rate and sensible ranges.
4. Compare the tuning results found by each space design.

### 12.3 Production-ready approach

A production-ready approach documents and reuses well-designed hyperparameter spaces for commonly tuned models refining them over time based on results.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is defining a hyperparameter range so narrow that the actual best value falls just outside it silently limiting tuning results.

### 13.2 Debugging techniques

If tuning consistently selects a value at the very edge of its defined range that is a strong signal the range should be widened.

### 13.3 Monitoring

Review which regions of the hyperparameter space tuning runs tend to favor over time refining the space definition accordingly.

### 13.4 Logging

Log the exact hyperparameter space definition used for every tuning run making results fully reproducible and comparable later.

### 13.5 Security

Space design adds no security risk of its own. Keep tuning runs from reading the test set so the chosen space and the reported score stay honest.

### 13.6 Cost optimization

A well-designed appropriately scaled space reduces wasted tuning effort indirectly saving compute cost across the entire search process.

---

## 14. Summary

### 14.1 Key takeaways

- A hyperparameter space defines the range or set of values a tuning technique is allowed to explore.
- Choosing continuous discrete or categorical types correctly is essential.
- Scale choice like linear versus logarithmic significantly affects tuning effectiveness.

### 14.2 Important points to remember

- Use logarithmic scales for hyperparameters spanning multiple orders of magnitude.
- Base initial ranges on domain knowledge or published defaults.
- Watch for tuning results landing at the edge of a defined range.

### 14.3 Quick revision

A well designed hyperparameter space is the foundation every tuning technique in this module depends on. Getting its types bounds and scales right matters as much as the tuning technique itself. This closes the Hyperparameter Tuning module. The next module Probability-Based Models starts with Bayesian Networks.

