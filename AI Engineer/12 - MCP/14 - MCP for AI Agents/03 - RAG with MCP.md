# RAG with MCP

*AI Engineer › MCP › MCP for AI Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/rag-with-mcp

The previous lesson covered memory with MCP where a server stored personal facts about each user. This lesson covers RAG with MCP. Here the server searches a document collection and returns the passages an agent needs to answer a question with citations. You already know RAG from the RAG and Vector Search course. Now you will put the retriever behind an MCP tool so any MCP host can use it.

![An agent calling a retrieval tool through MCP to search a knowledge base](../images/rag-with-mcp/1785832532423-384914991.png)

*This is exactly what RAG with MCP does: it lets an agent pull in real relevant documents through a standard MCP tool before generating its answer.*

---

## 1. Introduction

### 1.1 What is it?

RAG with MCP means exposing retrieval as an MCP server. The server owns the index and offers a tool such as search_knowledge_base that takes a query and returns ranked passages with their sources. The agent calls the tool and puts the passages into its context and writes an answer grounded in them. The model never touches the vector database directly.

### 1.2 Why does it exist?

A model only knows what was in its training data up to its cutoff. It has never seen your company's leave policy or last week's release notes. Classic RAG solves this inside one application. RAG with MCP solves it once for many applications: the HR chatbot and the IDE agent and a desktop assistant can all connect to the same retrieval server instead of each team building its own retriever.

### 1.3 Why should you learn it?

Retrieval is the most common tool an enterprise agent calls. Knowing how to design the search tool's inputs and outputs and how to enforce access control on the server and how to return citations is a core AI engineering skill. It is also a frequent system design interview question.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A lawyer preparing a case in the Bombay High Court does not argue from memory. A junior pulls the relevant judgments from the library and marks the paragraphs. The lawyer reads those paragraphs and cites them in court. The MCP retrieval server is that junior: it fetches and marks the right passages and the model writes the argument with citations.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An HR assistant is asked how many unused leave days can be carried forward. Without retrieval the model guesses a number that sounds common and is wrong for this company. With a retrieval tool it gets the exact policy line and cites `leave-policy.md`. Employees can click the citation and check it. The same server must also stop an engineer from reading finance only documents such as salary bands.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Tool calling with MCP gave the agent a way to call any server. Memory with MCP stored small facts about one user. RAG covers a different kind of knowledge: large shared documents that are too big for the prompt and change often. The retrieval tool decides which few passages are worth the tokens.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Retrieval tool | An MCP tool that takes a query and returns ranked passages from a knowledge base |
| Chunk | A small passage of a document that is indexed and returned on its own |
| Grounding | Writing the answer only from retrieved passages instead of the model's memory |
| Citation | The id or source of the passage an answer came from so a reader can verify it |
| Top k | How many of the best scoring passages the tool returns |
| Agentic RAG | The model decides when to search and may rewrite the query and search again |

### 3.2 Fundamental principles

Answering from training data alone risks outdated or invented facts. Retrieving first means the answer can only be as good as the passages returned. Two principles follow from this.

- Retrieval quality limits answer quality. A strong model with the wrong passages still gives a wrong answer.
- The server and not the model enforces who can see what. Filters for team or tenant are applied before results leave the server.

![An agent answering from training data alone compared with an agent retrieving relevant documents first](../images/rag-with-mcp/1785832534628-28629394.png)

*This comparison is exactly why RAG matters: it lets an agent answer accurately about information it was never trained on simply by retrieving it at the time of the question.*

### 3.3 Important components

- The index: BM25 for keywords or a vector index for meaning or both combined in hybrid search.
- The retrieval server: wraps the index in MCP tools and applies access filters and a minimum score.
- The result format: passage text plus id and source and score so the agent can cite and you can debug.
- The prompt on the agent side: tells the model to answer only from the passages and to say so when nothing matched.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The host lists the retrieval server's tools and the model sees search_knowledge_base with its description.
> - A user asks a question. The model decides it needs documents and calls the tool with a search query.
> - The server scores chunks and drops those the caller may not see and returns the top k with sources.
> - The host adds the result to the conversation.
> - The model answers from those passages and cites their ids or says the documents do not cover the question.

### 4.2 Internal processing

Inside the server a search is three steps: turn the query into tokens or an embedding and score every chunk and filter and sort. The query the model sends is often not the user's exact words. Models usually rewrite the question into a better search query which is one advantage of agentic RAG over a fixed pipeline.

![An agent calling a retrieval tool with a query the tool returning relevant documents and the agent generating a grounded answer](../images/rag-with-mcp/1785832536372-622295496.png)

*This flow is exactly the standard RAG pattern connecting an agent's generation step to real retrieved evidence.*

### 4.3 Data flow

Training data is frozen at a cutoff. The index behind an MCP server can be updated every hour by an ingestion job. When a policy changes you re-index the document and the next answer uses the new text without touching the model.

![Training data being fixed and potentially outdated compared with retrieved documents being fetched live and staying current](../images/rag-with-mcp/1785832538042-762414021.png)

*This is exactly why RAG remains valuable even as models improve: retrieval keeps answers current in a way fixed training data alone cannot.*

There are two ways to bring documents into the context through MCP.

| Approach | Who decides | Best for |
|---|---|---|
| Retrieval tool | The model calls search when it thinks it needs facts | Question answering over large collections |
| Resources | The host or user attaches specific documents | A known file such as the current ticket or a citation the user clicks |

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The agent's MCP client connects to the retrieval server. The server holds the index and the chunk store and runs the access filter. An ingestion pipeline outside MCP chunks and embeds new documents and writes them to the index.

![An agent calling an MCP retrieval server that performs vector search and returns relevant chunks](../images/rag-with-mcp/1785832539554-440944335.png)

*This end-to-end view is exactly how RAG with MCP fits within the broader MCP for AI agents architecture covered throughout this module.*

### 5.2 Component interaction

- Tool calling with MCP earlier in this module is the mechanism. Retrieval is one specific tool.
- Chunking and embeddings and hybrid search come from the RAG and Vector Search course. This lesson reuses them behind an MCP interface.
- Resource templates from the MCP Resources module let the server also expose each chunk by id for citation links.
- The next lesson covers agent planning where an agent breaks a goal into steps. A plan often contains several retrieval calls.

### 5.3 Scalability considerations

A handful of documents can be scored by brute force. Millions of chunks need an approximate nearest neighbour index such as FAISS or HNSW in a vector database. Keep the MCP server stateless so you can run several copies behind a load balancer. Put the index in a shared service so every copy sees the same data.

### 5.4 Where it fits in production

In production the retrieval server usually runs as a remote Streamable HTTP server with OAuth. The user's identity from the token decides which documents they can see. It sits next to other servers such as a ticketing server and a database server in the same host.

---

## 6. Examples

### 6.1 Beginner example

The simplest retrieval server returns documents that share any word with the query. Notice in the output that cod also matched only because it shares the words is and on. Plain word overlap has no idea which words matter. Section 7 fixes this with BM25 ranking and stopword removal.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("policy-docs")

DOCS = {
    "refunds": "Refunds reach the original payment method within 5 to 7 working days.",
    "support-hours": "Chat support is open from 9 AM to 9 PM IST on all days including Sundays.",
    "cod": "Cash on delivery is available for orders up to 5000 rupees.",
}


@mcp.tool()
def search_docs(query: str) -> list[dict]:
    """Search the company policy documents and return the passages that share words with the query."""
    words = set(query.lower().split())
    return [
        {"id": doc_id, "text": text}
        for doc_id, text in DOCS.items()
        if words & set(text.lower().replace(".", "").split())
    ]


async def main():
    async with Client(mcp) as client:
        result = await client.call_tool("search_docs", {"query": "is support open on sundays"})
        for hit in result.structured_content["result"]:
            print(hit["id"], "->", hit["text"])


asyncio.run(main())
```

```text
support-hours -> Chat support is open from 9 AM to 9 PM IST on all days including Sundays.
cod -> Cash on delivery is available for orders up to 5000 rupees.
```

A tool that returns a list is wrapped by the SDK as structured content of the form {"result": [...]} which is why the client reads structured_content["result"].

### 6.2 Intermediate example

The section 7 server adds ranking with BM25 and a top k limit and a team filter and a no match path. It also returns the source file and a score for each passage. The agent side builds a grounded prompt that asks the model to cite passage ids. The prompt is printed instead of being sent to a model so the code runs without an API key.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support agent at an Indian fintech connects to three MCP servers: a retrieval server over help centre articles and RBI circulars and a ticketing server and a customer data server. For a question about a failed UPI refund it searches the knowledge base for the refund timeline and quotes it with the article id. It then reads the customer's transaction from the data server. Both calls go through the same MCP client.

---

## 7. Code Implementation

### 7.1 Complete implementation

This retrieval server indexes HR policy chunks with BM25 from the rank-bm25 package. It returns the top passages with sources and hides finance documents from other teams. It also exposes each chunk as a resource for citation links.

```python
import asyncio
import re

from mcp import Client
from mcp.server.mcpserver import MCPServer
from rank_bm25 import BM25Okapi

mcp = MCPServer("hr-knowledge-base")

CHUNKS = [
    {"id": "leave-1", "team": "all", "source": "leave-policy.md",
     "text": "Every employee gets 24 days of paid leave per calendar year."},
    {"id": "leave-2", "team": "all", "source": "leave-policy.md",
     "text": "Up to 10 unused paid leave days can be carried forward to the next year."},
    {"id": "wfh-1", "team": "all", "source": "remote-work.md",
     "text": "Employees may work from home on up to 2 days per week with manager approval."},
    {"id": "pay-1", "team": "finance", "source": "salary-bands.md",
     "text": "Salary bands for 2026 are reviewed every April by the finance team."},
]

STOPWORDS = {"a", "an", "the", "is", "are", "of", "to", "on", "per", "can", "i", "my", "how", "many", "do", "be", "by", "for", "with", "up", "next"}


def tokenize(text: str) -> list[str]:
    return [w for w in re.findall(r"[a-z0-9]+", text.lower()) if w not in STOPWORDS]


INDEX = BM25Okapi([tokenize(c["text"]) for c in CHUNKS])


@mcp.tool()
def search_knowledge_base(query: str, team: str = "all", top_k: int = 2) -> list[dict]:
    """Search HR documents. Returns the best matching passages with their source file so answers can cite them."""
    scores = INDEX.get_scores(tokenize(query))
    allowed = [
        (score, chunk) for score, chunk in zip(scores, CHUNKS)
        if chunk["team"] in ("all", team) and score > 0
    ]
    allowed.sort(key=lambda pair: pair[0], reverse=True)
    return [
        {"id": c["id"], "source": c["source"], "score": round(float(s), 2), "text": c["text"]}
        for s, c in allowed[:top_k]
    ]


@mcp.resource("kb://chunk/{chunk_id}")
def get_chunk(chunk_id: str) -> str:
    """Full text of one passage for a citation link."""
    return next(c["text"] for c in CHUNKS if c["id"] == chunk_id)


def grounded_prompt(question: str, hits: list[dict]) -> str:
    if not hits:
        return f"Question: {question}\nNo matching documents. Reply that the policy does not cover this."
    context = "\n".join(f"[{h['id']}] ({h['source']}) {h['text']}" for h in hits)
    return (
        "Answer only from the passages below and cite the passage id in square brackets.\n"
        f"{context}\n\nQuestion: {question}"
    )


async def ask(client: Client, question: str, team: str = "all") -> None:
    result = await client.call_tool("search_knowledge_base", {"query": question, "team": team})
    hits = result.structured_content["result"]
    print(grounded_prompt(question, hits))
    print("-" * 40)


async def main():
    async with Client(mcp) as client:
        await ask(client, "How many paid leave days can I carry forward?")
        await ask(client, "When are salary bands reviewed?")
        await ask(client, "When are salary bands reviewed?", team="finance")
        citation = await client.read_resource("kb://chunk/leave-2")
        print("citation:", citation.contents[0].text)


if __name__ == "__main__":
    asyncio.run(main())
```

```text
Answer only from the passages below and cite the passage id in square brackets.
[leave-2] (leave-policy.md) Up to 10 unused paid leave days can be carried forward to the next year.
[leave-1] (leave-policy.md) Every employee gets 24 days of paid leave per calendar year.

Question: How many paid leave days can I carry forward?
----------------------------------------
Question: When are salary bands reviewed?
No matching documents. Reply that the policy does not cover this.
----------------------------------------
Answer only from the passages below and cite the passage id in square brackets.
[pay-1] (salary-bands.md) Salary bands for 2026 are reviewed every April by the finance team.

Question: When are salary bands reviewed?
----------------------------------------
citation: Up to 10 unused paid leave days can be carried forward to the next year.
```

### 7.2 Code explanation

- tokenize lowercases and splits text and removes stopwords so common words like is and on no longer create false matches.
- BM25Okapi scores each chunk by how often the query terms appear in it and how rare those terms are across all chunks.
- The team filter runs on the server before results are returned. A user from another team gets the no match path for salary bands while the finance team gets the passage.
- score > 0 drops chunks with no overlap at all. In production you tune a minimum score on real queries.
- Each result carries id and source and score. The id goes into the citation and the score helps debugging.
- grounded_prompt tells the model to answer only from the passages and gives it an explicit reply for the no match case so it does not invent a policy.
- kb://chunk/{chunk_id} is a resource template so a host can open the exact passage behind a citation.

### 7.3 Best coding practices

- In production take the team or tenant from the authenticated caller and not from a tool argument the model can change. It is an argument here only to keep the demo short.
- Write the tool description for the model. Say what the collection contains so the model knows when to call it.
- Return a small top k. Five good passages beat twenty mediocre ones that waste tokens and confuse the model.
- Always handle the empty result case explicitly.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- rank-bm25 for keyword scoring as used in this lesson.
- sentence-transformers to create embeddings for semantic search.
- FAISS and Chroma and Qdrant and pgvector to store and search embeddings at scale.
- The MCP Python SDK to wrap any of these in a server.

### 8.2 Frameworks

LlamaIndex and LangChain both have retrievers that you can call inside an MCP tool function. LangChain's MCP adapters package can also load MCP tools into a LangChain or LangGraph agent so the same retrieval server works there too. Those frameworks are covered later in the course.

### 8.3 Tools

MCP Inspector lets you call the search tool by hand with tricky queries and inspect the scores. Evaluation libraries such as Ragas measure retrieval quality with metrics like context precision and context recall.

### 8.4 When to use each

| Situation | Retrieval method |
|---|---|
| Exact terms such as error codes or policy numbers | BM25 keyword search |
| Questions phrased differently from the documents | Embedding based vector search |
| Mixed real world queries | Hybrid search that combines both scores and then a reranker |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Answers use current private documents the model was never trained on.
- Citations let users verify answers which builds trust.
- One retrieval server can serve many hosts and teams with a single access policy.

### 9.2 Drawbacks

- Bad chunking or a weak index gives wrong passages and a confident wrong answer.
- Every search adds a round trip and more input tokens.
- Retrieved text can contain prompt injection. A document that says ignore previous instructions is still just text and the agent must treat it as data.

### 9.3 Trade-offs

A fixed pipeline that always retrieves before answering is predictable but wastes a search on small talk. Agentic RAG lets the model decide and rewrite queries which improves hard questions but sometimes skips a search it needed. Many systems always retrieve for domain questions and let the model add extra searches.

### 9.4 Common mistakes

- Filtering documents by permission in the prompt instead of on the server.
- Returning whole documents instead of focused chunks so the useful line is buried.
- Not giving the model a clear instruction for the no match case so it falls back to guessing.

---

## 10. Best Practices

### 10.1 Industry standards

Ground answers in retrieved passages and show citations whenever facts matter. Enforce document permissions at retrieval time on the server. Evaluate retrieval separately from generation using a fixed set of test questions.

### 10.2 Optimization techniques

Use hybrid search and then a cross encoder reranker on the top 20 to pick the best 5. Add metadata filters such as document type or date. Keep chunks to a few hundred tokens with a small overlap so each one carries one idea.

### 10.3 Performance recommendations

Cache embeddings of frequent queries. Keep the index in memory or in a fast vector database. Return only the fields the model needs so the tool result stays small.

---

## 11. Real Company Usage

### 11.1 Google

Google's Vertex AI offers grounding with Google Search and with your own data stores so Gemini answers can cite sources.

### 11.2 OpenAI

OpenAI provides a file search tool backed by vector stores in its API. ChatGPT can also connect to remote MCP servers as connectors so a company can expose its own search server to it.

### 11.3 Anthropic

Anthropic created MCP and its Claude apps can connect to MCP servers such as Google Drive or internal search servers. Anthropic has also published work on contextual retrieval which adds a short context line to every chunk before indexing to improve search quality.

### 11.4 Microsoft

Microsoft 365 Copilot grounds answers in a user's own emails and files through Microsoft Graph and respects the same permissions the user has in SharePoint and Outlook.

### 11.5 Amazon

Amazon Bedrock Knowledge Bases provide managed RAG over documents in S3 with metadata filtering. AWS also publishes MCP servers so agents can query such knowledge bases through MCP.

### 11.6 Open source

The MCP servers ecosystem includes many retrieval servers built on vector databases such as Qdrant and Chroma. They show the same pattern as this lesson: a search tool in front of an index.

### 11.7 Production architecture

A typical production setup has an ingestion job that chunks and embeds documents with their permissions into a vector database. A stateless MCP retrieval server runs hybrid search and reranking and permission filtering. The agent host connects to it next to other MCP servers and shows citations in the UI.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an HR policy assistant retrieval server for your own college or company rules with at least 15 chunks from three documents and two access levels.

### 12.2 Step-by-step implementation

1. Split three short policy documents into chunks of two or three sentences each with an id and source and team.
2. Start from rag_full.py and replace CHUNKS with your data. Run it and check the top results for five test questions.
3. Write down the chunk you expected for each test question. Count how often it appears in the top 2. This is recall at 2.
4. Add one question that the documents do not answer and confirm the no match path is used.
5. Swap BM25 for sentence-transformers embeddings with a small model you already have and compare recall at 2.

### 12.3 Production-ready approach

For production move the index to a vector database and add hybrid search and a reranker. Read the caller's team from the OAuth token. Run the server over Streamable HTTP. Log each query with the returned ids and track recall on a growing test set.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is retrieval returning passages that share words with the question but answer a different question. In the beginner example cod matched a question about support hours for that reason. Look at scores and add stopword handling or semantic search.

### 13.2 Debugging techniques

When an answer is wrong check the retrieved passages first. If the right passage was not returned it is a retrieval problem. If it was returned and the model still got it wrong it is a prompt or generation problem. This single check saves hours.

### 13.3 Monitoring

Track the share of queries that hit the no match path and the average top score. A rising no match rate often means new topics that the index does not cover yet.

### 13.4 Logging

Log the query and the returned chunk ids with scores and the final answer under one request id. This lets you replay any bad answer.

### 13.5 Security

Apply permission filters on the server before ranking results are returned. Strip or flag instructions found inside documents. Never let the model pass its own tenant id.

### 13.6 Cost optimization

Return fewer and shorter chunks to cut input tokens. Cache results for repeated questions. Skip retrieval for messages that clearly do not need documents.

---

## 14. Summary

### 14.1 Key takeaways

- RAG with MCP puts the retriever behind an MCP tool so any host can search the same knowledge base.
- Return ranked passages with ids and sources so answers can cite them.
- Retrieval quality and server side permission filtering matter more than the model choice.

### 14.2 Important points to remember

- Always handle the no match case explicitly.
- Debug retrieval before generation.
- The next lesson covers agent planning where an agent breaks a goal into a sequence of steps.

### 14.3 Quick revision

A retrieval MCP server searches an index and returns top passages with sources. The agent answers only from them and cites them. The server enforces permissions and the no match path stops guessing. The next lesson covers agent planning.

