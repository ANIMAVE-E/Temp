# MCP Ecosystem

*AI Engineer › MCP › Introduction to MCP* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/mcp-ecosystem

The previous lesson defined MCP terminology the shared vocabulary used throughout this course. This lesson zooms out to the broader MCP ecosystem. That means the SDKs and pre-built servers and client applications and developer tools that have grown around the protocol.

![The MCP ecosystem made up of SDKs servers and client applications](../images/mcp-ecosystem/1785824415422-500933716.png)

*This diagram shows the broader MCP ecosystem: SDKs servers and client applications.*

---

## 1. Introduction

### 1.1 What is it?

The MCP ecosystem is everything built around the MCP specification so that you rarely start from zero. It has four main parts. SDKs are libraries for writing servers and clients. Pre-built servers are ready made connectors for common tools and data. Client applications are AI apps that can already talk to MCP servers. Developer tools help you test and debug.

The specification itself is the centre. It is published at modelcontextprotocol.io and is versioned by date such as 2025-06-18 and 2025-11-25. Every SDK and server and client in the ecosystem implements some version of that same specification. That shared contract is why a server written by one company works inside an app built by another.

### 1.2 Why does it exist?

An open standard naturally attracts an ecosystem. Anyone can build a compatible server or client or tool without asking permission from a single vendor.

MCP was released by Anthropic in November 2024. During 2025 OpenAI and Google and Microsoft and many developer tool companies added support for it. In December 2025 Anthropic donated MCP to the Agentic AI Foundation under the Linux Foundation so that no single company controls it. That neutral home gives companies more confidence to build on it.

### 1.3 Why should you learn it?

Knowing what already exists saves real time. Many common integrations already have a maintained server. Knowing which SDK fits your stack and which client apps your users already have also shapes how you design your own MCP work.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> The USB standard created an entire ecosystem of compatible devices cables and hubs built by many different companies. MCP has created a similar ecosystem of compatible servers clients and tools built by many different developers and companies.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Bengaluru startup wants its internal coding assistant to read GitHub issues and pull requests. One engineer starts writing a custom integration with the GitHub REST API. Two weeks later the team learns that GitHub already maintains an official MCP server that exposes issues and pull requests and code search as tools. The custom work was wasted and also had fewer features and less security review.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Understanding the ecosystem helps you avoid rebuilding something that already exists and helps you understand where your own MCP work fits into the broader landscape.

---

## 3. Core Concepts

### 3.1 Key terminology

| Ecosystem part | What it provides | Examples |
|---|---|---|
| Specification | The protocol rules every other part follows | modelcontextprotocol.io dated spec versions |
| SDKs | Official libraries for building MCP clients and servers | Python and TypeScript plus Java and Kotlin and C# and Go and Rust and Ruby and Swift and PHP |
| Pre-built servers | Ready made servers for common tools and data sources | Filesystem and Git and Fetch reference servers plus vendor servers such as GitHub's |
| Registry | A searchable catalogue of published servers | The official MCP Registry at registry.modelcontextprotocol.io |
| Client applications | AI apps that can already connect to MCP servers | Claude Desktop and Claude Code and ChatGPT and VS Code and Cursor and Gemini CLI |
| Developer tools | Utilities for testing and debugging servers | MCP Inspector and the mcp CLI from the Python SDK |

### 3.2 Fundamental principles

Each part of the ecosystem covers a different job. The specification says what messages mean. SDKs turn that into code. Servers expose real systems. Clients bring them to users. Tools help you check that it all works.

One principle runs through all of it. Because every part speaks the same protocol you can swap any one of them. The same server works with Claude Desktop today and with a custom LangGraph agent tomorrow without changing a line of server code.

![The MCP ecosystem containing SDKs pre-built servers client applications and developer tools](../images/mcp-ecosystem/1785800061447-476032594.png)

*This overall landscape is exactly what this lesson introduces with several of these areas covered in much greater depth in later modules.*

### 3.3 Important components

1. SDKs: covered in this lesson and used in every code example in this course. Module 16 MCP Frameworks and SDKs covers the Python and TypeScript SDKs in depth.
2. Pre-built servers: covered here and again in depth in Module 17 Real-World MCP Use Cases with file system and database and GitHub and Slack servers.
3. Client applications: covered here and again in Module 16 with Claude Desktop and VS Code and OpenAI integrations.
4. Developer tools: MCP Inspector and the mcp CLI each get their own lesson in Module 16.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Search the official MCP Registry and the vendor's own docs for an existing server before building one.
> - Check that server's maintainer and recent releases and the permissions it needs.
> - Choose an SDK that matches your application's language such as Python or TypeScript or Go.
> - Choose an existing client application or build a custom host depending on your use case.
> - Test the connection with MCP Inspector before deploying.

### 4.2 Internal processing

Python and TypeScript were the first official SDKs and are still the most used. Official SDKs now also exist for Java and Kotlin and C# and Go and Rust and Ruby and Swift and PHP. Several are maintained together with a partner company. Microsoft helps with the C# SDK and Google helps with the Go SDK.

Every SDK gives you the same building blocks. On the server side you register tools and resources and prompts. On the client side you connect over a transport and list and call what the server offers. The SDK handles the JSON-RPC messages and the initialize handshake for you.

![The Python SDK and TypeScript SDK both used to build servers and clients](../images/mcp-ecosystem/1785800062859-991848306.png)

*These two official SDKs are exactly what every code example throughout this course is built on top of.*

### 4.3 Data flow

Pre-built servers already exist for many common tools and data sources. The modelcontextprotocol servers repository keeps a small set of reference servers such as Filesystem and Git and Fetch and Memory and Time. Many older reference servers such as the GitHub and Slack ones were archived there once the vendors or the community took over.

Most production grade servers now come from the companies that own the product. GitHub maintains its own GitHub MCP server. AWS publishes open source servers for many AWS services. Many SaaS products publish a remote server that you connect to over HTTP with OAuth instead of running it on your laptop.

![Pre-built servers for file system database GitHub and Slack](../images/mcp-ecosystem/1785800064342-158488116.png)

*These pre-built servers are exactly the kind of ready-made integrations covered in much greater depth in Module 17 Real-World MCP Use Cases.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

On the client side MCP support is built into Claude Desktop and Claude Code and ChatGPT. Developer tools such as VS Code with GitHub Copilot and Cursor and Windsurf and Zed and Gemini CLI also support it. Agent frameworks such as the OpenAI Agents SDK and LangChain and LangGraph and Pydantic AI can load MCP servers as tools inside your own application.

![Claude Desktop VS Code and custom applications all as client applications](../images/mcp-ecosystem/1785800065914-617890631.png)

*This growing list of compatible client applications is exactly why building one MCP server can immediately reach many different AI applications.*

### 5.2 Component interaction

1. This ecosystem builds directly on the host and client and server architecture covered earlier in this module. Every client app above is a host and every pre-built server is a server.
2. Module 16 covers MCP frameworks and SDKs in much greater technical depth.
3. The next lesson compares MCP directly against traditional tool calling approaches.

### 5.3 Scalability considerations

A growing ecosystem means fewer things need to be built from scratch. Remote servers also shift the scaling work to the vendor. When you connect to a hosted server the vendor runs and scales it and you only manage the connection and the access token.

### 5.4 Where it fits in production

Production teams typically start by checking the ecosystem for an existing server before investing engineering time in a custom one.

---

## 6. Examples

### 6.1 Beginner example

Use the pre-built Filesystem server instead of writing file tools yourself. Add it to a client such as Claude Desktop with a short config entry. The command and arguments are the same ones you will see in the Python client in section 7.

### 6.2 Intermediate example

Connect a custom host application to both a pre-built server and a custom-built server side by side. The code in section 7 does this with the Filesystem server and a small orders server.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team building an internal coding assistant uses a pre-built GitHub server from the ecosystem alongside a custom-built server for their own internal database combining existing and new work efficiently.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small custom server and a Python client that can connect to either it or the pre-built Filesystem server. It uses the MCP Python SDK version 2. In version 1 the server class was called FastMCP and lived in mcp.server.fastmcp.

First the custom server. Save it as orders_server.py.

```python
from mcp.server.mcpserver import MCPServer

server = MCPServer("orders")


@server.tool()
def order_status(order_id: str) -> str:
    """Return the delivery status of an order."""
    return f"Order {order_id} is out for delivery"


if __name__ == "__main__":
    server.run()
```

Then the client. Save it as client.py in the same folder.

```python
import asyncio
import sys

from mcp import Client, StdioServerParameters

SERVERS = {
    "filesystem": StdioServerParameters(
        command="npx",
        args=["-y", "@modelcontextprotocol/server-filesystem", "/home/asha/projects"],
    ),
    "orders": StdioServerParameters(command=sys.executable, args=["orders_server.py"]),
}


async def show_tools(name):
    async with Client(SERVERS[name]) as client:
        result = await client.list_tools()
        print(name, "server tools:", [tool.name for tool in result.tools])
        if name == "orders":
            reply = await client.call_tool("order_status", {"order_id": "BLR-1042"})
            print("order_status ->", reply.content[0].text)


if __name__ == "__main__":
    asyncio.run(show_tools(sys.argv[1] if len(sys.argv) > 1 else "orders"))
```

Running python client.py prints this output.

```text
orders server tools: ['order_status']
order_status -> Order BLR-1042 is out for delivery
```

Running python client.py filesystem needs Node.js because npx downloads and starts the Filesystem server. It prints that server's tools such as read_text_file and list_directory and search_files. Change the folder path to a real folder on your machine.

### 7.2 Code explanation

1. StdioServerParameters describes how to start a server as a local process. The command can be npx for a Node based server or python for a Python one.
2. Client from the mcp package starts the process and runs the initialize handshake when the async with block opens and shuts it down when the block ends.
3. list_tools and call_tool are the same calls for every server. The client code stays identical whether it connects to a pre-built or a custom server.
4. MCPServer turns a plain Python function into a tool. The docstring becomes the tool description and the type hints become the input schema.

### 7.3 Best coding practices

1. Search the ecosystem for an existing server before starting to build a custom one.
2. Pin the version of a pre-built server such as a fixed npm version instead of always pulling the latest one.
3. Give a pre-built server the narrowest access it needs such as one folder or a read only token.
4. Contribute useful custom servers back to the ecosystem when appropriate so other teams benefit.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

1. The official MCP Python SDK and TypeScript SDK: the foundation most servers and clients are built on.
2. FastMCP: a popular standalone framework for building servers in Python. Its first version was merged into the official Python SDK where it is now called MCPServer. Module 16 covers it in depth.
3. langchain-mcp-adapters: turns MCP tools into LangChain tools so LangChain and LangGraph agents can use them.

### 8.2 Frameworks

LangChain and LangGraph covered in Module 16 both use MCP servers through the langchain-mcp-adapters package. The OpenAI Agents SDK and Pydantic AI and LlamaIndex also accept MCP servers as tool sources.

### 8.3 Tools

MCP Inspector is a browser based tool you start with npx @modelcontextprotocol/inspector. It lets you connect to any server and list and call its tools by hand. The Python SDK installs an mcp command whose dev subcommand runs your server together with the Inspector. Both are covered in Module 16.

### 8.4 When to use each

Choose a pre-built server whenever a maintained one exists for your exact need. Build a custom one only when no suitable option is available or when the data is internal.

| Need | Good starting point |
|---|---|
| Files on the user's machine | Filesystem reference server |
| A SaaS product such as GitHub | The vendor's official server |
| Your company's internal database or API | A custom server with the Python or TypeScript SDK |
| Testing any server by hand | MCP Inspector |
| Using MCP tools inside a LangGraph agent | langchain-mcp-adapters |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A growing ecosystem means many common integrations are already solved.
- Open standards attract contributions from many independent developers and companies.

### 9.2 Drawbacks

1. Pre-built servers vary in quality and maintenance so some evaluation is needed before adopting one.
2. Anyone can publish a server so a malicious or careless server can read data or run commands you did not expect.
3. A fast growing ecosystem is hard to keep track of as servers and tools change often.

### 9.3 Trade-offs

Using a pre-built server trades some control and customization for significant time savings compared to building from scratch.

### 9.4 Common mistakes

1. Building a custom server without first checking whether a suitable pre-built one already exists.
2. Adopting a pre-built server without reviewing who maintains it and what access it needs.
3. Following old tutorials that point to archived reference servers or to FastMCP imports from the version 1 Python SDK.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice is to check the official MCP Registry and the vendor's own documentation before building anything custom. Vendor maintained servers are preferred over unknown community ones for anything that touches production data.

### 10.2 Optimization techniques

Use official SDKs directly for maximum compatibility with the broader ecosystem's tooling and conventions.

### 10.3 Performance recommendations

Evaluate a pre-built server's performance and maintenance activity before relying on it for a production workload.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemini CLI can connect to MCP servers and Google co-maintains the official Go SDK for MCP.

### 11.2 OpenAI

OpenAI adopted MCP in 2025. The OpenAI Agents SDK can use MCP servers as tools and the Responses API can call remote MCP servers. ChatGPT can also connect to remote MCP servers as connectors.

### 11.3 Block

Block was one of the early adopters named at MCP's launch. Its open source agent goose uses MCP servers as its extensions. Block is also a founding member of the Agentic AI Foundation.

### 11.4 GitHub

GitHub maintains an official GitHub MCP server that exposes repositories and issues and pull requests as tools. It can run locally or be used as a hosted remote server.

### 11.5 Amazon

AWS publishes a set of open source MCP servers for AWS services under awslabs on GitHub. Amazon Bedrock AgentCore also offers a gateway that turns existing APIs into MCP tools for agents.

### 11.6 Microsoft

Microsoft's VS Code supports MCP servers in GitHub Copilot agent mode. Microsoft also co-maintains the official C# SDK.

### 11.7 Production architecture

A typical production architecture mixes pre-built servers for common needs with custom servers for proprietary internal systems. The host keeps an allowlist of approved servers and pinned versions.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Connect a simple host application to one pre-built server from the ecosystem and one custom-built server.

### 12.2 Step-by-step implementation

1. Find and install a pre-built server for a common need such as file system access.
2. Build a small custom server exposing one tool specific to your own use case.
3. Connect a host application to both servers using separate clients.
4. Confirm both integrations work side by side.

### 12.3 Production-ready approach

A production-ready approach keeps a list of approved servers. It records which came from the ecosystem and which were custom built along with their pinned versions and owners. That list drives security reviews and upgrades.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common issue is a version mismatch. npx may run a cached older version of a server or pull a newer one that renamed a tool. Pinning the version avoids both surprises.

### 13.2 Debugging techniques

When a pre-built server misbehaves check its version and changelog before assuming the bug is in your own integration code.

### 13.3 Monitoring

Track which servers in your production system are pre-built versus custom since each may need different monitoring approaches.

### 13.4 Logging

Log the server name and version alongside every request useful when debugging issues tied to a specific ecosystem server release.

### 13.5 Security

Review the source and maintainer of any pre-built server before granting it access to sensitive systems. A local server runs with your user's permissions so it can read any file you can read. Prefer vendor maintained servers and scoped tokens.

### 13.6 Cost optimization

Using pre-built servers where possible reduces the engineering cost of building and maintaining custom integrations.

---

## 14. Summary

### 14.1 Key takeaways

1. The MCP ecosystem includes the specification and SDKs and pre-built servers and a registry and client applications and developer tools.
2. Official SDKs exist for many languages with Python and TypeScript the most used.
3. Checking the ecosystem before building custom saves significant engineering time.
4. MCP is now governed by the Agentic AI Foundation under the Linux Foundation and is supported by many AI companies.

### 14.2 Important points to remember

1. Pre-built servers vary in quality so evaluate them before production use.
2. Client applications like Claude Desktop and ChatGPT and VS Code already support MCP natively.
3. In the Python SDK version 2 the FastMCP class is called MCPServer.
4. The next lesson compares MCP directly against traditional tool calling approaches.

### 14.3 Quick revision

The MCP ecosystem includes SDKs and pre-built servers and client applications and developer tools. Checking it first often saves significant engineering effort. The next lesson compares MCP directly against traditional tool calling approaches and examines the concrete differences between them.

