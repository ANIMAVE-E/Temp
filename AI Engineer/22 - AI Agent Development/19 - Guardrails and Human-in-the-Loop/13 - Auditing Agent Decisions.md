# Auditing Agent Decisions

*AI Engineer › AI Agent Development › Guardrails and Human-in-the-Loop* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-auditing-agent-decisions

Agents make many small decisions such as approving a loan or refusing a refund. Each one can look reasonable alone. Patterns only show up when decisions are looked at together. Every application from two villages may be refused or one rule may fire far more than expected. **Auditing agent decisions** means recording why each decision was made and reviewing those records on a schedule. Each record holds the inputs and the rules that fired and the agent version. Reviews group decisions to find odd patterns. When a cause is found past decisions are replayed with the fix to see who was treated wrongly. Those people are then contacted.

![Each decision is recorded with its inputs and rules and version. Regular reviews look at the records. Decisions are replayed with the fix. Results are corrected and the people affected are told](../images/aad-auditing-agent-decisions/overview.png)

*Record why and look for patterns.*

This lesson covers what a decision record should hold and how to review decisions. It also covers replaying decisions after a fix. A Python example then audits twelve loan decisions and finds a stale rule.

---

## 1. Understanding Decision Audits

These words describe reviewing why agents decided what they did.

- **Decision record:** A saved account of one decision with its inputs and reasons.
- **Explanation:** The rules or facts that led to the decision.
- **Decision review:** A regular look at many decisions together.
- **Pattern:** A result that repeats for a group such as one village.
- **Replay:** Running past inputs through a fixed version to compare results.
- **Drift:** Decisions slowly changing because data or rules went stale.

> 💡 **Think of It Like This**
> 
> Think of a grape growers society in Champhai that keeps a register of every loan application. Each entry notes the grower and the village and the reason for yes or no. Once a month the committee reads the register.
> 
> If one village is always refused they look at why. If an old rule caused it they fix the rule and look again at every application it touched.
> 
> **The register entry is the decision record. The monthly reading is the decision review. Looking again at old applications with the fixed rule is replay.**

---

## 2. A Real Story: Two Villages Always Refused

Champhai is a district on Mizoram's border with Myanmar. Its valleys are known for vineyards and the grapes grown there.

### 2.1 The Setup

A grape growers society in Champhai used an agent to decide small input loans for vineyards. Secretary Vanlalruata wanted decisions within a day. Developer Lalnunpuii stored only yes or no for each application.

### 2.2 What Went Wrong

Growers from two villages complained that they were always refused. Nobody could say why because no reasons had been stored. The agent's logic used a flood risk list. That list was from 2019 and had never been updated after the river was embanked.

About sixty growers were refused that season for no good reason. Many borrowed from moneylenders at high interest.

![Loan decisions had no reasons stored. Two villages were refused almost every time. Nobody could say why. Growers borrowed from moneylenders](../images/aad-auditing-agent-decisions/no-reason.png)

*Without records the pattern stayed hidden.*

### 2.3 Auditing Decisions

Lalnunpuii added decision records and a monthly review.

> 💡 **Step by Step**
> 
> - Each decision saved the inputs and every rule that fired and the agent version.
> - Rules that used outside lists named the list version.
> - Each month the society grouped decisions by village and by rule.
> - Odd patterns were traced to their cause.
> - After a fix past applications were replayed to find wrong refusals.
> - Growers who were wrongly refused were contacted and offered loans.

---

## 3. What a Decision Record Holds

A record should let anyone rebuild the decision.

| Field | Example |
|---|---|
| Case id | A01 |
| Inputs | Score 42 and no missed repayments |
| Decision | Refuse |
| Rules fired | R-FLOOD using the 2019 list |
| Agent version | loan-agent-v7 |
| Model and prompt | The model id and prompt version when an LLM took part |
| Data versions | Flood list 2019 |
| Approver | A person if one was involved |

> **Golden Rule**
> 
> Store the reasons with every decision and not only the outcome. A pattern of refusals cannot be explained or fixed without them.

When a language model makes or shapes the decision the record needs more. Save the exact model id and the prompt version and the tool calls with their results and the documents that were retrieved. Do not treat the model's written explanation as the true cause because it can sound sensible and still differ from what drove the answer. Keep the facts it saw so a reviewer can judge for themselves. Replay is also harder because a model may answer differently on each run. Replay each case a few times or move the deciding rule into code as this example does.

---

## 4. Reviewing Decisions

Reviews turn many records into a few findings.

![Group records by village and rule. Spot an odd pattern. Trace the cause. Fix the rule or data](../images/aad-auditing-agent-decisions/review.png)

*Groups reveal what single cases hide.*

- **Group by people:** Village and age and gender where fairness matters.
- **Group by rule:** A rule firing far more than expected is a warning.
- **Compare with people:** Sample decisions and have staff judge them too.
- **Watch over time:** Sudden shifts point to changed data or versions.
- **Check data age:** Lists and tables used by rules go stale.

---

## 5. Replay and Put Things Right

Finding the cause is not the end. People already affected need help.

- **Replay past inputs:** Run them through the fixed version.
- **List the changes:** Every decision that would now be different.
- **Contact people:** Offer the corrected outcome where possible.
- **Explain:** Tell people the reason in plain words.
- **Keep both versions:** Records show what changed and when.

---

## 6. Audit Decisions in Python

This example decides twelve loan applications with three rules. One rule uses a flood risk list from 2019. Each decision is saved with its inputs and rules and version. A review counts refusals by village and by rule. Then the decisions are replayed with the 2026 list and the changed ones are listed.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. All applicants are made up.

```python
from collections import Counter, defaultdict

FLOOD_LIST_OLD = {"version": "2019", "villages": {"Zotlang", "Ruantlang", "Vapar"}}
FLOOD_LIST_NEW = {"version": "2026", "villages": {"Vapar"}}

APPLICANTS = [
    ("A01", "Zotlang", 42, 0), ("A02", "Zotlang", 38, 0), ("A03", "Ruantlang", 51, 0), ("A04", "Ruantlang", 29, 1),
    ("A05", "Vapar", 44, 0), ("A06", "Kawlbem", 47, 0), ("A07", "Kawlbem", 33, 2), ("A08", "Khuangthing", 55, 0),
    ("A09", "Khuangthing", 40, 0), ("A10", "Zotlang", 61, 0), ("A11", "Kawlbem", 52, 0), ("A12", "Ruantlang", 46, 0),
]


def decide(app, flood_list, version):
    aid, village, score, missed = app
    fired = []
    if village in flood_list["villages"]:
        fired.append(f"R-FLOOD list {flood_list['version']}")
    if missed >= 2:
        fired.append("R-MISSED two missed repayments")
    if score < 35:
        fired.append("R-SCORE score below 35")
    return {"id": aid, "village": village, "inputs": {"score": score, "missed": missed},
            "decision": "refuse" if fired else "approve", "rules": fired, "agent_version": version}


def review(records):
    by_village = defaultdict(Counter)
    for r in records:
        by_village[r["village"]][r["decision"]] += 1
    print("refusals by village")
    for village, c in sorted(by_village.items()):
        print(f"  {village:<12} refused {c['refuse']} of {sum(c.values())}")
    rules = Counter(rule.split()[0] for r in records for rule in r["rules"])
    print(f"rules that caused refusals: {dict(rules)}")


def main():
    records = [decide(a, FLOOD_LIST_OLD, "loan-agent-v7") for a in APPLICANTS]
    print(f"example record: {records[0]}")
    review(records)
    print(f"flood list in use is from {FLOOD_LIST_OLD['version']} while the district updated it in {FLOOD_LIST_NEW['version']}")
    changed = []
    for app, old in zip(APPLICANTS, records):
        new = decide(app, FLOOD_LIST_NEW, "loan-agent-v8")
        if new["decision"] != old["decision"]:
            changed.append(f"{old['id']} {old['village']} {old['decision']} -> {new['decision']}")
    print(f"replay with the 2026 list changes {len(changed)} decisions:")
    for line in changed:
        print(f"  {line}")


main()
```

### 6.2 What You Will See

Save the file as decision_audit.py and run `python decision_audit.py`.

```text
example record: {'id': 'A01', 'village': 'Zotlang', 'inputs': {'score': 42, 'missed': 0}, 'decision': 'refuse', 'rules': ['R-FLOOD list 2019'], 'agent_version': 'loan-agent-v7'}
refusals by village
  Kawlbem      refused 1 of 3
  Khuangthing  refused 0 of 2
  Ruantlang    refused 3 of 3
  Vapar        refused 1 of 1
  Zotlang      refused 3 of 3
rules that caused refusals: {'R-FLOOD': 7, 'R-SCORE': 2, 'R-MISSED': 1}
flood list in use is from 2019 while the district updated it in 2026
replay with the 2026 list changes 5 decisions:
  A01 Zotlang refuse -> approve
  A02 Zotlang refuse -> approve
  A03 Ruantlang refuse -> approve
  A10 Zotlang refuse -> approve
  A12 Ruantlang refuse -> approve
```

### 6.3 How the Code Works

1. **FLOOD_LIST_OLD and FLOOD_LIST_NEW.** The stale list and the updated one.
2. **decide.** Applies the flood and missed repayment and score rules and returns a full record.
3. **review.** Counts refusals by village and how often each rule fired.
4. **main.** Prints one record and the review and replays with the new list.

Look at the review. Every application from Zotlang and Ruantlang was refused and the flood rule fired seven times. The list in use was from 2019. Replaying with the 2026 list turned five refusals into approvals. A04 stayed refused because its score was low.

### 6.4 Try These Changes Yourself

1. Add an approver field and fill it for large loans.
2. Group refusals by score band as well as village.
3. Raise the score limit to 45 and replay to see who changes.

---

## 7. Common Mistakes

These mistakes hide unfair patterns.

### 7.1 Mistakes Teams Make

- Storing only yes or no.
- Not recording data and agent versions.
- Never reviewing decisions together.
- Fixing a rule without replaying past cases.
- Not contacting people who were wronged.
- Using outside lists without checking their age.

> **Golden Rule**
> 
> Replay past decisions after every fix. The people already harmed by a bad rule deserve to be found and helped.

---

## 8. Interview Questions

These questions check whether you can audit agent decisions.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a decision record? | A saved account of a decision with its inputs and reasons. |
| Why review decisions in groups? | Patterns only show up across many cases. |
| What is replay? | Running past inputs through a fixed version to compare. |
| Why record data versions? | Stale lists can cause wrong decisions. |
| What should follow a fix? | Replay and contact the people affected. |
| What is drift? | Decisions slowly going wrong as data or rules age. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Record inputs and rules and versions with every decision.
- Review decisions in groups on a schedule.
- Trace odd patterns to their cause.
- Replay past cases after a fix.
- Help the people who were wronged.

### 9.2 What Comes Next

Every guardrail in this module fits into one design. The last lesson of this module **Designing Safe Autonomous Workflows** joins them together.

