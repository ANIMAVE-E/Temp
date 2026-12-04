# Build Your Own AI Coding Agent

*AI Engineer › Basic AI Agent Projects* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-project/build-your-own-ai-coding-agent

A coding assistant that only suggests text is not that different from autocomplete. What makes it an agent is the last step: it actually writes the change and runs it instead of leaving that to you.

Tools like Cursor Cline and Claude Code all run some version of the same loop underneath their polish. They look at the code decide what needs to change write it and then run something to check whether the change actually worked.

This project builds a small real version of that loop. It reads a tiny in-memory codebase picks the right file for a request writes new code into it and runs the result to confirm it works all in plain Python.

There is no framework and no external model call here. Every decision the agent makes that file to touch what to write whether the result passed is a plain function you can read start to finish.

![A request comes in the agent reads the codebase plans which file to change writes the new code then runs it. A failed run sends it back to rewrite the code](images/build-your-own-ai-coding-agent/1786049937243-933369028.png)

*What this project builds: read plan write run and loop on failure.*

---

## 1. Real-World Story and the Problem It Solves

> 💡 **Real-world example**
> 
> A developer asks a chat-only assistant to add input validation to a signup form. The assistant replies with a nicely formatted code snippet.
> 
> The developer still has to find the right file paste the snippet in the right spot fix the imports and run the app to see if it actually works. The assistant did the easy part and left the rest.
> 
> An agent closes that gap. It reads the actual file writes the change into it directly and runs the result itself so the loop of guessing pasting and testing is not left to a human.

This gap shows up constantly on real teams. A senior engineer can review ten small changes an hour but only if someone already wrote applied and tested each one.

A coding agent moves that grunt work off a human's plate. It still needs a human to review the final diff but the tedious middle part apply the snippet and check it runs happens without anyone touching a keyboard.

The value is not that the agent writes cleverer code than a human would. It is that the same mechanical loop read plan write run happens automatically instead of by hand every single time.

---

## 2. Core Concepts

A coding agent is really just four operations wired into a loop. Strip away the model call and the editor integration and what is left is read plan write run.

Read means loading the current state of the code before touching anything. Skipping this step is how agents overwrite work that already existed.

Plan means deciding which file and what kind of change a request actually needs. This project uses simple keyword matching instead of a real model call but the role is the same.

Write means producing the new source for the chosen file. Most agents replace the whole file rather than patching a few lines because a full rewrite is easier to reason about and verify.

Run means executing the new code and checking the result against something concrete. Without this step an agent is just a text generator that never confirms its own work.

- Read-plan-write-run loop: the four-step cycle that every coding agent is built around no matter how much tooling sits on top of it.
- File targeting: matching a request to the one file or files it is actually about before writing anything.
- Diff application: turning a planned change into an actual edit usually as a full rewrite of the target file.
- Execution and verification: running the new code and comparing the result to something expected not just checking that it ran without crashing.
- Retry on failure: writing a different version and running again when the first attempt does not pass instead of stopping.
- Scope limiting: restricting which files and commands the agent is allowed to touch so a bad plan cannot cause damage outside its lane.

### 2.1 File targeting: matching a request to a file

![A change request is scanned against file names and contents each file is scored and the highest scoring file is locked in as the target](images/build-your-own-ai-coding-agent/1786049940761-813405143.png)

*Picking the one file a request is actually about.*

### 2.2 Diff application: turning a decision into an edit

![A chosen file and change is drafted as new source code then applied as a full rewrite updating the stored codebase](images/build-your-own-ai-coding-agent/1786049942745-118153707.png)

*A full rewrite is easier to verify than a partial patch.*

```python
def read_codebase(codebase):
    """Return the current state of every file, unchanged."""
    return dict(codebase)


def write_file(codebase, filename, new_source):
    """Overwrite one file in the codebase with new source code."""
    codebase[filename] = new_source
    return codebase


if __name__ == "__main__":
    codebase = {"greet.py": "def greet(name):\n    return f'Hi {name}'\n"}

    before = read_codebase(codebase)
    print("before:", before["greet.py"].strip())

    updated = write_file(
        codebase,
        "greet.py",
        "def greet(name):\n    return f'Hello, {name}!'\n",
    )
    print("after:", updated["greet.py"].strip())

# Output:
# before: def greet(name):
#     return f'Hi {name}'
# after: def greet(name):
#     return f'Hello, {name}!'

```

---

## 3. How It Works

### 3.1 The read-plan-write-run loop step by step

> 💡 **Step-by-step workflow**
> 
> - Read every file currently in the codebase.
> - Match the request against file names or content to pick the one file that needs to change.
> - Write new code into that file.
> - Execute the file and call the function the request was about.
> - Compare the result to what was expected. If it fails write a different version and run again.

![The agent reads every file picks the one that matches the request writes new code executes it then checks the result. A mismatch sends it back to rewrite before trying again](images/build-your-own-ai-coding-agent/1786049944366-266448681.png)

*The retry step is what turns a single guess into an agent loop.*

### 3.2 Verifying the change actually worked

Running code without errors is not the same as running code correctly. A function can execute cleanly and still return the wrong value.

Verification means comparing the actual output against something concrete: an expected return value a fixed test case or a known good result. Anything less is just hoping.

When verification fails the failure needs to feed back into the plan and write steps not just print an error and stop. That feedback is what turns one guess into a loop.

```python
def apply_and_verify(codebase, filename, new_source, call, expected):
    """Write new source into the file, then execute it and check the result."""
    codebase[filename] = new_source
    try:
        compile(new_source, filename, "exec")
    except SyntaxError:
        return None, False, "syntax error"

    namespace = {}
    exec(new_source, namespace)
    result = eval(call, namespace)
    return result, result == expected, "ok"


if __name__ == "__main__":
    codebase = {}

    good_source = "def double(x):\n    return x * 2\n"
    result, passed, note = apply_and_verify(codebase, "math_ops.py", good_source, "double(21)", 42)
    print(f"good source -> result={result}, passed={passed}, note={note}")

    broken_source = "def double(x)\n    return x * 2\n"  # missing colon
    result, passed, note = apply_and_verify(codebase, "math_ops.py", broken_source, "double(21)", 42)
    print(f"broken source -> result={result}, passed={passed}, note={note}")

# Output:
# good source -> result=42, passed=True, note=ok
# broken source -> result=None, passed=False, note=syntax error

```

---

## 4. Architecture and System Design

### 4.1 Architecture diagram

![A developer request goes into the agent core that reads and writes a codebase store and runs changes in a sandboxed runner. An unverified result loops back to the agent core](images/build-your-own-ai-coding-agent/1786049946115-716463915.png)

*The three pieces every coding agent architecture needs: a core a store and a sandbox.*

### 4.2 Limiting what files the agent can touch

A planner that can pick any file at all is also a planner that can pick the wrong file. The blast radius of a bad plan should never be the whole codebase.

An allowlist is the simplest fix: keep an explicit list of files or directories the agent may write to and reject anything outside it before a single line changes.

This is the same idea behind restricted database credentials or a sandboxed shell. Constraining what a system is allowed to touch matters more than trusting it to always decide correctly.

```python
ALLOWED_FILES = {"calculator.py", "greet.py"}


def request_edit(codebase, filename, new_source, allowed=ALLOWED_FILES):
    """Only allow writes to files on an explicit allowlist."""
    if filename not in allowed:
        raise PermissionError(f"agent is not allowed to edit {filename}")
    codebase[filename] = new_source
    return codebase


if __name__ == "__main__":
    codebase = {"calculator.py": "def add(a, b):\n    return a + b\n"}

    request_edit(codebase, "calculator.py", "def add(a, b):\n    return a + b + 0\n")
    print("edited calculator.py successfully")

    try:
        request_edit(codebase, "/etc/passwd", "malicious content")
    except PermissionError as exc:
        print("blocked:", exc)

# Output:
# edited calculator.py successfully
# blocked: agent is not allowed to edit /etc/passwd

```

---

## 5. Examples

> 💡 **Real-world production example**
> 
> GitHub Copilot Workspace takes a written issue plans a set of file changes across a whole repository and opens a pull request with the result.
> 
> Under the hood it is still read plan write run: it reads the referenced files decides what needs to change writes the diff and runs the project's checks before presenting the pull request.
> 
> The polish is in the planning step understanding a vague issue well enough to scope the right files not in some different mechanism underneath.

Aider works the same way from a terminal instead of a web UI. You describe a change it reads the relevant files in your git repo writes a diff and can run your test suite before committing.

Cursor's agent mode reads open files and search results writes the edit inline in the editor and can run a terminal command to check the result all inside one session.

None of these tools invented a new category of software. They packaged the same read-plan-write-run loop this project builds with a better planner and a friendlier interface around it.

---

## 6. Code Implementation

The class below is the whole loop in miniature: a tiny codebase held in a dictionary a plan step that picks the right file a write step and a run step that actually executes the code.

```python
class CodeAgent:
    """A minimal read-plan-write-run agent for a tiny in-memory codebase."""

    def __init__(self, codebase):
        self.codebase = codebase  # filename -> source code, as a plain dict

    def read(self):
        return self.codebase

    def plan(self, request):
        # Very small planner: pick the file whose name best matches a word
        # in the request. A real agent would use an LLM call here instead.
        words = request.lower().split()
        for filename in self.codebase:
            stem = filename.replace(".py", "")
            if stem in words:
                return filename
        raise ValueError(f"no file in the codebase matches request: {request}")

    def write(self, filename, new_code):
        self.codebase[filename] = new_code

    def run(self, filename, call, expected):
        namespace = {}
        exec(self.codebase[filename], namespace)
        result = eval(call, namespace)
        passed = result == expected
        return result, passed


if __name__ == "__main__":
    codebase = {
        "calculator.py": "def add(a, b):\n    return a + b\n",
    }

    agent = CodeAgent(codebase)

    request = "add a subtract function to calculator"
    target = agent.plan(request)
    print(f"plan: editing {target}")

    new_code = codebase[target] + "\n\ndef subtract(a, b):\n    return a - b\n"
    agent.write(target, new_code)
    print("wrote new version of", target)

    result, passed = agent.run(target, "subtract(10, 4)", expected=6)
    print(f"ran subtract(10, 4) -> {result}, expected 6, passed={passed}")

# Output:
# plan: editing calculator.py
# wrote new version of calculator.py
# ran subtract(10, 4) -> 6, expected 6, passed=True

```

The plan step above is deliberately dumb. It just matches a word in the request against a file name that is enough to show the shape of the loop without needing a real model call.

```python
class LoopingCodeAgent:
    """Extends the plan and write loop with a retry when the run step fails."""

    def __init__(self, codebase):
        self.codebase = codebase

    def run_check(self, filename, call, expected):
        namespace = {}
        exec(self.codebase[filename], namespace)
        result = eval(call, namespace)
        return result, result == expected

    def fix_and_retry(self, filename, attempts):
        for attempt_code, call, expected in attempts:
            self.codebase[filename] = attempt_code
            result, passed = self.run_check(filename, call, expected)
            print(f"attempt: result={result}, passed={passed}")
            if passed:
                return True
        return False


if __name__ == "__main__":
    codebase = {"calculator.py": "def add(a, b):\n    return a + b\n"}
    agent = LoopingCodeAgent(codebase)

    buggy_subtract = codebase["calculator.py"] + "\n\ndef subtract(a, b):\n    return a + b\n"
    fixed_subtract = codebase["calculator.py"] + "\n\ndef subtract(a, b):\n    return a - b\n"

    attempts = [
        (buggy_subtract, "subtract(10, 4)", 6),
        (fixed_subtract, "subtract(10, 4)", 6),
    ]

    success = agent.fix_and_retry("calculator.py", attempts)
    print("final status:", "passed" if success else "failed")

# Output:
# attempt: result=14, passed=False
# attempt: result=6, passed=True
# final status: passed

```

The first attempt above has a real bug: it adds instead of subtracting. The loop catches that from the run step and moves to the next attempt instead of reporting a false success.

### 6.1 Going further: a planner that reads actual function names

Matching on file names breaks the moment a request does not mention one directly. A better planner should look inside each file not just at its name.

![A file’s source code is parsed with the ast module function names are extracted scored against the words in a request and the best matching file is chosen](images/build-your-own-ai-coding-agent/1786049947828-108937253.png)

*Reading a file’s actual contents beats guessing from its name.*

The ast module parses Python source into a tree without running it so pulling out every function name is a few lines of code not a regex guess.

```python
import ast


def functions_in_source(source):
    """Return the names of every top-level function defined in the source."""
    tree = ast.parse(source)
    return [node.name for node in tree.body if isinstance(node, ast.FunctionDef)]


def plan_with_ast(codebase, request):
    """Pick the file whose function names best match words in the request."""
    words = set(request.lower().replace("_", " ").split())
    best_file, best_score = None, 0
    for filename, source in codebase.items():
        names = functions_in_source(source)
        score = sum(1 for name in names for word in words if word in name)
        if score > best_score:
            best_file, best_score = filename, score
    return best_file


if __name__ == "__main__":
    codebase = {
        "calculator.py": "def add(a, b):\n    return a + b\n",
        "greeter.py": "def greet(name):\n    return f'Hi {name}'\n",
    }

    target = plan_with_ast(codebase, "please improve the greet function")
    print("ast planner picked:", target)

# Output:
# ast planner picked: greeter.py

```

This planner still is not smart it only counts word overlap but it looks at what a file actually contains instead of just its name. That is a meaningful step toward a real planner.

### 6.2 Running the generated code somewhere safer

Calling exec directly in the same process like the examples above means a bad or malicious write can affect the whole running program. A subprocess is a cheap first layer of isolation.

```python
import subprocess
import sys
import tempfile
import os


def run_in_subprocess(source, call):
    """Write source to a temp file and run it as a separate process."""
    with tempfile.NamedTemporaryFile("w", suffix=".py", delete=False) as f:
        f.write(source)
        f.write(f"\nprint({call})\n")
        path = f.name

    try:
        completed = subprocess.run(
            [sys.executable, path], capture_output=True, text=True, timeout=5
        )
        return completed.stdout.strip(), completed.returncode
    finally:
        os.remove(path)


if __name__ == "__main__":
    source = "def square(x):\n    return x * x\n"
    output, exit_code = run_in_subprocess(source, "square(9)")
    print(f"subprocess output: {output}, exit code: {exit_code}")

# Output:
# subprocess output: 81, exit code: 0

```

The subprocess version pays a small startup cost for a real boundary. The generated code cannot reach into the agent's own memory only its stdout and exit code.

---

## 7. Testing Your Code

Testing an agent like this means testing each step in isolation before trusting the whole loop. A plan step that is never tested alone is a plan step you cannot debug when it picks the wrong file.

The run step deserves its own tests too separate from any specific agent. Given a piece of source and a call does it correctly report pass or fail against an expected value?

The tests below use plain assert statements rather than a framework exactly what you would want as a first pass before reaching for pytest.

```python
def add(a, b):
    return a + b


def subtract(a, b):
    return a - b


def test_add():
    assert add(2, 3) == 5
    assert add(-1, 1) == 0


def test_subtract():
    assert subtract(10, 4) == 6
    assert subtract(0, 5) == -5


def run_tests():
    tests = [test_add, test_subtract]
    passed = 0
    for test in tests:
        test()
        passed += 1
        print(f"{test.__name__}: passed")
    print(f"{passed}/{len(tests)} tests passed")


if __name__ == "__main__":
    run_tests()

# Output:
# test_add: passed
# test_subtract: passed
# 2/2 tests passed

```

---

## 8. Libraries and Ecosystem

| Library or tool | What it gives you | When to reach for it |
|---|---|---|
| Aider | A terminal-based coding agent that reads your git repo writes diffs and can run your tests | Editing an existing project from the command line without leaving the terminal |
| Cursor | An editor with an agent mode that reads open files writes edits inline and runs terminal commands | Iterating on a change interactively inside a familiar IDE |
| GitHub Copilot Workspace | Takes a written issue plans changes across a repository and opens a pull request | Turning a scoped issue into a reviewable pull request with minimal setup |
| OpenHands | An open source agent framework with a sandboxed execution environment | Building or studying a custom coding agent instead of using a closed one |

---

## 9. Advantages and Limitations

| Aspect | What it gives you | What it costs you |
|---|---|---|
| Speed | Applies and checks changes far faster than typing and testing by hand | Still needs a human to review the diff before it ships |
| Consistency | Runs the same read plan write run steps every time with no skipped steps under time pressure | Consistency does not fix a bad plan it just repeats it reliably |
| Scope | Works well on small well-defined changes in a limited codebase | Struggles on requests that span many files or require broader judgment |
| Safety | Sandboxing and allowlists limit the blast radius of a bad write | Misses judgment calls a human would catch like a change that is correct but a bad idea |

---

## 10. Best Practices

- Never run generated code with the same permissions as your main application. Isolate it in a sandbox or a separate process.
- Always verify against something concrete like a test or an expected value never just whether the code ran without an error.
- Cap the number of retry attempts. An agent that keeps rewriting on a request it cannot satisfy just burns time.
- Keep the plan step separate from the write step so you can improve how the agent decides what to change without touching how it writes code.
- Restrict which files an agent may write to with an explicit allowlist rather than trusting the plan step to always choose correctly.
- Log every step of the loop read plan write run so a failed attempt can be debugged after the fact instead of only observed live.

---

## 11. Common Mistakes and How to Avoid Them

Most failures in a coding agent trace back to skipping verification or trusting the plan step too much. The mistakes below show up in almost every first attempt at building one.

| Mistake | Why it hurts | Fix |
|---|---|---|
| Treating "the code ran" as success | Code can run without errors and still return the wrong result | Always compare the actual output against an expected value |
| No retry limit | A request the agent cannot satisfy causes an endless rewrite loop | Cap attempts and report a clear failure once the cap is hit |
| Running generated code with exec in the main process | A bad or malicious write can affect the whole running program | Isolate execution in a subprocess or sandbox for anything beyond a toy project |

---

## 12. Real Company Usage

Claude Code Cursor and GitHub Copilot Workspace all run some version of this read-plan-write-run loop behind their editor or terminal integration.

The visible difference between them is mostly the planning step how well the agent understands a request and scopes the right files not whether the underlying loop exists at all.

---

## 13. Hands-on Project: Build and Extend It

Build the CodeAgent class from section 6 first and confirm your output matches what is shown there before extending it.

- Replace the keyword-matching plan step with the ast-based planner from section 6.1 matched against real function names.
- Add a cap on retry attempts and print a clear failure message once it is reached.
- Run the generated code in a subprocess instead of exec and capture its real stdout as in section 6.2.
- Add an allowlist that rejects any file outside a fixed set and test that it actually blocks a bad request.
- Extend the codebase to two related files and have the agent decide which one or both a request actually needs.
- Add a log line for every read plan write and run step so a failed attempt is easy to trace afterward.

![The base agent loop branches into four extensions: an AST based planner running changes in a subprocess handling multiple related files and adding a retry attempt cap](images/build-your-own-ai-coding-agent/1786049949581-802116797.png)

*Four concrete ways to extend the base loop into a stronger agent.*

---

## 14. Production Tips and Debugging

The hardest bugs in a coding agent are silent ones: a plan step that quietly picks the wrong file or a run step that reports a pass when the result only looked right.

Structured logging at each step of the loop turns a silent failure into a readable trace. Log what was read what was planned what was written and what the run step returned every single time.

In production keep the log level for a passing run quieter than a failing one. A flood of identical info lines buries the one warning that actually matters.

```python
import logging

logging.basicConfig(level=logging.INFO, format="%(levelname)s: %(message)s")
logger = logging.getLogger("code_agent")


def run_with_logging(codebase, filename, call, expected):
    logger.info(f"reading {filename}")
    namespace = {}
    exec(codebase[filename], namespace)

    logger.info(f"running {call}")
    result = eval(call, namespace)

    passed = result == expected
    level = logging.INFO if passed else logging.WARNING
    logger.log(level, f"result={result}, expected={expected}, passed={passed}")
    return passed


if __name__ == "__main__":
    codebase = {"calc.py": "def add(a, b):\n    return a + b\n"}
    run_with_logging(codebase, "calc.py", "add(2, 2)", 4)
    run_with_logging(codebase, "calc.py", "add(2, 2)", 5)

# Output:
# INFO: reading calc.py
# INFO: running add(2, 2)
# INFO: result=4, expected=4, passed=True
# INFO: reading calc.py
# INFO: running add(2, 2)
# WARNING: result=4, expected=5, passed=False

```

---

## 15. Performance at Scale

A plan step that scans every file's full content on every request is fine for a handful of files and slow the moment a codebase grows into the thousands.

Building an index once a mapping from keywords to the files that contain them turns a linear scan into a direct lookup. The index only needs rebuilding when files actually change.

```python
import time


def scan_linear(files, keyword):
    """Naive: search every file's content from scratch, each time."""
    return [name for name, content in files.items() if keyword in content]


def build_index(files):
    """Build a keyword to filenames index once, reused for every future request."""
    index = {}
    for name, content in files.items():
        for word in set(content.split()):
            index.setdefault(word, []).append(name)
    return index


def scan_with_index(index, keyword):
    return index.get(keyword, [])


if __name__ == "__main__":
    files = {f"module_{i}.py": f"def handler_{i}(): pass keyword_{i % 5}" for i in range(4000)}

    start = time.perf_counter()
    linear_result = scan_linear(files, "keyword_3")
    linear_time = time.perf_counter() - start

    index = build_index(files)
    start = time.perf_counter()
    indexed_result = scan_with_index(index, "keyword_3")
    indexed_time = time.perf_counter() - start

    print(f"linear scan matches: {len(linear_result)}, time: {linear_time:.6f}s")
    print(f"indexed scan matches: {len(indexed_result)}, time: {indexed_time:.6f}s")
    print(f"indexed lookup was faster: {indexed_time < linear_time}")

# Output:
# linear scan matches: 800, time: 0.000167s
# indexed scan matches: 800, time: 0.000001s
# indexed lookup was faster: True

```

![A large codebase feeds into building an index once upfront that index is reused for every request checks run in parallel workers and the result is a faster feedback loop](images/build-your-own-ai-coding-agent/1786049951246-955942051.png)

*Indexing once beats rescanning every file on every request.*

---

## 16. Frequently Asked Questions

Q: Is this how Claude Code actually works?

A: The overall loop read plan write run is the same shape. The real planner uses a language model instead of keyword matching and the run step uses a real sandboxed shell instead of exec.

Q: Why rewrite the whole file instead of patching a few lines?

A: A full rewrite is easier to reason about and verify. Patching individual lines risks a diff that applies cleanly but leaves the file in a broken half-updated state.

Q: What stops the agent from making an unrelated change?

A: In this project nothing but the narrow plan step. Real agents constrain this further with diffs scoped to specific files an allowlist and a human review step before anything merges.

Q: Does the agent need a real language model to be useful?

A: For toy requests like the ones in this project no keyword matching is enough to show the loop. For real varied requests a model is what makes the plan step actually reliable.

Q: How is this different from a linter or a formatter?

A: A linter flags problems but never fixes them. This loop writes an actual change and verifies it against a real request that is a different job even when the code involved looks similar.

---

## 17. Quick Reference: The Loop at a Glance

Use this table as a fast reminder of what each step in the loop is responsible for and what can go wrong if it is skipped.

| Step | Responsible for | Fails silently when |
|---|---|---|
| Read | Loading the current state of every relevant file | An outdated read overwrites work that already changed |
| Plan | Choosing which file and what kind of change a request needs | A wrong pick edits the wrong file without raising an error |
| Write | Producing the new source for the chosen file | An unverified write can look correct without actually being correct |
| Run | Executing the new code and checking it against an expected result | Checking only for no error instead of the actual value |
| Retry | Writing a different version when a check fails | No cap on attempts turns one bad request into an endless loop |

---

## 18. Self-Check: Test Your Understanding

1. What are the four steps in the read-plan-write-run loop and what does each one actually check for?

2. Why is comparing the result to an expected value better than just checking that the code ran without an error?

3. What is the risk of letting the plan step choose from any file in the codebase with no allowlist in place?

4. Why does a full file rewrite tend to be safer to verify than patching a few individual lines?

5. What changes about the plan step's performance once a codebase grows into the thousands of files and what fixes it?

---

## 19. Summary

A coding agent is read plan write run and retry on failure. Every piece of polish on top of that loop is still built around those same steps.

This project built the loop by hand with a real retry that catches a real bug an ast-based planner and a subprocess execution path safer than raw exec.

Production agents add a smarter planner usually a language model instead of keyword matching and a safer sandbox instead of a bare subprocess. The core mechanism is exactly what was built here.

The next time a coding assistant edits a file and runs it for you you now know exactly what is happening underneath: read plan write run and loop until it passes.

