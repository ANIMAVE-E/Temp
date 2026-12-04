# ColBERT

*AI Engineer › RAG & Vector Search › Re-Ranking* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/colbert

The previous lesson covered bi-encoders which encode the query and the document separately into one vector each. This lesson covers ColBERT. It was introduced by Omar Khattab and Matei Zaharia at Stanford in 2020 and sits between the speed of bi-encoders and the accuracy of cross encoders.

![Token level embeddings matched in a fine grained way balancing speed and accuracy as in ColBERT](../images/colbert/1785845040020-521946907.png)

*This is exactly what ColBERT does: it matches at the token level for a strong balance between speed and accuracy.*

---

## 1. Introduction

### 1.1 What is it?

ColBERT stands for Contextualized Late Interaction over BERT. It runs a BERT style encoder over the query and over each document and keeps one small vector for every token instead of pooling them into a single vector. Each token vector is contextual so the vector for bank in river bank is different from the vector for bank in bank account. The query and the document are encoded separately and are only compared at the very end. That final comparison is called late interaction.

### 1.2 Why does it exist?

ColBERT exists because squeezing a whole document into one vector as bi-encoders do loses fine grained detail. A cross encoder keeps that detail but has to run the full model on every query and document pair at search time. ColBERT keeps token level detail while still letting every document be encoded once ahead of time.

### 1.3 Why should you learn it?

ColBERT and its successors such as ColBERTv2 are used in open source RAG tools and search engines like Vespa. Knowing exactly how it scores documents helps you decide when a multi-vector model is worth its extra storage and when a plain bi-encoder plus a cross encoder is enough.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Comparing two essays word by word checking which specific words and phrases align well captures more nuance than reducing each essay to a single overall impression. ColBERT works similarly comparing at the token level rather than a single combined vector.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants re-ranking accuracy closer to a cross encoder but a cross encoder is too slow for their latency budget. ColBERT solves this by offering meaningfully better accuracy than a bi-encoder while staying much faster than a cross encoder.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without an approach like ColBERT teams would be stuck choosing between the speed of bi-encoders or the accuracy of cross encoders without a well-balanced middle option.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| ColBERT | Contextualized Late Interaction over BERT. A model that encodes text at the token level and compares query and document using late interaction |
| Token-level embedding | A separate contextual vector for each token rather than one vector per document |
| Late interaction | Query and document are encoded independently and their token vectors are compared only after encoding |
| MaxSim | For each query token take the highest similarity with any document token. The final score is the sum of these maxima |
| Query augmentation | ColBERT pads every query to a fixed length (32 tokens by default) with [MASK] tokens which act as extra soft query terms |
| Residual compression | The ColBERTv2 trick that stores each token vector as a nearest centroid id plus a 1 or 2 bit per dimension residual |
| PLAID | The search engine used with ColBERTv2 that uses centroids to prune candidates before full MaxSim scoring |

### 3.2 Fundamental principles

A document like refund policy for damaged items gets every token encoded separately producing a vector per token instead of one combined vector.

![A document refund policy for damaged items having every token encoded separately producing a vector per token instead of one combined vector](../images/colbert/1785792319581-229059490.png)

*This token-level encoding is exactly what preserves the fine-grained detail that a single combined vector used by bi-encoders would otherwise lose.*

### 3.3 Important components

- A BERT style encoder that produces a contextual vector for every token of the query and the document.
- A small linear layer that projects each 768 dimensional BERT output down to 128 dimensions and normalises it so dot product equals cosine similarity.
- A late interaction step that compares query token vectors with document token vectors after both are encoded.
- The MaxSim scoring function that keeps the best match per query token and sums them into one relevance score.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pad the query to a fixed length with [MASK] tokens and encode every token into its own 128 dimensional vector.
> - Encode every token of every document the same way ahead of time and store the vectors in an index.
> - For each query token find the document token with the highest similarity. This is the MaxSim step.
> - Add up these best match scores across all query tokens to get the final relevance score and sort documents by it.

### 4.2 Internal processing

Written as a formula the score is the sum over query tokens i of the maximum over document tokens j of q_i · d_j. A 32 token query against a 180 token passage needs 32 × 180 = 5,760 small dot products. That is tiny compared with running a full transformer over the pair which is what a cross encoder does.

![Query token vectors being compared against every document token vector and best matches per query token being summed](../images/colbert/1785792321091-760450331.png)

*This late interaction step is exactly what gives ColBERT its accuracy advantage over bi-encoders while still being much faster than a full cross encoder.*

### 4.3 Data flow

Bi-encoders are the fastest but least precise. ColBERT offers balanced speed and precision. Cross encoders are the slowest but most precise.

![Bi-encoder being fastest and least precise ColBERT being balanced speed and precision and cross encoder being slowest and most precise](../images/colbert/1785792322555-852192895.png)

*This spectrum places ColBERT exactly where it is meant to be a genuine middle ground between the two architectures covered in the previous two lessons.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Storing one vector per document uses less storage but keeps less detail. Storing one vector per token keeps more detail but uses much more storage. Take 1 million passages of about 100 tokens each. A bi-encoder with 768 dimensional float32 vectors needs about 3 GB. Original ColBERT stores 100 million token vectors of 128 dimensions in 16 bit floats which is about 25.6 GB. ColBERTv2 compresses each token vector to roughly 20 to 36 bytes which brings that down to about 2 to 4 GB.

![Storing one vector per document using less storage and less precision and storing one vector per token using more storage and more precision](../images/colbert/1785792324102-414838129.png)

*This storage trade-off is the practical cost of ColBERT's improved accuracy requiring more storage than a standard bi-encoder.*

### 5.2 Component interaction

- ColBERT borrows the precompute ahead of time idea from bi-encoders covered in the previous lesson but applies it per token instead of per document.
- It gets accuracy closer to cross encoders covered two lessons ago without running the full model on every query and document pair.
- Late interaction models covered in the next lesson describe the broader family of architectures ColBERT belongs to.

### 5.3 Scalability considerations

Plan storage by token count not document count. Use ColBERTv2 style residual compression and a PLAID index for large collections because PLAID first matches query tokens to centroids and only runs full MaxSim on a small set of promising passages. For a collection of a few thousand documents a simple in memory MaxSim over all candidates is usually fast enough.

### 5.4 Where it fits in production

There are two common ways to use ColBERT in production. The first is full retrieval from a PLAID or vector database index. The second fits this module directly: take the top 50 to 100 candidates from BM25 or a bi-encoder and re-rank them by computing MaxSim on the fly. The second option needs no extra index at all.

---

## 6. Examples

### 6.1 Beginner example

Below is a tiny MaxSim scorer in NumPy. Each word gets a hand made 4 dimensional vector with the dimensions standing for money damage time and store. Real ColBERT uses 128 dimensional contextual vectors from a trained model but the scoring maths is exactly the same.

```python
import numpy as np

TOKEN_VECTORS = {
    "refund": [0.9, 0.1, 0.1, 0.0],
    "refunds": [0.9, 0.1, 0.2, 0.0],
    "damaged": [0.1, 0.9, 0.0, 0.1],
    "broken": [0.1, 0.9, 0.1, 0.0],
    "items": [0.2, 0.3, 0.0, 0.6],
    "products": [0.2, 0.3, 0.0, 0.6],
    "within": [0.0, 0.0, 0.9, 0.1],
    "days": [0.1, 0.0, 0.9, 0.1],
    "replaced": [0.6, 0.5, 0.1, 0.1],
    "free": [0.3, 0.0, 0.1, 0.5],
    "store": [0.0, 0.0, 0.2, 0.9],
    "hours": [0.0, 0.0, 0.8, 0.5],
    "open": [0.0, 0.0, 0.4, 0.8],
}

def encode(text):
    vectors = np.array([TOKEN_VECTORS[t] for t in text.lower().split()], dtype=float)
    return vectors / np.linalg.norm(vectors, axis=1, keepdims=True)

def maxsim_score(query, doc):
    q, d = encode(query), encode(doc)
    sim = q @ d.T
    return sim.max(axis=1).sum()

def single_vector_score(query, doc):
    q, d = encode(query).mean(axis=0), encode(doc).mean(axis=0)
    return float(q @ d / (np.linalg.norm(q) * np.linalg.norm(d)))

query = "refund damaged items"
docs = [
    "broken products replaced free",
    "refunds within days",
    "store hours open",
]

print("Vectors stored for each doc:", [len(encode(d)) for d in docs])
for doc in docs:
    print(f"{doc:32s} single={single_vector_score(query, doc):.3f} maxsim={maxsim_score(query, doc):.3f}")

q, d = encode(query), encode(docs[0])
print("Best match for each query token in doc 1:")
for token, row in zip(query.split(), q @ d.T):
    best = docs[0].split()[row.argmax()]
    print(f"  {token:8s} -> {best:9s} {row.max():.3f}")
```

Output:

```text
Vectors stored for each doc: [4, 3, 3]
broken products replaced free    single=0.982 maxsim=2.818
refunds within days              single=0.377 maxsim=1.531
store hours open                 single=0.385 maxsim=1.037
Best match for each query token in doc 1:
  refund   -> replaced  0.830
  damaged  -> broken    0.988
  items    -> products  1.000
```

Notice that each document keeps one vector per token. The MaxSim breakdown also shows why the top document wins: refund matched replaced and damaged matched broken even though the exact words differ.

### 6.2 Intermediate example

A common re-ranking pipeline for an Indian e-commerce help bot looks like this. BM25 or a bi-encoder fetches the top 100 help articles for a query like refund for broken mixer. ColBERT re-ranks those 100 with MaxSim. The top 5 go into the LLM prompt. Measure recall@5 and latency for the bi-encoder alone then for bi-encoder plus ColBERT and then for bi-encoder plus a cross encoder on the same test queries.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Vespa documents a ColBERT embedder that stores compressed token vectors and runs MaxSim as part of its ranking. Teams use this when a single vector search misses exact details such as model numbers or policy terms but a cross encoder over every candidate is too slow for their latency budget.

---

## 7. Code Implementation

### 7.1 Complete implementation

The example below uses RAGatouille a Python library that wraps the official ColBERT code. It re-ranks a list of candidate passages without building an index. The first run downloads the colbertv2.0 checkpoint which is a few hundred MB.

```python
from ragatouille import RAGPretrainedModel

model = RAGPretrainedModel.from_pretrained("colbert-ir/colbertv2.0")

query = "refund policy for damaged items"
candidates = [
    "Refunds are processed within 30 days of the return",
    "Store hours are 9 AM to 5 PM on weekdays",
    "Damaged items are refunded only with the original packaging",
    "Delivery to Pune and Nagpur takes 3 to 5 days",
]

results = model.rerank(query=query, documents=candidates, k=2)
for r in results:
    print(r["rank"], round(r["score"], 2), r["content"])
```

For full retrieval instead of re-ranking RAGatouille also offers model.index(collection=documents, index_name="refund_index") to build a PLAID index and model.search(query=..., k=...) to query it. Indexing pays off once you have thousands of documents.

### 7.2 Code explanation

- from_pretrained loads the colbertv2.0 checkpoint published by the ColBERT authors.
- rerank encodes the query and every candidate into token vectors and scores each candidate with MaxSim.
- k=2 keeps only the two best candidates. Each result is a dictionary with the passage text its score and its rank.
- The two refund related passages should come out on top while the store hours and delivery passages drop out.

### 7.3 Best coding practices

- Use ColBERT as a re-ranker over 50 to 100 first stage candidates before you commit to a full multi-vector index.
- Plan storage by total tokens and use compressed indexes for large collections.
- Split long documents into passages because ColBERT truncates text beyond its maximum document length.
- Benchmark ColBERT against both a bi-encoder and a cross encoder on your own queries to confirm it gives the right balance.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- colbert-ai the official Stanford implementation used for training and PLAID indexing.
- RAGatouille a simple wrapper around the official code for indexing searching and re-ranking.
- PyLate from LightOn a newer library built on Sentence Transformers for training and using ColBERT style models.

### 8.2 Frameworks

LangChain and LlamaIndex both list RAGatouille integrations. Stanford's DSPy framework also ships a ColBERTv2 retrieval client and its early tutorials used a hosted ColBERTv2 index of Wikipedia abstracts.

### 8.3 Tools

Vespa supports ColBERT natively and Qdrant supports multi-vector points with a MaxSim comparator. Use standard IR metrics such as recall@k and nDCG@10 on your own labelled queries to compare ColBERT with bi-encoders and cross encoders.

### 8.4 When to use each

Use ColBERT when a bi-encoder alone is not accurate enough but a full cross encoder is too slow for the application's latency needs.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Offers accuracy closer to cross encoders while remaining significantly faster.
- Preserves fine-grained token-level detail lost in standard bi-encoders.

### 9.2 Drawbacks

- Requires significantly more storage than a standard bi-encoder storing multiple vectors per document.
- More complex to implement and operate than either simpler alternative.

### 9.3 Trade-offs

ColBERT trades additional storage and complexity for a favorable balance between the speed of bi-encoders and the accuracy of cross encoders.

### 9.4 Common mistakes

- Not planning for ColBERT's significantly higher storage requirements compared to a standard bi-encoder.
- Choosing ColBERT without first confirming a plain bi-encoder or cross encoder would not already suffice.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice benchmarks ColBERT against simpler alternatives before adopting its added storage and operational complexity.

### 10.2 Optimization techniques

Use ColBERTv2 residual compression with 1 or 2 bits per dimension. Split long documents into passages and remove boilerplate such as headers and footers before indexing because every extra token adds a stored vector.

### 10.3 Performance recommendations

Measure both accuracy and latency carefully confirming ColBERT genuinely provides the right balance for the specific application's needs.

---

## 11. Real Company Usage

### 11.1 Stanford

ColBERT was created at Stanford by Omar Khattab and Matei Zaharia and presented at SIGIR 2020. ColBERTv2 (2022) added residual compression and better training and PLAID made ColBERTv2 search much faster.

### 11.2 Google

Google researchers published XTR in 2023 which rethinks token retrieval for multi-vector models to make the late interaction scoring stage cheaper.

### 11.3 Vespa

Vespa the open source search engine has a built in ColBERT embedder and documents how to run MaxSim ranking with compressed token vectors.

### 11.4 Jina AI

Jina AI released jina-colbert-v2 a multilingual ColBERT style model which is useful when your documents mix languages.

### 11.5 LightOn

LightOn maintains PyLate an open source library for training and serving ColBERT style models and publishes models trained with it on Hugging Face.

### 11.6 DSPy

DSPy a framework also started by Omar Khattab used a ColBERTv2 retriever in its early tutorials which helped many developers try late interaction retrieval for the first time.

### 11.7 Production architecture

A typical advanced production system uses ColBERT when it needs stronger accuracy than a bi-encoder alone without the full latency cost of a cross encoder.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a ColBERT-based retrieval system and compare its accuracy and speed against both a bi-encoder and a cross encoder.

### 12.2 Step-by-step implementation

1. Index a small set of documents with a bi-encoder and with ColBERT and load a cross encoder for comparison.
2. Run the same set of queries against all three approaches.
3. Measure recall@5 and precision for each approach on the same labelled test set.
4. Compare query latency and index size across all three and note where ColBERT lands relative to the other two.

### 12.3 Production-ready approach

A production-ready approach carefully weighs ColBERT's storage cost against its accuracy benefit before committing to it over simpler alternatives.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is underestimating ColBERT's storage requirements which leads to unexpected infrastructure costs at scale. Another is feeding very long documents without splitting them so everything after the maximum document length is silently ignored.

### 13.2 Debugging techniques

If storage costs look unexpectedly high verify whether token-level vector compression is being applied where supported.

### 13.3 Monitoring

Monitor both storage usage and query latency together since ColBERT sits at a specific point on that trade-off curve.

### 13.4 Logging

Log token-level match details for debugging cases where ColBERT's ranking seems unexpected.

### 13.5 Security

Ensure ColBERT search results still respect the same access control and filtering rules as any other search method.

### 13.6 Cost optimization

Weigh ColBERT's added storage cost against the accuracy improvement it provides confirming the trade-off is worthwhile for the specific application.

---

## 14. Summary

### 14.1 Key takeaways

- ColBERT encodes text at the token level and uses late interaction for comparison.
- It offers accuracy closer to cross encoders while remaining much faster.
- It requires more storage than a standard bi-encoder a trade-off worth weighing carefully.

### 14.2 Important points to remember

- Plan for ColBERT's higher storage requirements compared to standard bi-encoders.
- Benchmark against simpler alternatives before adopting its added complexity.
- The next lesson covers late interaction models the broader family of models ColBERT belongs to.

### 14.3 Quick revision

ColBERT encodes text at the token level and compares using late interaction offering a balanced middle ground between the speed of bi-encoders and the accuracy of cross encoders. The next lesson covers late interaction models more broadly the wider family of architectures that ColBERT belongs to.

