# Validation Errors

*AI Engineer › LangGraph › Error Handling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/validation-errors

The earlier topics in this module dealt with service failures where something broke on the way to or from an external call. Validation errors are different. The call succeeded but the data that came back is wrong. The right response is completely different so you must be able to tell the two apart.

Repeating the exact same request after a validation error rarely helps. If the input itself is invalid (a negative order quantity) it can never help. If the model misread the input a blind retry might pass by luck but nothing has told the model what went wrong. This topic is about recognising the difference and routing each failure to the strategy that can fix it.

![A failure occurring either transient and worth retrying or invalid data where retrying will not help](../images/validation-errors/1786090954277-286948333.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team configured RetryPolicy(retry_on=Exception) on every node including one that extracted an expense category with Pydantic validation from Module 19. When an invoice used a category name the schema did not allow the node was retried three times with the same prompt. Every attempt failed the same way and each one cost a model call. Narrowing retry_on to service errors and routing ValidationError to a correction step fixed it.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Applying the same generic retry logic to a validation error wastes time and cost. Nothing tells the model what went wrong and when the input itself is invalid no number of retries can produce valid data honestly.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Recognizing a validation error as different from a service failure and routing it to correction rather than blind retrying avoids wasting effort on retries that can never succeed.

---

## 2. Core Concepts

### 2.1 Service failures versus data failures

A service failure (a network error a timeout a 429 rate limit or a 5xx server error) means the call itself did not complete. A validation failure (Module 19's Validation topic) means the call completed but returned data that breaks your schema or business rules. The first is about the pipe and the second is about what came through it.

### 2.2 Blind retry does not fix bad data

Retrying the same call with the same input gives the model no new information. With deterministic code you get the same error every time. With an LLM you may get a different answer by chance but you are paying for each attempt and hoping. When the input itself is invalid no retry can ever produce valid data honestly.

### 2.3 The right response is correction not repetition

A validation error needs either correction or escalation. Correction means feeding the specific validation message back into a changed next attempt as in Module 17's Self-Correction pattern. This works when the model misread or misformatted something. Escalation means sending the case to a human or back to the user. Use it when the input itself is wrong because a model that "fixes" such input is inventing data.

### 2.4 Distinguishing exception types explicitly

Catch exception types separately. pydantic.ValidationError signals bad data. Service errors from the OpenAI SDK are openai.APIConnectionError (which includes APITimeoutError) openai.RateLimitError and openai.InternalServerError. Note that these are not subclasses of Python's built in ConnectionError so except ConnectionError will not catch them. Each provider SDK has its own error classes so check yours.

| Failure Type | Right Strategy |
|---|---|
| Service failure (connection error timeout 429 5xx) | Retry with backoff or fall back to another model |
| Validation failure the model can fix (misread or wrong format) | Self-correction with the error message as in Module 17 |
| Validation failure caused by invalid input | Ask the user or send to human review |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow handling validation errors correctly**
> 
> - Catch validation exceptions like Pydantic's ValidationError separately from service exceptions.
> - For a service exception apply Retry Policies or Fallback Models from earlier in this module.
> - For a validation exception apply Module 17's Self-Correction feeding the specific issue back for a modified attempt.
> - Never blindly retry the exact same request after a real validation failure.

![A validation error not being a service problem needing correction not a blind retry](../images/validation-errors/1786090958658-119691507.png)

---

## 4. Architecture & System Design

### 4.1 Different exceptions different handling paths

A good error strategy branches on exception type. Put RetryPolicy on the node with a retry_on that lists only service errors. Catch ValidationError inside the node and record the message in state. Then let a conditional edge choose between a correction attempt and human review. Helpfully LangGraph's default retry_on already skips ValueError and pydantic's ValidationError is a ValueError subclass so a default policy will not blindly retry it.

---

## 5. Examples

### 5.1 A simple example

A small classifier that decides what to do with each exception type. It runs offline and also proves that Python's built in ConnectionError does not catch the OpenAI SDK's connection error.

```python
import httpx
import openai
from pydantic import BaseModel, Field, ValidationError

class ExtractedAmount(BaseModel):
    amount: float = Field(gt=0)

SERVICE_ERRORS = (openai.APIConnectionError, openai.RateLimitError, openai.InternalServerError)

def classify(error: Exception) -> str:
    if isinstance(error, ValidationError):
        return "validation -> correct the input or ask a human"
    if isinstance(error, SERVICE_ERRORS):
        return "service -> retry or fall back"
    return "unknown -> log and fail"

try:
    ExtractedAmount(amount=-50)
except ValidationError as e:
    validation_error = e

request = httpx.Request("POST", "https://api.openai.com/v1/chat/completions")
errors = [
    validation_error,
    openai.APIConnectionError(request=request),
    openai.APITimeoutError(request=request),
    KeyError("amount"),
]
for error in errors:
    print(f"{type(error).__name__:20} {classify(error)}")
print("Built in ConnectionError catches APIConnectionError:", issubclass(openai.APIConnectionError, ConnectionError))
```

Output:

```text
ValidationError      validation -> correct the input or ask a human
APIConnectionError   service -> retry or fall back
APITimeoutError      service -> retry or fall back
KeyError             unknown -> log and fail
Built in ConnectionError catches APIConnectionError: False
```

### 5.2 A slightly bigger example

Blind retry versus correction with a stand in model. The fake model writes the amount as "12.5 lakh" which fails the float field. Repeating the same prompt fails the same way. Adding the validation message to the prompt gets a valid answer.

```python
from pydantic import BaseModel, Field, ValidationError

class ExtractedAmount(BaseModel):
    amount_in_rupees: float = Field(gt=0)

def fake_model(prompt: str) -> str:
    if "plain number" in prompt:
        return '{"amount_in_rupees": 1250000}'
    return '{"amount_in_rupees": "12.5 lakh"}'

def extract(prompt: str) -> ExtractedAmount:
    return ExtractedAmount.model_validate_json(fake_model(prompt))

base_prompt = "Extract the loan amount: The sanctioned loan is 12.5 lakh rupees."

for attempt in range(1, 3):
    try:
        extract(base_prompt)
    except ValidationError as e:
        print(f"Blind retry {attempt}:", e.errors()[0]["msg"])

try:
    extract(base_prompt)
except ValidationError as e:
    feedback = f"\nYour last answer failed: {e.errors()[0]['msg']}. Give amount_in_rupees as a plain number."
    print("Corrected attempt:", extract(base_prompt + feedback))
```

Output:

```text
Blind retry 1: Input should be a valid number, unable to parse string as a number
Blind retry 2: Input should be a valid number, unable to parse string as a number
Corrected attempt: amount_in_rupees=1250000.0
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A financial data extraction pipeline can retry network failures automatically and treat Pydantic validation failures on extracted amounts differently. A misformatted amount gets one correction attempt with the validation message in the prompt. An amount that is impossible in the source document goes to a human reviewer.

---

## 6. Code Implementation

A function that separates validation errors from service errors. It catches the OpenAI SDK's own exception classes for service failures. You need an OPENAI_API_KEY to run it.

```python
import openai
from pydantic import BaseModel, Field, ValidationError
from langchain_openai import ChatOpenAI

class ExtractedAmount(BaseModel):
    amount: float = Field(gt=0)

model = ChatOpenAI(model="gpt-4o-mini")
structured_model = model.with_structured_output(ExtractedAmount)

SERVICE_ERRORS = (openai.APIConnectionError, openai.RateLimitError, openai.InternalServerError)

def extract_amount(text: str):
    try:
        return structured_model.invoke(text), None
    except ValidationError as e:
        return None, ("validation_error", e.errors()[0]["msg"])
    except SERVICE_ERRORS as e:
        return None, ("service_error", str(e))

result, error = extract_amount("The refund amount is negative fifty rupees")
if error is None:
    print("Success:", result)
elif error[0] == "validation_error":
    print("Needs correction or a human, not a blind retry:", error[1])
else:
    print("Worth retrying:", error[1])
```

---

## 7. Libraries & Ecosystem

- pydantic.ValidationError: raised when structured output breaks your schema or validators (Module 19).
- openai.APIConnectionError openai.RateLimitError and openai.InternalServerError: the OpenAI SDK's service errors. Other provider SDKs have their own classes.
- RetryPolicy's retry_on parameter for retrying only service errors.
- Module 17's Self-Correction pattern for fixable validation failures.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Avoids paying for blind retries that rarely fix a data validation problem.
- Routes each failure type to the strategy actually capable of resolving it.
- Makes error handling logic clearer and more intentional rather than one generic catch-all response.

### 8.2 Limitations

- Requires explicitly distinguishing exception types a small amount of extra code discipline.
- Some failures blend both categories needing careful judgment about the right classification.

### 8.3 Alternatives to consider

For pulling every resilience pattern from this entire module together into one coherent complete error handling strategy Recovery Flow the final topic in this module covers that synthesis.

---

## 9. Best Practices

- Always catch validation exceptions separately from service exceptions routing each to its correct handling strategy.
- Never blindly retry the exact same request after a real validation failure apply Module 17's Self-Correction instead.
- Log validation and service failures separately since they represent different underlying problems worth tracking independently.

---

## 10. Real Company Usage

OpenAI's and Anthropic's API documentation both describe 429 and 5xx errors as retryable with backoff and 400 errors as problems with the request that need fixing first. Validation errors belong in the second group.

LangGraph's RetryPolicy encodes the same idea. Its default retry_on skips ValueError and similar data errors and retries connection errors and 5xx responses.

Track the two failure types as separate metrics. A rise in service errors points to a provider problem. A rise in validation errors usually points to a prompt or schema change or a new kind of input.

---

## 11. Hands-on Project

Here is a graph that handles both kinds of failure in the right place. RetryPolicy with an explicit retry_on retries only service errors. ValidationError is caught inside the node and a router allows one correction attempt before sending the case to human review. You need an OPENAI_API_KEY to run it.

```python
from typing import TypedDict
import openai
from pydantic import BaseModel, Field, ValidationError
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END
from langgraph.types import RetryPolicy

class ExtractedOrder(BaseModel):
    quantity: int = Field(gt=0, description="Number of units ordered")

model = ChatOpenAI(model="gpt-4o-mini", max_retries=0)
structured_model = model.with_structured_output(ExtractedOrder)

class State(TypedDict):
    request: str
    quantity: int
    error_message: str
    attempts: int

def extract_order(state: State) -> dict:
    prompt = "Extract the order quantity exactly as written. Do not change it.\n" + state["request"]
    if state["error_message"]:
        prompt += f"\nYour previous answer failed this check: {state['error_message']}"
    try:
        result = structured_model.invoke(prompt)
        return {"quantity": result.quantity, "error_message": "", "attempts": state["attempts"] + 1}
    except ValidationError as e:
        return {"error_message": e.errors()[0]["msg"], "attempts": state["attempts"] + 1}

def route(state: State) -> str:
    if not state["error_message"]:
        return "done"
    if state["attempts"] < 2:
        return "correct"
    return "human_review"

def human_review(state: State) -> dict:
    print("Sent to a human:", state["request"], "|", state["error_message"])
    return {}

service_retry = RetryPolicy(
    retry_on=(openai.APIConnectionError, openai.RateLimitError, openai.InternalServerError),
    max_attempts=3,
)

builder = StateGraph(State)
builder.add_node("extract_order", extract_order, retry_policy=service_retry)
builder.add_node("human_review", human_review)
builder.add_edge(START, "extract_order")
builder.add_conditional_edges(
    "extract_order", route,
    {"done": END, "correct": "extract_order", "human_review": "human_review"},
)
builder.add_edge("human_review", END)
graph = builder.compile()

result = graph.invoke({"request": "Order for negative 5 units", "quantity": 0, "error_message": "", "attempts": 0})
print(result)
```

Run this script and check the printed result. The request asks for a negative quantity which no honest extraction can make valid. The first attempt fails validation and the correction attempt fails again. The graph then sends the order to human review instead of letting the model invent a positive number. A connection error at any point would instead be retried by the RetryPolicy.

---

## 12. Production Tips & Debugging

- Catch pydantic.ValidationError separately from your provider SDK's service errors. Do not rely on except ConnectionError for SDK errors.
- Allow at most one or two correction attempts and then escalate to a human.
- Track validation and service failures as separate metrics since they point to different underlying problems.

> **Common mistake**
> 
> Setting RetryPolicy(retry_on=Exception) on a node that can raise both service errors and validation errors. Validation failures then get blind retries that cost money and rarely succeed because nothing about the request changed between attempts.

---

## 13. Summary

Validation errors are different from service failures and blindly retrying the exact same request never fixes them needing Module 17's Self-Correction instead.

- Catch validation exceptions separately from service exceptions routing each to the strategy actually capable of resolving it.
- Track both failure types independently since they represent different operational categories.
- The final topic in this module Recovery Flow synthesizes every resilience pattern from this module into one coherent strategy.

