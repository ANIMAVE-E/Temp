# Designing Complex Agent Pipelines

*AI Engineer › AI Agent Development › Agentic Workflows and Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-designing-complex-agent-pipelines

Real systems rarely use one pattern. A single message channel may carry payment questions and disputes and orders and urgent requests. Each one needs a different shape of work. **Designing a complex agent pipeline** means giving each part the shape of work it needs and joining the parts with clear handoffs. The same few concerns must run through all of them. These are saved state and retries and limits and traces and human approval. The goal is not the most clever system. It is the simplest one that does the job safely.

![An agent pipeline. A WhatsApp message enters an event queue and an LLM router sends it to one of four parts. Payment queries use a sequential flow. Fat disputes use parallel checks and approval. Feed orders use a state machine and vet visits use triage and a schedule. All parts write a trace and keep a budget for every run](../images/aad-designing-complex-agent-pipelines/overview.png)

*One router and four simple parts. Each part uses the pattern that fits it and every run is traced and limited.*

This lesson gives you a method for designing such a pipeline. You will match each part to a pattern from this module and add the concerns that cut across all parts. You will also plan tests and a safe rollout. A Python example then runs four messages through a small pipeline that uses five patterns.

---

## 1. Understanding Pipeline Design

These words describe the design of a larger system.

- **Pipeline:** The whole path from an incoming request to its final result including every pattern used on the way.
- **Part:** A section of the pipeline that handles one kind of work such as fat disputes.
- **Cross cutting concern:** A need that every part has such as retries or traces or budgets.
- **Run trace:** The list of steps one request took with each step's kind and result.
- **Run budget:** The most model calls or money one request may use.
- **Golden set:** A few hundred real requests with known good outcomes used to test the whole pipeline.
- **Shadow mode:** Running the new pipeline beside the old process without sending its answers so they can be compared.

> 💡 **Think of It Like This**
> 
> Think of how milk moves in a dairy cooperative near Anand. The village society measures and tests every can by fixed rules. A chilling centre collects milk from many villages at set times. The dairy plant processes it in a fixed sequence. A quality lab checks samples and a manager handles any dispute.
> 
> Each stage works differently because its job is different. Yet the whole chain works because each handoff is clear. A society slip carries the litres and the fat number. So the plant knows exactly what it is receiving.
> 
> **Each stage is a part of the pipeline. Its method is the pattern. The society slip is the handoff that lets the parts work together.**

---

## 2. A Real Story: One Agent With 23 Tools

Anand is the home of India's dairy cooperative movement. A district milk union there buys milk from over a thousand village societies and pays them every ten days.

### 2.1 The Setup

The union's village societies send messages on WhatsApp all day. Payment questions and fat test disputes arrive alongside cattle feed orders. Some messages ask for a vet for a sick animal. IT head Hetal Patel had one large agent built with 23 tools. It read each message and chose an action.

### 2.2 What Went Wrong

Each message took about 40 seconds and cost about Rs 6 in model calls. On one fat dispute the agent promised a refund without checking the lab sample or the testing machine. The union paid it and later found the machine had been fine. Hetal asked why the agent made that choice. Nobody could answer from the logs.

A consultant then rebuilt it as six agents that talked to each other about every message. It was slower and harder to debug than before. So the team went back to the drawing board.

![Comparison of two designs. One agent with 23 tools took about 40 seconds and Rs 6 per message and promised a fat refund without checking the lab sample while a later six agent rebuild was even slower and nobody could explain answers. The designed pipeline used parallel checks and a rule in code for fat disputes and a state machine for feed orders and held large credits for the manager with a trace and Rs 2 budget for every run](../images/aad-designing-complex-agent-pipelines/agent-vs-pipeline.png)

*The model and tools were the same. Simple patterns matched to each kind of message made the system cheaper and easier to trust.*

### 2.3 Designing It Part by Part

Hetal's team took two weeks to design before writing any code.

> 💡 **Step by Step**
> 
> - They listed every kind of message and wrote the real process staff followed for each one.
> - Every step was marked as code or LLM or tool or person.
> - A router sends each message to its part. Payment questions became a short sequence of a lookup and a reply.
> - Fat disputes became parallel checks with the money rule in code. A check on the reply and an approval for large credits came after.
> - Feed orders became a state machine. Vet requests became an LLM triage followed by a schedule.
> - Every run saves its steps and retries safe steps and stops at a Rs 2 budget. A nightly map reduce job summarises disputes per society.

---

## 3. A Design Method

Good pipelines come from a repeatable method more than from clever ideas.

![Six design steps in two rows. Write down the real process. Mark each step as code or LLM or tool or person. Choose a simple pattern per part. Add state and retries and limits. Add traces and tests. Release in shadow mode first](../images/aad-designing-complex-agent-pipelines/method.png)

*Design moves from the real process to patterns and then to safety and testing. Code comes after the design.*

1. **Write down the real process.** Ask the staff who handle these requests today. Note every check they make and every exception.
2. **Mark each step.** Code for rules and numbers. LLM for language and judgement. Tools for data. People for approvals.
3. **Pick the simplest pattern.** Use a chain before a graph and a workflow before an agent. Choose multiple agents only when one agent truly cannot cope.
4. **Add state and retries and limits.** Every part saves its steps and sorts its errors and has a budget.
5. **Add traces and tests.** Every run writes a trace. Each part has its own tests and the whole pipeline is tested on a golden set of requests.
6. **Roll out in shadow mode.** Compare the new answers with the old process before anyone receives them.

> **Golden Rule**
> 
> Design the pipeline on paper with the people who do the work before writing a prompt. Most failures in production were visible in a missing step on that paper.

---

## 4. Matching Patterns to Parts

Each part of the union's pipeline uses a pattern from this module.

| Part | Pattern | Why It Fits |
|---|---|---|
| Front door | Routing and Classification | Each message goes to one handler with a fallback to a person |
| Payment query | Sequential Workflow Pattern | A lookup and then a reply with the checked amount |
| Fat dispute checks | Parallel Workflow Pattern | Lab sample and machine age and litres are independent |
| Fat dispute reply | Reflection Workflow | Code checks the amount in the reply before it goes out |
| Feed order | State Machine-Based Workflows | Orders move through fixed stages with a credit guard |
| Message intake | Event-Driven Agent Workflows | Messages arrive any time and duplicates must be ignored |
| Nightly dispute summary | Map-Reduce Pattern and Workflow Scheduling | Many disputes counted per society every night |

Notice what is missing. There is no orchestrator because the parts of each job are known ahead of time. There are no teams of agents talking to each other. Every pattern was chosen because the work needed it.

---

## 5. Concerns That Cut Across Every Part

Some needs are shared by every part. Build them once and use them everywhere.

| Concern | How It Is Handled | Covered In |
|---|---|---|
| Surviving restarts | A step journal per run | Workflow State Persistence |
| Failures | Sorted errors with retries and compensation | Workflow Retries and Recovery |
| Duplicates | Event IDs and idempotency keys | Idempotency in Tool Execution |
| Cost | A budget per run that stops the run when used up | This lesson |
| Trust | Human approval above set limits | Conditional Workflow Pattern and Interrupts and Human Approval |
| Understanding | A trace of every step with its kind | This lesson |

Put these concerns in shared code such as a run object that every step uses. The example below does exactly that with a trace and a budget.

---

## 6. Testing and Rollout

A pipeline with many parts needs tests at several levels.

- **Step tests:** Each step with fixed inputs and expected outputs. Code steps get ordinary unit tests.
- **Part tests:** Each part with a few messages that cover its branches and failures.
- **Golden set:** Two hundred real messages with known good outcomes run through the whole pipeline after every change.
- **Shadow mode:** Two weeks of real traffic where the new pipeline drafts answers that staff compare with their own.
- **Gradual rollout:** Start with twenty societies and widen week by week while watching the numbers.
- **Numbers to watch:** Cost per message and the share of wrong routes and the share held for people and the time to answer.

---

## 7. Build a Small Pipeline in Python

This example runs four society messages through a pipeline. A router picks the part. Each part uses a different pattern. A shared run object keeps the trace and stops any run that goes over its budget. The model steps are scripted stand ins so the code runs without an API key.

### 7.1 The Full Code

The code needs only Python 3.9 or newer.

```python
from concurrent.futures import ThreadPoolExecutor

LLM_COST_RS = 0.40
BUDGET_RS = 2.00
APPROVAL_ABOVE_RS = 5000
FAT_RATE_RS_PER_KG = 800

MESSAGES = [
    ("SOC-114", "Payment for 1 to 10 November is not in our account yet"),
    ("SOC-087", "Fat test showed 3.2 but our milk is always about 4.1. Please check"),
    ("SOC-114", "Need 20 bags of cattle feed"),
    ("SOC-203", "Our buffalo is not eating since yesterday"),
]


class Run:
    def __init__(self, society):
        self.society, self.trace, self.llm_calls, self.status = society, [], 0, "DONE"

    def log(self, kind, step, detail):
        if kind == "LLM":
            self.llm_calls += 1
            if self.llm_calls * LLM_COST_RS > BUDGET_RS:
                raise RuntimeError("budget for this run is used up")
        self.trace.append(f"{kind:<5} {step:<16} {detail}")


def route(run, text):
    t = text.lower()
    label = "payment" if "payment" in t else "fat_dispute" if "fat" in t else "feed_order" if "feed" in t else "vet_visit" if "buffalo" in t or "cow" in t else "help_desk"
    run.log("LLM", "classify", label)
    return label


def payment(run, text):
    run.log("TOOL", "payment_lookup", "Rs 84,300 paid on 12 Nov to the society bank account")
    run.log("LLM", "write_reply", "told the society the date and the amount")


def fat_dispute(run, text):
    checks = {
        "lab_sample": lambda: 4.0,
        "machine_age_days": lambda: 41,
        "litres_in_period": lambda: 2100,
    }
    with ThreadPoolExecutor() as pool:
        found = dict(zip(checks, pool.map(lambda f: f(), checks.values())))
    run.log("TOOL", "parallel_checks", found)
    gap = round(found["lab_sample"] - 3.2, 1)
    overdue = found["machine_age_days"] > 30
    fat_kg_short = gap / 100 * found["litres_in_period"]
    owed = round(fat_kg_short * FAT_RATE_RS_PER_KG) if gap >= 0.5 and overdue else 0
    run.log("CODE", "dispute_rule", f"gap {gap} and machine last calibrated {found['machine_age_days']} days ago so owed Rs {owed:,}")
    draft = f"We found a fat gap of {gap}. Rs {owed:,} will be added to your next payment."
    run.log("LLM", "write_reply", draft)
    run.log("CODE", "check_reply", "amount in reply matches the rule" if f"Rs {owed:,}" in draft else "MISMATCH")
    if owed > APPROVAL_ABOVE_RS:
        run.log("HUMAN", "approval", f"Rs {owed:,} is above Rs {APPROVAL_ABOVE_RS:,} so held for the dairy manager")
        run.status = "HELD"


def feed_order(run, text):
    run.log("CODE", "order_state", "new -> placed")
    run.log("TOOL", "credit_check", "society credit limit has room")
    run.log("CODE", "order_state", "placed -> approved for the next feed truck")


def vet_visit(run, text):
    urgent = "not eating" in text
    run.log("LLM", "triage", "urgent" if urgent else "routine")
    run.log("CODE", "schedule", "vet booked today at 3 PM" if urgent else "vet booked in the weekly round")


def help_desk(run, text):
    run.log("HUMAN", "help_desk", "no part fits so the message goes to union staff")
    run.status = "HELD"


HANDLERS = {"payment": payment, "fat_dispute": fat_dispute, "feed_order": feed_order,
            "vet_visit": vet_visit, "help_desk": help_desk}

total_calls = 0
for society, text in MESSAGES:
    run = Run(society)
    try:
        HANDLERS[route(run, text)](run, text)
    except RuntimeError as why:
        run.status = f"STOPPED {why}"
    total_calls += run.llm_calls
    print(f"== {society}: {text}")
    for line in run.trace:
        print(f"  {line}")
    print(f"  {run.status}  model calls {run.llm_calls}  cost Rs {run.llm_calls * LLM_COST_RS:.2f}")
    print()
print(f"all messages  model calls {total_calls}  cost Rs {total_calls * LLM_COST_RS:.2f}")
```

### 7.2 What You Will See

Save the file as `dairy_pipeline.py` and run `python dairy_pipeline.py`.

```text
== SOC-114: Payment for 1 to 10 November is not in our account yet
  LLM   classify         payment
  TOOL  payment_lookup   Rs 84,300 paid on 12 Nov to the society bank account
  LLM   write_reply      told the society the date and the amount
  DONE  model calls 2  cost Rs 0.80

== SOC-087: Fat test showed 3.2 but our milk is always about 4.1. Please check
  LLM   classify         fat_dispute
  TOOL  parallel_checks  {'lab_sample': 4.0, 'machine_age_days': 41, 'litres_in_period': 2100}
  CODE  dispute_rule     gap 0.8 and machine last calibrated 41 days ago so owed Rs 13,440
  LLM   write_reply      We found a fat gap of 0.8. Rs 13,440 will be added to your next payment.
  CODE  check_reply      amount in reply matches the rule
  HUMAN approval         Rs 13,440 is above Rs 5,000 so held for the dairy manager
  HELD  model calls 2  cost Rs 0.80

== SOC-114: Need 20 bags of cattle feed
  LLM   classify         feed_order
  CODE  order_state      new -> placed
  TOOL  credit_check     society credit limit has room
  CODE  order_state      placed -> approved for the next feed truck
  DONE  model calls 1  cost Rs 0.40

== SOC-203: Our buffalo is not eating since yesterday
  LLM   classify         vet_visit
  LLM   triage           urgent
  CODE  schedule         vet booked today at 3 PM
  DONE  model calls 2  cost Rs 0.80

all messages  model calls 7  cost Rs 2.80
```

### 7.3 How the Code Works

1. **Run.** The shared run object. It records every step with its kind and stops the run when model calls pass the budget.
2. **route.** The router. It labels each message and picks its handler.
3. **payment.** A short sequence of a lookup tool and a reply.
4. **fat_dispute.** Runs three checks in parallel and applies the money rule in code. The rule works out how many kilograms of fat the low test missed and prices them. It then checks the reply and holds large credits for a person.
5. **feed_order.** Moves the order through states with a credit check between them.
6. **vet_visit.** An LLM triage followed by a schedule chosen in code.
7. **help_desk.** The fallback for messages the router cannot label. It hands them to union staff instead of guessing.

Look at the traces. Every message used one or two model calls. The fat dispute was held because Rs 13,440 is above the approval limit of Rs 5,000. The rule treats a litre of milk as about a kilogram and pays an example rate of Rs 800 for each kilogram of fat that was missed.

### 7.4 Try These Changes Yourself

1. Set `BUDGET_RS` to 0.60 and see which runs stop early.
2. Add a fifth message about a meeting date that the router cannot label and check that it reaches the help desk.
3. Make the lab sample 3.4 and check that no credit is owed.

---

## 8. Common Mistakes

Complex pipelines fail more from design choices than from model quality.

### 8.1 Mistakes Teams Make

- Giving one agent every tool and hoping it picks the right path.
- Swinging the other way and adding many agents where a workflow is enough.
- Designing from prompts instead of from the real process.
- Building retries and traces separately in each part.
- Skipping a per run budget until the first large bill arrives.
- Launching to everyone without shadow mode.

> **Golden Rule**
> 
> Choose the simplest pattern that handles each part. Add complexity only when a test or a real failure shows that the simple pattern is not enough.

---

## 9. Interview Questions

These questions check whether you can design a pipeline that combines many patterns.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Where should pipeline design start? | With the real process written down by the people who do the work. |
| How do you choose a pattern for a part? | Pick the simplest one that fits the shape of that work. |
| What is a cross cutting concern? | A need shared by every part such as retries or traces or budgets. |
| Why keep a budget per run? | So one bad request cannot use an unbounded number of model calls. |
| What is shadow mode? | Running the new pipeline beside the old process without sending its answers. |
| When is a team of agents justified? | Only when one agent or a workflow truly cannot handle the job. |

---

## 10. Quick Revision

You have finished **Agentic Workflows and Orchestration**. Here is this lesson in short followed by all of its lessons on one page.

### 10.1 Points to Remember From This Lesson

- Design from the real process and mark every step by its kind.
- Pick the simplest pattern for each part and join parts with clear handoffs.
- Build state and retries and budgets and traces once and share them.
- Test each step and each part and then the whole pipeline on golden examples.
- Roll out in shadow mode and widen slowly while watching the numbers.

### 10.2 Agentic Workflows and Orchestration on One Page

| Lesson | Key Idea |
|---|---|
| What Are Agentic Workflows? | Code fixes the steps and the LLM works inside some of them |
| Workflows vs Autonomous Agents | Use a workflow when steps are known and an agent step for the open part |
| Sequential Workflow Pattern | Steps in order with a gate after each LLM step |
| Parallel Workflow Pattern | Independent steps run together and meet in a join with timeouts |
| Conditional Workflow Pattern | The LLM extracts facts and code chooses the branch |
| Routing and Classification | Closed labels with a fallback and a test set to measure the router |
| Orchestrator-Worker Pattern | A planner picks workers at run time and code checks the plan |
| Map-Reduce Pattern | One small task per item and counting in code with item IDs kept |
| Reflection Workflow | Code checks first then targeted fixes and the best version wins |
| State Machine-Based Workflows | The model reports events and code allows only legal moves |
| Graph-Based Orchestration | Nodes declare needs so code finds levels and reruns only failures |
| Event-Driven Agent Workflows | Handlers react to events and ignore duplicates by ID |
| Workflow State Persistence | A step journal lets runs replay and survive restarts |
| Workflow Retries and Recovery | Sort errors and retry safely or undo finished steps |
| Workflow Scheduling | One recorded run per period in the right time zone |
| Designing Complex Agent Pipelines | The simplest pattern per part with shared safety concerns |

### 10.3 What Comes Next

Next comes **Agentic RAG**. It starts with **Introduction to Agentic RAG** where you will see how an agent decides when and how to search its documents instead of retrieving the same way every time.

