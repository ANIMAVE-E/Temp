# Conversation State

*AI Engineer › LangGraph › Messages* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/conversation-state

The earlier topics in this module were about the messages field. Conversation state is the bigger picture. It is everything a conversation needs to track. Messages are part of it but a real assistant almost always needs more fields than just the message list.

This links straight back to the State Management module. A conversational graph's state is a TypedDict or Pydantic model or dataclass like any other graph state. It simply has a messages field as one of several fields.

![Conversation state holding both the messages field and extra fields beyond it](../images/conversation-state/1786065691248-770336934.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A booking assistant needed to track not just the conversation itself but also a partially filled booking form the user's confirmed name and which step of the booking flow they were on. Keeping all of this in one conversation state messages plus these extra fields let every node access the full picture.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A real conversational agent usually needs to track more than just what was said. Structured facts learned during the conversation like a name or a selected option need somewhere to live too.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Conversation state combines the messages history with any other structured facts a conversation needs to track all in one place accessible to every node.

---

## 2. Core Concepts

### 2.1 Messages is one field among several

A conversational state usually has a messages field reduced with add_messages next to plain fields for everything else. The quickest way to write this is to subclass MessagesState and add your own fields.

### 2.2 Structured facts learned during conversation

A name a selected product a confirmed date anything extracted or confirmed during the conversation fits naturally as its own dedicated state field not buried inside message text.

### 2.3 Reusing everything from State Management

Everything from the State Management module applies here. One detail matters most: a field without a reducer is overwritten by whatever a node returns for it and keeps its old value when a node does not return it. So a node only returns the fields it actually changed.

### 2.4 Keeping structured fields in sync with messages

When a node pulls a fact out of a message such as a confirmed name it should write that fact to its own field in the same step. Then the structured field and the conversation text agree. For messy real input a model with structured output is usually more reliable than string parsing. Module 19 Structured Output covers that.

| Field Type | Example |
|---|---|
| messages | The full back-and-forth conversation |
| Structured fact fields | user_name selected_product booking_step |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow designing conversation state**
> 
> - Start with a messages field using add_messages as its reducer.
> - Identify any structured facts the conversation needs to track beyond raw text.
> - Add each as its own dedicated field in the same state definition.
> - Update these fields explicitly whenever a node extracts or confirms new information.

![A real conversation tracking both what was said messages and other tracked facts](../images/conversation-state/1786065693085-50004005.png)

---

## 4. Architecture & System Design

### 4.1 One TypedDict combining both

A single TypedDict or Pydantic model holds the messages field alongside any number of other plain fields all part of the same conversation state.

![A TypedDict combining the messages field with other plain fields tracked alongside it](../images/conversation-state/1786065694921-56213472.png)

---

## 5. Examples

### 5.1 A simple example

MessagesState already contains a messages field with add_messages. Subclassing it and adding one field gives a conversation state in four lines.

```python
from langgraph.graph import MessagesState, StateGraph, START, END
from langchain_core.messages import HumanMessage, AIMessage

class State(MessagesState):
    user_name: str

def greet(state: State) -> dict:
    text = state["messages"][-1].content
    name = state.get("user_name", "")
    if "my name is" in text.lower():
        name = text.lower().split("my name is")[-1].strip(" .!").split()[0].capitalize()
    return {"user_name": name, "messages": [AIMessage(content=f"Hello {name or 'there'}!")]}

builder = StateGraph(State)
builder.add_node("greet", greet)
builder.add_edge(START, "greet")
builder.add_edge("greet", END)
graph = builder.compile()

result = graph.invoke({"messages": [HumanMessage(content="Hi, my name is Arjun.")]})
print(result["user_name"])
print([m.content for m in result["messages"]])
```

```text
Arjun
['Hi, my name is Arjun.', 'Hello Arjun!']
```

The node returned both the new user_name and a new AIMessage in one dict. LangGraph overwrote user_name and appended the message using add_messages.

### 5.2 A slightly bigger example

Structured fields shine in routing. Here a routing function reads the city field instead of parsing message text again. If the city is missing the graph asks for it.

```python
from typing import Literal
from langgraph.graph import MessagesState, StateGraph, START, END
from langchain_core.messages import HumanMessage, AIMessage

class State(MessagesState):
    city: str

def read_city(state: State) -> dict:
    text = state["messages"][-1].content
    for city in ["Delhi", "Mumbai", "Chennai", "Kolkata"]:
        if city.lower() in text.lower():
            return {"city": city}
    return {}

def route(state: State) -> Literal["ask_city", "show_weather"]:
    return "show_weather" if state.get("city") else "ask_city"

def ask_city(state: State) -> dict:
    return {"messages": [AIMessage(content="Which city?")]}

def show_weather(state: State) -> dict:
    return {"messages": [AIMessage(content=f"Showing weather for {state['city']}.")]}

builder = StateGraph(State)
builder.add_node("read_city", read_city)
builder.add_node("ask_city", ask_city)
builder.add_node("show_weather", show_weather)
builder.add_edge(START, "read_city")
builder.add_conditional_edges("read_city", route)
builder.add_edge("ask_city", END)
builder.add_edge("show_weather", END)
graph = builder.compile()

for text in ["What is the weather?", "Weather in Chennai please"]:
    result = graph.invoke({"messages": [HumanMessage(content=text)]})
    print(text, "->", result["messages"][-1].content)
```

```text
What is the weather? -> Which city?
Weather in Chennai please -> Showing weather for Chennai.
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A restaurant reservation assistant tracked messages alongside dedicated fields for party size preferred time and confirmed status letting a routing node check whether the booking was complete without needing to re-parse the entire message history every single turn.

---

## 6. Code Implementation

A conversation state tracking messages plus a structured user_name field extracted during the chat.

```python
from typing import TypedDict, Annotated
from langgraph.graph.message import add_messages
from langchain_core.messages import HumanMessage
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini")

class State(TypedDict):
    messages: Annotated[list, add_messages]
    user_name: str

def extract_name(state: State) -> dict:
    last = state["messages"][-1].content
    if "my name is" in last.lower():
        name = last.lower().split("my name is")[-1].strip().split()[0].strip(".,!?").capitalize()
        return {"user_name": name}
    return {}

def call_model(state: State) -> dict:
    response = model.invoke(state["messages"])
    return {"messages": [response]}

builder = StateGraph(State)
builder.add_node("extract_name", extract_name)
builder.add_node("call_model", call_model)
builder.add_edge(START, "extract_name")
builder.add_edge("extract_name", "call_model")
builder.add_edge("call_model", END)

graph = builder.compile()
result = graph.invoke({"messages": [HumanMessage(content="Hi, my name is Priya.")], "user_name": ""})
print("Extracted name:", result["user_name"])
print("Reply:", result["messages"][-1].content)
```

---

## 7. Libraries & Ecosystem

- langgraph.graph.MessagesState a ready base class with a messages field to extend with your own fields.
- langgraph.graph.message.add_messages the reducer behind that messages field.
- TypedDict or Pydantic or dataclass from the State Management module for defining the full state.
- Python's re module for simple extraction or a model with structured output for messy real text.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Keeps structured facts easily accessible without needing to re-parse message text every time.
- Reuses every state management concept already covered no new mechanism needed.
- Makes routing and business logic based on conversation progress far simpler and more reliable.

### 8.2 Limitations

- Structured fields can drift out of sync with messages if a node forgets to update them.
- Deciding what deserves its own dedicated field versus staying implicit in message text needs real judgment.

### 8.3 Alternatives to consider

To keep the messages part of the state small in long conversations see the next topic Message Reducers for deleting messages with RemoveMessage and Module 10 Memory for summarisation.

---

## 9. Best Practices

- Add a dedicated state field for any fact the graph's logic needs to check repeatedly rather than re-parsing messages each time.
- Keep structured fields updated consistently whenever a node extracts or confirms new information.
- Design conversation state deliberately upfront exactly like any other state design covered in the State Management module.

---

## 10. Real Company Usage

LangChain 1.x create_agent builds its agent state the same way: a messages field with add_messages and room for extra custom fields through a state schema. So this pattern is the standard shape for agent state and not a special trick.

Form-filling assistants such as booking or loan application or support ticket bots typically store each required slot in its own field. A router then checks which slots are still empty and asks only for those.

Keeping facts in typed fields also makes them easy to log and analyse and to save to a business database once the conversation ends.

---

## 11. Hands-on Project

Here is a booking assistant that fills its fields across two turns. It uses regular expressions for extraction and a checkpointer so the fields survive between calls.

```python
import re
from typing import TypedDict, Annotated
from langgraph.graph.message import add_messages
from langchain_core.messages import HumanMessage
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import MemorySaver

class State(TypedDict):
    messages: Annotated[list, add_messages]
    party_size: int
    preferred_time: str
    is_confirmed: bool

SIZE = re.compile(r"\b(\d+)\s*(?:people|guests|persons)\b")
TIME = re.compile(r"\b(\d{1,2}(?::\d{2})?\s*(?:am|pm))\b")

def extract_details(state: State) -> dict:
    text = state["messages"][-1].content.lower()
    updates = {}
    size = SIZE.search(text)
    if size:
        updates["party_size"] = int(size.group(1))
    time = TIME.search(text)
    if time:
        updates["preferred_time"] = time.group(1).replace(" ", "")
    return updates

def check_complete(state: State) -> dict:
    complete = state["party_size"] > 0 and bool(state["preferred_time"])
    return {"is_confirmed": complete}

builder = StateGraph(State)
builder.add_node("extract_details", extract_details)
builder.add_node("check_complete", check_complete)
builder.add_edge(START, "extract_details")
builder.add_edge("extract_details", "check_complete")
builder.add_edge("check_complete", END)
graph = builder.compile(checkpointer=MemorySaver())

config = {"configurable": {"thread_id": "booking-7"}}
first = graph.invoke({
    "messages": [HumanMessage(content="I need a table for 4 people, my name is Sam")],
    "party_size": 0,
    "preferred_time": "",
    "is_confirmed": False,
}, config=config)
print("Turn 1:", first["party_size"], repr(first["preferred_time"]), first["is_confirmed"])

second = graph.invoke({"messages": [HumanMessage(content="Make it 7:30 pm")]}, config=config)
print("Turn 2:", second["party_size"], repr(second["preferred_time"]), second["is_confirmed"])
print("Messages stored:", len(second["messages"]))
```

```text
Turn 1: 4 '' False
Turn 2: 4 '7:30pm' True
Messages stored: 2
```

In turn 1 only the party size was found so is_confirmed stayed False. In turn 2 the user sent only the time. party_size kept its value 4 because extract_details did not return it this time. Now both fields are filled and is_confirmed becomes True. Only the very first call passes default values for the extra fields because later calls load them from the checkpoint.

---

## 12. Production Tips & Debugging

- If routing logic seems to need re-parsing message text repeatedly that is a sign the relevant fact deserves its own dedicated state field instead.
- Keep extraction logic for structured fields well-tested since a missed extraction leaves that field silently stale.
- Review conversation state design periodically as a graph grows checking whether new fields are needed for logic that has crept into parsing raw messages.

> **Common mistake**
> 
> Repeatedly re-parsing the latest message text for the same fact in multiple different nodes instead of extracting it once into a dedicated state field that every node can then read directly.

---

## 13. Summary

Conversation state combines the messages history with any structured facts a conversation needs to track all in one place.

- It reuses every state management concept already covered applied specifically to conversational graphs.
- Dedicated fields for extracted facts avoid repeatedly re-parsing raw message text.
- The next topic Message Reducers looks specifically at reducers designed for managing message lists.

