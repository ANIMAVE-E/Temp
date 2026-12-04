# Sending and Receiving Task Results

*AI Engineer › AI Agent Development › Agent-to-Agent Communication (A2A)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-sending-and-receiving-task-results

A finished task is only useful when its result reaches the client in a form the client can use. A2A keeps two things apart. **Messages** carry turns of talk such as a question or the reason for a failure. **Artifacts** carry what the task produced. Each holds one or more parts. Text parts are for people. A data part holds structured fields for programs. File parts hold bytes or a link. Choosing the right part decides whether the client reads the result or guesses at it.

![A finished task holds a costing artifact with a data part of fields for programs and a text part with a summary for people. It also holds a sample photo artifact with a URL part that links to the image](../images/aad-sending-and-receiving-task-results/overview.png)

*One task and two artifacts. Each part suits a different reader.*

This lesson covers messages and artifacts and the kinds of parts. It also covers how a client asks for the formats it can handle. A Python example then returns a costing as data and text and shows why the data part wins.

---

## 1. Understanding Results

These words describe how results travel.

- **Artifact:** An output of a task with an ID and a name and one or more parts.
- **Message:** One turn of talk such as a question or a status reason.
- **Part:** One piece of content inside a message or an artifact.
- **Text part:** Plain words meant for people.
- **Data part:** Structured JSON fields meant for programs.
- **File part:** File bytes or a link to a file along with its media type. In version 1.0 this is simply a part that holds raw bytes or a URL. Older 0.x versions had a separate FilePart type.
- **Accepted output modes:** The media types a client says it can use.

> 💡 **Think of It Like This**
> 
> Think of a bank valuer in Budaun who checks a plot before a home loan. His report has a one page summary in plain words. It has a table with the area and the rate and the final value. It also has photos of the plot.
> 
> A loan officer who reads only the summary and picks the first number may pick last year's value. The table leaves no doubt. A phone call to say the report is ready is not the report itself.
> 
> **The whole report is an artifact and the table is a data part. Its summary is a text part and the phone call is a message.**

---

## 2. A Real Story: The First Number in the Paragraph

Budaun in Uttar Pradesh has many families who do zari zardozi embroidery by hand. Export houses send them work for dupattas and bridal wear.

### 2.1 The Setup

A zardozi unit in Budaun gave costings through its A2A agent. A garment exporter's agent asked it for prices before quoting buyers abroad. Unit owner Shahid Ali wanted replies to read well. So the costing came back as one friendly paragraph. Developer Ritika Saxena at the exporter read the price from the text with a pattern that took the first rupee amount.

### 2.2 What Went Wrong

A buyer chose gold thread for 400 dupattas. The paragraph first gave the silver rate of Rs 1,250 and then the gold rate of Rs 1,480. Ritika's agent picked Rs 1,250.

The exporter quoted the buyer on that rate and had to honour it. That gap of Rs 230 a piece cost Rs 92,000 on the order.

![The reply came as one paragraph of text. The client took the first rupee amount so the silver rate was used for a gold order and the exporter was Rs 92,000 short](../images/aad-sending-and-receiving-task-results/first-number.png)

*A pattern over prose is a guess.*

### 2.3 Shaping the Result

Both sides agreed on a clear shape for costings.

> 💡 **Step by Step**
> 
> - The costing artifact gained a data part with thread and rate and pieces and total.
> - The friendly paragraph stayed as a text part for staff to read.
> - Sample photos went in a separate artifact as links.
> - The exporter's agent read only the data part for prices.
> - Clients that could not show images said so and got no photo artifact.

---

## 3. Messages and Artifacts

Both hold parts but they play different roles.

| Aspect | Message | Artifact |
|---|---|---|
| Purpose | A turn of talk or a status reason | An output of the task |
| Where it sits | In the history or the status | In the task's artifacts |
| Example | Which size do you need? | Costing for 400 dupattas |
| How many | Many over a task | Zero or more per task |
| Identified by | A message ID | An artifact ID and a name |

A quick answer with no work to track can come back as a plain message with no task at all. Anything the client will keep or act on belongs in an artifact.

---

## 4. Kinds of Parts

Version 1.0 has one part type that holds one kind of content at a time.

| Part Holds | Good For | Python Helper |
|---|---|---|
| Text | Summaries and replies for people | new_text_part |
| Data | Fields a program will act on | new_data_part |
| Raw bytes | Small files sent inline | new_raw_part |
| URL | Large files kept elsewhere | new_url_part |

- **Media type:** Label each part so the client knows what it holds.
- **File names:** Give file parts a name the client can save.
- **Numbers in data parts:** In version 1.0 a data part travels as a protobuf Struct and Struct stores every number as a double. So the Python SDK gives 400 back as 400.0. Turn whole numbers back into integers on the client and never use floats for money sums that must be exact.

> **Golden Rule**
> 
> Return a data part for anything a program will act on. Text is for people and reading numbers out of it is a guess.

---

## 5. Asking for the Right Formats

A client can say up front which media types it can use.

![The client lists the types it accepts. If image/jpeg is in the list the agent sends the costing and the photo. If not it sends the costing only](../images/aad-sending-and-receiving-task-results/accepted-modes.png)

*The agent shapes its output to what the client can use.*

- **accepted_output_modes:** Set in the send message configuration by the client.
- **Read on the server:** The agent finds the list in context.configuration.
- **Card output modes:** Tell the client what the agent can produce before it asks.
- **Clear names:** Name artifacts so a client can pick the one it needs.
- **Links for big files:** A URL part keeps the reply small.

---

## 6. Shape Results in Python

This example builds a zardozi costing agent. It returns a costing artifact with a data part and a text part. It adds a photo artifact only when the client accepts images. The client compares the first number in the text with the data part.

### 6.1 The Full Code

The code needs Python 3.10 or newer and `pip install "a2a-sdk[http-server]==1.3.0"`.

```python
import asyncio
import logging
import re

import httpx
from starlette.applications import Starlette

from a2a.client import ClientConfig, ClientFactory
from a2a.helpers import (get_data_parts, get_text_parts, get_url_parts, new_data_part, new_task_from_user_message,
                         new_text_message, new_text_part, new_url_part)
from a2a.server.agent_execution import AgentExecutor
from a2a.server.request_handlers import DefaultRequestHandlerV2
from a2a.server.routes import create_agent_card_routes, create_jsonrpc_routes
from a2a.server.tasks import InMemoryTaskStore, TaskUpdater
from a2a.types import (AgentCapabilities, AgentCard, AgentInterface, AgentSkill, Role, SendMessageConfiguration,
                       SendMessageRequest)

logging.disable(logging.CRITICAL)
URL = "http://zardozi.example"
PROSE = ("The cost comes to about Rs 1,250 a piece for 400 pieces in silver thread. "
         "With the gold thread you chose it is Rs 1,480 a piece.")

card = AgentCard(
    name="budaun-zardozi", description="Costs zari zardozi embroidery jobs.", version="1.0",
    supported_interfaces=[AgentInterface(url=f"{URL}/a2a", protocol_binding="JSONRPC", protocol_version="1.0")],
    capabilities=AgentCapabilities(), default_input_modes=["text/plain"],
    default_output_modes=["application/json", "text/plain", "image/jpeg"],
    skills=[AgentSkill(id="cost_job", name="Cost a job", description="Costing for an embroidery job",
                       tags=["zardozi"])],
)


class ZardoziAgent(AgentExecutor):
    async def execute(self, context, event_queue):
        task = new_task_from_user_message(context.message)
        await event_queue.enqueue_event(task)
        updater = TaskUpdater(event_queue, task.id, task.context_id)
        costing = {"thread": "gold", "rate_per_piece": 1480, "pieces": 400, "total": 1480 * 400}
        await updater.add_artifact([new_data_part(costing), new_text_part(PROSE)], name="costing")
        accepted = context.configuration.accepted_output_modes
        if not accepted or "image/jpeg" in accepted:
            photo = new_url_part("https://zardozi.example/samples/peacock-motif.jpg", media_type="image/jpeg",
                                 filename="peacock-motif.jpg")
            await updater.add_artifact([photo], name="sample-photo")
        await updater.complete()

    async def cancel(self, context, event_queue):
        pass


handler = DefaultRequestHandlerV2(agent_executor=ZardoziAgent(), task_store=InMemoryTaskStore(), agent_card=card)
app = Starlette(routes=create_agent_card_routes(card) + create_jsonrpc_routes(handler, "/a2a"))


def whole_numbers(data):
    return {k: int(v) if isinstance(v, float) and v.is_integer() else v for k, v in data.items()}


async def ask(client, accepts):
    request = SendMessageRequest(
        message=new_text_message("Cost 400 dupattas with the peacock motif in gold thread", role=Role.ROLE_USER),
        configuration=SendMessageConfiguration(accepted_output_modes=accepts))
    async for reply in client.send_message(request):
        return reply.task


async def main():
    async with httpx.AsyncClient(transport=httpx.ASGITransport(app=app), base_url=URL) as http:
        client = ClientFactory(ClientConfig(httpx_client=http, streaming=False)).create(card)
        task = await ask(client, ["application/json", "text/plain", "image/jpeg"])
        costing = task.artifacts[0]
        text = get_text_parts(costing.parts)[0]
        raw = dict(sorted(get_data_parts(costing.parts)[0].items()))
        first_number = re.search(r"Rs ([\d,]+)", text).group(1)
        print(f"artifacts: {[a.name for a in task.artifacts]}")
        print(f"first rupee amount in the text  Rs {first_number}")
        print(f"data part as received           {raw}")
        print(f"data part as whole numbers      {whole_numbers(raw)}")
        print(f"sample photo link               {get_url_parts(task.artifacts[1].parts)[0]}")
        print()
        task = await ask(client, ["application/json", "text/plain"])
        print(f"client that takes no images gets: {[a.name for a in task.artifacts]}")


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as zardozi_results.py and run `python zardozi_results.py`.

```text
artifacts: ['costing', 'sample-photo']
first rupee amount in the text  Rs 1,250
data part as received           {'pieces': 400.0, 'rate_per_piece': 1480.0, 'thread': 'gold', 'total': 592000.0}
data part as whole numbers      {'pieces': 400, 'rate_per_piece': 1480, 'thread': 'gold', 'total': 592000}
sample photo link               https://zardozi.example/samples/peacock-motif.jpg

client that takes no images gets: ['costing']
```

### 6.3 How the Code Works

1. **new_data_part and new_text_part.** Put fields and a summary in one costing artifact.
2. **new_url_part.** Sends the sample photo as a link with its media type.
3. **accepted_output_modes.** The client lists what it can use and the agent reads it from context.configuration.
4. **get_data_parts and get_text_parts and get_url_parts.** Pull each kind of part out of an artifact.
5. **whole_numbers.** Turns floats such as 400.0 back into integers.

Look at the second line. The first amount in the text was Rs 1,250 for silver thread. Its data part gave the gold rate of 1,480 with no doubt. The last line shows a client that takes no images receiving only the costing.

### 6.4 Try These Changes Yourself

1. Add a second data field for the delivery date and read it on the client.
2. Send a small PDF as a raw part and print its size on the client.
3. Ask with an empty accepted list and see which artifacts arrive.

---

## 7. Common Mistakes

These mistakes make clients guess at results.

### 7.1 Mistakes Teams Make

- Pulling numbers out of a paragraph of text.
- Putting the result in a status message instead of an artifact.
- Sending large files as raw bytes when a link would do the job.
- Ignoring the list of formats the client sent.
- Giving artifacts vague names such as result.
- Forgetting that data part numbers come back as floats.

> **Golden Rule**
> 
> Put every result the client will keep in an artifact. Messages are for talk and are easy to lose.

---

## 8. Interview Questions

These questions check whether you can shape results well.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is an artifact? | An output of a task with an ID and a name and parts. |
| How is a message different? | It carries talk such as a question or a reason. |
| Which part should hold a price? | A data part with named fields. |
| How do you send a large file? | As a URL part with its media type. |
| How does a client ask for certain formats? | With accepted output modes in the send configuration. |
| What happens to numbers in data parts in Python? | They come back as floats. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Messages carry talk and artifacts carry results.
- Parts hold text or data or bytes or links.
- Programs should read data parts and never prose.
- Clients list the media types they accept.
- Turn whole numbers from data parts back into integers.

### 9.2 What Comes Next

Some results take minutes or hours. The next lesson **Streaming and Long-Running Tasks** shows how to send progress while the work goes on.

