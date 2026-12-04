# Semi-Supervised Learning

*AI Engineer › Machine Learning Fundamentals › Introduction to Machine Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/semi-supervised-learning

Supervised learning needs every example labeled. Unsupervised learning needs no labels at all. Semi-supervised learning sits in between using a small labeled set alongside a much larger unlabeled one.

![A small labeled dataset and a large unlabeled dataset combined into one training process](../images/semi-supervised-learning/1785841358150-434813003.png)

*This is exactly what semi-supervised learning does: it combines a small amount of labeled data with a much larger pool of unlabeled data.*

---

## 1. Introduction

### 1.1 What is it?

Semi-supervised learning trains a model using a small amount of labeled data together with a much larger amount of unlabeled data.

### 1.2 Why does it exist?

Labeling data is often expensive and slow. A doctor may need several minutes to label one X-ray and a legal expert may need longer for one contract. Semi-supervised learning exists to get much of the benefit of full labeling while labeling only a fraction of the data.

### 1.3 Why should you learn it?

This approach is common whenever labeling is costly which is a real constraint in many practical projects. The same idea of a model learning from its own predictions also appears later in deep learning and LLM training.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A teacher grades a few sample essays in detail then uses that understanding to quickly judge the rest without grading each one from scratch. Semi-supervised learning works the same way using a small labeled sample to guide understanding of much more unlabeled data.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A company has millions of product photos but can only afford to label a few thousand of them. Semi-supervised learning lets them train a useful model without labeling every single photo.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without semi-supervised learning a team facing high labeling costs would have to choose between an expensive fully labeled dataset or a fully unsupervised approach with no labels to guide it at all.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Labeled subset | The small portion of data with known correct answers |
| Unlabeled pool | The much larger portion of data with no labels |
| Pseudo-label | A label that the model predicts for an unlabeled example and then trains on |
| Confidence threshold | The minimum predicted probability needed before a pseudo-label is trusted |
| Self-training | Repeating train then pseudo-label then retrain until no new confident labels appear |

### 3.2 Fundamental principles

A small set of labeled examples gives the model a starting understanding. The much larger unlabeled set then helps refine that understanding. This works only when the unlabeled data follows the same pattern as the labeled data. If similar inputs usually share the same label then a confident guess on an unlabeled point is likely to be right.

![A small set of labeled examples and a much larger set of unlabeled examples combined to train one model](../images/semi-supervised-learning/1785736782227-11895608.png)

*This combination of a small labeled set and a large unlabeled set is the defining feature of semi-supervised learning.*

### 3.3 Important components

- A small labeled dataset giving the model its initial guidance.
- A large unlabeled dataset giving the model additional pattern information.
- A technique for combining the two during training.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Label a small representative sample of your data.
> - Train an initial model on just this labeled sample.
> - Use the model to predict labels for the unlabeled data.
> - Keep only the confident predictions as pseudo-labels.
> - Retrain on the original labels plus the pseudo-labels and repeat while new confident labels keep appearing.

### 4.2 Internal processing

![Labeling every example being expensive so labeling just a few and using the rest unlabeled gets nearly the accuracy of full labeling](../images/semi-supervised-learning/1785736783763-794416472.png)

*This is the core value proposition of semi-supervised learning: most of the benefit a fraction of the labeling cost.*

### 4.3 Data flow

Labeled data flows in first to build an initial understanding. Unlabeled data flows in afterward to refine and expand that understanding.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson introduces the general concept. The idea comes back later in this course wherever labeling cost is a real concern.

![Module 1 covering the general concept with later modules covering specific techniques where relevant](../images/semi-supervised-learning/1785736785084-657749102.png)

*This concept resurfaces later in this course whenever a technique benefits from combining labeled and unlabeled data.*

### 5.2 Component interaction

- The small labeled subset uses the same supervised algorithms covered in Modules 10 and 11.
- The unlabeled pool can draw on unsupervised techniques from Module 12.
- The two combine into a single refined training process.

### 5.3 Scalability considerations

Semi-supervised learning scales well to very large unlabeled datasets since only a small fraction needs actual labeling effort.

### 5.4 Where it fits in production

Semi-supervised approaches are common in production systems where new unlabeled data arrives constantly but labeling capacity stays limited.

---

## 6. Examples

### 6.1 Beginner example

Labeling 100 out of 10000 customer reviews as positive or negative then using both the labeled and unlabeled reviews together to train a model.

### 6.2 Intermediate example

Self-training repeats pseudo-labeling in rounds. scikit-learn has this built in as SelfTrainingClassifier. You mark unlabeled rows with the label -1 and it handles the loop and the confidence threshold for you.

```python
import numpy as np
from sklearn.linear_model import LogisticRegression
from sklearn.semi_supervised import SelfTrainingClassifier

monthly_spend_k = np.array([[2], [3], [18], [20], [1], [4], [10], [12], [17], [22]])
bought_premium = np.array([0, 0, 1, 1, -1, -1, -1, -1, -1, -1])

model = SelfTrainingClassifier(LogisticRegression(), threshold=0.9)
model.fit(monthly_spend_k, bought_premium)

print("Labels after self-training:", model.transduction_)
print("Prediction for 15k spend:", model.predict([[15]])[0])
```

Output: the labels after self-training are [ 0  0  1  1  0  0 -1 -1  1  1] and the prediction for a 15 thousand rupee spend is 1. The -1 entries are the two customers near the boundary that never reached 90 percent confidence so they stayed unlabeled.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Medical imaging teams often use semi-supervised learning since labeling scans needs expert radiologist time that is expensive and limited while raw scans are far more plentiful. A few hundred carefully labeled scans plus thousands of unlabeled ones can train a screening model that would otherwise need a much larger labeling budget.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of simple pseudo-labeling. Each value is a customer's monthly spend in thousands of rupees and the label says whether they bought the premium plan. Only four customers were labeled by a person.

```python
import numpy as np
from sklearn.linear_model import LogisticRegression

monthly_spend_k = np.array([[2], [3], [18], [20]])
bought_premium = np.array([0, 0, 1, 1])

unlabeled_spend_k = np.array([[1], [4], [10], [12], [17], [22]])

initial_model = LogisticRegression()
initial_model.fit(monthly_spend_k, bought_premium)

confidence = initial_model.predict_proba(unlabeled_spend_k).max(axis=1)
pseudo_labels = initial_model.predict(unlabeled_spend_k)
keep = confidence >= 0.9

print("Pseudo-labels:", pseudo_labels)
print("Confidence:", confidence.round(2))
print("Kept as training data:", unlabeled_spend_k[keep].ravel())

combined_X = np.vstack([monthly_spend_k, unlabeled_spend_k[keep]])
combined_y = np.concatenate([bought_premium, pseudo_labels[keep]])

final_model = LogisticRegression()
final_model.fit(combined_X, combined_y)
print("Final model trained on", len(combined_X), "examples, only", len(monthly_spend_k), "labeled by a person")
```

### 7.2 Code explanation

- initial_model trains on just the four labeled customers first.
- predict_proba gives the model's confidence for each unlabeled customer.
- keep selects only predictions with at least 90 percent confidence. The spends of 10 and 12 thousand are too close to the boundary so they are left out.
- final_model then trains on the labeled data plus the confident pseudo-labels.

Output: the pseudo-labels are [0 0 0 1 1 1] with confidence [0.99 0.97 0.58 0.66 0.96 1.  ]. Only the spends 1 and 4 and 17 and 22 are kept so the final model trains on 8 examples with only 4 labeled by a person.

### 7.3 Best coding practices

- Check pseudo-label quality carefully. Bad initial guesses can reinforce their own mistakes.
- Use a confidence threshold rather than trusting every prediction.
- Use semi-supervised learning when labeling cost is a real constraint.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn includes SelfTrainingClassifier and LabelPropagation and LabelSpreading in sklearn.semi_supervised.
- Deep learning methods such as FixMatch and Noisy Student apply the same pseudo-labeling idea to images and are available in open source PyTorch code.

### 8.2 Frameworks

Semi-supervised techniques often wrap a standard supervised algorithm. SelfTrainingClassifier for example accepts any classifier that has a predict_proba method.

### 8.3 Tools

Labeling platforms such as Label Studio support pre-labeling where a model suggests labels and a person only corrects them. This is a human checked version of pseudo-labeling.

### 8.4 When to use each

Use semi-supervised learning when labeling all your data is too costly but you have some labeled examples to start with. The next lesson covers Reinforcement Learning the fourth and most different type.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Significantly reduces labeling cost compared to full supervised learning.
- Often achieves accuracy close to a fully labeled approach.

### 9.2 Drawbacks

- Poor initial labels can lead to poor pseudo-labels compounding errors.
- More complex to set up correctly than plain supervised or unsupervised learning.

### 9.3 Trade-offs

Semi-supervised learning trades some accuracy compared to full labeling for a significant reduction in labeling cost and effort.

### 9.4 Common mistakes

- Trusting pseudo-labels too heavily without checking their quality.
- Using too small an initial labeled set giving the model a weak starting point.

---

## 10. Best Practices

### 10.1 Industry standards

Ensure your initial labeled sample is representative of the full dataset before relying on pseudo-labeling.

### 10.2 Optimization techniques

Check pseudo-label confidence and consider only trusting the most confident predictions.

### 10.3 Performance recommendations

Start with a reasonably sized labeled sample rather than the absolute minimum to give the initial model a solid foundation.

---

## 11. Real Company Usage

### 11.1 Google

Google Research's Noisy Student method trained a teacher model on labeled ImageNet images and used it to pseudo-label about 300 million unlabeled images. The student model trained on both reached better accuracy than the teacher.

### 11.2 OpenAI

OpenAI trained Whisper its speech recognition model on 680000 hours of audio with transcripts collected from the web. These labels are noisy rather than checked by hand which is called weak supervision a close cousin of semi-supervised learning.

### 11.3 Meta

Facebook AI trained image models on billions of Instagram photos using hashtags as weak labels instead of paying people to label them.

### 11.4 Netflix

Streaming and media companies have far more content than they can tag by hand so models trained on a smaller tagged set often suggest tags for the rest.

### 11.5 Amazon

Amazon's Alexa team published work on training speech recognition with about a million hours of audio where most of the transcripts came from a teacher model rather than people.

### 11.6 Microsoft

Large companies with big unlabeled datasets including Microsoft commonly combine a small human labeled set with model generated labels to cut labeling cost.

### 11.7 Production architecture

In a mature production pipeline semi-supervised learning helps teams scale labeling effort efficiently as data volume grows.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a simple pseudo-labeling pipeline and compare it against a model trained on labeled data alone.

### 12.2 Step-by-step implementation

1. Create a small labeled dataset and a larger unlabeled dataset from the same underlying pattern.
2. Train an initial model on the labeled data only.
3. Generate pseudo-labels with a confidence threshold and train a final model on the combined dataset.
4. Compare both models on a held-out test set that has real labels.

### 12.3 Production-ready approach

A production-ready approach monitors pseudo-label quality carefully since errors here can quietly degrade the final model over time.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is trusting low-confidence pseudo-labels just as much as the original labeled data. In the example above keeping the 0.58 confidence guess for 10 thousand rupees would add a likely wrong label to training.

### 13.2 Debugging techniques

If the final model performs worse than the initial one check whether the pseudo-labels introduced more noise than useful signal.

### 13.3 Monitoring

Track the accuracy of pseudo-labels over time by periodically checking a sample against real labels.

### 13.4 Logging

Log which examples were originally labeled versus pseudo-labeled keeping this distinction clear for future debugging.

### 13.5 Security

Handle both labeled and unlabeled data with the same care since unlabeled data can still be sensitive.

### 13.6 Cost optimization

Semi-supervised learning directly reduces labeling costs one of its main practical benefits.

---

## 14. Summary

### 14.1 Key takeaways

- Semi-supervised learning combines a small labeled set with a much larger unlabeled set.
- It significantly reduces labeling cost while often keeping accuracy close to full supervision.
- Pseudo-labeling is a common technique for this approach.

### 14.2 Important points to remember

- Pseudo-label quality directly affects final model quality.
- A representative initial labeled sample matters a great deal.
- This approach is most valuable when labeling is genuinely expensive.

### 14.3 Quick revision

Semi-supervised learning combines a small labeled set with a larger unlabeled set reducing labeling cost while keeping most of the accuracy. The next lesson covers Reinforcement Learning the fourth and most different type of Machine Learning.

