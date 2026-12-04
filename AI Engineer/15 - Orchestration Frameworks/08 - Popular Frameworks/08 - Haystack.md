# Haystack

*AI Engineer › Orchestration Frameworks › Popular Frameworks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/haystack

LangChain earlier in this module was a broad general purpose framework. This last lesson of the Orchestration Frameworks track covers Haystack, an open source framework from deepset built around explicit pipelines for search, retrieval augmented generation (RAG) and, in recent versions, agents.

![A search and retrieval pipeline needing real production-grade structure Haystack providing a purpose-built framework specifically for search and RAG pipelines a reliable well-structured retrieval system built on established proven components](../images/haystack/1785999499339-953778277.png)

*This is exactly what Haystack provides: a purpose-built framework specifically for search and retrieval pipelines built on established proven components.*

---

## 1. Introduction

### 1.1 What is it?

Haystack is an open source Python framework (Apache 2.0, maintained by the Berlin company deepset) for building LLM applications as pipelines of components. A component is a small class with typed inputs and outputs such as a retriever, a prompt builder, a chat generator or a document writer. A pipeline connects component outputs to component inputs, runs them in the right order and can be saved to YAML and loaded again. Haystack 2.0 in 2024 rebuilt the framework around this component model and later releases keep it.

### 1.2 Why does it exist?

Search and RAG systems have two recurring pipelines: an indexing pipeline that converts, cleans, splits, embeds and writes documents, and a query pipeline that retrieves, ranks, builds a prompt and generates an answer. Haystack started in 2019 and 2020 as a question answering and search framework, so it ships ready components for these steps and integrations with many document stores. Its explicit typed connections make data flow easy to inspect and test, which matters when a retrieval bug silently produces wrong answers.

### 1.3 Why should you learn it?

Haystack is a good example of a different design choice from LangChain and LlamaIndex: fewer abstractions, explicit graphs and serialisable pipelines. Knowing it helps you pick the right tool for a RAG heavy product and read code from teams that use it. The core ideas (typed components, explicit connections, separate indexing and query pipelines) also make you better at structuring RAG code in any framework.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A railway station's enquiry counter works like a pipeline. One clerk finds the right timetable pages, another marks the relevant lines, and the officer at the window reads them and answers your question. Each clerk has a clear job and passes a clear thing to the next person. If you get a wrong answer you can check which step went wrong. Haystack builds search and RAG systems the same way with components passing documents and prompts along explicit connections.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fintech company in Bengaluru wanted an internal assistant that answers questions from RBI circulars and its own policy PDFs. The first prototype was one long script mixing PDF parsing, chunking, retrieval and prompting. When answers were wrong nobody could tell whether parsing, retrieval or the prompt was at fault. Rebuilding it as a Haystack indexing pipeline and a query pipeline let them test each component, swap BM25 for hybrid retrieval with one connection change, and store both pipelines as YAML files reviewed in pull requests.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> General frameworks can build RAG too. Haystack is useful when retrieval quality is the core of the product and you want each step to be a named, typed and testable component with a pipeline definition that can be versioned and deployed as is.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Component | A class decorated with @component that has a run method and declared output types |
| Pipeline | A graph of components whose outputs are connected to other components' inputs |
| Document store | Where documents and embeddings live, such as InMemoryDocumentStore, Elasticsearch, OpenSearch, Qdrant or pgvector |
| Retriever | Fetches candidate documents for a query using BM25 keywords or embeddings |
| Ranker | Reorders retrieved documents, for example with an LLM or by metadata |
| Prompt builder | Fills a Jinja2 template with the question and documents to make the LLM prompt |
| Chat generator | Calls a chat model such as OpenAIChatGenerator and returns ChatMessage replies |
| Agent | A component that runs a chat generator in a loop with tools until an exit condition |

### 3.2 Fundamental principles

Haystack's core idea is that everything is a component with declared inputs and outputs, and the pipeline only moves data along the connections you define with pipeline.connect("retriever.documents", "prompt_builder.documents"). Connections are type checked when you create them, so a mismatch fails early rather than at query time. Pipelines can branch, merge and loop, which lets you build routing, fallback and self correcting flows.

Compared with LangChain, Haystack offers fewer high level chains and more explicit wiring. Compared with LlamaIndex, which is also retrieval focused, Haystack puts more weight on the pipeline graph and its YAML serialisation while LlamaIndex puts more weight on index and query engine abstractions. All three can call the same models and vector databases, so the choice is mostly about style, team familiarity and the integrations you need.

![LangChain covered earlier in this module being a broad general-purpose orchestration framework compared with Haystack being a framework purpose-built specifically for search and retrieval pipelines](../images/haystack/1785999501320-75792472.png)

*This comparison shows exactly how Haystack specializes in search and retrieval distinct from LangChain's broader general-purpose scope.*

### 3.3 Important components

- Converters and preprocessors: turn PDFs, HTML, DOCX and Markdown into Document objects and clean and split them (PyPDFToDocument, DocumentCleaner, DocumentSplitter).
- Embedders: create vectors for documents and queries (for example OpenAIDocumentEmbedder and OpenAITextEmbedder, with more in integration packages).
- Document stores and writers: DocumentWriter writes documents into a store such as InMemoryDocumentStore or an integration like Elasticsearch, OpenSearch, Qdrant, Weaviate, Pinecone or pgvector.
- Retrievers and rankers: BM25 and embedding retrievers per store, joiners to merge hybrid results and rankers to reorder them.
- Builders and generators: ChatPromptBuilder makes the prompt and chat generators call OpenAI, Azure OpenAI, Anthropic, Hugging Face and other providers.
- Agents and tools: the Agent component runs tool calling loops inside a pipeline.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Build an indexing pipeline: convert files, clean and split them, embed the chunks and write them to a document store.
> - Build a query pipeline: embed or tokenise the question, retrieve candidates, optionally join and rank them, build a prompt and call a chat generator.
> - Connect component outputs to inputs by name and let Haystack validate the types.
> - Run the pipeline with a dict of inputs per component and read the outputs per component.
> - Serialise the pipeline to YAML, test components on their own and deploy the pipeline behind an API.

### 4.2 Internal processing

When you call pipeline.run Haystack works out which components have all required inputs, runs them, and passes their outputs along the connections. Each component's run method returns a dict whose keys match its declared output types. The final result is a dict keyed by component name holding the outputs that were not consumed by another component. Components that need loading, such as local models, do it in warm_up so construction stays cheap.

![A team needs to build a genuinely robust search or RAG system Haystack providing purpose-built components for retrieval ranking and generation together checking if those purpose-built components assemble into a genuinely reliable search pipeline the team shipping a robust well-structured search system faster than building from scratch if yes gaps in the pipeline revealing where custom additional work is genuinely needed if no](../images/haystack/1785999503138-505942989.png)

*This flow is exactly the practical process behind using Haystack's purpose-built components to assemble a reliable search pipeline.*

### 4.3 Data flow

In the query pipeline a string question goes into the retriever, which returns a list of Document objects with scores. The documents and the question go into the prompt builder, which renders a list of ChatMessage objects. These go into the chat generator, which returns replies as ChatMessage objects. In the indexing pipeline files become Documents, Documents become smaller split Documents with embeddings, and the writer stores them and reports how many were written.

![Why Haystack matters as a search-focused orchestration framework including purpose-built search components saving real time over building retrieval logic from scratch completing this category's survey of popular frameworks covered throughout Module 8 and applying Orchestration Fundamentals covered in Module 1 specifically to search and retrieval pipelines](../images/haystack/1785999504796-806571765.png)

*Recognizing these benefits together is exactly why Haystack fittingly closes this category's survey of popular real-world orchestration frameworks.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A typical Haystack deployment has an indexing job that runs on new or changed files and writes to a production document store such as OpenSearch, Elasticsearch, Qdrant or pgvector. A query service loads the query pipeline from YAML at startup and exposes it as a REST endpoint, often with deepset's open source Hayhooks tool, which can also expose pipelines as MCP tools. Tracing integrations send each component's inputs, outputs and timings to an observability backend.

![A query entering a Haystack-built search and retrieval pipeline purpose-built components handling retrieval ranking and generation in sequence a well-structured reliable search result emerging from the coordinated pipeline the system shipping faster and more reliably than a fully custom-built retrieval pipeline](../images/haystack/1785999506467-427798645.png)

*This end-to-end view is exactly how Haystack's purpose-built components assemble into a reliable production-grade search pipeline.*

### 5.2 Component interaction

- This completes the entire Orchestration Frameworks category from Orchestration Fundamentals through Popular Frameworks.
- The next category covers AWS the final category rewritten using the current 14-section structure.
- It applies Orchestration Fundamentals covered in Module 1 specifically to search and retrieval pipelines.

### 5.3 Scalability considerations

Pipelines scale like any Python service: run several replicas of the query service behind a load balancer and keep state in the document store. Retrieval latency depends mostly on the document store, so choose a store that matches your data size and filtering needs. Pipeline.run_async lets independent components run concurrently and keeps model calls from blocking the server. Indexing large corpora can run as batch jobs using the distributed and queue patterns from Module 7.

### 5.4 Where it fits in production

Haystack usually powers the retrieval and question answering part of a larger application. The web app, authentication and business logic live elsewhere and call the Haystack pipeline through an API. Some teams also use it for agent workflows with tools, but its strongest fit remains document heavy search and RAG.

---

## 6. Examples

### 6.1 Beginner example

Start with keyword search. This pipeline has one component, a BM25 retriever over an in memory document store, and returns the top two documents with their scores. Install the framework with pip install haystack-ai (the package name differs from the import name haystack).

```python
from haystack import Document, Pipeline
from haystack.document_stores.in_memory import InMemoryDocumentStore
from haystack.components.retrievers.in_memory import InMemoryBM25Retriever

store = InMemoryDocumentStore()
store.write_documents([
    Document(content="UPI payments settle instantly between bank accounts in India."),
    Document(content="NEFT transfers are processed in half hourly batches."),
    Document(content="RTGS is meant for high value transfers of 2 lakh rupees or more."),
])

pipe = Pipeline()
pipe.add_component("retriever", InMemoryBM25Retriever(document_store=store, top_k=2))

result = pipe.run({"retriever": {"query": "Which transfer is for high value payments?"}})
for doc in result["retriever"]["documents"]:
    print(round(doc.score, 2), doc.content)
```

```text
4.58 RTGS is meant for high value transfers of 2 lakh rupees or more.
1.26 UPI payments settle instantly between bank accounts in India.
```

BM25 scores the RTGS document highest because it shares rare words such as high, value and transfers with the query. Scores are relative and only useful for ordering within one query.

### 6.2 Intermediate example

Add an indexing pipeline. DocumentSplitter breaks a long document into smaller chunks and DocumentWriter stores them. Splitting by period needs no extra packages. Splitting by sentence uses NLTK, which must be installed separately.

```python
from haystack import Document, Pipeline
from haystack.components.preprocessors import DocumentSplitter
from haystack.components.writers import DocumentWriter
from haystack.document_stores.in_memory import InMemoryDocumentStore

store = InMemoryDocumentStore()

indexing = Pipeline()
indexing.add_component("splitter", DocumentSplitter(split_by="period", split_length=1))
indexing.add_component("writer", DocumentWriter(document_store=store))
indexing.connect("splitter.documents", "writer.documents")

policy = Document(content="Refunds are processed within 7 days. Orders above 500 rupees ship free. Cash on delivery is available in most PIN codes.")
result = indexing.run({"splitter": {"documents": [policy]}})
print("documents written:", result["writer"]["documents_written"])
print("store count:", store.count_documents())
```

```text
documents written: 3
store count: 3
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Consider a support search tool for an Indian telecom company. A nightly indexing pipeline converts new FAQ pages and policy PDFs, splits them into passages, embeds them and writes them to OpenSearch. The query pipeline runs BM25 and embedding retrieval in parallel, merges results with a DocumentJoiner, keeps the best five and asks a chat model to answer with citations. Both pipelines live as YAML in Git. When agents complained about wrong answers on prepaid plan questions the team traced the issue to the splitter cutting tables in half, fixed one component and reran indexing without touching the query side.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete RAG query pipeline: retrieve documents, build a chat prompt with Jinja2 and generate an answer. To keep it runnable offline the generator is a tiny custom component that echoes the first retrieved fact. Writing it also shows how custom components work: a @component class with a run method and @component.output_types.

```python
from haystack import Document, Pipeline, component
from haystack.components.builders import ChatPromptBuilder
from haystack.components.retrievers.in_memory import InMemoryBM25Retriever
from haystack.dataclasses import ChatMessage
from haystack.document_stores.in_memory import InMemoryDocumentStore


@component
class EchoChatGenerator:
    @component.output_types(replies=list[ChatMessage])
    def run(self, messages: list[ChatMessage]):
        prompt = messages[-1].text
        first_fact = prompt.split("- ")[1].splitlines()[0]
        return {"replies": [ChatMessage.from_assistant(f"Based on the documents: {first_fact}")]}


store = InMemoryDocumentStore()
store.write_documents([
    Document(content="UPI payments settle instantly between bank accounts in India."),
    Document(content="NEFT transfers are processed in half hourly batches."),
    Document(content="RTGS is meant for high value transfers of 2 lakh rupees or more."),
])

template = [ChatMessage.from_user(
    "Answer using only these documents.\n"
    "{% for doc in documents %}- {{ doc.content }}\n{% endfor %}"
    "Question: {{ question }}"
)]

rag = Pipeline()
rag.add_component("retriever", InMemoryBM25Retriever(document_store=store, top_k=2))
rag.add_component("prompt_builder", ChatPromptBuilder(template=template, required_variables=["question", "documents"]))
rag.add_component("llm", EchoChatGenerator())
rag.connect("retriever.documents", "prompt_builder.documents")
rag.connect("prompt_builder.prompt", "llm.messages")

question = "Which transfer is for high value payments?"
result = rag.run({"retriever": {"query": question}, "prompt_builder": {"question": question}})
print(result["llm"]["replies"][0].text)
```

```text
Based on the documents: RTGS is meant for high value transfers of 2 lakh rupees or more.
```

For a real model swap the fake generator for OpenAIChatGenerator. It reads the key from the OPENAI_API_KEY environment variable and returns the same replies output, so the connections stay identical.

```python
from haystack import Pipeline
from haystack.components.builders import ChatPromptBuilder
from haystack.components.generators.chat import OpenAIChatGenerator
from haystack.components.retrievers.in_memory import InMemoryBM25Retriever
from haystack.dataclasses import ChatMessage
from haystack.document_stores.in_memory import InMemoryDocumentStore

store = InMemoryDocumentStore()

template = [ChatMessage.from_user(
    "Answer using only these documents.\n"
    "{% for doc in documents %}- {{ doc.content }}\n{% endfor %}"
    "Question: {{ question }}"
)]

rag = Pipeline()
rag.add_component("retriever", InMemoryBM25Retriever(document_store=store, top_k=3))
rag.add_component("prompt_builder", ChatPromptBuilder(template=template, required_variables=["question", "documents"]))
rag.add_component("llm", OpenAIChatGenerator())
rag.connect("retriever.documents", "prompt_builder.documents")
rag.connect("prompt_builder.prompt", "llm.messages")
```

### 7.2 Code explanation

- InMemoryDocumentStore holds Document objects. In production you would use an integration such as OpenSearch, Qdrant or pgvector with the matching retriever.
- ChatPromptBuilder renders the Jinja2 template. required_variables makes the pipeline fail fast if the question or documents are missing.
- rag.connect("retriever.documents", "prompt_builder.documents") wires one output to one input. Haystack checks that the types match.
- rag.run takes inputs per component: the retriever needs the query and the prompt builder needs the question.
- EchoChatGenerator declares replies as list[ChatMessage], the same output as real chat generators, so it can be replaced without changing anything else.
- The result dict is keyed by component name, so the answer is in result["llm"]["replies"].

### 7.3 Best coding practices

- Keep indexing and query pipelines separate.
- Test each component alone with small inputs before testing the whole pipeline.
- Declare required_variables in prompt builders so missing inputs fail early.
- Store pipelines as YAML with pipeline.dumps() and review changes in Git.
- Read API keys through Haystack's Secret helpers or environment variables, never hard code them.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- haystack-ai: the core package with pipelines, in memory store, BM25 and embedding retrievers, builders, OpenAI components and the Agent.
- Integration packages such as elasticsearch-haystack, opensearch-haystack, qdrant-haystack, pgvector-haystack, anthropic-haystack and others maintained in the haystack-core-integrations repository.
- Hayhooks: deepset's open source tool to serve pipelines as REST endpoints or MCP tools.
- LangChain and LlamaIndex, covered earlier in this module, as alternatives with different abstractions.

### 8.2 Frameworks

deepset also offers a commercial platform (deepset Studio and the deepset AI Platform) for designing, deploying and monitoring Haystack pipelines visually. Evaluation components inside Haystack, such as faithfulness and context relevance evaluators, let you score a pipeline on a test set. Deeper RAG evaluation is covered later in the AI Safety & Evaluation track.

### 8.3 Tools

Production document stores for Haystack include Elasticsearch, OpenSearch, Qdrant, Weaviate, Pinecone, Chroma and PostgreSQL with pgvector. Tracing integrations connect pipelines to tools such as Langfuse and OpenTelemetry backends. Scaling and running indexing as batch jobs follow the Distributed Execution and Queue-Based Workflows lessons from Module 7.

### 8.4 When to use each

Choose Haystack when search or RAG is the centre of the product and you value explicit, typed, serialisable pipelines. Choose LlamaIndex when you want rich indexing and query engine abstractions over your data. Choose LangChain with LangGraph when the product is mainly agent workflows with many tools and complex control flow. Many teams also mix them, for example a Haystack retrieval pipeline exposed as a tool to an agent built elsewhere.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Ready components for converting, splitting, embedding, retrieving, ranking and generating.
- Explicit typed connections make data flow easy to inspect, test and debug.
- Pipelines serialise to YAML so they can be versioned, reviewed and deployed as configuration.
- Many document store and model provider integrations.

### 9.2 Drawbacks

- Smaller community and fewer third party tutorials than LangChain.
- More explicit wiring means more lines of code for very simple prototypes.
- Major version changes (1.x to 2.x and later) renamed many components, so older tutorials and blog posts often no longer run.
- Some features live in separate integration packages that you must install and keep in version sync.

### 9.3 Trade-offs

Haystack trades some convenience and breadth of community examples for clarity, typed composition and production friendly serialisation. For a RAG product with a dedicated team that tuning retrieval is worth it. For a quick agent prototype with many tools a general framework may be faster.

### 9.4 Common mistakes

- Following old Haystack 1.x tutorials (farm-haystack, nodes and old retriever names) with the current haystack-ai package.
- Putting indexing and querying in one pipeline so every query re-indexes data.
- Forgetting that BM25 needs matching words while embedding retrieval needs the same embedding model at index and query time.
- Leaving telemetry and API keys at their defaults in production without reviewing them.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is separate indexing and query pipelines, pipelines stored as YAML in version control, components tested in isolation, hybrid retrieval (BM25 plus embeddings) for most document search, and a small evaluation set run before each pipeline change is deployed.

### 10.2 Optimization techniques

Use hybrid retrieval and a ranker to improve answer quality, tune split length and overlap for your documents, add metadata filters (for example by product or date) to the retriever, and keep top_k small so prompts stay short.

### 10.3 Performance recommendations

Measure retrieval recall on a labelled question set and track latency per component. Most latency comes from the document store and the generator, so cache frequent queries, keep prompts compact and use run_async when components can work in parallel.

---

## 11. Real Company Usage

### 11.1 deepset

deepset, a company founded in Berlin in 2018, created and maintains Haystack as open source and builds its commercial deepset AI Platform on top of it. The framework's GitHub repository is deepset-ai/haystack.

### 11.2 NVIDIA

An nvidia-haystack integration package lets Haystack pipelines use NVIDIA NIM hosted models and embedders, and NVIDIA has published guides for building RAG pipelines with Haystack.

### 11.3 Elastic and OpenSearch

Elasticsearch and OpenSearch, the two most common enterprise search engines, both have maintained Haystack document store integrations with BM25 and embedding retrievers, which is why many existing search teams adopt Haystack for RAG.

### 11.4 Vector database vendors

Qdrant, Weaviate, Pinecone, Chroma and pgvector all have Haystack integrations, so the same pipeline can move between stores by swapping the document store and retriever components.

### 11.5 Hugging Face

Haystack has long used Hugging Face models for embeddings, ranking and generation. Hugging Face hosted and local models are available through Haystack components and integration packages.

### 11.6 Hayhooks

deepset's open source Hayhooks project turns Haystack pipelines into REST APIs and can also expose them over the Model Context Protocol, which shows the common production path from pipeline file to service.

### 11.7 Production architecture

A typical production architecture runs a scheduled indexing pipeline into OpenSearch, Qdrant or pgvector, serves the query pipeline from YAML behind Hayhooks or a FastAPI app, sends traces to an observability tool, and runs an evaluation set on every pipeline change.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small RAG assistant over a folder of your own notes or policy documents with Haystack.

### 12.2 Step-by-step implementation

1. Create an indexing pipeline with DocumentSplitter and DocumentWriter into an InMemoryDocumentStore and index at least 20 short documents.
2. Create a query pipeline with InMemoryBM25Retriever, ChatPromptBuilder and the EchoChatGenerator from section 7.
3. Write five test questions with the document that should be retrieved for each and measure how many are found in the top 3.
4. Save both pipelines with pipeline.dumps() and load them back with Pipeline.loads().
5. If you have an API key replace EchoChatGenerator with OpenAIChatGenerator and compare the answers.

### 12.3 Production-ready approach

A production ready approach uses a persistent document store, hybrid retrieval with a ranker, separate versioned YAML pipelines for indexing and querying, an evaluation set run in CI, tracing per component and a REST or MCP endpoint for the query pipeline.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are using a different embedding model for indexing and querying, connecting the wrong output name (for example documents versus replies), missing optional dependencies such as NLTK for sentence splitting, and old 1.x code that imports from haystack.nodes, which no longer exists.

### 13.2 Debugging techniques

Run each component alone with a small input and print its output dict. Check retrieved documents before looking at the generator because most wrong answers come from bad retrieval. Use pipeline.show() or pipeline.draw() to see the graph and confirm connections, and turn on tracing to see each component's inputs and outputs.

### 13.3 Monitoring

Monitor retrieval hit rate on a test set, answer faithfulness, latency per component, token usage of the generator and document store health. Re-run the evaluation after every change to splitting, embedding model or prompt template.

### 13.4 Logging

Log the query, the IDs and scores of retrieved documents, the final prompt size and the answer for each request, with personal data masked. Logging document IDs rather than full text keeps logs small while still letting you reproduce a bad answer.

### 13.5 Security

Retrieved documents are untrusted input, so indirect prompt injection hidden in a document can steer the model. Apply access control filters in the retriever so users only see documents they are allowed to read. Keep API keys in environment variables via Haystack's Secret helpers. Haystack sends anonymous usage telemetry by default, which you can turn off by setting HAYSTACK_TELEMETRY_ENABLED=False.

### 13.6 Cost optimization

Cut cost by keeping top_k small, using BM25 or cheap embeddings before an expensive ranker, caching frequent queries and re-indexing only changed documents. Running a small open model through an integration for simple questions can cut generator spend further.

---

## 14. Summary

### 14.1 Key takeaways

- Haystack is deepset's open source framework for building search, RAG and agent applications as pipelines of typed components.
- Indexing pipelines prepare and store documents. Query pipelines retrieve, prompt and generate.
- Components are connected explicitly by output and input names and pipelines serialise to YAML.
- It fits best when retrieval quality is the core of the product.

### 14.2 Important points to remember

- Install haystack-ai and avoid old 1.x tutorials.
- Test components on their own and evaluate retrieval before tuning prompts.
- This completes the Orchestration Frameworks track. Next in the course is Basic AI Agent Projects, where you put these orchestration ideas into working agents.

### 14.3 Quick revision

Haystack builds LLM applications from typed components wired into explicit, serialisable pipelines, with strong support for document stores, retrieval and RAG. Keep indexing and querying separate, test components in isolation and evaluate retrieval on real questions. This completes the Orchestration Frameworks track. Next in the course is Basic AI Agent Projects.

