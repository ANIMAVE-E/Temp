# CBOW

*AI Engineer › Deep Learning Fundamentals › Embeddings* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/cbow

The previous lesson introduced Word2Vec the general idea of learning word vectors from context. This lesson covers CBOW one of the two specific ways Word2Vec does this predicting a word from its surrounding context.

![Surrounding context words used to predict the target word as in CBOW](../images/cbow/1785844003171-217799063.png)

*This is exactly what CBOW does: it predicts a target word from the words surrounding it.*

---

## 1. Introduction

### 1.1 What is it?

CBOW short for continuous bag of words is a Word2Vec training approach that predicts a target word from the words surrounding it.

### 1.2 Why does it exist?

CBOW exists as one concrete efficient way to train Word2Vec turning the general idea of learning from context into a specific trainable prediction task.

### 1.3 Why should you learn it?

CBOW is one of the two classic Word2Vec architectures and understanding it makes the contrast with Skip-Gram covered in the next lesson much clearer.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Reading a sentence with one word blanked out a person can often guess the missing word just from the surrounding words. CBOW trains a model to do exactly this kind of guessing using the surrounding context to predict the missing word.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants an efficient way to train word vectors on a huge amount of text without manual labels. CBOW provides exactly this using the text itself to create a prediction task with the surrounding words as input and the target word as the label.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a concrete training approach like CBOW the general idea behind Word2Vec would have no clear way to actually be implemented and trained.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| CBOW | Continuous Bag of Words. Predicts a target word from its context |
| Target word | The centre word CBOW tries to predict |
| Context words | The surrounding words used as input. With a window of 2 there are up to four of them |
| Bag of words | The context is treated as an unordered set. Swapping the order of context words gives the same input |
| Continuous | The words are represented by dense real valued vectors and not by discrete counts |
| Hidden vector h | The average of the context word vectors which is the only thing the prediction step sees |

### 3.2 Fundamental principles

Take the sentence the cat sat on the mat with a window of 2 and cat as the target. The context words are the sat and on. Each context word is looked up in the input embedding matrix. The vectors are averaged into one hidden vector h. The model then scores every vocabulary word against h and is trained so that cat gets the highest probability. Because the context is averaged the order of the context words is lost. That is why it is called a bag of words.

![Context words the sat on the going into a CBOW model and predicting the target word cat](../images/cbow/1785774108372-550348913.png)

*This prediction task guessing the center word from its context is exactly what CBOW trains a model to do.*

### 3.3 Important components

- A context window defining how many surrounding words count as context.
- An averaging step combining context word vectors into one input representation.
- A prediction layer that guesses the target word from this combined context.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pick a target word and its surrounding context words within a window.
> - Look up the embedding vectors for each context word.
> - Average these context vectors into one combined representation.
> - Train the model to predict the target word from this combined context vector.

### 4.2 Internal processing

Internally CBOW has two matrices. W_in holds an input vector per word and W_out holds an output vector per word. For context ids c1 to cn the hidden vector is h = (W_in[c1] + ... + W_in[cn]) / n. The score of a candidate word w is the dot product of W_out[w] and h. A softmax over all scores gives P(w | context) and the loss is the negative log probability of the true target. On real vocabularies the full softmax is replaced by negative sampling or hierarchical softmax as explained in the previous lesson. Gensim averages by default with cbow_mean=1. Setting it to 0 sums the vectors instead.

### 4.3 Data flow

Context words flow into the model get averaged into one representation and that representation flows into a prediction step that outputs the most likely target word.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

CBOW uses context to predict the center word. Skip-Gram covered in the next lesson does the reverse using the center word to predict its context. These are the two Word2Vec approaches.

![CBOW using context to predict the center word and Skip-Gram using the center word to predict context as two Word2Vec approaches](../images/cbow/1785774109734-812284660.png)

*This exact contrast is what the next lesson explores in depth flipping the prediction direction CBOW uses here.*

### 5.2 Component interaction

- CBOW is one of the two specific training methods behind Word2Vec covered in the previous lesson.
- Skip-Gram covered next offers the opposite prediction direction from CBOW.
- The word embeddings CBOW produces feed into the same downstream uses covered earlier in this module.

### 5.3 Scalability considerations

CBOW tends to train faster than Skip-Gram. For each position it makes one prediction from the whole window. Skip-Gram makes one prediction per context word. With a window of 5 that is up to ten predictions per position. The original Word2Vec notes describe CBOW as several times faster and Skip-Gram as better for infrequent words.

### 5.4 Where it fits in production

CBOW is often chosen when training speed matters more than capturing rare word relationships especially on very large text corpora.

---

## 6. Examples

### 6.1 Beginner example

One CBOW forward pass by hand with numpy. The weights are random so the probabilities are close to equal. The point is to see each step: look up the context vectors and average them into h. Then score every word and turn the scores into probabilities with softmax.

```python
import numpy as np

vocab = ["the", "cat", "sat", "on", "mat"]
rng = np.random.default_rng(0)
W_in = rng.normal(0, 1.0, (5, 3))
W_out = rng.normal(0, 1.0, (5, 3))

context = ["the", "sat", "on", "the"]
ids = [vocab.index(w) for w in context]
h = W_in[ids].mean(axis=0)

scores = W_out @ h
probs = np.exp(scores) / np.exp(scores).sum()

print("context ids:", ids)
print("averaged context vector h:", h.round(3))
for word, p in zip(vocab, probs):
    print(f"P({word:>3} | context) = {p:.3f}")
```

Output:

```text
context ids: [0, 2, 3, 0]
averaged context vector h: [0.073 0.015 0.155]
P(the | context) = 0.180
P(cat | context) = 0.206
P(sat | context) = 0.231
P( on | context) = 0.191
P(mat | context) = 0.193
```

Training would push P(cat | context) towards 1 by adjusting the rows of W_in and W_out. Notice that the appears twice in the context and so counts twice in the average.

### 6.2 Intermediate example

Training a CBOW model in PyTorch and using it to fill in blanks. The corpus is tiny so this uses a full softmax over the vocabulary. The model also learns that rice and wheat play the same role.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
text = """the farmer grows rice in the field . the farmer grows wheat in the field .
the cook makes dal in the kitchen . the cook makes roti in the kitchen .
the driver parks the bus in the depot . the driver parks the truck in the depot .""".split()
vocab = sorted(set(text))
idx = {w: i for i, w in enumerate(vocab)}
window = 2

contexts, targets = [], []
for i in range(window, len(text) - window):
    ctx = text[i - window:i] + text[i + 1:i + window + 1]
    contexts.append([idx[w] for w in ctx])
    targets.append(idx[text[i]])
contexts, targets = torch.tensor(contexts), torch.tensor(targets)

class CBOW(nn.Module):
    def __init__(self, vocab_size, dim=16):
        super().__init__()
        self.embed = nn.Embedding(vocab_size, dim)
        self.out = nn.Linear(dim, vocab_size, bias=False)

    def forward(self, ctx):
        return self.out(self.embed(ctx).mean(dim=1))

model = CBOW(len(vocab))
optimizer = torch.optim.Adam(model.parameters(), lr=0.05)
for epoch in range(300):
    optimizer.zero_grad()
    loss = nn.functional.cross_entropy(model(contexts), targets)
    loss.backward()
    optimizer.step()
print(f"training pairs: {len(targets)}  final loss: {loss.item():.3f}")

def fill_blank(left, right):
    ctx = torch.tensor([[idx[w] for w in left + right]])
    probs = model(ctx).softmax(-1)[0]
    top = probs.topk(2)
    return [(vocab[i], round(p.item(), 2)) for p, i in zip(top.values, top.indices)]

print("the cook ___ dal in ->", fill_blank(["the", "cook"], ["dal", "in"]))
print("farmer grows ___ in the ->", fill_blank(["farmer", "grows"], ["in", "the"]))

E = model.embed.weight.detach()
cos = nn.functional.cosine_similarity
print(f"cosine(rice, wheat) = {cos(E[idx['rice']], E[idx['wheat']], dim=0):.2f}")
print(f"cosine(rice, bus)   = {cos(E[idx['rice']], E[idx['bus']], dim=0):.2f}")
```

Output:

```text
training pairs: 46  final loss: 0.206
the cook ___ dal in -> [('makes', 1.0), ('roti', 0.0)]
farmer grows ___ in the -> [('rice', 0.5), ('wheat', 0.5)]
cosine(rice, wheat) = 0.68
cosine(rice, bus)   = 0.16
```

For farmer grows ___ in the the model splits its bet evenly between rice and wheat. Both appeared in exactly that context. Words that fit the same contexts get pushed towards similar vectors which is the whole idea behind Word2Vec.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> fastText from Facebook AI Research supports both CBOW and Skip-Gram. Its pretrained vectors for 157 languages released in 2018 were trained with CBOW plus subword pieces on Common Crawl and Wikipedia text. CBOW was chosen for speed at that scale.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example training CBOW with Gensim 4 and asking it to predict a missing word. Install Gensim with pip install gensim. The corpus is repeated so the toy model has enough updates. Exact similarity scores depend on the Gensim version and platform.

```python
from gensim.models import Word2Vec

sentences = [
    ["the", "farmer", "grows", "rice", "in", "the", "field"],
    ["the", "farmer", "grows", "wheat", "in", "the", "field"],
    ["the", "cook", "makes", "dal", "in", "the", "kitchen"],
    ["the", "cook", "makes", "roti", "in", "the", "kitchen"],
] * 50

model = Word2Vec(
    sentences,
    vector_size=50,
    window=2,
    min_count=1,
    sg=0,
    cbow_mean=1,
    negative=5,
    epochs=20,
    workers=1,
    seed=42,
)

print(model.wv.most_similar("rice", topn=3))
print(model.predict_output_word(["farmer", "grows", "in", "the"], topn=3))
```

### 7.2 Code explanation

- sg=0 selects CBOW. It is also Gensim's default.
- cbow_mean=1 averages the context vectors. cbow_mean=0 sums them.
- negative=5 uses negative sampling with five noise words per example.
- predict_output_word takes a list of context words and returns the most likely centre words with probabilities. It needs negative sampling to be on.
- workers=1 and seed=42 make the run reproducible.

### 7.3 Best coding practices

- Choose CBOW when training speed on a large corpus matters more than fine-grained accuracy on rare words.
- Experiment with window size since it directly affects how much context CBOW averages together.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Gensim supporting CBOW training through a simple configuration flag.
- TensorFlow and PyTorch supporting custom CBOW implementations when more control is needed.

### 8.2 Frameworks

CBOW is available as a standard option in most Word2Vec implementations across popular natural language processing libraries.

### 8.3 Tools

Evaluation tools that measure word similarity or analogy accuracy help compare CBOW-trained vectors against alternatives like Skip-Gram.

### 8.4 When to use each

Use CBOW for faster training on large frequent-word-heavy corpora. Use Skip-Gram covered next when rare words matter more.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Trains faster than Skip-Gram since it predicts once per context window rather than once per context word.
- Works well for frequent words that appear often across the training corpus.

### 9.2 Drawbacks

- Tends to perform worse than Skip-Gram on rare words since averaging context can wash out their signal.
- Still produces a single fixed vector per word missing context-dependent meaning.

### 9.3 Trade-offs

CBOW trades some accuracy on rare words for faster training speed while Skip-Gram covered in the next lesson makes the opposite trade-off.

### 9.4 Common mistakes

- Choosing CBOW when the task specifically depends on strong representations for rare words.
- Using too large a context window causing the averaged context to lose useful detail.

---

## 10. Best Practices

### 10.1 Industry standards

A common industry practice picks CBOW or Skip-Gram based on corpus size and whether rare word quality matters for the task.

### 10.2 Optimization techniques

Tune the context window size and vector dimension specifically for CBOW since its averaging behavior responds differently to these settings than Skip-Gram does.

### 10.3 Performance recommendations

Compare CBOW and Skip-Gram results on a validation task before committing to one approach for a specific project.

---

## 11. Real Company Usage

### 11.1 Google

CBOW was introduced in Mikolov and others' 2013 paper Efficient Estimation of Word Representations in Vector Space together with Skip-Gram. The released word2vec tool supports both.

### 11.2 Meta

Facebook AI Research's fastText supports CBOW and Skip-Gram and trained its released word vectors for 157 languages with CBOW.

### 11.3 Gensim

The Gensim library uses CBOW as the default Word2Vec mode with sg=0.

### 11.4 Research use

Comparisons in the original papers and later studies found CBOW faster and slightly better on syntactic analogies while Skip-Gram did better on semantic analogies and rare words.

### 11.5 Masked language models

BERT's masked language modelling objective is a contextual descendant of the CBOW idea. It predicts a hidden word from the words around it but with a transformer that keeps word order.

### 11.6 Practical pattern

Teams with very large corpora and mostly frequent vocabulary choose CBOW for speed and use Skip-Gram when rare terms matter.

### 11.7 Production architecture

Production systems favoring fast training over rare word precision often choose CBOW over Skip-Gram for word vector training.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a CBOW model on a text corpus and compare its training time and vector quality against a Skip-Gram model.

### 12.2 Step-by-step implementation

1. Prepare a moderate-sized text corpus for training.
2. Train a Word2Vec model using CBOW by setting sg=0.
3. Train a second Word2Vec model using Skip-Gram for comparison.
4. Compare training time and the quality of word similarity results between the two.

### 12.3 Production-ready approach

A production-ready approach benchmarks both CBOW and Skip-Gram on the actual target task before choosing one for deployment.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is building CBOW windows that run past the sentence edges and fill the gap with padding ids that then get trained as real words. Another is expecting word order to matter. CBOW cannot tell dog bites man from man bites dog because it averages the context. A third is judging quality on a tiny corpus where the vectors are mostly noise.

### 13.2 Debugging techniques

If word vectors seem weak for uncommon words consider comparing results against a Skip-Gram trained model instead.

### 13.3 Monitoring

Monitor training time as a useful signal since CBOW should train noticeably faster than Skip-Gram on the same corpus.

### 13.4 Logging

Log which training approach CBOW or Skip-Gram was used for each model since this affects how the resulting vectors behave.

### 13.5 Security

Review training corpora for sensitive content before it becomes embedded into shared CBOW-trained vectors.

### 13.6 Cost optimization

CBOW's faster training time makes it a cost-effective choice when working with very large text corpora under tight compute budgets.

---

## 14. Summary

### 14.1 Key takeaways

- CBOW predicts a target word from its surrounding context words.
- It averages context word vectors together before making its prediction.
- It trains faster than Skip-Gram but can be weaker on rare words.

### 14.2 Important points to remember

- CBOW and Skip-Gram are the two main training approaches behind Word2Vec.
- CBOW works especially well on frequent words in large corpora.
- The next lesson covers Skip-Gram that reverses the prediction direction used here.

### 14.3 Quick revision

CBOW predicts a target word from its surrounding context averaging context word vectors together to make that prediction. The next lesson covers Skip-Gram that flips this around by predicting the surrounding context from a single word instead.

