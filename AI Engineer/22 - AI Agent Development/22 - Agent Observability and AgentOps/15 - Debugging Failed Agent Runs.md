# Debugging Failed Agent Runs

*AI Engineer › AI Agent Development › Agent Observability and AgentOps* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-debugging-failed-agent-runs

Some failures do not show up in totals. A single customer gets a wrong answer and complains. The run has finished and the model will not give the same output twice. Rerunning the question may work fine and hide the bug. **Debugging a failed agent run** means working through that exact run. Start from its trace with the user message and every model output and tool call. Replay the run using the recorded outputs so it behaves the same way every time. Check each step against simple rules to find the first step that went wrong. Fix the cause and turn the failing run into a regression test so it can never come back unnoticed.

![Open the trace of the bad run. Replay it with recorded outputs. Check each step against rules. Find the first bad step. Fix it and add a regression test](../images/aad-debugging-failed-agent-runs/overview.png)

*Work on the exact run and not a fresh one.*

This lesson covers how to replay a run and how to spot where it first went wrong. It also covers turning the run into a test. A Python example then debugs a furniture delivery booked a month early.

---

## 1. Understanding Run Debugging

These words describe working through one failed run.

- **Recorded run:** A saved trace with inputs and outputs of every step.
- **Replay:** Running the steps again using recorded outputs where needed.
- **First bad step:** The earliest step whose output is wrong.
- **Step check:** A rule that a step output must meet.
- **Stale step:** A later recorded step built on an output that has since changed.
- **Regression test:** A test made from a past failure so it never returns.

> 💡 **Think of It Like This**
> 
> Think of a third umpire in Chumoukedima checking a run out on the replay screen. He does not ask the players to run again. Instead he watches the recorded video frame by frame.
> 
> He stops at the frame where the bails are first broken and checks whether the bat was grounded behind the crease at that moment. The decision rests on that one frame and not on what happened after.
> 
> **The recorded video is the trace. Watching frame by frame is the replay. The deciding frame is the first bad step.**

---

## 2. A Real Story: A Month Early

Chumoukedima is a district in Nagaland next to Dimapur. It has grown fast as a commercial and residential area on the road to Kohima.

### 2.1 The Setup

A furniture shop in Chumoukedima used an agent to schedule deliveries over chat. It read the customer message and parsed the date with a tool. Then it booked a truck slot and confirmed. Shop owner Neiphrelie Angami wanted fewer calls about delivery times. Developer Imkong Jamir used a date library he had used for an American client.

### 2.2 What Went Wrong

A customer asked for delivery on 03/04 meaning 3 April. The truck arrived on 4 March to a locked house. The agent had even confirmed the date as 4 March but the customer missed the detail.

When Imkong asked the agent the same question it gave a different reply. He could not see where things had gone wrong.

![The customer wrote 03/04 for 3 April. The date tool read it as 4 March. A truck was booked a month early. The sofa arrived at an empty house](../images/aad-debugging-failed-agent-runs/date.png)

*One wrong step and every later step followed it.*

### 2.3 Replaying the Run

Imkong worked from the saved trace.

> 💡 **Step by Step**
> 
> - He opened the trace of run 8841 with every step saved.
> - He replayed it with the recorded model outputs.
> - A rule checked that parsed dates matched the day first format used in India.
> - Step two failed the rule and steps three and four only followed it.
> - He fixed the parser to read day first.
> - The run became a regression test with two more date cases.

---

## 3. Replaying a Run

Replay makes a random system repeatable.

![Replaying one run uses the same user message and recorded model outputs and recorded or fresh tool results and step checks and rules](../images/aad-debugging-failed-agent-runs/replay.png)

*Same inputs every time.*

| Part | Recorded or Fresh |
|---|---|
| User message | Recorded |
| Model outputs | Recorded so they do not change |
| Tool you suspect | Fresh so you can test a fix |
| Other tools | Recorded so outside systems are not touched |
| Later steps after a change | Marked stale |

> **Golden Rule**
> 
> Save enough in every trace to replay the run. Without the model outputs and tool results you are left guessing.

---

## 4. Finding the First Bad Step

Later steps often only repeat an earlier mistake.

- **Write step checks:** Dates in the future and amounts above zero and ids that exist.
- **Read in order:** Start at step one and stop at the first failed check.
- **Separate model and tool faults:** Did the model pass bad input or did the tool mishandle good input.
- **Ignore later noise:** Steps after the first bad one are often only symptoms.
- **Make it small:** Cut the run to the fewest steps that still fail.

---

## 5. From Bug to Test

Every debugged run should leave something behind.

| Output | Purpose |
|---|---|
| Regression test | Stops the bug from returning |
| New step check | Catches similar bugs in live runs |
| Trace note | Explains the fix to the next person |
| Change log entry | Links the fix to a version |

---

## 6. Debug a Run in Python

This example loads a recorded run of a delivery agent as JSON. It replays the steps and reruns only the date parser. A step check compares each parsed date with the day first reading. The old parser fails at step two. A small regression test with three dates checks both parsers. The run is replayed again with the new parser and later recorded steps are marked stale.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The recorded run is stored as a JSON string in the file.

```python
import json
from datetime import date

RECORDED_RUN = json.loads("""
{
  "run_id": "run-8841",
  "user": "Please deliver the sofa on 03/04 after 5 pm",
  "steps": [
    {"n": 1, "kind": "llm", "output": {"intent": "schedule delivery", "item": "sofa", "date_text": "03/04", "time_text": "after 5 pm"}},
    {"n": 2, "kind": "tool", "name": "parse_date", "input": {"text": "03/04", "year": 2027}, "output": "2027-03-04"},
    {"n": 3, "kind": "tool", "name": "book_slot", "input": {"date": "2027-03-04", "after": "17:00"}, "output": {"slot": "2027-03-04 17:30", "truck": "NL-07-2210"}},
    {"n": 4, "kind": "llm", "output": "Your sofa will arrive on 4 March after 5:30 pm"}
  ]
}
""")


def parse_date_old(text, year):
    month, day = text.split("/")
    return date(year, int(month), int(day)).isoformat()


def parse_date_new(text, year):
    day, month = text.split("/")
    return date(year, int(month), int(day)).isoformat()


def check_step(step, user_text):
    problems = []
    if step["kind"] == "tool" and step["name"] == "parse_date":
        d, m = step["input"]["text"].split("/")
        expected = f"-{int(m):02d}-{int(d):02d}"
        if not step["output"].endswith(expected):
            problems.append(f"read {step['input']['text']} as {step['output']} but India writes day first")
    if step["kind"] == "tool" and step["name"] == "book_slot":
        if step["input"]["date"] not in step["output"]["slot"]:
            problems.append("slot date differs from requested date")
    return problems


def replay(run, parse):
    print(f"Replaying {run['run_id']} with recorded model outputs")
    first_bad = None
    changed = False
    for step in run["steps"]:
        if step["kind"] == "tool" and step["name"] == "parse_date":
            fresh = parse(**step["input"])
            same = "same as recorded" if fresh == step["output"] else f"recorded {step['output']}"
            changed = changed or fresh != step["output"]
            step = dict(step, output=fresh)
            print(f"  step {step['n']} tool parse_date -> {fresh} ({same})")
        else:
            label = step.get("name", step["kind"])
            note = "  stale: built on the old date" if changed else ""
            print(f"  step {step['n']} {label} -> {json.dumps(step['output'])[:58]}{note}")
            if changed:
                continue
        problems = check_step(step, run["user"])
        for p in problems:
            print(f"     problem: {p}")
        if problems and first_bad is None:
            first_bad = step["n"]
    return first_bad


def regression_test(parse):
    cases = {"03/04": "2027-04-03", "25/12": "2027-12-25", "1/2": "2027-02-01"}
    return all(parse(t, 2027) == want for t, want in cases.items())


def main():
    print("User:", RECORDED_RUN["user"])
    print("Final reply:", RECORDED_RUN["steps"][-1]["output"])
    print()
    bad = replay(RECORDED_RUN, parse_date_old)
    print(f"  first bad step: {bad}")
    print()
    print("Regression test with old parser:", "pass" if regression_test(parse_date_old) else "fail")
    print("Regression test with new parser:", "pass" if regression_test(parse_date_new) else "fail")
    print()
    bad = replay(json.loads(json.dumps(RECORDED_RUN)), parse_date_new)
    print(f"  first bad step: {bad}")


main()
```

### 6.2 What You Will See

Save the file as debug_run.py and run `python debug_run.py`.

```text
User: Please deliver the sofa on 03/04 after 5 pm
Final reply: Your sofa will arrive on 4 March after 5:30 pm

Replaying run-8841 with recorded model outputs
  step 1 llm -> {"intent": "schedule delivery", "item": "sofa", "date_text
  step 2 tool parse_date -> 2027-03-04 (same as recorded)
     problem: read 03/04 as 2027-03-04 but India writes day first
  step 3 book_slot -> {"slot": "2027-03-04 17:30", "truck": "NL-07-2210"}
  step 4 llm -> "Your sofa will arrive on 4 March after 5:30 pm"
  first bad step: 2

Regression test with old parser: fail
Regression test with new parser: pass

Replaying run-8841 with recorded model outputs
  step 1 llm -> {"intent": "schedule delivery", "item": "sofa", "date_text
  step 2 tool parse_date -> 2027-04-03 (recorded 2027-03-04)
  step 3 book_slot -> {"slot": "2027-03-04 17:30", "truck": "NL-07-2210"}  stale: built on the old date
  step 4 llm -> "Your sofa will arrive on 4 March after 5:30 pm"  stale: built on the old date
  first bad step: None
```

### 6.3 How the Code Works

1. **RECORDED_RUN.** The saved trace with the user message and four steps.
2. **parse_date_old and parse_date_new.** Month first and day first parsers.
3. **check_step.** Rules for the date parse and the slot booking.
4. **replay.** Reruns the parser and keeps other outputs and marks stale steps.
5. **regression_test.** Checks three dates against the day first reading.

Look at the first replay. Step two read 03/04 as 4 March and failed the check. The later two steps only carried that date forward. The old parser failed the regression test and the new one passed. In the second replay step two gives 3 April. Both later steps are marked stale because they were built on the old date and must be run fresh.

### 6.4 Try These Changes Yourself

1. Add a check that the booked slot is at least one day ahead.
2. Record a second failed run and replay both.
3. Make the replay call a fresh book_slot after a changed date.

---

## 7. Replay in a Real Framework

The example above replays from a JSON trace you saved yourself. Agent frameworks can do part of this for you. LangGraph saves a **checkpoint** of the graph state after every node when you compile it with a checkpointer. You can list those checkpoints and change the state at one of them and run again from there. LangGraph calls this time travel.

The graph below has the same two tool steps as the delivery agent. It needs only the `langgraph` package and no model or API key.

```python
from typing import TypedDict

from langgraph.checkpoint.memory import InMemorySaver
from langgraph.graph import END, START, StateGraph


class State(TypedDict, total=False):
    date_text: str
    date: str
    slot: str


def parse_date(state: State) -> State:
    month, day = state["date_text"].split("/")
    return {"date": f"2027-{int(month):02d}-{int(day):02d}"}


def book_slot(state: State) -> State:
    return {"slot": state["date"] + " 17:30"}


builder = StateGraph(State)
builder.add_node("parse_date", parse_date)
builder.add_node("book_slot", book_slot)
builder.add_edge(START, "parse_date")
builder.add_edge("parse_date", "book_slot")
builder.add_edge("book_slot", END)
graph = builder.compile(checkpointer=InMemorySaver())

config = {"configurable": {"thread_id": "run-8841"}}
print("live run:", graph.invoke({"date_text": "03/04"}, config))

for snap in graph.get_state_history(config):
    print(snap.next, snap.values)

after_parse = next(s for s in graph.get_state_history(config) if s.next == ("book_slot",))
fixed = graph.update_state(after_parse.config, {"date": "2027-04-03"})
print("replayed:", graph.invoke(None, fixed))
```

Running it prints this.

```text
live run: {'date_text': '03/04', 'date': '2027-03-04', 'slot': '2027-03-04 17:30'}
() {'date_text': '03/04', 'date': '2027-03-04', 'slot': '2027-03-04 17:30'}
('book_slot',) {'date_text': '03/04', 'date': '2027-03-04'}
('parse_date',) {'date_text': '03/04'}
('__start__',) {}
replayed: {'date_text': '03/04', 'date': '2027-04-03', 'slot': '2027-04-03 17:30'}
```

- **get_state_history.** Lists checkpoints newest first. The `next` field says which node would run after each one.
- **update_state.** Writes the corrected date into the checkpoint taken after parse_date and returns a new config pointing at it.
- **invoke(None, fixed).** Continues from that checkpoint. Only book_slot runs again so the stale step is redone with the right date.

In production use a lasting checkpointer such as the Postgres one instead of `InMemorySaver` so you can open a run from last week. Tracing tools such as LangSmith and Langfuse store the model inputs and outputs of each call. That lets you rerun one model step with a changed prompt without running the whole agent.

---

## 8. Common Mistakes

These mistakes make single run bugs hard to fix.

### 8.1 Mistakes Teams Make

- Rerunning the question live instead of replaying.
- Traces without model outputs or tool results.
- Fixing the last step instead of the first bad one.
- No step checks to show where things broke.
- Fixing the bug without adding a test.
- Replays that call real outside systems.

> **Golden Rule**
> 
> Turn every debugged run into a regression test. A bug that cost a customer once should never cost another.

---

## 9. Interview Questions

These questions check whether you can debug agent runs.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why not just rerun the question? | Model outputs vary and may hide the bug. |
| What is a replay? | Running the steps again with recorded outputs. |
| Why look for the earliest faulty step? | Later steps often only follow it. |
| What is a stale step? | A recorded step built on an output that changed. |
| Why use recorded tool results? | To avoid touching real systems. |
| What should every fix leave behind? | A regression test. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- Save enough to replay.
- Replay with recorded outputs.
- Check steps in order.
- Fix where it first broke.
- Add a regression test.

### 10.2 What Comes Next

Logs and traces and alerts and debugging need to fit together. The last lesson of this module **Production Monitoring Architecture** brings them into one design.

