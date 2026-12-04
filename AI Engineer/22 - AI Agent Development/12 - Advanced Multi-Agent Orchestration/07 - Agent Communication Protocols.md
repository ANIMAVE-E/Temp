# Agent Communication Protocols

*AI Engineer › AI Agent Development › Advanced Multi-Agent Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-agent-communication-protocols

**Agent Communication** covered what one message should carry. A protocol goes further. It is the agreed set of rules for a whole conversation between agents. The protocol names the message types and the order they may come in. It fixes the fields each version must have and says what to do when something arrives out of order or in an unknown format. Without a protocol each team changes its messages when it likes. The other side either crashes or guesses and a guess is worse because nobody notices. With a protocol the receiver can refuse what breaks the rules and say exactly why.

![A conversation as a state machine. From start comes request then accepted then progress then result. Accepted can also go straight to result. Request and accepted and progress can each end in error](../images/aad-agent-communication-protocols/overview.png)

*Every conversation moves through known steps. Anything else is refused.*

This lesson covers the parts of a protocol and conversations as state machines. It also covers how to change a protocol without breaking the other side. A Python example then handles lab results for mint oil with no protocol and with one.

---

## 1. Understanding Protocols

These words describe the rules agents follow when they talk.

- **Protocol:** The agreed rules for a conversation between agents.
- **Conversation state:** Where a conversation is now such as accepted or in progress.
- **Allowed transition:** A message type that may follow the current state.
- **Version:** A number on each message that says which set of fields it uses.
- **Backward compatibility:** Accepting older versions while newer ones roll out.
- **Adapter:** Code that converts an older or newer message into the shape the receiver uses.

> 💡 **Think of It Like This**
> 
> Think of registered post at the head post office in Rampur. A parcel is booked and then dispatched and then delivered or returned. A delivery slip for a parcel that was never booked is treated as suspicious.
> 
> When the department brings in a new form the counters accept both forms for a few months. A form they have never seen is sent back with a note and not filled in by guesswork.
> 
> **Booked then dispatched then delivered is the allowed order. Accepting both forms is backward compatibility. Sending back an unknown form is refusing an unsupported version.**

---

## 2. A Real Story: The Lots Rejected at Zero

The area around Rampur grows a great deal of mint. Farmers distil the leaves into mint oil and sell it to traders who test the menthol content.

### 2.1 The Setup

A mint oil trader in Rampur used a buying agent and a lab agent. Owner Shakeel Ahmed wanted lots priced as soon as the lab finished. Developer Farah Siddiqui let the lab team own the lab agent. The buying agent bought a lot when menthol was at least 70 percent.

### 2.2 What Went Wrong

The lab team renamed menthol_pct to menthol_percent in a tidy up. They told nobody and added no version. The buying agent looked for the old field and found nothing. Its code treated a missing value as zero and rejected every lot for two days.

Eleven farmers had good oil turned away. Most sold it in the open market at a lower rate. In the same week a result arrived for a lot the lab had never accepted. It came from an old test and the buying agent bought on it anyway.

![The lab agent sends v2 with menthol_percent. The buying agent looks for menthol_pct and finds nothing. It treats it as 0 and good lots are rejected](../images/aad-agent-communication-protocols/renamed-field.png)

*A renamed field and a default of zero turned good oil into rejects.*

### 2.3 Agreeing a Protocol

Farah wrote down the rules both agents had to follow.

> 💡 **Step by Step**
> 
> - Every message carried a version number.
> - The buying side supported versions 1 and 2 and an adapter mapped both to one shape.
> - An unknown version was refused with an error sent back to the lab.
> - Conversations had to go request then accepted then result. Anything out of order was refused.
> - A missing field was an error and never a zero.

---

## 3. Parts of a Protocol

A protocol can be written on one page. These parts cover most needs.

| Part | What It Says | Mint Oil Example |
|---|---|---|
| Message types | The kinds of message allowed | request and accepted and progress and result and error |
| Allowed order | Which type may follow which | result only after accepted |
| Fields per version | Required fields and their types | v1 menthol_pct and v2 menthol_percent |
| Errors | How a refusal is sent and what it says | Version 3 is not supported |
| Timeouts | How long to wait for each step | Result within two hours of accepted |
| Retries | How to resend safely | Same task ID so repeats are ignored |

### 3.1 Writing the Fields as a Schema

The fields for each version are best written as code that both teams import and test against. A Pydantic model per message version does this well. A missing or renamed field then fails validation at the door instead of turning into a zero deep inside the buying agent. It needs `pip install pydantic` first.

```python
from typing import Literal

from pydantic import BaseModel, ValidationError


class ResultV1(BaseModel):
    v: Literal[1]
    type: Literal["result"]
    task: str
    menthol_pct: float


class ResultV2(BaseModel):
    v: Literal[2]
    type: Literal["result"]
    task: str
    menthol_percent: float


good = ResultV2.model_validate({"v": 2, "type": "result", "task": "L-77", "menthol_percent": 72.5})
print("v2 ok", good.menthol_percent)

try:
    ResultV1.model_validate({"v": 1, "type": "result", "task": "L-77", "menthol_percent": 72.5})
except ValidationError as e:
    err = e.errors()[0]
    print("v1 refused", err["type"], err["loc"])
```

It prints the two lines below. The version 1 model refuses the renamed field and names exactly what is missing.

```text
v2 ok 72.5
v1 refused missing ('menthol_pct',)
```

Other teams write the same rules as JSON Schema or Protocol Buffers. The tool matters less than the habit. The schema lives in one shared place and a change to it is reviewed by both sides.

---

## 4. Conversations as State Machines

Treat each conversation as a small state machine with a current state.

- **Track the state:** Store the last accepted message type for each task ID.
- **Check each arrival:** Accept a message only if its type is allowed after the current state.
- **Refuse out of order messages:** A result before acceptance may be stale or for another task.
- **End cleanly:** A result or an error closes the conversation. Later messages for it are refused.

> **Golden Rule**
> 
> Never fill a missing field with a default value. Refuse the message and tell the sender what is missing.

---

## 5. Changing a Protocol Safely

Protocols change. The aim is that no change surprises the other side.

![v1 and v2 and v3 messages reach a version check. Supported versions go to an adapter that maps them to one shape for the buying agent. An unsupported version goes back to the sender as an error](../images/aad-agent-communication-protocols/versions.png)

*Old and new versions both work. Unknown versions fail loudly.*

- **Version every message:** The receiver should never guess which format it holds.
- **Support two versions during a change:** Give the other side time to move.
- **Use adapters:** Convert every supported version into one internal shape.
- **Refuse unknown versions loudly:** An error is better than a silent guess.
- **Agree changes first:** The owner of each agent signs off before a field is renamed.

Standard protocols exist for some of these needs. **Model Context Protocol (MCP)** covers how agents reach tools and data. **Agent-to-Agent Communication (A2A)** covers how independent agents talk. Both come later in this course.

---

## 6. Apply a Protocol in Python

This example sends messages about three lots of mint oil. One result uses version 2 field names. Another arrives for a lot the lab never accepted and a third uses an unknown version 3. The buying side reads them once with no protocol and once with one.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
MIN_MENTHOL = 70
SUPPORTED = {1, 2}
ALLOWED = {
    None: {"request"},
    "request": {"accepted", "error"},
    "accepted": {"progress", "result", "error"},
    "progress": {"progress", "result", "error"},
}

MESSAGES = [
    {"v": 1, "type": "request", "task": "L-77"},
    {"v": 1, "type": "accepted", "task": "L-77"},
    {"v": 2, "type": "result", "task": "L-77", "menthol_percent": 72.5},
    {"v": 1, "type": "request", "task": "L-80"},
    {"v": 1, "type": "result", "task": "L-80", "menthol_pct": 74.0},
    {"v": 1, "type": "request", "task": "L-79"},
    {"v": 1, "type": "accepted", "task": "L-79"},
    {"v": 3, "type": "result", "task": "L-79", "menthol": {"value": 71.0}},
]


def to_internal(msg):
    if msg["v"] == 2 and "menthol_percent" in msg:
        msg = dict(msg, menthol_pct=msg["menthol_percent"], v=1)
    return msg


def decide(pct):
    return f"menthol {pct} so the lot is {'bought' if pct >= MIN_MENTHOL else 'rejected'}"


print("== no protocol")
for msg in MESSAGES:
    if msg["type"] == "result":
        print(f"  {msg['task']} result   {decide(msg.get('menthol_pct', 0))}")
print()
print("== with a protocol")
state = {}
for msg in MESSAGES:
    task, kind = msg["task"], msg["type"]
    if msg["v"] not in SUPPORTED:
        print(f"  {task} {kind:<8} refused: version {msg['v']} is not supported so an error goes back")
        continue
    if kind not in ALLOWED.get(state.get(task), set()):
        print(f"  {task} {kind:<8} refused: {kind} is not allowed after {state.get(task)}")
        continue
    state[task] = kind
    if kind == "result":
        msg = to_internal(msg)
        print(f"  {task} {kind:<8} {decide(msg['menthol_pct'])}")
    else:
        print(f"  {task} {kind:<8} ok")
```

### 6.2 What You Will See

Save the file as mint_protocol.py and run `python mint_protocol.py`.

```text
== no protocol
  L-77 result   menthol 0 so the lot is rejected
  L-80 result   menthol 74.0 so the lot is bought
  L-79 result   menthol 0 so the lot is rejected

== with a protocol
  L-77 request  ok
  L-77 accepted ok
  L-77 result   menthol 72.5 so the lot is bought
  L-80 request  ok
  L-80 result   refused: result is not allowed after request
  L-79 request  ok
  L-79 accepted ok
  L-79 result   refused: version 3 is not supported so an error goes back
```

### 6.3 How the Code Works

1. **ALLOWED.** The state machine. Each state lists the message types that may follow it.
2. **SUPPORTED.** The versions the buying side accepts.
3. **to_internal.** The adapter. It maps version 2 field names to the version 1 shape the buying side uses inside.
4. **The no protocol loop.** Reads menthol_pct and uses zero when it is missing.
5. **The protocol loop.** Checks the version and the order and converts results before deciding.

Look at lot L-77. With no protocol it was rejected at zero. With the protocol the adapter read 72.5 percent and the lot was bought. Lot L-80 was bought from a result that came without acceptance in the first run and refused in the second. Lot L-79 was rejected at zero in the first run and refused with a clear error in the second.

### 6.4 Try These Changes Yourself

1. Add an accepted message for L-80 before its result and see it go through.
2. Add version 3 to SUPPORTED with an adapter for its nested field.
3. Send a progress message after a result and see it refused.

---

## 7. Common Mistakes

Protocol mistakes usually come from one side changing alone.

### 7.1 Mistakes Teams Make

- Sending messages with no version.
- Renaming fields without telling the other side.
- Treating a missing field as zero or empty.
- Accepting messages in any order.
- Dropping unknown messages silently.
- Supporting only the newest version during a change.

> **Golden Rule**
> 
> Agree every protocol change with the owners of both agents before it ships. A one sided change breaks the other side quietly.

---

## 8. Interview Questions

These questions check whether you can design agent protocols.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is an agent protocol? | The agreed rules for a whole conversation between agents. |
| Why track conversation state? | To refuse messages that arrive out of order. |
| Why version every message? | So the receiver knows which fields to expect. |
| What does an adapter do? | Converts supported versions into one shape. |
| What should happen to an unknown version? | It is refused with an error sent back. |
| What should a missing field cause? | An error and never a default value. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- A protocol fixes message types and their order and fields.
- Track each conversation as a state machine.
- Version every message and use adapters.
- Refuse unknown versions and out of order messages.
- Never default a missing field.

### 9.2 What Comes Next

A message that follows the protocol can still carry a wrong answer. The next lesson **Agent Result Validation** covers checking the answers agents send back.

