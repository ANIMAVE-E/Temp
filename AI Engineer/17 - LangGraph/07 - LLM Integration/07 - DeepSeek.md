# DeepSeek

*AI Engineer › LangGraph › LLM Integration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/deepseek

DeepSeek is a Chinese AI lab whose models became known for strong step-by-step reasoning at a much lower price than many frontier providers. Its DeepSeek-R1 reasoning model drew global attention in early 2025. ChatDeepSeek brings DeepSeek's hosted API into LangGraph through the same interface covered throughout this module.

Two things make DeepSeek different from the earlier providers. Its main models are released as open weights so anyone can also run them on their own servers. And its API offers a thinking mode that shows the model's reasoning separately from the final answer. For maths or logic or detailed multi-step analysis it is worth evaluating on both quality and cost.

![ChatDeepSeek strong reasoning at a lower cost sharing the same standard LangChain interface](../images/deepseek/1786084408472-705269328.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Imagine an edtech startup in Kota building a free JEE maths doubt solver. Students send thousands of questions a day so the per-token price decides whether the free tier survives. The team tested a few providers on 200 real past questions. DeepSeek's thinking mode solved most of them correctly at a fraction of the cost of the frontier models they compared so they routed the maths node to ChatDeepSeek and kept the rest of the graph unchanged.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A reasoning-heavy task needs a model that can think through several steps carefully. The most capable frontier models can be too expensive for a high-volume product that earns little per user.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> ChatDeepSeek offers strong reasoning at a lower price through the standard chat model interface. That makes it easy to test as a drop-in option for a reasoning-heavy node.

---

## 2. Core Concepts

### 2.1 Installing and authenticating

Install the package with pip install -U langchain-deepseek. ChatDeepSeek reads an API key from the DEEPSEEK_API_KEY environment variable. DeepSeek's API follows the OpenAI format at https://api.deepseek.com so the plain OpenAI SDK can call it too.

### 2.2 A genuine reasoning strength

The API exposes two model names. deepseek-chat is the normal mode that answers directly. deepseek-reasoner is the thinking mode: the model first writes out its reasoning and then gives the answer. Both names are served by DeepSeek's current main model and DeepSeek upgrades what sits behind them over time.

With deepseek-reasoner ChatDeepSeek puts the reasoning text in response.additional_kwargs under reasoning_content and the final answer in response.content. Show the reasoning to developers while debugging but usually show only the answer to end users. Thinking mode ignores sampling settings such as temperature.

### 2.3 A notable cost advantage

DeepSeek's prices per token are usually well below those of frontier models from OpenAI or Anthropic. The API also caches repeated prompt prefixes automatically and bills cache hits at a lower rate which helps when every request shares a long system prompt. Prices change so check the official pricing page before you plan a budget.

### 2.4 The same familiar interface

invoke and ainvoke and stream and bind_tools work the same way as with every other provider in this module. Use deepseek-chat for tool-calling nodes. Tool support in thinking mode has changed between DeepSeek versions so check the current docs before relying on it there.

| Consideration | deepseek-chat | deepseek-reasoner |
|---|---|---|
| How it answers | Directly | Writes reasoning first then the answer |
| Best for | General chat and tool calling | Maths and logic and multi-step analysis |
| Speed | Faster | Slower because it thinks first |
| Where the reasoning goes | No separate reasoning | additional_kwargs reasoning_content |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using ChatDeepSeek**
> 
> - Install langchain-deepseek and set the DEEPSEEK_API_KEY environment variable.
> - Pick deepseek-chat for normal nodes or deepseek-reasoner for reasoning-heavy ones.
> - Import ChatDeepSeek and use it inside any node exactly like any other provider.
> - Evaluate answer quality and cost on a sample of your own real inputs.

![DeepSeek's strength strong step-by-step reasoning](../images/deepseek/1786084410355-518829111.png)

---

## 4. Architecture & System Design

### 4.1 Cost positioning

DeepSeek's lower price per token is a real factor for high-volume or cost-sensitive applications. A common design sends only the hard reasoning steps to DeepSeek and keeps other nodes on whichever provider suits them.

Check data residency before you send user data. DeepSeek's hosted API is operated from China and some companies and governments restrict its use. Because the weights are open you can also run DeepSeek models yourself with vLLM or a cloud provider that hosts them which keeps the data inside your chosen region.

![Cost per token often notably lower than frontier providers](../images/deepseek/1786084411976-410926980.png)

---

## 5. Examples

### 5.1 A simple example

A direct call to the thinking mode that prints the reasoning and the answer separately.

```python
from langchain_deepseek import ChatDeepSeek

model = ChatDeepSeek(model="deepseek-reasoner")
reply = model.invoke("A train covers 120 km in 1.5 hours. What is its average speed in km per hour?")

print("Reasoning:", reply.additional_kwargs.get("reasoning_content", "")[:300])
print("Answer:", reply.content)

```

### 5.2 A slightly bigger example

An LLM node that picks the fast mode or the thinking mode from a flag in state. Only the questions that need careful reasoning pay the extra time and tokens.

```python
from typing import TypedDict
from langchain_deepseek import ChatDeepSeek
from langgraph.graph import StateGraph, START, END

fast_model = ChatDeepSeek(model="deepseek-chat", temperature=0)
thinking_model = ChatDeepSeek(model="deepseek-reasoner")

class State(TypedDict):
    question: str
    needs_reasoning: bool
    answer: str

def answer_node(state: State) -> dict:
    model = thinking_model if state["needs_reasoning"] else fast_model
    response = model.invoke(state["question"])
    return {"answer": response.content}

builder = StateGraph(State)
builder.add_node("answer_node", answer_node)
builder.add_edge(START, "answer_node")
builder.add_edge("answer_node", END)

graph = builder.compile()
question = "If 3 pens cost 45 rupees how much do 7 pens cost?"
result = graph.invoke({"question": question, "needs_reasoning": True, "answer": ""})
print(result["answer"])

```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An education platform serving many free-tier students can use ChatDeepSeek for its step-by-step maths tutoring feature. It balances strong reasoning against the cost of serving many users for free and keeps a more expensive model only for the paid tier.

---

## 6. Code Implementation

A LangGraph node using ChatDeepSeek structurally identical to the earlier provider examples.

```python
from typing import TypedDict
from langchain_deepseek import ChatDeepSeek
from langgraph.graph import StateGraph, START, END

model = ChatDeepSeek(model="deepseek-chat", temperature=0.3)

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
result = graph.invoke({"question": "What is LangGraph in one sentence?", "answer": ""})
print(result["answer"])
```

---

## 7. Libraries & Ecosystem

- langchain-deepseek: the package providing the ChatDeepSeek class.
- The DEEPSEEK_API_KEY environment variable for authentication.
- DeepSeek's open weights on Hugging Face: for self-hosting with vLLM when data must stay in your region.
- LangGraph StateGraph: treats ChatDeepSeek like any other LangChain chat model.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Strong step-by-step reasoning that suits maths and logic and multi-step analysis.
- Low price per token plus cheaper cached prompt prefixes for high-volume use.
- Open weights so the same model can later be self-hosted.
- The same LangChain interface so it is easy to evaluate next to other providers.

### 8.2 Limitations

- Data residency and compliance concerns for the hosted API since it is operated from China.
- Thinking mode is slower and uses more tokens for its reasoning. Use it only where it helps.
- Tool calling and structured output are best tested with deepseek-chat. Check support in thinking mode for your version.
- The hosted API has had capacity slowdowns during demand spikes so plan retries and a fallback provider.

### 8.3 Alternatives to consider

To run a model on your own hardware with no external API look back at Ollama earlier in this module or ahead to Local Models which is the final topic of this module. Both can run DeepSeek's open-weight models too.

---

## 9. Best Practices

- Evaluate DeepSeek for reasoning-heavy and cost-sensitive use cases where its strengths line up with your needs.
- Route only the hard questions to deepseek-reasoner and keep simple ones on deepseek-chat.
- Test tool-calling behaviour directly if your graph depends on it.
- Get sign-off on data residency before sending customer data to the hosted API.

---

## 10. Real Company Usage

Cost-sensitive products with reasoning-heavy work such as tutoring and analysis tools often evaluate DeepSeek because of its mix of reasoning quality and low price.

Teams running high-volume workloads sometimes route only their reasoning-heavy nodes to DeepSeek and keep other nodes on a different provider. LangGraph makes this simple because each node holds its own model.

Because the weights are open some companies that cannot use the hosted API run DeepSeek models on their own GPUs or through cloud platforms that host open models. That gives them the same model without sending data abroad.

---

## 11. Hands-on Project

Here is a working tool-calling agent using ChatDeepSeek. It uses deepseek-chat for reliable tool calling and the add_messages reducer from Module 6.

```python
from typing import TypedDict, Annotated
from langchain_core.tools import tool
from langchain_deepseek import ChatDeepSeek
from langgraph.graph.message import add_messages
from langgraph.prebuilt import ToolNode, tools_condition
from langgraph.graph import StateGraph, START

@tool
def convert_to_celsius(fahrenheit: float) -> str:
    """Convert a Fahrenheit temperature to Celsius."""
    celsius = (fahrenheit - 32) * 5 / 9
    return f"{fahrenheit}F is {round(celsius, 1)}C"

tools = [convert_to_celsius]
model = ChatDeepSeek(model="deepseek-chat", temperature=0).bind_tools(tools)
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
print(result["messages"][-1].content)

```

Run this script and compare it with every other provider example in this module. The model should call the tool and answer that 98.6F is 37.0C. Once again only the import and the model construction line changed.

---

## 12. Production Tips & Debugging

- Test reasoning quality on your own task type since general benchmarks do not always predict task-specific results.
- Log the reasoning_content from thinking mode while debugging wrong answers. It shows where the model went off track.
- Track cost per request with response.usage_metadata and confirm the savings are real at your volume.
- Set timeout and max_retries on ChatDeepSeek and keep a fallback provider for busy periods.

> **Common mistake**
> 
> Assuming a lower-priced provider must be worse on every task without testing it on your own use case. The opposite mistake is just as common: sending sensitive customer data to any hosted API without first checking where it is processed.

---

## 13. Summary

ChatDeepSeek offers strong step-by-step reasoning at a lower price and shares the same standard LangChain interface as every other provider in this module.

- Use deepseek-chat for general and tool-calling nodes and deepseek-reasoner for hard reasoning.
- Its price advantage matters most for high-volume or cost-sensitive applications. Check data residency first.
- The final topic in this module Local Models covers running models on your own infrastructure more broadly beyond Ollama.

