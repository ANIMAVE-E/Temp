# Build Your Own Test Generation Agent

*AI Engineer › Basic AI Agent Projects* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-project/build-your-own-test-generation-agent

Most developers write one happy-path test and call it done. The function works for the input they had in mind and the input that would have broken it never gets tried.

A test generation agent does not skip that step. Given nothing but a function it can build a normal case an edge case and a case designed to break it run all three for real and report exactly what happened.

This project builds a small honest version of that idea. It inspects a Python function's parameters builds three categories of input runs the function on each and reports the result.

Nothing here is simulated. Every case is a real function call and every bug found in this lesson is a real Python exception raised by real code.

![A function's source is analyzed to find its signature. Normal edge and error cases are generated from it each case is run for real and the output is real test code](images/build-your-own-test-generation-agent/1786051352013-2524045.png)

*The whole project in one loop: read a signature generate cases run them and report what actually happened.*

---

## 1. Real-World Story and the Problem It Solves

> 💡 **Real-world example**
> 
> A developer writes a function that divides a total by a count tests it once with total=8 and count=4 and gets 2.0. The test passes and the pull request ships.
> 
> Nobody tries count=0. Three weeks later an order with zero items reaches that function in production and the request crashes with an unhandled exception.
> 
> A test generation agent would have tried zero automatically because zero is exactly the kind of edge case a normal-case test never thinks to include.

This is not a rare mistake. Most functions in a real codebase are tested with exactly one input chosen because it is the first one the author thought of.

The gap is predictable. Zero empty collections and wrong types are the inputs that break code most often and they are also the inputs developers forget to try by hand.

A generator that automatically tries those three categories on every function closes that gap without asking anyone to remember to be thorough.

---

## 2. Core Concepts

The whole project rests on three categories of input applied to every parameter of a function under test.

A normal case is a typical well-behaved value the function was clearly designed to handle. It tells you almost nothing on its own but it is the baseline everything else is compared against.

An edge case is a boundary value: zero an empty list an empty string or a negative number where a positive one was expected. Bugs cluster at boundaries far more than in the middle of a valid range.

An error case is an input of the wrong type entirely like a string where a number belongs. It checks whether a function fails predictably or in a confusing hard-to-debug way.

None of this requires reading a function's body. It only requires reading its signature that Python exposes directly through the inspect module.

- Normal case: a typical input the function is clearly meant to handle.
- Edge case: a boundary value like zero an empty list or an empty string.
- Error case: a value of the wrong type checking how the function fails.
- Type inference: guessing a parameter's type from its default value or its name.
- Assertion generation: turning a recorded result into a real checkable test.
- Coverage: how many of a function's parameters and branches the generated cases actually touch.

### 2.1 The three case categories side by side

![A parameter is picked and a normal edge and error value are built for it. All three are run and their results recorded](images/build-your-own-test-generation-agent/1786051354034-389563400.png)

*Same parameter three different values one shared run-and-record step.*

### 2.2 Reading a signature without reading the body

![A function object is passed to inspect.signature that exposes its parameter names and default values. Those two pieces of information feed a type guess](images/build-your-own-test-generation-agent/1786051355627-601688501.png)

*inspect.signature is the only introspection this project needs. It never parses or executes the function's body to learn its shape.*

```python
def build_cases(param_type):
    """Return normal, edge, and error values for a single parameter type."""
    normal = {"int": 4, "str": "hello", "list": [1, 2, 3]}
    edge = {"int": 0, "str": "", "list": []}
    error = {"int": "oops", "str": 123, "list": "oops"}
    return {
        "normal": normal[param_type],
        "edge": edge[param_type],
        "error": error[param_type],
    }


if __name__ == "__main__":
    for ptype in ("int", "str", "list"):
        print(ptype, "->", build_cases(ptype))

# Output:
# int -> {'normal': 4, 'edge': 0, 'error': 'oops'}
# str -> {'normal': 'hello', 'edge': '', 'error': 123}
# list -> {'normal': [1, 2, 3], 'edge': [], 'error': 'oops'}

```

---

## 3. How It Works

### 3.1 Analyzing a function and generating cases step by step

> 💡 **Step-by-step workflow**
> 
> - Inspect the function to list its parameter names.
> - Guess a reasonable type for each parameter from a default value or its name.
> - Build a normal an edge and an error value for that type.
> - Call the function with each of the three input sets.
> - Record whether each call succeeded or raised an exception and what it returned.

![A function is read and its parameters listed. A type is guessed for each three value sets are built the function runs against every set and results are captured into a report](images/build-your-own-test-generation-agent/1786051357220-680720370.png)

*The type guess is the only uncertain step. Everything after it is a real executed call.*

### 3.2 Catching a real bug automatically

The workflow above is not theoretical. Run it against a plain division function and it finds a real bug on its very first try without anyone writing that test by hand.

The normal case dividing 8 by 4 passes without incident. The edge case dividing by zero raises ZeroDivisionError immediately.

That exception is the whole point. A generator that only ever tries normal inputs would never have discovered it.

```python
def divide(a, b):
    return a / b


def run_case(func, kwargs):
    try:
        return "ok", func(**kwargs)
    except Exception as exc:
        return "error", f"{type(exc).__name__}: {exc}"


if __name__ == "__main__":
    cases = {
        "normal": {"a": 8, "b": 4},
        "edge": {"a": 8, "b": 0},
        "error": {"a": 8, "b": "four"},
    }
    for name, kwargs in cases.items():
        status, result = run_case(divide, kwargs)
        print(f"{name}: {status} -> {result}")

# Output:
# normal: ok -> 2.0
# edge: error -> ZeroDivisionError: division by zero
# error: error -> TypeError: unsupported operand type(s) for /: 'int' and 'str'

```

---

## 4. Architecture and System Design

### 4.1 Architecture diagram

![A function under test flows through a signature inspector a type inferer a case generator a case runner and finally a report builder](images/build-your-own-test-generation-agent/1786051358882-224466211.png)

*Five small separate stages. Each one takes the previous stage's output and does exactly one job.*

### 4.2 Inferring parameter types from names and defaults

The hardest design problem in this project is not running the function it is guessing what kind of value each parameter expects in the first place.

A default value is the strongest signal available. If a parameter's default is 0.1 it is almost certainly a float and Python exposes that default directly through inspect.

When there is no default the parameter name is the only clue left. A name ending in an s or containing list or items is a reasonable signal for a collection.

```python
import inspect


def infer_type(name, default):
    """Guess a parameter's type from its default value first, then fall back to its name."""
    if default is not inspect.Parameter.empty:
        return type(default).__name__
    lname = name.lower()
    if lname.endswith("s") or "list" in lname or "items" in lname:
        return "list"
    if "name" in lname or "text" in lname:
        return "str"
    return "int"


def auto_param_types(func):
    sig = inspect.signature(func)
    return {
        name: infer_type(name, param.default)
        for name, param in sig.parameters.items()
    }


def discount_price(price, rate=0.1):
    return price - price * rate


if __name__ == "__main__":
    print(auto_param_types(discount_price))

# Output:
# {'price': 'int', 'rate': 'float'}

```

---

## 5. Examples

> 💡 **Real-world production example**
> 
> A payment service has a function that computes a discounted price from a price and a rate. It is tested once by hand with a normal price and a ten percent rate and it passes.
> 
> A generator built from this lesson would also try rate=0 rate=1.0 and a negative price none of which the original author thought to try.
> 
> One of those a negative price produces a negative discounted total a bug that would otherwise have shipped straight to production.

This pattern repeats across almost any function that does arithmetic on user-supplied numbers. Division averaging discounting and rate calculations all share the same failure shape.

The value of automatic case generation is not that it is clever. It is that it is thorough in a way manual testing rarely is because it never gets tired or skips a category.

The examples in this lesson are intentionally small so the mechanism stays visible. The same approach scales to functions with many more parameters and much more complex bodies.

---

## 6. Code Implementation

The building blocks so far inspecting a signature and guessing types come together into one class that generates and runs cases end to end.

```python
class TestCaseGenerator:
    """Builds normal, edge, and error inputs for a function from a per-parameter type label."""

    NORMAL = {"int": 4, "float": 4.0, "str": "hello", "list": [1, 2, 3]}
    EDGE = {"int": 0, "float": 0.0, "str": "", "list": []}
    ERROR = {"int": "not_a_number", "float": "not_a_number", "str": 123, "list": "not_a_list"}

    def __init__(self, func, param_types):
        self.func = func
        self.param_types = param_types  # e.g. {"a": "int", "b": "int"}

    def _build_case(self, table):
        return {name: table[ptype] for name, ptype in self.param_types.items()}

    def generate(self):
        return {
            "normal": self._build_case(self.NORMAL),
            "edge": self._build_case(self.EDGE),
            "error": self._build_case(self.ERROR),
        }


def divide(a, b):
    return a / b


if __name__ == "__main__":
    generator = TestCaseGenerator(divide, {"a": "int", "b": "int"})
    for case_name, kwargs in generator.generate().items():
        print(case_name, "inputs:", kwargs)

# Output:
# normal inputs: {'a': 4, 'b': 4}
# edge inputs: {'a': 0, 'b': 0}
# error inputs: {'a': 'not_a_number', 'b': 'not_a_number'}

```

Generating inputs is only half the job. Nothing has actually been tested until each generated case is called against the real function and the result is captured.

```python
def run_all_cases(func, cases):
    """Actually call func with each generated case and record what really happens."""
    report = {}
    for case_name, kwargs in cases.items():
        try:
            report[case_name] = ("ok", func(**kwargs))
        except Exception as exc:
            report[case_name] = ("error", f"{type(exc).__name__}: {exc}")
    return report


def divide(a, b):
    return a / b


if __name__ == "__main__":
    cases = {
        "normal": {"a": 4, "b": 4},
        "edge": {"a": 0, "b": 0},
        "error": {"a": "not_a_number", "b": "not_a_number"},
    }
    for case_name, (status, result) in run_all_cases(divide, cases).items():
        print(f"{case_name}: {status} -> {result}")

# Output:
# normal: ok -> 1.0
# edge: error -> ZeroDivisionError: division by zero
# error: error -> TypeError: unsupported operand type(s) for /: 'str' and 'str'

```

Together those two pieces found two real bugs both divisions by zero without a single test written by hand. Everything else in this project builds on that pair.

### 6.1 Going further: reading real type hints

Naming parameter types by hand or guessing from their names is a fallback. When a function already has type hints those hints are strictly more reliable and should be preferred.

```python
from typing import get_type_hints


def type_name(annotation):
    return getattr(annotation, "__name__", "int")


def types_from_hints(func, fallback="int"):
    """Read real type hints when the function has them, falling back to a plain label."""
    hints = get_type_hints(func)
    param_names = func.__code__.co_varnames[: func.__code__.co_argcount]
    return {
        name: type_name(hints[name]) if name in hints else fallback
        for name in param_names
    }


def divide(a: int, b: int) -> float:
    return a / b


def average(numbers):
    return sum(numbers) / len(numbers)


if __name__ == "__main__":
    print("divide:", types_from_hints(divide))
    print("average:", types_from_hints(average, fallback="list"))

# Output:
# divide: {'a': 'int', 'b': 'int'}
# average: {'numbers': 'list'}

```

### 6.2 Turning generated cases into real pytest functions

A printed report is useful for exploring a function but a real test suite needs actual test functions that a runner like pytest can discover and re-run.

```python
def to_pytest_source(func_name, cases):
    """Turn generated cases into real pytest test function source, as a string."""
    lines = []
    for case_name, kwargs in cases.items():
        args = ", ".join(f"{k}={v!r}" for k, v in kwargs.items())
        lines.append(f"def test_{func_name}_{case_name}():")
        lines.append(f"    {func_name}({args})")
        lines.append("")
    return "\n".join(lines)


if __name__ == "__main__":
    cases = {
        "normal": {"a": 8, "b": 4},
        "edge": {"a": 8, "b": 0},
    }
    print(to_pytest_source("divide", cases))

# Output:
# def test_divide_normal():
#     divide(a=8, b=4)
#
# def test_divide_edge():
#     divide(a=8, b=0)

```

![A TestCaseGenerator produces normal edge and error dictionaries that run_all_cases executes. A type hints upgrade and a pytest source generator both build on that same output](images/build-your-own-test-generation-agent/1786051360357-103079504.png)

*Four pieces each one small chained together into a complete pipeline.*

Every piece shown in this section is runnable on its own. Chained together they turn a bare function into a generated executable test suite in a few dozen lines.

---

## 7. Testing Your Code

The generator itself deserves real tests too not just the functions it is pointed at. The tests below check that run_case reports the right status for each of the three categories.

This is ordinary assert-based testing the same style pytest builds on. No special framework is needed to verify the core behavior.

If any of these assertions fail after a change to run_case that change broke the exact contract the rest of this lesson depends on.

```python
def divide(a, b):
    return a / b


def run_case(func, kwargs):
    try:
        return "ok", func(**kwargs)
    except Exception as exc:
        return "error", f"{type(exc).__name__}: {exc}"


def test_normal_case_returns_ok():
    status, result = run_case(divide, {"a": 8, "b": 4})
    assert status == "ok"
    assert result == 2.0


def test_edge_case_catches_zero_division():
    status, result = run_case(divide, {"a": 8, "b": 0})
    assert status == "error"
    assert "ZeroDivisionError" in result


def test_error_case_catches_type_error():
    status, result = run_case(divide, {"a": 8, "b": "four"})
    assert status == "error"
    assert "TypeError" in result


if __name__ == "__main__":
    test_normal_case_returns_ok()
    test_edge_case_catches_zero_division()
    test_error_case_catches_type_error()
    print("all tests passed")

# Output:
# all tests passed

```

---

## 8. Libraries and Ecosystem

| Library | What it gives you | When to reach for it |
|---|---|---|
| pytest | A real test runner with fixtures parametrization and clear failure reporting | Turning the generated cases from this lesson into an actual re-runnable test suite |
| hypothesis | Property-based testing that generates hundreds of varied inputs per run automatically | Going far beyond three fixed categories once the basic idea makes sense |
| unittest | Python's built-in test framework with assertion helpers and test discovery | Environments that avoid third-party dependencies but still want structured tests |
| coverage.py | Measures exactly which lines and branches your test cases actually exercised | Checking whether the generated normal edge and error cases really cover a function |

---

## 9. Advantages and Limitations

| Aspect | Advantage | Limitation |
|---|---|---|
| Speed | Generates and runs three real test cases in milliseconds with no manual writing | Fixed hard-coded values per type instead of the huge variety a human might try |
| Coverage | Automatically tries zero empty collections and wrong types every single time | Only as good as the type inference; a wrong guess produces a meaningless test |
| Bug finding | Found real ZeroDivisionError bugs in this lesson without any test written by hand | Cannot know what a correct result should be only whether a call raised or returned |
| Simplicity | The entire mechanism fits in a few small readable functions | Does not replace hand-written tests for business logic that has real expected values |

---

## 10. Best Practices

- Always run the generated cases and record the real result never assume what a case will do without executing it.
- Treat an unexpected exception on the edge case as a signal worth investigating not just a box to check off.
- Prefer real type hints over name-based guessing whenever the function under test already has them.
- Keep the three categories distinct. A normal case dressed up as an edge case does not test the boundary.
- Add negative numbers as their own case for numeric parameters since positive-only testing misses a whole class of bugs.
- Feed the generator functions you did not write yourself since blind spots in your own assumptions do not show up in your own tests.

---

## 11. Common Mistakes and How to Avoid Them

Most mistakes with this kind of tool come from trusting the generated cases too much or too little rather than from the mechanism itself.

| Mistake | Why it hurts | Fix |
|---|---|---|
| Only ever testing the normal case | Bugs at zero empty inputs and wrong types never get caught before production | Always generate and run the edge and error cases too as shown in section 6 |
| Guessing input types purely from the parameter name | A parameter named data could be almost anything leading to a wrong guess | Prefer real type hints when the function has them falling back to the heuristic only when it does not |
| Treating every exception as a failure | Some functions are supposed to raise on bad input and that is correct behavior | Compare the exception against what the function is documented or expected to do |

---

## 12. Real Company Usage

GitHub Copilot CodiumAI and similar tools generate exactly these three categories of test when asked to write tests for a function usually backed by a language model instead of a fixed type table.

The underlying goal is the same one built in this lesson: stop relying on a developer to remember to try zero an empty list or the wrong type by hand.

---

## 13. Hands-on Project: Build and Extend It

Build the TestCaseGenerator and run_all_cases from section 6 first and confirm your output matches what is shown there before extending anything.

- Read real type hints with inspect.signature or typing.get_type_hints when a function has them falling back to the name-based heuristic only when it does not.
- Add a negative-number case for int and float parameters since negative values often break assumptions positive-only testing misses.
- Add a very-large-number case to catch overflow or performance problems a small normal value would never trigger.
- Turn the generated cases into real pytest test functions using the to_pytest_source approach from section 6.2 and save them to a file.
- Run the generator against a function you wrote yourself last week and see whether the edge case finds a bug you did not know about.
- Add a fourth category a None case for parameters that a caller might reasonably forget to pass.

![Starting from your own function the generator is built then extended with real type hints negative cases and export to a pytest file](images/build-your-own-test-generation-agent/1786051362047-978150469.png)

*Each extension is small and independent. Add them one at a time and re-run the tests after each one.*

---

## 14. Production Tips and Debugging

A printed exception message is enough while exploring a function interactively but it throws away information that matters when something fails in a larger pipeline.

Keeping the full traceback alongside the short message makes it possible to see exactly which line inside the function under test actually raised not just what it raised.

This matters most when the generator is pointed at unfamiliar code since the short message alone will not tell you whether the failure came from the function itself or from something it calls.

```python
import traceback


def run_case_verbose(func, kwargs):
    """Debug helper: on failure, keep the full traceback instead of just the exception message."""
    try:
        return "ok", func(**kwargs), None
    except Exception:
        return "error", None, traceback.format_exc()


def divide(a, b):
    return a / b


if __name__ == "__main__":
    status, result, trace = run_case_verbose(divide, {"a": 8, "b": 0})
    print("status:", status)
    if trace:
        print("last line of traceback:", trace.strip().splitlines()[-1])

# Output:
# status: error
# last line of traceback: ZeroDivisionError: division by zero

```

---

## 15. Performance at Scale

Running three cases against one function is instant. Running them against every function in a large codebase thousands of times over is where performance starts to matter.

The generator itself is cheap. Building three dictionaries and making three function calls per target function scales linearly and the real cost per call typically stays well under a millisecond.

```python
import time


def divide(a, b):
    return a / b


def run_case(func, kwargs):
    try:
        return "ok", func(**kwargs)
    except Exception as exc:
        return "error", f"{type(exc).__name__}: {exc}"


def time_generation(func, cases_list):
    """Time running the same function against many generated case sets, to see the real per-call cost."""
    start = time.perf_counter()
    for kwargs in cases_list:
        run_case(func, kwargs)
    elapsed = time.perf_counter() - start
    return elapsed, elapsed / len(cases_list)


if __name__ == "__main__":
    cases_list = [{"a": i, "b": i % 5} for i in range(1, 2001)]
    total, per_call = time_generation(divide, cases_list)
    print(f"ran {len(cases_list)} cases")
    print(f"per-call time under 1ms: {per_call < 0.001}")

# Output:
# ran 2000 cases
# per-call time under 1ms: True

```

![Many functions in a codebase go through batch signature inspection cached type inference a single pass running all cases and per-call timing](images/build-your-own-test-generation-agent/1786051363509-349019495.png)

*Caching the inferred type per function instead of re-guessing it on every run is the single biggest win at scale.*

---

## 16. Frequently Asked Questions

Q: Is a crash on the edge case always a bug?

A: Not always. If dividing by zero should reasonably raise an error that might be correct behavior. The generator's job is to surface the case a human or a stricter rule still decides whether it is a real bug.

Q: Why only three categories?

A: Three is a practical minimum that catches most careless bugs. Tools like hypothesis go much further generating hundreds of varied inputs instead of one fixed value per category.

Q: Does this work on functions with default arguments?

A: The version built in this lesson overrides every parameter with a generated value. A more complete generator would also test calling the function with its defaults left in place.

Q: What happens if the type guess is wrong?

A: The generated case still runs but it may raise for the wrong reason or not test the boundary that actually matters. That is exactly why real type hints from section 6.1 are preferred whenever they exist.

Q: Can this replace hand-written tests entirely?

A: No. It is very good at catching careless bugs like division by zero but it has no idea what a correct result should be for business logic so hand-written assertions on expected values are still needed.

---

## 17. Quick Reference

A short reference for the three categories and the function that runs them useful when wiring this into a larger project.

| Concept | What it does |
|---|---|
| Normal case | A typical well-behaved input the function is meant to handle |
| Edge case | A boundary value like zero an empty list or an empty string |
| Error case | A value of the wrong type checking how the function fails |
| run_case(func kwargs) | Calls func for real and returns a status of ok or error plus the result |
| to_pytest_source(name cases) | Turns generated cases into real saved pytest test function source |

---

## 18. Self-Check: Test Your Understanding

1. Explain in your own words why an edge case finds bugs that a normal case usually cannot.

2. Write out what run_case would return for a function that always returns None for all three categories.

3. Describe one situation where a caught exception is the correct intended behavior rather than a bug.

4. Explain why a default value is a stronger type signal than a parameter's name.

5. List one category this lesson's generator does not cover and explain what kind of bug it would miss.

---

## 19. Summary

A test generation agent inspects a function's signature builds normal edge and error inputs runs the function on each and records what actually happens.

This project built that loop by hand and it found real bugs all divisions by zero without a single test written manually for the target functions.

Type hints when present remove the guesswork from input generation entirely and turning the results into real pytest source closes the loop from exploration to a saved re-runnable test suite.

Production tools like Copilot and CodiumAI add smarter type inference and far more input variety but the mechanism underneath them is exactly what was built here.

