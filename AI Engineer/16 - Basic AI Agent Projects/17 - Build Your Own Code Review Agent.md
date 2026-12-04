# Build Your Own Code Review Agent

*AI Engineer › Basic AI Agent Projects* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-project/build-your-own-code-review-agent

A code reviewer who only says looks good has not actually reviewed anything. The value of a review comes from catching a specific problem on a specific line not from a general impression of the code.

This project builds a small agent that reads a unified diff the same patch format git produces and checks every added line against a set of rules. When a rule matches it produces a comment tied to an exact file and line number.

The hard part is not the rules themselves. It is parsing the diff correctly so that every comment points at the right line and keeping each rule narrow enough that it catches real issues instead of noise.

By the end you will have a working reviewer that flags things like a null comparison done wrong a division with no guard an index used without a bounds check and a loop that quietly becomes quadratic.

![A unified diff is parsed into added lines. Rule checks run against each line producing specific comments tied to a file and a line number](images/build-your-own-code-review-agent/1786051033719-503492361.png)

*What this project builds: parse the diff then flag real issues line by line.*

---

## 1. Real-World Story and the Problem It Solves

> 💡 **Real-world example**
> 
> A pull request adds a function that divides a running total by an order count. The diff is short the formatting is clean and a human reviewer skims it and leaves a comment saying nice clean code.
> 
> Two weeks later on a day with zero orders in a time window that function raises a ZeroDivisionError and takes down the endpoint that calls it.
> 
> An agent that actually reads the added line would have flagged the division the moment it was added naming the exact file and line instead of praising the formatting while missing the bug underneath it.

This kind of miss is common because human attention is limited and pull requests pile up. A reviewer under time pressure reads the diff for shape and style not for every edge case a line might hit.

A rule-based agent does not get tired and does not skim. It checks the same handful of patterns on every single added line every single time and never forgets to check one because the diff was long.

It will never replace judgment about whether a change makes sense for the product. What it replaces is the tedious repetitive part of a review the part most likely to get skipped when a reviewer is busy.

---

## 2. Core Concepts

A unified diff is the format git produces when you run git diff or open a pull request. It shows exactly what changed between two versions of a file one hunk at a time.

Each hunk starts with a header giving the starting line number in the old file and the starting line number in the new file. Everything below that header is either a removed line an added line or unchanged context.

Removed lines existed in the old file and no longer exist in the new one so they never get a new file line number. Added lines are brand new and they are the only lines worth reviewing since the pull request author is responsible for them.

A rule check is a small specific test applied to one added line or occasionally to a short window of nearby lines. Each rule looks for one kind of real issue rather than trying to catch everything at once.

Severity gives each comment a rough priority. A possible division by zero is worth blocking a merge over while a null comparison written with == instead of is is worth a note but not a blocker.

- Unified diff: the standard patch format git produces showing added and removed lines grouped into numbered hunks.
- Hunk: one contiguous block of changes marked by a header that gives the starting line numbers in the old and new file.
- Added line: a line that exists in the new version of a file. Only these get reviewed since removed lines no longer exist.
- Line-referenced comment: a review comment tied to an exact file and line number not a general note about the whole diff.
- Rule check: a small specific pattern that flags one kind of real issue like an unchecked division or a bare index access.
- False positive: a comment triggered by a rule that does not actually describe a real problem in that specific case.

### 2.1 Anatomy of a unified diff

![A file header names the old and new file a hunk header gives starting line numbers and the hunk body holds removed and added lines](images/build-your-own-code-review-agent/1786051035691-394916125.png)

*Only the added lines below a hunk header are worth reviewing.*

### 2.2 From a rule match to a severity level

![An added line is checked against every rule. A match gets assigned a severity level high medium or low while a clean line produces no comment](images/build-your-own-code-review-agent/1786051037395-2485620.png)

*Severity turns a flat list of matches into a prioritized set of comments.*

```python
def split_diff_lines(diff_text):
    """Splits a unified diff into added, removed, and context lines without tracking line numbers yet."""
    added, removed, context = [], [], []
    for raw_line in diff_text.splitlines():
        if raw_line.startswith("+++") or raw_line.startswith("---") or raw_line.startswith("@@"):
            continue
        if raw_line.startswith("+"):
            added.append(raw_line[1:])
        elif raw_line.startswith("-"):
            removed.append(raw_line[1:])
        else:
            context.append(raw_line)
    return added, removed, context


if __name__ == "__main__":
    diff_text = """--- a/cart.py
+++ b/cart.py
@@ -1,3 +1,4 @@
 def total_price(items):
-    return sum(items)
+    if not items:
+        return 0
+    return sum(items)
"""
    added, removed, context = split_diff_lines(diff_text)
    print("added:", added)
    print("removed:", removed)
    print("context:", context)

# Output:
# added: ['    if not items:', '        return 0', '    return sum(items)']
# removed: ['    return sum(items)']
# context: [' def total_price(items):']

```

---

## 3. How It Works

### 3.1 Parsing a diff and checking each line step by step

> 💡 **Step-by-step workflow**
> 
> - Read the diff hunk by hunk tracking the running line number in the new file.
> - Collect every added line along with its real file and line number.
> - Run each rule check against every added line.
> - When a rule matches format a comment that names the exact file and line.
> - Return the full list of comments as the review.

![Each diff hunk is read while tracking new-file line numbers. Only added lines are kept pattern rules run against them and matches become comments attached to a file and line](images/build-your-own-code-review-agent/1786051039241-931832021.png)

*Tracking line numbers correctly is what makes the comments actually useful.*

### 3.2 Producing a specific line-referenced comment

Parsing gets you a list of added lines each one already tagged with its real file and line number. Producing a comment is then a matter of running one rule against one line and formatting the result.

The format matters as much as the content. A comment that just says possible bug is nearly useless while pairing it with an exact line number tells the author precisely where to look.

Keeping the formatting step separate from the rule logic also means every rule can share the same comment format so nothing gets forgotten when a new rule is added later.

```python
def make_comment(entry, rule_name, message):
    """Formats a rule match into a single line-referenced review comment string."""
    return f"{entry['file']}:{entry['line']}: [{rule_name}] {message}"


def check_division(entry):
    text = entry["text"]
    if "/" in text and "//" not in text and "if" not in text:
        return make_comment(entry, "division-check", "possible division by zero, no check that the denominator is nonzero")
    return None


if __name__ == "__main__":
    entry = {"file": "billing.py", "line": 42, "text": "    return total / count"}
    comment = check_division(entry)
    print(comment if comment else "no issue found")

# Output:
# billing.py:42: [division-check] possible division by zero, no check that the denominator is nonzero

```

---

## 4. Architecture and System Design

### 4.1 Architecture diagram

![A diff from git or a pull request goes through a diff parser a rule engine and a false positive filter before producing review comments](images/build-your-own-code-review-agent/1786051040959-208669645.png)

*The false positive filter sits between raw rule matches and what a human actually sees.*

### 4.2 Reducing false positives

A rule that fires on every division looks useful until it starts flagging divisions that are already guarded by a check a few lines above. That noise trains reviewers to ignore the agent entirely.

A simple fix is to look at a small window of lines around the match before deciding to flag it. If a guard clause already exists just above a division the rule can skip it.

This does not need to be perfect. Even a narrow window that only checks the two or three lines above a match removes a large share of the false positives a naive rule would otherwise produce.

```python
def has_nearby_guard(added_lines, index, window=2):
    """Checks a small window of lines before the current one for a guard clause, to avoid flagging a division that is already protected."""
    start = max(0, index - window)
    for entry in added_lines[start:index]:
        text = entry["text"].strip()
        if text.startswith("if") and ("== 0" in text or "!= 0" in text or "is None" in text):
            return True
    return False


def flag_division(added_lines):
    comments = []
    for i, entry in enumerate(added_lines):
        text = entry["text"]
        if "/" in text and "//" not in text and "def " not in text:
            if has_nearby_guard(added_lines, i):
                continue  # a guard clause just above already protects this division
            comments.append((entry, "possible division by zero, no nearby guard clause found"))
    return comments


if __name__ == "__main__":
    guarded = [
        {"file": "billing.py", "line": 10, "text": "    if count == 0:"},
        {"file": "billing.py", "line": 11, "text": "        return 0"},
        {"file": "billing.py", "line": 12, "text": "    return total / count"},
    ]
    unguarded = [
        {"file": "billing.py", "line": 20, "text": "    return total / count"},
    ]

    print("guarded case:", flag_division(guarded))
    print("unguarded case:", flag_division(unguarded))

# Output:
# guarded case: []
# unguarded case: [({'file': 'billing.py', 'line': 20, 'text': '    return total / count'}, 'possible division by zero, no nearby guard clause found')]

```

---

## 5. Examples

> 💡 **Real-world production example**
> 
> A team adds a new endpoint that looks up a user by an id passed in the request using a plain dictionary lookup with no default and no bounds check.
> 
> In staging every request has a valid id so the endpoint works fine through every manual test. In production a stale client sends an id that no longer exists and the lookup raises an unhandled exception.
> 
> A review agent checking for bare index and key lookups without a guard would have caught this on the pull request itself before it ever reached staging.

This pattern repeats constantly in real codebases. Code that works for every case a developer happened to test can still fail the moment a case outside that set shows up in production.

The value of a rule-based check is that it does not care whether a case seems unlikely. It checks the pattern on the line itself regardless of what data the author happened to test with.

None of this requires understanding what the endpoint does at a business level. It only requires recognizing a shape an index or key lookup with nothing around it to handle a missing entry.

---

## 6. Code Implementation

Parsing the diff correctly is the part most hand-rolled reviewers get wrong first. The function below walks each hunk and tracks the real line number in the new file as it goes.

```python
import re


def parse_diff(diff_text):
    """Parses a unified diff into a flat list of added lines, each tagged with its real line number in the new file."""
    added = []
    filename = None
    new_line = None

    for raw_line in diff_text.splitlines():
        if raw_line.startswith("+++"):
            filename = raw_line[6:].strip()  # drop the "+++ b/" prefix
            continue
        hunk_match = re.match(r"^@@ -\d+(?:,\d+)? \+(\d+)(?:,\d+)? @@", raw_line)
        if hunk_match:
            new_line = int(hunk_match.group(1))
            continue
        if new_line is None:
            continue
        if raw_line.startswith("+"):
            added.append({"file": filename, "line": new_line, "text": raw_line[1:]})
            new_line += 1
        elif raw_line.startswith("-"):
            pass  # removed lines do not exist in the new file, so no line number to advance
        else:
            new_line += 1  # unchanged context line, still present in the new file

    return added


if __name__ == "__main__":
    diff_text = """--- a/cart.py
+++ b/cart.py
@@ -1,3 +1,5 @@
 def total_price(items):
-    return sum(items)
+    if items == None:
+        return 0
+    return sum(items)
"""
    for entry in parse_diff(diff_text):
        print(f"{entry['file']}:{entry['line']}: {entry['text']}")

# Output:
# cart.py:2:     if items == None:
# cart.py:3:         return 0
# cart.py:4:     return sum(items)

```

Notice the removed line never advances the new-file counter and a context line above a hunk still counts toward it. Getting that right is what makes every later comment point at the correct line.

```python
import re


class CodeReviewAgent:
    """Runs a small set of rule checks over added diff lines and returns line-referenced comments."""

    def __init__(self):
        self.rules = [
            self._check_none_comparison,
            self._check_division,
            self._check_bounds,
            self._check_quadratic_loop,
        ]

    def review(self, added_lines):
        comments = []
        for i, entry in enumerate(added_lines):
            for rule in self.rules:
                result = rule(entry, added_lines, i)
                if result:
                    comments.append(result)
        return comments

    def _check_none_comparison(self, entry, added_lines, i):
        if re.search(r"==\s*None|!=\s*None", entry["text"]):
            return (entry, "use is None or is not None instead of comparing to None with ==")
        return None

    def _check_division(self, entry, added_lines, i):
        text = entry["text"]
        if re.search(r"/\s*\w+", text) and "//" not in text and "if" not in text:
            return (entry, "possible division by zero, no check that the denominator is nonzero")
        return None

    def _check_bounds(self, entry, added_lines, i):
        text = entry["text"]
        if re.search(r"\w+\[\w+\]", text) and "if" not in text:
            return (entry, "index used without a bounds check, may raise IndexError")
        return None

    def _check_quadratic_loop(self, entry, added_lines, i):
        loop_match = re.search(r"for\s+\w+\s+in\s+(\w+):", entry["text"])
        if not loop_match:
            return None
        list_name = loop_match.group(1)
        for next_entry in added_lines[i + 1:i + 3]:
            if f"{list_name}.index(" in next_entry["text"]:
                return (next_entry, f"calling {list_name}.index() inside a loop over {list_name} is O(n) per call, making the whole loop O(n squared)")
        return None


if __name__ == "__main__":
    added_lines = [
        {"file": "orders.py", "line": 2, "text": "    if order.total == None:"},
        {"file": "orders.py", "line": 7, "text": "    return total / count"},
        {"file": "orders.py", "line": 10, "text": "    return items[index]"},
        {"file": "orders.py", "line": 14, "text": "for name in names:"},
        {"file": "orders.py", "line": 15, "text": "    positions.append(names.index(name))"},
    ]

    agent = CodeReviewAgent()
    comments = agent.review(added_lines)
    for entry, message in comments:
        print(f"{entry['file']}:{entry['line']}: {message}")
    print("total comments:", len(comments))

# Output:
# orders.py:2: use is None or is not None instead of comparing to None with ==
# orders.py:7: possible division by zero, no check that the denominator is nonzero
# orders.py:10: index used without a bounds check, may raise IndexError
# orders.py:15: calling names.index() inside a loop over names is O(n) per call, making the whole loop O(n squared)
# total comments: 4

```

The CodeReviewAgent class above bundles four rule checks behind one entry point. Each rule only looks at the parts of a line it cares about so adding a fifth rule later means adding one more method not touching the others.

![Diff text flows through parse diff then CodeReviewAgent review then severity tagging then a markdown report](images/build-your-own-code-review-agent/1786051042598-936582947.png)

*The same pipeline every code block in this section builds one stage of.*

That covers the two baseline pieces: a parser that produces correctly numbered added lines and an agent that runs rules over them. The next two pieces build on top of that foundation.

### 6.1 Going further: adding severity levels

Not every issue deserves the same weight. A possible division by zero should stand out from a stylistic note about comparing to None with == so each comment gets tagged with a severity level.

```python
from enum import Enum


class Severity(Enum):
    HIGH = "high"
    MEDIUM = "medium"
    LOW = "low"


def review_with_severity(added_lines):
    """Runs rule checks and tags each resulting comment with a severity level."""
    comments = []
    for entry in added_lines:
        text = entry["text"]
        if "== None" in text or "!= None" in text:
            comments.append({"entry": entry, "message": "compare to None with is, not ==", "severity": Severity.LOW})
        if "/" in text and "//" not in text and "def " not in text:
            comments.append({"entry": entry, "message": "possible division by zero", "severity": Severity.HIGH})
    return comments


if __name__ == "__main__":
    added_lines = [
        {"file": "orders.py", "line": 2, "text": "    if order.total == None:"},
        {"file": "orders.py", "line": 7, "text": "    return total / count"},
    ]

    for comment in review_with_severity(added_lines):
        entry = comment["entry"]
        print(f"[{comment['severity'].value.upper()}] {entry['file']}:{entry['line']}: {comment['message']}")

# Output:
# [LOW] orders.py:2: compare to None with is, not ==
# [HIGH] orders.py:7: possible division by zero

```

Tagging severity at the point a comment is created keeps the logic simple. Anything downstream sorting filtering or deciding whether to block a merge can just read the tag instead of re-deriving it.

### 6.2 Turning comments into a report

A list of comment objects is useful for code but a human reviewer wants something readable. The function below groups comments by file and renders a short markdown report.

```python
from enum import Enum


class Severity(Enum):
    HIGH = "high"
    LOW = "low"


def build_report(comments):
    """Groups review comments by file and renders a simple markdown report."""
    by_file = {}
    for comment in comments:
        entry = comment["entry"]
        by_file.setdefault(entry["file"], []).append(comment)

    lines = []
    for filename, file_comments in sorted(by_file.items()):
        lines.append(f"### {filename}")
        for comment in sorted(file_comments, key=lambda c: c["entry"]["line"]):
            entry = comment["entry"]
            lines.append(f"- line {entry['line']} [{comment['severity'].value.upper()}]: {comment['message']}")
    return "\n".join(lines)


if __name__ == "__main__":
    comments = [
        {"entry": {"file": "orders.py", "line": 7}, "message": "possible division by zero", "severity": Severity.HIGH},
        {"entry": {"file": "orders.py", "line": 2}, "message": "compare to None with is, not ==", "severity": Severity.LOW},
    ]

    print(build_report(comments))

# Output:
# ### orders.py
# - line 2 [LOW]: compare to None with is, not ==
# - line 7 [HIGH]: possible division by zero

```

This is the same shape every production review tool ends up producing: a list of specific findings grouped and sorted so the most important ones are easy to spot first.

---

## 7. Testing Your Code

Testing a review agent means testing two separate things: that the parser assigns correct line numbers and that each rule fires exactly when it should and stays quiet otherwise.

Plain assert statements are enough here. There is no need for a test framework to check that a known diff produces a known set of comments.

The tests below cover the parser line tracking and two of the rule checks one that should fire and one that confirms the quadratic loop check follows the loop variable correctly.

```python
import re


def parse_diff(diff_text):
    added = []
    filename = None
    new_line = None
    for raw_line in diff_text.splitlines():
        if raw_line.startswith("+++"):
            filename = raw_line[6:].strip()
            continue
        hunk_match = re.match(r"^@@ -\d+(?:,\d+)? \+(\d+)(?:,\d+)? @@", raw_line)
        if hunk_match:
            new_line = int(hunk_match.group(1))
            continue
        if new_line is None:
            continue
        if raw_line.startswith("+"):
            added.append({"file": filename, "line": new_line, "text": raw_line[1:]})
            new_line += 1
        elif raw_line.startswith("-"):
            pass
        else:
            new_line += 1
    return added


def review(added_lines):
    comments = []
    for i, entry in enumerate(added_lines):
        text = entry["text"]
        if re.search(r"==\s*None|!=\s*None", text):
            comments.append((entry, "use is None or is not None instead of comparing to None with =="))
        loop_match = re.search(r"for\s+\w+\s+in\s+(\w+):", text)
        if loop_match:
            list_name = loop_match.group(1)
            for next_entry in added_lines[i + 1:i + 3]:
                if f"{list_name}.index(" in next_entry["text"]:
                    comments.append((next_entry, f"calling {list_name}.index() inside a loop over {list_name} is O(n) per call, making the whole loop O(n squared)"))
    return comments


def test_parse_diff_tracks_line_numbers():
    diff_text = """--- a/orders.py
+++ b/orders.py
@@ -1,2 +1,4 @@
 def get_total(order):
-    return order.total
+    if order.total is None:
+        return 0
+    return order.total
"""
    added = parse_diff(diff_text)
    assert len(added) == 3
    assert added[0]["line"] == 2
    assert added[2]["line"] == 4
    assert added[0]["file"] == "orders.py"


def test_review_flags_none_comparison():
    added_lines = [{"file": "a.py", "line": 5, "text": "    if x == None:"}]
    comments = review(added_lines)
    assert len(comments) == 1
    assert "None" in comments[0][1]


def test_review_flags_o_n_squared_loop():
    added_lines = [
        {"file": "a.py", "line": 1, "text": "for name in names:"},
        {"file": "a.py", "line": 2, "text": "    positions.append(names.index(name))"},
    ]
    comments = review(added_lines)
    assert any("O(n squared)" in message for _, message in comments)


if __name__ == "__main__":
    test_parse_diff_tracks_line_numbers()
    test_review_flags_none_comparison()
    test_review_flags_o_n_squared_loop()
    print("all tests passed")

# Output:
# all tests passed

```

---

## 8. Libraries and Ecosystem

| Library or tool | What it gives you | When to reach for it |
|---|---|---|
| unidiff | A real parser for unified diffs that handles edge cases this hand-rolled version skips | Parsing diffs from real pull requests instead of a small example |
| GitHub PR review API | Lets a bot post comments directly on specific lines of a real pull request | Turning this project into a bot that comments on actual GitHub pull requests |
| CodeRabbit | A production code review tool that combines static rules with a language model reading full context | Comparing a hand-built rule set against what a mature commercial tool catches |
| Danger | A framework for writing custom pull request checks that run in CI and post results as comments | Wiring simple team-specific rules into an existing CI pipeline |

---

## 9. Advantages and Limitations

| Advantages | Limitations |
|---|---|
| Never skips a line no matter how long the diff or how late in the day the review happens | Only catches the specific patterns it has rules for nothing outside that set |
| Every comment carries an exact file and line so there is never any ambiguity about what it refers to | Has no sense of whether a change makes sense for the product or the business |
| Runs in seconds and scales to as many pull requests as needed with no extra reviewer time | A narrow rule can misfire on code that looks like the pattern but is not actually a problem |
| Consistent every time unlike a human reviewer whose attention varies by time of day | Needs a human to review new rules before they run against real pull requests |

---

## 10. Best Practices

- Only comment on added lines. Flagging existing code the pull request did not touch adds noise the author cannot easily fix here.
- Always attach a comment to a specific file and line number never a general note about the whole diff.
- Keep each rule narrow and specific. A rule that tries to catch everything ends up catching nothing precisely.
- Check a small window of nearby lines before flagging something a guard clause already handles.
- Tag every comment with a severity level so a real bug is never buried under minor style notes.
- Skip comments that only restate what the code already says. A comment should point at a real risk not describe the obvious.

---

## 11. Common Mistakes and How to Avoid Them

Most of the mistakes below come from skipping the boring part careful line number tracking in favor of jumping straight to writing rules.

| Mistake | Why it hurts | Fix |
|---|---|---|
| Reviewing the whole file instead of just the diff | Flags pre-existing issues the pull request author did not introduce and cannot easily be blamed for | Parse the diff and only check added lines as shown in section 6 |
| Getting new-file line numbers wrong | Comments point at the wrong line making them useless or confusing to the author | Track the line counter correctly across added removed and context lines |
| Vague comments with no line reference | The author has no idea which part of the change the comment is even about | Always attach a file and line number to every comment as shown in section 6 |

---

## 12. Real Company Usage

GitHub Copilot code review CodeRabbit and Graphite all read a pull request diff and post comments tied to specific lines the same shape built in this project at a much larger scale.

The rule sets in production tools go far beyond a handful of regex checks often combining static analysis with a language model reading surrounding context but the output shape a comment tied to a file and a line stays the same.

---

## 13. Hands-on Project: Build and Extend It

Build parse_diff and CodeReviewAgent from section 6 first and confirm your output matches what is shown there before extending it.

- Add a rule that flags a bare except clause since it silently swallows every kind of error.
- Add a rule that flags a mutable default argument like def f(items=[]) a classic Python gotcha.
- Extend the diff parser to handle multiple files and multiple hunks in the same diff.
- Add a rule that flags a function with more than a handful of parameters a common sign it is doing too much.
- Write a rule that only fires when a match is not already covered by a guard clause using the window check from section 4.
- Wire the agent up to the GitHub PR review API from section 8 so it comments on real pull requests.

![The core review agent branches out into a bare except rule a mutable default argument rule multi file diff support and severity grouping](images/build-your-own-code-review-agent/1786051044177-468713603.png)

*Each extension idea plugs into the same rule list the core agent already has.*

---

## 14. Production Tips and Debugging

A rule that crashes on one line should never take down the review for every other line in the diff. Wrapping each rule call in a try and except block keeps one bad rule from breaking everything else.

When a rule does fail log which rule failed and on which file and line not just that something went wrong. That is the difference between a five second fix and a confused debugging session.

In production also log diffs that produce zero comments on a large pull request. That is often a sign a rule regressed or the parser silently failed to find any hunks not that the code was actually clean.

```python
def safe_run_rule(rule_fn, entry):
    """Runs a single rule against a single line, isolating failures so one bad rule cannot crash the whole review."""
    try:
        return rule_fn(entry)
    except Exception as exc:
        print(f"WARNING: rule {rule_fn.__name__} failed on {entry['file']}:{entry['line']} ({exc})")
        return None


def rule_check_division(entry):
    text = entry["text"]
    if "/" in text and "//" not in text:
        return "possible division by zero"
    return None


def rule_check_broken(entry):
    # deliberately reads a key that is not always present, to show isolation in action
    return "problem" if entry["severity"] == "high" else None


if __name__ == "__main__":
    added_lines = [
        {"file": "billing.py", "line": 12, "text": "    return total / count"},
        {"file": "billing.py", "line": 13, "text": "    value = 1"},
    ]

    rules = [rule_check_division, rule_check_broken]
    comments = []
    for entry in added_lines:
        for rule in rules:
            result = safe_run_rule(rule, entry)
            if result:
                comments.append((entry, result))

    for entry, message in comments:
        print(f"{entry['file']}:{entry['line']}: {message}")
    print("total comments:", len(comments))

# Output:
# WARNING: rule rule_check_broken failed on billing.py:12 ('severity')
# WARNING: rule rule_check_broken failed on billing.py:13 ('severity')
# billing.py:12: possible division by zero
# total comments: 1

```

---

## 15. Performance at Scale

Compiling the same regex pattern inside a loop that runs once per line adds up fast once a diff has thousands of lines across a large pull request.

Compiling every pattern once outside the loop and reusing the compiled pattern object keeps the per-line cost to a single match call instead of a compile plus a match.

```python
import re
import time


COMPILED_RULES = [
    re.compile(r"==\s*None|!=\s*None"),
    re.compile(r"/\s*\w+"),
]


def review_fast(lines):
    """Applies precompiled regex patterns to every line, avoiding recompiling the same pattern per line."""
    flagged = 0
    for text in lines:
        for pattern in COMPILED_RULES:
            if pattern.search(text):
                flagged += 1
                break
    return flagged


if __name__ == "__main__":
    # simulate a large diff: 5000 lines, one in ten trips a rule
    lines = []
    for i in range(5000):
        if i % 10 == 0:
            lines.append("    if total == None:")
        else:
            lines.append(f"    value_{i} = compute({i})")

    start = time.perf_counter()
    flagged = review_fast(lines)
    elapsed = time.perf_counter() - start

    print("lines processed:", len(lines))
    print("lines flagged:", flagged)
    print("ran in under 1 second:", elapsed < 1)

# Output:
# lines processed: 5000
# lines flagged: 500
# ran in under 1 second: True

```

![A diff stream flows through precompiled rule patterns and batch processing of added lines to produce comments at scale](images/build-your-own-code-review-agent/1786051045708-732938664.png)

*Compiling patterns once is a small change that matters once a diff gets large.*

---

## 16. Frequently Asked Questions

Q: Why not just run a linter instead of building this?

A: A linter is a great addition and section 8 lists a few. This project is about the underlying mechanism parsing a diff correctly and turning a pattern match into a line-referenced comment that any linter integration still needs.

Q: Does this replace a human reviewer?

A: No. It catches a fixed set of patterns reliably and never gets tired but it has no sense of whether a change actually makes business sense. Both together work better than either alone.

Q: What happens with a diff that touches multiple files?

A: The parser tracks the current filename from each file header so it already handles multiple files as long as each new hunk correctly resets the line counter.

Q: How do you keep the rule set from producing too many false positives?

A: Keep each rule narrow check a small window of nearby lines for a guard clause before flagging as shown in section 4 and remove or tighten any rule that fires on code that turns out to be fine.

Q: Can this run automatically on every pull request?

A: Yes. Wire the parser and agent up to the GitHub PR review API mentioned in section 8 and run it as a CI step that posts comments the same way a human reviewer would.

---

## 17. Quick Reference: Diff Parsing and Rule Checks

The table below is a fast lookup for the pieces built across this project in case you just need a reminder of what each one does.

| Piece | What it does |
|---|---|
| parse_diff | Walks a unified diff hunk by hunk and returns added lines tagged with correct file and line numbers |
| CodeReviewAgent.review | Runs every rule check against every added line and returns a list of comments |
| has_nearby_guard | Checks a small window of nearby lines for a guard clause before flagging a possible issue |
| Severity tag | Marks each comment high medium or low so the most important issues are easy to spot first |
| build_report | Groups comments by file and renders them as a short readable markdown report |

---

## 18. Self-Check: Test Your Understanding

1. Why do removed lines never get a new-file line number during parsing?

2. What is the difference between a rule that checks one line and a rule that checks a small window of lines?

3. Why does attaching a severity level to a comment matter more as a rule set grows?

4. What could go wrong if a single rule is allowed to crash the entire review instead of being isolated?

5. Why does reviewing only added lines instead of the whole file reduce noise for the pull request author?

---

## 19. Summary

A code review agent comes down to two steps done carefully: parse the diff so every line has a correct file and line number then run specific rule checks against every added line.

This project built both steps by hand from a diff parser that tracks line numbers correctly through a rule engine that catches null comparisons unchecked divisions missing bounds checks and quadratic loops.

Severity tags a false positive filter and a markdown report turn a raw list of matches into something a team can actually act on the same shape production tools scale up with bigger rule sets and smarter parsing.

None of this replaces a human reviewer judgment about whether a change makes sense. It replaces the tedious repetitive part of a review that is most likely to get skipped when a reviewer is busy.

