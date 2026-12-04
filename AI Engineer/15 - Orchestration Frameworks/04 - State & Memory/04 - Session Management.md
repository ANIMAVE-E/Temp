# Session Management in MCP

*AI Engineer › Orchestration Frameworks › State & Memory* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/session-management

The previous lesson covered the transport layer, the channel that carries messages. This lesson covers session management: how a system tracks every active connection at scale, going beyond the single session lifecycle you saw in Module 2.

![A session manager tracking two separate sessions](../images/session-management/1785824634565-168014207.png)

*This diagram shows a session manager tracking multiple concurrent sessions.*

---

## 1. Introduction

### 1.1 What is it?

A session is one client's ongoing conversation with one server. Session management is how a system creates, looks up, isolates and cleans up many such sessions at once, whether that system is a host connected to many servers or a server serving many clients.

### 1.2 Why does it exist?

A single session's lifecycle covered in Module 2 is straightforward but a real system often needs to track many sessions simultaneously each potentially in a different state.

### 1.3 Why should you learn it?

Session management at scale is what separates a toy example from a production system capable of serving many concurrent users or connecting to many servers reliably.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A hotel front desk tracks every guest's room check-in status and requests simultaneously not just one guest at a time. Session management works similarly tracking many active MCP connections at once each with its own state.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A shared MCP server used by dozens of different client applications needs to track each connection separately ensuring one client's state never leaks into another's. Session management solves exactly this isolation problem at scale.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without proper session management a system serving multiple concurrent connections risks state leaking between sessions or resources never getting cleaned up after a session ends.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Session registry | The tracked collection of every active session, usually a dictionary keyed by session id |
| Session isolation | Ensuring one session's state never affects another |
| Session cleanup | Releasing resources once a session ends, cleanly or not |
| Mcp-Session-Id | The HTTP header a Streamable HTTP server uses to tell clients which session a request belongs to (protocol revisions up to 2025-11-25) |
| Idle timeout | How long a session may stay silent before the server closes it |
| Stateless mode | Running a server with no per client session at all, so any replica can answer any request |

### 3.2 Fundamental principles

A session manager tracks multiple sessions at once each independently in an active or closed state.

How a session is identified depends on the transport. With stdio the session is simply the life of the child process: one process, one client, and the session ends when the pipe closes. With Streamable HTTP many clients share one server process, so the server needs a label. Up to the 2025-11-25 revision the server may return an Mcp-Session-Id header in its reply to initialize. The client sends that header on every later request. If the server has expired the session it answers with HTTP 404 and the client must run initialize again. A client that is done can send an HTTP DELETE with the header to end the session early.

The 2026-07-28 revision removes protocol level sessions from Streamable HTTP. Each request carries its own protocol version and client details, so a server does not need to remember anything between requests. If your application still needs memory across calls, such as a shopping cart or an open database cursor, you key it by something you control, like the logged in user or an id the tool returns, and store it yourself. The Python SDK 2.x still supports the older session style for clients on earlier revisions.

![A session manager tracking session 1 active session 2 active and session 3 closed](../images/session-management/1785801655443-370350151.png)

*This registry is exactly what lets a system reliably track many concurrent connections each moving through its own independent lifecycle.*

### 3.3 Important components

- The session registry covered in this lesson as the central tracking structure.
- Per-session isolation covered here as a critical correctness property.
- Session cleanup covered here as what happens once a session ends.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A new connection arrives and the session manager creates a new tracked session entry.
> - The session moves through its lifecycle from connecting through active use.
> - The session manager keeps this session's state fully isolated from every other tracked session.
> - When the session closes the session manager triggers cleanup releasing any associated resources.

### 4.2 Internal processing

For each tracked session a server typically keeps the negotiated protocol version, the client's capabilities, the requests still in flight (so they can be cancelled), any resource subscriptions, and a last seen time used for idle timeouts.

![A session tracking negotiated capabilities pending requests and connection health](../images/session-management/1785801656984-856928920.png)

*This per-session data is exactly what a session manager needs to track independently for every single active connection.*

### 4.3 Data flow

A single server can maintain separate independent sessions for host 1 host 2 and host 3 each connected concurrently.

![A server tracking host 1 session host 2 session and host 3 session](../images/session-management/1785801658496-96475317.png)

*This concurrent isolated tracking is exactly what session management provides at a system level extending the single-connection lifecycle already covered in Module 2.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

When a session closes cleanup gets triggered releasing any resources or pending state that session was holding.

![A session closing triggering cleanup and releasing resources and pending state](../images/session-management/1785801659945-440993988.png)

*This cleanup step is exactly what prevents a long-running system from accumulating stale resources tied to sessions that have already ended.*

### 5.2 Component interaction

- The next lesson covers state management examining how data is tracked across a session's lifetime in more depth.
- This connects directly to session lifecycle covered in Module 2 that described a single connection's stages in detail.
- It also connects to reconnection strategies covered in Module 5 examining how a session manager handles an unexpectedly lost connection.

### 5.3 Scalability considerations

A dictionary lookup by session id stays fast even with thousands of sessions, so lookup speed is rarely the limit. The real scaling problem is that in memory sessions live inside one server process. If a load balancer sends a client's next request to a different replica, that replica has never heard of the session. The usual fixes are sticky routing by Mcp-Session-Id, a shared store such as Redis for session data, or the stateless mode where no session exists at all.

### 5.4 Where it fits in production

Any production MCP server or host handling more than one connection at a time relies on proper session management to stay correct and reliable.

---

## 6. Examples

### 6.1 Beginner example

Here is what session tracking looks like on the wire for a Streamable HTTP server on the 2025-11-25 revision. The first reply hands out the session id and every later request carries it.

```text
POST /mcp                      (initialize request, no session header)
<- 200 OK
   Mcp-Session-Id: 4f1c9e7a2b6d4c3e9a8f1d2c3b4a5e6f

POST /mcp                      (notifications/initialized)
   Mcp-Session-Id: 4f1c9e7a2b6d4c3e9a8f1d2c3b4a5e6f
<- 202 Accepted

POST /mcp                      (tools/call)
   Mcp-Session-Id: 4f1c9e7a2b6d4c3e9a8f1d2c3b4a5e6f
<- 200 OK                      (result for this session only)
```

### 6.2 Intermediate example

Now the client goes quiet for longer than the server's idle timeout. The server sweeps the session away and frees its resources. The next request with the old id gets a 404, which is the client's signal to start a fresh session instead of retrying blindly.

```text
POST /mcp                      (tools/call after 40 idle minutes)
   Mcp-Session-Id: 4f1c9e7a2b6d4c3e9a8f1d2c3b4a5e6f
<- 404 Not Found               (session expired and cleaned up)

POST /mcp                      (initialize again, no session header)
<- 200 OK
   Mcp-Session-Id: 9b2e0d6c5a4f4e1d8c7b6a5f4e3d2c1b
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A shared internal MCP server serves dozens of applications across a company. Each connection gets its own session with its own pending requests and subscriptions. An idle timeout sweeps away sessions from laptops that went to sleep, and a cap on total sessions stops one buggy client from opening thousands of them.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small but complete session manager. It hands out unguessable ids, refuses new sessions past a limit, updates a last seen time on every request, sweeps idle sessions and always runs cleanup when a session goes away. A fake clock (the now argument) keeps the output the same on every run.

```python
import secrets
from dataclasses import dataclass, field


@dataclass
class Session:
    session_id: str
    client_name: str
    last_seen: float
    pending: dict = field(default_factory=dict)
    open_files: list = field(default_factory=list)

    def cleanup(self) -> None:
        for name in self.open_files:
            print(f"  closed {name} for {self.client_name}")
        self.open_files.clear()
        self.pending.clear()


class SessionManager:
    def __init__(self, idle_timeout: float, max_sessions: int) -> None:
        self.idle_timeout = idle_timeout
        self.max_sessions = max_sessions
        self.sessions: dict[str, Session] = {}

    def create(self, client_name: str, now: float) -> Session:
        if len(self.sessions) >= self.max_sessions:
            raise RuntimeError("too many sessions")
        session_id = secrets.token_urlsafe(16)
        session = Session(session_id, client_name, last_seen=now)
        self.sessions[session_id] = session
        return session

    def get(self, session_id: str, now: float) -> Session:
        session = self.sessions.get(session_id)
        if session is None:
            raise KeyError("unknown or expired session")
        session.last_seen = now
        return session

    def close(self, session_id: str) -> None:
        session = self.sessions.pop(session_id, None)
        if session is not None:
            session.cleanup()

    def sweep(self, now: float) -> list[str]:
        expired = [sid for sid, s in self.sessions.items()
                   if now - s.last_seen > self.idle_timeout]
        names = []
        for sid in expired:
            names.append(self.sessions[sid].client_name)
            self.close(sid)
        return names


manager = SessionManager(idle_timeout=1800, max_sessions=2)
editor = manager.create("editor", now=0)
chat = manager.create("chat-app", now=0)
editor.open_files.append("notes.db")
chat.open_files.append("tickets.db")
print("active:", len(manager.sessions))

try:
    manager.create("third-app", now=10)
except RuntimeError as err:
    print("rejected:", err)

manager.get(editor.session_id, now=1500)
print("expired at 2000:", manager.sweep(now=2000))

try:
    manager.get(chat.session_id, now=2100)
except KeyError as err:
    print("chat-app must start again:", err)

manager.close(editor.session_id)
print("active:", len(manager.sessions))
```

```text
active: 2
rejected: too many sessions
  closed tickets.db for chat-app
expired at 2000: ['chat-app']
chat-app must start again: 'unknown or expired session'
  closed notes.db for editor
active: 0
```

### 7.2 Code explanation

- create uses secrets.token_urlsafe so a session id cannot be guessed. The MCP specification asks for globally unique and cryptographically secure session ids.
- max_sessions is a simple guard against one client exhausting server memory.
- get refreshes last_seen. A missing id raises KeyError, which an HTTP server would turn into a 404 so the client starts over.
- sweep closes every session that was idle longer than idle_timeout, and close always calls cleanup, so files and pending requests are released even when the client vanished without saying goodbye.
- The editor stayed alive because it made a request at 1500, while chat-app went silent and was swept at 2000.

### 7.3 Best coding practices

- Always trigger cleanup when a session ends even if it ended due to an unexpected error.
- Keep session state fully isolated never letting one session's data leak into another's handling logic.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP SDKs manage sessions for you. The Python SDK 2.x streamable HTTP transport has a session_idle_timeout setting (1800 seconds by default), a max_sessions limit (10000 by default) and a stateless_http switch.
- Shared stores such as Redis are the common choice when session data must be visible to several server replicas.

### 8.2 Frameworks

Load balancers and API gateways matter here more than web frameworks. They can route by the Mcp-Session-Id header so a client keeps reaching the replica that holds its session.

### 8.3 Tools

Monitoring dashboards can visualize active session counts and health useful for operating a shared MCP server at scale.

### 8.4 When to use each

Keep the SDK's built in in memory sessions for a single server process. Add sticky routing or a shared store when you run several replicas, and choose stateless mode when your tools do not need per client memory at all.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Proper session management lets a system serve many concurrent connections reliably.
- Clear session isolation prevents subtle bugs caused by state leaking between connections.

### 9.2 Drawbacks

- Tracking many sessions adds memory and bookkeeping overhead compared to a single-connection design.
- Session cleanup logic must be implemented carefully to avoid leaking resources over time.

### 9.3 Trade-offs

Robust session management trades some implementation complexity for the ability to reliably serve many concurrent connections.

### 9.4 Common mistakes

- Failing to clean up resources when a session ends unexpectedly causing a slow resource leak over time.
- Sharing mutable state between sessions accidentally breaking session isolation.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice always triggers cleanup on session end including unexpected disconnects not just clean shutdowns.

### 10.2 Optimization techniques

Use an efficient data structure for the session registry since it is consulted on every incoming connection and request.

### 10.3 Performance recommendations

Periodically sweep for and clean up stale sessions that may have disconnected without a clean shutdown signal.

---

## 11. Real Company Usage

### 11.1 Google

Gemini CLI opens a separate MCP client connection for every server listed in its settings, so each server sees that CLI run as one session.

### 11.2 OpenAI

In the OpenAI Agents SDK an MCP server object is connected once with async with and then reused across agent runs, which keeps one session open instead of reconnecting on every call.

### 11.3 Meta

Meta has not published details of its MCP session handling. Any shared internal server faces the same choice between sticky sessions and a stateless design.

### 11.4 Netflix

Netflix has not published MCP specific details. A service with many replicas would usually prefer stateless MCP servers so autoscaling never strands a session.

### 11.5 Amazon

Serverless platforms such as AWS Lambda suit the stateless mode well, because no session has to survive in memory between invocations.

### 11.6 Microsoft

VS Code lets you start, stop and restart each configured MCP server. A restart throws away the old session and runs the handshake again.

### 11.7 Production architecture

A typical production system keeps a session registry with idle timeouts, a session cap and guaranteed cleanup, routes requests to the right replica or stores session data centrally, and moves to stateless servers where it can.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a session manager tracking multiple concurrent connections with proper isolation and cleanup on disconnect.

### 12.2 Step-by-step implementation

1. Build a session registry that can track multiple active sessions at once.
2. Connect two independent clients and confirm their sessions are tracked separately.
3. Disconnect one client and confirm its session is cleaned up without affecting the other.
4. Confirm no state leaked between the two sessions at any point.

### 12.3 Production-ready approach

A production-ready approach handles both clean and unexpected session endings always triggering cleanup regardless of how a session actually ended.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a session that disconnects unexpectedly and never gets cleaned up, slowly leaking memory or file handles. Another is a client that treats a 404 on a known session id as a temporary error and retries forever instead of starting a new session.

### 13.2 Debugging techniques

When investigating a resource leak check whether session cleanup is reliably triggered for every disconnect scenario not just clean shutdowns.

### 13.3 Monitoring

Track the total number of active sessions over time watching for unexpected growth that might indicate a cleanup bug.

### 13.4 Logging

Log every session creation and cleanup event making it straightforward to audit session lifecycle behavior across a running system.

### 13.5 Security

Ensure session isolation is airtight since a session boundary failure can leak one user's data into another's connection.

### 13.6 Cost optimization

Reliable cleanup directly reduces wasted resource usage from sessions that would otherwise linger indefinitely.

---

## 14. Summary

### 14.1 Key takeaways

- Session management tracks many active connections at once each independently and in isolation.
- A session registry isolation and cleanup are the core pieces of system-level session management.
- Proper cleanup even on unexpected disconnects prevents resource leaks over time.

### 14.2 Important points to remember

- This extends the single-connection session lifecycle covered in Module 2 to a system managing many connections at once.
- Session isolation is a critical correctness property for any shared MCP server.
- The next lesson covers state management examining how data is tracked across a session's lifetime in more depth.

### 14.3 Quick revision

Session management tracks many active connections at once through a registry keeping each one isolated and properly cleaned up when it ends. The next lesson covers state management examining how data is tracked across a session's lifetime in more depth.

