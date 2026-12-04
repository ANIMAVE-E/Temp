# Managing Conversation State

*AI Engineer › AI Agent Development › Voice and Multimodal Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-managing-conversation-state

A booking call collects facts one by one. The caller gives a place and then a date and then changes the number of people halfway through. Sometimes the line goes quiet or drops. The caller may ask the agent to repeat itself. **Conversation state** is the record of where the call stands. It holds each fact the agent has collected and whether the caller has confirmed it. It also keeps the last question asked and how many times the agent has had to ask again. Keeping that record outside the model makes corrections and repeats and dropped calls easy to handle.

![The caller's words are understood into named slots. The state is saved for this call. The agent picks the next question and speaks it and remembers it](../images/aad-managing-conversation-state/overview.png)

*The state is the single truth about the call.*

This lesson covers what to keep in state and how to handle corrections and repeats and silence. It also covers dropped calls and handing over to staff. A Python example then runs a room booking call that drops halfway and resumes.

---

## 1. Understanding Conversation State

These words describe how a voice agent tracks a call.

- **Conversation state:** A record of everything the call has settled so far.
- **Slot:** One fact the agent needs such as place or date or number of people.
- **Confirmed flag:** A mark that the caller has agreed the value is right.
- **Last question:** The question the agent asked most recently. It is used to repeat and to ask again.
- **Reprompt:** Asking again when the caller says nothing.
- **Resume:** Carrying on a call from saved state after it drops.

> 💡 **Think of It Like This**
> 
> Think of the reception clerk at a lodge in Nagapattinam during the feast season. He keeps a booking card next to the phone. He writes each detail in pencil and inks it only when the guest says yes. If the guest changes the number of people he rubs out the old one.
> 
> If the line cuts he clips the card to that phone number. When the guest calls back he reads the card and carries on.
> 
> **The card is the conversation state and each line on it is a slot. Inking is the confirmed flag. Clipping the card to the number is saving state so the call can resume.**

---

## 2. A Real Story: Four People or Five

Nagapattinam is a coastal district in Tamil Nadu. Pilgrims fill its lodges for the feast at the Velankanni shrine every year.

### 2.1 The Setup

A lodge group in Nagapattinam took room bookings through a voice agent. Owner Antony Selvam wanted calls answered through the busy feast weeks. Developer Sahaya Mary Arul kept no separate state. The model read the full transcript of the call each turn and worked out the booking from it.

### 2.2 What Went Wrong

Callers often corrected themselves. The transcript then held four people and five people and the model sometimes picked the wrong one. When a caller asked the agent to repeat itself the model wrote a fresh answer that did not match the first. Silence made it ask the same question again and again with no limit.

Mobile signal near the coast was weak and calls dropped often. Every dropped call started again from zero. Over the feast 45 rooms were booked for the wrong number of guests.

![Only the raw transcript was kept. Four and five were both in the history. Dropped calls started from zero. 45 rooms were booked for the wrong size](../images/aad-managing-conversation-state/transcript-only.png)

*A transcript is a record of words and not of decisions.*

### 2.3 Keeping Real State

Sahaya Mary added a state record for every call.

> 💡 **Step by Step**
> 
> - Each fact went into a named slot with a confirmed flag.
> - A correction replaced the slot value and the agent said what changed.
> - The last question was saved so repeats used the same words.
> - After two silent reprompts the call went to staff.
> - State was saved against the caller's phone number after every turn.
> - A returning caller heard what the agent already had and carried on.

---

## 3. What to Keep in State

Keep the decisions and not just the words.

| Field | Example | Why |
|---|---|---|
| Slots | place Velankanni and date 14 December | Facts the task needs |
| Confirmed flags | guests confirmed yes | Only act on agreed values |
| Last question | How many people? | Repeat and reprompt the same way |
| Reprompt count | 1 | Hand over after a limit |
| Status | collecting or booked or handed to staff | Know what happens next |
| Caller id | Phone number | Resume dropped calls |

> **Golden Rule**
> 
> Keep the booking facts in named slots outside the model. A transcript full of corrections is not a reliable record of what the caller wants.

### 3.1 Where the Model Fits

In the example later in this lesson a small rule based reader fills the slots. In a real agent the model does that job. Ask it each turn for a structured slot update rather than a free reply. Your code checks the update and applies it to the state. Put the current state into the prompt every turn so the model knows what is already settled.

```python
from pydantic import BaseModel, Field, ValidationError


class SlotUpdate(BaseModel):
    place: str | None = None
    date: str | None = None
    guests: int | None = Field(default=None, ge=1, le=20)
    is_correction: bool = False


state = {"place": "Velankanni", "date": "14 December", "guests": 4}
model_reply = '{"guests": 5, "is_correction": true}'
update = SlotUpdate.model_validate_json(model_reply)
for name, value in update.model_dump(exclude_none=True, exclude={"is_correction"}).items():
    state[name] = value
print(state, "correction" if update.is_correction else "new detail")

try:
    SlotUpdate.model_validate_json('{"guests": 50}')
except ValidationError as err:
    print("rejected:", err.errors()[0]["loc"][0], err.errors()[0]["msg"])
```

Running it prints the updated state and then the rejected update.

```text
{'place': 'Velankanni', 'date': '14 December', 'guests': 5} correction
rejected: guests Input should be less than or equal to 20
```

The same SlotUpdate class can be passed to the model as its output format. For example the OpenAI Python SDK takes it as text_format in client.responses.parse. The model can only suggest values and your code decides what goes into the state. A mistaken 50 guests is caught before anyone books it.

---

## 4. Corrections and Repeats and Silence

These three moments happen in almost every call.

- **Corrections:** Replace the slot and say the new value back such as the number of people is now 5.
- **Repeats:** Play the saved last question. Do not ask the model for a new one.
- **Silence:** Ask again with a short prompt and the last question. After two tries hand over to a person.
- **Changes after confirming:** Clear the confirmed flag and confirm again.
- **Small talk:** Answer briefly and return to the last question.

---

## 5. Dropped Calls and Handovers

Voice calls drop far more often than chat sessions.

![The call drops and its state is saved by phone number. The caller rings back. The agent reads back what it has and the call carries on from the same point](../images/aad-managing-conversation-state/resume.png)

*Saved state turns a dropped call into a pause.*

- **Save every turn:** Write state after each change so nothing is lost on a drop.
- **Key by caller:** Use the phone number or a booking code to find saved state. Caller ID can be hidden or shared by a family so read the saved details back before acting on them.
- **Expire old state:** Remove saved state after a few hours so stale calls do not resume. A store such as Redis with a time to live on each key does this for you.
- **Hand over with a summary:** Staff should see the slots and status and not hear the call again.

---

## 6. Track State in Python

This example runs a room booking call with a state record. The caller gives a place and a date and then four people. Next comes a correction to five and a silence and a request to repeat. The call drops and the state is saved to a file named after the phone number. A new call loads it and reads back the booking and the caller says yes.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. A small rule based reader stands in for the model so the output is the same on every run.

```python
import json
import re
import tempfile
from dataclasses import asdict, dataclass, field
from pathlib import Path

WORDS = {"one": 1, "two": 2, "three": 3, "four": 4, "five": 5, "six": 6}
NEEDED = ("place", "date", "guests")


@dataclass
class CallState:
    phone: str
    slots: dict = field(default_factory=dict)
    last_question: str = ""
    reprompts: int = 0
    status: str = "collecting"


def understand(text, state):
    changed = []
    if m := re.search(r"at (\w+)", text):
        state.slots["place"] = {"value": m.group(1).title(), "confirmed": False}
        changed.append("place")
    if m := re.search(r"the (\d+)(?:st|nd|rd|th)", text):
        state.slots["date"] = {"value": f"{m.group(1)} December", "confirmed": False}
        changed.append("date")
    if m := re.search(r"(\w+) people", text):
        state.slots["guests"] = {"value": WORDS[m.group(1)], "confirmed": False}
        changed.append("guests")
    return changed


def summary(state):
    s = state.slots
    return f"a room at {s['place']['value']} on {s['date']['value']} for {s['guests']['value']} people"


def reply(state, text):
    if text == "":
        state.reprompts += 1
        if state.reprompts > 2:
            state.status = "handed to staff"
            return "I will connect you to our staff now."
        return "Are you still there? " + state.last_question
    state.reprompts = 0
    if text == "say that again":
        return state.last_question
    if text == "yes" and all(k in state.slots for k in NEEDED):
        for slot in state.slots.values():
            slot["confirmed"] = True
        state.status = "booked"
        return f"Done. I have booked {summary(state)}."
    changed = understand(text, state)
    missing = [k for k in NEEDED if k not in state.slots]
    if "sorry" in text and changed:
        label = {"place": "The place", "date": "The date", "guests": "The number of people"}[changed[0]]
        lead = f"No problem. {label} is now {state.slots[changed[0]]['value']}. "
    else:
        lead = ""
    if missing:
        state.last_question = {"place": "Where would you like to stay?", "date": "Which date?",
                               "guests": "How many people?"}[missing[0]]
    else:
        state.last_question = f"So that is {summary(state)}. Shall I book it?"
    return lead + state.last_question


def turn(state, text):
    said = reply(state, text)
    shown = {k: v["value"] for k, v in state.slots.items()}
    print(f"caller: {text or '(silence)'}")
    print(f"agent:  {said}")
    print(f"        state {shown}  reprompts {state.reprompts}  {state.status}")


def main():
    with tempfile.TemporaryDirectory() as tmp:
        store = Path(tmp)
        state = CallState(phone="98400 12345")
        for text in ["I want a room at Velankanni for the 14th", "for four people", "sorry five people", "", "say that again"]:
            turn(state, text)
        (store / f"{state.phone}.json").write_text(json.dumps(asdict(state)))
        print("-- call dropped and state saved by phone number --")
        saved = CallState(**json.loads((store / "98400 12345.json").read_text()))
        welcome = f"Welcome back. You were booking {summary(saved)}. Shall I book it?"
        saved.last_question = welcome
        print(f"agent:  {welcome}")
        turn(saved, "yes")
        print(f"confirmed slots: {[k for k, v in saved.slots.items() if v['confirmed']]}")


main()
```

### 6.2 What You Will See

Save the file as call_state.py and run `python call_state.py`.

```text
caller: I want a room at Velankanni for the 14th
agent:  How many people?
        state {'place': 'Velankanni', 'date': '14 December'}  reprompts 0  collecting
caller: for four people
agent:  So that is a room at Velankanni on 14 December for 4 people. Shall I book it?
        state {'place': 'Velankanni', 'date': '14 December', 'guests': 4}  reprompts 0  collecting
caller: sorry five people
agent:  No problem. The number of people is now 5. So that is a room at Velankanni on 14 December for 5 people. Shall I book it?
        state {'place': 'Velankanni', 'date': '14 December', 'guests': 5}  reprompts 0  collecting
caller: (silence)
agent:  Are you still there? So that is a room at Velankanni on 14 December for 5 people. Shall I book it?
        state {'place': 'Velankanni', 'date': '14 December', 'guests': 5}  reprompts 1  collecting
caller: say that again
agent:  So that is a room at Velankanni on 14 December for 5 people. Shall I book it?
        state {'place': 'Velankanni', 'date': '14 December', 'guests': 5}  reprompts 0  collecting
-- call dropped and state saved by phone number --
agent:  Welcome back. You were booking a room at Velankanni on 14 December for 5 people. Shall I book it?
caller: yes
agent:  Done. I have booked a room at Velankanni on 14 December for 5 people.
        state {'place': 'Velankanni', 'date': '14 December', 'guests': 5}  reprompts 0  booked
confirmed slots: ['place', 'date', 'guests']
```

### 6.3 How the Code Works

1. **CallState.** Holds the phone number and slots and last question and reprompt count and status.
2. **understand.** Fills place and date and guests from the words and returns which slots changed.
3. **reply.** Handles silence and repeats and yes. It tells the caller about corrections and asks for the first missing slot or a confirmation.
4. **turn.** Prints the caller words and the reply and the state after each turn.
5. **The saved file.** State is written as JSON under the phone number and loaded on the next call.

Look at the correction turn. Guests changed from 4 to 5 and the agent said so. The silence turn asked again with the same question and the repeat played it word for word. After the drop the new call started with the full booking and one yes confirmed every slot.

### 6.4 Try These Changes Yourself

1. Add two more silences right after the first one and see the call go to staff. Notice that say that again resets the count.
2. Correct the date with sorry the 15th and check the reply.
3. Delete the saved file before the new call and decide what the agent should say.

---

## 7. Common Mistakes

These mistakes make agents forget or contradict themselves.

### 7.1 Mistakes Teams Make

- Keeping state only in the transcript.
- Leaving old values after a correction.
- Asking the model for a new reply when the caller asks to repeat.
- Reprompting forever after silence.
- Losing everything when a call drops.
- Handing over to staff with no summary.

> **Golden Rule**
> 
> Save the state after every turn and key it by the caller. Weak signal will drop calls and the caller should never have to start again.

---

## 8. Interview Questions

These questions check whether you can manage call state.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is conversation state? | A record of what the call has settled so far. |
| What is a slot? | One fact the task needs such as a date. |
| How should corrections be handled? | Replace the slot and say the new value back. |
| How should repeats be handled? | Play the saved last question. |
| What should happen after repeated silence? | Hand over to a person after a limit. |
| How do you resume a dropped call? | Load state saved under the caller's number and read it back. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Keep facts in named slots with confirmed flags.
- Replace values on correction and say so.
- Repeat the saved question and limit reprompts.
- Save state every turn under the phone number.
- Hand over with a summary.

### 9.2 What Comes Next

Bookings need tools to check rooms and take payment. The next lesson **Tool Calling in Voice Agents** covers using tools while a caller waits on the line.

