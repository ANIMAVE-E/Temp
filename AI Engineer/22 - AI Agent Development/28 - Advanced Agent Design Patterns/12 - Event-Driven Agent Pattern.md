# Event-Driven Agent Pattern

*AI Engineer › AI Agent Development › Advanced Agent Design Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-event-driven-agent-pattern

Many agents run on a timer and check for changes every few minutes. This is called polling. It wastes runs when nothing has changed and it reacts late when something has. Short changes between two checks are missed entirely. **The event driven agent pattern** wakes the agent only when something happens. A system publishes an event such as canal gate four opened. The event goes on a queue and the agent handles it. Real event streams are messy. The same event can arrive twice. Events can arrive out of order. A burst of changes can arrive within a minute. A careful event driven agent drops repeats by event id and ignores events older than what it has seen. It also waits for a short quiet window before acting on a burst.

![A canal gate changes. An event is put on a queue. Repeats and old sequences are dropped. The agent waits a short quiet window. It acts once](../images/aad-event-driven-agent-pattern/overview.png)

*Wake on change and handle the mess.*

This lesson covers how event driven agents differ from polling ones. It also covers the three problems of real event streams and how to fix each. A Python example then sends canal gate SMS alerts by polling and by events with and without care.

---

## 1. Understanding Event Driven Agents

These words describe agents that react to events.

- **Event:** A message that says something happened at a certain time.
- **Polling:** Checking for changes on a fixed timer.
- **Event queue:** Where events wait until a handler takes them.
- **Duplicate event:** The same event delivered more than once.
- **Sequence number:** A counter that shows the order of events for one item.
- **Debounce:** Waiting for a quiet window so a burst leads to one action.

> 💡 **Think of It Like This**
> 
> Think of a canal office in Sirsa. One clerk walks to the gates every ten minutes and notes what he sees. He misses a gate that opened and closed between his rounds.
> 
> A better clerk gets a call from the gate keeper each time a gate moves. He ignores a second call about the same move. If a gate keeper calls five times in two minutes he waits until things settle and then informs farmers once.
> 
> **The walking clerk is polling. The calls are events. Waiting until things settle is the debounce.**

---

## 2. A Real Story: Twelve Messages

Sirsa is a district in western Haryana. Its cotton and kinnow farms depend on water from canals of the Bhakra system.

### 2.1 The Setup

A water users association in Sirsa ran an agent that sent SMS alerts when canal gates opened or closed. Farmers used them to plan when to irrigate. President Rajender Godara wanted alerts within minutes of a change. Developer Kavita Beniwal first had the agent poll the gate system every ten minutes.

### 2.2 What Went Wrong

Polling was late by up to ten minutes and missed short openings. Kavita switched to events from the gate system and sent an SMS for each one. The gate system sometimes sent the same event twice and sometimes sent an old event after a newer one.

When a gate was tested it flipped five times in two minutes. Farmers got twelve messages in an hour and one gate ended up shown as open when it was closed.

![The agent reacted to every event. Repeats and late events arrived. Twelve SMS went out in one hour. Farmers read the wrong state](../images/aad-event-driven-agent-pattern/noise.png)

*Events without care made more noise.*

### 2.3 Careful Event Handling

Kavita kept events but added three safeguards.

> 💡 **Step by Step**
> 
> - Each event id was remembered and repeats were dropped.
> - Each gate kept its last sequence number and older events were ignored.
> - A change waited three quiet minutes before an SMS went out.
> - Bursts of flips led to one SMS with the final state.
> - Every event was logged with its id and sequence.
> - A daily check compared alerts with the gate system's own record.

---

## 3. Polling and Events

Each approach has a cost.

![Polling checks every ten minutes and is late and misses short changes. Events wake the agent when something happens and are fast but need care with repeats](../images/aad-event-driven-agent-pattern/compare.png)

*Speed with events needs safeguards.*

| Point | Polling | Events |
|---|---|---|
| Speed | Up to one interval late | Within seconds |
| Wasted runs | Many when nothing changes | None |
| Short changes | Often missed | Seen |
| Repeats and order | Not an issue | Must be handled |
| Setup | Simple | Needs a queue |

> **Golden Rule**
> 
> Treat every event stream as messy. Plan for repeats and late arrivals and bursts from the first day.

---

## 4. Three Safeguards

Each problem has a simple fix.

| Problem | Fix |
|---|---|
| Same event twice | Remember event ids and skip seen ones |
| Old event after a new one | Track the newest sequence per item and skip older |
| Burst of changes | Debounce and act on the final state |

---

## 5. Designing Event Handlers

A few habits keep handlers safe.

- **Small handlers:** One event type per handler.
- **Idempotent actions:** Handling an event twice must cause no harm.
- **Dead letters:** Park events that keep failing.
- **Backpressure:** Slow intake if the agent falls behind.
- **Reconcile:** Compare with the source of truth now and then.

---

## 6. Event Driven Agent in Python

This example has twelve gate events in one hour. One event arrives twice. One arrives after a newer event for the same gate. Gate G2 flips back and forth in a short burst. The code compares polling every ten minutes with reacting to every event and with careful handling. Careful handling drops repeats and old sequences and uses a three minute debounce.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Minutes are simulated so the output is fixed.

```python
EVENTS = [
    {"id": "e1", "minute": 3, "gate": "G4", "seq": 1, "state": "open"},
    {"id": "e2", "minute": 14, "gate": "G4", "seq": 2, "state": "closed"},
    {"id": "e2", "minute": 14, "gate": "G4", "seq": 2, "state": "closed"},
    {"id": "e3", "minute": 22, "gate": "G7", "seq": 1, "state": "open"},
    {"id": "e4", "minute": 24, "gate": "G7", "seq": 2, "state": "closed"},
    {"id": "e5", "minute": 37, "gate": "G9", "seq": 2, "state": "closed"},
    {"id": "e6", "minute": 36, "gate": "G9", "seq": 1, "state": "open"},
    {"id": "e7", "minute": 50, "gate": "G2", "seq": 1, "state": "open"},
    {"id": "e8", "minute": 50, "gate": "G2", "seq": 2, "state": "closed"},
    {"id": "e9", "minute": 51, "gate": "G2", "seq": 3, "state": "open"},
    {"id": "e10", "minute": 51, "gate": "G2", "seq": 4, "state": "closed"},
    {"id": "e11", "minute": 52, "gate": "G2", "seq": 5, "state": "open"},
]
TRUE_FINAL = {"G4": "closed", "G7": "closed", "G9": "closed", "G2": "open"}


def state_at(minute):
    latest = {}
    for e in sorted(EVENTS, key=lambda e: (e["minute"], e["seq"])):
        if e["minute"] <= minute:
            latest[e["gate"]] = e["state"]
    return latest


def polling(every=10, until=60):
    calls = 0
    seen = {}
    sms = []
    for minute in range(0, until + 1, every):
        calls += 1
        for gate, state in state_at(minute).items():
            if seen.get(gate) != state:
                seen[gate] = state
                sms.append(f"m{minute} {gate} {state}")
    return calls, sms, seen


def naive_events():
    calls = 0
    gates = {}
    sms = []
    for e in EVENTS:
        calls += 1
        gates[e["gate"]] = e["state"]
        sms.append(f"m{e['minute']} {e['gate']} {e['state']}")
    return calls, sms, gates


def careful_events(debounce=3):
    seen_ids = set()
    last_seq = {}
    gates = {}
    accepted = []
    for e in EVENTS:
        if e["id"] in seen_ids:
            continue
        seen_ids.add(e["id"])
        if e["seq"] <= last_seq.get(e["gate"], 0):
            continue
        last_seq[e["gate"]] = e["seq"]
        gates[e["gate"]] = e["state"]
        accepted.append(e)
    sms = []
    for i, e in enumerate(accepted):
        later = [x for x in accepted[i + 1:] if x["gate"] == e["gate"]]
        if later and later[0]["minute"] - e["minute"] < debounce:
            continue
        sms.append(f"m{e['minute'] + debounce} {e['gate']} {e['state']}")
    return len(EVENTS), sms, gates


def show(name, result):
    calls, sms, final = result
    wrong = [g for g, s in TRUE_FINAL.items() if final.get(g) != s]
    print(f"{name}")
    print(f"  agent runs {calls}  SMS sent {len(sms)}  wrong final state {wrong or 'none'}")
    print(f"  SMS: {', '.join(sms)}")
    print()


def main():
    show("Polling every 10 minutes", polling())
    show("Event driven with no care", naive_events())
    show("Event driven with dedupe and order and debounce", careful_events())


main()
```

### 6.2 What You Will See

Save the file as event_driven.py and run `python event_driven.py`.

```text
Polling every 10 minutes
  agent runs 7  SMS sent 6  wrong final state none
  SMS: m10 G4 open, m20 G4 closed, m30 G7 closed, m40 G9 closed, m50 G2 closed, m60 G2 open

Event driven with no care
  agent runs 12  SMS sent 12  wrong final state ['G9']
  SMS: m3 G4 open, m14 G4 closed, m14 G4 closed, m22 G7 open, m24 G7 closed, m37 G9 closed, m36 G9 open, m50 G2 open, m50 G2 closed, m51 G2 open, m51 G2 closed, m52 G2 open

Event driven with dedupe and order and debounce
  agent runs 12  SMS sent 5  wrong final state none
  SMS: m6 G4 open, m17 G4 closed, m27 G7 closed, m40 G9 closed, m55 G2 open
```

### 6.3 How the Code Works

1. **EVENTS.** Gate events with ids and minutes and sequence numbers.
2. **polling.** Looks at the gate state every ten minutes.
3. **naive_events.** Sends an SMS for every event as it arrives.
4. **careful_events.** Skips seen ids and old sequences and debounces bursts. The simulation knows every event in advance so it looks ahead three minutes. A live agent starts a short timer for the gate and resets it when a newer event arrives.
5. **show.** Prints runs and SMS and any gate left in the wrong state.

Look at polling. It ran seven times and told farmers about G4 opening seven minutes late. It never saw G7 open briefly. Reacting to every event sent twelve SMS including a repeat. It also left G9 shown as open because the late event came last. Careful handling woke on all twelve events too. Each wake was a cheap check on id and sequence. Only five led to an SMS and every final state was right. In a real agent those five are the only runs that would call the model.

### 6.4 Try These Changes Yourself

1. Set the debounce to 0 and count the SMS for G2.
2. Poll every two minutes and count agent runs.
3. Add a duplicate of e9 and confirm nothing changes.

---

## 7. Common Mistakes

These mistakes make event driven agents noisy or wrong.

### 7.1 Mistakes Teams Make

- Acting on every event with no repeat check.
- Trusting arrival order.
- Sending one alert per flip in a burst.
- Handlers that are not safe to run twice.
- No reconcile against the source of truth.
- Polling fast to fake events and paying for it.

> **Golden Rule**
> 
> Keep the last sequence number for each item. Arrival order is not event order and a late old event can overwrite the truth.

---

## 8. Interview Questions

These questions check whether you understand event driven agents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is wrong with polling? | It is late and wastes runs and misses short changes. |
| How are duplicate events handled? | Remember event ids and skip seen ones. |
| How are out of order events handled? | Keep the last sequence per item and skip older ones. |
| What is debounce? | Waiting for a quiet window so a burst leads to one action. |
| Why make handlers idempotent? | Events may be delivered more than once. |
| Why reconcile? | To catch anything the events missed. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Wake agents on events instead of timers.
- Drop repeats by id.
- Drop old events by sequence.
- Debounce bursts.
- Reconcile now and then.

### 9.2 What Comes Next

Many agents are best drawn as nodes and edges with shared state. The next lesson **Stateful Graph Pattern** covers building agents as graphs.

