# Debugging Multi-Agent Workflows

*AI Engineer › AI Agent Development › Advanced Multi-Agent Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-debugging-multi-agent-workflows

When a team of agents gives a wrong answer the mistake can sit in any agent or in any handoff between them. It can also sit in a tool or in shared data. Changing prompts until the problem seems to go away rarely works. The bug often only appears for some inputs and comes back later. **Debugging multi-agent workflows** is a method more than a skill. Reproduce the failure from a saved trace and compare it with a good run. Find the first step where things went wrong. Replay that one agent alone with the exact input it received and fix it. Then turn the case into a test so it cannot return quietly.

![Reproduce from the saved trace and compare good and bad runs. Locate the earliest wrong output and replay that agent alone. Fix it and add a regression test](../images/aad-debugging-multi-agent-workflows/overview.png)

*Five steps from a complaint to a fix that stays fixed.*

This lesson walks through that method and shows how to make runs replayable. It also lists the root causes found most often in teams of agents. A Python example then debugs a safari booking that sent a family to the wrong gate.

---

## 1. Understanding Debugging

These words describe how you find the cause of a wrong result.

- **Reproduction:** Making the failure happen again on demand.
- **Recorded trace:** The saved inputs and outputs of every step of a run.
- **Replay:** Running one agent again with an input taken from a recorded trace.
- **Diff:** Comparing a good run and a bad run step by step.
- **First bad step:** The earliest step whose output is already wrong.
- **Regression test:** A test built from a past bug so it cannot come back unseen.

> 💡 **Think of It Like This**
> 
> Think of an electrician in Chandrapur fixing a string of lights for a wedding pandal. Half the bulbs stay dark. He does not change every bulb. He checks each joint with a tester starting from the plug until he finds the first joint with no current.
> 
> Then he takes that piece to his bench and tests it alone. After fixing it he plugs in the whole string and checks every bulb lights.
> 
> **Testing each joint is comparing step outputs. The first dead joint is the earliest wrong step. The bench test is a replay of one agent. Plugging in the whole string again is the regression test.**

---

## 2. A Real Story: The Safari at the Wrong Gate

Chandrapur is the gateway to Tadoba tiger reserve. Visitors book morning and evening safaris from several gates around the park.

### 2.1 The Setup

A resort near Tadoba booked safaris for guests with a supervisor and an availability agent and a permit agent and a payment agent. Owner Amol Bhongade wanted permits issued while guests were still on the phone. Developer Rucha Gedam had built the agents over a few weeks.

### 2.2 What Went Wrong

A family from Chennai asked for the Kolara gate. Their permit said Moharli which is on another side of the park. They drove to Kolara at dawn and were turned away. It happened to a few other guests too but not to everyone.

Rucha changed the permit agent's prompt three times. Each change seemed to help for a day and then the problem came back. Nobody could make it happen on demand.

![The family asks for Kolara. Their permit agent cannot match the name and falls back to Moharli quietly. The family drives to the wrong gate](../images/aad-debugging-multi-agent-workflows/wrong-gate.png)

*A quiet fallback turned a name mismatch into a wrong permit.*

### 2.3 Debugging by Method

Rucha stopped editing prompts and followed the steps.

> 💡 **Step by Step**
> 
> - She took the saved trace of the Chennai family's booking and a good booking from the same day.
> - Comparing them step by step showed the availability agent was right in both.
> - The permit agent was the first step that went wrong.
> - Replaying it alone with the recorded input gave Moharli every time. The gate list said Kolara Gate and the request said Kolara so the match failed and the code picked the first gate.
> - She fixed the matching and removed the silent fallback. Then she added tests for every gate name.

---

## 3. A Debugging Method

The same steps work for most bugs in a team of agents.

- **Reproduce:** Start from a recorded trace of the bad run. If you cannot reproduce it you cannot know it is fixed.
- **Compare:** Put a good run beside the bad one and walk through the steps together.
- **Find the first bad step:** Later steps are often just following a wrong input.
- **Isolate:** Replay only that agent with its recorded input.
- **Fix and confirm:** Replay again after the fix. Then run the whole flow.
- **Add a test:** Save the case as a regression test.

![Two rows. In the good run availability says Navegaon and permit says Navegaon. In the bad run availability says Kolara and permit says Moharli](../images/aad-debugging-multi-agent-workflows/diff.png)

*The runs agree until the permit step. That is where to look.*

> **Golden Rule**
> 
> Replay the failing agent alone with the exact input it received. Guessing at prompts fixes nothing you cannot reproduce.

---

## 4. Making Runs Replayable

Debugging is only as good as what you recorded.

- **Record inputs and outputs per step:** Store what each agent received and returned as in **Multi-Agent Observability**.
- **Record the exact prompt sent:** Store the final prompt after templates and retrieved text were filled in. The bug is often in what was inserted and not in the template.
- **Record versions:** Note the prompt version and model and tool versions for each run.
- **Record outside data:** Save tool results such as availability so a replay sees the same world.
- **Steady the model:** Replay with temperature 0 or a fixed seed where the API supports it. Some reasoning models ignore or reject these settings and even temperature 0 is not fully deterministic. So replay a few times and look at the pattern rather than one output.
- **Stub other agents:** Feed recorded outputs instead of calling live agents.
- **Use framework checkpoints:** Frameworks with checkpointing such as LangGraph save the state after every step. `get_state_history` lists the saved states of a thread. You can resume from a chosen checkpoint or change a value with `update_state` and rerun from there.

---

## 5. Common Root Causes

In teams of agents the same causes come up again and again.

| Cause | What It Looks Like |
|---|---|
| Name or format mismatch | Kolara against Kolara Gate |
| Silent fallback | Code picks a default instead of raising an error |
| Field lost at a handoff | The next agent never received the date |
| Prompt or model change | A behaviour changed on the day of a release |
| Stale shared data | An agent read a value another agent had changed |
| Order of events | A result arrived before the step it depended on |

---

## 6. Debug a Booking in Python

This example records two safari bookings. One is good and one sent a family to the wrong gate. It compares them and finds where the bad run first went wrong. Then it replays that agent alone and fixes it and runs regression tests.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
GATES = ["Moharli", "Kolara Gate", "Navegaon"]


def norm(name):
    return name.lower().replace(" gate", "").strip()


def availability_agent(request):
    return {"gates_open": GATES, "requested": request["gate"], "date": request["date"]}


def permit_agent(avail):
    gate = avail["requested"] if avail["requested"] in avail["gates_open"] else avail["gates_open"][0]
    return {"gate": gate, "date": avail["date"]}


def permit_agent_fixed(avail):
    wanted = norm(avail["requested"])
    for gate in avail["gates_open"]:
        if norm(gate) == wanted:
            return {"gate": gate, "date": avail["date"]}
    return {"error": f"gate {avail['requested']} is not open on {avail['date']}"}


def record(request):
    steps = [("request", None, request)]
    avail = availability_agent(request)
    steps.append(("availability_agent", request, avail))
    permit = permit_agent(avail)
    steps.append(("permit_agent", avail, permit))
    return steps


def first_bad_step(trace):
    wanted = trace[0][2]["gate"]
    for name, _, out in trace[1:]:
        got = out.get("gate") or out.get("requested")
        if got and norm(got) != norm(wanted):
            return name
    return None


good = record({"family": "Deshmukh", "gate": "Navegaon", "date": "14 Jan"})
bad = record({"family": "Iyer", "gate": "Kolara", "date": "14 Jan"})

print("step 1  compare a good trace and a bad trace")
for (name, _, g), (_, _, b) in zip(good[1:], bad[1:]):
    print(f"  {name:<19} good {g.get('gate', g.get('requested')):<10} bad {b.get('gate', b.get('requested'))}")
print(f"step 2  first step that went wrong in the bad trace: {first_bad_step(bad)}")
recorded_input = bad[2][1]
print(f"step 3  replay permit_agent alone with the recorded input -> {permit_agent(recorded_input)}")
print(f"step 4  replay the fixed permit_agent -> {permit_agent_fixed(recorded_input)}")
tests = [("Kolara", "Kolara Gate"), ("Navegaon", "Navegaon"), ("Kolara Gate", "Kolara Gate"), ("Pangdi", None)]
print("step 5  regression tests from the bug")
for asked, expect in tests:
    out = permit_agent_fixed({"gates_open": GATES, "requested": asked, "date": "14 Jan"})
    ok = out.get("gate") == expect if expect else "error" in out
    print(f"  {asked:<12} -> {out.get('gate') or out.get('error'):<36} {'pass' if ok else 'FAIL'}")
```

### 6.2 What You Will See

Save the file as safari_debug.py and run `python safari_debug.py`.

```text
step 1  compare a good trace and a bad trace
  availability_agent  good Navegaon   bad Kolara
  permit_agent        good Navegaon   bad Moharli
step 2  first step that went wrong in the bad trace: permit_agent
step 3  replay permit_agent alone with the recorded input -> {'gate': 'Moharli', 'date': '14 Jan'}
step 4  replay the fixed permit_agent -> {'gate': 'Kolara Gate', 'date': '14 Jan'}
step 5  regression tests from the bug
  Kolara       -> Kolara Gate                          pass
  Navegaon     -> Navegaon                             pass
  Kolara Gate  -> Kolara Gate                          pass
  Pangdi       -> gate Pangdi is not open on 14 Jan    pass
```

### 6.3 How the Code Works

1. **norm.** Turns a gate name into a simple form such as kolara so Kolara and Kolara Gate compare equal. The fixed agent and the trace check both use it.
2. **record.** Runs a booking and saves each step's input and output.
3. **first_bad_step.** Walks the trace and returns the first step whose gate differs from the request after both are normalised.
4. **The replay.** Calls permit_agent alone with the input recorded in the bad trace.
5. **permit_agent_fixed.** Matches gate names without the word gate and returns an error when nothing matches.
6. **The tests.** Four cases built from the bug including a gate that does not exist.

Look at step 3. Replaying the old permit agent with the recorded input gave Moharli again so the bug was reproduced on demand. Step 4 shows the fix returning Kolara Gate. The last test shows an unknown gate now gives a clear error instead of a quiet fallback.

### 6.4 Try These Changes Yourself

1. Add a gate called Kolara Buffer and see whether the matching still works.
2. Make the availability agent drop the date and see which step goes wrong first.
3. Save the regression tests to a file and run them after every change.

---

## 7. Common Mistakes

Debugging goes in circles when the method is skipped.

### 7.1 Mistakes Teams Make

- Editing prompts before reproducing the bug.
- Looking at the last step instead of the first wrong one.
- Not recording inputs and outputs per step.
- Replaying against live data that has since changed.
- Fixing the bug without adding a test.
- Leaving silent fallbacks in code.

> **Golden Rule**
> 
> Remove silent fallbacks. A clear error is found in minutes while a quiet default can mislead users for weeks.

---

## 8. Interview Questions

These questions check whether you can debug a team of agents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Where should debugging start? | With a reproduction from a recorded trace. |
| Why compare a good run and a bad run? | To see where they first differ. |
| Why look for the earliest wrong step? | Later steps often just follow a wrong input. |
| What is a replay? | Running one agent again with its recorded input. |
| What makes a run replayable? | Recorded inputs and outputs and versions and tool results. |
| Why is replay with temperature 0 not always identical? | Model serving is not fully deterministic and some models ignore temperature. Replay a few times and compare. |
| What should follow every fix? | A regression test built from the bug. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Reproduce from a recorded trace first.
- Compare a good and a bad run step by step.
- Locate where the run first went wrong and replay that agent alone.
- Record enough to make every run replayable.
- Turn every bug into a regression test.

### 9.2 What Comes Next

Fixing bugs one by one is not enough to know a system works well. The next lesson **Evaluating Multi-Agent Performance** covers measuring the whole team.

