# Positional Embeddings

*AI Engineer › Deep Learning Fundamentals › Embeddings* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/positional-embeddings

The previous lesson covered sentence embeddings representing meaning as one vector. This lesson covers positional embeddings that add information about word order into a model's input representation.

![A position in the sequence mapped to a learned vector added to the token's own embedding](../images/positional-embeddings/1785844011469-656582266.png)

*This is exactly what positional embeddings do: they add learned information about position directly into a token's embedding.*

---

## 1. Introduction

### 1.1 What is it?

A positional embedding is a vector that tells a model where a token sits in a sequence. In the classic design it is added to the token's word embedding so the vector for dog at position 0 differs from dog at position 2. Modern large language models often inject position inside attention instead. This lesson covers both styles.

### 1.2 Why does it exist?

Self-attention which you met in the Attention and Transformers modules compares every token with every other token in parallel. It has no notion of first or last. If you shuffle the input tokens the outputs are shuffled in exactly the same way and nothing else changes. Positional information is the only thing that lets a transformer tell dog bites man from man bites dog.

### 1.3 Why should you learn it?

The Transformers module introduced the sinusoidal positional encoding from the original paper. This lesson goes further: learned absolute embeddings used in BERT and GPT-2 relative schemes like T5 bias and ALiBi and rotary embeddings (RoPE) used by most open LLMs today. The choice of positional method decides how long a context a model can handle which is why context window extensions in model releases are mostly about positions.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Numbering pages in a book lets a reader know their order even if the pages were somehow shuffled and handed out all at once. Positional embeddings give a model this same sense of order for words processed together.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a language model finds it processes dog bites man and man bites dog identically without word order information causing serious understanding errors. Positional embeddings fix this by explicitly encoding each word's position.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without positional embeddings a transformer would treat a sentence as an unordered collection of words losing crucial meaning that depends on word order.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Positional embedding | A vector or bias that encodes a token's position in a sequence |
| Absolute position | The index of a token counted from the start (0 1 2 ...) |
| Relative position | The distance between two tokens such as 3 tokens apart |
| Learned absolute embedding | A trainable table with one vector per position up to a maximum length (BERT GPT-2) |
| Sinusoidal encoding | Fixed sine and cosine values at many frequencies computed by formula (original Transformer) |
| RoPE | Rotary Position Embedding: rotates query and key vectors by an angle that grows with position |
| ALiBi | Attention with Linear Biases: subtracts a penalty proportional to distance from attention scores |

### 3.2 Fundamental principles

Word embeddings alone cannot tell dog bites man and man bites dog apart since the same words appear either way and self-attention treats its input as a set. Adding positional information makes the same word at different positions look different to the model.

![Word embeddings alone making dog bites man and man bites dog look similar and adding positional information letting the model tell word order apart](../images/positional-embeddings/1785774490924-381373141.png)

*This exact problem losing word order is what positional embeddings were designed to solve.*

### 3.3 Important components

- Word embeddings covered earlier in this module providing meaning information.
- Positional embeddings providing order information for each token.
- A combination step that merges both into one final input representation.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Convert each token id into its word embedding.
> - For absolute methods look up or compute a vector for each position and add it to the word embedding.
> - For RoPE skip the addition and instead rotate the query and key vectors inside every attention layer by angles that depend on position.
> - For relative bias methods (T5 ALiBi) add a distance based bias to the attention scores.
> - Run the transformer layers as usual.

### 4.2 Internal processing

For absolute methods the positional vector is added element wise to the word embedding giving one combined vector per token. The model learns to separate meaning and position inside the same space. With RoPE the attention score between a query at position m and a key at position n depends only on the offset m minus n. This gives a natural sense of relative distance and is why RoPE is the default in models like Llama Mistral and Qwen.

![A word embedding for each token and a positional embedding for each position combining into one combined input to the model](../images/positional-embeddings/1785774492338-253681762.png)

*This simple addition is exactly how transformer models covered in an earlier module gain their sense of word order.*

| Method | Where position enters | Used in |
|---|---|---|
| Sinusoidal | Added to input embeddings | Original Transformer |
| Learned absolute | Added to input embeddings | BERT GPT-2 |
| Relative bias | Added to attention scores | T5 |
| ALiBi | Distance penalty on attention scores | BLOOM MPT |
| RoPE | Rotates queries and keys in attention | Llama Mistral Qwen Gemma |

### 4.3 Data flow

Word embeddings and positional embeddings flow in together at the very start of a model combining into one input sequence that carries both meaning and order.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

At the model input token ids go through the token embedding table. Absolute position vectors are added at this point (left path in older models). In RoPE models nothing is added here. Instead each attention layer rotates its queries and keys before the dot product (right path). Everything after attention is the same in both designs.

### 5.2 Component interaction

- Positional embeddings work alongside the word embeddings covered earlier in this module.
- They are an essential part of the transformer encoder and decoder covered in an earlier module.
- Sentence embeddings covered in the previous lesson are often built from token representations that already include positional information.

### 5.3 Scalability considerations

A learned table costs max_len × d parameters (512 × 768 for BERT base) and cannot handle positions beyond max_len at all. Attention cost still grows with the square of sequence length whatever the positional method. Extending a RoPE model to longer contexts is done with tricks such as position interpolation NTK aware scaling and YaRN which rescale the rotation angles and then fine tune briefly on long documents.

### 5.4 Where it fits in production

Every production transformer includes a positional method and its limit is part of the model's published context window. When you pick an LLM or embedding model the maximum context length you see in its model card comes from how its positions were trained.

---

## 6. Examples

### 6.1 Beginner example

This example shows the problem directly. A self-attention layer with no positions gives the same outputs for dog bites man and man bites dog only in a different order. Adding learned position vectors breaks this symmetry.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
dim = 8
word_embedding = nn.Embedding(10, dim)
attention = nn.MultiheadAttention(dim, num_heads=2, batch_first=True)
position_embedding = nn.Embedding(16, dim)

dog_bites_man = torch.tensor([[1, 2, 3]])
man_bites_dog = torch.tensor([[3, 2, 1]])

def encode(ids, use_positions):
    x = word_embedding(ids)
    if use_positions:
        x = x + position_embedding(torch.arange(ids.size(1)))
    out, _ = attention(x, x, x)
    return out

with torch.no_grad():
    for use_positions in [False, True]:
        a = encode(dog_bites_man, use_positions)
        b = encode(man_bites_dog, use_positions)
        same_set = torch.allclose(a[0].flip(0), b[0], atol=1e-6)
        print(f"positions={use_positions}: outputs are just reordered copies -> {same_set}")
```

Output:

```text
positions=False: outputs are just reordered copies -> True
positions=True: outputs are just reordered copies -> False
```

Without positions the output for man bites dog is exactly the output for dog bites man flipped. The model cannot know which word came first. With positions the outputs differ.

### 6.2 Intermediate example

This example implements RoPE and shows its key property: the attention score depends only on how far apart the query and key are not on their absolute positions.

```python
import torch

def rope(x, position, base=10000.0):
    d = x.shape[-1]
    freqs = base ** (-torch.arange(0, d, 2, dtype=torch.float64) / d)
    angles = position * freqs
    cos, sin = torch.cos(angles), torch.sin(angles)
    x1, x2 = x[..., 0::2], x[..., 1::2]
    out = torch.empty_like(x)
    out[..., 0::2] = x1 * cos - x2 * sin
    out[..., 1::2] = x1 * sin + x2 * cos
    return out

torch.manual_seed(0)
q = torch.randn(8, dtype=torch.float64)
k = torch.randn(8, dtype=torch.float64)

for m, n in [(3, 1), (10, 8), (500, 498), (5, 1)]:
    score = rope(q, m) @ rope(k, n)
    print(f"query at {m:>3} key at {n:>3} offset {m - n}: score {score.item():.4f}")
print("length unchanged:", torch.isclose(rope(q, 7).norm(), q.norm()).item())
```

Output:

```text
query at   3 key at   1 offset 2: score 0.0337
query at  10 key at   8 offset 2: score 0.0337
query at 500 key at 498 offset 2: score 0.0337
query at   5 key at   1 offset 4: score 1.5167
length unchanged: True
```

Pairs that are 2 apart get the same score whether they sit at positions 3 and 1 or 500 and 498. A different offset gives a different score. Rotation also keeps the vector length unchanged so it does not distort the meaning stored in the vector.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Meta's Llama models use RoPE and Llama 3.1 extended the context window to 128K tokens by rescaling RoPE frequencies and continuing training on long documents. When an Indian startup fine tunes an open model to read long legal judgments the context limit they hit comes straight from these positional settings in the model config.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete PyTorch input layer that supports both learned and sinusoidal absolute positions and refuses sequences longer than it was built for.

```python
import math
import torch
import torch.nn as nn

def sinusoidal_table(max_len, dim):
    position = torch.arange(max_len).unsqueeze(1)
    div = torch.exp(torch.arange(0, dim, 2) * (-math.log(10000.0) / dim))
    table = torch.zeros(max_len, dim)
    table[:, 0::2] = torch.sin(position * div)
    table[:, 1::2] = torch.cos(position * div)
    return table

class InputEmbedding(nn.Module):
    def __init__(self, vocab_size, max_len, dim, kind="learned"):
        super().__init__()
        self.max_len = max_len
        self.kind = kind
        self.token = nn.Embedding(vocab_size, dim)
        if kind == "learned":
            self.position = nn.Embedding(max_len, dim)
        else:
            self.register_buffer("table", sinusoidal_table(max_len, dim))

    def forward(self, ids):
        seq_len = ids.size(1)
        if seq_len > self.max_len:
            raise ValueError(f"sequence length {seq_len} exceeds max_len {self.max_len}")
        positions = torch.arange(seq_len, device=ids.device)
        pos = self.position(positions) if self.kind == "learned" else self.table[positions]
        return self.token(ids) + pos

torch.manual_seed(0)
word_ids = torch.tensor([[5, 42, 100], [7, 8, 9]])

for kind in ["learned", "sinusoidal"]:
    layer = InputEmbedding(vocab_size=10000, max_len=50, dim=128, kind=kind)
    out = layer(word_ids)
    extra = sum(p.numel() for p in layer.parameters()) - 10000 * 128
    print(f"{kind}: output {tuple(out.shape)}, extra trainable params for positions {extra}")

table = sinusoidal_table(50, 128)
print("position 0 first 4 values:", table[0, :4].tolist())
print("position 1 first 4 values:", [round(v, 4) for v in table[1, :4].tolist()])

try:
    InputEmbedding(10000, 50, 128)(torch.zeros(1, 60, dtype=torch.long))
except ValueError as err:
    print("error:", err)
```

Output:

```text
learned: output (2, 3, 128), extra trainable params for positions 6400
sinusoidal: output (2, 3, 128), extra trainable params for positions 0
position 0 first 4 values: [0.0, 1.0, 0.0, 1.0]
position 1 first 4 values: [0.8415, 0.5403, 0.7617, 0.6479]
error: sequence length 60 exceeds max_len 50
```

### 7.2 Code explanation

- sinusoidal_table builds PE(pos 2i) = sin(pos / 10000^(2i/d)) and PE(pos 2i+1) = cos(pos / 10000^(2i/d)).
- register_buffer stores the sinusoidal table with the model (it moves to GPU with it) but it is not trained.
- The learned version adds 50 × 128 = 6,400 trainable parameters while the sinusoidal version adds none.
- Position 0 is all sin(0) = 0 and cos(0) = 1 values and position 1 starts with sin(1) = 0.8415 and cos(1) = 0.5403.
- The length check turns a confusing index error into a clear message.

### 7.3 Best coding practices

- Set max_len to cover the longest sequences the model will see and check lengths before the forward pass.
- Use torch.arange on the same device as the input ids.
- When fine tuning a pretrained model never change its positional method or table size casually; read max_position_embeddings from its config.
- For long context needs pick a model trained or extended for that length rather than just feeding longer text.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch nn.Embedding for learned tables and a few lines of code for sinusoidal or RoPE.
- Hugging Face Transformers which implements each architecture's own positional method and exposes the limit as max_position_embeddings in the config along with RoPE settings for RoPE models.
- Inference engines such as vLLM and llama.cpp which support RoPE scaling options for long context models.

### 8.2 Frameworks

Every major transformer implementation has its positional method built into the attention or embedding code so you rarely write it yourself. You do need to understand it when you extend context length or debug strange behaviour on long inputs.

### 8.3 Tools

Plotting the sinusoidal table as a heat map (positions on one axis and dimensions on the other) shows fast changing stripes in the first dimensions and slow ones in the last. Plotting cosine similarity between learned position vectors of a trained BERT shows that nearby positions get similar vectors.

### 8.4 When to use each

Use learned absolute embeddings for encoders with a fixed maximum length such as BERT style classifiers. Use RoPE for decoder language models since it is the current default and has well known context extension methods. Consider ALiBi or other relative biases when you must run on sequences longer than those seen in training.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gives transformer models the word order information they otherwise lack.
- Simple to implement usually just an addition to existing word embeddings.

### 9.2 Drawbacks

- Learned absolute embeddings cannot handle any position beyond the table size.
- Sinusoidal and RoPE can compute any position but quality still drops beyond the training length unless the model is adapted.
- Absolute methods mix position into the token vector which some argue wastes capacity.

### 9.3 Trade-offs

Learned absolute embeddings are simple and work well within a fixed length but cannot go beyond it. Sinusoidal encodings can be computed for any length but in practice models trained with them do not extrapolate well either as the ALiBi paper showed. RoPE gives relative behaviour and is easy to extend with scaling plus a short fine tune. ALiBi extrapolates best out of the box but is used less in recent large models.

### 9.4 Common mistakes

- Feeding sequences longer than max_position_embeddings to a BERT style model which causes an index error or silent truncation.
- Forgetting that RoBERTa reserves two position slots for padding so its table has 514 rows for 512 usable positions.
- Adding raw integer positions as a feature; the values grow without bound and swamp the word embedding.
- Forgetting to add positions entirely in a custom model which silently makes it order blind.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is to keep the positional method of the pretrained model you start from and choose a model whose trained context length matches your inputs.

### 10.2 Optimization techniques

Extend context with established methods such as position interpolation NTK aware scaling or YaRN and always follow them with some fine tuning on long examples.

### 10.3 Performance recommendations

Test the model on inputs near and beyond its trained length. A needle in a haystack test (hiding one fact at different depths of a long input) quickly shows where long context quality drops.

---

## 11. Real Company Usage

### 11.1 Google

The original Transformer paper from Google in 2017 introduced sinusoidal encodings. BERT used learned absolute embeddings for 512 positions and T5 replaced them with a learned relative position bias added to attention scores.

### 11.2 OpenAI

GPT-2 used learned absolute position embeddings for 1,024 positions as shown in its public model code. OpenAI has not published the positional method of its newer models.

### 11.3 Meta

Meta's Llama family uses RoPE. Llama 3.1 reached a 128K token context by rescaling RoPE frequencies.

### 11.4 BigScience BLOOM

BLOOM an open multilingual model from the BigScience project used ALiBi so it could handle inputs somewhat longer than its training length.

### 11.5 EleutherAI and open models

EleutherAI's GPT-J and GPT-NeoX helped popularise RoPE. Mistral Qwen and Gemma models also use it which makes RoPE the default for open LLMs today.

### 11.6 Microsoft

Microsoft Research published LongRoPE a method that rescales RoPE to extend context windows far beyond the original training length.

### 11.7 Production architecture

In production the positional method is fixed by the model you deploy. What you control is the maximum input length: truncate or chunk long inputs and route very long documents to a model whose context window fits.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small sequence model and compare its performance with and without positional embeddings on a word-order-sensitive task.

### 12.2 Step-by-step implementation

1. Create a toy task where order matters such as predicting whether the first number in a sequence is larger than the last.
2. Build a small transformer encoder without positional information and train it.
3. Add learned absolute embeddings and retrain.
4. Replace them with sinusoidal and then RoPE and compare accuracy.
5. Test each model on sequences longer than those used in training and record which one degrades least.

### 12.3 Production-ready approach

A production-ready approach always includes positional embeddings for any transformer-based architecture verifying they support the model's expected sequence lengths.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is building position ids with torch.arange on the CPU while the model runs on GPU. Another is building position ids from 0 for every chunk when the model expects them to continue (for example during cached generation) which quietly confuses the model.

### 13.2 Debugging techniques

If a model seems insensitive to word order verify that positional embeddings are actually being added to the input correctly.

### 13.3 Monitoring

Monitor input sequence lengths in production to ensure they stay within the range the positional embeddings were designed to support.

### 13.4 Logging

Log the maximum sequence length and positional embedding type used for each deployed model for reproducibility.

### 13.5 Security

Validate input sequence lengths before processing preventing unexpectedly long inputs from causing errors related to positional embedding limits.

### 13.6 Cost optimization

Choosing an appropriate maximum sequence length avoids wasting memory on positional embeddings for lengths the application will never actually use.

---

## 14. Summary

### 14.1 Key takeaways

- Positional embeddings add word order information to a model's input representation.
- They are usually added directly to word embeddings before further processing.
- Every transformer-based model needs some form of positional embedding to understand order.

### 14.2 Important points to remember

- Learned and fixed mathematical positional embeddings each have different generalization trade-offs.
- This concludes the embeddings module covering word embeddings through positional embeddings.
- The next module covers generative models learning to create new data.

This module covered representing words and sentences as vectors from word embeddings through positional embeddings. The next module covers generative models that learn to create new data.

![This module covering representing words and sentences as vectors and the next module covering generative models learning to create new data](../images/positional-embeddings/1785774493702-715724181.png)

*The embeddings covered throughout this module become the input representations that the generative models covered next will learn to work with.*

### 14.3 Quick revision

Positional embeddings add crucial word order information to a model's input letting transformer architectures understand sequence structure they otherwise could not sense. This wraps up the embeddings module. The next module covers generative models exploring how models learn to create entirely new data.

