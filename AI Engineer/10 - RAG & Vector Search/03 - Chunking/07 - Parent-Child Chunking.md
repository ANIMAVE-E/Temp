# Parent-Child Chunking

*AI Engineer › RAG & Vector Search › Chunking* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/parent-child-chunking

The previous lesson covered sentence chunking splitting cleanly at sentence boundaries. This lesson covers parent-child chunking a technique that searches small precise chunks but returns their larger surrounding context.

![A small child chunk used for retrieval linked back to its larger parent chunk for full context](../images/parent-child-chunking/1785844685265-173688908.png)

*This is exactly what parent child chunking does: it retrieves precisely using small chunks while still having full context available through the parent.*

---

## 1. Introduction

### 1.1 What is it?

Parent-child chunking splits each document twice. Large parent chunks such as a section or 1,000 tokens hold the context. Each parent is split again into small child chunks such as one sentence or 200 tokens. Only the children are embedded and searched. When a child matches a query the system returns its parent to the language model. This idea is also called small to big retrieval.

### 1.2 Why does it exist?

Parent-child chunking exists because small chunks match queries precisely but lack context while large chunks provide context but match less precisely and this technique gets both benefits at once.

### 1.3 Why should you learn it?

Parent-child chunking solves a genuine tension in chunk size choice making it a valuable widely used technique for improving both precision and context together.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Finding a specific quote in a book using its index then reading the entire surrounding page rather than just the isolated sentence gives a much fuller understanding. Parent-child chunking gives a RAG system this same combination precise finding and full context.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team finds that small chunks match queries well but the language model still lacks enough surrounding context to answer fully. Parent-child chunking solves this by returning the larger parent section once a precise small match is found.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without parent-child chunking teams are stuck choosing between precise but context-poor small chunks or context-rich but imprecise large chunks.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Child chunk | A small precise chunk that is embedded and used for matching a query |
| Parent chunk | The larger surrounding section a child chunk belongs to |
| Chunk linking | The parent_id stored with every child that connects it to its parent |
| Docstore | A plain key value store that holds parent text by id. Parents are not embedded |
| Parent deduplication | Returning a parent only once when several of its children match |

### 3.2 Fundamental principles

A parent chunk a full section is large. It contains child chunk 1 child chunk 2 and child chunk 3 each small and precise linked back to that same parent.

![A parent chunk being a full large section containing child chunk 1 child chunk 2 and child chunk 3 each small and precise](../images/parent-child-chunking/1785786929536-692794648.png)

*This two-level structure small children linked to a larger parent is exactly what defines parent-child chunking.*

### 3.3 Important components

- Small child chunks used specifically for precise embedding and search.
- Larger parent chunks providing the fuller context returned to the language model.
- A linking structure mapping every child chunk back to its correct parent.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Split a document into larger parent chunks capturing broader context.
> - Split each parent chunk further into smaller child chunks.
> - Embed and index only the small child chunks for precise search.
> - When a child chunk matches a query return its larger parent chunk to the language model instead.

### 4.2 Internal processing

A user query searches the small precise child chunks. Once the best matching child is found its larger parent chunk gets returned instead giving the model the full surrounding context.

![A user query searching small precise child chunks finding the best matching child and returning its larger parent chunk to give the model full surrounding context](../images/parent-child-chunking/1785786931022-998868445.png)

*This search-small-return-big pattern is exactly the mechanism that makes parent-child chunking so effective.*

### 4.3 Data flow

A query flows into the child-level search index and once a match is found the corresponding parent chunk flows out as the actual context passed to the language model.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Small chunks alone give precise matching but limited context. Large chunks alone give full context but diluted matching. Parent-child chunking gives precise matching and full context together.

![Small chunks alone giving precise matching but limited context large chunks alone giving full context but diluted matching and parent-child chunking giving both precise matching and full context](../images/parent-child-chunking/1785786932643-834635092.png)

*This combined benefit is exactly why parent-child chunking resolves the tension that a single chunk size alone cannot.*

### 5.2 Component interaction

- Parent-child chunking often uses sentence chunking from the previous lesson or recursive chunking to make its small child chunks.
- It needs a vector store for child embeddings and a separate docstore for parent text. Vector databases are covered in a later module.
- Hierarchical chunking in the next lesson extends this two level idea to three or more levels such as document then section then paragraph.

### 5.3 Scalability considerations

Parent-child chunking requires storing both child embeddings for search and parent text for context adding some storage overhead compared to a single-level approach.

![A vector database storing child embeddings for search and parent text for context](../images/parent-child-chunking/1785786934143-351487571.png)

*This dual storage requirement is exactly the practical cost of gaining both precision and context together.*

### 5.4 Where it fits in production

Production RAG systems commonly use parent-child chunking specifically when both precise matching and rich surrounding context matter for answer quality.

---

## 6. Examples

### 6.1 Beginner example

Build parents from paragraphs and children from sentences. Search the children with BM25 and return the parent of each match. The question asks about a receipt so the best child is one sentence but the reader gets the whole refund paragraph.

```python
import re
from rank_bm25 import BM25Okapi

document = """Refunds are paid within 5 business days. A receipt is required. Refunds for cash orders go to your bank account.

Orders above Rs 499 ship free. Metro orders arrive in two days. Remote pin codes take up to a week.

Support is open from 9 am to 9 pm. WhatsApp is the fastest channel. Email replies take one day."""

def build_index(text):
    parents, children = {}, []
    for p_num, paragraph in enumerate(text.split("\n\n")):
        parent_id = f"parent_{p_num}"
        parents[parent_id] = paragraph.strip()
        for sentence in re.split(r"(?<=[.!?])\s+", paragraph.strip()):
            children.append({"text": sentence, "parent_id": parent_id})
    return parents, children

def tokenize(s):
    return re.findall(r"[a-z0-9]+", s.lower())

def retrieve(query, parents, children, k=2):
    bm25 = BM25Okapi([tokenize(c["text"]) for c in children])
    scores = bm25.get_scores(tokenize(query))
    ranked = sorted(range(len(children)), key=lambda i: scores[i], reverse=True)
    results = []
    for i in ranked[:k]:
        parent_id = children[i]["parent_id"]
        if parent_id not in [r["parent_id"] for r in results]:
            results.append({"parent_id": parent_id,
                            "matched_child": children[i]["text"],
                            "context": parents[parent_id]})
    return results

parents, children = build_index(document)
print(len(parents), "parents and", len(children), "children")
for hit in retrieve("is a receipt needed for refunds", parents, children):
    print("matched :", hit["matched_child"])
    print("returned:", hit["context"])

# Output:
# 3 parents and 9 children
# matched : A receipt is required.
# returned: Refunds are paid within 5 business days. A receipt is required. Refunds for cash orders go to your bank account.
```

The top two children both came from parent_0 so the parent is returned only once. Without that deduplication the same paragraph would be pasted into the prompt twice.

### 6.2 Intermediate example

Use LangChain's ParentDocumentRetriever. In LangChain 1.x it lives in the langchain-classic package. This version uses an in memory vector store and a fake embedding so it runs offline. Swap in a real embedding model and vector database for real search.

```python
from langchain_classic.retrievers import ParentDocumentRetriever
from langchain_core.documents import Document
from langchain_core.embeddings import DeterministicFakeEmbedding
from langchain_core.stores import InMemoryStore
from langchain_core.vectorstores import InMemoryVectorStore
from langchain_text_splitters import RecursiveCharacterTextSplitter

docs = [Document(page_content=(
    "Refunds are paid within 5 business days. A receipt is required. "
    "Refunds for cash orders go to your bank account. Orders above Rs 499 ship free. "
    "Metro orders arrive in two days. Remote pin codes take up to a week."
), metadata={"source": "policy.txt"})]

retriever = ParentDocumentRetriever(
    vectorstore=InMemoryVectorStore(DeterministicFakeEmbedding(size=64)),
    docstore=InMemoryStore(),
    parent_splitter=RecursiveCharacterTextSplitter(chunk_size=130, chunk_overlap=0),
    child_splitter=RecursiveCharacterTextSplitter(chunk_size=45, chunk_overlap=0),
)
retriever.add_documents(docs)

print("parents in docstore:", len(list(retriever.docstore.yield_keys())))
print("children in vector store:", len(retriever.vectorstore.store))
result = retriever.invoke("is a receipt needed")
print("documents returned:", len(result), "| each is a full parent:", all(len(d.page_content) > 45 for d in result))

# Output:
# parents in docstore: 2
# children in vector store: 5
# documents returned: 2 | each is a full parent: True
```

add_documents split the text into 2 parents and 5 children. Only the 5 children went into the vector store. invoke searched the children and returned whole parents from the docstore.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A legal research tool indexes Supreme Court judgments. Each paragraph of a judgment is a parent and each sentence is a child. A lawyer asks about the test for anticipatory bail. The best match is one sentence that names the test but the reasoning sits in the sentences around it. Returning the full paragraph gives the model that reasoning and the paragraph number for the citation.

---

## 7. Code Implementation

### 7.1 Complete implementation

The full pipeline is in 6.1. It splits parents and children and keeps a parent_id on every child and searches only the children. The smaller sketch below shows just the data structure. Here the match is picked by hand so you can see the lookup on its own.

```python
def create_parent_child_chunks(paragraph, sentences):
    parent_id = "parent_1"
    parent_store = {parent_id: paragraph}
    child_chunks = [{"text": s, "parent_id": parent_id} for s in sentences]
    return parent_store, child_chunks

paragraph = "Refunds take 5 days. A receipt is required. Contact support for help."
sentences = ["Refunds take 5 days.", "A receipt is required.", "Contact support for help."]

parent_store, child_chunks = create_parent_child_chunks(paragraph, sentences)
matched_child = child_chunks[0]
print("Returned parent context:", parent_store[matched_child["parent_id"]])

# Output:
# Returned parent context: Refunds take 5 days. A receipt is required. Contact support for help.
```

### 7.2 Code explanation

- Each child chunk stores a parent_id that links it back to the larger context.
- parent_store is a normal dictionary. In production it is a key value store such as Redis or a database table because parents are never embedded.
- matched_child is chosen by hand here. In 6.1 a BM25 search over the children picks it and in production a vector search does.
- When a child matches the code looks up parent_store[parent_id] and returns the full paragraph.

### 7.3 Best coding practices

- Keep the parent-child link explicit and reliable since losing this connection defeats the whole purpose of the technique.
- Choose parent and child sizes deliberately based on how much precision versus context the application actually needs.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain ParentDocumentRetriever. In LangChain 1.x import it from langchain_classic.retrievers. It takes a vectorstore and a docstore and a child_splitter and an optional parent_splitter.
- LlamaIndex small to big retrieval with HierarchicalNodeParser and AutoMergingRetriever and the related SentenceWindowNodeParser which stores a window of nearby sentences with each sentence.
- Amazon Bedrock Knowledge Bases hierarchical chunking which takes a parent and a child token size and swaps matched children for their parents.
- Dify which has a parent child chunk mode in its knowledge base settings.

### 8.2 Frameworks

Many advanced RAG frameworks provide parent-child chunking as a standard ready-to-use retrieval pattern.

### 8.3 Tools

Chunk relationship visualization tools help inspect and verify the linking between child and parent chunks.

### 8.4 When to use each

Use parent-child chunking when both precise matching and rich context genuinely matter for answer quality.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Combines precise matching with rich complete surrounding context.
- Resolves the core tension between small and large chunk sizes.

### 9.2 Drawbacks

- Requires storing and maintaining both child and parent chunk data.
- Adds some implementation complexity compared to a single-level chunking approach.

### 9.3 Trade-offs

Parent-child chunking trades some added storage and implementation complexity for the significant benefit of precise matching combined with full context.

### 9.4 Common mistakes

- Losing the link between a child chunk and its parent breaking the whole retrieval pattern.
- Choosing parent chunks so large that returned context becomes excessive and unfocused.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses parent-child chunking specifically for content where both precise matching and complete context genuinely matter.

### 10.2 Optimization techniques

Choose child chunk size for precision and parent chunk size for sufficient but not excessive context tuning both independently.

### 10.3 Performance recommendations

Test retrieval quality directly against realistic queries confirming that returned parent context actually improves final answer quality.

---

## 11. Real Company Usage

### 11.1 Amazon

Amazon Bedrock Knowledge Bases offer hierarchical chunking. You set a parent token size and a child token size. Search runs on the children and the response returns the broader parent chunks.

### 11.2 Microsoft

Azure AI Search index projections store each chunk as its own search document with a key that points back to the parent document. Results can then be joined to the full parent.

### 11.3 LangChain

ParentDocumentRetriever made the pattern popular in open source RAG. It keeps child embeddings in a vector store and full parents in a separate docstore.

### 11.4 LlamaIndex

LlamaIndex documents small to big retrieval and sentence window retrieval as standard advanced RAG patterns with ready made node parsers and retrievers.

### 11.5 Production architecture

A typical production system indexes small child chunks in the vector database and keeps parents in a key value store. At query time it deduplicates parents and trims them to fit the prompt budget.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a parent-child chunking pipeline and test how much more context a query returns compared to child-only retrieval.

### 12.2 Step-by-step implementation

1. Split a document into parent chunks like paragraphs.
2. Split each parent further into child chunks like sentences.
3. Search only the child chunks for a given query.
4. Return and compare the matched child alone versus its full parent chunk.

### 12.3 Production-ready approach

A production-ready approach maintains reliable child-to-parent links and validates that returned parent context genuinely improves generated answers.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is a broken or missing child-to-parent link causing the system to fail to retrieve the correct surrounding context.

### 13.2 Debugging techniques

If returned context seems wrong or missing verify the child-to-parent mapping is intact and correctly maintained.

### 13.3 Monitoring

Monitor how often child matches successfully resolve to a valid parent chunk catching any broken links early.

### 13.4 Logging

Log both the matched child chunk and its resolved parent chunk for each retrieval supporting easier debugging.

### 13.5 Security

Ensure parent chunks inherit the same access control metadata as their child chunks preventing unintended access to broader context.

### 13.6 Cost optimization

Only embed and index the small child chunks storing parent chunks as plain text keeping vector storage costs manageable.

---

## 14. Summary

### 14.1 Key takeaways

- Parent-child chunking searches small precise child chunks but returns their larger parent chunks.
- It combines the precision of small chunks with the context of large chunks.
- It requires maintaining a reliable link between each child and its parent.

### 14.2 Important points to remember

- Only child chunks typically need to be embedded and indexed for search.
- Parent chunk size should provide sufficient but not excessive context.
- The next lesson covers hierarchical chunking organizing chunks across multiple levels.

### 14.3 Quick revision

Parent-child chunking searches small precise child chunks for matching but returns their larger parent chunks to provide the language model with fuller surrounding context. The next lesson covers hierarchical chunking that extends this same idea across multiple organizational levels rather than just two.

