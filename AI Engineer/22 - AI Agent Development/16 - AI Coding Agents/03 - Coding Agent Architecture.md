# Coding Agent Architecture

*AI Engineer › AI Agent Development › AI Coding Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-coding-agent-architecture

A coding agent is more than a model that can open files. Several parts work together. The **model** decides the next step. The **tool layer** reads and searches and edits and runs commands. A **workspace** holds a copy of the repository. The **context manager** picks what the model sees within a fixed budget. **Project notes** carry standing rules such as how to run the tests. The **verifier** runs tests and checks to decide when the work is really done. A **controller** runs the loop with limits. A person approves before anything is merged.

![Project notes feed a context manager that works within a budget. The model decides and a controller loop with limits calls the tool layer. The tools work on a workspace copy of the repo and a verifier runs tests and lint](../images/aad-coding-agent-architecture/overview.png)

*Each part has one job. Together they make the agent safe and useful.*

This lesson covers each part and why context management matters most. It also covers project notes and the verifier. A Python example then shows a context manager staying within its budget on a repository far larger than the budget.

---

## 1. Understanding the Parts

These words name the parts of a coding agent.

- **Workspace:** A copy of the repository where the agent can work without harming the real one.
- **Context budget:** A limit you set on how much text the model gets in one step. It sits well below the model's full context window.
- **Context manager:** Code that chooses which notes and files and outputs fit in the budget.
- **Project notes:** A file such as AGENTS.md with commands and rules for agents.
- **Verifier:** The tests and checks that decide whether a change works.
- **Controller:** The loop that calls the model and tools and enforces limits.

> 💡 **Think of It Like This**
> 
> Think of a rafting team on the Ganga at Rishikesh. The guide decides the line through each rapid. The paddlers do the work. The guide studies only the next stretch of river and not the whole route at once.
> 
> A rules board at the base camp lists the moves no raft may ever make. A safety officer checks each raft at the end. The trip leader turns the group back if time runs out.
> 
> **The guide is the model and the paddlers are the tool layer. The next stretch is the context. The rules board is the project notes and the safety officer is the verifier.**

---

## 2. A Real Story: The File That Got Cut Off

Rishikesh in Uttarakhand draws visitors from around the world for yoga and rafting. Retreat centres there take bookings online for week long stays.

### 2.1 The Setup

A yoga retreat company in Rishikesh wanted a weekly discount added to its booking site. Owner Anand Bhatt wanted it live before the season. Developer Megha Rawat pointed a coding agent at the repository. Her setup pasted every file into the model at every step.

### 2.2 What Went Wrong

Large page templates filled the model's window. The pricing file was cut off at the end. The agent changed an old migration file that held rates instead of the pricing function. A 500 line test log then pushed the task itself out of view.

The agent reported the work as done. For three days week long stays were charged without the discount. Eighteen guests were overcharged and had to be refunded.

![The whole repository was pasted every turn. The pricing file was cut off and the agent edited an old migration. Eighteen guests were overcharged](../images/aad-coding-agent-architecture/whole-repo.png)

*Too much context hid the one file that mattered.*

### 2.3 Building the Parts Properly

Megha rebuilt the agent with clear parts.

> 💡 **Step by Step**
> 
> - A context manager kept the model's input under a fixed budget.
> - Project notes listed the test command and the folders agents must not edit.
> - The agent found files by search and read only those.
> - Long command output was cut to its first and last lines.
> - The tool layer refused edits in forbidden folders whatever the model said.
> - Only a passing test run counted as done.

---

## 3. The Parts

Each part has one clear job.

| Part | Job | In the Example |
|---|---|---|
| Model | Decide the next step | A scripted stand in |
| Tool layer | Read and search and edit and run | The Tools class |
| Workspace | Hold a copy of the repository | A temporary folder |
| Context manager | Pick the input for each step | The ContextManager class |
| Project notes | Give standing rules | AGENTS.md |
| Verifier | Decide whether it works | python -m unittest |
| Controller | Run the loop with limits | The main function |

---

## 4. Managing Context

Most coding agent failures start with the wrong context. Either the right file is missing or it is buried.

![The whole repo is 96,715 characters. The agent keeps the notes and file names and one file found by search and test output trimmed to 11 lines. That uses 1,072 of a 6,000 budget](../images/aad-coding-agent-architecture/context-budget.png)

*The model sees a small and useful slice.*

- **Names before contents:** Show file names first and open only what is needed.
- **Search to choose:** Find the files that mention the function or term.
- **Trim long output:** Keep the first and last lines of logs where errors usually appear.
- **Summarise old steps:** Replace long history with a short note.
- **Always keep:** The task and the project notes stay in every step.

Why not simply use a model with a huge context window? Three reasons. Every step sends the whole context again so cost grows with each step. Long inputs make each step slower. And models are less reliable at using a detail buried in the middle of a very long input. A small and well chosen context beats a large and noisy one.

Real models count context in **tokens** and not characters. For English text and code one token is roughly three to four characters. The example below counts characters only to keep the code simple. A production context manager would count tokens with the model's own tokenizer.

> **Golden Rule**
> 
> Feed the model only what the next decision needs. A full repository in the prompt buries the one file that matters.

---

## 5. Project Notes and the Verifier

Notes tell the agent the house rules. The verifier tells everyone the truth.

- **Notes file:** Commands to build and test and folders that are off limits.
- **Common names:** Many agents read a file named AGENTS.md at the repository root. Some tools use their own name such as CLAUDE.md for Claude Code. The idea is the same.
- **Enforce in tools:** A rule only in the prompt can be ignored. A rule in the tool layer cannot.
- **Verifier decides done:** The agent's own claim is not enough.
- **Keep notes short:** A few clear rules beat a long document.

---

## 6. Build the Parts in Python

This example builds a retreat booking repository of about 97,000 characters with a project notes file. A context manager with a budget of 6,000 characters chooses what to keep. The tool layer refuses an edit in a forbidden folder. The verifier decides when the discount works.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
import pathlib
import subprocess
import sys
import tempfile

NOTES = "Rules for agents\n- Run tests with python -m unittest\n- Never edit files in migrations\n"
PRICING = "def retreat_price(nights, rate):\n    return nights * rate\n"
NOISY_TEST = (
    "import unittest\nfrom retreats.pricing import retreat_price\n\n\n"
    "class PriceTests(unittest.TestCase):\n"
    "    def test_week_discount(self):\n"
    "        for n in range(500):\n"
    "            print(f'checking booking {n}')\n"
    "        self.assertEqual(retreat_price(7, 3000), 18900)\n"
)


def make_repo(root):
    (root / "AGENTS.md").write_text(NOTES)
    for folder in ("retreats", "migrations", "templates", "static"):
        (root / folder).mkdir()
        (root / folder / "__init__.py").write_text("")
    (root / "retreats" / "pricing.py").write_text(PRICING)
    (root / "migrations" / "0002_prices.py").write_text("RATES = {'yoga': 3000}\n")
    for n in range(24):
        (root / "templates" / f"page_{n}.html").write_text("<div>" + "retreat details " * 250 + "</div>\n")
    (root / "test_pricing.py").write_text(NOISY_TEST)


class ContextManager:
    def __init__(self, budget):
        self.budget, self.parts = budget, []

    def add(self, label, text):
        self.parts.append((label, text))

    def used(self):
        return sum(len(text) for _, text in self.parts)

    @staticmethod
    def trim(text, keep=5):
        lines = text.splitlines()
        if len(lines) <= keep * 2:
            return text
        return "\n".join(lines[:keep] + [f"... {len(lines) - keep * 2} lines cut ..."] + lines[-keep:])


class Tools:
    def __init__(self, root, notes):
        self.root, self.blocked = root, [line.split("in ")[-1] for line in notes.splitlines() if "Never edit" in line]

    def list_files(self):
        return sorted(str(p.relative_to(self.root)) for p in self.root.rglob("*") if p.is_file())

    def search(self, word):
        return [f for f in self.list_files() if f.endswith(".py") and word in (self.root / f).read_text()]

    def read(self, name):
        return (self.root / name).read_text()

    def edit(self, name, old, new):
        if any(name.startswith(folder) for folder in self.blocked):
            return f"refused: project notes forbid edits in {name.split('/')[0]}"
        path = self.root / name
        path.write_text(path.read_text().replace(old, new))
        return f"edited {name}"

    def run_tests(self):
        done = subprocess.run([sys.executable, "-m", "unittest"], cwd=self.root, capture_output=True, text=True,
                              timeout=60)
        return done.returncode == 0, done.stdout + done.stderr


def main(root):
    make_repo(root)
    notes = (root / "AGENTS.md").read_text()
    tools, context = Tools(root, notes), ContextManager(budget=6000)
    whole = sum(len(p.read_text()) for p in root.rglob("*") if p.is_file())
    context.add("notes", notes)
    context.add("file list", "\n".join(tools.list_files()))
    print(f"whole repository would be {whole:,} characters against a budget of {context.budget:,}")
    print(f"step 1  notes and file names         context {context.used():,}")
    hits = tools.search("retreat_price")
    source = [h for h in hits if not h.startswith("test_")]
    context.add(source[0], tools.read(source[0]))
    print(f"step 2  search found {hits} and read {source[0]}  context {context.used():,}")
    ok, output = tools.run_tests()
    short = context.trim(output)
    context.add("test output", short)
    print(f"step 3  tests {'pass' if ok else 'fail'}  output {len(output.splitlines())} lines kept "
          f"{len(short.splitlines())}  context {context.used():,}")
    print(f"step 4  {tools.edit('migrations/0002_prices.py', '3000', '2700')}")
    print(f"step 5  {tools.edit(source[0], 'return nights * rate', 'return nights * rate * (0.9 if nights >= 7 else 1)')}")
    ok, output = tools.run_tests()
    print(f"step 6  tests {'pass' if ok else 'fail'}  context {context.used():,} of {context.budget:,}")


with tempfile.TemporaryDirectory() as folder:
    main(pathlib.Path(folder))
```

### 6.2 What You Will See

Save the file as agent_parts.py and run `python agent_parts.py`.

```text
whole repository would be 96,715 characters against a budget of 6,000
step 1  notes and file names         context 784
step 2  search found ['retreats/pricing.py', 'test_pricing.py'] and read retreats/pricing.py  context 842
step 3  tests fail  output 513 lines kept 11  context 1,072
step 4  refused: project notes forbid edits in migrations
step 5  edited retreats/pricing.py
step 6  tests pass  context 1,072 of 6,000
```

### 6.3 How the Code Works

1. **make_repo.** Builds notes and a pricing file and a migration and 24 large templates and a noisy test.
2. **ContextManager.** Adds parts and counts characters and trims long text to its opening and closing lines.
3. **Tools.** Lists and searches and reads files and refuses edits in folders the notes forbid.
4. **run_tests.** The verifier. It runs unittest and returns pass or fail with the output.
5. **main.** The controller. It runs six steps and prints the context size after each.

Look at the first line and the step lines. Here the repository was sixteen times the budget yet the context never passed 1,072 characters. The test log of 513 lines shrank to 11. Its tool layer refused the migration edit. The real fix passed the tests.

### 6.4 Try These Changes Yourself

1. Add every file to the context and see how far past the budget it goes.
2. Add a rule to the notes that forbids editing templates and test it.
3. Change trim to keep 10 lines from each end.

---

## 7. Common Mistakes

These mistakes come from treating the agent as one big prompt.

### 7.1 Mistakes Teams Make

- Pasting the whole repository into every step.
- Dumping full test logs into the context.
- Writing rules only in the prompt and not in the tools.
- Running with no step limit.
- Letting the agent decide it is done without the verifier.
- Working on the real checkout instead of a copy.

> **Golden Rule**
> 
> Put forbidden folders in the tool layer and not only in the prompt. A rule the model can forget is not a rule.

---

## 8. Interview Questions

These questions check whether you know the parts of a coding agent.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does the context manager do? | Chooses what the model sees within a budget. |
| What are project notes? | A file of commands and rules for agents such as AGENTS.md. |
| What decides when work is done? | The verifier through tests and checks. |
| Why trim long command output? | Long logs bury the task and the error. |
| Why enforce rules in the tool layer? | The model can forget a rule but the code cannot. |
| Why use a workspace copy? | So mistakes do not touch the real repository. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- A coding agent has a model and tools and a workspace.
- A context manager keeps input within a budget.
- Project notes give rules and tools enforce them.
- The verifier decides when work is done.
- A controller runs the loop with limits.

### 9.2 What Comes Next

An agent must first learn its way around a repository. The next lesson **Repository Exploration** covers how.

