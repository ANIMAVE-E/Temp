# Capability Negotiation

*AI Engineer › MCP › MCP Architecture* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/capability-negotiation

The previous lesson covered multi-server architecture. This final lesson of the module returns to capability negotiation, first introduced in Module 2, and looks at it from a system design point of view across a whole multi-server host.

![A host with client A supporting resources and client B supporting tools only](../images/capability-negotiation/1785824641303-339339468.png)

*This diagram shows per-server capability negotiation across a multi-server host.*

---

## 1. Introduction

### 1.1 What is it?

Capability negotiation is how a client and a server agree on two things before real work starts: which protocol version they will speak and which optional features each side supports. At the system level it is how a host safely handles version differences and feature gaps across many servers that were built and deployed independently.

### 1.2 Why does it exist?

In a multi-server system different teams build and update servers at different times. Capability negotiation lets the host find out what each one can do at connection time instead of guessing.

### 1.3 Why should you learn it?

This closes out Module 3 by tying capability negotiation first covered at a message level in Module 2 to the full system design context this module has built up.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> An international power adapter safely handles many different plug and voltage standards from around the world letting devices work correctly regardless of which country they came from. Capability negotiation across a multi-server system works similarly letting a host safely interoperate with servers built to different capability levels.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A company's host application connects to a newly built server supporting the latest features alongside an older legacy server that only supports tools. Capability negotiation lets both connections work correctly at the same time without one breaking the other.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without system-wide capability negotiation a host managing many independently evolving servers would need to hardcode assumptions about every server's exact feature set an unmaintainable approach at scale.

---

## 3. Core Concepts

### 3.1 Key terminology

| Concept | Meaning |
|---|---|
| Protocol version | A date string such as 2025-11-25 that names one revision of the MCP specification |
| Server capabilities | Optional features the server offers, such as tools, resources, prompts, completions and logging, plus sub flags like listChanged and subscribe |
| Client capabilities | Optional features the client offers to the server, such as roots, sampling and elicitation |
| Per-server negotiation | Each client in the host negotiates separately with its own server |
| Graceful degradation | Disabling a feature cleanly when a server does not support it |

### 3.2 Fundamental principles

As MCP evolves and new capabilities get added across versions capability negotiation ensures older clients continue working safely against newer servers and vice versa.

The mechanics depend on the protocol revision. Up to 2025-11-25 negotiation happens once in the initialize request. The client sends the latest protocol version it supports and its own capabilities. The server replies with the same version if it supports it, or another version it does support, along with its capabilities. If the client cannot work with the version the server picked, it disconnects. The published handshake revisions are 2024-11-05, 2025-03-26, 2025-06-18 and 2025-11-25.

The 2026-07-28 revision removes the handshake. A client may call server/discover, which returns the list of versions the server supports and its capabilities, and then every request carries the chosen version and the client's capabilities inside its _meta field. A server that does not support the requested version answers with error -32022 and its supported list, and one that needs a client capability the request did not declare answers with -32021. The Python SDK 2.x tries discovery first and falls back to initialize when a server only knows the older revisions.

![MCP version 1 and version 2 with a new capability added and older clients still working safely](../images/capability-negotiation/1785801973887-968233658.png)

*This backward compatibility is exactly what makes capability negotiation essential as MCP and the many independent servers built on it continue to evolve over time.*

### 3.3 Important components

- Per-server negotiation covered in this lesson as how each connection is handled independently.
- Graceful degradation covered here as the safe fallback when a capability is missing.
- Version compatibility covered here as what lets the whole ecosystem evolve without breaking.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Each client in a multi-server host independently negotiates capabilities with its own connected server.
> - The host tracks each server's negotiated capability set separately.
> - When offering a feature to the AI model the host checks whether the specific server involved actually supports it.
> - If a server lacks a needed capability the host degrades gracefully disabling just that feature for that specific server.

### 4.2 Internal processing

In a multi-server host each client negotiates capabilities independently with its own server so client A might discover resource support while client B only discovers tool support.

![A host with client A negotiating with server A which supports resources and client B negotiating with server B which is tools only](../images/capability-negotiation/1785801975416-92709377.png)

*This per-server negotiation is exactly what lets a host safely work with a mixed fleet of servers each potentially supporting a different capability set.*

### 4.3 Data flow

When the host wants a resource feature but a server did not declare the resources capability, the host simply does not call resources/list on it and hides resource features for that connection. The rest of that server, such as its tools, keeps working.

![A host wanting a resource feature a server lacking support for it and the host disabling that feature gracefully](../images/capability-negotiation/1785801976897-101712820.png)

*This graceful degradation is exactly the safe behavior a well-architected multi-server host needs especially as servers evolve independently over time.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson completes Module 3 MCP Architecture having now covered host and server architecture client-server communication and the transport layer session and state management request-response flow multi-server architecture and finally capability negotiation at a system level.

![Module 3 complete covering host and server architecture client-server communication and transport session and state management and request flow multi-server and capability negotiation](../images/capability-negotiation/1785801978420-383219056.png)

*This full picture is exactly the system design foundation Module 4 MCP Communication Protocol builds on next going deeper into the JSON-RPC message format itself.*

### 5.2 Component interaction

- The next module MCP Communication Protocol covers JSON-RPC in complete technical depth.
- This connects directly back to capabilities covered in Module 2 that introduced the message-level exchange this lesson scales up to a full system.
- It also connects to protocol versioning covered in Module 4 examining how MCP itself evolves across versions.

### 5.3 Scalability considerations

Because every server announces its own features, a host can work with many independently maintained servers without a central registry of who supports what. Teams can upgrade their servers on their own schedule and the host adapts at the next connection.

### 5.4 Where it fits in production

Any production system with more than one server especially servers maintained by different teams or updated on different schedules relies on this system-wide capability negotiation to stay reliable.

---

## 6. Examples

### 6.1 Beginner example

The capabilities part of a server's reply is plain JSON. Here are two servers. The first offers tools, resources and prompts. The second is an older CI server that only offers tools, so the host should never ask it for resources or prompts.

```json
{"tools": {"listChanged": true},
 "resources": {"subscribe": true, "listChanged": true},
 "prompts": {"listChanged": true}}

{"tools": {}}
```

### 6.2 Intermediate example

Version negotiation can fail too. Suppose a host only supports 2025-06-18 and 2025-11-25, and connects to a server built for a newer revision only. On the handshake path the server answers initialize with a version the host does not know, and the host disconnects with a clear log line instead of sending requests the server may not understand. On the 2026-07-28 path the server returns error -32022 with its supported versions, and the host can pick a common one or report the mismatch.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A large company runs dozens of internal MCP servers owned by different teams. Some were written in 2025 and still speak only the handshake revisions. Newer ones speak 2026-07-28. The shared host negotiates with each one separately, shows resources only for servers that declare them, and logs every server's version and capabilities at startup so the platform team can see which servers need upgrading.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable host that checks each server's capabilities before using a feature. The wiki server is built with MCPServer and has a tool and a resource. The legacy CI server is built with the low level Server class and only registers tool handlers, so it declares only tools. The last call forces the older initialize handshake to show the version that path negotiates.

```python
import asyncio

from mcp import Client, types
from mcp.server.lowlevel import Server
from mcp.server.mcpserver import MCPServer

wiki = MCPServer("wiki")


@wiki.tool()
def search_wiki(query: str) -> str:
    """Search the team wiki."""
    return f"2 pages about {query}"


@wiki.resource("wiki://pages/onboarding")
def onboarding() -> str:
    """The onboarding guide."""
    return "Day 1: get laptop. Day 2: set up VPN."


async def list_tools(ctx, params) -> types.ListToolsResult:
    return types.ListToolsResult(tools=[types.Tool(
        name="restart_build",
        description="Restart a CI build.",
        input_schema={"type": "object", "properties": {"build_id": {"type": "string"}}},
    )])


async def call_tool(ctx, params) -> types.CallToolResult:
    build_id = params.arguments["build_id"]
    return types.CallToolResult(content=[types.TextContent(type="text", text=f"build {build_id} restarted")])


legacy_ci = Server("legacy-ci", on_list_tools=list_tools, on_call_tool=call_tool)


async def describe(name: str, server, mode: str = "auto") -> None:
    async with Client(server, mode=mode) as client:
        caps = client.server_capabilities
        print(f"{name} ({mode}): version {client.protocol_version}")
        print(f"  tools={caps.tools is not None} resources={caps.resources is not None} prompts={caps.prompts is not None}")
        if caps.resources is not None:
            listing = await client.list_resources()
            print("  resources:", [str(r.uri) for r in listing.resources])
        else:
            print("  resources: skipped, server did not declare them")


async def main() -> None:
    await describe("wiki", wiki)
    await describe("legacy-ci", legacy_ci)
    await describe("legacy-ci", legacy_ci, mode="legacy")


asyncio.run(main())
```

```text
wiki (auto): version 2026-07-28
  tools=True resources=True prompts=True
  resources: ['wiki://pages/onboarding']
legacy-ci (auto): version 2026-07-28
  tools=True resources=False prompts=False
  resources: skipped, server did not declare them
legacy-ci (legacy): version 2025-11-25
  tools=True resources=False prompts=False
  resources: skipped, server did not declare them
```

### 7.2 Code explanation

- client.server_capabilities holds what the server declared and client.protocol_version holds the agreed revision. The SDK fills both during connection.
- A capability that is None was not declared, so the host skips that feature for this server only. That is graceful degradation in one if statement.
- MCPServer declares tools, resources and prompts even when you register none of some kind. A declared capability means the server supports those methods, not that its lists are non empty.
- mode="legacy" forces the initialize handshake, which negotiates 2025-11-25 here. The default auto mode uses the newest revision both sides support.

### 7.3 Best coding practices

- Track capability sets per server never assuming all connected servers support the same features.
- Always provide a graceful fallback behavior when a specific server lacks a needed capability.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP SDKs, which negotiate the version and store the capabilities of each connection automatically. In the Python SDK 2.x they are on client.server_capabilities and client.protocol_version.
- Host frameworks such as the langchain-mcp-adapters package, which build on one SDK session per server and so inherit per server capabilities.

### 8.2 Frameworks

Hosts such as VS Code and Claude Code read each server's capabilities and only show features, like resource pickers or prompt commands, for servers that declare them.

### 8.3 Tools

MCP Inspector shows the negotiated protocol version and each server's declared capabilities right after it connects, which is the quickest way to check what a server really offers.

### 8.4 When to use each

Track capabilities explicitly per server whenever a host connects to more than one server since assuming uniform support across all of them is rarely safe.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Lets a multi-server system safely handle servers built and updated independently.
- Enables graceful degradation instead of hard failures when a specific server lacks a feature.

### 9.2 Drawbacks

- Tracking per-server capabilities adds bookkeeping complexity as the number of connected servers grows.
- Inconsistent capability sets across servers can make the overall user experience feel uneven.

### 9.3 Trade-offs

System-wide capability negotiation trades some added tracking complexity for the ability to safely support a diverse independently evolving fleet of servers.

### 9.4 Common mistakes

- Assuming every connected server supports the same capability set causing failures against servers that do not.
- Failing hard instead of degrading gracefully when a specific server lacks a needed feature.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice tracks capabilities independently per server connection in any system managing more than one MCP server.

### 10.2 Optimization techniques

Cache each server's negotiated capabilities for the life of the connection avoiding repeated capability checks.

### 10.3 Performance recommendations

Negotiate capabilities for multiple servers concurrently at startup rather than sequentially reducing overall host initialization time.

---

## 11. Real Company Usage

### 11.1 Google

Gemini CLI connects to each configured server separately, so a server that offers only tools simply contributes tools while others can also contribute prompts.

### 11.2 OpenAI

The OpenAI Agents SDK mainly uses the tools capability of the servers it connects to, which shows that a host can choose to use only a subset of what servers declare.

### 11.3 Meta

Meta has not published details of its MCP systems. Any company with many teams owning servers faces the mixed version fleet this lesson describes.

### 11.4 Netflix

Netflix has not published MCP specific details. Independent release schedules across teams are exactly where per server negotiation matters.

### 11.5 Amazon

AWS publishes many separate MCP servers that are released independently, so a host using several of them meets different server versions in practice.

### 11.6 Microsoft

VS Code shows MCP prompts as slash commands and resources in its context picker only for servers that declare those capabilities.

### 11.7 Production architecture

A typical production system tracks capabilities independently for every connected server degrading gracefully wherever a specific server lacks a needed feature.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a multi-server host that tracks capabilities independently per server and degrades gracefully for one lacking a feature.

### 12.2 Step-by-step implementation

1. Build one server supporting resources and another that only supports tools.
2. Connect a host to both and track each server's negotiated capabilities independently.
3. Attempt to use a resource-related feature against both servers.
4. Confirm the host uses the feature normally against the capable server and degrades gracefully against the other.

### 12.3 Production-ready approach

A production-ready approach never assumes uniform capability support across a multi-server fleet always checking and degrading gracefully per server.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a host offering a feature globally instead of per server causing failures against any server that does not actually support it.

### 13.2 Debugging techniques

When a feature works against one server but fails against another check whether capability negotiation was actually tracked per server correctly.

### 13.3 Monitoring

Track capability coverage across your fleet of connected servers useful for planning which servers need upgrading to support newer features.

### 13.4 Logging

Log each server's negotiated capabilities at connection time making capability-related debugging straightforward.

### 13.5 Security

Treat declared capabilities as information, not proof. A server can declare a feature and still behave badly, so validate inputs and outputs for anything security sensitive. Also only declare client capabilities such as sampling or elicitation that your host really implements, because the server will rely on them.

### 13.6 Cost optimization

Avoid unnecessary requests against servers that have already declared they do not support a given feature.

---

## 14. Summary

### 14.1 Key takeaways

- At a system level capability negotiation happens independently per connected server.
- Graceful degradation lets a host handle servers with differing capability sets without hard failures.
- Version compatibility supported by capability negotiation lets MCP and its ecosystem of servers evolve safely over time.

### 14.2 Important points to remember

- Never assume all connected servers support the same capability set.
- This completes Module 3 MCP Architecture covering host server communication transport session state request flow multi-server and capability negotiation.
- The next module MCP Communication Protocol covers JSON-RPC in complete technical depth.

### 14.3 Quick revision

At a system level capability negotiation happens independently per connected server letting a host gracefully handle a fleet of servers with differing feature sets. This completes Module 3 MCP Architecture. The next module MCP Communication Protocol covers JSON-RPC in complete technical depth.

