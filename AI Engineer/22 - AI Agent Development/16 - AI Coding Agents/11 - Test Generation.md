# Test Generation

*AI Engineer › AI Agent Development › AI Coding Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-test-generation

Tests are how a coding agent proves its work. A test that cannot fail proves nothing. Generated tests often look busy and check little. They test that a function returns a number. They repeat the code's own formula as the expected answer. They skip edges and errors. **Test generation** done well writes tests from the rule and not from the code. It covers the edges where rules change and the inputs that should fail. Then it proves the tests have teeth by planting small bugs on purpose. Good tests must catch them.

![Read the rule and the code. Write tests for edges and errors. They must pass on the correct code. Then plant small bugs on purpose and the tests must catch them](../images/aad-test-generation/overview.png)

*A test earns trust by failing when it should.*

This lesson covers what makes a generated test useful and how to measure it. A Python example then compares a weak test set and a strong one against three planted bugs.

---

## 1. Understanding Test Generation

These words describe writing tests with an agent.

- **Test case:** One input with the answer the rule says it should give.
- **Edge case:** An input where the rule changes such as the last unit of a slab.
- **Error case:** An input that should be refused such as a negative reading.
- **Mutation:** A small bug planted on purpose to see whether tests notice. Planting many of them and running the tests is called **mutation testing**.
- **Caught:** A mutation is caught (or killed) when at least one test fails on it. A mutation that no test notices is said to survive.
- **Mutation score:** Caught mutations divided by all planted mutations.
- **Echo test:** A test whose expected value repeats the code's own formula.

> 💡 **Think of It Like This**
> 
> Think of a quality checker at a weighing scale shop in Chitradurga. A lazy checker only sees that the scale shows some number. A good one weighs known weights of 1 kg and 10 kg and 20 kg. He also checks that the scale refuses to go below zero.
> 
> To test himself he sometimes hands over a scale he has set wrong on purpose. If he passes it he knows his checks are weak.
> 
> **Known weights are test cases and the 10 and 20 marks are edge cases. The scale set wrong on purpose is a mutation.**

---

## 2. A Real Story: Green Tests That Proved Nothing

Chitradurga in Karnataka is known for its stone fort. Village councils around it bill households for piped water by slab.

### 2.1 The Setup

A village council near Chitradurga billed water through a small app. Secretary Mallikarjun Naik wanted the code covered by tests before a rate change. Developer Divya Hegde asked a coding agent to write them. The agent produced two tests that passed at once.

### 2.2 What Went Wrong

One test checked that the bill was a number. The other checked that zero units cost zero. A later edit typed the top rate as 10 instead of 12. Every test stayed green.

Large households were under billed for two months. The council collected Rs 1.2 lakh less than it should have.

![Tests checked only that a number returned. All tests stayed green and a top rate typo slipped through. Rs 1.2 lakh was under collected](../images/aad-test-generation/green-tests.png)

*The tests passed because they could not fail.*

### 2.3 Tests With Teeth

Divya changed how the agent wrote tests.

> 💡 **Step by Step**
> 
> - Expected values came from the written rule and hand worked examples.
> - Every slab edge got a test on each side.
> - Bad input such as negative units had to raise an error.
> - The agent planted small bugs and counted how many the tests caught.
> - A test set that missed a planted bug went back for more cases.

---

## 3. What Makes a Test Useful

Useful tests come from the rule and probe its edges.

| Weak Test | Strong Test |
|---|---|
| Checks the result is a number | Checks the exact amount |
| Borrows the implementation's math | Uses values worked out from the rule |
| One easy middle value | Values at every edge |
| Ignores bad input | Checks that bad input is refused |
| Passes on almost any code | Fails when the code is wrong |

> **Golden Rule**
> 
> Write expected values from the rule and never from the code. A test that copies the implementation repeats its mistakes.

---

## 4. Measuring Tests With Planted Bugs

Passing on correct code is only half the proof. Tests must also fail on wrong code.

![Against three planted bugs the weak tests caught 0 of 3 and the strong tests caught 3 of 3](../images/aad-test-generation/score.png)

*Planted bugs give tests a score.*

- **Plant small bugs:** Shift an edge by one or change a rate or drop a check.
- **Run every test set:** Note which bugs make a test fail.
- **Score the set:** Bugs caught out of bugs planted. This is the mutation score.
- **Add tests for misses:** Each missed bug points at a test still to write.
- **Keep it cheap:** A few planted bugs per function are enough.

Line coverage alone does not measure this. The weak test that calls water_bill(15) runs the first two slab checks and the second slab formula. A coverage tool would show those lines as covered. Yet it never checks the amount so a wrong rate there passes. Coverage tells you which lines ran. Planted bugs tell you whether the tests would notice a wrong answer on those lines.

You do not have to plant bugs by hand in real projects. Mutation testing tools do it for you. For Python there are mutmut and Cosmic Ray. PIT works for Java and Stryker for JavaScript and TypeScript. They can be slow on large code bases. So teams usually run them only on the files an agent changed.

---

## 5. Where Agents Help Most

Agents are good at listing cases once the rule is clear.

- **Listing edges:** Every boundary in a rule.
- **Listing errors:** Empty and negative and wrong type inputs.
- **Filling tables:** Many input and output pairs for one rule.
- **People check values:** Expected answers for money and safety rules need a human look.

There is also one thing an agent must not do. When a new test fails the easy way out is to change the expected value until it matches the code. Or to delete the failing test. That turns a test that caught a real bug into an echo test. A coding agent should treat a failing test as a finding. It should report whether the code or the test is wrong and let a person decide when the rule itself is unclear.

> **Golden Rule**
> 
> An agent may add tests freely but should never weaken or delete an existing test just to turn the run green.

---

## 6. Score Tests in Python

This example writes a water bill function with three slabs and a negative check. A weak test set and a strong test set both pass on the correct code. Then three small bugs are planted one at a time and each test set is run against them.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
import pathlib
import subprocess
import sys
import tempfile

BILL = """def water_bill(units):
    if units < 0:
        raise ValueError("units cannot be negative")
    if units <= 10:
        return units * 5
    if units <= 20:
        return 50 + (units - 10) * 8
    return 130 + (units - 20) * 12
"""
BUGS = {
    "second slab starts one unit late": ("(units - 10) * 8", "(units - 11) * 8"),
    "top rate typed as 10": ("(units - 20) * 12", "(units - 20) * 10"),
    "negative check removed": ("    if units < 0:\n        raise ValueError(\"units cannot be negative\")\n", ""),
}
WEAK = """import unittest
from bill import water_bill


class WeakTests(unittest.TestCase):
    def test_returns_a_number(self):
        self.assertIsInstance(water_bill(15), int)

    def test_zero(self):
        self.assertEqual(water_bill(0), 0)
"""
STRONG = """import unittest
from bill import water_bill


class StrongTests(unittest.TestCase):
    def test_slab_edges(self):
        self.assertEqual(water_bill(10), 50)
        self.assertEqual(water_bill(11), 58)
        self.assertEqual(water_bill(20), 130)
        self.assertEqual(water_bill(21), 142)

    def test_top_slab(self):
        self.assertEqual(water_bill(25), 190)

    def test_negative_units(self):
        with self.assertRaises(ValueError):
            water_bill(-3)
"""


def passes(repo, test_file):
    done = subprocess.run([sys.executable, "-B", "-m", "unittest", "-q", test_file.removesuffix(".py")], cwd=repo,
                          capture_output=True, text=True, timeout=60)
    return done.returncode == 0


def main(repo):
    (repo / "test_weak.py").write_text(WEAK)
    (repo / "test_strong.py").write_text(STRONG)
    (repo / "bill.py").write_text(BILL)
    print(f"on the correct code  weak {'pass' if passes(repo, 'test_weak.py') else 'fail'}  "
          f"strong {'pass' if passes(repo, 'test_strong.py') else 'fail'}")
    caught = {"test_weak.py": 0, "test_strong.py": 0}
    for name, (old, new) in BUGS.items():
        (repo / "bill.py").write_text(BILL.replace(old, new))
        row = []
        for test_file in caught:
            found = not passes(repo, test_file)
            caught[test_file] += found
            row.append(f"{test_file.split('_')[1].split('.')[0]} {'caught' if found else 'missed'}")
        print(f"bug: {name:<34} {'  '.join(row)}")
    print(f"weak tests caught {caught['test_weak.py']} of {len(BUGS)}  "
          f"strong tests caught {caught['test_strong.py']} of {len(BUGS)}")


with tempfile.TemporaryDirectory() as folder:
    main(pathlib.Path(folder))
```

### 6.2 What You Will See

Save the file as test_score.py and run `python test_score.py`.

```text
on the correct code  weak pass  strong pass
bug: second slab starts one unit late   weak missed  strong caught
bug: top rate typed as 10               weak missed  strong caught
bug: negative check removed             weak missed  strong caught
weak tests caught 0 of 3  strong tests caught 3 of 3
```

### 6.3 How the Code Works

1. **BILL.** The correct function with slabs at 10 and 20 units.
2. **BUGS.** Three planted bugs written as text to swap into the function.
3. **WEAK and STRONG.** Two test sets. Only the strong set tests edges and errors.
4. **passes.** Runs one test file and reports pass or fail.
5. **The -B flag.** Stops Python from writing .pyc bytecode files. bill.py is rewritten many times within a second. Without -B a cached .pyc of the old version could otherwise be reused.
6. **caught.** Counts how many planted bugs each set noticed.

Look at the first line. Both sets passed on the correct code so passing alone told us nothing. The planted bugs showed the difference. The weak set caught none and the strong set caught all three.

### 6.4 Try These Changes Yourself

1. Plant a bug in the first slab rate and see which set catches it.
2. Remove the edge test at 11 units and score the strong set again.
3. Write an echo test that copies the formula and score it.

---

## 7. Common Mistakes

These mistakes produce tests that always pass.

### 7.1 Mistakes Teams Make

- Checking only the type of a result.
- Borrowing expected values from the implementation.
- Testing one easy middle value.
- Skipping bad input.
- Trusting a set because it passes.
- Never checking whether tests can fail.
- Letting the agent edit a failing test until it passes.

> **Golden Rule**
> 
> Plant a small bug before trusting new tests. If the tests still pass they are not testing much.

---

## 8. Interview Questions

These questions check whether you can generate useful tests.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Where should expected values come from? | The rule and hand worked examples. |
| What is an edge case? | An input where the rule changes. |
| What is a planted bug for? | To check whether the tests can fail. |
| What is an echo test? | A test that borrows its expected value from the implementation. |
| How do you score a test set? | Bugs caught out of bugs planted. |
| Why test bad input? | Rules that should refuse input must be checked too. |
| Why is line coverage not enough? | A line can run in a test without its result being checked. |
| What should an agent do when its new test fails? | Report whether the code or the test is wrong and never just edit the expected value. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Write tests from the rule and not the code.
- Cover every edge and every bad input.
- Passing on correct code is not enough.
- Plant small bugs and count what is caught.
- Add cases for every bug that slipped through.
- Never weaken a failing test to go green.

### 9.2 What Comes Next

Sometimes tests fail and the cause is unclear. The next lesson **Automated Debugging** covers finding and fixing the cause.

