# Memory Retrieval

*AI Engineer › LangGraph › Memory* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/memory-retrieval

Long-Term Memory covered storing facts with store.put and retrieving one with store.get using an exact known key. Memory Retrieval looks at the fuller picture how a graph actually decides which stored memories are relevant to include for a given conversation once there are genuinely many of them.

For a small number of clearly keyed facts the exact lookup you already know works fine. Once memory grows into many entries or relevance is not a matter of an exact key a different approach is needed. LangGraph's Store can filter by fields and can also run semantic search when it is given an embedding model. Module 18 RAG Integration later covers the same retrieval ideas over large document collections.

![Many stored memories finding the relevant few only those included in the prompt](../images/memory-retrieval/1786085964933-996588014.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A personal assistant agent accumulated dozens of stored facts about a user over months preferences past requests stated goals. Retrieving all of them on every turn was wasteful and confusing to the model. Retrieving only the handful genuinely relevant to the current question produced far better more focused answers.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Once long-term memory accumulates many entries including all of them in every prompt becomes wasteful and can even confuse the model with irrelevant information.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Deliberate memory retrieval finds and includes only the memories genuinely relevant to the current conversation keeping prompts focused as stored memory grows.

---

## 2. Core Concepts

### 2.1 Exact key lookup for known facts

When you know exactly what fact you need like a specific preference under a known key store.get already covered in Long-Term Memory is simple and sufficient.

### 2.2 Listing and filtering for broader retrieval

For retrieving several related facts without knowing every exact key use store.search with a namespace prefix. Its filter argument matches fields inside the stored value such as filter={"category": "health"}. Watch the limit argument. It defaults to 10 so a namespace with more facts than that silently returns only the first ten unless you raise it.

### 2.3 Semantic search for fuzzy relevance

When relevance is about meaning rather than an exact key use semantic search. Create the store with an index config that names an embedding model and the vector size. Then pass query="..." to store.search and each result comes back with a similarity score. Module 18 RAG Integration covers embeddings and vector search in full depth.

### 2.4 Choosing the right retrieval approach

The right approach scales with genuine need: exact lookup for a few known facts listing for a handful of related ones semantic search once memory grows large and relevance gets genuinely fuzzy.

| Retrieval Need | Right Approach |
|---|---|
| One specific known fact | store.get with an exact key |
| Several related facts under a namespace | store.search with filter and a suitable limit |
| Fuzzy meaning-based relevance across many memories | store.search with query on a store created with an index config |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow choosing a memory retrieval approach**
> 
> - If you know the exact key for a needed fact use store.get directly.
> - If you need several related facts use store.search on the namespace with a filter on a category field.
> - If relevance depends on meaning create the store with an embedding index and search with query.
> - Include only the retrieved relevant memories in the prompt not the entire stored history.

![Retrieval method exact key lookup for simple facts versus semantic search for fuzzy relevance](../images/memory-retrieval/1786085966993-17655398.png)

---

## 4. Architecture & System Design

### 4.1 A preview of Module 18 RAG Integration

Memory retrieval here covers a few key-value facts while Module 18 RAG Integration covers the fuller semantic search machinery needed for retrieving relevant content from many documents.

![Memory retrieval here handling a few key-value facts versus Module 18's semantic search over many documents](../images/memory-retrieval/1786085968569-331372700.png)

---

## 5. Examples

### 5.1 A simple example

Exact key retrieval for one known preference the simplest and most common case.

### 5.2 A slightly bigger example

Using semantic search on the Store. The store is created with an index config so every value is embedded when it is saved and search can rank facts by meaning. This needs an OpenAI API key for the embedding model.

```python
from langchain.embeddings import init_embeddings
from langgraph.store.memory import InMemoryStore

store = InMemoryStore(
    index={
        "embed": init_embeddings("openai:text-embedding-3-small"),
        "dims": 1536,
        "fields": ["value"],
    }
)
namespace = ("facts", "user-77")
store.put(namespace, "diet", {"category": "health", "value": "vegetarian and avoids dairy"})
store.put(namespace, "allergy", {"category": "health", "value": "allergic to peanuts"})
store.put(namespace, "trip", {"category": "travel", "value": "planning a trip to Goa in December"})

results = store.search(namespace, query="what food should I cook tonight", limit=2)
for item in results:
    print(item.key, round(item.score, 3), item.value["value"])
```

With a real embedding model the diet and allergy facts should rank above the Goa trip for a question about cooking even though no word in the query matches the word category or health. The fields option tells the store which part of the value to embed.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A healthcare intake assistant retrieved only the specific patient facts relevant to the current visit type filtering a larger set of stored patient history by relevant category rather than dumping the patient's entire historical record into every single conversation.

---

## 6. Code Implementation

Retrieving only the health facts under a user's namespace with the filter argument of store.search.

```python
from langgraph.store.memory import InMemoryStore

store = InMemoryStore()
namespace = ("facts", "user-77")

store.put(namespace, "diet", {"category": "health", "value": "vegetarian"})
store.put(namespace, "allergy", {"category": "health", "value": "peanuts"})
store.put(namespace, "favorite_color", {"category": "preference", "value": "blue"})

health_facts = store.search(namespace, filter={"category": "health"}, limit=20)

for item in health_facts:
    print(item.key, "->", item.value["value"])

print("Total facts stored:", len(store.search(namespace, limit=100)))
```

Output: diet -> vegetarian then allergy -> peanuts then Total facts stored: 3. The filter runs inside the store so you do not need to pull every fact into Python and filter it yourself.

---

## 7. Libraries & Ecosystem

- LangGraph's Store interface: put get search and delete. InMemoryStore for development and PostgresStore or RedisStore for production.
- The filter argument of store.search for matching fields like a category or tag inside stored values.
- The index config of a store plus the query argument of store.search for embedding-based semantic search.
- Runtime from langgraph.runtime which gives a node access to runtime.store and runtime.context.
- Module 18 RAG Integration covering embeddings and semantic search over large document collections.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Keeps prompts focused on genuinely relevant memory avoiding wasted tokens on irrelevant stored facts.
- Exact lookup and simple filtering cover the majority of real memory retrieval needs without extra complexity.
- Scales naturally toward semantic search once genuine need for fuzzy relevance arises.

### 8.2 Limitations

- Simple filtering by category or tag does not capture genuinely fuzzy meaning-based relevance.
- Deciding what counts as relevant for a given turn is a real design judgment not automatic.
- store.search returns at most 10 results by default so a larger memory needs an explicit limit.

### 8.3 Alternatives to consider

For genuinely large-scale meaning-based retrieval across many documents or facts Module 18 RAG Integration covers the full embedding and semantic search machinery needed for that.

---

## 9. Best Practices

- Start with exact key lookup or simple category filtering reaching for semantic search only once genuinely needed.
- Tag or categorize stored facts deliberately making simple filtering effective without needing embeddings.
- Retrieve only what is genuinely relevant to the current turn not the user's entire stored memory indiscriminately.

---

## 10. Real Company Usage

Most production agents with long-term memory rely on simple well-tagged exact lookup and filtering reserving semantic search specifically for genuinely large-scale or fuzzy-relevance retrieval needs.

Teams design their memory storage schema including categories and tags with retrieval needs in mind from the start rather than retrofitting filtering logic later.

The decision to invest in semantic search infrastructure is typically driven by real observed limitations of simpler filtering not adopted preemptively.

---

## 11. Hands-on Project

Here is a working graph retrieving only topic-relevant facts from a larger stored memory set. It uses the LangGraph 1.x Runtime object to reach the store and reads the user id from the run context instead of hardcoding it.

```python
from dataclasses import dataclass
from typing import TypedDict, Annotated
from langgraph.graph.message import add_messages
from langchain_core.messages import HumanMessage, SystemMessage
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END
from langgraph.store.memory import InMemoryStore
from langgraph.runtime import Runtime

model = ChatOpenAI(model="gpt-4o-mini")
store = InMemoryStore()
store.put(("facts", "user-77"), "diet", {"category": "health", "value": "vegetarian, avoids dairy"})
store.put(("facts", "user-77"), "budget", {"category": "travel", "value": "prefers budget-friendly options"})
store.put(("facts", "user-77"), "favorite_color", {"category": "preference", "value": "green"})

@dataclass
class Context:
    user_id: str

class State(TypedDict):
    messages: Annotated[list, add_messages]
    topic_category: str

def call_model(state: State, runtime: Runtime[Context]) -> dict:
    namespace = ("facts", runtime.context.user_id)
    items = runtime.store.search(namespace, filter={"category": state["topic_category"]})
    relevant = [item.value["value"] for item in items]
    print("Facts sent to the model:", relevant)
    context = SystemMessage(content=f"Relevant known facts: {relevant}")
    response = model.invoke([context] + state["messages"])
    return {"messages": [response]}

builder = StateGraph(State, context_schema=Context)
builder.add_node("call_model", call_model)
builder.add_edge(START, "call_model")
builder.add_edge("call_model", END)

graph = builder.compile(store=store)
result = graph.invoke(
    {"messages": [HumanMessage(content="Suggest a dinner recipe for me")], "topic_category": "health"},
    context=Context(user_id="user-77"),
)
print(result["messages"][-1].content)
```

Run this script and check the printed lines. The first line shows Facts sent to the model: ['vegetarian, avoids dairy']. Only the health fact reached the prompt while the travel and colour facts stayed out. Then the model's dinner suggestion follows.

---

## 12. Production Tips & Debugging

- Design a clear category or tag scheme for stored facts from the start making simple filtering effective.
- Measure how often irrelevant memories get included in a prompt a sign filtering needs improvement.
- Move to semantic search with an embedding index only once simple filtering genuinely proves insufficient for real retrieval needs.

> **Common mistake**
> 
> Retrieving and including every single stored long-term memory in every prompt regardless of relevance wasting tokens and potentially confusing the model with unrelated facts instead of filtering for what is genuinely relevant to the current turn.

---

## 13. Summary

Memory retrieval finds and includes only the memories genuinely relevant to a given turn scaling from exact key lookup up to fuzzy meaning-based semantic search as genuine need grows.

- Start simple exact lookup or category filtering before reaching for more complex retrieval.
- This completes the Memory module. Module 18 RAG Integration covers embeddings and vector search over large document collections in full depth.
- The next module Checkpointing covers the underlying persistence mechanism in full depth.

