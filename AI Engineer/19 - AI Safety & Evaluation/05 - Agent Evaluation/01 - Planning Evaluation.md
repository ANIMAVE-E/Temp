# Planning Evaluation

*AI Engineer › AI Safety & Evaluation › Agent Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/planning-evaluation

Semantic Similarity closed out the Generation Metrics module. This lesson opens Agent Evaluation with Planning Evaluation which checks whether an AI agent's proposed plan for a complex task makes sense before the agent takes any real action.

![An AI agent facing a real complex task to accomplish planning evaluation checking whether its proposed plan actually makes genuine sense confidence in the agent's thinking well before it ever takes a real action](../images/planning-evaluation/1785964743564-579772353.png)

*This is exactly what planning evaluation checks: whether an agent's proposed plan for a task genuinely makes sense before any real action happens.*

---

## 1. Introduction

### 1.1 What is it?

Planning Evaluation checks whether an AI agent's proposed plan for accomplishing a task is genuinely sound before that plan ever gets executed as real actions.

A plan here is the ordered list of steps or tool calls an agent writes before acting. Patterns like plan-and-execute covered earlier in AI Agents and Tool Calling and in LangGraph produce such a plan explicitly. Planning Evaluation grades that plan on its own before execution so you can tell a bad plan apart from a good plan that failed because a tool broke.

### 1.2 Why does it exist?

Multi-Step Reasoning covered earlier checks whether each individual reasoning step follows logically. Planning Evaluation exists to check something broader: whether the overall proposed plan actually solves the real task at hand.

### 1.3 Why should you learn it?

This opens the Agent Evaluation module setting up Task Success Rate Planning Accuracy and Goal Completion all covered next each examining a specific aspect of agent effectiveness.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Reviewing a construction blueprint before breaking ground catches a fundamental design flaw far more cheaply than discovering it after building has already started. Planning evaluation reviews an agent's plan that same way before any real action gets taken.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An AI agent tasked with automating a multi-step business process proposed a plan that looked reasonable at first glance but actually missed a critical prerequisite step. Planning evaluation reviewing the plan before execution would have caught that gap early.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Multi-Step Reasoning covered earlier checks whether individual steps connect logically. Planning Evaluation is needed to check the bigger picture: whether the overall plan those steps form actually accomplishes the real intended task.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Proposed plan | The ordered steps or tool calls an agent intends to run for a task |
| Precondition | Something that must already be true before a step can run such as a chosen flight before payment |
| Plan validity | Every step is a known action and every precondition is met by an earlier step |
| Goal reachability | Running the plan would actually produce the result the task asks for |
| Pre-execution review | Checking a plan before it is carried out as real actions |

### 3.2 Fundamental principles

Multi-Step Reasoning covered earlier checks whether each individual reasoning step follows logically. Planning Evaluation checks whether the overall proposed plan actually solves the real task.

![Multi-Step Reasoning covered earlier checking whether each individual reasoning step follows logically compared with Planning Evaluation checking whether the overall proposed plan actually solves the real task](../images/planning-evaluation/1785964746006-139702438.png)

*This comparison shows exactly how planning evaluation checks the bigger picture beyond individual step-by-step logic.*

### 3.3 Important components

- The proposed plan the agent's intended sequence of steps.
- Plan soundness whether that sequence would genuinely accomplish the real goal.
- Pre-execution review catching a flaw before any real action happens.

There are two common ways to grade a plan. A rule based validator works when actions have known preconditions and effects such as tools in a booking flow. It simulates the plan and reports every missing precondition. An LLM used as a judge works for open ended plans written in natural language. It is given the task and the plan and a fixed rubric and returns a verdict with reasons.

| Rubric question | What it catches |
|---|---|
| Does every step use an available tool | Hallucinated tools or actions the agent cannot take |
| Is every step's input produced by an earlier step | Missing prerequisite steps and wrong ordering |
| Does the final step produce what the task asked for | Plans that stop early or solve a different problem |
| Are there steps with no purpose | Redundant or looping steps that waste cost and time |
| Does any step need human approval | Risky actions like payments or deletions taken without a check |

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - An agent is given a complex real-world task.
> - The agent proposes a plan a sequence of steps to accomplish that task.
> - The plan is checked for whether it would genuinely accomplish the real goal.
> - A planning evaluation score reflects whether the agent's thinking is actually sound before execution.

### 4.2 Internal processing

An agent gets a complex task it proposes a plan that plan gets checked against the real goal and a score reflects whether the thinking is genuinely sound before execution.

![An agent given a complex real-world task the agent proposing a plan a sequence of steps to accomplish that task the plan checked for whether it would genuinely accomplish the real goal a planning evaluation score reflecting whether the agent's thinking is actually sound before execution](../images/planning-evaluation/1785964747627-179724050.png)

*This flow is exactly the practical process behind reviewing an agent's plan before it ever gets executed as real actions.*

### 4.3 Data flow

Planning Evaluation matters before an agent ever takes real action because it catches a flawed plan before it leads to a costly real-world mistake it sets up Task Success Rate Planning Accuracy and Goal Completion all covered next and it separates good thinking from good execution a genuinely distinct concern.

![Why planning evaluation matters before an agent ever takes real action including catching a flawed plan before it leads to a costly real-world mistake setting up Task Success Rate Planning Accuracy and Goal Completion all covered next and separating good thinking from good execution a genuinely distinct concern](../images/planning-evaluation/1785964749443-472878034.png)

*Recognizing these benefits together is exactly why planning evaluation runs before an agent is ever trusted with real live actions.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A complex real-world task handed to an AI agent has its proposed plan reviewed against the task's real underlying requirements. A flawed or incomplete plan is identified before any real action is taken producing a score confirming whether the agent's approach is genuinely sound upfront.

![A complex real-world task handed to an AI agent the agent's proposed plan reviewed against the task's real underlying requirements a flawed or incomplete plan identified before any real action is taken a planning evaluation score confirming whether the agent's approach is genuinely sound upfront](../images/planning-evaluation/1785964751066-708994375.png)

*This end-to-end view is exactly how planning evaluation catches a flawed approach before an agent commits to real live action.*

### 5.2 Component interaction

- The next lesson covers Task Success Rate measuring how often an agent actually completes its assigned task.
- This connects directly to Multi-Step Coherence covered earlier in Response Quality Evaluation and Multi-Step Reasoning covered earlier.
- It also sets up Planning Accuracy and Goal Completion both covered next.

### 5.3 Scalability considerations

An LLM used as a judge can review plans against task requirements at scale without a human reading every plan. Rule based validation is cheaper still where tools have known preconditions so use it first and reserve the judge for open ended plans.

### 5.4 Where it fits in production

Planning evaluation matters most for any AI agent handling a genuinely complex multi-step real-world task where a flawed plan could cause real harm.

---

## 6. Examples

### 6.1 Beginner example

Task: book a flight and issue the ticket. The agent proposes three steps: search flights then select a flight then issue the ticket. A reviewer asks whether every step has what it needs. Issuing a ticket needs a completed payment and no step collects payment so the plan is invalid before anything runs.

### 6.2 Intermediate example

A longer travel plan has eight steps including a hotel booking and a visa check. The hotel step uses the travel dates but those dates are only fixed in step six after the flight is chosen. A validator that tracks what each step produces flags step three as missing the dates. Reordering the steps fixes it without changing any tool.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> TravelPlanner is a public benchmark from 2024 where agents must plan multi day trips under budget and commonsense constraints. Plans are scored on whether they are delivered at all whether they meet commonsense constraints and whether they meet the user's hard constraints such as budget. Even strong models passed only a very small share of tasks fully which shows why planning needs its own evaluation.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a rule based plan validator. Each action lists what it needs and what it gives. The validator walks through the plan and reports every missing precondition and whether the goal is reached.

```python
ACTIONS = {
    "search_flights": {"needs": set(), "gives": {"flight_options"}},
    "select_flight": {"needs": {"flight_options"}, "gives": {"chosen_flight"}},
    "collect_payment": {"needs": {"chosen_flight"}, "gives": {"payment_done"}},
    "issue_ticket": {"needs": {"chosen_flight", "payment_done"}, "gives": {"ticket"}},
}


def validate_plan(plan, goal):
    state = set()
    problems = []
    for n, step in enumerate(plan, 1):
        if step not in ACTIONS:
            problems.append(f"step {n}: unknown action {step}")
            continue
        missing = ACTIONS[step]["needs"] - state
        if missing:
            problems.append(f"step {n}: {step} is missing {sorted(missing)}")
        state |= ACTIONS[step]["gives"]
    if goal not in state:
        problems.append(f"goal {goal} is never reached")
    return {"valid": not problems, "problems": problems}


if __name__ == "__main__":
    plans = {
        "plan_a": ["search_flights", "select_flight", "issue_ticket"],
        "plan_b": ["search_flights", "select_flight", "collect_payment", "issue_ticket"],
        "plan_c": ["search_flights", "collect_payment"],
    }
    for name, plan in plans.items():
        print(name, validate_plan(plan, goal="ticket"))

```

Output:

```text
plan_a {'valid': False, 'problems': ["step 3: issue_ticket is missing ['payment_done']"]}
plan_b {'valid': True, 'problems': []}
plan_c {'valid': False, 'problems': ["step 2: collect_payment is missing ['chosen_flight']", 'goal ticket is never reached']}
```

### 7.2 Code explanation

- ACTIONS describes each tool with its preconditions in needs and its results in gives.
- validate_plan simulates the plan step by step and records any precondition that no earlier step produced.
- plan_a is missing the payment step and plan_c skips flight selection and never reaches the goal while plan_b passes.
- The problems list explains why a plan failed which is more useful for debugging than a bare Yes or No.

### 7.3 Best coding practices

- Review the full plan against the actual task requirements not just individual step logic.
- Check for a missing prerequisite step a common cause of a plan that looks reasonable but would actually fail.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Agent frameworks such as LangGraph let you pause after the planning node with an interrupt so the plan can be checked before tools run.
- LLM judge prompts with a fixed rubric are the usual mechanism for open ended plans written in natural language.

### 8.2 Frameworks

Evaluation Frameworks covered earlier can be extended to include a plan review stage specifically for agent tasks.

### 8.3 Tools

Evaluation Datasets covered earlier can include complex multi-step tasks specifically for planning evaluation testing.

### 8.4 When to use each

Use Planning Evaluation before allowing an agent to execute a genuinely high-stakes complex task especially one with real-world consequences.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches a flawed plan before it leads to a costly real-world mistake.
- Separates good thinking from good execution a genuinely distinct concern.

### 9.2 Drawbacks

- A plan that looks sound on review can still fail during actual execution due to real-world surprises.
- Reviewing every proposed plan adds real evaluation overhead before an agent can act.

### 9.3 Trade-offs

Planning evaluation trades some added latency before execution for real protection against a fundamentally flawed approach.

### 9.4 Common mistakes

- Reviewing only individual step logic without checking whether the overall plan actually accomplishes the real goal.
- Skipping planning evaluation for a genuinely high-stakes task under time pressure.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice reviews an agent's proposed plan before execution especially for a genuinely high-stakes real-world task.

### 10.2 Optimization techniques

Check specifically for a missing prerequisite step a common and genuinely costly planning flaw.

### 10.3 Performance recommendations

Combine automated plan review with human oversight for the most critical high-stakes agent tasks.

---

## 11. Real Company Usage

### 11.1 PlanBench

PlanBench from Arizona State University tests whether language models can produce valid plans for classic planning domains like Blocksworld and checks each plan with an automatic validator.

### 11.2 TravelPlanner

TravelPlanner released in 2024 scores agent trip plans on delivery commonsense constraints and hard constraints and showed that full plan success is still rare.

### 11.3 VAL plan validator

VAL is the plan validation tool used in the International Planning Competition. It checks a PDDL plan step by step against action preconditions which is the same idea as the validator in section 7.

### 11.4 LangGraph human in the loop

LangGraph supports interrupts so a plan-and-execute agent can stop after planning and wait for a human or an automated check to approve the plan.

### 11.5 Production architecture

A typical production setup runs a rule based validator on every plan and an LLM judge on plans the rules cannot cover. Plans for high risk actions also wait for human approval before execution.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plan out a planning evaluation process for an AI agent handling a complex task.

### 12.2 Step-by-step implementation

1. Define a genuinely complex task requiring multiple steps to accomplish.
2. Have your agent propose a plan for accomplishing that task.
3. Review the plan for whether it would genuinely accomplish the real goal.
4. Identify any missing step and describe how you would fix the agent's planning process.

### 12.3 Production-ready approach

A production-ready approach reviews every proposed plan for a high-stakes task before execution catching a fundamental flaw early.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an agent proposing a plan that omits a genuinely required prerequisite step causing eventual execution failure.

### 13.2 Debugging techniques

When an agent task fails partway through review whether the original plan actually accounted for that specific requirement.

### 13.3 Monitoring

Monitor the share of plans that fail validation and the most common failure reasons for any production agent. A rising share after a prompt or model change is an early warning before task success drops.

### 13.4 Logging

Log every proposed plan alongside its review verdict supporting later analysis of planning quality.

### 13.5 Security

Treat a flawed plan for a safety-relevant task as a serious concern halting execution before any real harm occurs.

### 13.6 Cost optimization

Catching a flawed plan before execution is far cheaper than the cost of an agent failing partway through a real live task.

---

## 14. Summary

### 14.1 Key takeaways

- Planning Evaluation checks whether an agent's proposed plan actually accomplishes a real task.
- It catches a flawed plan before it leads to a costly real-world mistake.
- It sets up Task Success Rate Planning Accuracy and Goal Completion all covered next.

### 14.2 Important points to remember

- Review the full plan against real task requirements not just individual step logic.
- Check specifically for a missing prerequisite step.
- The next lesson covers Task Success Rate measuring how often an agent actually completes its assigned task.

### 14.3 Quick revision

Planning Evaluation checks whether an agent's proposed plan actually accomplishes a real task catching a flawed approach before any costly real-world action is taken. The next lesson covers Task Success Rate measuring how often an agent actually completes its assigned task.

