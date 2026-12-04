# Validation Pattern

*AI Engineer › AI Agents & Tool Calling › Reliability Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/validation-pattern

The previous module covered RAG and agent patterns: multi-step retrieval and query planning and retrieval routing and research agents. It closed with knowledge agents that answer only from a maintained knowledge base. This module covers reliability patterns which are techniques for making agent behaviour safer and more dependable. This lesson covers the validation pattern. It checks that an agent's output or action meets defined criteria before it is accepted and catches problems early rather than letting them spread downstream.

![An agent output checked against validation rules accepted when it passes and rejected back for correction when it fails](../images/validation-pattern/1785915333984-229627894.png)

*This is the validation pattern: every agent output passes through a rule check before it is trusted and anything that fails gets sent back rather than passed along.*

---

## 1. Introduction

### 1.1 What is it?

The validation pattern is a check that runs on an agent's output or planned action before that output is used returned to a user or passed to the next step in a pipeline. It compares the output against a set of rules: does it match the expected schema does it contain a real value where one is required does it respect limits set by the business. If the output fails any rule the system rejects it instead of letting it continue.

### 1.2 Why does it exist?

Language models produce text and text does not always come out in the shape a program needs. A model asked for a JSON object might return one with a missing field. A model asked to pick from a list of valid categories might invent a category that does not exist. Without a check in place this bad output flows straight into a database write an API call or a user-facing message and the failure shows up somewhere much harder to debug than at the source. The validation pattern exists to catch these problems at the point they are created.

### 1.3 Why should you learn it?

Almost every agent you build past a demo needs validation somewhere. Once an agent's output triggers a real action a paid API call a database update an email the cost of a bad output goes up sharply. Learning to write validation rules that are strict enough to catch real problems but not so strict they reject good output is a skill you will use in nearly every agent you ship.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **A support agent that almost refunded ten times the order total**
> 
> A team building a customer support agent let it call a refund tool directly based on the model's output. One day the model trying to be helpful generated a refund request with the amount field set to a stray value copied from an unrelated part of the conversation ten times the order total. Nothing in the pipeline checked the number before it hit the payments API. The refund only failed because the payment provider itself rejected an amount above the customer's original charge. The team added a validation step right after that incident: check the refund amount against the order record before ever calling the tool.

### 2.2 Business problem

> 💡 **Bad output is cheap to catch early and expensive to catch late**
> 
> A model returning a malformed JSON object costs nothing if you catch it before parsing. The same malformed object if it reaches a downstream service can cause a crash a silent data corruption or a support ticket from a confused customer. Businesses running agents in production learn quickly that the cost of an error scales with how far it travels through the system before someone notices it.

### 2.3 Why this concept is needed

> 💡 **Models are fluent not obedient**
> 
> A language model will confidently produce output that looks correct even when it violates a constraint you never told it about explicitly or one you did tell it about but it did not fully apply. Fluency is not the same as correctness. The validation pattern gives you a deterministic code-level backstop that does not depend on the model remembering every rule on every single call.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Schema validation | Checking that output matches an expected structure field names and types |
| Semantic validation | Checking that values make sense given the context not just that they parse |
| Business rule | A domain-specific constraint such as a refund amount not exceeding the order total |
| Rejection | The outcome when output fails a check triggering a retry or fallback rather than use |
| Validator | The component function or schema that performs the check |
| Fail closed | A design choice where output is blocked by default unless it passes validation |

### 3.2 Fundamental principles

The validation pattern rests on a simple principle: never trust generated output by default. Every output is treated as a candidate until it passes a defined set of checks. This is the same principle that has always governed how programs treat user input applied here to model output instead. The checks themselves range from cheap structural ones like confirming a field exists to more expensive semantic ones like confirming a generated summary does not contradict the source document.

![Without validation bad output flows straight through to failure; with validation it is checked and either passed on safely or rejected early](../images/validation-pattern/1785915336356-652381316.png)

*Without the validation pattern a bad output travels until something else breaks. With it the same bad output is caught right where it was produced.*

### 3.3 Important components

- A schema or contract that defines what valid output looks like
- A validator function or library that runs the check against that schema
- A rejection path that decides what happens when validation fails
- A set of business rules layered on top of pure structural checks
- Logging that records what failed and why for later review

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **How a validation check runs**
> 
> - The agent produces a candidate output such as a JSON object or a planned tool call.
> - The system parses the output into the expected structure.
> - A schema check confirms required fields are present and correctly typed.
> - Business rule checks confirm the values respect domain constraints.
> - If every check passes the output is marked valid and allowed to continue.
> - If any check fails the output is rejected and handed to a retry or fallback step instead.

### 4.2 Internal processing

Internally validation is usually implemented as a pipeline of small checks rather than one large function. Each check has a single responsibility: one confirms structure another confirms a numeric range another confirms a value exists in an allowed set. Running checks as a sequence rather than one big conditional makes it easy to add a new rule without touching the others and makes it clear exactly which rule caused a rejection.

![Agent output moving through parsing schema check business rule check and either being marked valid or rejected with an error](../images/validation-pattern/1785915338466-997717903.png)

*Each stage in the pipeline can reject independently and the system always knows exactly which check failed and why.*

### 4.3 Data flow

Data flows through three distinct kinds of checks before it is trusted. Structural checks look only at shape: is this valid JSON are the required keys present. Semantic checks look at meaning: does this generated answer actually reference the source document it claims to summarize. Business rule checks apply domain knowledge: does this discount percentage fall within what the business allows. Separating these three keeps each check simple and keeps failures easy to diagnose.

![Agent output split into schema validation semantic validation and business rule validation all feeding a combined accept or reject verdict](../images/validation-pattern/1785915340409-905243486.png)

*Three different kinds of checks combine into one verdict and a failure in any one of them is enough to reject the output.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a production agent the validation layer sits between the model call and everything downstream of it. It receives the raw output from the LLM runs it through the checks described above and only forwards output that passes. When output fails control usually passes to the retry pattern covered in the next lesson that can ask the model to try again with the specific error included in the new prompt.

![A request flowing from user through orchestrator tool calling the LLM a validation layer and on to memory and response with a retry loop back to the LLM on failure](../images/validation-pattern/1785915342239-892719386.png)

*Validation sits as its own layer between generation and everything that depends on the output with a direct link back into the retry loop covered next.*

### 5.2 Component interaction

- Next Lesson: Retry Pattern covering what happens when a validation check fails and the agent needs another attempt.
- Cross-reference: the Tool Usage Patterns module where validated arguments are what make it safe to actually invoke a tool.
- Cross-reference: output validation and guardrails in the Prompting & APIs course and output guardrails in the AI Safety & Evaluation course. These cover safety and quality checks that run alongside validation as part of the same defensive layer.

### 5.3 Scalability considerations

Validation checks are typically cheap compared to the model call itself so they rarely become a bottleneck on their own. The place scalability matters is in how failures are handled: if every validation failure triggers a full retry against the model a spike in bad output can multiply your model traffic. Production systems cap retry counts and track failure rates so a systemic problem like a broken schema gets flagged instead of silently retried forever.

### 5.4 Where it fits in production

In production validation is usually the very first thing a new agent gets once it graduates from a demo. It is cheap to add catches a large share of real failures and gives you a concrete signal the rejection rate that tells you how often the model is producing usable output in the first place.

---

## 6. Examples

### 6.1 Beginner example

A beginner example: an agent extracts a person's name and age from a paragraph of text into a JSON object. The validation step checks that both fields are present that name is a non-empty string and that age is a positive integer. If the model returns age as the string "unknown" validation rejects it before it reaches a database column typed as an integer.

```python
from pydantic import BaseModel, Field, ValidationError


class Person(BaseModel):
    name: str = Field(min_length=1)
    age: int = Field(gt=0, lt=130)


for raw in [{"name": "Asha", "age": 29}, {"name": "Ravi", "age": "unknown"}, {"name": "", "age": 41}]:
    try:
        person = Person.model_validate(raw)
        print("valid:", person)
    except ValidationError as exc:
        print("rejected:", [f"{e['loc'][0]}: {e['msg']}" for e in exc.errors()])
```

Output:

```text
valid: name='Asha' age=29
rejected: ['age: Input should be a valid integer, unable to parse string as an integer']
rejected: ['name: String should have at least 1 character']
```

### 6.2 Intermediate example

An intermediate example: an agent picks a shipping method from a fixed list of options exposed by a logistics API and fills in a delivery pincode. A Literal type checks that the method is one of the allowed values and not just any string that sounds plausible. A regular expression checks that the pincode has six digits and does not start with zero. This catches the case where the model invents a method name that resembles a real one but is not supported.

```python
from typing import Literal

from pydantic import BaseModel, Field, ValidationError


class ShippingChoice(BaseModel):
    method: Literal["standard", "express", "same_day"]
    pincode: str = Field(pattern=r"^[1-9][0-9]{5}$")


samples = [
    '{"method": "express", "pincode": "411001"}',
    '{"method": "super_express", "pincode": "411001"}',
    '{"method": "standard", "pincode": "4110"}',
]
for raw in samples:
    try:
        choice = ShippingChoice.model_validate_json(raw)
        print("valid:", choice.method, choice.pincode)
    except ValidationError as exc:
        error = exc.errors()[0]
        print("rejected:", error["loc"][0], "->", error["msg"])
```

Output:

```text
valid: express 411001
rejected: method -> Input should be 'standard', 'express' or 'same_day'
rejected: pincode -> String should match pattern '^[1-9][0-9]{5}$'
```

### 6.3 Real-world production example

> 💡 **Order processing agent validating every generated line item**
> 
> A production order processing agent generates structured line items from a customer email describing what they want to order. Before any line item reaches the inventory system validation confirms the product code exists in the catalog the quantity is a positive number within a sane range and the total matches the sum of unit price times quantity. Orders that fail one of these checks are usually caused by an ambiguous quantity in the original email and they get routed to a human instead of silently creating a wrong order.

---

## 7. Code Implementation

### 7.1 Complete implementation

The example below shows a small validation layer using Pydantic for schema checking plus a custom business rule check the pattern most Python agent codebases converge on.

```python
from pydantic import BaseModel, ValidationError, field_validator


# Schema definition: this is the contract the agent's output must satisfy.
class RefundRequest(BaseModel):
    order_id: str
    amount: float
    reason: str

    @field_validator("amount")
    @classmethod
    def amount_must_be_positive(cls, value):
        if value <= 0:
            raise ValueError("refund amount must be positive")
        return value


class ValidationResult:
    def __init__(self, is_valid, data=None, errors=None):
        self.is_valid = is_valid
        self.data = data
        self.errors = errors or []


def validate_refund(raw_output: dict, order_total: float) -> ValidationResult:
    """Run schema validation, then a business rule check against the order total."""
    # Step 1: schema validation using Pydantic.
    try:
        request = RefundRequest(**raw_output)
    except ValidationError as exc:
        return ValidationResult(is_valid=False, errors=[str(e["msg"]) for e in exc.errors()])

    # Step 2: business rule validation, specific to this domain.
    business_errors = []
    if request.amount > order_total:
        business_errors.append(
            f"refund amount {request.amount} exceeds order total {order_total}"
        )
    if business_errors:
        return ValidationResult(is_valid=False, errors=business_errors)

    return ValidationResult(is_valid=True, data=request)


def agent_generate_refund(order_id: str) -> dict:
    """Stand-in for a real LLM call that proposes a refund."""
    # In production this would be the parsed output of an LLM call.
    return {"order_id": order_id, "amount": 45.00, "reason": "damaged item"}


if __name__ == "__main__":
    order_total = 45.00
    raw = agent_generate_refund("ORD-1001")
    result = validate_refund(raw, order_total)

    if result.is_valid:
        print(f"Validated refund: {result.data.amount} for order {result.data.order_id}")
    else:
        print(f"Rejected refund: {result.errors}")

    # A second run showing a rejection: amount exceeds the order total.
    bad_raw = {"order_id": "ORD-1002", "amount": 500.00, "reason": "wrong item"}
    bad_result = validate_refund(bad_raw, order_total=45.00)
    print(f"Rejected refund: {bad_result.errors}" if not bad_result.is_valid else "Unexpectedly valid")

    # A third run showing a schema rejection: the model returned text for the amount.
    broken_raw = {"order_id": "ORD-1003", "amount": "full refund", "reason": "late delivery"}
    broken_result = validate_refund(broken_raw, order_total=45.00)
    print(f"Rejected refund: {broken_result.errors}")
```

Running the file prints:

```text
Validated refund: 45.0 for order ORD-1001
Rejected refund: ['refund amount 500.0 exceeds order total 45.0']
Rejected refund: ['Input should be a valid number, unable to parse string as a number']
```

### 7.2 Code explanation

- RefundRequest defines the schema the agent's output must match including field types.
- The field_validator decorator adds a rule beyond plain typing: the amount must be positive.
- validate_refund runs schema validation first then a separate business rule check against the order total.
- ValidationResult carries either the validated data or a list of human-readable errors never both.
- The main block shows a passing case and a business rule rejection and a schema rejection (text in the amount field) and prints the specific error each time.
- For real money prefer Decimal or integer paise over float so rounding never changes an amount.

### 7.3 Best coding practices

- Keep schema checks and business rule checks as separate steps so failures are easy to attribute.
- Always return a specific readable error message not just a boolean so retries can use it.
- Fail closed: treat anything that does not explicitly pass validation as invalid.
- Validate as early as possible right after the model call before any side effect happens.
- Log every rejection with enough context to reproduce it later.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Pydantic the most common choice for schema validation in Python agent code.
- Zod the equivalent for TypeScript and JavaScript agent stacks.
- jsonschema for validating against a raw JSON Schema document rather than a class-based model.
- Cerberus a lighter-weight alternative for simple schema validation in Python.

### 8.2 Frameworks

Most agent frameworks including LangChain and LlamaIndex provide structured output helpers (such as with_structured_output in LangChain) that parse the model output into a Pydantic model and raise an error when it does not conform. Instructor and Pydantic AI go one step further. They feed the validation error back to the model and retry until the output validates or a retry limit is hit. Provider features such as OpenAI Structured Outputs in strict mode guarantee the JSON shape but not your business rules so a code level check is still needed.

### 8.3 Tools

Beyond libraries teams use tracing tools like LangSmith or custom dashboards to track validation failure rates over time treating a rising rejection rate as an early warning sign that a prompt or model change has degraded output quality.

### 8.4 When to use each

Use a schema library like Pydantic or Zod whenever output needs to match a fixed structure. Use raw JSON Schema when you need to validate against a schema defined outside your codebase such as one shared with another team. Use a framework's built-in structured output support when you want validation and retry wired together with minimal code and roll your own business rule layer whenever the constraint is specific to your domain rather than generic.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches bad output at the source before it can cause a downstream failure.
- Turns vague model unreliability into a concrete measurable rejection rate.
- Gives retries a specific error to react to instead of retrying blindly.
- Makes it possible to safely let an agent take real actions not just generate text.

### 9.2 Drawbacks

- Adds latency since every output now passes through an extra check.
- Overly strict rules can reject genuinely good output hurting the user experience.
- Business rules need to be kept in sync with the actual business logic or they go stale.
- Writing thorough validation for complex unstructured output is genuinely hard.

### 9.3 Trade-offs

Stricter validation catches more problems but rejects more valid output too and every rejection either costs a retry or a fallback path. Looser validation lets more through with less friction but leaves more room for a bad output to slip past. Most teams tune this over time starting strict on anything tied to money or irreversible actions and looser on anything purely informational.

### 9.4 Common mistakes

- Validating structure but never validating business meaning like an amount within budget.
- Silently swallowing a validation failure instead of surfacing it to a retry or a human.
- Writing validation rules once and never updating them as business rules change.
- Trusting output from a tool call the same way as output straight from the model skipping validation on it.

---

## 10. Best Practices

### 10.1 Industry standards

Production teams treat validation as a mandatory layer for any agent output that triggers a real action not an optional nice-to-have. The common standard is to validate at the boundary right where model output crosses into deterministic code rather than scattering checks throughout the pipeline.

### 10.2 Optimization techniques

Order checks from cheapest to most expensive: run a fast schema check before a slower semantic check that might itself call another model. This way output that fails an obvious structural rule gets rejected immediately without paying for an expensive check that was never going to matter.

### 10.3 Performance recommendations

Cache compiled schemas rather than rebuilding them on every call and batch semantic checks where possible if they involve a network call. For latency-sensitive agents run structural and business rule validation synchronously but push expensive semantic checks to run in parallel with the next step when the output can be tentatively used while the check completes.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI's Structured Outputs feature builds schema checking into the API. With strict mode on the response is guaranteed to match the JSON Schema you supply. Business rules such as an amount limit still have to be checked in your code.

### 11.2 Instructor

Instructor is a widely used open source library that patches LLM clients to return Pydantic objects. When validation fails it sends the error back to the model and retries with a configurable limit. It is a direct implementation of this lesson and the next one together.

### 11.3 Pydantic AI

Pydantic AI from the Pydantic team validates every agent result against an output type. Output validators can raise ModelRetry to send a specific error back to the model for another attempt.

### 11.4 Guardrails AI

Guardrails AI is an open source framework with a hub of ready made validators (for example for regular expressions or valid choices or toxic language). It runs them on model output and can fix or reject or re-ask on failure.

### 11.5 Microsoft TypeChat

Microsoft's TypeChat library validates model output against TypeScript type definitions. When validation fails it sends the errors back to the model to repair the response.

### 11.6 Production architecture

A typical production setup places validation as a dedicated module separate from both the model call and the business logic that consumes the output. It has its own test suite and its own metrics for pass and rejection rates by rule.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small expense report agent that extracts structured expense entries from freeform text and validates each one before it is saved.

### 12.2 Step-by-step implementation

1. Define a schema for a single expense entry: date amount category and description.
2. Write a function that calls the LLM to extract entries from raw text into that schema.
3. Add schema validation using Pydantic rejecting entries missing required fields.
4. Add a business rule check confirming the category is one of the company's approved categories.
5. Add a rule capping any single entry at a maximum amount without a manager approval flag.
6. Route rejected entries to a queue for manual review instead of discarding them.
7. Log every validation outcome including which specific rule caused a rejection.
8. Add a simple dashboard counter for pass rate and rejection rate by rule.

### 12.3 Production-ready approach

In production wrap the validation step in its own function with clear inputs and outputs so it can be unit tested independently of the LLM call. Keep the list of approved categories and amount limits in configuration rather than hardcoded so business rules can change without a code deploy.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is validating the wrong thing: checking that a field exists but not that its value makes sense or checking a business rule against stale cached data. Another common bug is a validator that throws an unhandled exception on malformed input instead of returning a clean rejection.

### 13.2 Debugging techniques

When a validation failure looks wrong first check whether the raw model output was captured before parsing since the bug is often in how the output was parsed rather than in the model output itself. Reproduce the exact failing input in isolation against the validator alone outside the full agent pipeline to narrow down whether the schema the business rule or the parsing step is at fault.

### 13.3 Monitoring

Track validation pass and rejection rates as a first-class metric broken down by which specific rule caused each rejection. A sudden spike in one rule's rejection rate is often the fastest signal that a prompt change model upgrade or upstream data change has broken something.

### 13.4 Logging

Log the raw model output the parsed output and the specific validation errors together for every rejection so a rejection can be reproduced and debugged without needing to re-run the original request.

### 13.5 Security

Treat validation as a security boundary not just a correctness check. Business rules that cap amounts restrict allowed values or block dangerous actions are what stop a manipulated or hallucinated output from causing real damage so never let a downstream system trust unvalidated agent output.

### 13.6 Cost optimization

Order validation checks cheapest first so an obviously bad output is rejected before any expensive semantic check runs. Cache compiled schemas and avoid re-validating the same output more than once as it moves through a pipeline.

---

## 14. Summary

### 14.1 Key takeaways

- The validation pattern checks agent output against rules before it is trusted or used.
- Schema semantic and business rule checks each catch a different class of problem.
- Failing closed and rejecting early keeps bad output from reaching real systems.

### 14.2 Important points to remember

- Order checks cheapest first and always return a specific actionable error.
- Keep business rules in configuration so they can change without a code deploy.
- The next lesson covers the retry pattern what happens after a validation failure.

### 14.3 Quick revision

The validation pattern checks an agent's output against schema semantic and business rules before that output is trusted rejecting anything that fails rather than letting it propagate downstream. The next lesson covers the retry pattern exploring what happens after a validation check fails and how an agent gets another attempt.

![This lesson validation pattern leading into the next lesson retry pattern](../images/validation-pattern/1785915344305-950889580.png)

*With validation catching bad output the next lesson covers what happens next: retrying.*

