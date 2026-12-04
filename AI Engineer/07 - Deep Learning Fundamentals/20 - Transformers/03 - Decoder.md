# Decoder

*AI Engineer › Deep Learning Fundamentals › Transformers* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/decoder

The previous lesson covered the encoder which builds a context-aware vector for every input token. The decoder is the second half of the transformer. It uses those vectors to write the output one token at a time.

![Previously generated tokens processed through masked self attention cross attention and feed forward layers to generate the next token](../images/decoder/1785843843496-497025206.png)

*This is exactly what the decoder does: it generates output one token at a time using both its own past output and the encoder's representation.*

---

## 1. Introduction

### 1.1 What is it?

The decoder is the part of the transformer that generates an output sequence. At every step it looks at two things: the tokens it has already generated and the encoder output for the input. It then predicts a probability for every word in the vocabulary as the next token.

### 1.2 Why does it exist?

Understanding an input is not enough for tasks like translation or summarisation or speech-to-text. Something must write a new sequence that can have a different length from the input. The decoder does this. It writes the output left to right and each new token can depend on everything written before it and on the whole input.

### 1.3 Why should you learn it?

Almost every text generation model today is built from decoder layers. Encoder-decoder models like T5 and Whisper use the full decoder described here. Decoder-only models like GPT and Llama covered in the next module keep the decoder and drop cross attention. Knowing how a decoder layer works explains why generation is sequential and why causal masking matters.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a translator converting a Hindi letter into English. While writing each English word they glance back at the English they have already written so the sentence stays grammatical. They also look at the Hindi original so the meaning stays faithful. The decoder does exactly this. Masked self-attention is the glance at its own output and cross attention is the look at the source.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A government services portal wants to publish every circular in English and Hindi and Marathi. Keyword lookups cannot translate. The team needs a model that reads the English circular and writes a fluent sentence in another language of a different length and word order. The encoder reads the circular and the decoder writes the translation token by token.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> An encoder gives one vector per input position. It cannot decide how long the output should be or produce tokens in order. The decoder adds the missing pieces: a causal mask so each step only sees the past and a cross attention link to the input and a final linear layer with softmax that turns each vector into next-token probabilities.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Decoder | The transformer component that generates output using masked self-attention and cross attention |
| Decoder layer | One block of masked self-attention then cross attention then a feed forward network each followed by Add and Norm |
| Autoregressive generation | Generating output one token at a time and feeding each new token back in as input for the next step |
| Memory | The final encoder output that every decoder layer reads through cross attention |
| Causal mask | A mask that stops position i from attending to positions after i |
| Teacher forcing | Training trick covered in the Sequence Models module where the true previous tokens are fed in instead of the model predictions |
| Start token | A special token such as BOS that the decoder receives as its first input before any output exists |

### 3.2 Fundamental principles

A decoder layer has three sublayers. Masked self-attention looks at the output generated so far. Cross attention covered in the previous module uses the decoder vectors as queries and the encoder output as keys and values. A feed forward network then processes each position. Each sublayer is wrapped with a residual connection and layer normalization. The original transformer stacked 6 such layers. On top of the last layer a linear layer maps each vector to vocabulary size and softmax gives next-token probabilities.

![Self-attention looking at what has been generated so far cross attention looking at the encoder's representations and both feeding into the decoder's understanding at each step](../images/decoder/1785772097137-795468901.png)

*This combination of two different attention types is exactly what distinguishes a decoder layer from the simpler encoder layer covered in the previous lesson.*

### 3.3 Important components

- Masked self-attention covered in the previous module attending only over the output generated so far.
- Cross attention covered in the previous module attending over the encoder output from the previous lesson.
- A feed forward network covered later in this module applied to each position independently.
- Causal masking covered in an upcoming lesson preventing each position from seeing later positions.
- A final linear layer plus softmax that turns each decoder vector into a probability for every token in the vocabulary.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start with the BOS token. Embed it and add positional information.
> - Apply masked self-attention so each position sees only itself and earlier positions. Add and Norm.
> - Apply cross attention over the encoder output so each position can pull in the relevant parts of the input. Add and Norm.
> - Pass each position through the feed forward network. Add and Norm.
> - Repeat through all N decoder layers then project the last position to vocabulary scores.
> - Pick the next token with greedy choice or sampling or beam search. Append it to the output and repeat until an end token or a length limit.

### 4.2 Internal processing

For a decoder input y and encoder output memory each layer computes:

```python
h1 = LayerNorm(y + MaskedSelfAttention(y))
h2 = LayerNorm(h1 + CrossAttention(query=h1, key=memory, value=memory))
out = LayerNorm(h2 + FeedForward(h2))
```

The self-attention matrix is square: output length by output length. The cross attention matrix is output length by input length because every output position scores every input position. This is how a 5 token English output can attend to an 8 token Hindi input.

### 4.3 Data flow

During training the whole target sentence shifted right by one position is fed in at once. The causal mask keeps each position honest so all positions are trained in parallel. During inference there is no target. The decoder runs once per new token and each run feeds the tokens generated so far back in.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The decoder generates one token of the output and feeds it back in as context for the next token. It repeats until the full output is complete.

![Generating one element of the output feeding it back in as context for the next element and repeating until the full output is complete](../images/decoder/1785772098535-321886532.png)

*This step-by-step generation process is called autoregressive generation and it is exactly how the decoder produces a complete output sequence.*

### 5.2 Component interaction

- The decoder reads the encoder output from the previous lesson through cross attention covered in the previous module.
- It relies on causal masking covered in an upcoming lesson to stop each position from looking ahead.
- Decoder-only models covered in the next module use only masked self-attention and the feed forward network with no encoder and no cross attention.

### 5.3 Scalability considerations

Training is parallel across positions thanks to teacher forcing and the causal mask. Inference is sequential: generating 200 tokens means 200 forward passes. Production systems use a KV cache to store the keys and values of earlier tokens so each new step only computes attention for the newest token. Cost per step still grows with the length of the context.

### 5.4 Where it fits in production

Full encoder-decoder decoders run in translation and speech-to-text and summarisation systems. Decoder-only variants power chat assistants and code assistants. In both cases the serving stack is built around making the sequential decoding loop fast.

---

## 6. Examples

### 6.1 Beginner example

Build one decoder layer by hand from its three sublayers. The printed self-attention weights show the causal mask at work: every value above the diagonal is zero.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
d_model, n_heads = 16, 4
memory = torch.randn(1, 6, d_model)
y = torch.randn(1, 4, d_model)

self_attn = nn.MultiheadAttention(d_model, n_heads, batch_first=True)
cross_attn = nn.MultiheadAttention(d_model, n_heads, batch_first=True)
ffn = nn.Sequential(nn.Linear(d_model, 64), nn.ReLU(), nn.Linear(64, d_model))
norm1, norm2, norm3 = nn.LayerNorm(d_model), nn.LayerNorm(d_model), nn.LayerNorm(d_model)

causal = torch.triu(torch.ones(4, 4, dtype=torch.bool), diagonal=1)
a, self_w = self_attn(y, y, y, attn_mask=causal)
h1 = norm1(y + a)
c, cross_w = cross_attn(h1, memory, memory)
h2 = norm2(h1 + c)
out = norm3(h2 + ffn(h2))

print("self-attention weights:")
print(self_w[0].detach().round(decimals=2))
print("cross-attention weights shape:", tuple(cross_w.shape))
print("output shape:", tuple(out.shape))
```

Output:

```text
self-attention weights:
tensor([[1.0000, 0.0000, 0.0000, 0.0000],
        [0.3500, 0.6500, 0.0000, 0.0000],
        [0.3000, 0.3200, 0.3700, 0.0000],
        [0.2800, 0.2500, 0.2500, 0.2200]])
cross-attention weights shape: (1, 4, 6)
output shape: (1, 4, 16)
```

Position 0 can only attend to itself so its weight is 1. The cross attention weights are 4 by 6 because each of the 4 output positions scores all 6 encoder positions.

### 6.2 Intermediate example

Train a tiny encoder-decoder transformer to reverse a sequence of 6 digits. Training uses teacher forcing: the decoder input is the target shifted right with a start token in front. Generation then runs the greedy autoregressive loop. This takes about 15 seconds on a laptop CPU.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
VOCAB, BOS, D, LEN = 12, 0, 64, 6

class Seq2Seq(nn.Module):
    def __init__(self):
        super().__init__()
        self.embed = nn.Embedding(VOCAB, D)
        self.pos = nn.Embedding(LEN + 1, D)
        self.model = nn.Transformer(D, 4, 2, 2, 128, dropout=0.0, batch_first=True)
        self.out = nn.Linear(D, VOCAB)

    def emb(self, ids):
        return self.embed(ids) + self.pos(torch.arange(ids.size(1)))

    def forward(self, src, tgt_in):
        mask = nn.Transformer.generate_square_subsequent_mask(tgt_in.size(1))
        h = self.model(self.emb(src), self.emb(tgt_in), tgt_mask=mask, tgt_is_causal=True)
        return self.out(h)

def batch(n):
    src = torch.randint(1, VOCAB, (n, LEN))
    tgt = src.flip(1)
    tgt_in = torch.cat([torch.full((n, 1), BOS), tgt[:, :-1]], dim=1)
    return src, tgt_in, tgt

model = Seq2Seq()
opt = torch.optim.AdamW(model.parameters(), lr=1e-3)
for step in range(1500):
    src, tgt_in, tgt = batch(64)
    loss = nn.functional.cross_entropy(model(src, tgt_in).reshape(-1, VOCAB), tgt.reshape(-1))
    opt.zero_grad()
    loss.backward()
    opt.step()

model.eval()
src = torch.tensor([[3, 9, 1, 7, 5, 2]])
generated = torch.tensor([[BOS]])
with torch.no_grad():
    for _ in range(LEN):
        next_id = model(src, generated)[:, -1].argmax(-1, keepdim=True)
        generated = torch.cat([generated, next_id], dim=1)
print("source:   ", src[0].tolist())
print("generated:", generated[0, 1:].tolist())
```

Output:

```text
source:    [3, 9, 1, 7, 5, 2]
generated: [2, 5, 7, 1, 9, 3]
```

The loop calls the model once per output token and appends the most likely token each time. That is autoregressive generation in its simplest form.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Machine translation and speech recognition use full encoder-decoder transformers. OpenAI Whisper is one public example: its encoder reads 30 seconds of audio and its decoder writes the transcript token by token. Chat assistants use decoder-only stacks covered in the next module with the same masked self-attention and autoregressive loop.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example using the PyTorch transformer decoder. It passes the causal mask explicitly and proves that the mask works: changing the last target position leaves the outputs for earlier positions untouched.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
layer = nn.TransformerDecoderLayer(
    d_model=32, nhead=4, dim_feedforward=128, dropout=0.0, batch_first=True
)
decoder = nn.TransformerDecoder(layer, num_layers=2)
decoder.eval()

memory = torch.randn(1, 8, 32)
target = torch.randn(1, 5, 32)
causal = nn.Transformer.generate_square_subsequent_mask(5)
print(causal)

with torch.no_grad():
    out = decoder(target, memory, tgt_mask=causal, tgt_is_causal=True)
print("Decoder output shape:", out.shape)

edited = target.clone()
edited[0, 4] = torch.randn(32)
with torch.no_grad():
    out2 = decoder(edited, memory, tgt_mask=causal, tgt_is_causal=True)
print("Positions 0 to 3 unchanged:", torch.allclose(out[0, :4], out2[0, :4], atol=1e-6))
print("Position 4 changed:", not torch.allclose(out[0, 4], out2[0, 4]))
```

Output:

```text
tensor([[0., -inf, -inf, -inf, -inf],
        [0., 0., -inf, -inf, -inf],
        [0., 0., 0., -inf, -inf],
        [0., 0., 0., 0., -inf],
        [0., 0., 0., 0., 0.]])
Decoder output shape: torch.Size([1, 5, 32])
Positions 0 to 3 unchanged: True
Position 4 changed: True
```

### 7.2 Code explanation

- memory is the encoder output for 8 source tokens and target holds the embeddings of the 5 output tokens so far.
- generate_square_subsequent_mask builds the causal mask. -inf above the diagonal becomes a weight of 0 after softmax.
- nn.TransformerDecoder does not add a causal mask by itself. Without tgt_mask every position can see the future and training results become misleading.
- tgt_is_causal=True is a hint that lets PyTorch use a faster causal attention kernel. It must match the mask you pass.
- Editing position 4 changes only position 4 because no earlier position is allowed to look at it.

### 7.3 Best coding practices

- Use a pretrained encoder-decoder or decoder-only model for real generation tasks and fine-tune it rather than training from scratch.
- Always pass tgt_mask during training and check it with a test like the one above.
- Shift the target right by one and put a start token in front for the decoder input. Compute the loss against the unshifted target.
- Call model.eval() and use torch.no_grad() in the generation loop.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing nn.TransformerDecoderLayer and nn.TransformerDecoder and the full nn.Transformer.
- Hugging Face Transformers providing pretrained encoder-decoder models such as T5 and BART and Whisper and the generate() method for decoding.
- Serving engines such as vLLM and Hugging Face Text Generation Inference which speed up the decoding loop with KV caching and batching.

### 8.2 Frameworks

Hugging Face Transformers handles greedy decoding and sampling and beam search through model.generate() so most teams never write the loop themselves outside of learning.

### 8.3 Tools

BertViz can display cross attention between source and target tokens which is a quick way to see which input word the decoder looked at when writing each output word.

### 8.4 When to use each

Use a full encoder-decoder model when the output is tightly tied to a separate input such as translation or transcription. Use a decoder-only model covered in the next module for open-ended generation and chat.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Generates variable length output that can differ from the input length and word order.
- Cross attention lets every output token look at the most relevant parts of the input.
- Training is parallel across positions thanks to teacher forcing and the causal mask.

### 9.2 Drawbacks

- Generation is sequential at inference time with one forward pass per output token.
- Needs a correct causal mask to train properly.
- Errors can compound because each new token depends on earlier generated tokens.

### 9.3 Trade-offs

The decoder accepts slow sequential inference in exchange for fluent output that stays consistent with itself and with the input. KV caching and smaller models and shorter outputs are the usual ways to win back speed.

### 9.4 Common mistakes

- Forgetting tgt_mask so the decoder sees future tokens during training.
- Feeding the unshifted target as decoder input so the model just copies the answer.
- Confusing the roles of self-attention over the output and cross attention over the input.
- Not setting a maximum output length so generation runs on forever when no end token appears.

---

## 10. Best Practices

### 10.1 Industry standards

The standard practice is to fine-tune a pretrained encoder-decoder or decoder-only model and to use the library generate() method with a fixed maximum number of new tokens.

### 10.2 Optimization techniques

Train with teacher forcing covered in the Sequence Models module for fast and stable training. At inference use KV caching and batch several requests together.

### 10.3 Performance recommendations

Consider decoder-only models covered in the next module for pure generation tasks that do not need a separate input to encode.

---

## 11. Real Company Usage

### 11.1 Google

The original transformer paper Attention Is All You Need came from Google researchers and used a full encoder-decoder for English to German and English to French translation. Google later released T5 which is also an encoder-decoder model.

### 11.2 OpenAI

OpenAI GPT models are decoder-only transformers. OpenAI Whisper is an open source encoder-decoder speech model whose decoder writes transcripts and translations.

### 11.3 Meta

Meta AI released the NLLB-200 translation model which is an encoder-decoder transformer covering 200 languages including many Indian languages. Meta Llama models are decoder-only.

### 11.4 AI4Bharat

AI4Bharat at IIT Madras released IndicTrans2 which is an open source encoder-decoder transformer for translation between English and all 22 scheduled Indian languages.

### 11.5 Amazon

Amazon Bedrock hosts generative foundation models such as Amazon Nova and Meta Llama for text generation. Llama is a published decoder-only transformer.

### 11.6 Microsoft

Microsoft Research released the Phi family of small decoder-only language models. Microsoft Translator uses the open source Marian NMT toolkit which trains encoder-decoder transformer translation models.

### 11.7 Production architecture

In production a decoder is wrapped in a serving engine that keeps a KV cache per request and batches many requests together and streams tokens to the user as they are generated.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small encoder-decoder transformer that reverses or sorts sequences of digits and then decodes with a greedy loop as in the intermediate example.

### 12.2 Step-by-step implementation

- Build an encoder with nn.TransformerEncoder as in the previous lesson.
- Build a decoder with nn.TransformerDecoder and pass a causal tgt_mask.
- Train with teacher forcing by shifting the target right and adding a start token.
- Generate autoregressively with a greedy loop and measure exact match accuracy on held-out sequences.
- Try beam search and compare accuracy and speed.

### 12.3 Production-ready approach

A production-ready approach fine-tunes a pretrained model such as T5 or IndicTrans2 and serves it with batching and a maximum output length.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is forgetting the causal mask. Training loss drops very fast because the decoder copies the next token from its input. At generation time the model then produces garbage because the future is no longer available.

### 13.2 Debugging techniques

If training loss is suspiciously low but generated text is poor check the mask with the test from section 7.1. Also check that the decoder input is shifted right and that the loss uses the unshifted target.

### 13.3 Monitoring

Monitor generation quality with task metrics like BLEU or chrF for translation and word error rate for speech. Training loss under teacher forcing can look better than real generation.

### 13.4 Logging

Log inputs and generated outputs and the number of generated tokens and the decoding settings for each request.

### 13.5 Security

Generated text can contain harmful or wrong content. Filter outputs before showing them to users and cap the number of new tokens so one request cannot run forever.

### 13.6 Cost optimization

Generation cost grows with output length so set a sensible maximum number of new tokens. KV caching avoids recomputing past tokens at every step.

---

## 14. Summary

### 14.1 Key takeaways

- A decoder layer is masked self-attention then cross attention then a feed forward network each with Add and Norm.
- It generates output autoregressively one token at a time.
- The causal mask is what makes parallel training with teacher forcing correct.

### 14.2 Important points to remember

- Self-attention looks at the output so far while cross attention looks at the input.
- Generation is sequential at inference and the KV cache makes each step cheaper.
- The next lesson covers positional encoding which gives the transformer a sense of word order that attention alone lacks.

### 14.3 Quick revision

The decoder generates output autoregressively. It combines masked self-attention over its own previous outputs with cross attention over the encoder output and a feed forward network. The next lesson covers positional encoding which gives the transformer the sense of order that attention alone does not provide.

