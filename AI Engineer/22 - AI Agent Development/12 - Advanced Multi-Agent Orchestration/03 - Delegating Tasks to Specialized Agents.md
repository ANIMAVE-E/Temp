# Delegating Tasks to Specialized Agents

*AI Engineer › AI Agent Development › Advanced Multi-Agent Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-delegating-tasks-to-specialized-agents

A specialist does one job very well when it gets exactly what it needs. It does that job badly when it gets a pasted document and has to guess which number matters. **Agent Delegation** covered briefs and ownership. This lesson goes one step further for specialists. Each specialist publishes a task contract that lists the input fields with their units and ranges. The lead fills that contract with an adapter and code checks it before sending. Its result is then checked against acceptance rules before anyone uses it.

![The lead agent passes work to an adapter that fills the contract. The sizing specialist does the work and an acceptance check follows. A pass goes into the proposal and a fail goes back to the lead](../images/aad-delegating-tasks-to-specialized-agents/overview.png)

*The specialist only sees filled fields. Its result is checked before use.*

This lesson covers task contracts and adapters and acceptance checks. A Python example then sends a solar sizing task as free text and through a contract and compares the results.

---

## 1. Understanding Task Contracts

These words describe how work is handed to a specialist.

- **Task contract:** A specialist's published list of the inputs it needs and the outputs it gives.
- **Input field:** One named value with a unit such as monthly units in kWh.
- **Range:** The values a field may take such as 50 to 2,000 kWh.
- **Adapter:** Code that turns the lead's material into the contract's fields.
- **Acceptance check:** A test the result must pass before it is used.
- **Feedback retry:** Sending a failed task back with the reason so it can be fixed.

> 💡 **Think of It Like This**
> 
> Think of a pathology lab in Rewa. A doctor cannot send a patient with a note saying check everything. The lab's form asks for the test code and the patient's age and whether the patient has fasted. A form with blanks is sent back.
> 
> When the report comes the doctor checks that the values make sense for this patient before acting on them.
> 
> **The lab form is the task contract. Filling it from the patient's file is the adapter's job. Sending back a blank form is a refusal. The doctor's look at the report is the acceptance check.**

---

## 2. A Real Story: The 35 kW Quote for a House

Rewa in Madhya Pradesh is home to one of the largest solar parks in India. Many homes there now ask local installers for rooftop solar.

### 2.1 The Setup

A rooftop solar installer in Rewa prepared proposals with a lead agent and specialists for sizing and subsidy and price. Owner Abhay Tiwari wanted a proposal within an hour of a customer sending a photo of the electricity bill. Developer Shruti Dwivedi let the lead pass the bill text to each specialist.

### 2.2 What Went Wrong

One bill read Rs 4,200 for 520 units and listed twelve months of units below it. The sizing specialist took the first number it found as the monthly units. It sized a 35 kW system and the proposal came to about Rs 19 lakh. The house needed about 4.5 kW.

The customer laughed at the quote and went to another installer. Abhay found three more proposals sized from bill amounts that month.

![Bill text with Rs 4,200 and 520 units reaches the specialist. It reads 4,200 as units and sizes 35 kW for one house so the customer walks away](../images/aad-delegating-tasks-to-specialized-agents/oversized.png)

*The specialist's maths was right. Its input was wrong.*

### 2.3 Delegating Through a Contract

Shruti made every specialist publish what it needed.

> 💡 **Step by Step**
> 
> - The sizing contract asked for twelve monthly units in kWh and the roof area in square metres.
> - An adapter pulled those values out of the bill and the site survey.
> - Code checked the count and the ranges before the specialist ran.
> - The result had to fit on the roof at 10 square metres for each kW.
> - A failed check went back to the lead with the reason.

---

## 3. The Task Contract

A contract is short and written by the team that owns the specialist.

![A task contract lists input fields and ranges and output fields and acceptance checks and what the specialist refuses](../images/aad-delegating-tasks-to-specialized-agents/contract.png)

*The contract is the specialist's front door.*

| Part | Sizing Example |
|---|---|
| Input fields | monthly_kwh as 12 numbers and roof_sqm as one number |
| Ranges | Each month 50 to 2,000 kWh |
| Output fields | kW and price and space needed |
| Acceptance checks | Space needed must fit the roof |
| Refuses | Tasks with missing months or no roof area |

Put the unit in the field name or beside it. A field called units invites a rupee amount. A field called monthly_kwh does not.

In production the contract is usually a schema and not a hand written dictionary. A Pydantic model holds the field names and units and ranges in one place. The same class validates tasks in code and gives a JSON schema you can pass to a model with structured output when it acts as the adapter.

```python
from typing import Annotated

from pydantic import BaseModel, Field, ValidationError

MonthKwh = Annotated[int, Field(ge=50, le=2000)]


class SizingTask(BaseModel):
    monthly_kwh: list[MonthKwh] = Field(min_length=12, max_length=12)
    roof_sqm: float = Field(ge=5, le=2000)


print(SizingTask.model_json_schema()["required"])
try:
    SizingTask(monthly_kwh=[4200], roof_sqm=None)
except ValidationError as err:
    for e in err.errors():
        print(".".join(map(str, e["loc"])), "->", e["msg"])
```

With Pydantic 2 it prints the required fields and then the reasons the free text task is refused.

```text
['monthly_kwh', 'roof_sqm']
monthly_kwh.0 -> Input should be less than or equal to 2000
roof_sqm -> Input should be a valid number
```

The full example in section 6 uses a plain dictionary so every check is visible line by line. Both approaches refuse the same bad task.

---

## 4. Preparing the Task

The lead rarely holds data in the contract's shape. An adapter closes the gap.

- **Extract into fields:** Use code or a model with structured output to pull values from documents.
- **Validate before sending:** Check counts and types and ranges in code.
- **Refuse incomplete tasks:** Ask the user or the lead for a missing field instead of guessing.
- **Send fields and not documents:** The specialist should not need to read a bill to find a number.

---

## 5. Checking What Comes Back

A valid task can still produce a result that does not fit the real world.

- **Acceptance rules:** Test results against limits you know such as roof space or budget.
- **Feedback retry:** Return a failed result with the reason so the specialist or the lead can adjust.
- **Limit retries:** After one or two tries send the task to a person.
- **Log both sides:** Keep the task sent and the result received for every delegation.

> **Golden Rule**
> 
> Check the task before you send it and the result before you use it. A specialist is only as good as the fields it receives.

---

## 6. Delegate Through a Contract in Python

This example sends one electricity bill to a sizing specialist in two ways. First as free text read by a stand in model that takes the first number. Then through an adapter and a contract with input checks and an acceptance check.

### 6.1 The Full Code

The code needs only Python 3.9 or newer. The sizing figures are rough rules for the example.

```python
import math
import re

KWH_PER_KW_MONTH = 120
SQM_PER_KW = 10
RS_PER_KW = 55000

BILL = ("Bill for March: Rs 4,200 for 520 units. Units in the last 12 months: "
        "410 380 450 520 610 690 720 650 540 470 430 400. Roof area 60 sqm.")

CONTRACT = {
    "monthly_kwh": {"type": list, "length": 12, "each_between": (50, 2000)},
    "roof_sqm": {"type": float, "between": (5, 2000)},
}


def llm_read_bill(text):
    first = re.search(r"Rs ([\d,]+)", text).group(1).replace(",", "")
    return {"monthly_kwh": [int(first)], "roof_sqm": None}


def adapter(text):
    units = [int(n) for n in re.search(r"12 months: ([\d ]+)\.", text).group(1).split()]
    roof = float(re.search(r"Roof area (\d+) sqm", text).group(1))
    return {"monthly_kwh": units, "roof_sqm": roof}


def check_inputs(task):
    problems = []
    kwh = task["monthly_kwh"]
    rule = CONTRACT["monthly_kwh"]
    if len(kwh) != rule["length"]:
        problems.append(f"monthly_kwh needs {rule['length']} values and got {len(kwh)}")
    lo, hi = rule["each_between"]
    if any(not lo <= v <= hi for v in kwh):
        problems.append(f"monthly_kwh values must be between {lo} and {hi}")
    if not isinstance(task["roof_sqm"], float):
        problems.append("roof_sqm is missing")
    return problems


def sizing_agent(task):
    avg = sum(task["monthly_kwh"]) / len(task["monthly_kwh"])
    kw = math.ceil(avg / KWH_PER_KW_MONTH * 2) / 2
    return {"kw": kw, "price": kw * RS_PER_KW, "needs_sqm": kw * SQM_PER_KW}


def accept(result, roof):
    if roof is None:
        return "roof area unknown so the size cannot be checked"
    if result["needs_sqm"] > roof:
        return f"needs {result['needs_sqm']:.0f} sqm but the roof is {roof:.0f} sqm"
    return None


print("== free text delegation with no checks")
task = llm_read_bill(BILL)
result = sizing_agent(task)
print(f"  task sent   {task}")
print(f"  result      {result['kw']} kW for Rs {result['price']:,.0f}")
print()
print("== contract delegation")
bad = check_inputs(task)
print(f"  free text task refused: {'; '.join(bad)}")
task = adapter(BILL)
print(f"  adapter task  {len(task['monthly_kwh'])} months averaging {sum(task['monthly_kwh']) / 12:.1f} kWh and roof {task['roof_sqm']:.0f} sqm")
print(f"  input check   {'; '.join(check_inputs(task)) or 'passed'}")
result = sizing_agent(task)
problem = accept(result, task["roof_sqm"])
print(f"  result      {result['kw']} kW for Rs {result['price']:,.0f} needing {result['needs_sqm']:.0f} sqm")
print(f"  acceptance  {problem or 'passed so it goes into the proposal'}")
```

### 6.2 What You Will See

Save the file as solar_contract.py and run `python solar_contract.py`.

```text
== free text delegation with no checks
  task sent   {'monthly_kwh': [4200], 'roof_sqm': None}
  result      35.0 kW for Rs 1,925,000

== contract delegation
  free text task refused: monthly_kwh needs 12 values and got 1; monthly_kwh values must be between 50 and 2000; roof_sqm is missing
  adapter task  12 months averaging 522.5 kWh and roof 60 sqm
  input check   passed
  result      4.5 kW for Rs 247,500 needing 45 sqm
  acceptance  passed so it goes into the proposal
```

### 6.3 How the Code Works

1. **CONTRACT.** The fields the sizing specialist needs with their ranges.
2. **llm_read_bill.** The stand in for free text reading. It takes the rupee amount as monthly units.
3. **adapter.** Pulls the twelve monthly units and the roof area into contract fields.
4. **check_inputs.** Refuses a task with the wrong count or out of range values or no roof area.
5. **sizing_agent and accept.** The specialist and the acceptance rule that the system must fit on the roof.

Look at the free text run. The specialist sized 35 kW from a rupee figure. The contract refused that same task with three reasons. Through the adapter the specialist sized 4.5 kW needing 45 square metres and the result passed.

### 6.4 Try These Changes Yourself

1. Change the roof area to 40 and see the acceptance check fail.
2. Remove one month from the bill and see the input check refuse it.
3. Add a subsidy specialist with its own contract for capacity and consumer type.

---

## 7. Common Mistakes

Delegation to specialists fails most often at the inputs.

### 7.1 Mistakes Teams Make

- Passing whole documents to a specialist that needs a few numbers.
- Field names without units.
- Sending tasks without checking counts and ranges.
- Letting a specialist guess missing fields.
- Using results without any acceptance check.
- Retrying failed tasks with no reason attached.

> **Golden Rule**
> 
> Name every field with its unit. Most wrong numbers come from a field whose unit was guessed.

---

## 8. Interview Questions

These questions check whether you can hand work to specialists safely.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a task contract? | A specialist's published inputs and outputs and checks. |
| What does an adapter do? | Turns the lead's material into the contract's fields. |
| Why validate inputs in code? | So bad tasks are refused before the specialist runs. |
| What is an acceptance check? | A test the result must pass before it is used. |
| What should happen when a check fails? | Send it back with the reason and limit the retries. |
| Why put units in field names? | So nobody passes rupees where kWh is expected. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Each specialist publishes a task contract.
- Adapters fill the contract from documents.
- Code checks inputs before sending.
- Acceptance checks test results before use.
- Failed checks go back with a reason.

### 9.2 What Comes Next

Specialists that do not depend on each other can work at the same time. The next lesson **Parallel Agent Execution** shows how to run them together safely.

