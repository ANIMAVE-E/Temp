# MessageGraph

*AI Engineer › LangGraph › LangGraph Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/messagegraph

Every graph in this module so far used StateGraph with a TypedDict state that you designed yourself. MessageGraph is a second graph class that LangGraph shipped for one narrow case. Its whole state is a single list of chat messages and nothing else.

Know one thing before you write any MessageGraph code. MessageGraph is deprecated since LangGraph 1.0 and is scheduled for removal in LangGraph 2.0. The official replacement is StateGraph with a messages key and the ready made MessagesState class gives you exactly that. This lesson shows what MessageGraph did so you can read older tutorials and repos. Then it shows the modern pattern you should actually write.

![MessageGraph where state is genuinely just a list of messages fitting a conversation naturally](../images/messagegraph/1786063134455-609121200.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Ananya at a Pune startup followed a 2024 tutorial to build a support chatbot. The tutorial used MessageGraph. Her code ran but every run printed a LangGraphDeprecatedSinceV10 warning. A week later the product team asked the bot to remember the customer ID and count how many turns the chat had taken. MessageGraph had nowhere to keep those two values because its state can only be a list of messages. She moved to StateGraph with a messages field plus customer_id and turns. The warning went away and each new field took one line.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Almost every chatbot keeps a growing list of messages. Writing the same state class with the same merge rule in every project is repetitive. MessageGraph was an early attempt to package that list as a ready made graph type. The price was that you could not add any other field to the state.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> You still need to understand MessageGraph for two reasons. Many blog posts and older repos use it so you will meet it when you read other people's code. And its core idea is the same idea behind MessagesState and the add_messages reducer that you will use all through this course. A node returns new messages and LangGraph appends them to the list.

---

## 2. Core Concepts

### 2.1 State is just a message list

In a MessageGraph the state is not a dict. It is a plain Python list of message objects such as HumanMessage and AIMessage. You call invoke with a list and you get a list back. There is no state class to write at all.

### 2.2 Nodes add messages instead of replacing them

A node receives the full list and returns one message or a list of new messages. LangGraph merges them into the existing list with the add_messages rule. A new message is appended at the end. A returned message with the same id as an existing one replaces that message instead of being added a second time. Messages that arrive without an id are given one automatically.

### 2.3 MessageGraph is deprecated in LangGraph 1.0

On LangGraph 1.x creating a MessageGraph emits a LangGraphDeprecatedSinceV10 warning. The warning says MessageGraph will be removed in v2.0 and tells you to use StateGraph with a messages key. The class still works today so old code does not break straight away. New code should follow the warning and never start on MessageGraph.

### 2.4 The modern replacement MessagesState

langgraph.graph exports MessagesState. It is a TypedDict with one key called messages and that key already uses the add_messages reducer. StateGraph(MessagesState) behaves like MessageGraph except that the state is a dict with a messages key. When you need more fields you subclass MessagesState or write your own TypedDict with an Annotated messages field. That is the flexibility MessageGraph never had.

| Graph Type | State Shape | Extra Fields | Status |
|---|---|---|---|
| StateGraph with a custom TypedDict | Any shape you define | Yes | Current |
| MessageGraph | A bare list of messages | No | Deprecated in 1.0 |
| StateGraph(MessagesState) | A dict with a messages key | Yes by subclassing | Current and recommended for chat |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow for a message based graph**
> 
> - Import StateGraph and MessagesState from langgraph.graph.
> - Create the builder with StateGraph(MessagesState) or with a subclass that adds your own fields.
> - Write nodes that read state["messages"] and return {"messages": [new_message]}.
> - Add an edge from START and an edge to END and then compile.
> - Call invoke with {"messages": [HumanMessage(...)]} and read the conversation from result["messages"].

![StateGraph fitting any genuinely custom state shape MessageGraph being genuinely specialized a message list only](../images/messagegraph/1786063136473-106331575.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The diagram shows the append rule. The node never rebuilds the whole conversation. It hands back only the new message and the reducer attaches it to the end of the list. This is why a node in a message based graph stays small even when the conversation has fifty turns.

![A node returning a new message genuinely appended to the list not replacing it](../images/messagegraph/1786063138202-581380853.png)

### 4.2 Mapping old code to new code

Porting a MessageGraph is mechanical. Four things change and the node logic stays the same.

| Old MessageGraph Code | Modern Code |
|---|---|
| builder = MessageGraph() | builder = StateGraph(MessagesState) |
| Node takes messages: list | Node takes state and reads state["messages"] |
| Node returns [AIMessage(...)] | Node returns {"messages": [AIMessage(...)]} |
| graph.invoke([HumanMessage(...)]) | graph.invoke({"messages": [HumanMessage(...)]}) |
| result[-1] | result["messages"][-1] |

---

## 5. Examples

### 5.1 A simple example

This is the old style. It still runs on LangGraph 1.x but the line builder = MessageGraph() prints a deprecation warning to stderr. The state going in is a list and the result coming out is a list.

```python
from langgraph.graph import MessageGraph, START, END
from langchain_core.messages import HumanMessage, AIMessage

def reply(messages: list) -> list:
    last = messages[-1]
    return [AIMessage(content=f"You said: {last.content}")]

builder = MessageGraph()
builder.add_node("reply", reply)
builder.add_edge(START, "reply")
builder.add_edge("reply", END)

graph = builder.compile()
result = graph.invoke([HumanMessage(content="Hello there")])
for message in result:
    print(type(message).__name__, message.content)
```

Output (printed after the deprecation warning):

```text
HumanMessage Hello there
AIMessage You said: Hello there
```

The human message is still at the front of the list. The reply node returned only the AI message and LangGraph appended it after the human message.

### 5.2 A slightly bigger example

Here is the same idea written the modern way with two nodes. The second node counts the messages to prove that it sees the reply added by the first node.

```python
from langgraph.graph import StateGraph, MessagesState, START, END
from langchain_core.messages import HumanMessage, AIMessage

def reply(state: MessagesState) -> dict:
    last = state["messages"][-1]
    return {"messages": [AIMessage(content=f"You said: {last.content}")]}

def follow_up(state: MessagesState) -> dict:
    count = len(state["messages"])
    return {"messages": [AIMessage(content=f"We now have {count} messages")]}

builder = StateGraph(MessagesState)
builder.add_node("reply", reply)
builder.add_node("follow_up", follow_up)
builder.add_edge(START, "reply")
builder.add_edge("reply", "follow_up")
builder.add_edge("follow_up", END)

graph = builder.compile()
result = graph.invoke({"messages": [HumanMessage(content="Hello there")]})
for message in result["messages"]:
    print(type(message).__name__, message.content)
```

Output:

```text
HumanMessage Hello there
AIMessage You said: Hello there
AIMessage We now have 2 messages
```

No warning appears this time. follow_up saw two messages because the reducer had already appended the first reply before follow_up ran.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A common upgrade story when teams moved to LangGraph 1.x looks like this. An FAQ bot built on MessageGraph worked fine until the team needed to store a language preference and a ticket number. Both values had to live outside the graph in a separate dictionary which made the code fragile. Moving to a MessagesState subclass put the conversation and the extra fields in one state. Checkpointing and tracing then captured everything together.

---

## 6. Code Implementation

The code below writes the state by hand instead of using MessagesState. The messages field uses Annotated with add_messages so it appends. The user_id and turns fields have no reducer so a node's return value simply replaces them. This is the shape most real chat graphs end up with.

```python
from typing import Annotated, TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.graph.message import add_messages
from langchain_core.messages import HumanMessage, AIMessage, AnyMessage

class ChatState(TypedDict):
    messages: Annotated[list[AnyMessage], add_messages]
    user_id: str
    turns: int

def reply(state: ChatState) -> dict:
    last = state["messages"][-1]
    text = f"Hi {state['user_id']}, you said: {last.content}"
    return {"messages": [AIMessage(content=text)], "turns": state["turns"] + 1}

builder = StateGraph(ChatState)
builder.add_node("reply", reply)
builder.add_edge(START, "reply")
builder.add_edge("reply", END)

graph = builder.compile()
result = graph.invoke({
    "messages": [HumanMessage(content="Namaste")],
    "user_id": "u42",
    "turns": 0,
})
print("Turns:", result["turns"])
for message in result["messages"]:
    print(type(message).__name__, message.content)
```

Output:

```text
Turns: 1
HumanMessage Namaste
AIMessage Hi u42, you said: Namaste
```

Notice the two merge rules working side by side. messages grew from one to two entries while turns was overwritten from 0 to 1. The State Management module covers these merge rules and reducers in depth.

---

## 7. Libraries & Ecosystem

- langgraph.graph.MessageGraph is the legacy class this lesson explains. It is deprecated since LangGraph 1.0.
- langgraph.graph.MessagesState is the ready made TypedDict with a messages key that already uses the add_messages reducer.
- langgraph.graph.message.add_messages is the reducer that appends new messages and replaces any message with a matching id.
- langchain_core.messages provides HumanMessage AIMessage SystemMessage ToolMessage and AnyMessage. The Messages module covers each of them.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- MessageGraph needed no state class at all so tiny chat demos were very short.
- The append behaviour matches how a real conversation grows one turn at a time.
- The same append rule lives on in add_messages so what you learn here carries over to modern code.

### 8.2 Limitations

- It is deprecated in LangGraph 1.0 and scheduled for removal in 2.0.
- The state can only be a list of messages so values like a user ID or a turn counter have no home.
- Current LangGraph docs and examples use a dict state with a messages key so MessageGraph code looks different from almost everything else you will read.

### 8.3 Alternatives to consider

Use StateGraph(MessagesState) for a pure chat graph. Subclass MessagesState when you need a few extra fields. Write a custom TypedDict with messages: Annotated[list[AnyMessage], add_messages] when you want full control over the state. The Messages module later in this course goes deeper into each message type and into message reducers.

---

## 9. Best Practices

- Do not start new projects on MessageGraph. Use StateGraph(MessagesState) from day one.
- When you find MessageGraph in older code port it with the mapping table in section 4.2. The change is small and mechanical.
- Return only the new messages from a node. The reducer already holds the history so returning the whole list again is wasted work and makes the node harder to read.
- Keep each node focused. One node should usually add one reply or one tool result.

---

## 10. Real Company Usage

The LangGraph documentation and its templates now build chat graphs on MessagesState or on a custom state with an add_messages field. The prebuilt agent helpers in the LangChain ecosystem also keep the conversation under a messages key in the state.

MessageGraph mostly survives in older tutorials and in code written before LangGraph 1.0. Recognising it and porting it is the practical skill you need on a real team.

The Messages module later in this course builds on the StateGraph with messages pattern rather than on MessageGraph.

---

## 11. Hands-on Project

Build a two turn chat that also counts turns. The state subclasses MessagesState and adds one integer field. You call invoke twice and pass the previous messages back in along with the new question. Later in the Checkpointing module a checkpointer will remember the history for you so you will not need to pass it back by hand.

```python
from langgraph.graph import StateGraph, MessagesState, START, END
from langchain_core.messages import HumanMessage, AIMessage

class ChatState(MessagesState):
    turns: int

def reply(state: ChatState) -> dict:
    last = state["messages"][-1]
    return {
        "messages": [AIMessage(content=f"You said: {last.content}")],
        "turns": state["turns"] + 1,
    }

builder = StateGraph(ChatState)
builder.add_node("reply", reply)
builder.add_edge(START, "reply")
builder.add_edge("reply", END)
graph = builder.compile()

state = graph.invoke({"messages": [HumanMessage(content="Hello there")], "turns": 0})
state = graph.invoke({
    "messages": state["messages"] + [HumanMessage(content="Is my order shipped?")],
    "turns": state["turns"],
})

print("Turns:", state["turns"])
for message in state["messages"]:
    print(type(message).__name__ + ":", message.content)
```

Output:

```text
Turns: 2
HumanMessage: Hello there
AIMessage: You said: Hello there
HumanMessage: Is my order shipped?
AIMessage: You said: Is my order shipped?
```

Try these changes next. Add a SystemMessage at the start of the first invoke and check that it stays at the front. Then rewrite the same project with MessageGraph and see why the turns field cannot exist there.

---

## 12. Production Tips & Debugging

- If LangGraphDeprecatedSinceV10 shows up in your logs search the codebase for MessageGraph and port it before you upgrade to LangGraph 2.0.
- After porting update every invoke call. The input changes from a list to a dict with a messages key and the result changes the same way.
- If a message seems to vanish or get overwritten check its id. add_messages replaces any existing message that has the same id.
- Pin your langgraph version in requirements so a major upgrade cannot remove MessageGraph from under a running service.

> **Common mistake**
> 
> Copying a MessageGraph example from an old tutorial into a new project. It runs today with only a warning but it ties the project to a deprecated class and leaves no room for extra state fields later.

---

## 13. Summary

MessageGraph was a specialised graph whose whole state was a list of messages. Nodes returned new messages and LangGraph appended them. It is deprecated since LangGraph 1.0 and StateGraph(MessagesState) is the modern replacement.

- The add_messages reducer appends new messages and replaces a message with the same id.
- MessagesState or a custom TypedDict with an add_messages field lets you keep chat history and extra fields together.
- The next topic covers Execution Flow and looks at exactly how a compiled graph runs step by step.

