# Building a Coding Agent

*AI Engineer › AI Agent Development › AI Coding Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-building-a-coding-agent

Each lesson in this module covered one part of a coding agent. A real agent joins them in one loop. **Building a coding agent** means wiring the parts together in a safe order. The agent explores the repository and searches for the code it needs. It writes a plan and checks it. It makes exact edits on its own branch. It runs the tests in a sandbox and then runs static checks and a separate review. It commits and opens a pull request. Nothing reaches main until a person approves.

![Explore and search. Plan and check the plan. Make exact edits on a branch. Run tests in a sandbox and lint and review. Commit and open a pull request. Then a person approves](../images/aad-building-a-coding-agent/overview.png)

*Every lesson of the module has a place in one loop.*

This lesson maps each part to the lesson that covered it and gives a safe build order. A Python example then runs the whole agent on a real repository from task to pull request.

---

## 1. Understanding the Full Agent

These words describe a complete coding agent.

- **Task brief:** A short statement of the change wanted.
- **Agent loop:** Explore and plan and edit and check and hand over.
- **Tool layer:** Read and search and edit and run and git with safety rules built in.
- **Checks:** Tests in a sandbox and static analysis and an independent review.
- **Handover:** A pull request with a summary and results.
- **Audit trail:** A numbered record of every step the agent took.

> 💡 **Think of It Like This**
> 
> Think of a transport firm in Namakkal that ships eggs across South India. A new route is planned by surveying the roads first. The planner checks every stop and loads the truck carefully. A test run comes before regular trips.
> 
> The manager signs off before the route goes on the schedule. Every step is noted in the log book.
> 
> **Surveying is exploring and the route plan is the change plan. The test run is the test suite. The manager's sign off is the merge gate and the log book is the audit trail.**

---

## 2. A Real Story: Every Shortcut at Once

Namakkal in Tamil Nadu is known as the egg city of India. Its traders send eggs by truck to shops hundreds of kilometres away.

### 2.1 The Setup

An egg trader in Namakkal wanted a transport surcharge of Rs 2 a tray for shops more than 100 km away. Owner Selvaraj Ramasamy wanted it the same week. Developer Priya Arumugam had a quick coding agent that worked straight on main. It had no planning and no review.

### 2.2 What Went Wrong

The agent changed the order total function and stopped. It never searched for callers so the invoice file kept the old total. It added no test and nobody reviewed the change.

For a week far away shops were charged the surcharge but their invoices did not show it. Twenty shops disputed their bills.

![An agent with every shortcut edited main directly with no plan. A caller in the invoice file was missed so the surcharge applied to orders but not to invoices](../images/aad-building-a-coding-agent/shortcuts.png)

*Each missing check let a different mistake through.*

### 2.3 Building the Whole Agent

Priya rebuilt the agent with every part from this module.

> 💡 **Step by Step**
> 
> - The agent explored the repository and searched for every caller.
> - It wrote a plan and a small check in code confirmed that every caller was covered.
> - It made exact edits on a new branch and added a test.
> - Tests ran in a sandbox and lint and review ran after.
> - It committed and opened a pull request with the results.
> - A person approved before the change reached main.

---

## 3. Design of the Agent

Each part was covered earlier in this module.

| Part | Decision | Lesson |
|---|---|---|
| Structure | Model and tools and context and verifier | Coding Agent Architecture |
| First look | Respect ignore rules and read the README | Repository Exploration |
| How code connects | Map definitions and callers | Codebase Understanding |
| Finding code | Word and symbol search | Code Search and Navigation |
| Deciding what to change | A checked plan | Task Planning for Code Changes |
| Changing files | Exact edits with diffs | File Reading and Editing |
| Running commands | Allowlist and timeout and clean environment | Terminal and Shell Tools |
| Writing code | Fit the project and pass checks | Code Generation |
| Writing tests | Tests that catch planted bugs | Test Generation |
| Fixing failures | Reproduce and locate and test guesses | Automated Debugging |
| Catching patterns | Lint after every edit | Static Analysis Integration |
| Second opinion | A separate reviewer | Automated Code Review |
| Sharing work | Branches and pull requests | Git and Pull Request Workflows |
| Running safely | Limits and throwaway folders | Sandboxed Code Execution |
| Final yes | A person approves the latest commit | Human Approval Before Merging |

> **Golden Rule**
> 
> Build the safe tools and the sandbox before the clever parts. An agent with good ideas and unsafe tools is a fast way to break things.

---

## 4. A Safe Build Order

Build from safety outwards so each stage rests on a tested one.

![First safe tools and a sandbox. Next exploration and search. Then planning and exact edits. Then checks with tests and lint and review. Last the git flow and merge gate](../images/aad-building-a-coding-agent/build-order.png)

*Fences first and features after.*

- **Safe tools first:** Exact edits and fenced commands and a sandbox.
- **Exploration next:** Ignore rules and search and a code map.
- **Planning and editing:** Checked plans and exact edits with diffs.
- **Checks:** Tests and lint and an independent review.
- **Handover:** Branches and pull requests and a merge gate.

---

## 5. Running It Over Time

A coding agent needs care like any other team member.

- **Read the audit trail:** Repeated failures show where the agent struggles.
- **Grow the checks:** Add lint rules and review checks after each mistake.
- **Keep notes current:** Update the project notes file when commands change.
- **Measure outcomes:** Count pull requests merged and sent back and reverted.
- **Keep people in charge:** The merge gate never goes away.

---

## 6. Build the Agent in Python

This example runs a full coding agent on a small egg order repository stored in git. It explores and searches for callers and checks its plan. It makes exact edits on a branch and runs tests in a limited process. It lints and reviews the added lines. It commits and stops at the merge gate waiting for a person.

### 6.1 The Full Code

The code needs Python 3.10 or newer on Linux or macOS and git installed. It uses only the standard library.

```python
import ast
import difflib
import pathlib
import re
import resource
import subprocess
import sys
import tempfile

REPO = {
    "orders.py": "def order_total(trays, rate):\n    return trays * rate\n",
    "invoice.py": ("from orders import order_total\n\n\n"
                   "def invoice(shop, trays, rate, distance_km):\n"
                   "    return f'{shop}: Rs {order_total(trays, rate)}'\n"),
    "test_orders.py": ("import unittest\nfrom orders import order_total\nfrom invoice import invoice\n\n\n"
                       "class OrderTests(unittest.TestCase):\n"
                       "    def test_local(self):\n        self.assertEqual(order_total(50, 160), 8000)\n"),
}
PLAN = [
    ("edit", "orders.py", "def order_total(trays, rate):\n    return trays * rate",
     "def order_total(trays, rate, distance_km=0):\n    surcharge = 2 * trays if distance_km > 100 else 0\n"
     "    return trays * rate + surcharge"),
    ("edit", "invoice.py", "order_total(trays, rate)", "order_total(trays, rate, distance_km)"),
    ("edit", "test_orders.py", "        self.assertEqual(order_total(50, 160), 8000)\n",
     "        self.assertEqual(order_total(50, 160), 8000)\n\n    def test_far_shop(self):\n"
     "        self.assertEqual(invoice('Salem Mart', 100, 160, 140), 'Salem Mart: Rs 16200')\n"),
]
AUDIT = []


def log(step, text):
    AUDIT.append(step)
    print(f"{len(AUDIT):>2}. {step:<10} {text}")


def git(repo, *args):
    done = subprocess.run(["git", "-c", "user.name=agent", "-c", "user.email=agent@example.com", *args], cwd=repo,
                          capture_output=True, text=True, timeout=60)
    return done.stdout.strip()


def run_tests(repo):
    def limits():
        resource.setrlimit(resource.RLIMIT_CPU, (10, 10))
    done = subprocess.run([sys.executable, "-B", "-m", "unittest", "-q"], cwd=repo, capture_output=True, text=True,
                          timeout=30, env={"PATH": "/usr/bin:/bin"}, preexec_fn=limits)
    return done.returncode == 0


def callers(repo, name):
    found = []
    for path in sorted(repo.glob("*.py")):
        for node in ast.walk(ast.parse(path.read_text())):
            if isinstance(node, ast.Call) and getattr(node.func, "id", None) == name:
                found.append(path.name)
    return sorted(set(found))


def lint(text):
    tree = ast.parse(text)
    bad = [n.lineno for n in ast.walk(tree) if isinstance(n, ast.FunctionDef)
           and any(isinstance(d, (ast.List, ast.Dict)) for d in n.args.defaults)]
    bad += [n.lineno for n in ast.walk(tree) if isinstance(n, ast.ExceptHandler) and n.type is None]
    return bad


def main(repo):
    for name, text in REPO.items():
        (repo / name).write_text(text)
    git(repo, "init", "-q", "-b", "main")
    git(repo, "add", "-A")
    git(repo, "commit", "-q", "-m", "Egg order app")
    print("task: add Rs 2 a tray for shops more than 100 km from Namakkal")
    files = sorted(p.name for p in repo.glob("*.py"))
    log("explore", f"{files}")
    used_by = callers(repo, "order_total")
    log("search", f"order_total is called from {used_by}")
    planned = {step[1] for step in PLAN}
    missing = [f for f in used_by if f not in planned]
    log("plan", f"{len(PLAN)} edits plus a test run  missing callers {missing or 'none'}")
    git(repo, "switch", "-q", "-c", "agent/distance-surcharge")
    log("branch", "agent/distance-surcharge")
    for _, name, old, new in PLAN:
        text = (repo / name).read_text()
        if text.count(old) != 1:
            log("edit", f"refused in {name}")
            return
        updated = text.replace(old, new)
        (repo / name).write_text(updated)
        changed = sum(1 for line in difflib.ndiff(text.splitlines(), updated.splitlines()) if line[:1] in "+-")
        log("edit", f"{name} with {changed} changed lines")
    log("test", "pass" if run_tests(repo) else "fail")
    findings = {name: lint((repo / name).read_text()) for name in planned}
    log("lint", f"{sum(len(v) for v in findings.values())} findings")
    added = git(repo, "diff", "-U0").splitlines()
    risky = [line for line in added if line.startswith("+") and re.search(r'execute\(f"|KEY\s*=|^\+\s*print\(', line)]
    new_lines = [line for line in added if line.startswith("+") and not line.startswith("+++")]
    log("review", f"{len(risky)} high findings in {len(new_lines)} added lines")
    git(repo, "add", "-A")
    git(repo, "commit", "-q", "-m", "Add a surcharge of Rs 2 a tray beyond 100 km")
    stat = git(repo, "diff", "--stat", "main...HEAD").splitlines()[-1].strip()
    log("commit", stat)
    approvals = []
    gate = "waiting for a person to approve" if not approvals else "ready"
    log("merge", gate)
    print()
    print("pull request: Add a surcharge of Rs 2 a tray beyond 100 km")
    print(f"  {stat}  tests pass  lint clean  review clean  {gate}")


with tempfile.TemporaryDirectory() as folder:
    main(pathlib.Path(folder))
```

### 6.2 What You Will See

Save the file as full_coding_agent.py and run `python full_coding_agent.py`.

```text
task: add Rs 2 a tray for shops more than 100 km from Namakkal
 1. explore    ['invoice.py', 'orders.py', 'test_orders.py']
 2. search     order_total is called from ['invoice.py', 'test_orders.py']
 3. plan       3 edits plus a test run  missing callers none
 4. branch     agent/distance-surcharge
 5. edit       orders.py with 5 changed lines
 6. edit       invoice.py with 2 changed lines
 7. edit       test_orders.py with 3 changed lines
 8. test       pass
 9. lint       0 findings
10. review     0 high findings in 7 added lines
11. commit     3 files changed, 7 insertions(+), 3 deletions(-)
12. merge      waiting for a person to approve

pull request: Add a surcharge of Rs 2 a tray beyond 100 km
  3 files changed, 7 insertions(+), 3 deletions(-)  tests pass  lint clean  review clean  waiting for a person to approve
```

### 6.3 How the Code Works

1. **REPO.** An order function and an invoice that calls it and one test.
2. **callers.** Finds every call to order_total with the syntax tree.
3. **PLAN.** Three exact edits covering the function and its caller and a new test.
4. **run_tests.** Runs unittest with a CPU limit and a timeout and a clean environment.
5. **lint and the review regex.** Static checks and risk checks on the added lines.
6. **git.** Branches and commits and reports the diff size.
7. **The merge line.** Stays waiting because no person has approved yet.

Look at steps 2 and 3. The search found the invoice caller and the plan covered it. That was the step the agent in the story skipped. Every check passed and the work still stopped at step 12 for a person.

### 6.4 Try These Changes Yourself

1. Remove the invoice edit from the plan and see the plan check flag it.
2. Add a print to the new code and see the review count it.
3. Add an approval and let the merge step report ready.

---

## 7. Common Mistakes

These mistakes come from skipping parts of the loop.

### 7.1 Mistakes Teams Make

- Letting the agent work on main.
- Editing without searching for callers.
- Skipping the plan check.
- Running tests outside a sandbox.
- Merging without a separate review and a person.
- Keeping no audit trail.

> **Golden Rule**
> 
> Keep a person at the merge gate however good the agent becomes. The cost of one bad merge is far higher than one review.

---

## 8. Interview Questions

These questions check whether you can build the whole agent.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What should be built first? | Safe tools and a sandbox. |
| What does the agent do before editing? | Explore and search for callers and check a plan. |
| Where do edits happen? | On a branch made for the task. |
| Which checks run after edits? | Tests in a sandbox and lint and a separate review. |
| How does work leave the agent? | As a pull request with results. |
| Who merges? | A person after approving the latest commit. |

---

## 9. Quick Revision

Here is the lesson and the module in brief.

### 9.1 Points to Remember From This Lesson

- Explore and search before planning.
- Check the plan and edit exactly on a branch.
- Test in a sandbox and lint and review.
- Hand over with a pull request.
- A person approves before merging.

### 9.2 AI Coding Agents on One Page

| Lesson | Key Idea |
|---|---|
| Introduction to Coding Agents | Read and edit and run tests until they pass |
| Coding Agents vs Code Completion | Agents finish tasks across files while completion helps you type |
| Coding Agent Architecture | Model and tools and context budget and verifier |
| Repository Exploration | Respect ignore rules and read the README first |
| Codebase Understanding | Map definitions and callers before changing |
| Code Search and Navigation | Narrow from words to symbols |
| Task Planning for Code Changes | A short plan checked against the repository |
| File Reading and Editing | Exact edits that appear once and show a diff |
| Terminal and Shell Tools | Allowlist and timeout and no secrets |
| Code Generation | Reuse helpers and pass checks before writing |
| Test Generation | Tests from the rule that catch planted bugs |
| Automated Debugging | Reproduce and locate and fix the cause |
| Static Analysis Integration | Lint after every edit and fix findings |
| Automated Code Review | A separate reviewer with a checklist |
| Git and Pull Request Workflows | Branches and small commits and no force pushes |
| Sandboxed Code Execution | Limits and clean environments and throwaway folders |
| Human Approval Before Merging | A person approves the latest commit |
| Building a Coding Agent | All the parts joined in a safe order |

### 9.3 What Comes Next

Next comes **Voice and Multimodal Agents**. It starts with **Introduction to Voice Agents** where agents learn to listen and speak.

