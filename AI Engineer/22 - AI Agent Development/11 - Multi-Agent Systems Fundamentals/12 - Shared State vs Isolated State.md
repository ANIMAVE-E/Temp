# Shared State vs Isolated State

*AI Engineer › AI Agent Development › Multi-Agent Systems Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-shared-state-vs-isolated-state

Agents in a team need facts from each other. There are two basic ways to give them those facts. With **shared state** every agent reads and writes one common store. With **isolated state** each agent keeps its own data and others learn about changes only through messages. Shared state is easy to use and easy to damage. Two agents can overwrite each other without knowing it. Isolated state is safer but it can go stale quietly. An agent can work from a copy that changed hours ago. Most real systems use a mix with clear rules about who may write what.

![Two rows. In shared state the order agent and production agent both write to one store. In isolated state the order agent and the production agent each keep their own copy and a message passes between them](../images/aad-shared-state-vs-isolated-state/overview.png)

*One store that everyone writes or separate copies kept in step by messages.*

This lesson compares the two designs and the failures each one invites. You will then see a safer middle path with field owners and version numbers. A Python example runs one order change through three designs and shows which one keeps the right quantity.

---

## 1. Understanding State in a Team

These words describe how agents hold and share facts.

- **State:** The facts a system holds while it works such as an order and its quantity.
- **Shared state:** One common store open to every agent for reading and writing.
- **Isolated state:** Separate data for each agent kept apart from the others.
- **Lost update:** A change that disappears because another agent wrote over it.
- **Stale read:** Working from data that has changed since it was read.
- **Field owner:** The one agent allowed to change a field.
- **Version number:** A counter that goes up with every write so old reads can be spotted.

> 💡 **Think of It Like This**
> 
> Think of a family weaving unit in Karur. One order register lies on the office table and anyone can write in it. One evening the son changes an order from 5,000 to 8,000 sheets. His father had copied the morning page into his notebook. Later the father writes the old figure back from his notebook while adding his loom plan.
> 
> After that the family made two rules. Only the son writes quantities and only the father writes loom plans. Every page also gets a number and a change written from an old page number is not allowed.
> 
> **The register is shared state and the father's notebook is an isolated copy. Writing back the old figure loses the son's change. The two rules are field owners and the page number is a version.**

---

## 2. A Real Story: The Order That Shrank Back

Karur in Tamil Nadu exports home textiles such as bedsheets and towels to buyers across Europe and America.

### 2.1 The Setup

A home textile exporter in Karur ran orders with a team of agents. Owner Palanisamy Murugesan wanted every change from a buyer to reach the looms the same day. Developer Divya Shanmugam gave the agents one shared store for each order. Every agent read the whole order and wrote the whole order back.

### 2.2 What Went Wrong

A buyer in Germany raised an order of cotton bedsheets from 5,000 to 8,000 pieces. The order agent wrote 8,000 to the store. A few seconds earlier the production agent had read the order at 5,000. It finished its loom plan and wrote the whole order back with 5,000 in it.

Nobody noticed. The looms wove 5,000 sheets and the shortfall of 3,000 was found during packing. Those sheets had to go by air to meet the date and the extra freight cost about Rs 4.5 lakh.

![The production agent reads 5,000. Then the order agent writes 8,000. Next the production agent writes back 5,000 and the order ends 3,000 bedsheets short](../images/aad-shared-state-vs-isolated-state/lost-update.png)

*Both writes succeeded. The second one quietly undid the first.*

### 2.3 Adding Rules to the Store

Divya kept the shared store and changed how writes worked.

> 💡 **Step by Step**
> 
> - Every field got one owner. Only the order agent could change quantity and ship date.
> - Agents now wrote only the fields they owned instead of the whole order.
> - Each write carried the version number the agent had read.
> - A write based on an old version was refused and the agent had to read again.
> - Buyer details stayed in the order agent's own data and were never put in the shared store.

---

## 3. Two Ways to Hold State

Each design makes some things easy and other things risky.

| Aspect | Shared State | Isolated State |
|---|---|---|
| Getting a fact | Read it from the store | Wait for a message or ask |
| Source of truth | One place | Many copies |
| Main risk | Agents overwrite each other | Agents work from old copies |
| Privacy | Every agent sees everything | Each agent sees only its own data |
| Coupling | Agents depend on the store's layout | Agents depend only on messages |
| Common use | Graph frameworks with one state object | Separate services that talk by messages |

You met shared state in **Nodes, Edges and State Graphs** where a graph passes one state object between nodes. The same risks apply when several agents update that object. LangGraph guards part of this for you. Each key in the state can have a reducer such as `operator.add` that merges updates instead of replacing them. If two nodes running in the same step write one plain key with no reducer the graph raises an `InvalidUpdateError` instead of silently keeping one value. Writes in separate steps still replace each other so field owners still matter.

---

## 4. A Safer Middle Path

A few rules keep most of the ease of shared state while removing its worst failures.

![A write request first checks whether the writer owns the field. If not the field is dropped. Then it checks whether the version is still current. If not it is refused so the agent reads again. If yes it is saved and the version goes up](../images/aad-shared-state-vs-isolated-state/safe-write.png)

*Two checks stop most lost updates.*

- **Field owners:** Each field has exactly one agent that may change it. Others read it.
- **Write only what you own:** Never write back a whole record you read earlier.
- **Version checks:** Refuse a write based on an old version and make the agent read again.
- **Append only logs:** For history record each change as a new entry instead of editing old ones.
- **Keep private data isolated:** Data only one agent needs stays in that agent's own state.

> **Golden Rule**
> 
> Give every shared field exactly one writer. Others may read it but only its owner may change it.

---

## 5. When to Choose Which

The right mix depends on how tightly the agents work together.

- **Choose shared state:** When agents work on one task in a fixed order and need the same facts often.
- **Choose isolated state:** When agents are owned by different teams or hold private data.
- **Mix them:** Share the few facts every agent needs and keep the rest isolated with messages for changes.

Isolated agents still need a way to hear about changes. That is the subject of the next lesson.

---

## 6. Compare Three Designs in Python

This example runs one buyer change through three designs. First a shared store with no rules and then isolated copies with no message. Last a shared store with field owners and version checks. It prints each write and the final order.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
import copy

OWNERS = {"qty": "order agent", "ship_by": "order agent", "loom_plan": "production agent"}


def fresh():
    return {"version": 1, "order": {"id": "KR-552", "item": "cotton bedsheet", "qty": 5000, "ship_by": "20 Feb", "loom_plan": None}}


def write(store, agent, changes, based_on, guarded, log):
    if guarded:
        if based_on != store["version"]:
            log.append(f"{agent:<17} write refused: read version {based_on} but store is at {store['version']}")
            return False
        changes = {k: v for k, v in changes.items() if OWNERS.get(k) == agent}
    store["order"].update(changes)
    store["version"] += 1
    log.append(f"{agent:<17} wrote {', '.join(f'{k}={v}' for k, v in changes.items())}")
    return True


def production_plan(order):
    return {**order, "loom_plan": f"{order['qty']} pieces on {order['qty'] // 1000 + 1} looms"}


def shared(guarded):
    store, log = fresh(), []
    view = copy.deepcopy(store)
    log.append(f"{'production agent':<17} read qty={view['order']['qty']} at version {view['version']}")
    write(store, "order agent", {"qty": 8000}, store["version"], guarded, log)
    if not write(store, "production agent", production_plan(view["order"]), view["version"], guarded, log):
        view = copy.deepcopy(store)
        log.append(f"{'production agent':<17} read again qty={view['order']['qty']} at version {view['version']}")
        write(store, "production agent", production_plan(view["order"]), view["version"], guarded, log)
    return store["order"], log


def isolated():
    order_state, production_state, log = fresh()["order"], fresh()["order"], []
    order_state["qty"] = 8000
    log.append(f"{'order agent':<17} changed its own copy to qty=8000 and sent no message")
    production_state = production_plan(production_state)
    log.append(f"{'production agent':<17} planned from its own copy qty={production_state['qty']}")
    return {**order_state, "loom_plan": production_state["loom_plan"]}, log


for name, fn in [("shared with no rules", lambda: shared(False)),
                 ("isolated with no message", isolated),
                 ("shared with owners and versions", lambda: shared(True))]:
    order, log = fn()
    print(f"== {name}")
    for line in log:
        print(f"  {line}")
    planned = int(order["loom_plan"].split()[0])
    verdict = "matches the buyer" if order["qty"] == 8000 and planned == 8000 else "WRONG"
    print(f"  final  qty={order['qty']}  loom_plan={order['loom_plan']}  {verdict}")
    print()
```

### 6.2 What You Will See

Save the file as bedsheet_state.py and run `python bedsheet_state.py`.

```text
== shared with no rules
  production agent  read qty=5000 at version 1
  order agent       wrote qty=8000
  production agent  wrote id=KR-552, item=cotton bedsheet, qty=5000, ship_by=20 Feb, loom_plan=5000 pieces on 6 looms
  final  qty=5000  loom_plan=5000 pieces on 6 looms  WRONG

== isolated with no message
  order agent       changed its own copy to qty=8000 and sent no message
  production agent  planned from its own copy qty=5000
  final  qty=8000  loom_plan=5000 pieces on 6 looms  WRONG

== shared with owners and versions
  production agent  read qty=5000 at version 1
  order agent       wrote qty=8000
  production agent  write refused: read version 1 but store is at 2
  production agent  read again qty=8000 at version 2
  production agent  wrote loom_plan=8000 pieces on 9 looms
  final  qty=8000  loom_plan=8000 pieces on 9 looms  matches the buyer
```

### 6.3 How the Code Works

1. **OWNERS.** Which agent may change each field.
2. **write.** With guards on it refuses an old version and keeps only owned fields. With guards off it writes everything.
3. **shared.** The production agent reads first and the order agent changes the quantity in between. A refused write makes the production agent read again.
4. **isolated.** Each agent has its own copy and the order agent sends no message.

Look at the first design. The production agent's write put 5,000 back. In the isolated design the store said 8,000 while the loom plan said 5,000. Only the last design refused the old write and planned 8,000 pieces.

### 6.4 Try These Changes Yourself

1. Turn off only the version check and see whether field owners alone prevent the problem.
2. Make the order agent send a message in the isolated design and update the production copy.
3. Add a ship date change by the production agent and see the owner rule drop it.

---

## 7. Common Mistakes

State mistakes are hard to see because every write looks successful.

### 7.1 Mistakes Teams Make

- Reading a whole record and writing it all back later.
- Letting any agent change any field.
- Writing without checking that the data is still current.
- Putting private data in a store every agent can read.
- Keeping isolated copies with no way to hear about changes.
- Testing with one agent at a time so overlapping writes never happen.

> **Golden Rule**
> 
> Test state with agents writing close together. Lost updates only appear when two writes overlap.

---

## 8. Interview Questions

These questions check whether you can design state for a team of agents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is shared state? | One store that all agents can read and change. |
| What is isolated state? | Separate data for each agent with changes sent as messages. |
| What is a lost update? | A change wiped out by another agent writing over it. |
| How do version numbers help? | A write based on an old version is refused. |
| What is a field owner? | The one agent allowed to change a field. |
| When is isolated state better? | When agents hold private data or belong to different teams. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Shared state is easy to read and easy to overwrite.
- Isolated state is safe and can go stale.
- Give every shared field one owner.
- Write only owned fields and check versions.
- Keep private data in isolated state.

### 9.2 What Comes Next

Isolated agents learn about changes through messages. The next lesson **Agent Communication** shows how agents should talk to each other.

