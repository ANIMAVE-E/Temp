# Task Delegation Between Agents

*AI Engineer › AI Agent Development › Agent-to-Agent Communication (A2A)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-task-delegation-between-agents

A host agent rarely does every part of a job itself. It splits the job and hands pieces to remote agents that are good at them. That is **task delegation between agents**. Doing it well takes more than sending a message. The host must pick each agent by its skills. It should send only the details each piece needs. Pieces that do not depend on each other can go out together. Related tasks should share one context so the whole job can be followed later.

![The builder's site agent acts as the host agent. It asks the cement depot agent for a quote for 120 bags and asks the transport agent for a truck for 6 tonnes](../images/aad-task-delegation-between-agents/overview.png)

*Each partner gets one focused task.*

This lesson covers the steps of delegation and what to send with each task. It also covers how context IDs and task references tie the pieces together. A Python example then delegates two tasks at once and follows up on one of them.

---

## 1. Understanding Delegation

These words describe how a host agent hands out work.

- **Delegation:** Handing a piece of a job to another agent and taking back its result.
- **Host agent:** The client agent that splits the job and calls remote agents.
- **Payload:** The details sent with a task.
- **Least context:** Sending only the details a task needs and nothing more.
- **Context ID:** One ID shared by every task of a single job.
- **Reference task IDs:** Links from a new task to earlier tasks it builds on.
- **Fan out:** Sending several independent tasks at the same time.

> 💡 **Think of It Like This**
> 
> Think of a family in Etawah getting ready for a big function. The eldest uncle gives each relative a small chit. One chit says sweets for 300 guests. Another says chairs for 300 guests at this address on this date.
> 
> Nobody gets the family passbook along with the chit. Both errands run on the same morning. Later the sweet shop is paid against the order on the first chit.
> 
> **Each chit is a task with its payload and the function is the context. Paying against the first chit is a task reference.**

---

## 2. A Real Story: The Budget That Raised the Quote

Etawah in Uttar Pradesh sits near the Chambal and Yamuna rivers. New houses are going up fast on the edges of the town.

### 2.1 The Setup

A house builder in Etawah used a site agent to arrange materials. It worked with a cement depot agent and a transport agent run by partner firms. Owner Pradeep Shakya wanted orders placed the same day. Developer Kavita Rathore sent the whole customer file with each task so the partners would have context. She also sent the tasks one after another.

### 2.2 What Went Wrong

The customer's phone number and budget of Rs 25 lakh went to both partners. The depot's agent quoted at its highest rate after seeing the budget. Its staff then phoned the customer to sell floor tiles. The customer complained to Pradeep.

The truck was booked only after the cement quote came back an hour later. By then no truck was free on the date the site needed.

![The whole customer file was sent to every partner. The depot agent saw a Rs 25 lakh budget and quoted at its highest rate. Then the customer was called to sell tiles](../images/aad-task-delegation-between-agents/whole-file.png)

*Extra details travelled further than anyone planned.*

### 2.3 Delegating With Care

Kavita changed what went out and when.

> 💡 **Step by Step**
> 
> - Each skill got a short list of the fields it needs.
> - Independent tasks went out at the same time.
> - All tasks for one house shared a single context ID.
> - The order confirmation pointed at the quote task instead of repeating it.
> - Phone numbers and budgets never left the builder's own agent.

---

## 3. Steps of Delegation

The same steps apply whatever the job is.

- **Split:** Break the job into pieces with clear inputs and a clear finish.
- **Pick:** Choose an agent for each piece by the skills in its card.
- **Trim:** Build each payload from only the fields that skill needs.
- **Send:** Fan out pieces that do not depend on each other.
- **Collect:** Read each task's state and artifacts and handle failures.

A piece that needs another piece's result must wait for it. Everything else can run together.

---

## 4. Context and References

Three IDs keep a delegated job easy to follow.

| Field | Meaning | Builder Example |
|---|---|---|
| Context ID | Groups every task of one job | All tasks for house E-41 |
| Task ID | One unit of work | The cement quote |
| Reference task IDs | Earlier tasks a new one builds on | Confirm the order from that quote |

- **Finished tasks stay finished:** A completed task does not restart. Follow up work goes into a new task.
- **Same context:** The new task keeps the context ID of the job.
- **Point back:** Its message lists the earlier task in reference task IDs.
- **Loading references:** The Python SDK loads referenced tasks for the agent when should_populate_referred_tasks is turned on.

---

## 5. What to Send and What to Keep

Every field you send can be stored and reused by another firm.

![From the customer file the host picks the fields each skill needs. The cement depot gets the bag count and the transport agent gets bags and site and date. The phone and budget stay with the builder and are never sent](../images/aad-task-delegation-between-agents/least-context.png)

*Send the minimum. Keep the rest at home.*

> **Golden Rule**
> 
> Send each agent only the fields its task needs. Whatever you send may be stored and used in ways you never planned.

---

## 6. Delegate Work in Python

This example runs a cement depot agent and a transport agent as separate services. A host agent finds them by skill and sends each a trimmed payload at the same time. It then confirms the cement order with a new task that points at the quote.

### 6.1 The Full Code

The code needs Python 3.10 or newer and `pip install "a2a-sdk[http-server]==1.3.0"`.

```python
import asyncio
import logging

import httpx
from starlette.applications import Starlette

from a2a.client import A2ACardResolver, ClientConfig, ClientFactory
from a2a.helpers import (get_artifact_text, get_data_parts, new_data_part, new_message,
                         new_task_from_user_message, new_text_part)
from a2a.server.agent_execution import AgentExecutor, SimpleRequestContextBuilder
from a2a.server.request_handlers import DefaultRequestHandlerV2
from a2a.server.routes import create_agent_card_routes, create_jsonrpc_routes
from a2a.server.tasks import InMemoryTaskStore, TaskUpdater
from a2a.types import AgentCapabilities, AgentCard, AgentInterface, AgentSkill, Role, SendMessageRequest

logging.disable(logging.CRITICAL)
SEEN = {}
JOB = {"customer": "Ram Kumar Yadav", "phone": "98390 41122", "budget_rupees": 2500000,
       "cement_bags": 120, "site": "Civil Lines Etawah", "date": "12 March"}
NEEDS = {"quote_cement": ["cement_bags"], "book_truck": ["cement_bags", "site", "date"]}


class CementDepot(AgentExecutor):
    async def execute(self, context, event_queue):
        task = new_task_from_user_message(context.message)
        await event_queue.enqueue_event(task)
        updater = TaskUpdater(event_queue, task.id, task.context_id)
        data = get_data_parts(context.message.parts)[0]
        SEEN["cement-depot"] = sorted(data)
        if data.get("confirm") and context.related_tasks:
            quote = get_artifact_text(context.related_tasks[0].artifacts[0])
            text = f"Order CM-902 confirmed from the earlier quote: {quote}"
        else:
            bags = int(data["cement_bags"])
            text = f"{bags} bags at Rs 410 a bag is Rs {bags * 410:,}"
        await updater.add_artifact([new_text_part(text)], name="cement")
        await updater.complete()

    async def cancel(self, context, event_queue):
        pass


class Transport(AgentExecutor):
    async def execute(self, context, event_queue):
        task = new_task_from_user_message(context.message)
        await event_queue.enqueue_event(task)
        updater = TaskUpdater(event_queue, task.id, task.context_id)
        data = get_data_parts(context.message.parts)[0]
        SEEN["etawah-transport"] = sorted(data)
        tonnes = data["cement_bags"] * 50 / 1000
        text = f"truck TR-55 for {tonnes:g} tonnes to {data['site']} on {data['date']}"
        await updater.add_artifact([new_text_part(text)], name="truck")
        await updater.complete()

    async def cancel(self, context, event_queue):
        pass


def a2a_app(host, name, skills, executor):
    card = AgentCard(
        name=name, description=f"{name} agent", version="1.0",
        supported_interfaces=[AgentInterface(url=f"http://{host}.example/a2a", protocol_binding="JSONRPC",
                                             protocol_version="1.0")],
        capabilities=AgentCapabilities(), default_input_modes=["application/json"],
        default_output_modes=["text/plain"],
        skills=[AgentSkill(id=s, name=s, description=s.replace("_", " "), tags=[s]) for s in skills],
    )
    store = InMemoryTaskStore()
    builder = SimpleRequestContextBuilder(should_populate_referred_tasks=True, task_store=store)
    handler = DefaultRequestHandlerV2(agent_executor=executor, task_store=store, agent_card=card,
                                      request_context_builder=builder)
    return Starlette(routes=create_agent_card_routes(card) + create_jsonrpc_routes(handler, "/a2a"))


MOUNTS = {
    "http://cement.example": httpx.ASGITransport(app=a2a_app("cement", "cement-depot",
                                                              ["quote_cement", "confirm_order"], CementDepot())),
    "http://truck.example": httpx.ASGITransport(app=a2a_app("truck", "etawah-transport", ["book_truck"], Transport())),
}


async def delegate(client, payload, context_id, refers_to=None):
    message = new_message([new_data_part(payload)], role=Role.ROLE_USER, context_id=context_id)
    if refers_to:
        message.reference_task_ids.append(refers_to)
    async for reply in client.send_message(SendMessageRequest(message=message)):
        return reply.task


async def main():
    async with httpx.AsyncClient(mounts=MOUNTS) as http:
        by_skill = {}
        for base in MOUNTS:
            card = await A2ACardResolver(http, base).get_agent_card()
            client = ClientFactory(ClientConfig(httpx_client=http, streaming=False)).create(card)
            for skill in card.skills:
                by_skill[skill.id] = (card.name, client)
        print(f"skills found: {sorted(by_skill)}")
        context_id = "house-E-41"
        jobs = {skill: {field: JOB[field] for field in fields} for skill, fields in NEEDS.items()}
        tasks = await asyncio.gather(*[delegate(by_skill[s][1], jobs[s], context_id) for s in jobs])
        print(f"two tasks sent at the same time in context {context_id}")
        for skill, task in zip(jobs, tasks):
            name = by_skill[skill][0]
            print(f"  {skill:<13} -> {name:<17} got {SEEN[name]}")
            print(f"  {'':<13}    {get_artifact_text(task.artifacts[0])}")
        print()
        quote_task = tasks[0]
        confirm = await delegate(by_skill["confirm_order"][1], {"confirm": True}, context_id, refers_to=quote_task.id)
        print("follow up that points at the quote task")
        print(f"  {get_artifact_text(confirm.artifacts[0])}")
        print(f"  same context {confirm.context_id == quote_task.context_id}  new task {confirm.id != quote_task.id}")


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as delegate.py and run `python delegate.py`.

```text
skills found: ['book_truck', 'confirm_order', 'quote_cement']
two tasks sent at the same time in context house-E-41
  quote_cement  -> cement-depot      got ['cement_bags']
                   120 bags at Rs 410 a bag is Rs 49,200
  book_truck    -> etawah-transport  got ['cement_bags', 'date', 'site']
                   truck TR-55 for 6 tonnes to Civil Lines Etawah on 12 March

follow up that points at the quote task
  Order CM-902 confirmed from the earlier quote: 120 bags at Rs 410 a bag is Rs 49,200
  same context True  new task True
```

### 6.3 How the Code Works

1. **NEEDS.** Lists the fields each skill may receive.
2. **by_skill.** Maps every skill in every card to the agent that offers it.
3. **new_data_part.** Sends the trimmed payload as structured data.
4. **asyncio.gather.** Sends the quote and the truck booking together.
5. **reference_task_ids.** Lets the confirmation point at the finished quote task.
6. **SimpleRequestContextBuilder.** Loads that referenced task so the depot agent can read it.
7. **SEEN.** Records what each remote agent received so the example can print it.

Look at the fields each agent got. Neither saw the phone number or the budget. The last lines show the confirmation as a new task in the same context that still read the earlier quote.

### 6.4 Try These Changes Yourself

1. Add a labour agent with a skill that needs only the site and the date.
2. Remove the trimming and print what each agent sees now.
3. Send the follow up without the reference. The depot agent finds no earlier quote and no bag count so the call fails with an internal error. Then make the agent reply with a clear message instead.

---

## 7. Common Mistakes

These mistakes leak data or waste time.

### 7.1 Mistakes Teams Make

- Forwarding the whole conversation to every agent.
- Sending independent tasks one after another.
- Giving tasks from the same job different context IDs.
- Repeating old results instead of pointing at the earlier task.
- Delegating a piece with no clear finish.
- Picking agents by name when their skills have changed.

> **Golden Rule**
> 
> Give each delegated piece a clear finish line. An agent cannot know it is done if you never said what done looks like.

---

## 8. Interview Questions

These questions check whether you can delegate well.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is task delegation? | Handing a piece of a job to another agent and taking back its result. |
| How should a host pick an agent? | By the skills listed in its card. |
| What is least context? | Sending only the details a task needs. |
| What does a context ID group? | Every task of one job or conversation. |
| How does a follow up use an earlier task? | It lists that task in its reference task IDs. |
| Which tasks can run at the same time? | Those that do not need each other's results. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Split a job into pieces with clear finishes.
- Pick agents by skill and trim each payload.
- Send independent pieces together.
- Share one context ID across the job.
- Point follow ups at earlier tasks with references.

### 9.2 What Comes Next

Every delegated task moves through states. The next lesson **Task Status and Lifecycle** covers each state and what a client should do in it.

