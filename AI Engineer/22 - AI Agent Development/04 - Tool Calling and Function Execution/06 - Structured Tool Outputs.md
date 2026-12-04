# Structured Tool Outputs

*AI Engineer › AI Agent Development › Tool Calling and Function Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-structured-tool-outputs

A tool's output is the model's only window into what really happened. If one tool answers with a cheerful sentence and another with cryptic codes and a third hides an error inside a paragraph the model has to guess. Sometimes it guesses wrong and tells a user something wrong. Structured outputs give every tool reply the same clear shape so the model never has to guess.

![Three boat operators reply in different ways. Operator A sends Booked as text. Operator B sends ok 1 as JSON. Operator C hides an error in a sentence shown in red. All three pass through an output wrapper that produces one envelope with ok and data or error](../images/aad-structured-tool-outputs/overview.png)

*Three messy replies go in. One clean envelope comes out.*

In this lesson you will design a standard envelope for tool outputs and wrap three very different systems with it.

---

## 1. Understanding Structured Outputs

A structured output is a tool result in a fixed and predictable shape.

### 1.1 Why Prose Outputs Fail

A sentence such as Booking could not be done. Boat full for this evening contains the word booking and the word done. A model reading quickly may pick up the wrong meaning. Short codes such as pax and amt are just as risky because the model must guess what they mean.

### 1.2 The Envelope Idea

Wrap every tool result in the same outer shape. A field called ok says whether the tool worked. When ok is true the result sits in data. When ok is false the details sit in error. The model checks one field first and always knows where to look next.

> 💡 **Think of It Like This**
> 
> Think of a college admissions office in Varanasi receiving marksheets from many schools. If every school used its own layout the clerks would spend hours finding the total and the result.
> 
> A board marksheet solves the problem. Every one has the same boxes in the same places. Name. Roll number. Marks in each subject. Result as pass or fail. A clerk reads the result box first and then the details.
> 
> **The board marksheet is the output envelope. The result box is the ok field. The marks are the data. A compartment note is the error.**

---

## 2. A Real Story: The Boat That Was Full

Evening boat rides to watch the Ganga aarti sell out quickly. A wrong booking message means a family waiting at the ghat with no boat.

### 2.1 The Setup

Aakash runs an agent that books evening boat rides with three operators at different ghats. Each operator has its own system. Operator A replies with a sentence. Operator B replies with short JSON fields. Operator C replies with a sentence even when something goes wrong.

### 2.2 What Went Wrong

A family of six asked for the evening aarti ride. Operator C replied Booking could not be done. Boat full for this evening. The model saw booking and done in the reply and told the family they were booked. They reached the ghat and found no boat waiting for them.

### 2.3 One Envelope for All

Aakash wrote a small wrapper for each operator. Every reply now becomes the same envelope. A successful booking has ok true and a data object with the booking reference and people and time and amount. A failure has ok false and an error with a code and a message and a retryable flag.

![Comparison of three operators each with its own reply style where a full boat was read as a booking against one envelope with the same fields for every operator and clear error codes](../images/aad-structured-tool-outputs/outputs-compare.png)

*The operators kept their systems. A small wrapper gave the model one clear shape.*

> 💡 **Step by Step**
> 
> - The agent asks all three operators for a boat for six people this evening.
> - Operator A's sentence is read by a pattern and becomes ok true with booking_ref DB-771 and time_24h 17:30.
> - Operator B's short fields are renamed and become ok true with booking_ref AG-42 and amount_rupees 1800.
> - Operator C's sentence mentions full so it becomes ok false with the code BOAT_FULL.
> - The model reads the ok field of each envelope first.
> - It offers the family the two real bookings and never claims a seat on the full boat.

---

## 3. Designing the Envelope

Keep the envelope small and the same for every tool in the agent.

![The envelope has three parts. ok which says yes or no. data which holds the result on success. error with a code and a message and a retryable flag shown in red](../images/aad-structured-tool-outputs/envelope.png)

*Read ok first. Then read data or error.*

Each part has a clear job.

| Field | When It Appears | Boat Example |
|---|---|---|
| ok | Always | true or false |
| data | On success | booking_ref and people and time_24h and amount_rupees |
| error.code | On failure | BOAT_FULL |
| error.message | On failure | No seats left for this evening |
| error.retryable | On failure | false because trying again will not free a seat |

The envelope reaches the model as the content of the tool result message. Turn it into a JSON string with `json.dumps` and send it back with the ID of the tool call it answers. Here is the BOAT_FULL envelope in the message shapes used by the OpenAI and Anthropic APIs.

```python
import json

envelope = {"ok": False, "error": {"code": "BOAT_FULL", "message": "No seats left for this evening", "retryable": False}}

openai_tool_message = {"role": "tool", "tool_call_id": "call_81", "content": json.dumps(envelope)}

anthropic_tool_result = {
    "type": "tool_result",
    "tool_use_id": "toolu_81",
    "content": json.dumps(envelope),
    "is_error": not envelope["ok"],
}

print(openai_tool_message["content"])
print("is_error:", anthropic_tool_result["is_error"])
```

```text
{"ok": false, "error": {"code": "BOAT_FULL", "message": "No seats left for this evening", "retryable": false}}
is_error: True
```

Some formats already have a slot for the failure signal. Anthropic's tool_result block has an `is_error` flag. An MCP tool result has an `isError` flag and can also carry `structuredContent` that matches an `outputSchema` the tool declared in advance. Set these flags from ok so the client and the model agree. The envelope still adds the error code and the retryable flag that a plain yes or no flag cannot carry.

> **Golden Rule**
> 
> Every tool returns the same envelope. The model should never need to learn a new reply style for a new tool.

---

## 4. Rules for Clear Output Fields

Inside data the field names and values matter just as much as the envelope.

- **Full names:** Use people and not pax. Use amount_rupees and not amt.
- **Units in the name:** time_24h and duration_minutes and weight_kg leave no doubt.
- **Standard formats:** Dates as 2026-11-14 and times as 17:30.
- **IDs as given:** Pass booking references exactly so later tools can use them.
- **Only what is needed:** Drop internal fields the model never uses.

---

## 5. Build Output Wrappers in Python

Here is Aakash's code with three fake operators and a wrapper for each one. Every wrapper returns the same envelope.

### 5.1 The Full Code

```python
import json
import re


def operator_a(people, time):
    return f"Booked!! Ref DB-771 for {people} people at 5:30 PM"


def operator_b(people, time):
    return {"ok": 1, "ref": "AG-42", "pax": people, "slot": "17:30", "amt": 1800}


def operator_c(people, time):
    return "Booking could not be done. Boat full for this evening."


def success(operator, ref, people, time_24h, amount_rupees=None):
    data = {"operator": operator, "booking_ref": ref, "people": people, "time_24h": time_24h}
    if amount_rupees is not None:
        data["amount_rupees"] = amount_rupees
    return {"ok": True, "data": data}


def failure(code, message, retryable):
    return {"ok": False, "error": {"code": code, "message": message, "retryable": retryable}}


def wrap_a(raw, people):
    match = re.search(r"Ref (\S+) for (\d+) people at (\d+):(\d+) (AM|PM)", raw)
    if not match:
        return failure("UNREADABLE", "Operator A reply could not be read", False)
    hour = int(match.group(3)) % 12 + (12 if match.group(5) == "PM" else 0)
    return success("Dashashwamedh Boats", match.group(1), int(match.group(2)), f"{hour:02d}:{match.group(4)}")


def wrap_b(raw, people):
    if raw.get("ok") != 1:
        return failure("REJECTED", "Operator B refused the booking", False)
    return success("Assi Ghat Rides", raw["ref"], raw["pax"], raw["slot"], raw["amt"])


def wrap_c(raw, people):
    if "full" in raw.lower():
        return failure("BOAT_FULL", "No seats left for this evening", False)
    return failure("UNREADABLE", "Operator C reply could not be read", False)


OPERATORS = [("A", operator_a, wrap_a), ("B", operator_b, wrap_b), ("C", operator_c, wrap_c)]

if __name__ == "__main__":
    for name, call, wrap in OPERATORS:
        raw = call(6, "evening")
        envelope = wrap(raw, 6)
        print(f"Operator {name}")
        print(f"  raw:      {raw}")
        print(f"  envelope: {json.dumps(envelope)}")
        print()
    booked = [wrap(call(6, "evening"), 6) for _, call, wrap in OPERATORS]
    good = [b["data"]["booking_ref"] for b in booked if b["ok"]]
    bad = [b["error"]["code"] for b in booked if not b["ok"]]
    print(f"Agent sees {len(good)} bookings {good} and {len(bad)} failure {bad}")
```

### 5.2 What You Will See

Save the file as `boat_outputs.py` and run `python boat_outputs.py`.

```text
Operator A
  raw:      Booked!! Ref DB-771 for 6 people at 5:30 PM
  envelope: {"ok": true, "data": {"operator": "Dashashwamedh Boats", "booking_ref": "DB-771", "people": 6, "time_24h": "17:30"}}

Operator B
  raw:      {'ok': 1, 'ref': 'AG-42', 'pax': 6, 'slot': '17:30', 'amt': 1800}
  envelope: {"ok": true, "data": {"operator": "Assi Ghat Rides", "booking_ref": "AG-42", "people": 6, "time_24h": "17:30", "amount_rupees": 1800}}

Operator C
  raw:      Booking could not be done. Boat full for this evening.
  envelope: {"ok": false, "error": {"code": "BOAT_FULL", "message": "No seats left for this evening", "retryable": false}}

Agent sees 2 bookings ['DB-771', 'AG-42'] and 1 failure ['BOAT_FULL']
```

### 5.3 How the Code Works

1. **success and failure.** Build the two shapes of the envelope so every wrapper uses the same field names.
2. **wrap_a.** Reads operator A's sentence with a pattern and turns 5:30 PM into 17:30.
3. **wrap_b.** Renames pax to people and slot to time_24h and amt to amount_rupees.
4. **wrap_c.** Spots the word full and returns an error with the code BOAT_FULL.
5. **UNREADABLE.** Any reply a wrapper cannot read becomes a clear error instead of a guess.

### 5.4 Try These Changes Yourself

1. Make operator A reply with a time of 6:15 AM and check the 24 hour conversion.
2. Add a fourth operator that replies with XML style text and write its wrapper.
3. Make operator C reply with a timeout message and mark it as retryable.

---

## 6. Common Mistakes

Output mistakes are dangerous because the model passes them straight on to users.

### 6.1 Mistakes Teams Make

- Returning sentences from tools and letting the model interpret them.
- Hiding errors inside normal looking text.
- Using short codes such as pax and amt in field names.
- Giving each tool its own success and error format.
- Leaving out whether a failed action is worth retrying.

> **Golden Rule**
> 
> Make failure impossible to miss. A clear ok false with an error code is safer than any carefully worded sentence.

---

## 7. Interview Questions

Output design questions show whether you think about what the model actually reads.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is an output envelope? | A fixed outer shape for every tool result with ok and data or error. |
| Why not return plain sentences from tools? | The model may misread them and pass a wrong fact to the user. |
| What should an error object contain? | A code and a message and whether a retry could help. |
| Why put units in field names? | So values such as time or money are never misread. |
| What happens to replies a wrapper cannot read? | They become a clear error and never a guess. |
| How does the envelope reach the model? | As a JSON string in the tool result message with the ID of the call it answers. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- Tool outputs are the model's only view of what happened.
- Wrap every result in one envelope with ok and data or error.
- Errors carry a code and a message and a retryable flag.
- Use full field names with units and standard formats.
- Wrap messy outside systems instead of passing their replies through.
- Unreadable replies become errors and not guesses.
- Send the envelope as JSON in the tool result and set any error flag the format offers.

### 8.2 What Comes Next

As tools multiply you need one place to keep them organised. In the next lesson **Tool Registry Architecture** you will build a registry that holds every tool with its schema and metadata.

