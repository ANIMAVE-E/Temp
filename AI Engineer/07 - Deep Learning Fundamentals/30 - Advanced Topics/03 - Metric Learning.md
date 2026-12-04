# Metric Learning

*AI Engineer › Deep Learning Fundamentals › Advanced Topics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/metric-learning

The previous lesson covered contrastive learning which pulls related examples together without labels. This lesson covers metric learning. It is the older and broader field of learning a distance function so that items with the same identity or class end up close and different ones end up far apart.

![Pairs of similar and dissimilar items used to learn a distance function so similar items end up close together](../images/metric-learning/1785844418082-937819056.png)

*This is exactly what metric learning does: it learns a distance function that reflects genuine similarity between items.*

---

## 1. Introduction

### 1.1 What is it?

Metric learning trains a model (usually a neural network encoder) so that a simple distance such as Euclidean or cosine distance between its embeddings reflects the similarity you care about. Two photos of the same person should be close even with different lighting. Photos of two different people should be far apart even when they look alike. Labels or known matching pairs tell the model what counts as similar.

### 1.2 Why does it exist?

Plain distances on raw inputs measure the wrong thing. Two pixel grids of the same face in different light can be further apart than two different faces in the same light. A classifier also cannot help when new classes keep appearing: a phone cannot retrain a 10 class model each time a new person enrols. Metric learning solves both. Once the embedding space is learned any new identity can be compared by distance alone.

### 1.3 Why should you learn it?

Face unlock, signature and person re-identification, product matching, duplicate detection and image search are all built on learned embeddings. The next lesson on few-shot learning also depends directly on comparing embeddings by distance.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> An expert appraiser develops a refined sense of what makes two paintings similar or different going far beyond simply comparing their sizes or colors. Metric learning gives a model this same refined learned sense of similarity for a specific task.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants to compare two faces and determine if they belong to the same person a task where a generic distance measure would perform poorly. Metric learning solves this by learning a distance function specifically tuned for this comparison task.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without metric learning comparing examples would rely on generic distance measures that may not capture the specific notion of similarity a particular task actually needs.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Metric learning | Learning an embedding (or distance function) where distance reflects task specific similarity |
| Embedding space | The vector space the encoder maps inputs into |
| Pair (contrastive) loss | Pulls same class pairs together and pushes different class pairs apart beyond a margin |
| Triplet loss | Requires d(anchor, positive) + margin < d(anchor, negative) |
| Margin | The minimum gap the loss demands between positive and negative distances |
| Hard negative mining | Choosing negatives that are currently closest to the anchor because easy ones give zero loss |
| Verification threshold | The distance below which two items are declared a match |

### 3.2 Fundamental principles

Given two examples a learned distance function measures their similarity. A small distance means the examples are similar while a large distance means they are different.

![Two examples having their similarity measured by a learned distance function with small distance meaning similar and large distance meaning different](../images/metric-learning/1785783653572-760449233.png)

*This learned distance is exactly what metric learning provides tailored specifically to the task at hand rather than relying on a generic fixed measure.*

### 3.3 Important components

- An encoder (CNN, ViT or text transformer) that maps each input to an embedding, usually L2 normalised.
- A distance or similarity such as Euclidean distance or cosine similarity.
- A metric learning loss: pair loss, triplet loss or a margin based softmax like ArcFace or CosFace.
- A sampler that builds batches with several examples per class so positives and hard negatives exist.
- A threshold or nearest neighbour search used at prediction time.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect examples with known similarity relationships like pairs known to be the same or different.
> - Map each example into an embedding space using the model.
> - Train the model so similar examples end up close together and different examples end up far apart.
> - Use the resulting learned distance function to compare new unseen examples.

### 4.2 Internal processing

In each batch the model embeds all examples and computes the full distance matrix. For triplet loss a common recipe (batch hard mining from person re-identification research) picks for each anchor its farthest same class example and its closest different class example. The loss is relu(d_pos − d_neg + margin). Only triplets that still break the margin produce a gradient. ArcFace style losses instead train a classifier over known identities but add an angular margin so that embeddings of one identity form a tight cluster.

### 4.3 Data flow

Pairs or groups of examples flow through the model into an embedding space where their learned distances get compared and refined through training.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A learned distance function supports several applications: face verification recommendation matching and duplicate detection all relying on the same underlying learned similarity measure.

![A learned distance function supporting face verification recommendation matching and duplicate detection](../images/metric-learning/1785783655117-944271113.png)

*This range of applications shows how broadly useful a well-trained metric learning distance function can be.*

### 5.2 Component interaction

- Metric learning uses the contrastive loss and triplet loss you saw in the Loss Functions module.
- Contrastive learning from the previous lesson can be seen as metric learning where positives come from augmentation instead of labels.
- It builds on the Embeddings module since every method here produces a vector representation.
- Few-shot learning in the next lesson classifies new classes by comparing embeddings from a metric learning model.

### 5.3 Scalability considerations

Training cost grows with the number of pairs or triplets so mining strategies matter. At serving time each item is embedded once and stored. For millions of stored items exact comparison is too slow so vector indexes like FAISS or HNSW give fast approximate nearest neighbour search.

### 5.4 Where it fits in production

Production systems use metric learning for tasks like face verification product matching and duplicate content detection.

---

## 6. Examples

### 6.1 Beginner example

Classical metric learning learns a linear transformation of the features. Here three noisy columns with a large scale are added to the Iris flower data. Plain Euclidean distance is dominated by the noise. Scikit-learn's Neighborhood Components Analysis (NCA) learns a projection that keeps the useful directions.

```python
import numpy as np
from sklearn.datasets import load_iris
from sklearn.model_selection import train_test_split
from sklearn.neighbors import KNeighborsClassifier, NeighborhoodComponentsAnalysis
from sklearn.pipeline import make_pipeline

rng = np.random.default_rng(0)
X, y = load_iris(return_X_y=True)
noise = rng.normal(0, 10, size=(len(X), 3))
X_noisy = np.hstack([X, noise])
X_train, X_test, y_train, y_test = train_test_split(X_noisy, y, test_size=0.3, random_state=0, stratify=y)

plain = KNeighborsClassifier(n_neighbors=3).fit(X_train, y_train)
learned = make_pipeline(NeighborhoodComponentsAnalysis(n_components=2, random_state=0),
                        KNeighborsClassifier(n_neighbors=3)).fit(X_train, y_train)

print(f"kNN with plain Euclidean distance: {plain.score(X_test, y_test):.3f}")
print(f"kNN with learned NCA distance    : {learned.score(X_test, y_test):.3f}")
```

Output:

```text
kNN with plain Euclidean distance: 0.489
kNN with learned NCA distance    : 0.911
```

Same data and same kNN classifier. Only the distance changed and accuracy rose from about 49 percent to about 91 percent.

### 6.2 Intermediate example

This snippet shows batch hard mining on six 2D embeddings from two classes. Anchor 3 belongs to class 1 but sits among class 0 points so it gets the largest loss. That is exactly the example training should focus on.

```python
import torch

embeddings = torch.tensor([[0.0, 0.0], [0.2, 0.1], [1.5, 0.0], [0.3, 0.2], [2.0, 2.0], [1.9, 1.8]])
labels = torch.tensor([0, 0, 0, 1, 1, 1])

dist = torch.cdist(embeddings, embeddings)
same = labels[:, None] == labels[None, :]

hardest_positive = (dist * same).max(dim=1).values
hardest_negative = dist.masked_fill(same, float("inf")).min(dim=1).values
margin = 0.5
loss = torch.relu(hardest_positive - hardest_negative + margin)

for i in range(len(labels)):
    print(f"anchor {i}: hardest positive {hardest_positive[i]:.2f}  hardest negative {hardest_negative[i]:.2f}  loss {loss[i]:.2f}")
print(f"batch hard triplet loss: {loss.mean():.3f}")
```

Output:

```text
anchor 0: hardest positive 1.50  hardest negative 0.36  loss 1.64
anchor 1: hardest positive 1.30  hardest negative 0.14  loss 1.66
anchor 2: hardest positive 1.50  hardest negative 1.22  loss 0.78
anchor 3: hardest positive 2.48  hardest negative 0.14  loss 2.83
anchor 4: hardest positive 2.48  hardest negative 2.06  loss 0.91
anchor 5: hardest positive 2.26  hardest negative 1.84  loss 0.92
batch hard triplet loss: 1.459
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Face verification systems store an embedding of each enrolled face. At login the new face is embedded and compared with the stored one. If the distance is under a tuned threshold the person is accepted. Google's FaceNet paper (2015) trained such embeddings with triplet loss and ArcFace (2019) with an additive angular margin loss. Open source tools like InsightFace use these ideas.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete triplet loss training run on the digits dataset treated like a verification problem: are two images the same digit? It reports ROC AUC plus the true match and false match rates at a fixed distance threshold before and after training.

```python
import torch
import torch.nn as nn
import torch.nn.functional as F
from sklearn.datasets import load_digits
from sklearn.metrics import roc_auc_score
from sklearn.model_selection import train_test_split

torch.manual_seed(0)
digits = load_digits()
X = torch.tensor(digits.data, dtype=torch.float32) / 16.0
y = torch.tensor(digits.target)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.3, random_state=0)

model = nn.Sequential(nn.Linear(64, 128), nn.ReLU(), nn.Linear(128, 32))

def embed(x):
    return F.normalize(model(x), dim=1)

def sample_triplets(X, y, n):
    anchor_idx = torch.randint(0, len(X), (n,))
    pos_idx, neg_idx = [], []
    for a in anchor_idx:
        same = (y == y[a]).nonzero().flatten()
        diff = (y != y[a]).nonzero().flatten()
        pos_idx.append(same[torch.randint(0, len(same), (1,))])
        neg_idx.append(diff[torch.randint(0, len(diff), (1,))])
    return X[anchor_idx], X[torch.cat(pos_idx)], X[torch.cat(neg_idx)]

def evaluate_pairs(threshold=0.8):
    g = torch.Generator().manual_seed(1)
    i = torch.randint(0, len(X_test), (4000,), generator=g)
    j = torch.randint(0, len(X_test), (4000,), generator=g)
    with torch.no_grad():
        dist = (embed(X_test[i]) - embed(X_test[j])).norm(dim=1)
    same = y_test[i] == y_test[j]
    auc = roc_auc_score(same.numpy(), -dist.numpy())
    match = dist < threshold
    true_match_rate = match[same].float().mean().item()
    false_match_rate = match[~same].float().mean().item()
    return f"AUC {auc:.3f}, true match rate {true_match_rate:.3f}, false match rate {false_match_rate:.3f}"

loss_fn = nn.TripletMarginLoss(margin=0.5)
optimizer = torch.optim.Adam(model.parameters(), lr=1e-3)
print("before training:", evaluate_pairs())
for step in range(500):
    anchor, positive, negative = sample_triplets(X_train, y_train, 64)
    loss = loss_fn(embed(anchor), embed(positive), embed(negative))
    optimizer.zero_grad()
    loss.backward()
    optimizer.step()
print(f"triplet loss at the end: {loss.item():.3f}")
print("after training: ", evaluate_pairs())
```

Output:

```text
before training: AUC 0.804, true match rate 0.962, false match rate 0.892
triplet loss at the end: 0.003
after training:  AUC 0.994, true match rate 0.921, false match rate 0.004
```

### 7.2 Code explanation

- embed returns L2 normalised vectors so all distances fall between 0 and 2.
- sample_triplets picks a random anchor, a random image of the same digit and a random image of a different digit.
- TripletMarginLoss is PyTorch's built in relu(d(a,p) − d(a,n) + margin).
- Before training the threshold accepts almost every pair so the false match rate is 0.892. After training same digit pairs are close and different digit pairs are far so false matches drop to 0.004.
- AUC measures ranking quality for every possible threshold. A threshold then trades true matches against false matches and is tuned on validation data.

### 7.3 Best coding practices

- Normalise embeddings and use cosine or Euclidean distance on the unit sphere.
- Build batches with P classes × K examples each so every anchor has positives and hard negatives.
- Pick the verification threshold on a validation set for the false match rate your product can accept.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pytorch-metric-learning with TripletMarginLoss, ArcFaceLoss, miners such as BatchHardMiner and accuracy calculators.
- PyTorch's built in nn.TripletMarginLoss and nn.CosineEmbeddingLoss.
- scikit-learn's NeighborhoodComponentsAnalysis for classical linear metric learning.
- Sentence Transformers with triplet and contrastive losses for text.
- FAISS for fast nearest neighbour search over the learned embeddings.

### 8.2 Frameworks

Metric learning needs no special framework. Any PyTorch or TensorFlow training loop works as long as the sampler gives several examples per class in each batch.

### 8.3 Tools

Nearest neighbor search tools work well alongside metric learning helping quickly find the most similar examples in a large collection.

### 8.4 When to use each

Use metric learning whenever a task fundamentally depends on comparing examples for similarity like verification search or matching.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Learns a distance function tailored specifically to the task often outperforming generic distance measures.
- Supports a wide range of practical similarity-based applications.

### 9.2 Drawbacks

- Requires training data with known similarity relationships to learn from.
- The learned distance function may not generalize well to examples very different from the training data.

### 9.3 Trade-offs

A learned distance function often captures task-specific similarity better than a generic measure but it requires appropriate training data reflecting the true similarity relationships needed.

### 9.4 Common mistakes

- Training on similarity relationships that do not match the real target application.
- Choosing an inappropriate distance measure for the specific embedding space produced.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses metric learning specifically for tasks where comparing examples for similarity is central like verification and search.

### 10.2 Optimization techniques

Use hard negative mining focusing training on the most challenging easily confused examples to strengthen the learned distance function.

### 10.3 Performance recommendations

Evaluate the learned distance function directly on realistic similarity comparisons representative of the actual target application.

---

## 11. Real Company Usage

### 11.1 Google

Google's FaceNet (2015) introduced triplet loss training with online hard negative mining for face recognition.

### 11.2 OpenAI

OpenAI's embedding API returns normalised vectors meant to be compared with cosine similarity. That is the same compare by distance idea used in metric learning.

### 11.3 Meta

Meta's DeepFace (2014) research and its open source FAISS library for similarity search are both widely cited in this field.

### 11.4 Netflix

Recommendation systems at many companies including Netflix use learned item and user embeddings where closeness means similar taste.

### 11.5 Amazon

Amazon Rekognition offers face comparison that returns a similarity score which the caller compares to a threshold.

### 11.6 Microsoft

Azure AI Face offers verification that decides whether two faces belong to the same person using a confidence score.

### 11.7 Production architecture

A typical production system trained with metric learning computes and stores embeddings for a large collection then compares new queries against these using the learned distance function.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a simple verification system that uses a learned distance function to determine whether two examples match.

### 12.2 Step-by-step implementation

1. Train a metric learning model on labeled pairs of matching and non-matching examples.
2. Compute embeddings for a set of new test examples.
3. Measure the distance between pairs of these embeddings.
4. Set a threshold to decide whether a pair counts as a match.

### 12.3 Production-ready approach

A production-ready approach validates the learned distance function's matching accuracy carefully before relying on it for critical verification tasks.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Typical bugs are sampling batches with only one example per class so no positive exists, forgetting to normalise embeddings and evaluating with a threshold tuned on the test set. Embedding collapse where all vectors become nearly equal also happens when the margin is too large or the learning rate too high.

### 13.2 Debugging techniques

If matching accuracy seems poor inspect the training data for similarity relationships that may not reflect the real target application.

### 13.3 Monitoring

Monitor false match and missed match rates in production adjusting the similarity threshold as needed.

### 13.4 Logging

Log similarity scores and matching decisions helping diagnose and improve threshold settings over time.

### 13.5 Security

For sensitive applications like face verification carefully validate accuracy and fairness across diverse populations.

### 13.6 Cost optimization

Precompute and cache embeddings for a stored collection avoiding redundant computation for repeated similarity comparisons.

---

## 14. Summary

### 14.1 Key takeaways

- Metric learning trains a model to learn a distance function for comparing examples.
- It uses losses such as pair contrastive loss, triplet loss and ArcFace, usually with labels or known matching pairs.
- It powers practical applications like verification search and recommendation matching.

### 14.2 Important points to remember

- The learned distance function should reflect the true similarity relationships needed for the target task.
- Hard negative mining can strengthen the quality of the learned distance function.
- The next lesson covers few-shot learning using this kind of comparison to learn from very little data.

### 14.3 Quick revision

Metric learning trains a model to learn a distance function letting it measure similarity between examples tailored specifically to the target task. The next lesson covers few-shot learning that uses this kind of similarity comparison to learn effectively from very little labeled data.

