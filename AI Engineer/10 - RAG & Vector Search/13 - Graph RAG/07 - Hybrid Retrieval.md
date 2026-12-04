# Hybrid Retrieval

*AI Engineer › RAG & Vector Search › Graph RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/hybrid-retrieval

The previous lesson covered Cypher queries expressing precise graph queries formally. This final lesson in the Graph RAG module covers hybrid retrieval combining graph-based querying with vector-based search for complete domain coverage.

![Graph based retrieval and vector based retrieval combined together](../images/hybrid-retrieval/1785845343068-125611695.png)

*This is exactly what hybrid retrieval does: it combines the strengths of graph-based and vector-based retrieval.*

---

## 1. Introduction

### 1.1 What is it?

In this module hybrid retrieval means combining graph retrieval with vector retrieval for the same question. The graph side returns exact facts through traversal or Cypher. The vector side returns passages that are close in meaning to the question. Both go into the prompt together.

### 1.2 Why does it exist?

Hybrid retrieval exists because most real domains have both structured relational facts and unstructured nuanced content. Neither approach alone covers both well.

> 💡 **Not the same as hybrid search**
> 
> The retrieval module used hybrid search to mean keyword search such as BM25 combined with dense vector search. That combines two ways of searching text. Hybrid retrieval in Graph RAG combines a knowledge graph with a vector index. The names are similar but the parts being combined are different.

### 1.3 Why should you learn it?

Most real Graph RAG systems end up hybrid. A pure graph misses everything that was never turned into a triple. A pure vector index misses multi-hop facts. Knowing how to combine the two is what makes a Graph RAG system useful on real company data.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Answering a question about a company might need both a precise organizational chart for exact reporting relationships and general company documents for nuanced context and history. Hybrid retrieval draws on both these kinds of sources together.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A question needs both a precise relationship fact and some nuanced background context but neither graph querying nor vector search alone can fully answer it. Hybrid retrieval solves this by drawing on both sources together.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without hybrid retrieval a system would need to choose between the precision of graph querying or the nuance of vector search missing the complementary strengths each offers.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Hybrid retrieval | Combining graph-based querying and vector-based search together |
| Structured facts | Precise relational information best suited to graph querying |
| Unstructured nuance | Rich contextual content best suited to vector-based search |

### 3.2 Fundamental principles

A query goes through a graph query for structured facts and a vector search for unstructured content both combining into a complete answer.

![A query going through graph query for structured facts and vector search for unstructured content combining into a complete answer](../images/hybrid-retrieval/1785796482958-349926224.png)

*This dual-path approach is exactly what defines hybrid retrieval drawing on both the precision of graphs and the nuance of vector search together.*

### 3.3 Important components

- A knowledge graph and Cypher querying covered throughout this module for structured relational facts.
- A vector database and semantic search covered in earlier modules for nuanced unstructured content.
- A combination step merging results from both sources into one coherent answer.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Analyze the question to identify which parts need structured facts versus unstructured nuance.
> - Query the knowledge graph for the structured relational parts.
> - Search the vector database for the unstructured nuanced parts.
> - Combine both sets of results into one complete well-grounded answer.

### 4.2 Internal processing

Relationship facts fit well with a graph query nuanced text fits well with vector search and when both are needed hybrid retrieval combines them.

![Content type including relationship facts using graph query nuanced text using vector search and both needed using hybrid](../images/hybrid-retrieval/1785796484556-626581503.png)

*This decision framework is exactly how a Graph RAG system decides which retrieval approach or combination of approaches best fits a given question.*

### 4.3 Data flow

Graph only misses unstructured nuance. Vector only misses precise relationships. Hybrid retrieval covers both strengths together.

![Graph only missing unstructured nuance vector only missing precise relationships and hybrid retrieval covering both strengths](../images/hybrid-retrieval/1785796486171-754799869.png)

*This complete coverage is exactly the practical value hybrid retrieval adds addressing the specific weaknesses each approach has on its own.*

There are three common ways to wire the two together. Parallel retrieval runs both searches at once and merges the results. Vector first retrieval finds passages and then expands the entities mentioned in them through the graph. Graph first retrieval finds the relevant entities and then searches only the passages linked to those entities. Parallel is the simplest. The other two use one side to focus the other.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Knowledge graphs through Cypher queries covered throughout this module get combined with vector techniques from earlier modules together forming hybrid retrieval.

![Knowledge graphs through Cypher queries covered this module being combined with vector techniques from earlier modules](../images/hybrid-retrieval/1785796487628-361774354.png)

*This combination is exactly what makes hybrid retrieval such a fitting way to close out this Graph RAG module tying it back to everything covered throughout the rest of this course.*

### 5.2 Component interaction

- Hybrid retrieval directly combines Cypher-based graph querying covered in the previous lesson with vector-based semantic search covered in earlier modules.
- It relates closely to fusion RAG and ensemble retrieval both covered in earlier modules applying similar combination principles across structured and unstructured sources.
- This lesson closes out the Graph RAG module. The next module covers evaluation measuring how well a RAG system actually performs.

### 5.3 Scalability considerations

Running both paths one after the other adds their latencies. Running them in parallel makes the total roughly equal to the slower path. The bigger cost is maintenance. Every document update must reach both the vector index and the graph. Keep a shared document id on chunks and on edges so a deletion can be applied to both stores.

### 5.4 Where it fits in production

Hybrid retrieval fits well into production systems where the domain genuinely has both important structured relationships and valuable unstructured content.

---

## 6. Examples

### 6.1 Beginner example

Take the question Who founded AlgoCorp and what is the reason it grew? The founder is a fact in the graph. The reason for growth is an opinion in an interview passage. Run a Cypher query for the first part and a vector search for the second. Paste both results into one prompt and compare the answer with what each source gives alone.

### 6.2 Intermediate example

Store chunks as nodes in the graph and link each chunk to the entities it mentions. Then a vector index on chunk embeddings finds the best chunks and one Cypher hop from those chunks returns their entities and relations. Neo4j's vector indexes and the VectorCypherRetriever in neo4j-graphrag are built for exactly this vector first pattern.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Microsoft's GraphRAG local search is a hybrid design. It uses embeddings to find entities related to the question. Then it collects their relationships from the graph and the original text chunks linked to them. Both kinds of context go into one prompt within a token budget.

---

## 7. Code Implementation

### 7.1 Complete implementation

This version runs as is. A tiny edge list plays the knowledge graph. TF-IDF from scikit-learn stands in for an embedding model so no download is needed. In production swap vector_search for your vector database and graph_search for a Cypher query.

```python
from concurrent.futures import ThreadPoolExecutor

from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

edges = [
    ("AlgoCorp", "FOUNDED_BY", "Jane Smith"),
    ("AlgoCorp", "HEADQUARTERED_IN", "Bengaluru"),
    ("AlgoCorp", "ACQUIRED", "DataLeaf"),
    ("Rahul Verma", "WORKS_AT", "AlgoCorp"),
]

documents = [
    "AlgoCorp started as a two person team building search tools for small banks.",
    "The DataLeaf acquisition gave AlgoCorp a document parsing team in Pune.",
    "Jane Smith says the main reason AlgoCorp grew was its early focus on Indian languages.",
    "Monsoon season traffic in Bengaluru slows deliveries across the city.",
]

vectorizer = TfidfVectorizer(stop_words="english")
doc_matrix = vectorizer.fit_transform(documents)
known_entities = {name for s, _, o in edges for name in (s, o)}


def graph_search(question):
    seeds = [e for e in known_entities if e.lower() in question.lower()]
    return [f"{s} {r} {o}" for s, r, o in edges if s in seeds or o in seeds]


def vector_search(question, top_k=2):
    scores = cosine_similarity(vectorizer.transform([question]), doc_matrix)[0]
    ranked = scores.argsort()[::-1][:top_k]
    return [documents[i] for i in ranked if scores[i] > 0]


def hybrid_retrieve(question):
    with ThreadPoolExecutor(max_workers=2) as pool:
        graph_job = pool.submit(graph_search, question)
        vector_job = pool.submit(vector_search, question)
        facts, passages = graph_job.result(), vector_job.result()
    lines = ["Graph facts:"] + [f"- {f}" for f in facts]
    lines += ["Document passages:"] + [f"- {p}" for p in passages]
    return "\n".join(lines)


print(hybrid_retrieve("Who founded AlgoCorp and what is the reason it grew?"))
```

Running it prints:

```text
Graph facts:
- AlgoCorp FOUNDED_BY Jane Smith
- AlgoCorp HEADQUARTERED_IN Bengaluru
- AlgoCorp ACQUIRED DataLeaf
- Rahul Verma WORKS_AT AlgoCorp
Document passages:
- Jane Smith says the main reason AlgoCorp grew was its early focus on Indian languages.
- The DataLeaf acquisition gave AlgoCorp a document parsing team in Pune.
```

The graph answers who founded AlgoCorp. The passage answers why it grew. The Bengaluru traffic passage never appears because it does not match the question. This labelled context is what you pass to the LLM along with the question.

### 7.2 Code explanation

- graph_search links entities by finding known entity names in the question and returns every edge that touches them.
- vector_search ranks passages by cosine similarity and drops anything with a zero score.
- ThreadPoolExecutor really runs both searches at the same time. The old example said parallel but called them one after the other.
- The output labels graph facts and document passages separately so the model knows which lines are exact facts.

### 7.3 Best coding practices

- Run graph and vector retrieval in parallel where possible minimizing added latency.
- Clearly label which results came from the graph versus the vector search helping the model use each appropriately.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- neo4j-graphrag provides VectorRetriever and VectorCypherRetriever and HybridCypherRetriever for mixing vector search and graph queries in Neo4j.
- LlamaIndex's PropertyGraphIndex can combine vector retrieval with graph based retrievers over the same index.
- Microsoft GraphRAG offers local search which mixes entity embeddings with graph context and text chunks.

### 8.2 Frameworks

Some advanced RAG frameworks now support hybrid graph and vector retrieval as a built-in configurable option.

### 8.3 Tools

Evaluation tools covered in more depth in the next module help measure whether hybrid retrieval actually outperforms either approach alone.

### 8.4 When to use each

Use hybrid retrieval whenever a domain has both genuinely important relationships and valuable unstructured content that neither approach alone would fully capture.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides the most complete coverage combining precise relationships with nuanced content.
- Draws on the full strength of both graph and vector retrieval approaches together.

### 9.2 Drawbacks

- Adds complexity and latency from running two separate retrieval paths.
- Requires maintaining both a knowledge graph and a vector database for the same content.

### 9.3 Trade-offs

Hybrid retrieval trades added infrastructure and complexity for the most complete possible coverage across structured and unstructured content.

### 9.4 Common mistakes

- Using hybrid retrieval for domains that do not genuinely need both structured and unstructured coverage.
- Not clearly distinguishing graph results from vector results confusing the model about their different nature.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice reserves hybrid retrieval for domains genuinely needing both structured and unstructured coverage avoiding unnecessary complexity otherwise.

### 10.2 Optimization techniques

Run graph and vector retrieval in parallel minimizing the added latency from maintaining two separate retrieval paths.

### 10.3 Performance recommendations

Measure whether hybrid retrieval actually outperforms either approach alone before committing to its added infrastructure complexity.

---

## 11. Real Company Usage

### 11.1 Google

Google Search shows Knowledge Graph facts in panels next to ranked web results. That is a public example of structured graph facts and unstructured text being retrieved for the same query.

### 11.2 Microsoft

Microsoft's open source GraphRAG local search combines embedding search over entities with graph relationships and source text chunks.

### 11.3 Neo4j

Neo4j added native vector indexes so one database can serve both vector search and Cypher traversal. Its neo4j-graphrag package ships retrievers that combine the two.

### 11.4 Production architecture

A typical system links entities in the question then runs a graph query and a vector search in parallel then labels and merges the results within a token budget before calling the LLM.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a hybrid retrieval system combining the knowledge graph and Cypher queries from earlier lessons with vector search.

### 12.2 Step-by-step implementation

1. Set up both a knowledge graph using techniques from earlier lessons in this module and a vector database over related unstructured documents.
2. Implement a hybrid retrieval function combining Cypher queries and vector search.
3. Test with a question requiring both a precise relationship fact and nuanced background context.
4. Verify the combined answer draws correctly on both sources.

### 12.3 Production-ready approach

A production-ready approach runs graph and vector retrieval in parallel clearly labels each source and measures whether the combined approach genuinely outperforms either alone.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is not clearly labeling graph versus vector results confusing the model about which source each piece of information came from.

### 13.2 Debugging techniques

If a hybrid answer looks wrong check both the graph query results and vector search results separately to isolate where the issue originates.

### 13.3 Monitoring

Monitor latency and result quality for both retrieval paths separately since either can become a bottleneck or source of poor results.

### 13.4 Logging

Log both graph and vector results separately for each query making it easier to debug and evaluate hybrid retrieval quality.

### 13.5 Security

Ensure both retrieval paths graph and vector consistently enforce the same access control requirements.

### 13.6 Cost optimization

Run both retrieval paths in parallel rather than sequentially minimizing the added latency cost of maintaining two separate systems.

---

## 14. Summary

### 14.1 Key takeaways

- Hybrid retrieval combines graph-based querying with vector-based search.
- It covers both structured relationships and unstructured nuance that neither approach alone captures fully.
- This closes out the Graph RAG module covering knowledge graphs through this combined retrieval strategy.

### 14.2 Important points to remember

- Reserve hybrid retrieval for domains genuinely needing both structured and unstructured coverage.
- Run graph and vector retrieval in parallel to minimize added latency.
- The next module covers evaluation measuring how well a RAG system actually performs.

### 14.3 Quick revision

Hybrid retrieval combines graph-based querying with vector-based search providing the most complete coverage across structured relationships and unstructured nuance. This completes the Graph RAG module. The next module covers evaluation exploring how to measure whether a RAG system actually performs well.

