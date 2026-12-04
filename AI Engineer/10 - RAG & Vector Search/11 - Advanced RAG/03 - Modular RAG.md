# Modular RAG

*AI Engineer › RAG & Vector Search › Advanced RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/modular-rag

The previous lesson covered advanced RAG adding refinement steps around the basic pattern. This lesson covers modular RAG treating each of these refinement steps as a flexible swappable module rather than a fixed sequence.

![Retrieval re-ranking and generation as interchangeable mix and match modules as in modular RAG](../images/modular-rag/1785845209512-312321337.png)

*This is exactly what modular RAG does: it treats each stage as a swappable module rather than a fixed pipeline.*

---

## 1. Introduction

### 1.1 What is it?

Modular RAG treats each pipeline stage such as retrieval re-ranking and generation as an independent swappable module rather than a fixed sequence.

The term comes from the 2023 RAG survey by Gao and others and a 2024 follow up paper by Gao and others called Modular RAG: Transforming RAG Systems into LEGO-like Reconfigurable Frameworks. They make two points. First the stages of advanced RAG become separate modules with clear inputs and outputs. Second the flow between modules no longer has to be a straight line. A router can send a question down different paths. A loop can retrieve again when the first results are weak. Branches can run several retrievals in parallel and fuse the results. Many of the patterns in the rest of this module such as corrective RAG and self RAG and adaptive RAG are modular RAG flows.

### 1.2 Why does it exist?

Modular RAG exists because a fixed advanced RAG pipeline can be hard to experiment with or adapt for different query types and modularity solves this rigidity.

Modular RAG exists because a fixed advanced RAG pipeline can be hard to experiment with or adapt for different query types. A greeting does not need retrieval at all. An order status question needs a database lookup and not a document search. A policy question needs the full retrieve and re-rank path. Forcing all three through the same chain wastes money and gives worse answers.

### 1.3 Why should you learn it?

Modular RAG reflects how many production systems are actually engineered enabling easier experimentation testing and adaptation over time.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Building furniture from modular interchangeable parts lets you swap one component like a shelf without rebuilding the entire piece. Modular RAG applies this same interchangeable-parts idea to a retrieval pipeline.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants to test a new re-ranking model without rewriting their entire RAG pipeline from scratch. Modular RAG solves this by letting them swap just the re-ranker module while keeping everything else unchanged.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without modular RAG experimenting with different techniques at each stage would require rebuilding much of the pipeline every time slowing down iteration and improvement.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Modular RAG | A RAG architecture treating each pipeline stage as an independent swappable module |
| Module | A single self-contained pipeline stage such as retrieval or re-ranking |
| Interface | The agreed inputs and outputs of a module such as a query in and a list of hits out |
| Routing | Directing different query types to different module configurations |
| Flow pattern | The shape of the path through modules such as linear or conditional or branching or looping |
| Configuration | The choice of modules and settings that make up one version of the pipeline |

### 3.2 Fundamental principles

A modular RAG pipeline includes a swappable retriever module a swappable re-ranker module and a swappable generator module each independently replaceable.

![A modular RAG pipeline including a swappable retriever module swappable re-ranker module and swappable generator module](../images/modular-rag/1785794109635-301994438.png)

*This independence between modules is exactly what defines modular RAG allowing each part to change without affecting the others.*

### 3.3 Important components

- Independent modules for each pipeline stage such as query rewriting and retrieval and re-ranking and generation.
- A well-defined interface between modules letting them be swapped without breaking the overall pipeline.
- Optional routing logic directing different queries to different module configurations.
- Optional control flow such as a loop that retrieves again or a check that decides whether retrieval is needed at all.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define a clear interface for each pipeline stage such as retrieval re-ranking and generation.
> - Implement each stage as an independent module conforming to this interface.
> - Assemble a pipeline by combining specific module implementations.
> - Swap individual modules freely for experimentation or different use cases without changing the rest of the pipeline.

### 4.2 Internal processing

A fixed pipeline is hard to change or experiment with. A modular pipeline is easy to swap or reconfigure at each stage.

![A fixed pipeline being hard to change or experiment with and a modular pipeline being easy to swap or reconfigure](../images/modular-rag/1785794111188-13914797.png)

*This flexibility difference is exactly the practical advantage modular RAG offers over the more rigid advanced RAG pattern covered in the previous lesson.*

### 4.3 Data flow

A detected query type can route to a different module combination. In practice the router is often a small classifier or a cheap LLM call that returns one label such as order_lookup or policy_question or chit_chat. Each label maps to a configured path.

![A detected query type routing to a different module combination producing a tailored pipeline per query type](../images/modular-rag/1785794112654-306750775.png)

*This routing capability is one of the most powerful benefits of modular RAG letting different query types get handled by the most appropriate configuration.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Modularity makes it easy to A/B test modules such as comparing Version 1 of a re-ranker against Version 2 without disrupting the rest of the pipeline.

![A/B testing modules with Version 1 of re-ranker and Version 2 of re-ranker](../images/modular-rag/1785794114171-321541562.png)

*This kind of controlled experimentation is significantly easier in a modular architecture than in a fixed monolithic pipeline.*

### 5.2 Component interaction

- Modular RAG reorganizes the components covered in advanced RAG the previous lesson into independently swappable pieces.
- It supports routing logic that can direct different queries to different retrieval or generation strategies.
- Corrective RAG covered in the next lesson is a modular flow. It adds an evaluator module that grades retrieved chunks and triggers a different path such as a web search when they are poor.

### 5.3 Scalability considerations

Modularity itself adds almost no runtime overhead since it is a way of organising code. Routing usually saves cost at scale because cheap questions skip expensive stages. The router itself adds a small delay so keep it fast.

### 5.4 Where it fits in production

Modular RAG fits well in production systems that need to evolve over time supporting experimentation and gradual improvement without major rewrites.

---

## 6. Examples

### 6.1 Beginner example

Here is an advanced pipeline refactored into modules. Each stage is a class with one method and a Protocol from the typing module describes the interface. Two pipeline versions are built from different parts without changing the pipeline code. The generator is a simple extractive stand-in so the code runs without an API key.

```python
from dataclasses import dataclass
from typing import Protocol

from rank_bm25 import BM25Okapi
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

CHUNKS = [
    "Refunds for UPI payments reach the customer in 3 to 5 working days.",
    "Card refunds can take up to 7 working days after pickup.",
    "Electronics can be returned within 7 days of delivery.",
    "Clothes and shoes can be returned within 30 days of delivery.",
    "Cash on delivery orders are refunded to the wallet within 24 hours.",
]


@dataclass
class Hit:
    doc_id: int
    text: str
    score: float


class Retriever(Protocol):
    def retrieve(self, query: str, k: int) -> list[Hit]: ...


class Reranker(Protocol):
    def rerank(self, query: str, hits: list[Hit], k: int) -> list[Hit]: ...


class Generator(Protocol):
    def generate(self, query: str, hits: list[Hit]) -> str: ...


class KeywordRetriever:
    def __init__(self, chunks):
        self.chunks = chunks
        self.bm25 = BM25Okapi([c.lower().split() for c in chunks])

    def retrieve(self, query, k):
        scores = self.bm25.get_scores(query.lower().split())
        best = sorted(range(len(self.chunks)), key=lambda i: -scores[i])[:k]
        return [Hit(i, self.chunks[i], round(float(scores[i]), 2)) for i in best]


class VectorRetriever:
    def __init__(self, chunks):
        self.chunks = chunks
        self.vectorizer = TfidfVectorizer()
        self.matrix = self.vectorizer.fit_transform(chunks)

    def retrieve(self, query, k):
        scores = cosine_similarity(self.vectorizer.transform([query]), self.matrix)[0]
        best = scores.argsort()[::-1][:k]
        return [Hit(int(i), self.chunks[i], round(float(scores[i]), 2)) for i in best]


class NoReranker:
    def rerank(self, query, hits, k):
        return hits[:k]


class CharNgramReranker:
    def __init__(self, chunks):
        self.model = TfidfVectorizer(analyzer="char_wb", ngram_range=(3, 5)).fit(chunks)

    def rerank(self, query, hits, k):
        q = self.model.transform([query])
        scores = cosine_similarity(q, self.model.transform([h.text for h in hits]))[0]
        rescored = [Hit(h.doc_id, h.text, round(float(s), 2)) for h, s in zip(hits, scores)]
        return sorted(rescored, key=lambda h: -h.score)[:k]


class ExtractiveGenerator:
    def generate(self, query, hits):
        if not hits:
            return "I do not have that information."
        return f"{hits[0].text} [doc-{hits[0].doc_id}]"


@dataclass
class RAGPipeline:
    retriever: Retriever
    reranker: Reranker
    generator: Generator
    candidates: int = 4
    top_k: int = 2

    def run(self, query):
        hits = self.retriever.retrieve(query, self.candidates)
        hits = self.reranker.rerank(query, hits, self.top_k)
        return self.generator.generate(query, hits), [h.doc_id for h in hits]


pipeline_v1 = RAGPipeline(KeywordRetriever(CHUNKS), NoReranker(), ExtractiveGenerator())
pipeline_v2 = RAGPipeline(VectorRetriever(CHUNKS), CharNgramReranker(CHUNKS), ExtractiveGenerator())

question = "How long until my card refund is returned?"
for name, pipeline in [("v1 keyword + no rerank", pipeline_v1), ("v2 vector + rerank", pipeline_v2)]:
    answer, ids = pipeline.run(question)
    print(f"{name}: ids {ids} -> {answer}")
```

```text
v1 keyword + no rerank: ids [1, 0] -> Card refunds can take up to 7 working days after pickup. [doc-1]
v2 vector + rerank: ids [1, 3] -> Card refunds can take up to 7 working days after pickup. [doc-1]
```

Both versions found the right chunk here. To choose between them you would run both over a labelled test set and compare hit rate and latency. That comparison is only cheap because the pipeline code is shared.

### 6.2 Intermediate example

Routing sends each question to the module that fits it. Rules stand in for the router here. In production a small classifier or a cheap LLM call usually makes this choice.

```python
import re

from rank_bm25 import BM25Okapi

POLICY_CHUNKS = [
    "Refunds for UPI payments reach the customer in 3 to 5 working days.",
    "Electronics can be returned within 7 days of delivery.",
    "Clothes and shoes can be returned within 30 days of delivery.",
]
ORDERS = {"OD1042": "Out for delivery. Expected today by 8 PM."}

bm25 = BM25Okapi([c.lower().split() for c in POLICY_CHUNKS])


def route(query):
    if re.search(r"\bOD\d+\b", query):
        return "order_lookup"
    if re.fullmatch(r"\s*(hi|hello|thanks|thank you)\W*", query, re.IGNORECASE):
        return "no_retrieval"
    return "policy_rag"


def order_lookup(query):
    order_id = re.search(r"\bOD\d+\b", query).group()
    return ORDERS.get(order_id, "No order found with that id.")


def no_retrieval(query):
    return "Hello! Ask me about returns or refunds or your order."


def policy_rag(query):
    scores = bm25.get_scores(query.lower().split())
    best = max(range(len(POLICY_CHUNKS)), key=lambda i: scores[i])
    if scores[best] <= 0:
        return "I do not have that information."
    return f"{POLICY_CHUNKS[best]} [doc-{best}]"


MODULES = {"order_lookup": order_lookup, "no_retrieval": no_retrieval, "policy_rag": policy_rag}

for query in ["hi", "Where is my order OD1042?", "Can I return shoes after 10 days?", "Do you sell gift cards?"]:
    path = route(query)
    print(f"{query!r} -> {path} -> {MODULES[path](query)}")
```

```text
'hi' -> no_retrieval -> Hello! Ask me about returns or refunds or your order.
'Where is my order OD1042?' -> order_lookup -> Out for delivery. Expected today by 8 PM.
'Can I return shoes after 10 days?' -> policy_rag -> Clothes and shoes can be returned within 30 days of delivery. [doc-2]
'Do you sell gift cards?' -> policy_rag -> I do not have that information.
```

The greeting skipped retrieval and the order question went to a lookup. Only the policy questions used document search and the last one correctly found nothing relevant.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A bank support assistant routes balance and transaction questions to account APIs and product questions to a RAG path over policy documents and greetings to a fixed reply. The RAG path itself is modular. When the team tried a new embedding model they swapped only the retriever module and compared both versions on the same test set before switching.

---

## 7. Code Implementation

### 7.1 Complete implementation

A real generator module just has to match the same interface. Here is one that calls the OpenAI Responses API. It can replace ExtractiveGenerator in the pipeline above without any other change. It needs an API key so it is shown without output.

```python
from openai import OpenAI


class OpenAIGenerator:
    def __init__(self, model="gpt-5-mini"):
        self.client = OpenAI()
        self.model = model

    def generate(self, query, hits):
        context = "\n".join(f"[doc-{h.doc_id}] {h.text}" for h in hits)
        response = self.client.responses.create(
            model=self.model,
            instructions="Answer only from the context and cite doc ids. If the answer is not there say you do not know.",
            input=f"{context}\n\nQuestion: {query}",
        )
        return response.output_text
```

### 7.2 Code explanation

- Retriever and Reranker and Generator are Protocol classes. Any class with the right method fits without inheriting from anything.
- RAGPipeline holds modules plus settings such as candidates and top_k so one configuration is one object you can log and compare.
- pipeline_v1 and pipeline_v2 share all pipeline logic and differ only in the parts passed in.
- The router in the intermediate example decides which path runs. Each path can be a full pipeline or a simple function.
- OpenAIGenerator shows that swapping in a real model is a one line change where the pipeline is built.

### 7.3 Best coding practices

- Define clear consistent interfaces for each module type ensuring they remain interchangeable.
- Pass the same Hit objects with ids and scores through every module so logs and citations stay consistent.
- Keep modules independently testable verifying each one works correctly in isolation.
- Store each pipeline configuration as data such as a YAML or JSON file so experiments do not need code changes.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain composes modules with the Runnable interface and LangGraph adds routing and loops as a graph of nodes.
- LlamaIndex offers query pipelines and workflows with swappable retrievers and postprocessors and routers.
- Haystack from deepset builds pipelines from components connected by typed inputs and outputs.

### 8.2 Frameworks

LangGraph is a common choice when the flow needs branches and loops because each module becomes a node and routing becomes a conditional edge. The Agentic RAG module later in this course uses this style.

### 8.3 Tools

Experiment tracking and evaluation tools such as LangSmith and Langfuse and Ragas can record which configuration answered each question so you can compare versions side by side.

### 8.4 When to use each

Use modular RAG whenever a system needs to support ongoing experimentation multiple use cases or gradual improvement over time.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Enables easy experimentation and A/B testing of individual pipeline stages.
- Supports query-aware routing to different module configurations.

### 9.2 Drawbacks

- Requires more upfront design effort to define clean consistent module interfaces.
- Can add some architectural complexity compared to a simpler fixed pipeline.

### 9.3 Trade-offs

Modular RAG trades some upfront design complexity for significantly greater long-term flexibility and easier experimentation.

### 9.4 Common mistakes

- Designing overly rigid module interfaces that make swapping implementations harder than intended.
- Adding modularity prematurely before the system actually needs the flexibility it provides.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice defines clean module interfaces early even in a simpler system anticipating future flexibility needs.

### 10.2 Optimization techniques

Use routing logic to direct different query types to the most appropriate module combination rather than a single fixed pipeline.

### 10.3 Performance recommendations

Test each module independently before integrating it into the full pipeline catching issues earlier and more precisely.

---

## 11. Real Company Usage

The points below come from published papers and public documentation that you can check.

### 11.1 Gao and others

The 2024 paper on Modular RAG by Gao and others describes RAG as modules and operators and lists flow patterns such as linear and conditional and branching and looping. It presents corrective and self reflective and adaptive RAG designs as examples of these flows.

### 11.2 LangChain

LangGraph documentation includes tutorials for adaptive RAG and corrective RAG and self RAG built as graphs where routing and retries are explicit edges between nodes.

### 11.3 deepset Haystack

Haystack pipelines are built from components with declared inputs and outputs and support branches and loops. Components such as retrievers and rankers and generators can be swapped from configuration.

### 11.4 LlamaIndex

LlamaIndex provides router query engines that pick among several query engines based on the question and supports swapping retrievers and node postprocessors independently.

### 11.5 Amazon

Amazon Bedrock Agents can combine knowledge bases with action groups that call APIs so a single assistant can route between document retrieval and business systems.

### 11.6 Microsoft

Microsoft Semantic Kernel and Azure AI Foundry let you plug different search and model components into the same application which is the same interface based idea.

### 11.7 Production architecture

A typical production RAG system uses a modular architecture letting teams improve individual components independently over time.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Refactor an existing RAG pipeline into a modular architecture and test swapping individual modules.

### 12.2 Step-by-step implementation

1. Define clear interfaces for retriever re-ranker and generator modules.
2. Implement at least two different versions of one module such as two different re-rankers.
3. Build a pipeline class that accepts any combination of these modules.
4. Test swapping modules and confirm the pipeline continues working correctly.

### 12.3 Production-ready approach

A production-ready approach maintains well-tested module interfaces and uses routing logic to select the best module combination per query type.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is defining inconsistent module interfaces making certain modules incompatible with each other unexpectedly.

### 13.2 Debugging techniques

If swapping a module breaks the pipeline verify the new module strictly conforms to the expected interface.

### 13.3 Monitoring

Monitor performance separately for each module combination in use especially when routing directs different queries differently.

### 13.4 Logging

Log which specific module combination handled each request making it easier to debug and compare results across configurations.

### 13.5 Security

Ensure every module implementation consistently enforces the same access control requirements regardless of which combination is active. Pass the user identity through the pipeline as part of the request so every retriever and tool module can filter by it. Routing must never send a question to a path the user is not allowed to use.

### 13.6 Cost optimization

Use routing to apply more expensive module combinations only where genuinely needed keeping simpler queries on cheaper paths.

---

## 14. Summary

### 14.1 Key takeaways

- Modular RAG treats each pipeline stage as an independent swappable module.
- It enables easier experimentation A/B testing and query-aware routing.
- It requires more upfront design effort to define clean consistent module interfaces.

### 14.2 Important points to remember

- Define clean consistent interfaces between modules for true interchangeability.
- Use routing logic to direct different query types to the best module combination.
- The next lesson covers corrective RAG checking and correcting poor retrieval results.

### 14.3 Quick revision

Modular RAG treats each pipeline stage as an independent swappable module enabling easier experimentation and query-aware routing at the cost of some upfront design complexity. The next lesson covers corrective RAG exploring how to check and correct poor retrieval results as one specific module within this kind of flexible architecture.

