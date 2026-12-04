# Integrating Independently Deployed Agents

*AI Engineer › AI Agent Development › Agent-to-Agent Communication (A2A)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-integrating-independently-deployed-agents

In production each agent runs as its own service. Different teams own them. They live on different servers and release on different days. Any call can be slow or fail or reach an agent that changed yesterday. **Integrating independently deployed agents** means planning for all of that from the start. Calls need timeouts. Retries must be safe so a repeat does not double the work. A failing partner must not drag the caller down with it. A shared trace ID must let each team follow one order across all of them.

![A planning agent at a parts maker calls a supplier agent at another company that may be slow. It also calls a transport agent at a third company that may be down](../images/aad-integrating-independently-deployed-agents/overview.png)

*Each arrow crosses a network and a company line.*

This lesson covers what changes when agents are deployed apart and the patterns that keep calls safe. It also covers agreements between teams. A Python example then runs two agents as separate processes and handles a slow reply and a partner that goes down.

---

## 1. Understanding Separate Deployment

These words describe calls between agents that live apart.

- **Independent deployment:** Each agent is built and released by its own team on its own schedule.
- **Timeout:** The longest a caller will wait for a reply.
- **Idempotency key:** A unique key such as an order number that makes a repeated request safe.
- **Backoff:** Waiting a little longer before each new attempt.
- **Circuit breaker:** A switch that stops calls to a partner after repeated failures.
- **Version skew:** Two agents built against different versions of a card or protocol.
- **Trace ID:** One ID carried by every message of a single piece of work.

> 💡 **Think of It Like This**
> 
> Think of two factories in Rudrapur that trade by letter. Each order letter carries a reference number. If no reply comes in a day the clerk sends a copy with the same number so the supplier does not ship twice.
> 
> If the supplier's office is shut for a week the clerk stops sending letters and keeps new ones in a tray. Both offices write the same file number on every paper about one order.
> 
> **The reference number is the idempotency key and the tray is the circuit breaker. The shared file number is the trace ID.**

---

## 2. A Real Story: 120 Brake Drums for One Order

Rudrapur in Uttarakhand has a large industrial estate full of auto parts makers. They supply the truck and car plants nearby.

### 2.1 The Setup

An auto parts maker in Rudrapur ran a planning agent. It reserved parts from a supplier's agent and booked trucks from a transporter's agent. Each agent belonged to a different company. Plant head Hemant Joshi wanted the next day's plan fixed by evening. Developer Pooja Bhatt set a timeout of one second and retried with a fresh request after every timeout.

### 2.2 What Went Wrong

At month end the supplier's agent was slow. Every retry looked like a new order. One order for 40 brake drums locked 120 drums in the supplier's stock. Another buyer's line stopped for want of them.

That same week the transporter took its agent down for an update at noon. The planning agent retried every second for an hour. Nobody could match errors across the three companies because no ID linked them.

![The supplier was slow at month end. The client timed out after one second and sent a brand new request each time. This locked 120 drums for a 40 drum order](../images/aad-integrating-independently-deployed-agents/three-reservations.png)

*A retry without a key is a new order.*

### 2.3 Making Calls Safe

Pooja and the two partner teams agreed on a few rules.

> 💡 **Step by Step**
> 
> - Each order carried an order key and the supplier reused its booking for a repeated key.
> - A timeout led to a retry with the same key after a longer wait.
> - Two failures in a row opened a circuit breaker and new work was queued.
> - A trace ID travelled with every message so all three teams could follow one order.
> - The planning agent read each card at start and checked the version and skill it needed.
> - Partners promised to keep an old skill working for a month after any rename.

---

## 3. What Changes Across Deployments

Calls that were safe inside one program become risky across services.

| Concern | Inside One Program | Across Separate Agents |
|---|---|---|
| Calls | Always reach the code | May be slow or fail |
| Releases | Ship together | Ship on different days |
| Errors | One stack trace | Spread over several companies |
| Versions | Always match | May drift apart |
| Retries | Rarely needed | Normal and must be safe |

---

## 4. Patterns That Keep Calls Safe

A safe call follows the same path every time.

![Check the card version and skill. Send with an order key and a trace ID. When the reply comes in time use the result. If not retry with the same key and a longer wait. Too many failures open the circuit and queue the work](../images/aad-integrating-independently-deployed-agents/safe-call.png)

*Each step guards against one kind of failure.*

- **Timeouts everywhere:** No call should wait without a limit.
- **Idempotency keys:** The remote agent must return the earlier result when a key repeats. A2A has no standard idempotency field. So both teams agree on a metadata key such as order_key and the remote agent stores results by it.
- **Backoff:** Wait longer before each retry so a busy partner can recover. Add a small random jitter to each wait so many callers do not all retry at the same moment.
- **Circuit breaker:** Stop calling a partner that keeps failing and queue the work. After a cool down a real breaker lets one trial call through. If it works the circuit closes and the queue drains. If it fails the circuit stays open. The example keeps only the opening step to stay short.
- **Trace IDs:** Put one in the message metadata and log it on every side.
- **Version checks:** Read the card at start and confirm the version and the skills you rely on.

> **Golden Rule**
> 
> Retry only with the same idempotency key. A retry without one is a brand new request.

---

## 5. Agreements Between Teams

Code alone cannot fix problems that cross company lines. Partners also need a few promises.

- **Announce changes:** Share card changes before they go live.
- **Keep old skills a while:** A renamed skill should keep working for an agreed period.
- **Share IDs and codes:** Agree to log trace IDs and to use clear error codes.
- **Agree on limits:** Settle timeouts and request rates in advance.
- **Name a contact:** Each side should know whom to call during an outage.

---

## 6. Call Separate Agents in Python

This example starts a supplier agent and a transport agent as two separate processes on real ports. The planning client checks the supplier's card and survives a slow reply with a safe retry. It then handles the transport agent going down with a circuit breaker.

### 6.1 The Full Code

The code needs Python 3.10 or newer and `pip install "a2a-sdk[http-server]==1.3.0" uvicorn`. Ports 8773 and 8774 must be free. It takes about four seconds.

```python
import asyncio
import logging
import socket
import subprocess
import sys
import time

import httpx
import uvicorn
from starlette.applications import Starlette

from a2a.client import A2AClientError, A2AClientTimeoutError, A2ACardResolver, ClientConfig, ClientFactory
from a2a.helpers import get_artifact_text, new_task_from_user_message, new_text_message, new_text_part
from a2a.server.agent_execution import AgentExecutor
from a2a.server.request_handlers import DefaultRequestHandlerV2
from a2a.server.routes import create_agent_card_routes, create_jsonrpc_routes
from a2a.server.tasks import InMemoryTaskStore, TaskUpdater
from a2a.types import AgentCapabilities, AgentCard, AgentInterface, AgentSkill, Role, SendMessageRequest

logging.disable(logging.CRITICAL)
PORTS = {"supplier": 8773, "transport": 8774}
RESERVED = {}


def card_for(role):
    skill = {"supplier": "reserve_parts", "transport": "book_truck"}[role]
    return AgentCard(
        name=f"rudrapur-{role}", description=f"The {role} agent of an auto parts park.", version="4.2",
        supported_interfaces=[AgentInterface(url=f"http://127.0.0.1:{PORTS[role]}/a2a", protocol_binding="JSONRPC",
                                             protocol_version="1.0")],
        capabilities=AgentCapabilities(), default_input_modes=["text/plain"], default_output_modes=["text/plain"],
        skills=[AgentSkill(id=skill, name=skill, description=skill.replace("_", " "), tags=[role])],
    )


class PartsAgent(AgentExecutor):
    async def execute(self, context, event_queue):
        task = new_task_from_user_message(context.message)
        await event_queue.enqueue_event(task)
        updater = TaskUpdater(event_queue, task.id, task.context_id)
        key = context.message.metadata["order_key"]
        trace = context.message.metadata["trace_id"]
        first_time = key not in RESERVED
        RESERVED.setdefault(key, {"booking": f"RS-{1000 + len(RESERVED) + 1}", "requests": 0})
        RESERVED[key]["requests"] += 1
        if first_time:
            await asyncio.sleep(1.5)
        entry = RESERVED[key]
        text = (f"{entry['booking']} for 40 brake drums  requests {entry['requests']}  "
                f"reservations {len(RESERVED)}  trace {trace}")
        await updater.add_artifact([new_text_part(text)], name="reservation")
        await updater.complete()

    async def cancel(self, context, event_queue):
        pass


def serve(role):
    card = card_for(role)
    handler = DefaultRequestHandlerV2(agent_executor=PartsAgent(), task_store=InMemoryTaskStore(), agent_card=card)
    app = Starlette(routes=create_agent_card_routes(card) + create_jsonrpc_routes(handler, "/a2a"))
    uvicorn.run(app, host="127.0.0.1", port=PORTS[role], log_level="critical")


def wait_for_port(port):
    for _ in range(100):
        with socket.socket() as s:
            if s.connect_ex(("127.0.0.1", port)) == 0:
                return
        time.sleep(0.1)
    raise RuntimeError("agent did not start")


class Breaker:
    def __init__(self, limit):
        self.limit, self.failures = limit, 0

    def open(self):
        return self.failures >= self.limit


async def call(http, role, text, order_key, trace_id, breaker=None, attempts=3):
    if breaker and breaker.open():
        return "circuit open so the request was queued for later"
    message = new_text_message(text, role=Role.ROLE_USER)
    message.metadata.update({"order_key": order_key, "trace_id": trace_id})
    for attempt in range(1, attempts + 1):
        try:
            card = await A2ACardResolver(http, f"http://127.0.0.1:{PORTS[role]}").get_agent_card()
            client = ClientFactory(ClientConfig(httpx_client=http, streaming=False)).create(card)
            async for reply in client.send_message(SendMessageRequest(message=message)):
                return f"attempt {attempt}: {get_artifact_text(reply.task.artifacts[0])}"
        except A2AClientTimeoutError:
            print(f"   attempt {attempt} timed out so retry with the same order key")
        except (A2AClientError, httpx.HTTPError) as error:
            print(f"   attempt {attempt} failed: {type(error).__name__}")
            if breaker:
                breaker.failures += 1
                if breaker.open():
                    return "circuit opened after repeated failures"
        await asyncio.sleep(0.6 * attempt)
    return "gave up after all attempts"


async def main():
    procs = {role: subprocess.Popen([sys.executable, __file__, role]) for role in PORTS}
    for port in PORTS.values():
        wait_for_port(port)
    async with httpx.AsyncClient(timeout=1.0) as http:
        card = await A2ACardResolver(http, f"http://127.0.0.1:{PORTS['supplier']}").get_agent_card()
        print(f"supplier card version {card.version}  protocol {card.supported_interfaces[0].protocol_version}  "
              f"skills {[s.id for s in card.skills]}")
        print()
        print("1. a slow reply and a safe retry")
        result = await call(http, "supplier", "Reserve 40 brake drums", "PO-5521", "tr-77a")
        print(f"   {result}")
        print()
        print("2. the transport agent is down")
        procs["transport"].terminate()
        procs["transport"].wait(timeout=5)
        breaker = Breaker(limit=2)
        for n in (1, 2):
            print(f"   booking {n}: {await call(http, 'transport', 'Truck for Pantnagar', f'TR-{n}', 'tr-77a', breaker)}")
    procs["supplier"].terminate()
    procs["supplier"].wait(timeout=5)


if __name__ == "__main__":
    if len(sys.argv) > 1:
        serve(sys.argv[1])
    else:
        asyncio.run(main())
```

### 6.2 What You Will See

Save the file as separate_agents.py and run `python separate_agents.py`.

```text
supplier card version 4.2  protocol 1.0  skills ['reserve_parts']

1. a slow reply and a safe retry
   attempt 1 timed out so retry with the same order key
   attempt 2: RS-1001 for 40 brake drums  requests 2  reservations 1  trace tr-77a

2. the transport agent is down
   attempt 1 failed: AgentCardResolutionError
   attempt 2 failed: AgentCardResolutionError
   booking 1: circuit opened after repeated failures
   booking 2: circuit open so the request was queued for later
```

### 6.3 How the Code Works

1. **serve.** Runs one agent in its own process with uvicorn on its own port.
2. **metadata.** Carries the order key and the trace ID inside each message.
3. **RESERVED.** Keeps one booking per order key so a repeat returns the same booking.
4. **timeout of 1.0.** Makes the first slow call time out on the client.
5. **call.** Retries the same message with a longer wait each time.
6. **Breaker.** Opens after two failures so the next booking is queued at once.

Look at the first block. Here the first attempt timed out and the retry with the same key got booking RS-1001. The supplier saw two requests yet made only one reservation. The second block shows the circuit opening after two failures and the next booking going to the queue without another call.

### 6.4 Try These Changes Yourself

1. Send the retry with a new order key and count the reservations.
2. Restart the transport agent and add a check that closes the circuit again.
3. Make the client refuse a supplier card whose version is below 4.0.

---

## 7. Common Mistakes

These mistakes turn one partner's bad day into everyone's bad day.

### 7.1 Mistakes Teams Make

- Retrying with a fresh request each time.
- Calling a partner with no timeout at all.
- Retrying a dead agent every second for an hour.
- Calling a partner without checking its card first.
- Logging errors that cannot be matched across companies.
- Renaming a skill with no notice to partners.

> **Golden Rule**
> 
> Put a trace ID on every message that crosses a company line. Without it each team sees only its own piece of the problem.

---

## 8. Interview Questions

These questions check whether you can join agents run by separate teams.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What makes a retry safe? | Sending it with the same idempotency key. |
| What does a circuit breaker do? | Stops calls to a failing partner and queues the work. |
| Why use backoff? | To give a busy partner time to recover. |
| Where can a trace ID travel in A2A? | In the message metadata. |
| What is version skew? | Two agents built against different versions of a card or protocol. |
| What should partners agree on? | Change notices and deprecation periods and limits and contacts. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Agents deployed apart can be slow or down or changed.
- Every call needs a timeout.
- Retries must carry the original order key.
- Circuit breakers protect the caller from a failing partner.
- Trace IDs and team agreements make problems traceable.

### 9.2 What Comes Next

Every piece of A2A is now in place. The last lesson of this module **Building an Agent-to-Agent Integration** joins them in one working system.

