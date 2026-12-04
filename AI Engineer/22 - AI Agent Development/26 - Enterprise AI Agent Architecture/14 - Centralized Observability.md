# Centralized Observability

*AI Engineer › AI Agent Development › Enterprise AI Agent Architecture* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-centralized-observability

One team can watch its own agent with its own tools. An enterprise has many teams and many agents that hand work to each other. If each team logs in its own format to its own tool then a problem that crosses teams cannot be traced. One team calls the run id traceId and another calls it request. Costs cannot be compared and personal data leaks into logs nobody reviews. **Centralized observability** gives every team the same telemetry path. Agents send events to a shared collector. The collector maps them to one schema with fixed field names such as team and run id and agent and version. It masks personal data and rejects events that miss required fields. Events land in one store with access rules. Each team gets its own views while the platform team sees the whole company.

![Every team's agents emit events. A shared collector maps them to one schema. It masks personal data and checks fields. Events go to one store with access rules. There are team views and a company view](../images/aad-centralized-observability/overview.png)

*Many teams and one way to see.*

This lesson covers the shared schema and the collector and how to run telemetry for many teams. A Python example then joins one delivery run across three teams that logged it in three different ways.

---

## 1. Understanding Central Observability

These words describe shared telemetry for a whole organisation.

- **Telemetry pipeline:** The path events take from agents to storage and screens.
- **Collector:** A service that receives events and cleans and forwards them.
- **Shared schema:** Fixed field names that every team uses.
- **Cost attribution:** Splitting spend by team and agent and tenant.
- **Sampling:** Keeping only some detailed traces to save storage.
- **Telemetry access:** Rules about who may read which events.

> 💡 **Think of It Like This**
> 
> Think of a transport company in Koderma with branches that each kept trip books in their own style. One wrote the truck number first and another wrote the date first. Head office could never follow one load from booking to delivery.
> 
> Then head office printed one trip form for all branches. Every branch filled the same columns and sent the forms to one office.
> 
> **The printed form is the shared schema. The head office desk that receives forms is the collector. Following one load across branches is a cross team trace.**

---

## 2. A Real Story: Three Tools and One Load

Koderma is a district in Jharkhand known as a gateway to the state. It has long been a centre of the mica trade and sits on a busy highway for trucks.

### 2.1 The Setup

A logistics group in Koderma ran a booking agent and a dispatch agent and a billing agent. Each was built by a different team with its own logging tool. Operations director Mukesh Yadav wanted bookings confirmed and trucks assigned within the hour. Platform engineer Puja Kumari was asked to help when things went wrong.

### 2.2 What Went Wrong

Customers started getting quotes and then no truck. Booking logs said handed to dispatch. Dispatch logs used a different id and billing used a third. It took three days to match them by time and guesswork and find that dispatch was retrying in a loop because no trucks were free.

While digging Puja also found customer phone numbers in plain text in the booking logs.

![Three teams used three log tools. Ids were named differently. A cross team failure could not be joined. It took three days to find a truck shortage](../images/aad-centralized-observability/split.png)

*Separate views hid one simple cause.*

### 2.3 One Telemetry Path

Puja set up a shared collector for all teams.

> 💡 **Step by Step**
> 
> - All teams agreed on one event schema with fixed field names.
> - The collector mapped each team's old field names into the schema.
> - Phone numbers were masked in the collector.
> - Events without a run id or version were rejected and reported to the team.
> - Every event carried tokens so costs could be split by team.
> - Teams saw their own events while the platform team saw all.

---

## 3. The Shared Schema

A small set of fixed fields makes events joinable.

![The shared event schema holds the owning team plus a run id and the agent with its version and the step and duration and tokens and tenant](../images/aad-centralized-observability/schema.png)

*Same names in every team.*

| Field | Why It Matters |
|---|---|
| team | Owner of the event and the cost |
| run_id | Joins one task across teams |
| agent and version | Ties problems to a release |
| step and duration | Shows where time goes |
| tokens | Feeds cost reports |
| tenant | Supports customer level views and isolation |

> **Golden Rule**
> 
> Pass the same run id from agent to agent across every handoff. A run id that changes at a team boundary breaks the trace exactly where problems hide.

---

## 4. Duties of the Collector

Doing these jobs once in the collector beats doing them in every team.

- **Map fields:** Turn old names into the shared schema during migration.
- **Mask data:** Remove phone numbers and IDs before storage.
- **Validate:** Reject events missing required fields and tell the owner.
- **Sample:** Keep every error trace and only some normal ones.
- **Route:** Send audit events to the audit store and the rest to telemetry.

### 4.1 Standard Tools for the Collector

Most companies do not write this collector from scratch. The **OpenTelemetry Collector** is an open source service that receives traces and metrics and logs from many sources. Its processors can rename attributes and drop or hash sensitive fields and sample traces. Its exporters then send the data to the store the company has chosen. OpenTelemetry also publishes semantic conventions for generative AI. These are standard attribute names under the `gen_ai` prefix for things such as the model name and input and output token counts. Using a published convention means a new team does not have to invent field names at all.

The run id problem also has a standard answer. The W3C Trace Context format carries a trace id in a `traceparent` header. When one agent calls another over HTTP or puts a job on a queue it passes this header along. The receiving agent continues the same trace instead of starting a new one. Queues need the header copied into message attributes by hand because they do not carry HTTP headers.

Keeping every error trace needs care. A simple sampler decides at the start of a request whether to keep it, before anyone knows if it will fail. Keeping all failures needs **tail sampling**. The collector holds the spans of a trace for a short time and decides once the trace is complete. This costs memory in the collector, so the hold time and the share of normal traces kept are settings the platform team must tune.

---

## 5. Running Telemetry for Many Teams

Shared data needs shared rules.

| Rule | Reason |
|---|---|
| Teams read their own events by default | Limits exposure of other teams' data |
| Platform team reads all | Needed for cross team incidents |
| Retention by kind | Detailed traces short and summaries long |
| Cost per team visible to all | Encourages careful use |
| Schema changes reviewed | Keeps dashboards working |

---

## 6. Central Observability in Python

This example takes seven events from three teams. Each team uses different field names for the same ideas. A collector maps them into one schema and masks phone numbers. It rejects an event with no run id or version. It then prints one run across all three teams in the order the collector received them with a total. Finally it splits model cost by team.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The price per thousand tokens is a made up figure.

```python
import re
from collections import defaultdict

RAW = [
    ("booking", {"traceId": "R-88", "agent": "booking-bot", "ver": "4", "step": "quote", "ms": 900, "tok": 1200, "msg": "quote for 9876543210"}),
    ("booking", {"traceId": "R-88", "agent": "booking-bot", "ver": "4", "step": "hand to dispatch", "ms": 120, "tok": 0, "msg": "sent"}),
    ("dispatch", {"request": "R-88", "bot": "dispatch-bot", "version": "2", "action": "pick truck", "duration_s": 6.4, "tokens": 2600, "note": "no truck free"}),
    ("dispatch", {"request": "R-88", "bot": "dispatch-bot", "version": "2", "action": "retry pick truck", "duration_s": 7.1, "tokens": 2700, "note": "no truck free"}),
    ("billing", {"run": "R-88", "name": "billing-bot", "v": "1", "op": "hold invoice", "elapsed": 300, "usage": 400, "text": "waiting for truck"}),
    ("billing", {"run": "R-91", "name": "billing-bot", "v": "1", "op": "send invoice", "elapsed": 250, "usage": 380}),
    ("dispatch", {"bot": "dispatch-bot", "action": "pick truck", "duration_s": 2.0, "tokens": 900}),
]

MAPPING = {
    "booking": {"run_id": "traceId", "agent": "agent", "version": "ver", "step": "step", "tokens": "tok", "text": "msg",
                "ms": lambda e: e["ms"]},
    "dispatch": {"run_id": "request", "agent": "bot", "version": "version", "step": "action", "tokens": "tokens", "text": "note",
                 "ms": lambda e: round(e["duration_s"] * 1000)},
    "billing": {"run_id": "run", "agent": "name", "version": "v", "step": "op", "tokens": "usage", "text": "text",
                "ms": lambda e: e["elapsed"]},
}

REQUIRED = ("team", "run_id", "agent", "version", "step")
PHONE = re.compile(r"\b\d{10}\b")
PRICE_PER_1K = 1.5


def collect(team, event):
    m = MAPPING[team]
    out = {"team": team}
    for field, source in m.items():
        if callable(source):
            out[field] = source(event)
        else:
            out[field] = event.get(source)
    if out.get("text"):
        out["text"] = PHONE.sub("[phone]", out["text"])
    missing = [f for f in REQUIRED if not out.get(f)]
    return out, missing


def main():
    print("Before: each team names things its own way")
    for team, e in (RAW[0], RAW[2], RAW[4]):
        print(f"  {team:<9} keys {sorted(e)}")
    print()
    store, rejected = [], []
    for team, e in RAW:
        rec, missing = collect(team, e)
        (rejected if missing else store).append((rec, missing))
    print(f"Collector kept {len(store)} events and rejected {len(rejected)}")
    for rec, missing in rejected:
        print(f"  rejected {rec['team']} event missing {missing}")
    print()
    print("One trace for run R-88 across three teams")
    for rec, _ in store:
        if rec["run_id"] == "R-88":
            who = f"{rec['agent']}:{rec['version']}"
            print(f"  {rec['team']:<9} {who:<15} {rec['step']:<17} {rec['ms']:>5} ms {rec['tokens']:>5} tok  {rec['text']}")
    total_ms = sum(r["ms"] for r, _ in store if r["run_id"] == "R-88")
    print(f"  total {total_ms} ms and most time in dispatch retries")
    print()
    print("Cost by team")
    cost = defaultdict(float)
    for rec, _ in store:
        cost[rec["team"]] += rec["tokens"] / 1000 * PRICE_PER_1K
    for team, rupees in sorted(cost.items(), key=lambda kv: -kv[1]):
        print(f"  {team:<9} Rs {rupees:.2f}")


main()
```

### 6.2 What You Will See

Save the file as central_observability.py and run `python central_observability.py`.

```text
Before: each team names things its own way
  booking   keys ['agent', 'ms', 'msg', 'step', 'tok', 'traceId', 'ver']
  dispatch  keys ['action', 'bot', 'duration_s', 'note', 'request', 'tokens', 'version']
  billing   keys ['elapsed', 'name', 'op', 'run', 'text', 'usage', 'v']

Collector kept 6 events and rejected 1
  rejected dispatch event missing ['run_id', 'version']

One trace for run R-88 across three teams
  booking   booking-bot:4   quote               900 ms  1200 tok  quote for [phone]
  booking   booking-bot:4   hand to dispatch    120 ms     0 tok  sent
  dispatch  dispatch-bot:2  pick truck         6400 ms  2600 tok  no truck free
  dispatch  dispatch-bot:2  retry pick truck   7100 ms  2700 tok  no truck free
  billing   billing-bot:1   hold invoice        300 ms   400 tok  waiting for truck
  total 14820 ms and most time in dispatch retries

Cost by team
  dispatch  Rs 7.95
  booking   Rs 1.80
  billing   Rs 1.17
```

### 6.3 How the Code Works

1. **RAW.** Events as each team writes them today.
2. **MAPPING.** How each team's names turn into the shared schema.
3. **collect.** Maps fields and masks phone numbers and lists missing fields.
4. **main trace.** Selects one run id and prints its steps from all teams.
5. **cost.** Adds up tokens per team and turns them into rupees.

Look at the trace for R-88. Booking handed off in 120 ms. Dispatch then spent 13.5 seconds on two failed truck picks while billing held the invoice. What took three days by hand is one filter on a shared field. The phone number appears as masked. Dispatch also turns out to be the most expensive team.

### 6.4 Try These Changes Yourself

1. Add a tenant field and print cost per tenant.
2. Keep only one in two normal events but every event with a failure.
3. Reject events whose duration is missing.

---

## 7. Common Mistakes

These mistakes leave the enterprise blind across team lines.

### 7.1 Mistakes Teams Make

- Each team picking its own log tool and field names.
- New run ids created at each handoff.
- Masking personal data in some teams only.
- Accepting events with missing fields.
- No cost split by team.
- Everyone able to read every team's events.

> **Golden Rule**
> 
> Mask personal data in the shared collector. One central filter protects every team including the ones that forgot.

---

## 8. Interview Questions

These questions check whether you understand centralized observability.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why one shared schema? | So events from all teams can be joined and compared. |
| What does a collector do? | Maps and masks and validates and routes events. |
| What joins a task across teams? | One run id passed through every handoff. |
| What is cost attribution? | Splitting spend by team and agent and tenant. |
| What should sampling always keep? | Traces with errors. |
| Who reads which events? | Teams their own and the platform team all. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- One schema for all teams.
- Pass the run id across handoffs.
- Mask and validate in the collector.
- Split cost by team.
- Control who reads what.

### 9.2 What Comes Next

Seeing costs is the first step to controlling them. The next lesson **Governance and Cost Controls** covers budgets and rules that keep agent use in check.

