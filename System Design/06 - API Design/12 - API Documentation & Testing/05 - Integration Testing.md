# Integration Testing

*API Design › API Documentation & Testing*

Source: https://algorithmxlr8.io/api-design/integration-testing

The **Unit Testing** lesson faked the database so each test stayed tiny and fast. Fakes can hide a broken query or route. **Integration tests** start the real server with its real router and a real test database. Then they call it over HTTP the way a client would.

![A test sends a request with fetch to the real server and router which writes to a test database before the test checks the result](../images/integration-testing/flow.png)

*The whole request path runs and only the database is a test copy.*

This lesson covers what to start and how to keep tests apart. Then what to assert and how to run the suite in CI with a story from Bagru and a demo.

---

## 1. Understanding the Words

Keep these terms straight.

- **Integration test:** Real router and handler and database tested together.
- **Test database:** A throwaway database that only tests touch.
- **Isolation:** No test can see rows left behind by another test.
- **Port 0:** Any free port so parallel runs never clash.

> 💡 **Think of It Like This**
> 
> An office tower runs a fire drill. The alarm is real and so are the stairs and the exit doors. Only the fire is pretend. The warden counts heads at the gate and every door is shut again after.
> 
> **The tower is your server and the stairs are its routes. A pretend fire is the test request. The head count is the assertion and shutting the doors again is the database reset.**

---

## 2. Keeping Tests Apart

Shared data makes tests pass alone and fail together.

![Three ways to isolate tests: a fresh database per run or a transaction rolled back or tables truncated before each test](../images/integration-testing/isolation.png)

*Each method trades speed for simplicity.*

For a real engine use Testcontainers or docker compose to start the same database version as production. For speed some teams use in memory SQLite but it can hide engine differences.

> **Golden Rule**
> 
> Every test sets up its own data. A test must never depend on the order the tests run in.

---

## 3. What to Assert

Check what a client sees and what the database holds.

| Check | Example |
|---|---|
| Status code | 201 on create and 400 on a bad body |
| Headers | Location points at the new row and content type is JSON |
| Body | The exact JSON including the error shape |
| Auth | No token gives 401 and nothing is saved |
| Database | One row after a create and zero after a rejected one |

These tests are slower than unit tests. Keep a few per endpoint and leave edge values to unit tests.

![On every push CI runs unit tests then starts a database container and runs integration tests that allow or block the merge](../images/integration-testing/ci.png)

*A red integration run stops the merge.*

---

## 4. A Real Story: The Token Nobody Checked

Bagru near Jaipur is known for hand block printing with natural dyes. A printing cooperative there takes bulk fabric orders through an API. Founder Lalita Chhipa asked developer Hansraj Saini to move the order routes to a new router.

> 💡 **Step by Step**
> 
> - Every unit test passed because each handler was called directly.
> - The new router mounted the auth check after the orders route.
> - For two days 61 fake orders with no token blocked 900 metres of cloth.
> - Hansraj added integration tests that send a POST with no token and expect 401.
> - It now runs in CI on every push.

---

## 5. Integration Tests With node:test

This demo starts a `node:http` API on port 0 backed by an in memory `node:sqlite` database.

The code needs Node.js 22.13 or newer and uses no packages.

```js
import { test, run, before, after, beforeEach } from "node:test";
import assert from "node:assert/strict";
import { createServer } from "node:http";
import { DatabaseSync } from "node:sqlite";
import { fileURLToPath } from "node:url";

const TOKEN = "test-token";

function createApp(db) {
  const send = (res, status, body, headers = {}) => {
    res.writeHead(status, { "content-type": "application/json", ...headers });
    res.end(JSON.stringify(body));
  };
  const fail = (res, status, code, message) => send(res, status, { error: { code, message } });

  return createServer(async (req, res) => {
    let raw = "";
    for await (const chunk of req) raw += chunk;
    const url = new URL(req.url, "http://local");

    if (req.method === "POST" && url.pathname === "/prints") {
      if (req.headers.authorization !== `Bearer ${TOKEN}`) return fail(res, 401, "unauthorized", "missing or bad token");
      let body;
      try { body = JSON.parse(raw); } catch { return fail(res, 400, "bad_json", "body must be JSON"); }
      if (typeof body.design !== "string" || body.design.length < 3) return fail(res, 400, "validation", "design needs 3 or more letters");
      if (!Number.isInteger(body.metres) || body.metres < 1) return fail(res, 400, "validation", "metres must be a whole number above 0");
      const { lastInsertRowid } = db.prepare("INSERT INTO prints (design, metres) VALUES (?, ?)").run(body.design, body.metres);
      const row = db.prepare("SELECT * FROM prints WHERE id = ?").get(lastInsertRowid);
      return send(res, 201, row, { location: `/prints/${row.id}` });
    }

    const match = url.pathname.match(/^\/prints\/(\d+)$/);
    if (req.method === "GET" && match) {
      const row = db.prepare("SELECT * FROM prints WHERE id = ?").get(Number(match[1]));
      return row ? send(res, 200, row) : fail(res, 404, "not_found", "no such print");
    }
    if (req.method === "GET" && url.pathname === "/prints") {
      return send(res, 200, db.prepare("SELECT * FROM prints ORDER BY id").all());
    }
    fail(res, 404, "not_found", "no such route");
  });
}

function resetDatabase(db) {
  db.exec(`DROP TABLE IF EXISTS prints;
    CREATE TABLE prints (id INTEGER PRIMARY KEY AUTOINCREMENT, design TEXT NOT NULL, metres INTEGER NOT NULL);`);
}

function defineTests() {
  const db = new DatabaseSync(":memory:");
  const server = createApp(db);
  let base;
  const post = (body, token = TOKEN) => fetch(`${base}/prints`, {
    method: "POST",
    headers: { "content-type": "application/json", ...(token && { authorization: `Bearer ${token}` }) },
    body: JSON.stringify(body),
  });

  before(async () => {
    await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
    base = `http://127.0.0.1:${server.address().port}`;
  });
  beforeEach(() => resetDatabase(db));
  after(() => { server.close(); db.close(); });

  test("POST creates a row and returns 201 with a Location header", async () => {
    const res = await post({ design: "dabu indigo", metres: 40 });
    assert.equal(res.status, 201);
    assert.equal(res.headers.get("location"), "/prints/1");
    assert.deepEqual(await res.json(), { id: 1, design: "dabu indigo", metres: 40 });
    assert.equal(db.prepare("SELECT COUNT(*) AS n FROM prints").get().n, 1);
  });

  test("GET returns the row that POST saved", async () => {
    const created = await (await post({ design: "syahi begar", metres: 25 })).json();
    const res = await fetch(`${base}/prints/${created.id}`);
    assert.equal(res.status, 200);
    assert.match(res.headers.get("content-type"), /application\/json/);
    assert.deepEqual(await res.json(), created);
  });

  test("a bad body returns 400 with the error shape and saves nothing", async () => {
    const res = await post({ design: "dabu", metres: 0 });
    assert.equal(res.status, 400);
    assert.deepEqual(await res.json(), { error: { code: "validation", message: "metres must be a whole number above 0" } });
    assert.equal(db.prepare("SELECT COUNT(*) AS n FROM prints").get().n, 0);
  });

  test("no token returns 401 and saves nothing", async () => {
    const res = await post({ design: "dabu indigo", metres: 40 }, null);
    assert.equal(res.status, 401);
    assert.equal((await res.json()).error.code, "unauthorized");
    assert.equal(db.prepare("SELECT COUNT(*) AS n FROM prints").get().n, 0);
  });

  test("each test starts with an empty table", async () => {
    const list = await (await fetch(`${base}/prints`)).json();
    assert.deepEqual(list, []);
    const res = await post({ design: "kesariya", metres: 10 });
    assert.equal((await res.json()).id, 1);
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

Save the file as integration_testing.mjs and run `node integration_testing.mjs` in a terminal.

```plaintext
ok    POST creates a row and returns 201 with a Location header
ok    GET returns the row that POST saved
ok    a bad body returns 400 with the error shape and saves nothing
ok    no token returns 401 and saves nothing
ok    each test starts with an empty table

5 passed, 0 failed
```

Here is what each part does.

1. **createApp** builds the real server with auth and validation and SQL queries.
2. **before** listens on port 0 and stores the base URL.
3. **beforeEach** drops and recreates the table so ids restart at 1.
4. **post** sends JSON with fetch and an optional bearer token.
5. **report** runs the file as a child test process and prints one line per test.

Notice the 400 and 401 tests also check that no row was saved.

Try these changes yourself.

1. Remove the reset in beforeEach and watch the last test fail.
2. Move the token check below the insert and see which test catches it.
3. Add a test that a GET for a missing id returns 404 with the error shape.

---

## 6. Interview Questions

Expect these in backend rounds.

| Question | Short Answer |
|---|---|
| How is an integration test different from a unit test? | It calls the real server and database over HTTP instead of one function with fakes. |
| How do you stop tests from affecting each other? | Fresh database per run or rollback or truncate before each test. |
| Why keep fewer integration tests? | They are slower so they cover main paths and unit tests cover edges. |

---

## 7. Quick Revision

Here is the lesson in five lines.

- Start the real server on port 0 and call it with fetch.
- Use a real test database started by Testcontainers or docker compose.
- Reset data between tests with a fresh database or rollback or truncate.
- Assert status and headers and body and auth and saved rows.
- Keep them fewer than unit tests and run them in CI on every push.

The next lesson **Contract Testing** checks that the API and its clients agree on the shape of every request and response.
