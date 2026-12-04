# Hierarchical Agent Pattern

*AI Engineer › AI Agent Development › Advanced Agent Design Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-hierarchical-agent-pattern

A supervisor can watch a handful of workers well. Give it thirty and its context fills with reports and it starts to miss things. **The hierarchical agent pattern** arranges agents in levels like an organisation. A top coordinator sets goals and talks only to a few managers. Each manager runs a group of workers for one area or skill. Reports go up as short summaries and only problems are escalated. Goals and plans go down. Every agent then keeps a small context. The cost is extra hops. Each level adds time and a chance for details to get lost. Most systems need two or three levels and rarely more.

![A top coordinator talks to the Sopore and Pattan and Uri managers. Each manager runs ten orchard workers](../images/aad-hierarchical-agent-pattern/overview.png)

*Levels keep every context small.*

This lesson covers how levels share work and what flows up and down. It also covers how many levels to use. A Python example then compares a flat design with three and six levels for thirty orchard reports.

---

## 1. Understanding Hierarchies

These words describe agents arranged in levels.

- **Hierarchy:** Agents arranged in levels where each reports to one above.
- **Coordinator:** The top agent that sets goals and handles escalations.
- **Manager agent:** A middle agent that runs a group of workers.
- **Span of control:** How many agents report to one manager.
- **Escalation:** Passing a problem up to a higher level.
- **Summary up:** A short report that replaces many detailed ones.

> 💡 **Think of It Like This**
> 
> Think of an apple growers federation in Baramulla during harvest. The federation head does not phone thirty orchards. She talks to three area leads in Sopore and Pattan and Uri.
> 
> Each area lead tracks ten orchards and calls back with one line. Nine fine and one truck has not come. Only that truck needs the head's attention.
> 
> **The head is the coordinator. Area leads are managers. That one line is the summary up.**

---

## 2. A Real Story: Thirty Reports at Once

Baramulla is a district in north Kashmir along the Jhelum. Its orchards around Sopore form one of the biggest apple growing areas in India.

### 2.1 The Setup

An apple growers federation in Baramulla used agents to manage harvest day. Each orchard had a worker agent that tracked pickers and boxes and trucks. Chairman Ghulam Mohammad Dar wanted problems fixed before apples sat in the sun. Developer Insha Lone had all thirty workers report to one supervisor agent.

### 2.2 What Went Wrong

Each report was about four hundred tokens. Insha had set a context budget of 8,000 tokens for the supervisor to keep each call fast and cheap. Thirty reports came to 12,000 tokens. The oldest reports were trimmed to fit and the supervisor never saw two orchards whose trucks had not arrived.

A bigger context window would not have fully fixed this. Models with very long windows still tend to miss facts buried in the middle of a long prompt and every extra token adds cost and delay. The real fix was to stop sending one agent everything.

Those apples waited a full day in crates. Buyers in Delhi marked them down.

![Thirty workers reported to one agent. Context filled past the limit. Early reports were cut off. Stuck trucks were missed](../images/aad-hierarchical-agent-pattern/overflow.png)

*One supervisor could not read everything.*

### 2.3 Adding a Middle Level

Insha split the system into three levels.

> 💡 **Step by Step**
> 
> - Three area managers each took ten orchards.
> - Workers reported only to their area manager.
> - Managers sent a short summary with counts and problems.
> - The coordinator read three summaries instead of thirty reports.
> - Managers fixed simple problems and escalated the rest.
> - Goals for the day went down the same path.

---

## 3. What Flows Up and Down

Each direction carries a different kind of message.

![Goals go down. Managers split them for their area. Workers report up. Managers send short summaries. Only problems reach the top](../images/aad-hierarchical-agent-pattern/flow.png)

*Plans go down and summaries go up.*

| Direction | Carries | Keep It |
|---|---|---|
| Down | Goals and limits and plans | Clear and short |
| Up | Counts and problems and results | Summarised |
| Sideways | Rarely between managers | Through the coordinator |

> **Golden Rule**
> 
> Send summaries up and not raw reports. If managers forward everything the top agent drowns just as it did without them.

---

## 4. How Many Levels

More levels mean smaller contexts but slower and lossier paths.

| Levels | Good For | Risk |
|---|---|---|
| Two | Up to about ten workers | Top agent overloaded beyond that |
| Three | Tens of workers in clear groups | Some delay |
| Four or more | Very large systems | Slow and details lost on the way |

- **Group by real boundaries:** Area or skill or customer and not at random.
- **Keep spans small:** Five to ten agents per manager.
- **Let managers act:** Fix local problems without asking the top.

---

## 5. Risks of Hierarchies

Levels bring their own problems.

- **Lost details:** A summary may drop the one fact that mattered.
- **Delay:** Each level adds a model call.
- **Cost:** Managers are extra agents to run.
- **Blame gaps:** Unclear who owns a cross area problem.
- **Tracing:** Following one task through many levels needs good traces.

---

## 6. Levels in Python

This example has thirty orchard workers in three areas with a few stuck trucks. The flat design has one supervisor read every report. The three level design adds an area manager that reads ten reports and sends one short summary. A six level design is shown too. The code compares how much the top agent reads and the biggest context any agent holds and the total time.

### The code needs Python 3.10 or newer and uses only the standard library. Token sizes and hop times are made up and the seed is fixed. CONTEXT_LIMIT is the per agent context budget from the story.

The code needs Python 3.10 or newer and uses only the standard library. Token sizes and hop times are made up and the seed is fixed.

```python
import random

AREAS = ["Sopore", "Pattan", "Uri"]
REPORT_TOKENS = 400
SUMMARY_TOKENS = 150
HOP_SECONDS = 4
CONTEXT_LIMIT = 8000


def worker_reports(rng):
    reports = []
    for area in AREAS:
        for n in range(1, 11):
            problem = rng.random() < 0.12
            reports.append({"area": area, "orchard": f"{area[:3].upper()}-{n}", "problem": "truck not arrived" if problem else None})
    return reports


def flat(reports):
    top_tokens = len(reports) * REPORT_TOKENS
    return {"levels": 2, "top tokens": top_tokens, "biggest context": top_tokens, "seconds": 2 * HOP_SECONDS, "escalated": [r["orchard"] for r in reports if r["problem"]]}


def hierarchical(reports):
    biggest = 0
    top_inbox = []
    for area in AREAS:
        mine = [r for r in reports if r["area"] == area]
        biggest = max(biggest, len(mine) * REPORT_TOKENS)
        problems = [r["orchard"] for r in mine if r["problem"]]
        top_inbox.append({"area": area, "ok": len(mine) - len(problems), "problems": problems})
    top_tokens = len(top_inbox) * SUMMARY_TOKENS
    escalated = [o for s in top_inbox for o in s["problems"]]
    return {"levels": 3, "top tokens": top_tokens, "biggest context": max(biggest, top_tokens), "seconds": 3 * HOP_SECONDS, "escalated": escalated, "inbox": top_inbox}


def too_deep(reports, levels=6):
    h = hierarchical(reports)
    h["levels"] = levels
    h["seconds"] = levels * HOP_SECONDS
    return h


def main():
    reports = worker_reports(random.Random(5))
    print(f"{len(reports)} orchard workers report on harvest day")
    print()
    print(f"{'design':<14} levels  top reads  biggest context  seconds  fits {CONTEXT_LIMIT}")
    for name, out in (("flat", flat(reports)), ("three levels", hierarchical(reports)), ("six levels", too_deep(reports))):
        fits = "yes" if out["biggest context"] <= CONTEXT_LIMIT else "NO"
        print(f"{name:<14} {out['levels']:>6}  {out['top tokens']:>9}  {out['biggest context']:>15}  {out['seconds']:>7}  {fits}")
    print()
    print("What the top coordinator reads in the three level design:")
    for s in hierarchical(reports)["inbox"]:
        print(f"  {s['area']:<7} {s['ok']} orchards fine  problems {s['problems'] or 'none'}")


main()
```

### 6.2 What You Will See

Save the file as hierarchy.py and run `python hierarchy.py`.

```text
30 orchard workers report on harvest day

design         levels  top reads  biggest context  seconds  fits 8000
flat                2      12000            12000        8  NO
three levels        3        450             4000       12  yes
six levels          6        450             4000       24  yes

What the top coordinator reads in the three level design:
  Sopore  9 orchards fine  problems ['SOP-7']
  Pattan  8 orchards fine  problems ['PAT-2', 'PAT-7']
  Uri     9 orchards fine  problems ['URI-7']
```

### 6.3 How the Code Works

1. **worker_reports.** Makes thirty reports and marks a few stuck trucks.
2. **flat.** Puts every report in front of one agent.
3. **hierarchical.** Lets each area manager read its reports and send a summary.
4. **too_deep.** Keeps the same work but adds levels and time.
5. **main.** Prints the comparison and the coordinator's inbox.

Look at the flat row. The supervisor needs 12,000 tokens which is past the 8,000 limit. With three levels the top reads only 450 tokens and no agent holds more than 4,000. It takes 12 seconds instead of 8. Six levels doubles the time with no gain in context size. The coordinator still sees all four stuck trucks by name.

### 6.4 Try These Changes Yourself

1. Add a fourth area and see the top reads grow.
2. Make managers forward full reports and check the limit.
3. Let managers fix one problem each before escalating.

---

## 7. Common Mistakes

These mistakes make hierarchies slow or blind.

### 7.1 Mistakes Teams Make

- One supervisor for dozens of workers.
- Managers that forward raw reports.
- Too many levels for the size of the job.
- Groups that cut across real boundaries.
- Managers that cannot act on simple problems.
- No trace across levels.

> **Golden Rule**
> 
> Use the fewest levels that keep each context small. Every extra level adds delay and another place for details to vanish.

---

## 8. Interview Questions

These questions check whether you understand hierarchical agents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why add levels? | So no single agent must read everything. |
| What goes up a hierarchy? | Short summaries and problems. |
| What goes down? | Goals and plans and limits. |
| What is span of control? | How many agents report to one manager. |
| What is the cost of more levels? | Delay and lost details and more agents. |
| How should agents be grouped? | By real boundaries like area or skill. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Use levels when one agent cannot read everything.
- Summaries up and goals down.
- Keep spans small.
- Prefer two or three levels.
- Let managers act locally.

### 9.2 What Comes Next

Some subtasks can run at the same time. The next lesson **Parallel Agent Pattern** covers running agents side by side and joining their results.

