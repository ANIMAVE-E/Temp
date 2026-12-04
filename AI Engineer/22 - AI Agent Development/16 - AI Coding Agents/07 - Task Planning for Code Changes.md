# Task Planning for Code Changes

*AI Engineer › AI Agent Development › AI Coding Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-task-planning-for-code-changes

A coding agent that starts editing at once often finishes half a change. It fixes the function it found first. It forgets the other file that uses it and never adds a test. **Task planning for code changes** means writing a short plan before touching code. The plan lists each step and the file it changes and why. It includes the tests to add and ends by running the tests. The plan is checked against the repository before any edit. Then the agent works through it as a checklist.

![From the task the agent writes a plan of steps and files. If the plan fails its checks it is rewritten. If it passes the steps run in order until the tests pass](../images/aad-task-planning-for-code-changes/overview.png)

*Plan and check and only then edit.*

This lesson covers what a good plan holds and how to check it. It also covers changing the plan when the work brings a surprise. A Python example then rejects a weak plan and runs a good one.

---

## 1. Understanding Change Plans

These words describe planning a code change.

- **Change plan:** An ordered list of steps with the file and the reason for each.
- **Step:** One edit or one new test or one command to run.
- **Plan check:** Code that tests the plan against the repository.
- **Coverage:** Whether every caller and every behaviour is handled by a step.
- **Checklist run:** Working through the steps in order and marking each done.
- **Replanning:** Updating the plan when a step turns up a surprise.

> 💡 **Think of It Like This**
> 
> Think of a boat crew at the Siang river near Pasighat getting ready for a crossing. They list the passengers and the life jackets and the fuel and the landing point before they start.
> 
> The head boatman checks the list against the boat itself. If the river changes midway he changes the plan before going on.
> 
> **The list is the change plan and checking it against the boat is the plan check. Adjusting midway is replanning.**

---

## 2. A Real Story: Half a Change

Pasighat in Arunachal Pradesh sits where the Siang river leaves the hills. Ferries and boats there carry people and goods across the river every day.

### 2.1 The Setup

A ferry ticket app in Pasighat had to give senior citizens half fare. Owner Kaling Pertin wanted it ready for a state scheme starting that month. Developer Yamik Tayeng asked a coding agent to make the change. The agent began editing straight away.

### 2.2 What Went Wrong

The agent created a new discounts module that nothing called. It then changed the price function but missed the receipt function in another file. That file still printed the full fare. It added no tests.

Seniors paid half fare but their receipts showed the full amount. Six hundred receipts were wrong when the transport office checked the scheme claims.

![The agent edited at once. It made a new module that nothing called and forgot the receipt and the tests. Then 600 receipts showed the full fare](../images/aad-task-planning-for-code-changes/no-plan.png)

*Without a plan the agent did the easy half.*

### 2.3 Planning First

Yamik made the agent plan before every change.

> 💡 **Step by Step**
> 
> - The agent wrote a plan listing each file and why it needed a change.
> - Code checked that every file in the plan existed.
> - Code checked that every caller of the changed function had a step.
> - The plan had to add a test and end by running all the tests.
> - The agent worked through the plan as a checklist.

---

## 3. What a Good Plan Holds

A plan is short and specific.

| Part | Example |
|---|---|
| Edit steps with files | Edit pricing.py to give half price from age 60 |
| Steps for every caller | Edit receipt.py to show the real price |
| Test steps | Add a test for a senior ticket and receipt |
| A final run | Run all the tests |
| Reasons | One short line for each step |

A good plan is short. Four clear steps beat a page of vague ones.

---

## 4. Checking the Plan

A plan written by a model can be wrong. Code checks it before any edit.

![The plan is checked so that every file exists and every caller is covered. It must include a test step and end by running the tests](../images/aad-task-planning-for-code-changes/checks.png)

*Four checks catch most weak plans.*

- **Files exist:** An edit step must name a file that is really there. A plan that edits a missing file is guessing. A truly new file needs its own create step and another step that makes existing code use it.
- **Callers covered:** Every file that uses the changed function needs a step.
- **A test step:** New behaviour needs a new test.
- **A final run:** The plan must end by running the tests.

> **Golden Rule**
> 
> Check the plan against the repository before the first edit. A wrong plan costs a few seconds to fix and a wrong change costs much more.

---

## 5. Running and Replanning

Plans meet reality during the work.

- **One step at a time:** Finish and mark each step before the next.
- **Stop on surprise:** If a step reveals another file update the plan first.
- **Check again:** Run the plan checks after every change to the plan.
- **Keep it visible:** Show the plan to the person so they can follow along.

---

## 6. Plan a Change in Python

This example builds a ferry fare repository with a price function and a receipt function and a test. A first plan is checked and fails four ways. A second plan passes and runs as a checklist.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
import pathlib
import subprocess
import sys
import tempfile

FILES = {
    "pricing.py": "def ticket_price(age):\n    return 400\n",
    "receipt.py": "from pricing import ticket_price\n\n\ndef receipt(name, age):\n    return f'{name} paid Rs 400'\n",
    "test_pricing.py": ("import unittest\nfrom pricing import ticket_price\nfrom receipt import receipt\n\n\n"
                        "class Tests(unittest.TestCase):\n"
                        "    def test_adult(self):\n        self.assertEqual(ticket_price(30), 400)\n"),
}
FIRST_PLAN = [
    {"do": "edit", "file": "discounts.py", "why": "add the senior rule"},
    {"do": "edit", "file": "pricing.py", "why": "half price from age 60"},
]
SECOND_PLAN = [
    {"do": "edit", "file": "pricing.py", "why": "half price from age 60",
     "old": "    return 400", "new": "    return 200 if age >= 60 else 400"},
    {"do": "edit", "file": "receipt.py", "why": "show the real price",
     "old": "Rs 400'", "new": "Rs {ticket_price(age)}'"},
    {"do": "test", "file": "test_pricing.py", "why": "cover the senior price and receipt",
     "old": "        self.assertEqual(ticket_price(30), 400)\n",
     "new": ("        self.assertEqual(ticket_price(30), 400)\n\n"
             "    def test_senior(self):\n        self.assertEqual(ticket_price(65), 200)\n"
             "        self.assertEqual(receipt('Oyin', 65), 'Oyin paid Rs 200')\n")},
    {"do": "run", "file": "", "why": "all tests must pass"},
]


def check(plan, root):
    problems = []
    edited = [s["file"] for s in plan if s["do"] == "edit"]
    for step in plan:
        if step["do"] in ("edit", "test") and not (root / step["file"]).exists():
            problems.append(f"{step['file']} does not exist")
    callers = [p.name for p in root.glob("*.py") if "ticket_price" in p.read_text() and p.name != "pricing.py"
               and not p.name.startswith("test_")]
    problems += [f"{c} uses ticket_price but is not in the plan" for c in callers if c not in edited]
    if not any(s["do"] == "test" for s in plan):
        problems.append("no step adds a test")
    if not plan or plan[-1]["do"] != "run":
        problems.append("plan does not end by running the tests")
    return problems


def run(plan, root):
    for n, step in enumerate(plan, 1):
        if step["do"] == "run":
            done = subprocess.run([sys.executable, "-m", "unittest", "-q"], cwd=root, capture_output=True,
                                  text=True, timeout=60)
            result = "pass" if done.returncode == 0 else "fail"
        else:
            path = root / step["file"]
            text = path.read_text()
            if step["old"] not in text:
                print(f"  [ ] {n}. {step['file']} does not contain the expected text so stop and replan")
                return
            path.write_text(text.replace(step["old"], step["new"], 1))
            result = "done"
        print(f"  [x] {n}. {step['do']:<5} {step['file'] or 'tests':<16} {step['why']} -> {result}")
        if result == "fail":
            print("  tests failed so stop and replan")
            return


def main(root):
    for name, text in FILES.items():
        (root / name).write_text(text)
    print("task: senior citizens pay half fare on the Siang ferry")
    for label, plan in (("first plan", FIRST_PLAN), ("second plan", SECOND_PLAN)):
        problems = check(plan, root)
        print(f"{label}: {len(plan)} steps  problems {problems or 'none'}")
    print("running the second plan")
    run(SECOND_PLAN, root)


with tempfile.TemporaryDirectory() as folder:
    main(pathlib.Path(folder))
```

### 6.2 What You Will See

Save the file as change_plan.py and run `python change_plan.py`.

```text
task: senior citizens pay half fare on the Siang ferry
first plan: 2 steps  problems ['discounts.py does not exist', 'receipt.py uses ticket_price but is not in the plan', 'no step adds a test', 'plan does not end by running the tests']
second plan: 4 steps  problems none
running the second plan
  [x] 1. edit  pricing.py       half price from age 60 -> done
  [x] 2. edit  receipt.py       show the real price -> done
  [x] 3. test  test_pricing.py  cover the senior price and receipt -> done
  [x] 4. run   tests            all tests must pass -> pass
```

### 6.3 How the Code Works

1. **FIRST_PLAN.** A weak plan with a missing file and no test and no final run.
2. **SECOND_PLAN.** Four steps with the exact text to change in each file.
3. **check.** Finds missing files and uncovered callers and missing test and run steps.
4. **run.** Applies each step in order and marks it done. It stops if a file no longer holds the expected text or if the tests fail.
5. **The final step.** Runs unittest and reports pass or fail.

Look at the first plan's problems. The check caught the edit to a file that does not exist and the forgotten receipt. It also caught the missing test and the missing final run. The second plan covered all four and its tests passed. The run function also guards each edit. If the text a step expects is not in the file it stops and asks for a new plan instead of marking the step done.

### 6.4 Try These Changes Yourself

1. Remove the receipt step from the second plan and run the check.
2. Add a third file that uses ticket_price and see the check flag it.
3. Change the old text in the receipt step so it no longer matches the file and watch the checklist stop at step 2.

---

## 7. Common Mistakes

These mistakes leave changes half done.

### 7.1 Mistakes Teams Make

- Editing before planning.
- Plans that name files that do not exist.
- Plans with no test step.
- Plans that never run the tests.
- Ignoring a surprise found during a step.
- Long vague plans with no files named.

> **Golden Rule**
> 
> Name the file for every step. A step without a file is a wish and not a plan.

---

## 8. Interview Questions

These questions check whether you can plan code changes.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why plan before editing? | To avoid finishing only half a change. |
| What does each step need? | A file and a short reason. |
| What must every plan end with? | Running the tests. |
| How is a plan checked? | Against the repository by code. |
| What is replanning? | Updating the plan when a step turns up a surprise during the work. |
| Why check callers in the plan? | Every file that uses a changed function needs a step. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Write a short plan before any edit.
- Give every step a file and a short why.
- Include tests and end with a test run.
- Check the plan with code.
- Replan when the work reveals surprises.

### 9.2 What Comes Next

Plans turn into edits. The next lesson **File Reading and Editing** covers making edits safely.

