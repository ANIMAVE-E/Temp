# Cross Attention

*AI Engineer › Deep Learning Fundamentals › Attention Mechanism* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/cross-attention

The previous lesson covered self-attention relating every position within one sequence to each other. Cross attention generalizes this idea relating positions across two different sequences instead of within just one.

![Queries from sequence A attending to keys and values from sequence B](../images/cross-attention/1785843793256-101313057.png)

*This is exactly what cross attention does: it lets one sequence attend to information coming from a different sequence.*

---

## 1. Introduction

### 1.1 What is it?

Cross attention relates positions across two different sequences. The queries come from one sequence (call it the target) and the keys and values come from another (call it the source). If the target has n tokens and the source has m tokens the weight matrix is n × m. The output has one vector per target token so its length is n. The source only supplies information. It is not changed.

### 1.2 Why does it exist?

Cross attention exists to let two different sequences like an image and a caption or a source and target language interact and inform each other directly through attention.

### 1.3 Why should you learn it?

Cross attention is the general form of encoder-decoder attention from earlier in this module. It is how a translation decoder reads the source sentence and how speech models such as Whisper turn audio into text. It is also how many image generators and vision language models link text with images.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Comparing a written description against a photograph to check whether the description accurately matches specific parts of the image requires connecting information across two genuinely different sources. Cross attention lets a model make exactly this kind of connection between two different sequences.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a model that needs to relate an image to a text description or a question to a document needs a mechanism connecting these two genuinely different inputs. Cross attention provides exactly this connecting mechanism.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without cross attention models would lack a general flexible way to relate information between two distinct sequences or modalities.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Cross attention | Attention where query comes from one sequence key and value from another |
| Modality | A distinct type or source of data like text image or audio |
| Sequence pairing | Connecting two related but distinct sequences through attention |

### 3.2 Fundamental principles

In cross attention Q = Xtarget WQ while K = Xsource WK and V = Xsource WV. The formula is the same softmax(QKT/√dk)V used for self-attention. Only the inputs differ.

|  | Self-attention | Cross attention |
|---|---|---|
| Query from | Sequence X | Target sequence |
| Keys and values from | Same sequence X | Source sequence |
| Weight matrix | n × n | n × m |
| Typical mask | Causal mask in decoders | Padding mask on the source only |
| Keys and values during generation | Grow by one token each step | Fixed so they are computed once and reused |

![The query coming from one sequence key and value coming from a different sequence and the two sequences connecting through attention](../images/cross-attention/1785771708066-831355712.png)

*This split source for query versus key and value is exactly what defines cross attention as distinct from self-attention covered in the previous lesson.*

### 3.3 Important components

- The query sequence providing what is being searched for such as the text being generated.
- The key and value sequence providing the information being searched over such as encoder outputs or image features.
- Learned projections WQ WK and WV. The source and target can have different widths because WK and WV map the source into the query's key size.
- An optional padding mask so that query tokens ignore padded positions in the source.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take two sequences designating one as the source of the query and the other as the source of key and value.
> - Transform each sequence into its appropriate role using learned projections covered in an earlier lesson.
> - Calculate attention using scaled dot product attention covered in an earlier lesson between the query and key sequences.
> - Use these attention weights to combine information from the value sequence into the query sequence's representation.

### 4.2 Internal processing

Internally cross attention follows the exact same scaled dot product calculation as self-attention from the previous lesson. One practical difference matters a lot in generation. The source does not change while the decoder writes so its keys and values are computed once and cached for every decoding step.

### 4.3 Data flow

One sequence flows into the query transformation while the other flows into the key and value transformations with the attention calculation connecting information between the two.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Encoder-decoder attention covered earlier in this module is one specific example of cross attention the general pattern usable for any two sequences not limited to just translation or encoder-decoder setups.

![Encoder-decoder attention being one specific example cross attention being the general pattern usable for any two sequences and this not being limited to just translation or encoder-decoder setups](../images/cross-attention/1785771709387-615309224.png)

*This realization that encoder-decoder attention was a special case all along ties together everything covered throughout this module so far.*

### 5.2 Component interaction

- Cross attention generalizes encoder-decoder attention covered earlier in this module.
- It uses the same scaled dot product attention calculation covered in an earlier lesson as self-attention.
- Multi-head attention covered in the next lesson applies equally well to both self-attention and cross attention.

### 5.3 Scalability considerations

Cross attention's cost scales with n × m (target length times source length). A 200 token summary attending to a 4000 token document needs 800000 scores per head per layer. The Perceiver model from DeepMind uses this on purpose. A small fixed set of latent queries cross-attends to a very large input so the cost grows only linearly with input size.

### 5.4 Where it fits in production

Cross attention is used in production wherever two inputs need to interact. Examples are translation models and speech recognition decoders. It also links text prompts to images in diffusion models and connects vision encoders to some vision language models.

---

## 6. Examples

### 6.1 Beginner example

Here a one token question cross-attends to a three sentence document. The vectors are made up so that the first number means price the second camera and the third delivery.

```python
import numpy as np

question_vector = np.array([4.0, 0.0, 0.0])
document = ["The phone costs 15000 rupees", "It has a 50 MP camera", "Delivery takes 2 days"]
doc_vectors = np.array([[0.9, 0.1, 0.0],
                        [0.1, 0.9, 0.1],
                        [0.2, 0.0, 0.9]])

scores = doc_vectors @ question_vector / np.sqrt(3)
weights = np.exp(scores) / np.exp(scores).sum()
for sentence, w in zip(document, weights):
    print(f"{w:.3f}  {sentence}")

# 0.737  The phone costs 15000 rupees
# 0.116  It has a 50 MP camera
# 0.146  Delivery takes 2 days
```

The price question puts most of its weight on the sentence about cost. The query came from the question and the keys came from the document. That is cross attention in its smallest form.

### 6.2 Intermediate example

In a real model the two sequences often have different widths and the source batch often contains padding. nn.MultiheadAttention handles both with kdim vdim and key_padding_mask. Here four caption tokens attend to nine image patches.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
text_dim, image_dim = 16, 32
cross = nn.MultiheadAttention(embed_dim=text_dim, num_heads=2, kdim=image_dim, vdim=image_dim, batch_first=True)

caption = torch.rand(2, 4, text_dim)
image_patches = torch.rand(2, 9, image_dim)
padding = torch.zeros(2, 9, dtype=torch.bool)
padding[1, 6:] = True

out, weights = cross(caption, image_patches, image_patches, key_padding_mask=padding)
print("output :", out.shape)
print("weights:", weights.shape)
print("weight on padded patches in sample 2:", weights[1, :, 6:].sum().item())

# output : torch.Size([2, 4, 16])
# weights: torch.Size([2, 4, 9])
# weight on padded patches in sample 2: 0.0
```

The output follows the caption (4 tokens of width 16) even though the patches have width 32. In the second sample the last three patches are padding and they receive exactly zero weight. The returned weights are averaged over the two heads by default.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> OpenAI's Whisper speech model is an encoder-decoder transformer. The encoder turns 30 seconds of audio into a sequence of vectors. Each decoder layer has a cross attention block where the text tokens being written attend to those audio vectors. Stable Diffusion uses cross attention the other way round. Image latent positions are the queries and the encoded text prompt supplies the keys and values.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example implementing cross attention with PyTorch. Sequence A has 3 tokens and sequence B has 5 tokens.

```python
import math
import torch
import torch.nn as nn
import torch.nn.functional as F

torch.manual_seed(0)
dim = 16
sequence_a = torch.rand(1, 3, dim)
sequence_b = torch.rand(1, 5, dim)

query_layer = nn.Linear(dim, dim)
key_layer = nn.Linear(dim, dim)
value_layer = nn.Linear(dim, dim)

query = query_layer(sequence_a)
key = key_layer(sequence_b)
value = value_layer(sequence_b)

scores = torch.matmul(query, key.transpose(1, 2)) / math.sqrt(dim)
weights = F.softmax(scores, dim=-1)
output = torch.matmul(weights, value)

print("Weights shape:", weights.shape)
print("Output shape:", output.shape)

# Weights shape: torch.Size([1, 3, 5])
# Output shape: torch.Size([1, 3, 16])
```

### 7.2 Code explanation

- query comes from sequence_a while key and value come from sequence_b which is what makes this cross attention.
- The weights have shape (1 3 5). Each of the 3 tokens in A has a weight for each of the 5 tokens in B.
- The output has the same length as sequence_a but is now enriched with information gathered from sequence_b.

### 7.3 Best coding practices

- Use nn.MultiheadAttention or F.scaled_dot_product_attention in real code rather than a manual version.
- Name tensors clearly (for example tgt and memory) so it is obvious which sequence gives queries and which gives keys and values.
- Pass a key_padding_mask for the source and do not apply a causal mask to cross attention.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch nn.MultiheadAttention takes query key and value separately with kdim and vdim for sources of a different width. nn.TransformerDecoderLayer calls the source memory.
- Hugging Face Transformers has cross attention inside encoder-decoder models such as T5 BART Marian and Whisper. With output_attentions=True these models return cross_attentions.

### 8.2 Frameworks

Diffusers (Hugging Face) uses cross attention in its UNet and transformer blocks to feed the text prompt into image generation.

### 8.3 Tools

Plotting the cross_attentions returned by a Hugging Face translation model as a heatmap shows which source words each target word used. This is the classic alignment picture from translation papers.

### 8.4 When to use each

Use cross attention whenever two related but distinct sequences need to interact such as translation image captioning or question answering.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides a general flexible way to connect any two related sequences.
- Generalizes and unifies encoder-decoder attention covered earlier in this module into a broader pattern.

### 9.2 Drawbacks

- Computational cost scales with the product of both sequence lengths.
- Requires careful design decisions about which sequence provides query versus key and value.

### 9.3 Trade-offs

Cross attention trades some computational cost scaling with both sequence lengths for a general powerful way to connect any two related sequences.

### 9.4 Common mistakes

- Confusing which sequence should provide query versus key and value for a specific task.
- Not recognizing cross attention as a generalization of encoder-decoder attention covered earlier in this module.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses cross attention as the standard way to connect two related sequences in modern transformer-based architectures.

### 10.2 Optimization techniques

Cache the source keys and values once per request during generation. Shorten very long sources (for example by chunking a long document) since cost grows with the source length.

### 10.3 Performance recommendations

Do not use cross attention for a single sequence where self-attention is enough. In decoder-only LLMs extra context such as retrieved documents is usually just placed in the prompt and read by self-attention instead of through a separate cross attention path.

---

## 11. Real Company Usage

### 11.1 Google

DeepMind (part of Google) built Flamingo (2022) which inserts gated cross attention layers so a frozen language model can read image features. Google's T5 is an encoder-decoder model with cross attention in every decoder layer.

### 11.2 OpenAI

OpenAI's Whisper uses cross attention from the text decoder to the audio encoder. Its code and weights are public.

### 11.3 Meta

Meta's Llama 3.2 Vision models (11B and 90B) add cross attention layers that let the language model attend to image encoder outputs.

### 11.4 Stability AI

Stable Diffusion (2022) builds on latent diffusion from LMU Munich (CompVis) and Runway. Its UNet uses cross attention from image latents to CLIP text embeddings.

### 11.5 Amazon

Amazon's Chronos time series models use the T5 encoder-decoder so the decoder cross-attends to the encoded history of the series.

### 11.6 Microsoft

Microsoft's TrOCR (2021) reads text from images with an encoder-decoder transformer. The text decoder cross-attends to image patch features.

### 11.7 Production architecture

Cross attention is standard in encoder-decoder models for translation speech and OCR and in diffusion models. Many vision language models use it or an alternative that projects image features into the prompt.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Implement cross attention connecting a short query sequence to a longer document sequence and visualize the resulting attention weights.

### 12.2 Step-by-step implementation

1. Represent a short question and a longer document as separate sequences.
2. Implement cross attention with the question as query and the document as key and value.
3. Visualize the resulting attention weight matrix.
4. Discuss which parts of the document the question attends to most strongly.

### 12.3 Production-ready approach

A production-ready approach uses a framework's optimized attention implementation correctly configured for cross attention between two distinct sequences.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is passing the arguments in the wrong order to nn.MultiheadAttention. The first argument is the query (the target) and the next two are the key and value (the source). Swapping them gives an output with the source length instead of the target length.

### 13.2 Debugging techniques

If cross attention behaves unexpectedly verify that query and key-value truly come from the two intended separate sequences.

### 13.3 Monitoring

Monitor computational cost carefully as both sequence lengths grow given cross attention's multiplicative scaling.

### 13.4 Logging

Log both sequence lengths and their roles query versus key-value when documenting a cross attention architecture.

### 13.5 Security

When a model cross-attends to retrieved documents or uploaded files that content shapes the output. Treat such sources as untrusted input because hidden instructions inside them can steer the model.

### 13.6 Cost optimization

Managing both sequence lengths carefully helps control the multiplicative computational cost of cross attention.

---

## 14. Summary

### 14.1 Key takeaways

- Cross attention relates positions across two different sequences.
- Query comes from one sequence key and value from another.
- It generalizes encoder-decoder attention covered earlier in this module into a broader pattern.

### 14.2 Important points to remember

- Cost scales with the product of both sequence lengths.
- It is used wherever two related but distinct sequences need to interact.
- The next lesson covers multi-head attention running several attention calculations in parallel.

### 14.3 Quick revision

Cross attention relates positions across two different sequences with query from one and key and value from the other generalizing encoder-decoder attention into a broader reusable pattern. The next lesson covers multi-head attention that runs several attention calculations in parallel for even richer representations.

