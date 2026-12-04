# Build Your Own Prompt Engineering Framework

*AI Engineer › Basic AI Agent Projects* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-project/build-your-own-prompt-engineering-framework

Most codebases end up with the same prompt copy-pasted into five different files each one slightly different from the others because someone tweaked one copy and forgot the rest.

Nobody tests a raw string. Nobody versions a raw string. When a prompt starts producing worse answers there is no way to tell whether it changed or which of the five copies actually changed.

This project builds a small framework that treats prompts like real code: a template with named placeholders filled in at call time registered under a name and version and testable before it ships.

By the end you will have a PromptTemplate class a PromptRegistry that stores every version and a set of tests that catch a broken template before any caller ever sees it.

![A versioned prompt template with placeholders has its variables filled in at call time producing the final prompt that actually gets sent to the model](images/build-your-own-prompt-engineering-framework/1786046495574-285691338.png)

*What this project builds: templates in filled prompts out.*

---

## 1. Real-World Story and the Problem It Solves

> 💡 **Real-world example**
> 
> A team has a summarization prompt hardcoded in three different route handlers. One engineer improves the wording in the checkout support route to fix a bug where summaries ran too long.
> 
> The other two copies never get updated since nobody remembered they existed. Two months later someone files a bug about inconsistent summary lengths across features and it takes an afternoon just to find all three copies.
> 
> A shared named template would have made this a one-line fix applied everywhere it is used the moment it was fixed once.

The fix is not writing better prompts. It is giving prompts a home so they can be reused versioned and tested instead of copied by hand every time.

This is the same lesson every codebase eventually learns about magic strings and duplicated logic just applied to the text that gets sent to a model instead of to application code.

The rest of this project builds that home: a template class a registry to store versions and a way to test a template before trusting it in production.

---

## 2. Core Concepts

A prompt engineering framework does not need to be complicated. It needs four ideas applied consistently: templates variables versions and tests.

A template is a prompt string with named placeholders instead of hardcoded values. The placeholders get filled in with real data only when the prompt is actually needed.

A variable is one of those placeholders. A template can list exactly which variables it needs that makes it possible to check that all of them were supplied before rendering.

A version is a labeled snapshot of a template. When wording changes a new version gets registered instead of the old one being edited in place so existing callers keep working.

A test case pairs a set of sample variables with an expected result so a broken template gets caught before it reaches a real user.

- Template: a prompt string with named placeholders like {city} or {max_words} filled in with real values at call time.
- Variable: one placeholder in a template collected from the template text itself instead of tracked by hand.
- Versioning: a labeled snapshot of a template like v1 or v2 so a wording change does not silently break every caller.
- Prompt testing: sample variables plus an expected outcome run against a template before it ships.
- Few-shot examples: sample input and output pairs included inside a prompt to show the model the pattern to follow.
- System vs user prompt: a system prompt sets the model's role and rules once while a user prompt carries the specific request each time.

### 2.1 Anatomy of a template

![A raw template string is parsed for placeholders producing a set of required variables. If every variable is provided the template renders; otherwise it raises a missing variable error](images/build-your-own-prompt-engineering-framework/1786046498468-216865655.png)

*A template knows its own variables before it ever renders.*

### 2.2 Versioning a template

![One template name can have several versions registered under it. A caller can ask for a specific version or fall back to whichever version is marked latest](images/build-your-own-prompt-engineering-framework/1786046500481-844892222.png)

*The name stays fixed. The version is what changes over time.*

```python
def render(template, **kwargs):
    """Fill a template's placeholders with real values, all at once."""
    return template.format(**kwargs)


if __name__ == "__main__":
    template = "Translate '{text}' into {language}."
    prompt = render(template, text="good morning", language="French")
    print(prompt)

# Output:
# Translate 'good morning' into French.

```

---

## 3. How It Works

### 3.1 Rendering a template step by step

> 💡 **Step-by-step workflow**
> 
> - Define a template with named placeholders instead of a raw string.
> - Collect the real values for those placeholders at call time.
> - Check that every required variable was actually supplied.
> - If something is missing raise a clear error instead of rendering a broken prompt.
> - If everything is present substitute the values in and send the result to the model.

![A template and its variables are defined values are collected at call time and required variables are validated. A missing variable raises a clear error; otherwise the template renders and the prompt is sent to the model](images/build-your-own-prompt-engineering-framework/1786046502127-281282861.png)

*Validation happens before rendering not after.*

### 3.2 Versioning prompts over time

A template rarely stays the same forever. Wording gets tuned examples get added instructions get sharpened as a team learns what actually works.

The mistake is editing the existing template in place. Every caller of that template changes behavior at the same instant with no way to compare the old wording against the new one.

Registering a new version instead keeps the old one intact. Callers can be moved over deliberately one at a time and a bad change can be rolled back by simply pointing back at the previous version.

```python
PROMPT_VERSIONS = {
    "v1": "Summarize this article in one sentence: {article}",
    "v2": "Write a one sentence summary of this article, focused on the main takeaway: {article}",
}


def render_version(version, **kwargs):
    """Render a template by name and version, instead of editing text in place."""
    template = PROMPT_VERSIONS[version]
    return template.format(**kwargs)


if __name__ == "__main__":
    article = "A local hospital opens a new wing dedicated to pediatric care."

    print("v1:", render_version("v1", article=article))
    print("v2:", render_version("v2", article=article))

# Output:
# v1: Summarize this article in one sentence: A local hospital opens a new wing dedicated to pediatric care.
# v2: Write a one sentence summary of this article, focused on the main takeaway: A local hospital opens a new wing dedicated to pediatric care.

```

---

## 4. Architecture and System Design

### 4.1 Architecture diagram

![Application code calls into a prompt registry holding versioned templates. A variable validator checks each render a test suite gates deployment and only prompts that pass their tests reach the language model](images/build-your-own-prompt-engineering-framework/1786046503878-224163253.png)

*Templates validation and tests sit between application code and the model.*

### 4.2 Validating required variables

The riskiest moment in this whole system is the boundary where application data becomes prompt text. Get that wrong and the model receives a broken instruction with no warning.

A template should refuse to render if a required variable is missing and it should also refuse if the caller passed in a variable the template never asked for.

Both checks are cheap and both catch a real class of bug: a typo in a variable name a renamed field upstream or a template that changed but a caller that did not.

```python
import re


def required_variables(template):
    """Find every {placeholder} name used inside a template string."""
    return set(re.findall(r"\{(\w+)\}", template))


def safe_render(template, **kwargs):
    """Render only if the caller supplied exactly the variables the template needs."""
    needed = required_variables(template)
    missing = needed - kwargs.keys()
    if missing:
        raise ValueError(f"missing variables: {sorted(missing)}")
    extra = kwargs.keys() - needed
    if extra:
        raise ValueError(f"unexpected variables: {sorted(extra)}")
    return template.format(**kwargs)


if __name__ == "__main__":
    template = "Hello {name}, your order {order_id} has shipped."

    print(safe_render(template, name="Priya", order_id="A1029"))

    try:
        safe_render(template, name="Priya")
    except ValueError as exc:
        print("caught:", exc)

    try:
        safe_render(template, name="Priya", order_id="A1029", extra_field="oops")
    except ValueError as exc:
        print("caught:", exc)

# Output:
# Hello Priya, your order A1029 has shipped.
# caught: missing variables: ['order_id']
# caught: unexpected variables: ['extra_field']

```

---

## 5. Examples

> 💡 **Real-world production example**
> 
> A support platform renders a "ticket_reply" template dozens of times a minute with the tone issue type and days-open filled in per ticket. Support leads noticed replies felt too formal for simple issues.
> 
> Instead of editing the live template the team registered ticket_reply v4 softened the tone and ran the existing test cases against it before switching any traffic over.
> 
> Half the routes moved to v4 immediately. The other half stayed on v3 for a week giving support leads a chance to compare tone side by side before finishing the rollout.

The same pattern shows up anywhere a team runs more than one AI feature: a classification prompt a summarization prompt a reply-drafting prompt each with its own name and its own version history.

None of these examples need a database or a dedicated service to get started. A Python dictionary and a handful of test cases cover most teams for a long time.

What matters is the discipline of naming versioning and testing not the storage mechanism. The storage can grow later; the habits should start on day one.

---

## 6. Code Implementation

The first piece is a single template. It knows its own variables and refuses to render if any are missing instead of silently producing a broken prompt.

```python
import re


class PromptTemplate:
    """A named, versioned prompt with placeholders, filled in at call time
    instead of being pasted as a raw string wherever it's needed."""

    def __init__(self, name, template, version="v1"):
        self.name = name
        self.template = template
        self.version = version
        self.variables = set(re.findall(r"\{(\w+)\}", template))

    def render(self, **kwargs):
        missing = self.variables - kwargs.keys()
        if missing:
            raise ValueError(f"'{self.name}' ({self.version}) missing variables: {sorted(missing)}")
        return self.template.format(**kwargs)


if __name__ == "__main__":
    ticket_reply = PromptTemplate(
        name="ticket_reply",
        template="Write a {tone} reply to a customer whose {issue} is still unresolved after {days} days.",
        version="v1",
    )

    prompt = ticket_reply.render(tone="polite", issue="refund request", days=5)
    print(prompt)
    print("variables:", sorted(ticket_reply.variables))
    print("name/version:", ticket_reply.name, ticket_reply.version)

# Output:
# Write a polite reply to a customer whose refund request is still unresolved after 5 days.
# variables: ['days', 'issue', 'tone']
# name/version: ticket_reply v1

```

One template alone still needs a home. A registry stores every template by name and version so callers ask for a template by a stable name instead of importing a string constant.

```python
import re


class PromptTemplate:
    def __init__(self, name, template, version="v1"):
        self.name = name
        self.template = template
        self.version = version
        self.variables = set(re.findall(r"\{(\w+)\}", template))

    def render(self, **kwargs):
        missing = self.variables - kwargs.keys()
        if missing:
            raise ValueError(f"'{self.name}' ({self.version}) missing variables: {sorted(missing)}")
        return self.template.format(**kwargs)


class PromptRegistry:
    """Stores every template by name and version, so a prompt is looked up
    by a stable name instead of being copy-pasted into whichever file needs it."""

    def __init__(self):
        self._templates = {}  # name -> {version -> PromptTemplate}
        self._latest = {}     # name -> latest version string

    def register(self, name, template, version="v1"):
        self._templates.setdefault(name, {})[version] = PromptTemplate(name, template, version)
        self._latest[name] = version

    def get(self, name, version=None):
        version = version or self._latest[name]
        return self._templates[name][version]


if __name__ == "__main__":
    registry = PromptRegistry()

    registry.register("greeting", "Hello {name}, welcome to {product}!", version="v1")
    registry.register("greeting", "Hi {name}! Thanks for trying {product}, let us know if you need help.", version="v2")

    v1_prompt = registry.get("greeting", "v1").render(name="Sam", product="Acme")
    latest_prompt = registry.get("greeting").render(name="Sam", product="Acme")

    print("v1:", v1_prompt)
    print("latest:", latest_prompt)
    print("latest version is:", registry._latest["greeting"])

# Output:
# v1: Hello Sam, welcome to Acme!
# latest: Hi Sam! Thanks for trying Acme, let us know if you need help.
# latest version is: v2

```

The registry alone does not stop a bad template from shipping. It just stores whatever gets registered good or broken.

The two sections below extend the registry with the two habits that actually catch problems early: running test cases automatically and building prompts that include examples instead of instructions alone.

### 6.1 Going further: testing templates automatically

A test case is just a set of variables plus a snippet the rendered output should contain. Running every test case for a template surfaces a broken one before any real call happens.

```python
import re


class PromptTemplate:
    def __init__(self, name, template, version="v1"):
        self.name = name
        self.template = template
        self.version = version
        self.variables = set(re.findall(r"\{(\w+)\}", template))

    def render(self, **kwargs):
        missing = self.variables - kwargs.keys()
        if missing:
            raise ValueError(f"missing variables: {sorted(missing)}")
        return self.template.format(**kwargs)


def run_test_cases(template, cases):
    """Render a template against each test case and report pass or fail,
    catching a broken template before any caller depends on it."""
    results = []
    for case in cases:
        try:
            rendered = template.render(**case["vars"])
            passed = case["expect_contains"] in rendered
        except ValueError:
            passed = False
        results.append(passed)
    return results


if __name__ == "__main__":
    subject_line = PromptTemplate(
        name="subject_line",
        template="Write a short email subject line about {topic} for a {audience} audience.",
        version="v1",
    )

    cases = [
        {"vars": {"topic": "a price drop", "audience": "existing customer"}, "expect_contains": "price drop"},
        {"vars": {"topic": "a new feature", "audience": "trial user"}, "expect_contains": "new feature"},
        {"vars": {"topic": "a price drop"}, "expect_contains": "price drop"},
    ]

    results = run_test_cases(subject_line, cases)
    print("results:", results)
    print("all passed:", all(results))
    print("failures:", results.count(False))

# Output:
# results: [True, True, False]
# all passed: False
# failures: 1

```

### 6.2 Rendering with few-shot examples

Some tasks need more than an instruction to get consistent output. Showing the model a few labeled examples inside the prompt itself often does more than a longer instruction would.

```python
def render_with_examples(instruction, examples, input_text):
    """Build a few-shot prompt: an instruction, a handful of input/output
    examples, then the real input the model should handle the same way."""
    lines = [instruction, ""]
    for ex in examples:
        lines.append(f"Input: {ex['input']}")
        lines.append(f"Output: {ex['output']}")
        lines.append("")
    lines.append(f"Input: {input_text}")
    lines.append("Output:")
    return "\n".join(lines)


if __name__ == "__main__":
    instruction = "Classify each review as positive or negative."
    examples = [
        {"input": "Fast shipping and great quality.", "output": "positive"},
        {"input": "Arrived broken and support never replied.", "output": "negative"},
    ]

    prompt = render_with_examples(instruction, examples, "Works fine, nothing special.")
    print(prompt)

# Output:
# Classify each review as positive or negative.
#
# Input: Fast shipping and great quality.
# Output: positive
#
# Input: Arrived broken and support never replied.
# Output: negative
#
# Input: Works fine, nothing special.
# Output:

```

![A template gets registered into storage keyed by name and version. A later lookup by name and version returns a PromptTemplate instance that is then rendered with real values](images/build-your-own-prompt-engineering-framework/1786046505532-778794374.png)

*Register once look up and render many times.*

---

## 7. Testing Your Code

Testing a prompt framework means testing the same things you would test in any small library: correct output on valid input and a clear error on invalid input.

The tests below cover rendering missing-variable errors variable detection and the fact that two versions of the same template can produce different text.

None of these tests call a real model. They test the template mechanics that is exactly the part a framework like this is responsible for getting right.

```python
import re


class PromptTemplate:
    def __init__(self, name, template, version="v1"):
        self.name = name
        self.template = template
        self.version = version
        self.variables = set(re.findall(r"\{(\w+)\}", template))

    def render(self, **kwargs):
        missing = self.variables - kwargs.keys()
        if missing:
            raise ValueError(f"missing variables: {sorted(missing)}")
        return self.template.format(**kwargs)


def test_render_fills_all_variables():
    t = PromptTemplate("greet", "Hello {name}, welcome to {product}!")
    result = t.render(name="Sam", product="Acme")
    assert result == "Hello Sam, welcome to Acme!", result


def test_render_raises_on_missing_variable():
    t = PromptTemplate("greet", "Hello {name}, welcome to {product}!")
    try:
        t.render(name="Sam")
        assert False, "expected a ValueError"
    except ValueError as exc:
        assert "product" in str(exc)


def test_variables_are_detected_correctly():
    t = PromptTemplate("order", "Order {order_id} for {customer} ships {date}.")
    assert t.variables == {"order_id", "customer", "date"}


def test_two_versions_can_render_differently():
    v1 = PromptTemplate("greet", "Hi {name}.", version="v1")
    v2 = PromptTemplate("greet", "Hello there, {name}!", version="v2")
    assert v1.render(name="Lee") != v2.render(name="Lee")


if __name__ == "__main__":
    tests = [
        test_render_fills_all_variables,
        test_render_raises_on_missing_variable,
        test_variables_are_detected_correctly,
        test_two_versions_can_render_differently,
    ]
    for test in tests:
        test()
        print(f"passed: {test.__name__}")
    print(f"\n{len(tests)} tests passed")

# Output:
# passed: test_render_fills_all_variables
# passed: test_render_raises_on_missing_variable
# passed: test_variables_are_detected_correctly
# passed: test_two_versions_can_render_differently
#
# 4 tests passed

```

---

## 8. Libraries and Ecosystem

| Library | What it gives you | When to reach for it |
|---|---|---|
| Jinja2 | A full templating language with loops and conditionals inside a prompt | Templates that need more than simple variable substitution |
| LangChain PromptTemplate | Ready-made template classes that plug directly into a larger chain | Already building on LangChain and wanting templates that fit in natively |
| PromptLayer | Hosted versioning logging and comparison for prompts across a team | Managing prompts collaboratively without building the tooling in house |
| Guidance | Structured generation with variables loops and constraints woven into the prompt itself | Controlling output format tightly beyond plain text substitution |

---

## 9. Advantages and Limitations

| Aspect | Advantage | Limitation |
|---|---|---|
| Reuse | One template serves every caller so a fix applies everywhere at once | Requires discipline to route every prompt through the registry instead of a shortcut |
| Versioning | Old behavior stays available while a new version rolls out gradually | Old versions pile up over time unless someone prunes them |
| Testing | Catches a broken template before a real user sees it | Test cases only check what someone thought to write; they miss what nobody anticipated |
| Validation | Missing or unexpected variables fail loudly instead of silently | Adds a small amount of overhead to every render call |

---

## 10. Best Practices

- Never let a template render with missing variables. A partially filled prompt is worse than an error since it fails silently.
- Version every template that changes wording instead of editing the existing version in place.
- Keep templates in one registry not scattered across route handlers or services.
- Write at least one test case per template before it ships covering the values it will actually see in production.
- Log the template name and version alongside every render so a bad output can be traced back to exactly what produced it.
- Prune versions that no caller uses anymore instead of letting the registry grow forever.

---

## 11. Common Mistakes and How to Avoid Them

Most of the mistakes below come from treating prompt text as a string instead of as code that deserves the same discipline as anything else in the codebase.

| Mistake | Why it hurts | Fix |
|---|---|---|
| Copy-pasting the same prompt string into multiple files | A fix to one copy never reaches the others | Register one template and call it by name everywhere it is needed |
| Editing a template in place instead of versioning it | Every caller changes behavior at once with no way to roll back | Register a new version and let callers opt in explicitly |
| Building the final prompt with plain string concatenation | Missing a variable produces a broken prompt with no warning | Use a template class that validates all variables before rendering as shown in section 6 |

---

## 12. Real Company Usage

Any product with more than a handful of AI features ends up building something like this usually after the third time a prompt fix has to be copied into multiple places by hand.

Teams running prompt experiments rely on versioning specifically so an A/B test can compare two named versions instead of two ad hoc string edits.

---

## 13. Hands-on Project: Build and Extend It

Build the PromptTemplate and PromptRegistry classes from section 6 first and confirm your output matches what is shown above before extending it.

- Add a diff method that shows what changed in wording between two versions of the same template.
- Load templates from a YAML file instead of registering them in Python code.
- Add a default version pointer so callers can ask for "latest" without naming a specific version.
- Wire run_test_cases into a script that fails a build if any template's test cases do not pass.
- Add a render_with_examples helper to the registry so few-shot templates get the same name and version treatment as plain ones.
- Log every render call with the template name version and a timestamp for later debugging.

![The core prompt framework extends in several directions: a version diff tool loading templates from YAML a latest-version pointer and a CI gate that runs template tests automatically](images/build-your-own-prompt-engineering-framework/1786046507130-69533460.png)

*Four ways to extend the framework built in this project.*

---

## 14. Production Tips and Debugging

When a rendered prompt looks wrong in production the fastest path to an answer is logging the template name version and character count on every render call.

A missing-variable error should log the exact variable names that were missing not just "render failed". That detail is the difference between a five-second fix and a ten-minute search.

Keep the log line separate from the raise. Logging before raising means the context survives even if the caller catches and swallows the exception further up.

```python
import logging
import re

logging.basicConfig(level=logging.INFO, format="%(levelname)s %(message)s")
logger = logging.getLogger("prompts")


class PromptTemplate:
    def __init__(self, name, template, version="v1"):
        self.name = name
        self.template = template
        self.version = version
        self.variables = set(re.findall(r"\{(\w+)\}", template))

    def render(self, **kwargs):
        missing = self.variables - kwargs.keys()
        if missing:
            logger.error("%s (%s) missing variables: %s", self.name, self.version, sorted(missing))
            raise ValueError(f"missing variables: {sorted(missing)}")
        rendered = self.template.format(**kwargs)
        logger.info("rendered %s (%s), %d chars", self.name, self.version, len(rendered))
        return rendered


if __name__ == "__main__":
    reply = PromptTemplate("reply", "Reply to {customer} about {topic}.", version="v3")

    reply.render(customer="Dana", topic="a late delivery")

    try:
        reply.render(customer="Dana")
    except ValueError:
        pass  # already logged with full context above, so it's easy to trace

# Output:
# INFO rendered reply (v3), 36 chars
# ERROR reply (v3) missing variables: ['topic']

```

---

## 15. Performance at Scale

Rendering a template is cheap: it is just a dictionary lookup and a string format call. The cost that actually matters is almost always the model call that happens afterward not the rendering step.

Still a hot path that renders the same template with the same variables repeatedly can skip the formatting work entirely by caching the rendered result.

```python
import re
import time


class PromptTemplate:
    def __init__(self, name, template, version="v1"):
        self.name = name
        self.template = template
        self.version = version
        self.variables = set(re.findall(r"\{(\w+)\}", template))
        self._cache = {}

    def render(self, **kwargs):
        missing = self.variables - kwargs.keys()
        if missing:
            raise ValueError(f"missing variables: {sorted(missing)}")
        key = tuple(sorted(kwargs.items()))
        if key in self._cache:
            return self._cache[key]
        rendered = self.template.format(**kwargs)
        self._cache[key] = rendered
        return rendered


if __name__ == "__main__":
    digest = PromptTemplate("digest", "Summarize {count} updates for team {team}.")

    start = time.perf_counter()
    for _ in range(50000):
        digest.render(count=12, team="platform")
    cached_time = time.perf_counter() - start

    print("cache size:", len(digest._cache))
    print(f"50000 calls with a warm cache took {cached_time:.4f}s")
    print("still 1 cache entry because the arguments never changed:", len(digest._cache) == 1)

# Output:
# cache size: 1
# 50000 calls with a warm cache took 0.0265s
# still 1 cache entry because the arguments never changed: True

```

![A render request checks the cache first. A cache hit returns the stored prompt immediately while a miss renders the template and stores the result for the next identical call](images/build-your-own-prompt-engineering-framework/1786046508851-443893153.png)

*Caching only helps when the same variables repeat.*

---

## 16. Frequently Asked Questions

Q: Isn't this just string formatting with extra steps?

A: The formatting is the easy part. What this adds is a name a version and a place to test a prompt before every caller depends on it.

Q: How is a test case for a prompt different from a normal unit test?

A: It checks the rendered prompt or the model's output against an expectation the same idea as a unit test just applied to text instead of a return value.

Q: Do I need a database to store templates?

A: No. A Python dictionary a YAML file or a simple table all work. What matters is having one place templates live not where that place is.

Q: When should a template get a new version instead of an in-place edit?

A: Any time the wording change could plausibly change the model's output. Fixing a typo in a comment is fine to edit; changing an instruction is not.

Q: What about few-shot examples embedded in a template? Do they count as a variable?

A: Usually not. Examples are typically fixed per template while variables are the parts that change on every call like a customer name or an order id.

---

## 17. Quick Reference

A short reference for the pieces this project builds and what each one is responsible for.

| Piece | Responsibility |
|---|---|
| PromptTemplate | Holds one template's text name version and required variables; renders and validates |
| PromptRegistry | Stores every template by name and version; resolves "latest" lookups |
| run_test_cases | Renders a template against sample variables and checks the output |
| safe_render | Rejects both missing and unexpected variables before rendering |

---

## 18. Self-Check: Test Your Understanding

1. What is the difference between a template and a variable?

2. Why should a broken template raise an error instead of rendering with blanks?

3. Why register a new version instead of editing an existing template in place?

4. What does a test case for a prompt actually check?

5. Where does caching help in a prompt framework and where does it not matter?

---

## 19. Summary

A prompt framework is a template with named variables filled in at call time kept under a name and version instead of copy-pasted as a raw string.

Registering templates in one registry and testing them before use turns prompt wording into something a team can actually maintain not just guess about.

Validation catches missing or unexpected variables before a broken prompt ever reaches a model. Versioning keeps old behavior available while new wording rolls out.

None of this requires special infrastructure. A template class a registry and a handful of test cases cover most teams and everything else in this project builds on that foundation.

