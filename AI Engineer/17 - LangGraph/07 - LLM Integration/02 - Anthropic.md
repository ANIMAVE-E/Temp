# Anthropic

*AI Engineer › LangGraph › LLM Integration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/anthropic

The previous topic covered OpenAI. Anthropic is the company behind the Claude models and a strong alternative. ChatAnthropic gives Claude the same LangChain interface you already know from ChatOpenAI: invoke and ainvoke and bind_tools.

This is LangChain's shared provider interface in action. A node written for ChatOpenAI usually moves to ChatAnthropic by changing the import and the line that creates the model. Section 2.4 lists the few Claude specific details that still need attention.

![ChatAnthropic wrapping the Claude API sharing the same invoke interface as ChatOpenAI](../images/anthropic/1786084132560-197276607.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team found their agent performed noticeably better on long nuanced reasoning tasks after switching from one provider to Claude through ChatAnthropic. Because their node code already used the standard LangChain chat model interface the actual code change needed was minimal just the import and constructor line.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Different model providers have genuinely different strengths and locking a codebase tightly to one specific provider's API makes evaluating or switching to another needlessly expensive.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> ChatAnthropic sharing LangChain's standard interface lets a team evaluate or adopt Claude models with minimal code change from any other provider.

---

## 2. Core Concepts

### 2.1 Installing and authenticating

ChatAnthropic comes from the langchain-anthropic package (pip install langchain-anthropic and import from langchain_anthropic). It reads the key from the ANTHROPIC_API_KEY environment variable by default.

### 2.2 Choosing a Claude model

The model parameter picks a Claude model. Anthropic offers three tiers: Opus is the most capable and Sonnet balances speed and capability and Haiku is the fastest and cheapest. Model ids look like claude-opus-5-5 or claude-sonnet-5-5 or claude-haiku-5-5. Older ids such as claude-3-5-sonnet-20241022 have been retired and now return an error. Check Anthropic's models overview page for the current list before you pick one.

### 2.3 The same familiar interface

invoke ainvoke and bind_tools all work identically to ChatOpenAI meaning every pattern covered throughout this entire course LLM nodes tool calling async nodes applies directly.

### 2.4 Provider-specific configuration differences

A few details differ from OpenAI. First the newest Claude models do not accept sampling settings like temperature or top_p. Sending them returns an error so leave them out and control depth with Anthropic's effort setting instead. Second Anthropic's API requires max_tokens on every request. ChatAnthropic fills a default but it is clearer to set it yourself. Third current Claude models think before answering so response.content can be a list of blocks such as a thinking block and a text block instead of a plain string. Use response.text to get just the answer text. Fourth Anthropic takes the system prompt in a separate field and ChatAnthropic moves your SystemMessage there for you.

| Aspect | Compared with ChatOpenAI |
|---|---|
| invoke and ainvoke and bind_tools | Identical interface |
| temperature and top_p | Not accepted by the newest Claude models. Use effort instead |
| max_tokens | Required by Anthropic's API. Set it explicitly |
| response.content | Can be a list of blocks. Use response.text for the answer |
| SystemMessage | Sent in Anthropic's separate system field automatically |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using ChatAnthropic**
> 
> - Install langchain-anthropic and set the ANTHROPIC_API_KEY environment variable.
> - Import ChatAnthropic and create it with a current model id and max_tokens.
> - Use it inside any node like ChatOpenAI. Read the answer with response.text.
> - Bind tools with bind_tools exactly as with any other provider.

![The model parameter choosing which Claude model trading off speed and cost](../images/anthropic/1786084134583-133504724.png)

---

## 4. Architecture & System Design

### 4.1 Provider swap with unchanged node code

Whether a node uses ChatOpenAI or ChatAnthropic the node's own code stays essentially the same since both share LangChain's standard interface.

![ChatOpenAI and ChatAnthropic both feeding into the same unchanged node code](../images/anthropic/1786084136163-664685098.png)

---

## 5. Examples

### 5.1 A simple example

First check the setup outside any graph. The first print shows whether the reply came back as a list of blocks. The second prints only the answer text.

```python
from langchain_anthropic import ChatAnthropic

model = ChatAnthropic(model="claude-opus-5-5", max_tokens=4096)
response = model.invoke("Explain what a vector database is in one sentence.")

print([block["type"] for block in response.content] if isinstance(response.content, list) else "plain string")
print(response.text)
print(response.usage_metadata)
```

On a current Claude model the first line usually shows a thinking block followed by a text block. That is why response.text is safer than response.content when you want a string.

### 5.2 A slightly bigger example

Here is the same question and answer node from the OpenAI topic built with init_chat_model. Switching provider means changing one string in the MODELS dict.

```python
from typing import TypedDict
from langchain.chat_models import init_chat_model
from langgraph.graph import StateGraph, START, END

MODELS = {
    "openai": "openai:gpt-4o-mini",
    "anthropic": "anthropic:claude-opus-5-5",
}
model = init_chat_model(MODELS["anthropic"], max_tokens=4096)

class State(TypedDict):
    question: str
    answer: str

def answer_node(state: State) -> dict:
    response = model.invoke(state["question"])
    return {"answer": response.text}

builder = StateGraph(State)
builder.add_node("answer_node", answer_node)
builder.add_edge(START, "answer_node")
builder.add_edge("answer_node", END)
graph = builder.compile()

print(graph.invoke({"question": "Name two Indian UPI apps.", "answer": ""})["answer"])
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A legal document summarization tool switched to ChatAnthropic specifically for its strength handling long detailed documents while keeping the rest of the graph nodes edges state completely unchanged from its original ChatOpenAI-based design.

---

## 6. Code Implementation

A LangGraph node using ChatAnthropic. Compared with the OpenAI version the import and model line changed and the node reads response.text.

```python
from typing import TypedDict
from langchain_anthropic import ChatAnthropic
from langgraph.graph import StateGraph, START, END

model = ChatAnthropic(model="claude-opus-5-5", max_tokens=4096)

class State(TypedDict):
    question: str
    answer: str

def answer_node(state: State) -> dict:
    response = model.invoke(state["question"])
    return {"answer": response.text}

builder = StateGraph(State)
builder.add_node("answer_node", answer_node)
builder.add_edge(START, "answer_node")
builder.add_edge("answer_node", END)

graph = builder.compile()
result = graph.invoke({"question": "What is LangGraph in one sentence?", "answer": ""})
print(result["answer"])
```

---

## 7. Libraries & Ecosystem

- langchain-anthropic the package providing ChatAnthropic.
- The ANTHROPIC_API_KEY environment variable for authentication.
- langchain.chat_models.init_chat_model with an anthropic:model-id string as a provider neutral way to create the model.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Strong at long documents and careful multi-step reasoning and coding. Current Claude models have very large context windows.
- Shares LangChain's interface so trying it on an existing graph is quick.
- Reliable tool calling that fits every agent pattern in this course.

### 8.2 Limitations

- A paid API that needs the same cost monitoring as any provider.
- Claude specific rules such as no temperature on the newest models and content as a list of blocks mean some OpenAI style code needs small changes.

### 8.3 Alternatives to consider

Gemini the next topic in this module is another major provider worth evaluating following this exact same consistent-interface pattern.

---

## 9. Best Practices

- Evaluate multiple providers on your specific use case before committing since strengths genuinely vary by task type.
- Keep node code written against the standard LangChain interface avoiding provider-specific code that would complicate a future switch.
- Store the ANTHROPIC_API_KEY securely exactly like any other provider's credentials.

---

## 10. Real Company Usage

Anthropic's Messages API supports prompt caching. A long system prompt or document marked for caching is billed at a much lower rate when it is reused within a few minutes. ChatAnthropic passes these cache settings through which helps graphs that send the same long context on every call.

Some production systems use more than one provider. They route different nodes to whichever model does that job best and keep a second provider as a fallback. Module 20 covers fallback models.

Because ChatAnthropic shares LangChain's interface an evaluation run on Claude usually needs only the model line changed. LangSmith in Module 21 can compare those runs side by side.

---

## 11. Hands-on Project

Here is a working tool-calling agent using ChatAnthropic. Apart from the import and the model line it matches the OpenAI version from the previous topic.

```python
from typing import TypedDict, Annotated
from langchain_core.tools import tool
from langchain_anthropic import ChatAnthropic
from langgraph.prebuilt import ToolNode, tools_condition
from langgraph.graph import StateGraph, START, END
from langgraph.graph.message import add_messages

@tool
def convert_to_celsius(fahrenheit: float) -> str:
    """Convert a Fahrenheit temperature to Celsius."""
    celsius = (fahrenheit - 32) * 5 / 9
    return f"{fahrenheit}F is {round(celsius, 1)}C"

tools = [convert_to_celsius]
model = ChatAnthropic(model="claude-opus-5-5", max_tokens=4096).bind_tools(tools)
tool_node = ToolNode(tools)

class State(TypedDict):
    messages: Annotated[list, add_messages]

def call_model(state: State) -> dict:
    response = model.invoke(state["messages"])
    return {"messages": [response]}

builder = StateGraph(State)
builder.add_node("call_model", call_model)
builder.add_node("tools", tool_node)
builder.add_edge(START, "call_model")
builder.add_conditional_edges("call_model", tools_condition)
builder.add_edge("tools", "call_model")

graph = builder.compile()
result = graph.invoke({"messages": [("human", "What is 98.6 fahrenheit in celsius?")]})
print(result["messages"][-1].text)
```

Run this script and compare it with the OpenAI version. The graph and tool binding and routing are unchanged. The only edits are the import and the model line and reading the final answer with .text. The model should call convert_to_celsius and answer that 98.6F is 37.0C.

---

## 12. Production Tips & Debugging

- Benchmark quality and latency on your own examples before choosing a provider.
- Keep provider settings in the line that creates the model so they never leak into node logic.
- If you get an error about temperature or an unknown model id check Anthropic's current models page and remove sampling settings.

> **Common mistake**
> 
> Writing node logic that depends on provider-specific response details beyond the standard content and tool_calls fields silently breaking portability when swapping to a different provider later.

---

## 13. Summary

ChatAnthropic gives Claude models the same standard LangChain interface as ChatOpenAI keeping node code portable between providers.

- invoke ainvoke and bind_tools all work identically minimizing code change when switching.
- Different providers have genuinely different strengths worth evaluating for a specific use case.
- The next topic Gemini covers Google's model family through this same consistent LangChain interface.

