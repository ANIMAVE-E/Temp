# Coding Agents vs Code Completion

*AI Engineer › AI Agent Development › AI Coding Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-coding-agents-vs-code-completion

Code completion and coding agents both use language models. They solve different problems. **Code completion** predicts the next lines at your cursor while you type. It appears in well under a second right where you are typing. You accept or reject each suggestion. A **coding agent** takes a whole task. It explores the repository and edits as many files as the task needs. Then it runs the tests and reports. Picking the wrong one causes trouble. A suggestion at the cursor usually cannot see a second file that also needs changing. An agent is too much for typing a simple loop.

![Code completion takes the cursor and nearby code and suggests the next lines for the developer to accept. A coding agent takes a task in plain words and explores and edits many files. It runs the tests and reports](../images/aad-coding-agents-vs-code-completion/overview.png)

*One helps you type. The other does a task.*

This lesson compares the two side by side and shows when to use each. A Python example then makes the same fee change both ways. Only one way passes the tests.

---

## 1. Understanding the Difference

These words separate the two tools.

- **Code completion:** A model suggesting the next lines at the cursor in an editor.
- **Cursor context:** The code near the cursor that the suggestion is based on.
- **Suggestion:** A few lines the developer can accept or reject.
- **Coding agent:** A model with tools that completes a whole task across a repository.
- **Task scope:** How many files and places a change has to touch.
- **Verification:** Checking a change by running the tests.

> 💡 **Think of It Like This**
> 
> Think of a student writing a project report at a college in Hamirpur. A word suggester in the editor offers the next word as she types. It is quick and helpful line by line.
> 
> Her guide reads the whole report. He fixes a number in a table and the matching line in the summary. Then he checks that the totals agree.
> 
> **The word suggester is code completion. The guide who fixes every place and checks the totals is the coding agent.**

---

## 2. A Real Story: Receipts That Did Not Match

Hamirpur in Himachal Pradesh is a centre for colleges and coaching. Its colleges collect fees from thousands of students online.

### 2.1 The Setup

An engineering college in Hamirpur ran a small fee portal written in Python. The college added a late fee of Rs 50 a day. Accounts officer Sunil Dhiman wanted it live before the deadline. Developer Neha Kaundal opened the fee function and accepted a one line suggestion from code completion.

### 2.2 What Went Wrong

The fee function now added the late fee. The receipt module worked out its own total in a different file. Completion never saw that file.

Students paid the new amount but got receipts with the old one. Three hundred receipts did not match the payments. The scholarship office rejected them as proof.

![The late fee rule was added through a suggestion that changed fees.py only. receipt.py still showed the old total so 300 receipts did not match payments](../images/aad-coding-agents-vs-code-completion/one-file.png)

*The change was right in one file and missing in the other.*

### 2.3 The Right Tool for the Task

Neha gave the next fee rule to a coding agent.

> 💡 **Step by Step**
> 
> - The agent ran the tests and saw both the fee and the receipt checks failing.
> - It searched the code for every place that worked out a total.
> - The fee function changed and the receipt now used that same function.
> - It ran all the tests again and both passed.
> - Neha reviewed the two small changes before they went live.

---

## 3. Side by Side

The two tools differ in what they see and what they change.

| Aspect | Code Completion | Coding Agent |
|---|---|---|
| Input | The code around the cursor plus a few snippets from open files | A task and the whole repository |
| Scope | The current spot | As many files as needed |
| Tools | None | Read and search and edit and run and git |
| Checking | Left to the developer | The agent runs the tests |
| Speed | Well under a second | Seconds to minutes |
| Control | Accept each suggestion | Review the finished change |

### 3.1 How Completion Gets Its Context

Completion has to answer while you are still typing. So the editor sends only a small amount of code to the model. It sends the lines before the cursor and the lines after it. The model then fills in the middle. This training style is called **fill in the middle**.

Many tools also add short snippets from files open in other tabs. That helps with names and patterns. But it is still a small slice picked in a few milliseconds. A file you never opened is usually not in it. In the Hamirpur story receipt.py was closed. So the suggestion had no way to know about it.

### 3.2 How an Agent Gets Its Context

An agent works the other way. It starts with almost no code in view. Then it calls tools to read files and search for names and run the tests. Each tool result goes back into its context. It keeps doing this until it has seen enough to make the change. This loop takes longer. But it can reach any file in the repository and it can check its own work.

---

## 4. Choosing Between Them

One question settles most cases.

![Ask whether the change might touch more than one place. If no use code completion. If yes use a coding agent with review](../images/aad-coding-agents-vs-code-completion/choose.png)

*Scope decides the tool.*

| Situation | Better Choice |
|---|---|
| Typing a loop or a small helper | Code completion |
| A rule used in several files | Coding agent |
| Fixing a failing test | Coding agent |
| Renaming across a project | Coding agent with review |
| Writing code you are thinking through | Code completion |

> **Golden Rule**
> 
> Use an agent when a change may touch more than one place. A suggestion at the cursor sees only a small slice of the code.

---

## 5. Using Both Together

Most teams use both every day.

- **Completion while writing:** It speeds up typing in the file you are working on.
- **Agents for tasks:** Hand over changes that need searching and several edits.
- **Tests for both:** Accepted suggestions also need the tests run.
- **Review for both:** A person still reads what goes live.

The line between the two is also getting softer. Modern editors offer tools that sit in the middle.

- **Next edit suggestions:** After you change one line the editor suggests the matching change a few lines away. It still stays close to where you are working.
- **Inline edit with a prompt:** You select some code and describe a change in plain words. The model rewrites only that selection.
- **Multi file edit mode:** You name a few files and describe the change. The model edits them but you usually run the tests yourself.
- **Agent mode:** The model picks the files itself and runs commands and tests in a loop until the task is done.

The more a tool decides on its own the more you need tests and review. A one line suggestion is easy to judge by eye. A ten file change from an agent is not.

---

## 6. Compare Both in Python

This example builds a fee module and a receipt module with tests for both. First a single completion style edit changes the fee function only. Then an agent style run searches the code and edits both files and runs the tests.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
import pathlib
import re
import subprocess
import sys
import tempfile

FILES = {
    "fees.py": "def fee_due(base, days_late):\n    return base\n",
    "receipt.py": "def receipt_line(name, base, days_late):\n    return f\"{name}: Rs {base}\"\n",
    "test_fees.py": (
        "import unittest\nfrom fees import fee_due\nfrom receipt import receipt_line\n\n\n"
        "class FeeTests(unittest.TestCase):\n"
        "    def test_late_fee(self):\n"
        "        self.assertEqual(fee_due(5000, 3), 5150)\n\n"
        "    def test_receipt_shows_late_fee(self):\n"
        "        self.assertEqual(receipt_line('Asha', 5000, 3), 'Asha: Rs 5150')\n"
    ),
}


def make_repo(folder):
    repo = pathlib.Path(folder)
    for name, text in FILES.items():
        (repo / name).write_text(text)
    return repo


def run_tests(repo):
    done = subprocess.run([sys.executable, "-m", "unittest", "-q"], cwd=repo, capture_output=True, text=True,
                          timeout=60)
    failed = re.findall(r"FAIL: (\w+)", done.stderr)
    return "all tests pass" if done.returncode == 0 else f"failing: {failed}"


def replace(repo, name, old, new):
    path = repo / name
    path.write_text(path.read_text().replace(old, new))


def search(repo, word):
    hits = []
    for path in sorted(repo.glob("*.py")):
        if path.name.startswith("test_"):
            continue
        for number, line in enumerate(path.read_text().splitlines(), start=1):
            if word in line:
                hits.append(f"{path.name}:{number}: {line.strip()}")
    return hits


def completion_style(repo):
    print("code completion: one suggestion at the cursor in fees.py")
    replace(repo, "fees.py", "return base", "return base + 50 * days_late")
    print("  accepted: return base + 50 * days_late")
    print(f"  tests: {run_tests(repo)}")


def agent_style(repo):
    print("coding agent: task is add a late fee of Rs 50 a day everywhere fees are shown")
    print(f"  run_tests -> {run_tests(repo)}")
    hits = search(repo, "base")
    print(f"  search 'base' -> {hits}")
    replace(repo, "fees.py", "return base", "return base + 50 * days_late")
    print("  edit fees.py -> fee_due adds the late fee")
    replace(repo, "receipt.py", "def receipt_line", "from fees import fee_due\n\n\ndef receipt_line")
    replace(repo, "receipt.py", "Rs {base}", "Rs {fee_due(base, days_late)}")
    print("  edit receipt.py -> receipt_line uses fee_due")
    print(f"  run_tests -> {run_tests(repo)}")


for style in (completion_style, agent_style):
    with tempfile.TemporaryDirectory() as folder:
        style(make_repo(folder))
    print()
```

### 6.2 What You Will See

Save the file as fee_change.py and run `python fee_change.py`.

```text
code completion: one suggestion at the cursor in fees.py
  accepted: return base + 50 * days_late
  tests: failing: ['test_receipt_shows_late_fee']

coding agent: task is add a late fee of Rs 50 a day everywhere fees are shown
  run_tests -> failing: ['test_late_fee', 'test_receipt_shows_late_fee']
  search 'base' -> ['fees.py:1: def fee_due(base, days_late):', 'fees.py:2: return base', 'receipt.py:1: def receipt_line(name, base, days_late):', 'receipt.py:2: return f"{name}: Rs {base}"']
  edit fees.py -> fee_due adds the late fee
  edit receipt.py -> receipt_line uses fee_due
  run_tests -> all tests pass
```

### 6.3 How the Code Works

1. **FILES.** A fee function and a receipt function that works out its own total plus tests for both.
2. **completion_style.** Applies one suggestion at the cursor in fees.py and runs the tests.
3. **search.** Lists every line outside the tests that mentions base.
4. **agent_style.** Runs the tests and searches and edits both files and runs the tests again.
5. **run_tests.** Names any failing tests.

Look at the first block. The suggestion fixed the fee but the receipt test still failed. The agent's search showed the second place and both tests passed after its two edits.

### 6.4 Try These Changes Yourself

1. Add a third file that prints a fee summary and see the agent's search find it.
2. Run the completion edit and then fix the receipt by hand.
3. Change the late fee to Rs 75 and update the tests.

---

## 7. Common Mistakes

These mistakes come from using one tool for every job.

### 7.1 Mistakes Teams Make

- Using completion for a change that spans several files.
- Accepting suggestions without running the tests.
- Calling an agent for a two line edit.
- Skipping review of an agent's changes.
- Assuming completion knows the rest of the project.
- Leaving duplicate logic in two files for agents to miss.

> **Golden Rule**
> 
> Keep one rule in one function. Duplicate logic is where both people and tools miss a change.

---

## 8. Interview Questions

These questions check whether you can tell the two apart.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does code completion do? | Suggests the next lines at the cursor. |
| What does a coding agent do? | Completes a whole task across the repository and runs tests. |
| Which one checks its own change? | The coding agent. |
| When is completion the better choice? | For quick local typing in one place. |
| When is an agent the better choice? | When a change may touch several files. |
| Do accepted suggestions need tests? | Yes. Every change needs the tests run. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Completion helps you type at the cursor.
- Agents complete tasks across files.
- Agents run tests and completion does not.
- Scope decides which tool to use.
- Review and tests apply to both.

### 9.2 What Comes Next

A coding agent has several parts inside. The next lesson **Coding Agent Architecture** opens them up.

