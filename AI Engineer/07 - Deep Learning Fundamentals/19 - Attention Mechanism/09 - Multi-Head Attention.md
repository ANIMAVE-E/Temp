# Multi-Head Attention

*AI Engineer › Deep Learning Fundamentals › Attention Mechanism* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/multi-head-attention

The previous lesson covered cross attention connecting two different sequences through attention. Multi-head attention closes out this module by running several attention calculations in parallel letting a model capture multiple kinds of relationships at once.

![Several attention heads run in parallel each capturing a different relationship](../images/multi-head-attention/1785843794803-782571703.png)

*This is exactly what multi-head attention does: it runs several attention computations in parallel each free to focus on something different.*

---

## 1. Introduction

### 1.1 What is it?

Multi-head attention runs several independent attention calculations called heads in parallel then combines their results. Each head has its own query key and value projections and works in a smaller space. The formula from the 2017 Transformer paper is headi = Attention(QWiQ KWiK VWiV) and MultiHead(Q K V) = Concat(head1 ... headh) WO.

The head size is usually dmodel / h. The original Transformer used dmodel = 512 with h = 8 heads so each head worked with 64 numbers. The 8 outputs of size 64 are joined back into 512 numbers and the output matrix WO mixes them.

### 1.2 Why does it exist?

One softmax gives one set of weights for each query. If a word needs to look at its verb and also at the noun it refers to a single head must average those two needs into one pattern. Several heads let the layer attend to different positions for different reasons at the same time. Each head also has its own small subspace so it can measure a different kind of similarity.

### 1.3 Why should you learn it?

Multi-head attention is the exact mechanism used inside every modern transformer covered in the next module making it essential precise knowledge for understanding these architectures.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A panel of several experts each focusing on a different aspect of a problem grammar tone and factual accuracy together produces a richer review than any single expert working alone. Multi-head attention applies this same idea with each head focusing on a different kind of relationship.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team notices their single self-attention calculation covered in an earlier lesson captures some relationships well but misses others like both grammatical structure and long-range topic connections. Multi-head attention solves this by letting different heads specialize in different relationship types.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without multi-head attention a model would be limited to capturing only one kind of relationship pattern per attention layer missing the richness that real language and data actually contain.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Multi-head attention | Running several independent attention calculations in parallel |
| Head | One independent attention calculation within a multi-head setup |
| Concatenation | Combining the outputs of all heads together into one representation |

### 3.2 Fundamental principles

A single attention calculation gives each query one weighting over the keys. Real language has many relationships at once such as grammar links and references and topic so one weighting can blur them together. With h heads each query gets h separate weightings and the output matrix combines them.

Studies of trained models support this but with care. Clark and others (2019) found BERT heads that track specific grammar relations and coreference. Michel and others (2019) showed that many heads can be removed after training with little loss in accuracy. So heads do specialise but not every head ends up doing something unique.

![A single attention calculation learning only one kind of relationship language and data often having many kinds of relationships at once and one head alone possibly missing some of them](../images/multi-head-attention/1785771790400-452972506.png)

*This exact limitation of a single attention calculation is precisely what multi-head attention was designed to overcome.*

### 3.3 Important components

- Multiple heads each an independent scaled dot product attention calculation.
- Separate learned projections for each head. In practice these are one big dmodel × dmodel matrix per role whose output is reshaped into h pieces.
- An output projection WO that mixes all heads' outputs back into one vector of size dmodel.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Project the input with WQ WK and WV each of size dmodel × dmodel.
> - Reshape each result from (batch length dmodel) to (batch heads length head size).
> - Run scaled dot product attention independently for each head.
> - Concatenate the heads back into (batch length dmodel).
> - Apply the output projection WO to produce the final output.

### 4.2 Internal processing

Internally the heads are not separate layers. One matrix multiplication produces all heads' queries at once and a reshape gives each head its slice. The heads then run as one batched operation on the GPU. Because the slices are learned separately each head can still specialise.

### 4.3 Data flow

The input flows into several parallel attention calculations one per head with their outputs flowing back together into a single combined representation through concatenation and a final transformation.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Multi-head attention runs several attention calculations in parallel each its own head with each head learning to focus on a different kind of relationship then combines all the heads' results together.

![Running several attention calculations in parallel each its own head each head learning to focus on a different kind of relationship and combining all the heads' results together](../images/multi-head-attention/1785771791800-329220085.png)

*This parallel specialized processing followed by combination is the entire mechanism behind multi-head attention's effectiveness.*

### 5.2 Component interaction

- Multi-head attention applies to both self-attention and cross attention both covered in the previous two lessons.
- Each head internally uses scaled dot product attention covered in an earlier lesson as its core calculation.
- This closes out the attention mechanisms covered in this module before moving to the full transformer architecture in the next module.

### 5.3 Scalability considerations

Because the total size is split across heads the parameter count stays 4 × dmodel2 (plus biases) for any number of heads. Compute for the projections also stays the same. What grows with more heads is the number of n × n score matrices so memory for attention weights grows with h × n2.

### 5.4 Where it fits in production

Multi-head attention or a close variant is used in production transformers. Many recent LLMs use grouped-query attention (GQA) where several query heads share one key and value head. Llama 2 70B and Llama 3 use it to shrink the KV cache. DeepSeek-V2 and V3 use multi-head latent attention which compresses keys and values into a smaller vector.

---

## 6. Examples

### 6.1 Beginner example

First see that the number of heads changes the head size but not the number of parameters. Also see what happens when the heads do not divide the model width.

```python
import torch.nn as nn

d_model = 16
for heads in [1, 2, 4, 8]:
    layer = nn.MultiheadAttention(d_model, heads, batch_first=True)
    params = sum(p.numel() for p in layer.parameters())
    print(f"heads={heads}  head size={d_model // heads:2d}  parameters={params}")

try:
    nn.MultiheadAttention(d_model, 3)
except AssertionError as error:
    print("heads=3 ->", error)

# heads=1  head size=16  parameters=1088
# heads=2  head size= 8  parameters=1088
# heads=4  head size= 4  parameters=1088
# heads=8  head size= 2  parameters=1088
# heads=3 -> embed_dim must be divisible by num_heads
```

1088 = 4 × 16 × 16 weights plus 4 × 16 biases. Splitting into more heads only changes how the same numbers are grouped. 16 cannot be split into 3 equal heads so PyTorch refuses.

### 6.2 Intermediate example

Now build multi-head attention by hand with view and transpose and check that it gives exactly the same output as nn.MultiheadAttention using the same weights.

```python
import torch
import torch.nn as nn
import torch.nn.functional as F

torch.manual_seed(0)
batch, length, d_model, heads = 1, 5, 16, 4
head_dim = d_model // heads
x = torch.rand(batch, length, d_model)

mha = nn.MultiheadAttention(d_model, heads, batch_first=True)
W_q, W_k, W_v = mha.in_proj_weight.chunk(3)
b_q, b_k, b_v = mha.in_proj_bias.chunk(3)

def split(t):
    return t.view(batch, length, heads, head_dim).transpose(1, 2)

q = split(x @ W_q.T + b_q)
k = split(x @ W_k.T + b_k)
v = split(x @ W_v.T + b_v)
print("per head q:", q.shape)

heads_out = F.scaled_dot_product_attention(q, k, v)
joined = heads_out.transpose(1, 2).reshape(batch, length, d_model)
manual = mha.out_proj(joined)

built_in, _ = mha(x, x, x)
print("joined heads:", joined.shape)
print("manual matches nn.MultiheadAttention:", torch.allclose(manual, built_in, atol=1e-6))

# per head q: torch.Size([1, 4, 5, 4])
# joined heads: torch.Size([1, 5, 16])
# manual matches nn.MultiheadAttention: True
```

The shape (1 4 5 4) means batch 1 with 4 heads and 5 tokens and a head size of 4. scaled_dot_product_attention treats the head axis like an extra batch axis so all heads run together. transpose and reshape then join the heads and out_proj is WO.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> BERT base uses 12 layers with 12 heads each and a model width of 768 so each head has size 64. GPT-2 small has the same 12 × 12 layout. Larger models keep the head size around 64 to 128 and add more heads. Llama 3 8B has 32 query heads but only 8 key value heads because it uses grouped-query attention.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example using multi-head attention with PyTorch.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
dim = 16
num_heads = 4
multihead_attn = nn.MultiheadAttention(embed_dim=dim, num_heads=num_heads, batch_first=True)

sequence = torch.rand(1, 5, dim)
output, attn_weights = multihead_attn(sequence, sequence, sequence)
_, per_head = multihead_attn(sequence, sequence, sequence, average_attn_weights=False)

print("Output shape:", output.shape)
print("Attention weights shape:", attn_weights.shape)
print("Per head weights shape:", per_head.shape)

# Output shape: torch.Size([1, 5, 16])
# Attention weights shape: torch.Size([1, 5, 5])
# Per head weights shape: torch.Size([1, 4, 5, 5])
```

### 7.2 Code explanation

- nn.MultiheadAttention with num_heads=4 splits the 16 wide projections into four heads of size 4.
- Passing the same sequence three times makes this self-attention with multiple heads.
- By default the returned weights are averaged over heads so their shape is (1 5 5). average_attn_weights=False returns one 5 × 5 matrix per head.

### 7.3 Best coding practices

- Use nn.MultiheadAttention or F.scaled_dot_product_attention on reshaped tensors rather than looping over heads in Python.
- Choose a number of heads that evenly divides the model width and keep the head size at 64 or more for large models.
- Set batch_first=True so inputs have shape (batch length dim).

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch nn.MultiheadAttention and F.scaled_dot_product_attention which also accepts different numbers of query and key value heads through enable_gqa in recent versions.
- Keras layers.MultiHeadAttention and Hugging Face Transformers which implements MHA GQA and MQA inside its model classes.

### 8.2 Frameworks

Libraries such as FlashAttention and xFormers provide fused multi-head attention kernels that process all heads in one GPU call.

### 8.3 Tools

BertViz has a head view that shows each head's pattern side by side so you can see which heads look at the previous token and which look at a separator token.

### 8.4 When to use each

Use multi-head attention as the standard choice whenever implementing attention in a modern architecture rather than a single attention head.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Captures multiple kinds of relationships simultaneously richer than a single attention head.
- Splits computation efficiently across heads without a significant overall cost increase.

### 9.2 Drawbacks

- Adds some implementation complexity compared to a single attention calculation.
- The optimal number of heads for a given task is not always obvious and may require experimentation.

### 9.3 Trade-offs

More heads give more separate patterns but each head gets a smaller size and a very small head size limits what each head can express. Most models settle on head sizes of 64 or 128. GQA trades a little quality for a much smaller KV cache.

### 9.4 Common mistakes

- Choosing a number of heads that does not evenly divide the total representation dimension.
- Not visualizing individual head attention patterns when trying to understand what a model has learned.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses multi-head attention as the default attention mechanism in virtually all modern transformer-based architectures.

### 10.2 Optimization techniques

Start with well known settings such as head size 64 and dmodel / 64 heads then tune. For serving large models consider GQA to cut KV cache memory.

### 10.3 Performance recommendations

Rely on a framework's optimized multi-head attention implementation rather than manually splitting and recombining heads.

---

## 11. Real Company Usage

### 11.1 Google

Google's 2017 Transformer paper introduced multi-head attention with 8 heads. Google's 2019 paper by Noam Shazeer introduced multi-query attention where all heads share one key and value head.

### 11.2 OpenAI

OpenAI's GPT-2 small uses 12 heads in each of its 12 layers. Its public code splits and merges heads with reshape operations just like 6.2.

### 11.3 Meta

Meta's Llama 2 70B and all Llama 3 models use grouped-query attention which sits between multi-head and multi-query attention.

### 11.4 DeepSeek

DeepSeek-V2 (2024) introduced multi-head latent attention. It stores a compressed latent vector instead of full keys and values per head which cuts the KV cache sharply.

### 11.5 Mistral AI

Mistral 7B (2023) uses 32 query heads and 8 key value heads (grouped-query attention) together with sliding window attention.

### 11.6 Microsoft

Microsoft's Phi-3 mini language model uses standard multi-head attention with 32 heads.

### 11.7 Production architecture

Production LLMs keep the multi-head idea for queries and differ mainly in how many key value heads they keep. MHA keeps one per query head and GQA shares them in groups and MQA keeps just one.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a small transformer-style block with multi-head attention and visualize what different heads learn to focus on.

### 12.2 Step-by-step implementation

1. Build a small model using multi-head attention with several heads.
2. Train it on a sequence task like predicting the next character of a short text.
3. Extract per head attention weights with average_attn_weights=False and plot each head as a heatmap.
4. Remove one head at a time and measure the change in validation loss to see which heads matter.

### 12.3 Production-ready approach

A production-ready approach uses a framework's optimized multi-head attention implementation as the standard building block for any transformer-based architecture.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is joining the heads with reshape before transposing them back. heads_out.reshape(batch, length, d_model) on a (batch heads length head size) tensor runs without any error but mixes numbers from different heads and tokens. Calling view on a transposed tensor fails instead and needs contiguous() or reshape. Always check a manual version against nn.MultiheadAttention as in 6.2.

### 13.2 Debugging techniques

If a multi-head attention layer raises a dimension error verify that the total embedding dimension divides evenly by the chosen number of heads. If outputs look wrong print the shape after every reshape.

### 13.3 Monitoring

Monitor attention patterns across different heads during model development to confirm they are learning genuinely different useful relationships.

### 13.4 Logging

Log the number of heads and total embedding dimension when documenting a multi-head attention architecture.

### 13.5 Security

Multi-head attention itself adds no special risk.

### 13.6 Cost optimization

Multi-head attention efficiently splits computation across heads keeping overall cost comparable to a single attention calculation of the same total size.

---

## 14. Summary

### 14.1 Key takeaways

- Multi-head attention runs several independent attention calculations in parallel.
- Each head can learn to specialize in a different kind of relationship.
- It is the standard attention mechanism used inside every modern transformer.

### 14.2 Important points to remember

- Choose a number of heads that evenly divides the total embedding dimension.
- Visualizing individual head patterns can reveal what different heads have learned.
- This closes out the attention mechanisms covered in this module.

### 14.3 Quick revision

Multi-head attention runs several independent attention calculations in parallel letting different heads specialize in different kinds of relationships within the data. This closes out attention mechanisms from the original motivation through query key value several comparison methods self-attention cross attention and finally multi-head attention. The next module covers transformers the complete architecture built entirely around these attention mechanisms.

