# GloVe

*AI Engineer › Deep Learning Fundamentals › Embeddings* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/glove

The previous lesson covered Skip-Gram that learns word vectors from local context windows. This lesson covers GloVe that learns word vectors from global word co-occurrence statistics across an entire corpus instead.

![Global word co-occurrence counts across a corpus used directly to produce embeddings as in GloVe](../images/glove/1785844006469-724862662.png)

*This is exactly what GloVe does: it builds embeddings directly from global word co-occurrence statistics.*

---

## 1. Introduction

### 1.1 What is it?

GloVe short for Global Vectors for Word Representation was introduced by Jeffrey Pennington Richard Socher and Christopher Manning at Stanford in 2014. It first counts how often every pair of words appears near each other across the whole corpus. It then learns word vectors so that the dot product of two vectors comes close to the logarithm of how often those two words co-occurred.

### 1.2 Why does it exist?

Before GloVe there were two families of methods. Count based methods such as latent semantic analysis used global statistics of the whole corpus but did poorly on analogy tasks. Prediction based methods such as Word2Vec did well on analogies but learned one window at a time and never used the total counts directly. GloVe was designed to get the best of both: it learns from the global count matrix in one go while still producing vectors with clean linear structure like king minus man plus woman close to queen.

### 1.3 Why should you learn it?

GloVe vectors are still a standard baseline for text classification and a common interview topic. Its objective is a neat example of turning raw statistics into a learning problem. Understanding it also explains why many older natural language processing systems relied on the pretrained GloVe files released by Stanford.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Imagine a cricket fan who keeps a tally book while reading the sports page every day. Each time a word appears within a few words of **bat** they add a mark next to it. After one day the tally is noisy. After a full year words like **ball** **innings** and **stumps** have far more marks than **election**. GloVe works the same way: it still looks at nearby words inside a window but it adds up these counts over the entire corpus before learning anything.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants high-quality ready-to-use word vectors without training their own model from scratch. GloVe provides exactly this offering pretrained vectors trained on massive corpora that work well across many tasks.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a global approach like GloVe word vector methods might miss useful statistical patterns that only become visible when looking across an entire large corpus.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| GloVe | Global Vectors a method that learns word embeddings from corpus wide co-occurrence counts |
| Context window | The few words on each side of a word that count as co-occurring with it (the original paper used up to 10) |
| Co-occurrence matrix X | A table where X_ij is the weighted number of times word j appears in the window of word i |
| Global statistics | Counts added up over the entire corpus instead of being used one window at a time |
| Word vector w and context vector w~ | Two vectors learned for every word; the final embedding is usually their sum |
| Bias terms b and b~ | One scalar per word that absorbs how frequent the word is overall |
| Weighting function f(x) | Gives rare pairs less weight and caps the weight of very frequent pairs |

### 3.2 Fundamental principles

GloVe starts with an entire text corpus. It slides a small window over the text and adds up how often each pair of words appears together. A pair that is d words apart adds 1/d to the count so closer words matter more. The summed counts form the global co-occurrence matrix X.

![An entire text corpus being used to count how often word pairs appear together building a global word co-occurrence matrix](../images/glove/1785774259136-143398843.png)

*This co-occurrence matrix is the foundation GloVe uses to learn its final word vectors.*

The key insight in the paper is that ratios of co-occurrence probabilities carry meaning better than raw counts. The table below uses the numbers reported by the GloVe authors for the words ice and steam on a 6 billion token corpus.

| Probe word k | P(k \| ice) | P(k \| steam) | Ratio |
|---|---|---|---|
| solid | 1.9 × 10⁻⁴ | 2.2 × 10⁻⁵ | 8.9 |
| gas | 6.6 × 10⁻⁵ | 7.8 × 10⁻⁴ | 0.085 |
| water | 3.0 × 10⁻³ | 2.2 × 10⁻³ | 1.36 |
| fashion | 1.7 × 10⁻⁵ | 1.8 × 10⁻⁵ | 0.96 |

A large ratio means the probe word belongs with ice. A small ratio means it belongs with steam. A ratio near 1 means the word is either related to both (water) or to neither (fashion). GloVe is built so that differences between word vectors capture exactly these ratios.

### 3.3 Important components

- A sparse co-occurrence matrix X built once from the whole corpus with distance weighted counts.
- A weighted least squares objective that makes the dot product of two word vectors plus their biases match the log of their co-occurrence count.
- A weighting function f(x) that stops very rare and very common pairs from dominating the training.
- Two sets of vectors (word and context) whose sum becomes the final embedding used downstream.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Tokenise the corpus and build a vocabulary (the 6B release keeps the 400 thousand most frequent words).
> - Slide a window over the text and add 1/d for every pair of words d positions apart to build X.
> - Keep only the nonzero entries of X since log 0 is undefined.
> - Initialise random word vectors context vectors and biases.
> - Minimise the weighted squared error between w_i · w~_j + b_i + b~_j and log X_ij using AdaGrad.
> - Add the word and context vectors to get the final embeddings and use them downstream.

### 4.2 Internal processing

The training objective is J = Σ over nonzero pairs f(X_ij) (w_i · w~_j + b_i + b~_j − log X_ij)². In words every observed pair of words pushes its two vectors so that their dot product plus biases equals the log of how often they co-occurred. The log turns ratios of counts into differences of vectors which is where the linear analogy structure comes from.

- f(x) = (x / x_max)^α when x < x_max and 1 otherwise. The paper used x_max = 100 and α = 0.75.
- Pairs that never co-occur are skipped because log 0 is undefined. This is also what keeps training cheap.
- The biases b_i and b~_j soak up how common each word is so the vectors can focus on meaning.
- Because X is symmetric w and w~ end up nearly equivalent so the paper adds them to get the final vector.

### 4.3 Data flow

The entire corpus flows into building the co-occurrence matrix first. Then that matrix flows into the training process that produces the final word vectors.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Word2Vec covered in earlier lessons learns from local context windows. GloVe learns from global word co-occurrence counts instead. These are two different ways to learn word vectors.

![Word2Vec learning from local context windows and GloVe learning from global word co-occurrence counts as two ways to learn word vectors](../images/glove/1785774260468-344055907.png)

*Both approaches ultimately produce similar kinds of useful word vectors just by looking at the training data in very different ways.*

### 5.2 Component interaction

- GloVe offers an alternative to the Word2Vec approaches CBOW and Skip-Gram covered in the previous lessons.
- FastText covered in the next lesson builds further on ideas similar to GloVe and Word2Vec.
- GloVe vectors can plug into the same downstream architectures as any other word embedding covered earlier in this module.

### 5.3 Scalability considerations

The full matrix is huge on paper. A 400 thousand word vocabulary gives 160 billion possible pairs. In practice most pairs never co-occur so X is stored sparsely and training cost grows with the number of nonzero entries rather than the vocabulary size squared. Building X for a large corpus still needs a lot of RAM which is why the original C tool shuffles and processes the counts in chunks. Pretrained GloVe vectors avoid this cost for most users.

### 5.4 Where it fits in production

Many production systems use publicly available pretrained GloVe vectors directly without ever needing to train their own from scratch.

---

## 6. Examples

### 6.1 Beginner example

Loading pretrained GloVe vectors through Gensim and looking up a word. Install Gensim first with pip install gensim. The first call downloads about 130 MB and caches it in ~/gensim-data.

```python
import gensim.downloader as api

glove_vectors = api.load("glove-wiki-gigaword-100")

print(glove_vectors.vector_size)
print(glove_vectors["cat"][:5])
print(glove_vectors.most_similar("cat", topn=5))
print(glove_vectors.most_similar(positive=["king", "woman"], negative=["man"], topn=1))
```

For glove-wiki-gigaword-100 the vector size is 100. The nearest neighbours of cat are animal words with dog at the top and the analogy query returns queen. Exact similarity scores depend on the file version.

### 6.2 Intermediate example

Using GloVe vectors as a frozen embedding layer for a tiny PyTorch sentiment classifier. Toy four dimensional vectors stand in for the real 100 or 300 dimensional ones so the code runs instantly. Only the final linear layer is trained.

```python
import numpy as np
import torch
import torch.nn as nn

glove = {
    "good": [0.9, 0.1, 0.0, 0.2],
    "great": [0.8, 0.2, 0.1, 0.1],
    "bad": [-0.9, 0.1, 0.0, 0.2],
    "awful": [-0.8, 0.0, 0.1, 0.1],
    "movie": [0.0, 0.9, 0.3, 0.0],
}
dim = 4
vocab = ["<pad>", "<unk>"] + list(glove)
word_to_id = {w: i for i, w in enumerate(vocab)}

weights = np.zeros((len(vocab), dim), dtype=np.float32)
for w, vec in glove.items():
    weights[word_to_id[w]] = vec

embedding = nn.Embedding.from_pretrained(torch.tensor(weights), freeze=True, padding_idx=0)

class GloveClassifier(nn.Module):
    def __init__(self):
        super().__init__()
        self.embedding = embedding
        self.fc = nn.Linear(dim, 2)

    def forward(self, ids):
        mask = (ids != 0).unsqueeze(-1).float()
        vecs = self.embedding(ids) * mask
        mean = vecs.sum(1) / mask.sum(1)
        return self.fc(mean)

def encode(text, length=4):
    ids = [word_to_id.get(w, 1) for w in text.split()][:length]
    return ids + [0] * (length - len(ids))

texts = ["good movie", "great movie", "bad movie", "awful movie"]
labels = torch.tensor([1, 1, 0, 0])
x = torch.tensor([encode(t) for t in texts])

torch.manual_seed(0)
model = GloveClassifier()
opt = torch.optim.Adam(model.fc.parameters(), lr=0.1)
for step in range(100):
    loss = nn.functional.cross_entropy(model(x), labels)
    opt.zero_grad()
    loss.backward()
    opt.step()

test = torch.tensor([encode("great film"), encode("awful film")])
print("trainable params", sum(p.numel() for p in model.parameters() if p.requires_grad))
print("predictions", model(test).argmax(1).tolist())
```

```text
trainable params 10
predictions [1, 0]
```

The model has never seen the word film and maps it to the unknown vector. It still classifies both test sentences correctly because great and awful already sit close to good and bad in the embedding space. This is the main benefit of pretrained vectors: knowledge from a huge corpus transfers to a tiny labelled dataset.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support team at an Indian fintech wants to route customer emails into ten categories on a small CPU server. They load the 300 dimensional GloVe vectors average them for each email and train a logistic regression on top. It trains in minutes and needs no GPU. They later compare it with a sentence embedding model (covered two lessons later) and keep GloVe only if the accuracy gap is small enough to justify the lower cost.

---

## 7. Code Implementation

### 7.1 Complete implementation

This complete example builds a GloVe model from scratch in NumPy on a small toy corpus. It builds the distance weighted co-occurrence counts applies the weighting function and trains the vectors with AdaGrad exactly like the original method only at a tiny scale.

```python
import numpy as np
from collections import defaultdict

corpus = [
    "the king rules the kingdom",
    "the queen rules the kingdom",
    "the king and the queen live in the palace",
    "a man works in the city",
    "a woman works in the city",
    "the man and the woman live in the city",
    "ice is cold and solid",
    "steam is hot and gas",
] * 20

stop = {"the", "a", "and", "in", "is"}
tokens = [[w for w in line.split() if w not in stop] for line in corpus]
vocab = sorted({w for line in tokens for w in line})
idx = {w: i for i, w in enumerate(vocab)}
V = len(vocab)

window = 3
X = defaultdict(float)
for line in tokens:
    for i, w in enumerate(line):
        for j in range(max(0, i - window), min(len(line), i + window + 1)):
            if i != j:
                X[(idx[w], idx[line[j]])] += 1.0 / abs(i - j)

pairs = np.array(list(X.keys()))
counts = np.array(list(X.values()))
log_counts = np.log(counts)
x_max, alpha = 100.0, 0.75
weights = np.minimum(1.0, (counts / x_max) ** alpha)

rng = np.random.default_rng(0)
dim = 10
W = rng.normal(0, 0.1, (V, dim))
Wc = rng.normal(0, 0.1, (V, dim))
b = np.zeros(V)
bc = np.zeros(V)
lr = 0.05
gW, gWc = np.ones((V, dim)), np.ones((V, dim))
gb, gbc = np.ones(V), np.ones(V)

for epoch in range(200):
    loss = 0.0
    for k in rng.permutation(len(pairs)):
        i, j = pairs[k]
        diff = W[i] @ Wc[j] + b[i] + bc[j] - log_counts[k]
        loss += 0.5 * weights[k] * diff ** 2
        g = weights[k] * diff
        dWi, dWcj = g * Wc[j], g * W[i]
        gW[i] += dWi ** 2
        gWc[j] += dWcj ** 2
        W[i] -= lr * dWi / np.sqrt(gW[i])
        Wc[j] -= lr * dWcj / np.sqrt(gWc[j])
        gb[i] += g ** 2
        gbc[j] += g ** 2
        b[i] -= lr * g / np.sqrt(gb[i])
        bc[j] -= lr * g / np.sqrt(gbc[j])
    if epoch % 50 == 0:
        print(f"epoch {epoch} loss {loss:.3f}")

E = W + Wc
E = E / np.linalg.norm(E, axis=1, keepdims=True)

def nearest(word, k=3):
    sims = E @ E[idx[word]]
    order = [vocab[t] for t in np.argsort(-sims) if vocab[t] != word]
    return order[:k]

print("vocabulary size", V, "nonzero pairs", len(pairs))
for w in ["king", "man", "ice"]:
    print(w, "->", nearest(w))
```

Output:

```text
epoch 0 loss 60.032
epoch 50 loss 1.180
epoch 100 loss 0.090
epoch 150 loss 0.042
vocabulary size 16 nonzero pairs 52
king -> ['rules', 'queen', 'kingdom']
man -> ['city', 'works', 'woman']
ice -> ['cold', 'solid', 'live']
```

Even on a toy corpus king lands near queen and kingdom and ice lands near cold and solid. The last neighbour of ice is weak because the toy corpus is tiny. Real GloVe runs use billions of tokens and 50 to 300 dimensions.

### 7.2 Code explanation

- Common filler words are removed so the tiny corpus is not dominated by words like the and a.
- The double loop adds 1/d for every pair inside a window of 3 which builds the sparse matrix X as a dictionary.
- weights implements f(x) = min(1 (x / x_max)^0.75) with x_max = 100.
- diff is the prediction error w_i · w~_j + b_i + b~_j − log X_ij for one pair.
- gW gWc gb and gbc store squared gradients so each parameter gets its own AdaGrad learning rate.
- The final embedding is W + Wc normalised to unit length so the dot product is cosine similarity.

### 7.3 Best coding practices

- Choose a pretrained GloVe vector size that fits the task's complexity and available memory (50 for quick experiments 300 for best quality).
- Lowercase text before lookup when using the uncased 6B or 42B vectors.
- Map unknown words to a shared unknown vector and measure how many tokens hit it.
- Save loaded vectors with KeyedVectors.save so later loads are fast.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Gensim with ready made downloads named glove-wiki-gigaword-50 100 200 and 300 and glove-twitter-25 50 100 and 200.
- The original Stanford GloVe C tool and its pretrained files: 6B tokens from Wikipedia and Gigaword (400 thousand words) 42B and 840B tokens from Common Crawl and 27B tokens from Twitter.
- PyTorch or TensorFlow embedding layers to load the vectors into a model. Older tutorials use torchtext.vocab.GloVe but torchtext is no longer developed so prefer Gensim or reading the text file directly.

### 8.2 Frameworks

GloVe vectors can be loaded directly into most deep learning frameworks as a starting point for an embedding layer.

### 8.3 Tools

Word similarity and analogy benchmarks help verify vectors before use. Gensim's KeyedVectors has evaluate_word_analogies and evaluate_word_pairs for exactly this.

### 8.4 When to use each

Use pretrained GloVe vectors when a quick reliable starting point is needed. Train custom embeddings when the domain is highly specialized.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Captures useful global statistical patterns across an entire corpus.
- Widely available as pretrained vectors saving time and compute for most users.

### 9.2 Drawbacks

- Still produces a single fixed vector per word missing context-dependent meaning.
- Building the co-occurrence matrix from scratch can require significant memory for very large corpora.

### 9.3 Trade-offs

GloVe captures global patterns in one pass over the counts while Word2Vec streams through windows. In practice both reach similar quality when their settings are tuned well so the choice is often about tooling and the pretrained vectors available. Training GloVe from scratch needs memory to hold the co-occurrence counts while Word2Vec needs very little memory but more passes over raw text.

### 9.4 Common mistakes

- Using pretrained GloVe vectors trained on a very different domain than the target application.
- Assuming GloVe vectors capture context-specific meaning that they do not.

---

## 10. Best Practices

### 10.1 Industry standards

A common industry practice uses pretrained GloVe vectors as a reliable baseline before considering more complex contextual embedding methods.

### 10.2 Optimization techniques

Choose a GloVe vector size and training corpus that closely matches the vocabulary and style of the target application.

### 10.3 Performance recommendations

Evaluate pretrained GloVe vectors on the actual downstream task before assuming they will perform well without any adjustment.

---

## 11. Real Company Usage

### 11.1 Stanford NLP Group

GloVe was created at Stanford and the group released the code and pretrained vectors publicly. These files are still downloaded and cited widely and they are what most libraries wrap.

### 11.2 Facebook AI Research DrQA

DrQA a 2017 open domain question answering system from Facebook AI Research used 300 dimensional GloVe vectors trained on 840B Common Crawl tokens as its word features. It kept most vectors fixed and fine tuned only the most frequent question words.

### 11.3 BiDAF question answering

BiDAF a well known reading comprehension model from the University of Washington and the Allen Institute for AI used 100 dimensional GloVe vectors as its word embedding layer.

### 11.4 spaCy and Gensim

Older spaCy releases shipped large English models with GloVe Common Crawl vectors and Gensim exposes the Stanford files through its downloader. This is how many teams used GloVe without ever touching the training code.

### 11.5 Where GloVe stands today

Large language models and modern embedding APIs now use contextual embeddings where the same word gets a different vector in each sentence. GloVe remains a cheap baseline and a teaching tool for how embeddings capture meaning.

### 11.6 Production architecture

Many production systems load pretrained GloVe vectors directly as a fast reliable starting point for text-based features.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a text classifier that uses pretrained GloVe vectors as its input word representations.

### 12.2 Step-by-step implementation

1. Load a set of pretrained GloVe vectors.
2. Map each word in a training dataset to its corresponding GloVe vector.
3. Train a simple classifier on top of these GloVe-based features.
4. Compare performance against a classifier using randomly initialized embeddings.

### 12.3 Production-ready approach

A production-ready approach checks how well pretrained GloVe vectors cover the target vocabulary before relying on them for a specific application.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is a case mismatch. The 6B vectors are lowercase so looking up Delhi instead of delhi returns nothing. Another is loading the raw Stanford text file as Word2Vec format: the file has no header line so Gensim needs KeyedVectors.load_word2vec_format(path binary=False no_header=True).

### 13.2 Debugging techniques

Check how many words in the target dataset are missing from the pretrained GloVe vocabulary before relying on it heavily.

### 13.3 Monitoring

Monitor how often out-of-vocabulary words appear at inference time when using pretrained GloVe vectors.

### 13.4 Logging

Log which specific pretrained GloVe vector set and size were used for each trained model for reproducibility.

### 13.5 Security

Verify pretrained GloVe files come from a trusted source before loading them into a production system.

### 13.6 Cost optimization

Reusing publicly available pretrained GloVe vectors avoids the memory and compute cost of building a co-occurrence matrix from scratch.

---

## 14. Summary

### 14.1 Key takeaways

- GloVe learns word vectors from global word co-occurrence statistics across an entire corpus.
- It offers a different approach from Word2Vec that uses local context windows instead.
- Pretrained GloVe vectors are widely available and easy to use as a starting point.

### 14.2 Important points to remember

- GloVe still produces a single fixed vector per word just like Word2Vec.
- Checking vocabulary coverage matters when applying pretrained GloVe vectors to a new domain.
- The next lesson covers FastText that learns vectors that understand subword pieces.

### 14.3 Quick revision

GloVe learns word vectors by analyzing global word co-occurrence statistics across an entire corpus offering a different approach from the local context window methods used by Word2Vec. The next lesson covers FastText that extends these ideas by understanding subword pieces within words.

