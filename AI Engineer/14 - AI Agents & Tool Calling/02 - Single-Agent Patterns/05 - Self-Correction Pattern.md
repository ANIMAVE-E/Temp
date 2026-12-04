# Self-Correction Pattern

*AI Engineer › AI Agents & Tool Calling › Single-Agent Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/self-correction-pattern

The previous lesson covered the Reflection Pattern where a critic reviews a draft against a general quality rubric like clarity or completeness. This lesson covers Self-Correction a tighter pattern where an agent checks its own output against a concrete verifiable signal a failing test a linter error a wrong fact and fixes exactly what that signal points to rather than reviewing for general quality.

![A diagram showing an agent producing output a verifier running tests or checks an error message on failure and the agent fixing the output using that exact error](../images/self-correction-pattern/1785915249665-739354295.png)

*Self-correction closes the loop with a concrete verifier not a subjective quality judgment.*

---

## 1. Introduction

### 1.1 What is it?

Self-correction is a pattern where an agent's output is checked by something objective a test suite a code execution result a linter a calculator or a fact-checking lookup and the agent uses the exact failure the checker reports to fix its own work. Unlike a general critique a self-correction signal is usually binary or precise: the test passed or it did not the code ran or it threw an error.

### 1.2 Why does it exist?

General reflection is good at catching vague quality problems but is weak at catching a specific broken line of code or a subtly wrong number because a language model reviewing its own text is not the same as actually running that code. Self-correction exists because pairing the agent with a real verifier something that executes or checks the output objectively catches the kind of concrete checkable errors that a text-only critique tends to miss.

### 1.3 Why should you learn it?

Self-correction is the backbone of coding agents math-solving agents and any agent whose output has a checkable ground truth. Learning it means learning how to wire an agent to a real verifier how to feed the exact error back in a way the model can act on and how to stop the loop once the output is genuinely correct rather than merely plausible.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **A Programmer Running Their Own Code**
> 
> A developer writes a function runs it and the interpreter throws a specific error on line 12. They do not reread the whole file wondering if it is good; they jump straight to line 12 read the exact error and fix that one thing. Then they run it again to confirm.

### 2.2 Business problem

> 💡 **Plausible but Broken Code from Generation Alone**
> 
> Teams building coding agents found that code which looked correct to a general reviewer often simply did not run failed a test or handled an edge case wrong. A subjective quality pass caught style problems but missed the concrete bug so shipped code still needed manual debugging.

### 2.3 Why this concept is needed

> 💡 **Ground Truth Beats Opinion for Checkable Tasks**
> 
> For tasks with an objective right answer running code checking a fact against a source evaluating a math expression an agent's own opinion about its output is not the strongest available signal. Self-correction is needed because it plugs the agent into that objective ground truth instead of relying on the model's judgment of its own work.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Verifier | The objective checker tests a linter code execution a fact lookup that judges output |
| Error trace | The specific concrete failure message the verifier returns |
| Localization | Identifying exactly which part of the output caused the failure |
| Patch | A targeted fix addressing the exact error rather than a full rewrite |
| Verification loop | The cycle of generate verify fix repeated until the verifier passes |
| Ground truth | The objective standard a passing test a correct value used to judge output |

### 3.2 Fundamental principles

The core principle is using an objective checker instead of an opinion. Where reflection asks is this good self-correction asks does this pass and a pass or fail signal backed by a real test or execution is far less ambiguous for the model to act on. The fix step should also be targeted at the exact reported failure rather than a full regeneration since a small precise patch is less likely to introduce a new bug.

![A diagram comparing reflection that asks a general is this good question against self-correction that runs a verifier and gets an exact error trace](../images/self-correction-pattern/1785915252190-895470146.png)

*An exact error trace gives the model a concrete target to fix unlike a general quality opinion.*

### 3.3 Important components

- Verifier: the test runner linter execution sandbox or checker that produces an objective result
- Error parser: extracts the specific failure line number or mismatch from the verifier's raw output
- Fix prompt: gives the agent the original output plus the exact error and asks for a targeted patch
- Retry limit: caps how many verify-and-fix cycles run before giving up or escalating
- Regression check: reruns all prior passing checks after a fix to confirm nothing new broke
- Escalation path: what happens when the loop cannot fix the issue within the retry limit

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **From Broken Output to Verified Output**
> 
> - The agent produces an initial output such as a piece of code or a computed answer.
> - A verifier checks that output objectively running tests executing code or checking a fact.
> - If the verifier passes the output is returned as final.
> - If it fails the verifier's exact error a stack trace or a failed assertion is captured.
> - The agent is given the original output plus that exact error and asked to produce a targeted fix.
> - The fixed output is run through the verifier again.
> - This repeats until the verifier passes or a retry limit is reached at which point the agent escalates or returns its best attempt with a warning.

### 4.2 Internal processing

Internally the verifier's raw output a stack trace or a diff between an expected and actual value is parsed into a structured error before being shown to the model since raw logs can be noisy. The fix step is usually prompted to change as little as possible addressing only what the error points to that keeps each correction focused and auditable.

![A flowchart showing an agent writing output a verifier running checks an error trace on failure a targeted fix and a loop back to verification](../images/self-correction-pattern/1785915254037-413282060.png)

*The loop repeats on the exact reported error not a fresh guess at what might be wrong.*

### 4.3 Data flow

Data flows through three stages: verify the current output localize exactly what failed and apply a targeted fix. Each stage narrows the problem from a broad pass or fail result down to a specific patch that is why self-correction tends to converge faster than a general reflection pass on checkable tasks.

![A diagram showing three stages: verify localize fix flowing from a draft output to a verified output](../images/self-correction-pattern/1785915256084-120492407.png)

*Verify localize fix: narrowing from a broad result to a specific targeted patch.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A production self-correction system runs several verifiers tests a linter a fact checker in parallel against generated output aggregates their results and only lets output through a gate once every check passes. How reliably an agent produces fixable output in the first place is closely tied to how it was trained that is what the Fine-Tuning category covers including training on self-correction traces directly.

![An end-to-end architecture diagram showing an agent's code checked by a test runner a linter and a fact checker in parallel aggregated results a pass gate and a loop back to the agent on failure](../images/self-correction-pattern/1785915258301-802642432.png)

*Multiple verifiers running in parallel catch different classes of concrete error.*

### 5.2 Component interaction

- Next lesson Iterative Refinement generalizes this fix-and-recheck loop beyond error correction to repeated quality improvement passes with no single objective checker
- The Deployment and LLMOps category covers how sandboxed code execution the verifier for coding agents is run safely in production
- The AI Safety and Evaluation category covers how fact-checking verifiers are built and scored for reliability

### 5.3 Scalability considerations

Running verifiers especially full test suites on every fix attempt can be slow so production systems often run a fast subset of checks first and only run the full suite once the fast checks pass. A hard retry limit is essential since some errors genuinely cannot be fixed by the agent and will otherwise loop indefinitely.

### 5.4 Where it fits in production

Self-correction fits any task with an objective checker: coding agents with test suites agents doing arithmetic or unit conversions and agents extracting facts that can be checked against a source document. It fits poorly in purely subjective tasks like tone or style where reflection's general critique is the better tool.

---

## 6. Examples

### 6.1 Beginner example

A student asks an agent to write a function to reverse a string. The agent writes it runs a test the test fails because the function returns the original string unchanged and the agent fixes the one missing slice operation.

### 6.2 Intermediate example

A developer asks an agent to fix a bug in a data parser. The agent proposes a patch the test suite still fails one edge case involving empty input and the agent narrows its fix to handle that exact case using the failing test's exact assertion message.

The verifier in that example is just a test file run in a separate Python process. The code below shows the real mechanism. Two candidate versions of parse_amount stand in for what a model would write on its first and second attempt. Each one is run against the tests in a temporary file and the last line of the error is captured as the exact signal for the next fix.

```python
import subprocess
import sys
import tempfile
from pathlib import Path

TESTS = """
assert parse_amount("1,250.50") == 1250.5
assert parse_amount("  99 ") == 99.0
assert parse_amount("") == 0.0, "empty input should return 0.0"
print("all tests passed")
"""

CANDIDATES = [
    'def parse_amount(text):\n    return float(text.replace(",", ""))\n',
    'def parse_amount(text):\n    text = text.strip().replace(",", "")\n    return float(text) if text else 0.0\n',
]


def run_tests(code: str) -> tuple[bool, str]:
    with tempfile.TemporaryDirectory() as folder:
        path = Path(folder) / "candidate.py"
        path.write_text(code + TESTS)
        result = subprocess.run(
            [sys.executable, str(path)], capture_output=True, text=True, timeout=10
        )
    if result.returncode == 0:
        return True, result.stdout.strip()
    return False, result.stderr.strip().splitlines()[-1]


for attempt, code in enumerate(CANDIDATES, start=1):
    passed, message = run_tests(code)
    print(f"Attempt {attempt}: {'PASS' if passed else 'FAIL'} -> {message}")
    if passed:
        break

```

The first attempt crashes on the empty string and the verifier reports ValueError: could not convert string to float: ''. That one line tells the model exactly which input broke and why. The second attempt strips spaces and returns 0.0 for empty input so every assertion passes. In a real agent the second candidate would come from an LLM call that was given the first version plus that error line.

### 6.3 Real-world production example

> 💡 **Automated Bug Fixing in a CI Pipeline**
> 
> A software company's coding agent picks up a failing build reads the exact test failure from the CI logs proposes a patch and reruns the test suite in a sandbox. If the suite still fails it reads the new error and tries again up to a fixed retry limit before opening a pull request only once every test passes.

---

## 7. Code Implementation

### 7.1 Complete implementation

```python
# A minimal Self-Correction agent that writes a function, verifies
# it against test cases, and fixes it using the exact failure.

from dataclasses import dataclass, field


@dataclass
class SelfCorrectingAgent:
    max_retries: int = 4
    attempts: list = field(default_factory=list)

    def generate(self, task: str, failures: list):
        # In production this is an LLM call that receives the task and
        # the exact failures from the last attempt. Here we simulate a
        # model that picks a better version based on what failed.
        if not failures:
            return lambda s: s  # first try, bug: does not reverse at all
        if any("'abc'" in f and "returned 'abc'" in f for f in failures):
            return lambda s: s[1:]  # second try, bug: drops the first character
        return lambda s: s[::-1]  # third try, correct

    def verify(self, func) -> list:
        # The verifier: a small set of objective test cases.
        cases = [("abc", "cba"), ("", ""), ("x", "x")]
        failures = []
        for input_val, expected in cases:
            try:
                actual = func(input_val)
            except Exception as exc:
                failures.append(f"reverse({input_val!r}) raised {exc!r}")
                continue
            if actual != expected:
                failures.append(
                    f"reverse({input_val!r}) returned {actual!r}, expected {expected!r}"
                )
        return failures

    def run(self, task: str):
        failures = []
        for attempt in range(1, self.max_retries + 1):
            func = self.generate(task, failures)
            failures = self.verify(func)
            self.attempts.append((attempt, failures))
            if not failures:
                return func, attempt
        return func, self.max_retries


if __name__ == "__main__":
    agent = SelfCorrectingAgent()
    task = "write a function that reverses a string"
    print(f"Task: {task}\n")

    final_func, attempts_used = agent.run(task)

    for attempt_num, failures in agent.attempts:
        status = "all tests passed" if not failures else f"{len(failures)} failure(s)"
        print(f"Attempt {attempt_num}: {status}")
        for failure in failures:
            print(f"  - {failure}")

    print(f"\nConverged after {attempts_used} attempt(s).")
    print(f"reverse('hello') = {final_func('hello')}")

```

Running it shows the loop converging. Attempt 1 fails one test because nothing is reversed. Attempt 2 fixes that but now drops a character so two tests fail. Attempt 3 passes all three tests and the loop stops. Notice that a fix can introduce a new failure which is why the verifier always reruns every test and not only the one that failed before.

### 7.2 Code explanation

- generate() stands in for the LLM writing code and receives the previous attempt's failures so each new version is chosen using the exact feedback
- verify() is the objective checker running fixed test cases and returning a precise failure message for each one including any exception the code raised
- run() loops generate and verify up to max_retries stopping as soon as every test case passes
- attempts stores every attempt's failures useful for seeing exactly how the agent converged
- The failure messages include the input actual and expected values exactly the kind of concrete signal a real fix prompt would use

### 7.3 Best coding practices

- Always run the verifier in an isolated sandboxed environment when it executes generated code
- Feed the exact failure message to the fix step not a summary or a paraphrase of it
- Rerun all previously passing checks after every fix to catch regressions the fix might introduce
- Set a hard retry limit and a clear escalation path for when the limit is hit

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pytest and unittest for verifying generated Python code
- Ruff and mypy for fast lint and type checks before any test runs
- Python's subprocess module with a timeout for a simple local verifier as shown in section 6.2

### 8.2 Frameworks

- The code interpreter tool in the OpenAI Responses API which lets a model run Python in a hosted sandbox and react to errors
- LangGraph for building an explicit generate verify fix graph with a conditional edge back to the fix node
- AutoGen code executor agents and their successor Microsoft Agent Framework for a writer and executor pairing

### 8.3 Tools

- Sandboxed execution environments like Docker containers Firecracker microVMs or hosted sandboxes such as E2B for running untrusted generated code safely
- CI systems like GitHub Actions for surfacing exact test failures to a coding agent
- Static analyzers for catching issues before code ever runs

### 8.4 When to use each

- Use a full test suite as the verifier when correctness matters more than speed
- Use a linter or static analyzer as a fast first-pass verifier before running slower tests
- Use a sandboxed execution environment whenever the agent's own generated code needs to run as part of verification

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Fixes are grounded in an objective checkable signal rather than opinion
- Converges reliably on tasks with a clear right answer
- Produces an auditable trail of exactly what was wrong and how it was fixed

### 9.2 Drawbacks

- Only works when an objective verifier actually exists for the task
- Running real verifiers especially full test suites adds latency and infrastructure cost
- A flaky or wrong verifier will send the agent chasing a fix for a problem that does not exist

### 9.3 Trade-offs

- More thorough verifiers catch more real bugs but cost more time and compute to run
- Targeted patches are safer than full rewrites but can sometimes miss a deeper structural problem

### 9.4 Common mistakes

- Running generated code outside a sandbox exposing the system to unsafe operations
- Summarizing the verifier's error instead of passing the exact message to the fix step
- Not rerunning previously passing checks after a fix missing a newly introduced regression
- Letting the agent edit the tests or hardcode the expected values so the verifier passes without the real bug being fixed. Keep tests read-only for the agent and review any change it makes to them

---

## 10. Best Practices

### 10.1 Industry standards

- Treat the verifier's output as the source of truth not the model's own assessment
- Always sandbox execution of generated code

### 10.2 Optimization techniques

- Run cheap checks like a linter before expensive ones like a full test suite
- Cache verifier results for unchanged parts of the output between retries

### 10.3 Performance recommendations

- Cap retries at a small number typically three to five before escalating to a human
- Parallelize independent verifiers like tests and a linter instead of running them sequentially

---

## 11. Real Company Usage

### 11.1 GitHub

The GitHub Copilot coding agent works on an issue inside a GitHub Actions environment. It can build the project and run its tests and linters there and it keeps changing the code when they fail before it opens a pull request for review.

### 11.2 OpenAI Codex

OpenAI's Codex coding agent runs each task in an isolated cloud container with the repository checked out. It runs the project's tests and shows the test logs as evidence alongside its proposed change so a reviewer can check the verifier result directly.

### 11.3 Replit

Replit Agent builds apps inside a live Replit workspace. When the app fails to start or throws an error it reads the console output and edits the code to fix it which is the execute and fix loop from this lesson.

### 11.4 Cursor

Cursor's agent mode reads linter and type checker errors after it edits files and can fix those errors automatically. The linter acts as the fast first verifier.

### 11.5 Google DeepMind AlphaCode

AlphaCode generated a very large number of candidate programs for each competitive programming problem and ran them against the example tests in the problem statement. Candidates that failed were filtered out before a small set was submitted. This is the verify step used as a filter rather than a fix loop.

### 11.6 SWE-agent

SWE-agent from Princeton is an open source research agent that fixes real GitHub issues. It edits files runs the code and tests through a command line interface built for the model and uses the results to decide its next edit. Its benchmark SWE-bench scores an agent only by whether the project's hidden tests pass after the change.

### 11.7 Production architecture

### Each of these systems follows the architecture from section 5: generated output checked by real objective verifiers in a sandbox with failures fed back as exact error signals that drive the next fix.

Every one of these systems follows the architecture from section 5: generated output checked by real objective verifiers with failures fed back as exact structured error signals the agent fixes directly.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a coding agent that writes a small Python function from a spec runs it against a provided set of unit tests in a sandbox and iterates on the exact failing assertion until every test passes.

### 12.2 Step-by-step implementation

1. Write a generator prompt that produces a function implementation from a spec and function signature
2. Write a set of unit tests covering normal cases and at least one edge case
3. Run the generated function against the tests in a sandboxed subprocess
4. Capture the exact assertion failure including expected and actual values for any failing test
5. Write a fix prompt that gives the agent the current code and the exact failure asking for a targeted patch
6. Loop verify and fix up to a retry limit then report the final result and how many attempts it took

### 12.3 Production-ready approach

In production run the sandboxed execution in a container with strict resource and network limits and store every attempt's code and test result so a human can audit exactly how the agent converged on the final fix.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- A verifier that silently times out and gets treated as a pass
- A fix step that rewrites unrelated code alongside the actual fix introducing new regressions

### 13.2 Debugging techniques

- Replay a single failed attempt in isolation with the exact same error to confirm the fix prompt actually works
- Diff each attempt's output against the previous one to confirm changes are targeted not sweeping rewrites

### 13.3 Monitoring

- Track the average number of retries needed to converge since a rising average signals a harder or more ambiguous task mix
- Track the escalation rate how often the retry limit is hit without success

### 13.4 Logging

- Log every attempt's output the verifier's exact result and whether it passed
- Tag each run with a shared ID so the full correction history can be reconstructed

### 13.5 Security

- Never execute generated code outside a sandboxed resource-limited environment
- Restrict network access from the sandbox to prevent generated code from reaching external systems

### 13.6 Cost optimization

- Run fast cheap checks like a linter before expensive full test suites
- Cache passing verifier results so unchanged code is not re-verified on every retry

---

## 14. Summary

### 14.1 Key takeaways

- Self-correction pairs an agent with an objective verifier instead of a subjective critic
- Exact error traces not vague summaries are what makes the fix step effective
- A hard retry limit and an escalation path are essential for production use

### 14.2 Important points to remember

- Self-correction only works when a real objective verifier exists for the task
- Targeted patches based on the exact error tend to be safer than full rewrites
- The next lesson Iterative Refinement generalizes this loop into repeated improvement passes even without a single pass or fail checker.

### 14.3 Quick revision

Self-correction means checking an agent's output against an objective verifier a test a linter an execution result and fixing exactly what that verifier flags looping until it passes or a retry limit is hit. It is the pattern behind most reliable coding agents. The next lesson Iterative Refinement looks at generalizing this same fix-and-recheck idea into repeated improvement passes when there is no single objective checker to pass or fail against.

---

![A diagram pointing from this lesson Self-Correction Pattern to the next lesson Iterative Refinement](../images/self-correction-pattern/1785915260588-697217510.png)

*Next up: generalizing correction into repeated rounds of improvement.*

