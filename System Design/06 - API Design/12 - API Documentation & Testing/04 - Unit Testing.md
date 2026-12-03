# Unit Testing

*API Design › API Documentation & Testing*

Source: https://algorithmxlr8.io/api-design/unit-testing

The **Postman** lesson checked the API from the outside with a running server. That is slow and rarely names the line that failed. **Unit tests** work from the inside. They call one validator or handler directly with fakes in place of its dependencies.

![A handful of end to end tests on top and dozens of integration tests in the middle over hundreds of fast unit tests](../images/unit-testing/pyramid.png)

*Most tests should sit at the fast and cheap base.*

This lesson covers the pyramid and fakes through dependency injection. Then what to test and the built in `node:test` runner with a story from Sualkuchi and a demo.

---

## 1. Understanding the Words

Keep these terms straight.

- **Unit:** The smallest piece worth testing alone.
- **Dependency injection:** Passing a repository into a function instead of importing it inside.
- **Stub:** A fake that returns fixed answers.
- **Fake:** A small working stand in such as an in memory repository.
- **Assertion:** A check that throws when a value is wrong.

> 💡 **Think of It Like This**
> 
> A batter at the nets faces a bowling machine. The coach sets it to bowl short balls on off stump at one fixed speed. Every ball is the same so the batter knows exactly which shot broke down.
> 
> **The batter is your handler. The bowling machine is the fake repository with fixed answers. Each ball is one test case and the coach checking the shot is the assertion. Match day is the integration test.**

---

## 2. Fakes Through Dependency Injection

A handler that imports the database directly cannot be tested alone. Pass the repository in and the test can hand over a fake.

```js
const makeCreateOrder = ({ repo, newId }) => async (req) => {
  const order = validateOrder(req.body);
  const item = await repo.findItem(order.sku);
  return { status: 201, body: await repo.saveOrder({ id: newId(), ...order, total: item.price * order.qty }) };
};

const handler = makeCreateOrder({ repo: fakeRepo(shelf), newId: () => "ord_1" });
```

![A handler built with fakes returns 400 for a bad body while a good body reaches the fake repository](../images/unit-testing/inject.png)

*The test owns every input so the result never changes.*

Fix ids and clocks the same way. A test that depends on `Date.now` or a random id will fail one day for no reason.

---

## 3. What to Test and What to Skip

Test the decisions your code makes. Skip the code someone else already tested.

![Validation rules with error mapping and pricing rules get unit tests while the router and database driver stay out](../images/unit-testing/scope.png)

*Your rules get unit tests while the framework does not.*

Edge values matter most. Test qty 0 and 1 and 5 and 6 when the limit is 1 to 5. Real queries against a real database belong to the next lesson.

> **Golden Rule**
> 
> A unit test that needs a network or a database is not a unit test. Fake the dependency or move the test up the pyramid.

---

## 4. A Real Story: The Sale That Showed Server Error

Sualkuchi in Assam is famous for handwoven muga and pat silk. A weavers firm there sells mekhela sador sets in its app. Founder Jahnabi Kakoti asked developer Nilutpal Bordoloi to split the stock check into a new service before the Bihu sale.

> 💡 **Step by Step**
> 
> - The new service threw a plain Error for sold out sets instead of OutOfStockError.
> - The error map fell through to 500 and the app showed Server error and retried.
> - About 340 buyers hit it in two hours because staging stock never ran out.
> - Nilutpal added unit tests for every error mapping with a fake repository.
> - Now 140 tests run in under a second on every commit and caught the slip twice since.

---

## 5. Unit Tests With node:test

This demo tests an order validator and a handler that gets a fake repository.

The code needs Node.js 18.19 or newer and uses no packages.

```js
import { test, run } from "node:test";
import assert from "node:assert/strict";
import { fileURLToPath } from "node:url";

class ValidationError extends Error {
  constructor(field, message) {
    super(message);
    this.field = field;
  }
}
class OutOfStockError extends Error {}

function validateOrder(body) {
  if (typeof body?.sku !== "string" || !/^SLK-\d{3}$/.test(body.sku)) {
    throw new ValidationError("sku", "sku must look like SLK-101");
  }
  if (!Number.isInteger(body.qty) || body.qty < 1 || body.qty > 5) {
    throw new ValidationError("qty", "qty must be a whole number from 1 to 5");
  }
  return { sku: body.sku, qty: body.qty };
}

function toHttpError(err) {
  if (err instanceof ValidationError) return { status: 400, body: { error: err.message, field: err.field } };
  if (err instanceof OutOfStockError) return { status: 409, body: { error: "out of stock" } };
  return { status: 500, body: { error: "internal error" } };
}

function makeCreateOrder({ repo, newId }) {
  return async (req) => {
    try {
      const order = validateOrder(req.body);
      const item = await repo.findItem(order.sku);
      if (!item) return { status: 404, body: { error: "item not found" } };
      if (item.stock < order.qty) throw new OutOfStockError(order.sku);
      const saved = await repo.saveOrder({ id: newId(), ...order, total: item.price * order.qty });
      return { status: 201, body: saved };
    } catch (err) {
      return toHttpError(err);
    }
  };
}

function fakeRepo(items, { crash = false } = {}) {
  const calls = [];
  return {
    calls,
    async findItem(sku) {
      calls.push(`findItem ${sku}`);
      if (crash) throw new Error("connection reset");
      return items[sku] ?? null;
    },
    async saveOrder(order) {
      calls.push(`saveOrder ${order.id}`);
      return order;
    },
  };
}

const shelf = { "SLK-101": { price: 4200, stock: 2 } };

function defineTests() {
  test("validator accepts a good order", () => {
    assert.deepEqual(validateOrder({ sku: "SLK-101", qty: 2, note: "gift" }), { sku: "SLK-101", qty: 2 });
  });

  test("validator rejects qty 0 and names the field", () => {
    assert.throws(() => validateOrder({ sku: "SLK-101", qty: 0 }), { field: "qty" });
  });

  test("validator rejects a badly shaped sku", () => {
    assert.throws(() => validateOrder({ sku: "silk", qty: 1 }), ValidationError);
  });

  test("handler returns 400 and never calls the repository", async () => {
    const repo = fakeRepo(shelf);
    const res = await makeCreateOrder({ repo, newId: () => "ord_1" })({ body: { sku: "SLK-101", qty: 9 } });
    assert.equal(res.status, 400);
    assert.deepEqual(repo.calls, []);
  });

  test("handler saves the order with the right total", async () => {
    const repo = fakeRepo(shelf);
    const res = await makeCreateOrder({ repo, newId: () => "ord_1" })({ body: { sku: "SLK-101", qty: 2 } });
    assert.equal(res.status, 201);
    assert.equal(res.body.total, 8400);
    assert.deepEqual(repo.calls, ["findItem SLK-101", "saveOrder ord_1"]);
  });

  test("handler maps out of stock to 409", async () => {
    const repo = fakeRepo(shelf);
    const res = await makeCreateOrder({ repo, newId: () => "ord_1" })({ body: { sku: "SLK-101", qty: 3 } });
    assert.deepEqual(res, { status: 409, body: { error: "out of stock" } });
    assert.equal(repo.calls.length, 1);
  });

  test("handler hides a repository crash behind 500", async () => {
    const repo = fakeRepo(shelf, { crash: true });
    const res = await makeCreateOrder({ repo, newId: () => "ord_1" })({ body: { sku: "SLK-101", qty: 1 } });
    assert.deepEqual(res, { status: 500, body: { error: "internal error" } });
  });
}

async function report() {
  let passed = 0;
  let failed = 0;
  for await (const { type, data } of run({ files: [fileURLToPath(import.meta.url)] })) {
    if (type !== "test:pass" && type !== "test:fail") continue;
    if (data.name.endsWith(".mjs")) continue;
    if (type === "test:pass") {
      passed++;
      console.log(`ok    ${data.name}`);
    } else {
      failed++;
      console.log(`FAIL  ${data.name}`);
      console.log(`      ${data.details.error.cause?.message ?? data.details.error.message}`);
    }
  }
  console.log(`\n${passed} passed, ${failed} failed`);
  process.exitCode = failed ? 1 : 0;
}

if (process.env.NODE_TEST_CONTEXT) defineTests();
else await report();
```

Save the file as unit_testing.mjs and run `node unit_testing.mjs` in a terminal.

```plaintext
ok    validator accepts a good order
ok    validator rejects qty 0 and names the field
ok    validator rejects a badly shaped sku
ok    handler returns 400 and never calls the repository
ok    handler saves the order with the right total
ok    handler maps out of stock to 409
ok    handler hides a repository crash behind 500

7 passed, 0 failed
```

Here is what each part does.

1. **validateOrder** checks the sku shape and keeps qty between 1 and 5.
2. **toHttpError** maps each error class to 400 or 409 or 500.
3. **makeCreateOrder** receives the repository and id maker as arguments.
4. **fakeRepo** returns fixed stock and records every call.
5. **report** runs the same file as a child test process and prints one line per test.

Notice the 400 test proves the repository was never called and a driver crash never leaks.

Try these changes yourself.

1. Throw a plain Error for out of stock and watch the 409 test fail.
2. Raise the qty limit to 10 and see which test catches it.
3. Add a test for an unknown sku that expects 404.

---

## 6. Interview Questions

Expect these in backend rounds.

| Question | Short Answer |
|---|---|
| What makes a test a unit test? | It checks one unit alone with fakes and needs no network or database. |
| How do you test a handler that uses a database? | Inject the repository and pass a fake that returns fixed data. |
| What should unit tests cover in an API? | Input rules and status mapping and pricing logic at their edges. |

---

## 7. Quick Revision

Here is the lesson in five lines.

- Unit tests form the wide fast base of the pyramid.
- Inject dependencies so tests can pass stubs and fakes.
- Test validation and error mapping and business rules.
- Skip the framework and the database at this level.
- Use `node:test` with `assert` and fix ids and clocks.

The next lesson **Integration Testing** puts the real database back and checks that the pieces work together.
