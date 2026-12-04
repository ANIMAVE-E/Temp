# When Multi-Agent Architecture Becomes Overengineering

*AI Engineer › AI Agent Development › Advanced Multi-Agent Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-when-multi-agent-architecture-becomes-overengineering

Every lesson in this module added a way to make a team of agents more capable. Each of those also adds calls and delay and code and places for bugs to hide. A design can reach the point where agents exist because adding them felt like progress and not because they decide anything. **When multi-agent architecture becomes overengineering** the team costs more and runs slower and is harder to debug than a simpler design that answers just as well. This lesson shows how to spot that point from your traces and how to simplify without losing quality.

![For each agent in the design ask whether it makes real choices. If yes keep it as an agent. If no make it a function or a workflow step](../images/aad-when-multi-agent-architecture-becomes-overengineering/overview.png)

*One question decides whether an agent earns its place.*

This lesson lists the signs of overengineering and a method for simplifying. It also recalls when more agents are the right answer. A Python example then reviews a seven agent trip planner using its own traces.

---

## 1. Understanding Overengineering

These words describe a design that is more complex than its job.

- **Overengineering:** Building more parts than the job needs.
- **Decision point:** A step where the right action depends on the input.
- **Fixed path:** A route through agents that almost every request follows.
- **Coordination overhead:** The calls and code spent on moving work between agents.
- **Rubber stamp agent:** An agent that approves everything it is shown.
- **Collapse test:** Replacing an agent with a function and checking that results hold.

> 💡 **Think of It Like This**
> 
> Think of a small guest house near Hampi with three rooms and seven staff. One person only says welcome and another only hands over keys. A third reads the bus timetable aloud to every guest. A manager signs every bill without reading it.
> 
> The owner keeps the receptionist who solves real problems and the cook. The timetable goes on a board and the bills are checked by the billing software.
> 
> **Those who welcome and hand over keys and read the timetable make no choices. They are functions dressed as staff. The manager who signs everything is a rubber stamp. The receptionist and the cook are the real agents.**

---

## 2. A Real Story: Seven Agents for a Trip Plan

Hospet is the town closest to the ruins of Hampi. Visitors from across India plan one or two day trips there.

### 2.1 The Setup

A travel startup in Hospet planned Hampi trips over chat. Founder Vinay Shetty had seen a talk on agent teams. Developer Divya Hegde built seven agents named greeter and intent and itinerary and hotel and transport and guide and reviewer. Every request passed through a chain of them.

### 2.2 What Went Wrong

Replies took about nine seconds and cost Rs 2.34 each. When a wrong bus time reached some visitors it took Divya days to find. The trace for one reply spanned seven agents and she had to read them all.

An evaluation on real scenarios showed 84 percent right answers. That was no better than a quick test of a single agent with tools.

![A trip question passes seven agents in a chain. Each reply takes 9 seconds and Rs 2.34 and it takes days to debug one wrong bus time](../images/aad-when-multi-agent-architecture-becomes-overengineering/seven-agents.png)

*Seven agents gave the same quality as a much simpler design.*

### 2.3 Simplifying From the Traces

Divya looked at what each agent actually did across 500 requests.

> 💡 **Step by Step**
> 
> - The greeter and transport and guide agents always took the same single action whatever the request said. The greeter sent one fixed welcome and the other two each ran one fixed lookup. They became plain functions.
> - The reviewer had approved every reply. Its checks moved into code.
> - The intent agent sent 92 percent of requests one way. A single trip agent took over its job.
> - The hotel agent made real choices about rooms and bookings. It stayed as a specialist.
> - The new design scored 85 percent on the same scenarios at Rs 0.43 and 1.6 seconds a reply.

---

## 3. Signs of Overengineering

Traces and evaluations show these signs clearly.

| Sign | What It Means | What to Do |
|---|---|---|
| Agent always takes the same action | It makes no decision | Turn it into a function |
| Almost every request follows one path | The routing adds little | Use a workflow or one agent |
| Reviewer approves everything | It is a rubber stamp | Replace it with checks in code |
| More coordination code than task code | Overhead dominates | Merge agents |
| Cost and time far above a single agent | The team is not earning its cost | Run the collapse test |
| Nobody can explain a run quickly | Debugging is too hard | Cut the number of agents |

> **Golden Rule**
> 
> An agent should exist only where a decision is made. Everything else is a function or a workflow step.

---

## 4. How to Simplify

Simplify with data and not by taste.

- **Measure each agent:** Count the distinct actions it chooses such as tool calls or routes and its share of traffic from traces.
- **Turn no choice agents into functions:** A lookup that always runs the same way does not need a model.
- **Turn fixed paths into workflows:** Code can run a known sequence as in **Agentic Workflows and Orchestration**.
- **Move rubber stamp checks into code:** Rules that always pass can be plain validation.
- **Keep real decision makers:** Agents that choose between many actions stay.
- **Re-run the evaluation:** Ship the simpler design only if it holds quality on the same scenarios.

![Two rows. Before there were seven agents using 5.84 calls a reply. After there is a trip agent with tools and a hotel specialist used only for bookings](../images/aad-when-multi-agent-architecture-becomes-overengineering/after.png)

*Two agents now do what seven did.*

---

## 5. When More Agents Are Right

Simplifying is not a rule against teams. The reasons from **When to Use Multiple Agents** still hold.

- **Parallel parts:** Independent work that saves real time when run together.
- **Data walls:** Information that must stay apart.
- **Clashing prompts:** Jobs whose instructions harm each other in one prompt.
- **Separate owners:** Teams that build and maintain their own agents.

If one of these reasons holds and the evaluation shows a gain the team stays. If not the simpler design wins.

---

## 6. Review a Design in Python

This example reviews a seven agent trip planner using data from 500 traced requests. It gives a verdict for each agent and then compares calls and cost and time and right answers before and after simplifying. The per call cost and time are rough figures for the example.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
RS_PER_CALL, SECS_PER_CALL = 0.40, 1.5

AGENTS = {
    "greeter": {"tools": 0, "distinct_actions": 1, "approved_all": False, "router": False},
    "intent": {"tools": 0, "distinct_actions": 2, "approved_all": False, "router": True},
    "itinerary": {"tools": 2, "distinct_actions": 214, "approved_all": False, "router": False},
    "hotel": {"tools": 3, "distinct_actions": 37, "approved_all": False, "router": False},
    "transport": {"tools": 1, "distinct_actions": 1, "approved_all": False, "router": False},
    "guide": {"tools": 1, "distinct_actions": 1, "approved_all": False, "router": False},
    "reviewer": {"tools": 0, "distinct_actions": 1, "approved_all": True, "router": False},
}
PATHS = {
    ("greeter", "intent", "itinerary", "transport", "guide", "reviewer"): 460,
    ("greeter", "intent", "hotel", "reviewer"): 40,
}
SUCCESS = {"seven agents": 0.84, "one agent and a hotel specialist": 0.85}


def verdict(name, a, top_share):
    if a["approved_all"]:
        return "approved every reply so replace it with checks in code"
    if a["distinct_actions"] <= 1:
        return "makes no choice so turn it into a plain function"
    if a["router"] and top_share > 0.9:
        return f"sends {top_share:.0%} one way so fold it into the main agent"
    return "makes real choices so keep it as an agent"


total = sum(PATHS.values())
top_share = max(PATHS.values()) / total
print(f"{total} requests  most common path taken by {top_share:.0%}")
print()
for name, a in AGENTS.items():
    print(f"  {name:<10} {verdict(name, a, top_share)}")
before = sum(len(p) * n for p, n in PATHS.items()) / total
after = 1 + PATHS[("greeter", "intent", "hotel", "reviewer")] / total
print()
print(f"{'design':<34} {'calls':<6} {'cost':<9} {'time':<7} right")
for name, calls in [("seven agents", before), ("one agent and a hotel specialist", after)]:
    print(f"{name:<34} {calls:<6.2f} Rs {calls * RS_PER_CALL:<5.2f} {calls * SECS_PER_CALL:>4.1f} s  {SUCCESS[name]:.0%}")
```

### 6.2 What You Will See

Save the file as trip_simplify.py and run `python trip_simplify.py`.

```text
500 requests  most common path taken by 92%

  greeter    makes no choice so turn it into a plain function
  intent     sends 92% one way so fold it into the main agent
  itinerary  makes real choices so keep it as an agent
  hotel      makes real choices so keep it as an agent
  transport  makes no choice so turn it into a plain function
  guide      makes no choice so turn it into a plain function
  reviewer   approved every reply so replace it with checks in code

design                             calls  cost      time    right
seven agents                       5.84   Rs 2.34   8.8 s  84%
one agent and a hotel specialist   1.08   Rs 0.43   1.6 s  85%
```

### 6.3 How the Code Works

1. **AGENTS.** For each agent its tool count and how many different actions it chose and whether it approved everything and whether it is a router.
2. **PATHS.** The routes requests took and how many took each.
3. **verdict.** Applies the signs from this lesson to each agent. A router that sends more than 90 percent of traffic one way is folded into the main agent.
4. **The comparison.** Works out average calls per request before and after with cost and time and the evaluation score.

Look at the verdicts. Only itinerary and hotel made real choices. Then look at the comparison. Calls fell from 5.84 to 1.08 a request and right answers stayed at 85 percent.

### 6.4 Try These Changes Yourself

1. Give the reviewer one rejected reply and see its verdict change.
2. Make half the requests go to the hotel path and see whether the intent verdict still holds.
3. Add a parallel weather agent and decide whether it earns its place.

---

## 7. Common Mistakes

Overengineering grows one reasonable looking agent at a time.

### 7.1 Mistakes Teams Make

- Adding an agent for every new feature.
- Keeping agents that never make a choice.
- Keeping a reviewer that has never rejected anything.
- Never comparing the team with a single agent.
- Judging a design by how advanced it looks.
- Simplifying without re-running the evaluation.

> **Golden Rule**
> 
> Review every agent's traces before adding the next one. Removing an agent is often the best improvement available.

---

## 8. Interview Questions

These questions check whether you can tell when a team is too complex.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is overengineering in agent systems? | More agents and coordination than the job needs. |
| How can you tell an agent makes no decision? | It takes the same action whatever the input. |
| What should a fixed path become? | A workflow or a single agent. |
| What is a rubber stamp agent? | An agent that approves everything it sees. |
| What is the collapse test? | Replacing an agent with a function and checking results hold. |
| When do more agents make sense? | For parallel parts or data walls or clashing prompts or separate owners. |

---

## 9. Quick Revision

You have finished Advanced Multi-Agent Orchestration. Here is this lesson in short followed by all of its lessons on one page.

### 9.1 Points to Remember From This Lesson

- Keep agents only where real decisions are made.
- Turn agents with no choices into functions.
- Turn fixed paths into workflows.
- Replace rubber stamps with checks in code.
- Simplify with traces and confirm with an evaluation.

### 9.2 Advanced Multi-Agent Orchestration on One Page

| Lesson | Key Idea |
|---|---|
| Designing an Agent Supervisor | The model proposes the next step and code approves it |
| Dynamic Agent Selection | Match agent cards and filter by health and permission |
| Delegating Tasks to Specialized Agents | Fill a task contract and check results before use |
| Parallel Agent Execution | Run independent agents together with timeouts and a cap |
| Managing Agent Dependencies | Let a dependency graph decide the order in waves |
| Shared Context Management | Label facts and notes and give each agent a view |
| Agent Communication Protocols | Version messages and refuse what breaks the rules |
| Agent Result Validation | Check outputs against records before anyone uses them |
| Consensus and Disagreement | Vote with diverse agents and send splits to a person |
| Handling Agent Failures | Retry temporary failures and use breakers and fallbacks |
| Preventing Infinite Handoffs | Carry the path and a TTL inside every task |
| Limiting Agent Execution Budgets | Split budgets across agents and check them in code |
| Multi-Agent Observability | Record every job as a trace with a span for each step |
| Debugging Multi-Agent Workflows | Replay the earliest wrong step with its recorded input |
| Evaluating Multi-Agent Performance | Score designs on scenarios and gate against a baseline |
| When Multi-Agent Architecture Becomes Overengineering | Remove agents that make no decisions |

### 9.3 What Comes Next

Next comes **Model Context Protocol (MCP)**. It starts with **Introduction to MCP** where you will see a standard way for agents to reach tools and data.

