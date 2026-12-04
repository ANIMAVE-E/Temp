# Supervisor Architecture

*AI Engineer › AI Agent Development › Multi-Agent Systems Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-supervisor-architecture

In a supervisor architecture one agent is in charge. It reads the request and decides which worker agent should act next. Each worker does its one task and reports back to the supervisor and never to another worker. The supervisor looks at what has come back and either picks the next worker or finishes and writes the reply. Every decision passes through one place. That makes the system easy to follow and easy to control. It also makes the supervisor a busy spot that every step must pass through.

![A breakdown job reaches a supervisor that decides the next step. The supervisor sends work to a parts agent and a crew agent and a permit agent and each reports back. The supervisor then writes the reply to the plant engineer](../images/aad-supervisor-architecture/overview.png)

*Work goes out from the supervisor and comes back to it. Workers never talk to each other.*

This lesson explains how the supervisor loop works and what it gives you and costs you. You will also learn how to design the supervisor so it stays in control. A Python example then plans two breakdown jobs for a maintenance contractor.

---

## 1. Understanding the Supervisor Architecture

These words describe the parts of the design.

- **Supervisor:** The agent that chooses which worker acts next and when the job is finished.
- **Worker:** An agent that does one kind of task when the supervisor asks.
- **Supervisor loop:** Pick a worker then read its result then pick again or finish.
- **Finish decision:** The supervisor's choice that the job is complete.
- **Step limit:** The most turns the loop may take before a person is called.
- **Short result:** The summary a worker sends back instead of its whole conversation.

> 💡 **Think of It Like This**
> 
> Think of a shift in charge at a maintenance workshop in Bhilai. A breakdown call comes in. He first asks the store whether the part is there. Only then does he send a crew and ask the safety office for a permit.
> 
> The store man never books a crew on his own. The crew never asks for its own permit. Everyone reports back to the shift in charge and he decides the next step.
> 
> **The shift in charge is the supervisor. The store and the crew and the safety office are workers. Asking the store first is the order rule that the supervisor applies.**

---

## 2. A Real Story: The Crew That Waited a Whole Shift

Bhilai is built around one of India's largest steel plants. Many small contractors there handle repairs inside the plant on short notice.

### 2.1 The Setup

A maintenance contractor in Bhilai planned breakdown jobs with three agents. Owner Rajesh Dewangan wanted jobs planned within minutes of a call from the plant. Developer Kavya Sahu built a parts agent and a crew agent and a permit agent. Each could pass the job to another when it thought that agent should act.

### 2.2 What Went Wrong

A call came in for a crane gearbox in the blast furnace area. The crew agent acted first and booked Crew M1 for the next shift. Only later did the parts agent find the gearbox out of stock. Six men reached the site and waited a whole shift with nothing to fit.

Other jobs bounced between the agents up to eleven times. On some of them nobody sent a reply to the plant engineer because each agent thought another would do it.

![With nobody in charge the crew agent books Crew M1. The parts agent then finds no gearbox in the store and the crew waits a whole shift](../images/aad-supervisor-architecture/no-one-in-charge.png)

*Nothing was wrong with any single agent. The order of their work was.*

### 2.3 Putting a Supervisor in Charge

Kavya added a supervisor and took away the workers' power to hand jobs sideways.

> 💡 **Step by Step**
> 
> - Every job now starts at the supervisor.
> - The supervisor always asks the parts agent first because the part decides every later step.
> - A crew is booked only after the part is confirmed. The permit request comes after that.
> - Workers send back a one line result and the supervisor alone sends the reply.
> - A limit of six steps sends any stuck job to Rajesh.

---

## 3. How the Supervisor Loop Works

The loop is short. Its strength is that one agent sees every result before the next step.

![The supervisor picks a worker or finishes. It sends a task to a worker that does one task and sends a short result back. The supervisor can finish with a final reply or hit the step limit and hand the job to a person](../images/aad-supervisor-architecture/loop.png)

*Every turn returns to the supervisor. Only the supervisor can end the job.*

- **Pick:** The supervisor reads the request and the results so far and chooses a worker or finishes.
- **Work:** The worker does one task with its own tools.
- **Report:** The worker sends a short result back to the supervisor.
- **Repeat or end:** The loop continues until the supervisor finishes or the step limit is reached.

---

## 4. Strengths and Weaknesses

A supervisor is the most common shape because its strengths are the ones teams need first.

| Strengths | Weaknesses |
|---|---|
| One place sees every decision | Every step costs a supervisor call |
| Order rules live in one place | The supervisor can become a slow spot |
| Easy to trace and debug | If the supervisor is wrong the whole job is wrong |
| Workers stay simple | The supervisor's context grows with each result |

Look at the cost in our example. A job with three workers takes seven model calls because the supervisor runs once before each worker and once more to finish. A job that stops early takes only three.

---

## 5. Designing a Good Supervisor

A supervisor stays in control only if it is given the right inputs and limits.

- **Describe each worker clearly:** The supervisor chooses from these descriptions just as an agent chooses tools.
- **Ask for short results:** A worker's whole conversation would flood the supervisor's prompt.
- **Check order rules in code:** Booking a crew before the part is confirmed can be blocked even if the model forgets.
- **Set a step limit:** A stuck job should reach a person instead of looping.
- **Let only the supervisor reply:** One agent owns the final answer so it is never missing or sent twice.

> **Golden Rule**
> 
> Workers report only to the supervisor. When workers hand jobs sideways the order of work stops being anyone's responsibility.

Frameworks offer this shape ready made. LangGraph has a supervisor helper where the supervisor is a node that routes to worker nodes and every worker returns to it. The OpenAI Agents SDK reaches the same result when a manager agent calls worker agents as tools and keeps the final answer to itself. Both follow the rules in this section. Workers report only upward and one agent owns the reply.

**Advanced Multi-Agent Orchestration** returns to the supervisor with deeper design choices for larger systems.

---

## 6. Run a Supervisor in Python

This example plans two breakdown jobs. The supervisor picks the parts agent first and then the crew and permit agents. It finishes early when a part is out of stock. The supervisor's choices are a scripted stand in for an LLM.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
MAX_STEPS = 6

STOCK = {"conveyor motor 15 kW": 2, "crane gearbox G-40": 0}
CREWS = {"electrical": "Crew E2", "mechanical": "Crew M1"}
PERMITS = {"rolling mill": "electrical isolation permit", "blast furnace area": "hot work permit"}

JOBS = [
    {"id": "J-118", "part": "conveyor motor 15 kW", "trade": "electrical", "area": "rolling mill"},
    {"id": "J-119", "part": "crane gearbox G-40", "trade": "mechanical", "area": "blast furnace area"},
]


def parts_agent(job):
    qty = STOCK.get(job["part"], 0)
    if qty:
        return {"ok": True, "note": f"{job['part']} is in stock ({qty})"}
    return {"ok": False, "note": f"{job['part']} is out of stock"}


def crew_agent(job):
    return {"ok": True, "note": f"{CREWS[job['trade']]} booked for the next shift"}


def permit_agent(job):
    return {"ok": True, "note": f"{PERMITS[job['area']]} requested"}


WORKERS = {"parts": parts_agent, "crew": crew_agent, "permit": permit_agent}


def llm_supervisor(results):
    if "parts" not in results:
        return "parts", "a part decides everything else"
    if not results["parts"]["ok"]:
        return "FINISH", "no part so no crew is booked"
    if "crew" not in results:
        return "crew", "part is ready so book a crew"
    if "permit" not in results:
        return "permit", "crew needs a permit for the area"
    return "FINISH", "every step is done"


def reply(job, results):
    if not results.get("parts", {}).get("ok"):
        return f"{job['id']} is on hold because the {results['parts']['note']}. Purchase has been told."
    return f"{job['id']} is planned. " + ". ".join(r["note"][0].upper() + r["note"][1:] for r in results.values()) + "."


for job in JOBS:
    results, calls, finished = {}, 0, False
    print(f"Job {job['id']}: {job['part']} in the {job['area']}")
    for step in range(1, MAX_STEPS + 1):
        choice, why = llm_supervisor(results)
        calls += 1
        print(f"  step {step}  supervisor -> {choice:<7} {why}")
        if choice == "FINISH":
            finished = True
            break
        results[choice] = WORKERS[choice](job)
        calls += 1
        print(f"          {choice} agent: {results[choice]['note']}")
    if finished:
        print(f"  REPLY {reply(job, results)}")
    else:
        print("  step limit reached so the job goes to a person")
        print(f"  REPLY {job['id']} is with the owner because planning did not finish.")
    print(f"  model calls {calls}")
    print()
```

### 6.2 What You Will See

Save the file as breakdown_supervisor.py and run `python breakdown_supervisor.py`.

```text
Job J-118: conveyor motor 15 kW in the rolling mill
  step 1  supervisor -> parts   a part decides everything else
          parts agent: conveyor motor 15 kW is in stock (2)
  step 2  supervisor -> crew    part is ready so book a crew
          crew agent: Crew E2 booked for the next shift
  step 3  supervisor -> permit  crew needs a permit for the area
          permit agent: electrical isolation permit requested
  step 4  supervisor -> FINISH  every step is done
  REPLY J-118 is planned. Conveyor motor 15 kW is in stock (2). Crew E2 booked for the next shift. Electrical isolation permit requested.
  model calls 7

Job J-119: crane gearbox G-40 in the blast furnace area
  step 1  supervisor -> parts   a part decides everything else
          parts agent: crane gearbox G-40 is out of stock
  step 2  supervisor -> FINISH  no part so no crew is booked
  REPLY J-119 is on hold because the crane gearbox G-40 is out of stock. Purchase has been told.
  model calls 3
```

### 6.3 How the Code Works

1. **STOCK and CREWS and PERMITS.** The data each worker looks up.
2. **parts_agent and crew_agent and permit_agent.** Three workers that each return a short result with a note.
3. **llm_supervisor.** The stand in supervisor. It picks the next worker from the results so far and gives a reason.
4. **The loop.** Runs up to MAX_STEPS. Each turn asks the supervisor and then runs the chosen worker. If the supervisor never says FINISH the job goes to a person and no planned reply is sent.
5. **reply.** Only the supervisor's code writes the final reply.

Look at job J-119. The parts agent reported no gearbox in the store and the supervisor finished at once. No crew was booked and the job took three calls instead of seven.

### 6.4 Try These Changes Yourself

1. Set the gearbox stock to 1 and check that J-119 now books Crew M1.
2. Set MAX_STEPS to 2 and see job J-118 handed to a person.
3. Add a tools agent that checks the crane hire before the crew is booked.

---

## 7. Common Mistakes

Most supervisor mistakes weaken the central control that makes the design useful.

### 7.1 Mistakes Teams Make

- Letting workers pass jobs to each other as well as to the supervisor.
- Sending whole worker transcripts back to the supervisor.
- Leaving order rules only in the supervisor's prompt.
- Having no step limit on the loop.
- Letting several agents write the final reply.
- Vague worker descriptions that make the supervisor guess.

> **Golden Rule**
> 
> Give the supervisor a step limit and a path to a person. A loop with no end is the most expensive bug in this design.

---

## 8. Interview Questions

These questions check whether you can build and reason about a supervisor.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does a supervisor do? | Chooses which worker acts next and decides when the job is finished. |
| Who do workers report to? | Only the supervisor. |
| What is the main strength? | One place sees and controls every decision. |
| What is the main cost? | A supervisor call on every step and a possible slow spot. |
| Why ask for short results? | So worker detail does not crowd out what the supervisor needs. |
| What stops an endless loop? | A step limit that hands the job to a person. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- One supervisor picks every next step and ends the job.
- Workers do one task and report back only to the supervisor.
- Short results keep the supervisor's context small.
- Order rules belong in code and a step limit stops loops.
- Only the supervisor writes the final reply.

### 9.2 What Comes Next

Some jobs need a full plan before any worker starts. The next lesson **Planner-Executor Architecture** separates planning from doing.

