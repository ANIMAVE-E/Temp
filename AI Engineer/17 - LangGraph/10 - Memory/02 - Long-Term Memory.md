# Long-Term Memory

*AI Engineer › LangGraph › Memory* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/long-term-memory-2

Short-term memory from the previous topic belongs to one conversation thread. Long-term memory is different. It is stored outside any thread and can be recalled in a completely separate conversation with the same user days or weeks later.

LangGraph gives long-term memory its own interface called the Store. It is separate from the checkpointer that saves thread state. This topic covers how the Store is organised and how a node reads and writes it.

![A durable store outside any single thread recalled across separate future conversations](../images/long-term-memory-2/1786085646490-733516968.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A support agent remembered a customer's preferred delivery slot during one chat but asked again when the same customer came back a week later. The slot had only been saved in the thread's state. The team saved it in a Store under the customer's ID and every later conversation started with it already known.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Some facts should outlive one conversation. A stated preference or a dietary restriction or the user's language. Asking for them again in every chat annoys users and short-term memory cannot carry them across threads.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Long-term memory lets an agent recall durable facts in any future conversation for that user. It turns a chatbot that starts from zero each time into an assistant that knows its user.

---

## 2. Core Concepts

### 2.1 LangGraph's Store interface

The Store saves JSON-like dict values. Each value has a namespace and a key. put saves or replaces a value. get reads one value by namespace and key and returns None if it is missing. search lists values under a namespace prefix and can filter on fields. delete removes one value. None of this depends on a thread.

### 2.2 Namespacing by user or entity

A namespace is a tuple such as ("users", "user-42", "preferences"). Putting the user ID in the namespace keeps each user's memories apart and lets you list or delete everything for one user with a single prefix.

### 2.3 What genuinely belongs in long-term memory

Good candidates are facts that stay true across conversations. A diet or a preferred language or a home city or a standing instruction such as always reply in short points. Temporary details such as the item being discussed right now belong in short-term memory.

### 2.4 Combining short-term and long-term together

Most agents use both. The checkpointer keeps the flow of the current conversation. The Store supplies durable facts that a node reads at the start of each turn and adds to the prompt.

| Memory Type | Storage Mechanism | Keyed By |
|---|---|---|
| Short-term memory | Checkpointer passed to compile(checkpointer=...) | thread_id in the config |
| Long-term memory | Store passed to compile(store=...) | Namespace tuple and key such as the user ID |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using long-term memory**
> 
> - Compile the graph with a store as well as a checkpointer.
> - Pass the user ID at invoke time through context so the model never chooses it.
> - Inside a node use runtime.store.get or search to read the user's facts.
> - Add those facts to the prompt usually as a system message.
> - Use runtime.store.put when the user shares a new durable fact.

![LangGraph's Store interface put and get keyed by namespace](../images/long-term-memory-2/1786085648321-279084920.png)

---

## 4. Architecture & System Design

### 4.1 What belongs in long-term memory

Store only facts that stay useful over time. Each one should be small and clearly named so it can be read back and shown to the model without confusion.

![Genuinely long-term facts a user's stated preferences facts learned once and useful forever](../images/long-term-memory-2/1786085649905-387169555.png)

---

## 5. Examples

### 5.1 A simple example

InMemoryStore used directly outside any graph. put saves values and get reads one and search lists all keys under the namespace.

```python
from langgraph.store.memory import InMemoryStore

store = InMemoryStore()
namespace = ("users", "user-42", "preferences")

store.put(namespace, "diet", {"value": "vegetarian"})
store.put(namespace, "language", {"value": "Hindi"})

item = store.get(namespace, "diet")
print(item.key, "->", item.value)
print("All keys:", sorted(i.key for i in store.search(namespace)))
print("Missing key returns:", store.get(namespace, "city"))

```

```text
diet -> {'value': 'vegetarian'}
All keys: ['diet', 'language']
Missing key returns: None
```

### 5.2 A slightly bigger example

A graph node reads and writes the store through runtime.store. The user ID comes from the context passed to invoke. The node uses simple rules instead of a model so the example runs offline. user-42 shares a diet in conv-1 and it is recalled in conv-2. user-77 gets nothing.

```python
from dataclasses import dataclass
from langchain_core.messages import AIMessage
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.checkpoint.memory import InMemorySaver
from langgraph.store.memory import InMemoryStore
from langgraph.runtime import Runtime

@dataclass
class UserContext:
    user_id: str

def reply(state: MessagesState, runtime: Runtime[UserContext]) -> dict:
    namespace = ("users", runtime.context.user_id, "preferences")
    text = state["messages"][-1].content.lower()
    if "i am vegetarian" in text:
        runtime.store.put(namespace, "diet", {"value": "vegetarian"})
        return {"messages": [AIMessage(content="Noted. I will remember that.")]}
    saved = runtime.store.get(namespace, "diet")
    if saved:
        return {"messages": [AIMessage(content=f"Here is a {saved.value['value']} dinner idea")]}
    return {"messages": [AIMessage(content="Any diet I should know about before I suggest dinner?")]}

builder = StateGraph(MessagesState, context_schema=UserContext)
builder.add_node("reply", reply)
builder.add_edge(START, "reply")
builder.add_edge("reply", END)
graph = builder.compile(checkpointer=InMemorySaver(), store=InMemoryStore())

def chat(thread_id: str, user_id: str, text: str) -> str:
    result = graph.invoke(
        {"messages": [("human", text)]},
        {"configurable": {"thread_id": thread_id}},
        context=UserContext(user_id=user_id),
    )
    return result["messages"][-1].content

print("conv-1 user-42:", chat("conv-1", "user-42", "I am vegetarian"))
print("conv-2 user-42:", chat("conv-2", "user-42", "Suggest a dinner"))
print("conv-3 user-77:", chat("conv-3", "user-77", "Suggest a dinner"))

```

```text
conv-1 user-42: Noted. I will remember that.
conv-2 user-42: Here is a vegetarian dinner idea
conv-3 user-77: Any diet I should know about before I suggest dinner?
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A meal planning assistant stores each user's dietary restriction under that user's namespace. Every new conversation reads it first so the user never has to repeat that they are vegetarian or allergic to peanuts.

---

## 6. Code Implementation

The same pattern with a real model. The saved fact goes into a SystemMessage. This code needs an OPENAI_API_KEY.

```python
from dataclasses import dataclass
from langchain_core.messages import SystemMessage
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.checkpoint.memory import InMemorySaver
from langgraph.store.memory import InMemoryStore
from langgraph.runtime import Runtime

model = ChatOpenAI(model="gpt-4o-mini")

@dataclass
class UserContext:
    user_id: str

def call_model(state: MessagesState, runtime: Runtime[UserContext]) -> dict:
    namespace = ("users", runtime.context.user_id, "preferences")
    if "vegetarian" in state["messages"][-1].content.lower():
        runtime.store.put(namespace, "diet", {"value": "vegetarian"})
    saved = runtime.store.get(namespace, "diet")
    known = f"The user's diet is {saved.value['value']}." if saved else "No known diet preference."
    response = model.invoke([SystemMessage(content=f"You are a meal planner. {known}")] + state["messages"])
    return {"messages": [response]}

builder = StateGraph(MessagesState, context_schema=UserContext)
builder.add_node("call_model", call_model)
builder.add_edge(START, "call_model")
builder.add_edge("call_model", END)
graph = builder.compile(checkpointer=InMemorySaver(), store=InMemoryStore())

user = UserContext(user_id="user-42")
graph.invoke(
    {"messages": [("human", "I am vegetarian. Please remember that.")]},
    {"configurable": {"thread_id": "conv-1"}},
    context=user,
)
result = graph.invoke(
    {"messages": [("human", "Suggest a dinner idea for me")]},
    {"configurable": {"thread_id": "conv-2"}},
    context=user,
)
print(result["messages"][-1].content)

```

```text
How about a paneer tikka masala with jeera rice? It is fully vegetarian and ready in about 40 minutes.
```

The output above is a typical answer and the wording will vary. The important part is that conv-2 is a brand new thread and the model still knew the diet because it came from the Store.

---

## 7. Libraries & Ecosystem

- InMemoryStore from langgraph.store.memory for development and tests.
- Runtime from langgraph.runtime which gives a node runtime.store and runtime.context.
- Durable stores such as PostgresStore from the langgraph-checkpoint-postgres package for production.
- An index setting with an embedding model which turns on semantic search over memories. Memory Retrieval later in this module covers that.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Recalls durable facts across separate conversations.
- Namespaces keep each user's memories apart.
- Works alongside the checkpointer with each handling a different scope.

### 8.2 Limitations

- InMemoryStore loses everything when the process restarts.
- Deciding what deserves long-term storage is a design choice and storing too much makes recall noisy.
- Saved facts can go stale so they need a way to be updated or deleted.

### 8.3 Alternatives to consider

To keep checkpoints durable across restarts see Module 11 Checkpointing. Module 22 Persistence covers database backends in more depth. To find relevant memories by meaning instead of by exact key see Memory Retrieval later in this module.

---

## 9. Best Practices

- Put a stable user ID in every namespace.
- Pass the user ID through context and never let the model choose it.
- Store small durable facts and not whole conversations.
- Use a durable store such as PostgresStore in production.

---

## 10. Real Company Usage

Assistants such as ChatGPT offer a memory feature that remembers user preferences across chats and lets users view and delete what was saved. The same idea applies to your own agents.

Teams decide early which facts belong in long-term memory and which stay in the thread.

Long-term memory often holds personal data. Under India's Digital Personal Data Protection Act 2023 and similar laws users can ask for their data to be erased so plan for listing and deleting a user's memories.

---

## 11. Hands-on Project

Here is a small memory layer on top of the Store. Each user's memories carry a kind field. search filters by kind and a prefix search lists everything for one user so it can be deleted on request.

```python
from langgraph.store.memory import InMemoryStore

store = InMemoryStore()

def remember(user_id: str, key: str, value: str, kind: str) -> None:
    store.put(("users", user_id, "memories"), key, {"value": value, "kind": kind})

remember("user-asha", "language", "Hindi", "preference")
remember("user-asha", "diet", "vegetarian", "preference")
remember("user-asha", "city", "Indore", "fact")
remember("user-ravi", "language", "Tamil", "preference")

def recall(user_id: str, kind: str | None = None) -> dict:
    items = store.search(("users", user_id), filter={"kind": kind} if kind else None)
    return dict(sorted((item.key, item.value["value"]) for item in items))

print("Asha preferences:", recall("user-asha", "preference"))
print("Ravi everything:", recall("user-ravi"))

for item in store.search(("users", "user-asha")):
    store.delete(item.namespace, item.key)
print("Asha after delete:", recall("user-asha"))
print("Ravi untouched:", recall("user-ravi"))

```

```text
Asha preferences: {'diet': 'vegetarian', 'language': 'Hindi'}
Ravi everything: {'language': 'Tamil'}
Asha after delete: {}
Ravi untouched: {'language': 'Tamil'}
```

Each user's memories stayed apart because the user ID is part of the namespace. Deleting everything under Asha's prefix did not touch Ravi. Note that search returns at most 10 items by default so pass a larger limit when a user has many memories.

---

## 12. Production Tips & Debugging

- Always namespace by a stable user or entity ID so nothing is shared by accident.
- Switch from InMemoryStore to a durable store before going to production.
- Log store writes so you can see what the agent decided to remember.
- Give users a way to see and delete what was saved.

> **Common mistake**
> 
> Using InMemoryStore in production and expecting memories to survive a restart. It lives only in the running process just like InMemorySaver. Another common mistake is taking the user ID from the model or from user text which lets one user read another user's memories.

---

## 13. Summary

Long-term memory uses LangGraph's Store to keep durable facts in namespaces usually keyed by user so they can be recalled in any later conversation.

- It is separate from short-term memory which stays inside one thread.
- Use a durable store in production and decide carefully what is worth saving.
- The next topic Conversation Memory looks closer at managing the messages of an ongoing multi-turn conversation.

