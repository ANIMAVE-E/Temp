# Layer Normalization

*AI Engineer › Deep Learning Fundamentals › Normalization Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/layer-normalization

The previous lesson covered batch normalization that normalizes across the batch dimension. Layer normalization normalizes across the feature dimension instead calculating statistics from a single example rather than an entire batch.

![Activations across features within a single example normalized working regardless of batch size](../images/layer-normalization/1785843194376-844031669.png)

*This is exactly what layer normalization does: it normalizes within a single example so it works the same regardless of batch size.*

---

## 1. Introduction

### 1.1 What is it?

Layer normalization normalizes the activations of a single training example across its own features rather than across a mini-batch of examples. Jimmy Lei Ba Jamie Ryan Kiros and Geoffrey Hinton introduced it in 2016. In a transformer the unit is even smaller. Each token's vector is normalized on its own across the hidden dimension.

### 1.2 Why does it exist?

Layer normalization exists because batch normalization covered in the previous lesson depends on batch size and struggles with the variable-length sequences common in recurrent and language models.

### 1.3 Why should you learn it?

Layer normalization is the standard normalization in the original transformer and in BERT and the GPT family. Transformers are covered in later modules of this course. Many newer language models such as Llama use RMS normalization instead which is a simplified layer normalization covered two lessons from now. Understanding layer normalization first makes that lesson easy.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Grading a student's exam based only on their own set of answers rather than comparing them against how the rest of the class happened to perform that day gives a more consistent individual measure. Layer normalization evaluates each example the same way based only on its own features.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a language model with variable-length sequences and small batches finds batch normalization behaves unreliably. Layer normalization solves this by never depending on other examples in the batch.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without layer normalization architectures with small or variable batch sizes like many recurrent and transformer models would lack a reliable normalization option.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Layer normalization | Normalizing a single example's activations across its own features |
| Feature dimension | The set of values describing one example normalized together in layer normalization |
| normalized_shape | The trailing dimensions nn.LayerNorm averages over. For a transformer this is the hidden size such as 768 |
| Batch independence | Not requiring statistics from other examples in the same batch |
| Pre-LN and Post-LN | Placing layer normalization before or after each transformer sub-block |

### 3.2 Fundamental principles

Layer normalization calculates the mean and variance across all the features of a single example then normalizes using these per-example statistics. This makes it completely independent of batch size or composition.

![Batch normalization needing a reasonably large stable batch small or variable batches making its statistics unreliable and this being especially common in recurrent and language models](../images/layer-normalization/1785763268551-846388211.png)

*This exact dependency on batch size is what layer normalization was designed to remove.*

### 3.3 Important components

- Per-example mean and variance calculated across that example's own features.
- Learnable scale and shift parameters similar to batch normalization covered in the previous lesson.
- Batch independence the key property distinguishing layer normalization from batch normalization.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take a single training example's activations at a given layer.
> - Calculate the mean and variance across that example's own features.
> - Normalize the example using these statistics.
> - Apply a learnable scale and shift exactly as in batch normalization covered in the previous lesson.

### 4.2 Internal processing

For an input vector x with H features layer normalization computes mean = sum(x) / H and variance = sum((x - mean)^2) / H. It then outputs y = gamma * (x - mean) / sqrt(variance + epsilon) + beta. Gamma and beta have one value per feature just like batch normalization. The difference is only the axis. Batch normalization averages down a column across examples while layer normalization averages along a row inside one example.

Because the statistics are recomputed from the input every time there are no running statistics. The layer does exactly the same thing in model.train() and model.eval(). For a tensor of shape batch by tokens by hidden size nn.LayerNorm(hidden_size) gives every token its own mean and variance.

### 4.3 Data flow

Each example's activations flow through the normalization step independently without ever needing information from other examples in the same batch.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Layer normalization takes a single training example and normalizes it using that example's own feature statistics with no dependence on other examples in the batch.

![A single training example being normalized using that example's own feature statistics with no dependence on other examples in the batch](../images/layer-normalization/1785763270000-201550017.png)

*This independence from other examples is exactly why layer normalization works well with variable batch sizes and sequence lengths.*

### 5.2 Component interaction

- Layer normalization directly addresses the batch size limitation of batch normalization covered in the previous lesson.
- It is the standard normalization technique used in transformer architectures covered in later modules of this course.
- Instance normalization covered next applies a related idea but per channel per example rather than across all features.

### 5.3 Scalability considerations

Layer normalization scales well to any batch size including a batch size of one making it well suited to sequence models with variable lengths.

### 5.4 Where it fits in production

Layer normalization is the standard normalization choice in production transformer-based language models.

---

## 6. Examples

### 6.1 Beginner example

Normalize two rows by hand and check the result against nn.LayerNorm. Then confirm that the first row gets the same output whether it is processed alone or together with the second row.

```python
import torch
import torch.nn as nn

x = torch.tensor([[2.0, 4.0, 6.0, 8.0],
                  [10.0, 10.0, 10.0, 30.0]])

mean = x.mean(dim=1, keepdim=True)
var = x.var(dim=1, keepdim=True, unbiased=False)
manual = (x - mean) / torch.sqrt(var + 1e-5)

ln = nn.LayerNorm(4)
print("row means:", mean.squeeze().tolist())
print("row variances:", var.squeeze().tolist())
print("manual matches PyTorch:", torch.allclose(manual, ln(x), atol=1e-5))
print("first row alone gives same output:", torch.allclose(ln(x[:1]), ln(x)[:1]))
print(ln(x).detach().round(decimals=3))
```

Output:

```python
row means: [5.0, 15.0]
row variances: [5.0, 75.0]
manual matches PyTorch: True
first row alone gives same output: True
tensor([[-1.3420, -0.4470,  0.4470,  1.3420],
        [-0.5770, -0.5770, -0.5770,  1.7320]])
```

### 6.2 Intermediate example

Treat two sentences of five tokens as transformer input with hidden size 8. Layer normalization gives a sentence the same output alone or batched with a very different sentence. Batch normalization does not because its statistics mix both sentences.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
d_model = 8
sentence_a = torch.randn(1, 5, d_model)
sentence_b = torch.randn(1, 5, d_model) * 10

ln = nn.LayerNorm(d_model)
bn = nn.BatchNorm1d(d_model)

alone = ln(sentence_a)
together = ln(torch.cat([sentence_a, sentence_b]))[:1]
print("LayerNorm output shape:", tuple(alone.shape))
print("LayerNorm same alone and batched:", torch.allclose(alone, together, atol=1e-6))

bn_alone = bn(sentence_a.transpose(1, 2))
bn_together = bn(torch.cat([sentence_a, sentence_b]).transpose(1, 2))[:1]
print("BatchNorm same alone and batched:", torch.allclose(bn_alone, bn_together, atol=1e-6))
```

Output:

```python
LayerNorm output shape: (1, 5, 8)
LayerNorm same alone and batched: True
BatchNorm same alone and batched: False
```

This is the real reason transformers use layer normalization. A chatbot serving one user's prompt must give the same answer no matter which other prompts share the GPU batch.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> BERT and GPT-2 apply nn.LayerNorm over the 768 dimensional hidden vector of every token. GPT-2 moved it to the start of each sub-block and added one more at the end of the network. Newer open models such as Llama replace it with RMS normalization.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example using layer normalization with PyTorch.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
layer_norm = nn.LayerNorm(64)

X = torch.rand(4, 64)
normalized = layer_norm(X)

mean = normalized.mean(dim=1)
std = normalized.std(dim=1, unbiased=False)
print("Per-example mean after normalization:", [round(v, 4) + 0.0 for v in mean.tolist()])
print("Per-example std after normalization:", [round(v, 4) for v in std.tolist()])
print("Learnable parameters:", sum(p.numel() for p in layer_norm.parameters()))
```

Output:

```python
Per-example mean after normalization: [0.0, 0.0, 0.0, 0.0]
Per-example std after normalization: [0.9999, 0.9999, 0.9999, 0.9999]
Learnable parameters: 128
```

### 7.2 Code explanation

- nn.LayerNorm(64) normalizes each row which is each example across its own 64 features.
- The mean is 0 and the standard deviation is 0.9999 rather than exactly 1 because epsilon is added to a small variance of about 0.08 for uniform random values.
- The 128 learnable parameters are 64 gammas and 64 betas.

### 7.3 Best coding practices

- Use layer normalization for transformer and recurrent architectures especially with small or variable batch sizes.
- Layer normalization behaves the same during training and inference unlike batch normalization simplifying deployment.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing nn.LayerNorm as a standard layer.
- TensorFlow and Keras providing a LayerNormalization layer with the same core behavior.

### 8.2 Frameworks

Every major transformer implementation across frameworks uses layer normalization as its default normalization choice.

### 8.3 Tools

Model architecture visualization tools clearly show layer normalization placement within transformer blocks.

### 8.4 When to use each

Use layer normalization for transformers recurrent networks and any architecture with small or variable batch sizes. Use batch normalization covered in the previous lesson for convolutional networks with large stable batches.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Works identically regardless of batch size including a batch size of one.
- Behaves the same during training and inference simplifying deployment.

### 9.2 Drawbacks

- Can be less effective than batch normalization for convolutional networks because it forces all channels of an image to share one mean and variance.
- Statistics are computed on every forward pass including inference so it costs a little more than a folded batch normalization layer.
- The mean subtraction step is often unnecessary which is why RMS normalization drops it to save compute.

### 9.3 Trade-offs

Layer normalization trades some of the specific benefits batch normalization offers for convolutional networks in exchange for reliable behavior regardless of batch size.

### 9.4 Common mistakes

- Using batch normalization in a transformer architecture where layer normalization is the established better-suited standard.
- Assuming layer normalization requires the same train versus eval mode switching as batch normalization when it does not.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses layer normalization as the default in transformer architectures and batch normalization in convolutional architectures.

### 10.2 Optimization techniques

The original 2017 transformer placed layer normalization after each attention or feed forward sub-block plus its residual connection. This is called Post-LN. GPT-2 and most later models place it before each sub-block which is called Pre-LN. Pre-LN trains more stably in deep stacks and usually needs less learning rate warmup.

### 10.3 Performance recommendations

Prefer layer normalization whenever batch size is small variable or unpredictable such as with variable-length sequences.

---

## 11. Real Company Usage

### 11.1 Google

The 2017 transformer paper Attention Is All You Need from Google and the BERT model both use layer normalization in every block.

### 11.2 OpenAI

OpenAI's GPT-2 paper documents moving layer normalization to the input of each sub-block and adding a final layer normalization after the last block.

### 11.3 Meta

Meta's RoBERTa uses layer normalization like BERT. Its Llama models switched to RMS normalization which shows how the field moved on.

### 11.4 Microsoft

Researchers at Microsoft Research Asia published the 2020 analysis On Layer Normalization in the Transformer Architecture that explained why Pre-LN trains more stably than Post-LN.

### 11.5 Production architecture

Layer normalization or its RMS variant appears in every block of production transformer models. Its batch independence means that batching user requests together on a GPU never changes any single request's output.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare a small transformer-style block using layer normalization against one using batch normalization on variable-length sequence data.

### 12.2 Step-by-step implementation

1. Build a small network block that processes sequence data with varying lengths.
2. Add layer normalization to one version of the block.
3. Add batch normalization to another version of the block.
4. Compare training stability between the two especially with small batch sizes.

### 12.3 Production-ready approach

A production-ready approach uses layer normalization by default for transformer and sequence-based architectures especially with small or variable batches.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is passing the wrong normalized_shape. nn.LayerNorm([5, 8]) on a tensor of shape batch by 5 tokens by 8 normalizes across all tokens of a sentence together instead of per token. For transformers pass only the hidden size.

### 13.2 Debugging techniques

If a sequence model behaves inconsistently across different batch sizes check whether batch normalization is being used where layer normalization would be more appropriate.

### 13.3 Monitoring

Monitor activation statistics across layers to confirm layer normalization is keeping them stable regardless of batch composition.

### 13.4 Logging

Log which normalization technique is used at each layer especially in architectures that might mix multiple types.

### 13.5 Security

Layer normalization has no special security concern. Its batch independence is still a useful property because one user's input can never influence another user's output through shared batch statistics.

### 13.6 Cost optimization

Layer normalization adds minimal computational overhead while enabling more flexible batch sizes that can improve training throughput.

---

## 14. Summary

### 14.1 Key takeaways

- Layer normalization normalizes a single example across its own features.
- It works identically regardless of batch size unlike batch normalization.
- It is the standard normalization choice in transformer architectures.

### 14.2 Important points to remember

- Layer normalization behaves the same during training and inference.
- Prefer it for transformers recurrent networks and small or variable batch sizes.
- The next lesson covers instance normalization a related but per-channel approach.

### 14.3 Quick revision

Layer normalization normalizes each example using its own feature statistics working identically regardless of batch size and forms the backbone of transformer normalization. The next lesson covers instance normalization that normalizes per channel per example instead.

