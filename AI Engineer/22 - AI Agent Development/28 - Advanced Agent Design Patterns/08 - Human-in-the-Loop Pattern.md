# Human-in-the-Loop Pattern

*AI Engineer › AI Agent Development › Advanced Agent Design Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-human-in-the-loop-pattern

The guardrails module showed how to ask people for approval before risky actions. As an architecture pattern human in the loop raises more questions. Where in the flow does the agent pause? Where is its state kept while a person decides? What happens if nobody answers? How do you stop people from being flooded with requests until they approve without reading? **The human in the loop pattern** answers these with a few parts. A risk rule sends only risky actions to people. The agent saves its pending state in durable storage and stops. A person sees a short summary and decides. The agent then resumes from the saved state. A timeout leads to a safe default such as hold and never to a silent approve.

![The agent plans an action. A risk rule decides. The agent pauses and saves pending state. A person approves or rejects. The agent resumes from saved state](../images/aad-human-in-the-loop-pattern/overview.png)

*Pause in the right place and resume safely.*

This lesson covers risk tiers and how pauses work. It also covers what reviewers should see and what to do on timeouts. A Python example then confirms tea orders with approve everything and with risk based approval across a restart.

---

## 1. Understanding the Pattern

These words describe an agent that waits for people.

- **Interrupt point:** A place in the flow where the agent may stop for a person.
- **Risk rule:** Code that decides whether an action needs a person.
- **Pending state:** Everything needed to continue after the decision.
- **Approval queue:** The list of actions waiting for people.
- **Safe default:** What happens if nobody answers in time.
- **Approval fatigue:** People approving without reading because there are too many requests.

> 💡 **Think of It Like This**
> 
> Think of the dispatch clerk at a tea estate in Palampur. Small orders from regular buyers she sends out herself. Big orders or orders from buyers she has never seen go into a tray on the manager's desk with a one line note.
> 
> If she goes home the tray stays there with the notes. If the manager has not signed by the next evening the order is held and not sent.
> 
> **The tray is the approval queue. The one line note is the summary. Holding unsigned orders is the safe fallback choice.**

---

## 2. A Real Story: Sixty Approvals a Day

Palampur is a town in Kangra district of Himachal Pradesh. It is known for its tea gardens under the Dhauladhar range.

### 2.1 The Setup

A tea cooperative in Palampur used an agent to confirm wholesale orders from buyers. Manager Sanjeev Katoch had to approve each order before dispatch. Developer Shivani Rana made the agent ask for approval on every order and wait in memory for the answer.

### 2.2 What Went Wrong

In the busy season the manager got about sixty requests a day. He began tapping approve on his phone without reading. An order from a new buyer with a fake address slipped through and the payment never came.

Twice the agent was restarted during an update and all pending approvals were lost. Buyers waited for orders that nobody remembered.

![Every order needed approval. The manager got sixty a day. He tapped approve without reading. A bad order to a new buyer slipped by](../images/aad-human-in-the-loop-pattern/flood.png)

*Too many requests made approval meaningless.*

### 2.3 Approvals Where They Matter

Shivani redesigned how the agent paused.

> 💡 **Step by Step**
> 
> - A risk rule sent only orders above Rs 50,000 or from new buyers to the manager.
> - Small orders from known buyers were confirmed automatically.
> - Pending orders were saved in the database with all details.
> - Each request showed the buyer and amount and the reason it needed review.
> - Unanswered requests were held after 24 hours.
> - After a restart the agent picked up every pending order.

---

## 3. Risk Tiers

Not every action deserves a person's time.

![Low risk actions such as a small order from a known buyer run automatically. High risk actions such as a large amount or a new buyer wait for a person](../images/aad-human-in-the-loop-pattern/tiers.png)

*Spend human attention only where it counts.*

| Tier | Example | Handling |
|---|---|---|
| Low | Small order known buyer | Run and log |
| Medium | Unusual but limited | Run and notify |
| High | Large amount or new party | Wait for approval |
| Blocked | Against policy | Refuse |

> **Golden Rule**
> 
> Ask people only about actions that truly need them. A flood of requests trains reviewers to approve without reading and that is worse than no review.

---

## 4. Pausing and Resuming

A pause must survive restarts and long waits.

- **Save before asking:** Write the pending state to durable storage first.
- **Stop the run:** Do not hold a process open waiting for a person.
- **Resume from state:** The decision starts a new step with the saved data.
- **Recheck on resume:** Prices or stock may have changed while waiting.
- **Use ids:** So a decision is applied once even if sent twice.

---

## 5. What Reviewers Should See

A good request takes seconds to judge.

| Show | Example |
|---|---|
| The action | Confirm order A4 |
| Key numbers | Rs 18,000 for 120 kg |
| Why it needs review | New buyer |
| What happens on no answer | Held after 24 hours |
| Simple choices | Approve or reject or ask |

---

## 6. Human in the Loop in Python

This example handles ten tea orders. The first design sends every order to the manager. The second uses a risk rule. Orders above Rs 50,000 or from new buyers wait and the rest are confirmed. Pending orders are saved as JSON and the agent then restarts. After the restart it reads the saved orders and applies the manager's decisions. One order gets no answer and is held.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. A JSON string stands in for the database.

```python
import json

ACTIONS = [
    ("A1", "Kangra Tea House", 12000, False),
    ("A2", "Delhi Leaf Traders", 85000, False),
    ("A3", "Shimla Cafe", 4000, False),
    ("A4", "New Buyer Ludhiana", 18000, True),
    ("A5", "Kangra Tea House", 9000, False),
    ("A6", "Mumbai Exports", 240000, False),
    ("A7", "Dharamshala Stores", 7000, False),
    ("A8", "New Buyer Jaipur", 6000, True),
    ("A9", "Shimla Cafe", 5000, False),
    ("A10", "Delhi Leaf Traders", 30000, False),
]
REVIEWER = {"A2": "approved", "A4": "rejected", "A6": "approved"}
LIMIT = 50000


def needs_human(amount, new_buyer):
    if amount > LIMIT:
        return f"amount above Rs {LIMIT}"
    if new_buyer:
        return "new buyer"
    return None


def approve_everything():
    return len(ACTIONS)


def run_agent(store):
    done = []
    for aid, buyer, amount, new in ACTIONS:
        reason = needs_human(amount, new)
        if reason:
            store[aid] = {"buyer": buyer, "amount": amount, "reason": reason, "status": "waiting"}
        else:
            done.append(aid)
    return done


def restart_and_resume(saved):
    store = json.loads(saved)
    results = {}
    for aid, item in store.items():
        decision = REVIEWER.get(aid, "timeout")
        if decision == "timeout":
            item["status"] = "held after 24 h with no answer"
        else:
            item["status"] = decision
        results[aid] = item
    return results


def main():
    print(f"Approve everything: {approve_everything()} requests sent to the manager")
    print()
    store = {}
    auto = run_agent(store)
    print(f"Risk based: {len(auto)} orders confirmed automatically {auto}")
    print(f"            {len(store)} sent for approval")
    for aid, item in store.items():
        print(f"    {aid:<4} {item['buyer']:<20} Rs {item['amount']:>7}  because {item['reason']}")
    saved = json.dumps(store)
    print()
    print("Agent process restarts while waiting. Pending items were saved so nothing is lost.")
    for aid, item in restart_and_resume(saved).items():
        print(f"    {aid:<4} {item['status']}")


main()
```

### 6.2 What You Will See

Save the file as human_in_loop.py and run `python human_in_loop.py`.

```text
Approve everything: 10 requests sent to the manager

Risk based: 6 orders confirmed automatically ['A1', 'A3', 'A5', 'A7', 'A9', 'A10']
            4 sent for approval
    A2   Delhi Leaf Traders   Rs   85000  because amount above Rs 50000
    A4   New Buyer Ludhiana   Rs   18000  because new buyer
    A6   Mumbai Exports       Rs  240000  because amount above Rs 50000
    A8   New Buyer Jaipur     Rs    6000  because new buyer

Agent process restarts while waiting. Pending items were saved so nothing is lost.
    A2   approved
    A4   rejected
    A6   approved
    A8   held after 24 h with no answer
```

### 6.3 How the Code Works

1. **needs_human.** Returns a reason when the amount is large or the buyer is unknown.
2. **run_agent.** Confirms low risk orders and saves the rest as waiting.
3. **json.dumps.** Saves the pending orders so a restart loses nothing.
4. **restart_and_resume.** Loads the saved orders and applies decisions.
5. **timeout.** An order with no decision is held and not confirmed.

Look at the counts. Approve everything sent ten requests. The risk rule confirmed six small orders from known buyers and sent four. Each carried a clear reason. After the restart all four were still there. The new Ludhiana buyer was rejected and the order with no answer was held.

### 6.4 Try These Changes Yourself

1. Lower the limit to Rs 20,000 and count requests.
2. Make the safe default reject instead of hold.
3. Recheck stock on resume and reject approved orders with no stock.

### 6.5 The Same Pause in LangGraph

Frameworks give you this pause as a built in step. In LangGraph a node calls `interrupt()` with the summary the reviewer should see. The graph saves its state through a checkpointer and returns. Later you call the graph again with `Command(resume=...)` and the same `thread_id`. The node then gets the reviewer's answer as the return value of `interrupt()`. The example below needs the langgraph package and makes no model calls.

```python
from typing import TypedDict

from langgraph.checkpoint.memory import InMemorySaver
from langgraph.graph import END, START, StateGraph
from langgraph.types import Command, interrupt


class Order(TypedDict):
    order_id: str
    amount: int
    status: str


def review(state: Order) -> dict:
    if state["amount"] <= 50000:
        return {"status": "confirmed automatically"}
    decision = interrupt({"order": state["order_id"], "amount": state["amount"], "reason": "amount above Rs 50000"})
    return {"status": decision}


builder = StateGraph(Order)
builder.add_node("review", review)
builder.add_edge(START, "review")
builder.add_edge("review", END)
graph = builder.compile(checkpointer=InMemorySaver())

config = {"configurable": {"thread_id": "order-A2"}}
first = graph.invoke({"order_id": "A2", "amount": 85000, "status": "new"}, config)
print("paused with", first["__interrupt__"][0].value)
final = graph.invoke(Command(resume="approved"), config)
print("after resume", final["status"])
```

```text
paused with {'order': 'A2', 'amount': 85000, 'reason': 'amount above Rs 50000'}
after resume approved
```

Two details matter in real use. `InMemorySaver` is only for tests because it is lost on restart. A production agent uses a database checkpointer such as the Postgres one so the pause survives a restart like the JSON store above. On resume LangGraph runs the paused node again from its first line. So any side effect placed before `interrupt()` runs twice unless it is safe to repeat.

---

## 7. Common Mistakes

These mistakes make human review slow or meaningless.

### 7.1 Mistakes Teams Make

- Asking for approval on every action.
- Waiting in memory so restarts lose requests.
- Approving on timeout.
- Requests with no reason or key numbers.
- Not rechecking facts after a long wait.
- No record of who approved what.

> **Golden Rule**
> 
> Never approve on timeout. When nobody answers the agent should hold or cancel and tell someone.

---

## 8. Interview Questions

These questions check whether you understand the human in the loop pattern.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is approval fatigue? | Approving without reading because there are too many requests. |
| How do you decide what needs a person? | A risk rule based on amount and newness and policy. |
| Where is state kept while waiting? | In durable storage and not in memory. |
| What should happen on timeout? | A safe default such as hold. |
| Why recheck on resume? | Facts may have changed while waiting. |
| What should a request show? | The action and numbers and the reason. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Send only risky actions to people.
- Save pending state before pausing.
- Resume from saved state.
- Hold on timeout.
- Show a short clear summary.

### 9.2 What Comes Next

Agents with many tools need help choosing one. The next lesson **Tool-Routing Pattern** covers picking the right tool from a long list.

