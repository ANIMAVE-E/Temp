# Designing an Agent Architecture from Scratch

*AI Engineer › AI Agent Development › AI Agent Architecture* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-designing-an-agent-architecture-from-scratch

This module covered every part of agent architecture one by one. Input processing and reasoning and planning and state and tools and memory and control flow and the lifecycle and determinism. In real work you rarely design one part alone. You start with an empty page and a business problem. This final lesson shows a simple method for going from that empty page to a complete design.

![Eight design steps from goal to inputs to tools to flow to state to policies to lifecycle to tests](../images/aad-designing-an-agent-architecture-from-scratch/overview.png)

*Eight questions in order. Answer each one and you have a full agent architecture.*

We will apply the method to a brand new agent and finish with a one page design and working code.

---

## 1. Understanding Architecture Design

Designing first saves weeks of rework later. It also makes it easy for others to review your plan before any code exists.

### 1.1 Why Start With a Design

When you jump straight into code you discover missing pieces late. A payment tool without an idempotency key or a long wait without a checkpoint. A short design written before coding catches these gaps while they are still cheap to fix.

### 1.2 The Eight Questions

| Step | Question | Lesson That Helps |
|---|---|---|
| 1. Goal | What must the agent achieve and how will we measure it? | Core architecture |
| 2. Inputs | What comes in and how is it cleaned and checked? | Perception and input processing |
| 3. Tools | Which systems does it read from and write to? | Tools and integrations |
| 4. Flow | Which steps are fixed and which does the model choose? | Control flow and planning |
| 5. State | What must it remember and what does it look up? | State and context and memory and knowledge |
| 6. Policies | Which actions need limits or a human approval? | Reasoning and decision making |
| 7. Lifecycle | How long do tasks run and how do they survive restarts? | Execution lifecycle and stateless design |
| 8. Tests | How do we know it behaves the same way every time? | Deterministic and probabilistic execution |

> 💡 **Think of It Like This**
> 
> Think of a family building a house in Kerala. Before a single brick is laid the architect asks questions. How many people will live here? Where will water come from? Where do the wires run? What happens in a heavy monsoon? Which permissions are needed from the panchayat?
> 
> The answers become a drawing. Builders and plumbers and electricians all work from that same drawing. Changes on paper cost nothing. Changes after the walls are built cost a lot.
> 
> **The eight questions are the architect's checklist. The design document is the drawing everyone builds from.**

---

## 2. The Scenario: An Apartment Maintenance Agent

Here is the problem we will design around. It is small enough to understand quickly but it touches every part of the architecture.

### 2.1 The Problem

An apartment society in Thiruvananthapuram has 120 flats. Tenants report problems such as leaking taps and broken geysers by calling the society office. The office manager spends hours each day logging complaints and calling vendors. Repairs above ₹5,000 need the society secretary Mr Thomas to approve them. The society wants an agent to handle all of this on WhatsApp.

### 2.2 One Real Request

At 8 PM Anjali from flat B-304 writes that the geyser in her bathroom is not heating and that there is water close to the switch on the wall. This one message needs safety advice and a cost check and an approval and a vendor booking. It is a perfect test of the design.

---

## 3. Designing It Step by Step

Now we answer the eight questions for the maintenance agent. Each answer is short and specific.

- **Goal and Success:** The goal is to get every reported problem fixed safely with as little office work as possible. Success is measured by the share of tickets closed without manual work and the time from report to technician visit.
- **Inputs:** Input arrives as WhatsApp text and sometimes a photo. The input layer works out the category and the item and checks for safety words such as spark or shock or water near a switch board. A safety risk gets advice at once before anything else happens.
- **Tools and Integrations:** The agent reads vendor details and repair estimates and writes bookings through a vendor booking adapter. Booking is a write action so it uses an idempotency key built from the ticket ID.
- **Control Flow:** The overall flow is a fixed graph in code. Classify and then check safety and then check cost and then book or wait for approval. The LLM is used inside the classification step for messages that the simple rules cannot understand.
- **State and Memory and Knowledge:** Each ticket is the state of one run and lives in a ticket store. Vendor lists and repair estimates are knowledge kept by the office. Memory holds useful facts about each flat such as the age of its geyser.
- **Policies and Approvals:** Any repair estimated above ₹5,000 needs the secretary's approval before booking. The agent never promises a free repair and never books two vendors for one ticket.
- **Lifecycle and Scale:** Tickets can wait overnight for an approval. Each ticket saves a checkpoint after every step and the servers stay stateless. A ticket waiting for approval for more than three days is flagged to the office.
- **Predictability and Tests:** Classification runs at temperature 0 with fixed categories. Clear rules such as the approval limit are in code. A test set of fifty past complaints is run before every change and the consistency rate is checked.

---

## 4. The Finished Architecture

The eight answers come together into one picture and one lifecycle.

### 4.1 The Architecture

![Maintenance agent architecture with the tenant on WhatsApp feeding an input layer and a controller that talks to the brain and the ticket store and knowledge and checks a policy that waits for the secretary above 5000 rupees or books through a vendor adapter](../images/aad-designing-an-agent-architecture-from-scratch/architecture.png)

*The full design. Every box comes from one of the eight questions.*

### 4.2 The Ticket Lifecycle

A ticket can only move between a few fixed statuses. The design must say which moves are allowed and where a ticket is allowed to wait.

![Ticket lifecycle from created to running to waiting for approval to technician booked to completed with a direct path from running to booked and a cancel path from waiting](../images/aad-designing-an-agent-architecture-from-scratch/lifecycle.png)

*A cheap repair goes straight from running to booked. A costly one waits for approval first.*

### 4.3 Anjali's Ticket in Action

Now follow Anjali's ticket through this design from her message at 8 PM to the booking the next morning.

![Maintenance agent giving safety advice and requesting approval for a 6500 rupee geyser repair and then booking a technician after the secretary approves](../images/aad-designing-an-agent-architecture-from-scratch/maintenance-run.png)

*Anjali's ticket used safety checks and a policy and a wait and a resume and a booking.*

> 💡 **Step by Step**
> 
> - The input layer reads the message. The geyser and the switch make it electrical and water near the switch marks it as a safety risk.
> - Anjali gets safety advice at once. Switch off the bathroom power at the main board.
> - The repair estimate for a geyser is ₹6,500. The policy check sees that it is above ₹5,000.
> - The ticket moves to waiting for approval and the secretary gets a request. A checkpoint is saved.
> - Next morning Mr Thomas approves. The agent loads the saved ticket and continues instead of starting again.
> - It books the electrical vendor through the adapter and tells Anjali the visit time.

---

## 5. The Design on One Page

Every agent you build should have a short design like this before the first line of code.

### 5.1 The Design Summary

| Question | Decision for the Maintenance Agent |
|---|---|
| Goal | Fix reported problems safely with little office work |
| Inputs | WhatsApp text and photos with category and safety checks |
| Tools | Vendor lookup and vendor booking with idempotency keys |
| Flow | Fixed graph in code with LLM classification inside |
| State | Ticket store with flat memory and vendor knowledge |
| Policies | Approval above ₹5,000 and one vendor per ticket |
| Lifecycle | Checkpoints and stateless servers and a three day reminder |
| Tests | Temperature 0 and fifty test complaints before every change |

> **Golden Rule**
> 
> Write the one page design before writing code. If you cannot fill in all eight rows the agent is not ready to build.

---

## 6. Build the Design in Python

Here is a small version of the maintenance agent that follows the design. It reads the message and gives safety advice and checks the policy and waits for approval and resumes from the saved ticket the next day. The vendor booking and the store are simple stand ins for real systems.

### 6.1 The Full Code

```python
import json

STORE = {}
VENDORS = {
    "electrical": {"name": "Kerala Electric Works"},
    "plumbing": {"name": "Trivandrum Pipe Care"},
}
REPAIR_ESTIMATES = {"geyser": 6500, "tap": 900}
APPROVAL_LIMIT = 5000
SAFETY_PHRASES = ["spark", "shock", "near the switch", "burning smell"]


def perceive(message):
    low = message.lower()
    electrical = any(word in low for word in ["geyser", "switch", "light", "power"])
    item = next((name for name in REPAIR_ESTIMATES if name in low), "unknown")
    return {
        "category": "electrical" if electrical else "plumbing",
        "item": item,
        "urgent": any(phrase in low for phrase in SAFETY_PHRASES),
    }


def check_policy(request):
    estimate = REPAIR_ESTIMATES.get(request["item"])
    if estimate is None:
        return {"needs_approval": True, "reason": "no estimate for this item"}
    return {"needs_approval": estimate > APPROVAL_LIMIT, "reason": f"estimate {estimate} is above {APPROVAL_LIMIT}"}


def save(ticket):
    STORE[ticket["id"]] = json.dumps(ticket)


def load(ticket_id):
    return json.loads(STORE[ticket_id]) if ticket_id in STORE else None


def set_status(ticket, status, note):
    ticket["status"] = status
    ticket["log"].append(f"{status}: {note}")
    save(ticket)


def handle(ticket_id, flat, message, approved_tickets):
    ticket = load(ticket_id)
    if ticket is None:
        request = perceive(message)
        ticket = {"id": ticket_id, "flat": flat, "request": request, "status": "created", "log": []}
        set_status(ticket, "running", f"{request['category']} issue with the {request['item']}")
        if request["urgent"]:
            set_status(ticket, "running", "safety advice sent. Switch off the bathroom power at the main board")
    if ticket["status"] in ("technician_booked", "completed"):
        return ticket
    policy = check_policy(ticket["request"])
    if policy["needs_approval"] and ticket_id not in approved_tickets:
        set_status(ticket, "waiting_approval", policy["reason"])
        return ticket
    vendor = VENDORS[ticket["request"]["category"]]
    set_status(ticket, "technician_booked", f"{vendor['name']} visits flat {flat} tomorrow at 10 AM")
    return ticket


if __name__ == "__main__":
    message = "The geyser in my bathroom is not heating and there is water near the switch"
    first = handle("TKT-881", "B-304", message, approved_tickets=set())
    print("Evening status:", first["status"])
    print("Next morning the secretary approves TKT-881.")
    second = handle("TKT-881", "B-304", message, approved_tickets={"TKT-881"})
    print("Morning status:", second["status"])
    print()
    print("Ticket log:")
    for line in second["log"]:
        print(" ", line)
```

### 6.2 What You Will See

Save the file as `maintenance_agent.py` and run `python maintenance_agent.py`.

```text
Evening status: waiting_approval
Next morning the secretary approves TKT-881.
Morning status: technician_booked

Ticket log:
  running: electrical issue with the geyser
  running: safety advice sent. Switch off the bathroom power at the main board
  waiting_approval: estimate 6500 is above 5000
  technician_booked: Kerala Electric Works visits flat B-304 tomorrow at 10 AM
```

### 6.3 How the Code Maps to the Design

| Design Step | Where It Lives in the Code |
|---|---|
| Inputs | perceive finds the category and item and safety risk |
| Knowledge | VENDORS and REPAIR_ESTIMATES |
| Policies | check_policy with APPROVAL_LIMIT. An item with no estimate always needs approval |
| State and lifecycle | save and load and set_status with the ticket log |
| Flow | handle runs classify then safety then policy then booking |
| Resume | handle loads the saved ticket instead of starting again |

### 6.4 Try These Changes Yourself

1. Send a message about a dripping kitchen tap. The estimate is ₹900 so it should be booked at once without approval.
2. Send a message about a broken window. There is no estimate for it so the ticket should wait for approval instead of being booked blindly.
3. Add a completed status that is set when the technician uploads a photo of the finished repair.
4. Add an idempotency key to the booking step so a retry never books two vendors.

---

## 7. Common Mistakes

Design mistakes are the most expensive kind because everything built later depends on them.

### 7.1 Mistakes Teams Make

- Starting with the model and the prompt before deciding the goal and the success measure.
- Forgetting safety checks on input until a risky message arrives in production.
- Designing only the happy path with no plan for waits or approvals or restarts.
- Leaving business rules such as approval limits inside the prompt only.
- Having no test set so nobody knows whether a change made things better or worse.

> **Golden Rule**
> 
> Design the waits and the failures as carefully as the happy path. Real agents spend much of their time in those states.

---

## 8. Interview Questions

System design interviews for agent roles often ask you to design an agent from scratch. Use the eight questions as your structure.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| How would you start designing a new agent? | Define the goal and success measure and then answer inputs and tools and flow and state and policies and lifecycle and tests. |
| Where should the approval limit live? | In code as a policy check and also in the instructions so the model knows it. |
| How does the agent survive an overnight wait? | It saves the ticket as a checkpoint and resumes from it when the approval arrives. |
| Why use a fixed graph with LLM steps inside? | The graph keeps the important path predictable while the LLM handles messy language. |
| What makes a design ready to build? | Clear answers to all eight questions written on one page. |

---

## 9. Quick Revision

You have finished **AI Agent Architecture**. Here is this lesson in short followed by all of its lessons on one page.

### 9.1 Points to Remember From This Lesson

- Design before you code using eight questions.
- Goal and inputs and tools and flow come first.
- State and policies and lifecycle make the agent safe and reliable.
- Tests and determinism controls make it trustworthy.
- Write the whole design on one page.
- Plan the waits and failures as carefully as the happy path.

### 9.2 AI Agent Architecture on One Page

| Lesson | Key Idea |
|---|---|
| Core Architecture of an AI Agent | Six layers with one job each and a controller in the middle |
| Agent Perception and Input Processing | Normalise and extract and classify and validate and screen every input |
| Reasoning and Decision Making | Filter with hard rules first and then score and record the reason |
| Planning and Task Execution | Steps with needs and run what is ready and replan on failure |
| Agent State and Context | State is the full truth and context is the slice the model sees |
| Tools and External Integrations | Adapters and idempotency keys and secrets kept away from the model |
| Memory and Knowledge | Memory is personal and knowledge is shared and cited |
| Agent Control Flow | Sequence and branch and loop and parallel and wait with guards |
| Agent Execution Lifecycle | Statuses and allowed moves and checkpoints and deadlines |
| Stateless vs Stateful Agents | Stateless servers with state in a shared store |
| Deterministic vs Probabilistic Execution | Rules in code and fixed choices and consistency tests |
| Designing an Agent Architecture from Scratch | Eight questions and a one page design |

### 9.3 What Comes Next

Next comes **Building AI Agents from Scratch**. It starts with **Building an Agent Without a Framework**. You will turn these designs into a real agent runtime of your own.

