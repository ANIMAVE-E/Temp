# Reflection Agent

*AI Engineer › LangGraph › Advanced Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/reflection-agent

Module 17 introduced Reflection as one of eight reasoning patterns: a node critiques its own output and revises it. Reflection Agent turns that mechanic into a complete agent you can deploy. It combines Module 4's loop edge and Module 19's structured output for the critique and Module 20's attempt cap and Module 21's tracing into one graph.

This is the first of ten topics in Module 28 which is the last module of the course. Each topic assembles techniques from many earlier modules into one complete named pattern instead of teaching a single mechanic. Reflection Agent comes first because its draft then critique then revise loop is the base shape that the later self-healing and code generation patterns reuse.

![Reflection Agent drafts critiques then revises itself a complete named agent not just a pattern](../images/reflection-agent/1786095436883-894560424.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A fintech team used an LLM to write short explanations of banking terms for first time users. A single model pass often skipped key facts or used jargon such as IMPS or NEFT without explaining it. They added a critique step that checked each answer against four written criteria and sent failures back for revision with the exact problems listed. They capped the loop at three attempts. Traces showed most answers passed on the first or second attempt and the rate of answers flagged by human reviewers dropped clearly.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A single unreviewed model pass is the cheapest option but it has no step that checks the answer against what the product needs. Problems such as a missing fact or a wrong length or an unexplained term reach users and get fixed only after someone complains.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A Reflection Agent adds an explicit quality gate inside the graph. A draft that fails written criteria goes back to the writer together with the specific problems. A hard attempt cap keeps cost and latency bounded.

---

## 2. Core Concepts

### 2.1 Draft critique revise exactly Module 17

The draft node writes an answer. The critique node checks it against explicit criteria and returns a pass or fail plus a list of problems. On a fail the draft node runs again with the previous draft and the problems in its prompt. In Module 17 this was one pattern among many. Here it is the whole agent.

### 2.2 A bounded loop exactly Module 4 and Module 20

Module 4's conditional edge sends the graph back to the draft node when the critique fails. A counter in state stops the loop after a fixed number of attempts as in Module 20's retry policies. Without the counter a critic that never passes would loop until LangGraph's recursion limit raises GraphRecursionError.

### 2.3 Explicit checkable critique criteria

The critique needs concrete checkable criteria such as a word limit or required facts or a banned phrase list and not a vague question like is this good. Return the result with Module 19's structured output as a passed flag plus a list of problems. Parsing the first word of free text for PASS breaks as soon as the model writes Pass with a comma or adds a preamble.

### 2.4 Observing the loop exactly Module 21

Module 21's traces show how many attempts each request needed and which criteria fail most often. Those numbers tell you whether the cap is right and which criteria belong in the writer's prompt from the start.

### 2.5 Choosing the critic

There are three kinds of critic. A rule based critic in plain Python is free and exact but can only check what code can measure. An LLM critic can judge tone and clarity and factual fit but costs a call and can be wrong. An external signal such as a test run or a search result is the strongest when one exists. Many production agents run the rule checks first and call the LLM critic only when the rules pass.

| Critic | Checks well | Cost |
|---|---|---|
| Rule based Python checks | Length and required terms and format | Free and deterministic |
| LLM critic with structured output | Tone and clarity and completeness | One model call per attempt |
| External signal such as tests or a validator | Objective correctness | Depends on the check |

| Piece | Sourced from |
|---|---|
| Draft then critique then revise mechanic | Module 17 Reflection |
| Loop back to the draft node | Module 4 loop edge and conditional edges |
| Pass flag and problem list from the critic | Module 19 structured output |
| Hard attempt cap | Module 20 retry policies |
| Attempt counts and failing criteria | Module 21 tracing and metrics |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow a complete Reflection Agent**
> 
> - The draft node writes an answer and increments the attempt counter.
> - The critique node checks it against explicit criteria and returns passed plus a list of problems.
> - If it failed and attempts are below the cap the conditional edge sends the graph back to the draft node with the problems.
> - If it passed or the cap is reached the graph ends and returns the best draft seen so far.

![A draft self-critiqued looping back to draft again if not good enough otherwise producing the final answer](../images/reflection-agent/1786095440475-482601844.png)

---

## 4. Architecture & System Design

### 4.1 Three nodes one bounded cycle

There are two nodes and one bounded cycle. The draft node and the critique node form the cycle and the conditional edge after the critique either closes the loop or exits. State carries the task and the latest draft and the problem list and the attempt count and the best draft so far. Returning the best draft rather than the last one matters because a revision can occasionally make an answer worse.

---

## 5. Examples

### 5.1 A simple example

One critique and revise round with a scripted model that stands in for an LLM so the script runs without an API key.

```python
class ScriptedModel:
    def __init__(self, replies: list[str]):
        self.replies = iter(replies)

    def invoke(self, prompt: str) -> str:
        return next(self.replies)

model = ScriptedModel([
    "UPI lets you pay money.",
    "FAIL: does not say UPI is instant or bank to bank or that it works 24x7.",
    "UPI is an instant bank to bank payment system from NPCI that works 24x7 using a UPI ID.",
    "PASS",
])

task = "Explain UPI in one sentence for a new user."
draft = model.invoke(task)
print("Draft 1:", draft)
critique = model.invoke(f"Critique this answer. Reply PASS or FAIL with reasons: {draft}")
print("Critique:", critique)
if not critique.startswith("PASS"):
    draft = model.invoke(f"{task}\nPrevious answer: {draft}\nFeedback: {critique}\nRewrite it.")
    print("Draft 2:", draft)
    print("Critique:", model.invoke(f"Critique this answer: {draft}"))
```

Output:

```text
Draft 1: UPI lets you pay money.
Critique: FAIL: does not say UPI is instant or bank to bank or that it works 24x7.
Draft 2: UPI is an instant bank to bank payment system from NPCI that works 24x7 using a UPI ID.
Critique: PASS
```

### 5.2 A slightly bigger example

A rule based critic with checkable criteria: a word limit and two required terms and a banned word. Each draft is checked and the specific problems are printed. These are exactly the lines a writer prompt would receive as feedback.

```python
def critique(text: str) -> list[str]:
    problems = []
    words = len(text.split())
    if words > 40:
        problems.append(f"too long: {words} words, limit is 40")
    for term in ["NPCI", "24x7"]:
        if term not in text:
            problems.append(f"must mention {term}")
    if "simply" in text.lower():
        problems.append("remove the word simply")
    return problems

drafts = [
    "UPI simply lets you send money from your phone.",
    "UPI is a payment system run by NPCI that lets you send money from your phone.",
    "UPI is an instant payment system run by NPCI that moves money between bank accounts 24x7.",
]
for round_no, draft in enumerate(drafts, start=1):
    problems = critique(draft)
    print(f"Round {round_no}: {'PASS' if not problems else problems}")
    if not problems:
        break
```

Output:

```text
Round 1: ['must mention NPCI', 'must mention 24x7', 'remove the word simply']
Round 2: ['must mention 24x7']
Round 3: PASS
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A content team ran every generated product description through a Reflection Agent before publishing. The critic checked length and required specifications and banned marketing claims. Traces showed that most drafts needed one revision at most and that a cap of three attempts kept the slowest requests within the latency budget. The criteria that failed most often were then moved into the writer's system prompt which cut the average number of attempts further.

---

## 6. Code Implementation

A complete Reflection Agent with a Module 19 structured critic. The critic returns a passed flag and a list of problems instead of free text so routing never depends on parsing words. It needs an OpenAI API key to run.

```python
from typing import TypedDict
from pydantic import BaseModel, Field
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

MAX_ATTEMPTS = 3

class Critique(BaseModel):
    passed: bool = Field(description="True only if every criterion is met")
    problems: list[str] = Field(description="One short line per failed criterion")

writer = ChatOpenAI(model="gpt-4o-mini", temperature=0.7)
critic = ChatOpenAI(model="gpt-4o-mini", temperature=0).with_structured_output(Critique)

CRITERIA = """1. At most 60 words.
2. Every fact is correct.
3. Uses no jargon without explaining it.
4. Answers the exact question asked."""

class State(TypedDict, total=False):
    task: str
    draft: str
    problems: list[str]
    passed: bool
    attempts: int

def draft_node(state: State) -> dict:
    if state.get("problems"):
        prompt = (
            f"Task: {state['task']}\nYour previous answer:\n{state['draft']}\n"
            "Fix only these problems and keep everything else:\n- " + "\n- ".join(state["problems"])
        )
    else:
        prompt = state["task"]
    return {"draft": writer.invoke(prompt).content, "attempts": state.get("attempts", 0) + 1}

def critique_node(state: State) -> dict:
    result = critic.invoke(
        f"Check the answer against these criteria:\n{CRITERIA}\n\nTask: {state['task']}\nAnswer:\n{state['draft']}"
    )
    return {"passed": result.passed, "problems": result.problems}

def route(state: State) -> str:
    if state["passed"] or state["attempts"] >= MAX_ATTEMPTS:
        return "done"
    return "revise"

builder = StateGraph(State)
builder.add_node("draft", draft_node)
builder.add_node("critique", critique_node)
builder.add_edge(START, "draft")
builder.add_edge("draft", "critique")
builder.add_conditional_edges("critique", route, {"revise": "draft", "done": END})
graph = builder.compile()
```

---

## 7. Libraries & Ecosystem

- StateGraph from Module 1 with add_conditional_edges from Module 4 for the bounded loop.
- with_structured_output from Module 19 for a critic that returns typed pass and problem fields.
- LangSmith tracing from Module 21 for attempt counts and the criteria that fail most.
- LangGraph's recursion_limit in the invoke config as a last line of defence if the attempt counter has a bug.
- Deterministic checks in plain Python such as word counts and required terms and regex rules which are free and never flaky.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Catches problems that written criteria can describe before they reach users.
- Feedback is specific so revisions are targeted instead of random rewrites.
- The attempt cap keeps cost and latency bounded.
- The traces show which criteria fail often and those can be moved into the writer's prompt.

### 8.2 Limitations

- Each extra round costs a critique call and a draft call. That is a direct trade-off against Module 27's cost goals.
- A model critiquing its own work with no outside signal is weak at finding its own reasoning errors. Research by Huang and others (2023) found that this kind of intrinsic self-correction can even make reasoning answers worse.
- A vague critique prompt either passes everything or fails everything and gives no useful signal.
- Revisions can make an answer worse so the agent must keep the best draft and not just the last.

### 8.3 Alternatives to consider

When output can be checked by running something such as tests or a schema validator or a calculator then use that objective check instead of an LLM critic. The Code Generation Pipeline later in this module does exactly that. For recovering from runtime failures rather than improving quality see the next topic Self-Healing Agent.

---

## 9. Best Practices

- Write explicit checkable criteria and put any rule that code can check into plain Python instead of a prompt.
- Return the critique as structured output with a passed flag and a problem list.
- Pass the previous draft and the exact problems to the writer so it fixes them instead of starting over.
- Use a different model or at least a different prompt and temperature 0 for the critic.
- Set the attempt cap from traced data and keep the best draft seen so far.

---

## 10. Real Company Usage

The Self-Refine paper by Madaan and others (2023) showed that letting a model give feedback on its own output and then refine it improved results on tasks such as dialogue responses and code readability without any extra training.

Reflexion by Shinn and others (2023) went further and stored verbal reflections about failed attempts as memory for the next try. It used test results as the outside signal for coding tasks. LangGraph's documentation includes tutorials for both a basic reflection loop and Reflexion.

The same research also shows the limit of the idea. When there is no outside signal a model often cannot find its own reasoning mistakes. In practice teams combine LLM critics with deterministic checks and reserve the loop for output where quality clearly justifies extra calls.

---

## 11. Hands-on Project

Here is a runnable Reflection Agent graph. A scripted writer stands in for the LLM and a rule based critic checks length and three required terms. The graph keeps the best draft seen so far. It runs twice: once with a cap of three attempts and once with a cap of two to show what happens when the cap is hit.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class ScriptedWriter:
    def __init__(self, drafts: list[str]):
        self.drafts = drafts
        self.calls = 0

    def invoke(self, prompt: str) -> str:
        draft = self.drafts[min(self.calls, len(self.drafts) - 1)]
        self.calls += 1
        return draft

def check(text: str) -> list[str]:
    problems = []
    words = len(text.split())
    if words > 40:
        problems.append(f"too long: {words} words")
    for term in ["NPCI", "24x7", "bank account"]:
        if term not in text:
            problems.append(f"must mention {term}")
    return problems

class State(TypedDict, total=False):
    task: str
    draft: str
    problems: list[str]
    passed: bool
    attempts: int
    best_draft: str
    best_score: int

def build(writer: ScriptedWriter, max_attempts: int):
    def draft_node(state: State) -> dict:
        feedback = "\n".join(state.get("problems", []))
        draft = writer.invoke(f"{state['task']}\nFix: {feedback}")
        return {"draft": draft, "attempts": state.get("attempts", 0) + 1}

    def critique_node(state: State) -> dict:
        problems = check(state["draft"])
        update = {"problems": problems, "passed": not problems}
        if len(problems) < state.get("best_score", 99):
            update |= {"best_draft": state["draft"], "best_score": len(problems)}
        print(f"  attempt {state['attempts']}: {problems or 'PASS'}")
        return update

    def route(state: State) -> str:
        return "done" if state["passed"] or state["attempts"] >= max_attempts else "revise"

    builder = StateGraph(State)
    builder.add_node("draft", draft_node)
    builder.add_node("critique", critique_node)
    builder.add_edge(START, "draft")
    builder.add_edge("draft", "critique")
    builder.add_conditional_edges("critique", route, {"revise": "draft", "done": END})
    return builder.compile()

DRAFTS = [
    "UPI lets you send money from your phone.",
    "UPI is a payment system run by NPCI that lets you send money from your phone to any bank account.",
    "UPI is an instant payment system run by NPCI that moves money between any two bank accounts 24x7.",
]
task = "Explain UPI in one sentence for a new user."

for cap in [3, 2]:
    print(f"max_attempts={cap}")
    result = build(ScriptedWriter(DRAFTS), cap).invoke({"task": task})
    print(f"  passed={result['passed']} attempts={result['attempts']}")
    print(f"  returned: {result['best_draft']}")
```

Output:

```text
max_attempts=3
  attempt 1: ['must mention NPCI', 'must mention 24x7', 'must mention bank account']
  attempt 2: ['must mention 24x7']
  attempt 3: PASS
  passed=True attempts=3
  returned: UPI is an instant payment system run by NPCI that moves money between any two bank accounts 24x7.
max_attempts=2
  attempt 1: ['must mention NPCI', 'must mention 24x7', 'must mention bank account']
  attempt 2: ['must mention 24x7']
  passed=False attempts=2
  returned: UPI is a payment system run by NPCI that lets you send money from your phone to any bank account.
```

With a cap of three the third draft passes and is returned. With a cap of two the loop stops after the second draft and returns it as the best attempt with passed set to False. Your API layer can use that flag to show a warning or send the answer for human review. Swap ScriptedWriter for a ChatOpenAI call and check for an LLM critic as in section 6 to run it for real.

---

## 12. Production Tips & Debugging

- Log attempts and the problem list for every request so Module 21's dashboards show pass rate per attempt.
- If almost every request passes on the first attempt then the critic is too lenient or the loop is not needed.
- If many requests hit the cap then fix the writer's prompt or the criteria before raising the cap.
- Set recursion_limit in the invoke config as a safety net in case the attempt counter is broken.
- Return passed and attempts with the answer so callers can treat capped answers differently.

> **Common mistake**
> 
> Writing a critique prompt that almost always replies PASS. The loop then adds cost on every request and improves nothing. Test the critic on known bad drafts and make sure it fails them before you trust it.

---

## 13. Summary

A Reflection Agent wires Module 17's reflection mechanic into a complete graph. A writer drafts and a structured critic checks explicit criteria and a bounded loop revises until the draft passes or the attempt cap is reached.

- Checkable criteria and structured critique output are what make the loop reliable.
- Keep the best draft and return the passed flag so callers know when the cap was hit.
- Self-critique without an outside signal is weak at catching reasoning errors so prefer objective checks where they exist.
- The next topic Self-Healing Agent handles a different problem: recovering from runtime failures rather than improving output quality.

