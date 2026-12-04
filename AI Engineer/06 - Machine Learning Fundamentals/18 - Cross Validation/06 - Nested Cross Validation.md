# Nested Cross Validation

*AI Engineer › Machine Learning Fundamentals › Cross Validation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/nested-cross-validation

The previous lesson covered time series split that respects chronological order. This final lesson of the module covers nested cross validation that solves a different problem: safely tuning hyperparameters without leaking data into the final evaluation.

![An outer loop evaluating the model while an inner loop tunes hyperparameters giving an honest performance estimate](../images/nested-cross-validation/1785842345029-856753738.png)

*This is exactly what nested cross validation does: it separates hyperparameter tuning from final evaluation avoiding an overly optimistic score.*

---

## 1. Introduction

### 1.1 What is it?

Nested cross validation uses two layers of cross validation. An inner loop tunes hyperparameters and an outer loop measures how well the whole tuning process works on data it never saw.

A hyperparameter is a setting you choose before training such as the C value of an SVM or the depth of a tree. Tuning means trying several values and keeping the one with the best validation score. The next module covers tuning methods in depth. Here you only need the idea that tuning is itself a form of learning from data.

### 1.2 Why does it exist?

When you try many hyperparameter values and keep the best one the best score is partly luck. Some value happened to suit those particular folds. If you report that same best score as your final result it is biased upward. Nested cross validation exists to report a score from folds that played no part in choosing the hyperparameters.

### 1.3 Why should you learn it?

Nested cross validation is the standard way to get an honest number when you both tune and evaluate on a small or medium dataset. It also teaches an important idea. Any decision made by looking at data whether picking features hyperparameters or models must be repeated inside each training fold.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A student who repeatedly peeks at the answer key while studying then takes a test using questions from that same answer key will score higher than their true understanding deserves. Tuning and testing on the same data has this same inflating effect.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team reporting a model's expected production performance wants a number that has not secretly benefited from repeated tuning on the same test data. Nested cross validation gives them exactly this honest number.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without nested cross validation a heavily tuned model's reported score could look better than it will actually perform once deployed on truly new data.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Inner loop | The cross validation used specifically for tuning hyperparameters |
| Outer loop | The cross validation used for the final honest performance estimate |
| Data leakage | Information from the test set improperly influencing model selection or tuning |

### 3.2 Fundamental principles

Nested cross validation keeps the data used to choose hyperparameters separate from the data used to score the result. Each outer fold runs its own full tuning process on its training part only. The outer test part is touched once at the very end.

The outer score estimates how good the whole recipe is. The recipe is tune with this grid and this inner cross validation then train. It is not the score of one particular model. After nested cross validation you run the same tuning once on all the data to get the final model.

![An outer loop splitting data for final honest evaluation and an inner loop splitting training data just for tuning together forming nested cross validation](../images/nested-cross-validation/1785752107705-944791272.png)

*This two-loop separation is the entire principle behind nested cross validation.*

### 3.3 Important components

- The outer loop responsible for the final trustworthy performance estimate.
- The inner loop responsible only for tuning hyperparameters within each outer training set.
- The strict separation between the two preventing any leakage between tuning and final evaluation.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Split the data using an outer cross validation loop.
> - Within each outer training set run an inner cross validation loop to tune hyperparameters.
> - Train the final model for that outer fold using the best hyperparameters found.
> - Evaluate on the outer test fold that was never touched during tuning.

### 4.2 Internal processing

Internally nested cross validation runs an entire inner search inside every outer fold. With 4 outer folds 3 inner folds and 3 values of C the search trains 4 x 3 x 3 = 36 models. GridSearchCV also refits the best setting once per outer fold which adds 4 more. That is 40 fits compared with 4 for plain cross validation.

Different outer folds may pick different best hyperparameters. That is expected. If they disagree a lot the tuning is unstable and the reported score should be read with care.

### 4.3 Data flow

The outer loop's training data flows into an inner loop for tuning. The best hyperparameters found then train a final model that is evaluated only on the outer loop's untouched test data.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

If hyperparameters are tuned using the same test set that is later used to report the final score the test set indirectly influences the final model. This makes the reported score overly optimistic exactly what nested cross validation is designed to prevent.

![Tuning hyperparameters using the same test set the test set indirectly influencing the final model and the reported score becoming overly optimistic](../images/nested-cross-validation/1785752106168-83080466.png)

*This leakage problem is precisely what nested cross validation's two-loop structure protects against.*

### 5.2 Component interaction

- Nested cross validation builds on k-fold and stratified k-fold covered earlier in this module and uses them twice.
- It directly enables safe use of grid search random search and Optuna which are covered in the next module.
- It closes the Cross Validation module. Every later lesson that reports a tuned score should be read with this separation in mind.

### 5.3 Scalability considerations

The number of fits is outer folds x inner folds x candidate settings plus one refit per outer fold. A grid of 50 settings with 5 outer and 5 inner folds needs 1,255 fits. Use n_jobs=-1 to spread fits over CPU cores and keep grids small.

### 5.4 Where it fits in production

Nested cross validation is commonly used when a team needs to both tune a model and report an honest defensible performance estimate at the same time.

---

## 6. Examples

### 6.1 Beginner example

The complete example in section 7 is the beginner version. It runs a tiny grid on 12 rows and prints the best C chosen in each outer fold. Read it first and note that each outer fold tunes on its own training rows only.

GridSearchCV is the scikit-learn tool that tries every value in param_grid with its own internal cross validation and then refits the best one. Passing a GridSearchCV object to cross_validate is what creates the nesting.

### 6.2 Intermediate example

This example repeats the comparison from the scikit-learn documentation on a noisy dataset. The non-nested score is the best_score_ found while tuning. The nested score comes from outer folds that never took part in tuning. Both are averaged over 10 random seeds.

```python
import numpy as np
from sklearn.datasets import make_classification
from sklearn.model_selection import GridSearchCV, StratifiedKFold, cross_val_score
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.svm import SVC

X, y = make_classification(n_samples=120, n_features=20, n_informative=3, flip_y=0.2, random_state=0)

pipe = make_pipeline(StandardScaler(), SVC())
param_grid = {"svc__C": [0.01, 0.1, 1, 10, 100], "svc__gamma": [0.001, 0.01, 0.1, 1]}

non_nested, nested = [], []
for seed in range(10):
    inner_cv = StratifiedKFold(n_splits=4, shuffle=True, random_state=seed)
    outer_cv = StratifiedKFold(n_splits=4, shuffle=True, random_state=seed + 100)
    search = GridSearchCV(pipe, param_grid, cv=inner_cv)
    search.fit(X, y)
    non_nested.append(search.best_score_)
    nested.append(cross_val_score(search, X, y, cv=outer_cv).mean())

print("Non-nested average score:", round(np.mean(non_nested), 3))
print("Nested average score:    ", round(np.mean(nested), 3))
print("Optimism removed:        ", round(np.mean(non_nested) - np.mean(nested), 3))
```

```text
Non-nested average score: 0.591
Nested average score:     0.549
Optimism removed:         0.042
```

The non-nested number is about 4 points higher. Nothing about the model changed. The gap is pure selection bias from picking the best of 20 settings on the same folds used to report the score. The gap grows with larger grids and smaller noisier datasets.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Research teams publishing model performance results commonly use nested cross validation specifically to avoid the criticism that their reported numbers were inflated by tuning on the test set.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of nested cross validation using scikit-learn. It uses stratified folds in both loops and finishes by fitting the final model on all rows.

```python
import pandas as pd
from sklearn.model_selection import GridSearchCV, StratifiedKFold, cross_validate
from sklearn.svm import SVC

data = pd.DataFrame({
    "tumor_size": [1.2, 1.5, 0.9, 4.5, 1.1, 1.4, 4.8, 1.0, 4.6, 1.3, 1.6, 4.7],
    "is_malignant": [0,   0,   0,   1,   0,   0,   1,   0,   1,   0,   0,   1]
})

X = data[["tumor_size"]]
y = data["is_malignant"]

param_grid = {"C": [0.1, 1, 10]}

inner_cv = StratifiedKFold(n_splits=3, shuffle=True, random_state=1)
outer_cv = StratifiedKFold(n_splits=4, shuffle=True, random_state=2)

search = GridSearchCV(SVC(), param_grid, cv=inner_cv)
result = cross_validate(search, X, y, cv=outer_cv, return_estimator=True)

for fold, (est, score) in enumerate(zip(result["estimator"], result["test_score"]), start=1):
    print(f"Outer fold {fold}: best C = {est.best_params_['C']} test accuracy = {score}")
print("Nested CV average:", result["test_score"].mean())

final_model = search.fit(X, y)
print("C chosen for the final model:", final_model.best_params_["C"])
```

```text
Outer fold 1: best C = 1 test accuracy = 1.0
Outer fold 2: best C = 1 test accuracy = 1.0
Outer fold 3: best C = 1 test accuracy = 1.0
Outer fold 4: best C = 1 test accuracy = 1.0
Nested CV average: 1.0
C chosen for the final model: 1
```

### 7.2 Code explanation

- GridSearchCV with inner_cv is the inner loop. It tries C = 0.1 1 and 10 using 3 stratified folds of the outer training rows.
- cross_validate with outer_cv is the outer loop. return_estimator=True keeps each fitted search so you can see which C each outer fold chose.
- Both loops use StratifiedKFold. The original version used plain KFold and some inner training folds then had only benign rows. SVC failed on those fits with the error that the number of classes has to be greater than one and one outer fold scored 0.
- The final search.fit(X, y) reruns the same tuning on all 12 rows. That model is what you would deploy and the nested average is the score you would report for it.
- Scores of 1.0 are due to the toy data being perfectly separable by tumour size.

### 7.3 Best coding practices

- Never reuse the outer test fold for anything related to tuning feature selection or preprocessing choices.
- Put scaling and other preprocessing in a Pipeline inside the search so they are refitted in every inner fold.
- Use different random seeds for the inner and outer splitters so their folds do not line up.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing GridSearchCV RandomizedSearchCV cross_val_score and cross_validate which combine naturally into a nested structure.
- Optuna covered in the next module which can run inside each outer fold in the same way.
- mlr3 in R which supports nested resampling directly through its AutoTuner.

### 8.2 Frameworks

Any search object in scikit-learn behaves like a normal estimator. That is why you can pass it to cross_val_score or cross_validate and get nesting with no special support.

### 8.3 Tools

The scikit-learn documentation includes an example called Nested versus non-nested cross-validation on the iris data. It shows the non-nested score is consistently higher across 30 trials.

### 8.4 When to use each

Use nested cross validation whenever you need to both tune hyperparameters and report a trustworthy final score. Use plain cross validation when hyperparameters are already fixed.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Prevents data leakage between hyperparameter tuning and final evaluation.
- Produces a genuinely honest defensible performance estimate.

### 9.2 Drawbacks

- Significantly more computationally expensive than plain cross validation.
- More complex to set up and explain than a single-loop approach.

### 9.3 Trade-offs

Nested cross validation gives an honest estimate of a tuned model. It costs roughly inner folds x grid size times more fits than plain cross validation. With large datasets a simple train validation test split gives a similarly honest number far more cheaply.

### 9.4 Common mistakes

- Tuning hyperparameters on the same data used for the final reported score without realizing the leakage this causes.
- Underestimating how much longer nested cross validation takes to run compared to a single-loop approach.

---

## 10. Best Practices

### 10.1 Industry standards

Use nested cross validation whenever a defensible leakage-free performance estimate is required alongside hyperparameter tuning.

### 10.2 Optimization techniques

If compute is tight use 3 inner folds with 5 outer folds or swap the inner grid search for a randomized search with a fixed number of trials. Run fits in parallel with n_jobs.

### 10.3 Performance recommendations

Reserve nested cross validation for final model reporting using simpler validation during earlier exploratory stages of development.

---

## 11. Real Company Usage

### 11.1 Cawley and Talbot 2010

The paper On Over-fitting in Model Selection and Subsequent Selection Bias in Performance Evaluation by Gavin Cawley and Nicola Talbot in JMLR 2010 showed that tuning bias can be as large as the differences between learning algorithms. It is one of the most widely cited arguments for nested cross validation.

### 11.2 Varma and Simon 2006

Sudhir Varma and Richard Simon showed in BMC Bioinformatics in 2006 that tuning and scoring on the same folds gives optimistic error estimates on small gene expression datasets. They recommended nested cross validation for such studies.

### 11.3 scikit-learn documentation

scikit-learn ships the nested versus non-nested example which uses an SVC on the iris data. It is the reference pattern most practitioners copy: a GridSearchCV object passed to cross_val_score.

### 11.4 Medical and genomics studies

Studies with a few hundred patients and many features commonly report nested cross validation because there is too little data for a separate untouched test set.

### 11.5 mlr3 nested resampling

The mlr3 framework in R calls this nested resampling. Its AutoTuner wraps a learner with an inner tuning loop and the resample function runs the outer loop.

### 11.6 Large datasets

Teams with millions of rows usually skip nested cross validation. They tune on a validation split and report once on a separate test split. The idea is the same since the reported data never influenced tuning.

### 11.7 Production architecture

Research and model comparison pipelines commonly use nested cross validation before publishing or reporting final performance claims.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare a naively tuned model's reported score against its honest nested cross validation score to see the effect of data leakage.

### 12.2 Step-by-step implementation

1. Load a classification dataset.
2. Tune hyperparameters and report a score using the same test set the naive approach.
3. Repeat using proper nested cross validation.
4. Compare the two scores and discuss the difference.

### 12.3 Production-ready approach

A production-ready approach uses nested cross validation for final model reporting especially before making any external performance claims.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is scaling or selecting features on the full dataset before the outer split. The outer test rows then influence preprocessing. Another is reporting search.best_score_ as the final result. That number comes from the same folds used to choose the settings.

### 13.2 Debugging techniques

If you see FitFailedWarning inside the inner loop check whether some inner training folds contain only one class. Use stratified splitters or fewer folds. If outer folds pick very different settings the grid may be too fine for the amount of data.

### 13.3 Monitoring

Track the gap between nested cross validation estimates and actual production performance to catch any remaining leakage over time.

### 13.4 Logging

Log both inner and outer loop results separately making the entire tuning and evaluation process fully auditable.

### 13.5 Security

There are no special security concerns unique to nested cross validation beyond standard data handling practices.

### 13.6 Cost optimization

Reduce the number of outer or inner folds or the size of the hyperparameter search space to manage the added computational cost.

---

## 14. Summary

### 14.1 Key takeaways

- Nested cross validation uses separate inner and outer loops for tuning and final evaluation.
- It prevents data leakage between hyperparameter tuning and the final reported score.
- It is significantly more computationally expensive than plain cross validation.

### 14.2 Important points to remember

- Never tune hyperparameters on the same data used for the final score.
- Use nested cross validation for defensible publishable performance claims.
- Budget for significantly more compute than a single-loop approach.

### 14.3 Quick revision

Nested cross validation tunes hyperparameters in an inner loop and scores the whole tuning recipe in an outer loop. It removes the optimistic bias of reporting the best tuning score. After it you refit the search on all data for the final model. The next module covers hyperparameter tuning itself starting with grid search.

