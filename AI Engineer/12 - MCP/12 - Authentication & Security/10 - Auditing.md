# Auditing in MCP

*AI Engineer › MCP › Authentication & Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/auditing

The previous lesson covered secure communication protecting data as it travels. This lesson covers auditing keeping a trustworthy record of who did what and when on an MCP server so actions can be reviewed and investigated later. It closes the authentication and security module.

![A user performing an action with an audit log recording who did it what they did and when](../images/auditing/1785831386738-212365452.png)

*This is exactly what auditing does: it creates a durable reviewable record of actions so they are never a mystery after the fact.*

---

## 1. Introduction

### 1.1 What is it?

Auditing is the practice of writing a durable record for every security relevant action. Each record says who acted (the actor) and what they did (the action and its target) and when and whether it succeeded or was denied. On an MCP server the main actions are tool calls and resource reads and changes to permissions.

### 1.2 Why does it exist?

Prevention is never perfect. When something goes wrong the team needs to answer exact questions. Which agent deleted the record. Who approved the refund. Was it allowed or did a check fail. Without audit records those questions have no answer. Many compliance rules also require audit records to be kept for a fixed period.

### 1.3 Why should you learn it?

With MCP an action is often taken by a model on behalf of a user. Audit records are how you later separate what the user asked for from what the agent decided to do. They are also the main evidence when you investigate a prompt injection.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A building's security log records exactly who badged in at which door and at what time. If something goes wrong that log lets investigators reconstruct events precisely instead of guessing. Auditing gives a software system this same kind of record.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A customer's refund is approved twice and nobody knows how. Without an audit trail the team cannot tell whether a support agent or an AI assistant or a script did it. With one they can see the exact tool call and the identity and the client and the time in a few minutes and fix the gap that allowed it.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Authentication and authorization and permission management covered earlier in this module decide what is allowed. Auditing records what actually happened including denied attempts and any misuse that slipped through.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Audit event | One record of one action with actor and action and target and time and outcome |
| Audit trail | The ordered list of events for one user or resource or incident |
| Append only | New events can be added but existing ones cannot be changed or deleted |
| Tamper evident | Any change to past events can be detected for example through a hash chain |
| Retention | How long audit events are kept before deletion |

### 3.2 Fundamental principles

A system with no audit records leaves investigators guessing. A system that records every sensitive action gives them a precise trail to follow. That includes the actions that were denied which often show an attack in progress.

![No record of actions taken compared with every action being logged](../images/auditing/1785831388634-266301353.png)

*This comparison is exactly why auditing matters: it is the difference between being able to reconstruct an incident and being left with no evidence at all.*

### 3.3 Important components

- The event format. A fixed structured schema such as JSON with the same field names in every service.
- The audit store. Append only storage kept separate from the application database so the same identities cannot edit both.
- Integrity protection such as write once storage or hash chains or signed digests so changes are detectable.
- Search and alerting so the team can query trails and get warned about unusual patterns.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A tool call arrives and the server verifies the caller.
> - The server runs the permission check and the tool.
> - Whatever the result it writes one audit event with the actor and the client and the tool and a fingerprint of the arguments and the outcome and the time.
> - The event is shipped to an append only store where it is kept for the retention period and can be searched.

### 4.2 Internal processing

Record denied and failed calls as well as successful ones. Store a hash or a short summary of the arguments rather than the raw values when they may contain personal data. Use UTC timestamps so events from servers in different regions line up.

![A user performing a sensitive action the audit log recording identity action and time and the log being stored for review](../images/auditing/1785831390103-502857321.png)

*This flow is exactly the standard auditing pattern ensuring every sensitive action leaves a clear reviewable trace.*

### 4.3 Data flow

During an incident the team filters the trail by actor or resource or time window. They rebuild the exact order of events and then check whether each one was expected.

![A security incident detected a team reviewing audit logs and reconstructing exactly what happened](../images/auditing/1785831391725-883359450.png)

*This is exactly why auditing pays off: it turns an incident investigation from guesswork into a precise reconstruction of real events.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A client performs an action against the server. The server writes an audit event to a separate append only store that the server can add to but cannot edit.

![A client performing an action against a server that writes an immutable audit entry](../images/auditing/1785831393300-12889073.png)

*This end-to-end view is exactly how auditing fits within the broader authentication and security architecture covered throughout this module.*

### 5.2 Component interaction

- The next module covers advanced MCP concepts starting with multi-server orchestration.
- Permission management and authorization covered earlier produce the allow and deny decisions that audit events record.
- Secure communication from the previous lesson also applies to audit events since they must travel to the audit store without being read or changed.

### 5.3 Scalability considerations

Writing an audit event should not slow the action down. Write events to a local buffer or a queue and ship them in batches. Make sure the buffer is flushed on shutdown so no events are lost.

### 5.4 Where it fits in production

Production MCP servers write an audit event for every tool call and every permission change to a central store. Security teams search it during incidents and compliance teams use it for reports.

---

## 6. Examples

### 6.1 Beginner example

A structured audit event as one line of JSON. Fixed field names make events easy to search across services.

```python
import json
from datetime import datetime, timezone

def audit_event(actor, action, target, outcome, **details):
    event = {
        "ts": datetime.now(timezone.utc).isoformat(timespec="seconds"),
        "actor": actor,
        "action": action,
        "target": target,
        "outcome": outcome,
        **details,
    }
    return json.dumps(event, sort_keys=True)

lines = [
    audit_event("asha@shop.in", "tickets.delete", "ticket:4521", "allowed", client="claude-desktop"),
    audit_event("ravi@shop.in", "tickets.delete", "ticket:4522", "denied", reason="missing tickets.delete"),
]
for line in lines:
    event = json.loads(line)
    summary = [event["actor"], event["action"], event["target"], event["outcome"]]
    if "reason" in event:
        summary.append(event["reason"])
    print(" ".join(summary))
print("fields:", sorted(json.loads(lines[1])))
```

```text
asha@shop.in tickets.delete ticket:4521 allowed
ravi@shop.in tickets.delete ticket:4522 denied missing tickets.delete
fields: ['action', 'actor', 'outcome', 'reason', 'target', 'ts']
```

### 6.2 Intermediate example

Making the log tamper evident with a hash chain. Each entry stores the hash of the previous entry so editing any past entry breaks every link after it.

```python
import hashlib
import json

def entry_hash(entry):
    body = {key: value for key, value in entry.items() if key != "hash"}
    return hashlib.sha256(json.dumps(body, sort_keys=True).encode()).hexdigest()

def append(log, actor, action):
    previous = log[-1]["hash"] if log else "0" * 64
    entry = {"seq": len(log) + 1, "actor": actor, "action": action, "prev": previous}
    entry["hash"] = entry_hash(entry)
    log.append(entry)

def verify(log):
    previous = "0" * 64
    for entry in log:
        if entry["prev"] != previous or entry["hash"] != entry_hash(entry):
            return f"broken at seq {entry['seq']}"
        previous = entry["hash"]
    return "chain intact"

log = []
append(log, "asha", "tickets.read")
append(log, "ravi", "tickets.delete")
append(log, "asha", "refunds.approve")
print("before tampering:", verify(log))

log[1]["actor"] = "asha"
print("after editing seq 2:", verify(log))

log[1]["hash"] = entry_hash(log[1])
print("after also fixing its hash:", verify(log))
```

```text
before tampering: chain intact
after editing seq 2: broken at seq 2
after also fixing its hash: broken at seq 3
```

An attacker who edits an entry and recomputes its hash still breaks the next link. To hide the change they would have to rewrite every later entry. Publishing the latest hash somewhere else every hour makes even that detectable.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A refunds MCP server writes one JSON audit event per tool call to a local file. A log shipper sends the file to a central store with write once retention. Alerts fire when one identity approves more refunds in an hour than any human normally would.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is an MCP server where every tool call is audited by a decorator. It records the actor and the tool and a fingerprint of the arguments and the outcome and the duration. Denied calls are recorded too.

```python
import asyncio
import hashlib
import json
import time
from contextvars import ContextVar
from datetime import datetime, timezone
from functools import wraps

from mcp import Client
from mcp.server.auth.middleware.auth_context import get_access_token
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ToolError

AUDIT_FILE = "audit.jsonl"
demo_user: ContextVar[str] = ContextVar("demo_user", default="anonymous")
PERMISSIONS = {"asha": {"refunds.approve"}, "ravi": set()}


def current_actor() -> str:
    token = get_access_token()
    return token.subject if token and token.subject else demo_user.get()


def fingerprint(arguments: dict) -> str:
    raw = json.dumps(arguments, sort_keys=True).encode()
    return hashlib.sha256(raw).hexdigest()[:12]


def write_audit(event: dict) -> None:
    with open(AUDIT_FILE, "a", encoding="utf-8") as f:
        f.write(json.dumps(event, sort_keys=True) + "\n")


def audited(func):
    @wraps(func)
    def wrapper(**kwargs):
        started = time.perf_counter()
        event = {
            "ts": datetime.now(timezone.utc).isoformat(timespec="seconds"),
            "actor": current_actor(),
            "tool": func.__name__,
            "args_sha256": fingerprint(kwargs),
        }
        try:
            result = func(**kwargs)
            event["outcome"] = "ok"
            return result
        except ToolError as error:
            event["outcome"] = "denied"
            event["reason"] = str(error)
            raise
        except Exception as error:
            event["outcome"] = "error"
            event["reason"] = type(error).__name__
            raise
        finally:
            event["ms"] = round((time.perf_counter() - started) * 1000, 1)
            write_audit(event)
    return wrapper


mcp = MCPServer("refunds", log_level="CRITICAL")


@mcp.tool()
@audited
def approve_refund(order_id: str, amount_inr: int) -> str:
    if "refunds.approve" not in PERMISSIONS.get(current_actor(), set()):
        raise ToolError("missing refunds.approve")
    return f"Refund of Rs {amount_inr} approved for {order_id}"


async def main():
    open(AUDIT_FILE, "w").close()
    async with Client(mcp) as client:
        for user in ["asha", "ravi"]:
            demo_user.set(user)
            await client.call_tool("approve_refund", {"order_id": "OD-7781", "amount_inr": 1499})
    with open(AUDIT_FILE, encoding="utf-8") as f:
        for line in f:
            event = json.loads(line)
            print(event["actor"], event["tool"], event["outcome"], event.get("reason", "-"), event["args_sha256"])


if __name__ == "__main__":
    asyncio.run(main())
```

### 7.2 Code explanation

- current_actor takes the subject from the verified OAuth token when the server runs behind OAuth. The demo context variable stands in for it here.
- fingerprint stores a short SHA-256 of the arguments. You can later prove which arguments were used without keeping customer data in the audit log.
- audited writes the event in a finally block so success and denial and crashes all produce exactly one event.
- The file is JSON Lines with one event per line which is the format most log shippers expect.
- Running the file prints the following. Both calls used the same arguments so both have the same fingerprint.

```text
asha approve_refund ok - 62b63f92ec54
ravi approve_refund denied missing refunds.approve 62b63f92ec54
```

### 7.3 Best coding practices

- Record actor and action and target and outcome and time for every sensitive operation including denied ones.
- Use one structured schema across services.
- Keep audit events out of reach of the identities they record.
- Never write secrets or tokens into audit events and avoid raw personal data.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Python's logging module or structlog for writing structured JSON events.
- Log shippers such as Fluent Bit and Vector that move events to a central store.
- OpenTelemetry logs for a vendor neutral pipeline that also links events to traces.

### 8.2 Frameworks

Central stores such as Elasticsearch or OpenSearch and Grafana Loki and Splunk and cloud logging services index events for search. Object storage with write once retention such as S3 Object Lock keeps long term copies that cannot be changed.

### 8.3 Tools

Use the search tool of your log store to filter by actor and resource and time window. SIEM tools add correlation rules that raise alerts on suspicious patterns.

### 8.4 When to use each

Use a local JSON Lines file plus a log shipper for a single server. Use a central log store with write once retention once several services or compliance rules are involved.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Incidents can be reconstructed from facts instead of guesses.
- Denied attempts show attacks while they are happening.
- People and agents behave more carefully when they know actions are recorded.

### 9.2 Drawbacks

- Storage and indexing cost grows with traffic.
- Noisy or unstructured events make the important ones hard to find.

### 9.3 Trade-offs

Auditing costs storage and some engineering effort. In return it gives you the ability to answer exactly what happened.

### 9.4 Common mistakes

- Recording only successful actions and missing every denied attempt.
- Leaving out the actor or the target so events cannot be tied to anyone.
- Storing audit events in the same database the application can edit.
- Writing tokens or full request bodies into the audit log.

---

## 10. Best Practices

### 10.1 Industry standards

Security standards such as ISO 27001 and SOC 2 expect audit logging of security relevant events with protection and retention. In India the CERT-In directions of 2022 require service providers to keep logs of their ICT systems for 180 days within India.

### 10.2 Optimization techniques

Write audit events asynchronously through a buffer or queue so the action does not wait for the audit store.

### 10.3 Performance recommendations

Index the fields you search most such as actor and action and target and time. Move old events to cheaper storage after the period when they are searched often.

---

## 11. Real Company Usage

### 11.1 Where it shows up in practice

- AWS CloudTrail records API calls in an AWS account. Its log file integrity validation uses SHA-256 hashes and signed digest files to show whether logs were changed.
- Google Cloud Audit Logs always record Admin Activity logs and these cannot be turned off.
- GitHub organisations have an audit log that records actions such as repository deletion and permission changes.
- Kubernetes has a built in audit log for every request to its API server controlled by an audit policy.

### 11.2 Production architecture

A typical production system writes structured audit events from every service to a shipper. The shipper forwards them to a central searchable store and to write once storage for long term retention. Alerts watch the stream for unusual patterns.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an MCP server that writes a JSON audit event for every tool call and make the log tamper evident.

### 12.2 Step-by-step implementation

1. Write an audited decorator that records actor and tool and argument fingerprint and outcome and duration.
2. Call a tool as an allowed user and as a denied user and check both events.
3. Add a hash chain to the events and a verify function.
4. Edit one past event and confirm that verify reports where the chain breaks.

### 12.3 Production-ready approach

A production ready approach ships events to a central store with write once retention and keeps the hash chain or signed digests for integrity. It alerts on unusual patterns and on gaps in the trail.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an audit write placed after the action without a finally block. When the action raises an error no event is written so the failed attempts vanish.

### 13.2 Debugging techniques

Start an investigation from the trail of the specific resource or identity involved. Narrow it to a time window and then read events in order.

### 13.3 Monitoring

Alert on unusual patterns such as a burst of denied calls or one identity using a destructive tool many times. Also alert when a service stops sending events since a silent gap can hide an attack.

### 13.4 Logging

Every sensitive action must produce exactly one audit event. Treat a missing event as a bug. Keep audit events separate from debug logs so they are not deleted with them.

### 13.5 Security

Store audit logs separately from the systems they record. The identities being audited must not be able to change or delete them.

### 13.6 Cost optimization

Keep recent events in fast searchable storage and older events in cheaper archive storage. Retention rules decide when they can be deleted.

---

## 14. Summary

### 14.1 Key takeaways

- Auditing records who did what and when and with what outcome for every sensitive action.
- Audit logs must be append only and tamper evident and stored apart from the systems they record.
- Denied attempts matter as much as successful actions.

### 14.2 Important points to remember

- Use one structured schema and UTC timestamps.
- Never put secrets or raw personal data in audit events.
- The next module covers advanced MCP concepts starting with multi-server orchestration.

### 14.3 Quick revision

Auditing creates a structured and tamper evident record of every sensitive action on an MCP server including denied ones. It lets a team rebuild incidents from facts. This closes the authentication and security module. The next module covers advanced MCP concepts starting with multi-server orchestration.

