# Word2Vec

*AI Engineer › Deep Learning Fundamentals › Embeddings* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/word2vec

The previous lesson introduced word embeddings and showed why one-hot vectors carry no sense of meaning. This lesson covers Word2Vec the technique that made it fast to learn word vectors that actually capture meaning from plain text.

![A large text corpus used to train a neural network to predict context words producing embeddings as a byproduct](../images/word2vec/1785844001534-421714031.png)

*This is exactly what Word2Vec does: it learns embeddings indirectly by training a model to predict context from words.*

---

## 1. Introduction

### 1.1 What is it?

Word2Vec is a family of models published by Tomas Mikolov and colleagues at Google in 2013. It learns word embeddings by training a very simple model to predict words from their neighbours in a large text corpus. No labels are needed because the text itself supplies the answers.

### 1.2 Why does it exist?

Word2Vec exists because earlier representations like one-hot encoding failed to capture any meaning between words and Word2Vec offered an efficient way to learn meaningful vectors instead.

### 1.3 Why should you learn it?

Word2Vec is a foundational technique in natural language processing history and understanding it makes later techniques like GloVe and modern contextual embeddings much easier to follow.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A person learns the meaning of an unfamiliar word by noticing which other words tend to appear around it in conversation. Word2Vec learns word meaning the same way by observing which words tend to appear near each other across huge amounts of text.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants word vectors that capture real relationships so that a search for king behaves sensibly compared to a search for queen. Word2Vec learns exactly this kind of relationship directly from raw text without needing manual labels.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a technique like Word2Vec teams would have no efficient way to learn meaningful word vectors automatically from large amounts of unlabeled text.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Word2Vec | A technique that learns word embeddings by predicting words from their surrounding context |
| Target or centre word | The word at the current position of the sliding window |
| Context window | The set of nearby words considered around a target word. A window of 2 means two words on each side |
| Corpus | A large collection of text used to train the word vectors |
| CBOW | Continuous Bag of Words. Predicts the centre word from its context words |
| Skip-Gram | Predicts each context word from the centre word |
| Negative sampling | A training shortcut. Instead of scoring every word in the vocabulary the model separates the true context word from a few random noise words |

### 3.2 Fundamental principles

Word2Vec starts with a large text corpus. It slides a window over the text and turns every position into prediction examples. CBOW predicts the centre word from the context. Skip-Gram predicts the context from the centre word. To make those predictions well words that appear in similar contexts must get similar vectors. So meaningful word vectors emerge as a side effect. The trained vectors even capture some relationships as directions. In the original paper the vector for king minus man plus woman landed closest to queen.

![A large text corpus being used to predict nearby words from context or context from a word with meaningful word vectors emerging from this process](../images/word2vec/1785774037483-606105178.png)

*This simple prediction task is surprisingly powerful producing vectors that capture rich relationships between words.*

### 3.3 Important components

- A large text corpus providing the raw material Word2Vec learns from.
- A context window defining which nearby words count as context for a given word.
- A simple neural network that learns to predict words from context or context from words.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect a large text corpus for training.
> - Slide a context window across the text pairing each word with its nearby context words.
> - Train a simple neural network on these pairs using either the CBOW or Skip-Gram approach both covered in the next two lessons.
> - Use the network's learned weights as the final word embeddings.

### 4.2 Internal processing

Internally Word2Vec has just two weight matrices and no non-linear hidden layer. The input matrix holds one vector per word used when the word is the centre. The output matrix holds one vector per word used when it is a context word. The score for a word pair is the dot product of the two vectors. A full softmax over a vocabulary of a million words would be far too slow. So Word2Vec uses negative sampling or hierarchical softmax. With negative sampling each true pair is pushed up and 5 to 20 random noise words are pushed down. Noise words are drawn with probability proportional to word count raised to the power 0.75. Very frequent words such as the are also randomly dropped from training which is called subsampling. After training the input matrix is kept as the word embeddings.

### 4.3 Data flow

Text flows through a sliding context window during training generating many word and context pairs that shape the final embedding vectors.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

CBOW covered next predicts a word from its surrounding context. Skip-Gram covered after that predicts context from a word instead. These are the two Word2Vec architectures.

![CBOW predicting a word from its surrounding context and Skip-Gram predicting context from a word as two Word2Vec architectures](../images/word2vec/1785774038919-208618678.png)

*Both of these architectures build directly on the general idea covered in this lesson just framing the prediction task in opposite directions.*

### 5.2 Component interaction

- Word2Vec produces the kind of word embeddings introduced earlier in this module.
- CBOW and Skip-Gram covered in the next two lessons are the two specific training approaches Word2Vec uses.
- GloVe covered later in this module offers an alternative way to learn similar word vectors.

### 5.3 Scalability considerations

Word2Vec trains efficiently on billions of words. Each training step touches only a handful of vectors thanks to negative sampling and the work runs in parallel across CPU threads. Google's released vectors cover 3 million words and phrases with 300 dimensions each. That is about 3.6 GB in 32 bit floats so memory not training is often the practical limit.

### 5.4 Where it fits in production

Word2Vec is often used to pretrain word embeddings before they are plugged into a larger production model for a specific task.

---

## 6. Examples

### 6.1 Beginner example

Turning a sentence into Word2Vec training pairs. This is the data preparation step for Skip-Gram with a window of 2. Every word is paired with up to two neighbours on each side.

```python
sentence = "the quick brown fox jumps over the lazy dog".split()
window = 2

pairs = []
for i, center in enumerate(sentence):
    for j in range(max(0, i - window), min(len(sentence), i + window + 1)):
        if j != i:
            pairs.append((center, sentence[j]))

print(len(pairs), "training pairs")
for center, context in pairs[:7]:
    print(f"{center:>6} -> {context}")
```

Output:

```text
30 training pairs
   the -> quick
   the -> brown
 quick -> the
 quick -> brown
 quick -> fox
 brown -> the
 brown -> quick
```

A nine word sentence already gives 30 examples. A corpus of a billion words gives billions which is why Word2Vec needs no labelled data.

### 6.2 Intermediate example

Training Word2Vec with negative sampling from scratch in PyTorch. The corpus mixes sentences about food and about travel. Nobody tells the model which words are foods. It discovers this only because food words share the same neighbours.

```python
import random
import torch
import torch.nn as nn

random.seed(0)
torch.manual_seed(0)
food = ["rice", "dal", "roti", "paneer", "biryani", "dosa"]
vehicle = ["car", "bus", "train", "bike", "auto", "metro"]
corpus = []
for _ in range(400):
    corpus.append(f"i ate hot {random.choice(food)} for lunch with {random.choice(food)}".split())
    corpus.append(f"i took the {random.choice(vehicle)} to office then a {random.choice(vehicle)} home".split())

vocab = sorted({w for s in corpus for w in s})
idx = {w: i for i, w in enumerate(vocab)}
counts = torch.zeros(len(vocab))
pairs = []
for s in corpus:
    for i, w in enumerate(s):
        counts[idx[w]] += 1
        for j in range(max(0, i - 2), min(len(s), i + 3)):
            if j != i:
                pairs.append((idx[w], idx[s[j]]))
centers = torch.tensor([p[0] for p in pairs])
contexts = torch.tensor([p[1] for p in pairs])
noise = counts ** 0.75
noise /= noise.sum()

dim, k = 16, 5
W_in = nn.Embedding(len(vocab), dim)
W_out = nn.Embedding(len(vocab), dim)
nn.init.uniform_(W_in.weight, -0.5 / dim, 0.5 / dim)
nn.init.zeros_(W_out.weight)
optimizer = torch.optim.Adam(list(W_in.parameters()) + list(W_out.parameters()), lr=0.01)

for epoch in range(5):
    perm = torch.randperm(len(pairs))
    for start in range(0, len(pairs), 512):
        b = perm[start:start + 512]
        c, o = W_in(centers[b]), W_out(contexts[b])
        negatives = W_out(torch.multinomial(noise, len(b) * k, replacement=True).view(len(b), k))
        pos = nn.functional.logsigmoid((c * o).sum(-1))
        neg = nn.functional.logsigmoid(-(negatives @ c.unsqueeze(-1)).squeeze(-1)).sum(-1)
        loss = -(pos + neg).mean()
        optimizer.zero_grad()
        loss.backward()
        optimizer.step()

E = nn.functional.normalize(W_in.weight.detach(), dim=1)
def most_similar(word, n=3):
    scores = E @ E[idx[word]]
    best = scores.argsort(descending=True)[1:n + 1]
    return [vocab[i] for i in best]

print("rice ->", most_similar("rice"))
print("bus  ->", most_similar("bus"))
```

Output:

```text
rice -> ['paneer', 'dosa', 'roti']
bus  -> ['auto', 'car', 'metro']
```

W_in and W_out are the two Word2Vec matrices. The loss pushes the true context score up and the scores of five noise words down. The noise words are drawn using counts raised to the power 0.75. After training only W_in is kept as the embeddings.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Word2Vec style training is not limited to words. Any sequence of ids works. Spotify engineers have described learning track vectors from playlists treated as sentences. Airbnb published listing embeddings learned with Skip-Gram on users' click sessions and used them for similar listing recommendations.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example training Word2Vec with Gensim 4. Install it with pip install gensim. With a corpus this tiny the neighbours are noisy. Real projects train on millions of sentences.

```python
from gensim.models import Word2Vec

sentences = [
    ["i", "ordered", "paneer", "tikka", "and", "butter", "naan"],
    ["she", "ordered", "dal", "makhani", "and", "jeera", "rice"],
    ["we", "booked", "a", "cab", "to", "the", "airport"],
    ["he", "booked", "an", "auto", "to", "the", "station"],
]

model = Word2Vec(
    sentences,
    vector_size=50,
    window=2,
    min_count=1,
    sg=1,
    negative=5,
    epochs=50,
    workers=1,
    seed=42,
)

print(model.wv["paneer"].shape)
print(model.wv.most_similar("cab", topn=3))
model.save("word2vec.model")
```

### 7.2 Code explanation

- sentences must be a list of token lists. Gensim does not tokenise text for you.
- vector_size is the embedding dimension and window is the number of words on each side.
- min_count drops rarer words. Use 5 or more on real data. 1 is only for a toy corpus.
- sg=1 selects Skip-Gram and sg=0 selects CBOW. negative=5 sets five noise words per true pair.
- workers=1 with a fixed seed makes runs reproducible. More workers train faster but results change slightly each run.
- Pretrained vectors load with gensim.downloader. api.load('word2vec-google-news-300') returns vectors where wv.most_similar(positive=['king', 'woman'], negative=['man']) gives queen as the top answer. The download is about 1.6 GB.

### 7.3 Best coding practices

- Train Word2Vec on as large and diverse a corpus as practical since more data usually produces better vectors.
- Choose a context window size that fits the kind of relationships the task cares about.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Gensim providing a fast multi threaded Word2Vec implementation and loaders for pretrained vectors.
- The original word2vec C tool released by Google in 2013.
- PyTorch and TensorFlow for custom Word2Vec style training as in the example above.

### 8.2 Frameworks

Word2Vec is often used alongside larger natural language processing frameworks as an early pretraining step for word representations.

### 8.3 Tools

Visualization tools can project Word2Vec vectors into two dimensions making it easier to see clusters of related words.

### 8.4 When to use each

Use Gensim for quick standard Word2Vec training. Build a custom implementation when the task needs specific modifications to the training process.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Learns meaningful word vectors automatically from unlabeled text.
- Trains efficiently even on very large text corpora.

### 9.2 Drawbacks

- Produces a single fixed vector per word missing different meanings a word might have in different contexts.
- Needs a reasonably large corpus to learn high-quality vectors.

### 9.3 Trade-offs

Word2Vec is fast and simple compared to modern contextual embedding methods but it cannot capture context-dependent meaning the way those newer techniques can.

### 9.4 Common mistakes

- Training Word2Vec on too small a corpus and expecting high-quality vectors.
- Assuming Word2Vec vectors capture context-specific meaning that they do not.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice now often favors contextual embeddings from pretrained models over classic Word2Vec vectors though Word2Vec remains a useful lightweight option.

### 10.2 Optimization techniques

Tune the context window size and vector dimension to match the specific relationships and compute budget of the task.

### 10.3 Performance recommendations

Evaluate learned word vectors on a similarity or analogy task to confirm they capture sensible relationships before using them downstream.

---

## 11. Real Company Usage

### 11.1 Google

Mikolov and others at Google published Word2Vec in two 2013 papers and released the C code and 300 dimension vectors trained on about 100 billion words of Google News.

### 11.2 Airbnb

Airbnb's KDD 2018 paper on real time personalisation trained Skip-Gram embeddings for listings from users' click sessions and used them in search ranking and similar listing suggestions.

### 11.3 Spotify

Spotify engineers have described Word2Vec style models that treat playlists as sentences and tracks as words to learn track similarity.

### 11.4 Yahoo

Yahoo researchers applied the same idea to e-commerce in a 2015 paper called prod2vec. They learned product embeddings from email receipt sequences for product ads.

### 11.5 Meta

fastText from Facebook AI Research extended Word2Vec with subword pieces so it can build vectors for words it never saw. It is covered later in this module.

### 11.6 Research use

Word2Vec vectors became a standard input feature for neural NLP models between 2013 and 2018 before contextual models such as ELMo and BERT replaced them.

### 11.7 Production architecture

Some production systems still use Word2Vec style embeddings as a lightweight efficient alternative to larger contextual embedding models.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train Word2Vec on a collection of text documents and build a simple word similarity search tool.

### 12.2 Step-by-step implementation

1. Collect and clean a reasonably sized text corpus.
2. Train a Word2Vec model on this corpus using Gensim.
3. Build a simple function that returns the most similar words to any given input word.
4. Test the tool with a few example words and review the results.

### 12.3 Production-ready approach

A production-ready approach evaluates whether Word2Vec vectors are sufficient or whether contextual embeddings from a pretrained model would serve the task better.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is passing raw strings instead of token lists to Gensim. Each sentence then becomes a list of characters and the model learns character vectors. Another is leaving min_count at 1 on real data so typos and rare words fill the vocabulary with poor vectors. A third is forgetting to lowercase or normalise text the same way at training and query time.

### 13.2 Debugging techniques

Check most-similar words for a few well-known terms to sanity check that trained vectors capture sensible relationships.

### 13.3 Monitoring

Monitor how often out-of-vocabulary words appear at inference time since Word2Vec cannot represent words it never saw during training.

### 13.4 Logging

Log the corpus size vector dimension and window size used for each trained Word2Vec model for reproducibility.

### 13.5 Security

Review training text sources for sensitive content before they become embedded into shared word vectors.

### 13.6 Cost optimization

Word2Vec is inexpensive to train compared to larger language models making it a cost-effective option when full contextual embeddings are not required.

---

## 14. Summary

### 14.1 Key takeaways

- Word2Vec learns word embeddings by predicting words from their surrounding context.
- It produces a single fixed vector for each word based on patterns in a training corpus.
- It remains a fast lightweight way to learn meaningful word vectors.

### 14.2 Important points to remember

- Word2Vec has two training approaches CBOW and Skip-Gram covered in the next two lessons.
- Negative sampling makes training fast by comparing each true pair with a few random noise words.
- It cannot capture different meanings of the same word in different contexts and it has no vector for unseen words.
- The next lesson covers CBOW one specific way to train Word2Vec.

### 14.3 Quick revision

Word2Vec learns meaningful word vectors by training a simple model to predict words from their context across a large text corpus. The next lesson covers CBOW one of the two specific architectures Word2Vec uses to do this.

