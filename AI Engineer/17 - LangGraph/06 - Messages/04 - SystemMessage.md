# SystemMessage

*AI Engineer › LangGraph › Messages* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/systemmessage

HumanMessage records what the user said. AIMessage records what the model replied. ToolMessage records what a tool returned. SystemMessage is different. It is not a turn in the conversation at all. It tells the model how to behave for the whole conversation: its role and tone and the rules it must follow.

You have already seen this idea as the system line inside ChatPromptTemplate in the earlier LLM Node topic. SystemMessage is the direct way to add the same instruction to a plain list of messages without a template.

![A SystemMessage setting overall behavior placed first before any conversation](../images/systemmessage/1786065520794-740441897.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A support chatbot kept drifting into overly long casual replies. Adding a single SystemMessage at the start of every conversation instructing the model to answer concisely and formally fixed the tone consistently across every single conversation without needing to repeat the instruction each turn.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Without a way to set consistent persistent instructions a model's tone and behavior can drift or need to be re-specified awkwardly in every single user message.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> SystemMessage sets consistent behavior and instructions once applying across the whole conversation without repeating it in every turn.

---

## 2. Core Concepts

### 2.1 SystemMessage sets behavior not conversation

Unlike HumanMessage or AIMessage a SystemMessage does not represent something said back and forth. It configures how the model should behave throughout the whole exchange.

### 2.2 Placement matters typically first

A SystemMessage goes at the very start of the messages list before any HumanMessage or AIMessage. Some providers accept system instructions only at the start. Anthropic for example takes them in a separate top-level system field and ChatAnthropic moves your SystemMessage there for you. Keeping exactly one SystemMessage at index 0 is the most portable choice.

### 2.3 Common uses for a system message

Setting a persona defining response format or tone listing hard constraints or providing background context are all typical common uses for a SystemMessage.

### 2.4 One SystemMessage usually covers a whole conversation

HumanMessage and AIMessage pile up one per turn. A single SystemMessage usually covers the whole conversation. You do not add a new one each turn. You either keep it stored at the start of the state or you prepend it again in the model node just before each call. Section 5.2 shows both options.

| Message Type | Represents |
|---|---|
| SystemMessage | Overall instructions and behavior not conversation |
| HumanMessage / AIMessage | The actual back-and-forth exchange |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using SystemMessage**
> 
> - Import SystemMessage from langchain_core.messages.
> - Write clear instructions covering persona and tone and hard constraints.
> - Put it first in the list sent to the model. Either store it in state once or prepend it inside the model node.
> - Make sure every model call in the conversation receives it. The model only sees the instructions on calls where the message is actually included.

![SystemMessage placed first HumanMessage second AIMessage third](../images/systemmessage/1786065522718-529124098.png)

---

## 4. Architecture & System Design

### 4.1 System versus conversational messages

A SystemMessage sets overall behavior distinct in purpose from HumanMessage and AIMessage that represent the actual back-and-forth exchange.

![SystemMessage setting behavior versus HumanMessage and AIMessage representing the actual exchange](../images/systemmessage/1786065524361-776021956.png)

---

## 5. Examples

### 5.1 A simple example

Here is the smallest possible use. A SystemMessage and one HumanMessage go into a plain Python list. Printing each message's type shows the role that LangChain will send to the provider.

```python
from langchain_core.messages import SystemMessage, HumanMessage

messages = [
    SystemMessage(content="You are a concise assistant. Answer in one short sentence."),
    HumanMessage(content="What is a StateGraph?"),
]

for message in messages:
    print(message.type, "->", message.content)
```

```text
system -> You are a concise assistant. Answer in one short sentence.
human -> What is a StateGraph?
```

The type field is how LangChain tells the provider which role each message plays. Pass this same list to model.invoke and the reply will follow the one sentence rule.

### 5.2 A slightly bigger example

There are two common ways to keep a SystemMessage in a LangGraph conversation. The first is to store it in state as the first message. The second is to keep it out of state and prepend it inside the model node on every call as Section 6 does. This example uses the first way with a fake model node so you can run it without an API key and watch where the SystemMessage stays as turns are added.

```python
from typing import TypedDict, Annotated
from langgraph.graph.message import add_messages
from langchain_core.messages import SystemMessage, HumanMessage, AIMessage
from langgraph.graph import StateGraph, START, END

SYSTEM_PROMPT = "You are a polite railway enquiry assistant. Keep replies short."

class State(TypedDict):
    messages: Annotated[list, add_messages]

def fake_model(state: State) -> dict:
    question = state["messages"][-1].content
    return {"messages": [AIMessage(content=f"(reply to: {question})")]}

builder = StateGraph(State)
builder.add_node("fake_model", fake_model)
builder.add_edge(START, "fake_model")
builder.add_edge("fake_model", END)
graph = builder.compile()

state = graph.invoke({"messages": [SystemMessage(content=SYSTEM_PROMPT), HumanMessage(content="Is the Rajdhani on time?")]})
state = graph.invoke({"messages": state["messages"] + [HumanMessage(content="Which platform?")]})

for message in state["messages"]:
    print(message.type, "|", message.content)
```

```text
system | You are a polite railway enquiry assistant. Keep replies short.
human | Is the Rajdhani on time?
ai | (reply to: Is the Rajdhani on time?)
human | Which platform?
ai | (reply to: Which platform?)
```

The SystemMessage stays at index 0 while the conversation grows after it. Storing it in state is simple but it means the instruction is saved with every conversation. Prepending it in the node keeps state clean and lets you change the instruction for all conversations by editing one constant. Most production graphs prefer prepending.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A legal document assistant used a SystemMessage instructing the model to always include a disclaimer about not being formal legal advice applied consistently across every conversation without needing every single node to remember to add it manually.

---

## 6. Code Implementation

A node that prepends a SystemMessage on every call. The instruction lives in the node and not in state so it is never duplicated as the conversation grows.

```python
from typing import TypedDict, Annotated
import operator
from langchain_core.messages import SystemMessage, HumanMessage
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini")

class State(TypedDict):
    messages: Annotated[list, operator.add]

def call_model(state: State) -> dict:
    system = SystemMessage(content="Answer in one short, plain sentence. No extra explanation.")
    full_messages = [system] + state["messages"]
    response = model.invoke(full_messages)
    return {"messages": [response]}

builder = StateGraph(State)
builder.add_node("call_model", call_model)
builder.add_edge(START, "call_model")
builder.add_edge("call_model", END)

graph = builder.compile()
result = graph.invoke({"messages": [HumanMessage(content="What is LangGraph?")]})
print(result["messages"][-1].content)
```

---

## 7. Libraries & Ecosystem

- langchain_core.messages.SystemMessage the class for setting behavior instructions.
- langchain_core.prompts.ChatPromptTemplate another way to add system instructions seen in the earlier LLM Node topic.
- Provider integrations such as ChatOpenAI and ChatAnthropic and ChatGoogleGenerativeAI which convert a SystemMessage into each provider's own format for system instructions.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Sets consistent tone persona and constraints across an entire conversation with one message.
- Keeps individual HumanMessage turns focused purely on the actual question or request.
- Widely supported and understood across every major chat model provider.

### 8.2 Limitations

- A model may still occasionally drift from system instructions especially with a very long conversation.
- Overly long or complicated system instructions can be harder for a model to follow consistently.

### 8.3 Alternatives to consider

When the system text has to change per user or per request Module 8 Prompt Engineering covers prompt templates and dynamic prompts and system prompt design in depth. They build on the same SystemMessage you learned here.

---

## 9. Best Practices

- Keep a SystemMessage focused and clear avoiding an overly long list of unrelated instructions.
- Set it once per conversation prepended consistently rather than repeating it in every node manually.
- Test that a model genuinely follows the system instructions across several different sample questions.

---

## 10. Real Company Usage

Every major chat API has a slot for system instructions. OpenAI's Chat Completions API uses the system role and its newer models also describe a developer role for the same job. Anthropic's Messages API has a separate top-level system field. The Gemini API has a system instruction setting. LangChain's SystemMessage is the one class that maps onto all of these.

Teams usually keep system prompt text in one place such as a constant or a config file or a prompt registry. This makes it easy to review and version and to change behavior across the whole application at once.

Teams also treat the system prompt as product behavior and test it. A common habit is a small set of sample questions that are run after every prompt change to check that tone and rules still hold.

---

## 11. Hands-on Project

Here is a working graph using a SystemMessage to establish a specific consistent persona across two different questions.

```python
from typing import TypedDict, Annotated
import operator
from langchain_core.messages import SystemMessage, HumanMessage
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini")

class State(TypedDict):
    messages: Annotated[list, operator.add]

def call_model(state: State) -> dict:
    system = SystemMessage(content=(
        "You are a friendly fitness coach. Keep every answer encouraging, "
        "under two sentences, and always end with a small actionable tip."
    ))
    full_messages = [system] + state["messages"]
    response = model.invoke(full_messages)
    return {"messages": [response]}

builder = StateGraph(State)
builder.add_node("call_model", call_model)
builder.add_edge(START, "call_model")
builder.add_edge("call_model", END)

graph = builder.compile()

result_one = graph.invoke({"messages": [HumanMessage(content="I missed my workout today")]})
result_two = graph.invoke({"messages": [HumanMessage(content="How much water should I drink?")]})

print(result_one["messages"][-1].content)
print(result_two["messages"][-1].content)
```

Run this script and read both replies. The two questions are completely different yet both replies should come back short and encouraging with a small tip at the end. That consistency comes from the single SystemMessage that the node adds before every call. Model output varies from run to run so your exact wording will differ.

---

## 12. Production Tips & Debugging

- If a model's tone feels inconsistent across turns check that the SystemMessage is being included on every single model call not just the first one.
- Keep system instructions specific and testable verifying the model genuinely follows each one across sample inputs.
- Store system prompt text as a shared constant or configuration value not duplicated across multiple nodes.

> **Common mistake**
> 
> Adding the SystemMessage only to the first model call and forgetting it on later calls. The model has no memory between calls so its behavior quietly drifts as the conversation continues. The opposite mistake also happens: storing a SystemMessage in state and also prepending one in the node which sends two copies on every call.

---

## 13. Summary

SystemMessage sets a model's overall behavior tone and constraints distinct from the actual back-and-forth conversation.

- Keep one SystemMessage first in the list and make sure it reaches every model call.
- Store it in state once or prepend it in the model node. Prepending keeps state clean and is the more common choice.
- It is the plain message version of the system line in ChatPromptTemplate.
- The next topic Message History looks at the growing list these messages live in.

