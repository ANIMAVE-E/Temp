# Code Generation

*AI Engineer › AI Agent Development › AI Coding Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-code-generation

Writing new code is the part of a coding agent's work that looks most impressive. It is also where quiet mistakes creep in. A model may import a module the project does not have. It may rewrite a helper the project already has but do it differently. It may ignore the project's naming style. **Code generation** by an agent should start from the code around it. It should reuse what exists and keep new functions small. The result must pass checks before it is written. Does it parse? Do its imports exist? Does it follow the style? Do the tests pass?

![Read nearby code and helpers. Generate a small function. Check that it parses and that its imports exist. Check style and reuse. Then run the tests](../images/aad-code-generation/overview.png)

*Generate and then check before writing.*

This lesson covers writing code that fits a project and the checks that catch generated mistakes. A Python example then checks two generated versions of the same function and keeps only the one that passes.

---

## 1. Understanding Code Generation

These words describe generating code inside a project.

- **Generated code:** New code written by the model for a task.
- **Existing helper:** A function the project already has for a common job.
- **Invented import:** An import of a module that does not exist in the project.
- **Project style:** The naming and layout the rest of the code follows.
- **Candidate:** One generated version before it is accepted.
- **Generation checks:** Automatic tests a candidate must pass before it is written.

> 💡 **Think of It Like This**
> 
> Think of a printing press in Gadag taking on a new compositor. Before setting a new page he looks at the old pages for the fonts and margins. He uses the press's own stamp for prices rather than carving a new one.
> 
> The foreman checks a proof before the full print run.
> 
> **The old pages are the nearby code and the press stamp is the existing helper. Carving a new stamp is rewriting a helper and the proof is the generation checks.**

---

## 2. A Real Story: The Import That Was Not There

Gadag in Karnataka has a long history of printing presses. Many still print notebooks and forms for schools across the region.

### 2.1 The Setup

A printing press in Gadag billed schools through a small Python app. Owner Shivanand Hiremath wanted an invoice line with tax added. Developer Akshata Kulkarni asked a coding agent to write the function and copied it in.

### 2.2 What Went Wrong

The new code imported a helpers module that did not exist in this project. The app failed on start. After that was fixed the function still used its own way of showing money. Totals came out like Rs 472.4999 instead of Rs 472.50.

A school received 120 invoices with odd amounts. It asked for all of them to be reissued before paying.

![Generated code imported a module that was not there and the app failed on start. Its own money format showed Rs 472.4999. Then 120 invoices were reissued](../images/aad-code-generation/invented-import.png)

*The code looked fine until it ran.*

### 2.3 Generating With Checks

Akshata added checks between generating and writing.

> 💡 **Step by Step**
> 
> - The agent read the shared helper files before writing new code.
> - Every candidate had to parse and import only modules that exist.
> - Function names had to follow the project's snake case style.
> - The money helper had to be reused and not written again.
> - The tests had to pass before the code was written to the project.

---

## 3. Writing Code That Fits

Generated code should look as if the team wrote it.

| Habit | Why | In the Example |
|---|---|---|
| Read nearby code first | Learn names and helpers | utils.py has format_rupees |
| Reuse helpers | One way to do each job | Call format_rupees |
| Use shared constants | One value to change later | GST_RATE from utils |
| Follow naming style | Code stays easy to read | invoice_line in snake case |
| Keep functions small | Easier to check and test | Three lines of body |

The model can only fit the project if it sees the project. Before asking for code a coding agent gathers a small and focused context. It does not paste the whole repository into the prompt.

- **The target file:** The file the new code goes into. The model sees its imports and layout.
- **Helper signatures:** The names and signatures of shared helpers such as format_rupees(amount). Full bodies are rarely needed.
- **A similar function:** One existing function that does a related job. It shows the style better than any written rule.
- **The relevant test file:** Existing tests show the expected inputs and outputs.
- **Clear limits:** Which files may change. No new dependency may be added without asking.

Many coding agents also ask the model for a small edit to an existing file instead of a full rewrite. A small change leaves the rest of the file untouched. It also makes the checks and the human review easier. The earlier lesson **File Reading and Editing** covered how such edits are applied safely.

---

## 4. Checking Generated Code

A few automatic checks catch most generated mistakes.

![Two generated candidates are checked. A has an invented import and its own formatting. B uses the project helper and project style and is kept because its tests pass](../images/aad-code-generation/candidates.png)

*Checks pick the candidate that fits.*

- **Parses:** The code must be valid Python.
- **Imports exist:** Every module it imports must be found in the project or in the installed dependencies. A third party package must also be listed in the project's requirements or lock file.
- **Style:** Names must match the project's pattern.
- **Reuse:** Known helpers must be called and not copied.
- **Lint and types:** A linter such as Ruff and a type checker such as mypy catch unused names and wrong argument types. The lesson **Static Analysis Integration** covers this in depth.
- **Tests pass:** The final and most important check.

> **Golden Rule**
> 
> Check that every import exists before accepting generated code. Models often import modules from projects they have seen elsewhere.

An invented import is not only a crash risk. Attackers watch for package names that models often make up and publish real packages with those names on public registries. This is sometimes called slopsquatting. An agent that runs `pip install` for whatever name a candidate imports may install malware. So the agent should never add a new dependency on its own. It should flag the import and ask a person.

---

## 5. Generating More Than Once

A model can produce several candidates for the same task.

- **Ask for a few:** Two or three versions give the checks something to choose from.
- **Keep the best that passes:** Take the first candidate that passes every check. If several pass prefer the shortest and simplest one.
- **Feed back failures:** Tell the model exactly which check failed and show the error text. For example: imports exist failed because there is no module named helpers. Use utils.format_rupees instead.
- **Stop after a limit:** Two or three rounds is usually enough. Hand over to a person if nothing passes.

Extra candidates cost extra tokens and time. Small and well scoped tasks usually need only one or two. Several candidates help most when the task is tricky and the tests are strong enough to pick a winner.

---

## 6. Check Generated Code in Python

This example writes a project with a money helper and a test. Two candidate versions of invoice_line come from a stand in model. Each candidate goes through five checks. Only the one that passes all five is written to the project. The 5 percent GST_RATE is only a sample value. Real GST rates depend on the item and change over time.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
import ast
import importlib.util
import pathlib
import re
import subprocess
import sys
import tempfile

FILES = {
    "utils.py": "GST_RATE = 0.05\n\n\ndef format_rupees(amount):\n    return f'Rs {amount:,.2f}'\n",
    "test_invoice.py": ("import unittest\nfrom invoice import invoice_line\n\n\n"
                        "class InvoiceTests(unittest.TestCase):\n"
                        "    def test_line(self):\n"
                        "        self.assertEqual(invoice_line('Notebook', 10, 45), 'Notebook x 10 = Rs 472.50')\n"),
}
CANDIDATES = {
    "A": ("from helpers import money\n\n\n"
          "def invoiceLine(item, qty, price):\n"
          "    total = qty * price * 1.05\n"
          "    return f'{item} x {qty} = Rs {total}'\n"),
    "B": ("from utils import GST_RATE, format_rupees\n\n\n"
          "def invoice_line(item, qty, price):\n"
          "    total = qty * price * (1 + GST_RATE)\n"
          "    return f'{item} x {qty} = {format_rupees(total)}'\n"),
}


def module_exists(name):
    try:
        return importlib.util.find_spec(name) is not None
    except ModuleNotFoundError:
        return False


def checks(code, repo):
    results = {}
    try:
        tree = ast.parse(code)
        results["parses"] = True
    except SyntaxError:
        return {"parses": False}
    sys.path.insert(0, str(repo))
    modules = []
    for node in ast.walk(tree):
        if isinstance(node, ast.Import):
            modules += [alias.name for alias in node.names]
        elif isinstance(node, ast.ImportFrom) and node.level == 0:
            modules.append(node.module)
    results["imports exist"] = all(module_exists(m) for m in modules)
    sys.path.pop(0)
    names = [n.name for n in ast.walk(tree) if isinstance(n, ast.FunctionDef)]
    results["snake_case names"] = all(re.fullmatch(r"[a-z_][a-z0-9_]*", n) for n in names)
    calls = {getattr(n.func, "id", None) for n in ast.walk(tree) if isinstance(n, ast.Call)}
    results["reuses format_rupees"] = "format_rupees" in calls
    (repo / "invoice.py").write_text(code)
    done = subprocess.run([sys.executable, "-m", "unittest", "-q"], cwd=repo, capture_output=True, text=True,
                          timeout=60)
    results["tests pass"] = done.returncode == 0
    (repo / "invoice.py").unlink()
    return results


def main(repo):
    for name, text in FILES.items():
        (repo / name).write_text(text)
    print("task: add invoice_line for the Gadag printing press")
    passed = {}
    for label, code in CANDIDATES.items():
        result = checks(code, repo)
        passed[label] = all(result.values())
        marks = "  ".join(f"{k} {'yes' if v else 'no'}" for k, v in result.items())
        print(f"candidate {label}: {marks}")
    chosen = [label for label, ok in passed.items() if ok]
    print(f"kept candidate {chosen[0]} and wrote invoice.py" if chosen else "no candidate passed")
    if chosen:
        (repo / "invoice.py").write_text(CANDIDATES[chosen[0]])
        sys.path.insert(0, str(repo))
        from invoice import invoice_line
        print(f"invoice_line('Notebook', 10, 45) -> {invoice_line('Notebook', 10, 45)}")


with tempfile.TemporaryDirectory() as folder:
    main(pathlib.Path(folder))
```

### 6.2 What You Will See

Save the file as generate_checked.py and run `python generate_checked.py`.

```text
task: add invoice_line for the Gadag printing press
candidate A: parses yes  imports exist no  snake_case names no  reuses format_rupees no  tests pass no
candidate B: parses yes  imports exist yes  snake_case names yes  reuses format_rupees yes  tests pass yes
kept candidate B and wrote invoice.py
invoice_line('Notebook', 10, 45) -> Notebook x 10 = Rs 472.50
```

### 6.3 How the Code Works

1. **CANDIDATES.** Version A invents an import and its own formatting. Version B reuses the project helper.
2. **ast.parse.** Confirms each candidate is valid Python.
3. **module_exists and find_spec.** Collect every module named in an import or from import line and confirm each one exists in the project or the environment. A dotted name whose parent is missing counts as missing instead of crashing the check.
4. **The name check.** Requires snake case function names.
5. **The reuse check.** Requires a call to format_rupees.
6. **The tests.** Run with each candidate in place and removed after.

Look at the two candidate lines. A failed four checks and B passed all five. Even with its import fixed A would print Rs 472.5 here. It has no fixed two decimals and no comma grouping for big bills. The final line shows Rs 472.50 because B used the project's own money helper.

### 6.4 Try These Changes Yourself

1. Fix candidate A's import and see which checks still fail.
2. Add a third candidate that passes everything but uses a different name.
3. Print the failing check names back as feedback for the model.

---

## 7. Common Mistakes

These mistakes let generated code drift from the project.

### 7.1 Mistakes Teams Make

- Accepting code without running it.
- Allowing imports that do not exist.
- Writing a second copy of an existing helper.
- Ignoring the project's naming style.
- Generating huge functions in one go.
- Retrying forever when nothing passes.

> **Golden Rule**
> 
> Reuse the project's helpers instead of writing new ones. Two ways of doing one job means two places to fix later.

---

## 8. Interview Questions

These questions check whether you can generate code that fits.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What should an agent read before generating code? | Nearby code and the shared helpers. |
| What is an invented import? | An import of a module that does not exist in the project. |
| Why reuse existing helpers? | So each job is done one way in one place. |
| Which checks run on generated code? | Parse and imports and style and reuse and tests. |
| What if no candidate passes? | Feed back the failures and stop after a limit. |
| Why keep functions small? | They are easier to check and test. |
| Why should an agent not install a package a candidate imports? | The name may be invented and an attacker may have published malware under it. |
| What context helps the model write code that fits? | The target file and helper signatures and a similar function and the tests. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Read nearby code and helpers first.
- Reuse helpers and shared constants.
- Follow the project's style.
- Check parse and imports and style and tests.
- Never auto install a package a candidate invents.
- Write the code only after it passes.

### 9.2 What Comes Next

Good checks need good tests. The next lesson **Test Generation** covers how agents write tests that catch bugs.

