# Sentence Chunking

*AI Engineer › RAG & Vector Search › Chunking* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/sentence-chunking

The previous lesson covered sliding window chunking overlapping chunks for continuity. This lesson covers sentence chunking a strategy that splits text only at sentence boundaries so no chunk ends in the middle of a thought.

![A document split strictly along sentence boundaries with each chunk a complete sentence](../images/sentence-chunking/1785844683795-130705510.png)

*This is exactly what sentence chunking does: it keeps every chunk aligned to complete sentences.*

---

## 1. Introduction

### 1.1 What is it?

Sentence chunking first finds where each sentence ends and then groups whole sentences into chunks. The group size can be a fixed count such as 3 sentences or a token budget such as up to 300 tokens. A chunk never ends in the middle of a sentence.

### 1.2 Why does it exist?

Sentence chunking exists because a sentence is a natural complete unit of meaning. Splitting only at sentence ends means no chunk carries a half sentence. The guarantee is only as good as the sentence detector though. A detector that breaks at Dr. or Rs. will still produce broken pieces.

### 1.3 Why should you learn it?

Sentence chunking offers one of the simplest guarantees in chunking complete thoughts every time making it a reliable choice for many straightforward RAG applications.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Quoting someone by always including their full sentence rather than stopping mid-thought keeps the meaning clear and complete. Sentence chunking guarantees a RAG system this exact same completeness for every chunk it produces.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants a simple guarantee that no retrieved chunk will ever cut off in the middle of an important sentence. Sentence chunking solves this directly by always splitting exactly at sentence boundaries.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without sentence chunking other strategies might occasionally still produce a chunk that ends mid-sentence undermining the completeness of the retrieved information.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Sentence boundary | The point where one sentence ends and the next begins |
| Sentence tokenizer | A tool that detects sentence boundaries and handles abbreviations and decimals |
| Sentences per chunk | How many complete sentences get grouped into each chunk |
| Token budget | A maximum chunk size in tokens. Sentences are added until the next one would cross it |
| Abbreviation list | Words like Dr. and Rs. and No. whose full stop does not end a sentence |

### 3.2 Fundamental principles

Raw text goes through sentence boundary detection producing sentence 1 sentence 2 sentence 3 and so on each one a clean complete unit.

![Raw text going through sentence boundary detection producing sentence 1 sentence 2 and sentence 3 as clean complete units](../images/sentence-chunking/1785786805679-322697952.png)

*This reliable boundary detection is exactly what sentence chunking depends on to guarantee complete thoughts in every chunk.*

### 3.3 Important components

- A sentence tokenizer reliably detecting where each sentence actually ends.
- A grouping setting deciding how many sentences to combine per chunk.
- The resulting chunks each guaranteed to contain only complete sentences.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Run a sentence tokenizer over the raw text to identify every sentence boundary.
> - Decide how many sentences to group together per chunk.
> - Combine that many consecutive sentences into each chunk.
> - Continue until every sentence in the document has been included in exactly one chunk.

### 4.2 Internal processing

Grouping a small number of sentences per chunk produces many small focused chunks. Grouping a larger number produces fewer larger chunks that carry more surrounding context.

![Grouping a small number of sentences producing many small focused chunks and grouping a larger number producing fewer larger chunks with more context](../images/sentence-chunking/1785786807210-572165430.png)

*This sentence-count setting is exactly the main tuning knob available within a sentence chunking strategy.*

### 4.3 Data flow

Text flows through sentence detection first and the resulting individual sentences flow into a grouping step that combines them into final chunks.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A sentence like Dr. Rao paid Rs. 450.50 for the test trips up naive full stop splitting because full stops appear in Dr. and Rs. and inside the price. Proper sentence detection handles these cases. Indian text adds its own traps such as Rs. and No. and initials in names like A. P. J. Abdul Kalam so test the detector on your own documents.

![A sentence with an abbreviation and a price tripping up naive period splitting with proper sentence detection handling abbreviations correctly](../images/sentence-chunking/1785786808816-727734384.png)

*This kind of tricky punctuation handling is exactly why a real sentence tokenizer matters more than naively splitting on every period.*

### 5.2 Component interaction

- Sentence chunking offers an alternative to the structural recursive chunking covered earlier in this module.
- It can be combined with sliding window overlap covered in the previous lesson for even better boundary continuity.
- Parent-child chunking covered in the next lesson often uses sentence-level chunks as its smallest building block.

### 5.3 Scalability considerations

Sentence detection runs efficiently even on large documents though handling every language's punctuation rules correctly requires a properly trained tokenizer.

### 5.4 Where it fits in production

Sentence chunking is commonly used in production for content where guaranteeing complete uncut sentences matters more than other structural considerations.

---

## 6. Examples

### 6.1 Beginner example

Split a short paragraph at sentence ends with a regular expression and group every two sentences into one chunk.

```python
import re

text = ("Orders above Rs 499 ship free. Metro orders arrive in two days. "
        "Returns are open for 7 days. Refunds take 5 business days.")
sentences = re.split(r"(?<=[.!?])\s+", text)

sentences_per_chunk = 2
for i in range(0, len(sentences), sentences_per_chunk):
    print(sentences[i:i + sentences_per_chunk])

# Output:
# ['Orders above Rs 499 ship free.', 'Metro orders arrive in two days.']
# ['Returns are open for 7 days.', 'Refunds take 5 business days.']
```

### 6.2 Intermediate example

Compare naive full stop splitting with a splitter that skips known abbreviations and full stops inside numbers.

```python
import re

text = "Dr. Rao paid Rs. 450.50 for the test. He asked for a refund. It was processed in 5 days."

naive = [s.strip() for s in text.split(".") if s.strip()]
print("naive :", naive)

ABBREVIATIONS = {"dr", "mr", "mrs", "ms", "rs", "no", "vs", "etc"}

def split_sentences(text):
    sentences, start = [], 0
    for match in re.finditer(r"[.!?](?=\s+[A-Z0-9])", text):
        words = text[start:match.start()].split()
        if words and words[-1].lower() in ABBREVIATIONS:
            continue
        sentences.append(text[start:match.end()].strip())
        start = match.end()
    if text[start:].strip():
        sentences.append(text[start:].strip())
    return sentences

print("better:", split_sentences(text))

# Output:
# naive : ['Dr', 'Rao paid Rs', '450', '50 for the test', 'He asked for a refund', 'It was processed in 5 days']
# better: ['Dr. Rao paid Rs. 450.50 for the test.', 'He asked for a refund.', 'It was processed in 5 days.']
```

The naive split breaks one sentence into four junk pieces including 450 and 50. The better splitter only cuts at a full stop that is followed by a space and a capital letter or digit and is not part of a listed abbreviation.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A hospital chatbot answers questions from discharge summaries. Fixed chunks sometimes ended in the middle of a dosage line such as Take 500 mg twice which is unsafe to show alone. The team switched to sentence chunking with a 300 token budget and added Tab. and Inj. and Dr. to the abbreviation list. Every retrieved chunk now holds whole dosage sentences and doctors can check the cited text quickly.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete sentence chunker that packs whole sentences into chunks under a token budget. It uses the abbreviation aware splitter from 6.2 and tiktoken to count tokens.

```python
import re
import tiktoken

enc = tiktoken.get_encoding("cl100k_base")
ABBREVIATIONS = {"dr", "mr", "mrs", "ms", "rs", "no", "vs", "etc"}

def split_sentences(text):
    sentences, start = [], 0
    for match in re.finditer(r"[.!?](?=\s+[A-Z0-9])", text):
        words = text[start:match.start()].split()
        if words and words[-1].lower() in ABBREVIATIONS:
            continue
        sentences.append(text[start:match.end()].strip())
        start = match.end()
    if text[start:].strip():
        sentences.append(text[start:].strip())
    return sentences

def sentence_chunk(text, max_tokens=30):
    chunks, current, used = [], [], 0
    for sentence in split_sentences(text):
        size = len(enc.encode(sentence))
        if current and used + size > max_tokens:
            chunks.append(" ".join(current))
            current, used = [], 0
        current.append(sentence)
        used += size
    if current:
        chunks.append(" ".join(current))
    return chunks

text = ("Dr. Rao paid Rs. 450.50 for the blood test. He asked for a refund on 3 March. "
        "The lab approved it the same day. Refunds go back to the original UPI ID. "
        "It was processed in 5 days.")
for chunk in sentence_chunk(text):
    print(len(enc.encode(chunk)), "|", chunk)

# Output:
# 25 | Dr. Rao paid Rs. 450.50 for the blood test. He asked for a refund on 3 March.
# 27 | The lab approved it the same day. Refunds go back to the original UPI ID. It was processed in 5 days.
```

If you prefer a trained tokenizer use NLTK. Since NLTK 3.9 sent_tokenize loads the punkt_tab resource. The older punkt download no longer works with it and raises a LookupError.

```python
import nltk
from nltk.tokenize import sent_tokenize

nltk.download("punkt_tab", quiet=True)

sentences = sent_tokenize("Mr. Shah paid 450.50 rupees. He asked for a refund.")
print(sentences)
```

### 7.2 Code explanation

- split_sentences cuts only at a full stop or question mark or exclamation mark followed by a space and a capital letter or digit.
- It skips a cut when the word before the full stop is in ABBREVIATIONS so Dr. and Rs. stay inside their sentence.
- sentence_chunk adds sentences to the current chunk until the next one would push it past max_tokens. Then it starts a new chunk.
- In the output the first chunk holds two sentences in 25 tokens and the second holds three in 27 tokens. Both stay under 30 and no sentence is cut.
- A single sentence longer than max_tokens still becomes its own chunk. Very long sentences need a fallback such as the recursive splitter.

### 7.3 Best coding practices

- Always use a proper sentence tokenizer rather than naively splitting on periods.
- Choose sentences_per_chunk based on how much context a typical relevant answer actually needs.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- NLTK sent_tokenize with the Punkt model (download punkt_tab).
- spaCy with its dependency parser or the lighter sentencizer component.
- pySBD which is a rule based sentence boundary detector built for messy real text.
- LangChain NLTKTextSplitter and SpacyTextSplitter which split into sentences and then pack them up to chunk_size.
- LlamaIndex SentenceSplitter which prefers to keep whole sentences together inside its token limit.

### 8.2 Frameworks

Most RAG frameworks offer sentence-based chunking as one of their standard built-in splitting options.

### 8.3 Tools

Sentence boundary testing tools help verify a tokenizer correctly handles tricky punctuation specific to a given domain or language.

### 8.4 When to use each

Use sentence chunking when guaranteeing complete uncut thoughts in every chunk matters most for the application.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Guarantees every chunk contains only complete sentences never a cut-off thought.
- Simple to reason about and implement with a reliable sentence tokenizer.

### 9.2 Drawbacks

- Sentence length varies naturally so chunk sizes can end up quite uneven.
- Naive sentence detection can fail on tricky punctuation like abbreviations or decimal numbers.

### 9.3 Trade-offs

Fixed chunking risks cutting mid-sentence sometimes creating incomplete thoughts while sentence chunking always cuts at sentence end ensuring every chunk contains complete thoughts.

![Fixed chunking risking cutting mid-sentence with incomplete thoughts and sentence chunking always cutting at sentence end with complete thoughts](../images/sentence-chunking/1785786810402-713120058.png)

*This completeness guarantee is exactly the core advantage sentence chunking offers over the fixed chunking covered earlier in this module.*

### 9.4 Common mistakes

- Using naive period-based splitting instead of a proper sentence tokenizer.
- Grouping too few or too many sentences per chunk without testing against real retrieval needs.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice always uses a proper tested sentence tokenizer rather than naive punctuation-based splitting.

### 10.2 Optimization techniques

Tune the number of sentences grouped per chunk based on how much surrounding context typical questions in the domain actually require.

### 10.3 Performance recommendations

Test sentence detection against domain-specific text containing common abbreviations or unusual punctuation before relying on it fully.

---

## 11. Real Company Usage

### 11.1 LlamaIndex

SentenceSplitter is the default node parser in LlamaIndex. It packs text into chunks of a token size and tries to avoid breaking sentences.

### 11.2 LangChain

LangChain provides NLTKTextSplitter and SpacyTextSplitter for sentence based chunking on top of the two most used open source sentence detectors.

### 11.3 Microsoft

The Text Split skill in Azure AI Search has a sentences mode that splits text into sentences for downstream enrichment and embedding.

### 11.4 Explosion

Explosion the company behind spaCy ships both a parser based and a rule based sentence segmenter that many NLP pipelines use before chunking.

### 11.5 Production architecture

A typical production system uses a tested sentence detector with a domain abbreviation list and packs sentences under a token budget. It sends any oversized sentence to a fallback splitter.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a sentence chunking pipeline and test it against text containing tricky abbreviations and decimal numbers.

### 12.2 Step-by-step implementation

1. Write a sentence chunking function using a proper sentence tokenizer.
2. Test it against a sentence containing an abbreviation like Mr. or Dr.
3. Test it against a sentence containing a decimal number or price.
4. Confirm the tokenizer correctly avoids splitting at these tricky punctuation points.

### 12.3 Production-ready approach

A production-ready approach validates sentence detection thoroughly against real messy domain text before relying on it for production chunking.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is using naive period-based splitting that incorrectly breaks sentences at abbreviations or decimal numbers.

### 13.2 Debugging techniques

If chunks seem to split awkwardly at unexpected points check whether the sentence tokenizer is handling the domain's specific punctuation correctly.

### 13.3 Monitoring

Monitor average sentence and chunk length over time watching for signs of consistently poor sentence detection.

### 13.4 Logging

Log any documents where sentence detection produces unusually short or long sentences flagging them for manual review.

### 13.5 Security

Ensure chunk-level metadata stays correctly linked to the original source document regardless of how sentences get grouped.

### 13.6 Cost optimization

Sentence tokenization is computationally cheap adding minimal overhead compared to the retrieval quality benefit it provides.

---

## 14. Summary

### 14.1 Key takeaways

- Sentence chunking splits text precisely at sentence boundaries.
- It guarantees every chunk contains only complete uncut thoughts.
- A proper sentence tokenizer is essential for handling tricky punctuation correctly.

### 14.2 Important points to remember

- Chunk sizes can vary naturally since sentence lengths are not uniform.
- Sentence chunking can combine well with sliding window overlap covered in the previous lesson.
- The next lesson covers parent-child chunking linking small chunks back to bigger context.

### 14.3 Quick revision

Sentence chunking splits text precisely at sentence boundaries guaranteeing every chunk contains only complete uncut thoughts relying on a proper sentence tokenizer to handle tricky punctuation correctly. The next lesson covers parent-child chunking that links small precise chunks back to their bigger surrounding context.

