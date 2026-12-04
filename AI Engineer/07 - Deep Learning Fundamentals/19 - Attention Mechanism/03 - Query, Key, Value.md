# Query, Key, Value

*AI Engineer › Deep Learning Fundamentals › Attention Mechanism* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/query-key-value

The previous lesson covered encoder-decoder attention where the decoder looks back at the encoder outputs while it writes each word. This lesson gives that idea a general vocabulary. Query key and value are the three names used to describe this attention and every other attention mechanism in the rest of this module.

![A query compared against keys with the resulting weights applied to values](../images/query-key-value/1785843785687-84832615.png)

*This is exactly what query key and value are: the three pieces attention uses to decide what to focus on and what to retrieve.*

---

## 1. Introduction

### 1.1 What is it?

Query key and value are three roles that describe how any attention mechanism searches for and combines relevant information. Each role is a vector. The query is a vector that says what the current position is looking for. Each key is a vector that describes one item that can be looked at. Each value is a vector that holds the information that item hands over if it is chosen.

A Python dictionary is a good starting point. In `d["apple"]` the string "apple" is the query. Python compares it with every key and returns the value of the one exact match. Attention does a soft version of this lookup. It compares the query with every key and gets a similarity score for each one. It turns those scores into weights that add up to 1 and returns a weighted average of all the values. A key that matches well gets a large weight and a key that matches poorly gets a small one. Nothing is thrown away completely.

### 1.2 Why does it exist?

Bahdanau attention compared a decoder state with encoder states. Later work kept seeing the same pattern in different places. Key-value memory networks from Facebook AI Research in 2016 split each memory slot into a key used for matching and a value used for answering. The 2017 Transformer paper Attention Is All You Need then named the three parts query key and value and used them for every attention layer. The framework exists because one pattern explains encoder-decoder attention from the previous lesson and self-attention later in this module.

### 1.3 Why should you learn it?

Query key value is the standard vocabulary used throughout modern deep learning to describe attention. Research papers library code and framework docs all use it. Without it you cannot read a transformer implementation or follow the transformers covered in the next module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Searching a library catalog involves typing a query describing what you want comparing it against keys the labels on each book's card and then retrieving the value the actual book content for the best matches. This exact search pattern is what query key value describes for attention.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team studying several different attention mechanisms finds each one described with different inconsistent terminology. Query key value provides a single consistent vocabulary that applies across all of them.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a shared vocabulary every new attention variant would look like a brand new idea. With it you only ask three questions. Where does the query come from. Where do the keys and values come from. How is the query compared with a key. Every variant in this module and the next is an answer to those three questions.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Query | A representation of what the current step is searching for |
| Key | A representation labeling each available piece of information |
| Value | The actual content associated with each key retrieved based on relevance |

### 3.2 Fundamental principles

A query represents what you are searching for. A key is a label describing each available item and a value is the actual content of each item. For one query q and n key value pairs (ki vi) the output is: output = Σi softmax(score(q ki)) × vi. The score function compares a query with a key. Softmax turns the n scores into weights that are positive and add up to 1. The output is the weighted average of the values.

| Key | Value | Score with q = [2 0] | Weight after softmax | Contribution |
|---|---|---|---|---|
| [1 0] | 10 | 2 | 0.665 | 6.65 |
| [0 1] | 20 | 0 | 0.090 | 1.80 |
| [0.5 0.5] | 30 | 1 | 0.245 | 7.35 |
| Total |  |  | 1.000 | 15.80 |

In this small example the score is the dot product of query and key. The first key points the same way as the query so it gets most of the weight. The output 15.8 sits close to the first value 10 but still carries some of 20 and 30. Section 6.1 runs exactly these numbers in code.

![A query representing what you are searching for a key being a label describing each available item a value being the actual content of each item and this search pattern describing every attention mechanism](../images/query-key-value/1785771276634-592361117.png)

*This three-part vocabulary query key and value is exactly what unifies every attention variant covered throughout this module.*

### 3.3 Important components

- The query is derived from whatever is currently seeking information. In encoder-decoder attention from the previous lesson it is the decoder state.
- Keys are derived from whatever is being searched over. In encoder-decoder attention they come from the encoder outputs.
- Values are the content that is retrieved. They usually come from the same source as the keys so there is exactly one value for every key.
- The query and the keys must have the same length dk so that they can be compared. The values can have a different length dv and the output has that length.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Create a query representing what the current step needs to find.
> - Create a key for every available piece of information to search over.
> - Compare the query against every key to measure relevance.
> - Use these relevance scores to weight and combine the corresponding values into a final result.

### 4.2 Internal processing

Internally the query key and value are produced by three separate learned weight matrices. For input vectors X the model computes Q = X WQ and K = X WK and V = X WV. The same token therefore gets three different vectors. Its query describes what it wants to find. Its key describes what it offers to others who search. Its value is what it actually passes on when someone attends to it. Training adjusts WQ WK and WV so that useful matches get high scores.

### 4.3 Data flow

A query flows into a comparison step against every key producing relevance scores that then flow into a weighted combination of the corresponding values.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Comparing the query against every key produces weights that are used over the values and combining these weighted values produces the final result.

![Comparing the query against every key using these comparisons as weights over the values and combining weighted values into the final result](../images/query-key-value/1785771278103-659394431.png)

*This comparison-weight-combine sequence is exactly the general pattern that every specific attention mechanism covered throughout this module follows.*

### 5.2 Component interaction

- Query key value describes the general pattern behind encoder-decoder attention covered in the previous lesson.
- Dot product attention covered in the next lesson provides the specific most common way to compare a query against a key.
- Self-attention and multi-head attention covered later in this module both use this same query key value vocabulary.

### 5.3 Scalability considerations

With n queries and m keys attention computes n × m scores. Compute and memory for the score matrix grow with n × m. In self-attention n and m both equal the sequence length so doubling the context roughly quadruples this cost. This is why long context models use tricks such as memory efficient attention kernels and why LLM servers spend so much memory storing keys and values.

### 5.4 Where it fits in production

Query key value is the standard framework underlying attention in production language and vision models. During LLM text generation the keys and values of earlier tokens do not change so servers keep them in a KV cache and compute only the new token's query key and value at each step.

---

## 6. Examples

### 6.1 Beginner example

Here is the worked table from section 3.2 as code. Three keys with three scalar values and one query. The scores are dot products and softmax turns them into weights.

```python
import numpy as np

keys = np.array([[1.0, 0.0],
                 [0.0, 1.0],
                 [0.5, 0.5]])
values = np.array([[10.0],
                   [20.0],
                   [30.0]])
query = np.array([2.0, 0.0])

scores = keys @ query
weights = np.exp(scores) / np.exp(scores).sum()
output = weights @ values

print("scores :", scores)
print("weights:", weights.round(3))
print("output :", output.round(3))

# scores : [2. 0. 1.]
# weights: [0.665 0.09  0.245]
# output : [15.795]
```

The first key matches the query best so the output is pulled towards its value of 10. Change the query to [0 2] and the weight moves to the second key and the output moves towards 20.

### 6.2 Intermediate example

The same three projections serve every variant. Only the source of each role changes. In self-attention covered later in this module queries keys and values all come from the same sentence. In cross-attention the queries come from one sequence and the keys and values come from another. The code below also shows that dk and dv can differ.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
d_model, d_k, d_v = 8, 4, 6
W_q = nn.Linear(d_model, d_k, bias=False)
W_k = nn.Linear(d_model, d_k, bias=False)
W_v = nn.Linear(d_model, d_v, bias=False)

sentence = torch.rand(1, 5, d_model)
q, k, v = W_q(sentence), W_k(sentence), W_v(sentence)
print("self-attention :", q.shape, k.shape, v.shape)

decoder_tokens = torch.rand(1, 3, d_model)
encoder_tokens = torch.rand(1, 7, d_model)
q, k, v = W_q(decoder_tokens), W_k(encoder_tokens), W_v(encoder_tokens)
weights = torch.softmax(q @ k.transpose(1, 2), dim=-1)
print("cross-attention:", q.shape, k.shape, v.shape)
print("weights        :", weights.shape)
print("output         :", (weights @ v).shape)

# self-attention : torch.Size([1, 5, 4]) torch.Size([1, 5, 4]) torch.Size([1, 5, 6])
# cross-attention: torch.Size([1, 3, 4]) torch.Size([1, 7, 4]) torch.Size([1, 7, 6])
# weights        : torch.Size([1, 3, 7])
# output         : torch.Size([1, 3, 6])
```

Three decoder queries against seven encoder keys give a 3 × 7 weight matrix. Each row is one query's weights. Each output row has the value size 6 and not the key size 4.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Every transformer language model is built around query key value attention. A concrete production detail is the KV cache. When a chat model generates its 500th token the keys and values of the first 499 tokens are already known. The server stores them and computes only one new query key and value per layer. This makes generation much faster but the cache grows with every token and every user. Serving systems such as vLLM manage this cache in pages to fit more users on one GPU.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example illustrating query key value with PyTorch. The last of five tokens acts as the query and searches over all five tokens.

```python
import torch
import torch.nn as nn
import torch.nn.functional as F

torch.manual_seed(0)
dim = 8
query_layer = nn.Linear(dim, dim)
key_layer = nn.Linear(dim, dim)
value_layer = nn.Linear(dim, dim)

data = torch.rand(1, 5, dim)
query = query_layer(data[:, -1:, :])
keys = key_layer(data)
values = value_layer(data)

scores = torch.matmul(query, keys.transpose(1, 2))
weights = F.softmax(scores, dim=-1)
result = torch.matmul(weights, values)

print("Query shape:", query.shape)
print("Keys shape:", keys.shape)
print("Weights shape:", weights.shape)
print("Weights sum:", round(weights.sum().item(), 4))
print("Result shape:", result.shape)

# Query shape: torch.Size([1, 1, 8])
# Keys shape: torch.Size([1, 5, 8])
# Weights shape: torch.Size([1, 1, 5])
# Weights sum: 1.0
# Result shape: torch.Size([1, 1, 8])
```

### 7.2 Code explanation

- query_layer key_layer and value_layer each learn their own transformation producing the query keys and values separately.
- data[:, -1:, :] keeps the last token with its sequence axis so the query has shape (1 1 8).
- keys.transpose(1, 2) turns the keys into shape (1 8 5) so the matrix product gives one score per key.
- softmax over the last axis gives five weights that add up to 1.
- The final result combines values weighted by how well each key matched the query exactly following this lesson's general pattern. The scores are not yet scaled. The scaled version is covered two lessons from now.

### 7.3 Best coding practices

- Name tensors q k and v and keep the shape (batch length dim) in mind at every step.
- Assert that query and key have the same last dimension before computing scores.
- Apply softmax over the key axis (the last axis) and never over the query axis.
- Use bias=False in the projections if you want to match most modern LLM code which leaves the bias out.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch and TensorFlow both providing building blocks for implementing query key value attention.
- Hugging Face Transformers using query key value terminology consistently throughout its documentation and code.

### 8.2 Frameworks

PyTorch exposes the pattern directly. torch.nn.MultiheadAttention takes query key and value as three separate arguments and torch.nn.functional.scaled_dot_product_attention(query, key, value) computes the whole lookup in one fast kernel.

### 8.3 Tools

BertViz is an open source tool that draws the attention weights between tokens for models from Hugging Face. It is a good way to see which keys each query attends to.

### 8.4 When to use each

Write attention by hand while learning so that every step is visible. Use the built in PyTorch functions in real projects because they are faster and better tested.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides a single consistent vocabulary for describing every attention variant.
- Clarifies the underlying search-and-retrieve pattern common to all attention mechanisms.

### 9.2 Drawbacks

- The abstract terminology can initially be confusing without concrete examples.
- Different attention variants define query key and value sources differently requiring careful attention to context.

### 9.3 Trade-offs

Separate query key and value projections add three d × d weight matrices per attention layer. That is extra parameters and extra memory during generation because keys and values must be cached. Newer designs trade a little flexibility for speed. Multi-query and grouped-query attention let several query heads share one set of keys and values which shrinks the KV cache.

### 9.4 Common mistakes

- Confusing which specific tensors serve as query key and value in a particular attention variant.
- Not recognizing that query key and value can come from the same or different sources depending on the specific mechanism.

---

## 10. Best Practices

### 10.1 Industry standards

Papers and libraries use the same symbols. Q K and V for the matrices. dk for the query and key size. dv for the value size. Use the same names in your own code so others can follow it.

### 10.2 Optimization techniques

Compute Q K and V with one fused linear layer of size 3d and split the result. GPT-2 does this with a single c_attn layer. One large matrix multiply is faster on a GPU than three small ones.

### 10.3 Performance recommendations

During text generation cache the keys and values of past tokens instead of recomputing them for every new token.

---

## 11. Real Company Usage

### 11.1 Google

The Transformer paper Attention Is All You Need (2017) was written by researchers at Google Brain and Google Research. It defined attention in terms of queries keys and values and this is the notation used across the field today.

### 11.2 OpenAI

OpenAI released the GPT-2 code and weights publicly. Its attention layer uses one projection called c_attn that produces the query key and value for every token in one step.

### 11.3 Meta

Meta's Llama 2 70B and all Llama 3 models use grouped-query attention. Several query heads share one key and value head which reduces the memory needed for the KV cache.

### 11.4 Recommendation systems

Sequential recommenders such as SASRec (2018) and BERT4Rec (2019) treat a user's history of watched or bought items as a sequence. Each item gets a query key and value so the model can decide which past items matter for the next suggestion.

### 11.5 Amazon

Amazon Science released the Chronos time series models in 2024. They are based on the T5 transformer and use the same query key value attention over past values of a series.

### 11.6 Microsoft

Microsoft's DeBERTa model (2020) changed how the score between a query and a key is computed. It uses separate vectors for content and position and adds their scores.

### 11.7 Production architecture

Production systems rarely change the query key value idea itself. They change how scores are computed and how keys and values are stored. KV caching and grouped-query attention are the two changes you will meet most often.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Implement a simple query key value attention mechanism from scratch and trace through each step explicitly.

### 12.2 Step-by-step implementation

1. Create sample data and separate learned transformations for query key and value.
2. Calculate relevance scores between a query and a set of keys.
3. Convert these scores into weights and apply them to the corresponding values.
4. Trace through the shapes and meaning of each intermediate result to confirm understanding.

### 12.3 Production-ready approach

A production-ready approach uses established libraries implementing query key value attention correctly and efficiently rather than a custom implementation.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is transposing the wrong axes of the key tensor. keys.transpose(0, 1) swaps batch and length and the code may still run when the batch size is 1 but gives wrong results on bigger batches. Another mistake is applying softmax over the wrong axis so that weights add up to 1 across queries instead of across keys.

### 13.2 Debugging techniques

If an attention implementation behaves unexpectedly verify that query key and value are each computed from the correct source and transformation.

### 13.3 Monitoring

Check that each row of the weight matrix adds up to 1. Also watch the entropy of the weights. If every query spreads its weight evenly over all keys the model has not learned to focus yet.

### 13.4 Logging

Log query key and value dimensions when documenting a new attention-based architecture.

### 13.5 Security

Attention is plain maths and adds no special risk of its own. In shared LLM servers the KV cache holds data from a user's prompt so caches must never be shared across users unless the prefixes are truly identical.

### 13.6 Cost optimization

Understanding the query key value pattern helps identify where computational cost actually comes from in an attention mechanism guiding optimization efforts.

---

## 14. Summary

### 14.1 Key takeaways

- Query key value describes the general search-and-retrieve pattern behind every attention mechanism.
- A query represents what is being searched for keys label available information and values are the retrieved content.
- This vocabulary applies consistently across encoder-decoder attention self-attention and more.

### 14.2 Important points to remember

- Different attention variants define query key and value sources differently.
- This is the standard vocabulary used throughout modern deep learning.
- The next lesson covers dot product attention the specific most common way to compare query and key.

### 14.3 Quick revision

Query key value describes the general search-and-retrieve pattern underlying every attention mechanism with a query compared against keys to weight and combine values. The next lesson covers dot product attention the specific most common technique for actually comparing a query against a key.

