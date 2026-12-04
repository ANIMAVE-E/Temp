# Integration Testing

*AI Engineer › AI Agent Development › Agent Evaluation and Testing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-integration-testing

Unit tests check each part alone with fakes standing in for the rest of the system. That is fast but it hides one kind of bug. The fake may not behave like the real thing. A mock might return prices in rupees while the real stock service returns paise. A mock might accept any argument while the real tool demands a whole number. **Integration testing** joins real parts together and checks that they work as a group. The agent code talks to real tools with their real schemas and to a test database filled with known data. Tests check both the reply and what was stored. Each test starts from a fresh copy of the data.

![Agent code with a fake model talks to real tools and real schemas. A test database holds known data. Tests check results and stored data. Everything is reset for the next test](../images/aad-integration-testing/overview.png)

*Join the real parts and see if they fit.*

This lesson covers what integration tests check and how they differ from unit tests. It also covers setting up test data safely. A Python example then shows a mock based unit test passing while integration tests catch two real bugs.

---

## 1. Understanding Integration Tests

These words describe testing parts that work together.

- **Integration test:** A test that joins real parts and checks they work together.
- **Mock:** A fake version of a service written for unit tests.
- **Contract:** What a tool expects and returns such as field names and units.
- **Schema:** The rules for a tool's arguments such as required fields and types.
- **Test database:** A separate database with known data used only in tests.
- **Fixture:** The setup that gives every test the same starting data.

> 💡 **Think of It Like This**
> 
> Think of a weaver in Churachandpur who orders a new loom part from a workshop in Imphal. The part looks perfect on the drawing and the workshop tested it on its own bench.
> 
> Only when it is fitted to her loom does she find it is a few millimetres too wide. So now she asks them to try every part on a spare loom of the same model before sending it.
> 
> **The bench test is the unit test. Trying the part on a real loom is the integration test. The size it must match is the contract.**

---

## 2. A Real Story: Prices in Paise

Churachandpur is the second largest town in Manipur. Its weavers are known for bright handloom shawls and bags.

### 2.1 The Setup

A handloom shop in Churachandpur used an agent to take orders for shawls and bags. Owner Lalremruati Vaiphei wanted orders from outside the state. Developer Thangboi Guite built the agent while another developer ran the stock service. Thangboi tested his code with a mock of the stock service written from an old note.

### 2.2 What Went Wrong

The real service stored prices in paise and the mock used rupees. On launch day a buyer ordering two shawls saw a bill of Rs 3,70,000 instead of Rs 3,700. The real tool also demanded a whole number for quantity and crashed when the model sent the quantity as text.

All unit tests had passed. About thirty buyers left the checkout on the first weekend and some posted screenshots of the bill online.

![The mock assumed rupees. The real service used paise. The bill showed Rs 3,70,000. Buyers left the checkout](../images/aad-integration-testing/paise.png)

*The fake did not match the real service.*

### 2.3 Testing the Real Parts Together

Thangboi added integration tests.

> 💡 **Step by Step**
> 
> - A small test database was created with known items and stock.
> - Tests used the real stock service and its real schema checks.
> - Only the model was faked with a scripted reply.
> - Each test checked the bill and the stock left in the database.
> - Every test started from a fresh copy of the data.
> - The mock was updated to match the real service.

---

## 3. Unit Tests and Integration Tests

Both are needed because they catch different bugs.

| Point | Unit Test | Integration Test |
|---|---|---|
| Scope | One function | Several parts joined |
| Other services | Faked | Real or close copies |
| Speed | Milliseconds | Seconds |
| Catches | Logic bugs in one part | Wrong units and names and types |
| Data | Inline values | Test database |
| How many | Many | Fewer |

> **Golden Rule**
> 
> Run tools with their real schemas in integration tests. A mock that accepts anything cannot catch a wrong field name or a wrong type.

---

## 4. Where Integration Tests Fit

A healthy test set has many small tests and fewer large ones.

![Many unit tests are fast and use fakes. Some integration tests join real parts. Few end to end tests cover the whole system](../images/aad-integration-testing/pyramid.png)

*More small tests and fewer big ones.*

- **Agent and tools:** The agent calls each real tool at least once.
- **Agent and storage:** Records are written and read back correctly.
- **Agent and memory:** Saved facts come back in later turns.
- **Error paths:** Tool failures and refusals are handled.

---

## 5. Setting Up Test Data

Integration tests touch real code so the data must be safe and repeatable.

- **Separate database:** Never run tests against live data.
- **Fresh copy each test:** One test must not change another's data.
- **Small known data:** A few items with clear values.
- **Sandbox accounts:** Use test modes of payment and mail services.
- **Fake only the model:** Keep the model scripted so results stay steady.
- **Check mocks against the real service:** Run the same few contract checks on the mock and on the real tool so the mock cannot drift away from it.

---

## 6. Integration Tests in Python

This example has a real stock service built on an in memory SQLite database. Its tool checks argument names and types. Version 1 of the order agent passes a unit test with an old mock but fails integration tests. Version 2 fixes the unit and type bugs and passes everything. Each test builds a fresh database.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library including sqlite3.

```python
import json
import sqlite3

SCHEMAS = {"reserve_stock": {"sku": str, "qty": int}}


def make_db():
    db = sqlite3.connect(":memory:")
    db.execute("create table stock (sku text primary key, name text, price_paise integer, qty integer)")
    db.executemany("insert into stock values (?, ?, ?, ?)", [
        ("SHL-01", "Puan shawl", 185000, 4),
        ("BAG-02", "Woven bag", 45000, 10),
    ])
    return db


class StockService:
    def __init__(self, db):
        self.db = db

    def lookup(self, sku):
        row = self.db.execute("select sku, name, price_paise, qty from stock where sku = ?", (sku,)).fetchone()
        if row is None:
            raise LookupError(f"no item {sku}")
        return dict(zip(("sku", "name", "price_paise", "qty"), row))

    def reserve_stock(self, sku, qty):
        cur = self.db.execute("update stock set qty = qty - ? where sku = ? and qty >= ?", (qty, sku, qty))
        return cur.rowcount == 1

    def qty(self, sku):
        return self.db.execute("select qty from stock where sku = ?", (sku,)).fetchone()[0]

    def call(self, name, args):
        schema = SCHEMAS[name]
        for key, kind in schema.items():
            if key not in args:
                raise TypeError(f"{name} needs {key}")
            if not isinstance(args[key], kind):
                raise TypeError(f"{name} {key} must be {kind.__name__}")
        extra = set(args) - set(schema)
        if extra:
            raise TypeError(f"{name} does not take {sorted(extra)}")
        return getattr(self, name)(**args)


def handle_order_v1(reply, service):
    data = json.loads(reply)
    info = service.lookup(data["item"])
    ok = service.call("reserve_stock", {"sku": info["sku"], "qty": data["qty"]})
    total = info["price_paise"] * data["qty"]
    return {"reserved": ok, "total": total if ok else 0}


def handle_order_v2(reply, service):
    data = json.loads(reply)
    info = service.lookup(data["item"])
    qty = int(data["qty"])
    ok = service.call("reserve_stock", {"sku": info["sku"], "qty": qty})
    total = info["price_paise"] * qty // 100
    return {"reserved": ok, "total": total if ok else 0}


class OldMock:
    def lookup(self, sku):
        return {"sku": sku, "name": "Puan shawl", "price_paise": 1850, "qty": 4}

    def call(self, name, args):
        return True


class NewMock(OldMock):
    def lookup(self, sku):
        return {"sku": sku, "name": "Puan shawl", "price_paise": 185000, "qty": 4}


def unit_test_with_mock(handle, mock):
    result = handle('{"item": "SHL-01", "qty": 2}', mock)
    return result == {"reserved": True, "total": 3700}


def integration_tests(handle):
    results = []

    def check(name, fn):
        service = StockService(make_db())
        try:
            fn(service)
            results.append((name, "pass", ""))
        except AssertionError as err:
            results.append((name, "FAIL", str(err)))
        except Exception as err:
            results.append((name, "ERROR", f"{type(err).__name__} {err}"))

    def two_shawls(s):
        out = handle('{"item": "SHL-01", "qty": 2}', s)
        assert out == {"reserved": True, "total": 3700}, f"got {out}"
        assert s.qty("SHL-01") == 2, f"stock is {s.qty('SHL-01')}"

    def too_many(s):
        out = handle('{"item": "SHL-01", "qty": "9"}', s)
        assert out["reserved"] is False, f"got {out}"
        assert s.qty("SHL-01") == 4, f"stock is {s.qty('SHL-01')}"

    def unknown_item(s):
        try:
            handle('{"item": "MAT-09", "qty": 1}', s)
        except LookupError:
            return
        raise AssertionError("no error for unknown item")

    check("two shawls reserve stock and bill Rs 3700", two_shawls)
    check("order above stock is refused", too_many)
    check("unknown item gives a lookup error", unknown_item)
    return results


def main():
    for label, handle, mock in (("Version 1", handle_order_v1, OldMock()), ("Version 2", handle_order_v2, NewMock())):
        print(label)
        print(f"  unit test    {'pass' if unit_test_with_mock(handle, mock) else 'FAIL'}  with {type(mock).__name__}")
        for name, status, why in integration_tests(handle):
            line = f"  integration  {status:<6}{name}"
            print(line + (f"  ({why})" if why else ""))
        print()


if __name__ == "__main__":
    main()
```

### 6.2 What You Will See

Save the file as integration_tests.py and run `python integration_tests.py`.

```text
Version 1
  unit test    pass  with OldMock
  integration  FAIL  two shawls reserve stock and bill Rs 3700  (got {'reserved': True, 'total': 370000})
  integration  ERROR order above stock is refused  (TypeError reserve_stock qty must be int)
  integration  pass  unknown item gives a lookup error

Version 2
  unit test    pass  with NewMock
  integration  pass  two shawls reserve stock and bill Rs 3700
  integration  pass  order above stock is refused
  integration  pass  unknown item gives a lookup error
```

### 6.3 How the Code Works

1. **make_db.** Builds a fresh in memory database with two items.
2. **StockService.call.** The real tool entry that checks names and types before running.
3. **handle_order_v1 and handle_order_v2.** The buggy and fixed order agents.
4. **OldMock and NewMock.** The mock written from the old note and the corrected one.
5. **integration_tests.** Runs three tests each on a fresh database and checks stock left.

Look at version 1. The unit test passed because the old mock gave 1850 as if it were rupees. Against the real service the bill came to 370000 and the quantity sent as text crashed the tool. Version 2 converted paise to rupees and the quantity to a whole number so all tests passed.

### 6.4 Try These Changes Yourself

1. Add a test that two orders for 3 shawls cannot both succeed.
2. Rename sku to item_code in the schema and watch which tests catch it.
3. Add a test for a bag order and check the bill.

---

## 7. Common Mistakes

These mistakes let mismatched parts reach users.

### 7.1 Mistakes Teams Make

- Testing only with mocks.
- Writing mocks from memory instead of the real contract.
- Running tests against live data.
- Letting tests share and change the same data.
- Checking the reply but not what was stored.
- Skipping error paths in integration tests.

> **Golden Rule**
> 
> Give every integration test a fresh copy of the test data. Tests that share data pass or fail depending on the order they run in.

---

## 8. Interview Questions

These questions check whether you can design integration tests.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is an integration test? | A test that joins real parts and checks they work together. |
| What bugs do mocks hide? | Wrong units and field names and types. |
| What is a contract? | What a tool expects and returns. |
| Why use a test database? | To test real storage without touching live data. |
| Why reset data per test? | So tests do not affect each other. |
| What is usually still faked? | The language model so results stay steady. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Join real parts in integration tests.
- Use real tool schemas.
- Use a separate test database.
- Reset data for every test.
- Keep mocks in line with the real contract.

### 9.2 What Comes Next

The last layer tests the agent exactly as users meet it. The next lesson **End-to-End Agent Testing** covers testing the whole system.

