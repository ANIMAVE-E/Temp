# Agent Discovery

*AI Engineer › AI Agent Development › Agent-to-Agent Communication (A2A)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-agent-discovery

A client agent cannot send a task until it knows where the other agent lives and what skills it offers. **Agent discovery** is how it finds that out. A2A places each agent's card at a fixed path on its own domain. Companies with many agents often keep a registry that maps a need to an address. Small setups simply write the address in a settings file. Cards change as agents move and gain skills. So a good client also knows when to fetch a card again.

![A trip planner needs a safari. A registry gives the safari agent's address. The client reads the card from the well known path where the agent lives and gets its skills and endpoint](../images/aad-agent-discovery/overview.png)

*The registry says where. The card says what.*

This lesson covers the three ways to find an agent and how to keep cards fresh. A Python example then discovers three agents through a registry and handles an agent that moves.

---

## 1. Understanding Discovery

These words describe how a client finds an agent.

- **Discovery:** Finding an agent and reading its card before sending work.
- **Well known path:** The fixed address /.well-known/agent-card.json on the agent's domain.
- **Registry:** A list that maps skills or names to agent addresses.
- **Direct configuration:** An address written into a settings file.
- **Cache-Control:** A header that says how long a card may be kept.
- **ETag:** A short fingerprint of the card used to check whether it changed.
- **Extended agent card:** A fuller card that some agents show only after login.

> 💡 **Think of It Like This**
> 
> Think of finding a heart doctor in Bahraich. You can read the notice board at the hospital gate. You can look up the district health directory that lists doctors by speciality. Or you can call a number saved in your phone years ago.
> 
> The saved number works until the doctor moves to another hospital. After that the call goes nowhere.
> 
> **The notice board is the well known path and the directory is a registry. A number saved long ago is direct configuration.**

---

## 2. A Real Story: The Safari That Looked Full

Bahraich in Uttar Pradesh borders Nepal. Its Katarniaghat sanctuary draws visitors for tigers and for gharials in the Girwa river.

### 2.1 The Setup

A travel agency in Bahraich built a trip planner agent. It booked jungle safaris through the safari operator's A2A agent and rooms through a forest lodge agent. Owner Mohit Agarwal wanted whole packages booked in one chat. Developer Sana Siddiqui wrote the safari agent's address and skills into the planner's settings file.

### 2.2 What Went Wrong

Before the winter season the safari operator moved its agent to a new address. It also added boat rides on the Girwa. The old address stopped answering and the planner read that failure as no seats.

For five days the planner told tourists the safari was full. The agency lost 30 bookings while seats were open. It never offered the new boat ride either.

![An address was saved in a settings file. The safari agent moved and the old address stopped answering. Then the planner told tourists the safari was full](../images/aad-agent-discovery/saved-address.png)

*A saved address went stale and a failure looked like a no.*

### 2.3 Finding Agents Properly

Sana changed how the planner found its partners.

> 💡 **Step by Step**
> 
> - The planner looked up agents by skill in a small registry.
> - It read each card from the agent's own well known path.
> - Cards were kept for an hour and then checked again with their ETag.
> - A failed card fetch was reported as unreachable and never as full.
> - New skills in a fresh card reached tourists the same day.

---

## 3. Three Ways to Find an Agent

Each method suits a different size of system.

| Method | How It Works | Good For |
|---|---|---|
| Well known path | A fixed path on the agent's site holds the card | Public agents and partners |
| Registry | A central list maps skills or names to addresses | Companies with many agents |
| Direct configuration | The address is set in a file | Small fixed setups and tests |

Many systems mix them. A registry gives the address and the card itself comes from the agent. That way the card is always the newest version.

---

## 4. Keeping Cards Fresh

A card read once and kept forever goes stale. A card fetched before every request wastes time.

![Fetch the card and its ETag. Keep it for the max age and then ask again with If-None-Match. A 304 reply means keep the cached card and a 200 reply means replace it with the new card](../images/aad-agent-discovery/freshness.png)

*Ask cheaply whether the card changed.*

- **Cache-Control:** The agent says how long its card may be kept.
- **ETag:** Send it back in an If-None-Match header when you check again.
- **HTTP 304:** The card has not changed so the cached copy stays.
- **Failed fetch:** Mark the agent unreachable and tell the user so.
- **Extended card:** Some agents list more skills after login through the GetExtendedAgentCard operation.

> **Golden Rule**
> 
> Treat a failed card fetch as unreachable and never as a refusal. Tell the user the service cannot be reached right now.

---

## 5. Registries in Practice

A registry is useful only while its entries stay accurate.

- **Search by skill:** Map a need such as safari to one or more agents.
- **Store addresses:** Let each agent serve its own card instead of copying cards into the registry.
- **Review first:** Add only agents your team has checked.
- **Clean up:** Fetch cards on a schedule and remove entries that stop answering.
- **Limit access:** A company registry may itself need login.
- **Check signatures:** When a card carries signatures verify them before trusting it. The Agent Identity and Trust lesson covers this.

---

## 6. Discover Agents in Python

This example serves three agent cards at their own addresses. A client finds each one through a registry and its well known path. It then checks a card again with its ETag. Last it handles a safari agent that moves to a new address with a new skill.

### 6.1 The Full Code

The code needs Python 3.10 or newer and `pip install "a2a-sdk[http-server]==1.3.0"`.

```python
import asyncio
import logging

import httpx
from starlette.applications import Starlette

from a2a.client import A2ACardResolver, AgentCardResolutionError
from a2a.server.routes import create_agent_card_routes
from a2a.types import AgentCapabilities, AgentCard, AgentInterface, AgentSkill

logging.disable(logging.CRITICAL)
CARD_PATH = "/.well-known/agent-card.json"


def card_app(base, name, skills):
    card = AgentCard(
        name=name, description=f"{name} agent", version="1.0",
        supported_interfaces=[AgentInterface(url=f"{base}/a2a", protocol_binding="JSONRPC", protocol_version="1.0")],
        capabilities=AgentCapabilities(), default_input_modes=["text/plain"], default_output_modes=["text/plain"],
        skills=[AgentSkill(id=s, name=s, description=s.replace("_", " "), tags=[s.split("_")[-1]]) for s in skills],
    )
    return Starlette(routes=create_agent_card_routes(card, cache_control="public, max-age=3600"))


class Switch:
    def __init__(self, app):
        self.app = app

    async def __call__(self, scope, receive, send):
        await self.app(scope, receive, send)


old_safari = Switch(card_app("http://safari-old.example", "katarniaghat-safari", ["book_safari"]))
REGISTRY = {"safari": "http://safari-old.example", "room": "http://hotel.example", "taxi": "http://taxi.example"}

MOUNTS = {
    "http://safari-old.example": httpx.ASGITransport(app=old_safari),
    "http://safari.example": httpx.ASGITransport(app=card_app("http://safari.example", "katarniaghat-safari",
                                                               ["book_safari", "book_boat_ride"])),
    "http://hotel.example": httpx.ASGITransport(app=card_app("http://hotel.example", "forest-lodge", ["book_room"])),
    "http://taxi.example": httpx.ASGITransport(app=card_app("http://taxi.example", "bahraich-taxi", ["book_taxi"])),
}


async def discover(http, tag):
    base = REGISTRY[tag]
    try:
        card = await A2ACardResolver(http, base).get_agent_card()
    except AgentCardResolutionError:
        return None, base
    return card, base


async def main():
    async with httpx.AsyncClient(mounts=MOUNTS) as http:
        print("discover agents through the registry and their well known cards")
        for tag in REGISTRY:
            card, base = await discover(http, tag)
            print(f"  {tag:<7} {base:<28} {card.name:<20} {[s.id for s in card.skills]}")
        print()
        first = await http.get(f"http://hotel.example{CARD_PATH}")
        again = await http.get(f"http://hotel.example{CARD_PATH}", headers={"If-None-Match": first.headers["etag"]})
        print(f"hotel card fetch    HTTP {first.status_code}  cache-control {first.headers['cache-control']}")
        print(f"same card again     HTTP {again.status_code}  so the cached copy is still good")
        print()
        old_safari.app = Starlette()
        card, base = await discover(http, "safari")
        print("the safari operator moves its agent to a new address")
        print(f"  old address {base}  -> {'card found' if card else 'no card so say the service is unreachable'}")
        REGISTRY["safari"] = "http://safari.example"
        card, base = await discover(http, "safari")
        print(f"  registry updated  -> {base}  skills {[s.id for s in card.skills]}")


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as discovery.py and run `python discovery.py`.

```text
discover agents through the registry and their well known cards
  safari  http://safari-old.example    katarniaghat-safari  ['book_safari']
  room    http://hotel.example         forest-lodge         ['book_room']
  taxi    http://taxi.example          bahraich-taxi        ['book_taxi']

hotel card fetch    HTTP 200  cache-control public, max-age=3600
same card again     HTTP 304  so the cached copy is still good

the safari operator moves its agent to a new address
  old address http://safari-old.example  -> no card so say the service is unreachable
  registry updated  -> http://safari.example  skills ['book_safari', 'book_boat_ride']
```

### 6.3 How the Code Works

1. **card_app.** Serves one agent card with a cache header at its fixed path.
2. **REGISTRY.** Maps a need such as safari to an address.
3. **MOUNTS.** Routes each made up domain to an in-process app through httpx.ASGITransport so the example runs offline with no real servers.
4. **discover.** Reads the card through A2ACardResolver and returns nothing if the fetch fails.
5. **If-None-Match.** Sends the ETag back so the agent can answer 304 when nothing changed.
6. **Switch.** Lets the example shut the old safari address as if the agent had moved.

Look at the last block. The old address gave no card so the client reported the service as unreachable. Once the registry held the new address the fresh card showed the new boat ride skill.

### 6.4 Try These Changes Yourself

1. Add a fourth agent for nature guides and find it through the registry.
2. Change the hotel card between the two fetches and see a 200 instead of 304.
3. Keep each card with the time it was fetched and refresh it after one hour.

---

## 7. Common Mistakes

Discovery mistakes stay hidden until an agent moves or changes.

### 7.1 Mistakes Teams Make

- Writing an agent's address and skills into code.
- Treating a card that will not load as a refusal.
- Keeping cached cards with no expiry.
- Fetching the card again before every single request.
- Adding agents to a registry without review.
- Copying whole cards into the registry where they go stale.

> **Golden Rule**
> 
> Let each agent serve its own card. A registry should point to agents and never hold old copies of them.

---

## 8. Interview Questions

These questions check whether you understand discovery.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Where is an agent card usually served? | At /.well-known/agent-card.json on the agent's domain. |
| What are the three discovery methods? | Well known path and registry and direct configuration. |
| What does an ETag do for a card? | Lets a client check cheaply whether the card changed. |
| What does HTTP 304 mean here? | The card has not changed so keep the cached copy. |
| What is an extended agent card? | A fuller card some agents show only after login. |
| What should a client say when a card will not load? | That the agent is unreachable and never that it refused. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Clients must find an agent and read its card first.
- Cards live at a well known path on each agent's site.
- Registries map needs to addresses.
- Cache cards and check them again with the ETag.
- A failed fetch means unreachable and not no.

### 9.2 What Comes Next

Once a client has a card it must read it well. The next lesson **Agent Capabilities and Metadata** walks through every part of a card.

