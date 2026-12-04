# Coding Agent

*AI Engineer › LangGraph › Multi-Agent Systems* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/coding-agent

Research Agent covered gathering information. A coding agent is another common worker specialty. It writes code and runs tests and fixes the code until the tests pass. It relies heavily on Module 4's Loop Edge because code is rarely right on the first try.

The core pattern is simple to state. Write code. Run it against tests. If a test fails feed the error back and fix the code. Stop when the tests pass or the attempt limit is reached. This is how a developer works too. The key difference is that the agent's code must run somewhere safe.

![A coding request a coding agent generated code tested and refined](../images/coding-agent/1786088787713-312071082.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team's first coding agent generated code once and returned it unchecked. Many replies had bugs that a single test would have caught. They added a step that ran the code against tests and fed any failure back to the model. Most bad first attempts were fixed in one more round before a user ever saw them.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A model that writes code in one shot with no checks sometimes returns code that does not work. A developer avoids this by running the code and its tests. An agent needs the same habit. It also needs a safe place to run code it wrote itself.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A coding agent that runs its own code against tests and loops to fix failures gives far more reliable results than one that just generates code and stops. Tests also give the agent a clear definition of done.

---

## 2. Core Concepts

### 2.1 Generate then execute

The first step is generating code with a model node as in Module 7. The model often wraps its reply in markdown fences. So the agent must pull the code out before running it. The second step is running that code together with tests. Executing code is a tool like the Custom Tools from Module 9.

### 2.2 Checking for success

Success should mean the tests passed and not just that the code ran. A function definition always runs without error even when its logic is wrong. Give the agent tests with clear assert messages. Then a failure tells the model exactly what went wrong such as factorial(5) returned 24.

### 2.3 Looping to fix failures

On a failure the agent sends the previous code and the error back to the model and asks for a fix. Module 4's Loop Edge takes it back to the run step. The loop stops when the tests pass or a maximum attempt count is reached. Some failures cannot be fixed automatically and the cap stops the agent wasting calls on them.

### 2.4 Sandboxed execution matters

Model-generated code is untrusted. It could delete files or read secrets or loop forever. Never run it with exec inside your application process. The examples here run it in a separate Python process with a timeout. That protects against hangs and crashes but it is not a security sandbox. In production run the code in an isolated container or micro VM with no secrets and limited network and CPU and memory and time.

| Step | Purpose |
|---|---|
| Generate code | Produce an attempt and strip markdown fences |
| Run tests | Execute code plus tests in an isolated process with a timeout |
| Check | Tests passed or a clear error message |
| Loop on failure | Send code and error back for a fix up to a limit |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow building a coding agent**
> 
> - Start from a task and a set of tests.
> - Generate code and extract it from any markdown fences.
> - Run the code and tests in an isolated process with a timeout.
> - If the tests pass return the code.
> - If they fail send the code and the error back for a fix. Stop after a fixed number of attempts.

![Writing code running it checking if it passes looping to fix or finishing when done](../images/coding-agent/1786088789761-773588401.png)

---

## 4. Architecture & System Design

### 4.1 Mirroring real developer workflow

The write run check fix loop mirrors how a developer works. The agent does not accept its first attempt. It iterates until the tests say the code is correct.

### 4.2 Where the code runs

The run step is the riskiest part of the system. There are three common levels. A subprocess with a timeout is fine for learning and for trusted local scripts. A container with no network and resource limits is the usual production choice. Hosted sandbox services such as E2B or Modal sandboxes give each run a fresh isolated machine. Whatever you pick pass no API keys or database credentials into the environment.

### 4.3 Tests decide when the agent is done

Without tests the agent can only check that code runs. With tests it can check that code is correct. Tests can come from the user or from the task or from a separate step that writes them before any code. That last idea is test driven development for agents. A reviewer agent later in this module can also check the tests themselves.

---

## 5. Examples

### 5.1 A simple example

A coding agent writes an is_palindrome function and runs it against three tests. It loops if any test fails. Section 6 shows the code.

### 5.2 A slightly bigger example

A bug fixing agent starts from a factorial function with an off by one error. The first test run fails and the agent fixes the code until the tests pass. Section 11 builds this.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A data analysis tool uses a coding agent to write pandas scripts for files that analysts upload. Each script runs in a container with the uploaded file mounted read only and no network. Checks confirm the output has the expected columns and row count. If a check fails the error goes back to the model. The analyst only sees a script that already ran successfully.

---

## 6. Code Implementation

A coding agent that writes code for a task and runs it against tests in a separate Python process. extract_code removes markdown fences. The loop stops after three attempts. You need an OPENAI_API_KEY to run it.

```python
import os
import re
import subprocess
import sys
import tempfile
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini", temperature=0)
MAX_ATTEMPTS = 3

class State(TypedDict):
    task: str
    tests: str
    code: str
    error: str
    attempts: int

def extract_code(text: str) -> str:
    match = re.search(r"```(?:python)?\n(.*?)```", text, re.DOTALL)
    return (match.group(1) if match else text).strip()

def generate_code(state: State) -> dict:
    prompt = (
        f"Write Python code for this task: {state['task']}\n"
        f"It must pass these tests:\n{state['tests']}\n"
        "Return only the code."
    )
    if state["error"]:
        prompt += f"\n\nYour previous code was:\n{state['code']}\nIt failed with:\n{state['error']}\nFix it."
    response = model.invoke(prompt)
    return {"code": extract_code(response.content), "attempts": state["attempts"] + 1}

def run_tests(state: State) -> dict:
    with tempfile.NamedTemporaryFile("w", suffix=".py", delete=False) as f:
        f.write(state["code"] + "\n\n" + state["tests"] + "\n")
        path = f.name
    try:
        proc = subprocess.run([sys.executable, path], capture_output=True, text=True, timeout=10)
    except subprocess.TimeoutExpired:
        return {"error": "Timed out after 10 seconds"}
    finally:
        os.remove(path)
    return {"error": proc.stderr.strip()[-1500:] if proc.returncode != 0 else ""}

def should_retry(state: State) -> str:
    if not state["error"] or state["attempts"] >= MAX_ATTEMPTS:
        return "done"
    return "retry"

builder = StateGraph(State)
builder.add_node("generate_code", generate_code)
builder.add_node("run_tests", run_tests)
builder.add_edge(START, "generate_code")
builder.add_edge("generate_code", "run_tests")
builder.add_conditional_edges("run_tests", should_retry, {"retry": "generate_code", "done": END})
coding_agent = builder.compile()

tests = """assert is_palindrome("Madam") is True
assert is_palindrome("never odd or even") is True
assert is_palindrome("hello") is False
print("all tests passed")"""

result = coding_agent.invoke({
    "task": "a function is_palindrome(text) that ignores case and spaces",
    "tests": tests, "code": "", "error": "", "attempts": 0,
})
print(result["code"])
print("Attempts:", result["attempts"], "| Status:", "passed" if not result["error"] else "failed")

```

A typical run prints something like this. The code the model writes will vary and it often passes on the first attempt.

```python
def is_palindrome(text):
    cleaned = text.replace(" ", "").lower()
    return cleaned == cleaned[::-1]
Attempts: 2 | Status: passed
```

In this run the first attempt compared the text with its reverse without removing spaces or case. The test for Madam failed with an AssertionError. That error went back to the model with the old code and the second attempt passed. Because success is judged by the tests the agent cannot claim success for code that only defines a function.

---

## 7. Libraries & Ecosystem

- Python's subprocess module with a timeout for running code outside your app process while learning.
- Docker containers or hosted sandboxes such as E2B and Modal for isolated execution in production.
- pytest or plain assert statements as the tests that decide when the agent is done.
- Module 4's Loop Edge for the write run check fix cycle.
- Module 9's Tool Errors guidance for turning failures into useful messages for the model.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Far more reliable than one-shot code generation with no checks.
- Tests give a clear objective definition of done.
- Error messages give the model concrete information to fix.
- Reuses Module 4's loop and Module 9's error handling with no new mechanism.

### 8.2 Limitations

- It needs a safe execution environment. That is real infrastructure and not optional.
- The agent is only as good as the tests. Weak tests let wrong code pass.
- A maximum attempt count is essential because not every failure can be fixed automatically.
- A model may try to make tests pass by special casing the test inputs. Review or hidden tests help.

### 8.3 Alternatives to consider

Reviewer Agent the next topic covers a specialist that reviews code that is already written instead of generating new code. A coding agent and a reviewer agent often work as a pair.

---

## 9. Best Practices

- Never run model-generated code with exec in your application process. Use an isolated process at least and a container or sandbox in production.
- Judge success by tests and not by whether the code runs.
- Send the previous code and the exact error back with each fix request.
- Cap the number of attempts and return a clear failure when the cap is reached.

---

## 10. Real Company Usage

OpenAI's Codex runs each coding task in its own cloud sandbox with the user's repository loaded. It runs tests and commands there before proposing changes. GitHub's Copilot coding agent works in a similar way inside a GitHub Actions environment and opens a pull request.

Benchmarks such as SWE-bench measure coding agents in exactly this way. Each task is a real GitHub issue and the agent's patch counts only if the project's tests pass.

Teams running coding agents track how many attempts a typical task needs and how often the cap is hit. A rising number of attempts usually points to a prompt or test problem rather than a model problem.

---

## 11. Hands-on Project

Here is a bug fixing agent. It starts by running the tests on code with an off by one error. The first run always fails. The agent then asks the model for a fix and runs the tests again. The history shows every run. You need an OPENAI_API_KEY to run it.

```python
import operator
import os
import re
import subprocess
import sys
import tempfile
from typing import Annotated, TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini", temperature=0)
MAX_FIXES = 3

class State(TypedDict):
    code: str
    tests: str
    error: str
    fixes: int
    history: Annotated[list[str], operator.add]

def extract_code(text: str) -> str:
    match = re.search(r"```(?:python)?\n(.*?)```", text, re.DOTALL)
    return (match.group(1) if match else text).strip()

def run_tests(state: State) -> dict:
    with tempfile.NamedTemporaryFile("w", suffix=".py", delete=False) as f:
        f.write(state["code"] + "\n\n" + state["tests"] + "\n")
        path = f.name
    try:
        proc = subprocess.run([sys.executable, path], capture_output=True, text=True, timeout=10)
        error = proc.stderr.strip().splitlines()[-1] if proc.returncode != 0 else ""
    except subprocess.TimeoutExpired:
        error = "Timed out after 10 seconds"
    finally:
        os.remove(path)
    return {"error": error, "history": [f"run {len(state['history']) + 1}: {error or 'passed'}"]}

def fix_code(state: State) -> dict:
    response = model.invoke(
        "Fix this Python code so the tests pass. Return only the corrected code.\n\n"
        f"Code:\n{state['code']}\n\nTests:\n{state['tests']}\n\nError:\n{state['error']}"
    )
    return {"code": extract_code(response.content), "fixes": state["fixes"] + 1}

def next_step(state: State) -> str:
    if not state["error"] or state["fixes"] >= MAX_FIXES:
        return "done"
    return "fix"

builder = StateGraph(State)
builder.add_node("run_tests", run_tests)
builder.add_node("fix_code", fix_code)
builder.add_edge(START, "run_tests")
builder.add_conditional_edges("run_tests", next_step, {"fix": "fix_code", "done": END})
builder.add_edge("fix_code", "run_tests")
bugfix_agent = builder.compile()

buggy_code = """def factorial(n):
    result = 1
    for i in range(1, n):
        result *= i
    return result"""

tests = """assert factorial(0) == 1, f'factorial(0) returned {factorial(0)}'
assert factorial(5) == 120, f'factorial(5) returned {factorial(5)}'
assert factorial(10) == 3628800, f'factorial(10) returned {factorial(10)}'"""

result = bugfix_agent.invoke({"code": buggy_code, "tests": tests, "error": "", "fixes": 0, "history": []})
print("\n".join(result["history"]))
print("Fixes used:", result["fixes"])
print(result["code"])

```

A typical run prints the following. The first line is always the same because the starting code is fixed.

```python
run 1: AssertionError: factorial(5) returned 24
run 2: passed
Fixes used: 1
def factorial(n):
    result = 1
    for i in range(1, n + 1):
        result *= i
    return result
```

The loop of range(1, n) stopped one number early so factorial(5) returned 24 instead of 120. The assert message told the model exactly that and the fix changed the range to range(1, n + 1). Try making the tests stricter such as checking that factorial(-1) raises ValueError and watch the agent need another round.

---

## 12. Production Tips & Debugging

- Never execute model-generated code in your main application process.
- Log every attempt with its code and error so you can see common failure patterns.
- Keep only the last part of long error output to save tokens. The final lines usually hold the useful message.
- Set the attempt cap from real data on how many retries actually help.

> **Common mistake**
> 
> Running model-generated code with exec inside your application process. That code can read your environment variables or delete files or hang the server. The subprocess in this lesson is a step up for learning but it is still not a sandbox. Production systems use containers or micro VMs with no secrets and strict limits.

---

## 13. Summary

A coding agent writes code and runs it against tests and fixes it in a loop. It mirrors how a developer works using Module 4's Loop Edge and Module 9's error handling.

- Judge success by tests and feed the exact error back for each fix.
- Run untrusted code in isolation and never with exec in your app process.
- Cap the number of attempts.
- The next topic Reviewer Agent covers a specialist that reviews code that is already written.

