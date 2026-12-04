# Centralized Agent Registry

*AI Engineer › AI Agent Development › Enterprise AI Agent Architecture* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-centralized-agent-registry

Agents are easy to start and easy to forget. A team builds one for a project and moves on. The agent keeps running with an old prompt and old data access. Another team builds a second agent for the same job without knowing about the first. When something goes wrong nobody can say which agent did it or who owns it. **A centralized agent registry** is one list of every agent in the organisation. Each entry names the owner and the purpose and the model and the tools and the data the agent can reach. It also records a status such as draft or live or retired and the date of the last review. The model gateway serves only agents that are listed and live. The registry makes forgotten agents visible and lets them be switched off.

![A new agent is built and registered with an owner and purpose. The gateway allows only listed agents. Regular health and review checks run. The agent is retired when no longer needed](../images/aad-centralized-agent-registry/overview.png)

*No listing no service.*

This lesson covers what an entry should hold and how the registry ties into the gateway. It also covers the life of an entry from draft to retired. A Python example then registers agents for a district office and finds a forgotten one.

---

## 1. Understanding the Agent Registry

These words describe keeping track of agents across an organisation.

- **Agent registry:** The single list of all agents and their details.
- **Registry entry:** One record describing one agent.
- **Owner:** The named person responsible for an agent.
- **Shadow agent:** An agent running without being registered.
- **Orphan agent:** A listed agent whose owner has left.
- **Review date:** When someone last checked that the entry is still correct.

> 💡 **Think of It Like This**
> 
> Think of the vehicle register at a district office in Munger. Every government jeep has a number and a department and a driver in charge and a date of last service.
> 
> A jeep not in the register cannot get fuel from the office pump. When a jeep is too old it is marked condemned and its fuel card stops working.
> 
> **The vehicle register is the agent registry. The fuel pump is the gateway. Marking a jeep condemned is retiring an agent.**

---

## 2. A Real Story: The Forgotten Bot

Munger is a district in Bihar on the south bank of the Ganga. It is known for its old fort and for the railway workshop at nearby Jamalpur.

### 2.1 The Setup

The district office in Munger had several chat agents for citizen services. One answered pension status and another answered ration card status. A third answered common pension questions and had been built a year earlier. District IT manager Anil Kumar wanted all of them to give correct answers. Each department had built its own agent and nobody kept a list.

### 2.2 What Went Wrong

The state changed the pension rules in April. Staff updated the new pension agent. Yet the old question bot was not because its builder Manoj Singh had moved to another district. It kept telling people the old rules.

Dozens of pensioners came to the office with the wrong papers. Staff took a week to find which bot was giving the old answers.

![An old pension bot was still running. Its owner had moved to another job. It gave last year's pension rules. Pensioners queued at the office](../images/aad-centralized-agent-registry/forgotten.png)

*Nobody knew it was still live.*

### 2.3 One List for All Agents

Anil set up a registry for the district.

> 💡 **Step by Step**
> 
> - Every agent got an entry with an id and owner and purpose.
> - Entries listed the model and the tools and data each agent used.
> - Entries without an owner were refused.
> - The model gateway served only agents marked live.
> - A monthly check flagged owners who had left and entries not reviewed for six months.
> - The forgotten bot was retired the same day.

---

## 3. What an Entry Holds

A good entry answers who and what and with which access.

![A registry entry holds an agent id and purpose and owner and team and model and tools used and status and last review date](../images/aad-centralized-agent-registry/entry.png)

*Enough to find and judge any agent.*

| Field | Example |
|---|---|
| agent_id | pension-help |
| owner | anil.kumar |
| purpose | Answer pension status |
| model | model-b |
| tools | pension db |
| status | live |
| reviewed | 2026-09-01 |

> **Golden Rule**
> 
> Never accept an entry without a named owner. An agent with no owner is an agent nobody will fix.

---

## 4. Life of an Entry

Each status has clear rules.

| Status | Meaning | Gateway |
|---|---|---|
| Draft | Being built and tested | Test models only |
| Live | Serving real users | Full access |
| Paused | Stopped for a problem | Blocked |
| Retired | No longer needed | Blocked and kept for audit |

---

## 5. Keeping the Registry Honest

A registry is only useful if it matches reality.

- **Gate the gateway:** Unlisted agents get no model calls.
- **Sync with staff records:** Flag owners who leave.
- **Review on a schedule:** Every six months at least.
- **Search by tool and data:** Know every agent that touches a system.
- **Hunt shadow agents:** Look for model traffic that no entry explains.

Gating the gateway only works if the gateway can trust the agent id it sees. If any program can send a header that says pension-help then a shadow agent can borrow that name. So the registry issues each live agent its own credential such as a client id and secret or a short lived token from the company identity provider. The gateway reads the agent id from that credential and never from a value the caller types. Retiring an entry also revokes its credential so the agent is cut off even if someone forgets to stop its server.

Registries also help agents find each other. The open A2A protocol describes an agent with an agent card. This is a JSON document that lists the agent name and its skills and its endpoint and how to sign in. An enterprise registry can store these cards next to the owner and review fields. Other agents then search the registry for a skill instead of hard coding addresses.

---

## 6. An Agent Registry in Python

This example registers four agents for a district office. One is refused because it has no owner. The registry then lists every agent using the pension database. A health check flags the question bot because its owner left and it has not been reviewed in nearly a year. After it is retired the gateway blocks it along with any unlisted agent.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The staff list and dates are fixed.

```python
from dataclasses import dataclass, field
from datetime import date

TODAY = date(2026, 11, 27)
STAFF = {"anil.kumar", "sushma.devi", "rajeev.ranjan"}
REQUIRED = ("agent_id", "owner", "purpose", "model", "tools")


@dataclass
class Agent:
    agent_id: str
    owner: str
    purpose: str
    model: str
    tools: list = field(default_factory=list)
    status: str = "live"
    reviewed: date = TODAY


class Registry:
    def __init__(self):
        self.agents = {}

    def register(self, **data):
        missing = [k for k in REQUIRED if not data.get(k)]
        if missing:
            print(f"  rejected {data.get('agent_id', '?')}: missing {', '.join(missing)}")
            return
        self.agents[data["agent_id"]] = Agent(**data)
        print(f"  registered {data['agent_id']} owned by {data['owner']}")

    def allow_call(self, agent_id):
        a = self.agents.get(agent_id)
        if a is None:
            return "blocked: not in registry"
        if a.status != "live":
            return f"blocked: status {a.status}"
        return "allowed"

    def using_tool(self, tool):
        return [a.agent_id for a in self.agents.values() if tool in a.tools and a.status == "live"]

    def problems(self):
        out = []
        for a in self.agents.values():
            if a.status != "live":
                continue
            if a.owner not in STAFF:
                out.append(f"{a.agent_id}: owner {a.owner} has left")
            age = (TODAY - a.reviewed).days
            if age > 180:
                out.append(f"{a.agent_id}: not reviewed for {age} days")
        return out


def main():
    r = Registry()
    print("Registering agents")
    r.register(agent_id="pension-help", owner="anil.kumar", purpose="answer pension status",
               model="model-b", tools=["pension db"], reviewed=date(2026, 9, 1))
    r.register(agent_id="pension-faq-old", owner="manoj.singh", purpose="old pension FAQ",
               model="model-a", tools=["pension db"], reviewed=date(2025, 12, 10))
    r.register(agent_id="ration-card", owner="sushma.devi", purpose="ration card status",
               model="model-b", tools=["ration db", "sms"])
    r.register(agent_id="land-records", owner="", purpose="land record copies",
               model="model-b", tools=["land db"])
    print()
    print("Who uses the pension db?", r.using_tool("pension db"))
    print()
    print("Health check")
    for line in r.problems():
        print("  " + line)
    print()
    r.agents["pension-faq-old"].status = "retired"
    print("After retiring pension-faq-old")
    for agent_id in ("pension-help", "pension-faq-old", "land-records", "shadow-bot"):
        print(f"  gateway call from {agent_id:<16} {r.allow_call(agent_id)}")
    print("  pension db users now", r.using_tool("pension db"))


main()
```

### 6.2 What You Will See

Save the file as agent_registry.py and run `python agent_registry.py`.

```text
Registering agents
  registered pension-help owned by anil.kumar
  registered pension-faq-old owned by manoj.singh
  registered ration-card owned by sushma.devi
  rejected land-records: missing owner

Who uses the pension db? ['pension-help', 'pension-faq-old']

Health check
  pension-faq-old: owner manoj.singh has left
  pension-faq-old: not reviewed for 352 days

After retiring pension-faq-old
  gateway call from pension-help     allowed
  gateway call from pension-faq-old  blocked: status retired
  gateway call from land-records     blocked: not in registry
  gateway call from shadow-bot       blocked: not in registry
  pension db users now ['pension-help']
```

### 6.3 How the Code Works

1. **Agent.** A dataclass holding one entry with status and review date.
2. **Registry.register.** Refuses entries that miss a required field.
3. **Registry.allow_call.** The gateway check that serves only live listed agents.
4. **Registry.using_tool.** Finds every live agent that uses a given tool.
5. **Registry.problems.** Flags owners who left and entries past six months.

Look at the health check. The old pension bot showed up twice for a missing owner and a review 352 days old. Before it was retired two agents used the pension database. After that only one did. The land records agent with no owner and a shadow bot were both blocked at the gateway.

### 6.4 Try These Changes Yourself

1. Add a paused status and make the gateway block it with a reason.
2. List all agents grouped by owner.
3. Flag any two live agents with the same purpose.

---

## 7. Common Mistakes

These mistakes let the registry drift away from what is really running.

### 7.1 Mistakes Teams Make

- A registry that nothing checks against.
- Entries with a team name but no person.
- No retired status so old agents are deleted and their history lost.
- Never reviewing entries after launch.
- Not recording which data each agent can reach.
- Ignoring model traffic from unknown agents.
- Trusting an agent id sent in a plain header instead of a credential issued per agent.

> **Golden Rule**
> 
> Connect the registry to the gateway. If an unlisted agent can still call models the registry is only a wish list.

---

## 8. Interview Questions

These questions check whether you understand agent registries.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is an agent registry? | One list of every agent with owner and access. |
| What is a shadow agent? | An agent running without a registry entry. |
| What is an orphan agent? | A listed agent whose owner has left. |
| How is the registry enforced? | The gateway serves only live listed agents. |
| How does the gateway know which agent is calling? | Each live agent has its own credential issued from the registry. |
| What is an A2A agent card? | A JSON description of an agent with its skills and endpoint that a registry can store. |
| Why keep retired entries? | For audit and history. |
| Name four entry fields. | Owner and purpose and tools and status. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- List every agent in one place.
- Require a named owner.
- Record model and tools and data.
- Gate the gateway on the registry.
- Give each agent its own credential and revoke it on retirement.
- Review and retire on a schedule.

### 9.2 What Comes Next

Agents share tools as well. The next lesson **Tool Registry Architecture** covers listing tools once so every agent can find and use them safely.

