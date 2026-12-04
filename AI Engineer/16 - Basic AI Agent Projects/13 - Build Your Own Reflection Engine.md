# Build Your Own Reflection Engine

*AI Engineer › Basic AI Agent Projects* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-project/build-your-own-reflection-engine

Ask a model to write something once and you get whatever came out first typos missed requirements and all. Ask it to check its own work before handing it back and the answer usually gets noticeably better.

A reflection engine is that second step made explicit and repeatable. It drafts an answer critiques the draft against the original goal and revises it looping a bounded number of times instead of settling for the first attempt.

This project builds a small reflection engine that drafts critiques and revises a piece of text stopping either when the critique comes back clean or when it runs out of revision passes.

By the end you will have a ReflectionEngine with three clear steps draft critique revise a hard cap on how many times it can loop and a real sense of why that cap is a design decision not an afterthought.

![An original goal produces a first draft that is critiqued against that goal. If issues are found the draft is revised and critiqued again and once no issues remain or the pass budget runs out the final answer is returned](images/build-your-own-reflection-engine/1786049053616-833307801.png)

*What this project builds: draft critique revise repeat until clean or out of passes.*

---

## 1. Real-World Story and the Problem It Solves

> 💡 **Real-world example**
> 
> A marketing agent is asked to write a short product description that mentions battery life and bluetooth range.
> 
> Its first draft reads well but only mentions battery life the bluetooth range requirement quietly got dropped.
> 
> A reflection engine catches that gap by comparing the draft against the original goal then rewrites the draft to include what was missing before anyone downstream ever sees the incomplete version.

Without that check the missing requirement ships as-is and someone finds out only after reading the final answer.

With reflection the fix happens automatically before the answer is ever returned.

The same pattern shows up anywhere a first attempt is likely to miss something specific: a support reply that forgets to mention a refund policy or a code change that skips a requested edge case.

---

## 2. Core Concepts

A reflection engine is built from a small set of ideas and almost every self-checking agent is some combination of these.

The draft is the agent's first honest attempt. It is produced without any self-checking yet so it can contain gaps errors or missed requirements.

The critique compares that draft against the original goal not against some abstract notion of quality. It should return specific concrete issues not a vague pass or fail.

A revision is an updated draft that addresses whatever the critique found. It is not a rewrite from scratch it targets the specific gaps that were flagged.

None of this works without a limit. A pass budget caps how many times the engine will critique and revise before it returns whatever it has clean or not.

- Draft: the first attempt at the goal produced without any self-checking.
- Critique: a comparison between the draft and the original goal producing a list of specific issues.
- Revision: an updated draft that targets the issues the critique found.
- Max passes: a hard limit on how many critique-and-revise cycles the engine will run.
- Stopping condition: the loop ends on a clean critique or on an empty pass budget whichever comes first.
- Self-consistency: running the critique more than once and trusting an issue only if repeated passes agree on it.

### 2.1 Comparing a draft against the goal not against itself

![The original goal and the current draft both feed into a comparison. If the draft matches the goal it is marked clean otherwise the comparison lists the specific gaps found](images/build-your-own-reflection-engine/1786049055993-536547536.png)

*The critique always checks the draft against the goal never against the draft alone.*

### 2.2 Self-consistency: catching issues a single pass misses

![The same draft is critiqued twice in pass A and pass B. If both passes agree on an issue it is trusted if they disagree it is flagged for a closer look instead of being silently accepted or dropped](images/build-your-own-reflection-engine/1786049057587-456527848.png)

*Two independent critique passes catch what one pass alone sometimes misses.*

```python
def draft(goal_keywords):
    return "This laptop bag is durable and lightweight."


def critique(text, goal_keywords):
    missing = [kw for kw in goal_keywords if kw.lower() not in text.lower()]
    return missing


def revise(text, missing_keywords):
    if not missing_keywords:
        return text
    extra = " It also has " + " and ".join(missing_keywords) + "."
    return text + extra


if __name__ == "__main__":
    goal_keywords = ["water resistant", "laptop sleeve"]
    first_draft = draft(goal_keywords)
    missing = critique(first_draft, goal_keywords)
    print("draft:", first_draft)
    print("missing:", missing)

    revised = revise(first_draft, missing)
    print("revised:", revised)
    print("missing after revision:", critique(revised, goal_keywords))

# Output:
# draft: This laptop bag is durable and lightweight.
# missing: ['water resistant', 'laptop sleeve']
# revised: This laptop bag is durable and lightweight. It also has water resistant and laptop sleeve.
# missing after revision: []

```

---

## 3. How It Works

### 3.1 The revision loop step by step

> 💡 **Step-by-step workflow**
> 
> - Produce a first draft from the goal.
> - Critique that draft against the goal listing any specific issues.
> - If there are no issues return the draft as final.
> - If there are issues revise the draft to address them.
> - Critique the revised draft again.
> - Repeat until the critique is clean or the revision pass budget runs out.

![A draft is compared to the goal. If it meets the goal it is returned otherwise specific issues are listed and the draft is revised then checked against the remaining revision pass budget before looping back to the comparison step](images/build-your-own-reflection-engine/1786049059251-385710790.png)

*The loop always ends either on a clean critique or on an empty pass budget.*

### 3.2 Deciding when to stop revising

A clean critique is the easy stopping case there is nothing left to fix. The harder cases are what to do when the critique never comes back clean.

The pass budget handles the obvious one: once max passes is hit the loop returns the best draft it has instead of continuing forever.

A less obvious case is a draft that stops changing between passes. If a revision produces the exact same text as before another pass will not help either so it is worth stopping early instead of burning the rest of the budget.

```python
def critique(text, required):
    return [kw for kw in required if kw not in text.lower()]


def revise(text, missing):
    if not missing:
        return text
    return text + " " + " ".join(f"[{kw}]" for kw in missing)


def should_stop(issues, pass_num, max_passes, prev_draft, draft):
    if not issues:
        return True, "no issues found"
    if pass_num >= max_passes:
        return True, "max passes reached"
    if draft == prev_draft:
        return True, "revision made no change"
    return False, "continue revising"


if __name__ == "__main__":
    required = ["battery", "warranty"]
    draft_text = "This device is fast."
    prev = None
    for pass_num in range(1, 4):
        issues = critique(draft_text, required)
        stop, reason = should_stop(issues, pass_num, 3, prev, draft_text)
        print(f"pass {pass_num}: issues={issues} stop={stop} reason={reason}")
        if stop:
            break
        prev = draft_text
        draft_text = revise(draft_text, issues)
    print("final draft:", draft_text)

# Output:
# pass 1: issues=['battery', 'warranty'] stop=False reason=continue revising
# pass 2: issues=[] stop=True reason=no issues found
# final draft: This device is fast. [battery] [warranty]

```

---

## 4. Architecture and System Design

### 4.1 Architecture diagram

![A task goal feeds a reflection engine that owns a drafter a critique function and a loop guard that enforces max passes and writes every pass to a pass log](images/build-your-own-reflection-engine/1786049062668-471395425.png)

*The loop guard sits between the engine and every revision pass not just the last one.*

### 4.2 Preventing infinite revision loops

A max passes cap stops the obvious runaway case a critique that can never be satisfied. It does not catch a subtler failure: revisions that oscillate between the same two drafts forever each one undoing the other's fix.

That happens more than it sounds like it should. A revise step that trades one issue for another back and forth can burn an entire pass budget without ever making real progress.

The fix is to remember every draft the loop has already seen. If a revision produces a draft that showed up earlier in the same run stop immediately instead of waiting for the pass budget to run out.

```python
class RevisionLoopGuard:
    """Prevents a reflection loop from running forever by capping passes
    and detecting when revisions start oscillating between two drafts."""

    def __init__(self, max_passes=5):
        self.max_passes = max_passes
        self.seen_drafts = []

    def should_continue(self, draft, pass_num):
        if pass_num > self.max_passes:
            return False, "max passes exceeded"
        if draft in self.seen_drafts:
            return False, "draft repeated, oscillation detected"
        self.seen_drafts.append(draft)
        return True, "continue"


if __name__ == "__main__":
    guard = RevisionLoopGuard(max_passes=4)
    # Simulate a revise step that oscillates between two drafts forever.
    drafts = ["draft A", "draft B", "draft A", "draft B", "draft A"]

    for pass_num, draft in enumerate(drafts, start=1):
        keep_going, reason = guard.should_continue(draft, pass_num)
        print(f"pass {pass_num}: draft={draft!r} continue={keep_going} reason={reason}")
        if not keep_going:
            break

# Output:
# pass 1: draft='draft A' continue=True reason=continue
# pass 2: draft='draft B' continue=True reason=continue
# pass 3: draft='draft A' continue=False reason=draft repeated, oscillation detected

```

---

## 5. Examples

> 💡 **Real-world production example**
> 
> A coding agent writes a function then critiques its own output by running the project's tests against it.
> 
> If a test fails the failure message becomes the critique specific enough to point at exactly which behavior is wrong and the agent revises the function to address it.
> 
> The loop stops the moment every test passes or after a fixed number of revision attempts whichever comes first.

A writing assistant checking a draft against a style guide runs the same shape just with a different critique function one that checks tone and formatting instead of test results.

A research summarizer that checks its own summary against the source document for unsupported claims is doing the same thing again draft critique revise.

None of these examples need a different engine underneath. They need the same three steps wired up with a critique function suited to the task.

---

## 6. Code Implementation

This section builds the engine from scratch in two layers: a ReflectionEngine class with separate draft critique and revise methods then a run loop that ties them together under a pass cap.

Keeping the three methods separate makes each one easy to test and easy to swap out later for example replacing critique with a real model call.

Every example in this section is shown exactly as tested including the printed output.

The class below wraps one draft-critique-revise cycle without looping yet so each piece can be inspected on its own first.

```python
class ReflectionEngine:
    """Wraps a draft/critique/revise cycle as three separate steps, so
    each one stays testable and swappable on its own."""

    def __init__(self, required_keywords, max_words=40):
        self.required_keywords = required_keywords
        self.max_words = max_words

    def draft(self, goal):
        return ("This wireless mouse is compact and comfortable for "
                 "long sessions.")

    def critique(self, text):
        issues = []
        missing = [kw for kw in self.required_keywords if kw.lower() not in text.lower()]
        if missing:
            issues.append(f"missing required keywords: {', '.join(missing)}")
        word_count = len(text.split())
        if word_count > self.max_words:
            issues.append(f"draft is {word_count} words, keep it under {self.max_words}")
        return issues, missing

    def revise(self, text, missing_keywords):
        if not missing_keywords:
            return text
        addition = " It also has " + " and ".join(missing_keywords) + "."
        return text + addition


if __name__ == "__main__":
    engine = ReflectionEngine(required_keywords=["battery life", "DPI range"])
    draft = engine.draft("product description for a wireless mouse")
    issues, missing = engine.critique(draft)

    print("draft:", draft)
    print("issues:", issues)

    revised = engine.revise(draft, missing)
    print("revised:", revised)
    print("issues after revision:", engine.critique(revised)[0])

# Output:
# draft: This wireless mouse is compact and comfortable for long sessions.
# issues: ['missing required keywords: battery life, DPI range']
# revised: This wireless mouse is compact and comfortable for long sessions. It also has battery life and DPI range.
# issues after revision: []

```

One call to revise was enough to clear both missing keywords and the second critique confirms it an empty issues list.

A single cycle is not a loop yet. The run method below repeats draft critique and revise under a fixed pass cap stopping the moment the critique comes back clean.

```python
class ReflectionEngine:
    def __init__(self, required_keywords, max_words=40, max_passes=3):
        self.required_keywords = required_keywords
        self.max_words = max_words
        self.max_passes = max_passes

    def draft(self, goal):
        return ("This wireless mouse is compact and comfortable for "
                 "long sessions.")

    def critique(self, text):
        issues = []
        missing = [kw for kw in self.required_keywords if kw.lower() not in text.lower()]
        if missing:
            issues.append(f"missing required keywords: {', '.join(missing)}")
        word_count = len(text.split())
        if word_count > self.max_words:
            issues.append(f"draft is {word_count} words, keep it under {self.max_words}")
        return issues, missing

    def revise(self, text, missing_keywords):
        if not missing_keywords:
            return text
        addition = " It also has " + " and ".join(missing_keywords) + "."
        return text + addition

    def run(self, goal):
        draft = self.draft(goal)
        log = [f"pass 0 draft: {draft}"]
        for pass_num in range(1, self.max_passes + 1):
            issues, missing = self.critique(draft)
            if not issues:
                log.append(f"pass {pass_num}: no issues, stopping")
                return draft, log
            log.append(f"pass {pass_num} issues: {issues}")
            draft = self.revise(draft, missing)
            log.append(f"pass {pass_num} revised draft: {draft}")
        log.append("reached max passes without a clean draft")
        return draft, log


if __name__ == "__main__":
    engine = ReflectionEngine(required_keywords=["battery life", "DPI range"], max_passes=3)
    final_draft, log = engine.run("product description for a wireless mouse")
    for line in log:
        print(line)
    print()
    print("final draft:", final_draft)

# Output:
# pass 0 draft: This wireless mouse is compact and comfortable for long sessions.
# pass 1 issues: ['missing required keywords: battery life, DPI range']
# pass 1 revised draft: This wireless mouse is compact and comfortable for long sessions. It also has battery life and DPI range.
# pass 2: no issues, stopping
#
# final draft: This wireless mouse is compact and comfortable for long sessions. It also has battery life and DPI range.

```

Out of a budget of three passes one was enough. The loop stopped as soon as the critique came back clean instead of burning the rest of the budget.

A flat issues list treats every draft as either broken or fine. The extension below scores a draft instead that matters once you want to keep the best attempt even when none of them are perfect.

### 6.1 Going further: scoring drafts instead of a flat pass or fail

```python
def score_draft(text, required_keywords, max_words=40):
    """Returns a 0-100 quality score instead of a flat pass/fail, so
    revisions can be compared and the best one kept even if none are perfect."""
    found = [kw for kw in required_keywords if kw.lower() in text.lower()]
    keyword_score = 100 * len(found) / len(required_keywords)

    word_count = len(text.split())
    length_penalty = max(0, word_count - max_words) * 2

    return max(0, round(keyword_score - length_penalty))


if __name__ == "__main__":
    required = ["battery life", "DPI range", "wireless"]
    drafts = [
        "This mouse is compact.",
        "This mouse is compact and wireless with great battery life.",
        "This mouse is compact and wireless with great battery life and a wide DPI range.",
    ]

    best_draft, best_score = None, -1
    for i, d in enumerate(drafts, start=1):
        s = score_draft(d, required)
        print(f"draft {i}: score={s} text={d!r}")
        if s > best_score:
            best_draft, best_score = d, s

    print()
    print("best draft:", best_draft, "score:", best_score)

# Output:
# draft 1: score=0 text='This mouse is compact.'
# draft 2: score=67 text='This mouse is compact and wireless with great battery life.'
# draft 3: score=100 text='This mouse is compact and wireless with great battery life and a wide DPI range.'
#
# best draft: This mouse is compact and wireless with great battery life and a wide DPI range. score: 100

```

### 6.2 Tracking what changed between revisions

![A goal plus its required keywords feeds ReflectionEngine.run that calls draft critique and revise in a loop writing every pass to a pass log](images/build-your-own-reflection-engine/1786049064340-348475607.png)

*The three methods stay independent the run loop is the only piece that ties them together.*

```python
def critique(text, required_keywords):
    return [kw for kw in required_keywords if kw.lower() not in text.lower()]


def revise(text, missing_keywords):
    if not missing_keywords:
        return text
    return text + " It also covers " + " and ".join(missing_keywords) + "."


def diff_issues(before, after):
    resolved = [kw for kw in before if kw not in after]
    still_open = [kw for kw in before if kw in after]
    return resolved, still_open


if __name__ == "__main__":
    required = ["battery life", "warranty", "weight"]
    draft = "This laptop is thin and fast."

    before_issues = critique(draft, required)
    revised = revise(draft, before_issues)
    after_issues = critique(revised, required)

    resolved, still_open = diff_issues(before_issues, after_issues)
    print("issues before:", before_issues)
    print("issues after:", after_issues)
    print("resolved this pass:", resolved)
    print("still open:", still_open)

# Output:
# issues before: ['battery life', 'warranty', 'weight']
# issues after: []
# resolved this pass: ['battery life', 'warranty', 'weight']
# still open: []

```

---

## 7. Testing Your Code

A reflection engine is easy to test because every piece is a plain function with an obvious checkable outcome.

The tests below check three things: the critique correctly flags a missing keyword a revision actually adds it and the full loop both converges within its budget and respects that budget when convergence is impossible.

None of these tests need a real model. They only need the engine and a couple of small fake goals built for the test.

```python
def critique(text, required_keywords, max_words=40):
    issues = []
    missing = [kw for kw in required_keywords if kw.lower() not in text.lower()]
    if missing:
        issues.append(f"missing required keywords: {', '.join(missing)}")
    if len(text.split()) > max_words:
        issues.append("draft too long")
    return issues, missing


def revise(text, missing_keywords):
    if not missing_keywords:
        return text
    return text + " It also covers " + " and ".join(missing_keywords) + "."


def run_reflection(goal_text, required_keywords, max_passes=3, max_words=40):
    draft = goal_text
    for pass_num in range(1, max_passes + 1):
        issues, missing = critique(draft, required_keywords, max_words)
        if not issues:
            return draft, pass_num - 1
        draft = revise(draft, missing)
    return draft, max_passes


def test_critique_flags_missing_keyword():
    issues, missing = critique("A fast laptop.", ["battery life"])
    assert missing == ["battery life"]
    assert len(issues) == 1


def test_revise_adds_missing_keyword():
    revised = revise("A fast laptop.", ["battery life"])
    assert "battery life" in revised.lower()


def test_run_reflection_converges_within_budget():
    final_draft, passes_used = run_reflection("A fast laptop.", ["battery life", "warranty"], max_passes=3)
    issues, _ = critique(final_draft, ["battery life", "warranty"])
    assert issues == []
    assert passes_used <= 3


def test_run_reflection_respects_max_passes():
    # No required keywords, but the length limit is impossible to satisfy
    # since revise() never shortens text, so this must exhaust max_passes.
    final_draft, passes_used = run_reflection(
        "This laptop is fast, light, and built for long work sessions.",
        [], max_passes=2, max_words=3,
    )
    assert passes_used == 2


if __name__ == "__main__":
    test_critique_flags_missing_keyword()
    test_revise_adds_missing_keyword()
    test_run_reflection_converges_within_budget()
    test_run_reflection_respects_max_passes()
    print("all tests passed")

# Output:
# all tests passed

```

---

## 8. Libraries and Ecosystem

| Library | What it gives you | When to reach for it |
|---|---|---|
| LangGraph | A built-in reflection pattern a loop node that critiques and revises with tracked state | Production agents that need a traceable resumable reflection loop |
| DSPy | Programmatic prompt optimization that can learn a better critique step from examples | Tuning a critique function against real graded examples instead of hand-written rules |
| Reflexion (paper implementations) | A published architecture for self-reflection with an episodic memory of past critiques | Research-style agents that need to remember what past critiques found not just the last one |
| LangChain | Chains and output parsers that make it easy to wire draft critique and revise as separate calls | Quickly prototyping a reflection loop before building a custom engine |

---

## 9. Advantages and Limitations

| Aspect | Advantage | Limitation |
|---|---|---|
| Output quality | Catches missed requirements before the answer ever reaches the user | A weak critique function misses the same things a weak draft does |
| Cost | Each revision pass meaningfully improves the answer instead of guessing blind | Every pass is another model call cost scales with max passes |
| Predictability | A hard pass cap guarantees the loop always terminates | A cap set too low can cut off a draft that was one pass away from clean |

---

## 10. Best Practices

- Make the critique specific a list of concrete issues works far better than a single pass or fail score.
- Always cap the number of revision passes an agent that keeps revising forever never returns an answer.
- Keep the critique and the draft as separate steps so either one can be swapped or improved on its own.
- Return the best draft seen so far if the pass budget runs out not nothing at all.
- Detect a draft that stops changing between passes and stop early instead of wasting the rest of the budget.
- Log every pass including the issues found and whether a revision actually resolved them.

---

## 11. Common Mistakes and How to Avoid Them

Most reflection engine bugs come from treating the critique as an afterthought instead of the piece that actually decides whether revision happens at all.

| Mistake | Why it hurts | Fix |
|---|---|---|
| Critiquing with a single yes or no score | The revision step has nothing concrete to act on | Return a list of specific issues as shown in section 6 |
| No cap on revision passes | A draft that can never fully satisfy the critique loops forever | Set a max_passes limit and return the last draft once it is hit as shown in section 3 |
| Never checking for oscillating drafts | A revision can trade one issue for another indefinitely without the pass cap ever kicking in soon enough | Track seen drafts and stop early on a repeat as shown in section 4 |

---

## 12. Real Company Usage

Coding agents that write a function and then run its own tests before responding are running exactly this loop: draft the code critique it against the tests revise repeat.

Writing assistants that check a draft against a style guide before showing it to the user use the same shape just with a different critique function checking tone and formatting instead of test results.

---

## 13. Hands-on Project: Build and Extend It

Build the ReflectionEngine class and its run loop from section 6 first and confirm your output matches what is shown above before extending it.

- Add the numeric scoring function from section 6.1 and keep the best-scoring draft across all passes not just the last one.
- Add the oscillation guard from section 4.2 and confirm it stops a deliberately looping revise function early.
- Make the revise function call a real model instead of appending a fixed sentence.
- Track and print how many passes each run actually needed not just the final draft.
- Add a second required check like a specific tone or a call to action and confirm the critique catches it.
- Log every pass in the structured JSON format from section 14 and grep the log for runs that hit max passes.

![A base reflection engine is extended in four directions: a numeric quality score oscillation detection a real model critique call and a per-pass issue diff](images/build-your-own-reflection-engine/1786049066487-7344976.png)

*Each extension is independent add them one at a time and test after each.*

---

## 14. Production Tips and Debugging

Structured logs are the difference between debugging a stuck reflection loop in five minutes and re-running it with print statements sprinkled in.

Log the pass number the issue count the issues themselves and the action taken as one JSON line per event. That format is easy to search and easy to ship to any log aggregator.

When a loop hits max passes in production the issue list from the final pass is usually the fastest way to tell whether the critique rules are too strict or the draft step genuinely cannot satisfy the goal.

```python
import json


def log_reflection_event(pass_num, issues, action):
    """Emits one structured JSON line per reflection pass, so a stuck
    loop or a bad critique rule shows up in logs instead of just output."""
    record = {
        "pass": pass_num,
        "issue_count": len(issues),
        "issues": issues,
        "action": action,
        "ts": 1732000000,  # fixed for deterministic output in this demo
    }
    print(json.dumps(record))


if __name__ == "__main__":
    log_reflection_event(1, ["missing required keywords: battery life"], "revise")
    log_reflection_event(2, [], "stop: no issues")
    log_reflection_event(3, ["missing required keywords: warranty"], "stop: max passes reached")

# Output:
# {"pass": 1, "issue_count": 1, "issues": ["missing required keywords: battery life"], "action": "revise", "ts": 1732000000}
# {"pass": 2, "issue_count": 0, "issues": [], "action": "stop: no issues", "ts": 1732000000}
# {"pass": 3, "issue_count": 1, "issues": ["missing required keywords: warranty"], "action": "stop: max passes reached", "ts": 1732000000}

```

---

## 15. Performance at Scale

A single reflection loop running one draft at a time is fine for one user. A platform running thousands of independent reflection tasks at once needs a way to spread that work across a fixed pool of workers.

Each reflection run is independent of every other one so this scales by batching run a fixed number of instances at a time and pull the next one as soon as a worker frees up.

```python
from collections import deque


def run_many_reflections(goal_ids, worker_count):
    """Simulates running many independent reflection loops across a fixed
    pool of workers, batching so at most worker_count run at once."""
    queue = deque(goal_ids)
    batches = []
    while queue:
        batch = [queue.popleft() for _ in range(min(worker_count, len(queue)))]
        batches.append(batch)
    return batches


if __name__ == "__main__":
    goal_ids = [f"goal_{i}" for i in range(1, 8)]
    batches = run_many_reflections(goal_ids, worker_count=3)

    for i, batch in enumerate(batches, start=1):
        print(f"batch {i}: {batch}")

# Output:
# batch 1: ['goal_1', 'goal_2', 'goal_3']
# batch 2: ['goal_4', 'goal_5', 'goal_6']
# batch 3: ['goal_7']

```

![Many independent reflection goals sit in a queue a worker pool pulls from that queue each worker runs its own engine instance and every instance writes its results to a shared results store](images/build-your-own-reflection-engine/1786049068442-30814334.png)

*Each engine instance stays independent only the results store is shared.*

---

## 16. Frequently Asked Questions

Q: Is this just running the same prompt twice?

A: No the critique step is a different narrower task checking specific requirements not generating new content. That separation is what makes the issues it finds concrete enough to act on.

Q: What happens if the critique never comes back clean?

A: The loop stops once max_passes is hit and returns the best draft it produced as shown in section 3 and section 6. It never runs forever.

Q: Does the critique need to be a language model call?

A: Not always. Section 6's critique is plain rule-based Python checking keywords and length. A real system often mixes both cheap rule-based checks for the easy cases and a model call for judgment calls.

Q: Why bother detecting oscillating drafts if there is already a max passes cap?

A: The cap still stops the loop eventually but an oscillation guard catches the wasted passes early as shown in section 4.2 instead of burning the whole budget on a revision that was never going to converge.

Q: How is self-consistency from section 2.2 different from just running the critique once?

A: A single critique pass can miss an issue or flag a false one. Running the critique twice and only trusting issues both passes agree on catches mistakes a lone pass would let through.

---

## 17. Quick Reference

The table below is a fast lookup for the core pieces built in this project useful when wiring a reflection loop into a bigger agent.

| Piece | Role |
|---|---|
| ReflectionEngine.draft(goal) | Produces the first attempt at the goal no self-checking yet |
| ReflectionEngine.critique(text) | Compares the draft against the goal returns a specific issues list |
| ReflectionEngine.revise(text missing) | Produces an updated draft that targets the flagged issues |
| ReflectionEngine.run(goal) | Loops draft critique and revise under a max_passes cap |
| RevisionLoopGuard | Stops the loop early if a draft repeats catching oscillation before the pass cap does |
| score_draft(text required) | Scores a draft 0 to 100 instead of a flat pass or fail |

---

## 18. Self-Check: Test Your Understanding

1. Explain in one sentence why the critique step needs to compare the draft against the goal instead of some general notion of quality.

2. Walk through what happens step by step when the section 6 run loop hits a draft that is already clean on pass 1.

3. Describe what could go wrong if a reflection engine had no cap on revision passes.

4. Explain why detecting a repeated draft as in section 4.2 catches problems a plain pass cap would eventually catch anyway and why catching it earlier still matters.

5. Describe a real task from your own work that could use a reflection loop and name one concrete thing its critique step would need to check.

---

## 19. Summary

A reflection engine is draft critique revise repeat with a hard cap so the loop always ends.

The critique step is what makes the whole thing work: specific concrete issues give the revision step something real to act on instead of a vague sense that something is wrong.

The pass cap and the oscillation guard both exist for the same reason to guarantee the loop terminates and returns something useful even when the draft never becomes perfectly clean.

That small loop is what separates an agent that hands back its first guess from one that actually checks its own work before you see it.

