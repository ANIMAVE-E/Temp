# Shared Memory in Multi-Agent Systems

*AI Engineer › AI Agent Development › Agent Memory and State Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-shared-memory-in-multi-agent-systems

When several agents work on one job they need a common place to keep what they know. A venue agent books the hall and a catering agent plans the food and a guest list agent tracks who is coming. Each one needs facts the others produce. A shared memory lets them work from the same picture. It also brings problems that a single agent never has. Two agents can overwrite each other. One agent can change a fact it has no business touching. Another can keep working from a value that changed an hour ago.

![The venue and catering and guest list and decor agents all read and write a shared board for one wedding. The board keeps a change log and sends alerts to readers](../images/aad-shared-memory-in-multi-agent-systems/overview.png)

*Four agents share one board. It logs every change and tells readers when something they use has changed.*

This lesson explains how agents share memory safely. You will learn to name who may write each field and to use versions so no update is lost. You will also learn to alert readers when a value changes and to keep a log of every change. At the end you will run an open board and a guarded board in Python with the same four agents.

---

## 1. Understanding Shared Memory

These words describe memory that several agents use together.

- **Shared memory:** A store that several agents read and write while working on the same job. It is often called a blackboard.
- **Writer:** An agent allowed to change a field. Most fields should have exactly one.
- **Version:** A number that goes up each time a field changes.
- **Lost update:** Two agents read the same value and both write back. The first change is silently lost.
- **Compare and set:** A write that succeeds only if the field is still at the version the agent read.
- **Change alert:** A message sent to agents that use a field when its value changes.

> 💡 **Think of It Like This**
> 
> Think of the train display board at a busy railway station. Many people use it. Announcers read it and porters read it and passengers read it. Only the control room can change a platform number.
> 
> When the control room moves a train to another platform a bell rings and the announcer reads the new number aloud. Every change is also written in the control room's register with the time.
> 
> **The display board is shared memory. Only the control room writes platform numbers. A bell ringing is a change alert and the register is the change log.**

---

## 2. A Real Story: The Budget That Was Spent Twice

Weddings in Belagavi often have hundreds of guests and many vendors. Planners juggle the hall and the food and the decoration on a fixed budget.

### 2.1 The Setup

A wedding planning firm in Belagavi uses four agents for each wedding. A venue agent and a catering agent and a decor agent and a guest list agent. They share one board that holds the budget left and the guest count and the plates ordered and the venue status. For the Patil family wedding the board started with Rs 8,00,000 left and 350 guests.

### 2.2 What Went Wrong

Both the venue agent and the catering agent read the budget at the start. Venue booked the hall for three lakh rupees and wrote the new total. Catering then ordered food for two and a half lakh and wrote its total from the old reading. So the board showed far more money left than there was. On that basis the family approved extra flower work. Meanwhile decor changed the guest count to 400 after reading a cousin's message. Later the guest agent set it to 420. Catering had planned 350 plates and never looked again. At the reception seventy guests waited while more food was cooked.

![Comparison of an open board and a guarded board. On the open board venue and catering spent from the same old budget so it showed too much money left and the decor agent changed the guest count and catering never heard it went up. On the guarded board the second budget write was refused and read again so the true amount showed and only the guest agent could change the count and catering was alerted and raised plates to 430](../images/aad-shared-memory-in-multi-agent-systems/board-compare.png)

*Same agents and same board. Only the guarded board stayed correct.*

### 2.3 Guarding the Board

Planner Savita Patil asked the team to make the board refuse unsafe writes and to tell agents about changes.

> 💡 **Step by Step**
> 
> - Each field lists the agents that may write it. Only the guest list agent may change the guest count.
> - Every field carries a version number.
> - Venue writes its new budget from version 1 and the field moves to version 2.
> - Catering tries to write from version 1. It is refused because the field is now at version 2.
> - Catering reads Rs 5,00,000 again and takes off its Rs 2,50,000. The budget left becomes Rs 2,50,000 as version 3.
> - An attempt by decor to change the guest count is refused.
> - When the guest agent sets 420 an alert reaches catering and plates go up to 430.

---

## 3. What Goes in Shared Memory

Put only what more than one agent needs on the shared board. Each agent can keep its own working notes elsewhere.

| Field | Who May Write | Who Reads |
|---|---|---|
| Budget left | Venue and catering and decor with versioned writes | All agents |
| Guest count | Guest list agent | Catering and venue |
| Plates ordered | Catering agent | Guest list agent and the planner |
| Venue status | Venue agent | All agents |
| Wedding date | The planner only | All agents |

Scope the board to one job. Each wedding gets its own board as **Memory Isolation Between Users** described. Agents working on the Patil wedding never see another family's budget.

---

## 4. Lost Updates and Versions

A lost update happens when two agents start from one reading and each writes back a change based on it. The second write wipes out the first.

![Both agents read the budget at version 1. Venue writes its new total as version 2. Catering tries to write from version 1 and is refused. It reads version 2 again and writes its total as version 3](../images/aad-shared-memory-in-multi-agent-systems/versions.png)

*A write from an old version is refused. The agent reads again and writes from the new value.*

- **Read the version with the value:** Every read returns both.
- **Write only from the version you read:** The board refuses the write if the version has moved.
- **Read and try again:** A refused agent reads the new value and works out its change again.
- **Use spend requests for counters:** Some teams send spend Rs 2,50,000 to one budget owner instead of letting agents write the total.

> **Golden Rule**
> 
> Every write to shared memory must say which version it was based on. A write from an old version must be refused.

You rarely write this check by hand in production. Stores and frameworks already provide it.

- **Databases:** A conditional update such as `UPDATE board SET value = ?, version = version + 1 WHERE key = ? AND version = ?` changes one row only if the version still matches. MongoDB does the same with a version in the filter of `find_one_and_update`. Redis offers `WATCH` with a transaction.
- **LangGraph:** When two nodes run in the same step and both write one state key without a reducer the graph raises `InvalidUpdateError` instead of losing an update. A reducer such as `Annotated[list, operator.add]` tells it how to merge both writes. Recording each spend in a list and summing it is safer than both agents writing a total.

---

## 5. Writers and Change Alerts

Versions stop lost updates. Writers and alerts stop the other two problems.

- **One writer where possible:** A field with one writer can never be overwritten by mistake.
- **Refuse other writers:** The board checks the writer list on every write and logs the refusal.
- **Ask the owner:** An agent that thinks a value is wrong sends a request to the owner instead of changing it.
- **Alert readers:** Agents that use a field subscribe to it. A change sends them the new value so they can redo their work.

In the story the decor agent should have sent the cousin's message to the guest list agent. That agent would then check it and update the count.

> **Golden Rule**
> 
> Give each shared field one owner where possible. Other agents ask the owner instead of writing the field themselves.

---

## 6. Keep a Change Log

When several agents change one board it can be hard to tell how a value got there. A log answers that.

- **Record every write:** The agent and field and old value and new value and version and time.
- **Record every refusal:** Refused writes show which agents are trying to do things they should not.
- **Never edit the log:** It only grows. A mistake is fixed by a new write and not by changing history.
- **Use it to replay:** The board at any moment can be rebuilt from the log.

---

## 7. Build a Guarded Board in Python

This example runs the Patil wedding on an open board and then on a guarded board with writer lists and versions and alerts.

### 7.1 The Full Code

```python
WRITERS = {"budget_left": {"venue", "catering", "decor"}, "guest_count": {"guests"}, "plates": {"catering"}, "venue": {"venue"}}


def inr(n):
    s = str(n)
    head, tail = s[:-3], s[-3:]
    parts = []
    while len(head) > 2:
        parts.insert(0, head[-2:])
        head = head[:-2]
    if head:
        parts.insert(0, head)
    return ",".join(parts + [tail])


class NaiveBoard:
    def __init__(self, data):
        self.data = dict(data)

    def read(self, key):
        return self.data[key], 0

    def write(self, agent, key, value, version=None):
        self.data[key] = value
        return True


class SafeBoard:
    def __init__(self, data):
        self.data = {k: (v, 1) for k, v in data.items()}
        self.log = []
        self.subscribers = {}

    def read(self, key):
        return self.data[key]

    def write(self, agent, key, value, version):
        if agent not in WRITERS[key]:
            self.log.append(f"{agent} tried to write {key} which only {', '.join(sorted(WRITERS[key]))} may write so it was refused")
            return False
        current, ver = self.data[key]
        if ver != version:
            self.log.append(f"{agent} wrote {key} from version {version} but it is now {ver} so it must read again")
            return False
        self.data[key] = (value, ver + 1)
        shown = f"Rs {inr(value)}" if key == "budget_left" else value
        self.log.append(f"{agent} set {key} to {shown} as version {ver + 1}")
        for callback in self.subscribers.get(key, []):
            callback(value)
        return True

    def subscribe(self, key, callback):
        self.subscribers.setdefault(key, []).append(callback)


def spend(board, agent, amount, first_read=None):
    value, ver = first_read or board.read("budget_left")
    while not board.write(agent, "budget_left", value - amount, ver):
        value, ver = board.read("budget_left")
    return value - amount


START = {"budget_left": 800000, "guest_count": 350, "plates": 350, "venue": "not booked"}

print("Naive board: every agent reads and writes any field")
b = NaiveBoard(START)
venue_read = b.read("budget_left")
catering_read = b.read("budget_left")
b.write("venue", "budget_left", venue_read[0] - 300000)
b.write("catering", "budget_left", catering_read[0] - 250000)
b.write("decor", "guest_count", 400)
b.write("guests", "guest_count", 420)
print(f"  budget left Rs {inr(b.data['budget_left'])} though Rs {inr(550000)} was spent from Rs {inr(800000)}")
print(f"  guest count {b.data['guest_count']}  plates still {b.data['plates']}")
print()

print("Safe board: named writers per field and versioned writes and change alerts")
s = SafeBoard(START)
s.subscribe("guest_count", lambda n: s.write("catering", "plates", n + 10, s.read("plates")[1]))
venue_read = s.read("budget_left")
catering_read = s.read("budget_left")
spend(s, "venue", 300000, venue_read)
spend(s, "catering", 250000, catering_read)
s.write("decor", "guest_count", 400, s.read("guest_count")[1])
s.write("guests", "guest_count", 420, s.read("guest_count")[1])
for line in s.log:
    print(f"  {line}")
print(f"  budget left Rs {inr(s.read('budget_left')[0])}  guest count {s.read('guest_count')[0]}  plates {s.read('plates')[0]}")
```

### 7.2 What You Will See

Save the file as `shared_board.py` and run `python shared_board.py`.

```text
Naive board: every agent reads and writes any field
  budget left Rs 5,50,000 though Rs 5,50,000 was spent from Rs 8,00,000
  guest count 420  plates still 350

Safe board: named writers per field and versioned writes and change alerts
  venue set budget_left to Rs 5,00,000 as version 2
  catering wrote budget_left from version 1 but it is now 2 so it must read again
  catering set budget_left to Rs 2,50,000 as version 3
  decor tried to write guest_count which only guests may write so it was refused
  guests set guest_count to 420 as version 2
  catering set plates to 430 as version 2
  budget left Rs 2,50,000  guest count 420  plates 430
```

### 7.3 How the Code Works

1. **WRITERS.** The agents allowed to write each field.
2. **NaiveBoard.** Accepts every write from every agent with no versions.
3. **SafeBoard.** Checks the writer list and the version on each write. It logs every write and refusal and calls subscribers.
4. **spend.** Writes the new budget and reads again until the write is accepted.
5. **subscribe.** The catering agent listens to guest count and raises plates to the count plus ten spare.
6. **inr.** Prints rupees in the Indian style with lakhs.

### 7.4 Try These Changes Yourself

1. Add decor to the guest count writers and see the refusal turn into a wrong count.
2. Let the decor agent spend Rs 1,00,000 from the first budget reading and check the final budget.
3. Add a subscriber on the budget that warns the planner when less than Rs 1,00,000 is left.

---

## 8. Common Mistakes

Shared memory bugs are timing bugs. They may not show up in testing and then appear on a busy day.

### 8.1 Mistakes Teams Make

- Letting every agent write every field.
- Writing totals back with no version check.
- Letting agents work from values they read long ago without alerts.
- Putting each agent's private notes on the shared board.
- Sharing one board across many jobs or customers.
- Keeping no log so nobody can say which agent changed a value.

> **Golden Rule**
> 
> Test shared memory with agents writing at the same moment. Every update must survive and every reader must hear about every change.

---

## 9. Interview Questions

These questions check whether you can make several agents share memory safely.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a lost update? | Two agents read the same value and both write back so the first change is lost. |
| How do versions prevent it? | A write is accepted only if the field is still at the version the agent read. |
| Why name writers for each field? | So agents cannot overwrite facts they do not own. |
| How do readers learn about changes? | They subscribe to the fields they use and get an alert on every change. |
| Why keep a change log? | To see who changed what and when and to rebuild the board at any moment. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- Shared memory holds only what more than one agent needs.
- Name the writers of every field and refuse all others.
- Write from a version and read again when refused.
- Alert readers when a field they use changes.
- Keep a log that only grows.

### 10.2 What Comes Next

You have now seen every kind of agent memory. The last lesson **Designing a Memory Architecture** puts them all together into one design for a real agent.

