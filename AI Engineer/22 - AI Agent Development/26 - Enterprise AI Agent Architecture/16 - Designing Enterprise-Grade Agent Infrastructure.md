# Designing Enterprise-Grade Agent Infrastructure

*AI Engineer › AI Agent Development › Enterprise AI Agent Architecture* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-designing-enterprise-grade-agent-infrastructure

Each lesson in this module solved one enterprise problem. Real organisations face them all at once. Many teams build agents for many customers on shared servers. Some actions are dangerous and some data must stay hidden. Regulators want proof and finance wants a budget. **Enterprise grade agent infrastructure** joins the pieces into one path that every request follows. The agent must be live in the registry and the caller must have a valid identity. The tenant and role decide which tools and data are reachable. Policy decides the action and high risk actions wait for another person. The gateway charges the tenant budget. Every result lands in a hash linked audit log and in shared metrics. Teams build on this base and do not rebuild it.

![Requests pass the registry and identity. Then tenant and role and policy checks run. High risk actions need approval. The gateway applies budgets. Audit and observability record every result](../images/aad-designing-enterprise-grade-agent-infrastructure/overview.png)

*One path for every agent request.*

This lesson joins the module into one design. It covers the layers and the order of checks and how to roll the platform out. A Python example then sends eight requests from two mining companies through a small platform.

---

## 1. Understanding Enterprise Infrastructure

These words describe the whole platform rather than one part of it.

- **Enterprise grade:** Safe and auditable and affordable for many teams and customers.
- **Request path:** The fixed order of checks every agent request passes.
- **Control plane:** Identity and policy and roles and registries.
- **Data plane:** Model calls and tool calls and document search.
- **Oversight layer:** Audit and approvals and cost and observability.
- **Paved road:** The supported way to build that makes the safe path the easy one.

> 💡 **Think of It Like This**
> 
> Think of the main gate of an iron ore mine near Chaibasa. Every truck is checked against the permit list. The driver shows an ID and the load slip names the company. Blasting orders need the site head's signature.
> 
> The weighbridge charges the company account. Every movement is written in the gate register and shown on the control room screen.
> 
> **The permit list is the registry. The ID and company slip are identity and tenant. The signature is approval and the weighbridge is the gateway.**

---

## 2. A Real Story: The Patchwork Platform

Chaibasa is the headquarters of West Singhbhum district in Jharkhand. The district holds some of India's largest iron ore mines.

### 2.1 The Setup

A mining services group in Chaibasa ran agents for planning and dispatch and safety for several mining companies. Each mine site built its own agents. Group CTO Anita Purty wanted one shared base. Platform lead Raju Tiu was given six months.

### 2.2 What Went Wrong

Agents used shared logins and data from different client companies sat in the same tables. An operator's agent called the halt blasting tool after a misread sensor alert and nobody had to approve it. A full shift was lost. That same month one client saw another client's ore output in a report.

![Each mine built its own agents. There were shared logins and no tenant walls. Blasting was halted by one unchecked call. A shift was lost and customer data leaked](../images/aad-designing-enterprise-grade-agent-infrastructure/patchwork.png)

*Pieces without a whole.*

### 2.3 One Request Path

Raju designed one path for every request.

> 💡 **Step by Step**
> 
> - Only agents marked live in the registry could run.
> - Each request carried a signed identity naming the user and company.
> - Roles decided tools and the tenant decided data.
> - High risk tools like halt blasting waited for a second person.
> - The gateway charged each company's budget.
> - Every result was written to an audit log and to shared metrics.

---

## 3. The Layers

The platform has four groups of services.

![Enterprise agent infrastructure rests on control with identity and policy and roles and on data with tenants and knowledge access and on work with gateway tools and workflows and on oversight with audit and cost and approvals](../images/aad-designing-enterprise-grade-agent-infrastructure/stack.png)

*Four groups that every team shares.*

| Group | Services | Lessons |
|---|---|---|
| Control | Identity and policy and roles and registries | Authentication and Policy and Roles and Registries |
| Data | Tenant walls and document access | Multi-Tenant Isolation and Knowledge Access |
| Work | Model gateway and tool registry and workflows | Gateway and Tools and Orchestration |
| Oversight | Audit and approvals and telemetry and budgets | Audit and Approvals and Observability and Governance |

> **Golden Rule**
> 
> Put every check on one request path that no agent can skip. A check that lives in some agents and not others protects nobody.

---

## 4. Order of Checks

Cheap and certain checks go first.

1. **Registry:** Is this agent live.
2. **Identity:** Who is the user and which tenant.
3. **Role and policy:** May this user use this tool on this data.
4. **Approval:** Does a second person need to agree.
5. **Budget:** Can the tenant pay for it.
6. **Record:** Write the result to audit and metrics whatever it was.

---

## 5. Rolling Out the Platform

A platform succeeds when teams want to use it.

- **Start with pain:** The gateway and identity first.
- **Offer a template agent:** New agents start on the platform.
- **Move old agents in steps:** Highest risk first.
- **Publish numbers:** Agents on the platform and incidents and spend.
- **Keep it fast:** Checks should add milliseconds and not seconds.

### 5.1 Building Blocks in Practice

Most layers do not need custom code. Well known standards and open source tools cover them and the platform team mainly joins them up.

| Layer | Common Choice |
|---|---|
| Identity | OAuth 2.0 and OpenID Connect tokens from the company identity provider, with short lived tokens for agents acting for a user |
| Policy | A policy engine such as Open Policy Agent or Cedar so rules live in one place and can be tested |
| Tools | Tools exposed as MCP servers or internal APIs and listed in the tool registry with an owner and risk level |
| Model gateway | An AI gateway proxy with per tenant keys and budgets and fallbacks |
| Tenant data | A tenant id column or a separate schema per tenant with row level security in the database |
| Observability | OpenTelemetry traces and a shared collector |
| Audit | An append only store such as object storage with write once retention |

Choosing standard pieces matters for two reasons. New teams already know them, which speeds up adoption. Auditors and security teams also trust them more than a home grown check.

---

## 6. An Enterprise Platform in Python

This example builds one request path with a registry and identity and tenant data. Role checks and approvals and a tenant budget follow. A chained audit trail and counters close it. Two mining companies send eight requests. Each company reads only its own output. An operator cannot schedule trucks and an unknown token is refused. A retired agent is blocked. Halting blasting waits for approval and then runs once the site head approves. A large call is stopped by the company budget.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Company names and figures are made up.

```python
import hashlib
from collections import Counter

REGISTRY = {"ore-planner": "live", "safety-bot": "live", "old-dispatch": "retired"}
SESSIONS = {"tok-1": ("minekart", "anita.purty", "planner"),
            "tok-2": ("minekart", "raju.tiu", "operator"),
            "tok-3": ("lohaexport", "meera.gope", "planner")}
TOOLS = {"read_output": "low", "schedule_trucks": "medium", "halt_blasting": "high"}
ROLE_TOOLS = {"planner": {"read_output", "schedule_trucks", "halt_blasting"}, "operator": {"read_output"}}
DATA = {"minekart": {"output": "4200 tonnes"}, "lohaexport": {"output": "1800 tonnes"}}
BUDGET = {"minekart": 40.0, "lohaexport": 10.0}


class Platform:
    def __init__(self):
        self.spent = Counter()
        self.audit = []
        self.last = "0" * 8
        self.metrics = Counter()

    def record(self, tenant, user, agent, tool, result):
        line = f"{self.last}|{tenant}|{user}|{agent}|{tool}|{result}"
        self.last = hashlib.sha256(line.encode()).hexdigest()[:8]
        self.audit.append((tenant, user, agent, tool, result, self.last))
        self.metrics[result.split(":")[0]] += 1
        return result

    def handle(self, token, agent, tool, tokens, approved_by=None):
        if REGISTRY.get(agent) != "live":
            return self.record("-", "-", agent, tool, "blocked: agent not live in registry")
        if token not in SESSIONS:
            return self.record("-", "-", agent, tool, "blocked: no valid identity")
        tenant, user, role = SESSIONS[token]
        if tool not in ROLE_TOOLS[role]:
            return self.record(tenant, user, agent, tool, f"blocked: role {role} lacks {tool}")
        if TOOLS[tool] == "high" and approved_by in (None, user):
            return self.record(tenant, user, agent, tool, "held: needs approval by another person")
        cost = tokens / 1000 * 1.5
        if self.spent[tenant] + cost > BUDGET[tenant]:
            return self.record(tenant, user, agent, tool, "blocked: call would exceed tenant budget")
        self.spent[tenant] += cost
        detail = DATA[tenant]["output"] if tool == "read_output" else "done"
        return self.record(tenant, user, agent, tool, f"ok: {detail} for {tenant}")


def main():
    p = Platform()
    calls = [
        ("tok-1", "ore-planner", "read_output", 1200, None),
        ("tok-3", "ore-planner", "read_output", 1200, None),
        ("tok-2", "ore-planner", "schedule_trucks", 900, None),
        ("tok-9", "ore-planner", "read_output", 500, None),
        ("tok-1", "old-dispatch", "schedule_trucks", 800, None),
        ("tok-1", "safety-bot", "halt_blasting", 600, None),
        ("tok-1", "safety-bot", "halt_blasting", 600, "site.head"),
        ("tok-3", "ore-planner", "schedule_trucks", 6000, None),
    ]
    for token, agent, tool, tokens, approver in calls:
        print(f"  {token} {agent:<12} {tool:<15} {p.handle(token, agent, tool, tokens, approver)}")
    print()
    print("Platform view")
    print("  results     ", dict(p.metrics))
    print("  spend       ", {t: round(v, 2) for t, v in p.spent.items()})
    print("  audit rows  ", len(p.audit), " last hash", p.last)


main()
```

### 6.2 What You Will See

Save the file as enterprise_platform.py and run `python enterprise_platform.py`.

```text
  tok-1 ore-planner  read_output     ok: 4200 tonnes for minekart
  tok-3 ore-planner  read_output     ok: 1800 tonnes for lohaexport
  tok-2 ore-planner  schedule_trucks blocked: role operator lacks schedule_trucks
  tok-9 ore-planner  read_output     blocked: no valid identity
  tok-1 old-dispatch schedule_trucks blocked: agent not live in registry
  tok-1 safety-bot   halt_blasting   held: needs approval by another person
  tok-1 safety-bot   halt_blasting   ok: done for minekart
  tok-3 ore-planner  schedule_trucks blocked: call would exceed tenant budget

Platform view
  results      {'ok': 3, 'blocked': 4, 'held': 1}
  spend        {'minekart': 2.7, 'lohaexport': 1.8}
  audit rows   8  last hash 94d73f19
```

### 6.3 How the Code Works

1. **REGISTRY and SESSIONS.** Live agents and signed sessions with tenant and role.
2. **ROLE_TOOLS and TOOLS.** Which roles may use which tools and each tool's risk.
3. **Platform.handle.** Runs the checks in a fixed order and stops at the first failure.
4. **record.** Chains each result into the audit trail and counts it.
5. **spent.** Tracks each tenant's model spend against its budget.

Look at the results. Each company saw only its own tonnes. Four requests were blocked at four different layers. The first halt blasting call was held and the second ran only with the site head's approval. The platform view shows results and spend per company and the last audit hash from one place. The approval here is only a name passed in by the caller. A real approval service checks that the approver is signed in and holds the right role. It also binds the approval to the exact tool call so a signature for one blast halt cannot be reused for another.

### 6.4 Try These Changes Yourself

1. Add a policy rule that blocks truck scheduling at night.
2. Give lohaexport a larger budget and rerun the last call.
3. Add a workflow step that runs read_output and then schedule_trucks.

---

## 7. Common Mistakes

These mistakes keep a platform from being enterprise grade.

### 7.1 Mistakes Teams Make

- Checks spread across agents instead of one path.
- Identity added without tenant walls.
- High risk tools with no second person.
- Audit and metrics only for successful calls.
- Budgets per company left for later.
- A platform so slow or strict that teams avoid it.

> **Golden Rule**
> 
> Record blocked and held requests as well as successful ones. Refusals reveal attacks and broken agents early.

---

## 8. Interview Questions

These questions check whether you can design enterprise agent infrastructure.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What makes agent infrastructure enterprise grade? | Safe and auditable and affordable for many teams and customers. |
| Name the four groups of services. | Control and data and work and oversight. |
| Why one request path? | So no agent can skip a check. |
| Which checks go first? | Cheap and certain ones like registry and identity. |
| What must be recorded? | Every result including blocks and holds. |
| How do platforms win adoption? | By solving real pain and staying fast. |

---

## 9. Quick Revision

Here is the lesson and the module in brief.

### 9.1 Points to Remember From This Lesson

- One request path for every agent.
- Registry and identity come first.
- Tenant walls and roles and policy on every call.
- Approvals for high risk and budgets per tenant.
- Audit and metrics for every result.

### 9.2 Enterprise AI Agent Architecture on One Page

| Lesson | Key Idea |
|---|---|
| Designing an Enterprise Agent Platform | Shared layers so teams stop rebuilding plumbing |
| Centralized Agent Registry | One list of agents with owners and status |
| Tool Registry Architecture | Tools published once with versions and risk |
| Model Gateway | One door for model calls with fallbacks and quotas |
| Centralized Authentication | One sign in and narrow delegated tokens |
| Policy Enforcement | Check everywhere and decide in one engine |
| Multi-Tenant Isolation | Tenant id from the session on every query |
| Role-Based Tool Permissions | Roles give tools and limits checked twice |
| Knowledge Access Control | Filter documents before ranking |
| Audit and Compliance | Append only records with who and why |
| Agent Lifecycle Management | Stages with gates and a ready rollback |
| Workflow Orchestration | One orchestrator with step owners and timeouts |
| Human Approval Services | Routed approvals bound to the exact payload |
| Centralized Observability | One schema and collector for all teams |
| Governance and Cost Controls | Use case review and budget ladders |
| Designing Enterprise-Grade Agent Infrastructure | All layers on one request path |

### 9.3 What Comes Next

Next comes **Specialized AI Agent Applications**. It starts with **Research Agents** where agents search and read and report on a topic.

