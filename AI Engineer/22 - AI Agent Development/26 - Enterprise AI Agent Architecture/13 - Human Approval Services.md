# Human Approval Services

*AI Engineer › AI Agent Development › Enterprise AI Agent Architecture* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-human-approval-services

Many agent actions need a person to say yes first. Paying a claim and refunding a large order and changing a contract all fall in this group. If every agent team builds its own approval step each one works differently. Some send emails and some post in chat groups. Requests get lost and approvers are picked at random. Sometimes the person who asked also approves. Sometimes the agent changes the amount after the yes. **A human approval service** is one shared service that every agent uses to ask for approval. It routes each request to the right approver by rules such as amount and department. It escalates requests that wait past their deadline. It refuses approval by the requester. It ties the decision to an exact fingerprint of the payload so the agent can run only what was approved.

![An agent submits an approval request. It is routed to the right approver. It is escalated if it waits past its deadline. The decision is bound to the exact payload. The action runs only if it matches](../images/aad-human-approval-services/overview.png)

*One way to ask and one way to prove.*

This lesson covers what an approval request holds and how routing and escalation work. It also covers binding a decision to a payload. A Python example then runs insurance claim payouts through an approval service.

---

## 1. Understanding Approval Services

These words describe asking people to approve agent actions.

- **Approval request:** A record asking a person to allow one specific action.
- **Routing rule:** A rule that picks the approver such as by amount.
- **Service level:** How long a request may wait before escalation.
- **Escalation:** Moving a waiting request to a higher approver.
- **Payload fingerprint:** A hash of the exact action details that were approved.
- **Expiry:** The time after which an approval is no longer valid.

> 💡 **Think of It Like This**
> 
> Think of a claims office in Deoria with a printed approval slip. The slip names the claimant and the amount and the clerk who raised it. The amount decides whose desk it goes to.
> 
> If it sits on a desk for a whole day it moves up to the next officer. The cashier pays only the exact amount written on the signed slip.
> 
> **The slip is the approval request. Matching the written amount is the payload fingerprint. Moving up a desk is escalation.**

---

## 2. A Real Story: The Changed Amount

Deoria is a district in eastern Uttar Pradesh near the Bihar border. Many families there hold crop and health insurance policies.

### 2.1 The Setup

An insurance office in Deoria used agents to assess claims and prepare payouts. Large payouts needed a manager's approval. Each agent team had its own approval step. Most of them emailed a manager and waited for a reply. Branch head Alok Tiwari wanted claims paid within a week. Developer Shalini Gupta built the claim agent.

### 2.2 What Went Wrong

Emails were missed while managers were on leave. One staff member raised a claim for a relative and approved it himself. In another case the agent recalculated a claim after approval and paid Rs 9000 more than the approved amount.

An internal audit found dozens of payouts with weak or missing approvals.

![Agents emailed any manager for approval. Approvals were lost or self approved. Amounts were changed after approval. Claims were paid wrongly](../images/aad-human-approval-services/email.png)

*Approval without rules is only a formality.*

### 2.3 One Approval Service

Shalini built one approval service for all agents.

> 💡 **Step by Step**
> 
> - Agents submitted requests with the action and the exact payload.
> - The amount picked the approver tier.
> - Requests waiting eight hours moved to the next tier.
> - The requester could never approve their own request.
> - Each request stored a fingerprint of the payload.
> - The payout ran only if the payload still matched.

---

## 3. Routing Requests

Rules decide who sees each request.

![Requests up to Rs 50000 go to a claims officer. Up to Rs 2 lakh they go to a branch manager. Above Rs 2 lakh they go to a regional head](../images/aad-human-approval-services/route.png)

*The amount picks the desk.*

| Rule Input | Example |
|---|---|
| Amount | Higher amounts go to senior approvers |
| Department | Health claims go to the health desk |
| Risk score | Unusual claims need two approvers |
| Requester | Never routed to the requester |

> **Golden Rule**
> 
> Bind each approval to a fingerprint of the exact payload. If the agent changes even one number the old approval must no longer count.

---

## 4. What a Request Holds

An approver needs enough to decide quickly and well.

- **Action and payload:** Pay claim to Kamla Devi for Rs 145000.
- **Reason and evidence:** The agent's summary and links to documents.
- **Requester and agent:** Who asked and through which agent.
- **Deadline and expiry:** When to escalate and when approval lapses.
- **Fingerprint:** The hash used to check the payload at run time.

---

## 5. Escalation and Expiry

Approvals must neither stall nor last forever.

| Situation | Handling |
|---|---|
| No answer within the service level | Move to the next tier |
| Approver on leave | Delegate to a named backup |
| Approved but not run for two days | Expire and ask again |
| Rejected | Agent stops and tells the user why |

Agent frameworks give you the pause and resume part so the service only has to handle people. In LangGraph a node calls `interrupt()` with the approval request and the graph stops with its state saved by a checkpointer. When the approval service records a decision it resumes the same thread with `Command(resume=...)` and the node continues with the answer. The agent never holds a process open while a manager is on leave. In production store the full SHA-256 fingerprint and not a short prefix like the example below and compute it on the service side so the agent cannot supply its own.

---

## 6. An Approval Service in Python

This example submits three claim payouts. The amount routes each one to a claims officer or a branch manager. One claim was raised by the branch manager himself so the service skips him and routes it straight to the regional head. When he still tries to approve it he is refused. After eight hours a waiting request moves to the regional head who approves it. At payout time the agent tries to pay a changed amount and is blocked. The exact approved amount then goes through.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Hours are simulated.

```python
import hashlib
import json

TIERS = [(50000, "claims.officer"), (200000, "branch.manager"), (10**9, "regional.head")]
ESCALATE = {"claims.officer": "branch.manager", "branch.manager": "regional.head"}
SLA_HOURS = 8


def digest(payload):
    return hashlib.sha256(json.dumps(payload, sort_keys=True).encode()).hexdigest()[:10]


class ApprovalService:
    def __init__(self):
        self.requests = {}

    def submit(self, agent, requester, action, payload, hour):
        approver = next(name for limit, name in TIERS if payload["amount"] <= limit)
        while approver == requester and approver in ESCALATE:
            approver = ESCALATE[approver]
        rid = f"AP-{len(self.requests) + 1}"
        self.requests[rid] = {"agent": agent, "requester": requester, "action": action, "payload": payload,
                              "hash": digest(payload), "approver": approver, "status": "pending",
                              "opened": hour, "expires": hour + 48}
        return rid, approver

    def sweep(self, hour):
        out = []
        for rid, r in self.requests.items():
            if r["status"] == "pending" and hour - r["opened"] >= SLA_HOURS and r["approver"] in ESCALATE:
                old = r["approver"]
                r["approver"] = ESCALATE[old]
                r["opened"] = hour
                out.append(f"{rid} waited {SLA_HOURS} h with {old} so moved to {r['approver']}")
        return out

    def decide(self, rid, person, decision, hour):
        r = self.requests[rid]
        if person == r["requester"]:
            return "refused: requester cannot approve own request"
        if person != r["approver"]:
            return f"refused: assigned to {r['approver']}"
        if hour > r["expires"]:
            r["status"] = "expired"
            return "refused: request expired"
        r["status"] = decision
        r["decided_by"] = person
        return f"{decision} by {person}"

    def execute(self, rid, payload):
        r = self.requests[rid]
        if r["status"] != "approved":
            return f"blocked: status {r['status']}"
        if digest(payload) != r["hash"]:
            return "blocked: payload differs from what was approved"
        r["status"] = "executed"
        return f"paid Rs {payload['amount']} to {payload['claimant']}"


def main():
    svc = ApprovalService()
    print("Submitting claim payouts")
    claims = [
        ("claim-bot", "agent.sanjay", {"claimant": "Ramvilas Yadav", "amount": 32000}),
        ("claim-bot", "agent.sanjay", {"claimant": "Kamla Devi", "amount": 145000}),
        ("claim-bot", "branch.manager", {"claimant": "Suresh Gupta", "amount": 120000}),
    ]
    for agent, requester, payload in claims:
        rid, approver = svc.submit(agent, requester, "pay_claim", payload, hour=0)
        print(f"  {rid} Rs {payload['amount']:>6} -> {approver}")
    print()
    print("Decisions")
    print("  AP-1:", svc.decide("AP-1", "claims.officer", "approved", hour=2))
    print("  AP-3:", svc.decide("AP-3", "branch.manager", "approved", hour=3))
    for line in svc.sweep(hour=9):
        print("  " + line)
    print("  AP-2:", svc.decide("AP-2", "regional.head", "approved", hour=10))
    print()
    print("Execution")
    print("  AP-1:", svc.execute("AP-1", {"claimant": "Ramvilas Yadav", "amount": 32000}))
    print("  AP-2 changed by agent:", svc.execute("AP-2", {"claimant": "Kamla Devi", "amount": 154000}))
    print("  AP-2 as approved:", svc.execute("AP-2", {"claimant": "Kamla Devi", "amount": 145000}))
    print("  AP-3:", svc.execute("AP-3", {"claimant": "Suresh Gupta", "amount": 120000}))


main()
```

### 6.2 What You Will See

Save the file as approval_service.py and run `python approval_service.py`.

```text
Submitting claim payouts
  AP-1 Rs  32000 -> claims.officer
  AP-2 Rs 145000 -> branch.manager
  AP-3 Rs 120000 -> regional.head

Decisions
  AP-1: approved by claims.officer
  AP-3: refused: requester cannot approve own request
  AP-2 waited 8 h with branch.manager so moved to regional.head
  AP-2: approved by regional.head

Execution
  AP-1: paid Rs 32000 to Ramvilas Yadav
  AP-2 changed by agent: blocked: payload differs from what was approved
  AP-2 as approved: paid Rs 145000 to Kamla Devi
  AP-3: blocked: status pending
```

### 6.3 How the Code Works

1. **TIERS.** Amount limits for each approver.
2. **submit.** Picks the approver by amount and skips the requester then stores a fingerprint of the payload.
3. **sweep.** Escalates requests that waited past the service level.
4. **decide.** Refuses the requester and the wrong approver and expired requests.
5. **execute.** Runs only approved requests whose payload still matches.

Look at AP-3. The branch manager raised it so the service never routed it to him and sent it to the regional head at once. His attempt to approve it was still refused. It was pending at payout time so it was blocked. AP-2 waited eight hours with the branch manager and moved up to the regional head who approved it for Rs 145000. When the agent tried to pay Rs 154000 the fingerprint did not match. Only the approved amount went through.

### 6.4 Try These Changes Yourself

1. Require two approvers for claims above Rs 5 lakh.
2. Add a backup approver for someone on leave.
3. Expire approvals that are not executed within 24 hours.

---

## 7. Common Mistakes

These mistakes turn approval into a rubber stamp.

### 7.1 Mistakes Teams Make

- Each team building its own approval flow.
- Approvals by email with no record.
- Letting the requester approve.
- Approving a description instead of the exact payload.
- No escalation so requests wait for days.
- Approvals that never expire.

> **Golden Rule**
> 
> Show approvers the exact action and the evidence in one place. A vague request trains people to click yes without reading.

---

## 8. Interview Questions

These questions check whether you understand human approval services.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why one shared approval service? | Same rules and records for every agent. |
| How is the approver chosen? | By routing rules such as amount. |
| What is escalation? | Moving a waiting request to a higher approver. |
| Why fingerprint the payload? | So a changed action needs a new approval. |
| Who must never approve? | The requester. |
| Why expire approvals? | Facts change and old approvals become unsafe. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- One approval service for all agents.
- Route by rules.
- Escalate and expire.
- Block self approval.
- Run only the exact approved payload.

### 9.2 What Comes Next

A platform must see all its agents at once. The next lesson **Centralized Observability** covers shared logs and traces and metrics for every team.

