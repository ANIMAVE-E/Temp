# Encoder

*AI Engineer › Deep Learning Fundamentals › Transformers* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/encoder

The previous lesson covered the overall shape of the transformer. This lesson opens up its first half. The encoder reads the whole input at once and turns every token into a vector that already knows about every other token in the sentence.

![Input embeddings processed by stacked self attention and feed forward layers into a contextualized representation](../images/encoder/1785843841825-462284460.png)

*This is exactly what the encoder does: it builds a rich contextualized representation of the input sequence.*

---

## 1. Introduction

### 1.1 What is it?

The encoder is the part of the transformer that reads an entire input sequence and produces one context-aware vector per input position. If the input has 8 tokens and the model width d_model is 512 then the encoder returns a tensor of shape 8 by 512. The shape never changes from layer to layer. What changes is the meaning packed into each vector.

### 1.2 Why does it exist?

A plain embedding gives the word "bank" the same vector in "river bank" and in "SBI bank". The encoder exists to fix this. Each layer lets every token look at all the other tokens through self-attention and then refines the result with a small feed forward network. After a few layers the vector for "bank" carries the meaning that fits its sentence.

### 1.3 Why should you learn it?

Encoder-only models such as BERT and its descendants still power a large share of classification search and embedding systems because they are small and fast compared with chat LLMs. The encoder is also one half of encoder-decoder models like T5 and Whisper. Knowing exactly what happens inside one encoder layer makes the rest of this module much easier to follow.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a UPSC aspirant reading a newspaper editorial. On the first pass they understand each word. On the second pass they connect each sentence to the argument of the whole article. On the third pass they notice tone and hidden assumptions. The encoder works the same way. Every stacked layer re-reads the full sequence and adds a deeper layer of context to every word.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A bank in Pune receives thousands of customer complaints every day in English and Hinglish. It needs to route each complaint to the right team: cards or loans or UPI. Keyword rules fail because "my card is blocked" and "the card payment failed at the petrol pump" use similar words but need different teams. An encoder reads the whole complaint and produces a representation that captures what the customer actually means. A small classification head on top of it does the routing.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Older RNN encoders read one token at a time and squeezed the whole sentence into a single hidden state. Long inputs lost early information and training could not run in parallel. The transformer encoder lets every position see every other position directly in one step and processes all positions in parallel on a GPU.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Encoder | The transformer component that reads and understands an input sequence |
| Encoder layer | One block made of multi-head self-attention and a feed forward network each wrapped with a residual connection and layer normalization |
| Contextual representation | A vector for one position that is informed by the entire input sequence |
| d_model | The width of every token vector inside the model. 512 in the original transformer and 768 in BERT-base |
| Add and Norm | The step after each sublayer: add the sublayer input back (residual) and then apply layer normalization |
| Bidirectional | Every position can attend to positions on its left and on its right. The encoder uses no causal mask |
| Padding mask | A mask that stops real tokens from attending to the padding tokens added to make a batch rectangular |

### 3.2 Fundamental principles

Self-attention covered in the previous module relates every position to every other position. Then a feed forward network covered later in this module processes each position on its own. Both sublayers are wrapped with a residual connection and layer normalization. This block is stacked N times. The original transformer used N = 6 with d_model = 512 and 8 heads. BERT-base uses 12 layers with d_model = 768 and 12 heads.

![Self-attention relating every position a feed forward network processing each position and this block being stacked several times in a row](../images/encoder/1785772013522-75126402.png)

*This repeated stacking of the same two-step block is exactly how the encoder builds increasingly rich understanding across its layers.*

### 3.3 Important components

- Multi-head self-attention covered in an earlier module. It lets every position collect information from every other position in the input.
- A position-wise feed forward network covered later in this module. It applies the same two-layer MLP to each position independently.
- Residual connections covered in an upcoming lesson. They add each sublayer input back to its output so information and gradients flow through deep stacks.
- Layer normalization covered in the Normalization Techniques module. It keeps the scale of every token vector stable.
- A stack of N identical layers with separate weights. Each layer refines the output of the one below it.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Turn the input tokens into embeddings and add positional information. Both are covered in upcoming lessons.
> - Run multi-head self-attention so every position gathers context from the whole sequence. Padding positions are masked out.
> - Add the attention input back to its output and apply layer normalization.
> - Pass each position through the feed forward network.
> - Add and normalize again. This is the output of one encoder layer.
> - Feed that output into the next encoder layer and repeat N times.

### 4.2 Internal processing

Inside one layer the computation for an input x of shape (sequence length by d_model) is:

```python
h = LayerNorm(x + MultiHeadSelfAttention(x))
out = LayerNorm(h + FeedForward(h))
```

This is the post-norm layout from the 2017 paper and is the default in PyTorch. Most modern models use pre-norm instead: out = x + Sublayer(LayerNorm(x)). Pre-norm trains more stably in deep stacks. PyTorch exposes it with norm_first=True. Lower layers tend to capture surface patterns like word identity and nearby words. Higher layers capture syntax and meaning that depends on the whole sentence.

### 4.3 Data flow

The input sequence flows through each stacked encoder layer in turn and the output of one layer becomes the input of the next. The shape stays (batch by sequence length by d_model) the whole way. The final output is used in one of two ways. For classification a single vector is taken from it by mean pooling or from a special [CLS] position. For encoder-decoder tasks the whole output is handed to the decoder as keys and values for cross attention.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Every input position gets its own context-aware vector capturing meaning from the whole sequence. The decoder covered next uses these vectors through cross attention.

![Every input position getting its own rich context-aware representation these representations capturing meaning from the whole sequence and the decoder using these representations](../images/encoder/1785772014917-705586063.png)

*This final richly contextualized output is exactly what makes the encoder so valuable both on its own and as input to the decoder covered in the next lesson.*

### 5.2 Component interaction

- The encoder relies on self-attention and multi-head attention both covered in the previous module.
- Each layer uses a feed forward network and residual connections covered in upcoming lessons of this module.
- The decoder covered in the next lesson reads the final encoder output through cross attention covered in the previous module.

### 5.3 Scalability considerations

Self-attention compares every position with every other position so time and memory grow with the square of the sequence length. Doubling the input from 512 to 1024 tokens makes the attention matrix four times larger. This is why classic BERT models cap input at 512 tokens. Adding layers grows cost linearly. Each layer has roughly 12 times d_model squared parameters so a 12 layer model with d_model = 768 holds about 85 million parameters before the embedding table.

### 5.4 Where it fits in production

In production the encoder appears in two forms. Encoder-only models handle classification and named entity recognition and produce embeddings for semantic search and RAG retrieval. Encoder-decoder models such as T5 and Whisper use it to read text or audio before a decoder writes the output.

---

## 6. Examples

### 6.1 Beginner example

Trace a small input through a single encoder layer built by hand from its parts. This shows the attention weights and the two Add and Norm steps.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
d_model, n_heads, d_ff = 16, 4, 64
x = torch.randn(1, 5, d_model)

attn = nn.MultiheadAttention(d_model, n_heads, batch_first=True)
norm1 = nn.LayerNorm(d_model)
ffn = nn.Sequential(nn.Linear(d_model, d_ff), nn.ReLU(), nn.Linear(d_ff, d_model))
norm2 = nn.LayerNorm(d_model)

attn_out, weights = attn(x, x, x)
h = norm1(x + attn_out)
out = norm2(h + ffn(h))

print("input shape:", tuple(x.shape))
print("attention weights shape:", tuple(weights.shape))
print("row sums:", weights[0].sum(dim=-1).round(decimals=4).tolist())
print("output shape:", tuple(out.shape))
print("mean and std of position 0:", round(out[0, 0].mean().item(), 4), round(out[0, 0].std(unbiased=False).item(), 4))
```

Output:

```text
input shape: (1, 5, 16)
attention weights shape: (1, 5, 5)
row sums: [1.0, 1.0, 1.0, 1.0, 1.0]
output shape: (1, 5, 16)
mean and std of position 0: 0.0 1.0
```

The attention matrix is 5 by 5 because each of the 5 positions attends to all 5 positions. Each row sums to 1. The final layer normalization makes every output vector have mean 0 and standard deviation 1 before its learned scale and shift which start at 1 and 0.

### 6.2 Intermediate example

Train a tiny encoder classifier on a toy task: decide whether token 7 appears anywhere in a padded sequence. The answer can depend on any position so the model must use context from the whole input. The padding mask keeps padded positions out of attention and out of the mean pooling.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
VOCAB, PAD, D = 20, 0, 32

class EncoderClassifier(nn.Module):
    def __init__(self):
        super().__init__()
        self.embed = nn.Embedding(VOCAB, D, padding_idx=PAD)
        self.pos = nn.Embedding(16, D)
        layer = nn.TransformerEncoderLayer(D, 4, 64, dropout=0.0, batch_first=True)
        self.encoder = nn.TransformerEncoder(layer, 2, enable_nested_tensor=False)
        self.head = nn.Linear(D, 2)

    def forward(self, ids):
        pad_mask = ids == PAD
        positions = torch.arange(ids.size(1)).unsqueeze(0)
        h = self.encoder(self.embed(ids) + self.pos(positions), src_key_padding_mask=pad_mask)
        keep = (~pad_mask).unsqueeze(-1).float()
        pooled = (h * keep).sum(1) / keep.sum(1)
        return self.head(pooled)

def make_batch(n):
    ids = torch.randint(1, VOCAB, (n, 12))
    lengths = torch.randint(4, 13, (n,))
    for i, L in enumerate(lengths):
        ids[i, L:] = PAD
    labels = (ids == 7).any(dim=1).long()
    return ids, labels

model = EncoderClassifier()
opt = torch.optim.AdamW(model.parameters(), lr=3e-3)
for step in range(300):
    ids, labels = make_batch(64)
    loss = nn.functional.cross_entropy(model(ids), labels)
    opt.zero_grad()
    loss.backward()
    opt.step()

model.eval()
ids, labels = make_batch(1000)
with torch.no_grad():
    acc = (model(ids).argmax(1) == labels).float().mean().item()
print(f"final training loss: {loss.item():.3f}")
print(f"test accuracy: {acc:.3f}")
```

Output:

```text
final training loss: 0.000
test accuracy: 1.000
```

The same pattern of embeddings then encoder then pooling then a linear head is how BERT-style models are fine-tuned for real tasks like the complaint router above.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A common production setup is a fine-tuned DistilBERT or MiniLM encoder behind a FastAPI endpoint. It classifies support tickets or scores search results in a few milliseconds on a CPU. Sentence embedding models such as all-MiniLM-L6-v2 are 6 layer encoders that turn documents into vectors for vector databases in RAG systems.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example using the PyTorch transformer encoder. It also proves the encoder is bidirectional: editing the last token changes the output at the first position.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
layer = nn.TransformerEncoderLayer(
    d_model=32, nhead=4, dim_feedforward=128, dropout=0.0, batch_first=True
)
encoder = nn.TransformerEncoder(layer, num_layers=3, enable_nested_tensor=False)
encoder.eval()

tokens = torch.randn(1, 8, 32)
with torch.no_grad():
    out = encoder(tokens)
print("Encoded representation shape:", out.shape)

changed = tokens.clone()
changed[0, -1] = torch.randn(32)
with torch.no_grad():
    out2 = encoder(changed)
print("Position 0 changed after editing the last token:", not torch.allclose(out[0, 0], out2[0, 0]))

params = sum(p.numel() for p in encoder.parameters())
print("Trainable parameters:", params)
```

Output:

```text
Encoded representation shape: torch.Size([1, 8, 32])
Position 0 changed after editing the last token: True
Trainable parameters: 38112
```

### 7.2 Code explanation

- nn.TransformerEncoderLayer bundles self-attention and the feed forward network and both Add and Norm steps. num_layers=3 stacks three copies with separate weights.
- batch_first=True means the input shape is (batch, sequence, d_model). Without it PyTorch expects (sequence, batch, d_model).
- dropout=0.0 and encoder.eval() make the output deterministic so the comparison is fair.
- The output shape matches the input shape but each position now holds a context-aware vector.
- Each layer has 12704 parameters: 4224 in attention and 8352 in the feed forward network and 128 in the two layer norms. Three layers give 38112.

### 7.3 Best coding practices

- Use a pretrained encoder and fine-tune it rather than training from scratch for real text tasks.
- Always pass src_key_padding_mask when a batch contains sequences of different lengths.
- Set norm_first=True for deeper custom stacks because pre-norm trains more stably.
- Call model.eval() at inference time so dropout is switched off.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing nn.TransformerEncoderLayer and nn.TransformerEncoder as ready building blocks.
- Hugging Face Transformers providing pretrained encoder models such as BERT and RoBERTa and DeBERTa and DistilBERT through AutoModel.
- sentence-transformers providing encoder models tuned to output sentence embeddings for search and RAG.

### 8.2 Frameworks

PyTorch and JAX both ship efficient attention kernels and Hugging Face Transformers wraps them so the same pretrained encoder can be loaded with one line. ONNX Runtime is widely used to serve encoders on CPU with low latency.

### 8.3 Tools

BertViz shows attention patterns head by head and layer by layer. Simple probes such as a logistic regression trained on the output of each layer show what each layer has learned.

### 8.4 When to use each

Use an encoder-only model for tasks that need understanding rather than generation such as classification and tagging and embeddings. Use an encoder-decoder model when the output is a new sequence that depends closely on the input such as translation or speech-to-text.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Builds context-aware vectors where every token sees the entire input in both directions.
- Processes all positions in parallel which makes training on GPUs fast.
- Produces fixed size outputs that plug easily into classification heads and vector search.

### 9.2 Drawbacks

- Not suited to free text generation on its own. That needs the decoder covered in the next lesson.
- Attention cost grows with the square of the input length so long documents must be chunked or truncated.
- Deeper stacks need more compute and memory.

### 9.3 Trade-offs

More encoder layers provide richer understanding at higher computational cost a balance tuned based on task complexity and available resources.

### 9.4 Common mistakes

- Using an encoder-only model for a generation task that needs a decoder.
- Forgetting the padding mask so real tokens attend to padding and results change with batch composition.
- Silently truncating long inputs beyond the 512 token limit of classic BERT models.
- Training from scratch when a pretrained checkpoint would do better with far less data.

---

## 10. Best Practices

### 10.1 Industry standards

The standard practice is to start from a pretrained encoder checkpoint and fine-tune it with a small learning rate around 2e-5 to 5e-5 for a few epochs.

### 10.2 Optimization techniques

Distilled encoders such as DistilBERT keep most of the accuracy of BERT-base with 6 layers instead of 12. Dynamic padding per batch and int8 quantization reduce latency further at serving time.

### 10.3 Performance recommendations

Batch requests together and sort them by length to reduce wasted padding. Cache embeddings for documents that do not change.

---

## 11. Real Company Usage

### 11.1 Google

Google introduced BERT in 2018 and announced in 2019 that BERT models were being used to better understand search queries in Google Search. BERT is an encoder-only transformer.

### 11.2 OpenAI

OpenAI Whisper is an encoder-decoder speech model. Its transformer encoder reads the audio spectrogram and its decoder writes the transcript. The model code and weights are open source.

### 11.3 Meta

Meta AI released RoBERTa and the multilingual XLM-R encoder. XLM-R covers about 100 languages including Hindi and Bengali and Tamil and is widely used for multilingual classification.

### 11.4 AI4Bharat

AI4Bharat at IIT Madras released IndicBERT and related encoder models trained on Indian languages for tasks like classification and named entity recognition.

### 11.5 Amazon

Amazon Bedrock offers text embedding models from Amazon and Cohere that are used for semantic search and RAG. Embedding models of this kind are typically built on transformer encoders.

### 11.6 Microsoft

Microsoft Research released DeBERTa which improved on BERT and RoBERTa with disentangled attention and topped the SuperGLUE leaderboard in 2021.

### 11.7 Production architecture

A typical production architecture tokenizes the text and runs a fine-tuned encoder on GPU or optimized CPU. A small head then produces a label or the pooled vector is stored in a vector database.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build and train a small transformer encoder that routes short customer complaints into categories such as cards or loans or UPI.

### 12.2 Step-by-step implementation

- Collect a few hundred labelled complaints and split them into train and test sets.
- Tokenize with a pretrained tokenizer and pad each batch to its longest sequence.
- Build embeddings plus positional embeddings plus a 2 layer nn.TransformerEncoder plus mean pooling plus a linear head as in the intermediate example.
- Train with AdamW and cross entropy and pass the padding mask on every forward call.
- Compare test accuracy against a fine-tuned DistilBERT model to see the value of pretraining.

### 12.3 Production-ready approach

A production-ready approach fine-tunes a pretrained encoder with Hugging Face Transformers and exports it to ONNX. It logs low confidence predictions for human review.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is a missing or inverted padding mask. In PyTorch True in src_key_padding_mask means ignore this position. Passing the attention mask from a Hugging Face tokenizer directly flips the meaning because there 1 means keep.

### 13.2 Debugging techniques

Check that predictions for a sentence do not change when it is batched with longer sentences. If they change the padding mask is wrong. Plot attention weights for a few examples to see whether the model attends to sensible tokens.

### 13.3 Monitoring

Monitor latency per request and the share of inputs that hit the maximum length. Track prediction confidence over time to catch drift in the incoming text.

### 13.4 Logging

Log the model version and maximum sequence length and how many tokens were truncated for each request.

### 13.5 Security

Inputs longer than the limit are truncated silently which attackers can use to hide content at the end of a message. Check input length and flag truncated inputs for content moderation use cases.

### 13.6 Cost optimization

Fine-tuning a pretrained encoder instead of training from scratch cuts compute cost sharply. Distillation and quantization reduce serving cost further.

---

## 14. Summary

### 14.1 Key takeaways

- The encoder reads an entire input sequence and builds one context-aware vector per position.
- Each layer is self-attention then Add and Norm then a feed forward network then Add and Norm.
- There is no causal mask so every position sees both its left and right context.

### 14.2 Important points to remember

- Attention cost grows with the square of the sequence length while depth grows cost linearly.
- Always pass a padding mask for batches of different lengths.
- The next lesson covers the decoder that uses these representations to generate output.

### 14.3 Quick revision

The encoder stacks N identical layers of self-attention and a feed forward network each wrapped in a residual connection and layer normalization. It returns one context-aware vector per input position in parallel. The next lesson covers the decoder that uses these vectors to generate output one token at a time.

