# Tokenization Pipeline

*AI Engineer › Fine-Tuning › Dataset Preparation for LLMs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/tokenization-pipeline

The previous lesson covered JSONL which is the file format most fine-tuning data is stored in. This lesson covers the tokenization pipeline. It reads those records and turns them into the token IDs and labels and attention masks that a training loop actually consumes.

![Formatted text converted into token IDs becoming numeric input the model can process](../images/tokenization-pipeline/1785860896634-837703653.png)

*This is exactly what the tokenization pipeline does: it turns formatted text into the numeric representation a model can actually work with.*

---

## 1. Introduction

### 1.1 What is it?

The tokenization pipeline is the set of steps between a JSONL record and a training batch. It applies the chat template or prompt pattern and converts the text into token IDs with the model's tokenizer. It builds labels that mark which tokens the loss is computed on. It truncates examples that are too long and pads examples in a batch to the same length with an attention mask.

### 1.2 Why does it exist?

A model cannot read text. It reads integers that index rows of its embedding matrix. The training loop also needs more than IDs. It needs labels to know what to predict and an attention mask to know which positions are padding. The pipeline produces all three in a consistent way for every example so the model learns from exactly the text you intended.

### 1.3 Why should you learn it?

Many silent fine-tuning bugs live here. A wrong tokenizer gives nonsense IDs. A missing mask trains the model to repeat prompts. Truncation can cut off the very answer you wanted to teach. Understanding this pipeline also explains practical limits such as maximum sequence length and why padding wastes compute which the sequence packing lesson then fixes.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A postal system converts a written address into a specific numeric routing code before it can actually be processed by sorting machinery. Tokenization does this same conversion turning readable text into a form a model can process.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Feeding raw text into a model is not possible because the model only takes token IDs. Building IDs by hand for each project leads to small differences such as a missing end token or a different max length. A single tokenization pipeline applied to every example removes those differences.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Chat templates and the prompt completion format from earlier lessons decide what the text looks like. JSONL stores it. The tokenization pipeline is the final conversion that makes the text usable for training and it is where loss masking actually happens.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Tokenizer | The component that splits text into subword tokens and maps them to IDs. It must be the one that ships with the model |
| Token ID | The integer index of a token in the model's vocabulary |
| Labels | The target IDs for the loss. Positions set to -100 are ignored by PyTorch cross entropy |
| Loss masking | Setting labels to -100 for prompt or user tokens so only the response is learned |
| Attention mask | A list of 1s and 0s that marks real tokens with 1 and padding with 0 |
| Truncation | Cutting a sequence that is longer than the chosen max length |
| Padding | Adding pad tokens so all sequences in a batch have the same length. Dynamic padding pads only to the longest example in the batch |

### 3.2 Fundamental principles

Modern LLM tokenizers are subword tokenizers built with methods such as byte pair encoding (BPE). Common words become one token and rare words are split into pieces so any text can be encoded. Three principles follow for fine-tuning. Use the exact tokenizer of the base model because IDs mean nothing across models. Build input_ids and labels and attention_mask together so they always line up. Decide truncation on purpose because a cut answer teaches the model to stop mid sentence.

![Manual inconsistent tokenization letting errors creep in compared with an automated pipeline staying consistent and reliable](../images/tokenization-pipeline/1785860898926-274306847.png)

*This comparison is exactly why an automated pipeline matters: consistency here is essential for a model to actually learn correctly.*

### 3.3 Important components

- The tokenizer covered in this lesson as what actually performs the conversion.
- Token IDs covered here as the numeric representation the model actually receives.
- Padding and truncation covered here as what handles sequences of varying length.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take chat templated text ready for processing.
> - The tokenizer splits this text into individual tokens.
> - Each token is converted into its corresponding numeric ID.
> - The result is ready to be used directly as model input.

### 4.2 Internal processing

For each record the pipeline renders the text and tokenizes the prompt part and the response part. It joins them into input_ids and builds labels with -100 for the prompt and the real IDs for the response. It appends the end of sequence token and truncates both lists to the max length. At batch time a data collator pads every sequence to the longest one in the batch. It sets padded labels to -100 and padded attention mask positions to 0.

![Chat templated text split into tokens by a tokenizer converted to numeric IDs ready as model input](../images/tokenization-pipeline/1785860900529-346937273.png)

*This flow is exactly the standard tokenization pipeline pattern converting readable text step by step into model-ready numeric form.*

### 4.3 Data flow

In practice the steps are applied with datasets.map over the whole dataset once and cached. The padding step runs later in the data collator for each batch. Many models have no pad token so a common choice is to reuse the end of sequence token for padding. That is safe as long as padded positions are masked with -100 in the labels as shown in section 7.

![Pipeline steps including text normalization tokenization itself and padding or truncation to fit length](../images/tokenization-pipeline/1785860902402-15591397.png)

*These are exactly the standard steps a tokenization pipeline typically performs before data is ready for training.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Raw formatted examples go through a tokenization pipeline producing token ID sequences fed directly into model training.

![Raw formatted examples going through a tokenization pipeline producing token ID sequences fed into model training](../images/tokenization-pipeline/1785860904226-76328431.png)

*This end-to-end view is exactly how the tokenization pipeline fits within the broader dataset preparation covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers sequence packing which removes the padding waste this lesson creates by joining short examples into full length sequences.
- Chat templates and JSONL from earlier lessons are the steps right before this one.
- The tokenization and subword tokenization lessons in the Deep Learning Fundamentals course explain how BPE builds a vocabulary.
- The causal language modeling loss lesson in Module 9 explains how the -100 labels are ignored in the loss.

### 5.3 Scalability considerations

Tokenization runs once per example so use batched=True and num_proc in datasets.map to use all CPU cores. Cache the tokenized dataset so a restarted run does not tokenize again. Hugging Face fast tokenizers are written in Rust and handle millions of examples in minutes.

### 5.4 Where it fits in production

In production the tokenized dataset is saved with the tokenizer name and max length in its metadata. Before training a script reports the token length distribution and the number of examples that will be truncated so nobody is surprised mid run.

---

## 6. Examples

### 6.1 Beginner example

A beginner example tokenizes a sentence with the GPT-2 tokenizer and shows the subword pieces. Notice that Ġ marks a leading space and that the rare word is split.

```python
from transformers import AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("gpt2")
print(tokenizer.tokenize("Tokenization splits Bengaluru"))
print(tokenizer("Tokenization splits Bengaluru")["input_ids"])
```

```text
['Token', 'ization', 'Ġsplits', 'ĠBengal', 'uru']
[30642, 1634, 30778, 28630, 14717]
```

### 6.2 Intermediate example

An intermediate example pads a batch of two different lengths. The shorter row gets pad tokens and zeros in its attention mask.

```python
from transformers import AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("gpt2")
tokenizer.pad_token = tokenizer.eos_token
batch = tokenizer(["Hi there", "A much longer second sentence"], padding=True)
print(batch["attention_mask"])
```

```text
[[1, 1, 0, 0, 0], [1, 1, 1, 1, 1]]
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team fine-tunes Llama 3 8B on support chats. The pipeline applies the model's chat template and tokenizes with its own tokenizer. It masks system and user turns with -100 and uses a max length of 4,096 tokens. A report before training shows that 1.2 percent of chats are longer than that so the team trims their oldest turns instead of cutting the final answer.

---

## 7. Code Implementation

### 7.1 Complete implementation

The code below is a small but complete pipeline. It tokenizes prompt completion records with the GPT-2 tokenizer and masks the prompt and truncates. It then pads a batch with a custom collator that builds input_ids and labels and attention_mask as PyTorch tensors.

```python
import torch
from datasets import Dataset
from transformers import AutoTokenizer

MAX_LENGTH = 32

tokenizer = AutoTokenizer.from_pretrained("gpt2")
tokenizer.pad_token = tokenizer.eos_token

raw = Dataset.from_list([
    {"prompt": "Question: What is 2 + 2?\nAnswer:", "completion": " 4"},
    {"prompt": "Question: Name the largest planet.\nAnswer:", "completion": " Jupiter is the largest planet."},
])

def tokenize(example):
    prompt_ids = tokenizer(example["prompt"])["input_ids"]
    completion_ids = tokenizer(example["completion"])["input_ids"] + [tokenizer.eos_token_id]
    input_ids = (prompt_ids + completion_ids)[:MAX_LENGTH]
    labels = ([-100] * len(prompt_ids) + completion_ids)[:MAX_LENGTH]
    return {"input_ids": input_ids, "labels": labels}

tokenized = raw.map(tokenize, remove_columns=raw.column_names)
print("lengths:", [len(x) for x in tokenized["input_ids"]])

def collate(batch):
    longest = max(len(x["input_ids"]) for x in batch)
    input_ids, labels, attention_mask = [], [], []
    for x in batch:
        gap = longest - len(x["input_ids"])
        input_ids.append(x["input_ids"] + [tokenizer.pad_token_id] * gap)
        labels.append(x["labels"] + [-100] * gap)
        attention_mask.append([1] * len(x["input_ids"]) + [0] * gap)
    return {"input_ids": torch.tensor(input_ids),
            "labels": torch.tensor(labels),
            "attention_mask": torch.tensor(attention_mask)}

batch = collate([tokenized[0], tokenized[1]])
for name, tensor in batch.items():
    print(name, tuple(tensor.shape))
print("labels row 0:", batch["labels"][0].tolist())
print("mask row 0:  ", batch["attention_mask"][0].tolist())
print("trained text:", repr(tokenizer.decode([t for t in tokenized[1]["labels"] if t != -100])))
```

```text
lengths: [13, 17]
input_ids (2, 17)
labels (2, 17)
attention_mask (2, 17)
labels row 0: [-100, -100, -100, -100, -100, -100, -100, -100, -100, -100, -100, 604, 50256, -100, -100, -100, -100]
mask row 0:   [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0]
trained text: ' Jupiter is the largest planet.<|endoftext|>'
```

### 7.2 Code explanation

- GPT-2 has no pad token so the end of sequence token is reused for padding. This is safe because padded label positions are set to -100.
- tokenize builds input_ids as prompt plus completion plus the end token and builds labels with -100 over the prompt. Both are truncated to MAX_LENGTH together so they stay aligned.
- raw.map applies tokenize to every record and removes the text columns. The two examples have 13 and 17 tokens.
- collate pads both rows to 17 tokens. Row 0 trains only on token 604 which is " 4" and on the end token 50256. Its last four positions are padding with label -100 and mask 0.
- Decoding the trained labels of row 1 shows exactly the text the model learns which is the answer and the end token.

### 7.3 Best coding practices

- Always load the tokenizer from the same checkpoint as the model with AutoTokenizer.from_pretrained.
- Build input_ids and labels and attention_mask in one function so they cannot drift apart.
- Use dynamic padding in the collator instead of padding everything to the max length.
- Decode a few examples after tokenization and read the trained part to confirm the masking.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face tokenizers provides fast Rust based tokenizers used by transformers.
- Hugging Face transformers AutoTokenizer loads the exact tokenizer for any model on the Hub.
- tiktoken is OpenAI's fast BPE library for counting tokens with OpenAI encodings.
- SentencePiece is Google's library used to train and run tokenizers for models such as T5 and Gemma.

### 8.2 Frameworks

Hugging Face TRL SFTTrainer runs this whole pipeline for you. It applies the chat template and tokenizes and masks prompt or user tokens with completion_only_loss or assistant_only_loss and pads or packs batches. transformers also ships DataCollatorForSeq2Seq which pads labels with -100.

### 8.3 Tools

A short script that plots or prints the token length of every example is the most useful tool here. It shows how many examples will be truncated at a given max length and how much padding a batch will carry.

### 8.4 When to use each

Use the model's own tokenizer every time. Use TRL when you want the standard pipeline with little code. Write your own map function and collator as in section 7 when you need custom masking such as training only on the final assistant turn.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- An automated pipeline processes every example the same way.
- It reports examples that exceed the max length before training begins.
- Loss masking lets the model learn only the responses you care about.

### 9.2 Drawbacks

- Tokenization adds a processing step that must be correct for every example.
- Using the wrong tokenizer for a model produces meaningless results without any error.
- Padding wastes compute on positions that carry no learning signal.

### 9.3 Trade-offs

The pipeline trades some upfront processing time for consistent and correctly masked training data. Longer max lengths keep more of each example but cost more memory per batch.

### 9.4 Common mistakes

- Using a tokenizer that does not match the target model.
- Not checking token counts so examples are silently truncated and lose their answers.
- Forgetting to set padded labels to -100 when pad and end token share the same ID.
- Adding special tokens twice by applying a chat template and then tokenizing with add_special_tokens=True.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses the exact tokenizer paired with the model and masks non response tokens from the loss.

### 10.2 Optimization techniques

Check the token length distribution across the dataset before training and choose a max length that covers nearly all examples without wasting memory.

### 10.3 Performance recommendations

Tokenize with batched=True and several processes and use dynamic padding or packing so batches carry as little padding as possible.

---

## 11. Real Company Usage

### 11.1 Google

Google released SentencePiece in 2018. It trains subword tokenizers directly from raw text without language specific pre-processing and is used by models such as T5 and Gemma.

### 11.2 OpenAI

OpenAI open sourced tiktoken for its BPE tokenizers. Different model generations use different encodings such as cl100k_base and o200k_base so token counts change between models.

### 11.3 Meta

Meta moved from a 32,000 token SentencePiece vocabulary in Llama 2 to a 128,000 token vocabulary in Llama 3. Meta reported that the larger vocabulary encodes text more efficiently which means fewer tokens for the same text.

### 11.4 Hugging Face

Hugging Face built the tokenizers library in Rust so tokenizing a large dataset takes minutes rather than hours. It also aligns tokens back to character positions which helps with masking.

### 11.5 Sarvam AI

Sarvam AI built its Sarvam-1 model (2024) with a tokenizer designed for Indian languages. It reported needing far fewer tokens per word for Indic scripts than English focused tokenizers which lowers training and inference cost.

### 11.6 Microsoft

Microsoft's Phi-3 mini technical report notes that the model reuses the Llama 2 tokenizer. This is a reminder that the tokenizer is part of the model contract and must travel with it.

### 11.7 Production architecture

A typical production pipeline renders and tokenizes and masks every example once with the model's own tokenizer. It caches the result and reports the length distribution and pads or packs per batch at training time.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a tokenization pipeline for a small chat dataset that trains only on assistant turns and report the token length distribution.

### 12.2 Step-by-step implementation

1. Load a tokenizer from a small model and set a pad token if it has none.
2. Tokenize ten prompt completion records with labels masked over the prompt as in section 7.
3. Print the token length of each example and pick a max length.
4. Write a collator with dynamic padding and check the tensor shapes.
5. Decode the trained labels of two examples and confirm only the answers are trained.

### 12.3 Production-ready approach

A production ready approach uses the model's own tokenizer and builds labels with masking. It reports truncation before training and uses dynamic padding or packing and records the tokenizer and max length with every run.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a tokenizer mismatch between training and inference. Others are labels not aligned with input_ids after truncation and end tokens masked by accident because they share an ID with padding.

### 13.2 Debugging techniques

When model output looks garbled confirm the tokenizer used in training matches the one at inference. When the model never stops generating decode a training example and check that the end token is present and trained.

### 13.3 Monitoring

Track token count distributions across the dataset watching for examples unexpectedly close to or exceeding the context window.

### 13.4 Logging

Log tokenizer version and configuration alongside every training run for full traceability.

### 13.5 Security

Make sure truncation does not cut away important instructions or safety rules from long examples. Truncate from the oldest history and never from the system message or the final answer.

### 13.6 Cost optimization

Efficient tokenization and batching reduce preprocessing time and cost across large datasets.

---

## 14. Summary

### 14.1 Key takeaways

- The tokenization pipeline converts formatted text into the numeric tokens a model actually processes.
- Using the exact tokenizer matching the target model is essential.
- Padding and truncation handle the natural variation in example length.

### 14.2 Important points to remember

- Always match the tokenizer exactly to the target model.
- Check token counts against the max length before training.
- Mask prompt and padding positions with -100 in the labels.
- The next lesson covers sequence packing which joins short examples to remove padding waste.

### 14.3 Quick revision

The tokenization pipeline turns formatted text into input_ids and labels and attention masks using the exact tokenizer for the model. Prompt and padding positions are masked with -100 and truncation is checked before training. The next lesson covers sequence packing which joins short examples to remove padding waste.

