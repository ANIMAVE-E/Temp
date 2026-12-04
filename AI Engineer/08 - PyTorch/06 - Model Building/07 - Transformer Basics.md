# Transformer Basics

*AI Engineer › PyTorch › Model Building* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/transformer-basics

The previous lesson covered GRU. It is a lighter version of LSTM. This final lesson of the Model Building module covers transformer basics. A transformer uses attention to process a whole sequence in parallel instead of one step at a time. It is the architecture behind most modern large language models.

![A sequence processed one step at a time covered as RNN's limitation transformer using attention to look at every position at once resulting in whole sequence processed in parallel dramatically faster](../images/transformer-basics/1785935740539-349187195.png)

*This is exactly what a transformer does: replacing step-by-step processing with attention letting every position see the whole sequence at once.*

---

## 1. Introduction

### 1.1 What is it?

A transformer is a neural network architecture built around attention. Attention lets every position in a sequence look directly at every other position. So the whole sequence is processed in parallel instead of one step at a time. It was introduced by Google researchers in the 2017 paper Attention Is All You Need.

### 1.2 Why does it exist?

RNN and LSTM process a sequence step by step. Step 10 cannot start until step 9 has finished. That makes them slow to train on a GPU. Information from far back also has to survive many steps to reach the end. Attention fixes both problems. All positions are computed together and any two positions are connected in a single step.

### 1.3 Why should you learn it?

This lesson closes the Model Building module. It builds on RNN and LSTM and GRU from earlier lessons. GPT and Llama and BERT and Whisper are all transformers. Once you understand queries and keys and values and positional information you can read the code of almost any modern language model.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A group discussion where everyone can hear and directly respond to anyone else at once rather than passing a note down a line one person at a time reaches a shared understanding far faster. A transformer's attention gives a sequence that same direct all-at-once connection.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's LSTM-based language model took days to train on their large text dataset and it still struggled to connect information from the very beginning and end of long documents. Switching to a transformer architecture cut training time significantly since it processed sequences in parallel and directly connected distant parts of a document through attention.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> RNN and LSTM both covered earlier in this module process a sequence step by step sequentially. A transformer instead lets every position see every other position at once useful whenever both speed and genuine long-range understanding matter that is most modern large-scale language tasks.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Token | One unit of the input sequence such as a word piece. Each token is turned into a vector by an embedding layer |
| Query Key Value | Three vectors made from each token by separate linear layers. The query asks what this token is looking for. The key says what a token offers. The value is the information that gets passed along |
| Attention | A mechanism that scores how much each position should focus on every other position and then takes a weighted average of the values |
| Self-attention | Attention where the queries and keys and values all come from the same sequence |
| Multi-head attention | Several attention operations run side by side on smaller slices of the vector. Each head can learn a different pattern |
| Positional encoding | Information added to each token vector so the model knows the order of positions. Attention alone has no sense of order |
| Feedforward network | A small two layer MLP applied to each position separately after attention |
| Residual connection and LayerNorm | The input of each sub layer is added back to its output and then normalised. This keeps training stable in deep stacks |
| Causal mask | A mask that stops a position from looking at later positions. Decoder models like GPT use it so they cannot see the answer while predicting the next token |

### 3.2 Fundamental principles

RNN and LSTM covered earlier process a sequence step by step. A transformer instead lets every position see every other position at once. The core formula is short. Attention(Q K V) = softmax(Q times K transposed divided by the square root of d_k) times V. Q times K transposed gives a score for every pair of positions. Dividing by the square root of d_k keeps the scores from growing too large as the vector size grows. Softmax turns each row of scores into weights that add up to 1. Multiplying by V gives each position a weighted mix of information from the whole sequence.

![RNN and LSTM covered earlier processing a sequence step by step sequentially compared with transformer letting every position see every other position at once](../images/transformer-basics/1785935742698-730152236.png)

*This comparison shows exactly what makes a transformer different: parallel direct connections instead of a slow sequential chain.*

### 3.3 Important components

- Embedding layer turning each token id into a vector.
- Positional encoding adding order information since attention alone treats the input as an unordered set.
- Multi-head self-attention relating every position to every other position.
- Position-wise feedforward network processing each position after attention.
- Residual connections and LayerNorm around both sub layers so that many blocks can be stacked.
- A stack of identical blocks. Small models use a few. Large language models use dozens.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take a whole sequence as input simultaneously.
> - Attention computes how much each position should focus on every other position.
> - Combine information across the sequence based on these attention weights.
> - Every position's representation is enriched by the whole sequence's context.

### 4.2 Internal processing

Inside one encoder block the input first goes through multi-head self-attention. The attention output is added back to the input and normalised. The result then goes through the feedforward network and is again added back and normalised. The output has exactly the same shape as the input. That is why blocks can be stacked one after another. PyTorch's default is post-norm where LayerNorm comes after each addition as in the original paper. Most modern language models use pre-norm where LayerNorm comes before each sub layer. In PyTorch you choose pre-norm with norm_first=True.

![Taking a whole sequence as input simultaneously attention computing how much each position should focus on every other position combining information across the sequence based on these attention weights every position's representation enriched by the whole sequence's context](../images/transformer-basics/1785935744508-363830774.png)

*This flow is exactly the practical process behind how a transformer processes a sequence using attention.*

### 4.3 Data flow

Transformers became the standard over RNN-family models for three reasons. The whole sequence is processed in parallel which suits GPUs. Attention connects any two positions in one step no matter the distance. And quality keeps improving as data and model size grow. There are three common layouts. Encoder only models like BERT read the whole input and suit classification and search. Decoder only models like GPT and Llama use a causal mask and generate text one token at a time. Encoder decoder models like T5 and the original translation transformer read an input and generate an output.

![Why transformers became the standard over RNN-family models including processing an entire sequence in parallel not step by step attention directly connecting any two positions no matter the distance and scaling extremely well to massive datasets and model sizes](../images/transformer-basics/1785935746327-634338292.png)

*Recognizing these benefits together is exactly what a developer needs to see why transformers now dominate large-scale sequence modeling.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A sequence problem needing both speed and genuine long-range understanding has a transformer process the whole sequence in parallel using attention. Every position's representation builds from attending to the full sequence producing a prediction faster and with stronger long-range understanding than RNNs.

![A sequence problem needing both speed and genuine long-range understanding transformer processing the whole sequence in parallel using attention every position's representation built from attending to the full sequence prediction produced faster and with stronger long-range understanding than RNNs](../images/transformer-basics/1785935748057-709782278.png)

*This end-to-end view is exactly how a transformer fits into a real modern sequence modeling problem.*

### 5.2 Component interaction

- The previous lessons on RNN and LSTM and GRU show the step by step approach that transformers replaced for most language tasks.
- The next module covers Model Optimization such as weight initialization and mixed precision and distributed training. These matter a lot for transformers because they are large.
- Hugging Face Integration comes later in the PyTorch Ecosystem module. It gives you ready-made pre-trained transformer models so you rarely build one from scratch.

### 5.3 Scalability considerations

Transformers scale very well with more data and compute. That is why they underpin nearly all modern large language models. The cost is in attention itself. For a sequence of n tokens the score matrix has n times n entries. Doubling the sequence length makes that matrix four times larger. A 512 token input needs about 262 thousand scores per head per layer. A 4096 token input needs about 16.8 million. Memory efficient kernels such as FlashAttention which PyTorch can use inside F.scaled_dot_product_attention reduce memory use a lot. The amount of computation still grows with the square of the length.

### 5.4 Where it fits in production

Production language systems use transformers almost everywhere. Search ranking and chat assistants and translation and speech recognition all run on them. They are also widely used for images through Vision Transformers and for recommendations built on sequences of user actions.

---

## 6. Examples

### 6.1 Beginner example

Write scaled dot-product attention by hand and check it against PyTorch's built-in function. This shows that attention is only a few matrix operations. The causal mask stops each position from seeing later ones.

```python
import math
import torch
import torch.nn.functional as F

torch.manual_seed(0)

def attention(q, k, v, mask=None):
    d_k = q.size(-1)
    scores = q @ k.transpose(-2, -1) / math.sqrt(d_k)
    if mask is not None:
        scores = scores.masked_fill(mask, float("-inf"))
    weights = scores.softmax(dim=-1)
    return weights @ v, weights

x = torch.randn(1, 4, 8)
w_q = torch.nn.Linear(8, 8, bias=False)
w_k = torch.nn.Linear(8, 8, bias=False)
w_v = torch.nn.Linear(8, 8, bias=False)
q, k, v = w_q(x), w_k(x), w_v(x)

out, weights = attention(q, k, v)
print("Output shape:", out.shape)
print("Weights shape:", weights.shape)
print("Each row sums to 1:", torch.allclose(weights.sum(dim=-1), torch.ones(1, 4)))

causal = torch.triu(torch.ones(4, 4, dtype=torch.bool), diagonal=1)
_, masked = attention(q, k, v, mask=causal)
print("Position 0 only sees itself:", masked[0, 0].tolist()[1:] == [0.0, 0.0, 0.0])

builtin = F.scaled_dot_product_attention(q, k, v)
print("Matches PyTorch built in:", torch.allclose(out, builtin, atol=1e-6))

```

Expected output:

```python
Output shape: torch.Size([1, 4, 8])
Weights shape: torch.Size([1, 4, 4])
Each row sums to 1: True
Position 0 only sees itself: True
Matches PyTorch built in: True
```

The weights matrix is 4 by 4 because there are 4 positions and each one scores all 4. With the causal mask the first row puts all its weight on position 0. Positional information comes from a separate step. The original paper used fixed sine and cosine waves of different frequencies.

```python
import math
import torch

def sinusoidal_positions(seq_len, d_model):
    position = torch.arange(seq_len).unsqueeze(1)
    div_term = torch.exp(torch.arange(0, d_model, 2) * (-math.log(10000.0) / d_model))
    pe = torch.zeros(seq_len, d_model)
    pe[:, 0::2] = torch.sin(position * div_term)
    pe[:, 1::2] = torch.cos(position * div_term)
    return pe

pe = sinusoidal_positions(seq_len=6, d_model=8)
print("Positional encoding shape:", pe.shape)
print("Position 0:", [round(v, 2) for v in pe[0].tolist()])
print("Position 1:", [round(v, 2) for v in pe[1].tolist()])

```

Expected output:

```python
Positional encoding shape: torch.Size([6, 8])
Position 0: [0.0, 1.0, 0.0, 1.0, 0.0, 1.0, 0.0, 1.0]
Position 1: [0.84, 0.54, 0.1, 1.0, 0.01, 1.0, 0.0, 1.0]
```

Every position gets a unique pattern. This vector is added to the token embedding before the first block. Many modern models use learned position embeddings or rotary position embeddings (RoPE) instead. The idea is the same. The model must be told where each token sits.

### 6.2 Intermediate example

Look at the attention weights for a short sentence using nn.MultiheadAttention. The layer here is untrained so the weights are close to random. After training such a layer would learn for example that the word it should attend strongly to server.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
words = ["the", "server", "crashed", "because", "it", "overheated"]
embeddings = torch.randn(1, len(words), 16)

attn = nn.MultiheadAttention(embed_dim=16, num_heads=4, batch_first=True)
attn.eval()
with torch.no_grad():
    output, weights = attn(embeddings, embeddings, embeddings, need_weights=True)

print("Output shape:", output.shape)
print("Weights shape:", weights.shape)
row = weights[0, words.index("it")]
for word, w in zip(words, row.tolist()):
    print(f"it -> {word}: {w:.2f}")
print("Row sums to 1:", round(row.sum().item(), 4))

```

Expected output:

```python
Output shape: torch.Size([1, 6, 16])
Weights shape: torch.Size([1, 6, 6])
it -> the: 0.20
it -> server: 0.17
it -> crashed: 0.12
it -> because: 0.13
it -> it: 0.22
it -> overheated: 0.16
Row sums to 1: 1.0
```

By default nn.MultiheadAttention returns the weights averaged over the 4 heads. Pass average_attn_weights=False to get one 6 by 6 matrix per head.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team builds a transformer-based model to classify long customer complaint documents. Attention lets a detail on the first page such as an order number connect directly with a related detail on the last page such as a refund request. An RNN-family model would have to carry that detail through hundreds of steps. In practice the team fine-tunes a pre-trained encoder such as a BERT style model instead of training from scratch.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small but complete transformer encoder classifier. It has a token embedding and a learned position embedding and a stack of two pre-norm encoder blocks and a classification head.

```python
import torch
import torch.nn as nn


class TinyTransformerClassifier(nn.Module):
    def __init__(self, vocab_size, embed_size, num_heads, num_layers, max_len, num_classes):
        super().__init__()
        self.token_embedding = nn.Embedding(vocab_size, embed_size)
        self.position_embedding = nn.Embedding(max_len, embed_size)
        layer = nn.TransformerEncoderLayer(
            d_model=embed_size,
            nhead=num_heads,
            dim_feedforward=4 * embed_size,
            dropout=0.1,
            batch_first=True,
            norm_first=True,
        )
        self.encoder = nn.TransformerEncoder(layer, num_layers=num_layers, enable_nested_tensor=False)
        self.head = nn.Linear(embed_size, num_classes)

    def forward(self, token_ids, padding_mask=None):
        positions = torch.arange(token_ids.size(1), device=token_ids.device)
        x = self.token_embedding(token_ids) + self.position_embedding(positions)
        x = self.encoder(x, src_key_padding_mask=padding_mask)
        return self.head(x.mean(dim=1))


if __name__ == "__main__":
    torch.manual_seed(0)
    model = TinyTransformerClassifier(
        vocab_size=100, embed_size=32, num_heads=4, num_layers=2, max_len=16, num_classes=3
    )
    token_ids = torch.randint(0, 100, (2, 6))
    model.eval()
    with torch.no_grad():
        logits = model(token_ids)
    print("Input token ids shape:", token_ids.shape)
    print("Logits shape:", logits.shape)
    print("Trainable parameters:", sum(p.numel() for p in model.parameters()))

```

Expected output:

```python
Input token ids shape: torch.Size([2, 6])
Logits shape: torch.Size([2, 3])
Trainable parameters: 29219
```

### 7.2 Code explanation

- nn.Embedding turns each token id into a 32 number vector. A second nn.Embedding gives each position its own learned vector and the two are added.
- nn.TransformerEncoderLayer bundles multi-head self-attention and a feedforward network with residual connections and LayerNorm into one block.
- nhead=4 splits the 32 dimensions into 4 heads of 8. embed_size must be divisible by num_heads or PyTorch raises an error.
- dim_feedforward=4 * embed_size follows the common pattern of a feedforward layer four times wider than the model.
- norm_first=True gives the pre-norm layout used by most modern models. enable_nested_tensor=False avoids a warning because the nested tensor fast path does not support pre-norm.
- src_key_padding_mask is a boolean tensor of shape (batch, seq_len) where True marks padding tokens that attention should ignore.
- x.mean(dim=1) averages the output over positions to get one vector per sequence for classification.
- The parameter count is 29219. Each encoder block holds 12704 of them in its attention and feedforward and norm layers.

### 7.3 Best coding practices

- Always add positional information either learned or sinusoidal or rotary because attention alone ignores order.
- Pass a padding mask when sequences in a batch have different lengths. Otherwise real tokens attend to padding.
- Use batch_first=True so tensors are (batch, seq_len, features) like the rest of your code.
- Use F.scaled_dot_product_attention when you write custom attention. PyTorch picks a fast fused kernel for you.
- Start with an existing pre-trained transformer from Hugging Face rather than training one from scratch whenever possible.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing nn.TransformerEncoderLayer and nn.TransformerDecoderLayer and nn.MultiheadAttention and F.scaled_dot_product_attention.
- Hugging Face Transformers which comes later in the Hugging Face Integration lesson and provides thousands of pre-trained transformer models.

### 8.2 Frameworks

Almost every modern large language model and most speech and vision foundation models are built on the transformer architecture introduced in this lesson. Hugging Face Transformers and vLLM and llama.cpp are all built around running transformer models.

### 8.3 Tools

Attention visualization tools such as BertViz show which positions each head focuses on for a given input. Treat these plots as a debugging aid. High attention weight does not always explain why the model made a decision.

### 8.4 When to use each

Use a transformer for most modern large-scale sequence problems especially language and consider RNN-family models for smaller-scale or resource-constrained scenarios.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A transformer processes an entire sequence in parallel dramatically faster than a step-by-step RNN.
- Attention directly connects any two positions no matter how far apart unlike an RNN's gradual step-by-step memory.

### 9.2 Drawbacks

- Attention cost grows with the square of the sequence length. Very long inputs get expensive in memory and compute.
- A transformer has fewer built-in assumptions than an RNN or CNN so it generally needs more data to train well from scratch.
- At inference a decoder still generates text one token at a time. Only training and reading the prompt are fully parallel.

### 9.3 Trade-offs

A transformer trades some data efficiency for dramatically better parallelism and long-range understanding a trade that has proven extremely valuable at scale.

### 9.4 Common mistakes

- Forgetting positional encoding leaving the transformer with no sense of order at all.
- Choosing an embed_size that is not divisible by the number of heads.
- Forgetting the padding mask so real tokens attend to padding tokens.
- Forgetting the causal mask in a next-token model so it can see the answer during training.
- Training a transformer from scratch on a small dataset when fine-tuning a pre-trained model would work far better.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice starts from a pre-trained transformer whenever possible fine-tuning it rather than training an entirely new one from scratch.

### 10.2 Optimization techniques

Keep sequence length only as long as the task needs because attention cost grows with its square. Use F.scaled_dot_product_attention so PyTorch can choose a fused memory efficient kernel. Train with mixed precision which the next module covers.

### 10.3 Performance recommendations

Always include positional information. Batch sequences of similar length together to reduce wasted padding. Call model.eval() and use torch.no_grad() or torch.inference_mode() for inference so dropout is off and no gradients are stored.

---

## 11. Real Company Usage

### 11.1 Google

Google researchers introduced the transformer in the 2017 paper Attention Is All You Need. In 2019 Google announced that BERT an encoder only transformer was being used to better understand Search queries.

### 11.2 OpenAI and Meta

The GPT family from OpenAI and the Llama family from Meta are decoder only transformers. They use a causal mask and predict the next token. Llama models are released with open weights so you can load them in PyTorch.

### 11.3 Recommendations and payments

Transformers are not only for text. Netflix has written publicly about a transformer-based foundation model trained on sequences of member interactions for personalized recommendation. Stripe has announced a payments foundation model trained on large numbers of transactions to help detect fraud. In both cases a sequence of events is treated much like a sequence of words.

### 11.4 Production architecture

A typical production architecture starts from a pre-trained transformer and fine-tunes it for a specific task. It then serves it behind an API with batching and a cap on input length to control cost.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small transformer classifier and pass a batch of token sequences through it. Then confirm that positional information really matters.

### 12.2 Step-by-step implementation

1. Create a batch of random token ids with shape (2, 6) to stand for two short sentences.
2. Build the TinyTransformerClassifier from section 7.1 and run it in eval mode.
3. Compare the input and output shapes and print the parameter count.
4. Shuffle the token order of one sentence and compare the logits. They change because of the position embedding.
5. Remove the position embedding line and repeat. Notice that the averaged output no longer changes when the order changes.
6. Add a padding mask that marks the last two positions of a sentence as padding. Change the token ids at those padded positions and check that the encoder outputs at the four real positions stay the same.

### 12.3 Production-ready approach

A production-ready approach starts from a pre-trained transformer. It caps sequence length and uses padding masks and positional information. It runs inference in eval mode with batching.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is omitting positional encoding. Without it self-attention is permutation equivariant. Shuffling the input tokens just shuffles the outputs in the same way. After mean pooling the model cannot tell a sentence from any reordering of it. Another common bug is a padding mask with the wrong meaning. In PyTorch True means ignore this position.

### 13.2 Debugging techniques

When a model seems insensitive to word order shuffle the input and compare outputs. If they match after pooling the positional information is missing. When the loss turns into nan check for a row where every position is masked. Softmax over all minus infinity values gives nan.

### 13.3 Monitoring

Monitor GPU memory as sequence length grows since attention memory grows quickly with longer sequences. Also track tokens per second during training and latency per request during inference.

### 13.4 Logging

Log sequence lengths processed during training and inference supporting analysis of performance and cost as they scale.

### 13.5 Security

Ensure a transformer trained or fine-tuned on sensitive data is stored and served with appropriate access controls.

### 13.6 Cost optimization

Starting from a pre-trained transformer and fine-tuning it is dramatically cheaper than training an equivalent model entirely from scratch.

---

## 14. Summary

### 14.1 Key takeaways

- A transformer uses attention to let every position in a sequence consider every other position at once.
- Attention is softmax(Q times K transposed divided by the square root of d_k) times V.
- Each block is multi-head self-attention plus a feedforward network with residual connections and LayerNorm.
- It processes a whole sequence in parallel during training which makes it much faster than step by step RNN-family models.
- Encoder only and decoder only and encoder decoder layouts serve different tasks.

### 14.2 Important points to remember

- Always include positional information since attention alone has no sense of order.
- Use padding masks for batches and a causal mask for next-token prediction.
- Attention cost grows with the square of the sequence length.
- Start from a pre-trained transformer whenever possible rather than training from scratch.
- The next module covers Model Optimization starting with weight initialization.

### 14.3 Quick revision

A transformer uses attention to process an entire sequence in parallel. Queries and keys score every pair of positions and the values are mixed using those scores. Positional information tells the model the order. Blocks of attention and feedforward layers are stacked to build models from BERT to GPT. The next module covers Model Optimization starting with weight initialization.

