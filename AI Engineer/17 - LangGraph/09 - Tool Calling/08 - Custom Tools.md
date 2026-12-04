# Custom Tools

*AI Engineer › LangGraph › Tool Calling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/custom-tools

The tools in this module so far were small examples. This topic covers how to design a real custom tool that wraps business logic from your own application and how to build it properly from the start.

It brings together Register Tools and Tool Execution and Tool Errors into one design process. It adds three new pieces. A Pydantic args_schema for richer validation. StructuredTool.from_function for wrapping a function you already have. Hidden arguments that your code fills in but the model never sees.

![Business logic no built-in tool covers a hand-written custom function registered exactly like any other tool](../images/custom-tools/1786085428476-757248408.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A retail company needed an agent that could check stock in its own warehouse database. No library tool could do that. The team wrapped their existing stock query in a custom tool with a clear docstring and a validated SKU argument. The warehouse was taken from the logged-in user's session instead of from the model so the model could never look up another store's data.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Real agents need to work with a company's own systems such as order databases and pricing rules and internal services. Generic tools cannot do that. A badly designed custom tool is also risky because the model may send wrong arguments or reach data it should not see.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A well-designed custom tool has a clear description and validated arguments and clear errors and hides anything the model should not control. That is what makes an agent reliable when it touches real systems.

---

## 2. Core Concepts

### 2.1 Wrapping real business logic

A custom tool is a thin wrapper around a function your application already needs such as a database query or a pricing rule or an internal API call. Keep the business logic in normal Python functions and keep the tool layer small.

### 2.2 Using a Pydantic model for richer validation

Type hints only say a value is an int or a str. An args_schema built with Pydantic can add limits such as a range or a regex pattern. These limits are sent to the model as part of the JSON schema and are checked again before your function runs. This is the same Pydantic you met in Module 2's Pydantic State topic.

### 2.3 Three ways to build a tool

There are three common ways to build a tool. The @tool decorator is the shortest. StructuredTool.from_function wraps an existing function without changing it. Subclassing BaseTool gives full control and suits tools that hold their own client or settings.

### 2.4 Hidden arguments the model never sees

Some arguments must never come from the model such as the user ID or the tenant or the warehouse. Mark them with InjectedToolArg or take a runtime: ToolRuntime parameter. They are left out of the schema the model sees. ToolNode fills ToolRuntime from the graph's state and context and config.

### 2.5 Testing a tool on its own first

Before wiring a tool into a graph call it with tool.invoke and a dict of arguments. Try valid input and invalid input. This checks the logic and the validation without any model in the loop. You can also print the schema the model will see with convert_to_openai_tool.

| Design Element | Where It Was Covered |
|---|---|
| Clear docstring | Register Tools |
| Idempotent design for side effects | Tool Execution |
| Clear exception messages | Tool Errors |
| Rich argument validation with args_schema | New in this topic |
| Hidden arguments with InjectedToolArg or ToolRuntime | New in this topic |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow designing a custom tool properly**
> 
> - Identify the business function the tool needs to wrap.
> - Decide which arguments the model chooses and which ones your code supplies.
> - Write type hints or a Pydantic args_schema with clear field descriptions.
> - Write a docstring that says what the tool does and when to use it.
> - Raise clear errors for expected bad input.
> - Test the tool with invoke before wiring it into a graph.

![A Pydantic model as args_schema giving richer validation than plain type hints alone](../images/custom-tools/1786085430469-528188217.png)

---

## 4. Architecture & System Design

### 4.1 A design checklist for a custom tool

Run every custom tool through the same checklist. Clear name and docstring. Validated arguments. Clear errors. No hidden side effects on retry. No sensitive argument left for the model to choose.

![Designing a custom tool checking for a clear docstring and sensible error messages](../images/custom-tools/1786085432173-841117808.png)

---

## 5. Examples

### 5.1 A simple example

A tool with a Pydantic args_schema that limits the discount to 50 percent. convert_to_openai_tool shows the schema the model receives. The minimum and maximum are sent to the model too.

```python
from pydantic import BaseModel, Field
from langchain_core.tools import tool
from langchain_core.utils.function_calling import convert_to_openai_tool

class DiscountArgs(BaseModel):
    order_total: float = Field(gt=0, description="The order amount in rupees. Must be positive.")
    discount_percent: int = Field(ge=0, le=50, description="Discount percentage from 0 to 50.")

@tool("apply_discount", args_schema=DiscountArgs)
def apply_discount(order_total: float, discount_percent: int) -> str:
    """Apply a discount percentage to an order total.
    Use this when a customer has a valid discount code."""
    final = order_total * (1 - discount_percent / 100)
    return f"Final total after {discount_percent}% discount: Rs {final:.2f}"

schema = convert_to_openai_tool(apply_discount)["function"]
print(schema["name"], "->", " ".join(schema["description"].split()))
print(schema["parameters"]["properties"]["discount_percent"])

```

```text
apply_discount -> Apply a discount percentage to an order total. Use this when a customer has a valid discount code.
{'description': 'Discount percentage from 0 to 50.', 'maximum': 50, 'minimum': 0, 'type': 'integer'}
```

### 5.2 A slightly bigger example

An existing stock function wrapped with StructuredTool.from_function. The warehouse argument is marked with InjectedToolArg so it is left out of the model's schema. Your code passes it when it calls the tool.

```python
from langchain_core.tools import StructuredTool, InjectedToolArg
from langchain_core.utils.function_calling import convert_to_openai_tool
from typing import Annotated

STOCK = {
    "pune": {"SKU-100": 42, "SKU-200": 0},
    "delhi": {"SKU-100": 7, "SKU-200": 15},
}

def check_stock(sku: str, warehouse: Annotated[str, InjectedToolArg]) -> str:
    """Check how many units of a product SKU such as SKU-100 are in stock."""
    if sku not in STOCK[warehouse]:
        raise ValueError(f"SKU '{sku}' does not exist. SKUs look like SKU-100.")
    count = STOCK[warehouse][sku]
    return f"{sku}: {count} units in {warehouse}" if count else f"{sku}: out of stock in {warehouse}"

check_stock_tool = StructuredTool.from_function(check_stock, name="check_stock")

model_sees = convert_to_openai_tool(check_stock_tool)["function"]["parameters"]["properties"]
print("Model sees:", list(model_sees))
print(check_stock_tool.invoke({"sku": "SKU-200", "warehouse": "pune"}))
print(check_stock_tool.invoke({"sku": "SKU-200", "warehouse": "delhi"}))

```

```text
Model sees: ['sku']
SKU-200: out of stock in pune
SKU-200: 15 units in delhi
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A logistics team could build a check_delivery_eta tool around its routing service. The args_schema would enforce a six-digit Indian PIN code with a regex pattern. The docstring would say to use it only for delivery time questions. An unknown delivery zone would raise a clear error and the customer ID would come from the session not from the model.

---

## 6. Code Implementation

A custom tool with a Pydantic args_schema. The valid call returns a result. The invalid call is rejected by Pydantic before the function body runs.

```python
from pydantic import BaseModel, Field, ValidationError
from langchain_core.tools import tool

class DiscountArgs(BaseModel):
    order_total: float = Field(gt=0, description="The order amount in rupees. Must be positive.")
    discount_percent: int = Field(ge=0, le=50, description="Discount percentage from 0 to 50.")

@tool("apply_discount", args_schema=DiscountArgs)
def apply_discount(order_total: float, discount_percent: int) -> str:
    """Apply a discount percentage to an order total.
    Use this when a customer has a valid discount code."""
    final = order_total * (1 - discount_percent / 100)
    return f"Final total after {discount_percent}% discount: Rs {final:.2f}"

print(apply_discount.invoke({"order_total": 200.0, "discount_percent": 20}))
try:
    apply_discount.invoke({"order_total": 200.0, "discount_percent": 90})
except ValidationError as e:
    error = e.errors()[0]
    print("Validation caught:", error["loc"][0], "-", error["msg"])

```

```text
Final total after 20% discount: Rs 160.00
Validation caught: discount_percent - Input should be less than or equal to 50
```

---

## 7. Libraries & Ecosystem

- tool from langchain_core.tools which also accepts an args_schema.
- StructuredTool.from_function and BaseTool for wrapping existing functions or building tools as classes.
- InjectedToolArg and ToolRuntime for arguments the model must not see. ToolRuntime can be imported from langchain.tools.
- pydantic BaseModel and Field for limits such as ranges and patterns.
- convert_to_openai_tool from langchain_core.utils.function_calling to print the schema the model receives.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Lets an agent work with your own systems and business rules.
- A Pydantic args_schema rejects bad arguments before the function runs.
- Hidden arguments keep user and tenant data out of the model's control.
- The schema limits also guide the model toward valid input.

### 8.2 Limitations

- A good custom tool takes real design effort.
- A Pydantic args_schema adds setup compared to plain type hints for simple tools.
- Validation errors only help if ToolNode passes them back to the model. Invalid-argument errors are passed back by default but your own exceptions need handle_tool_errors.

### 8.3 Alternatives to consider

For a tool that calls a third-party service over the network with timeouts and retries and API keys see External APIs the final topic in this module.

---

## 9. Best Practices

- Use a Pydantic args_schema when an argument needs more than a type check.
- Never let the model choose user IDs or tenant IDs or other access keys. Inject them.
- Keep business logic in plain functions and keep the tool wrapper thin.
- Test each tool with invoke on valid and invalid input before using it in a graph.

---

## 10. Real Company Usage

Most production agents need custom tools around a company's own systems because no generic library covers each business's rules.

Teams treat tool code like any other production code with code review and tests and validation.

The LangChain docs recommend injecting values such as user IDs at runtime instead of asking the model for them. Pydantic schemas are common for tools because many Python teams already use Pydantic with FastAPI.

---

## 11. Hands-on Project

Here is a full graph with a custom inventory tool. The SKU is validated by a regex in the args_schema. The warehouse comes from the graph context through ToolRuntime so the model never sees it. ToolNode passes ValueError back to the model as covered in Tool Errors. This code needs an OPENAI_API_KEY.

```python
from dataclasses import dataclass
from pydantic import BaseModel, Field
from langchain.tools import tool, ToolRuntime
from langchain_openai import ChatOpenAI
from langgraph.prebuilt import ToolNode, tools_condition
from langgraph.graph import StateGraph, MessagesState, START

STOCK = {
    "pune": {"SKU-100": 42, "SKU-200": 0},
    "delhi": {"SKU-100": 7, "SKU-200": 15},
}

@dataclass
class StoreContext:
    warehouse: str

class InventoryArgs(BaseModel):
    sku: str = Field(pattern=r"^SKU-\d{3}$", description="Product SKU code such as SKU-100")

@tool("check_inventory", args_schema=InventoryArgs)
def check_inventory(sku: str, runtime: ToolRuntime[StoreContext]) -> str:
    """Check how many units of a product are in stock at the user's warehouse.
    Use this whenever a customer asks if an item is in stock."""
    warehouse = runtime.context.warehouse
    if sku not in STOCK[warehouse]:
        raise ValueError(f"SKU '{sku}' was not found. Ask the user to check the code.")
    count = STOCK[warehouse][sku]
    return f"{sku} has {count} units in {warehouse}" if count else f"{sku} is out of stock in {warehouse}"

tools = [check_inventory]
model = ChatOpenAI(model="gpt-4o-mini").bind_tools(tools)

def call_model(state: MessagesState) -> dict:
    return {"messages": [model.invoke(state["messages"])]}

builder = StateGraph(MessagesState, context_schema=StoreContext)
builder.add_node("call_model", call_model)
builder.add_node("tools", ToolNode(tools, handle_tool_errors=(ValueError,)))
builder.add_edge(START, "call_model")
builder.add_conditional_edges("call_model", tools_condition)
builder.add_edge("tools", "call_model")
graph = builder.compile()

for city in ["pune", "delhi"]:
    result = graph.invoke(
        {"messages": [("human", "Is SKU-200 in stock?")]},
        context=StoreContext(warehouse=city),
    )
    tool_reply = [m for m in result["messages"] if m.type == "tool"][0]
    print(city, "| tool:", tool_reply.content, "| answer:", result["messages"][-1].content)

```

```text
pune | tool: SKU-200 is out of stock in pune | answer: SKU-200 is currently out of stock at the Pune warehouse.
delhi | tool: SKU-200 has 15 units in delhi | answer: Yes. There are 15 units of SKU-200 in the Delhi warehouse.
```

The tool lines are exact and the answer wording comes from the model. The same question gives different answers for Pune and Delhi because the warehouse came from the context passed to invoke. The model only ever chose the SKU.

---

## 12. Production Tips & Debugging

- Test a custom tool directly with valid and invalid arguments before wiring it into a graph.
- Print the schema with convert_to_openai_tool to confirm hidden arguments are really hidden.
- Review every custom tool against the checklist of docstring and validation and errors and idempotency and hidden arguments before it goes live.

> **Common mistake**
> 
> Adding user_id as a normal tool argument. The model then chooses it and a prompt injection can make it read another user's data. Take such values from ToolRuntime or InjectedToolArg instead.

---

## 13. Summary

A good custom tool wraps your own business logic with a clear docstring and validated arguments and clear errors and hidden arguments for anything the model should not control.

- Use @tool or StructuredTool.from_function or BaseTool depending on how much control you need.
- Test it directly before wiring it into a full graph.
- The final topic in this module External APIs covers connecting a tool to a third-party service over the network.

