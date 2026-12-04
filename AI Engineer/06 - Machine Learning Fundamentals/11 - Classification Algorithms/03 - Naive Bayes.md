# Naive Bayes

*AI Engineer › Machine Learning Fundamentals › Classification Algorithms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/naive-bayes

The previous lesson covered K-Nearest Neighbors deciding everything at prediction time. This lesson covers Naive Bayes a fast probability-based approach to classification.

![Features assumed independent combined through Bayes theorem into a posterior probability per class](../images/naive-bayes/1785841976862-504652146.png)

*This is exactly what naive Bayes does: it assumes features are independent and combines them through Bayes theorem.*

---

## 1. Introduction

### 1.1 What is it?

Naive Bayes classifies data by calculating the probability of each possible class given the observed features and then picking the most probable class. It uses Bayes theorem together with one simplifying assumption: once you know the class every feature is independent of every other feature. That assumption is what makes it naive and also what makes it fast.

### 1.2 Why does it exist?

Calculating the exact probability of a class given many interacting features would need a huge amount of data because every combination of feature values would have to be seen. Naive Bayes breaks the problem into small pieces. It only needs to learn how common each class is and how likely each feature value is inside each class. These pieces can be counted from modest amounts of data.

### 1.3 Why should you learn it?

Naive Bayes remains a popular fast and surprisingly effective choice for many classification problems especially text. It trains in one pass over the data and works well even with a few hundred labelled examples. It is also the best place to see Bayes theorem from the Statistics and Probability lessons turn into a working model.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Judging whether an email is spam by separately checking for a few suspicious words like "free" or "urgent" then combining those individual clues together mirrors exactly how Naive Bayes reasons about classification.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A small company that sends SMS alerts wants to flag incoming customer replies as spam or genuine. It has only a few thousand labelled messages and needs predictions in microseconds on cheap hardware. Naive Bayes fits this well: it trains in seconds and every prediction is just a sum of a few stored numbers.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Text gives you thousands of word features and often only a few thousand labelled examples. Many models overfit or train slowly in that setting. Naive Bayes copes well because it learns one simple count based estimate per word per class instead of modelling how words interact.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Bayes theorem | A mathematical rule for updating probability based on new evidence |
| Independence assumption | Treating features as unrelated to each other once the class is known |
| Prior probability | How common a class is before considering any specific features |
| Likelihood | How probable a feature value is inside a given class |
| Posterior probability | The probability of a class after seeing the features |
| Laplace smoothing | Adding a small count to every feature so unseen words do not get zero probability |

### 3.2 Fundamental principles

Bayes theorem says the posterior probability of a class is proportional to its prior multiplied by the likelihood of the features. Naive Bayes assumes the features are conditionally independent given the class. So the likelihood of all features becomes the product of each feature's likelihood. In short P(class given x1 to xn) is proportional to P(class) times P(x1 given class) times P(x2 given class) and so on. The assumption is rarely perfectly true but the class with the highest score is often still the right one.

![Assuming every feature is independent of the others a simplification that is rarely true but still working surprisingly well](../images/naive-bayes/1785746642970-871927104.png)

*This surprising practical effectiveness despite an imperfect assumption is exactly why Naive Bayes remains so popular.*

### 3.3 Important components

- Bayes theorem the mathematical foundation behind the entire technique.
- Prior probabilities describing how common each class is overall.
- Feature likelihoods describing how likely each feature value is within each class.
- A smoothing parameter called alpha in scikit-learn that stops any likelihood from being exactly zero.
- A variant that matches the feature type: GaussianNB for continuous values and MultinomialNB for counts and BernoulliNB for yes or no features and ComplementNB for imbalanced text.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Calculate the prior probability of each class from the training data.
> - Calculate the likelihood of each feature value within each class adding a small smoothing count.
> - For a new example add up the log prior and the log likelihoods of its features for each class.
> - Predict whichever class has the highest total score.

### 4.2 Internal processing

![The probability of the word free given spam the probability of the word win given spam and the probability of the word urgent given spam all being combined together](../images/naive-bayes/1785746644471-274547059.png)

*This combination of individual feature probabilities is exactly how Naive Bayes arrives at a final classification.*

Two practical details make this work. The first is smoothing. If the word lottery never appeared in genuine training messages its likelihood in that class would be zero and one word would wipe out every other clue. Laplace smoothing adds alpha usually 1 to every count so no likelihood is ever exactly zero.

The second is working in logs. Multiplying hundreds of small probabilities quickly gives numbers too small for a computer to store. So the model adds log probabilities instead of multiplying probabilities. The class with the highest log score is the same class that would have the highest product.

### 4.3 Data flow

At training time the model counts. It stores one prior per class and one likelihood per feature per class. For GaussianNB it stores a mean and a variance per feature per class instead. At prediction time it looks up the stored numbers for the features present in the new example and adds their logs. Converting the scores back with the softmax style normalisation gives predict_proba.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A Naive Bayes system is mostly a lookup table. A vectorizer turns raw input such as text into features. The fitted model holds priors and per class likelihoods. Scoring a new example is a handful of additions so the same model can serve thousands of requests per second on a single CPU core. The diagram below contrasts this probability based reasoning with the geometric approach of the next lesson.

![This lesson covering fast probability-based classification with the next lesson covering margin-based classification instead](../images/naive-bayes/1785746645901-961610727.png)

*Naive Bayes reasons through probability. The next lesson introduces a genuinely different geometric way of thinking about classification.*

### 5.2 Component interaction

- Naive Bayes is a direct application of the Bayes theorem and conditional probability lessons in the Statistics and Probability part of this course.
- It remains a particularly popular choice for the text features covered in Module 4.
- Support Vector Machine covered next offers a fundamentally different geometric approach to classification.

### 5.3 Scalability considerations

Naive Bayes is extremely fast to train and predict with. Training is a single pass that counts values so the cost grows linearly with the number of rows and features. MultinomialNB and BernoulliNB and GaussianNB also support partial_fit so the model can learn from data that arrives in batches and does not fit in memory.

### 5.4 Where it fits in production

Naive Bayes is a common first model for text classification and a standard baseline that more complex models must beat. Open source spam filters still include a Bayesian component. Large email providers today combine many signals and much larger models so Naive Bayes is usually one part of the picture rather than the whole system.

---

## 6. Examples

### 6.1 Beginner example

Working through Naive Bayes by hand on four tiny messages and checking that the hand calculation matches scikit-learn exactly.

```python
import numpy as np
from sklearn.feature_extraction.text import CountVectorizer
from sklearn.naive_bayes import MultinomialNB

messages = ["free money", "free offer now", "team meeting", "meeting notes"]
labels = np.array([1, 1, 0, 0])

vectorizer = CountVectorizer()
X = vectorizer.fit_transform(messages).toarray()
vocab = vectorizer.get_feature_names_out()
print("Vocabulary:", list(vocab))

alpha = 1.0
prior = np.array([np.mean(labels == c) for c in [0, 1]])
counts = np.array([X[labels == c].sum(axis=0) for c in [0, 1]])
likelihood = (counts + alpha) / (counts.sum(axis=1, keepdims=True) + alpha * len(vocab))

new = vectorizer.transform(["free meeting"]).toarray()[0]
log_score = np.log(prior) + (new * np.log(likelihood)).sum(axis=1)
by_hand = np.exp(log_score - log_score.max())
by_hand = by_hand / by_hand.sum()

model = MultinomialNB(alpha=alpha).fit(X, labels)
print("By hand  P(not spam), P(spam):", by_hand.round(4))
print("sklearn  P(not spam), P(spam):", model.predict_proba([new])[0].round(4))

# Output:
# Vocabulary: ['free', 'meeting', 'money', 'notes', 'now', 'offer', 'team']
# By hand  P(not spam), P(spam): [0.5434 0.4566]
# sklearn  P(not spam), P(spam): [0.5434 0.4566]
```

The new message free meeting contains one spam word and one genuine word. The priors are equal and each word appears twice inside its own class so the two classes end up close. Not spam wins slightly because the spam messages contain five words in total against four for genuine ones. After smoothing P(free given spam) is 3 out of 12 while P(meeting given not spam) is 3 out of 11.

### 6.2 Intermediate example

Comparing GaussianNB against logistic regression on the breast cancer dataset which ships with scikit-learn. Its 30 numeric features are measurements of cell nuclei.

```python
from sklearn.datasets import load_breast_cancer
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import cross_val_score
from sklearn.naive_bayes import GaussianNB
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

X, y = load_breast_cancer(return_X_y=True)

models = {
    "GaussianNB": GaussianNB(),
    "LogisticRegression": make_pipeline(StandardScaler(), LogisticRegression(max_iter=1000))
}

for name, model in models.items():
    scores = cross_val_score(model, X, y, cv=5)
    print(f"{name:<20} mean accuracy={scores.mean():.3f}")

# Output:
# GaussianNB           mean accuracy=0.939
# LogisticRegression   mean accuracy=0.981
```

Logistic regression wins here and the reason is instructive. Features such as mean radius and mean perimeter and mean area are almost perfectly correlated. Naive Bayes counts that same evidence three times as if it were independent. Logistic regression learns weights that account for the overlap. On text with many weakly related words the gap is usually much smaller.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Bayesian spam filtering became popular in the early 2000s. Open source mail filters such as Apache SpamAssassin and the Mozilla Thunderbird junk mail filter include a Bayesian classifier that learns from the messages each user marks as spam.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that fits a Naive Bayes spam classifier and scores two new messages it has never seen.

```python
import pandas as pd
from sklearn.feature_extraction.text import CountVectorizer
from sklearn.naive_bayes import MultinomialNB
from sklearn.pipeline import make_pipeline

data = pd.DataFrame({
    "message": [
        "win free money now",
        "meeting scheduled for tomorrow",
        "urgent free offer",
        "project update attached",
        "claim your free prize now",
        "lunch with the team tomorrow"
    ],
    "is_spam": [1, 0, 1, 0, 1, 0]
})

model = make_pipeline(CountVectorizer(), MultinomialNB(alpha=1.0))
model.fit(data["message"], data["is_spam"])

new_messages = ["free prize waiting", "project meeting tomorrow"]
print("Predictions:", model.predict(new_messages))
print("Spam probability:", model.predict_proba(new_messages)[:, 1].round(3))

# Output:
# Predictions: [1 0]
# Spam probability: [0.889 0.077]
```

### 7.2 Code explanation

- CountVectorizer converts raw text into numeric word count features.
- MultinomialNB is the Naive Bayes variant suited to word count data like this.
- make_pipeline keeps the vectorizer and the model together so new messages are converted with the same vocabulary.
- alpha=1.0 is Laplace smoothing. A word seen in only one class still gets a small non zero probability in the other class.
- The new message free prize waiting scores 0.889 for spam because free and prize appear only in spam messages. The word waiting is not in the vocabulary so it is simply ignored.

### 7.3 Best coding practices

- Choose the right Naive Bayes variant like Multinomial for counts or Gaussian for continuous features.
- Keep the vectorizer and the model in one Pipeline.
- Tune alpha with cross-validation instead of always using 1.0.
- Treat the predicted probabilities as a ranking signal. Naive Bayes probabilities are often pushed too close to 0 or 1 so calibrate them before using them as real risk numbers.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing GaussianNB MultinomialNB BernoulliNB ComplementNB and CategoricalNB.
- CountVectorizer and TfidfVectorizer commonly paired with Naive Bayes for text classification.
- CalibratedClassifierCV from scikit-learn for turning Naive Bayes scores into better calibrated probabilities.

### 8.2 Frameworks

scikit-learn Pipelines can bundle text vectorization and Naive Bayes together keeping the whole process consistent.

### 8.3 Tools

The text feature techniques covered in Module 4 such as word counts and TF-IDF prepare raw text for Naive Bayes. Simple cleaning such as lowercasing and removing very rare words often helps more than any change to the model.

### 8.4 When to use each

Use Naive Bayes specifically for fast effective text classification or as a quick baseline for other problems. The next lesson covers Support Vector Machine a margin-based alternative approach.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Extremely fast to train and predict with even on large datasets.
- Particularly effective for text classification problems.
- Works reasonably well with small training sets.
- Can learn incrementally with partial_fit as new data arrives.

### 9.2 Drawbacks

- Its independence assumption is rarely perfectly true in real data.
- Can be outperformed by more sophisticated algorithms when features are strongly correlated.
- Its predicted probabilities are often poorly calibrated even when its class predictions are good.
- GaussianNB assumes each feature follows a bell curve within each class which may not hold.

### 9.3 Trade-offs

Naive Bayes offers excellent speed and simplicity. But it trades away the ability to properly account for genuine relationships between correlated features.

### 9.4 Common mistakes

- Choosing the wrong Naive Bayes variant for the actual feature type being used.
- Assuming Naive Bayes will always underperform due to its independence assumption when it often performs surprisingly well.
- Setting alpha to zero so a single unseen word drives a class probability to zero.
- Reading its probabilities as exact risk values without calibration.

---

## 10. Best Practices

### 10.1 Industry standards

Choose the Naive Bayes variant that matches your actual feature type like Multinomial for word counts.

### 10.2 Optimization techniques

Use Naive Bayes as a fast baseline before trying heavier text models. Tune alpha and compare MultinomialNB with ComplementNB when classes are imbalanced.

### 10.3 Performance recommendations

Combine Naive Bayes with good text preprocessing from Module 4. Removing extremely rare and extremely common words shrinks the vocabulary and usually improves results.

---

## 11. Real Company Usage

### 11.1 Microsoft Research

In 1998 researchers from Stanford and Microsoft Research published A Bayesian Approach to Filtering Junk E-Mail. It showed that a Naive Bayes classifier trained on words and a few hand made features could filter junk email well.

### 11.2 Paul Graham's A Plan for Spam

Paul Graham's 2002 essay A Plan for Spam popularised Bayesian spam filtering. It described scoring each email by combining the spam probabilities of its individual words and led to many open source filters.

### 11.3 Apache SpamAssassin

Apache SpamAssassin an open source mail filter used by many mail servers includes a Bayes plugin. It learns word statistics from messages marked as spam or ham and adds its score to the other rules.

### 11.4 Mozilla Thunderbird

The junk mail filter in Mozilla Thunderbird is an adaptive Bayesian filter. Every time a user marks a message as junk or not junk the filter updates its word statistics for that user.

### 11.5 Gmail today

Modern providers use far larger models. In 2019 Google said that TensorFlow based models helped Gmail block about 100 million extra spam messages every day. Naive Bayes is now the classic baseline for this task rather than the whole system.

### 11.6 scikit-learn

The scikit-learn documentation includes a text classification example on the 20 newsgroups dataset that benchmarks ComplementNB against other classifiers. It is a good reference for how Naive Bayes compares on real text.

### 11.7 Production architecture

A typical production setup trains Naive Bayes per user or per tenant because training is so cheap. It runs as a fast first score that is combined with other signals such as sender reputation and links in the message.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fit a Naive Bayes classifier on a real text classification dataset.

### 12.2 Step-by-step implementation

1. Load a dataset of short text messages with a spam or not-spam label.
2. Split it into training and test sets with stratify so both keep the same spam ratio.
3. Build a Pipeline with CountVectorizer and MultinomialNB.
4. Tune alpha with cross-validation on the training set.
5. Evaluate precision and recall on the held-out test set since missing spam and blocking genuine mail have different costs.

### 12.3 Production-ready approach

A production-ready approach saves the fitted vectorizer and Naive Bayes model together applying both consistently to every new incoming message.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is using GaussianNB on count-based text data when MultinomialNB would be the correct appropriate variant.

### 13.2 Debugging techniques

If Naive Bayes performs unexpectedly poorly check that the chosen variant matches the actual type of the input features.

### 13.3 Monitoring

Monitor classification performance over time since language patterns like spam techniques can evolve.

### 13.4 Logging

Log the fitted vectorizer vocabulary and model parameters for each model version for easier debugging later.

### 13.5 Security

Spammers attack Bayesian filters on purpose. A known trick called a good word attack adds many innocent words to a spam message so that their ham probabilities outweigh the spammy words. Retrain often on fresh data and combine the Naive Bayes score with other signals so one trick cannot defeat the filter.

### 13.6 Cost optimization

Naive Bayes remains one of the cheapest classification algorithms to train and run in production. A model for a vocabulary of fifty thousand words is just a small table of numbers per class so it fits easily in memory and needs no GPU.

---

## 14. Summary

### 14.1 Key takeaways

- Naive Bayes classifies using probability assuming features are independent.
- It is extremely fast and particularly effective for text classification.
- Its independence assumption is rarely perfectly true but often works well anyway.

### 14.2 Important points to remember

- Choose the right variant for your specific feature type.
- It excels at text classification problems.
- It remains a fast effective baseline despite its simplifying assumption.

### 14.3 Quick revision

Naive Bayes classifies using probability theory assuming features are independent and remains a fast effective choice especially for text classification. The next lesson covers Support Vector Machine a margin-based alternative approach.

