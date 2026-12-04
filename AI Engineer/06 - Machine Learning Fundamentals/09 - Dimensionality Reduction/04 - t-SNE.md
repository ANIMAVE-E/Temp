# t-SNE

*AI Engineer › Machine Learning Fundamentals › Dimensionality Reduction* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/t-sne

PCA and SVD and LDA from the previous lessons are all linear. Each new axis is a weighted sum of the original features. Linear methods cannot unroll data that lies on a curved surface. This lesson covers t-SNE which is a non linear method built for one job. It draws high dimensional data as a two or three dimensional picture where points that were neighbours stay neighbours.

![High dimensional data reduced to a 2D layout preserving local neighbor structure](../images/t-sne/1785841829890-454647029.png)

*This is exactly what t-SNE does: it creates a 2D visualization that keeps genuinely similar points close together.*

---

## 1. Introduction

### 1.1 What is it?

t-SNE stands for t distributed Stochastic Neighbor Embedding. Laurens van der Maaten and Geoffrey Hinton published it in 2008. It turns distances between points in the original space into probabilities that one point would pick another as its neighbour. It then places points in two dimensions so that the neighbour probabilities there match the original ones as closely as possible. It produces a picture for exploration. It does not produce a reusable transform for new data.

### 1.2 Why does it exist?

People cannot see data with 64 or 768 dimensions. A PCA plot often looks like one overlapping blob because two linear axes cannot show many separate groups at once. t-SNE gives up on preserving large distances and focuses only on keeping local neighbourhoods. That makes clusters of similar points visible.

### 1.3 Why should you learn it?

t-SNE is one of the most common ways to look at embeddings from neural networks and at single cell biology data and at any dataset with many features. As an AI engineer you will use it to check whether an embedding model groups similar items. You also need to know how its pictures mislead so that you do not draw wrong conclusions.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> The Delhi Metro map keeps the order of stations and which lines connect but it bends and stretches real distances. Stations that look far apart on the map may be close on the ground. t-SNE plots work the same way. Who is next to whom is trustworthy. The size of each group and the gap between groups are not.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An edtech company has a 384 dimensional sentence embedding for every student doubt posted on its app. The team wants to see whether doubts form natural groups such as physics numericals and organic chemistry and exam dates before building a routing system. A t-SNE plot of a sample of the embeddings coloured by subject shows which subjects form tight groups and which overlap.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a neighbour preserving picture the team could only look at summary numbers or at a two component PCA plot that overlaps everything. Many problems such as duplicate data or mislabelled items or one subject that the embedding cannot tell apart are easy to spot in a good t-SNE plot.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| t-SNE | t distributed Stochastic Neighbor Embedding. A non linear method for visualising data |
| Perplexity | Roughly the number of close neighbours each point pays attention to. Typical values are 5 to 50 |
| Student t distribution | A heavy tailed curve used for similarities in the low dimensional map |
| KL divergence | The cost t-SNE minimises. It measures how different the two sets of neighbour probabilities are |
| Early exaggeration | A first phase that pulls clusters tightly together so they can separate |
| Trustworthiness | A score from 0 to 1 for how well the low dimensional neighbours match the original ones |

### 3.2 Fundamental principles

In the original space each point gets a Gaussian around it. Its width is set so that the effective number of neighbours equals the perplexity. In the map t-SNE uses a Student t distribution with heavy tails instead. Heavy tails let moderately distant points sit far apart in two dimensions which solves the crowding problem where everything would otherwise pile up in the centre. Gradient descent moves the map points to minimise the KL divergence between the two sets of probabilities.

![Points close together in high dimensions being kept close together by t-SNE now visible on a simple two dimensional plot](../images/t-sne/1785744772069-56328999.png)

*This neighbor-preserving property is exactly what makes t-SNE so effective for revealing visual clusters in complex data.*

### 3.3 Important components

- Perplexity sets the balance between very local detail and broader structure. It must be smaller than the number of points.
- The output has two or three dimensions and is meant for plotting.
- Initialisation affects the result. scikit-learn uses PCA initialisation by default which gives more stable layouts than random starts. Set random_state for repeatable plots.
- Only neighbourhoods are reliable. Cluster sizes and distances between clusters in the plot carry little meaning.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Standardise features if they have different units.
> - For more than about 50 features reduce to around 30 to 50 dimensions with PCA first.
> - Run TSNE with perplexity near 30 and fixed random_state.
> - Plot the result coloured by a known label or a property you care about.
> - Repeat with two or three perplexity values and seeds and trust only the patterns that appear every time.

### 4.2 Internal processing

![Being great for visual exploration but not reliable as input for further modeling an important distinction](../images/t-sne/1785744775769-531499626.png)

*This is one of the most important things to remember about t-SNE. It is a visualization tool not a general-purpose feature engineering technique.*

### 4.3 Data flow

Data goes into a neighbour probability matrix. With the default Barnes Hut method scikit-learn computes probabilities only for about three times the perplexity nearest neighbours of each point. The map starts from PCA coordinates and runs about a thousand gradient steps. The first 250 use early exaggeration. The final coordinates are only a picture. There is no learned function to apply to new points.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

t-SNE is the classic tool for neighbour preserving pictures. The next lesson covers UMAP which serves a similar purpose. UMAP is usually faster on large data and can transform new points.

![This lesson covering the original widely known technique with the next lesson covering a faster more modern alternative](../images/t-sne/1785744777226-854723974.png)

*t-SNE remains extremely popular but the next lesson introduces a newer technique addressing some of its practical limitations.*

### 5.2 Component interaction

- Unlike PCA and SVD and LDA t-SNE has no transform for new data so it is not a feature engineering step.
- PCA from earlier in this module is the usual preprocessing step before t-SNE.
- The t-SNE visualisation lesson in the Data Cleaning and Data Visualization course covers plotting choices in more detail.
- UMAP in the next lesson addresses speed and the lack of a transform.

### 5.3 Scalability considerations

Exact t-SNE costs grow with the square of the number of points. The Barnes Hut approximation that scikit-learn uses by default brings this down to about n log n. It handles tens of thousands of points in minutes on a laptop. For hundreds of thousands of points use openTSNE which implements the faster FFT based FIt-SNE method or switch to UMAP.

### 5.4 Where it fits in production

t-SNE runs offline in notebooks and reports. It is used to inspect embeddings and data quality and is not part of the live prediction path.

---

## 6. Examples

### 6.1 Beginner example

Here is t-SNE against PCA on the digits dataset. Each image has 64 pixel features. Trustworthiness checks how many of each point's 10 nearest neighbours in the plot were also near it in the original space.

```python
from sklearn.datasets import load_digits
from sklearn.decomposition import PCA
from sklearn.manifold import TSNE, trustworthiness

X, y = load_digits(return_X_y=True)

pca_2d = PCA(n_components=2).fit_transform(X)
tsne_2d = TSNE(n_components=2, perplexity=30, random_state=42).fit_transform(X)

print("Input shape:", X.shape, "-> output shape:", tsne_2d.shape)
print(f"PCA 2D trustworthiness:   {trustworthiness(X, pca_2d, n_neighbors=10):.3f}")
print(f"t-SNE 2D trustworthiness: {trustworthiness(X, tsne_2d, n_neighbors=10):.3f}")
# Input shape: (1797, 64) -> output shape: (1797, 2)
# PCA 2D trustworthiness:   0.830
# t-SNE 2D trustworthiness: 0.993
```

A two component PCA keeps neighbourhoods poorly with a trustworthiness of 0.830. t-SNE reaches 0.993 so almost every point's neighbours in the plot are real neighbours. In a scatter plot this shows up as ten clean groups for the ten digits instead of an overlapping cloud.

### 6.2 Intermediate example

Now reduce to 50 dimensions with PCA first and try three perplexity values.

```python
from sklearn.datasets import load_digits
from sklearn.decomposition import PCA
from sklearn.manifold import TSNE, trustworthiness

X, y = load_digits(return_X_y=True)
X_50 = PCA(n_components=50, random_state=42).fit_transform(X)

for perplexity in [5, 30, 100]:
    tsne = TSNE(n_components=2, perplexity=perplexity, random_state=42)
    emb = tsne.fit_transform(X_50)
    score = trustworthiness(X, emb, n_neighbors=10)
    print(f"perplexity {perplexity:>3}: trustworthiness {score:.3f}")
# perplexity   5: trustworthiness 0.991
# perplexity  30: trustworthiness 0.993
# perplexity 100: trustworthiness 0.990
```

Local neighbourhoods are kept well at every perplexity so trustworthiness barely moves. The pictures still look different. Low perplexity breaks groups into many small islands while high perplexity gives rounder and more merged clusters. This is why you should look at several settings before trusting a pattern.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> DeepMind's 2015 Nature paper on the DQN agent that learned to play Atari games used t-SNE to visualise the network's last hidden layer. Game screens that looked different but had similar expected rewards appeared next to each other in the plot. That showed the network had learned what mattered for the task.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that scales the digits data and reduces it with PCA. It runs t-SNE and saves a coloured scatter plot.

```python
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from sklearn.datasets import load_digits
from sklearn.decomposition import PCA
from sklearn.manifold import TSNE
from sklearn.preprocessing import StandardScaler

X, y = load_digits(return_X_y=True)
X_scaled = StandardScaler().fit_transform(X)
X_reduced = PCA(n_components=30, random_state=42).fit_transform(X_scaled)

tsne = TSNE(n_components=2, perplexity=30, init="pca", learning_rate="auto", random_state=42)
embedding = tsne.fit_transform(X_reduced)
print("Embedding shape:", embedding.shape)
print("Has transform for new data:", hasattr(tsne, "transform"))

fig, ax = plt.subplots(figsize=(7, 6))
points = ax.scatter(embedding[:, 0], embedding[:, 1], c=y, cmap="tab10", s=6)
fig.colorbar(points, ax=ax, label="digit")
ax.set_title("t-SNE of 1,797 handwritten digits")
fig.savefig("tsne_digits.png", dpi=150)
print("Saved tsne_digits.png")
# Embedding shape: (1797, 2)
# Has transform for new data: False
# Saved tsne_digits.png
```

### 7.2 Code explanation

- StandardScaler and PCA to 30 dimensions remove noise and speed up the neighbour search.
- init set to pca and learning_rate set to auto are the current scikit-learn defaults. They are written out here to make the choice visible.
- The TSNE object has no transform method so it cannot place new points into an existing map. You would need to rerun it on old and new data together.
- The figure is saved to tsne_digits.png and colours each point by its true digit so you can judge the clusters.

### 7.3 Best coding practices

- Use t-SNE output only for looking. Do not feed it to a model or a dashboard metric.
- Fix random_state and record perplexity so a plot can be reproduced.
- Compare a few perplexity values and seeds before drawing conclusions.
- In scikit-learn the number of optimisation steps is set with max_iter. The old n_iter name has been removed.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn provides TSNE and the trustworthiness score in sklearn.manifold.
- openTSNE provides fast FIt-SNE and can add new points to an existing embedding.
- Matplotlib and seaborn and Plotly for static and interactive plots.

### 8.2 Frameworks

Keep t-SNE outside training pipelines. Put it in an analysis notebook or a report script that reads saved embeddings.

### 8.3 Tools

Interactive plots that show the original item on hover make t-SNE far more useful. The TensorFlow Embedding Projector offers PCA and t-SNE and UMAP views of embeddings in the browser.

### 8.4 When to use each

Use t-SNE when you want to see cluster structure in high dimensional data. Use PCA when you need a reusable transform. The next lesson covers UMAP.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Excellent at showing local cluster structure that linear methods hide.
- Widely used with good tooling and well understood pitfalls.

### 9.2 Drawbacks

- Slow on very large datasets without specialised libraries.
- No transform for new points in scikit-learn.
- Cluster sizes and gaps between clusters are not meaningful.
- Results change with perplexity and seed and can show clusters in random data at low perplexity.

### 9.3 Trade-offs

t-SNE gives the clearest picture of local neighbourhoods. It pays for that with distorted global layout and no reusable transform and real compute cost.

### 9.4 Common mistakes

- Feeding t-SNE coordinates into a model.
- Reading meaning into the size of a cluster or the distance between two clusters.
- Running a single perplexity once and treating the picture as the truth.
- Using perplexity larger than the number of points which scikit-learn rejects with an error.

---

## 10. Best Practices

### 10.1 Industry standards

Run PCA first and fix the seed. Try more than one perplexity and colour points by something you already know so you can check the picture makes sense.

### 10.2 Optimization techniques

For large datasets use openTSNE or plot a random sample of 10,000 to 50,000 points.

### 10.3 Performance recommendations

The Distill article How to Use t-SNE Effectively from 2016 shows with interactive examples how perplexity and steps change the picture. It is worth reading before you present a t-SNE plot to anyone.

---

## 11. Real Company Usage

### 11.1 Original paper

van der Maaten and Hinton introduced t-SNE in the Journal of Machine Learning Research in 2008. van der Maaten later published the Barnes Hut version that scikit-learn uses by default.

### 11.2 Google

Google's TensorFlow Embedding Projector at projector.tensorflow.org lets anyone upload embeddings and explore them with PCA and t-SNE and UMAP. The Distill article on using t-SNE effectively was written by Google researchers.

### 11.3 DeepMind

The 2015 DQN paper in Nature used t-SNE to show that the agent's internal representation grouped game states by expected reward.

### 11.4 Single cell biology

The viSNE method published in 2013 brought t-SNE to single cell data. Later work by Kobak and Berens in 2019 set out practical rules for using t-SNE well on such data.

### 11.5 openTSNE and FIt-SNE

Linderman and colleagues published FIt-SNE in 2019. It uses fast Fourier transforms to scale t-SNE to millions of points and openTSNE implements it in Python.

### 11.6 scikit-learn

scikit-learn's TSNE uses PCA initialisation and an automatic learning rate by default. Both follow research showing they give more faithful and stable maps.

### 11.7 Production architecture

A typical setup stores embeddings from a model in a table. A scheduled notebook samples them and runs PCA and t-SNE and publishes interactive plots for the team to review.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Visualise sentence embeddings or the digits dataset and judge what the picture really shows.

### 12.2 Step-by-step implementation

1. Load a labelled dataset or compute embeddings for a few thousand sentences.
2. Reduce to 50 dimensions with PCA.
3. Run t-SNE with perplexity 5 and 30 and 100 and plot each coloured by label.
4. Compute trustworthiness for each and compare it with a two component PCA plot.
5. Write down which patterns appear in every plot and which appear in only one.

### 12.3 Production-ready approach

A production ready version is a script that samples data and fixes the seed and logs the settings. It saves both the plot and the coordinates so others can reproduce and inspect it.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a plot that looks like one round ball. This usually means the data was not scaled or perplexity is too large for the sample. It can also mean a constant or ID like feature dominates the distances.

### 13.2 Debugging techniques

If the plot shows many tiny islands try a larger perplexity. If it shows clusters you did not expect colour points by data source or date to check for batch effects before you believe them.

### 13.3 Monitoring

t-SNE itself needs no live monitoring. Rerunning it on fresh samples of production embeddings is a cheap visual check for drift or broken data.

### 13.4 Logging

Log perplexity and the random seed and max_iter and the PCA dimension and the sample used so a plot can be regenerated exactly.

### 13.5 Security

Plots of customer or patient data can reveal small identifiable groups. Share them carefully and remove hover details that show personal information.

### 13.6 Cost optimization

PCA to 50 dimensions and sampling cut t-SNE time sharply. For very large data openTSNE or UMAP are cheaper than scikit-learn's TSNE.

---

## 14. Summary

### 14.1 Key takeaways

- t-SNE maps high dimensional data to two or three dimensions while keeping local neighbours together.
- It matches neighbour probabilities using a Gaussian in the original space and a heavy tailed t distribution in the map.
- It is a visualisation tool with no transform for new data.

### 14.2 Important points to remember

- Run PCA first and fix random_state.
- Try several perplexity values.
- Do not read meaning into cluster sizes or gaps.

### 14.3 Quick revision

t-SNE draws high dimensional data in two dimensions by keeping each point's neighbours close. Its pictures show local clusters well but cluster sizes and distances are not reliable and it cannot transform new points. The next lesson covers UMAP which is a faster alternative that can.

