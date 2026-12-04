# Chat History

*AI Engineer › LangGraph › Messages* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/chat-history

The previous topic Message History looked at the messages list growing inside a graph run. Chat history is the next step. It is the history of one specific conversation saved and loaded again across many separate calls to the graph. Those calls can be minutes or hours or days apart.

This matters because a real chat app never runs a whole conversation in one invoke call. A user sends a message and gets a reply. Later they come back and send another. Chat history is what lets the second call remember the first.

![Chat history tied to a specific conversation retrieved and continued across separate calls](../images/chat-history/1786065633319-695020143.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team's chatbot worked fine within a single test script but forgot everything the moment a real user closed and reopened the chat widget since each API call started with a fresh empty messages list. Persisting chat history by a conversation identifier fixed this letting the graph pick up exactly where the last call left off.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A real conversation happens across many separate requests over time not one continuous function call. Without persisting history between those requests every new message would arrive with no memory of what came before.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Chat history persists a specific conversation across separate calls letting a user return later and have the graph remember exactly where things left off.

---

## 2. Core Concepts

### 2.1 A conversation identifier

To load the right history for the right user you need a unique key for each conversation. LangGraph calls it thread_id and you pass it in the config of every call like this: config = {"configurable": {"thread_id": "user-42"}}.

### 2.2 Persisting between separate invocations

Without a checkpointer graph state exists only while one invoke call runs and is thrown away when it returns. Chat history has to be saved somewhere at the end of each call and loaded again at the start of the next one.

### 2.3 LangGraph's checkpointer handles this directly

A LangGraph checkpointer does exactly this. You pass it to compile and LangGraph saves a checkpoint of the state after each step. The next call with the same thread_id starts from the latest checkpoint. Module 11 Checkpointing covers checkpointers in full depth.

### 2.4 Message history versus chat history

Message history is the list inside state. Chat history is that same list saved per thread_id by a checkpointer so it survives between calls. The reducer still matters: the new HumanMessage you pass in is merged into the saved list by add_messages. That is why you send only the new message on each call and not the whole history.

| Concept | Scope |
|---|---|
| Message history | The messages list in state during a run |
| Chat history | That list saved per thread_id by a checkpointer and loaded on every later call |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow persisting chat history**
> 
> - Compile the graph with a checkpointer such as MemorySaver (current releases also export it under the name InMemorySaver).
> - Give each conversation a unique thread_id in the config.
> - On each call pass only the new message. LangGraph loads the saved state for that thread_id and add_messages appends the new message to it.
> - A different thread_id starts a separate conversation with an empty history.

![thread_id identifying one specific conversation keeping separate users' chats apart](../images/chat-history/1786065635420-629339074.png)

---

## 4. Architecture & System Design

### 4.1 Within one run versus across many runs

Message history covers the accumulation within a single graph run. Chat history extends that same idea across many separate runs of the same conversation over time.

![Message history within one graph run versus chat history across many separate graph runs](../images/chat-history/1786065637123-550530387.png)

---

## 5. Examples

### 5.1 A simple example

This example uses a fake model node so it runs without an API key. The node reports how many user messages it can see. Both calls send only one new message but the second call sees two because the checkpointer loaded the first turn.

```python
from typing import TypedDict, Annotated
from langgraph.graph.message import add_messages
from langchain_core.messages import HumanMessage, AIMessage
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import MemorySaver

class State(TypedDict):
    messages: Annotated[list, add_messages]

def fake_model(state: State) -> dict:
    turns = sum(1 for m in state["messages"] if m.type == "human")
    return {"messages": [AIMessage(content=f"I can see {turns} message(s) from you so far.")]}

builder = StateGraph(State)
builder.add_node("fake_model", fake_model)
builder.add_edge(START, "fake_model")
builder.add_edge("fake_model", END)
graph = builder.compile(checkpointer=MemorySaver())

config = {"configurable": {"thread_id": "order-1001"}}
first = graph.invoke({"messages": [HumanMessage(content="Where is my order?")]}, config=config)
second = graph.invoke({"messages": [HumanMessage(content="It was a pair of shoes.")]}, config=config)

print(first["messages"][-1].content)
print(second["messages"][-1].content)
print("Stored messages:", len(second["messages"]))
```

```text
I can see 1 message(s) from you so far.
I can see 2 message(s) from you so far.
Stored messages: 4
```

### 5.2 A slightly bigger example

graph.get_state(config) returns the saved snapshot for a thread so you can look inside chat history without running the graph. Here two users write on separate threads and a third thread_id has never been used.

```python
from typing import TypedDict, Annotated
from langgraph.graph.message import add_messages
from langchain_core.messages import HumanMessage, AIMessage
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import MemorySaver

class State(TypedDict):
    messages: Annotated[list, add_messages]

def fake_model(state: State) -> dict:
    return {"messages": [AIMessage(content="ok")]}

builder = StateGraph(State)
builder.add_node("fake_model", fake_model)
builder.add_edge(START, "fake_model")
builder.add_edge("fake_model", END)
graph = builder.compile(checkpointer=MemorySaver())

ravi = {"configurable": {"thread_id": "ravi"}}
meera = {"configurable": {"thread_id": "meera"}}

graph.invoke({"messages": [HumanMessage(content="Hi I am Ravi")]}, config=ravi)
graph.invoke({"messages": [HumanMessage(content="Still Ravi here")]}, config=ravi)
graph.invoke({"messages": [HumanMessage(content="Hi I am Meera")]}, config=meera)

for name, config in [("ravi", ravi), ("meera", meera), ("new-user", {"configurable": {"thread_id": "new-user"}})]:
    snapshot = graph.get_state(config)
    history = snapshot.values.get("messages", [])
    print(name, "->", [m.content for m in history if m.type == "human"])
```

```text
ravi -> ['Hi I am Ravi', 'Still Ravi here']
meera -> ['Hi I am Meera']
new-user -> []
```

Each thread keeps only its own messages and an unknown thread_id simply starts empty. get_state is also handy for showing past messages when a user reopens the chat window.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A customer support chat widget assigned a unique thread_id per browser session letting a customer close the tab return an hour later and continue their conversation with the agent exactly where they left off without repeating any context.

---

## 6. Code Implementation

Two separate calls with the same thread_id confirming persisted chat history works across them.

```python
from typing import TypedDict, Annotated
from langgraph.graph.message import add_messages
from langchain_core.messages import HumanMessage
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import MemorySaver

model = ChatOpenAI(model="gpt-4o-mini")

class State(TypedDict):
    messages: Annotated[list, add_messages]

def call_model(state: State) -> dict:
    response = model.invoke(state["messages"])
    return {"messages": [response]}

builder = StateGraph(State)
builder.add_node("call_model", call_model)
builder.add_edge(START, "call_model")
builder.add_edge("call_model", END)

checkpointer = MemorySaver()
graph = builder.compile(checkpointer=checkpointer)

config = {"configurable": {"thread_id": "user-42"}}

graph.invoke({"messages": [HumanMessage(content="My favorite food is biryani")]}, config=config)
result = graph.invoke({"messages": [HumanMessage(content="What is my favorite food?")]}, config=config)
print(result["messages"][-1].content)
```

---

## 7. Libraries & Ecosystem

- langgraph.checkpoint.memory.MemorySaver (also exported as InMemorySaver) an in-memory checkpointer for development and tests.
- Durable checkpointers in separate packages such as langgraph-checkpoint-sqlite (SqliteSaver) and langgraph-checkpoint-postgres (PostgresSaver).
- graph.get_state(config) for reading the saved state of one thread.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Lets a real conversation span multiple separate requests naturally matching how users actually interact with a chat application.
- Keeps different users' or different conversations' histories cleanly separated by thread_id.
- Builds on LangGraph's own checkpointer mechanism not a custom hand-built persistence layer.

### 8.2 Limitations

- MemorySaver keeps everything in process memory so all history is lost on restart or redeploy and is not shared across servers.
- A wrong or reused thread_id can show one user another user's conversation which is a serious privacy bug.

### 8.3 Alternatives to consider

For production-grade durable chat history persisted across server restarts Module 11 Checkpointing covers the durable checkpointer backends needed for that beyond the in-memory MemorySaver shown here.

---

## 9. Best Practices

- Generate a unique thread_id per conversation such as a UUID stored against the user's account.
- Create or look up the thread_id on the server after authenticating the user. Never trust a thread_id sent by the browser without checking that it belongs to that user.
- Use a durable checkpointer such as Postgres in production.
- Test that separate thread_ids never share history.

---

## 10. Real Company Usage

LangGraph's own deployment server exposes threads as a first-class API resource. A client creates a thread and then sends runs to it which is the same thread_id idea you used here in plain Python.

In a multi-user product the thread_id is effectively an access key to a conversation. Teams store the mapping from user to thread_ids in their own database and check it on every request.

Module 11 Checkpointing and Module 22 Persistence build on this foundation with SQLite and Postgres and Redis backends for durable chat history.

---

## 11. Hands-on Project

Here is a working example with two separate thread_ids confirming their chat histories stay completely independent.

```python
from typing import TypedDict, Annotated
from langgraph.graph.message import add_messages
from langchain_core.messages import HumanMessage
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import MemorySaver

model = ChatOpenAI(model="gpt-4o-mini")

class State(TypedDict):
    messages: Annotated[list, add_messages]

def call_model(state: State) -> dict:
    response = model.invoke(state["messages"])
    return {"messages": [response]}

builder = StateGraph(State)
builder.add_node("call_model", call_model)
builder.add_edge(START, "call_model")
builder.add_edge("call_model", END)

checkpointer = MemorySaver()
graph = builder.compile(checkpointer=checkpointer)

config_alice = {"configurable": {"thread_id": "alice-session"}}
config_bob = {"configurable": {"thread_id": "bob-session"}}

graph.invoke({"messages": [HumanMessage(content="My name is Alice")]}, config=config_alice)
graph.invoke({"messages": [HumanMessage(content="My name is Bob")]}, config=config_bob)

alice_result = graph.invoke({"messages": [HumanMessage(content="What is my name?")]}, config=config_alice)
bob_result = graph.invoke({"messages": [HumanMessage(content="What is my name?")]}, config=config_bob)

print("Alice's session:", alice_result["messages"][-1].content)
print("Bob's session:", bob_result["messages"][-1].content)
```

Run this script and read both replies. Each thread_id should recall its own name: Alice for one session and Bob for the other. Nothing from one thread leaks into the other because the checkpointer stores each thread separately. The exact reply wording varies from run to run.

---

## 12. Production Tips & Debugging

- Never reuse a thread_id across genuinely different users or conversations since that would merge their histories together.
- Switch from MemorySaver to a durable checkpointer backend before deploying to production covered fully in Module 11.
- Test cross-conversation isolation explicitly confirming one thread_id's history never leaks into another.

> **Common mistake**
> 
> Using MemorySaver in production and assuming chat history is safe. It lives only in the running process so a restart or redeploy wipes every conversation and two server instances never see each other's history.

---

## 13. Summary

Chat history persists a specific conversation across multiple separate graph calls identified by a unique thread_id.

- It extends message history's within-one-run scope across time and multiple requests.
- LangGraph's checkpointer mechanism covered fully in Module 11 is what makes this persistence possible.
- The next topic Conversation State covers everything else a conversation might need to track beyond just the message list.

