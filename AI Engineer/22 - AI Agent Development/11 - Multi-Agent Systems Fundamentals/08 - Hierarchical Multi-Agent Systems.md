# Hierarchical Multi-Agent Systems

*AI Engineer › AI Agent Development › Multi-Agent Systems Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-hierarchical-multi-agent-systems

A supervisor works well with three or four workers. Give it eleven and the same problems return that one big agent had. Its prompt grows long and its choices look alike. Its context fills with results it does not need. A **hierarchical multi-agent system** adds layers. A top lead hands work to team leads. Each team lead is a supervisor for its own small group of workers. Detail stays inside each team and only short summaries travel up. The top lead makes a few clear choices and reads a few short lines.

![A hierarchy. Under the top lead sit three team leads for production and logistics and finance. Stock and line and packing workers report to the production lead. Truck and e way bill workers report to the logistics lead while credit and invoice workers report to the finance lead](../images/aad-hierarchical-multi-agent-systems/overview.png)

*Each lead manages only a few agents. The top lead sees three teams instead of seven workers.*

This lesson shows how layers divide the work and what they cost. You will also learn how to keep important problems from being lost on the way up. A Python example then runs one large order through a flat supervisor and through a hierarchy and compares them.

---

## 1. Understanding Hierarchies

These words describe a team of agents built in layers.

- **Hierarchy:** Supervisors arranged in layers with workers at the bottom.
- **Top lead:** The agent at the top that splits the job between teams.
- **Team lead:** A supervisor in the middle that runs one team of workers.
- **Span of control:** How many agents one lead manages directly.
- **Upward summary:** The short report a team lead sends to the layer above.
- **Status field:** A fixed word such as OK or HOLD at the start of every summary.
- **Trace ID:** One ID carried through every layer so a run can be followed end to end.

> 💡 **Think of It Like This**
> 
> Think of a railway division with its office in Ratlam. The divisional manager does not phone every station master. Officers for operations and commercial and engineering run their own staff. Each sends him a short daily report.
> 
> A track fault does not wait for the daily report. It is marked urgent and reaches him at once. Every report carries the train number so any problem can be traced.
> 
> **The divisional manager is the top lead and the branch officers are team leads. Their daily report is the upward summary and the urgent mark is the status field. A train number works like a trace ID.**

---

## 2. A Real Story: The Order Sent Past the Credit Limit

Ratlam is known across India for Ratlami sev. Its namkeen makers ship to distributors in many states and the Diwali rush is their busiest time.

### 2.1 The Setup

A namkeen maker in Ratlam handled distributor orders with a team of agents. Owner Sunil Kothari wanted orders planned within the hour even in the festival rush. Developer Ritika Bhandari had built one supervisor that managed eleven workers for stock and production and packing and transport and billing.

### 2.2 What Went Wrong

During Diwali an order came in for 300 cartons worth Rs 4,20,000. Eleven workers sent back their full results. In the middle of a long context sat one line from the credit worker. The distributor already owed Rs 5,80,000 against a limit of Rs 6,00,000.

The supervisor planned the dispatch anyway. Sunil noticed only after the truck had left and the payment took four months to recover. Replies had also slowed to almost a minute because the supervisor read every worker's detail before each choice.

![One supervisor with 11 workers builds a long context with every result. The credit hold line is lost in the middle and the goods are sent past the limit](../images/aad-hierarchical-multi-agent-systems/flat-miss.png)

*The hold was there. It was one line among many.*

### 2.3 Building Teams in Layers

Ritika grouped the workers the way the factory already worked. The seven workers that touch every order are shown below. The other four for quality and returns and schemes and reports went into the same teams in the same way.

> 💡 **Step by Step**
> 
> - Stock and line and packing went to a production lead. Truck and e way bill went to a logistics lead while credit and invoice went to a finance lead.
> - The top lead now chose between three teams instead of eleven workers.
> - Each team lead returned one line starting with OK or HOLD or FAILED.
> - Any HOLD stopped the dispatch at the top until Sunil approved it.
> - Every message carried the order ID so a run could be traced through all layers.

---

## 3. How Layers Work

Work flows down and summaries flow up. Each layer handles only what fits its view.

- **Down:** The top lead splits the job by team. Each team lead splits its part between its workers.
- **Inside a team:** The team lead runs the supervisor loop from **Supervisor Architecture** with its own workers.
- **Up:** Each team lead sends a short summary that starts with a status word.
- **Decide:** The top lead reads the summaries and decides the next step for the whole job.

![Worker results with full detail go to the team lead and the detail stays with the team. The team lead sends a status and one line marked OK or HOLD or FAILED. The top lead reads three lines](../images/aad-hierarchical-multi-agent-systems/summaries.png)

*Detail stays low. Status travels up.*

---

## 4. The Cost of Layers

Layers keep each choice small. They also add calls and new places to lose information.

| Cost | Why It Happens | How to Limit It |
|---|---|---|
| More model calls | Every team lead runs its own loop | Use layers only where a lead would manage too many agents |
| Slower replies | Work waits at each layer | Let teams run at the same time |
| Facts lost in summaries | A team lead may leave out something important | A fixed status field and a short list of must keep facts |
| Harder debugging | One job spreads across many agents | One trace ID through every layer |

Our example shows the trade. The hierarchy uses 21 model calls against 15 for the flat supervisor. In return the top lead gets through 15 words instead of 109 and never chooses among more than three options.

---

## 5. Designing a Hierarchy

A few rules keep a hierarchy useful instead of slow.

- **Group by real teams:** Use the divisions the business already has such as production and finance.
- **Keep spans small:** Three to seven agents under each lead is a good range.
- **Fix the summary format:** A status word followed by one line and nothing more.
- **Let problems jump the queue:** A HOLD or FAILED status should stop the job at the top.
- **Limit the depth:** Two layers of leads is enough for most systems. Each extra layer adds delay and loss.
- **Carry one trace ID:** Every message in every layer should carry it.

> **Golden Rule**
> 
> Make problems travel up as a status field. A warning written inside a long summary can be lost at the next layer.

In LangGraph a hierarchy is usually built from subgraphs. Each team is its own small graph with a team lead node and worker nodes. The top graph treats each team graph as a single node. In the OpenAI Agents SDK the same shape appears when a top agent calls team lead agents as tools and each team lead calls its own workers as tools. In both cases the rules above decide whether it works. The framework only wires the calls.

---

## 6. Compare a Flat Supervisor and a Hierarchy in Python

This example runs one order through a hierarchy of three team leads and seven workers. It keeps seven of the factory's eleven workers so the output stays short. It prints the trace with the order ID on every line. It then compares the hierarchy with a flat supervisor on choices and words read and model calls. The worker results are fixed text so the run needs no API key.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
ORDER = {"id": "O-77", "cartons": 300, "item": "Ratlami sev", "city": "Indore"}

TEAMS = {
    "production lead": {
        "stock agent": "Godown B holds 180 cartons of 15 kg packed on 2 and 3 March with batch numbers RS-412 to RS-419",
        "line agent": "Line 2 can make the other 120 cartons on Tuesday after the besan delivery reaches by 8 AM",
        "packing agent": "All 300 cartons can be packed and labelled by Wednesday evening with the distributor's label",
    },
    "logistics lead": {
        "truck agent": "One 9 tonne truck from Shree Transport is booked for Thursday morning at Rs 14,500",
        "eway agent": "E way bill details are ready and will be generated when the truck number is confirmed",
    },
    "finance lead": {
        "credit agent": "HOLD the distributor already owes Rs 5,80,000 against a limit of Rs 6,00,000",
        "invoice agent": "Invoice of Rs 4,20,000 is drafted and waiting for the credit decision",
    },
}
SUMMARY = {
    "production lead": "300 cartons ready by Wednesday",
    "logistics lead": "truck booked for Thursday",
    "finance lead": "HOLD credit limit would be crossed",
}


def words(text):
    return len(text.split())


def flat_supervisor():
    workers = {w: r for team in TEAMS.values() for w, r in team.items()}
    read, calls = 0, 0
    for worker, result in workers.items():
        calls += 2
        read += words(result)
    return len(workers), read, calls + 1


def hierarchy():
    trace, top_read, calls, widest = [], 0, 0, len(TEAMS)
    for lead, team in TEAMS.items():
        calls += 1
        trace.append(f"{ORDER['id']} > top lead -> {lead}")
        widest = max(widest, len(team))
        for worker, result in team.items():
            calls += 2
            trace.append(f"{ORDER['id']} > {lead} -> {worker}")
        calls += 1
        trace.append(f"{ORDER['id']} > {lead} returns: {SUMMARY[lead]}")
        top_read += words(SUMMARY[lead])
    calls += 1
    holds = [lead for lead, s in SUMMARY.items() if s.startswith("HOLD")]
    decision = f"hold dispatch because the {holds[0]} said {SUMMARY[holds[0]]}" if holds else "dispatch"
    trace.append(f"{ORDER['id']} > top lead decides: {decision}")
    return widest, top_read, calls, trace


print(f"Order {ORDER['id']}: {ORDER['cartons']} cartons of {ORDER['item']} for a distributor in {ORDER['city']}")
print()
widest, top_read, calls, trace = hierarchy()
print("hierarchy trace")
for line in trace:
    print(f"  {line}")
print()
f_opts, f_read, f_calls = flat_supervisor()
print(f"{'design':<17} {'most choices':<14} {'words the top agent reads':<27} model calls")
print(f"{'flat supervisor':<17} {f_opts:<14} {f_read:<27} {f_calls}")
print(f"{'hierarchy':<17} {widest:<14} {top_read:<27} {calls}")
```

### 6.2 What You Will See

Save the file as sev_hierarchy.py and run `python sev_hierarchy.py`.

```text
Order O-77: 300 cartons of Ratlami sev for a distributor in Indore

hierarchy trace
  O-77 > top lead -> production lead
  O-77 > production lead -> stock agent
  O-77 > production lead -> line agent
  O-77 > production lead -> packing agent
  O-77 > production lead returns: 300 cartons ready by Wednesday
  O-77 > top lead -> logistics lead
  O-77 > logistics lead -> truck agent
  O-77 > logistics lead -> eway agent
  O-77 > logistics lead returns: truck booked for Thursday
  O-77 > top lead -> finance lead
  O-77 > finance lead -> credit agent
  O-77 > finance lead -> invoice agent
  O-77 > finance lead returns: HOLD credit limit would be crossed
  O-77 > top lead decides: hold dispatch because the finance lead said HOLD credit limit would be crossed

design            most choices   words the top agent reads   model calls
flat supervisor   7              109                         15
hierarchy         3              15                          21
```

### 6.3 How the Code Works

1. **TEAMS.** Three team leads and the full results of their seven workers.
2. **SUMMARY.** The one line each team lead sends up. The finance line starts with HOLD.
3. **flat_supervisor.** Counts what one supervisor would read and how many calls it would make with all seven workers.
4. **hierarchy.** Runs each team and records the trace. Only the summaries reach the top lead and a HOLD stops it.

Look at the last line of the trace. The credit problem reached the top as one short line that starts with HOLD. Then look at the table. The hierarchy cost six more calls and kept the top lead's reading to 15 words.

### 6.4 Try These Changes Yourself

1. Change the finance summary to start with OK and see the decision become dispatch.
2. Add a quality team with two workers and see the calls and words change.
3. Move the credit worker into the logistics team and think about who should own it.

---

## 7. Common Mistakes

Most hierarchy mistakes either add layers too soon or let detail leak upward.

### 7.1 Mistakes Teams Make

- Adding layers when one supervisor with four workers is enough.
- Grouping workers in ways that do not match real teams.
- Sending full worker results up to the top lead.
- Writing problems inside summaries with no status field.
- Building three or four layers deep for a simple job.
- Losing the trace when work passes between layers.

> **Golden Rule**
> 
> Add a layer only when one lead would manage too many agents. Each layer costs calls and time.

---

## 8. Interview Questions

These questions check whether you can design teams in layers.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a hierarchical multi-agent system? | Supervisors in layers where team leads manage small groups of workers. |
| Why add layers? | To keep each lead's choices and context small. |
| What travels up the layers? | Short summaries that start with a status word. |
| What do layers cost? | More calls and more delay and a risk of losing facts. |
| How do you keep problems visible? | A status field such as HOLD that stops the job at the top. |
| How deep should a hierarchy be? | Usually no more than two layers of leads. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Layers keep each lead's span small.
- Work flows down and short summaries flow up.
- Every summary starts with a status word.
- Layers cost calls and time so keep them shallow and add one only when a lead manages too many agents.
- Carry one trace ID through every layer.

### 9.2 What Comes Next

Not every team needs a lead. The next lesson **Peer-to-Peer Agent Collaboration** shows agents working together as equals.

