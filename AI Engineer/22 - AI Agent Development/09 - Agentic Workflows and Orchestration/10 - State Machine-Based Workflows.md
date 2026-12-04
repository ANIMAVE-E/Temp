# State Machine-Based Workflows

*AI Engineer › AI Agent Development › Agentic Workflows and Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-state-machine-based-workflows

Many business processes move through fixed stages. An order is placed and then packed and then shipped and then delivered. Each stage allows only certain next moves. A shipped order cannot go back to packing and a cancelled order should never ship. A **state machine** writes these rules down as states and the allowed moves between them. In an agentic workflow the LLM reads messages and proposes events. The state machine decides whether each event is allowed.

![A state machine for litchi consignments. Received moves to graded then packed then precooled at 4 C or colder then dispatched then delivered. Graded can move to rejected. Precooled and the stages before it can move to cancelled](../images/aad-state-machine-based-workflows/overview.png)

*Every lot moves forward one legal step at a time. Cancel is allowed from any stage before dispatch. Final states have no way out.*

This lesson shows why agents that change records need a state machine around them. You will learn how to design states and transitions and guards. You will also see what job the LLM keeps. A Python example then runs a day of WhatsApp messages through a state machine and refuses the moves that break the rules.

---

## 1. Understanding State Machines

A state machine has only a few parts. Each one has a clear job.

- **State:** The stage an item is in right now such as packed or dispatched. An item is in exactly one state at a time.
- **Event:** Something that happened and may move the item such as pack or dispatch.
- **Transition:** An allowed move from one state to another when a certain event arrives.
- **Guard:** A condition that must hold before a transition is allowed. Dispatch needs a cold enough reading.
- **Final state:** A state with no way out such as delivered or cancelled.
- **Transition table:** The full list of states and the events each one accepts. It lives in code or data.
- **History:** The ordered list of states an item passed through. It serves as the audit trail.

> 💡 **Think of It Like This**
> 
> Think of a train ticket booked from Muzaffarpur to Delhi. It may start as waitlisted. Later it can become RAC and then confirmed. After the chart is prepared the status is fixed.
> 
> A waitlisted ticket cannot jump straight to boarded. A cancelled ticket cannot become confirmed again. The railway system allows only certain moves from each status and refuses the rest.
> 
> **The ticket statuses are states. A cancellation or a confirmation is an event. The railway rules about which status can follow which are the transition table.**

---

## 2. A Real Story: The Litchi That Left Before It Was Packed

Muzaffarpur is famous for its Shahi litchi. The season lasts only a few weeks in May and June. Picked litchi starts to brown within a day unless it is cooled quickly.

### 2.1 The Setup

A farmer producer company near Muzaffarpur collects litchi from orchards and grades and packs it at a pack house. Trucks then carry it to mandis in Delhi and Mumbai. Operations manager Neha Kumari had an agent built that read WhatsApp messages from field staff. It updated the status of each lot through a tool that could set any status.

### 2.2 What Went Wrong

On a busy morning a driver wrote that the truck for lot 7 had left. It was actually lot 17. The agent marked lot 7 as dispatched even though it had only been graded. The pack house skipped it and 900 kg of litchi sat for a day and spoiled.

Two more problems came in the same week. A buyer cancelled a lot but a later message about packing moved it back into the line. It was packed and sent to Delhi. Another lot left the pack house at 7 C because the agent saw a dispatch message and did not check the cold room reading. It turned brown on arrival.

![Comparison of two builds. Status set by the model marked a lot dispatched before packing and let 900 kg spoil and packed a cancelled lot and sent a lot at 7 C that browned. The state machine in code allowed dispatch only from precooled and refused dispatch above 4 C and kept cancelled and delivered lots final and told staff what was allowed](../images/aad-state-machine-based-workflows/model-vs-machine.png)

*The model read the same messages. The state machine decided which ones could change a lot.*

### 2.3 Adding a State Machine

Developer Rohit Thakur kept the agent and took away its power to set any status.

> 💡 **Step by Step**
> 
> - The team wrote down eight states from received to delivered with rejected and cancelled as final states.
> - For each state they listed the events it accepts. Graded accepts pack or reject or cancel and nothing more.
> - The status tool was replaced by an event tool. The model could only report that something happened.
> - Code checks every event against the current state. An illegal event is refused with the list of allowed ones.
> - A guard on dispatch checks that the last cold room reading is at most 4 C.
> - Every accepted move is saved with the time and the message that caused it.

---

## 3. Why Agents Need State Machines

An LLM is good at reading a message and saying what happened. It is not a reliable keeper of rules about what may happen next. Giving it a tool that sets any status puts the rules inside its judgement.

| Question | Model Sets the Status | State Machine in Code |
|---|---|---|
| Can a lot skip a stage? | Yes when a message seems to say so | No because the move is not in the table |
| Can a final state change? | Yes | No because it has no transitions |
| Who checks conditions like temperature? | The model if it remembers | A guard every time |
| What happens on a wrong message? | The record changes silently | The event is refused with a reason |
| Is there an audit trail? | Only in chat logs | A history of every move |

> **Golden Rule**
> 
> Let the model report events and let code own the state. A model should never be able to write a status directly.

---

## 4. Designing States and Transitions

A good state machine is small and named in the language of the business. A few habits help.

- **Few states:** Each state should change what can happen next. If two states allow the same moves they are probably one state.
- **Names people use:** Use the words the pack house uses so staff and code mean the same thing.
- **Every state has a way forward:** A state that is not final must accept at least one event.
- **Final states are final:** Delivered and cancelled accept nothing. A mistake there needs a new record and a person.
- **Self moves when useful:** Precooled accepts precool again so a newer and colder reading can be recorded.
- **State stored outside the model:** Keep the state in a database. Never rely on the model to remember it from the conversation.
- **One writer at a time:** Two messages about the same lot can arrive together. Save a move only if the stored state is still the one you checked. In SQL that is an update with `WHERE state = 'precooled'`. If no row changed then another move won and the event must be checked again.

You do not always need to write the table by hand. Python libraries such as `transitions` and JavaScript libraries such as XState give you states and guards and callbacks ready made. A plain dictionary like the one in section 7 is often enough for one workflow and is easy to read in a code review.

---

## 5. Guards

Some moves are legal only when a condition holds. A guard checks that condition at the moment of the move.

| Transition | Guard | Why It Matters |
|---|---|---|
| Precooled to dispatched | Last cold room reading at or below 4 C | Litchi browns quickly without a cold chain |
| Graded to packed | Grade is A or B | Grade C goes to the local market and not to packing |
| Dispatched to delivered | A delivery note or photo is attached | Payment to farmers depends on delivery |

A guard that fails should say exactly what is missing. In the story the refused dispatch said that 4 C was needed and the last reading was 6 C. Staff knew at once what was missing.

---

## 6. Where the LLM Fits

The LLM still has a useful job. It turns messy messages into clean events.

![LLM placement. A staff message on WhatsApp goes to an LLM that turns it into an event. The state machine checks the move and the guard. An allowed move saves the new state and logs it. A refused move sends the reason and the allowed moves back](../images/aad-state-machine-based-workflows/llm-fit.png)

*The LLM reads the message. The state machine decides. A refusal always explains what is allowed instead.*

Two other uses are common. The model can suggest the next action by choosing only from the events the current state allows. It can also write a friendly reply to staff when an event is refused. In both cases the list of legal moves comes from code.

---

## 7. Build the Litchi State Machine in Python

This example runs twelve WhatsApp style messages through a state machine for two lots. The LLM step is a scripted stand in so the code runs without an API key.

### 7.1 The Full Code

The code needs only Python 3.9 or newer.

```python
import re

TRANSITIONS = {
    "received": {"grade": "graded", "reject": "rejected", "cancel": "cancelled"},
    "graded": {"pack": "packed", "reject": "rejected", "cancel": "cancelled"},
    "packed": {"precool": "precooled", "cancel": "cancelled"},
    "precooled": {"precool": "precooled", "dispatch": "dispatched", "cancel": "cancelled"},
    "dispatched": {"deliver": "delivered"},
    "delivered": {},
    "rejected": {},
    "cancelled": {},
}
MAX_DISPATCH_TEMP = 4

MESSAGES = [
    "Lot 7 received at the pack house 1200 kg",
    "Lot 7 graded as A grade",
    "Truck for lot 7 has left for Delhi",
    "Lot 7 packed in 2 kg punnets",
    "Lot 7 precooled to 6 C",
    "Truck for lot 7 has left for Delhi",
    "Lot 9 received at the pack house 800 kg",
    "Buyer cancelled lot 9",
    "Lot 7 precooled to 3 C",
    "Truck for lot 7 has left for Delhi",
    "Lot 9 packed in 2 kg punnets",
    "Lot 7 delivered at Azadpur mandi",
]


def llm_to_event(text):
    lot = re.search(r"[Ll]ot (\d+)", text).group(1)
    words = {"received": "receive", "graded": "grade", "left": "dispatch", "packed": "pack",
             "precooled": "precool", "cancelled": "cancel", "delivered": "deliver", "rejected": "reject"}
    event = next(e for w, e in words.items() if w in text)
    temp = re.search(r"(\d+) C", text)
    return lot, event, {"temp_c": int(temp.group(1))} if temp else {}


class Consignment:
    def __init__(self, lot):
        self.lot, self.state, self.data, self.history = lot, "received", {}, ["received"]

    def guard(self, event):
        if event == "dispatch":
            temp = self.data.get("temp_c")
            if temp is None:
                return "needs a cold room reading before dispatch"
            if temp > MAX_DISPATCH_TEMP:
                return f"needs {MAX_DISPATCH_TEMP} C or colder but the last reading is {temp} C"
        return None

    def apply(self, event, data):
        allowed = TRANSITIONS[self.state]
        if event not in allowed:
            options = ", ".join(allowed) or "nothing because it is final"
            return f"REFUSED {event} from {self.state}. Allowed: {options}"
        self.data.update(data)
        reason = self.guard(event)
        if reason:
            return f"REFUSED {event}: {reason}"
        old, self.state = self.state, allowed[event]
        self.history.append(self.state)
        return f"{old} -> {self.state}"


lots = {}
for text in MESSAGES:
    lot, event, data = llm_to_event(text)
    if event == "receive":
        lots[lot] = Consignment(lot)
        result = "new consignment in state received"
    else:
        result = lots[lot].apply(event, data)
    print(f"  lot {lot}  {event:<9} {result}")

print()
for lot, c in lots.items():
    print(f"lot {lot} final state {c.state}")
    print(f"  history {' > '.join(c.history)}")
```

### 7.2 What You Will See

Save the file as `litchi_states.py` and run `python litchi_states.py`.

```text
  lot 7  receive   new consignment in state received
  lot 7  grade     received -> graded
  lot 7  dispatch  REFUSED dispatch from graded. Allowed: pack, reject, cancel
  lot 7  pack      graded -> packed
  lot 7  precool   packed -> precooled
  lot 7  dispatch  REFUSED dispatch: needs 4 C or colder but the last reading is 6 C
  lot 9  receive   new consignment in state received
  lot 9  cancel    received -> cancelled
  lot 7  precool   precooled -> precooled
  lot 7  dispatch  precooled -> dispatched
  lot 9  pack      REFUSED pack from cancelled. Allowed: nothing because it is final
  lot 7  deliver   dispatched -> delivered

lot 7 final state delivered
  history received > graded > packed > precooled > precooled > dispatched > delivered
lot 9 final state cancelled
  history received > cancelled
```

### 7.3 How the Code Works

1. **TRANSITIONS.** The transition table. Each state lists the events it accepts and where each one leads.
2. **llm_to_event.** The stand in for the LLM. It reads a message and returns the lot and the event and any reading.
3. **Consignment.** Holds the current state and the latest data and the history of one lot.
4. **guard.** Refuses dispatch when there is no cold room reading yet or when the last reading is above 4 C.
5. **apply.** Refuses events the state does not accept and names the allowed ones. Otherwise it checks the guard and moves.

Look at the three refusals. Dispatch from graded was illegal. Dispatch at 6 C failed the guard. Packing a cancelled lot was refused because that state has no way out.

### 7.4 Try These Changes Yourself

1. Add a grade guard so a lot graded C cannot be packed.
2. Add a hold state that a lot enters when a reading is too warm and leaves when it cools.
3. Save each move with the original message so the history explains itself.

---

## 8. Common Mistakes

State machines are old and well understood. Teams still make these mistakes when they add an agent.

### 8.1 Mistakes Teams Make

- Giving the model a tool that can set any status directly.
- Keeping the current state only in the conversation history.
- Allowing final states to change because one case seemed to need it.
- Putting conditions like temperature in the prompt instead of a guard.
- Refusing an event without saying which events are allowed.
- Adding a new state for every small detail until nobody can follow the table.

> **Golden Rule**
> 
> Write the transition table before writing any prompt. If the table is not clear on paper the agent will not make it clear in production.

---

## 9. Interview Questions

These questions check whether you can put an agent safely inside a state machine.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does a state machine define? | The states an item can be in and the allowed moves between them. |
| What is a guard? | A condition that must be true before a transition is allowed. |
| Why should the model not set status directly? | It may skip stages or reopen final states. Code must own the rules. |
| What should the model do instead? | Turn messages into events. Code then checks and applies them. |
| What makes a state final? | It accepts no events. Delivered and cancelled are examples. |
| What should a refused event return? | The reason and the list of events the current state allows. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- A state machine lists states and the legal moves between them.
- The LLM turns messages into events and code decides if they are allowed.
- Guards check conditions at the moment of a move.
- Final states never change and state is stored outside the model.
- Every refusal explains the reason and the allowed moves.

### 10.2 What Comes Next

Workflows with many branches and loops are easier to see as a graph. The next lesson **Graph-Based Orchestration** shows how to describe a whole workflow as nodes and edges.

