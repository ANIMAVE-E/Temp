# Why Agents Need Interoperability

*AI Engineer › AI Agent Development › Agent-to-Agent Communication (A2A)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-why-agents-need-interoperability

Agents are now built by many different teams. A marketplace builds one and a courier firm builds another. Your own team builds a third with a different framework. Each works well alone. The trouble starts when they must work together. Every pair needs its own glue code and that code breaks when either side changes. **Interoperability** means agents from different builders can work together through a shared contract. A2A gives agents that contract so each one learns it once.

![An order agent built by a marketplace and a loom agent built by a cooperative and a courier agent built by a courier firm all speak A2A with cards and tasks](../images/aad-why-agents-need-interoperability/overview.png)

*Each agent learns the protocol once. Any of them can then reach the others.*

This lesson looks at why agents are hard to connect and how fast glue code grows. It also covers what a shared protocol gives each side. A Python example then reaches three agents built three different ways with the same client code.

---

## 1. Understanding Interoperability

These words describe the problem A2A addresses.

- **Interoperability:** The ability of systems from different builders to work together.
- **Glue code:** Custom code written to join one particular pair of systems.
- **Framework lock in:** Being stuck with one framework because other agents only work with it.
- **Opaque agent:** An agent whose code and tools and memory you cannot see.
- **Vendor agent:** An agent built and run by another company.
- **Shared contract:** A published set of rules that both sides follow.

> 💡 **Think of It Like This**
> 
> Think of the transport nagar on the edge of Azamgarh. Years ago each transporter used its own booking form. A trader sending goods by three firms kept three kinds of forms and filled each one differently.
> 
> Today most firms accept the same lorry receipt. The trader fills one form and any transporter can take the goods. A new transporter can join the market the next day.
> 
> **Each private form is glue code between two parties. The common lorry receipt is the shared contract that A2A provides.**

---

## 2. A Real Story: Forty Orders Lost Before Diwali

Mubarakpur near Azamgarh in Uttar Pradesh is famous for its handwoven silk sarees. Weaver families there sell through cooperatives and online stores.

### 2.1 The Setup

A weavers cooperative in Mubarakpur worked with three agents. An online marketplace ran an order agent and a courier firm ran a dispatch agent. The cooperative had its own loom agent built on a different framework. Secretary Shakeel Ahmad wanted orders to flow to the looms and finished sarees to flow to the courier. Developer Rukhsar Bano wrote glue code for each pair.

### 2.2 What Went Wrong

Three weeks before Diwali the marketplace updated its agent and changed how it worded replies. The glue between the order agent and the loom agent still expected the old wording. It read nothing and raised no error.

Forty orders sat unseen for three days. Nine buyers cancelled because their sarees would not arrive in time for the festival.

![A marketplace update changes its reply. The glue code expects the old format so 40 orders never reach the looms and 9 buyers cancel](../images/aad-why-agents-need-interoperability/broken-glue.png)

*One change on one side broke a link nobody was watching.*

### 2.3 Moving to a Shared Protocol

The marketplace and the courier firm already supported A2A. Rukhsar added it to the loom agent.

> 💡 **Step by Step**
> 
> - The loom agent published an agent card with its skills.
> - Each agent reached the others through A2A tasks instead of glue code.
> - The marketplace could change its agent's insides without breaking anyone.
> - A design agent from a fourth company joined by publishing its own card.
> - Rukhsar deleted all three pieces of glue code.

---

## 3. Why Agents Are Hard to Connect

Connecting two agents is harder than calling a normal API. Several things get in the way at once.

- **Different frameworks:** One team uses one framework and another team uses a different one. Their message formats do not match.
- **Different owners:** A vendor will not share its prompts or tools or code.
- **Long running work:** An agent may take minutes or hours and send progress along the way.
- **Follow up questions:** An agent may need more details before it can finish.
- **Separate releases:** Each side updates on its own schedule.
- **Trust lines:** Each side must check who is calling and what they may request.

A plain function call handles none of these well. A protocol built for agents handles all of them in one agreed way.

---

## 4. Glue Grows by Pairs

If every agent may need every other agent the number of links grows fast.

| Agents | Custom Glue Pairs | A2A Endpoints |
|---|---|---|
| 3 | 3 | 3 |
| 4 | 6 | 4 |
| 6 | 15 | 6 |
| 10 | 45 | 10 |

With three agents the counts look the same. The gap opens as soon as more agents join.

![With custom glue a design agent that joins needs glue to the orders and loom and courier agents so three new pieces must be kept working. With A2A it publishes one agent card and that is the only new piece](../images/aad-why-agents-need-interoperability/fourth-agent.png)

*A new agent costs one card instead of a link to every other agent.*

> **Golden Rule**
> 
> Count the links before you write glue. If every new agent adds a link to each existing one a shared protocol will pay for itself.

---

## 5. What a Shared Protocol Gives

Each side gains something different.

- **For agent builders:** One A2A server lets any client agent use your skills.
- **For agent users:** One client can reach any agent that publishes a card.
- **For vendors:** Their prompts and tools stay private behind the protocol.
- **For changes:** Each side can rebuild its insides without breaking the others.
- **For choice:** You can swap one vendor's agent for another with little work.
- **For visibility:** A2A does not stop a partner from changing its wording. It helps because results can travel as structured data parts and every task ends in a clear state such as completed or failed. A broken link then shows up at once instead of reading nothing in silence as the old glue did.

---

## 6. Reach Three Different Agents in Python

This example builds three agents in three different styles. One is a class and one is a function and one is a rule table. Each is wrapped once as an A2A agent and runs as its own small web app. One ask function then reaches all three in the same way.

### 6.1 The Full Code

The code needs Python 3.10 or newer and `pip install "a2a-sdk[http-server]==1.3.0"`.

```python
import asyncio
import logging

import httpx
from starlette.applications import Starlette

from a2a.client import A2ACardResolver, ClientConfig, ClientFactory
from a2a.helpers import get_message_text, new_text_message
from a2a.server.agent_execution import AgentExecutor
from a2a.server.request_handlers import DefaultRequestHandlerV2
from a2a.server.routes import create_agent_card_routes, create_jsonrpc_routes
from a2a.server.tasks import InMemoryTaskStore
from a2a.types import AgentCapabilities, AgentCard, AgentInterface, AgentSkill, Role, SendMessageRequest

logging.disable(logging.CRITICAL)


class MarketplaceAgent:
    def __init__(self):
        self.waiting = 40

    def reply(self, text):
        return f"{self.waiting} saree orders waiting for Diwali"


def loom_agent(text):
    return "12 sarees on the looms this week"


COURIER_RULES = {"pickup": "pickup booked for 4 PM today", "rate": "Rs 90 a parcel to Delhi"}

AGENTS = [
    ("orders", "marketplace-orders", "a class", MarketplaceAgent().reply, "How many orders are waiting?"),
    ("loom", "loom-production", "a function", loom_agent, "What is on the looms?"),
    ("courier", "courier-dispatch", "a rule table",
     lambda text: COURIER_RULES["pickup" if "pickup" in text else "rate"], "Book a pickup for today"),
]


class Wrapped(AgentExecutor):
    def __init__(self, answer):
        self.answer = answer

    async def execute(self, context, event_queue):
        text = self.answer(context.get_user_input())
        await event_queue.enqueue_event(new_text_message(text, context_id=context.context_id))

    async def cancel(self, context, event_queue):
        pass


def a2a_app(host, name, answer):
    card = AgentCard(
        name=name, description=f"{name} agent", version="1.0",
        supported_interfaces=[AgentInterface(url=f"http://{host}.example/a2a", protocol_binding="JSONRPC",
                                             protocol_version="1.0")],
        capabilities=AgentCapabilities(), default_input_modes=["text/plain"], default_output_modes=["text/plain"],
        skills=[AgentSkill(id=host, name=name, description=f"Answers questions for {name}", tags=[host])],
    )
    handler = DefaultRequestHandlerV2(agent_executor=Wrapped(answer), task_store=InMemoryTaskStore(), agent_card=card)
    return Starlette(routes=create_agent_card_routes(card) + create_jsonrpc_routes(handler, "/a2a"))


async def ask(http, base_url, question):
    card = await A2ACardResolver(http, base_url).get_agent_card()
    client = ClientFactory(ClientConfig(httpx_client=http, streaming=False)).create(card)
    message = new_text_message(question, role=Role.ROLE_USER)
    async for reply in client.send_message(SendMessageRequest(message=message)):
        return card.name, get_message_text(reply.message)


async def main():
    mounts = {f"http://{host}.example": httpx.ASGITransport(app=a2a_app(host, name, answer))
              for host, name, _, answer, _ in AGENTS}
    print("three agents built three different ways")
    async with httpx.AsyncClient(mounts=mounts) as http:
        for host, _, style, _, question in AGENTS:
            name, answer = await ask(http, f"http://{host}.example", question)
            print(f"  {name:<19} built as {style:<13} -> {answer}")
    print("one ask function reached all three")
    print()
    print(f"{'agents':<8} {'custom glue pairs':<19} A2A endpoints")
    for n in (3, 4, 6, 10):
        print(f"{n:<8} {n * (n - 1) // 2:<19} {n}")


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as many_agents.py and run `python many_agents.py`.

```text
three agents built three different ways
  marketplace-orders  built as a class       -> 40 saree orders waiting for Diwali
  loom-production     built as a function    -> 12 sarees on the looms this week
  courier-dispatch    built as a rule table  -> pickup booked for 4 PM today
one ask function reached all three

agents   custom glue pairs   A2A endpoints
3        3                   3
4        6                   4
6        15                  6
10       45                  10
```

### 6.3 How the Code Works

1. **MarketplaceAgent and loom_agent and COURIER_RULES.** Three agents built in three different ways.
2. **Wrapped.** One small executor that puts any of them behind A2A. A quick answer goes back as a message with no task.
3. **a2a_app.** Builds a card and a web app for each agent at its own address.
4. **mounts.** Sends each address to its own app so the three behave like separate services.
5. **ask.** Reads a card and sends a question. It has no idea how the agent behind it was built.

Look at the first block of output. The three answers came from a class and a function and a rule table. Yet the ask function did not change once. The table shows glue pairs growing far faster than endpoints as agents are added.

### 6.4 Try These Changes Yourself

1. Add a fourth agent for designs and reach it with the same ask function.
2. Change the marketplace reply wording and notice the client still runs because it only shows the text. Then think about what a client that parsed the number out of that text would need. The answer is a structured data part with a field for the count.
3. Print each card's skills before asking the question.

---

## 7. Common Mistakes

Teams adopt or skip A2A for the wrong reasons.

### 7.1 Mistakes Teams Make

- Writing glue for every new pair of agents out of habit.
- Parsing another agent's free text replies with fragile rules.
- Asking a vendor for its prompts instead of its agent card.
- Forcing every team onto one framework so agents can talk.
- Assuming a protocol makes another company's agent trustworthy.
- Building an A2A server for an agent only one program will ever call.

> **Golden Rule**
> 
> Use A2A when agents are built and run by different teams. Inside one program a plain function call is enough.

---

## 8. Interview Questions

These questions check whether you understand why interoperability matters.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is interoperability? | The ability of systems from different builders to work together. |
| Why is connecting agents hard? | Different frameworks and owners and long running work. |
| How fast does glue code grow? | By pairs so ten agents can need 45 links. |
| What does a vendor keep private with A2A? | Its prompts and tools and code. |
| When is A2A not needed? | When all the agents live inside one program. |
| What does a new agent need to join? | Its own agent card and an A2A endpoint. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Agents are built by many teams on many frameworks.
- Glue code between pairs breaks when either side changes.
- Links grow by pairs while A2A endpoints grow one per agent.
- A shared protocol hides each agent's insides from the others.
- Inside one program plain calls are still enough.

### 9.2 What Comes Next

A2A sounds a lot like MCP. The next lesson **MCP vs A2A** shows where each one fits.

