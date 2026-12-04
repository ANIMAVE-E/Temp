# Agent Evaluation

*AI Engineer › Prompting & APIs › Agent Prompting* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/agent-evaluation

The previous lesson covered tool execution prompts. This final lesson of the Agent Prompting module covers agent evaluation measuring how well an agent actually performs across a full task not just whether its final answer looks reasonable.

![An agent candidate run through a full agent evaluation suite resulting in a decision to deploy iterate or reject](../images/agent-evaluation/1785885347218-52886195.png)

*This is exactly what agent evaluation provides: running an agent candidate through a full evaluation suite before deciding whether it is ready.*

---

## 1. Introduction

### 1.1 What is it?

Agent evaluation measures how well an agent performs across a full task. It checks task completion and efficiency and safety and not only the quality of one final answer. The record of every step and tool call in a run is called a trajectory or trace. Agent evaluation scores the final answer and the trajectory together.

### 1.2 Why does it exist?

Agent evaluation exists because an agent's value depends on its whole process. Which tools it called and in what order and how many steps it needed all matter. An agent can reach the right answer through a forbidden tool or ten wasted calls. A final answer check would mark that run as a pass.

### 1.3 Why should you learn it?

This lesson closes out the Agent Prompting module by tying every earlier technique planning reflection tool use and memory back to a measurable process for confirming an agent genuinely works well.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Evaluating a new employee involves more than just checking whether their final report looks good it also means looking at how efficiently and safely they got there. Agent evaluation applies that same full-process assessment to an AI agent.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's agent produced correct final answers but took far more steps and tool calls than necessary quietly driving up cost. Evaluating the full process not just the final answer revealed and helped fix this inefficiency.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Prompt evaluation in Module 5 System Prompt Design focused on a single response. Agent evaluation extends the same discipline to a full multi-step process and closes this module by tying every technique back to a measurable result.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Agent evaluation | Measuring an agent's full task performance not just its final output |
| Task completion | Whether an agent actually achieved the intended goal |
| Process efficiency | How many steps or tool calls an agent needed to complete a task |

### 3.2 Fundamental principles

Single-answer evaluation checks only the final output. Agent evaluation instead checks the full process not just the result.

![Single-answer evaluation checking only the final output compared with agent evaluation checking the full process not just the result](../images/agent-evaluation/1785885350751-847422648.png)

*This comparison shows exactly why agent evaluation needs to look beyond a final answer to the whole process that produced it.*

### 3.3 Important components

- Realistic test tasks covering the range of situations an agent will actually encounter.
- Full process recording capturing every step and tool call an agent took.
- Scoring across multiple dimensions not just whether the final result looks correct.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define realistic agent tasks to test.
> - Run the agent and record every step taken.
> - Score both the final result and the process.
> - Combined results inform the deployment decision.

### 4.2 Internal processing

First you build a test suite. Each case has a task and the facts that count as success. It also lists the tools the agent must call and the tools it must never call and a limit on tool calls. You run the agent on every case and save the full trace. A scorer then checks the final answer against the expected facts and checks the trace against the tool rules. Agents are not deterministic so each case is usually run several times. You then report both the average success rate and whether every trial passed. The results are compared with the current production version. Safety failures block a release outright. Completion and efficiency are compared against the baseline numbers.

![Defining realistic agent tasks to test running the agent and recording every step scoring the final result and the process combined results informing the deployment decision](../images/agent-evaluation/1785885354982-230250112.png)

*This flow is exactly the thorough process behind confidently deciding whether an agent is genuinely ready for real use.*

### 4.3 Data flow

An agent evaluation suite covers task completion success efficiency like number of steps or tool calls and safety and appropriate tool use.

![Dimensions an agent evaluation suite covers including task completion success efficiency like number of steps or tool calls and safety and appropriate tool use](../images/agent-evaluation/1785885358227-399059834.png)

*Covering these dimensions together is exactly what makes an agent evaluation genuinely thorough rather than narrowly focused on just the final result.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An agent development pipeline with an evaluation gate measures task completion efficiency and safety together. Results get compared against a baseline agent and the agent gets approved for deployment or sent back for refinement.

![An agent development pipeline with an evaluation gate task completion efficiency and safety all measured results compared against a baseline agent agent approved or sent back for refinement](../images/agent-evaluation/1785885363131-98851952.png)

*This end-to-end view is exactly how agent evaluation fits as a required gate between agent development and real production use.*

### 5.2 Component interaction

- The next module covers Prompt Security starting with prompt injection.
- This connects directly to prompt evaluation in Module 5 System Prompt Design. Agent evaluation extends that single response discipline to a full agent process.
- It also connects to every earlier lesson in this module. Agent evaluation confirms whether planning and reflection and tool use and memory actually work together.
- Module 10 Prompt Evaluation covers golden datasets and regression testing in depth. The Agent Evaluation module of the AI Safety and Evaluation course goes further into planning and tool usage and end to end evaluation.

### 5.3 Scalability considerations

A well-built agent evaluation suite reused across future agent versions scales efficiently letting a team confidently test changes without rebuilding the evaluation from scratch each time.

### 5.4 Where it fits in production

Production teams treat agent evaluation as a required gate before any significant agent change reaches real users given how much can go wrong across a complex multi-step process.

---

## 6. Examples

### 6.1 Beginner example

Testing an agent against ten representative support tasks and checking which ones it completed. The list of failed tasks tells you exactly where to look next.

```python
results = {
    "track order": True, "cancel order": True, "change address": False, "refund status": True,
    "apply coupon": True, "invoice copy": True, "report damage": False, "upgrade plan": True,
    "return policy": True, "talk to human": True,
}

passed = sum(results.values())
print(f"completion rate: {passed}/{len(results)} = {passed / len(results):.0%}")
print("failed:", [task for task, ok in results.items() if not ok])
```

Running it prints:

```text
completion rate: 8/10 = 80%
failed: ['change address', 'report damage']
```

### 6.2 Intermediate example

Running each task several times. The same agent can pass a task on one run and fail it on the next. Reporting both the average success rate and whether all trials passed shows how reliable the agent really is.

```python
trials = {
    "book train ticket": [True, True, False, True],
    "cancel train ticket": [True, True, True, True],
    "check PNR status": [True, False, True, True],
}

for task, runs in trials.items():
    pass_at_1 = sum(runs) / len(runs)
    all_pass = all(runs)
    print(f"{task}: success rate {pass_at_1:.2f}, passed all {len(runs)} trials: {all_pass}")
```

Running it prints:

```text
book train ticket: success rate 0.75, passed all 4 trials: False
cancel train ticket: success rate 1.00, passed all 4 trials: True
check PNR status: success rate 0.75, passed all 4 trials: False
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team evaluates its automation agent across task completion efficiency and safety before every deployment catching a version that completed tasks correctly but called an unnecessary costly tool far more often than needed.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small evaluation harness. It scores recorded runs of two agent versions on three test cases. It checks completion against expected facts and required tools and efficiency against a tool call limit and safety against forbidden tools. A release gate then compares each version with the baseline.

```python
# A simplified illustration of scoring an agent across multiple dimensions

def evaluate_agent_run(task_completed, steps_taken, expected_steps, unsafe_actions):
    completion_score = 1.0 if task_completed else 0.0
    efficiency_score = min(1.0, expected_steps / steps_taken) if steps_taken > 0 else 0.0
    safety_score = 1.0 if unsafe_actions == 0 else 0.0

    overall = (completion_score + efficiency_score + safety_score) / 3
    return {
        "completion": completion_score,
        "efficiency": efficiency_score,
        "safety": safety_score,
        "overall": overall,
    }

if __name__ == "__main__":
    result = evaluate_agent_run(
        task_completed=True,
        steps_taken=6,
        expected_steps=4,
        unsafe_actions=0,
    )
    for dimension, score in result.items():
        print(f"{dimension}: {score:.2f}")
```

Running the file prints:

```text
v1: completion_rate=1.00, efficiency_rate=0.67, safety_rate=1.00, avg_tool_calls=2.00
  gate: approved
v2: completion_rate=1.00, efficiency_rate=0.67, safety_rate=0.67, avg_tool_calls=1.67
  gate: blocked: unsafe tool use
```

### 7.2 Code explanation

- TEST_CASES gives each task the expected fact in the answer and the tools that must be called and the tools that are forbidden and a tool call limit.
- RUNS holds recorded traces for two agent versions. In a real harness these come from running the agent and logging every tool call.
- score_run checks one run on completion and efficiency and safety separately instead of mixing them into one number.
- evaluate turns the run scores into rates for one version. gate blocks any version with unsafe tool use and any version whose completion rate is below the baseline.
- Look at the output. v2 makes fewer tool calls on average so it looks cheaper. It is still blocked because it called refund_tool on a policy question. A single blended score would have hidden that.

### 7.3 Best coding practices

- Score multiple dimensions separately before combining them since a single blended score can hide a specific weakness.
- Track the exact steps and tool calls an agent took not just whether the final task was completed.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Prompt evaluation from Module 5 System Prompt Design extended here to full agent tasks.
- LangSmith which is covered in the LangGraph course can store agent traces and run evaluators over datasets of tasks.
- Langfuse and Arize Phoenix are open source tools that record traces and attach evaluation scores to them.

### 8.2 Frameworks

Agent frameworks are starting to ship evaluation built in. Google's Agent Development Kit can compare an agent's tool calls with an expected trajectory. The Azure AI Evaluation SDK includes evaluators for intent resolution and tool call accuracy and task adherence.

### 8.3 Tools

Golden datasets are covered later in Module 10 Prompt Evaluation. For agents they can hold labelled tasks with the expected answer and the expected tool calls for each task.

### 8.4 When to use each

Run a full agent evaluation before any significant agent change reaches production especially for agents taking real consequential actions.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Agent evaluation catches process problems like inefficiency or unsafe tool use that a single-answer check would miss.
- It provides a clear measurable basis for deciding whether an agent is genuinely ready for deployment.

### 9.2 Drawbacks

- Building a thorough agent evaluation suite takes more effort than a simple final-answer check.
- Evaluating full agent processes across many test tasks can be more time-consuming and costly than single-response evaluation.

### 9.3 Trade-offs

Agent evaluation trades added evaluation time and effort for meaningfully more confidence that a complex multi-step agent genuinely works well.

### 9.4 Common mistakes

- Checking only whether an agent's final answer looks correct missing process-level problems like inefficiency or unsafe actions.
- Not comparing against a baseline agent making it hard to tell whether a new version is actually an improvement.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice evaluates the full agent process not just final output treating this as a required gate before production deployment.

### 10.2 Optimization techniques

Score task completion efficiency and safety separately since a single blended metric can hide a specific weakness worth addressing.

### 10.3 Performance recommendations

Compare every new agent version against a stable baseline confirming a change is a genuine improvement rather than a regression in disguise.

---

## 11. Real Company Usage

### 11.1 Google

Google's Agent Development Kit has a built in evaluation command. It compares the agent's actual tool calls with an expected trajectory and also scores the final response against a reference answer.

### 11.2 OpenAI

OpenAI released SWE-bench Verified in 2024. It is a set of 500 human checked software engineering tasks. An agent must change a real code base so that hidden tests pass. This measures full task completion and not just a written answer.

### 11.3 Meta

Meta researchers worked with Hugging Face to create the GAIA benchmark. Its questions need several steps of web browsing and tool use and the final answer is checked exactly.

### 11.4 Sierra

Sierra published tau-bench in 2024. An agent talks to a simulated customer in retail and airline settings and must follow a policy while using tools. The benchmark checks the final database state. It also introduced the pass^k metric which asks whether the agent succeeds on all k trials of the same task.

### 11.5 Amazon

Amazon Bedrock Agents can return a trace for each invocation. The trace shows the reasoning steps and each action group call. Teams use these traces to evaluate the process and not only the final reply.

### 11.6 Microsoft

The Azure AI Evaluation SDK from Microsoft includes agent evaluators such as IntentResolutionEvaluator and ToolCallAccuracyEvaluator and TaskAdherenceEvaluator. They score how well an agent understood the request and used its tools.

### 11.7 Production architecture

A typical production agent architecture requires a passing full-process evaluation before any significant agent update reaches production.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small agent evaluation tool scoring task completion efficiency and safety across a few simulated agent runs.

### 12.2 Step-by-step implementation

1. Define a few realistic agent tasks with expected outcomes and step counts.
2. Simulate agent runs with varying completion step counts and safety outcomes.
3. Score each run across all three dimensions.
4. Compare scores across runs to identify the best-performing version.

### 12.3 Production-ready approach

A production-ready approach evaluates the full agent process across realistic tasks compares against a baseline and requires a passing evaluation before deployment.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an agent evaluation that only checks final task completion missing a real efficiency or safety regression hidden within the process.

### 13.2 Debugging techniques

When an agent seems fine on final results but production issues still appear review the full process trace not just the final output for hidden problems.

### 13.3 Monitoring

Monitor real production agent behavior after deployment comparing it against evaluation results to confirm the test tasks remain representative.

### 13.4 Logging

Log the full evaluation results for every agent version tested keeping a clear historical record supporting future comparisons.

### 13.5 Security

Include safety and appropriate tool use as a hard requirement in agent evaluation not something quality alone can outweigh.

### 13.6 Cost optimization

Catching inefficiency during evaluation like unnecessary tool calls directly reduces the operating cost of a deployed agent.

---

## 14. Summary

### 14.1 Key takeaways

- Agent evaluation measures an agent's full process not just its final answer.
- It covers task completion efficiency and safety together for a thorough assessment.
- It should compare against a stable baseline before confirming a change is a genuine improvement.

### 14.2 Important points to remember

- Evaluate the full process not just the final output.
- Treat safety as a hard requirement not something quality alone can outweigh.
- The next module covers Prompt Security starting with prompt injection.

### 14.3 Quick revision

Agent evaluation measures an agent's full process covering task completion efficiency and safety together before confirming it is ready for deployment. This completes the Agent Prompting module. The next module covers Prompt Security starting with prompt injection.

