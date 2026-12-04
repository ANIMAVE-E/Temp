# Planning Prompts

*AI Engineer › Prompting & APIs › Agent Prompting* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/planning-prompts

This lesson starts a new module called Agent Prompting. Here prompting techniques are applied to AI agents that work through multi-step tasks with tools. It begins with planning prompts. They take plan and solve prompting from Module 3 and apply it to agents that take real actions.

![A complex agent task given directly compared with a planning prompt producing an explicit task plan resulting in the agent executing each planned step in order](../images/planning-prompts/1785884142272-272261662.png)

*This is exactly what a planning prompt does for an agent: producing an explicit plan before any execution begins rather than improvising step by step.*

---

## 1. Introduction

### 1.1 What is it?

A planning prompt asks an agent to write an explicit ordered plan for a goal before it executes any step. The plan names each action and the tool it needs. It also says which earlier steps each action depends on.

An agent here means an LLM running in a loop. It can call tools such as web search or a database query and then decide what to do next from the results. A planning prompt adds one thinking stage before that loop starts.

### 1.2 Why does it exist?

A purely reactive agent decides only the next step each time. It can easily lose sight of the whole goal. It may forget a step or call the same search three times or do steps in the wrong order. Writing the plan first forces the model to look at the whole task once. It also gives your code and your users something concrete to inspect before anything happens.

### 1.3 Why should you learn it?

Planning is one of the core agent patterns. Research agents and coding agents and support automation all use some form of it. A plan is also the cheapest place to catch mistakes. Rejecting a bad plan costs one model call while undoing a wrong refund or a deleted file costs far more.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A project manager who writes out a full project plan before starting work catches missing steps and dependencies that someone improvising task by task would likely miss. Planning prompts have an agent work the same disciplined way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A travel booking agent was asked to "book the cheapest Delhi to Bengaluru flight next Friday and add it to my calendar". Working step by step it sometimes added the calendar event before the booking succeeded and once booked without checking the fare across airlines. A planning prompt made it write search then compare then confirm with the user then book then add to calendar. The team showed that plan to the user for one tap approval before any payment step.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Plan and solve prompting in Module 3 asked a model to plan its reasoning before answering a question. Agent planning prompts go further. Each step can trigger a real tool call with real side effects so the plan must use real tool names and respect order and be checkable by code.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Planning prompt | A prompt asking an agent to produce an explicit plan before acting |
| Task plan | An ordered list of steps an agent intends to execute toward a goal |
| Dependency | A step that needs the output of an earlier step before it can run |
| Plan and execute | An agent design where one call writes the plan and later calls or code carry out each step |
| Replanning | Updating the remaining plan when a step fails or returns something unexpected |
| Plan approval | A review step human or automated confirming a plan before execution |

### 3.2 Fundamental principles

A reactive agent decides the next step only as it goes. A planning prompt produces a full plan before any execution begins. The two ideas combine well in practice. Plan first for structure and then let the agent adjust as results arrive.

![A reactive agent deciding the next step only as it goes compared with a planning prompt producing a full plan before any execution begins](../images/planning-prompts/1785884145115-354052276.png)

*This comparison shows exactly what a planning prompt adds: forethought and structure before an agent starts taking real actions.*

### 3.3 Important components

- The overall goal clearly stated to the agent.
- The list of available tools with a one line description of each.
- An explicit instruction not to act yet and to return a plan first.
- A structured plan format such as JSON with step ids and tools and dependencies.
- A code check that rejects plans using unknown tools or impossible ordering.
- A plan approval step either automated or reviewed by a human before risky execution.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Give the agent the overall goal.
> - Ask it to produce a numbered plan first.
> - Review or auto-approve the plan.
> - The agent executes each step tracking progress against the plan.

### 4.2 Internal processing

In a plan and execute agent the planning call and the execution calls are separate. The planner sees the goal and the tool list and produces the plan. An executor then runs each step. The executor can be plain code calling tools or a smaller model handling one step at a time. After each step the results are stored so later steps can use them.

Good systems also allow replanning. If a step fails or returns something surprising the remaining steps and the results so far go back to the planner which updates the rest of the plan. The ReWOO paper by Xu and others (2023) showed a related idea. Planning all tool calls up front with placeholders for their results can cut token use compared with a step by step ReAct loop.

![Giving the agent the overall goal asking for a numbered plan first reviewing or auto-approving the plan agent executing each step tracking progress](../images/planning-prompts/1785884147137-59223183.png)

*This flow is exactly the disciplined process behind an agent that plans before acting rather than improvising each step reactively.*

### 4.3 Data flow

Data flows from the goal and tool list into the planner. The plan comes back as structured text and is parsed and checked. Approved steps go to the executor one at a time and each result is saved under its step id. The final step's output goes to the user.

Planning prompts help most for tasks that need several tool calls. They also help when the order of operations matters and when a human should review the plan before execution.

![Where planning prompts help most including tasks with multiple tool calls needed tasks where order of operations matters and tasks benefiting from human review before execution](../images/planning-prompts/1785884149632-960856632.png)

*Recognizing these situations is exactly what tells you when an explicit upfront plan is worth the extra step for an agent.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An agent given a complex multi-step goal uses a planning prompt to produce an explicit ordered task plan. The plan gets reviewed or auto-approved before execution and the agent executes it step by step tracking progress.

![An agent given a complex multi-step goal planning prompt producing an explicit ordered task plan plan reviewed or auto-approved before execution agent executing step by step tracking progress](../images/planning-prompts/1785884151712-29849290.png)

*This end-to-end view is exactly how planning prompts fit into a real agent architecture handling genuinely complex multi-step goals.*

### 5.2 Component interaction

- The next lesson covers reflection prompts where an agent reviews its own progress mid task.
- This connects directly to plan and solve prompting in Module 3 which is the general technique this lesson applies to agents.
- It also connects to ReAct in Module 3. A plan can guide the sequence of reasoning and action steps in a ReAct loop.
- Tool selection prompts later in this module decide which tool fits each step in more detail.

### 5.3 Scalability considerations

A planning step adds one extra model call upfront a small cost relative to the reliability improvement it provides on genuinely complex multi-tool tasks.

### 5.4 Where it fits in production

Production agent systems handling complex multi-tool goals commonly start with a planning step especially where human review before execution adds real safety value.

---

## 6. Examples

### 6.1 Beginner example

Ask an agent to plan a small research task before doing anything. The prompt says clearly not to start work yet.

```python
goal = "Find the three most asked Python interview topics and write a short study note."

prompt = (
    f"Goal: {goal}\n\n"
    "Do not start working yet.\n"
    "First write a numbered plan of 3 to 6 steps.\n"
    "Each step should be one concrete action."
)
print(prompt)
```

```text
Goal: Find the three most asked Python interview topics and write a short study note.

Do not start working yet.
First write a numbered plan of 3 to 6 steps.
Each step should be one concrete action.
```

A typical reply would be a plan like search then read the top results then extract the topics then write the note.

### 6.2 Intermediate example

Plans written as plain numbered text still need parsing before code can track them. The snippet below turns a model's numbered plan into a list of step dictionaries.

```python
import re

model_plan = """1. Search the web for popular Python interview questions (tool: web_search)
2. Open the top three result pages (tool: read_page)
3. Count which topics appear most often (tool: none)
4. Write a short study note on the top three topics (tool: none)"""

pattern = re.compile(r"^(\d+)\.\s+(.*?)\s+\(tool:\s*(\w+)\)$")
steps = []
for line in model_plan.splitlines():
    match = pattern.match(line.strip())
    if match:
        number, action, tool = match.groups()
        steps.append({"step": int(number), "action": action, "tool": None if tool == "none" else tool})

for s in steps:
    print(s)
```

```text
{'step': 1, 'action': 'Search the web for popular Python interview questions', 'tool': 'web_search'}
{'step': 2, 'action': 'Open the top three result pages', 'tool': 'read_page'}
{'step': 3, 'action': 'Count which topics appear most often', 'tool': None}
{'step': 4, 'action': 'Write a short study note on the top three topics', 'tool': None}
```

Regex parsing breaks as soon as the model changes its wording slightly. That is why the full implementation below asks for JSON and validates it with Pydantic.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A customer service automation agent produces an explicit plan for handling a complex refund request presenting it for human approval before executing any account-affecting actions.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small plan and execute setup. The prompt asks for a JSON plan. Pydantic parses it and check_plan rejects unknown tools and bad ordering. The executor then runs each step with fake tools so the file runs without an API key.

```python
from pydantic import BaseModel, Field


class Step(BaseModel):
    id: int
    action: str
    tool: str | None = None
    depends_on: list[int] = Field(default_factory=list)


class Plan(BaseModel):
    steps: list[Step]


TOOLS = {
    "web_search": "Search the web. Input: a query. Output: a list of URLs.",
    "read_page": "Read one web page. Input: a URL. Output: page text.",
    "summarize": "Summarise text. Input: text. Output: a short summary.",
}


def build_planning_prompt(goal, tools):
    tool_lines = "\n".join(f"- {name}: {desc}" for name, desc in tools.items())
    return (
        f"Goal: {goal}\n\n"
        f"Available tools:\n{tool_lines}\n\n"
        "Do not call any tool yet. First return only a JSON plan shaped like this:\n"
        '{"steps": [{"id": 1, "action": "...", "tool": "web_search", "depends_on": []}]}\n'
        "Rules: use only the tools listed, use null when a step needs no tool, "
        "and list in depends_on the ids of earlier steps whose output this step needs."
    )


def check_plan(plan, tools):
    problems = []
    seen = set()
    for step in plan.steps:
        if step.tool is not None and step.tool not in tools:
            problems.append(f"step {step.id} uses unknown tool {step.tool}")
        for dep in step.depends_on:
            if dep not in seen:
                problems.append(f"step {step.id} depends on step {dep} which has not run yet")
        seen.add(step.id)
    return problems


FAKE_TOOLS = {
    "web_search": lambda inputs: "3 price pages found",
    "read_page": lambda inputs: f"page text from ({inputs[0]})",
    "summarize": lambda inputs: f"summary of ({inputs[0]})",
}


def execute(plan):
    results = {}
    for n, step in enumerate(plan.steps, start=1):
        inputs = [results[d] for d in step.depends_on]
        results[step.id] = FAKE_TOOLS[step.tool](inputs) if step.tool else "done by the model"
        print(f"[{n}/{len(plan.steps)}] step {step.id} {step.tool}: {results[step.id]}")
    return results


if __name__ == "__main__":
    print(build_planning_prompt("Compare the prices of three budget phones and summarise the differences.", TOOLS))

    good = Plan.model_validate_json("""{"steps": [
      {"id": 1, "action": "Search for current prices of three budget phones", "tool": "web_search"},
      {"id": 2, "action": "Read the top result for each phone", "tool": "read_page", "depends_on": [1]},
      {"id": 3, "action": "Summarise the price differences", "tool": "summarize", "depends_on": [2]}
    ]}""")
    bad = Plan.model_validate_json("""{"steps": [
      {"id": 1, "action": "Summarise the prices", "tool": "summarize", "depends_on": [2]},
      {"id": 2, "action": "Email the summary to the team", "tool": "send_email"}
    ]}""")

    print("\ngood plan problems:", check_plan(good, TOOLS))
    print("bad plan problems:", check_plan(bad, TOOLS))
    print()
    execute(good)
```

Running it prints:

```text
Goal: Compare the prices of three budget phones and summarise the differences.

Available tools:
- web_search: Search the web. Input: a query. Output: a list of URLs.
- read_page: Read one web page. Input: a URL. Output: page text.
- summarize: Summarise text. Input: text. Output: a short summary.

Do not call any tool yet. First return only a JSON plan shaped like this:
{"steps": [{"id": 1, "action": "...", "tool": "web_search", "depends_on": []}]}
Rules: use only the tools listed, use null when a step needs no tool, and list in depends_on the ids of earlier steps whose output this step needs.

good plan problems: []
bad plan problems: ['step 1 depends on step 2 which has not run yet', 'step 2 uses unknown tool send_email']

[1/3] step 1 web_search: 3 price pages found
[2/3] step 2 read_page: page text from (3 price pages found)
[3/3] step 3 summarize: summary of (page text from (3 price pages found))
```

### 7.2 Code explanation

- build_planning_prompt lists each tool with a short description and asks for a JSON plan before any tool call.
- Step and Plan are Pydantic models. model_validate_json turns the model's reply into typed objects or raises an error if the shape is wrong.
- check_plan catches two common planning errors. One is a tool the agent does not have such as send_email. The other is a step that depends on a step that runs later.
- execute runs the steps in order and passes the results of each dependency as inputs so step 3 sees the output of step 2.
- In a real agent the plan JSON would come from the model and FAKE_TOOLS would be real functions.

### 7.3 Best coding practices

- Always list the agent's available tools in the planning prompt so the plan stays grounded in real capabilities.
- Ask for a structured plan and validate it before running anything.
- Store each step's result under its id so later steps and logs can refer to it.
- Cap the number of steps and send failures back for replanning instead of retrying blindly.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph has a published plan and execute tutorial that builds a planner node and an executor node and a replan step as a graph.
- CrewAI has a planning option that creates a step by step plan for the crew before tasks run.
- Pydantic is the usual way to define and validate the plan schema in Python.

### 8.2 Frameworks

Most agent frameworks support this pattern either with a ready made planner or by letting you build the planner and executor as separate steps. The OpenAI Agents SDK and LangGraph and Microsoft's AutoGen can all express it.

### 8.3 Tools

Agent evaluation tools covered later in this module help measure whether planning genuinely improves task completion rates.

### 8.4 When to use each

Use planning prompts for genuinely complex multi-tool agent tasks. A simple single-tool task may not need an explicit planning step.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- An explicit plan reduces the risk of missing a necessary step on a complex agent task.
- A plan reviewable before execution adds a valuable safety checkpoint for higher-stakes actions.

### 9.2 Drawbacks

- The extra planning step adds latency and cost compared to a purely reactive approach.
- A flawed initial plan can still lead an agent astray even if every planned step gets executed.

### 9.3 Trade-offs

Planning prompts trade some added latency for meaningfully better completeness and reviewability on complex agent tasks.

### 9.4 Common mistakes

- Applying planning to trivially simple single-step tasks where it adds unnecessary overhead.
- Not tracking execution progress against the original plan losing the benefit of having made one.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses planning prompts for genuinely complex multi-tool agent tasks especially those with real-world consequences.

### 10.2 Optimization techniques

Request a plan in a structured parseable format making it straightforward to track progress and verify completion programmatically.

### 10.3 Performance recommendations

Add a human review step for plans involving high-stakes or irreversible actions before allowing execution to proceed.

---

## 11. Real Company Usage

### 11.1 Google

Gemini Deep Research shows the user a multi-step research plan before it starts browsing. The user can edit the plan or approve it as it is.

### 11.2 Anthropic

Claude Code has a plan mode in which it explores the code and proposes a plan without editing files. It also keeps a visible to-do list while it works through a multi-step coding task.

### 11.3 Microsoft

Microsoft Research's Magentic-One system uses an Orchestrator agent that creates a plan and tracks progress in a ledger. It then assigns steps to specialist agents and revises the plan when progress stalls.

### 11.4 LangChain

LangChain publishes a plan and execute agent tutorial for LangGraph based on the Plan and Solve paper and BabyAGI style task lists.

### 11.5 Research

The Plan and Solve paper (Wang and others 2023) and ReWOO (Xu and others 2023) both showed that separating planning from execution improves results on multi-step tasks.

### 11.6 Production architecture

A typical production agent architecture includes an explicit planning step and a code check on the plan. It adds human review for high stakes plans before execution and a replanning path for failed steps.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small agent planning tool that produces a numbered plan for a complex goal given a list of available tools.

### 12.2 Step-by-step implementation

1. Define a complex goal and a list of available tools.
2. Build a planning prompt requesting a numbered plan.
3. Simulate a generated plan.
4. Write logic to track execution progress against the plan.

### 12.3 Production-ready approach

A production-ready approach requests structured parseable plans adds human review for high-stakes actions and tracks execution progress against the original plan.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an agent deviating from its own plan mid execution without any tracking or explanation. Another is a plan that names a tool that does not exist which then fails at run time. A third is a stale plan. A step fails and the agent keeps executing the old steps that no longer make sense.

### 13.2 Debugging techniques

When an agent seems to drift from its plan log both the original plan and the actual execution trail to see exactly where they diverged.

### 13.3 Monitoring

Monitor how often agents actually follow their own generated plans completely since a low rate signals a planning or execution reliability problem.

### 13.4 Logging

Log the full generated plan alongside every execution step making deviations easy to detect and review.

### 13.5 Security

Require explicit approval for any plan involving high-stakes or irreversible actions before allowing execution to proceed.

### 13.6 Cost optimization

A well-designed plan can reduce wasted redundant tool calls often offsetting the extra cost of the planning step itself.

---

## 14. Summary

### 14.1 Key takeaways

- Planning prompts ask an agent to produce an explicit plan before beginning to act.
- They reduce the risk of missing steps and add a valuable review checkpoint for complex tasks.
- They work best for genuinely complex multi-tool goals rather than simple single-step tasks.

### 14.2 Important points to remember

- List available tools in the planning prompt to keep the plan grounded.
- Track execution progress against the original plan.
- The next lesson covers reflection prompts having an agent review its own progress mid-task.

### 14.3 Quick revision

Planning prompts ask an agent to produce an explicit plan before acting reducing missed steps and adding a valuable review checkpoint for complex multi-tool tasks. The next lesson covers reflection prompts having an agent review its own progress mid-task.

