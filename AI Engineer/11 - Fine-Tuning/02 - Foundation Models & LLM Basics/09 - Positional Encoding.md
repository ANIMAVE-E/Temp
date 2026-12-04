# Positional Encoding

*AI Engineer › Fine-Tuning › Foundation Models & LLM Basics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/positional-encoding

The previous lesson covered the decoder which generates output with masked self-attention and cross attention. Both the encoder and the decoder share one blind spot: attention on its own has no idea which token came first. Positional encoding fixes that.

![A token embedding combined with positional information about where it sits in the sequence](../images/positional-encoding/1785843845109-815324050.png)

*This is exactly what positional encoding does: it gives the model information about token order that attention alone does not provide.*

---

## 1. Introduction

### 1.1 What is it?

Positional encoding adds a vector that describes where each token sits in the sequence to the input representation of that token. Token 0 gets one pattern and token 1 gets another and so on. After this step the vector for a word carries both what the word is and where it is.

### 1.2 Why does it exist?

Self-attention covered in the previous module scores every pair of positions with the same formula. If you swap two input tokens the outputs for those tokens simply swap too. In maths terms attention is permutation equivariant. So "Ram beat Shyam" and "Shyam beat Ram" look the same to it. Positional encoding breaks this symmetry.

### 1.3 Why should you learn it?

Every transformer uses some way to encode position and the choice affects how long an input the model can handle. The original transformer used fixed sine and cosine patterns. BERT and GPT-2 learned one vector per position. Most current open LLMs such as Llama and Qwen and Mistral use rotary position embeddings (RoPE). Knowing these options explains context length limits that you will meet when you deploy models.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Imagine a railway reservation chart where every passenger name is written on a loose slip of paper and the slips are dropped into a box. You know who is travelling but not who sits in which seat. Positional encoding is like printing the seat number on every slip. The names stay the same but now their order can be recovered.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fintech team builds a transformer that reads SMS alerts such as "Rs 500 debited from A/c 1234 credited to A/c 5678". Without position information the model cannot tell which account was debited and which was credited because both account numbers appear in the same bag of tokens. Adding positional encoding lets it learn that the account after "from" is the source and the one after "to" is the destination.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> RNNs got order for free because they read one token at a time. The transformer reads all tokens in parallel which is why it trains so fast. The price is that order must be injected explicitly. Positional encoding is that injection.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Positional encoding | A vector describing the position of a token that is combined with its embedding |
| Sinusoidal encoding | The fixed scheme from the original transformer that uses sine and cosine waves of different frequencies |
| Learned positional embedding | One trainable vector per position stored in a table. Used by BERT and GPT-2 |
| Absolute position | The index of a token counted from the start of the sequence |
| Relative position | The distance between two tokens such as 3 tokens apart |
| RoPE | Rotary position embedding. Rotates query and key vectors by an angle that depends on position so attention scores depend on relative distance |
| Permutation equivariance | Shuffling the inputs of attention only shuffles its outputs. This is why attention alone cannot see order |

### 3.2 Fundamental principles

Self-attention compares every position to every other all at once. It treats the input more like a set than an ordered sequence. Without extra information word order would not matter at all.

![Self-attention comparing every position to every other all at once this treating the input more like a set than an ordered sequence and without help word order not mattering at all](../images/positional-encoding/1785772183384-793313867.png)

*This exact blindness to order is precisely what positional encoding was invented to fix.*

### 3.3 Important components

- A distinct vector for every position so no two positions look the same.
- The token embedding covered in the next lesson that the position vector is added to. Both have the same size d_model so they can be added element by element.
- A choice of scheme: fixed sinusoidal or learned absolute or relative methods such as RoPE that act inside attention.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Look up the token embedding for every input token. Embeddings are covered in the next lesson.
> - Build a position vector for every index 0 to n minus 1 using a fixed formula or a learned table.
> - Add the position vector to the token embedding element by element. In the original transformer the embedding is first multiplied by the square root of d_model so the position signal does not swamp it.
> - Send the result into the first encoder or decoder layer. Every later layer inherits the position information.

### 4.2 Internal processing

The sinusoidal scheme fills even dimensions with sine and odd dimensions with cosine:

```python
PE(pos, 2i)     = sin(pos / 10000^(2i / d_model))
PE(pos, 2i + 1) = cos(pos / 10000^(2i / d_model))
```

Early dimensions change quickly from one position to the next like the seconds hand of a clock. Later dimensions change slowly like the hour hand. Together they give every position a unique pattern. Because sin and cos of a shifted angle are a fixed rotation of the original pair the model can learn to attend by relative distance. RoPE takes this idea further and applies the rotation directly to queries and keys inside every attention layer instead of adding anything to the input.

### 4.3 Data flow

With sinusoidal or learned absolute encodings the position vectors are added once at the bottom of the stack before the first encoder or decoder layer covered in the previous two lessons. With RoPE nothing is added to the input. The rotation is applied to queries and keys in every attention layer.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A distinct vector is generated for each position and added to the input embedding. Each position now carries its own location information.

![Generating a unique pattern of values for each position adding this pattern directly to the input embedding and each position now carrying its own location information](../images/positional-encoding/1785772184720-713116233.png)

*This simple addition of position information is the entire mechanism behind positional encoding.*

### 5.2 Component interaction

- Positional encoding is combined with embeddings covered in the next lesson before entering the encoder or decoder covered in the previous two lessons.
- It compensates for the permutation equivariance of self-attention covered in the previous module.
- In the original transformer the same sinusoidal table is used at the bottom of both the encoder and the decoder stacks.

### 5.3 Scalability considerations

Sinusoidal values can be computed for any position but a model trained on 512 tokens still tends to perform poorly far beyond 512 because it never saw those patterns. Learned tables have a hard limit: BERT has 512 rows and GPT-2 has 1024 so longer inputs are impossible without retraining. RoPE models extend context with tricks such as position interpolation and YaRN which rescale the rotation angles.

### 5.4 Where it fits in production

In production the position scheme is fixed by the pretrained checkpoint. What engineers deal with is its consequence: the maximum context length in the model config. Inputs longer than that must be truncated or chunked.

---

## 6. Examples

### 6.1 Beginner example

Compute the sinusoidal table and look at the values. The dot product between two position vectors depends only on how far apart they are which is the property that lets the model reason about relative distance.

```python
import math
import torch

def positional_encoding(seq_len, dim):
    position = torch.arange(seq_len).unsqueeze(1)
    div_term = torch.exp(torch.arange(0, dim, 2) * (-math.log(10000.0) / dim))
    encoding = torch.zeros(seq_len, dim)
    encoding[:, 0::2] = torch.sin(position * div_term)
    encoding[:, 1::2] = torch.cos(position * div_term)
    return encoding

pe = positional_encoding(seq_len=50, dim=8)
print("Positional encoding shape:", pe.shape)
print("position 0:", [round(v, 3) for v in pe[0].tolist()])
print("position 1:", [round(v, 3) for v in pe[1].tolist()])

sim = pe @ pe.T
print("similarity 10 vs 11:", round(sim[10, 11].item(), 3))
print("similarity 30 vs 31:", round(sim[30, 31].item(), 3))
print("similarity 10 vs 20:", round(sim[10, 20].item(), 3))
```

Output:

```text
Positional encoding shape: torch.Size([50, 8])
position 0: [0.0, 1.0, 0.0, 1.0, 0.0, 1.0, 0.0, 1.0]
position 1: [0.841, 0.54, 0.1, 0.995, 0.01, 1.0, 0.001, 1.0]
similarity 10 vs 11: 3.535
similarity 30 vs 31: 3.535
similarity 10 vs 20: 1.696
```

Positions 10 and 11 are exactly as similar as 30 and 31 because both pairs are one step apart. Positions 10 and 20 are less similar. Dimension 0 moves fast and dimension 6 barely moves which is the clock hands idea.

### 6.2 Intermediate example

Prove that attention is blind to order and that adding positions fixes it. Swap the first two words and check the output for the third word. The same idea is then shown for RoPE: the attention score between a query and a key depends only on their distance.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
attn = nn.MultiheadAttention(embed_dim=8, num_heads=2, batch_first=True)
attn.eval()

words = torch.randn(1, 4, 8)
swapped = words[:, [1, 0, 2, 3]]

with torch.no_grad():
    out, _ = attn(words, words, words)
    out_swapped, _ = attn(swapped, swapped, swapped)

print("No positions. Output at index 2 unchanged after the swap:",
      torch.allclose(out[0, 2], out_swapped[0, 2], atol=1e-6))

pos = nn.Embedding(4, 8)
idx = torch.arange(4)
with torch.no_grad():
    a = words + pos(idx)
    b = swapped + pos(idx)
    out, _ = attn(a, a, a)
    out_swapped, _ = attn(b, b, b)

print("Learned positions. Output at index 2 unchanged after the swap:",
      torch.allclose(out[0, 2], out_swapped[0, 2], atol=1e-6))
```

Output:

```text
No positions. Output at index 2 unchanged after the swap: True
Learned positions. Output at index 2 unchanged after the swap: False
```

```python
import torch

def rope(x, base=10000.0):
    seq_len, dim = x.shape
    freqs = base ** (-torch.arange(0, dim, 2) / dim)
    angles = torch.arange(seq_len).unsqueeze(1) * freqs
    cos, sin = torch.cos(angles), torch.sin(angles)
    x1, x2 = x[:, 0::2], x[:, 1::2]
    out = torch.empty_like(x)
    out[:, 0::2] = x1 * cos - x2 * sin
    out[:, 1::2] = x1 * sin + x2 * cos
    return out

torch.manual_seed(0)
q_vec, k_vec = torch.randn(8), torch.randn(8)
q = rope(q_vec.repeat(40, 1))
k = rope(k_vec.repeat(40, 1))

print("score q at 5 and k at 2:", round((q[5] @ k[2]).item(), 4))
print("score q at 35 and k at 32:", round((q[35] @ k[32]).item(), 4))
print("score q at 5 and k at 4:", round((q[5] @ k[4]).item(), 4))
```

Output:

```text
score q at 5 and k at 2: 1.1783
score q at 35 and k at 32: 1.1783
score q at 5 and k at 4: -0.8072
```

The pair at positions 5 and 2 gets the same score as the pair at 35 and 32 because both are 3 apart. This relative behaviour is why RoPE is the default in modern LLMs.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> BERT-base uses a learned table of 512 positions which is why classic BERT pipelines truncate at 512 tokens. GPT-2 uses a learned table of 1024 positions. Llama models use RoPE and newer versions extend context to over 100000 tokens by rescaling the rotation frequencies.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete sinusoidal positional encoding in PyTorch with a learned alternative and the step that adds positions to token embeddings.

```python
import math
import torch
import torch.nn as nn

def sinusoidal_encoding(seq_len, dim):
    position = torch.arange(seq_len).unsqueeze(1)
    div_term = torch.exp(torch.arange(0, dim, 2) * (-math.log(10000.0) / dim))
    encoding = torch.zeros(seq_len, dim)
    encoding[:, 0::2] = torch.sin(position * div_term)
    encoding[:, 1::2] = torch.cos(position * div_term)
    return encoding

class TokenAndPosition(nn.Module):
    def __init__(self, vocab_size, dim, max_len, learned=False):
        super().__init__()
        self.dim = dim
        self.tokens = nn.Embedding(vocab_size, dim)
        if learned:
            self.positions = nn.Embedding(max_len, dim)
        else:
            self.register_buffer("table", sinusoidal_encoding(max_len, dim))
        self.learned = learned

    def forward(self, ids):
        n = ids.size(1)
        pos = self.positions(torch.arange(n)) if self.learned else self.table[:n]
        return self.tokens(ids) * math.sqrt(self.dim) + pos

ids = torch.tensor([[5, 9, 2, 7, 1, 3]])
fixed = TokenAndPosition(vocab_size=100, dim=8, max_len=64)
learned = TokenAndPosition(vocab_size=100, dim=8, max_len=64, learned=True)
print("Sinusoidal output shape:", fixed(ids).shape)
print("Learned output shape:", learned(ids).shape)
print("Trainable position parameters:", learned.positions.weight.numel())
```

Output:

```text
Sinusoidal output shape: torch.Size([1, 6, 8])
Learned output shape: torch.Size([1, 6, 8])
Trainable position parameters: 512
```

### 7.2 Code explanation

- div_term holds one frequency per pair of dimensions. Multiplying it by the position gives the angle for each sine and cosine.
- register_buffer stores the fixed table with the model so it moves to the GPU with model.to(device) but is not trained.
- The learned version is just an nn.Embedding with max_len rows. It has max_len times dim trainable numbers and cannot handle positions beyond max_len.
- Token embeddings are scaled by the square root of dim before adding positions as in the original transformer.

### 7.3 Best coding practices

- PyTorch nn.Transformer does not add positional encoding for you. You must add it yourself before the first layer.
- When fine-tuning a pretrained model keep its own position scheme and its maximum length.
- Store the sinusoidal table as a buffer instead of recomputing it on every forward call.
- Check the input length against the maximum supported length before calling the model.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing the building blocks such as nn.Embedding for learned positions. The sinusoidal table is a few lines of code as shown above.
- Hugging Face Transformers implementing the position scheme of each pretrained model internally: learned absolute in BERT and GPT-2 and relative bias in T5 and RoPE in Llama and Qwen and Mistral.

### 8.2 Frameworks

Serving engines such as vLLM and llama.cpp implement RoPE scaling options so a model can be run with a longer context than it was first trained on.

### 8.3 Tools

Plotting the sinusoidal table as a heatmap with positions on one axis and dimensions on the other shows the fast and slow waves clearly. matplotlib imshow is enough for this.

### 8.4 When to use each

Use the sinusoidal table when building a small transformer from scratch for learning. Use learned positions when the maximum length is short and fixed. Use RoPE for decoder-only language models that need long context. With a pretrained model always keep its scheme.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Restores the order information that self-attention lacks.
- Adds almost no compute: one addition per token or one rotation per query and key.
- Sinusoidal and RoPE schemes need no trained parameters.

### 9.2 Drawbacks

- Models generalise poorly to positions much longer than those seen in training whatever the scheme.
- Learned absolute tables put a hard cap on input length.
- Adding positions to the input mixes content and position in the same vector which relative schemes like RoPE avoid.

### 9.3 Trade-offs

Absolute schemes are simple but tie the model to its training length. Relative schemes like RoPE cost a little more code inside attention and handle longer and shifted inputs better.

### 9.4 Common mistakes

- Forgetting to add positional encoding when using nn.Transformer or nn.TransformerEncoder which do not add it.
- Indexing a learned position table beyond max_len which raises an index error.
- Recreating the sinusoidal table on the CPU every call while the model runs on the GPU.
- Raising max_position_embeddings in a config without any fine-tuning and expecting good long-context results.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice always uses some position scheme. Encoder models mostly use learned absolute positions and most current open decoder LLMs use RoPE.

### 10.2 Optimization techniques

To extend the context of a RoPE model use a published method such as position interpolation or YaRN followed by a short fine-tune on long documents.

### 10.3 Performance recommendations

Keep the position scheme of the pretrained checkpoint. Custom schemes only make sense when training from scratch and should be compared on a held-out set.

---

## 11. Real Company Usage

### 11.1 Google

The original transformer paper from Google researchers in 2017 introduced sinusoidal positional encoding. Google T5 later used a learned relative position bias added to attention scores.

### 11.2 OpenAI

OpenAI GPT-2 uses learned absolute position embeddings with a table of 1024 positions as shown in its open source code and Hugging Face config.

### 11.3 Meta

Meta Llama models use rotary position embeddings. RoPE was introduced in the RoFormer paper by Su and colleagues in 2021 and Meta adopted it from the first Llama release.

### 11.4 BigScience BLOOM

The open BLOOM model from the BigScience project used ALiBi which skips position vectors entirely and adds a distance based penalty to attention scores.

### 11.5 Amazon

Amazon Bedrock hosts models such as Meta Llama and Mistral whose RoPE based position scheme decides the maximum context length listed for each model.

### 11.6 Microsoft

Microsoft Research co-authored LongRoPE in 2024 which extends the context window of RoPE models such as Phi-3 to very long inputs by rescaling rotation frequencies.

### 11.7 Production architecture

In production the position scheme lives inside the pretrained model. Engineers mainly configure the maximum context length and choose truncation or chunking rules for longer inputs.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train the same small transformer with no positions and with sinusoidal positions and with learned positions on a task where order matters such as predicting whether a digit sequence is sorted.

### 12.2 Step-by-step implementation

- Generate random digit sequences and label them 1 if sorted ascending and 0 otherwise.
- Train a small nn.TransformerEncoder classifier with no positional encoding.
- Train the same model with sinusoidal and then learned positions using the TokenAndPosition module above.
- Compare test accuracy. The model without positions should stay near chance because it cannot see order.
- Test all models on sequences longer than the training length and note how each scheme behaves.

### 12.3 Production-ready approach

A production-ready approach keeps the position scheme of a pretrained checkpoint and validates accuracy on inputs near the maximum context length before release.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is building a model with nn.TransformerEncoder and forgetting to add any positional encoding. Training runs fine but the model behaves like a bag of words.

### 13.2 Debugging techniques

Feed a sentence and the same sentence with two words swapped. If the outputs at unchanged positions are identical then positions are missing. Also check that the position table is on the same device as the embeddings.

### 13.3 Monitoring

Monitor the distribution of input lengths in production and quality on long inputs. Many quality drops come from inputs close to the trained context limit.

### 13.4 Logging

Log the position scheme and the maximum context length and any RoPE scaling settings with every model version.

### 13.5 Security

Positional encoding itself has no security risk. Silent truncation of long inputs can drop instructions or content at the end so log truncation events.

### 13.6 Cost optimization

Sinusoidal tables and RoPE add negligible compute. Long context is what costs money because attention grows with the square of the length.

---

## 14. Summary

### 14.1 Key takeaways

- Self-attention is permutation equivariant so positions must be injected.
- Sinusoidal and learned absolute encodings are added to the input embeddings covered in the next lesson.
- RoPE rotates queries and keys so attention scores depend on relative distance.

### 14.2 Important points to remember

- nn.Transformer does not add positional encoding for you.
- The position scheme decides the context length a model handles well.
- The next lesson covers embeddings the token vectors that positions are combined with.

### 14.3 Quick revision

Positional encoding injects position information that self-attention alone lacks. The original transformer added sine and cosine patterns and BERT and GPT-2 learned a table while modern LLMs rotate queries and keys with RoPE. The next lesson covers embeddings the token vectors that positional information is combined with.

