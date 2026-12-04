# Learning Curve

*AI Engineer › Data Cleaning & Data Visualization › ML & AI Visualization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/learning-curve

The previous lesson covered the precision-recall curve which judges one trained model. This lesson covers the learning curve. It plots training and validation scores against training set size and shows whether collecting more data would actually help the model improve.

![Model trained on increasing amounts of data learning curve plotting accuracy against training set size resulting in whether more data would genuinely help becoming clear](../images/learning-curve/1785930634865-677501102.png)

*This is exactly what a learning curve does: showing how a model's accuracy changes as it gets more training data to learn from.*

---

## 1. Introduction

### 1.1 What is it?

A learning curve trains the same model on growing subsets of the training data. At each size it records the score on the data the model was trained on and the score on held out validation data. Plotting both lines against training set size shows how the model learns as it sees more examples.

### 1.2 Why does it exist?

A learning curve exists because a single accuracy score does not answer whether more training data would help. Watching accuracy change as data size grows answers that question directly.

### 1.3 Why should you learn it?

The confusion matrix and the ROC and precision-recall curves earlier in this module judge one finished model. The learning curve answers a planning question instead: should the team spend money on labelling more data or should it change the model? Labelling data in India for a custom task can cost lakhs of rupees so this one chart can save real money.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A student's test scores improving with each extra week of studying shows that more study time genuinely helps up to a point. A learning curve gives a machine learning model that same clear read on whether more practice data helps.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team debated spending months collecting more labeled data to improve a model without knowing if it would actually help. A learning curve showed the model's accuracy had already flattened out saving months of unnecessary data collection effort.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A single accuracy score describes one trained model. A learning curve tracks the score as training data grows. It tells you whether the model is limited by too little data or by its own design and that decides your next step.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Training score | How well the model performs on the rows it was trained on |
| Validation score | How well the model performs on held out rows it never saw |
| Gap | Training score minus validation score. A large gap means the model memorises more than it generalises |
| High variance | Overfitting. Training score is high and validation score is clearly lower. More data usually helps |
| High bias | Underfitting. Both scores are low and close together. More data does not help much |
| Convergence | The point where adding more data stops meaningfully improving the validation score |

### 3.2 Fundamental principles

With very little data a flexible model can fit the training rows almost perfectly so the training score starts high. The validation score starts low because the model has seen too few examples to generalise. As data grows the training score usually drifts down a little and the validation score climbs. The two lines move towards each other.

The final shape tells the story. If the validation line is still rising at the right edge then more data should help. If both lines have flattened close together at a low score then the model is too simple and more data will not fix it. If both lines have flattened but a big gap remains then the model overfits and you should try regularisation or fewer features or simply more data.

![A single accuracy score covered earlier being one number for one trained model compared with learning curve tracking accuracy as training data size grows](../images/learning-curve/1785930637024-31641621.png)

*This comparison shows exactly what a learning curve adds: a view across many data sizes not just one fixed snapshot.*

### 3.3 Important components

- The training score line showing performance on data the model has already seen.
- The validation score line showing performance on new unseen data.
- The gap between the two lines which measures overfitting.
- Shaded bands of one standard deviation across cross validation folds which show how noisy each point is.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Train the same model on increasing subsets of training data.
> - Record accuracy on both training and validation data at each size.
> - Plot both accuracy lines against training set size.
> - The gap and trend reveal whether more data would help.

### 4.2 Internal processing

scikit-learn splits the data into folds for cross validation. For each fold it takes the training part and cuts subsets of the sizes you asked for. It fits a fresh copy of the model on each subset and scores it on that subset and on the fold's validation part. With 5 sizes and 5 folds that is 25 model fits. The function returns the sizes and two arrays of shape sizes by folds.

![Training the same model on increasing subsets of training data recording accuracy on both training and validation data at each size plotting both accuracy lines against training set size gap and trend reveal whether more data would help](../images/learning-curve/1785930638639-371554253.png)

*This flow is exactly the practical process behind building and reading a learning curve.*

### 4.3 Data flow

Plotting a learning curve instead of only the final score shows whether more data would help and reveals overfitting through the gap. It also gives evidence for a data collection decision. Data flows from the full dataset into cross validation folds and then into growing subsets and fitted models. The scores flow into a chart with two lines and their bands.

![Why plot a learning curve instead of just final accuracy including showing whether more training data would genuinely help revealing overfitting through a widening gap between curves and supporting a data collection decision with real evidence](../images/learning-curve/1785930640312-685547825.png)

*Recognizing these benefits together is exactly what a developer needs to see why a learning curve is worth the extra training runs it takes to build.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Model development needing to know whether more data would help retrains a model on increasing data sizes recording accuracy each time. Training and validation accuracy plot together against data size letting a data collection or model complexity decision be made with evidence.

![Model development needing to know whether more data would help model retrained on increasing data sizes accuracy recorded each time training and validation accuracy plotted together against data size data collection or model complexity decision made with evidence](../images/learning-curve/1785930641954-347748001.png)

*This end-to-end view is exactly how a learning curve fits into a real model development decision about collecting more data.*

### 5.2 Component interaction

- The previous lessons in this module judged one fixed model. The learning curve looks at many fits of the same model.
- The validation curve in the next lesson keeps the data size fixed and varies a hyperparameter instead.
- Data Cleaning topics from Module 1 matter here too. A curve that stays low may mean the labels are noisy and not that data is too little.

### 5.3 Scalability considerations

A learning curve needs sizes times folds model fits. That is cheap for linear models on thousands of rows but slow for a large gradient boosted model or a neural network. Use fewer sizes such as 4 or 5 and fewer folds or set n_jobs to use all CPU cores. For deep learning teams often train on 10% and 25% and 50% and 100% of the data once each and plot the validation loss.

### 5.4 Where it fits in production

Machine learning teams use learning curves before committing budget to a large data collection or labeling effort checking whether it would genuinely pay off.

---

## 6. Examples

### 6.1 Beginner example

Start by just calling learning_curve and looking at what it returns. The breast cancer dataset ships with scikit-learn so nothing is downloaded.

```python
from sklearn.datasets import load_breast_cancer
from sklearn.model_selection import learning_curve
from sklearn.neighbors import KNeighborsClassifier

X, y = load_breast_cancer(return_X_y=True)
sizes, train_scores, val_scores = learning_curve(KNeighborsClassifier(), X, y, train_sizes=[50, 150, 300, 450], cv=5)

print("sizes:", sizes)
print("train shape:", train_scores.shape)
print("mean validation accuracy:", val_scores.mean(axis=1).round(3))
```

Output:

```text
sizes: [ 50 150 300 450]
train shape: (4, 5)
mean validation accuracy: [0.84  0.921 0.924 0.928]
```

The scores array has one row per size and one column per fold. Validation accuracy jumps from 84% to 92% between 50 and 150 rows and then barely moves. More rows of this same data would not help this model much.

### 6.2 Intermediate example

The same chart can diagnose two very different problems. Here a straight line model and an unlimited depth decision tree learn the curved moons dataset.

```python
from sklearn.datasets import make_moons
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import learning_curve
from sklearn.tree import DecisionTreeClassifier

X, y = make_moons(n_samples=2000, noise=0.3, random_state=0)
models = {
    "Logistic regression": LogisticRegression(),
    "Unlimited depth tree": DecisionTreeClassifier(random_state=0),
}

for name, model in models.items():
    sizes, train, val = learning_curve(model, X, y, train_sizes=[100, 400, 1600], cv=5, shuffle=True, random_state=0)
    print(name)
    for n, t, v in zip(sizes, train.mean(axis=1), val.mean(axis=1)):
        print(f"  {n:4d} rows  train {t:.3f}  validation {v:.3f}")
```

Output:

```text
Logistic regression
   100 rows  train 0.850  validation 0.838
   400 rows  train 0.844  validation 0.851
  1600 rows  train 0.850  validation 0.850
Unlimited depth tree
   100 rows  train 1.000  validation 0.845
   400 rows  train 1.000  validation 0.863
  1600 rows  train 1.000  validation 0.879
```

Logistic regression is high bias. Both lines sit together at 85% and more data does nothing because a straight line cannot follow the curved boundary. The tree is high variance. Training accuracy is a perfect 100% while validation accuracy is lower but still rising so more data or a depth limit would help it.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team building a fraud model plots a learning curve before asking for budget to label more transactions. The validation line is still climbing at the right edge so they justify the labelling spend with a chart instead of a guess. A month later they redraw it with the new data and confirm the gain.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example on the handwritten digits dataset that ships with scikit-learn. It uses 5 training sizes and 5 fold cross validation and prints each point. It also draws shaded bands of one standard deviation around each line.

```python
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from sklearn.datasets import load_digits
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import learning_curve
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler


def plot_learning_curve(model, X, y):
    sizes, train_scores, val_scores = learning_curve(
        model, X, y, train_sizes=np.linspace(0.1, 1.0, 5), cv=5, scoring="accuracy", shuffle=True, random_state=0,
    )
    train_mean, train_std = train_scores.mean(axis=1), train_scores.std(axis=1)
    val_mean, val_std = val_scores.mean(axis=1), val_scores.std(axis=1)

    for n, t, v in zip(sizes, train_mean, val_mean):
        print(f"{n:5d} rows  train {t:.3f}  validation {v:.3f}  gap {t - v:.3f}")

    fig, ax = plt.subplots()
    ax.plot(sizes, train_mean, color="#2563EB", marker="o", label="Training")
    ax.fill_between(sizes, train_mean - train_std, train_mean + train_std, color="#BFDBFE")
    ax.plot(sizes, val_mean, color="#DC2626", marker="o", label="Validation")
    ax.fill_between(sizes, val_mean - val_std, val_mean + val_std, color="#FECACA")
    ax.set_xlabel("Training set size")
    ax.set_ylabel("Accuracy")
    ax.set_title("Learning curve")
    ax.legend(loc="lower right")
    return fig


if __name__ == "__main__":
    X, y = load_digits(return_X_y=True)
    model = make_pipeline(StandardScaler(), LogisticRegression(max_iter=2000))
    fig = plot_learning_curve(model, X, y)
    fig.savefig("learning_curve.png", dpi=150)
```

Output:

```text
  143 rows  train 1.000  validation 0.863  gap 0.137
  467 rows  train 1.000  validation 0.910  gap 0.090
  790 rows  train 1.000  validation 0.915  gap 0.084
 1113 rows  train 0.999  validation 0.922  gap 0.078
 1437 rows  train 0.999  validation 0.920  gap 0.079
```

### 7.2 Code explanation

- learning_curve refits the pipeline on 5 growing subsets inside each of 5 folds and returns the sizes and two score arrays.
- shuffle True mixes rows before subsets are cut so small subsets still contain every digit.
- The scaler sits inside the pipeline so it is fitted only on each training subset and never sees validation rows.
- Validation accuracy climbs fast up to about 800 rows and then flattens near 92%. Collecting many more digits would give only a small gain.
- The gap of about 8 points that stays open says the model overfits a little. Tuning the regularisation strength C is a better next step and that is what the validation curve in the next lesson shows.

### 7.3 Best coding practices

- Use cross validation so each point is an average and draw the standard deviation as a band.
- Put preprocessing inside a pipeline so it is refitted on every subset.
- Set shuffle True when the data is sorted by class or time order does not matter.
- Watch the validation line and the gap. The training line alone can be misleading.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn which provides learning_curve and the LearningCurveDisplay helper that draws the chart directly.
- Matplotlib to render the training and validation lines with fill_between bands.

### 8.2 Frameworks

Machine learning experiment tracking tools commonly log learning curves as part of a model development report.

### 8.3 Tools

Data science teams commonly use a learning curve before deciding whether to invest in more labeled training data.

### 8.4 When to use each

Use a learning curve to decide whether more data would help and a validation curve covered next to decide whether a specific hyperparameter needs tuning.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A learning curve shows whether more training data would genuinely help a model improve.
- It reveals overfitting clearly through a widening gap between training and validation accuracy.

### 9.2 Drawbacks

- Needs many model fits which can be slow and expensive for large models.
- It shows whether more data of the same kind would help. It cannot tell you whether different data or better labels would help.

### 9.3 Trade-offs

A learning curve trades the extra training time of several runs for clear evidence-based guidance on a data collection decision.

### 9.4 Common mistakes

- Reading only the training line and missing that the validation line has already flattened.
- Skipping cross validation which makes the curve noisy and hard to trust.
- Fitting a scaler or encoder on the full dataset before calling learning_curve which leaks validation information.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice builds a learning curve before committing significant budget to a data collection or labeling effort.

### 10.2 Optimization techniques

Use cross-validation within the learning curve computation to get a stable reliable accuracy estimate at each data size.

### 10.3 Performance recommendations

Focus interpretation on the validation line and the gap between it and the training line not the training line alone.

---

## 11. Real Company Usage

### 11.1 Scaling law research

Large language model research such as the scaling laws paper from OpenAI in 2020 and the Chinchilla paper from DeepMind in 2022 plots loss against data size and model size. Those charts are learning curves at a huge scale and they guided how much data later models were trained on.

### 11.2 Data labelling decisions

Teams that pay for annotation use learning curves to decide when to stop. If the validation line has flattened the next batch of labels is better spent on harder or more varied examples.

### 11.3 scikit-learn documentation

The scikit-learn user guide has a section on validation curves and learning curves that compares a high bias model and a high variance model in the same way as the intermediate example above.

### 11.4 Medical imaging

Labelled medical images need expert doctors and are costly. Research groups often report how accuracy changes with the number of labelled scans to show how much data a new task would need.

### 11.5 Fine-tuning projects

When fine-tuning a model on custom examples teams commonly train on 25% and 50% and 100% of their examples and compare the evaluation scores. It is the same idea and it tells them whether to collect more examples.

### 11.6 Tabular ML teams

Teams building credit or churn models plot learning curves during development to judge whether another quarter of historical data is worth the effort of cleaning and joining.

### 11.7 Production architecture

A typical production architecture runs a learning curve analysis as part of model development informing decisions about data collection budget before a model reaches production.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool generating a learning curve for a sample classifier to check whether it has converged.

### 12.2 Step-by-step implementation

1. Create a small sample dataset with a numeric feature set and a binary label.
2. Write a function computing and plotting a learning curve using scikit-learn.
3. Check whether the validation accuracy line has flattened out or is still rising.
4. Discuss whether collecting more data would be worth the effort based on the curve.

### 12.3 Production-ready approach

A production-ready approach uses cross-validation for a stable curve focuses on the validation line and ties the result directly to a data collection decision.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is interpreting a learning curve without cross validation and mistaking noise from one split for a real trend. Another is fitting preprocessing on all the data before the curve which makes validation scores too optimistic.

### 13.2 Debugging techniques

When a learning curve looks noisy or inconsistent add cross-validation folds to get a more stable reliable estimate at each data size.

### 13.3 Monitoring

Monitor how a learning curve changes as new labeled data becomes available confirming whether the earlier decision to collect more data was justified.

### 13.4 Logging

Log the data sizes and accuracy values behind each learning curve supporting later comparison across model versions.

### 13.5 Security

Ensure a learning curve built from sensitive training data respects appropriate access controls before being shared.

### 13.6 Cost optimization

A learning curve can prevent an expensive unnecessary data collection effort when accuracy has already converged.

---

## 14. Summary

### 14.1 Key takeaways

- A learning curve tracks training and validation scores against training set size.
- A validation line still rising means more data should help.
- Both lines low and close together means high bias and more data will not help much.
- A large gap that stays open means high variance so try regularisation or more data.

### 14.2 Important points to remember

- Focus on the validation line and the gap and not the training line alone.
- Use cross validation and a pipeline for a reliable curve.
- The next lesson covers the validation curve which tracks the score against a model hyperparameter.

### 14.3 Quick revision

A learning curve tracks accuracy against training set size showing clearly whether collecting more data would genuinely help a model. The next lesson covers validation curve tracking accuracy against a model hyperparameter.

