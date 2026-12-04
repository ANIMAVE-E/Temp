# Agent Control Flow

*AI Engineer › AI Agent Development › AI Agent Architecture* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-agent-control-flow

By now you know the parts of an agent. Control flow is about the order in which those parts run. Does the agent always do the same steps in a line? Does it take a different path based on a result? Does it loop or wait or do two things at once? These choices decide how predictable and safe an agent is.

![A lab report flow that loops when a scan is blurred and branches on whether values are normal and waits for doctor approval on abnormal results before sending results to the patient and doctor](../images/aad-agent-control-flow/overview.png)

*One small agent with a loop and a branch and a wait and a final send. Most control flow ideas fit in this picture.*

This lesson names each control flow pattern and shows who should decide the path. The code or the model.

---

## 1. Understanding Control Flow

Every program has control flow. Agents are special only because some of the decisions can be made by an LLM instead of by code.

### 1.1 What Is Control Flow?

Control flow is the set of rules for what happens next. After reading a report should the agent check values or ask for a new scan? After checking values should it send the results or wait? Those rules together form the control flow.

### 1.2 Why It Matters for Agents

A clear control flow makes an agent predictable. You can tell which paths exist and test each one. A vague flow where the model decides everything is flexible but much harder to trust for important work.

> 💡 **Think of It Like This**
> 
> Think of the railway tracks around a big junction like Vijayawada. Trains move along tracks one section after another. At a junction the points send a train left or right depending on its route. A loop line lets a train circle back and wait for another train to pass.
> 
> Two platforms can load passengers at the same time. Every train stops at a red signal until the line ahead is clear.
> 
> **Sections in a row are sequence. Junction points are branches. Loop lines are loops. Platforms working together are parallel steps. The red signal is a wait.**

### 1.3 What You Will Learn in This Lesson

- The five control flow patterns that every agent uses
- How a real agent combines them
- The difference between code driven and model driven flow
- Why every transition needs a guard and every loop needs an exit
- How to build a small state machine in Python

---

## 2. A Real Story: The Lab Report Agent

Medical reports are a great place to study control flow because the wrong path can cause real harm.

### 2.1 The Job

Deepa runs a diagnostic lab in Visakhapatnam. Every evening hundreds of blood test reports are ready. Her agent reads each scanned report and checks the values. Normal results go straight to the patient by SMS and to the doctor's portal. Results outside the normal range must first be approved by a doctor. Blurred scans need to be scanned again.

### 2.2 Following One Report

![Lab report agent reading a clear scan with hemoglobin 7.2 then waiting for doctor approval and then sending results to the patient and the doctor at the same time](../images/aad-agent-control-flow/lab-run.png)

*Report LAB-202 took a branch and a wait and a parallel send before it was finished.*

> 💡 **Step by Step**
> 
> - The agent reads the scan of report LAB-202. It is clear and shows a hemoglobin value of 7.2.
> - The normal range used in this example is 12 to 16. Since 7.2 is outside it the agent takes the abnormal branch.
> - It waits for a doctor to approve the report before anyone else sees it.
> - The doctor approves and asks for the patient to be called today.
> - The agent sends the SMS to the patient and the note to the doctor portal at the same time and marks the report done.

A second report LAB-201 had a blurred first scan. The agent looped back and asked for a new scan. The second scan was clear and normal so the results went out without waiting.

---

## 3. Five Control Flow Patterns

Every agent flow is built from five simple patterns. Learn to spot them and you can read any agent design.

### 3.1 Sequence

Steps run one after another. Read the report and then check the values. Sequence is the default when nothing else is needed.

### 3.2 Branch

The flow takes one of several paths based on a condition. Normal values go one way and abnormal values go another. A branch can be decided by a simple rule or by an LLM that classifies the situation.

### 3.3 Loop

The flow repeats a step until something changes. A blurred scan sends the agent back to ask for a new scan. Every loop must have a limit. In the lab agent it is two tries.

### 3.4 Parallel

![Send results splitting into an SMS to the patient and a note on the doctor portal which both join at a check before the flow is done](../images/aad-agent-control-flow/parallel.png)

*Two steps that do not depend on each other run at the same time and the flow waits for both.*

Steps that do not depend on each other can run at the same time. The SMS and the portal note are independent. Running them together saves time. The flow waits until both are finished before it moves on.

### 3.5 Wait

The flow stops until something outside the agent happens. Here it waits for a doctor's approval. While waiting the agent should save its state so it can continue later even if the server restarts. The next lesson covers pausing and resuming in detail.

| Pattern | What It Does | Lab Agent Example |
|---|---|---|
| Sequence | Steps one after another | Read the report then check values |
| Branch | Pick a path based on a condition | Normal values or abnormal values |
| Loop | Repeat until something changes | Ask for a new scan when blurred |
| Parallel | Run independent steps together | SMS and portal note at once |
| Wait | Pause for an outside event | Doctor approval for abnormal results |

---

## 4. Who Decides the Flow

The patterns are the same in every agent. What differs is who decides which path to take.

- **Code Driven Flow:** In a code driven flow the paths are written in code as a fixed graph. The lab agent is code driven. Every possible path is known in advance and can be tested. This suits work where mistakes are costly.
- **Model Driven Flow:** In a model driven flow the LLM picks the next step at every point as you saw in the agent loop. This suits open tasks where the steps cannot be known in advance. It is flexible but harder to test.
- **Hybrid Graphs:** Most production agents mix the two. The overall shape is a fixed graph written in code. Inside some nodes an LLM makes a decision such as classifying a report or writing a summary. Frameworks such as LangGraph are built around this idea and **Agent Frameworks** covers them later in this course.

| Style | Who Picks the Path | Best For |
|---|---|---|
| Code driven | Fixed rules in code | Medical and money and legal flows |
| Model driven | The LLM at every step | Open investigations and research |
| Hybrid | A code graph with LLM decisions inside | Most production agents |

---

## 5. Guards and Exits

Two small rules prevent most control flow accidents.

### 5.1 Guards on Transitions

![Waiting for a doctor leads to a guard that checks whether approval was received and moves to sending results only when it was and otherwise stays paused](../images/aad-agent-control-flow/guard.png)

*A guard is a check that must pass before a transition. No approval means no sending.*

A guard is a condition that must be true before the flow can move. The move from waiting to sending is guarded by the doctor's approval. Without the guard a bug could send an abnormal result to a patient before a doctor saw it.

### 5.2 Every Loop Needs an Exit

A loop without a limit can run forever. The lab agent tries a scan at most twice and then hands the report to a human. Every loop in an agent needs a clear exit like that.

### 5.3 Paused Is a Valid Result

When the doctor has not replied the right final state is paused. It is not done and it is not failed. Treating paused as a real state lets the agent pick the work up later instead of forcing a wrong ending.

> **Golden Rule**
> 
> Guard every transition that leads to an action people cannot undo. In the lab agent no abnormal result can reach a patient without the approval guard passing.

---

## 6. Build a State Machine in Python

Here is the lab agent as a small state machine. Each state checks a condition and moves to the next state with a reason. The two sends run at the same time in a thread pool and the flow waits for both before it moves on.

### 6.1 The Full Code

```python
from concurrent.futures import ThreadPoolExecutor

REPORTS = {
    "LAB-201": {"scans": ["blurred", "clear"], "hemoglobin": 13.8},
    "LAB-202": {"scans": ["clear"], "hemoglobin": 7.2},
}
NORMAL_RANGE = (12.0, 16.0)
MAX_SCAN_TRIES = 2
DOCTOR_APPROVALS = {"LAB-202": "Approved. Please call the patient today."}


def send_sms(report_id):
    return "SMS to patient"


def post_portal_note(report_id):
    return "note on doctor portal"


def move(state, new_state, why):
    print(f"  {state} -> {new_state}: {why}")
    return new_state


def run(report_id, max_steps=10):
    report = REPORTS[report_id]
    state = "READ_REPORT"
    tries = 0
    for _ in range(max_steps):
        if state == "READ_REPORT":
            scan = report["scans"][tries]
            tries += 1
            if scan == "clear":
                state = move(state, "CHECK_VALUES", "scan is clear")
            elif tries < MAX_SCAN_TRIES and tries < len(report["scans"]):
                state = move(state, "READ_REPORT", "scan is blurred so ask for a new one")
            else:
                state = move(state, "NEEDS_HUMAN", "scan still unreadable")
        elif state == "CHECK_VALUES":
            low, high = NORMAL_RANGE
            value = report["hemoglobin"]
            if low <= value <= high:
                state = move(state, "SEND_RESULTS", f"hemoglobin {value} is normal")
            else:
                state = move(state, "WAIT_FOR_DOCTOR", f"hemoglobin {value} is outside {low} to {high}")
        elif state == "WAIT_FOR_DOCTOR":
            approval = DOCTOR_APPROVALS.get(report_id)
            if approval:
                state = move(state, "SEND_RESULTS", f"doctor says {approval}")
            else:
                state = move(state, "PAUSED", "no approval yet so wait")
        elif state == "SEND_RESULTS":
            with ThreadPoolExecutor() as pool:
                jobs = [pool.submit(send_sms, report_id), pool.submit(post_portal_note, report_id)]
                sent = [job.result() for job in jobs]
            state = move(state, "DONE", f"sent at the same time: {' and '.join(sent)}")
        else:
            return state
    return "STOPPED_AT_LIMIT"


if __name__ == "__main__":
    for report_id in REPORTS:
        print(report_id)
        print("  Final state:", run(report_id))
        print()
```

### 6.2 What You Will See

Save the file as `lab_flow.py` and run `python lab_flow.py`.

```text
LAB-201
  READ_REPORT -> READ_REPORT: scan is blurred so ask for a new one
  READ_REPORT -> CHECK_VALUES: scan is clear
  CHECK_VALUES -> SEND_RESULTS: hemoglobin 13.8 is normal
  SEND_RESULTS -> DONE: sent at the same time: SMS to patient and note on doctor portal
  Final state: DONE

LAB-202
  READ_REPORT -> CHECK_VALUES: scan is clear
  CHECK_VALUES -> WAIT_FOR_DOCTOR: hemoglobin 7.2 is outside 12.0 to 16.0
  WAIT_FOR_DOCTOR -> SEND_RESULTS: doctor says Approved. Please call the patient today.
  SEND_RESULTS -> DONE: sent at the same time: SMS to patient and note on doctor portal
  Final state: DONE
```

### 6.3 How the Code Works

1. **States.** The flow moves between named states such as READ_REPORT and CHECK_VALUES and WAIT_FOR_DOCTOR.
2. **move.** Every transition goes through `move` which prints the old state and the new state and the reason.
3. **The loop.** A blurred scan sends the flow back to READ_REPORT. After two tries it goes to NEEDS_HUMAN.
4. **The branch.** CHECK_VALUES compares the value with `NORMAL_RANGE` and picks a path.
5. **The guard.** WAIT_FOR_DOCTOR moves on only when an approval exists. Otherwise it ends in PAUSED.
6. **The parallel step.** SEND_RESULTS starts `send_sms` and `post_portal_note` together with a `ThreadPoolExecutor`. Calling `result()` on both jobs is the join. The flow reaches DONE only after both sends finish.
7. **The safety limit.** `max_steps` stops the whole flow if something unexpected keeps it moving.

### 6.4 Try These Changes Yourself

1. Clear `DOCTOR_APPROVALS`. Report LAB-202 should end in PAUSED.
2. Give LAB-201 two blurred scans before the clear one. It should end in NEEDS_HUMAN because of the two try limit.
3. Add a new state that sends a reminder to the doctor when a report has been paused.

---

## 7. Common Mistakes

Control flow mistakes often stay hidden until a rare path is taken in production.

### 7.1 Mistakes Teams Make

- Letting the model decide paths in flows where a mistake could harm people.
- Writing loops without a limit or without a human exit.
- Running dependent steps in parallel so one reads data the other has not written yet.
- Treating a pause as a failure and dropping the work.
- Not logging transitions so nobody knows which path a task took.

> **Golden Rule**
> 
> Log every transition with its reason. When something goes wrong the path the agent took is the first thing you need.

---

## 8. Interview Questions

Control flow questions often ask you to draw a small flow. Name each pattern as you draw it.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Which basic patterns make up any agent flow? | Sequence and branch and loop and parallel and wait. |
| What is the difference between code driven and model driven flow? | Code driven paths are fixed in code. Model driven paths are chosen by the LLM at each step. |
| What is a guard? | A condition that must be true before the flow can move to the next state. |
| Why must loops have a limit? | Without one a stuck loop can run forever and waste money. |
| When should two steps run in parallel? | When neither step needs the result of the other. |

---

## 9. Quick Revision

Here is control flow in a few lines.

### 9.1 Points to Remember

- Control flow decides what happens next in an agent.
- The five patterns are sequence and branch and loop and parallel and wait.
- Code driven flows are predictable. Model driven flows are flexible. Most agents mix both.
- Guard every transition that leads to an action people cannot undo.
- Every loop needs a limit and a human exit.
- Paused is a valid state and the work must be picked up later.

### 9.2 What Comes Next

Pausing and resuming raise a bigger question. How does a task move from start to finish across minutes or days? In the next lesson **Agent Execution Lifecycle** you will follow a task through every stage of its life.

