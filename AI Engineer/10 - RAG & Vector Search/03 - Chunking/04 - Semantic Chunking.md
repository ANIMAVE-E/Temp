# Semantic Chunking

*AI Engineer › RAG & Vector Search › Chunking* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/semantic-chunking

The previous lesson covered recursive chunking splitting along structural boundaries like paragraphs and sentences. This lesson covers semantic chunking that splits text based on where its actual meaning shifts rather than just its punctuation.

![A document split where the topic or meaning shifts so chunks follow meaning rather than fixed size](../images/semantic-chunking/1785844680665-297621122.png)

*This is exactly what semantic chunking does: it splits text based on where the meaning actually changes.*

---

## 1. Introduction

### 1.1 What is it?

Semantic chunking splits text at points where its meaning shifts. It embeds each sentence as a vector and measures how far apart neighbouring sentences are. A big jump in distance is treated as a topic change and a new chunk starts there. Punctuation is used only to find sentences and not to decide where chunks end.

### 1.2 Why does it exist?

Semantic chunking exists because structural boundaries like paragraph breaks do not always align with where a topic actually changes and meaning-based splitting can catch this more reliably.

### 1.3 Why should you learn it?

Semantic chunking is the first strategy in this module that looks at meaning instead of layout. Learning it also teaches you when not to use it. Published tests show it is slower than recursive chunking and does not always retrieve better so you need to measure it on your own data.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> An editor splitting a long article into sections pays attention to where the actual topic changes not just where a paragraph happens to end. Semantic chunking gives a RAG pipeline this same topic-aware sense of where to split.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team notices recursive chunking sometimes groups two unrelated topics into one chunk simply because they appear in the same paragraph. Semantic chunking solves this by detecting the actual shift in meaning and splitting there instead.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without semantic chunking structural boundaries alone can sometimes group genuinely unrelated ideas together or split a genuinely connected idea apart.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Semantic chunking | Splitting text based on shifts in meaning rather than punctuation |
| Sentence embedding | A vector that represents the meaning of one sentence |
| Cosine distance | 1 minus cosine similarity. 0 means same direction and larger values mean less related |
| Breakpoint | A gap between two sentences where the distance is high enough to start a new chunk |
| Percentile threshold | A cutoff set from the document's own distances such as the top 5 percent instead of a fixed number |

### 3.2 Fundamental principles

Sentence 1 and sentence 2 both about refunds compare as similar and stay in the same chunk. Sentence 3 that switches to a shipping topic compares as very different so a new chunk starts there instead.

![Sentence 1 and sentence 2 about refunds being similar and staying in the same chunk and sentence 3 switching to shipping being very different and starting a new chunk](../images/semantic-chunking/1785786615136-967867892.png)

*This comparison of consecutive sentence embeddings is exactly how semantic chunking detects a genuine topic shift.*

### 3.3 Important components

- Sentence embeddings which were covered in the Deep Learning Fundamentals part of this course. Each sentence becomes a vector.
- A breakpoint rule. Most libraries mark a breakpoint where the distance is above a percentile of all distances in the document such as the 95th.
- A size guard that closes a chunk after a maximum number of sentences or tokens so one long topic does not become one huge chunk.
- The resulting chunks each internally cohesive around one consistent topic.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Split the document into individual sentences.
> - Compute an embedding for each sentence.
> - Compute the cosine distance between each pair of consecutive sentences.
> - Pick a cutoff such as the 95th percentile of those distances.
> - Start a new chunk wherever the distance is above the cutoff or the current chunk is already too long.

### 4.2 Internal processing

When meaning shifts significantly between consecutive sentences that point marks a natural topic boundary. When meaning does not shift much the sentences likely belong to the same topic and should stay together.

![Meaning shifting significantly marking a natural topic boundary and meaning not shifting much meaning the same topic and staying together](../images/semantic-chunking/1785786616658-115755722.png)

*This decision based purely on meaning rather than punctuation is exactly what makes semantic chunking so content-aware.*

### 4.3 Data flow

Sentences flow through an embedding model in one batch. The distances between neighbours form a list with one value per gap. The gaps above the cutoff become chunk boundaries and the sentences between two boundaries are joined into one chunk.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Recursive chunking bases its boundaries on punctuation making it fast but occasionally grouping unrelated ideas together. Semantic chunking bases its boundaries on meaning making it slower but better at grouping genuinely related ideas.

![Recursive chunking basing boundaries on punctuation being fast but grouping unrelated ideas and semantic chunking basing boundaries on meaning being slower but grouping related ideas](../images/semantic-chunking/1785786618271-872143293.png)

*This trade-off speed versus meaning-awareness is exactly the choice between recursive chunking covered in the previous lesson and semantic chunking covered here.*

### 5.2 Component interaction

- Semantic chunking relies on the sentence embeddings covered in Deep Learning Fundamentals and the embedding APIs covered in Prompting and APIs.
- It offers a meaning-aware alternative to the structural recursive chunking covered in the previous lesson.
- Sliding window chunking in the next lesson and chunk overlap later in this module can be combined with it so facts near a boundary are not lost.
- Contextual chunking later in this module solves a different problem. It adds document context to each chunk after splitting.

### 5.3 Scalability considerations

Semantic chunking requires embedding every sentence upfront just to determine chunk boundaries adding more compute than a simple structural split.

![Semantic chunking requiring embedding every sentence upfront adding more compute than simple structural splitting](../images/semantic-chunking/1785786620125-342885444.png)

*This added compute cost is exactly the practical trade-off to weigh against semantic chunking's improved quality.*

### 5.4 Where it fits in production

Production systems use semantic chunking specifically for content where topic boundaries genuinely matter and the extra compute cost is justified by the quality improvement.

---

## 6. Examples

### 6.1 Beginner example

Measure how similar each sentence is to the next one. This beginner version uses TF-IDF vectors from scikit-learn so it runs without downloading a model. TF-IDF only sees shared words but the idea is the same with real embeddings.

```python
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

sentences = [
    "Refunds take 5 business days.",
    "Refunds go back to the same UPI ID.",
    "Shipping is free above Rs 499.",
    "Shipping to metro cities takes 2 days.",
]
vectors = TfidfVectorizer(stop_words="english").fit_transform(sentences)
for i in range(len(sentences) - 1):
    score = cosine_similarity(vectors[i], vectors[i + 1])[0, 0]
    print(f"{i + 1} -> {i + 2}: similarity {score:.2f}")

# Output:
# 1 -> 2: similarity 0.26
# 2 -> 3: similarity 0.00
# 3 -> 4: similarity 0.16
```

The similarity drops to 0.00 between sentence 2 and sentence 3. That is where the text moves from refunds to shipping and where a semantic chunker would cut.

### 6.2 Intermediate example

Turn those distances into chunks. The function takes any embed function so you can test it with TF-IDF now and swap in a real embedding model later. It uses a percentile cutoff and a maximum chunk length.

```python
import numpy as np
from sklearn.feature_extraction.text import TfidfVectorizer

def semantic_chunk(sentences, embed, percentile=80, max_sentences=6):
    vectors = np.asarray(embed(sentences), dtype=float)
    vectors = vectors / np.linalg.norm(vectors, axis=1, keepdims=True)
    distances = 1 - np.sum(vectors[:-1] * vectors[1:], axis=1)
    cutoff = np.percentile(distances, percentile)
    chunks, current = [], [sentences[0]]
    for i, distance in enumerate(distances, start=1):
        if distance > cutoff or len(current) >= max_sentences:
            chunks.append(" ".join(current))
            current = []
        current.append(sentences[i])
    chunks.append(" ".join(current))
    return chunks, distances, cutoff

def tfidf_embed(sentences):
    return TfidfVectorizer(stop_words="english").fit_transform(sentences).toarray()

sentences = [
    "Refunds take 5 business days.",
    "Refunds go back to the same UPI ID.",
    "Refunds for cash orders go to your bank.",
    "Shipping is free above Rs 499.",
    "Shipping to metro cities takes 2 days.",
    "Shipping to small towns takes 4 days.",
]
chunks, distances, cutoff = semantic_chunk(sentences, tfidf_embed)
print("distances:", np.round(distances, 2), "cutoff:", round(float(cutoff), 2))
for chunk in chunks:
    print("-", chunk)

# Output:
# distances: [0.78 0.84 1.   0.87 0.55] cutoff: 0.89
# - Refunds take 5 business days. Refunds go back to the same UPI ID. Refunds for cash orders go to your bank.
# - Shipping is free above Rs 499. Shipping to metro cities takes 2 days. Shipping to small towns takes 4 days.
```

Only the gap at distance 1.00 crosses the cutoff of 0.89 so the text splits into one refund chunk and one shipping chunk. On a short text the 80th percentile is used. Libraries default to the 95th percentile because long documents have many gaps.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An insurance company indexes long policy PDFs where one page can move from claims to exclusions to premium rules without a heading in between. Recursive chunks often mix two of these topics. The team runs semantic chunking with a 95th percentile cutoff and a 400 token cap and compares recall at 5 on 200 real customer questions. It wins on these policy PDFs but not on their short FAQ pages so they use it only for the PDFs.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete implementation for real documents. It splits sentences with a regular expression and embeds them with the small all-MiniLM-L6-v2 model from Sentence Transformers. It reads a policy.txt file and prints the start of each chunk. The model downloads on first run so the exact chunks depend on your text.

```python
import re
import numpy as np
from sentence_transformers import SentenceTransformer

model = SentenceTransformer("all-MiniLM-L6-v2")

def split_sentences(text):
    return [s.strip() for s in re.split(r"(?<=[.!?])\s+", text) if s.strip()]

def semantic_chunk(text, percentile=95, max_sentences=12):
    sentences = split_sentences(text)
    if len(sentences) < 2:
        return sentences
    vectors = model.encode(sentences, normalize_embeddings=True)
    distances = 1 - np.sum(vectors[:-1] * vectors[1:], axis=1)
    cutoff = np.percentile(distances, percentile)
    chunks, current = [], [sentences[0]]
    for sentence, distance in zip(sentences[1:], distances):
        if distance > cutoff or len(current) >= max_sentences:
            chunks.append(" ".join(current))
            current = []
        current.append(sentence)
    chunks.append(" ".join(current))
    return chunks

with open("policy.txt", encoding="utf-8") as f:
    for n, chunk in enumerate(semantic_chunk(f.read()), start=1):
        print(n, chunk[:80])
```

### 7.2 Code explanation

- split_sentences cuts after a full stop or question mark or exclamation mark followed by space.
- normalize_embeddings=True makes every vector length 1 so the dot product of two vectors is their cosine similarity.
- distances has one value per gap between sentences. 1 minus similarity turns closeness into distance.
- np.percentile picks the cutoff from this document's own distances so the same code works on dense and loose text.
- max_sentences closes a chunk even without a topic change so a long single-topic section still fits the embedding model.

### 7.3 Best coding practices

- Tune the similarity threshold carefully since too strict a threshold creates overly small chunks and too loose a threshold misses genuine topic shifts.
- Cache sentence embeddings when possible since computing them is the most expensive part of this process.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Sentence Transformers for local sentence embeddings such as all-MiniLM-L6-v2 or BGE models.
- LangChain SemanticChunker which lives in the langchain-experimental package. Its breakpoint_threshold_type can be percentile (default 95) or standard_deviation or interquartile or gradient.
- LlamaIndex SemanticSplitterNodeParser with buffer_size and breakpoint_percentile_threshold (default 95).
- Chonkie which is a small chunking library with a SemanticChunker.

### 8.2 Frameworks

More advanced RAG frameworks increasingly offer semantic chunking as an option alongside simpler structural strategies.

### 8.3 Tools

Similarity visualization tools help inspect exactly where semantic chunking is placing its boundaries relative to the actual content.

### 8.4 When to use each

Use semantic chunking when topic cohesion within a chunk genuinely matters and the extra compute cost is acceptable for the application.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Produces chunks that are genuinely cohesive around one topic.
- Catches topic shifts that structural boundaries alone might miss entirely.

### 9.2 Drawbacks

- Requires embedding every sentence upfront adding meaningful compute cost.
- Choosing the right similarity threshold requires careful tuning and testing.

### 9.3 Trade-offs

Semantic chunking trades extra embedding compute for chunks that follow topics. A 2024 study from Vectara titled Is Semantic Chunking Worth the Computational Cost found that on many standard retrieval datasets fixed size chunking performed as well or better. Treat semantic chunking as an option to test and not as an automatic upgrade.

### 9.4 Common mistakes

- Setting a similarity threshold that is too strict producing an excessive number of tiny chunks.
- Applying semantic chunking to content where the extra compute cost is not actually justified by any real quality gain.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice reserves semantic chunking specifically for content where topic cohesion has a meaningful impact on retrieval quality.

### 10.2 Optimization techniques

Tune the similarity threshold against real retrieval quality metrics rather than an arbitrary default value.

### 10.3 Performance recommendations

Cache computed sentence embeddings whenever documents get re-chunked avoiding redundant embedding computation.

---

## 11. Real Company Usage

### 11.1 LangChain

LangChain ships SemanticChunker in langchain-experimental. The method was popularised by Greg Kamradt in his widely shared tutorial on levels of text splitting.

### 11.2 LlamaIndex

LlamaIndex ships SemanticSplitterNodeParser which picks breakpoints from embedding distances with a percentile threshold.

### 11.3 Vectara

Vectara published a 2024 study comparing semantic chunking with fixed size chunking across document retrieval and evidence retrieval tasks. It reported that the extra cost was often not repaid.

### 11.4 Chroma

Chroma's 2024 technical report on evaluating chunking strategies tested embedding based chunkers alongside recursive and fixed token splitters on the same questions.

### 11.5 Production architecture

A typical production system reserves semantic chunking for long unstructured content where evaluation shows a gain. It caches sentence embeddings and caps chunk size in tokens.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a semantic chunking pipeline and compare its output against recursive chunking on a mixed-topic document.

### 12.2 Step-by-step implementation

1. Create a short document covering two or three distinct topics.
2. Chunk it using recursive chunking from the previous lesson.
3. Chunk the same document using semantic chunking.
4. Compare which approach produces cleaner more topic-cohesive chunks.

### 12.3 Production-ready approach

A production-ready approach reserves semantic chunking for content where its extra compute cost is clearly justified using cheaper strategies elsewhere.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is setting the similarity threshold poorly either producing far too many tiny chunks or missing obvious topic shifts entirely.

### 13.2 Debugging techniques

If chunks seem to mix unrelated topics or split apart connected ideas review and adjust the similarity threshold.

### 13.3 Monitoring

Monitor average chunk count and size after semantic chunking watching for unexpected shifts that could signal threshold issues.

### 13.4 Logging

Log the similarity scores at each potential boundary supporting easier tuning and debugging of the threshold.

### 13.5 Security

Ensure chunk-level metadata stays correctly linked to its source document even as topic-based boundaries shift chunk sizes.

### 13.6 Cost optimization

Reserve the extra compute cost of semantic chunking for content types where it demonstrably improves retrieval quality.

---

## 14. Summary

### 14.1 Key takeaways

- Semantic chunking splits text based on shifts in meaning detected through sentence embeddings.
- It produces chunks that are more genuinely cohesive around one topic.
- It requires more compute than structural chunking approaches like recursive chunking.

### 14.2 Important points to remember

- The similarity threshold needs careful tuning to work well.
- Reserve semantic chunking for content where topic cohesion genuinely matters.
- The next lesson covers sliding window chunking overlapping chunks for continuity.

### 14.3 Quick revision

Semantic chunking splits text at points where its meaning genuinely shifts using sentence embeddings to detect topic changes and producing more cohesive chunks than structural approaches alone. The next lesson covers sliding window chunking a different technique that overlaps chunks specifically to preserve continuity across boundaries.

