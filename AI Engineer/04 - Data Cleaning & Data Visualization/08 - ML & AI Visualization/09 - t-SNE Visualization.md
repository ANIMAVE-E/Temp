# t-SNE Visualization

*AI Engineer › Data Cleaning & Data Visualization › ML & AI Visualization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/t-sne-visualization

The previous lesson covered PCA visualization compressing features using straight axes. This lesson covers t-SNE visualization that preserves which points were neighbors in the original data revealing clusters clearly even when the true structure is curved.

![Dataset with curved non-linear structure t-SNE preserving which points were neighbors originally resulting in clusters separating clearly even if curved in the original space](../images/t-sne-visualization/1785931003323-823108726.png)

*This is exactly what t-SNE does: keeping genuine neighbors close together in the final view even when the original structure is curved rather than straight.*

---

## 1. Introduction

### 1.1 What is it?

t-SNE stands for t-distributed Stochastic Neighbor Embedding. It measures which points are close neighbours in the original high dimensional space and then arranges points in two dimensions so that those neighbour relationships are kept. Points that were similar end up next to each other and genuine clusters separate clearly.

### 1.2 Why does it exist?

t-SNE exists because PCA only compresses data well along straight lines sometimes missing a cluster structure that curves. t-SNE instead focuses directly on preserving neighbor relationships revealing that curved structure clearly.

### 1.3 Why should you learn it?

This builds directly on PCA visualization covered in the previous lesson. In AI work you will constantly look at embeddings from text images or users and t-SNE is one of the most common ways to draw them. Knowing how to read a t-SNE plot and how not to misread it is a skill you will use for years.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A seating chart grouping friends together based on who actually talks to whom rather than alphabetical order reflects the real social structure far better. t-SNE gives a dataset that same true relationship-based arrangement.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's PCA visualization of customer behavior data showed only a vague blended blob with no clear groups. The same data run through t-SNE revealed four distinct clearly separated customer clusters that PCA's straight-line compression had been blending together.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> PCA covered in the previous lesson compresses data using straight linear axes. t-SNE instead preserves neighbor relationships even across curved structure useful whenever PCA's straight-line view leaves clusters looking blended or unclear.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Neighbor relationship | How close two points are to each other in the original high dimensional space turned into a probability that one would pick the other as a neighbour |
| Perplexity | Roughly the number of neighbours each point pays attention to. Typical values are 5 to 50 and it must be smaller than the number of rows |
| Embedding | The final two dimensional arrangement of points produced by t-SNE |
| KL divergence | The score t-SNE minimises. It measures how badly the neighbour probabilities in 2D differ from those in the original space |
| Student t distribution | The heavy tailed curve used for similarities in 2D. It is the t in t-SNE and it lets clusters spread apart instead of piling up in the centre |

### 3.2 Fundamental principles

PCA covered earlier compresses data using straight linear axes and tries to keep large distances. t-SNE does the opposite. It cares mainly about who is near whom and gives up on keeping large distances accurate. That is why it separates clusters so well and also why the gaps between clusters on a t-SNE plot should not be read as real distances.

![PCA covered earlier compressing data using straight linear axes compared with t-SNE preserving neighbor relationships even across curved structure](../images/t-sne-visualization/1785931005255-536696674.png)

*This comparison shows exactly what t-SNE adds: a view built around true relationships not forced onto a straight line.*

### 3.3 Important components

- Neighbor relationships the core information t-SNE tries to preserve from the original space.
- Perplexity a setting that balances local detail against overall global structure.
- The embedding the final two-dimensional arrangement a viewer actually sees.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take a dataset where points have a genuine neighbor structure.
> - Measure which points are close neighbors in the original space.
> - Arrange points in two dimensions preserving those neighbor relationships.
> - Genuine clusters separate clearly even if originally curved.

### 4.2 Internal processing

Internally t-SNE works in three stages. First for every point it turns distances to other points into neighbour probabilities using a Gaussian curve whose width is chosen to match the perplexity. Second it places all points randomly or from a PCA start in two dimensions and computes similar probabilities there using the Student t curve. Third it moves the 2D points step by step with gradient descent to reduce the KL divergence between the two sets of probabilities. scikit-learn uses the Barnes Hut approximation so each step costs about n log n instead of n squared.

![Taking a dataset where points have a genuine neighbor structure measuring which points are close neighbors in the original space arranging points in two dimensions preserving those neighbor relationships genuine clusters separate clearly even if originally curved](../images/t-sne-visualization/1785931006785-335379488.png)

*This flow is exactly the practical process behind building a t-SNE visualization.*

### 4.3 Data flow

Follow the shapes in the code below. The digits dataset has 1797 images of 64 pixels each. It is scaled then reduced to 30 components with PCA to remove noise and speed things up. t-SNE then turns the 1797 by 30 array into 1797 by 2. Compared with PCA alone this view usually separates groups far more clearly because it can follow curved structure and focuses on keeping true neighbours together.

![Why use t-SNE over PCA for cluster exploration including revealing a curved cluster structure PCA's straight axes would miss grouping truly similar points close together visually and often producing a clearer more separated cluster view](../images/t-sne-visualization/1785931008346-72456217.png)

*Recognizing these benefits together is exactly what a developer needs to see why t-SNE is often the better tool specifically for spotting clusters.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A dataset needing a clear view of genuine cluster structure has neighbor relationships measured and preserved while reducing to two dimensions. Points arrange so genuine neighbors stay close in the final view letting clusters be reviewed clearly for further analysis or labeling.

![A dataset needing a clear view of genuine cluster structure neighbor relationships measured and preserved while reducing to two dimensions points arranged so genuine neighbors stay close in the final view clusters reviewed clearly for further analysis or labeling](../images/t-sne-visualization/1785931009958-112221403.png)

*This end-to-end view is exactly how t-SNE fits into a real exploratory analysis needing a clear cluster view.*

### 5.2 Component interaction

- The next lesson covers clustering visualization formally grouping and labeling the clusters found.
- This builds directly on PCA visualization covered in the previous lesson.
- It also connects to feature relationship analysis covered in the Statistical Visualization module that sometimes follows up on a cluster found through t-SNE.

### 5.3 Scalability considerations

t-SNE is much slower than PCA. A few thousand points take seconds while a few hundred thousand can take many minutes or need a faster library. The usual recipe is to reduce to about 30 to 50 dimensions with PCA first and to sample rows when the dataset is very large. The openTSNE library and UMAP both scale to much bigger datasets.

### 5.4 Where it fits in production

Data science teams use t-SNE for exploratory cluster discovery and for checking embeddings. It is rarely part of a live pipeline because scikit-learn's TSNE has no transform method. You cannot place a new point into an existing plot without rerunning the whole thing. When that is needed teams use UMAP or a parametric method instead.

---

## 6. Examples

### 6.1 Beginner example

Running t-SNE on the four iris measurements. Notice that the estimator only has fit_transform. There is no separate transform step for new rows.

```python
from sklearn.datasets import load_iris
from sklearn.manifold import TSNE
from sklearn.preprocessing import StandardScaler

iris = load_iris()
X_scaled = StandardScaler().fit_transform(iris.data)

tsne = TSNE(n_components=2, perplexity=30, random_state=42)
embedding = tsne.fit_transform(X_scaled)

print("Before:", X_scaled.shape, "After:", embedding.shape)
print("Has a transform method:", hasattr(tsne, "transform"))

# Output
# Before: (150, 4) After: (150, 2)
# Has a transform method: False
```

Setting random_state makes the result repeatable. Without it every run starts from a different random layout and the picture can rotate flip or move clusters around even though the neighbour structure is the same.

### 6.2 Intermediate example

Trying different perplexity values on the same 600 digit images and measuring how well the true digit groups separate in each embedding using the silhouette score where higher means better separated groups.

```python
from sklearn.datasets import load_digits
from sklearn.manifold import TSNE
from sklearn.metrics import silhouette_score

X, y = load_digits(return_X_y=True)
X, y = X[:600], y[:600]

for perplexity in [5, 30, 100]:
    embedding = TSNE(perplexity=perplexity, random_state=0).fit_transform(X)
    score = silhouette_score(embedding, y)
    print(f"perplexity {perplexity:>3}: separation score {score:.2f}")

# Output
# perplexity   5: separation score 0.48
# perplexity  30: separation score 0.53
# perplexity 100: separation score 0.41
```

A very small perplexity looks only at a handful of neighbours and can break one real group into several small islands. A very large one blurs neighbouring groups together. Mid range values usually work best which is why 30 is the default. The exact scores can differ slightly on your machine because the optimisation runs on several threads but the pattern stays the same.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A data scientist explores a dataset of user behavior embeddings using t-SNE discovering four clearly separated clusters that a prior PCA view had shown only as a single blended blob leading to a new more targeted segmentation.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete t-SNE visualization of the 64 pixel digits dataset with a PCA step in front. It also measures how well the ten digit groups separate in plain PCA versus t-SNE.

```python
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from sklearn.datasets import load_digits
from sklearn.decomposition import PCA
from sklearn.manifold import TSNE
from sklearn.metrics import silhouette_score
from sklearn.preprocessing import StandardScaler


def build_tsne_plot(X, labels, perplexity=30):
    X_scaled = StandardScaler().fit_transform(X)
    X_reduced = PCA(n_components=30, random_state=0).fit_transform(X_scaled)
    tsne = TSNE(n_components=2, perplexity=perplexity, init="pca", random_state=0)
    embedding = tsne.fit_transform(X_reduced)

    fig, ax = plt.subplots(figsize=(6, 5))
    points = ax.scatter(embedding[:, 0], embedding[:, 1], c=labels, cmap="tab10", s=8)
    fig.colorbar(points, ax=ax, label="Digit")
    ax.set_title(f"t-SNE of handwritten digits (perplexity {perplexity})")
    return fig, embedding, tsne


if __name__ == "__main__":
    X, y = load_digits(return_X_y=True)
    print("Input shape:", X.shape)

    fig, embedding, tsne = build_tsne_plot(X, y)
    fig.savefig("tsne_visualization.png", dpi=120)
    print("Embedding shape:", embedding.shape)
    print("Final KL divergence:", round(tsne.kl_divergence_, 2))

    pca_2d = PCA(n_components=2).fit_transform(StandardScaler().fit_transform(X))
    print("Separation score PCA 2D:", round(silhouette_score(pca_2d, y), 2))
    print("Separation score t-SNE 2D:", round(silhouette_score(embedding, y), 2))

# Output
# Input shape: (1797, 64)
# Embedding shape: (1797, 2)
# Final KL divergence: 0.83
# Separation score PCA 2D: 0.05
# Separation score t-SNE 2D: 0.49
```

### 7.2 Code explanation

- StandardScaler followed by PCA with 30 components removes noise and makes t-SNE faster. This is the standard recipe from the original t-SNE paper.
- TSNE with init set to pca starts from a sensible layout which gives more stable results. learning_rate is auto by default in current scikit-learn.
- kl_divergence_ is the final value of the score t-SNE minimised. It is useful for comparing runs with the same perplexity but not across different perplexities.
- silhouette_score measures how tightly each digit group sits together compared with other groups. The PCA view scores about 0.05 while t-SNE scores about 0.49 which matches what you see on the two charts.
- Older tutorials pass n_iter. In current scikit-learn that parameter is called max_iter and the old name has been removed.

### 7.3 Best coding practices

- Try a few different perplexity values since the right setting depends on the dataset's size and structure.
- Consider reducing dimensions with PCA first for a very wide or large dataset before applying t-SNE.
- Always set random_state when you share a plot so others can reproduce it.
- Use the true labels only for colouring. t-SNE itself never sees them so any separation you see came from the features.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Scikit-learn providing the TSNE class for computing a t-SNE embedding directly.
- openTSNE a faster t-SNE implementation that also supports adding new points to an existing embedding.
- UMAP from the umap-learn package an alternative that is usually faster keeps more global structure and has a transform method.

### 8.2 Frameworks

In scikit-learn TSNE lives in sklearn.manifold next to Isomap and other manifold learning methods. The documentation has a comparison of manifold learning methods on the same datasets which is a good way to see how each one behaves.

### 8.3 Tools

The TensorFlow Embedding Projector runs t-SNE in the browser on any embeddings you upload. Scanpy offers sc.tl.tsne for single cell data. Plotly Express can show the 2D embedding as an interactive scatter so you can hover over a point and see which text or image it came from.

### 8.4 When to use each

Use t-SNE when cluster structure is the main question and PCA's straight line view leaves groups overlapping. Use PCA when speed explained variance or projecting new data matters more. Use UMAP when you need t-SNE style clusters on a very large dataset or need to add new points later.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- t-SNE reveals a curved cluster structure that PCA's straight axes would miss.
- It often produces a clearer more visually separated cluster view than PCA alone.

### 9.2 Drawbacks

- t-SNE is slower than PCA and scales less well to very large datasets.
- Distances between separate clusters in a t-SNE plot are not reliably meaningful. Only who sits next to whom is.
- Cluster sizes are not meaningful either. t-SNE tends to expand dense clusters and shrink sparse ones so a big blob does not mean a big spread.
- There is no transform for new points and the axes have no meaning so you cannot label them like PCA components.

### 9.3 Trade-offs

t-SNE trades speed and simple interpretability for a much clearer view of genuine possibly curved cluster structure.

### 9.4 Common mistakes

- Interpreting the distance between two separate clusters in a t-SNE plot as meaningful when only local neighbourhoods are reliable.
- Using a single perplexity value without trying a few others to check the result's stability.
- Reading clusters out of random noise. With a very low perplexity t-SNE can draw small clumps even when the data has no real groups.
- Trying to fit t-SNE on training data and apply it to test data. TSNE in scikit-learn has no transform method.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is to try several perplexity values, fix the random seed and treat a t-SNE view as an exploratory tool not a precise geometric measurement. The Distill article How to Use t-SNE Effectively is the usual reference teams point new members to.

### 10.2 Optimization techniques

Reduce a very wide dataset with PCA first then apply t-SNE on the reduced result to save computation time.

### 10.3 Performance recommendations

Sample a very large dataset before applying t-SNE since it scales poorly to a huge number of points.

---

## 11. Real Company Usage

### 11.1 The original paper

Laurens van der Maaten and Geoffrey Hinton introduced t-SNE in the Journal of Machine Learning Research in 2008. Their plots of MNIST handwritten digits separating into ten clean groups made the method famous.

### 11.2 Single cell biology

t-SNE plots became a standard figure in single cell RNA sequencing and cytometry papers. The viSNE tool published in 2013 used it to map immune cells and Scanpy still offers it next to UMAP.

### 11.3 Visualising CNN features

Andrej Karpathy published a well known t-SNE map of ImageNet images arranged by the features of a convolutional network. Similar looking images such as dogs or boats ended up next to each other.

### 11.4 TensorFlow Embedding Projector

Google's open source Embedding Projector lets anyone load word or sentence embeddings and switch between PCA t-SNE and UMAP. It is commonly used to inspect embeddings before building search.

### 11.5 Distill guidance

The 2016 Distill article How to Use t-SNE Effectively by Wattenberg Viégas and Johnson showed interactively how perplexity changes the picture and why cluster sizes and gaps can mislead.

### 11.6 scikit-learn documentation

The scikit-learn gallery includes a manifold learning example on the digits dataset comparing t-SNE with PCA Isomap and other methods. It is a good place to check current parameter names.

### 11.7 Production architecture

A typical production architecture uses t-SNE inside exploratory notebooks following a PCA-based first pass before a chosen cluster structure informs a downstream model.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small script that draws a PCA view and a t-SNE view of the digits dataset side by side and compares how well the groups separate.

### 12.2 Step-by-step implementation

1. Load the digits dataset from scikit-learn and scale the features.
2. Build a PCA 2D view and a t-SNE view with a PCA 30 step in front and plot them side by side coloured by digit.
3. Compute the silhouette score of each view using the true digit labels.
4. Rerun t-SNE with perplexity 5 30 and 100 and note how the picture and the score change.
5. Write two sentences on which digits stay mixed in both views and why that might be.

### 12.3 Production-ready approach

A production-ready approach tries a few perplexity values reduces very wide data with PCA first and treats results as exploratory rather than precise.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is interpreting the distance between two separate t-SNE clusters or the size of a cluster as meaningful. This leads to false conclusions about how different or how varied those groups actually are.

### 13.2 Debugging techniques

When a t-SNE plot looks unstable or hard to interpret try a different perplexity value or a different random seed. Clusters that appear in every run are real. Clusters that appear in only one run are probably noise.

### 13.3 Monitoring

t-SNE is not a monitoring tool because each run gives a different layout and new points cannot be added. To watch embeddings drift over time track numbers such as average distance to cluster centres and use t-SNE only for occasional visual checks.

### 13.4 Logging

Log the perplexity and random seed used to generate each t-SNE visualization supporting reproducibility of the analysis.

### 13.5 Security

Ensure a t-SNE visualization built from sensitive features respects appropriate access controls before being shared.

### 13.6 Cost optimization

Reducing dimensions with PCA before applying t-SNE and sampling very large datasets saves a lot of compute time. For datasets with hundreds of thousands of rows switching to openTSNE or UMAP is usually cheaper than waiting for scikit-learn.

---

## 14. Summary

### 14.1 Key takeaways

- t-SNE preserves neighbor relationships from the original data revealing clusters PCA's straight axes can miss.
- It is slower than PCA and works best on a sampled or pre-reduced dataset.
- Distances between separate clusters in a t-SNE plot are not reliably meaningful.

### 14.2 Important points to remember

- Try several perplexity values to check the stability of a t-SNE result.
- Reduce very wide data with PCA first before applying t-SNE.
- The next lesson covers clustering visualization formally grouping and labeling the clusters found.

### 14.3 Quick revision

t-SNE preserves original neighbor relationships revealing genuine clusters even when their structure is curved rather than straight. The next lesson covers clustering visualization formally grouping and labeling the clusters found.

