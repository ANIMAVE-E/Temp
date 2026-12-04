# Short-Term Memory

*AI Engineer › LangGraph › Memory* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/short-term-memory-2

This module looks at memory as a concept of its own. You have already used it in Module 6 through Message History and Chat History but it was never named. Short-term memory is the simplest kind. It is what the graph remembers inside one conversation.

Without a checkpointer the state lasts for one run only. With a checkpointer and a thread_id the state is saved after each step and loaded again on the next call with the same thread_id. That thread-scoped state is what the LangGraph docs call short-term memory. The next topic Long-Term Memory covers information shared across threads.

![Short-term memory living only within one graph run gone once that run finishes](../images/short-term-memory-2/1786085581874-82138731.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A developer new to LangGraph asked why their agent forgot a user's name when a new conversation started even though it remembered the name earlier in the same chat. This was not a bug. The new conversation used a new thread_id and short-term memory belongs to one thread only.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Without a clear idea of where memory lives it is easy to assume state is saved somewhere it is not. Teams then ship agents that forget things between messages or leak details between users.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Knowing exactly what short-term memory covers and where it stops tells you when you need long-term memory instead.

---

## 2. Core Concepts

### 2.1 State is already short-term memory

Every field in a graph's state is short-term memory. That includes the messages list and any other field such as a booking date or a cart. Nodes read it and update it as the run goes on.

### 2.2 Scoped to a single run or a single thread

With a checkpointer and a thread_id from Module 6's Chat History topic short-term memory lasts across many calls in the same conversation thread. A call with a different thread_id starts from empty state.

### 2.3 Where the saved state lives

With InMemorySaver (also exported as MemorySaver) the saved state lives in the Python process and is lost when the process stops. A database checkpointer such as SQLite or Postgres keeps it across restarts. Even then it stays tied to its own thread and is never shared with another conversation on its own.

### 2.4 What short-term memory is good for

Short-term memory fits anything that matters only for the current conversation. A name mentioned earlier in the chat. A party size for this booking. The tool results from the last few turns. It is not the place for facts the user expects you to know next week.

| Memory Type | Scope | Stored By |
|---|---|---|
| State without a checkpointer | One graph run only | Nothing. It is gone after invoke returns |
| Short-term memory | One conversation thread across many calls | A checkpointer keyed by thread_id |
| Long-term memory | Shared across threads for a user or an app | A store keyed by namespace such as the user ID |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow short-term memory in practice**
> 
> - A call to invoke passes a config with a thread_id.
> - The checkpointer loads the latest saved state for that thread.
> - The new input is merged into that state through the reducers such as add_messages.
> - Nodes read and update the state and a checkpoint is saved after each step.
> - The next call with the same thread_id continues from there. A different thread_id starts fresh.

![Short-term memory one conversation in memory versus long-term memory persisted across sessions](../images/short-term-memory-2/1786085583909-875083918.png)

---

## 4. Architecture & System Design

### 4.1 Graph state already is short-term memory

The graph state you defined in Module 2 is already short-term memory. There is nothing new to build. Adding a checkpointer at compile time is what makes it last beyond one run.

![The graph state itself already being short-term memory](../images/short-term-memory-2/1786085585681-135346275.png)

---

## 5. Examples

### 5.1 A simple example

One graph compiled twice. One copy has no checkpointer and one has InMemorySaver. The node only counts how many messages it can see so no model or API key is needed.

```python
from langchain_core.messages import AIMessage
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.checkpoint.memory import InMemorySaver

def count_messages(state: MessagesState) -> dict:
    seen = len(state["messages"])
    return {"messages": [AIMessage(content=f"I can see {seen} message(s)")]}

builder = StateGraph(MessagesState)
builder.add_node("count", count_messages)
builder.add_edge(START, "count")
builder.add_edge("count", END)

no_memory = builder.compile()
with_memory = builder.compile(checkpointer=InMemorySaver())
config = {"configurable": {"thread_id": "chat-1"}}

for text in ["Hi", "My name is Asha", "What is my name?"]:
    a = no_memory.invoke({"messages": [("human", text)]})
    b = with_memory.invoke({"messages": [("human", text)]}, config)
    print(f"{text!r:20} no checkpointer: {a['messages'][-1].content} | checkpointer: {b['messages'][-1].content}")

```

```text
'Hi'                 no checkpointer: I can see 1 message(s) | checkpointer: I can see 1 message(s)
'My name is Asha'    no checkpointer: I can see 1 message(s) | checkpointer: I can see 3 message(s)
'What is my name?'   no checkpointer: I can see 1 message(s) | checkpointer: I can see 5 message(s)
```

Without a checkpointer each call starts from zero. With one the list grows by two each turn because the human message and the reply are both saved.

### 5.2 A slightly bigger example

Two threads in one graph. A fact told to thread A is not visible in thread B. graph.get_state reads what was saved for a thread which is handy for debugging.

```python
from langchain_core.messages import AIMessage
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.checkpoint.memory import InMemorySaver

def remember_city(state: MessagesState) -> dict:
    cities = [m.content.split()[-1] for m in state["messages"] if m.type == "human" and m.content.startswith("I live in")]
    reply = f"You live in {cities[-1]}" if cities else "I do not know where you live"
    return {"messages": [AIMessage(content=reply)]}

builder = StateGraph(MessagesState)
builder.add_node("reply", remember_city)
builder.add_edge(START, "reply")
builder.add_edge("reply", END)
graph = builder.compile(checkpointer=InMemorySaver())

thread_a = {"configurable": {"thread_id": "user-asha"}}
thread_b = {"configurable": {"thread_id": "user-ravi"}}

graph.invoke({"messages": [("human", "I live in Indore")]}, thread_a)
print("Thread A:", graph.invoke({"messages": [("human", "Where do I live?")]}, thread_a)["messages"][-1].content)
print("Thread B:", graph.invoke({"messages": [("human", "Where do I live?")]}, thread_b)["messages"][-1].content)

snapshot = graph.get_state(thread_a)
print("Messages saved in thread A:", len(snapshot.values["messages"]))

```

```text
Thread A: You live in Indore
Thread B: I do not know where you live
Messages saved in thread A: 4
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A restaurant booking assistant keeps the party size and the time in short-term memory for the current chat. These details only matter for this booking so nothing is saved beyond the thread.

---

## 6. Code Implementation

The same idea with a real model. This code needs an OPENAI_API_KEY. Thread A was told the favourite colour and thread B was not.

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

config_a = {"configurable": {"thread_id": "thread-a"}}
config_b = {"configurable": {"thread_id": "thread-b"}}

graph.invoke({"messages": [HumanMessage(content="My favorite color is green")]}, config=config_a)

result_a = graph.invoke({"messages": [HumanMessage(content="What is my favorite color?")]}, config=config_a)
result_b = graph.invoke({"messages": [HumanMessage(content="What is my favorite color?")]}, config=config_b)

print("Thread A remembers:", result_a["messages"][-1].content)
print("Thread B has no memory of it:", result_b["messages"][-1].content)
```

```text
Thread A remembers: Your favorite color is green.
Thread B has no memory of it: I don't know your favorite color. You haven't told me yet.
```

The output above is a typical run and the exact wording comes from the model.

---

## 7. Libraries & Ecosystem

- LangGraph state defined with TypedDict or Pydantic or a dataclass which holds the short-term memory.
- InMemorySaver from langgraph.checkpoint.memory which keeps each thread's state in memory. MemorySaver is the same class under its older name.
- A thread_id in the config which picks the conversation to load.
- graph.get_state(config) which shows what is saved for a thread.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Needs no special design because it is the graph state you already have.
- Scoped to one conversation so details do not leak between users or chats.
- Fast to read because it is loaded with the thread's checkpoint.

### 8.2 Limitations

- Not available to a different thread even for the same user.
- The messages list keeps growing and can pass the model's context window in long chats.
- With InMemorySaver everything is lost when the process restarts.

### 8.3 Alternatives to consider

For information that must be recalled in a later separate conversation use Long-Term Memory the next topic. For keeping a long thread inside the model's context window see Conversation Memory and Context Compression later in this module.

---

## 9. Best Practices

- Keep only conversation-specific details in state.
- Always pass a thread_id when the graph has a checkpointer and make it unique per conversation.
- Use a database checkpointer in production so threads survive restarts.
- Plan for long threads by trimming or summarising messages.

---

## 10. Real Company Usage

Most conversation context such as what was just said or a choice made a few turns ago is handled well by short-term memory alone.

The LangGraph docs use the same split. Thread-scoped state saved by a checkpointer is short-term memory and data saved in a store across threads is long-term memory.

Deciding early which details are short-term and which are long-term avoids bugs where a team assumes something was saved when it was only in one thread.

---

## 11. Hands-on Project

Here is a multi-turn conversation in one thread where the user changes a detail. This code needs an OPENAI_API_KEY.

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

config = {"configurable": {"thread_id": "booking-session-1"}}

graph.invoke({"messages": [HumanMessage(content="I'd like to book a table for 6 people")]}, config=config)
graph.invoke({"messages": [HumanMessage(content="Make it for 7pm instead")]}, config=config)
result = graph.invoke({"messages": [HumanMessage(content="Confirm the party size and time for my booking")]}, config=config)

print(result["messages"][-1].content)
```

```text
Your booking is for 6 people at 7 PM.
```

The output above is a typical answer and the wording will vary. Across three calls in the same thread the model saw the party size from the first call and the new time from the second call. It got them from the checkpointer-backed state not from any separate memory system.

---

## 12. Production Tips & Debugging

- If information seems to vanish check that every call used the same thread_id.
- Use InMemorySaver for development only because it loses everything on restart. Module 11 Checkpointing covers durable options.
- Use graph.get_state to see exactly what a thread has saved.

> **Common mistake**
> 
> Expecting a fact from one thread to be available in another thread. Short-term memory belongs to the thread where it was saved. Another common slip is forgetting the thread_id so the graph raises an error or starts a new conversation each time.

---

## 13. Summary

Short-term memory is the graph state scoped to one conversation thread. A checkpointer and a thread_id make it last across calls in that thread.

- It suits anything that matters only for the current conversation.
- It is never shared across threads on its own.
- The next topic Long-Term Memory covers the different pattern needed when information must survive across separate conversations.

