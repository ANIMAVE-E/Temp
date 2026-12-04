# Static Analysis Integration

*AI Engineer › AI Agent Development › AI Coding Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-static-analysis-integration

Some bugs can be found without running a single line. **Static analysis** tools read code and flag patterns that are known to cause trouble. Examples are an import nobody uses and a catch that hides every error. Another is a list used as a default argument. Linters and type checkers are the common ones. **Static analysis integration** means a coding agent runs these tools after every edit. The findings go back to the agent as tasks. The agent fixes them before the tests run. This catches whole classes of bugs in seconds.

![The agent edits a file. Static analysis reads the code. If there are findings the agent fixes each one and the analysis runs again. If not the tests run](../images/aad-static-analysis-integration/overview.png)

*Cheap checks first and slower checks after.*

This lesson covers what static analysis finds and where it fits in the agent loop. A Python example then builds a small linter with the ast module. It finds four problems in a shopping cart file and confirms the fixes.

---

## 1. Understanding Static Analysis

These words describe tools that read code without running it.

- **Static analysis:** Checking code by reading it instead of running it.
- **Linter:** A tool with rules for patterns that often cause bugs.
- **Type checker:** A tool that checks values are used with the right types.
- **Finding:** One problem reported with a file and a line and a rule.
- **Rule:** One known bad pattern such as a mutable default argument.
- **Clean run:** A run of the tools with no findings.

> 💡 **Think of It Like This**
> 
> Think of a quality checker at a saree weaving unit near Ilkal in Bagalkot. Before a saree is washed or worn he runs his eye along the weave. He looks for known faults such as a skipped thread or a loose border.
> 
> He marks each fault for the weaver to fix. Only then does the saree go for the wash test.
> 
> **Running his eye along the weave is static analysis and each known fault is a rule. The marks are findings and the wash test is the test run.**

---

## 2. A Real Story: Two Customers in One Cart

Bagalkot district in Karnataka is home to the Ilkal saree. Weaver cooperatives there now sell to buyers across India online.

### 2.1 The Setup

A weavers cooperative in Bagalkot ran an online shop. President Shrishail Kumbar wanted a quick add to cart feature before a festival sale. Developer Pallavi Badiger asked a coding agent to write it.

### 2.2 What Went Wrong

The agent wrote a function whose cart argument defaulted to a list. In Python that one list is shared by every call. The first customer's saree appeared in the second customer's cart.

Over one weekend 14 orders came out mixed up. Buyers in other cities got sarees they had never chosen and the cooperative paid for the returns.

![The cart default was one shared list. The first customer added a saree and the second customer's cart showed the same saree. Then 14 orders were mixed up](../images/aad-static-analysis-integration/shared-cart.png)

*A linter flags this pattern in a second.*

### 2.3 Analysis After Every Edit

Pallavi added static analysis to the agent's loop.

> 💡 **Step by Step**
> 
> - A linter ran after every edit the agent made.
> - Each finding went back to the agent with its file and line and rule.
> - The agent fixed findings before it ran the tests.
> - Changes with findings left could not be merged.
> - The rules included mutable defaults and bare catches and unused imports.

---

## 3. What Static Analysis Finds

Each rule targets a known kind of bug. Ruff is a fast Python linter that bundles rules from Pyflakes and pycodestyle and flake8-bugbear. Its rule codes are shown so you can find each rule in the Ruff docs.

| Rule | Ruff Code | Why It Matters | Fix |
|---|---|---|---|
| Mutable default argument | B006 | One list is shared by every call | Default to None and make a new list |
| Bare except | E722 | Hides every error including real bugs | Catch the specific error |
| Unused import | F401 | Clutter and a hidden dependency and slower start | Remove it |
| Compare to None with equals | E711 | Can be fooled by odd objects | Use is None |
| Undefined name | F821 | Crashes when that line runs | Define or import it |

---

## 4. Where It Fits in the Loop

Static tools are fast and cheap. Run them early and often.

![First a syntax check then linter rules then a type checker and last the tests](../images/aad-static-analysis-integration/layers.png)

*Each layer catches what the last one cannot.*

- **After every edit:** Findings are easiest to fix right away.
- **Before tests:** Tests take longer and fail for noisier reasons.
- **As tasks:** Give the agent each finding with its file and line.
- **As a gate:** Refuse to merge while findings remain.
- **Project rules:** Use the team's linter settings so the agent matches the team.

### 4.1 Running Real Tools From the Agent

In a real project the agent runs the team's own tools as shell commands on the files it changed. It asks for machine readable output so findings can be parsed instead of scraped from text.

```bash
ruff check --output-format json cart.py
ruff check --fix cart.py
mypy cart.py
```

- **ruff check with JSON output:** Each finding comes with its rule code and message and file and row and column. The agent turns each one into a task.
- **ruff check --fix:** Applies the fixes Ruff marks as safe such as removing an unused import. The agent should let the tool make these mechanical edits and spend its own effort on the rest.
- **mypy or Pyright:** Type checkers for typed Python. They catch calls with the wrong argument types and values that may be None.
- **Only changed files first:** On a large repository the agent checks the files it touched after each edit. The full run happens in CI before merge.

> **Golden Rule**
> 
> Run static analysis after every edit and fix findings before running tests. A rule that takes a second can save a weekend of mixed orders.

---

## 5. Using Findings Well

Findings are only useful if they are handled with care.

- **Fix the cause:** Change the code and do not silence the rule.
- **Ask before ignoring:** A rule turned off needs a reason a person agrees with. Watch for an agent quietly adding `# noqa` or `# type: ignore` comments. Those silence a finding without fixing it.
- **Check the fix:** Run the tools again after each change.
- **Watch for new findings:** A fix can introduce a different problem.

---

## 6. Build a Linter in Python

This example writes a cart module with four known problems. A small linter built on the ast module finds them. A demo shows the shared cart bug in action. After four small fixes the linter runs clean and the bug is gone.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Real projects use tools such as Ruff or Pylint and mypy. The idea is the same.

```python
import ast
import pathlib
import subprocess
import sys
import tempfile

CART = ("import os\n\n\n"
        "def add_item(item, cart=[]):\n"
        "    cart.append(item)\n"
        "    return cart\n\n\n"
        "def parse_qty(text):\n"
        "    try:\n        return int(text)\n"
        "    except:\n        return 0\n\n\n"
        "def is_empty(cart):\n"
        "    return cart == None or len(cart) == 0\n")
FIXES = [
    ("import os\n\n\n", ""),
    ("def add_item(item, cart=[]):\n    cart.append(item)",
     "def add_item(item, cart=None):\n    cart = [] if cart is None else cart\n    cart.append(item)"),
    ("    except:\n        return 0", "    except ValueError:\n        return 0"),
    ("cart == None", "cart is None"),
]


def lint(path):
    tree = ast.parse(path.read_text())
    found = []
    imported = {a.asname or a.name.split(".")[0] for n in ast.walk(tree) if isinstance(n, ast.Import) for a in n.names}
    used = {n.id for n in ast.walk(tree) if isinstance(n, ast.Name)}
    for name in sorted(imported - used):
        found.append((1, "unused import", name))
    for node in ast.walk(tree):
        if isinstance(node, ast.FunctionDef):
            for default in node.args.defaults:
                if isinstance(default, (ast.List, ast.Dict, ast.Set)):
                    found.append((node.lineno, "mutable default argument", node.name))
        if isinstance(node, ast.ExceptHandler) and node.type is None:
            found.append((node.lineno, "bare except hides every error", ""))
        if isinstance(node, ast.Compare) and any(isinstance(c, ast.Constant) and c.value is None
                                                 for c in node.comparators):
            if any(isinstance(op, (ast.Eq, ast.NotEq)) for op in node.ops):
                found.append((node.lineno, "compare to None with == instead of is", ""))
    return sorted(found)


def shared_cart_demo(repo):
    code = "from cart import add_item\na = add_item('Ilkal saree')\nb = add_item('cotton dupatta')\nprint(b)"
    return subprocess.run([sys.executable, "-B", "-c", code], cwd=repo, capture_output=True, text=True).stdout.strip()


def main(repo):
    path = repo / "cart.py"
    path.write_text(CART)
    print("lint before")
    for line, rule, name in lint(path):
        print(f"  cart.py:{line}  {rule} {name}".rstrip())
    print(f"second customer's cart before: {shared_cart_demo(repo)}")
    text = path.read_text()
    for old, new in FIXES:
        text = text.replace(old, new)
    path.write_text(text)
    compile(text, "cart.py", "exec")
    print(f"lint after fixes: {lint(path) or 'clean'}")
    print(f"second customer's cart after:  {shared_cart_demo(repo)}")


with tempfile.TemporaryDirectory() as folder:
    main(pathlib.Path(folder))
```

### 6.2 What You Will See

Save the file as mini_lint.py and run `python mini_lint.py`.

```text
lint before
  cart.py:1  unused import os
  cart.py:4  mutable default argument add_item
  cart.py:12  bare except hides every error
  cart.py:17  compare to None with == instead of is
second customer's cart before: ['Ilkal saree', 'cotton dupatta']
lint after fixes: clean
second customer's cart after:  ['cotton dupatta']
```

### 6.3 How the Code Works

1. **CART.** A module with an unused import and a list default and a bare catch and an equals None check.
2. **lint.** Walks the syntax tree and reports each rule with its line.
3. **shared_cart_demo.** Calls add_item twice in a fresh process and prints the second cart.
4. **FIXES.** Four exact edits that address the four findings.
5. **compile.** Confirms the fixed file is still valid Python.

Look at the two cart lines. Before the fix the later cart also held the earlier saree. After the fix it held only the dupatta and the linter reported clean.

### 6.4 Try These Changes Yourself

1. Add a rule that flags functions longer than twenty lines.
2. Add a dictionary default and see the same rule catch it.
3. Silence the bare catch rule and see the hidden error stay hidden.

---

## 7. Common Mistakes

These mistakes waste what static analysis offers.

### 7.1 Mistakes Teams Make

- Running the linter only before release.
- Turning off rules or adding noqa comments to make findings go away.
- Giving the agent findings without file and line.
- Skipping the type checker on typed code.
- Merging with findings still open.
- Using different rules from the rest of the team.

> **Golden Rule**
> 
> Never silence a rule to get a clean run. Fix the code or get a person to agree on why the rule does not apply.

---

## 8. Interview Questions

These questions check whether you can use static analysis with agents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is static analysis? | Checking code by reading it instead of running it. |
| Why is a list default argument a bug? | Every call reuses the same list object. |
| Why avoid a bare except? | It hides every error including real bugs. |
| When should agents run linters? | Straight after each edit with tests after. |
| How should findings reach the agent? | As tasks with file and line and rule. |
| What should block a merge? | Open findings from the agreed rules. |
| Which findings can the tool fix itself? | Safe mechanical ones such as an unused import with ruff check --fix. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Static analysis finds bugs without running code.
- Run it straight after each change.
- Give findings to the agent as tasks.
- Fix the cause instead of silencing rules.
- Block merges while findings remain.

### 9.2 What Comes Next

Tools catch patterns while reviewers catch intent. The next lesson **Automated Code Review** covers agents that review changes.

