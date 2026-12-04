# LLM Node

*AI Engineer › LangGraph › Nodes* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/llm-node

A simple node from the previous topic does plain computation. An LLM node has exactly the same shape. It takes state and returns a partial update. The only difference is the work inside it. It calls a language model and uses the reply.

This is where LangChain and LangGraph connect in the way Module 1 described. A LangChain chat model object sits inside a plain LangGraph node function. You call it like any other Python object and put its response into the returned state update.

![A node function calling a chat model returning the reply as part of state](../images/llm-node/1786064129285-397086486.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a support assistant for an Indian bank needed one step in their graph to draft a reply to a customer question. They wrote a node that read the question from state and called a chat model with it. The node then returned the model's answer as a new state field. No special integration was needed beyond a normal function call.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Without a clean pattern for calling an LLM inside a graph step teams end up writing custom glue code every time a workflow needs a language model. Each step then handles prompts and replies in its own way and the graph becomes hard to read and test.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> An LLM node is just a node that calls a model. It fits the same shape as every other node. That keeps LLM calls a natural part of graph design rather than a special case with its own rules.

---

## 2. Core Concepts

### 2.1 A LangChain chat model as the core tool

A LangChain chat model such as ChatOpenAI is created once and then called inside a node function. Its invoke method accepts a plain string or a list of messages and returns an AIMessage object.

### 2.2 Building a prompt from state

The node reads the fields it needs from state. It formats them into a prompt and sends that prompt to the model. A plain string works for a quick question. A list of messages or a ChatPromptTemplate works better once you need a system instruction.

### 2.3 The model reply becomes a state update

The reply comes back as an AIMessage. Its content attribute usually holds a plain string. Some newer models return a list of content blocks such as reasoning and text. The text property of the AIMessage gives only the text part in both cases. The node returns that text as the changed field in its output dict.

### 2.4 Instantiate the model once not per call

Create the chat model object outside the node function at module level. The object holds configuration and an HTTP client. Building it fresh on every graph run repeats that setup work for no benefit.

### 2.5 Swapping models without changing the node

The node only depends on the invoke method. Any LangChain chat model has that method. So you can replace ChatOpenAI with ChatAnthropic or with init_chat_model("openai:gpt-5-mini") and the node function stays the same.

| Step | What Happens |
|---|---|
| Read state | Pull the question or context needed for the prompt |
| Build the prompt | Turn state fields into a string or a list of messages |
| Call the model | Send the prompt with model.invoke and get an AIMessage back |
| Return update | The reply text becomes the new state field |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow writing an LLM node**
> 
> - Create a LangChain chat model instance once outside any node function.
> - Inside the node function read the relevant fields from state.
> - Build a prompt from those fields and call the model with it.
> - Return the reply text as the changed field in the output dict.

![A LangChain chat model wrapped inside a plain LangGraph node function](../images/llm-node/1786064131441-87271591.png)

---

## 4. Architecture & System Design

### 4.1 The prompt-to-reply flow

Inside the node the flow is linear. It reads the question from state and builds a prompt. It sends the prompt to the model and ends with the reply ready to return. LangGraph itself never sees the model call. It only sees a function that returned a dict.

![Reading the query from state building a prompt sending it to the model to get a reply](../images/llm-node/1786064133107-415588987.png)

---

## 5. Examples

### 5.1 A simple example

This version uses GenericFakeChatModel from langchain_core. It returns a fixed reply so you can run it without an API key and see the node shape clearly.

```python
from typing import TypedDict
from langchain_core.language_models.fake_chat_models import GenericFakeChatModel
from langchain_core.messages import AIMessage
from langgraph.graph import StateGraph, START, END

model = GenericFakeChatModel(messages=iter([
    AIMessage(content="LangGraph lets you build stateful AI workflows as graphs.")
]))

class State(TypedDict):
    question: str
    answer: str

def answer_node(state: State) -> dict:
    response = model.invoke(state["question"])
    return {"answer": response.content}

builder = StateGraph(State)
builder.add_node("answer_node", answer_node)
builder.add_edge(START, "answer_node")
builder.add_edge("answer_node", END)

graph = builder.compile()
result = graph.invoke({"question": "What is LangGraph used for?", "answer": ""})
print(result)
```

```text
{'question': 'What is LangGraph used for?', 'answer': 'LangGraph lets you build stateful AI workflows as graphs.'}
```

### 5.2 A slightly bigger example

Real prompts usually combine more than one state field and need a system instruction. This node builds a list of messages from two fields and drafts a reply to a customer review.

```python
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langchain_core.messages import SystemMessage, HumanMessage
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-5-mini")

class State(TypedDict):
    product: str
    review: str
    reply: str

def draft_reply(state: State) -> dict:
    messages = [
        SystemMessage(content="You write short polite replies to customer reviews for an Indian online store."),
        HumanMessage(content=f"Product: {state['product']}\nReview: {state['review']}\nWrite a two line reply."),
    ]
    response = model.invoke(messages)
    return {"reply": response.text}

builder = StateGraph(State)
builder.add_node("draft_reply", draft_reply)
builder.add_edge(START, "draft_reply")
builder.add_edge("draft_reply", END)

graph = builder.compile()
result = graph.invoke({
    "product": "Steel water bottle",
    "review": "Keeps water cold but the lid leaked on day two.",
    "reply": "",
})
print(result["reply"])
```

The model sees a system message that sets its role and a human message that carries both state fields. The reply is different on each run but always lands in the reply field.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A document summarisation graph had an LLM node that read the extracted document text from state. It sent the text to a chat model with a summarisation instruction and stored the returned summary as a new state field for the next node to use.

---

## 6. Code Implementation

An LLM node calling a real chat model and returning its reply as a state update. Set the OPENAI_API_KEY environment variable before running it. The printed answer will differ from run to run because it is generated by the model.

```python
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-5-mini")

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
result = graph.invoke({"question": "What is LangGraph used for?", "answer": ""})
print(result["answer"])
```

---

## 7. Libraries & Ecosystem

- langchain-openai or another provider package such as langchain-anthropic or langchain-google-genai supplying the chat model class.
- init_chat_model from langchain.chat_models which creates a chat model from a provider and model name. This makes switching providers a one line change.
- LangGraph StateGraph wrapping the model call inside a plain node function.
- langchain_core.prompts and langchain_core.messages for building structured prompts when a plain string is not enough.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Fits the exact same node shape as any other node. No special graph level handling is needed.
- Reuses LangChain's model wrappers directly. No custom API client code is required.
- Easy to swap models later since the model object is created in one place.

### 8.2 Limitations

- A model call takes seconds while a plain computation node takes microseconds. Account for this in overall graph latency.
- The reply is not deterministic. The same state can produce different answers on different runs which makes testing harder.
- Errors from the model provider such as a timeout or a rate limit need explicit handling. The Error Handling Node topic covers this.

### 8.3 Alternatives to consider

When the model should decide to call an external tool or function instead of only generating text the next topic Tool Node covers that pattern.

---

## 9. Best Practices

- Create the chat model instance once at module level and not inside the node function.
- Use ChatPromptTemplate or a list of messages for anything beyond a simple one line question.
- Read the reply with response.text so the node keeps working with models that return content blocks.
- Log or trace model calls during development to see exactly what prompt was sent and what came back.

---

## 10. Real Company Usage

LangChain's own create_agent function in LangChain 1.x builds a LangGraph graph whose central step is exactly this pattern. A node calls the chat model with the current messages and writes the reply back to state.

Teams usually keep model configuration such as the model name and timeout in one place. Every LLM node in the graph then stays consistent and a model upgrade touches one line.

Tracking token cost and latency per LLM node is a common early addition to a production graph. Tools such as LangSmith and Langfuse show each model call with its prompt and reply.

---

## 11. Hands-on Project

Here is a working graph with an LLM node that uses a structured prompt template. Set OPENAI_API_KEY before running it.

```python
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langchain_core.prompts import ChatPromptTemplate
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-5-mini")
prompt = ChatPromptTemplate.from_messages([
    ("system", "You are a concise assistant. Answer in one short sentence."),
    ("human", "{question}"),
])

class State(TypedDict):
    question: str
    answer: str

def answer_node(state: State) -> dict:
    formatted = prompt.invoke({"question": state["question"]})
    response = model.invoke(formatted)
    return {"answer": response.text}

builder = StateGraph(State)
builder.add_node("answer_node", answer_node)
builder.add_edge(START, "answer_node")
builder.add_edge("answer_node", END)

graph = builder.compile()
result = graph.invoke({"question": "Why do teams use LangGraph?", "answer": ""})
print(result["answer"])
```

Run this script and check the printed answer. The system message keeps the reply to one short sentence. The node structure did not change at all. It still reads state and calls the model and returns the reply.

---

## 12. Production Tips & Debugging

- Print or log the exact prompt sent to the model when debugging an unexpected reply.
- Watch for the model instance being recreated inside the node function by mistake. That repeats setup work on every call.
- ChatOpenAI accepts timeout and max_retries settings. Set a timeout so a slow provider cannot hang the graph. The Retry Node topic later in this module covers retries in more depth.
- If a reply prints as a list instead of text you are reading response.content from a model that returns content blocks. Switch to response.text.

> **Common mistake**
> 
> Creating a new chat model instance inside the node function on every invocation instead of once at module level. This adds unnecessary setup overhead to every single graph run.

---

## 13. Summary

An LLM node is a plain node function that calls a LangChain chat model and returns its reply as a state update.

- It fits the same shape as every other node with a model call inside it.
- Instantiate the model once and build prompts clearly. Handle the reply like any other state change.
- The next topic Tool Node covers a node that runs an external tool or function instead of generating plain text.

