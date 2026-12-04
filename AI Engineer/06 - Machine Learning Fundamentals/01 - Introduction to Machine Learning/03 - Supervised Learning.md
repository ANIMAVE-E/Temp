# Supervised Learning

*AI Engineer › Machine Learning Fundamentals › Introduction to Machine Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/supervised-learning

The previous lesson introduced the four types of Machine Learning. This lesson takes a close look at the first and most common one: supervised learning.

![Labeled data feeding a model that learns the mapping and predicts labels for new input](../images/supervised-learning/1785841354686-21340109.png)

*This is exactly what supervised learning does: it learns from labeled examples so it can predict the label for something new.*

---

## 1. Introduction

### 1.1 What is it?

Supervised learning trains a model using data where the correct answer is already known. Each training example is a pair: the inputs called features and the correct answer called the label. The model learns by comparing its guesses against these known answers and correcting itself.

### 1.2 Why does it exist?

Many real problems come with a history of known outcomes like past house sales or past loan approvals. Supervised learning exists to make direct use of this kind of data.

### 1.3 Why should you learn it?

Supervised learning is the most widely used type in real business applications. Loan approval and fraud scoring and delivery time estimates are all supervised problems. It sets up the regression and classification algorithms covered in Modules 10 and 11.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A student practicing math problems with an answer key learns by checking their work against the correct answers. A supervised learning model learns the exact same way checking its guesses against known correct answers.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A bank has years of past loan applications each one marked as approved or defaulted. This labeled history is exactly what supervised learning needs to predict which new applicants are likely to default.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without supervised learning a business with years of labeled historical outcomes would have no direct way to turn that valuable history into future predictions.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Feature | An input value used to make a prediction |
| Label | The correct answer attached to a training example |
| Classification | Predicting which category something belongs to such as spam or not spam |
| Regression | Predicting a continuous number such as a price |
| Loss | A number that measures how far a guess is from the correct answer |

### 3.2 Fundamental principles

A supervised model starts by guessing. It compares that guess to the known correct answer using a loss measure. It then adjusts its internal numbers called parameters to make the loss smaller. Repeating this over all the training examples is what training means. The goal is not to memorise the training data but to learn a pattern that also works on new examples.

![A model making a guess the known answer correcting it and the model adjusting and improving](../images/supervised-learning/1785736609410-89173341.png)

*This guess correct adjust cycle repeats many times during training gradually improving the model.*

### 3.3 Important components

- Features. The inputs the model uses to make a prediction.
- Labels. The known correct answers used during training.
- A loss measure. A way to compare a guess against the correct answer.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect data where every example has a known correct answer.
> - Choose whether your problem is classification predicting a category or regression predicting a number.
> - Train a model by letting it compare its guesses to the known answers many times.
> - Use the trained model to predict answers for brand new unlabeled examples.

### 4.2 Internal processing

![Classification predicting a category and regression predicting a number two main branches of supervised learning](../images/supervised-learning/1785736610730-991342134.png)

*Almost every supervised learning problem falls into one of these two branches.*

### 4.3 Data flow

Features and labels flow into training together. After training only features flow in during prediction. The label is exactly what the model is trying to produce. If the label sneaks into the features by mistake the model looks perfect in testing and fails in real use.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers the general idea behind supervised learning. The actual algorithms come later in this course.

![This lesson covering the general idea Module 10 covering regression algorithms and Module 11 covering classification algorithms](../images/supervised-learning/1785736612078-75703498.png)

*This roadmap shows exactly where the two branches of supervised learning get covered in depth.*

### 5.2 Component interaction

- Labeled training data feeds directly into the algorithms covered in Modules 10 and 11.
- A trained supervised model is evaluated using the metrics covered in Modules 16 and 17.
- The final model gets deployed using the practices covered in Module 23.

### 5.3 Scalability considerations

Supervised learning needs enough labeled examples to learn a reliable pattern. Collecting labels at scale can be a real bottleneck.

### 5.4 Where it fits in production

Most production Machine Learning systems from fraud detection to demand forecasting are built on supervised learning.

---

## 6. Examples

### 6.1 Beginner example

Predicting a student's test score from hours studied. Past students' study hours and actual scores are the labeled training data. Since the answer is a number this is a regression problem.

### 6.2 Intermediate example

Predicting whether a customer will cancel a subscription using past customers already labeled as canceled or retained. Since the answer is a category this is a classification problem. Telecom and OTT companies call this churn prediction.

```python
import numpy as np
from sklearn.linear_model import LinearRegression

hours_studied = np.array([[1], [2], [3], [4], [5], [6]])
test_score = np.array([35, 45, 52, 61, 70, 78])

model = LinearRegression()
model.fit(hours_studied, test_score)

print("Predicted score for 4.5 hours:", round(model.predict([[4.5]])[0], 1))
```

Output: Predicted score for 4.5 hours: 65.4. The model learned a straight line through the six past students and read off the value at 4.5 hours. This is regression. The code below in section 7 shows the classification side.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Credit scoring is one of the oldest uses of supervised learning. Lenders train models on years of past loans with known outcomes to estimate how likely a new applicant is to repay. Banks and NBFCs in India use such models alongside bureau scores from agencies like CIBIL when deciding on a loan.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of supervised learning using labeled data.

```python
import numpy as np
from sklearn.linear_model import LogisticRegression

hours_studied = np.array([[1], [2], [3], [4], [5], [6], [7], [8]])
passed_exam = np.array([0, 0, 0, 1, 1, 1, 1, 1])

model = LogisticRegression()
model.fit(hours_studied, passed_exam)

new_student_hours = np.array([[3.5]])
prediction = model.predict(new_student_hours)
probability = model.predict_proba(new_student_hours)
print("Predicted outcome (1 means pass):", prediction[0])
print("Probability of passing:", round(probability[0][1], 2))
```

### 7.2 Code explanation

- passed_exam holds the known correct answers. These are the labels the model learns from.
- model.fit trains the model by adjusting its parameters until its guesses match these labels as closely as possible.
- model.predict applies the learned pattern to a new student with no known label yet.
- model.predict_proba returns the probability for each class. The prediction is 1 because the probability of passing is above 0.5.

Output: Predicted outcome (1 means pass): 1 and Probability of passing: 0.51. The training data switches from fail to pass between 3 and 4 hours so 3.5 hours sits right on the boundary. The model leans towards pass but only just. In a real product a probability this close to 0.5 is a signal to be careful rather than confident.

### 7.3 Best coding practices

- Confirm your labels are accurate before training. Bad labels lead to a bad model.
- Keep some labeled data aside to check the model later. The Train Validation Test Split topic in Module 2 covers this in depth.
- Look at predict_proba and not only predict when the decision is close.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn provides most of the supervised learning algorithms used throughout this course.
- pandas is commonly used to organise features and labels before training.
- XGBoost and LightGBM and CatBoost are popular libraries for supervised learning on tables and are covered in Modules 10 and 11.

### 8.2 Frameworks

scikit-learn offers a consistent fit and predict pattern across nearly every supervised algorithm making it easy to switch between them.

### 8.3 Tools

Data labeling platforms such as Label Studio help teams turn raw data into the labeled examples supervised learning needs.

### 8.4 When to use each

Use supervised learning whenever you have labeled historical data. The next lesson covers Unsupervised Learning for situations where no labels are available.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Makes direct use of historical outcomes a business already has.
- Generally easier to evaluate since predictions can be checked against known answers.

### 9.2 Drawbacks

- Needs enough labeled data that can be expensive or slow to collect.
- A model trained on biased labels will repeat that same bias in its predictions.

### 9.3 Trade-offs

Supervised learning trades the cost of labeling data for more reliable easier-to-evaluate predictions compared to unsupervised learning.

### 9.4 Common mistakes

- Training a model with mislabeled or inconsistent data that directly hurts prediction quality.
- Confusing a classification problem with a regression problem leading to the wrong choice of algorithm.

---

## 10. Best Practices

### 10.1 Industry standards

Verify label quality before training. A model can never be more accurate than the labels it learned from.

### 10.2 Optimization techniques

Clearly identify whether your problem is classification or regression before selecting an algorithm.

### 10.3 Performance recommendations

More labeled data generally helps but only if the labels themselves are accurate and consistent.

---

## 11. Real Company Usage

### 11.1 Google

Google researchers published a well known paper in 2013 on predicting ad click through rates. This is a supervised model trained on billions of past ad impressions labeled as clicked or not clicked.

### 11.2 OpenAI

OpenAI's InstructGPT paper describes a supervised fine-tuning step where the model learns from answers written by human labelers before any reinforcement learning is applied.

### 11.3 Meta

Meta open sourced DLRM a deep learning recommendation model that predicts the probability that a user will click on an item. It is trained on labeled past interactions.

### 11.4 Netflix

Netflix trains models on past viewing data to predict which titles a member is likely to watch and enjoy.

### 11.5 Amazon

Amazon researchers built DeepAR a supervised forecasting model that learns from past sales of many products to predict future demand.

### 11.6 Microsoft

Microsoft Research developed the learning to rank methods RankNet and LambdaMART. These supervised models were used to rank Bing search results using relevance labels from human judges.

### 11.7 Production architecture

Most production prediction systems from pricing to fraud detection are built directly on supervised learning.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a simple supervised model that predicts an outcome from a small labeled dataset.

### 12.2 Step-by-step implementation

1. Create a small labeled dataset with a clear input and a known correct answer.
2. Train a supervised model using scikit-learn.
3. Predict an outcome for a new example with no known label.
4. Check whether the prediction matches your intuition about the pattern in the data.

### 12.3 Production-ready approach

A production-ready approach checks label quality carefully before training since supervised learning is only as good as the labels it learns from.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is accidentally including the label or something derived from it as one of the input features. For example using a refund_issued column to predict whether an order will be returned. The model cheats during training and fails in production. The Data Leakage topic in Module 2 covers this.

### 13.2 Debugging techniques

If a model performs suspiciously well check whether the label accidentally leaked into the features.

### 13.3 Monitoring

Supervised models should be checked regularly against new real outcomes to confirm they still perform well over time.

### 13.4 Logging

Log which labeled dataset a model was trained on making it easy to trace problems back to their source.

### 13.5 Security

Labels often reflect real sensitive outcomes like loan defaults or medical diagnoses. Handle them with care.

### 13.6 Cost optimization

Labeling data is often the most expensive part of a supervised learning project. Plan for this cost early.

---

## 14. Summary

### 14.1 Key takeaways

- Supervised learning trains a model using data with known correct answers.
- It splits into two branches: classification and regression.
- It is the most common type of Machine Learning used in real business applications.

### 14.2 Important points to remember

- A model can only be as good as the labels it was trained on.
- Classification predicts categories. Regression predicts numbers.
- Modules 10 and 11 cover the actual algorithms in depth.

### 14.3 Quick revision

Supervised learning trains a model using labeled data splitting into classification and regression. The next lesson covers Unsupervised Learning for situations where no labels are available at all.

