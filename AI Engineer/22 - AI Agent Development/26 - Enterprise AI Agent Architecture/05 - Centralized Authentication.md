# Centralized Authentication

*AI Engineer › AI Agent Development › Enterprise AI Agent Architecture* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-centralized-authentication

Agents act on behalf of people. They read records and send messages and change data. So every action needs a clear answer about which person it serves. In many early setups each agent has its own login screen or uses one shared admin account to reach every system. Passwords are copied around and people who leave keep access. **Centralized authentication** means one identity service signs everyone in. It issues short lived signed tokens that say who the user is and which roles they hold. When an agent calls a tool it exchanges the user token for a narrow token for that tool alone. The tool checks the signature and audience and expiry and then acts only as that user. Disabling a person in one place cuts off every agent at once.

![The user signs in once centrally and gets a signed short token. The agent swaps it for a tool token. The tool checks signature and audience and expiry. It acts only as that user](../images/aad-centralized-authentication/overview.png)

*One sign in and narrow tokens everywhere.*

This lesson covers user identity and agent identity and how delegated tokens work. It also covers what tools must check. A Python example then signs in two workers and lets an HR agent reach a payroll tool for them.

---

## 1. Understanding Central Authentication

These words describe proving who is behind each agent action.

- **Identity provider:** The one service that signs users in and issues tokens.
- **Single sign on:** Signing in once and using many systems with that login.
- **Token:** A signed piece of data that states who someone is and until when.
- **Audience:** The one system that should accept a token.
- **Delegation:** An agent acting for a user with that user's rights and no more.
- **Service identity:** An identity for the agent itself separate from any user.

> 💡 **Think of It Like This**
> 
> Think of the gate office at a mica processing company in Giridih. Workers show their company ID once at the main gate and get a dated day pass.
> 
> A runner fetching records for a worker carries a slip signed by the gate office naming the worker and the counter and valid for one hour. When someone leaves the gate office cancels their ID and every counter stops serving them.
> 
> **The gate office is the identity provider. The day pass is the token and the signed slip for one counter is the delegated token.**

---

## 2. A Real Story: The Admin Account

Giridih is a district in northern Jharkhand known for coal and mica and for the Jain pilgrimage hill of Parasnath.

### 2.1 The Setup

A mining services company in Giridih ran an HR agent that answered staff questions about leave and payroll. To make it easy the agent logged into the payroll database with one admin account. Any staff member who could reach the chat could ask anything. HR head Sunita Hembrom trusted the agent's prompt to refuse improper requests. Developer Ramesh Mahto had planned to add proper logins later.

### 2.2 What Went Wrong

Dispatch supervisor Vikash Soren left the company after a dispute. His chat access was never removed because it was not tied to the company login. Weeks later he asked the agent for the salary list of his old team. The prompt was tricked and the admin account had full rights.

Salaries of three hundred workers were shared in a WhatsApp group. The company had to report the leak and face angry unions.

![The agent logged in with one admin account. A supervisor left the company. He still asked the agent for payroll data. Salaries of 300 workers were exposed](../images/aad-centralized-authentication/shared.png)

*The agent had more rights than any user.*

### 2.3 One Identity Service

Ramesh rebuilt access around the company identity service.

> 💡 **Step by Step**
> 
> - Staff signed in once through the company login.
> - The login issued a signed token with the user and roles and a 15 minute expiry.
> - The HR agent swapped that token for a payroll token naming the user and the agent.
> - The payroll tool checked the signature and audience and expiry and the payroll role.
> - Ramesh deleted the admin account.
> - Leaving staff were disabled once in the identity service.

---

## 3. Who Is Behind Each Request

A good request carries more than one identity.

![Every request carries the user identity and the agent identity and a scope and audience and a short expiry](../images/aad-centralized-authentication/identities.png)

*Know the person and the agent and the limits.*

| Claim | Example | Purpose |
|---|---|---|
| sub | sunita.hembrom | The user the work is for |
| act | { sub: hr-agent } | The agent doing the work |
| roles | payroll | What the user may do |
| aud | payroll-db | The one tool that accepts the token |
| exp | 5 minutes | Limits damage if the token leaks |

> **Golden Rule**
> 
> Never let an agent use an account more powerful than the user it serves. Delegate the user's own rights and nothing extra.

---

## 4. What Every Tool Must Check

Tokens are only safe if tools check them fully.

- **Signature:** The token was issued by the identity service and not edited.
- **Audience:** The token was meant for this tool.
- **Expiry:** The token is still valid.
- **Roles:** The user may do this action.
- **User status:** The account is still active for long running work.

---

## 5. Agent and Service Identities

Agents need identities of their own too.

| Case | Identity Used |
|---|---|
| Answering a user's question | User token delegated to the agent |
| Nightly report with no user | Agent service identity with narrow rights |
| Agent calling another agent | Original user passed along with each agent named |
| Admin tasks | A named person with approval and not the agent |

---

## 6. Central Authentication in Python

This example builds a small identity service that signs tokens with HMAC. Two workers sign in. The HR agent asks for a payroll token for each one. The payroll tool accepts Sunita who has the payroll role and refuses Vikash the dispatch supervisor. It also refuses an expired token and a token for the wrong audience and a forged token. When Vikash leaves the company he is disabled once and every new request for him fails.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The token is a simplified JWT with a body and a signature. The fixed key here is only for the demo.

```python
import base64
import hashlib
import hmac
import json

SECRET = b"demo-signing-key-held-only-by-the-identity-service"


def b64(data):
    return base64.urlsafe_b64encode(data).decode().rstrip("=")


def unb64(text):
    return base64.urlsafe_b64decode(text + "=" * (-len(text) % 4))


class IdentityService:
    def __init__(self):
        self.users = {
            "sunita.hembrom": {"password": "pw1", "roles": ["payroll"], "active": True},
            "vikash.soren": {"password": "pw2", "roles": ["dispatch"], "active": True},
        }

    def sign(self, claims):
        body = b64(json.dumps(claims, sort_keys=True).encode())
        sig = b64(hmac.new(SECRET, body.encode(), hashlib.sha256).digest())
        return f"{body}.{sig}"

    def login(self, user, password, now):
        u = self.users.get(user)
        if not u or u["password"] != password or not u["active"]:
            return None
        return self.sign({"sub": user, "roles": u["roles"], "aud": "agent-platform", "exp": now + 15})

    def delegate(self, token, agent, tool, now):
        claims = verify(token, "agent-platform", now)
        if isinstance(claims, str):
            return claims
        if not self.users[claims["sub"]]["active"]:
            return "refused: user disabled"
        return self.sign({"sub": claims["sub"], "act": {"sub": agent}, "roles": claims["roles"],
                          "aud": tool, "exp": now + 5})


def verify(token, audience, now):
    try:
        body, sig = token.split(".")
    except (ValueError, AttributeError):
        return "refused: malformed token"
    good = b64(hmac.new(SECRET, body.encode(), hashlib.sha256).digest())
    if not hmac.compare_digest(sig, good):
        return "refused: bad signature"
    claims = json.loads(unb64(body))
    if claims["aud"] != audience:
        return f"refused: token is for {claims['aud']}"
    if now >= claims["exp"]:
        return "refused: token expired"
    return claims


def payroll_tool(token, now):
    claims = verify(token, "payroll-db", now)
    if isinstance(claims, str):
        return claims
    if "payroll" not in claims["roles"]:
        return f"refused: {claims['sub']} lacks payroll role"
    return f"ok: payroll rows for {claims['sub']} acting through {claims['act']['sub']}"


def main():
    ids = IdentityService()
    print("Sign in once")
    sunita = ids.login("sunita.hembrom", "pw1", now=0)
    vikash = ids.login("vikash.soren", "pw2", now=0)
    print("  sunita token claims:", json.loads(unb64(sunita.split(".")[0])))
    print()
    print("Agent asks for a short token to call the payroll tool for each user")
    t1 = ids.delegate(sunita, "hr-agent", "payroll-db", now=1)
    print("  sunita    ->", payroll_tool(t1, now=2))
    t2 = ids.delegate(vikash, "hr-agent", "payroll-db", now=1)
    print("  vikash    ->", payroll_tool(t2, now=2))
    print("  replay    ->", payroll_tool(t1, now=9))
    print("  wrong aud ->", payroll_tool(sunita, now=2))
    body, sig = t1.split(".")
    forged = json.loads(unb64(body))
    forged["roles"] = ["payroll", "admin"]
    print("  forged    ->", payroll_tool(b64(json.dumps(forged, sort_keys=True).encode()) + "." + sig, now=2))
    print()
    print("Vikash leaves the company")
    ids.users["vikash.soren"]["active"] = False
    print("  new delegation ->", ids.delegate(vikash, "hr-agent", "payroll-db", now=3))
    print("  new login      ->", ids.login("vikash.soren", "pw2", now=3) or "refused: user disabled")


main()
```

### 6.2 What You Will See

Save the file as central_auth.py and run `python central_auth.py`.

```text
Sign in once
  sunita token claims: {'aud': 'agent-platform', 'exp': 15, 'roles': ['payroll'], 'sub': 'sunita.hembrom'}

Agent asks for a short token to call the payroll tool for each user
  sunita    -> ok: payroll rows for sunita.hembrom acting through hr-agent
  vikash    -> refused: vikash.soren lacks payroll role
  replay    -> refused: token expired
  wrong aud -> refused: token is for agent-platform
  forged    -> refused: bad signature

Vikash leaves the company
  new delegation -> refused: user disabled
  new login      -> refused: user disabled
```

### 6.3 How the Code Works

1. **IdentityService.login.** Checks the password and issues a signed token with a 15 unit expiry.
2. **IdentityService.delegate.** Swaps a user token for a 5 unit token for one tool naming the agent.
3. **verify.** Checks signature and audience and expiry.
4. **payroll_tool.** Verifies the token and then checks the payroll role.
5. **active.** A disabled user gets no new tokens anywhere.

Look at the results. Only Sunita reached payroll and the tool knew the HR agent acted for her. Using the same token after it expired failed. Her platform token was refused at the payroll tool because it was meant for another audience. Changing the roles in a token broke its signature. After Vikash left one switch stopped his login and his delegations.

Real systems differ from this demo in one important way. Here the identity service and the payroll tool share one HMAC secret. Any tool that holds the secret could also mint tokens. Production identity providers sign JWTs with a private key using RS256 or ES256. Tools verify with the public key that the provider publishes at its JWKS address. A tool can then check tokens but never create them. Libraries such as PyJWT or Authlib do these checks so you do not write them by hand.

The swap from a user token to a tool token follows OAuth 2.0 Token Exchange in RFC 8693. That standard puts the agent in an act claim as a small object with its own sub. This is why the code writes act as a dictionary. Providers such as Okta and Keycloak and Microsoft Entra ID offer token exchange or an on behalf of flow for this. The MCP authorization rules follow the same idea. An MCP server must accept only tokens issued for it and must not pass a client token on to other services.

### 6.4 Try These Changes Yourself

1. Add a leave tool that accepts any active user.
2. Give the agent its own service identity for a nightly report.
3. Check user status inside payroll_tool as well.

---

## 7. Common Mistakes

These mistakes let agents act with the wrong identity.

### 7.1 Mistakes Teams Make

- One shared admin account for an agent.
- Separate logins per agent not tied to the company login.
- Long lived tokens that work for days.
- Tools that accept any valid token without checking audience.
- Not recording which agent acted for which user.
- Trusting the prompt to refuse what access should refuse.
- Sharing one signing secret with every tool so any tool can mint tokens.

> **Golden Rule**
> 
> Rely on access rules and not on the prompt. A prompt can be tricked but a tool that checks the user's role cannot be talked around.

---

## 8. Interview Questions

These questions check whether you understand central authentication for agents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is an identity provider? | The one service that signs users in and issues tokens. |
| What is delegation? | An agent acting with a user's own rights. |
| Which standard covers swapping a user token for a tool token? | OAuth 2.0 Token Exchange in RFC 8693 with the agent in the act claim. |
| Why sign with a private key and not a shared secret? | Tools verify with the public key and cannot create tokens. |
| What does audience prevent? | A token for one tool being used at another. |
| Why short expiry? | A leaked token is useful only briefly. |
| When does an agent use its own identity? | For work with no user such as nightly jobs. |
| How is a leaver cut off? | Disable them once in the identity provider. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- One identity service for all agents.
- Short signed tokens with user and roles.
- Delegated tokens per tool naming the agent.
- Tools check signature and audience and expiry and roles.
- No shared admin accounts.

### 9.2 What Comes Next

Knowing who is asking is only half the work. The next lesson **Policy Enforcement** covers deciding which actions each request may take.

