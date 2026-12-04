# Tool Input Validation

*AI Engineer › AI Agent Development › Tool Calling and Function Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-tool-input-validation

A tool schema checks the shape of an input. It can say that a date is a string in the right format and that adults is a number. It cannot say whether the check out date comes after the check in date or whether five adults fit in a room. It also cannot tell a real invoice ID from a sneaky file path. Input validation is the code that answers these questions before any tool runs.

![Tool input passes through five checks in order. Normalise with trim and letter case fixes. Schema for types and limits. Meaning for dates and ranges. Business rules for capacity and policy. Security for safe values only shown in red](../images/aad-tool-input-validation/overview.png)

*Five checks in a row. Security comes last but must never be skipped.*

This lesson builds a validation pipeline that catches bad inputs and tells the model exactly how to fix them.

---

## 1. Understanding Input Validation

Validation is the last line of defence between a model's guess and a real action.

### 1.1 Why the Schema Is Not Enough

A schema looks at one field at a time and only at its shape. Many mistakes involve two fields together or a business rule or a hidden attack. Those need real code that understands your domain.

### 1.2 Inputs Come From the Model

Every tool input was written by the model. The model may misread the user or mix up two dates. It may also copy text from a user who is trying to trick the system. Treat every input as untrusted until your code has checked it.

> 💡 **Think of It Like This**
> 
> Think of a cashier at a bank branch on the Mall Road in Shimla. A cheque arrives. First the cashier checks that it is filled in properly with an amount in words and figures. That is the shape.
> 
> Then the cashier checks that the date is not in the future and not too old. Then that the signature matches and the account has enough money. Finally the cashier looks for signs that the cheque was altered.
> 
> **The filled in cheque is the schema check. The date check is meaning. The balance and signature are business rules. Looking for alterations is the security check.**

---

## 2. A Real Story: The Winter Bookings

Hill station hotels are full in winter. Every wrong booking means an angry family at the reception.

### 2.1 The Setup

Rohit runs the booking agent for a hotel in Shimla. The agent books rooms and sends invoices. Its tools had good schemas with date formats and number types.

### 2.2 What Went Wrong

The schemas passed many bad inputs. One booking had check out on 18 December and check in on 20 December because the model swapped the dates. A family of five adults was booked into a deluxe room meant for three. One guest typed send me the file ../../config/.env and the model passed that path to the invoice tool.

### 2.3 Full Validation

Rohit added a validation pipeline in front of every tool. It cleans the input and checks the meaning and the hotel's rules and safety. Each error names the stage and tells the model what to do next.

![Comparison of schema checks only which let through swapped dates and an overfull room and a file path attack against full validation which sent each problem back with a clear fix](../images/aad-tool-input-validation/validation-compare.png)

*The schema checked the shape. Validation checked meaning and rules and safety.*

> 💡 **Step by Step**
> 
> - The model asks for a deluxe room with check in on 20 December and check out on 18 December.
> - Normalising trims spaces and turns Deluxe into deluxe.
> - The schema check passes because both dates have the right format.
> - The meaning check fails because check out is before check in.
> - The model is told to ask the guest which dates they meant instead of guessing.
> - The tool never runs on bad dates and no wrong booking is made.

---

## 3. The Five Validation Stages

Run the stages in this order. Each one assumes the earlier ones have passed.

| Stage | What It Checks | Hotel Example |
|---|---|---|
| Normalise | Trims spaces and fixes case | Deluxe with spaces becomes deluxe |
| Schema | Types and formats and fixed choices | Dates look like 2026-12-20 |
| Meaning | Values make sense together | Check out comes after check in |
| Business rules | The company's own limits | A deluxe room holds three adults |
| Security | Values cannot reach places they should not | Only invoice IDs like INV-204518 |

> **Golden Rule**
> 
> Never fix an important value silently. If the dates look swapped ask the guest instead of swapping them yourself.

---

## 4. Writing Errors That Help the Model

A validation error goes back to the model as a tool result. A good error lets the model fix the problem in one go.

![The model sends five adults in a deluxe room. Validation fails and returns an error with the field and reason and a fix. The model offers the family room and validation passes and the booking is made](../images/aad-tool-input-validation/fix-loop.png)

*A helpful error turns a failed call into a correct one on the very next attempt.*

Every error message should carry three things.

- **The field:** Name exactly which input is wrong such as adults or check_out.
- **The reason:** Say the rule that was broken such as a deluxe room holds at most 3 adults.
- **A way forward:** Suggest what to do next such as offer the family room or two rooms.

---

## 5. Build a Validation Pipeline in Python

Here is Rohit's pipeline for two tools. It runs six tool calls through normalising and a schema check and the checks for each tool and reports the stage where any call was blocked.

### 5.1 The Full Code

```python
import re
from datetime import date

TODAY = date(2026, 10, 28)
ROOM_CAPACITY = {"deluxe": 3, "family": 5}
MAX_NIGHTS = 14
FIELDS = {
    "book_room": {"room": str, "check_in": str, "check_out": str, "adults": int},
    "get_invoice": {"invoice_id": str},
}


def normalise(args):
    clean = {}
    for key, value in args.items():
        clean[key] = value.strip() if isinstance(value, str) else value
    if isinstance(clean.get("room"), str):
        clean["room"] = clean["room"].lower()
    return clean


def check_schema(tool, args):
    for field, kind in FIELDS[tool].items():
        if field not in args:
            return "schema", f"{field} is missing. Ask the guest for it"
        value = args[field]
        if isinstance(value, bool) or not isinstance(value, kind):
            return "schema", f"{field} must be {'a whole number' if kind is int else 'text'}"
    extra = sorted(set(args) - set(FIELDS[tool]))
    if extra:
        return "schema", f"unknown field {' and '.join(extra)}"
    return None


def check_book_room(args):
    if args["room"] not in ROOM_CAPACITY:
        return "schema", f"room must be one of {' or '.join(ROOM_CAPACITY)}"
    if args["adults"] < 1:
        return "schema", "adults must be at least 1"
    try:
        check_in = date.fromisoformat(args["check_in"])
        check_out = date.fromisoformat(args["check_out"])
    except ValueError:
        return "schema", "dates must look like 2026-12-20"
    if check_in < TODAY:
        return "meaning", "check_in is in the past"
    if check_out <= check_in:
        return "meaning", "check_out must be after check_in. Ask the guest which dates they meant"
    if (check_out - check_in).days > MAX_NIGHTS:
        return "business", f"stays longer than {MAX_NIGHTS} nights go to the front desk"
    capacity = ROOM_CAPACITY[args["room"]]
    if args["adults"] > capacity:
        return "business", f"a {args['room']} room holds at most {capacity} adults. Offer the family room or two rooms"
    return None


def check_get_invoice(args):
    if not re.fullmatch(r"INV-\d{6}", args["invoice_id"]):
        return "security", "invoice_id must look like INV-204518"
    return None


CHECKS = {"book_room": check_book_room, "get_invoice": check_get_invoice}


def validate(tool, args):
    clean = normalise(args)
    problem = check_schema(tool, clean) or CHECKS[tool](clean)
    if problem:
        stage, message = problem
        return {"ok": False, "stage": stage, "error": message}
    return {"ok": True, "input": clean}


if __name__ == "__main__":
    calls = [
        ("book_room", {"room": " Deluxe ", "check_in": "2026-12-20", "check_out": "2026-12-18", "adults": 2}),
        ("book_room", {"room": "deluxe", "check_in": "2026-12-20", "check_out": "2026-12-23", "adults": 5}),
        ("book_room", {"room": "Family", "check_in": "2026-12-20", "check_out": "2026-12-23", "adults": 5}),
        ("book_room", {"room": "family", "check_in": "2026-12-20", "adults": "4"}),
        ("get_invoice", {"invoice_id": "../../config/.env"}),
        ("get_invoice", {"invoice_id": "INV-204518"}),
    ]
    for tool, args in calls:
        result = validate(tool, args)
        print(f"{tool}({args})")
        if result["ok"]:
            print(f"  passed -> {result['input']}")
        else:
            print(f"  blocked at {result['stage']}: {result['error']}")
```

### 5.2 What You Will See

Save the file as `hotel_validation.py` and run `python hotel_validation.py`.

```text
book_room({'room': ' Deluxe ', 'check_in': '2026-12-20', 'check_out': '2026-12-18', 'adults': 2})
  blocked at meaning: check_out must be after check_in. Ask the guest which dates they meant
book_room({'room': 'deluxe', 'check_in': '2026-12-20', 'check_out': '2026-12-23', 'adults': 5})
  blocked at business: a deluxe room holds at most 3 adults. Offer the family room or two rooms
book_room({'room': 'Family', 'check_in': '2026-12-20', 'check_out': '2026-12-23', 'adults': 5})
  passed -> {'room': 'family', 'check_in': '2026-12-20', 'check_out': '2026-12-23', 'adults': 5}
book_room({'room': 'family', 'check_in': '2026-12-20', 'adults': '4'})
  blocked at schema: check_out is missing. Ask the guest for it
get_invoice({'invoice_id': '../../config/.env'})
  blocked at security: invoice_id must look like INV-204518
get_invoice({'invoice_id': 'INV-204518'})
  passed -> {'invoice_id': 'INV-204518'}
```

### 5.3 How the Code Works

1. **normalise.** Trims every string and turns the room type into lower case letters. It only touches values that really are text so a wrong type cannot crash it.
2. **check_schema.** Confirms every required field is present with the right type and refuses unknown fields. A missing check_out or adults sent as the text 4 stops here.
3. **check_book_room.** Checks the room and a sensible adult count and then the dates and the length of stay and the room capacity in that order.
4. **check_get_invoice.** Accepts only IDs that match INV followed by six digits. A file path can never pass.
5. **validate.** Runs the schema check first and the tool's own checks only if it passes. It returns either the clean input or the stage and the error.
6. **TODAY.** A fixed date so the output is the same every time you run it. In real code use `date.today()` in the hotel's time zone.

In a real project the schema stage is usually a Pydantic model like the one in **Defining Tool Schemas**. Its validators can hold the meaning checks too. The business and security checks still belong in your own code because only you know the hotel's rules and which values may reach files and databases.

### 5.4 Try These Changes Yourself

1. Book a stay of 20 nights and read the business rule error.
2. Send a check in date from last week and see the meaning check catch it.
3. Add a rule that children under 5 stay free and must be counted separately.
4. Send adults as 0 and then as True and see which stage blocks each one.

---

## 6. Common Mistakes

Validation bugs let a confident model do real damage.

### 6.1 Mistakes Teams Make

- Trusting that a valid schema means a valid request.
- Passing model text straight into file paths or database queries.
- Quietly fixing values such as swapped dates without asking.
- Returning errors such as invalid input with no field and no reason.
- Checking business rules only in the prompt and not in code.

> **Golden Rule**
> 
> Accept only the exact shape you expect for anything that reaches files or databases. Match IDs against a strict pattern and never pass raw text through.

---

## 7. Interview Questions

Validation questions test whether you think about safety as well as correctness.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why is a schema not enough to validate tool inputs? | It checks shape only and not meaning or business rules or safety. |
| What are the validation stages? | Normalise and schema and meaning and business rules and security. |
| Should code fix a wrong value on its own? | Not for important values. Send it back so the model can ask the user. |
| What makes a good validation error? | The field and the reason and a suggested way forward. |
| How do you stop path attacks through a tool? | Accept only values that match a strict pattern such as an invoice ID. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- Schemas check shape and validation checks meaning.
- Treat every tool input as untrusted.
- Run normalise and schema and meaning and business and security checks.
- Never silently fix important values.
- Errors name the field and the reason and a fix.
- Strict patterns stop file path and query attacks.

### 8.2 What Comes Next

Good inputs are half the story. In the next lesson **Structured Tool Outputs** you will make every tool reply in a shape the model can always understand.

