# HumanMessage

*AI Engineer › LangGraph › Messages* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/humanmessage

Earlier modules used plain tuples like ("human", "some text") inside a messages list. That is a shorthand LangChain accepts. HumanMessage is the real object behind that shorthand. It represents exactly one thing: something a real person said wrapped so a model and the rest of LangChain can work with it consistently.

This module looks at the actual message classes LangChain provides. They are HumanMessage and AIMessage and ToolMessage and SystemMessage. We start here with HumanMessage which is the most fundamental one because it represents the user's input.

![A real person's words wrapped in a HumanMessage carrying them into the graph](../images/humanmessage/1786065356968-734534519.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a multi-turn chatbot initially passed plain strings around for user input. Once they needed to distinguish user messages from the model's own replies in a shared history list they switched to HumanMessage and AIMessage objects making the distinction explicit and unambiguous.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A plain string carries no information about who said it. Once a conversation has multiple speakers human and model an unlabeled string makes it impossible to tell them apart reliably.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> HumanMessage explicitly labels a piece of text as coming from a real person keeping a conversation history unambiguous as it grows.

---

## 2. Core Concepts

### 2.1 HumanMessage wraps user input

Importing HumanMessage from langchain_core.messages and constructing it with a content string is the proper explicit way to represent something a user said.

### 2.2 The content field holds the actual text

A HumanMessage's content attribute holds what the person said. It is usually a plain string. For multimodal input it can instead be a list of content blocks such as a text block and an image block. That is the field a model reads when generating its reply.

### 2.3 Part of a shared message class family

HumanMessage is one of several message types alongside AIMessage ToolMessage and SystemMessage all sharing a similar structure but each representing a different speaker or role.

### 2.4 The tuple shorthand versus the real object

The tuple shorthand ("human", "text") from earlier modules is converted into a real HumanMessage at two points. A chat model converts it when you call model.invoke. The add_messages reducer converts it when it is added to state. A plain operator.add reducer does not convert anything so the tuple stays a tuple inside state. Using the object directly is more explicit and lets you set extra fields such as name.

| Representation | Use Case |
|---|---|
| ("human", "text") tuple | Quick convenient shorthand |
| HumanMessage(content="text") | Explicit and supports extra fields such as name and id |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using HumanMessage**
> 
> - Import HumanMessage from langchain_core.messages.
> - Construct one with the user's text as the content argument.
> - Add it to the messages list in state.
> - A model node reading that list sees it clearly labeled as coming from the user.

![Message types HumanMessage from a person AIMessage from the model](../images/humanmessage/1786065358821-699374993.png)

---

## 4. Architecture & System Design

### 4.1 The content field

Besides content a HumanMessage has a few optional fields. name labels which person spoke and is useful in a group chat. id is a unique identifier that the add_messages reducer uses to update or remove a specific message later. additional_kwargs holds provider specific extras and is rarely needed for user input. The type attribute is always the string human.

![A HumanMessage's content field holding the actual text](../images/humanmessage/1786065360410-607925723.png)

---

## 5. Examples

### 5.1 A simple example

Constructing a single HumanMessage directly and checking its fields. No API key is needed.

```python
from langchain_core.messages import HumanMessage

msg = HumanMessage(content="What is LangGraph used for?", name="rohan")

print(msg.type)
print(msg.content)
print(msg.name)
print(isinstance(msg.content, str))

# human
# What is LangGraph used for?
# rohan
# True
```

### 5.2 A slightly bigger example

Seeing where the tuple shorthand becomes a real HumanMessage. convert_to_messages is the same helper chat models use and it also turns a bare string into a HumanMessage. The two tiny graphs show that operator.add keeps the tuple as it is while add_messages converts it.

```python
import operator
from typing import TypedDict, Annotated
from langchain_core.messages import convert_to_messages
from langgraph.graph import StateGraph, START, END
from langgraph.graph.message import add_messages

converted = convert_to_messages([("human", "Hi"), "Hello again"])
print([(type(m).__name__, m.content) for m in converted])

class PlainState(TypedDict):
    messages: Annotated[list, operator.add]

class ReducerState(TypedDict):
    messages: Annotated[list, add_messages]

def build(state_class):
    builder = StateGraph(state_class)
    builder.add_node("noop", lambda state: {})
    builder.add_edge(START, "noop")
    builder.add_edge("noop", END)
    return builder.compile()

plain = build(PlainState).invoke({"messages": [("human", "Hi")]})
reduced = build(ReducerState).invoke({"messages": [("human", "Hi")]})
print(type(plain["messages"][0]).__name__)
print(type(reduced["messages"][0]).__name__)

# [('HumanMessage', 'Hi'), ('HumanMessage', 'Hello again')]
# tuple
# HumanMessage

```

This is why later code in this module and most real agents use add_messages for the messages field. The Message Reducers topic at the end of this module covers it in detail.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A customer support chatbot wrapped every incoming customer message as a HumanMessage before adding it to the shared conversation state keeping a clean unambiguous record of exactly what the customer said at each turn.

---

## 6. Code Implementation

A node constructing a HumanMessage explicitly and using it in a model call.

```python
from typing import TypedDict, Annotated
import operator
from langchain_core.messages import HumanMessage
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini")

class State(TypedDict):
    messages: Annotated[list, operator.add]

def add_user_message(state: State) -> dict:
    return {"messages": [HumanMessage(content="What is LangGraph used for?")]}

def call_model(state: State) -> dict:
    response = model.invoke(state["messages"])
    return {"messages": [response]}

builder = StateGraph(State)
builder.add_node("add_user_message", add_user_message)
builder.add_node("call_model", call_model)
builder.add_edge(START, "add_user_message")
builder.add_edge("add_user_message", "call_model")
builder.add_edge("call_model", END)

graph = builder.compile()
result = graph.invoke({"messages": []})
print(result["messages"][-1].content)
```

This needs langchain-openai and an OPENAI_API_KEY. The printed line is the model's own explanation of LangGraph so the wording changes from run to run. The final state holds two messages: the HumanMessage and the AIMessage the model returned.

---

## 7. Libraries & Ecosystem

- langchain_core.messages.HumanMessage the class representing user input.
- operator.add the standard reducer for a growing messages list from the earlier Reducers topic.
- Any LangChain chat model accepting a list of message objects including HumanMessage directly.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Makes it explicit and unambiguous that a piece of text came from a real person.
- Works directly with any LangChain chat model no extra conversion needed.
- Supports additional fields beyond content when a use case genuinely needs them.

### 8.2 Limitations

- Slightly more verbose than the plain tuple shorthand for the simplest cases.
- It identifies the role but not the person. In a multi-user chat set the optional name field such as HumanMessage(content="Hi", name="priya") and note that not every provider sends name to the model.

### 8.3 Alternatives to consider

For the model's own generated reply rather than user input AIMessage the next topic in this module is the matching counterpart class.

---

## 9. Best Practices

- Use HumanMessage explicitly once a graph handles more than the simplest single-turn interaction.
- Keep the content field focused on the actual user text not mixed with unrelated metadata.
- Reach for the tuple shorthand only for quick throwaway examples not production code.

---

## 10. Real Company Usage

Every production conversational LangGraph agent uses HumanMessage or the equivalent tuple shorthand as the standard way to represent user turns in a shared message history.

Teams building multi-turn assistants rely on the clear human versus AI distinction these message classes provide especially once a conversation history grows long.

LangChain's own create_agent in LangChain 1.x and LangGraph's MessagesState both store the conversation as a list of these message objects. The LangSmith tracing UI also shows each turn labelled by its message type which makes HumanMessage the label you will see for every user turn when debugging.

---

## 11. Hands-on Project

Here is a working two-turn conversation using HumanMessage explicitly for each user turn.

```python
from typing import TypedDict, Annotated
import operator
from langchain_core.messages import HumanMessage
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini")

class State(TypedDict):
    messages: Annotated[list, operator.add]

def call_model(state: State) -> dict:
    response = model.invoke(state["messages"])
    return {"messages": [response]}

builder = StateGraph(State)
builder.add_node("call_model", call_model)
builder.add_edge(START, "call_model")
builder.add_edge("call_model", END)

graph = builder.compile()

first_turn = graph.invoke({"messages": [HumanMessage(content="My name is Rohan")]})
second_turn = graph.invoke({
    "messages": first_turn["messages"] + [HumanMessage(content="What is my name?")]
})
print(second_turn["messages"][-1].content)
```

Run this script with OPENAI_API_KEY set and it prints a reply such as Your name is Rohan. The graph itself has no memory. The second call works only because first_turn["messages"] carried the first HumanMessage and the model's AIMessage into the new list. Remove that part and the model has no way to know the name.

---

## 12. Production Tips & Debugging

- Print a message's type alongside its content during debugging confirming HumanMessage and AIMessage are not being mixed up.
- Prefer constructing HumanMessage explicitly in any code beyond a quick prototype for clarity.
- Remember content can technically hold more complex structures too like a list for multimodal input though plain text is the common case.

> **Common mistake**
> 
> Storing both sides of a conversation as plain strings. LangChain turns every bare string in a messages list into a HumanMessage so the model's earlier replies would be sent back as if the user had said them. Store user turns as HumanMessage and model replies as the AIMessage the model returned.

---

## 13. Summary

HumanMessage explicitly wraps text a real person said keeping a conversation history clear and unambiguous as it grows.

- Its content field holds the actual text the part a model reads directly.
- It is part of a shared message class family alongside AIMessage ToolMessage and SystemMessage.
- The next topic AIMessage covers the matching class representing the model's own generated replies.

