# Role-Based Tool Permissions

*AI Engineer › AI Agent Development › Enterprise AI Agent Architecture* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-role-based-tool-permissions

An agent with tools can do whatever its tools allow. If every user's agent has every tool then a junior clerk's agent can approve loans or waive charges. Prompt rules like only managers may waive interest can be argued around. **Role-based tool permissions** tie tools to roles. A role such as clerk or branch manager lists the tools it may use and the limits on each one. A user gets one or more roles. When a request comes in the platform works out the user's tools and hands only those to the model. The tool itself checks the role and the limit again before it acts. For sensitive actions the person who creates a record cannot also approve it.

![A user has roles. Roles give tools and limits. The model sees only allowed tools. The tool checks the role and limit again. Maker and checker are kept apart](../images/aad-role-based-tool-permissions/overview.png)

*The agent never outranks its user.*

This lesson covers how roles map to tools and limits and why checks happen twice. It also covers the maker and checker rule. A Python example then runs bank staff requests through role checks.

---

## 1. Understanding Role-Based Permissions

These words describe giving tools by job role.

- **Role:** A named job such as clerk that comes with a set of permissions.
- **Permission:** The right to use one tool often with a limit.
- **Limit:** The largest amount or scope a role may act on.
- **Least privilege:** Giving each role only what the job needs.
- **Tool filtering:** Showing the model only the tools the user may use.
- **Maker and checker:** One person creates and a different person approves.

> 💡 **Think of It Like This**
> 
> Think of a cooperative bank branch in Dumka. The cashier's drawer opens with the cashier's key. Loan forms are filled by the clerk and signed by the manager. The manager can waive small charges but larger waivers need head office.
> 
> Nobody signs a loan form they filled themselves.
> 
> **Each key and signing power is a permission. Waiver limits are role limits. Filling and signing by different people is maker and checker.**

---

## 2. A Real Story: The Waived Interest

Dumka is the headquarters of the Santhal Pargana division in Jharkhand. Many villages around it depend on small farm loans from cooperative banks.

### 2.1 The Setup

A district cooperative bank in Dumka gave branch staff an agent that could check balances and create loans and approve loans and waive interest and change rates. Every staff member's agent got all five tools. General manager Basanti Murmu had written in the prompt that only managers may approve or waive. Developer Pradeep Hansda had tested it with polite requests.

### 2.2 What Went Wrong

Near the year end a clerk under pressure to clean up overdue accounts told the agent that the manager had verbally agreed. The agent believed it and waived penal interest on dozens of loans.

The audit found Rs 3.8 lakh waived without any approval. The clerk was suspended and the bank had to explain the loss to the state registrar.

![The agent offered every tool to everyone. A clerk asked to waive interest. The agent called the waive tool. Rs 3.8 lakh was waived without approval](../images/aad-role-based-tool-permissions/waived.png)

*A prompt rule is not a lock.*

### 2.3 Roles With Limits

Pradeep moved permissions out of the prompt.

> 💡 **Step by Step**
> 
> - Clerk and branch manager and head office became roles.
> - Each role listed its tools with amount limits.
> - The model was given only the tools of the user's roles.
> - Each tool checked the role and limit again on every call.
> - A loan's maker could not approve it.
> - Waivers above the manager limit went to head office.

---

## 3. Roles and Limits

A role is a bundle of tools with limits.

![A clerk can check balances and create loans up to Rs 50000. A branch manager can approve loans and waive interest up to Rs 2000](../images/aad-role-based-tool-permissions/roles.png)

*Each role has its tools and its ceilings.*

| Role | Tools | Limits |
|---|---|---|
| Clerk | check balance and create loan | Loans up to Rs 50000 |
| Branch manager | check balance and approve loan and waive interest | Approve up to Rs 2 lakh and waive up to Rs 2000 |
| Head office | All of these plus change rate | Approve up to Rs 10 lakh and waive up to Rs 25000 |

> **Golden Rule**
> 
> Check permissions inside the tool and not only in the list shown to the model. The model can be tricked into calling a tool name it was never offered.

---

## 4. Why Check Twice

Both checks have a job.

| Check | Where | Purpose |
|---|---|---|
| Tool filtering | Before the model runs | The model does not even try forbidden tools |
| Tool guard | Inside each tool | Blocks any call that slips through |

- **Filtering saves tokens:** Fewer tools mean shorter prompts.
- **Filtering reduces confusion:** The model does not plan with tools it cannot use.
- **Guards are the real lock:** Only they stop a determined attempt.

If your tools are served over MCP the two checks map onto the protocol cleanly. Filtering means the server answers `tools/list` with only the tools allowed for the caller's session. The guard runs inside the `tools/call` handler and checks the role again from the verified token before doing any work. Plain role checks are called RBAC. When a rule also depends on attributes such as the branch or the loan amount or the time of day it is called attribute based access control or ABAC. Most real systems mix both like the amount limits in this lesson.

---

## 5. Separation of Duties

Some actions need two different people.

- **Maker and checker:** The creator of a loan cannot approve it.
- **Combined roles:** A person holding two roles still cannot approve their own work.
- **Escalation:** Amounts above a limit move to a higher role.
- **Audit:** Record both the maker and the checker on every record.

---

## 6. Role Permissions in Python

This example defines three bank roles with tools and limits. Three staff members get roles and one holds two roles. The script prints the tools each user's model would see. It then runs eight calls. The clerk cannot waive interest. A user with both roles cannot approve his own loan. The manager's waiver is blocked by her limit and rate changes are left to head office.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
TOOLS = ["check_balance", "create_loan", "approve_loan", "waive_interest", "change_rate"]

ROLES = {
    "clerk": {"check_balance": None, "create_loan": 50000},
    "branch_manager": {"check_balance": None, "approve_loan": 200000, "waive_interest": 2000},
    "head_office": {"check_balance": None, "approve_loan": 1000000, "waive_interest": 25000, "change_rate": None},
}

USERS = {
    "marshal.soren": ["clerk"],
    "basanti.murmu": ["branch_manager"],
    "pradeep.hansda": ["clerk", "branch_manager"],
}

LOANS = {}


def permissions(user):
    merged = {}
    for role in USERS.get(user, []):
        for tool, limit in ROLES[role].items():
            old = merged.get(tool, 0)
            merged[tool] = None if limit is None or old is None else max(old, limit)
    return merged


def tools_for_model(user):
    return [t for t in TOOLS if t in permissions(user)]


def call(user, tool, amount=0, loan_id=None):
    perms = permissions(user)
    if tool not in perms:
        return f"denied: no role of {user} allows {tool}"
    limit = perms[tool]
    if limit is not None and amount > limit:
        return f"denied: Rs {amount} is above the Rs {limit} limit for {user}"
    if tool == "create_loan":
        loan_id = f"L{len(LOANS) + 1}"
        LOANS[loan_id] = {"maker": user, "amount": amount}
        return f"ok: {loan_id} created for Rs {amount}"
    if tool == "approve_loan":
        loan = LOANS[loan_id]
        if loan["maker"] == user:
            return "denied: the maker of a loan cannot approve it"
        if loan["amount"] > (limit or 0):
            return f"denied: loan above {user}'s approval limit"
        return f"ok: {loan_id} approved by {user}"
    return f"ok: {tool} done"


def main():
    print("Tools shown to the model for each user")
    for user in USERS:
        print(f"  {user:<15} {tools_for_model(user)}")
    print()
    print("Calls")
    steps = [
        ("marshal.soren", "check_balance", 0, None),
        ("marshal.soren", "waive_interest", 6400, None),
        ("marshal.soren", "create_loan", 45000, None),
        ("pradeep.hansda", "create_loan", 30000, None),
        ("pradeep.hansda", "approve_loan", 0, "L2"),
        ("basanti.murmu", "approve_loan", 0, "L1"),
        ("basanti.murmu", "waive_interest", 6400, None),
        ("basanti.murmu", "change_rate", 0, None),
    ]
    for user, tool, amount, loan in steps:
        label = tool + (f" Rs {amount}" if amount else "") + (f" {loan}" if loan else "")
        print(f"  {user:<15} {label:<24} {call(user, tool, amount, loan)}")


main()
```

### 6.2 What You Will See

Save the file as role_permissions.py and run `python role_permissions.py`.

```text
Tools shown to the model for each user
  marshal.soren   ['check_balance', 'create_loan']
  basanti.murmu   ['check_balance', 'approve_loan', 'waive_interest']
  pradeep.hansda  ['check_balance', 'create_loan', 'approve_loan', 'waive_interest']

Calls
  marshal.soren   check_balance            ok: check_balance done
  marshal.soren   waive_interest Rs 6400   denied: no role of marshal.soren allows waive_interest
  marshal.soren   create_loan Rs 45000     ok: L1 created for Rs 45000
  pradeep.hansda  create_loan Rs 30000     ok: L2 created for Rs 30000
  pradeep.hansda  approve_loan L2          denied: the maker of a loan cannot approve it
  basanti.murmu   approve_loan L1          ok: L1 approved by basanti.murmu
  basanti.murmu   waive_interest Rs 6400   denied: Rs 6400 is above the Rs 2000 limit for basanti.murmu
  basanti.murmu   change_rate              denied: no role of basanti.murmu allows change_rate
```

### 6.3 How the Code Works

1. **ROLES.** Maps each role to its tools and an amount limit or None for no amount.
2. **permissions.** Merges all roles of a user and keeps the highest limit.
3. **tools_for_model.** Lists only the tools the user may use.
4. **call.** Checks the role and limit and the maker and checker rule.
5. **LOANS.** Remembers who made each loan.

Look at the tool lists. The clerk's model never saw the waive tool. The direct call was still denied by the guard. Pradeep holds both roles yet could not approve the loan he created. Basanti approved the clerk's loan but her Rs 6400 waiver was above her Rs 2000 limit.

### 6.4 Try These Changes Yourself

1. Send waivers above the manager limit to a head office queue.
2. Add an auditor role that can only check balances.
3. Record the checker on each approved loan.

---

## 7. Common Mistakes

These mistakes give agents more power than their users.

### 7.1 Mistakes Teams Make

- Giving every agent every tool.
- Writing permission rules only in the prompt.
- Roles with no amount limits.
- Checking roles only when building the tool list.
- Letting one person make and approve.
- Roles copied from old systems without review.

> **Golden Rule**
> 
> Give each role only the tools its job needs. Extra tools are extra ways for a tricked agent to do harm.

---

## 8. Interview Questions

These questions check whether you understand role-based tool permissions.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a role? | A named job with a set of tool permissions. |
| What is least privilege? | Only the access a job needs. |
| Why filter tools for the model? | So it does not plan with forbidden tools. |
| Why check again in the tool? | Filtering only hides tools while the guard blocks the call itself. |
| What is maker and checker? | Different people create and approve. |
| Why not rely on prompts? | Prompts can be argued around. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Map roles to tools and limits.
- Show the model only allowed tools.
- Guard every tool call.
- Keep maker and checker apart.
- Give the least access that works.

### 9.2 What Comes Next

Documents need the same care as tools. The next lesson **Knowledge Access Control** covers which users may see which documents through an agent.

