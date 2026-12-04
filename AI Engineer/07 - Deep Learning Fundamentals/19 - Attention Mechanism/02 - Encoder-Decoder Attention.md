# Encoder-Decoder Attention

*AI Engineer › Deep Learning Fundamentals › Attention Mechanism* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/encoder-decoder-attention

The previous lesson explained why attention was needed. Encoder-decoder attention is the first concrete form of the idea. It lets the decoder look at every encoder output at every decoding step.

![A decoder at one step attending over all encoder outputs focusing on the most relevant ones](../images/encoder-decoder-attention/1785843784154-176918754.png)

*This is exactly what encoder decoder attention does: it lets the decoder focus on the most relevant parts of the encoder's output at each step.*

---

## 1. Introduction

### 1.1 What is it?

Encoder-decoder attention connects each decoding step to all encoder outputs. At step t the decoder state is compared with every encoder output h_1 to h_n to get scores e_(t,j). Softmax turns them into weights α_(t,j) that add up to 1. The context vector for this step is c_t = Σ_j α_(t,j) h_j. The decoder then uses c_t together with its own state to predict the next word.

### 1.2 Why does it exist?

Bahdanau and colleagues introduced this design in 2014 for machine translation. Their encoder was a bidirectional RNN so each h_j described the word at position j with context from both sides. Their decoder used its previous state to score every h_j with a small neural network. Luong and colleagues in 2015 simplified the scoring and used the current decoder state with a dot product or a learned matrix.

### 1.3 Why should you learn it?

Encoder-decoder attention is the version that first proved attention works in practice. The same pattern survives in the Transformer as cross-attention which you will meet later in this module. Models such as T5 and Whisper use it today.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A student translating a paragraph from Marathi to English writes one English word at a time. For each word she glances back at the exact Marathi words that matter. Her eyes move around the source sentence as she writes. Encoder-decoder attention gives the decoder the same moving glance over the encoder outputs.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team builds an English to Hindi translation system. English puts the verb before the object while Hindi usually puts it at the end. Their plain encoder-decoder model often drops or repeats words in long sentences. With encoder-decoder attention the decoder can reach the English verb when it is time to write the Hindi verb at the end of the sentence.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without encoder-decoder attention the decoder has no direct way to focus on the specific source words it needs at each step. It must rely on one summary vector built before decoding even started.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Encoder-decoder attention | Attention from each decoder step over all encoder outputs |
| Alignment score e_(t,j) | Raw relevance of encoder position j to decoder step t |
| Attention distribution α_(t,·) | The softmax of the scores at one decoder step which adds up to 1 |
| Context vector c_t | Weighted average of encoder outputs for decoder step t |
| Padding mask | A boolean mask that marks padded encoder positions so they get zero weight |

### 3.2 Fundamental principles

The encoder produces an output for every input position. At every decoding step the decoder attends over all of them. The scores change at each step because the decoder state changes so the focus moves along the source as the output is written.

![The encoder producing an output for every input position the decoder attending over all of these encoder outputs at every step and this being exactly where encoder-decoder attention fits in](../images/encoder-decoder-attention/1785771173585-610210008.png)

*This connection between every decoder step and every encoder output is the defining structural feature of encoder-decoder attention.*

### 3.3 Important components

- All encoder outputs are kept during decoding instead of only the last state.
- The decoder state at each step is used to score every encoder output.
- Attention weights decide how strongly the decoder focuses on each encoder position at this step.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Run the encoder over the whole input and keep every position's output.
> - At each decoding step score the current decoder state against every encoder output.
> - Set the scores of padded positions to minus infinity and apply softmax to get weights.
> - Take the weighted average of the encoder outputs to get the context vector c_t.
> - Combine c_t with the decoder state to predict the next token and move to the next step.

### 4.2 Internal processing

Internally the weights are recomputed at every decoding step. In the Luong style the decoder first updates its state h_t and then computes c_t from it. The two are combined as h̃_t = tanh(W_c [c_t ; h_t]) and h̃_t is used to predict the word. In the Bahdanau style the previous state s_(t−1) is used to compute c_t and c_t is fed into the decoder RNN update.

### 4.3 Data flow

Encoder outputs stay fixed during decoding. At every step the current decoder state flows into the scoring step and the resulting context flows into the prediction.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

When the decoder writes a word that belongs to a source word far back in the sentence it can attend to that source word directly. Distance in the sentence no longer matters for this lookup.

![Translating a later word in the output sentence the decoder attending most strongly to the corresponding source word and this happening even if it appeared early in the original sentence](../images/encoder-decoder-attention/1785771174974-909827076.png)

*This ability to reach back to any relevant position regardless of distance is exactly what solves the long-range information loss problem described in the previous lesson.*

### 5.2 Component interaction

- Encoder-decoder attention is the first concrete form of the attention idea from the previous lesson.
- The query key value lesson next gives the general vocabulary for it. The decoder state is the query and the encoder outputs serve as keys and values.
- It builds on the encoder-decoder architecture from the Sequence Models module.

### 5.3 Scalability considerations

For a source of length n and a target of length m the decoder computes n scores at each of m steps so the cost grows as n × m. In Transformers the same cross-attention runs for all target positions at once during training which suits GPUs well.

### 5.4 Where it fits in production

Encoder-decoder attention was the standard in neural translation systems from about 2015. Today it lives on as cross-attention inside encoder-decoder Transformers such as T5 and Whisper.

---

## 6. Examples

### 6.1 Beginner example

Take three encoder outputs with two numbers each and one decoder state. Score each encoder output with a dot product.

```python
import torch
import torch.nn.functional as F

encoder_outputs = torch.tensor([
    [1.0, 0.0],
    [0.0, 1.0],
    [1.0, 1.0],
])
decoder_state = torch.tensor([2.0, 0.0])

scores = encoder_outputs @ decoder_state
weights = F.softmax(scores, dim=0)
context = weights @ encoder_outputs

print("scores :", scores.tolist())
print("weights:", [round(w, 3) for w in weights.tolist()])
print("context:", [round(c, 3) for c in context.tolist()])
```

```text
scores : [2.0, 0.0, 2.0]
weights: [0.468, 0.063, 0.468]
context: [0.937, 0.532]
```

The decoder state [2, 0] matches positions 0 and 2 equally so they share most of the weight. Each gets e² / (2e² + 1) ≈ 0.468. The context is 0.468 × [1, 0] + 0.063 × [0, 1] + 0.468 × [1, 1] which gives [0.937, 0.532].

### 6.2 Intermediate example

Real batches contain sentences of different lengths padded to the same size. Padded positions must get zero weight or the decoder will attend to meaningless vectors. Here the second sentence has only 3 real tokens.

```python
import torch
import torch.nn.functional as F

torch.manual_seed(0)
batch, src_len, hidden = 2, 5, 8
encoder_outputs = torch.randn(batch, src_len, hidden)
lengths = torch.tensor([5, 3])
pad_mask = torch.arange(src_len)[None, :] >= lengths[:, None]

decoder_state = torch.randn(batch, hidden)
scores = torch.bmm(encoder_outputs, decoder_state.unsqueeze(2)).squeeze(2)
scores = scores.masked_fill(pad_mask, float("-inf"))
weights = F.softmax(scores, dim=1)

print("padding mask:")
print(pad_mask.int())
print("weights:")
print(weights.round(decimals=3))
```

```text
padding mask:
tensor([[0, 0, 0, 0, 0],
        [0, 0, 0, 1, 1]], dtype=torch.int32)
weights:
tensor([[0.0340, 0.0630, 0.0980, 0.2580, 0.5470],
        [0.0400, 0.3170, 0.6430, 0.0000, 0.0000]])
```

Setting the masked scores to minus infinity makes softmax give them exactly 0. The weights of the second sentence still add up to 1 across its three real tokens.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Bahdanau and colleagues showed that their attention model kept its translation quality on long English to French sentences where the plain encoder-decoder model dropped sharply. Their alignment heatmaps also showed the model correctly reordering phrases such as European Economic Area into the French zone économique européenne.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of one Luong style attention decoder step with PyTorch. It runs three steps with a padding mask. The previous token embedding y_prev is random here to keep the code short. In a real model it is the embedding of the previous target word.

```python
import torch
import torch.nn as nn
import torch.nn.functional as F

class AttentionDecoderStep(nn.Module):
    def __init__(self, emb_size, hidden_size, vocab_size):
        super().__init__()
        self.gru = nn.GRUCell(emb_size, hidden_size)
        self.combine = nn.Linear(2 * hidden_size, hidden_size)
        self.out = nn.Linear(hidden_size, vocab_size)

    def forward(self, y_prev, h_prev, encoder_outputs, pad_mask):
        h = self.gru(y_prev, h_prev)
        scores = torch.bmm(encoder_outputs, h.unsqueeze(2)).squeeze(2)
        scores = scores.masked_fill(pad_mask, float("-inf"))
        weights = F.softmax(scores, dim=1)
        context = torch.bmm(weights.unsqueeze(1), encoder_outputs).squeeze(1)
        attentional = torch.tanh(self.combine(torch.cat([context, h], dim=1)))
        return self.out(attentional), h, weights

torch.manual_seed(0)
batch, src_len, emb, hidden, vocab = 2, 6, 12, 16, 50
encoder = nn.GRU(emb, hidden, batch_first=True)
step = AttentionDecoderStep(emb, hidden, vocab)

source = torch.randn(batch, src_len, emb)
encoder_outputs, h_n = encoder(source)
pad_mask = torch.tensor([[False] * 6, [False] * 4 + [True] * 2])

h = h_n[0]
y_prev = torch.zeros(batch, emb)
for t in range(3):
    logits, h, weights = step(y_prev, h, encoder_outputs, pad_mask)
    y_prev = torch.randn(batch, emb)
    print(f"step {t}: logits {tuple(logits.shape)}, weight on padding = {weights[1, 4:].sum().item():.1f}")
```

```text
step 0: logits (2, 50), weight on padding = 0.0
step 1: logits (2, 50), weight on padding = 0.0
step 2: logits (2, 50), weight on padding = 0.0
```

### 7.2 Code explanation

- self.gru updates the decoder state h from the previous token and the previous state.
- scores is a dot product between h and every encoder output and masked_fill gives padded positions zero weight after softmax.
- context is the weighted average of encoder outputs and self.combine mixes it with h into the attentional state used for prediction.
- In real code run the encoder with nn.utils.rnn.pack_padded_sequence so its final state also ignores padding.

### 7.3 Best coding practices

- Always pass a padding mask when batches contain sentences of different lengths.
- Plot attention heatmaps during development to confirm the model aligns input and output sensibly.
- For new projects use a library encoder-decoder Transformer whose cross-attention already handles masks.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch and Keras provide the building blocks such as bmm and softmax and nn.MultiheadAttention.
- OpenNMT and Fairseq are open source translation toolkits with encoder-decoder attention built in.
- Hugging Face Transformers provides pretrained encoder-decoder models such as T5 and MarianMT.

### 8.2 Frameworks

Most sequence to sequence toolkits expose the attention type as a setting such as dot or general or additive scoring.

### 8.3 Tools

Attention heatmaps of source words against target words are the standard way to inspect alignment. Matplotlib imshow with word labels on both axes is enough.

### 8.4 When to use each

Use encoder-decoder attention whenever a model maps one sequence to another such as translation or summarisation or speech to text. Choose an encoder-decoder Transformer for most new work.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Removes the context vector bottleneck in sequence to sequence tasks.
- Gives interpretable alignment between input and output positions.
- Gives each output step a short gradient path to every input position.

### 9.2 Drawbacks

- Adds cost that grows with source length times target length.
- With RNN encoders and decoders the steps still run one after another which limits speed on GPUs.

### 9.3 Trade-offs

Encoder-decoder attention trades some extra computation for much better sequence to sequence quality especially on long inputs.

### 9.4 Common mistakes

- Forgetting the padding mask so the decoder attends to padding tokens.
- Applying softmax over the batch or hidden dimension instead of the source positions.
- Assuming attention weights always match human word alignment. Learned patterns can be spread out or shifted by one position.

---

## 10. Best Practices

### 10.1 Industry standards

Encoder-decoder attention or its Transformer form cross-attention is a default part of every modern sequence to sequence model.

### 10.2 Optimization techniques

Check alignment heatmaps on a few known sentence pairs during development. A diagonal band with sensible jumps for reordered phrases is a good sign.

### 10.3 Performance recommendations

The original design is now mostly replaced by multi head cross-attention in Transformers which you will meet later in this module. It is faster to train because all target positions are processed in parallel.

---

## 11. Real Company Usage

### 11.1 Google

Google's Neural Machine Translation system from 2016 connected the bottom decoder layer to the top encoder layer with an attention module as described in the GNMT paper.

### 11.2 OpenAI

OpenAI's Whisper speech recognition model released in 2022 is an encoder-decoder Transformer. Its text decoder uses cross-attention over the audio encoder outputs which is the Transformer form of this lesson's idea.

### 11.3 Meta

Facebook's 2017 move to neural machine translation used LSTM sequence to sequence models with attention. Its open source Fairseq toolkit includes attention based translation models.

### 11.4 Harvard NLP and SYSTRAN

OpenNMT was released in 2017 by the Harvard NLP group and SYSTRAN as an open source neural translation toolkit. Its standard RNN models use encoder-decoder attention.

### 11.5 Amazon

Amazon's open source Sockeye toolkit started with attention based RNN translation models and later added Transformer models.

### 11.6 Microsoft

Microsoft researchers reported human parity on Chinese to English news translation in 2018 with Transformer encoder-decoder systems that rely on cross-attention.

### 11.7 Production architecture

Encoder-decoder attention was the standard production design of neural translation from about 2015 until Transformers with multi head cross-attention took over.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small translation-style model with encoder-decoder attention and visualize its learned alignment between source and target words.

### 12.2 Step-by-step implementation

1. Build a small encoder-decoder model with attention for a toy task such as converting dates like 12 March 2024 into 2024-03-12.
2. Train the model on a few thousand generated pairs.
3. Collect attention weights for several test examples.
4. Plot them as heatmaps with source characters on one axis and target characters on the other.

### 12.3 Production-ready approach

A production-ready approach uses an established encoder-decoder Transformer from a library and fine-tunes it rather than building attention from scratch.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is not masking padded positions in variable length batches. Attention then gives weight to meaningless padding vectors.

### 13.2 Debugging techniques

If attention weights look scattered check the padding mask first and then check that softmax runs over the source dimension.

### 13.3 Monitoring

Track translation quality metrics such as BLEU or chrF along with a few attention heatmaps to catch alignment problems early.

### 13.4 Logging

Log attention weights for a fixed set of sample sentences so changes between model versions are easy to compare.

### 13.5 Security

Encoder-decoder attention has no special security risks of its own. Normal input validation such as limiting input length still applies.

### 13.6 Cost optimization

Cost grows with source length times target length. Capping the maximum lengths and sorting batches by length to reduce padding both cut compute.

---

## 14. Summary

### 14.1 Key takeaways

- Encoder-decoder attention lets the decoder attend over every encoder output at every step.
- It was the first practical form of attention introduced by Bahdanau and colleagues in 2014.
- It improved sequence to sequence quality most on long sentences.

### 14.2 Important points to remember

- Attention weights are recomputed at every decoding step.
- Padded positions must be masked so they get zero weight.
- The next lesson covers query key value which is the general vocabulary for every attention mechanism.

### 14.3 Quick revision

Encoder-decoder attention lets the decoder attend over every encoder output and build a new context vector at each step which removes the context vector bottleneck. The next lesson covers query key value which is the general vocabulary used to describe this and every other attention mechanism in this module.

