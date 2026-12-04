# Message History

*AI Engineer › LangGraph › Messages* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/message-history

Every message type covered so far lives in one growing list: the messages field in state. HumanMessage and AIMessage and ToolMessage and SystemMessage all sit in it in the order they happened. This topic looks at that list itself. We call it message history and it needs care once a conversation gets long.

Earlier modules used operator.add as the reducer for this list so each node's new messages were appended. That works for a short conversation. A long one raises real questions about size and cost and about what to keep when the list no longer fits.

![A growing messages list every turn adding to it providing full context for the next model call](../images/message-history/1786065575210-558981698.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A support chatbot handling long troubleshooting sessions found its message history growing to dozens of turns eventually causing very high per-call token costs and slower replies. This was the exact moment the team needed to think seriously about managing message history not just accumulating it forever.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A message history that only ever grows eventually becomes slow and expensive to send with every single model call and can even exceed a model's maximum context length entirely.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Understanding message history as its own concept not just an accumulating list is the first step toward managing conversation length responsibly.

---

## 2. Core Concepts

### 2.1 A messages field is the conversation record

The messages list in state is the complete ordered record of everything said in a conversation human input model replies and tool results all together.

### 2.2 Every model call sends the whole relevant history

Unless deliberately trimmed a model call typically receives the entire messages list so far giving it full context for generating its next reply.

### 2.3 Growth is not free

A longer messages list means more tokens sent with every single model call directly increasing cost and latency as a conversation continues.

### 2.4 LangGraph's add_messages reducer

LangGraph ships a reducer built for message lists called add_messages. It appends new messages like operator.add. It also gives every message an id if it has none and turns shorthand such as ("human", "hi") tuples into proper message objects. If a new message has the same id as one already in the list it replaces that message instead of adding a copy. LangGraph also offers MessagesState which is a ready-made state with exactly this messages field.

| Reducer | Behavior |
|---|---|
| operator.add | Plain list append. No ids and no conversion of tuples or dicts |
| add_messages | Append plus id assignment plus conversion to message objects plus replace when the id matches |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow managing message history**
> 
> - Define a messages field in state with add_messages as its reducer or simply use MessagesState.
> - Each node adds messages by returning them in its output dict.
> - A model node reads the accumulated list and sends it to the model for a context-aware reply.
> - When the list gets long trim what you send with trim_messages as shown in Section 5.2. Deleting messages from state with RemoveMessage comes in the Message Reducers topic and summarising old turns comes in Module 10 Memory.

![A long conversation the message list growing eventually hitting a token limit](../images/message-history/1786065577153-818874775.png)

---

## 4. Architecture & System Design

### 4.1 What add_messages handles

The add_messages reducer both appends genuinely new messages and correctly handles updates to an existing message identified by its id.

![add_messages appending new messages and handling updates to existing ones by id](../images/message-history/1786065578711-762565448.png)

---

## 5. Examples

### 5.1 A simple example

add_messages is a normal Python function so you can call it directly and watch it work. Each call merges new messages into the existing list.

```python
from langgraph.graph.message import add_messages
from langchain_core.messages import HumanMessage, AIMessage

history = [HumanMessage(content="Book a cab to Pune airport")]
history = add_messages(history, [AIMessage(content="Sure. What time?")])
history = add_messages(history, [("human", "6 am tomorrow")])

for message in history:
    print(type(message).__name__, "|", message.content, "| id set:", message.id is not None)
```

```text
HumanMessage | Book a cab to Pune airport | id set: True
AIMessage | Sure. What time? | id set: True
HumanMessage | 6 am tomorrow | id set: True
```

The tuple ("human", "6 am tomorrow") became a real HumanMessage and every message got an id. Those ids are what let add_messages update or remove a message later.

### 5.2 A slightly bigger example

Sending the whole history on every call gets costly. trim_messages from langchain_core keeps only the most recent part of the history that fits a token budget. It does not change state. It only shrinks the list you pass to the model.

```python
from langchain_core.messages import SystemMessage, HumanMessage, AIMessage, trim_messages
from langchain_core.messages.utils import count_tokens_approximately

history = [
    SystemMessage(content="You are a helpful travel assistant."),
    HumanMessage(content="I want to visit Kerala in December."),
    AIMessage(content="December is a great time. The weather is pleasant."),
    HumanMessage(content="Suggest a houseboat town."),
    AIMessage(content="Alleppey is the most popular houseboat town."),
    HumanMessage(content="How do I reach it from Kochi?"),
]

trimmed = trim_messages(
    history,
    strategy="last",
    token_counter=count_tokens_approximately,
    max_tokens=60,
    start_on="human",
    include_system=True,
)

print("Before:", len(history), "messages,", count_tokens_approximately(history), "tokens")
print("After:", len(trimmed), "messages,", count_tokens_approximately(trimmed), "tokens")
for message in trimmed:
    print(message.type, "|", message.content)
```

```text
Before: 6 messages, 85 tokens
After: 4 messages, 54 tokens
system | You are a helpful travel assistant.
human | Suggest a houseboat town.
ai | Alleppey is the most popular houseboat town.
human | How do I reach it from Kochi?
```

strategy="last" keeps the newest messages. include_system=True keeps the SystemMessage even though it is the oldest. start_on="human" makes sure the trimmed list starts with a user turn which most providers expect. count_tokens_approximately is a quick estimate. For exact budgets pass the model itself as token_counter. Notice the cost of trimming too: the fact that the trip is to Kerala in December is gone. Summarising old turns instead of dropping them is covered in Module 10 Memory.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A tutoring agent kept the full message history for an active session letting the model reference earlier explanations naturally while the team separately tracked total token usage per session watching for conversations approaching a length that would need trimming.

---

## 6. Code Implementation

A state using add_messages that runs a two turn conversation. There is no checkpointer here so the code passes the returned history back in by hand. The next topic Chat History replaces that manual step with a checkpointer.

```python
from typing import TypedDict, Annotated
from langgraph.graph.message import add_messages
from langchain_core.messages import HumanMessage
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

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

graph = builder.compile()

state = {"messages": [HumanMessage(content="My favorite color is blue")]}
state = graph.invoke(state)
state["messages"].append(HumanMessage(content="What is my favorite color?"))
state = graph.invoke(state)

print("Total messages in history:", len(state["messages"]))
print("Final reply:", state["messages"][-1].content)
```

---

## 7. Libraries & Ecosystem

- langgraph.graph.message.add_messages the reducer built for message lists.
- langgraph.graph.MessagesState a prebuilt state class with a messages field that already uses add_messages.
- langchain_core.messages.trim_messages for sending only the recent part of a long history to the model.
- operator.add a simpler reducer for plain append-only lists.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Gives a model full conversational context letting it reference anything said earlier.
- add_messages handles both new messages and updates to existing ones correctly.
- A natural intuitive fit for how conversation history is expected to work.

### 8.2 Limitations

- Unbounded growth directly increases token cost and latency on every single model call.
- A conversation can eventually exceed a model's maximum context length entirely.

### 8.3 Alternatives to consider

Message Reducers later in this module shows how to delete messages from state with RemoveMessage. Module 10 Memory covers summarising old turns and long-term memory for conversations that run for a long time.

---

## 9. Best Practices

- Use add_messages or MessagesState for any messages field instead of plain operator.add.
- Monitor message count and token usage in any conversation that might run long.
- Decide on a trimming or summarising strategy before launch and not as an emergency fix after a context length error.

---

## 10. Real Company Usage

LangChain 1.x create_agent and the older LangGraph prebuilt create_react_agent that it replaces both keep their conversation in a messages field reduced with add_messages. So the pattern in this lesson is the same one you will meet inside those higher level tools.

Token usage grows with every turn because the whole history is resent. A 30 turn support chat can easily send several thousand tokens on each new call. Teams track tokens per conversation and set a budget so that a few very long chats do not dominate the bill.

Most chat model providers also report input token counts in their response metadata. In LangChain this appears on AIMessage.usage_metadata which makes it easy to log how big the history has become.

---

## 11. Hands-on Project

Here is a working multi-turn conversation tracking message history growth across three turns.

```python
from typing import TypedDict, Annotated
from langgraph.graph.message import add_messages
from langchain_core.messages import HumanMessage
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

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

graph = builder.compile()

state = {"messages": [HumanMessage(content="I am planning a trip to Goa")]}
state = graph.invoke(state)
print("After turn 1:", len(state["messages"]), "messages")

state["messages"].append(HumanMessage(content="What is the best time of year to go?"))
state = graph.invoke(state)
print("After turn 2:", len(state["messages"]), "messages")

state["messages"].append(HumanMessage(content="Where was I planning to go again?"))
state = graph.invoke(state)
print("After turn 3:", len(state["messages"]), "messages")
print("Final reply:", state["messages"][-1].content)
```

Run this script and check the printed counts: 2 then 4 then 6 messages because each turn adds one HumanMessage and one AIMessage. By the third turn the model can recall Goa from the first message because the whole history was sent on every call. The exact wording of the reply varies from run to run.

---

## 12. Production Tips & Debugging

- Log message count and usage_metadata token counts per conversation for anything user-facing.
- Prefer add_messages over operator.add for conversational state.
- Trim the list you send with trim_messages before a real conversation hits the context limit in production.

> **Common mistake**
> 
> Assuming message history can grow indefinitely without consequence only discovering the cost and context-length problems once a real long user conversation actually hits them in production.

---

## 13. Summary

Message history is the growing ordered record of a conversation giving a model full context but requiring real management as it grows.

- add_messages appends and assigns ids and converts tuples into messages and replaces by matching id.
- Unbounded growth raises cost and latency and can exceed the model's context window. trim_messages keeps only what fits.
- The next topic Chat History keeps this history across separate calls with a checkpointer and a thread_id.

