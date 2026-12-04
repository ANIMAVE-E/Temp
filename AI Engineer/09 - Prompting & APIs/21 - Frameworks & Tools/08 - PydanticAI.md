# PydanticAI

*AI Engineer › Prompting & APIs › Frameworks & Tools* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/pydanticai

The previous lesson covered Semantic Kernel integrating AI capability into existing applications. This lesson covers PydanticAI a framework focused on type safety: making sure a model's reply is validated against a defined Python type before your application ever touches it.

![A Python application needing reliable typed AI output given it by PydanticAI enforcing a defined type on the model reply resulting in the application receiving validated type-safe data](../images/pydanticai/1785916559669-312931945.png)

*This is exactly what PydanticAI provides: enforcing a defined type on a model's reply so the application receives validated type-safe data.*

---

## 1. Introduction

### 1.1 What is it?

PydanticAI is an open source Python agent framework from the team that builds Pydantic. You create an Agent with a model an output type and optional tools. PydanticAI asks the model for output in that shape validates the reply with Pydantic and gives your code a real Python object instead of raw text.

It is more than a validator. It also handles tool calling dependency injection streaming retries and usage tracking. It works with many providers such as OpenAI Anthropic Gemini Groq and Mistral through one Agent API.

### 1.2 Why does it exist?

Parsing model text by hand breaks easily. A missing field or a number written as words crashes your code later in some unrelated place. PydanticAI moves the check to the boundary: if the reply does not fit the type the error is sent back to the model and it gets another try. Your code only sees valid data or a clear exception.

### 1.3 Why should you learn it?

This builds directly on Pydantic models and structured outputs both covered earlier in this category applying that same type-safety discipline specifically to building AI applications.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A form with strict validated fields catches a mistake immediately rather than letting bad data flow silently into a system. PydanticAI gives a model's reply that same kind of strict immediate validation.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's Python application kept crashing on subtly malformed data parsed manually from model replies. Using PydanticAI to validate replies directly against a defined type caught these issues immediately and reliably.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Semantic Kernel covered in the previous lesson integrates AI into existing applications broadly. PydanticAI instead focuses specifically on making that integration type-safe and reliable in Python.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Agent | The main PydanticAI object. It holds the model instructions output type tools and dependency type |
| output_type | The Python type the run must return such as a Pydantic model. Older versions called it result_type |
| Tool | A Python function the model may call. Registered with @agent.tool (gets RunContext) or @agent.tool_plain (does not) |
| Dependencies | Objects such as a database client passed into a run with deps= and read inside tools through ctx.deps |
| RunContext | The context object passed to tools. It carries the dependencies and run details |
| Retry | When output or tool arguments fail validation PydanticAI sends the error back to the model and asks again up to a limit |

### 3.2 Fundamental principles

An untyped model call has the reply arrive as raw text parsed manually afterward. PydanticAI instead validates the reply directly against a defined Python type.

![Untyped model call having the reply arrive as raw text parsed manually afterward compared with PydanticAI validating the reply directly against a defined Python type](../images/pydanticai/1785916561594-835744967.png)

*This comparison shows exactly what makes PydanticAI reliable: direct validation against a defined type instead of manual error-prone parsing.*

### 3.3 Important components

- An Agent configured with a model string such as openai:gpt-4o-mini.
- An output_type that defines the shape of the final answer.
- Tools that let the model fetch data or act with validated arguments.
- A deps_type for dependency injection so tools do not use global variables.
- Built in retries when validation fails.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define a Pydantic model describing the expected output.
> - Send a request to the model through PydanticAI.
> - PydanticAI validates the reply against the defined model.
> - The application receives a validated type-safe Python object.

### 4.2 Internal processing

PydanticAI turns your output type into a JSON schema and gives it to the model usually as a special final result tool. When the model replies PydanticAI validates the arguments with Pydantic. If validation fails it sends the validation error back to the model as a retry prompt. If the model calls one of your tools PydanticAI validates the tool arguments runs the function and returns the result. The loop ends when a valid output arrives or the retry limit is hit.

![Defining a Pydantic model describing the expected output sending a request through PydanticAI PydanticAI validating the reply against the defined model application receiving a validated type-safe Python object](../images/pydanticai/1785916563416-122560811.png)

*This flow is exactly the practical process behind getting reliable type-safe output from a model in Python.*

### 4.3 Data flow

Your prompt and deps go into agent.run() or agent.run_sync(). Messages and tool results flow between the agent and the model. Out comes a run result where result.output is the validated object and result.usage() reports requests and tokens. Older code used result.data for the output.

![Key PydanticAI features including type-safe outputs validated against a defined Pydantic model tool integration letting the model call typed functions and dependency injection cleanly passing context into agent logic](../images/pydanticai/1785916565130-908880011.png)

*Recognizing these features together is exactly what a developer needs to build a reliable type-safe AI application in Python.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A Python application needing reliable validated AI output defines the expected output as a Pydantic model upfront. PydanticAI sends the request and validates the reply and the application uses the result as a normal type-safe Python object.

![A Python application needing reliable validated AI output expected output defined as a Pydantic model upfront PydanticAI sending the request and validating the reply application using the result as a normal type-safe Python object](../images/pydanticai/1785916566806-262223686.png)

*This end-to-end view is exactly how PydanticAI fits into a real Python application needing reliable validated AI output.*

### 5.2 Component interaction

- This builds on Pydantic models and output validation from the Structured Outputs module of this sub course.
- Semantic Kernel from the previous lesson targets existing enterprise apps in several languages. PydanticAI is Python only and type first.
- The next lesson covers LiteLLM calling many different model providers through one unified interface.

### 5.3 Scalability considerations

Create each Agent once at module level and reuse it. Pass per request data through deps not globals so the same agent can serve many users safely. Use the async agent.run() inside FastAPI handlers.

### 5.4 Where it fits in production

Production Python applications use PydanticAI wherever model output needs to reliably match a specific validated data shape.

---

## 6. Examples

### 6.1 Beginner example

An agent with output_type=bool that answers whether a customer review mentions a refund.

### 6.2 Intermediate example

An invoice extraction agent with an Invoice model that has vendor amount date and a 15 character GSTIN plus a tool that checks the vendor against your database.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An accounts payable pipeline reads supplier invoices as text and runs an extraction agent with output_type=Invoice. Invalid replies are retried automatically. Invoices that still fail go to a human queue instead of the accounting system.

---

## 7. Code Implementation

### 7.1 Complete implementation

First a runnable example using plain Pydantic that shows what PydanticAI does under the hood: validate a model reply and retry when it fails. The two fake replies stand in for model output.

```python
from datetime import date

from pydantic import BaseModel, Field, ValidationError


class Invoice(BaseModel):
    vendor: str
    amount_inr: float = Field(gt=0)
    invoice_date: date
    gst_number: str = Field(min_length=15, max_length=15)


fake_model_replies = [
    '{"vendor": "Sharma Traders", "amount_inr": "four thousand", "invoice_date": "2026-03-03", "gst_number": "27ABCDE1234F1Z5"}',
    '{"vendor": "Sharma Traders", "amount_inr": 4000, "invoice_date": "2026-03-03", "gst_number": "27ABCDE1234F1Z5"}',
]


def run_with_retries(replies, max_retries=2):
    feedback = None
    for attempt, raw in enumerate(replies[: max_retries + 1], start=1):
        try:
            invoice = Invoice.model_validate_json(raw)
            print(f"Attempt {attempt}: valid")
            return invoice
        except ValidationError as err:
            feedback = err.errors()[0]
            print(f"Attempt {attempt}: invalid field {feedback['loc'][0]} -> {feedback['msg']}")
    raise RuntimeError(f"Model never produced a valid Invoice: {feedback}")


invoice = run_with_retries(fake_model_replies)
print(type(invoice).__name__, invoice.vendor, invoice.amount_inr, invoice.invoice_date.year)
```

Output:

```text
Attempt 1: invalid field amount_inr -> Input should be a valid number, unable to parse string as a number
Attempt 2: valid
Invoice Sharma Traders 4000.0 2026
```

Now the same task with PydanticAI. Install it with pip install pydantic-ai and set OPENAI_API_KEY. It calls a paid model so the usage numbers change each run.

```python
from dataclasses import dataclass
from datetime import date

from pydantic import BaseModel, Field
from pydantic_ai import Agent, RunContext


class Invoice(BaseModel):
    vendor: str
    amount_inr: float = Field(gt=0)
    invoice_date: date
    gst_number: str = Field(min_length=15, max_length=15)


@dataclass
class Deps:
    known_vendors: set[str]


agent = Agent(
    "openai:gpt-4o-mini",
    deps_type=Deps,
    output_type=Invoice,
    instructions="Extract the invoice details from the text. Amounts are in rupees.",
)


@agent.tool
def is_known_vendor(ctx: RunContext[Deps], vendor: str) -> bool:
    """Check whether the vendor is already in our vendor list."""
    return vendor in ctx.deps.known_vendors


text = "Invoice from Sharma Traders dated 3 March 2026 for Rs 4,000. GSTIN 27ABCDE1234F1Z5."
result = agent.run_sync(text, deps=Deps(known_vendors={"Sharma Traders"}))
print(result.output)
print(result.usage())
```

### 7.2 Code explanation

- Field(gt=0) and the length limits on gst_number are real rules. Pydantic rejects replies that break them.
- In the first attempt the amount is the word four thousand so validation fails with a clear message. PydanticAI would send that message back to the model.
- Agent(...) takes a model string deps_type output_type and instructions.
- @agent.tool registers is_known_vendor. Its docstring becomes the tool description and ctx.deps gives access to the dependencies.
- run_sync returns a result whose output attribute is a validated Invoice object.

### 7.3 Best coding practices

- Put real constraints in the model (Field limits enums dates) so bad data fails early.
- Use deps for databases and API clients instead of globals.
- Write a docstring for every tool because the model reads it.
- Catch UnexpectedModelBehavior or the run error when retries run out and route the case to a fallback.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pydantic-ai: the full package with all model providers.
- pydantic-ai-slim: a smaller install where you pick providers with extras.
- pydantic: the validation library underneath covered in the Structured Outputs module.
- Pydantic Logfire: the team's observability tool which integrates directly with PydanticAI.

### 8.2 Frameworks

PydanticAI sits next to LangChain and LangGraph in the Python world. It is smaller and more type focused. Many teams use it for single agents and extraction and use LangGraph when they need complex multi step graphs. PydanticAI also has its own graph library for state machines.

### 8.3 Tools

Type checkers such as mypy and pyright understand Agent generics so wrong dependency or output types are caught before runtime. TestModel and FunctionModel let you write unit tests that never call a real model.

### 8.4 When to use each

Use PydanticAI when a Python app needs typed outputs and a few tools with little boilerplate. Use a provider's native structured output feature when you call only one provider and need nothing else. Use LangGraph when the workflow has many branching steps and saved state.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- PydanticAI catches malformed model output immediately through validation rather than letting it flow silently downstream.
- It gives Python applications reliable type-safe data to work with directly.

### 9.2 Drawbacks

- It is Python only.
- Retries on validation errors cost extra model calls.
- The API changed in early versions (result_type to output_type and result.data to result.output) so older tutorials need small updates.

### 9.3 Trade-offs

PydanticAI trades some upfront model definition effort for significantly more reliable type-safe AI output in Python.

### 9.4 Common mistakes

- Not handling validation errors explicitly letting a malformed reply crash unexpectedly downstream.
- Defining an overly complex Pydantic model when a simpler one would capture the expected output just as well.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice defines a clear Pydantic model for every AI-powered function's output and handles validation errors explicitly.

### 10.2 Optimization techniques

Keep Pydantic models as simple as the actual expected output requires avoiding unnecessary complexity.

### 10.3 Performance recommendations

Test model validation against a range of realistic replies confirming it reliably catches genuinely malformed output.

---

## 11. Real Company Usage

### 11.1 Pydantic team

Pydantic Services the company behind Pydantic builds and maintains PydanticAI as open source on GitHub. Version 1.0 was released in 2025 with a stability promise for its API.

### 11.2 Pydantic as the common layer

Pydantic itself is used inside the OpenAI and Anthropic Python SDKs LangChain and FastAPI. That is why the PydanticAI approach feels familiar to most Python developers.

### 11.3 Logfire users

Teams that already use Pydantic Logfire for tracing often pick PydanticAI because agent runs tool calls and token usage appear in the same dashboard.

### 11.4 Production architecture

A typical setup defines agents once at import time passes database and HTTP clients as deps runs agents with await agent.run() inside FastAPI routes sets usage limits and sends traces to Logfire or another OpenTelemetry backend.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool defining a typed model and validating sample model replies against it.

### 12.2 Step-by-step implementation

1. Run the Pydantic example and add a field for the invoice number with a pattern rule.
2. Add a third fake reply and confirm the retry loop stops after max_retries.
3. Port it to PydanticAI with output_type=Invoice.
4. Add a tool that looks up the vendor and test it with TestModel so no API key is needed.

### 12.3 Production-ready approach

A production-ready approach defines clear typed models for every AI output validates every reply and handles validation failures explicitly and gracefully.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are using result.data or result_type from old examples calling run_sync inside an already running event loop such as a FastAPI async route and making a field so strict that the model can never satisfy it so every run burns all retries.

### 13.2 Debugging techniques

When validation fails unexpectedly compare the raw model reply directly against the defined Pydantic model to find the mismatch.

### 13.3 Monitoring

Monitor how often validation fails over time especially after changing a prompt or the underlying model.

### 13.4 Logging

Log both the raw reply and the validation result supporting debugging of unexpected validation failures.

### 13.5 Security

Treat validated data as trusted only after it passes validation since the raw reply itself is still untrusted model-generated text.

### 13.6 Cost optimization

Catching malformed output early through validation avoids wasted downstream processing on data that would have failed anyway.

---

## 14. Summary

### 14.1 Key takeaways

- PydanticAI is a Python agent framework built around typed validated outputs.
- An Agent has a model an output_type instructions tools and deps.
- Validation errors are sent back to the model as retries.
- Use result.output to read the validated object.

### 14.2 Important points to remember

- Define a clear Pydantic model for every AI-powered function's output.
- Handle validation errors explicitly.
- The next lesson covers LiteLLM calling many different model providers through one unified interface.

### 14.3 Quick revision

PydanticAI gives an Agent a Pydantic output type validates every reply retries on errors and returns a real Python object. The next lesson covers LiteLLM calling many different model providers through one unified interface.

