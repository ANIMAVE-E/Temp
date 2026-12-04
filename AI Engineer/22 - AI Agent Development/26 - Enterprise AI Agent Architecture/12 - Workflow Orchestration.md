# Workflow Orchestration

*AI Engineer › AI Agent Development › Enterprise AI Agent Architecture* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-workflow-orchestration

Real business processes cross many teams. Paying a cane farmer at a sugar mill needs registration and the weighbridge and quality and accounts and the bank. When each team builds its own agent the agents start calling each other through private links. Each one assumes the next will do its part. When one call fails quietly the case just stops and nobody notices until the farmer complains. **Enterprise workflow orchestration** puts one orchestrator in charge of the whole process. The workflow is written as versioned data that lists each step and its owner and its kind. A step may be handled by an agent or a plain service or a person. The orchestrator stores the state of all cases. It sends alerts to the owner of any step that passes its timeout. A board shows where every case stands.

![The workflow is defined as versioned data. The orchestrator runs each case to the end. Steps are handled by agents and services and people. Timeouts alert step owners. A board shows every case](../images/aad-workflow-orchestration/overview.png)

*One conductor for many teams.*

This lesson covers how a central orchestrator differs from agents calling each other. It also covers step owners and timeouts and the case board. A Python example then runs cane payments for four farmers through six steps.

---

## 1. Understanding Enterprise Orchestration

These words describe running cross team processes in one place.

- **Workflow definition:** The list of steps and rules for a process kept as data.
- **Workflow instance:** One case running through the workflow such as one farmer's payment.
- **Orchestrator:** The service that moves each instance from step to step.
- **Step owner:** The team or person responsible when a step gets stuck.
- **Step timeout:** How long a step may wait before its owner is alerted.
- **Case board:** A view of how many cases sit at each step.

> 💡 **Think of It Like This**
> 
> Think of the cane yard at a sugar mill in Bettiah. A supervisor holds a board with every farmer's slip and the desk it is waiting at. Weighing and quality and accounts each own one desk.
> 
> If a slip waits too long at one desk the supervisor walks over to that desk's head. Large payments wait at the accounts head's desk for a signature.
> 
> **The supervisor is the orchestrator. Each slip is an instance. The desk heads are step owners and the board is the case board.**

---

## 2. A Real Story: Payments Gone Quiet

Bettiah is the headquarters of West Champaran district in Bihar. Sugarcane is the main cash crop and several sugar mills run in the area.

### 2.1 The Setup

A sugar mill near Bettiah paid farmers for cane through four agents. Registration checked the farmer and the yard agent matched weighbridge slips. Quality worked out deductions and accounts paid the bank. Each agent called the next one directly. Mill manager Satyendra Mishra wanted payments within two days. Developer Rubi Khatoon had built the accounts agent.

### 2.2 What Went Wrong

During peak crushing season the weighbridge service went down for some hours. The yard agent's calls failed and it did not retry or tell anyone. Cases simply stopped moving.

No team saw the whole picture. Six hundred farmers waited more than two weeks and protested at the mill gate.

![Four team agents called each other. A weighbridge call failed silently. Nobody saw stuck cases. Cane payments were late for 600 farmers](../images/aad-workflow-orchestration/webhooks.png)

*Everyone owned a part and nobody owned the whole.*

### 2.3 One Orchestrator

Rubi moved the process into a central orchestrator.

> 💡 **Step by Step**
> 
> - The payment process became a versioned workflow with six steps.
> - Each step named its kind and its owner and its timeout.
> - The orchestrator stored every farmer's case and its current step.
> - Payments above Rs 1 lakh waited for the accounts head.
> - A step past its timeout alerted its owner once.
> - A board showed how many cases sat at each step.

---

## 3. The Workflow as Data

Writing the process down makes it visible and changeable.

![Verify farmer then match weighbridge slip then quality deduction then approve large payment then pay to bank then send SMS](../images/aad-workflow-orchestration/steps.png)

*Six steps owned by five teams.*

| Step | Kind | Owner | Timeout |
|---|---|---|---|
| Verify farmer | Agent | Registration team | 2 hours |
| Match weighbridge slip | Service | Yard team | 4 hours |
| Quality deduction | Agent | Quality team | 4 hours |
| Approve large payment | Person | Accounts head | 24 hours |
| Pay to bank | Service | Accounts team | 6 hours |
| Send SMS | Service | IT team | 1 hour |

> **Golden Rule**
> 
> Give every step a named owner and a timeout. A step with neither can hold a case forever without anyone being told.

---

## 4. Central Orchestrator or Agents Calling Agents

Both styles exist. Enterprises usually need the first for important processes.

| Point | Agents Call Each Other | Central Orchestrator |
|---|---|---|
| Where state lives | Spread across agents | One durable store |
| Seeing all cases | Hard | One board |
| Stuck cases | Found by complaints | Found by timeouts |
| Changing the process | Edit many agents | Publish a new workflow version |
| Human steps | Ad hoc | Built in with timeouts |

In production the orchestrator itself must survive crashes and restarts. That is why teams use a durable workflow engine rather than a loop in memory. Temporal and AWS Step Functions and Camunda store every case and every step result so a case resumes where it stopped after a failure. They also give each step a retry policy with backoff. LangGraph offers a smaller version of the same idea for agent graphs through checkpointers that save state after each node. Pick the engine your company already runs and keep the agents as steps inside it.

---

## 5. Running Workflows Well

A few habits keep orchestration useful.

- **Version workflows:** Running cases finish on their version while new cases use the new one.
- **Use agents where judgement helps:** Plain services are cheaper for fixed steps.
- **Alert once and then escalate:** Avoid floods of repeated alerts.
- **Watch the board:** A pile at one step points to its owner.
- **Record each step:** The audit trail comes from the orchestrator.

---

## 6. Orchestration in Python

This example defines a six step cane payment workflow. Four farmers arrive at different hours. The weighbridge service is down from hour 3 to hour 11 for two of them. One payment is above Rs 1 lakh and the accounts head signs only at hour 30. The orchestrator moves cases and alerts owners when a step passes its timeout. A board prints how many cases sit at each step at chosen hours.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Hours are simulated so the run is instant.

```python
from collections import Counter

WORKFLOW = {
    "name": "cane-payment",
    "version": 3,
    "steps": [
        {"name": "verify farmer", "kind": "agent", "owner": "registration team", "timeout_h": 2},
        {"name": "match weighbridge slip", "kind": "service", "owner": "yard team", "timeout_h": 4},
        {"name": "quality deduction", "kind": "agent", "owner": "quality team", "timeout_h": 4},
        {"name": "approve large payment", "kind": "human", "owner": "accounts head", "timeout_h": 24, "only_if": "large"},
        {"name": "pay to bank", "kind": "service", "owner": "accounts team", "timeout_h": 6},
        {"name": "send SMS", "kind": "service", "owner": "it team", "timeout_h": 1},
    ],
}

FARMERS = {
    "F-11": {"amount": 42000, "arrives": 2},
    "F-12": {"amount": 186000, "arrives": 2},
    "F-13": {"amount": 51000, "arrives": 4},
    "F-14": {"amount": 39000, "arrives": 6},
}

DOWN = {"match weighbridge slip": range(3, 12)}
HUMAN_DELAY = {"F-12": 30}


def works(step, hour, farmer):
    if step["name"] in DOWN and hour in DOWN[step["name"]] and farmer in ("F-13", "F-14"):
        return False
    if step["kind"] == "human":
        return hour >= HUMAN_DELAY.get(farmer, 1)
    return True


class Orchestrator:
    def __init__(self, workflow):
        self.wf = workflow
        self.inst = {}
        self.alerts = []

    def start(self, farmer, hour):
        self.inst[farmer] = {"step": 0, "since": hour, "done": False, "escalated": False}

    def applies(self, step, farmer):
        if step.get("only_if") == "large":
            return FARMERS[farmer]["amount"] > 100000
        return True

    def tick(self, hour):
        for farmer, s in self.inst.items():
            while not s["done"]:
                step = self.wf["steps"][s["step"]]
                if not self.applies(step, farmer):
                    s["step"] += 1
                elif works(step, hour, farmer):
                    s["step"] += 1
                    s["since"] = hour
                    s["escalated"] = False
                else:
                    waited = hour - s["since"]
                    if waited >= step["timeout_h"] and not s["escalated"]:
                        s["escalated"] = True
                        self.alerts.append(f"hour {hour:>2}: {farmer} stuck at {step['name']} for {waited} h -> {step['owner']}")
                    break
                if s["step"] == len(self.wf["steps"]):
                    s["done"] = True
                    s["finished"] = hour

    def board(self, hour):
        where = Counter("finished" if s["done"] else self.wf["steps"][s["step"]]["name"] for s in self.inst.values())
        return f"hour {hour:>2}: " + "  ".join(f"{k} {v}" for k, v in sorted(where.items()))


def main():
    orch = Orchestrator(WORKFLOW)
    print(f"Workflow {WORKFLOW['name']} v{WORKFLOW['version']} with {len(WORKFLOW['steps'])} steps")
    for hour in range(2, 36):
        for farmer, info in FARMERS.items():
            if info["arrives"] == hour:
                orch.start(farmer, hour)
        orch.tick(hour)
        if hour in (2, 8, 14, 26, 35):
            print("  " + orch.board(hour))
    print()
    print("Alerts sent to step owners")
    for a in orch.alerts:
        print("  " + a)
    print()
    for farmer, s in orch.inst.items():
        print(f"  {farmer} Rs {FARMERS[farmer]['amount']:>6} paid at hour {s.get('finished', '-')}")


main()
```

### 6.2 What You Will See

Save the file as workflow_orchestration.py and run `python workflow_orchestration.py`.

```text
Workflow cane-payment v3 with 6 steps
  hour  2: approve large payment 1  finished 1
  hour  8: approve large payment 1  finished 1  match weighbridge slip 2
  hour 14: approve large payment 1  finished 3
  hour 26: approve large payment 1  finished 3
  hour 35: finished 4

Alerts sent to step owners
  hour  8: F-13 stuck at match weighbridge slip for 4 h -> yard team
  hour 10: F-14 stuck at match weighbridge slip for 4 h -> yard team
  hour 26: F-12 stuck at approve large payment for 24 h -> accounts head

  F-11 Rs  42000 paid at hour 2
  F-12 Rs 186000 paid at hour 30
  F-13 Rs  51000 paid at hour 12
  F-14 Rs  39000 paid at hour 12
```

### 6.3 How the Code Works

1. **WORKFLOW.** The versioned list of steps with kind and owner and timeout.
2. **works.** Decides whether a step succeeds at a given hour.
3. **Orchestrator.tick.** Moves each case as far as it can and alerts owners on timeouts.
4. **applies.** Skips the approval step for small payments.
5. **board.** Counts cases at each step or finished.

Look at hour 8. Two cases sat at the weighbridge step and the yard team was alerted at hours 8 and 10. When the service came back both cases finished at hour 12. The large payment waited at approval and its owner was alerted at hour 26. It finished at hour 30 after the signature. The orchestrator retried the weighbridge step on every tick. Nobody had to restart those two cases by hand once the service was back.

### 6.4 Try These Changes Yourself

1. Escalate to the mill manager if a step waits twice its timeout.
2. Add a version 4 with an extra step and keep old cases on version 3.
3. Print the average hours from arrival to payment.

---

## 7. Common Mistakes

These mistakes let cases stall between teams.

### 7.1 Mistakes Teams Make

- Agents passing work along with no central state.
- Steps without owners or timeouts.
- Changing a running workflow in place.
- Using an agent for steps that need no judgement.
- Alerting on every tick instead of once.
- No board so piles go unseen.

> **Golden Rule**
> 
> Keep the state of every case in the orchestrator. If the state is spread across agents no one can say where a case is stuck.

---

## 8. Interview Questions

These questions check whether you understand enterprise workflow orchestration.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does an orchestrator do? | Moves each case through the workflow steps. |
| What is a step owner? | The team alerted when a step is stuck. |
| Why keep workflows as data? | They are visible and can be versioned. |
| What kinds of steps exist? | Agents and services and people. |
| How are stuck cases found? | Timeouts per step. |
| What happens to running cases on a new version? | They finish on their old version. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- One orchestrator for cross team processes.
- Workflows as versioned data.
- Owners and timeouts on every step.
- A board of all cases.
- Agents only where judgement helps.

### 9.2 What Comes Next

People appear as steps in many workflows. The next lesson **Human Approval Services** covers a shared service for asking people to approve agent actions.

