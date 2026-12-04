# Agent Capabilities and Metadata

*AI Engineer › AI Agent Development › Agent-to-Agent Communication (A2A)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-agent-capabilities-and-metadata

Before a client sends any work it knows only one thing about the remote agent. That thing is its card. The card says who the agent is and where to reach it. It lists optional extras like streaming. It says which kinds of content the agent accepts and returns. It lists each skill with examples. **Agent capabilities and metadata** are these fields. A client that skims them sends work the agent cannot handle. An agent that fills them carelessly invites that mistake.

![An agent card holds who the agent is with name and version and provider. It says where to reach it through interfaces. It lists extras such as streaming and push. It gives content types as input and output modes. It lists jobs as skills with examples](../images/aad-agent-capabilities-and-metadata/overview.png)

*Everything a client may rely on sits in the card.*

This lesson walks through each part of a card and how clients should use it. It also covers how to write a card that others can trust. A Python example then reads a full card and checks content types before sending a photo.

---

## 1. Understanding Card Fields

These words name the parts of a card.

- **Provider:** The organisation that runs the agent and its web address.
- **Capabilities:** Optional protocol features such as streaming and push notifications.
- **Media type:** A label for a kind of content such as text/plain or image/jpeg.
- **Input modes:** The media types an agent or skill accepts.
- **Output modes:** The media types an agent or skill returns.
- **Skill examples:** Sample requests that show how to ask for a skill.
- **Required fields:** Fields the specification expects in every card such as the default modes.

> 💡 **Think of It Like This**
> 
> Think of a courier counter in Sitapur. A board at the front says documents and parcels up to 20 kg. It says no liquids and express delivery available. It also says payment by UPI only.
> 
> A customer who reads the board packs the right way and pays the right way. One who ignores it is turned back at the counter or worse. The parcel may be taken and then quietly left aside.
> 
> **The board is the agent card and parcels up to 20 kg is a skill. No liquids is an input mode and express delivery is a capability.**

---

## 2. A Real Story: Photos the Agent Never Looked At

Sitapur in Uttar Pradesh is known across the state for eye care. Patients travel from nearby districts for eye checks and surgery.

### 2.1 The Setup

A group of diabetes clinics around Sitapur sent retina photos to a retina clinic's screening agent. Owner Dr Alok Bajpai wanted every diabetic patient screened once a year. Developer Neha Awasthi built the referral agent. It sent photos as PNG files straight from the camera.

### 2.2 What Went Wrong

The screening skill's card listed JPEG photos and text as its inputs. The referral agent never read those fields. The screening agent skipped the PNG part and judged only the text notes. Those notes said the patient had no complaints.

For two weeks 14 patients with early eye disease were marked routine. A doctor noticed during a weekly review and called them all back.

![A camera saved PNG photos. The card asked for JPEG and text. So the agent ignored the photo part and 14 patients were marked routine](../images/aad-agent-capabilities-and-metadata/ignored-photo.png)

*The card said what it needed. Nobody read it.*

### 2.3 Reading the Card

Both sides changed how they used the card.

> 💡 **Step by Step**
> 
> - The referral agent read each skill's input modes before sending.
> - Photos were converted to JPEG whenever the card asked for it.
> - Input mode checks were turned on by the retina clinic so a wrong type came back as an error.
> - The client used plain requests because the card said streaming was off.
> - The card gained a documentation link and a provider name for staff to check.

---

## 3. Parts of a Card

Each field answers one question a client will have.

| Field | What It Says | Example |
|---|---|---|
| Name and description | Who the agent is | retina-screening |
| Version | Which release of the agent | 2.1 |
| Provider | The organisation behind it | Sitapur Retina Clinic |
| Supported interfaces | Where and how to connect | JSON-RPC at /a2a |
| Capabilities | Optional protocol features | Streaming off |
| Default modes | Content types for every skill | text/plain |
| Skills | Jobs with their own modes and examples | screen_retina |
| Security schemes | How a client must log in | Covered in a later lesson |

---

## 4. Capabilities and Modes

Two parts of the card cause most problems when ignored.

![Read the accepted modes from the card. If the photo type is listed send it. If not convert it or stop](../images/aad-agent-capabilities-and-metadata/mode-check.png)

*Check the content type before it leaves the client.*

- **Streaming:** Open a stream only when the card turns streaming on.
- **Push notifications:** Register a callback address only when the card allows it.
- **Extended card:** A true flag means a fuller card exists for logged in clients.
- **Skill modes:** A skill's own input modes replace the defaults for that skill. So one skill can accept types that the defaults do not list.
- **Server checks:** The Python SDK refuses unlisted media types only when validate_input_modes is turned on.

> **Golden Rule**
> 
> Match your content to the card before you send it. An agent may quietly skip a part it cannot read.

---

## 5. Writing a Good Card

Agent builders decide how useful their card will be.

- **Describe skills for agents:** Say what each skill does and what it needs.
- **Give examples:** Show real requests that work.
- **State modes honestly:** List only the types the agent truly handles.
- **Change the version:** Raise it whenever skills or modes change.
- **Fill required fields:** The Python SDK logs a warning when fields such as the default modes are missing.
- **Name the provider:** People need to know whom to contact.

---

## 6. Read a Card in Python

This example builds a retina screening agent with a full card. A client prints the card and works out which media types are accepted. It then sends a PNG photo and a JPEG photo and shows how each is handled.

### 6.1 The Full Code

The code needs Python 3.10 or newer and `pip install "a2a-sdk[http-server]==1.3.0"`. The photo bytes are a stand in so no real image is needed.

```python
import asyncio
import logging

import httpx
from starlette.applications import Starlette

from a2a.client import A2ACardResolver, ClientConfig, ClientFactory
from a2a.helpers import get_artifact_text, new_message, new_raw_part, new_task_from_user_message, new_text_part
from a2a.server.agent_execution import AgentExecutor
from a2a.server.request_handlers import DefaultRequestHandlerV2
from a2a.server.routes import create_agent_card_routes, create_jsonrpc_routes
from a2a.server.tasks import InMemoryTaskStore, TaskUpdater
from a2a.types import (AgentCapabilities, AgentCard, AgentInterface, AgentProvider, AgentSkill, Role,
                       ContentTypeNotSupportedError, SendMessageRequest)

logging.disable(logging.CRITICAL)
URL = "http://eye-hospital.example"

card = AgentCard(
    name="retina-screening",
    description="Screens retina photos for diabetic eye disease and says whether to refer.",
    version="2.1",
    provider=AgentProvider(organization="Sitapur Retina Clinic", url="https://eye-hospital.example"),
    documentation_url="https://eye-hospital.example/docs/screening",
    supported_interfaces=[AgentInterface(url=f"{URL}/a2a", protocol_binding="JSONRPC", protocol_version="1.0")],
    capabilities=AgentCapabilities(streaming=False, push_notifications=False),
    default_input_modes=["text/plain"],
    default_output_modes=["text/plain"],
    skills=[AgentSkill(id="screen_retina", name="Screen a retina photo",
                       description="Checks one retina photo and returns refer or routine",
                       tags=["eye", "screening"], examples=["Screen this photo for patient P-18"],
                       input_modes=["image/jpeg", "text/plain"], output_modes=["text/plain"])],
)


class Screener(AgentExecutor):
    async def execute(self, context, event_queue):
        task = new_task_from_user_message(context.message)
        await event_queue.enqueue_event(task)
        updater = TaskUpdater(event_queue, task.id, task.context_id)
        photo = next(p for p in context.message.parts if p.media_type == "image/jpeg")
        verdict = f"refer to a retina doctor after reading {photo.filename} of {len(photo.raw)} bytes"
        await updater.add_artifact([new_text_part(verdict)], name="screening")
        await updater.complete()

    async def cancel(self, context, event_queue):
        pass


handler = DefaultRequestHandlerV2(agent_executor=Screener(), task_store=InMemoryTaskStore(), agent_card=card,
                                  validate_input_modes=True)
app = Starlette(routes=create_agent_card_routes(card) + create_jsonrpc_routes(handler, "/a2a"))


async def send(client, media_type, name):
    parts = [new_text_part("Screen this photo for patient P-18"),
             new_raw_part(b"\xff\xd8" + b"\x00" * 4094, media_type=media_type, filename=name)]
    request = SendMessageRequest(message=new_message(parts, role=Role.ROLE_USER))
    try:
        async for reply in client.send_message(request):
            return get_artifact_text(reply.task.artifacts[0])
    except ContentTypeNotSupportedError as error:
        return f"refused: {error}"


async def main():
    async with httpx.AsyncClient(transport=httpx.ASGITransport(app=app), base_url=URL) as http:
        got = await A2ACardResolver(http, URL).get_agent_card()
        print(f"{got.name} version {got.version} by {got.provider.organization}")
        print(f"  streaming {got.capabilities.streaming}  push notifications {got.capabilities.push_notifications}")
        print(f"  default input {list(got.default_input_modes)}  default output {list(got.default_output_modes)}")
        for skill in got.skills:
            print(f"  skill {skill.id}  takes {list(skill.input_modes)}  gives {list(skill.output_modes)}")
        accepted = set(got.default_input_modes)
        for skill in got.skills:
            accepted.update(skill.input_modes)
        print()
        client = ClientFactory(ClientConfig(httpx_client=http, streaming=got.capabilities.streaming)).create(got)
        print(f"client check  image/png accepted? {'image/png' in accepted}")
        print(f"send PNG anyway  -> {await send(client, 'image/png', 'p18-left.png')}")
        print(f"send JPEG        -> {await send(client, 'image/jpeg', 'p18-left.jpg')}")


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as retina_card.py and run `python retina_card.py`.

```text
retina-screening version 2.1 by Sitapur Retina Clinic
  streaming False  push notifications False
  default input ['text/plain']  default output ['text/plain']
  skill screen_retina  takes ['image/jpeg', 'text/plain']  gives ['text/plain']

client check  image/png accepted? False
send PNG anyway  -> refused: Media type image/png is not supported. Supported input modes: image/jpeg, text/plain
send JPEG        -> refer to a retina doctor after reading p18-left.jpg of 4096 bytes
```

### 6.3 How the Code Works

1. **AgentProvider and documentation_url.** Tell people who runs the agent and where to read about it.
2. **capabilities.** Says streaming and push notifications are both off.
3. **input_modes on the skill.** Replaces the text only default for this skill with image/jpeg and text/plain.
4. **validate_input_modes.** Makes the server refuse any part with an unlisted media type.
5. **accepted.** The client joins the default modes and every skill's modes. This is the same agent wide set that the server checks. A careful client also checks the modes of the one skill it means to use.
6. **new_raw_part.** Sends file bytes with a media type and a file name.

Look at the last three lines. The client's own check already showed that PNG was not accepted. When it sent one anyway the server refused it with a clear message. The JPEG photo was read and screened.

### 6.4 Try These Changes Yourself

1. Turn off validate_input_modes and send the PNG again to see a different failure.
2. Set streaming to true and let the client open a stream.
3. Add a second skill that takes application/json lab reports.

---

## 7. Common Mistakes

These mistakes come from skimming the card or filling it in carelessly.

### 7.1 Mistakes Teams Make

- Ignoring the input and output modes.
- Opening a stream when the card says streaming is off.
- Listing media types the agent cannot really handle.
- Leaving the version unchanged after skills change.
- Writing skill descriptions only a person could follow.
- Leaving input mode checks turned off on the server.

> **Golden Rule**
> 
> Raise the card version whenever a skill or a mode changes. Clients use it to notice that something is different.

---

## 8. Interview Questions

These questions check whether you can read and write a card.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does the capabilities field hold? | Flags for optional extras like streaming and push. |
| What are input modes? | Content types that an agent or skill will take in. |
| Can a skill accept other types than the default? | Yes. Its own modes replace the default for that skill. |
| What does validate_input_modes do? | Makes the server refuse parts with unlisted media types. |
| Why name the provider? | So people know who runs the agent and whom to contact. |
| When should the card version change? | Whenever skills or modes change. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- The card is all a client knows before sending work.
- Capabilities say which optional features exist.
- Modes say which content types go in and come out.
- Skills carry their own modes and examples.
- Honest and complete cards prevent silent failures.

### 9.2 What Comes Next

With a card in hand a client can hand over work. The next lesson **Task Delegation Between Agents** shows how to split a job across agents.

