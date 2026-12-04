# Build Your Own Autonomous Software Engineer Agent

*AI Engineer › Basic AI Agent Projects* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-project/build-your-own-autonomous-software-engineer-agent

Every project on this platform up to this point does one job well. Read code and document it. Read a trace and explain it. Fix a failing test. Write a PR description.

None of those jobs happens alone in a real engineering task. A real task needs a plan a first attempt at code a real test run a fix if that test fails and a description of the change once it finally passes.

This project chains those pieces into one loop. It takes a task description and produces a working tested change with a PR description.

Everything below runs in one process. There is no real GitHub call anywhere in this project. The final "open a PR" step is a labeled simulation that produces the same structured output a real call would send.

![A task description is planned into a function a first draft is generated and tested for real a fix is applied if it fails and a simulated PR description comes out at the end](images/build-your-own-autonomous-software-engineer-agent/1786054460835-124117052.png)

*What this project builds: the earlier agent pieces chained into one working loop.*

---

## 1. Real-World Story and the Problem It Solves

> 💡 **Real-world example**
> 
> A product manager files a ticket: add a cart total function that gives members a discount. An engineer plans it writes a first draft runs it finds a bug where non-members get the discount too fixes it and opens a PR describing the change.
> 
> That is five distinct skills done by one person on one small task. Most AI coding tools only automate one of those five steps at a time.
> 
> An autonomous software engineer agent is what happens when a system chains all five together itself. It checks its own work with a real test at every stage instead of stopping after the first draft.

A tool that only writes documentation cannot tell you whether the code it wrote actually works. A tool that only fixes a known bug never plans anything on its own. Each of the earlier projects on this platform is useful but each one stops short of a full task.

The gap between those individual tools and a genuinely useful assistant is the chain itself. A plan without a test run is a guess. A draft without a fix loop breaks on the first real bug.

This project closes that gap by wiring the stages together with a real test as the gate between them. Nothing moves forward until it has actually run and actually passed.

---

## 2. Core Concepts

An autonomous software engineer agent is a pipeline not a single model call. Each stage takes the previous stage's output and produces something more concrete.

The plan stage turns a sentence into structured facts: a function name its parameters and any rule stated in the task. Nothing here is guessed beyond what the sentence actually says.

The draft stage turns that plan into a first attempt at real code. It is allowed to be wrong. The whole point of the next stage is to catch that.

The verify stage runs a real test against the draft the same way a standalone bug-fixing agent would. A draft is never trusted just because it looks reasonable.

The fix stage only runs when verify fails. It proposes a targeted change and the pipeline loops back to verify again never assuming the fix worked without re-running the test.

- Plan: extract the function name parameters and any stated rule from the task description.
- Draft: generate a first-attempt implementation from the plan.
- Verify: run a real test against the draft and report a real pass or fail.
- Fix: propose a targeted change only after a real failure never before.
- Simulated PR: produce a structured title summary and test plan once the code actually passes.
- End-to-end loop: chain all five stages so one task description produces one verified described change.

### 2.1 The pipeline as five small stages

![Plan flows into draft draft flows into verify verify flows into fix and fix produces the simulated PR](images/build-your-own-autonomous-software-engineer-agent/1786054463089-837615844.png)

*Each stage is small and separately testable. None of them do more than one job.*

### 2.2 The loop hiding inside the pipeline

![A task goes in draft and test repeat until the test passes and only then does a PR come out](images/build-your-own-autonomous-software-engineer-agent/1786054464672-71498377.png)

*Draft and verify are really one loop. The pipeline only exits it once a real pass happens.*

```python
import re


def plan_task(task_description):
    """Stage 1: turn a freeform task description into a concrete plan."""
    name_match = re.search(r'function (\w+)\(([^)]*)\)', task_description)
    function_name = name_match.group(1)
    params = [x.strip() for x in name_match.group(2).split(',')]
    return {"function_name": function_name, "params": params}


def generate_code(plan):
    """Stage 2: generate a first draft implementation from the plan."""
    fn = plan["function_name"]
    args = ", ".join(plan["params"])
    return f"def {fn}({args}):\n    pass  # TODO: fill in real logic\n"


if __name__ == "__main__":
    task = "Write a function greet(name) that returns a greeting string."
    plan = plan_task(task)
    print("plan:", plan)
    draft = generate_code(plan)
    print("draft code:")
    print(draft)

# Output:
# plan: {'function_name': 'greet', 'params': ['name']}
# draft code:
# def greet(name):
#     pass  # TODO: fill in real logic
#

```

---

## 3. How It Works

### 3.1 Chaining plan code and test step by step

> 💡 **Step-by-step workflow**
> 
> - Plan the task: extract the function name parameters and any stated rule from the description.
> - Generate a first-draft implementation from the plan.
> - Run a real test against the draft.
> - If the test fails apply a targeted fix and re-run the same test.
> - Once the test passes produce a simulated PR description for the final verified code.

![A plan is extracted from the task draft code is generated a real test runs a failure loops back through a targeted fix and a pass moves on to the simulated PR](images/build-your-own-autonomous-software-engineer-agent/1786054466449-631675291.png)

*The loop only advances past testing once a real pass happens.*

### 3.2 The fix-and-reverify loop before producing a PR

The most important rule in this whole project is small: never trust a fix without re-running the exact same test that first caught the bug.

A fix that "looks right" is worth nothing until it is executed. The loop below applies one candidate fix runs the real test again and only stops once that test genuinely passes.

A cap on attempts matters here too. A task with no correct answer under the current fix strategy should return a clear failure not spin forever.

```python
import re
import traceback


def plan_task(task_description):
    name_match = re.search(r'function (\w+)\(([^)]*)\)', task_description)
    function_name = name_match.group(1)
    params = [x.strip() for x in name_match.group(2).split(',')]
    percent_match = re.search(r'(\d+)\s*percent', task_description)
    rate = int(percent_match.group(1)) / 100 if percent_match else 0.0
    return {"function_name": function_name, "params": params, "rate": rate}


def generate_code(plan):
    fn = plan["function_name"]
    a, b = plan["params"]
    rate = plan["rate"]
    # First-draft bug: the discount is applied to everyone, membership is
    # never checked.
    return (
        f"def {fn}({a}, {b}):\n"
        f"    total = sum(item['price'] for item in {a})\n"
        f"    return total * (1 - {rate})\n"
    )


def run_test(source, test_code):
    namespace = {}
    try:
        exec(source, namespace)
        exec(test_code, namespace)
        return {"passed": True, "error": None}
    except AssertionError as exc:
        return {"passed": False, "error": f"AssertionError: {exc}"}
    except Exception:
        return {"passed": False, "error": traceback.format_exc().strip().splitlines()[-1]}


def propose_fix(source, plan):
    fn = plan["function_name"]
    a, b = plan["params"]
    rate = plan["rate"]
    buggy_line = f"    return total * (1 - {rate})"
    fixed_block = f"    if {b}:\n        return total * (1 - {rate})\n    return total"
    return source.replace(buggy_line, fixed_block, 1)


def run_loop(task_description, test_code, max_attempts=2):
    """Chain plan, draft, and test. Loop back through a fix once, and only
    once, re-verifying with the same real test each time."""
    plan = plan_task(task_description)
    source = generate_code(plan)
    result = run_test(source, test_code)
    attempts = 1

    while not result["passed"] and attempts < max_attempts:
        source = propose_fix(source, plan)
        result = run_test(source, test_code)
        attempts += 1

    return {"passed": result["passed"], "attempts": attempts, "source": source}


if __name__ == "__main__":
    task = (
        "Write a function cart_total(items, is_member) that sums the price "
        "of each item, and gives members a 10 percent discount off the total."
    )
    tests = (
        "assert cart_total([{'price': 100}], False) == 100\n"
        "assert cart_total([{'price': 100}], True) == 90.0"
    )
    outcome = run_loop(task, tests)
    print("passed:", outcome["passed"])
    print("attempts:", outcome["attempts"])
    print("final source:")
    print(outcome["source"])

# Output:
# passed: True
# attempts: 2
# final source:
# def cart_total(items, is_member):
#     total = sum(item['price'] for item in items)
#     if is_member:
#         return total * (1 - 0.1)
#     return total
#

```

---

## 4. Architecture and System Design

### 4.1 Architecture diagram

![A task description reaches an orchestrator the orchestrator drives the plan draft and fix functions an isolated test runner gates progress and a simulated PR comes out on a pass](images/build-your-own-autonomous-software-engineer-agent/1786054468216-125992725.png)

*The orchestrator owns the loop. Every stage function stays small and replaceable on its own.*

### 4.2 Stopping the pipeline safely if a stage cannot succeed

Not every task description is even parseable. If the plan stage cannot find a function to write drafting code for it and testing that code is a waste of work.

A well-designed pipeline stops at the first stage that genuinely cannot succeed. It returns a labeled failure naming that stage instead of letting garbage flow downstream.

This matters more once a fix stage is added. Without an early stop a bad plan can burn through every fix attempt on a draft that was never going to be right.

```python
class PlanningFailed(Exception):
    """Raised when the task description cannot be turned into a plan at
    all, so the pipeline should stop before wasting a draft or a test run."""


def plan_task(task_description):
    if "function " not in task_description:
        # Nothing here even names a function to write. Fail fast instead
        # of guessing a function name and drafting code for it.
        raise PlanningFailed(f"no function signature found in: {task_description!r}")
    name = task_description.split("function ")[1].split("(")[0].strip()
    return {"function_name": name}


def run_pipeline_safely(task_description):
    """Stop the pipeline the moment a stage cannot succeed, instead of
    letting a bad plan flow downstream into a nonsense draft and test."""
    try:
        plan = plan_task(task_description)
    except PlanningFailed as exc:
        return {"success": False, "stage": "plan", "reason": str(exc)}

    return {"success": True, "stage": "plan", "plan": plan}


if __name__ == "__main__":
    good_task = "Write a function total_price(items) that sums item prices."
    bad_task = "Make the checkout page faster somehow."

    print("good task:", run_pipeline_safely(good_task))
    print("bad task:", run_pipeline_safely(bad_task))

# Output:
# good task: {'success': True, 'stage': 'plan', 'plan': {'function_name': 'total_price'}}
# bad task: {'success': False, 'stage': 'plan', 'reason': "no function signature found in: 'Make the checkout page faster somehow.'"}

```

---

## 5. Examples

> 💡 **Real-world production example**
> 
> An autonomous coding agent product receives a ticket asking for a new API endpoint. It plans the change against the real repository drafts a diff runs the project's actual test suite in a sandbox and opens a real pull request once that suite passes.
> 
> The structure is identical to the small pipeline built in this project. Plan draft verify fix describe. What changes at production scale is the sophistication of each stage and the sandboxing around it.
> 
> A model replaces the rule-based plan and fix functions used here. The test stage becomes a real container running a real CI job instead of a single exec call.

The cart_total example used throughout this topic is deliberately small. It fits in one screen and its bug is obvious once you see the test fail.

Real tasks are messier. A task description might be a whole ticket with acceptance criteria spread across several sentences and the plan stage has to pull out every relevant detail correctly.

The shape of the solution does not change with that added complexity. Every extra bit of sophistication still slots into one of the same five stages built here.

---

## 6. Code Implementation

The implementation below builds one class AutonomousEngineer with the plan draft and test stages as small methods.

Keeping each stage as its own method makes every piece independently callable and independently testable the same shape section 7 tests directly.

The first block below only covers plan and draft. It shows the deliberate bug that later gets caught.

```python
import re


class AutonomousEngineer:
    """Each pipeline stage is its own small method, kept separately
    testable instead of one giant function doing everything at once."""

    def plan(self, task_description):
        name_match = re.search(r'function (\w+)\(([^)]*)\)', task_description)
        function_name = name_match.group(1)
        params = [x.strip() for x in name_match.group(2).split(',')]
        percent_match = re.search(r'(\d+)\s*percent', task_description)
        rate = int(percent_match.group(1)) / 100 if percent_match else 0.0
        return {"function_name": function_name, "params": params, "rate": rate}

    def draft(self, plan):
        fn = plan["function_name"]
        a, b = plan["params"]
        rate = plan["rate"]
        # First draft, deliberately buggy: the discount ignores membership.
        return (
            f"def {fn}({a}, {b}):\n"
            f"    total = sum(item['price'] for item in {a})\n"
            f"    return total * (1 - {rate})\n"
        )

    def test(self, source, test_code):
        namespace = {}
        try:
            exec(source, namespace)
            exec(test_code, namespace)
            return {"passed": True, "error": None}
        except AssertionError as exc:
            return {"passed": False, "error": f"AssertionError: {exc}"}


if __name__ == "__main__":
    engine = AutonomousEngineer()
    task = "Write a function cart_total(items, is_member) that sums the price of each item, and gives members a 10 percent discount off the total."
    plan = engine.plan(task)
    draft = engine.draft(plan)
    print("plan:", plan)
    print("draft:")
    print(draft)

# Output:
# plan: {'function_name': 'cart_total', 'params': ['items', 'is_member'], 'rate': 0.1}
# draft:
# def cart_total(items, is_member):
#     total = sum(item['price'] for item in items)
#     return total * (1 - 0.1)
#

```

The next block adds fix and open_pr methods and runs the full pipeline end to end. The bug from the first block gets caught by the test stage and repaired by the fix stage.

open_pr is clearly marked simulated. It never touches a network call. It only returns the same structured shape a real GitHub call would send back.

```python
import re


class AutonomousEngineer:
    def plan(self, task_description):
        name_match = re.search(r'function (\w+)\(([^)]*)\)', task_description)
        function_name = name_match.group(1)
        params = [x.strip() for x in name_match.group(2).split(',')]
        percent_match = re.search(r'(\d+)\s*percent', task_description)
        rate = int(percent_match.group(1)) / 100 if percent_match else 0.0
        return {"function_name": function_name, "params": params, "rate": rate}

    def draft(self, plan):
        fn = plan["function_name"]
        a, b = plan["params"]
        rate = plan["rate"]
        # Deliberate bug: discount applied unconditionally to everyone.
        return (
            f"def {fn}({a}, {b}):\n"
            f"    total = sum(item['price'] for item in {a})\n"
            f"    return total * (1 - {rate})\n"
        )

    def test(self, source, test_code):
        namespace = {}
        try:
            exec(source, namespace)
            exec(test_code, namespace)
            return {"passed": True, "error": None}
        except AssertionError as exc:
            return {"passed": False, "error": f"AssertionError: {exc}"}

    def fix(self, source, plan):
        fn = plan["function_name"]
        a, b = plan["params"]
        rate = plan["rate"]
        buggy_line = f"    return total * (1 - {rate})"
        fixed_block = f"    if {b}:\n        return total * (1 - {rate})\n    return total"
        return source.replace(buggy_line, fixed_block, 1)

    def open_pr(self, plan, final_source, test_result):
        """Simulated: no real GitHub call, just the same structured
        output a real PR agent would send."""
        fn = plan["function_name"]
        return {
            "simulated": True,
            "title": f"feat: add {fn} with member discount",
            "test_plan": f"Ran the acceptance test against {fn}, passed={test_result['passed']}",
        }

    def run(self, task_description, test_code):
        plan = self.plan(task_description)
        source = self.draft(plan)
        result = self.test(source, test_code)
        print("initial test:", result)

        if not result["passed"]:
            source = self.fix(source, plan)
            result = self.test(source, test_code)
            print("after fix test:", result)

        if not result["passed"]:
            return {"success": False, "reason": "no working fix found"}

        pr = self.open_pr(plan, source, result)
        return {"success": True, "source": source, "pr": pr}


if __name__ == "__main__":
    engine = AutonomousEngineer()
    task = "Write a function cart_total(items, is_member) that sums the price of each item, and gives members a 10 percent discount off the total."
    tests = (
        "assert cart_total([{'price': 100}], False) == 100\n"
        "assert cart_total([{'price': 100}], True) == 90.0"
    )
    outcome = engine.run(task, tests)
    print("success:", outcome["success"])
    print("pr:", outcome["pr"])

# Output:
# initial test: {'passed': False, 'error': 'AssertionError: '}
# after fix test: {'passed': True, 'error': None}
# success: True
# pr: {'simulated': True, 'title': 'feat: add cart_total with member discount', 'test_plan': 'Ran the acceptance test against cart_total, passed=True'}

```

![engine.plan feeds engine.draft engine.draft feeds engine.test a failure routes through engine.fix and back to engine.test and a pass reaches engine.open_pr](images/build-your-own-autonomous-software-engineer-agent/1786054469945-697705770.png)

*The class from this section maps one method onto each stage in the loop.*

### 6.1 Going further: capping retries on an unfixable task

A real fix stage will not always have a useful idea. The loop below caps the number of attempts and returns a clear labeled failure once that cap is hit.

```python
def run_test(source, test_code):
    namespace = {}
    try:
        exec(source, namespace)
        exec(test_code, namespace)
        return {"passed": True, "error": None}
    except AssertionError as exc:
        return {"passed": False, "error": f"AssertionError: {exc}"}


def propose_fix(source, attempt):
    """A deliberately unhelpful fix, standing in for a real fix stage
    that has run out of useful ideas for this bug."""
    return source + f"\n# attempt {attempt}: no real change applied\n"


def run_with_cap(source, test_code, max_attempts=3):
    """Cap the number of fix attempts. An unfixable task should return a
    clear failure, not loop forever chasing the same broken test."""
    result = run_test(source, test_code)
    attempts = 1

    while not result["passed"] and attempts < max_attempts:
        source = propose_fix(source, attempts)
        result = run_test(source, test_code)
        attempts += 1

    if not result["passed"]:
        return {"success": False, "reason": "unfixable after max attempts", "attempts": attempts}
    return {"success": True, "attempts": attempts}


if __name__ == "__main__":
    # This function is permanently wrong: it always returns None, and no
    # amount of no-op "fixing" will make the assertion below pass.
    broken_source = "def always_none():\n    return None\n"
    broken_test = "assert always_none() == 42"

    outcome = run_with_cap(broken_source, broken_test, max_attempts=3)
    print(outcome)

# Output:
# {'success': False, 'reason': 'unfixable after max attempts', 'attempts': 3}

```

### 6.2 Going further: a richer PR description from a real diff

The simulated PR in section 6 only reports pass or fail. A more useful version includes the actual diff between the first draft and the final passing source.

```python
import difflib


def build_pr_description(function_name, draft_source, final_source, test_result):
    """Build a richer simulated PR description from a real diff between
    the first draft and the final, passing source."""
    diff_lines = list(difflib.unified_diff(
        draft_source.splitlines(),
        final_source.splitlines(),
        fromfile="draft",
        tofile="final",
        lineterm="",
    ))
    return {
        "simulated": True,
        "title": f"feat: add {function_name}",
        "diff": "\n".join(diff_lines),
        "test_plan": f"passed={test_result['passed']}",
    }


if __name__ == "__main__":
    draft = "def cart_total(items, is_member):\n    total = sum(item['price'] for item in items)\n    return total * (1 - 0.1)\n"
    final = "def cart_total(items, is_member):\n    total = sum(item['price'] for item in items)\n    if is_member:\n        return total * (1 - 0.1)\n    return total\n"

    pr = build_pr_description("cart_total", draft, final, {"passed": True})
    print("title:", pr["title"])
    print("diff:")
    print(pr["diff"])

# Output:
# title: feat: add cart_total
# diff:
# --- draft
# +++ final
# @@ -1,3 +1,5 @@
#  def cart_total(items, is_member):
#      total = sum(item['price'] for item in items)
# -    return total * (1 - 0.1)
# +    if is_member:
# +        return total * (1 - 0.1)
# +    return total

```

---

## 7. Testing Your Code

The pipeline stages are plain functions and methods. That makes them straightforward to test with plain assert statements no framework required.

Test the plan stage against sentences with and without a stated discount rate. Test the fix stage against a known buggy source and confirm the exact repair it produces.

These tests only cover the rule-based stages built in this topic. Swapping plan or fix for a real model call would mean testing the surrounding contract instead of exact output.

```python
import re


def plan_task(task_description):
    name_match = re.search(r'function (\w+)\(([^)]*)\)', task_description)
    function_name = name_match.group(1)
    params = [x.strip() for x in name_match.group(2).split(',')]
    percent_match = re.search(r'(\d+)\s*percent', task_description)
    rate = int(percent_match.group(1)) / 100 if percent_match else 0.0
    return {"function_name": function_name, "params": params, "rate": rate}


def propose_fix(source, plan):
    fn = plan["function_name"]
    a, b = plan["params"]
    rate = plan["rate"]
    buggy_line = f"    return total * (1 - {rate})"
    fixed_block = f"    if {b}:\n        return total * (1 - {rate})\n    return total"
    return source.replace(buggy_line, fixed_block, 1)


def test_plan_task_extracts_function_and_rate():
    task = "Write a function cart_total(items, is_member) that gives a 10 percent discount."
    plan = plan_task(task)
    assert plan["function_name"] == "cart_total"
    assert plan["params"] == ["items", "is_member"]
    assert plan["rate"] == 0.1


def test_plan_task_defaults_rate_to_zero_without_a_percent():
    task = "Write a function total_price(items) that sums prices."
    plan = plan_task(task)
    assert plan["rate"] == 0.0


def test_propose_fix_wraps_discount_in_membership_check():
    plan = {"function_name": "cart_total", "params": ["items", "is_member"], "rate": 0.1}
    buggy = "def cart_total(items, is_member):\n    total = sum(item['price'] for item in items)\n    return total * (1 - 0.1)\n"
    fixed = propose_fix(buggy, plan)
    assert "if is_member:" in fixed
    assert "return total\n" in fixed


if __name__ == "__main__":
    test_plan_task_extracts_function_and_rate()
    test_plan_task_defaults_rate_to_zero_without_a_percent()
    test_propose_fix_wraps_discount_in_membership_check()
    print("all tests passed")

# Output:
# all tests passed

```

---

## 8. Libraries and Ecosystem

| Library | What it gives you | When to reach for it |
|---|---|---|
| LangGraph | A framework for building exactly this kind of multi-stage loop-back agent pipeline at production scale | Replacing the rule-based plan and fix stages here with real model calls |
| OpenHands | An open-source autonomous coding agent that plans edits and tests against a real sandboxed repository | Studying a production-grade version of the same plan-code-test-fix loop built here |
| SWE-agent | A research framework built specifically for agents that resolve real GitHub issues end to end | Benchmarking an autonomous engineer agent against real scored coding tasks |
| PyGithub | Turns the simulated open_pr step into a real opened pull request | Moving this pipeline from a demo into an actual repository workflow |

---

## 9. Advantages and Limitations

| Aspect | Advantage | Limitation |
|---|---|---|
| Verification | Every draft and fix is checked against a real executed test not a guess | Only as trustworthy as the test itself. A weak test lets a wrong fix through |
| Automation | One task description can produce a full plan draft fix and PR with no manual handoff | Rule-based plan and fix stages only handle the patterns they were written for |
| Safety | Simulating the final PR step means nothing reaches a real repository unreviewed | A production version needs real sandboxing before draft code ever executes for real |

---

## 10. Best Practices

- Keep every stage a small separately testable function or method plan draft test fix PR not one giant unreadable block.
- Never skip the real test run between the draft and the fix. That is the only thing separating this from an agent that just guesses twice.
- Cap the number of fix attempts. An unfixable task should return a clear failure not loop forever.
- Stop the pipeline at the first stage that cannot succeed instead of letting bad output flow downstream.
- Keep the final PR step clearly marked as simulated until a real GitHub call is wired in and reviewed.
- Log which stage ran and what it returned. Debugging a five-stage pipeline without that trail is painful.

---

## 11. Common Mistakes and How to Avoid Them

Most mistakes in a pipeline like this come from skipping a verification step somewhere not from the individual stages themselves.

| Mistake | Why it hurts | Fix |
|---|---|---|
| Skipping the initial test and going straight to a fix | Wastes a fix attempt on a draft that might already be correct | Always run the baseline test first as shown in section 3 |
| Opening a real PR before the test actually passes | Publishes an unverified change as if it were done | Gate the PR step behind a genuine passing test result never a guess |
| One monolithic function doing planning coding testing and PR writing at once | Impossible to test or debug any single stage on its own | Keep each stage separate and composable as shown in section 6 |

---

## 12. Real Company Usage

Autonomous coding agent products already run this same plan draft test fix PR loop against real repositories and real CI systems. A language model drives the plan and fix stages instead of the rule-based swaps used in this topic.

The core structure barely changes at scale. What changes is the sophistication of each individual stage plus real sandboxing and real GitHub integration around the same loop built here.

---

## 13. Hands-on Project: Build and Extend It

Build the AutonomousEngineer class from section 6 first and confirm your output matches what is shown above.

- Add a cap on fix attempts using the pattern from section 6.1 and return a clear failure once it is reached.
- Plug the diff-based PR description from section 6.2 into the full engine.run method.
- Support a second independent task description and confirm the pipeline plans drafts and fixes it correctly too.
- Add the early-stop check from section 4.2 so a bad task description never reaches the draft stage.
- Write two more tests in the style of section 7 one for the draft stage and one for the full run.
- Replace open_pr's simulated call with a real PyGithub call once you are comfortable running it against a real test repository.

![The base pipeline is extended with a retry cap then a real diff in the PR then concurrent runs of two tasks then a real GitHub call](images/build-your-own-autonomous-software-engineer-agent/1786054471587-92143240.png)

*Each extension idea builds on the one before it. Do them in order.*

---

## 14. Production Tips and Debugging

Wrap every stage call the same way in production. Log which stage ran and turn a crash into a labeled failure instead of an unhandled traceback that kills the whole pipeline.

A stage that logs its own name makes a failed run easy to diagnose. Without that label a stack trace from deep inside a fix attempt looks identical to one from the plan stage.

Keep the wrapper generic so it works for every stage. The stage itself should never need to know it is being logged or monitored.

```python
import logging

logging.basicConfig(level=logging.INFO, format="%(levelname)s stage=%(stage)s: %(message)s")


def run_stage(name, fn, *args):
    """Wrap every stage call the same way in production: log which stage
    ran, and turn a crash into a labeled failure instead of an unhandled
    traceback that kills the whole pipeline."""
    logger = logging.LoggerAdapter(logging.getLogger(__name__), {"stage": name})
    try:
        result = fn(*args)
        logger.info("ok")
        return {"stage": name, "ok": True, "result": result}
    except Exception as exc:
        logger.info("failed: %s", exc)
        return {"stage": name, "ok": False, "error": str(exc)}


def flaky_plan_stage(task_description):
    if not task_description.strip():
        raise ValueError("empty task description")
    return {"function_name": "cart_total"}


if __name__ == "__main__":
    good = run_stage("plan", flaky_plan_stage, "Write a function cart_total(items).")
    bad = run_stage("plan", flaky_plan_stage, "")
    print(good)
    print(bad)

# Output:
# INFO stage=plan: ok
# INFO stage=plan: failed: empty task description
# {'stage': 'plan', 'ok': True, 'result': {'function_name': 'cart_total'}}
# {'stage': 'plan', 'ok': False, 'error': 'empty task description'}

```

---

## 15. Performance at Scale

Each pipeline run for one task description is independent of every other run. Nothing about plan draft or test shares state across tasks.

That independence means many task descriptions can run concurrently instead of one at a time. The example below runs four small tasks through a thread pool.

```python
import re
from concurrent.futures import ThreadPoolExecutor


def plan_task(task_description):
    name_match = re.search(r'function (\w+)\(([^)]*)\)', task_description)
    function_name = name_match.group(1)
    params = [x.strip() for x in name_match.group(2).split(',')]
    return {"function_name": function_name, "params": params}


def run_one_task(task_description):
    """One full, independent pipeline run for one task. Each run only
    touches its own local variables, so many can run at once safely."""
    plan = plan_task(task_description)
    return {"task": task_description[:30], "function_name": plan["function_name"]}


if __name__ == "__main__":
    tasks = [
        "Write a function cart_total(items, is_member) that sums prices.",
        "Write a function greet(name) that returns a greeting.",
        "Write a function total_price(items) that sums item prices.",
        "Write a function is_valid(email) that checks a basic email format.",
    ]

    # Run independent tasks concurrently instead of one at a time. Each
    # task has its own plan, draft, and test cycle with no shared state.
    with ThreadPoolExecutor(max_workers=4) as pool:
        results = list(pool.map(run_one_task, tasks))

    for r in sorted(results, key=lambda x: x["function_name"]):
        print(r)

# Output:
# {'task': 'Write a function cart_total(it', 'function_name': 'cart_total'}
# {'task': 'Write a function greet(name) t', 'function_name': 'greet'}
# {'task': 'Write a function is_valid(emai', 'function_name': 'is_valid'}
# {'task': 'Write a function total_price(i', 'function_name': 'total_price'}

```

![A task queue feeds three workers each running the full pipeline independently and every worker feeds its result into a collected output](images/build-your-own-autonomous-software-engineer-agent/1786054473277-799931933.png)

*Independent runs with no shared state are what make concurrent scaling safe here.*

---

## 16. Frequently Asked Questions

Q: Is this actually autonomous or just a fixed script?

A: As written the plan and fix stages use simple inspectable rules instead of a language model so the behavior is deterministic. Swap those two functions for real model calls and the same loop becomes genuinely autonomous.

Q: Why does the first draft contain a bug on purpose?

A: A real first attempt at code is not guaranteed to be correct. Building the bug in here keeps the test-then-fix stage honest instead of it always trivially passing.

Q: Why not call the real GitHub API for the final step?

A: Simulating it keeps this project runnable by anyone with no GitHub credentials or repository setup. It still produces the exact same structured output a real PR call would send.

Q: What happens if the fix stage cannot actually fix the bug?

A: The retry cap in section 6.1 catches that case. Once attempts run out the pipeline returns a clear labeled failure instead of looping forever.

Q: Could this pipeline run against a real codebase instead of one inline test?

A: Yes. Swap the exec-based test runner for a real pytest invocation against a checked-out repository and the rest of the loop stays the same.

---

## 17. Quick Reference

Use this table as a one-line reminder of what each stage does and where it lives in this topic.

| Stage | Input | Output | Section |
|---|---|---|---|
| Plan | Task description | Function name params stated rule | Section 2 |
| Draft | Plan | First-attempt source code | Section 2 |
| Verify | Source code test code | Pass or fail result | Section 3 |
| Fix | Failing source plan | One corrected candidate | Section 3 |
| Simulated PR | Final source test result | Title summary test plan | Section 6 |

---

## 18. Self-Check: Test Your Understanding

1. Name the five stages of the pipeline built in this topic in order.

2. Explain why the draft stage is allowed to contain a bug on purpose.

3. Describe what happens if the fix stage runs out of attempts before the test passes.

4. Explain why the PR step is simulated instead of calling a real GitHub API.

5. Describe one change needed to make the plan and fix stages genuinely model-driven instead of rule-based.

---

## 19. Summary

An autonomous software engineer agent is not one new trick. It is the earlier documentation bug analysis bug fixing and pull request pieces chained into a single verified loop.

This project built that full chain end to end: a plan grounded in the task a draft that can genuinely fail a real fix verified by a real re-run and a simulated PR description ready for the final step.

Every stage stayed small and separately testable. That is what makes the whole pipeline debuggable instead of one opaque block.

The same shape scales from a rule-based demo to a production coding agent. Only the sophistication of each stage changes not the loop connecting them.

