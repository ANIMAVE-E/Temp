# Parameter Accuracy

*AI Engineer › AI Safety & Evaluation › Agent Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/parameter-accuracy

Tool Sequence Accuracy in the previous lesson checked whether calls happen in an allowed order. This lesson closes the tool usage family with Parameter Accuracy. It checks whether the argument values passed into a tool call are correct for what the user asked.

![An agent calling the right tool in the right order with a specific set of values parameter accuracy checking whether those specific values are actually correct the final precise detail standing between a working call and a genuine failure](../images/parameter-accuracy/1785965634075-41693635.png)

*This is exactly what parameter accuracy checks: whether the specific values passed into a tool call are genuinely correct the final precise detail before real execution.*

---

## 1. Introduction

### 1.1 What is it?

Parameter Accuracy checks whether the arguments an agent passes into a tool call are correct. It has two layers. Schema validity asks whether each value has the right type and format, for example a date in YYYY-MM-DD. Semantic correctness asks whether the value is the right one for this request, for example the date the user actually asked for.

It is reported in two ways. Parameter-level accuracy is the share of individual arguments that are correct. Call-level exact match is the share of calls where every argument is correct and no unexpected argument was added.

### 1.2 Why does it exist?

Tool Selection Accuracy and Tool Sequence Accuracy both covered earlier check whether the right tool gets called at the right time. Parameter Accuracy exists to check the final precise detail: whether the actual values passed into that call are correct.

### 1.3 Why should you learn it?

Wrong arguments are one of the most common reasons a correctly chosen tool still fails, and they also cause silent errors: a booking for the wrong date succeeds and nobody notices until the customer reaches the airport. Many agent-fault failures in Tool Calling Success Rate trace back to this metric.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Dialing the right general phone number but transposing two digits still fails to reach the intended person even with the correct overall approach. Parameter accuracy checks an agent's tool calls for that same kind of precise final detail correctness.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A flight booking agent chose the right tool in the right order but users in India often typed dates as 24/12. The model sometimes passed "24/12/2026" and the API rejected it. Worse, on a few occasions it passed 2026-12-04 after misreading a message, and the booking went through. Schema validation caught the first problem. Only a semantic parameter check against the user's request caught the second.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Tool Selection Accuracy and Tool Sequence Accuracy both covered earlier check the broader choices. Parameter Accuracy is needed to check the final precise input values that ultimately determine whether a call genuinely works.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Parameter | A specific input value passed into a tool call |
| Parameter mismatch | A wrong missing or malformed value passed into a call |
| Parameter accuracy | The fraction of tool calls with genuinely correct parameter values |

### 3.2 Fundamental principles

Tool Selection Accuracy and Tool Sequence Accuracy check whether the right tool is called at the right time. Parameter Accuracy checks what goes inside that call.

Schema checks are cheap and should run on every call before execution. Semantic checks need an expected value from a labelled test case or a judge that reads the conversation. A value can pass the schema and still be wrong. "BOM" is a valid airport code even when the user asked for Bengaluru (BLR).

![Tool Selection Accuracy and Sequence both covered earlier checking whether the right tool gets called at the right time compared with Parameter Accuracy checking whether the actual values passed into that call are correct](../images/parameter-accuracy/1785965636309-972887492.png)

*This comparison shows exactly how parameter accuracy checks the final precise detail beyond the broader selection and ordering choices.*

### 3.3 Important components

- A schema for every tool with types, formats, ranges and allowed values.
- Expected arguments for each test case, written from the user request.
- Normalisers that treat equal values as equal, such as "del" and "DEL" or two formats of the same date.
- A comparison that reports missing, extra, wrong and invalid-format parameters separately.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - An agent prepares to call a correctly chosen tool at the correct time.
> - The agent fills in specific parameter values for that tool call.
> - Those parameter values are checked against the genuinely correct expected values.
> - A parameter accuracy score reflects whether the call's actual inputs were genuinely right.

### 4.2 Internal processing

For each expected parameter the evaluator checks it is present, normalises both values and compares them. Format failures, such as a date that cannot be parsed, are kept separate from wrong values because they have different fixes. Arguments that are present but not expected are listed as extra. Extra arguments are a common sign of the model inventing options.

![An agent preparing to call a correctly chosen tool at the correct time the agent filling in specific parameter values for that tool call those parameter values checked against the genuinely correct expected values a parameter accuracy score reflecting whether the call's actual inputs were genuinely right](../images/parameter-accuracy/1785965637990-5348200.png)

*This flow is exactly the practical process behind checking the final precise detail of a tool call's actual parameter values.*

### 4.3 Data flow

Test cases with expected arguments flow into the agent. The tool call arguments are extracted from the model response as JSON. Schema validation runs first, then the comparison with expected values. Results are aggregated per tool and per parameter, which quickly shows patterns such as "travel_date wrong in 14 percent of calls".

![Why parameter accuracy matters as the final precise execution detail including a correctly selected correctly ordered tool call still being able to fail from a wrong parameter directly explaining many real cases of Tool Calling Success Rate covered earlier actually failing and closing out the Tool Usage family alongside Selection Calling Success and Sequence all covered earlier](../images/parameter-accuracy/1785965639682-110940682.png)

*Recognizing these benefits together is exactly why parameter accuracy completes the full picture of real tool-use execution quality.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A correctly selected correctly sequenced tool call ready to execute has the specific parameter values filled into that call checked for genuine correctness. A wrong missing or malformed parameter value is identified directly producing a score confirming whether the final execution detail was actually right.

![A correctly selected correctly sequenced tool call ready to execute the specific parameter values filled into that call checked for genuine correctness a wrong missing or malformed parameter value identified directly a parameter accuracy score confirming whether the final execution detail was actually right](../images/parameter-accuracy/1785965641372-678652130.png)

*This end-to-end view is exactly how parameter accuracy verifies the final precise detail of a real tool call's inputs.*

### 5.2 Component interaction

- The next lesson covers Reasoning Evaluation: checking the quality of the agent's reasoning steps.
- This closes the tool usage family after Tool Selection Accuracy, Tool Calling Success Rate and Tool Sequence Accuracy.
- Many invalid_arguments failures counted by Tool Calling Success Rate are explained in detail by this metric.

### 5.3 Scalability considerations

Schema validation is microseconds per call and can run on all production traffic. Semantic checks need ground truth, so they run on a labelled test set, or an LLM judge runs on a sample of production calls with the conversation and the arguments side by side.

### 5.4 Where it fits in production

Schema validation sits inside every tool wrapper as a guard. Semantic parameter accuracy runs in offline evaluation before each release and on sampled traffic for high-stakes tools such as payments, bookings and data deletion.

---

## 6. Examples

### 6.1 Beginner example

User: "Book 2 seats Delhi to Mumbai on 24 December." Expected arguments: origin DEL, destination BOM, travel_date 2026-12-24, passengers 2. The agent sends origin DEL, destination BOM, travel_date 2026-12-24, passengers 1. Three of four parameters are correct so parameter accuracy is 0.75. The call is not an exact match. The schema check alone would pass this call because 1 is a valid number of passengers.

### 6.2 Intermediate example

Schema checks catch format errors before any real call is made. This Pydantic model describes a flight search tool. The same model can produce the JSON schema you send to the LLM with FlightSearch.model_json_schema(), so the tool definition and the validator never drift apart.

```python
from datetime import date
from typing import Literal

from pydantic import BaseModel, Field, ValidationError


class FlightSearch(BaseModel):
    origin: str = Field(pattern=r"^[A-Z]{3}$", description="IATA airport code such as DEL")
    destination: str = Field(pattern=r"^[A-Z]{3}$")
    travel_date: date
    passengers: int = Field(ge=1, le=9)
    cabin: Literal["economy", "business"] = "economy"


for args in [
    {"origin": "DEL", "destination": "BOM", "travel_date": "2026-12-24", "passengers": 2},
    {"origin": "Delhi", "destination": "BOM", "travel_date": "24/12/2026", "passengers": 0},
]:
    try:
        FlightSearch.model_validate(args)
        print("valid")
    except ValidationError as exc:
        print(sorted(e["loc"][0] for e in exc.errors()))
# valid
# ['origin', 'passengers', 'travel_date']
```

The second call fails on three fields: the origin is a city name and not a code, the date is not ISO format and passengers is below 1. The error list is specific enough to send back to the model so it can fix its own call.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A food delivery support agent issues refunds with an amount parameter. A weekly sample of 200 refund calls is checked by an LLM judge that reads the chat and the arguments. It finds 6 calls where the agent refunded the full order instead of the one missing item. Every one of those calls passed schema validation. The team adds a rule that the amount must match the listed price of the items named by the customer and adds those 6 chats to the test set.

---

## 7. Code Implementation

### 7.1 Complete implementation

This comparison checks actual arguments against expected ones. It normalises case and dates, separates wrong values from invalid formats and lists extra arguments.

```python
from datetime import date


def normalise(name, value):
    if isinstance(value, str):
        value = value.strip()
        if name.endswith("date"):
            try:
                return date.fromisoformat(value)
            except ValueError:
                return ("invalid_format", value)
        return value.lower()
    return value


def compare_params(actual, expected):
    report = {"missing": [], "extra": [], "wrong": [], "invalid_format": []}
    for name, exp in expected.items():
        if name not in actual:
            report["missing"].append(name)
            continue
        got = normalise(name, actual[name])
        if isinstance(got, tuple) and got[0] == "invalid_format":
            report["invalid_format"].append(name)
        elif got != normalise(name, exp):
            report["wrong"].append(name)
    report["extra"] = [n for n in actual if n not in expected]
    correct = len(expected) - len(report["missing"]) - len(report["wrong"]) - len(report["invalid_format"])
    report["param_accuracy"] = round(correct / len(expected), 2)
    report["exact_call"] = correct == len(expected) and not report["extra"]
    return report


if __name__ == "__main__":
    expected = {"origin": "DEL", "destination": "BOM", "travel_date": "2026-12-24", "passengers": 2}
    actual = {"origin": "del", "destination": "BLR", "travel_date": "24/12/2026", "passengers": 2, "cabin": "business"}
    print(compare_params(actual, expected))
# {'missing': [], 'extra': ['cabin'], 'wrong': ['destination'], 'invalid_format': ['travel_date'], 'param_accuracy': 0.5, 'exact_call': False}
```

### 7.2 Code explanation

- normalise lowercases strings and parses any parameter ending in date as an ISO date. A value that cannot be parsed is marked invalid_format.
- origin "del" matches "DEL" after normalising so it is not counted as wrong.
- destination BLR is a valid code but the wrong value, so it is listed under wrong. Only a semantic check finds this.
- travel_date "24/12/2026" is listed under invalid_format, which points to a prompt or schema description fix.
- cabin was never requested so it is listed as extra and exact_call is False. Two of four expected parameters are correct so param_accuracy is 0.5.

### 7.3 Best coding practices

- Define every tool's arguments with a typed schema and generate the tool definition from it.
- Put formats and examples in the parameter descriptions, such as "IATA code like DEL".
- Use enums for small fixed sets of values so the model cannot invent new ones.
- Report missing, extra, wrong and invalid-format separately because each has a different fix.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Pydantic validates arguments and generates JSON Schema for tool definitions.
- The MCP Python SDK builds a tool's input schema from the type hints of the decorated function.
- OpenAI function calling supports strict mode, which makes the model's arguments follow the JSON schema exactly. It guarantees schema validity but not semantic correctness.
- The Berkeley Function Calling Leaderboard checks generated calls by parsing them and comparing function names, required parameters and allowed values.

### 8.2 Frameworks

Agent frameworks such as LangChain, LangGraph and the OpenAI Agents SDK validate tool arguments against the tool schema before running the tool and can return the validation error to the model. Check your framework's docs for how it reports these errors so your evaluator can count them.

### 8.3 Tools

An evaluation dataset for this metric stores each user request with the exact expected arguments. Include tricky inputs from real users: relative dates such as "next Friday", Indian number formats such as "1.5 lakh", city names instead of codes and messages with two possible dates.

### 8.4 When to use each

| Check | What it catches | When to run |
|---|---|---|
| Schema validation | Wrong types, formats, ranges, unknown values | Every call before execution |
| Comparison with expected values | Valid but wrong values, missing and extra arguments | Offline test set |
| LLM judge on the conversation | Wrong values when no labelled answer exists | Sampled production traffic |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A correctly selected correctly ordered tool call can still fail from a wrong parameter.
- It directly explains many real cases of Tool Calling Success Rate covered earlier actually failing.

### 9.2 Drawbacks

- Defining a genuinely complete correct schema for every tool takes real upfront effort.
- A parameter can be technically valid in format while still being the genuinely wrong value for the situation.

### 9.3 Trade-offs

Parameter accuracy checking trades some added schema-definition effort for precise actionable diagnosis of a call-level failure.

### 9.4 Common mistakes

- Checking only format validity without verifying the actual value is genuinely correct for the situation.
- Not defining a clear explicit schema making automated parameter checking inconsistent.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to validate every tool call against a schema before execution, return clear errors to the model, and keep a labelled test set for semantic parameter accuracy on high-stakes tools.

### 10.2 Optimization techniques

Resolve tricky values in code instead of asking the model to. For example give the model the current date in the system prompt or provide a resolve_date tool for phrases like "day after tomorrow". Fewer free-form values means fewer parameter mistakes.

### 10.3 Performance recommendations

Check parameter accuracy first when a tool call fails despite correct selection and sequencing since it is often the actual root cause.

---

## 11. Real Company Usage

Companies rarely publish internal agent metrics. These public sources show how parameter correctness is enforced and measured.

### 11.1 OpenAI strict function calling

OpenAI documents a strict option for function definitions. With it the model's arguments always match the supplied JSON schema. This removes format errors but the values can still be wrong for the request, which is why semantic checks remain necessary.

### 11.2 Berkeley Function Calling Leaderboard

BFCL evaluates generated calls by parsing them and checking the function name, that required parameters are present, and that each value has the right type and is one of the accepted answers. This is parameter accuracy at benchmark scale.

### 11.3 MCP input schemas

In the Model Context Protocol every tool publishes an inputSchema in JSON Schema form. Clients and servers can validate arguments against it, which gives one standard place to enforce parameter formats.

### 11.4 Production architecture

A typical setup generates tool schemas from typed models, validates every call before execution, returns validation errors to the model and logs both the arguments and the validation result. Offline tests compare arguments with expected values for each tool.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plan out a parameter accuracy checking process for an AI agent's tool calls.

### 12.2 Step-by-step implementation

1. Define an explicit schema for the expected parameters of a specific tool.
2. Run your agent on a sample of tasks calling that tool.
3. Check each call's actual parameters against the defined schema.
4. Describe a prompt fix that would reduce a recurring parameter mistake.

### 12.3 Production-ready approach

A production-ready approach validates parameters automatically before execution using findings to improve tool descriptions and reduce recurring mistakes.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an agent consistently passing a parameter in the wrong format like a date or currency value causing repeated real call failures.

### 13.2 Debugging techniques

Group parameter errors by tool and parameter name. If one parameter dominates, read its description in the tool definition. Most fixes are a clearer description, a format example, an enum or providing the missing context such as today's date.

### 13.3 Monitoring

Track the schema validation failure rate per tool and per parameter in production. A jump after a model update or a tool schema change is an early warning that calls will start failing.

### 13.4 Logging

Log the specific parameter mismatch found for every failed call supporting fast targeted debugging.

### 13.5 Security

Never trust argument values just because they pass the schema. Check that IDs belong to the current user, cap amounts on payment tools and block path or query values that try to reach other data. Secure Tool Calling in the Security module covers these checks in detail.

### 13.6 Cost optimization

Catching a parameter mistake before execution avoids the cost of a failed partially executed real-world action.

---

## 14. Summary

### 14.1 Key takeaways

- Parameter Accuracy checks whether the actual values passed into a tool call are genuinely correct.
- A correctly selected correctly ordered call can still fail from a wrong parameter.
- This completes the Tool Usage family alongside Selection Calling Success and Sequence all covered earlier.

### 14.2 Important points to remember

- Define an explicit schema for every tool's expected parameters.
- Check parameter accuracy first when a call fails despite correct selection and sequencing.
- The next lesson covers Reasoning Evaluation the broader discipline of checking an agent's reasoning quality.

### 14.3 Quick revision

Parameter Accuracy checks whether the specific input values an agent passes into a tool call are genuinely correct the final precise detail standing between a working call and a real failure. This completes the Tool Usage family of lessons in this module. The next lesson covers Reasoning Evaluation the broader discipline of checking an agent's reasoning quality.

