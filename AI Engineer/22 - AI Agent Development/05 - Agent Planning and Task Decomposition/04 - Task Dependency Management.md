# Task Dependency Management

*AI Engineer › AI Agent Development › Agent Planning and Task Decomposition* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-task-dependency-management

Once a goal is broken into subtasks the next question is order. Some tasks need the result of another. A few can start right away. Some must wait for two or three others. Getting this wrong means the agent either waits when it did not need to or starts a task before its inputs exist. Dependency management is how an agent keeps track of what each task waits for and runs every task as soon as it can.

![Dependency management flow. Take the steps and their needs and build a graph. Check for cycles or missing steps and fix the plan if there are any. Otherwise run every ready step and mark it done so the steps after it can start and repeat](../images/aad-task-dependency-management/overview.png)

*Build the graph and check it once. Then keep running whatever is ready.*

In this lesson you will turn a real process into a dependency graph and run it in waves. You will find the chain of steps that decides the total time and see what happens when a step fails or the graph has a loop.

---

## 1. Understanding Task Dependencies

A handful of terms describe how one task holds up another.

- **Dependency:** A rule that one task needs another to finish first. The pharmacy bill needs the final prescription.
- **Dependency graph:** All tasks drawn as boxes with arrows from each task to the tasks that wait for it.
- **Ready task:** A task whose needs are all done so it can start now.
- **Wave:** A group of tasks that become ready at the same moment and can run side by side.
- **Critical path:** The longest chain of waiting tasks. It decides the earliest time the whole goal can finish.
- **Cycle:** Tasks that wait for each other in a loop so none of them can ever start.

> 💡 **Think of It Like This**
> 
> Think of building a house in Jamshedpur. The foundation must be laid before the walls go up. Once the walls stand the plumber and the electrician can work in the same week because neither needs the other. Painting waits for both of them.
> 
> A good contractor does not make the electrician sit idle until the plumber leaves. A good contractor also knows that the roof slab takes the longest to cure so that is the job to start early and watch closely.
> 
> **Walls waiting for the foundation is a dependency. Plumber and electrician working together is a wave. The slab curing time sits on the critical path.**

---

## 2. A Real Story: The Long Wait for Discharge

Every hospital has the same complaint from families. The doctor says the patient can go home and then the family waits for hours.

### 2.1 The Setup

Sunita runs patient services at a private hospital in Jamshedpur. Her agent handles the discharge work once a doctor clears a patient. There are eight steps including the discharge summary and the pharmacy bill and the insurance approval and the final bill.

### 2.2 What Went Wrong

The agent ran the eight steps one after another in the order they appeared on the checklist. Insurance approval is the slowest step at about 90 minutes but it sat sixth on the list so it started late. Families waited around 200 minutes after the doctor's word. The ambulance and room charges steps sat idle even though they needed nothing.

### 2.3 A Graph Instead of a List

Sunita's team gave every step a list of what it needs. The agent now builds a graph and starts every step whose needs are met. The insurance request goes out the moment the summary and the pharmacy bill exist.

![Discharge dependency graph. Discharge summary leads to insurance approval. Final prescription leads to pharmacy bill which also leads to insurance approval. Insurance approval and room charges lead to final bill. Final bill and book ambulance and discharge summary lead to send patient home. The red boxes form the critical path](../images/aad-task-dependency-management/discharge-graph.png)

*Red boxes are the critical path. Any delay there delays the patient going home.*

Running the graph in waves looks like this for one patient.

![The discharge agent runs five waves. Four steps with no needs start at minute zero. Pharmacy billing begins at minute ten. Insurance approval starts at minute forty. The final bill starts at minute one hundred and thirty. The patient goes home after one hundred and fifty minutes](../images/aad-task-dependency-management/discharge-waves.png)

*Four steps start together. The patient is home in 150 minutes instead of 200.*

> 💡 **Step by Step**
> 
> - The agent finds four steps with no needs and starts all of them at once.
> - At minute 10 the prescription is ready so the pharmacy bill starts.
> - At minute 40 both the summary and the pharmacy bill exist so the insurance request goes out.
> - The insurer approves at minute 130 and the final bill is made.
> - At minute 145 the bill is paid and the ambulance is already waiting.
> - The patient leaves at minute 150. The agent reports that insurance approval was the longest wait.

---

## 3. Kinds of Dependencies

Not every arrow in a graph means the same thing. Knowing the kind helps the agent decide what to do when something is late.

| Kind | What It Means | Hospital Example |
|---|---|---|
| Data | A task needs another task's output | Insurance needs the discharge summary |
| Order | A task must happen after another even without using its output | The patient leaves only after the bill is paid |
| Resource | Two tasks need the same person or tool | One doctor writes the summary and signs the prescription |
| Approval | A task waits for a person to say yes | The insurer approves the claim |

Data and order arrows are fixed. Resource arrows can sometimes be removed by adding another person or tool. Approval arrows are often the slowest and are worth starting as early as the graph allows.

> **Golden Rule**
> 
> Start the longest waiting task as early as its needs allow. Shortening the critical path is the only way to finish sooner.

---

## 4. When the Graph Goes Wrong

Graphs written by people or by models contain mistakes. Check for them before running anything.

- **Missing step:** A task needs something that is not in the plan. Such as a feedback form nobody added. Stop and fix the plan.
- **Cycle:** Tasks wait for each other in a loop. The summary waits for the final bill which waits for insurance which waits for the summary. Nothing can start so report the loop.
- **Failed step:** Only the tasks that depend on it must wait. Everything else carries on.
- **Hidden dependency:** Two tasks look independent but share a resource. Running them together causes a clash.

The failed step case matters a lot in practice. If the ambulance booking fails only the final step waits. Insurance and billing keep moving while the agent books another ambulance.

---

## 5. Build a Dependency Runner in Python

Here is the discharge process as a graph. The code groups steps into waves and finds the critical path. It also shows which steps a failure blocks and catches a missing step and a cycle.

### 5.1 The Full Code

```python
STEPS = {
    "discharge_summary": (40, []),
    "final_prescription": (10, []),
    "room_charges": (10, []),
    "book_ambulance": (10, []),
    "pharmacy_bill": (20, ["final_prescription"]),
    "insurance_approval": (90, ["discharge_summary", "pharmacy_bill"]),
    "final_bill": (15, ["insurance_approval", "room_charges"]),
    "send_patient_home": (5, ["final_bill", "book_ambulance", "discharge_summary"]),
}


def check_graph(steps):
    problems = []
    for name, (_, needs) in steps.items():
        for need in needs:
            if need not in steps:
                problems.append(f"{name} needs {need} which is not a step")
    return problems


def waves(steps):
    left = {name: set(needs) for name, (_, needs) in steps.items()}
    result = []
    while left:
        ready = sorted(name for name, needs in left.items() if not needs)
        if not ready:
            raise ValueError("cycle between " + " and ".join(sorted(left)))
        result.append(ready)
        for name in ready:
            del left[name]
        for needs in left.values():
            needs.difference_update(ready)
    return result


def critical_path(steps, order):
    finish, came_from = {}, {}
    for wave in order:
        for name in wave:
            minutes, needs = steps[name]
            start = max((finish[n] for n in needs), default=0)
            came_from[name] = max(needs, key=lambda n: finish[n]) if needs else None
            finish[name] = start + minutes
    last = max(finish, key=finish.get)
    path = [last]
    while came_from[path[-1]]:
        path.append(came_from[path[-1]])
    return finish[last], list(reversed(path))


def blocked_by(failed, steps):
    blocked, changed = set(), True
    while changed:
        changed = False
        for name, (_, needs) in steps.items():
            if name not in blocked and any(n == failed or n in blocked for n in needs):
                blocked.add(name)
                changed = True
    return sorted(blocked)


print("Graph problems:", check_graph(STEPS) or "none")
order = waves(STEPS)
for i, wave in enumerate(order, 1):
    print(f"Wave {i}: {', '.join(wave)}")

one_by_one = sum(minutes for minutes, _ in STEPS.values())
total, path = critical_path(STEPS, order)
print(f"\nOne step at a time: {one_by_one} minutes")
print(f"Ready steps together: {total} minutes")
print("Critical path:", " > ".join(path))

print("\nIf book_ambulance fails these steps must wait:", ", ".join(blocked_by("book_ambulance", STEPS)))
print("If pharmacy_bill fails these steps must wait:", ", ".join(blocked_by("pharmacy_bill", STEPS)))

broken = dict(STEPS)
broken["discharge_summary"] = (40, ["final_bill"])
broken["send_patient_home"] = (5, ["final_bill", "book_ambulance", "discharge_summary", "feedback_form"])
print("\nAfter two bad edits")
print("Graph problems:", check_graph(broken))
try:
    waves({k: v for k, v in broken.items() if k != "send_patient_home"})
except ValueError as error:
    print("Planner says:", error)
```

### 5.2 What You Will See

Save the file as `discharge_graph.py` and run `python discharge_graph.py`.

```text
Graph problems: none
Wave 1: book_ambulance, discharge_summary, final_prescription, room_charges
Wave 2: pharmacy_bill
Wave 3: insurance_approval
Wave 4: final_bill
Wave 5: send_patient_home

One step at a time: 200 minutes
Ready steps together: 150 minutes
Critical path: discharge_summary > insurance_approval > final_bill > send_patient_home

If book_ambulance fails these steps must wait: send_patient_home
If pharmacy_bill fails these steps must wait: final_bill, insurance_approval, send_patient_home

After two bad edits
Graph problems: ['send_patient_home needs feedback_form which is not a step']
Planner says: cycle between discharge_summary and final_bill and insurance_approval
```

### 5.3 How the Code Works

1. **STEPS.** Each step has its minutes and the steps it needs.
2. **check_graph.** Reports any need that is not a real step.
3. **waves.** Repeatedly takes every step with no unmet needs. When nothing is ready but steps remain it reports a cycle.
4. **critical_path.** Works out when each step can finish and follows the latest need backwards from the last step.
5. **blocked_by.** Collects every step that depends on a failed step directly or through others.

### 5.4 Waves Versus Starting the Moment a Step Is Ready

The waves function groups steps by level in the graph. It is not a timetable. If the agent waited for a whole wave to finish before starting the next one the discharge would take 170 minutes. Wave 1 ends at 40 then pharmacy at 60 then insurance at 150 then the bill at 165 and home at 170. The 150 minutes from critical_path assume something better. Each step starts the moment its own needs are done. The pharmacy bill starts at minute 10 and does not wait for the discharge summary.

The waves function is a version of Kahn's algorithm for topological sorting. Python ships the same idea in the standard library module graphlib. Its TopologicalSorter hands out ready steps and accepts a done signal for each one so a runner can start work as soon as it is unblocked. The code below uses it with a simple clock to replay the discharge.

```python
import heapq
from graphlib import TopologicalSorter

STEPS = {
    "discharge_summary": (40, []),
    "final_prescription": (10, []),
    "room_charges": (10, []),
    "book_ambulance": (10, []),
    "pharmacy_bill": (20, ["final_prescription"]),
    "insurance_approval": (90, ["discharge_summary", "pharmacy_bill"]),
    "final_bill": (15, ["insurance_approval", "room_charges"]),
    "send_patient_home": (5, ["final_bill", "book_ambulance", "discharge_summary"]),
}

sorter = TopologicalSorter({name: needs for name, (_, needs) in STEPS.items()})
sorter.prepare()
clock, running = 0, []
while sorter.is_active():
    for name in sorted(sorter.get_ready()):
        print(f"minute {clock:3}: start {name}")
        heapq.heappush(running, (clock + STEPS[name][0], name))
    clock, name = heapq.heappop(running)
    sorter.done(name)
print(f"minute {clock:3}: patient is home")
```

Running it prints this timeline.

```text
minute   0: start book_ambulance
minute   0: start discharge_summary
minute   0: start final_prescription
minute   0: start room_charges
minute  10: start pharmacy_bill
minute  40: start insurance_approval
minute 130: start final_bill
minute 145: start send_patient_home
minute 150: patient is home
```

Neither version handles resource arrows. If one doctor must both write the summary and sign the prescription those two steps cannot really start together at minute 0. A real runner keeps a count of free people or tool slots and starts a ready step only when one is free.

### 5.5 Where You Will Meet This Again

LangGraph runs all the nodes triggered in the same step side by side. Workflow tools such as Apache Airflow schedule tasks from a dependency graph called a DAG. Build tools such as Make decide what to rebuild the same way. Once you can read a dependency graph you can reason about all of them.

### 5.6 Try These Changes Yourself

1. Cut insurance approval to 30 minutes and see which chain becomes the critical path.
2. Make `book_ambulance` need `final_bill` and check the new total time.
3. Fail `discharge_summary` and list everything that must wait.

---

## 6. Common Mistakes

Dependency mistakes make an agent slow or make it start work too early.

### 6.1 Mistakes Teams Make

- Running steps in list order when many could run together.
- Adding arrows that are not real so steps wait for no reason.
- Missing a real arrow so a step starts before its input exists.
- Stopping the whole plan when one step fails instead of only its dependents.
- Never checking for cycles so the agent waits forever.

> **Golden Rule**
> 
> Every arrow in the graph must be a real need. Extra arrows slow the agent and missing arrows break it.

---

## 7. Interview Questions

Dependency questions are common because the same ideas appear in build systems and workflow engines and schedulers.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a dependency graph? | Tasks as boxes with arrows showing which task waits for which. |
| How do you find which tasks can run now? | Pick every task whose needs are all done. |
| What is the critical path? | The longest chain of waiting tasks. It sets the earliest finish time. |
| How do you detect a cycle? | If tasks remain but none is ready they are waiting on each other. |
| What happens to other tasks when one fails? | Only its dependents wait. Independent tasks keep running. |
| Which algorithm orders tasks in a dependency graph? | A topological sort such as Kahn's algorithm. Python has it in graphlib.TopologicalSorter. |
| Why not wait for a whole wave to finish? | A slow step in the wave would hold up steps whose own needs are already done. Start each step as soon as it is ready. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- Give every task a list of what it needs.
- Run all ready tasks together in waves.
- The critical path decides the total time so start it early.
- Check for missing steps and cycles before running.
- A failure blocks only the tasks that depend on it.

### 8.2 What Comes Next

So far one part of the agent has planned and the same part has run the steps. In the next lesson **Plan-and-Execute Architecture** you will split these into a planner and an executor with different jobs.

