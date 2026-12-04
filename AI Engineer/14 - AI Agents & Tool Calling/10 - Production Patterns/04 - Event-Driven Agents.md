# Event-Driven Agents

*AI Engineer › AI Agents & Tool Calling › Production Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/event-driven-agents

The previous lesson covered stateful agents which save their progress so a run survives restarts. This lesson covers event driven agents. They do not run in a loop waiting for work. They wake up when something happens such as a new ticket or a failed payment or a pushed commit. The event driven workflow lesson in the Workflow Patterns module applied this idea to workflows. Here we apply it to how agents are triggered in production.

![An event happening somewhere in a connected system waking up an event-driven agent that responds to it resulting in the agent taking action without running continuously in the meantime](../images/event-driven-agents/1785918936606-264948595.png)

*This is exactly what an event-driven agent does: waking up to respond to a relevant event rather than running continuously in the meantime.*

---

## 1. Introduction

### 1.1 What is it?

An event driven agent is started by events instead of by a person typing a prompt or by a loop that keeps checking for work. An event is a small message saying that something happened. It usually carries an ID and a type and a few fields. The agent reacts to the event and saves any state and goes back to waiting.

### 1.2 Why does it exist?

Most business work arrives as events. A customer opens a ticket. A payment fails. A new file lands in storage. A build breaks. Polling for these changes every few seconds wastes compute and API quota and still reacts late. Event driven agents react within moments of the event and cost nothing while nothing is happening. They also fit naturally with the stateful design from the previous lesson because state is loaded fresh for each event.

### 1.3 Why should you learn it?

Webhooks and queues and serverless functions are the everyday tools of production AI systems. Many real agents are never chatted with at all. They sit behind a webhook and act on events. Knowing how to receive events safely and handle duplicates and avoid loops is an essential production skill.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A society security guard does not walk to every flat every minute to ask if a delivery has come. The intercom rings when a delivery boy arrives and the guard acts on that call. The rest of the time he is free. An event driven agent waits for its intercom call in the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fintech team ran an agent every two minutes to scan for failed payments and message customers. Most runs found nothing yet each run loaded data and called a model to check. The team switched to the payment gateway's payment failed webhook. The agent now runs only when a payment fails and messages go out within seconds instead of up to two minutes later.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Stateful agents from the previous lesson make sure a run can continue after a restart. Event driven agents decide when a run starts at all. Combined they give agents that sleep until an event and then load the right state and act and save state again.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Event | A message that something happened with an ID and a type and data |
| Producer | The system that emits events such as a payment gateway or GitHub |
| Webhook | An HTTP request a producer sends to your endpoint when an event happens |
| Event bus or queue | Middleware that stores and delivers events such as Kafka or SQS or EventBridge |
| Consumer | The service that receives events. Here that is the agent worker |
| Idempotent consumer | A consumer that records event IDs so a duplicate delivery does nothing |
| Dead letter queue | A place for events that keep failing so they can be inspected later |

### 3.2 Fundamental principles

Polling asks again and again whether anything has changed. Events push the change to you. Event systems usually promise at least once delivery. The same event can arrive twice. Events can also arrive out of order. So an event driven agent must check event IDs for duplicates and must load the latest state instead of trusting that events arrive in sequence.

![Continuously running agent staying active and polling even when nothing is happening compared with an event-driven agent waking up only when a relevant event actually occurs](../images/event-driven-agents/1785918938834-798287547.png)

*This comparison shows exactly what event-driven agents save: wasted continuous activity replaced by waking only when genuinely needed.*

### 3.3 Important components

- Event sources such as webhooks from SaaS tools and database change streams and schedules.
- An intake endpoint that verifies the event and puts it on a queue and replies quickly.
- A router that sends each event type to the right agent handler and ignores the rest.
- Idempotency and loop guards so duplicates and the agent's own actions do not trigger extra runs.
- A dead letter queue for events that fail after several retries.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A producer emits an event such as ticket.created.
> - The intake endpoint verifies the signature and queues the event and replies with a 2xx status.
> - An idle agent worker is woken by the queue and receives the event.
> - It checks for duplicates and loops and routes the event to the right handler.
> - The handler loads state and runs the agent and saves the result. The worker then waits for the next event.

### 4.2 Internal processing

Waking is real. An asyncio worker blocked on await queue.get uses no CPU until an event arrives. A serverless function is not running at all until the platform invokes it. The intake endpoint must reply fast because producers have timeouts. Slack for example expects a reply to an event within three seconds and retries otherwise. So the slow agent work happens after the event is queued and never inside the webhook request.

![Agent sitting idle not running continuously a relevant event occurring somewhere in the connected system agent waking up specifically to handle that event agent taking the appropriate action then returning to idle again](../images/event-driven-agents/1785918940651-822585030.png)

*This flow is exactly the practical process behind an agent efficiently reacting to events instead of running continuously.*

### 4.3 Data flow

Events reach agents in three common ways. Webhooks push events over HTTP from tools such as GitHub and Stripe and Slack. Message queues and buses such as SQS and Kafka and EventBridge deliver events between your own services. Schedules emit time events such as every day at 9 AM for agents that write daily reports. One agent can listen to all three.

![Reasons to use event-driven agents including resource efficiency no wasted work while idle prompt response reacting the moment a relevant event happens and scalability handling many idle agents without wasting compute](../images/event-driven-agents/1785918942802-465595414.png)

*Recognizing these benefits together is exactly what a developer needs to see why event-driven agents matter at scale.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In production a webhook endpoint verifies each event and writes it to a queue and returns 202 at once. Agent workers consume the queue. They load state for the ticket or order from the store and run the agent and save the result. Events that fail several times go to a dead letter queue. An autoscaler or a serverless platform adds workers when events pile up.

![A system with many agents that only occasionally need to act agents sitting idle until a relevant event occurs event waking the correct agent to handle it specifically agent acting and returning to idle ready for the next event](../images/event-driven-agents/1785918944691-848310409.png)

*This end-to-end view is exactly how event-driven agents fit into a real system with many agents that only occasionally need to act.*

### 5.2 Component interaction

- The next lesson covers monitoring and observability which shows what agents are doing in production.
- This builds on the event driven workflow lesson in the Workflow Patterns module.
- It connects to async processing in the API Production Concepts module of the Prompting and APIs category. Long agent work is moved off the request path in the same way.

### 5.3 Scalability considerations

Event driven agents scale with the event rate. Bursts are the main risk. A sale or an outage can produce thousands of events in a minute. A queue absorbs the burst and workers drain it at the rate the model provider allows. Debouncing groups many events about the same ticket into one agent run which saves both time and tokens.

### 5.4 Where it fits in production

Use event driven agents for work that reacts to things happening in other systems: support tickets and failed payments and code review on new pull requests and document processing on upload. A chat assistant that answers a person directly is request driven rather than event driven.

---

## 6. Examples

### 6.1 Beginner example

Before trusting a webhook the agent must check that it really came from the producer. Producers such as GitHub sign the body with a shared secret using HMAC SHA256. The code verifies the signature with a constant time compare and rejects a tampered body.

```python
import hashlib
import hmac
import json

SECRET = b"webhook-secret-from-env"


def sign(body):
    return "sha256=" + hmac.new(SECRET, body, hashlib.sha256).hexdigest()


def accept(body, signature_header):
    expected = sign(body)
    if not hmac.compare_digest(expected, signature_header):
        return "401 rejected: bad signature"
    event = json.loads(body)
    return f"202 queued {event['type']} {event['id']}"


body = json.dumps({"id": "evt-91", "type": "issue.opened"}).encode()
print(accept(body, sign(body)))

tampered = body.replace(b"issue.opened", b"repo.deleted")
print(accept(tampered, sign(body)))
```

Running the file prints this output.

```text
202 queued issue.opened evt-91
401 rejected: bad signature
```

### 6.2 Intermediate example

A customer may send three quick messages and an attachment within seconds. Running the agent for each event would produce three half answers. Debouncing waits for a short window and then runs the agent once with all events for that ticket.

```python
from collections import defaultdict

WINDOW = 5

events = [
    (0, "ticket-12", "customer message"),
    (1, "ticket-12", "customer message"),
    (2, "ticket-12", "attachment added"),
    (3, "ticket-40", "customer message"),
    (9, "ticket-12", "customer message"),
]

batches = defaultdict(list)
for t, ticket, kind in events:
    open_batches = batches[ticket]
    if open_batches and t - open_batches[-1][0][0] < WINDOW:
        open_batches[-1].append((t, kind))
    else:
        open_batches.append([(t, kind)])

runs = 0
for ticket, groups in batches.items():
    for group in groups:
        runs += 1
        kinds = [kind for _, kind in group]
        print(f"agent run for {ticket} at t={group[0][0] + WINDOW}s with {len(group)} event(s): {kinds}")
print(f"{len(events)} events -> {runs} agent runs")
```

Running the file prints this output.

```text
agent run for ticket-12 at t=5s with 3 event(s): ['customer message', 'customer message', 'attachment added']
agent run for ticket-12 at t=14s with 1 event(s): ['customer message']
agent run for ticket-40 at t=8s with 1 event(s): ['customer message']
5 events -> 3 agent runs
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> GitHub lets a user assign an issue to Copilot. That assignment is an event. Copilot's coding agent starts working in the background and opens a pull request with its changes. No one types a prompt into a chat window. The issue event starts the agent.

---

## 7. Code Implementation

### 7.1 Complete implementation

The code below runs an agent worker on an asyncio queue. The worker sleeps on await queue.get until an event arrives. It skips duplicate deliveries and events that the agent itself created and event types it has no handler for. The handlers are simple functions here. In a real system they would load state and call a model.

```python
import asyncio

AGENT_NAME = "support-agent"


async def handle_ticket(event):
    return f"drafted reply for ticket {event['ticket']}"


async def handle_payment_failed(event):
    return f"sent retry link for order {event['order']}"


HANDLERS = {"ticket.created": handle_ticket, "payment.failed": handle_payment_failed}


async def agent_worker(queue, seen):
    while True:
        event = await queue.get()
        try:
            if event is None:
                return
            if event["id"] in seen:
                print(f"skip  {event['id']} duplicate delivery")
            elif event.get("source") == AGENT_NAME:
                print(f"skip  {event['id']} created by this agent")
            elif event["type"] not in HANDLERS:
                print(f"skip  {event['id']} no handler for {event['type']}")
            else:
                seen.add(event["id"])
                result = await HANDLERS[event["type"]](event)
                print(f"woke  {event['id']} {result}")
        finally:
            queue.task_done()


async def main():
    queue = asyncio.Queue()
    seen = set()
    worker = asyncio.create_task(agent_worker(queue, seen))
    events = [
        {"id": "evt-1", "type": "ticket.created", "ticket": 4411},
        {"id": "evt-2", "type": "payment.failed", "order": "OD-778"},
        {"id": "evt-1", "type": "ticket.created", "ticket": 4411},
        {"id": "evt-3", "type": "ticket.updated", "ticket": 4411, "source": AGENT_NAME},
        {"id": "evt-4", "type": "invoice.paid", "order": "OD-779"},
    ]
    for event in events:
        await queue.put(event)
    await queue.put(None)
    await worker
    print("Handled event ids:", sorted(seen))


asyncio.run(main())
```

Running the file prints this output.

```text
woke  evt-1 drafted reply for ticket 4411
woke  evt-2 sent retry link for order OD-778
skip  evt-1 duplicate delivery
skip  evt-3 created by this agent
skip  evt-4 no handler for invoice.paid
Handled event ids: ['evt-1', 'evt-2']
```

### 7.2 Code explanation

- agent_worker waits on queue.get. While the queue is empty it uses no CPU which is the idle state of an event driven agent.
- seen holds processed event IDs. The second evt-1 is skipped as a duplicate delivery.
- evt-3 has source support-agent. Skipping events the agent caused stops infinite loops where the agent reacts to its own updates.
- evt-4 has no handler and is ignored. A None message tells the worker to stop at the end of the demo.

### 7.3 Best coding practices

- Verify every webhook signature before queueing the event.
- Reply to the producer quickly and do agent work after queueing.
- Store processed event IDs and skip duplicates.
- Tag events caused by the agent and ignore them to avoid loops.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Queues and buses: Amazon SQS and EventBridge and Google Cloud Pub/Sub and Apache Kafka and Redis Streams.
- Python consumers: asyncio queues for in process work plus aiokafka and Celery for external queues.
- FastAPI from the FastAPI category for webhook endpoints with background task handoff.

### 8.2 Frameworks

Serverless platforms such as AWS Lambda and Google Cloud Run functions run code only when an event arrives. LangGraph graphs can be started from an event handler with a thread ID taken from the event such as the ticket ID.

### 8.3 Tools

Tools such as the Stripe CLI and GitHub's webhook delivery page let you replay events during development. Queue consoles show backlog and dead letter counts.

### 8.4 When to use each

Use webhooks for events from external SaaS tools. Use a queue or bus between your own services. Use schedules for time based jobs. Use a long running chat loop only when a person is actively talking to the agent.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- No compute or tokens are spent while nothing happens.
- Agents react within moments instead of waiting for the next polling cycle.
- Queues absorb bursts and let workers scale with real demand.

### 9.2 Drawbacks

- Duplicate and out of order events must be handled explicitly.
- Serverless functions can add cold start delay to the first event.
- An agent reacting to its own actions can create an endless loop of events and model calls.
- Flows spread across many events are harder to trace.

### 9.3 Trade-offs

Event driven agents trade simple control flow for efficiency and fast reaction. A loop is easy to read. Events are cheaper and quicker but need idempotency and loop guards and good tracing.

### 9.4 Common mistakes

- Doing slow agent work inside the webhook request so the producer times out and retries.
- Skipping signature checks on webhook endpoints.
- Not storing event IDs so duplicates cause double replies.
- Letting the agent's own writes trigger the agent again.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is verify and queue and acknowledge at the edge then process in workers. Every event has an ID that is used for deduplication. Failed events retry with backoff and land in a dead letter queue. Stripe documents both points: verify the Stripe-Signature header and guard against duplicate events by logging processed event IDs.

### 10.2 Optimization techniques

Debounce bursts per ticket or per user. Filter event types at the source so workers do not receive events they will ignore. Batch low priority events into periodic runs.

### 10.3 Performance recommendations

Measure time from event to finished agent action. Keep the intake endpoint under a few hundred milliseconds. Watch cold start time if you use serverless functions.

---

## 11. Real Company Usage

### 11.1 GitHub

Assigning an issue to Copilot starts its coding agent in the background and it opens a pull request. GitHub webhooks are signed with an HMAC SHA256 signature in the X-Hub-Signature-256 header.

### 11.2 Amazon Web Services

AWS Lambda runs functions in response to events from sources such as SQS and S3 and EventBridge. Nothing runs and nothing is billed for compute while no events arrive.

### 11.3 Stripe

Stripe sends webhook events for payments and subscriptions. Its documentation tells developers to return a 2xx status quickly and to handle duplicate events because the same event can be delivered more than once.

### 11.4 Slack

The Slack Events API sends events such as new messages and app mentions to your endpoint. Slack expects a reply within three seconds and retries otherwise which is why bots queue the work and reply at once.

### 11.5 Anthropic

Claude Code can run in GitHub Actions. A comment that mentions @claude on an issue or pull request triggers a workflow that runs the agent and posts its result back.

### 11.6 Google Cloud

Eventarc routes events from Google Cloud services and Pub/Sub to Cloud Run services and functions. Teams use it to start processing as soon as a file is uploaded or a message is published.

### 11.7 Production architecture

A typical production design has a webhook endpoint that verifies and queues events. Agent workers consume the queue and dedupe by event ID and load state by entity ID. Retries use backoff and a dead letter queue. Debouncing merges bursts. Every agent action carries the event ID for tracing.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an event driven support agent that wakes for new tickets and failed payments and ignores everything else.

### 12.2 Step-by-step implementation

1. Create a FastAPI webhook endpoint that verifies an HMAC signature and puts the event on a queue.
2. Write an asyncio worker that routes events by type to handler functions.
3. Store processed event IDs and test a duplicate delivery.
4. Add a loop guard for events caused by the agent itself.
5. Add debouncing so a burst of messages on one ticket triggers one run.

### 12.3 Production-ready approach

Move the queue to SQS or Redis Streams and run workers in containers or serverless functions. Add a dead letter queue and alerts on it. Store processed event IDs in Redis or Postgres with an expiry.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a webhook handler that calls the model directly. The producer times out and retries and the agent replies twice. Another is an agent that updates a ticket and then receives the ticket.updated event it just caused.

### 13.2 Debugging techniques

Follow the event ID through the intake logs and queue and worker logs. Use the producer's delivery logs to see whether an event was sent and what status your endpoint returned.

### 13.3 Monitoring

Track events received and processed and skipped as duplicates. Track time from event to action and the dead letter queue size.

### 13.4 Logging

Log event ID and type and source and the entity ID such as ticket number at every stage. Log why each skipped event was skipped.

### 13.5 Security

Verify signatures and reject old timestamps to block replay attacks. Treat event content as untrusted input to the model because a ticket body can contain prompt injection.

### 13.6 Cost optimization

Event driven agents spend nothing while idle. Debouncing and filtering cut wasted runs further. Avoid loops because a loop can burn model tokens very quickly.

---

## 14. Summary

### 14.1 Key takeaways

- Event driven agents wake when an event arrives and stay idle otherwise.
- Verify webhooks and queue events and reply fast.
- Events can arrive twice or out of order so dedupe by event ID and load fresh state.
- Guard against loops and debounce bursts.

### 14.2 Important points to remember

- Never do slow agent work inside the webhook request.
- Store processed event IDs.
- Use a dead letter queue for events that keep failing.
- The next lesson covers monitoring and observability which shows what agents are doing in production.

### 14.3 Quick revision

Event driven agents are woken by events from webhooks and queues and schedules. They verify and dedupe events and guard against loops and do the slow work in workers. The next lesson covers monitoring and observability which shows what agents are doing in production.

