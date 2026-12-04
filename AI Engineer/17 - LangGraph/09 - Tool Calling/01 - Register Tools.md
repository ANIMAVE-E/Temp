# Register Tools

*AI Engineer › LangGraph › Tool Calling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/register-tools

Module 3's Tool Node topic introduced tools briefly. This module covers tool calling in full depth. It starts here with the mechanics of registering a plain Python function as something a model can discover and ask to call.

Registering has two halves. The tool decorator turns a function into a tool with a name and a description and an argument schema. Then bind_tools hands that schema to a chat model. This topic looks closely at both and at why the docstring and type hints matter much more here than in ordinary Python code.

![A plain Python function the tool decorator a model now able to discover and call it](../images/register-tools/1786085018555-778538416.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A developer wrote a tool function with a vague docstring just "does a lookup" and found the model calling it at completely wrong times or not calling it when it genuinely should have. Rewriting the docstring to specifically describe when and why to use the tool fixed the model's tool selection immediately.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A model never sees your function's code. It only sees a name and a description and a JSON schema of the arguments. If those are vague the model guesses and calls the tool at the wrong time or with the wrong arguments.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Registering a tool properly with a clear docstring and precise type hints is the only way to tell the model what the tool does and when to use it. Good registration fixes many tool calling bugs before they happen.

---

## 2. Core Concepts

### 2.1 The tool decorator

Decorating a plain Python function with tool imported from langchain_core.tools wraps it into a form a model can be told about and can request to call.

### 2.2 The docstring becomes the tool's description

A tool's docstring is not just documentation for a human reader. It is sent directly to the model describing exactly when and why this specific tool should be used.

### 2.3 Type hints define the expected arguments

A tool's parameter type hints become a JSON schema. The model reads that schema to decide what arguments to send and in what shape. A hint of int becomes type integer and a hint of str becomes type string. Parameters without a default value are listed as required.

### 2.4 A tool's name defaults to the function name

Unless you override it the tool's name is the decorated function's own name. So get_order_status is far better than lookup or helper. You can set a different name with @tool("order_status") when the function name does not suit the model.

### 2.5 bind_tools sends the schema to the model

Decorating a function does not tell any model about it yet. You call model.bind_tools([tool_a, tool_b]) and get back a new model object that sends those tool schemas with every request. The model can then reply with tool_calls that name a tool and give its arguments. It never runs the function itself. Running it is the job of ToolNode in the next topic.

| Element | What the Model Sees |
|---|---|
| Function name | The tool's name |
| Docstring | A description of when and why to use it |
| Type-hinted parameters | The exact arguments expected |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow registering a tool properly**
> 
> - Write a plain Python function performing the desired action.
> - Add clear specific type hints to every parameter.
> - Write a docstring describing exactly when and why to use this tool.
> - Decorate the function with tool making it discoverable by a model.

![The docstring telling the model when to use this tool](../images/register-tools/1786085020482-302873393.png)

---

## 4. Architecture & System Design

### 4.1 Type hints defining the contract

Type hints on a tool's parameters define the exact arguments the model must provide. Together with the name and description they form a contract between the model's request and the real function signature. When the model asks for a call LangChain validates the arguments against this schema before your function runs.

![Type hints on parameters defining the exact arguments the model must provide](../images/register-tools/1786085022170-548482421.png)

---

## 5. Examples

### 5.1 A simple example

The code below registers an Indian Railways status tool with parse_docstring=True. That option reads the Args section of a Google-style docstring and puts each line into the schema as the description of that argument. convert_to_openai_tool then prints the exact JSON that bind_tools sends to an OpenAI-style model.

```python
import json
from langchain_core.tools import tool
from langchain_core.utils.function_calling import convert_to_openai_tool

@tool(parse_docstring=True)
def get_train_status(train_number: str, date: str) -> str:
    """Get the live running status of an Indian Railways train.

    Use this when the user asks where a train is or how late it is running.

    Args:
        train_number: Five digit train number such as 12951.
        date: Journey date in YYYY-MM-DD format.
    """
    return f"Train {train_number} on {date} is running 20 minutes late"

print(json.dumps(convert_to_openai_tool(get_train_status), indent=2))
print(get_train_status.invoke({"train_number": "12951", "date": "2026-12-01"}))

```

```text
{
  "type": "function",
  "function": {
    "name": "get_train_status",
    "description": "Get the live running status of an Indian Railways train. Use this when the user asks where a train is or how late it is running.",
    "parameters": {
      "properties": {
        "train_number": {
          "description": "Five digit train number such as 12951.",
          "type": "string"
        },
        "date": {
          "description": "Journey date in YYYY-MM-DD format.",
          "type": "string"
        }
      },
      "required": [
        "train_number",
        "date"
      ],
      "type": "object"
    }
  }
}
Train 12951 on 2026-12-01 is running 20 minutes late
```

Notice the model receives only this JSON. The function body that builds the reply is never sent. Calling get_train_status.invoke with a dict of arguments runs the real function the same way ToolNode will later.

### 5.2 A slightly bigger example

Section 11 compares a vague docstring with a specific one. Both tools are bound to the same model and asked the same off-topic question. The specific description makes it clear the tool is not meant for that question.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An internal support tool had a get_ticket_status function documented only as gets status. The model called it for general questions and skipped it when customers quoted ticket numbers. After the docstring said use this whenever a customer asks about the current state of a numbered support ticket the wrong calls dropped sharply.

---

## 6. Code Implementation

A well-registered tool with clear type hints and a specific docstring inspected to see exactly what information reaches the model.

```python
from langchain_core.tools import tool

@tool
def get_order_status(order_id: str) -> str:
    """Look up the current shipping status of a specific order.
    Use this whenever a customer asks about where their order is
    or when it will arrive. Requires the exact order ID."""
    return f"Order {order_id} is currently out for delivery"

print("Tool name:", get_order_status.name)
print("Tool description:", get_order_status.description)
print("Tool args schema:", get_order_status.args)
```

```text
Tool name: get_order_status
Tool description: Look up the current shipping status of a specific order.
    Use this whenever a customer asks about where their order is
    or when it will arrive. Requires the exact order ID.
Tool args schema: {'order_id': {'title': 'Order Id', 'type': 'string'}}
```

---

## 7. Libraries & Ecosystem

- The tool decorator from langchain_core.tools covered in this topic including its name argument and the parse_docstring option.
- Python type hints which define a tool's argument schema. For richer schemas pass a Pydantic model through args_schema.
- A tool's .name and .description and .args attributes for inspecting what a model receives.
- convert_to_openai_tool from langchain_core.utils.function_calling for printing the exact JSON schema sent to the model.
- bind_tools on any LangChain chat model for attaching registered tools to that model.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Turns any plain Python function into something a model can discover and call with minimal ceremony.
- Type hints and docstrings already good Python practice do double duty as the model-facing contract.
- Easy to inspect exactly what information a model receives about any given tool.

### 8.2 Limitations

- A vague or poorly written docstring directly causes unreliable tool selection an easy detail to get wrong.
- Overly complex parameter types can confuse a model about exactly what to provide.

### 8.3 Alternatives to consider

For actually running a tool the model requested rather than just registering it ToolNode the next topic in this module is the execution mechanism building directly on properly registered tools.

---

## 9. Best Practices

- Write a specific clear docstring describing exactly when and why to use a tool never a vague one-line description.
- Use precise simple type hints for every parameter avoiding overly complex or ambiguous types.
- Give the underlying function a clear descriptive name since it becomes the tool's name by default.

---

## 10. Real Company Usage

OpenAI's function calling guide and Anthropic's tool use docs both say that clear detailed tool descriptions are the most important factor in good tool use. Anthropic suggests several sentences per tool covering what it does and when to use it and what each parameter means.

Teams with large tool libraries often review tool docstrings for clarity as a normal part of code review because a docstring change can change agent behaviour as much as a prompt change.

When an agent picks the wrong tool the cause is often a vague description or two tools whose descriptions overlap. Fixing the text is usually cheaper than changing the model.

---

## 11. Hands-on Project

Here is a working comparison between a poorly documented tool and a well-documented one tested against the same question.

```python
from langchain_core.tools import tool
from langchain_openai import ChatOpenAI

@tool
def lookup_vague(query: str) -> str:
    """Does a lookup."""
    return f"Result for {query}"

@tool
def lookup_specific(order_id: str) -> str:
    """Look up the delivery status of a specific order by its ID.
    Use this only when the user asks about an order's shipping or delivery status."""
    return f"Order {order_id} status: in transit"

model_vague = ChatOpenAI(model="gpt-4o-mini").bind_tools([lookup_vague])
model_specific = ChatOpenAI(model="gpt-4o-mini").bind_tools([lookup_specific])

question = "What's the capital of France?"

vague_response = model_vague.invoke(question)
specific_response = model_specific.invoke(question)

print("Vague tool, tool_calls:", vague_response.tool_calls)
print("Specific tool, tool_calls:", specific_response.tool_calls)
```

Run this script and compare both printed lines. For an off-topic geography question the model should return an empty tool_calls list for the specific tool because its description says exactly when it applies. A vague description gives the model nothing to rule the tool out so the risk of a wrong call goes up especially with more tools and more ambiguous questions.

---

## 12. Production Tips & Debugging

- If a model calls the wrong tool or calls one it does not need review that tool's docstring before blaming the model.
- Inspect a tool's .description and .args or print convert_to_openai_tool during development to see what actually reaches the model.
- Keep each tool's scope narrow and its docstring specific about when to use it so tools do not overlap.
- Describe argument formats in the docstring such as a date in YYYY-MM-DD so the model sends values your function can parse.

> **Common mistake**
> 
> Writing a one-word or overly generic docstring like "does a lookup" or "gets data" giving the model essentially no useful information for deciding when this specific tool is the right one to call.

---

## 13. Summary

Registering a tool with the tool decorator clear type hints and a specific docstring is what lets a model correctly discover and decide when to call it.

- The docstring is sent directly to the model not just documentation for a human reader.
- Type hints define the exact argument contract the model must follow.
- The next topic ToolNode covers actually executing a tool the model requested.

