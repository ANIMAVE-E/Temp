# Attention Mechanism

*AI Engineer › Fine-Tuning › Foundation Models & LLM Basics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/attention-mechanism

This module continues covering foundation models and LLM basics. You met attention in detail in the Deep Learning Fundamentals part of the course. This lesson brings it back with a fine tuning lens: what attention computes inside an LLM and why it decides memory use and context limits when you fine tune one.

![A model weighing the importance of different input parts focusing more on what actually matters](../images/attention-mechanism/1785846790732-524363144.png)

*This is exactly what the attention mechanism does: it lets a model decide which parts of the input matter most for each specific output.*

---

## 1. Introduction

### 1.1 What is it?

The attention mechanism is the operation that lets every token in a sequence build its new representation as a weighted mix of the other tokens. The weights come from how well one token's query matches every other token's key. In a transformer this is written as softmax(Q K transpose divided by the square root of d_k) multiplied by V.

### 1.2 Why does it exist?

Older sequence models such as RNNs squeezed a whole sentence into one fixed size hidden state. Long inputs lost detail in that bottleneck. Attention lets each position look straight at every other position and pull in exactly the information it needs.

### 1.3 Why should you learn it?

Every modern LLM you will fine tune is a stack of attention layers. Knowing how attention works explains why sequence length drives GPU memory and why LoRA adapters are usually placed on the query key and value projection matrices.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Reading a long email you naturally pay more attention to the sentence containing a deadline than to the pleasantries at the top. The attention mechanism gives a model this same ability to focus on what matters most.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A model answering a question buried deep in a long document needs to focus on the relevant sentence not treat every sentence equally attention mechanism solves this by weighing relevance directly.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Encoder models and decoder models covered in earlier lessons both rely fundamentally on attention this lesson explains the actual mechanism making both of them work.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Query (Q) | A vector each token produces that says what it is looking for |
| Key (K) | A vector each token produces that says what it offers to others |
| Value (V) | The content a token passes on when another token attends to it |
| Attention score | The dot product of a query with a key divided by the square root of the key size |
| Attention weight | A score after softmax. Weights for one query are positive and sum to 1 |
| Causal mask | A mask that hides future tokens so a decoder cannot look ahead |
| Weighted combination | The output of attention: the value vectors mixed using the attention weights |

### 3.2 Fundamental principles

An older approach treats every position equally or compresses all of them into one summary. Attention instead computes a separate set of weights for every query position so relevant tokens get large weights and irrelevant tokens get weights close to zero. The division by the square root of d_k keeps the dot products from growing too large so softmax does not saturate and gradients stay healthy.

![An older approach treating every position equally compared with attention weighing relevant positions more heavily](../images/attention-mechanism/1785846792228-3842785.png)

*This comparison is exactly why attention was such an important breakthrough: it lets a model focus its limited capacity on what genuinely matters.*

### 3.3 Important components

- Query key and value projections: three learned weight matrices W_q W_k and W_v that turn each token embedding into Q K and V.
- Scaled scores and softmax: Q K transpose divided by the square root of d_k then softmax across each row to get attention weights.
- Masking: a causal mask in decoders and a padding mask for padded batches.
- Output projection: after multi head attention the heads are joined and passed through one more linear layer W_o.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Project each token embedding into a query a key and a value vector.
> - Score every query against every key with a dot product and divide by the square root of d_k.
> - Apply the causal or padding mask by setting hidden positions to minus infinity.
> - Run softmax on each row so the weights for one query sum to 1.
> - Multiply the weights by the value vectors to get the new representation of each token.

### 4.2 Internal processing

For a sequence of n tokens the score matrix has n by n entries. Row i holds how much token i attends to every token. Multi head attention runs this whole process several times in parallel with smaller vectors per head so different heads can track different relationships such as grammar in one head and coreference in another.

![Each output position looking back at all input positions assigning relevance weights combining them weighted by relevance](../images/attention-mechanism/1785846793759-45153803.png)

*This flow is exactly the standard attention pattern letting every output be informed by exactly the input it needs most.*

### 4.3 Data flow

Because every token connects directly to every other token the distance between two words does not matter. A word at position 5 and a word at position 3000 are one step apart inside an attention layer. An RNN would have to carry that information through thousands of steps and usually lose it.

![Long sequences where distant words still matter handled by attention unlike a fixed size summary that would lose that information](../images/attention-mechanism/1785846795292-228892350.png)

*This is exactly why attention was such a breakthrough for long sequences: it avoids the information bottleneck that older approaches suffered from.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An input sequence goes through the Q K and V projections then the scaled score matrix then softmax and finally the weighted sum of values. The result passes through an output projection and a feed forward block. This attention plus feed forward pair is repeated in every layer of the transformer.

![An input sequence through an attention layer computing weights producing a weighted combination used throughout a transformer](../images/attention-mechanism/1785846796937-809698939.png)

*This end-to-end view is exactly how the attention mechanism fits within the broader foundation models landscape covered throughout this module.*

### 5.2 Component interaction

- The previous lessons on encoder models and decoder models in this module both rely on attention. Encoders use full bidirectional attention and decoders use causal attention.
- The detailed maths of scaled dot product attention self attention and multi head attention was covered in the Deep Learning Fundamentals part of this course.
- The next lesson starts the Dataset Fundamentals module with dataset collection. Attention explains why the length of each training example matters so much for fine tuning cost.
- Flash Attention gets its own lesson later in the fine tuning course when we look at training efficiency.

### 5.3 Scalability considerations

Standard attention needs memory and compute that grow with the square of sequence length. Doubling the context from 4096 to 8192 tokens makes the score matrix four times larger. During generation decoders store past keys and values in a KV cache so each new token only computes one new row of scores. That cache grows linearly with context length and is often the main GPU memory cost at serving time.

### 5.4 Where it fits in production

When you fine tune an LLM the attention layers are where most of the action happens. LoRA and QLoRA commonly attach adapters to the q_proj k_proj v_proj and o_proj matrices. Your maximum training sequence length directly sets the activation memory those layers need.

---

## 6. Examples

### 6.1 Beginner example

In the sentence "Riya told Anu that she had passed" the token "she" produces a query that matches the keys of both "Riya" and "Anu". The attention weights split between them and later layers use more context to settle which one it is.

### 6.2 Intermediate example

With a causal mask the token "friday" in "the deadline is friday" can attend to every earlier token. In the code below it puts 0.34 of its weight on "deadline" and 0.56 on itself while "the" and "is" get only 0.05 each.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support chatbot fine tuned on long ticket histories must find the one line where the customer gave an order number. Attention lets the answer tokens pull that line in directly. The team caps training examples at a fixed token length because attention memory grows with the square of that length.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is scaled dot product attention written from scratch with NumPy. It uses the token vectors directly as Q K and V to keep the numbers readable. A real model first multiplies them by learned matrices W_q W_k and W_v.

```python
import numpy as np

def softmax(x):
    x = x - x.max(axis=-1, keepdims=True)
    e = np.exp(x)
    return e / e.sum(axis=-1, keepdims=True)

def scaled_dot_product_attention(Q, K, V, causal=False):
    d_k = Q.shape[-1]
    scores = Q @ K.T / np.sqrt(d_k)
    if causal:
        mask = np.triu(np.ones(scores.shape, dtype=bool), k=1)
        scores = np.where(mask, -np.inf, scores)
    weights = softmax(scores)
    return weights @ V, weights

tokens = ["the", "deadline", "is", "friday"]
X = np.array([
    [1.0, 0.0, 0.0, 0.0],
    [0.0, 2.0, 0.0, 1.0],
    [1.0, 0.0, 1.0, 0.0],
    [0.0, 1.0, 0.0, 2.0],
])

np.set_printoptions(precision=2, suppress=True)

out, weights = scaled_dot_product_attention(X, X, X)
print("Full attention weights:")
print(weights)
print("Row sums:", weights.sum(axis=-1))
print("friday attends most to:", tokens[int(weights[3].argmax())], "then", tokens[int(weights[3].argsort()[-2])])

out_c, weights_c = scaled_dot_product_attention(X, X, X, causal=True)
print("Causal attention weights:")
print(weights_c)
print("Output shape:", out_c.shape)

```

Running the file prints this output:

```text
Full attention weights:
[[0.31 0.19 0.31 0.19]
 [0.05 0.56 0.05 0.34]
 [0.26 0.16 0.43 0.16]
 [0.05 0.34 0.05 0.56]]
Row sums: [1. 1. 1. 1.]
friday attends most to: friday then deadline
Causal attention weights:
[[1.   0.   0.   0.  ]
 [0.08 0.92 0.   0.  ]
 [0.31 0.19 0.51 0.  ]
 [0.05 0.34 0.05 0.56]]
Output shape: (4, 4)
```

### 7.2 Code explanation

- softmax subtracts the row maximum before exponentiating. This is the standard trick that avoids overflow and does not change the result.
- scaled_dot_product_attention computes Q K transpose divided by the square root of d_k then masks then applies softmax then multiplies by V.
- The causal mask uses np.triu to hide every position to the right of the diagonal. That is why the first row of the causal weights is 1 0 0 0: the first token can only see itself.
- In the full weights the rows for deadline and friday put most of their weight on each other because their vectors point in similar directions. Every row sums to 1.
- In PyTorch the same operation is torch.nn.functional.scaled_dot_product_attention(q, k, v, is_causal=True) which picks a fused fast kernel when one is available.

### 7.3 Best coding practices

- Use torch.nn.functional.scaled_dot_product_attention or the attention built into Hugging Face models rather than a hand written loop in real training code.
- Always apply the padding mask when batching sequences of different lengths or the model will attend to pad tokens.
- Subtract the row maximum before softmax or use a library softmax so large scores do not overflow.
- Check the max sequence length of your fine tuning data before training because attention memory grows with its square.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch: torch.nn.functional.scaled_dot_product_attention with fused Flash and memory efficient kernels.
- Hugging Face Transformers: every model exposes an attn_implementation option such as "eager" "sdpa" or "flash_attention_2".
- FlashAttention: the flash-attn package by Tri Dao that computes exact attention in tiles to cut memory traffic.
- xFormers and vLLM: memory efficient attention kernels and paged KV cache management for serving.

### 8.2 Frameworks

PyTorch and JAX both ship attention as a first class operation. Hugging Face Transformers builds every LLM on top of them and lets you switch the attention backend when you load a model without changing the model code.

### 8.3 Tools

BertViz shows attention weights head by head for a given input. Passing output_attentions=True to a Transformers model with the eager backend returns the raw weight matrices so you can inspect them yourself.

### 8.4 When to use each

Use the default sdpa backend for most fine tuning runs. Switch to flash_attention_2 on supported NVIDIA GPUs when sequences are long and memory is tight. Use the eager backend only when you need the attention weights back for inspection because it is the slowest.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Attention lets a model focus its capacity on what actually matters for each output.
- It handles long-range dependencies far better than older fixed-summary approaches.

### 9.2 Drawbacks

- Attention's computational cost grows quickly with sequence length.
- Very long sequences can become expensive without specialized optimizations.

### 9.3 Trade-offs

Attention trades compute and memory that grow with the square of sequence length for the ability to connect any two tokens in one step. Long context models reduce this cost with fused kernels grouped query attention and sliding window attention.

### 9.4 Common mistakes

- Forgetting the padding mask so the model attends to pad tokens in a batch.
- Not accounting for the quadratic cost when raising the max sequence length for fine tuning.
- Treating attention weights as a full explanation of model behaviour. They show where information flowed in one layer but not why the model gave its final answer.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice is to use fused attention kernels such as FlashAttention or PyTorch SDPA and to group or share key and value heads in large models to shrink the KV cache.

### 10.2 Optimization techniques

For long sequences use fused attention kernels. They compute exact attention while reducing memory from quadratic to linear in sequence length. Packing several short examples into one sequence also cuts the padding that would otherwise waste attention compute.

### 10.3 Performance recommendations

Measure peak GPU memory at your real maximum sequence length before a long fine tuning run. A run that works at 1024 tokens can run out of memory at 4096.

---

## 11. Real Company Usage

### 11.1 Google

Google researchers introduced the transformer in the 2017 paper Attention Is All You Need. It replaced recurrence entirely with attention and is the base of today's LLMs.

### 11.2 OpenAI

OpenAI's GPT models are decoder only transformers that use causal self attention so each token can only attend to the tokens before it.

### 11.3 Meta

Meta's Llama 2 70B and later Llama models use grouped query attention where several query heads share one key and value head. This makes the KV cache much smaller at serving time.

### 11.4 Mistral AI

Mistral 7B uses sliding window attention where each layer attends to a fixed window of recent tokens. This keeps attention cost manageable for long inputs.

### 11.5 Amazon

Amazon Bedrock serves many attention based foundation models from different providers through one API.

### 11.6 Microsoft

Microsoft Copilot products are built on OpenAI's GPT models which are attention based decoder transformers.

### 11.7 Production architecture

A typical production system uses a pretrained transformer with a fused attention kernel at training time and a paged KV cache at serving time to keep memory predictable.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build scaled dot product attention from scratch in NumPy then compare it with PyTorch's built in version.

### 12.2 Step-by-step implementation

1. Implement softmax and scaled dot product attention as in the code above.
2. Add a causal mask and check that every value above the diagonal of the weight matrix is zero.
3. Create random Q K and V tensors and compare your output with torch.nn.functional.scaled_dot_product_attention using torch.allclose.
4. Time both versions for sequence lengths 256 512 and 1024 and see how the cost grows.

### 12.3 Production-ready approach

In production load your model with a fused attention backend and set a maximum sequence length based on the real length distribution of your data.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a CUDA out of memory error that appears only on a few batches because those batches contain unusually long examples.

### 13.2 Debugging techniques

When memory spikes print the sequence length of the failing batch. Then sort or bucket examples by length and cap or truncate the longest ones.

### 13.3 Monitoring

Track input sequence length distributions in production to anticipate attention cost before it becomes a problem.

### 13.4 Logging

Log the token length of inputs that are truncated or rejected so you know how often the length limit is hit.

### 13.5 Security

Cap maximum input sequence length to prevent a deliberately long input from causing excessive resource usage.

### 13.6 Cost optimization

Use optimized attention implementations and sequence length limits to keep compute cost predictable.

---

## 14. Summary

### 14.1 Key takeaways

- Attention computes softmax(Q K transpose divided by the square root of d_k) times V for every token.
- It connects any two tokens in one step so long range dependencies are easy to capture.
- Its memory and compute grow with the square of sequence length which drives fine tuning cost.

### 14.2 Important points to remember

- Encoders use bidirectional attention and decoders use causal attention.
- Use fused attention kernels and sensible length caps for long sequences.
- The next lesson starts the Dataset Fundamentals module with dataset collection.

### 14.3 Quick revision

The attention mechanism lets each token build its representation as a weighted mix of all other tokens using queries keys and values. It handles long range dependencies far better than older approaches but its cost grows with the square of sequence length. The next lesson starts the Dataset Fundamentals module with dataset collection.

