# Specialized Agents

*AI Engineer › AI Agent Development › Multi-Agent Systems Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-specialized-agents

A general agent knows a little about everything. That is useful for broad questions and risky for narrow ones where one rule changes the answer. A **specialized agent** is built for one narrow job. Its prompt covers only that job and its tools hold the rules of that field. Its output has a fixed shape that shows the working. It also knows its limits. When a request falls outside its job it says so and sends the request back instead of trying anyway.

![A deadline question reaches a deadline agent with a narrow prompt. It uses a date tool with the rules in code and returns the last date with the working. A request outside its job is sent back as not mine](../images/aad-specialized-agents/overview.png)

*A specialist does one job well and returns every other request.*

This lesson shows what makes an agent a specialist and how to build one step by step. You will also see when a specialist is too narrow to be worth an agent. A Python example then compares a general agent and a deadline specialist on four questions for a law chamber.

---

## 1. Understanding Specialized Agents

These words describe how specialists are built.

- **Specialized agent:** An agent built and tested for one narrow kind of task.
- **General agent:** An agent that tries to handle any request.
- **Scope:** The exact kind of request a specialist accepts.
- **Domain tool:** A tool that holds the rules of a field in code such as a date calculator.
- **Worked examples:** Sample requests with correct answers placed in the prompt.
- **Out of scope reply:** A clear message that the request belongs to some other agent.

> 💡 **Think of It Like This**
> 
> Think of a heart specialist at a clinic in Bilaspur. A family doctor sees colds and fevers and injuries and sends heart cases to her.
> 
> She sees only heart patients. Her room has an ECG machine and a checklist for every test. Each report is written in the same format. When a patient walks in with a skin rash she sends him back to the family doctor instead of guessing.
> 
> **The heart specialist is a specialized agent. Her ECG machine is a domain tool and the report format is the fixed output. Sending the rash patient back is the out of scope reply.**

---

## 2. A Real Story: The Appeal Filed Two Days Late

Bilaspur is home to the High Court of Chhattisgarh. Law chambers around it handle appeals from courts across the state.

### 2.1 The Setup

A law chamber in Bilaspur used a general assistant for its juniors. It drafted letters and summarised orders and answered questions about filing dates. Senior advocate Pradeep Chandrakar liked how much time it saved. Developer Shweta Kashyap had built it as one agent with a long prompt.

### 2.2 What Went Wrong

The chamber's rule notes said an appeal had to be filed within 90 days of the order. Days spent waiting for the certified copy after applying for it were not counted. A last day falling on a court holiday moved to the next open day. These match Sections 12 and 4 of the Limitation Act 1963.

A junior asked for the last date to appeal an order of 2 February. Its copy had been applied for on 6 February and arrived on 20 February. The assistant counted 90 days from the day the copy arrived and said 21 May. But the real last date was 18 May. So the appeal went in on 20 May and the chamber had to file an application under Section 5 of the Limitation Act asking the court to excuse the delay.

![Two rows. The general agent counts 90 days from the copy arriving and gives Thursday 21 May which is too late. The deadline agent counts 90 days from the order plus the copy wait and gives Monday 18 May which is the real last date](../images/aad-specialized-agents/late-appeal.png)

*The rule was simple. A general agent still applied it the wrong way.*

### 2.3 Building a Deadline Specialist

Shweta took the deadline job out of the general assistant.

> 💡 **Step by Step**
> 
> - She wrote a one line scope that limited it to appeal deadlines.
> - The counting rules moved into a date tool in code with the list of court holidays.
> - Every answer had to show the working such as 90 days plus 14 days waiting for the copy.
> - Requests outside deadlines were sent back to the supervisor with a short reason.
> - She tested the specialist on forty past orders whose deadlines the senior had checked.

---

## 3. What Makes an Agent a Specialist

A specialist is not a general agent with a different name. It is built from four pieces.

![Four building blocks in order. A narrow job in one line and domain tools with rules in code and a fixed output with the working and its own test questions](../images/aad-specialized-agents/building-blocks.png)

*Each block narrows what the agent can get wrong.*

| Aspect | General Agent | Specialized Agent |
|---|---|---|
| Scope | Any request | One kind of request |
| Prompt | Long and broad | Short and exact |
| Rules | Remembered by the model | Written in tools |
| Output | Free text | A fixed shape with the working |
| Out of scope request | Tries anyway | Sends it back |
| Testing | Hard to cover | A focused test set |

---

## 4. Building a Specialist Step by Step

These steps work for most specialists whether they handle deadlines or tax or medical codes.

- **Write the scope in one line:** If you cannot say the job in one line it is two jobs.
- **Move rules into tools:** Counting and lookups and limits belong in code where they cannot drift.
- **Add worked examples:** Two or three solved requests show the model the expected reasoning.
- **Fix the output shape:** Ask for the answer and the rule used and the working.
- **Allow a not mine reply:** Give the agent an approved way to decline.
- **Test it alone:** Build a test set from real requests checked by an expert.
- **Pick the model to fit:** A narrow job with good tools often runs well on a smaller and cheaper model.

> **Golden Rule**
> 
> Put the rules of the field in a tool. A specialist that remembers a rule can still apply it the wrong way.

---

## 5. How Narrow Is Too Narrow

Specialists can be split too finely. Each one adds a call and a handover.

- **No decision inside:** If a specialist only calls one tool in the same way every time it should be a plain tool.
- **Always run together:** Two specialists that always run one after the other may be one job.
- **Tiny traffic:** A specialist used a few times a month may not repay its own tests.

A good specialist makes real choices within its field. The deadline agent decides which rule applies and whether the copy wait counts and what to say when facts are missing.

---

## 6. Compare a General Agent and a Specialist in Python

This example asks four questions of a general agent and of a deadline specialist. Three ask for appeal deadlines and one asks for a bail application. The general agent is a scripted stand in for an LLM that applies the rule loosely.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
from datetime import date, timedelta

APPEAL_DAYS = 90
HOLIDAYS = {date(2026, 4, 3), date(2026, 6, 26)}

CASES = [
    {"ask": "Last date to appeal the order of 13 January 2026", "order": date(2026, 1, 13),
     "copy": None, "want": date(2026, 4, 13)},
    {"ask": "Last date to appeal the order of 2 February 2026", "order": date(2026, 2, 2),
     "copy": (date(2026, 2, 6), date(2026, 2, 20)), "want": date(2026, 5, 18)},
    {"ask": "Last date to appeal the order of 28 March 2026", "order": date(2026, 3, 28),
     "copy": None, "want": date(2026, 6, 27)},
    {"ask": "Draft a bail application for client 44", "order": None, "copy": None, "want": "not mine"},
]


def llm_general(case):
    if case["order"] is None:
        return "Here is a draft bail application for client 44."
    start = case["copy"][1] if case["copy"] else case["order"]
    return start + timedelta(days=APPEAL_DAYS)


def court_open(day):
    return day.weekday() != 6 and day not in HOLIDAYS


def deadline_tool(order, copy):
    excluded = (copy[1] - copy[0]).days if copy else 0
    last = order + timedelta(days=APPEAL_DAYS + excluded)
    moved = 0
    while not court_open(last):
        last += timedelta(days=1)
        moved += 1
    return last, excluded, moved


def specialist(case):
    if case["order"] is None:
        return "not mine", "outside the deadline role so it goes back to the supervisor"
    last, excluded, moved = deadline_tool(case["order"], case["copy"])
    working = f"90 days plus {excluded} days waiting for the copy"
    if moved:
        working += f" then {moved} day{'s' if moved > 1 else ''} to the next open day"
    return last, working


def show(value):
    return value.strftime("%a %d %b %Y") if isinstance(value, date) else value


scores = {"general agent": 0, "deadline agent": 0}
for case in CASES:
    print(f"Q: {case['ask']}")
    g = llm_general(case)
    s, working = specialist(case)
    for name, got in [("general agent", g), ("deadline agent", s)]:
        ok = got == case["want"]
        scores[name] += ok
        print(f"  {name:<15} {show(got) if isinstance(got, date) or got == 'not mine' else got:<48} {'right' if ok else 'WRONG'}")
    print(f"  {'working':<15} {working}")
    print()
for name, score in scores.items():
    print(f"{name:<15} {score} of {len(CASES)} right")
```

### 6.2 What You Will See

Save the file as deadline_agent.py and run `python deadline_agent.py`.

```text
Q: Last date to appeal the order of 13 January 2026
  general agent   Mon 13 Apr 2026                                  right
  deadline agent  Mon 13 Apr 2026                                  right
  working         90 days plus 0 days waiting for the copy

Q: Last date to appeal the order of 2 February 2026
  general agent   Thu 21 May 2026                                  WRONG
  deadline agent  Mon 18 May 2026                                  right
  working         90 days plus 14 days waiting for the copy then 1 day to the next open day

Q: Last date to appeal the order of 28 March 2026
  general agent   Fri 26 Jun 2026                                  WRONG
  deadline agent  Sat 27 Jun 2026                                  right
  working         90 days plus 0 days waiting for the copy then 1 day to the next open day

Q: Draft a bail application for client 44
  general agent   Here is a draft bail application for client 44.  WRONG
  deadline agent  not mine                                         right
  working         outside the deadline role so it goes back to the supervisor

general agent   1 of 4 right
deadline agent  4 of 4 right
```

### 6.3 How the Code Works

1. **CASES.** Four requests with the correct answer for each.
2. **llm_general.** The stand in general agent. It counts from the copy date when there is one and never checks holidays.
3. **deadline_tool.** The domain tool. It adds the copy wait and moves past Sundays and court holidays. To keep the example short it treats every Saturday as open. A real tool must load the court's own calendar because many courts close on some Saturdays and for vacations.
4. **specialist.** Uses the tool and shows the working. It sends back anything that is not a deadline.
5. **The score.** Counts right answers for each agent.

Look at the second question. The general agent gave Thursday 21 May and the specialist gave Monday 18 May with the working. On the last question the general agent wrote a draft it had no business writing. The specialist sent it back.

### 6.4 Try These Changes Yourself

1. Add 18 May 2026 to HOLIDAYS and check where the second deadline moves.
2. Add a case where the copy was never applied for and see that no days are excluded.
3. Make the specialist ask for the copy dates when a question mentions a copy without dates.

---

## 7. Common Mistakes

Most specialist mistakes come from a scope that is too loose or rules that stay in the prompt.

### 7.1 Mistakes Teams Make

- Calling an agent a specialist while its prompt still covers many jobs.
- Leaving the rules of the field in the prompt instead of a tool.
- Returning a bare answer with no working.
- Giving the specialist no way to decline.
- Testing it only inside the full system.
- Making a specialist for a job with no decision in it.

> **Golden Rule**
> 
> Give every specialist a not mine reply. A specialist that tries every request is a general agent again.

---

## 8. Interview Questions

These questions check whether you can design a specialist.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a specialized agent? | An agent built and tested for one narrow kind of task. |
| Why put rules in tools? | Code applies a rule the same way every time. |
| What should a specialist return? | The answer and the rule used and the working. |
| What happens to an out of scope request? | The specialist sends it back with a reason. |
| Can a specialist use a smaller model? | Often yes because the job is narrow and tools do the exact work. |
| When should a specialist be a tool instead? | When it makes no decisions of its own. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- A specialist does one narrow job and declines the rest.
- Write its scope in one line.
- Keep the rules of the field in tools.
- Return a fixed shape that shows the working.
- Test it alone and turn it into a tool if it makes no decisions.

### 9.2 What Comes Next

Specialists need something to send them work and collect their answers. The next lesson **Supervisor Architecture** shows how one agent can manage the others.

