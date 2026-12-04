# Agent Communication

*AI Engineer › AI Agent Development › Multi-Agent Systems Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-agent-communication

Agents in a team pass messages all the time. A request goes out and a result comes back. Sometimes an error or a status update is sent instead. Because agents are built on language models it is tempting to let them talk in plain sentences. That works in a demo and fails in production. Plain text can be misread and one message can arrive twice. A message can also be lost with nobody noticing. **Agent communication** done well uses messages with a fixed envelope and typed fields. Each message gets an ID and an acknowledgement and the receiver checks every message before acting on it.

![The order agent sends message m-101 to the casting agent as a request for two large lamps and six small ones. The casting agent sends back an acknowledgement for m-101 and schedules the casting](../images/aad-agent-communication/overview.png)

*A numbered message with typed lines and a reply that names the same number.*

This lesson shows what a message should carry and the common ways agents exchange them. You will also learn how to make messages reliable when networks retry and models misread. A Python example then sends one order as free text and as structured messages.

---

## 1. Understanding Agent Communication

These words describe messages between agents.

- **Message:** One unit of information sent from one agent to another.
- **Envelope:** The fixed fields around every message such as sender and receiver and type.
- **Payload:** The content of the message such as the order lines.
- **Message type:** What kind of message it is such as request or result or error.
- **Message ID:** A unique label that lets the receiver spot a repeat.
- **Acknowledgement:** A short reply saying the message arrived and was accepted.
- **Schema:** The agreed list of fields and types a message must have.

> 💡 **Think of It Like This**
> 
> Think of a busy coffee hotel in Kumbakonam. A new waiter shouts two coffee one strong and a pongal across the hall. So the kitchen hears three coffees.
> 
> The experienced waiters write a numbered slip with the table and each item on its own line. Then the cook pins it and ticks it when done. If a slip with the same number comes twice the cook sees the tick and cooks nothing more.
> 
> **Shouting across the hall is free text. The slip is a structured message and its number is the message ID. The tick is the acknowledgement.**

---

## 2. A Real Story: The Lamps Cast in the Wrong Size

Kumbakonam and the nearby village of Swamimalai are known for brass and bronze work. Traditional lamps called kuthuvilakku are made there for homes and temples.

### 2.1 The Setup

A brass lamp maker in Kumbakonam took orders online. Owner Venkatesh Sthapathi wanted each order sent straight to the casting floor. Developer Meenakshi Raghavan let an order agent pass orders to a casting agent as plain sentences.

### 2.2 What Went Wrong

Order 3391 asked for 2 large lamps of 18 inch and 6 small ones of 8 inch. The order agent wrote that as one sentence. The casting agent read it as eight large lamps. It planned 36 kg of brass when the order needed 14.4 kg. The extra 21.6 kg was melted and cast before anyone checked.

A week later a network retry delivered one message twice. With no ID to compare the casting agent cast the same order twice.

![Free text saying two large and six small lamps reaches the casting agent. It reads eight large lamps and 21.6 kg of extra brass is used](../images/aad-agent-communication/free-text.png)

*One sentence held two order lines. The receiver merged them.*

### 2.3 Structured Messages

Meenakshi replaced the sentences with messages that code could check.

> 💡 **Step by Step**
> 
> - Every message now has an ID and a sender and a receiver and a type.
> - Order lines are a list with size and quantity as numbers.
> - The casting agent checks each message against the schema before acting.
> - A message with an ID already seen is acknowledged and ignored.
> - A bad message goes back to the sender as an error with the reason.

---

## 3. What a Message Should Carry

Every message shares the same envelope. Only the payload changes.

| Field | Purpose | Example |
|---|---|---|
| Message ID | Spot repeats and match replies | m-101 |
| From and to | Know who sent it and who acts | order agent to casting agent |
| Type | Request or result or error or event | request |
| Task or order ID | Link messages about one job | 3391 |
| Payload | Typed facts the receiver acts on | 2 x 18 inch and 6 x 8 inch |
| Version | Allow the format to change safely | v1 |

Plain language still has a place. A notes field can carry a sentence for a person reading the log. The facts an agent acts on must be in typed fields. When a model writes the message you can ask for structured output against a Pydantic model so the fields arrive typed and checked. Open protocols follow the same idea. The Agent2Agent (A2A) protocol gives every exchange a task ID and a message ID and splits content into typed parts. So agents built by different teams can still read each other.

---

## 4. Ways to Exchange Messages

Three patterns cover most needs. The picture shows the two you will use most often.

![Two rows. In request and reply the sender waits for an answer and it suits questions that need a result. In an event the sender posts and moves on and it suits news that many agents need](../images/aad-agent-communication/patterns.png)

*Ask and wait when you need an answer. Post an event when others just need to know.*

- **Request and reply:** The sender asks and waits. Use it when the next step needs the answer.
- **One way message:** The sender drops a message in a queue and moves on. The receiver picks it up when ready.
- **Event:** The sender announces that something happened such as order changed. Any agent that cares can listen.

Queues and events help when agents run at different speeds. They also make acknowledgements and retries more important because nobody is waiting on the line.

---

## 5. Making Messages Reliable

Networks repeat messages and models misread text. Reliable communication plans for both. Retrying with the same ID plus ignoring repeats is called at least once delivery with idempotent handling. The message may arrive twice but it is acted on only once.

- **Check the schema:** The receiver confirms every required field and type before acting.
- **Ignore repeats:** Store message IDs and skip any ID already handled.
- **Acknowledge:** Reply with the message ID once it is accepted.
- **Retry on silence:** If no acknowledgement arrives the sender tries again with the same ID.
- **Send clear errors:** A rejected message goes back with the reason so the sender can fix it.

> **Golden Rule**
> 
> Put every fact the receiver acts on in a typed field. Free text is for notes that people read.

---

## 6. Send Messages in Python

This example sends order 3391 as free text and as structured messages. The structured run includes a repeated message and one with a wrong size. The free text reader is a scripted stand in for an LLM that merges two order lines.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
import re

BRASS_KG = {18: 4.5, 12: 2.2, 8: 0.9}
SIZES = set(BRASS_KG)
REQUIRED = {"msg_id": str, "from": str, "to": str, "type": str, "order": str, "lines": list}

FREE_TEXT = "Order 3391 needs 2 lamps of 18 inch and 6 small ones of 8 inch by Friday"

MESSAGES = [
    {"msg_id": "m-101", "from": "order agent", "to": "casting agent", "type": "request", "order": "3391",
     "lines": [{"size": 18, "qty": 2}, {"size": 8, "qty": 6}]},
    {"msg_id": "m-101", "from": "order agent", "to": "casting agent", "type": "request", "order": "3391",
     "lines": [{"size": 18, "qty": 2}, {"size": 8, "qty": 6}]},
    {"msg_id": "m-102", "from": "order agent", "to": "casting agent", "type": "request", "order": "3392",
     "lines": [{"size": 81, "qty": 4}]},
]


def llm_read_free_text(text):
    numbers = [int(n) for n in re.findall(r"\b(\d+)\b", text)[1:]]
    return [{"size": max(numbers), "qty": numbers[0] + numbers[2]}]


def brass(lines):
    return sum(BRASS_KG[l["size"]] * l["qty"] for l in lines)


def validate(msg):
    for key, kind in REQUIRED.items():
        if not isinstance(msg.get(key), kind):
            return f"field {key} is missing or the wrong type"
    for line in msg["lines"]:
        if line["size"] not in SIZES:
            return f"size {line['size']} inch is not a size we cast"
        if line["qty"] <= 0:
            return "quantity must be above zero"
    return None


def show(lines):
    return " and ".join(f"{l['qty']} x {l['size']} inch" for l in lines)


right = MESSAGES[0]["lines"]
print("== free text")
print(f"  sent     {FREE_TEXT}")
got = llm_read_free_text(FREE_TEXT)
print(f"  read as  {show(got)}  brass {brass(got):.1f} kg  WRONG")
print(f"  meant    {show(right)}  brass {brass(right):.1f} kg")
print()
print("== structured messages")
seen = set()
for msg in MESSAGES:
    if msg["msg_id"] in seen:
        print(f"  {msg['msg_id']}  duplicate ignored  -> ack {msg['msg_id']}")
        continue
    problem = validate(msg)
    if problem:
        print(f"  {msg['msg_id']}  rejected: {problem}  -> error sent to {msg['from']}")
        continue
    seen.add(msg["msg_id"])
    print(f"  {msg['msg_id']}  accepted {show(msg['lines'])}  brass {brass(msg['lines']):.1f} kg  -> ack {msg['msg_id']}")
```

### 6.2 What You Will See

Save the file as lamp_messages.py and run `python lamp_messages.py`.

```text
== free text
  sent     Order 3391 needs 2 lamps of 18 inch and 6 small ones of 8 inch by Friday
  read as  8 x 18 inch  brass 36.0 kg  WRONG
  meant    2 x 18 inch and 6 x 8 inch  brass 14.4 kg

== structured messages
  m-101  accepted 2 x 18 inch and 6 x 8 inch  brass 14.4 kg  -> ack m-101
  m-101  duplicate ignored  -> ack m-101
  m-102  rejected: size 81 inch is not a size we cast  -> error sent to order agent
```

### 6.3 How the Code Works

1. **llm_read_free_text.** The stand in reader. It adds the quantities and keeps the largest size.
2. **MESSAGES.** Three structured messages. The second is a repeat of the first and the third has a wrong size.
3. **validate.** Checks required fields and types and allowed sizes.
4. **The receive loop.** Skips a repeated ID and sends an error for a bad message. It acknowledges each accepted one.

Look at the brass figures. The free text reading needed 36 kg against the 14.4 kg the order meant. Next the repeated m-101 was acknowledged and ignored so the order was cast once. The size of 81 inch was rejected with a reason instead of being guessed.

### 6.4 Try These Changes Yourself

1. Remove the seen check and count how much brass the repeated message would use.
2. Add a notes field to a message and make sure validate ignores it.
3. Make the order agent resend m-102 with size 18 after it gets the error.

---

## 7. Common Mistakes

Communication mistakes often look like model mistakes. Many are message design mistakes.

### 7.1 Mistakes Teams Make

- Sending facts between agents as plain sentences.
- Giving messages no ID so repeats cannot be spotted.
- Acting on a message without checking its fields.
- Sending no acknowledgement so the sender cannot tell if it arrived.
- Rejecting bad messages silently with no reason.
- Changing the message format without a version field.

> **Golden Rule**
> 
> Give every message an ID and ignore repeats. Networks will deliver the same message twice sooner or later.

---

## 8. Interview Questions

These questions check whether you can design messages between agents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why not let agents talk in plain text? | Text can be misread and cannot be checked by code. |
| What does a message envelope hold? | ID and sender and receiver and type and task ID. |
| Why give messages an ID? | To ignore repeats and match replies. |
| What is an acknowledgement? | A reply saying the message arrived and was accepted. |
| When should you use events? | When many agents need to know something happened. |
| What should happen to a bad message? | It goes back to the sender as an error with the reason. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Use a fixed envelope and typed fields for every message.
- Give each message an ID and ignore repeats.
- Check the schema before acting.
- Acknowledge accepted messages and send errors with reasons.
- Use request and reply for answers and events for news.

### 9.2 What Comes Next

Good messages are not enough when several agents need the same resource or must act in order. The next lesson **Agent Coordination** covers how agents keep out of each other's way.

