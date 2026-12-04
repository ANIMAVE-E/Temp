# Autonomous Agents in MCP

*AI Engineer › MCP › MCP for AI Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/autonomous-agents

The previous lesson covered long running agents handling tasks that take a long time. This lesson covers autonomous agents systems designed to pursue a goal with minimal ongoing human input planning and acting on their own until the goal is met or they need to escalate.

![A goal given once an agent planning acting and adapting without further prompting and the goal being achieved](../images/autonomous-agents/1785833151966-273022946.png)

*This is exactly what an autonomous agent does: given a goal it plans and acts on its own toward that goal rather than waiting for step-by-step human instructions.*

---

## 1. Introduction

### 1.1 What is it?

An autonomous agent is one designed to pursue a given goal with minimal ongoing human input planning and acting on its own along the way.

### 1.2 Why does it exist?

Autonomous agents exist because requiring a human to approve every single small step would make many complex multi-step goals impractically slow.

### 1.3 Why should you learn it?

More and more agent products now run for many steps without a human watching each one. Coding agents fix bugs and open pull requests and support agents resolve tickets. As an engineer you will be asked to decide how much freedom such an agent gets and to build the limits that keep it safe. That design work is the real skill this lesson teaches.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A trusted employee given a project goal figures out the steps themselves and only checks in when something genuinely needs a decision rather than asking for approval on every tiny action. An autonomous agent works toward its goal in this same self-directed way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A research task with dozens of small steps would be painfully slow if a human had to approve each one individually autonomous agents solve this by handling routine steps independently and escalating only when it genuinely matters.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Agent planning and human in the loop workflows covered earlier are the two building blocks. Autonomy is what happens when planning runs continuously and human involvement is kept for the few genuinely high stakes moments.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Autonomy level | How much an agent can do without requiring human approval |
| Guardrail | A rule enforced in code that limits what an autonomous agent can do on its own |
| Escalation | The agent pausing to involve a human when it hits an uncertain or risky decision |
| Stop condition | A rule that ends the loop such as goal met or budget used up or no progress |
| Budget | A hard cap on steps or tokens or money or time for one run |
| Tool annotations | Hints an MCP server attaches to a tool such as readOnlyHint and destructiveHint that a client can use when deciding whether to ask for approval |

A useful way to think about autonomy is as a set of levels that you move an agent through as it earns trust.

| Level | What the agent may do | Typical use |
|---|---|---|
| 0 Suggest | Proposes actions and a human performs them | New agents and regulated workflows |
| 1 Approve each step | Acts only after a human approves every tool call | Early pilots |
| 2 Approve risky steps | Runs read only and reversible actions freely and asks before irreversible ones | Most production agents today |
| 3 Bounded autonomy | Runs everything inside a sandbox and budget with humans reviewing the result | Coding agents that open pull requests |

### 3.2 Fundamental principles

A prompted agent waits for a human instruction at each step while an autonomous agent continues working toward the goal on its own until it is met.

![A prompted agent waiting for human instruction at each step compared with an autonomous agent continuing until the goal is met](../images/autonomous-agents/1785833160801-126956367.png)

*This comparison is exactly why autonomy matters and why it needs care: it removes step-by-step human oversight in exchange for much faster more independent progress.*

### 3.3 Important components

- Autonomy level covered in this lesson as how much freedom an agent has to act without approval.
- Guardrails covered here as the safety rules constraining autonomous behavior.
- Escalation covered here as how an autonomous agent still involves a human when it genuinely should.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A human sets a goal for the agent once at the start.
> - The agent plans its own sequence of steps toward that goal.
> - It executes those steps and evaluates its own progress.
> - It continues until the goal is met or escalates to a human if it hits a genuinely uncertain or risky decision.

### 4.2 Internal processing

Inside the loop the agent keeps a state object holding the goal the steps done so far and their results. Each turn the model reads that state and picks the next tool call. Code outside the model then checks the call against the guardrails before it runs. The result is written back into the state and the loop repeats.

The most important part is the stop logic and it must live in code not in the prompt. A run should end when the goal is met when a human rejects a step when a step or cost budget is used up or when the agent stops making progress. A common failure is an agent calling the same tool with the same arguments again and again. Without a hard stop that loop quietly burns tokens until someone notices.

![A human setting a goal the agent planning its own steps executing and evaluating progress and continuing until the goal is met or escalating](../images/autonomous-agents/1785833163028-964664647.png)

*This flow is exactly the standard autonomous agent pattern combining planning execution and self-evaluation into a continuous largely self-directed loop.*

### 4.3 Data flow

A low-risk action lets an autonomous agent proceed freely while a high-risk action triggers escalation to a human exactly as covered under human in the loop workflows.

![A low-risk action letting an autonomous agent proceed freely and a high-risk action escalating to a human](../images/autonomous-agents/1785833165147-345668978.png)

*This is exactly why autonomy and human in the loop are complementary not opposites: even a highly autonomous agent should still escalate its most consequential decisions.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An autonomous agent's planning module drives tool calls through MCP with guardrails checking each action before it counts toward goal progress.

![An autonomous agent's planning module driving MCP tool calls with guardrails checking each action before it contributes to goal progress](../images/autonomous-agents/1785833167005-234096239.png)

*This end-to-end view is exactly how autonomous agents fit within the broader MCP for AI agents architecture covered throughout this module closing out the module's progression from tool calling to full autonomy.*

### 5.2 Component interaction

- The next module covers production MCP starting with deployment strategies.
- This builds directly on agent-planning and long-running-agents covered earlier in this module since autonomy needs both continuous planning and resilience over a long run.
- It also connects to human-in-the-loop-workflows and permission-management covered in earlier modules as the essential safety guardrails for any autonomous system.

### 5.3 Scalability considerations

Running many autonomous agents at once multiplies both their output and the damage a single guardrail gap can cause. Give each run its own budget and rate limits on expensive or external tools and a global kill switch that stops all runs if error rates spike.

### 5.4 Where it fits in production

Production systems grant autonomy carefully and incrementally expanding what an agent can do independently only as its reliability is proven over time.

---

## 6. Examples

### 6.1 Beginner example

An agent is given the goal "summarise all open tickets tagged payment-failure". Every tool it needs is read only so it can run search and summarise steps on its own. The only limits are a step budget and a cost budget.

### 6.2 Intermediate example

The same agent is now allowed to draft replies but must ask before sending a refund. It also needs a way to detect that it is stuck. The helper below flags a run when the last three tool calls were identical so the loop can stop or escalate.

```python
def is_stuck(history, window=3):
    recent = history[-window:]
    return len(recent) == window and len(set(recent)) == 1


history = [
    ("search_tickets", "4512"),
    ("search_tickets", "4512"),
    ("search_tickets", "4512"),
]
print(is_stuck(history))
print(is_stuck(history[:2]))

```

Output:

```text
True
False
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Cloud coding agents such as GitHub Copilot coding agent and OpenAI Codex take a task and work through it on their own inside an isolated environment. They write code and run tests and fix failures. The change is then presented as a pull request or diff that a human reviews before it is merged.

---

## 7. Code Implementation

### 7.1 Complete implementation

The script below is a small autonomous loop for a support ticket. plan_next stands in for the model choosing the next tool. The guardrail uses MCP style tool annotations plus an explicit list of always escalate tools. A budget caps both steps and rupees spent. The approver is passed in as a function so you can plug in a real approval UI and so the file runs without typing anything.

```python
from dataclasses import dataclass, field

TOOLS = {
    "search_tickets": {"annotations": {"readOnlyHint": True}},
    "draft_reply": {"annotations": {"readOnlyHint": False, "destructiveHint": False}},
    "issue_refund": {"annotations": {"readOnlyHint": False, "destructiveHint": True}},
}
ALWAYS_ESCALATE = {"issue_refund"}


@dataclass
class Budget:
    max_steps: int = 6
    max_cost_rupees: float = 5.0
    steps: int = 0
    cost: float = 0.0

    def charge(self, rupees):
        self.steps += 1
        self.cost += rupees

    def exhausted(self):
        return self.steps >= self.max_steps or self.cost >= self.max_cost_rupees


@dataclass
class State:
    goal: str
    done: list = field(default_factory=list)
    log: list = field(default_factory=list)


def plan_next(state):
    order = ["search_tickets", "draft_reply", "issue_refund"]
    for tool in order:
        if tool not in state.done:
            return tool
    return None


def needs_human(tool):
    hints = TOOLS[tool]["annotations"]
    if tool in ALWAYS_ESCALATE:
        return True
    if hints.get("readOnlyHint"):
        return False
    return hints.get("destructiveHint", True)


def call_tool(tool):
    return f"{tool} ok"


def run(goal, approver, budget):
    state = State(goal)
    while True:
        if budget.exhausted():
            state.log.append("stop: budget exhausted")
            break
        tool = plan_next(state)
        if tool is None:
            state.log.append("stop: goal met")
            break
        if needs_human(tool) and not approver(tool):
            state.log.append(f"stop: human rejected {tool}")
            break
        result = call_tool(tool)
        budget.charge(1.5)
        state.done.append(tool)
        state.log.append(f"step {budget.steps}: {result} (cost so far Rs {budget.cost})")
    return state


if __name__ == "__main__":
    s = run("Resolve ticket 4512", approver=lambda tool: False, budget=Budget())
    print("\n".join(s.log))
    print()
    s = run("Resolve ticket 4512", approver=lambda tool: True, budget=Budget(max_cost_rupees=3.0))
    print("\n".join(s.log))
    print()
    s = run("Resolve ticket 4512", approver=lambda tool: True, budget=Budget())
    print("\n".join(s.log))

```

Output:

```text
step 1: search_tickets ok (cost so far Rs 1.5)
step 2: draft_reply ok (cost so far Rs 3.0)
stop: human rejected issue_refund

step 1: search_tickets ok (cost so far Rs 1.5)
step 2: draft_reply ok (cost so far Rs 3.0)
stop: budget exhausted

step 1: search_tickets ok (cost so far Rs 1.5)
step 2: draft_reply ok (cost so far Rs 3.0)
step 3: issue_refund ok (cost so far Rs 4.5)
stop: goal met
```

### 7.2 Code explanation

- TOOLS mimics what a tools/list response from an MCP server can carry. readOnlyHint and destructiveHint describe how risky each tool is.
- needs_human lets read only tools run freely and asks before anything destructive. Tools without hints are treated as destructive which is the safe default.
- ALWAYS_ESCALATE overrides the hints for tools you know are sensitive such as refunds. Annotations are only hints from the server so your own list should win.
- Budget stops the run after a fixed number of steps or rupees even if the model wants to continue.
- run records every step and every stop reason in state.log which gives you an audit trail.
- The three runs show the three ways the loop ends: a human rejects the refund then the budget runs out then the goal is met.

### 7.3 Best coding practices

- Define guardrails explicitly in code. Never assume the model will know what is high risk.
- Treat tools with no annotations as destructive and treat annotations from servers you do not control as untrusted.
- Enforce step and cost budgets outside the model so a confused agent cannot talk its way past them.
- Log every action and every escalation decision with the reason.
- Make the approver pluggable so the same loop works with a CLI prompt a Slack button or an auto approve in tests.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph: interrupt() pauses a graph for human approval and recursion_limit caps the number of steps in a run.
- OpenAI Agents SDK: input and output guardrails plus a max_turns limit on Runner.run.
- Claude Agent SDK: permission modes and a can_use_tool callback that decides whether each tool call may run.
- MCP tool annotations: readOnlyHint destructiveHint idempotentHint and openWorldHint that clients can feed into approval rules.

### 8.2 Frameworks

All of these frameworks give you the same three pieces in different shapes: a loop that runs the model and tools and a hook to stop or pause before a tool call and limits on how long a run can go. Pick the one that matches the rest of your stack and keep your own risk rules on top.

### 8.3 Tools

Tracing tools such as LangSmith and Langfuse record every model call and tool call in a run. They let you replay what an autonomous agent did and see where it went wrong.

### 8.4 When to use each

Use a human in the loop approach for high-stakes unproven tasks and expand toward autonomy gradually as reliability is demonstrated.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Autonomous agents can complete complex multi-step goals far faster than one requiring approval at every step.
- They free up human attention for genuinely important decisions rather than routine ones.

### 9.2 Drawbacks

- A poorly guardrailed autonomous agent can take a harmful action before anyone notices.
- Autonomous behavior can be harder to predict and fully test than a simple fixed workflow.

### 9.3 Trade-offs

Autonomous agents trade direct human oversight for speed and independence making strong guardrails essential rather than optional.

### 9.4 Common mistakes

- Granting broad autonomy before an agent's reliability has actually been proven on lower-stakes tasks.
- Not defining clear escalation triggers letting a genuinely risky action proceed without any human check.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice expands agent autonomy incrementally starting with low-risk tasks and proven guardrails before trusting an agent with more.

### 10.2 Optimization techniques

Log and review autonomous agent decisions regularly using that history to refine guardrails and escalation triggers over time.

### 10.3 Performance recommendations

Keep escalation checks lightweight since they should not meaningfully slow down the many routine actions an autonomous agent takes.

---

## 11. Real Company Usage

### 11.1 GitHub Copilot coding agent

You can assign a GitHub issue to the Copilot coding agent. It works in its own environment and opens a draft pull request. A human must review it and CI workflows on that pull request need approval before they run.

### 11.2 OpenAI

Codex runs coding tasks in isolated cloud sandboxes and returns a diff for review. ChatGPT agent can browse and act on websites but asks the user to confirm before consequential actions such as purchases.

### 11.3 Anthropic Claude Code

Claude Code asks for permission before editing files or running shell commands by default. Teams can allow specific commands to run freely through settings which is the level 2 pattern from section 3.

### 11.4 Google Jules

Jules is an asynchronous coding agent that works on a repository in a cloud VM. It shows its plan and the resulting changes for the developer to review.

### 11.5 Production architecture

A typical production system grants autonomy incrementally enforces clear guardrails and escalates high-risk decisions to a human by design.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small autonomous agent loop that completes routine steps on its own but escalates a specific high-risk step to a human.

### 12.2 Step-by-step implementation

1. Define a plan with read only and reversible and irreversible steps.
2. Tag each tool with readOnlyHint or destructiveHint and keep an always escalate list.
3. Add a Budget with a step cap and a cost cap.
4. Add the is_stuck check and stop when it returns True.
5. Run the loop three times with different approvers and budgets and confirm each stop reason appears in the log.

### 12.3 Production-ready approach

A production-ready approach expands autonomy incrementally logs every decision and defines clear tested guardrails and escalation triggers.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a guardrail that fails to catch a genuinely high-risk action because it was not anticipated when the rules were written.

### 13.2 Debugging techniques

When investigating an autonomous agent that took an unexpected action review its full decision log alongside the guardrail rules that were in place at the time.

### 13.3 Monitoring

Track autonomous action volume escalation frequency and outcome success rate to understand how the agent is actually behaving in practice.

### 13.4 Logging

Log every autonomous decision and every escalation building a complete auditable trail of agent behavior.

### 13.5 Security

An autonomous agent reads tool results it did not write such as web pages emails or ticket text. Any of these can contain a prompt injection that asks the agent to call a dangerous tool. Give the agent only the tools the goal needs and run it with least privilege credentials. Keep the escalation check in code so an injected instruction cannot skip it.

### 13.6 Cost optimization

Autonomous agents reduce human review overhead for routine work but that saving only holds if guardrails reliably catch the cases that still need review.

---

## 14. Summary

### 14.1 Key takeaways

- Autonomous agents pursue a goal with minimal ongoing human input planning and acting on their own.
- Guardrails and escalation are essential not optional for any genuinely autonomous system.
- Autonomy should expand incrementally as an agent's reliability is actually proven.

### 14.2 Important points to remember

- Never grant broad autonomy before guardrails and reliability are proven on lower stakes tasks.
- Stop conditions and budgets belong in code not in the prompt.
- Log every autonomous decision and escalation for review.
- The next module covers production MCP starting with deployment strategies.

### 14.3 Quick revision

Autonomous agents plan and act toward a goal with minimal human input. They stay safe through guardrails in code and escalation for risky steps and hard budgets and stop conditions. This closes out MCP for AI agents and the next module covers production MCP starting with deployment strategies.

