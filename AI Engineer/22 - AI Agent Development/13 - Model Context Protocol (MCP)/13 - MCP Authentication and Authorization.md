# MCP Authentication and Authorization

*AI Engineer › AI Agent Development › Model Context Protocol (MCP)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-mcp-authentication-and-authorization

A remote server must answer two questions on every call. Who is calling and which actions are allowed. The first is **authentication** and the second is **authorization**. MCP uses OAuth for HTTP servers. The server does not handle passwords. A separate login server issues an access token and the MCP server only checks it. The token says which user or app it belongs to and which permissions it carries. It also names the server it belongs to. A token for some other server must not work here.

![A call with no token gets a 401 reply with a link. The user logs in at the login server and the client gets a token. It calls again with the token](../images/aad-mcp-authentication-and-authorization/overview.png)

*The server points the way. The login happens elsewhere.*

This lesson covers the login flow and what a server must check. It also covers scopes for each tool. A Python example then runs a real server with token checks. It reads the server's metadata and tries six calls with different tokens.

---

## 1. Understanding Login for MCP

These words come from OAuth and appear in the MCP specification.

- **Authentication:** Proving who is calling.
- **Authorization:** Deciding which actions the caller may take.
- **Access token:** A short lived string that proves both.
- **Scope:** A permission carried by a token such as rates:read.
- **Authorization server:** The service that logs users in and issues tokens.
- **Resource server:** The service that accepts tokens. An MCP server plays this part.
- **Audience:** The one server allowed to accept a token.

> 💡 **Think of It Like This**
> 
> Think of a grain warehouse near Purnia. A visitor walks to the gate. The guard does not check identity papers himself. He points to the security office where passes are issued.
> 
> The pass names the holder and the sections they may enter. It is valid for this warehouse and not for the one next door. It expires at the end of the day.
> 
> **The security office is the authorization server and the guard is the resource server. The pass is the access token. The sections on it are scopes and the warehouse name is the audience.**

---

## 2. A Real Story: One Key for Everyone

Purnia in Bihar is a major maize market. Traders there buy from farmers and pay through bank transfers each day.

### 2.1 The Setup

A maize trader in Purnia ran an MCP server for rates and payouts. Owner Suresh Bhagat wanted clerks to check rates and managers to approve payouts. Developer Sweta Mandal protected the server with one API key that every assistant used.

### 2.2 What Went Wrong

The key ended up in a shared sheet so new staff could set up their assistants. The server could not tell callers apart. A clerk's agent approved a payout of Rs 85,000 that should have waited for a manager.

Nobody could say who had made the call because every request looked the same. Changing the key broke every assistant at once.

![One API key for all staff is copied into a shared sheet. A clerk's agent approves payouts and Rs 85,000 is paid by mistake](../images/aad-mcp-authentication-and-authorization/shared-key.png)

*A shared key proves nothing about who is calling.*

### 2.3 Moving to Tokens

Sweta connected the server to the firm's login system.

> 💡 **Step by Step**
> 
> - Each person logged in and their assistant got its own token.
> - Tokens carried scopes such as rates:read and payouts:write.
> - The server refused any token issued for a different server.
> - The payout tool checked for the payouts:write scope.
> - Every call was logged with the client and user behind it.

---

## 3. How the Login Flow Works

The steps are standard OAuth 2.1 and SDKs handle most of them.

- **First call:** The client calls with no token and gets HTTP 401.
- **A link:** The `WWW-Authenticate` header in that reply points to the server's protected resource metadata.
- **Finding login:** That metadata names the authorization server. The client then reads the login server's own metadata to find its endpoints.
- **Registering:** The client identifies itself to the login server. It may use a client ID given in advance or a client ID metadata document or dynamic registration. That depends on what the login server supports.
- **Logging in:** The user logs in and approves access. The client uses PKCE to protect the exchange.
- **Getting a token:** The client asks for a token for this exact server by sending its URL in the `resource` parameter.
- **Calling again:** Each request carries the token in an Authorization header as `Bearer` followed by the token.

The first reply looks like this. Everything the client needs to start the login is in that one header.

```http
HTTP/1.1 401 Unauthorized
WWW-Authenticate: Bearer error="invalid_token",
  resource_metadata="https://maize.example.com/.well-known/oauth-protected-resource/mcp"
```

---

## 4. What the Server Must Check

Checking a token is more than confirming it exists.

| Check | Why It Matters |
|---|---|
| Signature and expiry | The token is genuine and still valid |
| Audience | The token belongs to this server |
| Scopes | The caller has the permission this tool needs |
| User identity | Data is filtered to what this user may see |

### 4.1 Two Kinds of Refusal

A server can refuse at two levels and the caller sees each one differently.

- **At the door:** A missing or invalid token gets HTTP 401. A valid token without a scope the whole server requires gets HTTP 403 with `insufficient_scope`. No tool runs and the client can ask the user for more access.
- **Inside a tool:** A scope that only one tool needs is checked in that tool. The refusal comes back as a tool error that the model can read and explain to the user.

Use the door for permissions every call needs. Use the tool check for actions such as payouts that only some users may take.

![A clerk token with rates:read may use maize_rate and is refused approve_payout. A manager token with rates:read and payouts:write may use both](../images/aad-mcp-authentication-and-authorization/scopes.png)

*One server and different rights for each token.*

> **Golden Rule**
> 
> Accept only tokens issued for your server. A token meant for another service must never work here.

---

## 5. Local Servers and Other Cases

OAuth is for HTTP servers. Other cases work differently.

- **stdio servers:** These run as the user. Credentials usually come from the environment.
- **Service accounts:** Background agents with no user can use a machine to machine token.
- **Company login:** Large firms can issue tokens from their own identity system.
- **Least privilege:** Ask for the fewest scopes that do the job.
- **No token passthrough:** When your server calls another API it must use its own credentials for that API. It must never forward the token the client sent to it.

---

## 6. Check Tokens in Python

This example runs a real server over HTTP with the SDK's token checking. The token verifier is a small stand in for a real login system. The client first follows the 401 to the metadata. Then six calls show a missing token and a token for another server and scopes at work.

### 6.1 The Full Code

The code needs Python 3.10 or newer and `pip install "mcp==2.3.0"`. Port 8767 must be free.

```python
import json
import logging
import re
import socket
import subprocess
import sys
import time
import urllib.error
import urllib.request

from mcp.server.auth.middleware.auth_context import get_access_token
from mcp.server.auth.provider import AccessToken
from mcp.server.auth.settings import AuthSettings
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ToolError
from mcp.server.transport_security import TransportSecuritySettings

logging.disable(logging.CRITICAL)
PORT = 8767
URL = f"http://127.0.0.1:{PORT}/mcp"

TOKENS = {
    "clerk-token": AccessToken(token="clerk-token", client_id="clerk-app", subject="rakesh",
                               scopes=["rates:read"], resource=URL),
    "manager-token": AccessToken(token="manager-token", client_id="manager-app", subject="suresh",
                                 scopes=["rates:read", "payouts:write"], resource=URL),
    "no-scope-token": AccessToken(token="no-scope-token", client_id="intern-app", subject="anil",
                                  scopes=[], resource=URL),
    "other-server-token": AccessToken(token="other-server-token", client_id="other-app", subject="rakesh",
                                      scopes=["rates:read"], resource="https://other.example/mcp"),
}


class DemoVerifier:
    async def verify_token(self, token):
        return TOKENS.get(token)


server = MCPServer("purnia-maize", version="1.0", token_verifier=DemoVerifier(),
                   auth=AuthSettings(issuer_url="https://login.example.com", resource_server_url=URL,
                                     required_scopes=["rates:read"], validate_token_resource=True))


@server.tool()
def maize_rate(mandi: str) -> str:
    """Today's maize rate at a mandi."""
    return f"{mandi} maize is Rs 2,140 a quintal"


@server.tool()
def approve_payout(farmer: str, rupees: int) -> str:
    """Approve a payout to a farmer. Needs the payouts:write scope."""
    token = get_access_token()
    if "payouts:write" not in token.scopes:
        raise ToolError("this token cannot approve payouts")
    return f"Approved Rs {rupees:,} for {farmer} by {token.subject} using {token.client_id}"


def wait_for_port(port):
    for _ in range(100):
        with socket.socket() as s:
            if s.connect_ex(("127.0.0.1", port)) == 0:
                return
        time.sleep(0.1)
    raise RuntimeError("server did not start")


def call(token, tool, args):
    body = {"jsonrpc": "2.0", "id": 1, "method": "tools/call", "params": {"name": tool, "arguments": args}}
    headers = {"Accept": "application/json, text/event-stream", "Content-Type": "application/json",
               "MCP-Protocol-Version": "2025-11-25"}
    if token:
        headers["Authorization"] = f"Bearer {token}"
    request = urllib.request.Request(URL, data=json.dumps(body).encode(), headers=headers)
    try:
        with urllib.request.urlopen(request) as reply:
            result = json.load(reply)["result"]
            return f"HTTP {reply.status}  {'ERROR ' if result['isError'] else ''}{result['content'][0]['text']}"
    except urllib.error.HTTPError as e:
        challenge = e.headers.get("WWW-Authenticate", "")
        error = re.search(r'error="([^"]+)"', challenge).group(1)
        return f"HTTP {e.code}  {error}"


def metadata_link():
    try:
        urllib.request.urlopen(urllib.request.Request(URL, data=b"{}", headers={"Content-Type": "application/json"}))
    except urllib.error.HTTPError as e:
        return re.search(r'resource_metadata="([^"]+)"', e.headers["WWW-Authenticate"]).group(1)


def main():
    proc = subprocess.Popen([sys.executable, __file__, "serve"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    try:
        wait_for_port(PORT)
        rate = ("maize_rate", {"mandi": "Gulabbagh"})
        pay = ("approve_payout", {"farmer": "Ramesh Yadav", "rupees": 85000})
        link = metadata_link()
        with urllib.request.urlopen(link) as reply:
            metadata = json.load(reply)
        print(f"metadata link        {link}")
        print(f"login server         {metadata['authorization_servers'][0]}")
        print(f"no token             {call(None, *rate)}")
        print(f"wrong server token   {call('other-server-token', *rate)}")
        print(f"token with no scope  {call('no-scope-token', *rate)}")
        print(f"clerk reads rate     {call('clerk-token', *rate)}")
        print(f"clerk tries payout   {call('clerk-token', *pay)}")
        print(f"manager pays         {call('manager-token', *pay)}")
    finally:
        proc.terminate()
        proc.wait(timeout=5)


if len(sys.argv) > 1:
    server.run("streamable-http", host="127.0.0.1", port=PORT, stateless_http=True, json_response=True,
               transport_security=TransportSecuritySettings(allowed_hosts=[f"127.0.0.1:{PORT}"]))
else:
    main()
```

### 6.2 What You Will See

Save the file as maize_auth.py and run `python maize_auth.py`.

```text
metadata link        http://127.0.0.1:8767/.well-known/oauth-protected-resource/mcp
login server         https://login.example.com
no token             HTTP 401  invalid_token
wrong server token   HTTP 401  invalid_token
token with no scope  HTTP 403  insufficient_scope
clerk reads rate     HTTP 200  Gulabbagh maize is Rs 2,140 a quintal
clerk tries payout   HTTP 200  ERROR Error executing tool approve_payout: this token cannot approve payouts
manager pays         HTTP 200  Approved Rs 85,000 for Ramesh Yadav by suresh using manager-app
```

### 6.3 How the Code Works

1. **TOKENS and DemoVerifier.** Stand in for a real token check. A real verifier would check a signature or call the login server. Each token names a user in `subject` and an app in `client_id`.
2. **AuthSettings.** Names the login server and this server's URL. It sets rates:read as a scope every call needs and turns on the audience check.
3. **metadata_link.** Makes a call with no token and reads the metadata link from the 401 reply. The metadata names the login server.
4. **get_access_token.** Lets a tool read the caller's scopes and user and app.
5. **The scope check in approve_payout.** Refuses callers without payouts:write.
6. **call.** Sends one raw request with or without a token and shows the error code on a refusal.

Look at the first lines. The metadata told the client where to log in. A missing token and a token for another server both got HTTP 401. A token with no scopes got HTTP 403 at the door. The clerk could read the rate and was refused the payout inside the tool. The manager's call was approved and named both the user and the app.

### 6.4 Try These Changes Yourself

1. Set validate_token_resource to False and see the other server's token pass.
2. Add an expiry to the clerk token and test it.
3. Filter the rate by the user's mandi using a value from the token.

---

## 7. Common Mistakes

Login mistakes stay hidden until someone exploits them. The Purnia trader made the first one.

### 7.1 Mistakes Teams Make

- **Sharing one API key across people.** Nobody can tell callers apart and changing it breaks everyone.
- **Accepting tokens issued for other servers.** A token stolen from a weaker service then works on yours.
- **Checking login but not permissions on each tool.** Any logged in user can take any action.
- **Putting tokens in query strings or logs.** URLs and logs are copied to many places. Send tokens only in the Authorization header.
- **Passing the client's token on to other APIs.** The MCP specification forbids this token passthrough.
- **Giving every token every scope.** One leaked token then has full power.
- **Long lived tokens with no way to cancel them.** A leaked token keeps working for months.

> **Golden Rule**
> 
> Check scopes inside every tool that changes something. Being logged in does not mean being allowed.

---

## 8. Interview Questions

These questions check whether you understand MCP login.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does MCP use for HTTP login? | OAuth 2.1. |
| What role does an MCP server play? | A resource server that checks tokens. |
| What happens with no token? | HTTP 401 with a link to resource metadata. |
| What is an audience check? | Confirming the token was issued for this server. |
| What is a scope? | A permission carried by a token. |
| How do stdio servers get credentials? | Usually from the environment. |
| What does HTTP 403 with insufficient_scope mean? | The token is valid but lacks a scope the server requires. |
| Why does the client send a resource parameter? | So the login server issues a token whose audience is this MCP server. |
| What is token passthrough? | Forwarding the client's token to another API. MCP servers must not do it. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- A separate login server issues tokens.
- The MCP server only checks them.
- Check signature and expiry and audience and scopes.
- Check scopes inside tools that change things.
- Give each person and app their own identity.

### 9.2 What Comes Next

Login is one part of safety. The next lesson **MCP Security Best Practices** covers the attacks that target MCP systems.

