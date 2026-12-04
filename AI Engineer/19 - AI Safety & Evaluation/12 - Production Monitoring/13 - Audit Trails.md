# Audit Trails

*AI Engineer › AI Safety & Evaluation › Production Monitoring* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/audit-trails

Earlier lessons on Authentication Authorization and Logging covered how a system knows who is acting what they may do and how it records events. This lesson covers Audit Trails: a tamper-evident record of who did what to which resource and when across an AI system. That includes people changing prompts and models and also AI agents taking actions on behalf of users.

![Every sensitive action taken across a model deployment an audit trail recording who did what and when a complete trustworthy history anyone can review later](../images/audit-trails/1785948381769-367818297.png)

*This is exactly what an audit trail provides: a complete trustworthy record of every sensitive action taken across a deployment.*

---

## 1. Introduction

### 1.1 What is it?

An audit trail is an append-only record of security relevant actions. Each entry answers six questions: who acted which action was taken on which resource when it happened from where and whether it succeeded or was denied. In an AI system the actions include deploying a model changing a prompt or guardrail reading user conversations exporting data and tool calls made by an agent.

### 1.2 Why does it exist?

Without an audit trail nobody can say for certain who changed what or when especially after something has gone wrong. Audit trails exist for accountability for incident investigation and for compliance. Regulations and standards often require them. For example the EU AI Act asks high-risk AI systems to keep automatic logs and India's CERT-In directions require organisations to retain ICT system logs for 180 days.

### 1.3 Why should you learn it?

AI systems add new kinds of sensitive actions. A prompt edit can change what thousands of users are told and an agent can issue refunds or send emails. Engineers building these systems are expected to design audit trails that cover both human and agent actions and that hold up in a security review.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A bank keeps a detailed record of every transaction showing exactly who did what and when supporting trust and investigation if something ever looks wrong. An audit trail gives a model deployment that same detailed trustworthy record of every sensitive action.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fintech support bot suddenly started telling users that KYC was optional. The team found that someone had edited the production prompt but the prompt tool kept no history of who changed it or what it said before. It took two days to reconstruct the old prompt. With an audit trail recording actor before and after for every prompt change the fix and the conversation with the compliance team would have taken minutes.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Authentication and Authorization decide who can act and what they may do. They do not keep a durable record of what was actually done. Audit trails are that record and they must be trustworthy enough that even an administrator cannot quietly rewrite them.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Audit log | The stored record of security relevant actions with actor action resource time and outcome |
| Actor | The user service account or AI agent that performed the action |
| Attribution | Tying every action to a specific identity and for agents also to the user they acted for |
| Append-only | New entries can be added but existing entries are never changed or deleted by the application |
| Tamper evidence | A way to detect changes such as hash chaining where each entry includes the hash of the previous one |
| WORM storage | Write once read many storage such as S3 Object Lock that blocks deletion for a retention period |
| Retention period | How long entries must be kept which is usually set by law or company policy |

### 3.2 Fundamental principles

An audit trail is not the same as application logging. Logs help engineers debug and are often sampled rotated or deleted. Audit entries prove what happened and must be complete and kept for a fixed retention period.

![No audit trail meaning nobody can say for certain who changed what or when compared with an audit trail meaning every sensitive action is recorded attributable and reviewable](../images/audit-trails/1785948383743-402959152.png)

*This comparison shows exactly why an audit trail matters for accountability once something needs to be investigated after the fact.*

Record the change and not only the event. For configuration changes store the before and after values or version IDs. For agent tool calls store the tool the arguments the user the agent acted for and the result.

Do not put secrets or unnecessary personal data in audit entries. Reference a conversation by ID rather than copying its text since the audit log is kept for a long time and many reviewers can read it.

### 3.3 Important components

- Emit points in the code where every sensitive action writes an audit event including denied attempts.
- A consistent event schema with actor action resource time source request ID outcome and details.
- Tamper-evident storage such as hash chained entries written to WORM storage or a managed audit service.
- Restricted read access and a query interface for investigations and compliance reviews.
- Monitoring that alerts when audit events stop arriving or when unusual actions appear.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A person service or agent attempts a sensitive action such as deploying a model or calling a refund tool.
> - Authorization allows or denies it.
> - The service writes an audit event with actor action resource time request ID outcome and details in both cases.
> - The event is chained to the previous one and shipped to append-only storage.
> - Reviewers query the trail during incidents and audits and verify that the chain is intact.

### 4.2 Internal processing

Internally the audit event should be written as part of the action and not as an optional afterthought. A common pattern is a decorator or middleware around every sensitive endpoint so new endpoints cannot forget to audit. The event goes to a durable queue first so a slow audit store does not block the action but the action should fail if the event cannot be queued at all.

![A user performing a sensitive action like deploying or accessing a model the action recorded with who what and when it happened the record stored immutably not editable after the fact the full history reviewable later for an audit or investigation](../images/audit-trails/1785948385357-209930545.png)

*This flow is exactly the practical process behind building a trustworthy complete history of sensitive actions.*

### 4.3 Data flow

Events flow from application services the deployment pipeline the model gateway and the agent runtime into one audit stream. From there they land in immutable storage for the retention period and in a searchable store for investigations. Cloud audit services such as AWS CloudTrail and Google Cloud Audit Logs add infrastructure events like who changed an IAM policy or deleted a bucket so the full picture combines both sources.

![Why audit trails matter for trustworthy model operations including providing clear accountability for every sensitive action taken supporting investigating exactly what happened after an incident and helping meet compliance and regulatory requirements around sensitive systems](../images/audit-trails/1785948387141-284776342.png)

*Recognizing these benefits together is exactly why audit trails are considered essential for any sensitive production model deployment.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Multiple users interacting with a model deployment's sensitive operations have every action recorded with full attribution automatically. Records are stored immutably in a dedicated audit log system giving a complete trustworthy history that supports review investigation and compliance.

![Multiple users interacting with a model deployment's sensitive operations every sensitive action recorded with full attribution automatically records stored immutably in a dedicated audit log system a complete trustworthy history supporting review investigation and compliance](../images/audit-trails/1785948388794-526773093.png)

*This end-to-end view is exactly how an audit trail turns individual sensitive actions into a complete trustworthy operational history.*

### 5.2 Component interaction

- Authentication supplies the actor identity and Authorization supplies the allow or deny decision that each entry records.
- Logging covers general debugging detail while the audit trail keeps only security relevant actions with longer retention.
- Tracing gives a request ID that links an audit entry to the full trace of what the model and its tools did.

### 5.3 Scalability considerations

Audit events are small but they are never sampled. Write them asynchronously to a queue or stream and batch them into storage. Partition the store by time so old partitions can move to cheaper storage while staying immutable.

### 5.4 Where it fits in production

Audit trails run continuously in any production system handling sensitive operations supporting both day-to-day accountability and formal compliance requirements.

---

## 6. Examples

### 6.1 Beginner example

A decorator records an audit entry for every call to a sensitive function including failed attempts. Using a decorator means each new sensitive function only needs one line to be audited.

```python
import json
from datetime import datetime, timezone
from functools import wraps

AUDIT_FILE = "audit.jsonl"

def audited(action):
    def decorator(fn):
        @wraps(fn)
        def wrapper(actor, resource, **details):
            outcome = "success"
            try:
                return fn(actor, resource, **details)
            except Exception:
                outcome = "failure"
                raise
            finally:
                entry = {
                    "time": datetime.now(timezone.utc).isoformat(timespec="seconds"),
                    "actor": actor,
                    "action": action,
                    "resource": resource,
                    "details": details,
                    "outcome": outcome,
                }
                with open(AUDIT_FILE, "a") as f:
                    f.write(json.dumps(entry) + "\n")
        return wrapper
    return decorator

@audited("prompt.update")
def update_prompt(actor, resource, version):
    if not version.startswith("v"):
        raise ValueError("bad version")
    return f"{resource} now at {version}"

open(AUDIT_FILE, "w").close()
print(update_prompt("priya@corp.in", "support-prompt", version="v8"))
try:
    update_prompt("intern@corp.in", "support-prompt", version="8")
except ValueError:
    pass
for line in open(AUDIT_FILE):
    e = json.loads(line)
    print(e["actor"], e["action"], e["details"], e["outcome"])

```

Output:

```text
support-prompt now at v8
priya@corp.in prompt.update {'version': 'v8'} success
intern@corp.in prompt.update {'version': '8'} failure
```

### 6.2 Intermediate example

The value of an audit trail is in the questions it can answer. This example stores entries in SQLite and answers three common investigation questions.

```python
import sqlite3

db = sqlite3.connect(":memory:")
db.execute("CREATE TABLE audit (time TEXT, actor TEXT, action TEXT, resource TEXT, outcome TEXT)")
db.executemany("INSERT INTO audit VALUES (?, ?, ?, ?, ?)", [
    ("2026-11-20T09:12:00Z", "priya@corp.in", "prompt.update", "support-prompt", "success"),
    ("2026-11-21T14:05:00Z", "svc-deployer", "model.deploy", "support-bot", "success"),
    ("2026-11-22T23:41:00Z", "arjun@corp.in", "logs.export", "chat-transcripts", "success"),
    ("2026-11-22T23:43:00Z", "arjun@corp.in", "logs.export", "chat-transcripts", "success"),
    ("2026-11-23T10:00:00Z", "intern@corp.in", "guardrail.disable", "pii-filter", "denied"),
])

print("Who changed production config this week?")
for row in db.execute(
    "SELECT time, actor, action, resource FROM audit "
    "WHERE action IN ('prompt.update', 'model.deploy', 'guardrail.disable') AND outcome = 'success' ORDER BY time"
):
    print(" ", row)

print("Who exported user transcripts?")
for row in db.execute(
    "SELECT actor, COUNT(*) FROM audit WHERE action = 'logs.export' GROUP BY actor"
):
    print(" ", row)

print("Denied attempts:", db.execute("SELECT actor, action FROM audit WHERE outcome = 'denied'").fetchall())

```

Output:

```text
Who changed production config this week?
  ('2026-11-20T09:12:00Z', 'priya@corp.in', 'prompt.update', 'support-prompt')
  ('2026-11-21T14:05:00Z', 'svc-deployer', 'model.deploy', 'support-bot')
Who exported user transcripts?
  ('arjun@corp.in', 2)
Denied attempts: [('intern@corp.in', 'guardrail.disable')]
```

Two late night transcript exports by one person and a denied attempt to disable the PII filter are exactly the patterns a security reviewer looks for.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An agent that can issue refunds writes an audit event for every refund tool call with the customer it acted for the order ID the amount and the policy check result. When a customer disputes a refund the support team finds the request ID in the audit trail and opens the linked trace to see the exact conversation and model output that led to the action.

---

## 7. Code Implementation

### 7.1 Complete implementation

A plain list is easy to edit without anyone noticing. This implementation chains entries with SHA-256 so each entry contains the hash of the previous one. Changing any old entry breaks the chain and verify reports where.

```python
import hashlib
import json
from datetime import datetime, timezone

class AuditTrail:
    GENESIS = "0" * 64

    def __init__(self):
        self.entries = []

    def _hash(self, body):
        return hashlib.sha256(json.dumps(body, sort_keys=True).encode()).hexdigest()

    def record(self, actor, action, resource, outcome="success", request_id=None, **details):
        body = {
            "seq": len(self.entries) + 1,
            "time": datetime.now(timezone.utc).isoformat(timespec="seconds"),
            "actor": actor,
            "action": action,
            "resource": resource,
            "outcome": outcome,
            "request_id": request_id,
            "details": details,
            "prev_hash": self.entries[-1]["hash"] if self.entries else self.GENESIS,
        }
        entry = {**body, "hash": self._hash(body)}
        self.entries.append(entry)
        return entry

    def verify(self):
        prev = self.GENESIS
        for entry in self.entries:
            body = {k: v for k, v in entry.items() if k != "hash"}
            if body["prev_hash"] != prev or self._hash(body) != entry["hash"]:
                return f"tampering detected at seq {entry['seq']}"
            prev = entry["hash"]
        return f"chain intact ({len(self.entries)} entries)"

trail = AuditTrail()
trail.record("priya@corp.in", "prompt.update", "support-prompt", request_id="req-101",
             before="v7", after="v8")
trail.record("svc-deployer", "model.deploy", "support-bot", request_id="req-102",
             model="chat-model-2026-09")
trail.record("support-agent", "tool.call", "refund_api", request_id="req-103",
             order_id="ORD-5521", amount_inr=1499)
trail.record("intern@corp.in", "guardrail.disable", "pii-filter", outcome="denied", request_id="req-104")

print(trail.verify())
for e in trail.entries:
    print(e["seq"], e["actor"], e["action"], e["outcome"])

trail.entries[2]["details"]["amount_inr"] = 14990
print(trail.verify())

```

Output:

```text
chain intact (4 entries)
1 priya@corp.in prompt.update success
2 svc-deployer model.deploy success
3 support-agent tool.call success
4 intern@corp.in guardrail.disable denied
tampering detected at seq 3
```

### 7.2 Code explanation

- record builds the entry body including prev_hash and then hashes the body with sorted keys so the hash is stable.
- The first entry links to a fixed genesis value of 64 zeros.
- Each entry stores actor action resource outcome request ID and details such as before and after versions or tool arguments.
- The denied guardrail attempt is recorded too because failed attempts are often the most important evidence.
- verify recomputes every hash and link. Editing the refund amount in entry 3 is detected at once.
- Hash chaining only detects tampering. Someone who can rewrite the whole file could rebuild the chain so production systems also store entries in WORM storage or periodically publish the latest hash somewhere separate.

### 7.3 Best coding practices

- Audit through middleware or decorators so no sensitive endpoint is missed.
- Record denied and failed attempts as well as successes.
- Store before and after values for configuration changes and IDs instead of raw personal data.
- Use UTC timestamps and a request ID that links to traces.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- AWS CloudTrail Google Cloud Audit Logs and Azure Monitor activity logs record infrastructure and API actions.
- Amazon S3 Object Lock in compliance mode and similar WORM features keep audit files undeletable for the retention period.
- Organisation audit logs from model providers such as the OpenAI Audit Logs API record admin actions like API key and member changes.
- LLM observability tools such as Langfuse and LangSmith keep traces that audit entries can link to by request ID.

### 8.2 Frameworks

Kubernetes has a built-in audit log configured through an audit policy that records requests to the API server such as who changed a deployment or read a secret.

### 8.3 Tools

SIEM tools such as Splunk Elastic Security and Microsoft Sentinel collect audit events from many sources and run alerts and searches across them.

### 8.4 When to use each

Use general logging covered earlier for broad operational detail and a dedicated audit trail specifically for sensitive security-relevant actions needing strong accountability.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides clear accountability for every sensitive action taken.
- Supports investigating exactly what happened after a real incident.

### 9.2 Drawbacks

- Keeping a complete immutable history for years needs real storage and careful access control.
- Deciding which actions are sensitive enough to audit takes judgement and must be reviewed as the system grows.
- Audit logs can leak personal data if entries copy raw content instead of IDs.

### 9.3 Trade-offs

Audit trails trade some storage and implementation effort for strong accountability and compliance support.

### 9.4 Common mistakes

- Storing audit entries where the application or an admin can edit or delete them.
- Recording only successful actions and missing denied attempts.
- Logging agent tool calls without the user the agent was acting for.
- Copying full prompts or conversations with personal data into the audit log.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice records every sensitive action immutably with clear attribution as a standard part of running a production system responsibly.

### 10.2 Optimization techniques

Store audit logs in a dedicated append-only system separate from general application logs reinforcing immutability.

### 10.3 Performance recommendations

Design audit recording to be fast and reliable since it should never meaningfully slow down the action it is recording.

---

## 11. Real Company Usage

### 11.1 Cloud providers

AWS CloudTrail Google Cloud Audit Logs and Azure activity logs are standard services that record who called which API and when. They are the default audit source for infrastructure changes in most companies.

### 11.2 Model providers

OpenAI offers an Audit Logs API for organisation admins that records events such as API key creation and member changes so enterprises can feed them into their own security tools.

### 11.3 Regulation

Article 12 of the EU AI Act requires high-risk AI systems to automatically record logs over their lifetime. In India the CERT-In directions of 2022 require service providers to keep logs of their ICT systems for 180 days. Standards such as SOC 2 and ISO 27001 also expect audit logging controls.

### 11.4 Production architecture

A typical production architecture records every deployment access and configuration change immutably supporting both internal accountability and external compliance review.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an audit trail for an internal LLM platform where teams edit prompts deploy models and run an agent that can create support tickets.

### 12.2 Step-by-step implementation

1. List the sensitive actions: prompt edits model deploys guardrail changes transcript exports and agent tool calls.
2. Define one event schema with actor action resource time request ID outcome and details.
3. Add a decorator or middleware that writes an event for every one of these actions including denials.
4. Chain the entries with SHA-256 and write daily files to WORM storage.
5. Write three investigation queries such as who changed the production prompt last week.
6. Add an alert when no audit events arrive for 15 minutes during business hours.

### 12.3 Production-ready approach

A production-ready approach records every genuinely sensitive action immutably with clear attribution stored durably and separately from general application logs.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are new endpoints added without audit calls audit writes that fail silently when the queue is down and timestamps in mixed time zones that make the order of events confusing during an investigation.

### 13.2 Debugging techniques

During an incident start from the audit trail to find who changed what and when and then follow the request ID into Logging and Tracing for the full technical detail. Run the chain verification before relying on the trail as evidence.

### 13.3 Monitoring

Monitor the audit logging system itself since a failure there silently undermines accountability across the whole deployment.

### 13.4 Logging

Keep audit logs distinct from general application logs covered earlier since they serve a specifically security- and compliance-focused purpose.

### 13.5 Security

Protect audit logs from unauthorized modification since a tamperable audit trail provides little real accountability.

### 13.6 Cost optimization

Retain audit logs for as long as compliance or business needs require balancing thoroughness against long-term storage cost.

---

## 14. Summary

### 14.1 Key takeaways

- Audit trails record who did what to which resource and when including denied attempts.
- In AI systems they must cover prompt and model changes data access and agent tool calls.
- Append-only storage tamper evidence and controlled access make the trail trustworthy.

### 14.2 Important points to remember

- Audit every sensitive action through middleware so none are missed.
- Keep audit logs separate from debug logs with their own retention and access rules.
- Store IDs and before and after versions rather than secrets or raw personal data.

### 14.3 Quick revision

Audit Trails record who did what to which resource and when across an AI system. They cover human changes to prompts models and guardrails as well as actions taken by agents. Append-only tamper-evident storage and clear attribution make them reliable for incident investigation and compliance.

