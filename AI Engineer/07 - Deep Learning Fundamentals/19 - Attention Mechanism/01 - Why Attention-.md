# Why Attention?

*AI Engineer › Deep Learning Fundamentals › Attention Mechanism* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/why-attention

The previous module covered LSTM and GRU. When these cells are used in the encoder-decoder architecture from the Sequence Models module the whole input is still squeezed into one fixed size context vector before the decoder sees it. This module covers attention which removes that single vector bottleneck.

![A single fixed size encoding bottleneck compared with a decoder that can look back at every encoder state through attention](../images/why-attention/1785843782098-710219442.png)

*This is exactly why attention was introduced: to remove the bottleneck of squeezing an entire sequence into one fixed size representation.*

---

## 1. Introduction

### 1.1 What is it?

Attention is a mechanism that lets a model look back at every position of its input directly instead of relying on one fixed size summary. At each output step the model scores how relevant each input position is and turns the scores into weights that add up to 1. It then takes a weighted average of the input positions. That average is a fresh context vector made for this step.

### 1.2 Why does it exist?

In a plain encoder-decoder model the encoder's last hidden state is the only thing the decoder gets. A 5 word sentence and a 50 word sentence must both fit into the same few hundred numbers. Cho and colleagues showed in 2014 that the translation quality of such models drops sharply as sentences get longer. Bahdanau and colleagues proposed attention in 2014 so the decoder could look at all encoder states and the drop on long sentences largely went away.

### 1.3 Why should you learn it?

Attention is one of the most important ideas in modern deep learning. Self-attention later in this module and the Transformer in the next module are built entirely on it and so is every large language model you will use in this course. Understanding why it was needed makes the rest of this module much easier to follow.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> An interpreter at a conference listens to a long speech and must translate it. If she has to memorise the whole speech first and translate from memory she will lose details. If she has the written speech in front of her she can glance back at the exact sentence she is translating. Attention gives the decoder that written copy.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team builds a Hindi to English translation model with the encoder-decoder architecture from the Sequence Models module. Short sentences translate well but long legal sentences come out with missing clauses. The single context vector cannot hold every detail of a 40 word sentence. Adding attention lets the decoder fetch the right source words at each step and the long sentences improve the most.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without attention sequence to sequence models stay limited by how much one context vector can hold. Making the vector bigger helps only a little because the encoder still has to decide in advance what to keep without knowing what the decoder will need.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Attention | A mechanism that builds a fresh weighted summary of all input positions for each output step |
| Context vector bottleneck | The limit of compressing an entire sequence into one fixed size vector |
| Alignment scores | Raw relevance scores between the current decoder state and each encoder position |
| Attention weights | The scores after softmax so they are positive and add up to 1 |
| Context vector (attention) | The weighted average of encoder outputs for one decoder step |

### 3.2 Fundamental principles

The encoder compresses a whole sequence into one vector. For long sequences that vector cannot hold everything important and information from the early part of the input tends to get lost. Attention keeps every encoder output and lets the decoder decide at each step which ones it needs.

![The encoder compressing an entire long sequence into one vector this one vector being unable to hold everything important for long sequences and information from early parts of the input getting lost](../images/why-attention/1785770593386-223350723.png)

*This exact bottleneck problem inherited from the encoder-decoder architecture covered in an earlier module is what attention was specifically invented to solve.*

### 3.3 Important components

- All encoder outputs are kept instead of only the last hidden state.
- Attention weights say how much focus each input position gets at the current decoding step.
- The context vector is rebuilt at every step from those weights.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Keep all of the encoder's outputs and not just the final hidden state.
> - At each decoding step score how relevant each encoder position is to the current decoder state.
> - Apply softmax to turn the scores into weights that add up to 1.
> - Take the weighted average of the encoder outputs to get a step specific context vector.
> - Use this context vector with the decoder state to produce the current output.

### 4.2 Internal processing

Internally attention computes a new weighted combination of all encoder outputs at every decoding step. How the scores are computed is a design choice. The next lessons cover dot product scoring and the additive scoring used by Bahdanau and colleagues.

### 4.3 Data flow

All encoder outputs remain available during decoding. The current decoder state flows into the scoring step and the resulting weights decide how much each encoder output contributes to this step's context.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Instead of one fixed summary attention lets the decoder look back at every encoder position directly choosing freshly at every step what matters most.

![Instead of one fixed summary letting the decoder look back at every encoder position directly and choosing freshly at every step what matters most](../images/why-attention/1785770594786-711965201.png)

*This freshly recalculated focus at every step is exactly what removes the single-vector bottleneck that motivated this entire lesson.*

### 5.2 Component interaction

- Attention directly addresses the context vector limitation of the encoder-decoder architecture covered in an earlier module.
- Encoder-decoder attention covered in the next lesson is the first concrete implementation of this general idea.
- Self-attention and multi-head attention covered later in this module extend this idea in powerful new directions.

### 5.3 Scalability considerations

Attention has a cost. For an input of length n and an output of length m the decoder computes n scores at each of m steps so the work grows as n × m. Self-attention later in this module compares every position with every other one which grows as n². This is why long context models need special tricks that you will meet later in the course.

### 5.4 Where it fits in production

Attention is a core part of almost every modern production sequence model. Transformers in the next module use it in every layer.

---

## 6. Examples

### 6.1 Beginner example

Count how many numbers the decoder can use with and without attention. The encoder is a GRU from the previous module with a hidden size of 64.

```python
import torch
import torch.nn as nn

encoder = nn.GRU(input_size=16, hidden_size=64, batch_first=True)

for length in [5, 20, 80]:
    sentence = torch.randn(1, length, 16)
    all_states, last_state = encoder(sentence)
    print(f"{length:>2} words -> bottleneck numbers: {last_state.numel()}, numbers attention can read: {all_states.numel()}")
```

```text
 5 words -> bottleneck numbers: 64, numbers attention can read: 320
20 words -> bottleneck numbers: 64, numbers attention can read: 1280
80 words -> bottleneck numbers: 64, numbers attention can read: 5120
```

Without attention the decoder gets the same 64 numbers whether the sentence has 5 words or 80. With attention it can read one 64 number state for every word. That is the bottleneck in one picture.

### 6.2 Intermediate example

Attention weights can be printed as a table where each row is an output word and each column is an input word. The vectors below are hand made so that each French word is most similar to its English source word.

```python
import torch
import torch.nn.functional as F

source_words = ["the", "black", "cat", "sat"]
encoder_outputs = torch.tensor([
    [1.0, 0.0, 0.0, 0.0],
    [0.0, 1.0, 0.0, 0.0],
    [0.0, 0.0, 1.0, 0.0],
    [0.0, 0.0, 0.0, 1.0],
])
decoder_states = {
    "le": torch.tensor([3.0, 0.0, 0.5, 0.0]),
    "chat": torch.tensor([0.0, 0.5, 3.0, 0.0]),
    "noir": torch.tensor([0.0, 3.0, 0.5, 0.0]),
}

print("target   " + "  ".join(f"{w:>5}" for w in source_words))
for target, state in decoder_states.items():
    weights = F.softmax(encoder_outputs @ state, dim=0)
    print(f"{target:<8} " + "  ".join(f"{w:5.2f}" for w in weights.tolist()))
```

```text
target     the  black    cat    sat
le        0.85   0.04   0.07   0.04
chat      0.04   0.07   0.85   0.04
noir      0.04   0.85   0.07   0.04
```

Each row adds up to 1. The word chat puts 85 percent of its weight on cat and noir puts 85 percent on black even though French places the adjective after the noun. A real trained model learns this kind of alignment from data and Bahdanau and colleagues showed such tables in their paper.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Google's Neural Machine Translation system launched in 2016 connected its LSTM encoder and decoder with attention. Google reported that it cut translation errors substantially compared with its earlier phrase based system and attention was a key part of that design.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of the core idea of attention with PyTorch. It scores five encoder outputs against one decoder state and builds a fresh context vector.

```python
import torch
import torch.nn.functional as F

torch.manual_seed(0)
encoder_outputs = torch.rand(5, 8)
decoder_state = torch.rand(1, 8)

relevance_scores = torch.matmul(decoder_state, encoder_outputs.T)
attention_weights = F.softmax(relevance_scores, dim=1)
context = torch.matmul(attention_weights, encoder_outputs)

print("Attention weights:", [round(w, 3) for w in attention_weights[0].tolist()])
print("Weights sum to:", round(attention_weights.sum().item(), 4))
print("Fresh context vector shape:", tuple(context.shape))
```

```text
Attention weights: [0.203, 0.123, 0.245, 0.25, 0.178]
Weights sum to: 1.0
Fresh context vector shape: (1, 8)
```

### 7.2 Code explanation

- relevance_scores is a dot product between the decoder state and each of the five encoder outputs.
- softmax turns the scores into attention_weights that are positive and sum to 1.
- context is the weighted average of the encoder outputs. It is rebuilt for every decoder step instead of being fixed.

### 7.3 Best coding practices

- Use built-in attention from libraries such as torch.nn.functional.scaled_dot_product_attention or nn.MultiheadAttention for real models.
- Print or plot attention weights during development to check what the model focuses on.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch provides nn.MultiheadAttention and torch.nn.functional.scaled_dot_product_attention.
- Keras provides keras.layers.Attention and keras.layers.MultiHeadAttention.
- Hugging Face Transformers provides pretrained models that use attention in every layer.

### 8.2 Frameworks

Modern deep learning frameworks ship optimised attention kernels such as FlashAttention style kernels behind scaled_dot_product_attention in PyTorch.

### 8.3 Tools

Plotting attention weights as a heatmap with matplotlib or seaborn is the simplest way to see what a model focuses on. Tools such as BertViz show attention inside pretrained Transformer models.

### 8.4 When to use each

Add attention whenever a sequence to sequence model must handle inputs longer than a handful of tokens. For most new tasks you will use a Transformer which has attention built in.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Removes the single vector bottleneck and improves results most on long sequences.
- Gives a short gradient path from each output step to each input position.
- Attention weights give a rough view of what the model looked at.

### 9.2 Drawbacks

- Adds work that grows with input length times output length.
- Requires keeping all encoder outputs in memory.
- Attention weights are not a complete explanation of a model's decision so treat them as a hint rather than proof.

### 9.3 Trade-offs

Attention trades extra computation and memory for much better handling of long sequences. That trade has become standard practice.

### 9.4 Common mistakes

- Using a plain encoder-decoder model for long inputs without attention.
- Forgetting the softmax so the weights do not add up to 1 and the context vector changes scale.
- Reading attention weights as a full explanation of why a model made a prediction.

---

## 10. Best Practices

### 10.1 Industry standards

Attention is now a default part of sequence to sequence models and the basis of Transformers.

### 10.2 Optimization techniques

Check attention heatmaps on a few examples during development. A model that spreads weight evenly over everything may not be learning useful alignments.

### 10.3 Performance recommendations

Choose a scoring function and attention variant with the task and budget in mind. The rest of this module covers dot product and scaled dot product and additive and multi head attention.

---

## 11. Real Company Usage

### 11.1 Google

Google's 2016 Neural Machine Translation system used attention between its LSTM encoder and decoder. Google researchers later introduced the Transformer in the 2017 paper Attention Is All You Need and BERT in 2018.

### 11.2 OpenAI

OpenAI's GPT models are decoder only Transformers. Every layer in them uses self-attention with a causal mask. Self-attention comes later in this module and masks are covered in the Transformers module.

### 11.3 Meta

In 2017 Facebook moved its translations to LSTM sequence to sequence models with attention. Meta's Llama family of open models is built on Transformer layers that use attention throughout.

### 11.4 Alibaba

Alibaba's Deep Interest Network published at KDD 2018 uses attention over a user's past behaviour to predict clicks on ads. The weights let the model focus on the past items most related to the ad being scored.

### 11.5 Amazon

Amazon released Sockeye as an open source neural machine translation toolkit. It supported attention based RNN models in its early versions and Transformer models later.

### 11.6 Microsoft

Microsoft researchers reported human parity on Chinese to English news translation in 2018 using Transformer based systems built on attention.

### 11.7 Production architecture

Attention now sits at the core of nearly every production language model and many recommendation and speech systems.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare a sequence-to-sequence model with and without attention on a long-sequence translation-style task.

### 12.2 Step-by-step implementation

1. Build a basic encoder-decoder model from the Sequence Models module without attention.
2. Build the same model with a simple dot product attention layer.
3. Train both on a task with long inputs such as reversing sequences of 30 to 50 digits.
4. Plot accuracy against input length for both models and look at an attention heatmap for one example.

### 12.3 Production-ready approach

A production-ready approach uses attention from established library implementations instead of custom code and in most cases starts from a pretrained Transformer.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug in hand written attention is applying softmax over the wrong dimension. The weights must add up to 1 across input positions for each decoder step.

### 13.2 Debugging techniques

If a sequence model fails mainly on long inputs plot accuracy against length. A steep drop points to the bottleneck that attention addresses.

### 13.3 Monitoring

Monitor quality as a function of input length so that bottleneck problems show up early.

### 13.4 Logging

Log a few attention heatmaps during development to help interpret model behaviour.

### 13.5 Security

Attention itself adds no special security risk. In large language models built on attention the main risks come from what goes into the context such as prompt injection which later modules cover.

### 13.6 Cost optimization

Attention adds computation but often lets a smaller model reach better results than a larger model without it. For very long inputs its cost becomes the main concern.

---

## 14. Summary

### 14.1 Key takeaways

- Attention lets a model read every input position instead of one fixed summary.
- It removes the context vector bottleneck in encoder-decoder models.
- It is the foundation of the Transformers in the next module.

### 14.2 Important points to remember

- Attention especially helps with long sequences where a single context vector struggles.
- It provides useful interpretability through attention weight visualization.
- The next lesson covers encoder-decoder attention the first concrete application of this idea.

### 14.3 Quick revision

Attention lets a model look back at every input position and build a fresh weighted summary for each output step. This removes the context vector bottleneck that limited earlier sequence to sequence models. The next lesson covers encoder-decoder attention which is the first concrete use of this idea.

