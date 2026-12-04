# Unit Testing Agent Components

*AI Engineer › AI Agent Development › Agent Evaluation and Testing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-unit-testing-agent-components

An agent is built from many small parts. A parser reads the model reply. One helper turns 500 g into kilograms. Another works out the price. A third builds the arguments for a tool call. Each part can break on its own and a bug in one spoils every task that uses it. **Unit testing agent components** means testing each part alone with small fixed cases. The model is replaced by a fake that returns scripted replies so tests are fast and free and give the same result every time. Odd and bad inputs are tested on purpose. The whole suite runs in seconds on every change.

![Split the agent into parts. Swap the model for a fake. Test each part with small cases. Include odd and bad input. Run in seconds on every change](../images/aad-unit-testing-agent-components/overview.png)

*Small tests catch small bugs early.*

This lesson covers which parts of an agent to unit test and how a fake model helps. It also covers which cases to write. A Python example then runs nine unit tests against two versions of an order agent.

---

## 1. Understanding Unit Tests for Agents

These words describe testing small parts of an agent.

- **Unit test:** A small test of one function with a fixed input and expected result.
- **Component:** One part of the agent such as a parser or a price function.
- **Fake model:** A stand in for the language model that returns scripted replies.
- **Edge case:** An unusual input such as a decimal amount or an empty string.
- **Assertion:** A line in a test that states what the result must be.
- **Test suite:** The full set of tests that run together.

> 💡 **Think of It Like This**
> 
> Think of a chilli packing unit in Ukhrul. Before the season the supervisor tests the weighing scale with a known 1 kg weight. She tests the sealing machine on a few empty packets. Then the price chart is checked against a calculator.
> 
> She does not wait for a full truck order to find out the scale reads wrong. Each machine is checked alone with something whose answer she already knows.
> 
> **Each machine is a component. The known weight is a fixed test input. Checking each one alone before the season is unit testing.**

---

## 2. A Real Story: One and a Half Kilos

Ukhrul is a hill district in Manipur and home to the Tangkhul Naga people. Its villages grow the hot Hathei chilli which has a GI tag.

### 2.1 The Setup

A chilli growers group in Ukhrul sold dry chilli and powder through a chat agent. Secretary Ngazek Shimray wanted orders from other states without phone calls. Developer Somi Keishing tested the agent by chatting with it by hand before each release went out.

### 2.2 What Went Wrong

A buyer in Bengaluru ordered 1.5 kg and was billed for 15 kg. The quantity helper removed every symbol including the decimal point. On other days the model wrapped its reply in a code fence and the parser crashed so the order was lost.

Hand testing never used a decimal amount and the model rarely used fences during testing. About forty orders went wrong over two months before the group noticed.

![Only full agent runs were tested by hand. 1.5 kg was read as 15 kg. Fenced replies crashed orders. The result was wrong bills and lost orders](../images/aad-unit-testing-agent-components/fifteen-kg.png)

*Small helpers broke without anyone seeing.*

### 2.3 Testing Each Part

Somi wrote unit tests for every helper.

> 💡 **Step by Step**
> 
> - The agent code was split into small functions.
> - Each function got tests with known inputs and outputs.
> - Decimal amounts and grams and plain words were tested on purpose.
> - The parser was tested with plain replies and fenced replies.
> - A fake model returned scripted replies so the planner could be tested offline.
> - All tests ran on every change in under a second.

---

## 3. Parts Worth Testing

Every part with logic of its own deserves tests.

![An agent has a reply parser and input readers and business rules and a tool argument builder. Each can be tested alone](../images/aad-unit-testing-agent-components/parts.png)

*Test the code around the model.*

| Part | Example Test |
|---|---|
| Reply parser | Reads JSON inside a code fence |
| Input reader | 500 g becomes 0.5 kg |
| Business rule | Price of 1.5 kg is Rs 1,350 |
| Tool argument builder | Builds the right fields for create_order |
| Prompt builder | The user message appears in the prompt |
| Error handling | Unknown items raise a clear error |

---

## 4. Using a Fake Model

Real model calls are slow and cost money and vary between runs. A fake model fixes all three.

- **Scripted replies:** The fake returns exactly the text the test needs.
- **Record prompts:** The fake keeps the prompts so tests can check them.
- **Bad replies on purpose:** Feed broken JSON to test error handling.
- **Same result each time:** No randomness means a failure is always repeatable.

> **Golden Rule**
> 
> Replace the model with a fake in unit tests. Save real model calls for the larger tests that check the agent as a whole.

---

## 5. Choosing Test Cases

Good unit tests look for the inputs that break things.

- **Normal cases:** The common input such as 2 kg.
- **Edge cases:** Decimals and grams and zero and very large amounts.
- **Bad input:** Words with no number or an unknown item.
- **Model quirks:** Fences and extra text and missing fields.
- **Past bugs:** Every bug found gets a test so it never returns.

---

## 6. Unit Test an Agent in Python

This example has two versions of the same order agent parts. Version 1 has the quantity helper that drops the decimal point and a parser that cannot handle code fences. Version 2 fixes both. Nine unit tests run against each version. One test uses a fake model to check the planner without any real model.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library including unittest.

```python
import json
import re
import unittest

PRICE_PER_KG = {"dry chilli": 900, "chilli powder": 1200, "pickle": 450}


def parse_qty_v1(text):
    digits = re.sub(r"[^0-9]", "", text)
    kg = float(digits)
    return kg / 1000 if "g" in text.split()[-1] and "kg" not in text else kg


def parse_reply_v1(raw):
    return json.loads(raw)


def parse_qty_v2(text):
    m = re.fullmatch(r"\s*(\d+(?:\.\d+)?)\s*(kg|kilo|g|gram)s?\s*", text.lower())
    if not m:
        raise ValueError(f"cannot read quantity {text!r}")
    amount, unit = float(m.group(1)), m.group(2)
    return amount / 1000 if unit in ("g", "gram") else amount


def parse_reply_v2(raw):
    body = re.sub(r"^```(?:json)?|```$", "", raw.strip(), flags=re.M).strip()
    data = json.loads(body)
    for key in ("item", "qty"):
        if key not in data:
            raise ValueError(f"missing {key}")
    return data


def price(item, kg):
    if item not in PRICE_PER_KG:
        raise KeyError(item)
    return round(PRICE_PER_KG[item] * kg)


class FakeModel:
    def __init__(self, replies):
        self.replies = list(replies)
        self.prompts = []

    def complete(self, prompt):
        self.prompts.append(prompt)
        return self.replies.pop(0)


def make_planner(parse_qty, parse_reply):
    def plan_order(message, model):
        data = parse_reply(model.complete(f"Extract item and qty from: {message}"))
        kg = parse_qty(data["qty"])
        return {"tool": "create_order", "args": {"item": data["item"], "kg": kg, "total": price(data["item"], kg)}}
    return plan_order, parse_qty, parse_reply


def make_tests(plan_order, parse_qty, parse_reply):
    class ComponentTests(unittest.TestCase):
        def test_qty_whole_kg(self):
            self.assertEqual(parse_qty("2 kg"), 2.0)

        def test_qty_decimal_kg(self):
            self.assertEqual(parse_qty("1.5 kg"), 1.5)

        def test_qty_grams(self):
            self.assertEqual(parse_qty("500 g"), 0.5)

        def test_qty_rejects_text(self):
            with self.assertRaises(ValueError):
                parse_qty("some")

        def test_reply_plain_json(self):
            self.assertEqual(parse_reply('{"item": "pickle", "qty": "1 kg"}')["item"], "pickle")

        def test_reply_in_code_fence(self):
            raw = '```json\n{"item": "pickle", "qty": "1 kg"}\n```'
            self.assertEqual(parse_reply(raw)["qty"], "1 kg")

        def test_price_rounds(self):
            self.assertEqual(price("dry chilli", 1.5), 1350)

        def test_price_unknown_item(self):
            with self.assertRaises(KeyError):
                price("saffron", 1)

        def test_planner_with_fake_model(self):
            model = FakeModel(['{"item": "dry chilli", "qty": "1.5 kg"}'])
            plan = plan_order("Need one and a half kilo dry chilli", model)
            self.assertEqual(plan["args"], {"item": "dry chilli", "kg": 1.5, "total": 1350})
            self.assertIn("one and a half kilo", model.prompts[0])

    return ComponentTests


class Quiet(unittest.TestResult):
    def __init__(self):
        super().__init__()
        self.rows = []

    def addSuccess(self, test):
        self.rows.append((test._testMethodName, "pass"))

    def addFailure(self, test, err):
        self.rows.append((test._testMethodName, "FAIL"))

    def addError(self, test, err):
        self.rows.append((test._testMethodName, "ERROR"))


def run(label, parse_qty, parse_reply):
    plan_order, pq, pr = make_planner(parse_qty, parse_reply)
    suite = unittest.TestLoader().loadTestsFromTestCase(make_tests(plan_order, pq, pr))
    result = Quiet()
    suite.run(result)
    print(label)
    for name, status in result.rows:
        print(f"  {status:<6}{name}")
    passed = sum(1 for _, s in result.rows if s == "pass")
    print(f"  {passed} of {len(result.rows)} passed")
    print()


def main():
    run("Version 1 components", parse_qty_v1, parse_reply_v1)
    run("Version 2 components", parse_qty_v2, parse_reply_v2)


if __name__ == "__main__":
    main()
```

### 6.2 What You Will See

Save the file as unit_tests.py and run `python unit_tests.py`.

```text
Version 1 components
  FAIL  test_planner_with_fake_model
  pass  test_price_rounds
  pass  test_price_unknown_item
  FAIL  test_qty_decimal_kg
  pass  test_qty_grams
  pass  test_qty_rejects_text
  pass  test_qty_whole_kg
  ERROR test_reply_in_code_fence
  pass  test_reply_plain_json
  6 of 9 passed

Version 2 components
  pass  test_planner_with_fake_model
  pass  test_price_rounds
  pass  test_price_unknown_item
  pass  test_qty_decimal_kg
  pass  test_qty_grams
  pass  test_qty_rejects_text
  pass  test_qty_whole_kg
  pass  test_reply_in_code_fence
  pass  test_reply_plain_json
  9 of 9 passed
```

### 6.3 How the Code Works

1. **parse_qty_v1 and parse_qty_v2.** The buggy and fixed quantity readers.
2. **parse_reply_v1 and parse_reply_v2.** The parser without and with fence handling.
3. **FakeModel.** Returns scripted replies and keeps every prompt it was given.
4. **make_tests.** Builds the nine tests for whichever parts are passed in.
5. **Quiet.** A small result class that prints one line per test.

Look at version 1. The decimal test failed because 1.5 kg became 15. The fenced reply raised an error. The planner test failed as well because it used the same quantity helper. Version 2 passed all nine tests and the planner test also confirmed the buyer message reached the prompt.

### 6.4 Try These Changes Yourself

1. Add a test for 2 kilos with an s and fix the helper if it fails.
2. Make the fake model return a reply with no qty field and test the error.
3. Add a test that a zero quantity is refused.

---

## 7. Common Mistakes

These mistakes let small bugs reach users.

### 7.1 Mistakes Teams Make

- Testing only by chatting with the agent.
- Calling the real model in unit tests.
- Testing only the happy path.
- Keeping all logic in one big function.
- Not adding a test after fixing a bug.
- Ignoring model quirks such as code fences.

> **Golden Rule**
> 
> Add a unit test for every bug you fix. The same mistake tends to come back when the code is changed later.

---

## 8. Interview Questions

These questions check whether you can unit test agent parts.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a unit test for an agent? | A small test of one part with a fixed input. |
| Why use a fake model? | Tests become fast and free and repeatable. |
| Which parts should be unit tested? | Parsers and readers and rules and tool argument builders. |
| What is an edge case? | An unusual input such as a decimal or an empty string. |
| How should model quirks be handled? | Feed them to the parser in tests. |
| When do unit tests run? | On every change in a few seconds. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Split the agent into small testable parts.
- Replace the model with a fake in unit tests.
- Test edge cases and bad input.
- Test model quirks in the parser.
- Add a test for every bug fixed.

### 9.2 What Comes Next

Parts that work alone can still fail together. The next lesson **Integration Testing** covers testing the parts as they connect.

