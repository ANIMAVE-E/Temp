# Chat Prompts

*AI Engineer › LangGraph › Prompt Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/chat-prompts

PromptTemplate from earlier in this module builds one plain block of text. ChatPromptTemplate goes further. It builds a whole list of messages with roles: the system instructions and a slot for the earlier conversation and the latest human turn all combined in one reusable template.

You used it briefly in the LLM Node topic. This topic covers it properly because it is the standard way to build a multi-role prompt for a conversational LangGraph node and it brings together PromptTemplate and the system prompt craft from the last three topics.

![ChatPromptTemplate combining system human and placeholder slots into one reusable structured template](../images/chat-prompts/1786084725614-358037243.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a support agent had six nodes and each one built its own list of SystemMessage and HumanMessage objects by hand. Two nodes forgot to include the earlier conversation so the bot kept asking customers for their order number again. They defined one shared ChatPromptTemplate with the system persona and a history slot and the latest message. Every node now builds its messages the same way and the repeated questions stopped.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Building a list of message objects by hand in every node repeats the same structural code and lets small differences creep in between nodes such as a missing history or a slightly different system prompt.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> ChatPromptTemplate gives one reusable and checked way to build a full multi-role message list. Conversational prompt construction stays consistent across a codebase.

---

## 2. Core Concepts

### 2.1 from_messages builds a structured template

ChatPromptTemplate.from_messages takes a list of (role, text) pairs. The common roles are system and human and ai. Each text can contain placeholders in curly braces exactly like PromptTemplate and they all appear together in prompt.input_variables.

Like PromptTemplate it is a Runnable. prompt.invoke(values) returns a ChatPromptValue and .to_messages() turns that into a plain list of message objects. You can also pass the prompt value straight to a chat model or join them with prompt | model.

### 2.2 MessagesPlaceholder for conversation history

MessagesPlaceholder reserves a slot for a whole list of earlier messages. When you invoke the template you pass the list under the same name and every message is inserted in order. A shorthand ('placeholder', '{history}') does the same thing and makes the history optional so it can be left out on the first turn. MessagesPlaceholder('history', optional=True) is the long form.

### 2.3 invoke fills in every slot at once

Calling invoke with a dict fills every slot at once: simple variables and the message history. If a required variable is missing you get the same clear missing variables error as with PromptTemplate.

### 2.4 Reused across every conversational node

Defined once a ChatPromptTemplate keeps the structure (system instructions then history then latest input) identical in every node that uses it. One subtle point matters in LangGraph. If the node stores only the model's reply in state the next turn's history will contain AI messages but none of the user's questions. Store the human message together with the reply as the code below does.

| Component | Purpose |
|---|---|
| ("system", "...") | The fixed system instructions |
| MessagesPlaceholder("history") | A slot for the earlier conversation |
| ("placeholder", "{history}") | Shorthand for an optional history slot |
| ("human", "{input}") | The latest user input |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using ChatPromptTemplate**
> 
> - Define the template with from_messages: system text and a MessagesPlaceholder for history and a human slot.
> - Call invoke with the history list and the current input.
> - The result is a prompt value that holds a full list of message objects.
> - Pass it to a chat model's invoke or ainvoke.
> - Save both the human message and the model's reply to state so the next turn has the full history.

![A system role a human role and a placeholder for prior messages all part of one template](../images/chat-prompts/1786084727549-430030320.png)

---

## 4. Architecture & System Design

### 4.1 ChatPromptTemplate versus plain PromptTemplate

PromptTemplate produces one string which the model receives as a single human message. ChatPromptTemplate produces several messages with their own roles. Chat models are trained to treat system and human and ai roles differently so keeping instructions in the system role and the user's words in the human role gives more reliable behaviour.

![PromptTemplate producing one plain text block versus ChatPromptTemplate producing multiple structured message roles](../images/chat-prompts/1786084729143-530419433.png)

---

## 5. Examples

### 5.1 A simple example

A minimal ChatPromptTemplate with system and human roles and no history. It prints the variables it expects and the messages it builds.

```python
from langchain_core.prompts import ChatPromptTemplate

prompt = ChatPromptTemplate.from_messages([
    ("system", "You are a {role}. Answer in one sentence."),
    ("human", "{question}"),
])

print(prompt.input_variables)
for message in prompt.invoke({"role": "cricket coach", "question": "How do I bowl a yorker?"}).to_messages():
    print(f"{message.type}: {message.content}")

```

```text
['question', 'role']
system: You are a cricket coach. Answer in one sentence.
human: How do I bowl a yorker?
```

### 5.2 A slightly bigger example

A template with MessagesPlaceholder filled with an earlier exchange. The history lands between the system message and the new question in the right order.

```python
from langchain_core.messages import HumanMessage, AIMessage
from langchain_core.prompts import ChatPromptTemplate, MessagesPlaceholder

prompt = ChatPromptTemplate.from_messages([
    ("system", "You are a helpful travel planning assistant."),
    MessagesPlaceholder("history"),
    ("human", "{input}"),
])

history = [
    HumanMessage(content="I am planning a trip to Kerala"),
    AIMessage(content="Lovely choice. Munnar, Alleppey and Kochi are popular stops."),
]

messages = prompt.invoke({"history": history, "input": "What is the best time of year to go?"}).to_messages()
for message in messages:
    print(f"{message.type}: {message.content}")

```

```text
system: You are a helpful travel planning assistant.
human: I am planning a trip to Kerala
ai: Lovely choice. Munnar, Alleppey and Kochi are popular stops.
human: What is the best time of year to go?
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A customer support agent can share one ChatPromptTemplate across every conversational node: the system instructions defining the support persona and a MessagesPlaceholder carrying the conversation and the latest customer message. The structure stays identical everywhere it is used.

---

## 6. Code Implementation

A ChatPromptTemplate combining a system role and conversation history and the latest human input inside a LangGraph node. The node returns both the human message and the reply so the history stays complete.

```python
from typing import TypedDict, Annotated
from langgraph.graph.message import add_messages
from langchain_core.messages import HumanMessage
from langchain_core.prompts import ChatPromptTemplate, MessagesPlaceholder
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-5-mini")
prompt = ChatPromptTemplate.from_messages([
    ("system", "You are a concise, friendly assistant. Keep replies under two sentences."),
    MessagesPlaceholder("history"),
    ("human", "{input}"),
])

class State(TypedDict):
    messages: Annotated[list, add_messages]
    input: str

def call_model(state: State) -> dict:
    formatted = prompt.invoke({"history": state["messages"], "input": state["input"]})
    response = model.invoke(formatted)
    return {"messages": [HumanMessage(content=state["input"]), response]}

builder = StateGraph(State)
builder.add_node("call_model", call_model)
builder.add_edge(START, "call_model")
builder.add_edge("call_model", END)

graph = builder.compile()
result = graph.invoke({"messages": [], "input": "What is LangGraph?"})
print(result["messages"][-1].content)
```

---

## 7. Libraries & Ecosystem

- langchain_core.prompts.ChatPromptTemplate: the class covered in this topic.
- langchain_core.prompts.MessagesPlaceholder: reserves a slot for the conversation history.
- add_messages from Module 6: the reducer that builds up the history list in state.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Keeps the multi-role message structure consistent and reusable across every conversational node.
- MessagesPlaceholder inserts the history cleanly without manual list building.
- Checks for missing variables and plugs into models with invoke or the pipe operator.

### 8.2 Limitations

- Slightly more setup than a plain PromptTemplate when only one message is needed.
- It does not manage history for you. Your graph state must store the full conversation and long histories need trimming to fit the context window.
- A well-built template still needs good content: the system text matters most.

### 8.3 Alternatives to consider

To connect several prompt and model steps in sequence instead of shaping one prompt see Prompt Chaining. It is the next topic in this module.

---

## 9. Best Practices

- Use ChatPromptTemplate instead of hand-built message lists for any conversational node.
- Include a MessagesPlaceholder whenever earlier conversation must reach the model.
- Store both the human message and the AI reply in state on every turn.
- Define shared templates once and reuse them across nodes.

---

## 10. Real Company Usage

ChatPromptTemplate with MessagesPlaceholder is the pattern shown throughout LangChain's own documentation for conversational prompts and it is the usual choice in LangGraph applications.

Teams building multi-node conversational agents commonly define one shared template for the persona and history structure and reuse it in every node that talks to the user.

For long conversations teams trim the history before it reaches the placeholder (for example with trim_messages from langchain_core.messages) so the prompt stays inside the context window.

---

## 11. Hands-on Project

Here is a working two-turn conversation using a shared ChatPromptTemplate. It checks that the second question can rely on the first.

```python
from typing import TypedDict, Annotated
from langgraph.graph.message import add_messages
from langchain_core.messages import HumanMessage
from langchain_core.prompts import ChatPromptTemplate, MessagesPlaceholder
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-5-mini")
prompt = ChatPromptTemplate.from_messages([
    ("system", "You are a helpful travel planning assistant. Keep replies brief."),
    MessagesPlaceholder("history"),
    ("human", "{input}"),
])

class State(TypedDict):
    messages: Annotated[list, add_messages]
    input: str

def call_model(state: State) -> dict:
    formatted = prompt.invoke({"history": state["messages"], "input": state["input"]})
    response = model.invoke(formatted)
    return {"messages": [HumanMessage(content=state["input"]), response]}

builder = StateGraph(State)
builder.add_node("call_model", call_model)
builder.add_edge(START, "call_model")
builder.add_edge("call_model", END)

graph = builder.compile()

state = {"messages": [], "input": "I am planning a trip to Kerala"}
state = graph.invoke(state)
state["input"] = "What is the best time of year to go?"
state = graph.invoke(state)

print(state["messages"][-1].content)
```

Run this script and check the final reply. The second question never mentions Kerala yet the answer should be about Kerala. Both the first question and the first reply were saved to state so the MessagesPlaceholder passed the full conversation to the second model call. Print state["messages"] to see the four messages in order.

---

## 12. Production Tips & Debugging

- Print the messages from prompt.invoke(...).to_messages() while debugging to confirm every role and slot is filled as expected.
- Keep the MessagesPlaceholder name the same in the template and in the invoke dict.
- If the bot forgets what the user said check that the node saves the human message to state and not only the reply.
- Trim long histories before they reach the template so the prompt fits the context window.

> **Common mistake**
> 
> Leaving out MessagesPlaceholder or saving only the model's replies to state. Either way the model loses what the user said earlier even though the graph appears to be keeping history.

---

## 13. Summary

ChatPromptTemplate structures a full multi-role message list (system instructions and conversation history and current input) in one reusable template.

- MessagesPlaceholder inserts the history from state and the node must save both sides of each turn.
- It removes repeated and error-prone manual message building across nodes.
- The next topic Prompt Chaining covers connecting several prompt and model steps in sequence.

