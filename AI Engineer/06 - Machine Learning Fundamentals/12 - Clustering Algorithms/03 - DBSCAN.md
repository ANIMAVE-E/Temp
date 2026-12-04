# DBSCAN

*AI Engineer › Machine Learning Fundamentals › Clustering Algorithms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/dbscan

The previous lesson covered Hierarchical Clustering which needs no upfront choice of K. This lesson covers DBSCAN. It defines clusters as dense regions of points rather than groups around a centre.

![A dense region of points grouped into a cluster while a sparse isolated point is marked as noise](../images/dbscan/1785842036900-528479157.png)

*This is exactly what DBSCAN does: it groups dense regions into clusters and marks isolated points as noise.*

---

## 1. Introduction

### 1.1 What is it?

DBSCAN is short for Density-Based Spatial Clustering of Applications with Noise. It was published by Martin Ester and colleagues in 1996. It groups together points that are densely packed and marks points that sit alone in sparse areas as noise. Noise points get the label -1 and do not belong to any cluster.

### 1.2 Why does it exist?

K-Means assumes clusters are roughly round and needs K in advance. It also forces every point into some cluster even if the point is an outlier. DBSCAN finds clusters of any shape and works out the number of clusters by itself and leaves outliers out.

### 1.3 Why should you learn it?

Real data such as GPS locations or sensor readings often has curved or stretched clusters and a sprinkle of junk points. DBSCAN handles both. Its idea of core points and density also forms the base for HDBSCAN and for several anomaly detection methods you will meet in Module 14.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Identifying crowds at a concert by looking for areas where people are densely packed together while ignoring a few scattered individuals standing far apart mirrors exactly how DBSCAN identifies clusters.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A food delivery company in Bengaluru wants to find order hotspots to decide where to place dark kitchens and rider waiting points. Hotspots follow roads and neighbourhoods so they are not neat circles and there are scattered one off orders across the city. DBSCAN finds the dense hotspots of any shape and leaves the scattered orders out as noise.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> K-Means would split a curved hotspot into pieces or pull a far away outlier into the nearest cluster and shift its centre. A method that understands density is needed whenever clusters are irregular or outliers should stay unassigned.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| eps (epsilon) | The radius of the neighbourhood around each point |
| min_samples | How many points (including the point itself) must lie within eps for a point to be a core point |
| Core point | A point with at least min_samples points within distance eps |
| Border point | A point that is not core but lies within eps of a core point. It joins that core point's cluster |
| Noise point | A point that is neither core nor border. It gets the label -1 |
| Density reachable | Two points are in the same cluster if you can walk between them through a chain of core points each within eps of the next |

### 3.2 Fundamental principles

DBSCAN looks at the neighbourhood of radius eps around every point. Core points are where the data is dense. Neighbouring core points link together and their clusters grow outwards through each other. Border points sit at the edge of a cluster. Everything else is noise. Because clusters grow through chains of nearby points a cluster can bend and stretch into any shape.

![A dense region of points forming a cluster and sparse isolated points being labeled as noise](../images/dbscan/1785747664854-744720563.png)

*This willingness to label some points as noise rather than forcing everything into a cluster is a genuinely useful feature of DBSCAN.*

### 3.3 Important components

- eps which sets the neighbourhood radius.
- min_samples which sets how many neighbours make a region dense.
- A distance metric such as Euclidean or haversine for latitude and longitude.
- Core and border and noise labels that decide how each point is treated.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Scale your features because density is measured with distances.
> - Choose min_samples. A common start is twice the number of features and at least 4 or 5.
> - Choose eps using a k-distance plot.
> - Find all core points. Pick an unvisited core point and start a new cluster.
> - Add every point within eps of it. If an added point is also core add its neighbours too. Keep going until the cluster stops growing.
> - Repeat from the next unvisited core point. Points never added to any cluster are noise.

### 4.2 Internal processing

Here is a small example by hand with eps = 1.5 and min_samples = 3 on points on a line: 1 2 3 4 8 9 20.

- Point 1 has neighbours 1 and 2 within 1.5. That is only 2 points so 1 is not core.
- Points 2 and 3 each have 3 points within 1.5 so they are core. Point 4 has only 3 and 4 so it is not core.
- Starting from core point 2 the cluster takes 1 2 3. Core point 3 then adds 4. Points 1 and 4 are border points of cluster 0.
- Points 8 and 9 have only each other within 1.5 so neither is core. They are noise even though they are close to each other.
- Point 20 has no neighbours and is noise.

If min_samples were 2 then 8 and 9 would become core points and form a second cluster. This shows how strongly the two parameters decide what counts as a cluster.

![K-Means assuming round clusters and DBSCAN handling any shape of cluster comparing cluster shape assumptions](../images/dbscan/1785747667168-283314498.png)

*This flexibility with cluster shape is one of DBSCAN's most valuable practical advantages over K-Means.*

### 4.3 Data flow

Scaled feature values go into a neighbour search (a KD tree or ball tree) that finds all points within eps of each point. Core points are marked and connected into clusters and border points are attached and the rest are labelled -1. DBSCAN in scikit-learn has no predict method for new data. To label new points you rerun it or assign each new point to the cluster of its nearest core point within eps.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers density with two fixed parameters eps and min_samples. The next lesson covers Mean Shift which also follows density but in a different way. It moves points uphill towards the densest spots and needs only a bandwidth.

![This lesson covering density with fixed parameters with the next lesson covering density that adapts automatically](../images/dbscan/1785747668883-254737343.png)

*DBSCAN requires manually chosen density parameters. The next lesson introduces a technique that adapts more automatically.*

### 5.2 Component interaction

- DBSCAN needs the same feature scaling as K-Means and Hierarchical Clustering.
- Single linkage from the previous lesson is closely related. DBSCAN is like single linkage that ignores sparse points and cuts the tree at eps.
- Its noise label connects to the anomaly detection methods in Module 14 such as Local Outlier Factor which also measures local density.
- Mean Shift covered next is another density based method that does not need the number of clusters.

### 5.3 Scalability considerations

With a tree based neighbour search DBSCAN is fast on low dimensional data and handles hundreds of thousands of points. Memory can grow quickly when eps is large because scikit-learn stores every point's neighbour list. In high dimensions neighbour search slows down and distances become less meaningful. For millions of points GPU versions such as RAPIDS cuML DBSCAN are used.

### 5.4 Where it fits in production

Production systems use DBSCAN for location hotspot analysis and grouping GPS pings into stops and finding unusual records that fall outside any dense group.

---

## 6. Examples

### 6.1 Beginner example

Two interleaved half moons are a classic shape that K-Means cannot separate.

```python
from sklearn.cluster import DBSCAN, KMeans
from sklearn.datasets import make_moons
from sklearn.metrics import adjusted_rand_score

X, true_labels = make_moons(n_samples=300, noise=0.06, random_state=0)

kmeans_labels = KMeans(n_clusters=2, n_init=10, random_state=0).fit_predict(X)
dbscan_labels = DBSCAN(eps=0.2, min_samples=5).fit_predict(X)

print("K-Means adjusted Rand index:", round(adjusted_rand_score(true_labels, kmeans_labels), 2))
print("DBSCAN adjusted Rand index:", round(adjusted_rand_score(true_labels, dbscan_labels), 2))
print("DBSCAN clusters found:", len(set(dbscan_labels) - {-1}), " noise points:", list(dbscan_labels).count(-1))
```

Output:

```text
K-Means adjusted Rand index: 0.23
DBSCAN adjusted Rand index: 1.0
DBSCAN clusters found: 2  noise points: 0
```

K-Means draws a straight boundary and cuts each moon in half. DBSCAN follows the curve and finds both moons exactly without being told there are two.

### 6.2 Intermediate example

Three blobs plus 20 random noise points. The k-distance values guide the choice of eps and then a few eps values are tried.

```python
import numpy as np
from sklearn.cluster import DBSCAN
from sklearn.datasets import make_blobs
from sklearn.neighbors import NearestNeighbors

X, _ = make_blobs(n_samples=400, centers=3, cluster_std=0.5, random_state=3)
rng = np.random.default_rng(0)
X = np.vstack([X, rng.uniform(X.min(), X.max(), size=(20, 2))])

min_samples = 5
distances, _ = NearestNeighbors(n_neighbors=min_samples).fit(X).kneighbors(X)
k_dist = np.sort(distances[:, -1])
print("k-distance at 50th, 90th, 95th, 99th percentile:", np.percentile(k_dist, [50, 90, 95, 99]).round(2))

for eps in [0.1, 0.3, 0.6, 2.0]:
    labels = DBSCAN(eps=eps, min_samples=min_samples).fit_predict(X)
    print(f"eps={eps}: clusters={len(set(labels) - {-1})}  noise={list(labels).count(-1)}")
```

Output:

```text
k-distance at 50th, 90th, 95th, 99th percentile: [0.18 0.39 0.86 3.86]
eps=0.1: clusters=11  noise=347
eps=0.3: clusters=3  noise=38
eps=0.6: clusters=3  noise=22
eps=2.0: clusters=3  noise=15
```

The k-distance of a point is the distance to its min_samples th neighbour counting itself. Most points have a small value and the noise points have a large one. The sharp rise between the 90th and 95th percentile is the elbow so eps around 0.4 to 0.6 is a good choice. eps=0.1 is too small and breaks the blobs into many tiny clusters with most points as noise. eps=0.6 gives 3 clusters and 22 noise points which is close to the 20 we added. A much larger eps starts swallowing noise points into clusters and would eventually merge clusters together.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Delivery and ride hailing teams cluster GPS points with DBSCAN using the haversine distance. It finds pickup hotspots and the places where a vehicle stopped. It is well suited because hotspots follow roads and are rarely circular and stray GPS pings should be ignored.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete hotspot example on 490 synthetic delivery orders in Bengaluru. Three hotspots are generated plus 40 scattered orders. DBSCAN uses the haversine distance on latitude and longitude in radians so eps can be given in kilometres.

```python
import numpy as np
import pandas as pd
from sklearn.cluster import DBSCAN

rng = np.random.default_rng(7)
hotspots = {
    "Koramangala": (12.9352, 77.6245),
    "Indiranagar": (12.9719, 77.6412),
    "Whitefield": (12.9698, 77.7500),
}
frames = [
    pd.DataFrame({
        "lat": rng.normal(lat, 0.004, 150),
        "lon": rng.normal(lon, 0.004, 150),
    })
    for lat, lon in hotspots.values()
]
frames.append(pd.DataFrame({
    "lat": rng.uniform(12.85, 13.05, 40),
    "lon": rng.uniform(77.50, 77.80, 40),
}))
orders = pd.concat(frames, ignore_index=True)

earth_radius_km = 6371.0
eps_km = 0.5
model = DBSCAN(
    eps=eps_km / earth_radius_km,
    min_samples=10,
    metric="haversine",
    algorithm="ball_tree",
)
orders["cluster"] = model.fit_predict(np.radians(orders[["lat", "lon"]]))

print("Noise orders:", (orders["cluster"] == -1).sum())
print(orders[orders["cluster"] != -1].groupby("cluster").agg(
    orders=("lat", "size"),
    centre_lat=("lat", "mean"),
    centre_lon=("lon", "mean"),
).round(4))
print("Core points:", len(model.core_sample_indices_))
```

Output:

```text
Noise orders: 39
         orders  centre_lat  centre_lon
cluster                                
0           151     12.9345     77.6241
1           150     12.9717     77.6403
2           150     12.9700     77.7496
```

DBSCAN found the three hotspots near Koramangala and Indiranagar and Whitefield and left 39 of the 40 scattered orders as noise. One scattered order happened to fall inside the Koramangala hotspot so it joined that cluster. The centres are within a few hundred metres of the true locations.

### 7.2 Code explanation

- metric='haversine' measures great circle distance. It expects [latitude, longitude] in radians so the data goes through np.radians.
- Haversine distance is in radians on a unit sphere. Dividing 0.5 km by the Earth radius of 6371 km turns the eps into that unit.
- algorithm='ball_tree' is the neighbour search that supports haversine.
- min_samples=10 means a hotspot needs at least 10 orders within 500 m of a point.
- fit_predict returns the cluster of every row. A label of -1 means noise.
- core_sample_indices_ lists the core points. The other clustered rows are border points.

### 7.3 Best coding practices

- Always scale features before applying DBSCAN unless the units are already meaningful like kilometres.
- Choose eps with a k-distance plot rather than guessing.
- Report the number of clusters and the share of noise for every run.
- If clusters have very different densities try HDBSCAN which is in scikit-learn since version 1.3.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn provides DBSCAN and HDBSCAN and OPTICS.
- scikit-learn's NearestNeighbors computes the k-distances used to choose eps.
- RAPIDS cuML provides a GPU DBSCAN for very large datasets.

### 8.2 Frameworks

DBSCAN can sit at the end of a scikit-learn Pipeline after a scaler. Use fit_predict because DBSCAN has no separate predict method.

### 8.3 Tools

Scatter plots coloured by cluster with noise in grey quickly show whether eps is sensible. For map data plot the clusters on a map using folium or plotly.

### 8.4 When to use each

Use DBSCAN when clusters have irregular shapes or when outliers should stay unassigned and the clusters have similar density. Use HDBSCAN when densities vary. Use K-Means for large data with round clusters. The next lesson covers Mean Shift another density based method.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Handles clusters of any shape not just round ones.
- Finds the number of clusters by itself.
- Identifies noise points and leaves them out of every cluster.
- Works with any distance metric including haversine for maps.

### 9.2 Drawbacks

- Results depend heavily on eps and min_samples.
- A single eps cannot fit clusters of very different densities.
- Struggles in high dimensions where distances become similar.
- Border points that are near two clusters are assigned to whichever cluster reaches them first.
- No predict method for new points.

### 9.3 Trade-offs

DBSCAN handles irregular shapes and noise gracefully. But it trades away the simplicity of choosing a single K and needs eps tuned to the scale of the data.

### 9.4 Common mistakes

- Choosing eps without a k-distance plot.
- Forgetting to scale features so one large column decides all distances.
- Passing latitude and longitude in degrees to the haversine metric.
- Applying DBSCAN to clusters of very different densities where one eps cannot fit all.

---

## 10. Best Practices

### 10.1 Industry standards

Always scale features before applying DBSCAN since it relies on distance-based density calculations.

### 10.2 Optimization techniques

Use a k-distance plot to help choose a reasonable epsilon value systematically.

### 10.3 Performance recommendations

Keep the number of features small (reduce with PCA first if needed) and use a tree based neighbour search. For very large data use HDBSCAN or a GPU implementation.

---

## 11. Real Company Usage

### 11.1 KDD 1996 paper

Martin Ester and Hans-Peter Kriegel and Jörg Sander and Xiaowei Xu published DBSCAN at the KDD conference in 1996. The paper received the KDD Test of Time award in 2014.

### 11.2 scikit-learn

scikit-learn includes DBSCAN and OPTICS and since version 1.3 HDBSCAN. These are the standard density based clustering tools in Python.

### 11.3 RAPIDS cuML

NVIDIA's RAPIDS cuML library provides a GPU DBSCAN with a scikit-learn style interface for datasets with millions of points.

### 11.4 Production architecture

Production location systems usually run DBSCAN in batch over recent GPS or order data. They store each cluster's centre and size and the share of noise and they rerun the job on a schedule. Online lookups then match new points to the stored clusters.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply DBSCAN to a real dataset and tune its parameters to correctly separate clusters from noise.

### 12.2 Step-by-step implementation

1. Load a dataset with irregular clusters and some outliers such as latitude and longitude of taxi pickups or synthetic moons with added noise.
2. Scale the features (or use haversine for map data).
3. Plot the k-distance curve for min_samples and pick eps at the elbow.
4. Run DBSCAN and count clusters and noise points.
5. Change eps and min_samples and observe how clusters and noise change. Then compare with HDBSCAN.

### 12.3 Production-ready approach

A production-ready approach documents the chosen epsilon and minimum points values clearly along with the reasoning behind them.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Two common bugs are opposite. Too small an eps labels nearly every point as noise. Too large an eps merges everything into one cluster. Passing degrees instead of radians to haversine gives an eps that is wrong by a factor of about 57.

### 13.2 Debugging techniques

If DBSCAN labels almost everything as noise try increasing epsilon or decreasing minimum points.

### 13.3 Monitoring

Monitor the proportion of points labeled as noise over time since a sudden increase can signal a data quality issue.

### 13.4 Logging

Log the chosen epsilon and minimum points values for each clustering run for easier debugging later.

### 13.5 Security

Be careful that clusters based on sensitive personal attributes are not used in ways that could be discriminatory.

### 13.6 Cost optimization

DBSCAN is efficient for low dimensional data of moderate size. Keep eps as small as the data allows because a large eps makes neighbour lists and memory use grow quickly.

---

## 14. Summary

### 14.1 Key takeaways

- DBSCAN groups points by density using core points and the eps neighbourhood.
- It handles clusters of any shape and labels isolated points as noise (-1).
- It depends on eps and min_samples and struggles when clusters have very different densities.

### 14.2 Important points to remember

- Always scale features before applying DBSCAN.
- Use a k-distance plot to help choose a reasonable epsilon.
- Consider DBSCAN specifically for irregularly shaped clusters.

### 14.3 Quick revision

DBSCAN groups densely packed points into clusters of any shape while explicitly identifying isolated points as noise. The next lesson covers Mean Shift a related automatically adapting alternative.

