# Authentication Between Agents

*AI Engineer › AI Agent Development › Agent-to-Agent Communication (A2A)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-authentication-between-agents

When one agent calls another the remote agent must know two things. Which agent is calling and what that agent is allowed to reach. A2A does not invent its own login. The agent card declares security schemes such as bearer tokens or API keys or OAuth 2. It also says which ones are required. The client gets its credentials outside the protocol and sends them in HTTP headers. The server checks them before any agent code runs and checks the scope for each skill. That is **authentication between agents**.

![The card says a bearer token is needed. The client agent gets its own token and sends it in the Authorization header. The lab checks the token and the scope. Then the skill runs and the caller is logged](../images/aad-authentication-between-agents/overview.png)

*The card asks. The header carries. The server checks.*

This lesson covers security schemes in the card and checks on the server. It also covers how a client attaches credentials. A Python example then protects a lab report agent and lets two partner agents call it with different rights.

---

## 1. Understanding Agent Login

These words describe how agents prove who they are.

- **Security scheme:** A named login method declared in the card such as a bearer token.
- **Security requirement:** The schemes and scopes a request or a skill must satisfy.
- **Bearer token:** A string sent in the Authorization header that proves the caller.
- **Scope:** One permission carried by a token such as reports:read.
- **Machine login:** An OAuth 2 flow where an agent gets a token with no person involved.
- **Mutual TLS:** Both sides prove themselves with certificates.
- **Auth required:** A task state where the agent waits for a fresh credential.

> 💡 **Think of It Like This**
> 
> Think of the gates of the tiger reserve near Pilibhit. Each safari jeep carries its own permit. The permit lists the zones the jeep may enter. The guard checks it at the gate before the jeep goes in.
> 
> The permit is shown to the guard. It is not painted on the side of the jeep for everyone to copy. A notice at the gate says which permit is needed.
> 
> **The notice is the security scheme in the card and each permit is a token. The zones on it are scopes and the guard is the server check.**

---

## 2. A Real Story: The Key Inside the Message

Pilibhit in Uttar Pradesh is known for its tiger reserve and for flutes made by hand. Its diagnostic labs serve patients from nearby towns too.

### 2.1 The Setup

A pathology lab in Pilibhit shared reports with a hospital's agent and an insurance claims agent. Owner Dr Sunil Gangwar wanted reports to reach doctors within an hour. Developer Nidhi Rastogi gave both partners one shared key. She asked them to write it at the start of every message.

### 2.2 What Went Wrong

The key sat in message text and messages stay in task history. The insurer's agent copied whole conversations into its support logs. An outside vendor could read those logs. Someone used the key to pull 300 full patient reports.

The lab could not tell which agent had asked because every request carried the same key. The insurer needed only test dates for claims and yet the key gave it everything.

![One shared key was typed into messages. It was stored in task history and logs. The key was copied from a log and 300 full reports were pulled](../images/aad-authentication-between-agents/shared-key.png)

*A secret in a message is a secret in every log.*

### 2.3 Real Login Between Agents

Nidhi moved login out of the messages and into the protocol.

> 💡 **Step by Step**
> 
> - The card declared a bearer token scheme.
> - Each partner got its own token with only the scopes it needed.
> - Tokens travelled in the Authorization header and never in message text.
> - Requests without a valid token were refused at the door.
> - Each skill checked its scope and every request was logged with the caller's name.
> - Tokens expired after a day and could be cancelled at once.

---

## 3. Security Schemes in the Card

A card can declare several schemes. Each says how the credential travels.

| Scheme | How the Credential Travels | Typical Use |
|---|---|---|
| HTTP bearer | A token in the Authorization header | Most calls between agents |
| API key | A named header | Simple internal setups |
| OAuth 2 | A bearer token from a login server | Partners and short lived tokens |
| OpenID Connect | A bearer token with identity details | Company login systems |
| Mutual TLS | Certificates on both sides | Networks that need high trust |

The card lists which schemes every request needs. A skill can add its own requirement with scopes. In the example a full report needs reports:read while a claim summary needs claims:read.

---

## 4. Checking on the Server

Every check happens on the server. The client cannot be trusted to hold back on its own.

![A request arrives. If the token is not valid the reply is HTTP 401. If it is valid the server checks the scope for this skill. Without it the task is rejected with a reason. With it the skill runs and the caller is logged](../images/aad-authentication-between-agents/server-check.png)

*Two checks stand between a caller and the data.*

- **Before agent code:** Middleware refuses a missing or unknown token with HTTP 401.
- **Know the caller:** The calling agent's name reaches the executor as the user.
- **Scope per skill:** The executor checks the scope the requested skill needs. A2A requests do not carry a skill ID. So the agent must work out which skill a message asks for before it checks the scope. In the example it looks for the word summary in the request.
- **Log every decision:** Record the caller and the skill and whether it was allowed.
- **Short lived tokens:** Make them expire and keep a way to cancel them.
- **Pausing for login:** An agent that needs a fresh credential partway through can set its task to auth required.

> **Golden Rule**
> 
> Send credentials only in headers. Anything inside a message is kept in task history and may be copied into logs.

---

## 5. Attaching Credentials on the Client

The client's job is to fetch the right credential and attach it the right way.

- **Get it outside A2A:** For example through an OAuth 2 machine login with your own client ID.
- **Read the card:** It names the scheme and where the credential goes.
- **Use an interceptor:** The Python SDK's AuthInterceptor adds the header named in the card.
- **One token per partner:** Never share a token between agents or teams.
- **Fewest scopes:** Ask only for what the job needs.

---

## 6. Protect an Agent in Python

This example protects a lab report agent with bearer tokens. A raw request with no token is refused. A hospital agent and an insurer agent then call it with their own tokens and get different rights. The lab logs which agent made every request.

### 6.1 The Full Code

The code needs Python 3.10 or newer and `pip install "a2a-sdk[http-server]==1.3.0"`. The token table stands in for a real login server.

```python
import asyncio
import logging

import httpx
from starlette.applications import Starlette
from starlette.authentication import (AuthCredentials, AuthenticationBackend, AuthenticationError,
                                      SimpleUser)
from starlette.middleware import Middleware
from starlette.middleware.authentication import AuthenticationMiddleware
from starlette.responses import JSONResponse

from a2a.client import (A2ACardResolver, AuthInterceptor, ClientCallContext, ClientConfig, ClientFactory,
                        InMemoryContextCredentialStore)
from a2a.helpers import get_artifact_text, get_message_text, new_task_from_user_message, new_text_message, new_text_part
from a2a.server.agent_execution import AgentExecutor
from a2a.server.request_handlers import DefaultRequestHandlerV2
from a2a.server.routes import create_agent_card_routes, create_jsonrpc_routes
from a2a.server.tasks import InMemoryTaskStore, TaskUpdater
from a2a.types import (AgentCapabilities, AgentCard, AgentInterface, AgentSkill, HTTPAuthSecurityScheme, Role,
                       SecurityRequirement, SecurityScheme, SendMessageRequest, StringList, TaskState)

logging.disable(logging.CRITICAL)
URL = "http://lab.example"
TOKENS = {
    "tok-hosp-91c": ("hospital-agent", ["reports:read"]),
    "tok-insr-4fa": ("insurer-agent", ["claims:read"]),
}
AUDIT = []


def requires(*scopes):
    requirement = SecurityRequirement()
    requirement.schemes["lab_token"].CopyFrom(StringList(list=scopes))
    return requirement


card = AgentCard(
    name="pilibhit-lab-reports", description="Shares lab reports with partner agents.", version="1.0",
    supported_interfaces=[AgentInterface(url=f"{URL}/a2a", protocol_binding="JSONRPC", protocol_version="1.0")],
    capabilities=AgentCapabilities(), default_input_modes=["text/plain"], default_output_modes=["text/plain"],
    security_schemes={"lab_token": SecurityScheme(
        http_auth_security_scheme=HTTPAuthSecurityScheme(scheme="Bearer", bearer_format="opaque"))},
    security_requirements=[requires()],
    skills=[AgentSkill(id="full_report", name="Full report", description="Complete lab report", tags=["report"],
                       security_requirements=[requires("reports:read")]),
            AgentSkill(id="claim_summary", name="Claim summary", description="Test date only", tags=["claim"],
                       security_requirements=[requires("claims:read")])],
)


class TokenBackend(AuthenticationBackend):
    async def authenticate(self, conn):
        if conn.url.path.startswith("/.well-known"):
            return None
        token = conn.headers.get("Authorization", "").removeprefix("Bearer ")
        if token not in TOKENS:
            raise AuthenticationError("missing or unknown token")
        agent, scopes = TOKENS[token]
        return AuthCredentials(scopes), SimpleUser(agent)


def refuse(conn, error):
    return JSONResponse({"error": str(error)}, status_code=401, headers={"WWW-Authenticate": "Bearer"})


class LabAgent(AgentExecutor):
    async def execute(self, context, event_queue):
        task = new_task_from_user_message(context.message)
        await event_queue.enqueue_event(task)
        updater = TaskUpdater(event_queue, task.id, task.context_id)
        caller = context.call_context.user.user_name
        scopes = context.call_context.state["auth"].scopes
        wants_summary = "summary" in context.get_user_input()
        scope = "claims:read" if wants_summary else "reports:read"
        AUDIT.append(f"{caller} asked for {'claim_summary' if wants_summary else 'full_report'} allowed={scope in scopes}")
        if scope not in scopes:
            await updater.reject(updater.new_agent_message([new_text_part(f"{caller} lacks {scope}")]))
            return
        text = "test done on 3 March" if wants_summary else "HbA1c 7.9 percent and fasting sugar 148"
        await updater.add_artifact([new_text_part(f"P-55 {text}")], name="report")
        await updater.complete()

    async def cancel(self, context, event_queue):
        pass


handler = DefaultRequestHandlerV2(agent_executor=LabAgent(), task_store=InMemoryTaskStore(), agent_card=card)
app = Starlette(routes=create_agent_card_routes(card) + create_jsonrpc_routes(handler, "/a2a"),
                middleware=[Middleware(AuthenticationMiddleware, backend=TokenBackend(), on_error=refuse)])


async def ask(client, session, text):
    request = SendMessageRequest(message=new_text_message(text, role=Role.ROLE_USER))
    async for reply in client.send_message(request, context=ClientCallContext(state={"sessionId": session})):
        task = reply.task
        if task.status.state == TaskState.TASK_STATE_REJECTED:
            return f"refused: {get_message_text(task.status.message)}"
        return get_artifact_text(task.artifacts[0])


async def main():
    async with httpx.AsyncClient(transport=httpx.ASGITransport(app=app), base_url=URL) as http:
        got = await A2ACardResolver(http, URL).get_agent_card()
        schemes = {name: s.http_auth_security_scheme.scheme for name, s in got.security_schemes.items()}
        print(f"card security schemes {schemes}  required {[list(r.schemes) for r in got.security_requirements]}")
        for skill in got.skills:
            print(f"  skill {skill.id:<14} needs {list(skill.security_requirements[0].schemes['lab_token'].list)}")
        body = {"jsonrpc": "2.0", "id": 1, "method": "SendMessage",
                "params": {"message": {"messageId": "m1", "role": "ROLE_USER", "parts": [{"text": "report P-55"}]}}}
        raw = await http.post("/a2a", json=body, headers={"A2A-Version": "1.0"})
        print(f"no token             -> HTTP {raw.status_code} {raw.json()['error']}")
        store = InMemoryContextCredentialStore()
        await store.set_credentials("hospital", "lab_token", "tok-hosp-91c")
        await store.set_credentials("insurer", "lab_token", "tok-insr-4fa")
        client = ClientFactory(ClientConfig(httpx_client=http, streaming=False)).create(
            got, interceptors=[AuthInterceptor(store)])
        print(f"hospital full report -> {await ask(client, 'hospital', 'Full report for P-55')}")
        print(f"insurer full report  -> {await ask(client, 'insurer', 'Full report for P-55')}")
        print(f"insurer summary      -> {await ask(client, 'insurer', 'Claim summary for P-55')}")
        print()
        print("audit")
        for line in AUDIT:
            print(f"  {line}")


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as lab_auth.py and run `python lab_auth.py`.

```text
card security schemes {'lab_token': 'Bearer'}  required [['lab_token']]
  skill full_report    needs ['reports:read']
  skill claim_summary  needs ['claims:read']
no token             -> HTTP 401 missing or unknown token
hospital full report -> P-55 HbA1c 7.9 percent and fasting sugar 148
insurer full report  -> refused: insurer-agent lacks reports:read
insurer summary      -> P-55 test done on 3 March

audit
  hospital-agent asked for full_report allowed=True
  insurer-agent asked for full_report allowed=False
  insurer-agent asked for claim_summary allowed=True
```

### 6.3 How the Code Works

1. **security_schemes and requires.** Declare a bearer scheme and the scopes each skill needs.
2. **TokenBackend.** Checks the Authorization header and returns the agent's name and scopes. It lets the card path under /.well-known through without a token so anyone can still discover the agent and read how to log in.
3. **AuthenticationMiddleware with refuse.** Answers HTTP 401 before the executor is reached.
4. **call_context.** Gives the executor the caller's name and the scopes from the token.
5. **InMemoryContextCredentialStore and AuthInterceptor.** Keep a token per session and add it as a header.
6. **reject.** Ends a task whose caller lacks the scope and gives the reason.

Look at the middle lines. A request with no token never reached the agent. The insurer was refused the full report but got the claim summary. The audit names the agent behind each request.

### 6.4 Try These Changes Yourself

1. Add a third partner with both scopes and call both skills.
2. Remove a token from the table and see its next call fail with HTTP 401.
3. Make the lab refuse tokens that are older than one day.

---

## 7. Common Mistakes

These mistakes leave the door open between agents.

### 7.1 Mistakes Teams Make

- Putting keys or tokens in message text.
- Giving every partner the same key.
- Checking the token but not the scope for each skill.
- Issuing tokens that never expire.
- Writing full Authorization headers into logs.
- Granting a partner every scope to be safe.

> **Golden Rule**
> 
> Give each partner agent its own token with the fewest scopes. When one leaks you can cancel it without touching the others.

---

## 8. Interview Questions

These questions check whether you can secure calls between agents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Where does an agent say how to log in? | In the security schemes of its card. |
| Where should a token travel? | In an HTTP header such as Authorization. |
| Why not put a key in a message? | Messages are stored in history and copied into logs. |
| How does a skill limit access? | It lists the scopes it needs and the server checks them. |
| What should a missing token get? | HTTP 401 before any agent code runs. |
| What does auth required mean? | The task is paused waiting for a fresh credential. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Cards declare security schemes and requirements.
- Credentials travel in headers and never in messages.
- Servers check the token first and the scope per skill.
- Each partner gets its own short lived token.
- Log every request with the calling agent's name.

### 9.2 What Comes Next

A valid token proves access. It does not prove an agent is honest. The next lesson **Agent Identity and Trust** covers how far to trust a remote agent.

