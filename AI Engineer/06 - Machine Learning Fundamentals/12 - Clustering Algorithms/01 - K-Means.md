# K-Means

*AI Engineer › Machine Learning Fundamentals › Clustering Algorithms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/k-means

The previous module covered predicting categories using labelled data. This module shifts to a different task. It groups data into clusters without any labels at all and it starts with K-Means.

![Unlabeled points assigned to the nearest of k centroids updated until clusters stabilize](../images/k-means/1785842033303-460872379.png)

*This is exactly what k means does: it assigns points to the nearest centroid and updates centroids until clusters settle.*

---

## 1. Introduction

### 1.1 What is it?

K-Means groups data into a chosen number K of clusters. Each cluster is represented by a centre point called a centroid. The algorithm repeats two steps. It assigns every point to its nearest centroid and then moves each centroid to the average of the points assigned to it. It stops when the assignments no longer change.

### 1.2 Why does it exist?

Most real data has no labels. A shop has purchase histories but nobody has tagged each customer as a bargain hunter or a loyal regular. K-Means exists to find such natural groups automatically so that people can study them and act on them.

### 1.3 Why should you learn it?

K-Means is the most widely used clustering algorithm and the easiest to reason about. Its ideas of centroids and distance and within cluster spread appear again in Gaussian Mixture Models later in this module and in vector search indexes used in AI engineering.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Sorting a mixed pile of fruit into groups based purely on similarity like size and color without anyone telling you the fruit names in advance mirrors exactly what K-Means does with unlabeled data.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An online grocery app in Bengaluru has lakhs of customers and wants to send different offers to different kinds of shoppers. Nobody knows the segments in advance. K-Means groups customers by annual spend and visit frequency and return rate. The marketing team then looks at each group's averages and names them for example high value regulars or occasional bargain buyers.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> With two features you could eyeball groups on a chart. With ten features and a million customers you cannot. K-Means gives a fast and repeatable way to split such data into a fixed number of groups.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Cluster | A group of data points that are similar to each other |
| Centroid | The centre of a cluster calculated as the mean of its points |
| K | The number of clusters you choose before running the algorithm |
| Inertia | The sum of squared distances from each point to its own centroid. Also called within cluster sum of squares (WCSS) |
| k-means++ | A smart way to pick starting centroids that are spread out. It is scikit-learn's default |
| Silhouette score | A score from -1 to 1 that measures how well each point fits its own cluster compared with the nearest other cluster |

### 3.2 Fundamental principles

K-Means tries to make inertia as small as possible. Inertia is the total of the squared distances between each point and the centroid of its cluster. The assignment step can only lower inertia and the update step can only lower it too. So the algorithm always converges. But it converges to a local minimum which depends on the starting centroids. This is why it is run several times from different starts and the run with the lowest inertia is kept.

![Placing K random cluster centers assigning each point to its closest center moving each center to its group average and repeating until centers stop moving](../images/k-means/1785747479155-593452363.png)

*This iterative refinement process is exactly how K-Means gradually discovers meaningful clusters in the data.*

### 3.3 Important components

- K which is the number of clusters set before running.
- Centroids which are the mean points of each cluster.
- Euclidean distance which decides the nearest centroid for every point.
- Inertia which is the objective K-Means minimises.
- The initialisation method (k-means++ by default) and the number of restarts n_init.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Scale your features because K-Means relies directly on distances.
> - Choose a value for K.
> - Pick K starting centroids. k-means++ picks the first one at random and then favours points far from the centroids already chosen.
> - Assign each point to its nearest centroid.
> - Move each centroid to the mean of its assigned points.
> - Repeat steps 4 and 5 until assignments stop changing or max_iter is reached.

### 4.2 Internal processing

Here is a tiny run by hand. Six points on a line: 1 2 3 10 11 12 with K = 2 and starting centroids 1 and 2.

- Assign: 1 goes to centroid 1. The points 2 3 10 11 12 are all closer to centroid 2.
- Update: centroid 1 stays at 1. Centroid 2 moves to (2 + 3 + 10 + 11 + 12) / 5 = 7.6.
- Assign again: 1 2 3 are now closer to 1 than to 7.6. The points 10 11 12 go to 7.6.
- Update: centroid 1 moves to 2 and centroid 2 moves to 11.
- Assign again: nothing changes so the algorithm stops. Inertia = 1 + 0 + 1 + 1 + 0 + 1 = 4.

Notice that the bad start (both centroids inside the left group) was fixed in two rounds here. On real data a bad start can leave two centroids sharing one true group while another group gets none. That is the problem k-means++ and multiple restarts solve.

![Too few clusters making groups too broad and too many clusters making groups too narrow together requiring choosing the right number of clusters](../images/k-means/1785747480605-472605627.png)

*Choosing the right value for K is one of the most important and sometimes trickiest decisions when using K-Means.*

### 4.3 Data flow

Scaled feature values pass through repeated rounds of assignment and centroid updates until they converge. The fitted model stores the final centroids. A new point is assigned to the nearest centroid using the same scaler that was used in training.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers a fast popular center-based clustering approach. The next lesson covers a tree-based clustering approach instead called Hierarchical Clustering.

![This lesson covering a fast popular center-based approach with the next lesson covering a tree-based approach instead](../images/k-means/1785747481974-588234720.png)

*K-Means represents one major clustering strategy. The next lesson introduces a genuinely different way of organizing groups.*

### 5.2 Component interaction

- K-Means depends on the feature scaling covered in Module 5 because it is purely distance based. A salary column in rupees would otherwise drown out a visits column.
- In very high dimensions distances become less meaningful. Reducing dimensions first with PCA from Module 9 often gives cleaner clusters.
- Hierarchical Clustering covered next builds a tree of clusters and does not need K fixed in advance.

### 5.3 Scalability considerations

Each iteration costs roughly n × K × d distance calculations for n points and d features. This is fast enough for millions of rows. For even bigger data MiniBatchKMeans updates centroids from small random batches and is much faster with slightly higher inertia. Apache Spark MLlib and FAISS provide distributed and GPU versions.

### 5.4 Where it fits in production

Production systems use K-Means for customer segmentation and grouping documents by their embeddings and image colour quantisation. It is also used inside vector databases to split embeddings into groups so a search only scans the nearest groups.

---

## 6. Examples

### 6.1 Beginner example

Group nine customers into three segments by annual spend and visits per month.

```python
import pandas as pd
from sklearn.cluster import KMeans
from sklearn.preprocessing import StandardScaler

data = pd.DataFrame({
    "annual_spend": [2000, 2500, 2200, 15000, 16000, 14500, 40000, 42000, 39000],
    "visits_per_month": [1, 2, 1, 6, 5, 7, 2, 3, 2],
})

scaler = StandardScaler()
scaled = scaler.fit_transform(data)

model = KMeans(n_clusters=3, random_state=42)
data["segment"] = model.fit_predict(scaled)

print(data)
print("Centres in original units:")
print(pd.DataFrame(scaler.inverse_transform(model.cluster_centers_), columns=["annual_spend", "visits_per_month"]).round(1))
print("Inertia:", round(model.inertia_, 3))
```

Output:

```text
   annual_spend  visits_per_month  segment
0          2000                 1        2
1          2500                 2        2
2          2200                 1        2
3         15000                 6        0
4         16000                 5        0
5         14500                 7        0
6         40000                 2        1
7         42000                 3        1
8         39000                 2        1
Centres in original units:
   annual_spend  visits_per_month
0       15166.7               6.0
1       40333.3               2.3
2        2233.3               1.3
Inertia: 0.782
```

The cluster numbers 0 1 2 are just names. They carry no order and can change between runs. inverse_transform turns the scaled centroids back into rupees and visits so you can describe each segment. Inertia is measured in scaled units.

### 6.2 Intermediate example

Use the elbow method and the silhouette score together to choose K. The data has four true groups.

```python
from sklearn.cluster import KMeans
from sklearn.datasets import make_blobs
from sklearn.metrics import silhouette_score

X, _ = make_blobs(n_samples=600, centers=4, cluster_std=1.0, random_state=7)

for k in range(2, 8):
    model = KMeans(n_clusters=k, n_init=10, random_state=0).fit(X)
    print(f"k={k}  inertia={model.inertia_:8.1f}  silhouette={silhouette_score(X, model.labels_):.3f}")
```

Output:

```text
k=2  inertia= 18363.1  silhouette=0.588
k=3  inertia=  5241.2  silhouette=0.762
k=4  inertia=  1127.4  silhouette=0.811
k=5  inertia=  1019.9  silhouette=0.680
k=6  inertia=   921.1  silhouette=0.577
k=7  inertia=   813.9  silhouette=0.446
```

Inertia always falls as K grows so the lowest inertia is never the answer. Look for the elbow where the fall suddenly slows. Here it drops sharply up to K = 4 and only a little after that. The silhouette score is highest at K = 4 too. Both point to four clusters.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Retail and e-commerce teams commonly run K-Means on RFM features (recency and frequency and monetary value) to create customer segments such as frequent big spenders and occasional bargain shoppers. Each segment then gets different offers and messages.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete segmentation example on 600 synthetic customers. It uses a Pipeline so the scaler and the model are saved and applied together.

```python
import numpy as np
import pandas as pd
from sklearn.cluster import KMeans
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.metrics import silhouette_score

rng = np.random.default_rng(42)
groups = [
    (300, 3000, 1.5, 0.30),
    (200, 18000, 6.0, 0.10),
    (100, 60000, 3.0, 0.05),
]
rows = []
for size, spend, visits, return_rate in groups:
    rows.append(pd.DataFrame({
        "annual_spend": rng.normal(spend, spend * 0.2, size).round(),
        "visits_per_month": rng.normal(visits, 1.0, size).clip(0.5).round(1),
        "return_rate": rng.normal(return_rate, 0.04, size).clip(0, 1).round(2),
    }))
customers = pd.concat(rows, ignore_index=True)

pipeline = make_pipeline(StandardScaler(), KMeans(n_clusters=3, n_init=10, random_state=0))
customers["segment"] = pipeline.fit_predict(customers)

scaled = pipeline[:-1].transform(customers.drop(columns="segment"))
print("Silhouette:", round(silhouette_score(scaled, customers["segment"]), 3))
print(customers.groupby("segment").agg(
    customers=("annual_spend", "size"),
    avg_spend=("annual_spend", "mean"),
    avg_visits=("visits_per_month", "mean"),
    avg_return_rate=("return_rate", "mean"),
).round(2))

new_customer = pd.DataFrame({"annual_spend": [52000], "visits_per_month": [2.5], "return_rate": [0.04]})
print("New customer segment:", pipeline.predict(new_customer)[0])
```

Output:

```text
Silhouette: 0.696
         customers  avg_spend  avg_visits  avg_return_rate
segment                                                   
0              200   18285.46        5.95             0.10
1              300    2975.37        1.58             0.30
2              100   57041.76        2.96             0.05
New customer segment: 2
```

K-Means recovered the three groups that were generated: 300 low spenders who return many orders and 200 frequent mid spenders and 100 high spenders. The new customer spending ₹52000 a year is placed in the high spender segment.

### 7.2 Code explanation

- make_pipeline(StandardScaler(), KMeans(...)) scales and clusters in one object so new data is always scaled the same way.
- n_clusters=3 asks for exactly three groups.
- n_init=10 runs K-Means ten times from different k-means++ starts and keeps the lowest inertia. In current scikit-learn the default n_init='auto' does only one run with k-means++.
- random_state makes the result repeatable.
- groupby on the segment column turns cluster numbers into readable profiles. This is the step that makes clusters useful to a business team.
- pipeline.predict assigns a new customer to the nearest centroid.

### 7.3 Best coding practices

- Always scale features before applying K-Means.
- Use the elbow method and the silhouette score to choose K and then check the profiles make business sense.
- Set random_state and n_init so results are repeatable.
- Remove or cap extreme outliers first because a single huge value can pull a centroid towards it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn provides KMeans and MiniBatchKMeans and silhouette_score.
- FAISS from Meta provides very fast K-Means on CPU and GPU through faiss.Kmeans.
- Apache Spark MLlib provides distributed KMeans for data spread across a cluster.

### 8.2 Frameworks

scikit-learn Pipelines can bundle scaling and K-Means together keeping the whole process consistent.

### 8.3 Tools

Plot clusters with matplotlib or seaborn. With many features reduce them to two dimensions first using PCA from Module 9 and colour points by cluster.

### 8.4 When to use each

Use K-Means as a fast popular starting point for discovering natural groupings in unlabeled data. The next lesson covers Hierarchical Clustering a tree-based alternative approach.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Fast and scales well to large datasets.
- Simple and easy to explain to non technical teams.
- Centroids give a natural summary of each cluster.
- New points can be assigned quickly with predict.

### 9.2 Drawbacks

- Requires choosing K in advance which is not always obvious.
- Assumes clusters are roughly round and of similar spread. It fails on long or curved shapes.
- Sensitive to outliers because centroids are means.
- Every point is forced into some cluster even if it is noise.
- Works only with numeric features and Euclidean distance.

### 9.3 Trade-offs

K-Means is fast and simple. But it trades away flexibility for clusters with unusual shapes or very different sizes.

### 9.4 Common mistakes

- Forgetting to scale features before applying K-Means.
- Choosing K arbitrarily without the elbow method or silhouette score.
- Treating cluster numbers as meaningful or comparing them across separate runs.
- Feeding one-hot encoded categories with many columns and expecting sensible distances.

---

## 10. Best Practices

### 10.1 Industry standards

Always scale features before applying K-Means since it relies entirely on distance calculations.

### 10.2 Optimization techniques

Use the elbow method or silhouette score to choose a well-justified value for K.

### 10.3 Performance recommendations

Run K-Means several times from different starts (n_init) to avoid a poor local minimum. Use MiniBatchKMeans when the data has millions of rows.

---

## 11. Real Company Usage

### 11.1 Bell Labs origin

Stuart Lloyd at Bell Labs described the assign and update procedure in 1957 for signal quantisation. It was published in 1982 and the standard K-Means algorithm is still called Lloyd's algorithm.

### 11.2 Meta FAISS

Meta's open source FAISS library uses K-Means to train its IVF vector indexes. Embeddings are clustered and a search only scans the clusters nearest to the query. FAISS also exposes K-Means directly as faiss.Kmeans.

### 11.3 Apache Spark MLlib

Spark MLlib includes a distributed KMeans that uses the parallel k-means|| initialisation. Teams use it to cluster data that does not fit on one machine.

### 11.4 scikit-learn

scikit-learn's KMeans with k-means++ initialisation is the default choice for clustering in Python and is what most data science teams use day to day.

### 11.5 Production architecture

Production systems save the fitted scaler and K-Means model together and retrain on a schedule as new data arrives. Because cluster numbers can change between retrains teams map new clusters to old segment names by matching the closest centroids.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply K-Means to a real dataset and use the elbow method to choose a reasonable value for K.

### 12.2 Step-by-step implementation

1. Load a dataset with several numeric features such as an online retail or mall customers dataset.
2. Scale the features with StandardScaler.
3. Run K-Means for K from 2 to 10 and plot inertia (the elbow chart) and the silhouette score.
4. Choose a final K and profile each cluster with groupby averages.
5. Give each cluster a short business name and suggest one action for it.

### 12.3 Production-ready approach

A production-ready approach saves the fitted scaler and K-Means model together periodically retraining as new data patterns emerge.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is training K-Means on unscaled features causing distance calculations to be unfairly dominated by large-scale features.

### 13.2 Debugging techniques

If clusters look strange check scaling first. Then look at cluster sizes. A cluster with only a handful of points is often a group of outliers. Plot the data in two PCA dimensions coloured by cluster to see whether the groups really are round.

### 13.3 Monitoring

Monitor cluster sizes and centers over time since natural groupings can shift as underlying data evolves.

### 13.4 Logging

Log the chosen K value and resulting cluster centers for each model version for easier debugging later.

### 13.5 Security

Be careful that clusters based on sensitive personal attributes are not used in ways that could be discriminatory.

### 13.6 Cost optimization

K-Means is cheap. Most cost comes from very large n or K. Use MiniBatchKMeans or fit on a random sample and then predict for all rows.

---

## 14. Summary

### 14.1 Key takeaways

- K-Means groups unlabeled data into a chosen number of clusters based on similarity.
- It works by repeatedly assigning points to their nearest center and updating those centers.
- Choosing the right value for K is a key sometimes tricky decision.

### 14.2 Important points to remember

- Always scale features before applying K-Means.
- Use the elbow method and silhouette score to choose K.
- K-Means assumes roughly round clusters of similar spread and is pulled by outliers.

### 14.3 Quick revision

K-Means groups unlabeled data into clusters by repeatedly assigning points to their nearest center and updating those centers until they stabilize. The next lesson covers Hierarchical Clustering a tree-based alternative approach.

