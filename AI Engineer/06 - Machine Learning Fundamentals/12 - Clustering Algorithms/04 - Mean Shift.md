# Mean Shift

*AI Engineer › Machine Learning Fundamentals › Clustering Algorithms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/mean-shift

The previous lesson covered DBSCAN which needs two fixed density parameters. This lesson covers Mean Shift. It is another density based method that finds the number of clusters by itself and needs only one parameter called the bandwidth.

![A point shifting toward the densest nearby region until it settles at a density peak](../images/mean-shift/1785842038634-463537037.png)

*This is exactly what mean shift does: it moves each point toward denser regions until it settles at a local peak.*

---

## 1. Introduction

### 1.1 What is it?

Mean Shift is a clustering method that looks for the peaks of data density. It starts candidate centres at the data points. Each candidate repeatedly moves to the average (mean) of the points within a fixed radius around it. This step is the mean shift. Candidates keep climbing until they stop at a density peak. Points whose candidates end at the same peak form one cluster.

### 1.2 Why does it exist?

K-Means needs the number of clusters and DBSCAN needs eps and min_samples. Mean Shift needs only the bandwidth (the radius) and works out how many clusters there are and where their centres are. It was introduced by Fukunaga and Hostetler in 1975 and became popular in computer vision after Comaniciu and Meer's 2002 paper on image segmentation.

### 1.3 Why should you learn it?

Mean Shift teaches the idea of a density peak (a mode) which comes back in kernel density estimation and in Gaussian Mixture Models next. It is also still used in computer vision for colour segmentation and object tracking where its single radius parameter maps naturally to colour or pixel distance.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A hiker walking uphill by always stepping toward the steepest nearby slope will eventually reach a peak without needing a map showing exactly where that peak is in advance. Mean Shift finds cluster centers in this same uphill-climbing way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A retail analytics team wants to find natural customer segments but does not know how many exist. Mean Shift finds the busy spots in the customer data and returns one cluster per spot with its centre. The team only has to choose how wide one segment should be (the bandwidth) instead of how many segments there are.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Choosing K for K-Means or eps for DBSCAN needs trial and error. Mean Shift replaces the cluster count with a scale. In many problems such as colour segmentation the scale is easier to reason about than the count.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Bandwidth | The radius of the window used to average nearby points |
| Kernel | The weighting used inside the window. scikit-learn uses a flat kernel where every point inside counts equally |
| Mode | A peak of density where a candidate stops moving. Each mode becomes a cluster centre |
| Mean shift vector | The step from a candidate's current position to the mean of the points in its window |
| Basin of attraction | All the points whose candidates climb to the same mode. They form one cluster |
| Seeds | The starting positions of the candidates. All points by default or binned points with bin_seeding=True |

### 3.2 Fundamental principles

The mean of the points inside a window always lies towards where the points are thicker. So moving to that mean is a step uphill on the density. Repeating it climbs to the nearest peak. Several candidates usually reach the same peak so duplicates within one bandwidth are merged. What remains is a set of peaks. The number of peaks is the number of clusters.

![Starting at a data point shifting toward the densest nearby region continuing to shift until reaching a peak and that peak becoming a cluster center](../images/mean-shift/1785747758041-582716307.png)

*This hill-climbing process is exactly how Mean Shift discovers cluster centers without needing them specified in advance.*

### 3.3 Important components

- Bandwidth which controls how far to look and is the only main parameter.
- Seeds which are the starting candidates.
- The shift step that moves a candidate to the mean of its window.
- Modes which are the final cluster centres after duplicates are merged.
- Assignment of each point to its nearest mode.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Scale your features because the window is a distance.
> - Choose a bandwidth or estimate one with estimate_bandwidth.
> - Place a candidate at each seed and move it to the mean of the points within the bandwidth.
> - Repeat until the candidate barely moves.
> - Merge candidates that ended within one bandwidth of each other into one mode.
> - Assign every point to its nearest mode.

### 4.2 Internal processing

Here is a small example by hand with a flat window of bandwidth 2.5 on points 1 2 3 10 11.

- The candidate starting at 1 sees 1 2 3 inside its window. Their mean is 2 so it moves to 2.
- At 2 the window still holds 1 2 3. The mean is 2 so it stops. Mode found at 2.
- Candidates starting at 2 and 3 also see 1 2 3 and stop at 2.
- The candidate starting at 10 sees 10 and 11 and moves to 10.5 where it stops. The one from 11 also ends at 10.5.
- Two modes remain (2 and 10.5) so there are two clusters: {1 2 3} and {10 11}.

With bandwidth 10 every window would hold all five points and there would be one cluster. With bandwidth 0.5 every point would be its own peak. The bandwidth decides everything.

![K-Means requiring choosing K and DBSCAN requiring epsilon and minimum points but Mean Shift discovering the number of clusters itself](../images/mean-shift/1785747759526-269511953.png)

*This automatic discovery is exactly what sets Mean Shift apart from both of the clustering techniques covered earlier in this module.*

### 4.3 Data flow

Scaled features become seeds. Each seed climbs to a mode and close modes are merged. Each point is labelled with its nearest mode. Unlike DBSCAN the fitted MeanShift model has a predict method that assigns new points to the nearest cluster centre.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers hard single-cluster assignment. The next lesson covers a soft probability-based assignment instead called Gaussian Mixture Models.

![This lesson covering hard single-cluster assignment with the next lesson covering soft probability-based assignment instead](../images/mean-shift/1785747761006-690274165.png)

*Mean Shift assigns each point to exactly one cluster. The next lesson introduces a technique that allows partial membership across multiple clusters.*

### 5.2 Component interaction

- Mean Shift and DBSCAN both follow density but DBSCAN links dense points into chains while Mean Shift climbs to peaks.
- It needs the same feature scaling as every distance based clustering method in this module.
- Gaussian Mixture Models covered next also model density but give each point a probability of belonging to each cluster.

### 5.3 Scalability considerations

Each shift step searches the neighbours of every candidate. With all points as seeds the cost grows roughly with the square of the number of points per iteration. bin_seeding=True starts from a coarse grid of binned points instead which makes it much faster. n_jobs=-1 runs seeds in parallel. Even so Mean Shift is best kept to tens of thousands of points or a sample of larger data.

### 5.4 Where it fits in production

Mean Shift is used most in computer vision. Colour segmentation and edge preserving smoothing (OpenCV's pyrMeanShiftFiltering) and object tracking (OpenCV's meanShift and CamShift) are standard uses. On business tabular data it is used for exploration on moderate sized datasets.

---

## 6. Examples

### 6.1 Beginner example

Three blobs. Mean Shift estimates a bandwidth and finds the clusters without being told how many there are.

```python
from sklearn.cluster import MeanShift, estimate_bandwidth
from sklearn.datasets import make_blobs

X, _ = make_blobs(n_samples=500, centers=[[0, 0], [5, 5], [0, 8]], cluster_std=0.8, random_state=0)

bandwidth = estimate_bandwidth(X, quantile=0.2, random_state=0)
model = MeanShift(bandwidth=bandwidth, bin_seeding=True)
labels = model.fit_predict(X)

print("Estimated bandwidth:", round(bandwidth, 2))
print("Clusters found:", len(model.cluster_centers_))
print("Cluster centres:")
print(model.cluster_centers_.round(2))
```

Output:

```text
Estimated bandwidth: 1.52
Clusters found: 3
Cluster centres:
[[-0.02  7.98]
 [ 4.95  4.95]
 [-0.15 -0.  ]]
```

The three centres land very close to the true centres (0 8) and (5 5) and (0 0). estimate_bandwidth sets the bandwidth from the distances to each point's nearest neighbours. The quantile controls what share of the data counts as a neighbour. A smaller quantile gives a smaller bandwidth and more clusters.

### 6.2 Intermediate example

The same data with different bandwidths.

```python
from sklearn.cluster import MeanShift
from sklearn.datasets import make_blobs

X, _ = make_blobs(n_samples=500, centers=[[0, 0], [5, 5], [0, 8]], cluster_std=0.8, random_state=0)

for bandwidth in [0.5, 1.0, 2.0, 4.0, 8.0]:
    model = MeanShift(bandwidth=bandwidth, bin_seeding=True).fit(X)
    print(f"bandwidth={bandwidth}: clusters={len(model.cluster_centers_)}")
```

Output:

```text
bandwidth=0.5: clusters=39
bandwidth=1.0: clusters=3
bandwidth=2.0: clusters=3
bandwidth=4.0: clusters=2
bandwidth=8.0: clusters=1
```

Too small a bandwidth finds many tiny bumps and reports 39 clusters. Too large a bandwidth smooths the blobs together. The answer that stays the same over a wide range of bandwidths (3 here from 1.0 to 2.0) is usually the trustworthy one.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Comaniciu and Meer's 2002 paper Mean Shift: A Robust Approach Toward Feature Space Analysis showed Mean Shift segmenting images by clustering pixel colours and positions. OpenCV ships Mean Shift based functions for image smoothing and for tracking an object across video frames.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete colour segmentation example. A small synthetic image has four coloured regions plus noise. Mean Shift clusters the RGB values of all 5400 pixels and each pixel is then replaced by its cluster's colour.

```python
import numpy as np
from sklearn.cluster import MeanShift, estimate_bandwidth

rng = np.random.default_rng(0)
height, width = 60, 90
image = np.zeros((height, width, 3))
image[:, :30] = [230, 120, 30]
image[:, 30:60] = [250, 250, 250]
image[:, 60:] = [20, 140, 60]
image[20:40, 40:50] = [10, 20, 120]
image = np.clip(image + rng.normal(0, 12, image.shape), 0, 255)

pixels = image.reshape(-1, 3)
bandwidth = estimate_bandwidth(pixels, quantile=0.1, n_samples=1000, random_state=0)
model = MeanShift(bandwidth=bandwidth, bin_seeding=True)
labels = model.fit_predict(pixels)

print("Pixels:", len(pixels))
print("Bandwidth:", round(bandwidth, 1))
print("Colour segments found:", len(model.cluster_centers_))
for centre, count in zip(model.cluster_centers_.round().astype(int), np.bincount(labels)):
    print("RGB", centre.tolist(), "pixels", count)

segmented = model.cluster_centers_[labels].reshape(image.shape).astype(np.uint8)
print("Segmented image shape:", segmented.shape)
```

Output:

```text
Pixels: 5400
Bandwidth: 21.9
Colour segments found: 4
RGB [248, 248, 248] pixels 1600
RGB [19, 141, 60] pixels 1800
RGB [230, 121, 31] pixels 1800
RGB [10, 17, 119] pixels 200
```

### 7.2 Code explanation

- Each pixel becomes one row of three numbers (red and green and blue). Pixel values are all on the same 0 to 255 scale so no scaler is needed here.
- estimate_bandwidth with n_samples=1000 estimates the bandwidth from a sample which keeps it fast.
- bin_seeding=True starts candidates from binned pixel colours instead of all 5400 pixels.
- Mean Shift found the four colours (white and green and saffron and a small blue patch of 200 pixels) without being told there were four.
- cluster_centers_[labels] replaces each pixel with its segment's colour to give the segmented image.
- By default cluster_all=True assigns every point to a cluster. Set it to False to label points far from every mode as -1.

### 7.3 Best coding practices

- Scale features unless they already share the same unit.
- Use estimate_bandwidth as a starting point and then check a range of bandwidths.
- Use bin_seeding=True and n_jobs=-1 on larger data.
- Check that the cluster count is stable across nearby bandwidth values.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn provides MeanShift and estimate_bandwidth.
- OpenCV provides cv2.meanShift and cv2.CamShift for tracking and cv2.pyrMeanShiftFiltering for image smoothing.
- scikit-learn's KernelDensity helps visualise the density surface that Mean Shift climbs.

### 8.2 Frameworks

scikit-learn Pipelines can bundle scaling and Mean Shift together keeping the whole process consistent.

### 8.3 Tools

Visualization tools help confirm whether the automatically discovered clusters look sensible and interpretable.

### 8.4 When to use each

Use Mean Shift when you want the number of clusters discovered from a meaningful scale and the data is small to medium sized. Use DBSCAN for long curved clusters and explicit noise. Use K-Means for large data. The next lesson covers Gaussian Mixture Models a soft probability based alternative.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Finds the number of clusters by itself.
- Only one main parameter which has a clear meaning as a distance.
- Cluster centres are the density peaks which are robust to outliers.
- Has a predict method for new points.

### 9.2 Drawbacks

- Slow on large datasets.
- Very sensitive to the bandwidth.
- One bandwidth cannot suit clusters of very different spreads.
- Does not follow long curved shapes. On the half moons data from the DBSCAN lesson it finds only 2 or 3 blob like clusters and does not recover the moons.

### 9.3 Trade-offs

Mean Shift offers automatic cluster discovery. But it trades away the speed and simplicity that K-Means provides for very large datasets.

### 9.4 Common mistakes

- Using the default bandwidth without checking a range of values.
- Applying Mean Shift to millions of rows without bin_seeding or sampling.
- Expecting it to separate curved clusters as DBSCAN does.
- Forgetting to scale features with very different units.

---

## 10. Best Practices

### 10.1 Industry standards

Always scale features before applying Mean Shift.

### 10.2 Optimization techniques

Experiment with different bandwidth values and visualize results to find a sensible clustering.

### 10.3 Performance recommendations

Reserve Mean Shift for small to moderately sized datasets given its computational cost at larger scale.

---

## 11. Real Company Usage

### 11.1 Computer vision research

Comaniciu and Meer's 2002 paper in IEEE Transactions on Pattern Analysis and Machine Intelligence made Mean Shift a standard method for image segmentation and smoothing.

### 11.2 OpenCV

OpenCV includes meanShift and CamShift for tracking a target such as a face or a ball across video frames using its colour histogram. CamShift adapts the window size as the object moves closer or further away.

### 11.3 scikit-learn

scikit-learn provides MeanShift with a flat kernel along with estimate_bandwidth and bin seeding. It is how most Python users apply Mean Shift to tabular data.

### 11.4 Production architecture

In video systems Mean Shift runs per frame on a small window around the last known position which keeps it fast. For tabular data it is usually run offline to find the number of segments and the result is saved as cluster centres for nearest centre lookups.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply Mean Shift to a real dataset and compare the automatically discovered clusters against K-Means.

### 12.2 Step-by-step implementation

1. Load a dataset with several numeric features suited to clustering.
2. Scale the features with StandardScaler.
3. Run Mean Shift for several bandwidths and note how many clusters each one finds.
4. Pick a bandwidth where the count is stable and compare the result against K-Means with the same number of clusters.
5. Try it on a small photo by clustering its RGB pixel values and view the segmented image.

### 12.3 Production-ready approach

A production-ready approach validates the chosen bandwidth carefully documenting why it fits the specific dataset well.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is using a bandwidth that is too small or too large resulting in far too many or far too few discovered clusters.

### 13.2 Debugging techniques

If Mean Shift produces an unreasonable number of clusters print the bandwidth and sweep a range around it. If it is too slow use bin_seeding=True or fit on a sample and call predict on the rest.

### 13.3 Monitoring

Monitor the discovered number of clusters over time since shifts can indicate meaningful changes in the underlying data.

### 13.4 Logging

Log the chosen bandwidth and resulting cluster count for each clustering run for easier debugging later.

### 13.5 Security

Be careful that clusters based on sensitive personal attributes are not used in ways that could be discriminatory.

### 13.6 Cost optimization

Reserve Mean Shift for smaller datasets to avoid excessive compute costs from its density recalculation process.

---

## 14. Summary

### 14.1 Key takeaways

- Mean Shift moves candidates to the mean of their window until they reach density peaks.
- The number of peaks is the number of clusters so no K is needed.
- The bandwidth decides the result and the method is slow on large data.

### 14.2 Important points to remember

- Always scale features before applying Mean Shift.
- Experiment with bandwidth values to find a sensible result.
- Reserve it for smaller to moderately sized datasets.

### 14.3 Quick revision

Mean Shift automatically discovers clusters by shifting candidate centers toward local density peaks requiring no upfront cluster count. The next lesson covers Gaussian Mixture Models a soft probability-based alternative.

