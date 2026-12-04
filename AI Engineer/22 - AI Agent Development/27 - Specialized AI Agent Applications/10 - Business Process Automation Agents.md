# Business Process Automation Agents

*AI Engineer › AI Agent Development › Specialized AI Agent Applications* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-business-process-automation-agents

Offices run on processes such as paying invoices and approving leave and onboarding vendors. Each one has steps and rules about who must check what. Older automation tools follow fixed scripts and break when a form looks different. A **business process automation agent** can read messy documents and emails and fill the gaps. The danger is letting the agent decide what the process should be. A safe agent keeps the business rules in code. The agent reads documents and pulls out fields. Code checks them against the rules such as matching an invoice with its purchase order and goods receipt. Amounts decide who must approve. Anything that does not match goes to a person as an exception.

![An invoice arrives. The agent reads the fields. Code matches the order and goods received. The amount decides the route. The invoice is paid or sent to a person](../images/aad-business-process-automation-agents/overview.png)

*The agent reads and the rules decide.*

This lesson covers how agents fit into business processes and where rules must stay fixed. It compares agents with older robotic process automation and covers fraud checks and exceptions. A Python example then processes five invoices at a sugar mill.

---

## 1. Understanding Process Automation Agents

These words describe agents that run office processes.

- **Business process:** A repeated set of steps such as paying invoices.
- **Process automation agent:** An agent that carries out process steps.
- **Three way match:** Checking an invoice against the order and the goods received.
- **Approval matrix:** Rules for who approves what amount.
- **Exception:** A case that breaks a rule and needs a person.
- **Straight through rate:** The share of cases finished with no person involved.
- **Segregation of duties:** The rule that the one who sets up a payment is not the one who approves it.

> 💡 **Think of It Like This**
> 
> Think of the accounts clerk at a sugar mill in Kawardha. Before paying any bill she pins three papers together. The order the mill placed and the gate slip showing what arrived and the bill from the supplier.
> 
> If all three agree and the amount is small she pays it. Large bills go to the accounts head. A bill with no order goes into a separate tray.
> 
> **Pinning three papers is the three way match. Who signs which amount is the approval matrix. The separate tray holds exceptions.**

### 1.1 Agents and Older RPA

Many Indian companies already use robotic process automation or RPA from vendors such as UiPath and Automation Anywhere. An RPA bot clicks through screens and copies fields by fixed position. It is fast and predictable but breaks when a supplier changes the bill layout. An agent can read a new layout without a new script. It can also make mistakes no script would make.

| Part of the process | Best handled by |
|---|---|
| Reading bills and emails in any layout | Agent |
| Matching and approval rules | Plain code |
| Clicking through an old ERP screen with no API | RPA bot or an API if one exists |
| Moving the case from step to step | A workflow engine or the ERP itself |
| Judging odd cases | A person |

In practice the agent is one step inside a workflow that already exists. It is not a replacement for the workflow.

---

## 2. A Real Story: Paid Twice

Kawardha is the headquarters of Kabirdham district in Chhattisgarh. It has a cooperative sugar mill and the old Bhoramdeo temple nearby.

### 2.1 The Setup

A cooperative sugar mill in Kawardha received hundreds of supplier bills by email each season. Finance officer Ramesh Chandravanshi wanted bills paid on time without a large team. Developer Pooja Dhruw built an agent that read each bill and paid it if the details looked valid.

### 2.2 What Went Wrong

The agent paid the same bill twice when a supplier sent a reminder. It paid for forty cans of oil when only thirty had arrived. It also paid a bill from an unknown company that had no order at all.

The year end audit found several lakh rupees paid wrongly. Getting the money back took months.

![Invoices landed in the inbox. The agent paid any that looked valid. Duplicate and fake bills were paid too. Lakhs were lost before the audit](../images/aad-business-process-automation-agents/paid.png)

*Looking valid is not the same as being right.*

### 2.3 Rules in Code

Pooja moved the rules out of the agent's judgement.

> 💡 **Step by Step**
> 
> - The agent only read bills and pulled out fields.
> - Code checked each bill against its order and gate slip.
> - Repeated bill numbers from the same supplier were rejected.
> - Bills with no order became exceptions.
> - Bills up to Rs 50,000 were paid and larger ones went to approvers.
> - Every exception went to the finance team with the reason.

---

## 3. The Three Way Match

Three documents must agree before money moves.

![A three way match compares the purchase order and the goods receipt and the vendor invoice](../images/aad-business-process-automation-agents/match.png)

*Three papers and one answer.*

| Check | Catches |
|---|---|
| Invoice has an order | Bills nobody asked for |
| Vendor and rate match the order | Price changes and wrong suppliers |
| Billed quantity at most received | Paying for goods not delivered |
| Bill number not seen before | Duplicate payments |

> **Golden Rule**
> 
> Keep money rules in code and not in the prompt. The agent can read a bill but the decision to pay must follow fixed rules that auditors can check.

### 3.1 Fraud the Match Does Not Catch

A three way match stops honest mistakes. Some fraud passes it. Add these checks in code.

- **Changed bank details:** A bill that asks for payment to a new account is a classic email fraud. Pay only to the account in the vendor master. Changes need a call back to a known phone number.
- **Near duplicates:** A reminder may carry a new bill number. Flag bills from the same vendor with the same amount within a few days.
- **Split bills:** Several bills just under the auto pay limit from one vendor in a short time can be a way to dodge approval.
- **Vendor identity:** The GSTIN on the bill should match the vendor master.

Small differences need a rule too. Real orders allow a tolerance such as a rate within one percent. Write the tolerance in code so it is the same every time.

---

## 4. Where the Agent Helps

Agents shine at the messy parts of a process.

- **Reading documents:** Bills in many layouts and languages.
- **Filling gaps:** Finding an order number written in an email.
- **Writing notes:** Explaining an exception in plain words.
- **Chasing:** Emailing suppliers for missing papers.
- **Summaries:** A daily list of pending approvals.

---

## 5. Handling Exceptions

Exceptions are where people add value.

| Exception | Route |
|---|---|
| No order | Purchase team |
| Quantity over received | Store keeper |
| Rate changed | Purchase team |
| Duplicate | Rejected with a note to the supplier |
| Large amount | Approver by matrix |

Measure the process with the straight through rate and the average time an exception waits. A rising straight through rate is good only if the audit finds no new errors. Every action the agent takes should land in an audit trail with the document and the rule that fired.

### 5.1 Safe Payment Steps

Paying is the one step that cannot be undone. Make it idempotent. Each payment carries a unique key such as the vendor and bill number. If the payment step runs twice after a crash the bank or payment system sees the same key and pays once. Keep segregation of duties too. The agent may prepare a payment run but a person or a separate approved service releases it.

---

## 6. A Process Agent in Python

This example checks five bills at a sugar mill against three orders and their gate slips. One bill is sent twice and one bills more oil than arrived. Another comes from a company with no order. The naive agent pays all five. The process agent compares every bill with its order and slip and rejects the duplicate. It routes each clean bill by amount.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The bills are taken as already read so the code shows the rules. A small inr helper prints amounts in the Indian style such as 5,24,400.

```python
POS = {
    "PO-31": {"vendor": "Kawardha Bags", "item": "jute bags", "qty": 1000, "rate": 42},
    "PO-32": {"vendor": "Sahu Lubricants", "item": "mill oil", "qty": 40, "rate": 610},
    "PO-33": {"vendor": "Chhattisgarh Steel", "item": "roller parts", "qty": 4, "rate": 92000},
}

RECEIPTS = {"PO-31": 1000, "PO-32": 30, "PO-33": 4}

INVOICES = [
    {"no": "INV-801", "po": "PO-31", "vendor": "Kawardha Bags", "qty": 1000, "rate": 42},
    {"no": "INV-802", "po": "PO-32", "vendor": "Sahu Lubricants", "qty": 40, "rate": 610},
    {"no": "INV-803", "po": "PO-33", "vendor": "Chhattisgarh Steel", "qty": 4, "rate": 92000},
    {"no": "INV-801", "po": "PO-31", "vendor": "Kawardha Bags", "qty": 1000, "rate": 42},
    {"no": "INV-804", "po": None, "vendor": "Quick Supplies", "qty": 1, "rate": 48000},
]

APPROVERS = [(50000, "auto"), (200000, "accounts head"), (float("inf"), "managing director")]


def inr(n):
    s = str(n)
    head, tail = s[:-3], s[-3:]
    groups = []
    while len(head) > 2:
        groups.insert(0, head[-2:])
        head = head[:-2]
    if head:
        groups.insert(0, head)
    return ",".join(groups + [tail])


def amount(inv):
    return inv["qty"] * inv["rate"]


def naive_agent(invoices):
    paid = 0
    for inv in invoices:
        paid += amount(inv)
    return paid


def approver_for(total):
    for limit, who in APPROVERS:
        if total <= limit:
            return who


def process_agent(invoices):
    seen = set()
    results = []
    for inv in invoices:
        total = amount(inv)
        key = (inv["vendor"], inv["no"])
        po = POS.get(inv["po"])
        if key in seen:
            results.append((inv["no"], total, "rejected", "duplicate invoice"))
            continue
        seen.add(key)
        if po is None:
            results.append((inv["no"], total, "exception", "no purchase order"))
            continue
        if po["vendor"] != inv["vendor"] or po["rate"] != inv["rate"]:
            results.append((inv["no"], total, "exception", "vendor or rate differs from order"))
            continue
        received = RECEIPTS.get(inv["po"], 0)
        if inv["qty"] > received:
            results.append((inv["no"], total, "exception", f"billed {inv['qty']} but received {received}"))
            continue
        who = approver_for(total)
        status = "paid" if who == "auto" else f"sent to {who}"
        results.append((inv["no"], total, status, "three way match ok"))
    return results


def main():
    print(f"Naive agent paid all {len(INVOICES)} invoices  total Rs {inr(naive_agent(INVOICES))}")
    print()
    print("Process agent")
    paid = 0
    results = process_agent(INVOICES)
    for no, total, status, why in results:
        if status == "paid":
            paid += total
        print(f"  {no}  Rs {inr(total):>8}  {status:<26} {why}")
    straight = sum(1 for r in results if r[2] == "paid")
    print(f"  paid without a person: Rs {inr(paid)}")
    print(f"  straight through: {straight} of {len(results)} invoices")


main()
```

### 6.2 What You Will See

Save the file as process_agent.py and run `python process_agent.py`.

```text
Naive agent paid all 5 invoices  total Rs 5,24,400

Process agent
  INV-801  Rs   42,000  paid                       three way match ok
  INV-802  Rs   24,400  exception                  billed 40 but received 30
  INV-803  Rs 3,68,000  sent to managing director  three way match ok
  INV-801  Rs   42,000  rejected                   duplicate invoice
  INV-804  Rs   48,000  exception                  no purchase order
  paid without a person: Rs 42,000
  straight through: 1 of 5 invoices
```

### 6.3 How the Code Works

1. **POS and RECEIPTS.** Orders placed and quantities received.
2. **INVOICES.** Bills as the agent read them.
3. **APPROVERS.** The approval matrix by amount.
4. **inr.** Groups digits in lakhs and crores for display.
5. **process_agent.** Checks duplicates and orders and rates and quantities and then routes.
6. **main.** Prints the result and reason for each bill and the straight through count.

Look at the totals. The naive agent paid over five lakh rupees. The process agent paid only the small clean bag bill on its own. Its large steel bill went to the managing director. Both the oil bill and the unknown bill became exceptions and the repeat was rejected. Note that the unknown bill was only Rs 48,000. It was under the auto pay limit and still was not paid because it had no order.

### 6.4 Try These Changes Yourself

1. Mark thirty cans received as forty and see the oil bill pass.
2. Lower the auto pay limit to Rs 25,000.
3. Add a one percent rate tolerance and bill the roller parts at Rs 92,500 each.
4. Send a reminder with a new bill number and add a near duplicate check that catches it.

---

## 7. Common Mistakes

These mistakes cost real money.

### 7.1 Mistakes Teams Make

- Letting the agent decide whether to pay.
- No duplicate check.
- Paying without a goods receipt.
- No approval matrix.
- Exceptions with no reason.
- Rules written only in the prompt.
- Paying to bank details taken from the bill.
- Payment steps that can pay twice after a retry.

> **Golden Rule**
> 
> Send every exception to a person with its reason. A clear reason turns a confusing bill into a two minute decision.

---

## 8. Interview Questions

These questions check whether you understand process automation agents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a three way match? | Order and goods receipt and invoice must agree. |
| What does the agent do best? | Read messy documents and fill gaps. |
| Where should money rules live? | In code that auditors can check. |
| What is an exception? | A case that breaks a rule and needs a person. |
| What is an approval matrix? | Rules for who approves which amount. |
| What is the straight through rate? | Share of cases done with no person. |
| How does an agent differ from RPA? | RPA follows fixed screen steps. An agent can read new layouts but needs rules around it. |
| Name a fraud a three way match misses. | Changed bank details on a bill or split bills under the limit. |
| Why make payments idempotent? | So a retried step never pays the same bill twice. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- The agent reads and code decides.
- Match order and receipt and invoice.
- Reject duplicates.
- Route by amount.
- Send exceptions with reasons.
- Pay only to bank details in the vendor master.
- Make payments idempotent and keep duties separate.

### 9.2 What Comes Next

Reading documents is a skill of its own. The next lesson **Document Processing Agents** covers pulling fields out of forms and scans.

