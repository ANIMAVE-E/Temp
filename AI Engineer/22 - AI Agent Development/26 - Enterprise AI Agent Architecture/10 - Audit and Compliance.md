# Audit and Compliance

*AI Engineer › AI Agent Development › Enterprise AI Agent Architecture* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-audit-and-compliance

Regulated businesses must prove what happened and not just do the right thing. A drug distributor must show who approved each sale of a controlled medicine. A bank must show why a loan was approved. When agents take these actions the proof must come from the agent platform. Ordinary debug logs are not enough. They are deleted after days and they hold model chatter and not the facts an inspector wants to see. **Audit and compliance** for agents means writing a separate audit record for every action that matters. It names who acted and through which agent and what was done and under which rule and with whose approval. Audit records go to an append only store and are kept for years. Regular checks find gaps before an inspector does.

![An agent takes an action. An audit record notes who and what and why. It goes to an append only store with long retention. Compliance checks find gaps. Evidence is ready for inspectors](../images/aad-audit-and-compliance/overview.png)

*Prove it as well as do it.*

This lesson covers how audit records differ from logs and what they must hold. It also covers retention and checks that keep you ready for inspection. A Python example then audits medicine sales by an order agent and finds missing approvals.

---

## 1. Understanding Audit and Compliance

These words describe keeping proof of agent actions.

- **Audit record:** A lasting record of one important action and its reason.
- **Compliance:** Following the laws and rules that apply to the business.
- **Retention period:** How long a kind of record must be kept.
- **Append only:** Records can be added but never changed or removed early.
- **Evidence report:** A set of records gathered to answer an inspector.
- **Control check:** A regular test that a rule was followed every time.

> 💡 **Think of It Like This**
> 
> Think of a medicine wholesaler in Ghazipur with a bound sale register for controlled drugs. Every line has the date and the buyer and the prescription number and the pharmacist's signature. Pages are numbered and nothing is torn out.
> 
> The rough notebook on the counter is thrown away every week. The bound register is kept for years.
> 
> **The bound register is the audit store. The rough notebook is the debug log. Numbered pages make it append only.**

---

## 2. A Real Story: The Inspector's Question

Ghazipur is a district in eastern Uttar Pradesh on the Ganga near the Bihar border. It is home to one of India's government opium and alkaloid factories.

### 2.1 The Setup

A medicine distributor in Ghazipur used an agent to take orders from retail chemists. Some orders were for codeine cough syrup which needs a prescription and a pharmacist's approval. Owner Vinod Kushwaha wanted orders processed in minutes. Developer Shaista Parveen logged each run to a file that rotated every seven days.

### 2.2 What Went Wrong

A drug inspector asked for records of every codeine syrup sale in September. The logs from September were long gone. The orders table showed sales but held no prescription numbers and no pharmacist names.

The distributor could not prove its controls. Its licence was suspended for thirty days.

![The agent sold controlled syrup. Logs were deleted after 7 days. No prescription reference was kept. The licence was suspended for 30 days](../images/aad-audit-and-compliance/inspector.png)

*Doing it right was not enough without proof.*

### 2.3 Audit Built In

Shaista added an audit trail beside the debug logs.

> 💡 **Step by Step**
> 
> - Every sale wrote an audit record with actor and agent and action and subject and rule.
> - Controlled sales also stored the prescription number and the approving pharmacist.
> - Records missing a required field were refused.
> - Audit records were kept for five years while debug logs were kept for seven days.
> - Each record carried a hash linked to the one before it.
> - A weekly check listed controlled sales with missing proof.

---

## 3. Logs and Audit Records

They serve different readers and live for different lengths of time.

| Point | Debug Log | Audit Record |
|---|---|---|
| Reader | Engineers | Auditors and inspectors |
| Content | Steps and errors | Who and what and why and approval |
| Retention | Days or weeks | Years as the law requires |
| Changes | Rotated and deleted | Append only |
| Missing fields | Tolerated | Refused |

![An audit record holds who acted and through which agent and the action and subject and the rule and approval and the time and a chain hash](../images/aad-audit-and-compliance/record.png)

*Every field an inspector will ask about.*

> **Golden Rule**
> 
> Refuse to write an audit record that misses a required field. A sale with no recorded approver is a gap you will only find during an inspection.

---

## 4. Retention and Data Rules

Keep audit data as long as needed and no longer.

- **Match the law:** Drug and tax and banking rules set minimum periods.
- **Separate stores:** Short lived logs and long lived audit records.
- **Keep personal data small:** Store ids and references instead of full details.
- **Respect privacy law:** India's Digital Personal Data Protection Act 2023 expects personal data to be erased once its purpose is served unless another law says to keep it.
- **Delete on schedule:** Records past their period should be removed with a record of removal.

---

## 5. Staying Ready for Inspection

Compliance is a habit and not a scramble.

| Check | How Often | Finds |
|---|---|---|
| Missing approvals | Weekly | Actions without the needed sign off |
| Chain integrity | Daily | Records changed after writing |
| Retention | Monthly | Records kept too short or too long |
| Sample review | Monthly | Agent decisions a person disagrees with |
| Evidence drill | Each quarter | How fast you can answer an inspector |

A hash chain shows that a record was changed but someone with full access could rewrite every hash after it. Real platforms close that gap in two ways. They copy the latest chain hash to a separate system the agent team cannot touch every few minutes. They also write audit files to storage that blocks changes for a set period such as Amazon S3 Object Lock in compliance mode. Then even an administrator cannot quietly rewrite history.

---

## 6. Audit and Compliance in Python

This example records five sales by an order agent. Four are codeine syrup and one is paracetamol. Each sale writes a debug line and an audit record with a chain hash. A record with no actor is refused. On the inspection date old debug lines are purged while audit records remain. A compliance report lists two controlled sales with gaps. Finally someone adds a prescription number to an old record and the chain check fails.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
import hashlib
import json
from datetime import date, timedelta

REQUIRED = ("day", "actor", "agent", "action", "subject", "rule")
RETENTION_DAYS = {"debug": 7, "audit": 5 * 365}


class Store:
    def __init__(self):
        self.debug = []
        self.audit = []
        self.last_hash = "0" * 8

    def log_debug(self, day, text):
        self.debug.append({"day": day, "text": text})

    def log_audit(self, **rec):
        missing = [k for k in REQUIRED if not rec.get(k)]
        if missing:
            raise ValueError(f"audit record missing {missing}")
        rec["prev"] = self.last_hash
        rec["hash"] = hashlib.sha256(json.dumps(rec, sort_keys=True, default=str).encode()).hexdigest()[:8]
        self.last_hash = rec["hash"]
        self.audit.append(rec)

    def purge(self, today):
        self.debug = [r for r in self.debug if (today - r["day"]).days <= RETENTION_DAYS["debug"]]
        self.audit = [r for r in self.audit if (today - r["day"]).days <= RETENTION_DAYS["audit"]]

    def chain_ok(self):
        prev = "0" * 8
        for r in self.audit:
            body = {k: v for k, v in r.items() if k != "hash"}
            if r["prev"] != prev:
                return False
            if hashlib.sha256(json.dumps(body, sort_keys=True, default=str).encode()).hexdigest()[:8] != r["hash"]:
                return False
            prev = r["hash"]
        return True


SALES = [
    ("CS-101", "codeine syrup", "RX-5521", "pharm.rakesh"),
    ("CS-102", "codeine syrup", "RX-5530", "pharm.rakesh"),
    ("CS-103", "codeine syrup", None, "pharm.rakesh"),
    ("PA-201", "paracetamol", None, None),
    ("CS-104", "codeine syrup", "RX-5611", None),
]


def main():
    store = Store()
    start = date(2026, 9, 1)
    for i, (order, item, rx, pharmacist) in enumerate(SALES):
        day = start + timedelta(days=i)
        store.log_debug(day, f"model planned order {order}")
        store.log_audit(day=day, actor="retailer.app", agent="order-agent", action="sell", subject=f"{order} {item}",
                        rule="P-SCHEDULE" if "codeine" in item else "P-OTC", rx=rx, approved_by=pharmacist)
    try:
        store.log_audit(day=start, actor="", agent="order-agent", action="sell", subject="CS-105", rule="P-SCHEDULE")
    except ValueError as exc:
        print("Refused write:", exc)
    print()
    today = date(2026, 10, 15)
    store.purge(today)
    print(f"Drug inspector visits on {today}")
    print(f"  debug lines kept {len(store.debug)}  audit records kept {len(store.audit)}")
    print()
    print("Compliance report for controlled sales")
    gaps = 0
    for r in store.audit:
        if r["rule"] != "P-SCHEDULE":
            continue
        problems = []
        if not r.get("rx"):
            problems.append("no prescription")
        if not r.get("approved_by"):
            problems.append("no pharmacist approval")
        gaps += bool(problems)
        print(f"  {r['day']}  {r['subject']:<21} rx {r.get('rx') or '-':<8} by {r.get('approved_by') or '-':<13} {', '.join(problems) or 'ok'}")
    print(f"  {gaps} of 4 controlled sales have gaps")
    print()
    print("Chain check before edit:", store.chain_ok())
    store.audit[2]["rx"] = "RX-9999"
    print("Chain check after someone adds a prescription later:", store.chain_ok())


main()
```

### 6.2 What You Will See

Save the file as audit_compliance.py and run `python audit_compliance.py`.

```text
Refused write: audit record missing ['actor']

Drug inspector visits on 2026-10-15
  debug lines kept 0  audit records kept 5

Compliance report for controlled sales
  2026-09-01  CS-101 codeine syrup  rx RX-5521  by pharm.rakesh  ok
  2026-09-02  CS-102 codeine syrup  rx RX-5530  by pharm.rakesh  ok
  2026-09-03  CS-103 codeine syrup  rx -        by pharm.rakesh  no prescription
  2026-09-05  CS-104 codeine syrup  rx RX-5611  by -             no pharmacist approval
  2 of 4 controlled sales have gaps

Chain check before edit: True
Chain check after someone adds a prescription later: False
```

### 6.3 How the Code Works

1. **Store.log_audit.** Refuses records missing a required field and links each to the last by hash.
2. **RETENTION_DAYS.** Seven days for debug lines and five years for audit records.
3. **purge.** Removes records older than their retention period.
4. **main report.** Lists controlled sales and flags missing prescriptions or approvals.
5. **chain_ok.** Recomputes hashes to catch any later edit.

Look at the inspection. All debug lines were gone yet all five audit records were still there. Two controlled sales had gaps. One had no prescription and one had no pharmacist approval. When the missing prescription was filled in later the chain check failed because a backdated fix is not proof. Notice that the writer refused only the record with no actor. The prescription and approver fields are not in REQUIRED so CS-103 and CS-104 slipped in and were caught later by the report. The first change below moves that check to write time as the golden rule in section 3 asks.

### 6.4 Try These Changes Yourself

1. Refuse controlled sales without a prescription at write time.
2. Add a correction record instead of editing the old one.
3. Print an evidence report for one chemist.

---

## 7. Common Mistakes

These mistakes leave a business unable to prove what its agents did.

### 7.1 Mistakes Teams Make

- Treating debug logs as the audit trail.
- Not recording the approver or the rule.
- Allowing edits to old records.
- Keeping personal data longer than needed.
- Running compliance checks only before an inspection.
- No record of which agent version acted.

> **Golden Rule**
> 
> Fix mistakes in the audit trail with a new correction record. Editing an old record destroys the very proof the trail exists to keep.

---

## 8. Interview Questions

These questions check whether you understand agent audit and compliance.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| How is an audit record different from a log? | It proves who did what and why and is kept for years. |
| What fields must it hold? | Actor and agent and action and subject and rule and approval and time. |
| What does append only mean? | Records can be added but not changed. |
| How do you catch edits? | Link records with hashes and check the chain. |
| How should errors be fixed? | With a new correction record. |
| Why limit retention? | Privacy law forbids keeping data longer than needed. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Keep audit records apart from logs.
- Record actor and agent and rule and approval.
- Refuse incomplete records.
- Append only with hash links.
- Check for gaps every week.

### 9.2 What Comes Next

Agents change over time. The next lesson **Agent Lifecycle Management** covers moving agents from idea to launch to retirement.

