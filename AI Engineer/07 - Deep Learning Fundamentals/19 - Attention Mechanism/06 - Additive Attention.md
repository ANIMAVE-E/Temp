# Additive Attention

*AI Engineer › Deep Learning Fundamentals › Attention Mechanism* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/additive-attention

The previous lesson covered scaled dot product attention the standard scaled version of dot product attention. Additive attention offers an older alternative way to compare query and key using a small learned neural network instead of a simple multiplication.

![A query and key compared for similarity through a small feedforward network](../images/additive-attention/1785843790255-53378813.png)

*This is exactly what additive attention does: it uses a small learned network instead of a simple dot product to measure similarity.*

---

## 1. Introduction

### 1.1 What is it?

Additive attention compares a query and a key with a small learned neural network. The score is score(q k) = vT tanh(Wq q + Wk k). Wq and Wk are learned matrices that map the query and the key into the same hidden size. Their results are added (which gives the method its name). tanh squashes the sum and a learned vector v turns it into one number.

After that everything is the same as before. Softmax turns the scores into weights and the weights average the values. Only the scoring step is different from dot product attention.

### 1.2 Why does it exist?

Additive attention came first. Bahdanau Cho and Bengio introduced it in 2014 for neural machine translation. Their decoder state and encoder states could have different sizes so a small network that projects both into a shared space was a natural choice. Dot product scoring became popular a year later with Luong attention and then the Transformer.

### 1.3 Why should you learn it?

Additive attention is historically important having been used in some of the earliest successful attention mechanisms and understanding it clarifies the design choices behind more modern approaches.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Judging how well two job candidates' answers match a question using a trained interviewer's nuanced judgment rather than a simple checklist comparison can capture more complex learned patterns of relevance. Additive attention applies this same idea using a learned network rather than a simple calculation.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Early researchers building attention mechanisms needed a way to measure relevance between query and key and additive attention provided one of the first practical learnable solutions to this problem.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without studying additive attention it would be harder to appreciate why the field eventually moved toward the simpler more efficient scaled dot product attention covered in the previous lesson.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Additive attention | Comparing query and key using a small learned neural network |
| Alignment model | Another name for the small network used to score query-key relevance |
| Learned comparison | A relevance measure produced by a trainable network rather than a fixed formula |

### 3.2 Fundamental principles

Additive attention projects the query and the key into a shared hidden space. It adds the two projections and applies tanh. A learned vector v then reads one relevance score out of the result. Because the projections are learned the query and the key can have different sizes.

| Property | Additive attention | Scaled dot product attention |
|---|---|---|
| Score | vT tanh(W_qq + W_kk) | q · k / √d_k |
| Extra parameters | W_q W_k and v | None in the score |
| Query and key sizes | Can differ | Must match |
| Main operation | Broadcast add and tanh on an n × m × h tensor | One matrix multiplication |
| Speed on GPUs | Slower | Faster |

The 2017 Transformer paper noted that the two methods have similar theoretical cost. It also noted that without scaling additive attention beats dot product attention for larger dk. Scaling closed that gap and dot product attention won on speed because it maps to highly tuned matrix multiplication code.

![Combining query and key by adding them passing this combination through a small neural network and the network output becoming the relevance score](../images/additive-attention/1785771537720-958859545.png)

*This use of a trainable network rather than a fixed formula is exactly what distinguishes additive attention from the dot product methods covered in previous lessons.*

### 3.3 Important components

- The query and key from the earlier query key value lesson.
- Two learned projections Wq and Wk that map them to the same hidden size h.
- A tanh activation and a learned vector v that turn the hidden vector into one relevance score.
- The resulting score used exactly like a dot product score to weight the corresponding value.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take a query vector and a key vector.
> - Project each with its own learned matrix and add the two results.
> - Apply tanh to the sum.
> - Take the dot product with the learned vector v to get one score.
> - Repeat for every key then apply softmax and use the weights to average the values.

### 4.2 Internal processing

The key projections Wk k can be computed once for all keys and reused. The work that cannot be shared is the add and tanh for every query key pair. For n queries m keys and hidden size h this builds an n × m × h tensor. Dot product attention only builds an n × m matrix.

### 4.3 Data flow

Query and key vectors flow into the small neural network producing a single relevance score that then flows into softmax covered in an earlier module alongside scores from other keys.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Dot product attention uses a fast simple multiplication and sum while additive attention uses a small learned neural network instead. These are two different ways to measure query-key relevance.

![Dot product attention using a fast simple multiplication and sum additive attention using a small learned neural network instead and these being two different ways to measure query-key relevance](../images/additive-attention/1785771539313-698118979.png)

*This contrast between a fixed calculation and a learned network is the central distinction between additive and dot product attention.*

### 5.2 Component interaction

- Additive attention offers an alternative to scaled dot product attention covered in the previous lesson for the same query-key comparison step.
- It was historically used in some of the earliest encoder-decoder attention systems covered in an earlier lesson.
- Self-attention covered in the next lesson typically uses scaled dot product attention rather than the additive approach for efficiency.

### 5.3 Scalability considerations

Additive attention is slower in practice because the n × m × h hidden tensor must be created and stored. With 1000 queries 1000 keys and h = 256 that is 256 million numbers per layer compared with 1 million for a dot product score matrix.

### 5.4 Where it fits in production

Additive attention is rarely used in new large models. You still meet it in older sequence to sequence code. Keras also ships it as layers.AdditiveAttention.

---

## 6. Examples

### 6.1 Beginner example

Here is one query scored against three keys with small fixed weights so you can follow each number. For the first key Wqq = [0.5 1] and Wkk = [0.5 0]. Their sum is [1 1]. tanh(1) = 0.762 and v = [1 1] adds the two parts to give 1.523.

```python
import numpy as np

W_q = np.array([[1.0, 0.0], [0.0, 1.0]])
W_k = np.array([[1.0, 0.0], [0.0, -1.0]])
v = np.array([1.0, 1.0])

query = np.array([0.5, 1.0])
keys = np.array([[0.5, 0.0],
                 [0.0, 1.0],
                 [1.0, 1.0]])

for key in keys:
    hidden = np.tanh(W_q @ query + W_k @ key)
    score = v @ hidden
    print(f"key {key}  hidden {hidden.round(3)}  score {score:.3f}")

# key [0.5 0. ]  hidden [0.762 0.762]  score 1.523
# key [0. 1.]  hidden [0.462 0.   ]  score 0.462
# key [1. 1.]  hidden [0.905 0.   ]  score 0.905
```

The key [1 1] would get the highest plain dot product with the query (1.5). Here the learned weights decide instead and the first key wins. In a real model Wq Wk and v are learned from data.

### 6.2 Intermediate example

This example scores 6 queries against 10 keys of a different size and counts how much memory each approach needs.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
n_queries, n_keys, d_q, d_k, d_attn = 6, 10, 16, 32, 24
W_q = nn.Linear(d_q, d_attn, bias=False)
W_k = nn.Linear(d_k, d_attn, bias=False)
v = nn.Linear(d_attn, 1, bias=False)

queries = torch.rand(n_queries, d_q)
keys = torch.rand(n_keys, d_k)

hidden = torch.tanh(W_q(queries).unsqueeze(1) + W_k(keys).unsqueeze(0))
scores = v(hidden).squeeze(-1)
print("query size", d_q, "key size", d_k)
print("hidden tensor:", tuple(hidden.shape), "=", hidden.numel(), "numbers")
print("score matrix :", tuple(scores.shape), "=", scores.numel(), "numbers")

# query size 16 key size 32
# hidden tensor: (6, 10, 24) = 1440 numbers
# score matrix : (6, 10) = 60 numbers
```

Queries of size 16 and keys of size 32 work without any change because both are projected to 24. The price is the hidden tensor which is 24 times bigger than the score matrix. This is the main reason additive attention is slower at scale.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Additive attention powered the 2014 Bahdanau translation model and Google's 2016 neural machine translation system (GNMT) which used a small feedforward network as its attention function. The official PyTorch tutorial on sequence to sequence translation still builds a BahdanauAttention module.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example implementing additive attention with PyTorch from scores to the final context vector.

```python
import torch
import torch.nn as nn
import torch.nn.functional as F

torch.manual_seed(0)
dim = 8
query_proj = nn.Linear(dim, dim, bias=False)
key_proj = nn.Linear(dim, dim, bias=False)
score_layer = nn.Linear(dim, 1, bias=False)

query = torch.rand(1, dim)
keys = torch.rand(5, dim)
values = torch.rand(5, dim)

combined = torch.tanh(query_proj(query) + key_proj(keys))
scores = score_layer(combined).squeeze(-1)
weights = F.softmax(scores, dim=0)
context = weights @ values

print("Additive attention scores:", scores.detach().round(decimals=4))
print("Attention weights:", weights.detach().round(decimals=4))
print("Context shape:", context.shape)

# Additive attention scores: tensor([0.3538, 0.2898, 0.3637, 0.3529, 0.4052])
# Attention weights: tensor([0.2000, 0.1876, 0.2020, 0.1998, 0.2106])
# Context shape: torch.Size([8])
```

### 7.2 Code explanation

- query_proj and key_proj transform the query and keys separately. Broadcasting adds the single query projection to all five key projections.
- tanh followed by score_layer (the vector v) turns each combined vector into one score.
- softmax over the five scores gives weights that add up to 1 and weights @ values gives the context vector.
- The weights are close to 0.2 each because the layers are untrained. Training would make them sharper.

### 7.3 Best coding practices

- Prefer scaled dot product attention for most modern applications given its speed.
- Precompute key_proj(keys) once when the same keys are used for many queries such as every decoder step in translation.
- If query and key sizes differ a learned projection before a dot product (the general score qTWk from Luong attention) is a cheaper option than additive attention.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Keras provides layers.AdditiveAttention and layers.Attention (dot product) side by side.
- PyTorch has no built in additive attention but it takes only two linear layers and tanh as shown in 7.1.

### 8.2 Frameworks

Most modern frameworks optimise scaled dot product attention with fused kernels. Additive attention is built from standard layers without such kernels.

### 8.3 Tools

torch.utils.benchmark can time the two versions on your own hardware and torch.cuda.max_memory_allocated shows the extra memory used by the hidden tensor.

### 8.4 When to use each

Use scaled dot product attention for nearly all new work. Use additive attention to reproduce older papers or in small models where its learned score helps and speed does not matter.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Can naturally handle query and key vectors of different dimensions.
- Provides a flexible learned way to measure relevance rather than a fixed formula.

### 9.2 Drawbacks

- Slower to compute than dot product attention since it requires running a small network for every comparison.
- Adds extra learnable parameters compared to the parameter-free dot product calculation.

### 9.3 Trade-offs

Additive attention trades computational efficiency for a more flexible learned comparison method a trade-off that generally favors scaled dot product attention covered in an earlier lesson in modern practice.

### 9.4 Common mistakes

- Choosing additive attention by default when scaled dot product attention would work just as well with better efficiency.
- Not recognizing additive attention's historical role in early attention research.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice defaults to scaled dot product attention. Additive attention mainly appears in older sequence to sequence systems and teaching material.

### 10.2 Optimization techniques

If you do use additive attention compute the key projections once and reuse them. Keep the hidden size h small since memory grows with n × m × h.

### 10.3 Performance recommendations

Prefer scaled dot product attention for large-scale training given its significant efficiency advantage at scale.

---

## 11. Real Company Usage

### 11.1 Google

Google's GNMT system (2016) used a one hidden layer feedforward network as its attention function. Google's 2017 Transformer paper then switched to scaled dot product attention.

### 11.2 OpenAI

OpenAI's GPT models are built on the Transformer and score queries against keys with scaled dot products rather than an additive network. The public GPT-2 code shows this directly.

### 11.3 Meta

Facebook AI Research's 2017 convolutional sequence to sequence model (ConvS2S) used dot product attention. It shows how quickly the field moved from additive scores to dot products.

### 11.4 Keras

Keras includes layers.AdditiveAttention which follows the Bahdanau style score so you can try it without writing the layer yourself.

### 11.5 PyTorch tutorials

The official PyTorch translation tutorial builds a BahdanauAttention class with exactly the Wq Wk and v layers shown in this lesson.

### 11.6 University of Montreal

Additive attention comes from the 2014 paper Neural Machine Translation by Jointly Learning to Align and Translate by Bahdanau Cho and Bengio from the University of Montreal.

### 11.7 Production architecture

Additive attention is rarely used in new production models. It survives in older translation systems and as a teaching tool.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Implement both additive and scaled dot product attention and compare their speed and output on the same task.

### 12.2 Step-by-step implementation

1. Build a small additive attention mechanism using a learned network.
2. Build an equivalent scaled dot product attention mechanism covered in an earlier lesson.
3. Compare their computation time on the same query and key data.
4. Discuss why scaled dot product attention became the dominant approach.

### 12.3 Production-ready approach

A production-ready approach defaults to scaled dot product attention considering additive attention only for niche cases with genuinely mismatched query and key dimensions.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is forgetting that the query must be broadcast across the keys. With a batch the query projection needs an extra axis (unsqueeze(1)) or the add fails or pairs the wrong query with the wrong key.

### 13.2 Debugging techniques

If an attention-based model trains unexpectedly slowly check whether additive attention is being used where scaled dot product attention would be more efficient.

### 13.3 Monitoring

Monitor training throughput to catch performance bottlenecks caused by using additive attention at scale.

### 13.4 Logging

Log which attention comparison method additive or dot product was used when documenting a new architecture.

### 13.5 Security

Attention is plain maths and adds no special risk of its own.

### 13.6 Cost optimization

Choosing scaled dot product attention over additive attention when both would work equally well directly reduces computational cost.

---

## 14. Summary

### 14.1 Key takeaways

- Additive attention compares query and key using a small learned neural network.
- It can naturally handle mismatched query and key dimensions.
- It is slower than dot product attention that is why it is less commonly used today.

### 14.2 Important points to remember

- Scaled dot product attention covered in an earlier lesson is generally preferred for modern applications.
- Additive attention played an important historical role in early attention research.
- The next lesson covers self-attention attention applied within a single sequence itself.

### 14.3 Quick revision

Additive attention compares query and key using a small learned neural network offering flexibility at the cost of speed compared to scaled dot product attention. The next lesson covers self-attention that applies attention within a single sequence relating each position to every other position in the same input.

