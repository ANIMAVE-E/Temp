# Introduction to Coding Agents

*AI Engineer › AI Agent Development › AI Coding Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-introduction-to-coding-agents

A **coding agent** is an agent whose tools work on a code repository. It can read files and search the code. Editing files and running commands such as the test suite are part of its job. Git is often one of its tools too. It takes a task in plain words and explores the code. Then it makes a change and checks its own work by running the tests before it reports back. That last step is the big difference from asking a chat assistant for code. The agent sees the real files and proves the change works.

![A task in plain words leads the agent to run the tests and read the code. It edits and runs the tests again. On a failure it reads the code again and on a pass it reports](../images/aad-introduction-to-coding-agents/overview.png)

*Change the code and then prove it.*

This lesson introduces the coding agent loop and its tools. It also covers where coding agents help and where they struggle. A Python example then fixes a billing bug in a small repository and runs the tests before and after.

---

## 1. Understanding Coding Agents

These words appear in every lesson of this module.

- **Coding agent:** An agent that reads and changes code and runs commands to check it.
- **Repository:** The folder of code and tests and settings for one project.
- **Tool:** One action such as read a file or search or edit or run a command.
- **Test:** Code that checks other code and passes or fails.
- **Verify loop:** Run the tests after every change and keep going until they pass or a step limit is reached.
- **Diff:** The exact lines a change added and removed.

> 💡 **Think of It Like This**
> 
> Think of a tailor in Kullu fixing the border of a shawl. He first holds it up to see the problem. He looks closely at the stitches and re-stitches one part. Then he holds it up again before handing it back with a note.
> 
> A helper who gives advice over the phone without ever seeing the shawl can only guess.
> 
> **Holding it up is running the tests and re-stitching is the edit. The note is the report. The helper on the phone is a chat answer pasted without checking.**

---

## 2. A Real Story: The Fix Nobody Ran

Kullu in Himachal Pradesh is famous for its handwoven shawls. Weaver cooperatives there now sell to buyers across India online.

### 2.1 The Setup

A shawl cooperative in Kullu made invoices with a small Python script. After an edit the invoices showed only the tax and not the price plus tax. Secretary Bhag Chand Rana wanted it fixed that day. A volunteer asked a chat assistant for a fix and pasted the answer into the script.

### 2.2 What Went Wrong

Nobody ran the tests after pasting the fix. The new code was right for plain sales but broke the path for discounted shawls.

For a week 140 invoices went out with wrong totals. Several buyers held back payment until fresh invoices were sent.

![A fix was copied from a chat answer and pasted without running anything. The discount path broke and 140 wrong invoices went out in a week](../images/aad-introduction-to-coding-agents/pasted-fix.png)

*The change looked right. Nothing proved it was.*

### 2.3 A Coding Agent Instead

Developer Kritika Mahant set up a coding agent for such fixes.

> 💡 **Step by Step**
> 
> - The agent ran the tests first to see what was failing.
> - It read the billing file before changing anything.
> - One line was changed with an exact edit.
> - It ran all the tests again including the discount ones.
> - It reported the change with the test result attached.

---

## 3. What a Coding Agent Does

Every coding agent works through a small set of tools.

![A coding agent can read files and search code. It can edit files and run commands such as tests and use git](../images/aad-introduction-to-coding-agents/tools.png)

*Five tools cover most of the work.*

| Step | Tool | In the Example |
|---|---|---|
| See the problem | Run the tests | Two tests fail |
| Understand the code | Read a file | billing.py returns only the tax |
| Change the code | Edit a file | Add the tax on top of the price |
| Prove the change | Run the tests | Both tests pass |
| Tell the person | Report | A one line summary |

You may already know some real coding agents. Claude Code from Anthropic and Codex from OpenAI run in the terminal or the cloud. GitHub Copilot has a coding agent that works on issues and opens pull requests. Aider and OpenHands are open source options. They differ in polish but all run this same loop of reading and editing and running commands. Researchers compare them on benchmarks such as SWE-bench where an agent must fix real GitHub issues so that hidden tests pass.

> **Golden Rule**
> 
> Never call a code change done until the tests have run after it. A change that looks right is not proof.

---

## 4. Where Coding Agents Fit

Coding agents are strong on some jobs and weak on others.

- **Good fits:** Bug fixes with tests and small features and new tests and tidy ups.
- **Weak fits:** Code with no tests and vague tasks and very large redesigns.
- **Needs a sandbox:** Commands the agent runs must not touch real systems. A later lesson covers sandboxes.
- **Needs review:** A person should check changes before they go live. Later lessons cover review and merging.
- **Needs limits:** A step limit stops an agent that keeps trying the same idea.

---

## 5. Fix a Bug in Python

This example builds a tiny repository in a temporary folder with a billing function and two tests. A scripted stand in for the model decides each step. The tools really run the tests and read and edit the file.

### 5.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
import pathlib
import re
import subprocess
import sys
import tempfile

FILES = {
    "billing.py": "def invoice_total(price, qty, gst_rate):\n    return price * qty * gst_rate\n",
    "test_billing.py": (
        "import unittest\n"
        "from billing import invoice_total\n\n\n"
        "class InvoiceTests(unittest.TestCase):\n"
        "    def test_with_gst(self):\n"
        "        self.assertEqual(invoice_total(1000, 2, 0.05), 2100.0)\n\n"
        "    def test_without_gst(self):\n"
        "        self.assertEqual(invoice_total(500, 1, 0), 500.0)\n"
    ),
}


def run_tests(repo):
    done = subprocess.run([sys.executable, "-m", "unittest", "-q"], cwd=repo, capture_output=True, text=True,
                          timeout=60)
    ran = re.search(r"Ran (\d+) test", done.stderr).group(1)
    return done.returncode == 0, f"{ran} tests {done.stderr.strip().splitlines()[-1]}"


def read_file(repo, name):
    return (repo / name).read_text()


def edit_file(repo, name, old, new):
    text = (repo / name).read_text()
    if text.count(old) != 1:
        return "edit refused because the old text is not found exactly once"
    (repo / name).write_text(text.replace(old, new))
    return f"edited {name}"


def model(history):
    names = [step[0] for step in history]
    if not names:
        return ("run_tests", {})
    if names[-1] == "run_tests" and history[-1][1][0]:
        return ("finish", {"summary": "invoice_total now adds GST on top of the price"})
    if "read_file" not in names:
        return ("read_file", {"name": "billing.py"})
    if "edit_file" not in names:
        return ("edit_file", {"name": "billing.py", "old": "return price * qty * gst_rate",
                              "new": "return round(price * qty * (1 + gst_rate), 2)"})
    return ("run_tests", {})


def main(folder):
    repo = pathlib.Path(folder)
    for name, text in FILES.items():
        (repo / name).write_text(text)
    tools = {"run_tests": lambda: run_tests(repo), "read_file": lambda name: read_file(repo, name),
             "edit_file": lambda name, old, new: edit_file(repo, name, old, new)}
    print("task: the shawl invoices show the tax alone instead of price plus tax. Fix it.")
    history = []
    for step in range(1, 9):
        action, args = model(history)
        if action == "finish":
            print(f"step {step}  finish: {args['summary']}")
            break
        result = tools[action](**args)
        if action == "run_tests":
            shown = f"{'pass' if result[0] else 'fail'}  {result[1]}"
        else:
            shown = result.strip().replace("\n", " | ")
        print(f"step {step}  {action:<10} -> {shown}")
        history.append((action, result))
    else:
        print("step limit reached before the tests passed so the task is reported as not done")


with tempfile.TemporaryDirectory() as folder:
    main(folder)
```

### 5.2 What You Will See

Save the file as first_coding_agent.py and run `python first_coding_agent.py`.

```text
task: the shawl invoices show the tax alone instead of price plus tax. Fix it.
step 1  run_tests  -> fail  2 tests FAILED (failures=2)
step 2  read_file  -> def invoice_total(price, qty, gst_rate): |     return price * qty * gst_rate
step 3  edit_file  -> edited billing.py
step 4  run_tests  -> pass  2 tests OK
step 5  finish: invoice_total now adds GST on top of the price
```

### 5.3 How the Code Works

1. **FILES.** The repository with one function and two tests.
2. **run_tests.** Runs unittest in the repository and returns pass or fail with a summary.
3. **read_file and edit_file.** Read a file and change text that appears exactly once.
4. **model.** The stand in model. It runs tests and reads and edits and runs tests again.
5. **The loop.** Runs at most eight steps and stops when the model finishes. If the limit is hit first the for else branch says the task is not done instead of staying silent.
6. **TemporaryDirectory.** Deletes the repository when the run ends.

Look at steps 1 and 4. The agent saw two failing tests before it touched anything. It finished only after the same tests passed. A real agent would get the same tool results and make its own decisions.

### 5.4 Try These Changes Yourself

1. Add a test for a discounted shawl and see whether the fix still passes.
2. Make the edit text wrong and watch the edit tool refuse it.
3. Lower the step limit to three and see the run stop early with the not done message.

---

## 6. Common Mistakes

These mistakes come from treating code changes as guesses.

### 6.1 Mistakes Teams Make

- Pasting model code without running the tests.
- Editing a file the agent has not read.
- Running an agent with no step limit.
- Rewriting a whole file for a one line fix.
- Trusting the agent's summary without the test result.
- Letting the agent edit or delete tests to make them pass.
- Letting an agent work straight on the main branch.

> **Golden Rule**
> 
> Have the agent read a file before it edits it. Edits made from memory break code the agent never saw.

---

## 7. Interview Questions

These questions check whether you understand the basics.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a coding agent? | An agent that reads and changes code and runs commands to check it. |
| What is the verify loop? | Run the tests after every change until they pass. |
| Why run tests before editing? | To see what is really failing. |
| How does an agent differ from a chat answer? | It sees the real files and checks its own change. |
| Where are coding agents weak? | Code with no tests and vague tasks and huge redesigns. |
| Why use exact edits? | So only the intended lines change. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- Coding agents read and search and edit and run code.
- They run tests before and after each change.
- A change is done only when the tests pass.
- They work best on code that has tests.
- Sandboxes and review and limits keep them safe.

### 8.2 What Comes Next

Coding agents are often confused with autocomplete in an editor. The next lesson **Coding Agents vs Code Completion** compares them.

