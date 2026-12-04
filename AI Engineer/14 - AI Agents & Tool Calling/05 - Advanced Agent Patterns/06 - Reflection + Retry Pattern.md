# Reflection + Retry Pattern

*AI Engineer › AI Agents & Tool Calling › Advanced Agent Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/reflection-retry-pattern

The previous lesson covered the self-discovery pattern an agent composing its own reasoning strategy. This lesson closes out the Advanced Agent Patterns module with reflection plus retry combining self-evaluation with a genuinely fresh attempt that directly addresses what was found lacking.

![An initial attempt at a task evaluated and retried by the reflection plus retry pattern resulting in an improved result produced through a fresh informed attempt](../images/reflection-retry-pattern/1785917392835-263538852.png)

*This is exactly what the reflection plus retry pattern does: evaluating an initial attempt and making a fresh informed attempt to genuinely improve it.*

---

## 1. Introduction

### 1.1 What is it?

The reflection plus retry pattern has an agent evaluate its own initial attempt identify specific weaknesses and then make a fresh attempt that directly addresses those weaknesses.

The best known version is Reflexion from a 2023 paper by Shinn and others. An agent attempts a task. An evaluator such as a unit test run gives a pass or fail signal. On a fail the agent writes a short verbal reflection about what went wrong and stores it in memory. The next attempt starts fresh but with those written lessons in its prompt. Nothing is retrained. The agent improves only because it reads its own notes.

### 1.2 Why does it exist?

This pattern exists because reflection alone just identifying what went wrong doesn't actually fix anything. Pairing it with a genuine retry turns that insight into real improvement.

### 1.3 Why should you learn it?

This builds on the reflection pattern from the Single-Agent Patterns module and the critic pattern earlier in this module. The difference is in what happens after the critique. The reflection pattern usually edits the same draft. Here the agent starts a new attempt from scratch carrying forward only the lessons. That helps when the first attempt went down a wrong path that small edits cannot fix such as a wrong algorithm or a wrong reading of the task.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A writer who reads back a draft notices exactly what's weak and then actually rewrites those specific parts produces a better piece than one who only notices the problems without revising. Reflection plus retry works the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's agent identified flaws in its own output through reflection but never actually corrected them since nothing used that insight. Adding a genuine retry step that addressed the identified flaws produced real measurable quality improvement.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The self-discovery pattern covered in the previous lesson shapes how an agent approaches a task upfront. Reflection plus retry instead improves a result after an initial attempt through genuine self-correction.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Attempt (trial) | One complete try at the task from start to finish |
| Evaluator | Whatever decides if an attempt passed. Best when it is external such as tests a schema validator or a tool error |
| Reflection | The agent's short written diagnosis of why the attempt failed and what to do differently |
| Lesson memory | The list of reflections carried into later attempts |
| Retry | A fresh attempt that reads the lesson memory before starting |
| Retry limit | The maximum number of attempts before the agent gives up or escalates |

### 3.2 Fundamental principles

Reflection alone identifies what went wrong but stops there. Reflection plus retry instead identifies the issue and makes a fresh attempt to fix it.

The quality of the failure signal decides whether this works. Research by Huang and others in 2023 found that when a model reviews its own reasoning with no outside feedback it often fails to improve and can even turn right answers into wrong ones. Reflection pays off when the evaluator brings new information such as a failing test case an error message or a validation error.

![Reflection alone identifying what went wrong but stopping there compared with reflection plus retry identifying the issue and making a fresh attempt to fix it](../images/reflection-retry-pattern/1785917394845-458450985.png)

*This comparison shows exactly what reflection plus retry adds: genuine follow-through not just identifying a problem.*

### 3.3 Important components

- An actor that produces a full attempt from the task plus any lessons so far.
- An evaluator that gives a clear pass or fail and the evidence such as failing inputs or an error message.
- A reflection step that turns that evidence into one or two sentences of advice.
- A lesson memory that keeps the reflections short and in order.
- A retry limit and a fallback such as returning the best attempt or escalating to a human.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Agent produces an initial attempt.
> - Agent reflects identifying specific weaknesses in the attempt.
> - Agent makes a fresh attempt addressing those specific weaknesses.
> - The cycle repeats until the result is genuinely good enough.

### 4.2 Internal processing

Each loop has up to three calls. The actor call receives the task and the lesson memory and returns a fresh attempt. The evaluator runs the attempt. For code it executes tests and for structured output it validates against a schema. If it fails the reflection call receives the attempt and the evaluator's evidence and returns a lesson. Only the lesson is kept and not the whole failed attempt. This keeps the prompt short and stops the next attempt from copying the old mistake.

![Agent producing an initial attempt agent reflecting and identifying specific weaknesses in the attempt agent making a fresh attempt addressing those specific weaknesses cycle repeating until the result is genuinely good enough](../images/reflection-retry-pattern/1785917396329-247021203.png)

*This flow is exactly the practical process behind genuinely improving a result through reflection and a fresh informed attempt.*

### 4.3 Data flow

Data flows in a circle. The task and lessons go into the actor. An attempt comes out and goes into the evaluator. Evidence of failure comes out and goes into reflection. A lesson comes out and is appended to memory which feeds the next actor call. The loop exits on a pass or when the retry limit is reached. A quality check deciding when a result is good enough a retry limit and specific feedback are the three controls that keep it useful.

![Reflection plus retry considerations including quality check deciding when a result is actually good enough retry limit preventing an endless reflect-and-retry loop and specific feedback making reflection useful for the next attempt](../images/reflection-retry-pattern/1785917398147-773408957.png)

*Recognizing these considerations together is exactly what a developer needs to implement reflection plus retry reliably.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A task needing a genuinely high-quality final result produces an initial attempt and reflects on it for weaknesses. A fresh attempt is made directly addressing those identified weaknesses and the cycle repeats until quality is sufficient or a retry limit is reached.

![A task needing a genuinely high-quality final result initial attempt produced and reflected on for weaknesses fresh attempt made directly addressing those identified weaknesses cycle repeating until quality is sufficient or a retry limit is reached](../images/reflection-retry-pattern/1785917399670-920666703.png)

*This end-to-end view is exactly how reflection plus retry fits into a real task needing a genuinely high-quality final result.*

### 5.2 Component interaction

- The controller owns the loop. It calls the actor then the evaluator and only calls reflection when the evaluator reports a failure.
- The evaluator should be a separate component and not the actor grading itself. Tests a schema validator or a checking model all work.
- The lesson memory sits in the agent state and is passed into every later actor call. Reflexion style agents can also keep lessons across tasks so the same mistake is not repeated next time.
- This differs from the plain retries in the retry-strategies lesson of the Prompting & APIs category. Those repeat the same request after a timeout or rate limit. Here each retry changes the request using what was learned.

### 5.3 Scalability considerations

A clear retry limit is essential at scale preventing a task that never quite reaches the quality threshold from consuming unbounded resources. Each retry costs an actor call plus a reflection call and evaluation time such as a test run. Most of the gain usually comes in the first one or two retries so a limit of two or three is a sensible default. Track success rate per attempt number to tune it.

### 5.4 Where it fits in production

Production applications use reflection plus retry for tasks where output quality genuinely matters enough to justify the extra reasoning cost like important written content or critical analysis.

---

## 6. Examples

### 6.1 Beginner example

An agent reflecting on a short draft identifying it lacks a concrete example and producing a revised version that includes one. Plain functions stand in for the LLM calls.

```python
def write(topic, notes):
    draft = f"{topic} lets a program wait for slow work without blocking."
    if "add a concrete example" in notes:
        draft += " For example a FastAPI endpoint can await a database call while serving other requests."
    return draft

def reflect(draft):
    return [] if "example" in draft.lower() else ["add a concrete example"]

notes = []
for n in range(1, 3):
    draft = write("Async programming", notes)
    notes = reflect(draft)
    print(f"attempt {n}: {draft}")
    print(f"  reflection: {notes or 'good enough'}")
    if not notes:
        break
```

Output:

```text
attempt 1: Async programming lets a program wait for slow work without blocking.
  reflection: ['add a concrete example']
attempt 2: Async programming lets a program wait for slow work without blocking. For example a FastAPI endpoint can await a database call while serving other requests.
  reflection: good enough
```

### 6.2 Intermediate example

A very common real use is structured extraction. The model returns JSON. Pydantic validates it. The validation error becomes the reflection that the next attempt sees. Here the two model replies are fixed strings so the example runs offline.

```python
from pydantic import BaseModel, ValidationError


class Invoice(BaseModel):
    vendor: str
    amount_inr: float
    gst_percent: int


ATTEMPTS = [
    '{"vendor": "Sharma Traders", "amount_inr": "12,500", "gst_percent": 18}',
    '{"vendor": "Sharma Traders", "amount_inr": 12500, "gst_percent": 18}',
]


def extract(text, feedback):
    return ATTEMPTS[len(feedback)]


def extract_with_retry(text, max_attempts=3):
    feedback = []
    for n in range(1, max_attempts + 1):
        raw = extract(text, feedback)
        try:
            invoice = Invoice.model_validate_json(raw)
            print(f"attempt {n}: valid")
            return invoice
        except ValidationError as err:
            problem = err.errors()[0]
            note = f"field {problem['loc'][0]}: {problem['msg']}"
            print(f"attempt {n}: invalid -> {note}")
            feedback.append(note)
    return None


print(extract_with_retry("Invoice from Sharma Traders for Rs 12,500 plus 18% GST"))
```

Output:

```text
attempt 1: invalid -> field amount_inr: Input should be a valid number, unable to parse string as a number
attempt 2: valid
vendor='Sharma Traders' amount_inr=12500.0 gst_percent=18
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A content generation pipeline reflects on every draft checking factual grounding and clarity and automatically retries up to two times if the draft falls short significantly raising the quality of published output.

---

## 7. Code Implementation

### 7.1 Complete implementation

This Reflexion style example writes a palindrome checker. Unit tests are the evaluator. After each failure the agent stores a one line lesson and the next attempt starts fresh with all lessons so far. The attempt function picks a prewritten candidate based on how many lessons it has so the example runs without an API key.

```python
TESTS = [
    ("racecar", True),
    ("hello", False),
    ("Never odd or even", True),
    ("Madam, I'm Adam", True),
]

CANDIDATES = {
    0: "def is_palindrome(s):\n    return s == s[::-1]",
    1: "def is_palindrome(s):\n    t = s.replace(' ', '').lower()\n    return t == t[::-1]",
    2: "def is_palindrome(s):\n    t = ''.join(c.lower() for c in s if c.isalnum())\n    return t == t[::-1]",
}


def attempt(task, lessons):
    return CANDIDATES[min(len(lessons), 2)]


def evaluate(code):
    scope = {}
    exec(code, scope)
    failures = [(inp, exp) for inp, exp in TESTS if scope["is_palindrome"](inp) != exp]
    return failures


def reflect(code, failures):
    inp, exp = failures[0]
    if " " in inp and not any(c in inp for c in ",'"):
        return f"Failed on {inp!r}: spaces and capital letters must be ignored."
    return f"Failed on {inp!r}: punctuation must be ignored too, keep only letters and digits."


def reflection_retry(task, max_attempts=3):
    lessons = []
    for n in range(1, max_attempts + 1):
        code = attempt(task, lessons)
        failures = evaluate(code)
        print(f"attempt {n}: {len(TESTS) - len(failures)}/{len(TESTS)} tests pass")
        if not failures:
            return code, lessons
        lesson = reflect(code, failures)
        print(f"  reflection: {lesson}")
        lessons.append(lesson)
    return None, lessons


if __name__ == "__main__":
    code, lessons = reflection_retry("Write is_palindrome(s)")
    print("final code:")
    print(code)
```

Output:

```text
attempt 1: 2/4 tests pass
  reflection: Failed on 'Never odd or even': spaces and capital letters must be ignored.
attempt 2: 3/4 tests pass
  reflection: Failed on "Madam, I'm Adam": punctuation must be ignored too, keep only letters and digits.
attempt 3: 4/4 tests pass
final code:
def is_palindrome(s):
    t = ''.join(c.lower() for c in s if c.isalnum())
    return t == t[::-1]
```

Here is the same loop with a real model through the OpenAI Responses API. It runs the generated code and tests in a separate process. In production run untrusted generated code only inside a proper sandbox such as a container with no network. It needs an OPENAI_API_KEY to run.

```python
import subprocess
import sys
import tempfile

from openai import OpenAI

client = OpenAI()
MODEL = "gpt-5-mini"

TESTS = """
assert is_palindrome("racecar")
assert not is_palindrome("hello")
assert is_palindrome("Never odd or even")
assert is_palindrome("Madam, I'm Adam")
print("all tests passed")
"""


def ask(instructions, prompt):
    response = client.responses.create(model=MODEL, instructions=instructions, input=prompt)
    return response.output_text.strip().removeprefix("```python").removesuffix("```").strip()


def run_tests(code):
    with tempfile.NamedTemporaryFile("w", suffix=".py", delete=False) as f:
        f.write(code + "\n" + TESTS)
    result = subprocess.run([sys.executable, f.name], capture_output=True, text=True, timeout=10)
    return result.returncode == 0, (result.stdout + result.stderr)[-1500:]


def reflection_retry(task, max_attempts=3):
    lessons = []
    for n in range(1, max_attempts + 1):
        memory = "\n".join(f"- {lesson}" for lesson in lessons) or "none yet"
        code = ask(
            "Write only Python code. No explanation.",
            f"Task: {task}\nLessons from earlier failed attempts:\n{memory}",
        )
        passed, output = run_tests(code)
        if passed:
            return code, n
        lesson = ask(
            "You are reviewing a failed attempt. In one or two sentences say what went wrong and what to do differently next time.",
            f"Task: {task}\nCode:\n{code}\nTest output:\n{output}",
        )
        lessons.append(lesson)
    return None, max_attempts


if __name__ == "__main__":
    print(reflection_retry("Write is_palindrome(s) that ignores case, spaces and punctuation."))
```

### 7.2 Code explanation

- attempt stands in for the actor call. It receives the lessons so far and produces a whole new solution each time.
- evaluate runs the candidate against the tests and returns the failing cases. This is the external signal that makes reflection useful.
- reflect turns the first failing case into a short lesson. In the LLM version a second model call writes this lesson.
- reflection_retry keeps only the lessons between attempts and stops on success or after max_attempts.
- The printed history shows two different mistakes fixed by two different lessons which a single generic retry would not achieve.

### 7.3 Best coding practices

- Always set a retry limit preventing an endless reflect-and-retry cycle on a task that never quite meets the bar.
- Give reflection specific actionable feedback since a vague critique doesn't help the next attempt improve.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Instructor which can re-ask the model with the validation error when its output does not match a Pydantic model using a max_retries setting.
- Pydantic AI where an output validator or tool can raise ModelRetry to send an error message back to the model and ask it to try again.
- pytest or a simple subprocess test runner as the evaluator for code generating agents.

### 8.2 Frameworks

LangGraph covered in the Prompting & APIs category can explicitly model a reflect-and-retry cycle as a graph with an actor node an evaluator node a reflection node and a conditional edge that exits on success or at the retry limit. Its documentation includes a Reflexion style tutorial.

### 8.3 Tools

Use a tracing tool such as LangSmith or Langfuse to see every attempt its evaluator result and its reflection in one trace. Evaluation suites help you check whether adding retries actually raises the pass rate on a fixed test set.

### 8.4 When to use each

Use reflection plus retry for tasks where output quality genuinely matters enough to justify extra reasoning cost and a single attempt for simpler lower-stakes tasks.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Reflection plus retry produces genuinely improved results by acting on identified weaknesses.
- A clear retry limit keeps the cycle bounded and predictable in cost.

### 9.2 Drawbacks

- Each retry adds latency and cost compared to a single attempt.
- Vague or unhelpful reflection can fail to meaningfully improve the next attempt.

### 9.3 Trade-offs

Reflection plus retry trades some added latency and cost for genuinely improved output quality on tasks where it matters.

### 9.4 Common mistakes

- Not setting a retry limit risking an endless reflect-and-retry cycle.
- Producing vague reflection feedback that doesn't actually help the next attempt improve.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice sets a clear retry limit and quality threshold and ensures reflection produces specific actionable feedback.

### 10.2 Optimization techniques

Reserve reflection plus retry for tasks where quality genuinely matters avoiding the extra cost on simple low-stakes tasks.

### 10.3 Performance recommendations

Track how often retries actually improve the result tuning the retry limit and quality threshold based on real performance data.

---

## 11. Real Company Usage

### 11.1 Reflexion research

The Reflexion paper by Shinn and others in 2023 reported that a GPT-4 based agent using verbal reflections reached 91 percent pass@1 on the HumanEval coding benchmark compared with 80 percent for GPT-4 alone at the time. Unit tests written by the agent acted as the evaluator.

### 11.2 Self-Debugging

The 2023 paper Teaching Large Language Models to Self-Debug by Chen and others at Google showed that models fix more code when they see execution results and explain their own code before retrying. Execution feedback is the external signal that makes the retry work.

### 11.3 A word of caution

The paper Large Language Models Cannot Self-Correct Reasoning Yet by Huang and others at Google DeepMind found that self-correction without outside feedback often did not improve reasoning answers. Design your evaluator first and add reflection only where it has real evidence to work with.

### 11.4 LangGraph

The LangGraph documentation includes a Reflexion style agent that drafts an answer critiques it lists what is missing and then searches and revises in a bounded loop.

### 11.5 Instructor

The open source Instructor library is widely used for structured extraction. When the model's JSON fails Pydantic validation it sends the validation errors back to the model and retries up to a set number of times.

### 11.6 Pydantic AI

Pydantic AI lets a tool or output validator raise ModelRetry with a message. The framework sends that message back to the model as feedback and the model tries again within a configured retry limit.

### 11.7 Production architecture

A typical production architecture sets a clear quality threshold and retry limit cycling between reflection and a fresh attempt until the result meets the bar or the limit is reached.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool implementing a reflect-and-retry loop with a defined quality check and retry limit.

### 12.2 Step-by-step implementation

1. Write a function producing an attempt optionally improved based on feedback.
2. Write a function reflecting on an attempt and identifying a specific weakness.
3. Write a function cycling between reflection and retry up to a maximum limit.
4. Discuss what would happen if the retry limit were reached without meeting the quality bar.

### 12.3 Production-ready approach

A production-ready approach sets a clear quality threshold and retry limit produces specific reflection feedback and monitors how often retries actually help.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a reflect-and-retry cycle running until the retry limit every time because reflection feedback is too vague to actually help.

### 13.2 Debugging techniques

When retries don't seem to improve results review the actual reflection feedback generated checking whether it is specific and actionable.

### 13.3 Monitoring

Monitor how many retries are typically needed and how often the retry limit is hit without meeting the quality bar.

### 13.4 Logging

Log every attempt its reflection feedback and the following retry supporting debugging of an ineffective reflect-and-retry cycle.

### 13.5 Security

Ensure a retried attempt is still validated the same way as any other output since more attempts don't automatically guarantee safety.

### 13.6 Cost optimization

Set a sensible retry limit and quality threshold balancing genuine quality improvement against the added cost of each additional attempt.

---

## 14. Summary

### 14.1 Key takeaways

- Reflection plus retry pairs self-evaluation with a genuine fresh attempt to fix identified weaknesses.
- A clear quality threshold and retry limit keep the cycle bounded and effective.
- Specific actionable reflection feedback is essential for retries to actually help.

### 14.2 Important points to remember

- Always set a retry limit.
- Make reflection feedback specific and actionable.
- This completes the Advanced Agent Patterns module. The next module covers Memory Patterns covering short-term long-term and other memory types.

### 14.3 Quick revision

Reflection plus retry pairs self-evaluation with a genuine fresh attempt cycling until a result meets a quality bar or a retry limit is reached. This completes the Advanced Agent Patterns module. The next module covers Memory Patterns covering short-term long-term and other memory types.

