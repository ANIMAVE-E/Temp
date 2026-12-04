# Self-Correction

*AI Engineer › LangGraph › Planning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/self-correction

Reflection covered open-ended self-review. The model looks over its own work for whatever might be wrong. Self-correction is narrower and more concrete. It fixes one specific error that something outside the model has already found. You already built this pattern in Module 16's Coding Agent. There a real Python exception from running generated code was fed straight back into the next attempt.

The difference matters. Reflection asks "is anything wrong here?" and the answer is open-ended. Self-correction already knows what is wrong. The signal comes from a failing test or a schema validation error or an execution exception. The model only has to fix that one concrete problem.

![A concrete verified error fed back to fix specifically that producing a corrected attempt](../images/self-correction/1786089383559-14098229.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Module 16's coding agent already showed this pattern. Its generated code was actually run. When Python raised an exception the exact traceback went into the next prompt. The model then fixed that reported error instead of guessing what might be wrong through open-ended reflection.

### 1.2 The business problem

> 💡 **The business problem**
> 
> When a verified error already exists an open-ended self-review wastes tokens rediscovering something you already know. Worse the model may "fix" parts that were fine and miss the real failure. Teams need a loop that spends every retry on the exact problem a checker found.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Self-correction feeds a concrete and already verified error straight back for a focused fix. It is cheaper and more reliable than open-ended reflection whenever a program can tell you exactly what failed.

---

## 2. Core Concepts

### 2.1 Starting from a concrete verified error

Self-correction always starts from something specific that is known to be wrong. Examples are a failing unit test or a Pydantic validation error or an exception from running code. This is the same signal you met in Module 9's Tool Errors topic.

The key word is external. Research by Huang and others in 2023 titled "Large Language Models Cannot Self-Correct Reasoning Yet" found that when a model was simply asked to review its own reasoning answer with no outside feedback it often did not improve and sometimes changed a correct answer into a wrong one. A real checker removes that guesswork.

### 2.2 Feeding the specific error back

The exact error message goes into the next attempt's prompt. Keep it short and precise such as "city: Field required" rather than a vague line like "your answer was wrong". Include the previous output too when the model needs to see what it produced.

### 2.3 Verification confirms the fix

After a correction attempt the same check that caught the error runs again. In Module 16's Coding Agent that check was running the code. For structured data it is usually schema validation. The fix only counts when this check passes.

### 2.4 Looping until genuinely fixed

Self-correction is a loop. It uses Module 4's Loop Edge pattern and repeats until verification passes or a maximum attempt count is reached. The cap matters because some errors cannot be fixed by the model at all. A missing fact in the input is one example.

| Pattern | Starting Point | Stops When |
|---|---|---|
| Reflection | An open-ended "is anything wrong" question | The reviewer finds nothing more to change |
| Self-correction | A concrete error found by a checker | The same checker passes or the attempt cap is hit |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow self-correction**
> 
> - Run the check on the first attempt. It reports a concrete error if one exists.
> - Put that exact error text into the next attempt's prompt.
> - Generate a corrected attempt aimed only at that error.
> - Run the same check again. Loop until it passes or the attempt cap is reached.
> - If the cap is reached return the last error so the caller can fall back or ask a human.

![Reflection being open-ended self-review that might find nothing versus self-correction fixing one specific already-known error](../images/self-correction/1786089385574-163175835.png)

---

## 4. Architecture & System Design

### 4.1 Verification drives the whole cycle

The checker drives the whole cycle. It decides whether a retry happens and it writes the message the model sees next. That is why the quality of the check matters more than the wording of the retry prompt. A loop with a weak checker is just guessing with extra steps.

| Checker | Error Signal Fed Back | Typical Use |
|---|---|---|
| Pydantic or JSON Schema validation | Field name and reason such as "price: Input should be greater than 0" | Structured extraction |
| Running the code | Exception type and message or traceback | Code generation |
| Unit tests | Name of the failing test and its assertion message | Coding agents |
| Tool argument validation | Which argument was invalid and why | Tool calling agents |

---

## 5. Examples

### 5.1 A simple example

A self-correction loop for a data extraction task. The model first leaves out a required field. Pydantic reports exactly which field failed. The second attempt fixes only that. A fake model stands in for the LLM here so the script runs offline and you can see the loop clearly.

```python
from pydantic import BaseModel, ValidationError


class Person(BaseModel):
    age: int
    city: str


def fake_model(prompt: str) -> str:
    if "city: Field required" in prompt:
        return '{"age": 34, "city": "Pune"}'
    return '{"age": 34}'


def short_errors(error: ValidationError) -> str:
    return "; ".join(f"{'.'.join(map(str, e['loc']))}: {e['msg']}" for e in error.errors())


request = "Ravi is 34 years old and lives in Pune"
error = ""
for attempt in range(1, 4):
    prompt = f"Extract age and city as JSON from: {request}"
    if error:
        prompt += f"\nYour last answer failed validation with: {error}. Fix exactly that."
    raw = fake_model(prompt)
    try:
        person = Person.model_validate_json(raw)
        print(f"Attempt {attempt}: valid {person.model_dump()}")
        break
    except ValidationError as exc:
        error = short_errors(exc)
        print(f"Attempt {attempt}: failed with {error}")

```

Output:

```text
Attempt 1: failed with city: Field required
Attempt 2: valid {'age': 34, 'city': 'Pune'}
```

### 5.2 A slightly bigger example

The same loop applied to generated code. This is the Module 16 Coding Agent idea in its smallest form. The checker is simply running the code. The exception message becomes the feedback for the next attempt.

```python
import traceback

ATTEMPTS = [
    'total = 799 + 1299\nresult = "Order total: " + total',
    'total = 799 + 1299\nresult = "Order total: " + str(total)',
]


def fake_coder(prompt: str) -> str:
    return ATTEMPTS[1] if "TypeError" in prompt else ATTEMPTS[0]


def run(code: str) -> tuple[str, str]:
    scope = {}
    try:
        exec(code, scope)
        return scope["result"], ""
    except Exception:
        return "", traceback.format_exc(limit=0).strip()


task = "Write Python that stores the order total of 799 and 1299 as text in result"
error = ""
for attempt in range(1, 4):
    prompt = task if not error else f"{task}\nYour code raised:\n{error}\nFix only that problem."
    output, error = run(fake_coder(prompt))
    if not error:
        print(f"Attempt {attempt}: {output}")
        break
    print(f"Attempt {attempt}: {error}")

```

Output:

```text
Attempt 1: TypeError: can only concatenate str (not "int") to str
Attempt 2: Order total: 2098
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An invoice extraction agent sends each extracted record through a Pydantic schema. When the GSTIN field is missing or has the wrong length the validator error names that field. Only that error goes back to the model with the invoice text. Records that still fail after three attempts move to a human review queue instead of reaching the accounts system.

---

## 6. Code Implementation

A LangGraph self-correction loop. One node generates JSON. Another node checks it and names the missing fields. A conditional edge loops back with that exact error until the check passes or three attempts are used.

```python
import json
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini")
REQUIRED = ["age", "city"]


class State(TypedDict):
    request: str
    output: dict
    error: str
    attempts: int


def parse_json(text: str) -> dict:
    text = text.strip().removeprefix("```json").removeprefix("```").removesuffix("```").strip()
    try:
        data = json.loads(text)
    except json.JSONDecodeError:
        return {}
    return data if isinstance(data, dict) else {}


def generate_output(state: State) -> dict:
    prompt = f'Extract age and city as JSON from: {state["request"]}. Respond with only JSON.'
    if state["error"]:
        prompt += f"\nYour previous attempt had this specific error: {state['error']}. Fix exactly that."
    response = model.invoke(prompt)
    return {"output": parse_json(response.content), "attempts": state["attempts"] + 1}


def verify_output(state: State) -> dict:
    missing = [field for field in REQUIRED if field not in state["output"]]
    if missing:
        return {"error": f"Missing required field(s): {', '.join(missing)}"}
    return {"error": ""}


def should_retry(state: State) -> str:
    if not state["error"] or state["attempts"] >= 3:
        return "done"
    return "retry"


builder = StateGraph(State)
builder.add_node("generate_output", generate_output)
builder.add_node("verify_output", verify_output)
builder.add_edge(START, "generate_output")
builder.add_edge("generate_output", "verify_output")
builder.add_conditional_edges("verify_output", should_retry, {"retry": "generate_output", "done": END})

graph = builder.compile()
result = graph.invoke({"request": "Ravi is 34 years old and lives in Pune", "output": {}, "error": "", "attempts": 0})
print(result["output"])
print("Status:", result["error"] or "Valid")
print("Attempts:", result["attempts"])

```

This needs an OPENAI_API_KEY. The parse_json helper removes markdown code fences because chat models often wrap JSON in them. Without it a perfectly good answer would count as an error. The request now includes the city. The original example asked for a city that was not in the text at all so no retry could ever fix it. That is exactly the kind of unfixable error the attempt cap exists for.

---

## 7. Libraries & Ecosystem

- Pydantic gives precise field level validation errors that make good feedback text.
- Instructor is an open source library that wraps LLM calls with a Pydantic response model. When validation fails it re-asks the model with the validation error included. The max_retries setting controls how many times.
- LangGraph's prebuilt ToolNode by default turns an invalid tool argument error into a ToolMessage. The model sees the exact problem and can call the tool again with corrected arguments.
- Module 9's Tool Errors and Custom Tools patterns and Module 4's Loop Edge give the verification and loop pieces used in this lesson.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- More focused and cheaper than open-ended reflection when the exact problem is already known.
- A concrete error message gives the model far more useful information than a vague review request.
- The stopping rule is objective. The loop ends when a program says the output is valid not when the model feels confident.

### 8.2 Limitations

- Only works when a real verification step exists to catch the error in the first place.
- Cannot fix errors caused by missing information. If the input never mentions a city no number of retries will produce a correct one.
- Each retry costs another model call and adds latency. Needs a maximum attempt cap as in Module 4's loop safety guidance.

### 8.3 Alternatives to consider

Self-correction refines one attempt. When the first attempt picks a bad overall approach no amount of fixing helps. Tree of Thoughts is the next topic in this module. It explores several different approaches and keeps the most promising ones.

---

## 9. Best Practices

- Build a real verification step first. Self-correction is only as good as the errors it can detect.
- Feed back the exact error message and the field or line it refers to. Do not send a vague summary.
- Prefer schema validation or execution over asking another LLM whether the output is fine.
- Cap the attempt count and decide in advance what happens when the cap is hit. Options are a fallback model or a default value or human review.

---

## 10. Real Company Usage

Self-correction with an external checker is used widely in public tools and libraries. Coding agents such as Claude Code run the tests or the program and read the failure output before editing again. The Instructor library retries structured extraction with Pydantic validation errors. LangGraph's ToolNode feeds tool argument validation errors back to the model.

Teams that build these loops spend most of their effort on the checker. A missing or weak check means self-correction never triggers when it should and bad output passes as valid.

The research result mentioned earlier explains why. Without external feedback a model reviewing itself often cannot tell a right answer from a wrong one. With a concrete error from a test or validator the model has real information to act on.

---

## 11. Hands-on Project

Here is a working self-correction loop for product data. The checker reports every failing field in one message and keeps a history of each check so you can see how the output improved.

```python
import json
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-4o-mini")


class State(TypedDict):
    request: str
    output: dict
    error: str
    attempts: int
    history: list


def parse_json(text: str) -> dict:
    text = text.strip().removeprefix("```json").removeprefix("```").removesuffix("```").strip()
    try:
        data = json.loads(text)
    except json.JSONDecodeError:
        return {}
    return data if isinstance(data, dict) else {}


def generate_output(state: State) -> dict:
    prompt = (
        f'Extract product_name (string) and price (positive number) as JSON from: {state["request"]}. '
        "Respond with only JSON."
    )
    if state["error"]:
        prompt += f"\nFix this specific error from the last attempt: {state['error']}"
    response = model.invoke(prompt)
    return {"output": parse_json(response.content), "attempts": state["attempts"] + 1}


def verify_output(state: State) -> dict:
    errors = []
    output = state["output"]
    if not isinstance(output.get("product_name"), str) or not output.get("product_name"):
        errors.append("Field 'product_name' must be a non-empty string")
    price = output.get("price")
    if isinstance(price, bool) or not isinstance(price, (int, float)) or price <= 0:
        errors.append(f"Field 'price' must be a positive number, got {price!r}")
    error = "; ".join(errors)
    return {"error": error, "history": state["history"] + [error or "valid"]}


def should_retry(state: State) -> str:
    if not state["error"] or state["attempts"] >= 3:
        return "done"
    return "retry"


builder = StateGraph(State)
builder.add_node("generate_output", generate_output)
builder.add_node("verify_output", verify_output)
builder.add_edge(START, "generate_output")
builder.add_edge("generate_output", "verify_output")
builder.add_conditional_edges("verify_output", should_retry, {"retry": "generate_output", "done": END})

graph = builder.compile()
result = graph.invoke({
    "request": "The new wireless mouse costs 799 rupees",
    "output": {}, "error": "", "attempts": 0, "history": [],
})
print(result["output"])
print("Verification history:", result["history"])
print("Final status:", result["error"] or "Valid")
print("Attempts:", result["attempts"])

```

Run this with an OPENAI_API_KEY set. A typical run where the model first returns the price as text prints the output below. If the model gets it right the first time the history has a single "valid" entry and Attempts is 1.

```text
{'product_name': 'wireless mouse', 'price': 799}
Verification history: ["Field 'price' must be a positive number, got '799 rupees'", 'valid']
Final status: Valid
Attempts: 2
```

---

## 12. Production Tips & Debugging

- Invest in thorough verification logic. Self-correction can only fix errors the check actually catches.
- Always pass the exact error text back into the correction prompt and not a vague paraphrase.
- Report all failing fields in one message so the model can fix them together instead of one per retry.
- Track how many runs pass on the first attempt and how many hit the cap. A high cap rate means the prompt or the input data needs work.

> **Common mistake**
> 
> Building a self-correction loop on a weak checker. If the check misses a real error the flawed output passes as valid and the loop never runs. The second common mistake is retrying errors the model cannot fix such as information that is not in the input.

---

## 13. Summary

Self-correction feeds a concrete and already verified error straight back for a targeted fix. It beats open-ended reflection whenever a program can say exactly what failed.

- It depends entirely on a real checker such as schema validation or tests or running the code.
- It reuses Module 9's error handling and Module 4's Loop Edge. Module 16's Coding Agent was the first example of it.
- Always cap attempts and plan what happens when the cap is hit.
- The next topic Tree of Thoughts explores several different approaches instead of fixing one.

