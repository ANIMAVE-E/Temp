# Tool Permissions

*AI Engineer › MCP › MCP Tools* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/tool-permissions

The previous lesson covered async tools. This final lesson of the module covers tool permissions examining how to control which actions an AI model is actually allowed to take.

![An AI model wanting to call a tool going through a permission check either executing if allowed or blocked before execution if denied](../images/tool-permissions/1785826798581-931818501.png)

*This is exactly what tool permissions provide: a checkpoint before execution deciding whether a given tool call is actually allowed to proceed.*

---

## 1. Introduction

### 1.1 What is it?

Tool permissions are the rules that decide which tools an AI model or a specific client may call and under what conditions. In MCP they live in two places. The server enforces who may run a tool at all. The host asks the human before a tool with side effects runs.

### 1.2 Why does it exist?

Permissions exist because tools can have real side effects and not every action should be available to every AI model or user without appropriate authorization.

### 1.3 Why should you learn it?

A model can be tricked by a prompt injection hidden in a web page or a document. Permissions are what stop such a trick from turning into a deleted table or a sent email. You need them before you hand any real tool to a model.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A new employee typically starts with limited access gaining broader permissions only as trust is established over time. Tool permissions apply this same principle to an AI model restricting which actions it can take based on the level of trust appropriate for a given context.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A company would not want an AI assistant to be able to delete production data without any restriction even if the model theoretically has access to a delete_database tool.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The model chooses tool calls from text it reads and that text can be wrong or malicious. Without permission checks a single bad decision by the model becomes a real action with real damage.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Permission check | Verifying a tool call is authorized before it executes |
| Risk level | A classification of how consequential a tool's side effects are |
| Human confirmation | Requiring explicit human approval before a high-risk tool executes |
| Tool annotations | Hints a server attaches to a tool such as readOnlyHint and destructiveHint so the host can decide how careful to be |
| Least privilege | Giving each client only the tools it really needs |

### 3.2 Fundamental principles

Tools carry different risk levels. read_file is low risk. send_email is medium risk because it reaches other people. delete_database is high risk because it cannot be undone. Each level deserves different handling.

![read_file as low risk send_email as medium risk and delete_database as high risk](../images/tool-permissions/1785826800804-674957216.png)

*This risk classification is exactly what should drive how strict a permission check needs to be for any given tool.*

### 3.3 Important components

- Risk classification which sorts tools by how much damage a wrong call can do.
- Tool annotations which let the server tell the host that a tool is read only or destructive.
- Human confirmation in the host which asks the user before a risky call runs.
- Server side scoping which limits each client or token to the tools it is allowed to use.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The AI model decides to call a specific tool.
> - The host looks at the tool and its annotations. For anything that is not read only it shows the user the tool name and arguments and asks for approval.
> - If the user approves the client sends tools/call to the server.
> - The server checks that this client is allowed to use this tool. If not it returns an error result and does nothing.
> - Only after both checks pass does the tool actually execute.

### 4.2 Internal processing

For a high-risk call the host pauses and shows the user exactly what will run. The call goes ahead only if the user approves. If the user rejects it the host never sends the request and tells the model the call was blocked.

![A high risk tool call requiring human confirmation executing if approved or being cancelled if rejected](../images/tool-permissions/1785826802662-555288172.png)

*This human-in-the-loop checkpoint is exactly the kind of additional safeguard appropriate for tools with significant hard-to-reverse consequences.*

### 4.3 Data flow

Different clients can be scoped to different permission levels. Client A may be limited to read tools while client B can use both read and write tools. On a remote server this is usually tied to the OAuth token scopes of each client which Module 12 covers.

![Client A restricted to read tools only and client B able to use read and write tools](../images/tool-permissions/1785826804398-723444177.png)

*This kind of scoping is exactly what lets a single server safely serve clients with genuinely different levels of trust mirroring the scoping pattern covered for resources in Module 6.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson completes Module 7 MCP Tools. The module covered what tools are and their schemas and discovery and invocation and parameters and results and async tools and finally permissions.

![Module 7 complete covering what are tools schemas and discovery invocation and parameters results async tools and tool permissions](../images/tool-permissions/1785826807496-534552492.png)

*This full picture is exactly the complete tool primitive Module 8 MCP Prompts will now build on covering the user controlled template primitive with the same depth.*

### 5.2 Component interaction

- The next module MCP Prompts covers the user controlled template primitive in the same depth.
- This connects directly to authentication and authorization covered in Module 12 which examines access control at the system level.
- It also connects to resource security covered in Module 6 which applies a similar risk based approach to a different primitive.

### 5.3 Scalability considerations

Keep permission rules in one place such as a table of tool name to allowed roles. Load it once and check it in memory so the check costs microseconds even with thousands of clients.

### 5.4 Where it fits in production

Every production server exposing tools with real side effects needs deliberate permission controls especially for anything high-risk or hard to reverse.

---

## 6. Examples

### 6.1 Beginner example

A read only client. The server keeps an allowlist per client. A reporting dashboard gets only list_databases and read_table while an admin console also gets delete_database. A call from the dashboard to delete_database returns an error result.

### 6.2 Intermediate example

A host that asks the user first. Before calling any tool whose annotations do not say read only the host shows the user the tool name and its arguments. The call runs only after a yes. Section 7 shows both ideas in one runnable file.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Coding agents such as Claude Code ask the user before running shell commands or editing files unless the user has allowed that action ahead of time. Reading files is allowed with far less friction. That is risk based permission handling in practice.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable example with MCP Python SDK 2.x. The server marks each tool with annotations and enforces an allowlist. The host side function asks the user before calling any tool that is not read only. The human answer is passed in as a flag so the script runs on its own.

```python
import asyncio

from mcp import Client, types
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ToolError

mcp = MCPServer("Admin Server")

DATABASES = {"test_db", "orders_db"}
ALLOWED_TOOLS = {"list_databases", "delete_database"}


def check_allowed(tool_name: str) -> None:
    if tool_name not in ALLOWED_TOOLS:
        raise ToolError(f"{tool_name} is not allowed on this server")


@mcp.tool(annotations=types.ToolAnnotations(read_only_hint=True))
def list_databases() -> str:
    """List all database names. Safe and read only."""
    check_allowed("list_databases")
    return ", ".join(sorted(DATABASES))


@mcp.tool(annotations=types.ToolAnnotations(read_only_hint=False, destructive_hint=True))
def delete_database(name: str) -> str:
    """Delete a database by name. This cannot be undone."""
    check_allowed("delete_database")
    if name not in DATABASES:
        return f"No database called {name}"
    DATABASES.remove(name)
    return f"Database {name} deleted"


async def call_with_approval(client: Client, tools: dict, name: str, args: dict, human_says_yes: bool) -> str:
    hints = tools[name].annotations
    if not (hints and hints.read_only_hint):
        print(f"[host] {name}({args}) changes data. Asking the user... {'yes' if human_says_yes else 'no'}")
        if not human_says_yes:
            return "Blocked by the user"
    result = await client.call_tool(name, args)
    return result.content[0].text


async def main() -> None:
    async with Client(mcp) as client:
        tools = {t.name: t for t in (await client.list_tools()).tools}
        print(await call_with_approval(client, tools, "list_databases", {}, False))
        print(await call_with_approval(client, tools, "delete_database", {"name": "test_db"}, False))
        print(await call_with_approval(client, tools, "delete_database", {"name": "test_db"}, True))
        print(await call_with_approval(client, tools, "list_databases", {}, False))

        ALLOWED_TOOLS.discard("delete_database")
        result = await client.call_tool("delete_database", {"name": "orders_db"})
        print("server says:", result.content[0].text, "| is_error =", result.is_error)


if __name__ == "__main__":
    asyncio.run(main())

```

Output (the SDK also writes an INFO log line about the failed tool to stderr):

```text
orders_db, test_db
[host] delete_database({'name': 'test_db'}) changes data. Asking the user... no
Blocked by the user
[host] delete_database({'name': 'test_db'}) changes data. Asking the user... yes
Database test_db deleted
orders_db
server says: Error executing tool delete_database: delete_database is not allowed on this server | is_error = True
```

### 7.2 Code explanation

- ToolAnnotations marks list_databases as read only and delete_database as destructive. Clients see these hints in tools/list.
- call_with_approval plays the host. It asks the user before any tool that is not read only and never sends the request if the answer is no.
- check_allowed is the server side gate. Raising ToolError turns into an error result with is_error set to true so the model sees why the call failed.
- The last call removes delete_database from the allowlist to show the server blocking a call even though the host did send it.
- The old version of this example used a confirmation_token argument. That is unsafe because the model fills in tool arguments and could simply pass the word approved itself.

### 7.3 Best coding practices

- Classify tools by risk level and apply stricter checks to anything with significant or hard to reverse consequences.
- Never let the model supply its own approval. Approval must come from the human through the host or from server side rules.
- Treat annotations from servers you do not trust as hints only. The MCP specification says clients must not rely on them for safety decisions.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP SDKs which support tool annotations so hosts can tell read only tools from destructive ones.
- OAuth 2.1 based authorization for remote MCP servers which lets a server tie tools to token scopes (covered in Module 12).
- Agent frameworks such as LangGraph which offer human in the loop interrupts before a tool runs.

### 8.2 Frameworks

Agent frameworks support human in the loop checkpoints. LangGraph for example can pause a graph with an interrupt before a tool node runs and resume once a person approves.

### 8.3 Tools

MCP Inspector lets you call each tool by hand and see the error result your permission check returns. Running it with different credentials is a quick way to test per client scoping.

### 8.4 When to use each

Apply strict permission checks and human confirmation to high-risk tools and lighter or no additional checks to genuinely low-risk read-only ones.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Permissions prevent an AI model from taking unintended high-risk actions without appropriate authorization.
- Risk-based scoping lets a server safely expose a wide range of tools to differently trusted clients.

### 9.2 Drawbacks

- Overly strict permissions can make an AI application feel unhelpfully limited.
- Human confirmation steps add friction and latency to otherwise fast-moving interactions.

### 9.3 Trade-offs

Tool permissions trade some flexibility and speed for significantly reduced risk of unintended consequential actions.

### 9.4 Common mistakes

- Treating every tool identically instead of classifying by actual risk level.
- Relying on the AI model's own judgment alone instead of enforcing permission checks at the server level.

---

## 10. Best Practices

### 10.1 Industry standards

A common pattern is least privilege plus human approval. Each client gets only the tools it needs and anything destructive or outward facing such as sending money or email needs a person to say yes.

### 10.2 Optimization techniques

Reserve human confirmation for high-risk hard to reverse actions. Asking for every read makes users click yes without reading which defeats the purpose. Many hosts let a user approve a safe tool once for the whole session.

### 10.3 Performance recommendations

Keep permission checks fast because they run before every tool execution. A lookup in an in-memory table is enough for most servers.

---

## 11. Real Company Usage

### 11.1 Anthropic

Claude Code and Claude Desktop ask for the user's approval before running MCP tools unless the user has allowed them in advance. Claude Code also has allow and deny rules in its settings for specific tools and commands.

### 11.2 OpenAI

OpenAI's Responses API supports remote MCP servers with an approval setting. A developer can require approval for every tool call or skip it for tools they trust and the API then returns an approval request before calling the tool.

### 11.3 LangChain

LangGraph from the LangChain team supports human in the loop interrupts so an agent can pause before a sensitive tool runs and wait for a person to approve or edit the call.

### 11.4 Platform teams

Internal platform teams that expose deployment or database tools through MCP typically give read access widely and keep write tools behind per team scopes plus an approval step. This is the same least privilege idea used for any production access.

### 11.5 Amazon Web Services

On AWS the credentials an MCP server runs with are controlled by IAM. Giving the server a role with only read permissions is a simple way to make sure no model can delete anything through it.

### 11.6 Microsoft

GitHub Copilot agent mode in Visual Studio Code asks for confirmation before running MCP tools and lets the user allow a tool for the session or always.

### 11.7 Production architecture

A typical production system classifies every tool by risk level. It enforces scopes on the server and asks for human confirmation in the host for the highest risk ones. Every decision is logged.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a server with a read only tool and a destructive tool. Add a host side approval step and a server side allowlist and test both.

### 12.2 Step-by-step implementation

1. Build a read only tool and mark it with read_only_hint=True.
2. Build a destructive tool and mark it with destructive_hint=True.
3. Write a host function that asks the user before calling any tool that is not read only and test both yes and no.
4. Remove the destructive tool from the server allowlist and confirm the server returns an error result even when the host sends the call.

### 12.3 Production-ready approach

A production-ready approach classifies every tool by risk and enforces scopes on the server. It asks for human approval in the host for risky calls and never lets the model supply its own approval.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a confirmation implemented as a tool argument. The model fills tool arguments so it can pass the confirmation itself. Another is a check that runs in the host only so any other client can call the tool freely.

### 13.2 Debugging techniques

When reviewing a server list every tool with side effects and ask two questions. Who is allowed to call it and who approves each call. If either answer is nobody the tool needs a fix.

### 13.3 Monitoring

Track how often high-risk tools get called and how often confirmation is actually granted versus rejected.

### 13.4 Logging

Log every permission decision both granted and denied making security-related auditing straightforward.

### 13.5 Security

Never trust the model to police itself. Enforce scopes on the server and treat tool annotations from untrusted servers as hints only. A malicious server can label a destructive tool as read only.

### 13.6 Cost optimization

Preventing an unintended high-risk action through proper permissions avoids the significant cost of a real production incident.

---

## 14. Summary

### 14.1 Key takeaways

- Tool permissions control which actions an AI model or client is actually allowed to take.
- The server enforces scopes and the host asks the human before risky calls.
- Annotations such as readOnlyHint and destructiveHint help hosts decide but are only hints.
- Never let the model supply its own approval.

### 14.2 Important points to remember

- This completes Module 7 MCP Tools.
- Human confirmation is an important safeguard for high-risk hard to reverse actions.
- The next module MCP Prompts covers the user controlled template primitive.

### 14.3 Quick revision

Tool permissions classify tools by risk level. The server enforces who may call each tool and the host asks the human before high-risk calls. This completes Module 7 MCP Tools. The next module MCP Prompts covers the user controlled template primitive.

