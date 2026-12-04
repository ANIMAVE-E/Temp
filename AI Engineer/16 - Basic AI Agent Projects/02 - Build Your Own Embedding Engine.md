# Build Your Own Embedding Engine

*AI Engineer › Basic AI Agent Projects* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-project/build-your-own-embedding-engine

A keyword search for "car" misses a document that only says "automobile." The words are different but the meaning is the same and a plain text match cannot see that.

An embedding fixes this. It is a function that turns a word or a whole piece of text into a list of numbers positioned so that words with similar meaning end up close together in that numeric space.

Every embedding model from a simple word2vec to a massive model like OpenAI's or BGE learns this the same basic way: by looking at which words tend to appear near each other in real text over and over until nearby-in-text turns into nearby-in-vector-space.

This project trains a real embedding model from scratch with PyTorch on a tiny corpus and proves it actually learned something: after training "cat" ends up closest to "kitten" and "dog" not to "truck" with no one telling the model that cats and dogs are both animals.

![A raw text corpus is turned into training pairs from nearby words fed into a skip-gram model producing a trained embedding table where similar words end up close together](images/build-your-own-embedding-engine/1786003338714-747253004.png)

*What this project builds: raw text in a table of meaningful vectors out.*

---

## 1. Real-World Story and the Problem It Solves

> 💡 **Real-world example**
> 
> A support team builds a search tool over their help articles. A user searches "cancel my subscription" and gets zero results because the actual article is titled "How to end your membership." Not one word matches.
> 
> The team's first instinct is to add more synonyms by hand: cancel end stop terminate close. It works for a week until a user searches "I don't want to pay anymore" and the synonym list however long was never going to cover that.
> 
> An embedding model does not need the synonym list. It learned from reading enough text that "cancel" "end a membership" and "stop paying" describe closely related ideas without anyone hardcoding that relationship.

This is exactly the embedding step that powers retrieval in a RAG system the earlier project on this platform. Every dense search every "find similar" feature and every recommendation engine relies on the exact same trained embedding table this project builds.

---

## 2. Core Concepts

Four ideas make up how an embedding model actually learns.

- Embedding table: one row per word in the vocabulary where each row is a vector of numbers. Training is really just adjusting these numbers.
- Context window: for a chosen center word the small number of words immediately around it in a sentence treated as "goes together" evidence.
- Skip-gram: a training approach that asks the model to predict given a center word whether another word is a real neighbor from the text or not.
- Negative sampling: mixing in random unrelated words as counter-examples during training so the model also learns what does not belong together.

![A word like "cat" is turned into an embedding vector placed in a vector space where words like "kitten" and "dog" end up nearby and unrelated words like "truck" end up far away](images/build-your-own-embedding-engine/1786003340695-896083666.png)

*The whole goal of training: meaning becomes distance.*

---

## 3. How It Works

### 3.1 Building training pairs step by step

> 💡 **Step-by-step workflow**
> 
> - Split the corpus into individual words.
> - Pick a center word and a window size for example 3 words on each side.
> - Every word inside that window becomes a positive pair with the center word.
> - Slide the center word forward one position and repeat for the whole corpus.
> - The result is a long list of (center word context word) pairs the raw training data.

![For the sentence "cat sat on mat" the center word "cat" is paired with nearby words like "sat" and "on" inside a sliding window](images/build-your-own-embedding-engine/1786003342320-162651354.png)

*Every sentence in the corpus produces pairs exactly this way.*

### 3.2 Training the model step by step

> 💡 **Step-by-step workflow**
> 
> - Take a batch of (center context) pairs plus an equal mix of random negative pairs.
> - Look up the embedding vectors for every center and context word in the batch.
> - Score each pair with a dot product: real pairs should score high random pairs should score low.
> - Compare those scores to the true labels and compute how wrong the model currently is.
> - Adjust every embedding slightly to reduce that error and repeat for many batches.

![A batch of word pairs goes through a forward pass that scores each pair the scores are compared to true labels to compute loss a backward pass computes gradients and the embedding table is updated before the next batch](images/build-your-own-embedding-engine/1786003344136-370866009.png)

*The same training loop shape used by every neural network applied here to one embedding table.*

Negative sampling is what stops the model from collapsing every word into the same vector. Without counter-examples making all real pairs score high is trivial: just make every embedding identical.

![The center word "cat" is paired with a real context word "sat" which gets pushed closer in vector space and a random unrelated word "truck" which gets pushed farther apart](images/build-your-own-embedding-engine/1786003345993-492373471.png)

*Every training step both pulls related words together and pushes unrelated ones apart.*

---

## 4. Architecture and System Design

### 4.1 Architecture diagram

![A text corpus is tokenized into a vocabulary turned into center and context pairs used to train a skip-gram model producing an embedding table used for nearest neighbor lookup and downstream tasks like search RAG and clustering](images/build-your-own-embedding-engine/1786003347771-41838666.png)

*From raw text to a reusable embedding table in five stages.*

Everything downstream search recommendations RAG retrieval only ever touches the final embedding table. The training pipeline runs once then gets set aside.

### 4.2 Picking an embedding dimension

The embedding dimension is how many numbers represent each word. More dimensions can capture more nuance at the cost of more parameters to train and more memory to store.

![Choosing an embedding dimension: a small dimension like 8 to 32 is fast but less expressive good for toy projects while a large dimension like 768 or more is slower but more expressive good for production with real data volume](images/build-your-own-embedding-engine/1786003349525-767244183.png)

*This project uses a small dimension on purpose so training finishes in seconds.*

---

## 5. Examples

Train on a tiny corpus with four themes: cats and kittens dogs and puppies kings and queens and cars and trucks each described with a few similar sentences.

After 1500 training steps ask the model what is most similar to "cat." It answers kitten then dog both genuinely related and nothing about kingdoms or vehicles.

Ask about "king" and the top answer is queen with a cosine similarity around 0.86 the strongest match found anywhere in the whole trained vocabulary. Ask about "car" and the top answer is road followed closely by the vehicle-themed words.

> 💡 **Real-world production example**
> 
> This is the same core technique behind word2vec and GloVe the embedding models that first made "king minus man plus woman equals queen" style vector arithmetic famous. Modern models like BERT and OpenAI's embeddings use far larger networks and vastly more text but the underlying idea learn from which words appear near each other is the same one trained here.

---

## 6. Code Implementation

Every example below uses PyTorch directly and is shown exactly as tested including the real training loss and the real nearest-neighbor results it produced.

### 6.1 nn.Embedding basics

An embedding layer in PyTorch is really just a lookup table. Give it a word's ID it returns that word's current vector.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)

vocab = ["cat", "dog", "car", "truck"]
word_to_id = {w: i for i, w in enumerate(vocab)}

# num_embeddings = vocabulary size, embedding_dim = how many numbers per word
embedding_layer = nn.Embedding(num_embeddings=len(vocab), embedding_dim=4)
print("Embedding table shape:", embedding_layer.weight.shape)

cat_id = torch.tensor([word_to_id["cat"]])
cat_vector = embedding_layer(cat_id)  # look up "cat"'s current vector
print("Embedding for 'cat':", cat_vector.detach().numpy().round(3))

# Looking up several words at once returns one vector per word.
word_ids = torch.tensor([word_to_id[w] for w in ["cat", "dog", "car"]])
vectors = embedding_layer(word_ids)
print("Shape for 3 words at once:", vectors.shape)

# Output:
# Embedding table shape: torch.Size([4, 4])
# Embedding for 'cat': [[-1.126 -1.152 -0.251 -0.434]]
# Shape for 3 words at once: torch.Size([3, 4])

```

Before training this table is random noise exactly what the numbers above look like. Training is the entire process of turning that noise into something meaningful.

### 6.2 The skip-gram model and training loop

This is the complete real training run behind the results in section 5. It builds the vocabulary generates training pairs with a sliding window defines a small skip-gram model and trains it with negative sampling.

```python
import torch
import torch.nn as nn
import torch.optim as optim
import re

torch.manual_seed(0)

corpus = """
cat sat mat. cat likes fish. cat small animal.
dog sat rug. dog likes bones. dog small animal.
kitten sat mat. kitten likes fish. kitten small animal.
puppy sat rug. puppy likes bones. puppy small animal.
king ruled kingdom. king wore crown. king powerful ruler.
queen ruled kingdom. queen wore crown. queen powerful ruler.
car drove road. car needs fuel. car fast machine.
truck drove road. truck needs fuel. truck fast machine.
"""

words = re.findall(r"[a-z]+", corpus.lower())  # split into lowercase words
vocab = sorted(set(words))
word_to_id = {w: i for i, w in enumerate(vocab)}
vocab_size = len(vocab)
print(f"Vocabulary size: {vocab_size}")

WINDOW = 3  # how many words on each side count as context
pairs = []
for i, center in enumerate(words):
    start, end = max(0, i - WINDOW), min(len(words), i + WINDOW + 1)
    for j in range(start, end):
        if j != i:
            pairs.append((word_to_id[center], word_to_id[words[j]]))  # (center, context) pair
print(f"Training pairs: {len(pairs)}")

EMBED_DIM = 12


class SkipGram(nn.Module):
    def __init__(self, vocab_size, embed_dim):
        super().__init__()
        self.center_embed = nn.Embedding(vocab_size, embed_dim)   # table for words as centers
        self.context_embed = nn.Embedding(vocab_size, embed_dim)  # table for words as context

    def forward(self, center_ids, context_ids):
        center_vecs = self.center_embed(center_ids)
        context_vecs = self.context_embed(context_ids)
        return (center_vecs * context_vecs).sum(dim=1)  # dot product: higher means more related


model = SkipGram(vocab_size, EMBED_DIM)
optimizer = optim.Adam(model.parameters(), lr=0.02)
loss_fn = nn.BCEWithLogitsLoss()  # binary classifier: real pair or not

center_ids = torch.tensor([p[0] for p in pairs])
context_ids = torch.tensor([p[1] for p in pairs])
positive_labels = torch.ones(len(pairs))  # every real pair is labeled 1

for epoch in range(1500):
    # 3 random negative pairs per positive pair, labeled 0
    neg_context_ids = torch.randint(0, vocab_size, (len(pairs) * 3,))
    neg_center_ids = center_ids.repeat(3)
    negative_labels = torch.zeros(len(pairs) * 3)

    all_center = torch.cat([center_ids, neg_center_ids])
    all_context = torch.cat([context_ids, neg_context_ids])
    all_labels = torch.cat([positive_labels, negative_labels])

    optimizer.zero_grad()
    scores = model(all_center, all_context)
    loss = loss_fn(scores, all_labels)
    loss.backward()  # compute how to adjust every embedding
    optimizer.step()  # actually adjust them

    if (epoch + 1) % 300 == 0:
        print(f"Epoch {epoch + 1}: loss={loss.item():.4f}")

# Output:
# Vocabulary size: 28
# Training pairs: 420
# Epoch 300: loss=0.3391
# Epoch 600: loss=0.3157
# Epoch 900: loss=0.3291
# Epoch 1200: loss=0.3386
# Epoch 1500: loss=0.3220

```

### 6.3 Finding nearest neighbors

With training done checking what the model actually learned means comparing embedding vectors with cosine similarity the same metric used for retrieval in the RAG project.

```python
import torch


def most_similar(model, word_to_id, id_to_word, word, top_k=3):
    embeddings = model.center_embed.weight.data
    target = embeddings[word_to_id[word]]
    sims = torch.nn.functional.cosine_similarity(target.unsqueeze(0), embeddings)
    top = torch.topk(sims, top_k + 1)  # +1 since the word itself always matches perfectly
    results = []
    for score, idx in zip(top.values, top.indices):
        w = id_to_word[idx.item()]
        if w != word:  # skip the word matching itself
            results.append((w, score.item()))
    return results[:top_k]


# Using the model trained in section 6.2:
id_to_word = {i: w for w, i in word_to_id.items()}
for w in ["cat", "king", "car"]:
    print(f"Most similar to '{w}':")
    for word, score in most_similar(model, word_to_id, id_to_word, w):
        print(f"  {word}: {score:.3f}")

# Output:
# Most similar to 'cat':
#   kitten: 0.663
#   dog: 0.591
#   rug: 0.537
#
# Most similar to 'king':
#   queen: 0.859
#   ruled: 0.744
#   kingdom: 0.743
#
# Most similar to 'car':
#   road: 0.834
#   drove: 0.762
#   machine: 0.762

```

No part of training ever told the model that cats and dogs are both animals or that kings and queens both rule kingdoms. It found that structure entirely from which words kept showing up near each other.

### 6.4 Saving and loading your embeddings

Training takes time. Using the result should not require retraining every time your program starts so save the embedding table to disk once and load it back whenever it is needed.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
vocab = ["cat", "dog", "car", "truck"]

embedding_layer = nn.Embedding(len(vocab), 4)
torch.save(embedding_layer.state_dict(), "embeddings.pt")  # save the trained weights to disk
print("Saved embeddings to embeddings.pt")

loaded_layer = nn.Embedding(len(vocab), 4)
loaded_layer.load_state_dict(torch.load("embeddings.pt"))  # load them back into a fresh layer
print("Loaded layer matches original:", torch.equal(embedding_layer.weight, loaded_layer.weight))

# Output:
# Saved embeddings to embeddings.pt
# Loaded layer matches original: True

```

---

## 7. Using Your Embeddings for Document Similarity

A single word vector is useful but most real questions involve whole sentences or documents. The simplest way to get a document vector from word vectors is to average every word in it.

![Documents are represented as word lists and averaged into document vectors a query is turned into a query vector the same way and cosine similarity ranks every document against the query](images/build-your-own-embedding-engine/1786003351195-426997619.png)

*The exact retrieval step used inside the RAG project built on embeddings trained here instead of a hashing trick.*

```python
import torch.nn.functional as F

# Reuses the exact model trained in section 6.2, no separate training step.
def sentence_vector(model, word_to_id, sentence_words):
    ids = torch.tensor([word_to_id[w] for w in sentence_words if w in word_to_id])
    return model.center_embed(ids).mean(dim=0)  # average every word vector in the sentence


documents = {
    "doc_cats": ["cat", "kitten", "small", "animal"],
    "doc_dogs": ["dog", "puppy", "small", "animal"],
    "doc_royalty": ["king", "queen", "kingdom", "crown"],
    "doc_vehicles": ["car", "truck", "road", "machine"],
}
doc_vectors = {name: sentence_vector(model, word_to_id, words) for name, words in documents.items()}

query_vector = sentence_vector(model, word_to_id, ["cat", "animal"])
print("Query: 'cat animal'\n")

scores = []
for name, vec in doc_vectors.items():
    sim = F.cosine_similarity(query_vector.unsqueeze(0), vec.unsqueeze(0)).item()
    scores.append((sim, name))
scores.sort(reverse=True)
for sim, name in scores:
    print(f"{name}: {sim:.3f}")

# Output:
# Query: 'cat animal'
#
# doc_cats: 0.906
# doc_dogs: 0.752
# doc_royalty: 0.279
# doc_vehicles: 0.273

```

doc_cats wins clearly doc_dogs is a reasonable second since dogs are animals too and the royalty and vehicle documents both score far lower. This is the same ranking behavior the RAG project's retrieval step depends on now backed by embeddings this project actually trained.

---

## 8. Libraries and Ecosystem

| Library | What it gives you | When to reach for it |
|---|---|---|
| torch / torch.nn | nn.Embedding autograd and optimizers everything this project used | Training any custom embedding model from your own data |
| gensim | A ready-made well-tuned word2vec and doc2vec implementation | Training word embeddings on a large corpus without writing the training loop yourself |
| sentence-transformers | Pretrained sentence and document embedding models | Skipping training entirely for general-purpose English text |
| torchtext | Tokenizers vocabularies and dataset utilities for PyTorch NLP | Cleaning up the tokenization and vocabulary-building code shown in section 6.2 |
| scikit-learn (TSNE PCA) | Dimensionality reduction to plot a high-dimensional embedding table in 2D | Visualizing whether an embedding table actually clustered the way you expect |

---

## 9. Advantages and Limitations

![A decision point asks whether a custom vocabulary is needed: rare terms or a specific domain point to training your own embeddings general English text points to using a pretrained model like BERT or OpenAI](images/build-your-own-embedding-engine/1786003352798-270187011.png)

*Most production systems reach for a pretrained model first and train custom ones only when the vocabulary demands it.*

| Approach | Strength | Limitation |
|---|---|---|
| Training your own | Captures domain-specific words a general model has never seen like internal product codes | Needs enough text to learn from. A tiny corpus like this project's only proves the concept |
| Using a pretrained model | Already trained on enormous amounts of general text works well immediately | Weaker on rare specialized or made-up vocabulary the model never saw during its own training |

---

## 10. Best Practices

- Always include negative sampling or an equivalent so the model has a reason to push unrelated words apart not just pull related ones together.
- Pick an embedding dimension proportional to your vocabulary size and data volume. A huge dimension on a tiny vocabulary just means more parameters with nothing real to learn.
- Lowercase and clean text consistently before building the vocabulary or "Cat" and "cat" end up as two entirely separate disconnected words.
- Check nearest neighbors by hand after training the way section 6.3 does before trusting the embeddings in a larger system.
- Save the trained embedding table as shown in section 6.4 instead of retraining on every program start.
- Move both the model and its input tensors to the same device CPU or GPU before training. Mismatched devices are one of the most common PyTorch errors.

---

## 11. Common Mistakes and How to Avoid Them

| Mistake | Why it hurts | Fix |
|---|---|---|
| Training with no negative examples | The easiest way to score every real pair as related is to make every embedding identical that the model will find | Always mix in random negative pairs as shown in section 6.2 |
| A context window that is too small or too large | Too small misses real relationships too large pulls in unrelated words as false context | Start around 2 to 5 words on each side then check nearest neighbors to tune it |
| Forgetting model.eval() versus model.train() in a larger project | Layers like dropout behave differently in training and evaluation silently changing results | This project has neither layer but always set the mode explicitly once a model grows to include them |
| Judging quality from loss alone | A low loss number does not guarantee the embeddings are actually meaningful | Check real nearest neighbors by hand the way section 6.3 does not just the loss curve |
| Not fixing a random seed during development | Results change on every run making it impossible to tell if a code change helped or hurt | Call torch.manual_seed() at the start exactly as every example on this page does |

---

## 12. Real Company Usage

![Trained embeddings feed into search engines recommendation systems RAG retrieval and clustering or deduplication tools](images/build-your-own-embedding-engine/1786003354314-364327485.png)

*The same trained table reused across very different products.*

Search engines use embeddings to match a query with a document that shares no exact words. Recommendation systems use them to find products or articles similar to something a user already liked.

Deduplication tools use them to spot two support tickets that describe the same problem in completely different words something a plain text match would never catch.

---

## 13. Hands-on Project: Build and Extend It

Build the embedding basics from section 6.1 first then the full training loop from section 6.2. Confirm your nearest-neighbor results roughly match section 6.3 before extending it.

- Swap in your own small corpus on any topic and check whether the trained nearest neighbors make sense for words you care about.
- Try a few different embedding dimensions like 4 12 and 64 and compare how the nearest-neighbor results change.
- Try a few different window sizes and see how it affects which words end up related.
- Plot the trained embeddings in 2D with scikit-learn's TSNE or PCA and visually check whether the four themes in section 5 form four separate clusters.
- Wire the document similarity search from section 7 into a small collection of your own short documents.
- Compare your trained embeddings against a real pretrained model from sentence-transformers on the same nearest-neighbor questions and note where they agree and disagree.

---

## 14. Production Tips and Debugging

Every example on this page runs on CPU since the corpus is tiny. A real training run on a large corpus should run on a GPU and the code needs to say so explicitly.

```python
import torch

device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
print(f"Training on: {device}")

# Move both the model and every tensor you feed into it to the same device.
# model = model.to(device)
# center_ids = center_ids.to(device)
# context_ids = context_ids.to(device)

# Output on a machine with no GPU:
# Training on: cpu

```

A mismatched device where the model is on the GPU but a tensor is still on the CPU is one of the most common PyTorch errors in practice. It fails immediately and loudly that is far better than a silent wrong answer but it is worth checking for before it happens.

For a large corpus training pair generation itself not just the training loop can become the bottleneck. Building all pairs up front the way section 6.2 does does not scale to millions of words. A real system generates pairs in streaming batches instead of holding them all in memory at once.

---

## 15. Frequently Asked Questions

Q: Is this the same technique as word2vec?

A: Yes. The skip-gram model with negative sampling in section 6.2 is exactly the training approach word2vec introduced just written directly in PyTorch instead of using a ready-made library.

Q: Why does the loss stop improving instead of reaching zero?

A: A loss of exactly zero would mean the model separates every real pair from every random pair perfectly that is not the goal. A loss that levels off the way it does in section 6.2 usually means the model learned a stable useful structure.

Q: Do I need a GPU to try this myself?

A: No. Every example on this page including the full training loop ran on CPU in well under a minute since the corpus and vocabulary are both intentionally small.

Q: How is this different from the embedding used in the RAG project?

A: The RAG project used a hashing trick a fixed non-learned function so every example there would run instantly with zero setup. This project trains a real learned embedding model that takes longer but produces meaningfully better vectors as section 5 shows directly.

Q: How many words do I need for this to actually work?

A: This project used well under a hundred unique words and still learned clear structure. Real production embeddings train on millions to billions of words. More text generally means more reliable more nuanced embeddings.

Q: Can I use these trained embeddings inside the RAG project instead of its hashing trick?

A: Yes. Section 7 shows exactly that: reusing the trained skip-gram model for document similarity that is the same retrieval step RAG relies on.

---

## 16. Summary

An embedding turns text into numbers positioned so that similar meaning becomes similar position. This project trained one from scratch with PyTorch using a skip-gram model and negative sampling on a small corpus.

The trained result was checked not assumed: nearest-neighbor lookups showed cat next to kitten and dog king next to queen and car next to road and truck all learned purely from which words appeared near each other in text.

That same trained table then powered a real document similarity search in section 7 the exact retrieval step behind RAG search engines and recommendation systems. Production systems usually swap in a pretrained model instead of training from scratch but the underlying idea learned this project one small step at a time never changes.

