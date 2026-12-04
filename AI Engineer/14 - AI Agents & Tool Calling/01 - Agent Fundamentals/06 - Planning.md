# Planning

*AI Engineer › AI Agents & Tool Calling › Agent Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/planning

The previous lesson covered tool calling where a model asks your code to run a function and reads the result. This lesson covers planning. Before calling any tool the model writes down the steps it will take to reach the goal. Then your code runs those steps and changes the plan when something goes wrong.

![A goal broken into a sequence of steps executed one by one](../images/planning/1785845282821-21285772.png)

*This is exactly what planning does: it turns a broad goal into a concrete sequence of steps an agent can actually execute.*

---

## 1. Introduction

### 1.1 What is it?

Planning is when an agent breaks a goal into an ordered list of steps before acting. In agentic RAG each step is usually a retrieval or a tool call such as search the policy documents or look up an employee record. The plan is written as data such as a JSON list so your code can check it and run it and log it.

Planning is often contrasted with ReAct. A ReAct agent thinks and acts one step at a time and decides the next step only after seeing the last result. A plan and execute agent writes the full plan first and then executes it. Many real agents mix the two. They plan upfront and replan whenever a step fails or returns something surprising.

### 1.2 Why does it exist?

Some goals need several dependent lookups. To answer can Asha take 5 days of leave in December an HR assistant must find her employee id and fetch her leave balance and search the December leave rule. A purely reactive agent may wander and repeat searches or forget a step. A written plan makes the order explicit and lets you catch a bad approach before any tool runs.

### 1.3 Why should you learn it?

Planning makes agents cheaper and easier to debug. A planner can use a strong model once while the steps run with plain code or a small model. Research such as Plan and Solve prompting and ReWOO showed that planning upfront can match or beat step by step agents while using fewer tokens. Reflection and memory in the next lessons build on this plan and execute loop.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Before a family trip from Delhi to Goa you write a list. Book the train. Book the hotel near the station. Then book a cab from the station to the hotel. The cab booking needs the hotel name so it must come after the hotel step. If the train is full you do not give up. You change the plan and look at flights. An agent plan works the same way with steps and dependencies and a change of plan when a step fails.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A company HR assistant answers leave questions. One question needs an employee lookup and a balance check and a policy search. Without planning the agent sometimes calls the balance tool with a name instead of an id and then gives up or invents a number. With a written plan the code can see that the balance step depends on the lookup step and can replan with the error message when a step fails.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Each tool call may be correct on its own but the order matters. Planning gives the agent a visible order and gives you a place to check tool names and dependencies before anything runs. It also gives a clear point to recover when a step fails.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Planning | Breaking a goal into an ordered list of steps before acting |
| Plan step | One action in the plan such as a tool name and its argument |
| Dependency | A step that needs the result of an earlier step. Written here as #E1 meaning the result of step E1 |
| Plan and execute | An agent pattern where a planner writes the whole plan and an executor runs it |
| ReAct | An agent pattern that interleaves reasoning and one action at a time with no full plan upfront |
| Replanning | Asking the planner for a new plan when a step fails or returns new information |

### 3.2 Fundamental principles

A goal is turned into steps such as E1 then E2 then E3. Each step names one tool and its input. A later step can refer to an earlier result with a placeholder such as #E1 so the planner does not need to know the value in advance. This idea comes from ReWOO which separates planning from tool observations.

![An overall goal being broken down into Step 1 Step 2 and Step 3](../images/planning/1785795189323-845511160.png)

*This decomposition into ordered steps is exactly what defines planning turning a large abstract goal into a concrete actionable sequence.*

### 3.3 Important components

- The goal from the user.
- A planner which is a model call that returns a structured plan using only the tools you list.
- A validator that checks tool names and dependency order before anything runs.
- An executor which is plain code that runs each step with the tools from the previous lesson and fills in placeholders.
- A replanning path that sends the failure message back to the planner.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Send the goal and a short description of each tool to the planner model.
> - Get back a structured plan with numbered steps.
> - Validate the plan. Every tool must exist and every #E reference must point to an earlier step.
> - Execute the steps in order and replace placeholders with earlier results.
> - If a step fails send the error to the planner and ask for a new plan. Stop after a fixed number of replans.
> - Give the goal and the step results to the model to write the final answer.

### 4.2 Internal processing

During execution the agent keeps a results table keyed by step id. Before running a step it replaces placeholders like #E1 with values from that table. Independent steps such as a balance check and a policy search can even run in parallel. LLMCompiler from 2023 builds exactly this kind of dependency graph to run tool calls in parallel.

![A plan being created executing Step 1 using tools executing Step 2 using tools achieving the goal](../images/planning/1785795190756-228809817.png)

*This structured execution of a pre-made plan is exactly what distinguishes planning-based agents from purely reactive step-by-step approaches.*

### 4.3 Data flow

Without planning the model decides one action at a time and each decision needs another model call with the full history. With planning one planner call produces the whole route and the executor runs it with no extra model calls until the final answer or a replan. That is why plan and execute agents are often cheaper. The trade off is that the plan cannot react to results until a replan is triggered.

![No planning being reactive one step at a time only and planning first being a structured coherent multi-step approach](../images/planning/1785795192187-949316272.png)

*This structural advantage is exactly why planning improves an agent's ability to handle genuinely complex multi-step goals.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Replanning closes the loop. When a step raises an error or returns nothing useful the executor stops and sends the goal and the error and the results so far back to the planner. The planner writes a corrected plan. A replan limit stops the agent from looping forever.

![A step failing or revealing new information having the agent revise the plan](../images/planning/1785795193604-432728011.png)

*This replanning capability is exactly what keeps planning-based agents robust against unexpected results during execution.*

### 5.2 Component interaction

- Planning decides the order in which the agent uses the tool calling capability from the previous lesson.
- It is closely related to multi-hop RAG and recursive RAG from the previous module. A multi-hop plan is a planning problem where every step is a retrieval.
- Reflection in the next lesson lets the agent judge whether its steps and final answer are actually good before replying.

### 5.3 Scalability considerations

The planner call is usually the most expensive single call because it needs a capable model. Step execution is often plain code. For long tasks keep plans short (three to seven steps) and replan instead of writing a huge plan upfront because long plans go stale as soon as one result surprises you.

### 5.4 Where it fits in production

Use planning for tasks with several dependent tool calls such as HR or finance assistants and research agents and data analysis agents. For a single lookup question a plan adds latency and nothing else.

---

## 6. Examples

### 6.1 Beginner example

Plans should be data that code can check. This example uses a Pydantic model for the plan format and checks two common planner mistakes. It catches tools that do not exist and references to steps that have not run yet.

```python
from pydantic import BaseModel, ValidationError

TOOLS = {"search_policy", "find_employee", "get_leave_balance"}


class Step(BaseModel):
    id: str
    tool: str
    arg: str


class Plan(BaseModel):
    steps: list[Step]


def check_plan(raw_json):
    try:
        plan = Plan.model_validate_json(raw_json)
    except ValidationError as exc:
        return [f"bad format: {exc.error_count()} error(s)"]
    problems, seen = [], set()
    for step in plan.steps:
        if step.tool not in TOOLS:
            problems.append(f"{step.id}: unknown tool {step.tool}")
        for ref in [w for w in step.arg.split() if w.startswith("#")]:
            if ref[1:] not in seen:
                problems.append(f"{step.id}: uses {ref} before it exists")
        seen.add(step.id)
    return problems or ["plan ok"]


good = '{"steps": [{"id": "E1", "tool": "find_employee", "arg": "Asha Rao"}, {"id": "E2", "tool": "get_leave_balance", "arg": "#E1"}]}'
bad = '{"steps": [{"id": "E1", "tool": "get_leave_balance", "arg": "#E2"}, {"id": "E2", "tool": "send_email", "arg": "HR"}]}'
print(check_plan(good))
print(check_plan(bad))
print(check_plan('{"steps": "first search then answer"}'))
```

Output:

```text
['plan ok']
['E1: uses #E2 before it exists', 'E2: unknown tool send_email']
['bad format: 1 error(s)']
```

The second plan invents a send_email tool and uses #E2 before E2 exists. The third is free text instead of a list of steps. All three are caught before any tool runs.

### 6.2 Intermediate example

Here the planner is a real model call. It uses OpenAI structured output so the plan comes back already parsed into the same Plan model. The feedback argument is used for replanning. It needs an API key so run it in your own project.

```python
from openai import OpenAI
from pydantic import BaseModel

client = OpenAI()
MODEL = "gpt-5-mini"

TOOL_GUIDE = """search_policy(text): search the HR policy documents
find_employee(name): return the employee id for a name
get_leave_balance(employee_id): return remaining earned leave days"""


class Step(BaseModel):
    id: str
    tool: str
    arg: str


class Plan(BaseModel):
    steps: list[Step]


def make_plan(goal, feedback=""):
    response = client.responses.parse(
        model=MODEL,
        instructions=(
            "Plan the tool calls needed to answer the goal. Use only these tools:\n"
            + TOOL_GUIDE
            + "\nName steps E1 E2 and so on. To use an earlier result write #E1 in arg. "
            "Use the fewest steps that answer the goal."
        ),
        input=f"Goal: {goal}\n{feedback}",
        text_format=Plan,
    )
    return response.output_parsed


plan = make_plan("Can Asha Rao take 5 days of earned leave in December?")
for step in plan.steps:
    print(step.id, step.tool, step.arg)
```

Listing tools with a one line description and their argument is what keeps the planner honest. If a tool is missing from the list the planner will invent one.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> LangGraph publishes a plan and execute tutorial where a planner node writes a list of steps and an executor agent runs them and a replanner node updates the plan after each step. Gemini Deep Research from Google uses the same idea in a product. It shows the user a multi step research plan to review or edit and then runs many searches against that plan.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable plan and execute loop with replanning. The tools are small Python functions over fake HR data. To keep it runnable without an API key the planner is scripted. Its first plan makes a real mistake and its second plan fixes it. In production you replace scripted_planner with make_plan from 6.2 and pass the feedback string in.

```python
EMPLOYEES = {"Asha Rao": "EMP-1042"}
BALANCES = {"EMP-1042": 7}
POLICY = {
    "december leave": "Earned leave of up to 5 consecutive days is allowed in December with manager approval.",
    "carry forward": "Up to 30 earned leave days can be carried forward.",
}


def find_employee(name):
    return EMPLOYEES[name]


def get_leave_balance(employee_id):
    if not employee_id.startswith("EMP-"):
        raise ValueError(f"expected an employee id like EMP-1234 but got {employee_id!r}")
    return BALANCES[employee_id]


def search_policy(text):
    return next((v for k, v in POLICY.items() if k in text.lower()), "no policy found")


TOOLS = {"find_employee": find_employee, "get_leave_balance": get_leave_balance, "search_policy": search_policy}


def scripted_planner(goal, feedback):
    if not feedback:
        return [("E1", "get_leave_balance", "Asha Rao"), ("E2", "search_policy", "December leave")]
    return [("E1", "find_employee", "Asha Rao"), ("E2", "get_leave_balance", "#E1"), ("E3", "search_policy", "December leave")]


def run(goal, planner, max_replans=2):
    feedback = ""
    for attempt in range(max_replans + 1):
        plan = planner(goal, feedback)
        print(f"Plan {attempt + 1}:", [f"{i}={tool}({arg})" for i, tool, arg in plan])
        results = {}
        try:
            for step_id, tool, arg in plan:
                for ref, value in results.items():
                    arg = arg.replace(f"#{ref}", str(value))
                results[step_id] = TOOLS[tool](arg)
                print(f"  {step_id} -> {results[step_id]}")
            return results
        except Exception as exc:
            feedback = f"Step {step_id} failed: {exc}. Make a new plan."
            print("  " + feedback)
    return None


results = run("Can Asha Rao take 5 days of earned leave in December?", scripted_planner)
balance, rule = results["E2"], results["E3"]
verdict = "Yes" if balance >= 5 else "No"
print(f"Answer: {verdict}. Asha has {balance} earned leave days. Policy: {rule}")
```

Output:

```text
Plan 1: ['E1=get_leave_balance(Asha Rao)', 'E2=search_policy(December leave)']
  Step E1 failed: expected an employee id like EMP-1234 but got 'Asha Rao'. Make a new plan.
Plan 2: ['E1=find_employee(Asha Rao)', 'E2=get_leave_balance(#E1)', 'E3=search_policy(December leave)']
  E1 -> EMP-1042
  E2 -> 7
  E3 -> Earned leave of up to 5 consecutive days is allowed in December with manager approval.
Answer: Yes. Asha has 7 earned leave days. Policy: Earned leave of up to 5 consecutive days is allowed in December with manager approval.
```

### 7.2 Code explanation

- TOOLS maps tool names to functions. The executor only ever calls functions from this map so a planner cannot run anything else.
- The first plan calls get_leave_balance with a name. The tool raises an error because it needs an employee id.
- run catches the error and builds feedback that names the failed step and the reason. The planner receives this and writes a second plan that looks up the id first.
- Before each step the loop replaces #E1 and similar placeholders with real results. That is how E2 receives EMP-1042.
- max_replans limits the number of retries so a confused planner cannot loop forever and the function returns None if every plan fails.
- The final answer is built from the step results. In a real agent a model writes it from the goal and these results.

### 7.3 Best coding practices

- Return plans as structured output and validate them before running anything.
- Describe every tool with its name and argument and one line on what it returns.
- Use placeholders for values the planner cannot know yet instead of letting it guess them.
- Cap the number of steps and the number of replans.
- Log the plan and every step result with the same request id.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph. Its plan and execute and ReWOO and LLMCompiler tutorials show planner and executor and replanner nodes with state.
- LangChain 1.x create_agent for the tool calling agent that executes each step. The old langchain_experimental plan and execute chain is outdated.
- LlamaIndex agent workflows which can include a planning step before tool calls.
- OpenAI Agents SDK and Claude Agent SDK for tool calling agents that a planner can drive.

### 8.2 Frameworks

Most agent frameworks treat planning as a pattern you build from nodes rather than a single switch. LangGraph is the common choice when you want an explicit planner node and replanner node and a checkpoint of the plan in state.

### 8.3 Tools

Tracing tools such as LangSmith and Langfuse show each plan and each step as a tree so you can see where a run went wrong. Agent benchmarks measure whether the plan reached the goal and how many steps it took.

### 8.4 When to use each

Use ReAct style step by step tool calling for short tasks where each result decides the next action. Use plan and execute when the steps are mostly known upfront and you want fewer model calls and an auditable plan. Use parallel planning in the LLMCompiler style when many steps are independent.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gives a visible and checkable plan before any tool runs.
- Often needs fewer model calls than deciding every step separately.
- Makes failures easy to locate because each step has an id and a result.
- Allows independent steps to run in parallel.

### 9.2 Drawbacks

- A wrong plan can send the whole run in the wrong direction.
- The plan cannot react to results until a replan is triggered.
- The planner call adds upfront latency.
- Long plans go stale as soon as one step returns something unexpected.

### 9.3 Trade-offs

Planning trades flexibility for structure. Upfront plans are cheaper and easier to audit. Step by step agents adapt better to surprises. Replanning on failure gives a practical middle ground.

### 9.4 Common mistakes

- Parsing plans from free text by splitting on new lines instead of using structured output.
- Letting the planner use tool names that do not exist.
- Having no replan limit so a failing step causes an endless loop.
- Hard coding values in the plan that should come from earlier steps.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is structured plans plus validation plus a bounded replan loop. Teams log every plan and keep a set of test goals with known good plans to catch regressions when the prompt or model changes.

### 10.2 Optimization techniques

Use a strong model for planning and a cheaper model or plain code for execution. Run independent steps in parallel. Reuse a cached plan for goals that repeat often such as the same report every week.

### 10.3 Performance recommendations

Track average steps per goal and replans per goal. If replans are frequent improve the tool descriptions in the planner prompt before switching to a bigger model.

---

## 11. Real Company Usage

### 11.1 Plan and Solve prompting

Wang and colleagues published Plan and Solve prompting in 2023. Asking the model to first devise a plan and then carry it out improved zero shot reasoning over plain chain of thought on several benchmarks.

### 11.2 ReWOO

ReWOO (Xu and colleagues 2023) separated planning from tool observations using placeholders like #E1. It reported large token savings compared with ReAct with similar or better accuracy. The placeholder idea in this lesson comes from it.

### 11.3 LLMCompiler

LLMCompiler from UC Berkeley researchers (Kim and colleagues 2023) plans tool calls as a dependency graph and runs independent calls in parallel. It reported lower latency and cost than sequential ReAct style agents.

### 11.4 LangChain

LangChain published plan and execute and ReWOO and LLMCompiler implementations as LangGraph tutorials. They are a good reference for real state handling and replanning.

### 11.5 OpenAI

OpenAI's deep research feature launched in 2025 runs long multi step research with many searches. It decides what to search next based on what it has read so far and shows a summary of its steps while it works.

### 11.6 Google

Google's Gemini Deep Research shows the user a multi step research plan that the user can edit before the agent starts searching. It is a clear public example of a reviewable plan.

### 11.7 Production architecture

A typical production agentic RAG system has a planner node and an executor node and a replanner node. The plan lives in the agent state with a checkpoint. Every step result is logged and there are limits on steps and replans and total cost.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an HR leave assistant that plans its tool calls. It should answer questions that need an employee lookup and a balance check and a policy search.

### 12.2 Step-by-step implementation

1. Write three tools: find_employee and get_leave_balance and search_policy over small sample data.
2. Write the Plan model and the validator from 6.1.
3. Connect the planner from 6.2 and the executor loop from section 7 with a replan limit of two.
4. Test five goals that need one or two or three steps.
5. Make one tool fail on purpose and check that the replan fixes it.
6. Log every plan and step and count model calls per goal.

### 12.3 Production-ready approach

A production ready version keeps the plan in agent state with a checkpoint so a crashed run can resume. It enforces limits on steps and replans and cost per request and asks a human to confirm any step that changes data.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is passing the wrong value between steps. For example a name goes where an id is expected because the planner guessed instead of using a placeholder. Another is a replan loop that keeps producing the same failing plan because the error message is not sent back to the planner.

### 13.2 Debugging techniques

When a final answer is wrong look at the plan first. If the plan was wrong fix the planner prompt or tool descriptions. If the plan was right but a step result was wrong fix that tool. Replay the same plan with fixed inputs to separate planner problems from tool problems.

### 13.3 Monitoring

Monitor steps per goal and replans per goal and the share of goals that fail after all replans. A rising replan rate often means a tool changed its input format.

### 13.4 Logging

Log the goal and every plan version and each step with its input and output and error. Use one trace id for the whole run so you can read it top to bottom.

### 13.5 Security

The planner only chooses tools. The executor decides what is allowed. Keep the tool map small and check permissions on every step. Steps that send money or emails or change records should need human approval.

### 13.6 Cost optimization

Use one strong planner call and cheap execution. Run independent steps in parallel. Stop early when the answer is already found instead of running the remaining steps.

---

## 14. Summary

### 14.1 Key takeaways

- Planning breaks a goal into ordered steps before acting.
- Plans should be structured data with placeholders for results the planner cannot know yet.
- Validate the plan and replan with the error message when a step fails.

### 14.2 Important points to remember

- Plan and execute writes the plan first. ReAct decides one step at a time.
- Limit both steps and replans.
- Keep tool permissions in the executor not in the planner.
- The next lesson covers reflection where the agent checks and improves its own output.

### 14.3 Quick revision

Planning turns a goal into a structured list of tool steps with dependencies. Code validates the plan and executes it and fills in placeholders and asks for a new plan when a step fails. It is cheaper and easier to audit than deciding every step separately. The next lesson covers reflection where the agent evaluates and improves its own output.

