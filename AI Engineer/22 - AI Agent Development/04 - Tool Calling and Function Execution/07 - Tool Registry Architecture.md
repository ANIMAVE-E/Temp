# Tool Registry Architecture

*AI Engineer › AI Agent Development › Tool Calling and Function Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-tool-registry-architecture

A small agent with three tools can keep them in one file. A real business soon has dozens of tools used by several agents. Without a plan the tools end up in many files with schemas written by hand in other places. The schemas drift away from the code and names clash. A tool registry is one place that holds every tool with its schema and metadata and hands out the right tools to each agent.

![A decorator on each function adds it to the tool registry with its name and schema and metadata. The registry gives the model specs filtered by tag and lets the runtime call any tool by name](../images/aad-tool-registry-architecture/overview.png)

*One registry in the middle. Tools go in through a decorator. Specs and calls come out.*

In this lesson you will build a registry that creates each schema from the function itself so the two can never disagree.

---

## 1. Understanding the Tool Registry

A registry is a single list of every tool the system knows about.

### 1.1 What the Registry Holds

| Field | What It Holds | Example |
|---|---|---|
| name | Unique tool name | quote_freight |
| func | The Python function to run | quote_freight |
| spec | Name and description and input schema for the model | Built from the function |
| kind | Read or write | read |
| tags | Which agents or areas use it | orders and shipping |
| version | Which version of the tool this is | 1 |

### 1.2 What the Registry Does

It registers tools and refuses duplicate names. It gives each agent the specs for its own tools. It looks up and runs a tool when the runtime asks by name. Everything about tools happens through this one object.

> 💡 **Think of It Like This**
> 
> Think of the spare parts store at a big bus depot in Jodhpur. Every part has one entry in the catalogue with its code and size and the buses that use it. Mechanics order by code and the store keeper finds it at once.
> 
> Two parts can never share a code. When a new part arrives it is added to the catalogue the same day so the catalogue always matches the shelves. A mechanic working on city buses only sees the city bus section.
> 
> **The catalogue is the tool registry. A part code is the tool name. The city bus section is a tag that limits what one agent sees.**

---

## 2. A Real Story: The Forty Export Tools

Export businesses build tools for orders and freight and makers and payments. They pile up quickly.

### 2.1 The Setup

Devendra leads the tech team at a handicraft and furniture exporter in Jodhpur. Over two years the team wrote forty tools spread across six files. The JSON schema for each tool was written by hand in a separate file.

### 2.2 What Went Wrong

The quote_freight schema said cbm was a whole number while the function took decimals. Shipments of 2.5 cubic metres were quoted as 2 or 3. A developer added a currency input to the function but forgot the schema so the model never sent it. Two files both defined get_order and the one loaded last silently replaced the other. It read an old warehouse system. Every agent was also sent all forty tools.

### 2.3 One Registry

Devendra built a registry. A decorator adds each function and builds its schema from the type hints and the docstring. Duplicate names are refused. Each tool carries a kind and tags so every agent receives only the tools it needs.

![Comparison of tools spread across files with hand written schemas that drifted and clashed against one tool registry that builds schemas from the function and refuses duplicates and filters tools by tag](../images/aad-tool-registry-architecture/registry-compare.png)

*The tools did the same work. The registry kept what the model saw in step with the code.*

> 💡 **Step by Step**
> 
> - Python loads the module and the decorator runs on each tool function.
> - For quote_freight it reads destination as a fixed list and cbm as a decimal number and currency as optional text.
> - It builds the schema and stores it with the kind read and the tags orders and shipping.
> - An old get_order from another file tries to register and is refused with a clear error.
> - The orders agent asks for its tools and receives three specs tagged orders.
> - The runtime calls quote_freight by name for 2.5 cubic metres to Rotterdam and gets ₹24,500.

---

## 3. Building Schemas From Code

The safest schema is one that is never written by hand. Build it from the function signature.

![The quote_freight function with destination and a float cbm. The registry reads its type hints and docstring and produces a JSON schema where cbm is a number and destination is an enum](../images/aad-tool-registry-architecture/generate.png)

*The function is the single source of truth. The schema follows it automatically.*

Each part of the function maps to a part of the schema.

- **Type hints:** str becomes string and float becomes number and int becomes integer.
- **Literal hints:** Literal of Rotterdam and Dubai and New York becomes an enum.
- **Defaults:** A parameter with a default is optional. One without a default is required.
- **Docstring:** Becomes the tool description that the model reads.

You rarely write this code yourself in a real project. LangChain's `@tool` decorator and the tool decorator in the official MCP Python SDK both read the type hints and the docstring in the same way. Pydantic can build schemas for richer hints such as lists and nested objects. Building a small version here shows you what those libraries do so you can debug the schema they produce.

> **Golden Rule**
> 
> Generate schemas from the function and never write them by hand. Two copies of the same truth will always drift apart in the end.

---

## 4. Organising Many Tools

A registry also decides which tools each agent sees and how tools change over time.

| Feature | Why It Matters | Example |
|---|---|---|
| Tags | Each agent gets only the tools it needs | The orders agent gets three tools and not forty |
| Kind | The runtime can treat write tools more carefully | update_order_status is a write tool |
| Unique names | No tool silently replaces another | A second get_order is refused |
| Version | Old and new tools can live side by side during a change | quote_freight_v2 sits next to quote_freight until every agent has moved |

Notice that the registry in this lesson uses the name as its key. A second tool called quote_freight would be refused even with a new version number. So give a new version its own name such as quote_freight_v2 or make the key the name and the version together. Remove the old one once no agent asks for it.

---

## 5. Build a Tool Registry in Python

Here is Devendra's registry with four export tools. It shows the generated schema and the tag filter and a call by name and the duplicate check.

### 5.1 The Full Code

```python
import inspect
import json
from typing import Literal, get_args, get_origin

JSON_TYPES = {str: "string", int: "integer", float: "number", bool: "boolean"}


class ToolRegistry:
    def __init__(self):
        self.tools = {}

    def tool(self, kind, tags=(), version=1):
        def register(func):
            if func.__name__ in self.tools:
                raise ValueError(f"a tool named {func.__name__} is already registered")
            self.tools[func.__name__] = {
                "func": func, "kind": kind, "tags": set(tags), "version": version,
                "spec": self.build_spec(func),
            }
            return func
        return register

    def build_spec(self, func):
        properties, required = {}, []
        for name, param in inspect.signature(func).parameters.items():
            hint = param.annotation
            if get_origin(hint) is Literal:
                properties[name] = {"type": "string", "enum": list(get_args(hint))}
            else:
                properties[name] = {"type": JSON_TYPES[hint]}
            if param.default is inspect.Parameter.empty:
                required.append(name)
            else:
                properties[name]["default"] = param.default
        return {
            "name": func.__name__,
            "description": inspect.getdoc(func),
            "input_schema": {"type": "object", "properties": properties, "required": required, "additionalProperties": False},
        }

    def specs(self, tag=None):
        return [t["spec"] for t in self.tools.values() if tag is None or tag in t["tags"]]

    def call(self, name, args):
        return self.tools[name]["func"](**args)


registry = ToolRegistry()


@registry.tool(kind="read", tags=["orders"])
def get_order(order_id: str):
    """Look up one export order by ID such as BCC-3310. Returns items and buyer and status."""
    return {"order_id": order_id, "items": "12 sheesham side tables", "buyer": "Casa Verde", "status": "packed"}


@registry.tool(kind="read", tags=["orders", "shipping"])
def quote_freight(destination: Literal["Rotterdam", "Dubai", "New York"], cbm: float, currency: str = "INR"):
    """Quote sea freight for a shipment volume in cubic metres. Returns the price in the chosen currency."""
    rates = {"Rotterdam": 9800, "Dubai": 5200, "New York": 12600}
    return {"destination": destination, "cbm": cbm, "price": round(rates[destination] * cbm), "currency": currency}


@registry.tool(kind="write", tags=["orders"])
def update_order_status(order_id: str, status: Literal["packed", "shipped"]):
    """Change the status of an order. Use only after the warehouse confirms. Returns the new status."""
    return {"order_id": order_id, "status": status}


@registry.tool(kind="read", tags=["makers"])
def list_artisans(craft: str, city: str = "Jodhpur"):
    """List artisans for a craft such as block printing in a city. Returns names and phone numbers."""
    return {"craft": craft, "city": city, "artisans": ["Ramesh Jangid", "Salma Bano"]}


if __name__ == "__main__":
    print("Registered tools:")
    for name, info in registry.tools.items():
        print(f"  {name:20} kind {info['kind']:5} tags {sorted(info['tags'])}")

    print()
    print("Specs sent to the orders agent:", [s["name"] for s in registry.specs(tag="orders")])
    print()
    print("Generated schema for quote_freight:")
    print(json.dumps(registry.tools["quote_freight"]["spec"]["input_schema"], indent=2))

    print()
    print("Calling by name:", registry.call("quote_freight", {"destination": "Rotterdam", "cbm": 2.5}))

    print()
    try:
        @registry.tool(kind="read")
        def get_order(order_id: str):
            """An old copy of get_order from another file."""
            return {}
    except ValueError as error:
        print("Duplicate blocked:", error)
```

### 5.2 What You Will See

Save the file as `tool_registry.py` and run `python tool_registry.py`.

```text
Registered tools:
  get_order            kind read  tags ['orders']
  quote_freight        kind read  tags ['orders', 'shipping']
  update_order_status  kind write tags ['orders']
  list_artisans        kind read  tags ['makers']

Specs sent to the orders agent: ['get_order', 'quote_freight', 'update_order_status']

Generated schema for quote_freight:
{
  "type": "object",
  "properties": {
    "destination": {
      "type": "string",
      "enum": [
        "Rotterdam",
        "Dubai",
        "New York"
      ]
    },
    "cbm": {
      "type": "number"
    },
    "currency": {
      "type": "string",
      "default": "INR"
    }
  },
  "required": [
    "destination",
    "cbm"
  ],
  "additionalProperties": false
}

Calling by name: {'destination': 'Rotterdam', 'cbm': 2.5, 'price': 24500, 'currency': 'INR'}

Duplicate blocked: a tool named get_order is already registered
```

### 5.3 How the Code Works

1. **ToolRegistry.tool.** A decorator that takes the kind and tags and version. It refuses a name that is already registered.
2. **build_spec.** Reads the function signature and turns each type hint into a schema type or an enum. It only knows str and int and float and bool and Literal. A hint such as list[str] would raise a KeyError so real projects hand this job to Pydantic.
3. **specs.** Returns the tool specs for one tag so each agent gets a short list.
4. **call.** Runs a tool by name with the given inputs.
5. **The duplicate.** Defining get_order a second time raises an error instead of silently replacing the first.

### 5.4 Try These Changes Yourself

1. Add a weight_kg parameter of type float to quote_freight and see it appear in the schema at once.
2. Register a payments tool with the tag payments and check that the orders agent does not receive it.
3. Add a list of write tools to the printout so the runtime can treat them with extra care.

---

## 6. Common Mistakes

Registry problems often look like model problems until someone compares the schema with the code.

### 6.1 Mistakes Teams Make

- Writing schemas by hand in a separate file from the function.
- Allowing two tools with the same name so one silently replaces the other.
- Sending every tool to every agent.
- Leaving out whether a tool reads or writes.
- Changing a tool's inputs without changing its version.

> **Golden Rule**
> 
> Refuse duplicate tool names at start up. A crash on start up is far cheaper than an agent quietly calling the wrong tool for weeks.

---

## 7. Interview Questions

Registry questions show whether you can run many tools across many agents safely.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a tool registry? | One place that holds every tool with its schema and metadata and runs tools by name. |
| Why build schemas from function signatures? | So the schema always matches the code and cannot drift. |
| How does each agent get only its own tools? | Tools carry tags and each agent asks for its tag. |
| Why refuse duplicate names? | So one tool can never silently replace another. |
| What metadata should a tool carry? | Its kind and tags and version. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- A registry holds every tool in one place.
- A decorator registers each function.
- Schemas are built from type hints and docstrings.
- Duplicate names are refused at start up.
- Tags keep each agent's tool list short.
- Kind and version help the runtime handle change and risk.

### 8.2 What Comes Next

Tags help but large systems need smarter filtering. In the next lesson **Dynamic Tool Selection** you will choose tools for each request on the fly.

