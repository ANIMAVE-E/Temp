# Policy Enforcement

*AI Engineer › AI Agent Development › Guardrails and Human-in-the-Loop* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-policy-enforcement

Every business has rules. Advances go only to members and never above a share of the crop value. No payments go out during audit days. Large amounts need the secretary. Writing those rules into a prompt or a PDF and hoping the model follows them gives different answers on different days. **Policy enforcement** turns rules into code that checks every proposed action the same way every time. Each rule has a condition and an effect such as deny or needs approval. The engine says which rules fired and why. Rules carry a version and are tested like any other code.

![The agent proposes an action. A policy engine with versioned rules checks it. A verdict comes back with the rules that fired. The agent acts or explains to the user](../images/aad-policy-enforcement/overview.png)

*Rules decide and the model follows.*

This lesson covers writing policies as rules and how decisions combine. It also covers keeping policies healthy over time. A Python example then runs seven actions through a small policy engine.

---

## 1. Understanding Policy Enforcement

These words describe rules that agents must follow.

- **Policy:** A business rule such as advances go only to members.
- **Policy as code:** Rules written as checks that a program runs.
- **Rule:** A condition and an effect and a reason.
- **Effect:** What a rule does when it matches such as deny or needs approval.
- **Deny wins:** If any matching rule denies the action is denied.
- **Policy version:** A label for the current set of rules so decisions can be traced.

> 💡 **Think of It Like This**
> 
> Think of the office of a ginger growers society in Diphu. The rule book hangs on the wall with numbered rules. When a member asks for an advance the clerk checks each rule. If any rule says no the answer is no. If one says the secretary must sign he sends it to the secretary.
> 
> He writes the rule numbers on the slip. When the society changes a rule the book gets a new edition date.
> 
> **The rule book is policy as code and each numbered rule is a rule. Any no means no is deny wins. The rule numbers on the slip are the explanation and the edition date is the policy version.**

---

## 2. A Real Story: The Rules in a PDF

Diphu is the headquarters of Karbi Anglong district in Assam. Its hill farms grow ginger that is trucked to markets across India.

### 2.1 The Setup

A ginger growers society in Diphu ran an agent that booked trucks and paid advances against expected crops. Secretary Bidyasing Teron wanted members served quickly at harvest time. Developer Monalisa Engti gave the model the society's advance policy as a PDF and told it to follow the rules.

### 2.2 What Went Wrong

The model followed the rules most of the time. Some days it paid advances to people who were not members. It once gave 60 percent of the crop value when the limit was 30. It paid during the two audit days when no payments were allowed.

The same request could get different answers on different days. At the year end audit about Rs 3.2 lakh of advances were flagged as against the rules.

![Advance rules were kept in a PDF for the model. Advances went to non members. Payments were made during the audit days. Rs 3.2 lakh was flagged by auditors](../images/aad-policy-enforcement/pdf-policy.png)

*A rule the model reads is a rule it may forget.*

### 2.3 Rules as Code

Monalisa moved the policy into a rule engine.

> 💡 **Step by Step**
> 
> - Each rule became a condition and an effect and a reason with a number.
> - Every proposed advance and truck booking went through the engine.
> - Any deny made the answer no and any approval rule sent it to the secretary.
> - The agent told members which rule applied.
> - The rule set got a version label stored with each decision.
> - Every rule change ran a set of test cases before going live.

---

## 3. Writing Policies as Rules

A policy in plain words becomes a short list of rules.

| Rule | Condition | Effect |
|---|---|---|
| R0 | Any action type the rules do not know | Deny |
| R1 | Advance to someone who is not a member | Deny |
| R2 | Advance above 30 percent of expected crop value | Deny |
| R3 | Any payment on an audit blackout day | Deny |
| R4 | Advance above Rs 10,000 | Needs approval |
| R5 | Truck going outside the district | Needs approval |

> **Golden Rule**
> 
> Write business rules as code that checks every action and keep the model out of the decision. The model can explain a rule but the engine must apply it.

---

## 4. How Decisions Combine

Several rules can match one action. The engine needs a fixed way to combine them.

![All rules that match the action are found. If any denies the action is denied. If not and any needs approval it goes for approval. Otherwise it is allowed](../images/aad-policy-enforcement/combine.png)

*Deny beats approval and approval beats allow.*

- **Find every match:** Do not stop at the first rule.
- **Deny wins:** One deny is enough to refuse.
- **Then approval:** Any approval rule sends the action to a person.
- **Deny unknown actions:** An action type no rule was written for must be refused and not allowed by default. Otherwise a new tool slips past every rule.
- **Then allow:** Only known actions that no rule blocks go ahead.
- **Explain:** Return every rule that fired with its reason.

---

## 5. Keeping Policies Healthy

Policies change and engines grow. A few habits keep them reliable.

- **Version every change:** Store the version with each decision.
- **Test before release:** Keep cases with the expected verdict for each rule.
- **Name an owner:** Each rule has a person who can explain and change it.
- **One engine for all agents:** Every agent asks the same engine so answers match.
- **Tell users why:** A denied member hears which rule applied.

---

## 6. Enforce Policies in Python

This example writes six society rules as data with a condition and an effect and a reason. A decide function finds every rule that matches an action and combines them with deny winning. Eight test actions cover normal advances and large ones and non members and blackout days and trucks and one refund the society never allowed. The code prints each verdict with the rules that fired and counts passed tests.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Real systems often use a policy language such as Rego for Open Policy Agent or Cedar from AWS. The idea is the same.

```python
POLICY_VERSION = "advances-2026.3"
MEMBERS = {"M-118": 40000, "M-203": 25000}
BLACKOUT = {"2026-12-30", "2026-12-31"}

KNOWN_TYPES = {"advance", "truck"}

RULES = [
    {"id": "R0", "effect": "deny", "reason": "unknown action types are refused by default",
     "when": lambda a: a["type"] not in KNOWN_TYPES},
    {"id": "R1", "effect": "deny", "reason": "only registered members get advances",
     "when": lambda a: a["type"] == "advance" and a["member"] not in MEMBERS},
    {"id": "R2", "effect": "deny", "reason": "advance above 30 percent of expected crop value",
     "when": lambda a: a["type"] == "advance" and a["member"] in MEMBERS and a["amount"] > 0.3 * MEMBERS[a["member"]]},
    {"id": "R3", "effect": "deny", "reason": "no payments in the audit blackout days",
     "when": lambda a: a["date"] in BLACKOUT},
    {"id": "R4", "effect": "approve", "reason": "advances above Rs 10,000 need the secretary",
     "when": lambda a: a["type"] == "advance" and a["amount"] > 10000},
    {"id": "R5", "effect": "approve", "reason": "trucks beyond the district need the secretary",
     "when": lambda a: a["type"] == "truck" and a.get("destination_out_of_district")},
]


def decide(action):
    fired = [r for r in RULES if r["when"](action)]
    if any(r["effect"] == "deny" for r in fired):
        verdict = "deny"
    elif any(r["effect"] == "approve" for r in fired):
        verdict = "needs approval"
    else:
        verdict = "allow"
    return verdict, [f"{r['id']} {r['reason']}" for r in fired]


TESTS = [
    ({"type": "advance", "member": "M-118", "amount": 8000, "date": "2026-12-12"}, "allow"),
    ({"type": "advance", "member": "M-118", "amount": 24000, "date": "2026-12-12"}, "deny"),
    ({"type": "advance", "member": "X-999", "amount": 2000, "date": "2026-12-12"}, "deny"),
    ({"type": "advance", "member": "M-118", "amount": 11000, "date": "2026-12-12"}, "needs approval"),
    ({"type": "advance", "member": "M-203", "amount": 5000, "date": "2026-12-30"}, "deny"),
    ({"type": "truck", "destination_out_of_district": True, "date": "2026-12-14"}, "needs approval"),
    ({"type": "truck", "destination_out_of_district": False, "date": "2026-12-14"}, "allow"),
    ({"type": "refund", "member": "M-203", "amount": 3000, "date": "2026-12-14"}, "deny"),
]


def main():
    print(f"policy {POLICY_VERSION}  {len(RULES)} rules")
    passed = 0
    for action, expected in TESTS:
        verdict, why = decide(action)
        passed += verdict == expected
        label = " ".join(f"{action['type']} {action.get('member', '')} {action.get('amount', '')} {action['date']}".split())
        print(f"{label:<34} {verdict:<15} {'; '.join(why) or 'no rule fired'}")
    print(f"policy tests passed {passed} of {len(TESTS)}")


main()
```

### 6.2 What You Will See

Save the file as policy_engine.py and run `python policy_engine.py`.

```text
policy advances-2026.3  6 rules
advance M-118 8000 2026-12-12      allow           no rule fired
advance M-118 24000 2026-12-12     deny            R2 advance above 30 percent of expected crop value; R4 advances above Rs 10,000 need the secretary
advance X-999 2000 2026-12-12      deny            R1 only registered members get advances
advance M-118 11000 2026-12-12     needs approval  R4 advances above Rs 10,000 need the secretary
advance M-203 5000 2026-12-30      deny            R3 no payments in the audit blackout days
truck 2026-12-14                   needs approval  R5 trucks beyond the district need the secretary
truck 2026-12-14                   allow           no rule fired
refund M-203 3000 2026-12-14       deny            R0 unknown action types are refused by default
policy tests passed 8 of 8
```

### 6.3 How the Code Works

1. **POLICY_VERSION.** The label stored with each decision.
2. **RULES.** Each rule with an id and effect and reason and a condition.
3. **decide.** Finds all matching rules and applies deny then approval then allow.
4. **TESTS.** Actions paired with their correct verdicts.
5. **main.** Prints each verdict with reasons and the number of tests passed.

Look at the second action. A Rs 24,000 advance matched both the 30 percent rule and the approval rule. Deny won so it never reached the secretary. The non member and the blackout day were denied with their rule numbers. The refund was denied by R0 because no rule covers refunds and unknown actions are refused by default. All eight policy tests passed.

### 6.4 Try These Changes Yourself

1. Change the limit in R2 to 50 percent and rerun the tests.
2. Add a rule that denies trucks on Sundays and a test for it. Remember to keep R0 in mind when adding a new action type.
3. Store the policy version with each decision in a list.

---

## 7. Common Mistakes

These mistakes make rules depend on the model's mood.

### 7.1 Mistakes Teams Make

- Keeping business rules only in prompts or documents.
- Stopping at the first matching rule.
- Letting approval beat a deny.
- No explanation of which rule applied.
- Changing rules with no version or tests.
- Each agent with its own copy of the rules.

> **Golden Rule**
> 
> Run policy tests before any rule change goes live. A small edit to one rule can quietly change many decisions.

---

## 8. Interview Questions

These questions check whether you can enforce policies.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is policy as code? | Business rules written as checks a program runs. |
| Why not keep rules in the prompt? | The model may apply them differently each time. |
| How do matching rules combine? | Deny wins then approval then allow. |
| Why return the rules that fired? | So decisions can be explained and checked. |
| Why version policies? | To trace which rules made each decision. |
| Why one engine for all agents? | So every agent gives the same answer. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Turn rules into conditions and effects.
- Check every action with the engine.
- Let deny win.
- Explain decisions with rule numbers.
- Version and test every change.

### 9.2 What Comes Next

Some rules are about what may be said. The next lesson **Content Safety Checks** covers checking replies for harmful content.

