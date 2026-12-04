# Streaming and Long-Running Tasks

*AI Engineer › AI Agent Development › Agent-to-Agent Communication (A2A)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-streaming-and-long-running-tasks

Some tasks finish in a second. Others take minutes or hours. Holding one plain request open for a long task breaks on timeouts. A client that then sends the work again starts a second copy. A2A gives three better patterns. **Streaming** keeps one connection open and sends every event as it happens. **Polling** returns at once and lets the client check the task later. **Push notifications** have the agent call the client's webhook with each new event. If a stream drops the client can subscribe to the same task again.

![A long task can be followed by streaming to watch each event live. It can be polled by returning at once and checking later. Or it can use push so the agent calls your webhook](../images/aad-streaming-and-long-running-tasks/overview.png)

*Three ways to follow work that runs for a long time.*

This lesson covers each pattern and the events a stream carries. It also covers what to do when a connection drops. A Python example then runs all three patterns against a real local server.

---

## 1. Understanding Long Work

These words describe how a client follows a long task.

- **Blocking request:** A call that waits until the task ends before it replies.
- **Streaming:** One open connection that carries server sent events as they happen.
- **Status update:** An event with the task's new state and an optional progress message.
- **Artifact update:** An event with a piece of an artifact plus append and last chunk flags.
- **Subscribe:** Joining the event stream of a task that is already running.
- **Polling:** Asking for the task again from time to time with GetTask.
- **Push notification:** An HTTP call from the agent to a webhook the client gave.

> 💡 **Think of It Like This**
> 
> Think of waiting for a late train at Shahjahanpur station. You can stand on the platform and watch the board change. You can go home and phone the enquiry line every hour. Or you can leave your number and get an SMS when it arrives.
> 
> If you step out for tea you come back and look at the same train on the board. You do not buy a second ticket.
> 
> **Watching the board is streaming and phoning is polling. The SMS is a push notification. Looking at the same train again is subscribing to the task.**

---

## 2. A Real Story: Nine Copies of One Survey

Shahjahanpur in Uttar Pradesh is a sugarcane district with several large mills. Each season the mills plan purchase centres from a survey of cane in every block.

### 2.1 The Setup

A sugar mill in Shahjahanpur ran a survey agent that built the block wise cane estimate. A full run took about 40 minutes. Cane manager Arvind Tripathi wanted the mill's dashboard agent to fetch it each night. Developer Shweta Dixit called the survey agent with a plain request and a timeout of 60 seconds.

### 2.2 What Went Wrong

Every call timed out after a minute and the dashboard sent the job again. By late night nine copies of the survey were running on the mill's server. Each one slowed the others.

Field staff needed the survey at 7 AM. It arrived at 1 PM. Purchase centres opened late and loaded tractors queued for hours in the sun.

![One blocking call was made for a 40 minute job. It timed out after 60 seconds and the client sent the job again. Nine copies ran and the survey came six hours late](../images/aad-streaming-and-long-running-tasks/nine-copies.png)

*Each timeout started a new copy of the same work.*

### 2.3 Following the Task Properly

Shweta stopped waiting on one call and followed the task instead.

> 💡 **Step by Step**
> 
> - The dashboard opened a stream and showed each block as it finished.
> - Survey lines came as artifact chunks that were joined in order.
> - A dropped connection led to a fresh subscription on the same task.
> - The overnight run returned at once and sent updates to a webhook.
> - A morning check with GetTask confirmed the final state.

---

## 3. Three Patterns

Pick the pattern by how long the work runs and whether the client stays online.

| Pattern | How It Works | Good For |
|---|---|---|
| Streaming | One connection carries every event as it happens | Minutes of work with someone watching |
| Polling | Return at once and call GetTask now and then | Simple clients and occasional checks |
| Push notifications | The agent posts each event to a webhook | Hours of work or clients that go offline |

The card's capabilities say whether the agent supports streaming and push. A client should not open a stream or register a webhook when the card says no.

When you poll match the gap to the work. Check after a few seconds at first and then widen the gap step by step up to a few minutes. A 40 minute survey checked every second makes 2,400 calls for one answer. Stop polling as soon as the task reaches a final state or a pause such as input required.

---

## 4. Events in a Stream

A stream follows a fixed shape from first event to last.

![The stream starts with the task as submitted. Next comes a working status and then the first artifact chunk. A status reports 1 of 4 done. Later chunks are added to the first one and the stream ends with a completed status](../images/aad-streaming-and-long-running-tasks/stream-events.png)

*Progress and pieces of the result arrive while the work goes on.*

- **First event:** The task itself with its ID and state.
- **Status updates:** New states and progress messages such as 2 of 4 blocks done.
- **Artifact updates:** Chunks with the same artifact ID. Append true means add to what came before.
- **Last chunk:** A flag that marks the final piece of an artifact.
- **Final status:** A terminal state that closes the stream.

---

## 5. When the Connection Drops

Networks fail during long work. The task does not have to.

- **Keep the task ID:** Save it from the very first event.
- **Subscribe again:** Call SubscribeToTask with that ID instead of sending the job again.
- **Nothing is lost:** The new subscription starts with the current task and then the events still to come.
- **Finished tasks:** A task that already ended cannot be subscribed to. Read it with GetTask instead.
- **Check webhook calls:** Each push carries the token you gave in the X-A2A-Notification-Token header. Refuse calls without it.

> **Golden Rule**
> 
> Never send a long task again because a connection dropped. Subscribe to the same task ID and let the first copy finish.

---

## 6. Follow a Long Task in Python

This example runs a cane survey agent and a small webhook on real local ports. The client streams one survey and drops a second stream halfway and subscribes again. It then starts a third survey that returns at once and reports through push notifications.

### 6.1 The Full Code

The code needs Python 3.10 or newer and `pip install "a2a-sdk[http-server]==1.3.0" uvicorn`. Ports 8771 and 8772 must be free.

```python
import asyncio
import logging
from contextlib import aclosing

import httpx
import uvicorn
from starlette.applications import Starlette
from starlette.requests import Request
from starlette.responses import JSONResponse
from starlette.routing import Route

from a2a.client import ClientConfig, ClientFactory
from a2a.helpers import get_artifact_text, get_message_text, new_task_from_user_message, new_text_message, new_text_part
from a2a.server.agent_execution import AgentExecutor
from a2a.server.request_handlers import DefaultRequestHandlerV2
from a2a.server.routes import create_agent_card_routes, create_jsonrpc_routes
from a2a.server.tasks import (BasePushNotificationSender, InMemoryPushNotificationConfigStore, InMemoryTaskStore,
                              TaskUpdater)
from a2a.types import (AgentCapabilities, AgentCard, AgentInterface, AgentSkill, GetTaskRequest, Role,
                       SendMessageConfiguration, SendMessageRequest, SubscribeToTaskRequest, TaskPushNotificationConfig,
                       TaskState)

logging.disable(logging.CRITICAL)
AGENT_PORT, HOOK_PORT = 8771, 8772
URL = f"http://127.0.0.1:{AGENT_PORT}"
BLOCKS = [("Tilhar", 12400), ("Jalalabad", 9800), ("Powayan", 11300), ("Dadrol", 7600)]
HOOK_CALLS = []

card = AgentCard(
    name="cane-survey", description="Builds the block wise cane survey for the season.", version="1.0",
    supported_interfaces=[AgentInterface(url=f"{URL}/a2a", protocol_binding="JSONRPC", protocol_version="1.0")],
    capabilities=AgentCapabilities(streaming=True, push_notifications=True), default_input_modes=["text/plain"],
    default_output_modes=["text/plain"],
    skills=[AgentSkill(id="cane_survey", name="Cane survey", description="Block wise cane estimate", tags=["cane"])],
)


class SurveyAgent(AgentExecutor):
    async def execute(self, context, event_queue):
        task = new_task_from_user_message(context.message)
        await event_queue.enqueue_event(task)
        updater = TaskUpdater(event_queue, task.id, task.context_id)
        await updater.start_work()
        for n, (block, quintals) in enumerate(BLOCKS, start=1):
            await asyncio.sleep(0.3)
            await updater.add_artifact([new_text_part(f"{block} block {quintals:,} quintals")], artifact_id="survey",
                                       name="survey", append=n > 1, last_chunk=n == len(BLOCKS))
            progress = updater.new_agent_message([new_text_part(f"{n} of {len(BLOCKS)} blocks done")])
            await updater.update_status(TaskState.TASK_STATE_WORKING, progress)
        await updater.complete()

    async def cancel(self, context, event_queue):
        pass


async def webhook(request: Request) -> JSONResponse:
    body = await request.json()
    state = body.get("statusUpdate", body.get("task", {})).get("status", {}).get("state")
    HOOK_CALLS.append((request.headers.get("X-A2A-Notification-Token"), state))
    return JSONResponse({"ok": True})


def describe(reply):
    if reply.HasField("task"):
        return f"task      {TaskState.Name(reply.task.status.state)}"
    if reply.HasField("status_update"):
        status = reply.status_update.status
        text = get_message_text(status.message) if status.HasField("message") else ""
        return f"status    {TaskState.Name(status.state)}  {text}".rstrip()
    chunk = reply.artifact_update
    return f"artifact  {get_artifact_text(chunk.artifact)}  append={chunk.append} last={chunk.last_chunk}"


def survey_request(config=None):
    message = new_text_message("Build the cane survey for Shahjahanpur", role=Role.ROLE_USER)
    return SendMessageRequest(message=message, configuration=config)


async def start(app, port):
    server = uvicorn.Server(uvicorn.Config(app, host="127.0.0.1", port=port, log_level="critical"))
    running = asyncio.create_task(server.serve())
    while not server.started:
        await asyncio.sleep(0.05)
    return server, running


async def main():
    push_http = httpx.AsyncClient()
    push_store = InMemoryPushNotificationConfigStore()
    handler = DefaultRequestHandlerV2(agent_executor=SurveyAgent(), task_store=InMemoryTaskStore(), agent_card=card,
                                      push_config_store=push_store,
                                      push_sender=BasePushNotificationSender(push_http, push_store))
    agent_app = Starlette(routes=create_agent_card_routes(card) + create_jsonrpc_routes(handler, "/a2a"))
    hook_app = Starlette(routes=[Route("/a2a-events", webhook, methods=["POST"])])
    servers = [await start(agent_app, AGENT_PORT), await start(hook_app, HOOK_PORT)]
    async with httpx.AsyncClient(timeout=10) as http:
        streaming = ClientFactory(ClientConfig(httpx_client=http, streaming=True)).create(card)
        print("1. stream every event as it happens")
        async for reply in streaming.send_message(survey_request()):
            print(f"   {describe(reply)}")
        print()
        print("2. the connection drops and the client subscribes again")
        task_id, before = None, 0
        async with aclosing(streaming.send_message(survey_request())) as stream:
            async for reply in stream:
                task_id = task_id or reply.task.id
                before += 1
                if before == 4:
                    break
        after = [describe(r) async for r in streaming.subscribe(SubscribeToTaskRequest(id=task_id))]
        print(f"   {before} events before the drop and {len(after)} after subscribing again")
        print(f"   last event: {after[-1]}")
        print()
        print("3. overnight style: return at once and get pushed updates")
        quick = ClientFactory(ClientConfig(httpx_client=http, streaming=False)).create(card)
        hook = TaskPushNotificationConfig(url=f"http://127.0.0.1:{HOOK_PORT}/a2a-events", token="mill-hook-7")
        config = SendMessageConfiguration(return_immediately=True, task_push_notification_config=hook)
        async for reply in quick.send_message(survey_request(config)):
            task = reply.task
        print(f"   returned at once in state {TaskState.Name(task.status.state)}")
        while not HOOK_CALLS or HOOK_CALLS[-1][1] != "TASK_STATE_COMPLETED":
            await asyncio.sleep(0.1)
        final = await quick.get_task(GetTaskRequest(id=task.id))
        print(f"   webhook got {len(HOOK_CALLS)} calls with token {HOOK_CALLS[0][0]}  last {HOOK_CALLS[-1][1]}")
        print(f"   get_task says {TaskState.Name(final.status.state)} with {len(final.artifacts[0].parts)} survey lines")
    await push_http.aclose()
    for server, running in servers:
        server.should_exit = True
        await running


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as cane_stream.py and run `python cane_stream.py`. It takes about four seconds.

```text
1. stream every event as it happens
   task      TASK_STATE_SUBMITTED
   status    TASK_STATE_WORKING
   artifact  Tilhar block 12,400 quintals  append=False last=False
   status    TASK_STATE_WORKING  1 of 4 blocks done
   artifact  Jalalabad block 9,800 quintals  append=True last=False
   status    TASK_STATE_WORKING  2 of 4 blocks done
   artifact  Powayan block 11,300 quintals  append=True last=False
   status    TASK_STATE_WORKING  3 of 4 blocks done
   artifact  Dadrol block 7,600 quintals  append=True last=True
   status    TASK_STATE_WORKING  4 of 4 blocks done
   status    TASK_STATE_COMPLETED

2. the connection drops and the client subscribes again
   4 events before the drop and 8 after subscribing again
   last event: status    TASK_STATE_COMPLETED

3. overnight style: return at once and get pushed updates
   returned at once in state TASK_STATE_SUBMITTED
   webhook got 11 calls with token mill-hook-7  last TASK_STATE_COMPLETED
   get_task says TASK_STATE_COMPLETED with 4 survey lines
```

### 6.3 How the Code Works

1. **start.** Runs each app with uvicorn on a real port so events truly stream.
2. **add_artifact with artifact_id.** Sends survey lines as chunks with the append and last_chunk flags.
3. **update_status.** Reports progress while the task stays in the working state.
4. **aclosing.** Closes the second stream after four events as if the network dropped.
5. **subscribe.** Rejoins the same task and receives the events still to come.
6. **TaskPushNotificationConfig.** Gives the agent a webhook address and a token.
7. **BasePushNotificationSender.** Posts every event to that webhook on the agent's side.

Look at the first block. Each survey line arrived as its own chunk while the work went on. The second block shows four events before the drop and the rest after subscribing again with no new task. The last block shows a task that returned at once and still reported every event to the webhook.

### 6.4 Try These Changes Yourself

1. Subscribe after the second survey has finished and read the error.
2. Make the webhook refuse calls with a wrong token.
3. Replace the webhook with a loop that calls get_task every second.

---

## 7. Common Mistakes

These mistakes turn slow work into duplicate work.

### 7.1 Mistakes Teams Make

- Holding one blocking request open for long work.
- Sending the job again after a timeout.
- Treating each artifact chunk as the whole result.
- Opening a stream when the card says streaming is off.
- Accepting webhook calls without checking the token.
- Polling every second for a task that takes an hour.

> **Golden Rule**
> 
> Check the token on every webhook call. Anyone who finds the address can post fake updates otherwise.

---

## 8. Interview Questions

These questions check whether you can handle long tasks.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What are the three ways to follow a long task? | Streaming and polling and push notifications. |
| What does append true mean on a chunk? | Add it to the earlier pieces of the same artifact. |
| What should a client do when a stream drops? | Subscribe again to the same task ID. |
| When are push notifications the best fit? | For hours of work or clients that go offline. |
| How does a webhook check a push is genuine? | It compares the notification token header. |
| Can you subscribe to a finished task? | No. Read it with GetTask instead. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Long tasks need streaming or polling or push.
- Streams carry status updates and artifact chunks.
- Keep the task ID and subscribe again after a drop.
- Webhooks must check the token on every call.
- Never start a second copy of a running task.

### 9.2 What Comes Next

Agents that call each other need to know who is calling. The next lesson **Authentication Between Agents** covers login between agents.

