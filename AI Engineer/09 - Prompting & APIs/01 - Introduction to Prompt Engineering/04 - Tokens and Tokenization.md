# Tokens and Tokenization

*AI Engineer › Prompting & APIs › Introduction to Prompt Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/tokens-and-tokenization

The previous lesson covered how LLMs process prompts at a high level. This lesson zooms into the very first step of that process in more depth: tokens and tokenization exactly how raw text gets split into the units a model actually works with.

![A raw sentence of text split by a tokenizer into subword units resulting in a list of tokens ready for the model](../images/tokens-and-tokenization/1785877903592-180454929.png)

*This is exactly what tokenization does: turning a raw sentence into the list of tokens a model can actually process.*

---

## 1. Introduction

### 1.1 What is it?

Tokenization is the process of splitting text into smaller units called tokens which are typically whole words parts of words or single characters. Each token has a number called its token ID and the model only ever sees that list of numbers. As a rough rule for English text with OpenAI tokenizers one token is about four characters or three quarters of a word so 100 tokens is roughly 75 words.

### 1.2 Why does it exist?

Tokenization exists because a model needs a fixed manageable vocabulary. Splitting text into a reusable set of subword pieces lets a model handle any word even ones it never saw during training.

### 1.3 Why should you learn it?

Token count directly determines both cost and how much fits in a context window. Understanding tokenization helps you write prompts that use tokens efficiently.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Breaking an unfamiliar long word into smaller recognizable syllables to sound it out is similar to how a tokenizer splits an unfamiliar word into smaller familiar subword pieces.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team was surprised their cost estimates were off because they counted words instead of tokens. After switching to a real tokenizer for counting their estimates became accurate.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Context windows and cost optimization both covered elsewhere in this category are both directly measured in tokens making tokenization the foundational unit behind both.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Token | A unit of text often a word or part of a word produced by tokenization |
| Token ID | The integer that stands for a token. The model receives a list of these numbers |
| Vocabulary | The fixed set of possible tokens a tokenizer can produce. Modern LLM vocabularies hold roughly 32 thousand to 200 thousand tokens |
| Subword | A piece of a word smaller than the whole word but larger than a single character |
| Special token | A reserved token that marks structure such as the end of text or the start of a chat message rather than normal text |

### 3.2 Fundamental principles

Splitting text by whole words is simple but misses subword structure. Splitting by tokens instead handles rare words typos and other languages far better.

![Splitting by words being simple but missing subword structure compared with splitting by tokens handling rare words typos and other languages better](../images/tokens-and-tokenization/1785877905601-719167055.png)

*This comparison shows exactly why modern tokenizers split text into subword units rather than simple whole words.*

### 3.3 Important components

- A learned vocabulary built from a large body of text during tokenizer training.
- A splitting algorithm like byte pair encoding deciding how to break text into tokens.
- Token IDs the numeric identifiers a model actually receives after tokenization.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Text gets compared against a learned vocabulary.
> - Common words become a single token.
> - Rare or unfamiliar words split into smaller subword pieces.
> - The full text is represented as a sequence of token IDs.

### 4.2 Internal processing

Most modern LLM tokenizers use byte pair encoding (BPE). Training the tokenizer starts with single characters or bytes. It counts which pair of neighbouring symbols appears most often in a large body of text merges that pair into one new symbol and repeats tens of thousands of times. Frequent words such as the end up as one token while rare words stay split into pieces. When you tokenize new text the learned merges are applied in the same order. Byte level BPE starts from the 256 possible bytes so any text in any language or even emoji can always be encoded with no unknown token. The first code example runs five real merge steps on a tiny corpus.

![Text compared against a learned vocabulary common words becoming single tokens rare words splitting into subword pieces full text represented as token IDs](../images/tokens-and-tokenization/1785877907174-688092607.png)

*This flow is exactly how a tokenizer turns any piece of text even words it has never seen into a manageable sequence of tokens.*

### 4.3 Data flow

Three approaches cover most models. Byte pair encoding is used by GPT models through tiktoken and by Llama 3. WordPiece is used by BERT and similar encoder models and marks word continuations with ##. SentencePiece is a Google library that can train either BPE or a unigram model directly on raw text including spaces and was used by models such as T5 Llama 2 and Gemma. Because each family learned its own vocabulary the same sentence can produce a different number of tokens on different models.

![Common tokenization approaches including byte pair encoding BPE WordPiece and SentencePiece](../images/tokens-and-tokenization/1785877908696-306316647.png)

*Knowing these approaches exist is exactly what explains why different models can tokenize the same text slightly differently.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Prompt text enters the pipeline and a tokenizer converts it into token IDs. Those token IDs feed the model and get counted against the context window and the model processes the tokenized input.

![Prompt text entering the pipeline tokenizer converting it into token IDs token IDs feeding the model and counted against the context window model processing tokenized input](../images/tokens-and-tokenization/1785877910180-519707260.png)

*This end-to-end view is exactly where tokenization sits as the very first transformation any prompt goes through.*

### 5.2 Component interaction

- The next lesson covers context windows the limit on how many tokens fit at once.
- This connects directly to how LLMs process prompts covered in the previous lesson since tokenization is the first stage of that process.
- It also connects to cost optimization and token optimization both covered later in this category since both are measured directly in tokens.

### 5.3 Scalability considerations

Efficient tokenization matters at scale since even small differences in tokens per request add up significantly across millions of API calls.

### 5.4 Where it fits in production

Every production system using an LLM API relies on tokenization happening correctly and predictably before any request is processed.

---

## 6. Examples

### 6.1 Beginner example

Run the second code example. Tokenization becomes two tokens Token and ization while a brand name like Zomato becomes three pieces Z om and ato because the tokenizer saw it far less often in training than common English words.

### 6.2 Intermediate example

The same example counts a Hindi sentence with two OpenAI encodings. The newer o200k_base encoding needs 8 tokens while the older cl100k_base needs 29 for the very same sentence. Numbers also split into chunks of up to three digits. Always count with the tokenizer of the model you will actually call.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team building a product for users across India finds that the same support reply costs several times more tokens in Hindi or Tamil than in English on an older model. They switch to a model with a newer larger vocabulary and size their context budgets per language using real token counts instead of an English based estimate.

---

## 7. Code Implementation

### 7.1 Complete implementation

The first script trains a tiny byte pair encoding tokenizer on five words so you can watch merges being learned. Each step merges the most frequent neighbouring pair across the corpus weighted by how often each word appears.

```python
from collections import Counter


def most_frequent_pair(words):
    pairs = Counter()
    for symbols, freq in words.items():
        for a, b in zip(symbols, symbols[1:]):
            pairs[(a, b)] += freq
    return pairs.most_common(1)[0][0]


def merge_pair(words, pair):
    merged = {}
    for symbols, freq in words.items():
        out, i = [], 0
        while i < len(symbols):
            if i < len(symbols) - 1 and (symbols[i], symbols[i + 1]) == pair:
                out.append(symbols[i] + symbols[i + 1])
                i += 2
            else:
                out.append(symbols[i])
                i += 1
        merged[tuple(out)] = freq
    return merged


if __name__ == "__main__":
    corpus = {"lower": 5, "lowest": 2, "newer": 6, "newest": 3, "wider": 3}
    words = {tuple(w): f for w, f in corpus.items()}

    for step in range(1, 6):
        pair = most_frequent_pair(words)
        words = merge_pair(words, pair)
        print(f"Merge {step}: {pair[0]} + {pair[1]} -> {pair[0] + pair[1]}")

    print("Final splits:")
    for symbols in words:
        print(" ", " | ".join(symbols))
```

Running it prints:

```text
Merge 1: w + e -> we
Merge 2: we + r -> wer
Merge 3: n + e -> ne
Merge 4: l + o -> lo
Merge 5: ne + wer -> newer
Final splits:
  lo | wer
  lo | we | s | t
  newer
  ne | we | s | t
  w | i | d | e | r
```

The second script uses OpenAI's tiktoken library (pip install tiktoken) to tokenize real text. o200k_base is the encoding used by recent OpenAI models and cl100k_base was used by GPT-4 and GPT-3.5 Turbo.

```python
import tiktoken

new = tiktoken.get_encoding("o200k_base")
old = tiktoken.get_encoding("cl100k_base")

samples = [
    "The weather in Mumbai is hot today.",
    "Tokenization",
    "Zomato",
    "मुंबई में आज मौसम गर्म है।",
    "user_id = 98765432",
]

for text in samples:
    ids = new.encode(text)
    pieces = [new.decode([i]) for i in ids]
    print(f"{len(text.split())} words -> {len(ids)} tokens (cl100k_base: {len(old.encode(text))}): {pieces}")
```

Running it prints:

```text
7 words -> 8 tokens (cl100k_base: 8): ['The', ' weather', ' in', ' Mumbai', ' is', ' hot', ' today', '.']
1 words -> 2 tokens (cl100k_base: 2): ['Token', 'ization']
1 words -> 3 tokens (cl100k_base: 3): ['Z', 'om', 'ato']
6 words -> 8 tokens (cl100k_base: 29): ['मु', 'ंबई', ' में', ' आज', ' मौसम', ' गर्म', ' है', '।']
3 words -> 7 tokens (cl100k_base: 7): ['user', '_id', ' =', ' ', '987', '654', '32']
```

### 7.2 Code explanation

- most_frequent_pair counts every neighbouring pair weighted by word frequency and merge_pair joins that pair everywhere it appears.
- After five merges common pieces like lo and wer have become tokens and newer is a single token because it was the most frequent word. Rare wider is still split into letters.
- encoding.encode turns text into token IDs and decoding each ID on its own shows the piece of text it stands for. Most English tokens start with a space.
- The Hindi line shows why vocabulary size matters: the larger o200k_base vocabulary has learned whole Hindi words that cl100k_base had to split into many byte level pieces.

### 7.3 Best coding practices

- Always use a real model-specific tokenizer library in production since this simplified version is only for illustration.
- Check token counts programmatically rather than estimating from character or word count.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- tiktoken OpenAI's fast BPE tokenizer library matching the exact encodings used by its models.
- Hugging Face tokenizers a fast Rust based library supporting BPE WordPiece and unigram models used by AutoTokenizer in transformers.
- sentencepiece Google's library for training and running SentencePiece tokenizers.

### 8.2 Frameworks

Provider SDKs covered later in this category return exact token usage with every response and some providers such as Anthropic and Google Gemini also offer a count tokens API to measure a prompt before sending it.

### 8.3 Tools

Online tokenizer visualizers let you paste text and see exactly how it gets split into tokens for a given model.

### 8.4 When to use each

Use the tokenizer library matching your specific model since different models can tokenize the same text into different numbers of tokens.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Subword tokenization lets a model handle rare words typos and new terms without a special mechanism.
- A fixed vocabulary keeps the model's input space manageable and efficient.

### 9.2 Drawbacks

- Some words split into surprisingly many tokens that can be non-intuitive when estimating cost.
- Different models use different tokenizers so token counts are not directly comparable across models.

### 9.3 Trade-offs

Subword tokenization trades some intuitive simplicity for the ability to handle any text robustly even words never seen during training.

### 9.4 Common mistakes

- Estimating cost or context usage from word count instead of actual token count.
- Assuming token counts are the same across different models or providers.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice always uses a real tokenizer library matching the target model for any token counting or budgeting.

### 10.2 Optimization techniques

Watch for unusually token-heavy content like rare technical terms or certain languages when estimating costs for a new use case.

### 10.3 Performance recommendations

Precompute and cache token counts for frequently reused prompt templates rather than recalculating them on every request.

---

## 11. Real Company Usage

### 11.1 Google

Google created the SentencePiece library and uses SentencePiece tokenizers for models such as T5 and Gemma. The Gemini API provides a count tokens method for developers working with token limits.

### 11.2 OpenAI

OpenAI's models use byte pair encoding and it open sourced tiktoken so developers can count tokens exactly. Newer models use the o200k_base encoding with a vocabulary of about 200 thousand tokens.

### 11.3 Meta

Meta's Llama 2 used a SentencePiece tokenizer with a 32 thousand token vocabulary while Llama 3 moved to a tiktoken based BPE tokenizer with about 128 thousand tokens which encodes text with fewer tokens.

### 11.4 Anthropic

Anthropic does not publish Claude's tokenizer but offers a token counting endpoint in its API and reports input and output tokens on every response.

### 11.5 Hugging Face

Hugging Face maintains the tokenizers library and model repositories on its Hub include their tokenizer files so AutoTokenizer loads the same tokenizer the model was trained with.

### 11.6 Production architecture

A typical production architecture counts tokens before sending a request ensuring it fits comfortably within the model's context window.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that counts tokens for a batch of sample prompts and reports which ones use unexpectedly many tokens.

### 12.2 Step-by-step implementation

1. Gather a set of sample prompts of varying content.
2. Count tokens for each using a real tokenizer library.
3. Compare token count against word count to spot surprising differences.
4. Flag any prompts using unusually many tokens relative to their length.

### 12.3 Production-ready approach

A production-ready approach uses the exact tokenizer matching the deployed model counts tokens before every request and tracks usage over time.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is estimating cost from word count leading to inaccurate budgeting when actual token usage differs significantly.

### 13.2 Debugging techniques

When token usage looks unexpectedly high inspect the actual tokenized output to see exactly which text is consuming the most tokens.

### 13.3 Monitoring

Monitor token usage per request type over time since content patterns can shift and quietly increase average token counts.

### 13.4 Logging

Log token counts alongside each request supporting both cost tracking and context limit debugging.

### 13.5 Security

Be aware that unusual or adversarial input can sometimes tokenize into far more tokens than expected worth accounting for in rate limiting.

### 13.6 Cost optimization

Since API cost is billed per token understanding tokenization directly supports accurate cost estimation and optimization.

---

## 14. Summary

### 14.1 Key takeaways

- Tokenization splits text into subword units using a fixed learned vocabulary.
- Common approaches include byte pair encoding WordPiece and SentencePiece.
- Token count not word count directly drives cost and context window usage.

### 14.2 Important points to remember

- Always use a real tokenizer library matching your model for accurate counts.
- Different models tokenize the same text differently.
- The next lesson covers context windows the limit on how many tokens fit at once.

### 14.3 Quick revision

Tokenization splits text into subword units using a learned vocabulary and token count not word count directly drives cost and context usage. The next lesson covers context windows the limit on how many tokens fit at once.

