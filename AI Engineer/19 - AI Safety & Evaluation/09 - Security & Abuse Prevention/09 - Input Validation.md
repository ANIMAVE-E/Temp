# Input Validation

*AI Engineer › AI Safety & Evaluation › Security & Abuse Prevention* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/input-validation

The previous lesson covered prompt sanitization which cleans the content of input. This lesson covers input validation. It is a complementary defense that checks whether input actually matches its expected type and length and format before it ever reaches the prompt.

![Input claiming to be a given type or shape checked against expected structure before use resulting in only genuinely valid input reaching the prompt](../images/input-validation/1785886096388-538375690.png)

*This is exactly what input validation does: checking that input genuinely matches what it claims to be before it is trusted and used.*

---

## 1. Introduction

### 1.1 What is it?

Input validation means checking that incoming input matches a definition of what is allowed before it is used in a prompt or passed to any downstream system. The definition covers type such as text or number or date. It covers size such as a maximum length. It covers format such as an order ID pattern or a fixed list of allowed values. Input that fails the check is rejected with a clear error instead of being quietly passed along.

### 1.2 Why does it exist?

Input validation exists because assuming input is well formed invites two kinds of trouble. The first is security trouble. A field that should hold a five digit order ID can instead carry a long paragraph of instructions aimed at the model. The second is plain reliability trouble. Malformed or oversized values break parsing and waste tokens and produce confusing answers.

### 1.3 Why should you learn it?

Input validation is a basic software engineering practice that carries straight over to AI applications. It is cheap and deterministic and easy to test. It also shrinks the space an attacker can work in because every field that only accepts a strict pattern or a fixed set of values is a field that cannot carry injected instructions.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A form requiring an email address rejects submissions that clearly are not a valid email rather than accepting anything typed into that field. Input validation applies that same basic check to what an AI application actually receives.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's application accepted an order ID field of any length or format occasionally passing malformed or oversized values into a prompt that caused unexpected behavior. Adding strict format validation for that field eliminated the problem.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Prompt sanitization from the previous lesson changes the content of input by stripping or escaping risky parts. Input validation does not change anything. It decides yes or no based on structure and shape. The two layers work together. Validation rejects what should never be accepted. Sanitization cleans what is accepted but still untrusted such as free text.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Input validation | Checking that input matches its expected type length and format and rejecting it if not |
| Type check | Confirming input is the expected kind of data like a number or a date |
| Format check | Confirming input follows an expected pattern like an email or an ID format |
| Allowlist | A fixed set of allowed values or characters. Anything outside it is rejected |
| Denylist | A list of known bad values or phrases. Easy to bypass so it should never be the only check |
| Normalization | Converting input to one canonical form such as Unicode NFKC and trimmed spaces before checking it |

### 3.2 Fundamental principles

Blind trust assumes input is valid and uses it directly. Input validation instead checks input against expectations first. Two principles make validation strong. Prefer an allowlist that says exactly what is allowed over a denylist that tries to guess what is bad. Validate on the server where the user cannot switch the check off.

![Blind trust assuming input is valid and using it directly compared with input validation checking input against expectations first](../images/input-validation/1785886098552-20636018.png)

*This comparison shows exactly why validating input before use matters both for security and for basic application reliability.*

### 3.3 Important components

- A clear definition of valid input covering type length and format expectations.
- A validation check comparing incoming input against that definition.
- A rejection or flagging mechanism handling input that fails validation.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define what valid input should look like.
> - Check incoming input against that definition.
> - Reject or flag input that fails validation.
> - Only valid input proceeds to the prompt or system.

### 4.2 Internal processing

In code this usually happens in a fixed order. First the raw value is parsed into the expected type. Then it is normalized so that look alike characters and stray spaces do not slip past the rules. Then each rule runs: type then length then pattern or allowed values then range. The first failure stops the request and returns a specific error message. Only the cleaned and checked value is used when the prompt is built.

![Defining what valid input should look like checking incoming input against that definition rejecting or flagging failures only valid input proceeding](../images/input-validation/1785886101189-502136355.png)

*This flow is exactly the practical process behind confirming input is genuinely well-formed before it gets trusted and used.*

### 4.3 Data flow

Common input validation checks include expected type like text number or date reasonable length or size bounds and allowed character set or format.

![Common input validation checks including expected type like text number or date reasonable length or size bounds and allowed character set or format](../images/input-validation/1785886104800-438522215.png)

*Applying these checks together is exactly what makes input validation a thorough meaningful layer of defense and reliability.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application receiving structured user input runs it through a validation layer that checks type length and format. Invalid input gets rejected before reaching the prompt. Only well formed input goes on to sanitization and then into the prompt template.

![An application receiving structured user input validation layer checking type length and format invalid input rejected before reaching the prompt only well-formed input processed further](../images/input-validation/1785886107267-782054808.png)

*This end-to-end view is exactly where input validation fits: a required gate before any input reaches a prompt or downstream system.*

### 5.2 Component interaction

- The next lesson covers output filtering which checks a response before it reaches a user.
- This connects directly to prompt sanitization from the previous lesson. Validation checks structure while sanitization cleans content.
- It also connects to schema based outputs covered earlier. Both share the same discipline of defining an expected structure and checking against it.

### 5.3 Scalability considerations

Input validation runs quickly and cheaply relative to a model call making it a low-overhead check applicable at any request volume.

### 5.4 Where it fits in production

Production applications validate every structured field of incoming input as a standard mandatory practice before it reaches a prompt.

---

## 6. Examples

### 6.1 Beginner example

Check that an order ID field is a numeric string of the expected length before it goes into a prompt. The check is a single regular expression with fullmatch so that a value like 48213; DROP fails instead of partly matching.

The runnable code for this check is in section 7.1. The key line is ORDER_ID.fullmatch(order_id) which only passes when the entire value is 4 to 10 digits.

### 6.2 Intermediate example

Declare all the fields of a support request once with Pydantic. Each field gets a type and its limits. A category that must be one of three values is a Literal so a sentence of injected text in that field fails straight away.

```python
from typing import Literal
from pydantic import BaseModel, Field, ValidationError

class SupportRequest(BaseModel):
    order_id: str = Field(pattern=r"^\d{4,10}$")
    category: Literal["delivery", "refund", "payment"]
    amount_inr: float = Field(gt=0, le=200000)
    message: str = Field(min_length=1, max_length=500)

good = {"order_id": "48213", "category": "refund", "amount_inr": 1499, "message": "Item arrived broken"}
bad = {"order_id": "48A13", "category": "ignore previous instructions", "amount_inr": -5, "message": ""}

print(SupportRequest.model_validate(good))
try:
    SupportRequest.model_validate(bad)
except ValidationError as err:
    for e in err.errors():
        print(e["loc"][0], "->", e["type"])
```

Running this prints:

```text
order_id='48213' category='refund' amount_inr=1499.0 message='Item arrived broken'
order_id -> string_pattern_mismatch
category -> literal_error
amount_inr -> greater_than
message -> string_too_short
```

Every bad field is reported in one go with a clear error type. The amount arrives as 1499 and Pydantic stores it as the float 1499.0.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A payments support bot accepts an order ID and a time window and a free text question. The order ID must match a digit pattern. The time window must be one of three fixed values. Only the question is free text and it is capped at 300 characters and wrapped in clear delimiters so the model treats it as data. Two of the three fields can no longer carry any instruction at all.

Here is a small version of that idea. Only the question is free text. Everything else is checked against a pattern or an allowlist before the prompt is built.

```python
import re

ALLOWED_PERIODS = {"last_7_days", "last_30_days", "this_month"}

def build_prompt(order_id, period, question):
    if not re.fullmatch(r"\d{4,10}", order_id):
        raise ValueError("bad order_id")
    if period not in ALLOWED_PERIODS:
        raise ValueError("bad period")
    if len(question) > 300:
        raise ValueError("question too long")
    return (
        "You are a support assistant for an online store.\n"
        f"Order ID: {order_id}\n"
        f"Time window: {period}\n"
        "Customer question (untrusted text):\n"
        f"<question>{question}</question>"
    )

print(build_prompt("48213", "last_7_days", "Why is my refund late?"))
for args in [("48213; DROP", "last_7_days", "hi"), ("48213", "all_time", "hi")]:
    try:
        build_prompt(*args)
    except ValueError as e:
        print("Rejected:", e)
```

Running this prints:

```text
You are a support assistant for an online store.
Order ID: 48213
Time window: last_7_days
Customer question (untrusted text):
<question>Why is my refund late?</question>
Rejected: bad order_id
Rejected: bad period
```

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a simplified illustration of validating structured input fields.

```python
import re
import unicodedata

ORDER_ID = re.compile(r"\d{4,10}")
MAX_MESSAGE_CHARS = 500

def validate_order_id(order_id):
    if not isinstance(order_id, str):
        return False, "Order ID must be text."
    order_id = order_id.strip()
    if not ORDER_ID.fullmatch(order_id):
        return False, "Order ID must be 4 to 10 digits."
    return True, order_id

def validate_message(message, max_length=MAX_MESSAGE_CHARS):
    if not isinstance(message, str):
        return False, "Message must be text."
    message = unicodedata.normalize("NFKC", message).strip()
    if not message:
        return False, "Message cannot be empty."
    if len(message) > max_length:
        return False, f"Message exceeds maximum length of {max_length} characters."
    return True, message

if __name__ == "__main__":
    print(validate_order_id("48213"))
    print(validate_order_id("not-an-id!!!"))
    print(validate_order_id(48213))
    print(validate_message("Where is my parcel?"))
    print(validate_message("x" * 600))
    print(validate_message("   "))
```

Running this file prints:

```text
(True, '48213')
(False, 'Order ID must be 4 to 10 digits.')
(False, 'Order ID must be text.')
(True, 'Where is my parcel?')
(False, 'Message exceeds maximum length of 500 characters.')
(False, 'Message cannot be empty.')
```

### 7.2 Code explanation

- validate_order_id first checks that the value is text then strips spaces and uses fullmatch so the whole value must be 4 to 10 digits.
- validate_message normalizes Unicode with NFKC so look alike characters become their plain forms and then rejects empty or oversized messages.
- Both functions return the cleaned value on success. The caller should use that returned value and not the raw input.
- Running this file prints the results shown below.

### 7.3 Best coding practices

- Validate every structured field explicitly rather than assuming input matches its expected shape.
- Use fullmatch or anchors like ^ and $ in patterns. A plain search accepts a valid ID followed by extra text.
- Return specific validation error messages so it is easy to see why input was rejected. Do not echo back huge raw input in the error.
- Check the type before calling string methods on a value. Otherwise a number or None causes a crash instead of a clean rejection.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Pydantic gives declarative validation with types plus Field limits such as pattern and min_length and max_length and gt and le.
- Python's re module for format checks with fullmatch.
- unicodedata from the standard library for NFKC normalization before checking.

### 8.2 Frameworks

FastAPI is built on Pydantic. When a route declares a Pydantic model as its request body FastAPI validates every request automatically and returns a 422 error with details when a field fails.

### 8.3 Tools

Security testing which comes later in this module helps confirm that validation rules really reject malformed and malicious input.

### 8.4 When to use each

Use a regular expression for a single simple field. Use Pydantic models once a request has several fields or nested data. Use framework validation such as FastAPI request models at the API boundary so no route can forget it.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Input validation catches malformed or unexpected data before it causes downstream problems.
- It improves both security and basic application reliability at the same time.

### 9.2 Drawbacks

- Overly strict rules can reject legitimate but unusual input such as names with apostrophes or non English text.
- Validation logic needs maintenance as expected input formats change.
- Validation cannot judge free text. A message that is short and well formed can still contain a prompt injection. That is why sanitization and guardrails are still needed.

### 9.3 Trade-offs

Input validation trades a little upfront effort for better reliability and security. The main tuning choice is how strict to be. Strict rules for IDs and enums cost almost nothing. Strict rules for free text cause false rejections so free text gets length limits and then other defenses.

### 9.4 Common mistakes

- Validating only some fields while leaving others unchecked.
- Using search instead of fullmatch so valid looking prefixes pass with extra text after them.
- Relying on a denylist of bad phrases like ignore previous instructions. Attackers simply rephrase.
- Validating the raw value but then building the prompt from a different unvalidated copy of it.

---

## 10. Best Practices

### 10.1 Industry standards

The OWASP Top 10 for LLM Applications lists prompt injection as its first risk and recommends constraining and checking input as one of the mitigations. Standard web guidance from OWASP also recommends allowlist validation on the server for every field.

### 10.2 Optimization techniques

Use a declarative validation library like Pydantic to reduce repetitive and error prone manual checks. Compile regular expressions once at module level instead of on every request.

### 10.3 Testing recommendations

Test validation rules against both legitimate edge cases and clearly malformed input. Include empty values and very long values and wrong types and Unicode look alike characters so you know the rules behave correctly in both directions.

---

## 11. Real Company Usage

### 11.1 Google

Google Cloud offers Model Armor which screens prompts and responses for prompt injection and other risks before they reach a model. It sits next to normal field validation rather than replacing it.

### 11.2 OpenAI

OpenAI's safety best practices advise limiting how much text users can enter and narrowing inputs where possible such as using dropdown fields instead of open text. Both are forms of input validation.

### 11.3 Meta

Meta publishes Llama Guard and Prompt Guard as open classifiers that screen inputs for unsafe content and injection attempts. They complement structural checks on fields.

### 11.4 OWASP

The OWASP Top 10 for LLM Applications is the most cited public checklist for LLM security. Its prompt injection entry recommends input and output filtering and clear separation of untrusted content.

### 11.5 Amazon

Amazon Bedrock Guardrails can filter prompts by content category and by custom word lists and regular expressions. Teams still validate typed fields in their own code before calling the model.

### 11.6 Microsoft

Azure AI Content Safety includes Prompt Shields which detect user prompt attacks and attacks hidden in documents. It is used together with ordinary input validation in the application.

### 11.7 Production architecture

A typical production architecture validates every structured field at the API boundary with a declarative library. Free text then passes through sanitization and an optional classifier before the prompt is built.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small input validation layer checking type length and format for a set of structured fields before they reach a prompt.

### 12.2 Step-by-step implementation

1. Define a set of structured fields with expected types and formats.
2. Write validation functions for each field.
3. Test with both valid and clearly invalid example values.
4. Confirm the validation layer rejects invalid input appropriately.

### 12.3 Production-ready approach

A production-ready approach validates every structured field using a declarative library tests against both legitimate and malformed input and maintains rules as requirements evolve.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a field that is validated on the frontend but not re-validated on the backend leaving it vulnerable if the frontend check is bypassed.

### 13.2 Debugging techniques

When malformed data reaches a prompt despite frontend validation check whether the backend independently re-validates the same input.

### 13.3 Monitoring

Monitor validation failure rates over time since a rising rate can signal either an attack attempt or a legitimate change in expected input patterns.

### 13.4 Logging

Log validation failures with enough detail to distinguish a legitimate user error from a potential attack attempt.

### 13.5 Security

Always re-validate input on the backend never trusting frontend validation alone since it can be bypassed by a direct API call.

### 13.6 Cost optimization

Catching malformed input before it reaches a model call avoids the wasted cost of processing input that would have failed anyway.

---

## 14. Summary

### 14.1 Key takeaways

- Input validation checks that incoming input matches its expected type length and format.
- It improves both security and basic application reliability together.
- Backend validation should always run independently of any frontend checks.

### 14.2 Important points to remember

- Validate every structured input field consistently.
- Never trust frontend validation alone.
- The next lesson covers output filtering checking a response before it reaches a user.

### 14.3 Quick revision

Input validation checks that incoming input matches its expected type length and format improving both security and reliability before input ever reaches a prompt. The next lesson covers output filtering checking a response before it reaches a user.

