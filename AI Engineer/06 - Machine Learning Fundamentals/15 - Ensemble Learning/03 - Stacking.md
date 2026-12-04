# Stacking

*AI Engineer › Machine Learning Fundamentals › Ensemble Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/stacking

The previous lesson covered Boosting which trains models of one type in sequence so that each new model fixes the errors of the last one. This lesson covers Stacking which combines different types of models by training one more model on top of their predictions.

![Base model predictions fed as input to a meta model that makes the final prediction](../images/stacking/1785842178553-503266467.png)

*This is exactly what stacking does: it uses a meta model to learn how to best combine several base models' predictions.*

---

## 1. Introduction

### 1.1 What is it?

Stacking (short for stacked generalisation) trains several different base models on the same data. It then trains one more model called the meta-model. The meta-model takes the predictions of the base models as its input features and learns how to turn them into one final prediction.

Bagging and boosting in the last two lessons combined many copies of one algorithm. Stacking is different because its base models are usually different algorithms such as a logistic regression a random forest and a k-nearest neighbours model.

### 1.2 Why does it exist?

Different algorithms make different kinds of mistakes. A linear model misses curved patterns while a tree based model can overfit small noisy regions. A simple average treats every model as equally good. Stacking lets the meta-model learn from data how much to trust each base model and in which situations.

### 1.3 Why should you learn it?

Stacking appears in almost every winning solution of tabular data competitions and is built into AutoML tools such as AutoGluon and H2O AutoML. It also teaches an important habit: any model that learns from other models' predictions must be trained on predictions made for rows those models never saw.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A hiring committee combining input from an interviewer a technical tester and a background checker then having a manager weigh each of their opinions to make a final decision mirrors exactly how stacking combines diverse model opinions.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team has a logistic regression a Random Forest and an SVM each performing reasonably well but making different kinds of mistakes. Stacking learns how to combine all three intelligently for better overall performance.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without stacking a team would have to guess fixed weights for each model's vote by hand. Stacking replaces that guess with a small model that learns the weights from out-of-fold predictions.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Base models | The diverse set of first layer models being combined (also called level 0 models) |
| Meta-model | The second layer model trained on the base models' predictions (also called the final estimator or level 1 model) |
| Out-of-fold predictions | Predictions for each training row made by a copy of the base model that did not see that row during training |
| stack_method | Which output of each base model is passed on: predict_proba or decision_function or predict |
| passthrough | An option that also gives the original features to the meta-model along with the base predictions |

### 3.2 Fundamental principles

Stacking uses a two-layer structure: a first layer of diverse base models and a second layer meta-model that learns exactly how to combine their outputs.

![Layer one with several different base models each making its own prediction and layer two with a meta-model combining them](../images/stacking/1785749737314-433486513.png)

*This two-layer structure is exactly what allows Stacking to intelligently combine fundamentally different types of models.*

### 3.3 Important components

- Base models that are diverse in how they learn so that their errors are not all the same.
- A meta-model that is usually simple such as logistic regression for classification or ridge regression for regression so that it does not overfit the small set of base predictions.
- K-fold splitting of the training data to produce leakage free out-of-fold predictions for the meta-model.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Split the training data into k folds (scikit-learn uses 5 by default).
> - For each base model train k copies. Each copy trains on k minus 1 folds and predicts the fold it did not see. Joining these gives one out-of-fold prediction for every training row.
> - Train the meta-model using the out-of-fold predictions as its input features and the true labels as its target.
> - Refit every base model on the full training data.
> - For new data the refitted base models predict first and the meta-model combines those predictions into the final answer.

### 4.2 Internal processing

![Logistic regression Random Forest and Support Vector Machine together forming a diverse set of base models](../images/stacking/1785749738825-763603840.png)

*This kind of genuine diversity among base models is exactly what makes Stacking so effective since each model can compensate for the others' weaknesses.*

### 4.3 Data flow

Training data flows through k fold training of each base model to produce out-of-fold predictions. These predictions become a new small table with one column per base model (or one column per class for multi class problems). The meta-model trains on this table. At prediction time new rows pass through the refitted base models and then through the meta-model.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers a meta-model trained carefully using cross-validation. The next lesson covers Blending a simpler faster variation of this same core idea.

![This lesson covering meta-model trained using cross-validation with the next lesson covering a simpler faster variation of the same idea](../images/stacking/1785749740195-649900204.png)

*Stacking is thorough but requires careful cross-validation. The next lesson introduces a faster shortcut with a similar overall goal.*

### 5.2 Component interaction

- Stacking can combine any of the regression and classification algorithms covered in Modules 10 and 11 as its base models.
- It uses k-fold splitting to avoid data leakage. Cross validation gets its own full module later (Module 18). For now you only need the idea that each row is predicted by a model that did not train on it.
- Blending covered next replaces the k-fold step with one held out set which is simpler and faster.

### 5.3 Scalability considerations

With cv set to 5 every base model is trained 6 times: 5 times inside the folds and once more on the full data. So a stack of 3 base models costs about 18 base model fits plus the meta-model. Training time grows with both the number of base models and the number of folds. Prediction is also slower than a single model because every base model must run for each new row. Setting n_jobs to minus 1 trains the base models in parallel.

### 5.4 Where it fits in production

Production systems use Stacking when a small accuracy gain is worth a lot of money such as in credit risk scoring or demand forecasting. Each base model must be versioned and monitored and the whole stack must be retrained together because the meta-model depends on the exact behaviour of the base models.

---

## 6. Examples

### 6.1 Beginner example

Stack a scaled logistic regression and a shallow decision tree on scikit-learn's built in breast cancer dataset with a logistic regression meta-model. The transform method shows the small table that the meta-model actually sees.

```python
from sklearn.datasets import load_breast_cancer
from sklearn.model_selection import train_test_split
from sklearn.ensemble import StackingClassifier
from sklearn.linear_model import LogisticRegression
from sklearn.tree import DecisionTreeClassifier
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

X, y = load_breast_cancer(return_X_y=True)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.25, random_state=42, stratify=y)

stack = StackingClassifier(
    estimators=[
        ("lr", make_pipeline(StandardScaler(), LogisticRegression(max_iter=1000))),
        ("tree", DecisionTreeClassifier(max_depth=4, random_state=42)),
    ],
    final_estimator=LogisticRegression(),
    cv=5,
)
stack.fit(X_train, y_train)
print("Stack test accuracy:", round(stack.score(X_test, y_test), 3))
print("Meta-model input shape:", stack.transform(X_test).shape)

# Output:
# Stack test accuracy: 0.979
# Meta-model input shape: (143, 2)
```

### 6.2 Intermediate example

Compare the stack against each base model using the same 5 fold split. This is the honest test of whether stacking helps.

```python
from sklearn.datasets import load_breast_cancer
from sklearn.model_selection import cross_val_score, StratifiedKFold
from sklearn.ensemble import StackingClassifier, RandomForestClassifier
from sklearn.linear_model import LogisticRegression
from sklearn.svm import SVC
from sklearn.neighbors import KNeighborsClassifier
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

X, y = load_breast_cancer(return_X_y=True)

base_models = [
    ("rf", RandomForestClassifier(n_estimators=200, random_state=42)),
    ("svm", make_pipeline(StandardScaler(), SVC(random_state=42))),
    ("knn", make_pipeline(StandardScaler(), KNeighborsClassifier(n_neighbors=7))),
]
stack = StackingClassifier(estimators=base_models, final_estimator=LogisticRegression(), cv=5)

folds = StratifiedKFold(n_splits=5, shuffle=True, random_state=42)
for name, model in base_models + [("stack", stack)]:
    scores = cross_val_score(model, X, y, cv=folds)
    print(f"{name:6s} mean accuracy: {scores.mean():.3f}")

# Output:
# rf     mean accuracy: 0.954
# svm    mean accuracy: 0.977
# knn    mean accuracy: 0.965
# stack  mean accuracy: 0.970
```

Here the stack beats the random forest and the k-nearest neighbours model but not the tuned SVM. Stacking does not always win. On small or easy datasets one strong model can already capture most of the signal. Always measure before keeping the extra complexity.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The Netflix Prize (2006 to 2009) was won by a team that combined the predictions of more than 100 different recommendation models with a learned combiner. Many winning Kaggle solutions for tabular data also stack gradient boosting models neural networks and linear models.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example applying Stacking using scikit-learn.

```python
from sklearn.datasets import load_breast_cancer
from sklearn.model_selection import train_test_split
from sklearn.ensemble import StackingClassifier, RandomForestClassifier
from sklearn.linear_model import LogisticRegression
from sklearn.svm import SVC
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.metrics import accuracy_score

X, y = load_breast_cancer(return_X_y=True)
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.25, random_state=42, stratify=y
)

base_models = [
    ("rf", RandomForestClassifier(n_estimators=200, random_state=42)),
    ("svm", make_pipeline(StandardScaler(), SVC(random_state=42))),
]

model = StackingClassifier(
    estimators=base_models,
    final_estimator=LogisticRegression(),
    cv=5,
)
model.fit(X_train, y_train)

preds = model.predict(X_test)
print("Test accuracy:", round(accuracy_score(y_test, preds), 3))
print("Meta-model weights:", model.final_estimator_.coef_.round(2))

# Output:
# Test accuracy: 0.986
# Meta-model weights: [[1.37 2.94]]
```

### 7.2 Code explanation

- load_breast_cancer gives a real binary classification dataset that ships with scikit-learn and train_test_split keeps a test set that the stack never sees.
- The SVM sits inside a pipeline with StandardScaler because SVMs are sensitive to feature scale.
- estimators defines the diverse set of base models to combine.
- final_estimator is the meta-model here a simple logistic regression learning how to combine the base predictions.
- cv set to 5 makes StackingClassifier build out-of-fold predictions with 5 folds before training the meta-model.
- With the default stack_method of auto the random forest passes predict_proba and the SVM passes decision_function so SVC does not need probability set to True. That flag is deprecated from scikit-learn 1.9.
- final_estimator_.coef_ shows how much weight the meta-model learned for each base model.

### 7.3 Best coding practices

- Choose base models that learn in different ways since similar models offer little combined benefit.
- Keep the meta-model simple so it does not overfit the few base prediction columns.
- Let StackingClassifier handle the cross-validation internally to avoid data leakage automatically.
- Evaluate the whole stack on data it never saw and not on the training data.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing StackingClassifier and StackingRegressor with built in k-fold out-of-fold predictions.
- XGBoost LightGBM and CatBoost models which plug into scikit-learn stacks as base models.
- AutoGluon and H2O AutoML which build multi layer stacks automatically.

### 8.2 Frameworks

scikit-learn Pipelines can bundle preprocessing and stacking together keeping the whole process consistent.

### 8.3 Tools

The cv argument of StackingClassifier accepts a number of folds or any splitter object such as StratifiedKFold. Module 18 covers these splitters in detail.

### 8.4 When to use each

Use Stacking when maximum accuracy justifies combining diverse models and you have enough data for k-fold training. The next lesson covers Blending a simpler faster variation.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Can combine the complementary strengths of different algorithms.
- Often matches or beats the best single base model.
- The meta-model learns the combination weights from data instead of guesses.

### 9.2 Drawbacks

- Training costs grow with the number of base models times the number of folds.
- Prediction is slower since every base model runs for each request.
- More complex to build tune and explain than a single algorithm.

### 9.3 Trade-offs

Stacking often squeezes out extra accuracy. But it trades away simplicity interpretability and computational efficiency.

### 9.4 Common mistakes

- Choosing base models that are too similar to each other limiting the combined benefit.
- Manually generating meta-model training data without proper cross-validation risking data leakage.
- Using a complex meta-model such as a deep tree that overfits the base predictions.
- Judging the stack by its training accuracy instead of a held out test set.

---

## 10. Best Practices

### 10.1 Industry standards

Choose diverse base models since combining similar models offers little real benefit. Use a simple linear meta-model unless you have a clear reason not to.

### 10.2 Optimization techniques

Rely on a library's built-in cross-validation for stacking rather than implementing it manually.

### 10.3 Performance recommendations

Reserve Stacking for situations where the added complexity and cost are clearly justified by the accuracy gain.

---

## 11. Real Company Usage

### 11.1 Netflix Prize

The winning team of the Netflix Prize combined over 100 separate rating models with a learned combiner. Netflix later said publicly that it did not deploy the full ensemble because the engineering cost was too high for the extra accuracy. This is the classic lesson on the trade off of large stacks.

### 11.2 Kaggle competitions

Public write ups of many winning Kaggle solutions for tabular data describe stacks of gradient boosting models neural networks and linear models combined by a simple meta-model.

### 11.3 AutoGluon

AutoGluon is an open source AutoML library released by Amazon. Its tabular predictor builds multi layer stack ensembles automatically and its paper credits much of its accuracy to this stacking.

### 11.4 H2O AutoML

H2O AutoML trains many models and then builds Stacked Ensembles from them. Its documentation explains the out-of-fold training of the metalearner.

### 11.5 Credit and risk scoring

Lenders and insurers often test stacks of logistic regression and gradient boosting models for risk scoring. Many keep a simpler model in production when regulators require clear explanations of each decision.

### 11.6 Production architecture

Production systems reserve Stacking for high-value use cases where maximum accuracy justifies its added computational and maintenance complexity.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a stacked ensemble on a real dataset and compare it against its individual base models.

### 12.2 Step-by-step implementation

1. Load a labeled classification dataset.
2. Choose several diverse base models.
3. Build a StackingClassifier combining them with a meta-model.
4. Compare its performance against each individual base model.

### 12.3 Production-ready approach

A production-ready approach validates on held out data that the stack beats the best single model by enough to justify its cost. It saves the whole fitted StackingClassifier as one object so the base models and meta-model are always deployed together.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is manually generating meta-model training data without proper cross-validation silently introducing data leakage.

### 13.2 Debugging techniques

If a stacked ensemble performs suspiciously well check that the meta-model training data was generated safely using cross-validation.

### 13.3 Monitoring

Monitor each base model's individual performance over time since a degrading base model can hurt the overall stacked result.

### 13.4 Logging

Log the base models meta-model and their individual contributions for easier debugging later.

### 13.5 Security

Stacking has no special security risks of its own. Treat the saved stack like any model file and load it only from a trusted source since pickle files can run code when loaded.

### 13.6 Cost optimization

Reserve stacking for high-value use cases since training and maintaining multiple models adds meaningful ongoing cost.

---

## 14. Summary

### 14.1 Key takeaways

- Stacking combines diverse base models using a meta-model that learns how to weigh them.
- It relies on cross-validation to safely generate meta-model training data.
- It often outperforms any single base model at the cost of added complexity.

### 14.2 Important points to remember

- Choose diverse base models.
- Rely on built-in cross-validation to avoid leakage.
- Reserve stacking for situations where the accuracy gain justifies the cost.

### 14.3 Quick revision

Stacking combines diverse base models using a meta-model that learns how to best weigh their predictions together. The next lesson covers Blending a simpler faster variation of this same idea.

