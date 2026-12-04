# Skip-Gram

*AI Engineer › Deep Learning Fundamentals › Embeddings* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/skip-gram

The previous lesson covered CBOW predicting a word from its surrounding context. This lesson covers Skip-Gram the other classic Word2Vec approach that reverses that direction by predicting context from a word.

![A target word used to predict its surrounding context words as in Skip-Gram](../images/skip-gram/1785844004819-216871789.png)

*This is exactly what Skip-Gram does: it works in the opposite direction of CBOW predicting context from a target word.*

---

## 1. Introduction

### 1.1 What is it?

Skip-Gram is a Word2Vec training approach that predicts the surrounding context words given a single target word.

### 1.2 Why does it exist?

Skip-Gram exists as an alternative to CBOW offering better performance on rare words by making a separate prediction for each context word rather than averaging them together.

### 1.3 Why should you learn it?

Skip-Gram is the second of the two classic Word2Vec architectures and understanding both gives a complete picture of how Word2Vec actually works.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Given a single unusual word a person might try to guess what kind of words would likely appear around it in a sentence. Skip-Gram trains a model to do exactly this starting from one word and predicting its likely surrounding context.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needs strong word vectors even for rare or specialized terms that do not appear often in their data. Skip-Gram handles this better than CBOW since it gives each occurrence of a rare word its own dedicated training signal.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without an approach like Skip-Gram rare but important words could end up with weak low-quality vectors since CBOW's averaging tends to favor frequent words.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Skip-Gram | A Word2Vec approach that predicts each context word from a single centre word |
| Centre word | The single input word Skip-Gram starts from. Its vector v comes from the input matrix |
| Context vector u | The output matrix vector of a context word. The pair score is the dot product u · v |
| Skip-gram pair | One training example of centre word and one context word. A window of 2 gives up to four pairs per position |
| Negative sampling | The training trick that compares each true pair with k random noise words instead of a softmax over the whole vocabulary |
| Subsampling | Randomly dropping very frequent words like the before making pairs so training focuses on informative words |

### 3.2 Fundamental principles

Take the sentence the cat sat on the mat with a window of 2 and cat as the centre word. Skip-Gram turns this into four separate pairs: cat and the, cat and sat, cat and on, cat and the. For each pair the model must give the true context word a high score. The name comes from skip-grams in linguistics where pairs of words may have other words skipped between them.

![The target word cat going into a Skip-Gram model and predicting the context words the sat on the](../images/skip-gram/1785774184426-620103943.png)

*This reversed prediction direction from word to context is exactly what distinguishes Skip-Gram from CBOW.*

### 3.3 Important components

- A target word serving as the single input to the model.
- A context window defining which nearby words the model tries to predict.
- Separate predictions for each context word rather than one combined prediction like CBOW makes.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pick a target word from the training text.
> - Look up the target word's embedding vector.
> - Predict each nearby context word separately from this single vector.
> - Adjust the target word's vector based on how well these predictions matched the actual context.

### 4.2 Internal processing

Internally the full objective is P(context | centre) = softmax over the vocabulary of u_o · v_c. That needs a score for every vocabulary word on every step which is too slow. So Skip-Gram is trained with negative sampling. For each true pair the loss is -log σ(u_o · v_c) minus the sum over k noise words of log σ(-u_k · v_c). Here σ is the sigmoid. In plain words the true pair is pushed towards probability 1 of being real and each noise pair towards 0. Two more details from the original tool matter. The actual window size is sampled between 1 and the maximum for each centre word so near neighbours count more. And frequent words are randomly dropped. A rare word gets its own vector updated once for every pair it appears in. In CBOW it is only one of several averaged inputs. That is why Skip-Gram learns better vectors for rare words.

![Skip-Gram making one prediction per context word giving rare words more training signal and producing better vectors for uncommon words](../images/skip-gram/1785774185856-171960237.png)

*This extra training signal for rare words is the main practical advantage Skip-Gram has over CBOW.*

### 4.3 Data flow

A single target word flows into the model and separate predictions flow out for each position in its context window one at a time.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covered predicting context from a word one Word2Vec approach. The next lesson covers GloVe a different way to learn word vectors.

![This lesson covering predicting context from a word as one Word2Vec approach and the next lesson covering GloVe as a different way to learn word vectors](../images/skip-gram/1785774187380-893243234.png)

*GloVe covered next offers a genuinely different strategy for learning word vectors compared to the prediction-based approach Skip-Gram and CBOW both use.*

### 5.2 Component interaction

- Skip-Gram is the second of the two Word2Vec training approaches alongside CBOW covered in the previous lesson.
- GloVe covered next learns vectors from global co-occurrence counts. Levy and Goldberg showed in 2014 that Skip-Gram with negative sampling is implicitly factorising a shifted word co-occurrence PMI matrix so the two families are closer than they look.
- FastText later in this module extends Skip-Gram with subword pieces so it can build vectors for unseen words.

### 5.3 Scalability considerations

Skip-Gram trains more slowly than CBOW on large corpora since it makes many separate predictions per target word rather than one combined prediction.

### 5.4 Where it fits in production

Skip-Gram is often chosen when vector quality for rare or specialized words matters more than raw training speed.

---

## 6. Examples

### 6.1 Beginner example

Computing the negative sampling loss for one Skip-Gram pair and taking one gradient step on the centre vector. The numbers are small and made up so you can follow every value.

```python
import numpy as np

def sigmoid(x):
    return 1 / (1 + np.exp(-x))

v_center = np.array([0.5, -0.2, 0.8])
u_true = np.array([0.4, 0.1, 0.9])
u_noise = np.array([
    [-0.6, 0.3, -0.2],
    [0.1, -0.9, -0.4],
])

pos = sigmoid(u_true @ v_center)
neg = sigmoid(-(u_noise @ v_center))
loss = -np.log(pos) - np.log(neg).sum()

print(f"P(true context is real)  = {pos:.3f}")
print(f"P(noise words are fake)  = {neg.round(3)}")
print(f"negative sampling loss   = {loss:.3f}")

grad_center = -(1 - pos) * u_true + ((1 - neg)[:, None] * u_noise).sum(axis=0)
v_new = v_center - 0.5 * grad_center
pos_new = sigmoid(u_true @ v_new)
print(f"after one update, P(true context is real) = {pos_new:.3f}")
```

Output:

```text
P(true context is real)  = 0.711
P(noise words are fake)  = [0.627 0.522]
negative sampling loss   = 1.457
after one update, P(true context is real) = 0.771
```

One step moved the centre vector towards the true context vector and away from the noise vectors. Training repeats this for billions of pairs and also updates the u vectors.

### 6.2 Intermediate example

Building Skip-Gram pairs the way the real Word2Vec tool does. It uses subsampling of frequent words and a randomly shrunk window. The corpus is a few medical sentences with one rare drug name. The threshold t is set high because the corpus is tiny. Gensim's default is sample=1e-3 on real corpora.

```python
import random
from collections import Counter

random.seed(1)
corpus = ("the patient took the tablet . the doctor checked the patient . "
          "the tablet reduced the fever . the doctor prescribed azithromycin .").split()

counts = Counter(corpus)
total = len(corpus)
t = 0.05

def keep_prob(word):
    f = counts[word] / total
    return min(1.0, (t / f) ** 0.5 + t / f)

def skipgram_pairs(tokens, max_window=2):
    kept = [w for w in tokens if random.random() < keep_prob(w)]
    pairs = []
    for i, center in enumerate(kept):
        window = random.randint(1, max_window)
        for j in range(max(0, i - window), min(len(kept), i + window + 1)):
            if j != i:
                pairs.append((center, kept[j]))
    return kept, pairs

print(f"keep prob: the={keep_prob('the'):.2f}  azithromycin={keep_prob('azithromycin'):.2f}")
kept, pairs = skipgram_pairs(corpus)
print(f"tokens kept: {len(kept)} of {total}")
print("pairs for azithromycin:", [c for w, c in pairs if w == "azithromycin"])
print("pairs where 'the' is the context:", sum(1 for _, c in pairs if c == "the"))
```

Output:

```text
keep prob: the=0.57  azithromycin=1.00
tokens kept: 17 of 23
pairs for azithromycin: ['prescribed']
pairs where 'the' is the context: 8
```

The keep probability formula is sqrt(t / f) + t / f where f is the word's share of the corpus. That is the formula in the original C code and Gensim. The word the is kept only about 57 percent of the time while the rare drug name is always kept. On large corpora this both speeds up training and improves vectors for less frequent words.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Airbnb trained Skip-Gram embeddings for listings by treating each user's click session as a sentence and each listing as a word. Similar listing recommendations then came from nearest neighbours in that embedding space. This was published at KDD 2018.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example training Skip-Gram with Gensim 4 on a small medical corpus. Install Gensim with pip install gensim. The corpus is repeated so the toy model gets enough updates. Exact scores depend on the Gensim version and platform.

```python
from gensim.models import Word2Vec

sentences = [
    ["doctor", "prescribed", "azithromycin", "for", "the", "infection"],
    ["doctor", "prescribed", "amoxicillin", "for", "the", "infection"],
    ["patient", "took", "paracetamol", "for", "the", "fever"],
    ["patient", "took", "ibuprofen", "for", "the", "fever"],
] * 50

model = Word2Vec(
    sentences,
    vector_size=50,
    window=3,
    min_count=1,
    sg=1,
    negative=10,
    sample=1e-3,
    epochs=20,
    workers=1,
    seed=42,
)

print(model.wv.most_similar("azithromycin", topn=3))
print(model.wv.similarity("paracetamol", "ibuprofen"))
```

### 7.2 Code explanation

- sg=1 selects Skip-Gram. Gensim's default is CBOW so this flag is required.
- negative=10 uses ten noise words per true pair. The Word2Vec paper suggests 5 to 20 for small datasets and 2 to 5 for large ones.
- sample=1e-3 is the subsampling threshold for frequent words.
- window=3 is the maximum window. Gensim samples a smaller effective window for each centre word as in the original tool.
- wv.similarity returns the cosine similarity of two word vectors.

### 7.3 Best coding practices

- Choose Skip-Gram when rare word quality matters more than raw training speed.
- Expect longer training times with Skip-Gram compared to CBOW on the same corpus.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Gensim supporting Skip-Gram training through a simple configuration flag.
- TensorFlow and PyTorch supporting custom Skip-Gram implementations when more control is needed.

### 8.2 Frameworks

Skip-Gram is available as a standard option alongside CBOW in most Word2Vec implementations.

### 8.3 Tools

Evaluation tools measuring rare word similarity help confirm whether Skip-Gram is outperforming CBOW for a specific corpus.

### 8.4 When to use each

Use Skip-Gram when rare or specialized words matter for the task. Use CBOW covered in the previous lesson when training speed on frequent words matters more.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Produces stronger vectors for rare and specialized words than CBOW.
- Gives each context word its own dedicated training signal.

### 9.2 Drawbacks

- Trains more slowly than CBOW since it makes multiple predictions per target word.
- Still produces a single fixed vector per word missing context-dependent meaning.

### 9.3 Trade-offs

Skip-Gram trades training speed for stronger rare word vectors the opposite trade-off from CBOW covered in the previous lesson.

### 9.4 Common mistakes

- Choosing Skip-Gram for a very large corpus without accounting for its slower training time.
- Not comparing Skip-Gram against CBOW results before settling on one approach.

---

## 10. Best Practices

### 10.1 Industry standards

A common industry practice chooses Skip-Gram specifically when a corpus contains many important rare or domain-specific words.

### 10.2 Optimization techniques

Tune the window negative and sample settings together. Small windows of 2 to 5 favour words that are used the same way grammatically. Larger windows of 10 or more favour topic similarity. Raise negative on small corpora and lower it on very large ones to save time.

### 10.3 Performance recommendations

Evaluate Skip-Gram specifically on rare word similarity tasks since that is where its advantage over CBOW shows up most clearly.

---

## 11. Real Company Usage

### 11.1 Google

Mikolov and others at Google introduced Skip-Gram in 2013. Their follow up paper Distributed Representations of Words and Phrases added negative sampling and subsampling and trained phrase vectors such as New York Times.

### 11.2 Airbnb

Airbnb's KDD 2018 paper trained Skip-Gram listing embeddings on click sessions for real time search personalisation.

### 11.3 Yahoo

Yahoo's 2015 prod2vec paper used the Skip-Gram idea on sequences of purchased products taken from email receipts to recommend products.

### 11.4 Graph embeddings

DeepWalk in 2014 and node2vec in 2016 ran random walks over graphs and fed the walks to Skip-Gram to learn node embeddings. Many recommendation and fraud systems later reused this approach.

### 11.5 Meta

fastText from Facebook AI Research extends Skip-Gram with character n-grams so it can build vectors for rare and unseen words. It is covered later in this module.

### 11.6 Practical pattern

Any system with sequences of ids such as songs in playlists products in carts or pages in sessions can reuse Skip-Gram to learn item embeddings.

### 11.7 Production architecture

Production systems handling specialized vocabularies often choose Skip-Gram over CBOW for stronger rare word representation.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a Skip-Gram model on a specialized text corpus and evaluate its handling of rare domain-specific terms.

### 12.2 Step-by-step implementation

1. Prepare a text corpus containing both common and rare specialized terms.
2. Train a Word2Vec model using Skip-Gram by setting sg=1.
3. Train a CBOW model on the same corpus for comparison.
4. Compare vector quality specifically for the rare specialized terms.

### 12.3 Production-ready approach

A production-ready approach benchmarks Skip-Gram against CBOW directly on the words that matter most for the target task before deployment.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is forgetting sg=1 in Gensim and training CBOW by accident since CBOW is the default. Another is setting min_count so high that the rare words you care about are dropped from the vocabulary before Skip-Gram can help them. A third is reading similarity scores from a tiny corpus as if they were meaningful.

### 13.2 Debugging techniques

If training feels too slow consider whether CBOW might meet the task's needs with much less compute.

### 13.3 Monitoring

Monitor vector quality specifically for rare words since that is the main area Skip-Gram is expected to outperform CBOW.

### 13.4 Logging

Log which training approach CBOW or Skip-Gram was used for each model since it affects rare word behavior significantly.

### 13.5 Security

Review specialized training corpora for sensitive domain-specific content before it becomes embedded into shared vectors.

### 13.6 Cost optimization

Reserve Skip-Gram's higher training cost for cases where rare word quality genuinely matters for the target task.

---

## 14. Summary

### 14.1 Key takeaways

- Skip-Gram predicts context words from a single target word.
- It gives each context word its own dedicated training signal helping rare words.
- It trains more slowly than CBOW but often produces better rare word vectors.

### 14.2 Important points to remember

- Skip-Gram and CBOW covered in the previous lesson are the two classic Word2Vec training approaches.
- Choose Skip-Gram when rare or specialized words matter for the task.
- The next lesson covers GloVe a different way to learn word vectors.

### 14.3 Quick revision

Skip-Gram predicts the surrounding context from a single target word giving rare words stronger more individual training signal than CBOW. The next lesson covers GloVe that learns word vectors using a different count-based strategy.

