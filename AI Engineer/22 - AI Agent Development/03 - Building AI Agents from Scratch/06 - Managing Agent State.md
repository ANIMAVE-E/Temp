# Managing Agent State

*AI Engineer › AI Agent Development › Building AI Agents from Scratch* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-managing-agent-state

Earlier you learned what state is and why it differs from context. This lesson is about the code. Where does the state live in your runtime? Who is allowed to change it? How do you look back at what it was ten steps ago? Sloppy state code is behind many of the strangest agent bugs because the agent acts on facts that are wrong or out of date.

![An event such as payment received goes into an apply function together with the current state version. The function checks the rules and either returns a new state version that is saved in a snapshot log or rejects the event with a reason](../images/aad-managing-agent-state/overview.png)

*Every change goes through one function. It either produces a new version or rejects the change.*

You will build a small state manager that makes wrong states hard to reach and easy to debug.

---

## 1. Understanding State Management

State management is the set of rules for how state is stored and changed and read back.

### 1.1 What Goes Wrong Without It

In a quick prototype state ends up everywhere. A flag in one function and a list in another and a value in a global variable. Each part of the code changes what it likes. Soon two variables disagree and nobody can say which one is right.

### 1.2 The Core Idea

Keep all the state of one run in one object. Change it only by sending a named event to one function. That function checks the rules and returns a new version. Save every version so you can look back.

> 💡 **Think of It Like This**
> 
> Think of an old bank passbook from a branch in Dehradun. Every deposit and withdrawal is written as a new line. Old lines are never erased. The balance is worked out from the lines.
> 
> Only the teller can write in it and only after checking the rules. A withdrawal larger than the balance is refused at the counter. Years later you can open the passbook and see exactly what the balance was on any date.
> 
> **The passbook is the state with its event log. The teller is the apply function. The counter rules are the checks that reject bad events.**

---

## 2. A Real Story: The Wrong Room Confirmation

Booking agents handle money and promises so state bugs there hurt real guests.

### 2.1 The Setup

Ankit runs the tech for a group of homestays in Dehradun. Their booking agent chats with guests and holds a room and takes payment and sends a confirmation. Meera Rawat books two nights in the Deodar 2 room at ₹3,200 a night.

### 2.2 What Went Wrong

Meera paid half and her payment page timed out. A retry path in the code set a global booked flag to yes. Another function built the confirmation from a room variable that still held the name of a room from an earlier guest. Meera got a confirmation for the wrong room with half the money unpaid. Nobody could rebuild the sequence of events because nothing had been recorded.

### 2.3 The Fix

Ankit moved everything about a booking into one state object per run. Every change now goes through a single apply function with clear rules. A snapshot is saved after every change.

![Comparison of scattered variables that sent a wrong room confirmation with half the money unpaid against one state object that blocks confirmation while money is due and keeps a snapshot of every change](../images/aad-managing-agent-state/state-compare.png)

*The agent logic stayed the same. Only the state handling changed.*

> 💡 **Step by Step**
> 
> - Guest details arrive. Version 1 records Meera and two nights.
> - A room is held. Version 2 records Deodar 2 at ₹3,200 and ₹6,400 is due.
> - Half the money arrives. Version 3 shows ₹3,200 still due.
> - A confirm event comes too early. The apply function refuses it and gives the reason.
> - The rest of the money arrives. Version 4 marks the booking as paid.
> - The confirm event is accepted now. Version 5 is confirmed for the right room.

---

## 3. Designing the State Object

A good state object is small and clearly grouped. Each field has one meaning.

![The BookingState object groups inputs and choices and progress and the event log. The amount due is shown separately because it is worked out when needed and not stored](../images/aad-managing-agent-state/shape.png)

*Four groups are stored. Values that can be worked out are not stored at all.*

These rules keep the shape healthy.

- **One object per run:** Never share state between users or runs through global variables.
- **Group by meaning:** Inputs from the user and choices made and progress so far and the event log.
- **Store facts and not results of sums:** Keep nights and rate and paid. Work out the amount due when you need it so it can never be out of date.
- **Plain values only:** Strings and numbers and lists that turn into JSON easily so the state can be saved and loaded.

---

## 4. Changing State Safely

The apply function is the only door into the state. Three habits make that door safe.

- **Named events:** Every change has a name such as room held or payment received. Names make the event log readable and stop code from changing fields in random ways.
- **Rules at the door:** The apply function checks each event before accepting it. A booking cannot be confirmed while money is due. Payment cannot be taken before a room is held. A refused event returns a clear reason the agent can act on.
- **New version every time:** Apply returns a fresh copy and leaves the old version untouched. Each version is saved as a snapshot. This makes it easy to look back and to resume after a restart.

| Habit | What It Prevents |
|---|---|
| Named events | Hidden changes from anywhere in the code |
| Rules at the door | Impossible states such as confirmed but unpaid |
| New version every time | Lost history and no way to debug |

> **Golden Rule**
> 
> Let only one function change the state. When a bug appears there is exactly one place to look.

---

## 5. Build a State Manager in Python

Here is Ankit's booking state with an apply function and a store that keeps every version as JSON. The program replays Meera's booking including the early confirm that gets blocked.

### 5.1 The Full Code

```python
import copy
import json
from dataclasses import asdict, dataclass, field


@dataclass
class BookingState:
    run_id: str
    guest: str = ""
    nights: int = 0
    room: str = ""
    rate: int = 0
    paid: int = 0
    status: str = "collecting"
    events: list = field(default_factory=list)


def amount_due(state):
    return state.nights * state.rate - state.paid


def apply(state, event, data):
    new = copy.deepcopy(state)
    if event == "guest_details":
        new.guest, new.nights = data["guest"], data["nights"]
    elif event == "room_held":
        new.room, new.rate, new.status = data["room"], data["rate"], "room_held"
    elif event == "payment_received":
        if new.status != "room_held":
            raise ValueError(f"cannot take payment while status is {new.status}")
        if data["amount"] > amount_due(new):
            raise ValueError(f"payment of ₹{data['amount']} is more than the ₹{amount_due(new)} due")
        new.paid += data["amount"]
        if amount_due(new) == 0:
            new.status = "paid"
    elif event == "confirmed":
        if new.status != "paid":
            raise ValueError(f"cannot confirm while status is {new.status} and ₹{amount_due(new)} is still due")
        new.status = "confirmed"
    else:
        raise ValueError(f"unknown event {event}")
    new.events.append(event)
    return new


class StateStore:
    def __init__(self, first):
        self.snapshots = [json.dumps(asdict(first))]

    def current(self):
        return BookingState(**json.loads(self.snapshots[-1]))

    def save(self, state):
        self.snapshots.append(json.dumps(asdict(state)))

    def at(self, version):
        return BookingState(**json.loads(self.snapshots[version]))


if __name__ == "__main__":
    store = StateStore(BookingState(run_id="DVH-5521"))
    steps = [
        ("guest_details", {"guest": "Meera Rawat", "nights": 2}),
        ("room_held", {"room": "Deodar 2", "rate": 3200}),
        ("payment_received", {"amount": 3200}),
        ("confirmed", {}),
        ("payment_received", {"amount": 3200}),
        ("confirmed", {}),
    ]
    for event, data in steps:
        try:
            state = apply(store.current(), event, data)
        except ValueError as error:
            print(f"  blocked   {event:17} {error}")
            continue
        store.save(state)
        print(f"  version {len(store.snapshots) - 1} {event:17} status {state.status:10} due ₹{amount_due(state)}")

    print()
    old = store.at(3)
    print(f"Looking back at version 3: status {old.status} with ₹{amount_due(old)} due")
    restored = store.current()
    print(f"Restored after a restart: {restored.guest} in {restored.room} is {restored.status}")
    print("Event log:", restored.events)
```

### 5.2 What You Will See

Save the file as `booking_state.py` and run `python booking_state.py`.

```text
  version 1 guest_details     status collecting due ₹0
  version 2 room_held         status room_held  due ₹6400
  version 3 payment_received  status room_held  due ₹3200
  blocked   confirmed         cannot confirm while status is room_held and ₹3200 is still due
  version 4 payment_received  status paid       due ₹0
  version 5 confirmed         status confirmed  due ₹0

Looking back at version 3: status room_held with ₹3200 due
Restored after a restart: Meera Rawat in Deodar 2 is confirmed
Event log: ['guest_details', 'room_held', 'payment_received', 'payment_received', 'confirmed']
```

### 5.3 How the Code Works

1. **BookingState.** One dataclass holds everything about one booking run.
2. **amount_due.** Worked out from nights and rate and paid every time it is needed.
3. **apply.** Copies the state and handles one named event. It raises an error with a reason when a rule is broken. Payment is refused before a room is held and also when it is more than the amount due so the balance can never go below zero.
4. **StateStore.** Saves each version as a JSON snapshot. `current` loads the latest and `at` loads any earlier version.
5. **The restore.** `current` rebuilds the booking from its last JSON snapshot. Here the snapshots sit in a Python list. In a real system you would write each one to a file or a database such as Postgres or Redis so the booking really survives a process restart.

### 5.4 Try These Changes Yourself

1. Send a payment before the room is held and read the reason it is refused.
2. Add a cancelled event that is allowed only before the booking is confirmed.
3. Print every snapshot in the store to see the whole history of the booking.
4. Send a payment of ₹5,000 after the first half is paid and read why it is refused.

---

## 6. Common Mistakes

These habits creep in during quick prototypes and then stay for months.

### 6.1 Mistakes Teams Make

- Keeping booking or order details in global variables shared by every chat.
- Letting many functions change state fields directly.
- Storing totals that can drift away from the numbers they came from.
- Overwriting state in place so no earlier version can be checked.
- Putting objects in state that cannot be saved as JSON.

> **Golden Rule**
> 
> Save a snapshot after every change. When a user complains you can replay the exact versions their run went through.

---

## 7. Interview Questions

State design questions show whether you can build agents that are safe to run for real users.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why keep state in one object per run? | So runs never share data and every fact has one home. |
| Why change state through named events? | So every change is checked and logged and easy to read later. |
| What should the apply function do with a bad event? | Refuse it and return a clear reason without changing the state. |
| Why not store the amount due? | It can be worked out from other fields and a stored copy can go out of date. |
| What do snapshots give you? | A way to look back at any version and to resume after a restart. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- Keep all state for one run in one object.
- Change it only through named events sent to one apply function.
- Check the rules before accepting any event.
- Work out derived values instead of storing them.
- Save a new snapshot after every change.
- Use plain values so state can be saved as JSON.

### 8.2 What Comes Next

State changes after every step of the agent. In the next lesson **Implementing Execution Steps** you will define what a step is and run each one safely.

