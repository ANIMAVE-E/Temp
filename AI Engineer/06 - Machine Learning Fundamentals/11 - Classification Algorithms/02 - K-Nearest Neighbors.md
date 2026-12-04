# K-Nearest Neighbors

*AI Engineer › Machine Learning Fundamentals › Classification Algorithms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/k-nearest-neighbors

The previous lesson covered logistic regression a mathematical formula-based approach. This lesson covers K-Nearest Neighbors that classifies based purely on similarity to nearby examples.

![A new point classified by looking at its k closest neighbors and taking a majority vote](../images/k-nearest-neighbors/1785841974730-369433219.png)

*This is exactly what k nearest neighbors does: it classifies a point based on how its closest neighbors are labeled.*

---

## 1. Introduction

### 1.1 What is it?

K-Nearest Neighbors or KNN classifies a new data point by finding the K training points closest to it and letting them vote on the class. If K is 5 and four of the five nearest points are labelled spam then the new point is labelled spam with an estimated probability of 0.8. There are no learned weights and no equation. The stored training data itself is the model.

### 1.2 Why does it exist?

Logistic regression from the previous lesson draws one straight boundary through the data. Many real boundaries are curved or patchy. KNN makes no assumption about the shape of the boundary at all. It only trusts that points which sit close together in feature space usually share a label. This idea holds surprisingly often and KNN exists to use it directly.

### 1.3 Why should you learn it?

KNN is the clearest way to see how distance and feature scaling change a model's answers. It is a quick and honest baseline for small tabular datasets. The same nearest neighbor idea also powers modern vector search where a query embedding is matched against millions of stored embeddings. You will meet that again in the RAG and Vector Search part of this course.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A family moves into a new colony in Pune and wants to know which school bus route their house falls on. They ask the five nearest houses and four of them say Route B. They go with Route B. KNN makes a prediction exactly this way: it looks at the closest labelled examples and goes with the majority.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A telecom company wants to tag each new prepaid customer as likely to churn or likely to stay. It already has thousands of past customers labelled with what actually happened. KNN finds the past customers whose recharge amount and data usage and call minutes look most like the new customer and uses their outcomes as the prediction.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Many problems have no clean formula linking features to labels. KNN gives a working classifier without assuming one. It also comes with an explanation that business teams understand at once: here are the five most similar past customers and here is what happened to them.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| K | The number of nearest neighbors considered when voting |
| Distance metric | The mathematical way of measuring how close two points are |
| Euclidean distance | Square root of the sum of squared differences across all features (the default) |
| Manhattan distance | Sum of absolute differences across all features |
| Weighted voting | Closer neighbors get a bigger say than farther ones |
| Lazy learning | A model that stores training data and only computes at prediction time |

### 3.2 Fundamental principles

KNN has no real training phase. Calling fit only stores the training rows and optionally builds a search structure. All the work happens at prediction time. For each new point the model measures its distance to the stored points and picks the K nearest. With the default Euclidean distance the distance between two points is the square root of the sum of squared differences across every feature.

A small worked example makes this concrete. Suppose the new point has feature_1 equal to 2 and feature_2 equal to 2. Stored point P1 sits at 1 and 2 with class A. Stored point P2 sits at 3 and 3 with class A. Stored point P3 sits at 8 and 9 with class B. The distances are 1.0 for P1 and about 1.41 for P2 and about 9.22 for P3. With K equal to 1 or 2 the answer is A. The far away B point only joins the vote when K is 3.

![A new point to classify finding the K closest training points letting those neighbors vote on the class and the majority vote becoming the prediction](../images/k-nearest-neighbors/1785746555829-367259891.png)

*This voting process is the entire mechanism behind K-Nearest Neighbors classification.*

### 3.3 Important components

- K: the number of neighbors that vote. It is the main setting you tune.
- The distance metric: Euclidean by default in scikit-learn. Manhattan and cosine distance are common alternatives.
- The voting rule: weights uniform gives each neighbor one vote while weights distance gives closer neighbors a bigger say.
- The search method: brute force or a KD tree or a ball tree. With algorithm set to auto scikit-learn picks one for you.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Split the data into training and test sets.
> - Scale the features by fitting the scaler on the training data only since KNN relies directly on distance.
> - Choose K and a distance metric.
> - For each new point compute its distance to every stored training point.
> - Take the K closest points and let them vote on the class.
> - Tune K with cross-validation and report accuracy on the test set once at the end.

### 4.2 Internal processing

![Unscaled features causing distance to be unfairly skewed and scaled features causing distance to be fairly balanced](../images/k-nearest-neighbors/1785746557218-477587421.png)

*This is exactly why the feature scaling covered in Module 5 matters so critically for any distance-based algorithm like KNN.*

Distance treats every feature equally in its raw units. Suppose annual income runs from 2 lakh to 50 lakh rupees and age runs from 20 to 60. A gap of 10000 rupees in income would count far more than a gap of 30 years in age. StandardScaler from Module 5 puts every feature on a similar scale so each one gets a fair say in the distance.

The value of K controls how smooth the decision boundary is. K equal to 1 follows every quirk and noisy point in the training data and overfits. A very large K pulls in distant points from other classes and underfits. For two classes an odd K avoids tied votes. When a tie still happens scikit-learn picks the class that comes first in the model's classes_ list.

### 4.3 Data flow

At fit time the scaled training rows and their labels are stored in memory. At predict time each new row is scaled with the same fitted scaler and then compared against the stored rows. The labels of the K closest rows are counted and the class with the most votes is returned. predict_proba returns the vote shares. So if 2 of 3 neighbors vote for class 1 the probability for class 1 is 0.67.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A KNN system has three parts. A preprocessing step scales the features. A neighbor store keeps the training rows and can index them for faster search. A voting step turns the labels of the nearest rows into a class and a probability. All three run at prediction time. The diagram below contrasts this prediction time approach with the probability based Naive Bayes model covered in the next lesson.

![This lesson covering no real training phase deciding at prediction time with the next lesson covering a probability-based approach instead](../images/k-nearest-neighbors/1785746558923-546329699.png)

*KNN decides everything when a new prediction is requested. The next lesson introduces a model that reasons using probability instead.*

### 5.2 Component interaction

- KNN critically depends on the feature scaling covered in Module 5 since it is purely distance-based.
- It suffers when there are many features because distances between points become more and more similar in high dimensions. The dimensionality reduction techniques in Module 9 such as PCA help here.
- Naive Bayes covered next offers a genuinely different probability-based approach to classification.

### 5.3 Scalability considerations

Plain KNN compares each new point against every stored training row. For n training rows with d features that is roughly n times d operations per prediction. With one lakh rows and 50 features that is about five million operations for every single query. KD trees and ball trees can cut this a lot when there are only a few features. Their advantage fades as the number of features grows. KNN also keeps the whole training set in memory.

### 5.4 Where it fits in production

Production systems typically reserve exact KNN for small and medium datasets. When the data grows to millions of rows teams switch to approximate nearest neighbor indexes such as HNSW graphs or FAISS indexes. These return almost the same neighbors in a fraction of the time.

---

## 6. Examples

### 6.1 Beginner example

Classifying iris flowers into three species from four petal and sepal measurements. The iris dataset ships with scikit-learn so no download is needed.

```python
from sklearn.datasets import load_iris
from sklearn.model_selection import train_test_split
from sklearn.neighbors import KNeighborsClassifier
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

X, y = load_iris(return_X_y=True)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.3, random_state=42, stratify=y)

model = make_pipeline(StandardScaler(), KNeighborsClassifier(n_neighbors=5))
model.fit(X_train, y_train)

print("Test accuracy:", round(model.score(X_test, y_test), 3))
print("First five predictions:", model.predict(X_test[:5]))
print("First five true labels:", y_test[:5])

# Output:
# Test accuracy: 0.911
# First five predictions: [2 1 1 1 2]
# First five true labels: [2 1 2 1 2]
```

About 91 percent of the test flowers are classified correctly. In the first five rows the third flower is predicted as class 1 while it is really class 2. Its measurements sit close to the border between those two species so its nearest neighbors are mixed.

### 6.2 Intermediate example

Tuning K and the weighting scheme together with GridSearchCV on the breast cancer dataset that also ships with scikit-learn.

```python
from sklearn.datasets import load_breast_cancer
from sklearn.model_selection import GridSearchCV
from sklearn.neighbors import KNeighborsClassifier
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import StandardScaler

X, y = load_breast_cancer(return_X_y=True)

pipe = Pipeline([
    ("scale", StandardScaler()),
    ("knn", KNeighborsClassifier())
])

grid = GridSearchCV(
    pipe,
    param_grid={
        "knn__n_neighbors": [1, 3, 5, 7, 9, 11, 15, 21],
        "knn__weights": ["uniform", "distance"]
    },
    cv=5
)
grid.fit(X, y)

print("Best settings:", grid.best_params_)
print("Best cross-validated accuracy:", round(grid.best_score_, 3))
for k, score in zip(grid.cv_results_["param_knn__n_neighbors"][::2], grid.cv_results_["mean_test_score"][::2]):
    print(f"K={k:>2}  uniform accuracy={score:.3f}")

# Output:
# Best settings: {'knn__n_neighbors': 7, 'knn__weights': 'uniform'}
# Best cross-validated accuracy: 0.97
# K= 1  uniform accuracy=0.954
# K= 3  uniform accuracy=0.960
# K= 5  uniform accuracy=0.965
# K= 7  uniform accuracy=0.970
# K= 9  uniform accuracy=0.967
# K=11  uniform accuracy=0.965
# K=15  uniform accuracy=0.961
# K=21  uniform accuracy=0.956
```

Accuracy rises from K equal to 1 up to K equal to 7 and then slowly falls. K of 1 overfits to individual noisy points while K of 21 starts to blur the boundary. This rise and fall is the bias variance trade-off seen in a single table.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Recommendation and search systems use the same nearest neighbor idea on embeddings. A product or a song is turned into a vector and the system returns the items whose vectors sit closest to what the user liked. At that scale teams use approximate nearest neighbor indexes instead of the brute force search used by plain KNN.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that fits a K-Nearest Neighbors classifier and then predicts three brand new points.

```python
import pandas as pd
from sklearn.neighbors import KNeighborsClassifier
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

data = pd.DataFrame({
    "feature_1": [1, 2, 3, 8, 9, 10],
    "feature_2": [2, 1, 3, 9, 8, 10],
    "class": [0, 0, 0, 1, 1, 1]
})

X = data[["feature_1", "feature_2"]]
y = data["class"]

model = make_pipeline(StandardScaler(), KNeighborsClassifier(n_neighbors=3))
model.fit(X, y)

new_points = pd.DataFrame({"feature_1": [2, 9, 6], "feature_2": [2, 9, 5]})
print("Predictions:", model.predict(new_points))
print("Class probabilities:")
print(model.predict_proba(new_points))

distances, indices = model[-1].kneighbors(model[0].transform(new_points.iloc[[2]]))
print("Neighbours of the third point:", indices[0])

# Output:
# Predictions: [0 1 1]
# Class probabilities:
# [[1.         0.        ]
#  [0.         1.        ]
#  [0.33333333 0.66666667]]
# Neighbours of the third point: [2 4 3]
```

### 7.2 Code explanation

- make_pipeline chains StandardScaler and KNN so the exact same scaling is applied when predicting new points.
- n_neighbors=3 means each new point is classified by a vote among its three closest training points.
- The model predicts new points rather than the training rows. On training rows every point is its own nearest neighbor so the result would look better than it really is.
- predict_proba shows the vote shares. The third point at 6 and 5 sits between the two groups and gets two votes out of three for class 1.
- model[0] is the scaler and model[-1] is the KNN step. kneighbors returns the distances and row positions of the nearest training points which is useful for explaining a prediction.

### 7.3 Best coding practices

- Always scale features before applying KNN and keep the scaler and the model together in one Pipeline.
- Tune K using cross-validation since too small or too large a value can hurt performance.
- Prefer an odd K for two-class problems so the vote cannot end in a tie.
- Fit the scaler inside cross-validation through the Pipeline so test folds never leak into the scaling step.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn providing the standard KNeighborsClassifier implementation.
- StandardScaler from scikit-learn used as a preprocessing step alongside KNN.
- FAISS and hnswlib and Annoy for fast approximate nearest neighbor search on large collections of vectors.

### 8.2 Frameworks

scikit-learn Pipelines can bundle scaling and KNN together keeping the whole process consistent.

### 8.3 Tools

Approximate nearest neighbor libraries such as FAISS and Annoy and hnswlib scale the same similarity search to millions of vectors. Vector databases build on these index types and you will use them in the RAG lessons.

### 8.4 When to use each

Use KNN for smaller datasets where a simple intuitive similarity-based approach fits the problem well. The next lesson covers Naive Bayes a probability-based alternative approach.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Simple intuitive and easy to understand conceptually.
- Makes no assumptions about the underlying shape of the data.
- Handles any number of classes with no extra work.
- New labelled rows can be added without retraining since fitting only stores data.

### 9.2 Drawbacks

- Can become slow at prediction time on large datasets.
- Sensitive to feature scale and negatively affected by high dimensionality.
- Keeps the whole training set in memory so the model grows with the data.
- Irrelevant features hurt it badly because every feature adds noise to every distance.

### 9.3 Trade-offs

KNN is simple and makes no assumptions about data shape. But it trades away prediction speed and struggles in high-dimensional settings.

### 9.4 Common mistakes

- Forgetting to scale features before applying KNN.
- Choosing a K value without validating it using cross-validation.
- Measuring accuracy on the training rows where K equal to 1 always scores 100 percent.
- Fitting the scaler on the full dataset before splitting which leaks test information into training.

---

## 10. Best Practices

### 10.1 Industry standards

Always scale features before applying KNN since it relies entirely on distance calculations.

### 10.2 Optimization techniques

Use cross-validation to choose a well-validated value for K.

### 10.3 Performance recommendations

Consider dimensionality reduction covered in Module 9 if working with a high-dimensional dataset since KNN struggles there.

---

## 11. Real Company Usage

### 11.1 Google ScaNN

Google Research released ScaNN in 2020 as an open source library for fast vector similarity search. It finds approximate nearest neighbors among embeddings which is the KNN idea at very large scale.

### 11.2 OpenAI embeddings

OpenAI's embeddings documentation describes search and recommendation as ranking stored embeddings by how similar they are to a query embedding and it recommends cosine similarity for this. Retrieving the closest embeddings is a nearest neighbor lookup.

### 11.3 Meta FAISS

Facebook AI Research released FAISS in 2017. It is a widely used open source library for nearest neighbor search over dense vectors and supports both exact and approximate search on CPU and GPU.

### 11.4 Netflix Prize

During the Netflix Prize competition from 2006 to 2009 neighborhood models were part of the winning blend of models. These models predict a user's rating for a movie from the ratings of the most similar movies.

### 11.5 Amazon

Amazon described its item to item collaborative filtering in a 2003 paper in IEEE Internet Computing. It recommends products that are most similar to items a customer already bought or rated. Amazon OpenSearch Service also offers k-NN vector search as a managed feature.

### 11.6 Microsoft DiskANN

Microsoft Research published DiskANN as open source. It is a graph based approximate nearest neighbor index designed to search billions of vectors while keeping most of the data on SSD instead of RAM.

### 11.7 Production architecture

At this scale nobody runs brute force KNN. Systems build an approximate index once and then answer each query in milliseconds. Plain KNeighborsClassifier remains a good choice for small and medium tabular datasets where exact answers are cheap.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fit a KNN classifier on a real dataset and tune K using cross-validation.

### 12.2 Step-by-step implementation

1. Load a labeled classification dataset with numeric features.
2. Hold out a test set before doing anything else.
3. Build a Pipeline with StandardScaler and KNeighborsClassifier.
4. Use cross-validation on the training set to choose K and the weighting scheme.
5. Report the final accuracy on the test set once.

### 12.3 Production-ready approach

A production-ready approach saves the fitted scaler and chosen K value together applying both consistently to every new incoming record.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is training KNN on unscaled features causing distance calculations to be unfairly dominated by large-scale features.

### 13.2 Debugging techniques

If KNN predictions look poor check whether features were properly scaled before training. Then check for irrelevant features since dropping them often helps KNN more than any change to K. If results look too good check for duplicate rows shared between the training and test sets.

### 13.3 Monitoring

Monitor prediction latency in production since KNN's prediction time can grow as the training dataset grows.

### 13.4 Logging

Log the chosen K value and distance metric used for each model version for easier debugging later.

### 13.5 Security

A fitted KNN model contains every training row. Saving it with joblib or pickle stores the raw data inside the model file. If the training data holds personal details such as phone numbers or salaries then the model file must be protected like the database itself. Also only load pickle files from sources you trust since loading a pickle can run code.

### 13.6 Cost optimization

Consider approximate nearest-neighbor structures to control prediction cost as the training dataset grows large.

---

## 14. Summary

### 14.1 Key takeaways

- KNN classifies a new point by letting its closest neighbors vote.
- It requires properly scaled features since it relies entirely on distance.
- It can become slow at prediction time on very large datasets.

### 14.2 Important points to remember

- Always scale features before applying KNN.
- Tune K using cross-validation.
- Consider dimensionality reduction for high-dimensional data.

### 14.3 Quick revision

K-Nearest Neighbors classifies a new point based on a vote among its closest training examples a simple intuitive similarity-based approach. The next lesson covers Naive Bayes a probability-based alternative approach.

