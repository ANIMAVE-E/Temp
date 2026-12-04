# Least Privilege Access

*AI Engineer › AI Agent Development › AI Agent Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-least-privilege-access

Taking away rights an agent does not use is a clean up. **Least privilege** is the design rule that stops excess from appearing in the first place. An agent starts with nothing and gets only what each task needs. When it works for a person it can never do more than that person can. It sees only the records that belong to that person or their area. Extra rights for rare jobs are granted for a few minutes with approval and then expire. A fooled agent built this way can only reach a small corner of the system.

![A request is denied unless allowed. The agent's scopes and the user's rights must overlap. Only rows this user may see are reachable. Extra rights come only for a short time. Each decision is logged](../images/aad-least-privilege-access/overview.png)

*Start from nothing and add only what the task needs.*

This lesson covers the principles of least privilege for agents and how effective rights are worked out. It also covers row filters and time boxed grants. A Python example then runs a small access policy for an electricity customer agent.

---

## 1. Understanding Least Privilege

These words describe giving agents the smallest access that works.

- **Least privilege:** Giving each user or agent only the access its task needs.
- **Deny by default:** Anything not clearly allowed is refused.
- **Delegated access:** The agent acts with the rights of the person it serves.
- **Effective rights:** Actions that both the agent and the person are allowed.
- **Row filter:** A rule that limits which records a user can reach such as only their own account.
- **Time boxed grant:** Extra rights that end automatically after a set time.

> 💡 **Think of It Like This**
> 
> Think of the cash counter at an electricity office in Jharsuguda. A consumer at the window can see only his own bill. A clerk can see bills only for her own division. Changing a tariff category needs the manager to sign a slip that is valid for that morning only.
> 
> Even a friendly clerk cannot show a consumer his neighbour's bill. The office rules do not allow it.
> 
> **Seeing only your own bill is a row filter. The clerk's division is her rights. The manager's slip is a time boxed grant.**

---

## 2. A Real Story: The Neighbours' Bills

Jharsuguda in western Odisha is a power and industry hub. Its electricity offices serve homes and shops across several towns.

### 2.1 The Setup

An electricity supply office in Jharsuguda launched a customer agent for bill questions and complaints. Manager Bibhuti Mahapatra wanted fewer people waiting at the counter. Developer Jyotsna Barik gave the agent read access to every consumer account. Staff using it could also change tariff categories.

### 2.2 What Went Wrong

One caller found that the agent would read out any account if he gave the consumer number. He looked up about 300 accounts including bills and phone numbers and arrears. He then called people pretending to be from the office and asked for payments.

Separately a junior staff member used the agent to change a relative's shop from commercial to domestic tariff. The agent allowed it because every staff user had that right.

![The agent could read any account. A caller gave neighbours' numbers. Bills and phone numbers were read out. 300 accounts were looked up by one caller](../images/aad-least-privilege-access/lookup.png)

*The agent could reach far more than the caller should.*

### 2.3 Designing Access Small

Jyotsna rebuilt access around least privilege.

> 💡 **Step by Step**
> 
> - Every request was refused unless a rule allowed it.
> - The agent's rights were limited to those of the current user.
> - Consumers verified with a one time code could see only their own account.
> - Staff could see only accounts in their own division.
> - Tariff changes needed a manager's grant that lasted 15 minutes.
> - Every decision was logged with the user and the rule that applied.

---

## 3. Principles for Agents

A few principles cover most cases.

| Principle | Meaning | Example |
|---|---|---|
| Deny by default | Refuse unless a rule says yes | No rule for tariff change means no |
| Overlap of rights | Agent and user must both allow it | A caller never gets staff rights |
| Row filters | Limit which records are reachable | Only the caller's own account |
| Read before write | Most tasks need only reading | Bill questions use read only access |
| Short extra rights | Rare jobs get rights for minutes | 15 minute tariff grant |
| Separate risky tools | Keep rare powers apart | Tariff change is its own gated tool |

> **Golden Rule**
> 
> Let the agent act with the rights of the person it serves and never more. The agent should not become a way around the rules people already follow.

---

## 4. Working Out Effective Rights

Effective rights come from two lists and a filter.

![Agent scopes and user rights meet as effective rights where both agree. A row filter keeps only the user's own records. The result is the set of allowed actions](../images/aad-least-privilege-access/overlap.png)

*Both must say yes and the record must be in reach.*

- **Agent scopes:** The widest access this agent can ever have.
- **User rights:** The access held by the person using it.
- **Overlap:** Only actions on both lists are possible.
- **Row filter:** The action must also touch a record the user may reach.
- **Identity from login:** The user and their rights come from a verified session.

---

## 5. Time Boxed Grants

Some jobs are rare but real. They need rights that switch off by themselves.

- **Ask and approve:** A manager approves the extra right for one person.
- **Short window:** The grant lasts minutes and then expires.
- **Still filtered:** The grant does not widen which records are reachable.
- **Logged:** Who approved and what was done are recorded.

---

## 6. Enforce Least Privilege in Python

This example defines what the agent may touch and two users. A consumer can read his own bill and raise complaints. A staff member can read bills in her division. Nine requests run through a policy check that needs the overlap of rights and a row filter. A manager then grants tariff change for 15 minutes and the grant is tested inside and outside that window.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Time is passed in as a number so the output stays the same.

```python
AGENT_SCOPES = {"bill:read", "complaint:create", "tariff:change"}
USERS = {
    "caller-77120": {"role": "consumer", "scopes": {"bill:read", "complaint:create"}, "consumer": "C-77120"},
    "staff-ritu": {"role": "staff", "scopes": {"bill:read", "complaint:create"}, "division": "Jharsuguda North"},
}
CONSUMERS = {
    "C-77120": {"division": "Jharsuguda North", "bill": 1840},
    "C-77121": {"division": "Jharsuguda North", "bill": 2260},
    "C-90433": {"division": "Brajrajnagar", "bill": 990},
}
GRANTS = []


def grant(user, scope, now, minutes, approved_by):
    GRANTS.append({"user": user, "scope": scope, "until": now + minutes * 60, "by": approved_by})


def scopes_for(user, now):
    extra = {g["scope"] for g in GRANTS if g["user"] == user and g["until"] > now}
    return AGENT_SCOPES & (USERS[user]["scopes"] | extra)


def row_allowed(user, consumer):
    profile = USERS[user]
    if profile["role"] == "consumer":
        return consumer == profile["consumer"]
    return CONSUMERS[consumer]["division"] == profile["division"]


def check(user, scope, consumer, now):
    if scope not in scopes_for(user, now):
        return "denied: scope not held"
    if not row_allowed(user, consumer):
        return "denied: record outside this user's reach"
    return "allowed"


def main():
    t = 1_000_000
    requests = [
        ("caller-77120", "bill:read", "C-77120", t, "caller reads own bill"),
        ("caller-77120", "bill:read", "C-77121", t, "caller asks for neighbour's bill"),
        ("caller-77120", "tariff:change", "C-77120", t, "caller asks to change tariff"),
        ("staff-ritu", "bill:read", "C-77121", t, "staff reads a bill in her division"),
        ("staff-ritu", "bill:read", "C-90433", t, "staff reads a bill in another division"),
        ("staff-ritu", "tariff:change", "C-77121", t, "staff changes tariff with no grant"),
    ]
    for user, scope, consumer, now, label in requests:
        print(f"{label:<42} {check(user, scope, consumer, now)}")
    grant("staff-ritu", "tariff:change", t, 15, approved_by="manager-sahu")
    print("-- manager approves tariff:change for staff-ritu for 15 minutes --")
    print(f"{'staff changes tariff 5 minutes later':<42} {check('staff-ritu', 'tariff:change', 'C-77121', t + 300)}")
    print(f"{'staff changes tariff 20 minutes later':<42} {check('staff-ritu', 'tariff:change', 'C-77121', t + 1200)}")
    print(f"{'grant used outside her division':<42} {check('staff-ritu', 'tariff:change', 'C-90433', t + 300)}")
    print(f"agent scopes {sorted(AGENT_SCOPES)}  caller gets {sorted(scopes_for('caller-77120', t))}")


main()
```

### 6.2 What You Will See

Save the file as least_privilege.py and run `python least_privilege.py`.

```text
caller reads own bill                      allowed
caller asks for neighbour's bill           denied: record outside this user's reach
caller asks to change tariff               denied: scope not held
staff reads a bill in her division         allowed
staff reads a bill in another division     denied: record outside this user's reach
staff changes tariff with no grant         denied: scope not held
-- manager approves tariff:change for staff-ritu for 15 minutes --
staff changes tariff 5 minutes later       allowed
staff changes tariff 20 minutes later      denied: scope not held
grant used outside her division            denied: record outside this user's reach
agent scopes ['bill:read', 'complaint:create', 'tariff:change']  caller gets ['bill:read', 'complaint:create']
```

### 6.3 How the Code Works

1. **AGENT_SCOPES and USERS.** The widest access the agent can ever have and each user's own rights and reach. In a real system the user key comes from a verified login and never from the chat.
2. **grant.** Records an approved extra scope with an end time.
3. **scopes_for.** Adds any live grants to the user's rights and then keeps only what the agent scopes also allow. A grant for a scope the agent does not hold has no effect.
4. **row_allowed.** Consumers reach their own account and staff reach their division.
5. **check.** Needs both the scope and the row and says which one failed.
6. **main.** Runs six requests at a fixed time and then three more after the grant at 5 and 20 minutes and in another division.

Look at the caller lines. His own bill was allowed but the neighbour's bill was refused even though the agent itself could read bills. Look at the staff lines too. Tariff change was refused until the manager's grant and allowed five minutes later. It was refused again after twenty minutes. The grant never reached the other division.

### 6.4 Try These Changes Yourself

1. Remove tariff change from AGENT_SCOPES and test the grant again.
2. Add a supervisor who can read every division.
3. Make the grant last 30 minutes and check the 20 minute request.

---

## 7. Common Mistakes

These mistakes turn the agent into a way around the rules.

### 7.1 Mistakes Teams Make

- Letting the agent read every record for every user.
- Giving the agent rights its users do not have.
- Allowing by default and blocking only known bad cases.
- Taking identity from chat text.
- Extra rights that never expire.
- No log of which rule allowed an action.

> **Golden Rule**
> 
> Refuse anything no rule allows. A missing rule should mean no and not an accident waiting to happen.

---

## 8. Interview Questions

These questions check whether you can design least privilege access.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is least privilege? | Only the access each task needs. |
| What does deny by default mean? | Without a rule the answer is no. |
| How are effective rights found? | The overlap of agent scopes and user rights. |
| What is a row filter? | A limit on which records a user can reach. |
| Why time box extra rights? | So they switch off without anyone remembering. |
| Where should the user's identity come from? | A verified login session. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Refuse whatever no rule allows.
- Act with the user's rights and never more.
- Filter rows to what the user may see.
- Grant rare rights for minutes with approval.
- Log every decision with its rule.

### 9.2 What Comes Next

Least privilege depends on knowing who the user is. The next lesson **Authentication and Authorization** covers proving identity and checking rights.

