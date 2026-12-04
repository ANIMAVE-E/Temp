# Task Status and Lifecycle

*AI Engineer › AI Agent Development › Agent-to-Agent Communication (A2A)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-task-status-and-lifecycle

Every A2A task carries a state. A task begins as submitted and moves to working. Along the way it can stop and wait for the client in input required or auth required. It ends in one of four final states. Those are completed and failed and canceled and rejected. A final task never starts again. **Task status and lifecycle** is the set of these states and the moves between them. Clients that read only one or two states lose orders and repeat work.

![A task moves from submitted to working. From working it may pause in input required or auth required and return to working when the client replies. Working ends in completed or failed or canceled. A submitted task may also be rejected](../images/aad-task-status-and-lifecycle/overview.png)

*Two active states and two pauses and four endings.*

This lesson covers all eight states and what a client should do in each. It also covers cancelling a task. A Python example then drives a bangle order agent through every kind of ending.

---

## 1. Understanding Task States

These are the states a task can be in under version 1.0.

- **Submitted:** The agent has received the task and not yet started.
- **Working:** The agent is doing the work.
- **Input required:** The agent is paused and waiting for an answer from the client.
- **Auth required:** The agent is paused and waiting for credentials.
- **Completed:** The work finished and the artifacts hold the result.
- **Failed:** The work stopped because of an error.
- **Canceled:** The work stopped because the client asked it to.
- **Rejected:** The agent refused the task without doing it.

In the 1.0 protocol buffer definitions these names are written in capitals with a prefix. So input required becomes `TASK_STATE_INPUT_REQUIRED`. There is also `TASK_STATE_UNSPECIFIED`. It is only the empty default of the enum and an agent never sets it on purpose. Older 0.x versions of the protocol used lowercase strings such as `input-required` and had an extra unknown state. Treat any state you do not recognise as unknown and log it instead of guessing.

> 💡 **Think of It Like This**
> 
> Think of a tailor in Firozabad stitching a kurta. You hand over the cloth and he starts work. Midway he phones to ask the sleeve length. Then he hands over the finished kurta.
> 
> On a bad day the cloth tears and he cannot finish. You may call to cancel. He may also refuse at the start because he does not stitch sherwanis.
> 
> **The phone call about sleeves is input required and the finished kurta is completed. Torn cloth is failed and refusing a sherwani is rejected.**

---

## 2. A Real Story: Four Orders for One Request

Firozabad in Uttar Pradesh makes most of the glass bangles sold in India. Wholesalers buy huge lots before festivals such as Teej and Karva Chauth.

### 2.1 The Setup

A bangle wholesaler in Firozabad bought from several factories through their A2A agents. Owner Meena Agrawal wanted stock in hand two weeks before Teej. Developer Ankit Varshney wrote the buying agent to know only two endings. Those were completed and failed. Any reply that carried a question was treated as a failure and the order was sent again. Every other state was treated as still running.

### 2.2 What Went Wrong

One factory agent asked which size was needed and set its task to input required. The buying agent read that as a failure and sent a fresh order as a new task. It did this four times. The factory held four paused orders while the wholesaler had none confirmed.

Another factory rejected a gold plated order because it made only glass. The buying agent kept checking that task for two days because rejected was not on its list of endings. The Teej stock arrived a week late.

![The factory agent asked for the size. The client read input required as a failure and sent the order again as a new task. This left four paused orders and none confirmed](../images/aad-task-status-and-lifecycle/four-orders.png)

*A question looked like an error to a client that knew only two states.*

### 2.3 Handling Every State

Ankit rewrote the buying agent around the full lifecycle.

> 💡 **Step by Step**
> 
> - Paused tasks got their own path that answered the question on the same task.
> - All four final states ended the wait.
> - A rejected order was shown to staff with its reason.
> - A failed order was retried only when the reason allowed it.
> - Orders that were no longer needed were canceled through the protocol.

---

## 3. The States and What to Do

Each state calls for a different action from the client.

| State | Kind | What the Client Should Do |
|---|---|---|
| Submitted | Active | Wait for updates |
| Working | Active | Wait or follow the stream |
| Input required | Paused | Answer on the same task |
| Auth required | Paused | Provide credentials and continue |
| Completed | Final | Read the artifacts |
| Failed | Final | Read the reason and decide on a new task |
| Canceled | Final | Stop and clean up |
| Rejected | Final | Show the reason or try another agent |

---

## 4. Rules of the Lifecycle

A few rules hold for every agent.

![Read the task state. If it is terminal stop and read the artifacts or the reason. If it is interrupted answer on the same task. Otherwise keep waiting for updates](../images/aad-task-status-and-lifecycle/client-loop.png)

*Two questions decide what a client does next.*

- **Final is final:** A finished task never restarts. Follow up work goes into a new task in the same context.
- **A pause is not a failure:** The task is waiting for you and keeps its ID.
- **Cancel is a request:** The agent decides how to stop. A finished task cannot be canceled and the request returns an error.
- **Reasons travel with the state:** Read the status message for the question or the cause.
- **Quick replies need no task:** An agent may answer with a plain message when there is no work to track.

> **Golden Rule**
> 
> Handle every state on purpose. A client that knows only completed will misread all the others.

---

## 5. Drive Every State in Python

This example runs a bangle order agent that can pause or reject or fail or finish. A client streams each order and prints the states it passes through. It then starts a slow order and cancels it.

### 5.1 The Full Code

The code needs Python 3.10 or newer and `pip install "a2a-sdk[http-server]==1.3.0"`.

```python
import asyncio
import logging
import re

import httpx
from starlette.applications import Starlette

from a2a.client import ClientConfig, ClientFactory
from a2a.helpers import get_artifact_text, get_message_text, new_task_from_user_message, new_text_message, new_text_part
from a2a.server.agent_execution import AgentExecutor
from a2a.server.request_handlers import DefaultRequestHandlerV2
from a2a.server.routes import create_agent_card_routes, create_jsonrpc_routes
from a2a.server.tasks import InMemoryTaskStore, TaskUpdater
from a2a.types import (AgentCapabilities, AgentCard, AgentInterface, AgentSkill, CancelTaskRequest, Role,
                       SendMessageConfiguration, SendMessageRequest, TaskNotCancelableError, TaskState)

logging.disable(logging.CRITICAL)
URL = "http://bangles.example"
TERMINAL = {TaskState.TASK_STATE_COMPLETED, TaskState.TASK_STATE_FAILED, TaskState.TASK_STATE_CANCELED,
            TaskState.TASK_STATE_REJECTED}
INTERRUPTED = {TaskState.TASK_STATE_INPUT_REQUIRED, TaskState.TASK_STATE_AUTH_REQUIRED}

card = AgentCard(
    name="firozabad-bangles", description="Takes orders for glass bangles.", version="1.0",
    supported_interfaces=[AgentInterface(url=f"{URL}/a2a", protocol_binding="JSONRPC", protocol_version="1.0")],
    capabilities=AgentCapabilities(streaming=True), default_input_modes=["text/plain"],
    default_output_modes=["text/plain"],
    skills=[AgentSkill(id="order_bangles", name="Order bangles", description="Glass bangle orders", tags=["bangles"])],
)


def say(updater, words):
    return updater.new_agent_message([new_text_part(words)])


class BangleAgent(AgentExecutor):
    async def execute(self, context, event_queue):
        task = context.current_task
        if task is None:
            task = new_task_from_user_message(context.message)
            await event_queue.enqueue_event(task)
        updater = TaskUpdater(event_queue, task.id, task.context_id)
        text = context.get_user_input()
        if "gold" in text:
            await updater.reject(say(updater, "We make only glass bangles"))
            return
        await updater.start_work()
        dozens = int(m.group(1)) if (m := re.search(r"(\d+) dozen", text)) else 500
        if dozens > 5000:
            await updater.failed(say(updater, "The furnace cannot make that many this month"))
            return
        if "slow" in text:
            await asyncio.sleep(30)
        if "size" not in text:
            await updater.requires_input(say(updater, "Which size do you need: 2.4 or 2.6?"))
            return
        await updater.add_artifact([new_text_part(f"Order FB-77 for {dozens} dozen ready on Friday")], name="order")
        await updater.complete()

    async def cancel(self, context, event_queue):
        task = context.current_task
        await TaskUpdater(event_queue, task.id, task.context_id).cancel()


handler = DefaultRequestHandlerV2(agent_executor=BangleAgent(), task_store=InMemoryTaskStore(), agent_card=card)
app = Starlette(routes=create_agent_card_routes(card) + create_jsonrpc_routes(handler, "/a2a"))


def name(state):
    return TaskState.Name(state).replace("TASK_STATE_", "")


async def stream(client, text, task=None):
    message = new_text_message(text, role=Role.ROLE_USER, task_id=task.id if task else None,
                               context_id=task.context_id if task else None)
    seen, last = [], task
    async for reply in client.send_message(SendMessageRequest(message=message)):
        if reply.HasField("task"):
            last = reply.task
            seen.append(name(last.status.state))
        elif reply.HasField("status_update"):
            last.status.CopyFrom(reply.status_update.status)
            seen.append(name(last.status.state))
        elif reply.HasField("artifact_update"):
            last.artifacts.append(reply.artifact_update.artifact)
    return last, seen


async def main():
    async with httpx.AsyncClient(transport=httpx.ASGITransport(app=app), base_url=URL) as http:
        client = ClientFactory(ClientConfig(httpx_client=http, streaming=True)).create(card)
        task, seen = await stream(client, "Order 500 dozen red bangles")
        print(f"red bangles    {' -> '.join(seen)}")
        print(f"               interrupted {task.status.state in INTERRUPTED}  asks: {get_message_text(task.status.message)}")
        task, seen = await stream(client, "size 2.6", task)
        print(f"reply on task  {' -> '.join(seen)}  {get_artifact_text(task.artifacts[0])}")
        task, seen = await stream(client, "Order 50 dozen gold plated bangles")
        print(f"gold plated    {' -> '.join(seen)}  {get_message_text(task.status.message)}")
        task, seen = await stream(client, "Order 9000 dozen green bangles size 2.4")
        print(f"9000 dozen     {' -> '.join(seen)}  {get_message_text(task.status.message)}")
        print()
        quick = ClientFactory(ClientConfig(httpx_client=http, streaming=False)).create(card)
        request = SendMessageRequest(message=new_text_message("Order 300 dozen slow size 2.4", role=Role.ROLE_USER),
                                     configuration=SendMessageConfiguration(return_immediately=True))
        async for reply in quick.send_message(request):
            task = reply.task
        print(f"slow order     returned at once in state {name(task.status.state)}")
        task = await quick.cancel_task(CancelTaskRequest(id=task.id))
        print(f"cancel it      now {name(task.status.state)}  terminal {task.status.state in TERMINAL}")
        try:
            await quick.cancel_task(CancelTaskRequest(id=task.id))
        except TaskNotCancelableError as error:
            print(f"cancel again   refused: {error}")


asyncio.run(main())
```

### 5.2 What You Will See

Save the file as bangle_states.py and run `python bangle_states.py`.

```text
red bangles    SUBMITTED -> WORKING -> INPUT_REQUIRED
               interrupted True  asks: Which size do you need: 2.4 or 2.6?
reply on task  WORKING -> COMPLETED  Order FB-77 for 500 dozen ready on Friday
gold plated    SUBMITTED -> REJECTED  We make only glass bangles
9000 dozen     SUBMITTED -> WORKING -> FAILED  The furnace cannot make that many this month

slow order     returned at once in state SUBMITTED
cancel it      now CANCELED  terminal True
cancel again   refused: Task cannot be canceled
```

### 5.3 How the Code Works

1. **TERMINAL and INTERRUPTED.** Sets of states the client checks against.
2. **reject and failed and requires_input.** TaskUpdater methods that move the task and attach a reason.
3. **stream.** Reads each event and records every state it sees.
4. **return_immediately.** Makes the server answer as soon as the task exists.
5. **cancel_task.** Asks the agent to stop the slow order.
6. **TaskNotCancelableError.** The error a client gets when the task has already finished.

Look at the first two lines. Here the paused order kept its task and the reply on that task finished it. The next two lines show a rejection and a failure each with its reason. The last block shows a cancel that worked and a second cancel that was refused.

### 5.4 Try These Changes Yourself

1. Answer the size question with a new task instead of the same one and count the orders.
2. Call updater.requires_auth for orders above 2,000 dozen.
3. Use get_task to read the canceled task again and print its state.

---

## 6. Common Mistakes

These mistakes come from reading too few states.

### 6.1 Mistakes Teams Make

- Treating input required as a failure.
- Ending the wait only on completed and failed.
- Sending a new task instead of answering the paused one.
- Sending a rejected task again to the same agent.
- Ignoring the reason in the status message.
- Trying to restart a finished task.

> **Golden Rule**
> 
> Answer a paused task on the same task ID. A new task starts the work again from nothing.

---

## 7. Interview Questions

These questions check whether you know the lifecycle.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Which states are final? | Completed and failed and canceled and rejected. |
| Which states are pauses? | Input required and auth required. |
| How do you answer a paused task? | Send a message with the same task ID. |
| Can a finished task restart? | No. Follow up work goes in a new task. |
| What happens if you cancel a finished task? | The agent returns a not cancelable error. |
| How is rejected different from failed? | Rejected means refused without starting while failed means it broke during work. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- A task moves from submitted to working.
- Along the way it can wait for input or for credentials.
- It ends as completed or failed or canceled or rejected.
- Final tasks never restart.
- Read the status message for the reason behind each state.

### 8.2 What Comes Next

A completed task holds its result in artifacts. The next lesson **Sending and Receiving Task Results** shows how to shape and read them.

