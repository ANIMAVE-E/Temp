# Build Your Own Documentation Agent

*AI Engineer › Basic AI Agent Projects* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-project/build-your-own-documentation-agent

Most generated documentation is a paraphrase of the function name. A function called process_payment gets a docstring that says it processes a payment that tells you nothing you did not already know.

Real documentation has to come from the code itself not from the name someone chose for it. What parameters does it actually take what does it actually return what exceptions can it actually raise.

This project builds an agent that reads Python source with inspect and ast pulls out those real facts and turns them into a docstring grounded in what the function does not what its name suggests.

The same fact extraction that generates a fresh docstring can also check an old one that means the agent is really two tools built on one shared foundation.

![A function's source code is read two ways its signature via inspect and its body via ast both feed a set of real facts and an accurate docstring is generated from those facts](images/build-your-own-documentation-agent/1786052013767-884589482.png)

*The agent's core mechanism: read the signature and the body extract real facts generate a grounded docstring.*

---

## 1. Real-World Story and the Problem It Solves

> 💡 **Real-world example**
> 
> A payment function starts out raising ValueError for a negative amount. Someone adds a new check six months later that also raises InsufficientFundsError but nobody updates the docstring.
> 
> A new engineer reads the old docstring assumes ValueError is the only failure case and writes a try block that only catches that one exception. The new error type crashes their code in production.
> 
> A documentation agent that reads the real source every time this happens catches the mismatch immediately since it never trusts the old docstring only the code.

Most teams do not notice documentation drift until it costs them time. A docstring that used to be accurate quietly goes stale as the function around it changes and nobody re-reads it until something breaks.

The fix is not asking developers to remember to update comments. People are bad at that under deadline pressure and a mandatory checklist item just gets skipped when a release is due.

A better fix is a tool that reads the actual code every single time and either writes the docstring itself or flags the parts that no longer match. That is what this project builds.

---

## 2. Core Concepts

A documentation agent for code has one job: turn real facts extracted from source into text a human can trust.

Python gives two complementary tools for extracting those facts. The inspect module reads a live function object and hands back its signature its defaults and even its source text.

The ast module goes further and reads the body of a function as a structured tree so the agent can see every parameter used every value returned and every exception raised.

Neither tool alone is enough. inspect tells you what a function looks like from the outside ast tells you what it actually does on the inside.

Combining both gives a docstring that describes the real contract of a function not a paraphrase of its name.

- Docstring: the short block of text attached to a function or class that explains what it does meant to be read by the next engineer not just by a linter.
- Signature analysis: reading a function's parameter names default values and type hints straight from the live function object with inspect.
- Parameter and return inference: figuring out what a function actually accepts and returns by walking its body with ast instead of guessing from its name.
- Drift detection: catching the moment an existing docstring stops matching the code it describes.
- README generation: rolling many individual grounded docstrings up into one readable document for a whole module or package.
- Staying in sync with code: re-running fact extraction on every change instead of writing documentation once and trusting it forever.

### 2.1 Reading a function's signature

![A function object is read with inspect.signature to produce parameter names and defaults that then feed into inferred or annotated types](images/build-your-own-documentation-agent/1786052017002-627213894.png)

*Signature analysis is the outer layer: names defaults and types before ever looking at the body.*

### 2.2 Keeping generated docs in sync with the code

![When source changes fact extraction re-runs the existing docstring and the freshly extracted facts are compared and the docs stay in sync](images/build-your-own-documentation-agent/1786052018683-925306759.png)

*Sync is not a one-time step. It is a comparison that reruns every time the source changes.*

```python
import inspect


def describe_signature(func):
    """Build a minimal signature line for a function using inspect,
    the same starting point a documentation agent begins from."""
    sig = inspect.signature(func)
    parts = []
    for name, param in sig.parameters.items():
        if param.default is inspect.Parameter.empty:
            parts.append(name)
        else:
            parts.append(f"{name}={param.default!r}")
    return f"{func.__name__}({', '.join(parts)})"


def apply_discount(price, is_member=False):
    if price < 0:
        raise ValueError("price cannot be negative")
    return price * 0.9 if is_member else price


if __name__ == "__main__":
    print(describe_signature(apply_discount))

# Output:
# apply_discount(price, is_member=False)

```

---

## 3. How It Works

### 3.1 Analyzing a function and generating docs step by step

> 💡 **Step-by-step workflow**
> 
> - Parse the function source into an AST using Python's built-in ast module.
> - Walk the tree to collect its parameters every return expression and every raised exception.
> - Draft a docstring from those facts alone never from the function name.
> - Double check that every claim in the draft is backed by something the walk actually found.

![Function source is parsed with ast the tree is walked for parameters returns and raises a docstring is drafted from those facts verified against them and produced as a grounded docstring](images/build-your-own-documentation-agent/1786052020253-553991766.png)

*Generation always ends with a verification step so the draft can never say more than the facts support.*

### 3.2 Detecting when a docstring no longer matches the code

Detecting drift starts with the same fact extraction used for generation just pointed at a function that already has a docstring.

The agent pulls the real parameter names from the source and compares them against whatever the docstring claims to document.

Anything the code has that the docstring is missing gets flagged as undocumented and anything the docstring mentions that the code no longer has gets flagged as stale.

```python
import ast
import re


def real_params(source):
    """Extract the real parameter names from a function's source using ast."""
    tree = ast.parse(source)
    func = tree.body[0]
    return [a.arg for a in func.args.args]


def documented_params(docstring):
    """Pull out parameter names mentioned in an Args: block."""
    match = re.search(r"Args:\n(.*?)(\n\n|\Z)", docstring, re.S)
    if not match:
        return []
    return re.findall(r"^\s*(\w+)\s*:", match.group(1), re.M)


def find_param_drift(source, docstring):
    """Compare the real parameter list against what the docstring documents."""
    real = real_params(source)
    documented = documented_params(docstring)
    missing = [p for p in real if p not in documented]
    extra = [p for p in documented if p not in real]
    return {"missing": missing, "extra": extra}


if __name__ == "__main__":
    source = '''
def transfer(sender, receiver, amount, fee=0):
    if amount <= 0:
        raise ValueError("amount must be positive")
    sender["balance"] -= amount + fee
    receiver["balance"] += amount
    return sender["balance"]
'''
    docstring = """Transfers money between two accounts.

Args:
    sender: the account losing money
    receiver: the account gaining money
"""
    drift = find_param_drift(source, docstring)
    print(drift)

# Output:
# {'missing': ['amount', 'fee'], 'extra': []}

```

---

## 4. Architecture and System Design

### 4.1 Architecture diagram

![A file walker feeds a whole codebase into an AST parser that feeds a fact extractor that powers both a docstring generator and a drift checker both producing docs or a README](images/build-your-own-documentation-agent/1786052023252-509554969.png)

*One extraction pipeline two consumers: generation and drift checking both read the same facts.*

### 4.2 Handling functions with no type hints

Plenty of real code has no type hints at all especially in older codebases the agent is likely to be pointed at first.

Without an annotation the agent still has a signal to use: a parameter's default value. A default of False is almost certainly a boolean a default of 0 is almost certainly a number.

This is a guess not a fact so the generated docstring should mark it as inferred rather than presenting it with the same confidence as a real type hint.

```python
import inspect


def infer_param_types(func):
    """Fall back to guessing a parameter's likely type from its default
    value when no type hint is present, since not every function is annotated."""
    sig = inspect.signature(func)
    guesses = {}
    for name, param in sig.parameters.items():
        if param.annotation is not inspect.Parameter.empty:
            guesses[name] = param.annotation.__name__ if hasattr(param.annotation, "__name__") else str(param.annotation)
        elif param.default is not inspect.Parameter.empty and param.default is not None:
            guesses[name] = type(param.default).__name__
        else:
            guesses[name] = "unknown"
    return guesses


def retry(operation, attempts=3, delay=1.5, verbose=False):
    pass


if __name__ == "__main__":
    print(infer_param_types(retry))

# Output:
# {'operation': 'unknown', 'attempts': 'int', 'delay': 'float', 'verbose': 'bool'}

```

---

## 5. Examples

> 💡 **Real-world production example**
> 
> A data platform team had a function called load_batch that read files from a warehouse and its docstring said it raises IOError on a missing file. A refactor later switched the file reader to a library that raises FileNotFoundError instead.
> 
> IOError is a parent class of FileNotFoundError in Python so old code that caught IOError still worked and nobody noticed the docstring was now technically imprecise about the exact exception type.
> 
> A documentation agent that re-parses the function after every change would have caught the more specific exception type immediately and updated the docstring instead of leaving a vague half-true description in place.

The mismatch here is subtle. The old docstring was not exactly false IOError really is a valid ancestor of FileNotFoundError but it also was not precise anymore.

A human reviewer skimming a docstring rarely double-checks whether it still uses the most specific term the code actually raises.

An agent grounded in the AST does not have that blind spot. It always reports the exact exception class the code raises not the closest ancestor a human happened to remember.

---

## 6. Code Implementation

The two pieces below are the core of the agent: a generator that writes a fresh docstring from a function's real signature and body and a checker that compares an existing docstring against that same ground truth.

```python
import ast
import inspect


class DocGenerator:
    """Builds a grounded docstring for a function by combining its real
    signature (via inspect) with facts pulled from its body (via ast)."""

    def __init__(self, func):
        self.func = func
        self.source = inspect.getsource(func)
        self.tree = ast.parse(self.source.strip())
        self.node = self.tree.body[0]

    def _params(self):
        sig = inspect.signature(self.func)
        parts = []
        for name, param in sig.parameters.items():
            if param.default is inspect.Parameter.empty:
                parts.append(name)
            else:
                parts.append(f"{name}={param.default!r}")
        return parts

    def _raises(self):
        found = set()
        for n in ast.walk(self.node):
            if isinstance(n, ast.Raise) and isinstance(n.exc, ast.Call) and isinstance(n.exc.func, ast.Name):
                found.add(n.exc.func.id)
        return sorted(found)

    def _returns(self):
        found = []
        for n in ast.walk(self.node):
            if isinstance(n, ast.Return) and n.value is not None:
                found.append(ast.unparse(n.value))
        return found

    def generate(self):
        lines = [f"{self.func.__name__}({', '.join(self._params())})"]
        if self._raises():
            lines.append(f"Raises: {', '.join(self._raises())}")
        if self._returns():
            lines.append(f"Returns one of: {', '.join(self._returns())}")
        return "\n".join(lines)


def withdraw(account, amount):
    if amount <= 0:
        raise ValueError("amount must be positive")
    account["balance"] -= amount
    return account["balance"]


if __name__ == "__main__":
    doc = DocGenerator(withdraw)
    print(doc.generate())

# Output:
# withdraw(account, amount)
# Raises: ValueError
# Returns one of: account['balance']

```

DocGenerator pulls parameters from inspect and raises and returns from ast then combines both into one grounded docstring string.

The checker below works the other direction: it starts from a docstring someone already wrote and asks whether the real signature still backs it up.

```python
import inspect
import re


def signature_params(func):
    """Get the real parameter names straight from the live function object."""
    return list(inspect.signature(func).parameters.keys())


def docstring_params(docstring):
    """Pull parameter names out of a simple ':param name:' style docstring."""
    return re.findall(r":param (\w+):", docstring)


def check_signature_drift(func, docstring):
    """Report any parameter the function has that the docstring never
    mentions, and any parameter the docstring mentions that no longer exists."""
    real = signature_params(func)
    documented = docstring_params(docstring)
    return {
        "undocumented": [p for p in real if p not in documented],
        "stale": [p for p in documented if p not in real],
    }


def send_email(to, subject, body, cc=None):
    pass


if __name__ == "__main__":
    old_docstring = """Sends an email.

    :param to: recipient address
    :param subject: subject line
    :param bcc: hidden recipient address
    """
    result = check_signature_drift(send_email, old_docstring)
    print(result)

# Output:
# {'undocumented': ['body', 'cc'], 'stale': ['bcc']}

```

undocumented lists real parameters the docstring never mentions and stale lists parameters the docstring still describes that no longer exist.

### 6.1 Going further: documenting classes and their methods

A single function is the simplest case. Real code lives inside classes so the agent needs to walk every method on a class the same way.

```python
import ast
import inspect


def generate_class_doc(cls):
    """Walk every method defined directly on a class and generate one
    grounded docstring line per method, using the same fact-extraction
    approach as a single function."""
    lines = [f"class {cls.__name__}:"]
    for name, member in inspect.getmembers(cls, predicate=inspect.isfunction):
        if member.__qualname__.split(".")[0] != cls.__name__:
            continue
        source = inspect.getsource(member)
        node = ast.parse(source.strip()).body[0]
        params = [a.arg for a in node.args.args if a.arg != "self"]
        raises = sorted({n.exc.func.id for n in ast.walk(node)
                          if isinstance(n, ast.Raise) and isinstance(n.exc, ast.Call)
                          and isinstance(n.exc.func, ast.Name)})
        line = f"  {name}({', '.join(params)})"
        if raises:
            line += f" raises {', '.join(raises)}"
        lines.append(line)
    return "\n".join(lines)


class Account:
    def __init__(self, balance):
        self.balance = balance

    def withdraw(self, amount):
        if amount > self.balance:
            raise ValueError("insufficient funds")
        self.balance -= amount
        return self.balance

    def deposit(self, amount):
        self.balance += amount
        return self.balance


if __name__ == "__main__":
    print(generate_class_doc(Account))

# Output:
# class Account:
#   __init__(balance)
#   deposit(amount)
#   withdraw(amount) raises ValueError

```

inspect.getmembers finds every method defined directly on the class and the same per-function extraction runs once per method.

### 6.2 Generating a README section from multiple functions

The last piece rolls several individual functions up into one markdown section that is closer to what a real README needs than one docstring at a time.

```python
import ast
import inspect


def build_readme_section(functions):
    """Group a list of functions by whether they can fail, and render a
    short markdown README section grounded in what each one actually raises."""
    lines = ["## Functions", ""]
    for func in functions:
        source = inspect.getsource(func)
        node = ast.parse(source.strip()).body[0]
        params = [a.arg for a in node.args.args]
        raises = sorted({n.exc.func.id for n in ast.walk(node)
                          if isinstance(n, ast.Raise) and isinstance(n.exc, ast.Call)
                          and isinstance(n.exc.func, ast.Name)})
        lines.append(f"### `{func.__name__}({', '.join(params)})`")
        if raises:
            lines.append(f"Can raise: {', '.join(raises)}")
        else:
            lines.append("Cannot raise (no raise statements found)")
        lines.append("")
    return "\n".join(lines)


def divide(a, b):
    if b == 0:
        raise ZeroDivisionError("cannot divide by zero")
    return a / b


def add(a, b):
    return a + b


if __name__ == "__main__":
    print(build_readme_section([divide, add]))

# Output:
# ## Functions
#
# ### `divide(a, b)`
# Can raise: ZeroDivisionError
#
# ### `add(a, b)`
# Cannot raise (no raise statements found)

```

Each function gets its own heading and an accurate note about whether it can fail grounded in the same raise-detection logic used everywhere else in this project.

![A function or class goes into DocGenerator that extracts params raises and returns in parallel all three feeding one generated docstring](images/build-your-own-documentation-agent/1786052025481-650723179.png)

*Every code block in this section is a variation on the same extract-then-generate shape.*

---

## 7. Testing Your Code

Testing a documentation agent does not require mocking a language model or comparing fuzzy text. The extraction logic is deterministic so plain asserts are enough.

Each test below picks a small function with a known shape runs it through the same analyze step used elsewhere in this project and checks the exact facts that come back.

Real bugs in this kind of tool show up as wrong extraction not wrong wording so testing the extraction step directly catches the failures that matter.

```python
import ast
import inspect


def analyze(func):
    """Same fact-extraction helper used throughout this project, kept small
    here so the tests below are fully self-contained and runnable on their own."""
    source = inspect.getsource(func)
    node = ast.parse(source.strip()).body[0]
    params = [a.arg for a in node.args.args]
    raises = sorted({n.exc.func.id for n in ast.walk(node)
                      if isinstance(n, ast.Raise) and isinstance(n.exc, ast.Call)
                      and isinstance(n.exc.func, ast.Name)})
    return {"params": params, "raises": raises}


def safe_divide(a, b):
    if b == 0:
        raise ZeroDivisionError("cannot divide by zero")
    return a / b


def greet(name):
    return f"hello {name}"


def test_detects_params():
    info = analyze(safe_divide)
    assert info["params"] == ["a", "b"]


def test_detects_raises():
    info = analyze(safe_divide)
    assert info["raises"] == ["ZeroDivisionError"]


def test_no_raises_is_empty_list():
    info = analyze(greet)
    assert info["raises"] == []


def test_params_on_simple_function():
    info = analyze(greet)
    assert info["params"] == ["name"]


if __name__ == "__main__":
    test_detects_params()
    test_detects_raises()
    test_no_raises_is_empty_list()
    test_params_on_simple_function()
    print("all tests passed")

# Output:
# all tests passed

```

---

## 8. Libraries and Ecosystem

| Library | What it gives you | When to reach for it |
|---|---|---|
| ast (standard library) | Parses Python source into a walkable syntax tree with zero external dependencies | Any tool that needs to read code structurally instead of as plain text |
| inspect (standard library) | Reads live function and class objects: signatures defaults and source text | Getting the outer shape of a function before looking at its body |
| Sphinx | Turns docstrings already in a codebase into a full searchable documentation website | Publishing docs once the docstrings themselves are grounded and trustworthy |
| pdoc | A lighter alternative to Sphinx that generates API docs straight from docstrings with almost no configuration | Small to mid-size projects that want good docs without a heavy build setup |

---

## 9. Advantages and Limitations

| Advantages | Limitations |
|---|---|
| Docstrings are grounded in what the code actually does not what its name suggests | Cannot infer a name's intent only what the body literally raises returns and takes as input |
| Drift is caught automatically the moment code and docs disagree | A function with no docstring at all still needs a first version written by a human |
| Works the same way across an entire codebase with no per-file setup | Dynamically generated functions and code without accessible source cannot be analyzed |
| Cheap to run in CI on every pull request no model calls required | Cannot explain why a function exists or judge whether its design is good only what it does |

---

## 10. Best Practices

- Extract facts from the AST never from string-matching the source text since text matching breaks on formatting changes that mean nothing semantically.
- Treat an existing docstring as a claim to verify not a source of truth. The code is always the source of truth.
- Mark inferred information like a type guessed from a default value differently from information read directly off a type hint.
- Keep generated docstrings short and specific. A vague generated sentence is worse than no docstring since it looks trustworthy but says nothing.
- Re-run the drift check in CI on every pull request so a mismatch gets caught the same day it is introduced.
- Fail loudly and specifically when source is not available instead of silently skipping a function and leaving a gap nobody notices.

---

## 11. Common Mistakes and How to Avoid Them

The mistakes below are the same handful of shortcuts that show up in almost every first attempt at a tool like this.

| Mistake | Why it hurts | Fix |
|---|---|---|
| Generating a docstring from the function name alone | Produces a paraphrase with no real information easy to write and useless to read | Always parse the body and ground the docstring in real parameters returns and raises |
| Trusting an existing docstring instead of checking it | Stale claims get copied forward and mislead every future reader | Compare it against freshly extracted facts every time the same way section 6 does |
| Ignoring exceptions raised deeper in a function it calls | Misses real failure modes the caller actually needs to know about | Walk the call graph not just the immediate function body for a complete picture |

---

## 12. Real Company Usage

Code review tools that auto-flag missing or stale docstrings on a pull request are doing exactly this kind of AST comparison under the hood usually as one more automated check alongside linting and tests.

Internal documentation generators at larger engineering organizations run this same extract-then-generate pattern across an entire codebase on a schedule instead of relying on every engineer to remember to update comments by hand.

---

## 13. Hands-on Project: Build and Extend It

Build the DocGenerator and the drift checker from section 6 first and confirm your output matches what is shown above before extending either one.

- Extend DocGenerator to also detect loops and conditionals in a function body and mention them in the generated docstring.
- Add support for nested functions not just top-level ones so an inner helper gets documented too.
- Run the drift checker across a real open source repository and count how many existing docstrings actually disagree with the code.
- Generate a full README section for every function in a file grouped by whether they can raise an exception.
- Add a confidence label to inferred type guesses so a reader can tell an inferred type from an annotated one at a glance.
- Wire the drift checker into a pre-commit hook so a stale docstring blocks a commit instead of shipping to review.

![A working doc generator is extended in three directions at once class support loop and branch detection and full README generation all converging into one extended agent](images/build-your-own-documentation-agent/1786052027210-513747770.png)

*Each extension reuses the same fact-extraction core built earlier in this project.*

---

## 14. Production Tips and Debugging

Not every function has accessible source. Built-ins and functions defined in a live REPL session both fail when you call inspect.getsource on them.

A production version of this agent needs to catch those failures with a specific useful message instead of crashing the whole run partway through a codebase.

The same defensive pattern applies to ast.parse. A source file with a syntax error or one written for a newer Python version should be skipped and logged not allowed to take down the entire scan.

```python
import ast
import inspect


def analyze_safe(func):
    """Attempt to analyze a function's source, and fail with a clear,
    specific reason instead of crashing when the source is not available
    (built-ins, or functions defined in a live REPL session)."""
    try:
        source = inspect.getsource(func)
    except (OSError, TypeError) as exc:
        return {"ok": False, "reason": str(exc)}
    try:
        node = ast.parse(source.strip()).body[0]
    except SyntaxError as exc:
        return {"ok": False, "reason": f"could not parse source: {exc}"}
    if not isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
        return {"ok": False, "reason": "source is not a function definition"}
    params = [a.arg for a in node.args.args]
    return {"ok": True, "params": params}


def named_example(x, y):
    return x + y


if __name__ == "__main__":
    print(analyze_safe(len))              # built-in, no Python source available
    print(analyze_safe(named_example))    # a normal function, source is available

# Output:
# {'ok': False, 'reason': 'module, class, method, function, traceback, frame, or code object was expected, got builtin_function_or_method'}
# {'ok': True, 'params': ['x', 'y']}

```

---

## 15. Performance at Scale

Running fact extraction on a single function is instant. Running it across a codebase with thousands of functions is where the design has to change.

Parsing every file with ast instead of importing it is what makes that scale safely: importing runs arbitrary module-level code while parsing only reads the text.

```python
import ast
import tempfile
from pathlib import Path


def scan_directory_for_docstring_coverage(root):
    """Walk every .py file under root, parse each with ast, and report what
    fraction of top-level functions have a docstring at all. Parsing with ast
    instead of importing every module keeps this safe and fast at scale."""
    total = 0
    documented = 0
    for path in Path(root).rglob("*.py"):
        try:
            tree = ast.parse(path.read_text())
        except SyntaxError:
            continue
        for node in ast.walk(tree):
            if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
                total += 1
                if ast.get_docstring(node):
                    documented += 1
    return {"total": total, "documented": documented}


if __name__ == "__main__":
    # Build a tiny throwaway package to scan, so the example is self-contained.
    with tempfile.TemporaryDirectory() as tmp:
        Path(tmp, "a.py").write_text('def f():\n    """has a docstring"""\n    pass\n')
        Path(tmp, "b.py").write_text("def g():\n    pass\n")
        result = scan_directory_for_docstring_coverage(tmp)
        print(result)

# Output:
# {'total': 2, 'documented': 1}

```

![A whole repository is walked file by file parsed with ast instead of importing cached and rolled up into a coverage report](images/build-your-own-documentation-agent/1786052029146-764390576.png)

*Parsing beats importing at scale: it never runs a single line of the code it is documenting.*

---

## 16. Frequently Asked Questions

Q: Why use the ast and inspect modules instead of just asking a language model to read the raw text?

A: They give exact structured facts with zero risk of misreading the code. A model is still useful for turning those facts into readable prose but the facts themselves should come from parsing.

Q: Does this work on languages other than Python?

A: The specific ast module is Python only but every mainstream language has an equivalent parser and the same extract-facts-then-generate pattern applies directly.

Q: What happens if a function has no return statement and no raises?

A: The generated docstring says exactly that returns nothing and raises nothing instead of inventing behavior that does not exist.

Q: Can this catch a docstring that is wrong about what a function does conceptually not just its signature?

A: Not on its own. It catches mismatches in parameters returns and raises but judging whether a description is conceptually accurate still needs a human or a language model reading the code's intent.

Q: How is this different from a linter that just checks a docstring exists?

A: A linter like that only checks presence not accuracy. This agent checks whether the content of the docstring actually matches what the code does that is a much stronger guarantee.

---

## 17. Quick Reference: Core Pieces at a Glance

The table below is a fast lookup for the pieces built across this project useful when wiring them into a real tool later.

| Piece | Built with | Purpose |
|---|---|---|
| DocGenerator | inspect + ast | Builds a grounded docstring from a function's real signature and body |
| check_signature_drift | inspect + regex | Flags parameters the docstring misses or wrongly claims to exist |
| generate_class_doc | inspect.getmembers + ast | Documents every method on a class in one pass |
| build_readme_section | ast | Rolls several functions into one markdown README section |
| scan_directory_for_docstring_coverage | pathlib + ast | Measures docstring coverage across an entire codebase |

---

## 18. Self-Check: Test Your Understanding

1. Why does grounding a docstring in the AST produce a more reliable result than generating it from the function's name alone?

2. What is the difference between a fact inferred from a default value and a fact read from an actual type hint and why does that difference matter?

3. Walk through what check_signature_drift would report for a function that gained a new parameter but whose docstring was never updated.

4. Why does parsing a file with ast scale more safely across a large codebase than importing every module would?

5. Name one kind of documentation mismatch this agent cannot catch on its own and explain why it needs a human or a language model instead.

---

## 19. Summary

A documentation agent built this way does one thing well: it grounds every claim in a docstring in a fact pulled from the real source never from a guess.

This project built that in two directions. DocGenerator writes a fresh docstring from a function's signature and body and check_signature_drift audits an existing one against that same ground truth.

Both directions extend past a single function to whole classes with generate_class_doc and to whole files with build_readme_section using the exact same extraction underneath.

None of it requires a language model to be accurate only to be readable. The facts come from ast and inspect and that is what makes the output trustworthy.

