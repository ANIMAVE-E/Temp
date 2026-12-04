# Vocabulary

*AI Engineer › Deep Learning Fundamentals › Large Language Models (LLMs)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/vocabulary

The previous lesson covered subword tokenization splitting words into pieces. This lesson covers vocabulary the full fixed set of pieces a language model actually knows about.

![Every token a model knows forming its fixed finite vocabulary](../images/vocabulary/1785844118076-669254024.png)

*This is exactly what a vocabulary is: the complete fixed set of tokens a model is able to recognize and generate.*

---

## 1. Introduction

### 1.1 What is it?

A vocabulary is the fixed complete list of tokens a language model and its tokenizer are able to recognize and use.

### 1.2 Why does it exist?

A vocabulary exists because a model needs a fixed finite set of possible tokens to work with rather than an unlimited and unpredictable range of possibilities.

### 1.3 Why should you learn it?

The vocabulary directly shapes how efficiently a model processes text making it an important concept for understanding cost performance and model behavior.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A dictionary contains a fixed complete list of every word a language officially recognizes. A model's vocabulary works the same way listing every token the model is able to recognize and use.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a language model for a specialized domain like medicine or law finds that a general vocabulary splits important domain terms into many small inefficient pieces. Understanding vocabulary design helps them choose or build a better fit.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a well-defined vocabulary a tokenizer would have no consistent way to decide which tokens to use making text processing unpredictable and unreliable.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Vocabulary | The full fixed list of tokens a model and tokenizer recognize |
| Vocabulary size (V) | The total number of tokens included in the vocabulary such as 50,257 for GPT-2 |
| Special tokens | Reserved vocabulary entries with specific roles like marking the end of text padding or the turns of a chat |
| Embedding matrix | A V by d table of learned vectors with one row per vocabulary entry. d is the model's hidden size |
| Output layer (LM head) | The final layer that gives one score (logit) per vocabulary entry when predicting the next token |

### 3.2 Fundamental principles

The vocabulary is a fixed list of every known token. Each token has a unique position or ID. The tokenizer uses this list to turn text into IDs and the model uses the same IDs to pick rows of its embedding matrix. Because the list is fixed the model can only ever read or write tokens that are in it.

![A vocabulary as a fixed list of every known token each with a unique ID used by the tokenizer to assign IDs to text](../images/vocabulary/1785775121359-857987509.png)

*This fixed list is exactly what the tokenizer covered in the previous two lessons relies on to convert text into token IDs.*

### 3.3 Important components

- The full list of subword tokens the vocabulary contains.
- Special tokens reserved for roles like marking sequence boundaries.
- The vocabulary size a key design choice affecting model behavior.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Choose a target vocabulary size such as 32,000 or 128,000.
> - Run a subword algorithm such as BPE over a large training corpus until the vocabulary reaches that size.
> - Reserve special tokens such as end of text and padding.
> - Assign each entry a unique numeric ID and save the vocabulary (and merge rules) with the model.
> - Use exactly this vocabulary for every future tokenization of text for this model.

### 4.2 Internal processing

Internally the vocabulary is just a lookup table mapping each known token string to a unique number and the tokenizer refers to this table for every piece of text it processes.

### 4.3 Data flow

Tokens produced by the tokenizer flow into a vocabulary lookup that converts each token into its corresponding numeric ID for the model.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A small vocabulary has fewer entries so each word is split into more pieces and sequences get longer. A large vocabulary keeps more words whole so sequences are shorter but the embedding and output layers grow. The size of each of those layers is V × d. For GPT-2 small that is 50,257 × 768 which is about 38.6 million parameters out of roughly 124 million in the whole model. For a model with 128,256 tokens and hidden size 4,096 such as Llama 3 8B one such matrix holds about 525 million parameters.

![A small vocabulary having fewer tokens to manage but more splitting and a large vocabulary having less splitting but more tokens to manage as the trade-off in choosing vocabulary size](../images/vocabulary/1785775122808-689900194.png)

*This exact trade-off is something every model designer has to balance when building a tokenizer and vocabulary.*

### 5.2 Component interaction

- The vocabulary defines every possible output of the subword tokenization covered in the previous lesson.
- It directly determines the size of the embedding layer covered in the Embeddings module since each vocabulary entry needs its own embedding vector.
- Next token prediction covered in the next lesson produces one score per vocabulary entry and always chooses from among these tokens.

### 5.3 Scalability considerations

A larger vocabulary increases the size of the embedding and output layers adding more parameters and memory requirements to the model.

### 5.4 Where it fits in production

Every deployed language model has a fixed vocabulary. Changing it is not free because new entries need new embedding rows that must be trained. That makes vocabulary design an important upfront decision.

---

## 6. Examples

### 6.1 Beginner example

Inspecting a small vocabulary file to see the list of tokens and their assigned numeric IDs.

The code below loads the GPT-2 vocabulary as a Python dictionary and prints a few entries. Low IDs are single characters and bytes higher IDs are longer merged pieces and the last ID is the special end of text token.

```python
from transformers import AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("gpt2")
vocab = tokenizer.get_vocab()

print(len(vocab))
for token_id in [0, 1, 2, 100, 1000, 30000, 50256]:
    print(token_id, repr(tokenizer.convert_ids_to_tokens(token_id)))

```

Output:

```text
50257
0 '!'
1 '"'
2 '#'
100 '§'
1000 'ale'
30000 'ĠMineral'
50256 '<|endoftext|>'

```

### 6.2 Intermediate example

Comparing how many tokens the same piece of text uses under vocabularies of different sizes.

tiktoken ships OpenAI's encodings. The code below counts tokens for the same mixed English and Hindi text under three vocabularies of increasing size.

```python
import tiktoken

text = "The patient was prescribed paracetamol and azithromycin for 5 days. मरीज़ को पाँच दिन की दवा दी गई।"

for name in ["gpt2", "cl100k_base", "o200k_base"]:
    enc = tiktoken.get_encoding(name)
    print(f"{name:12} vocab={enc.n_vocab:>7}  tokens={len(enc.encode(text))}")

```

Output:

```text
gpt2         vocab=  50257  tokens=63
cl100k_base  vocab= 100277  tokens=52
o200k_base   vocab= 200019  tokens=28

```

The largest vocabulary needs less than half the tokens of GPT-2 for the same text. Most of the saving comes from the Hindi part because the bigger vocabulary has whole Devanagari pieces instead of falling back to raw bytes.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Vocabulary sizes have grown as models became multilingual. GPT-2 used 50,257 tokens and Llama 2 used 32,000. Llama 3 moved to 128,256 and OpenAI's o200k_base encoding used by GPT-4o has about 200,000. Larger vocabularies encode non English text such as Hindi in far fewer tokens which lowers cost and fits more into the context window.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example inspecting the GPT-2 vocabulary. Note that cat at the start of text and cat after a space are two different entries.

```python
from transformers import AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("gpt2")

print("Vocabulary size:", tokenizer.vocab_size)
print("ID for 'cat':", tokenizer.convert_tokens_to_ids("cat"))
print("ID for 'Ġcat':", tokenizer.convert_tokens_to_ids("Ġcat"))
print("Token for ID 3797:", tokenizer.convert_ids_to_tokens(3797))
print("Special tokens:", tokenizer.all_special_tokens, tokenizer.all_special_ids)

```

Output:

```text
Vocabulary size: 50257
ID for 'cat': 9246
ID for 'Ġcat': 3797
Token for ID 3797: Ġcat
Special tokens: ['<|endoftext|>'] [50256]

```

### 7.2 Code explanation

- vocab_size reports the number of tokens in the base vocabulary. len(tokenizer) also counts any tokens added later.
- convert_tokens_to_ids looks up a specific token string's ID and convert_ids_to_tokens does the reverse.
- The Ġ prefix marks a leading space so Ġcat and cat are different vocabulary entries with different IDs.
- GPT-2 has a single special token  with the last ID 50256. Chat models add more special tokens to mark system user and assistant turns.

### 7.3 Best coding practices

- Check a tokenizer's vocabulary size before building custom logic that depends on specific token IDs.
- Handle special tokens explicitly since they play specific roles the model relies on.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Tokenizers providing tools to inspect and build custom vocabularies.
- SentencePiece supporting vocabulary training for custom subword tokenizers.

### 8.2 Frameworks

Every pretrained language model ships with a fixed vocabulary file that its tokenizer relies on.

### 8.3 Tools

Vocabulary analysis tools help visualize token frequency and coverage across a target dataset.

### 8.4 When to use each

Use an existing pretrained vocabulary whenever possible reserving custom vocabulary training for highly specialized domains or languages.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides a fixed predictable set of tokens for consistent text processing.
- A well-chosen vocabulary balances efficient text representation against manageable model size.

### 9.2 Drawbacks

- A mismatched vocabulary for a specific domain can lead to inefficient excessive token splitting.
- Changing a model's vocabulary generally requires retraining or significant adaptation.

### 9.3 Trade-offs

A larger vocabulary reduces how much text gets split into pieces but increases the size and cost of the model's embedding and output layers.

### 9.4 Common mistakes

- Assuming a general-purpose vocabulary will work equally well for a highly specialized domain.
- Ignoring vocabulary size when estimating a model's total parameter count and memory needs.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice reuses established well-tested vocabularies for general-purpose models reserving custom vocabulary design for specialized needs.

### 10.2 Optimization techniques

Evaluate token efficiency on representative domain text before committing to a vocabulary for a specialized application.

### 10.3 Performance recommendations

Balance vocabulary size against model size constraints since a much larger vocabulary meaningfully increases total parameters.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemma models use a SentencePiece vocabulary of roughly a quarter of a million tokens chosen to cover many languages well.

### 11.2 OpenAI

OpenAI's tiktoken library publishes its encodings openly. GPT-2 used 50,257 tokens cl100k_base used by GPT-4 has about 100,000 and o200k_base used by GPT-4o has about 200,000.

### 11.3 Meta

Meta grew the vocabulary from 32,000 tokens in Llama 2 to 128,256 in Llama 3 and reported that this made text encoding noticeably more efficient.

### 11.4 Google (BERT)

Google's original BERT base uncased model uses a WordPiece vocabulary of 30,522 tokens including special tokens such as [CLS] [SEP] [MASK] and [PAD].

### 11.5 Amazon

Amazon Bedrock hosts models with very different vocabularies so the same prompt is counted as a different number of billed tokens on each model.

### 11.6 Microsoft

Microsoft's open Phi models publish their tokenizer and vocabulary files on the Hugging Face Hub alongside the weights so the exact vocabulary can be inspected before use.

### 11.7 Production architecture

Every deployed language model ships with a fixed vocabulary file that its tokenizer and embedding layer both depend on.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Analyze how efficiently a general-purpose vocabulary handles domain-specific text compared to everyday text.

### 12.2 Step-by-step implementation

1. Load a pretrained tokenizer and inspect its vocabulary size.
2. Tokenize a sample of everyday text and count tokens used.
3. Tokenize a sample of specialized domain text and count tokens used.
4. Compare token efficiency between the two samples.

### 12.3 Production-ready approach

A production-ready approach evaluates vocabulary fit for the target domain before committing to a specific pretrained model and tokenizer.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is assuming a token ID means the same thing across two different vocabularies when the same number can map to completely different tokens.

### 13.2 Debugging techniques

If token counts seem unexpectedly high for a specific domain inspect vocabulary coverage for that domain's common terms.

### 13.3 Monitoring

Monitor token efficiency on real production text over time since new terminology can reduce vocabulary fit gradually.

### 13.4 Logging

Log which vocabulary version was used for any stored tokenized data ensuring future consistency.

### 13.5 Security

Treat vocabulary files as part of a model's dependencies verifying they come from a trusted matching source.

### 13.6 Cost optimization

A well-matched vocabulary reduces token counts for domain-specific text directly lowering per-token processing costs.

---

## 14. Summary

### 14.1 Key takeaways

- A vocabulary is the fixed complete set of tokens a model and tokenizer recognize.
- Vocabulary size involves a trade-off between token efficiency and model size.
- A well-matched vocabulary is especially important for specialized domains.

### 14.2 Important points to remember

- Token IDs are only meaningful relative to a specific vocabulary.
- Vocabulary size directly affects the size of a model's embedding and output layers.
- The next lesson covers next-token prediction choosing one token from this vocabulary.

### 14.3 Quick revision

A vocabulary is the fixed complete list of tokens a model and its tokenizer recognize directly shaping how efficiently text gets processed. The next lesson covers next-token prediction the process of choosing exactly one token from this vocabulary at each generation step.

