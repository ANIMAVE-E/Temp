# Code Assistants

*AI Engineer › Prompting & APIs › Building AI Applications with APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/code-assistants

The previous lesson covered document Q and A which answers questions about one uploaded file. This lesson covers code assistants. They use the same LLM APIs but the content is code and the output is code explanations and fixes that a developer can run and test.

![A developer writing or debugging code helped by a code assistant suggesting explaining or fixing code in real time resulting in the developer shipping working code faster](../images/code-assistants/1785915876492-687203283.png)

*This is exactly what a code assistant does: suggesting explaining or fixing code in real time as a developer works.*

---

## 1. Introduction

### 1.1 What is it?

A code assistant is an application that uses an LLM to help developers write understand and fix code. It ranges from inline completion inside the editor to a chat panel that explains code to an agent that edits files and runs tests on its own.

### 1.2 Why does it exist?

Developers spend a large share of their time reading unfamiliar code writing boilerplate and chasing errors. Models trained on huge amounts of public code are good at these tasks. A code assistant puts that help right where the developer works and feeds the model the code and errors it needs.

### 1.3 Why should you learn it?

Building one teaches three skills that matter in every LLM product: choosing the right context to send getting structured output you can parse and verifying model output before trusting it. Code is special because it can be checked automatically by running tests. This lesson builds on chat completions and streaming from the OpenAI APIs module and on the agent loop from the AI Agents lesson.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A good senior developer sitting next to you reads the function you are stuck on explains what it does and suggests a fix for the failing test. You still run the tests before you commit. A code assistant plays the same role and the same rule applies: run the tests.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team found that new engineers spent their first weeks just understanding an old codebase. Adding a code assistant that could explain any function and answer where is this used questions from the repository cut that time down. The team also made a rule that no AI suggested change merges without passing tests and a human review.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Document Q and A answers questions about text. Code assistants work on something stricter: code must compile and pass tests. That makes verification possible and essential. A fix that reads well but fails a test is useless.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Code completion | Suggesting the next lines of code as a developer types |
| Fill in the middle | A completion mode where the model sees code both before and after the cursor |
| Code context | The code sent to the model such as the current file related files and error output |
| Inline suggestion | A completion shown greyed out in the editor that the developer accepts with a key |
| Diff | A description of changed lines that can be reviewed and applied to files |
| Verification | Checking a suggestion by compiling linting or running tests before accepting it |
| Coding agent | An assistant that edits files and runs commands in a loop until tests pass |

### 3.2 Fundamental principles

A code assistant is only as good as the context it sends. The model does not see your repository unless you send the relevant parts: the current file the function being called the error trace or the failing test. The second principle is verification. Code can be checked automatically so a good assistant runs tests or a linter on each suggestion before showing it as done.

![Manual coding alone having the developer write and debug everything unaided compared with a code assistant having the model suggest explain and help fix code along the way](../images/code-assistants/1785915878660-491555409.png)

*This comparison shows exactly what a code assistant adds: real-time model help throughout the coding process.*

### 3.3 Important components

- A code capable model reached through an API.
- A context builder that collects the current code related files and error messages within a token budget.
- A prompt that asks for output in a fixed shape such as one code block or a diff so it can be parsed.
- A verification step that compiles lints or runs tests on the suggestion.
- A review step where the developer accepts edits or rejects the change.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The developer selects code or describes what they need.
> - The assistant gathers context: the code the error and related files.
> - It sends a prompt asking for an explanation or a fix in a fixed format.
> - It parses the reply and for fixes runs the tests.
> - It shows the result and the developer accepts edits or rejects it.

### 4.2 Internal processing

Internally the hardest part is context selection. Editors send the current file and nearby open files. Chat assistants often search the repository for related symbols much like RAG over code. The reply is parsed for code blocks or diffs. Coding agents then run the tests and if they fail they send the new error back to the model and try again within a step limit.

![Developer writing code or describing what they need code assistant sending context to a code-capable model model suggesting code an explanation or a fix developer reviewing and accepting editing or rejecting the suggestion](../images/code-assistants/1785915880289-993892810.png)

*This flow is exactly the practical process behind a code assistant helping a developer in real time.*

### 4.3 Data flow

The three core capabilities are code completion which suggests the next lines as you type code explanation which describes what existing code does and bug fixing which proposes a change for an error or failing test.

![Common code assistant capabilities including code completion suggesting the next lines as you type code explanation describing what existing code does and bug fixing suggesting a fix for an error or failing test](../images/code-assistants/1785915881937-510376812.png)

*Recognizing these capabilities together is exactly what a developer needs to see the full range of what a code assistant can help with.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a real product the editor plugin or command line tool collects context and calls a backend. The backend adds the system prompt applies limits and calls the model API with streaming. For agent style assistants the backend also runs commands such as tests inside a sandbox and loops until they pass or a limit is hit.

![A developer working in an editor or command-line tool relevant code context sent to a code-capable model API model generating a suggestion explanation or fix developer reviewing the suggestion before accepting it into their code](../images/code-assistants/1785915883552-180486598.png)

*This end-to-end view is exactly how a code assistant fits into a real developer's daily workflow.*

### 5.2 Component interaction

- The next lesson covers AI workflows which chain several AI steps into a fixed process such as review then test then summarise.
- This builds on chat completions and streaming from the OpenAI APIs module.
- Tool use from the Anthropic APIs module and the agent loop from the AI Agents lesson are how advanced assistants run tests search code and edit files.

### 5.3 Scalability considerations

Completion requests fire on almost every pause in typing so they must be fast and cheap. Products use small fast models for completion and larger models for chat and agent tasks. Sending only the most relevant code keeps latency and cost under control.

### 5.4 Where it fits in production

Production code assistants integrate into editors command-line tools or code review systems helping developers throughout the entire coding process.

---

## 6. Examples

### 6.1 Beginner example

Explaining an unfamiliar function. The system prompt sets the audience and the output length. It needs an OPENAI_API_KEY.

```python
from openai import OpenAI

client = OpenAI()

snippet = '''
def dedupe(items):
    seen = set()
    return [x for x in items if not (x in seen or seen.add(x))]
'''

response = client.chat.completions.create(
    model="gpt-5-mini",
    messages=[
        {"role": "system", "content": "You are a senior Python reviewer. Explain code to a junior "
                                      "developer in at most five short bullet points."},
        {"role": "user", "content": f"Explain this function:\n```python\n{snippet}\n```"},
    ],
)
print(response.choices[0].message.content)
```

The function uses a clever trick: seen.add returns None so the condition keeps the first copy of each item and preserves order. A good explanation should mention that trick and say that a plain loop is easier to read.

### 6.2 Intermediate example

Fixing a failing test. The script runs the tests catches the error sends the code and the error to the model extracts the code block from the reply and runs the tests again before printing it as passed.

```python
import re
import traceback
from openai import OpenAI

client = OpenAI()

buggy = '''
def average(marks):
    return sum(marks) / len(marks)
'''

def run_tests(code):
    namespace = {}
    exec(code, namespace)
    assert namespace["average"]([80, 90]) == 85
    assert namespace["average"]([]) == 0

def extract_code(reply):
    match = re.search(r"```(?:python)?\n(.*?)```", reply, re.DOTALL)
    return match.group(1) if match else reply

try:
    run_tests(buggy)
except Exception:
    error = traceback.format_exc(limit=1)
    response = client.chat.completions.create(
        model="gpt-5-mini",
        messages=[
            {"role": "system", "content": "Fix the Python function. Reply with only the fixed "
                                          "function in one python code block."},
            {"role": "user", "content": f"Code:\n```python\n{buggy}```\nTest failure:\n{error}"},
        ],
    )
    fixed = extract_code(response.choices[0].message.content)
    run_tests(fixed)
    print("Fix passed the tests:\n" + fixed)
```

Never trust a fix that has not been run. If the second run_tests call fails the script raises an error instead of printing a broken fix as passed.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> GitHub Copilot is a well known production example. It offers inline completions in the editor a chat panel that explains and edits code and a coding agent that works on an assigned issue in a sandbox runs the tests and opens a pull request for human review.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete fix and verify loop that runs offline. A fake LLM returns a fixed function so you can see each step. Swap fake_llm for a real API call and the rest stays the same.

```python
import re
import traceback

SYSTEM_PROMPT = (
    "You are a coding assistant. Fix the function so the failing test passes. "
    "Reply with only the complete fixed function in one python code block."
)

def build_fix_request(code, error):
    return [
        {"role": "system", "content": SYSTEM_PROMPT},
        {"role": "user", "content": f"Code:\n```python\n{code}\n```\n\nFailing test output:\n{error}"},
    ]

def extract_code(reply):
    match = re.search(r"```(?:python)?\n(.*?)```", reply, re.DOTALL)
    return match.group(1).strip() if match else None

def run_tests(code):
    namespace = {}
    exec(code, namespace)
    average = namespace["average"]
    assert average([80, 90]) == 85, "average([80, 90]) should be 85"
    assert average([]) == 0, "average([]) should be 0"

def try_tests(code):
    try:
        run_tests(code)
        return None
    except Exception as exc:
        return f"{type(exc).__name__}: {exc}"

def fake_llm(messages):
    return (
        "Here is the fix:\n```python\n"
        "def average(marks):\n"
        "    if not marks:\n"
        "        return 0\n"
        "    return sum(marks) / len(marks)\n"
        "```"
    )

def fix_with_assistant(code, llm, max_attempts=2):
    error = try_tests(code)
    if error is None:
        return code, "tests already pass"
    for attempt in range(1, max_attempts + 1):
        reply = llm(build_fix_request(code, error))
        candidate = extract_code(reply)
        if candidate is None:
            error = "Reply had no code block."
            continue
        new_error = try_tests(candidate)
        print(f"attempt {attempt}: {'passed' if new_error is None else new_error}")
        if new_error is None:
            return candidate, "accepted after tests passed"
        code, error = candidate, new_error
    return None, "no passing fix; ask a human"

if __name__ == "__main__":
    buggy = "def average(marks):\n    return sum(marks) / len(marks)"
    print("before:", try_tests(buggy))
    fixed, status = fix_with_assistant(buggy, fake_llm)
    print(status)
    print(fixed)

# before: ZeroDivisionError: division by zero
# attempt 1: passed
# accepted after tests passed
# def average(marks):
#     if not marks:
#         return 0
#     return sum(marks) / len(marks)
```

### 7.2 Code explanation

- build_fix_request sends the code and the exact test failure. The error message is often the most useful context you can give.
- extract_code pulls the code out of the first python code block because models usually add a sentence before or after the code.
- try_tests runs the tests and returns the error text or None if they pass.
- fix_with_assistant tries up to max_attempts times feeding each new error back to the model. It returns the fix only after tests pass and otherwise hands the problem to a human.
- exec runs code from the model in your own process. That is fine for this demo but real products run model code inside a sandbox such as a container.

### 7.3 Best coding practices

- Send the error message or failing test together with the code.
- Ask for a fixed output format such as one code block or a unified diff so you can parse it reliably.
- Run tests or a linter on every suggestion before showing it as done.
- Run model generated code only in a sandbox with no secrets and limited network access.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- OpenAI and Anthropic SDKs for chat streaming and tool use.
- tree-sitter for parsing code into functions and classes when picking context.
- Editor extension APIs such as the VS Code Extension API to show suggestions inside the editor.
- Docker or other sandboxes to run generated code safely.

### 8.2 Frameworks

Agent frameworks from the Frameworks and Tools module and the later AI Agents and Tool Calling sub course are used to build assistants that search a codebase edit files and run tests in a loop.

### 8.3 Tools

Linters type checkers and test runners such as ruff mypy and pytest are the best partners for a code assistant. They catch errors in suggestions automatically and give precise error messages to feed back to the model.

### 8.4 When to use each

Use completion for small local edits while typing. Use chat for explanations and focused fixes. Use an agent when a change spans many files and can be checked by tests. Keep a human review step for anything that will be merged.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Speeds up common work such as boilerplate tests and small fixes.
- Helps developers understand unfamiliar code and new libraries faster.
- Code can be verified automatically so good assistants catch many of their own mistakes.

### 9.2 Drawbacks

- Suggestions can be subtly wrong use outdated library APIs or invent functions that do not exist.
- Sending large amounts of code adds latency and cost and may leak private code.
- Developers may accept code they do not understand.

### 9.3 Trade-offs

Code assistants trade some added review responsibility for a genuine meaningful speedup in everyday coding work.

### 9.4 Common mistakes

- Accepting a suggestion without running tests or reading it.
- Sending the whole repository instead of the relevant files.
- Parsing free text replies instead of asking for a fixed code block or diff format.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is to send focused context ask for a parseable format verify suggestions with tests and linters and require human review before code is merged.

### 10.2 Optimization techniques

Rank context by relevance: the current function its callers and callees the error trace and open files. Cut the rest to stay within a token budget. Prompt caching helps when the same large file is sent repeatedly.

### 10.3 Performance recommendations

Stream chat answers so developers see output at once. For inline completion use a small fast model and cancel requests that are no longer needed when the user keeps typing.

---

## 11. Real Company Usage

### 11.1 GitHub

GitHub Copilot offers inline completions chat and a coding agent across VS Code JetBrains IDEs and other editors.

### 11.2 OpenAI: Codex

OpenAI's Codex is a coding agent available as a command line tool and in the cloud. It reads a repository makes changes runs tests and proposes the result for review.

### 11.3 Anthropic: Claude Code

Anthropic's Claude Code is a coding agent that works in the terminal and IDEs. It reads files runs commands and edits code across a project.

### 11.4 JetBrains

JetBrains offers AI Assistant and its coding agent Junie inside IntelliJ IDEA PyCharm and its other IDEs.

### 11.5 GitLab

GitLab Duo adds code suggestions code explanations and merge request summaries inside GitLab.

### 11.6 Replit

Replit Agent can build and change whole apps inside Replit's online environment from a plain language description.

### 11.7 Production architecture

A typical production architecture has an editor plugin that gathers context a backend that calls fast models for completion and stronger models for chat and agent tasks and a sandbox that runs tests on proposed changes before a developer reviews them.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a command line fix assistant: give it a Python file and a test file and it proposes a fix that passes the tests.

### 12.2 Step-by-step implementation

1. Run the tests and capture the failure output.
2. Build a prompt with the failing function and the error.
3. Call the model and extract the code block from the reply.
4. Run the tests again on the new code and retry with the new error up to a limit.
5. Show the final diff and ask the user to approve it before writing the file.

### 12.3 Production-ready approach

A production ready version picks context with a parser runs suggestions in a sandbox shows a diff for review logs acceptance and never writes to the repository without approval.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a fix that uses a function or library method that does not exist. This happens when the model has not seen the relevant code or a newer library version. Send the real signatures and let tests catch the rest.

### 13.2 Debugging techniques

When suggestions are poor log the exact prompt and context sent. Usually the key file or the full error message was missing or the context was cut off by the token budget.

### 13.3 Monitoring

Monitor suggestion acceptance rate tests passed on first attempt latency for completions and how often suggestions are reverted later.

### 13.4 Logging

Log prompts context sizes suggestions and whether developers accepted them. Remove secrets from code before logging.

### 13.5 Security

Code often contains API keys and customer logic. Strip secrets before sending code follow your company's policy on which providers may see source code and run any model generated code in a sandbox never on a production machine.

### 13.6 Cost optimization

Send only the needed context use small models for completion and cache repeated context such as large shared files.

---

## 14. Summary

### 14.1 Key takeaways

- A code assistant uses an LLM to complete explain and fix code where the developer works.
- Context selection decides quality: send the right code and the exact error.
- Verify every suggestion with tests or a linter and keep a human review step.

### 14.2 Important points to remember

- Ask for a fixed output format such as one code block or a diff.
- Run generated code only in a sandbox.
- The next lesson covers AI workflows which chain several AI steps together for a larger task.

### 14.3 Quick revision

A code assistant sends focused code context to an LLM asks for a parseable answer and verifies suggestions by running tests before a developer accepts them. The next lesson covers AI workflows which chain several AI steps together for a larger task.

