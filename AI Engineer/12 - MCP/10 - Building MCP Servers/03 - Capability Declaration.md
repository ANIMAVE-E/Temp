# Capability Declaration

*AI Engineer › MCP › Building MCP Servers* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/capability-declaration

The previous lesson covered server initialization. This lesson covers capability declaration. It looks at exactly how a server tells connecting clients what it supports and how the Python SDK builds that declaration for you.

![A server declaring tools resources and prompts letting a client know what to expect](../images/capability-declaration/1785828834256-159361977.png)

*Capability declaration is a server stating which features it supports.*

---

## 1. Introduction

### 1.1 What is it?

Capability declaration is the capabilities object a server sends back when a client connects. It lists which feature groups the server offers such as tools, resources, prompts, logging and completions. Each entry can carry sub flags such as listChanged for tools or subscribe for resources.

### 1.2 Why does it exist?

Declaration exists so a client knows upfront what it may ask for. Module 2 introduced capabilities as an idea. Here you see it from the server implementation side. A client should not send tools/call to a server that never declared tools and a server should not advertise features it cannot serve.

### 1.3 Why should you learn it?

Getting the declaration right is what makes a server safe to plug into any host. A missing entry hides a feature the server really has. A false entry makes a client fail the moment it tries the feature. You also need to know which entries your SDK adds for you so you are not surprised by what clients see.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A restaurant menu should only list dishes the kitchen can actually prepare never something aspirational that is not genuinely available. A server's capability declaration needs this same honesty about what it truly supports.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A server declaring resource support it has not actually implemented would cause a client to fail unexpectedly the moment it tries to use that falsely advertised feature.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Accurate declaration is what makes the capability negotiation process covered back in Module 2 and Module 3 actually trustworthy and useful.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| capabilities | The object in the server's connect response that lists supported feature groups |
| tools / resources / prompts | The three server primitives a client checks before calling the matching methods |
| listChanged | A sub flag meaning the server can notify the client when that list changes |
| subscribe | A resources sub flag meaning clients can subscribe to updates of one resource |
| logging / completions | Optional groups for log messages and argument autocompletion |
| Handler based declaration | The SDK declares a group when a handler for its list method is installed |

### 3.2 Fundamental principles

Declaring only what is truly implemented is accurate while declaring a feature never actually built is a false declaration that will eventually cause problems.

![Declaring only what is truly implemented as accurate compared with declaring a feature never actually built as false](../images/capability-declaration/1785828836135-968776414.png)

*This distinction is exactly what makes capability declaration trustworthy or if done carelessly a source of confusing failures for connecting clients.*

### 3.3 Important components

- Accurate declaration which is the core requirement for trustworthy capabilities.
- Handler based declaration which is how the Python SDK decides what to put in the capabilities object.
- Sub flags such as listChanged and subscribe which promise extra behaviour and must only be set when the server really sends those notifications.
- The negotiation that uses the declaration so client and server agree on what is safe to use.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A client connects and sends its request to start the session. In the classic handshake this is initialize.
> - The server builds its capabilities object from the handlers it has installed.
> - It returns the capabilities together with its name, version and the agreed protocol version.
> - The client stores the declaration.
> - The client and the host above it only call methods for groups that were declared.

### 4.2 Internal processing

The Python SDK builds the declaration from the request handlers that exist. With the low level Server a group is declared only when you pass its handler. Pass on_list_tools and tools is declared. Leave out the prompt handlers and prompts is absent. MCPServer is different. It always installs the tool, resource and prompt handlers so it declares all three groups even if you never used @mcp.prompt(). A client then simply gets an empty list.

![FastMCP detecting which decorators are actually used declaring capabilities automatically](../images/capability-declaration/1785828837797-10851958.png)

*The SDK reads the installed handlers to build the capabilities object.*

### 4.3 Data flow

The declaration is what feeds the capability negotiation covered in Module 2. The client declares its own side too, for example roots or sampling, and each party only uses features the other one declared.

![A client and server negotiating capabilities](../images/capability-declaration/1785828839473-500133929.png)

*Negotiation only works when both sides declare honestly.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In the classic handshake the declaration travels in the initialize response before any real work begins. In the 2026-07-28 protocol revision a client can instead fetch it with a server/discover request. Either way the client learns the server's capabilities before it calls a tool or reads a resource.

![A host connecting through a client to a server capability declaration sent during initialize](../images/capability-declaration/1785828841010-923966101.png)

*Where the capability declaration sits in the connection sequence.*

### 5.2 Component interaction

- The next lesson covers resource registration and shows how to actually add resources to a server.
- This connects to capabilities in Module 2 and capability negotiation in Module 3 which this lesson implements on the server side.
- It also connects to protocol versioning in Module 4 since some sub flags behave differently across protocol versions.

### 5.3 Scalability considerations

Handler based declaration scales well because nobody maintains a separate list by hand. As long as your tools and resources are registered through the SDK the declaration stays in step with the code.

### 5.4 Where it fits in production

Every production server's declaration needs to accurately reflect what it genuinely implements since clients depend on this for safe predictable interoperability.

---

## 6. Examples

### 6.1 Beginner example

A server that uses only the high level MCPServer and one tool. The script connects with mode="legacy" to force the classic initialize handshake from Module 4 and prints what the server declared. Notice that resources and prompts are declared too even though none were registered.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("demo-server")


@mcp.tool()
def echo(text: str) -> str:
    """Echo back the given text."""
    return text


async def main():
    async with Client(mcp, mode="legacy") as client:
        caps = client.server_capabilities
        print("tools:", caps.tools)
        print("resources:", caps.resources)
        print("prompts:", caps.prompts)
        print("logging:", caps.logging)
        print("version:", client.protocol_version)
        listed = await client.list_prompts()
        print("prompts listed:", len(listed.prompts))


if __name__ == "__main__":
    asyncio.run(main())
```

Output:

```text
tools: list_changed=False
resources: subscribe=False list_changed=False
prompts: list_changed=False
logging: None
version: 2025-11-25
prompts listed: 0
```

### 6.2 Intermediate example

The same echo tool on the low level Server. Here you pass handlers yourself. Because only the tool handlers are passed the server declares tools and nothing else.

```python
import asyncio

from mcp import Client, types
from mcp.server.lowlevel import Server


async def list_tools(ctx, params):
    return types.ListToolsResult(
        tools=[
            types.Tool(
                name="echo",
                description="Echo back the given text.",
                input_schema={"type": "object", "properties": {"text": {"type": "string"}}, "required": ["text"]},
            )
        ]
    )


async def call_tool(ctx, params):
    return types.CallToolResult(content=[types.TextContent(type="text", text=params.arguments["text"])])


server = Server("lowlevel-demo", on_list_tools=list_tools, on_call_tool=call_tool)


async def main():
    async with Client(server, mode="legacy") as client:
        caps = client.server_capabilities
        print("tools:", caps.tools)
        print("resources:", caps.resources)
        print("prompts:", caps.prompts)
        result = await client.call_tool("echo", {"text": "namaste"})
        print(result.content[0].text)


if __name__ == "__main__":
    asyncio.run(main())
```

Output:

```text
tools: list_changed=False
resources: None
prompts: None
namaste
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team ships a tools only server on MCPServer. Their host shows an empty prompts menu for it which confuses users. They switch that server to the low level Server so it declares only tools. Another team keeps MCPServer and accepts the empty lists because the host hides empty groups.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete check you can keep in your test suite. It builds a billing server with one tool and one resource, connects in process and fails loudly if the declared capability groups ever change.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("billing-server")


@mcp.tool()
def invoice_total(amount: float, gst_percent: float = 18.0) -> float:
    """Return the invoice total in rupees including GST."""
    return round(amount * (1 + gst_percent / 100), 2)


@mcp.resource("billing://rates")
def rates() -> dict:
    """Current GST slabs in percent."""
    return {"standard": 18, "reduced": 5}


EXPECTED = {"tools", "resources", "prompts"}


async def declared_groups(server) -> set[str]:
    async with Client(server, mode="legacy") as client:
        caps = client.server_capabilities.model_dump(exclude_none=True)
        return {name for name in ("tools", "resources", "prompts", "logging", "completions") if name in caps}


async def main():
    groups = await declared_groups(mcp)
    print("declared:", sorted(groups))
    assert groups == EXPECTED, f"capabilities changed: {sorted(groups)}"
    print("capability check passed")


if __name__ == "__main__":
    asyncio.run(main())
```

Output:

```text
declared: ['prompts', 'resources', 'tools']
capability check passed
```

### 7.2 Code explanation

- MCPServer declares tools, resources and prompts every time because it registers all three handler pairs in its constructor. The low level Server in 6.2 declares a group only when its list handler is passed.
- Client(server, mode="legacy") forces the initialize handshake so you see the classic capabilities object.
- model_dump(exclude_none=True) drops groups that were not declared so the set holds only real entries.
- With the default mode the SDK first tries the newer server/discover request and the listChanged flags can differ because change notifications are delivered another way in that revision.
- prompts appears in the declared set even though no prompt was registered. A declared group can be empty and that is valid MCP.
- The assert turns any change in the declaration into a failing test so it gets reviewed like an API change.

### 7.3 Best coding practices

- Know which groups your SDK declares for you and check them with a test like the one above.
- Use the low level Server when you need an exact declaration such as tools only.
- Never set listChanged or subscribe to true unless the server really sends those notifications.
- Add a test that fails if the declared capabilities change unexpectedly.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP Python SDK where MCPServer declares tools, resources and prompts automatically and the low level Server declares groups from the handlers you pass. MCPServer was named FastMCP in version 1.
- The official TypeScript SDK where McpServer adds a capability when you first register that kind of item and the low level Server takes an explicit capabilities option.

### 8.2 Frameworks

Most frameworks derive the declaration from code instead of a hand written list. That removes drift between what is declared and what is implemented. It does not remove the need to know exactly what gets declared.

### 8.3 Tools

MCP Inspector shows the server's capabilities right after it connects. It is the quickest way to see whether a group or a sub flag is declared.

### 8.4 When to use each

Use MCPServer when declaring all three groups is fine which is most of the time. Use the low level Server or a test that checks the declaration when a host must see an exact set.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Accurate declaration lets clients interoperate safely and predictably with a server.
- Automatic declaration eliminates the risk of manual capability lists drifting out of sync with reality.

### 9.2 Drawbacks

- Manual declaration if used requires ongoing discipline to keep accurate.
- A false declaration even if unintentional can cause confusing failures for a connecting client.

### 9.3 Trade-offs

Automatic declaration trades exact control for less maintenance. With MCPServer you may advertise empty groups. With the low level Server you control the declaration but write more code.

### 9.4 Common mistakes

- Manually declaring a capability that has not actually been implemented causing a false declaration.
- Forgetting to update a manual declaration after adding or removing an actual capability.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice is to let the SDK derive the declaration from real handlers and then check it in tests or MCP Inspector before release.

### 10.2 Optimization techniques

Test that a server's declared capabilities exactly match what it genuinely implements as part of routine testing.

### 10.3 Performance recommendations

Capability declaration itself adds negligible overhead since it happens once during initialization rather than repeatedly.

---

## 11. Real Company Usage

### 11.1 MCP Inspector

The official MCP Inspector shows each server's declared capabilities and only enables the Tools, Resources and Prompts tabs that make sense. Developers use it to confirm their declaration before connecting a real host.

### 11.2 Official SDKs

Both the official Python and TypeScript SDKs derive capabilities from the handlers or items a server registers. This is the pattern almost every published MCP server relies on.

### 11.3 Claude Code

Claude Code connects to each configured server and uses what it declares and lists to decide which tools, prompts and resources to show. A server that declares and lists nothing simply adds nothing to the session.

### 11.4 Production architecture

A typical production server lets the SDK derive its capabilities and has one automated test that connects in process and asserts the expected capability groups and sub flags.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a server and verify its declared capabilities exactly match what it actually implements.

### 12.2 Step-by-step implementation

1. Build a server on MCPServer with only a tool defined.
2. Connect with Client in legacy mode and print the declared capabilities.
3. Rebuild the same tool on the low level Server and print the capabilities again.
4. Write a small test that asserts which groups each server declares.

### 12.3 Production-ready approach

A production-ready approach checks the declared capabilities in an automated test and reviews any change to them like an API change.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is turning on listChanged or subscribe without ever sending the matching notifications. Clients then wait for updates that never come and show stale lists.

### 13.2 Debugging techniques

When a client fails unexpectedly using a declared capability verify the server genuinely implements it correctly not just declares it.

### 13.3 Monitoring

Track any failures related to a declared but non-functional capability a strong signal of a declaration accuracy problem.

### 13.4 Logging

Log a server's full declared capability set at startup making it easy to audit and compare against expectations.

### 13.5 Security

Ensure capability declaration itself does not leak information about internal implementation details beyond what clients genuinely need.

### 13.6 Cost optimization

Accurate declaration avoids wasted client-side retries and error handling triggered by a falsely advertised capability.

---

## 14. Summary

### 14.1 Key takeaways

- Capability declaration tells a connecting client exactly what a server supports.
- The Python SDK builds it from installed handlers. MCPServer always declares tools, resources and prompts while the low level Server declares only the groups you pass handlers for.
- Sub flags such as listChanged and subscribe are promises and must match real behaviour.

### 14.2 Important points to remember

- A false declaration causes confusing failures the moment a client tries the advertised feature.
- Check the real declaration with MCP Inspector or a test instead of assuming.
- The next lesson covers resource registration and shows how to actually add resources to a server.

### 14.3 Quick revision

Capability declaration tells a connecting client exactly what a server supports. The SDK builds it from the handlers you install so learn what it declares and test it. The next lesson covers resource registration and shows how to actually add resources to a server.

