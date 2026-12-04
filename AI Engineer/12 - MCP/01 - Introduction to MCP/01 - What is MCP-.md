# What is MCP?

*AI Engineer › MCP › Introduction to MCP* · Free

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/what-is-mcp

This is the first lesson in a brand new category on MCP the Model Context Protocol an open standard for connecting AI models to external tools data and services. This lesson covers what MCP actually is before exploring why it was built and how it works throughout the rest of this course.

![A host connecting through a client to a server the three layer MCP architecture](../images/what-is-mcp/1785824382799-68470637.png)

*This diagram shows the three core layers host client and server that make up every MCP connection.*

---

## 1. Introduction

### 1.1 What is it?

MCP the Model Context Protocol is an open standard that defines how AI applications connect to external data sources and tools and services in a consistent reusable way. Anthropic released it as an open specification with open source SDKs in November 2024. Other AI companies adopted it during 2025 and in December 2025 Anthropic donated MCP to the Agentic AI Foundation under the Linux Foundation so no single vendor owns it.

Under the hood MCP messages are JSON-RPC 2.0 messages: small JSON objects with a method name and parameters. They travel over one of two standard transports. stdio is used when the host starts the server as a local program and talks to it through standard input and output. Streamable HTTP is used when the server runs remotely as a web service. You will study both in later modules. For now it is enough to know that the same messages work over either one.

### 1.2 Why does it exist?

MCP exists because a language model on its own only knows what was in its training data and cannot take actions. To check an order status or read a file or create a GitHub issue it needs a connection to that system. Before MCP every AI application wrote its own one-off integration code for each tool and that code could not be reused by any other application.

### 1.3 Why should you learn it?

MCP is now supported by most major AI clients including Claude Desktop and Claude Code and ChatGPT and VS Code with GitHub Copilot and Cursor and Gemini CLI. If you build one MCP server for your company's data every one of these clients can use it. That makes MCP a core skill for an AI engineer who builds assistants or agents.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Before USB-C became a universal standard every device needed its own specific cable and adapter creating a tangled mess of incompatible connectors. MCP solves this same kind of fragmentation for connecting AI models to external tools and data.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building an AI assistant needs it to read files query a database and call several APIs but previously each of these connections required custom one-off integration code specific to that particular AI model. MCP solves this by providing one standard protocol that works consistently across different tools and models.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a standard like MCP connecting AI models to external tools would remain a fragmented mess of custom integrations each needing to be rebuilt for every new tool and every new AI model.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| MCP | Model Context Protocol an open standard for connecting AI applications to external tools and data |
| Host | The AI application the user interacts with such as Claude Desktop or an IDE |
| MCP client | The component inside the host that holds the connection to one MCP server |
| MCP server | A program that exposes tools or data or prompt templates through the MCP standard |
| Tool | An action the model can ask to run such as get_current_time or create_issue |
| Resource | Read only data the host can load into context such as a file or a settings document |
| Prompt | A reusable message template the user can pick such as summarise this pull request |
| Transport | How messages travel: stdio for local servers or Streamable HTTP for remote servers |

### 3.2 Fundamental principles

An AI model needs data or actions outside its training such as files databases or APIs and services and MCP provides the standard way to connect to all of these.

![An AI model needing data or actions outside its training including files databases and APIs and services](../images/what-is-mcp/1785799484949-74477089.png)

*This gap between what a model knows from training and what it needs to access live is exactly the fundamental problem MCP was designed to solve.*

### 3.3 Important components

- An MCP host the AI application a user actually interacts with such as a chat assistant.
- An MCP client embedded within the host managing the connection to servers.
- An MCP server exposing specific tools data or capabilities for the client to use.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The host such as an AI assistant application starts and creates one MCP client for each configured server.
> - Each client connects to its server and the two sides agree on a protocol version and the features they support.
> - The client asks the server which tools it offers and the host passes their names and descriptions and input schemas to the model.
> - When the model decides a tool is needed it produces a tool call. The host sends it to the server through the client. The model never talks MCP directly.
> - The server runs the tool and returns the result. The host adds it to the conversation so the model can write its answer.

### 4.2 Internal processing

An MCP host an AI application contains an MCP client that connects to an MCP server that in turn connects to an actual data source or tool.

![An MCP host an AI application containing an MCP client connecting to an MCP server connecting to a data source or tool](../images/what-is-mcp/1785799486444-430625041.png)

*This layered structure host containing client connecting to server connecting to the actual resource is exactly the architecture that every MCP-based system builds upon.*

### 4.3 Data flow

Without MCP teams need custom integration code for every tool and model combination. With MCP one standard protocol works for every integration.

![Without MCP needing custom integration code for every tool and model and with MCP having one standard protocol for every integration](../images/what-is-mcp/1785799487889-753144114.png)

*This dramatic simplification is exactly the practical value MCP provides turning a combinatorial integration problem into a single reusable standard.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A USB-C port lets any compatible device plug in using one standard connector. MCP lets any compatible tool or data source plug into an AI application using one standard protocol.

![A USB-C port letting any compatible device plug in and MCP letting any compatible tool or data source plug into an AI application](../images/what-is-mcp/1785799489420-259672633.png)

*This analogy captures exactly what makes MCP so valuable: a single universal connector replacing a fragmented mess of custom incompatible integrations.*

### 5.2 Component interaction

- MCP defines the standard connecting an AI application the host to external tools and data through servers.
- Its messages use JSON-RPC 2.0 which Module 4 MCP Communication Protocol covers in depth. Module 5 covers the stdio and HTTP transports.
- Why MCP in the next lesson explains the integration problem this standard was designed to solve.

### 5.3 Scalability considerations

Because MCP is a standard protocol a single MCP server can serve many different AI applications and a single AI application can connect to many different servers.

### 5.4 Where it fits in production

MCP fits into any production AI application that needs to access external data or take real-world actions beyond what the model already knows.

---

## 6. Examples

### 6.1 Beginner example

A single server with one tool get_current_time. You connect to it from a Python client in the same file and call the tool. This is exactly the code in section 7.

### 6.2 Intermediate example

Configure Claude Desktop or VS Code to start two servers at once: the official filesystem server for a project folder and your own time server. The model now sees tools from both servers in the same conversation and can choose either.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> AI coding assistants such as Claude Code and VS Code with GitHub Copilot and Cursor let developers add MCP servers in a configuration file. A developer in Bengaluru might add the GitHub MCP server and a Postgres server and an internal docs server. The assistant can then read an issue and query the staging database and look up the team's API guidelines in one session without any custom integration code.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working MCP server with one tool. The demo function at the bottom connects a client to the server in the same process so you can run the file directly and see discovery and a tool call. Run it with --stdio and any MCP host can start it as a local server. This uses the MCP Python SDK 2.x where the high-level server class is called MCPServer.

```python
import asyncio
import sys
from datetime import datetime
from zoneinfo import ZoneInfo

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("time-server")


@mcp.tool()
def get_current_time(timezone: str = "Asia/Kolkata") -> str:
    """Return the current date and time in an IANA timezone such as Asia/Kolkata."""
    now = datetime.now(ZoneInfo(timezone))
    return now.strftime("%Y-%m-%d %H:%M %Z")


async def demo():
    async with Client(mcp) as client:
        listed = await client.list_tools()
        for tool in listed.tools:
            print("tool:", tool.name)
            print("description:", tool.description)
            print("parameters:", tool.input_schema["properties"])
        result = await client.call_tool("get_current_time", {"timezone": "Asia/Kolkata"})
        text = result.content[0].text
        print("result ends with IST:", text.endswith("IST"))


if __name__ == "__main__":
    if "--stdio" in sys.argv:
        mcp.run()
    else:
        asyncio.run(demo())
```

Output:

```text
tool: get_current_time
description: Return the current date and time in an IANA timezone such as Asia/Kolkata.
parameters: {'timezone': {'default': 'Asia/Kolkata', 'title': 'Timezone', 'type': 'string'}}
result ends with IST: True
```

### 7.2 Code explanation

- MCPServer("time-server") creates the server and @mcp.tool() registers a Python function as a tool.
- The SDK builds the tool's input schema from the type hints and the description from the docstring. That is what the model reads to decide when to call the tool so write the docstring for the model.
- Client(mcp) connects to the server object in the same process which is handy for tests. In real use the client starts the server with stdio or connects to a URL.
- list_tools is discovery and call_tool is invocation. The output shows the schema the SDK generated and confirms the call returned the time in IST.
- In SDK 1.x the same class was called FastMCP and lived in mcp.server.fastmcp. Version 2.x renamed it so old tutorials need that import changed.

To use the server from Claude Desktop add an entry to its claude_desktop_config.json file and restart the app. The host then starts the server itself over stdio:

```json
{
  "mcpServers": {
    "time": {
      "command": "python",
      "args": ["/Users/you/mcp/time_server.py", "--stdio"]
    }
  }
}
```

### 7.3 Best coding practices

- Give tools clear descriptive names and docstrings since the AI model relies on these to decide when to use them.
- Start with a minimal server exposing one simple tool before building out more complex capabilities.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Official MCP SDKs exist for Python and TypeScript and also for Java and Kotlin and C# and Go and Ruby and Rust and Swift and PHP.
- The Python SDK gives you MCPServer for servers and Client for connecting to them. The TypeScript SDK offers the same building blocks for Node.js projects.

### 8.2 Frameworks

Inside the Python SDK the high-level MCPServer class (FastMCP in SDK 1.x) handles the protocol details for you. A separate open source project also called FastMCP adds extra features on top. Module 16 covers both.

### 8.3 Tools

The MCP Inspector is a browser based tool that connects to a server so you can list and call its tools by hand. Module 16 covers it in detail.

### 8.4 When to use each

Use MCP whenever building an AI application that needs standardized reusable connections to external tools or data sources.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides one standard way to connect AI applications to external tools and data avoiding custom integration for every combination.
- Servers built once can be reused across many different AI applications supporting the protocol.

### 9.2 Drawbacks

- The specification still changes: new revisions add features and older clients and servers may not support all of them.
- Every connected server adds tool descriptions to the model's context and can run actions so an untrusted server is a real security risk.
- A fully custom integration can be slightly simpler for a single tool used by a single app.

### 9.3 Trade-offs

MCP trades a small amount of protocol overhead for significant reusability and standardization across tools and AI applications.

### 9.4 Common mistakes

- Confusing MCP with a specific AI model feature when it is actually a general model-agnostic protocol.
- Assuming MCP replaces all API design when it specifically standardizes how AI applications connect to such capabilities.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice is to build MCP servers around clear well-documented tools and resources following the official specification closely.

### 10.2 Optimization techniques

Start with the official SDKs rather than implementing the protocol from scratch ensuring compatibility with the broader MCP ecosystem.

### 10.3 Performance recommendations

Keep individual MCP servers focused on a specific capability area rather than building one enormous do-everything server.

---

## 11. Real Company Usage

### 11.1 Google

Gemini CLI can connect to MCP servers listed in its settings file. Google also publishes MCP Toolbox for Databases an open source MCP server for connecting agents to databases such as Cloud SQL and AlloyDB and BigQuery.

### 11.2 OpenAI

OpenAI added MCP support to its Agents SDK in March 2025. Its Responses API can call tools on remote MCP servers and ChatGPT can connect to MCP servers as connectors.

### 11.3 Anthropic

Anthropic created MCP. Claude Desktop and Claude Code act as MCP hosts and the Claude API has an MCP connector that lets a request use tools from a remote MCP server.

### 11.4 GitHub

GitHub maintains an official open source GitHub MCP server that exposes repositories and issues and pull requests and Actions to any MCP host.

### 11.5 Amazon

AWS publishes a collection of open source MCP servers for its services in the awslabs/mcp repository. Amazon Bedrock AgentCore Gateway can turn existing APIs into MCP compatible tools for agents.

### 11.6 Microsoft

Visual Studio Code supports MCP servers in GitHub Copilot agent mode and Copilot Studio can use MCP servers in agents. Microsoft also helps maintain the official C# SDK.

### 11.7 Production architecture

A typical production AI application uses MCP as its standard integration layer connecting to multiple servers for different capabilities.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a minimal MCP server exposing a single simple tool and connect it to an MCP-compatible client.

### 12.2 Step-by-step implementation

1. Create a virtual environment and install the MCP Python SDK with pip install mcp.
2. Save the server from section 7 as time_server.py and run it once without flags to see the demo output.
3. Add it to Claude Desktop or VS Code using the --stdio flag as shown above.
4. Ask the assistant what time it is in Tokyo and check that it calls get_current_time with timezone Asia/Tokyo.

### 12.3 Production-ready approach

A production-ready approach follows the official MCP specification closely using established SDKs rather than a custom protocol implementation.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake early on is confusing the host client and server roles leading to confusion about where specific logic should live.

### 13.2 Debugging techniques

Use the MCP Inspector covered later in this course to interactively test a server's tools and resources during development.

### 13.3 Monitoring

Monitor MCP server health and request patterns similar to any other production service covered in more depth in the production MCP module.

### 13.4 Logging

Log tool invocations and their results during development making it easier to understand how the AI model is actually using the exposed capabilities.

### 13.5 Security

Only connect servers you trust. A server's tool descriptions are read by the model and its tools can act on your behalf so a malicious or careless server can leak data or take unwanted actions. Module 12 covers authorization and sandboxing in depth.

### 13.6 Cost optimization

MCP itself adds minimal overhead and its main cost benefit comes from avoiding redundant duplicated integration work across tools and models.

---

## 14. Summary

### 14.1 Key takeaways

- MCP is an open standard for connecting AI applications to external tools data and services.
- It follows a host client and server architecture standardizing what was previously custom integration work.
- It works similarly to how USB-C standardized physical device connections.

### 14.2 Important points to remember

- MCP is model-agnostic working across different AI applications that support the standard.
- Servers built once can be reused across many different MCP-compatible applications.
- The next lesson covers why MCP exploring the specific problems it was built to solve.

### 14.3 Quick revision

MCP the Model Context Protocol is an open standard connecting AI applications to external tools and data through a host client and server architecture replacing fragmented custom integrations with one reusable standard. The next lesson covers why MCP was created exploring the specific problems this standard was built to solve in greater depth.

