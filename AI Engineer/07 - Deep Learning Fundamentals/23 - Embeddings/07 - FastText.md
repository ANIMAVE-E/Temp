# FastText

*AI Engineer › Deep Learning Fundamentals › Embeddings* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/fasttext

The previous lesson covered GloVe that learns one fixed vector per whole word. This lesson covers FastText that learns vectors for subword pieces too helping it handle rare and unseen words much better.

![A word broken into character chunks with embeddings built from those subword pieces handling rare words better as in FastText](../images/fasttext/1785844008154-356617073.png)

*This is exactly what FastText does: it builds embeddings from subword pieces so it handles rare or unseen words gracefully.*

---

## 1. Introduction

### 1.1 What is it?

FastText is a word embedding method from Facebook AI Research published by Bojanowski Grave Joulin and Mikolov in 2017. It keeps the Skip-Gram training idea from Word2Vec but represents every word as a bag of character n-grams. The vector of a word is the sum of the vectors of its n-grams plus a vector for the whole word.

### 1.2 Why does it exist?

Word2Vec and GloVe give each word one independent vector. A word missing from the training vocabulary gets no vector at all and rare words get poor vectors because they appear only a few times. They also ignore the fact that playing played and player share a root. FastText fixes all three problems by sharing information through common character pieces.

### 1.3 Why should you learn it?

FastText is still a strong and cheap choice for noisy text such as search queries chat messages and reviews with typos. It also matters for Indian languages like Hindi Tamil and Marathi where one root word appears in many inflected forms. Its idea of building words from smaller pieces is also a stepping stone to the subword tokenizers used by large language models later in this course.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Someone who has never seen the word **playfulness** can still guess its meaning by spotting the familiar pieces **play** **ful** and **ness** inside it. FastText works the same way. It breaks an unfamiliar word into character pieces it already has vectors for and adds them up to estimate the meaning.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's text data contains many typos rare product names or made-up words that a standard word embedding has never seen. FastText handles these cases gracefully by building vectors from smaller familiar subword pieces instead of failing completely.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without subword awareness a model has no way to represent a word it never saw during training forcing it to treat every unseen word identically as unknown.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| FastText | A Skip-Gram style word embedding method that represents each word as a bag of character n-grams |
| Character n-gram | A run of n consecutive characters inside a word such as pla or play |
| Boundary markers | The symbols  added around a word so prefixes and suffixes are different from the same letters in the middle |
| Hashing buckets | A fixed size table (2 million rows by default) that n-grams are hashed into to keep memory bounded |
| Out of vocabulary word | A word not seen during training that FastText can still represent using its n-grams |

### 3.2 Fundamental principles

FastText first wraps each word in boundary markers so where becomes . It then takes every character n-gram with n from 3 to 6 by default. With n = 3 the word where gives . The whole word  is also kept as its own unit. The vector for where is the sum of all these pieces. The diagram below shows a simplified version for playing using only 4 character pieces without boundary markers.

![The word playing splitting into subword pieces play layi ayin ying and these pieces combining into a final word vector](../images/fasttext/1785774340433-351735757.png)

*This subword breakdown is exactly what lets FastText handle words that never appeared during training.*

The table shows how one word expands into pieces with the default settings.

| Setting | Pieces for |
|---|---|
| n = 3 |  |
| n = 4 |  |
| n = 5 |  |
| n = 6 |  |
| Whole word |  |

That is 22 n-grams plus the whole word. Notice that ing> (a suffix) is a different piece from ing in the middle of a word like kingdom. This is why the boundary markers matter.

### 3.3 Important components

- A subword rule that adds  around each word and extracts all character n-grams of length min_n to max_n (3 to 6 by default).
- A hashing step that maps each n-gram into one of a fixed number of buckets so memory does not grow with every new n-gram.
- An input matrix holding vectors for whole words and for n-gram buckets.
- A Skip-Gram objective with negative sampling exactly as in the Word2Vec lessons but where the centre word vector is the sum of its pieces.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Wrap each word in  and extract its character n-grams of length 3 to 6.
> - Hash each n-gram into one of about 2 million buckets.
> - For each centre word sum the vectors of its n-gram buckets and its own word vector.
> - Train with Skip-Gram and negative sampling to predict nearby context words from this summed vector.
> - After training an unseen word is split into n-grams the same way and their vectors are summed to give its vector.

### 4.2 Internal processing

Internally FastText stores two kinds of rows in one input matrix: rows for known words and rows for n-gram hash buckets. During training the gradient from every context prediction flows into all the n-gram rows of the centre word. So the vector for ing is shaped by every word ending in ing in the corpus. For an unseen word only the n-gram rows are summed since it has no whole word row. Two different n-grams can collide in the same bucket. This adds a little noise but keeps memory fixed.

### 4.3 Data flow

Text flows through the subword splitting step first then through vector lookup and combination producing a final word vector ready for downstream use.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An unseen word like playfulness breaks into known subword pieces. FastText still produces a useful vector estimate from these familiar pieces even though it never saw the full word during training.

![An unseen word playfulness being broken into known subword pieces and still producing a useful vector estimate](../images/fasttext/1785774341877-964091659.png)

*This ability to handle genuinely unseen words is the single biggest practical advantage FastText has over Word2Vec and GloVe.*

### 5.2 Component interaction

- FastText builds on the same basic word vector idea as Word2Vec and GloVe covered in earlier lessons.
- Sentence embeddings covered in the next lesson can build on top of FastText or similar word vectors.
- FastText vectors plug into the same downstream architectures as any other word embedding covered earlier in this module.

### 5.3 Scalability considerations

FastText needs much more memory than Word2Vec. With the default 2 million buckets and 300 dimensions the n-gram matrix alone is 600 million floats or about 2.4 GB in float32 before counting whole word vectors. Reducing the bucket count the vector size or using the official quantize command shrinks models a lot with a small loss in accuracy.

### 5.4 Where it fits in production

FastText is often chosen in production for tasks involving user-generated text since it handles typos and rare words far more gracefully than earlier methods.

---

## 6. Examples

### 6.1 Beginner example

Training a small FastText model with Gensim (pip install gensim) and asking for the vector of catlike which never appears in the training data.

```python
from gensim.models import FastText

sentences = [
    ["the", "cat", "sat", "on", "the", "mat"],
    ["the", "dog", "sat", "on", "the", "rug"],
    ["a", "cat", "chased", "the", "dog"],
] * 100

model = FastText(sentences, vector_size=50, window=2, min_count=1, min_n=3, max_n=6, epochs=10)

print("catlike" in model.wv.key_to_index)
print(model.wv["catlike"].shape)
print(model.wv.most_similar("catlike", topn=3))
```

The first line prints False because catlike is not in the vocabulary. The second prints (50,) because FastText still builds a 50 dimensional vector for it from its n-grams. The neighbours printed on the third line vary from run to run on such a tiny corpus but words that share pieces like cat tend to appear near the top.

### 6.2 Intermediate example

Seeing exactly how FastText splits a word into character n-grams and hashes them into buckets. fastText itself uses a variant of the FNV-1a hash shown here.

```python
def char_ngrams(word, min_n=3, max_n=6):
    token = f"<{word}>"
    grams = []
    for n in range(min_n, max_n + 1):
        for i in range(len(token) - n + 1):
            gram = token[i:i + n]
            if gram != token:
                grams.append(gram)
    return grams

def fnv1a(text):
    h = 2166136261
    for byte in text.encode("utf-8"):
        h ^= byte
        h = (h * 16777619) % 2**32
    return h

print(char_ngrams("where", 3, 3))
print(len(char_ngrams("playing")), "n-grams of length 3 to 6 for playing")
buckets = 2_000_000
for gram in char_ngrams("where", 3, 3):
    print(gram, "-> bucket", fnv1a(gram) % buckets)
```

Output:

```text
['<wh', 'whe', 'her', 'ere', 're>']
22 n-grams of length 3 to 6 for playing
<wh -> bucket 167652
whe -> bucket 420941
her -> bucket 1473420
ere -> bucket 1529033
re> -> bucket 867498
```

Every n-gram lands in a bucket between 0 and 1,999,999. Any word in any spelling can be split and hashed this way which is why FastText never has a truly unknown word.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An Indian e-commerce search box receives queries like **mobil cover** **samsng charger** and Hinglish words like **chappal**. A Word2Vec model trained on the product catalogue has no vector for misspelt queries. A FastText model trained on the same catalogue and past queries still gives them vectors close to the correct words because most of their character n-grams match. Teams also use Meta's pretrained FastText vectors for 157 languages including Hindi Bengali and Tamil as a quick starting point.

---

## 7. Code Implementation

### 7.1 Complete implementation

This complete example trains a tiny FastText style Skip-Gram model in PyTorch. Each word vector is the sum of its hashed n-gram vectors (using nn.EmbeddingBag) plus its own word vector. After training it builds vectors for two words that never appeared in the corpus.

```python
import torch
import torch.nn as nn
import torch.nn.functional as F

def char_ngrams(word, min_n=3, max_n=6):
    token = f"<{word}>"
    return [token[i:i + n] for n in range(min_n, max_n + 1)
            for i in range(len(token) - n + 1) if token[i:i + n] != token]

def fnv1a(text):
    h = 2166136261
    for byte in text.encode("utf-8"):
        h = ((h ^ byte) * 16777619) % 2**32
    return h

corpus = [
    "children are playing cricket in the park",
    "she was playing football with friends",
    "they played cricket all day",
    "he plays football every evening",
    "we are eating rice and dal",
    "she was eating mangoes in summer",
    "they ate rice at night",
    "he eats dal with roti",
] * 30
sentences = [s.split() for s in corpus]
vocab = sorted({w for s in sentences for w in s})
word_id = {w: i for i, w in enumerate(vocab)}
BUCKETS, DIM = 50_000, 32

def subword_ids(word):
    ids = [len(vocab) + fnv1a(g) % BUCKETS for g in char_ngrams(word)]
    if word in word_id:
        ids.append(word_id[word])
    return ids

class FastTextSkipGram(nn.Module):
    def __init__(self):
        super().__init__()
        self.inp = nn.EmbeddingBag(len(vocab) + BUCKETS, DIM, mode="sum")
        self.out = nn.Embedding(len(vocab), DIM)
        nn.init.uniform_(self.inp.weight, -0.5 / DIM, 0.5 / DIM)
        nn.init.zeros_(self.out.weight)

    def word_vectors(self, words):
        ids, offsets = [], []
        for w in words:
            offsets.append(len(ids))
            ids.extend(subword_ids(w))
        return self.inp(torch.tensor(ids), torch.tensor(offsets))

pairs = [(s[i], s[j]) for s in sentences for i in range(len(s))
         for j in range(max(0, i - 2), min(len(s), i + 3)) if i != j]

torch.manual_seed(0)
model = FastTextSkipGram()
opt = torch.optim.Adam(model.parameters(), lr=0.01)
for epoch in range(5):
    perm = torch.randperm(len(pairs))
    total = 0.0
    for start in range(0, len(pairs), 256):
        batch = [pairs[k] for k in perm[start:start + 256].tolist()]
        centers = model.word_vectors([c for c, _ in batch])
        ctx = torch.tensor([word_id[o] for _, o in batch])
        neg = torch.randint(0, len(vocab), (len(batch), 5))
        pos_score = (centers * model.out(ctx)).sum(-1)
        neg_score = torch.bmm(model.out(neg), centers.unsqueeze(-1)).squeeze(-1)
        loss = -(F.logsigmoid(pos_score) + F.logsigmoid(-neg_score).sum(-1)).mean()
        opt.zero_grad()
        loss.backward()
        opt.step()
        total += loss.item()
    print(f"epoch {epoch} loss {total:.2f}")

with torch.no_grad():
    words = ["playing", "eating", "cricket", "rice"]
    known = F.normalize(model.word_vectors(words), dim=-1)
    for unseen in ["playful", "eatery"]:
        v = F.normalize(model.word_vectors([unseen]), dim=-1)[0]
        sims = (known @ v).tolist()
        print(unseen, "in vocab:", unseen in word_id,
              {w: round(s, 2) for w, s in zip(words, sims)})
```

Output:

```text
epoch 0 loss 52.54
epoch 1 loss 38.98
epoch 2 loss 31.22
epoch 3 loss 25.49
epoch 4 loss 22.56
playful in vocab: False {'playing': 0.84, 'eating': 0.41, 'cricket': 0.39, 'rice': 0.25}
eatery in vocab: False {'playing': 0.38, 'eating': 0.59, 'cricket': 0.25, 'rice': 0.57}
```

The loss falls as training goes on. The model never saw playful or eatery but their vectors are built from shared pieces. playful is most similar to playing and eatery is most similar to eating. A whole word model like Word2Vec would raise a KeyError for both.

### 7.2 Code explanation

- char_ngrams and fnv1a reproduce the FastText subword rule and bucket hashing.
- subword_ids returns all bucket rows for a word and adds the whole word row only if the word is in the vocabulary.
- nn.EmbeddingBag with mode sum adds up all those rows in one fast operation.
- The loss is the same negative sampling objective used for Skip-Gram in the earlier lessons.
- playful and eatery are out of vocabulary yet playful lands closest to playing and eatery lands closest to eating because they share n-grams like <pla play and <ea eat.

### 7.3 Best coding practices

- Use FastText when the task involves informal text with typos slang or rare words.
- Keep min_n and max_n at 3 and 6 for English. Try a wider range for agglutinative languages with long words.
- Reduce bucket and vector_size when memory is tight and measure the accuracy change.
- Save the full model (not only the word vectors) when you need vectors for unseen words later since those need the n-gram buckets.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Gensim's gensim.models.FastText for training and loading Facebook format .bin files with gensim.models.fasttext.load_facebook_model.
- The official fastText library and command line tool from Meta which also does fast text classification and language identification. Its GitHub repository was archived in 2024 so it no longer gets updates and newer Python setups may need a community built wheel.
- Pretrained vectors from the fastText project: English vectors trained on Wikipedia and Common Crawl and Common Crawl vectors for 157 languages.

### 8.2 Frameworks

FastText vectors can be loaded into most deep learning frameworks as a starting point for an embedding layer just like Word2Vec or GloVe vectors.

### 8.3 Tools

Test on a list of rare misspelled and unseen words. The official tool has print-word-vectors and nn commands for quick checks and Gensim gives most_similar for the same purpose.

### 8.4 When to use each

Use FastText when handling unseen or rare words matters. Use GloVe or Word2Vec when the vocabulary is well-defined and stable.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Can represent words never seen during training by combining subword vectors.
- Handles typos slang and rare morphological variants better than earlier methods.

### 9.2 Drawbacks

- Requires much more memory than Word2Vec because of the n-gram bucket matrix (gigabytes with default settings).
- Still produces a single fixed vector per word missing context dependent meaning.
- Words that look alike but mean different things (like sing and single) can get vectors that are too close.

### 9.3 Trade-offs

FastText trades extra memory and somewhat slower training for much better handling of rare and unseen words. On clean text with a fixed vocabulary Word2Vec and GloVe can be just as good and lighter.

### 9.4 Common mistakes

- Using FastText without adjusting subword length settings for the target language's structure.
- Assuming FastText solves context-dependent meaning that it does not.

---

## 10. Best Practices

### 10.1 Industry standards

A common industry practice chooses FastText specifically for tasks involving informal noisy or rare-word-heavy text.

### 10.2 Optimization techniques

Tune subword length ranges and vector dimension based on the specific characteristics of the target language and domain.

### 10.3 Performance recommendations

Evaluate FastText specifically on rare and unseen words since that is where its advantage over Word2Vec and GloVe is clearest.

---

## 11. Real Company Usage

### 11.1 Meta (Facebook AI Research)

FastText was created at Facebook AI Research and released as open source along with pretrained word vectors and the lid.176 language identification model that recognises 176 languages.

### 11.2 Pretrained vectors for 157 languages

The fastText team published Common Crawl and Wikipedia vectors for 157 languages in 2018. These are a common starting point for low resource languages including many Indian languages.

### 11.3 Language identification in data pipelines

The lid.176 model is widely used to filter web text by language when building training datasets for language models because it is small and very fast on a CPU.

### 11.4 Gensim

Gensim implements FastText training and can load the official .bin models. This is how many Python teams use FastText vectors inside their own pipelines.

### 11.5 Link to modern tokenizers

Modern language models do not use FastText vectors but they share its core idea. Subword tokenizers such as BPE (covered in the Large Language Models module) also break rare words into smaller known pieces.

### 11.6 Production architecture

Production systems handling noisy informal user text often choose FastText specifically for its resilience to typos and rare words.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a FastText model and test its ability to represent misspelled or unseen versions of common words.

### 12.2 Step-by-step implementation

1. Train a FastText model on a moderate-sized text corpus.
2. Test it with a few common words and their misspelled variants.
3. Compare its handling of these variants against a Word2Vec model trained on the same corpus.
4. Discuss why FastText handles these cases better.

### 12.3 Production-ready approach

A production-ready approach chooses FastText specifically when the application expects noisy informal or rare-word-heavy input text.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is saving only the KeyedVectors of known words and then expecting vectors for unseen words. Another is loading a .vec text file which has whole word vectors only and no n-gram buckets so unseen words cannot be handled. Use the .bin file for that.

### 13.2 Debugging techniques

Test with deliberately misspelled or unseen words to verify FastText is actually providing better coverage than a whole-word embedding method.

### 13.3 Monitoring

Monitor how often the application encounters genuinely novel words confirming FastText's subword handling remains valuable over time.

### 13.4 Logging

Log the subword length settings and corpus used for each trained FastText model for reproducibility.

### 13.5 Security

Review training corpora for sensitive content before it becomes embedded into shared FastText vectors including any encoded within subwords.

### 13.6 Cost optimization

FastText's slightly higher memory cost is often worth it for applications where handling rare and unseen words reliably matters.

---

## 14. Summary

### 14.1 Key takeaways

- FastText builds word vectors from smaller subword pieces.
- It can represent words never seen during training by combining familiar subword vectors.
- It handles typos slang and rare words far better than Word2Vec or GloVe.

### 14.2 Important points to remember

- FastText requires more memory than Word2Vec since it stores subword vectors as well.
- It is especially useful for noisy or informal text data.
- The next lesson covers sentence embeddings representing entire sentences as single vectors.

### 14.3 Quick revision

FastText builds word vectors from smaller subword pieces letting it handle rare misspelled or entirely unseen words far better than earlier methods. The next lesson covers sentence embeddings extending this idea from single words to entire sentences.

