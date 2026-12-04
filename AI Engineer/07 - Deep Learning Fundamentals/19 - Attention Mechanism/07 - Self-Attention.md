# Self-Attention

*AI Engineer › Deep Learning Fundamentals › Attention Mechanism* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/self-attention

The previous lesson covered additive attention an older learned alternative to dot product comparison. Self-attention applies attention within a single sequence itself relating every position to every other position in that same input.

![Each position in a sequence attending to every position in that same sequence](../images/self-attention/1785843791693-568942012.png)

*This is exactly what self-attention does: it lets every position in a sequence look at every other position in that same sequence.*

---

## 1. Introduction

### 1.1 What is it?

Self-attention relates every position in a sequence to every other position in that same sequence. Each token produces its own query key and value from the same input. Each token's query is compared with the keys of all tokens including itself. The output for that token is a weighted average of all the values. A sentence of n tokens goes in and n new vectors come out. Each new vector now carries information from the whole sentence.

### 1.2 Why does it exist?

In an RNN information from word 1 reaches word 50 only after passing through 49 steps and it fades on the way. In self-attention word 50 looks at word 1 directly in one step. Every pair of positions is one step apart and all positions are computed in parallel. This makes long range links easier to learn and makes training fast on GPUs.

### 1.3 Why should you learn it?

Self-attention is the core mechanism behind transformer architectures covered in the next module making it one of the most important concepts in this entire module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Understanding the word it in a sentence often requires looking at other words in that same sentence to figure out exactly what it refers to. Self-attention lets a model look at every other word in the sentence in exactly this same way to build a full contextual understanding.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants each word in a sentence to be understood in the context of every other word not processed in isolation or only in relation to nearby words. Self-attention directly provides this full-context understanding.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without self-attention a model would need to rely on recurrence covered in earlier modules to slowly propagate information between distant positions one step at a time.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Self-attention | Attention where query key and value all come from the same sequence |
| Context-aware representation | A representation of a position informed by every other position in the sequence |
| Position relationship | How relevant two positions in a sequence are to each other |

### 3.2 Fundamental principles

In encoder-decoder attention from an earlier lesson the query comes from the decoder while keys and values come from the encoder. In self-attention query key and value all come from the same sequence X. In matrix form Q = XWQ and K = XWK and V = XWV and the output is softmax(QKT/√dk)V. For n tokens the weight matrix is n × n. Row i tells you how much token i attends to each token.

| Variant | What each token can see | Where it is used |
|---|---|---|
| Bidirectional self-attention | Every token before and after it | Encoders such as BERT |
| Causal (masked) self-attention | Only itself and earlier tokens | Decoders such as GPT style language models |

A causal mask sets the scores for future tokens to minus infinity before softmax so their weights become zero. Without it a language model could read the next word while learning to predict it.

![Encoder-decoder attention having the query from the decoder and keys from the encoder self-attention having query key and value all come from the same sequence and these being two different attention setups](../images/self-attention/1785771625540-270772298.png)

*This shift to a single shared source for query key and value is exactly what defines self-attention as distinct from encoder-decoder attention covered in an earlier lesson.*

### 3.3 Important components

- The same input sequence serving as the source for query key and value.
- Learned projections WQ WK and WV that turn this shared input into distinct query key and value vectors.
- An n × n matrix of attention weights describing how much each position relates to every other position.
- An optional causal mask that hides future positions in decoder models.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take the input sequence and create query key and value versions of it using separate learned transformations.
> - For each position compare its query against every position's key using scaled dot product attention covered in an earlier lesson.
> - Use these comparisons to weight and combine every position's value.
> - The result is a new context-aware representation for every position in the sequence.

### 4.2 Internal processing

Internally self-attention computes all n × n scores with one matrix multiplication. Self-attention on its own has no idea of order. If you shuffle the input tokens the outputs are shuffled in the same way and nothing else changes. This is why transformers add positional information to the input as covered in the next module.

### 4.3 Data flow

The same input sequence flows into separate query key and value transformations with the resulting attention calculation producing a new richer representation for every position at once.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In bidirectional self-attention every word in a sentence attends to every other word including itself and words both before and after. In causal self-attention a word attends only to itself and earlier words. Both build context-aware representations.

![Every word in a sentence attending to every other word including itself and words both before and after and this building rich context-aware representations](../images/self-attention/1785771626918-283162057.png)

*This ability to relate every position to every other regardless of distance is exactly what makes self-attention so powerful for understanding sequences.*

### 5.2 Component interaction

- Self-attention uses scaled dot product attention covered in an earlier lesson as its core comparison mechanism.
- Cross attention covered in the next lesson extends this idea to relate positions across two different sequences.
- Multi-head attention covered later in this module runs several self-attention calculations in parallel for richer representations.

### 5.3 Scalability considerations

Self-attention's cost grows quadratically with sequence length because the n × n score matrix must be built. Going from 1000 to 8000 tokens makes it 64 times larger. Long context models handle this with fused kernels such as FlashAttention and with sparse or sliding window patterns.

### 5.4 Where it fits in production

Self-attention is the foundational mechanism inside every production transformer-based model covered in the next module from language models to vision transformers.

---

## 6. Examples

### 6.1 Beginner example

Here is self-attention by hand for a three word sentence. To keep it simple the projections are left out so Q K and V all equal the input X. Each word is a two number vector.

```python
import numpy as np

words = ["Ravi", "plays", "cricket"]
X = np.array([[1.0, 0.0],
              [0.5, 0.5],
              [0.0, 1.0]])

Q, K, V = X, X, X
scores = Q @ K.T / np.sqrt(2)
weights = np.exp(scores) / np.exp(scores).sum(axis=1, keepdims=True)
output = weights @ V

print("weights (row = query word):")
for word, row in zip(words, weights):
    print(f"{word:8s}", row.round(3))
print("new vectors:")
for word, row in zip(words, output):
    print(f"{word:8s}", row.round(3))

# weights (row = query word):
# Ravi     [0.456 0.32  0.225]
# plays    [0.333 0.333 0.333]
# cricket  [0.225 0.32  0.456]
# new vectors:
# Ravi     [0.615 0.385]
# plays    [0.5 0.5]
# cricket  [0.385 0.615]
```

Ravi attends most to itself then to plays then to cricket. Its new vector [0.615 0.385] has picked up part of cricket. plays scores the same with every word (0.5 each) so it gets equal weights. In a real model the learned projections make these patterns far richer.

### 6.2 Intermediate example

Two properties every practitioner should check for themselves. First self-attention without position information does not care about order. Second a causal mask stops each token from looking ahead.

```python
import torch
import torch.nn.functional as F

torch.manual_seed(0)
x = torch.randn(1, 4, 8)

out = F.scaled_dot_product_attention(x, x, x)
order = torch.tensor([3, 2, 1, 0])
out_shuffled = F.scaled_dot_product_attention(x[:, order], x[:, order], x[:, order])
print("shuffling input only shuffles output:", torch.allclose(out[:, order], out_shuffled, atol=1e-6))

mask = torch.tril(torch.ones(4, 4, dtype=torch.bool))
scores = (x @ x.transpose(1, 2)) / 8 ** 0.5
weights = torch.softmax(scores.masked_fill(~mask, float("-inf")), dim=-1)
print("causal weights:")
print(weights[0].round(decimals=2))
causal = F.scaled_dot_product_attention(x, x, x, is_causal=True)
print("matches is_causal=True:", torch.allclose(weights @ x, causal, atol=1e-6))

# shuffling input only shuffles output: True
# causal weights:
# tensor([[1.0000, 0.0000, 0.0000, 0.0000],
#         [0.2700, 0.7300, 0.0000, 0.0000],
#         [0.0100, 0.0100, 0.9800, 0.0000],
#         [0.1700, 0.2300, 0.0100, 0.5800]])
# matches is_causal=True: True
```

Every value above the diagonal is zero so token 1 sees only itself and token 4 sees all four. The built in is_causal=True flag gives the same result without building the mask yourself.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In BERT style encoders self-attention lets the word bank look at river or loan elsewhere in the sentence before deciding its meaning. In GPT style chat models causal self-attention runs in every layer and the keys and values of earlier tokens are kept in a KV cache so each new token only computes its own query key and value.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example implementing self-attention with PyTorch.

```python
import math
import torch
import torch.nn as nn
import torch.nn.functional as F

torch.manual_seed(0)
dim = 16
sequence = torch.rand(1, 4, dim)

query_layer = nn.Linear(dim, dim)
key_layer = nn.Linear(dim, dim)
value_layer = nn.Linear(dim, dim)

query = query_layer(sequence)
key = key_layer(sequence)
value = value_layer(sequence)

scores = torch.matmul(query, key.transpose(1, 2)) / math.sqrt(dim)
weights = F.softmax(scores, dim=-1)
output = torch.matmul(weights, value)

print("Weights shape:", weights.shape)
print("Each row sums to 1:", torch.allclose(weights.sum(dim=-1), torch.ones(1, 4)))
print("Output shape:", output.shape)

# Weights shape: torch.Size([1, 4, 4])
# Each row sums to 1: True
# Output shape: torch.Size([1, 4, 16])
```

### 7.2 Code explanation

- query key and value are all derived from the same sequence which is what makes this self-attention.
- The weights have shape (1 4 4). Row i holds token i's weights over all four tokens.
- The output has the same shape as the input but each position now contains context gathered from every other position.
- There is no mask here so this is bidirectional. Add a causal mask for a decoder.

### 7.3 Best coding practices

- Use F.scaled_dot_product_attention or nn.MultiheadAttention in real code rather than a manual version.
- Pass is_causal=True for decoder models instead of building a mask by hand.
- Plot the n × n weight matrix as a heatmap while learning to build intuition.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch nn.MultiheadAttention does self-attention when you pass the same tensor as query key and value. Set batch_first=True for (batch length dim) inputs.
- Hugging Face Transformers implements self-attention inside every BERT GPT Llama and ViT model.

### 8.2 Frameworks

PyTorch F.scaled_dot_product_attention and JAX jax.nn.dot_product_attention are the low level functions. Keras offers layers.MultiHeadAttention.

### 8.3 Tools

BertViz shows self-attention weights from Hugging Face models as interactive line and matrix views.

### 8.4 When to use each

Use self-attention whenever a model needs to understand relationships between all positions within a single sequence.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Directly relates any two positions in a sequence regardless of distance.
- Processes all positions in parallel unlike the sequential processing of recurrent networks covered in earlier modules.

### 9.2 Drawbacks

- Computational cost grows quadratically with sequence length.
- Lacks an inherent sense of position order requiring additional techniques covered in the next module to address this.

### 9.3 Trade-offs

Self-attention trades quadratic computational cost for the ability to directly relate any two positions and process sequences in parallel a trade-off that has proven hugely valuable for modern language models.

### 9.4 Common mistakes

- Not accounting for the quadratic cost growth when working with very long sequences.
- Forgetting that self-attention alone lacks positional information a gap addressed by techniques covered in the next module.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses self-attention as the core building block for modern sequence and language models.

### 10.2 Optimization techniques

For long inputs use FlashAttention through F.scaled_dot_product_attention. Models such as Mistral 7B use sliding window attention so each token attends only to a fixed number of recent tokens.

### 10.3 Performance recommendations

Combine self-attention with positional information covered in the next module since self-attention alone does not inherently understand sequence order.

---

## 11. Real Company Usage

### 11.1 Google

Self-attention (also called intra-attention) appeared in 2016 and 2017 papers on reading comprehension and sentence embeddings. Google's 2017 Transformer was the first model built entirely on self-attention without any recurrence.

### 11.2 OpenAI

OpenAI's GPT models are decoder-only transformers. Every layer uses causal self-attention.

### 11.3 Meta

Meta's Llama models use causal self-attention in every layer. Meta's DINO and DINOv2 vision models use the bidirectional self-attention of the Vision Transformer.

### 11.4 Recommendation systems

SASRec (2018) applies causal self-attention to a user's sequence of past items to predict the next item. This is a standard pattern in public recommendation research.

### 11.5 Amazon

Amazon's Chronos time series models run self-attention over the past values of a series inside a T5 encoder.

### 11.6 Microsoft

Microsoft's Swin Transformer (2021) computes self-attention inside small windows of an image and shifts the windows between layers to keep cost manageable.

### 11.7 Production architecture

Self-attention is the core unit of production transformers. Encoders use the bidirectional form and decoders use the causal form.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Implement self-attention for a short sentence and visualize which words attend most strongly to each other.

### 12.2 Step-by-step implementation

1. Represent a short sentence as a sequence of word embeddings (embeddings are covered in the next module).
2. Implement self-attention over this sequence.
3. Visualize the resulting attention weight matrix as a heatmap.
4. Repeat with a causal mask and compare the two heatmaps.

### 12.3 Production-ready approach

A production-ready approach uses a framework's optimized self-attention implementation combined with positional information covered in the next module.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is building the causal mask the wrong way round (torch.triu instead of torch.tril) so that tokens see only the future. Another is forgetting that self-attention alone has no sense of order so positional information from the next module must be added.

### 13.2 Debugging techniques

If a self-attention-based model seems insensitive to word order verify that positional information is being correctly incorporated.

### 13.3 Monitoring

Monitor computational cost and memory usage carefully as sequence length grows given self-attention's quadratic scaling.

### 13.4 Logging

Log sequence length alongside computation time when working with self-attention-based models to track this quadratic relationship.

### 13.5 Security

Self-attention itself adds no special risk. In LLMs the KV cache of a user's prompt must stay isolated per user.

### 13.6 Cost optimization

Managing maximum sequence length carefully is important for controlling the quadratic computational cost of self-attention.

---

## 14. Summary

### 14.1 Key takeaways

- Self-attention relates every position in a sequence to every other position in that same sequence.
- Query key and value all come from the same input unlike encoder-decoder attention.
- It is the core mechanism behind transformer architectures covered in the next module.

### 14.2 Important points to remember

- Self-attention's cost grows quadratically with sequence length.
- It lacks inherent positional information requiring additional techniques.
- The next lesson covers cross attention relating positions across two different sequences.

### 14.3 Quick revision

Self-attention relates every position in a sequence to every other position with query key and value all coming from the same input forming the core of transformer architectures. The next lesson covers cross attention that extends this idea to relate positions across two different sequences instead of within just one.

