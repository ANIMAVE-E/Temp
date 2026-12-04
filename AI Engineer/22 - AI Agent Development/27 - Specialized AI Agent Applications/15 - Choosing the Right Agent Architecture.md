# Choosing the Right Agent Architecture

*AI Engineer › AI Agent Development › Specialized AI Agent Applications* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-choosing-the-right-agent-architecture

This module looked at many kinds of agents. They covered research and support and data and code and DevOps and security and office work and voice and personal assistants. Each one used a different shape. Some were a fixed workflow with one smart step and some were a free agent with tools. **Choosing the right agent architecture** means picking the simplest design that solves the problem. Start from plain code and move up only when the task needs it. A single model call suits free text with one answer. A workflow with an agent step suits known steps with fuzzy input. A single agent with tools suits open ended tasks. Several agents suit tasks with truly separate skills. Then add guards that match the risk.

![The ladder of designs runs from plain code to one model call to a workflow with an agent step to one agent with tools to several agents](../images/aad-choosing-the-right-agent-architecture/overview.png)

*Climb only as high as the task needs.*

This lesson gives a set of questions for picking a design and shows how risk shapes the guards. A Python example then chooses designs for six farm business tasks. The lesson ends with a one page summary of the whole module.

---

## 1. Understanding Architecture Choices

These words describe the main design options.

- **Architecture:** The overall shape of how code and models and tools fit together.
- **Single model call:** One prompt and one answer with no loop.
- **Workflow with an agent step:** Fixed steps where one or two use a model.
- **Single agent with tools:** One model that loops and picks tools.
- **Several agents:** Separate agents with their own roles and context.
- **Guards:** Limits and checks matched to risk.

> 💡 **Think of It Like This**
> 
> Think of choosing transport for jobs around Suryapet. A letter to the next street goes by hand. Any parcel to the town goes by bicycle. A load of cotton to Hyderabad goes by truck.
> 
> Nobody hires a truck for a letter. A convoy is used only when one truck truly cannot carry the load.
> 
> **Walking is plain code. Cycling is one model call. A truck is an agent with tools. Only a convoy means several agents.**

---

## 2. A Real Story: Trucks for Letters

Suryapet is a district town in Telangana on the highway between Hyderabad and Vijayawada. Farmers around it grow paddy and cotton.

### 2.1 The Setup

A farmer producer company in Suryapet wanted AI help for many jobs. These included crop tips and forms and support chats and market reports and bill payments and milk totals. Chief executive Venkat Reddy asked for one system to do it all. Developer Lavanya Goud built a large design where every request passed through a planner agent and several worker agents.

### 2.2 What Went Wrong

Simple jobs such as adding up daily milk collection went through four agents and many model calls. Answers were slow and model bills were high. When a bill was paid wrongly nobody could tell which agent had decided.

After a month the project was paused and staff went back to spreadsheets.

![One big multi agent design was used for all tasks. Simple jobs passed through many agents. It was slow and costly and hard to debug. The project was paused after a month](../images/aad-choosing-the-right-agent-architecture/bigdesign.png)

*One heavy design for every job.*

### 2.3 A Design per Task

Lavanya chose a design for each task.

> 💡 **Step by Step**
> 
> - Milk totals became plain code with no model.
> - Rewriting crop tips became one model call.
> - Form routing and bill payment became workflows with one agent step.
> - Support chats got one agent with tools and limits.
> - Market reports got several agents for separate research parts.
> - Bill payment kept money rules in code with a person approving.

---

## 3. Five Questions

Five questions point to the right design.

![The design choice depends on whether the input is free text and whether the steps are known and whether tools are needed and what risk the actions carry](../images/aad-choosing-the-right-agent-architecture/questions.png)

*Answer these before writing any prompt.*

| Question | If Yes | If No |
|---|---|---|
| Is the input free text? | A model may help | Plain code |
| Are the steps known? | Workflow with an agent step | An agent that plans |
| Are tools needed? | Agent with tools | Single model call |
| Are there truly separate skills? | Several agents | One agent |
| Are actions risky? | Rules in code and approvals | Lighter guards |

> **Golden Rule**
> 
> Pick the simplest design that solves the task. Every extra agent adds cost and delay and another place for things to go wrong.

### 3.1 Prove the Need Before You Climb

This advice is not only a matter of taste. Anthropic's public guide on building effective agents makes the same point. It separates workflows where code fixes the path from agents where the model picks its own steps. It advises starting with the simplest option and adding agent freedom only when it clearly improves results. Anthropic also reported that its multi agent research system used many times more tokens than a normal chat. That extra spend paid off only for broad research questions.

So treat each step up the ladder as a claim that needs evidence. Collect twenty to fifty real tasks with known good answers. Run the simpler design on them and record quality and cost and time per task. Move up one rung only if the simpler design keeps failing on cases that matter. Then run the same set again to confirm the gain is real.

| Measure | What to Record | Why It Matters |
|---|---|---|
| Quality | Share of tasks solved correctly | Shows whether a bigger design actually helps |
| Cost | Tokens and model calls per task | Several agents can multiply the bill |
| Time | Seconds from request to answer | Loops and handoffs add delay |
| Traceability | Can you see which step decided | Needed to debug wrong actions |

---

## 4. Matching Guards to Risk

Risk decides the guards whatever the design.

| Risk | Examples | Guards |
|---|---|---|
| Low | Rewriting text and reports | Logging and spot checks |
| Medium | Support replies and form routing | Action limits and handoff |
| High | Payments and deleting data and hiring | Rules in code and a person approves |

---

## 5. Applications and Their Usual Shapes

The applications in this module tend to fit these shapes.

| Application | Usual Shape |
|---|---|
| Research and deep research | Agent with search tools or several agents |
| Customer support | Agent with order tools and limits |
| Data and database assistants | Agent with a sandbox or read only link |
| Development and code review | Agent with tests and review |
| DevOps and security | Rules first with an agent to explain |
| Business process and workflows | Fixed workflow with agent steps |
| Documents | Extraction step plus validation code |
| Voice interviews and personal assistants | Agent with a fixed script or draft only actions |

---

## 6. Choosing Designs in Python

This example lists six tasks at the same company. Each has flags for free text and known steps and tools and separate parts and risk. A big design that sends every task through several agents is costed first. Then a chooser picks a design per task with reasons and guards and adds up the cost.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The cost units are rough relative numbers.

```python
TASKS = [
    {"name": "Rewrite crop tips simply", "steps_known": True, "fuzzy_input": True,
     "needs_tools": False, "parts": 1, "risk": "low"},
    {"name": "Route warehouse forms", "steps_known": True, "fuzzy_input": True,
     "needs_tools": True, "parts": 1, "risk": "medium"},
    {"name": "Resolve farmer support chats", "steps_known": False, "fuzzy_input": True,
     "needs_tools": True, "parts": 1, "risk": "medium"},
    {"name": "Write a market report", "steps_known": False, "fuzzy_input": True,
     "needs_tools": True, "parts": 3, "risk": "low"},
    {"name": "Pay supplier bills", "steps_known": True, "fuzzy_input": True,
     "needs_tools": True, "parts": 1, "risk": "high"},
    {"name": "Total daily milk collection", "steps_known": True, "fuzzy_input": False,
     "needs_tools": False, "parts": 1, "risk": "low"},
]

COST = {"plain code": 0, "single model call": 1, "workflow with an agent step": 2,
        "single agent with tools": 4, "several agents": 9}


def choose(t):
    reasons = []
    if not t["fuzzy_input"]:
        arch = "plain code"
        reasons.append("no free text so rules are enough")
    elif not t["needs_tools"]:
        arch = "single model call"
        reasons.append("one answer from text")
    elif t["steps_known"]:
        arch = "workflow with an agent step"
        reasons.append("steps are known so keep them fixed")
    elif t["parts"] > 1:
        arch = "several agents"
        reasons.append(f"{t['parts']} separate skills that each need their own context")
    else:
        arch = "single agent with tools"
        reasons.append("open ended with tools")
    guards = []
    if t["risk"] == "high":
        guards.append("rules in code and a person approves")
    elif t["risk"] == "medium":
        guards.append("action limits and handoff")
    return arch, reasons, guards


def main():
    print("Big design for everything: several agents on all 6 tasks")
    print(f"  cost units {COST['several agents'] * len(TASKS)}")
    print()
    print("Choosing per task")
    total = 0
    for t in TASKS:
        arch, reasons, guards = choose(t)
        total += COST[arch]
        print(f"  {t['name']:<30} -> {arch}")
        print(f"     why: {'; '.join(reasons)}")
        if guards:
            print(f"     guards: {'; '.join(guards)}")
    print(f"  cost units {total}")


main()
```

### 6.2 What You Will See

Save the file as choose_architecture.py and run `python choose_architecture.py`.

```text
Big design for everything: several agents on all 6 tasks
  cost units 54

Choosing per task
  Rewrite crop tips simply       -> single model call
     why: one answer from text
  Route warehouse forms          -> workflow with an agent step
     why: steps are known so keep them fixed
     guards: action limits and handoff
  Resolve farmer support chats   -> single agent with tools
     why: open ended with tools
     guards: action limits and handoff
  Write a market report          -> several agents
     why: 3 separate skills that each need their own context
  Pay supplier bills             -> workflow with an agent step
     why: steps are known so keep them fixed
     guards: rules in code and a person approves
  Total daily milk collection    -> plain code
     why: no free text so rules are enough
  cost units 18
```

### 6.3 How the Code Works

1. **TASKS.** Six jobs with flags that describe them.
2. **COST.** Rough cost units for each design.
3. **choose.** Walks up the ladder and stops at the first design that fits.
4. **guards.** Added from the risk level.
5. **main.** Prints the big design cost and the chosen design per task.

Look at the totals. The big design cost 54 units. Choosing per task cost 18. Milk totals needed no model at all. Only the market report used several agents. Bill payment kept its rules in code with a person approving.

### 6.4 Try These Changes Yourself

1. Mark support chats as high risk and see the guards change.
2. Add a task for translating notices and choose its design.
3. Change the market report to one part and compare the cost.

---

## 7. Common Mistakes

These mistakes come from picking a design before understanding the task.

### 7.1 Mistakes Teams Make

- One big design for every job.
- Several agents where one would work.
- A free agent where steps are known.
- A model for tasks plain code can handle.
- The same guards for low and high risk.
- No way to see which part made a decision.

> **Golden Rule**
> 
> Write each task down with its input and steps and risk before choosing a design. The right shape usually becomes obvious once the task is clear.

---

## 8. Interview Questions

These questions check whether you can choose an agent architecture.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Where should design choice start? | With the simplest option such as plain code. |
| When is a workflow with an agent step right? | Steps are known and input is fuzzy. |
| When are several agents worth it? | When there are truly separate skills. |
| What decides the guards? | The risk level of its actions. |
| Why avoid one big design? | It adds cost and delay and is hard to debug. |
| Where do money rules go? | In code with a person approving. |

---

## 9. Quick Revision

Here is the lesson and the module in brief.

### 9.1 Points to Remember From This Lesson

- Start with the simplest design.
- Use workflows when steps are known.
- Give open tasks an agent with tools.
- Use several agents only for separate skills.
- Match guards to risk.

### 9.2 Specialized AI Agent Applications on One Page

| Lesson | Key Idea |
|---|---|
| Research Agents | Search many sources and cite every fact |
| Deep Research Agents | Outline and budget and gap checks for long reports |
| Customer Support Agents | Real order data and action limits and handoff |
| Data Analysis Agents | Profile and clean before analysing |
| Database Assistant Agents | Read only login with one SELECT and limits |
| Software Development Agents | Tests first and a branch and human review |
| Code Review Agents | Changed lines only and worst findings first |
| DevOps Automation Agents | Runbooks and dry runs and checks after action |
| Security Analysis Agents | Rules find and the agent explains and logs are data |
| Business Process Automation Agents | The agent reads and rules in code decide |
| Document Processing Agents | Extract to a schema and validate against records |
| Workflow Automation Agents | Fixed steps with one smart step |
| Voice Interview Agents | Same questions and patient listening and rubrics |
| Personal Productivity Agents | Draft and suggest while the owner sends |
| Choosing the Right Agent Architecture | The simplest design that fits plus guards by risk |

### 9.3 What Comes Next

Next comes **Advanced Agent Design Patterns**. It starts with **Router Pattern** where one step sends each request to the right handler.

