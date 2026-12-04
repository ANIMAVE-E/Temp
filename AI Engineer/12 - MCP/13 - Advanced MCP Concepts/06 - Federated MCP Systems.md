# Federated MCP Systems

*AI Engineer › MCP › Advanced MCP Concepts* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/federated-mcp-systems

The previous lesson covered context sharing passing shared state across tools. This lesson covers federated MCP systems where servers owned by different independent organizations are connected together behind a unified interface.

![Organization A's servers and organization B's servers connected through a federation bridge that a client uses as if they were unified](../images/federated-mcp-systems/1785831896149-796420506.png)

*This is exactly what a federated MCP system does: it lets independently owned servers work together for a client without merging them into one organization's infrastructure.*

---

## 1. Introduction

### 1.1 What is it?

A federated MCP system connects MCP servers that belong to different independent organisations so one client can use them together. Each organisation keeps running and securing its own servers. A bridge or gateway on the client side decides which partner tools are visible and which calls are allowed. It then forwards those calls with credentials the partner has agreed to accept.

### 1.2 Why does it exist?

Useful capabilities are spread across companies. A retailer's assistant needs a courier's tracking data and a bank's assistant needs a credit bureau's checks. Neither side will hand over its database or merge infrastructure. Each side can however expose a small set of MCP tools to named partners under a written agreement.

### 1.3 Why should you learn it?

Many companies now publish remote MCP servers that outside clients connect to with OAuth. Once your assistant uses servers you do not own you are building a federated system whether you call it that or not. You then need clear answers to who may call what and with which token and how it is audited.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Airlines from different companies can share a single frequent flyer alliance letting a traveler book flights across all of them through one unified experience even though each airline remains independently owned. Federation gives MCP servers this same kind of cooperation across organizations.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Two partner companies each running their own MCP servers cannot simply merge their infrastructure but a client may still need to use tools from both federation solves this by connecting the two through a trusted bridge instead of consolidation.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Multi-server orchestration covered earlier in this module generally assumes one organization's servers federation extends that idea across organizational boundaries with explicit trust agreements.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Federation bridge | A gateway that routes requests from your clients to servers owned by other organisations and enforces policy |
| Trust agreement | An explicit and expiring record of which partner tools a caller may use |
| Cross org routing | Sending a request to the right organisation's server often based on a namespaced tool name such as logistics.track_shipment |
| OAuth 2.1 access token | The credential a remote MCP server checks on every request under the MCP authorization spec |
| Audience | The service a token was issued for. A server must reject tokens issued for anyone else |
| Token passthrough | Forwarding a token received from one party straight to another server. The MCP security guidance forbids it |

### 3.2 Fundamental principles

Inside one company servers share an identity provider and a network and a security team. Across companies none of that is shared. So federation rests on three rules. Every partner is named explicitly and nothing is trusted by default. Every token is checked for issuer and audience and scope. Every call is logged on both sides so either party can audit what happened.

![Servers all owned by one organization compared with servers federated across multiple organizations](../images/federated-mcp-systems/1785831898633-570368115.png)

*This comparison is exactly why federation needs its own concepts: crossing an organizational boundary introduces trust and routing concerns that a single-organization setup does not have.*

### 3.3 Important components

- The federation bridge covered in this lesson as what routes requests across organizational boundaries.
- Trust agreements covered here as the explicit permission for cross-organization access.
- Cross-org routing covered here as directing a request to the right organization's server.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A client sends a request to a federation bridge rather than directly to a specific organization's server.
> - The bridge checks whether a trust agreement permits this cross-organization request.
> - If permitted the bridge routes the request to the correct organization's server.
> - The result is returned to the client through the same unified interface.

### 4.2 Internal processing

The client calls a namespaced tool on the bridge. The bridge splits the name into partner and tool and looks up the agreement for this caller and partner. It checks that the agreement has not expired and that the tool is on its list. It then gets a token that the partner's authorization server issued for the partner's server and makes the MCP call. The result goes back to the client and the decision is written to an audit log.

![A client sending a request to a federation bridge the bridge routing to the correct organization's server and returning the result](../images/federated-mcp-systems/1785831900845-884284226.png)

*This flow is exactly the standard federation pattern letting a client interact with multiple organizations' servers without needing to know their individual details.*

### 4.3 Data flow

A request is allowed only when an agreement exists and has not expired and names the tool. Everything else is denied with a clear reason. The bridge must never forward the end user's token from your own identity provider to the partner. It uses credentials issued for the partner's server so the partner can verify the audience.

![A cross-organization request being verified against a trust agreement allowed if it exists and denied otherwise](../images/federated-mcp-systems/1785831902878-399361621.png)

*This is exactly why trust agreements matter: federation only works safely when access across organizational boundaries is explicit not assumed.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A client talks to a federation bridge that routes requests to servers owned by three separate organizations.

![A client talking to a federation bridge that routes to servers owned by three separate organizations](../images/federated-mcp-systems/1785831904910-661153457.png)

*This end-to-end view is exactly how federated MCP systems fit within the broader advanced MCP architecture covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers distributed MCP architectures which spread servers across many machines and regions.
- This extends multi-server orchestration and dynamic server discovery from earlier in this module across organisational boundaries.
- It depends on the OAuth and Secure Communication lessons in the Authentication & Security module since cross organisation trust is built on both.

### 5.3 Scalability considerations

The bridge sits on the path of every partner call so it should be stateless and run as several replicas. Cache partner tool lists and access tokens until they expire. Apply rate limits per partner so one slow or noisy partner cannot exhaust the bridge for everyone else.

### 5.4 Where it fits in production

Production systems use federation when independent organizations need to expose specific MCP capabilities to each other under clear limited trust.

---

## 6. Examples

### 6.1 Beginner example

A bridge reads the partner prefix of a namespaced tool name and routes only to partners it has an agreement with.

```python
ROUTES = {
    "logistics": "https://mcp.shipfast.example/mcp",
    "retail": "https://mcp.kiranakart.example/mcp",
}
TRUSTED_PARTNERS = {"logistics"}


def route(tool_name):
    partner, _, tool = tool_name.partition(".")
    if partner not in TRUSTED_PARTNERS:
        return f"denied: no trust agreement with {partner}"
    return f"send {tool} to {ROUTES[partner]}"


print(route("logistics.track_shipment"))
print(route("retail.check_stock"))
```

Output:

```text
send track_shipment to https://mcp.shipfast.example/mcp
denied: no trust agreement with retail
```

### 6.2 Intermediate example

On the receiving side the partner's server checks every incoming token. It accepts only tokens from a federated issuer that were issued for its own audience and carry the needed scope. The claims are hardcoded here so the example runs offline. A real server would verify a signed JWT with a library such as PyJWT or call the issuer's introspection endpoint.

```python
import time

TOKENS = {
    "tok-a1": {"iss": "https://auth.shipfast.example", "aud": "https://bridge.acme.example", "scope": "logistics:read", "exp": time.time() + 600},
    "tok-b2": {"iss": "https://auth.shipfast.example", "aud": "https://api.other.example", "scope": "logistics:read", "exp": time.time() + 600},
    "tok-c3": {"iss": "https://auth.random.example", "aud": "https://bridge.acme.example", "scope": "logistics:read", "exp": time.time() + 600},
}
TRUSTED_ISSUERS = {"https://auth.shipfast.example"}
OUR_AUDIENCE = "https://bridge.acme.example"


def verify(token_id, needed_scope):
    claims = TOKENS.get(token_id)
    if claims is None:
        return "reject: unknown token"
    if claims["iss"] not in TRUSTED_ISSUERS:
        return "reject: issuer not federated"
    if claims["aud"] != OUR_AUDIENCE:
        return "reject: token was issued for another service"
    if claims["exp"] < time.time():
        return "reject: expired"
    if needed_scope not in claims["scope"].split():
        return "reject: missing scope"
    return "accept"


for token_id in ["tok-a1", "tok-b2", "tok-c3"]:
    print(token_id, verify(token_id, "logistics:read"))
```

Output:

```text
tok-a1 accept
tok-b2 reject: token was issued for another service
tok-c3 reject: issuer not federated
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production federation connects a logistics company's MCP servers with a retail partner's MCP servers letting an AI assistant check inventory and shipping status across both organizations through one unified interface.

---

## 7. Code Implementation

### 7.1 Complete implementation

The bridge below uses the MCP Python SDK 2.x. Two partner organisations each run their own MCPServer. The bridge holds expiring agreements that list allowed tools per caller and partner. It filters the partner's tool list so the model only sees allowed tools and it checks every call and writes an audit line.

```python
import asyncio
from datetime import date

from mcp import Client
from mcp.server.mcpserver import MCPServer

logistics = MCPServer("shipfast-logistics")
retail = MCPServer("kiranakart-retail")


@logistics.tool()
def track_shipment(awb: str) -> str:
    """Return the status of a shipment."""
    return f"{awb}: out for delivery in Pune"


@logistics.tool()
def driver_phone(awb: str) -> str:
    """Return the phone number of the driver carrying a shipment."""
    return "+91 98xxxxxx10"


@retail.tool()
def check_stock(sku: str) -> int:
    """Return units in stock for a product."""
    return {"RICE-5KG": 42}.get(sku, 0)


AGREEMENTS = {
    ("acme-assistant", "logistics"): {"tools": {"track_shipment"}, "expires": date(2027, 3, 31)},
    ("acme-assistant", "retail"): {"tools": {"check_stock"}, "expires": date(2026, 6, 30)},
}
PARTNERS = {"logistics": logistics, "retail": retail}


class FederationBridge:
    def __init__(self, today: date):
        self.today = today
        self.audit = []

    def _allowed(self, caller, partner, tool):
        rule = AGREEMENTS.get((caller, partner))
        if rule is None:
            return False, "no agreement"
        if rule["expires"] < self.today:
            return False, "agreement expired"
        if tool is not None and tool not in rule["tools"]:
            return False, "tool not in agreement"
        return True, "ok"

    async def list_tools(self, caller, partner):
        ok, _ = self._allowed(caller, partner, None)
        if not ok:
            return []
        async with Client(PARTNERS[partner]) as client:
            tools = (await client.list_tools()).tools
        allowed = AGREEMENTS[(caller, partner)]["tools"]
        return [f"{partner}.{t.name}" for t in tools if t.name in allowed]

    async def call(self, caller, partner, tool, arguments):
        ok, reason = self._allowed(caller, partner, tool)
        self.audit.append(f"{caller} -> {partner}.{tool}: {reason}")
        if not ok:
            return f"DENIED ({reason})"
        async with Client(PARTNERS[partner]) as client:
            result = await client.call_tool(tool, arguments)
        return result.content[0].text


async def main():
    bridge = FederationBridge(today=date(2026, 11, 30))
    print("visible:", await bridge.list_tools("acme-assistant", "logistics"))
    print(await bridge.call("acme-assistant", "logistics", "track_shipment", {"awb": "AWB778"}))
    print(await bridge.call("acme-assistant", "logistics", "driver_phone", {"awb": "AWB778"}))
    print(await bridge.call("acme-assistant", "retail", "check_stock", {"sku": "RICE-5KG"}))
    print(await bridge.call("unknown-bot", "retail", "check_stock", {"sku": "RICE-5KG"}))
    print("audit log:")
    for line in bridge.audit:
        print(" ", line)


if __name__ == "__main__":
    asyncio.run(main())
```

Output:

```text
visible: ['logistics.track_shipment']
AWB778: out for delivery in Pune
DENIED (tool not in agreement)
DENIED (agreement expired)
DENIED (no agreement)
audit log:
  acme-assistant -> logistics.track_shipment: ok
  acme-assistant -> logistics.driver_phone: tool not in agreement
  acme-assistant -> retail.check_stock: agreement expired
  unknown-bot -> retail.check_stock: no agreement
```

### 7.2 Code explanation

- AGREEMENTS maps a caller and partner pair to the tools it may use and an expiry date.
- list_tools connects to the partner with the SDK Client and hides tools outside the agreement so the model never sees driver_phone.
- call checks the agreement before connecting and returns a clear reason when it denies.
- Every decision is appended to the audit list including denials which matter most in a review.
- Here the caller name is a plain argument. In production it must come from a verified token and the bridge connects to the partner over Streamable HTTP with a partner issued token.

### 7.3 Best coding practices

- Check the agreement before every cross organisation call and also filter the tool list.
- Give agreements an expiry date and an owner on each side.
- Never pass a user's token through to a partner server. Use credentials issued for that server.
- Namespace partner tools so two partners with a tool called search do not collide.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- API gateways such as Kong and Envoy and cloud gateways that add authentication and rate limits and routing per partner.
- OAuth 2.1 and OpenID Connect providers such as Keycloak and Okta and Microsoft Entra ID that issue and verify tokens.
- PyJWT and Authlib in Python for verifying signed tokens on the receiving server.

### 8.2 Frameworks

MCP gateways put a single policy point in front of many remote MCP servers. Cloud offerings such as Amazon Bedrock AgentCore Gateway handle inbound and outbound authentication for tools so each team does not build its own.

### 8.3 Tools

OpenTelemetry tracing across the bridge and the partner shows where a slow call spent its time. Dashboards per partner should show call volume and error rate and denial rate.

### 8.4 When to use each

Use a small bridge with a static agreement file for one or two partners. Move to a managed gateway with a proper identity provider once partners and tools multiply and agreements change every month.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Federation enables cross-organization collaboration without merging infrastructure.
- Explicit trust agreements keep cross-organization access controlled and auditable.

### 9.2 Drawbacks

- Federation adds real complexity in managing trust agreements across multiple organizations.
- A federation bridge becomes a critical shared dependency for all connected organizations.

### 9.3 Trade-offs

Federated MCP systems trade some added coordination complexity for genuine cross-organization collaboration without full infrastructure consolidation.

### 9.4 Common mistakes

- Assuming trust implicitly instead of requiring an explicit verifiable agreement.
- Letting the federation bridge become a single point of failure without proper redundancy.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice requires explicit auditable trust agreements for any cross-organization access never implicit trust.

### 10.2 Optimization techniques

Cache trust agreement lookups where safe since they change far less often than the requests checking against them.

### 10.3 Performance recommendations

Keep the federation bridge lightweight and focused purely on routing and trust enforcement not business logic.

---

## 11. Real Company Usage

### 11.1 Google

Google introduced the Agent2Agent protocol in 2025 and later moved it to the Linux Foundation. It lets agents built by different vendors find each other through published agent cards which is federation at the agent level.

### 11.2 OpenAI

OpenAI's Apps SDK for ChatGPT is built on MCP so third party companies run their own MCP servers and ChatGPT connects to them across organisational boundaries.

### 11.3 Agentic AI Foundation

In December 2025 MCP was placed under the Agentic AI Foundation at the Linux Foundation so no single company controls the protocol that federated servers rely on.

### 11.4 Stripe and Atlassian

Companies such as Stripe and Atlassian run official remote MCP servers. Customers connect their own AI clients to them with OAuth and each company keeps full control of its data and permissions.

### 11.5 Amazon

Amazon Bedrock AgentCore Gateway exposes existing APIs and Lambda functions as MCP tools and manages authentication for incoming agent calls and for outgoing calls to third party services.

### 11.6 Microsoft

Microsoft Entra B2B collaboration lets users from a partner organisation sign in to your apps with their home identity which is the identity federation that cross organisation MCP access builds on.

### 11.7 Production architecture

A typical production federation uses a dedicated bridge explicit trust agreements and strong authentication for every cross-organization request.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small federation bridge that enforces trust agreements between simulated organizations.

### 12.2 Step-by-step implementation

1. Define trust agreements between a few simulated organizations.
2. Implement simple server functions for each partner organization.
3. Implement a federated_request function checking trust before routing.
4. Test both a trusted request succeeding and an untrusted one being denied.

### 12.3 Production-ready approach

A production-ready approach uses strong cross-organization authentication explicit and auditable trust agreements and a resilient redundant federation bridge.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a stale or misconfigured trust agreement allowing access that should have been revoked.

### 13.2 Debugging techniques

When investigating an unexpected cross-organization denial or approval check the trust agreement configuration directly rather than assuming routing logic is at fault.

### 13.3 Monitoring

Track cross-organization request volume and denial rates since spikes can reveal misuse or misconfiguration.

### 13.4 Logging

Log every cross-organization request including which trust agreement it was checked against and the outcome.

### 13.5 Security

Regularly review and expire agreements that are no longer needed. Treat tool descriptions and results from a partner as untrusted input because a compromised partner can try to steer your model through them. Never forward your users' tokens to a partner server.

### 13.6 Cost optimization

Caching trust agreement lookups reduces overhead on the federation bridge without weakening its security guarantees.

---

## 14. Summary

### 14.1 Key takeaways

- Federated MCP systems connect independently owned servers across organizational boundaries.
- A federation bridge routes requests enforcing explicit trust agreements between organizations.
- Federation enables collaboration without requiring organizations to merge their infrastructure.

### 14.2 Important points to remember

- Always require explicit auditable trust agreements for cross-organization access.
- Keep the federation bridge focused on routing and trust enforcement.
- The next lesson covers distributed MCP architectures spreading servers across many machines.

### 14.3 Quick revision

Federated MCP systems connect independently owned servers through a bridge that enforces explicit trust agreements enabling cross-organization collaboration without infrastructure consolidation. The next lesson covers distributed MCP architectures spreading servers across many machines.

