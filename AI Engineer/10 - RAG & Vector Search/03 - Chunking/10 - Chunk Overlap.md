# Chunk Overlap

*AI Engineer › RAG & Vector Search › Chunking* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/chunk-overlap

The previous lesson covered contextual chunking adding explanatory context into chunks. This lesson takes a closer more detailed look at chunk overlap the technique first introduced with sliding window chunking earlier in this module.

![One chunk sharing some text with the next chunk preserving context across the boundary](../images/chunk-overlap/1785844689869-348046532.png)

*This is exactly what chunk overlap does: it keeps a little shared text between chunks so context does not get lost at the edges.*

---

## 1. Introduction

### 1.1 What is it?

Chunk overlap is the amount of shared content between two consecutive chunks helping preserve context that would otherwise be lost right at the boundary between them.

### 1.2 Why does it exist?

Chunk overlap exists because any chunking boundary can cut a sentence or an idea in half. If a refund rule starts at the end of chunk 4 and finishes at the start of chunk 5 then neither chunk alone answers the question. Repeating a small slice of text across the boundary gives the second chunk the start of that idea too.

### 1.3 Why should you learn it?

Choosing the right overlap amount is a practical everyday decision in nearly every RAG pipeline making it worth understanding in real depth beyond the brief introduction given earlier in this module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Overlapping pages when scanning a stack of documents ensures nothing gets missed between one scanned sheet and the next. Chunk overlap gives text this same safety margin ensuring nothing important falls through the cracks at a chunk boundary.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needs to decide exactly how much overlap to use for their specific content balancing better context preservation against the extra storage cost. Understanding overlap in depth helps them make this decision deliberately rather than by guesswork.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a clear understanding of overlap trade-offs teams risk either wasting storage on excessive overlap or losing important context with too little.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Overlap amount | How much content often as a percentage two consecutive chunks share |
| Overlap percentage | The overlap amount expressed relative to total chunk size |
| Redundancy | Content stored more than once due to overlap between chunks |

### 3.2 Fundamental principles

A 500-character chunk shares its last 50 characters with the next chunk that starts with those same 50 characters before continuing with 450 new ones.

![A 500-character chunk sharing its last 50 characters with the next chunk that starts with those same 50 before continuing with 450 new characters](../images/chunk-overlap/1785787219035-983943845.png)

*This shared portion is exactly what defines the overlap between two consecutive chunks.*

### 3.3 Important components

- The base chunk size defining how much unique content each chunk primarily covers.
- The overlap amount defining how much gets shared with the neighboring chunk.
- The resulting redundancy the storage cost that comes with any amount of overlap.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Choose a base chunk size for the primary content of each chunk.
> - Choose an overlap amount typically a percentage of the chunk size.
> - When creating each new chunk include the tail end of the previous chunk as its starting overlap.
> - Continue this pattern across the entire document.

### 4.2 Internal processing

No overlap risks context loss at boundaries. A modest 10 to 20 percent overlap provides balanced protection. Heavy overlap of 50 percent or more creates significant redundancy and wasted storage.

![No overlap risking context loss a modest 10 to 20 percent overlap being balanced and 50 percent or more overlap creating heavy redundancy and wasted storage](../images/chunk-overlap/1785787220588-449766863.png)

*This spectrum shows exactly the range of overlap choices and why a moderate amount usually works best in practice.*

### 4.3 Data flow

The end portion of one chunk flows forward into the beginning of the next. As long as a sentence near the boundary is shorter than the overlap it appears whole in at least one of the two chunks. A sentence longer than the overlap can still be split so overlap reduces boundary loss but does not remove it completely.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Overlap means each new chunk moves forward by only part of its size. With 20 percent overlap each chunk advances 80 percent of its length so a document that gave 100 chunks with no overlap now gives about 100 / 0.8 = 125 chunks. The diagram below rounds this to roughly 120 units. In practice you should expect storage and embedding cost to grow by about 1 / (1 - overlap) times.

![100 chunks with no overlap needing 100 units of storage and the same chunks with 20 percent overlap needing roughly 120 units](../images/chunk-overlap/1785787221972-513741618.png)

*This storage increase is exactly the concrete cost that comes with adding overlap worth weighing against its context preservation benefit.*

### 5.2 Component interaction

- Chunk overlap works alongside any chunking strategy covered earlier in this module from fixed to hierarchical.
- It complements contextual chunking covered in the previous lesson as another way to reduce boundary-related context loss.
- Chunk size optimization covered in the next lesson considers overlap as one of the key tunable parameters alongside chunk size itself.

### 5.3 Scalability considerations

Overlap directly increases total storage and embedding cost since shared content gets stored and embedded more than once. At 10 percent overlap the cost grows by about 11 percent. At 20 percent it grows by about 25 percent and at 50 percent it almost doubles. On a corpus of 10 million chunks that difference shows up clearly in the embedding API bill and the vector database size.

### 5.4 Where it fits in production

Production RAG systems typically settle on a modest overlap percentage tuned specifically to the type of content being chunked.

---

## 6. Examples

### 6.1 Beginner example

Creating chunks with a small fixed overlap and visually inspecting the shared content between neighboring chunks.

LangChain exposes overlap through the chunk_overlap argument of its text splitters which now live in the langchain_text_splitters package. Note that the splitter carries over whole words or sentences rather than an exact character count so the real overlap is at most chunk_overlap characters.

```python
from langchain_text_splitters import RecursiveCharacterTextSplitter

text = (
    "Refunds are processed within 5 business days. "
    "This applies only to orders paid by UPI or card."
)

for overlap in [0, 20]:
    splitter = RecursiveCharacterTextSplitter(chunk_size=40, chunk_overlap=overlap)
    chunks = splitter.split_text(text)
    print(f"chunk_overlap={overlap}: {len(chunks)} chunks")
    for c in chunks:
        print("  |", c)
```

Output:

```text
chunk_overlap=0: 3 chunks
  | Refunds are processed within 5 business
  | days. This applies only to orders paid
  | by UPI or card.
chunk_overlap=20: 4 chunks
  | Refunds are processed within 5 business
  | within 5 business days. This applies
  | days. This applies only to orders paid
  | only to orders paid by UPI or card.
```

With no overlap the phrase "5 business days" is broken across two chunks. With 20 characters of overlap the second chunk holds the full phrase "within 5 business days" so a query about refund timelines can match it. Notice the extra chunk: that is the storage cost of overlap in action.

### 6.2 Intermediate example

Testing retrieval quality across several different overlap percentages on the same real document.

The script below measures how much text you actually store for different overlap settings. Pair these numbers with retrieval tests on your own queries to pick a setting.

```python
def chunk_with_overlap(text, chunk_size, overlap_percent):
    step = chunk_size - int(chunk_size * overlap_percent)
    chunks = []
    for i in range(0, len(text), step):
        chunks.append(text[i:i + chunk_size])
        if i + chunk_size >= len(text):
            break
    return chunks

text = "word " * 2000
for pct in [0.0, 0.1, 0.2, 0.5]:
    chunks = chunk_with_overlap(text, chunk_size=500, overlap_percent=pct)
    stored = sum(len(c) for c in chunks)
    print(f"overlap={int(pct*100):>2}%  chunks={len(chunks):>2}  stored_chars={stored}  ratio={stored/len(text):.2f}")
```

Output:

```text
overlap= 0%  chunks=20  stored_chars=10000  ratio=1.00
overlap=10%  chunks=23  stored_chars=11100  ratio=1.11
overlap=20%  chunks=25  stored_chars=12400  ratio=1.24
overlap=50%  chunks=39  stored_chars=19500  ratio=1.95
```

The ratio column follows the 1 / (1 - overlap) rule closely. Fifty percent overlap nearly doubles what you store and embed.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> OpenAI's file search tool uses a default static chunking strategy of 800 tokens per chunk with 400 tokens of overlap which is 50 percent. LangChain text splitters default to chunk_size 4000 and chunk_overlap 200 characters which is 5 percent. Most teams start somewhere between these two and tune with evaluation. A common starting point is 10 to 20 percent.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example implementing chunking with a configurable overlap percentage.

```python
def chunk_with_overlap(text, chunk_size=100, overlap_percent=0.2):
    overlap_size = int(chunk_size * overlap_percent)
    step = chunk_size - overlap_size
    chunks = []
    for i in range(0, len(text), step):
        chunks.append(text[i:i + chunk_size])
        if i + chunk_size >= len(text):
            break
    return chunks

text = "Refund policy states that refunds take 5 business days after a written request is received by support."
chunks = chunk_with_overlap(text, chunk_size=40, overlap_percent=0.25)
for c in chunks:
    print(c)
```

Output:

```text
Refund policy states that refunds take 5
nds take 5 business days after a written
 a written request is received by suppor
 by support.
```

### 7.2 Code explanation

- step is smaller than chunk_size that is exactly what creates the overlapping region between chunks.
- Adjusting overlap_percent directly controls how much content gets shared between consecutive chunks.
- step is chunk_size minus overlap_size. Here step is 40 - 10 = 30 so every chunk starts 30 characters after the previous one and shares 10 characters with it.
- The loop stops once a chunk reaches the end of the text so the last chunk is not followed by a useless tiny tail.
- This splitter cuts in the middle of words such as "suppor". Real splitters cut on separators like paragraphs and sentences first which is why the LangChain example above gives cleaner chunks.
- If overlap_percent is 1.0 then step becomes 0 and range() raises an error. Always keep overlap smaller than the chunk size.

### 7.3 Best coding practices

- Express overlap as a percentage of chunk size making it easy to scale consistently across different chunk sizes.
- Test several overlap percentages directly against retrieval quality before settling on a default.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain text splitters (package langchain_text_splitters) such as RecursiveCharacterTextSplitter and TokenTextSplitter with a chunk_overlap argument.
- LlamaIndex node parsers such as SentenceSplitter and TokenTextSplitter with a chunk_overlap argument.
- Managed services such as OpenAI file search and Amazon Bedrock Knowledge Bases which let you set overlap in tokens or as a percentage.

### 8.2 Frameworks

Nearly every RAG framework treats overlap as a standard easily adjustable parameter alongside chunk size.

### 8.3 Tools

Evaluation tools such as Ragas or a simple hit rate script let you compare overlap settings on the same set of test questions. Keep the question set fixed so only the overlap changes between runs.

### 8.4 When to use each

Measure overlap in the same unit as chunk size. If chunk size is in tokens set overlap in tokens using a token based splitter. Use more overlap for narrative or legal text where ideas run across sentences and little or no overlap for FAQ entries or product records that already stand alone.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Reduces the risk of losing important context right at a chunk boundary.
- Provides a simple tunable parameter for balancing context preservation against storage cost.

### 9.2 Drawbacks

- Increases total storage and embedding cost proportionally to the overlap amount.
- Excessive overlap can lead to retrieving redundant information repeatedly.

### 9.3 Trade-offs

Highly interconnected content like narrative text benefits from more overlap while independent self-contained facts need little to no overlap at all.

![Highly interconnected content like narrative text benefiting from more overlap and independent self-contained facts needing little to no overlap](../images/chunk-overlap/1785787223402-858143707.png)

*Matching overlap amount to the actual nature of the content is exactly the key insight for tuning this parameter well.*

### 9.4 Common mistakes

- Using the same overlap percentage for every type of content without considering how interconnected the ideas actually are.
- Setting overlap so high that storage costs balloon without a corresponding retrieval quality benefit.

---

## 10. Best Practices

### 10.1 Industry standards

There is no single industry standard. Published defaults range from about 5 percent in LangChain splitters to 50 percent in OpenAI file search. Many teams start at 10 to 20 percent and then adjust based on evaluation results for their content.

### 10.2 Optimization techniques

Tune overlap specifically for the type of content being chunked using more for narrative text and less for independent facts.

### 10.3 Performance recommendations

Measure both retrieval quality and storage cost across different overlap settings choosing the point that best balances both.

---

## 11. Real Company Usage

### 11.1 Google Vertex AI RAG Engine

Vertex AI RAG Engine lets you set chunk_size and chunk_overlap when you import files into a RAG corpus so overlap is a first class setting in Google's managed RAG service.

### 11.2 OpenAI file search

OpenAI vector stores for file search accept a static chunking strategy with max_chunk_size_tokens and chunk_overlap_tokens. The default is 800 tokens with 400 tokens of overlap and the overlap may not exceed half the chunk size.

### 11.3 LangChain

LangChain text splitters take chunk_size and chunk_overlap and raise a ValueError if the overlap is larger than the chunk size. This is the most common way Python RAG projects set overlap today.

### 11.4 LlamaIndex

LlamaIndex node parsers such as SentenceSplitter take a chunk_overlap value and try to keep whole sentences inside the overlap instead of cutting words.

### 11.5 Amazon Bedrock Knowledge Bases

Bedrock Knowledge Bases offer fixed size chunking configured with maxTokens and overlapPercentage so teams on AWS set overlap as a percentage of chunk size.

### 11.6 Microsoft Azure AI Search

The Text Split skill in Azure AI Search has a pageOverlapLength setting so documents can be split into overlapping pages during indexing.

### 11.7 Production architecture

A typical production system settles on a tuned overlap percentage specific to each content type balancing context preservation against storage cost.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Test several overlap percentages on the same document and measure their effect on both storage and retrieval quality.

### 12.2 Step-by-step implementation

1. Chunk a document with 0 percent overlap and measure total chunk count and storage.
2. Repeat with 10 20 and 50 percent overlap measuring the same metrics each time.
3. Test retrieval quality against a boundary-spanning query for each overlap setting.
4. Compare the results to identify the best balance for this specific content.

### 12.3 Production-ready approach

A production-ready approach tunes overlap specifically per content type documenting the reasoning behind each chosen setting.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug in hand written chunkers is setting overlap equal to or larger than the chunk size. The step becomes zero or negative and the loop either crashes or never moves forward. Another is mixing units such as a chunk size in tokens with an overlap in characters which gives far less overlap than intended.

### 13.2 Debugging techniques

If storage costs seem unexpectedly high check whether the overlap percentage is set higher than actually necessary for the content type.

### 13.3 Monitoring

Monitor total storage growth relative to document count watching for overlap settings that are inflating costs unnecessarily.

### 13.4 Logging

Log the overlap setting used for each ingestion run supporting easier comparison and tuning over time.

### 13.5 Security

Ensure overlapping content still correctly carries its metadata and access control settings from the original source document.

### 13.6 Cost optimization

Choose the smallest overlap percentage that still meaningfully preserves context avoiding unnecessary storage and compute costs.

---

## 14. Summary

### 14.1 Key takeaways

- Chunk overlap is the amount of shared content between two consecutive chunks.
- A modest overlap often 10 to 20 percent balances context preservation against storage cost well.
- The right overlap amount depends on how interconnected the content actually is.

### 14.2 Important points to remember

- More overlap increases storage and compute cost proportionally.
- Highly interconnected content benefits from more overlap than independent self-contained facts.
- The next lesson covers chunk size optimization tuning size for the best retrieval results.

### 14.3 Quick revision

Chunk overlap shares a portion of content between consecutive chunks to preserve context at their boundaries with the right amount depending on how interconnected the content actually is and how much storage cost is acceptable. The next lesson covers chunk size optimization exploring how to tune chunk size itself for the best possible retrieval results.

