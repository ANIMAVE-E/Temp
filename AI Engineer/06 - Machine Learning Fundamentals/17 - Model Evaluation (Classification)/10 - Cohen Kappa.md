# Cohen Kappa

*AI Engineer › Machine Learning Fundamentals › Model Evaluation (Classification)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/cohen-kappa

The previous lesson covered the precision-recall curve focused purely on positive class performance. Cohen Kappa closes out this module by correcting accuracy for something none of the earlier metrics addressed directly: lucky guesses by random chance.

![Observed agreement compared against agreement expected by chance producing the Cohen Kappa score](../images/cohen-kappa/1785842302511-179588760.png)

*This is exactly what Cohen Kappa measures: how much better the model's agreement with reality is than pure chance would predict.*

---

## 1. Introduction

### 1.1 What is it?

Cohen Kappa measures how much two sets of labels agree beyond what chance alone would produce. When one set is the truth and the other is a model's predictions it tells you how much better the model is than lucky guessing.

The formula is κ = (p_o − p_e) / (1 − p_e). p_o is the observed agreement which for a model is just accuracy. p_e is the agreement you would expect if both sides kept their own label frequencies but chose labels independently of each other. A kappa of 1 is perfect agreement. A kappa of 0 is chance level. A negative kappa means agreement is worse than chance.

### 1.2 Why does it exist?

Accuracy covered earlier in this module counts every correct prediction the same way even ones a model could have gotten right just by luck. Cohen Kappa exists to strip out that lucky component.

### 1.3 Why should you learn it?

Cohen Kappa is especially useful for multi-class problems and for comparing model agreement in a way that fairly accounts for chance.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> If 90 percent of emails are not spam a model that guesses not-spam every single time gets 90 percent accuracy by pure luck. Cohen Kappa corrects for this revealing that the model actually adds no real value.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team comparing two annotators labeling the same dataset wants to know how much they actually agree beyond what random chance would produce. Cohen Kappa was originally designed for exactly this kind of comparison.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without Cohen Kappa a model that performs no better than random guessing on an imbalanced dataset could still look impressive by accuracy alone.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Observed agreement p_o | The share of rows where both label sets agree. For a model this is its accuracy. |
| Chance agreement p_e | The agreement expected if each side kept its own label frequencies but labelled independently. It uses both the actual class counts and the predicted class counts. |
| Chance correction | Subtracting p_e and dividing by 1 − p_e so that chance level becomes 0 and perfect becomes 1 |
| Weighted kappa | A version for ordered labels that gives partial credit when the two labels are close |

### 3.2 Fundamental principles

Cohen Kappa takes the observed agreement and subtracts the agreement that chance would already give. It then divides by the most improvement that was possible over chance. So kappa answers one question. Of the room above chance how much did the model actually use?

![Observed accuracy and expected accuracy by random chance combining subtracting what chance alone would give and what remains being Cohen Kappa](../images/cohen-kappa/1785751591444-287292625.png)

*This subtraction step is the entire idea behind Cohen Kappa isolating the model's true skill from lucky guessing.*

### 3.3 Important components

- Observed agreement the raw share of matching labels.
- Chance agreement built from the row totals and column totals of the confusion matrix.
- The final kappa score representing agreement beyond chance.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Build the confusion matrix of actual against predicted labels.
> - Compute p_o as the diagonal total divided by all rows.
> - For each class multiply its actual share by its predicted share and add these up to get p_e.
> - Compute κ = (p_o − p_e) / (1 − p_e).

### 4.2 Internal processing

Internally Cohen Kappa uses the confusion matrix covered earlier in this module to calculate both observed and expected agreement.

### 4.3 Data flow

Predicted and actual labels build a confusion matrix that is then used to calculate both observed accuracy and the chance-expected accuracy that Cohen Kappa corrects for.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A Cohen Kappa score near 0 means the model performs no better than random guessing. A score near 1 means near perfect agreement well beyond chance. A negative score means the model agrees with the truth less often than chance would which usually points to a bug such as swapped labels.

![A kappa near 0 being no better than random guessing a kappa near 1 being near-perfect agreement beyond chance and both easy to interpret on one fixed scale](../images/cohen-kappa/1785751593304-64738997.png)

*This fixed chance-corrected scale is exactly what makes Cohen Kappa such a fair way to compare models across different class distributions.*

### 5.2 Component interaction

- Cohen Kappa is built directly on the confusion matrix covered earlier in this module.
- It corrects accuracy covered at the start of this module for the class imbalance problem accuracy suffers from.
- This closes out Model Evaluation for Classification. The next module covers cross validation ensuring these evaluation results are trustworthy.

### 5.3 Scalability considerations

Cohen Kappa is cheap to compute requiring only the same confusion matrix counts that other metrics in this module already use.

### 5.4 Where it fits in production

Cohen Kappa is commonly used in production for multi-class problems and whenever comparing model performance against a chance baseline matters.

---

## 6. Examples

### 6.1 Beginner example

A model screens 100 loan applications. 20 are truly risky. Compute kappa by hand from the confusion matrix and check it against scikit-learn.

```python
import numpy as np
from sklearn.metrics import cohen_kappa_score, confusion_matrix

actual    = np.array([1] * 20 + [0] * 80)
predicted = np.array([1] * 14 + [0] * 6 + [1] * 10 + [0] * 70)

cm = confusion_matrix(actual, predicted)
print("Confusion matrix (rows actual 0 and 1):")
print(cm)

n = cm.sum()
p_o = np.trace(cm) / n
p_e = (cm.sum(axis=1) * cm.sum(axis=0)).sum() / n ** 2
print("Observed agreement p_o:", round(p_o, 4))
print("Chance agreement p_e:", round(p_e, 4))
print("Kappa by hand:", round((p_o - p_e) / (1 - p_e), 4))
print("Kappa from sklearn:", round(cohen_kappa_score(actual, predicted), 4))
```

Output:

```text
Confusion matrix (rows actual 0 and 1):
[[70 10]
 [ 6 14]]
Observed agreement p_o: 0.84
Chance agreement p_e: 0.656
Kappa by hand: 0.5349
Kappa from sklearn: 0.5349
```

Accuracy is 84 percent. But 80 percent of rows are actually safe and the model calls 76 percent of rows safe. Chance alone would match on 0.80 × 0.76 + 0.20 × 0.24 = 0.656 of rows. So kappa is (0.84 − 0.656) / (1 − 0.656) = 0.535. The model used about half of the room above chance.

### 6.2 Intermediate example

Two doctors grade the same 12 eye scans on a 0 to 4 severity scale. A grade of 3 against 4 is a near miss while 0 against 4 is a serious disagreement. Weighted kappa captures that difference.

```python
from sklearn.metrics import cohen_kappa_score

doctor_a = [0, 1, 2, 3, 4, 2, 1, 0, 3, 4, 2, 1]
doctor_b = [0, 1, 3, 3, 3, 2, 0, 0, 4, 4, 1, 1]

print("Plain kappa:", round(cohen_kappa_score(doctor_a, doctor_b), 4))
print("Linear weighted kappa:", round(cohen_kappa_score(doctor_a, doctor_b, weights="linear"), 4))
print("Quadratic weighted kappa:", round(cohen_kappa_score(doctor_a, doctor_b, weights="quadratic"), 4))
```

Output:

```text
Plain kappa: 0.4828
Linear weighted kappa: 0.7368
Quadratic weighted kappa: 0.8929
```

Plain kappa treats every disagreement as equally wrong so it looks weak. Every disagreement here is only one grade apart so the weighted versions give much more credit. Quadratic weighting punishes big gaps far more than small ones and is the usual choice for ordered grades.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Cohen Kappa is widely used in medical and annotation research to measure agreement between raters or models correcting for how often agreement would happen purely by chance.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example on a dataset where 90 percent of rows belong to one class. It compares a majority class baseline with two logistic regression models on a held out test set.

```python
from sklearn.datasets import make_classification
from sklearn.model_selection import train_test_split
from sklearn.linear_model import LogisticRegression
from sklearn.dummy import DummyClassifier
from sklearn.metrics import cohen_kappa_score, accuracy_score

X, y = make_classification(n_samples=4000, n_features=10, n_informative=6, class_sep=1.5,
                           weights=[0.9, 0.1], flip_y=0.02, random_state=5)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.3, stratify=y, random_state=5)

models = {
    "Always predict majority": DummyClassifier(strategy="most_frequent"),
    "Logistic regression": LogisticRegression(max_iter=1000),
    "Balanced logistic regression": LogisticRegression(max_iter=1000, class_weight="balanced"),
}
for name, model in models.items():
    pred = model.fit(X_train, y_train).predict(X_test)
    print(f"{name:29s} accuracy {accuracy_score(y_test, pred):.3f}  kappa {cohen_kappa_score(y_test, pred):.3f}")
```

Output:

```text
Always predict majority       accuracy 0.890  kappa 0.000
Logistic regression           accuracy 0.961  kappa 0.777
Balanced logistic regression  accuracy 0.912  kappa 0.640
```

### 7.2 Code explanation

- The majority baseline gets 89 percent accuracy and a kappa of exactly 0. All of its accuracy is chance.
- The plain logistic regression adds 7 points of accuracy but its kappa of 0.777 shows it captures most of the room above chance.
- class_weight balanced trades some accuracy for catching more minority cases. Kappa drops too here because it still rewards overall agreement. Use recall and precision when one class matters more.
- cohen_kappa_score is symmetric so the order of its two arguments does not change the result.

### 7.3 Best coding practices

- Use Cohen Kappa alongside accuracy whenever the dataset is imbalanced.
- Remember that Cohen Kappa is especially useful for multi-class problems not just binary ones.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing cohen_kappa_score with weights set to None or linear or quadratic.
- R packages such as irr and psych which are standard tools for measuring rater agreement in research.

### 8.2 Frameworks

Most classification evaluation libraries include Cohen Kappa as a standard built-in metric alongside accuracy and F1 score.

### 8.3 Tools

Medical research and annotation tools commonly report Cohen Kappa to measure agreement between human raters or models.

### 8.4 When to use each

Use Cohen Kappa whenever you need to check if a model or a human rater is doing meaningfully better than random guessing.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Corrects for the class imbalance problem that plain accuracy suffers from.
- Works naturally for multi-class problems not just binary ones.

### 9.2 Drawbacks

- Less intuitive to explain to non-technical stakeholders than plain accuracy.
- Depends on how common each class is. Two raters can agree on 95 percent of rows and still get a low kappa when one class is very rare. This is known as the kappa paradox.
- Values are not directly comparable across datasets with different class balance.

### 9.3 Trade-offs

Cohen Kappa gives a fairer chance-corrected view of performance. But it trades away the simple everyday intuitiveness that plain accuracy offers.

### 9.4 Common mistakes

- Reporting only accuracy on an imbalanced dataset without also checking Cohen Kappa.
- Using plain kappa for ordered labels such as severity grades where weighted kappa is the right choice.
- Applying fixed labels such as good or poor to a kappa value without considering the class balance and the problem.

---

## 10. Best Practices

### 10.1 Industry standards

Report Cohen Kappa alongside accuracy for any imbalanced or multi-class classification problem.

### 10.2 Optimization techniques

Compare Cohen Kappa across model versions to confirm improvements are genuine skill not just shifts in class distribution.

### 10.3 Performance recommendations

Use Cohen Kappa together with the confusion matrix covered earlier for the fullest possible picture of classification quality.

---

## 11. Real Company Usage

### 11.1 Origin in psychology

Jacob Cohen introduced kappa in 1960 in the journal Educational and Psychological Measurement as a way to measure agreement between two raters on a nominal scale.

### 11.2 Kaggle Diabetic Retinopathy Detection

The Diabetic Retinopathy Detection competition on Kaggle graded eye images on a 0 to 4 scale and scored submissions with quadratic weighted kappa.

### 11.3 Automated essay scoring

The Automated Student Assessment Prize funded by the Hewlett Foundation compared machine essay scores with human graders using quadratic weighted kappa.

### 11.4 Medical research

Studies of radiologists and pathologists report inter rater kappa. Many cite the 1977 scale by Landis and Koch where 0.61 to 0.80 is called substantial and 0.81 to 1.00 almost perfect.

### 11.5 Dataset labelling

Teams that build labelled datasets for NLP or vision measure inter annotator agreement with Cohen kappa for two annotators and Fleiss kappa for more. Low agreement means the labelling guide needs work before any model is trained.

### 11.6 LLM as a judge

When an LLM is used to grade answers teams often check its agreement with human graders using Cohen kappa. A judge that only matches humans at chance level is not worth automating.

### 11.7 Production architecture

Production evaluation pipelines for imbalanced or multi-class problems commonly include Cohen Kappa alongside standard accuracy reporting.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a classifier on an imbalanced dataset and compare its Cohen Kappa score against plain accuracy.

### 12.2 Step-by-step implementation

1. Load an imbalanced classification dataset.
2. Fit a classification model on the data.
3. Calculate both accuracy and Cohen Kappa.
4. Discuss how much of the accuracy score reflects genuine skill versus chance.

### 12.3 Production-ready approach

A production-ready approach reports Cohen Kappa alongside accuracy for any imbalanced or multi-class classification system.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is celebrating a high accuracy score on an imbalanced dataset without checking whether Cohen Kappa reveals it is close to chance level.

### 13.2 Debugging techniques

If Cohen Kappa is unexpectedly low despite high accuracy check the class distribution since severe imbalance is the most common cause.

### 13.3 Monitoring

Monitor Cohen Kappa in production for imbalanced problems since accuracy alone can hide a model quietly losing real skill over time.

### 13.4 Logging

Log Cohen Kappa alongside accuracy and the confusion matrix for every model version to enable deeper review later.

### 13.5 Security

Per annotator kappa reports describe how well individual people do their job. Treat them as personal data about workers and share them only with the people who need them to improve the labelling guide.

### 13.6 Cost optimization

Cohen Kappa is computationally very cheap adding negligible cost to any evaluation pipeline.

---

## 14. Summary

### 14.1 Key takeaways

- Cohen Kappa is (p_o − p_e) / (1 − p_e) and corrects agreement for what chance alone would give.
- It is especially useful for imbalanced and multi-class problems and weighted kappa handles ordered labels.
- A score of 0 means chance level and 1 means perfect agreement and below 0 means worse than chance.

### 14.2 Important points to remember

- Always check Cohen Kappa alongside accuracy for imbalanced datasets.
- It works naturally for multi-class problems.
- It was originally designed to measure agreement between human raters.

### 14.3 Quick revision

Cohen Kappa corrects accuracy by removing the portion of correctness that random guessing would already achieve closing out this module on classification evaluation. The next module covers cross validation that makes sure that any of these evaluation results are actually trustworthy.

