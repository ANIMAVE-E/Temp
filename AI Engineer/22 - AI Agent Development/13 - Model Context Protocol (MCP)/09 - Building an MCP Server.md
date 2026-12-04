# Building an MCP Server

*AI Engineer › AI Agent Development › Model Context Protocol (MCP)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-building-an-mcp-server

Earlier lessons built small examples. A server that real people depend on needs more. It must share one database connection across requests. It must keep data correct when two calls arrive together. Bad inputs need refusing with clear messages and all of it needs testing. **Building an MCP server** well follows a simple path. Plan what should be a tool or a resource or a prompt. Build with shared setup and typed inputs. Test over the protocol and only then choose how to run it.

![Plan the offerings first. Then build with shared setup and test with a client. Last run on stdio or HTTP](../images/aad-building-an-mcp-server/overview.png)

*Testing comes before choosing how it runs.*

This lesson covers planning a server and the features that make it dependable. A Python example then builds a complete server over SQLite and runs nine tests through a client.

---

## 1. Understanding a Real Server

These words describe what a dependable server adds.

- **Lifespan:** Code that runs when the server starts and stops such as opening a database.
- **Context:** An object a tool can ask for to reach shared setup and logging.
- **Instructions:** Short guidance the server gives the host about how to use it.
- **Atomic update:** A change that happens as one step so two calls cannot clash.
- **In process test:** A test where a real client talks to the server in the same program.
- **Inspector:** A developer tool for trying a server by hand.

> 💡 **Think of It Like This**
> 
> Think of a silk saree shop in Berhampur. Each morning the owner opens the store and takes out one stock register. All day the staff use that same register. In the evening he locks it.
> 
> Before the shop opened he had a friend act as a customer to try the bill counter. When two customers want the last saree the register is marked at the counter in one stroke.
> 
> **Opening and closing the store is the lifespan. The friend acting as a customer is the in process test. Marking the register in one stroke is the atomic change.**

---

## 2. A Real Story: The Last Saree Sold Twice

Berhampur in Odisha is known as the silk city. Its Berhampuri patta sarees are woven by hand and each piece can take weeks.

### 2.1 The Setup

A saree shop in Berhampur sold through a WhatsApp assistant and a staff assistant. Owner Bijay Panda wanted both to see the same stock. Developer Sasmita Nayak wrote a quick MCP server that read the stock and wrote it back in two steps.

### 2.2 What Went Wrong

During a festival sale two buyers asked for the last red patta saree within seconds. Both calls read a stock of 1. Both then wrote 0 and both buyers were told it was reserved. Bijay had to phone one of them and apologise for a saree that took a month to weave.

A separate bug let a typing slip of 500 through as a quantity. There were no tests so nobody saw either problem before the sale.

![Two buyers want the last saree. Both read stock as 1 and both write stock as 0 so one saree is sold twice](../images/aad-building-an-mcp-server/race.png)

*Reading and then writing in two steps left a gap.*

### 2.3 Rebuilding It Properly

Sasmita rebuilt the server with five changes.

> 💡 **Step by Step**
> 
> - A lifespan opened one database when the server started and closed it at the end.
> - Reserving a saree became one database update that checked stock in the same step.
> - Quantity got a limit of 1 to 20 in its type.
> - Nine protocol level tests ran before every release.
> - Server instructions told hosts to look up a saree before ordering.

---

## 3. Planning the Server

Decide what each capability should be before you write code.

| Need | Make It | Why |
|---|---|---|
| Look up price and stock | Tool marked read only | The model chooses when |
| Reserve a saree | Tool that changes data | The model acts with approval |
| A product card for a screen | Resource | The application loads it |
| A warm reply to a buyer | Prompt | The user picks it |

Keep the first version small. Five good tools are worth more than twenty vague ones.

### 3.1 How the SDK Reads Your Plan

With the Python SDK you do not write schemas by hand. The decorator reads the function and builds what the client sees.

- **Name:** The function name becomes the tool name. Pick a verb and a noun such as `find_saree`.
- **Description:** The docstring becomes the description the model reads when it chooses a tool. Say what the tool does and what each input means.
- **Input schema:** Type hints become a JSON Schema. `Annotated[int, Field(gt=0, le=20)]` adds the limits to that schema.
- **Output:** Returning a Pydantic model such as `Saree` sends structured content the client can read as data plus a text copy for the model.
- **Hidden inputs:** A parameter typed `Context` is filled by the SDK and never shown to the model.

---

## 4. Writing It Well

A few habits make a server dependable.

![The server starts and opens the database. It handles requests and closes the database and then stops](../images/aad-building-an-mcp-server/lifespan.png)

*Shared setup lives in one place for the whole run.*

- **Use a lifespan:** Open connections once and share them through the context.
- **Make changes atomic:** Put the stock check and the change in one statement.
- **Limit inputs in the type:** Field limits let the SDK refuse bad values before your code runs.
- **Raise ToolError for expected failures:** The model reads your message.
- **Give instructions:** A line or two on how the tools fit together helps every host.
- **Log to standard error:** Or use the context's log methods.

### 4.1 Why One Statement Fixes the Race

The old server read the stock and then wrote a new value. Two calls could both read 1 before either wrote. The new server asks the database to do both in one statement.

```sql
-- Old: two steps with a gap between them
SELECT stock FROM saree WHERE code = 'BP-07';
UPDATE saree SET stock = 0 WHERE code = 'BP-07';

-- New: check and change together
UPDATE saree SET stock = stock - 1
WHERE code = 'BP-07' AND stock >= 1;
```

The database runs the new statement as one unit. If two calls arrive together one of them changes a row and the other changes nothing. The tool reads the row count and refuses the order when it is zero.

### 4.2 Expected and Unexpected Errors

The SDK treats errors in two ways and you should use both on purpose.

- **ToolError:** You raise it for a failure you saw coming such as low stock. The client gets an error result with your message so the model can explain or try something else.
- **Any other exception:** The SDK treats it as a crash. The client gets a generic error that names only the tool so internal details like file paths do not leak.
- **ResourceNotFoundError:** The resource version of an expected failure. The example uses it when a saree code has no card.
- **Validation errors:** When an input breaks the schema the SDK refuses it before your function runs.

> **Golden Rule**
> 
> Put the check and the change in one atomic step. Two calls will arrive together sooner or later.

---

## 5. Testing and Running

Test through the protocol and not only the functions.

- **Use the Client class:** Passing the server to it runs everything in one process.
- **Test the failures:** Refused orders and bad inputs matter more than the happy path.
- **Check listings:** A test that lists tools catches broken schemas.
- **Try it by hand:** The MCP Inspector lets you call tools from a browser with `npx @modelcontextprotocol/inspector`.
- **Pick the transport last:** Use the choice from **MCP Transport Mechanisms**.

A short test plan covers most real failures. Each row below maps to one test in the example.

| Test | What It Catches |
|---|---|
| List the tools | A broken type hint or a missing decorator |
| Call a tool with good input | Wrong structured output or a renamed field |
| Order the last item twice | A race between the check and the change |
| Send a value above the limit | Missing input limits |
| Ask for an unknown code | Crashes that hide the reason |
| Read a resource and fill a prompt | Broken URI templates and prompt arguments |

### 5.1 Running It for Real

The same file runs as a real server when you pass `serve`. It then speaks stdio and waits for a host. You can try it by hand with the Inspector which starts the server for you.

```bash
python silk_server.py serve
npx @modelcontextprotocol/inspector python silk_server.py serve
```

The in memory database starts fresh each time. A real shop would point the lifespan at a database file or a server so stock survives a restart.

---

## 6. Build a Full Server in Python

This example builds a saree server over SQLite with two tools and a resource template and a prompt. It then runs nine tests in the same process. One test confirms a second order for the last saree is refused. Another confirms a missing product card gives a clear error.

### 6.1 The Full Code

The code needs Python 3.10 or newer and `pip install "mcp==2.3.0"`. SQLite comes with Python.

```python
import asyncio
import logging
import sqlite3
import sys
from contextlib import asynccontextmanager
from typing import Annotated

from mcp import Client
from mcp.shared.exceptions import MCPError
from mcp.server.mcpserver import Context, MCPServer
from mcp.server.mcpserver.exceptions import ResourceNotFoundError, ToolError
from mcp.types import ToolAnnotations
from pydantic import BaseModel, Field

logging.disable(logging.CRITICAL)


@asynccontextmanager
async def lifespan(app):
    db = sqlite3.connect(":memory:", check_same_thread=False)
    db.execute("CREATE TABLE saree (code TEXT PRIMARY KEY, name TEXT, price INTEGER, stock INTEGER)")
    db.executemany("INSERT INTO saree VALUES (?, ?, ?, ?)",
                   [("BP-07", "Berhampuri patta red", 8200, 1), ("BP-11", "Berhampuri patta green", 7600, 4)])
    yield {"db": db}
    db.close()


server = MCPServer("berhampur-silk", version="1.0", lifespan=lifespan,
                   instructions="Use find_saree before place_order. Prices are in rupees.")


class Saree(BaseModel):
    code: str
    name: str
    price: int
    stock: int


def get_db(ctx):
    return ctx.request_context.lifespan_context["db"]


@server.tool(annotations=ToolAnnotations(read_only_hint=True))
def find_saree(code: str, ctx: Context) -> Saree:
    """Price and stock for one saree code such as BP-07."""
    row = get_db(ctx).execute("SELECT code, name, price, stock FROM saree WHERE code = ?", (code,)).fetchone()
    if row is None:
        raise ToolError(f"unknown saree code {code}")
    return Saree(code=row[0], name=row[1], price=row[2], stock=row[3])


@server.tool(annotations=ToolAnnotations(read_only_hint=False, destructive_hint=False, idempotent_hint=False))
def place_order(code: str, quantity: Annotated[int, Field(gt=0, le=20)], ctx: Context) -> str:
    """Reserve sarees for a customer. Quantity must be between 1 and 20."""
    db = get_db(ctx)
    changed = db.execute("UPDATE saree SET stock = stock - ? WHERE code = ? AND stock >= ?",
                         (quantity, code, quantity)).rowcount
    db.commit()
    if not changed:
        raise ToolError(f"not enough stock of {code}")
    return f"Reserved {quantity} of {code}"


@server.resource("silk://saree/{code}", mime_type="text/plain")
def saree_card(code: str, ctx: Context) -> str:
    """A short product card for one saree."""
    row = get_db(ctx).execute("SELECT name, price FROM saree WHERE code = ?", (code,)).fetchone()
    if row is None:
        raise ResourceNotFoundError(f"no card for saree code {code}")
    return f"{row[0]} at Rs {row[1]:,}"


@server.prompt(title="Reply to a buyer")
def buyer_reply(buyer: str, code: str) -> str:
    """Draft a warm reply to a saree enquiry."""
    return f"Write a warm two line reply to {buyer} about saree {code}. Mention the price and that it is handwoven."


async def run_tests():
    results = []

    def check(name, passed):
        results.append(passed)
        print(f"  {'PASS' if passed else 'FAIL'}  {name}")

    async with Client(server) as client:
        names = sorted(t.name for t in (await client.list_tools()).tools)
        check("two tools are listed", names == ["find_saree", "place_order"])
        found = await client.call_tool("find_saree", {"code": "BP-07"})
        check("find_saree returns structured data", found.structured_content["price"] == 8200)
        first = await client.call_tool("place_order", {"code": "BP-07", "quantity": 1})
        check("first order for the last saree works", not first.is_error)
        second = await client.call_tool("place_order", {"code": "BP-07", "quantity": 1})
        check("second order is refused", second.is_error and "not enough stock" in second.content[0].text)
        bad = await client.call_tool("place_order", {"code": "BP-11", "quantity": 500})
        check("quantity above 20 is refused", bad.is_error)
        missing = await client.call_tool("find_saree", {"code": "ZZ-1"})
        check("unknown code is refused", missing.is_error)
        text = (await client.read_resource("silk://saree/BP-11")).contents[0].text
        check("product card resource reads", "Rs 7,600" in text)
        try:
            await client.read_resource("silk://saree/ZZ-1")
            check("unknown card is refused", False)
        except MCPError as err:
            check("unknown card is refused", "no card" in str(err))
        reply = await client.get_prompt("buyer_reply", {"buyer": "Anita", "code": "BP-11"})
        check("prompt fills its arguments", "Anita" in reply.messages[0].content.text)
    print(f"  {sum(results)} of {len(results)} tests passed")


if len(sys.argv) > 1 and sys.argv[1] == "serve":
    server.run("stdio")
else:
    asyncio.run(run_tests())
```

### 6.2 What You Will See

Save the file as silk_server.py and run `python silk_server.py`.

```text
  PASS  two tools are listed
  PASS  find_saree returns structured data
  PASS  first order for the last saree works
  PASS  second order is refused
  PASS  quantity above 20 is refused
  PASS  unknown code is refused
  PASS  product card resource reads
  PASS  unknown card is refused
  PASS  prompt fills its arguments
  9 of 9 tests passed
```

### 6.3 How the Code Works

1. **lifespan.** Opens an in memory database with two sarees and closes it at the end.
2. **get_db.** Reaches the shared database through the context.
3. **place_order.** One UPDATE that subtracts stock only if enough remains. A row count of zero means refused.
4. **Field limits on quantity.** Make the SDK refuse anything outside 1 to 20.
5. **run_tests.** Calls the server over the protocol and prints each result.

Look at tests three and four. The first order took the last saree and the second was refused. That is the bug from the story and it cannot happen now because the check and the change are one statement.

### 6.4 Try These Changes Yourself

1. Add a tool that cancels a reservation and test it.
2. Add a test for a quantity of zero.
3. Run `python silk_server.py serve` through the MCP Inspector and call `find_saree` by hand.
4. Change the lifespan to use a database file and check that stock survives a restart.

---

## 7. Common Mistakes

These mistakes turn a demo into an outage. Each one has a simple fix from this lesson.

### 7.1 Mistakes Teams Make

- **Opening a new connection in every tool call.** It is slow and can run out of connections. Open once in the lifespan.
- **Reading and writing data in two separate steps.** Two calls slip into the gap. Use one conditional update.
- **Testing only functions and never the protocol.** Broken schemas and error results go unseen. Test through a client.
- **Leaving inputs unlimited.** A typing slip of 500 goes straight through. Put limits in the type.
- **Raising plain exceptions for expected failures.** The model only sees a generic error. Raise ToolError with a clear reason.
- **Building twenty tools before one works well.** The model gets confused by vague overlapping tools. Start with a few sharp ones.

> **Golden Rule**
> 
> Test every server through a real client in the same process. It catches schema and error problems that function tests miss.

---

## 8. Interview Questions

These questions check whether you can build a dependable server.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a lifespan for? | Setting up shared resources at start and closing them at stop. |
| How does a tool reach shared setup? | Through the context object. |
| How do you stop two orders taking one item? | Check and change in one atomic step. |
| How should you test a server? | With a client in the same process. |
| What does ToolError do? | Sends your message to the model as an error result. Other exceptions only send a generic error. |
| What is the MCP Inspector? | A developer tool for trying a server by hand. |
| Where does a tool's description come from in the Python SDK? | From the function's docstring. |
| How does the client get structured output? | Return a Pydantic model and the SDK sends structured content with a text copy. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Plan tools and resources and prompts first.
- Share setup through a lifespan.
- Make changes atomic and limit inputs.
- Test over the protocol and include failures.
- Choose the transport last.
- Docstrings and type hints become what the model sees.
- Use ToolError for expected failures so the model gets the reason.

### 9.2 What Comes Next

A server needs something to use it. The next lesson **Connecting an Agent to an MCP Server** joins a model loop to this kind of server.

