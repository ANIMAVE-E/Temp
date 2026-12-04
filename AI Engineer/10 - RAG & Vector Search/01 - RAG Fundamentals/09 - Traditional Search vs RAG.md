# Traditional Search vs RAG

*AI Engineer › RAG & Vector Search › RAG Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/traditional-search-vs-rag

The previous lesson covered types of RAG which are different variations of the workflow. This final lesson of the RAG Fundamentals module compares traditional search with RAG. It shows exactly what makes retrieval augmented generation different and what it borrows from search.

![Traditional search returning a list of links compared with RAG returning a synthesized direct answer](../images/traditional-search-vs-rag/1785844563508-698721645.png)

*This comparison is exactly what sets RAG apart from traditional search: a direct synthesized answer instead of a list of links to sift through.*

---

## 1. Introduction

### 1.1 What is it?

Traditional search takes a query and returns a ranked list of documents or links for a person to read. RAG also retrieves documents but then passes them to a language model which reads them and writes one direct answer. The biggest difference is not how documents are found. It is what happens after they are found. Search stops at the ranked list. RAG adds answer synthesis.

### 1.2 Why does it exist?

This comparison matters because RAG is built on decades of search technology. The retrieval step in RAG is a search engine. Knowing what search already does well (fast ranking and exact matches and filters) and what it leaves to the user (reading and combining) explains why RAG feels so different to use.

### 1.3 Why should you learn it?

This comparison closes the RAG Fundamentals module. It also prepares you for the Retrieval module later in this track. There you will meet keyword search and semantic search and hybrid search as separate retrieval methods inside RAG.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Searching a library catalogue by title gets you a shelf number. You still have to find the book and read the right chapter. Asking a knowledgeable librarian your actual question gets you a real answer and the page it came from. Traditional search is like the catalogue. RAG is like the librarian who uses the catalogue and then reads and explains.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An HR team's intranet search returns twenty possibly relevant policy PDFs for "how many leaves can I carry forward". Employees give up and raise a ticket instead. RAG fixes this. It retrieves the relevant passages and reads them and gives a direct answer with a link to the exact policy section.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without this comparison it is easy to think RAG replaces search. In reality RAG contains a search step. If that search step misses the right document then the language model cannot fix it. Knowing both helps you see where answer quality really comes from.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Inverted index | The core data structure of keyword search that maps each word to the documents containing it |
| Keyword search | Ranking documents by shared words with the query; BM25 is the standard scoring formula |
| Semantic search | Matching by meaning using embeddings so different words with the same idea still match; covered in the Retrieval module |
| Hybrid search | Combining keyword and semantic scores into one ranking |
| Answer synthesis | A language model combining retrieved passages into one direct answer |

### 3.2 Fundamental principles

Keyword search ranks documents by the words they share with the query. A query about "refund timeline" can miss a document that says "money back schedule" because the two share no words. Engines reduce this with stemming and synonym lists but cannot cover every phrasing.

![A query about refund timeline being matched by exact keywords and missing a document that says money back schedule instead](../images/traditional-search-vs-rag/1785785231333-219224297.png)

*This exact keyword limitation is one of the clearest most common weaknesses traditional search has that RAG addresses.*

### 3.3 Important components

- Keyword search such as BM25 over an inverted index which is the classic technology behind most search engines.
- Semantic search with embeddings which powers the retrieval step in most modern RAG systems.
- A language model which lets RAG synthesise a direct answer instead of only returning links.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A traditional search system matches the query's words against an inverted index of documents.
> - It returns a ranked list of documents and the user reads them.
> - A RAG system usually embeds the query and searches by meaning (often combined with keywords).
> - It passes the top passages to a language model which generates one final answer and can cite its sources.

### 4.2 Internal processing

When the same "refund timeline" query is embedded and matched by meaning it can find the document that says "money back schedule". Both phrases land close together in embedding space.

![A query about refund timeline being embedded and matched by meaning successfully finding a document that says money back schedule](../images/traditional-search-vs-rag/1785785232786-359580000.png)

*This is exactly the kind of match traditional keyword search would miss but RAG through semantic search reliably finds.*

### 4.3 Data flow

In traditional search a query flows in and a ranked list flows out and the user does the reading. In RAG a query flows in and passages are retrieved and one synthesised answer flows out.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Traditional search returns a list of links and the user reads and combines the answer. RAG retrieves relevant text and has the model write the final answer instead.

![Traditional search returning a list of links for the user to read and synthesize versus RAG retrieving text directly and having the model synthesize the answer](../images/traditional-search-vs-rag/1785785234268-828673206.png)

*This shift from returning links to returning a synthesized answer is exactly what makes RAG feel so much more useful for many everyday questions.*

### 5.2 Component interaction

- RAG builds directly on the retrieval ideas that traditional search pioneered and adds a language model on top.
- Semantic search and hybrid search are covered in the Retrieval module later in this track.
- Document ingestion in the next module is where RAG prepares the documents this retrieval depends on.

### 5.3 Scalability considerations

Keyword search over an inverted index is cheap and fast even across billions of documents. RAG adds embedding computation and vector search and a language model call for every query. That costs far more compute per question but returns a ready answer.

### 5.4 Where it fits in production

Many production systems combine both. Hybrid search (covered later in this track) uses keywords for exact terms like product codes and meaning based matching for natural questions. A language model then writes the answer.

---

## 6. Examples

### 6.1 Beginner example

Search for "refund timeline" over three short documents using exact keyword matching and then using meaning based matching. Note which document each method ranks first.

### 6.2 Intermediate example

Build a small RAG system and compare its synthesised answer with the plain list of matching documents for the same question. Count how many documents a user would have to read without RAG.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Modern search engines now blend both. Google Search shows AI Overviews above its ranked links and Microsoft Bing shows Copilot answers with citations. Users get a quick direct answer and can still explore the sources.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable example. It uses BM25 from the rank_bm25 library as a traditional keyword search engine and then builds a RAG prompt from its results.

```python
import re

from rank_bm25 import BM25Okapi

documents = [
    "Our money back schedule takes 5 business days.",
    "Refund requests need the original invoice.",
    "Delivery is free on orders above 499 rupees.",
]


def tokenize(text):
    return re.findall(r"[a-z0-9]+", text.lower())


bm25 = BM25Okapi([tokenize(doc) for doc in documents])


def traditional_search(query):
    scores = bm25.get_scores(tokenize(query))
    ranked = sorted(zip(scores, documents), reverse=True)
    return [(round(float(score), 3), doc) for score, doc in ranked]


def rag_prompt(query, k=2):
    top_docs = [doc for score, doc in traditional_search(query)[:k] if score > 0]
    context = "\n".join(f"- {doc}" for doc in top_docs)
    return f"Use only this context to answer.\n{context}\nQuestion: {query}\nAnswer:"


query = "refund timeline"
print("Traditional search returns a ranked list:")
for score, doc in traditional_search(query):
    print(f"  {score:>6}  {doc}")
print()
print(rag_prompt(query))

```

Output:

```text
Traditional search returns a ranked list:
   0.556  Refund requests need the original invoice.
     0.0  Our money back schedule takes 5 business days.
     0.0  Delivery is free on orders above 499 rupees.

Use only this context to answer.
- Refund requests need the original invoice.
Question: refund timeline
Answer:
```

Keyword search ranks the invoice document first only because it contains the word "refund". The document that actually answers the question scores zero and never reaches the prompt. Here is the same search done by meaning with Sentence Transformers. The model downloads on first run. With this model the money back document should score clearly above the delivery document because it means the same thing as the query.

```python
from sentence_transformers import SentenceTransformer, util

embedder = SentenceTransformer("all-MiniLM-L6-v2")
documents = [
    "Our money back schedule takes 5 business days.",
    "Refund requests need the original invoice.",
    "Delivery is free on orders above 499 rupees.",
]
scores = util.cos_sim(embedder.encode("refund timeline"), embedder.encode(documents))[0]
for score, doc in sorted(zip(scores.tolist(), documents), reverse=True):
    print(f"{score:.2f}  {doc}")

```

### 7.2 Code explanation

- traditional_search scores every document with BM25 and returns the full ranked list. This is what a search engine shows the user.
- rag_prompt takes the top results with a score above zero and puts them in a prompt. A language model would then write the answer.
- Because rag_prompt uses keyword retrieval it inherits the same miss. RAG is only as good as its retrieval step. That is why most RAG systems use semantic or hybrid retrieval.
- The Sentence Transformers version compares meaning so "refund timeline" and "money back schedule" can match without sharing any words.

### 7.3 Best coding practices

- Test retrieval with queries phrased differently from the source documents to expose keyword search's limits.
- Combine keyword and semantic search (hybrid search) for the most reliable results.
- Keep exact match search available for IDs and codes and names.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Elasticsearch and OpenSearch and Apache Solr which are widely used search engines built on inverted indexes with BM25 ranking.
- rank_bm25 for small BM25 experiments in Python.
- Sentence Transformers and vector databases which power the semantic search RAG relies on.

### 8.2 Frameworks

Modern search engines such as Elasticsearch and OpenSearch and Vespa now support keyword search and vector search side by side. They can merge the two rankings into one hybrid result.

### 8.3 Tools

Search evaluation metrics such as recall at K and MRR and nDCG measure how much semantic search improves results over keyword matching alone on your own dataset.

### 8.4 When to use each

Use traditional keyword search for exact match needs like looking up an order ID or error code. Use RAG when users ask natural questions in their own words and want an answer rather than a list.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Semantic retrieval in RAG understands meaning and catches relevant results that keyword search misses.
- RAG delivers a direct synthesised answer instead of leaving users to read a list of links.
- RAG can combine facts from several documents into one answer.

### 9.2 Drawbacks

- Traditional keyword search is faster and cheaper and better for exact match lookups.
- RAG adds real complexity and compute cost compared to a plain keyword index.
- A RAG answer can hallucinate or misread a source. A ranked list of documents cannot invent facts.

### 9.3 Trade-offs

Combining keyword search and semantic search into hybrid search brings together the strengths of both approaches. You do not have to choose between them.

![Keyword search and semantic search combining into hybrid search bringing the best of both approaches](../images/traditional-search-vs-rag/1785785235714-667745606.png)

*Hybrid search covered in much more detail later in this category is exactly this practical combination of traditional and modern retrieval.*

### 9.4 Common mistakes

- Assuming semantic search always beats keyword search when exact-match needs still favor keywords.
- Fully discarding traditional search infrastructure when a hybrid approach would serve users better.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice increasingly favors hybrid search combining keyword reliability with semantic flexibility over relying on either approach alone.

### 10.2 Optimization techniques

Test both traditional and semantic retrieval on real user queries to understand which style of question each one handles better.

### 10.3 Performance recommendations

Choose the retrieval approach or combination based on how users actually phrase their questions in practice.

---

## 11. Real Company Usage

### 11.1 Google

Google started using the BERT language model in Search in 2019 to better understand the meaning of queries. In 2024 it launched AI Overviews which generate a direct answer from retrieved web pages above the usual list of links.

### 11.2 OpenAI

OpenAI launched ChatGPT search in 2024. It searches the web and writes an answer with links to its sources. This is RAG built on top of a traditional search index.

### 11.3 Meta

Meta released FAISS for fast similarity search over vectors. The 2020 Dense Passage Retrieval paper from Facebook AI Research showed that learned dense retrieval could beat BM25 on open domain question answering.

### 11.4 Elastic

Elasticsearch has used BM25 as its default ranking for years. It now also supports vector search and can combine both with reciprocal rank fusion. That makes it a common retrieval layer for RAG.

### 11.5 Amazon

Amazon has published research on semantic product search that matches shopping queries to products by meaning. Its Rufus shopping assistant answers product questions in natural language.

### 11.6 Microsoft

In 2023 Microsoft launched Bing Chat (now Copilot) which combines Bing's search index with a GPT-4 class model to write cited answers.

### 11.7 Production architecture

A typical modern search system runs hybrid retrieval. It combines keyword matching with semantic matching. When a direct answer is needed it adds a RAG style synthesis step on top.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small comparison tool that runs the same query through both keyword search and semantic search side by side.

### 12.2 Step-by-step implementation

1. Create a small set of documents phrased differently from how a typical user might ask about them.
2. Implement a simple keyword search function.
3. Implement a simple semantic search function using sentence embeddings.
4. Compare their results on several queries phrased in natural everyday language.

### 12.3 Production-ready approach

A production-ready approach implements hybrid search from the start avoiding the need to choose one style of retrieval over the other.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is relying only on keyword search and being surprised when conversational queries return poor results. The opposite mistake is relying only on semantic search and failing on exact codes like "ERR-4021" or a product SKU.

### 13.2 Debugging techniques

If search results seem to be missing obviously relevant documents check whether the query and documents simply use different words for the same idea.

### 13.3 Monitoring

Monitor how often users rephrase or refine their queries since this often signals the current search approach is not understanding their true intent.

### 13.4 Logging

Log both keyword and semantic search results for sampled queries helping evaluate whether one approach is clearly underperforming.

### 13.5 Security

Apply the same access control expectations to both traditional and semantic search since either can expose sensitive documents if misconfigured.

### 13.6 Cost optimization

Reserve full semantic search and generation for queries that genuinely benefit from it using cheaper keyword search where exact matches suffice.

---

## 14. Summary

### 14.1 Key takeaways

- Traditional search matches keywords and returns links. RAG retrieves by meaning and synthesizes a direct answer.
- Semantic search catches relevant matches that keyword search misses entirely.
- Hybrid search combines both approaches for the most reliable results.

### 14.2 Important points to remember

- This closes out the RAG Fundamentals module covering what RAG is through this final comparison.
- Traditional keyword search remains valuable for exact-match needs.
- The next module covers document ingestion preparing raw data for retrieval.

### 14.3 Quick revision

Traditional search matches keywords and returns a ranked list. RAG retrieves relevant text (usually by meaning) and has a language model write a direct answer. Hybrid search combines the strengths of both. This wraps up the RAG Fundamentals module. The next module covers document ingestion and explores how raw data gets prepared for retrieval in the first place.

