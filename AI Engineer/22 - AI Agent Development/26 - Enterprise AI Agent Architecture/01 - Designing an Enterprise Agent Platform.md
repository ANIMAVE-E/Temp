# Designing an Enterprise Agent Platform

*AI Engineer › AI Agent Development › Enterprise AI Agent Architecture* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-designing-an-enterprise-agent-platform

In a small company one team builds one agent. In a large organisation many teams build agents at the same time. Each team picks its own model provider and stores its own keys. Each writes its own connection to the payment system and the customer database. Some teams keep logs and some do not. Soon nobody knows how many agents exist or what they can touch or what they cost. **An enterprise agent platform** is a shared base that every team builds on. Identity and policy are checked in one place. Agents and tools are listed in registries. Every model call goes through one gateway. Every action is logged and audited the same way. Teams still own their agents but they stop rebuilding the same plumbing.

![A request from any team passes an identity check and then policy and the tool registry. The model gateway makes the call. Audit and observability record it](../images/aad-designing-an-enterprise-agent-platform/overview.png)

*Every agent walks through the same doors.*

This lesson covers the layers of such a platform and how to split work between the platform team and product teams. It also covers how to roll a platform out. A Python example then compares five teams building alone with the same teams on one shared platform.

---

## 1. Understanding Agent Platforms

These words come up when an organisation plans shared agent infrastructure.

- **Agent platform:** Shared services that every agent in an organisation uses.
- **Platform team:** The team that builds and runs the shared services.
- **Product team:** A team that builds an agent for its own users on the platform.
- **Control plane:** The parts that decide who may do what such as identity and policy.
- **Data plane:** The parts that carry real work such as model calls and tool calls.
- **Paved road:** The easy supported way to build that most teams follow.

> 💡 **Think of It Like This**
> 
> Think of a dairy federation in Hajipur with many collection centres. Each centre once bought its own testing machine and kept its own cash book. Audits took months and every centre did things a little differently.
> 
> Then the federation set up one central lab and one accounts office and one gate pass system. Centres still collect milk their own way but they all use the shared lab and accounts.
> 
> **The shared lab and accounts office form the platform. Each centre is a product team. The gate pass system is the identity check.**

---

## 2. A Real Story: Five Agents and Five Keys

Hajipur is the headquarters of Vaishali district in Bihar across the Ganga from Patna. It is known for bananas and a large dairy network.

### 2.1 The Setup

A farmers federation in Hajipur ran milk procurement and banana exports and cattle feed sales and vet visits and an HR helpdesk. Each unit built its own agent in the same year. Managing director Ramashray Prasad liked the speed. Technology head Kumari Nidhi Sinha worried that nobody saw the whole picture.

### 2.2 What Went Wrong

Five teams held five model keys. The payments connector was written three times in three ways. Only two of the agents kept logs. One key was pasted in a shared sheet and was used by an outsider for a week.

When the auditor asked which agent had paid a farmer twice nobody could answer. The teams spent a month building the missing records by hand.

![Five teams built five agents. There were five model keys and copied tools. Only two teams kept logs. A key leaked and there was no audit trail](../images/aad-designing-an-enterprise-agent-platform/scattered.png)

*Speed without shared ground.*

### 2.3 One Shared Platform

Nidhi formed a small platform team.

> 💡 **Step by Step**
> 
> - Staff signed in through the federation login and not through each agent.
> - Every tool was written once and listed in a tool registry.
> - Model keys moved into one gateway that teams called instead.
> - Rules about which role could use which tool lived in one policy service.
> - Every request was written to one audit log.
> - Each team got a monthly model budget.

---

## 3. Layers of the Platform

Each layer solves a problem that every team would otherwise solve alone.

![The shared agent platform rests on identity and policy and agent and tool registries and a model gateway and audit and observability](../images/aad-designing-an-enterprise-agent-platform/layers.png)

*Four layers shared by every team.*

| Layer | What It Gives Every Team |
|---|---|
| Identity | One login and a known user on every request |
| Policy | One place to say who may use which tool |
| Agent registry | A list of every agent with an owner |
| Tool registry | Tools written once and reused |
| Model gateway | Keys and limits and provider choice in one place |
| Audit and observability | The same logs and traces and costs for all agents |

The layers fall into the two planes defined in section 1. Identity and policy and the two registries form the control plane. They decide who may run which agent with which tool and they change through reviews and admin screens. The model gateway and the tool connectors form the data plane. Every model call and tool call passes through them while users wait.

This split guides how each part is built. The data plane needs low latency and high availability because a gateway outage stops every agent in the organisation at once. Run it as several copies in more than one zone and keep the policy answers it needs in a short lived cache. The control plane can be slower but every change to it must be reviewed and logged. Many platforms also expose shared tools through one standard interface such as MCP servers. Then agents built with different frameworks call the payments tool the same way.

> **Golden Rule**
> 
> Build the platform around problems teams already feel. A platform that only adds forms and waiting will be bypassed.

---

## 4. Who Owns What

A clear split stops both gaps and turf fights.

| Platform Team Owns | Product Teams Own |
|---|---|
| Login and policy engine | Which roles their agent serves |
| Gateway and model contracts | Prompts and model choice within the list |
| Shared tool connectors | Agent logic and workflows |
| Audit store and dashboards | Their own quality checks |
| Budgets and limits | Staying within their budget |

---

## 5. Rolling Out a Platform

Platforms win by being useful early.

- **Start with the gateway:** It removes scattered keys at once.
- **Add identity and audit next:** They answer the hardest questions from auditors.
- **Move shared tools in one by one:** Begin with the most copied one.
- **Offer a template agent:** New teams start on the paved road.
- **Measure adoption:** Count agents and calls going through the platform.

---

## 6. A Shared Platform in Python

This example first counts what five teams create when each builds alone. That means model keys and tool connectors and audit logs. It then sends four requests through a small platform. Each request passes identity and the tool registry and policy and the gateway with a team budget. Every request lands in one audit list.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The price per thousand tokens is a made up figure.

```python
TEAMS = {
    "milk procurement": {"tools": ["payments", "farmer db", "sms"], "logs": False},
    "banana exports": {"tools": ["payments", "shipping", "sms"], "logs": True},
    "feed sales": {"tools": ["payments", "farmer db", "stock"], "logs": False},
    "vet visits": {"tools": ["farmer db", "sms", "calendar"], "logs": False},
    "hr helpdesk": {"tools": ["staff db", "calendar"], "logs": True},
}


def separate_builds():
    keys = len(TEAMS)
    integrations = sum(len(t["tools"]) for t in TEAMS.values())
    unique_tools = len({tool for t in TEAMS.values() for tool in t["tools"]})
    audited = sum(t["logs"] for t in TEAMS.values())
    print("Each team builds alone")
    print(f"  model keys held by teams     {keys}")
    print(f"  tool integrations written    {integrations} for {unique_tools} real tools")
    print(f"  teams with audit logs        {audited} of {len(TEAMS)}")
    print(f"  places a policy must change  {len(TEAMS)}")


class Platform:
    def __init__(self):
        self.users = {"rakesh": {"team": "milk procurement", "role": "officer"},
                      "intern1": {"team": "hr helpdesk", "role": "intern"}}
        self.tools = {tool for t in TEAMS.values() for tool in t["tools"]}
        self.allowed = {"officer": {"payments", "farmer db", "sms"}, "intern": {"calendar"}}
        self.spend = {}
        self.budget = {"milk procurement": 50.0, "hr helpdesk": 5.0}
        self.audit = []

    def handle(self, user, tool, tokens):
        steps = []
        who = self.users.get(user)
        if not who:
            return self.finish(user, tool, ["identity: unknown user"], "blocked")
        steps.append(f"identity: {user} in {who['team']}")
        if tool not in self.tools:
            return self.finish(user, tool, steps + ["tool registry: no such tool"], "blocked")
        steps.append(f"tool registry: {tool} found")
        if tool not in self.allowed[who["role"]]:
            return self.finish(user, tool, steps + [f"policy: {who['role']} may not use {tool}"], "blocked")
        steps.append(f"policy: {who['role']} may use {tool}")
        cost = tokens / 1000 * 1.5
        team = who["team"]
        if self.spend.get(team, 0) + cost > self.budget[team]:
            return self.finish(user, tool, steps + ["gateway: team budget used up"], "blocked")
        self.spend[team] = self.spend.get(team, 0) + cost
        steps.append(f"gateway: model call Rs {cost:.2f} charged to {team}")
        return self.finish(user, tool, steps, "done")

    def finish(self, user, tool, steps, result):
        self.audit.append((user, tool, result))
        print(f"  {user} -> {tool}: {result}")
        for s in steps:
            print(f"      {s}")
        return result


def main():
    separate_builds()
    print()
    print("One shared platform")
    p = Platform()
    p.handle("rakesh", "payments", 2400)
    p.handle("intern1", "payments", 900)
    p.handle("intern1", "calendar", 4000)
    p.handle("guest", "sms", 500)
    print()
    print(f"  model keys held by teams     0 (one gateway)")
    print(f"  tool integrations written    {len(p.tools)} for {len(p.tools)} real tools")
    print(f"  audit records                {len(p.audit)} for {len(p.audit)} requests")
    print(f"  places a policy must change  1")


main()
```

### 6.2 What You Will See

Save the file as agent_platform.py and run `python agent_platform.py`.

```text
Each team builds alone
  model keys held by teams     5
  tool integrations written    14 for 7 real tools
  teams with audit logs        2 of 5
  places a policy must change  5

One shared platform
  rakesh -> payments: done
      identity: rakesh in milk procurement
      tool registry: payments found
      policy: officer may use payments
      gateway: model call Rs 3.60 charged to milk procurement
  intern1 -> payments: blocked
      identity: intern1 in hr helpdesk
      tool registry: payments found
      policy: intern may not use payments
  intern1 -> calendar: blocked
      identity: intern1 in hr helpdesk
      tool registry: calendar found
      policy: intern may use calendar
      gateway: team budget used up
  guest -> sms: blocked
      identity: unknown user

  model keys held by teams     0 (one gateway)
  tool integrations written    7 for 7 real tools
  audit records                4 for 4 requests
  places a policy must change  1
```

### 6.3 How the Code Works

1. **TEAMS.** Five units with the tools each one needs and whether it keeps logs.
2. **separate_builds.** Counts keys and connectors and logs when teams work alone.
3. **Platform.handle.** Runs identity and registry and policy and gateway checks in order.
4. **budget.** Stops a team once its model spend would pass its limit.
5. **finish.** Writes every request to the audit list whatever the result.

Look at the first part. Five teams wrote fourteen connectors for seven real tools and only two kept logs. On the platform the officer's payment request passed every layer. The intern was stopped by policy for payments and by the budget for a large calendar call. An unknown user never got past identity. All four requests were audited.

### 6.4 Try These Changes Yourself

1. Add a sixth team and count the connectors in both setups.
2. Raise the HR budget and run the calendar request again.
3. Print the audit list as a table at the end.

---

## 7. Common Mistakes

These mistakes turn a platform into a burden or leave it half done.

### 7.1 Mistakes Teams Make

- Letting every team hold its own model keys.
- Building the platform before any team needs it.
- A platform so strict that teams work around it.
- No owner for shared tool connectors.
- Audit added only after an incident.
- No budget per team so costs surprise everyone.

> **Golden Rule**
> 
> Keep model keys only in the gateway. A key in a team's code or sheet is the fastest way to lose money and trust.

---

## 8. Interview Questions

These questions check whether you can design an enterprise agent platform.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is an agent platform? | Shared services that every agent in an organisation uses. |
| Name four platform layers. | Identity and policy and registries and a model gateway. |
| What is the difference between the control plane and the data plane? | The control plane decides who may do what. The data plane carries the live model and tool calls. |
| Why must the gateway be highly available? | Every agent depends on it so its outage stops all of them. |
| What does the platform team own? | Shared services like login and gateway and audit. |
| What do product teams own? | Their agent logic and prompts and quality. |
| What should come first? | Usually the model gateway. |
| Why do platforms get bypassed? | They add friction without solving real problems. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Many teams need shared agent plumbing.
- Identity and policy and registries and gateway and audit are the core.
- Control plane decides and data plane carries live calls.
- Split ownership clearly.
- Start with what hurts most.
- Keep keys in one place.

### 9.2 What Comes Next

A platform first needs to know which agents exist. The next lesson **Centralized Agent Registry** covers keeping one list of every agent with its owner and purpose.

