# Conditional Routing and Cycles

*AI Engineer › AI Agent Development › Agent Frameworks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-conditional-routing-and-cycles

Agents rarely follow a straight line. A request about prices goes one way and a request for a certificate goes another. A draft that fails a check goes back to be fixed and checked again. In LangGraph these choices are conditional edges and the loops are cycles in the graph. They are what make a graph an agent instead of a fixed pipeline. They also bring a risk. A loop with no way out can run thousands of times before anything stops it.

![From START the classify node routes price requests to price and other requests to human and certificate requests to draft_certificate. The check node sends a draft back for another try when fields are missing and tries are left. It sends it to escalate when no tries are left and ends when the draft is complete](../images/aad-conditional-routing-and-cycles/overview.png)

*classify picks a path. check either loops back or escalates or ends.*

This lesson covers routing with conditional edges and loops with cycles. You will learn two ways to route in LangGraph and how to give every loop a safe exit. At the end you will build a coffee export agent in Python that routes requests and retries a certificate draft a limited number of times.

---

## 1. Understanding Routing and Cycles

These words describe how a graph chooses and repeats.

- **Conditional edge:** An edge whose target is picked at run time by a function that reads the state.
- **Router function:** The function that returns the name of the next node.
- **Path map:** A dictionary that maps each value the router returns to a node name.
- **Command:** An object a node can return to update the state and choose the next node in one step.
- **Cycle:** An edge that leads back to an earlier node so steps can repeat.
- **Recursion limit:** The most supersteps a run may take before LangGraph stops it with an error.

> 💡 **Think of It Like This**
> 
> Think of the reception desk at a coffee curing works in Hassan. A visitor with a price question is sent to sales. A buyer asking for a certificate is sent to the lab. Anyone else waits for the manager.
> 
> At the lab a certificate goes back and forth between the clerk and the checker until it is complete. If it still fails after a few rounds the head of quality takes over. Nobody lets it go back and forth all night.
> 
> **The reception desk is a conditional edge. The back and forth at the lab is a cycle. Handing it to the head of quality after a few rounds is the exit path that every cycle needs.**

---

## 2. A Real Story: The Certificate That Looped All Night

Coffee estates around Sakleshpur in Hassan district export arabica to roasters abroad. Every lot ships with a quality certificate.

### 2.1 The Setup

A coffee estate group in Hassan runs an export desk agent built in LangGraph. It answers price questions and drafts quality certificates. A certificate needs the lot number and screen size and moisture and cup score. A check node sends incomplete drafts back to be redrafted.

### 2.2 What Went Wrong

The loop had no exit other than a complete draft. One evening a lot came in whose cup score had never been recorded. That draft could never pass. The agent redrafted and rechecked again and again through the night. The team had assumed LangGraph's step limit would stop it quickly. In the version they used the default limit is over ten thousand steps. By morning the run had made thousands of model calls and the buyer had no reply.

![The export desk agent routes a certificate request for lot HS-78 to drafting. Draft one lacks moisture and cup score and draft two adds moisture. With the cup score still missing and the try limit reached the check escalates to the quality team and the buyer is told the certificate needs a cup score](../images/aad-conditional-routing-and-cycles/certificate-run.png)

*The fixed agent stops after its try limit and asks a person for the missing cup score.*

### 2.3 Giving the Loop an Exit

Developer Prakash Gowda added a try counter and an escalate path. He also gave each run its own step cap.

> 💡 **Step by Step**
> 
> - classify reads the request and returns a kind. The router maps price and certificate and other to three nodes.
> - draft_certificate adds one to the tries count every time it runs.
> - check lists the missing fields. If none are missing it ends the run.
> - With fields missing and tries left the draft goes back to be redone.
> - Once tries run out the run goes to escalate with the list of missing fields.
> - The buyer gets a clear reply and the quality team gets a task. Every run also carries a recursion limit of 25.

---

## 3. Two Ways to Route

LangGraph offers two ways for a node to choose what runs next. Both are useful.

| Way | How It Works | Good For |
|---|---|---|
| Conditional edge | A router function reads the state after the node and returns the next node name | Keeping routing logic separate from the node's work |
| Command from a node | The node returns a Command with both an update and a goto | Nodes whose decision and update belong together |

In the code the classify node uses a conditional edge with a path map. The check node returns a Command because it decides where to go and records the missing fields in the same step. A node that returns Command needs a return type that lists its possible targets so LangGraph can draw and check the graph.

> **Golden Rule**
> 
> Make every router return a small fixed set of names. A path map then shows every possible route at a glance.

---

## 4. Making Cycles Safe

A cycle is safe only when there is a guaranteed way out. Give every cycle three guards.

![Every cycle needs a counter in state such as tries and an exit path such as escalate and a recursion limit set by you](../images/aad-conditional-routing-and-cycles/loop-guards.png)

*A counter and an exit path stop a loop on purpose. The recursion limit is the last safety net.*

- **A counter in state:** Count tries in the state so the router can see how many have happened.
- **An exit path:** When the counter runs out the router sends the run somewhere useful such as a person.
- **Your own recursion limit:** Pass a recursion limit in the config of every run. Never rely on the built in value.
- **Progress checks:** If a retry produces the same draft as the last one stop early. Nothing is changing.

The recursion limit counts supersteps and raises GraphRecursionError when reached. Treat that error as a bug signal. A well designed graph should leave through its own exit path long before it hits the limit.

> **Golden Rule**
> 
> Set a recursion limit on every run and give every cycle its own counter and exit. Never let the default limit be the only thing that stops a loop.

---

## 5. Build Routing and a Safe Cycle in Python

This example builds the Hassan export desk agent. It routes three kinds of request and retries a certificate draft up to a limit set in the state.

### 5.1 The Full Code

Install LangGraph with `pip install langgraph` on Python 3.10 or newer.

```python
import operator
from typing import Annotated, Literal, TypedDict

from langgraph.graph import END, START, StateGraph
from langgraph.types import Command

REQUIRED = ["lot number", "screen size", "moisture", "cup score"]


class S(TypedDict):
    request: str
    kind: str
    tries: int
    max_tries: int
    draft: list
    issues: list
    log: Annotated[list, operator.add]
    reply: str


def classify(state):
    text = state["request"].lower()
    kind = "certificate" if "certificate" in text else "price" if "price" in text else "other"
    return {"kind": kind, "log": [f"classify -> {kind}"]}


def route_kind(state):
    return state["kind"]


def price(state):
    return {"reply": "AA grade arabica is Rs 410 a kg this week", "log": ["price answered"]}


def human(state):
    return {"reply": "Passed to the estate manager", "log": ["sent to a person"]}


def draft_certificate(state):
    tries = state["tries"] + 1
    fields = REQUIRED[: tries + 1]
    return {"tries": tries, "draft": fields, "log": [f"draft {tries} has {', '.join(fields)}"]}


def check(state) -> Command[Literal["draft_certificate", "escalate", "__end__"]]:
    issues = [f for f in REQUIRED if f not in state["draft"]]
    if not issues:
        return Command(goto=END, update={"issues": [], "reply": "Certificate ready", "log": ["check passed"]})
    if state["tries"] >= state["max_tries"]:
        return Command(goto="escalate", update={"issues": issues, "log": [f"still missing {issues} after {state['tries']} tries"]})
    return Command(goto="draft_certificate", update={"issues": issues, "log": [f"missing {issues} so draft again"]})


def escalate(state):
    return {"reply": f"Quality team must add {', '.join(state['issues'])}", "log": ["escalated"]}


def build():
    g = StateGraph(S)
    for name, fn in [("classify", classify), ("price", price), ("human", human), ("draft_certificate", draft_certificate), ("check", check), ("escalate", escalate)]:
        g.add_node(name, fn)
    g.add_edge(START, "classify")
    g.add_conditional_edges("classify", route_kind, {"price": "price", "certificate": "draft_certificate", "other": "human"})
    g.add_edge("draft_certificate", "check")
    g.add_edge("price", END)
    g.add_edge("human", END)
    g.add_edge("escalate", END)
    return g.compile()


def run(app, text, max_tries=3):
    out = app.invoke({"request": text, "tries": 0, "max_tries": max_tries, "draft": [], "issues": [], "log": []}, {"recursion_limit": 25})
    print(f"Request: {text}")
    for line in out["log"]:
        print(f"  {line}")
    print(f"  reply: {out['reply']}")
    print()


app = build()
run(app, "What is the price of AA arabica?")
run(app, "Please send the quality certificate for lot HS-77")
run(app, "Can your driver bring a sample to Mangaluru port?")
run(app, "Please send the quality certificate for lot HS-78", max_tries=2)
```

### 5.2 What You Will See

Save the file as `export_desk_graph.py` and run `python export_desk_graph.py`.

```text
Request: What is the price of AA arabica?
  classify -> price
  price answered
  reply: AA grade arabica is Rs 410 a kg this week

Request: Please send the quality certificate for lot HS-77
  classify -> certificate
  draft 1 has lot number, screen size
  missing ['moisture', 'cup score'] so draft again
  draft 2 has lot number, screen size, moisture
  missing ['cup score'] so draft again
  draft 3 has lot number, screen size, moisture, cup score
  check passed
  reply: Certificate ready

Request: Can your driver bring a sample to Mangaluru port?
  classify -> other
  sent to a person
  reply: Passed to the estate manager

Request: Please send the quality certificate for lot HS-78
  classify -> certificate
  draft 1 has lot number, screen size
  missing ['moisture', 'cup score'] so draft again
  draft 2 has lot number, screen size, moisture
  still missing ['cup score'] after 2 tries
  escalated
  reply: Quality team must add cup score
```

### 5.3 How the Code Works

1. **classify and route_kind.** classify sets the kind. The router returns it and the path map turns it into a node name.
2. **draft_certificate.** Adds one to tries and drafts with one more required field each time.
3. **check.** Returns a Command. It ends when nothing is missing and loops while tries are left and escalates when they run out.
4. **max_tries.** Lives in the state so each run can have its own limit.
5. **run.** Invokes the graph with its own recursion limit of 25 in the config and prints the log that every node added to.

### 5.4 Try These Changes Yourself

1. Change the recursion limit in run from 25 to 4 for the HS-77 certificate request and see GraphRecursionError appear before the draft finishes.
2. Add a progress check that escalates if a new draft is the same as the last one.
3. Add a shipment kind to classify and a node that answers it.

---

## 6. Common Mistakes

Routing and loop bugs are among the most expensive in agent graphs.

### 6.1 Mistakes Teams Make

- Writing a cycle whose only exit is success.
- Relying on the default recursion limit to stop runaway loops.
- Keeping the retry count in a local variable that is lost each step.
- Routers that return free text instead of a fixed set of names.
- Escalating with no detail so the person does not know what is missing.
- Never testing the path where the loop gives up.

> **Golden Rule**
> 
> Test the give up path of every loop on purpose. Feed it an input that can never pass and check that it exits cleanly.

---

## 7. Interview Questions

These questions check whether you can build branching and looping graphs safely.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a conditional edge? | An edge whose next node is chosen at run time by a router function. |
| When would a node return a Command? | When it must update the state and choose the next node in the same step. |
| What guards should every cycle have? | A counter in state and an exit path and a recursion limit you set. |
| What does the recursion limit count? | Supersteps. It raises GraphRecursionError when reached. |
| Why not rely on the default limit? | It can be very high so a runaway loop may make thousands of calls first. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- Conditional edges pick the next node at run time.
- A Command lets a node update state and route in one step.
- Every cycle needs a counter and an exit path.
- Pass your own step cap with each run.
- Test the path where a loop gives up.

### 8.2 What Comes Next

Long graphs need to survive restarts and pauses. The next lesson **Checkpointing in LangGraph** shows how to save and resume a graph at any step.

