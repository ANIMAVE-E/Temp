# Citation Generation

*AI Engineer › LangGraph › RAG Integration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/citation-generation

Context Injection gave every retrieved chunk an id and asked the model to answer only from those chunks. Citation generation finishes the job. It shows the user which source and page each part of the answer came from so they can check it themselves instead of taking the model's word.

This is where the earlier topics pay off. The source and page metadata set during Document Loading was copied onto every chunk during Chunking. It now becomes a reference the user can open and verify.

![An answer tagged with its exact source a user able to verify where it came from](../images/citation-generation/1786090084129-154730869.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A legal research tool for a Delhi law firm gave confident answers about case law. Lawyers still had to search the full judgments by hand to check each claim so they stopped using it. The team added citations with the judgment name and paragraph number after every sentence. They also checked that each cited paragraph really contained the quoted words. Lawyers could now verify a claim in seconds and usage grew.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A grounded answer with no sources still asks the user to trust it blindly. A worse problem is a fake citation. If the system lists every retrieved document as a source even when the model used only one of them it looks trustworthy while being wrong. Citations must point to the chunks that actually support each claim.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Citations turn a RAG answer into something checkable. They also help you debug. When a cited chunk does not support the claim you know the problem is in generation and not in retrieval.

---

## 2. Core Concepts

### 2.1 Metadata carried through the pipeline

A citation is only as good as the metadata on the chunk. Document Loading sets fields such as source and page. Chunking copies them to every chunk and add_start_index can record the exact position. The retriever node must keep full Document objects in state and not only their text. If any step drops metadata there is nothing left to cite.

### 2.2 Asking the model to cite

Number the chunks in the prompt as in Context Injection. Then tell the model to add the id of the supporting chunk after each sentence such as [1] and to cite only chunks it used. Inline markers keep the reference next to the exact claim it supports. That is more useful than a list of sources at the end.

### 2.3 Mapping ids back to real sources

After the model replies a small node parses the markers with a regular expression and maps each id to the metadata of that chunk. It must ignore ids that do not exist because models sometimes cite a number that was never in the context. Only cited ids become citations. Listing every retrieved document as a source is a common mistake because retrieval returns chunks that the answer may not use.

### 2.4 Structured citations and quote checks

Free text markers can be missed or malformed. A stricter approach asks the model for a structured result with the answer and a list of citations where each citation has a source id and an exact quote. The next module Structured Output covers with_structured_output in depth. Exact quotes make verification simple. Code checks that each quote appears in the cited chunk and flags any that do not. Some providers also offer built in citations. Anthropic's Messages API can return citations that point to spans of documents you pass in.

| Pipeline Stage | Contribution to Citations |
|---|---|
| Document Loading | Sets source and page metadata |
| Chunking | Copies metadata to every chunk and can add start_index |
| Retriever Node | Keeps full Document objects in state |
| Context Injection | Numbers chunks so the model can reference them |
| Citation Generation | Parses cited ids and maps them to sources and verifies quotes |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Retrieve chunks and keep their metadata in state.
> - Number the chunks in the prompt and ask for an id after each sentence.
> - Parse the ids from the answer and drop ids that are out of range.
> - Map each valid id to its source and page.
> - Optionally ask for exact quotes and check each quote against its chunk.

![Document metadata carried through chunking attached to the final citation](../images/citation-generation/1786090086288-678090781.png)

---

## 4. Architecture & System Design

### 4.1 A separate citation node

Put citation handling in its own node after generation. It reads the answer and the documents from state and writes a citations list. Keeping it separate means it can be unit tested with fixed answers and no model calls. It can also feed a conditional edge. When an answer has no valid citations the graph can retry generation once or return a safe fallback instead of an unsupported answer.

Store citations as structured data such as id and source and page and not as a formatted string. The user interface can then render them as links that open the document at the right page.

---

## 5. Examples

### 5.1 A simple example

Parsing inline citation markers from an answer and mapping them back to metadata. The answer cites [4] which does not exist so it is reported as invalid.

```python
import re
from langchain_core.documents import Document

retrieved = [
    Document("Returns are accepted within 30 days of purchase", metadata={"source": "policy.pdf", "page": 2}),
    Document("Refunds are processed within 5 to 7 business days", metadata={"source": "policy.pdf", "page": 3}),
    Document("Shipping is free on orders above 500 rupees", metadata={"source": "shipping.pdf", "page": 1}),
]
answer = "You can return an item within 30 days [1] and the refund takes 5 to 7 business days [2][4]."


def extract_citations(text: str, docs: list[Document]) -> tuple[list[dict], list[int]]:
    cited = sorted({int(n) for n in re.findall(r"\[(\d+)\]", text)})
    valid = [n for n in cited if 1 <= n <= len(docs)]
    invalid = [n for n in cited if n not in valid]
    sources = [{"id": n, **docs[n - 1].metadata} for n in valid]
    return sources, invalid


sources, invalid = extract_citations(answer, retrieved)
for s in sources:
    print(f"[{s['id']}] {s['source']} page {s['page']}")
print("Invalid citation ids:", invalid)
```

Output:

```text
[1] policy.pdf page 2
[2] policy.pdf page 3
Invalid citation ids: [4]
```

Only documents 1 and 2 are cited. The shipping document was retrieved but not used so it does not appear as a source.

### 5.2 A slightly bigger example

Structured citations with quote checks. The model reply is a fixed JSON string here so the example runs offline. In a real system it would come from with_structured_output. One quote is real and one is invented.

```python
from pydantic import BaseModel, Field


class Citation(BaseModel):
    source_id: int = Field(description="The id of the document that supports the claim")
    quote: str = Field(description="The exact words copied from that document")


class CitedAnswer(BaseModel):
    answer: str
    citations: list[Citation]


chunks = {
    1: "Returns are accepted within 30 days of purchase",
    2: "Refunds are processed within 5 to 7 business days",
}

model_reply = """{"answer": "Refunds take 5 to 7 business days and returns are free.",
 "citations": [{"source_id": 2, "quote": "processed within 5 to 7 business days"},
               {"source_id": 1, "quote": "returns are always free"}]}"""

result = CitedAnswer.model_validate_json(model_reply)
for c in result.citations:
    supported = c.quote.lower() in chunks.get(c.source_id, "").lower()
    print(f"[{c.source_id}] {c.quote!r} -> {'verified' if supported else 'NOT FOUND in source'}")
```

Output:

```text
[2] 'processed within 5 to 7 business days' -> verified
[1] 'returns are always free' -> NOT FOUND in source
```

The second claim says returns are free but no document says so. The quote check catches it. Your app can remove that sentence or show a warning or retry generation.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A compliance assistant at a bank answers questions about RBI circulars. Each chunk carries the circular number and paragraph. Every sentence in an answer must cite a chunk and every citation must include a quote that is found in that chunk. Answers that fail the check are not shown. The officer gets a message to read the linked circulars directly.

---

## 6. Code Implementation

A RAG graph with retrieve and generate and attach_citations nodes. The prompt asks for an id after each sentence and the last node maps only the cited ids back to their sources.

```python
import re
from typing import TypedDict
from langchain_core.documents import Document
from langchain_core.prompts import ChatPromptTemplate
from langchain_core.vectorstores import InMemoryVectorStore
from langchain_openai import ChatOpenAI, OpenAIEmbeddings
from langgraph.graph import StateGraph, START, END

embeddings = OpenAIEmbeddings(model="text-embedding-3-small")
vector_store = InMemoryVectorStore(embeddings)
vector_store.add_documents([
    Document("Returns are accepted within 30 days of purchase", metadata={"source": "policy.pdf", "page": 2}),
    Document("Refunds are processed within 5 to 7 business days", metadata={"source": "policy.pdf", "page": 3}),
    Document("Shipping is free on orders above 500 rupees", metadata={"source": "shipping.pdf", "page": 1}),
])
retriever = vector_store.as_retriever(search_kwargs={"k": 2})
model = ChatOpenAI(model="gpt-4o-mini", temperature=0)

prompt = ChatPromptTemplate.from_messages([
    ("system",
     "Answer using only the numbered documents. After every sentence add the id of the "
     "document that supports it in square brackets such as [1]. Do not cite documents you did not use. "
     "If the documents do not contain the answer reply exactly: I don't have that information."),
    ("human", "{context}\n\nQuestion: {question}"),
])


class State(TypedDict):
    query: str
    documents: list[Document]
    answer: str
    citations: list[dict]


def retrieve(state: State) -> dict:
    return {"documents": retriever.invoke(state["query"])}


def generate(state: State) -> dict:
    context = "\n".join(f"[{i}] {doc.page_content}" for i, doc in enumerate(state["documents"], start=1))
    messages = prompt.invoke({"context": context, "question": state["query"]})
    return {"answer": model.invoke(messages).content}


def attach_citations(state: State) -> dict:
    docs = state["documents"]
    cited = sorted({int(n) for n in re.findall(r"\[(\d+)\]", state["answer"])})
    return {"citations": [{"id": n, **docs[n - 1].metadata} for n in cited if 1 <= n <= len(docs)]}


builder = StateGraph(State)
builder.add_node("retrieve", retrieve)
builder.add_node("generate", generate)
builder.add_node("attach_citations", attach_citations)
builder.add_edge(START, "retrieve")
builder.add_edge("retrieve", "generate")
builder.add_edge("generate", "attach_citations")
builder.add_edge("attach_citations", END)
graph = builder.compile()

result = graph.invoke({"query": "How long until I get my refund?", "documents": [], "answer": "", "citations": []})
print(result["answer"])
for c in result["citations"]:
    print(f"[{c['id']}] {c['source']} page {c['page']}")
```

This needs an OPENAI_API_KEY. The answer should mention 5 to 7 business days followed by a marker and the citation line should point to policy.pdf page 3. The graph and the parsing were tested offline with a fake model that also cited an invalid id which was dropped.

---

## 7. Libraries & Ecosystem

- Document metadata from Document Loading and Chunking.
- Python's re module for parsing inline markers such as [1].
- Pydantic models with with_structured_output for citations as data. The next module covers this in depth.
- Anthropic's citations feature which returns spans of supplied documents with the answer.
- LangGraph nodes and conditional edges for a separate citation step with a retry path.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Users can verify claims directly against the source.
- Quote checks catch claims that no document supports.
- Citations help debugging by showing which chunk each claim came from.

### 8.2 Limitations

- A model can cite a chunk that does not really support the sentence. Only a quote check or a review catches that.
- Exact quote matching fails on small wording changes so you may need normalised or fuzzy matching.
- Citations depend completely on metadata quality from earlier steps.
- Asking for citations adds output tokens and some latency.

### 8.3 Alternatives to consider

Some teams show the retrieved passages next to the answer instead of inline citations. That is simpler but leaves the matching to the user. Hybrid Search is the final topic in this module. It improves which chunks are retrieved in the first place by combining vector search with keyword search.

---

## 9. Best Practices

- Keep full Document objects with metadata in state from retrieval to the end.
- Ask for a citation after each sentence and not one list at the end.
- Show only the sources the model cited and drop ids that are out of range.
- Ask for exact quotes when accuracy matters and verify them in code.
- Render citations as links that open the source at the right page.

---

## 10. Real Company Usage

Perplexity shows numbered inline citations linked to web sources in its answers. Microsoft Copilot and Google's AI Overviews also show the sources behind generated answers. Users now expect answers from search style assistants to carry visible sources.

Anthropic added a citations feature to its API that returns the exact passages of supplied documents behind each part of a response. OpenAI's file search tool returns file citation annotations in a similar way. Both show that providers treat citations as a core RAG feature.

LangChain's documentation has a guide on returning citations from a RAG app. It covers both tool calling with source ids and quotes and simple prompting with inline markers which are the two patterns used in this lesson.

---

## 11. Hands-on Project

Here is a citation pipeline that uses structured output. The model returns an answer plus a list of source ids and exact quotes. Code then checks each quote against the cited chunk before showing the source.

```python
from langchain_core.documents import Document
from langchain_core.vectorstores import InMemoryVectorStore
from langchain_openai import ChatOpenAI, OpenAIEmbeddings
from pydantic import BaseModel, Field


class Citation(BaseModel):
    source_id: int = Field(description="The id of the document that supports the claim")
    quote: str = Field(description="A short exact quote copied word for word from that document")


class CitedAnswer(BaseModel):
    answer: str = Field(description="The answer to the question using only the documents")
    citations: list[Citation] = Field(description="One citation for each claim in the answer")


embeddings = OpenAIEmbeddings(model="text-embedding-3-small")
vector_store = InMemoryVectorStore(embeddings)
vector_store.add_documents([
    Document("New employees complete onboarding within their first week", metadata={"source": "onboarding.pdf", "page": 1}),
    Document("All new hires must complete a background check before their start date", metadata={"source": "hr_policy.pdf", "page": 4}),
    Document("Laptops are issued by IT on the first day", metadata={"source": "it_guide.pdf", "page": 2}),
])
structured_model = ChatOpenAI(model="gpt-4o-mini", temperature=0).with_structured_output(CitedAnswer)


def answer_with_citations(question: str) -> None:
    docs = vector_store.similarity_search(question, k=3)
    context = "\n".join(f"[{i}] {d.page_content}" for i, d in enumerate(docs, start=1))
    result = structured_model.invoke(
        "Answer using only these documents. Cite the id and an exact quote for each claim.\n\n"
        f"{context}\n\nQuestion: {question}"
    )
    print("Answer:", result.answer)
    for c in result.citations:
        if not 1 <= c.source_id <= len(docs):
            print(f"  [{c.source_id}] invalid id")
            continue
        doc = docs[c.source_id - 1]
        status = "verified" if c.quote.lower() in doc.page_content.lower() else "quote not found"
        print(f"  [{c.source_id}] {doc.metadata['source']} page {doc.metadata['page']}: {status}")


answer_with_citations("What do new employees need to do before starting?")
```

Run this with an OPENAI_API_KEY set. The answer should mention the background check and cite hr_policy.pdf page 4 as verified. It may also cite the onboarding document. If any line shows quote not found the model paraphrased or invented text. In production you would hide that claim or retry. This code was compile checked and the quote check logic is the same as the offline example in 5.2.

---

## 12. Production Tips & Debugging

- Track the share of answers with at least one valid citation and alert when it drops.
- Log invalid ids and failed quote checks. A rise usually means a prompt or model change broke citing.
- Spot check a sample of citations by hand each week. Automated checks miss citations that are real but irrelevant.
- Check for missing metadata at indexing time so citations never fail silently later.

> **Common mistake**
> 
> Showing every retrieved document as a source. Retrieval returns several chunks and the answer may use only one of them. Listing all of them looks thorough but sends users to documents that do not support the answer. Show only the ids the model actually cited and verify them.

---

## 13. Summary

Citation generation tells users which source and page support each part of an answer so they can verify it.

- It depends on metadata kept from Document Loading through Chunking and retrieval.
- Ask for inline ids and map only the cited ids back to sources.
- Structured citations with exact quotes let code verify each claim.
- The final topic in this module Hybrid Search combines vector search with keyword matching for better retrieval.

