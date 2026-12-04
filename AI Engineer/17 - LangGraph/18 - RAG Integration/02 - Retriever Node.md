# Retriever Node

*AI Engineer › LangGraph › RAG Integration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/retriever-node

Vector Search covered the mechanism. A retriever node wires that mechanism into a LangGraph graph. It is simple. It follows Module 3's Simple Node pattern and calls a vector store search instead of any other computation.

This takes the mystery out of retrieval in LangGraph. A retriever node is not a special construct. It is a plain node that reads a query from state and writes the retrieved documents back to state. Every node you have built in this course has the same shape.

![A query in state a retriever node relevant documents added to state](../images/retriever-node/1786089793033-403824996.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A developer new to RAG expected LangGraph to need a special retrieval construct. In fact retrieval was an ordinary node that called retriever.invoke(query) and wrote the documents to state. Once she saw that she could test it like any function and add routing and loops around it with patterns she already knew.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Teams that do not see retrieval as an ordinary node tend to over-engineer it. They also skip the basics. They do not test retrieval on its own and they throw away source metadata. Later they cannot tell whether a bad answer came from bad retrieval or bad generation.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A retriever node is Module 3's Simple Node pattern applied to vector search. Keeping it a separate node makes retrieval easy to test and trace and reuse.

---

## 2. Core Concepts

### 2.1 A plain node reading a query writing results

A retriever node reads a query field from state and calls the search. Then it writes the results to another state field. The cleanest way to search is a retriever object. vector_store.as_retriever() returns a LangChain retriever which is a Runnable. You call retriever.invoke(query) and get back a list of Document objects. Because it is a Runnable its calls also show up in tracing tools such as LangSmith.

### 2.2 Choosing how many results to retrieve

The k value sets how many top matches come back. Too few and the answer may be missing. Too many and the prompt fills with loosely related text which raises cost and can confuse the model. Values from 3 to 5 are a common starting point. Tune k with real queries. Pass it as as_retriever(search_kwargs={"k": 3}).

### 2.3 Storing retrieved documents in state

Store the retrieved Document objects in state and not only their text. Each Document keeps its metadata such as source file and page number. Context Injection and Citation Generation later in this module need that metadata. This follows Module 2's state design principles. Keep data in state in the form later nodes need.

### 2.4 A vector store instantiated once reused

Module 7 taught you to create a model client once and reuse it. The same applies here. Build the vector store and the retriever once outside the node function. Rebuilding them on every call would reload or re-embed documents each time.

| State Field | Type | Role |
|---|---|---|
| query | str | The input the retriever node searches with |
| documents | list[Document] | The output the retriever node writes. Text plus metadata |

### 2.5 Relevance thresholds

Vector search always returns its top k results even when none is relevant. A retriever node can drop weak matches. Call similarity_search_with_score and keep only results above a minimum score. Some stores such as Chroma and FAISS also support as_retriever(search_type="similarity_score_threshold"). InMemoryVectorStore does not and raises NotImplementedError for that search type. So filtering scores yourself is the portable option. A next node can route on whether anything was found using Module 5's conditional routing.

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow building a retriever node**
> 
> - Build the vector store and the retriever once outside any node function.
> - Write a plain node that reads the query from state.
> - Call retriever.invoke(query) or similarity_search_with_score when you need scores.
> - Return the Document objects as a state update so metadata survives.

![A retriever node being just a plain node exactly Module 3's pattern](../images/retriever-node/1786089795085-809170749.png)

---

## 4. Architecture & System Design

### 4.1 Fitting naturally into a larger graph

Because a retriever node is a plain node it composes with every other pattern in this course. A conditional edge can skip generation when nothing was found. A loop can rewrite the query and retrieve again. Parallel retriever nodes can search two stores at once. Another design is agentic RAG. There the retriever is wrapped as a tool with create_retriever_tool from langchain_core.tools and the model decides when to call it. That fits chat agents where many messages need no retrieval at all.

---

## 5. Examples

### 5.1 A simple example

A one node graph with a retriever built by as_retriever. Documents keep their source and page metadata. A toy embedding class stands in for a real model so this runs offline.

```python
from typing import TypedDict
from langchain_core.documents import Document
from langchain_core.embeddings import Embeddings
from langchain_core.vectorstores import InMemoryVectorStore
from langgraph.graph import StateGraph, START, END

TOPICS = [{"vacation", "leave", "holiday", "holidays", "days", "off"},
          {"office", "open", "hours", "timings", "weekdays"},
          {"health", "insurance", "coverage", "medical"}]


class ToyEmbeddings(Embeddings):
    def embed_query(self, text: str) -> list[float]:
        words = {w.strip("?.,").lower() for w in text.split()}
        return [len(words & topic) + 0.01 for topic in TOPICS]

    def embed_documents(self, texts: list[str]) -> list[list[float]]:
        return [self.embed_query(t) for t in texts]


vector_store = InMemoryVectorStore(ToyEmbeddings())
vector_store.add_documents([
    Document("Employees get 20 days of paid vacation per year", metadata={"source": "hr_policy.pdf", "page": 3}),
    Document("The office is open from 9 AM to 6 PM on weekdays", metadata={"source": "office_guide.pdf", "page": 1}),
    Document("Health insurance coverage begins on the first day of employment", metadata={"source": "hr_policy.pdf", "page": 7}),
])
retriever = vector_store.as_retriever(search_kwargs={"k": 1})


class State(TypedDict):
    query: str
    documents: list[Document]


def retrieve(state: State) -> dict:
    return {"documents": retriever.invoke(state["query"])}


builder = StateGraph(State)
builder.add_node("retrieve", retrieve)
builder.add_edge(START, "retrieve")
builder.add_edge("retrieve", END)
graph = builder.compile()

result = graph.invoke({"query": "How many holidays do I get?", "documents": []})
for doc in result["documents"]:
    print(doc.page_content, "|", doc.metadata)

```

Output:

```text
Employees get 20 days of paid vacation per year | {'source': 'hr_policy.pdf', 'page': 3}
```

### 5.2 A slightly bigger example

A retriever node with a minimum score. The second question is about something the documents do not cover. Without the threshold it would return the closest documents anyway. With it the node returns nothing and sets found to False for the next node to route on.

```python
from langchain_core.documents import Document
from langchain_core.embeddings import Embeddings
from langchain_core.vectorstores import InMemoryVectorStore

TOPICS = [{"vacation", "leave", "holiday", "holidays", "days", "off"},
          {"office", "open", "hours", "timings", "weekdays"},
          {"health", "insurance", "coverage", "medical"}]


class ToyEmbeddings(Embeddings):
    def embed_query(self, text: str) -> list[float]:
        words = {w.strip("?.,").lower() for w in text.split()}
        return [len(words & topic) + 0.01 for topic in TOPICS]

    def embed_documents(self, texts: list[str]) -> list[list[float]]:
        return [self.embed_query(t) for t in texts]


vector_store = InMemoryVectorStore(ToyEmbeddings())
vector_store.add_documents([
    Document("Employees get 20 days of paid vacation per year", metadata={"source": "hr_policy.pdf"}),
    Document("The office is open from 9 AM to 6 PM on weekdays", metadata={"source": "office_guide.pdf"}),
    Document("Health insurance coverage begins on the first day of employment", metadata={"source": "hr_policy.pdf"}),
])
MIN_SCORE = 0.8


def retriever_node(state: dict) -> dict:
    scored = vector_store.similarity_search_with_score(state["query"], k=3)
    documents = [doc for doc, score in scored if score >= MIN_SCORE]
    return {"documents": documents, "found": bool(documents)}


for query in ["When does medical insurance start?", "Can I bring my dog to work?"]:
    update = retriever_node({"query": query})
    print(query, "->", [d.page_content for d in update["documents"]], "| found:", update["found"])

```

Output:

```text
When does medical insurance start? -> ['Health insurance coverage begins on the first day of employment'] | found: True
Can I bring my dog to work? -> [] | found: False
```

The threshold of 0.8 suits this toy embedding only. Real embedding models produce different score ranges so pick the threshold from your own test queries.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A customer support agent's retriever node searches the help centre for every incoming question and writes the top three articles to state with their URLs. A conditional edge sends questions with no good match to a human agent. The generation node answers only from the retrieved articles and links them.

---

## 6. Code Implementation

A retriever node feeding a generation node. This is the basic shape of a RAG pipeline. The generation prompt tells the model to answer only from the context and to say so when the answer is not there.

```python
from typing import TypedDict
from langchain_core.documents import Document
from langchain_core.vectorstores import InMemoryVectorStore
from langchain_openai import ChatOpenAI, OpenAIEmbeddings
from langgraph.graph import StateGraph, START, END

embeddings = OpenAIEmbeddings(model="text-embedding-3-small")
vector_store = InMemoryVectorStore(embeddings)
vector_store.add_documents([
    Document("Our refund policy allows returns within 30 days of purchase", metadata={"source": "refunds.md"}),
    Document("Shipping typically takes 3 to 5 business days", metadata={"source": "shipping.md"}),
    Document("We offer a 12-month warranty on all electronics", metadata={"source": "warranty.md"}),
])
retriever = vector_store.as_retriever(search_kwargs={"k": 2})
model = ChatOpenAI(model="gpt-4o-mini", temperature=0)


class State(TypedDict):
    query: str
    documents: list[Document]
    answer: str


def retriever_node(state: State) -> dict:
    return {"documents": retriever.invoke(state["query"])}


def generate_answer(state: State) -> dict:
    context = "\n".join(f"[{doc.metadata['source']}] {doc.page_content}" for doc in state["documents"])
    prompt = (
        "Answer the question using only this context. If the context does not contain the answer, say so.\n"
        f"Context:\n{context}\nQuestion: {state['query']}"
    )
    return {"answer": model.invoke(prompt).content}


builder = StateGraph(State)
builder.add_node("retriever_node", retriever_node)
builder.add_node("generate_answer", generate_answer)
builder.add_edge(START, "retriever_node")
builder.add_edge("retriever_node", "generate_answer")
builder.add_edge("generate_answer", END)

graph = builder.compile()
result = graph.invoke({"query": "How long is the warranty?", "documents": [], "answer": ""})
print("Sources:", [doc.metadata["source"] for doc in result["documents"]])
print(result["answer"])

```

This needs an OPENAI_API_KEY. The warranty document should be among the sources and the answer should say the warranty is 12 months. Sources are printed from metadata. That works only because the node stored full Document objects.

---

## 7. Libraries & Ecosystem

- Any LangChain vector store from the Vector Search topic and its as_retriever() method.
- similarity_search_with_score for score based filtering on any store.
- create_retriever_tool from langchain_core.tools for agentic RAG where the model decides when to search.
- Module 3's Simple Node pattern and Module 2's state design principles.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Composes with every LangGraph pattern because it is a plain node.
- Easy to test in isolation like any function.
- Separating retrieval from generation shows you which step caused a bad answer.

### 8.2 Limitations

- Retrieval quality is bounded by the embedding model and the vector store.
- A fixed k may return too little or too much context for a given query.
- Running retrieval for every message wastes time when many messages need no lookup. Agentic RAG with a retriever tool can help there.

### 8.3 Alternatives to consider

A retriever needs documents that are already indexed. Document Loading is the next topic in this module. It covers turning raw PDFs and web pages and text files into Document objects before indexing.

---

## 9. Best Practices

- Build the vector store and retriever once outside any node function as in Module 7's guidance.
- Store full Document objects in state so metadata reaches citation later.
- Choose k and any score threshold from real test queries.
- Test the retriever node on its own before wiring it into a full pipeline.

---

## 10. Real Company Usage

The LangGraph documentation's RAG tutorials use this exact shape. A retrieve step writes documents to state and a generate step reads them. Its agentic RAG tutorial wraps the retriever as a tool instead.

Teams commonly keep retrieval and generation in separate nodes. Each can then be tested and traced and swapped on its own. A team can for example replace the vector store without touching the prompt.

Retrieval evaluation is usually measured separately from answer quality. A common metric is recall at k which is how often the correct document appears in the top k results. A separate retriever node makes that easy to measure.

---

## 11. Hands-on Project

Here is a retriever node tested on its own with a small set of test questions. Each question has the document and page it should retrieve. This is a tiny version of the retrieval evaluation teams run before connecting a retriever to an LLM.

```python
from langchain_core.documents import Document
from langchain_core.vectorstores import InMemoryVectorStore
from langchain_openai import OpenAIEmbeddings

embeddings = OpenAIEmbeddings(model="text-embedding-3-small")
vector_store = InMemoryVectorStore(embeddings)
vector_store.add_documents([
    Document("Employees get 20 days of paid vacation per year", metadata={"source": "hr_policy.pdf", "page": 3}),
    Document("The office is open from 9 AM to 6 PM on weekdays", metadata={"source": "office_guide.pdf", "page": 1}),
    Document("Health insurance coverage begins on the first day of employment", metadata={"source": "hr_policy.pdf", "page": 7}),
])
retriever = vector_store.as_retriever(search_kwargs={"k": 1})


def retriever_node(state: dict) -> dict:
    return {"documents": retriever.invoke(state["query"])}


test_cases = {
    "When does my health coverage start?": "hr_policy.pdf p7",
    "What are the office timings?": "office_guide.pdf p1",
    "How many days of leave do I get?": "hr_policy.pdf p3",
}

passed = 0
for query, expected in test_cases.items():
    doc = retriever_node({"query": query})["documents"][0]
    got = f"{doc.metadata['source']} p{doc.metadata['page']}"
    passed += got == expected
    print(f"{'PASS' if got == expected else 'FAIL'}  {query} -> {got}")
print(f"{passed}/{len(test_cases)} retrieval tests passed")

```

Run this with an OPENAI_API_KEY set. With a real embedding model all three tests should pass and the last line should read 3/3 retrieval tests passed. When you add documents or change the embedding model rerun the same tests. A drop in the pass count shows a retrieval problem before any user sees a wrong answer.

---

## 12. Production Tips & Debugging

- Test the retriever node in isolation with known question and document pairs before integrating it.
- Log retrieved document sources and scores during development and in production.
- Tune k and the score threshold on real queries for your own collection.
- If answers are wrong check the retrieved documents first. Most RAG failures start at retrieval.

> **Common mistake**
> 
> Two mistakes are common. The first is overcomplicating retrieval with special machinery when a plain node is enough. The second is storing only page_content strings in state. That throws away the source metadata that citations need later.

---

## 13. Summary

A retriever node is Module 3's Simple Node pattern applied to vector search. It reads a query from state and writes Document objects back.

- Build the retriever once with as_retriever and call retriever.invoke inside the node.
- Keep full Document objects in state and filter weak matches with a score threshold.
- Test retrieval on its own with known question and document pairs.
- The next topic Document Loading covers turning raw files into documents ready for indexing.

