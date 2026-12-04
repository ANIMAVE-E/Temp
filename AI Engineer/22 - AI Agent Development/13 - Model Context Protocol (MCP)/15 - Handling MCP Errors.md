# Handling MCP Errors

*AI Engineer › AI Agent Development › Model Context Protocol (MCP)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-handling-mcp-errors

Things go wrong in three different places when an agent calls an MCP server. A tool can fail while doing its work. The request itself can be wrong. The connection can drop before any reply arrives. These look different on the wire and each needs a different response. **Handling MCP errors** means telling them apart. Some errors should go to the model so it can try again. Others should go to a log for a developer. Some mean you should wait and retry. The worst outcome is turning a failure into an empty answer that the model reads as a fact.

![A call can fail in three ways. A tool error is a result with is_error that the model can fix. A protocol error is a JSON-RPC code and the caller must be fixed. A transport failure gives no reply at all so retry later](../images/aad-handling-mcp-errors/overview.png)

*Three kinds of failure and three different responses.*

This lesson covers each kind of failure and the common error codes. It also covers what a client should do with each. A Python example then triggers each failure from a real server and classifies it.

---

## 1. Understanding MCP Errors

These words describe how things fail.

- **Tool error:** A normal result marked is_error with a message for the model.
- **Protocol error:** A JSON-RPC error reply with a numeric code.
- **Transport failure:** A dropped connection or timeout with no reply.
- **Error code:** A number that names a protocol error such as -32602.
- **Crash:** An unexpected exception inside a server.
- **Silent failure:** An error hidden so that it looks like an empty result.

> 💡 **Think of It Like This**
> 
> Think of a chemist in Chapra phoning a wholesaler. Sometimes the wholesaler says we do not carry that name and try the full name. On other days the clerk says your order form is wrong. Once in a while the line is simply dead.
> 
> A sensible chemist reacts differently to each. He fixes the name or fixes his form or calls back later. He never tells a customer that the medicine does not exist because the phone was dead.
> 
> **The wrong name is a tool error and the wrong form is a protocol error. The dead line is a transport failure. Telling the customer it does not exist is a silent failure.**

---

## 2. A Real Story: Out of Stock That Was Really Offline

Chapra in Bihar has many family run medical shops. Customers often phone or message to check stock before they travel.

### 2.1 The Setup

A pharmacy chain in Chapra answered stock questions with an agent connected to an MCP server. Owner Sanjay Prasad wanted customers to get an answer at any hour. Developer Anamika Rai wrapped every call in one try block that returned an empty list on any failure.

### 2.2 What Went Wrong

The server went down for three hours one evening. Every call failed and every failure became an empty list. The model read that as nothing found and told customers the medicine was out of stock.

Regular customers on blood pressure tablets went to other shops. Some did not come back. A crash report also showed a supplier password in the logs because the raw exception had been saved.

![The supplier server goes down. Its client catches the failure and returns empty. So the model says out of stock and customers go to another shop](../images/aad-handling-mcp-errors/offline.png)

*An outage became a false fact about stock.*

### 2.3 Telling Failures Apart

Anamika replaced the one catch with handling for each kind.

> 💡 **Step by Step**
> 
> - Tool errors went to the model so it could try a better name.
> - Transport failures were retried with growing waits.
> - If retries failed the agent said the system was down and gave a phone number.
> - Protocol errors went to a developer log and an alert.
> - Crash details stayed on the server and only a short message left it.

---

## 3. Sorting Failures

Each kind has its own shape and its own response.

| Kind | What You Receive | Who Should Act |
|---|---|---|
| Tool error | A result with is_error set | The model |
| Protocol error | A JSON-RPC error with a code | The developer |
| Transport failure | An exception and no reply | Client retry code |

With the Python SDK raising ToolError sends your message to the model. Any other exception in a tool counts as a crash and only a short generic message goes out. This keeps secrets inside the server.

---

## 4. Common Error Codes

MCP uses the standard JSON-RPC codes and adds a few of its own.

| Code | Meaning |
|---|---|
| -32700 | The message was not valid JSON |
| -32600 | The request was not valid |
| -32601 | The method does not exist |
| -32602 | The parameters were invalid or a resource was not found |
| -32603 | An internal server error |
| -32022 | The protocol version is not supported |
| -32000 to -32099 | Reserved for implementations. The Python SDK uses -32000 for a closed connection and -32001 for a timeout on the client side |

Over HTTP you may also see status codes such as 401 for a missing token and 403 for a missing scope and 421 for an unknown Host. Codes in the -32000 band are a trap. In the Python SDK a timeout arrives as an `MCPError` with code -32001 even though nothing is wrong with the request. Sort it with transport failures and not with protocol errors.

> **Golden Rule**
> 
> Never turn a failure into an empty answer. Out of stock and server down must look different to the model and the user.

---

## 5. What a Client Should Do

Decide in advance what happens for each kind.

![A failure is checked by kind. Tool errors go to the model. Protocol errors are logged and the code is fixed. Transport failures are retried with backoff and then the user is told it is down](../images/aad-handling-mcp-errors/client-steps.png)

*Each path ends somewhere honest.*

- **Pass tool errors on:** The model can correct its input.
- **Retry only transport failures:** Use the backoff from **Handling Agent Failures**.
- **Set timeouts:** A hung server should fail in seconds and not minutes.
- **Reconnect:** A dropped connection may need a new client.
- **Tell the truth:** Say the system is down and offer another way.
- **Keep secrets out:** Log error types and not raw messages from crashes.

### 5.1 A Retry Rule in Code

Retrying only makes sense when the same request might work a second later. This small rule keeps that decision in one place. It retries transport failures up to three times with growing waits and never retries a tool error or a protocol error.

```python
import asyncio
import random

TRANSPORT_CODES = {-32000, -32001}


class Unavailable(Exception):
    pass


def is_transport(error):
    code = getattr(error, "code", None)
    return code in TRANSPORT_CODES or isinstance(error, (OSError, TimeoutError))


async def with_retry(call, attempts=3):
    for attempt in range(1, attempts + 1):
        try:
            return await call()
        except Exception as error:
            if not is_transport(error) or attempt == attempts:
                raise
            wait = 0.1 * 2 ** attempt + random.uniform(0, 0.1)
            print(f"attempt {attempt} failed with {type(error).__name__}  waiting {wait:.1f}s")
            await asyncio.sleep(wait)


async def main():
    tries = {"n": 0}

    async def flaky():
        tries["n"] += 1
        if tries["n"] < 3:
            raise ConnectionError("server not reachable")
        return "Paracetamol 500 has 86 strips"

    print(await with_retry(flaky))


asyncio.run(main())
```

Run it and you will see two failed attempts and then the answer. The exact waits differ on each run because of the small random part which stops many clients retrying at the same moment. If all three attempts fail the error is raised and the agent should tell the user the system is down.

---

## 6. Trigger Each Failure in Python

This example builds a real server and triggers every kind of failure. One function classifies what comes back. A slow tool hits a one second timeout. The last call goes to a port with nothing listening.

### 6.1 The Full Code

The code needs Python 3.11 or newer because it uses the built in exception groups. Install the SDK with `pip install "mcp==2.3.0"`.

```python
import asyncio
import logging

from mcp import Client, MCPError
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ResourceNotFoundError, ToolError

logging.disable(logging.CRITICAL)
server = MCPServer("chapra-pharmacy", version="1.0")


@server.tool()
def medicine_stock(name: str) -> str:
    """Strips of a medicine in stock."""
    if name != "Paracetamol 500":
        raise ToolError(f"{name} is not in the list. Try the full name with strength.")
    return "Paracetamol 500 has 86 strips"


@server.tool()
def supplier_price(name: str) -> str:
    """Latest price from the wholesale supplier."""
    raise ConnectionError("password=hunter2 refused by 10.0.0.7")


@server.tool()
async def wholesaler_stock(name: str) -> str:
    """Stock at the wholesaler's warehouse. This call is slow."""
    await asyncio.sleep(5)
    return f"{name} has 400 strips at the wholesaler"


@server.resource("pharmacy://batch/{batch}")
def batch_card(batch: str) -> str:
    """Expiry details for one batch."""
    raise ResourceNotFoundError(f"No batch {batch}")


TRANSPORT_CODES = {-32000, -32001}


def root_cause(error):
    while isinstance(error, BaseExceptionGroup):
        error = error.exceptions[0]
    return error


async def classify(label, call):
    try:
        result = await call()
    except MCPError as e:
        kind = "transport failure" if e.code in TRANSPORT_CODES else "protocol error"
        print(f"{label:<22} {kind} {e.code}  {e.message}")
        return
    except Exception as e:
        print(f"{label:<22} transport failure  {type(root_cause(e)).__name__}")
        return
    if getattr(result, "is_error", False):
        print(f"{label:<22} tool error  {result.content[0].text.splitlines()[0]}")
    else:
        print(f"{label:<22} ok  {result.content[0].text}")


async def main():
    async with Client(server) as c:
        await classify("good call", lambda: c.call_tool("medicine_stock", {"name": "Paracetamol 500"}))
        await classify("expected failure", lambda: c.call_tool("medicine_stock", {"name": "Crocin"}))
        await classify("crash inside a tool", lambda: c.call_tool("supplier_price", {"name": "Crocin"}))
        await classify("missing argument", lambda: c.call_tool("medicine_stock", {}))
        await classify("missing resource", lambda: c.read_resource("pharmacy://batch/B-9"))
        await classify("unknown prompt", lambda: c.get_prompt("no_such_prompt", {}))
        await classify("slow tool timed out", lambda: c.call_tool("wholesaler_stock", {"name": "Crocin"},
                                                               read_timeout_seconds=1))

    async def unreachable():
        async with Client("http://127.0.0.1:9/mcp") as c2:
            return await c2.list_tools()

    await classify("server not reachable", unreachable)


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as mcp_errors.py and run `python mcp_errors.py`.

```text
good call              ok  Paracetamol 500 has 86 strips
expected failure       tool error  Error executing tool medicine_stock: Crocin is not in the list. Try the full name with strength.
crash inside a tool    tool error  Error executing tool supplier_price
missing argument       tool error  Error executing tool medicine_stock: 1 validation error for medicine_stockArguments
missing resource       protocol error -32602  No batch B-9
unknown prompt         protocol error -32603  Internal server error
slow tool timed out    transport failure -32001  Timed out after 1s waiting for 'tools/call'
server not reachable   transport failure  ConnectError
```

### 6.3 How the Code Works

1. **ToolError.** An expected failure with a message for the model.
2. **ConnectionError in supplier_price.** An unexpected crash holding a password.
3. **wholesaler_stock and read_timeout_seconds.** A slow tool and a client that gives up after one second.
4. **ResourceNotFoundError.** A protocol error for a missing resource.
5. **TRANSPORT_CODES.** The SDK codes for a closed connection and a timeout which belong with transport failures.
6. **root_cause.** The client wraps a dead connection in exception groups. This digs out the real error such as ConnectError.
7. **classify.** Sorts each outcome into ok or tool error or protocol error or transport failure.
8. **unreachable.** Connects to a port with nothing behind it.

Look at the crash line. The exception held a password but the client saw only a short generic message. The missing argument came back as a tool error so the model can fix its input. The unknown prompt shows that codes vary. The specification suggests -32602 for it but this SDK sends -32603 so do not build logic on one exact code. The timeout arrived as an MCPError with code -32001 and the classifier sorted it as a transport failure. Then look at the last line. A dead server raised an exception and returned no result at all. Treat that very differently from a tool that says the medicine is unknown.

### 6.4 Try These Changes Yourself

1. Wrap the unreachable call in with_retry from section 5.1.
2. Make supplier_price raise ToolError and see the message reach the client.
3. Raise the timeout to 10 seconds and see the slow tool succeed.
4. Add a reply for users when the transport fails.

---

## 7. Common Mistakes

Error handling is where agents quietly lie. The Chapra pharmacy made the first and the last.

### 7.1 Mistakes Teams Make

- **Catching every failure and returning nothing.** The model reads an outage as a fact.
- **Retrying tool errors that need a different input.** The same bad input fails the same way every time.
- **Hiding tool errors from the model.** It cannot correct a name it never hears was wrong.
- **Showing raw exceptions to users or models.** They leak internals and confuse readers.
- **Having no timeouts on calls.** One hung server freezes the whole agent.
- **Treating a timeout code as a protocol error.** A developer gets paged for a network blip and no retry happens.
- **Saving secrets in crash logs.** Logs are read by many people and kept for a long time.

> **Golden Rule**
> 
> Keep crash details on the server. Send out only what the caller can act on.

---

## 8. Interview Questions

These questions check whether you can handle MCP failures.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What are the three kinds of failure? | Tool errors and protocol errors and transport failures. |
| Who should see a tool error? | The model so it can correct itself. |
| What should happen on a transport failure? | Retry with backoff and then tell the user. |
| What does -32602 mean? | Invalid parameters or a missing resource. |
| Why hide crash details? | They can hold secrets and the caller cannot act on them. |
| What is a silent failure? | An error disguised as an empty result. |
| How does a timeout appear in the Python SDK? | As an MCPError with code -32001 which should be treated as a transport failure. |
| Why add randomness to retry waits? | So many clients do not retry at the same moment and overload the server again. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Tell tool and protocol and transport failures apart.
- Give tool errors to the model.
- Retry only transport failures.
- Never turn a failure into an empty answer.
- Keep crash details on the server.

### 9.2 What Comes Next

Errors are one boundary. The next lesson **MCP Permissions and Trust Boundaries** covers who may do what across a whole system.

