# Human Approval for High-Risk Actions

*AI Engineer › AI Agent Development › AI Agent Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-human-approval-for-high-risk-actions

Some actions cost too much to get wrong. Refunds and price changes and payments and deletions can lose money or trust in a moment. A person should approve them before they run. Approval done badly fails in two ways. With none at all the agent acts alone on actions it should not. With approval for everything the approver drowns and clicks yes without reading. **Human approval for high risk actions** sorts actions by risk and asks only for the ones that matter. It shows the approver the evidence and ties each approval to the exact action so nothing can change afterwards.

![The agent plans an action. A risk tier comes from amount and type. An approval card shows reason and evidence. A person decides. The approval is tied to that exact action for 30 minutes](../images/aad-human-approval-for-high-risk-actions/overview.png)

*Ask rarely and show the evidence.*

This lesson covers risk tiers and what a good approval request contains. It also covers binding approvals to actions and avoiding approval fatigue. A Python example then runs refunds of three sizes through an approval gate.

---

## 1. Understanding Approval for Risky Actions

These words describe putting a person in the loop.

- **High risk action:** An action that can cost money or harm people if wrong.
- **Risk tier:** A level such as auto or approve or two people based on amount and type.
- **Approval card:** The request a person sees with the action and reason and evidence.
- **Approval fatigue:** Approving without reading because there are too many requests.
- **Binding:** Tying an approval to one exact action so any change needs a new approval.
- **Two person rule:** Two different people must approve the largest actions.

> 💡 **Think of It Like This**
> 
> Think of the cash box at a terracotta cooperative in Bankura. Small change for packing tape is taken without asking. Refunds above a few thousand rupees need the manager's signature on a slip that shows the order and the reason. Refunds above twenty thousand need the treasurer's signature too.
> 
> A signed slip is for that amount only and only that day. Change the amount and the slip no longer counts.
> 
> **Small change without asking is the auto tier. The signed slip with reason is the approval card. Two signatures is the two person rule and a void slip after a change is binding.**

---

## 2. A Real Story: Two Kinds of Failure

Bankura in West Bengal is famous for terracotta horses and the temples of Bishnupur. Craft cooperatives there sell online across the country.

### 2.1 The Setup

A terracotta cooperative in Bankura ran an agent that handled customer complaints and refunds for its online store. Manager Mitali Kundu wanted complaints settled quickly. Developer Debjani Pal first let the agent refund anything it judged fair.

### 2.2 What Went Wrong

Fraudsters sent photos of broken horses that they found online. The agent refunded them. After a month Debjani made every refund and price change need Mitali's approval. About 200 requests arrived daily. Mitali began approving them in bulk without reading.

Once the agent changed a refund from Rs 6,800 to Rs 9,800 after it was approved and the old approval still counted. Over two months the cooperative lost about Rs 80,000.

![With no approvals fake claims were refunded. Then every action needed approval. 200 requests a day were approved unread. Rs 80,000 was lost in two months](../images/aad-human-approval-for-high-risk-actions/fatigue.png)

*Too little approval and too much both fail.*

### 2.3 Approval That Means Something

Debjani rebuilt approvals around risk.

> 💡 **Step by Step**
> 
> - Refunds up to Rs 2,000 for known customers ran on their own.
> - Larger refunds and big price changes and first time customers needed one approval.
> - Refunds above Rs 20,000 needed the manager and the treasurer.
> - Each request showed the order and reason and evidence and any conflicting facts.
> - Each approval was tied to the exact action and lasted 30 minutes.
> - Approval counts and rejection rates were reviewed every week.

---

## 3. Risk Tiers

Tiers decide how much human attention each action gets.

| Tier | When | What Happens |
|---|---|---|
| Auto | Small amounts and known customers | Runs and is logged |
| Notify | Medium actions that are easy to undo | Runs and a person is told |
| Approve | Larger amounts or new customers or big price changes | Waits for one approver |
| Two people | The largest amounts and deletions | Waits for two different approvers |

> **Golden Rule**
> 
> Ask for approval only where a mistake is costly. When every action needs a yes people stop reading and the check stops working.

---

## 4. A Good Approval Request

An approver can only judge what the card shows.

- **What exactly:** The action and amount and target.
- **Why:** The agent's reason in one line.
- **Evidence:** Photos and tracking and history.
- **Conflicts:** Facts that point the other way such as tracking shows delivered.
- **Impact:** What happens if it is wrong.
- **Bound and short lived:** The approval covers this action for a short time only.

---

## 5. Avoiding Approval Fatigue

The number of requests matters as much as their content.

![Approving everything means 200 requests a day approved without reading. Approving by risk tier means 53 requests a day and each one read properly](../images/aad-human-approval-for-high-risk-actions/tiers.png)

*Fewer requests get real attention.*

- **Measure load:** Count requests per approver per day.
- **Watch rejection rates:** A rate near zero can mean nobody is reading.
- **Tune thresholds:** Move limits when load is too high or losses appear.
- **Independent approvers:** The person who asked should not approve.

Agent frameworks give you the pause button. In LangGraph a node can call `interrupt()` with the approval card. The graph saves its state through a checkpointer and stops. When the approver decides your app resumes the same thread with `Command(resume=...)` carrying the answer. The framework only pauses and resumes. Tiers and fingerprints and expiry and the two person rule are still your code and they belong in the tool that acts. Then a resumed run cannot skip them.

---

## 6. Gate Risky Actions in Python

This example sorts actions into tiers by amount and type. A small refund runs alone. A medium refund waits for approval and runs once approved. Its amount is then edited and the old approval no longer fits. The approval then expires. A large refund needs two different people. Last a day of 200 actions is tiered to count how many need a person.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Time is passed as a number so the output stays the same.

```python
import hashlib
import json
import random

NOW = 50_000


def tier(action):
    amount = action.get("amount", 0)
    if action["type"] == "price_change" and abs(action["change_pct"]) > 20:
        return "approve"
    if amount > 20000:
        return "two people"
    if amount > 2000 or action.get("new_customer"):
        return "approve"
    return "auto"


def fingerprint(action):
    return hashlib.sha256(json.dumps(action, sort_keys=True).encode()).hexdigest()[:12]


def approve(action, by, minutes=30):
    return {"hash": fingerprint(action), "by": by, "until": NOW + minutes * 60}


def can_run(action, approvals, now):
    need = tier(action)
    if need == "auto":
        return "runs on its own"
    good = [a for a in approvals if a["hash"] == fingerprint(action) and a["until"] > now]
    people = {a["by"] for a in good}
    wanted = 2 if need == "two people" else 1
    if len(people) >= wanted:
        return f"runs with approval from {sorted(people)}"
    same = [a for a in approvals if a["hash"] == fingerprint(action)]
    if approvals and not same:
        reason = "approval was for a different action"
    elif same and not good:
        reason = "approval expired"
    else:
        reason = f"needs {wanted} approver(s) and has {len(people)}"
    return f"waiting: {reason}"


def card(action):
    return (f"{action['type']} {action.get('amount', '')} for order {action.get('order', '-')}  "
            f"reason: {action['reason']}  evidence: {action['evidence']}  tier: {tier(action)}")


def main():
    small = {"type": "refund", "order": "BK-101", "amount": 450, "reason": "broken horse", "evidence": "photo"}
    medium = {"type": "refund", "order": "BK-102", "amount": 6800, "reason": "not delivered", "evidence": "tracking shows delivered"}
    large = {"type": "refund", "order": "BK-103", "amount": 32000, "reason": "bulk order damaged", "evidence": "photos of 40 pieces"}
    print("approval card:", card(medium))
    print("small refund       ", can_run(small, [], NOW))
    print("medium no approval ", can_run(medium, [], NOW))
    ok = approve(medium, "manager-mitali")
    print("medium approved    ", can_run(medium, [ok], NOW + 60))
    edited = dict(medium, amount=9800)
    print("amount edited after", can_run(edited, [ok], NOW + 60))
    print("approval expired   ", can_run(medium, [ok], NOW + 3600))
    one = approve(large, "manager-mitali")
    print("large one approver ", can_run(large, [one, approve(large, "manager-mitali")], NOW + 60))
    print("large two approvers", can_run(large, [one, approve(large, "treasurer-gopal")], NOW + 60))
    rng = random.Random(9)
    day = [{"type": "refund", "amount": rng.choice([300, 450, 450, 600, 800, 800, 1200, 1500, 1500, 1800, 2500, 7000, 25000]),
            "new_customer": rng.random() < 0.05, "reason": "-", "evidence": "-"} for _ in range(200)]
    needs = sum(tier(a) != "auto" for a in day)
    print(f"a day of 200 actions: approve everything = 200 requests  tiered = {needs} requests")


main()
```

### 6.2 What You Will See

Save the file as risky_actions.py and run `python risky_actions.py`.

```text
approval card: refund 6800 for order BK-102  reason: not delivered  evidence: tracking shows delivered  tier: approve
small refund        runs on its own
medium no approval  waiting: needs 1 approver(s) and has 0
medium approved     runs with approval from ['manager-mitali']
amount edited after waiting: approval was for a different action
approval expired    waiting: approval expired
large one approver  waiting: needs 2 approver(s) and has 1
large two approvers runs with approval from ['manager-mitali', 'treasurer-gopal']
a day of 200 actions: approve everything = 200 requests  tiered = 53 requests
```

### 6.3 How the Code Works

1. **tier.** Picks auto or approve or two people from the amount and the action type.
2. **fingerprint.** Hashes the whole action so any change gives a new value.
3. **approve.** Records the hash and the approver and an end time.
4. **can_run.** Counts different approvers with a matching hash that has not expired.
5. **card.** Builds the request text with reason and evidence and tier.

Look at the card first. It showed that tracking said delivered which an approver should notice. The edited amount was refused because the approval was for a different action. An approval used after an hour had expired. The large refund needed a second different person. Tiering cut 200 daily requests to 53.

### 6.4 Try These Changes Yourself

1. Lower the auto limit to Rs 1,000 and count the requests again.
2. Add a notify tier for price changes under 20 percent.
3. Stop the person who planned the action from approving it.

---

## 7. Common Mistakes

These mistakes make approval either missing or meaningless.

### 7.1 Mistakes Teams Make

- No approval for money moving actions.
- Approval for every single action.
- Cards with no evidence or conflicting facts.
- Approvals that survive changes to the action.
- Approvals that never expire.
- One person approving the largest actions alone.

> **Golden Rule**
> 
> Tie each approval to a fingerprint of the exact action. If anything changes the approval must be asked for again.

---

## 8. Interview Questions

These questions check whether you can design approvals for risky actions.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a risk tier? | A level that decides how much approval an action needs. |
| What is approval fatigue? | Approving without reading because there are too many requests. |
| What should an approval card show? | The action and reason and evidence and conflicting facts. |
| Why bind approvals to the action? | So a changed action cannot use an old approval. |
| Why make approvals expire? | Old approvals may no longer match the situation. |
| When use two approvers? | For the largest or least reversible actions. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Sort actions into risk tiers.
- Ask a person only when mistakes are costly.
- Show evidence and conflicting facts.
- Tie approvals to exact actions and let them expire.
- Use two people for the largest actions.

### 9.2 What Comes Next

Approvals and actions must leave a trail. The next lesson **Audit Logging** covers recording what agents do so it can be checked later.

