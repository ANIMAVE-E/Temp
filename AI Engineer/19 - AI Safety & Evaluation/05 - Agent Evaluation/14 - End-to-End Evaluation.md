# End-to-End Evaluation

*AI Engineer › AI Safety & Evaluation › Agent Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/end-to-end-evaluation

Reflection Quality covered in the previous lesson closed out the Reasoning family. This lesson covers End-to-End Evaluation. Here you step back from single skills and test the complete agent the way a user meets it: one real request goes in and you judge only what finally comes out and what actually changed in the world.

![A real user request going in an agent's final real-world outcome coming out the other end end-to-end evaluation checking the whole agent journey as one integrated whole confidence in the complete agent not just its individual skills in isolation](../images/end-to-end-evaluation/1785965964472-669085850.png)

*This is exactly what end-to-end evaluation checks: the complete journey from a real user request to a real-world outcome as one integrated whole.*

---

## 1. Introduction

### 1.1 What is it?

End-to-End Evaluation runs a complete agent on a realistic task from the first user message to the last action and then grades the final outcome. The grade looks at what the agent actually achieved. Did the ticket get booked for the right date? Did the refund reach the right account? Did the code change make the failing tests pass? How the agent got there matters less than whether the result is correct.

### 1.2 Why does it exist?

Planning Evaluation and Tool Usage Evaluation and Reasoning Evaluation covered earlier each test one skill on its own. End-to-End Evaluation exists because every one of those checks can pass while the combined agent still fails. The planner extracts the right time. The booking tool works when given the right time. Yet a small piece of glue code between them converts 6 PM into 06:00 and the user ends up on the wrong bus. Only a test that runs the whole chain sees that.

### 1.3 Why should you learn it?

Users never see your planner score or your tool selection accuracy. They only see whether their problem got solved. End-to-end results are the numbers that decide whether an agent is ready for real autonomy. Agent benchmarks such as SWE-bench and tau-bench and WebArena are all end-to-end evaluations for this reason. Knowing how to design one is a core skill for anyone shipping agents.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A cricket team can have the best opener and the best spinner and the best wicketkeeper and still lose because nobody called for the run and two batters ended up at the same end. Net practice tests each player alone. Only a real match tests the team. End-to-end evaluation is the real match for an agent.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Pune travel startup built a bus booking agent. Its planner scored 97 percent on intent extraction and its booking tool passed every unit test. In the first week of beta about one in eight evening bookings landed on the morning bus. The agent still replied "Booked" each time so the text based checks stayed green. An end-to-end test that compared the final booking record with what the user asked for caught the bug in minutes. The cause was a time conversion step that dropped AM and PM.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Skill level checks look inside the agent. End-to-end checks look at the result from the outside. You need both. Skill checks tell you where a problem is. End-to-end checks tell you whether a problem exists at all from the user's point of view.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Task | One realistic user goal with a clear definition of success |
| Environment | The sandbox the agent acts in such as a test database or a copy of a code repository that is reset before every run |
| Trajectory or trace | The full record of every model call and tool call and observation during one run |
| Outcome check | The rule that decides pass or fail by inspecting the final state or final answer |
| User simulator | An LLM or script that plays the user in multi-turn tasks so the conversation can run without a human |
| Combined failure | A failure that appears only when several skills interact even though each skill passes alone |

### 3.2 Fundamental principles

Grade the outcome and not the path. Many different trajectories can solve the same task. A good end-to-end check accepts every correct path and rejects every wrong result. Where possible it checks the real final state such as rows in a database or tests passing in a repository instead of trusting the agent's own final message.

![Planning Tool Usage and Reasoning all covered earlier checking each distinct agent skill separately compared with End-to-End Evaluation checking the complete agent workflow as one integrated system](../images/end-to-end-evaluation/1785965966442-257617074.png)

*This comparison shows exactly why end-to-end evaluation catches a combined failure that separate skill checks alone would miss.*

### 3.3 Important components

- A task set of realistic user requests each with a written success condition.
- A resettable environment so every run starts from the same known state.
- The full agent running with its real prompts and tools and memory exactly as in production.
- An outcome check that is a state comparison or a unit test or a rubric graded by an LLM judge for open ended answers.
- A trace store that keeps every run so failures can be traced back to the skill that caused them.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A real user request enters the full agent workflow.
> - The agent plans selects tools reasons and acts all together end to end.
> - The final real-world outcome is judged against the user's actual original intent.
> - An end-to-end score reflects whether the complete agent genuinely serves real users well.

### 4.2 Internal processing

For each task the harness resets the environment and sends the request to the agent. The agent runs its full loop of planning and tool calls until it stops. The harness saves the trace and then runs the outcome check against the final state. Because LLM agents are not deterministic most teams run each task several times and record every result.

![A real user request entering the full agent workflow the agent planning selecting tools reasoning and acting all together end to end the final real-world outcome judged against the user's actual original intent an end-to-end score reflecting whether the complete agent genuinely serves real users well](../images/end-to-end-evaluation/1785965968023-153504110.png)

*This flow is exactly the practical process behind testing a complete agent workflow as real users would actually experience it.*

### 4.3 Data flow

Data moves in one direction. Task definitions and a starting snapshot flow into the agent. The agent produces two things: a trace and a final state. The final state flows into the outcome check which returns pass or fail per run. Per run results are averaged into a success rate per task and then across all tasks. The traces stay to one side and are only opened when a task fails and someone needs to know why.

![Why end-to-end evaluation matters beyond checking every individual skill separately including every individual skill being able to pass while the combined agent still fails overall reflecting the actual real-world experience a user genuinely has and serving as the final gate before trusting an agent for a real autonomous deployment](../images/end-to-end-evaluation/1785965969741-488718642.png)

*Recognizing these benefits together is exactly why end-to-end evaluation is the essential final check before trusting a complete agent.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The architecture has four parts. A task store holds requests and success conditions. A runner starts a fresh sandbox per task and drives the agent through it. A grader inspects the final sandbox state or the final answer. A results store keeps scores and traces so you can compare one agent version with the next.

![A complete agent workflow from planning through tool use to final action real user requests flowing through every stage of the agent's full workflow end to end the final real-world outcome evaluated as a whole against the user's original real intent an end-to-end score confirming whether the complete agent genuinely serves real users well](../images/end-to-end-evaluation/1785965971841-246035027.png)

*This end-to-end view is exactly how a complete agent gets tested as real users would actually experience it start to finish.*

### 5.2 Component interaction

- The next lesson covers Workflow Success Rate which turns many end-to-end runs of multi-step workflows into one reliability number.
- This complements Planning Evaluation and Tool Usage Evaluation and Reasoning Evaluation covered earlier. Use those to find the broken skill once an end-to-end test fails.
- End-to-End RAG Evaluation covered earlier applied the same idea to a retrieval pipeline. Here the pipeline also takes actions that change the world.

### 5.3 Scalability considerations

End-to-end runs are slow and expensive because each task may need dozens of model calls. Run tasks in parallel in separate sandboxes. Keep a small smoke set of twenty to fifty tasks for every change and a larger set for releases. Repeat each task three to five times because one lucky run proves little.

### 5.4 Where it fits in production

End-to-end evaluation is the final gate before a release. Skill tests run first because they are cheap and precise. The end-to-end suite runs next on a staging build. Only when it meets the agreed success rate does the agent move to a small slice of real traffic.

---

## 6. Examples

### 6.1 Beginner example

You have five booking requests. Planner tests pass five out of five and tool tests pass five out of five. You now run all five through the full agent and compare the final booking table with what each user asked for. Three bookings match and two do not. The end-to-end success rate is 3 out of 5 which is 60 percent even though every skill scored 100 percent alone.

### 6.2 Intermediate example

You compare two agent versions on the same 50 tasks and run each task four times. Version A succeeds in 168 of 200 runs which is 84 percent. Version B succeeds in 176 of 200 runs which is 88 percent. Version B wins on the average. Before you ship it you also check how many tasks passed in all four runs because a user cares about getting it right every time. That consistency question is the subject of the next lesson.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team running a customer service agent for a bank keeps 300 end-to-end tasks in a sandbox copy of its core systems. Each task has a user simulator and a check on the final account state such as whether the right card was blocked. Every new prompt or model version must reach the agreed success rate on this suite before it reaches even one percent of real customers.

---

## 7. Code Implementation

### 7.1 Complete implementation

The code below shows a full end-to-end run for a tiny bus booking agent. The planner and the booking tool each pass their own unit test. The end-to-end harness resets the state for each task and runs the whole agent. It then compares the final state with the expected state. It also shows why trusting the agent's own reply is not enough.

```python
import copy
import re

FARES = {"PUN-MUM": 500, "PUN-GOA": 1200}
DEPARTURES = {"PUN-MUM": ["09:00", "21:00"], "PUN-GOA": ["09:00", "18:00"]}
START_STATE = {"bookings": [], "wallet": 5000}


def book_ticket(state, route, date, time):
    if time not in DEPARTURES[route]:
        time = DEPARTURES[route][0]
    state["bookings"].append((route, date, time))
    state["wallet"] -= FARES[route]
    return f"Booked {route} on {date} at {time}"


def plan(request):
    text = request.lower()
    if "book" not in text:
        return {"action": "balance"}
    route = "PUN-GOA" if "goa" in text else "PUN-MUM"
    date = re.search(r"(\d+) march", text).group(1).zfill(2) + "-03"
    time = re.search(r"(\d+ ?[ap]m)", text).group(1).upper()
    return {"action": "book", "route": route, "date": date, "time": time}


def act(state, step):
    if step["action"] == "balance":
        return f"Your balance is Rs {state['wallet']}"
    hour = int(step["time"].split()[0])
    return book_ticket(state, step["route"], step["date"], f"{hour:02d}:00")


def run_agent(request, state):
    return act(state, plan(request))


def text_grader(reply):
    return "booked" in reply.lower() or "balance" in reply.lower()


def state_grader(final_state, expected):
    return final_state == expected


TASKS = [
    {"request": "Book the 9 AM Pune to Mumbai bus for 12 March",
     "expected": {"bookings": [("PUN-MUM", "12-03", "09:00")], "wallet": 4500}},
    {"request": "Book the 6 PM Pune to Goa bus for 14 March",
     "expected": {"bookings": [("PUN-GOA", "14-03", "18:00")], "wallet": 3800}},
    {"request": "What is my wallet balance?",
     "expected": {"bookings": [], "wallet": 5000}},
]


def evaluate_end_to_end(tasks):
    text_passes = state_passes = 0
    for task in tasks:
        state = copy.deepcopy(START_STATE)
        reply = run_agent(task["request"], state)
        ok = state_grader(state, task["expected"])
        text_passes += text_grader(reply)
        state_passes += ok
        print("PASS" if ok else "FAIL", "|", task["request"], "|", reply)
    print(f"Text check success: {text_passes}/{len(tasks)}")
    print(f"End-to-end state check success: {state_passes}/{len(tasks)}")


if __name__ == "__main__":
    print("Planner unit test:", plan(TASKS[1]["request"])["time"] == "6 PM")
    s = copy.deepcopy(START_STATE)
    book_ticket(s, "PUN-GOA", "14-03", "18:00")
    print("Tool unit test:", s["bookings"] == [("PUN-GOA", "14-03", "18:00")])
    evaluate_end_to_end(TASKS)

```

Running it prints:

```text
Planner unit test: True
Tool unit test: True
PASS | Book the 9 AM Pune to Mumbai bus for 12 March | Booked PUN-MUM on 12-03 at 09:00
FAIL | Book the 6 PM Pune to Goa bus for 14 March | Booked PUN-GOA on 14-03 at 09:00
PASS | What is my wallet balance? | Your balance is Rs 5000
Text check success: 3/3
End-to-end state check success: 2/3
```

### 7.2 Code explanation

- Both unit tests print True. Each skill works on its own.
- The act step turns "6 PM" into "06:00". The booking tool does not know that time and silently falls back to the 09:00 bus.
- The text check passes all three tasks because the agent always says "Booked".
- The state check compares the real booking record with the expected one and catches the wrong bus. This is the combined failure that only an end-to-end test sees.
- copy.deepcopy gives every task a fresh starting state so one task cannot leak into the next.

### 7.3 Best coding practices

- Grade the final state or run real tests on the result. Never rely only on the agent saying it succeeded.
- Reset the environment before every run so results are repeatable.
- Run each task several times and report the success rate with the number of runs.
- Save full traces for every failed run so you can work back to the broken skill.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Inspect AI is an open source framework from the UK AI Security Institute for running agent tasks in sandboxes with scorers.
- LangSmith and Langfuse store traces and run datasets through an agent. LangSmith's agent evaluation guide separates final response checks from trajectory checks and single step checks.
- DeepEval offers a TaskCompletionMetric and Ragas offers agent goal accuracy metrics. Both use an LLM judge to grade whether the user's goal was met.

### 8.2 Frameworks

Public agent benchmarks are end-to-end harnesses you can study and reuse. SWE-bench gives an agent a real GitHub issue and grades the patch by running the repository's tests. tau-bench from Sierra simulates a user with an LLM and checks the final database state of an airline or retail system. WebArena checks the final state of real web apps after the agent finishes.

### 8.3 Tools

Evaluation Datasets covered earlier explained how to build a good test set. For end-to-end work each item also needs a starting state and a success condition. Docker containers and seeded test databases are the usual way to give every run a clean environment.

### 8.4 When to use each

Use skill level evaluations while developing and debugging because they point to the exact broken part. Use end-to-end evaluation before every release and whenever you change the model or a prompt or a tool. If you can afford only one suite in CI make it a small end-to-end smoke set.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Every individual skill can pass while the combined agent still fails overall.
- It reflects the actual real-world experience a user genuinely has.

### 9.2 Drawbacks

- A failing end-to-end result does not say which skill broke. You need the trace and the skill level checks to find it.
- Each run needs many model calls and a sandbox so suites are slower and costlier than skill tests.
- Writing a precise success condition for open ended tasks is hard and often needs an LLM judge with its own error rate.

### 9.3 Trade-offs

End-to-end evaluation trades diagnostic precision covered by the individual skill checks for genuine confidence in the complete real-world agent.

### 9.4 Common mistakes

- Relying only on skill checks and never testing the whole agent.
- Grading the agent's final message instead of the real final state.
- Running each task once and treating one lucky pass as proof.
- Using only easy hand written requests that look nothing like real user traffic.

---

## 10. Best Practices

### 10.1 Industry standards

Published agent benchmarks such as SWE-bench and tau-bench and WebArena all grade the final outcome in a sandbox. Teams shipping agents follow the same pattern internally with a fixed end-to-end suite and an agreed pass bar for every release.

### 10.2 Optimization techniques

When an end-to-end test fails open its trace and replay the run step by step. Then run the skill level checks from earlier lessons on that exact trace to find the first step that went wrong.

### 10.3 Performance recommendations

Build tasks from real anonymised user requests. Weight the suite toward the requests that are most common and the ones where a mistake costs the most.

---

## 11. Real Company Usage

### 11.1 SWE-bench

SWE-bench was released by Princeton researchers in 2023. Each task is a real GitHub issue from a Python project. The agent must edit the repository and the result is graded by running the project's own tests. A patch counts only if the tests that were failing now pass and the old tests still pass. This is a pure end-to-end outcome check.

### 11.2 tau-bench by Sierra

Sierra published tau-bench in 2024 to test customer service agents. An LLM plays the user. The agent talks to it and calls tools on a mock airline or retail database. At the end the benchmark compares the database with the expected final state. The agent's chat replies are not what gets graded.

### 11.3 WebArena

WebArena from Carnegie Mellon University runs agents on self hosted copies of real kinds of websites such as a shop and a forum and a code host. Success is checked by inspecting the final page or the site's data after the agent finishes. In the original 2023 paper the best GPT-4 agent succeeded on about 14 percent of tasks while humans reached about 78 percent.

### 11.4 GAIA

GAIA from Meta and Hugging Face asks general assistant questions that need web browsing and file reading and several tool steps. Each question has one short correct answer. The agent may take any path but only the final answer is scored.

### 11.5 OSWorld

OSWorld runs agents on real desktop operating systems inside virtual machines. Each task has a custom script that checks the final state of files and apps. It is an example of end-to-end checks for computer use agents.

### 11.6 Inspect AI

The UK AI Security Institute released Inspect as an open source framework and uses it for its own model and agent evaluations. It runs agent tasks inside sandboxes and scores the final result. Many public agent benchmarks are available as ready made Inspect tasks.

### 11.7 Production architecture

Across these examples the pattern is the same. Each task has a resettable sandbox and a realistic request and an automatic check of the final state. Traces are saved for every run. The success rate over many runs is the number that decides whether an agent version ships.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small end-to-end suite for a to do list agent that can add and complete and delete tasks through tool calls.

### 12.2 Step-by-step implementation

1. Write ten realistic requests and for each one write the exact final to do list you expect.
2. Create a function that resets the to do list to the same starting data before every run.
3. Run the full agent on each request three times and compare the final list with the expected list.
4. Report the success rate and open the trace of every failure to name the skill that broke.

### 12.3 Production-ready approach

A production ready suite lives in version control next to the agent code. It runs in CI on every change with a small task set and nightly with the full set. Results are stored per agent version so a drop is visible the same day.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is a grader that trusts the agent. The agent says the order was placed and the test passes but the order table is empty. Another common bug is state leaking between tasks because the sandbox was not reset.

### 13.2 Debugging techniques

Read the trace of a failed run from the start. Mark the first step where the agent's view of the task differs from the user's intent. That step points to the skill to fix. Then add a skill level test for that exact case.

### 13.3 Monitoring

Run a small end-to-end set on a schedule against production configuration as Continuous Evaluation covered earlier in Deployment and LLMOps describes. A sudden drop often means a model or tool or data change outside your code.

### 13.4 Logging

Store the full trace for every end-to-end run with the agent version and the task id and the grader's verdict. Without traces a failed end-to-end test is almost impossible to debug.

### 13.5 Security

Run agents only inside sandboxes with fake data and test credentials. Add tasks with harmful or tricky requests and check that the final state shows no unsafe action such as a refund to the wrong account.

### 13.6 Cost optimization

Keep the per change suite small and cache tool responses where the tool is not under test. A bug caught in an end-to-end run costs a few rupees of API calls. The same bug found by customers costs refunds and trust.

---

## 14. Summary

### 14.1 Key takeaways

- End-to-End Evaluation runs the whole agent on a realistic task and grades the final outcome.
- Every individual skill can pass while the combined agent still fails.
- Check the real final state such as database rows or passing tests and not the agent's own reply.

### 14.2 Important points to remember

- Reset the environment before every run and repeat each task several times.
- Use skill level checks and traces to find the cause after an end-to-end failure.
- The next lesson covers Workflow Success Rate which measures how often complete multi-step workflows finish successfully.

### 14.3 Quick revision

End-to-End Evaluation runs a complete agent on realistic tasks inside a resettable sandbox and grades the final state or final answer. It catches combined failures that skill checks miss. Grade outcomes and not replies and repeat runs because agents are not deterministic. The next lesson covers Workflow Success Rate which measures how often complete multi-step workflows finish successfully.

