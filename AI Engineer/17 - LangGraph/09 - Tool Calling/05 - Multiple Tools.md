# Multiple Tools

*AI Engineer › LangGraph › Tool Calling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/multiple-tools

Tool Selection covered choosing correctly between a handful of tools. Multiple Tools is about the practical side of managing a larger set of five or ten or twenty tools. The set must stay organised so that both the model and the development team can work with it.

There is no new mechanism here because bind_tools already accepts a list of any size. What changes is the discipline. Tools are grouped by domain and named consistently and kept in one place. Each node gets only the subset it needs.

![A growing tool library organized into logical groups bound together to one model](../images/multiple-tools/1786085252207-688249288.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team's tool file grew to fifteen loosely organised functions in one large module. Finding or reviewing any one tool was slow. They split them into order tools and payment tools and shipping tools with one file each. The codebase became far easier to navigate and each agent could import just its group.

### 1.2 The business problem

> 💡 **The business problem**
> 
> An unorganised and growing tool collection is hard for developers to maintain. It also hurts the model because every tool bound to a call is one more option to confuse and one more schema adding tokens to the request.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Organising tools into clear groups keeps the library maintainable. It also makes it easy to bind small focused subsets which is what keeps tool selection reliable as the library grows.

---

## 2. Core Concepts

### 2.1 bind_tools accepts any list

Mechanically bind_tools works the same with two tools or twenty. Every tool schema is sent with every request though. So twenty tools cost more tokens per call and give the model more chances to pick wrongly. The challenge at scale is mostly about organisation and choosing subsets.

### 2.2 Grouping tools by domain

Organizing tools into logical groups like all order-related tools together all payment-related tools together makes a growing library far easier to navigate and review.

### 2.3 Consistent naming conventions

A consistent naming pattern such as a shared domain prefix like order_ and payment_ helps developers find related tools. It also helps the model tell apart tools that do similar things in different domains. Tool names must also be unique within one bound list. Most providers reject duplicate function names and ToolNode looks tools up by name.

### 2.4 A shared centralized tools module

Define tools once in a dedicated module or package and import them wherever a graph needs them. A simple registry dict that maps a domain to its list of tools makes it easy to pick subsets and to check for problems such as duplicate names in one place.

### 2.5 One ToolNode with many models

A graph can have several model nodes that each bind a different subset and still share one ToolNode that holds every tool. The model can only request tools it was given so the subset limits what it can choose. The shared ToolNode simply runs whatever valid call arrives. This keeps execution code in one place while keeping each model call small.

| Organization Practice | Benefit |
|---|---|
| Grouping by domain | Easier navigation and review |
| Consistent naming | Clearer distinction between related tools |
| Centralized module | No duplicated or drifting definitions |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow organizing a growing tool library**
> 
> - Group related tools by domain or responsibility.
> - Adopt a consistent naming convention across each group.
> - Centralize tool definitions in a dedicated module or set of modules.
> - Import and bind only the relevant subset of tools for each specific graph or node.

![Grouping strategy organizing tools by domain orders payments shipping](../images/multiple-tools/1786085254178-387465597.png)

---

## 4. Architecture & System Design

### 4.1 A shared tools module

Defining tools in a shared well-organized module imported wherever needed keeps definitions consistent and avoids duplication across a growing codebase.

![A shared tools module imported wherever needed](../images/multiple-tools/1786085255822-710442949.png)

---

## 5. Examples

### 5.1 A simple example

A small tool registry. Tools are grouped by domain in a dict and a helper builds the list for any mix of domains. The helper also refuses duplicate names before they ever reach the model.

```python
from collections import Counter
from langchain_core.tools import tool

@tool
def order_lookup_status(order_id: str) -> str:
    """Look up the delivery status of one order by its order ID such as ORD-991."""
    return f"Order {order_id} status: shipped"

@tool
def order_cancel(order_id: str) -> str:
    """Cancel one order by its order ID. Only works if the order has not shipped yet."""
    return f"Order {order_id} has been cancelled"

@tool
def payment_check_status(payment_id: str) -> str:
    """Check whether one payment succeeded or failed using its payment ID such as PAY-120."""
    return f"Payment {payment_id} status: succeeded"

@tool
def payment_start_refund(payment_id: str) -> str:
    """Start a refund for one successful payment using its payment ID."""
    return f"Refund started for payment {payment_id}"

TOOLSETS = {
    "orders": [order_lookup_status, order_cancel],
    "payments": [payment_check_status, payment_start_refund],
}

def tools_for(*domains: str) -> list:
    selected = [t for d in domains for t in TOOLSETS[d]]
    names = Counter(t.name for t in selected)
    duplicates = [n for n, c in names.items() if c > 1]
    if duplicates:
        raise ValueError(f"Duplicate tool names: {duplicates}")
    return selected

for domain, tools in TOOLSETS.items():
    print(domain, "->", [t.name for t in tools])
print("orders + payments ->", len(tools_for("orders", "payments")), "tools")

```

```text
orders -> ['order_lookup_status', 'order_cancel']
payments -> ['payment_check_status', 'payment_start_refund']
orders + payments -> 4 tools
```

### 5.2 A slightly bigger example

Section 11 builds a graph with two specialist nodes. The order agent binds only order tools and the payment agent binds only payment tools. A plain Python router sends each question to the right specialist and one shared ToolNode runs whichever tool was requested.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An e-commerce support agent kept its tools in three modules named order_tools.py and payment_tools.py and shipping_tools.py. Each used a matching name prefix. Specialist nodes imported only their own module so no single model call ever saw more than five or six tools.

---

## 6. Code Implementation

A small organized tool library grouped by domain with a consistent naming prefix.

```python
from langchain_core.tools import tool

@tool
def order_lookup_status(order_id: str) -> str:
    """Look up the current status of a specific order."""
    return f"Order {order_id} status: shipped"

@tool
def order_cancel(order_id: str) -> str:
    """Cancel a specific order that has not yet shipped."""
    return f"Order {order_id} has been cancelled"

@tool
def payment_check_status(payment_id: str) -> str:
    """Check whether a specific payment succeeded or failed."""
    return f"Payment {payment_id} status: succeeded"

order_tools = [order_lookup_status, order_cancel]
payment_tools = [payment_check_status]

print("Order tools:", [t.name for t in order_tools])
print("Payment tools:", [t.name for t in payment_tools])
```

```text
Order tools: ['order_lookup_status', 'order_cancel']
Payment tools: ['payment_check_status']
```

---

## 7. Libraries & Ecosystem

- The tool decorator from langchain_core.tools which is used the same way for every tool however many you have.
- Ordinary Python modules and packages which are the real mechanism for grouping tools.
- bind_tools on a chat model which accepts any subset of tools for a specific node.
- ToolNode from langgraph.prebuilt which can hold the full set while each model binds only a subset.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Keeps a growing tool library navigable and maintainable for the development team.
- Binding only a relevant subset per node reduces the selection burden covered in the previous topic.
- Consistent naming and grouping make code review and onboarding new team members far easier.

### 8.2 Limitations

- Organizational discipline takes real ongoing effort as a tool library keeps growing.
- Deciding the right grouping boundaries is a genuine design judgment call not a mechanical process.

### 8.3 Alternatives to consider

For tools that genuinely need to run simultaneously rather than one at a time Parallel Tool Calling the next topic in this module covers that specific execution pattern.

---

## 9. Best Practices

- Group tools by domain or responsibility mirroring how a team would naturally divide the underlying business logic.
- Adopt a consistent naming prefix per group making related tools easy to spot at a glance.
- Bind only the relevant subset of tools to each specific node rather than every tool in the entire library everywhere.

---

## 10. Real Company Usage

OpenAI's function calling guide suggests keeping the number of functions small for higher accuracy and gives a soft target of fewer than twenty at a time. Anthropic's guidance on writing tools for agents also advises a small set of well-chosen tools over wrapping every API endpoint.

Teams commonly bind only a task-relevant subset of tools per node or per specialised agent instead of exposing the entire library to every model call. LangGraph's multi-agent examples follow the same idea with each agent holding its own short tool list.

Tool library organisation is ongoing work. Groups are revisited as new tools are added and old ones are retired.

---

## 11. Hands-on Project

Here is a working graph with two specialist nodes. Each one binds only its own group of tools from a larger library.

```python
from langchain_core.tools import tool
from langchain_openai import ChatOpenAI
from langgraph.prebuilt import ToolNode, tools_condition
from langgraph.graph import StateGraph, MessagesState, START, END

@tool
def order_lookup_status(order_id: str) -> str:
    """Look up the delivery status of one order by its order ID such as ORD-991."""
    return f"Order {order_id} status: shipped"

@tool
def payment_check_status(payment_id: str) -> str:
    """Check whether one payment succeeded or failed using its payment ID such as PAY-120."""
    return f"Payment {payment_id} status: succeeded"

order_tools = [order_lookup_status]
payment_tools = [payment_check_status]
llm = ChatOpenAI(model="gpt-4o-mini")
order_model = llm.bind_tools(order_tools)
payment_model = llm.bind_tools(payment_tools)

def pick_agent(state: MessagesState) -> str:
    first_question = state["messages"][0].content.lower()
    return "payment_agent" if "payment" in first_question else "order_agent"

def order_agent(state: MessagesState) -> dict:
    return {"messages": [order_model.invoke(state["messages"])]}

def payment_agent(state: MessagesState) -> dict:
    return {"messages": [payment_model.invoke(state["messages"])]}

builder = StateGraph(MessagesState)
builder.add_node("order_agent", order_agent)
builder.add_node("payment_agent", payment_agent)
builder.add_node("tools", ToolNode(order_tools + payment_tools))
builder.add_conditional_edges(START, pick_agent, ["order_agent", "payment_agent"])
builder.add_conditional_edges("order_agent", tools_condition, ["tools", END])
builder.add_conditional_edges("payment_agent", tools_condition, ["tools", END])
builder.add_conditional_edges("tools", pick_agent, ["order_agent", "payment_agent"])
graph = builder.compile()

for question in ["What is the status of order ORD-991?", "Did payment PAY-120 go through?"]:
    result = graph.invoke({"messages": [("human", question)]})
    tool_calls = [c["name"] for m in result["messages"] if m.type == "ai" for c in m.tool_calls]
    print(question, "-> tools used:", tool_calls)
    print("Answer:", result["messages"][-1].content)

```

Run this script and check both printed lines. The order question went to the order agent which could only see order_lookup_status. The payment question went to the payment agent which could only see payment_check_status. Neither model call carried the other domain's tools. In a real system the router can be a model call or a classifier as covered in Module 5.

---

## 12. Production Tips & Debugging

- Review tool organization periodically as the library grows splitting or regrouping when a category becomes too large.
- Bind only the relevant tool subset per node rather than defaulting to the entire library everywhere.
- Keep a consistent naming convention documented so any new tool added later fits the existing organizational pattern.

> **Common mistake**
> 
> Binding the entire ever-growing tool library to every single model call regardless of relevance unnecessarily increasing both selection difficulty from the previous topic and prompt size when a smaller task-relevant subset would work better.

---

## 13. Summary

Managing multiple tools well is mostly an organizational discipline grouping by domain consistent naming and binding only relevant subsets not a new technical mechanism.

- bind_tools works identically at any scale. The real challenge is keeping a growing library navigable and selection-friendly.
- Binding a relevant subset per node reduces the selection burden covered in the previous topic.
- The next topic Parallel Tool Calling covers a model requesting multiple tools at once instead of one at a time.

