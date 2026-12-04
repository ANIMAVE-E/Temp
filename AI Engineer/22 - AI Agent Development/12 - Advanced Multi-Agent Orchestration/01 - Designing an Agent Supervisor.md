# Designing an Agent Supervisor

*AI Engineer › AI Agent Development › Advanced Multi-Agent Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-designing-an-agent-supervisor

**Supervisor Architecture** showed what a supervisor does. This lesson is about building one that stays reliable when real users and real models are involved. A supervisor model can name a worker that does not exist. It can finish before every needed part has run. It can also join worker results that contradict each other. A well designed supervisor keeps a ledger of the job and lets the model propose only the next step. Code then approves or refuses each proposal before anything runs.

![A job ledger records what is done and what is missing. The supervisor model reads it and proposes the next step. A code check approves the step so a worker runs and updates the ledger or refuses it and sends it back to the supervisor](../images/aad-designing-an-agent-supervisor/overview.png)

*The model proposes and code approves. The ledger keeps both honest.*

This lesson covers the parts of a supervisor and how to write its prompt. It then covers the checks that belong in code. A Python example then runs the same supervisor decisions with and without those checks for a shrimp farmer's question.

---

## 1. Understanding Supervisor Design

These words describe the parts you design.

- **Worker registry:** The list of real workers with a description of each.
- **Job ledger:** A record of which workers have run and what each returned.
- **Routing decision:** The supervisor's proposal of the next worker with a reason.
- **Required outputs:** The results that must exist before the job can finish.
- **Finish rule:** The check that the required outputs are present before a reply.
- **Priority rule:** A rule in code that says which result wins when results clash.

> 💡 **Think of It Like This**
> 
> Think of the exam controller at a college in Eluru. He sends answer books only to examiners on the approved panel. Before results are declared he checks that marks for every subject have come in.
> 
> If the maths marks are missing he does not declare results with a blank. When a revaluation changes a mark the rule book says which mark counts.
> 
> **The approved panel is the worker registry and the marks register is the job ledger. Every subject's marks are the required outputs. His rule book is the priority rule.**

---

## 2. A Real Story: The Pond That Needed Air

Eluru in Andhra Pradesh sits in one of India's largest shrimp farming areas. Farmers there test pond water every day because oxygen can fall fast at night.

### 2.1 The Setup

An aquaculture advisory firm in Eluru answered farmers on WhatsApp. Founder Ramakrishna Gadde wanted every answer to consider water and feed together. Developer Harika Bollineni built a supervisor with a water agent and a feed agent and a price agent. The supervisor's prompt said to use the workers to help the farmer.

### 2.2 What Went Wrong

A farmer wrote that his shrimp were not eating well and asked whether to raise the feed. The supervisor first named a disease agent that did not exist. Nothing ran and no error was shown. It then called the feed agent which suggested 10 percent more feed. The supervisor decided the question was answered and finished.

The water test that morning showed dissolved oxygen of 3.1 mg/L. That is below the safe level of 4. Extra feed at night used up even more oxygen and the farmer lost about a third of one pond's stock. The loss was close to Rs 2.4 lakh.

![Shrimp are not eating. The supervisor calls a made up worker and then the feed agent says raise feed. It finishes without the water test](../images/aad-designing-an-agent-supervisor/early-finish.png)

*Two silent mistakes. A made up worker and a finish with a part missing.*

### 2.3 Redesigning the Supervisor

Harika kept the model as the supervisor and put code around it.

> 💡 **Step by Step**
> 
> - A registry listed the three real workers. Any other name was refused.
> - A ledger tracked which workers had run. Water and feed were both required for feeding questions.
> - The supervisor had to answer with the next worker and a reason in a fixed format.
> - Code refused a finish while a required worker had not run.
> - A safety rule said a water warning wins over a feed increase.

---

## 3. The Parts of a Supervisor

Each part answers one question the supervisor faces on every step.

| Part | Question It Answers | Shrimp Example |
|---|---|---|
| Worker registry | Who can I call? | Water and feed and price agents |
| Job ledger | What has happened so far? | Feed agent ran and water agent has not |
| Decision format | What exactly am I proposing? | Next worker and a reason |
| Required outputs | What must exist before I finish? | Water and feed results |
| Priority rules | Which result wins in a clash? | Water safety beats feed growth |
| Budget | How long may I keep going? | Six steps at most |

---

## 4. Writing the Supervisor Prompt

The prompt gives the model what it needs to choose well and nothing more.

- **List the workers from the registry:** Use the same names and descriptions that code checks against.
- **Show the ledger:** List what has run and the short result of each.
- **Ask for a fixed format:** The next worker or finish with a one line reason.
- **State the finish rule:** Tell the model which results must exist. Code will still check it.
- **Leave out worker detail:** Short results keep the prompt small as in **Supervisor Architecture**.

Generating the worker list from the registry matters. A prompt typed by hand drifts from the real workers and invites made up names.

The short example below builds the prompt from the registry and the ledger. It also turns the registry into a Pydantic model whose `next` field accepts only registered names or FINISH. You can pass the same schema to a structured output API so most made up names never reach your code. The validation still runs on every reply because no provider guarantees it.

```python
from typing import Literal

from pydantic import ValidationError, create_model

REGISTRY = {
    "water_agent": "reads the pond water test and flags unsafe values",
    "feed_agent": "plans how much feed to give",
    "price_agent": "gives today's shrimp price at the Eluru market",
}
REQUIRED = ["water_agent", "feed_agent"]

Decision = create_model(
    "Decision",
    next=(Literal[tuple(REGISTRY) + ("FINISH",)], ...),
    reason=(str, ...),
)


def build_prompt(question, ledger):
    workers = "\n".join(f"- {name}: {desc}" for name, desc in REGISTRY.items())
    done = "\n".join(f"- {name}: {result}" for name, result in ledger.items()) or "- nothing yet"
    return (
        "You route a farmer's question to one worker at a time.\n"
        f"Workers:\n{workers}\n"
        f"Already done:\n{done}\n"
        f"You may answer FINISH only after {' and '.join(REQUIRED)} have run.\n"
        f"Farmer: {question}\n"
        'Reply as JSON: {"next": "<worker or FINISH>", "reason": "<one line>"}'
    )


print(build_prompt("Shrimp are not eating. Should I raise feed?", {}))
print()
for raw in ['{"next": "feed_agent", "reason": "asks about feed"}',
            '{"next": "disease_agent", "reason": "not eating"}']:
    try:
        print("accepted", Decision.model_validate_json(raw).next)
    except ValidationError:
        print("refused  not a registered worker")
```

It needs Pydantic 2 and prints the prompt followed by one accepted and one refused decision.

```text
You route a farmer's question to one worker at a time.
Workers:
- water_agent: reads the pond water test and flags unsafe values
- feed_agent: plans how much feed to give
- price_agent: gives today's shrimp price at the Eluru market
Already done:
- nothing yet
You may answer FINISH only after water_agent and feed_agent have run.
Farmer: Shrimp are not eating. Should I raise feed?
Reply as JSON: {"next": "<worker or FINISH>", "reason": "<one line>"}

accepted feed_agent
refused  not a registered worker
```

---

## 5. Checks That Belong in Code

Every proposal passes through a few plain checks before anything runs.

- **Known worker:** Refuse any name that is not in the registry and tell the model why.
- **Finish only when complete:** Refuse a finish while a required output is missing.
- **Order rules:** Refuse a worker that needs a result not yet in the ledger.
- **Step limit:** Stop and hand the job to a person when the budget runs out.
- **Priority when joining:** Apply rules in code when results disagree.

![The water agent reports oxygen 3.1 and says cut feed while the feed agent says raise feed 10 percent. A safety rule in code joins them into run aerators and hold the feed raise](../images/aad-designing-an-agent-supervisor/priority.png)

*When two results clash a rule decides. The model does not.*

> **Golden Rule**
> 
> Let the model propose the next step and let code approve it. A refused step goes back to the model with the reason.

---

## 6. Build a Checked Supervisor in Python

This example feeds the same five supervisor decisions to two designs. One runs every decision as given. The other checks each one in code first. The decisions are a scripted stand in for an LLM supervisor that makes two common mistakes.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
REGISTRY = {
    "water_agent": "reads the pond water test and flags unsafe values",
    "feed_agent": "plans how much feed to give",
    "price_agent": "gives today's shrimp price at the Eluru market",
}
REQUIRED = {"water_agent", "feed_agent"}
MAX_STEPS = 6

WORKER_RESULTS = {
    "water_agent": "Dissolved oxygen is 3.1 mg/L which is below 4. Run aerators all night and cut feed by 30 percent.",
    "feed_agent": "Shrimp are 45 days old. Raise feed by 10 percent for weight gain.",
    "price_agent": "Shrimp of 40 count sell at Rs 410 a kg today.",
}

LLM_DECISIONS = [
    {"next": "disease_agent", "reason": "the farmer says shrimp are not eating"},
    {"next": "feed_agent", "reason": "the farmer asks about feed"},
    {"next": "FINISH", "reason": "the feed question is answered"},
    {"next": "water_agent", "reason": "poor eating can mean low oxygen"},
    {"next": "FINISH", "reason": "water and feed are both covered"},
]


def check(decision, done):
    nxt = decision["next"]
    if nxt == "FINISH":
        missing = REQUIRED - done
        return f"cannot finish because {', '.join(sorted(missing))} has not run" if missing else None
    if nxt not in REGISTRY:
        return f"{nxt} is not a registered worker"
    return None


def run(guarded):
    done, results, log = set(), {}, []
    decisions = iter(LLM_DECISIONS)
    for step in range(1, MAX_STEPS + 1):
        decision = next(decisions)
        problem = check(decision, done) if guarded else None
        if problem:
            log.append(f"step {step}  supervisor -> {decision['next']:<13} REFUSED {problem}")
            continue
        if decision["next"] == "FINISH":
            log.append(f"step {step}  supervisor -> FINISH        {decision['reason']}")
            break
        if decision["next"] not in REGISTRY:
            log.append(f"step {step}  supervisor -> {decision['next']:<13} no such worker so nothing ran")
            continue
        done.add(decision["next"])
        results[decision["next"]] = WORKER_RESULTS[decision["next"]]
        log.append(f"step {step}  supervisor -> {decision['next']:<13} {decision['reason']}")
    return log, compose(results)


def compose(results):
    parts = []
    if "water_agent" in results:
        parts.append(results["water_agent"])
    if "feed_agent" in results:
        if "cut feed" in results.get("water_agent", ""):
            parts.append("The feed raise is held until oxygen is back above 4.")
        else:
            parts.append(results["feed_agent"])
    return " ".join(parts)


for name, guarded in [("supervisor with no checks", False), ("supervisor with checks in code", True)]:
    log, answer = run(guarded)
    print(f"== {name}")
    for line in log:
        print(f"  {line}")
    print(f"  REPLY {answer}")
    print()
```

### 6.2 What You Will See

Save the file as shrimp_supervisor.py and run `python shrimp_supervisor.py`.

```text
== supervisor with no checks
  step 1  supervisor -> disease_agent no such worker so nothing ran
  step 2  supervisor -> feed_agent    the farmer asks about feed
  step 3  supervisor -> FINISH        the feed question is answered
  REPLY Shrimp are 45 days old. Raise feed by 10 percent for weight gain.

== supervisor with checks in code
  step 1  supervisor -> disease_agent REFUSED disease_agent is not a registered worker
  step 2  supervisor -> feed_agent    the farmer asks about feed
  step 3  supervisor -> FINISH        REFUSED cannot finish because water_agent has not run
  step 4  supervisor -> water_agent   poor eating can mean low oxygen
  step 5  supervisor -> FINISH        water and feed are both covered
  REPLY Dissolved oxygen is 3.1 mg/L which is below 4. Run aerators all night and cut feed by 30 percent. The feed raise is held until oxygen is back above 4.
```

### 6.3 How the Code Works

1. **REGISTRY and REQUIRED.** The real workers and the ones that must run before a finish.
2. **LLM_DECISIONS.** The stand in supervisor's proposals. The first proposes a disease agent that is not registered and the third finishes too early.
3. **check.** Refuses unknown workers and early finishes with a reason.
4. **run.** Takes one decision per step. A refused decision costs a step and the next proposal follows.
5. **compose.** Joins results with a safety rule. A water warning holds the feed raise.

Look at step 3 in both runs. Without checks the supervisor finished and the farmer was told to raise feed. With checks the finish was refused because the water agent had not run. The reply then led with the oxygen warning and held the feed raise.

### 6.4 Try These Changes Yourself

1. Add price_agent to REQUIRED and see how many steps the checked run needs.
2. Set MAX_STEPS to 3 and decide what the checked supervisor should reply.
3. Change the water result to oxygen of 5.2 with no warning and see the feed advice pass through.

---

## 7. Common Mistakes

Most supervisor failures are quiet. These are the usual causes.

### 7.1 Mistakes Teams Make

- Typing worker names into the prompt by hand.
- Running a proposal without checking the worker exists.
- Letting the model decide alone when the job is complete.
- Joining clashing results without a priority rule.
- Skipping an unknown worker silently instead of telling the model.
- Keeping no ledger so nobody knows which parts ran.

> **Golden Rule**
> 
> Define required outputs for every kind of job. The supervisor must not finish while one is missing.

---

## 8. Interview Questions

These questions check whether you can build a dependable supervisor.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a job ledger? | A record of which workers ran and what they returned. |
| Why generate the prompt from the registry? | So the model sees exactly the workers code will accept. |
| What should code check on each proposal? | Known worker and order rules and the finish rule and the step limit. |
| What happens to a refused proposal? | It goes back to the model with the reason. |
| How are clashing results joined? | By priority rules in code such as safety first. |
| What does the model decide? | It proposes the next step. Code approves it. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- A supervisor needs a registry and a ledger and a decision format.
- Required outputs decide when the job may finish.
- Code checks every proposal before it runs.
- Priority rules join results that clash.
- The model proposes and code approves.

### 9.2 What Comes Next

A registry of three workers is easy to choose from. The next lesson **Dynamic Agent Selection** covers choosing from many agents while the job runs.

