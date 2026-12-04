# Fixed Chunking

*AI Engineer › RAG & Vector Search › Chunking* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/fixed-chunking

The previous lesson covered why chunking matters for better retrieval. This lesson covers fixed chunking the simplest and most direct way to actually split text into pieces.

![A document split into fixed size chunks regardless of content simple but can cut through ideas](../images/fixed-chunking/1785844677314-851978015.png)

*This is exactly what fixed chunking does: it splits text into equal sized pieces without regard to meaning.*

---

## 1. Introduction

### 1.1 What is it?

Fixed chunking splits text into pieces of a set length and cuts at that length regardless of sentence or paragraph structure. The length can be counted in characters or words or tokens. Tokens are the units an embedding model actually reads so most production systems count tokens.

### 1.2 Why does it exist?

It exists because an embedding model can only read a limited number of tokens at once and a retriever works best on small focused pieces. Fixed chunking is the quickest way to meet both needs. It needs no parsing and no language rules and it gives every chunk a predictable size.

### 1.3 Why should you learn it?

Fixed chunking is often the first strategy anyone tries and understanding both its simplicity and its limitations sets up a clear comparison for the smarter strategies covered later in this module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Cutting a long roll of fabric every exact meter is quick and simple even if a cut occasionally lands in the middle of a printed pattern. Fixed chunking works the same way cutting text at a set length regardless of where the natural breaks actually are.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needs a quick working chunking solution to get their first RAG prototype running without overengineering the process. Fixed chunking solves this by offering a simple fast way to split text immediately.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a simple baseline like fixed chunking it would be harder to appreciate exactly what benefit more sophisticated chunking strategies covered later in this module actually provide.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Fixed chunking | Splitting text into pieces of a set character or word or token count |
| Chunk length | The fixed size used for each chunk such as 500 characters or 256 tokens |
| Token | A word piece produced by the model's tokenizer. One English word is about 1.3 tokens on average |
| Hard boundary | A chunk cut that ignores sentence or paragraph structure entirely |
| Tail chunk | The last chunk which is usually shorter than the chunk length |

### 3.2 Fundamental principles

A long document gets cut every N characters producing chunk 1 chunk 2 chunk 3 and so on regardless of where sentences or ideas naturally end.

![A long document being cut every N characters producing chunk 1 chunk 2 and chunk 3 in sequence](../images/fixed-chunking/1785786427298-321916073.png)

*This simple mechanical splitting is exactly what defines fixed chunking applied without any awareness of the text's actual structure.*

### 3.3 Important components

- A fixed chunk length defining exactly how many characters or words go into each piece.
- A cutting mechanism applying this fixed length mechanically across the whole document.
- The resulting chunks uniform in size but not necessarily aligned with natural text boundaries.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Choose a fixed chunk length like 500 characters or 100 words.
> - Start from the beginning of the document.
> - Cut a chunk of exactly that length then move to the next section.
> - Repeat until the entire document has been split into fixed-length chunks.

### 4.2 Internal processing

A fixed cut point that lands mid-sentence splits an idea awkwardly while one that happens to land at a natural break works out fine purely by chance.

![A fixed cut point landing mid-sentence splitting an idea awkwardly versus landing at a natural break working out fine](../images/fixed-chunking/1785786429107-61082503.png)

*This inconsistency sometimes clean and sometimes awkward is exactly the core limitation of fixed chunking's mechanical approach.*

### 4.3 Data flow

Text flows through the fixed chunking process in one continuous pass getting mechanically sliced at regular intervals without regard for its actual content structure.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The architecture is a single function between the loader and the embedder. The loader hands over clean text. The chunker cuts it every N units and attaches an id and source to each piece. The embedder turns each piece into a vector for the index. Fixed chunking is simple to implement and fast to run and its predictable sizes make cost and index size easy to estimate.

![Fixed chunking being simple to implement fast to run and producing predictable chunk sizes](../images/fixed-chunking/1785786430667-267810237.png)

*These practical advantages are exactly why fixed chunking remains a common starting point despite its structural limitations.*

### 5.2 Component interaction

- Fixed chunking is the simplest of the chunking strategies covered throughout this module.
- Recursive chunking covered in the next lesson directly addresses the boundary awkwardness fixed chunking can introduce.
- Chunk overlap covered later in this module is often added to fixed chunking to help reduce the impact of awkward cuts.

### 5.3 Scalability considerations

Fixed chunking runs extremely fast even on very large documents since it requires no understanding of sentence or paragraph structure at all.

### 5.4 Where it fits in production

Fixed chunking is commonly used for quick prototypes or content where sentence structure genuinely does not matter much for the retrieval task.

---

## 6. Examples

### 6.1 Beginner example

Split a short support note into chunks of 8 words each. Counting words instead of characters at least avoids cutting a word in half but the cuts still ignore sentences.

```python
def fixed_word_chunk(text, words_per_chunk=8):
    words = text.split()
    return [" ".join(words[i:i + words_per_chunk])
            for i in range(0, len(words), words_per_chunk)]

text = ("Your order ships within two days. Refunds take 5 business days "
        "after we receive a written request. Contact support on WhatsApp for help.")
for n, chunk in enumerate(fixed_word_chunk(text), start=1):
    print(n, chunk)

# Output:
# 1 Your order ships within two days. Refunds take
# 2 5 business days after we receive a written
# 3 request. Contact support on WhatsApp for help.
```

Chunk 2 starts with 5 business days and chunk 3 starts with request. A reader of either chunk alone misses part of the refund rule.

### 6.2 Intermediate example

Index the same policy text twice. Once with fixed 50 character chunks and once with one chunk per sentence. Then ask a question with BM25 keyword search from the rank-bm25 library and compare the best chunk from each index.

```python
from rank_bm25 import BM25Okapi

doc = ("Orders ship within two days. Refunds take 5 business days after we get "
       "your written request. Cash on delivery is available in most pin codes. "
       "Damaged items must be reported within 48 hours of delivery.")

def fixed_chunk(text, size):
    return [text[i:i + size] for i in range(0, len(text), size)]

def sentence_chunk(text):
    return [s.strip() + "." for s in text.split(".") if s.strip()]

def top_chunk(chunks, query):
    tokenize = lambda s: s.lower().replace(".", "").split()
    bm25 = BM25Okapi([tokenize(c) for c in chunks])
    scores = bm25.get_scores(tokenize(query))
    best = max(range(len(chunks)), key=lambda i: scores[i])
    return chunks[best]

query = "how many days do refunds take"
print("Fixed   :", repr(top_chunk(fixed_chunk(doc, 50), query)))
print("Sentence:", repr(top_chunk(sentence_chunk(doc), query)))

# Output:
# Fixed   : 'Orders ship within two days. Refunds take 5 busine'
# Sentence: 'Refunds take 5 business days after we get your written request.'
```

The fixed chunk wins the search because it contains the word refunds but the answer itself is cut off at busine. The sentence chunk carries the full answer. This is the core weakness of fixed chunking in one small test.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support team loads 2,000 help articles into a vector store using OpenAI file search with its default static chunking. Every file is cut into windows of at most 800 tokens with 400 tokens of overlap. No tuning is needed so the bot answers questions on day one. The team then reads 50 wrong answers and finds that many came from chunks cut in the middle of a refund table. That review tells them where a smarter splitter would pay off.

---

## 7. Code Implementation

### 7.1 Complete implementation

The first version counts characters. It is the plainest form of the idea.

```python
def fixed_chunk(text, chunk_size=100):
    chunks = []
    for i in range(0, len(text), chunk_size):
        chunks.append(text[i:i + chunk_size])
    return chunks

long_text = "Refund policy states that refunds take 5 business days to process after a written request is received."
chunks = fixed_chunk(long_text, chunk_size=40)
for chunk in chunks:
    print(chunk)

# Output:
# Refund policy states that refunds take 5
#  business days to process after a writte
# n request is received.
```

Production systems usually count tokens instead because embedding models limit input in tokens. The version below uses tiktoken and also gives every chunk an id that traces it back to its source file.

```python
import tiktoken

enc = tiktoken.get_encoding("cl100k_base")

def fixed_token_chunk(text, max_tokens=12, source="refund-policy.txt"):
    token_ids = enc.encode(text)
    chunks = []
    for n, start in enumerate(range(0, len(token_ids), max_tokens)):
        piece = token_ids[start:start + max_tokens]
        chunks.append({
            "id": f"{source}#{n}",
            "text": enc.decode(piece),
            "tokens": len(piece),
        })
    return chunks

policy = ("Refund policy states that refunds take 5 business days to process "
          "after a written request is received. Refunds go back to the original "
          "UPI ID or card.")
for c in fixed_token_chunk(policy):
    print(c["id"], c["tokens"], repr(c["text"]))

# Output:
# refund-policy.txt#0 12 'Refund policy states that refunds take 5 business days to'
# refund-policy.txt#1 12 ' process after a written request is received. Refunds go back'
# refund-policy.txt#2 9 ' to the original UPI ID or card.'
```

### 7.2 Code explanation

- range(0, len(text), chunk_size) gives the start of each chunk and the slice takes exactly chunk_size characters from there.
- The character version cut written into writte and n. Any chunk that starts or ends mid word is harder to embed and harder for a reader to trust.
- The token version never splits a token but it still cuts sentences. Chunk 1 ends before process and chunk 2 starts mid sentence.
- The last chunk is usually shorter than the rest. Very short tail chunks can be merged into the previous chunk.
- The id like refund-policy.txt#1 lets you show citations and delete or re-index chunks when the source changes.

### 7.3 Best coding practices

- Choose a chunk size that roughly matches the natural length of a meaningful idea in your content.
- Consider adding chunk overlap covered later in this module to reduce the impact of awkward cut points.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain text splitters (langchain-text-splitters package). TokenTextSplitter cuts fixed token windows. CharacterTextSplitter with separator set to an empty string cuts fixed character windows.
- LlamaIndex TokenTextSplitter which splits on whitespace and then fills chunks up to a token limit.
- Managed services such as OpenAI vector stores and Amazon Bedrock Knowledge Bases which expose fixed token chunking as a setting.

One detail trips up many beginners. CharacterTextSplitter is not a pure fixed chunker by default. It first splits on a separator which is a blank line by default and then merges pieces up to chunk_size. Text with no blank line stays as one oversized chunk and LangChain only logs a warning.

```python
from langchain_text_splitters import CharacterTextSplitter, TokenTextSplitter

text = "Refund policy states that refunds take 5 business days to process after a written request is received."

default_splitter = CharacterTextSplitter(chunk_size=40, chunk_overlap=0)
print(len(default_splitter.split_text(text)))

char_splitter = CharacterTextSplitter(separator="", chunk_size=40, chunk_overlap=0)
print(char_splitter.split_text(text))

token_splitter = TokenTextSplitter(encoding_name="cl100k_base", chunk_size=8, chunk_overlap=0)
print(token_splitter.split_text(text))

# Output:
# 1
# ['Refund policy states that refunds take 5', 'business days to process after a writte', 'n request is received.']
# ['Refund policy states that refunds take ', '5 business days to process after a written', ' request is received.']
```

### 8.2 Frameworks

Nearly every RAG framework includes a fixed chunking option as a simple readily available baseline.

### 8.3 Tools

Chunk length analysis tools help confirm that a chosen fixed size produces a reasonable number of chunks per document.

### 8.4 When to use each

Use fixed chunking for quick prototypes or content where structure does not matter much. Use recursive chunking covered next when clean meaningful boundaries matter more.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Extremely simple and fast to implement.
- Produces predictable uniform chunk sizes across an entire document.

### 9.2 Drawbacks

- Can awkwardly split sentences or ideas right in the middle.
- Ignores the document's actual structure entirely.

### 9.3 Trade-offs

Fixed chunking ignores sentence structure making it fast but prone to splitting ideas awkwardly while recursive chunking covered in the next lesson respects structure at the cost of slightly more implementation effort.

![Fixed chunking ignoring sentence structure being fast but splitting ideas awkwardly and recursive chunking respecting structure with slightly more effort but cleaner boundaries](../images/fixed-chunking/1785786432109-27528321.png)

*This trade-off is exactly what motivates moving beyond fixed chunking once retrieval quality genuinely matters.*

### 9.4 Common mistakes

- Sticking with fixed chunking in production when retrieval quality clearly suffers from awkward boundaries.
- Choosing a chunk size arbitrarily without testing its effect on actual retrieval results.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses fixed chunking mainly for quick prototypes moving to structure-aware strategies once quality genuinely matters.

### 10.2 Optimization techniques

Pair fixed chunking with some overlap between chunks covered later in this module to soften the impact of awkward cut points.

### 10.3 Performance recommendations

Test a few different fixed chunk sizes directly against real retrieval quality before settling on one.

---

## 11. Real Company Usage

### 11.1 OpenAI

The file search tool in the OpenAI API uses a static chunking strategy. By default each file is cut into chunks of at most 800 tokens with 400 tokens of overlap and both numbers can be changed when a file is added to a vector store.

### 11.2 Amazon

Amazon Bedrock Knowledge Bases offer a fixed size chunking option where you set the maximum tokens per chunk and an overlap percentage. Its default strategy also targets a fixed token size of about 300 tokens.

### 11.3 Microsoft

The Text Split skill in Azure AI Search cuts documents into pages of a maximum length with optional overlap. Microsoft's own retrieval tests on Azure AI Search reported 512 token chunks with 25 percent overlap as a strong default.

### 11.4 Meta

The original Retrieval Augmented Generation paper from Facebook AI Research in 2020 split Wikipedia into disjoint 100 word passages. That is fixed word chunking and it fed one of the most cited RAG systems.

### 11.5 Production architecture

Many production systems start with a managed fixed token setting like the ones above. Teams switch to structure aware splitting only for content where evaluation shows the fixed cuts are losing answers such as tables or long legal clauses.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a fixed chunking function and observe how often it splits sentences awkwardly on real text.

### 12.2 Step-by-step implementation

1. Write a fixed chunking function that splits text at a set character length.
2. Apply it to a real multi-sentence paragraph.
3. Review the resulting chunks noting any that split a sentence or idea awkwardly.
4. Experiment with different chunk sizes to see how the awkwardness changes.

### 12.3 Production-ready approach

A production-ready approach uses fixed chunking only after confirming through testing that its simplicity does not meaningfully hurt retrieval quality for the specific content type.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is choosing a chunk size far too small or too large without checking how it actually affects retrieval quality.

### 13.2 Debugging techniques

If retrieved chunks seem to cut off mid-sentence frequently consider moving to a structure-aware strategy like recursive chunking.

### 13.3 Monitoring

Monitor how often retrieved chunks appear to be missing context due to an awkward cut point.

### 13.4 Logging

Log the chunk size setting used for each ingestion run supporting easier comparison across different configurations.

### 13.5 Security

Ensure chunk-level metadata still correctly traces back to the original source document regardless of how the chunk boundary fell.

### 13.6 Cost optimization

Fixed chunking is computationally cheap requiring no natural language processing to determine where to split.

---

## 14. Summary

### 14.1 Key takeaways

- Fixed chunking splits text into pieces of a set character or word count.
- It is simple and fast but ignores the text's actual sentence and paragraph structure.
- It can awkwardly split meaningful ideas right in the middle.

### 14.2 Important points to remember

- Fixed chunking is a good starting baseline but often not the best choice for production quality.
- Adding overlap can help soften the impact of awkward cut points.
- The next lesson covers recursive chunking splitting more intelligently along natural boundaries.

### 14.3 Quick revision

Fixed chunking splits text into pieces of a set character or word count offering simplicity and speed at the cost of sometimes awkwardly splitting sentences or ideas. The next lesson covers recursive chunking a more intelligent strategy that splits along natural text boundaries instead.

