# Agent Result Validation

*AI Engineer › AI Agent Development › Advanced Multi-Agent Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-agent-result-validation

An agent's output can follow every message rule and still be wrong. A price can be below cost or a total may not add up. A product can be described in a material it is not made of. **Agent result validation** checks each output before anything uses it. Simple checks come first and catch most problems cheaply. They test the shape and the ranges. Then the output is checked against the system of record and against itself. After a failed check the system fixes it in code or asks the agent again with the reason or sends it to a person.

![An agent output passes a schema check and a range check and a source check and a consistency check before it is accepted. A failure at any check goes to retry or escalate](../images/aad-agent-result-validation/overview.png)

*Cheap checks first and source checks before anything is published.*

This lesson covers the layers of validation and how to check open text. It shows where validation sits when a supervisor collects results from several worker agents. It also covers what to do after a failure. A Python example then validates three product listings for a woodcraft exporter.

---

## 1. Understanding Validation

These words describe the checks applied to agent output.

- **Schema check:** Required fields exist and have the right types.
- **Range check:** Numbers sit within sensible limits such as price above cost.
- **Source check:** Facts match the system of record such as the product master.
- **Consistency check:** Parts of the output agree with each other.
- **Judge check:** A model grades open text against a written rubric.
- **Repair:** Fixing a small problem in code such as rounding a price.
- **Escalation:** Sending a result to a person when a check fails on something that matters.

> 💡 **Think of It Like This**
> 
> Think of the checker at a woodcarving workshop in Saharanpur before pieces are packed. She checks that the label names the right wood and that the size matches the order sheet. She checks that the price tag sits within the price list. She also checks that the tag and the label name the same wood.
> 
> A loose hinge goes back to the carver with a note. A label that claims the wrong wood goes straight to the owner because it can cost the whole order.
> 
> **Checking the label against the order sheet is a source check. Checking that the tag and the label agree is a consistency check. The price list is a range check. Sending the hinge back is a retry and sending the label to the owner is escalation.**

---

## 2. A Real Story: The Teak Box Made of Sheesham

Saharanpur is famous for hand carved wooden furniture and boxes. Its workshops export to home decor stores around the world.

### 2.1 The Setup

A woodcraft exporter in Saharanpur used a listing agent to write product details for overseas buyers. Owner Naseem Saifi wanted new designs listed the day they were photographed. Developer Ritu Goel only checked that the agent's output was valid JSON.

### 2.2 What Went Wrong

For a carved jewellery box the agent wrote solid teak. The box was sheesham. A home decor chain in the United States ordered 600 of them. Its inspector checked the wood on arrival and held the shipment. The chain charged back USD 3,800 and asked for a written explanation.

In the same month the agent listed a mango wood bowl at USD 18. Making it cost USD 35. Several orders came in before anyone noticed.

![The listing agent writes solid teak. There is no check against the product record so 600 boxes are shipped and held by the buyer's inspector](../images/aad-agent-result-validation/teak-box.png)

*The agent's text was fluent and wrong. Nothing compared it with the record.*

### 2.3 Adding Validation Layers

Ritu put four checks between the agent and the catalogue.

> 💡 **Step by Step**
> 
> - The schema check confirmed every field and type.
> - A range check kept prices between 1.2 and 5 times the making cost.
> - The source check compared material and size with the product master.
> - Then a consistency check made sure the description named the same material.
> - Price problems went back to the agent with the reason. Material problems went to Naseem.

---

## 3. Layers of Validation

Order the checks from cheapest to most expensive. Each layer catches a different kind of mistake.

| Layer | Catches | Woodcraft Example |
|---|---|---|
| Schema | Missing or wrongly typed fields | No price field |
| Range | Numbers that cannot be right | Price below making cost |
| Source | Facts that disagree with the record | Teak when the record says sheesham |
| Consistency | Parts that disagree with each other | Description names a different wood |
| Judge | Open text that breaks a written rule | A claim like best in the world |

> **Golden Rule**
> 
> Check facts against the system of record and not against the agent's own words. An agent that invents a fact will often describe it consistently.

---

## 4. Checking Open Text

Some outputs are paragraphs and not fields. A judge model can grade them. A judge model is a second model call that scores the text against a written rubric and answers yes or no for each rule.

- **Write a rubric:** List simple yes or no rules such as no health claims and no superlatives.
- **Ask one rule at a time:** A judge answers narrow questions more reliably.
- **Pull facts out first:** Extract claims like material and size and check them with code.
- **Review samples:** Have a person check a share of the judge's decisions.

A judge is a helper and not the only guard. Facts that can be checked against records should always be checked in code.

---

## 5. Validation Between Agents

In a multi-agent workflow a supervisor hands work to several worker agents. Every handoff is a place where a wrong result can spread. Suppose the listing agent writes teak. A pricing agent then prices the box as teak and a translation agent writes the German listing with teak. By the third agent the mistake looks like settled fact. Validation at each handoff stops that chain.

- **Validate at every handoff:** The supervisor checks a worker's result before it is written to shared context or passed to the next agent.
- **Keep the checker outside the worker:** The agent that produced a result should not be the only one that checks it. Use code first and a separate judge only for open text.
- **Ask workers for structured output:** Most model APIs can return JSON that follows a schema. Parse it into a typed model and the schema layer becomes one line.
- **Return machine readable failures:** Send back the layer and the field and the limit. The supervisor can then retry the same worker or reroute to another agent or escalate.
- **Mark the status of each result:** Store each result in shared state as accepted or retried or escalated. Later agents should read only accepted results.

Here is the schema layer done with Pydantic. A worker returns a listing as JSON and the supervisor parses it before using it. This snippet needs `pip install pydantic`.

```python
from typing import Literal

from pydantic import BaseModel, Field, ValidationError


class Listing(BaseModel):
    sku: str
    material: Literal["sheesham", "mango", "teak"]
    price_usd: float = Field(gt=0)
    dims_cm: list[int] = Field(min_length=3, max_length=3)
    description: str = Field(min_length=10)


worker_output = '{"sku": "SC-102", "material": "Mango", "price_usd": -18, "dims_cm": [30, 30], "description": "Bowl"}'

try:
    Listing.model_validate_json(worker_output)
except ValidationError as err:
    for e in err.errors():
        print(e["loc"][0], "->", e["msg"])

```

Running it prints every schema problem at once.

```text
material -> Input should be 'sheesham', 'mango' or 'teak'
price_usd -> Input should be greater than 0
dims_cm -> List should have at least 3 items after validation, not 2
description -> String should have at least 10 characters
```

Notice that `Mango` with a capital M failed. A typed model is strict about spelling and case. Decide whether to normalise such values in code before validation or to send them back to the worker. A schema pass still says nothing about whether the material is true. The source check against the product record is what catches the teak box.

---

## 6. Handling a Failed Check

Not every failure deserves the same response.

![A failed check has three paths. Fix in code for format and rounding. Retry with the reason. Escalate to a person](../images/aad-agent-result-validation/on-failure.png)

*Small problems are fixed and fixable ones retried. Risky ones go to a person.*

- **Repair in code:** Formatting and rounding need no model call.
- **Retry with the reason:** Tell the agent which check failed and what the limit is.
- **Limit retries:** One or two tries and then escalate.
- **Always escalate some fields:** Material and safety and legal claims go to a person.
- **Log every result:** Record which layer failed so you can improve the agent.

---

## 7. Validate Listings in Python

This example validates three product listings against a product master. One passes and one has a price below cost. The third claims the wrong wood. A scripted stand in for the listing agent fixes the price when told the reason.

### 7.1 The Full Code

The code needs only Python 3.9 or newer.

```python
MASTER = {
    "SC-101": {"material": "sheesham", "cost": 42, "dims": [45, 30, 75]},
    "SC-102": {"material": "mango", "cost": 35, "dims": [30, 30, 12]},
    "SC-103": {"material": "sheesham", "cost": 28, "dims": [25, 18, 10]},
}
REQUIRED = {"sku": str, "material": str, "price_usd": (int, float), "dims_cm": list, "description": str}
ESCALATE_FIELDS = {"material", "sku"}

FIRST = {
    "SC-101": {"sku": "SC-101", "material": "sheesham", "price_usd": 96, "dims_cm": [45, 30, 75],
               "description": "Hand carved sheesham side table 45 x 30 x 75 cm"},
    "SC-102": {"sku": "SC-102", "material": "mango", "price_usd": 18, "dims_cm": [30, 30, 12],
               "description": "Mango wood fruit bowl 30 x 30 x 12 cm"},
    "SC-103": {"sku": "SC-103", "material": "teak", "price_usd": 64, "dims_cm": [25, 18, 10],
               "description": "Solid teak jewellery box 25 x 18 x 10 cm"},
}


def llm_listing_retry(sku, feedback):
    fixed = dict(FIRST[sku])
    if "price" in feedback:
        fixed["price_usd"] = 79
    return fixed


def validate(out):
    for field, kind in REQUIRED.items():
        value = out.get(field)
        if isinstance(value, bool) or not isinstance(value, kind):
            return "schema", field, f"{field} is missing or the wrong type"
    master = MASTER.get(out["sku"])
    if master is None:
        return "source", "sku", f"{out['sku']} is not in the product record"
    if not master["cost"] * 1.2 <= out["price_usd"] <= master["cost"] * 5:
        return "range", "price_usd", f"price {out['price_usd']} is outside {master['cost'] * 1.2:.0f} to {master['cost'] * 5}"
    if out["material"] != master["material"]:
        return "source", "material", f"says {out['material']} but the product record says {master['material']}"
    if out["material"] not in out["description"].lower():
        return "consistency", "description", "description does not name the material"
    return None


for sku in FIRST:
    out = FIRST[sku]
    for attempt in (1, 2):
        problem = validate(out)
        if not problem:
            print(f"{sku}  attempt {attempt}  ACCEPT  ${out['price_usd']}  {out['description']}")
            break
        layer, field, reason = problem
        if field in ESCALATE_FIELDS:
            print(f"{sku}  attempt {attempt}  ESCALATE ({layer} check) {reason}")
            break
        if attempt == 1:
            print(f"{sku}  attempt {attempt}  RETRY ({layer} check) {reason}")
            out = llm_listing_retry(sku, reason)
        else:
            print(f"{sku}  attempt {attempt}  ESCALATE after retry ({layer} check) {reason}")
```

### 7.2 What You Will See

Save the file as listing_checks.py and run `python listing_checks.py`.

```text
SC-101  attempt 1  ACCEPT  $96  Hand carved sheesham side table 45 x 30 x 75 cm
SC-102  attempt 1  RETRY (range check) price 18 is outside 42 to 175
SC-102  attempt 2  ACCEPT  $79  Mango wood fruit bowl 30 x 30 x 12 cm
SC-103  attempt 1  ESCALATE (source check) says teak but the product record says sheesham
```

### 7.3 How the Code Works

1. **MASTER.** The product record with material and making cost and size.
2. **REQUIRED and ESCALATE_FIELDS.** The schema and the fields that always go to a person. An unknown SKU also goes to a person.
3. **validate.** Runs schema then range then source then consistency and returns the first failure. The schema check runs before the record lookup so a missing or unknown SKU gives a clear failure instead of a crash. It also rejects `True` as a price because Python treats bool as a kind of int.
4. **llm_listing_retry.** The stand in agent's second try. It receives the failure reason just as a real agent would receive it in the retry prompt.
5. **The loop.** Accepts or retries once or escalates.

Look at SC-102. Its first price of USD 18 failed the range check and the retry came back at USD 79. Then look at SC-103. The source check caught teak against a record of sheesham and sent it straight to a person without a retry.

### 7.4 Try These Changes Yourself

1. Change SC-101's description to say mango wood and see the consistency check fail.
2. Make the retry still return a low price and see it escalate after the retry.
3. Add a check that the dimensions match the master record.

---

## 8. Common Mistakes

Validation is often thinner than teams believe.

### 8.1 Mistakes Teams Make

- Checking only that the output is valid JSON.
- Comparing the agent's claims with its own description instead of the record.
- Using a judge model for facts that code could check.
- Retrying without telling the agent what failed.
- Retrying risky claims instead of sending them to a person.
- Not logging which check failed.

> **Golden Rule**
> 
> Decide in advance which fields always go to a person. Material and safety claims should never be retried silently.

---

## 9. Interview Questions

These questions check whether you can validate agent output.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What are the main validation layers? | Schema and range and source and consistency and sometimes a judge. |
| Why check against the system of record? | An agent can describe an invented fact consistently. |
| When is a judge model useful? | For open text graded against a written rubric. |
| What should a retry include? | The check that failed and the limit. |
| What should be escalated? | Failures on fields with legal or safety or money risk. |
| Where does validation sit in a multi-agent workflow? | At every handoff before a result enters shared context or reaches the next agent. |
| Why order checks by cost? | Cheap checks catch most problems before costly ones run. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- Validate every output before anything uses it.
- In a multi-agent workflow validate at every handoff so one wrong result does not spread.
- Run cheap checks first and source checks before publishing.
- Check facts against records and not the agent's words.
- Repair or retry with a reason or escalate.
- Log every failure by layer.

### 10.2 What Comes Next

Sometimes several agents produce answers to the same question. The next lesson **Consensus and Disagreement** covers deciding when they agree enough.

