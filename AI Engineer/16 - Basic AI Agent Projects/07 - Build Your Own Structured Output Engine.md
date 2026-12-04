# Build Your Own Structured Output Engine

*AI Engineer › Basic AI Agent Projects* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-project/build-your-own-structured-output-engine

Ask a model for a JSON object and it usually gives you one. It also sometimes wraps it in a sentence drops a closing brace or quietly turns a number into a string.

Code that expects obj["age"] to be an int does not care that the reply was close. Close still crashes or worse silently stores the wrong type somewhere downstream.

This project builds a small engine that turns a model's free text into something your code can actually trust. It parses the reply validates it against a schema and retries with feedback when it fails instead of hoping for the best.

By the end you will have a reusable class that any feature calling a model for structured data can sit on top of instead of every feature reinventing its own fragile parsing code.

![A raw model reply is parsed as JSON and checked against a schema. If it matches it becomes a trusted object. If not the model is asked to fix it and try again](images/build-your-own-structured-output-engine/1786046933881-705012888.png)

*What this engine does: free text in a validated object out.*

---

## 1. Real-World Story and the Problem It Solves

> 💡 **Real-world example**
> 
> A team builds a feature that asks a model to extract a customer's name age and email from a support message as JSON for a downstream CRM update.
> 
> It works fine in testing. In production the model occasionally replies with "Sure here is the extracted info:" before the JSON or returns the age as the string twenty-nine instead of a number.
> 
> The CRM update crashes on both since the code assumed the reply would always be clean parseable JSON with the right types.

A structured output engine catches both failures before they ever reach the CRM. Bad JSON and wrong types get rejected the same way through one shared check instead of scattered try and except blocks.

The model also gets a chance to correct itself. Instead of the whole feature breaking on a bad reply the engine tells the model exactly what was wrong and asks again.

That difference catching a bad reply versus crashing on it is what separates a demo from something that survives real production traffic.

---

## 2. Core Concepts

A structured output engine rests on a handful of ideas that each solve one narrow part of the problem. None of them are complicated on their own.

The schema comes first. It describes the shape a reply must match: which keys are required and what type each value should be.

Parsing turns raw text into a Python object. This step only checks that the text is valid JSON at all nothing about its shape yet.

Validation runs after parsing succeeds and checks the resulting object against the schema. Valid JSON can still be missing a field or hold the wrong type.

Retry with feedback is what makes the engine useful in practice. A failed attempt is not the end it becomes the input to a more specific next attempt.

- Schema: the contract describing required keys and their expected types.
- Parsing: converting raw text into a Python object failing fast if the text is not valid JSON.
- Validation: checking a parsed object's shape against the schema after parsing succeeds.
- Retry with feedback: sending the specific error back to the model instead of a generic request to try again.
- Type coercion: safely converting a close-enough value like the string "29" into the expected type.
- Strict versus lenient parsing: choosing whether close values get coerced or rejected outright.

### 2.1 The schema as a contract

![Field names combine with required versus optional keys and expected types to form a schema contract that becomes the rules the validator enforces](images/build-your-own-structured-output-engine/1786046936348-510148192.png)

*The schema is not documentation. It is the contract the validator actually enforces.*

### 2.2 Type coercion and strict mode

![A raw value from a reply is checked under strict or lenient mode. Strict mode rejects any type mismatch while lenient mode attempts a safe coercion first and only rejects if that fails](images/build-your-own-structured-output-engine/1786046938065-435326141.png)

*Strict mode trusts nothing. Lenient mode tries to save a reply that is almost right.*

```python
import json

# A minimal schema: field name -> expected Python type
USER_SCHEMA = {
    "username": str,
    "signup_year": int,
}


def parse_and_check(raw_text, schema):
    """Parse raw text as JSON, then check it against a flat schema."""
    obj = json.loads(raw_text)  # raises ValueError if not valid JSON
    problems = [
        key for key, kind in schema.items()
        if key not in obj or not isinstance(obj[key], kind)
    ]
    return obj, problems


if __name__ == "__main__":
    reply = '{"username": "arjun", "signup_year": 2024}'
    obj, problems = parse_and_check(reply, USER_SCHEMA)
    print("parsed:", obj)
    print("problems:", problems)

    bad_reply = '{"username": "arjun", "signup_year": "2024"}'
    obj2, problems2 = parse_and_check(bad_reply, USER_SCHEMA)
    print("parsed:", obj2)
    print("problems:", problems2)

# Output:
# parsed: {'username': 'arjun', 'signup_year': 2024}
# problems: []
# parsed: {'username': 'arjun', 'signup_year': '2024'}
# problems: ['signup_year']

```

---

## 3. How It Works

### 3.1 Parse validate retry step by step

> 💡 **Step-by-step workflow**
> 
> - Call the model with the schema described directly in the prompt.
> - Try to parse the raw reply as JSON.
> - If parsing fails record the error and prepare to retry.
> - If parsing succeeds validate the object against the schema.
> - If validation fails record that error too and retry with it included.
> - Once a reply parses and validates return the object as trusted.

![The model is called with the schema and its raw reply is checked for valid JSON then checked against the schema. Either failure records an error and triggers a retry with that feedback included until a reply passes both checks](images/build-your-own-structured-output-engine/1786046939751-621278459.png)

*Every retry includes exactly what went wrong last time not a generic try again.*

### 3.2 Feeding validation errors back to the model

The retry step is where most naive implementations fall short. Repeating the same prompt unchanged usually produces the same mistake a second time.

A useful retry prompt names the exact field and the exact problem like quantity should be int got str. That gives the model something concrete to fix.

Formatting that feedback consistently also matters. A short plain list of problems works better than a long paragraph explaining the schema all over again.

```python
def build_retry_prompt(original_prompt, errors, attempt):
    """Turn a list of validation errors into a concrete retry instruction,
    instead of just repeating the original prompt unchanged."""
    error_lines = "\n".join(f"- {e}" for e in errors)
    return (
        f"{original_prompt}\n\n"
        f"Attempt {attempt} failed with these problems:\n{error_lines}\n"
        f"Fix exactly these problems and reply with JSON only, nothing else."
    )


if __name__ == "__main__":
    base_prompt = "Extract the order as JSON with fields: item, quantity, price."
    errors = ["quantity should be int, got str", "missing key: price"]

    retry_prompt = build_retry_prompt(base_prompt, errors, attempt=2)
    print(retry_prompt)

# Output:
# Extract the order as JSON with fields: item, quantity, price.
#
# Attempt 2 failed with these problems:
# - quantity should be int, got str
# - missing key: price
# Fix exactly these problems and reply with JSON only, nothing else.

```

---

## 4. Architecture and System Design

### 4.1 Architecture diagram

![A prompt builder feeds a model client whose reply goes through a parser and a validator. A retry controller sends failures back to the prompt builder and passes successes to an output store](images/build-your-own-structured-output-engine/1786046941428-931952729.png)

*Six small pieces each doing one job instead of one function doing everything.*

### 4.2 Handling malformed JSON gracefully

A model reply is rarely pure JSON with nothing else around it. It is common to see a sentence before the object or trailing punctuation after it.

Failing outright on that extra text throws away a reply that is otherwise correct. Extracting the JSON span first before parsing recovers many of those replies.

This is not a substitute for validation. It only widens what counts as parseable the schema check afterward still catches anything actually wrong with the content.

```python
import json


def extract_json_object(raw_text):
    """Model replies sometimes wrap JSON in a sentence. Pull out the first
    balanced-looking brace span instead of failing on the extra words."""
    start = raw_text.find("{")
    if start == -1:
        raise ValueError("no opening brace found in reply")

    depth = 0
    for i in range(start, len(raw_text)):
        if raw_text[i] == "{":
            depth += 1
        elif raw_text[i] == "}":
            depth -= 1
            if depth == 0:
                candidate = raw_text[start:i + 1]
                return json.loads(candidate)

    raise ValueError("no balanced closing brace found in reply")


if __name__ == "__main__":
    wrapped = 'Sure, here is the JSON you asked for: {"city": "Pune", "temp_c": 31} Hope that helps!'
    result = extract_json_object(wrapped)
    print("recovered:", result)

    truncated = 'Here you go: {"city": "Pune", "temp_c": 31'
    try:
        extract_json_object(truncated)
    except ValueError as exc:
        print("still fails cleanly:", exc)

# Output:
# recovered: {'city': 'Pune', 'temp_c': 31}
# still fails cleanly: no balanced closing brace found in reply

```

---

## 5. Examples

> 💡 **Real-world production example**
> 
> A document processing pipeline asks a model to pull an invoice number a total amount and a due date out of scanned text as JSON for an accounting system.
> 
> The pipeline runs this engine on every reply: parse validate against a schema with the right types for each field and retry up to three times on failure.
> 
> Replies that still fail after three attempts get flagged for a human to check by hand rather than silently inserting a bad row into the accounting system.

The same pattern shows up anywhere a model reply becomes structured data a downstream system depends on. A support ticket classifier a resume parser and a chatbot that fills out a form all need the same guarantee.

What changes between them is the schema and what happens after max retries is hit. What stays the same is parse validate retry exactly the loop built in this project.

Building it once as a reusable engine instead of copying a parsing try and except block into every feature is what makes it worth the extra code up front.

---

## 6. Code Implementation

The pieces built so far the schema the validator and the retry prompt now come together into one reusable engine.

The first piece is a validator class on its own separate from any retry logic so it can be tested and reused independently.

```python
class SchemaValidator:
    """Validates a parsed object against a flat field-to-type schema and
    collects every problem instead of stopping at the first one."""

    def __init__(self, schema):
        self.schema = schema

    def validate(self, obj):
        errors = []
        for field, expected_type in self.schema.items():
            if field not in obj:
                errors.append(f"missing field: {field}")
                continue
            if not isinstance(obj[field], expected_type):
                actual = type(obj[field]).__name__
                errors.append(f"{field} should be {expected_type.__name__}, got {actual}")
        return errors

    def is_valid(self, obj):
        return len(self.validate(obj)) == 0


if __name__ == "__main__":
    validator = SchemaValidator({"title": str, "pages": int, "in_stock": bool})

    good = {"title": "Deep Work", "pages": 296, "in_stock": True}
    bad = {"title": "Deep Work", "pages": "296"}

    print("good errors:", validator.validate(good))
    print("good is_valid:", validator.is_valid(good))
    print("bad errors:", validator.validate(bad))
    print("bad is_valid:", validator.is_valid(bad))

# Output:
# good errors: []
# good is_valid: True
# bad errors: ['pages should be int, got str', 'missing field: in_stock']
# bad is_valid: False

```

With a validator in hand the engine wraps a model call parsing and the retry loop from section 3 into one class with a single run method.

```python
import json


class SchemaValidator:
    def __init__(self, schema):
        self.schema = schema

    def validate(self, obj):
        errors = []
        for field, expected_type in self.schema.items():
            if field not in obj:
                errors.append(f"missing field: {field}")
            elif not isinstance(obj[field], expected_type):
                errors.append(f"{field} should be {expected_type.__name__}, got {type(obj[field]).__name__}")
        return errors


class StructuredOutputEngine:
    """Ties model calls, parsing, and validation together with a retry
    loop that always tells the model exactly what went wrong."""

    def __init__(self, call_model, schema, max_retries=3):
        self.call_model = call_model
        self.validator = SchemaValidator(schema)
        self.max_retries = max_retries

    def run(self, prompt):
        last_error = None
        for attempt in range(1, self.max_retries + 1):
            current_prompt = prompt if attempt == 1 else f"{prompt}\nFix this: {last_error}"
            raw_text = self.call_model(current_prompt)

            try:
                obj = json.loads(raw_text)
            except json.JSONDecodeError as exc:
                last_error = f"not valid JSON: {exc}"
                continue

            errors = self.validator.validate(obj)
            if errors:
                last_error = f"schema errors: {errors}"
                continue

            return obj, attempt

        raise ValueError(f"gave up after {self.max_retries} attempts: {last_error}")


if __name__ == "__main__":
    replies = ['not json at all', '{"score": "88"}', '{"score": 88}']
    calls = {"n": 0}

    def fake_model(prompt):
        reply = replies[calls["n"]]
        calls["n"] += 1
        return reply

    engine = StructuredOutputEngine(fake_model, {"score": int})
    obj, attempt = engine.run("Rate this essay out of 100 as JSON.")
    print(f"succeeded on attempt {attempt}: {obj}")

# Output:
# succeeded on attempt 3: {'score': 88}

```

The engine above only understands flat schemas: one level of fields each holding a plain type. Real replies often nest a list of items inside one object.

The two subsections below extend the engine in two directions that come up constantly in practice nested data and value-level constraints without changing the core retry loop.

![A SchemaValidator feeds into a StructuredOutputEngine that is extended with nested schema support and enum or range constraints producing validated output](images/build-your-own-structured-output-engine/1786046942964-507125609.png)

*The retry loop from section 3 stays the same. Only what counts as valid gets richer.*

### 6.1 Going further: nested schemas and lists

A flat schema cannot describe an order with a list of line items. Extending validation to walk into lists and check each entry closes that gap.

```python
def validate_nested(obj, schema):
    """Extend flat validation to lists of objects, since real replies
    often contain an array of items rather than one flat record."""
    errors = []
    for field, rule in schema.items():
        if field not in obj:
            errors.append(f"missing field: {field}")
            continue

        value = obj[field]
        if isinstance(rule, list):
            item_schema = rule[0]
            if not isinstance(value, list):
                errors.append(f"{field} should be a list, got {type(value).__name__}")
                continue
            for i, item in enumerate(value):
                for k, t in item_schema.items():
                    if k not in item or not isinstance(item[k], t):
                        errors.append(f"{field}[{i}].{k} is invalid")
        elif not isinstance(value, rule):
            errors.append(f"{field} should be {rule.__name__}, got {type(value).__name__}")
    return errors


if __name__ == "__main__":
    order_schema = {
        "order_id": str,
        "items": [{"name": str, "qty": int}],
    }

    good_order = {
        "order_id": "A100",
        "items": [{"name": "pen", "qty": 3}, {"name": "notebook", "qty": 1}],
    }
    bad_order = {
        "order_id": "A101",
        "items": [{"name": "pen", "qty": "three"}],
    }

    print("good order errors:", validate_nested(good_order, order_schema))
    print("bad order errors:", validate_nested(bad_order, order_schema))

# Output:
# good order errors: []
# bad order errors: ['items[0].qty is invalid']

```

### 6.2 Going further: enum and range constraints

A type check alone cannot tell you a status field only allows three specific strings or that a rating must fall between 1 and 5. Constraints add that layer on top.

```python
def validate_constraints(obj, constraints):
    """Check value-level rules like allowed choices and numeric ranges,
    which plain type checks from earlier examples cannot express."""
    errors = []
    for field, rule in constraints.items():
        if field not in obj:
            errors.append(f"missing field: {field}")
            continue
        value = obj[field]

        if "enum" in rule and value not in rule["enum"]:
            errors.append(f"{field} must be one of {rule['enum']}, got {value!r}")
        if "min" in rule and value < rule["min"]:
            errors.append(f"{field} must be >= {rule['min']}, got {value}")
        if "max" in rule and value > rule["max"]:
            errors.append(f"{field} must be <= {rule['max']}, got {value}")
    return errors


if __name__ == "__main__":
    constraints = {
        "status": {"enum": ["pending", "shipped", "cancelled"]},
        "rating": {"min": 1, "max": 5},
    }

    good = {"status": "shipped", "rating": 4}
    bad = {"status": "delivered", "rating": 9}

    print("good errors:", validate_constraints(good, constraints))
    print("bad errors:", validate_constraints(bad, constraints))

# Output:
# good errors: []
# bad errors: ["status must be one of ['pending', 'shipped', 'cancelled'], got 'delivered'", 'rating must be <= 5, got 9']

```

---

## 7. Testing Your Code

Testing a structured output engine means testing the parsing and validation logic directly with fixed strings standing in for model replies.

No real model call is needed for these tests. Every input is a plain string that makes the tests fast and fully repeatable.

The tests below cover the four outcomes that matter: a clean reply a wrong type a missing field and text that is not JSON at all.

```python
import json


def validate(obj, schema):
    errors = []
    for field, expected_type in schema.items():
        if field not in obj:
            errors.append(f"missing field: {field}")
        elif not isinstance(obj[field], expected_type):
            errors.append(f"{field} should be {expected_type.__name__}, got {type(obj[field]).__name__}")
    return errors


def parse_and_validate(raw_text, schema):
    obj = json.loads(raw_text)
    errors = validate(obj, schema)
    if errors:
        raise ValueError(errors)
    return obj


def test_valid_reply_passes():
    schema = {"name": str, "age": int}
    obj = parse_and_validate('{"name": "Zoe", "age": 40}', schema)
    assert obj == {"name": "Zoe", "age": 40}


def test_wrong_type_is_rejected():
    schema = {"name": str, "age": int}
    try:
        parse_and_validate('{"name": "Zoe", "age": "forty"}', schema)
        assert False, "expected ValueError"
    except ValueError as exc:
        assert any("age should be int" in e for e in exc.args[0])


def test_missing_field_is_rejected():
    schema = {"name": str, "age": int}
    try:
        parse_and_validate('{"name": "Zoe"}', schema)
        assert False, "expected ValueError"
    except ValueError as exc:
        assert any("missing field: age" in e for e in exc.args[0])


def test_invalid_json_raises():
    schema = {"name": str}
    try:
        parse_and_validate("not json", schema)
        assert False, "expected a JSON decode error"
    except json.JSONDecodeError:
        pass


if __name__ == "__main__":
    test_valid_reply_passes()
    test_wrong_type_is_rejected()
    test_missing_field_is_rejected()
    test_invalid_json_raises()
    print("all tests passed")

# Output:
# all tests passed

```

---

## 8. Libraries and Ecosystem

| Library | What it gives you | When to reach for it |
|---|---|---|
| Pydantic | Rich schema definitions with validation type coercion and clear error messages built in | Replacing hand-rolled type checks with real well-tested schema objects |
| jsonschema | Validates a Python object against a JSON Schema document including enums and ranges | Schemas that need more than simple key and type checks or need to be shared across languages |
| Instructor | Wraps a model call a Pydantic schema and a retry loop into one function call | Skipping the manual retry loop once the underlying idea in this project makes sense |
| OpenAI structured outputs / function calling | The provider enforces the schema during generation itself before the reply is even returned | Cutting failed replies down to near zero when the provider supports it |

---

## 9. Advantages and Limitations

| Advantages | Limitations |
|---|---|
| Catches bad replies before they reach downstream code | Adds latency since a failed attempt means another model call |
| Gives the model concrete feedback instead of failing silently | Retries cost money and tokens so a cap is required |
| Works with any model that returns text provider-agnostic | Cannot fix a model that fundamentally does not understand the task |
| Schema doubles as documentation for what a feature expects back | A schema that is too strict can reject replies that were actually fine |

---

## 10. Best Practices

- Always parse before validating. A syntax error and a schema mismatch are different problems with different fixes.
- Feed the specific error back into the retry prompt never a generic try again.
- Cap the number of retries. A model that fails three times in a row on the same schema is unlikely to succeed on the tenth try.
- Prefer a provider's native structured output mode when it exists and keep this retry loop as the fallback.
- Log every failed attempt with its exact error not just the final outcome so you can see which failures happen most.
- Keep schemas as flat and small as the task allows. Every extra field is one more way a reply can fail.

---

## 11. Common Mistakes and How to Avoid Them

Most failures in a structured output engine trace back to one of a small set of mistakes all avoidable once you know to look for them.

| Mistake | Why it hurts | Fix |
|---|---|---|
| Assuming json.loads succeeding means the shape is correct | Valid JSON can still be missing keys or have the wrong types | Always run a separate validation step after parsing as shown in section 6 |
| Retrying with the same prompt unchanged | The model has no new information and often fails the same way again | Include the specific error in the retry prompt as shown in section 3.2 |
| No retry limit | A persistently broken prompt or schema can loop forever burning tokens | Cap retries and raise a clear error once the limit is hit |

---

## 12. Real Company Usage

Any feature that turns a model reply into a database row an API response or a function call argument depends on structured output working reliably.

Data extraction pipelines that pull fields out of documents or support tickets at scale rely on this exact parse validate retry loop to keep bad output from ever reaching storage.

---

## 13. Hands-on Project: Build and Extend It

Build the SchemaValidator and StructuredOutputEngine from section 6 first and confirm your output matches what is shown above before extending it.

- Add support for optional fields so a schema can mark a key as not required without failing validation when it is absent.
- Add the enum and range constraints from section 6.2 as a proper feature not a one-off function.
- Swap the hand-rolled SchemaValidator for a Pydantic model and compare the error messages you get back.
- Log every retry attempt with its specific error so you can see how often each kind of failure actually happens.
- Add a timeout so a single call cannot hang the whole pipeline waiting on a slow model.
- Write a fallback path that returns a default object after max retries instead of raising for features that can tolerate a partial answer.

![The working engine from section 6 can be extended with nested schema support enum and range rules a Pydantic swap and retry logging producing an extended engine](images/build-your-own-structured-output-engine/1786046944470-926326932.png)

*Every extension bolts onto the same retry loop none of them replace it.*

---

## 14. Production Tips and Debugging

In production the question is not just whether a reply eventually succeeds it is whether a broken schema or prompt gets noticed quickly.

Logging every attempt not just the final outcome is what makes that possible. A spike in retries for one schema usually means the prompt or the schema itself needs a fix.

A circuit breaker that stops retrying after repeated consecutive failures protects both your token budget and your latency instead of silently retrying a broken setup forever.

```python
import json
import time


class RetryBudgetExceeded(Exception):
    pass


class MonitoredEngine:
    """Wraps the retry loop with logging and a circuit breaker, so a
    schema that is failing constantly gets flagged instead of retried forever."""

    def __init__(self, call_model, validate, max_retries=3, failure_threshold=5):
        self.call_model = call_model
        self.validate = validate
        self.max_retries = max_retries
        self.failure_threshold = failure_threshold
        self.consecutive_failures = 0
        self.log = []

    def run(self, prompt):
        if self.consecutive_failures >= self.failure_threshold:
            raise RetryBudgetExceeded("too many consecutive failures, circuit open")

        last_error = None
        for attempt in range(1, self.max_retries + 1):
            current_prompt = prompt if attempt == 1 else f"{prompt}\nFix: {last_error}"
            raw_text = self.call_model(current_prompt)
            self.log.append({"attempt": attempt, "raw": raw_text, "ts": time.time()})

            try:
                obj = json.loads(raw_text)
            except json.JSONDecodeError as exc:
                last_error = f"not valid JSON: {exc}"
                continue

            errors = self.validate(obj)
            if errors:
                last_error = f"schema errors: {errors}"
                continue

            self.consecutive_failures = 0
            return obj

        self.consecutive_failures += 1
        raise ValueError(f"gave up after {self.max_retries} attempts: {last_error}")


if __name__ == "__main__":
    def always_bad_model(prompt):
        return "not json"

    def validate(obj):
        return []

    engine = MonitoredEngine(always_bad_model, validate, max_retries=2, failure_threshold=2)

    for i in range(3):
        try:
            engine.run("Give me JSON")
        except (ValueError, RetryBudgetExceeded) as exc:
            print(f"call {i + 1}: {exc}")

    print("logged attempts:", len(engine.log))

# Output:
# call 1: gave up after 2 attempts: not valid JSON: Expecting value: line 1 column 1 (char 0)
# call 2: gave up after 2 attempts: not valid JSON: Expecting value: line 1 column 1 (char 0)
# call 3: too many consecutive failures, circuit open
# logged attempts: 4

```

---

## 15. Performance at Scale

Parsing and validation are pure CPU work with no shared state between replies that makes them a natural fit for running many replies concurrently.

The model calls themselves are usually the slow part but once replies come back validating a batch of them one at a time wastes time waiting on nothing.

```python
import json
from concurrent.futures import ThreadPoolExecutor


def validate(obj, schema):
    errors = []
    for field, expected_type in schema.items():
        if field not in obj:
            errors.append(f"missing field: {field}")
        elif not isinstance(obj[field], expected_type):
            errors.append(f"{field} should be {expected_type.__name__}")
    return errors


def parse_and_validate(raw_text, schema):
    obj = json.loads(raw_text)
    return obj, validate(obj, schema)


def process_batch(raw_replies, schema, workers=4):
    """Validate many replies concurrently instead of one at a time, since
    parsing and validation are pure CPU work with no shared state."""
    with ThreadPoolExecutor(max_workers=workers) as pool:
        results = list(pool.map(lambda r: parse_and_validate(r, schema), raw_replies))
    return results


if __name__ == "__main__":
    schema = {"id": int, "ok": bool}
    replies = [f'{{"id": {i}, "ok": true}}' for i in range(5)]

    results = process_batch(replies, schema)

    for obj, errors in results:
        print(obj, errors)
    print(f"processed {len(results)} replies")

# Output:
# {'id': 0, 'ok': True} []
# {'id': 1, 'ok': True} []
# {'id': 2, 'ok': True} []
# {'id': 3, 'ok': True} []
# {'id': 4, 'ok': True} []
# processed 5 replies

```

![A batch of raw replies goes into a thread pool parsed and validated in parallel with cached schema validators feeding into a collected results set](images/build-your-own-structured-output-engine/1786046946329-717384917.png)

*Concurrency here is safe because validation never touches shared state.*

---

## 16. Frequently Asked Questions

Q: Why not just tell the model to only reply with JSON and trust it?

A: Most of the time that works fine. This engine exists for the times it does not that happen often enough in production to need a real safety net.

Q: Does this replace a provider's native structured output mode?

A: No it complements it. Use the native mode when it is available and keep this retry loop as a fallback for providers or cases where it is not.

Q: What should happen after max_retries is hit?

A: That depends on the feature. Some fall back to a default value others surface the failure to a human instead of guessing.

Q: Is type coercion always a good idea?

A: Not always. Coercing "29" into 29 is usually safe but coercing "yes" into a boolean can hide a genuinely malformed reply. Choose coercion rules field by field.

Q: How many retries is reasonable?

A: Two or three is a common starting point. Beyond that a broken prompt or schema is more likely than a flaky reply.

---

## 17. Quick Reference

A short reference for the core pieces this engine is built from useful when wiring it into a new feature.

| Piece | Role |
|---|---|
| Schema | Describes required keys and their expected types |
| Parser | Turns raw text into a Python object fails fast on non-JSON text |
| Validator | Checks a parsed object against the schema returns a list of errors |
| Retry loop | Feeds validation errors back into the prompt and calls the model again |
| Circuit breaker | Stops retrying after repeated consecutive failures across calls |

---

## 18. Self-Check: Test Your Understanding

1. Why does parsing need to happen before validation rather than checking the schema on the raw text directly?

2. What makes a retry prompt more effective than simply repeating the original prompt?

3. Why does the engine cap the number of retries instead of retrying forever until a reply passes?

4. When would coercing a value like "29" into 29 be the wrong choice for a field?

5. Why is validating a batch of parsed replies safe to run concurrently while calling the model concurrently needs more care?

---

## 19. Summary

A structured output engine is parse validate and retry with feedback repeated until a reply can actually be trusted.

The schema is the contract. Everything else in this project exists to enforce that contract instead of hoping the model happens to honor it.

Sections 6 and beyond showed how that core loop extends to nested data value constraints logging and concurrent validation without changing the loop itself.

The result is a reusable piece any feature calling a model for structured data can sit on top of instead of every feature writing its own fragile parsing code.

