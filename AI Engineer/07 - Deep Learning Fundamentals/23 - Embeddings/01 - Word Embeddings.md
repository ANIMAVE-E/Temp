# Word Embeddings

*AI Engineer › Deep Learning Fundamentals › Embeddings* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/word-embeddings

The previous module covered transfer learning adapting a pretrained model to new tasks. This module covers embeddings representing words and sentences as vectors. This lesson introduces word embeddings the foundation for how models turn words into numbers that carry meaning.

![A word like king mapped to a dense vector that captures its semantic meaning](../images/word-embeddings/1785843999615-665792603.png)

*This is exactly what word embeddings are: dense vectors that capture a word's meaning in a form a model can use.*

---

## 1. Introduction

### 1.1 What is it?

A word embedding is a dense vector of numbers that represents a word capturing some of its meaning based on how it is used in context.

### 1.2 Why does it exist?

Word embeddings exist because neural networks need numbers to work with and a good numeric representation of a word should also capture something about its meaning.

### 1.3 Why should you learn it?

Word embeddings are the starting point for almost every modern natural language processing system. The transformer models from earlier modules begin with exactly this step. BERT turns each of its 30,522 tokens into a 768 number vector before any attention layer runs.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A map places nearby cities close together and distant cities far apart capturing real geographic relationships as positions. Word embeddings do something similar placing words with related meanings close together in a numeric space.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A search engine needs to understand that a search for car and a search for automobile mean nearly the same thing. Word embeddings let the system represent both words as similar vectors so it can match related meanings not just exact words.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without word embeddings a model would have no way to know that cat and dog are more similar to each other than either is to car since raw text carries no built-in sense of meaning for a computer.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| One-hot vector | A vector as long as the vocabulary with a single 1 at the word's position and 0 everywhere else. It carries no meaning and every pair of words is equally different |
| Word embedding | A short dense vector of real numbers such as 100 or 300 values that represents a word's meaning |
| Embedding layer | A neural network layer that converts word ids into their embedding vectors by looking up rows in a matrix |
| Embedding matrix | The trainable table of shape vocabulary size by embedding dimension that holds one vector per word |
| Distributional hypothesis | The idea that words used in similar contexts have similar meanings. It is the reason embeddings can be learned from plain text |
| Cosine similarity | A score from -1 to 1 that measures the angle between two vectors. It is the standard way to compare embeddings |
| Static vs contextual | A static embedding gives a word one vector everywhere. A contextual embedding from a transformer changes with the sentence |

### 3.2 Fundamental principles

A word like cat first becomes an id such as 3 from the vocabulary. The embedding layer returns row 3 of its matrix as a vector of numbers like 0.2 -0.5 0.8 and so on. This vector is the word's embedding. At first the numbers are random. Training changes them so that words used in similar contexts end up with similar vectors. That follows J R Firth's 1957 line: you shall know a word by the company it keeps. Compare this with one-hot vectors. With a 50,000 word vocabulary each one-hot vector has 50,000 entries. Any two different words have a dot product of zero. So cat is exactly as far from dog as it is from car.

![The word cat passing through an embedding layer and producing a vector of numbers](../images/word-embeddings/1785773960463-789152014.png)

*This simple transformation from word to vector is the first step in nearly every natural language processing pipeline.*

### 3.3 Important components

- A vocabulary listing every word the embedding layer knows how to represent.
- An embedding matrix storing one vector for each word in the vocabulary.
- A vector space where similar words end up positioned close together.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Build a vocabulary listing every word the model needs to handle.
> - Assign each word a row in an embedding matrix initialized with random or pretrained values.
> - Look up a word's row in the matrix whenever it appears in text.
> - Train the embeddings often as part of a larger model so similar words end up with similar vectors.

### 4.2 Internal processing

Internally an embedding layer is just a lookup table. Each word id selects one row of the matrix and that row becomes the word's vector. Mathematically this is the same as multiplying a one-hot vector by the matrix. The lookup is simply a much faster way to do it. During training only the rows of words that appeared in the batch receive gradients and get updated.

### 4.3 Data flow

Words flow through the embedding layer at the very start of a model turning raw text into vectors that later layers like the attention layers covered in an earlier module can process.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Words like cat and dog end up close together in vector space since they share similar meanings. A word like car ends up far away instead since its meaning is quite different.

![Cat and dog being close together in vector space while car is far away](../images/word-embeddings/1785773961797-639774578.png)

*This kind of meaningful distance is exactly what makes word embeddings so useful for capturing relationships between words.*

### 5.2 Component interaction

- Word embeddings feed directly into the encoder and decoder architectures covered in earlier modules.
- Word2Vec in the next lesson and its CBOW and Skip-Gram variants are specific ways to learn high quality word embeddings from plain text. GloVe and FastText follow.
- Sentence embeddings and positional embeddings covered later in this module build on these word embeddings.

### 5.3 Scalability considerations

The embedding matrix has vocabulary size times dimension numbers. A 50,000 word vocabulary with 300 dimensions is 15 million weights or 60 MB in 32 bit floats. Large language model vocabularies of 100,000 to 250,000 subword tokens with thousands of dimensions make the embedding matrix hundreds of millions of weights. Subword tokenisers keep the vocabulary bounded while still covering rare words.

### 5.4 Where it fits in production

Nearly every production natural language processing system starts with an embedding layer converting input text into vectors before any further processing happens.

---

## 6. Examples

### 6.1 Beginner example

Comparing one-hot vectors with dense embeddings. The embedding values below are made up by hand to show the idea. Learned embeddings behave the same way. The last line shows that an embedding lookup equals one-hot times the matrix.

```python
import numpy as np

vocab = ["cat", "dog", "car"]
one_hot = np.eye(len(vocab))
print("one-hot cat:", one_hot[0])
print("one-hot cat . dog =", one_hot[0] @ one_hot[1], "and cat . car =", one_hot[0] @ one_hot[2])

embeddings = {
    "cat": np.array([0.8, 0.6, 0.1, 0.0]),
    "dog": np.array([0.7, 0.7, 0.2, 0.1]),
    "car": np.array([0.1, 0.0, 0.9, 0.8]),
}

def cosine(a, b):
    return a @ b / (np.linalg.norm(a) * np.linalg.norm(b))

print(f"cosine(cat, dog) = {cosine(embeddings['cat'], embeddings['dog']):.3f}")
print(f"cosine(cat, car) = {cosine(embeddings['cat'], embeddings['car']):.3f}")

E = np.stack([embeddings[w] for w in vocab])
print("one-hot(cat) @ E =", one_hot[0] @ E, "which is just row 0 of E")
```

Output:

```text
one-hot cat: [1. 0. 0.]
one-hot cat . dog = 0.0 and cat . car = 0.0
cosine(cat, dog) = 0.980
cosine(cat, car) = 0.140
one-hot(cat) @ E = [0.8 0.6 0.1 0. ] which is just row 0 of E
```

### 6.2 Intermediate example

Training word embeddings as part of a text classification model. The embeddings start random. The only training signal is the review label. Yet words that play the same role end up pointing in similar directions.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
reviews = [
    ("great phone and great battery", 1), ("excellent camera and fast delivery", 1),
    ("superb sound and great value", 1), ("fast and excellent service", 1),
    ("terrible battery and slow charging", 0), ("awful camera and poor build", 0),
    ("poor sound and terrible support", 0), ("slow delivery and awful packing", 0),
]
vocab = {w: i for i, w in enumerate(sorted({w for text, _ in reviews for w in text.split()}))}

class Classifier(nn.Module):
    def __init__(self, vocab_size, dim=8):
        super().__init__()
        self.embedding = nn.EmbeddingBag(vocab_size, dim, mode="mean")
        self.out = nn.Linear(dim, 1)

    def forward(self, ids, offsets):
        return self.out(self.embedding(ids, offsets)).squeeze(-1)

def encode(texts):
    ids = [torch.tensor([vocab[w] for w in t.split()]) for t in texts]
    offsets = torch.tensor([0] + [len(x) for x in ids[:-1]]).cumsum(0)
    return torch.cat(ids), offsets

ids, offsets = encode([t for t, _ in reviews])
labels = torch.tensor([float(y) for _, y in reviews])
model = Classifier(len(vocab))
optimizer = torch.optim.Adam(model.parameters(), lr=0.05)

for step in range(200):
    optimizer.zero_grad()
    loss = nn.functional.binary_cross_entropy_with_logits(model(ids, offsets), labels)
    loss.backward()
    optimizer.step()
print(f"final training loss: {loss.item():.4f}")

E = model.embedding.weight.detach()
def sim(a, b):
    return nn.functional.cosine_similarity(E[vocab[a]], E[vocab[b]], dim=0).item()
print(f"cosine(great, excellent) = {sim('great', 'excellent'):.3f}")
print(f"cosine(great, terrible)  = {sim('great', 'terrible'):.3f}")
print(f"cosine(superb, awful)    = {sim('superb', 'awful'):.3f}")
```

Output:

```text
final training loss: 0.0002
cosine(great, excellent) = 0.503
cosine(great, terrible)  = -0.896
cosine(superb, awful)    = -0.604
```

Embeddings learned this way capture only what the task needs. Here that is positive versus negative. They will not know that phone and camera are both gadgets. General purpose embeddings like Word2Vec are trained on huge text corpora instead and that is the next lesson.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Before transformers took over many search and recommendation systems averaged pretrained word vectors to compare queries with documents by meaning. Today the same idea lives on inside every language model whose first layer is a token embedding matrix.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example of an embedding layer in PyTorch with a real vocabulary an unknown word token and padding. It also shows how to load pretrained vectors.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
vocab = {"<pad>": 0, "<unk>": 1, "the": 2, "cat": 3, "sat": 4, "on": 5, "mat": 6}
vocab_size = len(vocab)
embedding_dim = 4

embedding_layer = nn.Embedding(vocab_size, embedding_dim, padding_idx=0)

def to_ids(sentence, max_len=6):
    ids = [vocab.get(w, vocab["<unk>"]) for w in sentence.lower().split()]
    return ids + [vocab["<pad>"]] * (max_len - len(ids))

batch = torch.tensor([to_ids("the cat sat on the mat"), to_ids("the dog sat")])
vectors = embedding_layer(batch)

print("ids:", batch.tolist())
print("output shape:", tuple(vectors.shape))
print("pad vector:", vectors[1, 5].tolist())
print("same word gives same vector:", torch.equal(vectors[0, 0], vectors[0, 4]))
print("trainable weights:", embedding_layer.weight.numel())

pretrained = torch.randn(vocab_size, embedding_dim)
frozen_layer = nn.Embedding.from_pretrained(pretrained, freeze=True, padding_idx=0)
print("pretrained layer trainable:", frozen_layer.weight.requires_grad)
```

Output:

```text
ids: [[2, 3, 4, 5, 2, 6], [2, 1, 4, 0, 0, 0]]
output shape: (2, 6, 4)
pad vector: [0.0, 0.0, 0.0, 0.0]
same word gives same vector: True
trainable weights: 28
pretrained layer trainable: False
```

### 7.2 Code explanation

- nn.Embedding creates a lookup table with one trainable vector for each word id.
- Unknown words map to the  id so the model never crashes on new words. Dog was not in the vocabulary here so it became id 1.
- padding_idx=0 keeps the padding vector at zero and stops it from being updated so short sentences can be padded to the batch length.
- The output shape is batch size by sentence length by embedding dimension which is what later layers expect.
- nn.Embedding.from_pretrained loads an existing matrix such as GloVe vectors. freeze=True keeps it fixed which is the frozen layer idea from the previous module.

### 7.3 Best coding practices

- Choose an embedding dimension that balances expressiveness with memory and compute cost.
- Consider starting from pretrained embeddings like GloVe covered later in this module rather than training from scratch.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing nn.Embedding and nn.EmbeddingBag for building embedding lookups.
- Gensim for training and loading Word2Vec FastText and GloVe vectors.
- spaCy whose medium and large English pipelines ship with pretrained word vectors.

### 8.2 Frameworks

Nearly every deep learning framework includes a built-in embedding layer as a standard building block.

### 8.3 Tools

The TensorFlow Embedding Projector and methods such as PCA t-SNE and UMAP project high dimensional embeddings down to two or three dimensions so you can inspect word neighbourhoods visually.

### 8.4 When to use each

Train embeddings from scratch when there is enough task-specific data. Use pretrained embeddings when data is limited or general language understanding is needed quickly.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Capture meaningful relationships between words as distances and directions in vector space.
- Provide a compact dense representation of a few hundred numbers instead of one-hot vectors with one entry per vocabulary word.

### 9.2 Drawbacks

- A static word embedding gives one vector to a word with several meanings. Bank in river bank and bank loan share one vector. Contextual embeddings from transformers fix this.
- Embedding quality depends heavily on the amount and diversity of training data. Embeddings also absorb social biases present in that text.

### 9.3 Trade-offs

Larger embedding dimensions can capture richer meaning but they also cost more memory and compute requiring a careful balance for large vocabularies.

### 9.4 Common mistakes

- Choosing an embedding dimension that is too small to capture meaningful distinctions between words.
- Ignoring the benefits of pretrained embeddings when working with a small training dataset.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice often starts with pretrained embeddings or a pretrained model covered in an earlier module rather than training embeddings entirely from scratch.

### 10.2 Optimization techniques

Experiment with different embedding dimensions to find the right balance between representation quality and computational cost.

### 10.3 Performance recommendations

Inspect nearest neighbors of key words in the embedding space to sanity check that the embeddings capture sensible relationships.

---

## 11. Real Company Usage

### 11.1 Google

Mikolov and others at Google released Word2Vec in 2013 together with 300 dimension vectors trained on about 100 billion words of Google News text.

### 11.2 Stanford

Pennington Socher and Manning at Stanford released GloVe in 2014 along with pretrained vectors trained on Wikipedia and Common Crawl.

### 11.3 Meta

Facebook AI Research released fastText and later published pretrained word vectors for 157 languages including Hindi Tamil Bengali and Marathi.

### 11.4 OpenAI

OpenAI's GPT-2 starts with a token embedding matrix of 50,257 tokens. In the smallest model each token gets a 768 number vector.

### 11.5 Hugging Face and BERT

BERT base uses a 30,522 token WordPiece vocabulary with 768 dimension embeddings. Every model on the Hugging Face Hub exposes this matrix through get_input_embeddings.

### 11.6 spaCy

Explosion's spaCy library ships English pipelines with pretrained word vectors that developers use for similarity and as features for classifiers.

### 11.7 Production architecture

A typical production natural language pipeline starts by converting input text into embeddings before passing it to any further model layers.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small text classifier that learns its own word embeddings alongside the classification task.

### 12.2 Step-by-step implementation

1. Build a vocabulary from a small text dataset.
2. Create an embedding layer sized to that vocabulary.
3. Train a simple classifier on top of the embeddings for a text classification task.
4. Inspect which words end up close together in the learned embedding space.

### 12.3 Production-ready approach

A production-ready approach evaluates whether pretrained embeddings or a full pretrained model would outperform embeddings trained from scratch on limited data.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is having a mismatch between the vocabulary used to build embeddings and the vocabulary used at inference time.

### 13.2 Debugging techniques

Check nearest neighbor words for a few known terms to confirm the embeddings are capturing sensible relationships.

### 13.3 Monitoring

Monitor how often unknown words appear at inference time that signals the vocabulary may need updating.

### 13.4 Logging

Log the vocabulary size and embedding dimension used for each trained model for reproducibility.

### 13.5 Security

Review training text sources for sensitive content before it becomes embedded into a model's learned representations.

### 13.6 Cost optimization

Reusing pretrained embeddings instead of training from scratch saves significant compute especially for smaller projects.

---

## 14. Summary

### 14.1 Key takeaways

- Word embeddings represent words as dense vectors that capture meaning.
- Similar words end up close together in the embedding vector space.
- Embeddings are the starting point for almost every modern language model.

### 14.2 Important points to remember

- An embedding layer is a lookup table and equals multiplying a one-hot vector by the embedding matrix.
- Compare embeddings with cosine similarity. One-hot vectors make every pair of different words equally unrelated.
- The next lesson covers Word2Vec which learns general purpose word embeddings from large amounts of plain text.

### 14.3 Quick revision

Word embeddings represent words as dense vectors placing words used in similar contexts close together in vector space. Unlike one-hot vectors they capture similarity. The next lesson covers Word2Vec the method that made learning such embeddings from raw text fast and popular.

