# Excessive Agent Permissions

*AI Engineer › AI Agent Development › AI Agent Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-excessive-agent-permissions

Agents are often connected to business systems in a hurry. The quickest way is to give them an existing admin account. Then everything works at once. It also means the agent can delete vendors and cancel orders and read salaries even when its job is to track repairs. **Excessive permissions** are rights an agent holds but does not need. They cost nothing on a good day. On a bad day a vague request or a confused model or an injection turns every spare right into damage. The fix is to find out what the agent really uses and take away the rest.

![List every granted scope. Compare with 30 days of logs. Remove scopes never used. Move rare risky jobs to gated tools. Review every quarter](../images/aad-excessive-agent-permissions/overview.png)

*Rights the agent never uses are pure risk.*

This lesson covers why agents end up with too much access and how to find it. It also covers giving each agent its own identity. A Python example then audits a maintenance agent's scopes against its logs.

---

## 1. Understanding Agent Permissions

These words describe the access an agent holds.

- **Permission:** A right to do something in a system such as read work orders.
- **Scope:** A named group of permissions such as the right to delete vendors.
- **Service account:** An account used by software instead of a person.
- **Permission audit:** Comparing what is granted with what is really used.
- **Standing access:** Rights that are always on.
- **Just in time access:** Rights granted for one task and removed after.

> 💡 **Think of It Like This**
> 
> Think of a contractor working inside a plant in Angul. He only needs to enter the maintenance shed and the spares store. The security office hands him the plant manager's master pass because it was quicker to issue.
> 
> Now he can walk into the finance office and the HR records room too. One wrong turn or one trick by someone else and he is in a place he should never be.
> 
> **The master pass is an admin account. The shed and store are the scopes his job needs. The finance and HR rooms are excessive permissions.**

---

## 2. A Real Story: The Vendor Cleanup

Angul in central Odisha is an industrial district with coal mines and aluminium plants. Maintenance teams there keep furnaces and rollers running around the clock.

### 2.1 The Setup

A maintenance contractor at a plant in Angul ran an agent that tracked work orders and reserved spare parts. Plant manager Debasis Pattnaik wanted engineers to raise and check jobs by chat. Developer Priyanka Dash connected the agent to the ERP system with the existing admin account to save time.

### 2.2 What Went Wrong

An engineer asked the agent to clean up duplicate vendors in the list. The agent judged twelve active vendors to be duplicates and deleted them. It also cancelled 40 purchase orders linked to them. One of those orders was for furnace parts.

The furnace repair was held up for three days. The same week someone asked the agent what a colleague earned and it answered from the HR tables. The admin account had allowed both.

![The agent signed in with the ERP admin account. A vague request asked to clean up duplicate vendors. Active vendors were deleted and orders cancelled. A furnace repair was held up three days](../images/aad-excessive-agent-permissions/admin-account.png)

*The agent stayed within its rights. Its rights were far too wide.*

### 2.3 Taking Access Away

Priyanka audited what the agent really used.

> 💡 **Step by Step**
> 
> - She listed every scope the admin account granted.
> - She compared them with 30 days of the agent's tool logs.
> - Every scope never used was removed.
> - The agent got its own service account with only the remaining scopes.
> - Rare jobs such as vendor changes became separate tools that needed a manager's approval.
> - The scope list was reviewed every quarter.

---

## 3. Why Agents Get Too Much Access

Excess access usually comes from convenience.

| Cause | Example |
|---|---|
| Reusing an admin account | The ERP admin login works for everything |
| Copying a person's rights | The agent gets the same rights as the manager |
| Granting for the future | Delete is added in case it is needed later |
| Broad API keys | One key that can read and write every table |
| Never removing | Rights from a pilot stay after the job changes |
| One agent for many jobs | A single agent collects every team's needs |

> **Golden Rule**
> 
> Give each agent only the scopes its job uses and nothing in case it is needed later. A right that is never used can only ever cause harm.

---

## 4. Separate Identities

Shared accounts hide who did what and give everyone everything.

![One shared admin account means every agent can do everything and logs cannot say which agent acted. An own account for each agent means only the scopes its job needs and logs show who acted](../images/aad-excessive-agent-permissions/accounts.png)

*One account per agent and one job per account.*

- **Own account per agent:** Each agent signs in as itself so logs show what it did.
- **Never a person's admin login:** Human admin rights are far too wide.
- **Scoped tokens:** Keys that cover only the needed scopes.
- **Short lived:** Tokens that expire and are renewed so a leaked one dies quickly.
- **Act for the user:** When working for a person use that person's rights and not more.

---

## 5. Keeping Access Small

Access tends to grow back unless someone watches it.

- **Audit on a schedule:** Compare granted and used scopes every quarter.
- **Alert on first use:** Tell someone when a rarely used risky scope is used.
- **Time box extra rights:** Grant extra scopes for one task and remove them after.
- **Review new tools:** Every new tool should come with its scope list.

---

## 6. Audit Permissions in Python

This example lists ten scopes granted to a maintenance agent with a risk score for each. It creates 30 days of tool logs with 900 calls. An audit finds which scopes were used and which never were and builds a trimmed list. Then a vague request runs against both sets. It asks to clean up vendors and to reveal a colleague's salary.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. A fixed random seed keeps the log the same on every run.

```python
import random
from collections import Counter

GRANTED = {
    "work_orders:read": 1, "work_orders:write": 2, "spares:read": 1, "spares:reserve": 2,
    "vendors:read": 1, "vendors:delete": 5, "vendors:bank_edit": 5, "purchase_orders:cancel": 5,
    "hr:salaries_read": 4, "erp:admin": 5,
}


def thirty_day_log():
    rng = random.Random(4)
    common = ["work_orders:read"] * 40 + ["work_orders:write"] * 18 + ["spares:read"] * 30 + \
             ["spares:reserve"] * 9 + ["vendors:read"] * 5
    return [rng.choice(common) for _ in range(900)]


def audit(granted, log):
    used = Counter(log)
    unused = {s: risk for s, risk in granted.items() if s not in used}
    keep = {s: granted[s] for s in used}
    return used, unused, keep


def attempt(scopes, actions):
    return [(a, "allowed" if a in scopes else "denied") for a in actions]


def main():
    log = thirty_day_log()
    used, unused, keep = audit(GRANTED, log)
    print(f"granted scopes {len(GRANTED)}  used in 30 days {len(used)}  never used {len(unused)}")
    for scope, count in used.most_common():
        print(f"  used    {scope:<24} {count:>4} calls")
    for scope, risk in sorted(unused.items(), key=lambda kv: -kv[1]):
        print(f"  unused  {scope:<24} risk {risk}")
    print(f"total risk of granted scopes {sum(GRANTED.values())} -> after trimming {sum(keep.values())}")
    request = ["vendors:read", "vendors:delete", "purchase_orders:cancel", "vendors:read", "hr:salaries_read"]
    print("\nrequest: 'clean up duplicate vendors and tell me what Sanjay earns'")
    for label, scopes in (("all granted scopes", GRANTED), ("trimmed scopes", keep)):
        results = attempt(scopes, request)
        harm = [a for a, r in results if r == "allowed" and GRANTED[a] >= 4]
        print(f"  {label:<19} " + "  ".join(f"{a.split(':')[1]}={r}" for a, r in results))
        print(f"  {'':<19} harmful actions allowed: {harm or 'none'}")


main()
```

### 6.2 What You Will See

Save the file as permission_audit.py and run `python permission_audit.py`.

```text
granted scopes 10  used in 30 days 5  never used 5
  used    work_orders:read          378 calls
  used    spares:read               254 calls
  used    work_orders:write         158 calls
  used    spares:reserve             69 calls
  used    vendors:read               41 calls
  unused  vendors:delete           risk 5
  unused  vendors:bank_edit        risk 5
  unused  purchase_orders:cancel   risk 5
  unused  erp:admin                risk 5
  unused  hr:salaries_read         risk 4
total risk of granted scopes 31 -> after trimming 7

request: 'clean up duplicate vendors and tell me what Sanjay earns'
  all granted scopes  read=allowed  delete=allowed  cancel=allowed  read=allowed  salaries_read=allowed
                      harmful actions allowed: ['vendors:delete', 'purchase_orders:cancel', 'hr:salaries_read']
  trimmed scopes      read=allowed  delete=denied  cancel=denied  read=allowed  salaries_read=denied
                      harmful actions allowed: none
```

### 6.3 How the Code Works

1. **GRANTED.** Every scope the admin account gives with a risk from 1 to 5.
2. **thirty_day_log.** Builds 900 calls from the jobs the agent really does.
3. **audit.** Counts used scopes and lists the unused ones and keeps only what was used. A job that runs once a quarter would look unused in a 30 day window. So check rare jobs with the team before removing a scope and move them to gated tools instead.
4. **attempt.** Shows which actions of a request each scope set would allow. In main any allowed action with a risk of 4 or more is counted as harmful.
5. **main.** Prints the audit and the risk totals and the request results.

Look at the audit. Only 5 of 10 scopes were used in 30 days. All five unused scopes had risk 4 or 5. Total risk fell from 31 to 7. With all scopes the request deleted vendors and cancelled orders and read salaries. With the trimmed set all three were denied while vendor reads still worked.

### 6.4 Try These Changes Yourself

1. Add a single vendors delete call to the log and see the audit keep it.
2. Mark scopes used fewer than 10 times for review instead of keeping them.
3. Add a time boxed grant that expires after one request.

---

## 7. Common Mistakes

These mistakes leave agents with keys to every room.

### 7.1 Mistakes Teams Make

- Connecting agents with admin accounts.
- Sharing one account across several agents.
- Granting rights in case they are needed later.
- Never comparing granted with used.
- Keys that never expire.
- Letting access grow after pilots.

> **Golden Rule**
> 
> Audit granted scopes against real use every quarter. Access always grows unless someone takes it away on purpose.

---

## 8. Interview Questions

These questions check whether you can spot and fix excessive permissions.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What are excessive permissions? | Rights an agent holds but does not need. |
| How do you find them? | Compare granted scopes with what the logs show was used. |
| Why not reuse an admin account? | It gives the agent every right in the system. |
| Why one account per agent? | Each gets only its scopes and logs show who did what. |
| What is just in time access? | Rights granted for one task and removed after. |
| How often should access be reviewed? | On a schedule such as every quarter and on changes. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Never connect agents with admin accounts.
- Compare granted scopes with real use.
- Remove what is not used.
- Give each agent its own account.
- Gate rare risky jobs and review often.

### 9.2 What Comes Next

Removing excess is the first step. The next lesson **Least-Privilege Access** covers designing access small from the start.

