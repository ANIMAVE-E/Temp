# Permission Management in MCP

*AI Engineer › MCP › Authentication & Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/permission-management

The previous lesson covered secrets management storing credentials safely. This lesson covers permission management deciding exactly which tools and resources an authenticated identity may use on an MCP server and enforcing that on every call.

![A user assigned a role and that role granting a specific set of permissions](../images/permission-management/1785830770725-832874821.png)

*This is exactly what permission management does: it maps an identity to a role and that role to a precise limited set of allowed actions.*

---

## 1. Introduction

### 1.1 What is it?

Permission management is the practice of defining which actions each identity may perform and checking that before every action runs. In an MCP server an action is usually a tool call or a resource read. A permission is a named right such as tickets.read or tickets.delete.

### 1.2 Why does it exist?

Authentication only proves who is calling. It does not decide what they may do. Without a separate permission layer every signed in user or agent can call every tool. That includes tools that delete data or send money.

### 1.3 Why should you learn it?

An MCP server is often driven by a language model that picks tools on its own. A prompt injection hidden in a web page or an email can try to make the model call a dangerous tool. Server side permission checks are what stop that call when the identity behind the session was never allowed to make it.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A hotel key card opens a guest's own room the gym and the pool but not the manager's office or the cash room. Permission management gives an authenticated identity this same kind of precisely scoped access.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A support assistant connected to a helpdesk system should be able to read tickets and add comments. It should not be able to delete tickets just because it is signed in. Permission management lets the server allow the first two actions and refuse the third even when the model asks for it.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Authentication and authorization covered earlier in this module establish who is calling and the general idea of granting access. Permission management is the concrete layer that maps each identity to an exact list of allowed actions and checks that list on every single call.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Permission | A named right to perform one action such as tickets.read |
| Role | A named bundle of permissions such as viewer or support or admin |
| RBAC | Role based access control. Users get roles and roles grant permissions |
| ABAC | Attribute based access control. The decision also uses attributes of the user and the resource such as team or ticket status |
| Deny by default | Anything not explicitly allowed is refused |
| Least privilege | Give each identity only the permissions it needs and nothing more |

### 3.2 Fundamental principles

All or nothing access grants every action once an identity is authenticated. Fine grained permissions grant only the listed actions. With fine grained permissions a compromised read only account cannot delete anything.

![All-or-nothing access compared with fine-grained specific permissions](../images/permission-management/1785830772987-718007988.png)

*This comparison is exactly why fine-grained permissions matter: they let a server grant only what an identity actually needs not everything by default.*

### 3.3 Important components

- Permissions and roles are defined once in a policy. This can be a dictionary in code or OAuth scopes or rules in a policy engine.
- The identity source tells the server who is calling. In a remote MCP server this is the verified OAuth access token and its scopes.
- The enforcement point is the check that runs before every tool and resource. It refuses anything not explicitly allowed.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The server verifies the caller and learns their role or token scopes.
> - A tool call arrives such as delete_ticket.
> - The enforcement point looks up the permission that tool needs.
> - If the caller holds it the tool runs. If not the server returns a tool error and the tool body never executes.

### 4.2 Internal processing

The check must run on the server. MCP tool annotations such as readOnlyHint and destructiveHint tell a client how risky a tool is so it can ask the user before calling it. The specification says clients must treat these annotations as untrusted hints. They describe a tool. They do not enforce anything.

![A user assigned a role the role mapping to permissions and the server checking permission before each action](../images/permission-management/1785830774784-953789543.png)

*This flow is exactly the standard permission management pattern keeping every action gated behind an explicit permission check.*

### 4.3 Data flow

An action that is not explicitly listed is denied. That matters most when a new tool is added. With deny by default a forgotten permission makes the new tool unusable which is safe and easy to notice. With allow by default it would be open to everyone.

![An unlisted action being denied by default and a listed action being allowed](../images/permission-management/1785830776722-729524490.png)

*This deny-by-default pattern is exactly what keeps a system safe as new actions are added since any action not yet explicitly reviewed stays blocked automatically.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A client calls a tool. The server reads the caller's permissions from the verified token or the role store. It checks the permission that tool needs and either runs the tool or returns an error.

![A client requesting an action the server checking a permission store and allowing or denying the action](../images/permission-management/1785830778498-218293246.png)

*This end-to-end view is exactly how permission management fits within the broader authentication and security architecture covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers sandboxing which limits what tool code can actually touch even after a permission check passes.
- Authorization covered earlier in this module is the general idea. Permission management is the concrete mechanism that carries it out per tool.
- OAuth scopes covered earlier are a natural way to carry permissions inside a token. A tool can simply require a scope.

### 5.3 Scalability considerations

Permission checks run on every call so they must be cheap. A set lookup in memory takes microseconds. If roles live in a database cache the resolved permission set per user for a short time and clear the cache when a role changes.

### 5.4 Where it fits in production

Production MCP servers map every tool to a required permission. Read tools need only a read permission. Write and destructive tools need narrower permissions that few identities hold. Agents usually get read access by default and write access only for approved workflows.

---

## 6. Examples

### 6.1 Beginner example

A role check that denies by default. Notice the unknown user and the unknown permission. Both are denied without any special code.

```python
ROLE_PERMISSIONS = {
    "viewer": {"tickets.read"},
    "support": {"tickets.read", "tickets.comment"},
    "admin": {"tickets.read", "tickets.comment", "tickets.delete"},
}

USER_ROLES = {"asha": "admin", "ravi": "support", "meera": "viewer"}

def is_allowed(user, permission):
    role = USER_ROLES.get(user)
    return permission in ROLE_PERMISSIONS.get(role, set())

checks = [
    ("asha", "tickets.delete"),
    ("ravi", "tickets.comment"),
    ("ravi", "tickets.delete"),
    ("meera", "tickets.comment"),
    ("vikram", "tickets.read"),
    ("asha", "tickets.export"),
]
for user, permission in checks:
    verdict = "allow" if is_allowed(user, permission) else "deny"
    print(f"{user:7} {permission:16} {verdict}")
```

```text
asha    tickets.delete   allow
ravi    tickets.comment  allow
ravi    tickets.delete   deny
meera   tickets.comment  deny
vikram  tickets.read     deny
asha    tickets.export   deny
```

### 6.2 Intermediate example

Roles are not always enough. Here a support agent may comment only on open tickets that belong to their own team. The decision now uses attributes of the user and of the ticket which is attribute based access control.

```python
from dataclasses import dataclass

@dataclass
class Ticket:
    id: int
    team: str
    status: str

@dataclass
class User:
    name: str
    team: str
    permissions: set

def can_comment(user, ticket):
    if "tickets.comment" not in user.permissions:
        return False, "missing tickets.comment"
    if ticket.team != user.team:
        return False, f"ticket belongs to team {ticket.team}"
    if ticket.status == "closed":
        return False, "ticket is closed"
    return True, "ok"

ravi = User("ravi", "billing", {"tickets.read", "tickets.comment"})
tickets = [
    Ticket(101, "billing", "open"),
    Ticket(102, "logistics", "open"),
    Ticket(103, "billing", "closed"),
]
for ticket in tickets:
    allowed, reason = can_comment(ravi, ticket)
    print(ticket.id, "allow:" if allowed else "deny:", reason)
```

```text
101 allow: ok
102 deny: ticket belongs to team logistics
103 deny: ticket is closed
```

Returning the reason with the verdict makes denials easy to debug and easy to log.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A helpdesk MCP server gives most AI agents a viewer role that can only read tickets. A support role can add comments. Only an admin can delete and every delete tool is marked with destructiveHint so the client asks a human before calling it. The server still checks the permission itself because the hint alone protects nothing.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is an MCP server built with the MCP Python SDK 2.x where every tool declares the permission it needs. A small decorator enforces it. In production the permissions come from the verified OAuth token's scopes. For this runnable demo a context variable stands in for the caller's role.

```python
import asyncio
from contextvars import ContextVar
from functools import wraps

from mcp import Client
from mcp.server.auth.middleware.auth_context import get_access_token
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ToolError
from mcp.types import ToolAnnotations

ROLE_PERMISSIONS = {
    "viewer": {"tickets.read"},
    "support": {"tickets.read", "tickets.comment"},
    "admin": {"tickets.read", "tickets.comment", "tickets.delete"},
}

demo_role: ContextVar[str | None] = ContextVar("demo_role", default=None)


def granted_permissions() -> set[str]:
    token = get_access_token()
    if token is not None:
        return set(token.scopes)
    return ROLE_PERMISSIONS.get(demo_role.get(), set())


def requires(permission):
    def decorator(func):
        @wraps(func)
        def wrapper(*args, **kwargs):
            if permission not in granted_permissions():
                raise ToolError(f"Permission denied: {func.__name__} needs {permission}")
            return func(*args, **kwargs)
        return wrapper
    return decorator


mcp = MCPServer("helpdesk", log_level="WARNING")
TICKETS = {101: "Refund not received", 102: "Wrong item delivered"}


@mcp.tool(annotations=ToolAnnotations(readOnlyHint=True))
@requires("tickets.read")
def read_ticket(ticket_id: int) -> str:
    return TICKETS.get(ticket_id, "not found")


@mcp.tool()
@requires("tickets.comment")
def add_comment(ticket_id: int, text: str) -> str:
    return f"Comment added to {ticket_id}"


@mcp.tool(annotations=ToolAnnotations(destructiveHint=True))
@requires("tickets.delete")
def delete_ticket(ticket_id: int) -> str:
    TICKETS.pop(ticket_id, None)
    return f"Deleted {ticket_id}"


async def main():
    calls = [
        ("read_ticket", {"ticket_id": 101}),
        ("add_comment", {"ticket_id": 101, "text": "Checking with bank"}),
        ("delete_ticket", {"ticket_id": 102}),
    ]
    async with Client(mcp) as client:
        for role in ["viewer", "support", "admin", None]:
            demo_role.set(role)
            for name, args in calls:
                result = await client.call_tool(name, args)
                text = result.content[0].text
                print(f"{str(role):8} {name:14} {'DENIED' if result.is_error else 'ok    '} {text}")


if __name__ == "__main__":
    asyncio.run(main())
```

### 7.2 Code explanation

- ROLE_PERMISSIONS is the policy. Each role maps to a set of permission names.
- granted_permissions reads the scopes from get_access_token() when the server runs behind OAuth. Otherwise it falls back to the demo role. An unknown or missing role gives an empty set so everything is denied.
- requires is the enforcement point. It raises ToolError before the tool body runs. The SDK turns ToolError into a tool result with is_error set to true and the message shown to the client.
- readOnlyHint and destructiveHint only describe the tools to clients. The decorator is what actually protects them.
- Running the file prints a full permission matrix.

```text
viewer   read_ticket    ok     Refund not received
viewer   add_comment    DENIED Error executing tool add_comment: Permission denied: add_comment needs tickets.comment
viewer   delete_ticket  DENIED Error executing tool delete_ticket: Permission denied: delete_ticket needs tickets.delete
support  read_ticket    ok     Refund not received
support  add_comment    ok     Comment added to 101
support  delete_ticket  DENIED Error executing tool delete_ticket: Permission denied: delete_ticket needs tickets.delete
admin    read_ticket    ok     Refund not received
admin    add_comment    ok     Comment added to 101
admin    delete_ticket  ok     Deleted 102
None     read_ticket    DENIED Error executing tool read_ticket: Permission denied: read_ticket needs tickets.read
None     add_comment    DENIED Error executing tool add_comment: Permission denied: add_comment needs tickets.comment
None     delete_ticket  DENIED Error executing tool delete_ticket: Permission denied: delete_ticket needs tickets.delete
```

### 7.3 Best coding practices

- Deny by default. A missing role or permission must mean no.
- Name permissions after specific actions such as tickets.delete rather than broad words like write.
- Check permissions on the server for every tool and resource. Never rely on the client or on tool annotations.
- Never take the role from a tool argument. The model controls arguments so it could simply claim to be admin.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Casbin (pycasbin) for RBAC and ABAC models defined in a config file.
- Open Policy Agent with its Rego language and Cedar from AWS for policies kept outside the application code.
- OpenFGA and SpiceDB for relationship based checks such as can this user edit this document.

### 8.2 Frameworks

Identity providers such as Auth0 and Okta and Microsoft Entra ID and Keycloak manage roles and can put them into tokens as scopes or claims. The MCP server then only has to read the verified token.

### 8.3 Tools

Cloud consoles have access analyzers that show which identities hold which permissions. For your own server a simple script that prints the role to permission table is often enough for a periodic review.

### 8.4 When to use each

Use a role dictionary in code for a small server with a few tools. Move to a policy engine such as OPA or Cedar or Casbin when rules depend on many attributes or when several services must share the same policy.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A compromised or misled identity can only do what its permissions allow.
- Roles make it easy to see who can do what across the server.
- Server side checks stop prompt injected tool calls that the identity was never allowed to make.

### 9.2 Drawbacks

- Very fine permissions become hard to manage as tools and users grow.
- Overlapping roles can grant more than anyone intended.

### 9.3 Trade-offs

Permission management costs some upfront design and occasional reviews. In return access stays narrow and predictable as the server grows.

### 9.4 Common mistakes

- Giving every agent an admin role because it is easier during development.
- Allowing by default so new tools are open until someone remembers to protect them.
- Trusting readOnlyHint or a role passed in a tool argument as if it were a real check.

---

## 10. Best Practices

### 10.1 Industry standards

The principle of least privilege is the baseline in OWASP guidance and in every major cloud's IAM best practices. Grant the minimum permissions needed and review them regularly.

### 10.2 Optimization techniques

Resolve a user's roles into a flat set of permissions once per session or per token and reuse that set for every call in the session.

### 10.3 Performance recommendations

Keep the check itself to a set lookup or a local policy evaluation. Avoid a database query on every tool call.

---

## 11. Real Company Usage

### 11.1 Where it shows up in practice

- AWS IAM policies are the best known fine grained permission system. Every API action such as s3:GetObject is a separate permission and anything not allowed is denied.
- Kubernetes RBAC binds roles to users and service accounts and grants verbs such as get and list and delete on each resource type.
- GitHub fine grained personal access tokens limit a token to chosen repositories and chosen permissions such as contents read only.
- The MCP specification defines tool annotations such as readOnlyHint and destructiveHint and says clients must treat them as untrusted hints. Enforcement stays on the server.

### 11.2 Production architecture

A typical production MCP server takes the caller's scopes from a verified OAuth token. It maps each tool to one required permission and denies anything unlisted. Destructive tools are marked so clients ask a human first.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a helpdesk MCP server where each tool declares the permission it needs and confirm that deny by default works for unknown roles.

### 12.2 Step-by-step implementation

1. Define three roles and the permissions each one holds.
2. Write a requires decorator that raises ToolError when the caller lacks the permission.
3. Register a read tool and a comment tool and a delete tool and mark them with suitable annotations.
4. Call every tool as every role and as no role and check the result matrix.

### 12.3 Production-ready approach

A production ready version reads permissions from OAuth scopes or a policy engine. It adds attribute checks such as team and ticket status where roles are not enough. It logs every denial and reviews roles every quarter.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a broad role given during testing that reaches production unchanged. Another is a new tool added without any requires check so it is open to everyone.

### 13.2 Debugging techniques

When a call is denied unexpectedly print the caller's resolved permission set and the permission the tool requires. Most problems are a typo in a permission name or a token issued without the needed scope.

### 13.3 Monitoring

Track denied calls per identity and per tool. A spike can mean a broken deployment or a model being pushed by injected text to call tools it should not.

### 13.4 Logging

Log every decision with the identity and the tool and the permission and the verdict and the reason. This becomes the input for the auditing lesson later in this module.

### 13.5 Security

Deny by default and never trust the client or the model to enforce permissions. Remove permissions nobody uses during regular reviews.

### 13.6 Cost optimization

Narrow permissions shrink the blast radius of a compromised identity. That directly lowers the cost of any incident.

---

## 14. Summary

### 14.1 Key takeaways

- Permission management decides exactly which tools and resources each identity may use.
- Roles bundle permissions and attributes refine the decision when roles are not enough.
- Deny by default and enforce on the server for every call.

### 14.2 Important points to remember

- Follow least privilege and review roles regularly.
- Tool annotations are hints for clients and not a security control.
- The next lesson covers sandboxing which limits what tool code can do after it is allowed to run.

### 14.3 Quick revision

Permission management maps identities to roles and roles to specific permissions. Every tool call is checked on the server with deny by default. Attribute checks cover cases roles cannot express and tool annotations only help clients decide when to ask a human.

