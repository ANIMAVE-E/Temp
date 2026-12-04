# Agent Coordination

*AI Engineer › AI Agent Development › Multi-Agent Systems Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-agent-coordination

Agents in a team often need the same things at the same time. Two agents may want one truck or the same time slot. Both may also try to do the same task. Some steps must also wait for others. **Agent coordination** is how a team avoids clashing over shared resources and keeps its steps in the right order. Good messages do not solve this alone. Two agents can each read that a truck is free and both book it. Two agents can each hold half of what the other needs and wait forever. Coordination rules prevent both.

![Two village agents ask a claim board in code for gang K1. The board gives K1 to Kerogodu and tells Basaralu to try K2](../images/aad-agent-coordination/overview.png)

*One place in code decides who holds each resource.*

This lesson covers how agents claim shared resources and how to avoid deadlocks. You will also see other tools for keeping a team in step. A Python example then shows a double booking and a deadlock and the rules that fix each one.

---

## 1. Understanding Coordination

These words describe how agents share resources and timing.

- **Shared resource:** Something only one agent can use at a time such as a truck or a slot.
- **Claim:** A request to hold a resource that succeeds only if nobody else holds it.
- **Lease:** A claim that ends by itself after a set time.
- **Double booking:** Two agents both believing they hold the same resource.
- **Deadlock:** Agents each holding something the other needs so none can move on.
- **Fixed order:** A rule that every agent claims resources in the same sequence.
- **Timeout:** A limit on how long an agent waits before it gives up and releases what it holds.

> 💡 **Think of It Like This**
> 
> Think of a village near Mandya with one jaggery unit and one bullock cart for hire. Farmers write their names on a board outside the unit for crushing time. The first name for a slot gets it. A name that does not turn up by 9 AM is wiped off.
> 
> The elders also made one rule. Book the crushing slot first and the cart second. Nobody may hold the cart while waiting for a slot.
> 
> **The board is the claim board and writing a name is a claim. Wiping it at 9 AM is a lease. Booking the slot before the cart is a fixed order that prevents deadlock.**

---

## 2. A Real Story: The Cane That Dried in the Field

Mandya is called the sugar bowl of Karnataka. Cane must reach the mill soon after cutting because it loses weight as it dries and farmers are paid by weight.

### 2.1 The Setup

A sugar mill near Mandya planned harvests with one agent for each group of villages. Cane manager Ramesh Gowda wanted cutting gangs and trucks and crushing slots booked without phone calls. Developer Kavitha Swamy let each agent read the bookings list and add its own bookings.

### 2.2 What Went Wrong

The Kerogodu agent and the Basaralu agent both read that cutting gang K1 was free on 14 January. Both booked it. The gang went to Kerogodu and the Basaralu farmers waited four days for another gang.

A worse problem came at night. One loading agent held crushing slot S3 and waited for truck T7. Another held truck T7 and waited for slot S3. Neither gave way and cut cane sat in the fields for ten hours losing weight.

![Both village agents see K1 free so gang K1 is booked twice. The Basaralu cane waits four days](../images/aad-agent-coordination/double-booking.png)

*Reading and then writing left a gap where both agents saw the same free gang.*

### 2.3 Adding Coordination Rules

Kavitha moved bookings into a claim board in code.

> 💡 **Step by Step**
> 
> - A claim checks and books in one step so two agents cannot both succeed.
> - Every claim carries a lease and ends by itself if the agent does not confirm it.
> - Agents always claim the crushing slot first and the truck second.
> - An agent that waits too long releases what it holds and tries again later.
> - The board logs every claim so Ramesh can see who holds what.

---

## 3. Claiming Shared Resources

The cause of double booking is a gap between checking and booking. A claim closes that gap.

- **Check and book together:** The claim board answers yes and records the holder in one step.
- **Use leases:** A claim should end on its own if the agent crashes or forgets.
- **Release when done:** An agent frees the resource as soon as its work is finished.
- **Offer the next option:** A refused claim can suggest another resource such as gang K2.

The claim board must be ordinary code or a database feature. A model should never be the thing that remembers who holds a truck. In a real system the check and the booking happen in one atomic step. A database can do this with a unique constraint or an update that only succeeds when the holder is still empty. Redis does it with `SET key value NX PX 30000` which sets the key only if it does not exist and expires it after 30 seconds. That expiry is the lease.

> **Golden Rule**
> 
> Keep claims and locks in code. Never ask a model to remember who holds a resource.

---

## 4. Avoiding Deadlocks

Four conditions must all hold for a deadlock. Each resource can be held by only one agent. Agents hold what they have while waiting for more. Nobody can take a resource away from its holder. And the waits form a circle where A waits for B and B waits for A. Claiming in different orders is what usually creates that circle. Break any one condition and the deadlock cannot happen.

![Agent A holds slot S3 and waits for truck T7. Agent B holds truck T7 and waits for slot S3. Neither moves](../images/aad-agent-coordination/deadlock.png)

*Each agent is waiting for the other. Nothing inside the loop can break it.*

| Fix | How It Works | Condition It Breaks | Cost |
|---|---|---|---|
| Fixed order | Every agent claims slot before truck | The circle of waits | Needs one agreed order for all resources |
| Timeout and release | An agent that waits too long gives up what it holds | Nobody can take a resource away | Some work is retried |
| Claim all at once | Ask for slot and truck together or get neither | Holding while waiting | Harder when resources are many |

A fixed order is the simplest fix. If every agent claims the slot first nobody can hold the truck while waiting for a slot.

---

## 5. Other Coordination Tools

Shared resources are only one part of coordination. These tools handle the rest.

- **Task claiming:** Agents claim tasks from a shared list so two agents never do the same task.
- **Waiting on events:** An agent starts only after an event such as cane cut is posted.
- **Barriers:** A step waits until every agent in a group has finished its part.
- **One coordinator in code:** A small service that holds claims and events for the whole team.

---

## 6. Coordinate Agents in Python

This example runs two problems. First two village agents book a cutting gang with and without claims. Then two loading agents need a slot and a truck in any order and in a fixed order. The claim board is plain Python.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
MAX_ROUNDS = 5
ORDER = {"slot": 0, "truck": 1}


class Board:
    def __init__(self):
        self.holder = {}

    def claim(self, resource, agent):
        if self.holder.get(resource, agent) != agent:
            return False
        self.holder[resource] = agent
        return True

    def release(self, agent):
        self.holder = {r: a for r, a in self.holder.items() if a != agent}


def book_gang(use_claims):
    booked, board = {}, Board()
    seen_free = {agent: [g for g in ["Gang K1", "Gang K2"] if g not in booked] for agent in ["Kerogodu agent", "Basaralu agent"]}
    for agent, free in seen_free.items():
        for gang in free:
            if not use_claims or board.claim(gang, agent):
                booked.setdefault(gang, []).append(agent)
                break
    return booked


def load_cane(fixed_order):
    needs = {"agent A": ["slot S3", "truck T7"], "agent B": ["truck T7", "slot S3"]}
    if fixed_order:
        needs = {a: sorted(n, key=lambda r: ORDER[r.split()[0]]) for a, n in needs.items()}
    board, held, done, log = Board(), {a: [] for a in needs}, [], []
    for rnd in range(1, MAX_ROUNDS + 1):
        for agent, want in needs.items():
            if agent in done:
                continue
            nxt = next(r for r in want if r not in held[agent])
            if board.claim(nxt, agent):
                held[agent].append(nxt)
                log.append(f"round {rnd}  {agent} claims {nxt}")
                if len(held[agent]) == len(want):
                    log.append(f"round {rnd}  {agent} loads cane and releases {' and '.join(held[agent])}")
                    board.release(agent)
                    held[agent] = []
                    done.append(agent)
            else:
                log.append(f"round {rnd}  {agent} waits for {nxt} while holding {', '.join(held[agent]) or 'nothing'}")
        if len(done) == len(needs):
            return log, "both loads moved"
    return log, f"stuck after {MAX_ROUNDS} rounds because each agent holds what the other needs"


for name, flag in [("no claims", False), ("claims", True)]:
    booked = book_gang(flag)
    print(f"== cutting gang for 14 January with {name}")
    for gang, agents in booked.items():
        print(f"  {gang}: {' and '.join(agents)}{'  DOUBLE BOOKED' if len(agents) > 1 else ''}")
    print()
for name, flag in [("any order", False), ("slot before truck", True)]:
    log, outcome = load_cane(flag)
    print(f"== mill slot and truck with {name}")
    for line in log:
        print(f"  {line}")
    print(f"  result: {outcome}")
    print()
```

### 6.2 What You Will See

Save the file as cane_coordination.py and run `python cane_coordination.py`.

```text
== cutting gang for 14 January with no claims
  Gang K1: Kerogodu agent and Basaralu agent  DOUBLE BOOKED

== cutting gang for 14 January with claims
  Gang K1: Kerogodu agent
  Gang K2: Basaralu agent

== mill slot and truck with any order
  round 1  agent A claims slot S3
  round 1  agent B claims truck T7
  round 2  agent A waits for truck T7 while holding slot S3
  round 2  agent B waits for slot S3 while holding truck T7
  round 3  agent A waits for truck T7 while holding slot S3
  round 3  agent B waits for slot S3 while holding truck T7
  round 4  agent A waits for truck T7 while holding slot S3
  round 4  agent B waits for slot S3 while holding truck T7
  round 5  agent A waits for truck T7 while holding slot S3
  round 5  agent B waits for slot S3 while holding truck T7
  result: stuck after 5 rounds because each agent holds what the other needs

== mill slot and truck with slot before truck
  round 1  agent A claims slot S3
  round 1  agent B waits for slot S3 while holding nothing
  round 2  agent A claims truck T7
  round 2  agent A loads cane and releases slot S3 and truck T7
  round 2  agent B claims slot S3
  round 3  agent B claims truck T7
  round 3  agent B loads cane and releases slot S3 and truck T7
  result: both loads moved
```

### 6.3 How the Code Works

1. **Board.** The claim board. A claim succeeds only if nobody else holds the resource and release frees everything an agent holds.
2. **book_gang.** Both agents first see the same free gangs. Without claims both book K1. With claims the second agent moves to K2.
3. **load_cane.** Each round every agent tries to claim its next resource or waits while holding what it has.
4. **ORDER.** The fixed order that sorts every agent's needs so the slot comes first.

Look at the any order run. From round 2 each agent waits for what the other holds until the rounds run out. With slot before truck agent B waits while holding nothing. Agent A finishes and releases and then B moves its load.

### 6.4 Try These Changes Yourself

1. Add a third village agent and a third gang and check that every gang has one agent.
2. Add a timeout so an agent that waits two rounds lets go of its claims.
3. Change load_cane so an agent claims both resources at once or neither.

---

## 7. Common Mistakes

Coordination bugs rarely show up in tests with one agent.

### 7.1 Mistakes Teams Make

- Checking that a resource is free and booking it in two separate steps.
- Claims with no lease that stay forever after a crash.
- Letting agents claim resources in any order.
- Waiting forever with no timeout.
- Asking a model to track who holds what.
- Testing with one agent so clashes never happen.

> **Golden Rule**
> 
> Make every agent claim shared resources in the same order. A fixed order removes the most common deadlock.

---

## 8. Interview Questions

These questions check whether you can keep a team of agents in step.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What causes double booking? | A gap between checking a resource and booking it. |
| How does a claim prevent it? | It checks and books in one step so only one agent succeeds. |
| What is a lease? | A claim that ends by itself after a set time. |
| What is a deadlock? | Agents each holding what another needs so none can move on. |
| How do you prevent deadlocks? | Claim in a fixed order or use timeouts or claim everything at once. |
| Where should claims live? | In code or a database and never in a model's memory. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Claims check and book in one step.
- Leases free resources that are forgotten.
- A fixed order of claims prevents deadlocks.
- Timeouts free resources that an agent holds past its limit.
- Coordination belongs in code and not in prompts.

### 9.2 What Comes Next

Once agents finish their parts the results must be joined. The next lesson **Aggregating Agent Results** shows how to combine them into one answer.

