# AI vs ML vs Deep Learning

*AI Engineer › Machine Learning Fundamentals › Introduction to Machine Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/ai-vs-ml-vs-deep-learning

The last six lessons covered what Machine Learning is and its four main types. This lesson zooms out. It places Machine Learning precisely within two often-confused terms: Artificial Intelligence and Deep Learning.

![Artificial intelligence containing machine learning that contains deep learning](../images/ai-vs-ml-vs-deep-learning/1785841361678-569642858.png)

*This nested relationship is exactly how these three terms relate: deep learning is a kind of machine learning and machine learning is a kind of artificial intelligence.*

---

## 1. Introduction

### 1.1 What is it?

Artificial Intelligence is the broad goal of building systems that perform tasks we would call intelligent if a person did them. Examples are planning a route or answering a question. Machine Learning is one major approach to that goal: the system learns patterns from data instead of following rules a programmer wrote by hand. Deep Learning is a specific kind of Machine Learning that uses neural networks with many layers.

### 1.2 Why does it exist?

These three terms get used loosely and interchangeably in news articles and product pitches. They actually describe three nested levels. Each inner level is a narrower and more specific version of the one around it. Knowing the levels lets you ask the right question about any system: does it learn from data at all and if so what kind of model does it use?

### 1.3 Why should you learn it?

This distinction clarifies exactly what this course covers and what it does not. This course focuses on classical Machine Learning not the many-layered networks used in Deep Learning.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> All squares are rectangles but not all rectangles are squares. In the same way all Deep Learning is Machine Learning and all Machine Learning is AI but not all AI is Machine Learning and not all Machine Learning is Deep Learning.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A company's marketing materials describe their product as using AI. A technical team member wants to clarify to stakeholders exactly what that means. Is it a simple rule-based system a classical model like the ones in this course or a deep neural network?

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without this clarity conversations about AI projects become confusing. The word "AI" alone could mean almost anything.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Artificial Intelligence | The broad field of building systems that behave intelligently |
| Machine Learning | A major approach within AI where systems learn patterns from data |
| Deep Learning | A specific kind of Machine Learning using many-layered neural networks |
| Rule-based system | An AI approach using hand-written logical rules not learning from data |

### 3.2 Fundamental principles

AI is not limited to Machine Learning. Older AI approaches such as expert systems and search programs count as AI but involve no learning from data at all. An expert system for loan approval might hold hundreds of if then rules written by bank officers. A route planner such as the classic A* search algorithm explores possible paths using a cost formula. Neither learns from examples. Both still behave intelligently within their narrow task.

![Hand-written rule-based systems compared against Machine Learning systems learning from data both falling under the broader AI umbrella](../images/ai-vs-ml-vs-deep-learning/1785736952960-345571619.png)

*AI includes approaches like classic rule-based systems that exist entirely outside of Machine Learning.*

### 3.3 Important components

- AI: the broadest category. It includes any system designed to behave intelligently whether it learns or not.
- Machine Learning: a subset of AI where systems learn from data. This is what this entire sub course covers.
- Deep Learning: a subset of Machine Learning that uses many layered neural networks. It is covered in the separate Deep Learning Fundamentals sub course.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Ask whether a system behaves intelligently at all. This places it somewhere under the broad AI umbrella.
> - Ask whether it learns from data rather than following fixed rules. This determines if it counts as Machine Learning.
> - If it learns from data ask whether it uses many-layered neural networks. This determines if it counts as Deep Learning specifically.
> - Use this framework to correctly place any system you encounter.

### 4.2 Internal processing

![This course having you engineer features yourself compared against Deep Learning having the network learn features itself](../images/ai-vs-ml-vs-deep-learning/1785736954406-9284155.png)

*The key difference between this course and Deep Learning is exactly where the useful features come from.*

### 4.3 Data flow

Both classical Machine Learning and Deep Learning process data to learn patterns. Deep Learning processes raw data through many layers without the manual feature engineering this course teaches.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This course covers classical Machine Learning. It does not cover Deep Learning's many-layered networks.

![This course covering classical Machine Learning with a separate advanced course covering Deep Learning](../images/ai-vs-ml-vs-deep-learning/1785736955747-405862599.png)

*This course sits entirely within the Machine Learning layer of this hierarchy.*

### 5.2 Component interaction

- Rule-based systems represent AI approaches entirely outside of Machine Learning.
- The algorithms in this sub course from Module 10 onward represent Machine Learning without deep many-layered networks.
- Deep Learning models represent the most specific of these three nested categories.

### 5.3 Scalability considerations

Moving inward from rule based AI to classical Machine Learning to Deep Learning generally needs more data and more computing power. A rule based system needs no training data at all. A classical model such as logistic regression can learn well from a few thousand rows on a laptop. A deep network for images usually needs tens of thousands of labelled images or more and often a GPU to train in reasonable time.

### 5.4 Where it fits in production

Real production systems often combine all three levels. They use rule-based logic for simple decisions Machine Learning for structured data and Deep Learning for complex unstructured data.

---

## 6. Examples

### 6.1 Beginner example

A loan approval expert system built from rules like "reject if monthly EMI is more than half of income" counts as AI but not Machine Learning. Every rule was written by a person and the system never changes its behaviour from data. A famous historical example is IBM's Deep Blue which beat world chess champion Garry Kasparov in 1997. It relied mainly on massive search and an evaluation function crafted with help from chess experts rather than on learning from data the way modern systems do.

### 6.2 Intermediate example

A random forest model counts as Machine Learning but not Deep Learning. It learns its splits from data yet it is built from decision trees not from layers of neurons. You will build random forests in Module 10 for regression and Module 11 for classification. Contrast this with a convolutional neural network that reads raw photos of crops to spot disease. That network learns its own features through many layers so it counts as Deep Learning.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Many real products combine all three levels. An e-commerce site might use simple rule-based logic for inventory checks classical Machine Learning for demand forecasting and Deep Learning for product image search.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example contrasting a rule-based approach with a classical Machine Learning approach on the same loan default problem. The rule uses a threshold a person picked. The model learns its own threshold from the data. Income is divided by 10000 so the numbers are on a small scale which helps logistic regression train smoothly.

```python
import numpy as np
from sklearn.linear_model import LogisticRegression

income = np.array([[25000], [40000], [90000], [110000], [30000], [95000], [33000], [52000]])
default = np.array([1, 0, 0, 0, 1, 0, 1, 1])

def rule_based_ai(income_value):
    return 1 if income_value < 35000 else 0

ml_model = LogisticRegression().fit(income / 10000, default)

for applicant_income in [28000, 50000, 100000]:
    rule_prediction = rule_based_ai(applicant_income)
    ml_prediction = ml_model.predict([[applicant_income / 10000]])[0]
    print(f"Income {applicant_income}: rule says {rule_prediction}, model says {ml_prediction}")

print("Threshold the model learned:", round(-ml_model.intercept_[0] / ml_model.coef_[0][0] * 10000))

# Output:
# Income 28000: rule says 1, model says 1
# Income 50000: rule says 0, model says 1
# Income 100000: rule says 0, model says 0
# Threshold the model learned: 54668
```

### 7.2 Code explanation

- rule_based_ai uses a fixed hand-written threshold of 35000. It counts as AI but not Machine Learning because nothing in it came from data.
- ml_model is logistic regression. It learns the boundary from the eight labelled examples. Because one applicant earning 52000 defaulted it places the boundary near 54668.
- For the 50000 applicant the two systems disagree. The rule was a guess while the model reflects the data it saw. With more and better data the learned boundary keeps improving while the rule only changes when a person edits it.
- Neither example uses a many-layered neural network so neither counts as Deep Learning.

### 7.3 Best coding practices

- Choose the simplest approach that genuinely solves your problem well.
- Do not assume every AI project needs Machine Learning or every Machine Learning project needs Deep Learning.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn: the primary library used throughout this sub course for classical Machine Learning.
- PyTorch: the main library for Deep Learning today and the one used in the separate Deep Learning and PyTorch sub courses. TensorFlow with Keras is the other widely used option.

### 8.2 Frameworks

Rule-based AI often needs no specialized library. Classical Machine Learning relies on libraries like scikit-learn. Deep Learning relies on specialized neural network frameworks.

### 8.3 Tools

Rule engines such as Drools let business teams maintain if then rules without touching model code. MLflow and similar tools track classical and deep models alike. Many real products blend all three approaches and pick the right level of complexity for each sub problem.

### 8.4 When to use each

Use rule-based AI for simple well-understood logic. Use classical Machine Learning the focus of this course for structured data problems. The next lesson covers the Machine Learning Workflow.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Understanding this hierarchy helps you choose the right level of complexity for a given problem.
- It prevents confusion when different teams use these terms loosely.

### 9.2 Drawbacks

- The boundaries between categories can feel blurry in edge cases.
- Marketing language often uses "AI" loosely obscuring what technique is actually being used.

### 9.3 Trade-offs

Each level trades simplicity for capability. Rule-based systems are simplest but least flexible. Deep Learning is most capable but also most complex and data-hungry.

### 9.4 Common mistakes

- Using "AI" "Machine Learning" and "Deep Learning" interchangeably when they describe different nested levels.
- Assuming every AI system must involve Deep Learning when much simpler approaches often work just as well.

---

## 10. Best Practices

### 10.1 Industry standards

When you describe a system to stakeholders name the actual technique. Say "a gradient boosting model trained on two years of transactions" rather than just "AI". This makes the cost and the data needs and the risks clear to everyone.

### 10.2 Optimization techniques

Match the technique to the problem. Avoid unnecessary Deep Learning complexity when this course's classical methods would work just as well.

### 10.3 Performance recommendations

Consider the full hierarchy when designing a system. Combining simpler and more complex techniques appropriately often outperforms using just one approach everywhere.

---

## 11. Real Company Usage

### 11.1 Google

Google's AlphaGo beat Go champion Lee Sedol in 2016 using deep neural networks combined with tree search and reinforcement learning. Google Search has also publicly described using the BERT language model since 2019 to understand queries. Both are Deep Learning inside the larger AI umbrella.

### 11.2 OpenAI

OpenAI's GPT models behind ChatGPT are large transformer neural networks trained on huge text datasets. They are a clear example of Deep Learning. Their behaviour is further shaped with reinforcement learning from human feedback.

### 11.3 Meta

Meta open sourced DLRM its Deep Learning Recommendation Model in 2019. It shows how deep networks rank content and ads using both numeric and categorical features. Meta also created PyTorch and moved it to the independent PyTorch Foundation in 2022.

### 11.4 Netflix

The 2009 Netflix Prize was won by a blend of many models with matrix factorisation at its core. Matrix factorisation is a classical technique. It is a well known reminder that classical Machine Learning on structured rating data can be very powerful.

### 11.5 Amazon

Amazon published its item to item collaborative filtering approach for product recommendations in 2003. This is classical Machine Learning on purchase data. Alexa speech recognition on the other hand relies on Deep Learning.

### 11.6 Microsoft

Excel's Flash Fill feature introduced in 2013 fills a column after you type a couple of examples. It came out of Microsoft Research work on program synthesis which searches for a small program that fits your examples. It is a neat case of practical AI that is not built on a neural network.

### 11.7 Production architecture

In a mature production environment teams deliberately choose the simplest effective approach for each sub-problem rather than defaulting to the most complex option everywhere.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build and compare a rule-based solution and a classical Machine Learning solution for the same simple problem.

### 12.2 Step-by-step implementation

1. Define a simple classification problem with an obvious hand-writable rule.
2. Implement this rule directly in code as your rule-based baseline.
3. Train a classical Machine Learning model on the same problem.
4. Compare both approaches' results and complexity.

### 12.3 Production-ready approach

A production-ready approach documents exactly which level of this hierarchy rule-based Machine Learning or Deep Learning was chosen for each component and why.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is defaulting to a complex approach for a problem simple enough for a rule-based solution adding unnecessary cost.

### 13.2 Debugging techniques

If a complex solution underperforms check whether a simpler rule-based or classical approach would actually work just as well.

### 13.3 Monitoring

Every level needs monitoring but what you watch differs. For a rule based system you check how often each rule fires. For a classical model you track input drift and accuracy against true labels when they arrive. For a deep model you also watch latency and GPU cost since each prediction is far heavier.

### 13.4 Logging

Log which level and which model version produced each decision. When a customer disputes a loan rejection you can then say whether a rule or a model made the call and reproduce it.

### 13.5 Security

Rule based systems are easy to audit since every rule is readable. Learned models can leak or memorise private training data and can be fooled by carefully crafted inputs. Large deep models are the most exposed to these risks and also the most valuable target for model theft.

### 13.6 Cost optimization

Choosing the simplest effective level of this hierarchy directly reduces computational and maintenance costs.

---

## 14. Summary

### 14.1 Key takeaways

- AI and Machine Learning and Deep Learning form a nested hierarchy.
- AI includes approaches like rule-based systems that are not Machine Learning at all.
- This sub course focuses on classical Machine Learning which sits inside Machine Learning but outside Deep Learning.

### 14.2 Important points to remember

- Not all AI involves learning from data.
- Not all Machine Learning is Deep Learning.
- Choose the simplest effective level of this hierarchy for a given problem.

### 14.3 Quick revision

AI and Machine Learning and Deep Learning form a nested hierarchy. AI is the broadest goal. Machine Learning is one approach to it that learns from data. Deep Learning is a specific kind of Machine Learning that uses many layered neural networks. The next lesson covers the Machine Learning Workflow: the practical process this sub course follows step by step.

