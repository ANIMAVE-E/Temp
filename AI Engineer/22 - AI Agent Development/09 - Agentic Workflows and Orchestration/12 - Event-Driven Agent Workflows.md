# Event-Driven Agent Workflows

*AI Engineer › AI Agent Development › Agentic Workflows and Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-event-driven-agent-workflows

Many workflows should start because something happened. A customer paid. Then a courier picked up a parcel. Later a return request came in. An **event driven workflow** listens for these events and starts only the steps that care about each one. There is no timer that checks everything again and again. Events arrive in a queue. Each one goes to the handlers that subscribe to its type. Some handlers are plain code and some are LLM agents.

![Event flow for the store. The web store and the payment gateway and the courier send events into an event queue. A router sends each event by type to order and payment handlers in code or to a return request LLM agent. Events with no handler are kept in a list of failed events](../images/aad-event-driven-agent-workflows/overview.png)

*Every event goes to the handlers for its type. Events nobody handles are kept for a person to see.*

This lesson compares events with a timer that polls for changes. You will learn the three problems every event system must handle. These are duplicate events and events that arrive in the wrong order and events nobody can handle. A Python example then runs a day of store events through a small event bus.

---

## 1. Understanding Event-Driven Workflows

These words describe the parts of an event system.

- **Event:** A record that something happened such as payment confirmed. It has an ID and a type and some data.
- **Producer:** The system that sends events. The payment gateway is a producer.
- **Event queue:** A store that holds events until handlers take them.
- **Handler:** A step that runs when an event of its type arrives. One event type can have several handlers.
- **At least once delivery:** A promise that every event arrives one or more times. Duplicates are normal.
- **Idempotent handler:** A handler that gives the same result when it runs twice for the same event.
- **Dead letter list:** A place for events that failed too many times or that no handler accepts.

> 💡 **Think of It Like This**
> 
> Think of a fire station in Imphal. The firefighters do not drive around every fifteen minutes to look at each house. They wait for a call and then move at once.
> 
> When two neighbours call about the same fire the station sends one engine. Some calls are not for them at all. Those are written down and passed to the duty officer.
> 
> **Each call is an event. Sending one engine for two calls is an idempotent handler. The duty officer's list is the dead letter list.**

---

## 2. A Real Story: Two Couriers for One Phanek

Imphal is known for its handloom. Phaneks and shawls woven in Manipur are bought by families across India. Sales peak before festivals like Ningol Chakouba when gifts are exchanged.

### 2.1 The Setup

Thoibi Devi runs an online store in Imphal for handwoven phaneks and shawls. A developer built an agent that ran every fifteen minutes. It read new orders and the payment dashboard and courier updates. It then booked couriers and sent invoices and messaged buyers.

### 2.2 What Went Wrong

In the festival rush one run took longer than fifteen minutes. The next run started while the first was still working. Both saw the same paid orders and both booked couriers. Twenty three orders got two courier bookings each and Thoibi paid for the extra pickups.

Other problems were smaller but steady. Buyers waited up to fifteen minutes for an order confirmation. Once the courier reported a pickup before the payment update had been read. The agent told that buyer the parcel was on its way while the payment was still pending.

![Comparison of two designs. An agent checking every 15 minutes had two runs overlap and booked two couriers for 23 orders and made buyers wait up to 15 minutes and announced a parcel before payment. The event driven workflow ignored repeated payment events by ID and sent confirmations in seconds and held a pickup event until payment and kept unknown events for a person](../images/aad-event-driven-agent-workflows/timer-vs-events.png)

*The orders and the agent did not change. Reacting to each event once and in a safe order removed the double bookings.*

### 2.3 Moving to Events

Developer Romesh Singh rebuilt the store's back office around events.

> 💡 **Step by Step**
> 
> - The store and the payment gateway and the courier send events into a queue. Each event has its own ID.
> - Each event type has a list of handlers. Payment confirmed starts the courier booking and the invoice.
> - Each handler saves the event ID once it finishes. The same ID for the same handler is ignored the next time.
> - A pickup event for an unpaid order goes to the back of the queue and tries again. After three tries it is set aside for a person.
> - Return requests are free text so they go to a small LLM agent that tags the reason and drafts a reply.
> - Thoibi checks the dead letter list every morning.

---

## 3. Polling Versus Events

A timer that checks for changes is called polling. It is easy to start with and hard to keep correct.

| Question | Polling on a Timer | Event Driven |
|---|---|---|
| How fast does work start? | At the next timer tick | As soon as the event arrives |
| What runs each time? | A scan of everything | Only the handlers for that event |
| What if one run is slow? | Runs can overlap and repeat work | Each event is handled on its own |
| What about duplicates? | Hard to notice | Caught by the event ID |
| What does idle time cost? | Every tick costs a scan or a model call | Nothing runs when nothing happens |

Polling still has a place. A nightly report or a check for orders stuck too long are best done on a schedule. That is covered in **Workflow Scheduling**.

---

## 4. Handling Duplicates

Most queues and webhooks promise that every event arrives. They do not promise it arrives only once. A payment gateway that gets no answer in time will send the same event again. Your handlers must expect repeats.

- **Use the event ID:** Save the pair of event ID and handler name once the handler finishes.
- **Check before acting:** If that pair is already saved skip the handler and log it as a duplicate.
- **One key per handler:** The courier booking and the invoice track their own completion. One can finish while the other retries.
- **Agents too:** An LLM handler that sends a message must also check the ID or a buyer gets two replies.
- **Save with the effect:** A crash after the courier is booked but before the ID is saved still causes a repeat. Where you can save the ID in the same database transaction as the change. For outside APIs pass the event ID as the idempotency key so the courier or payment provider also ignores the repeat.

> **Golden Rule**
> 
> Assume every event will arrive twice. Any handler that books or pays or messages must check the event ID before acting.

---

## 5. Ordering and Retries

Events do not always arrive in the order things happened. A courier event can arrive before the payment event it depends on.

![The life of an event. It arrives and the system checks whether it was already done for this handler. If yes the duplicate is ignored. If no the handler runs. When done the event ID is saved. When not ready the event goes to the back of the queue with one more attempt. After 3 attempts it is moved aside for a person](../images/aad-event-driven-agent-workflows/lifecycle.png)

*Duplicates are ignored. Events that come too early wait and retry. Events that keep failing are kept for a person.*

A few rules keep this safe.

- **Check what the handler needs:** The pickup handler checks that the order is paid before telling the buyer.
- **Retry later:** An event that is not ready goes back to the queue with its attempt count raised. Real queues add a delay that grows with each attempt so the event does not spin straight back.
- **Limit the attempts:** After a few tries move it aside with the reason.
- **Keep unknown events:** An event type with no handler is a sign of a new feature or a bug. Never drop it silently.

Real brokers make this easier when you know their promises. Amazon SQS standard queues deliver at least once and do not keep order. SQS FIFO queues keep order inside one message group. Kafka keeps order only inside one partition. So send all events for one order with the same key such as the order ID. Events for one order then arrive in order and events for different orders still run in parallel.

---

## 6. Where the Agent Fits

Most handlers in an event system are plain code. Booking a courier and sending an invoice follow fixed rules.

LLM agents fit the events that carry free text or need judgement. A return request saying the colour is different from the photo needs reading. The agent tags the reason and drafts a reply. Code then decides the refund or replacement from the tag. Keep these rules for agent handlers.

- **Same duplicate check:** Agent handlers save the event ID like any other handler.
- **No direct side effects:** The agent returns a tag and a draft. Code sends the message and books the pickup.
- **Time limit:** An agent handler gets a fixed time and a step limit so one event cannot block the queue.

---

## 7. Build a Small Event Bus in Python

This example runs eight store events through an event bus. One payment event arrives twice. A pickup arrives before its payment. One event type has no handler. The return agent is a scripted stand in so it runs without an API key.

### 7.1 The Full Code

The code needs only Python 3.9 or newer.

```python
from collections import deque

MAX_ATTEMPTS = 3
ORDERS, DONE, DEAD, LOG = {}, set(), [], []
COURIER_BOOKINGS = {}


class NotReady(Exception):
    pass


def llm_return_agent(text):
    reason = "colour mismatch" if "colour" in text.lower() else "other"
    return reason, "Sorry about the colour. We will pick it up and send a new phanek after a photo check."


def save_order(e):
    ORDERS.setdefault(e["order"], {"paid": False})
    return "order saved and confirmation sent"


def book_courier(e):
    ORDERS.setdefault(e["order"], {"paid": False})["paid"] = True
    COURIER_BOOKINGS[e["order"]] = COURIER_BOOKINGS.get(e["order"], 0) + 1
    return "courier booked"


def send_invoice(e):
    return "invoice emailed"


def courier_picked(e):
    if not ORDERS.get(e["order"], {}).get("paid"):
        raise NotReady("payment not confirmed yet")
    return "customer told the parcel is on the way"


def handle_return(e):
    reason, reply = llm_return_agent(e["text"])
    return f"agent tagged {reason} and drafted: {reply}"


SUBSCRIBERS = {
    "order_placed": [save_order],
    "payment_confirmed": [book_courier, send_invoice],
    "courier_picked": [courier_picked],
    "return_requested": [handle_return],
}

EVENTS = [
    {"id": "e1", "type": "order_placed", "order": "IMP-501"},
    {"id": "e2", "type": "payment_confirmed", "order": "IMP-501"},
    {"id": "e2", "type": "payment_confirmed", "order": "IMP-501"},
    {"id": "e3", "type": "order_placed", "order": "IMP-502"},
    {"id": "e5", "type": "courier_picked", "order": "IMP-502"},
    {"id": "e4", "type": "payment_confirmed", "order": "IMP-502"},
    {"id": "e6", "type": "return_requested", "order": "IMP-501", "text": "The colour of the phanek is different from the photo"},
    {"id": "e7", "type": "gift_wrap_added", "order": "IMP-502"},
]


def run(events):
    queue = deque((e, 1) for e in events)
    while queue:
        e, attempt = queue.popleft()
        handlers = SUBSCRIBERS.get(e["type"])
        if not handlers:
            DEAD.append((e["id"], "no handler for " + e["type"]))
            print(f"  {e['id']} {e['type']:<17} DEAD LETTER no handler")
            continue
        for h in handlers:
            key = (e["id"], h.__name__)
            if key in DONE:
                print(f"  {e['id']} {e['type']:<17} {h.__name__:<14} duplicate ignored")
                continue
            try:
                result = h(e)
            except NotReady as why:
                if attempt < MAX_ATTEMPTS:
                    queue.append((e, attempt + 1))
                    print(f"  {e['id']} {e['type']:<17} {h.__name__:<14} not ready ({why}) so retry later")
                else:
                    DEAD.append((e["id"], str(why)))
                    print(f"  {e['id']} {e['type']:<17} {h.__name__:<14} DEAD LETTER after {attempt} attempts")
                break
            DONE.add(key)
            print(f"  {e['id']} {e['type']:<17} {h.__name__:<14} {result}")


run(EVENTS)
print()
print(f"courier bookings {COURIER_BOOKINGS}")
print(f"dead letters {DEAD}")
```

### 7.2 What You Will See

Save the file as `store_events.py` and run `python store_events.py`.

```text
  e1 order_placed      save_order     order saved and confirmation sent
  e2 payment_confirmed book_courier   courier booked
  e2 payment_confirmed send_invoice   invoice emailed
  e2 payment_confirmed book_courier   duplicate ignored
  e2 payment_confirmed send_invoice   duplicate ignored
  e3 order_placed      save_order     order saved and confirmation sent
  e5 courier_picked    courier_picked not ready (payment not confirmed yet) so retry later
  e4 payment_confirmed book_courier   courier booked
  e4 payment_confirmed send_invoice   invoice emailed
  e6 return_requested  handle_return  agent tagged colour mismatch and drafted: Sorry about the colour. We will pick it up and send a new phanek after a photo check.
  e7 gift_wrap_added   DEAD LETTER no handler
  e5 courier_picked    courier_picked customer told the parcel is on the way

courier bookings {'IMP-501': 1, 'IMP-502': 1}
dead letters [('e7', 'no handler for gift_wrap_added')]
```

### 7.3 How the Code Works

1. **SUBSCRIBERS.** Maps each event type to its handlers. Payment confirmed has two.
2. **DONE.** Holds pairs of event ID and handler name. A pair already in it means the work is done.
3. **NotReady.** Raised by a handler that needs something that has not happened yet.
4. **run.** Takes events from the front of the queue. It skips duplicates and retries events that are not ready.
5. **DEAD.** Collects events with no handler or with too many attempts.

Look at the last lines. Each order got exactly one courier booking even though one payment event came twice. The early pickup for IMP-502 succeeded once its payment arrived.

### 7.4 Try These Changes Yourself

1. Remove the payment event for IMP-502 and watch the pickup event fail three times.
2. Add a handler for the gift wrap event that adds a note to the packing slip.
3. Send the return request twice and check that only one reply is drafted.

---

## 8. Common Mistakes

Event systems fail in quiet ways that show up only under load.

### 8.1 Mistakes Teams Make

- Assuming each event arrives exactly once.
- Assuming events arrive in the order things happened.
- Dropping events that have no handler without telling anyone.
- Retrying a failing event forever and blocking the queue.
- Letting an LLM handler send messages or book things directly.
- Using one done flag for an event that has several handlers.

> **Golden Rule**
> 
> Give every event an ID and every handler a memory of the IDs it has finished. Without both an event system will repeat work.

---

## 9. Interview Questions

These questions check whether you can build a reliable event system.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why use events instead of polling? | Work starts at once and runs only when something happens. |
| What does at least once delivery mean? | Every event arrives but some arrive more than once. |
| How do you make a handler idempotent? | Save the event ID with the handler name and skip it when seen again. |
| What do you do with an event that comes too early? | Put it back in the queue and retry with a limit. |
| What is a dead letter list? | Where events go after too many failures or when no handler exists. |
| Where do LLM agents fit? | In handlers for free text events. Code still performs the actions. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- Events start only the handlers that subscribe to their type.
- Expect duplicates and make every handler check the event ID.
- Expect wrong order and retry early events with a limit.
- Keep failed and unknown events where a person checks them.
- Use LLM agents for free text events and keep actions in code.

### 10.2 What Comes Next

Long workflows must survive restarts and crashes. The next lesson **Workflow State Persistence** shows how to save their state and resume safely.

