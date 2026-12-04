# LlamaIndex

*AI Engineer › Orchestration Frameworks › Popular Frameworks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/llamaindex

The previous topic covered LangGraph that orchestrates multi-step agent workflows with explicit state. Many of those workflows need to pull in outside data and that is where LlamaIndex comes in. It is a data framework focused specifically on getting your documents databases and APIs indexed and ready to be queried by an LLM the retrieval half of retrieval augmented generation.

![Raw documents are loaded chunked embedded into a vector index then queried through a query engine that synthesizes an answer](../images/llamaindex/1785915168486-117282179.png)

*LlamaIndex turns raw documents into an index that a query engine can search and answer from*

---

## 1. Introduction

### 1.1 What is it?

LlamaIndex is an open source framework for connecting large language models to your own data. It provides readers for pulling in documents from files APIs and databases. It also provides node parsers that split them into chunks indexes that make those chunks searchable and query engines that answer natural language questions over them. Newer versions also include agents and an event driven Workflows API but retrieval over your data is still its main strength.

### 1.2 Why does it exist?

LLMs only know what they were trained on. Any question about your own documents your company's internal wiki or last week's data requires feeding relevant content into the prompt at query time. Building that pipeline loading data chunking it sensibly embedding it storing it and retrieving the right pieces is a lot of repeated work. LlamaIndex exists to package that pipeline into a reusable framework.

### 1.3 Why should you learn it?

Retrieval augmented generation is one of the most common patterns in real LLM applications. You saw the idea in the RAG Systems and Document Q and A lessons of the previous module. LlamaIndex packages that pipeline with good defaults and many integrations. Learning its readers nodes indexes and query engines lets you build a working document assistant in a few lines and then tune each stage separately.

---

## 2. Real-World Story and Problem It Solves

### 2.1 Real-life example

> 💡 **A team drowning in PDF chunking bugs**
> 
> A team building an internal knowledge base assistant spent two weeks writing a custom PDF parser a chunking function that kept splitting sentences awkwardly and a manual loop to call an embeddings API. LlamaIndex replaced all of that with a few lines of code using its built-in document loaders and index classes and the team shipped in days instead of weeks.

### 2.2 Business problem

> 💡 **Answers grounded in company data not guesses**
> 
> Businesses needed their support and internal tools to answer questions using their own documentation not the LLM's general training data that might be outdated or simply wrong for their specific product. A dedicated retrieval framework meant every new data source PDFs Notion pages database tables could be indexed with the same consistent pipeline.

### 2.3 Why this concept is needed

> 💡 **Retrieval quality determines answer quality**
> 
> An LLM can only answer as well as the context it is given. If chunking splits information awkwardly or retrieval pulls irrelevant passages the final answer suffers no matter how good the model is. LlamaIndex focuses specifically on getting this ingestion and retrieval step right since it is the foundation everything else in a RAG system depends on.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Document | A loaded piece of source content such as one file or one web page with its text and metadata |
| Reader | A connector that loads data from a source into Document objects. Also called a loader |
| Node | A chunk of a document with its own metadata and links to its neighbours. The basic unit LlamaIndex indexes |
| Node parser | Splits documents into nodes for example SentenceSplitter or MarkdownNodeParser |
| Index | A structure that makes nodes searchable. VectorStoreIndex is the most common |
| Retriever | Finds the most relevant nodes for a question |
| Query engine | Runs retrieval and then response synthesis to answer a question |
| Response synthesizer | Combines retrieved nodes and the question into an LLM prompt and returns the answer |
| Settings | Global defaults for the LLM embedding model and chunk size |

### 3.2 Fundamental principles

LlamaIndex is built around turning unstructured data into small searchable units called nodes then organizing those nodes into an index that supports fast similarity search. When a query comes in a retriever finds the most relevant nodes and a response synthesizer combines them with the question into a prompt for the LLM. This separation ingestion indexing retrieval synthesis is what makes it possible to swap a different vector store or embedding model without rewriting your application logic.

![Custom retrieval code needs a hand rolled chunker embeddings client and vector store while LlamaIndex bundles loaders an index and a query engine](../images/llamaindex/1785915170733-808205713.png)

*Hand rolled retrieval code versus LlamaIndex's built-in pipeline*

### 3.3 Important components

- Readers such as SimpleDirectoryReader plus hundreds of community connectors on LlamaHub
- Node parsers that split documents by sentences tokens or Markdown headings
- Index types: VectorStoreIndex for semantic search SummaryIndex (formerly ListIndex) for reading everything and keyword based indexes
- Vector store integrations such as Chroma Pinecone Qdrant pgvector and Elasticsearch
- Query engines chat engines and routers that tie retrieval and synthesis together
- Storage context for persisting indexes so they are not rebuilt on every run

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **How LlamaIndex builds and serves an index**
> 
> - A loader reads raw data from a file API or database into document objects.
> - A node parser splits each document into smaller chunks called nodes.
> - Each node is embedded into a vector using an embedding model.
> - The embeddings and nodes are stored in an index typically backed by a vector store.
> - A query engine receives a user question and embeds it the same way.
> - A retriever searches the index for the nodes most similar to the query embedding.
> - A response synthesizer combines the retrieved nodes and the question into a final LLM answer.

### 4.2 Internal processing

Internally LlamaIndex represents everything as nodes with text metadata and an ID. A VectorStoreIndex stores each node's embedding in a vector store and keeps the node text in a document store. A SummaryIndex called ListIndex in older versions simply keeps nodes in order and sends them all to the LLM. Calling as_query_engine wraps a retriever and a response synthesizer. Calling query embeds the question retrieves the top nodes builds a prompt with them and calls the LLM. The response object keeps source_nodes with scores so you can show citations.

![Documents are loaded chunked embedded and stored then a query is embedded matched against the index and synthesized into an answer](../images/llamaindex/1785915173039-425152985.png)

*Step by step flow through the LlamaIndex ingestion and query pipeline*

### 4.3 Data flow

Data flows through three core layers. Loaders bring raw data in from the outside world. Indexes organize that data into a structure optimized for retrieval. Query engines tie the index to an LLM so a natural language question becomes a grounded synthesized answer.

![LlamaIndex core splits into loaders indexes and query engines](../images/llamaindex/1785915175281-282518496.png)

*The three core building blocks of LlamaIndex*

---

## 5. Architecture and System Design

### 5.1 Architecture diagram

In production an ingestion job loads data from files APIs and databases parses it into nodes embeds them and writes them to a vector store such as Qdrant pgvector or Pinecone. A separate API service loads the index from that vector store and serves query engines to users. LlamaIndex can also be used inside LangChain chains or LangGraph nodes as the retrieval component of a larger workflow which keeps indexing logic separate from orchestration.

![A client talks to a LlamaIndex query engine that pulls data through connectors into a vector store and calls an LLM provider to synthesize answers often embedded inside a LangChain or LangGraph pipeline](../images/llamaindex/1785915177151-736421060.png)

*End to end architecture of a LlamaIndex powered retrieval system*

### 5.2 Component interaction

- Next lesson DSPy takes a different approach by optimising prompts in LLM pipelines programmatically
- LlamaIndex retrievers can be used inside LangChain chains from two lessons back or inside LangGraph nodes from the previous lesson
- A query engine can be wrapped as a tool for an agent using the tool calling pattern from the Function Calling and Tool Calling module
- The RAG and Vector Search track later in the course goes much deeper into chunking retrieval re ranking and evaluation

### 5.3 Scalability considerations

Indexing large document collections is a batch offline process so it scales by parallelizing embedding calls and writing to a vector store that supports high write throughput. Query time scalability depends mostly on the vector store's search performance and the number of concurrent queries it must serve.

### 5.4 Where it fits in production

LlamaIndex typically owns the data ingestion and retrieval layer of a RAG system sitting behind an orchestration framework like LangChain or LangGraph or behind a direct API endpoint for simpler question answering applications.

---

## 6. Examples

### 6.1 Beginner example

The classic five line starter. SimpleDirectoryReader loads every supported file in a folder VectorStoreIndex embeds and indexes them and the query engine answers a question with sources. It needs the llama-index-llms-openai and llama-index-embeddings-openai packages and an OPENAI_API_KEY.

```python
from llama_index.core import Settings, SimpleDirectoryReader, VectorStoreIndex
from llama_index.embeddings.openai import OpenAIEmbedding
from llama_index.llms.openai import OpenAI

Settings.llm = OpenAI(model="gpt-5-mini")
Settings.embed_model = OpenAIEmbedding(model="text-embedding-3-small")

documents = SimpleDirectoryReader("./help_docs").load_data()
index = VectorStoreIndex.from_documents(documents)

query_engine = index.as_query_engine()
response = query_engine.query("How do I reset my password?")

print(response)
for source in response.source_nodes:
    print(source.node.metadata.get("file_name"), round(source.score, 3))
```

Printing the response gives the answer text. source_nodes lists the chunks used with their similarity scores which is what you show as citations in a real app.

### 6.2 Intermediate example

A more controlled pipeline. MarkdownNodeParser splits wiki pages at their headings instead of fixed sizes. file_metadata tags every document with a team and a metadata filter makes sure only HR pages are searched. The query engine returns the top five chunks instead of the default two.

```python
from llama_index.core import Settings, SimpleDirectoryReader, VectorStoreIndex
from llama_index.core.node_parser import MarkdownNodeParser
from llama_index.core.vector_stores import ExactMatchFilter, MetadataFilters
from llama_index.embeddings.openai import OpenAIEmbedding
from llama_index.llms.openai import OpenAI

Settings.llm = OpenAI(model="gpt-5-mini")
Settings.embed_model = OpenAIEmbedding(model="text-embedding-3-small")


def add_team(file_path):
    team = "hr" if "/hr/" in file_path else "engineering"
    return {"team": team, "file_path": file_path}


documents = SimpleDirectoryReader("./wiki", recursive=True, required_exts=[".md"], file_metadata=add_team).load_data()
nodes = MarkdownNodeParser().get_nodes_from_documents(documents)
index = VectorStoreIndex(nodes)

hr_only = MetadataFilters(filters=[ExactMatchFilter(key="team", value="hr")])
query_engine = index.as_query_engine(similarity_top_k=5, filters=hr_only)

response = query_engine.query("How many casual leaves do we get?")
print(response)
for source in response.source_nodes:
    print(source.node.metadata["file_path"], source.node.metadata.get("header_path"), round(source.score, 3))
```

Each node from MarkdownNodeParser carries a header_path such as /Leave/ so answers can cite the exact section. Metadata filters are also how you enforce simple access rules as you saw in the Enterprise AI Applications lesson.

### 6.3 Real-world production example

> 💡 **An internal documentation assistant**
> 
> A company indexes its internal wiki API docs and resolved support tickets as separate indexes because each source needs different chunking. A router query engine picks the right index for each question and every answer links back to the source page and section. When the API docs change a nightly ingestion job updates only the changed files.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable pipeline with real LlamaIndex classes. A tiny keyword based embedding model and MockLLM replace the paid APIs so it runs offline with only llama-index-core installed. It splits documents into nodes builds and persists a vector index reloads it from disk and retrieves sources.

```python
from llama_index.core import Document, Settings, StorageContext, VectorStoreIndex, load_index_from_storage
from llama_index.core.embeddings import BaseEmbedding
from llama_index.core.llms import MockLLM
from llama_index.core.node_parser import SentenceSplitter

KEYWORDS = ["refund", "delivery", "cancel", "warranty"]


class KeywordEmbedding(BaseEmbedding):
    def _vector(self, text):
        lowered = text.lower()
        return [float(lowered.count(word)) + 0.01 for word in KEYWORDS]

    def _get_text_embedding(self, text):
        return self._vector(text)

    def _get_query_embedding(self, query):
        return self._vector(query)

    async def _aget_query_embedding(self, query):
        return self._vector(query)


Settings.embed_model = KeywordEmbedding()
Settings.llm = MockLLM(max_tokens=20)

documents = [
    Document(text="Refunds reach your bank in 5 to 7 working days. A refund starts after pickup.", metadata={"source": "refunds.md"}),
    Document(text="Delivery is free above Rs 499. Express delivery costs Rs 49.", metadata={"source": "delivery.md"}),
    Document(text="Electronics carry a one year warranty. Warranty claims need the invoice.", metadata={"source": "warranty.md"}),
]

splitter = SentenceSplitter(chunk_size=64, chunk_overlap=0)
nodes = splitter.get_nodes_from_documents(documents)
print("nodes:", len(nodes))

index = VectorStoreIndex(nodes)
index.storage_context.persist(persist_dir="./storage")

reloaded = load_index_from_storage(StorageContext.from_defaults(persist_dir="./storage"))
retriever = reloaded.as_retriever(similarity_top_k=1)
for question in ["How long does a refund take?", "Is there a warranty on my phone?"]:
    hit = retriever.retrieve(question)[0]
    print(f"{question} -> {hit.node.metadata['source']}: {hit.node.get_content()}")

query_engine = reloaded.as_query_engine(similarity_top_k=1)
response = query_engine.query("What does express delivery cost?")
print("sources:", [n.node.metadata["source"] for n in response.source_nodes])
```

Running it prints:

```text
nodes: 3
How long does a refund take? -> refunds.md: Refunds reach your bank in 5 to 7 working days. A refund starts after pickup.
Is there a warranty on my phone? -> warranty.md: Electronics carry a one year warranty. Warranty claims need the invoice.
sources: ['delivery.md']
```

The answer text from MockLLM is placeholder text so it is not printed. With a real LLM response.response would hold the generated answer.

### 7.2 Code explanation

- KeywordEmbedding subclasses BaseEmbedding and turns text into counts of four keywords. It shows the interface every embedding model implements. In real code you would use OpenAIEmbedding or a local Hugging Face model.
- Settings sets the global embedding model and LLM so every index and query engine uses them by default.
- SentenceSplitter turns the three documents into nodes. Each document is short so each becomes a single node that keeps its source metadata.
- persist writes the index to the storage folder and load_index_from_storage reloads it without re embedding anything.
- The retriever returns the closest node for each question. The query engine runs retrieval plus synthesis and keeps the sources in source_nodes.

### 7.3 Best coding practices

- Chunk documents along natural boundaries like paragraphs or headers not arbitrary character counts
- Store metadata like source and page number on each node so answers can cite where they came from
- Persist the index to disk or a vector database instead of rebuilding it on every run
- Tune the number of retrieved chunks too few misses context too many adds noise and cost
- Evaluate retrieval quality separately from generation quality when debugging bad answers

---

## 8. Libraries and Ecosystem

### 8.1 Popular libraries

- llama-index-core: documents nodes parsers indexes query engines agents and workflows
- llama-index-llms-openai llama-index-llms-anthropic and other LLM packages
- llama-index-embeddings-openai llama-index-embeddings-huggingface and other embedding packages
- llama-index-vector-stores-chroma -qdrant -pinecone -postgres and other vector store integrations

### 8.2 Frameworks

- LlamaIndex Workflows: an event driven way to build multi step pipelines and agents inside LlamaIndex
- LangChain and LangGraph often used alongside LlamaIndex for orchestration around the retrieval step

### 8.3 Tools

- LlamaParse for higher quality parsing of complex documents such as PDFs with tables
- LlamaCloud a managed service from LlamaIndex for parsing indexing and retrieval pipelines
- LlamaHub the directory of community readers and integrations

### 8.4 When to use each

Use LlamaIndex when your application's core challenge is getting the right data in front of the model. Pair it with LangChain or LangGraph when you also need orchestration memory or multi-step agent behavior around that retrieval step. Reach for LlamaParse specifically when your source documents are messy PDFs with tables or complex layouts.

---

## 9. Advantages and Limitations

### 9.1 Benefits

- Purpose built for data ingestion and retrieval with strong defaults out of the box
- Wide range of data loaders for files APIs and databases
- Flexible index types for different retrieval strategies vector list or keyword based
- Integrates cleanly with LangChain LangGraph and direct API usage

### 9.2 Drawbacks

- Default chunking and retrieval settings need tuning for domain specific data
- Overlapping functionality with LangChain can create confusion about which framework owns which part of a pipeline
- Managing many indexes across data sources adds operational complexity

### 9.3 Trade-offs

LlamaIndex trades some flexibility for strong retrieval focused defaults. For a quick prototype its out of the box index types get you far. For fine-grained control over exactly how chunks are scored and ranked you may need to configure or replace its retrieval components.

### 9.4 Common mistakes

- Using default chunk sizes without testing them against your actual documents
- Rebuilding the index from scratch on every request instead of persisting it
- Retrieving too many or too few chunks without measuring the effect on answer quality
- Not attaching metadata to nodes that makes it hard to cite sources in answers

---

## 10. Best Practices

### 10.1 Industry standards

Teams typically persist indexes to a dedicated vector store version their ingestion pipelines and evaluate retrieval quality with a held out set of question and expected chunk pairs before shipping changes to chunking or embedding logic.

### 10.2 Optimization techniques

- Use hybrid retrieval combining keyword and vector search for queries with specific terms
- Cache query embeddings for repeated or similar questions
- Re-rank retrieved chunks with a lightweight model before sending them to the LLM

### 10.3 Performance recommendations

- Batch embedding calls during ingestion instead of embedding one chunk at a time
- Keep chunk sizes small enough to be precise but large enough to preserve context
- Monitor retrieval latency separately from LLM generation latency to find bottlenecks

---

## 11. Real Company Usage

### 11.1 Airtable

Pinecone's vector database can be used as a LlamaIndex vector store through the llama-index-vector-stores-pinecone integration.

### 11.2 Qdrant

Qdrant has a LlamaIndex integration package and its documentation includes guides for building RAG pipelines with LlamaIndex.

### 11.3 MongoDB

MongoDB Atlas Vector Search can be used as the vector store behind a LlamaIndex index through a dedicated integration package.

### 11.4 Amazon Bedrock

LlamaIndex has integration packages for Amazon Bedrock models and embeddings so teams on AWS can run the same pipelines on Bedrock hosted models.

### 11.5 NVIDIA

NVIDIA provides LlamaIndex integrations for its NIM inference microservices and has published RAG examples that use LlamaIndex.

### 11.6 Elastic

Elasticsearch can be used as a LlamaIndex vector store through the llama-index-vector-stores-elasticsearch integration which supports both vector and keyword search.

### 11.7 Production architecture

Across these integrations the common pattern is the same. LlamaIndex handles parsing chunking and query logic while a production vector store handles storage and search at scale. Answers cite the original document and section.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a documentation search assistant that indexes a set of markdown files answers natural language questions about them and returns the source file for every answer it gives.

### 12.2 Step-by-step implementation

1. Load all markdown files from a folder using a loader keeping the file path as metadata
2. Parse each file into nodes split by heading sections rather than fixed character counts
3. Build a vector index from the nodes using an embedding model
4. Create a query engine on top of the index with a configurable number of retrieved chunks
5. Return the synthesized answer along with the source file paths of the retrieved nodes
6. Persist the index to disk so it does not need to be rebuilt on every run

### 12.3 Production-ready approach

For production move the index to a managed vector store add an ingestion pipeline that re-indexes changed files automatically and log every query along with which chunks were retrieved so you can audit and improve retrieval quality over time.

---

## 13. Production Tips and Debugging

### 13.1 Common bugs

- Chunk boundaries that split a sentence or table in half losing meaning
- Stale indexes that were never rebuilt after the source documents changed
- Retrieval returning nodes from the wrong data source when multiple indexes are merged incorrectly

### 13.2 Debugging techniques

- Inspect the actual retrieved nodes for a failing query before blaming the LLM
- Test different chunk sizes and overlap settings against a fixed evaluation set
- Log similarity scores alongside retrieved nodes to spot weak matches being included

### 13.3 Monitoring

Track retrieval latency the average similarity score of returned chunks and how often queries return zero relevant results. A rising rate of empty or low-confidence retrievals usually means the index needs updating or reindexing.

### 13.4 Logging

Log the query the retrieved node identifiers and scores and the final synthesized answer for every request so you can trace a bad answer back to either a retrieval problem or a generation problem.

### 13.5 Security

Enforce access control at the index level so users can only retrieve chunks from documents they are permitted to see especially when indexing internal or customer data across multiple teams.

### 13.6 Cost optimization

Batch embedding calls during ingestion cache embeddings for unchanged documents and limit the number of retrieved chunks sent to the LLM to only what is actually needed to answer well.

---

## 14. Summary

### 14.1 Key takeaways

- LlamaIndex is a framework focused on loading indexing and retrieving your own data for LLMs
- Documents become nodes nodes go into an index and query engines combine retrieval with synthesis
- Settings persistence and metadata filters are the first things to configure in real projects
- It is commonly used alongside LangChain and LangGraph as the retrieval layer of a larger system

### 14.2 Important points to remember

- Chunking strategy has an outsized effect on final answer quality
- Persist indexes instead of rebuilding them on every request
- Next up is DSPy that takes a programmatic approach to optimizing prompts rather than hand tuning them

### 14.3 Quick revision

LlamaIndex solves the data half of retrieval augmented generation: loading documents chunking them indexing them and retrieving the right pieces to answer a question. It pairs naturally with orchestration frameworks like LangChain and LangGraph. Next we move to DSPy that focuses on optimizing prompts and pipelines programmatically instead of by hand.

![This lesson was LlamaIndex the next lesson is DSPy](../images/llamaindex/1785915178779-148950794.png)

*Continue to the next lesson DSPy*

