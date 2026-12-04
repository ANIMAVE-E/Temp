# Graph RAG

*AI Engineer › RAG & Vector Search › Advanced RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/graph-rag

The previous lesson covered fusion RAG which merges several text searches. This lesson covers Graph RAG. It first turns your documents into a graph of entities and relationships and then retrieves through that graph instead of only through text chunks.

![A knowledge graph used for retrieval instead of just vectors capturing relationships between entities as in Graph RAG](../images/graph-rag/1785845218461-240495375.png)

*This is exactly what Graph RAG does: it uses graph structure to capture relationships that plain vector search would miss.*

---

## 1. Introduction

### 1.1 What is it?

Graph RAG is a family of RAG methods that use a graph as the retrieval index. An LLM reads each chunk and extracts entities such as people and companies and places and the relationships between them. These become nodes and edges. At question time the system finds the relevant entities and walks their connections to build context for the answer.

The best known version is Microsoft Research's GraphRAG published in 2024. It adds one more idea. It groups the graph into communities of closely linked entities and asks an LLM to write a summary report for each community. Those reports let it answer whole dataset questions such as what are the main themes across these documents.

### 1.2 Why does it exist?

Vector search finds chunks that look similar to the question. It struggles in two cases. The first is questions that need facts spread across several chunks and linked through shared entities. The second is global questions about a whole corpus where no single chunk contains the answer. A graph stores the links explicitly and community summaries cover the whole corpus.

### 1.3 Why should you learn it?

Graph RAG is one of the most discussed RAG upgrades since 2024 and a common interview topic. This lesson gives the overview. Knowledge graph RAG later in this module covers querying a graph with Cypher and the dedicated Graph RAG module covers entity extraction and graph construction and traversal in depth.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A family WhatsApp group has hundreds of messages about a wedding. Searching for a single message will not tell you who is related to whom or what the main open tasks are. A family tree drawn on paper with groups for the bride's side and the groom's side and a short note for each group answers both kinds of questions at once. Graph RAG builds that tree and those notes from your documents.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fintech analyst asks where the founder of the company that launched KaroCard was born. The launch is in a product note and the founder is in a press release and the birthplace is in an interview. No single chunk has all three facts so vector search returns pieces that do not connect. A graph links KaroCard to PayKaro to Asha Rao to Mysuru so the chain can be followed directly.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a graph the system must hope that retrieval finds every linked chunk or fall back to slow multi step retrieval. Without community summaries it cannot answer questions about the whole collection at all because top k retrieval only ever sees a few chunks.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Graph RAG | RAG that retrieves through a graph of entities and relationships built from the documents |
| Entity | A node in the graph such as a person or company or product or place |
| Relationship | A labelled edge between two entities such as FOUNDED or BORN_IN |
| Triple | One fact written as head and relation and tail such as Asha Rao FOUNDED PayKaro |
| Community | A group of entities that are more connected to each other than to the rest of the graph |
| Community report | An LLM written summary of one community used for global questions |
| Local search | Answering a question about specific entities using their neighbourhood in the graph |
| Global search | Answering a whole corpus question by combining community reports |

### 3.2 Fundamental principles

The graph is built at indexing time and used at query time. In the diagram PayKaro links to its founder and the founder links to a birthplace. Relationships are first class data so following them is a lookup rather than a guess.

![A knowledge graph with Company connected to Founder with Born In relationship and Company connected to Product with Launched In relationship](../images/graph-rag/1785794536003-398179064.png)

*This explicit relationship structure is exactly what distinguishes a knowledge graph from the plain text chunks used in vector-based retrieval covered in earlier modules.*

### 3.3 Important components

- An extraction step where an LLM reads each chunk and outputs entities and relationships. GraphRAG also extracts short descriptions and claims.
- A graph store. This can be an in memory graph or a graph database such as Neo4j or a set of Parquet files as in Microsoft's GraphRAG.
- Community detection. Microsoft's GraphRAG uses the hierarchical Leiden algorithm to find communities at several levels.
- Community reports written by an LLM for each community.
- Query engines for local search and global search.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Split documents into chunks.
> - Ask an LLM to extract entities and relationships from every chunk.
> - Merge duplicate entities and build the graph.
> - Detect communities and write a report for each one.
> - For a specific question run local search. Match entities in the question and collect their neighbours and relationships and source chunks.
> - For a whole corpus question run global search. Ask the LLM to answer from each community report and then combine the partial answers.

### 4.2 Internal processing

Local search starts from the entities named in the question and walks the edges around them. For who founded the company that launched KaroCard it moves from KaroCard back along LAUNCHED to PayKaro and back along FOUNDED to Asha Rao. The facts on that path become the context.

Global search is a map reduce step. Each community report is asked the question separately and returns a partial answer with a helpfulness score. The best partial answers are then combined into one final answer.

![A query who founded the company traversing graph relationships following Company to Founder edge producing founder name as answer](../images/graph-rag/1785794537462-133641985.png)

*This traversal-based answering is exactly what makes Graph RAG well suited to relationship-heavy questions that plain text retrieval handles less directly.*

### 4.3 Data flow

A vector database stores chunks and embeddings and returns the most similar chunks. A graph index stores entities and relationships and community reports and returns connected facts or summaries. Many systems keep both and link each graph entity back to the chunks it came from.

![A retrieval source comparison with vector database unstructured text chunks and knowledge graph structured entities and relationships](../images/graph-rag/1785794538870-889550405.png)

*This structural difference is exactly why Graph RAG excels at certain questions that vector-based retrieval covered throughout earlier modules handles less naturally.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Multi hop questions fit graphs naturally because each hop is just one edge. That is why Graph RAG often beats plain vector search on relationship questions while plain vector search stays better for questions answered by one passage.

![A multi-hop question covered in an earlier module having graph traversal naturally follow connected facts](../images/graph-rag/1785794540287-521607073.png)

*This natural fit between multi-hop reasoning and graph traversal is exactly why Graph RAG often outperforms plain text retrieval on relationship-heavy questions.*

### 5.2 Component interaction

- Graph RAG addresses the same need as multi hop retrieval from the Retrieval module but stores the links ahead of time instead of discovering them during the query.
- Graph results can be fused with vector results using RRF from the previous lesson.
- Knowledge graph RAG later in this module goes deeper into querying graph databases with Cypher.
- Agentic RAG in the next lesson can treat graph search as one tool among several.

### 5.3 Scalability considerations

Indexing is the expensive part. Every chunk needs at least one LLM extraction call and every community needs a report. For a large corpus this costs far more than embedding the same text. Microsoft later released LazyGraphRAG which delays most summarisation until query time to cut this indexing cost.

### 5.4 Where it fits in production

Graph RAG fits domains full of named entities and links such as company filings and research papers and support tickets and investigation reports. It also fits teams that need summaries across a whole document collection. It is overkill for a small FAQ bot.

---

## 6. Examples

### 6.1 Beginner example

Start with a graph stored as a dictionary and follow two edges by hand.

```python
graph = {
    "PayKaro": {"founded_by": "Asha Rao", "launched": "KaroCard"},
    "Asha Rao": {"born_in": "Mysuru"},
}

founder = graph["PayKaro"]["founded_by"]
birthplace = graph[founder]["born_in"]
print(f"{founder} founded PayKaro and was born in {birthplace}")
```

Output:

```text
Asha Rao founded PayKaro and was born in Mysuru
```

### 6.2 Intermediate example

In a real pipeline an LLM extracts the triples from text. This function uses OpenAI structured output to return a typed list of triples for one chunk. It needs an API key so run it in your own project. Run it on every chunk and merge entities with the same name to build the graph.

```python
from openai import OpenAI
from pydantic import BaseModel

client = OpenAI()
MODEL = "gpt-5-mini"


class Triple(BaseModel):
    head: str
    relation: str
    tail: str


class Extraction(BaseModel):
    triples: list[Triple]


def extract_triples(chunk: str) -> list[Triple]:
    response = client.responses.parse(
        model=MODEL,
        instructions=(
            "Extract facts as (head, relation, tail) triples. "
            "Use full entity names and UPPER_SNAKE_CASE relations such as FOUNDED or BORN_IN."
        ),
        input=chunk,
        text_format=Extraction,
    )
    return response.output_parsed.triples if response.output_parsed else []


chunk = "PayKaro was founded by Asha Rao in Bengaluru. Its first product KaroCard runs on RuPay."
for t in extract_triples(chunk):
    print(t.head, t.relation, t.tail)
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> LinkedIn published a 2024 SIGIR paper on customer service question answering where support tickets were turned into a knowledge graph and retrieved through it. They reported that this cut the median time to resolve an issue by about 28.6 percent in their deployment. It is a good example of graphs built from semi structured business data rather than from encyclopedia text.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable Graph RAG core using networkx. It builds a graph from triples and answers a three hop question by following typed edges. It shows the local context an LLM would receive for one entity and finds the communities that GraphRAG would summarise for global search. networkx offers Louvain here which is a close relative of the Leiden algorithm used by GraphRAG.

```python
import networkx as nx
from networkx.algorithms.community import louvain_communities

TRIPLES = [
    ("Asha Rao", "FOUNDED", "PayKaro"),
    ("Asha Rao", "BORN_IN", "Mysuru"),
    ("PayKaro", "LAUNCHED", "KaroCard"),
    ("PayKaro", "HEADQUARTERED_IN", "Bengaluru"),
    ("KaroCard", "RUNS_ON", "RuPay"),
    ("Vikram Shah", "FOUNDED", "ShipFast"),
    ("Vikram Shah", "BORN_IN", "Nagpur"),
    ("ShipFast", "HEADQUARTERED_IN", "Pune"),
    ("ShipFast", "PARTNERED_WITH", "PayKaro"),
]

G = nx.MultiDiGraph()
for head, relation, tail in TRIPLES:
    G.add_edge(head, tail, relation=relation)


def follow(start, path):
    nodes = {start}
    for direction, relation in path:
        nxt = set()
        for node in nodes:
            edges = G.out_edges(node, data=True) if direction == ">" else G.in_edges(node, data=True)
            for u, v, data in edges:
                if data["relation"] == relation:
                    nxt.add(v if direction == ">" else u)
        nodes = nxt
    return sorted(nodes)


def local_context(entity):
    edges = list(G.out_edges(entity, data=True)) + list(G.in_edges(entity, data=True))
    return sorted(f"{u} {d['relation']} {v}" for u, v, d in edges)


print("Local search: where was the founder of the company that launched KaroCard born?")
path = [("<", "LAUNCHED"), ("<", "FOUNDED"), (">", "BORN_IN")]
print("  answer:", follow("KaroCard", path))
print("  context for PayKaro:")
for fact in local_context("PayKaro"):
    print("   ", fact)

print("Global search: communities that would each get an LLM summary")
for i, group in enumerate(louvain_communities(G.to_undirected(), seed=42), start=1):
    print(f"  community {i}:", sorted(group))
```

Output:

```text
Local search: where was the founder of the company that launched KaroCard born?
  answer: ['Mysuru']
  context for PayKaro:
    Asha Rao FOUNDED PayKaro
    PayKaro HEADQUARTERED_IN Bengaluru
    PayKaro LAUNCHED KaroCard
    ShipFast PARTNERED_WITH PayKaro
Global search: communities that would each get an LLM summary
  community 1: ['Asha Rao', 'Bengaluru', 'Mysuru', 'PayKaro']
  community 2: ['KaroCard', 'RuPay']
  community 3: ['Nagpur', 'Pune', 'ShipFast', 'Vikram Shah']
```

### 7.2 Code explanation

- TRIPLES are the facts an LLM extraction step would produce. Each becomes a directed edge with a relation label.
- follow walks a path of steps. A step with  goes forwards. KaroCard back along LAUNCHED gives PayKaro and back along FOUNDED gives Asha Rao and forward along BORN_IN gives Mysuru.
- local_context lists every fact touching one entity. In local search these facts plus their source chunks are pasted into the prompt.
- louvain_communities groups tightly linked entities. The PayKaro group and the ShipFast group and the card network group would each get an LLM written report.

### 7.3 Best coding practices

- Fix a list of allowed entity types and relation names before extraction so the graph stays consistent.
- Merge duplicates such as PayKaro and PayKaro Pvt Ltd during graph building.
- Keep a link from every node and edge back to its source chunk for citations.
- Use a graph database for anything beyond a toy graph.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Microsoft graphrag. The open source implementation of GraphRAG with indexing and local and global search.
- neo4j-graphrag for Python. Neo4j's package for building graphs from text and retrieving from Neo4j.
- LightRAG. A lighter open source graph based RAG from the University of Hong Kong that combines entity level and theme level retrieval.
- LlamaIndex PropertyGraphIndex and LangChain graph integrations for building graph retrievers inside those frameworks.

### 8.2 Frameworks

Graph databases such as Neo4j and Amazon Neptune and Memgraph store the graph and run traversals. Many also store vector embeddings on nodes so one query can combine similarity search and graph walks.

### 8.3 Tools

Graph visualisers such as Neo4j Bloom or Gephi help you spot extraction mistakes. Ragas and similar tools measure whether graph context improves answer correctness over plain vector context.

### 8.4 When to use each

Use local graph search for questions about specific entities and their links. Use global search for themes and summaries across the corpus. Keep plain vector search for single passage factual questions where a graph adds cost without benefit.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Answers multi hop relationship questions by following stored edges.
- Answers whole corpus questions through community reports which top k vector search cannot do.
- Gives explainable answers because the path through the graph can be shown.

### 9.2 Drawbacks

- Indexing needs many LLM calls and is slow and costly.
- Extraction errors and duplicate entities silently corrupt the graph.
- Updating the graph when documents change is harder than re-embedding a chunk.
- Adds little for simple lookup questions.

### 9.3 Trade-offs

Graph RAG trades a large upfront indexing cost for better answers on relationship questions and corpus level questions. If your users mostly ask single fact questions the cost is not worth it.

### 9.4 Common mistakes

- Building a graph for a domain with few meaningful relationships.
- Letting the LLM invent relation names freely so the same link appears under many names.
- Dropping the vector index entirely when many questions are still simple lookups.
- Running full GraphRAG indexing on a large corpus without first estimating the LLM bill on a sample.

---

## 10. Best Practices

### 10.1 Industry standards

Most production systems use a hybrid. A vector index handles most questions and a graph index handles relationship and summary questions. Each graph node links back to its source chunks.

### 10.2 Optimization techniques

Use a smaller model for extraction and a stronger one for community reports. Index a sample first to tune prompts. Consider LazyGraphRAG style approaches when indexing cost is the main barrier.

### 10.3 Performance recommendations

Build a question set that mixes single fact and multi hop and global questions. Compare vector only and graph only and hybrid setups on each type separately rather than on one blended score.

---

## 11. Real Company Usage

### 11.1 Where the idea comes from

Microsoft Research published From Local to Global by Darren Edge and colleagues in April 2024 and open sourced the graphrag library in July 2024. It showed that community reports gave more comprehensive and diverse answers than vector RAG on global sensemaking questions over large text collections.

### 11.2 Published deployments

LinkedIn described a knowledge graph based RAG system for customer service in a 2024 SIGIR paper and reported a large drop in issue resolution time. Neo4j publishes the neo4j-graphrag package and many reference designs for graph based retrieval on its own database.

### 11.3 Production architecture

A typical production design runs an offline pipeline that extracts entities and relationships and writes them to a graph database with links to source chunks. At query time a router sends entity questions to graph search and simple questions to vector search and the results can be fused before generation.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small Graph RAG system over 20 news articles about Indian startups and compare it with vector RAG.

### 12.2 Step-by-step implementation

1. Chunk the articles and run the extraction function from section 6.2 on every chunk.
2. Merge duplicate entity names and load the triples into networkx or Neo4j.
3. Write ten relationship questions such as who invested in the company founded by a given person.
4. Answer them with vector RAG and with graph local search using the code in section 7.
5. Detect communities and write a one paragraph report for each with an LLM. Ask two global questions and compare answers.

### 12.3 Production-ready approach

A production ready version runs extraction as a scheduled pipeline with entity resolution and quality checks. It stores the graph in a database with access control and keeps a vector index for simple questions.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is duplicate entities. Asha Rao and A. Rao and Ms Rao become three nodes so paths break. Normalise names and run an entity resolution step after extraction.

### 13.2 Debugging techniques

When an answer is wrong print the traversal path and the triples it used. Check each triple against its source chunk. Most errors come from a missing or wrongly extracted edge rather than from the traversal itself.

### 13.3 Monitoring

Track node and edge counts after each indexing run and the share of questions where no entity in the question matched the graph. A rise in no match usually means new topics or broken extraction.

### 13.4 Logging

Log matched entities and traversal paths and the community reports used for every answer so you can explain and audit it later.

### 13.5 Security

Graph edges can reveal links that no single document shows. Keep document level permissions on nodes and edges and filter the graph walk by the user's access. Otherwise a user may infer facts from documents they cannot open.

### 13.6 Cost optimization

Indexing dominates cost. Extract only from documents that matter and cache extraction results so unchanged chunks are never processed twice. Re-index incrementally rather than rebuilding the whole graph.

---

## 14. Summary

### 14.1 Key takeaways

- Graph RAG extracts entities and relationships from documents and retrieves through the resulting graph.
- Local search follows edges around named entities. Global search combines LLM written community reports.
- It is strong for relationship and corpus level questions and costly to index.

### 14.2 Important points to remember

- Control entity types and relation names and resolve duplicates.
- Keep a vector index alongside the graph for simple questions.
- The next lesson covers agentic RAG where an agent chooses tools such as vector search or graph search step by step.

### 14.3 Quick revision

Graph RAG builds a graph of entities and relationships from documents. Local search walks edges around the entities in a question. Global search uses community reports to answer questions about the whole corpus. The next lesson covers agentic RAG where an agent decides which retrieval tools to call and when to stop.

