# Validation Curve

*AI Engineer › Data Cleaning & Data Visualization › ML & AI Visualization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/validation-curve

The previous lesson covered the learning curve tracking accuracy against training data size. This lesson covers the validation curve that tracks accuracy against a chosen hyperparameter instead revealing the best setting and exactly where overfitting begins.

![One hyperparameter like tree depth or regularization strength validation curve plotting accuracy across a range of its values resulting in best setting and overfitting risk visible directly](../images/validation-curve/1785930726256-190487925.png)

*This is exactly what a validation curve does: showing how a single hyperparameter choice affects a model's accuracy across its full range.*

---

## 1. Introduction

### 1.1 What is it?

A validation curve keeps the dataset fixed and changes one hyperparameter across a range of values. For each value it trains the model with cross validation and records the training score and the validation score. Plotting both lines against the hyperparameter shows the best setting and where underfitting and overfitting begin.

### 1.2 Why does it exist?

Trying three values by hand gives an incomplete picture. You might pick a value on a slope when the peak is just next to it. Plotting the score across a full range shows the whole trade-off and the value where the validation score peaks.

### 1.3 Why should you learn it?

This builds directly on the learning curve covered in the previous lesson applying that same training-and-validation-accuracy idea to a hyperparameter instead of data size.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Adjusting the seasoning in a recipe one small step at a time tasting after each change finds the best balance more reliably than a single guess. A validation curve gives hyperparameter tuning that same careful step-by-step comparison.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team tuning a model's tree depth by trying three values manually picked one that looked reasonable without realizing accuracy peaked at a different value entirely. A validation curve across a full range of depths revealed the true best value and exactly where accuracy started dropping from overfitting.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The learning curve covered in the previous lesson tracks accuracy against training data size. A validation curve instead tracks accuracy against a chosen hyperparameter value useful specifically for tuning that one setting with real evidence.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Hyperparameter | A setting chosen before training such as tree depth or regularisation strength C |
| Model complexity | How flexible the model is. Deeper trees and larger C values mean more complexity |
| Sweet spot | The hyperparameter value giving the highest validation score |
| Underfitting region | Values where both scores are low because the model is too simple |
| Overfitting region | Values where the training score keeps rising but the validation score stays flat or falls |

### 3.2 Fundamental principles

A learning curve plots the score against training data size. A validation curve plots the score against one hyperparameter. The usual shape has three parts. On the simple side both lines are low which is underfitting. In the middle the validation line reaches its peak. On the complex side the training line keeps rising towards 100% while the validation line flattens or drops which is overfitting.

Many hyperparameters such as C in logistic regression or alpha in ridge regression or the learning rate work on a multiplying scale. Test them on a log scale such as 0.001 and 0.01 and 0.1 and 1 and plot the x axis on a log scale too. Otherwise all the interesting behaviour gets squeezed into one corner of the chart.

![Learning curve covered earlier showing accuracy against training data size compared with validation curve showing accuracy against a chosen hyperparameter value](../images/validation-curve/1785930728999-769686089.png)

*This comparison shows exactly what a validation curve is for: tuning one specific setting not deciding on data size.*

### 3.3 Important components

- The hyperparameter range: the set of values being tested such as tree depth from 1 to 12 or C from 0.0001 to 100.
- The training and validation score lines both plotted against that same axis.
- The sweet spot: the value where the validation score peaks.
- A band of one standard deviation across folds which shows whether two nearby values are really different.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pick one hyperparameter and a range of values to test.
> - For each value train and score the model on every cross validation fold.
> - Average the training and validation scores for each value.
> - Plot both lines against the hyperparameter value.
> - Read off the best value and the underfitting and overfitting regions.

### 4.2 Internal processing

validation_curve clones the model for every pair of hyperparameter value and fold. It sets the parameter with set_params and fits and scores each copy. With 7 values and 5 folds that is 35 fits. When the model is a pipeline the parameter name has the step name in front with two underscores such as logisticregression__C.

![Picking one hyperparameter and a range of values to test training the model once for each value in the range recording training and validation accuracy at each value plotting both accuracy lines against the hyperparameter value best value and overfitting point identified from the chart](../images/validation-curve/1785930731484-852008365.png)

*This flow is exactly the practical process behind building and reading a validation curve.*

### 4.3 Data flow

Plotting a validation curve instead of trying a few values by hand shows the full trade-off and the point where overfitting begins. It also gives evidence for the tuning choice. Data flows from the dataset into cross validation folds and into one fitted model per value and fold. The scores come back as two arrays of shape values by folds which become the two lines.

![Why plot a validation curve instead of manually trying a few values including showing the full trade-off across a whole range of values revealing the exact point where overfitting begins and supporting a confident evidence-based tuning choice](../images/validation-curve/1785930734674-261274024.png)

*Recognizing these benefits together is exactly what a developer needs to see why a validation curve beats guessing at a handful of hyperparameter values.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Model development needing the best value for one hyperparameter retrains the model across a range of values recording accuracy each time. Training and validation accuracy plot together against the hyperparameter letting the best value be chosen from the point of peak validation accuracy.

![Model development needing the best value for one hyperparameter model retrained across a range of values accuracy recorded each time training and validation accuracy plotted together against the hyperparameter best value chosen from the point of peak validation accuracy](../images/validation-curve/1785930736317-452307334.png)

*This end-to-end view is exactly how a validation curve fits into a real hyperparameter tuning decision.*

### 5.2 Component interaction

- The learning curve in the previous lesson varied data size. This lesson varies one hyperparameter with data size fixed.
- Feature importance in the next lesson moves from tuning a model to asking which inputs the tuned model relies on.
- In a full pipeline a validation curve is often the first look before an automated search such as GridSearchCV or Optuna tunes several settings together.

### 5.3 Scalability considerations

The cost is values times folds model fits. A fine grid on an expensive model can take hours. Start with a coarse log scale grid and then zoom in around the peak. Use n_jobs to fit in parallel on all CPU cores.

### 5.4 Where it fits in production

Machine learning teams use validation curves during model development to choose key hyperparameters with clear visual evidence before finalizing a model for deployment.

---

## 6. Examples

### 6.1 Beginner example

Start with a decision tree's max_depth on the breast cancer dataset that ships with scikit-learn. Printing the numbers first makes the chart easy to read later.

```python
from sklearn.datasets import load_breast_cancer
from sklearn.model_selection import validation_curve
from sklearn.tree import DecisionTreeClassifier

X, y = load_breast_cancer(return_X_y=True)
depths = [1, 2, 3, 4, 6, 8, 12]
train, val = validation_curve(DecisionTreeClassifier(random_state=0), X, y, param_name="max_depth", param_range=depths, cv=5)

for depth, t, v in zip(depths, train.mean(axis=1), val.mean(axis=1)):
    print(f"max_depth {depth:2d}  train {t:.3f}  validation {v:.3f}")
```

Output:

```text
max_depth  1  train 0.924  validation 0.900
max_depth  2  train 0.952  validation 0.928
max_depth  3  train 0.974  validation 0.917
max_depth  4  train 0.985  validation 0.916
max_depth  6  train 0.996  validation 0.914
max_depth  8  train 1.000  validation 0.916
max_depth 12  train 1.000  validation 0.917
```

The training score climbs to a perfect 1.000 as the tree gets deeper. Validation accuracy peaks at depth 2 and then stays a little lower. The deep trees have memorised the training data without getting better at new patients.

### 6.2 Intermediate example

The value you pick from a validation curve was chosen using the same folds that scored it. So that score is slightly optimistic. The honest check is to hold back a test set first and use it only once at the very end.

```python
import numpy as np
from sklearn.datasets import load_breast_cancer
from sklearn.model_selection import train_test_split, validation_curve
from sklearn.tree import DecisionTreeClassifier

X, y = load_breast_cancer(return_X_y=True)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.25, stratify=y, random_state=0)

depths = np.arange(1, 11)
_, val = validation_curve(DecisionTreeClassifier(random_state=0), X_train, y_train, param_name="max_depth", param_range=depths, cv=5)
best_depth = int(depths[np.argmax(val.mean(axis=1))])

final = DecisionTreeClassifier(max_depth=best_depth, random_state=0).fit(X_train, y_train)
print(f"Chosen max_depth: {best_depth}")
print(f"Cross validation accuracy at that depth: {val.mean(axis=1).max():.3f}")
print(f"Accuracy on the untouched test set: {final.score(X_test, y_test):.3f}")
```

Output:

```text
Chosen max_depth: 5
Cross validation accuracy at that depth: 0.930
Accuracy on the untouched test set: 0.902
```

The test score is about 3 points lower than the cross validation score at the chosen depth. That drop is normal and it is the number you should report. Also note that the best depth here is 5 and not 2 as in the beginner example. With a smaller training set and noisy differences of one or two points the peak can move. Do not over read tiny differences.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A machine learning engineer tunes a fraud detection model's regularization strength using a validation curve choosing the exact value at the peak of validation accuracy instead of guessing and avoiding an overfit model that would have missed new fraud patterns.

---

## 7. Code Implementation

### 7.1 Complete implementation

The learning curve lesson ended by suggesting that the digits model needed better regularisation. Here is the complete example that tunes C for logistic regression on the digits dataset on a log scale and marks the best value.

```python
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from sklearn.datasets import load_digits
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import validation_curve
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler


def plot_validation_curve(model, X, y, param_name, param_range):
    train_scores, val_scores = validation_curve(
        model, X, y, param_name=param_name, param_range=param_range, cv=5, scoring="accuracy", n_jobs=-1,
    )
    train_mean, val_mean = train_scores.mean(axis=1), val_scores.mean(axis=1)
    val_std = val_scores.std(axis=1)

    for value, t, v in zip(param_range, train_mean, val_mean):
        print(f"C={value:<8g} train {t:.3f}  validation {v:.3f}")
    best = param_range[np.argmax(val_mean)]
    print(f"Best C by validation accuracy: {best:g}")

    fig, ax = plt.subplots()
    ax.semilogx(param_range, train_mean, color="#2563EB", marker="o", label="Training")
    ax.semilogx(param_range, val_mean, color="#DC2626", marker="o", label="Validation")
    ax.fill_between(param_range, val_mean - val_std, val_mean + val_std, color="#FECACA")
    ax.axvline(best, color="#6B7280", linestyle="--")
    ax.set_xlabel("C (inverse regularisation strength, log scale)")
    ax.set_ylabel("Accuracy")
    ax.legend(loc="lower right")
    return fig


if __name__ == "__main__":
    X, y = load_digits(return_X_y=True)
    model = make_pipeline(StandardScaler(), LogisticRegression(max_iter=5000))
    c_values = np.logspace(-4, 2, 7)
    fig = plot_validation_curve(model, X, y, "logisticregression__C", c_values)
    fig.savefig("validation_curve.png", dpi=150)
```

Output:

```text
C=0.0001   train 0.854  validation 0.811
C=0.001    train 0.919  validation 0.880
C=0.01     train 0.961  validation 0.915
C=0.1      train 0.990  validation 0.925
C=1        train 0.999  validation 0.920
C=10       train 1.000  validation 0.915
C=100      train 1.000  validation 0.915
Best C by validation accuracy: 0.1
```

### 7.2 Code explanation

- C is the inverse of regularisation strength. A small C means strong regularisation and a simple model. A large C means weak regularisation and a flexible model.
- np.logspace(-4, 2, 7) gives seven values from 0.0001 to 100 spaced evenly on a log scale and semilogx draws a log x axis.
- The parameter name logisticregression__C reaches inside the pipeline to the LogisticRegression step.
- Small C values underfit and both scores are low. Large C values overfit and training accuracy hits 1.000 while validation drops slightly from its peak.
- Validation accuracy peaks at C equal to 0.1 which is ten times stronger regularisation than the default of 1.

### 7.3 Best coding practices

- Choose a range wide enough to see both the underfitting and the overfitting region.
- Use a log scale for multiplicative hyperparameters such as C and alpha and the learning rate.
- Pick the final value from the peak of the validation line and never from the training line.
- Keep a separate test set for the final score because the chosen value is tuned on the validation folds.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn which provides validation_curve and the ValidationCurveDisplay helper that draws the chart directly.
- Optuna and scikit-learn GridSearchCV and RandomizedSearchCV for tuning several hyperparameters together once a validation curve has shown a sensible range.

### 8.2 Frameworks

Machine learning experiment tracking tools commonly log validation curves as part of a documented hyperparameter tuning process.

### 8.3 Tools

Data science teams commonly use a validation curve to justify a chosen hyperparameter value with clear evidence rather than guesswork.

### 8.4 When to use each

Use a validation curve to tune one specific hyperparameter and a learning curve when the question is whether more training data would help instead.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A validation curve shows the full trade-off across a whole range of hyperparameter values not just a few guesses.
- It reveals the exact point where overfitting begins supporting a confident tuning choice.

### 9.2 Drawbacks

- It tunes one hyperparameter at a time and misses interactions between settings such as depth and number of trees.
- Retraining across a fine grid can be slow for an expensive model.
- The peak score is slightly optimistic because it was chosen on the same folds.

### 9.3 Trade-offs

A validation curve trades the speed of a quick manual guess for a clear evidence-based understanding of one hyperparameter's effect.

### 9.4 Common mistakes

- Choosing a hyperparameter value based on peak training accuracy instead of peak validation accuracy.
- Testing too narrow a range missing where overfitting or underfitting would have appeared clearly.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice always chooses a hyperparameter value from peak validation accuracy never from training accuracy alone.

### 10.2 Optimization techniques

Test a wide enough hyperparameter range to see both underfitting and overfitting regions before narrowing in on the best value.

### 10.3 Performance recommendations

Use cross-validation within the validation curve computation to get a stable reliable estimate at each hyperparameter value.

---

## 11. Real Company Usage

### 11.1 scikit-learn documentation

The scikit-learn user guide teaches validation curves with the classic shape of an underfitting region and a sweet spot and an overfitting region using an SVM's gamma parameter.

### 11.2 Credit risk modelling

Teams building scorecards keep models simple for explainability. A validation curve on tree depth or regularisation strength shows how much accuracy a simpler setting gives up.

### 11.3 Kaggle competitions

Competitors commonly plot cross validation score against one setting such as learning rate or number of rounds before running a wider automated search.

### 11.4 Deep learning training

Deep learning teams sweep the learning rate or weight decay on a log scale and plot validation loss for each value. It is the same chart with a different model.

### 11.5 Fraud detection

Fraud teams tune settings such as tree depth on recent data and check the validation curve again after major shifts in customer behaviour because the best value can move.

### 11.6 Experiment tracking

Tools such as MLflow and Weights & Biases log each run's hyperparameters and scores so a validation curve can be drawn from past runs without retraining.

### 11.7 Production architecture

A typical production architecture runs a validation curve as part of an automated hyperparameter search feeding the chosen value into the final model configuration.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool generating a validation curve to tune a decision tree's max depth on a sample dataset.

### 12.2 Step-by-step implementation

1. Create a small sample dataset with a numeric feature set and a binary label.
2. Write a function computing and plotting a validation curve across tree depths using scikit-learn.
3. Identify the depth where validation accuracy peaks before overfitting begins.
4. Discuss what would happen if you chose a value past that peak.

### 12.3 Production-ready approach

A production-ready approach tests a wide hyperparameter range uses cross-validation for stability and chooses the final value from peak validation accuracy.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is picking a hyperparameter value from the point of highest training accuracy unknowingly choosing an overfit setting.

### 13.2 Debugging techniques

When a tuned model performs worse in production than in development first check whether the reported score came from the validation folds or from a separate test set. Then check that the chosen value sits at a stable peak and not on a narrow spike that could be noise.

### 13.3 Monitoring

Monitor model accuracy after deployment against the validation curve's expected peak watching for a mismatch that could signal data drift.

### 13.4 Logging

Log the hyperparameter range tested and the chosen value from each validation curve supporting reproducibility of the tuning decision.

### 13.5 Security

Ensure a validation curve built from sensitive training data respects appropriate access controls before being shared.

### 13.6 Cost optimization

Choosing the right hyperparameter through a validation curve avoids the cost of deploying an underperforming overfit or underfit model.

---

## 14. Summary

### 14.1 Key takeaways

- A validation curve tracks accuracy against a chosen hyperparameter revealing the best value.
- It shows the exact point where overfitting begins supporting a confident tuning choice.
- The final value should always come from peak validation accuracy not training accuracy.

### 14.2 Important points to remember

- Choose the final value from the peak of the validation line.
- Test a wide range on a log scale where it makes sense.
- The next lesson covers feature importance which shows which inputs a trained model relies on most.

### 14.3 Quick revision

A validation curve tracks training and validation scores against one hyperparameter and reveals the best setting and where overfitting begins. The next lesson covers feature importance which ranks the inputs a trained model relies on most.

