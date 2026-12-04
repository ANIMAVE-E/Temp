# Audit Logging

*AI Engineer › AI Agent Development › AI Agent Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-audit-logging

When an agent stops someone's pension or issues a refund someone will eventually ask why. The answer must come from a record and not from memory. **Audit logging** keeps a structured record of everything an agent does. It covers the request and the tool calls with their inputs and results. It also covers the proposal and the approval and the final action. Each record names who acted and when and which model and prompt version was used. Records are linked so any later edit can be detected. Private data is masked before it is written.

![Every request and tool call and approval is recorded. Private data is masked. Each record carries the hash of the record before it. Records go to an append only store and the chain is checked every day](../images/aad-audit-logging/overview.png)

*A trail that answers why and cannot be quietly changed.*

This lesson covers what an audit log should record and how to make it trustworthy. It also covers using the log to answer questions. A Python example then writes a hash chained log and catches an edit.

---

## 1. Understanding Audit Logs

These words describe records kept for later checking.

- **Audit log:** A permanent record of actions and decisions.
- **Structured event:** A record with named fields such as actor and action and details.
- **Trace id:** A label shared by every record from one request.
- **Hash chain:** Each record holds a fingerprint of the one before so edits break the chain.
- **Append only:** Storage where records can be added but not changed or removed.
- **Retention:** How long records are kept before deletion.

> 💡 **Think of It Like This**
> 
> Think of a bound register at a block office in Purulia where every pension decision is written. Each page is numbered and stamped. Each entry says who decided and on what grounds and who signed.
> 
> Tearing out a page leaves a gap in the numbers that anyone can see. Nobody writes Aadhaar numbers in full in it.
> 
> **The bound register is the audit log and each entry is a structured event. Numbered stamped pages are the hash chain. Writing only part of the Aadhaar number is masking.**

---

## 2. A Real Story: The Pension Nobody Could Explain

Purulia is a district in western West Bengal. Many elderly people there depend on a monthly state pension.

### 2.1 The Setup

The district welfare office in Purulia ran a helper agent for pension records. Clerks asked it to check status and the agent proposed changes such as stopping pensions with lapsed certificates. District welfare officer Anup Mahato wanted the backlog cleared. Developer Tanushree Kar logged each change as a single line that said status updated by system.

### 2.2 What Went Wrong

An elderly widow's pension stopped. When she complained nobody could say why. The log showed only that the status had changed. It did not show who asked or what record the agent used or whether anyone approved.

Investigators also found gaps where lines had been deleted from the log file. It took six weeks to rebuild what happened. Her life certificate had been submitted on time but never entered. She missed three months of pension.

![The log said only status updated. The pension was stopped with no reason kept. Lines were quietly deleted from the log. It took six weeks to find out what happened](../images/aad-audit-logging/pension.png)

*A log that cannot answer why is not an audit log.*

### 2.3 A Real Audit Trail

Tanushree rebuilt logging around structured linked records.

> 💡 **Step by Step**
> 
> - Every request and tool call and result and proposal and approval became a record.
> - All records from one request shared a trace id.
> - Each record named the actor and the model version and the time.
> - Aadhaar numbers were masked before writing.
> - Each record carried the hash of the one before it.
> - Records went to append only storage and the chain was checked every night.

---

## 3. What to Record

Record enough to rebuild any decision.

| Field | Example | Why |
|---|---|---|
| Trace id | T-91 | Groups one request's records |
| Actor | clerk-suman or agent or officer-anup | Who acted |
| Action | tool_call or proposed or approved | What happened |
| Details | Tool name and inputs and results | On what grounds |
| Approval | A-554 | Proof a person agreed |
| Versions | Model and prompt version | Which behaviour was running |
| Time | When it happened | Order of events |

> **Golden Rule**
> 
> Record the inputs and results behind every decision and not only the outcome. A log that says what changed but not why cannot settle a dispute.

---

## 4. Making Logs Trustworthy

A log that can be edited quietly proves nothing.

![Record 1 passes its hash to record 2 which passes its hash to record 3 and then record 4. Editing record 2 changes its hash and breaks every link after it](../images/aad-audit-logging/chain.png)

*Each record vouches for the one before.*

- **Hash chain:** Any change to a record no longer matches the next record's link.
- **Append only storage:** Use storage that refuses changes and deletes.
- **Separate keeper:** The agent and its operators should not be able to delete logs.
- **Daily checks:** Verify the chain on a schedule and alert when a link fails.
- **Anchor the latest hash:** A hash chain alone cannot stop someone who rewrites the whole file and recomputes every hash after the edit. Copy the latest hash to a separate system every hour or sign records with a key the agent never holds. Then a rebuilt chain no longer matches the copy.
- **Mask first:** Logs last long so remove private data before writing.

---

## 5. Using the Log

An audit log earns its cost when questions come.

- **Why questions:** Filter by trace id to rebuild one decision step by step.
- **Disputes:** Show exactly what the agent saw and who approved.
- **Patterns:** Count proposals and rejections to find weak spots.
- **Incidents:** Trace the steps an attacker pushed the agent into.
- **Compliance:** Prove approvals happened for risky actions.

---

## 6. Write an Audit Log in Python

This example writes seven records for two requests to a JSON lines file. Each record masks Aadhaar numbers and carries the hash of the one before. A check walks the chain and finds it intact. The records for one trace are printed to answer why a pension was stopped. Then someone edits the approval record to hide who approved and the check catches it.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Times are fixed numbers so the output stays the same.

```python
import hashlib
import json
import re
import tempfile
from pathlib import Path

START = 1_765_000_000
MASK = re.compile(r"\b\d{4}\s?\d{4}\s?\d{4}\b")


class AuditLog:
    def __init__(self, path):
        self.path, self.last, self.count = path, "0" * 16, 0

    def write(self, trace, actor, action, details):
        self.count += 1
        record = {"seq": self.count, "ts": START + self.count * 7, "trace": trace, "actor": actor,
                  "action": action, "details": json.loads(MASK.sub(lambda m: "XXXX XXXX " + m.group(0)[-4:], json.dumps(details))),
                  "model": "helper-v3", "prev": self.last}
        record["hash"] = hashlib.sha256(json.dumps(record, sort_keys=True).encode()).hexdigest()[:16]
        with self.path.open("a") as f:
            f.write(json.dumps(record, sort_keys=True) + "\n")
        self.last = record["hash"]


def verify(path):
    prev = "0" * 16
    for line in path.read_text().splitlines():
        record = json.loads(line)
        claimed = record.pop("hash")
        if record["prev"] != prev:
            return f"broken link at seq {record['seq']}"
        if hashlib.sha256(json.dumps(record, sort_keys=True).encode()).hexdigest()[:16] != claimed:
            return f"record {record['seq']} was changed after it was written"
        prev = claimed
    return "chain intact"


def story(path, trace):
    for line in path.read_text().splitlines():
        r = json.loads(line)
        if r["trace"] == trace:
            print(f"  {r['seq']:>2} {r['actor']:<14} {r['action']:<18} {json.dumps(r['details'])}")


def main():
    with tempfile.TemporaryDirectory() as tmp:
        path = Path(tmp) / "audit.jsonl"
        log = AuditLog(path)
        log.write("T-91", "clerk-suman", "asked", {"text": "check pension for Aadhaar 6612 4410 9083"})
        log.write("T-91", "agent", "tool_call", {"tool": "find_beneficiary", "aadhaar": "6612 4410 9083"})
        log.write("T-91", "agent", "tool_result", {"beneficiary": "B-2207", "last_life_certificate": "2024-11-02"})
        log.write("T-91", "agent", "proposed", {"action": "stop_pension", "reason": "life certificate older than 12 months"})
        log.write("T-91", "officer-anup", "approved", {"approval": "A-554"})
        log.write("T-91", "agent", "tool_call", {"tool": "set_status", "beneficiary": "B-2207", "status": "stopped"})
        log.write("T-92", "clerk-suman", "asked", {"text": "how many pensions paid this month"})
        print(f"{log.count} records written  verify: {verify(path)}")
        print("why was B-2207 stopped? trace T-91:")
        story(path, "T-91")
        lines = path.read_text().splitlines()
        edited = json.loads(lines[4])
        edited["actor"] = "agent"
        lines[4] = json.dumps(edited, sort_keys=True)
        path.write_text("\n".join(lines) + "\n")
        print(f"after someone edits who approved: verify: {verify(path)}")


main()
```

### 6.2 What You Will See

Save the file as audit_log.py and run `python audit_log.py`.

```text
7 records written  verify: chain intact
why was B-2207 stopped? trace T-91:
   1 clerk-suman    asked              {"text": "check pension for Aadhaar XXXX XXXX 9083"}
   2 agent          tool_call          {"aadhaar": "XXXX XXXX 9083", "tool": "find_beneficiary"}
   3 agent          tool_result        {"beneficiary": "B-2207", "last_life_certificate": "2024-11-02"}
   4 agent          proposed           {"action": "stop_pension", "reason": "life certificate older than 12 months"}
   5 officer-anup   approved           {"approval": "A-554"}
   6 agent          tool_call          {"beneficiary": "B-2207", "status": "stopped", "tool": "set_status"}
after someone edits who approved: verify: record 5 was changed after it was written
```

### 6.3 How the Code Works

1. **AuditLog.write.** Masks details and adds the previous hash and works out this record's hash. Then it appends one line.
2. **verify.** Recomputes every hash and checks each link to the record before.
3. **story.** Prints every record that shares a trace id.
4. **main.** Writes the records and answers the why question. Then it edits one record and checks again.

Look at the trace. It showed the clerk's question and the record lookup and the lapsed certificate date and the proposal and the officer's approval and the final change. The Aadhaar number appeared only masked. After the actor on record 5 was changed the check pointed straight at that record. The example keeps only the first 16 characters of each SHA-256 hash so the output stays short. A real log should store the full hash.

### 6.4 Try These Changes Yourself

1. Delete line 3 from the file and see which link breaks.
2. Add a prompt version field to every record.
3. Print every proposal that was never approved.

---

## 7. Common Mistakes

These mistakes leave logs that cannot answer questions.

### 7.1 Mistakes Teams Make

- Logging outcomes without inputs or reasons.
- No trace id to group a request's records.
- Logs that operators are able to change.
- Writing private data in full.
- Not recording model and prompt versions.
- Never checking the logs until something goes wrong.

> **Golden Rule**
> 
> Store audit logs where the agent and its operators cannot change them. A trail that its subjects can edit cannot be trusted.

---

## 8. Interview Questions

These questions check whether you can design audit logging.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What should an audit log record? | Requests and tool calls and results and approvals and actions. |
| What is a trace id for? | Grouping every record from one request. |
| How does a hash chain help? | Any edit breaks the links after it. |
| Why mask data in logs? | Logs are kept long and read widely. |
| Why record model versions? | Behaviour changes between versions. |
| Who should be able to delete audit logs? | Nobody involved in the actions they record. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Record inputs and results and approvals and not just outcomes.
- Group records with a trace id.
- Mask private data first.
- Chain records with hashes and store them append only.
- Check the chain on a schedule.

### 9.2 What Comes Next

Logs show what happened. The next lesson **Security Testing for AI Agents** covers finding weaknesses before attackers find them.

