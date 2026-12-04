# Grid Search

*AI Engineer › Machine Learning Fundamentals › Hyperparameter Tuning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/grid-search

The previous module made sure model evaluation results are trustworthy. This module uses that trust to actually improve models starting with Grid Search the most exhaustive way to find good hyperparameters.

![A fixed grid of hyperparameter combinations tried exhaustively with the best combination selected](../images/grid-search/1785842383743-809439456.png)

*This is exactly what grid search does: it tries every combination in a fixed grid exhaustively.*

---

## 1. Introduction

### 1.1 What is it?

Grid Search tries every combination of a set of hyperparameter values that you list in advance. Each combination is scored with cross validation and the one with the best average score wins. In scikit-learn this is the GridSearchCV class.

A hyperparameter is a setting fixed before training such as the number of neighbours in KNN or the depth of a tree. A parameter by contrast is learned from data such as the weights of a linear model.

### 1.2 Why does it exist?

Picking hyperparameters by hand means changing one value at a time and remembering what worked. It is slow and easy to get wrong. Grid search automates the loop and records every result so you can compare settings fairly on the same folds.

### 1.3 Why should you learn it?

Grid search is the simplest tuning method and the base that random search Bayesian optimization and Optuna all build on. Its API in scikit-learn with fit best_params_ best_estimator_ and cv_results_ is shared by RandomizedSearchCV so learning it once pays off across the whole module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A baker testing every combination of oven temperature and baking time to find the perfect cake is doing exactly what grid search does: systematically trying every combination to find the best result.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants to be certain they have not missed a better hyperparameter combination within a reasonable well-defined search space. Grid search guarantees every combination in that space gets tested.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without grid search teams would have to rely on manual guesswork or intuition to pick hyperparameters often missing better combinations entirely.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Hyperparameter | A setting chosen before training not learned from the data itself |
| Parameter grid | The specific set of values to try for each hyperparameter |
| Combinatorial explosion | How quickly the number of combinations grows as more parameters are added |

### 3.2 Fundamental principles

Grid search builds every possible combination from the given lists of hyperparameter values then evaluates each one using cross validation to find the best performer.

![Listing every value to try per parameter building every possible combination and testing each combination with cross validation](../images/grid-search/1785752217760-815288471.png)

*This exhaustive combination-building is the entire mechanism behind grid search.*

### 3.3 Important components

- The parameter grid defining which values to try for each hyperparameter.
- The combination-building step generating every possible pairing of values.
- Cross validation covered in the previous module used to fairly evaluate each combination.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define a list of values to try for each hyperparameter.
> - Build every possible combination of these values.
> - Evaluate each combination using cross validation.
> - Select the combination with the best average score.

### 4.2 Internal processing

Internally GridSearchCV expands the grid into a list of dictionaries with ParameterGrid. For each one it runs K-fold cross validation and stores the mean and standard deviation of the test scores in cv_results_. The combination with rank 1 becomes best_params_. Because refit=True by default it then trains one more model with those settings on all the data and stores it as best_estimator_.

If the estimator is a classifier and cv is an integer the folds are stratified. When several combinations tie for the best score the one listed first wins.

### 4.3 Data flow

The parameter grid generates a list of combinations each of which flows through a full cross validation cycle before the best combination is selected.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

With 3 parameters each having 5 values to try grid search must test 125 total combinations. This cost grows extremely fast as more parameters or values are added.

![3 parameters each with 5 values to try resulting in 125 total combinations to test with cost growing extremely fast with more parameters](../images/grid-search/1785752219337-271242221.png)

*This combinatorial explosion is grid search's single biggest practical limitation.*

### 5.2 Component interaction

- Grid search relies on the cross validation techniques covered in the previous module to fairly score each combination.
- It is commonly applied to models from Module 11 such as random forest SVM and gradient boosting.
- Random search covered next addresses grid search's main weakness by sampling combinations instead of testing all of them.

### 5.3 Scalability considerations

Total fits equal the number of combinations x the number of folds plus one refit. A grid of 72 combinations with 5-fold cross validation trains 361 models. Adding one more hyperparameter with 3 values triples that. Setting n_jobs=-1 runs fits in parallel across CPU cores but does not change the total work.

### 5.4 Where it fits in production

Grid search is commonly used for smaller search spaces or as a fine-tuning step after a broader search has already narrowed down the promising region.

---

## 6. Examples

### 6.1 Beginner example

Tune one hyperparameter: the number of neighbours k in KNN on the breast cancer dataset that ships with scikit-learn. Scaling sits inside a Pipeline so it is refitted in every fold.

```python
from sklearn.datasets import load_breast_cancer
from sklearn.model_selection import GridSearchCV
from sklearn.neighbors import KNeighborsClassifier
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

X, y = load_breast_cancer(return_X_y=True)

pipe = make_pipeline(StandardScaler(), KNeighborsClassifier())
search = GridSearchCV(pipe, {"kneighborsclassifier__n_neighbors": [1, 3, 5, 9, 15, 25]}, cv=5)
search.fit(X, y)

for k, score in zip([1, 3, 5, 9, 15, 25], search.cv_results_["mean_test_score"]):
    print(f"k = {k:2d}  mean accuracy = {score:.3f}")
print("Best:", search.best_params_)
```

```text
k =  1  mean accuracy = 0.954
k =  3  mean accuracy = 0.960
k =  5  mean accuracy = 0.965
k =  9  mean accuracy = 0.967
k = 15  mean accuracy = 0.961
k = 25  mean accuracy = 0.953
Best: {'kneighborsclassifier__n_neighbors': 9}
```

Very small k overfits to noise and very large k smooths too much. The best value sits in the middle. Notice the parameter name: inside a Pipeline you write the step name then two underscores then the parameter.

### 6.2 Intermediate example

Use ParameterGrid to count combinations before you launch a search. This is the same expansion GridSearchCV does internally.

```python
from sklearn.model_selection import ParameterGrid

grid = {"max_depth": [3, 5, 8, None], "min_samples_leaf": [1, 2, 5], "n_estimators": [100, 300]}
print("Combinations:", len(ParameterGrid(grid)))
grid["max_features"] = ["sqrt", "log2", 0.5]
print("After adding max_features:", len(ParameterGrid(grid)))
print("Fits with 5-fold CV:", len(ParameterGrid(grid)) * 5)
print("First combination:", list(ParameterGrid(grid))[0])
```

```text
Combinations: 24
After adding max_features: 72
Fits with 5-fold CV: 360
First combination: {'max_depth': 3, 'max_features': 'sqrt', 'min_samples_leaf': 1, 'n_estimators': 100}
```

Adding a single hyperparameter with 3 values tripled the work from 24 to 72 combinations. That is the combinatorial explosion in practice. Always count first and then decide whether the run is affordable.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A common pattern is coarse to fine. First search C for an SVM over powers of ten such as 0.01 0.1 1 10 and 100. If 10 wins run a second small grid such as 3 5 10 20 and 30. Two small grids cost far less than one fine grid over the whole range.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of grid search using scikit-learn.

```python
import pandas as pd
from sklearn.model_selection import GridSearchCV
from sklearn.ensemble import RandomForestClassifier

data = pd.DataFrame({
    "tumor_size": [1.2, 1.5, 0.9, 4.5, 1.1, 1.4, 4.8, 1.0, 4.6, 1.3],
    "is_malignant": [0,   0,   0,   1,   0,   0,   1,   0,   1,   0]
})

X = data[["tumor_size"]]
y = data["is_malignant"]

param_grid = {
    "n_estimators": [50, 100, 150],
    "max_depth": [3, 5, None]
}

grid_search = GridSearchCV(RandomForestClassifier(random_state=0), param_grid, cv=3)
grid_search.fit(X, y)

print("Best parameters:", grid_search.best_params_)
print("Best score:", grid_search.best_score_)
print("Combinations tried:", len(grid_search.cv_results_["params"]))
```

```text
Best parameters: {'max_depth': 3, 'n_estimators': 50}
Best score: 1.0
Combinations tried: 9
```

### 7.2 Code explanation

- GridSearchCV builds and tests all 9 combinations from the 3 by 3 parameter grid using 3 stratified folds.
- random_state=0 on the forest makes the result repeatable. Without it the forest is random and scores can change between runs.
- best_params_ and best_score_ return the winning combination and its mean cross validated score.
- Every combination scores 1.0 because the toy data is perfectly separable. The tie goes to the first combination in the grid. On real data the scores will differ and the choice becomes meaningful.
- best_estimator_ holds a forest refitted on all 10 rows with the winning settings and is ready for predict.

### 7.3 Best coding practices

- Count combinations x folds before running and keep the grid small.
- Put preprocessing in a Pipeline and tune it through step__param names so no fold leaks into another.
- Choose scoring explicitly such as f1 or neg_mean_absolute_error rather than relying on the default.
- Use log spaced values for scale parameters like C alpha or learning rate.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing GridSearchCV ParameterGrid and HalvingGridSearchCV which drops weak combinations early. The halving version is still experimental and needs from sklearn.experimental import enable_halving_search_cv first.
- XGBoost and LightGBM whose scikit-learn style wrappers work directly inside GridSearchCV.

### 8.2 Frameworks

Any estimator that follows the scikit-learn fit and predict interface can be tuned with GridSearchCV. Ray Tune also supports a grid_search option for distributed runs.

### 8.3 Tools

The cv_results_ attribute converts straight into a pandas DataFrame with pd.DataFrame(search.cv_results_). Experiment trackers like MLflow can log that table so every combination is kept for later review.

### 8.4 When to use each

Use grid search for small well-defined search spaces. Use random search or Bayesian optimization covered next for larger search spaces.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Guarantees every combination in the defined grid gets tested.
- Simple to understand and implement.

### 9.2 Drawbacks

- Cost multiplies with every added hyperparameter and value.
- Only the exact listed values are tried so the true best value between grid points is missed.
- Many grid points are wasted on hyperparameters that barely affect the score.

### 9.3 Trade-offs

Grid search guarantees thoroughness within its defined grid. But it trades away efficiency since cost grows multiplicatively with search space size.

### 9.4 Common mistakes

- Defining an overly large grid that takes an impractical amount of time to run.
- Forgetting that grid search only tests the exact values specified potentially missing a better value in between.

---

## 10. Best Practices

### 10.1 Industry standards

Use grid search for small focused search spaces especially when fine-tuning around already-promising values.

### 10.2 Optimization techniques

Start with a coarse grid to find a promising region then run a finer grid search within that narrower region.

### 10.3 Performance recommendations

Set n_jobs=-1 to use all CPU cores. For large grids try HalvingGridSearchCV which trains every candidate on a small budget first and keeps only the best for larger budgets.

---

## 11. Real Company Usage

### 11.1 scikit-learn GridSearchCV

GridSearchCV is part of scikit-learn and is the tuning tool most courses and tutorials start with. Its cv_results_ table and refit behaviour are shared with RandomizedSearchCV.

### 11.2 LIBSVM practical guide

The practical guide to SVM classification by Hsu Chang and Lin recommends a grid search over C and gamma on exponentially growing sequences followed by a finer grid near the best point. This coarse to fine advice is still widely followed.

### 11.3 Bergstra and Bengio 2012

The paper Random Search for Hyper-Parameter Optimization in JMLR 2012 showed that grid search wastes trials when only a few hyperparameters matter. It is the reason random search is covered next.

### 11.4 Ray Tune

Ray Tune is an open source library for distributed tuning. Its tune.grid_search function marks a value list to be tried exhaustively and can be mixed with random sampling for other hyperparameters.

### 11.5 Cloud tuning services

Managed services such as Amazon SageMaker Automatic Model Tuning and Google Vertex AI hyperparameter tuning offer grid search as one strategy alongside random and Bayesian search.

### 11.6 Small grids in practice

In practice grid search is most useful for one or two hyperparameters such as the regularisation strength of a linear model or k in KNN. With more dimensions teams move to random or Bayesian search.

### 11.7 Production architecture

Production tuning pipelines commonly use grid search as a fine-tuning step after a broader search technique has already narrowed the search space.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Use grid search to tune a random forest classifier and find its best-performing hyperparameter combination.

### 12.2 Step-by-step implementation

1. Load a classification dataset.
2. Define a small parameter grid for a random forest model.
3. Run grid search with cross validation.
4. Report the best combination found and its score.

### 12.3 Production-ready approach

A production-ready approach uses grid search for final fine-tuning after a faster technique like random search has already found a promising region.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is fitting a scaler or feature selector on all the data and then running GridSearchCV on the transformed data. The folds then share information. Another is a wrong parameter name inside a Pipeline. scikit-learn raises an Invalid parameter error that lists the valid names.

### 13.2 Debugging techniques

Load cv_results_ into a DataFrame and sort by rank_test_score. Look at std_test_score too. If the top few combinations differ by less than one standard deviation the winner is not clearly better than the others.

### 13.3 Monitoring

Monitor grid search progress and estimated remaining time especially for larger grids that may take a long time to complete.

### 13.4 Logging

Log every combination tested and its score not just the final best result for future reference and debugging.

### 13.5 Security

There are no special security concerns unique to grid search beyond standard data handling practices.

### 13.6 Cost optimization

Keep grids small and focused or use parallel processing to manage the computational cost of grid search.

---

## 14. Summary

### 14.1 Key takeaways

- Grid search exhaustively tests every combination of specified hyperparameter values.
- It guarantees thoroughness within its defined grid.
- Its cost grows multiplicatively making it impractical for large search spaces.

### 14.2 Important points to remember

- Keep grids small and focused to manage runtime.
- Use grid search for fine-tuning around already-promising values.
- Switch to random search for larger search spaces.

### 14.3 Quick revision

Grid search tries every combination of listed hyperparameter values with cross validation and refits the winner on all data. It is thorough within its grid but its cost multiplies with every added hyperparameter. The next lesson covers random search which samples combinations instead of testing every one.

