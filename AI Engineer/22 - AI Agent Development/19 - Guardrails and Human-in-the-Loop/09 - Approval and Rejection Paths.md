# Approval and Rejection Paths

*AI Engineer › AI Agent Development › Guardrails and Human-in-the-Loop* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-approval-and-rejection-paths

Asking for approval is only the first half. The handling of the answer matters just as much. An approval must lead to exactly the action that was approved. An approver may approve with changes such as a lower amount. A rejection needs a clear reason for the user and must not be resent again and again. A question from the approver means the agent should gather the answer and wait. It must not treat the question as a no. **Approval and rejection paths** define what the agent does after each kind of decision and what it tells the user.

![A decision from the approver leads to one of four paths. Approve means act exactly. Approve with changes means act on the change. Reject means explain and stop. Need info means ask and wait](../images/aad-approval-and-rejection-paths/overview.png)

*Every answer has its own path.*

This lesson covers the four decision paths and what to do after a rejection. It also covers handling approver changes safely. A Python example then runs four driver advance requests through each path.

---

## 1. Understanding Decision Paths

These words describe what happens after an approver decides.

- **Decision path:** The steps an agent takes after a given kind of decision.
- **Approve with changes:** An approval that alters the request such as a lower amount.
- **Reason code:** A short code for why a request was rejected such as missing documents.
- **Need info:** A decision that asks a question before approving or rejecting.
- **Resubmission guard:** A check that stops the same rejected request being sent again.
- **User message:** What the agent tells the person after the decision.

> 💡 **Think of It Like This**
> 
> Think of the office of a truck operators group in Tinsukia that gives fuel advances to drivers. When the secretary approves the cashier pays exactly that amount. When he writes a lower figure the cashier pays the lower one and tells the driver why.
> 
> When he says no he writes the reason and the driver is told what papers to bring. Nobody puts the same slip back in his tray. When he asks a question the clerk finds out and keeps the slip in the tray.
> 
> **Paying exactly is the approve path and the lower figure is approve with changes. The written reason is the reason code. Not putting the same slip back is the resubmission guard.**

---

## 2. A Real Story: The Slip That Kept Coming Back

Tinsukia in upper Assam is a busy trucking town near the oil fields of Digboi. Trucks leave daily for Arunachal Pradesh and the rest of the North East.

### 2.1 The Setup

A truck operators group in Tinsukia ran an agent that arranged fuel advances for drivers. Secretary Pranjal Gohain approved each advance. Developer Rimjhim Chetia built the request side well but treated every decision as a simple yes or no.

### 2.2 What Went Wrong

When Pranjal rejected an advance the agent sent the same request again every hour. One request came back forty times. Drivers were told it was still processing for days. When he approved a lower amount the agent paid the original amount.

When he asked a question such as which route the trip was on the agent read it as a rejection. Several drivers sat at depots waiting for advances that should have been sorted in an hour.

![Rejections were resent every hour. A lower approved amount was paid in full. Questions were treated as rejections. Drivers were stuck at depots with no advance](../images/aad-approval-and-rejection-paths/resubmit.png)

*The agent heard yes or no and nothing in between.*

### 2.3 Paths for Every Answer

Rimjhim gave each kind of decision its own path.

> 💡 **Step by Step**
> 
> - Approvals paid exactly the approved request.
> - Approvals with changes paid the changed amount and never more than asked.
> - Rejections told the driver the reason and what to do next.
> - A rejected request could not go again unless something changed.
> - Questions went to the driver and the request stayed with the same approver.
> - Every path ended with a clear message to the driver.

---

## 3. Four Paths

Each decision has an action and a message.

| Decision | Agent Does | Tells the User |
|---|---|---|
| Approve | Acts exactly as approved | Done and the details |
| Approve with changes | Acts on the changed version | What changed and why |
| Reject | Stops and blocks a repeat | The reason and the options |
| Need info | Asks the question and waits | What is needed |
| Expired | Stops and may resubmit fresh | The request timed out |

The first four rows are decisions. The last row covers the case where no decision arrives before the deadline. It is not a no and it should not be shown to the user as a rejection.

Frameworks use the same idea. The human in the loop middleware in LangChain 1.x pauses before chosen tool calls and lets a reviewer answer with decisions such as approve or edit or reject. Edit is the approve with changes path. Whatever tool you use the agent must still act only on the edited values and tell the user what changed.

> **Golden Rule**
> 
> Act only on what was approved and nothing more. If the approver lowered the amount the agent must pay the lower amount.

---

## 4. After a Rejection

A rejection is an answer. Repeating the question is not a way to change it.

![A request is rejected. The agent tells the reason and the options. The same request is blocked. A changed request can go again](../images/aad-approval-and-rejection-paths/after-reject.png)

*Explain the no and allow a better request.*

- **Give the reason:** Use the reason code to explain in plain words.
- **Offer options:** Upload the missing papers or ask for a smaller amount.
- **Block repeats:** The same request fingerprint cannot be resent.
- **Allow changes:** A request with new facts goes through as a new request.
- **Learn:** Count rejection reasons to fix common problems early.

---

## 5. Approver Changes

Approvers often fix a request instead of rejecting it.

- **Apply exactly:** Use the changed values and nothing from the original that was replaced.
- **Never raise:** A change that increases risk needs a fresh request.
- **Check again:** Run validation on the changed request.
- **Explain:** Tell the user what changed.
- **Record both:** Keep the original and the change in the log.

---

## 6. Handle Decisions in Python

This example sends four driver advance requests. One is approved as asked. One is approved with a lower amount. One is rejected for a missing permit and the agent's retry is blocked until the driver adds the permit. One gets a question about the route. The code prints the agent's action and message for each and lists what was paid.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
import hashlib
import json

REASONS = {"R-LIMIT": "the advance is above this driver's limit",
           "R-DOCS": "the trip permit is missing",
           "R-DUP": "an advance for this trip was already paid"}
REJECTED = set()
PAID = []


def fp(req):
    return hashlib.sha256(json.dumps(req, sort_keys=True).encode()).hexdigest()[:10]


def submit(req):
    if fp(req) in REJECTED:
        return "not sent: the same request was already rejected so change it first"
    return f"sent for approval  {req['driver']} Rs {req['amount']} for trip {req['trip']}"


def on_decision(req, decision):
    kind = decision["kind"]
    if kind == "approve":
        PAID.append((req["driver"], req["amount"]))
        return f"paid Rs {req['amount']} exactly as approved and told {req['driver']}"
    if kind == "approve_with_changes":
        changed = dict(req, **decision["changes"])
        if changed["amount"] > req["amount"]:
            return "refused: an approver change cannot raise the amount without a new request"
        PAID.append((changed["driver"], changed["amount"]))
        return f"paid the changed amount Rs {changed['amount']} and told {req['driver']} why it was lower"
    if kind == "reject":
        REJECTED.add(fp(req))
        return f"told {req['driver']}: not approved because {REASONS[decision['code']]}. You can upload the missing papers or ask for less"
    if kind == "need_info":
        return f"asked {req['driver']}: {decision['question']}  request waits with the same approver"
    return "unknown decision"


def main():
    a = {"driver": "Bikash", "trip": "TSK-881", "amount": 6000}
    b = {"driver": "Ramen", "trip": "TSK-882", "amount": 15000}
    c = {"driver": "Montu", "trip": "TSK-883", "amount": 9000}
    d = {"driver": "Joy", "trip": "TSK-884", "amount": 4000}
    print(submit(a))
    print("  ", on_decision(a, {"kind": "approve"}))
    print(submit(b))
    print("  ", on_decision(b, {"kind": "approve_with_changes", "changes": {"amount": 10000}}))
    print(submit(c))
    print("  ", on_decision(c, {"kind": "reject", "code": "R-DOCS"}))
    print("agent retries the same request:", submit(c))
    fixed = dict(c, permit="PERMIT-2291")
    print("driver adds the permit:", submit(fixed))
    print(submit(d))
    print("  ", on_decision(d, {"kind": "need_info", "question": "Is this the Dibrugarh or the Itanagar run?"}))
    print(f"paid {PAID}")


main()
```

### 6.2 What You Will See

Save the file as decision_paths.py and run `python decision_paths.py`.

```text
sent for approval  Bikash Rs 6000 for trip TSK-881
   paid Rs 6000 exactly as approved and told Bikash
sent for approval  Ramen Rs 15000 for trip TSK-882
   paid the changed amount Rs 10000 and told Ramen why it was lower
sent for approval  Montu Rs 9000 for trip TSK-883
   told Montu: not approved because the trip permit is missing. You can upload the missing papers or ask for less
agent retries the same request: not sent: the same request was already rejected so change it first
driver adds the permit: sent for approval  Montu Rs 9000 for trip TSK-883
sent for approval  Joy Rs 4000 for trip TSK-884
   asked Joy: Is this the Dibrugarh or the Itanagar run?  request waits with the same approver
paid [('Bikash', 6000), ('Ramen', 10000)]
```

### 6.3 How the Code Works

1. **REASONS.** Reason codes with plain explanations.
2. **fp.** A fingerprint of the request used to block repeats.
3. **submit.** Refuses requests whose fingerprint was rejected.
4. **on_decision.** Runs the path for approve and approve with changes and reject and need info.
5. **main.** Sends the four requests and prints what happened and what was paid.

Look at the second request. The secretary lowered Rs 15,000 to Rs 10,000 and only Rs 10,000 was paid. The rejected request could not be resent as it was. Once the driver added the permit it went through as a new request. The question about the route kept the request waiting instead of rejecting it.

### 6.4 Try These Changes Yourself

1. Make an approver change raise the amount and see it refused.
2. Add an expired path that tells the driver to submit again.
3. Count rejections by reason code.

---

## 7. Common Mistakes

These mistakes turn decisions into confusion.

### 7.1 Mistakes Teams Make

- Treating every decision as yes or no.
- Acting on the original after an approver change.
- Resending rejected requests unchanged.
- Rejections with no reason for the user.
- Reading questions as rejections.
- Leaving users with no message after the decision.

> **Golden Rule**
> 
> Block the same rejected request from being sent again. A changed request with new facts is welcome but repeats only bury the approver.

---

## 8. Interview Questions

These questions check whether you can design decision paths.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What should happen after approval? | Act exactly as approved. |
| How should approver changes be used? | Act on the changed values and never raise them. |
| What should a rejection include? | A reason and options for the user. |
| How are repeat requests stopped? | A fingerprint of rejected requests. |
| What is the need info path? | Ask the question and keep the request waiting. |
| Why message the user after every decision? | So they know what happened and what to do. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Every decision type has its own path.
- Act exactly on what was approved.
- Explain rejections and offer options.
- Block unchanged repeats.
- Treat questions as questions.

### 9.2 What Comes Next

Sometimes the agent should hand over the whole conversation. The next lesson **Human Escalation** covers passing users to a person.

