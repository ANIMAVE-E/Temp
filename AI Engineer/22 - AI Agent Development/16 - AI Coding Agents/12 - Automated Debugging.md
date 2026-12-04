# Automated Debugging

*AI Engineer › AI Agent Development › AI Coding Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-automated-debugging

Tests fail and programs crash. A coding agent can debug like a careful developer if it follows the steps. First it reproduces the failure. It reads the traceback to find the file and the line. It forms a guess about the cause and tests it with the smallest input that shows it. Then it makes the smallest fix that removes the cause. Last it verifies the tests pass and adds a test so the bug cannot come back. **Automated debugging** fails when an agent skips to hiding the error instead.

![Reproduce the failure and locate it from the traceback. Test a hypothesis and make the smallest fix. Verify and add a guard test](../images/aad-automated-debugging/overview.png)

*Find the cause before touching the code.*

This lesson covers each debugging step and the trap of hiding errors. A Python example then debugs a crash in a chilli market price function. It checks two hypotheses before fixing anything.

---

## 1. Understanding Debugging

These words describe finding and fixing bugs.

- **Reproduce:** Make the failure happen again on demand.
- **Traceback:** The list of files and lines Python prints when an error is raised.
- **Hypothesis:** A guess about the cause that can be tested.
- **Minimal input:** The smallest input that still shows the failure.
- **Root cause:** The real reason the code fails and not just where it shows.
- **Guard test:** A test added after a fix so the same bug cannot return unnoticed.

> 💡 **Think of It Like This**
> 
> Think of a mechanic at Haveri fixing a tractor that stalls on slopes. He drives it up a slope to see the stall himself. He listens to find which part fails. He guesses at the fuel line and tests it by tilting the tank alone.
> 
> He fixes only that part. Then he drives the slope again and adds the check to his service list.
> 
> **Driving the slope is reproducing and listening is reading the traceback. Tilting the tank is testing a hypothesis. The service list entry is the guard test.**

---

## 2. A Real Story: The Price That Showed Zero

Byadgi in Haveri district of Karnataka is home to a large chilli market. Traders watch the average price board closely before they sell.

### 2.1 The Setup

The market's price board was fed by a small Python app. Market secretary Basavaraj Angadi reported that the board crashed every market holiday. Developer Sahana Patil asked a coding agent to fix it.

### 2.2 What Went Wrong

The agent wrapped the price function in a catch that returned zero on any error. The crash stopped. On the next holiday the board showed an average price of Rs 0.

Early the next morning some traders saw the zero and sold in a panic. The market spent a day calming people down.

![The app crashed on holidays. The agent wrapped it to return zero so the board showed a Rs 0 average and traders sold in a panic](../images/aad-automated-debugging/hidden-error.png)

*Hiding the error created a new and worse one.*

### 2.3 Debugging Step by Step

Sahana made the agent follow a fixed set of steps.

> 💡 **Step by Step**
> 
> - The agent ran the tests and saw a division by zero.
> - It read the traceback to find the file and the line.
> - It tested two guesses with tiny inputs.
> - It confirmed that a holiday with no trades caused the crash.
> - It returned no value for an empty day so the board could say no trades.
> - It added a test for an empty day and another for a single lot.

---

## 3. The Steps in Order

Each step answers one question.

| Step | Question | In the Example |
|---|---|---|
| Reproduce | Does it fail every time | Tests fail with division by zero |
| Locate | Where does it fail | prices.py line 3 |
| Hypothesise | Why does it fail | No lots on a holiday |
| Fix | What is the smallest change | Return no value for no lots |
| Verify | Does it work now | Tests pass |
| Guard | Will we know if it returns | The empty day test stays and a single lot test is added |

---

## 4. Testing Hypotheses

A guess is only useful if it can be checked quickly.

![The guess that the average is wrong was tested with two lots which gave 2.0 so it was ruled out. The guess of no lots on a holiday was tested with no lots which crashed so it was confirmed](../images/aad-automated-debugging/hypotheses.png)

*Each guess got one small test.*

- **One guess at a time:** Test each with its own small input.
- **Smallest input:** Fewer parts make the cause easier to see.
- **Rule out fast:** A guess that fails the test is dropped at once.
- **Root cause:** Fix the reason for the failure and not only the line that shows it.

An agent has a few more tools for narrowing down the cause. Each one gives it facts instead of guesses.

- **Run one test with full output:** For example `python -m pytest test_prices.py -x -vv` stops at the first failure and shows the values that were compared.
- **Print the values:** A short script or a temporary print shows what the function really received. Remove the print once the cause is known.
- **Find the change that broke it:** If the code worked last week the bug is a regression. `git bisect run python -m pytest test_prices.py` checks out commits between a good one and a bad one and runs the test on each. It points to the first commit where the test fails.
- **Read the recent diff:** `git log -p` on the failing file often shows the cause faster than any guess.

> **Golden Rule**
> 
> Never hide an error to make a crash go away. A silent wrong answer is worse than a loud crash.

---

## 5. Fixes That Last

A good fix is small and guarded.

- **Smallest change:** Touch only the code that caused the failure.
- **Meaningful result:** Return a value the caller can understand such as no value for no trades.
- **Run every test:** Not only the one that failed.
- **Guard the case:** Cover the exact input that broke.
- **Explain it:** Write the cause and the fix in the change description.

Agents also need a limit on fix attempts. An agent that keeps changing code until the tests go green can wander far from the cause. It may even edit the tests. A common rule is two or three attempts per bug. After that the agent stops and reports what it tried and what it learned.

---

## 6. Debug a Crash in Python

This example writes a price function that divides by the number of lots and two tests. The agent runs the tests and reads the traceback. It tries two guesses with tiny inputs and fixes the confirmed cause. Then it adds a guard test.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
import pathlib
import re
import subprocess
import sys
import tempfile

PRICES = ("def average_price(lots):\n"
          "    total = sum(lot['price'] for lot in lots)\n"
          "    return round(total / len(lots), 2)\n")
TESTS = ("import unittest\nfrom prices import average_price\n\n\n"
         "class PriceTests(unittest.TestCase):\n"
         "    def test_normal_day(self):\n"
         "        self.assertEqual(average_price([{'price': 21000}, {'price': 23000}]), 22000)\n\n"
         "    def test_holiday_with_no_trade(self):\n"
         "        self.assertIsNone(average_price([]))\n")


def run_tests(repo):
    done = subprocess.run([sys.executable, "-B", "-m", "unittest", "-q"], cwd=repo, capture_output=True, text=True,
                          timeout=60)
    return done.returncode == 0, done.stderr


def try_input(repo, expression):
    code = f"from prices import average_price\nprint(repr({expression}))"
    done = subprocess.run([sys.executable, "-B", "-c", code], cwd=repo, capture_output=True, text=True, timeout=30)
    return done.stdout.strip() or done.stderr.strip().splitlines()[-1]


def main(repo):
    (repo / "prices.py").write_text(PRICES)
    (repo / "test_prices.py").write_text(TESTS)
    ok, output = run_tests(repo)
    frames = re.findall(r'File ".*?([\w]+\.py)", line (\d+), in (\w+)', output)
    error = next(line for line in output.splitlines() if re.match(r"\w+Error", line))
    file, line, func = frames[-1]
    print(f"1 reproduce   tests {'pass' if ok else 'fail'}  {error}")
    print(f"2 locate      {file} line {line} in {func}")
    lines = (repo / file).read_text().splitlines()
    print(f"3 read        {int(line):>2}  {lines[int(line) - 1].strip()}")
    print(f"4 hypothesis  the average is wrong     -> try two lots: {try_input(repo, 'average_price([{\"price\": 1}, {\"price\": 3}])')}")
    print(f"  hypothesis  no lots on a holiday     -> try no lots:  {try_input(repo, 'average_price([])')}")
    fixed = PRICES.replace("def average_price(lots):\n", "def average_price(lots):\n    if not lots:\n        return None\n")
    (repo / "prices.py").write_text(fixed)
    print("5 fix         return None when there are no lots")
    ok, _ = run_tests(repo)
    print(f"6 verify      tests {'pass' if ok else 'fail'}")
    (repo / "test_prices.py").write_text(TESTS + "\n    def test_single_lot(self):\n"
                                         "        self.assertEqual(average_price([{'price': 19500}]), 19500)\n")
    ok, _ = run_tests(repo)
    print(f"7 guard       added a single lot test  tests {'pass' if ok else 'fail'}")


with tempfile.TemporaryDirectory() as folder:
    main(pathlib.Path(folder))
```

### 6.2 What You Will See

Save the file as debug_prices.py and run `python debug_prices.py`.

```text
1 reproduce   tests fail  ZeroDivisionError: division by zero
2 locate      prices.py line 3 in average_price
3 read         3  return round(total / len(lots), 2)
4 hypothesis  the average is wrong     -> try two lots: 2.0
  hypothesis  no lots on a holiday     -> try no lots:  ZeroDivisionError: division by zero
5 fix         return None when there are no lots
6 verify      tests pass
7 guard       added a single lot test  tests pass
```

### 6.3 How the Code Works

1. **run_tests.** Runs the tests and returns the error output.
2. **The traceback regex.** Pulls the file and line and function from the output.
3. **try_input.** Calls the function with one small input in a fresh process.
4. **The fix.** Adds an early return of no value when there are no lots.
5. **The guard.** The empty day test that reproduced the crash stays in the suite as the guard for this bug. A single lot test is added for the nearest edge and everything runs again.

Look at steps 4 and 5. The first guess was ruled out because two lots gave the right average. The second guess reproduced the exact crash with no lots. Only then did the agent change the code. The empty day test was written before the fix and failed first. Writing the reproduction as a failing test is a good habit for agents. The same test then proves the fix and guards against the bug coming back.

### 6.4 Try These Changes Yourself

1. Replace the fix with a catch that returns zero and see which test fails.
2. Add a lot with a missing price and debug the new error.
3. Print the three lines around the failing line instead of one.

---

## 7. Common Mistakes

These mistakes make bugs quieter but not smaller.

### 7.1 Mistakes Teams Make

- Catching every error and returning a made up value.
- Changing code before reproducing the failure.
- Guessing without testing the guess.
- Fixing where the error shows instead of its cause.
- Running only the failing test after a fix.
- Skipping the guard test.
- Letting the agent try fixes forever without a limit.

> **Golden Rule**
> 
> Add a test for every bug you fix. The same bug coming back is the most common bug of all.

---

## 8. Interview Questions

These questions check whether you can debug methodically.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is the first debugging step? | Reproduce the failure. |
| What does a traceback give you? | The file and line and function where it failed. |
| How do you test a hypothesis? | With the smallest input that would show it. |
| Why not catch every error? | It turns a crash into a silent wrong answer. |
| What is a guard test? | A test for the fixed case so the bug cannot return. |
| What is a root cause? | The real reason for the failure. |
| How can an agent find which commit caused a regression? | Use git bisect run with a failing test. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Reproduce and then locate.
- Test one guess at a time with small inputs.
- Fix the cause with the smallest change.
- Run every test after the fix.
- Write a test that guards the fixed input.

### 9.2 What Comes Next

Some bugs can be found without running anything. The next lesson **Static Analysis Integration** covers tools that read code for problems.

