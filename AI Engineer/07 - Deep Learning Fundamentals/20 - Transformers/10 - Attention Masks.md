# Attention Masks

*AI Engineer › Deep Learning Fundamentals › Transformers* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/attention-masks

The previous lesson covered causal masking which blocks future positions in decoder self-attention. This lesson closes the module with the general tool behind it. An attention mask can hide any set of positions: padding tokens or future tokens or tokens outside a window or tokens that belong to a different document in the same row.

![Padding or future positions masked out of attention so the model only attends to valid positions](../images/attention-masks/1785843852900-546437488.png)

*This is exactly what attention masks do: they block irrelevant or forbidden positions from being attended to at all.*

---

## 1. Introduction

### 1.1 What is it?

An attention mask is a tensor that says which query positions may attend to which key positions. Blocked pairs get a score of minus infinity before softmax so they receive zero weight. The two masks you will meet every day are the padding mask which hides filler tokens and the causal mask from the previous lesson which hides the future.

### 1.2 Why does it exist?

GPUs need rectangular batches so shorter sequences are padded to the length of the longest one. Without a mask real tokens would attend to these pad tokens and their outputs would change depending on what else is in the batch. Other situations also need masks: packing several short documents into one row and limiting attention to a sliding window for long inputs.

### 1.3 Why should you learn it?

Almost every real batch of text has padding so attention masks run in every fine-tuning job and every batched inference call. Many hard to find bugs come from masks that are missing or inverted or that use the wrong convention for a particular library. Getting masks right is a daily skill for anyone who trains or serves transformers.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of an answer sheet with 10 boxes where a student has answered only 6 questions. When the teacher totals marks the empty boxes must be skipped. If the teacher treated blank boxes as wrong answers or as zeros in an average the result would be distorted. Padding tokens are those blank boxes and the attention mask tells the model to skip them.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team serves a sentiment model for app reviews in batches of 32. Users report that the same review sometimes gets a different score. Investigation shows the model was called without the attention mask returned by the tokenizer. Each short review was attending to pad tokens so its output depended on the longest review in the same batch. Passing the mask makes results consistent.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Batching gives a large speedup on GPUs but it forces padding. Attention masks make batching safe: each sequence gives the same result in a batch as it would alone.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Attention mask | A tensor that marks which query and key pairs may take part in attention |
| Padding mask | A mask that hides pad tokens added to make a batch rectangular |
| Padding | Filler tokens added to shorter sequences so all sequences in a batch have the same length |
| Key padding mask | A batch by length mask over keys. PyTorch nn.MultiheadAttention uses True to mean ignore |
| Tokenizer attention_mask | The mask returned by Hugging Face tokenizers. 1 means a real token and 0 means padding |
| Additive mask | A float mask with 0 for allowed pairs and minus infinity for blocked pairs that is added to the scores |
| Sliding window mask | A mask that lets each token attend only to the previous w tokens |

### 3.2 Fundamental principles

Batches pad shorter sequences with filler tokens. Without a mask attention would treat padding as real content and change the output of the real tokens.

![Batches often padding shorter sequences with meaningless filler positions without a mask attention treating padding as real content and this corrupting the model's understanding of the sequence](../images/attention-masks/1785772621032-834061883.png)

*This exact padding problem is one of the most common practical reasons attention masks are needed beyond just causal masking covered in the previous lesson.*

### 3.3 Important components

- The mask itself in a boolean or additive form with a shape that broadcasts to batch by heads by query length by key length.
- Padded positions added at the end (right padding) or at the start (left padding) of shorter sequences.
- The masking step that puts minus infinity on blocked scores before softmax.
- A matching mask in the loss so padded positions do not count as training targets.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Tokenize the batch with padding. The tokenizer returns input_ids and attention_mask.
> - Turn attention_mask into the form your attention function expects. A batch by length mask becomes batch by 1 by 1 by length so it broadcasts over heads and query positions.
> - Combine it with any other pattern such as the causal mask. A pair is allowed only if every mask allows it.
> - Apply the combined mask to the scores and run softmax and multiply by V as usual.
> - Mask padded positions out of the loss and out of any pooling over the sequence.

### 4.2 Internal processing

A padding mask usually hides keys only. Padded query rows still produce outputs but those outputs are ignored later by the loss and by pooling. Masks come in two forms:

```python
boolean mask: True or False per pair (meaning depends on the API)
additive mask: 0.0 for allowed pairs and -inf for blocked pairs, added to the scores
```

Be careful with conventions. Hugging Face uses 1 for keep. nn.MultiheadAttention key_padding_mask uses True for ignore. F.scaled_dot_product_attention uses True for allowed. If a row ends up with every key blocked softmax divides by zero and the output becomes NaN so make sure each real query can see at least one key.

### 4.3 Data flow

The mask enters the attention function together with Q and K and V and changes the scores before they reach softmax. Every layer and every head uses the same mask. In Hugging Face models you pass attention_mask once to the model and it is converted and combined with the causal mask internally.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Causal masking from the previous lesson hides future positions while a padding mask hides filler positions. Both are uses of the same general masking tool and are usually combined into one tensor.

![Causal masking hiding future positions specifically a padding mask hiding meaningless filler positions and both being specific uses of the same general masking tool](../images/attention-masks/1785772622518-865162434.png)

*This realization that causal masking and padding masks share the same underlying mechanism ties together everything covered throughout this module.*

### 5.2 Component interaction

- Attention masks generalise the causal mask from the previous lesson.
- They apply to self-attention and cross attention and multi-head attention covered in the previous module. In cross attention the padding mask hides padded encoder positions.
- This lesson closes the transformer building blocks. The next module covers complete architectures starting with encoder-only models.

### 5.3 Scalability considerations

A mask costs almost nothing to apply but padding itself wastes compute. A batch with one 512 token text and 31 texts of 20 tokens spends most of its compute on padding. Sorting by length and packing several sequences into one row with a block diagonal mask cut this waste.

### 5.4 Where it fits in production

In production the tokenizer creates the padding mask and the model combines it with the causal mask. Serving engines like vLLM avoid padding altogether by packing requests and tracking each sequence separately.

---

## 6. Examples

### 6.1 Beginner example

Build a padding mask from sequence lengths. It is shown in the tokenizer style and in the PyTorch key padding style along with the shape it takes for broadcasting over heads.

```python
import torch

sequence_lengths = torch.tensor([3, 5, 2])
max_len = 5

positions = torch.arange(max_len).unsqueeze(0)
attention_mask = (positions < sequence_lengths.unsqueeze(1)).long()
key_padding_mask = attention_mask == 0

print("Tokenizer style attention_mask (1 means real token):")
print(attention_mask)
print("PyTorch key_padding_mask (True means ignore):")
print(key_padding_mask)
print("Broadcast shape for scores:", tuple(key_padding_mask[:, None, None, :].shape))
```

Output:

```text
Tokenizer style attention_mask (1 means real token):
tensor([[1, 1, 1, 0, 0],
        [1, 1, 1, 1, 1],
        [1, 1, 0, 0, 0]])
PyTorch key_padding_mask (True means ignore):
tensor([[False, False, False,  True,  True],
        [False, False, False, False, False],
        [False, False,  True,  True,  True]])
Broadcast shape for scores: (3, 1, 1, 5)
```

### 6.2 Intermediate example

Encode a 3 token sentence on its own and then inside a padded batch. The output for the sentence should not depend on the batch it happens to be in.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
PAD = 0
embed = nn.Embedding(20, 16, padding_idx=PAD)
layer = nn.TransformerEncoderLayer(16, 4, 32, dropout=0.0, batch_first=True)
encoder = nn.TransformerEncoder(layer, 2, enable_nested_tensor=False)
encoder.eval()

short = torch.tensor([[5, 8, 3]])
batch = torch.tensor([[5, 8, 3, PAD, PAD],
                      [7, 2, 9, 4, 6]])

with torch.no_grad():
    alone = encoder(embed(short))
    no_mask = encoder(embed(batch))
    with_mask = encoder(embed(batch), src_key_padding_mask=batch == PAD)

print("Same result without mask:", torch.allclose(alone[0], no_mask[0, :3], atol=1e-5))
print("Same result with mask:   ", torch.allclose(alone[0], with_mask[0, :3], atol=1e-5))
```

Output:

```text
Same result without mask: False
Same result with mask:    True
```

Without the mask the real tokens attend to the two pad tokens and their outputs change. With the mask the output matches the single sentence run exactly. This consistency check is the simplest test for padding bugs.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Every Hugging Face tokenizer call with padding=True returns an attention_mask that must be passed to the model together with input_ids. Decoder-only models are usually padded on the left for batched generation so that the newest token of every sequence sits in the last column. Mistral 7B uses a sliding window attention mask of 4096 tokens.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that combines padding and causal and sliding window rules into one boolean mask and runs it through F.scaled_dot_product_attention. It also masks padded positions out of the loss labels.

```python
import torch
import torch.nn.functional as F

def build_mask(attention_mask, causal=True, window=None):
    seq_len = attention_mask.size(1)
    i = torch.arange(seq_len).unsqueeze(1)
    j = torch.arange(seq_len).unsqueeze(0)
    allowed = torch.ones(seq_len, seq_len, dtype=torch.bool)
    if causal:
        allowed &= j <= i
    if window is not None:
        allowed &= (i - j) < window
    keys_ok = attention_mask.bool()[:, None, None, :]
    return allowed[None, None] & keys_ok

torch.manual_seed(0)
attention_mask = torch.tensor([[1, 1, 1, 1, 1, 1],
                               [1, 1, 1, 1, 0, 0]])
mask = build_mask(attention_mask, causal=True, window=3)
print("Allowed pattern for sequence 2 (1 means may attend):")
print(mask[1, 0].int())

q = k = v = torch.randn(2, 2, 6, 8)
out = F.scaled_dot_product_attention(q, k, v, attn_mask=mask)
print("Output shape:", out.shape)
print("Any NaN in output:", torch.isnan(out).any().item())

labels = torch.tensor([[4, 7, 1, 9, 2, 5], [3, 8, 6, 2, 0, 0]])
labels = labels.masked_fill(attention_mask == 0, -100)
print("Loss labels with padding ignored:", labels[1].tolist())
```

Output:

```text
Allowed pattern for sequence 2 (1 means may attend):
tensor([[1, 0, 0, 0, 0, 0],
        [1, 1, 0, 0, 0, 0],
        [1, 1, 1, 0, 0, 0],
        [0, 1, 1, 1, 0, 0],
        [0, 0, 1, 1, 0, 0],
        [0, 0, 0, 1, 0, 0]], dtype=torch.int32)
Output shape: torch.Size([2, 2, 6, 8])
Any NaN in output: False
Loss labels with padding ignored: [3, 8, 6, 2, -100, -100]
```

### 7.2 Code explanation

- allowed starts as all True and each rule is combined with logical AND: causal keeps j <= i and the window keeps i - j < 3.
- keys_ok turns the tokenizer attention_mask into shape batch by 1 by 1 by length so it blocks padded keys for every head and every query.
- For F.scaled_dot_product_attention a boolean True means the pair may attend.
- Rows 4 and 5 of sequence 2 are padding queries. Their outputs exist but are ignored because their labels are -100 which cross_entropy skips by default.

### 7.3 Best coding practices

- Always pass the tokenizer attention_mask to the model when inputs are padded.
- Check the mask convention of each API before converting between them.
- Use left padding for batched generation with decoder-only models and right padding for training and encoder models.
- Mask padded positions in the loss with -100 and in mean pooling by multiplying with the mask.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing attn_mask and key_padding_mask in nn.MultiheadAttention and attn_mask in F.scaled_dot_product_attention.
- Hugging Face Transformers returning attention_mask from tokenizers and combining it with causal masks inside each model.
- PyTorch FlexAttention letting you describe custom mask patterns such as sliding windows or document masks as a small Python function that is compiled into a fast kernel.

### 8.2 Frameworks

Hugging Face data collators such as DataCollatorWithPadding pad each batch and build the matching attention mask. DataCollatorForLanguageModeling also sets padded labels to -100.

### 8.3 Tools

Printing the mask for one example as integers or plotting it with matplotlib imshow is the quickest way to confirm the pattern is what you expect.

### 8.4 When to use each

Use a padding mask whenever a batch contains sequences of different lengths. Add the causal mask for decoder self-attention. Use sliding window or document masks for long inputs or packed sequences.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- One general tool covers padding and causal and window and document patterns.
- Makes batched training and inference give the same results as running one sequence at a time.
- Applying a mask costs almost nothing.

### 9.2 Drawbacks

- Several conventions exist across libraries which makes inversion bugs common.
- Padding still wastes compute even when masked.
- A row with every key blocked produces NaN.

### 9.3 Trade-offs

Padding with masks is simple and works everywhere. Packing sequences with block diagonal masks wastes less compute but needs more careful code and special attention kernels.

### 9.4 Common mistakes

- Not passing attention_mask to the model so outputs depend on the batch.
- Passing the Hugging Face mask straight into a PyTorch key_padding_mask which flips the meaning.
- Forgetting to mask padded positions in the loss or in mean pooling.
- Right padding a decoder-only model during batched generation which makes it continue after pad tokens.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice is to let the tokenizer and data collator build masks and to pass them through the model API unchanged.

### 10.2 Optimization techniques

Sort or bucket examples by length to reduce padding. For pretraining pack several documents into one row with a document mask so no compute is spent on padding.

### 10.3 Performance recommendations

Test every new pipeline by running a few examples alone and inside padded batches and checking that outputs match.

---

## 11. Real Company Usage

### 11.1 Google

Google BERT takes an attention_mask input that marks real tokens and padding. The original TensorFlow BERT code converts it to an additive mask of large negative values.

### 11.2 OpenAI

OpenAI GPT-2 has no pad token in its vocabulary. A common Hugging Face practice for batching is to set the pad token to the end of text token and rely on the attention mask to hide it.

### 11.3 Meta

Meta Llama models in Hugging Face Transformers combine the padding attention_mask with the causal mask inside the model. Left padding is used for batched generation.

### 11.4 Mistral AI

Mistral 7B uses sliding window attention with a window of 4096 tokens so each layer attends only to recent tokens. This is implemented with a window-shaped attention mask.

### 11.5 Amazon

Amazon SageMaker and Bedrock run batched inference for transformer models. Batched serving engines rely on attention masks or per-sequence bookkeeping to keep requests separate.

### 11.6 Microsoft

Microsoft DeepSpeed and ONNX Runtime both accept attention masks as model inputs so padded batches give correct results at inference time.

### 11.7 Production architecture

In production the tokenizer builds the padding mask and the model combines it with any causal or window pattern before the attention kernel runs.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Fine-tune a small encoder classifier on movie reviews of very different lengths with and without the attention mask and measure how much results change across batch compositions.

### 12.2 Step-by-step implementation

- Tokenize reviews with padding=True and keep the attention_mask.
- Train one model that receives the mask and one that does not.
- For each model score the same review alone and inside batches with longer reviews.
- Measure how often the predicted label changes across batch compositions.
- Add mean pooling that uses the mask and compare it with pooling over all positions.

### 12.3 Production-ready approach

A production-ready approach passes the tokenizer mask through unchanged and includes an automated test that compares single example and batched outputs.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is not passing attention_mask to the model. Predictions then change with batch size and with the length of other texts in the batch. The second most common is an inverted mask after converting between conventions.

### 13.2 Debugging techniques

Run one example alone and inside a padded batch and compare outputs. Print the mask as integers. Check for NaN outputs which point to rows where every key is blocked.

### 13.3 Monitoring

Monitor whether predictions for repeated identical inputs vary in production. Variation is a strong sign of a masking bug.

### 13.4 Logging

Log the padding side and the attention implementation and the batch length statistics for each run.

### 13.5 Security

Masks are also used to keep packed sequences from attending to each other. A wrong document mask during batched serving could let one request influence another so test isolation carefully.

### 13.6 Cost optimization

Reduce padding waste by bucketing by length or packing sequences. The mask itself is cheap.

---

## 14. Summary

### 14.1 Key takeaways

- An attention mask decides which query and key pairs may attend.
- Padding masks and causal masks are two patterns of the same tool and are combined with logical AND.
- Masks make batched results equal to single example results.

### 14.2 Important points to remember

- Mask conventions differ: Hugging Face 1 means keep and PyTorch key_padding_mask True means ignore and SDPA True means allowed.
- Mask padded positions in the loss and in pooling too.
- This closes the transformer building blocks. The next module covers complete transformer architectures starting with encoder-only models.

### 14.3 Quick revision

Attention masks generalise causal masking into one tool for hiding any unwanted positions. They make padded batches safe and also support sliding windows and packed sequences. This closes the transformer building blocks from the overall architecture through embeddings and residual connections and feed forward networks and masking. The next module covers complete transformer architectures starting with encoder-only models.

