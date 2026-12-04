# Transformer Architecture

*AI Engineer › Fine-Tuning › Foundation Models & LLM Basics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/transformer-architecture

The previous module covered attention from query key value to self-attention cross attention and multi-head attention. This module covers the transformer which is the complete architecture built around these attention layers. This first lesson gives the overall design. The lessons after it open up each part.

![Input tokens passing through an encoder stack and a decoder stack to produce output tokens](../images/transformer-architecture/1785843839925-589881281.png)

*This is exactly what transformer architecture looks like: input tokens processed by an encoder and decoder stack into output tokens.*

---

## 1. Introduction

### 1.1 What is it?

The transformer is a neural network architecture introduced in the 2017 paper Attention Is All You Need by Vaswani and others at Google. It replaces recurrence with attention. During training every position of a sequence is processed in parallel instead of one step at a time. It is built from a small set of parts that repeat: token embeddings plus position information then a stack of identical layers. Each layer has multi-head attention and a feed forward network and each of those is wrapped in a residual connection and layer normalisation.

### 1.2 Why does it exist?

An RNN must finish step t before step t+1 so a 1000 word sentence needs 1000 steps one after another. GPUs are good at doing many things at once and RNNs cannot use that well. The transformer computes all positions of a training sentence together so it trains much faster on GPUs and can be scaled to huge datasets.

### 1.3 Why should you learn it?

The transformer is the foundational architecture behind virtually every modern large language model and many state-of-the-art vision models making it essential knowledge for this entire field.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A team of readers each reading a different paragraph of a long document simultaneously rather than one person reading it front to back finishes understanding the whole document far faster. The transformer processes a sequence in this same simultaneous parallel way rather than one step at a time.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team training a large language model on massive datasets finds RNN LSTM and GRU all covered in earlier modules too slow due to their step-by-step processing. The transformer directly solves this by processing sequences in parallel.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without the transformer training the very large language models common today would have taken impractically long using the sequential architectures covered in earlier modules.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Transformer | An architecture built entirely around attention processing sequences in parallel |
| Encoder | The transformer half responsible for understanding input covered in the next lesson |
| Decoder | The transformer half responsible for generating output covered in a later lesson |

### 3.2 Fundamental principles

RNN LSTM and GRU process one step at a time. The transformer processes all positions of a sequence at once during training which enables massive parallelisation. One point is often missed. When a decoder generates text it still produces one token at a time because each new token depends on the ones before it. The parallel advantage applies to training and to reading the input.

| Setting in the 2017 base model | Value |
|---|---|
| Encoder layers | 6 |
| Decoder layers | 6 |
| Model width d_model | 512 |
| Attention heads | 8 (head size 64) |
| Feed forward hidden size | 2048 |
| Dropout | 0.1 |

Three families grew from this design. Encoder-only models such as BERT read text in both directions and are used for classification and search. Decoder-only models such as GPT and Llama generate text with causal self-attention and are the basis of today's chat models. Encoder-decoder models such as T5 and Whisper map one sequence to another. The next module covers these families in detail.

![RNN LSTM and GRU processing one step at a time the transformer processing an entire sequence all at once and this enabling massive parallelization](../images/transformer-architecture/1785771929119-555700985.png)

*This complete removal of sequential processing is exactly what distinguishes the transformer from every recurrent architecture covered in earlier modules.*

### 3.3 Important components

- Token embeddings and positional encoding which turn token ids into vectors and add order information. Both get their own lessons in this module.
- The encoder (next lesson). Each encoder layer has multi-head self-attention then a feed forward network.
- The decoder (the lesson after). Each decoder layer has masked self-attention then cross attention to the encoder then a feed forward network.
- Residual connections and layer normalisation around every sub-layer which keep deep stacks trainable.
- A final linear layer and softmax that turn the decoder output into probabilities over the vocabulary.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Convert the input tokens into embeddings (covered later in this module).
> - Add positional encoding since attention alone does not understand order.
> - Pass the result through N encoder layers. Each layer applies multi-head self-attention then a feed forward network with a residual connection and layer norm around each.
> - The decoder embeds the output tokens so far and passes them through N decoder layers that use masked self-attention then cross attention to the encoder output then a feed forward network.
> - A linear layer and softmax turn the last decoder vector into the probability of each possible next token.

### 4.2 Internal processing

Internally there are no recurrent connections. Each layer keeps the same shape (batch length dmodel) so layers can be stacked as deep as needed. Attention mixes information across positions and the feed forward network then processes each position on its own. The residual path x + sublayer(x) lets gradients flow straight through many layers. The original paper put layer norm after the residual add (post-LN). Most modern LLMs put it before each sub-layer (pre-LN) because deep stacks train more stably that way.

### 4.3 Data flow

An entire sequence flows through the transformer's layers simultaneously with attention allowing every position to directly access information from every other position at every layer.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The encoder reads the whole input and produces one vector per input token. The decoder generates the output one token at a time and in every layer it looks at the encoder vectors through cross attention. Together they form the original encoder-decoder transformer.

![The encoder reading and understanding the input the decoder generating the output and together they forming the complete transformer architecture](../images/transformer-architecture/1785771930482-448840350.png)

*This two-part structure encoder and decoder is exactly what the next several lessons in this module explore in detail.*

### 5.2 Component interaction

- The transformer builds on self-attention cross attention and multi-head attention from the previous module.
- Positional encoding embeddings residual connections feed forward networks causal masking and attention masks each get their own lesson later in this module.
- The next module covers specific well known architectures such as BERT GPT and T5 built on this foundation.

### 5.3 Scalability considerations

Parallel training makes the transformer scale well with data and hardware. The cost is that self-attention grows with the square of sequence length and that layers are large. Each layer has about 12 × dmodel2 weights (4 × d2 in attention and 8 × d2 in a feed forward network four times wider than the model).

### 5.4 Where it fits in production

The transformer is the foundational architecture behind virtually every modern production large language model and many state-of-the-art vision systems.

---

## 6. Examples

### 6.1 Beginner example

Count the parameters of the original base configuration with PyTorch's nn.Transformer. Embeddings are not included because nn.Transformer does not create them.

```python
import torch.nn as nn

model = nn.Transformer(d_model=512, nhead=8, num_encoder_layers=6,
                       num_decoder_layers=6, dim_feedforward=2048, batch_first=True)

def count(module):
    return sum(p.numel() for p in module.parameters())

print("one encoder layer:", count(model.encoder.layers[0]))
print("one decoder layer:", count(model.decoder.layers[0]))
print("whole model      :", count(model))

# one encoder layer: 3152384
# one decoder layer: 4204032
# whole model      : 44140544
```

An encoder layer has about 1.05 million weights in attention and 2.1 million in the feed forward network. A decoder layer adds a second attention block for cross attention which is why it is bigger. The feed forward networks hold about two thirds of the encoder's weights. An RNN has no attention block at all and reuses one set of weights at every time step.

### 6.2 Intermediate example

Here is one encoder block built by hand so you can trace a sentence through it. Token ids become vectors. Learned position vectors are added. Then attention and the feed forward network each add their result back to the input before layer norm.

```python
import torch
import torch.nn as nn

class TinyEncoderBlock(nn.Module):
    def __init__(self, d_model, heads, d_ff):
        super().__init__()
        self.attn = nn.MultiheadAttention(d_model, heads, batch_first=True)
        self.norm1 = nn.LayerNorm(d_model)
        self.ffn = nn.Sequential(nn.Linear(d_model, d_ff), nn.ReLU(), nn.Linear(d_ff, d_model))
        self.norm2 = nn.LayerNorm(d_model)

    def forward(self, x):
        attn_out, _ = self.attn(x, x, x)
        x = self.norm1(x + attn_out)
        print("after attention + residual + norm:", tuple(x.shape))
        x = self.norm2(x + self.ffn(x))
        print("after feed forward + residual + norm:", tuple(x.shape))
        return x

torch.manual_seed(0)
vocab_size, d_model, length = 100, 32, 6
embed = nn.Embedding(vocab_size, d_model)
position = nn.Embedding(length, d_model)
block = TinyEncoderBlock(d_model, heads=4, d_ff=128)

token_ids = torch.tensor([[5, 17, 42, 8, 99, 3]])
x = embed(token_ids) + position(torch.arange(length))
print("token ids:", tuple(token_ids.shape))
print("embeddings + positions:", tuple(x.shape))
out = block(x)

# token ids: (1, 6)
# embeddings + positions: (1, 6, 32)
# after attention + residual + norm: (1, 6, 32)
# after feed forward + residual + norm: (1, 6, 32)
```

The shape stays (1 6 32) after every step. This is what lets you stack the same block many times. The block follows the original post-LN order. Moving each norm before its sub-layer would give the pre-LN version used by most modern LLMs.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> GPT models from OpenAI and Llama models from Meta are decoder-only transformers. Google's BERT which improved Google Search results in 2019 is encoder-only. OpenAI's Whisper speech recogniser is an encoder-decoder transformer. All three reuse the same blocks introduced in this lesson.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example using PyTorch's built in transformer encoder layers.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
encoder_layer = nn.TransformerEncoderLayer(d_model=32, nhead=4, dim_feedforward=128, batch_first=True)
transformer_encoder = nn.TransformerEncoder(encoder_layer, num_layers=2, enable_nested_tensor=False)
transformer_encoder.eval()

sequence = torch.rand(1, 10, 32)
with torch.no_grad():
    output = transformer_encoder(sequence)

print("Output shape:", output.shape)
print("Parameters:", sum(p.numel() for p in transformer_encoder.parameters()))

# Output shape: torch.Size([1, 10, 32])
# Parameters: 25408
```

### 7.2 Code explanation

- nn.TransformerEncoderLayer combines multi-head self-attention with a feed forward network plus residual connections layer norm and dropout.
- nn.TransformerEncoder stacks two copies of that layer. Each copy has its own weights.
- eval() turns off dropout so the output is repeatable. Use train() again before training.
- enable_nested_tensor=False avoids a warning. Nested tensors only help when a padding mask is passed.

### 7.3 Best coding practices

- Set batch_first=True so tensors are (batch length d_model).
- Pass norm_first=True to nn.TransformerEncoderLayer for the pre-LN layout when training deep stacks.
- For real projects start from a pretrained Hugging Face model instead of training from scratch.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch provides nn.Transformer nn.TransformerEncoderLayer and nn.TransformerDecoderLayer as standard building blocks.
- Hugging Face Transformers provides thousands of pretrained encoder decoder and encoder-decoder models with the same API.

### 8.2 Frameworks

JAX with Flax and Keras both provide transformer layers. Training libraries such as Megatron-LM and DeepSpeed split very large transformers across many GPUs.

### 8.3 Tools

torchinfo prints a layer by layer summary with shapes and parameter counts. Netron draws the graph of a saved model so you can see the encoder and decoder stacks.

### 8.4 When to use each

Use an encoder-only model for classification and search. Use a decoder-only model for text generation and chat. Use an encoder-decoder model when an input sequence must be mapped to a different output sequence such as translation or speech to text.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Processes sequences in parallel enabling much faster training than recurrent architectures.
- Directly relates any two positions through attention regardless of distance.

### 9.2 Drawbacks

- Self-attention's cost grows with the square of sequence length so very long inputs are expensive.
- Attention alone has no sense of order so positional information must be added.
- Generation is still one token at a time so inference speed depends on caching keys and values.

### 9.3 Trade-offs

The transformer trades some computational cost at very long sequence lengths for dramatically improved training speed and the ability to directly relate distant positions.

### 9.4 Common mistakes

- Assuming a transformer inherently understands sequence order without positional encoding covered in an upcoming lesson.
- Underestimating the memory requirements of self-attention for very long sequences.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses transformers as the default architecture for most modern language and increasingly vision tasks.

### 10.2 Optimization techniques

Start from a pretrained transformer and fine-tune it rather than training from scratch whenever possible. Training even a small model from scratch needs far more data and compute.

### 10.3 Performance recommendations

Use mixed precision (bf16) training and a fused attention kernel through F.scaled_dot_product_attention. Both are standard ways to train transformers faster on modern GPUs.

---

## 11. Real Company Usage

### 11.1 Google

Google researchers introduced the transformer in 2017. Google later released BERT (2018) and T5 (2019) and uses BERT in Search.

### 11.2 OpenAI

OpenAI's GPT series from GPT-1 in 2018 onward uses decoder-only transformers. Whisper (2022) is an encoder-decoder transformer for speech.

### 11.3 Meta

Meta's Llama family uses decoder-only transformers with pre-normalisation (RMSNorm) rotary position embeddings and SwiGLU feed forward layers.

### 11.4 Vision Transformer

The Vision Transformer (ViT 2020) from Google showed that the same encoder can classify images when an image is cut into 16 × 16 patches that act as tokens.

### 11.5 Amazon

Amazon Science released Chronos (2024) which applies a T5 encoder-decoder transformer to time series forecasting.

### 11.6 Microsoft

Microsoft's Phi small language models are decoder-only transformers. Microsoft also released Swin Transformer for vision in 2021.

### 11.7 Production architecture

Production LLMs keep the transformer layer pattern and change details such as normalisation placement position encoding and the attention variant. The overall stack of attention and feed forward layers is the same.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small transformer encoder and train it on a simple sequence classification task.

### 12.2 Step-by-step implementation

1. Build a small transformer encoder using PyTorch's built-in layers.
2. Prepare a simple sequence classification dataset.
3. Train the transformer encoder on this dataset.
4. Evaluate its accuracy and compare against a recurrent baseline from an earlier module.

### 12.3 Production-ready approach

A production-ready approach uses a pretrained transformer model fine-tuning it for the specific task rather than training from scratch.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is forgetting positional information so the model ignores word order. Another is mixing batch_first settings. A (length batch d_model) tensor passed to a layer built with batch_first=True runs without error but treats tokens as separate examples.

### 13.2 Debugging techniques

If a transformer model seems insensitive to word or element order verify positional encoding is correctly included.

### 13.3 Monitoring

Monitor memory usage carefully with long sequences given the quadratic cost of self-attention covered in an earlier module.

### 13.4 Logging

Log model configuration including number of layers and attention heads when documenting a transformer-based architecture.

### 13.5 Security

The architecture adds no special risk. Risks come from what the model is trained on and how its outputs are used.

### 13.6 Cost optimization

Managing sequence length carefully helps control the quadratic computational cost associated with self-attention in transformers.

---

## 14. Summary

### 14.1 Key takeaways

- The transformer processes entire sequences in parallel using attention rather than step by step.
- It consists of an encoder and a decoder both covered in upcoming lessons.
- It is the foundational architecture behind most modern large language and vision models.

### 14.2 Important points to remember

- The transformer requires positional encoding since attention alone lacks order awareness.
- Its parallel processing enables much faster training than recurrent architectures.
- The next lesson covers the encoder the first half responsible for understanding input.

### 14.3 Quick revision

The transformer processes entire sequences in parallel using attention consisting of an encoder and decoder forming the foundation of modern language and vision models. The next lesson covers the encoder the first half of the transformer responsible for reading and understanding the input.

