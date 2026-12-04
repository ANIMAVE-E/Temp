# Deduplication

*AI Engineer › RAG & Vector Search › Document Ingestion* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/deduplication

The previous lesson covered metadata extraction pulling useful details alongside text. This lesson covers deduplication removing repeated or near-identical content that would otherwise clutter a RAG system's knowledge base.

![Document A and a duplicate copy identified as duplicates with one copy removed](../images/deduplication/1785844620137-40942679.png)

*This is exactly what deduplication does: it finds and removes redundant copies of the same content.*

---

## 1. Introduction

### 1.1 What is it?

Deduplication identifies and removes repeated or near-identical content from a knowledge base keeping only meaningfully unique documents.

### 1.2 Why does it exist?

Deduplication exists because real-world data sources often contain the exact same or very similar content copied across multiple documents wasting space and hurting retrieval quality.

### 1.3 Why should you learn it?

Duplicates are everywhere in company data. The same HR policy sits in Confluence in a shared drive and as an email attachment. Web crawls fetch the same page under several URLs. If five copies land in the index a top 5 search can return the same paragraph five times and leave no room for the chunk that actually answers the question.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A bookshelf with five identical copies of the same book wastes space that could hold five different useful titles instead. A knowledge base full of duplicate content has this same wasted potential crowding out genuinely diverse information.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team notices their RAG system keeps retrieving the same answer from five nearly identical copies of the same document all copied across different internal wikis. Deduplication solves this by keeping just one clean unique version.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without deduplication a knowledge base can quietly fill up with redundant copies wasting storage and crowding out genuinely useful unique content during retrieval.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Exact duplicate | Content that is identical to another document after normalization (same text ignoring spacing and case) |
| Near duplicate | Content that is almost the same text with small edits such as a changed footer extra punctuation or one updated sentence |
| Semantic duplicate | Content expressing the same idea with clearly different wording |
| Hash fingerprint | A short fixed length value such as SHA-256 computed from the text. Equal text gives an equal hash |
| Shingles and Jaccard similarity | Overlapping word groups taken from a text. Jaccard similarity is the shared shingles divided by all shingles of the two texts |
| MinHash and LSH | Techniques that estimate Jaccard similarity from small signatures and find likely pairs without comparing every pair |
| Deduplication | The process of identifying and removing these redundant documents |

### 3.2 Fundamental principles

An exact duplicate (an identical text copy) is easy to detect with a hash. A near duplicate (the same text with small edits) is found by comparing word overlap. A semantic duplicate (the same idea reworded) needs embedding similarity which is the most expensive check and the most likely to merge things that should stay separate.

![An exact duplicate being an identical text copy easy to detect and remove and a near duplicate being the same idea slightly reworded harder to detect](../images/deduplication/1785786137615-638638345.png)

*This distinction between exact and near duplicates is exactly why deduplication needs more than one single detection technique.*

### 3.3 Important components

- A duplicate detection method ranging from simple exact matching to embedding-based similarity.
- A removal or merging strategy deciding what happens once duplicates are found.
- The resulting clean unique knowledge base ready for chunking and embedding.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Normalize each document and compute a hash fingerprint to remove exact duplicates.
> - Compare word shingles (with MinHash and LSH at scale) to find near duplicates.
> - Optionally use embedding similarity (covered in a later module) to flag semantic duplicates for review.
> - Pick which copy to keep using metadata such as the latest updated date or the most trusted source and record what was removed.
> - Pass the resulting unique documents forward into the rest of the ingestion pipeline.

### 4.2 Internal processing

Ingested documents get checked for exact or near duplicates. Redundant copies get removed leaving a clean unique knowledge base as the final result.

![Ingested documents being checked for exact or near duplicates removing redundant copies and producing a clean unique knowledge base](../images/deduplication/1785786139131-437522730.png)

*This check-and-remove process is exactly what keeps a knowledge base from accumulating unnecessary redundancy over time.*

Deciding which copy survives matters as much as finding duplicates. Two versions of a leave policy can be 95 percent identical and still differ in the one sentence that matters (24 days versus 21 days). That is why the kept copy should be chosen by metadata such as the newest effective date and why near duplicates of policies or prices are better flagged for review than deleted automatically.

### 4.3 Data flow

Documents flow through duplicate detection and only unique non-redundant documents flow forward into chunking and embedding.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Duplicate content in a knowledge base causes the same answer to get retrieved multiple times and wastes retrieval slots on redundant content instead of genuinely diverse information.

![Duplicate content causing the same answer to be retrieved multiple times and wasting retrieval slots on redundant content](../images/deduplication/1785786140609-365493960.png)

*This wasted retrieval capacity is exactly the practical problem deduplication solves for a production RAG system.*

### 5.2 Component interaction

- Deduplication works alongside data cleaning and metadata extraction both covered earlier in this module as a quality control step. It relies on text normalization from earlier in this module so that spacing and case differences do not hide exact duplicates.
- Semantic duplicate detection relies on the embeddings covered in a later module of this category.
- Incremental ingestion covered in the next lesson needs to account for deduplication when adding new content over time.

### 5.3 Scalability considerations

Checking every document against every other document for duplicates can become expensive at scale often requiring efficient approximate techniques instead of brute-force comparison.

### 5.4 Where it fits in production

Production ingestion pipelines run deduplication regularly especially when pulling from multiple overlapping data sources that might contain the same content.

---

## 6. Examples

### 6.1 Beginner example

Hashing raw text misses copies that differ only in spacing or case. Hashing a normalized key catches them.

```python
import hashlib
import re

def fingerprint(text):
    key = re.sub(r"\s+", " ", text).strip().casefold()
    return hashlib.sha256(key.encode("utf-8")).hexdigest()

a = "Refunds take 5 days."
b = "refunds  take 5 days.\n"
print(hashlib.sha256(a.encode()).hexdigest() == hashlib.sha256(b.encode()).hexdigest())
print(fingerprint(a) == fingerprint(b))
```

Output:

```text
False
True
```

### 6.2 Intermediate example

Comparing two reworded documents. Word based TF-IDF cosine similarity gives the paraphrase 0.67 and an unrelated document 0.04. Lexical methods catch heavy word overlap but can miss paraphrases that share few words. This is where an embedding model from the later Embeddings module does better at a higher compute cost.

```python
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

docs = [
    "Employees can claim travel expenses within 30 days of the trip.",
    "Employees may claim their travel expenses within 30 days after the trip.",
    "The cafeteria is open from 8 am to 8 pm on weekdays.",
]
vectors = TfidfVectorizer().fit_transform(docs)
scores = cosine_similarity(vectors)
print(round(scores[0, 1], 2), round(scores[0, 2], 2))
```

Output:

```text
0.67 0.04
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Enterprise knowledge bases often accumulate duplicate content across multiple internal wikis and shared drives making deduplication an essential ongoing part of maintaining retrieval quality.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of a two stage deduplicator. Stage one removes exact duplicates using a hash of normalized text. Stage two removes near duplicates using Jaccard similarity of 3 word shingles. Documents are processed newest first so the latest copy is always the one kept and every removal is recorded.

```python
import hashlib
import re

def normalize(text):
    return re.sub(r"\s+", " ", text).strip().casefold()

def shingles(text, size=3):
    words = re.findall(r"\w+", normalize(text))
    return {" ".join(words[i:i + size]) for i in range(max(len(words) - size + 1, 1))}

def jaccard(a, b):
    return len(a & b) / len(a | b)

def deduplicate(documents, threshold=0.7):
    by_hash, removed = {}, []
    for doc in sorted(documents, key=lambda d: d["updated_at"], reverse=True):
        digest = hashlib.sha256(normalize(doc["text"]).encode()).hexdigest()
        if digest in by_hash:
            removed.append((doc["id"], by_hash[digest]["id"], "exact"))
        else:
            by_hash[digest] = doc

    kept = []
    for doc in by_hash.values():
        doc_shingles = shingles(doc["text"])
        match = next((k for k in kept if jaccard(doc_shingles, k["shingles"]) >= threshold), None)
        if match:
            removed.append((doc["id"], match["id"], "near"))
        else:
            kept.append({**doc, "shingles": doc_shingles})
    return [{k: v for k, v in d.items() if k != "shingles"} for d in kept], removed

documents = [
    {"id": "wiki-1", "updated_at": "2026-03-01", "text": "Laptops are replaced every four years. Raise a ticket on the IT portal to request a new laptop before the due date."},
    {"id": "drive-7", "updated_at": "2025-01-10", "text": "Laptops are replaced every four years.  Raise a ticket on the IT portal to request a new laptop before the due date!"},
    {"id": "wiki-2", "updated_at": "2026-03-01", "text": "laptops are replaced every four years. raise a ticket on the IT portal to request a new laptop before the due date."},
    {"id": "wiki-9", "updated_at": "2026-02-01", "text": "Monitors are replaced every six years. Raise a ticket on the facilities portal."},
]
kept, removed = deduplicate(documents)
print("kept:", [d["id"] for d in kept])
print("removed:", removed)
```

Output:

```text
kept: ['wiki-1', 'wiki-9']
removed: [('wiki-2', 'wiki-1', 'exact'), ('drive-7', 'wiki-1', 'near')]
```

### 7.2 Code explanation

- The original version hashed raw text so a copy with an extra space or different case survived and it kept whichever copy appeared first in the list rather than the newest one.
- normalize collapses whitespace and casefolds before hashing so wiki-2 is caught as an exact duplicate of wiki-1.
- shingles builds overlapping 3 word groups ignoring punctuation. drive-7 differs only in spacing and an exclamation mark so its Jaccard score with wiki-1 is above 0.7 and it is removed as a near duplicate.
- The loop compares each document with every kept one which is fine for thousands of documents. For millions use MinHash with LSH (for example the datasketch library) so only likely pairs are compared.

### 7.3 Best coding practices

- Use exact hash-based deduplication on normalized text first since it is fast and catches the simplest case of redundancy.
- Follow up with shingle or MinHash checks for near duplicates and treat embedding based semantic matches as candidates for review.
- Choose the surviving copy by metadata (newest or most authoritative) and keep a log of removed ids and why.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Python hashlib for exact fingerprints.
- datasketch providing MinHash and MinHash LSH for near duplicate detection on large collections.
- Sentence Transformers and FAISS for embedding based semantic duplicate search.
- text-dedup and the datatrove library from Hugging Face for dataset scale exact and MinHash deduplication.

### 8.2 Frameworks

Data quality frameworks often include deduplication as a standard step in their processing pipelines.

### 8.3 Tools

Similarity clustering tools help group near-duplicate documents together for review or automatic merging.

### 8.4 When to use each

Use exact hashing always. Add MinHash near duplicate detection when pulling the same content from several sources or crawling the web. Use embedding similarity only to find candidates and confirm with metadata or a human before deleting since two documents about the same topic are not necessarily redundant.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Keeps a knowledge base clean efficient and free of wasted redundancy.
- Improves retrieval quality by avoiding repeated redundant results.

### 9.2 Drawbacks

- Near-duplicate detection requires more compute than simple exact matching.
- Overly aggressive deduplication risks removing content that is actually meaningfully different.

### 9.3 Trade-offs

Comparing two documents by embedding similarity can reveal a likely near duplicate when their similarity is very high but this comparison costs more compute than simple exact matching.

![Two documents having their embedding similarity compared with very high similarity indicating a likely near duplicate](../images/deduplication/1785786142066-677797258.png)

*This similarity-based check is exactly how near-duplicate detection catches redundant content that exact matching alone would miss.*

### 9.4 Common mistakes

- Relying only on exact matching and missing reworded near-duplicate content entirely.
- Setting a similarity threshold too aggressive accidentally removing genuinely distinct documents.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice combines exact and near-duplicate detection running both as part of a standard ingestion quality pipeline.

### 10.2 Optimization techniques

Use efficient approximate similarity search techniques for near-duplicate detection at scale rather than comparing every document pair directly.

### 10.3 Performance recommendations

Tune similarity thresholds carefully balancing catching genuine duplicates against preserving meaningfully distinct content.

---

## 11. Real Company Usage

### 11.1 AltaVista and MinHash

MinHash was introduced by Andrei Broder in 1997 while working on the AltaVista search engine to detect near duplicate web pages. The same idea is still the standard way to find near duplicates at scale.

### 11.2 Google

The 2021 Google paper Deduplicating Training Data Makes Language Models Better found large amounts of repeated text in common training datasets and showed that removing exact substrings and MinHash near duplicates reduced memorised output and did not hurt model quality.

### 11.3 Meta

Meta researchers published SemDeDup in 2023 which removes semantic duplicates by clustering embeddings and dropping items that are very close within a cluster.

### 11.4 Hugging Face

The FineWeb dataset applied MinHash deduplication to Common Crawl data and published the full pipeline in the datatrove library.

### 11.5 Production architecture

A typical production ingestion pipeline runs deduplication as a dedicated stage especially when combining content from multiple potentially overlapping data sources. It stores each document hash so a new copy arriving later is caught at once without rescanning the index.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a deduplication pipeline that catches both exact and near-duplicate documents in a small sample set.

### 12.2 Step-by-step implementation

1. Create a small set of documents including exact duplicates and reworded near duplicates.
2. Apply exact hash-based deduplication first.
3. Apply embedding similarity comparison to catch the remaining near duplicates.
4. Confirm the final set contains only meaningfully unique documents.

### 12.3 Production-ready approach

A production-ready approach runs deduplication as a regular scheduled step especially after ingesting from new or overlapping data sources.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is setting a near-duplicate similarity threshold too loose accidentally merging genuinely distinct documents together.

### 13.2 Debugging techniques

If unique content seems to be missing check whether the deduplication threshold was set too aggressively.

### 13.3 Monitoring

Monitor how many documents get removed during deduplication over time watching for unexpected spikes that could signal an overly aggressive threshold.

### 13.4 Logging

Log which documents were identified as duplicates and removed supporting easier review and correction if needed.

### 13.5 Security

Be cautious when deduplicating across documents with different access levels ensuring the kept version retains appropriate access metadata.

### 13.6 Cost optimization

Deduplication reduces storage and retrieval compute costs by eliminating redundant content from the knowledge base.

---

## 14. Summary

### 14.1 Key takeaways

- Deduplication removes repeated or near-identical content from a knowledge base.
- Exact duplicates are easy to catch while near duplicates need embedding-based similarity checks.
- Deduplication improves both storage efficiency and retrieval quality.

### 14.2 Important points to remember

- Combine exact and near-duplicate detection for the most thorough results.
- Overly aggressive deduplication risks removing genuinely distinct content.
- The next lesson covers incremental ingestion updating the knowledge base efficiently over time.

### 14.3 Quick revision

Deduplication removes repeated or near-identical content from a knowledge base using exact matching for identical copies and embedding similarity for reworded near duplicates. The next lesson covers incremental ingestion exploring how to update a knowledge base efficiently over time without reprocessing everything from scratch.

