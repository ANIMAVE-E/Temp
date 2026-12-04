# Parallel Tool Calling

*AI Engineer › LangGraph › Tool Calling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/parallel-tool-calling

Every tool-calling example so far in this module had one tool request at a time. A model can also ask for several tools in a single response. All of them sit in the tool_calls list of one AIMessage and ToolNode runs every one of them before control goes back to the model.

This saves real time. The model gathers several independent facts in one round trip instead of several back-and-forth exchanges. ToolNode also runs those calls concurrently so three slow lookups cost roughly the time of the slowest one. The tool_call_id on each ToolMessage from Module 6 keeps every result matched to its request.

![One AIMessage with multiple tool_calls at once ToolNode running each returning all results](../images/parallel-tool-calling/1786085310968-874306330.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A travel assistant was asked for the cheapest Delhi to Mumbai flight and a hotel price in Mumbai. With one tool per turn it needed two model round trips. With parallel tool calling the model asked for both tools in one response and ToolNode ran them side by side. The user got one answer after one tool step instead of two.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Every model call adds latency and token cost. When an answer needs several unrelated facts a one-tool-per-turn loop pays that cost again and again. It also waits for each slow API one after another.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Parallel tool calling cuts both problems. The model asks for everything it needs at once and the tools run concurrently. Fewer model calls means lower cost and the tool step takes about as long as its slowest tool.

---

## 2. Core Concepts

### 2.1 One AIMessage several tool_calls

A model response can hold more than one entry in its tool_calls list. Each entry is a separate request with its own name and args and its own unique id. The model decides how many to send based on the question and the tool descriptions.

### 2.2 ToolNode runs every requested call

ToolNode from earlier in this module handles this case with no extra setup. It runs the calls concurrently. With invoke it uses a thread pool and with ainvoke it uses asyncio. It returns one ToolMessage per call in the same order as the tool_calls list.

### 2.3 Only independent tools should run in parallel

Parallel calls are safe only when the tools are independent. If one tool needs the output of another the model must wait for the first result and ask in a later turn. This is the same rule as the Parallel Edge topic in Module 4 where only independent nodes should run side by side.

### 2.4 Correct result matching via tool_call_id

Each ToolMessage carries the tool_call_id of the request it answers. Even when several results arrive together the model can match each result to the request that produced it.

### 2.5 Turning parallel calls off

Parallel tool calling is on by default for providers that support it. OpenAI and Anthropic models in LangChain accept parallel_tool_calls=False in bind_tools which asks the model for at most one tool call per response. Use it when your tools must run in a strict order or when a tool has side effects that should never overlap. The setting is stored on the bound model so you can check it without any API call.

```python
from langchain_core.tools import tool
from langchain_openai import ChatOpenAI

@tool
def get_stock_price(ticker: str) -> str:
    """Get the current stock price for a ticker symbol."""
    return f"{ticker} is trading at 150.25"

llm = ChatOpenAI(model="gpt-4o-mini", api_key="not-used-offline")
one_at_a_time = llm.bind_tools([get_stock_price], parallel_tool_calls=False)
print(one_at_a_time.kwargs["parallel_tool_calls"])

```

```text
False
```

| Scenario | Parallel Tool Calling Fit |
|---|---|
| Fetching flight and hotel prices together | Safe because the two lookups are independent |
| Weather in three different cities | Safe because each call stands alone |
| A tool whose input depends on another tool's output | Not safe so the model must call them in sequence |
| Two tools that write to the same record | Risky so turn parallel calls off or merge them into one tool |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow parallel tool calling in practice**
> 
> - The model reads the question and sees that it needs more than one independent piece of information.
> - It returns one AIMessage with several entries in tool_calls.
> - ToolNode runs the calls concurrently and produces one ToolMessage per call in the original order.
> - The model reads all results together on its next call and writes one final answer.

![Requested tools being genuinely independent and safe together or one depending on another and risky together](../images/parallel-tool-calling/1786085312972-425718833.png)

---

## 4. Architecture & System Design

### 4.1 Correctly matching multiple results

When several ToolMessages come back together each one is linked to its request by its own tool_call_id. Providers such as OpenAI expect a ToolMessage for every tool_call_id in the previous AIMessage. If one is missing the next model call fails with an error so ToolNode always returns a message for every call even when a tool fails.

![Multiple ToolMessages each linked by its own tool_call_id](../images/parallel-tool-calling/1786085314714-527949477.png)

---

## 5. Examples

### 5.1 A simple example

Two slow tools each sleep for one second. A hand-made AIMessage asks for both at once and a one-node graph runs them through ToolNode. The timing shows they ran side by side and the output keeps the request order.

```python
import time
from langchain_core.tools import tool
from langchain_core.messages import AIMessage
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.prebuilt import ToolNode

@tool
def get_flight_price(route: str) -> str:
    """Get the cheapest flight price for a route such as DEL-BOM."""
    time.sleep(1)
    return f"{route} flight: Rs 4,850"

@tool
def get_hotel_price(city: str) -> str:
    """Get the average hotel price per night in a city."""
    time.sleep(1)
    return f"{city} hotel: Rs 3,200 per night"

builder = StateGraph(MessagesState)
builder.add_node("tools", ToolNode([get_flight_price, get_hotel_price]))
builder.add_edge(START, "tools")
builder.add_edge("tools", END)
graph = builder.compile()

request = AIMessage(content="", tool_calls=[
    {"name": "get_flight_price", "args": {"route": "DEL-BOM"}, "id": "call-flight"},
    {"name": "get_hotel_price", "args": {"city": "Mumbai"}, "id": "call-hotel"},
])

start = time.perf_counter()
result = graph.invoke({"messages": [request]})
elapsed = time.perf_counter() - start

for msg in result["messages"][1:]:
    print(msg.tool_call_id, "->", msg.content)
print(f"Two 1 second tools took about {round(elapsed)} second")

```

```text
call-flight -> DEL-BOM flight: Rs 4,850
call-hotel -> Mumbai hotel: Rs 3,200 per night
Two 1 second tools took about 1 second
```

### 5.2 A slightly bigger example

The same idea with async tools. Three dashboard lookups are written with async def and the graph is called with ainvoke so ToolNode runs them with asyncio. Async tools are the better choice when the tools wait on network calls.

```python
import asyncio
import time
from langchain_core.tools import tool
from langchain_core.messages import AIMessage
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.prebuilt import ToolNode

@tool
async def get_sales(week: str) -> str:
    """Get total sales for a week such as 2026-W48."""
    await asyncio.sleep(1)
    return f"Sales {week}: Rs 12.4 lakh"

@tool
async def get_open_tickets(week: str) -> str:
    """Get the number of open support tickets for a week."""
    await asyncio.sleep(1)
    return f"Open tickets {week}: 37"

@tool
async def get_refunds(week: str) -> str:
    """Get the number of refunds issued in a week."""
    await asyncio.sleep(1)
    return f"Refunds {week}: 5"

builder = StateGraph(MessagesState)
builder.add_node("tools", ToolNode([get_sales, get_open_tickets, get_refunds]))
builder.add_edge(START, "tools")
builder.add_edge("tools", END)
graph = builder.compile()

request = AIMessage(content="", tool_calls=[
    {"name": "get_sales", "args": {"week": "2026-W48"}, "id": "c1"},
    {"name": "get_open_tickets", "args": {"week": "2026-W48"}, "id": "c2"},
    {"name": "get_refunds", "args": {"week": "2026-W48"}, "id": "c3"},
])

async def main():
    start = time.perf_counter()
    result = await graph.ainvoke({"messages": [request]})
    elapsed = time.perf_counter() - start
    for msg in result["messages"][1:]:
        print(msg.tool_call_id, "->", msg.content)
    print(f"Three 1 second tools took about {round(elapsed)} second")

asyncio.run(main())

```

```text
c1 -> Sales 2026-W48: Rs 12.4 lakh
c2 -> Open tickets 2026-W48: 37
c3 -> Refunds 2026-W48: 5
Three 1 second tools took about 1 second
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A sales dashboard assistant is asked how sales and support tickets are trending this week. The model asks for the sales tool and the ticket tool in one response. ToolNode runs both and the model writes a single summary in one round trip instead of two.

---

## 6. Code Implementation

With a real model you only bind the tools and ask a question that needs both. This code needs an OPENAI_API_KEY. The model decides on its own whether to send one call or two so print the tool_calls list to see what it chose.

```python
from langchain_core.tools import tool
from langchain_openai import ChatOpenAI

@tool
def get_stock_price(ticker: str) -> str:
    """Get the current stock price for a ticker symbol."""
    return f"{ticker} is trading at 150.25"

@tool
def get_exchange_rate(currency_pair: str) -> str:
    """Get the current exchange rate for a currency pair like USD-INR."""
    return f"{currency_pair} rate: 83.12"

tools = [get_stock_price, get_exchange_rate]
model = ChatOpenAI(model="gpt-4o-mini").bind_tools(tools)

response = model.invoke("What is the price of AAPL stock and the USD-INR exchange rate?")
for call in response.tool_calls:
    print(call["name"], call["args"])
```

```text
get_stock_price {'ticker': 'AAPL'}
get_exchange_rate {'currency_pair': 'USD-INR'}
```

The output above is a typical result. The exact args depend on the model and a model may still choose one call per turn for some questions.

---

## 7. Libraries & Ecosystem

- ToolNode from langgraph.prebuilt which runs every call in one AIMessage concurrently with no extra configuration.
- ToolMessage from langchain_core.messages which links each parallel result to its request through tool_call_id.
- bind_tools on chat models such as ChatOpenAI which accepts parallel_tool_calls=False when you need one call at a time.
- Async tools written with async def which ToolNode runs with asyncio when the graph is called with ainvoke.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Cuts latency because the tool step takes about as long as the slowest tool rather than the sum of all tools.
- Needs fewer model calls which also lowers token cost.
- ToolNode handles it out of the box with no custom code.

### 8.2 Limitations

- Unsafe for tools where one needs the other's output first.
- The model does not always choose to parallelize even when it could. Behaviour varies by provider and prompt.
- Concurrent calls can hit the same external API at once so rate limits are reached sooner.
- Tools that are not thread safe can break when run in the thread pool used by invoke.

### 8.3 Alternatives to consider

If the tools must run in a fixed order set parallel_tool_calls=False or combine them into one tool. For parallel work that you control in the graph itself rather than leaving to the model see Module 14 Parallel Execution which covers parallel nodes and fan-out. For a call that fails whether alone or inside a parallel batch see Tool Errors the next topic in this module.

---

## 9. Best Practices

- Design tools that may be called together to be fully independent with no hidden shared state.
- Use async tools for network-bound work and call the graph with ainvoke.
- Write tool descriptions that make it clear which lookups can happen together.
- Test with questions that should trigger several calls and check the tool_calls list.

---

## 10. Real Company Usage

OpenAI documents parallel function calling in its function calling guide and exposes a parallel_tool_calls parameter to turn it off. Anthropic documents that Claude can call several tools in one response and offers disable_parallel_tool_use in the tool_choice setting.

LangGraph's ToolNode is built for this pattern. Its docs show one AIMessage with several tool calls being executed in a single step.

Teams that tune agent latency look for answers that need several independent lookups and make sure those tools have no hidden dependency so the model can request them together.

---

## 11. Hands-on Project

Here is a full graph where one question needs two independent tools. It uses MessagesState so the human input and every reply are proper message objects. This code needs an OPENAI_API_KEY.

```python
from langchain_core.tools import tool
from langchain_openai import ChatOpenAI
from langgraph.prebuilt import ToolNode, tools_condition
from langgraph.graph import StateGraph, MessagesState, START

@tool
def get_stock_price(ticker: str) -> str:
    """Get the current stock price in US dollars for a ticker symbol such as AAPL."""
    return f"{ticker} is trading at 150.25 USD"

@tool
def get_exchange_rate(currency_pair: str) -> str:
    """Get the current exchange rate for a currency pair such as USD-INR."""
    return f"{currency_pair} rate: 83.12"

tools = [get_stock_price, get_exchange_rate]
model = ChatOpenAI(model="gpt-4o-mini").bind_tools(tools)

def call_model(state: MessagesState) -> dict:
    response = model.invoke(state["messages"])
    return {"messages": [response]}

builder = StateGraph(MessagesState)
builder.add_node("call_model", call_model)
builder.add_node("tools", ToolNode(tools))
builder.add_edge(START, "call_model")
builder.add_conditional_edges("call_model", tools_condition)
builder.add_edge("tools", "call_model")
graph = builder.compile()

result = graph.invoke({"messages": [("human", "What is the AAPL stock price in rupees?")]})

for msg in result["messages"]:
    if msg.type == "ai" and msg.tool_calls:
        print("AIMessage asked for", [c["name"] for c in msg.tool_calls])
    elif msg.type == "tool":
        print("ToolMessage", msg.tool_call_id, "->", msg.content)
    else:
        print(type(msg).__name__, "->", msg.content[:80])

```

```text
HumanMessage -> What is the AAPL stock price in rupees?
AIMessage asked for ['get_stock_price', 'get_exchange_rate']
ToolMessage call_a -> AAPL is trading at 150.25 USD
ToolMessage call_b -> USD-INR rate: 83.12
AIMessage -> AAPL is 150.25 USD which is about Rs 12,489 at 83.12 rupees per dollar.
```

The output above is what a typical run prints. Real tool_call_id values look like call_ followed by random letters and the final wording comes from the model. Both tool calls appear in the same AIMessage and both ToolMessages come back in one tool step. The model then converts the price itself.

---

## 12. Production Tips & Debugging

- If parallel results look wrong check for a hidden dependency that should run in sequence.
- Log tool_call_id with each result while debugging to confirm the matching.
- Measure the real latency gain. Some models rarely send parallel calls unless the prompt makes the independence clear.
- Add a concurrency limit or rate limiter around tools that call the same external API.

> **Common mistake**
> 
> Allowing two tools with a hidden dependency to be called in one response. For example a create_order tool and a send_invoice tool that needs the new order ID. If the model calls both together send_invoice runs without the ID it needed. Merge such steps or turn parallel calls off.

---

## 13. Summary

Parallel tool calling lets a model request several independent tools in one response. ToolNode runs them concurrently and returns one ToolMessage per call.

- tool_call_id keeps every result matched to its request even when several come back together.
- Only independent tools should be called together. Use parallel_tool_calls=False when order matters.
- The next topic Tool Errors covers handling a tool call that fails whether alone or as part of a parallel batch.

