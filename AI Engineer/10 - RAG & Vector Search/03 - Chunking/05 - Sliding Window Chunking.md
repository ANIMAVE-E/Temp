# Sliding Window Chunking

*AI Engineer › RAG & Vector Search › Chunking* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/sliding-window-chunking

The previous lesson covered semantic chunking splitting based on meaning shifts. This lesson covers sliding window chunking a technique that deliberately overlaps chunks to preserve context right at their boundaries.

![A window sliding forward overlapping the previous window position](../images/sliding-window-chunking/1785844682211-141781458.png)

*This is exactly what sliding window chunking does: it moves an overlapping window across the text.*

---

## 1. Introduction

### 1.1 What is it?

Sliding window chunking creates overlapping chunks by moving a fixed-size window through the text in steps that are smaller than the window. Consecutive chunks therefore share some content. The window can be measured in sentences or words or tokens.

### 1.2 Why does it exist?

Sliding window chunking exists because non-overlapping chunks can lose important context exactly at the boundary between them and overlap helps preserve that connection.

### 1.3 Why should you learn it?

Sliding window chunking is a simple practical way to reduce the risk of losing meaning right at a chunk boundary complementing any of the chunking strategies covered earlier in this module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Overlapping photo frames when panning a camera across a landscape ensures no part of the scene gets missed at the edges. Sliding window chunking works the same way for text overlapping content so nothing important gets lost right at a chunk boundary.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team notices a sentence referring back to something mentioned just before a chunk boundary loses its context once split apart. Sliding window chunking solves this by making sure that earlier content still appears at the start of the next chunk too.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without any overlap a chunk boundary can silently cut off exactly the context a reader or a language model needs to fully understand a piece of text.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Sliding window | A fixed-size span of text that moves forward in overlapping steps |
| Window size | How much text one chunk holds such as 3 sentences or 800 tokens |
| Stride | How far the window moves forward with each step |
| Overlap | The portion shared by two consecutive chunks. Overlap equals window size minus stride |
| Overlap ratio | Overlap divided by window size. 800 tokens with 400 overlap is a 50 percent ratio |

### 3.2 Fundamental principles

With a window of 3 sentences and a stride of 1 sentence window 1 covers sentences 1 to 3 and window 2 covers sentences 2 to 4 and window 3 covers sentences 3 to 5. Each window shares 2 sentences with its neighbour. With a stride of 2 the overlap drops to 1 sentence. For N units of text the number of windows is about (N minus window) divided by stride plus 1. Halving the stride roughly doubles the number of chunks to embed and store.

![Window 1 covering sentences 1 to 3 window 2 covering sentences 2 to 4 and window 3 covering sentences 3 to 5](../images/sliding-window-chunking/1785786710352-899327552.png)

*This overlapping movement is exactly what defines a sliding window ensuring every part of the text appears fully within at least one chunk's clear context.*

### 3.3 Important components

- A window size defining how much text each chunk covers.
- A stride defining how far the window moves forward between chunks.
- The resulting overlap the shared portion between consecutive chunks.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Choose a window size defining how much text each chunk covers.
> - Choose a stride smaller than the window size ensuring overlap between consecutive chunks.
> - Slide the window across the text creating one chunk at each step.
> - Continue until the window reaches the end of the document.

### 4.2 Internal processing

Non-overlapping chunks risk losing context right at the boundary where a sentence referring back to something just before the cut loses its connection entirely.

![Non-overlapping chunks losing context right at the boundary and a sentence referring back losing its connection](../images/sliding-window-chunking/1785786711794-388436855.png)

*This exact loss of context is the specific problem sliding window chunking is designed to prevent.*

### 4.3 Data flow

Text flows through the sliding window one step at a time with each step producing a new overlapping chunk until the entire document has been covered.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A sentence at the end of chunk 1 also appears at the start of chunk 2 preserving context across the boundary between them.

![A sentence at the end of chunk 1 also appearing at the start of chunk 2 preserving context across the boundary](../images/sliding-window-chunking/1785786713469-455653661.png)

*This shared content across the boundary is exactly the mechanism that keeps important context from being lost.*

### 5.2 Component interaction

- Sliding window chunking can be combined with any of the chunking strategies covered earlier in this module adding overlap on top.
- It relates closely to chunk overlap covered later in this module as its own dedicated topic.
- Sentence chunking covered in the next lesson offers yet another way to define clean chunk boundaries.

### 5.3 Scalability considerations

Overlap increases the total amount of stored content since shared portions get duplicated across multiple chunks adding some storage overhead.

### 5.4 Where it fits in production

Production RAG systems commonly add sliding window overlap on top of their primary chunking strategy specifically to reduce boundary-related context loss.

---

## 6. Examples

### 6.1 Beginner example

Slide a 6 word window with a stride of 4 words over one line of text. Each window repeats the last 2 words of the previous one.

```python
words = "Orders above Rs 499 ship free and arrive in two days across India".split()
window_size, stride = 6, 4

start = 0
while True:
    print(start, " ".join(words[start:start + window_size]))
    if start + window_size >= len(words):
        break
    start += stride

# Output:
# 0 Orders above Rs 499 ship free
# 4 ship free and arrive in two
# 8 in two days across India
```

The numbers on the left are the start positions. ship free and in two appear in two windows each so a phrase cut at one edge is whole in the next window.

### 6.2 Intermediate example

Index an office notice twice with 2 sentence chunks. Once with no overlap and once with a 1 sentence overlap. Then search for the parking cost with BM25.

```python
from rank_bm25 import BM25Okapi

sentences = [
    "The new office opens in Pune next month.",
    "It has 40 desks and two meeting rooms.",
    "The cafeteria serves lunch from 1 pm.",
    "Parking is free for the first year.",
    "After that the cost is Rs 1500 per month.",
    "Wifi details are on the notice board.",
]
query = "parking cost per month"

def chunk(sentences, size, stride):
    out, start = [], 0
    while True:
        out.append(" ".join(sentences[start:start + size]))
        if start + size >= len(sentences):
            return out
        start += stride

def best(chunks):
    tok = lambda s: s.lower().replace(".", "").split()
    scores = BM25Okapi([tok(c) for c in chunks]).get_scores(tok(query))
    return chunks[max(range(len(chunks)), key=lambda i: scores[i])]

print("No overlap:", best(chunk(sentences, size=2, stride=2)))
print("Overlap   :", best(chunk(sentences, size=2, stride=1)))

# Output:
# No overlap: After that the cost is Rs 1500 per month. Wifi details are on the notice board.
# Overlap   : Parking is free for the first year. After that the cost is Rs 1500 per month.
```

Without overlap the best chunk has the price but not the subject. After that the cost is Rs 1500 does not say what costs Rs 1500 or after what. With overlap the best chunk keeps both sentences together and answers the question fully.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> OpenAI file search cuts every uploaded file into windows of up to 800 tokens with 400 tokens of overlap by default. That is a 50 percent overlap so every token sits in about two chunks and the index is roughly twice the size of the text. Many self-built pipelines use a smaller overlap of about 10 to 25 percent to keep storage and embedding cost down. Both choices are valid. The right one comes from testing on your own questions.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example implementing sliding window chunking over a list of sentences.

```python
def sliding_window_chunk(sentences, window_size=3, stride=2):
    if stride <= 0 or stride > window_size:
        raise ValueError("stride must be between 1 and window_size")
    chunks = []
    start = 0
    while True:
        window = sentences[start:start + window_size]
        chunks.append(" ".join(window))
        if start + window_size >= len(sentences):
            break
        start += stride
    return chunks

sentences = [
    "Refunds take 5 days.",
    "A receipt is required.",
    "Contact support for help.",
    "Support is available 9 to 5.",
    "Email is the best channel.",
]
for n, chunk in enumerate(sliding_window_chunk(sentences), start=1):
    print(n, chunk)

# Output:
# 1 Refunds take 5 days. A receipt is required. Contact support for help.
# 2 Contact support for help. Support is available 9 to 5. Email is the best channel.
```

Production pipelines usually slide over tokens. This version uses the same 800 and 400 numbers as OpenAI file search and returns the token range of each window so you can store it as metadata.

```python
import tiktoken

enc = tiktoken.get_encoding("cl100k_base")

def token_windows(text, max_tokens=800, overlap_tokens=400):
    stride = max_tokens - overlap_tokens
    ids = enc.encode(text)
    windows = []
    for start in range(0, max(len(ids) - overlap_tokens, 1), stride):
        end = min(start + max_tokens, len(ids))
        windows.append({"start": start, "end": end, "text": enc.decode(ids[start:end])})
    return windows

text = " ".join(f"Clause {n} of the rental agreement." for n in range(1, 301))
print(len(enc.encode(text)), "tokens")
for w in token_windows(text):
    print(f"tokens {w['start']} to {w['end']}")

# Output:
# 2400 tokens
# tokens 0 to 800
# tokens 400 to 1200
# tokens 800 to 1600
# tokens 1200 to 2000
# tokens 1600 to 2400
```

### 7.2 Code explanation

- The stride being smaller than the window size is what creates overlap. Here window 3 and stride 2 give 1 shared sentence.
- The loop stops as soon as a window reaches the last sentence. The old version kept going and produced an extra chunk holding only the final sentence which was already inside the previous chunk.
- The check at the top rejects a stride of 0 which would loop forever and a stride larger than the window which would skip text.

### 7.3 Best coding practices

- Choose a stride noticeably smaller than the window size to guarantee meaningful overlap.
- Balance the amount of overlap against the extra storage and compute cost it introduces.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain text splitters take a chunk_overlap argument. TokenTextSplitter gives a true token sliding window. RecursiveCharacterTextSplitter carries whole earlier pieces into the next chunk up to chunk_overlap so its overlap starts at a separator.
- LlamaIndex SentenceSplitter and TokenTextSplitter take chunk_size and chunk_overlap in tokens.
- Managed RAG services expose overlap as a setting. OpenAI vector stores use chunk_overlap_tokens and Amazon Bedrock Knowledge Bases use overlapPercentage.

### 8.2 Frameworks

Most RAG frameworks include an overlap parameter as a standard configurable option alongside their main chunking strategy.

### 8.3 Tools

Chunk overlap visualization tools help inspect exactly how much content gets shared between consecutive chunks.

### 8.4 When to use each

Add sliding window overlap whenever boundary context loss is a genuine concern for the specific type of content being chunked.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Reduces the risk of losing important context right at a chunk boundary.
- Simple to implement and combine with any other chunking strategy.

### 9.2 Drawbacks

- Increases total storage since overlapping content gets duplicated across chunks.
- Too much overlap can lead to retrieving redundant information repeatedly.

### 9.3 Trade-offs

More overlap provides better continuity but requires more storage while less overlap requires less storage but provides weaker continuity across chunk boundaries.

![More overlap providing better continuity but more storage and less overlap providing less storage but weaker continuity](../images/sliding-window-chunking/1785786715002-573800268.png)

*This trade-off is exactly what needs balancing when choosing an appropriate overlap amount for a specific application.*

### 9.4 Common mistakes

- Using so much overlap that storage and retrieval costs increase significantly without meaningful quality gains.
- Using no overlap at all when context loss at boundaries is clearly hurting retrieval quality.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice commonly uses a modest overlap often a small percentage of the total chunk size as a reasonable default.

### 10.2 Optimization techniques

Test different overlap amounts directly against retrieval quality to find the right balance for a specific application.

### 10.3 Performance recommendations

Monitor storage growth from overlap alongside any retrieval quality improvements it provides confirming the trade-off is worthwhile.

---

## 11. Real Company Usage

### 11.1 OpenAI

File search in the OpenAI API defaults to 800 token chunks with 400 tokens of overlap. The overlap may be at most half of the chunk size.

### 11.2 Microsoft

The Text Split skill in Azure AI Search has a pageOverlapLength setting. Microsoft's published retrieval tests on Azure AI Search found 512 token chunks with 25 percent overlap to be a strong default.

### 11.3 Amazon

Amazon Bedrock Knowledge Bases let you set maximum tokens and an overlap percentage between consecutive chunks when you choose fixed size chunking.

### 11.4 Google

The Vertex AI RAG Engine takes chunk_size and chunk_overlap in its chunking configuration when files are imported into a corpus.

### 11.5 Production architecture

A typical production system applies a tuned overlap on top of its primary chunking strategy. It stores the start and end offset of each window so duplicate text can be merged before it reaches the prompt.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a sliding window chunking function and test how different overlap amounts affect retrieval of a boundary-spanning idea.

### 12.2 Step-by-step implementation

1. Create a short document containing a sentence that refers back to content just before a natural chunk boundary.
2. Chunk it with no overlap and test whether that reference loses its context.
3. Chunk it again with sliding window overlap and test the same reference.
4. Compare how well each approach preserves the connection.

### 12.3 Production-ready approach

A production-ready approach tunes overlap amount based on measured retrieval quality improvements avoiding excessive redundancy.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is setting the stride equal to or larger than the window size accidentally eliminating overlap entirely.

### 13.2 Debugging techniques

If boundary context still seems to be getting lost verify the stride is genuinely smaller than the window size.

### 13.3 Monitoring

Monitor total storage growth from overlap ensuring it stays within a reasonable expected range.

### 13.4 Logging

Log the window size and stride settings used for each ingestion run supporting easier comparison across configurations.

### 13.5 Security

Ensure overlapping chunks still correctly retain their links back to the original source document and its metadata.

### 13.6 Cost optimization

Choose the smallest overlap that still meaningfully preserves boundary context avoiding unnecessary storage and compute costs.

---

## 14. Summary

### 14.1 Key takeaways

- Sliding window chunking creates overlapping chunks to preserve context across boundaries.
- The stride determines how much overlap exists between consecutive chunks.
- More overlap improves continuity but increases storage and retrieval cost.

### 14.2 Important points to remember

- Sliding window chunking can be combined with any other chunking strategy covered in this module.
- A stride smaller than the window size is what actually creates overlap.
- The next lesson covers sentence chunking splitting cleanly at sentence boundaries.

### 14.3 Quick revision

Sliding window chunking creates overlapping chunks by moving a fixed-size window through the text in smaller steps than its size preserving important context that would otherwise be lost at chunk boundaries. The next lesson covers sentence chunking a cleaner approach that splits precisely at sentence boundaries.

