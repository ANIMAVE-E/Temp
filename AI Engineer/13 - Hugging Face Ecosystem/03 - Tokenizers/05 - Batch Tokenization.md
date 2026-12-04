# Batch Tokenization

*AI Engineer › Hugging Face Ecosystem › Tokenizers* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/huggingface/batch-tokenization

The previous lesson covered truncation which cuts long sequences down. This final lesson of the Tokenizers module covers batch tokenization: passing a whole list of texts to the tokenizer in one call. Padding and truncation are applied to all of them together and you get one tensor the model can process in a single forward pass.

![A list of many separate texts needing encoding batch tokenization encoding them all together in one efficient call resulting in one consistent batch tensor ready for the model directly](../images/batch-tokenization/1785938743383-953369616.png)

*This is exactly what batch tokenization does: taking a whole list of separate texts and encoding them all together efficiently in one call into a single ready-to-use batch tensor.*

---

## 1. Introduction

### 1.1 What is it?

Batch tokenization means calling tokenizer(list_of_texts) instead of calling tokenizer(text) in a loop. The tokenizer returns input_ids and attention_mask for every text. With padding=True and return_tensors="pt" it returns a rectangular tensor of shape number of texts by length of the longest text.

### 1.2 Why does it exist?

Models process batches not single strings. A GPU runs one forward pass on 32 texts in about the time it takes for one. To build that batch every text must have the same length and the model must know which positions are padding. Batch tokenization does both in one call and the fast Rust tokenizer backend also processes the list faster than a Python loop would.

### 1.3 Why should you learn it?

This closes the Tokenizers module. Tokenization and special tokens and padding and truncation each handled one part of preparing text. Batch tokenization combines them in the single call you will use in almost every training and inference script from here on.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A printing press running an entire batch of pages together rather than printing one page at a time on a slow manual press finishes the job dramatically faster. Batch tokenization gives text encoding that same efficient all-at-once approach.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's nightly job scored two lakh product reviews. It tokenized each review in a Python loop and then sent each review to the model alone so the GPU sat mostly idle. Switching to batch tokenization with batches of 64 and one forward pass per batch cut the job from hours to minutes. Most of the gain came from batching the model calls and the faster tokenizer call helped too.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Tokenization and special tokens and padding and truncation each handle one piece of preparing text. Batch tokenization applies all of them together across many texts which is how real training and inference code prepares data.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Batch | A list of texts tokenized and processed together |
| padding=True | Pad every text to the longest one in this batch (same as padding="longest") |
| padding="max_length" | Pad every text to max_length even if all of them are short |
| Attention mask | 1 for real tokens and 0 for padding so the model ignores padded positions |
| Dynamic padding | Padding each batch only to its own longest text at training time usually with DataCollatorWithPadding |
| Fast tokenizer | A tokenizer backed by the Rust tokenizers library. Transformers 5 uses this backend by default |

### 3.2 Fundamental principles

Tokenizing one text at a time gives lists of different lengths that you must pad yourself before building a tensor. A batch call returns the padded tensor and attention mask directly and gives exactly the same token IDs as the loop.

![Tokenizing each text one at a time in a loop being slow and repetitive compared with batch tokenization encoding an entire list together efficiently in one call](../images/batch-tokenization/1785938745685-886328591.png)

*This comparison shows exactly why batch tokenization matters: real significant speed gained just by processing text the way it was actually designed to be processed.*

### 3.3 Important components

- The input list which holds every text in the batch.
- padding and truncation and max_length which are applied to every text in the same way.
- return_tensors="pt" which returns PyTorch tensors of shape batch size by sequence length.
- The attention mask which marks padding so it does not affect the model's output.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect a list of several texts needing encoding.
> - Pass the entire list into the tokenizer at once not one at a time.
> - The tokenizer applies padding and truncation consistently across the whole batch.
> - A single batch tensor is returned ready to feed directly into the model.

### 4.2 Internal processing

You collect a list of texts pass the whole list into the tokenizer at once padding and truncation apply consistently across the batch and a single batch tensor is then returned ready for the model.

![Collecting a list of several texts needing encoding passing the entire list into the tokenizer at once not one at a time tokenizer applying padding and truncation consistently across the whole batch single batch tensor returned ready to feed directly into the model](../images/batch-tokenization/1785938747406-414934693.png)

*This flow is exactly the practical process behind efficiently batch tokenizing many texts together.*

### 4.3 Data flow

Batch tokenization matters because it gives one correctly shaped tensor per batch with an attention mask. It produces the same IDs as a loop in less time. It also matches how models compute: one forward pass per batch instead of one per text.

![Why batch tokenization matters for real performance including being dramatically faster than tokenizing each text separately in a loop producing one consistent correctly shaped batch tensor and matching exactly how batch processing covered in the PyTorch category works](../images/batch-tokenization/1785938749065-867157380.png)

*Recognizing these benefits together is exactly what a developer needs to see why batch tokenization is the standard efficient way real production pipelines process text.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A training or inference pipeline needing to process many texts efficiently has batch tokenization encode an entire list together with consistent padding and truncation. One correctly shaped batch tensor produces directly letting the model process the entire batch together efficiently in one forward pass.

![A training or inference pipeline needing to process many texts efficiently batch tokenization encoding an entire list together with consistent padding and truncation one correctly shaped batch tensor produced directly model processes the entire batch together efficiently in one forward pass](../images/batch-tokenization/1785938750752-808641132.png)

*This end-to-end view is exactly how batch tokenization fits into a real efficient text processing pipeline at scale.*

### 5.2 Component interaction

- The next module covers Datasets starting with Loading Datasets from the Hugging Face Hub.
- This closes the Tokenizers module after tokenization and special tokens and padding and truncation.
- The Mapping lesson in the Datasets module applies a batched tokenizer call to a whole dataset with map(batched=True).

### 5.3 Scalability considerations

For very large datasets do not pass millions of texts in one call. Tokenize in chunks (Datasets map uses 1,000 rows per batch by default) and pad per training batch so memory stays bounded.

### 5.4 Where it fits in production

Production pipelines tokenize in batches that match the model batch size. Batch size is tuned so the GPU is busy without running out of memory.

---

## 6. Examples

### 6.1 Beginner example

Time a Python loop against one batch call on 20,000 short texts. Your numbers will differ by machine. On this run the batch call was about twice as fast for tokenization alone. The bigger win comes from feeding the model batches instead of single texts.

```python
import time
from transformers import AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("google-bert/bert-base-uncased")
texts = [f"Order number {i} from Jaipur was delivered on time and the customer was happy." for i in range(20000)]

start = time.perf_counter()
for t in texts:
    tokenizer(t, truncation=True, max_length=64)
loop_s = time.perf_counter() - start

start = time.perf_counter()
tokenizer(texts, truncation=True, max_length=64)
batch_s = time.perf_counter() - start

print(f"Loop : {loop_s:.2f} s")
print(f"Batch: {batch_s:.2f} s")
print(f"Batch was about {loop_s / batch_s:.0f}x faster")
```

```text
Loop : 0.52 s
Batch: 0.23 s
Batch was about 2x faster
```

### 6.2 Intermediate example

Use dynamic padding for training. Tokenize without padding first and let DataCollatorWithPadding pad each batch only to its own longest text. The first batch below is 7 tokens wide and the second is 14. Fixed padding would make every batch as wide as the longest text in the dataset.

```python
from transformers import AutoTokenizer, DataCollatorWithPadding

tokenizer = AutoTokenizer.from_pretrained("google-bert/bert-base-uncased")
texts = ["Nice.", "Fast delivery to Lucknow.", "Packing was poor and one item was missing from the box."]
features = [tokenizer(t, truncation=True, max_length=64) for t in texts]
print([len(f["input_ids"]) for f in features])

collator = DataCollatorWithPadding(tokenizer=tokenizer)
first_batch = collator(features[:2])
second_batch = collator(features[1:])
print(tuple(first_batch["input_ids"].shape), tuple(second_batch["input_ids"].shape))
```

```text
[4, 7, 14]
(2, 7) (2, 14)
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A review analytics pipeline sorts reviews by length and tokenizes them in batches of 64 with padding=True. Similar lengths in each batch mean very little padding so the GPU spends its time on real tokens. The whole catalogue is scored overnight on one GPU.

---

## 7. Code Implementation

### 7.1 Complete implementation

The script below tokenizes three reviews of different lengths in one call. It prints the batch shape and the attention mask and compares padding=True with padding="max_length". It also checks that the batch call gives exactly the same IDs as a loop. The output is from a real run.

```python
from transformers import AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("google-bert/bert-base-uncased")

texts = [
    "Great service.",
    "The order reached Chennai two days late and the box was damaged.",
    "Average quality for the price.",
]

batch = tokenizer(texts, padding=True, truncation=True, max_length=32, return_tensors="pt")
print("input_ids shape:", tuple(batch["input_ids"].shape))
print("attention_mask:")
print(batch["attention_mask"])

fixed = tokenizer(texts, padding="max_length", truncation=True, max_length=32, return_tensors="pt")
print("padding='max_length' shape:", tuple(fixed["input_ids"].shape))

one_by_one = [tokenizer(t)["input_ids"] for t in texts]
together = tokenizer(texts)["input_ids"]
print("Same ids as a loop:", one_by_one == together)
```

```text
input_ids shape: (3, 15)
attention_mask:
tensor([[1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
        [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
        [1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0]])
padding='max_length' shape: (3, 32)
Same ids as a loop: True
```

### 7.2 Code explanation

- Passing a list returns one row per text. With padding=True every row is padded to the longest text which is 15 tokens including [CLS] and [SEP].
- The attention mask shows real tokens as 1 and padding as 0. The first review has only 5 real tokens and 10 padding positions.
- padding="max_length" pads everything to 32 even though no text needs that much. That wastes compute and is only useful when a fixed shape is required.
- The final check proves batching does not change tokenization. It only changes how fast and in what shape you get the result.

### 7.3 Best coding practices

- Pass lists to the tokenizer instead of looping over single strings.
- Use padding=True (or dynamic padding with a data collator) rather than padding="max_length" unless you need a fixed shape.
- Always pass the attention mask to the model together with input_ids. The simplest way is model(**batch).
- Group texts of similar length in the same batch to reduce padding.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Transformers accepts lists through the same AutoTokenizer call used for single texts.
- Tokenizers is the Rust library doing the actual work. It can split work across CPU cores for batches.
- Datasets runs the tokenizer over batches of rows with map(batched=True) which the Datasets module covers.

### 8.2 Frameworks

The Trainer API in the Training Models module does not tokenize text itself. You tokenize the dataset in batches with map and Trainer then uses a data collator such as DataCollatorWithPadding to pad each training batch.

### 8.3 Tools

Python's time.perf_counter and a simple tokens per second count are enough to compare loop and batch tokenization on your own data.

### 8.4 When to use each

Use batch tokenization whenever you have more than a handful of texts. Keep single text calls for one off requests such as a single chat message.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- It returns one padded tensor and an attention mask ready for a forward pass.
- It gives the same IDs as a loop and runs faster on the Rust backend.
- It lets the model process many texts per forward pass which is where the big speed gain comes from.

### 9.2 Drawbacks

- Padding to the longest text wastes compute when lengths vary a lot within a batch.
- Very large batches need a lot of memory for the tokens and for the model's activations.

### 9.3 Trade-offs

Batch tokenization trades some memory for padding against much better throughput. Dynamic padding and grouping by length shrink that memory cost.

### 9.4 Common mistakes

- Looping over texts one at a time and sending each one to the model alone.
- Using padding="max_length" with a large max_length for every batch when padding=True would do.
- Forgetting to pass the attention mask so padded positions affect the output.

---

## 10. Best Practices

### 10.1 Industry standards

Teams tokenize datasets once with batched map and pad per batch with a data collator. They tune batch size to fill the GPU without running out of memory.

### 10.2 Optimization techniques

Sort or bucket texts by length before batching so each batch needs little padding.

### 10.3 Performance recommendations

Process very large datasets in chunks and cache the tokenized result so it is not recomputed on every run.

---

## 11. Real Company Usage

### 11.1 Hugging Face

The README of the tokenizers library says it can tokenize a GB of text in under 20 seconds on a server CPU. Batch calls are how Transformers takes advantage of that speed.

### 11.2 Hugging Face Datasets

Dataset.map with batched=True hands the tokenizer 1,000 rows at a time by default which is the standard way to tokenize a training set.

### 11.3 Sentence Transformers

SentenceTransformer.encode tokenizes and embeds texts in batches with a default batch_size of 32 and sorts texts by length first to reduce padding.

### 11.4 OpenAI

OpenAI's tiktoken library offers encode_batch for tokenizing many strings at once using several threads.

### 11.5 vLLM

The vLLM serving engine goes a step further with continuous batching. It adds and removes requests from the running batch at every generation step to keep the GPU busy.

### 11.6 Text Generation Inference

Hugging Face's Text Generation Inference server also batches incoming requests together on the GPU instead of serving them one by one.

### 11.7 Production architecture

A typical training pipeline tokenizes the dataset once with batched map and caches it. It then pads each training batch dynamically with a data collator. Serving systems batch incoming requests on the GPU as well.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Measure the difference between a loop and batch processing on both the tokenizer and the model.

### 12.2 Step-by-step implementation

1. Create 1,000 sample sentences of varying length.
2. Time tokenizing them one at a time in a loop and then as one list.
3. Tokenize them in batches of 32 with padding=True and count how many padding tokens each batch contains.
4. Sort the sentences by length first and count the padding again. Discuss the result.

### 12.3 Production-ready approach

A production ready approach tokenizes in batches and pads dynamically and groups texts by length. It processes large datasets in chunks and caches the tokenized output.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is passing only input_ids to the model and dropping the attention mask. Outputs for short texts in a padded batch then change depending on what else was in the batch.

### 13.2 Debugging techniques

When preprocessing is slow check whether the code loops over single texts. Also check whether padding="max_length" creates far more padding than needed.

### 13.3 Monitoring

Track tokens per second and the share of padding tokens per batch. A rising padding share means batches mix very different lengths.

### 13.4 Logging

Log batch size and average sequence length for each run so throughput changes can be explained.

### 13.5 Security

Apply the same access controls to tokenized data as to the raw text. Token IDs can be decoded straight back into the original text.

### 13.6 Cost optimization

Less padding and fewer forward passes mean fewer GPU hours for the same amount of text.

---

## 14. Summary

### 14.1 Key takeaways

- Batch tokenization passes a list of texts to the tokenizer in one call and returns one padded tensor with an attention mask.
- It gives the same IDs as a loop and is faster. The bigger gain is running the model on batches.
- Dynamic padding with a data collator and grouping by length keep padding small.

### 14.2 Important points to remember

- Pass lists not single strings in a loop.
- Always pass the attention mask with input_ids.
- The next module covers Datasets starting with Loading Datasets from the Hugging Face Hub.

### 14.3 Quick revision

Batch tokenization encodes a whole list of texts in one call and gives one padded tensor and attention mask ready for the model. The next module covers Datasets starting with loading real datasets from the Hugging Face Hub.

