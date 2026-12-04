# Introduction to Agent-to-Agent Communication

*AI Engineer › AI Agent Development › Agent-to-Agent Communication (A2A)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-introduction-to-agent-to-agent-communication

The agents in this course so far have worked inside one system. Their tools and memory and model all belonged to one team. Real work often crosses company lines. A caterer's agent may need a tent house agent run by another firm. A bank's agent may need a credit bureau's agent. Neither side will open its code or its tools to the other. **Agent-to-Agent Communication** or A2A is an open protocol that lets such agents work together. Each agent publishes a card that lists its skills. Other agents send it tasks and get results back without seeing how it works inside.

![The caterer's order agent reads an agent card to learn the skills and address of a tent house agent. It then sends that agent a task and gets an artifact back](../images/aad-introduction-to-agent-to-agent-communication/overview.png)

*One agent reads the other's card and then hands it a task.*

This lesson introduces the main pieces of A2A and how a task moves between two agents. It also covers how A2A treats a remote agent as a closed box. A Python example then runs a real A2A agent with the official SDK and sends it a task.

---

## 1. Understanding A2A

These words appear in every lesson of this module.

- **A2A:** An open protocol for agents built by different teams to talk to each other.
- **Client agent:** The agent that needs work done and sends the request.
- **Remote agent:** The agent that receives the request and does the work.
- **Agent card:** A JSON document that describes an agent and its skills and its address.
- **Skill:** One kind of job an agent offers such as booking tents.
- **Task:** A unit of work with an ID and a state that the remote agent tracks.
- **Artifact:** An output the remote agent produces for a task.

> 💡 **Think of It Like This**
> 
> Think of a caterer in Ballia who needs a shamiana for a wedding. He does not walk into the tent house godown and count poles himself. He reads the board outside that lists what they supply. Then he hands over an order slip and gets back a receipt with a booking number.
> 
> How the tent house stacks its poles or trains its workers is none of his business. He only needs the board and the slip and the receipt.
> 
> **The board is the agent card and the order slip is the task. A receipt with a booking number is the artifact.**

---

## 2. A Real Story: Copied by Hand Between Two Chats

Ballia in eastern Uttar Pradesh sits where the Ganga meets the Ghaghara. Wedding season keeps its caterers and tent houses busy for months.

### 2.1 The Setup

A catering firm in Ballia used an order agent to plan each wedding. Its partner tent house had bought a booking agent from a software vendor. Owner Ravindra Singh wanted the two to work together. The vendor would not share its agent's code or tools so developer Pooja Tiwari had no way to connect them.

### 2.2 What Went Wrong

Staff copied each booking from one chat window into the other by hand. During a busy week one person typed 15 February instead of 14 February for a wedding of 600 guests.

The tents arrived a day late. The family's guests sat in the open sun for the first function and the firm paid back part of its fee.

![The order agent writes the booking. Staff copy the text into another chat by hand and the tent house agent gets 15 February. The tents arrive a day late](../images/aad-introduction-to-agent-to-agent-communication/copy-paste.png)

*A person carried the message and the message changed on the way.*

### 2.3 Letting the Agents Talk

The vendor added A2A support to its booking agent.

> 💡 **Step by Step**
> 
> - The vendor's agent published a card with a book tents skill.
> - The order agent read that card to learn the skill and the address.
> - Each booking went across as a task with the date and the guest count.
> - It replied with an artifact holding the booking number.
> - Nobody had to copy text between windows any more.

---

## 3. The Main Pieces

A2A has a small set of building blocks. Each has one clear job.

| Piece | What It Is | Tent House Example |
|---|---|---|
| Agent card | A public description of the agent | Name and skills and address |
| Message | One turn of conversation with parts | Book tents for 600 guests |
| Part | A piece of content such as text or data or a file | The text of the request |
| Task | Work with an ID and a state | Booking work for one wedding |
| Artifact | An output the task produced | Booking TH-311 |

A2A was announced by Google in April 2025 and handed to the Linux Foundation a few months later so that no single company owns it. Many agent platforms and frameworks now support it. A remote agent usually serves its card at a fixed address on its own domain which is /.well-known/agent-card.json. Later lessons cover each of these pieces in depth.

---

## 4. How a Task Moves

The flow is the same whatever the remote agent does.

![A message from the client creates a task with an ID. The task moves to working and produces an artifact with the result. It then ends as completed](../images/aad-introduction-to-agent-to-agent-communication/pieces.png)

*A message starts the task and an artifact carries the result.*

- **Discover:** The client agent reads the card of the agent it needs.
- **Send:** It sends a message that asks for work.
- **Track:** The remote agent creates a task and moves it through states such as working.
- **Receive:** The result comes back as one or more artifacts and the task ends.
- **Quick answers:** For a simple question the remote agent may reply with a plain message and create no task at all. A client must handle both kinds of reply.

> **Golden Rule**
> 
> Treat a remote agent as a closed box. Rely only on its card and its replies and never on how it works inside.

---

## 5. What A2A Is Not

New learners often mix A2A up with ideas from earlier modules.

- **Not MCP:** MCP connects an agent to tools and data. A2A connects an agent to another agent. **MCP vs A2A** compares them.
- **Not shared memory:** The two agents keep their own memory and tools.
- **Not a framework:** Agents built with any framework from **Agent Frameworks** can speak A2A.
- **Not safe by itself:** Login and trust between agents still need care and later lessons cover both.

---

## 6. Send a Task in Python

This example uses the official A2A Python SDK. It builds a booking agent for the tent house with a card and one skill. A client then reads the card and sends a task. The agent's web app runs inside the same program so no port or API key is needed.

### 6.1 The Full Code

The code needs Python 3.10 or newer and the SDK from `pip install "a2a-sdk[http-server]==1.3.0"`. It follows version 1.0 of the A2A specification.

```python
import asyncio
import logging
import math
import re

import httpx
from starlette.applications import Starlette

from a2a.client import A2ACardResolver, ClientConfig, ClientFactory
from a2a.helpers import get_artifact_text, new_task_from_user_message, new_text_message, new_text_part
from a2a.server.agent_execution import AgentExecutor
from a2a.server.request_handlers import DefaultRequestHandlerV2
from a2a.server.routes import create_agent_card_routes, create_jsonrpc_routes
from a2a.server.tasks import InMemoryTaskStore, TaskUpdater
from a2a.types import AgentCapabilities, AgentCard, AgentInterface, AgentSkill, Role, SendMessageRequest, TaskState

logging.disable(logging.CRITICAL)
URL = "http://shamiana.example"

card = AgentCard(
    name="shamiana-booking",
    description="Books tents and seating for weddings in Ballia district.",
    version="1.0",
    supported_interfaces=[AgentInterface(url=f"{URL}/a2a", protocol_binding="JSONRPC", protocol_version="1.0")],
    capabilities=AgentCapabilities(streaming=True),
    default_input_modes=["text/plain"],
    default_output_modes=["text/plain"],
    skills=[AgentSkill(id="book_tents", name="Book tents", description="Book tents and seating for an event",
                       tags=["tents", "wedding"], examples=["Book tents for 600 guests on 14 February"])],
)


class TentAgent(AgentExecutor):
    async def execute(self, context, event_queue):
        task = context.current_task or new_task_from_user_message(context.message)
        await event_queue.enqueue_event(task)
        updater = TaskUpdater(event_queue, task.id, task.context_id)
        await updater.start_work()
        text = context.get_user_input()
        guests = int(re.search(r"(\d+) guests", text).group(1))
        date = re.search(r"on (.+)$", text).group(1)
        tents = math.ceil(guests / 50)
        booking = f"TH-311 for {guests} guests on {date} with {tents} tents"
        await updater.add_artifact([new_text_part(booking)], name="booking")
        await updater.complete()

    async def cancel(self, context, event_queue):
        pass


handler = DefaultRequestHandlerV2(agent_executor=TentAgent(), task_store=InMemoryTaskStore(), agent_card=card)
app = Starlette(routes=create_agent_card_routes(card) + create_jsonrpc_routes(handler, "/a2a"))


async def main():
    async with httpx.AsyncClient(transport=httpx.ASGITransport(app=app), base_url=URL) as http:
        remote = await A2ACardResolver(http, URL).get_agent_card()
        print("remote agent card")
        print(f"  name     {remote.name}")
        for skill in remote.skills:
            print(f"  skill    {skill.id}  {skill.description}")
        print(f"  streams  {remote.capabilities.streaming}")
        print()
        client = ClientFactory(ClientConfig(httpx_client=http, streaming=False)).create(remote)
        request = "Book tents for 600 guests on 14 February"
        print(f"sent: {request}")
        message = new_text_message(request, role=Role.ROLE_USER)
        async for reply in client.send_message(SendMessageRequest(message=message)):
            task = reply.task
            print(f"  task state  {TaskState.Name(task.status.state)}")
            for artifact in task.artifacts:
                print(f"  artifact    {artifact.name}: {get_artifact_text(artifact)}")


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as tent_agent.py and run `python tent_agent.py`.

```text
remote agent card
  name     shamiana-booking
  skill    book_tents  Book tents and seating for an event
  streams  True

sent: Book tents for 600 guests on 14 February
  task state  TASK_STATE_COMPLETED
  artifact    booking: TH-311 for 600 guests on 14 February with 12 tents
```

### 6.3 How the Code Works

1. **AgentCard.** Describes the agent with its name and skills and the address of its endpoint.
2. **TentAgent.** The logic of the agent that does the work. Its execute method creates a task and adds an artifact and then completes the task.
3. **TaskUpdater.** A helper that moves the task through its states.
4. **create_agent_card_routes and create_jsonrpc_routes.** Serve the card and the A2A endpoint as a web app.
5. **A2ACardResolver.** Fetches the card from /.well-known/agent-card.json the way a client agent would.
6. **ClientFactory.** Builds a client from the card and sends the message.

Look at the first block of output. The client learned the skill and its description only by reading the card. The second block shows the finished task with its booking artifact. In production the client would use the agent's real web address instead of the in process transport.

### 6.4 Try These Changes Yourself

1. Add a second skill for chairs and see it appear in the card.
2. Change the guests per tent and notice the client code stays the same.
3. Print the task ID and the context ID from the reply.

---

## 7. Common Mistakes

These mistakes come from treating a remote agent like a local function.

### 7.1 Mistakes Teams Make

- Copying results between agents by hand.
- Expecting to see the tools or prompts of an agent run by another firm.
- Writing the remote agent's skills into the client instead of reading the card.
- Using A2A to reach a simple database lookup.
- Trusting a remote agent just because it speaks A2A.
- Reading only the first reply and ignoring the task state.

> **Golden Rule**
> 
> Read the card before you send a task. Skills and addresses change and the card is where they are kept.

---

## 8. Interview Questions

These questions check whether you understand the basics.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is A2A? | An open protocol for agents from different teams to work together. |
| What is an agent card? | A JSON document listing an agent's skills and address. |
| What is a task? | A unit of work with an ID and a state. |
| What is an artifact? | An output the remote agent produces for a task. |
| Can a client see a remote agent's tools? | No. The remote agent stays a closed box. |
| How does A2A differ from MCP? | MCP reaches tools and data while A2A reaches other agents. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- A2A lets agents built by different teams work together.
- An agent card says what an agent can do and where to reach it.
- Work moves as tasks with IDs and states.
- Results come back as artifacts.
- The insides of a remote agent stay hidden from the client.

### 9.2 What Comes Next

You have seen what A2A is. The next lesson **Why Agents Need Interoperability** looks at the problem it was created to solve.

