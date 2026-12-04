# What is Machine Learning?

*AI Engineer › Machine Learning Fundamentals › Introduction to Machine Learning* · Free

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/what-is-machine-learning

This is the first topic in this course. Before writing any code it helps to understand what Machine Learning actually is and why it works so differently from regular programming.

![Historical data feeding a learning algorithm that produces a model able to predict on new data](../images/what-is-machine-learning/1785841350586-495946731.png)

*This is exactly what machine learning is: a system that learns a model from historical data rather than following rules a human wrote by hand.*

---

## 1. Introduction

### 1.1 What is it?

Machine Learning is a way of teaching computers to find patterns in data and make predictions instead of following rules a person wrote by hand. Arthur Samuel who coined the term in 1959 described it as giving computers the ability to learn without being explicitly programmed. Tom Mitchell later gave a more precise version: a program learns from experience E for a task T measured by performance P if its performance on T improves with E. For a spam filter T is sorting emails and E is past emails marked spam or not spam and P is the share of emails sorted correctly.

### 1.2 Why does it exist?

Many real problems are too complex for hand-written rules. Nobody can write an exact rule for "what makes an email spam." Machine Learning solves this by letting the computer learn the pattern from many examples instead.

### 1.3 Why should you learn it?

Machine Learning now powers UPI fraud checks and food delivery time estimates and product recommendations and medical scan screening. As an AI engineer you will build on these ideas every day. This topic is the starting point for the entire course ahead.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A child learns to recognize a dog not by memorizing a strict definition but by seeing many dogs. After enough examples the child can spot a new dog they have never seen before. Machine Learning models learn the exact same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A bank wants to detect fraudulent transactions. Fraud patterns change constantly so a fixed set of rules quickly goes out of date. A model that learns from data can adapt as new fraud patterns appear.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without Machine Learning every new pattern would require a person to notice it and hand-write a new rule. That does not scale. Learning from data scales far better.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Data | The examples a model learns from |
| Feature | An input value the model looks at such as square footage |
| Label | The answer we want to predict such as the price |
| Training | The process of learning patterns from data |
| Model | The trained system that makes predictions |
| Prediction | The model's output for new unseen data |

### 3.2 Fundamental principles

A Machine Learning system needs examples to learn from. It looks for patterns in those examples. Then it uses what it found to make predictions on new data it has never seen. In regular programming a person writes the rules and the computer applies them to data to get answers. In Machine Learning a person supplies data and answers and the computer works out the rules.

![Showing the computer many examples with answers the computer finding the pattern and applying that pattern to new data](../images/what-is-machine-learning/1785736426600-998657384.png)

*This three-step idea examples in pattern found prediction out is the foundation of every technique in this course.*

### 3.3 Important components

- Data. The raw examples a model learns from.
- An algorithm. The method used to find patterns in that data.
- A trained model. The result ready to make predictions on new data.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect data that represents the problem you want to solve.
> - Choose an algorithm suited to that problem.
> - Train the model by letting the algorithm study the data.
> - Use the trained model to make predictions on new data.

### 4.2 Internal processing

![Data going in a model learning patterns and the model making predictions](../images/what-is-machine-learning/1785736428045-611007053.png)

*This simple flow data in and predictions out repeats throughout every algorithm covered in this course.*

### 4.3 Data flow

Data flows into training first. The model learns from it and stores what it learned as numbers called parameters. After training new data flows into the model and predictions flow out. Training usually happens once or on a schedule while predictions happen many times.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This topic opens the course. It sets up everything that follows.

![This module covering what ML is and the basic types Modules 2 through 9 preparing and cleaning data Modules 10 through 15 building models and Modules 16 through 24 evaluating tuning and deploying](../images/what-is-machine-learning/1785736429398-487315908.png)

*This map shows how the entire course builds up starting from this single topic.*

### 5.2 Component interaction

- Raw data feeds into data preparation covered starting in Module 2.
- Prepared data feeds into model training covered starting in Module 10.
- A trained model feeds into evaluation and deployment covered in the later modules of this course.

### 5.3 Scalability considerations

More data usually helps a model learn better patterns. But more data also means more time and computing power for training. A small model on a laptop can train in seconds while large language models need thousands of GPUs for weeks.

### 5.4 Where it fits in production

A trained model eventually gets deployed so it can make predictions on real live data. Module 23 covers this deployment process in depth.

---

## 6. Examples

### 6.1 Beginner example

A model that predicts house prices from square footage. It learns this pattern from many past house sales. Section 7 builds exactly this model in a few lines of code.

### 6.2 Intermediate example

A model that flags spam emails. It learns from emails already labeled as spam or not spam. Nobody writes a rule like block any email containing free. The model learns which words tend to appear in spam on its own.

```python
from sklearn.feature_extraction.text import CountVectorizer
from sklearn.naive_bayes import MultinomialNB

emails = [
    "win a free iphone now",
    "claim your free prize money",
    "lowest price loan offer win cash",
    "meeting moved to 3 pm tomorrow",
    "please review the attached project report",
    "lunch at the canteen today",
]
is_spam = [1, 1, 1, 0, 0, 0]

vectorizer = CountVectorizer()
word_counts = vectorizer.fit_transform(emails)

model = MultinomialNB()
model.fit(word_counts, is_spam)

new_emails = ["free cash prize for you", "project meeting at 3 pm"]
print(model.predict(vectorizer.transform(new_emails)))
```

Output: [1 0]. The first new email is flagged as spam and the second is not. Notice that the code has no if statements about words like free or prize. The model learned which words matter from the six labeled examples. Real spam filters learn from millions of emails but the idea is the same.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Streaming services like Netflix use Machine Learning to recommend what to watch next. The model learns each viewer's taste from their past viewing history and from what similar viewers watched. Netflix engineers have written that most of what members watch is discovered through these recommendations.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example showing the basic shape of a Machine Learning workflow.

```python
import numpy as np
from sklearn.linear_model import LinearRegression

square_footage = np.array([[800], [1200], [1500], [1800], [2200]])
price_lakhs = np.array([40, 65, 75, 95, 115])

model = LinearRegression()
model.fit(square_footage, price_lakhs)

print("Learned price per extra sq ft (lakhs):", round(model.coef_[0], 4))

new_house = np.array([[1600]])
predicted_price = model.predict(new_house)
print("Predicted price for a 1600 sq ft house:", round(predicted_price[0], 1), "lakhs")
```

### 7.2 Code explanation

- square_footage holds the features and price_lakhs holds the labels. Together they are the training examples.
- model.fit is the training step. The model finds the straight line that best links square footage to price.
- model.coef_ is what the model learned: about 0.053 lakhs or roughly 5300 rupees for every extra square foot.
- model.predict applies that pattern to a brand new house it has never seen.

Output: the learned price per extra square foot is 0.053 lakhs and the prediction for a 1600 sq ft house is 83.3 lakhs. The prediction sits between the 1500 sq ft house at 75 lakhs and the 1800 sq ft house at 95 lakhs which is what you would expect.

### 7.3 Best coding practices

- Always check that your training data represents the problem you want to solve.
- Keep the training step and the prediction step clearly separate in your code.
- Print what the model learned such as coef_ to make sure it makes sense.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn. The main library used throughout this course.
- pandas. Used for loading and organising data before training.
- NumPy. Used for the arrays that hold features and labels.
- Matplotlib. Used to plot data and predictions so you can see what the model learned.

### 8.2 Frameworks

scikit-learn provides a consistent way to train and use almost every algorithm covered in this course.

### 8.3 Tools

Jupyter notebooks are a common tool for experimenting with data and models interactively.

### 8.4 When to use each

Use Machine Learning when a problem is too complex for hand-written rules but you have enough example data to learn from. The next lesson covers the main Types of Machine Learning.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Can find patterns too complex for a person to write by hand.
- Improves as more data becomes available.

### 9.2 Drawbacks

- Needs enough quality data to actually learn a useful pattern.
- A model can only be as good as the data it was trained on.

### 9.3 Trade-offs

Machine Learning trades the certainty of hand-written rules for the flexibility of learned patterns. This trade only pays off when there is enough good data to learn from.

### 9.4 Common mistakes

- Assuming Machine Learning is needed for every problem even simple ones a basic rule could solve.
- Training a model on data that does not represent the real problem it needs to solve.

---

## 10. Best Practices

### 10.1 Industry standards

Start by asking whether a problem needs learning from data or whether a simple rule would work just as well. If a rule like orders above 50000 rupees need manual review solves the problem then you do not need a model.

### 10.2 Optimization techniques

Spend time understanding your data before jumping into training a model. Looking at a few rows and simple charts often reveals missing values or wrong entries that would mislead the model.

### 10.3 Performance recommendations

More data generally helps but quality matters more than quantity. A thousand correct examples beat a million examples with wrong labels.

---

## 11. Real Company Usage

### 11.1 Google

Gmail uses Machine Learning models to filter spam and phishing and Google Translate switched to neural machine translation in 2016.

### 11.2 OpenAI

ChatGPT runs on large language models. These are Machine Learning models trained on huge amounts of text and then refined with human feedback.

### 11.3 Meta

Meta uses Machine Learning to rank posts in Facebook and Instagram feeds and publishes explanations of how these ranking systems work.

### 11.4 Netflix

Netflix uses Machine Learning to power its recommendation system and even to choose which artwork to show for each title.

### 11.5 Amazon

Amazon published its item to item collaborative filtering approach for product recommendations back in 2003 and uses Machine Learning for demand forecasting.

### 11.6 Microsoft

Microsoft uses Machine Learning for Bing search ranking and for detecting spam and phishing in Outlook.

### 11.7 Production architecture

In production a trained model is deployed as part of a larger system receiving new data and returning predictions in real time or in batches.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a simple model that predicts a number from a small dataset you create yourself.

### 12.2 Step-by-step implementation

1. Create a small dataset with one input and one number to predict such as hours studied and test score.
2. Train a LinearRegression model on this dataset using scikit-learn.
3. Print model.coef_ and explain in one sentence what the model learned.
4. Make a prediction on a new unseen input and check whether it looks reasonable given the pattern in your data.

### 12.3 Production-ready approach

A production-ready approach always keeps some data aside that the model never sees during training and uses it to check whether the model actually works. The Train Validation Test Split topic in Module 2 covers this in depth.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is training a model with too little data leading to poor and unreliable predictions.

### 13.2 Debugging techniques

If predictions look wrong check the training data first. Poor data is the most common cause of a poor model.

### 13.3 Monitoring

Once deployed a model should be checked regularly to confirm it still makes good predictions on new real data.

### 13.4 Logging

Keep a record of what data a model was trained on. This makes problems much easier to trace later.

### 13.5 Security

Training data often contains sensitive information. Handle it with the same care as any other sensitive data.

### 13.6 Cost optimization

Training larger models on more data costs more time and compute. Balance this cost against how much accuracy you actually need.

---

## 14. Summary

### 14.1 Key takeaways

- Machine Learning teaches computers to find patterns in data instead of following hand-written rules.
- A model learns from training data then makes predictions on new data.
- It works best on problems too complex for simple rules given enough good data.

### 14.2 Important points to remember

- A model is only as good as the data it learns from.
- Training and prediction are two separate steps.
- This topic is the foundation for everything covered later in this course.

### 14.3 Quick revision

Machine Learning: teaching computers to find patterns in data and make predictions instead of relying on hand-written rules. The next lesson covers the Types of Machine Learning the main categories this whole field is organized around.

