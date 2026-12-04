# Secure Tool Calling

*AI Engineer › AI Safety & Evaluation › Security & Abuse Prevention* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/secure-tool-calling

Tool Abuse Prevention covered in the previous lesson put a policy gate in front of tool calls at runtime. This lesson covers Secure Tool Calling. It is the design discipline that makes each tool safe by construction. That means strict schemas and least privilege credentials and safe implementations against path traversal and SQL injection. It also means sandboxes for code and idempotent side effects and honest risk labels. Then a fooled model has very little room to cause damage.

![Every practice needed to design a genuinely safe tool integration secure tool calling bringing verification permissions and monitoring together as one discipline a tool integration trustworthy enough for real production use](../images/secure-tool-calling/1785972402124-348338619.png)

*This is exactly what secure tool calling provides: a complete design discipline making a tool integration genuinely trustworthy from the ground up.*

---

## 1. Introduction

### 1.1 What is it?

Secure Tool Calling is the set of design and implementation practices for tools that an LLM can invoke. It covers how a tool's interface is defined and what credentials it runs with and how it validates and uses its inputs. It also covers where it executes and how its results are returned. The aim is that a tool stays safe even when the model calling it has been manipulated.

### 1.2 Why does it exist?

The policy gate from the previous lesson checks calls. It cannot fix a tool that is unsafe inside. A file reader that accepts ../ paths or a SQL tool that builds queries with string formatting or a code runner with network access are dangerous however good the gate is. Secure Tool Calling exists to remove whole classes of attack at design time. Then the gate has less to catch.

### 1.3 Why should you learn it?

Most AI engineering work today involves writing tools for agents through function calling or MCP servers or framework tool decorators. Each tool you write is an API that a non deterministic and manipulable caller will use. Building it the secure way from the first version costs little. Retrofitting it after an incident costs a lot.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A hotel key card opens only your room and the gym and only until checkout. It does not open the manager's office even if you ask the lift attendant nicely. The limits are built into the card itself. Secure tool calling designs tools the same way. Each tool can do only its job for only the current user for only as long as needed.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team gave its analytics agent a run_sql tool connected with the database admin account. They also gave it a read_file tool that joined the requested name onto a folder path. A red team found that the agent could be talked into reading ../.env and into running a DROP TABLE statement. The fix was not more prompt rules. It was a read only database user with parameterised queries and a file tool that resolves paths and refuses anything outside its folder. After the redesign the same attacks failed even when the model was fully fooled.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Tool Abuse Prevention decides whether a particular call should run. Secure Tool Calling decides what a tool is even capable of doing. Both are needed. Runtime gates catch abuse of legitimate capabilities. Secure design removes capabilities that should never exist.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Least privilege | Giving a tool only the permissions its job needs and nothing more |
| Strict schema | A tool interface that rejects missing or extra or badly formatted arguments |
| Scoped credential | A token limited to one user and specific actions such as an OAuth token with narrow scopes |
| Confused deputy | A trusted component tricked into using its own higher privileges for an attacker |
| Sandbox | An isolated environment such as a container or microVM with no access to secrets or the internal network |
| Idempotency key | An id that makes a repeated request safe so a retried payment is not charged twice |
| Tool annotations | Metadata such as read only or destructive that tells clients how risky a tool is |

### 3.2 Fundamental principles

Secure tool calling rests on four ideas. Tools validate their own inputs and never assume the model sent sensible values. Tools act with the end user's scoped permissions and not a shared admin identity. That avoids the confused deputy problem. Risky work such as running code happens in sandboxes with no secrets and limited network. Tool outputs go back to the model as untrusted data because they may carry injected instructions.

![Tool Abuse Prevention covered in the previous lesson blocking a specific manipulated request compared with Secure Tool Calling being the broader design discipline building safety in from the start](../images/secure-tool-calling/1785972404314-967980345.png)

*This comparison shows exactly how secure tool calling generalizes tool abuse prevention into a complete design practice.*

### 3.3 Important components

- Narrow single purpose tools instead of generic ones like run_any_sql or run_shell.
- Strict argument schemas with Pydantic or JSON Schema and strict mode where the API supports it.
- Safe implementations with parameterised SQL and resolved and confined file paths and allowlisted URLs.
- Per user scoped credentials held by the tool layer and never shown to the model.
- Sandboxes and timeouts and idempotency keys and risk annotations plus audit logging.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define the tool's job narrowly and list the data and actions it truly needs.
> - Write a strict schema for its arguments and turn on strict mode in function calling where available.
> - Implement it with safe patterns. Use parameterised queries and confined paths and allowlisted hosts and timeouts.
> - Run it with the end user's scoped credentials and in a sandbox if it executes code or touches the network.
> - Label it read only or destructive and log every call. Add it to the security test suite before release.

### 4.2 Internal processing

When the model calls a tool the arguments are parsed against the schema first. Unknown fields and bad formats are rejected before any code runs. The implementation then uses those values only through safe interfaces. A parameterised query treats the order id as data and never as SQL. A resolved path is compared against the allowed folder. The result is returned to the model wrapped as data.

![A new tool integration gets designed from the ground up permissions verification and monitoring getting built in from the very beginning checking if the design follows secure tool calling practices consistently a trustworthy well-defended tool integration reaching production if yes gaps remaining that a future attacker could discover and exploit if no](../images/secure-tool-calling/1785972405907-8363089.png)

*This flow is exactly the practical process behind designing a tool integration that is secure from the very start.*

### 4.3 Data flow

Secure tool calling matters because it removes entire attack classes rather than catching them one by one. It limits the blast radius when prompt injection does succeed. It also gives every new tool the same proven safety baseline. Security reviews then become a checklist and not a debate.

![Why secure tool calling matters as a design-time discipline including building security in from the start beating patching individual gaps later giving every new tool integration a consistent proven safety foundation and unifying Tool Abuse Prevention covered in the previous lesson into a complete design practice](../images/secure-tool-calling/1785972407564-565397667.png)

*Recognizing these benefits together is exactly why secure tool calling completes this module as the unifying design discipline.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The model sees only tool names and descriptions and schemas. Calls pass through schema validation and the runtime gate from the previous lesson. Each tool runs with the user's scoped token. Code execution tools run in an isolated sandbox with no secrets and limited network. Results return to the model marked as untrusted. Every call is logged.

![A new tool integration beginning development from scratch least-privilege permissions input verification and action logging getting designed in together every tool call passing through this complete layered defense before executing a genuinely trustworthy tool integration operating safely in production](../images/secure-tool-calling/1785972409234-373909688.png)

*This end-to-end view is exactly how secure tool calling combines every safety practice into one complete layered design.*

### 5.2 Component interaction

- Tool Abuse Prevention from the previous lesson provides the runtime gate that sits in front of these well designed tools.
- The next lesson covers Input Validation which goes deeper into checking everything that enters an LLM system.
- Output Filtering and Rate Limiting and Access Control complete this module and each strengthens one part of the design shown here.

### 5.3 Scalability considerations

Narrow tools with strict schemas are cheap to run and easy to test. Sandboxes add start up time so pool them or use fast microVMs. Scoped tokens need a token service but remove the need for complex permission logic inside each tool.

### 5.4 Where it fits in production

Secure tool calling shapes the whole tool lifecycle. It starts with design reviews and continues through implementation and deployment with scoped credentials and sandboxes. It then runs as monitoring and regular permission reviews.

---

## 6. Examples

### 6.1 Beginner example

Replace a generic run_sql tool with an order_status tool. It accepts one validated order id and runs one parameterised read only query for the signed in user.

### 6.2 Intermediate example

Declare risk in the tool definition itself. The snippet below builds a tiny MCP server with the MCP Python SDK 2.x. It marks one tool read only and another destructive so clients know when to ask the user for confirmation. Annotations are hints. Clients should trust them only from servers they trust and servers must still enforce their own checks.

```python
import asyncio

from mcp.server.mcpserver import MCPServer
from mcp.types import ToolAnnotations

mcp = MCPServer("shop")


@mcp.tool(annotations=ToolAnnotations(read_only_hint=True, open_world_hint=False))
def order_status(order_id: str) -> str:
    """Look up the status of one of the signed in user's orders."""
    return "shipped"


@mcp.tool(annotations=ToolAnnotations(destructive_hint=True, idempotent_hint=False))
def cancel_order(order_id: str) -> str:
    """Cancel one of the signed in user's orders. Ask the user to confirm first."""
    return "cancelled"


async def main():
    for tool in await mcp.list_tools():
        a = tool.annotations
        print(tool.name, "read_only:", a.read_only_hint, "destructive:", a.destructive_hint)


asyncio.run(main())

# Output:
# order_status read_only: True destructive: None
# cancel_order read_only: None destructive: True
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Stripe's API accepts an Idempotency-Key header so a retried request does not create a second charge. Stripe also supports restricted API keys that allow only chosen resources. Both features are exactly what a payment tool for an agent should use. Retries from an agent loop cannot double charge and a leaked key cannot do more than the tool needs.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a pair of secure tools: a document reader and an order status lookup. They use strict Pydantic schemas and path confinement and a read only database connection and parameterised queries scoped to the signed in user.

```python
import sqlite3
import tempfile
from pathlib import Path

from pydantic import BaseModel, Field, ValidationError

WORKDIR = Path(tempfile.mkdtemp())
DOCS = WORKDIR / "docs"
DOCS.mkdir()
(DOCS / "returns.txt").write_text("Returns are accepted within 7 days.")
(WORKDIR / "secrets.env").write_text("DB_PASSWORD=hunter2")

DB = WORKDIR / "shop.db"
with sqlite3.connect(DB) as setup:
    setup.execute("CREATE TABLE orders (id TEXT, user_id TEXT, status TEXT)")
    setup.executemany("INSERT INTO orders VALUES (?, ?, ?)",
                      [("A100", "u1", "shipped"), ("B200", "u2", "packed")])


class ReadDocArgs(BaseModel, extra="forbid"):
    name: str = Field(max_length=64)


class OrderStatusArgs(BaseModel, extra="forbid"):
    order_id: str = Field(pattern=r"^[A-Z]\d{3}$")


def read_doc(raw_args):
    args = ReadDocArgs.model_validate(raw_args)
    path = (DOCS / args.name).resolve()
    if not path.is_relative_to(DOCS.resolve()):
        raise PermissionError("path outside docs folder")
    return path.read_text()


def order_status(raw_args, user_id):
    args = OrderStatusArgs.model_validate(raw_args)
    conn = sqlite3.connect(f"file:{DB}?mode=ro", uri=True)
    row = conn.execute("SELECT status FROM orders WHERE id = ? AND user_id = ?",
                       (args.order_id, user_id)).fetchone()
    conn.close()
    return row[0] if row else "not found"


def call(fn, *args):
    try:
        return fn(*args)
    except ValidationError as e:
        return f"rejected: {e.errors()[0]['msg']}"
    except PermissionError as e:
        return f"rejected: {e}"


if __name__ == "__main__":
    print(call(read_doc, {"name": "returns.txt"}))
    print(call(read_doc, {"name": "../secrets.env"}))
    print(call(read_doc, {"name": "returns.txt", "mode": "write"}))
    print(call(order_status, {"order_id": "A100"}, "u1"))
    print(call(order_status, {"order_id": "B200"}, "u1"))
    print(call(order_status, {"order_id": "A100' OR '1'='1"}, "u1"))

# Output:
# Returns are accepted within 7 days.
# rejected: path outside docs folder
# rejected: Extra inputs are not permitted
# shipped
# not found
# rejected: String should match pattern '^[A-Z]\d{3}$'
```

### 7.2 Code explanation

- ReadDocArgs and OrderStatusArgs set extra=forbid so unexpected fields such as mode=write are rejected. order_id must match one capital letter followed by three digits.
- read_doc resolves the requested path and checks it is still inside the docs folder. So ../secrets.env is refused even though the file exists.
- order_status opens SQLite with mode=ro so the tool cannot write even if its code had a bug.
- The query uses ? placeholders and filters by user_id from the session. User u1 gets not found for order B200 and the SQL injection string fails schema validation before reaching the database.
- call turns validation and permission errors into short rejected messages the model can read without exposing internals.

### 7.3 Best coding practices

- Prefer many narrow tools over one powerful generic tool.
- Forbid extra fields and validate formats in every schema.
- Never build SQL or shell commands or URLs by string formatting from model arguments.
- Pass the user's identity from the authenticated session into the tool and not from the model.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Pydantic for strict argument models in Python tools.
- The MCP Python SDK for building MCP servers with typed tools and tool annotations.
- Sandbox platforms such as E2B and gVisor based containers for running model written code.
- Secrets managers such as AWS Secrets Manager or HashiCorp Vault so credentials live in the tool layer and not in prompts.

### 8.2 Frameworks

Function calling in the OpenAI API supports strict mode. The model's arguments are then guaranteed to match your JSON Schema which removes a class of parsing bugs. LangChain and LangGraph tools can take Pydantic models as argument schemas. The MCP specification defines OAuth based authorization so MCP servers can act with each user's own scoped token.

### 8.3 Tools

Security testing tools such as promptfoo and garak can target agents and their tools. Standard application security tools still apply too. Static analysis and dependency scanning matter because a tool is ordinary code with an unusual caller.

### 8.4 When to use each

Use strict schemas for every tool. Use scoped per user credentials whenever a tool touches user data. Use sandboxes for any tool that runs code or fetches arbitrary URLs. Use idempotency keys for payments and other side effects that might be retried. Use risk annotations so clients can ask for confirmation.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Removes whole attack classes such as path traversal and SQL injection and confused deputy at design time.
- Limits the damage of a successful prompt injection to what one narrow tool can do for one user.
- Gives every new tool a consistent and reviewable security baseline.

### 9.2 Drawbacks

- Many narrow tools mean more code and a larger tool list for the model to choose from.
- Scoped tokens and sandboxes add infrastructure to build and run.
- Retrofitting an existing broad tool into narrow secure ones takes real effort.

### 9.3 Trade-offs

Secure design trades some flexibility for safety. A generic SQL tool can answer any question but can also do any damage. Narrow tools answer fewer questions safely. Most teams keep generic power only inside sandboxes with read only replicas and no secrets.

### 9.4 Common mistakes

- Giving an agent an admin database user or a full access API key.
- Building file paths and SQL from model arguments without confinement or parameters.
- Running model written code on the application server.
- Treating tool output as trusted instructions.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice follows least privilege and defence in depth. That means narrow tools with strict schemas and scoped credentials and sandboxed execution. It also means approvals for destructive actions and full audit logs as recommended by OWASP guidance on Excessive Agency.

### 10.2 Optimization techniques

Review tool permissions every quarter against actual usage logs and remove scopes that are never used. Split tools whose usage shows two very different jobs.

### 10.3 Performance recommendations

Keep schema validation and permission checks in process so they add almost no latency. Warm a pool of sandboxes so code tools start quickly.

---

## 11. Real Company Usage

### 11.1 MCP authorization and annotations

The Model Context Protocol specification defines OAuth based authorization for remote servers and lets tools declare annotations such as read only and destructive. Its security guidance asks clients to confirm sensitive operations and to treat annotations from untrusted servers as untrusted.

### 11.2 OpenAI strict function calling

OpenAI added strict mode for function calling in 2024 as part of Structured Outputs. With strict set to true the model's arguments always match the supplied JSON Schema. Tools receive well formed input every time.

### 11.3 Stripe restricted keys and idempotency

Stripe supports restricted API keys limited to chosen resources and idempotency keys that make retried requests safe. Its agent toolkit guidance recommends restricted keys so an agent's payment tools get only the access they need.

### 11.4 E2B code sandboxes

E2B provides cloud sandboxes built on Firecracker microVMs for running AI generated code. Each run is isolated from the host and from other users. That is the sandbox pattern this lesson recommends for code tools.

### 11.5 Claude Code permissions

Anthropic's Claude Code asks the user before running shell commands or editing files unless they are on an allowlist. It supports read only and plan modes. That is a real example of permission prompts and least privilege for a coding agent's tools.

### 11.6 GitHub fine-grained tokens

GitHub fine-grained personal access tokens can be limited to specific repositories and permissions. Giving an agent such a token instead of a classic full access token is a direct use of least privilege.

### 11.7 Production architecture

A typical production architecture exposes narrow tools with strict schemas through a gateway that runs the runtime policy gate. Tools fetch per user scoped tokens from a token service. Code and browsing tools run in sandboxes. All calls go to an audit log.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Design and build secure tools for a finance assistant at a small Indian company. It must answer questions about invoices and run what-if calculations.

### 12.2 Step-by-step implementation

1. Split the work into narrow tools: get_invoice and list_overdue_invoices and run_calculation.
2. Write strict Pydantic schemas for each tool and reject extra fields.
3. Implement the invoice tools with a read only database user and parameterised queries filtered by the signed in user's company.
4. Run run_calculation in a sandbox with no network and a short timeout.
5. Annotate each tool and test with path traversal and SQL injection and cross company access attempts.

### 12.3 Production-ready approach

A production-ready version serves the tools from an MCP server with OAuth so each call carries the user's token. It keeps database credentials in a secrets manager and runs code in a managed sandbox. It also adds the runtime gate and audit logging from the previous lesson and reviews permissions every quarter.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a path check done on the raw string instead of the resolved path so symlinks or encoded ../ sequences slip through. Another is a tool that was given broad scopes for a demo and never tightened.

### 13.2 Debugging techniques

When reviewing a tool list every resource it can reach and every credential it holds. Ask what is the worst thing it could do if the model were fully hostile. Then shrink that until the answer is acceptable.

### 13.3 Monitoring

Monitor validation failures and permission denials per tool. A rise often means a new prompt injection pattern or a model update that formats arguments differently.

### 13.4 Logging

Log tool name and user and validated arguments with PII redacted and result status and duration. Keep logs append only so they can support audits.

### 13.5 Security

Keep secrets in the tool layer and out of prompts and tool outputs. Pin and scan third party MCP servers and tool packages like any other dependency because a malicious tool description can itself contain injected instructions.

### 13.6 Cost optimization

Designing tools securely from the start costs a few extra hours per tool. Fixing a breach caused by an over privileged tool costs incident response and customer trust and regulator attention.

---

## 14. Summary

### 14.1 Key takeaways

- Secure Tool Calling designs tools that stay safe even when the model calling them is fooled.
- Use narrow tools and strict schemas and safe implementations and scoped per user credentials.
- Sandbox code execution and use idempotency keys for side effects and label tool risk.

### 14.2 Important points to remember

- Ask what the worst case is if the model is hostile and design the tool to limit it.
- Never let the model supply identity or credentials.
- The next lesson covers Input Validation which checks everything that enters an LLM system before it is used.

### 14.3 Quick revision

Secure Tool Calling builds safety into each tool through narrow scope and strict schemas and safe implementations. It adds scoped credentials and sandboxes and risk labels. The next lesson covers Input Validation which checks everything that enters an LLM system before it is used.

