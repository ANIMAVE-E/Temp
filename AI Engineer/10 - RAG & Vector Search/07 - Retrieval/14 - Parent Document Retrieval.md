# Parent Document Retrieval

*AI Engineer › RAG & Vector Search › Retrieval* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/parent-document-retrieval

The previous lesson covered ensemble retrieval combining results from multiple retrieval methods. This lesson covers parent document retrieval searching small chunks for precision but returning larger surrounding context for completeness.

![A small chunk retrieved with the larger parent document returned instead providing full context](../images/parent-document-retrieval/1785844987469-679716639.png)

*This is exactly what parent document retrieval does: it retrieves precisely with small chunks but returns the fuller parent for context.*

---

## 1. Introduction

### 1.1 What is it?

Parent document retrieval searches over small chunks for precise matching but returns the larger parent those chunks belong to. The parent can be a whole document or more often a section or a large chunk of a few thousand characters. The small chunks are called child chunks and they exist only to be searched.

### 1.2 Why does it exist?

Parent document retrieval exists because one chunk size cannot serve two jobs. Embeddings of small focused chunks match queries precisely because one vector does not have to summarise many topics. But a 200 character chunk often lacks the surrounding facts an LLM needs to answer well. Large chunks have the opposite problem. Splitting the job into a small unit for search and a large unit for the prompt removes the conflict.

### 1.3 Why should you learn it?

Parent document retrieval directly resolves the tension between chunk size and context completeness a common challenge covered when chunking was introduced in an earlier module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Finding one specific sentence in a book using an index then reading the whole surrounding paragraph or chapter for real understanding works far better than reading only that isolated sentence. Parent document retrieval works the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A small chunk matches a query precisely but on its own it lacks enough context for a language model to give a complete useful answer. Parent document retrieval solves this by returning the larger surrounding section instead of just the matching chunk.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without parent document retrieval teams would need to choose between precise matching with small chunks or rich context with large chunks rather than getting both together.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Parent document retrieval | Searching small chunks but returning their larger parent context |
| Child chunk | A small piece of text that is embedded and searched |
| Parent | The larger section document or big chunk that a child belongs to |
| parent_id | The metadata field stored with each child that points to its parent |
| Docstore | A key value store that holds the parents by id. Parents are stored but not embedded |
| Deduplication | Returning each parent only once even when several of its children match |

### 3.2 Fundamental principles

Only the child chunks are embedded and stored in the vector index. Each child carries its parent_id in its metadata. The parents themselves sit in a separate docstore. When a child matches a query the system reads its parent_id and fetches the parent from the docstore. If three children of the same parent match the parent is returned once.

![A small chunk matching a query looking up its parent and returning the full parent document or section](../images/parent-document-retrieval/1785791881381-913124599.png)

*This lookup-and-expand step is exactly what defines parent document retrieval as distinct from returning raw matched chunks directly.*

### 3.3 Important components

- Child chunks which are small pieces of text used for precise similarity matching.
- Parents which are the larger sections or documents the child chunks belong to.
- A docstore that holds parents by id such as Redis a database table or an in memory dictionary.
- The parent_id stored in each child's metadata that connects the two.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Split each document into small child chunks indexed separately for precise search.
> - Keep a mapping from each child chunk back to its larger parent document.
> - When a query matches a child chunk look up its parent using this mapping.
> - Return the full parent document or section instead of the small matched chunk alone.

### 4.2 Internal processing

A parent document contains Child Chunk 1 Child Chunk 2 and Child Chunk 3 each indexed separately but all linked back to the same parent.

![A parent document containing Child Chunk 1 Child Chunk 2 and Child Chunk 3](../images/parent-document-retrieval/1785791882969-963446015.png)

*This hierarchical structure is exactly what lets parent document retrieval search precisely while still returning complete context.*

### 4.3 Data flow

Small chunks give precise matching but limited context. Large chunks give rich context but less precise matching. Parent document retrieval provides precise matching plus rich context together.

![Small chunks giving precise matching with limited context large chunks giving rich context with less precise matching and parent document retrieval giving both precise matching and rich context](../images/parent-document-retrieval/1785791884471-904579279.png)

*This is exactly the tension parent document retrieval resolves getting the best of both approaches rather than having to choose one.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Parent document retrieval builds directly on chunking covered in an earlier module adding a parent-child relationship on top of that basic chunking structure.

![Chunking covered in an earlier module feeding into parent document retrieval](../images/parent-document-retrieval/1785791886052-896691198.png)

*This direct connection shows exactly how parent document retrieval extends the basic chunking concepts covered earlier in this course.*

### 5.2 Component interaction

- Parent document retrieval builds on chunking covered in an earlier module adding a hierarchical parent-child structure.
- It works with the vector databases covered in an earlier module that store child chunk embeddings alongside parent references.
- Contextual retrieval covered in the next lesson offers a related but distinct approach adding context directly into chunks before embedding.

### 5.3 Scalability considerations

Parent document retrieval adds only a key value lookup after search which is cheap. The real cost is in the prompt. Returning a 2,000 character parent instead of a 200 character child makes each result about ten times larger. So you usually return fewer results. Three parents may carry more useful context than ten children.

### 5.4 Where it fits in production

Parent document retrieval fits well in production RAG systems where documents have a natural hierarchical structure such as sections within a larger document.

---

## 6. Examples

### 6.1 Beginner example

The beginner example indexes one sentence per child chunk with BM25 and returns the parent policy section. It runs with only the rank_bm25 library.

```python
from rank_bm25 import BM25Okapi

parents = {
    "returns": "Returns policy. Items can be returned within 10 days of delivery. Refunds are processed within 7 working days after pickup. Damaged items must be reported within 48 hours with photos.",
    "shipping": "Shipping policy. Orders above Rs 499 ship free. Delivery takes 3 to 5 working days in metro cities. Remote pin codes may take up to 10 days.",
}

children = []
for parent_id, text in parents.items():
    for sentence in text.split(". "):
        children.append({"text": sentence.strip(". "), "parent_id": parent_id})

bm25 = BM25Okapi([c["text"].lower().split() for c in children])

def parent_document_search(query, top_k=3):
    scores = bm25.get_scores(query.lower().split())
    ranked = sorted(range(len(children)), key=lambda i: scores[i], reverse=True)[:top_k]
    parent_ids = []
    for i in ranked:
        print(f"child match: {children[i]['text']!r} -> {children[i]['parent_id']}")
        if children[i]["parent_id"] not in parent_ids:
            parent_ids.append(children[i]["parent_id"])
    return [parents[pid] for pid in parent_ids]

print(len(children), "child chunks indexed")
results = parent_document_search("how many days for refunds of damaged items", top_k=2)
print(len(results), "parent returned")
print(results[0])
```

Output:

```text
8 child chunks indexed
child match: 'Items can be returned within 10 days of delivery' -> returns
child match: 'Damaged items must be reported within 48 hours with photos' -> returns
1 parent returned
Returns policy. Items can be returned within 10 days of delivery. Refunds are processed within 7 working days after pickup. Damaged items must be reported within 48 hours with photos.
```

Two children matched and both belong to the returns parent so it is returned once. Notice that the sentence with the refund timeline did not match in the top 2 at all. It still reaches the LLM because it sits inside the parent. That is exactly the benefit of this technique.

### 6.2 Intermediate example

For a comparison take 20 real user questions. For each one build two prompts. One holds the top 5 matched child chunks and the other holds the top 2 or 3 parents. Ask the same LLM to answer and check which answers are complete and correct. Also note the prompt length of each so you can see the accuracy gained for the extra tokens.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Policy manuals legal contracts and API reference pages are common fits. A matched sentence such as the notice period is 60 days is useless without the clause that says whom it applies to. Returning the whole clause or section lets the LLM answer with the right conditions attached.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example using LangChain's ParentDocumentRetriever. In LangChain 1.x it lives in the langchain_classic package. It uses OpenAI embeddings so it needs an OPENAI_API_KEY and two text files of your own. The child splitter makes small chunks for search and the parent splitter makes larger chunks to return. If you leave out parent_splitter the whole original document is returned instead.

```python
from langchain_classic.retrievers import ParentDocumentRetriever
from langchain_core.documents import Document
from langchain_core.stores import InMemoryStore
from langchain_core.vectorstores import InMemoryVectorStore
from langchain_openai import OpenAIEmbeddings
from langchain_text_splitters import RecursiveCharacterTextSplitter

docs = [
    Document(page_content=open("returns_policy.txt").read(), metadata={"source": "returns_policy.txt"}),
    Document(page_content=open("shipping_policy.txt").read(), metadata={"source": "shipping_policy.txt"}),
]

retriever = ParentDocumentRetriever(
    vectorstore=InMemoryVectorStore(OpenAIEmbeddings(model="text-embedding-3-small")),
    docstore=InMemoryStore(),
    child_splitter=RecursiveCharacterTextSplitter(chunk_size=200, chunk_overlap=0),
    parent_splitter=RecursiveCharacterTextSplitter(chunk_size=1500, chunk_overlap=0),
)
retriever.add_documents(docs)

child_hits = retriever.vectorstore.similarity_search("refund for damaged items", k=2)
print("child chunk:", child_hits[0].page_content)

parents = retriever.invoke("refund for damaged items")
print(len(parents), "parent chunks returned")
print(parents[0].metadata["source"], len(parents[0].page_content), "characters")
```

### 7.2 Code explanation

- add_documents splits each document into parents then splits each parent into children. Children go into the vector store with the parent id in their metadata and parents go into the docstore.
- retriever.vectorstore.similarity_search shows the small child chunk that actually matched.
- retriever.invoke runs the same search then swaps each child for its parent and removes duplicates. The returned parents are up to 1500 characters long.
- InMemoryStore and InMemoryVectorStore lose everything when the process ends. In production use a persistent vector database and a persistent docstore.

### 7.3 Best coding practices

- Deduplicate parents when several matched children share the same parent and keep the order of the best child.
- Keep the child to parent mapping in sync when documents are updated. Delete old children and old parents together.
- Pick the parent size from the LLM context budget. A section of 1,000 to 3,000 characters is a common starting point.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain providing ParentDocumentRetriever and its more general base MultiVectorRetriever in langchain_classic.
- LlamaIndex offering HierarchicalNodeParser with AutoMergingRetriever which merges matched small nodes into their parent node.
- Any vector database with metadata support since all you need is a parent_id on each child.

### 8.2 Frameworks

LlamaIndex also has a small to big pattern called sentence window retrieval. It embeds single sentences and returns a window of neighbouring sentences instead of a fixed parent.

### 8.3 Tools

Evaluation tools can help measure whether returning parent context actually improves final answer quality for a given dataset.

### 8.4 When to use each

Use parent document retrieval when documents have a clear hierarchical structure and matched chunks alone often lack sufficient context.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Combines precise chunk-level matching with rich complete parent-level context.
- Resolves the common tension between small and large chunk sizes covered in an earlier module.

### 9.2 Drawbacks

- Requires maintaining a mapping between child chunks and their parent documents.
- Returned parent documents can sometimes be longer than necessary for a language model's context window.

### 9.3 Trade-offs

Parent document retrieval trades some added structural complexity for significantly better context completeness in the final results.

### 9.4 Common mistakes

- Not deduplicating parent documents when multiple chunks from the same parent match.
- Choosing parent documents so large they overwhelm the language model's context window.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice keeps parent documents reasonably sized balancing completeness against the language model's context window limits.

### 10.2 Optimization techniques

Use an intermediate level such as a section rather than a full document when full documents would be too large for context.

### 10.3 Performance recommendations

Test different chunk and parent size combinations against real evaluation questions to find the best balance.

---

## 11. Real Company Usage

### 11.1 LangChain

LangChain ships ParentDocumentRetriever and documents it as the way to balance small chunks for accurate embeddings with large chunks for context.

### 11.2 LlamaIndex

LlamaIndex documents auto merging retrieval and sentence window retrieval. Both are small to big retrieval patterns built on the same parent and child idea.

### 11.3 Anthropic

Anthropic's contextual retrieval write-up attacks the same lost context problem from the other side by adding context to each chunk before indexing. The next lesson covers it.

### 11.4 Vector databases

Vector databases such as Qdrant Weaviate and pgvector support metadata on each vector. That is all a parent_id lookup needs so no special database feature is required.

### 11.5 Document parsers

Parsers such as Unstructured and LlamaParse extract headings and sections from PDFs. That structure gives natural parents such as one section per heading.

### 11.6 Enterprise search

Enterprise documentation search over manuals and contracts is the most common use because answers depend on surrounding clauses and conditions.

### 11.7 Production architecture

A typical production RAG system for structured documents uses parent document retrieval to provide complete useful context for language model responses.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a parent document retrieval system over a small set of documents split into sections and chunks.

### 12.2 Step-by-step implementation

1. Split a small set of documents into sections then further split each section into small child chunks.
2. Build an index over the child chunks for precise search.
3. Implement lookup logic mapping matched chunks back to their parent sections.
4. Test with queries and confirm full parent sections are returned instead of raw chunks.

### 12.3 Production-ready approach

A production-ready approach carefully tunes both child chunk size and parent document size against real evaluation data and language model context limits.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is losing or breaking the child-to-parent mapping after documents get updated or re-chunked.

### 13.2 Debugging techniques

If parent documents look wrong or missing verify the child-to-parent mapping is being maintained correctly after every document update.

### 13.3 Monitoring

Monitor average returned context size ensuring it stays within reasonable limits for the language model's context window.

### 13.4 Logging

Log both matched child chunks and their resolved parent documents making retrieval behavior easier to debug.

### 13.5 Security

Ensure parent document lookups still respect the same access control rules as the original child chunk search.

### 13.6 Cost optimization

Deduplicate parent documents before passing them to a language model avoiding redundant tokens and unnecessary cost.

---

## 14. Summary

### 14.1 Key takeaways

- Parent document retrieval searches small chunks for precision but returns larger parent context for completeness.
- It resolves the common tension between small and large chunk sizes covered in an earlier module.
- It requires maintaining a reliable mapping between child chunks and their parent documents.

### 14.2 Important points to remember

- Deduplicate parent documents when multiple matched chunks share the same parent.
- Keep parent document size reasonable relative to the language model's context window.
- The next lesson covers contextual retrieval adding surrounding context to chunks before embedding.

### 14.3 Quick revision

Parent document retrieval searches small chunks for precise matching but returns their larger parent document or section for complete context resolving the classic chunk size trade-off. The next lesson covers contextual retrieval exploring how adding surrounding context to chunks before embedding can further improve retrieval quality.

