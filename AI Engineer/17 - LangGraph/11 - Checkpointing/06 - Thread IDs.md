# Thread IDs

*AI Engineer › LangGraph › Checkpointing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/thread-ids

Every checkpointer topic in this module passed a thread_id inside the config without looking at it closely. This topic fixes that. The thread_id is the one key that checkpointing and short-term memory and resume all depend on. If you get it wrong the graph either forgets the user or remembers the wrong user.

A thread_id is just a string. How you generate it and who is allowed to send it still matters a lot. A predictable thread_id can let one person read a conversation that belongs to someone else. A thread_id that changes by mistake makes the bot forget everything the user said a minute ago.

![thread_id identifying one specific conversation every checkpoint tagged with it](../images/thread-ids/1786086467085-332844761.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team initially used simple sequential numbers as thread_ids like "1" "2" "3". A security review flagged this immediately since anyone could guess another user's thread_id just by incrementing a number potentially reading their private conversation. Switching to random UUIDs closed this real vulnerability.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A predictable thread_id lets someone guess and open another user's private conversation just by trying nearby or sequential values. In a support or banking chatbot that is a data leak and a compliance problem under laws such as India's Digital Personal Data Protection Act.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Knowing exactly what thread_id does and how to generate and check it protects you from an easy to miss security bug. It also explains odd behaviour like a bot that suddenly forgets the conversation because the frontend sent a new id.

---

## 2. Core Concepts

### 2.1 A thread_id is just a string

LangGraph treats thread_id as an opaque string. It has no built-in structure or meaning. The checkpointer uses it only to group the checkpoints that belong to one conversation. When you call invoke with a thread_id the graph loads the latest checkpoint saved under that id and continues from there.

### 2.2 Generating a safe unguessable thread_id

A random UUID from Python's uuid module is the standard safe choice. uuid.uuid4() gives 122 random bits so it cannot be guessed or enumerated in practice. Store it as a string with str(uuid.uuid4()) because the config expects a string value.

### 2.3 Mapping thread_id to a real conversation

Your application stores the mapping between a thread_id and what it represents. That could be a user session or a support ticket or a booking. This mapping lives in your own database table. It is separate from the checkpoint storage that LangGraph manages.

### 2.4 One thread_id one continuous conversation

Every call with the same thread_id continues the same conversation. A new and separate conversation needs a new thread_id. If two users ever share one thread_id they will see each other's messages because the graph cannot tell them apart.

### 2.5 What else sits in the config

Inside the checkpointer each saved snapshot is stored under three keys. thread_id names the conversation. checkpoint_ns is an empty string for the main graph and gets a value only for subgraphs. checkpoint_id names one exact saved step inside the thread. You normally pass only thread_id. LangGraph then loads the newest checkpoint of that thread. Passing a checkpoint_id as well loads an older step instead and the State Recovery topic uses that idea.

### 2.6 What happens without a thread_id

A graph compiled with a checkpointer needs a thread_id on every call. If you forget it LangGraph raises a ValueError that says the checkpointer requires the thread_id key. This is a helpful error. It stops you from running a stateful graph that silently saves nothing.

| Approach | Safety | When to use |
|---|---|---|
| Sequential numbers like 1 2 3 | Unsafe because anyone can guess the next one | Never as the only protection |
| Random UUID (uuid4) | Safe because it is effectively unguessable | Default for new conversations |
| Id built on the server from your own data like user and ticket id | Safe only if the client can never choose it | One thread per ticket or order |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow managing thread_id safely**
> 
> - Generate a new thread_id with uuid4 on the server when a new conversation begins.
> - Save the mapping between this thread_id and its owner such as a user id in your own database.
> - Return the thread_id to the client and reuse it for every later message in that conversation.
> - On every request look up the owner of the thread_id and reject the call if it is not the logged in user.
> - When the user deletes the conversation remove the mapping and call delete_thread on the checkpointer.

![Generating a thread_id a random UUID unguessable](../images/thread-ids/1786086471148-726488619.png)

---

## 4. Architecture & System Design

### 4.1 The security risk of a predictable thread_id

A predictable thread_id lets an attacker read another user's conversation by guessing or counting through values. Security teams call this class of bug an insecure direct object reference. A random id makes guessing impractical but the ownership check is what actually closes the hole.

![A predictable thread_id someone potentially accessing another user's conversation](../images/thread-ids/1786086473320-463506651.png)

---

## 5. Examples

### 5.1 A simple example

Generating a safe random thread_id with Python's uuid module. The printed id changes every run but its version and length do not.

```python
import uuid

thread_id = str(uuid.uuid4())
parsed = uuid.UUID(thread_id)

print("Version:", parsed.version)
print("Length:", len(thread_id))
print("Dashes:", thread_id.count("-"))

# Output:
# Version: 4
# Length: 36
# Dashes: 4
```

### 5.2 A slightly bigger example

Two threads on the same compiled graph stay fully separate. This version uses a plain Python node instead of an LLM so it runs without an API key. It also shows the error you get without a thread_id and how to delete a thread.

```python
import uuid
from typing import TypedDict, Annotated
from langgraph.graph import StateGraph, START, END
from langgraph.graph.message import add_messages
from langgraph.checkpoint.memory import InMemorySaver
from langchain_core.messages import AIMessage, HumanMessage


class State(TypedDict):
    messages: Annotated[list, add_messages]


def reply(state: State) -> dict:
    count = len([m for m in state["messages"] if m.type == "human"])
    return {"messages": [AIMessage(content=f"I have seen {count} message(s) in this thread")]}


builder = StateGraph(State)
builder.add_node("reply", reply)
builder.add_edge(START, "reply")
builder.add_edge("reply", END)

checkpointer = InMemorySaver()
graph = builder.compile(checkpointer=checkpointer)

thread_a = str(uuid.uuid4())
thread_b = str(uuid.uuid4())
config_a = {"configurable": {"thread_id": thread_a}}
config_b = {"configurable": {"thread_id": thread_b}}

graph.invoke({"messages": [HumanMessage(content="Hi")]}, config_a)
out_a = graph.invoke({"messages": [HumanMessage(content="Still me")]}, config_a)
out_b = graph.invoke({"messages": [HumanMessage(content="Hello")]}, config_b)

print("Thread A:", out_a["messages"][-1].content)
print("Thread B:", out_b["messages"][-1].content)
print("Messages saved in A:", len(graph.get_state(config_a).values["messages"]))

try:
    graph.invoke({"messages": [HumanMessage(content="No id")]})
except ValueError as err:
    print("Without thread_id:", type(err).__name__)

checkpointer.delete_thread(thread_a)
print("A after delete:", graph.get_state(config_a).values)

# Output:
# Thread A: I have seen 2 message(s) in this thread
# Thread B: I have seen 1 message(s) in this thread
# Messages saved in A: 4
# Without thread_id: ValueError
# A after delete: {}
```

Thread A has four saved messages because it ran twice and each run added one human and one AI message. Thread B ran once and knows nothing about thread A. After delete_thread the checkpointer has no state for thread A so get_state returns empty values.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A customer support platform generated a fresh random UUID thread_id for every new support conversation storing it alongside the customer's account ID in their own database and explicitly verified that a customer could only ever request the thread_ids associated with their own account.

---

## 6. Code Implementation

The same idea with a real chat model. This block needs the langchain-openai package and an OPENAI_API_KEY in your environment. MemorySaver is the older name of InMemorySaver and both still work.

```python
import uuid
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

new_thread_id = str(uuid.uuid4())
print("Generated a safe thread_id:", new_thread_id)

config = {"configurable": {"thread_id": new_thread_id}}
result = graph.invoke({"messages": [HumanMessage(content="Starting a new conversation")]}, config=config)
print(result["messages"][-1].content)
```

If you call graph.invoke again with the same config the model sees both messages because the checkpointer restored the earlier one. Calling it with a new uuid starts a fresh conversation with an empty history.

---

## 7. Libraries & Ecosystem

- Python's built-in uuid module for generating a random thread_id.
- Your own application database for the table that maps each thread_id to its owner and purpose.
- Every checkpointer in this module (InMemorySaver and SqliteSaver and PostgresSaver and the Redis saver). They all key stored checkpoints by thread_id in the same way.
- The checkpointer method delete_thread(thread_id) for removing all checkpoints of one conversation.
- LangGraph Agent Server (LangSmith Deployment) which creates threads for you through its threads API and lets you attach metadata such as a user id.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- A random UUID is simple to generate and effectively impossible to guess.
- It works the same way across every checkpointer backend in this module.
- Thread management stays outside LangGraph's internal checkpoint logic so you can change backends without changing ids.

### 8.2 Limitations

- LangGraph does not enforce access control on thread_id. That job belongs to your application.
- If you lose the thread_id mapping in your own database you can no longer find or resume that conversation.
- A thread grows with every step. Very long threads need trimming or summarising which the Memory module covered.

### 8.3 Alternatives to consider

If you want ids that sort by creation time you can use a time-ordered UUID version 7. Python 3.14 adds uuid.uuid7() and older versions can use a small library. It still has enough randomness to be hard to guess but always keep the ownership check. A second option is an id built on the server from your own data such as the ticket number so that each ticket maps to exactly one thread. That is safe only when the client can never send a raw thread_id of its own choosing. To see exactly what gets restored when a conversation resumes by thread_id read State Recovery which is the next topic in this module.

---

## 9. Best Practices

- Generate thread_id as a random UUID on the server. Never use a predictable or sequential value.
- Store the thread_id to user mapping in your own database and check ownership on every request.
- Never accept a thread_id from client input without verifying it belongs to the requesting user.
- Keep one thread per conversation. Do not reuse a thread_id for a different user or a different task.
- Delete the thread with delete_thread when a user deletes a conversation or asks for their data to be erased.

---

## 10. Real Company Usage

OWASP lists Broken Object Level Authorization as the first risk in its API Security Top 10 (2023 edition). Reading another user's conversation by changing a thread_id in the request is exactly this bug. That is why the ownership check matters more than the id format.

LangGraph's own Agent Server stores threads with a UUID thread_id and optional metadata. Teams commonly put the user id into that metadata and filter thread searches by it so that each user only sees their own threads.

Consumer chat products follow the same pattern. A ChatGPT conversation link carries a long random id rather than a counter and the server still checks that you are logged in as the owner before it shows the chat.

---

## 11. Hands-on Project

Here is a working example demonstrating safe thread_id generation combined with a simple access control check.

```python
import uuid

# Simulating a simple application-level mapping of thread_id to owning user
thread_ownership = {}

def create_conversation(user_id: str) -> str:
    thread_id = str(uuid.uuid4())
    thread_ownership[thread_id] = user_id
    return thread_id

def can_access(thread_id: str, requesting_user_id: str) -> bool:
    return thread_ownership.get(thread_id) == requesting_user_id

alice_thread = create_conversation("user-alice")
bob_thread = create_conversation("user-bob")

print("Alice accessing her own thread:", can_access(alice_thread, "user-alice"))
print("Bob trying to access Alice's thread:", can_access(alice_thread, "user-bob"))
```

Run this script and check both printed lines. The output is `Alice accessing her own thread: True` and then `Bob trying to access Alice's thread: False`. This ownership check must sit next to LangGraph's thread_id mechanism because LangGraph itself does not enforce it.

---

## 12. Production Tips & Debugging

- Audit thread_id generation code for anything predictable such as counters or timestamps alone.
- Enforce ownership checks in your own application layer because LangGraph provides no built-in access control.
- Log thread_id creation and access attempts. This helps debugging and helps you spot someone trying many ids.
- If the bot suddenly forgets context check whether the frontend sent a new thread_id by mistake. This is the most common cause.

> **Common mistake**
> 
> Assuming LangGraph stops one user from reading another user's conversation just because thread_id exists. Access control is your application's job. LangGraph will happily load any thread_id it is given.

---

## 13. Summary

thread_id is the key every checkpointing and memory feature in this module depends on. Generate it as a random UUID on the server and always check who owns it.

- Map thread_id to real users or context in your own database and enforce access control there.
- A graph compiled with a checkpointer raises a ValueError when the thread_id is missing.
- checkpointer.delete_thread removes every checkpoint of one conversation.
- The next topic State Recovery covers exactly what gets restored when you resume a conversation by thread_id.

