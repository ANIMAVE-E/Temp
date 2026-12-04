# Build Your Own Bug Fixing Agent

*AI Engineer › Basic AI Agent Projects* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-project/build-your-own-bug-fixing-agent

A code suggestion that has never run is not a fix. It is a guess wearing the outfit of one.

It might work. It might also be exactly as broken as the original bug in a new shape.

The real difference between a suggestion and a fix is verification. A fix is not done until it beats the actual failing test.

This project builds an agent for that exact job. It takes a failing function and a failing test. It proposes a candidate fix. Then it re-runs the same test for real before calling anything done.

![A failing function and test are confirmed to fail a candidate fix is applied the same test is re-run and a verified working fix comes out](images/build-your-own-bug-fixing-agent/1786053319991-92679296.png)

*What this project builds: propose a fix then actually prove it works.*

---

## 1. Real-World Story and the Problem It Solves

> 💡 **Real-world example**
> 
> An engineer asks an assistant to fix a failing is_even function. The assistant returns a rewrite that looks plausible. It also sounds confident.
> 
> Nobody actually runs the rewrite. It turns out to be wrong in a subtler way than the original bug. A teammate hits the mistake later in production.
> 
> A bug fixing agent that re-runs the failing test before it claims success would catch this in under a second. The fix simply does not pass.

This happens more than teams like to admit. A fix that reads well is not the same thing as a fix that works.

Every fix makes a testable claim. It claims the function will now do the right thing on the case that used to fail.

The only way to check that claim is to run the test again for real. Anything short of that is trust without evidence.

---

## 2. Core Concepts

A bug fixing agent needs three things to start. It needs the buggy function source. It needs a test that currently fails against it.

The first step is never generating a fix. It is confirming that the bug is real. Running the original test first proves the failure genuinely exists.

A candidate fix is one possible corrected version of the function. A production agent generates these with a language model. This project uses small rule-based edits so every step stays inspectable.

Verification means re-running the exact same test against a candidate. Nothing counts as fixed until that specific run passes.

The loop stops the moment a candidate passes. If every candidate fails the agent reports the bug as unfixed instead of guessing.

- Candidate fix generation: producing one or more possible corrected versions of the buggy function.
- Patch application: loading a candidate into a fresh isolated namespace before it gets tested.
- Test re-run verification: running the exact same failing test again against the candidate.
- Rollback on failure: discarding a candidate that fails and returning to the last known-good source.
- Minimal diff: preferring the smallest edit that makes the test pass over a full rewrite.
- Regression check: confirming a fix does not break other tests that were already passing.

### 2.1 Confirming the baseline failure

![Buggy source is loaded into a fresh namespace the failing test is run and the result is either a confirmed baseline failure or nothing to fix](images/build-your-own-bug-fixing-agent/1786053322177-295600537.png)

*Step one is proving the failure is real not assuming it.*

### 2.2 Generating and verifying candidate fixes

![Candidate fixes are generated each one is tested in turn a failure moves to the next candidate and a pass gets accepted as the verified fix](images/build-your-own-bug-fixing-agent/1786053324073-737844572.png)

*The loop only accepts a candidate once it genuinely passes.*

```python
def run(source, test_src):
    ns = {}
    exec(source, ns)
    exec(test_src, ns)


buggy = '''
def add_discount(price, pct):
    return price - pct
'''

fixed = '''
def add_discount(price, pct):
    return price - price * pct
'''

test_src = "assert add_discount(100, 0.2) == 80.0"

if __name__ == "__main__":
    # Step 1: confirm the baseline failure is real before touching anything.
    try:
        run(buggy, test_src)
        print("baseline: unexpectedly passed")
    except AssertionError:
        print("baseline: failed as expected")

    # Step 2: apply one candidate fix and re-run the exact same test.
    try:
        run(fixed, test_src)
        print("candidate: test passed, fix verified")
    except AssertionError:
        print("candidate: still failing")

# Output:
# baseline: failed as expected
# candidate: test passed, fix verified

```

---

## 3. How It Works

### 3.1 Proposing and applying a fix step by step

> 💡 **Step-by-step workflow**
> 
> - Run the original function against the failing test. Confirm the baseline failure is real.
> - Generate one candidate fix.
> - Load the candidate into a fresh namespace.
> - Run the exact same test against it.
> - If it passes stop and return the verified fix. If not try the next candidate.

![A buggy line is identified one candidate edit is proposed and applied to a copy of the source the failing test is re-run and a failure loops back while a pass returns the verified candidate](images/build-your-own-bug-fixing-agent/1786053325956-720779814.png)

*Each candidate gets one real shot against the actual test.*

### 3.2 Verifying the fix by re-running the test

Proposing a fix is the easy part. Verifying it is what actually matters.

Verification means loading the candidate source fresh. Then it runs the identical test statement against it. Not a similar test. The same one.

A single passing test is not always enough proof. Section four covers what happens when a fix passes one test but quietly breaks another.

```python
def run_tests(source, tests):
    ns = {}
    exec(source, ns)
    results = []
    for name, test_src in tests:
        try:
            exec(test_src, ns)
            results.append((name, True))
        except AssertionError:
            results.append((name, False))
    return results


buggy_clamp = '''
def clamp(x, lo, hi):
    if x < lo:
        return lo
    if x > hi:
        return lo
    return x
'''

fixed_clamp = '''
def clamp(x, lo, hi):
    if x < lo:
        return lo
    if x > hi:
        return hi
    return x
'''

tests = [
    ("below_range", "assert clamp(-5, 0, 10) == 0"),
    ("above_range", "assert clamp(15, 0, 10) == 10"),
    ("in_range", "assert clamp(5, 0, 10) == 5"),
]

if __name__ == "__main__":
    print("baseline:")
    for name, passed in run_tests(buggy_clamp, tests):
        print(f"  {name}: {'pass' if passed else 'fail'}")

    print("after candidate fix:")
    for name, passed in run_tests(fixed_clamp, tests):
        print(f"  {name}: {'pass' if passed else 'fail'}")

# Output:
# baseline:
#   below_range: pass
#   above_range: fail
#   in_range: pass
# after candidate fix:
#   below_range: pass
#   above_range: pass
#   in_range: pass

```

---

## 4. Architecture and System Design

### 4.1 Architecture diagram

![A failing function and test flow through a fix generator a patch applier a test runner and a regression suite with a failure at either stage rolling back to the generator and a full pass reaching a verified fix ready to ship](images/build-your-own-bug-fixing-agent/1786053328041-436471155.png)

*A fix only ships after it survives both the target test and the regression suite.*

### 4.2 Rolling back a fix that breaks other tests

A candidate can pass the one test it was aimed at and still make things worse. Fixing a zero-division bug can silently change correct behavior somewhere else.

This is why a real system needs a regression suite. Every candidate should run against more than just the failing test it targets.

If a candidate breaks something that used to pass the agent should roll back to the last known-good source. A partial fix is not a shippable fix.

```python
def run_suite(source, tests):
    ns = {}
    exec(source, ns)
    failures = []
    for name, test_src in tests:
        try:
            exec(test_src, ns)
        except Exception:
            failures.append(name)
    return failures


original = '''
def normalize(x, total):
    return x / total
'''

# A candidate meant to fix the zero-division case, but it accidentally
# breaks a second test that was already passing.
candidate = '''
def normalize(x, total):
    if total == 0:
        return 0
    return x // total
'''

tests = [
    ("handles_zero_total", "assert normalize(5, 0) == 0"),
    ("basic_ratio", "assert normalize(1, 4) == 0.25"),
]

if __name__ == "__main__":
    original_failures = run_suite(original, tests)
    print("original failures:", original_failures)

    candidate_failures = run_suite(candidate, tests)
    print("candidate failures:", candidate_failures)

    if not candidate_failures:
        print("decision: keep candidate")
    else:
        print("decision: rolled back to original, candidate broke:", candidate_failures)

# Output:
# original failures: ['handles_zero_total']
# candidate failures: ['basic_ratio']
# decision: rolled back to original, candidate broke: ['basic_ratio']

```

---

## 5. Examples

> 💡 **Real-world production example**
> 
> A CI pipeline flags a failing test on every pull request. An agent watching the pipeline pulls the failing function and the failing test straight from that run.
> 
> It generates a few candidate fixes. It runs each one against the exact test CI reported as failing inside an isolated sandbox.
> 
> Only a candidate that genuinely passes gets opened as a pull request for a human to review. Nothing unverified ever reaches a reviewer.

This pattern shows up across every serious AI coding tool today. The model proposes. The system verifies.

The verification step is what turns a plausible suggestion into something a team can trust. Skipping it turns the tool into a much fancier guesser.

The gap between a demo and a production tool is almost always this loop not the quality of the first guess.

---

## 6. Code Implementation

The core of this project is a single class. It owns the whole propose-then-verify loop.

```python
import traceback


class BugFixAgent:
    """Takes a buggy function's source and a failing test, tries candidate
    fixes one at a time, and only accepts one once it genuinely passes the
    exact same test, re-run for real against the candidate source."""

    def __init__(self, source, test_code):
        self.source = source
        self.test_code = test_code

    def run_test(self, source):
        namespace = {}
        try:
            exec(source, namespace)
            exec(self.test_code, namespace)
            return True, None
        except AssertionError as e:
            return False, f"AssertionError: {e}"
        except Exception:
            return False, traceback.format_exc().strip().splitlines()[-1]

    def propose_candidates(self):
        swaps = [("== 1", "== 0"), ("== 0", "== 1"), (">", ">="), ("<", "<="), ("+", "-")]
        candidates = []
        for old, new in swaps:
            if old in self.source:
                candidates.append(self.source.replace(old, new, 1))
        return candidates

    def fix(self):
        baseline_passed, _ = self.run_test(self.source)
        if baseline_passed:
            return {"status": "already_passing", "fixed_source": self.source}

        for i, candidate in enumerate(self.propose_candidates(), start=1):
            passed, error = self.run_test(candidate)
            if passed:
                return {"status": "fixed", "attempts": i, "fixed_source": candidate}
        return {"status": "unfixed", "attempts": len(self.propose_candidates()), "fixed_source": None}


if __name__ == "__main__":
    buggy_source = '''
def can_vote(age):
    return age > 18
'''
    test_code = "assert can_vote(18) == True"

    agent = BugFixAgent(buggy_source, test_code)
    outcome = agent.fix()
    print("status:", outcome["status"])
    print("attempts:", outcome["attempts"])
    print("fixed source:", outcome["fixed_source"].strip())

    # Prove the fix actually works with one more real run.
    final_passed, _ = agent.run_test(outcome["fixed_source"])
    print("final check passed:", final_passed)

# Output:
# status: fixed
# attempts: 1
# fixed source: def can_vote(age):
#     return age >= 18
# final check passed: True

```

can_vote(18) should return True at the boundary. The buggy version used a strict greater-than check instead of greater-than-or-equal.

The agent confirms the baseline failure first. Then it tries a candidate swap and re-runs the same test against that candidate.

One real run proves the fix. That run is the whole proof. Nothing else counts.

![A buggy source and failing test feed into BugFixAgent. It uses propose_candidates and run_test together to produce an outcome of fixed already passing or unfixed](images/build-your-own-bug-fixing-agent/1786053330281-363316481.png)

*The agent is small: one class two methods one honest outcome.*

Not every bug fits a simple operator swap. The agent needs to say so honestly when nothing it tries works.

```python
import traceback


class BugFixAgent:
    def __init__(self, source, test_code):
        self.source = source
        self.test_code = test_code

    def run_test(self, source):
        namespace = {}
        try:
            exec(source, namespace)
            exec(self.test_code, namespace)
            return True, None
        except AssertionError as e:
            return False, f"AssertionError: {e}"
        except Exception:
            return False, traceback.format_exc().strip().splitlines()[-1]

    def propose_candidates(self):
        swaps = [("== 1", "== 0"), ("== 0", "== 1"), (">", ">="), ("<", "<="), ("+", "-")]
        candidates = []
        for old, new in swaps:
            if old in self.source:
                candidates.append(self.source.replace(old, new, 1))
        return candidates

    def fix(self):
        baseline_passed, _ = self.run_test(self.source)
        if baseline_passed:
            return {"status": "already_passing", "fixed_source": self.source}

        for i, candidate in enumerate(self.propose_candidates(), start=1):
            passed, error = self.run_test(candidate)
            if passed:
                return {"status": "fixed", "attempts": i, "fixed_source": candidate}
        return {"status": "unfixed", "attempts": len(self.propose_candidates()), "fixed_source": None}


if __name__ == "__main__":
    # This bug cannot be fixed by a simple operator swap, so the agent
    # should honestly report "unfixed" instead of returning something wrong.
    buggy_source = '''
def format_name(first, last):
    return last + first
'''
    test_code = "assert format_name('Ada', 'Lovelace') == 'Ada Lovelace'"

    agent = BugFixAgent(buggy_source, test_code)
    outcome = agent.fix()
    print("status:", outcome["status"])
    print("attempts:", outcome["attempts"])
    print("fixed source:", outcome["fixed_source"])

# Output:
# status: unfixed
# attempts: 1
# fixed source: None

```

None of the available swaps touch a string concatenation order bug like this one. The agent reports unfixed instead of returning something wrong.

### 6.1 Going further: verifying against multiple test cases at once

A single passing test is a weak guarantee. A stronger version of this agent checks a candidate against every test case it has not just one.

```python
class MultiTestBugFixAgent:
    """Like BugFixAgent, but only accepts a candidate once it passes every
    test in the list, not just one. This stops a fix from quietly breaking
    a second case while it fixes the first."""

    def __init__(self, source, tests):
        self.source = source
        self.tests = tests  # list of (name, test_code)

    def run_all_tests(self, source):
        namespace = {}
        exec(source, namespace)
        results = {}
        for name, test_code in self.tests:
            try:
                exec(test_code, namespace)
                results[name] = True
            except Exception:
                results[name] = False
        return results

    def propose_candidates(self):
        swaps = [(">", ">="), ("<", "<="), ("==", "!=")]
        candidates = []
        for old, new in swaps:
            if old in self.source:
                candidates.append(self.source.replace(old, new, 1))
        return candidates

    def fix(self):
        baseline = self.run_all_tests(self.source)
        if all(baseline.values()):
            return {"status": "already_passing", "fixed_source": self.source}

        for i, candidate in enumerate(self.propose_candidates(), start=1):
            results = self.run_all_tests(candidate)
            if all(results.values()):
                return {"status": "fixed", "attempts": i, "fixed_source": candidate}
        return {"status": "unfixed", "fixed_source": None}


if __name__ == "__main__":
    buggy_source = '''
def is_teen(age):
    return age > 13 and age < 20
'''
    tests = [
        ("boundary_13", "assert is_teen(13) == True"),
        ("boundary_19", "assert is_teen(19) == True"),
        ("boundary_20", "assert is_teen(20) == False"),
    ]

    agent = MultiTestBugFixAgent(buggy_source, tests)
    baseline_results = agent.run_all_tests(buggy_source)
    print("baseline:", baseline_results)

    outcome = agent.fix()
    print("status:", outcome["status"])
    print("attempts:", outcome["attempts"])
    print("fixed source:", outcome["fixed_source"].strip())

# Output:
# baseline: {'boundary_13': False, 'boundary_19': True, 'boundary_20': True}
# status: fixed
# attempts: 1
# fixed source: def is_teen(age):
#     return age >= 13 and age < 20

```

### 6.2 Writing the verified fix back to a file

A verified fix sitting only in memory is not useful yet. The last step writes it to disk as an actual patch a human can review.

```python
import difflib
import os
import tempfile


def write_verified_fix(original_source, fixed_source, target_path):
    """Writes a verified fix to disk and returns a unified diff so a human
    reviewer can see exactly what changed, before it lands anywhere real."""
    diff = difflib.unified_diff(
        original_source.splitlines(keepends=True),
        fixed_source.splitlines(keepends=True),
        fromfile="before.py",
        tofile="after.py",
    )
    diff_text = "".join(diff)
    with open(target_path, "w") as f:
        f.write(fixed_source)
    return diff_text


if __name__ == "__main__":
    original_source = "def can_vote(age):\n    return age > 18\n"
    fixed_source = "def can_vote(age):\n    return age >= 18\n"

    target = os.path.join(tempfile.gettempdir(), "can_vote_fixed.py")
    diff_text = write_verified_fix(original_source, fixed_source, target)
    print(diff_text, end="")

    with open(target) as f:
        written_back = f.read()
    print("file matches fixed source:", written_back == fixed_source)

# Output:
# --- before.py
# +++ after.py
# @@ -1,2 +1,2 @@
#  def can_vote(age):
# -    return age > 18
# +    return age >= 18
# file matches fixed source: True

```

---

## 7. Testing Your Code

The BugFixAgent class from section six is itself testable. Real assert-based tests confirm every path in its logic.

One test confirms the baseline check reports a genuine failure. Another confirms a fixable bug actually gets fixed.

A third test confirms an already-passing function short-circuits. A fourth confirms an unfixable bug is reported honestly instead of guessed at.

```python
import traceback


class BugFixAgent:
    def __init__(self, source, test_code):
        self.source = source
        self.test_code = test_code

    def run_test(self, source):
        namespace = {}
        try:
            exec(source, namespace)
            exec(self.test_code, namespace)
            return True, None
        except AssertionError as e:
            return False, f"AssertionError: {e}"
        except Exception:
            return False, traceback.format_exc().strip().splitlines()[-1]

    def propose_candidates(self):
        swaps = [("== 1", "== 0"), ("== 0", "== 1"), (">", ">="), ("<", "<="), ("+", "-")]
        candidates = []
        for old, new in swaps:
            if old in self.source:
                candidates.append(self.source.replace(old, new, 1))
        return candidates

    def fix(self):
        baseline_passed, _ = self.run_test(self.source)
        if baseline_passed:
            return {"status": "already_passing", "fixed_source": self.source}

        for i, candidate in enumerate(self.propose_candidates(), start=1):
            passed, error = self.run_test(candidate)
            if passed:
                return {"status": "fixed", "attempts": i, "fixed_source": candidate}
        return {"status": "unfixed", "attempts": len(self.propose_candidates()), "fixed_source": None}


def test_baseline_confirms_real_failure():
    agent = BugFixAgent("def is_even(n):\n    return n % 2 == 1\n", "assert is_even(4) == True")
    passed, _ = agent.run_test(agent.source)
    assert passed is False


def test_fix_finds_a_passing_candidate():
    agent = BugFixAgent("def is_even(n):\n    return n % 2 == 1\n", "assert is_even(4) == True")
    outcome = agent.fix()
    assert outcome["status"] == "fixed"
    passed, _ = agent.run_test(outcome["fixed_source"])
    assert passed is True


def test_already_passing_short_circuits():
    agent = BugFixAgent("def is_even(n):\n    return n % 2 == 0\n", "assert is_even(4) == True")
    outcome = agent.fix()
    assert outcome["status"] == "already_passing"


def test_unfixable_bug_reports_unfixed():
    agent = BugFixAgent(
        "def format_name(first, last):\n    return last + first\n",
        "assert format_name('Ada', 'Lovelace') == 'Ada Lovelace'",
    )
    outcome = agent.fix()
    assert outcome["status"] == "unfixed"
    assert outcome["fixed_source"] is None


if __name__ == "__main__":
    test_baseline_confirms_real_failure()
    test_fix_finds_a_passing_candidate()
    test_already_passing_short_circuits()
    test_unfixable_bug_reports_unfixed()
    print("All tests passed!")

# Output:
# All tests passed!

```

---

## 8. Libraries and Ecosystem

| Library | What it gives you | When to reach for it |
|---|---|---|
| pytest | A real test runner with fixtures and readable failure output | Replacing the small exec-based harness here with something production-shaped |
| unittest | A test framework already built into the Python standard library | Avoiding a new dependency for a small internal tool |
| ast | Parses a function into a syntax tree for structural edits | Moving past plain string swaps into real code transformations |
| GitHub Copilot Autofix | A production example of this exact propose-then-verify loop | Seeing how the pattern looks at real scale |

---

## 9. Advantages and Limitations

| Aspect | What it gets right | Where it still falls short |
|---|---|---|
| Verification | Never reports a fix that has not actually passed the test | Only as strong as the tests it has access to |
| Candidate generation | Rule-based swaps are fast and fully inspectable | Cannot fix bugs that need a real logic rewrite |
| Safety | A regression check catches fixes that break other tests | Still runs candidate code so sandboxing matters |
| Speed | Small candidates verify in milliseconds | A large candidate set can still take real time to check one by one |

---

## 10. Best Practices

- Confirm the baseline failure before doing anything else. A function that already passes has nothing to fix.
- Run every candidate in a fresh isolated namespace. Leftover state from a previous run can hide a real failure.
- Never report a fix as done without one final re-run of the exact same test.
- Check a candidate against the full regression suite not just the one test it targets.
- Cap how many candidates the agent will try. An unfixable bug should end in an honest report not an infinite loop.
- Sandbox candidate execution with a timeout. A bad candidate should never be able to hang the agent.

---

## 11. Common Mistakes and How to Avoid Them

Most failures in a bug fixing agent come from skipping verification somewhere. They rarely come from a bad candidate generator.

| Mistake | Why it hurts | Fix |
|---|---|---|
| Returning a candidate without running the test against it | The fix might still be wrong and now looks trustworthy | Always re-run the exact test before reporting success |
| Skipping the baseline check | Wastes candidates fixing a function that was never broken | Run the original test first and stop early if it already passes |
| Testing a candidate in a namespace shared with a previous one | Leftover state can mask a real failure | Use a fresh namespace for every single run |

---

## 12. Real Company Usage

AI coding assistants that claim to auto-fix a failing CI test use this same propose-then-verify loop. A language model generates the candidates instead of rule-based swaps.

Automated program repair is a real research field built on this idea. A fix only counts once it is executed and shown to pass never before.

---

## 13. Hands-on Project: Build and Extend It

Build the BugFixAgent class from section six first. Confirm your output matches what is shown above before extending it.

- Add more candidate swap patterns for common one-line bugs.
- Support multiple test cases per function using the approach from section 6.1.
- Run each candidate in a subprocess with a timeout so a bad candidate cannot hang the agent.
- Write every verified fix to disk as a real patch file using the approach from section 6.2.
- Add a regression suite check before accepting any candidate.
- Feed a root cause hint from a bug analysis agent into the candidate generator.

![A baseline agent grows into verifying against multiple tests running candidates in a subprocess verifying candidates in parallel and writing the verified fix to a file](images/build-your-own-bug-fixing-agent/1786053332349-366430811.png)

*Every arrow here is a real extension you can build on top of section six.*

---

## 14. Production Tips and Debugging

Running untrusted candidate code with exec is fine for a demo. It is not fine for real user input.

A production agent should run every candidate in an isolated subprocess. It should also enforce a hard timeout on every run.

Log every candidate that gets tried along with its result. When a bug turns out to be unfixable that log is what tells a human where the agent already looked.

```python
import subprocess
import sys
import tempfile


def run_candidate_in_subprocess(source, test_code, timeout=2):
    """Runs a candidate fix in a separate process with a hard timeout, so a
    bad candidate that hangs or crashes cannot take down the agent itself."""
    script = source + "\n" + test_code + "\nprint('PASSED')\n"
    with tempfile.NamedTemporaryFile(mode="w", suffix=".py", delete=False) as f:
        f.write(script)
        path = f.name

    try:
        result = subprocess.run(
            [sys.executable, path], capture_output=True, text=True, timeout=timeout
        )
        passed = result.returncode == 0 and "PASSED" in result.stdout
        return {"passed": passed, "stderr": result.stderr.strip()}
    except subprocess.TimeoutExpired:
        return {"passed": False, "stderr": f"timed out after {timeout}s"}


if __name__ == "__main__":
    good_source = "def is_even(n):\n    return n % 2 == 0\n"
    hanging_source = "def is_even(n):\n    while True:\n        pass\n"
    test_code = "assert is_even(4) == True"

    print("good candidate:", run_candidate_in_subprocess(good_source, test_code))
    print("hanging candidate:", run_candidate_in_subprocess(hanging_source, test_code, timeout=1))

# Output:
# good candidate: {'passed': True, 'stderr': ''}
# hanging candidate: {'passed': False, 'stderr': 'timed out after 1s'}

```

---

## 15. Performance at Scale

Checking candidates one at a time is fine for a single bug. It stops scaling once an agent is triaging hundreds of failing tests at once.

Running candidate verification in parallel cuts wall time without changing the actual guarantee. A fix still only counts once its specific test genuinely passes.

```python
from concurrent.futures import ThreadPoolExecutor


def run_test(source, test_code):
    namespace = {}
    try:
        exec(source, namespace)
        exec(test_code, namespace)
        return True
    except Exception:
        return False


def verify_candidates_in_parallel(candidates, test_code, max_workers=4):
    """Runs every candidate's test concurrently instead of one at a time, so
    checking a large candidate set does not scale linearly with wall time."""
    with ThreadPoolExecutor(max_workers=max_workers) as pool:
        futures = {pool.submit(run_test, c, test_code): c for c in candidates}
        for future in futures:
            if future.result():
                return futures[future]
    return None


if __name__ == "__main__":
    test_code = "assert is_even(4) == True"
    candidates = [
        "def is_even(n):\n    return n % 2 == 1\n",
        "def is_even(n):\n    return n % 3 == 0\n",
        "def is_even(n):\n    return n % 2 == 0\n",
    ]

    winner = verify_candidates_in_parallel(candidates, test_code)
    print("winning candidate found:", winner is not None)
    print(winner.strip())

# Output:
# winning candidate found: True
# def is_even(n):
#     return n % 2 == 0

```

![Many candidate fixes are queued three workers run tests on them at the same time and the first verified pass wins and is returned](images/build-your-own-bug-fixing-agent/1786053335241-410966446.png)

*Parallel checking is faster. The pass-or-fail guarantee stays identical.*

---

## 16. Frequently Asked Questions

Why use simple text swaps instead of calling a language model?

A model is what a production version would use to generate smarter candidates. The swaps here keep every candidate inspectable and the whole example runnable without an external API.

What happens if none of the candidates pass?

The agent reports the fix as unfixed instead of guessing. That is an honest signal the bug needs a human or a smarter candidate generator.

Is running untrusted code with exec safe?

Not for arbitrary untrusted input. Production systems sandbox each candidate in a subprocess with a timeout. Section 14 shows that pattern.

Why check a candidate against more than one test?

A candidate can pass the one test it targets and still break something else. Checking the full regression suite catches that before it ships.

Can this agent fix any bug?

No. It can only fix bugs that match one of its candidate patterns. Real production agents pair a language model with the same verify-before-accept discipline shown here.

---

## 17. Quick Reference

The table below is a quick reference for the whole propose-then-verify loop.

| Step | What happens |
|---|---|
| Baseline check | Run the original test against the original source and confirm it genuinely fails |
| Candidate generation | Produce one or more possible corrected versions of the function |
| Verification | Re-run the exact same test against a candidate in a fresh namespace |
| Regression check | Run the full test suite to confirm the candidate breaks nothing else |
| Accept or rollback | Keep the first candidate that passes everything or roll back and report unfixed |

---

## 18. Self-Check: Test Your Understanding

1. Why does the agent run the original test before trying any fix?

2. What does it mean for a candidate fix to be verified?

3. What should the agent do if a candidate passes its target test but fails a different one?

4. Why does the agent cap the number of candidates it will try?

5. What should happen if none of the candidates ever pass?

---

## 19. Summary

A bug fixing agent is not a fix generator. It is a fix generator paired with real verification.

The loop is always the same. Confirm the failure. Try a candidate. Re-run the real test. Only call it fixed once that test genuinely passes.

This project built that whole loop end to end. Every step in it actually ran. Nothing was assumed.

The same discipline scales from a single function to an entire CI pipeline. Propose verify and only then trust.

