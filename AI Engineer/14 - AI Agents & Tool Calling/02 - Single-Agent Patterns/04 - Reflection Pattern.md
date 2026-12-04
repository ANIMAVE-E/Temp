# Reflection Pattern

*AI Engineer › AI Agents & Tool Calling › Single-Agent Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/reflection-pattern

The previous lesson covered Plan-and-Execute where an agent commits to a full plan before carrying out any of its steps. This lesson covers the Reflection Pattern where an agent takes its own output a draft answer or a draft plan and reviews it critically before showing it to anyone catching weak reasoning and gaps that would otherwise ship as the final answer.

![A diagram showing a generator writing a draft a critic reviewing it and the draft looping back for revision until it is good enough](../images/reflection-pattern/1785915127947-81598015.png)

*Reflection adds a critic step that reviews the generator's own output before it becomes final.*

---

## 1. Introduction

### 1.1 What is it?

The Reflection Pattern has an agent produce a draft then run a separate pass sometimes the same model with a different prompt sometimes a distinct critic model that reviews the draft against some standard of quality. If the critique finds problems the agent revises the draft using that feedback. This can repeat for one round or several before the final answer is returned.

### 1.2 Why does it exist?

A model's first attempt at a hard task is often good but not great missing an edge case skipping a step or stating something slightly wrong. Asking the same generation process to also judge its own first draft in the same pass rarely catches these issues because the model has no separate vantage point. Reflection exists because a second dedicated critique pass looking at the draft rather than generating it catches mistakes generation alone misses.

### 1.3 Why should you learn it?

Reflection is one of the simplest highest-leverage patterns for improving agent output quality and it shows up inside coding agents writing assistants and research tools. Learning it means learning how to design a critic prompt that actually finds real problems and how to decide when a second pass is worth the extra latency and cost.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **A Writer's First Draft and Their Editor**
> 
> A journalist rarely files their first draft. They write it set it aside then reread it with a critical eye or hand it to an editor who flags weak arguments missing sources and unclear sentences. The published article is the result of that review cycle not the first draft straight off the keyboard.

### 2.2 Business problem

> 💡 **First-Draft Answers Were Good but Not Reliable**
> 
> Teams shipping AI writing and coding assistants found that single-pass outputs were often plausible but wrong in small costly ways: a missed edge case in code an unsupported claim in a report. Regenerating from scratch did not reliably fix this since the same weaknesses tended to reappear.

### 2.3 Why this concept is needed

> 💡 **Generation and Judgment Are Different Skills**
> 
> A model in the middle of generating an answer is focused on producing plausible next tokens not auditing what it already wrote. Reflection is needed because judging a finished draft against explicit criteria is a different task from writing it and separating the two makes both work better.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Generator | The model call that produces the initial draft output |
| Critic | The model call or separate model that reviews the draft and lists problems |
| Draft | An intermediate output not yet shown to the user |
| Critique | The structured feedback the critic returns listing specific weaknesses |
| Revision | A new draft produced by the generator after incorporating the critique |
| Rubric | The explicit criteria the critic checks the draft against |

### 3.2 Fundamental principles

Reflection works best when the critique is specific and checked against an explicit rubric not a vague request to find problems. A critic prompt that asks is this accurate is this complete is this clear produces sharper feedback than one that just asks is this good. The revision step should also be given the critique directly not asked to guess what might be wrong.

![A diagram comparing an agent that returns its answer as is against one that runs a critic pass and produces an improved answer](../images/reflection-pattern/1785915129806-220489098.png)

*A dedicated critic pass catches problems that generation focused on producing an answer tends to miss.*

### 3.3 Important components

- Generator prompt: produces the first draft from the task
- Critic prompt: reviews the draft against a rubric and lists concrete issues
- Revision prompt: asks the generator to fix the draft using the critique
- Stopping condition: decides whether another round of reflection is worth running
- Rubric: the explicit standard accuracy completeness clarity the critic checks against
- Draft history: the record of drafts and critiques across rounds useful for debugging

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **From Draft to Reviewed Answer**
> 
> - The generator produces a first draft in response to the task.
> - The draft is passed to a critic a separate prompt or model along with a rubric describing what a good answer looks like.
> - The critic returns a structured critique listing specific weaknesses not just a pass or fail judgment.
> - If the critique finds real issues the generator revises the draft addressing each point raised.
> - The revised draft can be sent through the critic again for another round or accepted as final.
> - A stopping condition a fixed round count or a quality threshold decides when to stop reflecting.
> - The final reviewed draft is returned to the user.

### 4.2 Internal processing

Internally the critic call is usually given both the original task and the draft so it can judge relevance as well as quality not just check the draft in isolation. Many implementations ask the critic to output a structured list of issues each with a severity so the revision step can prioritize fixing the most serious problems first if it cannot address everything.

![A flowchart showing a generator producing a draft a critic checking it against a quality bar and a revision loop that repeats until the draft passes](../images/reflection-pattern/1785915131367-793142784.png)

*The critic's structured notes are what the generator actually revises against not a vague sense of dissatisfaction.*

### 4.3 Data flow

Data flows in three stages: generate a draft critique that draft against a rubric revise the draft using the critique. Each stage passes forward a clean artifact the draft or the critique that keeps the pattern easy to trace even across multiple rounds.

![A diagram showing three stages: generate critique revise flowing from a draft to an improved answer](../images/reflection-pattern/1785915133801-550128877.png)

*Generate critique revise: a tight loop that turns a rough draft into a checked one.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A production reflection system has a generator producing a draft a critic scoring it against a rubric a gate deciding whether the draft passes and a loop back to the generator when it does not. The rubric itself is often built the same way evaluation pipelines are built that is exactly what the AI Safety and Evaluation category covers using scoring criteria to judge model output automatically.

![An end-to-end architecture diagram showing a generator a critic checking a draft against a rubric a pass or fail gate and a loop back to the generator on failure](../images/reflection-pattern/1785915135494-14223607.png)

*The rubric gate is what turns a vague notion of quality into a concrete pass or fail decision.*

### 5.2 Component interaction

- Next lesson Self-Correction Pattern narrows this idea to fixing concrete verifiable errors like failing tests or wrong facts rather than general quality review
- The Prompting and APIs category covers how to write a critic prompt that returns consistent structured feedback
- The Orchestration Frameworks category covers how LangGraph and similar tools implement the generate critique revise loop as a graph with a conditional edge

### 5.3 Scalability considerations

Each reflection round roughly doubles the number of model calls for that task so unlimited rounds get expensive fast. Most production systems cap reflection at two or three rounds and fall back to the best draft seen so far if the quality bar is never fully met.

### 5.4 Where it fits in production

Reflection fits well in writing assistants code review agents and report generators anywhere output quality matters more than raw latency. It fits poorly in latency-sensitive chat replies where a single good-enough draft sent immediately usually beats a slower more polished one.

---

## 6. Examples

### 6.1 Beginner example

A student asks an agent to write a short bio. The generator writes a draft the critic notices it is missing the person's most recent role and the generator revises to include it.

### 6.2 Intermediate example

A developer asks an agent to write a function. The generator writes code the critic checks it against a rubric covering edge cases and error handling flags a missing null check and the generator adds it in the revision.

Here is what the critic actually receives and returns in that example. The rubric is short and checkable and the critique comes back as structured data the revision step can act on.

```text
CRITIC PROMPT
You are reviewing a Python function written for this task:
"Return the average order value from a list of order amounts."

Check it against this rubric:
1. Handles an empty list without crashing.
2. Handles None values inside the list.
3. Has a clear name and a docstring.
Return JSON with passed (true or false) and a list of issues.

CRITIC OUTPUT
{
  "passed": false,
  "issues": [
    {"problem": "Divides by len(orders) so an empty list raises ZeroDivisionError", "severity": "high"},
    {"problem": "No docstring", "severity": "low"}
  ]
}
```

The revision prompt gets the original code plus these two issues. The high severity issue is fixed first. A vague prompt such as is this code good would most likely have replied that it looks fine.

### 6.3 Real-world production example

> 💡 **Reviewing Generated Legal Summaries**
> 
> A legal tech company's agent drafts a summary of a contract then runs a critic pass that checks the summary against the rubric of covering every obligation and every deadline mentioned in the source document. Summaries that miss a clause get flagged and revised automatically before a human reviewer ever sees them cutting review time significantly.

---

## 7. Code Implementation

### 7.1 Complete implementation

```python
# A minimal Reflection agent using mock generator and critic functions.
# Two roles: generate() produces a draft, critique() reviews it against
# a simple rubric, and revise() applies the critique.

from dataclasses import dataclass, field


@dataclass
class ReflectionAgent:
    max_rounds: int = 3
    history: list = field(default_factory=list)

    def generate(self, task: str) -> str:
        # In production this is an LLM call. Here we return a
        # deliberately incomplete draft so the critic has something
        # real to catch.
        return f"Summary of {task}: covers the main point only."

    def critique(self, task: str, draft: str) -> list:
        # In production this is a critic LLM call against a rubric.
        # Here we check a simple rule: the draft should mention
        # "details" to count as complete.
        issues = []
        if "details" not in draft:
            issues.append("Draft is missing supporting details.")
        if len(draft) < 40:
            issues.append("Draft is too short to be useful.")
        return issues

    def revise(self, draft: str, issues: list) -> str:
        # In production this is an LLM call given the draft and the
        # critique, asked to produce an improved draft.
        if not issues:
            return draft
        return draft + " Added supporting details to address the review notes."

    def run(self, task: str) -> str:
        draft = self.generate(task)
        for round_num in range(1, self.max_rounds + 1):
            issues = self.critique(task, draft)
            self.history.append((round_num, draft, issues))
            if not issues:
                break
            draft = self.revise(draft, issues)
        return draft


if __name__ == "__main__":
    agent = ReflectionAgent()
    task = "the quarterly sales report"
    final_draft = agent.run(task)

    print(f"Task: {task}\n")
    for round_num, draft, issues in agent.history:
        print(f"Round {round_num}: {draft}")
        print(f"  Issues found: {issues if issues else 'none'}")
    print(f"\nFinal draft: {final_draft}")

```

Running the mock version prints two rounds. Round 1 is flagged as missing supporting details. Round 2 has no issues so the loop stops early and the revised draft is returned.

The same loop with a real model looks like this. It uses the OpenAI Python SDK Responses API and a Pydantic model so the critique always comes back as structured data instead of free text. You need an OPENAI_API_KEY to run it and any chat model your account can access works in place of the one named here.

```python
from typing import Literal

from openai import OpenAI
from pydantic import BaseModel

client = OpenAI()
MODEL = "gpt-5-mini"

RUBRIC = """Check the draft against these rules:
1. Every claim is supported by the facts given in the task.
2. Every requirement in the task is covered.
3. It is under 120 words and easy to read."""


class Issue(BaseModel):
    problem: str
    severity: Literal["high", "medium", "low"]


class Critique(BaseModel):
    passed: bool
    issues: list[Issue]


def generate(task: str) -> str:
    response = client.responses.create(model=MODEL, input=task)
    return response.output_text


def critique(task: str, draft: str) -> Critique:
    response = client.responses.parse(
        model=MODEL,
        instructions="You are a strict reviewer. " + RUBRIC,
        input=f"Task:\n{task}\n\nDraft:\n{draft}",
        text_format=Critique,
    )
    return response.output_parsed


def revise(task: str, draft: str, review: Critique) -> str:
    notes = "\n".join(f"- [{i.severity}] {i.problem}" for i in review.issues)
    response = client.responses.create(
        model=MODEL,
        input=(
            f"Task:\n{task}\n\nDraft:\n{draft}\n\n"
            f"Fix every issue below and return only the new draft.\n{notes}"
        ),
    )
    return response.output_text


def reflect(task: str, max_rounds: int = 3) -> str:
    draft = generate(task)
    for _ in range(max_rounds):
        review = critique(task, draft)
        if review.passed:
            break
        draft = revise(task, draft, review)
    return draft


if __name__ == "__main__":
    task = (
        "Write a 3 line bio for Priya. Facts: backend engineer at a Pune fintech "
        "since 2022. Before that 2 years at an IT services firm. Leads the payments team."
    )
    print(reflect(task))

```

### 7.2 Code explanation

- generate() produces the first draft from the task standing in for the generator LLM call
- critique() checks the draft against a simple rubric and returns a list of specific issues
- revise() applies the critique to produce an improved draft standing in for the generator's revision call
- run() loops generate critique revise up to max_rounds stopping early once no issues remain
- history stores every round's draft and issues useful for debugging why a final answer looks the way it does
- In the real model version critique() uses responses.parse with text_format=Critique so the reply is validated into a Pydantic object with passed and issues
- revise() receives the issues as a bulleted list with severities so the model knows exactly what to fix
- reflect() is the same capped loop as run() in the mock version

### 7.3 Best coding practices

- Keep the critic's rubric explicit and specific since vague criteria produce vague unhelpful critiques
- Always cap the number of reflection rounds to bound cost and latency
- Persist the full history of drafts and critiques not just the final answer for debugging and auditing
- Fall back to the best draft seen so far if the quality bar is never fully met rather than looping forever

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph tutorials for reflection and Reflexion style agents built as a generate critique revise graph
- DSPy's dspy.Refine and dspy.BestOfN modules which rerun a module and keep the output that scores best on a reward function (they replace the older dspy.Assert and dspy.Suggest)
- LlamaIndex's refine response mode which improves an answer step by step as more context is read

### 8.2 Frameworks

- LangGraph for building an explicit generate critique revise graph with a conditional edge that decides whether to loop
- AutoGen and its successor Microsoft Agent Framework for a two-agent writer and reviewer conversation
- CrewAI for assigning a dedicated reviewer role to a crew

### 8.3 Tools

- Structured output schemas to keep critiques machine-readable
- Evaluation frameworks like Ragas or DeepEval to build the rubric the critic checks against
- Tracing tools to inspect each round of a reflection loop

### 8.4 When to use each

- Use a two-agent generator and critic setup when the critique benefits from a genuinely different persona or model
- Use a single-model two-prompt loop like the code above when cost matters more than critique diversity
- Use an evaluation framework's scoring functions as the rubric when the criteria are well-defined and testable

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches quality issues a single generation pass misses
- Produces a readable critique that helps debug why an answer improved
- Works on any output type: text code plans

### 9.2 Drawbacks

- Doubles or triples the model calls per task
- A weak critic can approve a flawed draft just as easily as a weak generator can write one
- Adds latency that is not always acceptable for real-time use cases
- Research such as Large Language Models Cannot Self-Correct Reasoning Yet (Huang et al. 2023) found that asking a model to review its own reasoning with no outside signal often fails to improve answers and can even turn right answers into wrong ones. Reflection works best when the rubric is concrete or the critic has extra information such as source documents test results or a stronger model

### 9.3 Trade-offs

- More reflection rounds tend to improve quality but with diminishing returns after the first one or two
- A stricter rubric catches more issues but also triggers more sometimes unnecessary revision rounds

### 9.4 Common mistakes

- Using the same prompt with no distinct rubric for both generation and critique that produces a weak repetitive critique
- Letting reflection loop with no round cap
- Ignoring the critique's severity and treating every flagged issue as equally important

---

## 10. Best Practices

### 10.1 Industry standards

- Write the critic's rubric as explicit checkable criteria not open-ended judgment
- Log every draft and critique pair for later review

### 10.2 Optimization techniques

- Skip the critic pass entirely for low-stakes low-risk tasks to save cost
- Batch critique calls when reviewing many drafts at once

### 10.3 Performance recommendations

- Cap reflection at two or three rounds for most production use cases
- Use a smaller model for the critic when the rubric is simple and rule-based

---

## 11. Real Company Usage

### 11.1 Self-Refine research

The Self-Refine paper (Madaan et al. 2023) showed one model generating an output then giving feedback on it and then refining it in a loop. Across tasks such as code optimisation dialogue replies and maths reasoning the refined outputs were preferred over single-pass outputs in most of their tests. This is the cleanest public description of the pattern taught in this lesson.

### 11.2 Reflexion research

Reflexion (Shinn et al. 2023) extended the idea to agents. After a failed attempt the agent writes a short verbal reflection on what went wrong and stores it in memory for the next attempt. It reported large gains on coding benchmarks like HumanEval because the reflection was grounded in real test failures.

### 11.3 LangChain and LangGraph

LangChain has published reflection agent tutorials that build the generate critique revise loop in LangGraph with a conditional edge that ends after a fixed number of rounds. Many teams start their own reflection agents from these examples.

### 11.4 Anthropic

Anthropic's prompt engineering guidance recommends chaining prompts so that Claude reviews its own draft in a separate call before the result is used. This is reflection as a prompt chaining habit rather than a framework feature.

### 11.5 GitHub

GitHub Copilot code review acts as an automated critic on pull requests. It leaves review comments that the author then fixes. The same generator then critic then revision shape appears with a human or coding agent doing the revision.

### 11.6 Andrew Ng's agentic design patterns

In 2024 Andrew Ng named reflection as one of four core agentic design patterns alongside tool use planning and multi-agent collaboration. That framing is a big reason the term is now standard in agent engineering.

### 11.7 Production architecture

### These examples share the same shape covered in section 5: a generator producing a draft a critic scoring it against explicit criteria or real feedback and a gate that only lets a draft through once it clears the bar or the round limit is reached.

These systems share the same shape covered in section 5: a generator producing a draft a critic scoring it against explicit criteria and a gate that only lets a draft through once it clears the bar.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a writing assistant that drafts a short article then runs a critic pass checking the draft against a rubric covering clarity factual grounding and completeness revising until it passes or a round limit is hit.

### 12.2 Step-by-step implementation

1. Write a generator prompt that drafts an article from a topic and a few source facts
2. Write a critic prompt that checks the draft against a rubric of clarity grounding and completeness
3. Have the critic return a structured list of issues each with a severity
4. Write a revision prompt that takes the draft and the issues and produces an improved draft
5. Add a round limit and a fallback that returns the best draft seen if the limit is reached
6. Log every round's draft and critique for later review

### 12.3 Production-ready approach

In production store the rubric as a versioned config rather than hardcoding it in the prompt so criteria can be tuned and tested without redeploying the agent's code.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- A critic that always approves the draft providing no real signal
- A revision step that ignores the critique and produces a near-identical draft

### 13.2 Debugging techniques

- Diff each draft against the previous round to confirm the revision actually changed something
- Manually review a sample of critiques to check they are specific and grounded in the rubric

### 13.3 Monitoring

- Track the average number of rounds per task since a rising average often signals a harder task mix or a stricter rubric
- Track the pass rate on the first round to measure baseline generator quality

### 13.4 Logging

- Log every draft critique and revision with a round number and a shared run ID
- Log the final round count and whether the draft passed or hit the round limit

### 13.5 Security

- Make sure the critic does not leak sensitive rubric details into the final user-facing answer
- Sanitize any draft content before logging it if it may contain sensitive user data

### 13.6 Cost optimization

- Use a cheaper model for the critic pass when the rubric is simple and rule-based
- Skip reflection for tasks below a certain risk or complexity threshold

---

## 14. Summary

### 14.1 Key takeaways

- Reflection separates generating an answer from judging it
- A specific rubric produces a far more useful critique than an open-ended one
- Reflection rounds should always be capped to control cost

### 14.2 Important points to remember

- The critic pass is only as good as the rubric it checks against
- Reflection trades latency and cost for higher output quality
- The next lesson Self-Correction Pattern narrows this same idea to fixing concrete verifiable errors rather than general quality review.

### 14.3 Quick revision

The Reflection Pattern means generating a draft critiquing it against an explicit rubric and revising it before returning a final answer. It catches problems a single generation pass misses at the cost of extra model calls and latency. The next lesson Self-Correction Pattern looks at a tighter version of this loop focused on detecting and fixing concrete verifiable errors.

---

![A diagram pointing from this lesson Reflection Pattern to the next lesson Self-Correction Pattern](../images/reflection-pattern/1785915137147-896887591.png)

*Next up: narrowing reflection to concrete verifiable errors.*

