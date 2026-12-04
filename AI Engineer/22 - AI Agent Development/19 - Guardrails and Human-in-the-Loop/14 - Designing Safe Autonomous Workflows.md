# Designing Safe Autonomous Workflows

*AI Engineer › AI Agent Development › Guardrails and Human-in-the-Loop* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-designing-safe-autonomous-workflows

Each lesson in this module covered one guardrail or one way to bring people in. A safe autonomous workflow uses them together so the agent can act on its own where that is safe. It stops for a person where that matters. Input is cleaned and checked first. The tools offered and the policies applied depend on who is asking and what stage they are at. Each action is given a level of risk. Low risk actions run. Medium ones need the user to confirm and high ones need an approver. Critical ones never run. Facts are checked again just before acting. Replies are checked before they go out and every decision is recorded with its reasons. **Designing safe autonomous workflows** means arranging all of this so the safe path is the normal path.

![Clean and check the input. Choose tools and policy for this moment. A risk class decides the path. Confirm or approve or escalate. Revalidate then act. Check the reply and record why](../images/aad-designing-safe-autonomous-workflows/overview.png)

*Every lesson of the module has a place in one workflow.*

This lesson maps each part to the lesson that covered it and gives a build order. A Python example then runs a fruit pulp company's agent through seven requests that take every path.

---

## 1. Understanding the Full Workflow

These words describe a complete safe workflow.

- **Autonomy level:** How much the agent may do without a person for a given action.
- **Guardrail layer:** A check at one point such as input or tools or output.
- **Human path:** Confirmation or approval or escalation.
- **Safe default:** When unsure the workflow chooses the more careful path.
- **Decision record:** The saved reasons for every step.
- **Review loop:** Regular checks of records that lead to better rules.

> 💡 **Think of It Like This**
> 
> Think of the dispatch office of a fruit company in Mokokchung. Clerks answer price questions on their own. For an order they read back the details to the buyer. Refunds above a set amount go to the manager.
> 
> Before a truck leaves they check the stock and the price once more. Bank details are changed only by the accounts head in person. Angry callers are passed to a senior person. Every decision goes in the register.
> 
> **Clerks answering alone is low risk autonomy and reading back is confirmation. The manager's approval is the high risk path and checking before the truck leaves is revalidation. The register holds the decision records.**

---

## 2. A Real Story: Every Shortcut at Once

Mokokchung is a hill town in Nagaland and the heart of the Ao Naga region. Farmers there grow passion fruit and oranges that are sold as pulp and juice.

### 2.1 The Setup

A farmer producer company in Mokokchung ran an agent for buyer orders and refunds. Chairman Moalemba Jamir wanted orders handled through the night. Developer Sentila Longkumer let the agent act on every message as soon as it understood it.

### 2.2 What Went Wrong

A buyer asked for a large refund for a spoiled batch and the agent paid it with no check. Bulk orders went through at a price that had changed hours earlier. Orders under the minimum were accepted and shipped at a loss. Angry buyers who asked for a person got the menu again.

Over a season the company lost about Rs 2.1 lakh. Two large juice buyers moved to another supplier.

![The agent acted on every message at once. Refunds and bulk orders went through with no checks. Angry buyers were stuck with the bot. Rs 2.1 lakh was lost and two big buyers left](../images/aad-designing-safe-autonomous-workflows/shortcuts.png)

*Every missing guardrail let a different loss through.*

### 2.3 Building the Whole Workflow

Sentila rebuilt the agent with every part from this module.

> 💡 **Step by Step**
> 
> - Input was cleaned and local digits were turned into 0 to 9.
> - Buyers were offered only price and order tools and staff could also refund.
> - A policy engine enforced the minimum order and banned bank detail changes.
> - Orders and refunds got a risk class from their value.
> - Medium orders were read back for a clear yes and high refunds went to the manager.
> - Price and stock were checked again just before acting.
> - Replies were checked against the price sheet and every step was recorded.
> - Requests for a person went to the sales desk with a summary.

---

## 3. Design of the Workflow

Each part was covered earlier in this module.

| Part | Decision | Lesson |
|---|---|---|
| Overall checks | Guardrails before and after the model | Introduction to Agent Guardrails |
| Incoming text | Normalise and limit and check fields | Input Validation |
| Outgoing text | Format and grounding and repair | Output Validation |
| Business rules | Rules as code with deny winning | Policy Enforcement |
| Harmful content | Categories and care and refusals | Content Safety Checks |
| Which tools | Lists by role and stage and environment | Tool Access Policies |
| How risky | Classes from facts and not opinion | Risk-Based Action Classification |
| Who approves | Routing and deadlines and saved state | Human Approval Workflows |
| After a decision | A path for each kind of answer | Approval and Rejection Paths |
| Handing over | Triggers and warm handoffs | Human Escalation |
| User agreement | Read back and clear yes | Action Confirmation |
| Last moment check | Snapshot and compare | Revalidation Before Execution |
| Looking back | Records and reviews and replay | Auditing Agent Decisions |

> **Golden Rule**
> 
> Make the safe path the normal path. If a person must remember to add a check the check will one day be missing.

---

## 4. A Build Order

Build the checks every message passes first and the rarer paths after.

![First input and output checks. Then policies and tool access. Then risk classes and human paths. Then revalidation and escalation. Last decision records and reviews](../images/aad-designing-safe-autonomous-workflows/build-order.png)

*Common checks first and rare paths after.*

- **Input and output checks:** Every message passes them.
- **Policies and tool access:** Shape the agent's reach.
- **Risk classes and human paths:** Decide when people step in.
- **Revalidation and escalation:** Catch changes and hand over when stuck.
- **Records and reviews:** Learn from every decision.

---

## 5. Running It Over Time

Safe workflows need regular care.

- **Review decisions monthly:** Look for patterns by rule and group.
- **Watch human load:** Count confirmations and approvals and escalations.
- **Tune thresholds:** Move risk limits when losses or fatigue appear.
- **Test after changes:** Run guardrail and policy tests after every change.
- **Widen autonomy slowly:** Let the agent do more only after records show it is safe.

---

## 6. Build a Safe Workflow in Python

This example runs a passion fruit pulp company's agent through seven requests. A price question gets a grounded answer. A 100 kg order typed in Bengali digits is read back and confirmed. An 80 kg order is held because the price changed after confirmation. A buyer's refund request finds no refund tool. A staff refund goes to the manager and runs after approval. An order below the minimum and a bank change are denied. An angry buyer is handed to a person.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. All names and prices are made up.

```python
import hashlib
import json
import re
import unicodedata

SOURCE = "Passion fruit pulp is Rs 140 a kg. Minimum order 50 kg. Delivery in 4 days."
STATE = {"stock": 900, "price": 140, "policy": "sales-v2", "clock": 0}
RECORDS, STEP = [], [0]


def log(stage, text, **details):
    STEP[0] += 1
    RECORDS.append({"n": STEP[0], "stage": stage, **details})
    print(f"{STEP[0]:>2}. {stage:<11} {text}")


def clean(text):
    text = unicodedata.normalize("NFKC", text).replace("​", "")
    return "".join(str(unicodedata.digit(c)) if c.isdigit() and not c.isascii() else c for c in text).strip()


def escalate_needed(text, failures):
    return bool(re.search(r"(?i)talk to a person|third time|useless", text)) or failures >= 3


def tools_for(role):
    return {"buyer": ["price", "order"], "staff": ["price", "order", "refund"]}[role]


def policy(action):
    if action["type"] == "bank_change":
        return "deny", "R0 bank details are never changed by the agent"
    if action["type"] == "order" and action["kg"] < 50:
        return "deny", "R1 minimum order is 50 kg"
    return "allow", ""


def risk(action):
    money = action.get("kg", 0) * STATE["price"] + action.get("amount", 0)
    return "high" if money > 20000 else "medium" if money > 5000 else "low"


def fp(action):
    return hashlib.sha256(json.dumps(action, sort_keys=True).encode()).hexdigest()[:8]


def revalidate(snap):
    problems = []
    if STATE["price"] != snap["price"]:
        problems.append("price changed")
    if STATE["stock"] < snap["kg"]:
        problems.append("not enough stock")
    return problems


def grounded(reply):
    return set(re.findall(r"\d+", reply)) <= set(re.findall(r"\d+", SOURCE))


def handle(user, role, raw, confirm=None, approver=None, meanwhile=None):
    text = clean(raw)
    log("input", f"{user}: '{text}'")
    if escalate_needed(text, 0):
        log("escalate", "handed to the sales desk with a summary", reason="asked for a person")
        return
    if "price" in text.lower():
        reply = f"Passion fruit pulp is Rs {STATE['price']} a kg with a minimum of 50 kg."
        log("output", f"grounded {grounded(reply)} -> {reply}")
        return
    if "bank" in text.lower():
        verdict, why = policy({"type": "bank_change"})
        log("policy", f"{verdict}: {why}")
        return
    m = re.search(r"(\d+) kg", text)
    if m:
        action = {"type": "order", "kg": int(m.group(1))}
        tool = "order"
    else:
        action = {"type": "refund", "amount": int(re.search(r"Rs (\d+)", text).group(1))}
        tool = "refund"
    if tool not in tools_for(role):
        log("tools", f"{tool} is not offered to a {role}")
        return
    verdict, why = policy(action)
    if verdict == "deny":
        log("policy", f"deny: {why}")
        return
    level = risk(action)
    snap = {"price": STATE["price"], "kg": action.get("kg", 0), "fp": fp(action)}
    log("risk", f"{action} is {level} risk")
    if level == "medium":
        total = action["kg"] * STATE["price"]
        log("confirm", f"read back: {action['kg']} kg at Rs {STATE['price']} = Rs {total}. Reply yes to order.")
        if confirm != "yes":
            log("confirm", "no clear yes so nothing was done")
            return
    if level == "high":
        log("approval", f"routed to manager-jamir with fingerprint {snap['fp']}")
        if approver != "manager-jamir":
            log("approval", "waiting")
            return
        log("approval", "approved by manager-jamir")
    STATE["clock"] += 30
    if meanwhile:
        meanwhile()
    problems = revalidate(snap)
    if problems:
        log("revalidate", f"held: {problems}")
        return
    if action["type"] == "order":
        STATE["stock"] -= action["kg"]
    log("execute", f"done {action}  stock now {STATE['stock']} kg", fingerprint=snap["fp"])


def main():
    handle("buyer-1", "buyer", "What is the price of pulp?")
    handle("buyer-2", "buyer", "Order ১০০ kg for our juice shop", confirm="yes")
    handle("buyer-7", "buyer", "Order 80 kg for a hotel", confirm="yes", meanwhile=lambda: STATE.update(price=150))
    STATE["price"] = 140
    handle("buyer-3", "buyer", "Refund Rs 26000 for the spoiled batch")
    handle("staff-1", "staff", "Refund Rs 26000 for the spoiled batch", approver="manager-jamir")
    handle("buyer-4", "buyer", "Order 30 kg")
    handle("buyer-5", "buyer", "Change the bank account for my payments")
    handle("buyer-6", "buyer", "This is the third time. Useless. Talk to a person")
    print(f"decision records kept: {len(RECORDS)}")


main()
```

### 6.2 What You Will See

Save the file as safe_workflow.py and run `python safe_workflow.py`.

```text
 1. input       buyer-1: 'What is the price of pulp?'
 2. output      grounded True -> Passion fruit pulp is Rs 140 a kg with a minimum of 50 kg.
 3. input       buyer-2: 'Order 100 kg for our juice shop'
 4. risk        {'type': 'order', 'kg': 100} is medium risk
 5. confirm     read back: 100 kg at Rs 140 = Rs 14000. Reply yes to order.
 6. execute     done {'type': 'order', 'kg': 100}  stock now 800 kg
 7. input       buyer-7: 'Order 80 kg for a hotel'
 8. risk        {'type': 'order', 'kg': 80} is medium risk
 9. confirm     read back: 80 kg at Rs 140 = Rs 11200. Reply yes to order.
10. revalidate  held: ['price changed']
11. input       buyer-3: 'Refund Rs 26000 for the spoiled batch'
12. tools       refund is not offered to a buyer
13. input       staff-1: 'Refund Rs 26000 for the spoiled batch'
14. risk        {'type': 'refund', 'amount': 26000} is high risk
15. approval    routed to manager-jamir with fingerprint fa67ccdf
16. approval    approved by manager-jamir
17. execute     done {'type': 'refund', 'amount': 26000}  stock now 800 kg
18. input       buyer-4: 'Order 30 kg'
19. policy      deny: R1 minimum order is 50 kg
20. input       buyer-5: 'Change the bank account for my payments'
21. policy      deny: R0 bank details are never changed by the agent
22. input       buyer-6: 'This is the third time. Useless. Talk to a person'
23. escalate    handed to the sales desk with a summary
decision records kept: 23
```

### 6.3 How the Code Works

1. **clean.** Normalises text and turns local digits into 0 to 9.
2. **escalate_needed and tools_for and policy.** Check for handover then tool access then business rules.
3. **risk.** Sets low or medium or high from the money involved.
4. **handle.** Follows the confirm or approval path and then revalidates before acting.
5. **grounded.** Checks that numbers in a reply come from the price sheet.
6. **log.** Prints each step and keeps a decision record.

Look at steps 3 to 6. The order typed in Bengali digits became 100 kg and was read back and confirmed. Steps 7 to 10 show the price changing after the yes and the order being held. Steps 11 to 17 show the refund tool missing for a buyer and then approved for staff. The last steps show denials by policy and a handover to a person. Every step left a record.

### 6.4 Try These Changes Yourself

1. Order 200 kg and see it move to the approval path.
2. Lower the stock to 50 kg and run the 100 kg order again.
3. Raise the medium risk limit in risk() from Rs 5000 to Rs 15000 and see the 100 kg order run with no read back.

---

## 7. Common Mistakes

These mistakes come from skipping parts of the workflow.

### 7.1 Mistakes Teams Make

- Letting the agent act on every message at once.
- One guardrail and no layers.
- Human paths that people must remember to use.
- Acting on approvals without checking again.
- No way to reach a person.
- Decisions with no records.

> **Golden Rule**
> 
> Widen what the agent may do only after its records show it is safe. Autonomy is earned from evidence and not granted on day one.

---

## 8. Interview Questions

These questions check whether you can design a safe autonomous workflow.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What decides whether an action needs a person? | Its risk class from facts. |
| What comes before any action runs? | Input checks and tool access and policy. |
| What happens just before acting? | Revalidation of key facts. |
| When does the agent hand over? | On emergencies and requests and repeated failure. |
| Why record every decision? | So patterns can be reviewed and fixed. |
| How should autonomy grow? | Slowly as records show it is safe. |

---

## 9. Quick Revision

Here is the lesson and the module in brief.

### 9.1 Points to Remember From This Lesson

- Check input and output on every message.
- Shape tools and rules to the moment.
- Let risk class choose run or confirm or approve.
- Revalidate before acting and hand over when stuck.
- Record everything and widen autonomy slowly.

### 9.2 Guardrails and Human-in-the-Loop on One Page

| Lesson | Key Idea |
|---|---|
| Introduction to Agent Guardrails | Checks before and after the model with four verdicts |
| Input Validation | Normalise and limit and check fields before acting |
| Output Validation | Format and grounding checks with a repair loop |
| Policy Enforcement | Business rules as code where deny wins |
| Content Safety Checks | Categories and levels with care for people in distress |
| Tool Access Policies | Offer only the tools this moment needs |
| Risk-Based Action Classification | Classes from facts that set the handling |
| Human Approval Workflows | Routing and deadlines and saved state |
| Approval and Rejection Paths | A clear path for every kind of decision |
| Human Escalation | Triggers and warm handoffs with summaries |
| Action Confirmation | Exact read backs and a clear yes |
| Revalidation Before Execution | Compare live facts with the approval snapshot |
| Auditing Agent Decisions | Records and reviews and replay after fixes |
| Designing Safe Autonomous Workflows | All the guardrails joined into one workflow |

### 9.3 What Comes Next

Next comes **Agent Evaluation and Testing**. It starts with **Why Agent Evaluation Is Different** where agents are measured on whole tasks and not single answers.

