# Tool Execution

*AI Engineer › LangGraph › Tool Calling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/tool-execution-2

ToolNode covered the mechanism that runs a requested tool. Tool execution is about what happens the moment that call fires. Real code runs and it can have real and sometimes irreversible effects. That is very different from the text generation every other node in this course has done.

An LLM node only produces text. A tool can write to a database or charge a payment or send an email. Treating execution as a real event and not just another model step changes how you design and test tools. This topic covers sync and async tools and what a tool returns and how to make a side-effecting tool safe to retry.

![A model deciding real code actually running a genuine side effect happening](../images/tool-execution-2/1786085134093-354531873.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building an early prototype tested a send_email tool the same way they tested text prompts. They used real customer addresses. Every test run sent a real email because tool execution is real code and not simulated text like an LLM node reply.

### 1.2 The business problem

> 💡 **The business problem**
> 
> If tool execution is treated like text generation a bad model decision or a careless test can cause real harm such as a duplicate charge or an email sent to the wrong person.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Seeing tool execution as a real event shapes how carefully a tool is tested and sandboxed and reviewed before it reaches production.

---

## 2. Core Concepts

### 2.1 Execution is real code real consequences

An LLM node only produces text. A tool execution runs actual Python code with whatever side effect that code has. That can be a database write or an API call or a file change.

### 2.2 Synchronous versus asynchronous execution

A tool defined with plain def runs synchronously. A tool defined with async def can only run on the async path. In a graph that means calling graph.ainvoke or graph.astream and not graph.invoke. Calling an async-only tool through the sync path raises NotImplementedError. This is the same rule as the Async Node topic from Module 3.

### 2.3 Execution timing within the graph

Tool execution happens only when ToolNode runs in the graph's flow. The model's tool_calls are just a request. Nothing happens in the outside world until ToolNode calls the function. That gap is exactly where a human approval step can sit for risky tools.

### 2.4 Idempotency matters for real actions

A tool with a real side effect such as charging a payment should be idempotent. Calling it twice with the same input must not cause the effect twice. Retries happen for many reasons such as a network timeout or the model repeating a call or a graph run being resumed. The common fix is an idempotency key that the caller sends with each attempt.

### 2.5 What a tool returns

Whatever the tool returns becomes the content of a ToolMessage that the model reads on its next turn. A string is passed as it is. A dict or list is turned into JSON text so {"base": 600, "gst": 30} reaches the model as that JSON string. Keep return values short and clear because every word is added to the model's context.

| Node Type | What Actually Happens |
|---|---|
| LLM node | Text is generated no external side effect |
| Tool execution | Real code runs potentially with a real side effect |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow thinking through tool execution safety**
> 
> - Identify whether a tool has a genuine real-world side effect.
> - For a side-effecting tool design it to be idempotent where possible.
> - Test side-effecting tools against a sandboxed or mocked environment never real production systems during development.
> - Consider a human review step from Module 3's Human Input Node for genuinely high-stakes tool calls.

![A tool function plain def running synchronously async def running via ainvoke](../images/tool-execution-2/1786085136005-949891265.png)

---

## 4. Architecture & System Design

### 4.1 What execution can trigger

Tool execution can trigger a genuine database write a real external API call or any other real side effect the underlying function performs.

![Execution triggering a database write or a real API call](../images/tool-execution-2/1786085137606-894379532.png)

---

## 5. Examples

### 5.1 A simple example

Two read-only tools. One is async and one is sync and returns a dict. Read-only tools are safe to call again and again. The output also shows what happens when an async tool is called through the sync path.

```python
import asyncio
from langchain_core.tools import tool

@tool
async def fetch_pnr_status(pnr: str) -> str:
    """Fetch the booking status for a 10 digit Indian Railways PNR."""
    await asyncio.sleep(0.1)
    return f"PNR {pnr}: confirmed, coach B2 seat 34"

@tool
def get_fare(distance_km: int) -> dict:
    """Return a sample fare breakdown for a journey distance in km."""
    return {"base": distance_km * 2, "gst": round(distance_km * 2 * 0.05)}

print(asyncio.run(fetch_pnr_status.ainvoke({"pnr": "4521367890"})))
try:
    fetch_pnr_status.invoke({"pnr": "4521367890"})
except NotImplementedError as e:
    print("sync call failed:", e)
print(get_fare.invoke({"distance_km": 300}))

```

```text
PNR 4521367890: confirmed, coach B2 seat 34
sync call failed: StructuredTool does not support sync invocation.
{'base': 600, 'gst': 30}
```

### 5.2 A slightly bigger example

Section 6 shows a payment tool made idempotent with a key. The same key with the same amount returns the earlier result. The same key with a different amount is rejected because it signals a bug in the caller.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A booking agent's reserve_seat tool took an idempotency key along with the booking details. If a network retry fired the same tool call twice the second call found the key and returned the first reservation. No duplicate seat was held.

---

## 6. Code Implementation

A side-effecting payment tool with an idempotency key so a retry never charges twice. The amount is an integer in paise because floating point numbers cannot store money exactly.

```python
from langchain_core.tools import tool

processed = {}

@tool
def charge_payment(amount_paise: int, idempotency_key: str) -> str:
    """Charge a customer in paise (100 paise = 1 rupee).
    idempotency_key must be unique for this payment attempt and is reused
    on any retry of the same attempt so the customer is never charged twice."""
    if idempotency_key in processed:
        if processed[idempotency_key] != amount_paise:
            return f"Rejected: key {idempotency_key} was already used with a different amount"
        return f"Already charged for {idempotency_key}, returning the earlier result"
    processed[idempotency_key] = amount_paise
    return f"Charged Rs {amount_paise / 100:.2f} for {idempotency_key}"

print(charge_payment.invoke({"amount_paise": 49900, "idempotency_key": "order-7731-pay-1"}))
print(charge_payment.invoke({"amount_paise": 49900, "idempotency_key": "order-7731-pay-1"}))
print(charge_payment.invoke({"amount_paise": 99900, "idempotency_key": "order-7731-pay-1"}))

```

```text
Charged Rs 499.00 for order-7731-pay-1
Already charged for order-7731-pay-1, returning the earlier result
Rejected: key order-7731-pay-1 was already used with a different amount
```

---

## 7. Libraries & Ecosystem

- The tool decorator from langchain_core.tools which turns a sync or async function into an executable tool.
- The idempotency key pattern. Payment APIs such as Stripe accept an Idempotency-Key header for exactly this reason.
- ToolNode from langgraph.prebuilt which runs tools and converts each return value into a ToolMessage.
- Module 3's Human Input Node and Module 12 Human in the Loop for high-stakes calls that need a review step first.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Lets an agent take real meaningful action in the world not just generate text.
- Idempotent design protects against accidental duplicate side effects from a retry.
- A clear mental model execution equals real consequences guides safer tool design decisions.

### 8.2 Limitations

- A genuinely irreversible action executed incorrectly cannot simply be undone afterward.
- Testing side-effecting tools safely requires real discipline sandboxing or mocking not casual production testing.

### 8.3 Alternatives to consider

For a genuinely high-stakes tool that should never execute without explicit human approval first combining tool execution with Module 3's Human Input Node pattern adds a necessary safety checkpoint.

---

## 9. Best Practices

- Design any side-effecting tool to be idempotent wherever the underlying action allows it.
- Test tools with real side effects against a sandbox or mock never directly against production systems during development.
- Add a human review checkpoint before executing any genuinely high-stakes hard-to-reverse tool call.

---

## 10. Real Company Usage

Stripe's API documentation describes idempotent requests with an Idempotency-Key header so that a retried request does not create a second charge. Agent tools that call payment APIs should pass such a key through.

The AWS Builders' Library article Making retries safe with idempotent APIs explains the same idea for any service that may be called again after a timeout. Agent tools face the same retries.

Sandboxed test environments that copy real APIs without real effects are standard practice for side-effecting tools. Payment gateways such as Razorpay and Stripe provide test mode keys for this purpose.

---

## 11. Hands-on Project

Here is a working graph with an idempotent side-effecting tool tested through a full model-driven flow.

```python
from langchain_core.tools import tool
from langchain_openai import ChatOpenAI
from langgraph.prebuilt import ToolNode, tools_condition
from langgraph.graph import StateGraph, MessagesState, START

booked_seats = {}

@tool
def book_seat(seat_number: str, booking_id: str) -> str:
    """Book a specific seat number. booking_id uniquely identifies this
    booking attempt, preventing a duplicate booking on retry."""
    if booking_id in booked_seats:
        return f"Booking {booking_id} already completed for seat {booked_seats[booking_id]}"
    booked_seats[booking_id] = seat_number
    return f"Seat {seat_number} booked successfully under booking {booking_id}"

tools = [book_seat]
model = ChatOpenAI(model="gpt-4o-mini").bind_tools(tools)
tool_node = ToolNode(tools)

def call_model(state: MessagesState) -> dict:
    response = model.invoke(state["messages"])
    return {"messages": [response]}

builder = StateGraph(MessagesState)
builder.add_node("call_model", call_model)
builder.add_node("tools", tool_node)
builder.add_edge(START, "call_model")
builder.add_conditional_edges("call_model", tools_condition)
builder.add_edge("tools", "call_model")

graph = builder.compile()
request = {"messages": [("human", "Book seat 14A using booking id res-882")]}
for attempt in (1, 2):
    result = graph.invoke(request)
    tool_results = [m.content for m in result["messages"] if m.type == "tool"]
    print(f"Attempt {attempt} tool result:", tool_results)
    print(f"Attempt {attempt} final answer:", result["messages"][-1].content)
print("Seats booked:", booked_seats)
```

Run this script and check the printed lines. The graph runs the same request twice. The first attempt books seat 14A. The second attempt sends the same booking_id so the tool recognises it and does not book again. Seats booked still has only one entry.

---

## 12. Production Tips & Debugging

- Before deploying any side-effecting tool ask explicitly what happens if it executes twice with the same input.
- Test genuinely dangerous or irreversible tools exclusively against a sandbox or mock during development.
- Log every tool execution with its full arguments creating an audit trail for reviewing what actually happened in production.

> **Common mistake**
> 
> Testing a side-effecting tool like one sending emails or charging payments directly against real live systems during development causing genuine unintended consequences that a sandboxed or mocked test environment would have safely avoided.

---

## 13. Summary

Tool execution is real code running with real consequences genuinely different from the text-only generation every other node type performs.

- Design side-effecting tools to be idempotent protecting against accidental duplicate actions on retry.
- Test dangerous tools against a sandbox never live production systems during development.
- The next topic Tool Selection looks closer at how a model actually decides which tool to call among several options.

