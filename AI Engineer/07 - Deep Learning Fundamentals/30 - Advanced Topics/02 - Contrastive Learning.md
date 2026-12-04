# Contrastive Learning

*AI Engineer › Deep Learning Fundamentals › Advanced Topics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/contrastive-learning

The previous lesson covered self-supervised learning creating training signal from unlabeled data. This lesson covers contrastive learning a specific self-supervised approach that learns by comparing examples against each other.

![A similar pair pulled close in representation space while a dissimilar pair is pushed apart](../images/contrastive-learning/1785844416477-205216684.png)

*This is exactly what contrastive learning does: it shapes representations by pulling similar things together and pushing different things apart.*

---

## 1. Introduction

### 1.1 What is it?

Contrastive learning trains an encoder so that related inputs get nearby embeddings and unrelated inputs get distant ones. In self-supervised form the related pair (a positive pair) is two augmented views of the same image or an image and its own caption. Every other item in the batch acts as a negative. The model never sees a class label. It only learns which things belong together.

### 1.2 Why does it exist?

Pretext tasks like rotation prediction teach features that are only loosely tied to meaning. Contrastive learning asks directly for the property we want in an embedding: same content means close vectors. SimCLR (Google 2020) showed that this simple objective with strong augmentation got close to supervised ImageNet features while using no labels during pretraining.

### 1.3 Why should you learn it?

The same loss trains CLIP (from the Multimodal Deep Learning module) and most text embedding models used in RAG and semantic search. If you fine-tune an embedding model for your own search system you will almost certainly use a contrastive loss with in-batch negatives.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Learning to recognize a friend's voice partly comes from noticing which voices sound similar to theirs and which sound clearly different. Contrastive learning teaches a model in this same way by comparing similar and different examples.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants to learn meaningful representations of images or text without needing explicit category labels for every example. Contrastive learning solves this by training the model to recognize which examples are similar and which are different.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without contrastive learning learning meaningful representations from unlabeled data would rely on less direct pretext tasks that may not capture similarity as effectively.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Contrastive learning | Training by pulling related examples together and pushing unrelated ones apart in embedding space |
| Anchor | The example whose embedding we compare against others |
| Positive pair | Two examples that should be close such as two augmented views of one image |
| Negative pair | Two examples that should be far apart such as views of two different images |
| In-batch negatives | Using all other items in the same batch as negatives so no extra sampling is needed |
| InfoNCE (NT-Xent) loss | A softmax cross entropy over similarities where the correct class is the positive item |
| Temperature | A number that divides the similarities before softmax. Lower values make the loss focus on hard negatives |

### 3.2 Fundamental principles

Similar examples have their representations pulled closer together. Different examples have their representations pushed farther apart.

![Similar examples having their representations pulled closer together and different examples having their representations pushed farther apart](../images/contrastive-learning/1785783576017-140892958.png)

*This pulling and pushing process is exactly what defines contrastive learning and shapes the resulting representation space.*

### 3.3 Important components

- An augmentation pipeline or paired data (image and caption, question and answer) that defines positive pairs.
- An encoder such as a ResNet, ViT or transformer text model that produces embeddings.
- A small projection head used only during training. SimCLR found features before this head transfer better.
- A similarity measure, almost always cosine similarity on L2 normalised vectors.
- A contrastive loss such as InfoNCE with a temperature.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Create positive pairs often through data augmentation and negative pairs from otherwise unrelated examples.
> - Pass all these examples through the model to get their representations.
> - Train the model to make positive pairs closer together and negative pairs farther apart.
> - Use the resulting representation space for downstream tasks.

### 4.2 Internal processing

For a batch of N images SimCLR makes two augmented views of each image (random crop, colour jitter, blur) giving 2N views. Each view has exactly one positive (its twin) and 2N minus 2 negatives. The loss computes cosine similarity between every pair, divides by the temperature and applies cross entropy where the correct answer is the twin. In effect each view must pick out its twin from the whole batch.

![An original image having two augmented versions created with the model learning these two versions are similar](../images/contrastive-learning/1785783577482-848585390.png)

*This use of data augmentation to automatically create positive pairs is a common effective way contrastive learning generates its own training signal.*

### 4.3 Data flow

Pairs of examples flow through the model to produce representations and the distance between these representations flows into a loss function that pulls similar pairs together and pushes different pairs apart.

### 4.4 The InfoNCE loss

For an anchor embedding a with positive p and negatives n1 to nk the loss is: loss = −log( exp(sim(a,p)/τ) / (exp(sim(a,p)/τ) + Σ exp(sim(a,ni)/τ)) ). This is ordinary cross entropy where the positive is the correct class among k + 1 choices. With random embeddings the loss starts near log(k + 1). Typical temperatures are between 0.05 and 0.5. CLIP learns its temperature as a parameter.

MoCo (Meta 2019) avoids huge batches by keeping a queue of past embeddings as extra negatives from a slowly updated momentum encoder. BYOL and DINO later showed that negatives can be dropped altogether if collapse is prevented in other ways.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covered pulling similar examples closer and pushing different ones apart. The next lesson covers metric learning learning a general distance for comparing examples.

![This lesson covering pulling similar examples closer and pushing different ones apart and the next lesson covering metric learning as a general distance for comparing examples](../images/contrastive-learning/1785783578907-169093589.png)

*Metric learning covered next generalizes the core idea behind contrastive learning into a broader family of techniques.*

### 5.2 Component interaction

- Contrastive learning is one family of the self-supervised learning covered in the previous lesson.
- CLIP from the Multimodal Deep Learning module uses the same InfoNCE loss with images and captions as positive pairs.
- The contrastive loss and triplet loss lessons in the Loss Functions module are the pairwise ancestors of InfoNCE.
- Metric learning in the next lesson uses similar losses but usually with labels to decide who counts as similar.

### 5.3 Scalability considerations

More negatives per anchor usually give better embeddings. SimCLR used batch sizes up to 8,192 and CLIP used 32,768 which needs many GPUs. MoCo's queue and gradient caching are common ways to get many negatives on smaller hardware.

### 5.4 Where it fits in production

Contrastive training sits at the start of most retrieval systems. The trained encoder embeds documents or images offline into a vector index and embeds each query at request time. Nearest neighbour search then finds related items.

---

## 6. Examples

### 6.1 Beginner example

This example shows what InfoNCE measures. Two noisy views of 8 items should match their own twin. When the views are correctly paired the loss is almost zero. When we shuffle the pairing the loss jumps far above the chance level of log 8.

```python
import torch
import torch.nn.functional as F

def info_nce_loss(view_a, view_b, temperature=0.1):
    a = F.normalize(view_a, dim=1)
    b = F.normalize(view_b, dim=1)
    logits = a @ b.T / temperature
    targets = torch.arange(a.shape[0])
    return F.cross_entropy(logits, targets)

torch.manual_seed(0)
images = torch.randn(8, 128)
view_a = images + 0.1 * torch.randn(8, 128)
view_b = images + 0.1 * torch.randn(8, 128)

print(f"matched views : {info_nce_loss(view_a, view_b):.4f}")
print(f"shuffled views: {info_nce_loss(view_a, view_b[torch.randperm(8)]):.4f}")
print(f"chance level  : {torch.log(torch.tensor(8.0)):.4f}")
```

Output:

```text
matched views : 0.0004
shuffled views: 10.0133
chance level  : 2.0794
```

### 6.2 Intermediate example

This is a tiny SimCLR style run on the digits dataset. Each image gets two random views (a one pixel shift, dropped pixels and noise). A small CNN is trained with symmetric InfoNCE and no labels. We then classify test digits with a 1 nearest neighbour lookup using only 50 labelled images.

```python
import torch
import torch.nn as nn
import torch.nn.functional as F
from sklearn.datasets import load_digits
from sklearn.neighbors import KNeighborsClassifier
from sklearn.model_selection import train_test_split

torch.manual_seed(0)
digits = load_digits()
images = torch.tensor(digits.images, dtype=torch.float32).unsqueeze(1) / 16.0
X_train, X_test, y_train, y_test = train_test_split(images, digits.target, test_size=0.3, random_state=0)

def augment(batch):
    shifted = torch.stack([torch.roll(img, shifts=(int(dy), int(dx)), dims=(1, 2))
                           for img, dy, dx in zip(batch, torch.randint(-1, 2, (len(batch),)), torch.randint(-1, 2, (len(batch),)))])
    keep = (torch.rand_like(shifted) > 0.2).float()
    return shifted * keep + 0.1 * torch.randn_like(shifted)

encoder = nn.Sequential(nn.Conv2d(1, 32, 3, padding=1), nn.ReLU(), nn.Conv2d(32, 64, 3, padding=1), nn.ReLU(),
                        nn.AdaptiveAvgPool2d(2), nn.Flatten(), nn.Linear(256, 64))
projector = nn.Sequential(nn.ReLU(), nn.Linear(64, 32))

def info_nce_loss(z_a, z_b, temperature=0.2):
    z_a, z_b = F.normalize(z_a, dim=1), F.normalize(z_b, dim=1)
    logits = z_a @ z_b.T / temperature
    targets = torch.arange(len(z_a))
    return (F.cross_entropy(logits, targets) + F.cross_entropy(logits.T, targets)) / 2

def knn_accuracy(model, n_labels=50):
    with torch.no_grad():
        train_feats = F.normalize(model(X_train[:n_labels]), dim=1).numpy()
        test_feats = F.normalize(model(X_test), dim=1).numpy()
    knn = KNeighborsClassifier(n_neighbors=1).fit(train_feats, y_train[:n_labels])
    return knn.score(test_feats, y_test)

print(f"before training, 1-NN with 50 labels: {knn_accuracy(encoder):.3f}")
optimizer = torch.optim.Adam(list(encoder.parameters()) + list(projector.parameters()), lr=1e-3)
for epoch in range(60):
    order = torch.randperm(len(X_train))
    for start in range(0, len(X_train), 256):
        batch = X_train[order[start:start + 256]]
        loss = info_nce_loss(projector(encoder(augment(batch))), projector(encoder(augment(batch))))
        optimizer.zero_grad()
        loss.backward()
        optimizer.step()
print(f"final contrastive loss: {loss.item():.3f}")
print(f"after training, 1-NN with 50 labels: {knn_accuracy(encoder):.3f}")
```

Output:

```text
before training, 1-NN with 50 labels: 0.726
final contrastive loss: 3.687
after training, 1-NN with 50 labels: 0.781
```

With no labels the encoder's nearest neighbours became more often the same digit. The gain is small here because 8 × 8 digits are tiny and the augmentations are weak. On real photos with crops and colour jitter the effect is much larger.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An e-commerce team builds product search. It takes past search logs where a query led to a purchase and treats each (query, purchased product title) as a positive pair. It fine-tunes a sentence embedding model with in-batch negatives. Queries like "running shoes for flat feet" then land near the right products even when the titles use different words.

---

## 7. Code Implementation

### 7.1 Complete implementation

Modern contrastive learning uses the InfoNCE loss with in-batch negatives rather than a single negative per anchor. Here is a complete SimCLR style NT-Xent loss with a quick check that related views score lower than unrelated ones.

```python
import torch
import torch.nn.functional as F

def nt_xent_loss(z1, z2, temperature=0.5):
    n = z1.shape[0]
    z = F.normalize(torch.cat([z1, z2]), dim=1)
    sim = z @ z.T / temperature
    sim.fill_diagonal_(float("-inf"))
    targets = torch.cat([torch.arange(n, 2 * n), torch.arange(0, n)])
    return F.cross_entropy(sim, targets)

torch.manual_seed(0)
base = torch.randn(16, 128)
z1 = base + 0.3 * torch.randn(16, 128)
z2 = base + 0.3 * torch.randn(16, 128)

print(f"related views  : {nt_xent_loss(z1, z2):.4f}")
print(f"unrelated views: {nt_xent_loss(z1, torch.randn(16, 128)):.4f}")
print(f"log(2N - 1)    : {torch.log(torch.tensor(31.0)):.4f}")
```

Output:

```text
related views  : 1.7648
unrelated views: 3.3778
log(2N - 1)    : 3.4340
```

### 7.2 Code explanation

- torch.cat stacks both views so there are 2N embeddings. F.normalize makes the dot product equal to cosine similarity.
- fill_diagonal_ with minus infinity stops each view from matching itself.
- targets says the positive for view i is view i + N and the other way round. Every other row entry is a negative.
- cross_entropy then pushes each view to give its twin the highest similarity. With unrelated views the loss stays near log(2N − 1) which is chance level.
- The triplet loss (anchor, positive, negative with a margin) from the Loss Functions module uses only one negative per anchor and is better suited to the metric learning covered next.

### 7.3 Best coding practices

- Use meaningful data augmentation to create realistic positive pairs for the target domain.
- Experiment with batch size and the number of negative examples since both significantly affect contrastive learning quality.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch for writing InfoNCE and NT-Xent losses directly as shown above.
- Lightly and solo-learn with ready SimCLR, MoCo, BYOL and DINO implementations for images.
- Sentence Transformers whose MultipleNegativesRankingLoss is InfoNCE with in-batch negatives for text.
- OpenCLIP for training and using CLIP style image and text models.
- pytorch-metric-learning which includes NTXentLoss alongside many metric learning losses.

### 8.2 Frameworks

Large contrastive runs use distributed data parallel training where embeddings are gathered from all GPUs before computing the loss so every GPU sees the full set of negatives.

### 8.3 Tools

UMAP or t-SNE plots show whether similar items cluster. Retrieval metrics like recall@k and nearest neighbour accuracy on a labelled sample give a number to track.

### 8.4 When to use each

Use InfoNCE with in-batch negatives when you have natural pairs (query and answer, image and caption) or good augmentations. Use a released model like CLIP or a sentence embedding model first and fine-tune contrastively only when your domain differs.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Learns meaningful representations without needing explicit category labels.
- Produces representation spaces well suited for similarity-based tasks like search.

### 9.2 Drawbacks

- Often requires large batch sizes or many negative examples for the best results.
- Choosing good data augmentation strategies for creating positive pairs requires care.

### 9.3 Trade-offs

Contrastive learning produces strong similarity-aware representations but often at the cost of needing larger batch sizes or more compute than simpler self-supervised approaches.

### 9.4 Common mistakes

- Using data augmentation that changes an example too drastically to still count as a meaningful positive pair.
- Using too few negative examples weakening the training signal.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses contrastive learning specifically for tasks needing strong similarity-based representations like search and retrieval.

### 10.2 Optimization techniques

Use larger batch sizes where possible since contrastive learning generally benefits from having more negative examples available.

### 10.3 Performance recommendations

Evaluate the learned representation space directly checking that genuinely similar examples end up close together.

---

## 11. Real Company Usage

### 11.1 Google

Google Research published SimCLR (2020) and ALIGN which trained image and text encoders contrastively on about 1.8 billion noisy alt-text pairs. SigLIP later replaced the softmax with a sigmoid loss.

### 11.2 OpenAI

OpenAI's CLIP was trained contrastively on 400 million image and text pairs. Its 2022 paper "Text and Code Embeddings by Contrastive Pre-Training" described the approach behind its embedding models.

### 11.3 Meta

Meta AI introduced MoCo with its momentum encoder and queue of negatives. Its Dense Passage Retrieval (DPR) trained question and passage encoders with in-batch negatives for open domain QA.

### 11.4 Sentence Transformers

The open source Sentence Transformers library trains many popular text embedding models with MultipleNegativesRankingLoss which is a contrastive loss with in-batch negatives.

### 11.5 BAAI BGE

The Beijing Academy of Artificial Intelligence trained its BGE embedding models with large scale contrastive pretraining followed by contrastive fine-tuning with hard negatives.

### 11.6 Microsoft

Microsoft's E5 text embedding models were trained with weakly supervised contrastive pretraining on a large set of text pairs before fine-tuning.

### 11.7 Production architecture

A typical production system trained with contrastive learning powers similarity-based search matching queries against a large collection of stored representations.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a simple contrastive learning model on image pairs and use it to find similar images in a small collection.

### 12.2 Step-by-step implementation

1. Pick an image dataset such as CIFAR-10 and ignore its labels during training.
2. Write an augmentation function with random crops, flips and colour jitter to make two views per image.
3. Train a ResNet-18 with a projection head and the NT-Xent loss from section 7.
4. Drop the projection head, embed all images and search for the top 5 nearest neighbours of a query image.
5. Measure 1 nearest neighbour accuracy with the real labels to confirm the embeddings group the same classes.

### 12.3 Production-ready approach

A production-ready approach evaluates the learned representation space thoroughly on real similarity tasks before relying on it for search or retrieval.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Forgetting to normalise embeddings is the most common bug. The model then raises dot products by growing vector length instead of aligning directions. Others are building targets that point at the wrong twin after concatenation and not masking the self similarity on the diagonal.

### 13.2 Debugging techniques

At the first step the loss should be close to log(2N − 1). If it starts near zero there is a leak (for example both views are identical). If it never falls the augmentation may be too strong or the learning rate too high. Also check that embeddings are not collapsing by printing their standard deviation across the batch.

### 13.3 Monitoring

Monitor representation quality over time especially if the model gets retrained periodically on new data.

### 13.4 Logging

Log the augmentation strategy and batch size used for each contrastive training run for reproducibility.

### 13.5 Security

Review training data for sensitive content before it becomes embedded into a shared contrastive representation space.

### 13.6 Cost optimization

Balance batch size against available compute since larger batches generally improve results but increase per-step cost.

---

## 14. Summary

### 14.1 Key takeaways

- Contrastive learning pulls positive pairs together and pushes negatives apart in embedding space.
- Modern methods use the InfoNCE loss with normalised embeddings, a temperature and in-batch negatives.
- It is a major family of the self-supervised learning covered in the previous lesson and powers CLIP and text embedding models.

### 14.2 Important points to remember

- Data augmentation is commonly used to automatically create positive pairs.
- Larger batch sizes generally provide a richer training signal for contrastive learning.
- The next lesson covers metric learning learning a general distance for comparing examples.

### 14.3 Quick revision

Contrastive learning trains a model by pulling similar examples together and pushing different examples apart producing meaningful representations without needing explicit labels. The next lesson covers metric learning that generalizes this idea of learning a distance for comparing examples across a broader range of techniques.

