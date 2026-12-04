# Context Deduplication

*AI Engineer › RAG & Vector Search › Context Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/context-deduplication

The previous lesson covered context ordering arranging kept content for best model attention. This lesson covers context deduplication removing repeated information that shows up across multiple retrieved sources.

![A chunk and a near duplicate chunk identified as redundant with the duplicate removed](../images/context-deduplication/1785845089355-12317742.png)

*This is exactly what context deduplication does: it removes redundant content so the prompt is not wasted on repeats.*

---

## 1. Introduction

### 1.1 What is it?

Context deduplication finds chunks that repeat the same content and keeps only the best copy of each. Duplicates come in three kinds: the very same chunk returned twice (same id or same text) near duplicates whose text differs only slightly and semantic duplicates that state the same fact in different words.

### 1.2 Why does it exist?

Duplicates are common in real RAG systems. Multi-query and ensemble retrieval return the same chunk from several queries or retrievers. Overlapping chunking repeats sentences at chunk boundaries. Company wikis keep copies of the same policy on many pages. Every repeat wastes tokens and can take a top K slot that a different useful chunk should have had.

### 1.3 Why should you learn it?

Deduplication matters most after multi-query and ensemble retrieval from the Retrieval module. It is also one of the easiest ways to make room in the token budget without dropping anything genuinely new.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Receiving the same news update from three different sources and reading all three in full wastes time compared to reading it once and moving on to other information. Context deduplication does this same trimming for retrieved content.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Multiple retrieval methods each return a slightly different document but all three happen to state the same refund policy fact. Context deduplication solves this by keeping just one clear statement of that fact instead of three repeats.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without context deduplication combining multiple retrieval methods as covered in the retrieval module could waste significant context budget on redundant repeated information.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Context deduplication | Keeping one copy of each repeated piece of content among the retrieved chunks |
| Exact duplicate | The same chunk id or the same text after simple normalisation such as lowercasing and removing extra spaces |
| Near duplicate | Text that is almost the same with small edits such as an added phrase or different punctuation |
| Semantic duplicate | Different wording that states the same fact. Only embeddings or an LLM can catch these |
| Content hash | A fingerprint such as SHA-256 of normalised text used to spot exact duplicates quickly |
| MinHash and SimHash | Fingerprinting methods that estimate text overlap and find near duplicates in very large collections |

### 3.2 Fundamental principles

Document A and Document B both say refunds are processed within 7 working days. Their similarity is checked and the copy with the higher relevance score is kept while the other is dropped.

![Document A and Document B both stating refund within 30 days being checked for overlapping content keeping one and dropping the duplicate](../images/context-deduplication/1785793044122-952511431.png)

*This overlap detection is exactly what context deduplication accomplishes avoiding wasted space on repeated information.*

### 3.3 Important components

- The merged candidate set from one or more retrievers including chunk ids relevance scores and text.
- A cheap exact check (ids and content hashes) followed by a similarity check for near or semantic duplicates.
- A rule for which copy to keep such as highest score newest version or most complete text.
- The deduplicated set which then goes through top-K token budgeting and ordering.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Merge the results from all retrievers and sort them by relevance score.
> - Drop exact duplicates using the chunk id and a hash of the normalised text.
> - Compare each remaining chunk with the chunks already kept and drop it if its similarity is above a threshold.
> - Pass the unique chunks on to top-K selection token budgeting and context ordering.

### 4.2 Internal processing

Exact duplicates are removed with no comparison at all because a hash lookup is enough. Near duplicates are caught by word overlap measures such as TF-IDF cosine or MinHash. Semantic duplicates need embedding similarity. Distinct content is kept as it is.

![Comparing content pairs with exact duplicates removed immediately near duplicates removed if highly similar and distinct content kept](../images/context-deduplication/1785793045758-823548649.png)

*This tiered comparison approach handles both obvious exact repeats and more subtle near-duplicate content expressed with different wording.*

### 4.3 Data flow

Duplicate content that gets kept wastes budget without adding value. Duplicate content that gets removed frees that budget for genuinely distinct information.

![Duplicate content kept wasting budget without adding value and duplicate content removed freeing budget for distinct information](../images/context-deduplication/1785793047308-930256702.png)

*This exact efficiency gain is the practical value of deduplication directly connecting back to token budgeting covered earlier in this module.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Although this lesson comes after context ordering in the course deduplication should run before ordering and before the final top-K cut in the pipeline. Otherwise two copies of the same fact can take the strong first and last positions and push out a different useful chunk.

![Multiple retrieval methods covered earlier finding the same fact by several methods deduplicated before final context](../images/context-deduplication/1785793048856-531802619.png)

*This scenario is exactly why deduplication matters most when combining approaches like ensemble retrieval or multi-query retrieval both covered in the retrieval module.*

### 5.2 Component interaction

- Deduplication is most needed after ensemble retrieval and multi-query retrieval covered in the Retrieval module.
- In the pipeline permission filters run first inside the retrieval query. Deduplication then runs before score filtering token budgeting and ordering covered earlier in this module so those steps only see unique chunks.
- Prompt construction covered in the next lesson uses the filtered deduplicated and ordered chunks as its input.

### 5.3 Scalability considerations

Comparing every chunk with every other chunk grows with the square of the number of chunks. For 50 candidates that is only 1,225 pairs which is trivial. For deduplicating a whole corpus of millions of documents at indexing time use MinHash with locality sensitive hashing instead of pairwise comparison.

### 5.4 Where it fits in production

Deduplicate in two places. At indexing time remove copied pages so the index stays clean. At query time remove repeats that come from multi-query ensemble retrieval and overlapping chunks.

---

## 6. Examples

### 6.1 Beginner example

The code in section 7 runs both checks on six refund chunks. Watch which ones are caught by the exact check which one by the similarity check and which paraphrase slips through.

### 6.2 Intermediate example

Word overlap cannot catch the blog paraphrase because it shares almost no words with the policy. To catch semantic duplicates use normalised embeddings. The function below does this with sentence-transformers. The first run downloads a small model.

```python
import numpy as np
from sentence_transformers import SentenceTransformer

model = SentenceTransformer("sentence-transformers/all-MiniLM-L6-v2")


def semantic_dedup(chunks, threshold=0.85):
    ranked = sorted(chunks, key=lambda c: c["score"], reverse=True)
    vectors = model.encode([c["text"] for c in ranked], normalize_embeddings=True)
    kept = []
    for i in range(len(ranked)):
        if all(float(np.dot(vectors[i], vectors[j])) < threshold for j in kept):
            kept.append(i)
    return [ranked[i] for i in kept]
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A company help bot using multi-query retrieval sent the same refund paragraph to the model three times because it appeared on the policy page the FAQ page and a copied help article. Adding id and hash deduplication followed by an embedding similarity check freed about a third of the context budget for chunks about COD and pickup which had been pushed out before.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete two stage deduplication function. Stage one removes exact duplicates by id and content hash. Stage two removes near duplicates with TF-IDF cosine similarity from scikit-learn.

```python
import hashlib
import re

from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity


def normalise(text):
    return re.sub(r"\s+", " ", re.sub(r"[^a-z0-9 ]", " ", text.lower())).strip()


def deduplicate(chunks, near_threshold=0.7):
    ranked = sorted(chunks, key=lambda c: c["score"], reverse=True)

    seen_ids, seen_hashes, stage1, removed = set(), set(), [], []
    for c in ranked:
        digest = hashlib.sha256(normalise(c["text"]).encode()).hexdigest()
        if c["id"] in seen_ids or digest in seen_hashes:
            removed.append((c["id"], "exact duplicate"))
            continue
        seen_ids.add(c["id"])
        seen_hashes.add(digest)
        stage1.append(c)

    vectors = TfidfVectorizer(ngram_range=(1, 2)).fit_transform([normalise(c["text"]) for c in stage1])
    sims = cosine_similarity(vectors)
    kept = []
    for i, c in enumerate(stage1):
        match = next((j for j in kept if sims[i, j] >= near_threshold), None)
        if match is None:
            kept.append(i)
        else:
            removed.append((c["id"], f"near duplicate of {stage1[match]['id']} ({sims[i, match]:.2f})"))
    return [stage1[i] for i in kept], removed


chunks = [
    {"id": "policy-v3#2", "score": 0.91, "text": "Refunds are processed within 7 working days of pickup."},
    {"id": "policy-v3#2", "score": 0.88, "text": "Refunds are processed within 7 working days of pickup."},
    {"id": "faq-copy#9", "score": 0.86, "text": "Refunds are processed within 7 working days  of pickup!"},
    {"id": "help-page#4", "score": 0.80, "text": "Refunds are processed within 7 working days of pickup by our courier partner."},
    {"id": "cod-faq#1", "score": 0.72, "text": "COD orders are refunded to your bank account after you add the IFSC code."},
    {"id": "blog#12", "score": 0.60, "text": "Your money comes back in about a week once the courier collects the item."},
]

kept, removed = deduplicate(chunks)
print("Kept:", [c["id"] for c in kept])
for doc_id, reason in removed:
    print(f"Removed {doc_id}: {reason}")
```

Output:

```text
Kept: ['policy-v3#2', 'cod-faq#1', 'blog#12']
Removed policy-v3#2: exact duplicate
Removed faq-copy#9: exact duplicate
Removed help-page#4: near duplicate of policy-v3#2 (0.74)
```

The repeated policy-v3#2 and the copy with extra spaces and an exclamation mark were caught as exact duplicates after normalisation. The help page sentence that only adds by our courier partner was caught as a near duplicate at 0.74. The blog paraphrase survived because it uses different words. That is the job of the embedding check shown in section 6.2.

### 7.2 Code explanation

- Chunks are sorted by score first so the best copy of each duplicate group is the one that survives.
- normalise lowercases the text strips punctuation and collapses spaces so trivial differences do not hide an exact duplicate.
- The SHA-256 hash and the id set make the exact check a fast lookup.
- TF-IDF with word pairs gives a cosine similarity between 0 and 1. A chunk is dropped when it is at least 0.7 similar to any chunk already kept.
- Every removal is returned with its reason so you can log and audit it.

### 7.3 Best coding practices

- Keep the highest scoring or newest copy and drop the rest.
- Run cheap exact checks before expensive similarity checks.
- Normalise embeddings before using a dot product as cosine similarity.
- Tune the similarity threshold on real examples because the right value depends on the method and the embedding model.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain EmbeddingsRedundantFilter which drops documents whose embeddings are too similar. MultiQueryRetriever already returns a unique union of documents.
- scikit-learn for TF-IDF and cosine similarity and datasketch for MinHash and LSH at large scale.
- Maximal marginal relevance (MMR) search in most vector stores which prefers diverse results during retrieval itself.

### 8.2 Frameworks

MMR is worth knowing as a preventive step. It picks each next result by balancing relevance against similarity to results already picked so fewer duplicates are retrieved in the first place.

### 8.3 Tools

Track the number of tokens removed by deduplication and compare answer quality with and without it. RAG evaluation metrics such as context precision show whether freed space went to useful chunks.

### 8.4 When to use each

Apply context deduplication whenever combining results from multiple retrieval methods where overlapping content is especially likely.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Frees up context budget that would otherwise be wasted on repeated information.
- Especially valuable when combining multiple retrieval methods that can surface the same fact repeatedly.

### 9.2 Drawbacks

- An overly aggressive similarity threshold risks accidentally merging genuinely distinct content.
- Adds a pairwise comparison step introducing some processing overhead.

### 9.3 Trade-offs

A stricter similarity threshold removes more near duplicates but risks losing distinct nuance. A looser threshold preserves more nuance but leaves more redundancy.

### 9.4 Common mistakes

- Setting the similarity threshold too aggressive accidentally treating genuinely distinct content as duplicates.
- Skipping deduplication entirely when combining multiple retrieval methods wasting significant context budget.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to deduplicate by id and hash right after merging retriever results and to add an embedding similarity check when multi-query or ensemble retrieval is used.

### 10.2 Optimization techniques

Tune the similarity threshold using real evaluation data confirming it removes true duplicates without losing distinct nuance.

### 10.3 Performance recommendations

Run deduplication before top-K selection token budgeting and ordering so those steps work on unique chunks. Remove copied pages at indexing time as well so the problem does not start in the index.

---

## 11. Real Company Usage

### 11.1 Google

Google researchers described using SimHash to detect near duplicate web pages at crawl scale in a 2007 paper by Manku Jain and Das Sarma.

### 11.2 MinHash research

Andrei Broder introduced MinHash in the late 1990s to detect near duplicate documents for the AltaVista search engine. It is still the standard technique for large scale near duplicate detection.

### 11.3 LangChain

LangChain provides EmbeddingsRedundantFilter for removing near duplicate documents and its MultiQueryRetriever merges results from several queries as a unique union.

### 11.4 TII Falcon

The Technology Innovation Institute's RefinedWeb dataset paper for the Falcon models describes fuzzy deduplication with MinHash and exact substring deduplication of web text.

### 11.5 BigCode

The BigCode project behind The Stack code dataset used MinHash based near deduplication and reported that it improved the quality of trained models.

### 11.6 Vector databases

Vector databases and LangChain vector store wrappers commonly support MMR search which reduces redundant results at retrieval time.

### 11.7 Production architecture

A typical production RAG system combining multiple retrieval methods applies deduplication as a standard step before final context assembly.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a deduplication step for a system combining multiple retrieval methods and measure how much redundant content it removes.

### 12.2 Step-by-step implementation

1. Combine results from two different retrieval methods over the same document set.
2. Identify overlapping content that both methods happened to return.
3. Implement a similarity-based deduplication function to remove these overlaps.
4. Measure how much context budget the deduplication step actually frees up.

### 12.3 Production-ready approach

A production-ready approach tunes the deduplication similarity threshold using real evaluation data and monitors it as retrieval methods evolve.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is setting the similarity threshold too aggressively accidentally removing genuinely distinct content that only appears similar on the surface.

### 13.2 Debugging techniques

If context seems to be missing expected nuance check whether deduplication accidentally merged genuinely distinct candidates.

### 13.3 Monitoring

Monitor how much content gets removed by deduplication on average watching for unexpectedly high or low rates.

### 13.4 Logging

Log which candidates got merged as duplicates making it easier to audit deduplication decisions.

### 13.5 Security

Never merge chunks from sources with different access levels. If a public FAQ and an internal memo say the same thing keep the copy the current user is allowed to see. Run permission filtering before deduplication.

### 13.6 Cost optimization

Deduplication directly reduces wasted context budget letting more distinct useful information fit within the same limit.

---

## 14. Summary

### 14.1 Key takeaways

- Context deduplication removes repeated or highly similar information across retrieved sources.
- It is especially important when combining multiple retrieval methods covered in an earlier module.
- Tuning the similarity threshold carefully avoids losing genuinely distinct content.

### 14.2 Important points to remember

- Apply deduplication after combining results from multiple retrieval methods.
- Tune the similarity threshold using real evaluation data.
- The next lesson covers prompt construction assembling all pieces into the final prompt.

### 14.3 Quick revision

Context deduplication keeps one copy of repeated content using ids and hashes for exact duplicates and similarity checks for near and semantic duplicates. Run it before top-K budgeting and ordering so every slot holds unique information. The next lesson covers prompt construction which assembles the filtered deduplicated and ordered chunks into the final prompt.

