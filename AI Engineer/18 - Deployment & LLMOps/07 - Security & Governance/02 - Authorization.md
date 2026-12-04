# Authorization in MCP

*AI Engineer › Deployment & LLMOps › Security & Governance* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/authorization

Module 11 finished the client side of MCP. Module 12 now turns to security. Authentication proves who a client is usually with a token or an API key. This lesson covers authorization which decides what that already authenticated client is allowed to do.

![An authenticated client having its allowed actions checked resulting in the specific action being allowed or denied](../images/authorization/1785830284796-595319595.png)

*This is exactly what authorization does: deciding what a known authenticated client is actually permitted to do.*

---

## 1. Introduction

### 1.1 What is it?

Authorization is the process of deciding what actions an already authenticated client is actually permitted to perform on a server.

### 1.2 Why does it exist?

Authorization exists because knowing who someone is does not tell you what they should be allowed to do. A support dashboard and an admin console may both log in successfully but only one of them should be able to cancel orders.

### 1.3 Why should you learn it?

This lesson formalizes the risk-based access patterns already introduced through tool permissions in Module 7 and resource security in Module 6 now at a full system level.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A verified employee badge proves who someone is but different badges still grant access to different areas of a building. Authorization gives a server this same fine-grained control over what an already-verified client can actually access.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An authenticated internal application should not automatically have permission to delete production data just because it successfully proved its identity authorization is what enforces this additional boundary.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without authorization every authenticated client would have unrestricted access to everything a server offers regardless of whether that access is actually appropriate.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Authorization | Deciding what an authenticated client is allowed to do |
| Scope | A named permission such as orders:read that a token carries |
| Access token | The credential a client sends as Authorization: Bearer on every HTTP request |
| Authorization server | The service that issues tokens. In MCP it can be separate from the MCP server |
| Resource server | The MCP server itself. It checks every token and its scopes before doing any work |
| Authorization check | The verification performed before allowing a specific action |

### 3.2 Fundamental principles

Authentication establishes who you are and authorization building directly on that established identity determines what you can do.

![Authentication as who are you leading to authorization as what can you do](../images/authorization/1785830286768-379138645.png)

*This sequential relationship is exactly why authorization always comes after authentication since you need to know who someone is before deciding what they can do.*

### 3.3 Important components

- Scope covered in this lesson as the specific set of permitted actions.
- Authorization checks covered here as verification performed before every sensitive action.
- Per-client scoping covered here as different clients having different levels of access.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A client already authenticated requests a specific action.
> - The server checks this client's scope its permitted set of actions.
> - If the requested action falls within that scope it proceeds.
> - If not the server rejects the request with a clear authorization error.

### 4.2 Internal processing

Different clients can be scoped differently with client A restricted to read-only access while client B can both read and write.

![Client A scoped to read only and client B scoped to read and write](../images/authorization/1785830288444-782159947.png)

*This scoping is exactly the practical mechanism for the risk-based access control already introduced through tool permissions in Module 7.*

### 4.3 Data flow

Every request then passes through an authorization check. It proceeds if allowed and is rejected if denied which matches the tool permission check from Module 7. Checks happen per tool call and not only once at login because one token can be allowed to read but not to write.

![A request going through an authorization check either proceeding if allowed or being rejected if denied](../images/authorization/1785830290021-504747648.png)

*This checkpoint is exactly the practical system-level implementation of the tool permission checks first covered back in Module 7.*

For MCP servers that use HTTP the specification builds authorization on OAuth 2.1. The MCP server acts as a resource server. A request without a valid token gets HTTP 401 with a WWW-Authenticate header that points to the server's protected resource metadata. That metadata tells the client which authorization server to use. A valid token that lacks a needed scope gets HTTP 403 with an insufficient_scope error. The server must also check that the token was issued for this server and must not pass the token on to other services. Servers that run over stdio do not use this flow. They take credentials from their environment instead.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An authorization layer sits between an authenticated client and the server's actual execution logic ensuring only permitted actions actually run.

![An authenticated client going through an authorization layer to a server that executes only permitted actions](../images/authorization/1785830291600-264136439.png)

*This end-to-end view is exactly how authorization fits within the broader security architecture covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers OAuth the standard protocol MCP uses to issue and refresh these access tokens.
- This connects directly to tool permissions covered in Module 7 and resource security covered in Module 6 both applying this same authorization principle.
- It also connects to permission management later in this module which covers how scopes are granted and reviewed over time.

### 5.3 Scalability considerations

Efficient authorization checks matter as a server scales to serve many clients with varying levels of permitted access.

### 5.4 Where it fits in production

Every production server exposing sensitive tools or data relies on authorization to enforce appropriate access boundaries beyond simple authentication.

---

## 6. Examples

### 6.1 Beginner example

Scope based authorization in plain Python. Each client is granted a set of scopes and every action checks for the one it needs. Unknown clients get nothing by default.

```python
CLIENT_SCOPES = {
    "reporting-app": {"orders:read"},
    "admin-app": {"orders:read", "orders:write"},
}


def authorize(client_id: str, needed_scope: str) -> None:
    granted = CLIENT_SCOPES.get(client_id, set())
    if needed_scope not in granted:
        raise PermissionError(f"{client_id} lacks scope {needed_scope}")


for client_id, scope in [("reporting-app", "orders:read"), ("reporting-app", "orders:write"), ("unknown-app", "orders:read")]:
    try:
        authorize(client_id, scope)
        print(f"{client_id} {scope}: allowed")
    except PermissionError as error:
        print(f"{client_id} {scope}: denied ({error})")
```

Output:

```text
reporting-app orders:read: allowed
reporting-app orders:write: denied (reporting-app lacks scope orders:write)
unknown-app orders:read: denied (unknown-app lacks scope orders:read)
```

### 6.2 Intermediate example

A per tool policy for an MCP server. Each tool names the scope it needs. The server can hide tools a client may not use from the tool list and still checks again at call time. A tool with no policy is denied by default.

```python
TOOL_SCOPES = {
    "get_order": "orders:read",
    "list_orders": "orders:read",
    "cancel_order": "orders:write",
    "refund_order": "payments:write",
}


def visible_tools(granted: set[str]) -> list[str]:
    return [tool for tool, scope in TOOL_SCOPES.items() if scope in granted]


def check_call(tool: str, granted: set[str]) -> str:
    needed = TOOL_SCOPES.get(tool)
    if needed is None:
        return f"{tool}: denied, tool has no policy"
    if needed not in granted:
        return f"{tool}: denied, needs {needed}"
    return f"{tool}: allowed"


support_agent = {"orders:read", "orders:write"}
print("tools shown:", visible_tools(support_agent))
for tool in ["cancel_order", "refund_order", "delete_customer"]:
    print(check_call(tool, support_agent))
```

Output:

```text
tools shown: ['get_order', 'list_orders', 'cancel_order']
cancel_order: allowed
refund_order: denied, needs payments:write
delete_customer: denied, tool has no policy
```

Hiding tools keeps the model from even trying them. The second check at call time is still required because a client can send any tool name it likes.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production internal tools server authorizes a read-only reporting application for query access only while a separate administrative application is authorized for both read and write access both authenticated through the same underlying system.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is authorization inside a real MCP server built with the Python SDK 2.x. MCPServer takes a token_verifier and AuthSettings. The SDK rejects requests without a valid token and each tool checks the scopes of the current token with get_access_token. The demo verifier uses a fixed dictionary. A production verifier would validate a JWT signature and its audience or call the authorization server's introspection endpoint.

```python
from mcp.server.auth.middleware.auth_context import get_access_token
from mcp.server.auth.provider import AccessToken
from mcp.server.auth.settings import AuthSettings
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ToolError

TOKENS = {
    "token-reporting": AccessToken(token="token-reporting", client_id="reporting-app", scopes=["orders:read"]),
    "token-admin": AccessToken(token="token-admin", client_id="admin-app", scopes=["orders:read", "orders:write"]),
}


class DemoTokenVerifier:
    async def verify_token(self, token: str) -> AccessToken | None:
        return TOKENS.get(token)


mcp = MCPServer(
    "orders",
    token_verifier=DemoTokenVerifier(),
    auth=AuthSettings(
        issuer_url="https://auth.example.com",
        resource_server_url="http://127.0.0.1:8770/mcp",
        required_scopes=["orders:read"],
    ),
)

ORDERS = {"A101": "packed", "A102": "shipped"}


def require_scope(scope: str) -> str:
    token = get_access_token()
    if token is None or scope not in token.scopes:
        raise ToolError(f"missing scope {scope}")
    return token.client_id


@mcp.tool()
def get_order(order_id: str) -> str:
    """Read the status of an order."""
    require_scope("orders:read")
    return f"{order_id}: {ORDERS.get(order_id, 'not found')}"


@mcp.tool()
def cancel_order(order_id: str) -> str:
    """Cancel an order. Needs the orders:write scope."""
    caller = require_scope("orders:write")
    ORDERS[order_id] = "cancelled"
    return f"{order_id} cancelled by {caller}"


if __name__ == "__main__":
    mcp.run(transport="streamable-http", host="127.0.0.1", port=8770)
```

Run the server with python auth_server.py and then run this client in another terminal.

```python
import asyncio

import httpx2
from mcp import ClientSession
from mcp.client.streamable_http import streamable_http_client

URL = "http://127.0.0.1:8770/mcp"


async def try_as(token: str):
    headers = {"Authorization": f"Bearer {token}"}
    async with httpx2.AsyncClient(headers=headers, timeout=30) as http:
        async with streamable_http_client(URL, http_client=http) as (read, write):
            async with ClientSession(read, write) as session:
                await session.initialize()
                for name in ["get_order", "cancel_order"]:
                    result = await session.call_tool(name, {"order_id": "A101"})
                    status = "denied" if result.is_error else "ok"
                    print(f"{token} {name}: {status} -> {result.content[0].text}")


async def main():
    await try_as("token-reporting")
    await try_as("token-admin")
    async with httpx2.AsyncClient(timeout=30) as http:
        response = await http.post(URL, json={})
        print("no token:", response.status_code, response.headers.get("www-authenticate"))


asyncio.run(main())
```

Output:

```text
token-reporting get_order: ok -> A101: packed
token-reporting cancel_order: denied -> Error executing tool cancel_order: missing scope orders:write
token-admin get_order: ok -> A101: packed
token-admin cancel_order: ok -> A101 cancelled by admin-app
no token: 401 Bearer error="invalid_token", error_description="Authentication required", resource_metadata="http://127.0.0.1:8770/.well-known/oauth-protected-resource/mcp"
```

### 7.2 Code explanation

- token_verifier turns a bearer token into an AccessToken with a client_id and a list of scopes. Returning None makes the SDK answer 401.
- AuthSettings names the authorization server and this server's own URL and the scope every caller needs. The SDK uses them to publish protected resource metadata.
- require_scope reads the current token with get_access_token and raises ToolError when a scope is missing. The client receives a tool result with is_error set and a clear message.
- The reporting token can read but not cancel while the admin token can do both. Both passed the same authentication step.
- The request without a token never reaches a tool. The 401 response points the client to the metadata URL where it can start the OAuth flow.

### 7.3 Best coding practices

- Define narrow scopes such as orders:read and orders:write instead of one scope for everything.
- Check scopes inside every sensitive tool and do not rely on the tool list being filtered.
- Deny by default when a tool or a client has no policy.
- Validate that each token was issued for your server and never forward a client's token to another API.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The MCP Python SDK which provides TokenVerifier and AuthSettings and get_access_token for resource servers.
- JWT libraries such as PyJWT for validating signed tokens and their audience and expiry.
- Policy engines such as Open Policy Agent when rules grow beyond a simple scope table.

### 8.2 Frameworks

Identity providers such as Keycloak or Auth0 or Microsoft Entra ID can act as the authorization server. They issue tokens with scopes and the MCP server only has to verify them.

### 8.3 Tools

Security scanning tools can help verify that authorization checks are actually enforced consistently across every sensitive action.

### 8.4 When to use each

Use simple scope-based authorization for straightforward servers and a dedicated policy management system for more complex multi-tenant deployments.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Authorization enforces fine-grained access boundaries beyond simple identity verification.
- Scoped access lets a server safely serve clients with genuinely different levels of trust.

### 9.2 Drawbacks

- Managing scopes across many clients and actions adds administrative overhead.
- Overly permissive scopes undermine the security benefit authorization is meant to provide.

### 9.3 Trade-offs

Authorization trades some administrative overhead for significantly reduced risk of an authenticated client performing unintended unauthorized actions.

### 9.4 Common mistakes

- Assuming authentication alone is sufficient skipping authorization checks entirely.
- Granting overly broad scopes by default instead of the minimum access genuinely needed.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice grants the minimum necessary scope to each authenticated client following the principle of least privilege.

### 10.2 Optimization techniques

Cache authorization decisions briefly where safe avoiding redundant checks for the same client and action within a short window.

### 10.3 Performance recommendations

Keep authorization checks efficient since they run on the critical path of every sensitive request.

---

## 11. Real Company Usage

### 11.1 MCP specification

The MCP authorization specification defines HTTP based MCP servers as OAuth 2.1 resource servers. It requires protected resource metadata so clients can find the right authorization server and forbids passing client tokens through to other services.

### 11.2 Anthropic

Claude can connect to remote MCP servers as custom connectors. When such a server requires OAuth the user signs in once and Claude sends the issued token with each request so the server can apply its own permissions.

### 11.3 Cloudflare

Cloudflare publishes an open source OAuth provider library for Workers that developers use to add OAuth authorization to remote MCP servers they host on Cloudflare.

### 11.4 GitHub

GitHub's official MCP server can be used with OAuth sign in or a personal access token. What the tools can do follows the permissions of that token so a read only token cannot create issues or push code.

### 11.5 Production architecture

A typical production MCP server delegates sign in to an identity provider and verifies tokens on every request. It maps each tool to a scope and denies by default and logs every decision.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a server with two authenticated clients scoped to different permitted actions.

### 12.2 Step-by-step implementation

1. Build two authenticated clients with different assigned scopes.
2. Attempt a read action with both confirming both succeed.
3. Attempt a write action with both confirming only the appropriately scoped one succeeds.
4. Confirm the denied attempt receives a clear appropriate error.

### 12.3 Production-ready approach

A production-ready approach grants the minimum necessary scope to every client and checks authorization consistently for every sensitive action.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a sensitive action missing an authorization check entirely relying solely on authentication having already occurred.

### 13.2 Debugging techniques

When reviewing a server for safety specifically audit every sensitive action for a genuine authorization check not just authentication.

### 13.3 Monitoring

Track authorization denial rates watching for unusual patterns that might indicate an authenticated client attempting unauthorized actions.

### 13.4 Logging

Log every authorization decision both granted and denied making security-related auditing straightforward.

### 13.5 Security

Never rely on authentication alone always enforce explicit authorization checks for every sensitive action.

### 13.6 Cost optimization

Preventing unintended actions through proper authorization avoids the significant cost of a real security incident.

---

## 14. Summary

### 14.1 Key takeaways

- Authorization decides what an already authenticated client is allowed to do.
- Scoped access lets different clients have different levels of permitted access.
- Every sensitive action needs an explicit authorization check never relying on authentication alone.

### 14.2 Important points to remember

- Authorization always follows authentication since you need to know who someone is first.
- Grant the minimum necessary scope to every authenticated client.
- The next lesson covers OAuth the protocol MCP uses to issue these scoped tokens.

### 14.3 Quick revision

Authorization decides what an already authenticated client is allowed to do using scoped access to enforce the minimum necessary permissions for every sensitive action. The next lesson covers OAuth the protocol MCP uses to issue these scoped tokens.

