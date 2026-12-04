# Sequence Packing

*AI Engineer › Fine-Tuning › Dataset Preparation for LLMs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/sequence-packing

The previous lesson covered the tokenization pipeline which pads short examples so a batch has one length. This lesson covers sequence packing. It is a technique that fills that padding with real examples so training compute is not wasted when most examples are shorter than the maximum sequence length.

![A short example one and a short example two packed together into one full sequence](../images/sequence-packing/1785861025518-968364250.png)

*This is exactly what sequence packing does: it combines multiple short examples into one full-length sequence avoiding wasted space.*

---

## 1. Introduction

### 1.1 What is it?

Sequence packing places several short tokenized examples one after another in a single row of up to the maximum sequence length instead of giving each example its own padded row. A packed row of 2,048 tokens might hold ten chat examples of about 200 tokens each.

### 1.2 Why does it exist?

Padding exists only to make rows equal in length. Pad tokens are masked out of the loss but the GPU still runs the model over them. If the max length is 2,048 and the average example is 300 tokens then most of every padded row is wasted work. Packing turns that waste into more examples per step.

### 1.3 Why should you learn it?

Instruction and chat datasets are full of short examples so packing often cuts fine-tuning time a lot. Hugging Face and IBM reported up to about twice the training throughput from packing with FlashAttention. It is also easy to get wrong. Done naively it lets examples see each other which changes what the model learns. Knowing the difference is what this lesson is about.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Shipping many small boxes separately wastes truck space compared to packing them efficiently together into fewer fully loaded trucks. Sequence packing does this same efficient packing for short training examples.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A dataset of 100,000 short support replies padded to 2,048 tokens spends most of its GPU hours on pad tokens that teach the model nothing. Packing fills those slots with more examples so the same number of training steps covers far more data and the cloud bill drops.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The tokenization pipeline from the previous lesson used padding to handle different lengths. Dynamic padding reduces waste but still pads every short example up to the longest one in its batch. Sequence packing removes most of the remaining waste.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Packing | Placing several short examples into one training row of up to the max length |
| Padding efficiency | The share of token slots in a batch that hold real tokens rather than padding |
| Naive packing | Concatenating examples with an end of sequence token between them and chunking. Every token can attend to earlier examples in the row |
| Cross contamination | Tokens of one example attending to tokens of an unrelated example packed before it |
| Block diagonal mask | An attention mask that is causal inside each example and blocks attention between examples |
| Position IDs reset | Restarting position IDs at 0 for each packed example. FlashAttention uses these boundaries to keep examples separate |
| Bin packing | Choosing which examples share a row. Strategies such as first fit decreasing waste little space and never split an example |

### 3.2 Fundamental principles

Without packing short examples waste padding space. With packing the row length is used well but two questions must be answered. First does an example get split across rows. Splitting is acceptable for pre-training on long documents but for fine-tuning it can separate a prompt from its answer so bin packing that keeps whole examples is preferred. Second can examples see each other. GPT-3 style naive packing allows it and relies on the end of text token as a separator. For fine-tuning the cleaner choice is to block attention between examples so each one trains exactly as if it were alone.

![Without packing short examples wasting padding space compared with packing using sequence length efficiently](../images/sequence-packing/1785861027556-611237592.png)

*This comparison is exactly why sequence packing matters: it turns wasted padding space into genuinely useful training signal.*

### 3.3 Important components

- Packing itself covered in this lesson as combining short examples into full sequences.
- Boundary markers covered here as what keeps packed examples distinct from each other.
- Attention masking covered here as what prevents examples from improperly influencing each other.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Many short examples are available each well under the maximum sequence length.
> - They are concatenated together up to that maximum length.
> - Boundary markers keep each original example distinct within the packed sequence.
> - The result is an efficient fully packed sequence for training.

### 4.2 Internal processing

With boundary aware packing each packed row carries input_ids and labels and position_ids that restart at 0 for every example. Attention kernels such as FlashAttention 2 read those boundaries and compute attention only inside each example. This matches a block diagonal causal mask but without ever building the full mask. The label of the first token of each example is set to -100 so the last token of one example is never trained to predict the first token of the next. The Hugging Face DataCollatorWithFlattening does exactly this.

![Many short examples concatenated up to max length boundary markers keeping them distinct producing efficient packed sequences](../images/sequence-packing/1785861029306-181446227.png)

*This flow is exactly the standard sequence packing pattern making full use of available sequence length.*

### 4.3 Data flow

Without care a model attends across unrelated packed examples. A math question might be answered with words from a recipe packed before it. Proper masking keeps each example isolated so the packed run learns the same thing as an unpacked run only faster.

![Without care a model attending across unrelated packed examples compared with proper masking keeping each example isolated](../images/sequence-packing/1785861030963-31984178.png)

*This is exactly why proper masking is essential: packing without it risks letting unrelated examples improperly influence each other.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Short examples go through a sequence packing process producing fully utilized sequence length and more efficient training.

![Short examples going through sequence packing producing fully utilized sequence length and more efficient training](../images/sequence-packing/1785861032645-756350625.png)

*This end-to-end view is exactly how sequence packing fits within the broader dataset preparation covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers dataset shuffling which decides the order in which examples and packed rows are seen.
- Packing builds on the tokenization pipeline from the previous lesson and replaces most of its padding.
- The flash attention lesson in Module 11 explains the attention kernel that makes boundary aware packing fast.
- The mini batches and gradient accumulation lessons in Module 8 matter here because packing changes how many examples a batch holds.

### 5.3 Scalability considerations

Packing pays off most when examples are much shorter than the max length and the dataset is large. It also changes the number of examples per step. A packed batch of 8 rows may hold 60 examples so the number of optimiser steps per epoch drops and learning rate schedules and logging should be checked.

### 5.4 Where it fits in production

In production packing is usually a single config switch in the training framework. Teams turn it on for short chat or instruction data and check the loss curve against an unpacked baseline on a small run before trusting it.

---

## 6. Examples

### 6.1 Beginner example

A beginner example compares two short examples padded separately with the same two examples packed into one row.

```text
max length 8, pad token P

padded:  [A1 A2 A3 P  P  P  P  P ]   3 real tokens of 8
         [B1 B2 B3 B4 P  P  P  P ]   4 real tokens of 8
packed:  [A1 A2 A3 B1 B2 B3 B4 P ]   7 real tokens of 8
position [0  1  2  0  1  2  3  - ]
```

### 6.2 Intermediate example

An intermediate example enables packing in Hugging Face TRL. Recent TRL versions keep examples whole and pass position IDs so that FlashAttention keeps them separate. It needs a model loaded with a FlashAttention style kernel and a GPU.

```python
from trl import SFTConfig

config = SFTConfig(
    output_dir="out",
    max_length=2048,
    packing=True,
    per_device_train_batch_size=4,
)
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team fine-tunes a 7B model on 200,000 support replies that average about 250 tokens with a max length of 2,048. Padded rows were roughly 85 percent padding. With boundary aware packing each row holds about eight replies so an epoch needs far fewer steps. The team confirms on a small run that the validation loss matches the unpacked run before using packing for the full job.

---

## 7. Code Implementation

### 7.1 Complete implementation

The code below packs five tokenized examples with first fit decreasing so no example is split. It builds position_ids that restart for each example and sets the first label of each example to -100. A tiny attention layer then shows that the second example gives exactly the same output as when it runs alone with a block diagonal mask but not with a plain causal mask.

```python
import torch

MAX_LENGTH = 16

examples = [
    {"input_ids": [11, 12, 13, 14, 15, 16, 17, 18, 19], "labels": [-100, -100, -100, 14, 15, 16, 17, 18, 19]},
    {"input_ids": [21, 22, 23, 24], "labels": [-100, -100, 23, 24]},
    {"input_ids": [31, 32, 33, 34, 35, 36], "labels": [-100, -100, 33, 34, 35, 36]},
    {"input_ids": [41, 42, 43], "labels": [-100, 42, 43]},
    {"input_ids": [51, 52, 53, 54, 55], "labels": [-100, -100, 53, 54, 55]},
]

def pack_first_fit_decreasing(examples, max_length):
    bins = []
    for ex in sorted(examples, key=lambda x: len(x["input_ids"]), reverse=True):
        size = len(ex["input_ids"])
        if size > max_length:
            continue
        for b in bins:
            if b["used"] + size <= max_length:
                b["items"].append(ex)
                b["used"] += size
                break
        else:
            bins.append({"items": [ex], "used": size})
    return bins

def flatten(bin_):
    input_ids, labels, position_ids, seq_ids = [], [], [], []
    for seq, ex in enumerate(bin_["items"]):
        input_ids += ex["input_ids"]
        labels += [-100] + ex["labels"][1:]
        position_ids += list(range(len(ex["input_ids"])))
        seq_ids += [seq] * len(ex["input_ids"])
    return {"input_ids": input_ids, "labels": labels, "position_ids": position_ids, "seq_ids": seq_ids}

def block_causal_mask(seq_ids):
    s = torch.tensor(seq_ids)
    same_example = s[:, None] == s[None, :]
    causal = torch.tril(torch.ones(len(s), len(s), dtype=torch.bool))
    return same_example & causal

bins = pack_first_fit_decreasing(examples, MAX_LENGTH)
total_tokens = sum(len(ex["input_ids"]) for ex in examples)
print(f"unpacked: {len(examples)} rows x {MAX_LENGTH} = {len(examples) * MAX_LENGTH} slots for {total_tokens} tokens")
print(f"packed:   {len(bins)} rows x {MAX_LENGTH} = {len(bins) * MAX_LENGTH} slots for {total_tokens} tokens")

packed = [flatten(b) for b in bins]
print("row 0 input_ids:   ", packed[0]["input_ids"])
print("row 0 position_ids:", packed[0]["position_ids"])
print("row 0 labels:      ", packed[0]["labels"])

torch.manual_seed(0)
dim = 8
embed = torch.nn.Embedding(100, dim)
wq, wk, wv = (torch.nn.Linear(dim, dim) for _ in range(3))

def attention(ids, mask):
    x = embed(torch.tensor(ids))
    scores = wq(x) @ wk(x).T / dim ** 0.5
    scores = scores.masked_fill(~mask, float("-inf"))
    return torch.softmax(scores, dim=-1) @ wv(x)

row = packed[0]
packed_out = attention(row["input_ids"], block_causal_mask(row["seq_ids"]))
second = [i for i, s in enumerate(row["seq_ids"]) if s == 1]
alone_ids = [row["input_ids"][i] for i in second]
alone_out = attention(alone_ids, torch.tril(torch.ones(len(second), len(second), dtype=torch.bool)))
print("second example same as alone with block mask:", torch.allclose(packed_out[second], alone_out, atol=1e-6))
n = len(row["seq_ids"])
plain_out = attention(row["input_ids"], torch.tril(torch.ones(n, n, dtype=torch.bool)))
print("second example same as alone with plain causal mask:", torch.allclose(plain_out[second], alone_out, atol=1e-6))
```

```text
unpacked: 5 rows x 16 = 80 slots for 27 tokens
packed:   2 rows x 16 = 32 slots for 27 tokens
row 0 input_ids:    [11, 12, 13, 14, 15, 16, 17, 18, 19, 31, 32, 33, 34, 35, 36]
row 0 position_ids: [0, 1, 2, 3, 4, 5, 6, 7, 8, 0, 1, 2, 3, 4, 5]
row 0 labels:       [-100, -100, -100, 14, 15, 16, 17, 18, 19, -100, -100, 33, 34, 35, 36]
second example same as alone with block mask: True
second example same as alone with plain causal mask: False
```

### 7.2 Code explanation

- pack_first_fit_decreasing sorts examples from longest to shortest and puts each into the first row with room. Examples longer than the max length are skipped rather than split.
- Five examples padded to 16 tokens need 80 slots for 27 real tokens. Packed they need 32 slots. Even dynamic padding to the longest example would need 45.
- flatten joins the examples and restarts position_ids at 0 for each one. It sets the first label of each example to -100 just as DataCollatorWithFlattening does.
- block_causal_mask allows a token to attend only to earlier tokens of its own example.
- The attention check proves the point. With the block mask the second example matches its standalone output. With a plain causal mask it attends to the first example and the result changes.

### 7.3 Best coding practices

- Prefer packing that keeps examples whole and isolates them with position IDs or a block diagonal mask.
- Mask the first label of each packed example so no token learns to predict across a boundary.
- Use the framework's built in packing rather than writing attention masks yourself.
- Compare a short packed run with an unpacked run to confirm the loss behaves the same.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face TRL SFTConfig has a packing option for SFTTrainer.
- Hugging Face transformers has DataCollatorWithFlattening which packs a batch into one row with restarted position IDs.
- Axolotl has a sample_packing option and Unsloth and LLaMA-Factory offer packing settings too.

### 8.2 Frameworks

Boundary aware packing depends on the attention kernel. FlashAttention 2 and similar variable length kernels accept the example boundaries directly. With the plain eager attention path a packed row may fall back to naive packing so check the framework docs for the attention implementation you need.

### 8.3 Tools

Measure padding efficiency before and after packing as in section 7 and track tokens per second in the training logs. These two numbers show whether packing is worth it for your dataset.

### 8.4 When to use each

Use boundary aware packing for fine-tuning on many short examples. Naive concatenate and chunk packing is common for pre-training on long documents. Skip packing when most examples are already close to the max length.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Sequence packing can meaningfully reduce training time and cost for short-example datasets.
- It makes fuller use of available sequence length rather than wasting it on padding.

### 9.2 Drawbacks

- Packing adds implementation complexity around masks and position IDs.
- Naive packing lets examples attend to each other which can hurt fine-tuning quality.
- Boundary aware packing needs a supported attention kernel and usually a GPU that supports it.

### 9.3 Trade-offs

Sequence packing trades some setup complexity for much higher training throughput. It also changes examples per step so learning rate and step counts may need a second look.

### 9.4 Common mistakes

- Packing fine-tuning examples without isolating them so they influence each other.
- Splitting examples across rows so a prompt and its answer land in different rows.
- Forgetting that packing changes the number of optimiser steps per epoch.
- Applying packing when examples are already long and gaining little.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice is to pack short fine-tuning examples with boundary aware attention and keep each example whole.

### 10.2 Optimization techniques

Measure the actual throughput gain from packing on your dataset and check that a short packed run reaches the same validation loss as an unpacked run.

### 10.3 Performance recommendations

Use the built in packing support of an established framework together with FlashAttention rather than writing masking logic from scratch.

---

## 11. Real Company Usage

### 11.1 Google

Google's T5 paper (2019) packed multiple short pre-training sequences into each 512 token entry of a batch to use compute efficiently.

### 11.2 OpenAI

OpenAI's GPT-3 paper (2020) trained on full 2,048 token sequences with multiple documents packed into one sequence. It did not mask attention across documents and used the end of text token as a separator which is naive packing.

### 11.3 Meta

Meta's Llama 3 paper (2024) states that pre-training used an attention mask that prevents self attention between different documents in the same sequence which is boundary aware packing.

### 11.4 Graphcore

Graphcore researchers published "Efficient Sequence Packing without Cross-contamination" (2021). They showed that BERT pre-training data was mostly padding and that packing with proper masking gave about a two times speed up without changing results.

### 11.5 IBM and Hugging Face

IBM and Hugging Face added DataCollatorWithFlattening to transformers in 2024. Their write up reported up to about two times higher training throughput from packing with FlashAttention 2 and restarted position IDs.

### 11.6 Axolotl

The open source Axolotl fine-tuning framework offers a sample_packing option that packs examples into rows and is widely used for community fine-tunes.

### 11.7 Production architecture

A typical production system turns on boundary aware packing for short example datasets. It runs with FlashAttention and compares a packed pilot run against an unpacked baseline before the full job.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a packing tool for a tokenized dataset and measure how much padding it removes.

### 12.2 Step-by-step implementation

1. Tokenize 100 short examples with the pipeline from the previous lesson.
2. Pack them with first fit decreasing into rows of a chosen max length.
3. Build position_ids that restart for each example and mask the first label of each example.
4. Compute padding efficiency for padded rows and for packed rows.
5. Use the attention check from section 7 to confirm one packed example matches its standalone output.

### 12.3 Production-ready approach

A production ready approach uses the framework's built in boundary aware packing with FlashAttention. It measures throughput and padding efficiency and validates against an unpacked run.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is packing that silently falls back to plain causal attention so examples leak into each other. Others are examples split mid answer and a learning rate schedule tuned for the unpacked step count.

### 13.2 Debugging techniques

When a packed run behaves differently from an unpacked one check the attention implementation in the logs and print the position_ids of one packed row. They should restart at 0 at every example boundary.

### 13.3 Monitoring

Track training throughput before and after enabling packing confirming it delivers the expected efficiency gain.

### 13.4 Logging

Log the packing strategy and max length and attention implementation and the measured padding efficiency for each run.

### 13.5 Security

Ensure packed examples from different sources or sensitivity levels are not inadvertently combined without proper isolation.

### 13.6 Cost optimization

Sequence packing directly reduces training compute cost by eliminating wasted padding for short-example datasets.

---

## 14. Summary

### 14.1 Key takeaways

- Sequence packing combines short examples into full-length sequences avoiding wasted padding.
- Proper attention masking is essential to keep packed examples properly isolated.
- It can meaningfully reduce training time and cost for short-example datasets.

### 14.2 Important points to remember

- Isolate packed examples with restarted position IDs or a block diagonal mask.
- Keep examples whole and mask the first label of each one.
- Confirm packing actually gives a meaningful speed up for the dataset.
- The next lesson covers dataset shuffling which presents examples in a random order.

### 14.3 Quick revision

Sequence packing combines short examples into full-length sequences with proper attention masking meaningfully reducing wasted training compute. The next lesson covers dataset shuffling presenting examples in a randomized order.

