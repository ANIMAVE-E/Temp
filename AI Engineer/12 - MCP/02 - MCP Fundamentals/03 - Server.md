# MCP Server

*AI Engineer › MCP › MCP Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/server

The previous lesson covered the host the layer that owns and coordinates clients. This lesson covers the server the layer that actually exposes tools resources and prompts back to a connected client.

![A server exposing tools resources and prompts](../images/server/1785824510680-782763235.png)

*This diagram shows the three primitives tools resources and prompts that a server exposes.*

---

## 1. Introduction

### 1.1 What is it?

The server is the component that exposes tools resources and prompts responding to requests from any client that connects to it.

### 1.2 Why does it exist?

The server exists to hold the actual capability implementation independent of which host or client eventually connects to use it.

### 1.3 Why should you learn it?

If you are building an integration for an external tool or data source you are building a server making this the layer most relevant to extending what AI applications can do.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A library holds books and lends them to any registered member who asks. A server holds capabilities tools resources and prompts and offers them to any client that connects without needing to know in advance which application that client belongs to.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A company wants its internal database queryable by any AI application employees might use not just one specific tool. Building this capability as a server rather than embedded inside one application makes it available to every compatible client.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The server is where the real integration work happens: talking to the database or the API or the file system. Most engineers who use MCP at work end up writing servers so its structure is worth knowing well.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Server | A program that exposes tools and resources and prompts to a connecting client |
| Tool | A model controlled action the server can execute |
| Resource | Application controlled data the server can provide |
| Prompt | A user controlled template the server can offer |
| Capabilities | The features a server declares during setup such as tools or resources |
| stdio server | A local server the host starts as a child process with one client |
| Streamable HTTP server | A remote server at a URL that many clients can share |

### 3.2 Fundamental principles

The server sits at the bottom of the three layer architecture below the client that itself sits below the host.

![A host owning a client that connects to a server](../images/server/1785800550564-710276286.png)

*This position at the base of the architecture is exactly why the server is where actual capability logic lives independent of any specific host application.*

### 3.3 Important components

- Tools. Actions the model can call such as creating a ticket. Covered in depth in Module 7.
- Resources. Read only data addressed by a URI such as a file or a schema. The application decides when to use them. Covered in Module 6.
- Prompts. Reusable templates the user picks. Covered in Module 8.
- Transport. stdio for a local child process or Streamable HTTP for a remote service. Covered in Module 5.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A developer builds a server and registers its tools and resources and prompts.
> - The server is started. A host launches a stdio server as a child process. A Streamable HTTP server starts listening on a URL such as /mcp.
> - When a client connects the server shares its capabilities and answers discovery requests such as tools/list and resources/list.
> - The server runs tool calls and returns resource data and fills prompt templates as requested.
> - When its list of tools changes it can send a list_changed notification so clients fetch the list again.

### 4.2 Internal processing

A server exposes three kinds of primitives: tools and resources and prompts. It declares which ones it supports as capabilities during setup. It can also send notifications such as tools/list_changed and write log messages to the client. It can also (if the client allows it) ask the client for sampling or elicitation.

![A server exposing tools resources and prompts](../images/server/1785800552019-727258162.png)

*This is exactly the full capability surface a server can offer with each primitive covered individually in Modules 6 7 and 8.*

### 4.3 Data flow

A remote server over Streamable HTTP can serve many clients at once without knowing anything specific about them. A local stdio server is different: each host starts its own copy and that copy talks to exactly one client.

![One server serving client 1 client 2 and client 3](../images/server/1785800553513-691296428.png)

*This independence from any specific client is exactly what makes a well-built server reusable across many different host applications.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A server's lifecycle moves through starting registering its capabilities listening for connections and then handling requests.

![A server starting registering capabilities listening for connections and handling requests](../images/server/1785800555038-192388562.png)

*This lifecycle is exactly what Module 10 Building MCP Servers covers in much greater implementation depth.*

### 5.2 Component interaction

- The next lesson covers tools (the model controlled primitive) in more depth.
- Module 6 covers resources and Module 8 covers prompts.
- Module 10 Building MCP Servers covers implementation in depth and Module 5 covers the stdio and Streamable HTTP transports.

### 5.3 Scalability considerations

A stdio server is started once per host so it scales with the number of users automatically. It never shares state between users. A Streamable HTTP server is shared so it scales like any web service: run several instances behind a load balancer and use stateless mode or shared session storage. The SDK option stateless_http=True helps here.

### 5.4 Where it fits in production

Every capability an AI application uses through MCP ultimately comes from some server whether pre-built or custom.

---

## 6. Examples

### 6.1 Beginner example

A beginner server can be one tool that returns the current time. Running python clock_server.py starts it on stdio. It then waits silently for JSON-RPC messages on stdin. That is normal. To try it by hand open it in MCP Inspector with npx @modelcontextprotocol/inspector python clock_server.py.

```python
from datetime import datetime
from zoneinfo import ZoneInfo

from mcp.server.mcpserver import MCPServer

mcp = MCPServer("clock")


@mcp.tool()
def get_current_time(timezone: str = "Asia/Kolkata") -> str:
    """Return the current time in an IANA timezone such as Asia/Kolkata"""
    return datetime.now(ZoneInfo(timezone)).strftime("%H:%M %Z")


if __name__ == "__main__":
    mcp.run()
```

### 6.2 Intermediate example

This server uses a real data source (an SQLite database) and exposes a tool and a resource over Streamable HTTP. Because it runs over HTTP two different clients can use it at the same time. Start the server in one terminal.

```python
import sqlite3

from mcp.server.mcpserver import MCPServer

db = sqlite3.connect(":memory:", check_same_thread=False)
db.execute("CREATE TABLE orders (id INTEGER PRIMARY KEY, city TEXT, amount INTEGER)")
db.executemany("INSERT INTO orders (city, amount) VALUES (?, ?)", [("Jaipur", 1200), ("Kochi", 800), ("Jaipur", 450)])

mcp = MCPServer("shop", log_level="WARNING")


@mcp.tool()
def total_sales(city: str) -> int:
    """Total order amount in rupees for one city"""
    row = db.execute("SELECT COALESCE(SUM(amount), 0) FROM orders WHERE city = ?", (city,)).fetchone()
    return row[0]


@mcp.resource("shop://schema")
def schema() -> str:
    """The SQL schema of the orders table"""
    return db.execute("SELECT sql FROM sqlite_master WHERE name = 'orders'").fetchone()[0]


if __name__ == "__main__":
    mcp.run(transport="streamable-http", port=8931)
```

Then run two clients against the same URL from another terminal.

```python
import asyncio

from mcp import Client

URL = "http://127.0.0.1:8931/mcp"


async def sales_bot():
    async with Client(URL) as client:
        result = await client.call_tool("total_sales", {"city": "Jaipur"})
        print("sales bot: Jaipur total =", result.content[0].text)


async def report_tool():
    async with Client(URL) as client:
        schema = await client.read_resource("shop://schema")
        print("report tool: schema =", schema.contents[0].text)


async def main():
    await asyncio.gather(sales_bot(), report_tool())


asyncio.run(main())
```

Output (the two lines can appear in either order):

```text
report tool: schema = CREATE TABLE orders (id INTEGER PRIMARY KEY, city TEXT, amount INTEGER)
sales bot: Jaipur total = 1650
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A company builds one internal orders database server and deploys it over Streamable HTTP behind its single sign on. Three internal AI apps (a support bot and an analytics assistant and an IDE helper) connect to the same URL. The server team adds a new tool once and every app sees it on its next tools/list.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete server with one tool and one resource and one prompt. The main function connects an in memory client to test it. So the file runs on its own with the MCP Python SDK 2.x.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("demo")


@mcp.tool()
def add_numbers(a: int, b: int) -> int:
    """Add two numbers together"""
    return a + b


@mcp.resource("config://version")
def get_version() -> str:
    """Version of this server"""
    return "1.0.0"


@mcp.prompt()
def explain_error(error: str) -> str:
    """Ask the model to explain an error message in simple words"""
    return f"Explain this error in simple words and suggest one fix:\n{error}"


async def main():
    async with Client(mcp) as client:
        caps = client.server_capabilities
        print("Capabilities:", "tools" if caps.tools else "", "resources" if caps.resources else "", "prompts" if caps.prompts else "")
        tools = (await client.list_tools()).tools
        resources = (await client.list_resources()).resources
        prompts = (await client.list_prompts()).prompts
        print("Tools:", [t.name for t in tools])
        print("Resources:", [str(r.uri) for r in resources])
        print("Prompts:", [p.name for p in prompts])
        result = await client.call_tool("add_numbers", {"a": 40, "b": 2})
        print("add_numbers ->", result.content[0].text)
        version = await client.read_resource("config://version")
        print("config://version ->", version.contents[0].text)


if __name__ == "__main__":
    asyncio.run(main())
```

Output:

```text
Capabilities: tools resources prompts
Tools: ['add_numbers']
Resources: ['config://version']
Prompts: ['explain_error']
add_numbers -> 42
config://version -> 1.0.0
```

### 7.2 Code explanation

- MCPServer("demo") creates the server. Its name is sent to clients during setup.
- @mcp.tool() registers a model controlled action. The type hints a: int and b: int become the input schema.
- @mcp.resource("config://version") registers read only data at a URI. The host decides when to read it.
- @mcp.prompt() registers a user controlled template with one argument.
- The server advertises the tools and resources and prompts capabilities because something of each kind is registered.
- Client(mcp) connects in memory to test the server. In real use you would call mcp.run() for stdio or mcp.run(transport="streamable-http") for HTTP.

### 7.3 Best coding practices

- Keep server code independent of any specific client and avoid assumptions about who is connecting.
- Give tools and resources clear names and docstrings because the model reads them to decide what to use.
- Use type hints on every tool argument. The SDK turns them into the JSON schema the client sees.
- Never print to stdout in a stdio server. Use logging which goes to stderr.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP Python SDK. Version 2.x has the high level MCPServer class (from mcp.server.mcpserver). In 1.x the same class was FastMCP from mcp.server.fastmcp and that import fails on 2.x.
- The official TypeScript SDK with its McpServer class and SDKs for other languages such as Java and C# and Go.
- The standalone fastmcp package which grew out of the original FastMCP project. Module 16 covers these frameworks.

### 8.2 Frameworks

You often do not need to write a server at all. Many pre built servers already exist for common tools and data sources and Module 17 looks at real use cases. The standalone fastmcp package is another popular way to build servers in Python.

### 8.3 Tools

MCP Inspector covered later in this course is the primary tool for testing a server during development.

### 8.4 When to use each

Use the high level MCPServer class for almost every server. Drop to the low level Server class in mcp.server.lowlevel when you need full control over request handlers or want to build your own framework. Use stdio when the server runs on the user's machine and Streamable HTTP when many users or apps share it.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A server built once can serve any number of clients without modification.
- Server logic stays focused purely on capability implementation independent of coordination concerns.

### 9.2 Drawbacks

- A server must be deployed and run as its own process adding operational overhead.
- Poorly designed servers can accidentally leak assumptions about a specific client into their implementation.

### 9.3 Trade-offs

Building a dedicated server trades some deployment overhead for significant reuse across many different client applications.

### 9.4 Common mistakes

- Writing server logic that assumes details specific to one particular client breaking reuse.
- Giving tools vague names or descriptions making it hard for an AI model to use them correctly.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice keeps servers client-agnostic focused purely on exposing well-defined capabilities.

### 10.2 Optimization techniques

Design tool and resource names and descriptions carefully since AI models rely on them heavily during discovery and invocation.

### 10.3 Performance recommendations

Keep individual tool executions fast and focused since a slow tool call directly delays the AI model's response to the user.

---

## 11. Real Company Usage

### 11.1 GitHub

GitHub maintains the official GitHub MCP server. It exposes repository and issue and pull request tools and is available as a local server or a remote hosted one.

### 11.2 Microsoft

Microsoft maintains MCP servers such as Playwright MCP for browser automation and the Azure MCP server for Azure resources.

### 11.3 Amazon Web Services

AWS Labs publishes a set of open source MCP servers on GitHub for AWS documentation and for services such as CloudWatch and DynamoDB.

### 11.4 Google

Google publishes MCP Toolbox for Databases which runs an MCP server that exposes database queries from sources such as BigQuery and Cloud SQL and PostgreSQL as tools.

### 11.5 Payments and SaaS

Companies such as Stripe and Atlassian and Notion and Sentry run remote MCP servers in front of their existing APIs so users can connect them to any host.

### 11.6 Reference servers

The modelcontextprotocol servers repository on GitHub keeps small reference servers such as filesystem and git and fetch and memory. They are good code to read when you build your own.

### 11.7 Production architecture

A typical production system runs several independently deployed servers each focused on one specific capability area.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a simple server exposing one tool and one resource then connect two different clients to confirm reuse.

### 12.2 Step-by-step implementation

1. Build a server exposing one tool and one resource with MCPServer.
2. Test it over stdio with MCP Inspector and confirm both are listed.
3. Run it with transport set to streamable-http.
4. Connect two independent clients to the same URL and confirm both can use it without any server changes.

### 12.3 Production-ready approach

A production-ready approach designs a server's capabilities to be genuinely useful and reusable across many potential client applications not just the first one built against it.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Two bugs are very common. The first is a print() call in a stdio server which writes to stdout and breaks the JSON-RPC stream. The second is a tool that crashes with an unclear exception. Raise a clear error instead. The SDK turns it into a tool result with isError set to true so the model can read the message and try again.

### 13.2 Debugging techniques

When a server misbehaves test it directly with MCP Inspector before assuming the problem is in the connecting client or host.

### 13.3 Monitoring

Track tool call volume and error rate and latency per tool. For a remote server also track active sessions. These numbers show which tools models really use and which ones fail.

### 13.4 Logging

Log every request with the tool name and duration and the session it came from. A stdio server must log to stderr or a file and never to stdout because the client reads stdout as protocol messages.

### 13.5 Security

Validate every input because the arguments come from a model and can be wrong or even malicious (for example a path such as ../../etc/passwd). Run a local server with the least permissions it needs. A remote server must authenticate callers. The MCP authorization spec uses OAuth 2.1 and Module 12 covers it.

### 13.6 Cost optimization

Building one shared server instead of duplicating logic across multiple applications directly reduces overall infrastructure and maintenance cost.

---

## 14. Summary

### 14.1 Key takeaways

- The server exposes tools and resources and prompts to whichever client connects.
- A local stdio server is a child process with exactly one client. A remote Streamable HTTP server can serve many clients at once.
- A well built server stays independent of any specific host or client.
- A server can also send notifications and ask the client for sampling or elicitation when the client supports them.

### 14.2 Important points to remember

- Tools are model controlled and resources are application controlled and prompts are user controlled.
- In SDK 2.x the high level Python class is MCPServer (it was FastMCP in 1.x).
- A stdio server must never print to stdout because stdout carries the protocol messages.
- The next lesson covers tools in more depth.

### 14.3 Quick revision

The server exposes tools and resources and prompts to a connecting client and stays independent of any specific host. Run it over stdio for one local client or over Streamable HTTP to share it with many. The next lesson covers tools in more depth.

