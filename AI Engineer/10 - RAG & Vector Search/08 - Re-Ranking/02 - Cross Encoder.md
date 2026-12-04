# Cross Encoder

*AI Engineer › RAG & Vector Search › Re-Ranking* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/cross-encoder

The previous lesson covered why re-ranking exists refining retrieved results into a better final order. This lesson covers cross encoders one of the most accurate model architectures used for that re-ranking step.

![A query and document processed together through one model producing a very precise but slow score](../images/cross-encoder/1785845036895-221924575.png)

*This is exactly what a cross encoder does: it processes query and document together for high precision at the cost of speed.*

---

## 1. Introduction

### 1.1 What is it?

A cross encoder is a transformer model that reads a query and a document together as one input and outputs a single relevance score for that pair. It does not produce an embedding that you can store. It only answers one question: how well does this document answer this query?

Inside the model the input looks like [CLS] query [SEP] document [SEP]. Every query token can attend to every document token in every layer. A small classification head on top of the [CLS] position turns the final hidden state into one number.

### 1.2 Why does it exist?

Cross encoders exist because reading the query and the document together catches relevance signals that separate embeddings miss. Examples are negation such as not refundable or which product a condition applies to or whether a number in the document matches the number in the question. A model that sees both texts at once can check these details directly.

### 1.3 Why should you learn it?

Cross encoders are the most common re-ranking models in production RAG systems. Open models such as the ms-marco MiniLM cross encoders and BGE rerankers are cross encoders and so are hosted rerank APIs. Knowing how they work tells you how many candidates you can afford to re-rank and why long documents must be chunked first.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Reading a question and a candidate answer side by side carefully comparing them together gives a much more accurate judgment than judging each one separately in isolation. Cross encoders work the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Fast retrieval scores each document independently of the query missing subtle relevance cues that only appear when comparing them together directly. Cross encoders solve this by processing the query and document jointly.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> First stage retrieval is tuned for speed and recall. It gets the right document somewhere into the top 50 or 100. The LLM prompt only has room for a handful of chunks. A cross encoder is the tool that reliably pushes the best few to the very top so the right context reaches the model.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Cross encoder | A model that processes a query and a document together to produce a relevance score |
| Joint encoding | Feeding two texts into the model as one sequence so their tokens attend to each other |
| [CLS] and [SEP] | Special tokens. [CLS] marks the start and its final vector feeds the scoring head. [SEP] separates the query from the document |
| Relevance score | A single number for one query and document pair. Many rerankers return raw logits so negative values are normal and only the order matters |
| Candidate pool | The top k documents from first stage retrieval that the cross encoder re-scores |
| Max sequence length | The longest pair the model can read. ms-marco MiniLM models read 512 tokens and anything longer is cut off |

### 3.2 Fundamental principles

A query and a document both go into a cross encoder model that processes them together and produces a single relevance score. Because the score depends on both texts nothing can be computed before the query arrives. Scoring 50 candidates means 50 forward passes of the model at query time.

![A query and a document going into a cross encoder model that processes them together producing a single relevance score](../images/cross-encoder/1785792153219-230616354.png)

*This joint processing is exactly what distinguishes a cross encoder from simply comparing two separately computed embeddings.*

### 3.3 Important components

- The query and document joined into one input with separator tokens.
- A transformer encoder such as BERT or MiniLM whose attention layers mix query and document tokens.
- A scoring head on the [CLS] vector that outputs one relevance number.
- Training data of labelled query and passage pairs. The popular ms-marco cross encoders were trained on the MS MARCO passage ranking dataset from Bing queries.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take a query and a candidate document from the re-ranking pool.
> - Combine them into a single input often with a separator token between them.
> - Pass this combined input through the cross encoder model.
> - Use the resulting relevance score to rank this candidate against the others in the pool.

### 4.2 Internal processing

A cross encoder scores each candidate with full attention between query and document. A bi-encoder covered in the next lesson encodes the query and document separately and compares vectors. Bi-encoders are mostly used for first stage retrieval while cross encoders are used to re-rank. The cost of a cross encoder grows with the number of candidates times the length of each pair.

![Re-ranking approaches including cross encoder processing query and document jointly and bi-encoder encoding query and document separately](../images/cross-encoder/1785792154632-956221312.png)

*This side-by-side comparison previews exactly the distinction covered in more depth in the next lesson on bi-encoders.*

### 4.3 Data flow

A cross encoder is highly accurate but slower per comparison. Fast ANN search is very fast but less fine-grained in its comparisons. A rough rule is that a small model such as MiniLM-L6 on a GPU can re-rank 50 to 100 short passages within the budget of an interactive request while a full collection of millions is far out of reach.

![A cross encoder being highly accurate but slower per comparison and fast ANN search being very fast but less fine-grained](../images/cross-encoder/1785792156055-551373751.png)

*This trade-off is exactly why cross encoders are used for re-ranking a small candidate pool rather than for searching an entire dataset directly.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A candidate pool gets scored one at a time with Candidate 1 Candidate 2 and Candidate 3 all individually processed through the cross encoder.

![A candidate pool scoring Candidate 1 Candidate 2 and Candidate 3 individually](../images/cross-encoder/1785792157494-566303839.png)

*This per-candidate scoring is exactly why cross encoders only get applied to a manageable pool from retrieval rather than the full dataset directly.*

### 5.2 Component interaction

- Cross encoders are applied to the candidate pool produced by fast retrieval covered in the previous module.
- They are the re-ranking model discussed generally in the previous lesson on why re-ranking exists.
- Bi-encoders covered in the next lesson are the faster architecture used for the first stage retrieval that feeds the cross encoder.

### 5.3 Scalability considerations

Cross encoders scale poorly to large datasets. Scoring every document for every query would need one model pass per document per query. That is why they are reserved for re-ranking a small pool. To scale throughput batch the pairs on a GPU and keep the pool size fixed.

### 5.4 Where it fits in production

Cross encoders fit specifically into the re-ranking stage of a production RAG pipeline applied only to a small candidate pool from initial retrieval.

---

## 6. Examples

### 6.1 Beginner example

The beginner example shows what a cross encoder actually reads. The tokenizer joins the query and the document into one sequence. token_type_ids mark which tokens belong to the query (0) and which belong to the document (1). This needs only the small BERT tokenizer files and no model weights.

```python
from transformers import AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("google-bert/bert-base-uncased")

query = "refund for damaged items"
document = "Broken products are replaced free within 7 days"

pair = tokenizer(query, document)
print(tokenizer.convert_ids_to_tokens(pair["input_ids"]))
print(pair["token_type_ids"])
print("Tokens the model reads in one pass:", len(pair["input_ids"]))
```

Output:

```text
['[CLS]', 'ref', '##und', 'for', 'damaged', 'items', '[SEP]', 'broken', 'products', 'are', 'replaced', 'free', 'within', '7', 'days', '[SEP]']
[0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1]
Tokens the model reads in one pass: 16
```

Because damaged and broken sit in the same sequence the attention layers can link them directly. A bi-encoder only gets to compare two finished vectors.

### 6.2 Intermediate example

The intermediate example measures whether re-ranking helped. It uses Mean Reciprocal Rank (MRR). For each query take 1 divided by the position of the correct document and then average across queries. An MRR of 1.0 means the right document is always first. The cross encoder scores are example values so you can run this without a model. In your own project replace them with model.predict output.

```python
retrieval_order = {
    "refund for broken mixer": ["d7", "d2", "d9", "d4"],
    "change delivery address": ["d1", "d5", "d3", "d8"],
    "cancel my order": ["d6", "d3", "d1", "d5"],
}
cross_encoder_scores = {
    "refund for broken mixer": {"d7": 1.2, "d2": -3.4, "d9": 6.8, "d4": -7.1},
    "change delivery address": {"d1": 4.9, "d5": 2.2, "d3": -1.0, "d8": -6.5},
    "cancel my order": {"d6": -2.3, "d3": 0.4, "d1": 7.5, "d5": -4.4},
}
relevant = {"refund for broken mixer": "d9", "change delivery address": "d1", "cancel my order": "d1"}

def mrr(rankings):
    total = 0.0
    for query, ranked in rankings.items():
        total += 1 / (ranked.index(relevant[query]) + 1)
    return total / len(rankings)

reranked = {q: sorted(docs, key=lambda d: cross_encoder_scores[q][d], reverse=True) for q, docs in retrieval_order.items()}
print("MRR before re-ranking:", round(mrr(retrieval_order), 3))
print("MRR after re-ranking :", round(mrr(reranked), 3))
for q in reranked:
    print(f"{q:25} {retrieval_order[q]} -> {reranked[q]}")
```

Output:

```text
MRR before re-ranking: 0.556
MRR after re-ranking : 1.0
refund for broken mixer   ['d7', 'd2', 'd9', 'd4'] -> ['d9', 'd7', 'd2', 'd4']
change delivery address   ['d1', 'd5', 'd3', 'd8'] -> ['d1', 'd5', 'd3', 'd8']
cancel my order           ['d6', 'd3', 'd1', 'd5'] -> ['d1', 'd3', 'd6', 'd5']
```

Note that the cross encoder cannot fix a query whose correct document never reached the candidate pool. Re-ranking only reorders what retrieval already found.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A common setup retrieves the top 50 to 100 chunks with hybrid or dense search. A cross encoder re-scores them and the top 3 to 5 go into the LLM prompt. Hosted options such as Cohere Rerank and open models such as BAAI bge-reranker-v2-m3 are both used this way.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example using the Sentence Transformers CrossEncoder class. The first run downloads the cross-encoder/ms-marco-MiniLM-L-6-v2 model which is about 90 MB. It shows both predict for raw pair scores and rank which sorts the candidates for you.

```python
from sentence_transformers import CrossEncoder

model = CrossEncoder("cross-encoder/ms-marco-MiniLM-L-6-v2")

query = "refund policy for damaged items"
candidates = [
    "Damaged items can be refunded within 30 days",
    "Our store hours are 9 AM to 5 PM",
    "Refunds require the original packaging",
]

scores = model.predict([(query, doc) for doc in candidates])
for doc, score in sorted(zip(candidates, scores), key=lambda x: x[1], reverse=True):
    print(f"{score:7.2f}  {doc}")

for hit in model.rank(query, candidates, top_k=2, return_documents=True):
    print(hit["corpus_id"], round(float(hit["score"]), 2), hit["text"])
```

The damaged items document should come first and the store hours document last. This model returns raw logits so the store hours score is usually strongly negative. Exact numbers can vary slightly across library versions.

### 7.2 Code explanation

- predict takes a list of (query, document) pairs and runs one forward pass per pair in batches. It returns one score per pair.
- Sorting by score gives the re-ranked order. Only the order matters because the scores are not probabilities.
- rank does the pairing and sorting in one call. corpus_id is the index of the document in the candidates list and return_documents=True adds the text.
- There is no precomputation. Every call scores every candidate again for the new query.

### 7.3 Best coding practices

- Only apply cross encoder re-ranking to a manageable candidate pool and never to the full dataset.
- Choose a model sized for your latency budget. MiniLM-L6 is fast while larger rerankers such as bge-reranker-v2-m3 are more accurate and slower.
- Chunk documents to fit the model's maximum length because extra tokens are silently truncated.
- Run the model on a GPU with batching for production traffic.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Sentence Transformers providing the CrossEncoder class and many pretrained cross encoders such as the ms-marco MiniLM models.
- BAAI bge-reranker models and Jina rerankers which are open cross encoders on Hugging Face including multilingual ones that handle Hindi and other Indian languages.
- Cohere Rerank and Voyage AI rerankers offering re-ranking as a hosted API.

### 8.2 Frameworks

LangChain and LlamaIndex both let you plug a cross encoder in after the retriever. LangChain has a CrossEncoderReranker document compressor and LlamaIndex has a SentenceTransformerRerank node postprocessor.

### 8.3 Tools

MS MARCO and BEIR are the usual benchmarks for comparing rerankers. MS MARCO is a large passage ranking dataset of real Bing queries and BEIR tests how well a model generalises to other domains.

### 8.4 When to use each

Use cross encoders when re-ranking accuracy matters most and the candidate pool is small enough to keep latency acceptable.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides highly accurate relevance scores by processing query and document jointly.
- Widely proven and well supported across many pretrained models and libraries.

### 9.2 Drawbacks

- Slower than bi-encoders since it cannot precompute document representations ahead of time.
- Not practical for searching very large datasets directly only for re-ranking a smaller pool.

### 9.3 Trade-offs

Cross encoders trade speed for accuracy making them well suited to re-ranking a small pool rather than searching an entire large dataset.

### 9.4 Common mistakes

- Trying to use a cross encoder for full dataset search instead of reserving it for re-ranking.
- Choosing a candidate pool too large so re-ranking becomes too slow.
- Treating raw scores as probabilities and using a fixed threshold like 0.5 without checking the score range of the model.
- Passing long documents without chunking so the relevant part is cut off at the maximum length.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice applies cross encoders specifically to the re-ranking stage never to full-dataset search.

### 10.2 Optimization techniques

Choose a smaller faster cross encoder model when latency is tight accepting a modest accuracy trade-off.

### 10.3 Performance recommendations

Batch candidate scoring together on a GPU. Scoring 50 pairs in one batch is much faster than 50 separate calls. Cache scores for popular repeated queries.

---

## 11. Real Company Usage

### 11.1 Microsoft Bing and MS MARCO

Microsoft released the MS MARCO dataset built from real Bing search queries. The popular open ms-marco cross encoder models in Sentence Transformers were trained on it.

### 11.2 Research labs

Nogueira and Cho showed in 2019 that a BERT model reading the query and passage together set a new state of the art on MS MARCO passage re-ranking. The monoT5 rerankers from the University of Waterloo later applied the same joint reading idea with T5.

### 11.3 Cohere

Cohere sells Rerank as a hosted API. You send a query and a list of documents and get back relevance scores which is the cross encoder pattern offered as a service.

### 11.4 BAAI

The Beijing Academy of Artificial Intelligence publishes the open bge-reranker models on Hugging Face. bge-reranker-v2-m3 is multilingual and widely used in open source RAG stacks.

### 11.5 Jina AI

Jina AI publishes open reranker models and a hosted reranker API for multilingual search.

### 11.6 Amazon

Amazon Bedrock offers rerank models through its Rerank API so that Knowledge Bases can re-score retrieved chunks before generation.

### 11.7 Production architecture

A typical production RAG system applies a cross encoder to re-rank the top candidates from fast retrieval producing the final most accurate ranking.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a cross encoder re-ranking system and measure how much it improves ranking quality over retrieval scores alone.

### 12.2 Step-by-step implementation

1. Retrieve the top 20 candidates for a set of test queries using semantic search.
2. Re-rank these candidates using a pretrained cross encoder model.
3. Compare the original retrieval order against the cross encoder re-ranked order.
4. Measure how often the cross encoder promotes a more relevant result to the top.

### 12.3 Production-ready approach

A production-ready approach chooses a cross encoder model size balancing accuracy and latency tuned against the application's specific requirements.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is passing the query and document in the wrong order. Many rerankers were trained with the query first so always build pairs as (query, document).

### 13.2 Debugging techniques

If re-ranking feels slow check the candidate pool size and the document length. If quality did not improve check whether the correct document was in the candidate pool at all and compare MRR or recall@5 before and after re-ranking on a labelled set.

### 13.3 Monitoring

Monitor cross encoder scoring latency closely since it directly affects overall end-to-end response time.

### 13.4 Logging

Log cross encoder scores alongside the original retrieval scores making it easier to understand re-ranking behavior.

### 13.5 Security

Ensure cross encoder re-ranking only operates on candidates that have already passed access control filtering.

### 13.6 Cost optimization

Keep the candidate pool as small as reasonably possible directly reducing cross encoder compute cost.

---

## 14. Summary

### 14.1 Key takeaways

- A cross encoder processes a query and document together producing a highly accurate relevance score.
- It is slower than alternatives but well suited to re-ranking a small candidate pool.
- It is one of the most widely used and effective re-ranking model architectures.

### 14.2 Important points to remember

- Reserve cross encoders for re-ranking not full-dataset search.
- Balance model size against latency requirements for the specific application.
- The next lesson covers bi-encoders encoding query and document separately for fast comparison.

### 14.3 Quick revision

A cross encoder processes a query and document together as joint input producing a highly accurate relevance score well suited to re-ranking a small candidate pool. The next lesson covers bi-encoders exploring an alternative architecture that encodes query and document separately for much faster comparison.

