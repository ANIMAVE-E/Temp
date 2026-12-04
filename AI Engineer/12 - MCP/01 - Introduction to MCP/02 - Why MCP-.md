# Why MCP?

*AI Engineer › MCP › Introduction to MCP* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/why-mcp

The previous lesson covered what MCP is the open standard for connecting AI to the world. This lesson covers why MCP was created examining the specific integration problem it was designed to solve.

![N applications and M tools needing N times M integrations without a shared standard](../images/why-mcp/1785824388390-946168181.png)

*This diagram shows the integration explosion problem N applications times M tools that MCP was built to solve.*

---

## 1. Introduction

### 1.1 What is it?

MCP exists to remove the need for custom one-off integration code every time an AI application needs to connect to a new external tool or data source. It does this by fixing one shared contract: any application that speaks the client side can use any tool that speaks the server side.

### 1.2 Why does it exist?

Before MCP connecting N AI applications to M tools needed up to N times M separate integrations. Each AI vendor also described tools in its own format: function calling schemas differed between providers and ChatGPT plugins (launched in 2023 and wound down in 2024) worked only inside ChatGPT. A company that wanted its CRM inside three assistants wrote the same glue three times and maintained it three times.

The idea is borrowed from developer tools. Code editors once needed a separate plugin for every language. The Language Server Protocol fixed that by letting one language server work with any editor that speaks LSP. The MCP specification names LSP as its inspiration and applies the same trick to AI applications and tools.

### 1.3 Why should you learn it?

Knowing the motivation tells you when MCP is worth the effort and when it is not. If only one application will ever use one tool a direct API call is simpler. Once several assistants or agents need the same systems MCP pays for itself quickly.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Before standardized electrical outlets every appliance needed its own specific wiring setup an unworkable situation once electricity became widespread. MCP solves this same kind of unworkable combinatorial connection problem for AI tool integration.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A company builds custom integration code connecting their AI assistant to a database and separately builds another custom integration connecting a different AI tool to that same database duplicating significant effort. MCP solves this by letting one server work with any compatible client.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without understanding this core motivation MCP could seem like unnecessary complexity rather than the direct solution to a real costly and growing integration problem.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Integration explosion | The rapidly growing number of custom integrations needed without a shared standard |
| N times M problem | The combinatorial growth of integrations needed as both applications and tools increase |
| Protocol standardization | Defining one shared way of communicating that many parties can adopt |

### 3.2 Fundamental principles

With N AI applications and M external tools up to N times M custom integrations are needed when there is no shared standard. With 4 apps and 6 tools that is 24 pieces of glue code. Adding a seventh tool means 4 more.

![N AI applications and M external tools needing N times M custom integrations](../images/why-mcp/1785799676189-960691467.png)

*This multiplicative growth is exactly the core problem that made custom one-off integrations unsustainable as the number of AI applications and tools both grew.*

### 3.3 Important components

- AI applications each previously needing separate integration code for every external tool.
- External tools and data sources each previously needing separate integration code for every AI application.
- A shared protocol replacing this combinatorial explosion with a linear relationship instead.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Recognize that without a standard every AI application and tool pair needs its own custom integration.
> - Introduce a shared protocol that both applications and tools can implement once.
> - Any application implementing the client side can now connect to any tool implementing the server side.
> - Adding a new application or tool now requires just one new integration not many.

### 4.2 Internal processing

With one standard protocol each application implements the client side once and each tool implements the server side once. That is N plus M pieces of work instead of N times M. With 4 apps and 6 tools that is 10 instead of 24. Adding a seventh tool now means writing one server.

![N AI applications and M external tools using one standard protocol needing N plus M integrations instead of N times M](../images/why-mcp/1785799677715-890229173.png)

*This shift from multiplicative to additive growth is exactly the mathematical core of why MCP solves the integration explosion problem so effectively.*

### 4.3 Data flow

A custom integration is built once and used by one application. An MCP server is built once and used by every MCP client. Note that MCP does not remove the work of talking to the underlying API: someone still writes the server. It removes the repetition of that work across applications.

![A custom integration being built once and used by one application and an MCP server being built once and used by every MCP client](../images/why-mcp/1785799679165-123967175.png)

*This reuse advantage is exactly the practical payoff of standardization turning single-use integration work into a broadly reusable capability.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

When a tool API changes every custom integration needs separate updates but with MCP only the one MCP server needs updating.

![A tool API changing meaning every custom integration needs separate updates without MCP and only the one MCP server needing updating with MCP](../images/why-mcp/1785799680725-883948698.png)

*This maintenance advantage is exactly why MCP pays off not just at initial build time but continuously as tools and their underlying APIs evolve.*

### 5.2 Component interaction

- This motivation directly explains the host client and server architecture covered in the previous lesson.
- It sets up the specific problems covered in more depth in the next lesson that this integration explosion actually causes in practice.
- It connects directly to MCP versus traditional tool calling covered later in this module contrasting standardized and non-standardized approaches.

### 5.3 Scalability considerations

The N plus M integration model scales dramatically better than N times M as both the number of AI applications and available tools continues to grow.

### 5.4 Where it fits in production

This motivation applies to every organization building or using multiple AI applications alongside multiple external tools and data sources.

---

## 6. Examples

### 6.1 Beginner example

A team has two assistants (a support bot and an internal analytics copilot) and two systems (an orders database and Slack). Without a standard they write 2 times 2 = 4 integrations. With MCP they write 2 servers and each assistant uses an MCP client library it already has. The difference grows quickly: 10 apps and 20 tools means 200 integrations versus 30 implementations.

### 6.2 Intermediate example

One orders MCP server is used by both a customer support bot and an analytics copilot without any change to the server. The code in section 7 shows exactly this. When the orders API changes the team updates one server and both assistants keep working.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> When Anthropic announced MCP in November 2024 it named Block and Apollo as early adopters and developer tool companies such as Zed and Replit and Sourcegraph as working with it. The motivation was the same in each case: build a connection to a system once and let every AI tool use it.

---

## 7. Code Implementation

### 7.1 Complete implementation

This example first counts integrations for a realistic setup and then shows one MCP server reused by two different applications with no change to the server.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

apps = ["support-bot", "coding-assistant", "analytics-copilot", "hr-helpdesk"]
tools = ["postgres", "github", "slack", "google-drive", "jira", "zoho-crm"]

custom = len(apps) * len(tools)
with_mcp = len(apps) + len(tools)
print(f"{len(apps)} apps x {len(tools)} tools without a standard: {custom} integrations")
print(f"{len(apps)} clients + {len(tools)} servers with MCP: {with_mcp} implementations")
print(f"adding a 7th tool costs {len(apps)} new integrations without MCP and 1 server with MCP")

orders = MCPServer("orders-db")
ORDERS = {"ORD-1042": "shipped from Pune on 28 Nov", "ORD-1043": "packed at the Indore warehouse"}


@orders.tool()
def order_status(order_id: str) -> str:
    """Look up the delivery status of one order by its id."""
    return ORDERS.get(order_id, "no such order")


async def support_bot(order_id: str) -> str:
    async with Client(orders) as client:
        result = await client.call_tool("order_status", {"order_id": order_id})
        return f"support-bot replies: Your order is {result.content[0].text}."


async def analytics_copilot(order_ids: list[str]) -> str:
    async with Client(orders) as client:
        shipped = 0
        for order_id in order_ids:
            result = await client.call_tool("order_status", {"order_id": order_id})
            shipped += result.content[0].text.startswith("shipped")
        return f"analytics-copilot: {shipped} of {len(order_ids)} orders shipped"


async def main():
    print(await support_bot("ORD-1042"))
    print(await analytics_copilot(["ORD-1042", "ORD-1043"]))


asyncio.run(main())
```

Output:

```text
4 apps x 6 tools without a standard: 24 integrations
4 clients + 6 servers with MCP: 10 implementations
adding a 7th tool costs 4 new integrations without MCP and 1 server with MCP
support-bot replies: Your order is shipped from Pune on 28 Nov.
analytics-copilot: 1 of 2 orders shipped
```

### 7.2 Code explanation

- The first block is simple arithmetic: N times M without a standard and N plus M with one.
- orders is a single MCPServer with one tool order_status. Neither application owns it.
- support_bot and analytics_copilot are two different applications. Each opens its own Client to the same server and uses the tool in its own way.
- No code in the server mentions either application. That is the reuse MCP is designed for.

### 7.3 Best coding practices

- Recognize when you are about to build a custom one-off integration that an MCP server could replace with a reusable capability.
- Design MCP servers with reuse in mind avoiding application-specific assumptions baked into the server itself.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP SDKs for Python and TypeScript and Java and Kotlin and C# and Go and Ruby and Rust and Swift and PHP make the client side and server side cheap to implement.
- Ready-made servers for common systems such as GitHub and filesystems and databases that Module 17 covers.

### 8.2 Frameworks

Most major AI clients now act as MCP hosts including Claude Desktop and Claude Code and ChatGPT and VS Code with GitHub Copilot and Cursor and Gemini CLI. Agent frameworks such as the OpenAI Agents SDK and LangChain can also load MCP tools.

### 8.3 Tools

The official MCP Registry at registry.modelcontextprotocol.io (launched in preview in September 2025) lists public servers so teams can find an existing server before writing their own.

### 8.4 When to use each

Consider MCP whenever you find yourself building similar integration logic across multiple AI applications or tools.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Dramatically reduces the total integration work needed as applications and tools both grow.
- Centralizes maintenance so a tool API change only requires updating one server not many integrations.

### 9.2 Drawbacks

- Requires upfront investment in adopting the standard that may feel like overhead for a single simple integration.
- The benefit scales with how many applications and tools are actually involved so very small setups see less dramatic gains.

### 9.3 Trade-offs

MCP trades some upfront standardization effort for dramatically reduced ongoing integration and maintenance cost as scale grows.

### 9.4 Common mistakes

- Building a custom one-off integration when an existing or new MCP server would have been reusable across future needs.
- Underestimating how quickly integration needs grow as more AI applications and tools get adopted.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice increasingly defaults to MCP for new AI tool integrations rather than building custom one-off connections.

### 10.2 Optimization techniques

Check existing MCP server registries before building a new integration avoiding duplicated effort for common tools.

### 10.3 Performance recommendations

Design servers to be genuinely reusable across different applications maximizing the N plus M efficiency MCP provides.

---

## 11. Real Company Usage

### 11.1 Google

In April 2025 Google DeepMind announced that Gemini models and its SDK would support MCP. Gemini CLI can load MCP servers from its settings so the same servers used with other hosts also work there.

### 11.2 OpenAI

In March 2025 OpenAI announced MCP support starting with its Agents SDK and later added remote MCP servers to the Responses API. A server written once for Claude Desktop can now be used from OpenAI based agents too.

### 11.3 Block

Block was named as an early adopter at MCP's launch. Its open source agent goose uses MCP servers as its extension system so the agent can use any MCP server instead of custom plugins.

### 11.4 Zed

The Zed code editor was one of the first editors to support MCP. Like the Language Server Protocol before it this lets Zed reuse servers that other editors and assistants also use.

### 11.5 Amazon

AWS publishes open source MCP servers for its services in the awslabs/mcp repository. One server per service works in any MCP host instead of separate plugins for each assistant.

### 11.6 Microsoft

At Build 2025 Microsoft announced MCP support across products such as GitHub and Copilot Studio and Windows. VS Code uses the same MCP servers in GitHub Copilot agent mode.

### 11.7 Production architecture

A typical organization adopting MCP sees its integration effort shift from a multiplicative to an additive relationship as it adds more applications and tools.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build one MCP server and connect it to two different MCP-compatible client applications demonstrating reuse firsthand.

### 12.2 Step-by-step implementation

1. Build the orders server from section 7 and save it as orders_server.py with a --stdio mode like the server in the previous lesson.
2. Connect it to one host such as Claude Desktop and ask about an order.
3. Connect the same file unchanged to a second host such as VS Code or a small Python Client script.
4. Change the order data once and confirm both hosts see the update with no other change.

### 12.3 Production-ready approach

A production-ready approach designs servers from the start with reuse in mind avoiding assumptions specific to any single client application.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is building server logic that accidentally assumes details specific to one particular client breaking reuse with other clients.

### 13.2 Debugging techniques

If a server works with one client but not another check for client-specific assumptions baked into the server implementation.

### 13.3 Monitoring

Track which clients actually use a given server helping confirm whether the reuse benefit is being realized in practice.

### 13.4 Logging

Log which client is making each request useful for understanding real-world reuse patterns across an organization.

### 13.5 Security

A reusable server means access control decisions apply across every client that connects a consideration covered in depth later in this course.

### 13.6 Cost optimization

The N plus M efficiency directly translates into reduced engineering cost since integration work no longer needs to be duplicated per application.

---

## 14. Summary

### 14.1 Key takeaways

- MCP exists to solve the N times M integration explosion problem between AI applications and external tools.
- A shared protocol turns this multiplicative relationship into a simpler additive one.
- Servers built once become reusable across every compatible client application.

### 14.2 Important points to remember

- The benefit of MCP grows as the number of applications and tools involved grows.
- Centralized servers also centralize maintenance when underlying tool APIs change.
- The next lesson covers problems solved by MCP taking a closer look at each specific pain point.

### 14.3 Quick revision

MCP exists to solve the N times M integration explosion between AI applications and external tools replacing custom duplicated integrations with one reusable standard. The next lesson covers problems solved by MCP examining each specific pain point this standard addresses in closer detail.

