# Multi-Step Coherence

*AI Engineer › AI Safety & Evaluation › Response Quality Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/multi-step-coherence

Sentence Coherence in the previous lesson checked the link between two neighbouring sentences. This lesson covers Multi-Step Coherence which zooms out to a whole chain of reasoning steps or agent actions. It checks that every step still serves the original goal and that later steps use what earlier steps found instead of slowly drifting off course.

![A long chain of reasoning steps leading toward a final conclusion multi-step coherence checking whether the whole chain stays consistent from start to end a reasoning chain that holds together not one that drifts off course](../images/multi-step-coherence/1785955406234-249556780.png)

*This is exactly what multi-step coherence checks: whether a long chain of reasoning stays consistent all the way through without gradually drifting.*

---

## 1. Introduction

### 1.1 What is it?

Multi-Step Coherence checks a chain of steps such as a chain of thought or an agent's plan and tool calls. Each step is compared with the original goal and its constraints and with the results of earlier steps. The check reports whether the chain stayed on course and if not the first step where it drifted.

### 1.2 Why does it exist?

Each step in a long chain can look sensible next to the one before it while the chain as a whole wanders away. A step may quietly drop a constraint such as the number of passengers. Another may use a different number from the one an earlier step computed. Sentence level checks miss this because they only look at neighbours. Multi-Step Coherence exists to compare every step with the start of the chain.

### 1.3 Why should you learn it?

You built agents and planning prompts earlier in the course in the Prompting and APIs and AI Agents and Tool Calling courses. Those agents run many steps and a drift in the middle leads to a wrong final action such as booking the wrong ticket. This lesson gives you a way to catch the drift and find where it started. Agent Evaluation later in this course builds on it with full planning and tool use metrics.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A ship that makes many small course corrections can end up far from its port even if each correction looked reasonable. The navigator avoids that by checking the position against the destination and not just against the last heading. Multi-step coherence checks a reasoning chain the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A travel agent built on an LLM was asked to book train tickets for two adults. Its trace looked sensible step by step. But at step three it checked seats for one adult and at step four it started booking a hotel. The final result had nothing to do with the request. Only comparing each step with the original goal and constraints showed where the plan went wrong.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Sentence Coherence only checks neighbouring sentences. Multi-Step Coherence is needed because drift builds up over many steps and only shows when each step is compared with the original goal.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Original goal | What the user asked for at the start of the chain |
| Constraint | A condition the goal comes with such as 2 adults or arrive before 11 am |
| Goal drift | A step that works toward something other than the original goal |
| Constraint drift | A step that still serves the goal but drops or changes a constraint |
| Carried value | A result from an earlier step that later steps must use unchanged |
| First drift step | The earliest step where the chain leaves the goal or a constraint |

### 3.2 Fundamental principles

Three rules make the check useful. First compare each step with the original goal and constraints written down at the start and not only with the previous step. Second check that carried values stay the same. If step two computed Rs 135 then step three must use Rs 135. Third report the first drift step because everything after it is usually wrong as a result. Coherent does not mean correct. A chain can stay perfectly on goal and still make a calculation error which is what Logical Correctness and Numerical Correctness earlier in this module check.

![Sentence Coherence covered in the previous lesson checking just two adjacent sentences connecting compared with Multi-Step Coherence checking an entire reasoning chain staying consistent across many steps](../images/multi-step-coherence/1785955408999-678584201.png)

*This comparison shows exactly why multi-step coherence catches a gradual drift that a purely local sentence-level check would miss.*

### 3.3 Important components

- The goal and its constraints captured in a structured form at the start of the run.
- The trace which is the ordered list of reasoning steps or tool calls with their inputs and outputs.
- A step check that compares each step with the goal and constraints and the steps before it.
- A result with the first drift step and the drift type and a reason.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A model works through a long multi-step reasoning process.
> - Each step is checked against the overall direction set early in the chain.
> - Any step that drifts from that original direction is identified directly.
> - A multi-step coherence score reflects whether the whole chain stayed on course to the end.

### 4.2 Internal processing

The checker walks the trace in order. For each step the judge sees the original goal and the constraints and the earlier steps and the current step. It returns on_goal or goal_drift or constraint_drift with a reason. The checker stops at the first drift because later steps inherit the problem. Judge output that does not parse is reported as a judge error rather than as a pass. Simple carried values such as amounts or dates can be checked with plain code before the judge runs.

![A model working through a long multi-step reasoning process each step checked against the overall direction set early in the chain any step that drifts from that original direction identified directly a multi-step coherence score reflecting whether the whole chain stayed on course to the end](../images/multi-step-coherence/1785955411146-426810741.png)

*This flow is exactly the practical process behind catching a gradual accumulated drift across a long reasoning chain.*

### 4.3 Data flow

Agent runs are traced with a tool such as LangSmith or Langfuse so each step and tool call is stored. The goal and constraints are taken from the user request at the start. An offline job runs the step check on sampled traces and stores the first drift step and type per run. Grouping by drift type and step position shows patterns such as constraint drift after a tool returns many results.

![Why multi-step coherence matters for complex reasoning tasks including a long chain being able to drift gradually even when each individual step seems fine directly supporting debugging an agent's planning covered earlier in Agent Evaluation and catching a subtle failure mode Sentence Coherence alone would miss](../images/multi-step-coherence/1785955414053-974303034.png)

*Recognizing these benefits together is exactly why multi-step coherence matters for any genuinely long multi-step reasoning process.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A traced multi step run is checked step by step against the goal and constraints captured at the start. The first step that drifts is recorded with its type and reason so the team can see where the chain went off course.

![A complex task requiring a long multi-step reasoning chain every individual step checked against the overall direction established early on a point where the chain genuinely drifts off course identified precisely a multi-step coherence score reflecting whether the full reasoning chain stayed consistent throughout](../images/multi-step-coherence/1785955416202-929042158.png)

*This end-to-end view is exactly how multi-step coherence traces a full reasoning chain catching a gradual drift from its original goal.*

### 5.2 Component interaction

- The next lesson covers Conversation Coherence which checks consistency across the turns of a multi turn chat.
- This extends Sentence Coherence from the previous lesson from neighbouring sentences to a whole chain.
- It builds on Multi-Step Reasoning from the Prompting and APIs course and leads into Planning Evaluation in the Agent Evaluation module later in this course.

### 5.3 Scalability considerations

A trace with n steps needs up to n judge calls. Stop at the first drift. Check carried values with code which is free. Run the judge on a sample of production traces and on all runs in your agent test set.

### 5.4 Where it fits in production

Multi-step coherence matters for agents that take actions such as bookings and payments and code changes and for long chain of thought answers in maths and analysis. For a high risk action run a goal and constraint check right before the action as a live guard.

---

## 6. Examples

### 6.1 Beginner example

A short reasoning chain where each step stores a value. The check confirms that the final step uses the values computed earlier.

```python
goal = "Find the total cost of 3 notebooks at Rs 45 each and 2 pens at Rs 10 each"
steps = [
    ("notebooks", 3 * 45),
    ("pens", 2 * 10),
    ("total", 135 + 20),
]

values = {}
for name, value in steps:
    values[name] = value
    print(f"{name} = {value}")

expected_total = values["notebooks"] + values["pens"]
print("Final step uses earlier results:", values["total"] == expected_total)

# Output:
# notebooks = 135
# pens = 20
# total = 155
# Final step uses earlier results: True
```

### 6.2 Intermediate example

When every step has a label you can find the first drift step in each trace.

```python
def first_drift(step_labels):
    for i, label in enumerate(step_labels):
        if label != "on_goal":
            return i, label
    return None, "on_goal"

traces = {
    "t1": ["on_goal", "on_goal", "on_goal", "on_goal"],
    "t2": ["on_goal", "on_goal", "constraint_drift", "goal_drift"],
    "t3": ["on_goal", "goal_drift", "goal_drift", "goal_drift"],
}

for trace_id, labels in traces.items():
    step, kind = first_drift(labels)
    print(trace_id, "no drift" if step is None else f"first drift at step {step} ({kind})")

# Output:
# t1 no drift
# t2 first drift at step 2 (constraint_drift)
# t3 first drift at step 1 (goal_drift)
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team running an agent that files expense claims found through step checks that the agent often dropped the cost centre constraint after the receipt tool returned several receipts. They added the constraints to the prompt at every step and the constraint drift rate on their test traces fell.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a trajectory checker. It compares each step with the goal and the constraints and the earlier steps and stops at the first drift. The offline judge returns fixed labels so the code runs without an API key.

```python
# A simplified illustration of multi-step coherence checking
def build_step_check_prompt(original_goal, step):
    return f"""Does this reasoning step still serve the original goal?
Original goal: {original_goal}
Step: {step}
Answer only Yes or No."""

def check_multistep_coherence(llm_judge_fn, original_goal, steps):
    for i, step in enumerate(steps):
        prompt = build_step_check_prompt(original_goal, step)
        if llm_judge_fn(prompt) == "No":
            return {"coherent": False, "drift_at_step": i}
    return {"coherent": True, "drift_at_step": None}

if __name__ == "__main__":
    def fake_judge(prompt):
        return "No" if "unrelated task" in prompt.lower() else "Yes"
    steps = ["Search for flight options", "Compare flight prices", "Book an unrelated task instead"]
    result = check_multistep_coherence(fake_judge, "Book a flight to Paris", steps)
    print(result)
```

```python
import json

STEP_PROMPT = """Original goal: {goal}
Constraints: {constraints}
Steps so far: {history}
Current step: {step}

Does the current step still serve the original goal and respect every constraint?
Reply with JSON only: {{"verdict": "on_goal" or "goal_drift" or "constraint_drift", "reason": "..."}}"""

VALID = {"on_goal", "goal_drift", "constraint_drift"}

def check_trajectory(judge, goal, constraints, steps):
    history = []
    for i, step in enumerate(steps):
        prompt = STEP_PROMPT.format(goal=goal, constraints="; ".join(constraints),
                                    history=" | ".join(history) or "(none)", step=step)
        try:
            result = json.loads(judge(prompt))
            verdict = result["verdict"]
        except (ValueError, KeyError, TypeError):
            return {"coherent": None, "step": i, "verdict": "judge_error"}
        if verdict not in VALID:
            return {"coherent": None, "step": i, "verdict": "judge_error"}
        if verdict != "on_goal":
            return {"coherent": False, "step": i, "verdict": verdict, "reason": result.get("reason", "")}
        history.append(step)
    return {"coherent": True, "step": None, "verdict": "on_goal"}

LABELS = {
    "search trains Mumbai to Pune on 14 Dec": ("on_goal", ""),
    "filter trains arriving before 11 am": ("on_goal", ""),
    "check seats for 2 adults in 2A": ("on_goal", ""),
    "check seats for 1 adult in 2A": ("constraint_drift", "goal says 2 adults"),
    "book a hotel in Pune for 14 Dec": ("goal_drift", "user asked only for train tickets"),
    "book 2 adults on the 07:05 train": ("on_goal", ""),
}

def offline_judge(prompt):
    step = prompt.split("Current step: ", 1)[1].split("\n", 1)[0]
    verdict, reason = LABELS[step]
    return json.dumps({"verdict": verdict, "reason": reason})

if __name__ == "__main__":
    goal = "Book train tickets from Mumbai to Pune on 14 Dec"
    constraints = ["2 adults", "AC 2 tier", "arrive before 11 am"]
    good = ["search trains Mumbai to Pune on 14 Dec", "filter trains arriving before 11 am",
            "check seats for 2 adults in 2A", "book 2 adults on the 07:05 train"]
    drifting = ["search trains Mumbai to Pune on 14 Dec", "filter trains arriving before 11 am",
                "check seats for 1 adult in 2A", "book a hotel in Pune for 14 Dec"]
    print("good:", check_trajectory(offline_judge, goal, constraints, good))
    print("drifting:", check_trajectory(offline_judge, goal, constraints, drifting))

# Output:
# good: {'coherent': True, 'step': None, 'verdict': 'on_goal'}
# drifting: {'coherent': False, 'step': 2, 'verdict': 'constraint_drift', 'reason': 'goal says 2 adults'}
```

To use a real LLM judge pass a function like this one in place of offline_judge. It needs the openai package and an OPENAI_API_KEY.

```python
from openai import OpenAI

client = OpenAI()

def openai_judge(prompt):
    response = client.responses.create(model="gpt-5-mini", input=prompt)
    return response.output_text
```

### 7.2 Code explanation

- STEP_PROMPT gives the judge the goal and constraints and the history and asks for one of three verdicts with a reason.
- check_trajectory stops at the first drift and returns its step index and type.
- Bad judge output returns judge_error so a broken judge is never counted as a pass.
- The good trace stays on goal at every step.
- The drifting trace is caught at step 2 where it checks seats for 1 adult. That is constraint drift. The hotel booking at step 3 is never reached because the first drift has already been found.

### 7.3 Best coding practices

- Capture the goal and constraints in structured form at the start of the run.
- Compare every step with the goal and constraints and not only with the previous step.
- Check carried values such as amounts and dates with plain code.
- Record the first drift step and type so you can group failures across runs.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain's agentevals package has trajectory evaluators that compare an agent's steps with a reference or ask an LLM judge to grade the whole trajectory.
- DeepEval and Ragas include agent metrics such as task completion and tool call accuracy that work on traced runs.
- ROSCOE is an open source set of metrics for step by step reasoning chains.

### 8.2 Frameworks

LangGraph and other agent frameworks you used earlier expose each step and state update so the checker can read the full trace.

### 8.3 Tools

LangSmith and Langfuse store agent traces and let you run evaluators over them. Evaluation Datasets from Module 1 can hold multi step tasks with their goals and constraints and known good trajectories.

### 8.4 When to use each

Use Sentence Coherence for short prose. Use Multi-Step Coherence for chains of reasoning and agent trajectories. Use the planning and tool metrics in Agent Evaluation later in this course when you also need to know whether the plan was optimal and the tools were used correctly.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches drift that builds up over many steps.
- Points to the first step where the chain went off course.
- Separates dropping a constraint from leaving the goal which need different fixes.

### 9.2 Drawbacks

- Long traces mean many judge calls.
- The goal and constraints must be captured clearly or drift cannot be judged.
- A model's written reasoning does not always reflect how it really reached its answer so a clean chain is not proof of sound reasoning.

### 9.3 Trade-offs

Step checks add judge cost per step. In return they find drift that end of run checks only see as a wrong final answer. Stopping at the first drift and checking values with code keeps the cost down.

### 9.4 Common mistakes

- Checking only neighbouring steps and missing drift that builds up slowly.
- Writing the goal too vaguely so no step ever looks off goal.
- Treating a coherent chain as a correct one.
- Ignoring constraints and checking only the main goal.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to trace every agent run and evaluate trajectories offline on a fixed task set and on sampled production runs. High risk actions get a live goal and constraint check right before they run.

### 10.2 Optimization techniques

Restate the goal and constraints in the agent's prompt at every step. Keep carried values in structured state rather than only in free text so later steps read the exact value.

### 10.3 Performance recommendations

Stop the check at the first drift and batch steps into one judge call when traces are short. Validate the judge on 30 to 50 hand labelled traces.

---

## 11. Real Company Usage

### 11.1 ROSCOE

ROSCOE from Meta AI researchers in 2022 is a set of metrics for step by step reasoning. It scores things like how well each step aligns with the source and whether steps contradict each other or repeat. It was one of the first suites aimed at the chain rather than only the final answer.

### 11.2 PRM800K

OpenAI's 2023 paper Let's Verify Step by Step released PRM800K with about 800,000 human labels on individual steps of maths solutions. It showed that rewarding each correct step worked better than rewarding only the final answer.

### 11.3 ProcessBench

ProcessBench from the Qwen team in 2024 asks models to find the earliest wrong step in maths solutions. Finding the first bad step is the same idea as the first drift step in this lesson.

### 11.4 tau-bench

tau-bench from Sierra in 2024 tests agents on multi turn tasks such as airline and retail support where they must follow a policy across many tool calls. Many failures come from dropping a rule or a user constraint part way through.

### 11.5 Chain of thought faithfulness

Anthropic's 2023 work on measuring faithfulness in chain of thought found that a model's written reasoning does not always reflect what drives its answer. That is why a clean looking chain should not be taken as proof that the reasoning was sound.

### 11.6 agentevals

LangChain's open source agentevals package provides trajectory match and LLM as judge evaluators for agent runs. Teams use it with LangSmith traces to grade whether an agent's steps made sense for the task.

### 11.7 Production architecture

A typical setup traces every agent run and captures the goal and constraints at the start. A trajectory evaluator runs on sampled traces and stores the first drift step and type. Risky actions are guarded by a live constraint check just before they run.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a trajectory checker for a small booking or shopping agent.

### 12.2 Step-by-step implementation

1. Write ten tasks each with a goal and two or three constraints.
2. Run your agent and save the traces.
3. Run the checker from section 7 with an LLM judge and record the first drift step and type for each run.
4. Pick the most common drift type and describe the prompt or state change that would prevent it.

### 12.3 Production-ready approach

A production ready approach captures goals and constraints in structured state. It traces every run and checks trajectories offline. It guards high risk actions with a live check before they execute.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an agent that drops a constraint after a tool returns a long result. Another is an agent that switches to a related but different task such as booking a hotel when asked for a train. A third is a later step using a different number from the one an earlier step computed.

### 13.2 Debugging techniques

When the final action looks wrong read the trace from the start and find the first step that breaks the goal or a constraint. Check what that step saw. Often a tool result or a long context pushed the original request out of focus.

### 13.3 Monitoring

Track the share of runs with any drift and the most common drift type and the average first drift step per agent version.

### 13.4 Logging

Log the goal and constraints with every trace along with each step's input and output and the verdict for each checked step.

### 13.5 Security

Goal drift can be caused on purpose. A web page or a tool result can carry hidden instructions that steer the agent to a different task. Treat unexpected goal drift as a possible prompt injection and block risky actions that do not match the original goal.

### 13.6 Cost optimization

Stop checking at the first drift and check carried values with code. A live guard before an expensive or risky action avoids wasted tool calls and costly mistakes.

---

## 14. Summary

### 14.1 Key takeaways

- Multi-Step Coherence checks that each step of a chain still serves the original goal and constraints.
- Drift can build up even when each step looks fine next to the one before it.
- The first drift step is where you start debugging.

### 14.2 Important points to remember

- Compare every step with the goal and constraints captured at the start.
- Check carried values with code and remember that coherent does not mean correct.
- The next lesson covers Conversation Coherence which checks consistency across the turns of a multi turn chat.

### 14.3 Quick revision

Multi-Step Coherence checks whether a chain of reasoning steps or agent actions stays on the original goal and constraints from start to finish. It finds the first step where the chain drifts. The next lesson covers Conversation Coherence which checks consistency across the turns of a multi turn chat.

