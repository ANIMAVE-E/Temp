# Event-Driven Workflow

*AI Engineer › Orchestration Frameworks › Workflow Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/event-driven-workflow

The previous lesson covered human-in-the-loop adding a person into an automated workflow. This lesson covers event-driven workflow a pattern that reacts immediately to a relevant event rather than running on a fixed schedule or waiting for direct input.

![An event occurring somewhere in the system waking up an event-driven workflow that reacts to it resulting in the appropriate step running in response to that specific event](../images/event-driven-workflow/1785916877107-428292287.png)

*This is exactly what an event-driven workflow does: reacting immediately when a relevant event occurs rather than waiting on a fixed schedule.*

---

## 1. Introduction

### 1.1 What is it?

An event-driven workflow waits idle until a relevant event occurs then wakes up and runs the appropriate step in response to that specific event.

### 1.2 Why does it exist?

Event-driven workflows exist because many real processes need to react the moment something happens not on a fixed timer that might be too early or too late.

### 1.3 Why should you learn it?

Most agents in production are not started by a person typing into a chat box. They are started by things that happen: a payment fails, a ticket is created, a PDF lands in a storage bucket or a pull request is opened. This lesson builds on the sequential and parallel workflows from earlier in this module and adds the missing piece: how a workflow gets started at the right moment and how it stays correct when events arrive twice, late or in a burst.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A smoke detector that reacts the instant it senses smoke rather than checking on a fixed schedule responds exactly when needed. An event-driven workflow reacts to its own relevant events the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's workflow ran on a fixed schedule checking for new orders every hour causing real delays. Switching to an event-driven workflow that reacted the instant a new order arrived removed that delay entirely.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Human-in-the-loop covered in the previous lesson waits for a person's direct input. An event-driven workflow instead waits for any relevant event not necessarily a person and reacts the moment it happens.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Event | A small record of something that happened. It usually carries an id, a type such as order.created, a timestamp and a data payload |
| Event source (producer) | The system that emits events. Examples are a payment gateway, a storage bucket or your own API |
| Event broker | The middle layer that stores events until a consumer takes them. Examples are a message queue such as RabbitMQ or SQS or a log such as Kafka |
| Event listener (consumer) | The part of a workflow that waits idle and picks up each new event |
| Trigger | The specific event type that causes a particular workflow to start |
| Webhook | An HTTP request that one service sends to your URL when an event happens on its side |
| Idempotent handler | A handler that gives the same final result even if the same event is processed twice |
| Dead letter queue | A separate place where events that cannot be processed are parked for a human or a retry job |

### 3.2 Fundamental principles

A scheduled workflow runs on a fixed timer regardless of what actually happened. An event-driven workflow instead runs exactly when a relevant event occurs.

![Scheduled workflow running on a fixed timer regardless of what actually happened compared with an event-driven workflow running exactly when a relevant event occurs](../images/event-driven-workflow/1785916880833-635770793.png)

*This comparison shows exactly what makes an event-driven workflow more responsive: reacting to real events instead of a fixed timer.*

### 3.3 Important components

- An event source generating the events the workflow needs to react to.
- An event broker or queue holding events safely until a listener is ready for them.
- An event listener waiting idle until a relevant event actually occurs.
- A router that looks at the event type and picks the right handler.
- Handlers that run the actual response. In an AI system a handler often calls an LLM or starts an agent.
- A dead letter store for events that have no handler or keep failing.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Workflow waits idle for an event.
> - An event occurs somewhere in the connected system.
> - Workflow wakes up and identifies the event's type.
> - The appropriate step runs in response to that specific event.

### 4.2 Internal processing

Inside a real system the listener does a little more than wake up and run a step. It pulls the next event from the broker and checks the event id against the ids it has already processed. If the id is new it routes the event to the handler for its type. Only after the handler finishes does the listener acknowledge the event so the broker can delete it.

This order matters. If the listener crashes halfway the broker never got an acknowledgement so it delivers the event again later. That is why most brokers and webhook providers promise at least once delivery and not exactly once delivery. Your handler must therefore be safe to run twice for the same event.

![Workflow waiting idle for an event an event occurring somewhere in the connected system workflow waking up and identifying the event type appropriate step running in response to that specific event](../images/event-driven-workflow/1785916883452-350554894.png)

*This flow is exactly the practical process behind an event-driven workflow reacting immediately to a relevant event.*

### 4.3 Data flow

Examples of events triggering a workflow include a new message arriving in a queue a file being uploaded to storage and a status change in an external system.

Whatever the source the data that flows is a small event envelope. A typical one looks like this:

```json
{
  "id": "evt_9f2c",
  "type": "ticket.created",
  "created_at": "2026-11-30T10:15:00Z",
  "data": {"ticket_id": "T-77", "text": "I was charged twice"}
}
```

The id is used for deduplication. The type decides which handler runs. The data carries only what the handler needs. Large items such as the uploaded file itself stay in storage and the event carries just a link or key to them.

![Examples of events triggering a workflow including a new message arriving in a queue a file being uploaded to storage and a status change in an external system](../images/event-driven-workflow/1785916885665-330981098.png)

*Recognizing these examples together is exactly what a developer needs to see how broadly event-driven workflows apply.*

### 4.4 Delivery guarantees

| Guarantee | What it means | What your handler must do |
|---|---|---|
| At most once | An event is delivered zero or one time. Lost events are never retried | Accept that some events will be missed. Rarely acceptable for orders or payments |
| At least once | An event is delivered one or more times. Nothing is lost but duplicates happen | Deduplicate by event id or make the action idempotent. This is the common default |
| Exactly once | Each event takes effect exactly one time | Usually built on top of at least once delivery plus idempotent processing rather than given for free |

Ordering is the other trap. Events from different sources can arrive out of order. A payment.refunded event can reach you before the matching payment.succeeded event. Store a version number or timestamp with your records and ignore an event that is older than what you already have.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A system needing to react immediately to unpredictable events connects event sources to an event-driven workflow engine. The workflow wakes up and runs the correct step for each incoming event and the system responds promptly without waiting on a fixed schedule.

![A system needing to react immediately to unpredictable events event sources connected to an event-driven workflow engine workflow waking up and running the correct step for each incoming event system responding promptly without waiting on a fixed schedule](../images/event-driven-workflow/1785916887578-537687721.png)

*This end-to-end view is exactly how an event-driven workflow fits into a real system needing to react promptly to unpredictable events.*

### 5.2 Component interaction

- The source publishes an event to the broker and moves on. It does not wait for the workflow to finish.
- The broker keeps the event until a listener asks for it and confirms it.
- The listener deduplicates the event and hands it to the router.
- The router calls the handler registered for that event type. A handler may itself publish new events such as ticket.classified which can trigger the next workflow.
- The listener acknowledges the event only after the handler succeeds. Repeated failures move the event to the dead letter queue.

### 5.3 Scalability considerations

An event-driven workflow handles bursts well because the broker acts as a buffer. If a sale brings ten thousand orders in a minute the queue absorbs them and you add more listener instances to drain it faster. Each listener takes different events from the same queue. The catch is that handlers which call an LLM are slow and rate limited. Limit how many events each listener processes at once so a burst does not hit the model provider's rate limit or blow your token budget.

### 5.4 Where it fits in production

Production systems use event-driven workflows for tasks like processing new orders reacting to file uploads and responding to status changes in connected systems.

---

## 6. Examples

### 6.1 Beginner example

A workflow that reacts the moment a single new item is added to a queue. Here Python's built in queue stands in for a real broker.

```python
import queue

events = queue.Queue()
events.put({"type": "new_item", "item": "invoice_042.pdf"})

event = events.get()
print(f"Woke up for {event['type']}: {event['item']}")
```

Output:

```text
Woke up for new_item: invoice_042.pdf
```

### 6.2 Intermediate example

A workflow that reacts differently depending on which of several possible event types occurred. A dictionary maps each type to its handler and unknown types are ignored instead of crashing the loop.

```python
def on_order(event):
    return f"Reserve stock for {event['order_id']}"

def on_payment_failed(event):
    return f"Email customer about failed payment on {event['order_id']}"

def on_ticket(event):
    return f"Send ticket {event['ticket_id']} to the triage agent"

HANDLERS = {
    "order.created": on_order,
    "payment.failed": on_payment_failed,
    "ticket.created": on_ticket,
}

incoming = [
    {"type": "order.created", "order_id": "ORD-7"},
    {"type": "ticket.created", "ticket_id": "T-3"},
    {"type": "payment.failed", "order_id": "ORD-7"},
    {"type": "user.renamed", "user_id": "U-1"},
]

for event in incoming:
    handler = HANDLERS.get(event["type"])
    print(handler(event) if handler else f"Ignored unknown event {event['type']}")
```

Output:

```text
Reserve stock for ORD-7
Send ticket T-3 to the triage agent
Email customer about failed payment on ORD-7
Ignored unknown event user.renamed
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An online store in Bengaluru receives a ticket.created webhook from its helpdesk every time a customer writes in. The event goes into a queue. A listener picks it up and an LLM classifies the ticket as billing technical or general. Billing tickets get a draft reply that a human approves. Because the helpdesk may send the same webhook twice the listener skips any ticket id it has already handled so customers never get two replies.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete in process version of an event-driven workflow built with asyncio. It has a queue as the broker a listener loop deduplication by event id handler registration by event type and a dead letter list. The classify_ticket function is a simple keyword stand in for the LLM call you would make in a real agent.

```python
import asyncio
from dataclasses import dataclass, field
from datetime import datetime, timezone


@dataclass
class Event:
    id: str
    type: str
    data: dict
    created_at: str = field(default_factory=lambda: datetime.now(timezone.utc).isoformat())


class EventBus:
    def __init__(self):
        self.queue = asyncio.Queue()
        self.handlers = {}
        self.seen_ids = set()
        self.dead_letters = []

    def on(self, event_type):
        def register(fn):
            self.handlers.setdefault(event_type, []).append(fn)
            return fn
        return register

    async def publish(self, event):
        await self.queue.put(event)

    async def run_listener(self):
        while True:
            event = await self.queue.get()
            try:
                if event.id in self.seen_ids:
                    print(f"skip duplicate {event.id}")
                    continue
                handlers = self.handlers.get(event.type)
                if not handlers:
                    self.dead_letters.append(event)
                    print(f"no handler for {event.type} so {event.id} went to dead letters")
                    continue
                for handler in handlers:
                    await handler(event)
                self.seen_ids.add(event.id)
            finally:
                self.queue.task_done()


bus = EventBus()


def classify_ticket(text):
    lowered = text.lower()
    if "refund" in lowered or "charged" in lowered:
        return "billing"
    if "error" in lowered or "crash" in lowered:
        return "technical"
    return "general"


@bus.on("order.created")
async def start_fulfilment(event):
    print(f"order {event.data['order_id']}: reserve stock and book courier")


@bus.on("ticket.created")
async def triage_ticket(event):
    team = classify_ticket(event.data["text"])
    print(f"ticket {event.data['ticket_id']}: routed to {team} team")


async def main():
    listener = asyncio.create_task(bus.run_listener())
    await bus.publish(Event("evt_1", "order.created", {"order_id": "ORD-101"}))
    await bus.publish(Event("evt_2", "ticket.created", {"ticket_id": "T-77", "text": "I was charged twice"}))
    await bus.publish(Event("evt_1", "order.created", {"order_id": "ORD-101"}))
    await bus.publish(Event("evt_3", "invoice.paid", {"invoice_id": "INV-9"}))
    await bus.queue.join()
    listener.cancel()
    print(f"dead letters: {[e.id for e in bus.dead_letters]}")


if __name__ == "__main__":
    asyncio.run(main())
```

Output:

```text
order ORD-101: reserve stock and book courier
ticket T-77: routed to billing team
skip duplicate evt_1
no handler for invoice.paid so evt_3 went to dead letters
dead letters: ['evt_3']
```

### 7.2 Code explanation

- Event is a small dataclass holding the id type payload and creation time of each event.
- EventBus.on is a decorator that registers a handler for one event type. More than one handler can listen to the same type.
- run_listener waits on the queue. It skips ids it has already processed and parks events with no handler in dead_letters.
- The event id is added to seen_ids only after every handler succeeds. A failed event can therefore be retried safely.
- main publishes four events including a duplicate of evt_1 and an unknown type. queue.join waits until all of them are processed.
- In production the asyncio.Queue becomes a real broker and seen_ids becomes a database table or Redis set so it survives restarts.

### 7.3 Best coding practices

- Handle unrecognized event types gracefully rather than letting an unexpected event crash the workflow.
- Keep each event handler focused on one specific reaction making the workflow easy to extend with new event types.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Message brokers used as the event source and buffer: Apache Kafka (confluent-kafka in Python) RabbitMQ (pika or aio-pika) Redis Streams (redis-py) and cloud queues such as Amazon SQS (boto3) and Google Cloud Pub/Sub.
- Event routers that connect many sources to many targets such as Amazon EventBridge.
- Task queues such as Celery that run a handler in the background once an event has been received.
- Web frameworks such as FastAPI for receiving webhooks and pushing them onto a queue quickly.

### 8.2 Frameworks

Agent frameworks like LangGraph covered in the Prompting & APIs category define what the agent does once it is started. They do not listen to Kafka or webhooks by themselves. In practice your event handler calls graph.invoke or graph.ainvoke with data from the event. Durable workflow engines such as Temporal and Inngest add event triggers retries and long running state on top so a workflow can wait days for a follow up event.

### 8.3 Tools

Use the broker's own dashboard to watch queue depth and consumer lag. Add tracing with OpenTelemetry or an LLM tracing tool such as LangSmith so each workflow run can be traced back to the event id that started it.

### 8.4 When to use each

Use an event-driven workflow whenever a process needs to react promptly to unpredictable real-world events rather than running on a fixed schedule.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Event-driven workflows react immediately without the delay a fixed schedule would introduce.
- They scale naturally to bursts of activity running only when relevant events actually occur.

### 9.2 Drawbacks

- A missed or dropped event can mean a workflow never runs when it should have.
- Debugging an event-driven system can be harder since behavior depends on the timing of external events.

### 9.3 Trade-offs

Event-driven workflows trade some added debugging complexity for genuinely prompt responsive reactions to real-world events.

### 9.4 Common mistakes

- Not handling a missed or duplicate event risking a workflow running incorrectly or not at all.
- Not handling an unrecognized event type gracefully causing an unexpected failure.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice handles unrecognized events gracefully and builds in reliability against missed or duplicate events.

### 10.2 Optimization techniques

Keep event handlers focused and independent making it easy to add support for new event types without disrupting existing ones.

### 10.3 Performance recommendations

Monitor event processing latency confirming the workflow genuinely reacts promptly as event volume grows.

---

## 11. Real Company Usage

### 11.1 Amazon

AWS offers event-driven building blocks used by many companies. An object uploaded to Amazon S3 can trigger an AWS Lambda function directly and Amazon EventBridge routes events from AWS services and SaaS apps to targets.

### 11.2 Stripe

Stripe sends webhook events such as payment_intent.succeeded to your endpoint as soon as they happen. Its documentation warns that the same event can be delivered more than once and that events may arrive out of order so handlers should log processed event ids and not depend on order.

### 11.3 Shopify

Shopify apps subscribe to webhook topics such as orders/create and products/update. Shopify calls the app's endpoint whenever that event happens in a store instead of the app polling the Admin API.

### 11.4 GitHub

GitHub sends webhook events such as push and pull_request. CI tools and code review bots react to these events. Many AI code review bots start their review the moment a pull_request opened event arrives.

### 11.5 Dropbox

The Dropbox API offers webhooks that notify an app when files in a connected account change. The app then calls the API to fetch exactly what changed.

### 11.6 Netflix

Netflix engineering has written publicly about using Apache Kafka as the backbone for moving events between its services. It also open sourced Conductor a workflow orchestration engine that can start and resume workflows from events.

### 11.7 Production architecture

A typical production architecture connects event sources through a message queue or event bus to a workflow engine running the correct handler promptly for each incoming event.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that reacts to a set of sample events running the appropriate handler for each.

### 12.2 Step-by-step implementation

1. Write a function mapping event types to their handler functions.
2. Write handler functions for at least two different event types.
3. Test the tool with a few different sample events including one unrecognized type.
4. Discuss how you would handle a duplicate event arriving twice.

### 12.3 Production-ready approach

A production-ready approach handles unrecognized and duplicate events gracefully and monitors event processing latency continuously.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a workflow silently failing to run because its expected event never actually arrived or was dropped.

### 13.2 Debugging techniques

When a workflow seems not to have run check the event source directly to confirm whether the expected event actually occurred and was delivered.

### 13.3 Monitoring

Monitor event volume processing latency and any dropped or unrecognized events over time.

### 13.4 Logging

Log every received event and which handler ran in response supporting debugging of missed or unexpected workflow runs.

### 13.5 Security

Validate incoming events before processing them since an event source can still deliver malformed or unexpected data.

### 13.6 Cost optimization

An event-driven workflow avoids the wasted cost of a fixed schedule polling for change that hasn't happened yet.

---

## 14. Summary

### 14.1 Key takeaways

- An event-driven workflow reacts immediately when a relevant event occurs not on a fixed schedule.
- It scales naturally to bursts of activity and avoids unnecessary polling.
- Handling missed duplicate and unrecognized events gracefully is essential for reliability.

### 14.2 Important points to remember

- Handle unrecognized event types gracefully.
- Build in reliability against missed or duplicate events.
- The next lesson covers state machine workflow modeling a process as well-defined states and transitions.

### 14.3 Quick revision

An event-driven workflow waits idle for a relevant event then reacts immediately with the appropriate step avoiding the delay of a fixed schedule. The next lesson covers state machine workflow modeling a process as well-defined states and transitions.

