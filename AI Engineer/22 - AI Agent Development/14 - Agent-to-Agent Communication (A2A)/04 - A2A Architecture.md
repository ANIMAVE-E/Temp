# A2A Architecture

*AI Engineer › AI Agent Development › Agent-to-Agent Communication (A2A)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-a2a-architecture

A2A is built in three layers. The **data model** lists the objects that agents exchange such as the agent card and the task and the artifact. The **operations** define what a client may ask for such as sending a message or getting a task. The **bindings** define how those requests travel. Version 1.0 of the specification offers three bindings. They are JSON-RPC over HTTP and gRPC and plain HTTP with JSON. The objects stay the same whichever binding carries them. Knowing this split helps you read the wire and avoid clients that speak an old version.

![The data model holds the card and the task and the message and the artifact. Operations such as send and get and cancel and subscribe act on them. Bindings carry the operations over the wire](../images/aad-a2a-architecture/overview.png)

*Objects at the top. What you can ask in the middle. How it travels at the bottom.*

This lesson covers the three layers and the names of each operation. It also covers versions and error codes. A Python example then serves one agent over two bindings and sends raw requests to it.

---

## 1. Understanding the Layers

These words describe how A2A is put together.

- **Data model:** The shared objects and their fields written once as a protobuf file.
- **Operation:** One request a client can make of an agent such as getting a task.
- **Protocol binding:** A concrete way to carry operations such as JSON-RPC.
- **Agent interface:** An entry in the card with an address and a binding and a version.
- **Context ID:** An ID that groups the tasks of one conversation.
- **Version header:** A header named A2A-Version on each request.

> 💡 **Think of It Like This**
> 
> Think of the parcel office at Basti railway station. Every parcel gets the same printed label with sender and receiver and weight. At the counter you can book a parcel or track it or cancel it.
> 
> A parcel may travel by a passenger train or a goods train or by road. The label does not change with the route.
> 
> **The label is the data model and the counter services are the operations. Each route is a binding.**

---

## 2. A Real Story: The Same Order Sent Six Times

The area around Basti in Uttar Pradesh grows Kala Namak rice. Its scent and short grain fetch a good price in cities and abroad.

### 2.1 The Setup

A rice exporter in Basti used a buying agent to get quotes from a mill. The mill ran an A2A agent on version 1.0 of the specification. Owner Rakesh Gupta wanted quotes without phone calls. Developer Priyanka Srivastava wrote the client by hand from a blog example made for an older version.

### 2.2 What Went Wrong

Her client waited for a state called completed. The mill's agent replied with TASK_STATE_COMPLETED. The client never saw the word it expected so it assumed the quote was still running. After a wait it sent the request again.

The mill received one order request six times and held 120 quintals instead of 20 for a week. Another buyer was turned away in that time.

![A client copied from an old example waits for the word completed. The server sends TASK_STATE_COMPLETED so the client resends and the same order goes out six times](../images/aad-a2a-architecture/old-client.png)

*The server answered correctly. The client spoke an older version.*

### 2.3 Following the Layers

Priyanka rebuilt the client around the three layers.

> 💡 **Step by Step**
> 
> - She replaced the hand written calls with the official SDK.
> - The client read the card and picked an interface whose version it supported.
> - Every request carried the A2A-Version header.
> - States were compared with the names from the data model.
> - A finished state ended the wait at once.

---

## 3. The Three Layers

Each layer has one job and can change without the others.

| Layer | Job | Examples |
|---|---|---|
| Data model | Defines the objects and their fields | AgentCard and Task and Message and Part and Artifact |
| Operations | Defines what a client can ask for | Send a message and get a task and cancel a task |
| Bindings | Defines how requests travel | JSON-RPC and gRPC and HTTP+JSON |

The data model is written once and every binding carries the same objects. An agent may serve one binding or several. Its card lists each one with an address.

---

## 4. Operations and Their Names

Each operation has a method name in JSON-RPC and a path in the HTTP+JSON binding.

| Operation | JSON-RPC Method | HTTP+JSON Path |
|---|---|---|
| Send a message | SendMessage | POST /message:send |
| Send and stream updates | SendStreamingMessage | POST /message:stream |
| Get one task | GetTask | GET /tasks/{id} |
| List tasks | ListTasks | GET /tasks |
| Cancel a task | CancelTask | POST /tasks/{id}:cancel |
| Follow a running task | SubscribeToTask | POST /tasks/{id}:subscribe |

There are also operations for push notification settings and for an extended agent card. Later lessons cover both.

---

## 5. Versions and Errors

Both sides must agree on a version before the objects mean the same thing.

![First the client reads the agent card. Next it picks an interface and its version. Then it sends the request with the version header. The server runs the operation and replies in the same data model](../images/aad-a2a-architecture/request-path.png)

*The version is chosen from the card and sent with every request.*

- **Version in the card:** Each interface states the protocol version it speaks.
- **Version header:** Each request carries A2A-Version so the server knows what to expect.
- **Older clients:** The Python SDK can also accept version 0.3 requests on the same endpoint when you turn that on.
- **Standard errors:** JSON-RPC codes such as -32601 mean an unknown method.
- **A2A errors:** Codes such as -32001 mean the task was not found.
- **States are names:** Version 1.0 sends TASK_STATE_COMPLETED and never a short word.

> **Golden Rule**
> 
> Build clients from the official SDK or the current specification. A client copied from an old example speaks an old version.

---

## 6. Read the Raw Messages in Python

This example serves one agent over JSON-RPC and over HTTP+JSON at the same time. It then sends raw requests by hand so you can see each layer at work.

### 6.1 The Full Code

The code needs Python 3.10 or newer and `pip install "a2a-sdk[http-server]==1.3.0"`.

```python
import asyncio
import logging

import httpx
from starlette.applications import Starlette

from a2a.helpers import new_task_from_user_message, new_text_part
from a2a.server.agent_execution import AgentExecutor
from a2a.server.request_handlers import DefaultRequestHandlerV2
from a2a.server.routes import create_agent_card_routes, create_jsonrpc_routes, create_rest_routes
from a2a.server.tasks import InMemoryTaskStore, TaskUpdater
from a2a.types import AgentCapabilities, AgentCard, AgentInterface, AgentSkill

logging.disable(logging.CRITICAL)
URL = "http://rice-mill.example"
HEADERS = {"A2A-Version": "1.0"}

card = AgentCard(
    name="kalanamak-mill", description="Quotes milled Kala Namak rice.", version="1.0",
    supported_interfaces=[
        AgentInterface(url=f"{URL}/a2a", protocol_binding="JSONRPC", protocol_version="1.0"),
        AgentInterface(url=f"{URL}/rest", protocol_binding="HTTP+JSON", protocol_version="1.0"),
    ],
    capabilities=AgentCapabilities(), default_input_modes=["text/plain"], default_output_modes=["text/plain"],
    skills=[AgentSkill(id="quote", name="Quote rice", description="Price for milled rice", tags=["rice"])],
)


class MillAgent(AgentExecutor):
    async def execute(self, context, event_queue):
        task = new_task_from_user_message(context.message)
        await event_queue.enqueue_event(task)
        updater = TaskUpdater(event_queue, task.id, task.context_id)
        await updater.add_artifact([new_text_part("Rs 9,800 a quintal for 20 quintals")], name="quote")
        await updater.complete()

    async def cancel(self, context, event_queue):
        pass


handler = DefaultRequestHandlerV2(agent_executor=MillAgent(), task_store=InMemoryTaskStore(), agent_card=card)
app = Starlette(routes=create_agent_card_routes(card) + create_jsonrpc_routes(handler, "/a2a")
                + create_rest_routes(handler, path_prefix="/rest"))


def rpc(n, method, params):
    return {"jsonrpc": "2.0", "id": n, "method": method, "params": params}


async def main():
    async with httpx.AsyncClient(transport=httpx.ASGITransport(app=app), base_url=URL, headers=HEADERS) as http:
        got = (await http.get("/.well-known/agent-card.json")).json()
        print("agent card interfaces")
        for i in got["supportedInterfaces"]:
            print(f"  {i['protocolBinding']:<10} {i['url']}  version {i['protocolVersion']}")
        print()
        message = {"messageId": "m-1", "role": "ROLE_USER", "parts": [{"text": "Quote 20 quintals"}]}
        reply = (await http.post("/a2a", json=rpc(1, "SendMessage", {"message": message}))).json()
        task = reply["result"]["task"]
        print(f"JSON-RPC SendMessage  -> {task['status']['state']}  {task['artifacts'][0]['parts'][0]['text']}")
        reply = (await http.post("/a2a", json=rpc(2, "GetTask", {"id": task["id"]}))).json()
        print(f"JSON-RPC GetTask      -> {reply['result']['status']['state']}")
        reply = (await http.get(f"/rest/tasks/{task['id']}")).json()
        print(f"REST GET /tasks/<id>  -> {reply['status']['state']}")
        reply = (await http.post("/a2a", json=rpc(3, "GetTask", {"id": "T-404"}))).json()
        print(f"JSON-RPC unknown task -> error {reply['error']['code']} {reply['error']['message']}")
        reply = (await http.post("/a2a", json=rpc(4, "message/send", {"message": message}))).json()
        print(f"old method name       -> error {reply['error']['code']} {reply['error']['message']}")


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as raw_a2a.py and run `python raw_a2a.py`.

```text
agent card interfaces
  JSONRPC    http://rice-mill.example/a2a  version 1.0
  HTTP+JSON  http://rice-mill.example/rest  version 1.0

JSON-RPC SendMessage  -> TASK_STATE_COMPLETED  Rs 9,800 a quintal for 20 quintals
JSON-RPC GetTask      -> TASK_STATE_COMPLETED
REST GET /tasks/<id>  -> TASK_STATE_COMPLETED
JSON-RPC unknown task -> error -32001 Task not found
old method name       -> error -32601 Method not found
```

### 6.3 How the Code Works

1. **supported_interfaces.** The card lists two bindings with their addresses and versions.
2. **create_rest_routes.** Serves the HTTP+JSON binding beside the JSON-RPC one.
3. **HEADERS.** Sends the A2A-Version header with every request.
4. **rpc.** Builds a raw JSON-RPC request with a method and parameters.
5. **The two GetTask calls.** One goes over JSON-RPC and one over HTTP+JSON. Both read the same task.

Look at the middle lines. The same task came back through two different bindings because both share one data model. The last two lines show the error for a missing task and the error for a method name from an older version.

### 6.4 Try These Changes Yourself

1. Send the same message to POST /rest/message:send and compare the reply.
2. Add a ListTasks request and count the tasks.
3. Send CancelTask for the finished task and read the error.

---

## 7. Common Mistakes

These mistakes come from mixing up the layers or the versions.

### 7.1 Mistakes Teams Make

- Writing a client by hand from an old example.
- Comparing task states with short words.
- Ignoring the version listed in the card.
- Sending JSON-RPC bodies to HTTP+JSON paths.
- Mixing up a task ID with a context ID.
- Treating every error code as the same kind of failure.

> **Golden Rule**
> 
> Read the version from the card before the first request. A mismatch found later costs far more.

---

## 8. Interview Questions

These questions check whether you understand the architecture.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What are the three layers of A2A? | The data model and the operations and the bindings. |
| Which bindings does version 1.0 define? | JSON-RPC and gRPC and HTTP+JSON. |
| Where does an agent list its bindings? | In the supported interfaces of its card. |
| Which header carries the version? | A2A-Version. |
| What does error -32001 mean? | The task was not found. |
| What groups the tasks of one conversation? | The context ID. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Shared objects come from one data model.
- Operations define the requests a client can make.
- Bindings carry the same objects in different ways.
- Cards list each interface with its version.
- States and errors have exact names and codes.

### 9.2 What Comes Next

Every request starts with a card. The next lesson **Agent Discovery** shows how clients find agents and their cards.

