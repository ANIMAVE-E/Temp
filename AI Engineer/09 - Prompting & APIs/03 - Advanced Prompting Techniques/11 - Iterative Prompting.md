# Iterative Prompting

*AI Engineer › Prompting & APIs › Advanced Prompting Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/iterative-prompting

The previous lessons covered reflection and self-critique where an answer gets one round of review. This lesson covers iterative prompting which repeats the cycle of generating and checking and revising over several rounds. It stops when the answer meets a clear quality bar or when a round limit is reached.

![A round 1 answer with feedback applied leading to a round 2 answer with feedback applied leading to a round 3 final refined answer](../images/iterative-prompting/1785880650922-597367452.png)

*This is exactly what iterative prompting does: repeating rounds of feedback and revision until the answer reaches a genuinely refined final state.*

---

## 1. Introduction

### 1.1 What is it?

Iterative prompting means improving an answer through a loop of prompts. Each round produces an answer and checks it and turns the problems found into feedback for the next prompt. The loop ends on a stopping condition such as all tests passing or a score reaching a threshold or no further change. The same idea applies when a person drives the loop in a chat by saying "make it shorter" then "now add an example". This lesson focuses on the automated version that you build in code. Improving the prompt template itself over time is a related but different job covered later in the prompt iteration lesson.

### 1.2 Why does it exist?

One review round fixes the problems it finds but the fix can introduce new problems or reveal ones that were hidden before. A typical case is code: fixing a crash on empty input lets the next test run and expose a different bug. Iterative prompting keeps going until the checks are satisfied so each round can build on the one before.

### 1.3 Why should you learn it?

Loops of generate then check then retry sit at the heart of coding agents and evaluation driven pipelines and most agent frameworks. Writing one well means deciding three things: what the check is and what feedback goes into the next prompt and when to stop. Getting those right is the difference between a loop that converges in two rounds and one that burns money for ten.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A writer often goes through several rounds of editing a piece not just one with each pass catching things the last one missed. Iterative prompting has a model refine its answer the same way across several rounds.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team generated SQL queries from plain English questions for an internal analytics tool. A single reflection round still left many queries failing when run. The team changed the flow to run each query on a test database and feed any error message back to the model for up to three rounds. Most failing queries were fixed in the second round and the hard limit of three rounds kept the cost predictable.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Self-critique prompting covered in the previous lesson provides one structured review round. Iterative prompting repeats that cycle useful when one round is not enough for a genuinely complex task.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Iteration (round) | One full cycle of generating and checking and preparing feedback |
| Feedback | The specific problems from the check that go into the next prompt such as failing tests or rubric gaps |
| Stopping condition | A rule for deciding when to end the loop such as all checks passing |
| Round limit | A hard maximum number of rounds that ends the loop even when the stopping condition is never met |
| Diminishing returns | The point where additional rounds stop meaningfully improving the answer |
| Keep best | Remembering the best scoring answer so far in case a later round makes things worse |

### 3.2 Fundamental principles

A single review round gives one chance to catch and fix issues. Iterative rounds run several cycles and each one starts from the latest answer plus fresh feedback. Three principles make the loop work. The check should be objective where possible (tests or a validator or a rubric score) because vague self review tends to approve its own work. The feedback should be specific so the next round knows exactly what to fix. And the loop must keep the best answer seen so far because a later round can get worse.

![A single review round giving one chance to catch and fix issues compared with iterative rounds running several cycles of review each refining further](../images/iterative-prompting/1785880652984-288360518.png)

*This comparison shows exactly what iterative prompting adds over a single review round: the chance to keep improving across multiple cycles.*

### 3.3 Important components

- A generate and review and revise cycle from the previous two lessons repeated across rounds.
- A check that turns an answer into concrete feedback such as failing tests or rubric gaps.
- A stopping condition plus a hard round limit.
- A record of the best answer so far so a bad late round does not replace a better earlier one.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Generate an initial answer.
> - Review and revise that answer.
> - Check whether quality is good enough to stop.
> - If not repeat the review and revise cycle again.

### 4.2 Internal processing

Round 1 sends the task. The answer is checked and if it passes the loop ends. If it fails the next prompt contains the task and the previous answer and the exact failures with an instruction to return a corrected answer. Each round therefore sees what was tried and why it failed. The loop also compares each answer with the best one so far using the check result and stops at the round limit no matter what.

![Generating an initial answer reviewing and revising it checking whether quality is good enough to stop repeating the cycle if not](../images/iterative-prompting/1785880655125-62680334.png)

*This flow is exactly the repeating loop behind iterative prompting continuing until quality genuinely stops improving meaningfully.*

### 4.3 Data flow

Data flows round by round: task to answer to check result. A failing check result plus the previous answer becomes the next prompt. The best answer and its check result are carried along until the loop ends. Iterative prompting helps most for complex high effort writing tasks and problems needing gradual multi round refinement and situations where a clear stopping condition exists.

![Where iterative prompting helps most including complex high-effort writing tasks problems needing gradual multi-round refinement and situations where a clear stopping condition exists](../images/iterative-prompting/1785880657335-128672775.png)

*Recognizing these situations is exactly what tells you when multiple rounds of refinement are worth the additional cost.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application needing thoroughly refined output generates reviews and revises in a repeating loop. A stopping condition gets checked each round and the final answer gets returned once a quality threshold is met.

![An application needing thoroughly refined output generate review and revise in a repeating loop stopping condition checked each round final answer returned once quality threshold met](../images/iterative-prompting/1785880659217-8774304.png)

*This end-to-end view is exactly how iterative prompting structures a genuinely thorough multi-round refinement process.*

### 5.2 Component interaction

- The next lesson covers multi-agent prompting having several model roles collaborate on one task.
- This connects directly to self-critique prompting covered in the previous lesson as the review mechanism repeated across each round.
- It also connects to prompt evaluation covered later in this category useful for defining the stopping condition based on measurable quality.

### 5.3 Scalability considerations

Each round is at least one more model call and the prompt grows because it carries the previous answer and its feedback. Cost grows at least linearly with rounds so a clear stopping condition and a small round limit (often 3 to 5) are essential. Measure how many rounds real tasks need and set the limit just above that.

### 5.4 Where it fits in production

Production systems reserve iterative prompting for their highest-value most complex outputs where multiple rounds of refinement clearly pay off.

---

## 6. Examples

### 6.1 Beginner example

Ask for a 50 word product description. Check it with code for the word limit and for the three required features. If any check fails send the description back with the failed checks listed. Stop when all checks pass or after three rounds.

### 6.2 Intermediate example

Generate a function and run its unit tests. Put every failing test with the actual and expected value into the next prompt. Stop when all tests pass. This is exactly what the code in section 7 does.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A legal document drafting tool runs up to three rounds. Each round a rubric critique scores the draft and lists gaps. The loop stops early when the score reaches the target or when a round improves the score by less than one point. The best scoring draft is sent to a lawyer for final review.

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below asks a model for a word_count function and checks each answer against four unit tests. Failing tests become feedback for the next round. A scripted fake model returns three versions so the loop runs without an API key: the first breaks on empty text and on newlines and the second still breaks on extra spaces and the third passes.

```python
TESTS = [
    ("hello world", 2),
    ("", 0),
    ("  spaces   everywhere  ", 2),
    ("line one\nline two", 4),
]

CANDIDATES = [
    "def word_count(text):\n    return len(text.split(' '))",
    "def word_count(text):\n    return len(text.split(' ')) if text else 0",
    "def word_count(text):\n    return len(text.split())",
]


def fake_model(prompt: str, round_number: int) -> str:
    return CANDIDATES[min(round_number - 1, len(CANDIDATES) - 1)]


def run_tests(code: str) -> list[str]:
    namespace = {}
    exec(code, namespace)
    failures = []
    for text, expected in TESTS:
        got = namespace["word_count"](text)
        if got != expected:
            failures.append(f"word_count({text!r}) returned {got} but expected {expected}")
    return failures


def iterative_prompting(task: str, model, max_rounds: int = 4) -> str:
    prompt = task
    best_code, best_failures = None, None
    for round_number in range(1, max_rounds + 1):
        code = model(prompt, round_number)
        failures = run_tests(code)
        print(f"Round {round_number}: {len(TESTS) - len(failures)}/{len(TESTS)} tests passed")
        if best_failures is None or len(failures) < len(best_failures):
            best_code, best_failures = code, failures
        if not failures:
            print("All tests pass. Stopping.")
            break
        prompt = (
            f"{task}\nYour previous code:\n{code}\n"
            "It failed these tests:\n" + "\n".join(failures) + "\nReturn a corrected function only."
        )
    return best_code


if __name__ == "__main__":
    task = "Write a Python function word_count(text) that returns the number of words separated by any whitespace."
    final_code = iterative_prompting(task, fake_model)
    print("Final code:")
    print(final_code)
```

Expected output:

```text
Round 1: 1/4 tests passed
Round 2: 2/4 tests passed
Round 3: 4/4 tests passed
All tests pass. Stopping.
Final code:
def word_count(text):
    return len(text.split())
```

To use a real model add this function to the same file and pass openai_model to iterative_prompting. Models often wrap code in markdown fences so the function strips them. It needs the OPENAI_API_KEY environment variable. Running model written code with exec is fine for a local experiment but in production it must run inside a sandbox.

```python
import re

from openai import OpenAI

client = OpenAI()


def openai_model(prompt: str, round_number: int) -> str:
    response = client.responses.create(model="gpt-5-mini", input=prompt)
    text = response.output_text
    match = re.search(r"```(?:python)?\n(.*?)```", text, re.DOTALL)
    return match.group(1).strip() if match else text.strip()
```

### 7.2 Code explanation

- TESTS holds input and expected output pairs. They are the objective check for every round.
- run_tests executes the candidate code and returns a readable message for every failing test.
- iterative_prompting loops up to max_rounds. It stops as soon as no test fails and otherwise builds the next prompt from the task and the previous code and the failures.
- best_code keeps the version with the fewest failures so the function returns the best attempt even if the round limit is hit.
- fake_model returns a scripted version per round. Swap it for a real model function with the same signature.

### 7.3 Best coding practices

- Always set a maximum round limit preventing an unbounded loop even if the stopping condition never triggers.
- Feed specific failures into the next prompt rather than a generic "try again".
- Keep the best answer so far instead of blindly returning the last one.
- Stop early once the check passes or a round brings no improvement.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph covered later in this category models the loop as a graph with a conditional edge that either goes back to the generate node or ends.
- Prompt evaluation tools covered later in this category help define the score that drives the stopping condition.

### 8.2 Frameworks

Agent frameworks covered later in this category commonly build iterative refinement loops into their core execution pattern.

### 8.3 Tools

Prompt playgrounds let you manually run several rounds of review and revision to see how many rounds meaningfully improve a given task.

### 8.4 When to use each

Use iterative prompting for genuinely complex high-value tasks. Use a single reflection or self-critique round for simpler tasks where one pass is enough.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Multiple rounds can catch and fix issues a single review round would miss.
- A clear stopping condition avoids unnecessary extra rounds once quality plateaus.

### 9.2 Drawbacks

- Cost and latency grow with the number of rounds which adds up for high volume use.
- Later rounds often provide diminishing returns sometimes not justifying their added cost.
- Without an objective check the loop can wander or oscillate between two versions or even make the answer worse.

### 9.3 Trade-offs

Iterative prompting trades meaningfully higher cost for a thoroughness that single-round review cannot always match on genuinely complex tasks.

### 9.4 Common mistakes

- Running a fixed number of rounds regardless of whether earlier rounds already reached diminishing returns.
- Not setting a maximum round limit risking excessive cost if a clear stopping condition never triggers.
- Sending only "improve this" without the actual failures so the model guesses what to change.
- Returning the last answer instead of the best one.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice reserves iterative prompting for genuinely high-value complex tasks with a clear stopping condition and a hard maximum round limit.

### 10.2 Optimization techniques

Stop as soon as a round produces no meaningful improvement rather than always running a fixed number of rounds.

### 10.3 Performance recommendations

Measure how much each additional round actually improves quality for your specific task tuning the maximum round count based on real diminishing returns.

---

## 11. Real Company Usage

### Self-Refine research

Self-Refine (Madaan et al. 2023) ran a loop where the same model wrote an output then gave feedback on it then refined it for several rounds. It reported gains over single pass generation on all seven tasks it tested such as code readability and dialogue responses.

### Google DeepMind

AlphaEvolve announced by Google DeepMind in 2025 is a large scale iterative loop. Gemini models propose changes to code and automated evaluators score each version and the best versions are fed into the next round.

### GitHub (Microsoft)

GitHub Copilot agent mode in VS Code iterates on its own changes. It runs builds or tests and reads the errors and fixes the code again until the task is done or it needs the user.

### Coding agents

Coding agents evaluated on benchmarks such as SWE-bench work in the same loop: edit code and run tests and read the failures and edit again. The test results are what make each round better than the last.

### Chat assistants

Every chat assistant supports human driven iterative prompting. A user asks for a draft and then asks for changes over several turns and the conversation history carries the previous answer and the feedback.

### Evaluation driven pipelines

Content pipelines often score each draft with a rubric critique and loop until the score crosses a target. This combines the previous lesson with a stopping condition from this one.

### 11.7 Production architecture

A typical production architecture reserves iterative prompting for its highest-value outputs with a clear stopping condition and a hard round limit to control cost.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small iterative refinement tool that runs up to three rounds of review and revision stopping early once a round produces no meaningful change.

### 12.2 Step-by-step implementation

1. Pick a task with an objective check such as a function with unit tests or text with a word limit and required keywords.
2. Write the check so it returns a list of specific failures.
3. Write the loop with a round limit and keep the best answer.
4. Build the next prompt from the task and the previous answer and the failures.
5. Log the number of rounds each task needed and tune the round limit.

### 12.3 Production-ready approach

A production-ready approach sets a clear stopping condition and hard round limit measures actual improvement per round and reserves the technique for high-value tasks.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a loop that always runs to the round limit because the stopping condition never fires. Typical causes are a check that is too strict or feedback that does not reach the next prompt. Another is oscillation where round 3 undoes the fix from round 2.

### 13.2 Debugging techniques

Print the prompt for every round and confirm it contains the latest failures. If rounds flip between two answers include the earlier failed attempts in the prompt too. If the loop always hits the limit test the check on a known good answer to make sure it can pass at all.

### 13.3 Monitoring

Monitor how many rounds tasks typically need before stopping using this to tune the maximum round limit appropriately.

### 13.4 Logging

Log every round's answer making it easy to review exactly how the answer improved across the full iterative process.

### 13.5 Security

Each round repeats the task content to the model and to your logs. If the loop runs model generated code (as in the example) execute it in a sandbox with no network or secrets because the code is untrusted.

### 13.6 Cost optimization

Set both a maximum round limit and an early stopping condition together controlling cost while still allowing genuine refinement when it helps.

---

## 14. Summary

### 14.1 Key takeaways

- Iterative prompting repeats generation and checking and revision across multiple rounds.
- Specific feedback from an objective check is what makes each round better than the last.
- A clear stopping condition and a hard round limit control cost.
- Keep the best answer so far because later rounds can get worse.

### 14.2 Important points to remember

- Stop early once a round produces no meaningful improvement.
- Always set a hard maximum round limit as a safety net.
- The next lesson covers multi-agent prompting having several model roles collaborate on one task.

### 14.3 Quick revision

Iterative prompting repeats generation review and revision across multiple rounds catching issues a single round might miss with a clear stopping condition controlling cost. The next lesson covers multi-agent prompting having several model roles collaborate on one task.

