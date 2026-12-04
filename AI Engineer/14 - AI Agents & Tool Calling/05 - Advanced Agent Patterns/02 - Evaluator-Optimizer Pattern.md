# Evaluator-Optimizer Pattern

*AI Engineer › AI Agents & Tool Calling › Advanced Agent Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/evaluator-optimizer-pattern

The previous topic the Router Pattern covered sending each request to the specialist best suited to handle it. Once a request reaches its handler a new question comes up: how do we make sure that handler's output is actually good before we return it? The Evaluator-Optimizer Pattern answers that by adding a scoring and revision loop around generation instead of shipping the first draft an LLM produces.

![A generator drafts an answer an evaluator scores it against criteria and an optimizer revises the draft until it passes](../images/evaluator-optimizer-pattern/1785915164113-212209165.png)

*The evaluator-optimizer loop refines output until it meets quality criteria*

---

## 1. Introduction

### 1.1 What is it?

The evaluator-optimizer pattern pairs a generator an LLM call that produces a first draft with an evaluator a second call that scores that draft against explicit criteria. If the draft fails an optimizer step revises it using the evaluator's feedback and the cycle repeats until the draft passes or a maximum number of attempts is reached.

### 1.2 Why does it exist?

A single LLM call has no built-in way to check its own work against a standard. Teams noticed that asking a model to critique and improve a draft in a separate step catches mistakes the original generation missed the same way a human writer benefits from a second pass or an editor. The pattern exists to formalize that self-correction step into a repeatable loop.

### 1.3 Why should you learn it?

This pattern is one of the most reliable ways to raise output quality without switching to a more expensive model. It shows up anywhere correctness or polish matters more than raw speed from code generation to long-form writing to structured data extraction.

---

## 2. Real-World Story and Problem It Solves

### 2.1 Real-life example

> 💡 **A code generation tool that shipped broken functions**
> 
> A team built a tool that generated Python functions from natural language descriptions. About one in five outputs had a subtle bug an off-by-one error or a missing edge case. They added an evaluator step that ran the generated code against a few test cases and an optimizer step that fixed failures using the test output as feedback. The bug rate dropped sharply because the model got a second focused attempt with concrete failure information instead of guessing blind.

### 2.2 Business problem

> 💡 **First-draft quality is not good enough for customer-facing content**
> 
> Companies generating customer-facing text contracts marketing copy product descriptions cannot afford to ship whatever an LLM produces on the first try. Manual review does not scale to the volume LLMs can generate. An automated evaluator-optimizer loop catches many quality issues before a human ever sees the output cutting review time while keeping quality high.

### 2.3 Why this concept is needed

> 💡 **Generation and judgment are different skills**
> 
> Asking a model to write something and asking it to judge whether that writing meets a bar are genuinely different tasks and separating them into distinct calls with distinct prompts produces better results than asking one call to do both at once. The evaluator-optimizer pattern formalizes this separation into a loop instead of hoping one shot gets it right.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Generator | The LLM call that produces the initial draft output |
| Evaluator | The LLM call or function that scores a draft against defined criteria |
| Optimizer | The step that revises a failing draft using the evaluator's feedback |
| Criteria | The explicit rules or rubric the evaluator checks the draft against |
| Iteration limit | The maximum number of generate-evaluate-optimize cycles allowed |
| Pass threshold | The score or condition a draft must meet to be accepted as final |

### 3.2 Fundamental principles

The core principle is that quality control works better as a separate explicit step than as an implicit hope baked into a single generation call. The evaluator should have clear specific criteria vague standards like be good produce vague unhelpful feedback. The optimizer should receive the evaluator's specific complaints not just a pass or fail signal so it knows exactly what to fix rather than regenerating from scratch.

![A single pass generation compared with an evaluator-optimizer loop that checks and refines output](../images/evaluator-optimizer-pattern/1785915166323-741246066.png)

*Single-pass generation versus the evaluator-optimizer loop*

### 3.3 Important components

- A generator prompt focused purely on producing a first draft
- An evaluator prompt or function with explicit checkable criteria
- An optimizer prompt that takes the draft plus specific feedback and produces a revision
- A loop controller that tracks iteration count and enforces a maximum
- A pass threshold that defines when a draft is good enough to return
- A fallback path for when the maximum iterations is reached without passing

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **How the evaluator-optimizer loop actually runs**
> 
> - The generator receives the task and produces an initial draft.
> - The evaluator reads the draft and scores it against the defined criteria.
> - If the draft meets the pass threshold it becomes the final output and the loop ends.
> - If the draft fails the evaluator records specific reasons for the failure.
> - The optimizer receives the draft plus the evaluator's specific feedback and produces a revised draft.
> - The revised draft goes back to the evaluator for another scoring pass.
> - This repeats until the draft passes or the iteration limit is reached at which point the best attempt is returned with a flag.

### 4.2 Internal processing

Internally each pass through the loop is one or two separate LLM calls with different system prompts one framed as write this the other framed as check this against these rules. Keeping the evaluator's prompt narrow and rule-based rather than open-ended makes its judgments far more consistent across different drafts.

![A draft is generated evaluated against criteria revised by an optimizer if it fails and looped until it passes or the iteration limit is hit](../images/evaluator-optimizer-pattern/1785915168677-871741573.png)

*Step by step flow through the evaluator-optimizer loop*

### 4.3 Data flow

Data flows through three stages in this pattern. The generator turns a task description into a candidate draft. The evaluator turns that draft plus the criteria into a pass or fail decision with specific reasons. The optimizer turns the failing draft plus those reasons into an improved draft closing the loop.

![The evaluator-optimizer pattern breaks down into a generator an evaluator and an optimizer](../images/evaluator-optimizer-pattern/1785915170682-423041947.png)

*The three core building blocks of the evaluator-optimizer pattern*

---

## 5. Architecture and System Design

### 5.1 Architecture diagram

In production a request often passes through a router the pattern from the previous lesson before reaching a generator agent. The generator's draft goes to an evaluator agent that either approves it or sends it to an optimizer agent for revision looping back to the evaluator. Generators frequently rely on the tool calling patterns covered earlier in this course and every accepted output is logged with its quality score.

![A client request passes through a router and a generator then loops between an evaluator and an optimizer before returning a final response](../images/evaluator-optimizer-pattern/1785915173111-751766616.png)

*End to end architecture of an evaluator-optimizer system*

### 5.2 Component interaction

- The loop controller sends the task to the generator and stores the draft in shared state along with an attempt counter.
- The evaluator receives the draft and the rubric. It never sees the generator's prompt so its judgment stays independent. It returns a pass flag plus a list of specific problems.
- On a fail the controller passes the draft and the problem list to the optimizer. On a pass it returns the draft straight away.
- Wherever a check can be done by code such as running tests counting characters or validating JSON the evaluator calls that code instead of an LLM.
- The controller keeps the best scoring draft seen so far. If the limit is reached it returns that draft with a failed flag so a human or fallback path can take over.

### 5.3 Scalability considerations

Each iteration of the loop costs an additional evaluator call and when it fails an additional optimizer call so cost and latency scale with how often drafts fail on the first attempt. Setting a sensible iteration limit and tracking average iterations per request keeps runaway loops from silently driving up cost.

### 5.4 Where it fits in production

This pattern sits directly after generation and before the response is returned to the user acting as an automated quality gate. It is especially common in pipelines producing code structured data or long-form content where a wrong or sloppy first draft is expensive to let through.

---

## 6. Examples

### 6.1 Beginner example

A beginner example asks a generator to write a one-sentence product description then an evaluator checks whether it is under twenty words and mentions the product name. If either check fails an optimizer rewrites the sentence to fix the specific issue. Plain functions stand in for the LLM calls here.

```python
def generate(product):
    return f"Meet the {product}, a lightweight laptop bag with padded sleeves, water resistant fabric and a lifetime warranty for students and office goers."

def evaluate(text, product):
    problems = []
    if len(text.split()) >= 20:
        problems.append("must be under 20 words")
    if product not in text:
        problems.append("must mention the product name")
    return problems

def optimize(text, problems):
    if "must be under 20 words" in problems:
        text = ",".join(text.split(",")[:2]) + "."
    return text

product = "Trekker 2"
draft = generate(product)
for attempt in range(1, 4):
    problems = evaluate(draft, product)
    print(f"attempt {attempt}: {len(draft.split())} words, problems={problems}")
    if not problems:
        break
    draft = optimize(draft, problems)
print("final:", draft)
```

Output:

```text
attempt 1: 23 words, problems=['must be under 20 words']
attempt 2: 11 words, problems=[]
final: Meet the Trekker 2, a lightweight laptop bag with padded sleeves.
```

### 6.2 Intermediate example

An intermediate example generates SQL queries from natural language evaluates them by actually running them against a test database and checking for errors and feeds any error message back to the optimizer so it can fix the exact problem rather than guessing at what went wrong. The generator below makes a typical mistake by writing the reserved word order as the table name.

```python
import sqlite3

db = sqlite3.connect(":memory:")
db.execute("CREATE TABLE orders (id INTEGER, city TEXT, amount REAL)")
db.executemany("INSERT INTO orders VALUES (?, ?, ?)", [(1, "Pune", 450.0), (2, "Delhi", 1200.0), (3, "Pune", 800.0)])

def generate(question):
    return "SELECT city, SUM(amount) FROM order GROUP BY city"

def evaluate(sql):
    try:
        rows = db.execute(sql).fetchall()
        return True, rows
    except sqlite3.Error as err:
        return False, str(err)

def optimize(sql, error):
    if "near \"order\"" in error:
        return sql.replace("FROM order ", "FROM orders ")
    return sql

sql = generate("Total order amount per city")
for attempt in range(1, 4):
    ok, result = evaluate(sql)
    print(f"attempt {attempt}: {sql}")
    print(f"  -> {'rows ' + str(result) if ok else 'error: ' + result}")
    if ok:
        break
    sql = optimize(sql, result)
```

Output:

```text
attempt 1: SELECT city, SUM(amount) FROM order GROUP BY city
  -> error: near "order": syntax error
attempt 2: SELECT city, SUM(amount) FROM orders GROUP BY city
  -> rows [('Delhi', 1200.0), ('Pune', 1250.0)]
```

The evaluator here is not an LLM at all. The database itself is the judge and its error message is exactly the kind of specific feedback an optimizer needs.

### 6.3 Real-world production example

> 💡 **Automated contract clause generation**
> 
> A legal tech company generates draft contract clauses with an LLM then runs them through an evaluator checking for required legal terms ambiguous language and formatting consistency. Failing clauses go through an optimizer that rewrites them using the evaluator's specific flags. Only clauses that pass every check reach a human reviewer cutting reviewer workload significantly.

---

## 7. Code Implementation

### 7.1 Complete implementation

This version simulates the three LLM calls with plain Python so it runs without an API key. It checks a marketing headline against three explicit rules and keeps the best draft in case the limit is reached.

```python
BANNED_WORDS = {"best", "guaranteed", "cheapest"}


class EvaluatorOptimizer:
    def __init__(self, product, max_iterations=3, max_chars=60):
        self.product = product
        self.max_iterations = max_iterations
        self.max_chars = max_chars

    def generate_draft(self, description):
        return f"The best and cheapest {description} every morning guaranteed"

    def evaluate(self, draft):
        problems = []
        if len(draft) > self.max_chars:
            problems.append(f"too long: {len(draft)} chars, limit is {self.max_chars}")
        if self.product.lower() not in draft.lower():
            problems.append(f"missing product name '{self.product}'")
        used = sorted(w for w in BANNED_WORDS if w in draft.lower().split())
        if used:
            problems.append(f"banned words used: {', '.join(used)}")
        score = 3 - len(problems)
        return score, problems

    def optimize(self, draft, problems):
        words = [w for w in draft.split() if w.lower() not in BANNED_WORDS and w.lower() != "and"]
        draft = " ".join(words)
        if any(p.startswith("missing product") for p in problems):
            draft = f"{self.product}: {draft}"
        while len(draft) > self.max_chars:
            draft = draft.rsplit(" ", 1)[0]
        return draft

    def run(self, description):
        draft = self.generate_draft(description)
        best = (-1, draft)
        history = []
        for attempt in range(1, self.max_iterations + 1):
            score, problems = self.evaluate(draft)
            history.append((attempt, score, problems))
            if score > best[0]:
                best = (score, draft)
            if not problems:
                return {"final": draft, "passed": True, "attempts": attempt, "history": history}
            draft = self.optimize(draft, problems)
        return {"final": best[1], "passed": False, "attempts": self.max_iterations, "history": history}


if __name__ == "__main__":
    loop = EvaluatorOptimizer(product="Chai Box")
    result = loop.run("hot masala chai at your desk")
    for attempt, score, problems in result["history"]:
        print(f"attempt {attempt}: score {score}/3 {problems}")
    print(f"final: {result['final']!r} passed={result['passed']}")
```

Output:

```text
attempt 1: score 0/3 ['too long: 75 chars, limit is 60', "missing product name 'Chai Box'", 'banned words used: best, cheapest, guaranteed']
attempt 2: score 3/3 []
final: 'Chai Box: The hot masala chai at your desk every morning' passed=True
```

With a real model each method becomes an API call. The sketch below uses the OpenAI Python SDK and its Responses API. The evaluator uses structured output so it returns a typed verdict instead of free text. It needs an OPENAI_API_KEY to run.

```python
from openai import OpenAI
from pydantic import BaseModel

client = OpenAI()
MODEL = "gpt-5-mini"

RUBRIC = """Check the headline against these rules:
1. At most 60 characters.
2. Contains the product name exactly.
3. Does not use the words best, guaranteed or cheapest.
4. Makes one concrete benefit clear."""


class Verdict(BaseModel):
    passed: bool
    problems: list[str]


def generate(task):
    response = client.responses.create(
        model=MODEL,
        instructions="You write short marketing headlines.",
        input=task,
    )
    return response.output_text


def evaluate(task, draft):
    response = client.responses.parse(
        model=MODEL,
        instructions="You are a strict reviewer. Judge only against the rubric.\n" + RUBRIC,
        input=f"Task: {task}\nHeadline: {draft}",
        text_format=Verdict,
    )
    return response.output_parsed


def optimize(task, draft, problems):
    response = client.responses.create(
        model=MODEL,
        instructions="Rewrite the headline to fix every listed problem. Keep what already works. Return only the headline.",
        input=f"Task: {task}\nHeadline: {draft}\nProblems:\n- " + "\n- ".join(problems),
    )
    return response.output_text


def evaluator_optimizer(task, max_iterations=3):
    draft = generate(task)
    for attempt in range(1, max_iterations + 1):
        verdict = evaluate(task, draft)
        if verdict.passed:
            return draft, attempt, True
        draft = optimize(task, draft, verdict.problems)
    return draft, max_iterations, False


if __name__ == "__main__":
    task = "Write a headline for Chai Box, fresh masala chai delivered to office desks in Pune."
    print(evaluator_optimizer(task))
```

### 7.2 Code explanation

- generate_draft stands in for the LLM call that produces the first attempt at the task.
- evaluate applies three explicit rules and returns a score plus a list of specific problems rather than a vague verdict.
- optimize receives the failing draft plus those problems and fixes each one. It does not regenerate from scratch.
- run wires the three steps into a loop bounded by max_iterations and remembers the best scoring draft so a failed run still returns the strongest attempt.
- history records every attempt's score and problems. Logging this is how you spot which rule fails most often.
- In the LLM version the Verdict pydantic model forces the evaluator to answer with passed and problems fields that the loop can read reliably.

### 7.3 Best coding practices

- Make evaluator criteria explicit and checkable rather than vague quality judgments
- Always pass specific feedback to the optimizer not just a pass or fail flag
- Set a hard iteration limit so a persistently failing draft cannot loop forever
- Log every iteration's score and feedback for later analysis of common failure patterns
- Keep the evaluator prompt separate from the generator prompt so its judgment stays independent

---

## 8. Libraries and Ecosystem

### 8.1 Popular libraries

- LangGraph for building explicit generate evaluate optimize cycles as a state graph
- DSPy that includes optimizer modules that iteratively refine prompts and outputs against a metric
- Guardrails AI for validating structured outputs against schemas as part of the evaluation step

### 8.2 Frameworks

- CrewAI that supports agent roles that can be configured as generator and reviewer pairs
- AutoGen that supports conversational loops between an assistant agent and a critic agent. Microsoft now points new projects to its successor the Microsoft Agent Framework which supports the same kind of loops
- The OpenAI Agents SDK where a guardrail or a reviewer agent can check an agent's output before it is returned

### 8.3 Tools

- LangSmith or Langfuse for tracking pass rates and average iterations across evaluator-optimizer runs
- Custom test harnesses for domains like code generation where the evaluator can run real tests

### 8.4 When to use each

Use a lightweight custom loop like the one above when your criteria are simple and few. Reach for a framework like LangGraph when the loop needs to branch based on different failure types. Use a schema validation library like Guardrails when the evaluator's job is mostly structural checking that output matches an expected format rather than checking for subjective quality.

---

## 9. Advantages and Limitations

### 9.1 Benefits

- Meaningfully improves output quality without switching to a bigger more expensive model
- Specific feedback helps the optimizer fix real problems instead of regenerating blindly
- Provides an automated quality score that can gate what reaches a user or downstream system
- Works well for any task with checkable explicit success criteria

### 9.2 Drawbacks

- Each iteration adds latency and cost that compounds for tasks that frequently fail evaluation
- A poorly designed evaluator can reject good drafts or approve bad ones
- Tasks with subjective hard-to-define quality criteria are harder to evaluate reliably

### 9.3 Trade-offs

This pattern trades extra latency and API cost for meaningfully higher output reliability. For low-stakes high-volume tasks where an occasional bad output is acceptable a single generation pass is often good enough. For tasks where correctness matters code contracts structured data the extra cost of evaluation usually pays for itself in fewer downstream errors.

### 9.4 Common mistakes

- Writing evaluator criteria so vague that scoring becomes inconsistent between runs
- Not capping iterations letting a stubborn failure loop many times before someone notices
- Using the same prompt and model for both generation and evaluation reducing the evaluator's independence
- Ignoring the iteration count metric missing early signs that generation quality is degrading

---

## 10. Best Practices

### 10.1 Industry standards

Teams typically define evaluator criteria as an explicit checklist or rubric keep generator and evaluator prompts in separate files and track pass rate and average iteration count as standard metrics on any pipeline using this pattern.

### 10.2 Optimization techniques

- Use a cheaper model for the evaluator when criteria are simple structural checks
- Run automated checks like running code or validating a schema instead of an LLM call wherever possible
- Cache evaluator results for identical drafts to avoid redundant scoring calls

### 10.3 Performance recommendations

- Keep the iteration limit low most legitimate improvements happen within the first two or three passes
- Give the optimizer the full evaluator feedback not a summarized or truncated version
- Track which specific criteria fail most often to prioritize improving the generator's base prompt

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic's engineering article Building effective agents names the evaluator-optimizer workflow directly. One LLM call generates a response while another gives evaluation and feedback in a loop. It recommends the pattern when there are clear evaluation criteria and iterative refinement gives measurable value.

### 11.2 Google DeepMind

AlphaEvolve announced by Google DeepMind in 2025 pairs Gemini models that propose code changes with automated evaluators that run and score each program. The best programs are kept and improved over many rounds. It is the evaluator-optimizer idea at very large scale with code as the judge.

### 11.3 OpenAI

OpenAI's Codex coding agent works in a sandbox where it can run a project's tests and linters. It uses their results to revise its changes before proposing them. Test output acts as the evaluator and the agent acts as the optimizer.

### 11.4 LangChain

The LangGraph documentation includes an evaluator-optimizer workflow as one of its standard patterns. A generator node and an evaluator node are connected by a conditional edge that loops back until the evaluator accepts the output.

### 11.5 DSPy

The open source DSPy framework from Stanford offers a Refine module. It runs a module several times and scores each attempt with a reward function you provide. It then feeds generated feedback into the next attempt and stops once a threshold is met.

### 11.6 Research roots

The Self-Refine paper by Madaan and others in 2023 showed that one model generating then critiquing and then refining its own output improved results across tasks such as code optimisation and dialogue. Production systems usually go further by giving the evaluator a separate prompt or a code based check.

### 11.7 Production architecture

Across these examples the common thread is the same generate check revise cycle. The strongest versions use objective evaluators such as tests compilers or scoring programs wherever possible and save LLM judges for criteria that code cannot check.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a headline generator that produces marketing headlines for a product description evaluates each headline against three criteria length under sixty characters includes the product name and avoids banned words then optimizes any headline that fails.

### 12.2 Step-by-step implementation

1. Write a generator prompt that produces one headline from a product description
2. Write an evaluator that checks the three criteria and returns pass or fail plus specific reasons
3. Write an optimizer prompt that takes the failing headline and the specific reasons and produces a fix
4. Wrap generation evaluation and optimization in a loop with a maximum of three iterations
5. Log the final headline whether it passed and how many iterations it took
6. Test with product descriptions likely to trigger each of the three failure types

### 12.3 Production-ready approach

For production replace the evaluator's subjective checks with automated ones wherever possible such as a character counter for length track pass rate and average iterations as dashboard metrics and route drafts that hit the iteration limit to human review instead of silently shipping a failing draft.

---

## 13. Production Tips and Debugging

### 13.1 Common bugs

- Optimizer producing a revision that fixes the flagged issue but breaks a previously passing criterion
- Evaluator giving inconsistent scores for near-identical drafts across different runs
- Loop hitting the iteration limit far more often than expected after a generator prompt change

### 13.2 Debugging techniques

- Log every draft at every iteration so you can see exactly how the optimizer changed it each pass
- Run the evaluator against a fixed set of known-good and known-bad drafts to check consistency
- Isolate whether failures come from the generator evaluator or optimizer by testing each independently

### 13.3 Monitoring

Track pass rate on first attempt average iterations to pass and the rate of hitting the iteration limit. A drop in first-attempt pass rate usually signals a regression in the generator prompt or a shift in the type of tasks coming in.

### 13.4 Logging

Log the task every draft produced every evaluator verdict with its feedback and the final accepted or rejected status so any output can be traced back through its full revision history.

### 13.5 Security

Make sure the evaluator's criteria include checks relevant to safety and correctness not just style and never let an optimizer silently strip safety-relevant content while chasing a passing score on unrelated criteria.

### 13.6 Cost optimization

Use cheaper models for the evaluator when its checks are mostly structural cap iterations tightly and periodically audit which criteria cause the most retries so you can fix the generator prompt at the source instead of paying for repeated optimization passes.

---

## 14. Summary

### 14.1 Key takeaways

- The evaluator-optimizer pattern adds a scoring and revision loop around a single generation step
- Separating generation from evaluation produces more reliable output than one call trying to do both
- Specific explicit feedback to the optimizer matters more than a simple pass or fail signal

### 14.2 Important points to remember

- Always cap the number of iterations to avoid runaway loops
- Track pass rate and average iterations as ongoing quality metrics
- Next up is the Debate Pattern that uses multiple agents arguing different positions instead of a single evaluator scoring a single generator

### 14.3 Quick revision

The evaluator-optimizer pattern turns a single generation call into a checked self-correcting loop a generator drafts an evaluator scores against explicit criteria and an optimizer revises until the draft passes or an iteration limit is hit. It trades a bit of extra latency and cost for meaningfully better reliability. Next we look at the Debate Pattern that pushes this idea further by having multiple agents argue opposing positions to reach a stronger conclusion.

![This lesson was the Evaluator-Optimizer Pattern the next lesson is the Debate Pattern](../images/evaluator-optimizer-pattern/1785915175413-569187431.png)

*Continue to the next lesson the Debate Pattern*

