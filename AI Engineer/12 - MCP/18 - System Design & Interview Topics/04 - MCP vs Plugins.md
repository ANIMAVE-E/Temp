# MCP vs Plugins

*AI Engineer › MCP › System Design & Interview Topics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/mcp-vs-plugins

The previous lesson compared MCP against REST APIs. This lesson compares it against a different kind of alternative: proprietary plugin systems. The best known example is ChatGPT plugins which OpenAI launched in March 2023 and shut down in April 2024 before MCP existed.

![An MCP server working with any MCP client versus a proprietary plugin locked to one specific chat platform](../images/mcp-vs-plugins/1785840246398-889888929.png)

*Both reach the same backend system but only one of the two paths is reusable across platforms.*

---

## 1. Introduction

### 1.1 What is it?

MCP is an open protocol for connecting AI clients to tools and data that does not belong to any one AI product. A plugin system by contrast is an integration format built by one company for its own AI product. ChatGPT plugins are the classic case. Each plugin was an ai-plugin.json manifest plus an OpenAPI spec and it worked only inside ChatGPT.

### 1.2 Why does it exist?

This comparison exists because plugin systems came first and MCP was created partly to solve the problems they exposed. Every platform needed its own integration format which forced developers to rebuild the same integration many times. Anthropic released MCP in November 2024 as an open standard so one server could work with any client.

### 1.3 Why should you learn it?

Understanding this comparison explains why MCP adoption spread so quickly once OpenAI Google and Microsoft added support during 2025. It also matters for interviews since explaining the lock in problem that plugins created shows you understand why standardization matters. Note one source of confusion too. The word plugin is still used today, for example Claude Code plugins, but many of these modern plugins are just packages that bundle MCP servers with other settings.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **A company builds the same integration twice**
> 
> A company built a plugin for one chat platform to expose its product search. When a second AI platform launched its own plugin format the same integration had to be rebuilt from scratch to match a different manifest format and a different auth flow despite doing exactly the same thing.

### 2.2 Business problem

> 💡 **Plugin fragmentation multiplies integration cost**
> 
> Every proprietary plugin format is its own one-off integration. A company supporting five AI platforms with five plugin formats pays for five integrations instead of one purely because there was no shared standard.

### 2.3 Why this concept is needed

> 💡 **A shared protocol removes the multiplication**
> 
> MCP exists so that building one server once means every MCP-compatible client current and future can use it. This is the same lesson the web learned with HTTP and REST applied to AI tool calling.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | MCP | Plugin system |
|---|---|---|
| Governance | Open specification. In December 2025 Anthropic donated MCP to the Agentic AI Foundation under the Linux Foundation | Owned and controlled by one company |
| Portability | One server works with any MCP client | One plugin works with one platform only |
| Description format | Standard tool resource and prompt schemas returned by the server at runtime | A platform specific manifest such as ai-plugin.json plus an OpenAPI spec |
| Auth model | Common patterns like OAuth reused across servers | Often a bespoke auth flow per platform |
| Longevity | Survives as long as the standard is supported broadly | Tied to one platform. ChatGPT plugins were retired about a year after launch |
| Where the code runs | Locally over stdio or remotely over Streamable HTTP | Usually a remote web API called by the platform |

### 3.2 Fundamental principles

MCP treats the client and server as independent parties that agree on a shared protocol. Plugin systems treat the platform as the center of the world with every plugin written specifically to that platform rules.

### 3.3 Important components

- MCP: an open specification multiple independent SDKs many compatible clients
- Plugin systems: a single vendor manifest format a single supported client vendor-controlled review and distribution

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Building the same capability both ways**
> 
> - Plugin path: read one platform proprietary manifest spec
> - Plugin path: implement auth exactly as that platform requires
> - Plugin path: submit for that platform review process
> - MCP path: implement one MCP server against the open specification
> - MCP path: any MCP-compatible client can now connect without a platform-specific review step

### 4.2 Internal processing

Internally a ChatGPT plugin call was an HTTP request that the platform made to the plugin's API following the OpenAPI spec named in its manifest. Only ChatGPT knew how to read that manifest and decide when to call the API. An MCP tool call follows the same JSON-RPC based flow covered in the MCP Communication Protocol module whichever client is making the call.

### 4.3 Data flow

![One MCP server reused across three different clients next to one plugin that only works with its own single platform](../images/mcp-vs-plugins/1785840248933-157986093.png)

*Reuse across clients is the direct practical benefit of building on an open protocol.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

![An MCP server connecting to Claude Desktop VS Code and a custom agent next to a plugin limited to a single chat platform](../images/mcp-vs-plugins/1785840254220-325361242.png)

### 5.2 Component interaction

In an MCP setup the server does not need to know which client is calling it. Every client lists tools and calls them the same way. In a plugin setup the plugin is written against one platform's manifest rules, auth options and review process so those assumptions are baked in.

### 5.3 Scalability considerations

Scaling a plugin means scaling for one platform traffic pattern. Scaling an MCP server means planning for traffic from any number of different clients at once that is the exact problem covered in the upcoming How to Scale MCP Servers lesson.

### 5.4 Where it fits in production

![Building a plugin locks you into rewriting from scratch for a new platform while building an MCP server lets you reuse it when a new platform appears](../images/mcp-vs-plugins/1785840251637-570170921.png)

*This lock-in difference is the single biggest reason companies moved away from proprietary plugin formats.*

---

## 6. Examples

### 6.1 Beginner example

A simple product search capability built as a ChatGPT plugin needed an ai-plugin.json manifest, an OpenAPI spec and a hosted API that only ChatGPT would call. The same search as an MCP tool is one decorated function that Claude Desktop, VS Code, Cursor and ChatGPT can all use.

### 6.2 Intermediate example

A company supporting two chat platforms with two separate plugins each with its own auth flow versus one MCP server both platforms clients can connect to once they support MCP.

### 6.3 Real-world production example

> 💡 **Migrating from a legacy plugin to MCP**
> 
> When OpenAI retired ChatGPT plugins in April 2024 developers had to move to GPTs with Actions which reused the OpenAPI spec but in a new format. Many of the same companies now publish MCP servers instead. In October 2025 OpenAI launched its Apps SDK for ChatGPT built on MCP so an MCP server can now serve ChatGPT and other MCP clients from one code base.

---

## 7. Code Implementation

### 7.1 Complete implementation

The example below shows both shapes. The manifest uses the real field names from the retired ChatGPT ai-plugin.json format. The MCP side is a real MCP Python SDK 2.x server that three different hosts connect to. Here all three use the SDK's in process Client to stand in for those hosts.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

CATALOG = ["Cotton kurta", "Steel tiffin box", "Cricket bat", "Cotton bedsheet"]


def search_catalog(query: str) -> list[str]:
    return [item for item in CATALOG if query.lower() in item.lower()]


chatgpt_plugin_manifest = {
    "schema_version": "v1",
    "name_for_human": "Shop Search",
    "name_for_model": "shop_search",
    "description_for_human": "Find products in our shop.",
    "description_for_model": "Search the shop catalog by keyword.",
    "auth": {"type": "none"},
    "api": {"type": "openapi", "url": "https://shop.example.com/openapi.yaml"},
    "logo_url": "https://shop.example.com/logo.png",
    "contact_email": "dev@shop.example.com",
    "legal_info_url": "https://shop.example.com/legal",
}

server = MCPServer("shop")


@server.tool()
def product_search(query: str) -> list[str]:
    """Search the shop catalog by keyword."""
    return search_catalog(query)


async def use_from(host_name: str):
    async with Client(server) as client:
        tools = await client.list_tools()
        result = await client.call_tool("product_search", {"query": "cotton"})
        print(f"{host_name}: tools={[t.name for t in tools.tools]} result={result.structured_content}")


async def main():
    print("Plugin manifest fields:", sorted(chatgpt_plugin_manifest))
    for host in ["Claude Desktop", "VS Code", "custom agent"]:
        await use_from(host)


asyncio.run(main())

```

Running the file prints this output.

```text
Plugin manifest fields: ['api', 'auth', 'contact_email', 'description_for_human', 'description_for_model', 'legal_info_url', 'logo_url', 'name_for_human', 'name_for_model', 'schema_version']
Claude Desktop: tools=['product_search'] result={'result': ['Cotton kurta', 'Cotton bedsheet']}
VS Code: tools=['product_search'] result={'result': ['Cotton kurta', 'Cotton bedsheet']}
custom agent: tools=['product_search'] result={'result': ['Cotton kurta', 'Cotton bedsheet']}
```

### 7.2 Code explanation

The manifest is a file that only one platform knew how to read. Fields like name_for_model and description_for_model and the separate OpenAPI URL were ChatGPT's own conventions, so another AI product could not use the plugin without a rewrite. The MCP server exposes product_search through the standard tools/list and tools/call messages. Every host gets the same tool and the same result with no host specific code. The shared search_catalog function keeps the business logic in one place which also makes a migration from a plugin to MCP easy.

### 7.3 Best coding practices

- Keep the actual search logic separate from either the manifest or the tool description so it can be reused behind both if needed during a migration
- Prefer MCP tool schemas over proprietary manifests for any new integration meant to serve more than one AI client
- Document tool schemas the same way regardless of which client will consume them

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- MCP Python SDK and TypeScript SDK for building portable servers
- OpenAI Apps SDK which builds ChatGPT apps on top of MCP servers
- Platform specific extension SDKs useful only if targeting that one platform

### 8.2 Frameworks

- MCPServer in the Python SDK or the separate FastMCP project for quickly turning an existing integration into an MCP server
- GPT Actions which replaced ChatGPT plugins and still use an OpenAPI spec inside one product

### 8.3 Tools

- MCP Inspector for testing a server against the open specification
- Platform-specific plugin validators that only check compliance with one platform own rules

### 8.4 When to use each

Use MCP by default for any new AI tool integration meant to last. Build a platform specific extension only when you need features that platform offers outside MCP, such as its own store listing or UI hooks, and keep the core logic in an MCP server where you can.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- MCP servers are reusable across any compatible client plugins are not
- MCP is governed openly reducing the risk of one vendor changing the rules unilaterally
- A shared standard reduces the total integration work across an ecosystem

### 9.2 Drawbacks

- MCP is still a young standard and the specification keeps evolving so servers need updates as new versions arrive
- A platform that never adopts MCP still requires its own integration format
- Standardization can mean waiting on the specification for a feature a single vendor could ship immediately

### 9.3 Trade-offs

- Portability across clients versus a proprietary format tuned exactly to one platform quirks
- Open governance versus the speed of a single vendor unilaterally shipping changes
- Long-term reuse versus short-term speed of shipping a one-off plugin

### 9.4 Common mistakes

- Building a new integration as a proprietary plugin purely out of habit
- Assuming a plugin built for one platform will transfer to another without a rewrite
- Ignoring MCP support in a target platform because a proprietary plugin path already exists

---

## 10. Best Practices

### 10.1 Industry standards

- Prefer MCP for new AI tool integrations wherever the target client supports it
- Keep business logic decoupled from whichever integration format wraps it
- Track which of your integrations are still proprietary plugins as migration candidates

### 10.2 Optimization techniques

- Consolidate several one-off plugins into a single MCP server where the underlying logic overlaps
- Reuse one auth layer across all tools in an MCP server rather than a bespoke flow per plugin

### 10.3 Performance recommendations

- Measure integration cost per new client added not just per integration built
- Track how many platform-specific plugin rewrites your team maintains as a proxy for wasted effort

---

## 11. Real Company Usage

### 11.1 Google

Google added MCP support to the Gemini API SDKs, Gemini CLI and its Agent Development Kit instead of creating a separate plugin format for these developer tools.

### 11.2 OpenAI

OpenAI launched ChatGPT plugins in March 2023 and shut them down in April 2024 in favour of GPTs. In 2025 it adopted MCP in its Agents SDK and API and its Apps SDK for ChatGPT is built on MCP. This is exactly the shift this lesson describes.

### 11.3 Anthropic

Anthropic created MCP and released it as an open standard in November 2024. In December 2025 it donated MCP to the Agentic AI Foundation under the Linux Foundation so no single company controls it.

### 11.4 Block

Block built its open source agent goose around MCP so any MCP server works as a goose extension instead of needing a goose specific plugin format. Block also co-founded the Agentic AI Foundation.

### 11.5 Amazon

AWS publishes MCP servers for its services rather than a separate proprietary plugin format so any MCP client can reach those services the same way.

### 11.6 Microsoft

Microsoft built MCP support into VS Code, GitHub Copilot and Copilot Studio instead of requiring a Microsoft specific plugin format for these AI integrations.

### 11.7 Production architecture

A typical production shift looks like retiring several platform-specific plugins in favor of one MCP server exposing the same tools with each previously separate auth flow consolidated into one shared auth layer.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Take a small capability like the product search example above and build it once as a mock plugin manifest with an OpenAPI spec and once as an MCP server. Then connect the MCP server to two real hosts such as the MCP Inspector and Claude Desktop or VS Code and compare what reuse would take for each approach.

### 12.2 Step-by-step implementation

1. Write the underlying search function once shared by both paths
2. Wrap it in a mock plugin manifest matching one platform format
3. Wrap it again as an MCP tool with a proper input schema
4. Imagine a second platform and note what would need to change for each approach
5. Write down the concrete cost difference you observe

### 12.3 Production-ready approach

In production build new integrations as MCP servers by default and only maintain a proprietary plugin if a specific platform still requires one and has no MCP support path yet.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- A plugin manifest field expected by one platform silently missing after a copy-paste from another format
- An MCP tool schema that does not match what a plugin-era client used to send
- Auth tokens issued under one plugin flow being reused incorrectly against an MCP server

### 13.2 Debugging techniques

- Validate a plugin manifest against that platform own schema checker before shipping
- Use the MCP Inspector to confirm a migrated tool schema behaves the same as the old plugin
- Test both old and new integration paths in parallel during a migration window

### 13.3 Monitoring

During a migration from plugins to MCP monitor traffic on both paths so the old plugin can be retired only once the new MCP server is confirmed to carry equivalent load reliably.

### 13.4 Logging

Log which integration path served each request during a migration making it easy to confirm the MCP path is ready before fully cutting over.

### 13.5 Security

Do not assume a proprietary plugin auth flow and an MCP auth flow are interchangeable. Re-verify permissions explicitly when migrating a capability from one to the other.

### 13.6 Cost optimization

Consolidating multiple plugins into fewer MCP servers reduces the number of integrations that need separate monitoring auth and on-call ownership.

---

## 14. Summary

### 14.1 Key takeaways

- MCP is an open portable protocol. Plugins were proprietary and tied to one platform
- One MCP server can serve many clients. A ChatGPT plugin served only ChatGPT and was retired after about a year
- OpenAI Google and Microsoft have all moved toward MCP and modern plugins often just bundle MCP servers

### 14.2 Important points to remember

- Build new integrations as MCP servers by default for long-term reuse
- Only maintain a proprietary plugin where a platform leaves no other option
- The next lesson How Context Flows in MCP traces context through an MCP system end to end

### 14.3 Quick revision

- MCP: open reusable across clients. Plugins: proprietary locked to one platform
- Lock-in versus portability is the core trade-off in this comparison
- Up next: how context flows through an MCP-based system

![A stadium node for this lesson pointing to a circle node for the next lesson](../images/mcp-vs-plugins/1785840257440-256819905.png)

