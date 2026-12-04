# Introduction to Multi-Agent Systems

*AI Engineer › AI Agent Development › Multi-Agent Systems Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-introduction-to-multi-agent-systems

So far every system in this course has had one agent. It reads the goal and picks tools and works in a loop until the job is finished. That works well until the job grows. Add twenty tools and a long list of rules and the same agent starts picking the wrong tool. A **multi-agent system** splits the work among several agents. Each has its own instructions and its own small set of tools. Some part of the system decides which agent works on what and how their results come together.

![A small multi-agent system. A buyer's question reaches a supervisor agent that picks who handles it. It goes to a sales agent or an export agent or a quality agent. Each has its own prompt and own tools. All three lead to one answer to the buyer](../images/aad-introduction-to-multi-agent-systems/overview.png)

*Each agent sees only its own job. One part of the system decides who works on what.*

This lesson explains what makes a system multi-agent and what you gain and pay for it. You will also meet the common shapes these systems take. A Python example then runs five questions through one big agent and through a small team of agents.

---

## 1. Understanding Multi-Agent Systems

These words appear in every lesson of this module.

- **Agent:** A model with its own instructions and tools running its own loop.
- **Multi-agent system:** Two or more agents working on one goal.
- **Specialist agent:** An agent built for one narrow kind of work.
- **Supervisor:** An agent that gives work to other agents and collects their results.
- **Handoff:** Passing a task from one agent to another.
- **Shared state:** Information that more than one agent can read or change.
- **Tool overload:** When an agent has so many tools that it starts choosing the wrong one.

> 💡 **Think of It Like This**
> 
> Think of a dhaba on the highway near Karnal. One man takes the order and cooks and writes the bill. For four tables that works fine.
> 
> Now think of a wedding for five hundred guests. A head caterer runs the day. One cook handles the tandoor and another handles sweets while a third team serves. Nobody at the tandoor needs to know the sweet recipes. Each cook has only the tools of that station.
> 
> **The dhaba man is a single agent. The head caterer is the supervisor. Each cook is a specialist agent. The order slips that pass between them are messages.**

---

## 2. A Real Story: The Tax That Lost an Order

Karnal is known across the world for its basmati rice mills. Many of them sell to traders in India and also ship to buyers in the Gulf.

### 2.1 The Setup

A rice mill in Karnal put an assistant on its sales desk. Owner Gurdeep Virk wanted one place for every question from staff and buyers. Developer Nidhi Kamboj built one agent and kept adding tools as requests came in. By the end of the year it had twelve tools and a prompt of over two thousand words.

### 2.2 What Went Wrong

A buyer in Dubai asked whether GST was charged on his order. The agent chose the tool for sales inside India and said 5 percent GST would be added. That rate applies to packed rice sold inside India. Exports are zero rated under GST so the Dubai buyer pays no GST at all. The buyer thought the price had gone up and moved his order to another mill.

Another buyer in Dubai got a price in rupees per quintal meant for local traders. Nidhi added more rules to the prompt to stop these mistakes. Each new rule made the prompt longer and caused a fresh mistake in another place. Twelve tools had started to look alike. Each kind of question had a domestic tool and an export tool with nearly the same description.

![Two rows. One agent with 12 tools and one long prompt picks the domestic price for Dubai. An agent team has a supervisor that sends it to the export agent which picks the export contract rate](../images/aad-introduction-to-multi-agent-systems/one-vs-team.png)

*The tool that caused the mistake is simply not in the export agent's list.*

### 2.3 Splitting One Agent Into a Team

Nidhi split the agent along the lines the mill already worked on.

> 💡 **Step by Step**
> 
> - She made three agents for sales and export and quality. Each got four tools.
> - Each prompt shrank to the rules that one desk needed.
> - A supervisor agent read each question and chose the right desk.
> - The chosen agent did the work and returned its result.
> - Every run was logged so she could see which agent handled what.

---

## 3. What Makes a System Multi-Agent

Calling two functions from a script does not give you a team of agents. Three things set it apart.

- **Separate instructions:** Each agent has its own prompt and its own idea of its job.
- **Separate tools:** Each agent can use only what its job needs.
- **A decision about who acts:** Something chooses which agent runs next. That can be a model or plain code.

| Term | What It Means | Example |
|---|---|---|
| Tool | A function an agent calls | Look up the rate for one contract |
| Workflow step | A fixed step in code | Always check stock before billing |
| Agent | A model that decides its own next step | Find what the buyer needs and get it |

The difference from the earlier module **Agentic Workflows and Orchestration** is who holds the plan. In a workflow your code fixes the order of steps. In an agent team the agents make some of those choices while they run.

---

## 4. What You Gain and What You Pay

A team of agents fixes some problems and creates others. Both sides should be clear before you split anything.

| You Gain | You Pay |
|---|---|
| Shorter prompts for each agent | More model calls for each question |
| Fewer look alike tools in each choice | Slower replies because agents wait for each other |
| Each part can be tested alone | Mistakes can pass from agent to agent |
| Each team can own its agent | A run is harder to follow and debug |

> **Golden Rule**
> 
> Start with one agent. Split it only when you can name the problem a split would fix.

The cost is real. Each extra agent adds at least one more model call and the supervisor adds its own. Our example below doubles the calls to fix two wrong answers. For the mill that trade was worth it because a lost export order costs far more than a few calls.

---

## 5. The Common Shapes

Most multi-agent systems follow one of three broad shapes. Later lessons in this module cover each one in detail. The planner executor design you will meet soon is a close cousin of the supervisor shape where one agent writes the plan and others carry out its steps.

![Three shapes. Supervisor has a lead with two agents under it. Peers has two agents that talk both ways. Hierarchy has a lead then a sub lead then an agent](../images/aad-introduction-to-multi-agent-systems/shapes.png)

*The shape decides who gives work to whom.*

- **Supervisor:** One agent gives out all the work. It is the easiest shape to reason about.
- **Peer to peer:** Agents pass work directly to each other with nobody in charge.
- **Hierarchical:** Supervisors sit under other supervisors for very large systems.

You do not have to build these shapes by hand every time. Popular frameworks such as LangGraph and CrewAI and the OpenAI Agents SDK give ready parts for them. In this module we write small versions in plain Python first so that you can see exactly what each framework hides.

---

## 6. Compare One Agent and a Team in Python

This example gives five questions to one agent with twelve tools. It then gives them to a team where a supervisor chooses among three agents with four tools each. The tool choice and the routing are scripted stand ins for an LLM so the run needs no API key.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
import re

STOP = {"a", "an", "the", "for", "of", "to", "in", "is", "what", "are", "which", "on", "at", "we", "our", "do", "needed", "this", "or", "such", "as", "per"}

TOOLS = {
    "domestic_price": ("sales", "price of rice for a buyer or trader"),
    "domestic_tax": ("sales", "GST on a sale inside India"),
    "domestic_papers": ("sales", "e way bill papers for a truck"),
    "stock_level": ("sales", "bags of rice in the godown"),
    "export_price": ("export", "contract rate in dollars for an overseas shipment"),
    "export_tax": ("export", "duty and GST on a shipment leaving India"),
    "export_papers": ("export", "papers for a shipment such as certificate of origin"),
    "vessel_dates": ("export", "next sailing date from Mundra port"),
    "quality_limits": ("quality", "moisture and grain length limits for a rice variety"),
    "lab_booking": ("quality", "book a lab test for a lot"),
    "lot_report": ("quality", "lab report of a lot number"),
    "complaint_log": ("quality", "record a complaint about a lot"),
}

QUESTIONS = [
    ("What is the price of 1121 basmati for a buyer in Dubai?", "export_price"),
    ("Is GST charged on a sale to a buyer in Dubai?", "export_tax"),
    ("Which papers are needed for a shipment to Dubai?", "export_papers"),
    ("What is the moisture limit for 1121 rice?", "quality_limits"),
    ("What is the price of rice for a trader in Panipat?", "domestic_price"),
]


def words(text):
    return {w for w in re.findall(r"[a-z0-9]+", text.lower()) if w not in STOP}


def llm_pick_tool(question, tool_names):
    return max(tool_names, key=lambda t: len(words(question) & words(TOOLS[t][1])))


def llm_route(question):
    q = question.lower()
    if "dubai" in q:
        return "export"
    if "moisture" in q or "lab" in q:
        return "quality"
    return "sales"


def single_agent(question):
    return llm_pick_tool(question, list(TOOLS)), 1


def agent_team(question):
    team = llm_route(question)
    own_tools = [t for t, (owner, _) in TOOLS.items() if owner == team]
    return llm_pick_tool(question, own_tools), 2, team


single_right, team_right, single_calls, team_calls = 0, 0, 0, 0
for question, want in QUESTIONS:
    tool, calls = single_agent(question)
    single_right += tool == want
    single_calls += calls
    print(f"Q: {question}")
    print(f"  single agent  {tool:<16} {'right' if tool == want else 'WRONG'}")
    tool, calls, team = agent_team(question)
    team_right += tool == want
    team_calls += calls
    print(f"  agent team    {team} agent -> {tool:<16} {'right' if tool == want else 'WRONG'}")
    print()

size = len(TOOLS) // 3
print(f"{'setup':<14} {'right':<7} {'model calls':<13} tools seen in one choice")
print(f"{'single agent':<14} {single_right}/{len(QUESTIONS):<5} {single_calls:<13} {len(TOOLS)}")
print(f"{'agent team':<14} {team_right}/{len(QUESTIONS):<5} {team_calls:<13} {size}")
```

### 6.2 What You Will See

Save the file as rice_team.py and run `python rice_team.py`.

```text
Q: What is the price of 1121 basmati for a buyer in Dubai?
  single agent  domestic_price   WRONG
  agent team    export agent -> export_price     right

Q: Is GST charged on a sale to a buyer in Dubai?
  single agent  domestic_tax     WRONG
  agent team    export agent -> export_tax       right

Q: Which papers are needed for a shipment to Dubai?
  single agent  export_papers    right
  agent team    export agent -> export_papers    right

Q: What is the moisture limit for 1121 rice?
  single agent  quality_limits   right
  agent team    quality agent -> quality_limits   right

Q: What is the price of rice for a trader in Panipat?
  single agent  domestic_price   right
  agent team    sales agent -> domestic_price   right

setup          right   model calls   tools seen in one choice
single agent   3/5     5             12
agent team     5/5     10            4
```

### 6.3 How the Code Works

1. **TOOLS.** Twelve tools with the desk that owns each one and a short description.
2. **llm_pick_tool.** The stand in for a model choosing a tool. It takes the description sharing the most words with the question.
3. **llm_route.** The stand in for the supervisor. It picks a desk from the question.
4. **single_agent.** One choice across all twelve tools.
5. **agent_team.** One choice of desk and then one choice among that desk's four tools.

Look at the question about GST. The domestic tax tool shares two words with it and the export tax tool shares one. So the single agent picks wrong. The export agent never sees the domestic tool and gets it right. Now look at the last table. The team was right twice more and used double the model calls.

### 6.4 Try These Changes Yourself

1. Add a question about a buyer in Oman and see what the supervisor does with it.
2. Rewrite the domestic tax description so that the single agent gets the GST question right.
3. Count how many calls the team would use if the supervisor also checked each result.

---

## 7. Common Mistakes

Most mistakes come from adding agents before they are needed.

### 7.1 Mistakes Teams Make

- Splitting into many agents because the idea sounds advanced.
- Giving every agent every tool so that nothing is really split.
- Making agents for jobs that are plain function calls.
- Ignoring the extra cost and delay of each added agent.
- Leaving no log of which agent did what.
- Fixing wrong tool choices with ever longer prompts.

> **Golden Rule**
> 
> Give each agent only the tools its job needs. An agent with every tool is one big agent with extra steps.

---

## 8. Interview Questions

These questions check whether you understand the idea and its cost.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a multi-agent system? | Two or more agents with their own prompts and tools working on one goal. |
| What problem does it mainly solve? | One agent with too many tools and too many rules. |
| How is it different from a workflow? | A workflow fixes the steps in code. Agents choose some steps while they run. |
| What does it cost? | More model calls and more delay and harder debugging. |
| What are the common shapes? | Supervisor and peer to peer and hierarchical. |
| Where should you start? | With one agent and split only for a named reason. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Multi-agent systems split one goal among agents with their own prompts and tools.
- It helps most when one agent has too many look alike tools.
- Something must decide which agent acts next.
- Every added agent costs calls and time and clarity.
- Supervisor and peer to peer and hierarchical are the common shapes.

### 9.2 What Comes Next

Splitting is not always the right call. The next lesson **When to Use Multiple Agents** gives clear tests for deciding.

