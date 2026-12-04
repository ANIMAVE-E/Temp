# Keyword Search

*AI Engineer › RAG & Vector Search › Retrieval* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/keyword-search

The previous lesson covered semantic search finding results by meaning rather than exact words. This lesson covers keyword search finding results based on exact word and phrase matches instead.

![A query matched by exact words or terms precise but missing synonyms](../images/keyword-search/1785844969213-900347460.png)

*This is exactly what keyword search does: it matches exact terms precisely but can miss synonyms and related phrasing.*

---

## 1. Introduction

### 1.1 What is it?

Keyword search finds documents by matching the words in a query against the words stored in each document. It is also called lexical search or full text search. The text is split into terms and an inverted index records which documents contain each term. A scoring function such as BM25 then ranks the matching documents.

It does not try to understand meaning. A document either contains the term or it does not. That makes it fast predictable and easy to explain.

### 1.2 Why does it exist?

Many real queries depend on exact tokens. Order ids like OD1234. Error codes like ERR_CONNECTION_RESET. Product models like X200. Legal section numbers like Section 80C. Embedding models tend to blur these strings because X200 and X300 look almost identical in vector space even though they are different products.

Keyword search exists to return exactly the documents that contain these tokens and to rank them by how strongly they match.

### 1.3 Why should you learn it?

Keyword search powered the web for decades and it is still the backbone of Elasticsearch OpenSearch and Apache Solr. In RAG systems it is the partner that catches what semantic search misses. You need to understand how BM25 scores documents before the next lesson combines both approaches into hybrid search.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Searching an old paper index at the back of a book for an exact term finds only pages containing that specific word. Keyword search works the same way matching exact terms rather than approximating meaning.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A user searches for a specific product model number but semantic search alone sometimes returns similar but wrong products. Keyword search solves this by matching the exact model number precisely.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without keyword search exact terms like product codes person names ticket numbers or rare technical words get lost among results that are similar in meaning but factually different. A support bot that answers about plan B when the user asked about plan A is worse than one that says nothing.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Keyword search | Finding results by matching the words of the query against the words in documents |
| Token or term | One searchable unit produced by splitting and normalising text such as laptop or od1234 |
| Inverted index | A data structure mapping each term to the list of documents that contain it |
| Term frequency (TF) | How many times a term appears in one document |
| Document frequency (DF) | How many documents contain a term. Rare terms have a low DF |
| IDF | Inverse document frequency. A weight that is high for rare terms and close to zero for very common ones |
| BM25 | The standard ranking function that combines TF and IDF with document length normalisation |
| k1 and b | BM25 parameters. k1 controls how quickly repeated terms stop adding score and b controls how much long documents are penalised |

### 3.2 Fundamental principles

A query for model X200 matches an exact term returning results containing model X200 while skipping documents where no exact term match was found.

![A query for model X200 matching an exact term returning results containing model X200 and skipping documents with no exact match](../images/keyword-search/1785790857229-297416069.png)

*This exact matching is precisely what keyword search is designed for and precisely where semantic search alone can sometimes fall short.*

### 3.3 Important components

- An inverted index mapping each word to the documents that contain it.
- A scoring algorithm such as BM25 ranking documents by relevance.
- Tokenization breaking text into individual searchable terms.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Break both documents and the query into individual terms through tokenization.
> - Build an inverted index mapping each term to the documents containing it.
> - For a given query look up matching documents using this index.
> - Rank matching documents using a scoring algorithm like BM25.

### 4.2 Internal processing

BM25 adds up a score for each query term found in the document. Each term score is its IDF multiplied by a saturated term frequency. Saturation means the second and third occurrence of a word add less than the first so stuffing a page with one keyword does not win. Long documents are penalised a little through the b parameter because they contain more words by chance.

Common defaults are k1 between 1.2 and 2.0 and b equal to 0.75. Elasticsearch uses k1 = 1.2 and b = 0.75.

![Query terms going through term frequency and rarity scoring producing BM25 scoring and resulting in ranked results](../images/keyword-search/1785790858697-153280988.png)

*BM25 is one of the most widely used scoring algorithms for keyword search balancing how often a term appears against how rare it is overall.*

### 4.3 Data flow

At indexing time each document is tokenized and every term is added to its posting list in the inverted index. At query time the engine reads only the posting lists of the query terms instead of scanning every document. In the example below the word laptop maps to documents 2 5 and 9 and the word warranty maps to documents 3 and 9. A query for laptop warranty reads two short lists and document 9 appears in both.

![The word laptop mapping to Documents 2 5 and 9 and the word warranty mapping to Documents 3 and 9](../images/keyword-search/1785790860260-241469066.png)

*This mapping structure is exactly what lets keyword search quickly find documents containing a given term without scanning every document.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A keyword search system has an analyzer that lowercases text and splits it into tokens with optional stemming and stop word removal. It has an inverted index stored on disk in segments. It has a query parser that supports features like phrase queries in quotes and boolean operators. Finally it has a scorer that applies BM25 and returns the top results.

The trade-off of this design is shown below. Keyword search is great for exact terms codes and names but it misses synonyms and paraphrased queries.

![Keyword search being great for exact terms codes and names but missing synonyms and paraphrased queries](../images/keyword-search/1785790861702-199562688.png)

*This exact limitation is what hybrid search covered in the next lesson aims to address by combining keyword search with semantic search.*

### 5.2 Component interaction

- Keyword search complements semantic search covered in the previous lesson by handling exact-match cases well.
- It relies on an inverted index a data structure distinct from the vector databases covered in an earlier module.
- Hybrid search covered in the next lesson combines both approaches for more complete coverage.

### 5.3 Scalability considerations

Keyword search scales very well since inverted indexes are a mature highly optimized technology used across the search industry for decades.

### 5.4 Where it fits in production

Keyword search fits well in production systems needing precise matching for specific terms codes or names often alongside semantic search.

---

## 6. Examples

### 6.1 Beginner example

Build a tiny inverted index by hand and look up an order id. The search returns only documents that contain every query term.

```python
import re
from collections import defaultdict

documents = [
    "Refund for order OD1234 is processed in 5 to 7 days",
    "Order OD5678 was delivered to Pune",
    "How to cancel an order before it ships",
]

def tokenize(text):
    return re.findall(r"[a-z0-9]+", text.lower())

index = defaultdict(set)
for doc_id, text in enumerate(documents):
    for term in tokenize(text):
        index[term].add(doc_id)

print("order ->", sorted(index["order"]))
print("od1234 ->", sorted(index["od1234"]))

def search_all_terms(query):
    term_sets = [index.get(t, set()) for t in tokenize(query)]
    hits = set.intersection(*term_sets) if term_sets else set()
    return [documents[i] for i in sorted(hits)]

print(search_all_terms("OD1234 refund"))
print(search_all_terms("money back"))

```

Output:

```text
order -> [0, 1, 2]
od1234 -> [0]
['Refund for order OD1234 is processed in 5 to 7 days']
[]
```

The exact order id finds the right document instantly. The query money back returns nothing even though the first document is about a refund. This is the vocabulary mismatch problem from the previous lesson seen from the other side.

### 6.2 Intermediate example

Now implement BM25 scoring yourself. This version uses the IDF formula from Lucene and Elasticsearch which adds 1 inside the log so the weight never goes negative.

```python
import math
from collections import Counter

docs = [
    "laptop warranty covers battery".split(),
    "laptop bag for students".split(),
    "phone warranty claim steps".split(),
    "extended laptop warranty plans for laptop owners".split(),
]
N = len(docs)
avgdl = sum(len(d) for d in docs) / N
df = Counter(term for d in docs for term in set(d))

def idf(term):
    return math.log((N - df[term] + 0.5) / (df[term] + 0.5) + 1)

def bm25(query, doc, k1=1.5, b=0.75):
    tf = Counter(doc)
    score = 0.0
    for term in query:
        f = tf[term]
        score += idf(term) * f * (k1 + 1) / (f + k1 * (1 - b + b * len(doc) / avgdl))
    return score

query = "laptop warranty".split()
for i, d in sorted(enumerate(docs), key=lambda x: -bm25(query, x[1])):
    print(f"doc {i}  {bm25(query, d):.3f}  {' '.join(d)}")

```

Output:

```text
doc 0  0.768  laptop warranty covers battery
doc 3  0.736  extended laptop warranty plans for laptop owners
doc 1  0.384  laptop bag for students
doc 2  0.384  phone warranty claim steps
```

Document 3 mentions laptop twice yet it ranks just below document 0. Term frequency saturation limits the gain from the repeat and length normalisation penalises the longer document. Documents with only one of the two terms score half as much.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> E-commerce search relies on keyword matching for exact product codes and model numbers. A customer who types a phone model number such as SM-S921B expects that exact phone and not a similar one. Product search engines usually boost exact matches on the title and model fields while semantic matching fills in for vague queries.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete keyword search function using the rank_bm25 library. It uses a regex tokenizer so punctuation does not stick to words.

```python
import re
from rank_bm25 import BM25Okapi

documents = [
    "Affordable notebook computer model X200 with 8GB RAM",
    "Luxury sports car review",
    "Best budget smartphone model Y100",
    "Gaming laptop with RTX graphics",
]

def tokenize(text):
    return re.findall(r"[a-z0-9]+", text.lower())

bm25 = BM25Okapi([tokenize(doc) for doc in documents])

def keyword_search(query, top_k=2):
    scores = bm25.get_scores(tokenize(query))
    top_indices = scores.argsort()[::-1][:top_k]
    return [(documents[i], round(float(scores[i]), 3)) for i in top_indices if scores[i] > 0]

print(keyword_search("model X200"))
print(keyword_search("cheap laptop"))

```

Output:

```text
[('Affordable notebook computer model X200 with 8GB RAM', 0.703)]
[('Gaming laptop with RTX graphics', 0.883)]
```

### 7.2 Code explanation

- BM25Okapi builds term statistics such as document frequency and average document length from the tokenized documents.
- get_scores returns one BM25 score per document as a numpy array.
- The word model appears in half of the documents so rank_bm25 gives it an IDF of zero. Only x200 decides the first result which is exactly what we want.
- The query cheap laptop returns the gaming laptop and misses the affordable notebook because neither cheap nor laptop appears in it. Results with a score of zero are filtered out.
- rank_bm25 is fine for prototypes with a few thousand documents. It scores every document on every query so use a search engine for larger collections.

### 7.3 Best coding practices

- Use the same tokenizer for documents and queries. If one side lowercases and the other does not exact matches silently fail.
- Use a tokenizer that strips punctuation. A plain split keeps tokens like x200. with the full stop attached and they never match the query x200.
- Consider stemming so that refund and refunds match but keep a separate unstemmed field for codes and names.
- Filter out zero score results instead of returning arbitrary documents.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Elasticsearch and OpenSearch which use BM25 as their default similarity and add analyzers phrase queries and filters.
- Apache Solr and the underlying Lucene library.
- rank_bm25 and bm25s as lightweight Python libraries for prototypes and offline experiments.
- PostgreSQL full text search with tsvector and the ParadeDB pg_search extension for BM25 inside Postgres.
- LangChain BM25Retriever in langchain_community which wraps rank_bm25 as a retriever.

### 8.2 Frameworks

Most search platforms offer keyword search as their foundation and add vector search on top. Elasticsearch OpenSearch Weaviate and Qdrant all support both kinds of search in one system which makes the hybrid search of the next lesson easy to set up.

### 8.3 Tools

Use the explain API of Elasticsearch or OpenSearch to see exactly how each term contributed to a document score. Analyzer test endpoints show how a piece of text is tokenized which is the first thing to check when an expected match does not happen.

### 8.4 When to use each

Use keyword search when exact terms codes or names matter or when users type short queries of specific words. Use semantic search from the previous lesson when users write natural language questions. Use both when your traffic contains both kinds of query.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Excels at matching exact terms codes and names precisely.
- Highly mature and well optimized with decades of production use across the industry.

### 9.2 Drawbacks

- Misses synonyms and paraphrased queries that use different wording.
- Cannot capture meaning-based relationships between related concepts.
- Sensitive to spelling mistakes unless fuzzy matching is enabled.
- Mixed language queries such as Hinglish or transliterated Hindi match poorly because the same word can be spelt many ways.

### 9.3 Trade-offs

Keyword search excels at precision for exact terms but misses meaning-based matches. Semantic search covered in the previous lesson handles the opposite case well.

### 9.4 Common mistakes

- Relying only on keyword search for queries that genuinely need meaning-based matching.
- Using a different tokenizer for indexing and querying.
- Applying stemming to fields that hold codes so that distinct ids collapse into one term.
- Changing k1 and b without a labelled test set to measure the effect.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice often combines keyword search with semantic search from the previous lesson. This combination is called hybrid search and it is the topic of the next lesson.

### 10.2 Optimization techniques

Tune the BM25 parameters on your own data. Lower b for collections where long documents are genuinely more relevant. Lower k1 for short texts like product titles where one mention is enough. Add synonym lists for important domain terms and boost fields such as title over body.

### 10.3 Performance recommendations

Use a mature search engine like Elasticsearch or OpenSearch for production keyword search at scale. They store posting lists in compressed segments and skip documents that cannot reach the top k which keeps queries fast across millions of documents.

---

## 11. Real Company Usage

### 11.1 Google

Google built its early search engine on an inverted index over the web and still uses exact term matching as one signal alongside language models such as BERT that it announced for Search in 2019.

### 11.2 OpenAI

OpenAI documents that the file search tool in its API runs both semantic search and keyword search over uploaded files and combines the results.

### 11.3 Elastic

Elasticsearch made BM25 its default scoring function in version 5.0 in 2016 replacing classic TF-IDF. Thousands of companies run their product log and document search on it.

### 11.4 Wikipedia

Wikipedia search uses the CirrusSearch extension which runs on Elasticsearch compatible search clusters. Every title and article search on the site uses keyword matching with BM25 style scoring.

### 11.5 Amazon

Amazon OpenSearch Service offers managed keyword search based on BM25 and Amazon Bedrock Knowledge Bases can run hybrid search that adds keyword matching to vector search.

### 11.6 Microsoft

Azure AI Search uses BM25 for full text search by default and lets developers combine it with vector search in one hybrid query.

### 11.7 Production architecture

A typical production system runs BM25 keyword search and vector search side by side merges the two lists and re-ranks the top candidates. Hybrid search covered in the next lesson explains how the two lists are merged.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small keyword search tool using BM25 and test it against queries containing exact product codes.

### 12.2 Step-by-step implementation

1. Collect a small set of documents some containing specific codes or names.
2. Tokenize the documents and build a BM25 index.
3. Test queries containing exact codes and confirm the right documents are returned.
4. Compare these results against semantic search on the same queries.

### 12.3 Production-ready approach

A production-ready approach uses a mature search engine like Elasticsearch tuned specifically for the content and query patterns of the application.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is inconsistent tokenization between indexing and querying. Another is punctuation stuck to tokens so a document token like x200. with a full stop never matches the query token x200. A third is updating the analyzer without reindexing old documents.

### 13.2 Debugging techniques

If an exact match query returns nothing print the tokens of both the document and the query using the same analyzer. If ranking looks wrong use the explain output to see each term's IDF and TF contribution.

### 13.3 Monitoring

Monitor the share of queries that return zero results. A rise points to missing content spelling problems or a broken analyzer. Also track click position to see whether users find what they need in the top results.

### 13.4 Logging

Log queries with zero results and queries where users rephrase immediately. These logs show where synonyms or semantic search are needed.

### 13.5 Security

Ensure keyword search results respect the same access control and filtering rules as any other search method.

### 13.6 Cost optimization

Keyword search needs no GPU and no embedding calls so it is cheap to run. An inverted index is also much smaller than a vector index for the same documents which makes it a cost-effective complement to semantic search.

---

## 14. Summary

### 14.1 Key takeaways

- Keyword search finds results by matching exact words and phrases.
- It uses an inverted index and scoring algorithms like BM25 to rank results.
- It excels at precise matching but misses synonyms and paraphrased queries.

### 14.2 Important points to remember

- Keep tokenization consistent between indexing and querying.
- Combine keyword search with semantic search for the most complete retrieval coverage.
- The next lesson covers hybrid search combining semantic and keyword search together.

### 14.3 Quick revision

Keyword search ranks documents by matching exact terms through an inverted index and BM25 scoring which rewards rare terms and saturates repeated ones. It is precise for codes and names but misses synonyms. The next lesson covers hybrid search which combines semantic and keyword search for more complete retrieval coverage.

