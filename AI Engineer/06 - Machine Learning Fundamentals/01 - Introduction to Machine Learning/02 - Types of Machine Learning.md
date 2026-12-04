# Types of Machine Learning

*AI Engineer › Machine Learning Fundamentals › Introduction to Machine Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/types-of-machine-learning

The previous lesson explained that Machine Learning learns patterns from data. But there is more than one way to learn. This lesson introduces the main types each covered in its own lesson right after this one.

![Machine learning branching into supervised unsupervised and reinforcement learning](../images/types-of-machine-learning/1785841353029-703754368.png)

*Supervised and unsupervised and reinforcement learning are the three big branches. Semi-supervised learning which this lesson also covers sits between the first two by mixing labeled and unlabeled data.*

---

## 1. Introduction

### 1.1 What is it?

Machine Learning is usually grouped into four main types: supervised and unsupervised and semi-supervised and reinforcement learning. Each one fits a different kind of problem and a different kind of data. The question that separates them is simple: what feedback does the model get while it learns?

### 1.2 Why does it exist?

Not every problem comes with labeled answers. Not every problem has a clear reward signal. These different types exist because real-world data comes in many different shapes. A bank has past loans with known outcomes. A new app has user activity but no labels. A game playing program has no dataset at all only a score.

### 1.3 Why should you learn it?

Picking the right type is the first real decision in any Machine Learning project. Get this wrong and every step after it becomes harder than it needs to be.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A teacher grading essays with an answer key is like supervised learning. A teacher sorting unlabeled photos into groups by similarity is like unsupervised learning. A dog learning tricks through treats is like reinforcement learning.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A retailer has years of past sales data with known outcomes. That fits supervised learning well. The same retailer might also want to group customers by behavior with no predefined categories. That fits unsupervised learning instead.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without knowing these types a team might try to force labeled-data techniques onto a problem that has no labels at all wasting significant time before realizing the mismatch.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Supervised learning | Learning from data that already has the correct answers attached |
| Unsupervised learning | Finding patterns in data with no correct answers given |
| Semi-supervised learning | Learning from a mix of labeled and unlabeled data |
| Reinforcement learning | Learning through trial and error guided by rewards |

### 3.2 Fundamental principles

The type of data you have largely decides which type of learning fits your problem. Labeled data points toward supervised learning. Unlabeled data points toward unsupervised learning. A few labels plus a lot of unlabeled data points toward semi-supervised learning. An agent that acts and gets rewards points toward reinforcement learning.

You will also hear the term self-supervised learning. Here the labels are created from the data itself. A language model hides the next word in a sentence and learns to predict it so no person has to label anything. This is how models like GPT are pretrained. It is usually treated as a special case of unsupervised learning and you will meet it again in the deep learning and LLM parts of this course.

![Supervised learning from labeled examples unsupervised learning finding patterns with no labels semi-supervised learning as a mix of both and reinforcement learning through trial and reward four main types](../images/types-of-machine-learning/1785736524938-535158144.png)

*These four categories organize almost every Machine Learning problem you will encounter.*

### 3.3 Important components

- Labeled data. Data where the correct answer is already known.
- Unlabeled data. Data with no correct answer attached.
- A reward signal. Feedback used specifically in reinforcement learning.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Look at your data. Check whether it has correct answers attached.
> - If every example has a label consider supervised learning.
> - If no examples have labels consider unsupervised learning.
> - If only a small part is labeled and labeling more is costly consider semi-supervised learning.
> - If your problem involves an agent taking actions and getting feedback over time consider reinforcement learning.

### 4.2 Internal processing

![Labeled data where every example has a known answer compared against unlabeled data with no answers given the data you have decides which type fits](../images/types-of-machine-learning/1785736526560-231201430.png)

*The shape of your available data is usually the clearest signal for which learning type actually fits your problem.*

### 4.3 Data flow

Supervised learning needs both inputs and correct answers during training. Unsupervised learning only needs inputs. Reinforcement learning needs an environment that responds with rewards.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson is an overview. Each type gets its own dedicated lesson right after this one.

![This lesson giving an overview of all four types the next four lessons giving one deep dive per type and Modules 10 through 15 covering the actual algorithms for each type](../images/types-of-machine-learning/1785736528060-510342978.png)

*This roadmap shows exactly where each type gets covered in more depth throughout this course.*

### 5.2 Component interaction

- Supervised learning connects directly to the regression and classification algorithms in Modules 10 and 11.
- Unsupervised learning connects to dimensionality reduction in Module 9 and clustering in Module 12 and anomaly detection in Module 14.
- Semi-supervised learning reuses the supervised algorithms from Modules 10 and 11 with extra unlabeled data.
- Reinforcement learning is a separate branch. It gets one conceptual lesson in this module and no algorithm module of its own in this course.

### 5.3 Scalability considerations

Supervised learning needs labeled data that can be expensive to collect. Unsupervised learning avoids this cost but the results can be harder to interpret.

### 5.4 Where it fits in production

Most production systems rely mainly on supervised learning since labeled outcomes are usually available from past business activity.

---

## 6. Examples

### 6.1 Beginner example

Predicting house prices from past sales data is supervised learning since every past sale has a known price.

### 6.2 Intermediate example

Grouping customers by purchase behavior with no predefined categories is unsupervised learning.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> DeepMind's AlphaGo Zero learned to play Go entirely by playing against itself and beat the earlier AlphaGo version that had defeated world champion Lee Sedol. There was no dataset of correct moves. The only feedback was winning or losing each game which makes it reinforcement learning.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example comparing a supervised approach and an unsupervised approach on the same data.

```python
import numpy as np
from sklearn.linear_model import LogisticRegression
from sklearn.cluster import KMeans

X = np.array([[25000, 2], [40000, 1], [90000, 5], [110000, 6], [30000, 2], [95000, 5]])
y_labels = np.array([0, 0, 1, 1, 0, 1])

supervised_model = LogisticRegression()
supervised_model.fit(X, y_labels)
print("Supervised prediction for a new point:", supervised_model.predict([[60000, 3]]))

unsupervised_model = KMeans(n_clusters=2, random_state=1, n_init=10)
unsupervised_model.fit(X)
print("Unsupervised cluster assignments:", unsupervised_model.labels_)
```

### 7.2 Code explanation

- y_labels gives the supervised model known correct answers to learn from. Here 1 means a premium customer and 0 means a regular one.
- LogisticRegression uses these labels directly previewing the classification algorithms covered in Module 11.
- KMeans finds groups in the same data with no labels at all previewing the clustering algorithms covered in Module 12.
- The cluster numbers 0 and 1 are just names chosen by KMeans. They do not mean the same thing as the labels 0 and 1.

Output: the supervised model prints [0] for the new customer with income 60000 and 3 purchases. KMeans prints [1 1 0 0 1 0]. It put the three lower income customers in one group and the three higher income customers in the other without ever seeing the labels. Your cluster numbers may be swapped on another library version but the grouping stays the same.

### 7.3 Best coding practices

- Check whether your data has labels before choosing an algorithm.
- Do not force a supervised technique onto data that has no labels.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn supports supervised and unsupervised and some semi-supervised algorithms in one consistent fit and predict interface.
- Gymnasium provides standard practice environments for reinforcement learning and Stable-Baselines3 provides ready made reinforcement learning algorithms.

### 8.2 Frameworks

Supervised and unsupervised learning share most of the same tools. Reinforcement learning generally needs its own specialized frameworks.

### 8.3 Tools

Data labeling tools such as Label Studio are essential for supervised learning since they turn raw data into the labeled examples this approach needs.

### 8.4 When to use each

Use this lesson to identify which type fits your problem before choosing a specific algorithm. The next lesson covers Supervised Learning in depth.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Having four distinct types means almost any data situation has a fitting approach.
- Knowing these types early prevents wasted effort on a mismatched technique.

### 9.2 Drawbacks

- Some real problems do not fit cleanly into just one type.
- Reinforcement learning in particular requires a very different setup than the other three types.

### 9.3 Trade-offs

Supervised learning trades the cost of labeling data for more predictable easier-to-evaluate results compared to the other types.

### 9.4 Common mistakes

- Assuming every problem needs supervised learning even when no labels are available.
- Not recognizing when a problem is actually a mix of labeled and unlabeled data better suited to semi-supervised learning.

---

## 10. Best Practices

### 10.1 Industry standards

Identify your learning type before choosing a specific algorithm. This single decision shapes the rest of your project.

### 10.2 Optimization techniques

If labeling all your data is too expensive consider semi-supervised learning as a middle ground.

### 10.3 Performance recommendations

Supervised learning is generally the most predictable starting point when labeled data is available.

---

## 11. Real Company Usage

### 11.1 Google

Gmail spam filtering is a classic supervised problem while DeepMind which is part of Google used reinforcement learning for AlphaGo.

### 11.2 OpenAI

OpenAI's InstructGPT paper describes three stages: self-supervised pretraining on text and then supervised fine-tuning on human written answers and then reinforcement learning from human feedback.

### 11.3 Meta

Meta AI's SEER model learned image features from about a billion unlabeled Instagram images without any human labels.

### 11.4 Netflix

Netflix has written about using contextual bandits which are a simple form of reinforcement learning to choose the artwork shown for each title.

### 11.5 Amazon

Amazon researchers built DeepAR a supervised forecasting model trained on past sales to predict future demand.

### 11.6 Microsoft

Microsoft Research maintains Vowpal Wabbit an open source library widely used for contextual bandit problems alongside supervised learning.

### 11.7 Production architecture

Most production systems rely mainly on supervised learning with unsupervised learning supporting exploratory analysis alongside it.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Classify five real-world problems into the four types covered in this lesson.

### 12.2 Step-by-step implementation

1. List five different problems you find interesting.
2. For each one decide whether it is supervised unsupervised semi-supervised or reinforcement learning.
3. Explain your reasoning for each choice.
4. Identify what kind of data each problem would actually need.

### 12.3 Production-ready approach

A production-ready approach documents the learning type chosen for a project clearly so the whole team understands the setup from the start.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is trying to evaluate an unsupervised model using metrics designed for supervised learning. Accuracy needs correct answers to compare against and clustering has none. Clustering uses different checks covered in Module 12.

### 13.2 Debugging techniques

If a model performs poorly from the start double check that the chosen learning type actually matches the shape of your available data.

### 13.3 Monitoring

Supervised models are generally easier to monitor since their predictions can be compared against known outcomes over time.

### 13.4 Logging

Document which learning type a project uses. This helps anyone new to the project understand the setup quickly.

### 13.5 Security

Labeled data can carry sensitive information tied to real outcomes. Handle it carefully.

### 13.6 Cost optimization

Labeling data for supervised learning is often the most expensive part of a project. Weigh this cost against unsupervised alternatives where possible.

---

## 14. Summary

### 14.1 Key takeaways

- Machine Learning has four main types: supervised unsupervised semi-supervised and reinforcement.
- The shape of your data usually points to the right type.
- Choosing the right type is the first real decision in any project.

### 14.2 Important points to remember

- Supervised learning needs labeled data. Unsupervised learning does not.
- Reinforcement learning needs an environment with rewards not a fixed dataset.
- Some problems genuinely need a mix of types.

### 14.3 Quick revision

The four types of Machine Learning are supervised unsupervised semi-supervised and reinforcement learning each suited to a different shape of data. The next lesson covers Supervised Learning in depth the most common starting point for real projects.

