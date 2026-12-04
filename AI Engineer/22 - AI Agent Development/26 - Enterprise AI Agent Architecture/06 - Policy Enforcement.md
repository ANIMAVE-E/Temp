# Policy Enforcement

*AI Engineer › AI Agent Development › Enterprise AI Agent Architecture* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-policy-enforcement-m26

Every organisation has rules about who may do what. Doctors may read reports. Patients may read only their own. Bills above a limit need a second person. In early agent setups these rules live inside each agent as prompt text or if statements. When a rule changes someone must update every agent and one is always missed. **Central policy enforcement** splits the work in two. Enforcement points sit at the gateway and in front of each tool and stop each request to ask a question. One policy engine answers with allow or deny or needs approval and names the rule that decided. Rules are kept as versioned data owned by the compliance team. New rules can be tested in shadow mode against real past requests before they go live.

![An agent wants to act. An enforcement point at the gateway or tool stops the request. The central policy engine decides. The answer is allow or deny or ask approval. The decision is logged with the rule id](../images/aad-policy-enforcement-m26/overview.png)

*Rules live in one place and apply everywhere.*

This lesson covers enforcement points and the decision engine and how policies are written and changed. A Python example then runs hospital agent requests through two versions of a rule book.

---

## 1. Understanding Policy Enforcement

These words describe rules applied from one place.

- **Policy:** A rule that says whether an action is allowed under some conditions.
- **Policy engine:** The service that takes a request and returns a decision.
- **Enforcement point:** The place that stops a request and asks the engine.
- **Deny by default:** Anything no rule allows is refused.
- **Policy version:** A numbered set of rules that can be rolled back.
- **Shadow mode:** Running new rules beside old ones and only reporting differences.

> 💡 **Think of It Like This**
> 
> Think of a hospital in Jaunpur with one rules book kept at the medical records office. Ward clerks and lab staff and billing staff all phone the records office before releasing any report.
> 
> When the rules change only the records book is updated. Every clerk gets the new answer on the next call.
> 
> **The records office is the policy engine. Each clerk phoning in is an enforcement point. The rules book with its edition number is the versioned policy.**

---

## 2. A Real Story: The Missed Agent

Jaunpur is a district in eastern Uttar Pradesh on the Gomti river. It is known for its old bridge and mosques and for perfume and radishes.

### 2.1 The Setup

A private hospital group in Jaunpur ran six agents for wards and patients and the lab and billing. Each agent had its own rules written into its prompt and code. Medical superintendent Dr Abha Srivastava owned patient privacy. Developer Faisal Siddiqui maintained the agents.

### 2.2 What Went Wrong

A new state order said lab reports must go only to the patient and not to relatives unless the patient agreed in writing. Faisal updated five agents. The lab agent was missed because its rule sat in a helper file.

For three weeks the lab agent sent reports to relatives who asked on WhatsApp. One family learned of a diagnosis before the patient did. The hospital faced a complaint and an inquiry.

![A new rule on sharing reports came. Rules were copied into six agents. The lab agent was missed. Reports were sent to relatives](../images/aad-policy-enforcement-m26/missed.png)

*Copied rules drift apart.*

### 2.3 One Policy Engine

Faisal moved the rules out of the agents.

> 💡 **Step by Step**
> 
> - Every report and bill action went through an enforcement point.
> - One policy engine held rules as data with ids.
> - Anything no rule allowed was denied.
> - Large bill edits returned needs approval.
> - The new rule on relatives was run in shadow mode first.
> - Every decision was logged with the rule that made it.

---

## 3. Points and Engine

Splitting where rules are checked from where they are decided is the key idea.

![Agents and tools pass through enforcement points to one decision engine. The compliance team keeps a versioned policy set that feeds the same engine](../images/aad-policy-enforcement-m26/split.png)

*Check everywhere and decide in one place.*

| Part | Job | Owner |
|---|---|---|
| Enforcement point | Stop the request and ask | Platform team |
| Policy engine | Match rules and decide | Platform team |
| Policy set | Hold the rules | Compliance team |
| Decision log | Record what was decided | Audit team |

Security standards call the engine a **policy decision point** or PDP and each checkpoint a **policy enforcement point** or PEP. You rarely need to build the engine yourself. Open Policy Agent is a widely used open source engine where rules are written in a language called Rego. Cedar is an open source policy language from AWS and it powers Amazon Verified Permissions. Both take a request as structured data and return a decision so the same rules can guard a gateway and a tool server and a database proxy.

> **Golden Rule**
> 
> Deny anything no rule allows. A missing rule should block an action and not quietly let it through.

---

## 4. Writing Policies

Policies work best as clear data and not as prose.

- **Give each rule an id:** So logs can say which rule decided.
- **Match on attributes:** Role and action and owner and amount and channel.
- **Order matters:** In a first match engine like the one below put specific denials before broad allows. Some engines such as Cedar skip ordering and let any forbid rule win over every permit.
- **Three results:** Allow and deny and needs approval.
- **Keep prompts out of it:** Prompts can be talked around while the engine cannot.

---

## 5. Changing Policies Safely

A rule change can block real work or open a gap.

| Step | Why |
|---|---|
| Write the change as a new version | Old version can be restored |
| Run it in shadow mode | See which real decisions would change |
| Review the differences | Catch blocks nobody expected |
| Switch on | Every point gets it at once |
| Watch denials | Spot work that is now stuck |

---

## 6. A Policy Engine in Python

This example keeps rules as a list of dictionaries with ids and effects. Eight requests from four hospital agents are decided under version one. A patient asking for someone else's report hits the default deny. A large bill edit needs approval. Version two adds a rule that blocks sending reports to relatives. It is run in shadow mode over the same requests to show which decisions would change.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
POLICY_V1 = [
    {"id": "P1", "effect": "allow", "action": "read_report", "role": "doctor"},
    {"id": "P2", "effect": "allow", "action": "read_report", "role": "patient", "own_record": True},
    {"id": "P3", "effect": "allow", "action": "send_report", "channel": "whatsapp"},
    {"id": "P4", "effect": "approval", "action": "edit_bill", "min_amount": 10000},
    {"id": "P5", "effect": "allow", "action": "edit_bill", "role": "billing"},
]

POLICY_V2 = [
    {"id": "P1", "effect": "allow", "action": "read_report", "role": "doctor"},
    {"id": "P2", "effect": "allow", "action": "read_report", "role": "patient", "own_record": True},
    {"id": "P6", "effect": "deny", "action": "send_report", "relative": True},
    {"id": "P3", "effect": "allow", "action": "send_report", "channel": "whatsapp", "own_record": True},
    {"id": "P4", "effect": "approval", "action": "edit_bill", "min_amount": 10000},
    {"id": "P5", "effect": "allow", "action": "edit_bill", "role": "billing"},
]


def matches(rule, req):
    for key, want in rule.items():
        if key in ("id", "effect"):
            continue
        if key == "min_amount":
            if req.get("amount", 0) < want:
                return False
        elif req.get(key) != want:
            return False
    return True


def decide(policy, req):
    for rule in policy:
        if matches(rule, req):
            return rule["effect"], rule["id"]
    return "deny", "default"


def describe(req):
    text = req["action"]
    if req.get("relative"):
        text += " to relative"
    if req.get("own_record") is False:
        text += " of another"
    if "amount" in req:
        text += f" Rs {req['amount']}"
    return text


REQUESTS = [
    {"agent": "ward-bot", "action": "read_report", "role": "doctor"},
    {"agent": "patient-bot", "action": "read_report", "role": "patient", "own_record": True},
    {"agent": "patient-bot", "action": "read_report", "role": "patient", "own_record": False},
    {"agent": "patient-bot", "action": "send_report", "channel": "whatsapp", "own_record": True},
    {"agent": "lab-bot", "action": "send_report", "channel": "whatsapp", "relative": True},
    {"agent": "billing-bot", "action": "edit_bill", "role": "billing", "amount": 2500},
    {"agent": "billing-bot", "action": "edit_bill", "role": "billing", "amount": 42000},
    {"agent": "billing-bot", "action": "delete_bill", "role": "billing"},
]


def main():
    print("Live decisions with policy v1")
    log = []
    for req in REQUESTS:
        effect, rule = decide(POLICY_V1, req)
        log.append((req, effect, rule))
        what = describe(req)
        print(f"  {req['agent']:<12} {what:<25} {effect:<8} by {rule}")
    print()
    print("Shadow test of policy v2 on the same requests")
    changed = 0
    for req, old_effect, _ in log:
        new_effect, rule = decide(POLICY_V2, req)
        if new_effect != old_effect:
            changed += 1
            what = describe(req)
            print(f"  {req['agent']:<12} {what:<25} {old_effect} -> {new_effect} by {rule}")
    print(f"  {changed} of {len(log)} decisions would change")


main()
```

### 6.2 What You Will See

Save the file as policy_engine.py and run `python policy_engine.py`.

```text
Live decisions with policy v1
  ward-bot     read_report               allow    by P1
  patient-bot  read_report               allow    by P2
  patient-bot  read_report of another    deny     by default
  patient-bot  send_report               allow    by P3
  lab-bot      send_report to relative   allow    by P3
  billing-bot  edit_bill Rs 2500         allow    by P5
  billing-bot  edit_bill Rs 42000        approval by P4
  billing-bot  delete_bill               deny     by default

Shadow test of policy v2 on the same requests
  lab-bot      send_report to relative   allow -> deny by P6
  1 of 8 decisions would change
```

### 6.3 How the Code Works

1. **POLICY_V1 and POLICY_V2.** Ordered rules with an id and an effect and conditions.
2. **matches.** Checks every condition of a rule against the request.
3. **decide.** Returns the first matching rule or a default deny.
4. **describe.** Prints a short label for each request.
5. **main.** Logs live decisions and then compares them with version two.

Look at the live decisions. The lab agent sending a report to a relative was allowed by rule P3. A patient asking for another person's report and an unknown delete action were denied because no rule allowed them. In the shadow test only one decision changed. The relative case moved from allow to deny by the new rule P6. Nothing else was blocked by surprise so version two was safe to switch on.

### 6.4 Try These Changes Yourself

1. Allow relatives when the patient has given consent.
2. Remove the own_record condition from P3 in version two and then move P6 below P3. The relative request is allowed again because the first matching rule wins.
3. Count decisions by rule id for a day of requests.

---

## 7. Common Mistakes

These mistakes let rules drift or block work without warning.

### 7.1 Mistakes Teams Make

- Rules written into each agent's prompt.
- Allowing anything that no rule mentions.
- Rules with no ids so logs cannot explain decisions.
- Switching on new rules without a shadow run.
- Enforcement at the chat window but not at the tool.
- No way to return needs approval.

> **Golden Rule**
> 
> Run every policy change in shadow mode first. Seeing which real decisions would flip is the cheapest way to avoid both leaks and blocked work.

---

## 8. Interview Questions

These questions check whether you understand central policy enforcement.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a policy engine? | A service that turns a request into a decision. |
| What is an enforcement point? | The place that stops a request and asks the engine. |
| Why deny by default? | So a missing rule blocks instead of allowing. |
| What three results can a decision have? | Allow and deny and needs approval. |
| What is shadow mode? | Running new rules beside old ones and reporting differences. |
| Why not put rules in prompts? | Prompts can be tricked and copies drift. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Check at every point and decide in one engine.
- Keep rules as versioned data with ids.
- Refuse what no rule permits.
- Support needs approval.
- Test changes in shadow mode.

### 9.2 What Comes Next

Many customers may share one platform. The next lesson **Multi-Tenant Isolation** covers keeping each customer's data and agents apart.

