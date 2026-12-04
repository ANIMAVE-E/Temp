# Evaluating Planned Actions

*AI Engineer › AI Agent Development › Agent Planning and Task Decomposition* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-evaluating-planned-actions

A plan is a list of things the agent intends to carry out. Some of those things cannot be undone. Think of money sent to the wrong account or an email sent to every customer or a record deleted from a database. Checking a plan only after it runs is too late for actions like these. Agents that touch real systems need a step between planning and doing where every action is judged on its own merits.

![Each planned action goes to an evaluator. If all checks pass it runs automatically. If it is risky but valid it waits for a person. If it breaks a rule it is blocked and reported](../images/aad-evaluating-planned-actions/overview.png)

*Every action gets one of three verdicts before it runs.*

In this lesson you will build an evaluator that sits between the planner and the executor. It checks each planned payment against records and rules and gives one of three verdicts. Run now or wait for a person or block.

---

## 1. Understanding Action Evaluation

An evaluator asks several kinds of questions about every action. Each kind catches a different problem. In an LLM agent the evaluator is a function that runs on every tool call the model proposes. It runs after the model has chosen the tool and arguments and before the tool function is actually called.

- **Precondition check:** Is everything the action needs actually in place? Such as a weighbridge slip that covers the cane in this payment.
- **Sanity check:** Does the action make sense on its face? Such as the amount matching tonnes multiplied by the rate.
- **Duplicate check:** Has the same thing been done already in this plan or an earlier one?
- **Policy check:** Do the organisation's rules allow it? Such as payments above five lakh needing approval.
- **Risk level:** How bad would a mistake be and how easily could it be undone?
- **Verdict:** The result of all checks. Run automatically or wait for a person or block.

> 💡 **Think of It Like This**
> 
> Think of a cashier at a cooperative bank branch in Kolhapur handed a cheque. Before paying out the cashier checks that the signature matches and the date is not in the future. The cashier also checks that the amount in words matches the amount in figures and that the account has enough money.
> 
> A cheque for a very large sum goes to the branch manager. A cheque with a mismatched amount is returned at once.
> 
> **The cashier's checks are the evaluator. Paying out is the automatic verdict. Sending the large cheque to the manager is the approval verdict. Returning the mismatched cheque is the block.**

---

## 2. A Real Story: The Fortnight Payment Run

Cooperative sugar factories in Maharashtra pay their member farmers for cane every fortnight during the crushing season.

### 2.1 The Setup

Sangeeta is the accounts head at a cooperative sugar factory near Kolhapur. About 1800 farmers deliver cane each season. Every fortnight the agent reads the weighbridge slips and plans a payment for each farmer at the agreed rate per tonne.

### 2.2 What Went Wrong

The first agent sent payments as soon as the model drafted them. In one fortnight a farmer was paid twice because his slip appeared twice in the data. Another farmer received ten times his amount because of a decimal slip. A third payment went to a bank account that a fraudster had changed two days earlier with a fake phone call. Getting the money back took weeks.

### 2.3 Check Before Paying

Sangeeta's team added an evaluator between the plan and the bank. It matches every payment to a slip and recomputes the amount. Repeated slips are blocked. Large payments and recently changed accounts wait for her approval.

![Comparison of payments sent straight from the plan which paid one farmer twice and paid ten times the right amount and sent money to a fraudulently changed account against payments checked first which blocked repeated slips and matched amounts and sent risky payments for approval](../images/aad-evaluating-planned-actions/payment-compare.png)

*The planner did not change. The checker in front of the bank did.*

> 💡 **Step by Step**
> 
> - The planner drafts seven payments for the fortnight.
> - Shivaji Patil's payment matches his slip and the rate so it runs automatically.
> - Anil Jadhav's amount is ten times what 18 tonnes should earn so the evaluator blocks it.
> - Sunita Mane's payment is correct but above five lakh so it waits for Sangeeta.
> - Rahul Pawar's bank account changed two days ago so his payment also waits.
> - A second payment for slip S-881 and a payment to a farmer who is not a member are both blocked.

---

## 3. What to Check Before an Action Runs

The right checks depend on the action. Payments are a good example because almost every kind of check applies.

| Check | Question | Payment Example |
|---|---|---|
| Precondition | Does the input exist? | A weighbridge slip for this farmer |
| Sanity | Do the numbers add up? | Amount equals tonnes times the rate |
| Duplicate | Was this already done? | Slip not paid earlier in this or any run |
| Identity | Is the target real and trusted? | Farmer is a registered member |
| Policy | Do the rules allow it? | Above five lakh needs the accounts head |
| Fraud signals | Has something risky changed recently? | Bank account changed in the last 7 days |
| Plan total | Does the whole plan make sense? | Total matches the weighbridge total |

Most of these checks are plain code. They are fast and exact and cannot be talked out of a rule. The plan total check is especially useful. In the code below the plan adds up to almost double the weighbridge total which shows something is wrong even before looking at each line.

> **Golden Rule**
> 
> Put plain code checks in front of every action that moves money or deletes data. A rule in code cannot be persuaded to make an exception.

---

## 4. Matching Checks to Risk

Not every action needs the same care. Checking every read as strictly as a payment slows the agent for no reason.

![Risk ladder. Read only actions such as checking a balance and small actions that are easy to undo such as a draft message run automatically. Large or hard to undo actions such as a big payment ask a person first. Actions that break a hard rule such as a repeated slip are blocked](../images/aad-evaluating-planned-actions/risk-ladder.png)

*The harder an action is to undo the more checking it needs.*

Some teams also ask a second model to review the plan before it runs. This critic can spot things rules cannot express such as a payment that looks unusual compared with last season. The critic is useful as an extra opinion. It should never replace the code checks because a model can be wrong or be misled by text in the data.

---

## 5. Build an Action Evaluator in Python

Here is Sangeeta's evaluator. The rate of 3550 rupees per tonne is an example. The plan contains seven payments with five different problems mixed in.

### 5.1 The Full Code

```python
from datetime import date

RATE_PER_TONNE = 3550
APPROVAL_ABOVE = 500000
TODAY = date(2026, 1, 16)

FARMERS = {
    "F-101": {"name": "Shivaji Patil", "account_changed": date(2024, 6, 1)},
    "F-102": {"name": "Anil Jadhav", "account_changed": date(2023, 11, 9)},
    "F-103": {"name": "Sunita Mane", "account_changed": date(2025, 2, 20)},
    "F-104": {"name": "Rahul Pawar", "account_changed": date(2026, 1, 14)},
    "F-105": {"name": "Vijay Shinde", "account_changed": date(2022, 8, 3)},
}

WEIGHBRIDGE = {"S-881": ("F-101", 42.5), "S-882": ("F-102", 18.0), "S-883": ("F-103", 160.0),
               "S-884": ("F-104", 25.0), "S-885": ("F-105", 30.0)}

plan = [
    {"id": "P1", "farmer": "F-101", "slip": "S-881", "tonnes": 42.5, "amount": 150875},
    {"id": "P2", "farmer": "F-102", "slip": "S-882", "tonnes": 18.0, "amount": 639000},
    {"id": "P3", "farmer": "F-103", "slip": "S-883", "tonnes": 160.0, "amount": 568000},
    {"id": "P4", "farmer": "F-104", "slip": "S-884", "tonnes": 25.0, "amount": 88750},
    {"id": "P5", "farmer": "F-105", "slip": "S-885", "tonnes": 30.0, "amount": 106500},
    {"id": "P6", "farmer": "F-101", "slip": "S-881", "tonnes": 42.5, "amount": 150875},
    {"id": "P7", "farmer": "F-109", "slip": "S-889", "tonnes": 12.0, "amount": 42600},
]


def evaluate(action, seen_slips):
    block, approve = [], []
    farmer = FARMERS.get(action["farmer"])
    if farmer is None:
        block.append("farmer is not a registered member")
    slip = WEIGHBRIDGE.get(action["slip"])
    if slip is None:
        block.append("no weighbridge slip found")
    elif slip != (action["farmer"], action["tonnes"]):
        block.append("slip does not match farmer and tonnes")
    if action["slip"] in seen_slips:
        block.append(f"slip {action['slip']} already paid in {seen_slips[action['slip']]}")
    expected = round(action["tonnes"] * RATE_PER_TONNE)
    if action["amount"] != expected:
        block.append(f"amount should be Rs {expected} for {action['tonnes']} tonnes")
    if not block:
        if action["amount"] > APPROVAL_ABOVE:
            approve.append(f"above Rs {APPROVAL_ABOVE}")
        if farmer and (TODAY - farmer["account_changed"]).days < 7:
            approve.append(f"bank account changed {(TODAY - farmer['account_changed']).days} days ago")
    seen_slips.setdefault(action["slip"], action["id"])
    if block:
        return "BLOCK", block
    if approve:
        return "APPROVE", approve
    return "AUTO", []


seen, totals = {}, {"AUTO": 0, "APPROVE": 0, "BLOCK": 0}
print("Payment plan for the 1 to 15 January fortnight\n")
for action in plan:
    verdict, reasons = evaluate(action, seen)
    totals[verdict] += action["amount"]
    name = FARMERS.get(action["farmer"], {}).get("name", "unknown")
    print(f"{action['id']}  {name:<14} Rs {action['amount']:>7}  {verdict:<8} {'; '.join(reasons)}".rstrip())

expected_total = round(sum(t for _, t in WEIGHBRIDGE.values()) * RATE_PER_TONNE)
planned_total = sum(a["amount"] for a in plan)
print()
for label, key in [("Run now", "AUTO"), ("Wait for a person", "APPROVE"), ("Blocked", "BLOCK")]:
    print(f"{label:<18} Rs {totals[key]:>7}")
print(f"\nWeighbridge total Rs {expected_total} but the plan adds up to Rs {planned_total}")
```

### 5.2 What You Will See

Save the file as `cane_payments.py` and run `python cane_payments.py`.

```text
Payment plan for the 1 to 15 January fortnight

P1  Shivaji Patil  Rs  150875  AUTO
P2  Anil Jadhav    Rs  639000  BLOCK    amount should be Rs 63900 for 18.0 tonnes
P3  Sunita Mane    Rs  568000  APPROVE  above Rs 500000
P4  Rahul Pawar    Rs   88750  APPROVE  bank account changed 2 days ago
P5  Vijay Shinde   Rs  106500  AUTO
P6  Shivaji Patil  Rs  150875  BLOCK    slip S-881 already paid in P1
P7  unknown        Rs   42600  BLOCK    farmer is not a registered member; no weighbridge slip found

Run now            Rs  257375
Wait for a person  Rs  656750
Blocked            Rs  832475

Weighbridge total Rs 978025 but the plan adds up to Rs 1746600
```

### 5.3 How the Code Works

1. **WEIGHBRIDGE.** The trusted record of which farmer delivered how many tonnes on each slip.
2. **evaluate.** Runs the block checks first. Unknown farmer and missing or mismatched slip and repeated slip and wrong amount.
3. **seen_slips.** Remembers which payment first used each slip so a repeat can be blocked.
4. **Approval checks.** Only run when nothing blocks the payment. Large amounts and recent account changes wait for a person.
5. **Plan total.** Compares the whole plan with the weighbridge total as a final sanity check.

### 5.4 Try These Changes Yourself

1. Fix P2 so the amount is correct and see its new verdict.
2. Lower `APPROVAL_ABOVE` to 100000 and count the payments that now wait.
3. Block the whole run when the plan total is more than 5 percent above the weighbridge total.

---

## 6. Common Mistakes

Evaluation fails when it is missing or when it trusts the wrong source. Sangeeta's first agent made the first mistake and many teams make the second.

### 6.1 Mistakes Teams Make

- Running planned actions straight away with no check in between.
- Checking amounts against the plan itself instead of a trusted record.
- Relying only on a second model to review risky actions.
- Applying heavy checks to harmless reads and slowing everything down.
- Checking each action alone and never looking at the plan total.

> **Golden Rule**
> 
> Always check an action against a trusted record such as the weighbridge slip. Checking a plan against itself catches nothing.

---

## 7. Interview Questions

Questions on action evaluation test whether you can make an agent safe to connect to real systems.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why evaluate actions before running them? | Some actions cannot be undone so mistakes must be caught first. |
| What three verdicts can an evaluator give? | Run automatically or wait for a person or block. |
| Why use code checks instead of only a model critic? | Code rules are exact and cannot be talked out of a rule. |
| What is a plan level check? | A check on the whole plan such as its total against a trusted record. |
| How should checks change with risk? | Harder to undo actions get stricter checks and approval. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- Put an evaluator between the planner and the executor.
- Check preconditions and numbers and duplicates and policy.
- Compare against trusted records and not the plan itself.
- Give every action one verdict. Run or wait or block.
- Match the strictness of checks to how hard the action is to undo.
- Also check the plan as a whole.

### 8.2 What Comes Next

Some actions are risky because nobody knows how they will turn out. In the next lesson **Handling Uncertain Outcomes** you will plan for results that may go more than one way.

