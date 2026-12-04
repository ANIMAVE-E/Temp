# MCP Tools

*AI Engineer › AI Agent Development › Model Context Protocol (MCP)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-mcp-tools

Tools are the part of MCP that lets a model act. A tool is a function a server offers with a name and a description and a schema for its inputs. The model reads the description and decides when to call it. The host sends the call and the server runs it. Good tools are narrow and typed and described for the model that will read them. **MCP tools** also carry hints about whether they change anything. They report failures in a way the model can read and act on.

![A tool has a name and a description for the model and an input schema with typed fields. It also has an output schema with a typed result and hints such as read only or destructive](../images/aad-mcp-tools/overview.png)

*Everything the model knows about a tool is in these fields.*

This lesson covers what a tool is made of and how to write one well. It also covers hints and errors. A Python example then builds two tools with the official SDK and tries good and bad calls.

---

## 1. Understanding Tools

These words describe the parts of a tool.

- **Tool name:** A short unique name such as fabric_stock.
- **Description:** Text telling the model what the tool does and when to use it.
- **Input schema:** A JSON Schema listing the inputs and their types.
- **Output schema:** A JSON Schema for a structured result.
- **Annotations:** Hints such as read only or destructive.
- **Tool error:** A result marked as an error with a message the model can read.

> 💡 **Think of It Like This**
> 
> Think of the order slip at a block printing workshop near Machilipatnam. The slip has printed boxes for design code and metres and colour. A slip that says some blue cloth comes back with a note asking for the code.
> 
> Slips that send cloth to be cut carry a red stamp because cutting cannot be undone.
> 
> **The printed boxes are the input schema and the returned note is a tool error. Its red stamp is the destructive hint.**

---

## 2. A Real Story: Two Dozen Read as Two

Machilipatnam and nearby Pedana are known for Kalamkari printed fabric. Small shops sell it by the metre to buyers across India.

### 2.1 The Setup

A Kalamkari shop near Machilipatnam ran its stock through an MCP server. Owner Nagarjuna Pithani wanted the sales assistant to update stock after each sale. Developer Swathi Kolla wrote one tool called update with a free text field and the description updates stock.

### 2.2 What Went Wrong

A buyer took two dozen metres. The model passed the words two dozen and the code pulled out the first number it could find. Stock fell by 2 metres when it should have fallen by 24.

A failed network call was then retried and the same sale came off stock twice. The model also called update when it only wanted to look at stock because no other tool existed.

![The model sends two dozen. A free text field accepts anything and the code reads it as 2 so stock is off by 22 metres](../images/aad-mcp-tools/two-dozen.png)

*A typed field would have refused this before any harm.*

### 2.3 Rewriting the Tools

Swathi replaced the one vague tool with two clear ones.

> 💡 **Step by Step**
> 
> - A read only tool returned stock and rate for one design code.
> - A second tool reduced stock and took metres as a whole number.
> - Each description said what the tool does and how design codes look.
> - The reducing tool was marked as destructive and not idempotent.
> - Bad inputs came back as errors the model could read and correct.

---

## 3. Anatomy of a Tool

With the Python SDK most of a tool's definition comes from ordinary code.

| Field | Comes From | Purpose |
|---|---|---|
| Name | The function name | How the tool is called |
| Description | The docstring | Tells the model when to use it |
| Input schema | Type hints on the arguments | Lets the SDK refuse bad inputs |
| Output schema | The return type | Gives structured results |
| Annotations | The annotations argument | Hints for the host |

A tool result holds content for the model and can also hold structured data for code. Content can be text or images and other types.

---

## 4. Writing Good Tools

The model knows only what you tell it.

- **One job per tool:** Separate reading from changing.
- **Name it clearly:** fabric_stock says far more than a bare verb.
- **Type every input:** A whole number field refuses two dozen.
- **Describe for the model:** Say when to use it and what values look like.
- **Return structure:** Named fields are easier to use than a sentence.
- **Keep the list short:** Many look alike tools confuse a model as in **Introduction to Multi-Agent Systems**.

> **Golden Rule**
> 
> Describe a tool for the model that will read it. The description is all it knows.

---

## 5. Hints and Errors

Two features help hosts and models handle tools safely.

| Hint | Meaning |
|---|---|
| read only | The tool changes nothing |
| destructive | The tool may delete or overwrite something |
| idempotent | Calling twice has the same effect as once |
| open world | The tool reaches outside systems |

Hints are only claims made by the server. A host may use them to decide what needs approval. It should not trust them from a server it does not trust. When a hint is missing the spec assumes the cautious value. Such a tool is treated as not read only and as destructive and as reaching outside systems.

![A tools/call request has its inputs checked. Valid inputs run the tool and give a result. Invalid inputs or a failing tool give an error result the model can read](../images/aad-mcp-tools/errors.png)

*Errors come back as results so the model can correct itself.*

- **Tool errors are results:** The reply is marked isError in the protocol (is_error in the Python SDK) and holds a message.
- **Say how to fix it:** Codes look like KK-12 helps the model try again.
- **Hide internals:** With this SDK an unexpected crash shows only a short generic message.
- **Handle both error shapes:** The spec treats an unknown tool name as a protocol level error. This SDK wraps it as an error result instead. A host should be ready for either.

---

## 6. Build Tools in Python

This example builds a read only tool and a destructive tool with the official SDK. It lists what a client sees and then makes a good call and three bad ones.

### 6.1 The Full Code

The code needs Python 3.10 or newer and `pip install "mcp==2.3.0"`.

```python
import asyncio
import logging

from mcp import Client
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ToolError
from mcp.types import ToolAnnotations
from pydantic import BaseModel

STOCK = {"KK-12": {"metres": 140, "rate": 620}}
logging.disable(logging.CRITICAL)
server = MCPServer("kalamkari-shop", version="1.0")


class Fabric(BaseModel):
    design: str
    metres: int
    rate_per_metre: int


@server.tool(annotations=ToolAnnotations(read_only_hint=True))
def fabric_stock(design: str) -> Fabric:
    """Metres in stock and the rate for one Kalamkari design code such as KK-12."""
    if design not in STOCK:
        raise ToolError(f"unknown design {design}. Codes look like KK-12")
    return Fabric(design=design, metres=STOCK[design]["metres"], rate_per_metre=STOCK[design]["rate"])


@server.tool(annotations=ToolAnnotations(read_only_hint=False, destructive_hint=True, idempotent_hint=False))
def reduce_stock(design: str, metres: int) -> str:
    """Take metres out of stock after a sale. This cannot be undone."""
    STOCK[design]["metres"] -= metres
    return f"{design} now has {STOCK[design]['metres']} metres"


async def main():
    async with Client(server) as client:
        for t in (await client.list_tools()).tools:
            a = t.annotations
            print(f"{t.name}")
            inputs = {name: spec["type"] for name, spec in t.input_schema["properties"].items()}
            print(f"  inputs   {inputs}")
            print(f"  hints    read only {a.read_only_hint}  destructive {a.destructive_hint}")
            print(f"  returns  {'structured data' if t.output_schema else 'text'}")
        print()
        ok = await client.call_tool("fabric_stock", {"design": "KK-12"})
        print(f"good call          structured {ok.structured_content}")
        bad = await client.call_tool("fabric_stock", {"design": "Blue"})
        print(f"tool error         is_error {bad.is_error}  {bad.content[0].text}")
        wrong = await client.call_tool("reduce_stock", {"design": "KK-12", "metres": "two dozen"})
        print(f"wrong input type   is_error {wrong.is_error}  {wrong.content[0].text.splitlines()[0]}")
        unknown = await client.call_tool("delete_shop", {})
        print(f"unknown tool       is_error {unknown.is_error}  {unknown.content[0].text}")


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as kalamkari_tools.py and run `python kalamkari_tools.py`.

```text
fabric_stock
  inputs   {'design': 'string'}
  hints    read only True  destructive None
  returns  structured data
reduce_stock
  inputs   {'design': 'string', 'metres': 'integer'}
  hints    read only False  destructive True
  returns  structured data

good call          structured {'design': 'KK-12', 'metres': 140, 'rate_per_metre': 620}
tool error         is_error True  Error executing tool fabric_stock: unknown design Blue. Codes look like KK-12
wrong input type   is_error True  Error executing tool reduce_stock: 1 validation error for reduce_stockArguments
unknown tool       is_error True  Unknown tool: delete_shop
```

### 6.3 How the Code Works

1. **Fabric.** A Pydantic model that becomes the output schema.
2. **annotations.** Marks one tool read only and the other destructive.
3. **ToolError.** Sends your message back to the model as an error result.
4. **The metres type hint.** Makes the SDK refuse two dozen before the function runs.
5. **The return types.** Even the plain str from reduce_stock gets a small output schema with one result field in this SDK. That is why both tools say structured data.

Look at the last four lines. The good call returned named fields. All three others came back with is_error set to True and the message told the model what was wrong. So reduce_stock never ran with bad input.

### 6.4 Try These Changes Yourself

1. Raise a plain ValueError in fabric_stock and see how little the model is told.
2. Add a design code input check that gives a list of valid codes.
3. Add a tool for today's rate that is read only.

---

## 7. Common Mistakes

Tool mistakes turn into model mistakes.

### 7.1 Mistakes Teams Make

- One tool that reads and changes data.
- Free text inputs where a typed field would work.
- Descriptions written for people who already know the system.
- Marking a changing tool as read only.
- Error messages that do not say how to fix the input.
- Trusting hints from an unknown server.

> **Golden Rule**
> 
> Treat tool hints as claims and not as facts. Only trust them from servers you already trust.

---

## 8. Interview Questions

These questions check whether you can design MCP tools.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What defines a tool? | A name and a description and an input schema. |
| Where does the input schema come from in the SDK? | The type hints on the function. |
| What is a tool error? | A result marked is_error with a message the model can read. |
| What does a destructive hint mean? | The tool may delete or overwrite something. |
| Should a host trust hints? | Only from a server it already trusts. |
| Why split read and change tools? | So reading needs no approval and changes are clear. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- A tool is a named function with typed inputs.
- Write the description for the model.
- Separate reading from changing.
- Hints are claims and help hosts decide.
- Report errors as results the model can use.

### 9.2 What Comes Next

Not everything needs to be a function. The next lesson **MCP Resources** covers offering data for reading.

