# Tokenization

*AI Engineer › Deep Learning Fundamentals › Large Language Models (LLMs)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/tokenization

The previous module covered generative models learning to create new data. This module covers large language models built on autoregressive generation. This lesson introduces tokenization the very first step in how any language model processes text.

![Raw text split into smaller pieces becoming tokens the model can process](../images/tokenization/1785844114714-409618912.png)

*This is exactly what tokenization does: it breaks raw text into pieces small enough for a model to actually work with.*

---

## 1. Introduction

### 1.1 What is it?

Tokenization splits raw text into smaller pieces called tokens. Each token is then mapped to a whole number called a token ID and those IDs are what a language model actually reads and writes.

### 1.2 Why does it exist?

Tokenization exists because a model cannot work with raw text directly. It needs text broken into discrete pieces that can each be mapped to a number.

### 1.3 Why should you learn it?

Tokenization is the very first step in every language model pipeline and understanding it makes every later concept in this module easier to follow.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Cutting a sentence into individual words to count them requires deciding exactly where one word ends and another begins. Tokenization solves this same problem for a language model deciding exactly how to break text into countable pieces.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a language model needs a consistent way to convert any piece of text into numbers the model can process. Tokenization provides exactly this turning text into a predictable sequence of tokens every time.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without tokenization there would be no reliable way to convert raw text into the numeric input format that a neural network requires.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Token | A single piece of text produced by tokenization. It can be a whole word a part of a word a single character or a punctuation mark |
| Tokenizer | The tool that splits text into tokens and converts them to IDs and back |
| Token ID | A number representing a token based on its position in a vocabulary |
| Encode | Text to token IDs |
| Decode | Token IDs back to text |
| Out of vocabulary (OOV) | A piece of text the tokenizer has no token for. Simple word tokenizers replace it with a special unknown token such as [UNK] |

### 3.2 Fundamental principles

Raw text like I love cats goes into a tokenizer. The tokenizer splits it into tokens: I love and cats.

![Raw text I love cats going into a tokenizer and being split into tokens I love cats](../images/tokenization/1785774976067-122538114.png)

*This splitting step is the very first thing that happens to any text before a language model can process it.*

### 3.3 Important components

- A tokenizer defining exactly how text gets split into tokens.
- A vocabulary listing every token the tokenizer can produce covered in detail in a later lesson.
- Token IDs the numeric form of each token that a model actually processes.
- Special tokens such as end of text or padding markers that carry instructions rather than ordinary text.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take a piece of raw text as input.
> - Apply the tokenizer's splitting rules to break the text into tokens.
> - Look up each token in the vocabulary to find its numeric ID.
> - Pass this sequence of token IDs into the language model.

### 4.2 Internal processing

Internally each token is looked up in the vocabulary to get its ID. The diagram uses simple illustrative IDs (40 892 3103). With the real GPT-2 tokenizer the same sentence I love cats becomes the IDs 40 1842 11875 as the code in section 7 shows. The exact numbers depend entirely on the tokenizer.

![Tokens I love cats being looked up in the vocabulary and converted into token IDs 40 892 3103](../images/tokenization/1785774977450-563260497.png)

*This lookup step is what finally converts human-readable tokens into the numbers a model actually understands.*

### 4.3 Data flow

Text flows through the tokenizer to produce tokens then through a vocabulary lookup to produce token IDs that finally flow into the language model itself.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

There are three main ways to cut text. Word level tokenization splits on spaces and punctuation and gives short sequences but a huge vocabulary and no way to handle unseen words. Character level tokenization has a tiny vocabulary and never meets an unknown piece but makes sequences very long. Subword tokenization sits between the two and is what modern LLMs use. This lesson focuses on the basic idea using whole word tokens and the next lesson covers subword tokenization in detail.

![This lesson covering splitting text into whole word tokens and the next lesson covering subword tokenization splitting into smaller pieces](../images/tokenization/1785774978909-727381016.png)

*Subword tokenization covered next is actually what most modern language models use instead of the simple whole-word approach shown here.*

### 5.2 Component interaction

- Tokenization is the first step feeding into the embeddings covered in an earlier module.
- Subword tokenization covered in the next lesson is a more advanced form of the same idea.
- The vocabulary covered later in this module defines every possible token a tokenizer can produce.

### 5.3 Scalability considerations

Simple whole word tokenization struggles with rare words and typos. Every new word form such as tokenisation versus tokenization or a typo needs its own vocabulary entry. Anything missing becomes an unknown token and its meaning is lost. This is a big part of why subword approaches covered next became standard.

### 5.4 Where it fits in production

Every production language model system tokenizes incoming text as its very first processing step before anything else happens.

---

## 6. Examples

### 6.1 Beginner example

Splitting a simple sentence into individual word tokens by hand.

Plain Python is enough to see the idea. Splitting on spaces leaves punctuation stuck to words. A small regular expression separates words and punctuation and a dictionary then gives each distinct token an ID.

```python
import re

text = "I love cats. Don't you?"

words = text.split()
print(words)

tokens = re.findall(r"\w+|[^\w\s]", text)
print(tokens)

vocab = {tok: i for i, tok in enumerate(sorted(set(tokens)))}
print(vocab)
print([vocab[t] for t in tokens])

```

Output:

```text
['I', 'love', 'cats.', "Don't", 'you?']
['I', 'love', 'cats', '.', 'Don', "'", 't', 'you', '?']
{"'": 0, '.': 1, '?': 2, 'Don': 3, 'I': 4, 'cats': 5, 'love': 6, 't': 7, 'you': 8}
[4, 6, 5, 1, 3, 0, 7, 8, 2]

```

Even this tiny tokenizer forces decisions: is Don't one token or three and should cats and cats. be different tokens? Every tokenizer makes such choices and the model has to live with them.

### 6.2 Intermediate example

Using a real tokenizer to convert a paragraph of text into token IDs and counting how many tokens it produces.

The GPT-2 tokenizer below counts tokens for a few sentences. Notice that token counts do not match word counts and that the Hindi text needs far more tokens than English text of similar meaning because GPT-2's vocabulary was built mostly from English.

```python
from transformers import AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("gpt2")

samples = [
    "Tokenization is the first step.",
    "Tokenisation is the first step.",
    "Bengaluru traffic is unbelievable!!!",
    "नमस्ते दुनिया",
]
for s in samples:
    ids = tokenizer.encode(s)
    print(f"{len(s.split()):>2} words  {len(ids):>2} tokens  {s}")

```

Output:

```text
 5 words   7 tokens  Tokenization is the first step.
 5 words   7 tokens  Tokenisation is the first step.
 4 words   8 tokens  Bengaluru traffic is unbelievable!!!
 2 words  23 tokens  नमस्ते दुनिया

```

This is why the same prompt can cost more and use more of the context window in one language than another.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Every request sent to a large language model API gets tokenized first. Providers such as OpenAI Anthropic and Google bill by the number of input and output tokens rather than words or characters. Context limits are also measured in tokens.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example tokenizing text with the pretrained GPT-2 tokenizer and decoding it back.

```python
from transformers import AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("gpt2")

text = "I love cats"
tokens = tokenizer.tokenize(text)
token_ids = tokenizer.encode(text)

print("Tokens:", tokens)
print("Token IDs:", token_ids)
print("Decoded:", tokenizer.decode(token_ids))

```

Output:

```text
Tokens: ['I', 'Ġlove', 'Ġcats']
Token IDs: [40, 1842, 11875]
Decoded: I love cats

```

### 7.2 Code explanation

- tokenize splits the text into individual token strings.
- The Ġ symbol is how GPT-2 marks a token that starts with a space. So Ġlove means a space followed by love and love at the start of a text would be a different token.
- encode converts the text directly into the numeric token IDs the model actually processes.
- decode turns the IDs back into the original text which is how a model's output tokens become readable words.

### 7.3 Best coding practices

- Always use the exact tokenizer that matches the model being used since token IDs are meaningless across different tokenizers.
- Check token counts for long inputs since models have a limited context window covered in a later lesson.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers providing tokenizers matched to hundreds of pretrained models.
- Hugging Face Tokenizers offering fast low-level tokenizer implementations.

### 8.2 Frameworks

Every major language model framework ships with a tokenizer matched specifically to its model's vocabulary.

### 8.3 Tools

Token counting tools help estimate cost and check context window usage before sending text to a language model.

### 8.4 When to use each

Always use the tokenizer paired with the specific model in use since different models are trained with different tokenization rules.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides a consistent reliable way to convert text into numbers for a model.
- Enables models to process any text not just a fixed set of predefined inputs.

### 9.2 Drawbacks

- Simple whole-word tokenization struggles with rare words typos and new vocabulary.
- Tokenization choices directly affect how many tokens a piece of text uses impacting cost and context limits.

### 9.3 Trade-offs

Whole-word tokenization is simple to understand but limited. Subword tokenization covered next is more complex but handles rare and unseen words much better.

### 9.4 Common mistakes

- Using a tokenizer that does not match the model producing meaningless token IDs.
- Not accounting for tokenization when estimating cost or context window usage.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice always pairs a specific tokenizer with its matching model since the two are trained together and depend on each other.

### 10.2 Optimization techniques

Count tokens ahead of time for long inputs helping avoid unexpected truncation or cost overruns.

### 10.3 Performance recommendations

Cache tokenized inputs when processing the same text repeatedly avoiding redundant tokenization work.

---

## 11. Real Company Usage

### 11.1 Google

Google open sourced SentencePiece a tokenizer library that works directly on raw text without first splitting on spaces. It is used by T5 and Google's open Gemma models.

### 11.2 OpenAI

OpenAI open sourced tiktoken the fast tokenizer used by its GPT models. Its API pricing is quoted per million input and output tokens.

### 11.3 Meta

Meta's Llama 2 used a SentencePiece tokenizer with a 32,000 token vocabulary while Llama 3 moved to a tiktoken based tokenizer with about 128,000 tokens which encodes the same text in fewer tokens.

### 11.4 Hugging Face

Hugging Face maintains the open source tokenizers library written in Rust. It powers the fast tokenizers that AutoTokenizer loads for thousands of models on the Hugging Face Hub.

### 11.5 Amazon

Amazon Bedrock prices most of its hosted language models by the number of input and output tokens so teams count tokens to forecast their bill.

### 11.6 Microsoft

Azure OpenAI Service from Microsoft also bills by tokens and enforces rate limits in tokens per minute so token counting is part of capacity planning.

### 11.7 Production architecture

Every production language model deployment tokenizes incoming requests before any model computation begins.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a simple tool that tokenizes text and reports the token count useful for estimating cost before sending text to a language model API.

### 12.2 Step-by-step implementation

1. Load a tokenizer matching a target language model.
2. Accept a piece of text as input.
3. Tokenize the text and count the resulting tokens.
4. Report the token count alongside an estimated cost based on a per-token price.

### 12.3 Production-ready approach

A production-ready approach checks token counts before sending requests to a language model preventing unexpected truncation or cost overruns.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is using a mismatched tokenizer and model pairing. The IDs then point to the wrong embedding rows and the model sees meaningless input. Another is assuming one token equals one word: in English a token is roughly three quarters of a word on average while Hindi and other Indian language scripts can need several tokens per word with older tokenizers.

### 13.2 Debugging techniques

If model output seems nonsensical verify the tokenizer actually matches the model being used.

### 13.3 Monitoring

Monitor token usage per request in production since it directly affects both cost and context window limits.

### 13.4 Logging

Log token counts for requests and responses helping track usage and diagnose unexpectedly long inputs.

### 13.5 Security

Validate and limit input text length before tokenization preventing excessively large inputs from overwhelming the system.

### 13.6 Cost optimization

Since many providers charge per token minimizing unnecessary text before tokenization directly reduces cost.

---

## 14. Summary

### 14.1 Key takeaways

- Tokenization splits raw text into tokens that a model can process as numbers.
- Each token maps to a token ID based on the model's vocabulary.
- The tokenizer must always match the specific model being used.

### 14.2 Important points to remember

- Tokenization is the very first step in any language model pipeline.
- Token counts directly affect both cost and context window usage.
- The next lesson covers subword tokenization splitting text into smaller pieces.

### 14.3 Quick revision

Tokenization splits raw text into tokens then converts those tokens into numeric IDs that a language model can process. The next lesson covers subword tokenization a more advanced approach that splits text into smaller pieces to handle rare and unseen words.

