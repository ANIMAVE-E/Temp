# Code Generation Pipeline

*AI Engineer › LangGraph › Advanced Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/code-generation-pipeline

Research Pipeline in the previous topic specialised the multi step capstone for research. Code Generation Pipeline specialises it for writing code. It combines Module 16's coding agent with Module 26's test based verification and Module 4's loop edge and Module 20's attempt cap. The agent writes code and runs it against tests in an isolated process and revises it with the exact failure until the tests pass.

Code is different from most model output because it can be checked objectively by running it. A summary needs a critic with an opinion. A function either passes its tests or it does not. This pipeline uses that signal instead of asking the model whether its own code looks right.

![Code Generation Pipeline writes runs and fixes code a complete coding capstone agent](../images/code-generation-pipeline/1786095744291-514665409.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team's coding assistant generated helper functions and returned them without running them. Developers kept finding off by one errors and missed edge cases that looked fine on screen. The team rebuilt it as a Code Generation Pipeline. Each generated function was run against tests in a separate locked down process. On failure the exact assertion message went back to the model for a fix. A cap of three attempts kept latency bounded and failures after the cap were shown with the failing test. Far fewer broken functions reached developers.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Generated code that is never run can contain bugs that reasoning alone does not catch: an empty input or a boundary value or a wrong assumption about a library. Running untrusted generated code carelessly creates a second problem because the code could delete files or read secrets or make network calls.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A Code Generation Pipeline gives the model an objective pass or fail signal and a precise error to fix. It runs the code in isolation so mistakes and malicious output cannot harm the host. A bounded loop keeps cost and latency predictable.

---

## 2. Core Concepts

### 2.1 Generation exactly Module 16

A generation node shaped like Module 16's coding agent writes the first attempt from the task description. Ask for the code inside a python code block and extract it with a regular expression. Do not use str.strip with a fence string because strip removes any of those characters from both ends and can cut off real code as section 5.1 shows.

### 2.2 Genuine execution and testing exactly Module 26

A test node writes the code and the tests to a temporary file and runs it in a separate Python process with a timeout. Exit code zero means every assertion passed. Otherwise the last line of stderr is the failure message such as an AssertionError that names is_leap_year(1900) with its actual and expected values. Assertion messages that include the input and the expected value make this feedback far more useful.

### 2.3 A bounded regeneration loop exactly Module 4

On failure a conditional edge from Module 4 sends the graph back to generation with the previous code and the failure message. A counter in state stops the loop after a fixed number of attempts as in Module 20. This is the same shape as the Reflection Agent from the start of this module with a test run replacing the critic.

### 2.4 Sandboxed execution a genuine safety requirement

A subprocess with a timeout limits run time but it is not a security sandbox. The code still runs as your user with access to files and the network. Production systems run generated code in a container with no network and a read only file system and CPU and memory limits or in a microVM or a hosted code sandbox. Never run generated code in the same process as the agent.

### 2.5 Where the tests come from

The best tests come from the user or the existing codebase because they encode what the code must really do. Model generated tests are useful for extra edge cases but if the same model writes both the code and the tests they can share the same mistake. A common approach is to keep a fixed set of human written tests as the gate and to use generated tests only as extra hints during the loop.

| Test source | Strength | Risk |
|---|---|---|
| User or repository tests | Encode real requirements | May not exist for new code |
| Model generated tests | Cheap extra edge cases | Can share the code's misunderstanding |
| Human reviewed generated tests | Good coverage with a check | Needs reviewer time |

| Piece | Sourced from |
|---|---|
| Writing the code | Module 16 Coding Agent |
| Objectively verifying it | Module 26 Testing |
| Looping back with the failure | Module 4 loop edge |
| Attempt cap | Module 20 retry policies |
| Isolated execution | Module 25 Security practices |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow a complete Code Generation Pipeline**
> 
> - Generate code for the task and extract it from the code block.
> - Write the code and the tests to a temporary file and run them in an isolated process with a timeout.
> - If a test fails send the previous code and the exact failure message back to generation.
> - Stop when the tests pass or the attempt cap is reached and return the code with its pass status.

![Code generated tests run looping back to regenerate on failure otherwise returning working code](../images/code-generation-pipeline/1786095746391-504176979.png)

---

## 4. Architecture & System Design

### 4.1 A sandboxed test-and-regenerate loop

Generation and testing form a bounded cycle like the Reflection Agent but an objective test result drives the loop instead of a self critique. State holds the task and the tests and the latest code and the last error and the pass flag and the attempt count. The test node is the only place that executes code and it should be the only node with access to the sandbox.

---

## 5. Examples

### 5.1 A simple example

Extracting code from a model reply. The original version of this lesson used strip with a fence string. When the model returns code without a fence that strip silently removes the trailing n from return 2 * n. A regular expression for the fenced block is the safe way.

```python
import re

reply = "def double(n):\n    return 2 * n"

broken = reply.strip().strip("```python").strip("```")
print(broken.splitlines()[-1])

FENCE = re.compile(r"```(?:python)?\s*\n(.*?)```", re.DOTALL)

def extract_code(reply: str) -> str:
    match = FENCE.search(reply)
    return (match.group(1) if match else reply).strip()

print(extract_code(reply).splitlines()[-1])
print(extract_code("Sure:\n```python\nprint('hi')\n```\nDone.").strip())
```

Output:

```text
    return 2 * 
    return 2 * n
print('hi')
```

### 5.2 A slightly bigger example

Turning test cases into precise feedback. Each assertion message names the input and the actual and expected values so the failure line can go straight back to the model. The generated leap year function forgets the century rule and the feedback says exactly which case broke.

```python
import subprocess
import sys

generated = """
def is_leap_year(year: int) -> bool:
    return year % 4 == 0
"""

cases = [(2024, True), (2023, False), (2000, True), (1900, False)]
tests = "\n".join(
    f"assert is_leap_year({y}) == {expected}, 'is_leap_year({y}) returned ' + str(is_leap_year({y})) + ', expected {expected}'"
    for y, expected in cases
)

result = subprocess.run([sys.executable, "-I", "-c", generated + "\n" + tests], capture_output=True, text=True, timeout=5)
feedback = result.stderr.strip().splitlines()[-1] if result.returncode else "all tests passed"
print(feedback)
```

Output:

```text
AssertionError: is_leap_year(1900) returned True, expected False
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A code assistance product ran every generated function through this pipeline before showing it to a developer. Tests came from the developer's request plus a few generated edge cases that a human reviewed once. Code ran in a container with no network and a two second timeout. Most functions passed on the first or second attempt. The ones that hit the cap were shown with the failing test so the developer knew exactly what was left to fix.

---

## 6. Code Implementation

Two helpers that every Code Generation Pipeline needs. extract_code pulls the code out of a fenced block. run_tests writes the code and tests to a temporary directory and runs them with the current interpreter in isolated mode with an empty environment and a timeout. It returns the pass flag and the failure line. This limits damage but it is still not a full sandbox.

```python
import re
import subprocess
import sys
import tempfile
from pathlib import Path

FENCE = re.compile(r"```(?:python)?\s*\n(.*?)```", re.DOTALL)

def extract_code(reply: str) -> str:
    match = FENCE.search(reply)
    return (match.group(1) if match else reply).strip()

def run_tests(code: str, tests: str, timeout: float = 5.0) -> tuple[bool, str]:
    with tempfile.TemporaryDirectory() as workdir:
        script = Path(workdir) / "check.py"
        script.write_text(f"{code}\n\n{tests}\n")
        try:
            result = subprocess.run(
                [sys.executable, "-I", str(script)],
                cwd=workdir,
                capture_output=True,
                text=True,
                timeout=timeout,
                env={},
            )
        except subprocess.TimeoutExpired:
            return False, f"Timed out after {timeout}s"
    if result.returncode == 0:
        return True, result.stdout.strip()
    return False, result.stderr.strip().splitlines()[-1]

reply = "Here you go:\n```python\ndef add(a, b):\n    return a + b\n```\nHope this helps."
code = extract_code(reply)
print(repr(code))
print(run_tests(code, "assert add(2, 3) == 5\nprint('ok')"))
print(run_tests(code, "assert add(2, 3) == 6, 'add(2, 3) should be 6'"))
print(run_tests("while True:\n    pass", "", timeout=1))
```

Output:

```text
'def add(a, b):\n    return a + b'
(True, 'ok')
(False, 'AssertionError: add(2, 3) should be 6')
(False, 'Timed out after 1s')
```

---

## 7. Libraries & Ecosystem

- subprocess with sys.executable and the -I flag and a timeout for local runs during development.
- Docker or another container runtime with networking disabled and resource limits for production execution.
- Hosted sandboxes such as E2B or microVM based isolation such as Firecracker when many users run generated code.
- pytest from Module 26 when tests grow beyond a few assertions.
- add_conditional_edges from Module 4 and an attempt counter from Module 20 for the bounded loop.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Catches real bugs through execution that reading the code would miss.
- The failure message gives the model something concrete to fix.
- The attempt cap keeps the pipeline bounded in cost and time.
- The pass flag tells the user whether the code was verified.

### 8.2 Limitations

- Needs proper isolation infrastructure which is real engineering and security work.
- Tests are only as good as their coverage. Weak tests let bugs through.
- If the same model writes the code and the tests both can share the same misunderstanding.
- Each attempt costs a model call and a test run so hard tasks take longer.

### 8.3 Alternatives to consider

When the task is extracting and structuring information from documents rather than writing code the next topic Document Processing Pipeline applies a similar complete structure with schema validation as the check.

---

## 9. Best Practices

- Run generated code only in an isolated environment with no network and strict time and memory limits.
- Extract code with a regular expression and never with str.strip on fence characters.
- Write assertion messages that include the input and the expected and actual values.
- Prefer tests written or reviewed by a human over tests the model writes for its own code.
- Return the pass status and attempt count with the code.

---

## 10. Real Company Usage

AlphaCodium by Ridnik and others (2024) used an iterative flow of generating code and running it on public and generated tests and fixing failures. On the CodeContests benchmark it reported raising GPT-4 accuracy from about 19 percent with a single prompt to about 44 percent. LangGraph has a tutorial that builds a code generation loop with self correction based on these ideas.

SWE-bench evaluates coding agents by applying their patch to a real repository and running the project's own tests. That benchmark made test execution the standard way to judge coding agents.

Hosted code execution features such as OpenAI's code interpreter tool run model written code in a sandboxed container rather than on the application server. Services such as E2B offer the same kind of isolated sandbox for your own agents.

---

## 11. Hands-on Project

Here is a runnable Code Generation Pipeline graph. A scripted coder stands in for the LLM. Its first attempt ignores punctuation in a palindrome check and fails a test. The exact assertion message goes back in the next prompt and the second attempt passes. Tests run in a separate isolated Python process with a timeout.

```python
import re
import subprocess
import sys
import tempfile
from pathlib import Path
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

MAX_ATTEMPTS = 3
FENCE = re.compile(r"```(?:python)?\s*\n(.*?)```", re.DOTALL)

class ScriptedCoder:
    def __init__(self, replies: list[str]):
        self.replies = replies
        self.prompts: list[str] = []

    def invoke(self, prompt: str) -> str:
        self.prompts.append(prompt)
        return self.replies[min(len(self.prompts) - 1, len(self.replies) - 1)]

def extract_code(reply: str) -> str:
    match = FENCE.search(reply)
    return (match.group(1) if match else reply).strip()

def run_tests(code: str, tests: str, timeout: float = 5.0) -> tuple[bool, str]:
    with tempfile.TemporaryDirectory() as workdir:
        script = Path(workdir) / "check.py"
        script.write_text(f"{code}\n\n{tests}\n")
        try:
            result = subprocess.run([sys.executable, "-I", str(script)], cwd=workdir,
                                    capture_output=True, text=True, timeout=timeout, env={})
        except subprocess.TimeoutExpired:
            return False, f"Timed out after {timeout}s"
    if result.returncode == 0:
        return True, ""
    return False, result.stderr.strip().splitlines()[-1]

class State(TypedDict, total=False):
    task: str
    tests: str
    code: str
    error: str
    passed: bool
    attempts: int

def build(coder: ScriptedCoder):
    def generate(state: State) -> dict:
        if state.get("error"):
            prompt = (f"{state['task']}\nYour previous code:\n{state['code']}\n"
                      f"It failed this test:\n{state['error']}\nReturn the fixed function in a python code block.")
        else:
            prompt = f"{state['task']}\nReturn only the function in a python code block."
        return {"code": extract_code(coder.invoke(prompt)), "attempts": state.get("attempts", 0) + 1}

    def test(state: State) -> dict:
        passed, error = run_tests(state["code"], state["tests"])
        print(f"attempt {state['attempts']}: {'PASS' if passed else error}")
        return {"passed": passed, "error": error}

    def route(state: State) -> str:
        return "done" if state["passed"] or state["attempts"] >= MAX_ATTEMPTS else "retry"

    builder = StateGraph(State)
    builder.add_node("generate", generate)
    builder.add_node("test", test)
    builder.add_edge(START, "generate")
    builder.add_edge("generate", "test")
    builder.add_conditional_edges("test", route, {"retry": "generate", "done": END})
    return builder.compile()

coder = ScriptedCoder([
    "```python\ndef is_palindrome(s: str) -> bool:\n    s = s.lower()\n    return s == s[::-1]\n```",
    "```python\ndef is_palindrome(s: str) -> bool:\n    cleaned = [c.lower() for c in s if c.isalnum()]\n    return cleaned == cleaned[::-1]\n```",
])
tests = """
assert is_palindrome("Racecar") is True
assert is_palindrome("hello") is False
assert is_palindrome("") is True
assert is_palindrome("A man, a plan, a canal: Panama") is True, "should ignore spaces and punctuation"
"""
task = "Write is_palindrome(s: str) -> bool that ignores case, spaces and punctuation."

result = build(coder).invoke({"task": task, "tests": tests})
print(f"passed={result['passed']} after {result['attempts']} attempts")
print(result["code"])
print("feedback sent on attempt 2 included the failing test:", "should ignore spaces" in coder.prompts[1])
```

Output:

```text
attempt 1: AssertionError: should ignore spaces and punctuation
attempt 2: PASS
passed=True after 2 attempts
def is_palindrome(s: str) -> bool:
    cleaned = [c.lower() for c in s if c.isalnum()]
    return cleaned == cleaned[::-1]
feedback sent on attempt 2 included the failing test: True
```

The first attempt fails on the Panama test with the message from its assertion. That message appears in the second prompt and the fixed function passes every test. For production replace ScriptedCoder with a small wrapper whose invoke calls ChatOpenAI and returns the reply content and run the tests in a container.

---

## 12. Production Tips & Debugging

- Treat generated code as untrusted input at all times.
- Log every attempt with its code and failure line so you can see where the model struggles.
- Track pass rate on the first attempt and after the cap in Module 21's metrics.
- Add a timeout to every run because generated code can loop forever.
- Keep a library of known edge cases for each kind of function and add them to the tests.

> **Common mistake**
> 
> Running model generated code in the same process or on the same machine as the agent without isolation. One bad line can delete files or leak API keys from the environment or call internal services.

---

## 13. Summary

A Code Generation Pipeline runs generated code against Module 26's tests in an isolated process and loops back with the exact failure until the tests pass or the attempt cap is reached. It replaces the model's opinion of its own code with an objective test result.

- It combines Module 16's coding agent with Module 26's execution based testing in a bounded loop.
- Extract code safely and write assertion messages that make good feedback.
- A subprocess is not a sandbox. Use containers or microVMs for real isolation.
- The next topic Document Processing Pipeline applies a complete capstone structure to extracting information from real documents.

