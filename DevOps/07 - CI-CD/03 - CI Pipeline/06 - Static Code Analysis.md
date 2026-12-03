# Static Code Analysis

*CI/CD › CI Pipeline*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-static-code-analysis

Esha was a Python developer at an insurance tech company in Gurugram. The claims service took hospital bills and discharge papers from customers, attached them to a claim and sent the claim to a reviewer. Eleven developers worked on it, and code review was the only check before merge. Reviews were thorough about naming and logic. Nobody looked closely at function signatures.

A small refactor added a helper with the signature `def attach(claim_id, doc, docs=[])`. In Python the empty list is created once, when the function is defined, and then shared by every call. The worker processes stayed up for hours, so the list kept growing. For two days, documents from one claim were quietly attached to others. 214 claims were affected, and 61 customers could see another person's hospital bill in the app. Three engineers spent two full days untangling records, and the compliance team had to file a data incident report.

In the postmortem someone asked a simple question: could a tool have caught this? The answer was yes, in under a second, before the pull request was even reviewed. Esha was asked to make sure it would be caught next time.

![Map of this topic. A black header node reads Static Code Analysis and points to six parts. What it is, it checks code and never runs it. Ruff and mypy, real findings by hand. What it finds, bugs, types and smells. In the pipeline, annotations on the pull request. Quality gates, focused on new code first. Interview questions, what they really ask.](../images/ci-cd-static-code-analysis/1796034302456-904344404.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Static Code Analysis Is

> 💡 **In one line**
> 
> Static code analysis is the practice of tools reading your source code, without running it, to find bugs, risky patterns, type errors and maintainability problems, and in CI it fails the pipeline when the code breaks the rules the team has agreed on.

**Static** means the code is not executed. Tests are *dynamic*: they run the program and check what happens. A static analyzer reads the text of your code, builds a model of it and looks for patterns that are known to cause trouble. Because nothing runs, it needs no database, no network and no test data, and it usually finishes in seconds.

That speed is why static analysis sits near the very start of a CI pipeline. It is the cheapest feedback you can give a developer after the compiler itself.

> Tests check the paths you thought of. Static analysis checks every line, including the ones nobody thought to test.

---

## 2. What Static Analysis Can Find

"Static analysis" is an umbrella term. Different tools look for different kinds of problems.

| Kind of check | Example finding | Python | JavaScript and TypeScript | Java | Go |
|---|---|---|---|---|---|
| Bug patterns (linting) | Mutable default argument, unused import | Ruff, Pylint | ESLint | SpotBugs, PMD, Error Prone | go vet, staticcheck |
| Type checking | Passing a value that may be None | mypy, Pyright | tsc --noEmit | The compiler | The compiler |
| Security patterns (SAST) | Shell command built from user input | Ruff S rules, Bandit, Semgrep | Semgrep, CodeQL | CodeQL, Semgrep | gosec |
| Complexity and duplication | Function with 40 branches, copied blocks | Ruff C90, SonarQube | SonarQube | PMD, SonarQube | gocyclo, SonarQube |
| Infrastructure files | Dockerfile running as root, unsafe shell | hadolint, shellcheck | hadolint, shellcheck | hadolint, shellcheck | hadolint, shellcheck |

Security focused analysis, often called SAST, has its own topic later in this course. Code formatting is also a separate concern, covered next. This lesson focuses on linters, type checkers and quality gates.

---

## 3. How an Analyzer Reads Your Code

Most analyzers work the same way under the hood. They never guess from raw text. They parse the code into a tree, then run rules over that tree.

![How an analyzer works, from top to bottom. A black node: source files in src/claims. The parser builds a syntax tree. Rules walk the tree, such as B006, S602, E722 and more, highlighted in yellow. Findings are reported with file, line, column and rule code. A black final node: the exit code, 0 when clean and 1 when there are findings.](../images/ci-cd-static-code-analysis/1796034308203-486526280.png)

*The exit code is what CI cares about. Zero means the step passes. Anything else fails it.*

- **Parser:** turns source text into an *abstract syntax tree* (AST), where a function definition, its arguments and their default values are separate nodes.
- **Rules:** small checks that look for a shape in the tree. Ruff's B006 looks for a list, dict or set literal used as an argument default.
- **Type checker:** goes further and follows what type every value can have, so it knows a variable might be `None` on one branch.
- **Exit code:** a non zero exit code makes the CI step fail, exactly like a failing test.

---

## 4. Running Ruff and mypy by Hand

Esha started with two tools: **Ruff**, a very fast Python linter written in Rust, and **mypy**, the standard Python type checker. Both install with pip. Here is a file shaped like the code that caused the incident.

```python
import os
import subprocess


def attach(claim_id: str, doc: str, docs: list[str] = []) -> list[str]:
    docs.append(doc)
    return docs


def archive(path: str) -> None:
    try:
        subprocess.run("gzip " + path, shell=True)
    except:
        pass

```

*`src/claims/docs.py`. It runs without errors, and a quick review could easily approve it.*

```bash
pip install ruff mypy
ruff check --extend-select B,S --output-format=concise src/
```

*By default Ruff enables only a core set of pyflakes and pycodestyle rules. `--extend-select B,S` adds flake8-bugbear rules (B) and flake8-bandit security rules (S).*

On Esha's laptop the output looks like this; line numbers match the file above.

```plaintext
src/claims/docs.py:1:8: F401 [*] `os` imported but unused
src/claims/docs.py:5:55: B006 Do not use mutable data structures for argument defaults
src/claims/docs.py:12:40: S602 `subprocess` call with `shell=True` identified, security issue
src/claims/docs.py:13:5: E722 Do not use bare `except`
src/claims/docs.py:13:5: S110 `try`-`except`-`pass` detected, consider logging the exception
Found 5 errors.
[*] 1 fixable with the `--fix` option (1 hidden fix can be enabled with the `--unsafe-fixes` option).
```

Every line has the same shape: file, line, column, rule code and message. B006 is the exact bug that leaked hospital bills. S602 and S110 are two more incidents waiting to happen: a shell command built from a string, and errors silently swallowed. The `[*]` marks findings Ruff can fix automatically with `ruff check --fix`.

#### Type checking with mypy

```python
from datetime import date


def is_active(expiry: date | None, today: date) -> bool:
    return today <= expiry

```

*`src/claims/policy.py`. Some old policies have no expiry date stored.*

```bash
mypy src/
```

```plaintext
src/claims/policy.py:5: error: Unsupported operand types for <= ("date" and "None")  [operator]
src/claims/policy.py:5: note: Right operand is of type "date | None"
Found 1 error in 1 file (checked 14 source files)
```

Without mypy this would be a `TypeError` in production the first time an old policy without an expiry date came through. With mypy it is a red line in the pull request.

---

## 5. Static Analysis in the Pipeline

Esha added a dedicated workflow. It needs no services and no secrets, so it is quick and safe to run on every pull request.

```yaml
name: static-analysis

on:
  pull_request:
  push:
    branches: [main]

jobs:
  analyse:
    runs-on: ubuntu-24.04
    timeout-minutes: 10
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-python@v6
        with:
          python-version: "3.12"
          cache: pip
      - run: pip install -r requirements-dev.txt
      - name: Ruff lint
        run: ruff check --output-format=github .
      - name: mypy type check
        run: mypy src/

```

*`.github/workflows/static-analysis.yml`. Rule selection lives in `pyproject.toml` under `[tool.ruff.lint]`, so laptops and CI use the same rules.*

- **--output-format=github:** prints findings in a format GitHub turns into annotations, so the warning appears right on the changed line in the pull request.
- **Pinned versions:** `requirements-dev.txt` pins exact Ruff and mypy versions. A new release can add rules, and that should be a deliberate upgrade, not a surprise red build.
- **Required check:** in branch protection, mark this job as required so a finding blocks the merge.

![Pipeline in two rows. First row from left to right: a black node, PR opened and the workflow starts. Ruff lint, about 1 second. mypy types, about 20 seconds. Second row: annotations on the changed lines, highlighted yellow. The quality gate, looking at new code only, also yellow. A black final node: merge or block through a required check.](../images/ci-cd-static-code-analysis/1796034309232-517231717.png)

*Static analysis is the first quality gate because it is fast and needs nothing but the code.*

---

## 6. Quality Gates and Legacy Code

Turning on strict rules in an old codebase usually produces hundreds of findings on day one. Esha's first full run found 1,340. Failing every pull request until all of them are fixed would stop the team for weeks, so teams use a baseline.

- **Start small:** enable rules that catch real bugs first, such as F, E9, B and a few S rules. Add style and complexity rules later.
- **Baseline the old findings:** `ruff check --add-noqa` adds a `noqa` comment to every existing violation, so CI is green today and every new violation still fails.
- **Gate on new code:** platforms such as SonarQube Server and SonarQube Cloud have quality gates that judge only new and changed code, so the old debt does not block today's pull request.
- **Burn down the rest:** pick one rule per sprint, remove its noqa comments and fix the code.

```plaintext
sonar.projectKey=claims-service
sonar.sources=src
sonar.tests=tests
sonar.python.version=3.12
sonar.qualitygate.wait=true
```

*`sonar-project.properties` for a SonarQube scan. `sonar.qualitygate.wait=true` makes the scanner wait for the gate result and fail the CI step if the gate fails.*

> 💡 **Why new code first**
> 
> Old code has already been running in production for months. New code is where today's bugs are being written. A gate that blocks new problems while old ones are fixed steadily improves quality without stopping delivery.

---

## 7. Esha's Rollout and the Payoff

1. **Week 1:** add Ruff with default rules plus B, run `ruff check --add-noqa` once and merge the baseline.
2. **Week 1:** add the static analysis workflow and make it a required check.
3. **Week 2:** add mypy on the three most critical modules: claims, payments and policy.
4. **Week 3:** enable selected S rules and fix every real security finding.
5. **Every sprint:** remove one rule's noqa comments and fix the code.

Six weeks later a new joiner opened a pull request with `def notify(claim, channels={})`. The static analysis check failed in 38 seconds with a B006 annotation on that exact line. The developer changed the default to `None`, pushed again, and the review moved on to business logic. The bug that once leaked 61 customers' hospital bills never reached a reviewer, let alone production.

---

## 8. Common Myths

**✅ Pros**

- Reality: good analyzers catch real bugs such as mutable defaults, None handling and swallowed errors, not just style.
- Reality: Ruff checks a large codebase in about a second, and most linters finish well before tests do.
- Reality: tests only cover paths you wrote tests for; analysis checks every line.
- Reality: a baseline lets you start strict on new code today without fixing all old code first.

**❌ Cons**

- Myth: static analysis is only about spaces and naming.
- Myth: it slows the pipeline down too much.
- Myth: with good test coverage you do not need it.
- Myth: you must fix every existing warning before turning it on.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Turning on every rule at once | Hundreds of findings, the team disables the check | Start with bug rules, baseline, then grow |
| Running the analyzer but ignoring the exit code | Findings are printed but the build stays green | Let the step fail and make it a required check |
| Different versions on laptop and CI | Passes locally, fails in CI with new rules | Pin tool versions in requirements-dev.txt |
| Blanket noqa or eslint-disable comments | Real bugs hide behind suppressions | Suppress one rule on one line with a reason |
| Treating SonarQube as a report nobody reads | Debt grows quietly every sprint | Use a quality gate that fails the pipeline |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is static code analysis? | Analysis without running code, parsing into a tree, rules, exit codes |
| Static analysis vs testing? | Static reads every line fast; tests run paths you wrote; both are needed |
| Linter vs type checker vs SAST? | Bug patterns, type safety, security patterns, with tool examples |
| How do you add it to a legacy codebase? | Small rule set, baseline existing findings, gate on new code, burn down |
| Where does it go in the pipeline? | Early, before tests and builds, as a required check with annotations |

#### A weak answer and a strong one

> Static analysis is like SonarQube. It checks code quality and gives a report.

> Static analysis reads code without running it. Linters like Ruff or ESLint parse the code into a syntax tree and flag bug patterns, type checkers like mypy or tsc catch type errors, and SAST tools look for security issues. In CI I run them first because they finish in seconds, fail on a non zero exit code and annotate the pull request. On a legacy codebase I baseline old findings and gate only new code. Ruff's B006 rule once caught a mutable default argument for us before it reached production.

The strong answer explains the mechanism, names tools by category, places the step in the pipeline, handles legacy code and ends with a real catch.

---

## 11. Try This Today

You need Python 3 and a free GitHub account. It takes about 20 minutes.

- **Create a buggy file:** copy `src/claims/docs.py` from this lesson into a new folder.
- **Run Ruff:** `pip install ruff`, then `ruff check --extend-select B,S --output-format=concise .` and match each finding to its line.
- **Fix and rerun:** change the default to `None`, log the exception and pass a list to `subprocess.run` without `shell=True`. Run Ruff until it prints *All checks passed!*
- **Put it in CI:** push to a public GitHub repository with the workflow above, then reintroduce `docs=[]` in a pull request and see the annotation on that line.

---

## 12. Key Takeaways

- Static code analysis reads code without running it, so it is fast and needs no services or data.
- Linters find bug patterns, type checkers find type errors, and SAST tools find security patterns.
- A non zero exit code fails the CI step, and GitHub annotations put findings on the exact changed line.
- Pin tool versions and keep rules in the repository so laptops and CI agree.
- On legacy code, baseline old findings and gate new code, then burn the debt down steadily.
- Next up is **Code Formatting**, which uses tools to give the whole codebase one consistent layout and enforces it in CI.
