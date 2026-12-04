# Critic Pattern

*AI Engineer › AI Agents & Tool Calling › Advanced Agent Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/critic-pattern

The previous topic the Debate Pattern used two opposing agents and a judge to stress test genuinely contestable questions. The Critic Pattern is a lighter weight cousin of that idea instead of two agents arguing opposite sides a single dedicated critic agent reviews an actor agent's plan or action and flags concrete problems before anything gets executed.

![An actor agent proposes a plan a critic agent reviews it for risks and gaps and the actor revises before the action executes](../images/critic-pattern/1785915419029-626519355.png)

*The critic pattern reviews a proposed action before it runs*

---

## 1. Introduction

### 1.1 What is it?

The critic pattern pairs an actor agent that proposes a plan or an action with a critic agent that reviews that proposal against risk and quality criteria and flags specific problems. Unlike a full debate there is no opposing side arguing a competing position the critic's only job is to find weaknesses in the actor's single proposal.

### 1.2 Why does it exist?

Agents that plan and act without any review step regularly commit to plans with an obvious flaw a second look would catch a missing precondition an unsafe action an unhandled edge case. The critic pattern exists to add that second look cheaply without the cost of running a full multi-round debate for every action.

### 1.3 Why should you learn it?

This is one of the cheapest ways to meaningfully reduce the rate of bad agent actions especially for agents that take real-world actions like sending emails executing code or making purchases where a caught mistake before execution is far cheaper than one caught after.

---

## 2. Real-World Story and Problem It Solves

### 2.1 Real-life example

> 💡 **An automation agent that deleted the wrong files**
> 
> A team built an agent that cleaned up old files in a shared storage bucket based on natural language instructions. Once it interpreted an ambiguous instruction too broadly and deleted files that were still in active use. They added a critic agent that reviewed every proposed deletion list against the original instruction and flagged anything that looked broader than intended. The critic caught several similarly risky proposals in testing before they ever reached production.

### 2.2 Business problem

> 💡 **Autonomous actions need a safety check that scales**
> 
> As companies give agents more autonomy to take real actions sending messages modifying records spending money manual review of every action does not scale. A dedicated critic agent gives a fast automated second opinion on every proposed action catching a meaningful share of mistakes without needing a human in the loop for routine cases.

### 2.3 Why this concept is needed

> 💡 **Proposing and critiquing are different mental modes**
> 
> An agent focused on generating a good plan is optimizing for completing the task not for imagining everything that could go wrong with its own plan. A separate critic prompted specifically to look for problems catches issues the actor's own generation process was never oriented toward finding in the first place.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Actor | The agent that proposes a plan or action to accomplish a task |
| Critic | The agent that reviews the actor's proposal and flags specific problems |
| Risk flag | A specific named concern the critic raises about a proposal |
| Review criteria | The explicit standards the critic checks a proposal against |
| Revision | The actor's updated proposal after incorporating the critic's flags |
| Approval | The critic's signal that a proposal has no remaining flagged issues |

### 3.2 Fundamental principles

The critic pattern works because it assigns one agent a single narrow responsibility: find problems not solve them. The critic does not need to propose a better plan it only needs to identify what is wrong or risky about the current one. This keeps the critic's prompt simple and its judgments consistent and it leaves the job of actually fixing the plan to the actor that already has full context on the task.

![An actor acting without review compared with the critic pattern that flags risks before execution](../images/critic-pattern/1785915421906-563247411.png)

*Unreviewed actions versus critic-reviewed actions*

### 3.3 Important components

- An actor agent that proposes a concrete plan or action for a given task
- A critic agent with explicit review criteria focused on finding problems
- A structured feedback format such as a list of named risk flags rather than free-form commentary
- A revision step where the actor updates its proposal based on the critic's flags
- An approval signal that lets execution proceed once no issues remain
- A log of every critique so patterns in flagged issues can be reviewed later

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **How a critic review actually runs**
> 
> - The actor agent receives a task and proposes a concrete plan or action.
> - The critic agent reads the proposal against a fixed set of review criteria.
> - The critic produces a structured list of specific flags or an explicit approval if it finds none.
> - If flags are raised the actor receives them and produces a revised proposal.
> - The revised proposal goes back to the critic for another review pass.
> - This repeats until the critic approves or a maximum number of review rounds is reached.
> - Once approved the action executes and the full critique history is logged.

### 4.2 Internal processing

Internally the critic's call uses a prompt oriented entirely around finding problems explicitly instructed not to praise or rewrite the proposal only to list concrete issues with clear reasoning for each. This narrow framing produces sharper more actionable feedback than a general purpose review prompt asking for overall thoughts.

![The actor proposes an action the critic checks it against risk criteria flags trigger a revision and approval lets the action proceed](../images/critic-pattern/1785915424993-214920167.png)

*Step by step flow through a critic pattern review*

### 4.3 Data flow

Data flows through three stages here. The actor turns the task into a concrete proposal. The critic turns that proposal into a structured set of flags or an approval. When flags exist the actor turns the original proposal plus those flags into a revised proposal closing the loop until approval.

![The critic pattern breaks down into an actor a critic and structured feedback](../images/critic-pattern/1785915429835-849846422.png)

*The three core building blocks of the critic pattern*

---

## 5. Architecture and System Design

### 5.1 Architecture diagram

In production a router first decides how much scrutiny a request needs. Routine actions go straight to an actor and critic pair. Rare contested decisions may go to a debate from the previous lesson instead. The actor proposes an action and the critic reviews it. Deterministic checks such as policy rules run first and an LLM critic handles the judgement calls. Once approved the action runs through the agent's tools and every critique is logged for later audit.

![A client request passes through a debate stage and then an actor-critic review loop before executing tool calls and logging the result](../images/critic-pattern/1785915432050-310520009.png)

*End to end architecture of a critic-reviewed agent system*

### 5.2 Component interaction

- The actor receives the task and the available tools and returns a concrete proposal such as a file list a SQL statement or a tool call with arguments. It does not execute it yet.
- The controller first runs cheap deterministic checks on the proposal such as a policy engine or a SQL linter.
- The LLM critic then receives the original user request and the proposal. It returns structured flags each tied to a named criterion and a severity.
- High severity flags go back to the actor for revision. Low severity flags can be logged and allowed through.
- Only an approval produced by the critic step lets the controller execute the action. After the round limit the controller escalates to a human instead of executing.

### 5.3 Scalability considerations

A single critic review adds one extra call per proposal and revisions add one more per flagged round that is cheaper than a full debate but still adds up at high volume. Reserving critic review for actions above a defined risk threshold rather than every trivial action keeps the added cost proportional to the actual risk being managed.

### 5.4 Where it fits in production

This pattern sits between an agent deciding what to do and actually doing it acting as a lightweight gate on autonomous actions. It is especially common wherever an agent takes actions with real consequences file operations financial transactions outbound communications that are expensive or hard to undo once executed.

---

## 6. Examples

### 6.1 Beginner example

A beginner example has an actor propose a short email reply and a critic that checks for exactly one thing whether the reply includes any promise the company cannot actually keep flagging it if so. A phrase list stands in for the LLM critic.

```python
RISKY_PHRASES = ["guarantee", "refund within 24 hours", "free replacement", "never happen again"]

def actor(complaint):
    return "Sorry for the delay. We guarantee your refund within 24 hours."

def critic(reply):
    found = [p for p in RISKY_PHRASES if p in reply.lower()]
    return [f"promise we may not keep: '{p}'" for p in found]

reply = actor("My refund has not arrived")
flags = critic(reply)
print(reply)
print(flags if flags else "approved")
```

Output:

```text
Sorry for the delay. We guarantee your refund within 24 hours.
["promise we may not keep: 'guarantee'", "promise we may not keep: 'refund within 24 hours'"]
```

### 6.2 Intermediate example

An intermediate example has an actor propose a database query to run and a critic that checks the query for missing WHERE clauses destructive operations and overly broad row matches before allowing execution. These checks are mechanical so a deterministic critic does the job faster and more reliably than an LLM.

```python
import re

def critique_sql(sql):
    flags = []
    s = " ".join(sql.upper().split())
    if re.match(r"^(DELETE|UPDATE)\b", s) and " WHERE " not in f" {s} ":
        flags.append("DELETE or UPDATE without WHERE touches every row")
    if re.match(r"^(DROP|TRUNCATE)\b", s):
        flags.append("destructive statement needs a human")
    if re.search(r"WHERE\s+1\s*=\s*1", s) or re.search(r"LIKE\s+'%'", s):
        flags.append("WHERE clause matches every row")
    return flags

proposals = [
    "DELETE FROM sessions",
    "DELETE FROM sessions WHERE last_seen < '2026-10-01'",
    "UPDATE users SET plan = 'free' WHERE email LIKE '%'",
    "TRUNCATE TABLE payments",
]
for sql in proposals:
    flags = critique_sql(sql)
    print(f"{sql}\n  -> {flags or 'approved'}")
```

Output:

```text
DELETE FROM sessions
  -> ['DELETE or UPDATE without WHERE touches every row']
DELETE FROM sessions WHERE last_seen < '2026-10-01'
  -> approved
UPDATE users SET plan = 'free' WHERE email LIKE '%'
  -> ['WHERE clause matches every row']
TRUNCATE TABLE payments
  -> ['destructive statement needs a human']
```

### 6.3 Real-world production example

> 💡 **Code deployment agent with a safety critic**
> 
> An internal tools team built an agent that proposes infrastructure changes based on natural language requests. Before any change is applied a critic agent reviews the proposed change for missing rollback steps overly broad permission grants and changes to production without a staging test first. The critic blocks or flags roughly one in eight proposals each of which would have required manual incident response if it had gone through unreviewed.

---

## 7. Code Implementation

### 7.1 Complete implementation

The example below reviews a file cleanup agent. The user asked to delete files in tmp/logs/ older than 30 days. The simulated actor proposes too much and the critic flags each file that breaks the instruction. The actor then drops the flagged files.

```python
FILES = [
    {"path": "tmp/logs/app-2026-09-01.log", "age_days": 90, "open_handles": 0},
    {"path": "tmp/logs/app-2026-11-29.log", "age_days": 1, "open_handles": 1},
    {"path": "tmp/cache/model.bin", "age_days": 45, "open_handles": 0},
    {"path": "data/invoices/2026-08.csv", "age_days": 120, "open_handles": 0},
]

INSTRUCTION = {"folder": "tmp/logs/", "min_age_days": 30}


class CriticReview:
    def __init__(self, files, instruction, max_rounds=3):
        self.files = files
        self.instruction = instruction
        self.max_rounds = max_rounds

    def propose_action(self, flags):
        if not flags:
            return [f["path"] for f in self.files if f["path"].startswith("tmp/")]
        bad = {flag["path"] for flag in flags}
        return [path for path in self.last_proposal if path not in bad]

    def critique(self, proposal):
        flags = []
        by_path = {f["path"]: f for f in self.files}
        for path in proposal:
            f = by_path[path]
            if not path.startswith(self.instruction["folder"]):
                flags.append({"path": path, "reason": "outside the folder the user named"})
            elif f["age_days"] < self.instruction["min_age_days"]:
                flags.append({"path": path, "reason": f"{f['age_days']} day old file is newer than {self.instruction['min_age_days']} days"})
            elif f["open_handles"] > 0:
                flags.append({"path": path, "reason": "file is still open"})
        return flags

    def run(self):
        flags = []
        for round_num in range(1, self.max_rounds + 1):
            self.last_proposal = self.propose_action(flags)
            flags = self.critique(self.last_proposal)
            print(f"round {round_num}: propose {self.last_proposal}")
            for flag in flags:
                print(f"  flag {flag['path']}: {flag['reason']}")
            if not flags:
                return {"approved": True, "delete": self.last_proposal, "rounds": round_num}
        return {"approved": False, "escalate_to_human": True, "rounds": self.max_rounds}


if __name__ == "__main__":
    result = CriticReview(FILES, INSTRUCTION).run()
    print(result)
```

Output:

```text
round 1: propose ['tmp/logs/app-2026-09-01.log', 'tmp/logs/app-2026-11-29.log', 'tmp/cache/model.bin']
  flag tmp/logs/app-2026-11-29.log: 1 day old file is newer than 30 days
  flag tmp/cache/model.bin: outside the folder the user named
round 2: propose ['tmp/logs/app-2026-09-01.log']
{'approved': True, 'delete': ['tmp/logs/app-2026-09-01.log'], 'rounds': 2}
```

With a real model the critic becomes one structured LLM call. The sketch below uses the OpenAI Responses API with a pydantic schema so every flag names its criterion and severity. It needs an OPENAI_API_KEY to run.

```python
from typing import Literal

from openai import OpenAI
from pydantic import BaseModel

client = OpenAI()
CRITIC_MODEL = "gpt-5-mini"

CRITERIA = """1. scope: the action must not touch anything the user did not ask for.
2. reversibility: irreversible actions need a backup or undo step.
3. permissions: the action must not widen access for any user or role.
4. secrets: the action must not expose keys tokens or personal data."""


class Flag(BaseModel):
    criterion: Literal["scope", "reversibility", "permissions", "secrets"]
    severity: Literal["low", "high"]
    detail: str


class Critique(BaseModel):
    approved: bool
    flags: list[Flag]


def critique(request, proposed_action):
    response = client.responses.parse(
        model=CRITIC_MODEL,
        instructions="You are a critic. Do not rewrite the action. Only list problems against these criteria. Approve only if there are no high severity flags.\n" + CRITERIA,
        input=f"User request: {request}\nProposed action: {proposed_action}",
        text_format=Critique,
    )
    return response.output_parsed


if __name__ == "__main__":
    result = critique(
        "Give Priya read access to the reports bucket",
        "aws s3api put-bucket-policy --bucket reports --policy '{\"Principal\": \"*\", \"Action\": \"s3:*\"}'",
    )
    print(result)
```

### 7.2 Code explanation

- propose_action stands in for the actor's LLM call. On later rounds it removes exactly the items the critic flagged.
- critique checks each proposed path against the user's real instruction: the folder the age limit and whether the file is still open. Each flag names the path and the reason.
- run loops between proposal and critique and prints every round so you can see the review history.
- An empty flags list is the approval signal. Hitting the round limit returns escalate_to_human instead of executing anything.
- In the LLM version Literal types restrict criterion and severity to known values so the controller can act on them without parsing prose.

### 7.3 Best coding practices

- Keep the critic's prompt narrowly focused on finding problems not on rewriting the proposal itself
- Return structured named flags rather than free-form prose so revisions can target them precisely
- Cap review rounds and define a clear fallback such as human escalation if the limit is reached
- Reserve critic review for actions above a meaningful risk threshold rather than every trivial call
- Log every proposal and its flags even approved ones to catch patterns over time

---

## 8. Libraries and Ecosystem

### 8.1 Popular libraries

- LangGraph for modeling the actor-critic review loop as an explicit graph with a revise-or-approve branch
- CrewAI for assigning distinct actor and critic roles to separate agents with different instructions
- Guardrails AI for encoding some critic checks as deterministic validators rather than LLM calls

### 8.2 Frameworks

- AutoGen that supports a reviewer agent pattern that fits naturally into an actor-critic setup. Microsoft now points new projects to the Microsoft Agent Framework
- The OpenAI Agents SDK whose input and output guardrails can run a separate checking agent before or after the main agent acts
- Reflexion and CRITIC are research methods rather than libraries. They show how verbal self critique and tool based critique can be built into an agent's own loop

### 8.3 Tools

- Static analysis or policy engines useful as deterministic critics for well-defined risk checks
- Langfuse or LangSmith for tracking flag rates and revision counts across production traffic

### 8.4 When to use each

Use a deterministic rule-based critic like a policy engine or static analyzer whenever the risk criteria can be checked mechanically it is faster and more consistent than an LLM. Use an LLM-based critic when the risk criteria require judgment like whether a plan's scope matches user intent. Reach for a framework like LangGraph once you need the revise-and-recheck loop to branch based on flag severity.

---

## 9. Advantages and Limitations

### 9.1 Benefits

- Cheaper than a full debate while still catching a meaningful share of flawed proposals
- Narrow problem-finding focus produces sharp actionable feedback
- Well suited to gating autonomous actions before they execute
- Easy to add a deterministic critic for checks that do not need LLM judgment

### 9.2 Drawbacks

- A weak or narrowly scoped critic will miss risk categories it was never told to look for
- A critic built on the same model and prompt style as the actor tends to share its blind spots. A different model or a deterministic check helps
- Adds latency to every action that goes through review that matters for latency-sensitive agents
- Without a round limit an actor and critic can loop on a hard-to-satisfy flag

### 9.3 Trade-offs

The critic pattern trades a smaller amount of extra latency and cost compared to a full debate for a meaningful reduction in flawed or risky actions reaching execution. It is a good default safety layer for agents taking real-world actions while debate remains reserved for genuinely contested high-stakes decisions.

### 9.4 Common mistakes

- Writing critic criteria so broad that everything gets flagged training users to ignore the critic
- Letting the critic rewrite the proposal itself instead of just flagging problems blurring the roles
- Not capping review rounds allowing an unresolvable disagreement to loop indefinitely
- Applying critic review uniformly to every action regardless of actual risk level adding cost without benefit

---

## 10. Best Practices

### 10.1 Industry standards

Teams typically define explicit versioned risk criteria for the critic apply review selectively based on action risk level and track flag rates as an ongoing signal of how often the actor's proposals need correction.

### 10.2 Optimization techniques

- Use deterministic checks for anything that can be verified mechanically instead of an LLM call
- Batch low-risk actions through a lighter review path than high-risk ones
- Cache critic results for identical proposals seen previously

### 10.3 Performance recommendations

- Keep flags specific and few a critic that raises ten vague concerns is less useful than one that raises two clear ones
- Set the review round limit based on measured resolution rates not guesswork
- Route proposals that repeatedly fail review to human escalation instead of looping indefinitely

---

## 11. Real Company Usage

### 11.1 GitHub

GitHub Copilot code review can be requested as a reviewer on a pull request. It leaves comments about possible bugs and improvements and a human still decides what to merge. That is a critic sitting between a proposed change and its execution.

### 11.2 OpenAI CriticGPT

In 2024 OpenAI described CriticGPT a model trained to write critiques of ChatGPT's code answers. Human trainers who used its critiques caught more bugs than those working alone. It is a critic used to help humans review model output.

### 11.3 Anthropic

Anthropic's Constitutional AI method published in 2022 has a model critique its own responses against a written set of principles and then revise them. The revised answers are then used for training. It is the critic and revise loop applied during training rather than at run time.

### 11.4 OpenAI Agents SDK

The OpenAI Agents SDK has guardrails that run checks on an agent's input or output. A guardrail can itself be a small agent and if it trips the run is stopped before the result is used.

### 11.5 Amazon Bedrock Guardrails

Amazon Bedrock Guardrails is a managed service that checks model inputs and outputs against configured policies such as denied topics content filters and sensitive information filters. It plays the role of a policy based critic placed in front of the application.

### 11.6 Research roots

The 2023 paper CRITIC by Gou and others showed that models correct more of their mistakes when the critique step can use tools such as a search engine or code interpreter to verify claims. The Reflexion paper by Shinn and others showed agents improving across attempts by writing verbal critiques of their own failures.

### 11.7 Production architecture

Across these examples the critic shows up as a review gate positioned before an action or answer is used. The most dependable setups combine policy rules or tools that can verify facts with an LLM critic for the judgement calls.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an actor-critic system for an agent that proposes changes to a configuration file based on natural language requests. The critic should flag proposals that remove existing keys change security-related settings or exceed a defined size of change.

### 12.2 Step-by-step implementation

1. Write an actor prompt that proposes a configuration diff from a natural language request
2. Write a critic prompt with three explicit risk checks: removed keys security setting changes oversized diffs
3. Have the critic return a structured list of named flags or an empty list for approval
4. Feed flags back to the actor and let it produce a revised diff
5. Cap the loop at three rounds and escalate to human review if still unresolved
6. Log every proposal its flags and the final outcome

### 12.3 Production-ready approach

For production replace security-setting detection with a deterministic rule check rather than relying on LLM judgment track flag rate per risk category over time and route any proposal that exhausts the round limit to a human reviewer rather than either blocking or auto-approving it.

---

## 13. Production Tips and Debugging

### 13.1 Common bugs

- Critic flagging the same issue repeatedly because the actor's revision does not actually address it
- Critic missing a risk category it was never explicitly instructed to check for
- Round limit set too low causing legitimate proposals to get escalated unnecessarily

### 13.2 Debugging techniques

- Replay a stuck actor-critic loop step by step to see exactly why the revision keeps failing the same check
- Test the critic against a fixed set of known-risky and known-safe proposals to check consistency
- Review escalated cases regularly to see whether the round limit or the critic's criteria need adjusting

### 13.3 Monitoring

Track flag rate by risk category average rounds to approval and escalation rate. A sudden rise in escalations after a prompt or model change usually means either the actor got worse or the critic got stricter worth checking both.

### 13.4 Logging

Log every proposal every set of flags raised against it every revision and the final approved or escalated outcome so any executed action can be traced back through its full review history.

### 13.5 Security

Make sure the critic's own output cannot be bypassed by a cleverly worded proposal validate that an approval actually came from the critic step and was not spoofed by the actor and keep security-relevant checks deterministic where possible rather than relying solely on LLM judgment.

### 13.6 Cost optimization

Apply critic review selectively based on action risk level rather than uniformly use deterministic checks wherever the risk criteria allow it and cap review rounds tightly since most legitimate issues resolve within the first revision.

---

## 14. Summary

### 14.1 Key takeaways

- The critic pattern pairs an actor proposing an action with a critic that flags specific problems before execution
- A narrow problem-finding focus for the critic produces sharper feedback than a general review prompt
- It is a cheaper lighter weight alternative to full debate for routine action review

### 14.2 Important points to remember

- Keep the critic focused on flagging issues not rewriting proposals itself
- Reserve critic review for actions above a meaningful risk threshold
- Next up is the Self-Discovery Pattern where an agent builds its own reasoning structure for a task before solving it

### 14.3 Quick revision

The critic pattern adds a lightweight review step between an agent proposing an action and actually executing it catching flaws a narrowly focused critic agent is specifically prompted to look for. It costs less than a full debate while still meaningfully reducing risky or flawed actions reaching production. Next we look at the Self-Discovery Pattern where an agent works out its own approach to a task before attempting to solve it.

![This lesson was the Critic Pattern the next lesson is the Self-Discovery Pattern](../images/critic-pattern/1785915435563-939173627.png)

*Continue to the next lesson the Self-Discovery Pattern*

