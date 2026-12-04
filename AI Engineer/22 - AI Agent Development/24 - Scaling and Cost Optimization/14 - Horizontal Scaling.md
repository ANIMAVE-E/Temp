# Horizontal Scaling

*AI Engineer › AI Agent Development › Scaling and Cost Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-horizontal-scaling

A single server can only grow so far. Buying a bigger machine is called vertical scaling and it soon hits a ceiling. It also leaves one machine whose failure stops everything. **Horizontal scaling** means adding more machines that run the same agent. A load balancer spreads requests across them. To make this work the machines must be stateless. They keep no chat memory or job progress inside themselves. Everything that must survive between requests lives in a shared store and a shared queue. Then each request can land on whichever machine is free. Adding a machine adds capacity and losing one only removes part of it.

![Users reach a load balancer. It spreads requests over several identical agent machines. They keep state in a shared store and job queue. Machines are added as load grows](../images/aad-horizontal-scaling/overview.png)

*More machines instead of a bigger one.*

This lesson covers what makes an agent ready to scale out and the parts it needs. It also covers when to add and remove machines. A Python example then spreads three thousand trader messages over one and four machines with and without a shared store.

---

## 1. Understanding Horizontal Scaling

These words describe growing by adding machines.

- **Vertical scaling:** Moving to a bigger single machine.
- **Horizontal scaling:** Growing by running the same work on extra machines.
- **Load balancer:** The part that spreads requests across machines.
- **Stateless service:** A service that keeps nothing between requests inside itself.
- **Shared store:** A database or cache that every machine reads and writes.
- **Autoscaling:** Adding or removing machines based on load.

> 💡 **Think of It Like This**
> 
> Think of a cotton ginning yard in Khamgaon in the busy season. One large weighbridge can only weigh so many carts. The yard adds more weighbridges side by side and a guard sends each cart to a free one.
> 
> All weighbridges write weights into one shared register. A farmer can return to any bridge and his earlier weight is still on record.
> 
> **The extra weighbridges are horizontal scaling. Their guard is the load balancer. One shared register is the shared store.**

---

## 2. A Real Story: The Forgetful Agent

Khamgaon is a town in Buldhana district of Maharashtra. It is a large cotton trading centre and was once known for its silver market.

### 2.1 The Setup

A cotton traders association in Khamgaon ran an agent that took orders and quotes on chat. In the busy season one server could not keep up. Secretary Manoj Agrawal approved more servers. Developer Swati Deshpande added three more machines behind a load balancer that sent each message to the next machine in turn.

### 2.2 What Went Wrong

Each machine kept chat history in its own memory. A trader's first message went to one machine and the second to another. The second machine knew nothing about the first message and asked the trader to start again. Hundreds of chats lost their thread every hour.

Traders said the new system was worse than the old slow one.

![Chat memory was kept inside each machine. The second message landed on another machine. The agent forgot the first message. Traders repeated their orders](../images/aad-horizontal-scaling/forgot.png)

*Machines with their own memory cannot share work.*

### 2.3 Stateless Machines

Swati moved state out of the machines.

> 💡 **Step by Step**
> 
> - Chat history moved to a shared store keyed by user.
> - Job progress moved to the shared queue and database.
> - Machines kept only short lived caches.
> - Any machine could now serve any message.
> - Machines were added when the queue grew.
> - A machine was drained of work before being removed.

---

## 3. The Shape of a Scaled Agent

A scaled agent has a few standard parts.

![A load balancer sends requests to agent machines 1 and 2 and 3 and all of them read and write one shared store](../images/aad-horizontal-scaling/shape.png)

*Identical machines around shared state.*

| Part | Job |
|---|---|
| Load balancer | Spread requests and skip unhealthy machines |
| Agent machines | Run the same code with no local state |
| Shared store | Hold chat history and sessions |
| Shared queue | Hold background jobs for any worker |
| Health check | Tell the balancer which machines are fine |

In practice the shared store is usually Redis for fast session data and Postgres or another database for anything that must last. Agent frameworks follow the same idea. In LangGraph a checkpointer such as `PostgresSaver` saves the graph state after each step under a `thread_id`. Any machine that receives the next message for that thread loads the state from the database and carries on.

> **Golden Rule**
> 
> Keep chat history and job progress out of the machines. Once state lives in a shared store any machine can serve any request.

---

## 4. When to Add and Remove Machines

Autoscaling follows signals that show load.

- **Queue length:** Jobs waiting longer than a target.
- **Busy workers:** Share of workers in use.
- **Response time:** Slow replies at the p95.
- **Scale in slowly:** Remove machines only after load stays low.
- **Drain first:** Stop new work and finish current work before removal.
- **Real tools:** On Kubernetes the Horizontal Pod Autoscaler adds pods based on CPU or custom metrics. KEDA can scale workers on queue length directly. Cloud services such as AWS Auto Scaling groups do the same for virtual machines.

---

## 5. Limits of Scaling Out

More machines do not fix every limit.

- **Model rate limits:** More machines share the same provider limit.
- **Shared store load:** The store itself must handle all machines.
- **Outside services:** Their limits stay the same.
- **Cost:** Each machine adds to the bill.
- **Sticky sessions:** Sending a user to the same machine helps caches but hides state problems.
- **Long streams:** A streamed reply or a websocket stays tied to one machine until it ends. Draining must wait for these to finish or the user sees a cut off answer.

---

## 6. Horizontal Scaling in Python

This example spreads 3000 messages from 300 traders across machines in turn. Each message checks whether the agent remembers the trader. With memory inside each machine a later message may reach a machine that never saw the trader. With a shared store every machine remembers. The example also turns off one machine halfway through to compare one machine with four.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The shared store is a plain dictionary standing in for a database or cache.

```python
import itertools
import random

CHATS_PER_MACHINE = 150


class Machine:
    def __init__(self, name):
        self.name = name
        self.local = {}
        self.up = True


class SharedStore:
    def __init__(self):
        self.data = {}


def handle(machine, user, store):
    memory = store.data if store is not None else machine.local
    had = user in memory
    memory[user] = memory.get(user, 0) + 1
    return had


def run(n_machines, shared, messages, fail_at=None):
    machines = [Machine(f"m{i + 1}") for i in range(n_machines)]
    store = SharedStore() if shared else None
    ring = itertools.cycle(range(n_machines))
    lost = served = dropped = 0
    seen = set()
    for i, user in enumerate(messages):
        if fail_at is not None and i == fail_at:
            machines[0].up = False
        live = [m for m in machines if m.up]
        if not live:
            dropped += 1
            continue
        m = machines[next(ring)]
        while not m.up:
            m = machines[next(ring)]
        had = handle(m, user, store)
        if user in seen and not had:
            lost += 1
        seen.add(user)
        served += 1
    return served, lost, dropped


def main():
    rng = random.Random(10)
    users = [f"trader{i}" for i in range(300)]
    messages = [rng.choice(users) for _ in range(3000)]
    print("Capacity")
    for n in (1, 2, 4, 8):
        word = "machine " if n == 1 else "machines"
        print(f"  {n} {word}  about {n * CHATS_PER_MACHINE} chats at once")
    print()
    print("3000 messages from 300 traders spread round robin")
    print("setup                          served  lost context  dropped")
    rows = [
        ("1 machine memory inside", run(1, False, messages)),
        ("4 machines memory inside", run(4, False, messages)),
        ("4 machines shared store", run(4, True, messages)),
        ("1 machine fails halfway", run(1, True, messages, fail_at=1500)),
        ("4 machines one fails halfway", run(4, True, messages, fail_at=1500)),
    ]
    for label, (served, lost, dropped) in rows:
        print(f"{label:<30} {served:>6}  {lost:>12}  {dropped:>7}")


main()
```

### 6.2 What You Will See

Save the file as horizontal_scaling.py and run `python horizontal_scaling.py`.

```text
Capacity
  1 machine   about 150 chats at once
  2 machines  about 300 chats at once
  4 machines  about 600 chats at once
  8 machines  about 1200 chats at once

3000 messages from 300 traders spread round robin
setup                          served  lost context  dropped
1 machine memory inside          3000             0        0
4 machines memory inside         3000           797        0
4 machines shared store          3000             0        0
1 machine fails halfway          1500             0     1500
4 machines one fails halfway     3000             0        0
```

### 6.3 How the Code Works

1. **Machine.** Has its own local memory and an up flag.
2. **SharedStore.** One dictionary used by every machine.
3. **handle.** Checks whether the trader is remembered and records the message.
4. **run.** Sends messages round robin and skips machines that are down.
5. **main.** Compares local memory and shared store and failure cases.

Look at the table. Four machines with memory inside lost context on 797 messages. The same four machines with a shared store lost none. When the only machine failed halfway 1500 messages were dropped. With four machines one failure dropped nothing because the others took over.

### 6.4 Try These Changes Yourself

1. Send each trader always to the same machine and compare lost context.
2. Fail two of the four machines and see what happens.
3. Count messages each machine served.

---

## 7. Common Mistakes

These mistakes break agents when they scale out.

### 7.1 Mistakes Teams Make

- Keeping chat history in machine memory.
- Keeping job progress in machine memory.
- Removing machines with jobs still running.
- Forgetting the model rate limit is shared.
- No health checks on machines.
- Scaling in as quickly as scaling out.

> **Golden Rule**
> 
> Remember that every machine shares the same model rate limit. Adding machines adds compute but not model quota.

---

## 8. Interview Questions

These questions check whether you understand horizontal scaling.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is horizontal scaling? | Adding more machines that run the same work. |
| Why must machines be stateless? | So no request depends on one particular machine. |
| Where does chat history go? | A shared store. |
| What does a load balancer do? | Spreads requests and skips unhealthy machines. |
| What should happen before removing a machine? | Drain its work. |
| What does scaling out not fix? | Shared limits like model rate limits. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Add machines instead of a bigger one.
- Keep machines stateless.
- Use a shared store and queue.
- Scale on queue length and response time.
- Drain before removing.

### 9.2 What Comes Next

Even many machines can be flooded. The next lesson **Backpressure** covers slowing intake when the system is full.

